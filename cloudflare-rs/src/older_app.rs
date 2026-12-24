//
//  pushlog
//  older_app.rs
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

//! Looks after what an app from before 1.3.0 cannot send.
//!
//! Every version sends everything it knows. One from before 1.3.0 does not
//! know which sets were deleted, when the history was cleared, how each rep
//! went, which count was put right last or when a setting was changed, and
//! whatever it does not know it leaves out. Stored as sent, opening it once
//! would wipe all of that for good and bring deleted sets back.

use std::collections::{BTreeMap, HashMap, HashSet};

use chrono::NaiveDateTime;
use serde_json::Value;

use crate::db::wall_clock;
use crate::workout::{WorkoutSessionPayload, WorkoutSnapshotPayload};

/// Where newer versions note when each setting was last changed, by its name.
const CHANGED_AT: &str = "changedAt";

/// Puts back what `sent` leaves out of `stored`.
///
/// Does nothing until a newer version has stored something only it can say.
/// For someone who has never opened one, every snapshot is kept as it came.
///
/// A set that is stored and was not sent stays out. Leaving it out is how
/// these versions delete one, and they have no other way to say so.
pub(crate) fn put_back(sent: &mut WorkoutSnapshotPayload, stored: &WorkoutSnapshotPayload) {
    let deleted: HashSet<&str> = stored
        .deleted_session_ids
        .iter()
        .map(String::as_str)
        .collect();
    let cleared_at = stored.history_cleared_at.as_deref().and_then(wall_clock);
    let known: HashMap<&str, &WorkoutSessionPayload> = stored
        .sessions
        .iter()
        .map(|session| (session.id.as_str(), session))
        .collect();

    let sets_sent = sent.sessions.len();
    sent.sessions.retain(|session| {
        !deleted.contains(session.id.as_str()) && !is_cleared(session, cleared_at)
    });
    let mut is_recounted = sent.sessions.len() != sets_sent;
    for session in &mut sent.sessions {
        if let Some(stored) = known.get(session.id.as_str()) {
            is_recounted |= put_back_in_session(session, stored);
        }
    }

    // The first versions kept a total per day and no sets. Clearing the
    // history clears those too.
    let has_cleared_totals = sent.sessions.is_empty() && cleared_at.is_some();
    if is_recounted || has_cleared_totals {
        sent.day_totals = day_totals(&sent.sessions);
    }

    if sent.deleted_session_ids.is_empty() {
        sent.deleted_session_ids
            .clone_from(&stored.deleted_session_ids);
    }
    if sent.history_cleared_at.is_none() {
        sent.history_cleared_at
            .clone_from(&stored.history_cleared_at);
    }
    put_back_settings(&mut sent.preferences, &stored.preferences);
}

/// These versions send their settings with every set, and cannot say how old
/// any of them is. One that a newer version has changed stays as it was, and
/// the rest are as they were sent.
fn put_back_settings(sent: &mut Value, stored: &Value) {
    let Some(times) = stored.get(CHANGED_AT).and_then(Value::as_object) else {
        return;
    };
    let Some(sent) = sent.as_object_mut() else {
        return;
    };
    if sent.contains_key(CHANGED_AT) {
        return;
    }
    for name in times.keys() {
        if let Some(value) = stored.get(name) {
            sent.insert(name.clone(), value.clone());
        }
    }
    sent.insert(CHANGED_AT.to_string(), Value::Object(times.clone()));
}

/// Whether the count is now the one that was stored, and not the one sent.
fn put_back_in_session(sent: &mut WorkoutSessionPayload, stored: &WorkoutSessionPayload) -> bool {
    if stored.edited_at.is_some() {
        sent.clone_from(stored);
        return true;
    }
    if sent.rep_marks.is_empty() {
        let reps = usize::try_from(sent.reps).unwrap_or_default();
        sent.rep_marks = stored.rep_marks.iter().copied().take(reps).collect();
    }
    sent.in_health |= stored.in_health;
    false
}

fn is_cleared(session: &WorkoutSessionPayload, cleared_at: Option<NaiveDateTime>) -> bool {
    match (wall_clock(&session.date), cleared_at) {
        (Some(date), Some(cleared_at)) => date <= cleared_at,
        _ => false,
    }
}

fn day_totals(sessions: &[WorkoutSessionPayload]) -> BTreeMap<String, i64> {
    let mut totals = BTreeMap::new();
    for session in sessions {
        if let Some(date) = wall_clock(&session.date) {
            *totals
                .entry(date.format("%Y-%m-%d").to_string())
                .or_insert(0) += session.reps;
        }
    }
    totals
}

#[cfg(test)]
mod tests {
    use proptest::collection::{btree_map, hash_set, vec};
    use proptest::option;
    use proptest::prelude::*;
    use proptest::test_runner::RngSeed;

    use super::*;
    use crate::workout::{RepMark, SessionSource};

    /// The same cases every time, so a failure here is one anyone can repeat.
    fn repeatable() -> ProptestConfig {
        ProptestConfig {
            cases: 512,
            rng_seed: RngSeed::Fixed(20_261_223),
            failure_persistence: None,
            ..ProptestConfig::default()
        }
    }

    /// Everything only a newer app can say about one set.
    #[derive(Debug, Clone)]
    struct Extras {
        marks: Vec<(u8, u16)>,
        is_edited: bool,
        in_health: bool,
    }

    fn extras() -> impl Strategy<Value = Extras> {
        (
            vec((45u8..=100, 0u16..100), 0..12),
            any::<bool>(),
            any::<bool>(),
        )
            .prop_map(|(marks, is_edited, in_health)| Extras {
                marks,
                is_edited,
                in_health,
            })
    }

    /// Set `number`, done on a day of its own. The same number is the same
    /// set wherever it turns up.
    fn set(number: u32, reps: i64) -> WorkoutSessionPayload {
        WorkoutSessionPayload {
            id: format!("set-{number}"),
            date: format!("2026-12-{:02}T07:00:00.000", number + 1),
            reps,
            source: SessionSource::Live,
            duration: Some(30_000_000),
            average_rep_duration: None,
            manual_adjustments: 0,
            effort_score: None,
            latest_heart_rate: None,
            active_calories: None,
            rep_marks: Vec::new(),
            edited_at: None,
            in_health: false,
        }
    }

    /// Often the same few counts, so that one going up and another going down
    /// by as much comes up too.
    fn reps() -> impl Strategy<Value = i64> {
        prop_oneof![1i64..4, 1i64..40]
    }

    /// One setting as each version has it. The last is one that older
    /// versions have never heard of, and is left out while it is on.
    const SETTINGS: [&str; 4] = [
        "remindersEnabled",
        "reminderHour",
        "trainingPlan",
        "watchEnabled",
    ];

    /// Settings as an older app sends them.
    fn sent_settings() -> impl Strategy<Value = Value> {
        (any::<bool>(), 0..24, option::of(1..80)).prop_map(|(is_on, hour, best)| {
            serde_json::json!({
                "remindersEnabled": is_on,
                "reminderHour": hour,
                "trainingPlan": best.map(|best| serde_json::json!({"base": best})),
            })
        })
    }

    /// Settings as a newer app stores them, where it has changed some.
    fn stored_settings() -> impl Strategy<Value = Value> {
        (sent_settings(), any::<bool>(), any::<[bool; 4]>()).prop_map(
            |(mut settings, is_watch_on, is_changed)| {
                if !is_watch_on {
                    settings["watchEnabled"] = false.into();
                }
                let times: serde_json::Map<_, _> = SETTINGS
                    .iter()
                    .zip(is_changed)
                    .filter(|(name, is_changed)| {
                        // Only a newer app can have switched the watch off.
                        *is_changed || (**name == "watchEnabled" && !is_watch_on)
                    })
                    .map(|(name, _)| ((*name).to_string(), "2026-12-19T07:00:00.000Z".into()))
                    .collect();
                if !times.is_empty() {
                    settings[CHANGED_AT] = times.into();
                }
                settings
            },
        )
    }

    fn snapshot(sessions: Vec<WorkoutSessionPayload>) -> WorkoutSnapshotPayload {
        WorkoutSnapshotPayload {
            day_totals: day_totals(&sessions),
            sessions,
            preferences: serde_json::json!({"trainingPlan": null}),
            updated_at: None,
            last_synced_at: None,
            deleted_session_ids: Vec::new(),
            history_cleared_at: None,
        }
    }

    /// A snapshot an older app could have sent.
    fn sent() -> impl Strategy<Value = WorkoutSnapshotPayload> {
        (btree_map(0u32..12, reps(), 0..10), sent_settings()).prop_map(|(sets, settings)| {
            let mut snapshot = snapshot(
                sets.into_iter()
                    .map(|(number, reps)| set(number, reps))
                    .collect(),
            );
            snapshot.preferences = settings;
            snapshot
        })
    }

    /// A snapshot a newer app could have stored: nothing deleted or cleared
    /// is still among its sets.
    fn stored() -> impl Strategy<Value = WorkoutSnapshotPayload> {
        (
            btree_map(0u32..12, (reps(), extras()), 0..10),
            hash_set(0u32..12, 0..4),
            option::of(1u32..12),
            stored_settings(),
        )
            .prop_map(|(sets, deleted, cleared_day, settings)| {
                let sessions = sets
                    .into_iter()
                    .filter(|(number, _)| !deleted.contains(number))
                    .filter(|(number, _)| cleared_day.is_none_or(|day| number + 1 > day))
                    .map(|(number, (reps, extras))| {
                        let mut session = set(number, reps);
                        session.rep_marks = extras
                            .marks
                            .into_iter()
                            .take(usize::try_from(reps).unwrap_or_default())
                            .map(|(depth, tenths)| RepMark(depth, tenths))
                            .collect();
                        session.edited_at = extras
                            .is_edited
                            .then(|| "2026-12-20T09:00:00.000Z".to_string());
                        session.in_health = extras.in_health;
                        session
                    })
                    .collect();
                let mut snapshot = snapshot(sessions);
                snapshot.deleted_session_ids = deleted
                    .into_iter()
                    .map(|number| format!("set-{number}"))
                    .collect();
                snapshot.history_cleared_at =
                    cleared_day.map(|day| format!("2026-12-{day:02}T12:00:00.000"));
                snapshot.preferences = settings;
                snapshot
            })
    }

    /// The same training, with everything an older app has no words for gone.
    fn as_an_older_app_sends(snapshot: &WorkoutSnapshotPayload) -> WorkoutSnapshotPayload {
        let mut sent = snapshot.clone();
        sent.deleted_session_ids.clear();
        sent.history_cleared_at = None;
        for session in &mut sent.sessions {
            session.rep_marks.clear();
            session.edited_at = None;
            session.in_health = false;
        }
        let settings = sent.preferences.as_object_mut().expect("settings by name");
        settings.remove(CHANGED_AT);
        settings.remove("watchEnabled");
        sent
    }

    fn json(snapshot: &WorkoutSnapshotPayload) -> serde_json::Value {
        serde_json::to_value(snapshot).expect("a snapshot is always valid JSON")
    }

    fn ids(sessions: &[WorkoutSessionPayload]) -> Vec<&str> {
        sessions.iter().map(|session| session.id.as_str()).collect()
    }

    proptest! {
        #![proptest_config(repeatable())]

        /// Someone who has only ever used older versions must not be able to
        /// tell that any of this exists.
        #[test]
        fn nothing_changes_while_only_older_apps_are_in_use(
            before in sent(), after in sent(),
        ) {
            let mut kept = after.clone();
            put_back(&mut kept, &before);
            prop_assert_eq!(json(&kept), json(&after));
        }

        /// An older app reads what is stored when it opens and sends it
        /// straight back. That has to cost nothing.
        #[test]
        fn opening_an_older_app_loses_nothing(stored in stored()) {
            let mut kept = as_an_older_app_sends(&stored);
            put_back(&mut kept, &stored);
            prop_assert_eq!(json(&kept), json(&stored));
        }

        /// Neither a reminder moved on an older app nor one moved on a newer
        /// one may undo a plan made on the other.
        #[test]
        fn each_setting_changed_on_a_newer_app_stays_and_no_other_does(
            sent in sent(), stored in stored(),
        ) {
            let mut kept = sent.clone();
            put_back(&mut kept, &stored);

            let times = stored.preferences.get(CHANGED_AT);
            for name in SETTINGS {
                let is_changed = times.is_some_and(|times| times.get(name).is_some());
                let from = if is_changed { &stored } else { &sent };
                prop_assert_eq!(kept.preferences.get(name), from.preferences.get(name), "{}", name);
            }
            prop_assert_eq!(kept.preferences.get(CHANGED_AT), times);
        }

        #[test]
        fn a_deleted_or_cleared_set_stays_gone_and_no_other_does(
            sent in sent(), stored in stored(),
        ) {
            let mut kept = sent.clone();
            put_back(&mut kept, &stored);

            let cleared_at = stored.history_cleared_at.as_deref().and_then(wall_clock);
            let expected: Vec<&str> = sent
                .sessions
                .iter()
                .filter(|session| !stored.deleted_session_ids.contains(&session.id))
                .filter(|session| !is_cleared(session, cleared_at))
                .map(|session| session.id.as_str())
                .collect();
            prop_assert_eq!(ids(&kept.sessions), expected);
            prop_assert_eq!(&kept.deleted_session_ids, &stored.deleted_session_ids);
            prop_assert_eq!(&kept.history_cleared_at, &stored.history_cleared_at);
        }

        /// Friends race on these, so they have to match the sets.
        #[test]
        fn the_days_always_add_up_to_the_sets(sent in sent(), stored in stored()) {
            let mut kept = sent;
            put_back(&mut kept, &stored);
            prop_assert_eq!(&kept.day_totals, &day_totals(&kept.sessions));
        }

        /// The limits a newer app is held to still hold afterwards.
        #[test]
        fn no_set_ends_up_with_more_marks_than_reps(sent in sent(), stored in stored()) {
            let mut kept = sent;
            put_back(&mut kept, &stored);
            for session in &kept.sessions {
                let marks = i64::try_from(session.rep_marks.len()).unwrap_or(i64::MAX);
                prop_assert!(marks <= session.reps);
            }
        }

        #[test]
        fn doing_it_twice_changes_nothing(sent in sent(), stored in stored()) {
            let mut once = sent;
            put_back(&mut once, &stored);
            let mut twice = once.clone();
            put_back(&mut twice, &stored);
            prop_assert_eq!(json(&twice), json(&once));
        }
    }

    /// Only what is missing is put back. Anything that was sent is newer.
    #[test]
    fn whatever_was_sent_stays_as_it_was_sent() {
        let mut stored = snapshot(vec![set(1, 3)]);
        stored.sessions[0].rep_marks = vec![RepMark(90, 20)];
        stored.deleted_session_ids = vec!["set-5".to_string()];
        stored.history_cleared_at = Some("2026-12-01T00:00:00.000".to_string());
        stored.preferences = serde_json::json!({
            "reminderHour": 7,
            "changedAt": {"reminderHour": "2026-12-01T00:00:00.000Z"},
        });

        let mut sent = snapshot(vec![set(1, 3)]);
        sent.sessions[0].rep_marks = vec![RepMark(95, 25)];
        sent.deleted_session_ids = vec!["set-6".to_string()];
        sent.history_cleared_at = Some("2026-12-01T12:00:00.000".to_string());
        sent.preferences = serde_json::json!({
            "reminderHour": 6,
            "changedAt": {"reminderHour": "2026-12-02T00:00:00.000Z"},
        });

        let mut kept = sent.clone();
        put_back(&mut kept, &stored);
        assert_eq!(json(&kept), json(&sent));
    }

    /// Friends would otherwise race on days nobody can add up.
    #[test]
    fn corrections_that_cancel_out_still_move_the_days() {
        let mut stored = snapshot(vec![set(1, 12), set(2, 8)]);
        for session in &mut stored.sessions {
            session.edited_at = Some("2026-12-20T09:00:00.000Z".to_string());
        }
        let mut kept = snapshot(vec![set(1, 10), set(2, 10)]);

        put_back(&mut kept, &stored);

        assert_eq!(kept.day_totals, day_totals(&stored.sessions));
    }

    #[test]
    fn a_count_put_right_on_an_older_app_keeps_the_marks_that_still_fit() {
        let mut before = set(1, 3);
        before.rep_marks = vec![RepMark(90, 20), RepMark(91, 21), RepMark(92, 22)];
        let mut kept = snapshot(vec![set(1, 2)]);

        put_back(&mut kept, &snapshot(vec![before]));

        assert_eq!(kept.sessions[0].reps, 2);
        assert_eq!(
            kept.sessions[0].rep_marks,
            vec![RepMark(90, 20), RepMark(91, 21)]
        );
    }

    /// 1.0 kept a total for each day and no sets. There is nothing to tell
    /// how old those totals are, so clearing the history takes all of them.
    #[test]
    fn totals_without_sets_go_when_the_history_was_cleared() {
        let mut kept = snapshot(Vec::new());
        kept.day_totals.insert("2026-04-01".to_string(), 40);
        let untouched = kept.clone();

        put_back(&mut kept, &snapshot(Vec::new()));
        assert_eq!(kept.day_totals, untouched.day_totals);

        let mut cleared = snapshot(Vec::new());
        cleared.history_cleared_at = Some("2026-12-20T12:00:00.000".to_string());
        put_back(&mut kept, &cleared);
        assert!(kept.day_totals.is_empty());
    }
}
