// Tests for the stage guard (lib/stage-guard.mjs): the CI key may only touch a
// universe/place pair on STAGE_TARGETS whose universe the public lookup reports
// as Private, never publishes to a build place, and lib/opencloud.mjs re-checks
// the pair on every request URL. Nothing here reaches the network: in-process
// fetch is replaced by a thrower, every guard case injects fetchImpl, the Open
// Cloud client cases use a recording stub and a dummy key, and the CLI cases run
// foreman.mjs with fetch stubbed through --import (a fake Open Cloud that only
// records) and a dummy key file, so a guard that slipped behind loadKey (or
// vanished) fails the test instead of calling Open Cloud.
//
// The key must never reach output or a record either: loadKey refuses a key with
// whitespace or control characters, request() redacts it from every error and
// from every answer as it is read (2xx included: task state, task.error, logs,
// output.results, the publish answer; as sent, JSON-escaped or \uXXXX-escaped),
// foreman's top-level print and record() redact it, rojo and the linters run
// without its environment variables, a source audit keeps `.key` out of foreman's
// output calls, every CLI run below FAILS if its stdout or stderr carries a dummy
// key (or either half of a split one) in any written form, and the echo cases
// also scan every file name and file under the game's releases/. probe --fingerprint
// goes the same guard path, sends luau/fingerprint.luau unchanged, carries --version
// to the URL as /versions/<n>/, and writes a file that never holds the key either, with
// probe's record (pair, version) for stage-diff. Both probe modes fail (exit 3, no file,
// an older file removed) unless the loaded place is the guarded pair and, with --version,
// that version. Before the guard, probe refuses unknown, repeated or stray flags and an
// output that aliases the key or an input (case, hard link, junction, symlink), sits in
// .secrets or pipeline, or is not .json; scratch-copy mutation controls prove the output
// guard and the stale-file removal are load-bearing.
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { createRequire, syncBuiltinESMExports } from "node:module";
import { fileURLToPath } from "node:url";
import {
  assertStageTarget, assertStagePair, StageGuardError, STAGE_TARGETS, PURPOSES, REFUSAL_EXIT_CODE, REFUSAL_MARKER, REQUEST_REFUSAL,
} from "../lib/stage-guard.mjs";
import * as OC from "../lib/opencloud.mjs";
import { rojoBuild, childEnv, KEY_ENV_VARS } from "../lib/build.mjs";
import { runSelene, runStyluaCheck, runStyluaFormat } from "../lib/lint.mjs";

// This process never holds a real key: the loadKey cases below set dummy values
// of their own, and the CLI children get an environment without these two.
delete process.env.ROBLOX_OPENCLOUD_KEY;
delete process.env.ROBLOX_OPENCLOUD_KEY_FILE;
globalThis.fetch = async () => { throw new Error("network is disabled in stage-guard tests"); };

const HERE = path.dirname(fileURLToPath(import.meta.url));
const PIPELINE = path.resolve(HERE, "..");
const FOREMAN = path.join(PIPELINE, "foreman.mjs");
const GAMES = path.resolve(PIPELINE, "..", "games");
const POLICY = "the CI key never touches a live or unverified experience";
const TEST_U = 94771938, TEST_P = 210134422;
const HF_U = 10767863521, HF_P = 111785691949117;
const TRAVERSAL = "210134422/../../../999/places/888";
const BUILD_PLACE = `place ${HF_P} is a build place; Foreman never publishes to it`;

let failures = 0;
function check(label, cond, extra = "") {
  if (cond) console.log(`  PASS  ${label}`);
  else { console.log(`  FAIL  ${label} ${extra}`); failures++; }
}
const show = (v) => (typeof v === "string" ? JSON.stringify(v) : Array.isArray(v) ? `[${v.map(show)}]`
  : v && typeof v === "object" ? `{ toString() -> ${JSON.stringify(String(v))} }` : String(v));
/** The ways a secret can be written in output or a JSON file: as is, JSON-escaped,
 * with `\/`, and as \uXXXX escapes. A leak check looks for all of them. */
const jsonForm = (s) => JSON.stringify(s).slice(1, -1);
const unicodeForm = (s) => [...s].map((c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, "0")}`).join("");
const secretForms = (s) => [...new Set([s, jsonForm(s), jsonForm(s).replaceAll("/", "\\/"), unicodeForm(s)])];

/** A fetch double: records every call, answers with `respond(url, init)`. */
function fakeFetch(respond) {
  const calls = [];
  const fn = async (url, init) => { calls.push({ url, init }); return respond(url, init); };
  fn.calls = calls;
  return fn;
}
const reply = (status, body) => ({
  ok: status >= 200 && status < 300,
  status,
  text: async () => (typeof body === "string" ? body : JSON.stringify(body)),
});
const universe = (id, privacyType, extra = {}) => reply(200, { data: [{ id, name: "x", privacyType, ...extra }] });
const privateEcho = () => fakeFetch((url) => universe(Number(new URL(url).searchParams.get("ids")), "Private"));

async function outcome(u, p, fetchImpl, opts = {}) {
  try { return { ok: true, value: await assertStageTarget(u, p, { fetchImpl, ...opts }) }; }
  catch (err) { return { ok: false, err }; }
}
const refused = (o, frag, kind) => !o.ok && o.err instanceof StageGuardError && o.err.message.includes(POLICY)
  && o.err.exitCode === REFUSAL_EXIT_CODE && (!frag || o.err.message.includes(frag)) && (!kind || o.err.kind === kind);

console.log("stage targets");
check("exactly the two granted universe -> place pairs; Hold Fast's is a build place",
  JSON.stringify(Object.entries(STAGE_TARGETS).map(([u, t]) => [u, t.placeId, t.buildPlace]).sort())
    === JSON.stringify([["10767863521", HF_P, true], ["94771938", TEST_P, false]]));
check("STAGE_TARGETS and its entries are frozen", Object.isFrozen(STAGE_TARGETS) && Object.values(STAGE_TARGETS).every(Object.isFrozen));
check("purposes are publish and luau, frozen", JSON.stringify(PURPOSES) === JSON.stringify(["publish", "luau"]) && Object.isFrozen(PURPOSES));
check("refusal exit code is 5", REFUSAL_EXIT_CODE === 5);
check("refusal marker is FOREMAN STAGE GUARD:", REFUSAL_MARKER === "FOREMAN STAGE GUARD:");

console.log("\nbad universe refused offline — fetch never called");
for (const bad of [123, "123", 94771939, 0, -94771938, 1.5, "94771938x", " 94771938", " ", "", null, undefined, NaN, "1e8", 2 ** 60, [TEST_U], "94771938/../1"]) {
  const f = privateEcho();
  const o = await outcome(bad, TEST_P, f);
  check(`universe ${show(bad)} refused without a lookup`, refused(o, null, "universe") && f.calls.length === 0, o.ok ? "(passed)" : `calls=${f.calls.length} ${o.err?.message}`);
}
{
  const f = privateEcho();
  const o = await outcome(123, 1, f);
  check("non-target message says why", refused(o, "refusing: universe 123 is not a stage target", "universe") && f.calls.length === 0, o.err?.message);
  const g = privateEcho();
  const q = await outcome("94771938x", TEST_P, g);
  check("malformed universe message says why", refused(q, "is not a valid universe id", "universe") && g.calls.length === 0, q.err?.message);
}

console.log("\nbad place refused offline — fetch never called");
for (const bad of [210134423, "210134423", HF_P, "0210134422", " 210134422", "210134422 ", 1.5, 0, -TEST_P, null, undefined, NaN, "2.1e8", [TEST_P], { toString: () => "210134422" }, TRAVERSAL, "210134422%2f..%2f999", "210134422/"]) {
  const f = privateEcho();
  const o = await outcome(TEST_U, bad, f);
  check(`place ${show(bad)} refused without a lookup`, refused(o, "is not the stage place of universe 94771938", "universe") && f.calls.length === 0, o.ok ? "(passed)" : `calls=${f.calls.length} ${o.err?.message}`);
}
{
  const f = privateEcho();
  const o = await outcome(TEST_U, TRAVERSAL, f);
  check("(a) traversal placeId refused with zero fetch", refused(o, `place ${JSON.stringify(TRAVERSAL)} is not the stage place of universe 94771938`, "universe") && f.calls.length === 0, o.err?.message);
}
for (const [u, p] of [[TEST_U, HF_P], [HF_U, TEST_P], ["94771938", "111785691949117"]]) {
  for (const purpose of PURPOSES) {
    const f = privateEcho();
    const o = await outcome(u, p, f, { purpose });
    check(`(b) mismatched pair ${show(u)}/${show(p)} (${purpose}) refused with zero fetch`, refused(o, `place ${p} is not the stage place of universe ${u}`, "universe") && f.calls.length === 0, o.ok ? "(passed)" : `calls=${f.calls.length} ${o.err?.message}`);
  }
}

console.log("\nbuild place: never a publish target, still a Luau target");
for (const [u, p, opts, label] of [
  [HF_U, HF_P, { purpose: "publish" }, "purpose publish"],
  ["10767863521", "111785691949117", { purpose: "publish" }, "purpose publish, string ids"],
  [HF_U, HF_P, {}, "no purpose given (defaults to publish)"],
]) {
  const f = privateEcho();
  const o = await outcome(u, p, f, opts);
  check(`Hold Fast pair, ${label} -> refused offline (universe)`, refused(o, BUILD_PLACE, "universe") && f.calls.length === 0, o.ok ? "(passed)" : `calls=${f.calls.length} ${o.err?.message}`);
}
{
  let err = null;
  try { assertStagePair(HF_U, HF_P); } catch (e) { err = e; }
  check("assertStagePair defaults to publish and refuses the build place", err instanceof StageGuardError && err.message.includes(BUILD_PLACE) && err.kind === "universe");
  const ok = assertStagePair(HF_U, HF_P, { purpose: "luau" });
  check("assertStagePair allows Luau on the build place, canonical Numbers", ok.universeId === HF_U && ok.placeId === HF_P && ok.target === STAGE_TARGETS["10767863521"]);
  const t = assertStagePair(String(TEST_U), String(TEST_P));
  check("assertStagePair allows publish on the test experience", t.universeId === TEST_U && t.placeId === TEST_P);
}
for (const bad of ["Publish", "write", "", null, 1]) {
  const f = privateEcho();
  const o = await outcome(TEST_U, TEST_P, f, { purpose: bad });
  check(`unknown purpose ${show(bad)} throws before any lookup`, !o.ok && o.err instanceof TypeError && f.calls.length === 0, o.ok ? "(passed)" : `${o.err?.name} calls=${f.calls.length}`);
}

console.log("\n(7) a rejected value leads with its type unless it is a string or a number");
for (const [label, fn, frag] of [
  ["array universe", () => assertStagePair([TEST_U], TEST_P), `refusing: universe array [${TEST_U}] is not a valid universe id`],
  ["array place", () => assertStagePair(TEST_U, [TEST_P]), `refusing: place array [${TEST_P}] is not the stage place of universe ${TEST_U}`],
  ["object place with a toString()", () => assertStagePair(TEST_U, { toString: () => String(TEST_P) }), `refusing: place object {} is not the stage place of universe ${TEST_U}`],
  ["object universe", () => assertStagePair({ id: TEST_U }, TEST_P), `refusing: universe object {"id":${TEST_U}} is not a valid universe id`],
  ["long object, cut at 48 characters", () => assertStagePair({ a: "x".repeat(100) }, TEST_P), `universe object {"a":"${"x".repeat(42)}... is not a valid universe id`],
  ["cyclic object", () => { const o = {}; o.self = o; return assertStagePair(o, TEST_P); }, "universe object (unserializable) is not a valid universe id"],
  ["bigint", () => assertStagePair(BigInt(TEST_U), TEST_P), `universe bigint ${TEST_U} is not a valid universe id`],
  ["boolean", () => assertStagePair(true, TEST_P), "universe boolean true is not a valid universe id"],
  ["function", () => assertStagePair(() => TEST_U, TEST_P), "universe function is not a valid universe id"],
  ["string stays quoted", () => assertStagePair("94771938x", TEST_P), 'universe "94771938x" is not a valid universe id'],
  ["number stays bare", () => assertStagePair(1.5, TEST_P), "universe 1.5 is not a valid universe id"],
  ["array purpose", () => assertStagePair(TEST_U, TEST_P, { purpose: ["publish"] }), 'unknown purpose array ["publish"]'],
]) {
  let err = null;
  try { fn(); } catch (e) { err = e; }
  check(`${label}: ${JSON.stringify(frag)}`, err !== null && err.message.includes(frag), err?.message ?? "(no error)");
}

console.log("\nPrivate stage pair passes, canonical Numbers come back");
for (const [u, p, purpose, label] of [
  [TEST_U, TEST_P, "publish", "test experience"],
  [TEST_U, TEST_P, "luau", "test experience"],
  ["10767863521", "111785691949117", "luau", "Hold Fast, while Private"],
  [HF_U, HF_P, "luau", "Hold Fast, while Private"],
]) {
  const f = privateEcho();
  const o = await outcome(u, p, f, { purpose });
  check(`${show(u)}/${show(p)} ${purpose}, Private -> passes`, o.ok && o.value.universeId === Number(u) && o.value.placeId === Number(p)
    && typeof o.value.universeId === "number" && typeof o.value.placeId === "number" && o.value.label === label
    && o.value.privacyType === "Private" && o.value.purpose === purpose, o.err?.message);
  const call = f.calls[0];
  const url = call ? new URL(call.url) : null;
  check(`${show(u)} one lookup to develop.roblox.com multiget`, f.calls.length === 1 && url?.origin === "https://develop.roblox.com" && url.pathname === "/v1/universes/multiget" && url.searchParams.get("ids") === String(u));
  const headers = Object.keys(call?.init?.headers ?? {}).map((h) => h.toLowerCase());
  check(`${show(u)} lookup carries no key or credentials, follows no redirect`, !headers.includes("x-api-key") && !headers.includes("authorization") && !headers.includes("cookie") && call?.init?.method === "GET" && call?.init?.redirect === "error");
}

console.log("\nanything else fails closed");
const cases = [
  ["Public", () => universe(HF_U, "Public"), "is Public", "live_publish"],
  ["Friends", () => universe(HF_U, "Friends"), "is Friends", "live_publish"],
  ["privacyType missing", () => universe(HF_U, undefined), "is unknown (privacy lookup", "transient"],
  ["privacyType not a plain word", () => universe(HF_U, "Private; ok"), "is unknown (privacy lookup", "transient"],
  ["privacyType unrecognised", () => universe(HF_U, "Archived"), "is unknown (privacy lookup returned privacyType Archived", "transient"],
  ["HTTP 500", () => reply(500, "oops"), "is unknown (privacy lookup answered HTTP 500", "transient"],
  ["HTTP 401", () => reply(401, { errors: [] }), "HTTP 401", "transient"],
  ["network error", () => { throw new TypeError("fetch failed"); }, "is unknown (privacy lookup failed: fetch failed", "transient"],
  ["mismatched id", () => universe(TEST_U, "Private"), "answered for universe 94771938", "transient"],
  ["id as string mismatch", () => universe("107678635210", "Private"), "is unknown", "transient"],
  ["bad JSON", () => reply(200, "<html>not json"), "invalid JSON", "transient"],
  ["empty data", () => reply(200, { data: [] }), "no universe", "transient"],
  ["no data field", () => reply(200, { errors: [{ code: 0 }] }), "no universe", "transient"],
  ["null body", () => reply(200, "null"), "no universe", "transient"],
  ["response without text()", () => ({ ok: true, status: 200 }), "is unknown", "transient"],
];
for (const [label, respond, frag, kind] of cases) {
  const o = await outcome(HF_U, HF_P, fakeFetch(respond), { purpose: "luau" });
  check(`${label} -> refused (${kind})`, refused(o, frag, kind), o.ok ? "(passed)" : `${o.err?.kind} ${o.err?.message}`);
}
{
  const o = await outcome(TEST_U, TEST_P, fakeFetch(() => universe(TEST_U, "Public")));
  check("test experience turned Public -> refused", refused(o, "refusing: universe 94771938 is Public", "live_publish"), o.err?.message);
}
{
  const o = await outcome(TEST_U, TEST_P, "not a function");
  check("no fetch implementation -> refused", refused(o, "is unknown (privacy lookup failed", "transient"), o.err?.message);
}

console.log("\nopencloud.mjs — (e) ids must be plain digits, URLs must stay under the API prefix");
// From here to the last check the suite runs inside one try/finally that removes tmp, so a crash
// anywhere below never leaves a %TEMP%/stage-guard-* folder of dummy keys behind.
let tmp = "";
try {
tmp = fs.mkdtempSync(path.join(os.tmpdir(), "stage-guard-"));
const KEY = "dummy-key-for-tests-not-real";
/** The SMB loopback aliases of a local drive path: \\localhost\C$\..., \\127.0.0.1\C$\..., \\?\UNC\localhost\C$\... */
const uncForms = (p) => {
  const m = /^([A-Za-z]):\\(.*)$/.exec(p);
  return m ? [`\\\\localhost\\${m[1]}$\\${m[2]}`, `\\\\127.0.0.1\\${m[1]}$\\${m[2]}`, `\\\\?\\UNC\\localhost\\${m[1]}$\\${m[2]}`] : [];
};
/** UNC cases run only where the loopback admin share answers; else they print SKIP. */
const uncOk = process.platform === "win32" && fs.existsSync("\\\\localhost\\C$\\") && uncForms(tmp).length === 3 && uncForms(tmp).every((u) => fs.existsSync(u));
const UNC_OUT = "the output must be on a local drive (no UNC or device path)";
const ocCalls = [];
const taskPath = (u, p) => `universes/${u}/places/${p}/luau-execution-sessions/s1/tasks/t1`;
let ocReply = () => reply(200, { path: taskPath(TEST_U, TEST_P), state: "COMPLETE", versionNumber: 7 });
globalThis.fetch = async (url, init) => {
  ocCalls.push({ url: String(url), init });
  return ocReply(String(url), init);
};
/** null when fn rejects offline (no request) with a message containing frag and, if
 * given, of class cls and (a StageGuardError, exit 5) of refusal kind `kind`. */
async function rejectsOffline(fn, frag, cls, kind) {
  const before = ocCalls.length;
  try { await fn(); } catch (e) {
    const ok = ocCalls.length === before && (!frag || e.message.includes(frag)) && (!cls || e instanceof cls)
      && (!kind || (e instanceof StageGuardError && e.kind === kind && e.exitCode === REFUSAL_EXIT_CODE));
    return ok ? null : `${e.name}${e.kind ? `(${e.kind})` : ""}: ${e.message} (requests +${ocCalls.length - before})`;
  }
  return `(resolved; requests +${ocCalls.length - before})`;
}
const rbxl = path.join(tmp, "dummy.rbxl");
fs.writeFileSync(rbxl, "not a place");
const BAD_IDS = [TRAVERSAL, "94771938x", "-1", "1e5", 1.5, -3, " 1", "1 ", "", null, undefined, ["1"], "%2e%2e", "１２", "1/2"];
const GIVEN_BAD = BAD_IDS.filter((v) => v !== undefined && v !== null); // placeVersion is optional
for (const [label, call, bads = BAD_IDS] of [
  ["publishPlace universeId", (bad) => OC.publishPlace(KEY, bad, TEST_P, rbxl)],
  ["publishPlace placeId", (bad) => OC.publishPlace(KEY, TEST_U, bad, rbxl)],
  ["createLuauTask universeId", (bad) => OC.createLuauTask(KEY, bad, TEST_P, "return 1")],
  ["createLuauTask placeId", (bad) => OC.createLuauTask(KEY, TEST_U, bad, "return 1")],
  ["createLuauTask placeVersion", (bad) => OC.createLuauTask(KEY, TEST_U, TEST_P, "return 1", { placeVersion: bad }), GIVEN_BAD],
  ["runLuau placeId", (bad) => OC.runLuau(KEY, TEST_U, bad, "return 1", { intervalMs: 0 })],
]) {
  const problems = [];
  for (const bad of bads) {
    const p = await rejectsOffline(() => call(bad), "must be plain digits", StageGuardError, "request");
    if (p) problems.push(`${show(bad)}: ${p}`);
  }
  check(`${label}: ${bads.length} non-digit values refused before any request (StageGuardError, kind request, exit 5)`, problems.length === 0, problems.join("; "));
}
{
  // An argument-order slip (the key where an id belongs) must not print the key.
  let err = null;
  try { await OC.publishPlace(KEY, KEY, TEST_P, rbxl); } catch (e) { err = e; }
  check("an id refusal never shows the rejected value (the key passed as universeId)",
    err instanceof StageGuardError && err.kind === "request" && !err.message.includes(KEY) && err.message.startsWith(`${REQUEST_REFUSAL} publishPlace: universeId must be plain digits`), err?.message);
}
for (const [label, fn, frag] of [
  ["logs path with ..", () => OC.fetchLuauLogs(KEY, { path: `universes/${TEST_U}/places/${TEST_P}/../../../../universes/v1/999/places/888` }), "traversal"],
  ["logs path with %2e%2e", () => OC.fetchLuauLogs(KEY, { path: `universes/${TEST_U}/%2e%2e/%2E%2E/x` }), "traversal"],
  ["logs path with a backslash", () => OC.fetchLuauLogs(KEY, { path: `universes/${TEST_U}\\..\\x` }), "traversal"],
  ["logs path outside the Luau API", () => OC.fetchLuauLogs(KEY, { path: "users/1" }), "is not under"],
  ["logs path without a place", () => OC.fetchLuauLogs(KEY, { path: `universes/${TEST_U}/x` }), "does not name a universe and place"],
  ["poll path with ..", () => OC.pollLuauTask(KEY, { state: "QUEUED", path: "universes/1/../../x" }, { intervalMs: 0 }), "traversal"],
]) {
  const p = await rejectsOffline(fn, frag, StageGuardError, "request");
  check(`${label} refused before any request (StageGuardError, kind request, exit 5)`, p === null, p ?? "");
}

console.log("\nopencloud.mjs — request() choke point: only a stage pair, never a publish to a build place");
const CHOKE = "[Open Cloud client check on the request URL]";
for (const [label, fn, frag] of [
  ["publishPlace to 123/1", () => OC.publishPlace(KEY, 123, 1, rbxl), "universe 123 is not a stage target"],
  ["publishPlace to 123456/654321 (the review's mutation target)", () => OC.publishPlace(KEY, 123456, 654321, rbxl), "universe 123456 is not a stage target"],
  ["publishPlace to a mismatched pair", () => OC.publishPlace(KEY, TEST_U, HF_P, rbxl), `place ${HF_P} is not the stage place of universe ${TEST_U}`],
  ["publishPlace to the build place", () => OC.publishPlace(KEY, HF_U, HF_P, rbxl), BUILD_PLACE],
  ["publishPlace as Saved to the build place", () => OC.publishPlace(KEY, HF_U, HF_P, rbxl, { publish: false }), BUILD_PLACE],
  ["createLuauTask on 123/1", () => OC.createLuauTask(KEY, 123, 1, "return 1"), "universe 123 is not a stage target"],
  ["createLuauTask on a mismatched pair", () => OC.createLuauTask(KEY, HF_U, TEST_P, "return 1"), `place ${TEST_P} is not the stage place of universe ${HF_U}`],
  ["runLuau on 123456/654321", () => OC.runLuau(KEY, 123456, 654321, "return 1", { intervalMs: 0 }), "universe 123456 is not a stage target"],
  ["pollLuauTask on a task.path for another pair", () => OC.pollLuauTask(KEY, { state: "QUEUED", path: taskPath(123456, 654321) }, { intervalMs: 0 }), "universe 123456 is not a stage target"],
  ["fetchLuauLogs on a task.path for another pair", () => OC.fetchLuauLogs(KEY, { path: taskPath(TEST_U, 1) }), `place 1 is not the stage place of universe ${TEST_U}`],
  ["pollLuauTask on another pair, not a task endpoint either (the pair is named first)", () => OC.pollLuauTask(KEY, { state: "QUEUED", path: "universes/123456/places/654321/user-restrictions/1" }, { intervalMs: 0 }), "universe 123456 is not a stage target"],
]) {
  const p = await rejectsOffline(fn, frag, StageGuardError, "universe");
  check(`${label} -> StageGuardError (kind universe, exit 5) before any request`, p === null, p ?? "");
}
{
  let err = null;
  try { await OC.publishPlace(KEY, 123, 1, rbxl); } catch (e) { err = e; }
  check("choke-point refusal is exit 5, kind universe, and says where it was caught",
    err instanceof StageGuardError && err.exitCode === REFUSAL_EXIT_CODE && err.kind === "universe" && err.message.startsWith("refusing:") && err.message.includes(CHOKE) && err.message.includes(POLICY), err?.message);
}
{
  // A server answer that points the poll at another place must not get the key.
  ocCalls.length = 0;
  ocReply = () => reply(200, { path: taskPath(123456, 654321), state: "QUEUED" });
  let err = null;
  try { await OC.runLuau(KEY, TEST_U, TEST_P, "return 1", { intervalMs: 0 }); } catch (e) { err = e; }
  check("runLuau: a create response redirecting the poll to another pair is refused; only the create request went out",
    err instanceof StageGuardError && err.message.includes("universe 123456 is not a stage target") && ocCalls.length === 1
      && ocCalls[0].url === `https://apis.roblox.com/cloud/v2/universes/${TEST_U}/places/${TEST_P}/luau-execution-session-tasks`, `${err?.message} ${JSON.stringify(ocCalls.map((x) => x.url))}`);
  ocReply = () => reply(200, { path: taskPath(TEST_U, TEST_P), state: "COMPLETE", versionNumber: 7 });
}
{
  ocCalls.length = 0;
  const res = await OC.publishPlace(KEY, TEST_U, TEST_P, rbxl);
  const c = ocCalls[0];
  check("control: publishPlace on the test experience builds the documented URL, no redirects",
    res?.versionNumber === 7 && ocCalls.length === 1 && c.url === `https://apis.roblox.com/universes/v1/${TEST_U}/places/${TEST_P}/versions?versionType=Published`
      && c.init.redirect === "error" && c.init.headers["x-api-key"] === KEY, JSON.stringify(ocCalls.map((x) => x.url)));
  ocCalls.length = 0;
  await OC.createLuauTask(KEY, String(HF_U), String(HF_P), "return 1", { placeVersion: 7 });
  check("control: createLuauTask on the Hold Fast pair (Luau on a build place) builds the documented URL",
    ocCalls.length === 1 && ocCalls[0].url === `https://apis.roblox.com/cloud/v2/universes/${HF_U}/places/${HF_P}/versions/7/luau-execution-session-tasks`, JSON.stringify(ocCalls.map((x) => x.url)));
  ocCalls.length = 0;
  ocReply = () => reply(200, { path: taskPath(HF_U, HF_P), state: "COMPLETE", output: { results: [1] } });
  const run = await OC.runLuau(KEY, HF_U, HF_P, "return 1", { intervalMs: 0 });
  check("control: runLuau on the Hold Fast pair creates, then reads logs from the same pair",
    run.results?.[0] === 1 && ocCalls.length === 2 && ocCalls.every((x) => x.url.startsWith(`https://apis.roblox.com/cloud/v2/universes/${HF_U}/places/${HF_P}/`)), JSON.stringify(ocCalls.map((x) => x.url)));
}
ocReply = () => reply(200, { path: taskPath(TEST_U, TEST_P), state: "COMPLETE", versionNumber: 7 });

console.log("\nopencloud.mjs — (5) request() takes only the endpoints Foreman uses, and only their methods");
const LUAU = `https://apis.roblox.com/cloud/v2/universes/${TEST_U}/places/${TEST_P}`;
const HF_LUAU = `https://apis.roblox.com/cloud/v2/universes/${HF_U}/places/${HF_P}`;
const PUB = `https://apis.roblox.com/universes/v1/${TEST_U}/places/${TEST_P}`;
const LP = "/cloud/v2/universes/", PP = "/universes/v1/";
const shortUrl = (u) => String(u).replace("https://apis.roblox.com", "").replace(`/universes/${TEST_U}/places/${TEST_P}`, "/universes/U/places/P");
const urlOutcome = (method, url, prefix) => { try { OC.assertSafeUrl(method, url, prefix); return null; } catch (e) { return e; } };
for (const [method, url, prefix] of [
  ["POST", `${LUAU}/luau-execution-session-tasks`, LP],
  ["GET", `${LUAU}/luau-execution-session-tasks`, LP],
  ["POST", `${HF_LUAU}/versions/7/luau-execution-session-tasks`, LP],
  ["GET", `${LUAU}/luau-execution-sessions/s1/tasks/t1`, LP],
  ["GET", `${LUAU}/luau-execution-sessions/s1/tasks/t1/logs`, LP],
  ["GET", `${HF_LUAU}/versions/7/luau-execution-sessions/s-1_a/tasks/t.2/logs`, LP],
  ["POST", `${PUB}/versions?versionType=Published`, PP],
  ["POST", `${PUB}/versions?versionType=Saved`, PP],
]) {
  const e = urlOutcome(method, url, prefix);
  check(`allowed: ${method} ${shortUrl(url)}`, e === null, e?.message);
}
for (const [method, url, prefix, frag] of [
  ["POST", `${LUAU}/luau-execution-sessions/s1/tasks/t1`, LP, "method POST is not allowed on a Luau execution task endpoint (allowed: GET)"],
  ["POST", `${LUAU}/luau-execution-sessions/s1/tasks/t1/logs`, LP, "method POST is not allowed"],
  ["PATCH", `${LUAU}/luau-execution-session-tasks`, LP, "method PATCH is not allowed"],
  ["DELETE", `${LUAU}/luau-execution-sessions/s1/tasks/t1`, LP, "method DELETE is not allowed"],
  ["get", `${LUAU}/luau-execution-sessions/s1/tasks/t1`, LP, "method (invalid) is not allowed"],
  ["GET", `${PUB}/versions?versionType=Published`, PP, "method GET is not allowed on the place-version publish endpoint (allowed: POST)"],
  ["GET", `${LUAU}/luau-execution-session-tasks/t1`, LP, "the URL is not a Luau execution task endpoint"],
  ["GET", `${LUAU}/luau-execution-sessions/s1`, LP, "the URL is not a Luau execution task endpoint"],
  ["GET", `${LUAU}/luau-execution-sessions/s1/tasks`, LP, "the URL is not a Luau execution task endpoint"],
  ["GET", `${LUAU}/luau-execution-sessions/s1/tasks/t1/logs/x`, LP, "the URL is not a Luau execution task endpoint"],
  ["GET", `${LUAU}/luau-execution-sessions//tasks/t1`, LP, "the URL is not a Luau execution task endpoint"],
  ["PATCH", `${LUAU}/user-restrictions/1`, LP, "the URL is not a Luau execution task endpoint"],
  ["GET", LUAU, LP, "the URL is not a Luau execution task endpoint"],
  ["GET", `${LUAU}/versions/7`, LP, "the URL is not a Luau execution task endpoint"],
  ["POST", `${LUAU}/versions/x/luau-execution-session-tasks`, LP, "the URL is not a Luau execution task endpoint"],
  ["GET", `${LUAU}/luau-execution-sessions/s1/tasks/t1?view=FULL`, LP, "the URL is not a Luau execution task endpoint"],
  ["POST", `${PUB}/versions`, PP, "the URL is not the place-version publish endpoint"],
  ["POST", `${PUB}/versions?versionType=Published&x=1`, PP, "the URL is not the place-version publish endpoint"],
  ["POST", `${PUB}/versions/3?versionType=Published`, PP, "the URL is not the place-version publish endpoint"],
  ["POST", `${PUB}?versionType=Published`, PP, "the URL is not the place-version publish endpoint"],
  ["POST", `${PUB}/luau-execution-session-tasks`, PP, "the URL is not the place-version publish endpoint"],
  ["GET", `${LUAU}/luau-execution-sessions/s%31/tasks/t1`, LP, "percent-encoding"],
  ["GET", `${LUAU}/luau-execution-sessions/s1/tasks/t1%2Flogs`, LP, "percent-encoding"],
  ["GET", `${LUAU}/luau-execution-sessions/s 1/tasks/t1`, LP, "percent-encoding"],
  ["GET", `${LUAU}/luau-execution-sessions/sé1/tasks/t1`, LP, "percent-encoding"],
  ["POST", `${LUAU}/./luau-execution-session-tasks`, LP, "not in canonical form"],
  ["POST", `https://user@apis.roblox.com/cloud/v2/universes/${TEST_U}/places/${TEST_P}/luau-execution-session-tasks`, LP, "not in canonical form"],
  ["POST", `https://apis.roblox.com:443/cloud/v2/universes/${TEST_U}/places/${TEST_P}/luau-execution-session-tasks`, LP, "not in canonical form"],
  ["POST", `https://APIS.roblox.com/cloud/v2/universes/${TEST_U}/places/${TEST_P}/luau-execution-session-tasks`, LP, "not in canonical form"],
  ["POST", `${LUAU}/luau-execution-session-tasks#x`, LP, "not in canonical form"],
  ["POST", `http://apis.roblox.com/cloud/v2/universes/${TEST_U}/places/${TEST_P}/luau-execution-session-tasks`, LP, "is not under https://apis.roblox.com/cloud/v2/universes/"],
  ["POST", `${LUAU}/luau-execution-session-tasks`, PP, "is not under https://apis.roblox.com/universes/v1/"],
  ["POST", "not a url", LP, "the URL does not parse"],
  ["POST", `${LUAU}/luau-execution-session-tasks`, "cloud", "no expected API prefix"],
]) {
  const e = urlOutcome(method, url, prefix);
  check(`refused (request, exit 5): ${method} ${shortUrl(url)} -> ${frag}`,
    e instanceof StageGuardError && e.kind === "request" && e.exitCode === REFUSAL_EXIT_CODE && e.message.startsWith(`${REQUEST_REFUSAL} `)
      && e.message.includes(frag) && e.message.includes(POLICY) && e.message.endsWith(CHOKE), e?.message ?? "(allowed)");
}
for (const [label, fn] of [
  ["pollLuauTask on a task.path of the pair that is not a task", () => OC.pollLuauTask(KEY, { state: "QUEUED", path: `universes/${TEST_U}/places/${TEST_P}/luau-execution-session-tasks/t1` }, { intervalMs: 0 })],
  ["pollLuauTask on a task.path with a query", () => OC.pollLuauTask(KEY, { state: "QUEUED", path: `${taskPath(TEST_U, TEST_P)}?x=1` }, { intervalMs: 0 })],
  ["pollLuauTask on a task.path with percent-encoding", () => OC.pollLuauTask(KEY, { state: "QUEUED", path: `universes/${TEST_U}/places/${TEST_P}/luau-execution-sessions/s1/tasks/t%31` }, { intervalMs: 0 })],
  ["fetchLuauLogs on a task.path under another API of the pair", () => OC.fetchLuauLogs(KEY, { path: `universes/${TEST_U}/places/${TEST_P}/user-restrictions/1` })],
  ["fetchLuauLogs on a task.path that is the create endpoint", () => OC.fetchLuauLogs(KEY, { path: `universes/${HF_U}/places/${HF_P}/luau-execution-session-tasks` })],
]) {
  const p = await rejectsOffline(fn, REQUEST_REFUSAL, StageGuardError, "request");
  check(`${label} -> StageGuardError (kind request, exit 5) before any request`, p === null, p ?? "");
}
{
  ocCalls.length = 0;
  const done = await OC.pollLuauTask(KEY, { state: "QUEUED", path: `universes/${HF_U}/places/${HF_P}/versions/7/luau-execution-sessions/s1/tasks/t1` }, { intervalMs: 0 });
  const logs = await OC.fetchLuauLogs(KEY, { path: taskPath(TEST_U, TEST_P) });
  check("control: a task path and its logs (with and without a version) are read with GET",
    done?.state === "COMPLETE" && Array.isArray(logs) && ocCalls.length === 2 && ocCalls.every((x) => x.init.method === "GET")
      && ocCalls[0].url === `${HF_LUAU}/versions/7/luau-execution-sessions/s1/tasks/t1` && ocCalls[1].url === `${LUAU}/luau-execution-sessions/s1/tasks/t1/logs`, JSON.stringify(ocCalls.map((x) => `${x.init.method} ${x.url}`)));
}

console.log("\nopencloud.mjs — (3) runLuau rethrows a refusal from the logs read instead of skipping it");
{
  for (const [label, path_, kind, frag] of [
    ["another pair", taskPath(123456, 654321), "universe", "universe 123456 is not a stage target"],
    ["the same pair, not a task endpoint", `universes/${TEST_U}/places/${TEST_P}/luau-execution-session-tasks/t1`, "request", `${REQUEST_REFUSAL} the URL is not a Luau execution task endpoint`],
  ]) {
    ocCalls.length = 0;
    ocReply = () => reply(200, { path: path_, state: "COMPLETE", output: { results: [1] } });
    let err = null;
    try { await OC.runLuau(KEY, TEST_U, TEST_P, "return 1", { intervalMs: 0 }); } catch (e) { err = e; }
    check(`create answers COMPLETE with a task path on ${label} -> StageGuardError (kind ${kind}, exit 5); only the create request went out`,
      err instanceof StageGuardError && err.kind === kind && err.exitCode === REFUSAL_EXIT_CODE && err.message.includes(frag) && ocCalls.length === 1 && ocCalls[0].init.method === "POST", `${err?.message} ${JSON.stringify(ocCalls.map((x) => x.url))}`);
  }
  ocCalls.length = 0;
  ocReply = (url) => (url.endsWith("/logs") ? reply(500, "logs are down") : reply(200, { path: taskPath(TEST_U, TEST_P), state: "COMPLETE", output: { results: [2] } }));
  const run = await OC.runLuau(KEY, TEST_U, TEST_P, "return 1", { intervalMs: 0 });
  check("control: a logs read that fails with HTTP 500 stays best-effort (results kept, logs empty)",
    run.results?.[0] === 2 && run.logs.length === 0 && ocCalls.length === 2, JSON.stringify(ocCalls.map((x) => x.url)));
  ocReply = () => reply(200, { path: taskPath(TEST_U, TEST_P), state: "COMPLETE", versionNumber: 7 });
}

console.log("\nopencloud.mjs — (1) loadKey refuses a key with whitespace or control characters, value never shown");
const SPLIT_A = "splitKeyHalfA7Qx9Lm2Vw", SPLIT_B = "splitKeyHalfB4Rt8Kp1Zn";
const WS_REFUSAL = "API key (file or ROBLOX_OPENCLOUD_KEY) contains whitespace or control characters (a line break?); refusing to use it (value not shown)";
const noHalves = (text) => !String(text).includes(SPLIT_A) && !String(text).includes(SPLIT_B);
const loadOutcome = (arg) => { try { return { ok: true, value: OC.loadKey(arg) }; } catch (err) { return { ok: false, err }; } };
const noKeyFile = path.join(tmp, "no-such-key-file");
for (const [label, inner, viaEnv = true] of [
  ["an inner CRLF", "\r\n"], ["an inner LF", "\n"], ["an inner CR", "\r"], ["an inner space", " "], ["an inner tab", "\t"],
  ["an inner NUL", "\0", false], ["an inner DEL", "\x7f"], ["a non-ASCII letter", "é"], ["a zero-width space", "​"], ["a no-break space", " "],
]) {
  const file = path.join(tmp, "ws-key");
  fs.writeFileSync(file, `${SPLIT_A}${inner}${SPLIT_B}\r\n`);
  const o = loadOutcome(file);
  check(`key file with ${label}: refused with the fixed message, neither half shown`,
    !o.ok && o.err.message === WS_REFUSAL && noHalves(o.err.stack), o.ok ? "(accepted)" : o.err.message);
  if (viaEnv) {
    process.env.ROBLOX_OPENCLOUD_KEY = `${SPLIT_A}${inner}${SPLIT_B}`;
    const e = loadOutcome(noKeyFile);
    delete process.env.ROBLOX_OPENCLOUD_KEY;
    check(`ROBLOX_OPENCLOUD_KEY with ${label}: refused with the fixed message, neither half shown`,
      !e.ok && e.err.message === WS_REFUSAL && noHalves(e.err.stack), e.ok ? "(accepted)" : e.err.message);
  }
}
{
  const file = path.join(tmp, "clean-key");
  fs.writeFileSync(file, `﻿${KEY}\r\n`);
  const o = loadOutcome(file);
  check("control: a key file with a BOM and a trailing CRLF loads, trimmed", o.ok && o.value === KEY, o.err?.message);
  process.env.ROBLOX_OPENCLOUD_KEY = `  ${KEY}\r\n`;
  const e = loadOutcome(noKeyFile);
  delete process.env.ROBLOX_OPENCLOUD_KEY;
  check("control: ROBLOX_OPENCLOUD_KEY with outer whitespace loads, trimmed", e.ok && e.value === KEY, e.err?.message);
  process.env.ROBLOX_OPENCLOUD_KEY = " \r\n\t ";
  const w = loadOutcome(file);
  delete process.env.ROBLOX_OPENCLOUD_KEY;
  check("ROBLOX_OPENCLOUD_KEY holding only whitespace is refused, not skipped for the file", !w.ok && w.err.message.includes("only whitespace"), w.ok ? "(accepted)" : w.err.message);
  check("redactKeys replaces every key loadKey returned, and nothing else",
    OC.redactKeys(`a${KEY}b${KEY}`) === "a[key redacted]b[key redacted]" && OC.redactKeys("nothing to hide") === "nothing to hide" && OC.redactKeys(`${SPLIT_A}`) === SPLIT_A);
}

console.log("\nopencloud.mjs — (1) request() redacts the key from every error it rethrows");
{
  // Never given to loadKey: request() has to redact it on its own.
  const KEY2 = "dummy-unregistered-key-R3dact";
  const headerOf = (init) => Object.entries(init?.headers ?? {}).find(([h]) => h.toLowerCase() === "x-api-key")?.[1];
  const recorder = globalThis.fetch;
  let err = null;
  globalThis.fetch = async (url, init) => {
    ocCalls.push({ url: String(url), init });
    throw new TypeError(`Headers.append: "${headerOf(init)}" is an invalid header value.`, { cause: new Error(`inner ${headerOf(init)}`) });
  };
  try { await OC.createLuauTask(KEY2, TEST_U, TEST_P, "return 1"); } catch (e) { err = e; }
  globalThis.fetch = recorder;
  check("a fetch error quoting the key (as the platform's header error does) comes back redacted, cause included, no cause object",
    err instanceof Error && !(err instanceof StageGuardError) && !err.message.includes(KEY2) && !String(err.stack).includes(KEY2)
      && err.message.includes("is an invalid header value") && err.message.includes("(inner [key redacted])") && err.cause === undefined, err?.message);
  ocReply = (url, init) => reply(403, { message: `invalid api key ${headerOf(init)}` });
  err = null;
  try { await OC.publishPlace(KEY2, TEST_U, TEST_P, rbxl); } catch (e) { err = e; }
  check("an Open Cloud error body echoing the key is redacted in .body and .message",
    err instanceof OC.OpenCloudError && err.status === 403 && !err.body.includes(KEY2) && !err.message.includes(KEY2) && err.body.includes("invalid api key [key redacted]"), err?.message);
  ocReply = () => reply(500, `${"x".repeat(1990)}${KEY2}tail`);
  err = null;
  try { await OC.publishPlace(KEY2, TEST_U, TEST_P, rbxl); } catch (e) { err = e; }
  check("a key straddling the 2000-character body cut is redacted before the cut",
    err instanceof OC.OpenCloudError && err.body.length === 2000 && !err.body.includes(KEY2.slice(0, 8)) && !err.message.includes(KEY2.slice(0, 8)), err?.body?.slice(-40));
  ocReply = () => ({ ok: true, status: 200, text: async () => { throw new Error(`body stream broke near ${KEY2}`); } });
  err = null;
  try { await OC.createLuauTask(KEY2, TEST_U, TEST_P, "return 1"); } catch (e) { err = e; }
  check("a body read error quoting the key is redacted", err instanceof Error && !err.message.includes(KEY2) && err.message.includes("body stream broke near [key redacted]"), err?.message);

  console.log("\nopencloud.mjs — (8) request() redacts every answer as it is read, 2xx included");
  // The review's case: a 200 whose task error (or state, logs, results, publish
  // answer) echoes the key must reach no caller unredacted.
  const holds = (v, k) => secretForms(k).some((f) => JSON.stringify(v ?? null).includes(f) || String(v).includes(f));
  ocReply = (url, init) => reply(200, { versionNumber: 7, note: `published by ${headerOf(init)}`, [headerOf(init)]: [headerOf(init), { deep: headerOf(init) }] });
  const pub = await OC.publishPlace(KEY2, TEST_U, TEST_P, rbxl);
  check("a 200 publish answer echoing the key (in a value, an object key, nested) comes back redacted, the rest intact",
    !holds(pub, KEY2) && pub.versionNumber === 7 && pub.note === "published by [key redacted]" && pub["[key redacted]"]?.[1]?.deep === "[key redacted]", JSON.stringify(pub));
  let polls = 0;
  ocReply = (url, init) => {
    const k = headerOf(init);
    if (url.endsWith("/luau-execution-session-tasks")) return reply(200, { path: taskPath(TEST_U, TEST_P), state: "QUEUED", user: k });
    if (url.endsWith("/logs")) return reply(200, { luauExecutionSessionTaskLogs: [{ messages: [`engine log ${k}`] }] });
    return reply(200, ++polls === 1 ? { path: taskPath(TEST_U, TEST_P), state: `PROCESSING ${k}` }
      : { path: taskPath(TEST_U, TEST_P), state: "FAILED", error: { code: "SCRIPT_ERROR", message: `auth ${k}` }, output: { results: [{ echo: k }] } });
  };
  ocCalls.length = 0;
  const ticks = [];
  const run = await OC.runLuau(KEY2, TEST_U, TEST_P, "return 1", { intervalMs: 0, onTick: (s) => ticks.push(s.state) });
  check("runLuau: a 200 poll state, task error, output.results and logs echoing the key all come back redacted",
    !holds(run, KEY2) && !holds(ticks, KEY2) && ticks.join("|") === "PROCESSING [key redacted]|FAILED" && run.error?.message === "auth [key redacted]"
      && run.results?.[0]?.echo === "[key redacted]" && run.logs[0] === "engine log [key redacted]" && ocCalls.length === 4, `${JSON.stringify(run)} ticks=${ticks}`);
  // A key with the characters JSON escapes, written the three ways a server may write it.
  const ESC = 'esc/Key"Quote\\Back-7Q';
  for (const [label, encode] of [["JSON-escaped", (t) => t], ["with \\/ escapes", (t) => t.replaceAll("/", "\\/")], ["\\uXXXX-escaped", (t) => t.split(jsonForm(ESC)).join(unicodeForm(ESC))]]) {
    ocReply = (url, init) => ({ ok: true, status: 200, text: async () => encode(JSON.stringify({ path: taskPath(TEST_U, TEST_P), state: "COMPLETE", error: { message: `auth ${headerOf(init)}` } })) });
    const task = await OC.createLuauTask(ESC, TEST_U, TEST_P, "return 1");
    check(`a 200 answer with a key that needs escaping, ${label}: decoded and redacted`, !holds(task, ESC) && task.error?.message === "auth [key redacted]" && task.state === "COMPLETE", JSON.stringify(task));
    ocReply = (url, init) => ({ ok: false, status: 401, text: async () => encode(JSON.stringify({ message: `bad key ${headerOf(init)}` })) });
    err = null;
    try { await OC.publishPlace(ESC, TEST_U, TEST_P, rbxl); } catch (e) { err = e; }
    check(`a 401 body with that key, ${label}: redacted in .body and .message`,
      err instanceof OC.OpenCloudError && !holds(err.body, ESC) && !holds(err.message, ESC) && err.body.includes("bad key [key redacted]"), err?.message);
  }
  ocReply = (url, init) => reply(200, `plain text answer ${headerOf(init)}`);
  const plain = await OC.createLuauTask(KEY2, TEST_U, TEST_P, "return 1");
  check("a 200 answer that is not JSON comes back as redacted text", plain === "plain text answer [key redacted]", JSON.stringify(plain));
  ocReply = () => reply(200, '{"__proto__": {"polluted": 1}, "state": "COMPLETE"}');
  const proto = await OC.createLuauTask(KEY2, TEST_U, TEST_P, "return 1");
  check("a \"__proto__\" key in an answer stays a plain own property (no prototype change)",
    Object.getPrototypeOf(proto) === Object.prototype && Object.hasOwn(proto, "__proto__") && proto.state === "COMPLETE" && ({}).polluted === undefined, JSON.stringify(proto));
  ocReply = () => reply(200, "");
  check("control: an empty 200 answer is null", (await OC.createLuauTask(KEY2, TEST_U, TEST_P, "return 1")) === null);
  const clean = { path: taskPath(TEST_U, TEST_P), state: "COMPLETE", output: { results: [{ ok: true, n: 3, list: [1, "a", null] }] } };
  ocReply = () => reply(200, clean);
  check("control: an answer without the key comes back unchanged", JSON.stringify(await OC.createLuauTask(KEY2, TEST_U, TEST_P, "return 1")) === JSON.stringify(clean));
  ocReply = () => reply(200, { path: taskPath(TEST_U, TEST_P), state: "COMPLETE", versionNumber: 7 });
  for (const bad of [`${SPLIT_A}\r\n${SPLIT_B}`, `${SPLIT_A} ${SPLIT_B}`, "", undefined, 42]) {
    ocCalls.length = 0;
    err = null;
    try { await OC.createLuauTask(bad, TEST_U, TEST_P, "return 1"); } catch (e) { err = e; }
    check(`a key ${show(typeof bad === "string" ? bad.replace(SPLIT_A, "<A>").replace(SPLIT_B, "<B>") : bad)} handed straight to the client is refused before fetch, value not shown`,
      err instanceof Error && ocCalls.length === 0 && err.message.startsWith("Open Cloud request not sent") && noHalves(err.message) && noHalves(err.stack), err?.message);
  }
  let platform = "";
  try { new Headers({ "x-api-key": `${SPLIT_A}\r\n${SPLIT_B}` }); } catch (e) { platform = e.message; }
  console.log(`  INFO  why: this Node's own header error ${platform.includes(SPLIT_A) ? "quotes the rejected value" : "does not quote the value (the refusals above still stand)"}`);
}

console.log("\n(6) rojo, selene and stylua run without the key's environment variables");
{
  const require = createRequire(import.meta.url);
  const cp = require("node:child_process");
  const real = { spawnSync: cp.spawnSync, execFileSync: cp.execFileSync };
  const saved = Object.fromEntries(["ROJO_BIN", "SELENE_BIN", "STYLUA_BIN"].map((k) => [k, process.env[k]]));
  const spawned = [];
  const keyVars = (env) => Object.keys(env ?? {}).filter((k) => KEY_ENV_VARS.some((v) => v.toUpperCase() === k.toUpperCase()));
  try {
    cp.spawnSync = (bin, args, opts) => { spawned.push({ via: `spawnSync ${args.join(" ")}`, env: opts?.env }); return { status: 0, stdout: "", stderr: "" }; };
    cp.execFileSync = (bin, args, opts) => {
      spawned.push({ via: `execFileSync ${args[0]}`, env: opts?.env });
      fs.writeFileSync(args[args.indexOf("--output") + 1], "fake rbxl");
      return "";
    };
    syncBuiltinESMExports();
    process.env.ROBLOX_OPENCLOUD_KEY = KEY;
    process.env.ROBLOX_OPENCLOUD_KEY_FILE = path.join(tmp, "some-key-file");
    process.env.ROJO_BIN = process.env.SELENE_BIN = process.env.STYLUA_BIN = process.execPath;
    rojoBuild(tmp, path.join(tmp, "out", "x.rbxl"), "x.project.json");
    runSelene(tmp);
    runStyluaCheck(tmp);
    runStyluaFormat(tmp);
  } finally {
    cp.spawnSync = real.spawnSync;
    cp.execFileSync = real.execFileSync;
    syncBuiltinESMExports();
    delete process.env.ROBLOX_OPENCLOUD_KEY;
    delete process.env.ROBLOX_OPENCLOUD_KEY_FILE;
    for (const [k, v] of Object.entries(saved)) { if (v === undefined) delete process.env[k]; else process.env[k] = v; }
  }
  check("rojoBuild, runSelene, runStyluaCheck and runStyluaFormat each spawn once with an explicit env",
    spawned.length === 4 && spawned.every((x) => x.env && typeof x.env === "object"), JSON.stringify(spawned.map((x) => x.via)));
  for (const x of spawned) check(`  ${x.via}: no ROBLOX_OPENCLOUD_KEY / ROBLOX_OPENCLOUD_KEY_FILE`, keyVars(x.env).length === 0, keyVars(x.env).join(", "));
  check("  the rest of the environment is kept (PATH)", spawned.every((x) => Object.keys(x.env ?? {}).some((k) => k.toUpperCase() === "PATH")));
  const env = childEnv({ roblox_openCloud_key: "x", Roblox_OpenCloud_Key_File: "y", KEEP_ME: "1" });
  check("childEnv drops the key variables in any letter case and keeps the rest", keyVars(env).length === 0 && env.KEEP_ME === "1" && process.env.KEEP_ME === undefined);
  check("the key variables are exactly ROBLOX_OPENCLOUD_KEY and ROBLOX_OPENCLOUD_KEY_FILE, frozen",
    JSON.stringify(KEY_ENV_VARS) === JSON.stringify(["ROBLOX_OPENCLOUD_KEY", "ROBLOX_OPENCLOUD_KEY_FILE"]) && Object.isFrozen(KEY_ENV_VARS));
}
globalThis.fetch = async () => { throw new Error("network is disabled in stage-guard tests"); };

console.log("\nforeman.mjs source — (d) every Open Cloud call uses guard-returned ids");
// LIMITS: a text check, not a parser, and not the last line of defence (the
// request() choke point in lib/opencloud.mjs and the CLI tests below are). It
// assumes foreman.mjs keeps its layout: top-level `function` / `async function`
// declarations at column 0 whose body ends at the next `}` at column 0. It accepts
// only call sites written as
//   OC.<fn>(<a>.key, <b>.universeId, <b>.placeId, ...)
// where <a> is a `const` bound to `await loadStageKey(...);` and <b> a `const`
// bound to `await loadStageKey(...);` or `await assertStageTarget(...);` earlier in
// the SAME function, each call ending at its own `);` (no `.then(...)` or other
// chaining that could swap the result). For OC.publishPlace, <b> must come from an
// assertStageTarget re-run after the function's last build, and both bindings
// must say `purpose: "publish"`. Anything written another way (an alias such as
// `const k = stage.key`, spread arguments, OC reached through another name, a
// template-literal URL, arguments with more than one level of parentheses) fails
// on purpose: rewrite it in the checked shape rather than loosening this check.
// It cannot see a shadowing `const` in a nested block or mutation through another
// reference, so it also forbids any assignment to a `.universeId` / `.placeId` /
// `.key` property anywhere in the file. The mutants below prove the check still
// bites.
function auditForeman(src) {
  const problems = [];
  const fns = [];
  for (const m of src.matchAll(/^(?:async\s+)?function\s+(\w+)\s*\(/gm)) {
    const after = m.index + m[0].length;
    const close = src.slice(after).search(/^\}/m);
    fns.push({ name: m[1], start: m.index, end: close < 0 ? src.length : after + close });
  }
  const fnAt = (i) => fns.find((f) => i >= f.start && i < f.end);

  const loadKeys = [...src.matchAll(/OC\.loadKey\(/g)];
  const lsk = fns.find((f) => f.name === "loadStageKey");
  if (loadKeys.length !== 1) problems.push(`OC.loadKey( appears ${loadKeys.length} times, expected exactly once`);
  else if (!lsk || fnAt(loadKeys[0].index) !== lsk) problems.push("OC.loadKey( is not inside loadStageKey");
  else if (!/await\s+assertStageTarget\([\s\S]*OC\.loadKey\(/.test(src.slice(lsk.start, lsk.end))) problems.push("loadStageKey does not run assertStageTarget before OC.loadKey");

  const API = new Set(["loadKey", "publishPlace", "runLuau", "createLuauTask", "pollLuauTask", "fetchLuauLogs", "redactKeys"]);
  for (const m of src.matchAll(/\bOC\b(?:\.(\w+)\()?/g)) {
    const isImport = src.slice(Math.max(0, m.index - 12), m.index) === "import * as ";
    if (!isImport && !(m[1] && API.has(m[1]))) problems.push(`OC used outside OC.<api>( at ${JSON.stringify(src.slice(m.index, m.index + 24))}`);
  }
  // Comments may name the file; code may only reach it through this one import.
  const codeMentions = (src.match(/^(?!\s*(?:\/\/|\*|\/\*)).*opencloud\.mjs.*$/gm) ?? []);
  if (codeMentions.length !== 1 || codeMentions[0] !== 'import * as OC from "./lib/opencloud.mjs";') problems.push("opencloud.mjs is not imported exactly once as OC");
  if (/\bfetch\s*\(/.test(src) || /x-api-key/i.test(src)) problems.push("foreman.mjs calls fetch or sets x-api-key itself");
  if (/\.(?:universeId|placeId|key)\s*=(?!=)/.test(src)) problems.push("a .universeId / .placeId / .key property is assigned");

  const calls = [...src.matchAll(/OC\.(publishPlace|runLuau|createLuauTask)\(/g)];
  if (calls.length < 5) problems.push(`expected at least 5 Open Cloud call sites (stage, ship, verify, probe, probe --fingerprint), found ${calls.length}`);
  for (const c of calls) {
    const f = fnAt(c.index);
    const where = `${f?.name ?? "top level"}: OC.${c[1]}`;
    const args = src.slice(c.index).match(/^OC\.\w+\(\s*(\w+)\.key\s*,\s*(\w+)\.universeId\s*,\s*(\w+)\.placeId\s*,/);
    if (!f || !args) { problems.push(`${where} is not OC.${c[1]}(<guarded>.key, <guarded>.universeId, <guarded>.placeId, ...): ${JSON.stringify(src.slice(c.index, c.index + 80))}`); continue; }
    const [, keyVar, uVar, pVar] = args;
    const before = src.slice(f.start, c.index);
    // `const v = await fn(args);`, args with at most one level of parentheses, nothing chained.
    const bindings = (v, fnNames) => [...before.matchAll(new RegExp(`\\bconst\\s+${v}\\s*=\\s*await\\s+(${fnNames})\\(((?:[^()]|\\([^()]*\\))*)\\)\\s*;`, "g"))];
    const keyBindings = bindings(keyVar, "loadStageKey");
    if (keyBindings.length === 0) problems.push(`${where} key ${keyVar}.key is not from a plain \`const ${keyVar} = await loadStageKey(...);\` in ${f.name}`);
    if (uVar !== pVar) problems.push(`${where} mixes ids from ${uVar} and ${pVar}`);
    const ids = bindings(uVar, "loadStageKey|assertStageTarget");
    if (ids.length === 0) problems.push(`${where} ids ${uVar}.* are not from a plain loadStageKey/assertStageTarget binding in ${f.name}`);
    if (c[1] === "publishPlace") {
      const lastBuild = Math.max(before.lastIndexOf("cmdBuild("), before.lastIndexOf("rojoBuild("));
      const recheck = ids.filter((b) => b[1] === "assertStageTarget" && b.index > lastBuild);
      if (lastBuild < 0 || recheck.length === 0) problems.push(`${where} ids are not from an assertStageTarget re-run after the build`);
      for (const b of [...keyBindings, ...ids]) {
        if (!/\{\s*purpose:\s*"publish"\s*\}\s*$/.test(b[2])) problems.push(`${where} guard call ${b[1]}(${b[2].slice(0, 60)}) does not end with { purpose: "publish" }`);
      }
    }
  }
  return problems;
}
const foremanSrc = fs.readFileSync(FOREMAN, "utf8");
{
  const problems = auditForeman(foremanSrc);
  check("foreman.mjs passes the source audit", problems.length === 0, `\n        ${problems.join("\n        ")}`);
  // The fingerprint's call site is one the audit walks: its own function, its own guard binding.
  const fnStart = foremanSrc.search(/^async function cmdProbeFingerprint\s*\(/m);
  const fnEnd = fnStart < 0 ? -1 : foremanSrc.slice(fnStart).search(/^\}/m) + fnStart;
  const body = fnStart < 0 ? "" : foremanSrc.slice(fnStart, fnEnd);
  check("probe --fingerprint has exactly one Open Cloud call site, OC.runLuau(stage.key, stage.universeId, stage.placeId, fingerprintChunk, ...), after its own loadStageKey",
    (body.match(/OC\.(?:publishPlace|runLuau|createLuauTask)\(/g) ?? []).length === 1
      && /const stage = await loadStageKey\(flags\.universe, flags\.place, keyPath, \{ purpose: "luau" \}\);[\s\S]*OC\.runLuau\(stage\.key, stage\.universeId, stage\.placeId, fingerprintChunk,/.test(body), body.slice(0, 200));
}
/** Replace the first `from` after the start of top-level function `fn`. */
function inFn(s, fn, from, to) {
  const start = s.search(new RegExp(`^(?:async\\s+)?function\\s+${fn}\\s*\\(`, "m"));
  const at = start < 0 ? -1 : s.indexOf(from, start);
  return at < 0 ? s : s.slice(0, at) + to + s.slice(at + from.length);
}
const SHIP_LIVE_KEY = "loadStageKey(live.universeId, live.placeId, keyPathFor(game), { purpose: \"publish\" })";
const RECHECK_CALL = "await assertStageTarget(stage.universeId, stage.placeId, { purpose: \"publish\" });";
/** The mutation the key-safety review ran on a scratch copy: guard the staging pair, publish to config.live. */
const reviewMutation = (s) => inFn(inFn(s, "cmdShip", SHIP_LIVE_KEY,
  "loadStageKey(game.config.staging.universeId, game.config.staging.placeId, keyPathFor(game), { purpose: \"publish\" })"),
"cmdShip", RECHECK_CALL, "await assertStageTarget(stage.universeId, stage.placeId, { purpose: \"publish\" }).then(() => live);");
const mutants = [
  ["stage publishes raw game.json ids", (s) => s.replace("OC.publishPlace(stage.key, target.universeId, target.placeId", "OC.publishPlace(stage.key, t.universeId, t.placeId")],
  ["probe runs on the raw --place flag", (s) => s.replace("OC.runLuau(stage.key, stage.universeId, stage.placeId, PROBE", "OC.runLuau(stage.key, stage.universeId, flags.place, PROBE")],
  ["a second OC.loadKey", (s) => `${s}\nfunction sneaky() {\n  return OC.loadKey();\n}\n`],
  ["an alias for OC", (s) => `${s}\nconst oc = OC;\n`],
  ["stage re-runs the guard before the build, not after", (s) => {
    const recheck = `  const target = ${RECHECK_CALL}\n`;
    const build = "  const { outPath } = cmdBuild(slug, { project: \"test.project.json\" });\n";
    return inFn(inFn(s, "cmdStage", recheck, ""), "cmdStage", build, recheck + build);
  }],
  ["ship publishes with ids from the first guard only", (s) => s.replace("OC.publishPlace(stage.key, target.universeId, target.placeId, outPath, { publish: true });\n  console.log(`PUBLISHED", "OC.publishPlace(stage.key, stage.universeId, stage.placeId, outPath, { publish: true });\n  console.log(`PUBLISHED")],
  ["mixed universe/place sources", (s) => s.replace("OC.runLuau(stage.key, stage.universeId, stage.placeId, HARNESS", "OC.runLuau(stage.key, stage.universeId, t.placeId, HARNESS")],
  ["a mutated guard result", (s) => s.replace("const { outPath } = cmdBuild(slug, { project: \"test.project.json\" });", "stage.placeId = 1;\n  const { outPath } = cmdBuild(slug, { project: \"test.project.json\" });")],
  ["the review's demo: ship guards the staging pair and publishes config.live via .then()", reviewMutation],
  ["stage's re-check asks with purpose luau", (s) => inFn(s, "cmdStage", RECHECK_CALL, "await assertStageTarget(stage.universeId, stage.placeId, { purpose: \"luau\" });")],
  ["ship loads the live key with purpose luau", (s) => inFn(s, "cmdShip", SHIP_LIVE_KEY, SHIP_LIVE_KEY.replace("\"publish\"", "\"luau\""))],
  ["ship's re-check drops its purpose", (s) => inFn(s, "cmdShip", RECHECK_CALL, "await assertStageTarget(stage.universeId, stage.placeId);")],
  ["a second import of opencloud.mjs", (s) => s.replace('import * as OC from "./lib/opencloud.mjs";', 'import * as OC from "./lib/opencloud.mjs";\nimport { publishPlace } from "./lib/opencloud.mjs";')],
  ["a dynamic import of opencloud.mjs", (s) => `${s}\nconst later = () => import("./lib/opencloud.mjs");\n`],
  ["probe --fingerprint runs on the raw --place flag", (s) => s.replace("OC.runLuau(stage.key, stage.universeId, stage.placeId, fingerprintChunk", "OC.runLuau(stage.key, stage.universeId, flags.place, fingerprintChunk")],
  ["probe --fingerprint mixes universe/place sources", (s) => s.replace("OC.runLuau(stage.key, stage.universeId, stage.placeId, fingerprintChunk", "OC.runLuau(stage.key, stage.universeId, t.placeId, fingerprintChunk")],
  ["probe --fingerprint takes its key from a guard binding that loads none", (s) => inFn(s, "cmdProbeFingerprint",
    "const stage = await loadStageKey(flags.universe, flags.place, keyPath, { purpose: \"luau\" });",
    "const stage = await assertStageTarget(flags.universe, flags.place, { purpose: \"luau\" });")],
  ["probe --fingerprint gets a second, unguarded call site", (s) => inFn(s, "cmdProbeFingerprint", "  if (task.state !== \"COMPLETE\") {",
    "  await OC.runLuau(stage.key, 123456, 654321, fingerprintChunk, {});\n  if (task.state !== \"COMPLETE\") {")],
];
for (const [label, mutate] of mutants) {
  const m = mutate(foremanSrc);
  check(`audit catches mutant: ${label}`, m !== foremanSrc && auditForeman(m).length > 0, m === foremanSrc ? "(mutation did not apply)" : "(audit passed it)");
}

console.log("\nforeman.mjs source — (2) the key never goes to an output call or a template literal");
// Three rules over foreman.mjs with comments, string contents and template text
// blanked out (maskJs), so a word in a message or a comment never counts:
//   1. no `.key` inside a console.* / process.stdout|stderr.write / record /
//      fs.*write* call or inside any template literal `${...}` expression;
//   2. `.key` appears only as `OC.<fn>(<holder>.key, ...` or as `flags.key` (the
//      --key path flag, still barred by rule 1);
//   3. a key holder, a `const <h> = await loadStageKey(...)` binding (the only
//      allowed way to call loadStageKey), is only ever read as <h>.universeId,
//      <h>.placeId or as rule 2's OC argument: never printed, spread, stringified,
//      passed on, indexed (<h>["key"]) or aliased whole.
// LIMITS: a lexer-lite text check, not a parser. Regex literals are recognised the
// usual heuristic way (a `/` after an operator, `(`, `,` or a keyword); a regex it
// misreads could hide or invent a match (the mutants below prove the rules bite on
// today's file). It knows the key only through `.key` and through key holders, so
// it cannot follow the value through code it does not see (a helper module that
// prints its argument) or through a computed name on an object that is not a key
// holder (`o[k]` with k = "key"), and it does not scan lib/*.mjs. It is a tripwire
// for the easy regressions; the proof that counts is the CLI section below, where
// every foreman run FAILS if its stdout or stderr carries a dummy key.
function maskJs(src) {
  const out = src.split("");
  const exprs = [];
  const blank = (from, to) => { for (let k = from; k < to && k < out.length; k++) if (out[k] !== "\n") out[k] = " "; };
  const regexAllowed = (i, prev) => {
    if (prev === "" || /[(,=:[!&|?{};+\-*%<>~^]/.test(prev)) return true;
    return /[\w$]/.test(prev) && /(?:^|[^\w$.])(?:return|typeof|case|do|else|in|of|void|delete|new|throw|yield|await)\s*$/.test(src.slice(Math.max(0, i - 16), i));
  };
  const stack = [{ type: "code", depth: 0, start: 0 }];
  let prev = "";
  let i = 0;
  while (i < src.length) {
    const top = stack[stack.length - 1];
    const c = src[i];
    if (top.type === "template") {
      if (c === "\\") { blank(i, i + 2); i += 2; continue; }
      if (c === "`") { stack.pop(); prev = "`"; i++; continue; }
      if (c === "$" && src[i + 1] === "{") { stack.push({ type: "code", depth: 0, start: i + 2 }); prev = "{"; i += 2; continue; }
      blank(i, i + 1); i++; continue;
    }
    if (c === "/" && src[i + 1] === "/") { const e = src.indexOf("\n", i); const end = e < 0 ? src.length : e; blank(i, end); i = end; continue; }
    if (c === "/" && src[i + 1] === "*") { const e = src.indexOf("*/", i + 2); const end = e < 0 ? src.length : e + 2; blank(i, end); i = end; continue; }
    if (c === "'" || c === "\"") {
      let j = i + 1;
      while (j < src.length && src[j] !== c && src[j] !== "\n") j += src[j] === "\\" ? 2 : 1;
      blank(i + 1, j); i = j + 1; prev = c; continue;
    }
    if (c === "`") { stack.push({ type: "template" }); i++; continue; }
    if (c === "/" && regexAllowed(i, prev)) {
      let j = i + 1;
      let inClass = false;
      while (j < src.length && src[j] !== "\n") {
        if (src[j] === "\\") { j += 2; continue; }
        if (src[j] === "[") inClass = true;
        else if (src[j] === "]") inClass = false;
        else if (src[j] === "/" && !inClass) break;
        j++;
      }
      if (src[j] === "/") { blank(i + 1, j); i = j + 1; prev = "/"; continue; }
    }
    if (c === "{") top.depth++;
    else if (c === "}") {
      if (top.depth === 0 && stack.length > 1) { exprs.push([top.start, i]); stack.pop(); prev = "}"; i++; continue; }
      top.depth--;
    }
    if (!/\s/.test(c)) prev = c;
    i++;
  }
  return { code: out.join(""), exprs };
}
function auditKeyOutput(src) {
  const problems = [];
  const { code, exprs } = maskJs(src);
  const lineOf = (i) => code.slice(0, i).split("\n").length;
  const callText = (open) => {
    let depth = 0;
    for (let j = open; j < code.length; j++) {
      if (code[j] === "(") depth++;
      else if (code[j] === ")" && --depth === 0) return code.slice(open, j + 1);
    }
    return code.slice(open);
  };
  // Rule 1.
  const spans = [];
  for (const m of code.matchAll(/\b(console\.\w+|process\.std(?:out|err)\.write|record|fs\.\w*[wW]rite\w*|fs\.append\w*)\s*\(/g)) {
    if (/\bfunction\s+$/.test(code.slice(Math.max(0, m.index - 16), m.index))) continue;
    spans.push({ what: `${m[1]}(...)`, at: m.index, text: callText(m.index + m[0].length - 1) });
  }
  for (const [start, end] of exprs) spans.push({ what: "a template literal ${...}", at: start, text: code.slice(start, end) });
  for (const sp of spans) if (/\.\s*key\b/.test(sp.text)) problems.push(`line ${lineOf(sp.at)}: .key inside ${sp.what}`);
  // Rule 3's binding shape, then the holders it defines.
  for (const m of code.matchAll(/\bloadStageKey\s*\(/g)) {
    const before = code.slice(Math.max(0, m.index - 80), m.index);
    if (!/\bfunction\s+$/.test(before) && !/\bconst\s+\w+\s*=\s*await\s+$/.test(before)) {
      problems.push(`line ${lineOf(m.index)}: loadStageKey(...) is not bound as \`const <name> = await loadStageKey(...)\``);
    }
  }
  const holders = new Set([...code.matchAll(/\bconst\s+(\w+)\s*=\s*await\s+loadStageKey\s*\(/g)].map((m) => m[1]));
  // Rule 2.
  for (const m of code.matchAll(/\.\s*key\b/g)) {
    const before = code.slice(0, m.index);
    const oc = /\bOC\.\w+\(\s*(\w+)\s*$/.exec(before);
    if (/\bflags\s*\??$/.test(before) || (oc && holders.has(oc[1]))) continue;
    problems.push(`line ${lineOf(m.index)}: .key outside an OC.<fn>(<holder>.key, ...) argument: ${JSON.stringify(src.slice(Math.max(0, m.index - 30), m.index + 4))}`);
  }
  // Rule 3.
  for (const h of holders) {
    for (const m of code.matchAll(new RegExp(`(?<![\\w$])(?<![^.]\\.)${h}\\b`, "g"))) {
      const before = code.slice(0, m.index);
      const after = code.slice(m.index + h.length);
      if (/^\s*\.\s*(?:universeId|placeId)\b/.test(after)) continue;
      if (/^\s*\.\s*key\b/.test(after) && /\bOC\.\w+\(\s*$/.test(before)) continue;
      if (/\bconst\s+$/.test(before) && /^\s*=\s*await\s+loadStageKey\s*\(/.test(after)) continue;
      problems.push(`line ${lineOf(m.index)}: key holder ${h} used whole: ${JSON.stringify(src.slice(m.index, m.index + 40))}`);
    }
  }
  return problems;
}
{
  const problems = auditKeyOutput(foremanSrc);
  check("foreman.mjs passes the key-output audit", problems.length === 0, `\n        ${problems.join("\n        ")}`);
}
const PROBING = "  console.log(`probing universe";
const keyMutants = [
  ["console.log of stage.key", (s) => inFn(s, "cmdProbe", PROBING, `  console.log("key:", stage.key);\n${PROBING}`)],
  ["console.error of stage?.key", (s) => inFn(s, "cmdProbe", PROBING, `  console.error(stage?.key);\n${PROBING}`)],
  ["the key in the probing template literal", (s) => inFn(s, "cmdProbe", "probing universe ${stage.universeId}", "probing universe ${stage.universeId} with ${stage.key}")],
  ["a template literal outside any console call", (s) => inFn(s, "cmdVerify", "  console.log(`running", "  const note = `k=${stage.key}`;\n  console.log(`running")],
  ["process.stderr.write of the key", (s) => inFn(s, "cmdProbe", PROBING, `  process.stderr.write(stage.key + "\\n");\n${PROBING}`)],
  ["the key written into a release record", (s) => inFn(s, "cmdStage", "    at: new Date().toISOString(), ...res,", "    at: new Date().toISOString(), ...res, k: stage.key,")],
  ["the key written to a file", (s) => inFn(s, "cmdProbe", PROBING, `  fs.writeFileSync("k.txt", stage.key);\n${PROBING}`)],
  ["the whole key holder printed", (s) => inFn(s, "cmdProbe", PROBING, `  console.log(stage);\n${PROBING}`)],
  ["the key holder stringified", (s) => inFn(s, "cmdProbe", PROBING, `  const dump = JSON.stringify(stage);\n${PROBING}`)],
  ["the key holder spread", (s) => inFn(s, "cmdProbe", PROBING, `  const copy = { ...stage };\n${PROBING}`)],
  ["the key holder indexed", (s) => inFn(s, "cmdProbe", PROBING, `  const k = stage["key"];\n${PROBING}`)],
  ["an alias of the key", (s) => inFn(s, "cmdProbe", PROBING, `  const k = stage.key;\n${PROBING}`)],
  ["a destructured loadStageKey result", (s) => inFn(s, "cmdProbe", "  const stage = await loadStageKey(", "  const { key } = await loadStageKey(flags.universe, flags.place, keyPath, { purpose: \"luau\" });\n  const stage = await loadStageKey(")],
  ["an un-awaited loadStageKey", (s) => `${s}\nasync function leak() {\n  const p = loadStageKey(1, 2, "x", { purpose: "luau" });\n  console.log(await p);\n}\n`],
  ["the key written into the fingerprint file", (s) => inFn(s, "cmdProbeFingerprint", "fs.writeFileSync(outPath, `", "fs.writeFileSync(outPath, stage.key + `")],
  ["the key in the fingerprint summary", (s) => inFn(s, "cmdProbeFingerprint", "agentHelpers ${fp.world?.agentHelpers", "agentHelpers ${stage.key} ${fp.world?.agentHelpers")],
  ["the key holder printed by probe --fingerprint", (s) => inFn(s, "cmdProbeFingerprint", "  const fp = fingerprint.value;", "  const fp = fingerprint.value;\n  console.log(stage);")],
];
for (const [label, mutate] of keyMutants) {
  const m = mutate(foremanSrc);
  check(`key-output audit catches mutant: ${label}`, m !== foremanSrc && auditKeyOutput(m).length > 0, m === foremanSrc ? "(mutation did not apply)" : "(audit passed it)");
}
{
  const quiet = inFn(inFn(foremanSrc, "cmdProbe", PROBING, `  console.log("the .key file and stage.key stay unread");\n  // console.log(stage.key)\n  console.log(\`no \${"stage.key"} here\`);\n${PROBING}`),
    "cmdProbe", "const keyPath", "const re = /stage\\.key/;\n  const keyPath");
  check("control: `.key` in a string, a comment, a string inside a template and a regex is not flagged",
    quiet !== foremanSrc && auditKeyOutput(quiet).length === 0, auditKeyOutput(quiet).join("; "));
}

// ---------------------------------------------------------------------------
// CLI. foreman.mjs runs as a child process with a --import preload that replaces
// fetch with a recorder: develop.roblox.com answers from a scripted privacy
// sequence (then fails), apis.roblox.com answers as a minimal fake Open Cloud only
// when `openCloud` is on (a create answers COMPLETE with a task path under the
// created pair, or with `createPath`, where "{KEY}" stands for the x-api-key value;
// `fault` "throw" / "body" makes every Open Cloud answer quote the x-api-key value
// back, as a transport error or a 403 body; `echo` "complete" / "failed" makes
// every answer a 200 that quotes it back: the publish answer, the create, a first
// poll whose state carries it, a second poll that ends COMPLETE with it in
// output.results or FAILED with it in task.error, and the logs, written as JSON
// escapes it or, with `escape` "slash" / "unicode", with \/ or \uXXXX escapes),
// everything else fails. With `echo` the polls wait 0 ms instead of 3 s. It logs
// every request as "FETCH_CALLED <method> <url> key=<0|1>" (whether an x-api-key
// header was sent, never its value) and every read of the dummy key file as
// "KEY_READ".
//
// `fpResult` replaces the create answer's output.results[0] (the fingerprint chunk's
// JSON string); in a string "{KEY}" stands for the x-api-key value, "{KEY_J}" for it
// JSON-escaped and "{KEY_U}" for it as \uXXXX escapes. Every task create also logs
// "SCRIPT_SENT <sha256 prefix of the Luau source>" so a test can tell which chunk ran.
// A PROBE result reports the place the URL names (placeId, gameId, and the /versions/<n>/
// version, else 42), as a real session does; `loaded` overrides any of the three, to play
// an Open Cloud that loaded another place or ignored the version.
function stubMain(opts) {
  const fs = process.getBuiltinModule("node:fs");
  const crypto = process.getBuiltinModule("node:crypto");
  if (opts.keyName) {
    const readFileSync = fs.readFileSync;
    fs.readFileSync = function (p, ...rest) {
      if (typeof p === "string" && p.endsWith(opts.keyName)) process.stderr.write("KEY_READ\n");
      return readFileSync.call(this, p, ...rest);
    };
  }
  if (opts.echo) {
    const setTimeoutReal = globalThis.setTimeout;
    globalThis.setTimeout = (fn, _ms, ...args) => setTimeoutReal(fn, 0, ...args);
  }
  let lookups = 0;
  let polls = 0;
  globalThis.fetch = async (input, init = {}) => {
    // Header values are validated as real fetch does: a bad one throws the
    // platform's own error, which quotes the value.
    new Headers(init.headers ?? {});
    const url = new URL(String(input));
    const apiKey = Object.entries(init.headers ?? {}).find(([h]) => h.toLowerCase() === "x-api-key")?.[1];
    process.stderr.write(`FETCH_CALLED ${init.method ?? "GET"} ${url.href} key=${apiKey === undefined ? 0 : 1}\n`);
    if (init.method === "POST" && url.pathname.endsWith("/luau-execution-session-tasks")) {
      let script = "";
      try { script = String(JSON.parse(init.body).script); } catch { script = "(unreadable body)"; }
      process.stderr.write(`SCRIPT_SENT ${crypto.createHash("sha256").update(script).digest("hex").slice(0, 16)}\n`);
    }
    const json = (body, status = 200) => new Response(JSON.stringify(body), { status });
    const named = /\/universes\/(\d+)\/places\/(\d+)(?:\/versions\/(\d+))?\//.exec(url.pathname);
    const loaded = { placeId: Number(named?.[2]), gameId: Number(named?.[1]), placeVersion: named?.[3] ? Number(named[3]) : 42, ...(opts.loaded ?? {}) };
    const fill = (v) => (typeof v !== "string" ? v : v
      .replaceAll("{KEY_U}", [...String(apiKey)].map((c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, "0")}`).join(""))
      .replaceAll("{KEY_J}", JSON.stringify(String(apiKey)).slice(1, -1))
      .replaceAll("{KEY}", String(apiKey)));
    if (url.origin === "https://develop.roblox.com" && Array.isArray(opts.lookups) && lookups < opts.lookups.length) {
      return json({ data: [{ id: Number(url.searchParams.get("ids")), name: "x", privacyType: opts.lookups[lookups++] }] });
    }
    if (url.origin === "https://apis.roblox.com" && opts.openCloud) {
      if (opts.fault === "throw") throw new TypeError(`stub transport failure for x-api-key ${apiKey}`);
      if (opts.fault === "body") return json({ message: `invalid api key ${apiKey}` }, 403);
      if (opts.echo) {
        const k = apiKey;
        const inJson = JSON.stringify(k).slice(1, -1);
        const written = opts.escape === "unicode" ? [...k].map((c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, "0")}`).join("")
          : opts.escape === "slash" ? inJson.replaceAll("/", "\\/") : inJson;
        const echoed = (body) => new Response(JSON.stringify(body).split(inJson).join(written), { status: 200 });
        const task = url.pathname.replace(/^\/cloud\/v2\//, "").replace(/luau-execution-session-tasks$/, "luau-execution-sessions/s1/tasks/t1");
        if (url.pathname.startsWith("/universes/v1/")) return echoed({ versionNumber: `42-${k}`, note: `published by ${k}`, [k]: k });
        if (init.method === "POST") return echoed({ path: task, state: "QUEUED", user: k });
        if (url.pathname.endsWith("/logs")) return echoed({ luauExecutionSessionTaskLogs: [{ messages: [`engine log ${k}`, { structured: k }] }] });
        if (++polls === 1) return echoed({ path: url.pathname.slice("/cloud/v2/".length), state: `PROCESSING ${k}` });
        return echoed(opts.echo === "failed"
          ? { path: url.pathname.slice("/cloud/v2/".length), state: "FAILED", error: { code: "SCRIPT_ERROR", message: `auth ${k}` } }
          : { path: url.pathname.slice("/cloud/v2/".length), state: "COMPLETE", output: { results: [{ ok: true, passed: 1, failed: 0, results: [{ name: k, ok: true }], placeVersion: `42 ${k}`, placeId: loaded.placeId, gameId: loaded.gameId, scripts: 1, parts: 1, echo: k }] } });
      }
      if (url.pathname.startsWith("/universes/v1/")) return json({ versionNumber: 42 });
      if (init.method === "POST" && url.pathname.endsWith("/luau-execution-session-tasks")) {
        return json({
          path: opts.createPath?.replaceAll("{KEY}", apiKey) ?? url.pathname.replace(/^\/cloud\/v2\//, "").replace(/luau-execution-session-tasks$/, "luau-execution-sessions/s1/tasks/t1"),
          state: "COMPLETE",
          output: { results: [Object.hasOwn(opts, "fpResult") ? fill(opts.fpResult) : { ok: true, passed: 1, failed: 0, results: [], ...loaded, scripts: 1, parts: 1 }] },
        });
      }
      if (url.pathname.endsWith("/logs")) return json({ luauExecutionSessionTaskLogs: [] });
    }
    throw new Error("offline test stub");
  };
}
const stub = (opts = {}) => `(${stubMain.toString()})(${JSON.stringify(opts)});`;
const baseEnv = { ...process.env };
delete baseEnv.ROBLOX_OPENCLOUD_KEY;
delete baseEnv.ROBLOX_OPENCLOUD_KEY_FILE;
// "rojo build <project> --output <out>" becomes "node build <project> --output <out>"
// in the game folder, which runs the game's `build` shim below.
baseEnv.ROJO_BIN = process.execPath;
// Every secret a test hands to foreman.mjs. A run whose stdout or stderr carries
// any of them, in any of its secretForms, is a failure, whatever else the test
// checks. ESC_KEY holds the characters JSON escapes (/ " \).
const ESC_KEY = 'esc/CliKey"Quote\\Back-4Wz';
const SECRETS = [KEY, SPLIT_A, SPLIT_B, ESC_KEY];
const leaksIn = (text) => SECRETS.filter((x) => secretForms(x).some((f) => String(text).includes(f))).length;
let cliRuns = 0;
let cliLeaks = 0;
function foreman(args, opts = {}, { script = FOREMAN, env = {} } = {}) {
  const r = spawnSync(process.execPath, ["--import", `data:text/javascript,${encodeURIComponent(stub(opts))}`, script, ...args], { encoding: "utf8", env: { ...baseEnv, ...env }, timeout: 120000 });
  cliRuns++;
  const leaked = leaksIn(`${r.stdout ?? ""}${r.stderr ?? ""}`);
  if (leaked) {
    cliLeaks++;
    check(`foreman ${args.slice(0, 2).join(" ")}: no key text in stdout/stderr`, false, `(${leaked} dummy secret(s) printed)`);
  }
  return r;
}
/** Every file under `dir` whose name or content holds a dummy secret (any form), and how many files it holds. */
function leakyFiles(dir) {
  const files = [];
  const walk = (d) => { for (const e of fs.readdirSync(d, { withFileTypes: true })) { const p = path.join(d, e.name); if (e.isDirectory()) walk(p); else files.push(p); } };
  if (fs.existsSync(dir)) walk(dir);
  return { count: files.length, leaks: files.filter((f) => leaksIn(path.relative(dir, f)) || leaksIn(fs.readFileSync(f, "utf8"))).map((f) => path.relative(dir, f)) };
}
const fileText = (dir, name) => (fs.existsSync(path.join(dir, name)) ? fs.readFileSync(path.join(dir, name), "utf8") : "(missing)");
const requests = (r) => [...r.stderr.matchAll(/^FETCH_CALLED (\S+) (\S+) key=([01])$/gm)].map((m) => ({ method: m[1], url: m[2], keyed: m[3] === "1" }));
const fetched = (r) => requests(r).map((x) => x.url);
const lookupsOf = (r) => requests(r).filter((x) => x.url.startsWith("https://develop.roblox.com/"));
const apisOf = (r) => requests(r).filter((x) => x.url.startsWith("https://apis.roblox.com/"));
const publishesOf = (r) => apisOf(r).filter((x) => new URL(x.url).pathname.startsWith("/universes/v1/"));
const keyReads = (r) => (r.stderr.match(/^KEY_READ$/gm) ?? []).length;
const pairOf = (url) => /\/universes\/(?:v1\/)?(\d+)\/places\/(\d+)\//.exec(new URL(url).pathname)?.slice(1).join("/") ?? "(none)";
const onlyPairs = (r, ...pairs) => apisOf(r).every((x) => pairs.includes(pairOf(x.url)));
const guardRefusal = (r, frag) => r.status === REFUSAL_EXIT_CODE && r.stderr.includes(`${REFUSAL_MARKER} refusing:`) && r.stderr.includes(POLICY) && r.stderr.includes(frag);
const why = (r) => `status=${r.status} requests=${JSON.stringify(requests(r))} keyReads=${keyReads(r)}\n${r.stderr.split("\n").filter((l) => !l.startsWith("FETCH_CALLED")).join("\n").slice(0, 1500)}`;
const TEST_PAIR = `${TEST_U}/${TEST_P}`, HF_PAIR = `${HF_U}/${HF_P}`;

console.log("\nforeman CLI — probe, offline, no key available");
const missingKey = path.join(tmp, "no-such-key");
const probe = (u, p, opts, key = missingKey, env = {}) => foreman(["probe", "--universe", String(u), "--place", String(p), "--key", key], opts, { env });
{
  const r = probe(123, 1);
  check("probe --universe 123 --place 1 exits 5 with the guard marker", guardRefusal(r, "universe 123 is not a stage target"), why(r));
  check("  no lookup, no Open Cloud call", fetched(r).length === 0, why(r));
}
{
  const r = probe(TEST_U, HF_P);
  check("probe on a mismatched pair exits 5 before any request", guardRefusal(r, `place ${HF_P} is not the stage place of universe ${TEST_U}`) && fetched(r).length === 0, why(r));
}
{
  const r = probe(TEST_U, TRAVERSAL);
  check("probe with a traversal --place exits 5 before any request", guardRefusal(r, "is not the stage place of universe 94771938") && fetched(r).length === 0, why(r));
}
{
  const r = probe(HF_U, HF_P);
  check("probe on a stage pair, lookup unreachable -> exits 5 (transient)", guardRefusal(r, `universe ${HF_U} is unknown (privacy lookup failed`), why(r));
  check("  guard ran before loadKey (no key-file error)", !/API key file|No API key/.test(r.stderr), r.stderr);
  const called = fetched(r);
  check("  only the public lookup was attempted", called.length === 1 && called[0] === `https://develop.roblox.com/v1/universes/multiget?ids=${HF_U}`, called.join(" "));
}
{
  const r = probe(TEST_U, TEST_P, { lookups: ["Public"] });
  check("probe on a stage pair that turned Public -> exits 5 (live_publish)", guardRefusal(r, `universe ${TEST_U} is Public`), why(r));
  check("  only the public lookup was attempted", fetched(r).every((u) => u.startsWith("https://develop.roblox.com/")) && fetched(r).length === 1, fetched(r).join(" "));
}

console.log("\nforeman CLI — (1)(2) probe: a key with whitespace is refused, and no key text ever reaches the output");
const probeKeyFile = path.join(tmp, "probe-openapi-key");
fs.writeFileSync(probeKeyFile, `${KEY}\n`);
const splitKeyFile = path.join(tmp, "split-openapi-key");
fs.writeFileSync(splitKeyFile, `${SPLIT_A}\r\n${SPLIT_B}\r\n`);
/** Exit non-zero (and not a guard refusal) at loadKey, with no Open Cloud request. */
const keyRefused = (r) => r.status !== 0 && r.status !== REFUSAL_EXIT_CODE && r.stderr.includes(`FOREMAN ERROR: ${WS_REFUSAL}`) && apisOf(r).length === 0;
{
  const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true, keyName: "split-openapi-key" }, splitKeyFile);
  check("probe, key file with an inner CRLF -> exits non-zero at loadKey, no Open Cloud request, no key text", keyRefused(r) && keyReads(r) === 1, why(r));
}
for (const [label, inner] of [["CRLF", "\r\n"], ["LF", "\n"], ["space", " "], ["tab", "\t"]]) {
  const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true }, missingKey, { ROBLOX_OPENCLOUD_KEY: `${SPLIT_A}${inner}${SPLIT_B}` });
  check(`probe, ROBLOX_OPENCLOUD_KEY with an inner ${label} -> exits non-zero at loadKey, no Open Cloud request, no key text`, keyRefused(r), why(r));
}
{
  const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true }, missingKey, { ROBLOX_OPENCLOUD_KEY: `${KEY}\r\n` });
  check("control: probe with a clean ROBLOX_OPENCLOUD_KEY (trailing CRLF) completes; create and logs both keyed, on the pair",
    r.status === 0 && r.stdout.includes("PROBE OK") && apisOf(r).length === 2 && apisOf(r).every((x) => x.keyed) && onlyPairs(r, TEST_PAIR), why(r));
}
for (const [fault, frag] of [["throw", "stub transport failure for x-api-key [key redacted]"], ["body", "invalid api key [key redacted]"]]) {
  const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true, fault }, probeKeyFile);
  check(`probe, the fake Open Cloud quotes the key back (${fault}) -> exits 1, printed as [key redacted]`,
    r.status === 1 && r.stderr.includes("FOREMAN ERROR: ") && r.stderr.includes(frag) && apisOf(r).length === 1, why(r));
}

console.log("\nforeman CLI — (3) a create answer COMPLETE with a task path elsewhere stops the run at the logs read");
for (const [label, createPath, frag] of [
  ["another pair", "universes/123456/places/654321/luau-execution-sessions/s1/tasks/t1", "refusing: universe 123456 is not a stage target"],
  ["the same pair, not a task endpoint", `universes/${TEST_U}/places/${TEST_P}/luau-execution-session-tasks/t1`, `${REQUEST_REFUSAL} the URL is not a Luau execution task endpoint`],
]) {
  const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true, createPath }, probeKeyFile);
  check(`probe, create answers COMPLETE with a task path on ${label} -> exits 5, one Open Cloud request (the create)`,
    r.status === REFUSAL_EXIT_CODE && r.stderr.includes(`${REFUSAL_MARKER} ${frag}`) && r.stderr.includes(CHOKE) && !r.stdout.includes("PROBE OK")
      && apisOf(r).length === 1 && apisOf(r)[0].method === "POST", why(r));
}

console.log("\nforeman CLI — (8) probe: a 200 answer that echoes the key reaches the output only as [key redacted]");
const ESC_ENV = { ROBLOX_OPENCLOUD_KEY: ESC_KEY };
/** Create, two polls, logs: four keyed requests, all on the test pair. */
const echoRun = (r) => apisOf(r).length === 4 && apisOf(r).every((x) => x.keyed) && onlyPairs(r, TEST_PAIR);
for (const [label, keyFile, env, escape] of [
  ["key file", probeKeyFile, {}, undefined],
  ["ROBLOX_OPENCLOUD_KEY with / \" \\, \\uXXXX-escaped", missingKey, ESC_ENV, "unicode"],
  ["ROBLOX_OPENCLOUD_KEY with / \" \\, \\/-escaped", missingKey, ESC_ENV, "slash"],
]) {
  {
    const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true, echo: "failed", escape }, keyFile, env);
    check(`probe (${label}), poll state and task.error echo the key in a 200 -> PROBE FAILED (exit 3), both printed as [key redacted]`,
      r.status === 3 && r.stdout.includes("  state=PROCESSING [key redacted]\n") && echoRun(r)
        && r.stderr.includes('PROBE FAILED — task state FAILED {"code":"SCRIPT_ERROR","message":"auth [key redacted]"}'), why(r));
  }
  {
    const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true, echo: "complete", escape }, keyFile, env);
    check(`probe (${label}), output.results echo the key in a 200 -> PROBE OK, payload printed as [key redacted]`,
      r.status === 0 && r.stdout.includes('"echo": "[key redacted]"') && r.stdout.includes('"name": "[key redacted]"')
        && r.stdout.includes("PROBE OK — place version 42 [key redacted]") && echoRun(r), why(r));
  }
}
{
  // Before the fix the key would have gone out inside the logs URL itself.
  const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true, createPath: `universes/${TEST_U}/places/${TEST_P}/luau-execution-sessions/{KEY}/tasks/t1` }, probeKeyFile);
  check("probe, create answers a task path holding the key -> path arrives redacted, the logs read is refused (exit 5), one request",
    r.status === REFUSAL_EXIT_CODE && r.stderr.includes(`${REFUSAL_MARKER} ${REQUEST_REFUSAL} traversal sequence or percent-encoding in the URL path`)
      && apisOf(r).length === 1 && apisOf(r)[0].method === "POST", why(r));
}

console.log("\nforeman CLI — probe --fingerprint and --version (fake Open Cloud)");
// The same guard path as probe (guard before the key, purpose luau, the Hold Fast build
// place allowed), the repo's luau/fingerprint.luau sent unchanged, --version reaching the
// URL as /versions/<n>/ through the choke point, the output file written only on success
// and never holding the key, whatever escape form the chunk's JSON string used for it.
{
  const FP_KEY_NAME = "fp-dummy-openapi-key";
  const fpKeyFile = path.join(tmp, FP_KEY_NAME);
  fs.writeFileSync(fpKeyFile, `${KEY}\n`);
  const sha = (text) => crypto.createHash("sha256").update(text).digest("hex").slice(0, 16);
  const FP_SHA = sha(fs.readFileSync(path.join(PIPELINE, "luau", "fingerprint.luau"), "utf8"));
  const scriptsSent = (r) => [...r.stderr.matchAll(/^SCRIPT_SENT (\w+)$/gm)].map((m) => m[1]);
  const fpDoc = (meta = {}, extra = {}) => JSON.stringify({
    meta: { name: "HOLD FAST", placeId: HF_P, gameId: HF_U, placeVersion: 39, ...meta },
    scripts: [
      { path: "ServerScriptService.Main", class: "Script", sourceReadable: true, bytes: 6612, hash: 3163133240 },
      { path: "StarterPlayer.StarterPlayerScripts.PlayerScriptsLoader", class: "LocalScript", sourceReadable: false },
    ],
    world: { workspaceParts: 156, spawns: ["Workspace.Map.HarborCove.HarborSpawn"], agentHelpers: false },
    tags: [],
    ...extra,
  });
  let outs = 0;
  const outFile = () => path.join(tmp, `fingerprint-${++outs}`, "nested", "cloud.json");
  const run = (u, p, extra, opts = {}, { key = fpKeyFile, env = {} } = {}) =>
    foreman(["probe", "--universe", String(u), "--place", String(p), ...extra, "--key", key], { keyName: FP_KEY_NAME, ...opts }, { env });
  const HF_TASKS = `https://apis.roblox.com/cloud/v2/universes/${HF_U}/places/${HF_P}`;

  for (const [label, u, p, opts, frag] of [
    ["universe 123", 123, 1, { lookups: ["Private"], openCloud: true }, "universe 123 is not a stage target"],
    ["a mismatched pair", TEST_U, HF_P, { lookups: ["Private"], openCloud: true }, `place ${HF_P} is not the stage place of universe ${TEST_U}`],
    ["a traversal --place", TEST_U, TRAVERSAL, { lookups: ["Private"], openCloud: true }, "is not the stage place of universe 94771938"],
  ]) {
    const out = outFile();
    const r = run(u, p, ["--fingerprint", out, "--version", "39"], opts);
    check(`probe --fingerprint on ${label} exits 5 before any request or key read; no output file`,
      guardRefusal(r, frag) && fetched(r).length === 0 && keyReads(r) === 0 && !fs.existsSync(out), why(r));
  }
  {
    const out = outFile();
    const r = run(HF_U, HF_P, ["--fingerprint", out], { openCloud: true });
    check("probe --fingerprint on the Hold Fast pair, lookup unreachable -> exits 5 (transient); only the lookup, no key read, no file",
      guardRefusal(r, `universe ${HF_U} is unknown (privacy lookup failed`) && fetched(r).length === 1 && lookupsOf(r).length === 1 && keyReads(r) === 0 && !fs.existsSync(out), why(r));
  }
  {
    const out = outFile();
    const r = run(HF_U, HF_P, ["--fingerprint", out], { lookups: ["Public"], openCloud: true });
    check("probe --fingerprint on the Hold Fast pair turned Public -> exits 5 (live_publish); no key read, no Open Cloud request, no file",
      guardRefusal(r, `universe ${HF_U} is Public`) && apisOf(r).length === 0 && keyReads(r) === 0 && !fs.existsSync(out), why(r));
  }
  {
    const out = outFile();
    const r = run(HF_U, HF_P, ["--fingerprint", out, "--version", "39"], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() });
    const api = apisOf(r);
    const written = fs.existsSync(out) ? fs.readFileSync(out, "utf8") : "(missing)";
    check("probe --fingerprint --version 39 on the Hold Fast pair: guard (luau), one key read, the repo's fingerprint.luau sent unchanged",
      r.status === 0 && lookupsOf(r).length === 1 && keyReads(r) === 1 && scriptsSent(r).length === 1 && scriptsSent(r)[0] === FP_SHA
        && r.stdout.includes(`fingerprinting universe ${HF_U} place ${HF_P} version 39 ...`), why(r));
    check("  --version 39 reaches the create and the logs read as /versions/39/, both keyed, only that pair, no publish",
      api.length === 2 && api[0].method === "POST" && api[0].url === `${HF_TASKS}/versions/39/luau-execution-session-tasks`
        && api[1].method === "GET" && api[1].url === `${HF_TASKS}/versions/39/luau-execution-sessions/s1/tasks/t1/logs`
        && api.every((x) => x.keyed) && onlyPairs(r, HF_PAIR) && publishesOf(r).length === 0, why(r));
    let parsedOut = null;
    try { parsedOut = JSON.parse(written); } catch { parsedOut = null; }
    const { probe: rec, ...rest } = parsedOut ?? {};
    check("  writes the returned JSON (parsed, pretty) plus probe's record (open-cloud, the guarded pair, version 39) to the output file, creating its folder",
      parsedOut !== null && JSON.stringify(rest) === JSON.stringify(JSON.parse(fpDoc())) && rec?.via === "open-cloud" && rec.universeId === HF_U && rec.placeId === HF_P
        && rec.version === 39 && typeof rec.at === "string" && Object.keys(rec).length === 5, written.slice(0, 200));
    check("  prints the one-line summary",
      r.stdout.includes(`FINGERPRINT OK — place version 39, 2 script(s) (1 source-readable), workspace parts 156, spawns 1, agentHelpers false -> ${out}`), r.stdout);
  }
  {
    const out = outFile();
    const r = run(HF_U, HF_P, ["--fingerprint", out], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() });
    const rec = fs.existsSync(out) ? JSON.parse(fs.readFileSync(out, "utf8")).probe : null;
    check("probe --fingerprint without --version: the create URL names no version, and the record says version null (unpinned)",
      r.status === 0 && apisOf(r)[0]?.url === `${HF_TASKS}/luau-execution-session-tasks` && rec?.via === "open-cloud" && rec.version === null, why(r));
  }
  {
    const r = probe(TEST_U, TEST_P, { lookups: ["Private"], openCloud: true }, fpKeyFile);
    const v = foreman(["probe", "--universe", String(TEST_U), "--place", String(TEST_P), "--version", "7", "--key", fpKeyFile], { lookups: ["Private"], openCloud: true });
    check("plain probe --version 7: PROBE OK, the create URL is /versions/7/, and it sends PROBE (not the fingerprint)",
      v.status === 0 && v.stdout.includes("PROBE OK") && v.stdout.includes(`probing universe ${TEST_U} place ${TEST_P} version 7 ...`)
        && apisOf(v)[0]?.url === `https://apis.roblox.com/cloud/v2/universes/${TEST_U}/places/${TEST_P}/versions/7/luau-execution-session-tasks`
        && scriptsSent(v).length === 1 && scriptsSent(v)[0] !== FP_SHA && scriptsSent(v)[0] === scriptsSent(r)[0], why(v));
  }

  console.log("\n  the loaded place must be the one asked for: the guarded pair and, with --version, that version");
  const HF_ASKED = `asked for place ${HF_P} of universe ${HF_U}`;
  for (const [label, extra, doc, frag] of [
    ["--version 38, the chunk reports version 39 (the flag ignored: the newest loaded)", ["--version", "38"], fpDoc(), "PROBE FAILED — loaded place version 39, asked for 38"],
    ["--version 39, the chunk reports version \"39\" (a string is not the version)", ["--version", "39"], fpDoc({ placeVersion: "39" }), "PROBE FAILED — loaded place version \"39\", asked for 39"],
    ["another place of the same universe", ["--version", "39"], fpDoc({ placeId: TEST_P }), `PROBE FAILED — loaded place ${TEST_P} of universe ${HF_U}, ${HF_ASKED}`],
    ["another universe", [], fpDoc({ gameId: TEST_U }), `PROBE FAILED — loaded place ${HF_P} of universe ${TEST_U}, ${HF_ASKED}`],
    ["no placeId or gameId (a session that did not say)", [], fpDoc({ placeId: undefined, gameId: undefined }), `PROBE FAILED — loaded place null of universe null, ${HF_ASKED}`],
  ]) {
    const out = outFile();
    const r = run(HF_U, HF_P, ["--fingerprint", out, ...extra], { lookups: ["Private"], openCloud: true, fpResult: doc });
    check(`probe --fingerprint, ${label} -> exit 3, no output file`,
      r.status === 3 && r.stderr.includes(frag) && !fs.existsSync(out) && !r.stdout.includes("FINGERPRINT OK"), why(r));
  }
  for (const [label, extra, loaded, frag] of [
    ["--version 7, the session loaded version 8", ["--version", "7"], { placeVersion: 8 }, "PROBE FAILED — loaded place version 8, asked for 7"],
    ["another place", [], { placeId: 1 }, `PROBE FAILED — loaded place 1 of universe ${TEST_U}, asked for place ${TEST_P} of universe ${TEST_U}`],
    ["another universe", ["--version", "7"], { gameId: 2 }, `PROBE FAILED — loaded place ${TEST_P} of universe 2, asked for place ${TEST_P} of universe ${TEST_U}`],
  ]) {
    const r = foreman(["probe", "--universe", String(TEST_U), "--place", String(TEST_P), ...extra, "--key", fpKeyFile], { lookups: ["Private"], openCloud: true, loaded });
    check(`plain probe, ${label} -> exit 3, no PROBE OK`, r.status === 3 && r.stderr.includes(frag) && !r.stdout.includes("PROBE OK"), why(r));
  }
  {
    const r = foreman(["probe", "--universe", String(TEST_U), "--place", String(TEST_P), "--key", fpKeyFile], { lookups: ["Private"], openCloud: true, loaded: { placeVersion: 99 } });
    check("control: plain probe without --version accepts whatever version is newest (99), the pair still checked",
      r.status === 0 && r.stdout.includes("PROBE OK — place version 99"), why(r));
  }

  console.log("\n  probe --fingerprint: the chunk's JSON echoing the key reaches neither the output nor the file");
  for (const [label, placeholder, keyOpt] of [
    ["key file, raw", "{KEY}", {}],
    ["key file, \\uXXXX-escaped inside the chunk's JSON", "{KEY_U}", {}],
    ["ROBLOX_OPENCLOUD_KEY with / \" \\, JSON-escaped inside the chunk's JSON", "{KEY_J}", { key: missingKey, env: ESC_ENV }],
    ["ROBLOX_OPENCLOUD_KEY with / \" \\, \\uXXXX-escaped inside the chunk's JSON", "{KEY_U}", { key: missingKey, env: ESC_ENV }],
  ]) {
    const out = outFile();
    const doc = fpDoc({ name: placeholder, placeVersion: `39 ${placeholder}` }, {
      scripts: [{ path: `ServerScriptService.${placeholder}`, class: "Script", sourceReadable: true, bytes: 1, hash: 1 }],
      [placeholder]: placeholder,
    });
    const r = run(HF_U, HF_P, ["--fingerprint", out], { lookups: ["Private"], openCloud: true, fpResult: doc }, keyOpt);
    const text = fs.existsSync(out) ? fs.readFileSync(out, "utf8") : "(missing)";
    let parsed = null;
    try { parsed = JSON.parse(text); } catch { parsed = null; }
    check(`probe --fingerprint (${label}): exit 0; file and summary hold [key redacted], never the key in any form`,
      r.status === 0 && leaksIn(text) === 0 && parsed?.meta?.name === "[key redacted]" && parsed?.scripts?.[0]?.path === "ServerScriptService.[key redacted]"
        && parsed?.["[key redacted]"] === "[key redacted]" && r.stdout.includes("FINGERPRINT OK — place version 39 [key redacted], 1 script(s)"),
      `${why(r)}\n        file: ${text.slice(0, 300)}`);
  }

  {
    // The redaction after the decode is load-bearing: on a scratch copy without it, a key the
    // chunk wrote as \uXXXX escapes reaches the file (request() cannot see it inside the string).
    const scratch = fs.mkdtempSync(path.join(os.tmpdir(), "stage-guard-fp-"));
    try {
      fs.cpSync(path.join(PIPELINE, "lib"), path.join(scratch, "pipeline", "lib"), { recursive: true });
      fs.cpSync(path.join(PIPELINE, "luau"), path.join(scratch, "pipeline", "luau"), { recursive: true });
      const from = "const text = OC.redactKeys(JSON.stringify(parseFingerprint(";
      const mutated = inFn(foremanSrc, "cmdProbeFingerprint", from, "const text = (JSON.stringify(parseFingerprint(");
      fs.writeFileSync(path.join(scratch, "pipeline", "foreman.mjs"), mutated);
      const doc = fpDoc({}, { scripts: [{ path: "ServerScriptService.{KEY_U}", class: "Script", sourceReadable: true, bytes: 1, hash: 1 }] });
      const leaky = path.join(scratch, "leaky.json");
      const r = foreman(["probe", "--universe", String(HF_U), "--place", String(HF_P), "--fingerprint", leaky, "--key", fpKeyFile],
        { lookups: ["Private"], openCloud: true, fpResult: doc }, { script: path.join(scratch, "pipeline", "foreman.mjs") });
      const text = fs.existsSync(leaky) ? fs.readFileSync(leaky, "utf8") : "";
      check("control: a scratch copy without the post-decode redaction writes the \\u-escaped key into the file (so the layer is needed)",
        mutated !== foremanSrc && r.status === 0 && leaksIn(text) > 0, `${why(r)}\n        mutated=${mutated !== foremanSrc} leaks=${leaksIn(text)}`);
    } finally {
      fs.rmSync(scratch, { recursive: true, force: true });
    }
  }

  console.log("\n  probe --fingerprint: a failed task or a result that is not a fingerprint string writes nothing");
  for (const [label, opts, frag] of [
    ["the task ends FAILED (echoing the key)", { echo: "failed" }, 'PROBE FAILED — task state FAILED {"code":"SCRIPT_ERROR","message":"auth [key redacted]"}'],
    ["the result is an object, not a JSON string", { fpResult: { meta: {}, scripts: [] } }, "PROBE FAILED — luau/fingerprint.luau did not return one fingerprint JSON string"],
    ["the result is a string that is not JSON", { fpResult: "not json {KEY}" }, "PROBE FAILED — luau/fingerprint.luau did not return one fingerprint JSON string (the fingerprint result: not JSON)"],
    ["the result has no scripts array", { fpResult: JSON.stringify({ meta: { placeVersion: 39 } }) }, "(the fingerprint result: no scripts array)"],
  ]) {
    const out = outFile();
    const r = run(HF_U, HF_P, ["--fingerprint", out], { lookups: ["Private"], openCloud: true, ...opts });
    check(`probe --fingerprint, ${label} -> PROBE FAILED (exit 3), no output file`,
      r.status === 3 && r.stderr.includes(frag) && !fs.existsSync(out) && !r.stdout.includes("FINGERPRINT OK"), why(r));
  }

  console.log("\n  --version and --fingerprint are checked before the guard: a bad value costs no lookup and no key read");
  const BAD_VERSIONS = ["0", "-1", "1.5", "abc", "007", "1e3", "+39", "0x27", " 39", "39 ", "39/../1", "39%2f", "9007199254740993", ""];
  for (const mode of ["plain", "fingerprint"]) {
    const problems = [];
    for (const bad of [...BAD_VERSIONS, null]) {
      const out = outFile();
      const extra = mode === "fingerprint" ? ["--fingerprint", out] : [];
      // null: --version given last, with no value.
      const args = bad === null ? ["probe", "--universe", String(HF_U), "--place", String(HF_P), ...extra, "--key", fpKeyFile, "--version"]
        : ["probe", "--universe", String(HF_U), "--place", String(HF_P), ...extra, "--version", bad, "--key", fpKeyFile];
      const r = foreman(args, { lookups: ["Private"], openCloud: true, keyName: FP_KEY_NAME, fpResult: fpDoc() });
      const ok = r.status === 1 && r.stderr.includes("FOREMAN ERROR: probe: --version must be a positive integer") && fetched(r).length === 0 && keyReads(r) === 0 && !fs.existsSync(out);
      if (!ok) problems.push(`${JSON.stringify(bad)}: ${why(r)}`);
    }
    check(`${mode} probe: ${BAD_VERSIONS.length + 1} bad --version values exit 1 with no request, no key read, no file`, problems.length === 0, problems.join("\n        "));
  }
  {
    const r = foreman(["probe", "--universe", String(HF_U), "--place", String(HF_P), "--key", fpKeyFile, "--fingerprint"], { lookups: ["Private"], openCloud: true, keyName: FP_KEY_NAME });
    check("probe --fingerprint with no path -> exit 1 (usage), no request, no key read",
      r.status === 1 && r.stderr.includes("FOREMAN ERROR: usage: foreman.mjs probe") && fetched(r).length === 0 && keyReads(r) === 0, why(r));
  }
  {
    const r = run(HF_U, HF_P, ["--fingerprint", fpKeyFile], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() });
    check("probe --fingerprint aimed at the key file itself -> exit 1, no request, key file untouched",
      r.status === 1 && r.stderr.includes("the output must be a .json file") && fetched(r).length === 0 && keyReads(r) === 0
        && fs.readFileSync(fpKeyFile, "utf8") === `${KEY}\n`, why(r));
  }

  console.log("\n  probe --fingerprint: no output that aliases the key, an input or Foreman's own files (checked before the guard)");
  const canSymlink = (() => {
    try { fs.symlinkSync(fpKeyFile, path.join(tmp, "symlink-probe"), "file"); fs.unlinkSync(path.join(tmp, "symlink-probe")); return true; } catch { return false; }
  })();
  // A key file whose name ends in .json, so the .json rule alone cannot stop an alias of it.
  const jsonKeyDir = path.join(tmp, "json-key");
  fs.mkdirSync(jsonKeyDir);
  const jsonKey = path.join(jsonKeyDir, "fp-dummy-openapi-key.json");
  fs.writeFileSync(jsonKey, `${KEY}\n`);
  const keyLink = path.join(tmp, "x.json");
  fs.linkSync(fpKeyFile, keyLink);
  const jsonKeyLink = path.join(tmp, "json-key-hardlink.json");
  fs.linkSync(jsonKey, jsonKeyLink);
  const junction = path.join(os.tmpdir(), `stage-guard-junction-${process.pid}`);
  fs.symlinkSync(tmp, junction, "junction");
  /** A scratch <root>/T-Interactive/pipeline (lib, luau, foreman.mjs through `mutate`) with a dummy key at its default path. */
  const scratchPipeline = (mutate = (s) => s) => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), "stage-guard-out-"));
    const pipe = path.join(root, "T-Interactive", "pipeline");
    fs.mkdirSync(pipe, { recursive: true });
    fs.cpSync(path.join(PIPELINE, "lib"), path.join(pipe, "lib"), { recursive: true });
    fs.cpSync(path.join(PIPELINE, "luau"), path.join(pipe, "luau"), { recursive: true });
    const mutated = mutate(foremanSrc);
    fs.writeFileSync(path.join(pipe, "foreman.mjs"), mutated);
    const secrets = path.join(root, "T-Interactive", ".secrets");
    fs.mkdirSync(secrets);
    fs.writeFileSync(path.join(secrets, "openapi-key"), `${KEY}\n`);
    const committed = path.join(root, "gamemaster", "src-mirror", ".mirror-manifest.json");
    fs.mkdirSync(path.dirname(committed), { recursive: true });
    fs.writeFileSync(committed, "{\"format\":\"t-interactive-mirror/1\"}\n");
    return { root, pipe, secrets, key: path.join(secrets, "openapi-key"), committed, script: path.join(pipe, "foreman.mjs"), applied: mutated !== foremanSrc };
  };
  const bytes = (p) => (fs.existsSync(p) ? fs.readFileSync(p) : null);
  const sp = scratchPipeline();
  const spKeyLink = path.join(sp.root, "default-key-hardlink.json");
  fs.linkSync(sp.key, spKeyLink);
  const HF_ARGS = ["probe", "--universe", String(HF_U), "--place", String(HF_P)];
  const outCases = [
    // [label, args after the pair, script, key file that must stay byte-identical, other file that must stay byte-identical]
    ["a hard link to the key file, named x.json", ["--fingerprint", keyLink, "--key", fpKeyFile], FOREMAN, fpKeyFile, null, "the output file cannot be the key file or an input"],
    ["a .json key file reached through a junction", ["--fingerprint", path.join(junction, "json-key", "fp-dummy-openapi-key.json"), "--key", jsonKey], FOREMAN, jsonKey, null, "the output file cannot be the key file or an input"],
    ["a hard link to a .json key file", ["--fingerprint", jsonKeyLink, "--key", jsonKey], FOREMAN, jsonKey, null, "the output file cannot be the key file or an input"],
    ["the key file through a junction to its folder", ["--fingerprint", path.join(junction, "fp-dummy-openapi-key"), "--key", fpKeyFile], FOREMAN, fpKeyFile, null, "the output must be a .json file"],
    ["a .luau path", ["--fingerprint", path.join(tmp, "evil.luau"), "--key", fpKeyFile], FOREMAN, fpKeyFile, null, "the output must be a .json file"],
    ["the scratch copy's luau/FINGERPRINT.LUAU", ["--fingerprint", path.join(sp.pipe, "luau", "FINGERPRINT.LUAU")], sp.script, sp.key, path.join(sp.pipe, "luau", "fingerprint.luau"), "the output must be a .json file"],
    ["a .json file inside the scratch copy's .secrets", ["--fingerprint", path.join(sp.secrets, "fp.json")], sp.script, sp.key, null, "the output cannot be inside T-Interactive/.secrets"],
    ["the scratch copy's lib/engine-defaults.json", ["--fingerprint", path.join(sp.pipe, "lib", "engine-defaults.json")], sp.script, sp.key, path.join(sp.pipe, "lib", "engine-defaults.json"), "the output cannot be inside T-Interactive/pipeline"],
    ["a hard link to the scratch copy's default key (no --key given)", ["--fingerprint", spKeyLink], sp.script, sp.key, null, "the output file cannot be the key file or an input"],
    ["the scratch copy's committed mirror manifest", ["--fingerprint", sp.committed], sp.script, sp.key, sp.committed, "the output file cannot be the key file or an input"],
  ];
  // Pins for probe's other key inputs: each case names the sameFile message, so a probe that dropped
  // ROBLOX_OPENCLOUD_KEY_FILE or DEFAULT_KEY from its inputs fails here (the hard-link rule, later in
  // the order, would answer with another message).
  const envKeyDir = path.join(tmp, "env-key");
  fs.mkdirSync(envKeyDir);
  const envKey = path.join(envKeyDir, "fp-env-openapi-key.json");
  fs.writeFileSync(envKey, `${KEY}\n`);
  const envKeyLink = path.join(tmp, "env-key-hardlink.json");
  fs.linkSync(envKey, envKeyLink);
  outCases.push(
    ["a hard link to the ROBLOX_OPENCLOUD_KEY_FILE key (.json), another --key given", ["--fingerprint", envKeyLink, "--key", fpKeyFile], FOREMAN, envKey, null, "the output file cannot be the key file or an input", { ROBLOX_OPENCLOUD_KEY_FILE: envKey }],
    ["the ROBLOX_OPENCLOUD_KEY_FILE key (.json) through a junction, another --key given", ["--fingerprint", path.join(junction, "env-key", "fp-env-openapi-key.json"), "--key", fpKeyFile], FOREMAN, envKey, null, "the output file cannot be the key file or an input", { ROBLOX_OPENCLOUD_KEY_FILE: envKey }],
    ["a hard link to the scratch copy's default key, another --key given", ["--fingerprint", spKeyLink, "--key", fpKeyFile], sp.script, sp.key, null, "the output file cannot be the key file or an input"],
  );
  // The alternate-data-stream, dangling-link and hard-link rules.
  const spDangling = path.join(sp.root, "jdangling");
  fs.symlinkSync(path.join(sp.secrets, "newdir"), spDangling, "junction");
  const spEdHard = path.join(sp.root, "ed-hard.json");
  fs.linkSync(path.join(sp.pipe, "lib", "engine-defaults.json"), spEdHard);
  outCases.push(
    ["a stream on the scratch copy's .secrets folder (.secrets:x.json)", ["--fingerprint", `${sp.secrets}:x.json`], sp.script, sp.key, null, "the output must not name an alternate data stream"],
    ["a stream on a hard link to the key file (x.json:y.json)", ["--fingerprint", `${keyLink}:y.json`, "--key", fpKeyFile], FOREMAN, fpKeyFile, null, "the output must not name an alternate data stream"],
    ["a stream named as a folder (sub:str/x.json), refused before the key read", ["--fingerprint", path.join(sp.root, "sub:str", "x.json")], sp.script, sp.key, null, "the output must not name an alternate data stream"],
    ["a file under a dangling junction into the scratch .secrets", ["--fingerprint", path.join(spDangling, "x.json")], sp.script, sp.key, null, "a folder on the output path is a dangling link"],
    ["a hard link to the scratch copy's lib/engine-defaults.json (not an input)", ["--fingerprint", spEdHard], sp.script, sp.key, path.join(sp.pipe, "lib", "engine-defaults.json"), "the output must not be a hard-linked file"],
  );
  if (process.platform === "win32") {
    outCases.push(["the key file upper-cased (win32)", ["--fingerprint", fpKeyFile.toUpperCase(), "--key", fpKeyFile], FOREMAN, fpKeyFile, null, "the output must be a .json file"]);
    outCases.push(["a .json key file upper-cased (win32)", ["--fingerprint", jsonKey.toUpperCase(), "--key", jsonKey], FOREMAN, jsonKey, null, "the output file cannot be the key file or an input"]);
    outCases.push(["the scratch copy's .secrets through a \\\\?\\C:\\ device path (win32)", ["--fingerprint", `\\\\?\\${path.join(sp.secrets, "dev.json")}`], sp.script, sp.key, null, "the output cannot be inside T-Interactive/.secrets"]);
  }
  if (uncOk) {
    // SMB loopback aliases name a local file under another identity (and another device number).
    for (const u of uncForms(path.join(sp.secrets, "new.json"))) outCases.push([`a .json file in the scratch .secrets as ${u.slice(0, 16)}...`, ["--fingerprint", u], sp.script, sp.key, null, UNC_OUT]);
    outCases.push(["the scratch copy's lib/engine-defaults.json as \\\\localhost\\C$", ["--fingerprint", uncForms(path.join(sp.pipe, "lib", "engine-defaults.json"))[0]], sp.script, sp.key, path.join(sp.pipe, "lib", "engine-defaults.json"), UNC_OUT]);
    outCases.push(["the scratch copy's committed mirror manifest as \\\\127.0.0.1\\C$", ["--fingerprint", uncForms(sp.committed)[1]], sp.script, sp.key, sp.committed, UNC_OUT]);
    outCases.push(["a .json key file as \\\\?\\UNC\\localhost\\C$", ["--fingerprint", uncForms(jsonKey)[2], "--key", jsonKey], FOREMAN, jsonKey, null, UNC_OUT]);
    // The output is local and the --key is the UNC alias: sameFile matches by file index, not device.
    for (const u of uncForms(jsonKey)) outCases.push([`the local .json key file, --key given as ${u.slice(0, 16)}...`, ["--fingerprint", jsonKey, "--key", u], FOREMAN, jsonKey, null, "the output file cannot be the key file or an input"]);
  } else {
    console.log("  SKIP  UNC outputs: \\\\localhost\\C$\\ is not reachable here (the local-drive rule and UNC --key cases are untested in this run)");
  }
  if (canSymlink) {
    const toKey = path.join(tmp, "to-key.json");
    fs.symlinkSync(fpKeyFile, toKey, "file");
    outCases.push(["a symlink to the key file", ["--fingerprint", toKey, "--key", fpKeyFile], FOREMAN, fpKeyFile, null, "the output must not be a symbolic link or junction"]);
    const dangling = path.join(sp.root, "dangling.json");
    fs.symlinkSync(path.join(sp.secrets, "planted.json"), dangling, "file");
    outCases.push(["a dangling symlink into the scratch .secrets", ["--fingerprint", dangling], sp.script, sp.key, null, "the output must not be a symbolic link or junction"]);
  } else {
    console.log("  SKIP  symlink outputs: this account cannot create file symlinks (junction cases still run)");
  }
  for (const [label, extra, script, keyFile, other, frag, env = {}] of outCases) {
    const keyBefore = bytes(keyFile);
    const otherBefore = other ? bytes(other) : null;
    const r = foreman([...HF_ARGS, ...extra, "--version", "39"], { lookups: ["Private"], openCloud: true, keyName: path.basename(keyFile), fpResult: fpDoc() }, { script, env });
    check(`probe --fingerprint at ${label} -> exit 1, no request, no key read, the key${other ? " and the target" : ""} byte-identical`,
      r.status === 1 && r.stderr.includes(`FOREMAN ERROR: probe --fingerprint: ${frag}`) && fetched(r).length === 0 && keyReads(r) === 0
        && Buffer.compare(keyBefore, bytes(keyFile)) === 0 && (!other || Buffer.compare(otherBefore, bytes(other)) === 0), why(r));
  }
  check("  the scratch copy's .secrets holds only its key (nothing planted)", JSON.stringify(fs.readdirSync(sp.secrets)) === JSON.stringify(["openapi-key"]));

  console.log("\n  probe --fingerprint: a failed run leaves no older file behind");
  {
    const out = outFile();
    const first = run(HF_U, HF_P, ["--fingerprint", out, "--version", "39"], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() });
    const second = run(HF_U, HF_P, ["--fingerprint", out, "--version", "40"], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() });
    check("a good --version 39 run, then --version 40 answered with version 39 -> PROBE FAILED (exit 3) and the v39 file is gone",
      first.status === 0 && second.status === 3 && second.stderr.includes("loaded place version 39, asked for 40") && !fs.existsSync(out), `${why(first)}\n${why(second)}`);
    fs.mkdirSync(path.dirname(out), { recursive: true });
    fs.writeFileSync(out, fpDoc());
    const refused = run(HF_U, HF_P, ["--fingerprint", out, "--version", "39"], { lookups: ["Public"], openCloud: true, fpResult: fpDoc() });
    check("  an older file, then a run the guard refuses (Public) -> exit 5 and the older file is gone", guardRefusal(refused, `universe ${HF_U} is Public`) && !fs.existsSync(out), why(refused));
  }

  console.log("\n  probe: unknown, repeated and stray flags are refused before the guard");
  for (const [label, args, frag] of [
    ["a misspelled --verison 38 (would run unpinned)", [...HF_ARGS, "--fingerprint", outFile(), "--verison", "38", "--key", fpKeyFile], "(unknown flag --verison)"],
    ["stage-diff's --studio", [...HF_ARGS, "--fingerprint", outFile(), "--studio", "x.json", "--key", fpKeyFile], "(unknown flag --studio)"],
    ["--version given twice", [...HF_ARGS, "--version", "38", "--version", "39", "--key", fpKeyFile], "(--version given twice)"],
    ["a stray argument", ["probe", "--universe", String(HF_U), String(HF_P), "--place", String(HF_P), "--key", fpKeyFile], "(unexpected argument; value not shown)"],
  ]) {
    const r = foreman(args, { lookups: ["Private"], openCloud: true, keyName: FP_KEY_NAME, fpResult: fpDoc() });
    check(`probe, ${label} -> exit 1 (usage), no request, no key read`, r.status === 1 && r.stderr.includes("FOREMAN ERROR: usage: foreman.mjs probe") && r.stderr.includes(frag)
      && fetched(r).length === 0 && keyReads(r) === 0, why(r));
  }

  console.log("\n  mutation controls (scratch copies): each guard removed lets its case through");
  const scratches = [sp.root];
  try {
    {
      const m = scratchPipeline((s) => inFn(s, "cmdProbeFingerprint", "  assertOutputPath(\"probe --fingerprint\",", "  void (\"probe --fingerprint\","));
      scratches.push(m.root);
      // The key reached through a junction to its folder: the unguarded run removes it (the stale-file
      // rmSync) and then cannot load it; a hard link would only lose its own name.
      const secretsJunction = path.join(m.root, "secrets-junction");
      fs.symlinkSync(m.secrets, secretsJunction, "junction");
      const r = foreman([...HF_ARGS, "--fingerprint", path.join(secretsJunction, "openapi-key"), "--version", "39"], { lookups: ["Private"], openCloud: true, keyName: "openapi-key", fpResult: fpDoc() }, { script: m.script });
      check("control: without probe's assertOutputPath call, --fingerprint <junction to .secrets>/openapi-key destroys the (dummy) default key",
        m.applied && !fs.existsSync(m.key) && r.status !== 0, `applied=${m.applied} keyLeft=${fs.existsSync(m.key)} ${why(r)}`);
      fs.rmSync(secretsJunction, { recursive: true, force: true });
    }
    {
      const m = scratchPipeline((s) => inFn(s, "cmdProbeFingerprint", "  fs.rmSync(outPath, { force: true });\n", ""));
      scratches.push(m.root);
      const out = path.join(m.root, "reports", "stage-fingerprint.json");
      const first = foreman([...HF_ARGS, "--fingerprint", out, "--version", "39", "--key", fpKeyFile], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() }, { script: m.script });
      const second = foreman([...HF_ARGS, "--fingerprint", out, "--version", "40", "--key", fpKeyFile], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() }, { script: m.script });
      check("control: without the rmSync, the v39 file survives a failed --version 40 run (so the removal is load-bearing)",
        m.applied && first.status === 0 && second.status === 3 && fs.existsSync(out) && JSON.parse(fs.readFileSync(out, "utf8")).probe?.version === 39, `applied=${m.applied} ${why(second)}`);
    }
    {
      const m = scratchPipeline((s) => inFn(s, "assertOutputPath", '  if (danglingLinkOnPath(outPath)) refuse("a folder on the output path is a dangling link");\n', ""));
      scratches.push(m.root);
      const jd = path.join(m.root, "jdangling");
      fs.symlinkSync(path.join(m.secrets, "newdir"), jd, "junction");
      const r = foreman([...HF_ARGS, "--fingerprint", path.join(jd, "x.json"), "--version", "39"], { lookups: ["Private"], openCloud: true, keyName: "openapi-key", fpResult: fpDoc() }, { script: m.script });
      check("control: without the dangling-link rule, --fingerprint <dangling junction into .secrets>/x.json passes the output guard: the key is read and Open Cloud called",
        m.applied && r.status !== 0 && keyReads(r) === 1 && apisOf(r).length > 0, `applied=${m.applied} ${why(r)}`);
    }
    {
      // The junction alias of a .json key named only by ROBLOX_OPENCLOUD_KEY_FILE (another --key given).
      const m = scratchPipeline((s) => inFn(s, "cmdProbeFingerprint", "DEFAULT_KEY, process.env.ROBLOX_OPENCLOUD_KEY_FILE, FINGERPRINT_LUAU", "DEFAULT_KEY, FINGERPRINT_LUAU"));
      scratches.push(m.root);
      const eKeyDir = path.join(m.root, "env-key");
      fs.mkdirSync(eKeyDir);
      const eKey = path.join(eKeyDir, "env-openapi-key.json");
      fs.writeFileSync(eKey, `${KEY}\n`);
      const eJunction = path.join(m.root, "env-junction");
      fs.symlinkSync(eKeyDir, eJunction, "junction");
      const before = bytes(eKey);
      const r = foreman([...HF_ARGS, "--fingerprint", path.join(eJunction, "env-openapi-key.json"), "--version", "39", "--key", fpKeyFile], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() },
        { script: m.script, env: { ROBLOX_OPENCLOUD_KEY_FILE: eKey } });
      check("control: without ROBLOX_OPENCLOUD_KEY_FILE in probe's inputs, a junction alias of that (.json) key file is replaced",
        m.applied && Buffer.compare(before, bytes(eKey) ?? Buffer.alloc(0)) !== 0, `applied=${m.applied} ${why(r)}`);
    }
    if (uncOk) {
      {
        const m = scratchPipeline((s) => inFn(s, "assertOutputPath", '  if (offLocalDrive(id)) refuse("the output must be on a local drive (no UNC or device path)");\n', ""));
        scratches.push(m.root);
        const r = foreman([...HF_ARGS, "--fingerprint", uncForms(path.join(m.secrets, "new.json"))[0], "--version", "39"], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() }, { script: m.script });
        check("control: without the local-drive rule, --fingerprint <\\\\localhost\\C$ alias in .secrets> plants a file in .secrets",
          m.applied && r.status === 0 && fs.existsSync(path.join(m.secrets, "new.json")), `applied=${m.applied} ${why(r)}`);
      }
      {
        const m = scratchPipeline((s) => inFn(s, "sameFile", "return sa.ino === sb.ino;", "return sa.dev === sb.dev && sa.ino === sb.ino;"));
        scratches.push(m.root);
        const k = path.join(m.root, "k.json");
        fs.writeFileSync(k, `${KEY}\n`);
        const before = bytes(k);
        const r = foreman([...HF_ARGS, "--fingerprint", k, "--version", "39", "--key", uncForms(k)[0]], { lookups: ["Private"], openCloud: true, fpResult: fpDoc() }, { script: m.script });
        check("control: with sameFile comparing the device too, --key <\\\\localhost\\C$ alias of k.json> --fingerprint <k.json> destroys the (dummy) key",
          m.applied && Buffer.compare(before, bytes(k) ?? Buffer.alloc(0)) !== 0, `applied=${m.applied} ${why(r)}`);
      }
    } else {
      console.log("  SKIP  UNC controls: \\\\localhost\\C$\\ is not reachable here");
    }
  } finally {
    for (const p of scratches) fs.rmSync(p, { recursive: true, force: true });
    fs.rmSync(junction, { recursive: true, force: true });
  }
}

console.log("\nforeman CLI — (c) stage, verify and ship from a temporary game folder");
// loadGame(slug) is path.join(games/, slug), so the temporary game is reached by
// a slug relative to games/. On another drive no relative path exists; then the
// folder goes inside games/ for the test's duration.
let gamesRoot = fs.mkdtempSync(path.join(os.tmpdir(), "stage-guard-games-"));
if (path.isAbsolute(path.relative(GAMES, gamesRoot))) {
  fs.rmSync(gamesRoot, { recursive: true, force: true });
  gamesRoot = fs.mkdtempSync(path.join(GAMES, ".stage-guard-test-"));
}
const KEY_NAME = "dummy-openapi-key-for-tests";
const BUILD_SHIM = [
  "const fs = process.getBuiltinModule(\"node:fs\");",
  "const a = process.argv;",
  "const keyEnv = Object.keys(process.env).filter((k) => /^ROBLOX_OPENCLOUD_KEY/i.test(k));",
  "fs.writeFileSync(a[a.indexOf(\"--output\") + 1], \"fake rbxl from \" + a[2] + \" keyEnv=\" + JSON.stringify(keyEnv));",
  "",
].join("\n");
let gameCount = 0;
/** A game folder with a dummy key file, an empty src/, and a `build` shim standing in for rojo. */
function makeGame(name, config, { key = true, root = gamesRoot, keyContent = `${KEY}\n` } = {}) {
  const dir = path.join(root, `${name}-${++gameCount}`);
  fs.mkdirSync(path.join(dir, "src"), { recursive: true });
  fs.writeFileSync(path.join(dir, "game.json"), `${JSON.stringify({ name, keyFile: key ? KEY_NAME : "no-such-key", playtestRequired: false, ...config }, null, 2)}\n`);
  if (key) fs.writeFileSync(path.join(dir, KEY_NAME), keyContent);
  fs.writeFileSync(path.join(dir, "build"), BUILD_SHIM);
  return { dir, slug: path.relative(GAMES, dir), built: (f) => fs.existsSync(path.join(dir, "releases", f)) };
}
const TEST_STAGING = { universeId: TEST_U, placeId: TEST_P };
const HF_STAGING = { universeId: HF_U, placeId: HF_P };
try {
  const games = [
    ["universe 123", makeGame("u123", { staging: { universeId: 123, placeId: 1 } }, { key: false }), "universe 123 is not a stage target"],
    ["traversal placeId", makeGame("traversal", { staging: { universeId: TEST_U, placeId: TRAVERSAL } }, { key: false }), `place ${JSON.stringify(TRAVERSAL)} is not the stage place of universe ${TEST_U}`],
    ["mismatched pair", makeGame("mismatch", { staging: { universeId: TEST_U, placeId: HF_P } }, { key: false }), `place ${HF_P} is not the stage place of universe ${TEST_U}`],
  ];
  for (const [label, game, frag] of games) {
    for (const cmd of ["stage", "verify"]) {
      const r = foreman([cmd, game.slug]);
      check(`${cmd} with staging ${label} exits 5, no request, no key, no build`,
        guardRefusal(r, frag) && fetched(r).length === 0 && !/API key file|No API key/.test(r.stderr) && !fs.existsSync(path.join(game.dir, "releases")), why(r));
    }
  }
  {
    const game = makeGame("private", { staging: TEST_STAGING }, { key: false });
    const r = foreman(["stage", game.slug], { lookups: ["Private"] });
    check("stage on a Private stage pair passes the guard, then stops at the missing key (before any build or upload)",
      r.status === 1 && r.stdout.includes(`stage guard: universe ${TEST_U} place ${TEST_P}`) && r.stderr.includes("API key file not found")
        && fetched(r).length === 1 && fetched(r)[0].startsWith("https://develop.roblox.com/") && !fs.existsSync(path.join(game.dir, "releases")), why(r));
  }

  console.log("\n  (1)(2) stage and verify: a key with a line break is refused before any Open Cloud request or build");
  for (const cmd of ["stage", "verify"]) {
    const lookups = cmd === "stage" ? ["Private", "Private"] : ["Private"];
    {
      const game = makeGame(`split-${cmd}`, { staging: TEST_STAGING }, { keyContent: `${SPLIT_A}\r\n${SPLIT_B}\n` });
      const r = foreman([cmd, game.slug], { lookups, openCloud: true, keyName: KEY_NAME });
      check(`${cmd}, key file with an inner CRLF -> exits non-zero at loadKey; no Open Cloud request, no build, no key text`,
        keyRefused(r) && keyReads(r) === 1 && !fs.existsSync(path.join(game.dir, "releases")), why(r));
    }
    {
      const game = makeGame(`split-env-${cmd}`, { staging: TEST_STAGING }, { key: false });
      const r = foreman([cmd, game.slug], { lookups, openCloud: true }, { env: { ROBLOX_OPENCLOUD_KEY: `${SPLIT_A}\r\n${SPLIT_B}` } });
      check(`${cmd}, ROBLOX_OPENCLOUD_KEY with an inner CRLF -> exits non-zero at loadKey; no Open Cloud request, no build, no key text`,
        keyRefused(r) && !fs.existsSync(path.join(game.dir, "releases")), why(r));
    }
  }
  {
    const game = makeGame("env-stage-ok", { staging: TEST_STAGING }, { key: false });
    const r = foreman(["stage", game.slug], { lookups: ["Private", "Private"], openCloud: true },
      { env: { ROBLOX_OPENCLOUD_KEY: KEY, ROBLOX_OPENCLOUD_KEY_FILE: path.join(tmp, "unused-key-file") } });
    const built = game.built("staging.rbxl") ? fs.readFileSync(path.join(game.dir, "releases", "staging.rbxl"), "utf8") : "(not built)";
    check("(6) control: stage with ROBLOX_OPENCLOUD_KEY publishes once, keyed; the rojo child saw neither key variable",
      r.status === 0 && publishesOf(r).length === 1 && publishesOf(r)[0].keyed && built.endsWith("keyEnv=[]"), `${why(r)}\n        staging.rbxl: ${built}`);
  }
  {
    const game = makeGame("stage-echo", { staging: TEST_STAGING });
    const r = foreman(["stage", game.slug], { lookups: ["Private", "Private"], openCloud: true, fault: "body" });
    check("stage, the fake Open Cloud echoes the key in a 403 body -> exits 1, printed as [key redacted]",
      r.status === 1 && r.stderr.includes("FOREMAN ERROR: Open Cloud 403 on") && r.stderr.includes("invalid api key [key redacted]") && publishesOf(r).length === 1, why(r));
  }
  {
    const game = makeGame("verify-echo", { staging: TEST_STAGING });
    const r = foreman(["verify", game.slug], { lookups: ["Private"], openCloud: true, fault: "throw" });
    check("verify, the fake Open Cloud quotes the key in a transport error -> exits 1, printed as [key redacted]",
      r.status === 1 && r.stderr.includes("stub transport failure for x-api-key [key redacted]") && apisOf(r).length === 1, why(r));
  }

  console.log("\n  (8) stage, verify and ship: 200 answers that echo the key reach neither the output nor releases/");
  const REL = (game) => path.join(game.dir, "releases");
  const noFileLeaks = (game, min) => { const f = leakyFiles(REL(game)); return f.leaks.length === 0 && f.count >= min; };
  const fileWhy = (game) => { const f = leakyFiles(REL(game)); return `\n        releases/: ${f.count} file(s), key in: ${f.leaks.join(", ") || "none"}`; };
  for (const [label, keyed, escape] of [
    ["key file", { key: true }, undefined],
    ["ROBLOX_OPENCLOUD_KEY with / \" \\, \\uXXXX-escaped", { key: false, env: ESC_ENV }, "unicode"],
    ["ROBLOX_OPENCLOUD_KEY with / \" \\, \\/-escaped", { key: false, env: ESC_ENV }, "slash"],
  ]) {
    const run = (cmd, name, config, opts) => {
      const game = makeGame(name, config, { key: keyed.key });
      return { game, r: foreman([cmd, game.slug], { openCloud: true, escape, ...opts }, { env: keyed.env ?? {} }) };
    };
    {
      const { game, r } = run("verify", "echo-verify-failed", { staging: TEST_STAGING }, { lookups: ["Private"], echo: "failed" });
      const rec = fileText(REL(game), "last-verify.json");
      check(`verify (${label}), poll state, task.error and logs echo the key in 200s -> VERIFY FAILED (exit 3); printed and recorded as [key redacted]`,
        r.status === 3 && r.stdout.includes("  state=PROCESSING [key redacted]\n") && r.stdout.includes("  [engine] engine log [key redacted]\n")
          && r.stdout.includes('  [engine] {"structured":"[key redacted]"}\n') && echoRun(r)
          && r.stderr.includes('VERIFY FAILED — task state FAILED {"code":"SCRIPT_ERROR","message":"auth [key redacted]"}')
          && rec.includes('"message": "auth [key redacted]"') && rec.includes("engine log [key redacted]") && noFileLeaks(game, 1), `${why(r)}${fileWhy(game)}`);
    }
    {
      const { game, r } = run("verify", "echo-verify-complete", { staging: TEST_STAGING }, { lookups: ["Private"], echo: "complete" });
      const rec = fileText(REL(game), "last-verify.json");
      check(`verify (${label}), output.results echo the key in a 200 -> VERIFY PASSED; printed and recorded as [key redacted]`,
        r.status === 0 && r.stdout.includes("VERIFY PASSED") && r.stdout.includes('"echo": "[key redacted]"') && echoRun(r)
          && rec.includes('"echo": "[key redacted]"') && rec.includes('"name": "[key redacted]"') && noFileLeaks(game, 1), `${why(r)}${fileWhy(game)}`);
    }
    {
      const { game, r } = run("stage", "echo-stage", { staging: TEST_STAGING }, { lookups: ["Private", "Private"], echo: "complete" });
      const rec = fileText(REL(game), "last-stage.json");
      check(`stage (${label}), the 200 publish answer echoes the key -> staged; printed and recorded as [key redacted]`,
        r.status === 0 && r.stdout.includes("version 42-[key redacted]") && publishesOf(r).length === 1 && publishesOf(r)[0].keyed
          && rec.includes('"note": "published by [key redacted]"') && rec.includes('"[key redacted]": "[key redacted]"') && noFileLeaks(game, 2), `${why(r)}${fileWhy(game)}`);
    }
  }
  {
    const game = makeGame("echo-ship", { staging: TEST_STAGING, live: TEST_STAGING });
    const r = foreman(["ship", game.slug, "--force"], { lookups: ["Private", "Private", "Private", "Private", "Private"], openCloud: true, echo: "complete" });
    const files = fs.existsSync(REL(game)) ? fs.readdirSync(REL(game)) : [];
    check("ship, every Open Cloud answer echoes the key in a 200 -> published; no key in the output, any releases/ file name or content",
      r.status === 0 && r.stdout.includes("PUBLISHED config.live — version 42-[key redacted]") && publishesOf(r).length === 2
        && files.includes("release-42-[key redacted].json") && noFileLeaks(game, 6), `${why(r)}${fileWhy(game)} files=${files.join(", ")}`);
  }

  console.log("\n  build place: stage and ship refuse it, probe and verify may run Luau there");
  {
    const game = makeGame("hf-stage", { staging: HF_STAGING });
    const r = foreman(["stage", game.slug], { lookups: ["Private", "Private"], openCloud: true, keyName: KEY_NAME });
    check("stage on the Hold Fast pair exits 5 (build place), no request, no key read, no build",
      guardRefusal(r, BUILD_PLACE) && fetched(r).length === 0 && keyReads(r) === 0 && !fs.existsSync(path.join(game.dir, "releases")), why(r));
  }
  {
    const game = makeGame("hf-ship-staging", { staging: HF_STAGING, live: TEST_STAGING });
    const r = foreman(["ship", game.slug, "--force"], { lookups: ["Private", "Private", "Private"], openCloud: true, keyName: KEY_NAME });
    check("ship with staging on the Hold Fast pair exits 5 (build place), no request, no key read, no build",
      guardRefusal(r, BUILD_PLACE) && fetched(r).length === 0 && keyReads(r) === 0 && !game.built("staging.rbxl"), why(r));
  }
  {
    const game = makeGame("hf-verify", { staging: HF_STAGING });
    const r = foreman(["verify", game.slug], { lookups: ["Private"], openCloud: true, keyName: KEY_NAME });
    check("verify on the Hold Fast pair passes the guard (purpose luau) and runs only Luau on that pair",
      r.status === 0 && r.stdout.includes("VERIFY PASSED") && lookupsOf(r).length === 1 && keyReads(r) === 1
        && apisOf(r).length > 0 && onlyPairs(r, HF_PAIR) && publishesOf(r).length === 0 && apisOf(r).every((x) => x.keyed), why(r));
  }
  {
    const keyFile = path.join(tmp, KEY_NAME);
    fs.writeFileSync(keyFile, `${KEY}\n`);
    const r = probe(HF_U, HF_P, { lookups: ["Private"], openCloud: true, keyName: KEY_NAME }, keyFile);
    check("probe on the Hold Fast pair passes the guard (purpose luau) and completes against that pair only",
      r.status === 0 && r.stdout.includes("PROBE OK") && lookupsOf(r).length === 1 && keyReads(r) === 1
        && apisOf(r).length > 0 && onlyPairs(r, HF_PAIR) && publishesOf(r).length === 0, why(r));
  }

  console.log("\n  stage re-runs the guard after the build");
  {
    const game = makeGame("stage-public", { staging: TEST_STAGING });
    const r = foreman(["stage", game.slug], { lookups: ["Private", "Public"], openCloud: true, keyName: KEY_NAME });
    check("stage, lookups Private then Public -> exits 5 (live_publish) after the build, zero publish requests",
      guardRefusal(r, `universe ${TEST_U} is Public`) && lookupsOf(r).length === 2 && apisOf(r).length === 0 && keyReads(r) === 1 && game.built("staging.rbxl"), why(r));
  }
  {
    const game = makeGame("stage-ok", { staging: TEST_STAGING });
    const r = foreman(["stage", game.slug], { lookups: ["Private", "Private"], openCloud: true, keyName: KEY_NAME });
    const p = publishesOf(r);
    check("control: stage on the Private test experience publishes once, to that pair, with the key",
      r.status === 0 && lookupsOf(r).length === 2 && p.length === 1 && p[0].method === "POST" && p[0].keyed
        && p[0].url === `https://apis.roblox.com/universes/v1/${TEST_U}/places/${TEST_P}/versions?versionType=Published` && apisOf(r).length === 1, why(r));
  }

  console.log("\n  ship: config.live must pass the guard too (staging = test experience, --force, fake rojo)");
  const shipCase = (name, live, lookups) => {
    const game = makeGame(name, { staging: TEST_STAGING, live });
    return { game, r: foreman(["ship", game.slug, "--force"], { lookups, openCloud: true, keyName: KEY_NAME }) };
  };
  const stagedOnly = (r) => publishesOf(r).length === 1 && pairOf(publishesOf(r)[0].url) === TEST_PAIR && onlyPairs(r, TEST_PAIR);
  {
    const { game, r } = shipCase("ship-123", { universeId: 123, placeId: 1 }, ["Private", "Private", "Private"]);
    check("ship, config.live 123/1 -> exits 5 (not a stage target); only the staging publish went out, no live build, no third key read",
      guardRefusal(r, "universe 123 is not a stage target") && lookupsOf(r).length === 3 && stagedOnly(r) && keyReads(r) === 2 && !game.built("live.rbxl"), why(r));
  }
  {
    const { game, r } = shipCase("ship-mismatch", { universeId: TEST_U, placeId: HF_P }, ["Private", "Private", "Private"]);
    check("ship, config.live a mismatched pair -> exits 5; only the staging publish went out",
      guardRefusal(r, `place ${HF_P} is not the stage place of universe ${TEST_U}`) && lookupsOf(r).length === 3 && stagedOnly(r) && keyReads(r) === 2 && !game.built("live.rbxl"), why(r));
  }
  {
    const { game, r } = shipCase("ship-hf", HF_STAGING, ["Private", "Private", "Private", "Private", "Public"]);
    check("ship, config.live the Hold Fast pair -> exits 5 (build place) before its lookup or key read; nothing sent to that pair",
      guardRefusal(r, BUILD_PLACE) && lookupsOf(r).length === 3 && !lookupsOf(r).some((x) => x.url.endsWith(`ids=${HF_U}`))
        && stagedOnly(r) && keyReads(r) === 2 && !game.built("live.rbxl"), why(r));
  }
  {
    const { game, r } = shipCase("ship-goes-public", TEST_STAGING, ["Private", "Private", "Private", "Private", "Public"]);
    check("ship, config.live Private at the first guard, Public at the re-check -> exits 5 (live_publish) after the live build, no live publish",
      guardRefusal(r, `universe ${TEST_U} is Public`) && lookupsOf(r).length === 5 && stagedOnly(r) && keyReads(r) === 3 && game.built("live.rbxl"), why(r));
  }
  {
    const { r } = shipCase("ship-ok", TEST_STAGING, ["Private", "Private", "Private", "Private", "Private"]);
    const p = publishesOf(r);
    check("control: ship with config.live the Private test experience publishes twice, both to that pair",
      r.status === 0 && r.stdout.includes("PUBLISHED config.live") && lookupsOf(r).length === 5 && p.length === 2 && p.every((x) => x.keyed && pairOf(x.url) === TEST_PAIR) && onlyPairs(r, TEST_PAIR), why(r));
  }

  console.log("\n  the review's mutation, run for real on a scratch copy of the pipeline");
  {
    const scratch = fs.mkdtempSync(path.join(os.tmpdir(), "stage-guard-mutant-"));
    try {
      fs.cpSync(path.join(PIPELINE, "lib"), path.join(scratch, "pipeline", "lib"), { recursive: true });
      const mutated = reviewMutation(foremanSrc);
      fs.writeFileSync(path.join(scratch, "pipeline", "foreman.mjs"), mutated);
      fs.mkdirSync(path.join(scratch, "games"));
      check("  the mutation applies to the scratch copy", mutated !== foremanSrc && mutated.includes(".then(() => live)"));
      for (const [label, live, frag] of [
        ["123456/654321", { universeId: 123456, placeId: 654321 }, "universe 123456 is not a stage target"],
        ["the Hold Fast pair", HF_STAGING, BUILD_PLACE],
      ]) {
        const game = makeGame("mut", { staging: TEST_STAGING, live }, { root: path.join(scratch, "games") });
        const r = foreman(["ship", path.basename(game.dir), "--force"], { lookups: ["Private", "Private", "Private", "Private", "Private"], openCloud: true, keyName: KEY_NAME }, { script: path.join(scratch, "pipeline", "foreman.mjs") });
        check(`mutated ship, config.live ${label} -> exits 5 at the Open Cloud client check; only the staging publish went out`,
          guardRefusal(r, frag) && r.stderr.includes(CHOKE) && stagedOnly(r) && apisOf(r).every((x) => pairOf(x.url) === TEST_PAIR), why(r));
      }
    } finally {
      fs.rmSync(scratch, { recursive: true, force: true });
    }
  }

  console.log("\n  (1) the top-level error print redacts a key the run loaded (scratch copy of the pipeline)");
  {
    const scratch = fs.mkdtempSync(path.join(os.tmpdir(), "stage-guard-redact-"));
    try {
      fs.cpSync(path.join(PIPELINE, "lib"), path.join(scratch, "pipeline", "lib"), { recursive: true });
      const mutated = inFn(foremanSrc, "cmdProbe", PROBING, `  throw new Error(\`simulated failure quoting \${stage.key}\`);\n${PROBING}`);
      fs.writeFileSync(path.join(scratch, "pipeline", "foreman.mjs"), mutated);
      check("  the mutation applies to the scratch copy", mutated !== foremanSrc && mutated.includes("simulated failure quoting"));
      const r = foreman(["probe", "--universe", String(TEST_U), "--place", String(TEST_P), "--key", probeKeyFile], { lookups: ["Private"], openCloud: true },
        { script: path.join(scratch, "pipeline", "foreman.mjs") });
      check("mutated probe throws an error quoting the loaded key -> exits 1, printed as [key redacted]",
        r.status === 1 && r.stderr.includes("FOREMAN ERROR: simulated failure quoting [key redacted]") && apisOf(r).length === 0, why(r));
    } finally {
      fs.rmSync(scratch, { recursive: true, force: true });
    }
  }
} finally {
  fs.rmSync(gamesRoot, { recursive: true, force: true });
  fs.rmSync(tmp, { recursive: true, force: true });
}
console.log("\nopencloud.mjs — a key pasted where a key-file path belongs is refused and never echoed");
{
  const pastedKey = "AbC+dEf/GhI+jKl/MnO=";
  const forms = [pastedKey, pastedKey.replace(/\//g, "\\"), path.resolve(pastedKey)];
  const echoes = (message) => forms.some((form) => String(message).includes(form));
  const saved = { key: process.env.ROBLOX_OPENCLOUD_KEY, file: process.env.ROBLOX_OPENCLOUD_KEY_FILE };
  delete process.env.ROBLOX_OPENCLOUD_KEY;
  try {
    delete process.env.ROBLOX_OPENCLOUD_KEY_FILE;
    const viaArg = loadOutcome(pastedKey);
    check("--key / keyFile holding a key: refused, message names the source, value not shown",
      !viaArg.ok && !echoes(viaArg.err?.message) && /--key \/ game\.json keyFile; value not shown/.test(String(viaArg.err?.message)),
      viaArg.ok ? "loaded" : "message leaked or wrong");
    process.env.ROBLOX_OPENCLOUD_KEY_FILE = pastedKey;
    const viaEnv = loadOutcome(undefined);
    check("ROBLOX_OPENCLOUD_KEY_FILE holding a key: refused, message names the source, value not shown",
      !viaEnv.ok && !echoes(viaEnv.err?.message) && /ROBLOX_OPENCLOUD_KEY_FILE; value not shown/.test(String(viaEnv.err?.message)),
      viaEnv.ok ? "loaded" : "message leaked or wrong");
  } finally {
    if (saved.key === undefined) delete process.env.ROBLOX_OPENCLOUD_KEY; else process.env.ROBLOX_OPENCLOUD_KEY = saved.key;
    if (saved.file === undefined) delete process.env.ROBLOX_OPENCLOUD_KEY_FILE; else process.env.ROBLOX_OPENCLOUD_KEY_FILE = saved.file;
  }
}

check(`no dummy key text in the stdout/stderr of any of the ${cliRuns} foreman runs above`, cliLeaks === 0, `${cliLeaks} run(s) leaked`);
} finally {
  if (tmp) fs.rmSync(tmp, { recursive: true, force: true });
}

console.log(`\n${failures === 0 ? "ALL STAGE GUARD TESTS PASSED" : failures + " STAGE GUARD TEST(S) FAILED"}`);
process.exit(failures === 0 ? 0 : 1);
