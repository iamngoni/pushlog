//! Owns workout snapshot sync: `workout_snapshots`, `workout_sessions`,
//! `daily_scores`, and the derived `friend_stats` row that feeds
//! leaderboards and lead-change detection.
//!
//! A snapshot PUT is content-addressed: the client's whole snapshot is
//! hashed, and a byte-identical resync is a no-op (`status: "unchanged"`)
//! rather than a rewrite.
//!
//! It is also a compare-and-swap. A phone says which stored copy its
//! snapshot was built on (`basedOn`), and one that was built on anything but
//! the latest is refused with `snapshot_changed`. The phone then reads that
//! copy, brings the two together and sends the result, so nothing is ever
//! written over unseen. How two copies are brought together is only written
//! down in the app. Apps before 1.3.0 do not send `basedOn`; see
//! `older_app` for what is done for them.
//!
//! `dayTotals` keys are validated by shape only
//! (`^\d{4}-\d{2}-\d{2}$`), not calendar validity — matching the
//! TypeScript worker exactly — so streak arithmetic (`shift_day_key`)
//! must tolerate a calendar-invalid key without panicking.

use std::borrow::Cow;
use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use worker::d1::{D1PreparedStatement, D1Type};
use worker::{Context, D1Database, Env, Request};

use crate::db::{
    now_iso, opt_text, safe_integer_param, shift_day_key, today_key, wall_clock, week_start,
    CalendarDayKey,
};
use crate::env::{AppConfig, AuthenticatedUser};
use crate::error::{json_body, ApiError, ApiResult};
use crate::notifications::notify_friends_passed;
use crate::older_app;
use crate::profile::ensure_profile;

/// D1 holds up to 2,000,000 bytes in one row, and the rest of this row needs
/// a few hundred of them.
const MAXIMUM_SNAPSHOT_BYTES: usize = 1_900_000;
/// As many of the shortest possible sessions as fit in that.
const MAXIMUM_SESSIONS: usize = 10_000;
const MAXIMUM_DAY_TOTALS: usize = 5_000;
const MAXIMUM_REP_MARKS: usize = 2_000;
const MAXIMUM_DELETED_SESSIONS: usize = 2_000;
const MAXIMUM_SESSION_ID_LENGTH: usize = 128;
/// How often to start again for an older app when another phone saves in the
/// same moment.
const MAXIMUM_STORE_ATTEMPTS: usize = 4;
const MAX_SAFE_INTEGER: i64 = 9_007_199_254_740_991;

/// One rep inside a session, stored as `[depthPercent, tenthsOfASecond]`.
///
/// Two small numbers rather than an object: a long history holds tens of
/// thousands of reps and the whole snapshot has to stay under
/// [`MAXIMUM_SNAPSHOT_BYTES`]. A depth of 0 means it was never measured,
/// because the rep was added by hand.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub(crate) struct RepMark(pub(crate) u8, pub(crate) u16);

impl RepMark {
    /// A rep only counts once it passes this depth, so a measured one can
    /// never be shallower.
    const SHALLOWEST: u64 = 45;
    const DEEPEST: u64 = 100;
    /// An hour. Longer than any rep, short enough to stay two bytes.
    const LONGEST_TENTHS: u64 = 36_000;

    fn parse(value: &serde_json::Value) -> Option<Self> {
        let [depth, tenths] = value.as_array()?.as_slice() else {
            return None;
        };
        let depth = depth
            .as_u64()
            .filter(|depth| *depth == 0 || (Self::SHALLOWEST..=Self::DEEPEST).contains(depth))?;
        let tenths = tenths
            .as_u64()
            .filter(|tenths| *tenths <= Self::LONGEST_TENTHS)?;
        Some(Self(u8::try_from(depth).ok()?, u16::try_from(tenths).ok()?))
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub(crate) struct WorkoutSessionPayload {
    pub(crate) id: String,
    pub(crate) date: String,
    pub(crate) reps: i64,
    pub(crate) source: SessionSource,
    pub(crate) duration: Option<i64>,
    pub(crate) average_rep_duration: Option<i64>,
    #[serde(default)]
    pub(crate) manual_adjustments: i64,
    pub(crate) effort_score: Option<i64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub(crate) latest_heart_rate: Option<f64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub(crate) active_calories: Option<f64>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub(crate) rep_marks: Vec<RepMark>,
    /// When the rep count was last corrected. Lets two devices agree on
    /// which copy of the same session is newer.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub(crate) edited_at: Option<String>,
    /// Whether the phone's health app has this session as a workout.
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub(crate) in_health: bool,
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub(crate) enum SessionSource {
    Manual,
    Live,
}

impl SessionSource {
    fn parse(value: Option<&str>) -> ApiResult<Self> {
        match value {
            Some("manual") => Ok(Self::Manual),
            Some("live") => Ok(Self::Live),
            _ => Err(invalid_snapshot("A session has an invalid source.")),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub(crate) struct WorkoutSnapshotPayload {
    pub(crate) day_totals: BTreeMap<String, i64>,
    pub(crate) sessions: Vec<WorkoutSessionPayload>,
    pub(crate) preferences: serde_json::Value,
    pub(crate) updated_at: Option<String>,
    pub(crate) last_synced_at: Option<String>,
    /// Sessions removed on one device. Without these, the next device to
    /// sync would add them straight back.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub(crate) deleted_session_ids: Vec<String>,
    /// Set by "Clear history". Anything recorded up to this moment is gone
    /// on every device.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub(crate) history_cleared_at: Option<String>,
}

/// Which stored copy a snapshot was built on, going by what its sender says.
#[derive(Debug, Clone, PartialEq, Eq)]
enum Basis {
    /// Apps before 1.3.0 do not say. They may never have seen what is stored.
    Unstated,
    /// The sender looked, and nothing was stored.
    Nothing,
    /// The snapshot has everything in the copy with this content hash.
    Copy(String),
}

impl Basis {
    fn parse(body: &serde_json::Value) -> ApiResult<Self> {
        match body.get("basedOn") {
            None => Ok(Self::Unstated),
            Some(serde_json::Value::Null) => Ok(Self::Nothing),
            Some(serde_json::Value::String(hash)) => Ok(Self::Copy(hash.clone())),
            Some(_) => Err(invalid_snapshot("basedOn must be a content hash or null.")),
        }
    }

    /// Whether something is stored that the sender has not seen, and would
    /// lose by being stored over.
    fn has_missed(&self, stored_hash: Option<&str>) -> bool {
        match self {
            Self::Unstated => false,
            Self::Nothing => stored_hash.is_some(),
            Self::Copy(hash) => stored_hash != Some(hash.as_str()),
        }
    }
}

struct WorkoutRequestPayload {
    snapshot: WorkoutSnapshotPayload,
    basis: Basis,
    day_key: CalendarDayKey,
    week_key: CalendarDayKey,
}

/// What a new snapshot is about to replace.
#[derive(Debug, Deserialize)]
struct SnapshotToReplace {
    sync_id: String,
    content_hash: String,
    /// Only read for an app that has to have things put back.
    snapshot_json: Option<String>,
}

#[derive(Debug, Deserialize)]
struct StoredSyncId {
    sync_id: String,
}

#[derive(Debug, Deserialize)]
struct StoredSnapshot {
    sync_id: String,
    snapshot_json: String,
    content_hash: String,
    updated_at: String,
}

#[derive(Debug, Deserialize)]
struct FriendStatsToday {
    today_count: i64,
    today_key: Option<String>,
}

fn invalid_snapshot(message: impl Into<String>) -> ApiError {
    ApiError::new(422, "invalid_snapshot", message)
}

fn snapshot_changed() -> ApiError {
    ApiError::new(
        409,
        "snapshot_changed",
        "Another device has saved since. Read the snapshot again first.",
    )
}

fn is_count(value: &serde_json::Value) -> Option<i64> {
    let number = value.as_i64()?;
    (0..=1_000_000).contains(&number).then_some(number)
}

fn optional_iso_date(value: Option<&serde_json::Value>, field: &str) -> ApiResult<Option<String>> {
    let Some(value) = value.filter(|v| !v.is_null()) else {
        return Ok(None);
    };
    let text = value
        .as_str()
        .filter(|text| wall_clock(text).is_some())
        .ok_or_else(|| invalid_snapshot(format!("{field} must be an ISO-8601 date.")))?;
    Ok(Some(text.to_string()))
}

fn bounded_integer(value: &serde_json::Value, min: i64, max: i64, field: &str) -> ApiResult<i64> {
    value
        .as_i64()
        .filter(|n| (min..=max).contains(n))
        .ok_or_else(|| invalid_snapshot(format!("{field} must be a valid integer.")))
}

fn optional_non_negative_integer(
    value: Option<&serde_json::Value>,
    field: &str,
) -> ApiResult<Option<i64>> {
    match value.filter(|v| !v.is_null()) {
        None => Ok(None),
        Some(value) => Ok(Some(bounded_integer(value, 0, MAX_SAFE_INTEGER, field)?)),
    }
}

fn optional_bounded_number(
    value: Option<&serde_json::Value>,
    min: f64,
    max: f64,
    field: &str,
) -> ApiResult<Option<f64>> {
    let Some(value) = value.filter(|value| !value.is_null()) else {
        return Ok(None);
    };
    value
        .as_f64()
        .filter(|number| number.is_finite() && (min..=max).contains(number))
        .map(Some)
        .ok_or_else(|| invalid_snapshot(format!("{field} must be a valid number.")))
}

fn parse_day_totals(value: Option<&serde_json::Value>) -> ApiResult<BTreeMap<String, i64>> {
    let object = value
        .and_then(|v| v.as_object())
        .ok_or_else(|| invalid_snapshot("dayTotals must be an object."))?;
    if object.len() > MAXIMUM_DAY_TOTALS {
        return Err(invalid_snapshot("dayTotals contains too many days."));
    }
    let mut result = BTreeMap::new();
    for (day_key, reps) in object {
        let shape_valid = day_key.len() == 10
            && day_key.as_bytes()[4] == b'-'
            && day_key.as_bytes()[7] == b'-'
            && day_key
                .bytes()
                .enumerate()
                .all(|(i, b)| i == 4 || i == 7 || b.is_ascii_digit());
        let reps = is_count(reps);
        match (shape_valid, reps) {
            (true, Some(reps)) => {
                result.insert(day_key.clone(), reps);
            }
            _ => {
                return Err(invalid_snapshot(
                    "dayTotals contains an invalid day or rep count.",
                ))
            }
        }
    }
    Ok(result)
}

fn parse_rep_marks(value: Option<&serde_json::Value>, reps: i64) -> ApiResult<Vec<RepMark>> {
    let Some(value) = value.filter(|value| !value.is_null()) else {
        return Ok(Vec::new());
    };
    let invalid = || invalid_snapshot("A session has invalid rep marks.");
    let array = value.as_array().ok_or_else(invalid)?;
    let limit = usize::try_from(reps)
        .unwrap_or_default()
        .min(MAXIMUM_REP_MARKS);
    if array.len() > limit {
        return Err(invalid());
    }
    array
        .iter()
        .map(|mark| RepMark::parse(mark).ok_or_else(invalid))
        .collect()
}

fn is_session_id(id: &str) -> bool {
    !id.is_empty() && id.len() <= MAXIMUM_SESSION_ID_LENGTH
}

fn parse_deleted_session_ids(value: Option<&serde_json::Value>) -> ApiResult<Vec<String>> {
    let Some(value) = value.filter(|value| !value.is_null()) else {
        return Ok(Vec::new());
    };
    let invalid = || invalid_snapshot("deletedSessionIds must be a list of session ids.");
    let array = value.as_array().ok_or_else(invalid)?;
    if array.len() > MAXIMUM_DELETED_SESSIONS {
        return Err(invalid());
    }
    array
        .iter()
        .map(|id| {
            id.as_str()
                .filter(|id| is_session_id(id))
                .map(str::to_string)
                .ok_or_else(invalid)
        })
        .collect()
}

fn parse_sessions(value: Option<&serde_json::Value>) -> ApiResult<Vec<WorkoutSessionPayload>> {
    let array = value
        .and_then(|v| v.as_array())
        .ok_or_else(|| invalid_snapshot("sessions must be an array."))?;
    if array.len() > MAXIMUM_SESSIONS {
        return Err(invalid_snapshot("sessions contains too many entries."));
    }

    let mut ids = std::collections::HashSet::new();
    let mut sessions = Vec::with_capacity(array.len());
    for item in array {
        let item = item
            .as_object()
            .ok_or_else(|| invalid_snapshot("A session is invalid."))?;
        let id = item
            .get("id")
            .and_then(|v| v.as_str())
            .filter(|id| is_session_id(id) && !ids.contains(*id))
            .ok_or_else(|| invalid_snapshot("A session has an invalid or duplicate id."))?
            .to_string();
        let date = item
            .get("date")
            .and_then(|v| v.as_str())
            .filter(|date| wall_clock(date).is_some())
            .ok_or_else(|| invalid_snapshot("A session has an invalid date."))?
            .to_string();
        let source = SessionSource::parse(item.get("source").and_then(|v| v.as_str()))?;
        let reps = item
            .get("reps")
            .and_then(is_count)
            .ok_or_else(|| invalid_snapshot("A session has an invalid rep count."))?;
        let duration = optional_non_negative_integer(item.get("duration"), "duration")?;
        let average_rep_duration =
            optional_non_negative_integer(item.get("averageRepDuration"), "averageRepDuration")?;
        let manual_adjustments = match item.get("manualAdjustments") {
            None => 0,
            Some(value) => bounded_integer(value, -100_000, 100_000, "manualAdjustments")?,
        };
        let effort_score = match item.get("effortScore").filter(|value| !value.is_null()) {
            None => None,
            Some(value) => Some(bounded_integer(value, 1, 10, "effortScore")?),
        };
        let latest_heart_rate =
            optional_bounded_number(item.get("latestHeartRate"), 0.0, 300.0, "latestHeartRate")?;
        let active_calories = optional_bounded_number(
            item.get("activeCalories"),
            0.0,
            1_000_000.0,
            "activeCalories",
        )?;
        let rep_marks = parse_rep_marks(item.get("repMarks"), reps)?;
        let edited_at = optional_iso_date(item.get("editedAt"), "editedAt")?;
        let in_health = match item.get("inHealth").filter(|value| !value.is_null()) {
            None => false,
            Some(value) => value
                .as_bool()
                .ok_or_else(|| invalid_snapshot("inHealth must be true or false."))?,
        };

        ids.insert(id.clone());
        sessions.push(WorkoutSessionPayload {
            id,
            date,
            reps,
            source,
            duration,
            average_rep_duration,
            manual_adjustments,
            effort_score,
            latest_heart_rate,
            active_calories,
            rep_marks,
            edited_at,
            in_health,
        });
    }
    Ok(sessions)
}

async fn parse_workout_request(request: &mut Request) -> ApiResult<WorkoutRequestPayload> {
    let body: serde_json::Value = json_body(request).await?;
    let basis = Basis::parse(&body)?;
    let snapshot_value = body
        .get("snapshot")
        .filter(|v| v.is_object())
        .ok_or_else(|| invalid_snapshot("The request body must contain a workout snapshot."))?;

    let day_totals = parse_day_totals(snapshot_value.get("dayTotals"))?;
    let sessions = parse_sessions(snapshot_value.get("sessions"))?;
    let preferences = snapshot_value
        .get("preferences")
        .filter(|v| v.is_object())
        .cloned()
        .unwrap_or_else(|| serde_json::json!({}));
    let updated_at = optional_iso_date(snapshot_value.get("updatedAt"), "updatedAt")?;
    let last_synced_at = optional_iso_date(snapshot_value.get("lastSyncedAt"), "lastSyncedAt")?;
    let deleted_session_ids = parse_deleted_session_ids(snapshot_value.get("deletedSessionIds"))?;
    let history_cleared_at =
        optional_iso_date(snapshot_value.get("historyClearedAt"), "historyClearedAt")?;

    let client_context = body.get("clientContext").filter(|v| v.is_object());
    let today = today_key();
    let day_key = client_context
        .and_then(|c| c.get("dayKey"))
        .and_then(|v| v.as_str())
        .and_then(CalendarDayKey::parse)
        .unwrap_or(today);
    let week_key = client_context
        .and_then(|c| c.get("weekKey"))
        .and_then(|v| v.as_str())
        .and_then(CalendarDayKey::parse)
        .unwrap_or_else(|| week_start(&day_key));

    Ok(WorkoutRequestPayload {
        snapshot: WorkoutSnapshotPayload {
            day_totals,
            sessions,
            preferences,
            updated_at,
            last_synced_at,
            deleted_session_ids,
            history_cleared_at,
        },
        basis,
        day_key,
        week_key,
    })
}

struct WorkoutStats {
    today_count: i64,
    week_count: i64,
    best_day: i64,
    total_all_time: i64,
    streak: i64,
}

fn workout_stats(
    day_totals: &BTreeMap<String, i64>,
    day_key: &str,
    week_key: &str,
) -> WorkoutStats {
    let total_all_time: i64 = day_totals.values().sum();
    let week_count: i64 = day_totals
        .iter()
        .filter(|(key, _)| key.as_str() >= week_key && key.as_str() <= day_key)
        .map(|(_, count)| count)
        .sum();

    let mut streak = 0i64;
    let mut cursor = Some(day_key.to_string());
    if day_totals.get(day_key).copied().unwrap_or(0) == 0 {
        cursor = cursor.and_then(|c| shift_day_key(&c, -1));
    }
    while let Some(current) = cursor.clone() {
        if day_totals.get(&current).copied().unwrap_or(0) <= 0 {
            break;
        }
        streak += 1;
        cursor = shift_day_key(&current, -1);
    }

    WorkoutStats {
        today_count: day_totals.get(day_key).copied().unwrap_or(0),
        week_count,
        best_day: day_totals.values().copied().max().unwrap_or(0),
        total_all_time,
        streak,
    }
}

fn sha256_hex(data: &[u8]) -> String {
    Sha256::digest(data)
        .iter()
        .map(|b| format!("{b:02x}"))
        .collect()
}

pub async fn put_workout_snapshot(
    request: &mut Request,
    env: &Env,
    user: &AuthenticatedUser,
    ctx: &Context,
) -> ApiResult<(serde_json::Value, u16)> {
    let db = AppConfig::db(env)?;
    let db = &db;
    let payload = parse_workout_request(request).await?;
    ensure_profile(db, user).await?;

    for _ in 0..MAXIMUM_STORE_ATTEMPTS {
        let stored = snapshot_to_replace(db, user.uid(), &payload.basis).await?;
        let stored_hash = stored.as_ref().map(|stored| stored.content_hash.as_str());
        if payload.basis.has_missed(stored_hash) {
            return Err(snapshot_changed());
        }

        let snapshot = with_what_was_left_out(&payload.snapshot, stored.as_ref(), user.uid());
        let snapshot_json = serde_json::to_string(&snapshot).map_err(|_| ApiError::internal())?;
        if snapshot_json.len() > MAXIMUM_SNAPSHOT_BYTES {
            return Err(ApiError::new(
                413,
                "snapshot_too_large",
                "The workout snapshot is too large to sync.",
            ));
        }
        let content_hash = sha256_hex(snapshot_json.as_bytes());
        if let Some(stored) = stored
            .as_ref()
            .filter(|stored| stored.content_hash == content_hash)
        {
            return Ok((
                serde_json::json!({
                    "status": "unchanged",
                    "syncId": stored.sync_id,
                    "contentHash": content_hash,
                }),
                200,
            ));
        }

        let previous_today_count = today_count(db, user.uid(), &payload.day_key).await?;
        let new = NewSnapshot {
            uid: user.uid(),
            sync_id: uuid::Uuid::new_v4().to_string(),
            replaces: stored.map(|stored| stored.sync_id),
            stats: workout_stats(
                &snapshot.day_totals,
                payload.day_key.as_str(),
                payload.week_key.as_str(),
            ),
            snapshot_json,
            content_hash,
            source_updated_at: snapshot.updated_at.as_deref(),
            last_synced_at: snapshot.last_synced_at.as_deref(),
            day_key: payload.day_key.as_str(),
            week_key: payload.week_key.as_str(),
            now: now_iso(),
        };
        if !new.store(db).await? {
            // Another phone saved in the same moment. Look at what it left.
            continue;
        }

        let uid = user.uid().to_string();
        let day_key = payload.day_key.as_str().to_string();
        let new_today_count = new.stats.today_count;
        let notification_triggered_at = new.now.clone();
        let env = env.clone();
        ctx.wait_until(async move {
            if let Err(error) = notify_friends_passed(
                &env,
                &uid,
                previous_today_count,
                new_today_count,
                &day_key,
                &notification_triggered_at,
            )
            .await
            {
                log::error!("lead-change notification processing failed: {error}");
            }
        });

        return Ok((
            serde_json::json!({
                "status": "stored",
                "syncId": new.sync_id,
                "contentHash": new.content_hash,
            }),
            202,
        ));
    }

    Err(ApiError::new(
        503,
        "snapshot_busy",
        "Another device is saving. Try again in a moment.",
    ))
}

async fn snapshot_to_replace(
    db: &D1Database,
    uid: &str,
    basis: &Basis,
) -> ApiResult<Option<SnapshotToReplace>> {
    // As much as 2 MB, so only read when there is a use for it.
    let snapshot_json = match basis {
        Basis::Unstated => "snapshot_json",
        Basis::Nothing | Basis::Copy(_) => "NULL AS snapshot_json",
    };
    let stored = db
        .prepare(format!(
            "SELECT sync_id, content_hash, {snapshot_json}
             FROM workout_snapshots WHERE uid = ?"
        ))
        .bind_refs(&[D1Type::Text(uid)])?
        .first::<SnapshotToReplace>(None)
        .await?;
    Ok(stored)
}

/// The snapshot to store: what was sent, and for an app from before 1.3.0
/// also what it had no way to send.
fn with_what_was_left_out<'a>(
    sent: &'a WorkoutSnapshotPayload,
    stored: Option<&SnapshotToReplace>,
    uid: &str,
) -> Cow<'a, WorkoutSnapshotPayload> {
    let Some(stored) = stored.and_then(|stored| stored.snapshot_json.as_deref()) else {
        return Cow::Borrowed(sent);
    };
    match serde_json::from_str::<WorkoutSnapshotPayload>(stored) {
        Ok(stored) => {
            let mut snapshot = sent.clone();
            older_app::put_back(&mut snapshot, &stored);
            Cow::Owned(snapshot)
        }
        Err(error) => {
            // There is nothing to be had from it. Refusing what was sent
            // would only keep it there for good.
            log::error!("stored snapshot is invalid uid={uid}: {error}");
            Cow::Borrowed(sent)
        }
    }
}

async fn today_count(db: &D1Database, uid: &str, day_key: &CalendarDayKey) -> ApiResult<i64> {
    let stats = db
        .prepare("SELECT today_count, today_key FROM friend_stats WHERE uid = ?")
        .bind_refs(&[D1Type::Text(uid)])?
        .first::<FriendStatsToday>(None)
        .await?;
    Ok(stats
        .filter(|stats| stats.today_key.as_deref() == Some(day_key.as_str()))
        .map_or(0, |stats| stats.today_count))
}

/// A snapshot about to take the place of the one it was built on.
struct NewSnapshot<'a> {
    uid: &'a str,
    sync_id: String,
    /// The `sync_id` of what is stored now, or `None` when nothing is.
    replaces: Option<String>,
    snapshot_json: String,
    content_hash: String,
    source_updated_at: Option<&'a str>,
    last_synced_at: Option<&'a str>,
    stats: WorkoutStats,
    day_key: &'a str,
    week_key: &'a str,
    now: String,
}

impl NewSnapshot<'_> {
    /// Stores it with everything worked out from it, in one transaction.
    ///
    /// False when another phone has saved since `replaces` was read. Then
    /// that snapshot stays, and so does everything worked out from it.
    async fn store(&self, db: &D1Database) -> ApiResult<bool> {
        let mut statements = vec![db
            .prepare(
                "INSERT INTO workout_snapshots (
                  uid, sync_id, snapshot_json, content_hash, source_updated_at,
                  last_synced_at, schema_version, updated_at
                ) VALUES (?1, ?2, ?3, ?4, ?5, ?6, 1, ?7)
                ON CONFLICT(uid) DO UPDATE SET
                  sync_id = excluded.sync_id,
                  snapshot_json = excluded.snapshot_json,
                  content_hash = excluded.content_hash,
                  source_updated_at = excluded.source_updated_at,
                  last_synced_at = excluded.last_synced_at,
                  schema_version = excluded.schema_version,
                  updated_at = excluded.updated_at
                WHERE workout_snapshots.sync_id = ?8",
            )
            .bind_refs(&[
                D1Type::Text(self.uid),
                D1Type::Text(&self.sync_id),
                D1Type::Text(&self.snapshot_json),
                D1Type::Text(&self.content_hash),
                opt_text(self.source_updated_at),
                opt_text(self.last_synced_at),
                D1Type::Text(&self.now),
                opt_text(self.replaces.as_deref()),
            ])?];
        for rows in WORKED_OUT_ROWS {
            statements.push(db.prepare(rows).bind_refs(&[D1Type::Text(self.uid)])?);
        }
        statements.push(self.friend_stats(db)?);
        statements.push(
            db.prepare("UPDATE users SET last_active_at = ? WHERE uid = ?")
                .bind_refs(&[D1Type::Text(&self.now), D1Type::Text(self.uid)])?,
        );
        statements.push(
            db.prepare("SELECT sync_id FROM workout_snapshots WHERE uid = ? AND sync_id = ?")
                .bind_refs(&[D1Type::Text(self.uid), D1Type::Text(&self.sync_id)])?,
        );

        let results = db.batch(statements).await?;
        let stored = match results.last() {
            Some(result) => result.results::<StoredSyncId>()?,
            None => Vec::new(),
        };
        Ok(stored
            .first()
            .is_some_and(|stored| stored.sync_id == self.sync_id))
    }

    fn friend_stats(&self, db: &D1Database) -> ApiResult<D1PreparedStatement> {
        let stats = &self.stats;
        let source_json = serde_json::json!({
            "todayCount": stats.today_count, "weekCount": stats.week_count,
            "bestDay": stats.best_day, "totalAllTime": stats.total_all_time,
            "streak": stats.streak,
        })
        .to_string();
        let statement = db
            .prepare(
                "INSERT INTO friend_stats (
                  uid, today_count, today_key, week_count, week_key, best_day,
                  total_all_time, streak, source_json, updated_at
                )
                SELECT ?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10
                WHERE EXISTS (
                  SELECT 1 FROM workout_snapshots WHERE uid = ?1 AND sync_id = ?11
                )
                ON CONFLICT(uid) DO UPDATE SET
                  today_count = excluded.today_count,
                  today_key = excluded.today_key,
                  week_count = excluded.week_count,
                  week_key = excluded.week_key,
                  best_day = excluded.best_day,
                  total_all_time = excluded.total_all_time,
                  streak = excluded.streak,
                  source_json = excluded.source_json,
                  updated_at = excluded.updated_at",
            )
            .bind_refs(&[
                D1Type::Text(self.uid),
                safe_integer_param(Some(stats.today_count)),
                D1Type::Text(self.day_key),
                safe_integer_param(Some(stats.week_count)),
                D1Type::Text(self.week_key),
                safe_integer_param(Some(stats.best_day)),
                safe_integer_param(Some(stats.total_all_time)),
                safe_integer_param(Some(stats.streak)),
                D1Type::Text(&source_json),
                D1Type::Text(&self.now),
                D1Type::Text(&self.sync_id),
            ])?;
        Ok(statement)
    }
}

/// Brings `workout_sessions` and `daily_scores` in line with whichever
/// snapshot is stored, for the uid in `?1`.
///
/// D1 counts what it writes by the row, and most saves change one. So rows
/// keep the same `sync_id` from one save to the next and only the ones that
/// differ are written. Rows under any other id are from before that.
const WORKED_OUT_ROWS: [&str; 4] = [
    "INSERT INTO workout_sessions (
      uid, sync_id, session_id, occurred_at, reps, source,
      duration_us, average_rep_duration_us, manual_adjustments
    )
    SELECT
      snapshots.uid, 'current',
      json_extract(session.value, '$.id'),
      json_extract(session.value, '$.date'),
      json_extract(session.value, '$.reps'),
      json_extract(session.value, '$.source'),
      json_extract(session.value, '$.duration'),
      json_extract(session.value, '$.averageRepDuration'),
      json_extract(session.value, '$.manualAdjustments')
    FROM workout_snapshots AS snapshots,
      json_each(snapshots.snapshot_json, '$.sessions') AS session
    WHERE snapshots.uid = ?1
    ON CONFLICT(uid, sync_id, session_id) DO UPDATE SET
      occurred_at = excluded.occurred_at,
      reps = excluded.reps,
      source = excluded.source,
      duration_us = excluded.duration_us,
      average_rep_duration_us = excluded.average_rep_duration_us,
      manual_adjustments = excluded.manual_adjustments
    WHERE (
      excluded.occurred_at, excluded.reps, excluded.source,
      excluded.duration_us, excluded.average_rep_duration_us,
      excluded.manual_adjustments
    ) IS NOT (
      workout_sessions.occurred_at, workout_sessions.reps,
      workout_sessions.source, workout_sessions.duration_us,
      workout_sessions.average_rep_duration_us,
      workout_sessions.manual_adjustments
    )",
    "DELETE FROM workout_sessions
    WHERE uid = ?1 AND (
      sync_id <> 'current' OR session_id NOT IN (
        SELECT json_extract(session.value, '$.id')
        FROM workout_snapshots AS snapshots,
          json_each(snapshots.snapshot_json, '$.sessions') AS session
        WHERE snapshots.uid = ?1
      )
    )",
    "INSERT INTO daily_scores (uid, sync_id, day_key, reps)
    SELECT snapshots.uid, 'current', day.key, day.value
    FROM workout_snapshots AS snapshots,
      json_each(snapshots.snapshot_json, '$.dayTotals') AS day
    WHERE snapshots.uid = ?1
    ON CONFLICT(uid, sync_id, day_key) DO UPDATE SET reps = excluded.reps
    WHERE excluded.reps <> daily_scores.reps",
    "DELETE FROM daily_scores
    WHERE uid = ?1 AND (
      sync_id <> 'current' OR day_key NOT IN (
        SELECT day.key
        FROM workout_snapshots AS snapshots,
          json_each(snapshots.snapshot_json, '$.dayTotals') AS day
        WHERE snapshots.uid = ?1
      )
    )",
];

pub async fn get_workout_snapshot(
    request: &Request,
    db: &D1Database,
    user: &AuthenticatedUser,
) -> ApiResult<GetSnapshotOutcome> {
    let stored = db
        .prepare(
            "SELECT sync_id, snapshot_json, content_hash, updated_at
             FROM workout_snapshots WHERE uid = ?",
        )
        .bind_refs(&[D1Type::Text(user.uid())])?
        .first::<StoredSnapshot>(None)
        .await?
        .ok_or_else(|| {
            ApiError::new(
                404,
                "snapshot_not_found",
                "No workout snapshot exists for this user.",
            )
        })?;

    let etag = format!("\"{}\"", stored.content_hash);
    if request
        .headers()
        .get("if-none-match")
        .ok()
        .flatten()
        .as_deref()
        == Some(etag.as_str())
    {
        return Ok(GetSnapshotOutcome::NotModified { etag });
    }

    let snapshot: serde_json::Value =
        serde_json::from_str(&stored.snapshot_json).map_err(|_| ApiError::internal())?;
    Ok(GetSnapshotOutcome::Body {
        etag,
        value: serde_json::json!({
            "snapshot": snapshot,
            "meta": {
                "syncId": stored.sync_id,
                "contentHash": stored.content_hash,
                "storedAt": stored.updated_at,
                "source": "d1",
            }
        }),
    })
}

/// The GET route needs to add an `etag` header regardless of whether the
/// body is a fresh 200 or an empty 304 — a plain `ApiResult<Value>` return
/// can't carry that, so this is returned to `lib.rs` for response assembly
/// instead of building a `worker::Response` here directly.
pub enum GetSnapshotOutcome {
    NotModified {
        etag: String,
    },
    Body {
        etag: String,
        value: serde_json::Value,
    },
}

#[cfg(test)]
mod tests {
    use super::*;

    fn totals(pairs: &[(&str, i64)]) -> BTreeMap<String, i64> {
        pairs.iter().map(|(k, v)| (k.to_string(), *v)).collect()
    }

    #[test]
    fn parse_day_totals_accepts_shape_only_not_calendar_validity() {
        let value = serde_json::json!({"2026-13-40": 5});
        let parsed = parse_day_totals(Some(&value)).expect("shape-valid key is accepted");
        assert_eq!(parsed.get("2026-13-40"), Some(&5));
    }

    #[test]
    fn parse_day_totals_rejects_malformed_keys() {
        let value = serde_json::json!({"2026-8-6": 5});
        assert!(parse_day_totals(Some(&value)).is_err());
    }

    #[test]
    fn parse_day_totals_rejects_out_of_range_counts() {
        let value = serde_json::json!({"2026-08-06": 1_000_001});
        assert!(parse_day_totals(Some(&value)).is_err());
        let negative = serde_json::json!({"2026-08-06": -1});
        assert!(parse_day_totals(Some(&negative)).is_err());
    }

    #[test]
    fn what_a_snapshot_was_built_on_is_read_as_sent() {
        let basis = |body: serde_json::Value| Basis::parse(&body);
        assert_eq!(basis(serde_json::json!({})).unwrap(), Basis::Unstated);
        assert_eq!(
            basis(serde_json::json!({"basedOn": null})).unwrap(),
            Basis::Nothing
        );
        assert_eq!(
            basis(serde_json::json!({"basedOn": "abc"})).unwrap(),
            Basis::Copy("abc".to_string())
        );
        assert!(basis(serde_json::json!({"basedOn": 7})).is_err());
        assert!(basis(serde_json::json!({"basedOn": {}})).is_err());
    }

    /// Only a phone that has seen the very copy that is stored may replace
    /// it. An older app may too, because it has no way to say what it saw.
    #[test]
    fn a_phone_that_missed_something_is_told_so() {
        let copy = Basis::Copy("abc".to_string());
        assert!(!copy.has_missed(Some("abc")));
        assert!(copy.has_missed(Some("def")));
        assert!(copy.has_missed(None));
        assert!(!Basis::Nothing.has_missed(None));
        assert!(Basis::Nothing.has_missed(Some("abc")));
        assert!(!Basis::Unstated.has_missed(None));
        assert!(!Basis::Unstated.has_missed(Some("abc")));
    }

    #[test]
    fn a_snapshot_is_stored_as_sent_unless_an_older_app_left_something_out() {
        let sent = |id: &str| WorkoutSnapshotPayload {
            day_totals: totals(&[("2026-08-06", 12)]),
            sessions: parse_sessions(Some(&serde_json::json!([{
                "id": id, "date": "2026-08-06T08:00:00.000", "reps": 12, "source": "live",
            }])))
            .unwrap(),
            preferences: serde_json::json!({}),
            updated_at: None,
            last_synced_at: None,
            deleted_session_ids: Vec::new(),
            history_cleared_at: None,
        };
        let stored = |snapshot_json: Option<String>| SnapshotToReplace {
            sync_id: "sync".into(),
            content_hash: "hash".into(),
            snapshot_json,
        };
        let mut before = sent("s1");
        before.deleted_session_ids = vec!["s1".into()];
        let before = serde_json::to_string(&before).unwrap();

        let snapshot = sent("s1");
        for unread in [None, Some(stored(None)), Some(stored(Some("{}".into())))] {
            let kept = with_what_was_left_out(&snapshot, unread.as_ref(), "uid");
            assert_eq!(kept.sessions.len(), 1);
        }
        let kept = with_what_was_left_out(&snapshot, Some(&stored(Some(before))), "uid");
        assert!(kept.sessions.is_empty());
        assert_eq!(kept.deleted_session_ids, vec!["s1".to_string()]);
    }

    #[test]
    fn workout_stats_computes_today_week_best_and_total() {
        let day_totals = totals(&[("2026-08-03", 10), ("2026-08-04", 0), ("2026-08-06", 20)]);
        let stats = workout_stats(&day_totals, "2026-08-06", "2026-08-03");
        assert_eq!(stats.today_count, 20);
        assert_eq!(stats.week_count, 30);
        assert_eq!(stats.best_day, 20);
        assert_eq!(stats.total_all_time, 30);
    }

    #[test]
    fn workout_stats_streak_counts_consecutive_days_ending_today() {
        let day_totals = totals(&[("2026-08-04", 5), ("2026-08-05", 5), ("2026-08-06", 5)]);
        let stats = workout_stats(&day_totals, "2026-08-06", "2026-08-03");
        assert_eq!(stats.streak, 3);
    }

    #[test]
    fn workout_stats_streak_looks_back_one_day_when_today_is_empty() {
        let day_totals = totals(&[("2026-08-04", 5), ("2026-08-05", 5)]);
        let stats = workout_stats(&day_totals, "2026-08-06", "2026-08-03");
        assert_eq!(stats.streak, 2);
    }

    #[test]
    fn workout_stats_streak_stops_at_a_zero_day() {
        let day_totals = totals(&[("2026-08-05", 5), ("2026-08-04", 0), ("2026-08-03", 5)]);
        let stats = workout_stats(&day_totals, "2026-08-05", "2026-08-03");
        assert_eq!(stats.streak, 1);
    }

    #[test]
    fn workout_stats_never_panics_on_a_calendar_invalid_day_key() {
        let day_totals = totals(&[("2026-13-40", 5)]);
        let stats = workout_stats(&day_totals, "2026-13-40", "2026-13-40");
        // The cursor can't step backward from an invalid date, so the walk
        // stops immediately rather than crashing the request.
        assert_eq!(stats.streak, 1);
    }

    #[test]
    fn snapshot_json_round_trips_through_camel_case() {
        let payload = WorkoutSnapshotPayload {
            day_totals: totals(&[("2026-08-06", 12)]),
            sessions: vec![WorkoutSessionPayload {
                id: "s1".into(),
                date: "2026-08-06T08:00:00.000Z".into(),
                reps: 12,
                source: SessionSource::Manual,
                duration: None,
                average_rep_duration: None,
                manual_adjustments: 0,
                effort_score: Some(7),
                latest_heart_rate: Some(142.5),
                active_calories: Some(18.75),
                rep_marks: vec![RepMark(93, 29), RepMark(0, 0)],
                edited_at: None,
                in_health: true,
            }],
            preferences: serde_json::json!({}),
            updated_at: Some("2026-08-06T08:01:00.000Z".into()),
            last_synced_at: None,
            deleted_session_ids: vec!["gone".into()],
            history_cleared_at: None,
        };
        let json = serde_json::to_value(&payload).unwrap();
        assert_eq!(json["dayTotals"]["2026-08-06"], 12);
        assert_eq!(
            json["sessions"][0]["averageRepDuration"],
            serde_json::Value::Null
        );
        assert_eq!(json["sessions"][0]["effortScore"], 7);
        assert_eq!(json["sessions"][0]["latestHeartRate"], 142.5);
        assert_eq!(json["sessions"][0]["activeCalories"], 18.75);
        assert_eq!(json["updatedAt"], "2026-08-06T08:01:00.000Z");
        assert_eq!(json["lastSyncedAt"], serde_json::Value::Null);
        assert_eq!(
            json["sessions"][0]["repMarks"],
            serde_json::json!([[93, 29], [0, 0]])
        );
        assert_eq!(json["sessions"][0]["inHealth"], true);
        assert_eq!(json["deletedSessionIds"], serde_json::json!(["gone"]));
    }

    #[test]
    fn in_health_has_to_be_a_yes_or_a_no() {
        let session = |value: serde_json::Value| {
            serde_json::json!([{
                "id": "s1", "date": "2026-08-06T08:00:00.000", "reps": 12,
                "source": "live", "inHealth": value,
            }])
        };
        assert!(parse_sessions(Some(&session(serde_json::json!(true)))).unwrap()[0].in_health);
        assert!(!parse_sessions(Some(&session(serde_json::json!(false)))).unwrap()[0].in_health);
        assert!(!parse_sessions(Some(&session(serde_json::Value::Null))).unwrap()[0].in_health);
        assert!(parse_sessions(Some(&session(serde_json::json!("yes")))).is_err());
    }

    /// Phones on 1.2.0 and earlier send none of the newer fields. Their
    /// snapshots must come back byte for byte as they did before, or every
    /// one of them would look changed on its next sync.
    #[test]
    fn a_snapshot_from_an_older_app_gains_no_new_keys() {
        let sessions = parse_sessions(Some(&serde_json::json!([{
            "id": "s1", "date": "2026-08-06T08:00:00.000", "reps": 12, "source": "manual",
        }])))
        .expect("an older session is still valid");
        let payload = WorkoutSnapshotPayload {
            day_totals: totals(&[("2026-08-06", 12)]),
            sessions,
            preferences: serde_json::json!({}),
            updated_at: None,
            last_synced_at: None,
            deleted_session_ids: parse_deleted_session_ids(None).unwrap(),
            history_cleared_at: None,
        };
        let json = serde_json::to_string(&payload).unwrap();
        for key in [
            "repMarks",
            "editedAt",
            "inHealth",
            "deletedSessionIds",
            "historyClearedAt",
        ] {
            assert!(!json.contains(key), "{key} should be left out");
        }
    }

    #[test]
    fn a_stored_snapshot_from_before_rep_marks_still_loads() {
        let stored = serde_json::json!({
            "dayTotals": {}, "preferences": {}, "updatedAt": null, "lastSyncedAt": null,
            "sessions": [{
                "id": "s1", "date": "2026-08-06", "reps": 1, "source": "live",
                "duration": null, "averageRepDuration": null,
                "manualAdjustments": 0, "effortScore": null,
            }],
        });
        let payload: WorkoutSnapshotPayload = serde_json::from_value(stored).unwrap();
        assert!(payload.sessions[0].rep_marks.is_empty());
        assert!(payload.deleted_session_ids.is_empty());
    }

    #[test]
    fn rep_marks_are_kept_as_sent() {
        let marks = parse_rep_marks(
            Some(&serde_json::json!([[45, 0], [100, 36_000], [0, 0]])),
            3,
        );
        assert_eq!(
            marks.unwrap(),
            vec![RepMark(45, 0), RepMark(100, 36_000), RepMark(0, 0)]
        );
    }

    #[test]
    fn rep_marks_outside_what_the_counter_can_produce_are_rejected() {
        for bad in [
            serde_json::json!([[44, 10]]),
            serde_json::json!([[101, 10]]),
            serde_json::json!([[90, 36_001]]),
            serde_json::json!([[90, -1]]),
            serde_json::json!([[90.5, 10]]),
            serde_json::json!([[90]]),
            serde_json::json!([[90, 10, 1]]),
            serde_json::json!(["90,10"]),
            serde_json::json!("90,10"),
        ] {
            assert!(parse_rep_marks(Some(&bad), 5).is_err(), "{bad} got through");
        }
    }

    #[test]
    fn a_session_cannot_hold_more_marks_than_reps() {
        let two = serde_json::json!([[90, 10], [91, 10]]);
        assert!(parse_rep_marks(Some(&two), 2).is_ok());
        assert!(parse_rep_marks(Some(&two), 1).is_err());
        let many =
            serde_json::Value::from(vec![serde_json::json!([90, 10]); MAXIMUM_REP_MARKS + 1]);
        assert!(parse_rep_marks(Some(&many), 1_000_000).is_err());
    }

    #[test]
    fn deleted_session_ids_are_bounded() {
        assert!(parse_deleted_session_ids(Some(&serde_json::json!([""]))).is_err());
        assert!(parse_deleted_session_ids(Some(&serde_json::json!([7]))).is_err());
        assert!(parse_deleted_session_ids(Some(&serde_json::json!({}))).is_err());
        let long = "x".repeat(MAXIMUM_SESSION_ID_LENGTH + 1);
        assert!(parse_deleted_session_ids(Some(&serde_json::json!([long]))).is_err());
        let many = serde_json::Value::from(vec!["id"; MAXIMUM_DELETED_SESSIONS + 1]);
        assert!(parse_deleted_session_ids(Some(&many)).is_err());
        assert_eq!(
            parse_deleted_session_ids(Some(&serde_json::json!(["a", "b"]))).unwrap(),
            vec!["a".to_string(), "b".to_string()]
        );
    }

    /// Every pair of numbers either comes back exactly as sent or is
    /// refused. Nothing is quietly rounded or clamped into a rep the
    /// camera never saw.
    #[test]
    fn a_rep_mark_is_kept_whole_or_refused_for_every_depth_and_a_spread_of_times() {
        for depth in 0..=140_u64 {
            for tenths in (0..=40_000_u64).step_by(997) {
                let parsed = RepMark::parse(&serde_json::json!([depth, tenths]));
                let valid = (depth == 0 || (45..=100).contains(&depth)) && tenths <= 36_000;
                assert_eq!(parsed.is_some(), valid, "[{depth}, {tenths}]");
                if let Some(mark) = parsed {
                    assert_eq!(
                        serde_json::to_value(mark).unwrap(),
                        serde_json::json!([depth, tenths])
                    );
                }
            }
        }
    }
}
