/**
 * Exercises authenticated Worker routes against a disposable local D1.
 * Production Firebase verification remains untouched; the test-only verifier
 * exists solely in the feature-gated integration Worker build.
 */

import assert from "node:assert/strict";
import { mkdirSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { spawn } from "node:child_process";

const port = 8791;
const baseUrl = `http://127.0.0.1:${port}`;
const stateDirectory = ".wrangler/integration-state";
const config = join(stateDirectory, "wrangler.toml");
const readinessTimeoutMs = 10 * 60 * 1000;

/**
 * Never blocks: while Node is held up it cannot notice Wrangler closing an
 * idle connection, and the next request would go out on a dead one.
 */
function run(command, args) {
  return new Promise((resolve, reject) => {
    const child = spawn(command, args, { stdio: ["ignore", "pipe", "pipe"] });
    let stdout = "";
    let stderr = "";
    child.stdout.on("data", (chunk) => { stdout += chunk; });
    child.stderr.on("data", (chunk) => { stderr += chunk; });
    child.once("error", reject);
    child.once("close", (status) => {
      if (status === 0) resolve(stdout);
      else reject(new Error(`${command} failed:\n${stdout}\n${stderr}`));
    });
  });
}

/** What the local database holds, for the tables no route reads back. */
async function rows(sql) {
  const output = await run("wrangler", [
    "d1",
    "execute",
    "pushlog-integration",
    "--local",
    "--json",
    "--persist-to",
    stateDirectory,
    "--config",
    config,
    "--command",
    sql,
  ]);
  return JSON.parse(output)[0].results;
}

async function waitUntilReady(process) {
  const deadline = Date.now() + readinessTimeoutMs;
  while (Date.now() < deadline) {
    if (process.exitCode !== null) {
      throw new Error(`Wrangler exited before becoming ready (${process.exitCode}).`);
    }
    try {
      const response = await fetch(`${baseUrl}/health`);
      if (response.ok) return;
    } catch {
      // The socket is expected to reject while Wrangler builds the Worker.
    }
    await new Promise((resolve) => setTimeout(resolve, 500));
  }
  throw new Error(
    `Wrangler did not become ready within ${readinessTimeoutMs / 1000} seconds.`,
  );
}

/** The current time the way a token gives it. */
function seconds() {
  return Math.floor(Date.now() / 1000);
}

/** `issuedAt` is for a token that was not made just now. */
function auth(uid, issuedAt) {
  const token = issuedAt === undefined ? uid : `${uid}:${issuedAt}`;
  return { authorization: `Bearer test:${token}` };
}

async function request(path, {
  uid,
  issuedAt,
  method = "GET",
  body,
  headers = {},
  expectedStatus = 200,
} = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers: {
      ...(uid ? auth(uid, issuedAt) : {}),
      ...(body ? { "content-type": "application/json" } : {}),
      ...headers,
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  assert.equal(response.status, expectedStatus, `${method} ${path}`);
  if (expectedStatus === 304) {
    assert.equal(response.headers.get("cache-control"), "private, no-cache");
  } else {
    assert.equal(response.headers.get("x-content-type-options"), "nosniff");
    assert.equal(response.headers.get("cache-control"), "no-store");
  }
  const text = await response.text();
  return {
    response,
    body: text ? JSON.parse(text) : null,
  };
}

const clientContext = { dayKey: "2026-08-06", weekKey: "2026-08-03" };

function workoutSet(id, day, reps, extra = {}) {
  return {
    id,
    date: `${day}T07:00:00.000`,
    reps,
    source: "live",
    duration: 30_000_000,
    averageRepDuration: null,
    manualAdjustments: 0,
    effortScore: null,
    ...extra,
  };
}

function workoutLog(sessions, extra = {}) {
  const dayTotals = {};
  for (const { date, reps } of sessions) {
    const day = date.slice(0, 10);
    dayTotals[day] = (dayTotals[day] ?? 0) + reps;
  }
  return {
    dayTotals,
    sessions,
    preferences: {},
    updatedAt: null,
    lastSyncedAt: null,
    ...extra,
  };
}

/** Leaves `basedOn` out altogether when it is undefined, as older apps do. */
function saveFor(uid, snapshot, basedOn, expectedStatus = 202) {
  return request("/v1/workout-snapshot", {
    uid,
    method: "PUT",
    body: { snapshot, basedOn, clientContext },
    expectedStatus,
  });
}

async function readFor(uid) {
  const { body } = await request("/v1/workout-snapshot", { uid });
  return { snapshot: body.snapshot, hash: body.meta.contentHash };
}

/** The tables worked out from a snapshot have to say the same as it does. */
async function assertRowsMatch(uid) {
  const { snapshot } = await readFor(uid);
  const byId = (left, right) => (left.session_id < right.session_id ? -1 : 1);
  assert.deepEqual(
    await rows(
      `SELECT sync_id, session_id, occurred_at, reps, source, duration_us
       FROM workout_sessions WHERE uid = '${uid}' ORDER BY session_id`,
    ),
    snapshot.sessions.map((session) => ({
      sync_id: "current",
      session_id: session.id,
      occurred_at: session.date,
      reps: session.reps,
      source: session.source,
      duration_us: session.duration,
    })).sort(byId),
  );
  assert.deepEqual(
    await rows(
      `SELECT sync_id, day_key, reps
       FROM daily_scores WHERE uid = '${uid}' ORDER BY day_key`,
    ),
    Object.entries(snapshot.dayTotals).sort().map(([day, reps]) => ({
      sync_id: "current",
      day_key: day,
      reps,
    })),
  );
  const [stats] = await rows(
    `SELECT total_all_time FROM friend_stats WHERE uid = '${uid}'`,
  );
  assert.equal(
    stats.total_all_time,
    Object.values(snapshot.dayTotals).reduce((total, reps) => total + reps, 0),
  );
}

/** Neither phone may ever store over what the other has saved. */
async function twoPhonesOnePerson() {
  const morning = workoutSet("morning", "2026-08-05", 10);
  const evening = workoutSet("evening", "2026-08-06", 12);

  const first = await saveFor("dana", workoutLog([morning]), null);
  assert.equal(first.body.status, "stored");
  assert.equal((await readFor("dana")).hash, first.body.contentHash);

  // The other phone looked before anything was there.
  const blind = await saveFor("dana", workoutLog([evening]), null, 409);
  assert.equal(blind.body.error.code, "snapshot_changed");
  assert.deepEqual((await readFor("dana")).snapshot, workoutLog([morning]));

  const both = workoutLog([evening, morning]);
  const second = await saveFor("dana", both, first.body.contentHash);
  // And the first one has been left open since.
  await saveFor("dana", workoutLog([morning]), first.body.contentHash, 409);
  assert.deepEqual((await readFor("dana")).snapshot, both);
  await saveFor("dana", both, 7, 422);
  await assertRowsMatch("dana");

  // Both save in the same moment, built on the same copy.
  const answers = await Promise.all(["left", "right", "third"].map(async (id) => {
    const response = await fetch(`${baseUrl}/v1/workout-snapshot`, {
      method: "PUT",
      headers: { ...auth("dana"), "content-type": "application/json" },
      body: JSON.stringify({
        snapshot: workoutLog([workoutSet(id, "2026-08-07", 5), evening, morning]),
        basedOn: second.body.contentHash,
        clientContext,
      }),
    });
    return { id, status: response.status, body: await response.json() };
  }));
  assert.deepEqual(answers.map(({ status }) => status).sort(), [202, 409, 409]);
  const winner = answers.find(({ status }) => status === 202);
  const kept = await readFor("dana");
  assert.equal(kept.hash, winner.body.contentHash);
  assert.deepEqual(
    kept.snapshot.sessions.map(({ id }) => id),
    [winner.id, "evening", "morning"],
  );
  await assertRowsMatch("dana");
}

/** 1.2.0 sends back everything it can read, and leaves out the rest. */
async function anOlderAppAfterANewerOne() {
  const kept = workoutSet("kept", "2026-08-05", 3, {
    repMarks: [[93, 29], [91, 30], [88, 31]],
    inHealth: true,
  });
  const corrected = workoutSet("corrected", "2026-08-06", 8, {
    editedAt: "2026-08-06T09:00:00.000Z",
  });
  const preferences = {
    reminderHour: 7,
    trainingPlan: { createdAt: "2026-08-01T07:00:00.000", base: 20 },
    changedAt: { trainingPlan: "2026-08-05T07:00:00.000Z" },
  };
  const { hash } = await readFor("dana");
  const newer = await saveFor("dana", workoutLog([corrected, kept], {
    preferences,
    deletedSessionIds: ["mistake"],
    historyClearedAt: "2026-08-02T12:00:00.000",
  }), hash);

  const logged = workoutSet("logged-on-old", "2026-08-06", 9);
  await saveFor("dana", workoutLog([
    logged,
    workoutSet("corrected", "2026-08-06", 6),
    workoutSet("kept", "2026-08-05", 3),
    workoutSet("mistake", "2026-08-05", 50),
    workoutSet("before-clearing", "2026-08-02", 40),
  ], { preferences: { reminderHour: 6, trainingPlan: null } }), undefined);

  assert.deepEqual(
    (await readFor("dana")).snapshot,
    workoutLog([logged, corrected, kept], {
      preferences: { ...preferences, reminderHour: 6 },
      deletedSessionIds: ["mistake"],
      historyClearedAt: "2026-08-02T12:00:00.000",
    }),
  );
  await assertRowsMatch("dana");
  // The newer phone finds out before it stores anything over the older one.
  await saveFor("dana", workoutLog([corrected, kept]), newer.body.contentHash, 409);
}

/** Years of training: every row the snapshot may take up in D1. */
async function aVeryLongHistory() {
  const history = (sets) => workoutLog(Array.from({ length: sets }, (_, index) => {
    const day = new Date(Date.UTC(2023, 0, 1 + Math.floor(index / 4)));
    return workoutSet(
      `00000000000000000000000000${String(index).padStart(6, "0")}`,
      day.toISOString().slice(0, 10),
      20,
      { repMarks: Array.from({ length: 20 }, (_, rep) => [80 + rep, 25 + rep]) },
    );
  }));
  const long = history(4_800);
  assert.ok(JSON.stringify(long).length > 1_750_000);
  const { hash } = await readFor("dana");
  const stored = await saveFor("dana", long, hash);
  assert.deepEqual((await readFor("dana")).snapshot, long);
  await assertRowsMatch("dana");

  const tooLong = await saveFor("dana", history(5_600), stored.body.contentHash, 413);
  assert.equal(tooLong.body.error.code, "snapshot_too_large");

  // Taking most of it away again leaves nothing behind.
  await saveFor("dana", history(2), stored.body.contentHash);
  await assertRowsMatch("dana");
}

/** Nothing that was still signed in may bring back what was deleted. */
async function aDeletedAccountStaysDeleted() {
  const tables = ["users", "username_claims", "workout_snapshots", "workout_sessions",
    "daily_scores", "friend_stats", "weight_entries", "weight_settings", "devices"];
  const whatIsLeft = async () => {
    const [counts] = await rows(`SELECT ${tables
      .map((table) => `(SELECT COUNT(*) FROM ${table} WHERE uid = 'dana') AS ${table}`)
      .join(", ")}`);
    return tables.filter((table) => counts[table] > 0);
  };
  assert.deepEqual(await whatIsLeft(), tables.slice(0, 6));
  // Got its token a while ago, and has not heard.
  const otherPhone = { uid: "dana", issuedAt: seconds() - 600 };
  await request("/v1/account", { uid: "dana", method: "DELETE", expectedStatus: 204 });

  const history = workoutLog([workoutSet("old", "2026-08-06", 10)]);
  for (const [method, path, body] of [
    ["GET", "/v1/profile"],
    ["PUT", "/v1/profile"],
    ["PUT", "/v1/profile/username", { username: "dana" }],
    ["PUT", "/v1/workout-snapshot", { snapshot: history, basedOn: null, clientContext }],
    ["PUT", "/v1/workout-snapshot", { snapshot: history, clientContext }],
    ["PUT", "/v1/weight/entries", { recordedOn: "2026-08-06", weightGrams: 70000 }],
    ["PUT", "/v1/weight/settings", {
      unit: "kg", goal: "maintain", shareProgress: true, shareLatestWeight: true,
    }],
    ["PUT", "/v1/devices", { token: "integration-device-token", platform: "ios" }],
    ["GET", "/v1/friends"],
    ["POST", "/v1/friend-requests", { receiverUid: "bob" }],
    ["POST", "/v1/reports", { reportedUid: "bob", reason: "safety_concern" }],
  ]) {
    const refused = await request(path, { ...otherPhone, method, body, expectedStatus: 401 });
    assert.equal(refused.body.error.code, "account_deleted", `${method} ${path}`);
  }
  assert.deepEqual(await whatIsLeft(), []);
  // Asking again is fine, for a phone that never heard the first answer.
  await request("/v1/account", { ...otherPhone, method: "DELETE", expectedStatus: 204 });

  // An upload under way when the account goes, whichever gets there first.
  for (let round = 1; round <= 8; round += 1) {
    const signedIn = { uid: "dana", issuedAt: seconds() + round * 60 };
    await request("/v1/profile", signedIn);
    const upload = () => fetch(`${baseUrl}/v1/workout-snapshot`, {
      method: "PUT",
      headers: { ...auth("dana", signedIn.issuedAt), "content-type": "application/json" },
      body: JSON.stringify({ snapshot: history, basedOn: null, clientContext }),
    });
    await Promise.all([
      upload(),
      request("/v1/account", { ...signedIn, method: "DELETE", expectedStatus: 204 }),
      upload(),
    ]);
  }
  assert.deepEqual(await whatIsLeft(), []);

  // Anyone who signs in after that starts from nothing, and the other phone
  // still cannot put the old history there.
  const later = { uid: "dana", issuedAt: seconds() + 3_600 };
  const startedOver = await request("/v1/profile", later);
  assert.equal(startedOver.body.profile.username, null);
  await request("/v1/workout-snapshot", {
    ...otherPhone,
    method: "PUT",
    body: { snapshot: history, basedOn: null, clientContext },
    expectedStatus: 401,
  });
  await request("/v1/workout-snapshot", { ...later, expectedStatus: 404 });

  // It is remembered for a day, and no longer.
  await rows(
    `INSERT INTO deleted_accounts (uid, deleted_at)
     VALUES ('yesterday', ${seconds() - 23 * 3_600}), ('long-ago', ${seconds() - 25 * 3_600})`,
  );
  const timer = await fetch(`${baseUrl}/cdn-cgi/handler/scheduled`);
  assert.equal(timer.status, 200);
  assert.deepEqual(
    await rows("SELECT uid FROM deleted_accounts ORDER BY uid"),
    [{ uid: "alice" }, { uid: "dana" }, { uid: "yesterday" }],
  );
}

rmSync(stateDirectory, { force: true, recursive: true });
mkdirSync(stateDirectory, { recursive: true });
const projectDirectory = process.cwd();
writeFileSync(config, `
# Generated local-only configuration. It is kept under ignored disposable state.
name = "pushlog-api-integration"
main = "${join(projectDirectory, "src/entry.mjs")}"
compatibility_date = "2026-08-06"
compatibility_flags = ["nodejs_compat"]

[vars]
FIREBASE_PROJECT_ID = "pushlog-app"
ENVIRONMENT = "integration"

[[d1_databases]]
binding = "DB"
database_name = "pushlog-integration"
database_id = "150fa67b-ecf6-4833-a10a-2be0816e7678"
migrations_dir = "${join(projectDirectory, "migrations")}"

[build]
command = "cd ${projectDirectory} && ./scripts/install-worker-build.sh --release --features integration-test-auth"
`);
await run("wrangler", [
  "d1",
  "migrations",
  "apply",
  "pushlog-integration",
  "--local",
  "--persist-to",
  stateDirectory,
  "--config",
  config,
]);

const wrangler = spawn("wrangler", [
  "dev",
  "--local",
  "--port",
  String(port),
  "--persist-to",
  stateDirectory,
  "--config",
  config,
], { stdio: ["ignore", "pipe", "pipe"] });

let serverOutput = "";
wrangler.stdout.on("data", (chunk) => { serverOutput += chunk; });
wrangler.stderr.on("data", (chunk) => { serverOutput += chunk; });

try {
  await waitUntilReady(wrangler);

  await request("/v1/profile", { expectedStatus: 401 });
  await request("/health", { method: "POST", expectedStatus: 405 });

  for (const uid of ["alice", "bob", "charlie", "dana"]) {
    const profile = await request("/v1/profile", { uid });
    assert.equal(profile.body.profile.uid, uid);
    assert.equal(profile.body.profile.email, `${uid}@example.test`);
    assert.ok(profile.body.profile.updatedAt);
    await request("/v1/profile/username", {
      uid,
      method: "PUT",
      body: { username: uid },
    });
  }

  const invalidUsername = await request("/v1/profile/username", {
    uid: "alice",
    method: "PUT",
    body: { username: "!" },
    expectedStatus: 422,
  });
  assert.equal(invalidUsername.body.error.code, "invalid_username");
  const oversizedBody = await request("/v1/profile/username", {
    uid: "alice",
    method: "PUT",
    body: { username: "a".repeat(2_500_001) },
    expectedStatus: 413,
  });
  assert.equal(oversizedBody.body.error.code, "request_too_large");
  await request("/v1/friend-requests?direction=sideways", {
    uid: "alice",
    expectedStatus: 422,
  });
  await request("/v1/workout-snapshot", {
    uid: "charlie",
    expectedStatus: 404,
  });

  const search = await request("/v1/users/search?q=bo", { uid: "alice" });
  assert.deepEqual(search.body.profiles.map((profile) => profile.uid), ["bob"]);

  await request("/v1/friend-requests", {
    uid: "alice",
    method: "POST",
    body: { receiverUid: "bob" },
    expectedStatus: 201,
  });
  const incoming = await request("/v1/friend-requests?direction=incoming", { uid: "bob" });
  assert.deepEqual(incoming.body.requests.map((profile) => profile.uid), ["alice"]);
  assert.ok(incoming.body.requests[0].createdAt);
  await request("/v1/friend-requests/accept", {
    uid: "bob",
    method: "POST",
    body: { requesterUid: "alice" },
  });
  const friends = await request("/v1/friends?dayKey=2026-08-06&weekKey=2026-08-03", {
    uid: "alice",
  });
  assert.deepEqual(friends.body.friends.map((profile) => profile.uid), ["bob"]);

  const selfRequest = await request("/v1/friend-requests", {
    uid: "alice",
    method: "POST",
    body: { receiverUid: "alice" },
    expectedStatus: 422,
  });
  assert.equal(selfRequest.body.error.code, "invalid_friend");
  await request("/v1/friend-requests", {
    uid: "alice",
    method: "POST",
    body: { receiverUid: "charlie" },
    expectedStatus: 201,
  });
  await request("/v1/friend-requests/cancel", {
    uid: "alice",
    method: "POST",
    body: { receiverUid: "charlie" },
    expectedStatus: 204,
  });
  await request("/v1/friend-requests", {
    uid: "charlie",
    method: "POST",
    body: { receiverUid: "alice" },
    expectedStatus: 201,
  });
  await request("/v1/friend-requests/decline", {
    uid: "alice",
    method: "POST",
    body: { requesterUid: "charlie" },
    expectedStatus: 204,
  });

  const token = "integration-device-token";
  await request("/v1/devices", {
    uid: "alice",
    method: "PUT",
    body: { token, platform: "windows" },
    expectedStatus: 422,
  });
  await request("/v1/devices", {
    uid: "alice",
    method: "PUT",
    body: { token, platform: "ios" },
  });
  await request("/v1/devices", {
    uid: "alice",
    method: "DELETE",
    body: { token },
    expectedStatus: 204,
  });

  const snapshot = {
    dayTotals: { "2026-08-06": 12 },
    sessions: [{
      id: "session-1",
      date: "2026-08-06T08:00:00.000Z",
      reps: 12,
      source: "manual",
      duration: 1_000_000,
      averageRepDuration: 83_333,
      manualAdjustments: 0,
      effortScore: null,
    }],
    preferences: {},
    updatedAt: "2026-08-06T08:00:00.000Z",
    lastSyncedAt: null,
  };
  const bobSnapshot = structuredClone(snapshot);
  bobSnapshot.dayTotals["2026-08-06"] = 5;
  bobSnapshot.sessions[0].id = "session-bob-1";
  bobSnapshot.sessions[0].reps = 5;
  bobSnapshot.sessions[0].source = "live";
  bobSnapshot.sessions[0].manualAdjustments = 2;
  bobSnapshot.sessions[0].effortScore = 8;
  bobSnapshot.sessions[0].latestHeartRate = 142.5;
  bobSnapshot.sessions[0].activeCalories = 18.75;
  bobSnapshot.sessions[0].repMarks = [[93, 29], [91, 30], [88, 31], [0, 0], [0, 0]];
  const charlieSnapshot = structuredClone(snapshot);
  charlieSnapshot.dayTotals["2026-08-06"] = 25;
  charlieSnapshot.sessions[0].id = "session-charlie-1";
  charlieSnapshot.sessions[0].reps = 25;
  await request("/v1/workout-snapshot", {
    uid: "charlie",
    method: "PUT",
    body: {
      snapshot: charlieSnapshot,
      clientContext: { dayKey: "2026-08-06", weekKey: "2026-08-03" },
    },
    expectedStatus: 202,
  });
  // Charlie is already ahead when Bob adds them. Alice subsequently passes
  // Bob pairwise but remains second on Bob's three-person leaderboard.
  await request("/v1/friend-requests", {
    uid: "charlie",
    method: "POST",
    body: { receiverUid: "bob" },
    expectedStatus: 201,
  });
  await request("/v1/friend-requests/accept", {
    uid: "bob",
    method: "POST",
    body: { requesterUid: "charlie" },
  });
  await request("/v1/workout-snapshot", {
    uid: "bob",
    method: "PUT",
    body: {
      snapshot: bobSnapshot,
      clientContext: { dayKey: "2026-08-06", weekKey: "2026-08-03" },
    },
    expectedStatus: 202,
  });
  const friendActivity = await request("/v1/friends/bob", { uid: "alice" });
  assert.equal(friendActivity.body.profile.uid, "bob");
  assert.deepEqual(friendActivity.body.dayTotals, { "2026-08-06": 5 });
  // Friends see the count and how it was made, never what a body gave away.
  assert.deepEqual(friendActivity.body.sessions, [{
    id: "session-bob-1",
    date: "2026-08-06T08:00:00.000Z",
    reps: 5,
    source: "live",
    manualAdjustments: 2,
  }]);
  const bobStored = await request("/v1/workout-snapshot", { uid: "bob" });
  assert.deepEqual(bobStored.body.snapshot.sessions[0].repMarks, bobSnapshot.sessions[0].repMarks);
  assert.equal(friendActivity.body.preferences, undefined);
  // Bob has trained, has a name with Google and was here a moment ago. Friends
  // get to know the first two, and nobody else any of it.
  const bobToAStranger = {
    uid: "bob",
    displayName: null,
    photoUrl: null,
    username: "bob",
    usernameLower: "bob",
    todayCount: 0,
    weekCount: 0,
    totalAllTime: 0,
    bestDay: 0,
    streak: 0,
  };
  const trained = { weekCount: 5, totalAllTime: 5, bestDay: 5, streak: 1 };
  const bobToAFriend = { ...bobToAStranger, displayName: "bob", todayCount: 5, ...trained };
  assert.deepEqual(friendActivity.body.profile, bobToAFriend);
  const board = await request("/v1/friends?dayKey=2026-08-06&weekKey=2026-08-03", {
    uid: "alice",
  });
  assert.deepEqual(board.body.friends, [bobToAFriend]);
  const strangers = await request("/v1/users/search?q=bo", { uid: "dana" });
  assert.deepEqual(strangers.body.profiles, [bobToAStranger]);
  await request("/v1/friend-requests", {
    uid: "bob",
    method: "POST",
    body: { receiverUid: "dana" },
    expectedStatus: 201,
  });
  const asked = await request("/v1/friend-requests?direction=incoming", { uid: "dana" });
  const askedAt = asked.body.requests[0].createdAt;
  assert.ok(Date.now() - Date.parse(askedAt) < 60_000, "when they asked, not when they joined");
  assert.deepEqual(asked.body.requests, [{ ...bobToAStranger, createdAt: askedAt }]);
  await request("/v1/friend-requests/decline", {
    uid: "dana",
    method: "POST",
    body: { requesterUid: "bob" },
    expectedStatus: 204,
  });
  const hiddenFriendActivity = await request("/v1/friends/alice", {
    uid: "charlie",
    expectedStatus: 404,
  });
  assert.equal(hiddenFriendActivity.body.error.code, "friend_not_found");
  assert.ok(hiddenFriendActivity.response.headers.get("x-request-id"));
  await request("/v1/workout-snapshot", {
    uid: "alice",
    method: "PUT",
    body: {
      snapshot,
      clientContext: { dayKey: "2026-08-06", weekKey: "2026-08-03" },
    },
    expectedStatus: 202,
  });
  let bobNotifications;
  for (let attempt = 0; attempt < 20; attempt += 1) {
    bobNotifications = await request("/v1/notifications", { uid: "bob" });
    if (bobNotifications.body.notifications.length === 1) break;
    await new Promise((resolve) => setTimeout(resolve, 25));
  }
  assert.equal(bobNotifications.body.notifications.length, 1);
  const rankAwareCopy = [
    bobNotifications.body.notifications[0].title,
    bobNotifications.body.notifications[0].body,
  ].join(" ");
  assert.match(rankAwareCopy, /#2\b/, "actor should be second behind Charlie");
  assert.match(rankAwareCopy, /#3\b/, "recipient should drop to third");
  assert.match(rankAwareCopy, /8 reps\b/, "copy should retain the pairwise catch-up gap");
  assert.doesNotMatch(rankAwareCopy, /first place|the lead|leader|top spot|crown/i);
  await request("/v1/notifications", {
    uid: "bob",
    method: "POST",
    body: {
      notificationIds: [bobNotifications.body.notifications[0].notificationId],
    },
  });

  const unchanged = await request("/v1/workout-snapshot", {
    uid: "alice",
    method: "PUT",
    body: {
      snapshot,
      clientContext: { dayKey: "2026-08-06", weekKey: "2026-08-03" },
    },
  });
  assert.equal(unchanged.body.status, "unchanged");
  const stored = await request("/v1/workout-snapshot", { uid: "alice" });
  assert.deepEqual(stored.body.snapshot, snapshot);
  const etag = stored.response.headers.get("etag");
  assert.ok(etag);
  await request("/v1/workout-snapshot", {
    uid: "alice",
    headers: { "if-none-match": etag },
    expectedStatus: 304,
  });

  // Deletions, corrections and a cleared history travel with the snapshot so
  // the next device to sync cannot bring the old sessions back.
  const correctedSnapshot = structuredClone(snapshot);
  correctedSnapshot.sessions[0].reps = 11;
  correctedSnapshot.sessions[0].editedAt = "2026-08-06T09:00:00.000Z";
  correctedSnapshot.sessions[0].inHealth = true;
  correctedSnapshot.dayTotals["2026-08-06"] = 11;
  correctedSnapshot.deletedSessionIds = ["session-removed"];
  correctedSnapshot.historyClearedAt = "2026-08-01T00:00:00.000Z";
  await request("/v1/workout-snapshot", {
    uid: "alice",
    method: "PUT",
    body: {
      snapshot: correctedSnapshot,
      clientContext: { dayKey: "2026-08-06", weekKey: "2026-08-03" },
    },
    expectedStatus: 202,
  });
  const corrected = await request("/v1/workout-snapshot", { uid: "alice" });
  assert.deepEqual(corrected.body.snapshot, correctedSnapshot);

  await twoPhonesOnePerson();
  await anOlderAppAfterANewerOne();
  await aVeryLongHistory();

  const malformedSnapshot = await request("/v1/workout-snapshot", {
    uid: "alice",
    method: "PUT",
    body: { snapshot: { dayTotals: [], sessions: [] } },
    expectedStatus: 422,
  });
  assert.equal(malformedSnapshot.body.error.code, "invalid_snapshot");

  await run("wrangler", [
    "d1",
    "execute",
    "pushlog-integration",
    "--local",
    "--persist-to",
    stateDirectory,
    "--config",
    config,
    "--command",
    `INSERT INTO notification_events (
      uid, notification_id, type, title, body, source_sync_id,
      delivery_status, payload_json, created_at
    ) VALUES
      ('bob', 'delivered-push', 'engagement_reminder', 'Delivered',
       'Already presented by FCM', 'delivered-source', 'delivered', '{}',
       '2026-08-06T09:00:00.000Z'),
      ('bob', 'pending-push', 'engagement_reminder', 'Pending',
       'FCM delivery is still in flight', 'pending-source', 'pending', '{}',
       '2026-08-06T09:00:30.000Z'),
      ('bob', 'failed-fallback', 'engagement_reminder', 'Fallback',
       'FCM failed, so polling may present this', 'failed-source', 'failed', '{}',
       '2026-08-06T09:01:00.000Z');`,
  ]);
  const fallbackNotifications = await request("/v1/notifications", { uid: "bob" });
  assert.deepEqual(
    fallbackNotifications.body.notifications.map(({ notificationId }) => notificationId),
    ["failed-fallback"],
    "polling must omit delivered and in-flight push notifications",
  );
  await request("/v1/notifications", { uid: "alice" });
  await request("/v1/notifications", {
    uid: "alice",
    method: "POST",
    body: { notificationIds: [] },
    expectedStatus: 422,
  });
  await request("/v1/notifications", {
    uid: "alice",
    method: "POST",
    body: { notificationIds: ["missing-but-valid"] },
  });

  await request("/v1/weight/entries", { expectedStatus: 401 });
  const zeroGrams = await request("/v1/weight/entries", {
    uid: "alice",
    method: "PUT",
    body: { recordedOn: "2026-07-01", weightGrams: 0 },
    expectedStatus: 400,
  });
  assert.equal(zeroGrams.body.error.code, "invalid_weight");
  const tooHeavy = await request("/v1/weight/entries", {
    uid: "alice",
    method: "PUT",
    body: { recordedOn: "2026-07-01", weightGrams: 500000 },
    expectedStatus: 400,
  });
  assert.equal(tooHeavy.body.error.code, "invalid_weight");
  await request("/v1/weight/entries", {
    uid: "alice",
    method: "PUT",
    body: { recordedOn: "2026-07-01", weightGrams: 72500 },
  });
  await request("/v1/weight/entries", {
    uid: "alice",
    method: "PUT",
    body: { recordedOn: "2026-07-01", weightGrams: 73000 },
  });
  const replaced = await request("/v1/weight/entries", { uid: "alice" });
  assert.equal(replaced.body.entries.length, 1);
  assert.equal(replaced.body.entries[0].recordedOn, "2026-07-01");
  assert.equal(replaced.body.entries[0].weightGrams, 73000);

  // The board only answers for today, so its fixtures move with the clock.
  const dayKey = (daysAgo) =>
    new Date(Date.now() - daysAgo * 86_400_000).toISOString().slice(0, 10);
  const boardPath = `/v1/weight/friends?asOf=${dayKey(0)}`;
  const hiddenBeforeShare = await request(
    boardPath,
    { uid: "alice" },
  );
  assert.deepEqual(hiddenBeforeShare.body.entries, []);

  await request("/v1/weight/settings", {
    uid: "bob",
    method: "PUT",
    body: {
      unit: "kg",
      goal: "maintain",
      shareProgress: true,
      shareLatestWeight: false,
    },
  });
  await request("/v1/weight/entries", {
    uid: "bob",
    method: "PUT",
    body: { recordedOn: dayKey(25), weightGrams: 80000 },
  });
  await request("/v1/weight/entries", {
    uid: "bob",
    method: "PUT",
    body: { recordedOn: dayKey(6), weightGrams: 80100 },
  });
  await request("/v1/weight/settings", {
    uid: "alice",
    method: "PUT",
    body: {
      unit: "kg",
      goal: "maintain",
      shareProgress: true,
      shareLatestWeight: false,
    },
  });
  await request("/v1/weight/entries", {
    uid: "alice",
    method: "PUT",
    body: { recordedOn: dayKey(26), weightGrams: 70000 },
  });
  await request("/v1/weight/entries", {
    uid: "alice",
    method: "PUT",
    body: { recordedOn: dayKey(7), weightGrams: 69600 },
  });
  const ranked = await request(boardPath, {
    uid: "alice",
  });
  assert.deepEqual(
    ranked.body.entries.map((entry) => entry.uid),
    ["bob", "alice"],
  );
  assert.equal(ranked.body.entries[0].signedChangeGrams, 100);
  assert.equal(ranked.body.entries[0].weighInCount, 2);
  assert.equal(ranked.body.entries[0].latestWeightGrams, undefined);
  assert.equal(JSON.stringify(ranked.body.entries[0]).includes("latestWeightGrams"), false);

  await request("/v1/weight/settings", {
    uid: "bob",
    method: "PUT",
    body: {
      unit: "kg",
      goal: "maintain",
      shareProgress: true,
      shareLatestWeight: true,
    },
  });
  const withLatest = await request(boardPath, {
    uid: "alice",
  });
  assert.equal(withLatest.body.entries[0].latestWeightGrams, 80100);

  await request("/v1/weight/settings", {
    uid: "charlie",
    method: "PUT",
    body: {
      unit: "kg",
      goal: "lose",
      shareProgress: true,
      shareLatestWeight: true,
    },
  });
  await request("/v1/weight/entries", {
    uid: "charlie",
    method: "PUT",
    body: { recordedOn: dayKey(26), weightGrams: 70000 },
  });
  await request("/v1/weight/entries", {
    uid: "charlie",
    method: "PUT",
    body: { recordedOn: dayKey(7), weightGrams: 69000 },
  });
  const pastWindow = await request(
    `/v1/weight/friends?asOf=${dayKey(20)}`,
    { uid: "alice" },
  );
  assert.notEqual(pastWindow.body.asOf, dayKey(20));

  const withoutStranger = await request(boardPath, {
    uid: "alice",
  });
  assert.equal(
    withoutStranger.body.entries.some((entry) => entry.uid === "charlie"),
    false,
  );

  await request("/v1/weight", { method: "DELETE", expectedStatus: 401 });
  await request("/v1/weight", {
    uid: "charlie",
    method: "DELETE",
    expectedStatus: 204,
  });
  const charlieAfterReset = await request("/v1/weight/entries", {
    uid: "charlie",
  });
  assert.deepEqual(charlieAfterReset.body.entries, []);
  const charlieSettingsAfterReset = await request("/v1/weight/settings", {
    uid: "charlie",
  });
  assert.equal(charlieSettingsAfterReset.body.shareProgress, false);
  assert.equal(charlieSettingsAfterReset.body.shareLatestWeight, false);

  const searchAfterWeight = await request("/v1/users/search?q=bo", { uid: "alice" });
  assert.equal(JSON.stringify(searchAfterWeight.body).includes("weightGrams"), false);
  const activity = await request("/v1/friends/bob", { uid: "alice" });
  assert.equal(JSON.stringify(activity.body).includes("weightGrams"), false);
  assert.equal(JSON.stringify(activity.body).includes("signedChangeGrams"), false);

  const report = await request("/v1/reports", {
    uid: "alice",
    method: "POST",
    body: { reportedUid: "bob", reason: "safety_concern" },
    expectedStatus: 201,
  });
  assert.equal(report.body.status, "reported_and_blocked");
  const friendsAfterBlock = await request(
    "/v1/friends?dayKey=2026-08-06&weekKey=2026-08-03",
    { uid: "alice" },
  );
  assert.deepEqual(friendsAfterBlock.body.friends, []);
  const blockedFriendActivity = await request("/v1/friends/bob", {
    uid: "alice",
    expectedStatus: 404,
  });
  assert.equal(blockedFriendActivity.body.error.code, "friend_not_found");
  const searchAfterBlock = await request("/v1/users/search?q=bo", { uid: "alice" });
  assert.deepEqual(searchAfterBlock.body.profiles, []);
  const blockedRequest = await request("/v1/friend-requests", {
    uid: "bob",
    method: "POST",
    body: { receiverUid: "alice" },
    expectedStatus: 403,
  });
  assert.equal(blockedRequest.body.error.code, "connection_blocked");

  await request("/v1/friends", {
    uid: "alice",
    method: "DELETE",
    body: { friendUid: "bob" },
    expectedStatus: 204,
  });
  await request("/v1/account", {
    uid: "alice",
    method: "DELETE",
    expectedStatus: 204,
  });
  const weightAfterDelete = await request("/v1/weight/entries", { uid: "alice" });
  assert.deepEqual(weightAfterDelete.body.entries, []);
  await aDeletedAccountStaysDeleted();

  console.log("Worker integration routes passed.");
} catch (error) {
  console.error(serverOutput);
  throw error;
} finally {
  wrangler.kill("SIGTERM");
  await new Promise((resolve) => {
    if (wrangler.exitCode !== null) resolve();
    else wrangler.once("exit", resolve);
  });
}
