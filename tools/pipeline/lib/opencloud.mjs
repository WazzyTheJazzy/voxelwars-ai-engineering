// Open Cloud client — place publishing + headless Luau execution.
// Endpoints verified against Roblox creator-docs 2026-08-28.
//   publish : POST https://apis.roblox.com/universes/v1/{u}/places/{p}/versions?versionType=Published
//   luau    : POST https://apis.roblox.com/cloud/v2/universes/{u}/places/{p}/luau-execution-session-tasks
// The create-task response carries a `path`; poll and read logs from THAT rather
// than rebuilding the URL, because the version/session ids are server-assigned.
//
// Defense in depth behind lib/stage-guard.mjs (which foreman.mjs runs before it
// loads the key): publishPlace/createLuauTask refuse any id that is not plain
// digits, and request() is the choke point every keyed request passes. It refuses
// a URL that leaves apis.roblox.com, is not in canonical form, carries a
// dot-segment, backslash or any percent-encoding in its path, or is not one of the
// endpoints Foreman uses:
//   POST /universes/v1/{u}/places/{p}/versions?versionType=Published|Saved
//   POST /cloud/v2/universes/{u}/places/{p}[/versions/{v}]/luau-execution-session-tasks
//   GET  /cloud/v2/universes/{u}/places/{p}[/versions/{v}]/luau-execution-session-tasks
//   GET  /cloud/v2/universes/{u}/places/{p}[/versions/{v}]/luau-execution-sessions/{s}/tasks/{t}[/logs]
// and it reads the universe/place pair back out of the final path and runs the
// stage guard's offline pair check (assertStagePair) on it: a publish URL needs a
// pair on STAGE_TARGETS that is not a build place, a Luau URL (including a
// server-supplied task.path) needs a pair on STAGE_TARGETS. Every refusal is a
// StageGuardError (Foreman exit 5): kind "universe" for the pair check, kind
// "request" ("refusing Open Cloud request: ...") for everything else. It is thrown
// before fetch, so the x-api-key header is never built for it. Privacy is the
// command's guard's job (it needs the network); this check is offline.
//
// The key never reaches output or a record: loadKey refuses a key with whitespace
// or control characters (a header error would quote it); request() rethrows any
// fetch failure with the key replaced by "[key redacted]", and redacts EVERY
// response body the moment it is read, whatever the status (a 200 can echo the
// key too: a task's error or state, its logs, its output.results, a publish
// answer), as sent, JSON-escaped, and inside decoded JSON strings (a \uXXXX escape
// hides it from a text search), so no caller ever holds an unredacted answer;
// redactKeys() does the same for every key loadKey returned (foreman.mjs runs its
// top-level error print and every releases/ record through it).
import fs from "node:fs";
import { assertStagePair, requestRefusal, StageGuardError } from "./stage-guard.mjs";

const BASE = "https://apis.roblox.com";
const PUBLISH_PREFIX = "/universes/v1/";
const LUAU_PREFIX = "/cloud/v2/universes/";
const CLIENT_CHECK = "[Open Cloud client check on the request URL]";
// Every keyed URL names a pair (the loose `pair` match, checked first so a foreign
// pair is refused as such), and must then be exactly one of the endpoints below.
const KEYED_APIS = [
  {
    purpose: "publish",
    pair: /^\/universes\/v1\/(\d+)\/places\/(\d+)(?:\/|$)/,
    path: /^\/universes\/v1\/\d+\/places\/\d+\/versions$/,
    search: /^\?versionType=(?:Published|Saved)$/,
    endpoint: "the place-version publish endpoint",
    methods: () => ["POST"],
  },
  {
    purpose: "luau",
    pair: /^\/cloud\/v2\/universes\/(\d+)\/places\/(\d+)(?:\/|$)/,
    path: /^\/cloud\/v2\/universes\/(\d+)\/places\/(\d+)\/(?:versions\/\d+\/)?luau-execution-session(?:-tasks|s\/[^/]+\/tasks\/[^/]+(?:\/logs)?)$/,
    search: /^$/,
    endpoint: "a Luau execution task endpoint",
    // POST only creates a task; reading a task or its logs is GET.
    methods: (pathname) => (pathname.endsWith("/luau-execution-session-tasks") ? ["GET", "POST"] : ["GET"]),
  },
];
/** What loadKey accepts once trimmed: one run of printable ASCII, no spaces. */
const KEY_SHAPE = /^[\x21-\x7E]+$/;
const REDACTED = "[key redacted]";
/** Every key loadKey has returned in this process (for redactKeys). */
const LOADED_KEYS = new Set();

const refuseRequest = (why) => requestRefusal(why, CLIENT_CHECK);

/** Throws a kind "request" StageGuardError unless every given id is a number or
 * string whose String() is plain digits. The value itself is never shown. */
function assertDigitIds(fn, ids) {
  for (const [name, value] of Object.entries(ids)) {
    const ok = (typeof value === "number" || typeof value === "string") && /^\d+$/.test(String(value));
    if (!ok) throw refuseRequest(`${fn}: ${name} must be plain digits (no Open Cloud URL is built from it)`);
  }
}

/**
 * The choke point's URL check (exported for tests; request() is its only caller).
 * Throws StageGuardError unless `method url` is one of the endpoints above on
 * apis.roblox.com under `prefix`, in canonical form, with no traversal or
 * percent-encoding in its path, naming a universe/place pair the stage guard
 * allows for that API.
 */
export function assertSafeUrl(method, url, prefix) {
  if (typeof prefix !== "string" || !prefix.startsWith("/")) throw refuseRequest("no expected API prefix");
  // Check the raw text too: the URL parser resolves ".." and "%2e%2e" segments
  // away, so the parsed pathname alone would hide them.
  const text = String(url);
  const raw = text.split(/[?#]/)[0];
  let parsed;
  try { parsed = new URL(text); } catch { throw refuseRequest("the URL does not parse"); }
  for (const p of [raw, parsed.pathname]) {
    if (/\.\.|%|\\/.test(p)) throw refuseRequest("traversal sequence or percent-encoding in the URL path");
  }
  // Foreman builds canonical URLs only; anything the parser rewrites (credentials,
  // a port, a single-dot segment, case in the host) is not one of them.
  if (raw !== `${parsed.origin}${parsed.pathname}` || parsed.hash) {
    throw refuseRequest("the URL is not in canonical form (credentials, port, dot segment, fragment or host case)");
  }
  if (parsed.origin !== BASE || !parsed.pathname.startsWith(prefix)) {
    throw refuseRequest(`URL is not under ${BASE}${prefix}`);
  }
  // The purpose comes from the path itself, not from the caller.
  let api = null;
  let named = null;
  for (const k of KEYED_APIS) {
    const m = k.pair.exec(parsed.pathname);
    if (m) { api = k; named = { universeId: m[1], placeId: m[2] }; break; }
  }
  if (!named) throw refuseRequest("the URL path does not name a universe and place");
  try {
    assertStagePair(named.universeId, named.placeId, { purpose: api.purpose });
  } catch (err) {
    if (err instanceof StageGuardError) throw new StageGuardError(`${err.message} ${CLIENT_CHECK}`, err.kind);
    throw err;
  }
  if (!api.path.test(parsed.pathname) || !api.search.test(parsed.search)) {
    throw refuseRequest(`the URL is not ${api.endpoint}`);
  }
  const allowed = api.methods(parsed.pathname);
  if (!allowed.includes(method)) {
    throw refuseRequest(`method ${/^[A-Z]{1,10}$/.test(String(method)) ? method : "(invalid)"} is not allowed on ${api.endpoint} (allowed: ${allowed.join(", ")})`);
  }
}

export class OpenCloudError extends Error {
  constructor(status, body, url) {
    super(`Open Cloud ${status} on ${url}\n${body}`);
    this.status = status;
    this.body = body;
    this.url = url;
  }
}

/** Every form `key` takes in a response body or a JSON record: as is, and
 * JSON-escaped (`\"`, `\\`, and optionally `\/`), longest first. */
function keyForms(key) {
  const json = JSON.stringify(key).slice(1, -1);
  return [...new Set([key, json, json.replaceAll("/", "\\/")])].sort((a, b) => b.length - a.length);
}

/** `text` with every occurrence of `key` (in any of its keyForms) replaced by "[key redacted]". */
function redactWith(text, key) {
  let s = String(text);
  if (typeof key !== "string" || !key) return s;
  for (const form of keyForms(key)) s = s.split(form).join(REDACTED);
  return s;
}

/** A parsed JSON value with `redact` applied to every string in it, object keys included. */
function redactDeep(value, redact) {
  if (typeof value === "string") return redact(value);
  if (Array.isArray(value)) return value.map((v) => redactDeep(v, redact));
  // fromEntries defines own properties, so a "__proto__" key stays a plain key.
  if (value && typeof value === "object") return Object.fromEntries(Object.entries(value).map(([k, v]) => [redact(k), redactDeep(v, redact)]));
  return value;
}

/**
 * A response body, redacted before anything else sees it: `redact` on the text,
 * then (when it is JSON) on every decoded string, which catches a key the server
 * wrote with \uXXXX escapes. Returns { text, value }: `text` for an error message
 * (re-encoded from the redacted value when only the decoded pass found a key),
 * `value` for the caller (the parsed JSON, the text when it is not JSON, null when
 * empty).
 */
function redactBody(raw, redact) {
  const text = redact(raw);
  if (!text) return { text, value: null };
  let parsed;
  try { parsed = JSON.parse(text); } catch { return { text, value: text }; }
  const value = redactDeep(parsed, redact);
  const encoded = JSON.stringify(value);
  return { text: encoded === JSON.stringify(parsed) ? text : encoded, value };
}

/** `text` with every key loadKey has returned in this process replaced by "[key redacted]". */
export function redactKeys(text) {
  let s = String(text);
  for (const k of LOADED_KEYS) s = redactWith(s, k);
  return s;
}

/**
 * The key from ROBLOX_OPENCLOUD_KEY, else from `keyPath` / ROBLOX_OPENCLOUD_KEY_FILE,
 * trimmed. Refuses a key that still holds whitespace or control characters (a
 * line break inside the file, say): as a header value it would make fetch throw
 * an error that quotes it. No message ever shows the value.
 */
export function loadKey(keyPath) {
  const p = keyPath || process.env.ROBLOX_OPENCLOUD_KEY_FILE;
  let k;
  if (process.env.ROBLOX_OPENCLOUD_KEY) {
    k = process.env.ROBLOX_OPENCLOUD_KEY.trim();
    if (!k) throw new Error("ROBLOX_OPENCLOUD_KEY holds only whitespace; refusing to use it");
  } else {
    if (!p) throw new Error("No API key: set ROBLOX_OPENCLOUD_KEY or point keyFile at a file.");
    // Never echo the path: a key pasted where a path belongs would be printed (value not shown).
    const source = keyPath ? "--key / game.json keyFile" : "ROBLOX_OPENCLOUD_KEY_FILE";
    if (!fs.existsSync(p)) throw new Error(`API key file not found (path from ${source}; value not shown)`);
    k = fs.readFileSync(p, "utf8").trim();
    if (!k) throw new Error(`API key file is empty (path from ${source}; value not shown)`);
  }
  if (!KEY_SHAPE.test(k)) throw new Error("API key (file or ROBLOX_OPENCLOUD_KEY) contains whitespace or control characters (a line break?); refusing to use it (value not shown)");
  LOADED_KEYS.add(k);
  return k;
}

async function request(key, method, url, { body, contentType, accept, prefix } = {}) {
  assertSafeUrl(method, url, prefix);
  if (typeof key !== "string" || !KEY_SHAPE.test(key)) {
    throw new Error("Open Cloud request not sent: the API key is not one run of printable characters (value not shown)");
  }
  const redact = (text) => redactKeys(redactWith(text, key));
  const headers = { "x-api-key": key };
  if (contentType) headers["Content-Type"] = contentType;
  if (accept) headers["Accept"] = accept;
  let res;
  let answer;
  try {
    // Never follow a redirect: the x-api-key header would travel with it.
    res = await fetch(url, { method, headers, body, redirect: "error" });
    // Redacted as it is read, 2xx included: the raw text is never bound to a name,
    // so the poll, the logs, the results, the publish answer and every print or
    // record built from them only ever see the redacted body.
    answer = redactBody(await res.text(), redact);
  } catch (err) {
    // A fresh error without `cause`: the original may quote the header value.
    const cause = err?.cause?.message ? ` (${redact(err.cause.message)})` : "";
    throw new Error(`Open Cloud ${method} ${redact(url)} failed: ${redact(err?.message ?? err)}${cause}`);
  }
  if (!res.ok) throw new OpenCloudError(res.status, answer.text.slice(0, 2000), redact(url));
  return answer.value;
}

/** Upload a .rbxl and publish it as a new live version. Returns { versionNumber }. */
export async function publishPlace(key, universeId, placeId, rbxlPath, { publish = true } = {}) {
  assertDigitIds("publishPlace", { universeId, placeId });
  const versionType = publish ? "Published" : "Saved";
  const url = `${BASE}${PUBLISH_PREFIX}${universeId}/places/${placeId}/versions?versionType=${versionType}`;
  const data = fs.readFileSync(rbxlPath);
  return request(key, "POST", url, { body: data, contentType: "application/octet-stream", prefix: PUBLISH_PREFIX });
}

/** Queue a Luau script to run on a real server for this place. Returns the task object. */
export async function createLuauTask(key, universeId, placeId, script, { timeoutSeconds = 300, placeVersion } = {}) {
  assertDigitIds("createLuauTask", placeVersion === undefined || placeVersion === null
    ? { universeId, placeId } : { universeId, placeId, placeVersion });
  const base = `${BASE}${LUAU_PREFIX}${universeId}/places/${placeId}`;
  const url = placeVersion
    ? `${base}/versions/${placeVersion}/luau-execution-session-tasks`
    : `${base}/luau-execution-session-tasks`;
  return request(key, "POST", url, {
    body: JSON.stringify({ script, timeout: `${timeoutSeconds}s` }),
    contentType: "application/json",
    prefix: LUAU_PREFIX,
  });
}

const TERMINAL = new Set(["COMPLETE", "FAILED", "CANCELLED"]);

export async function pollLuauTask(key, task, { intervalMs = 3000, maxMs = 420000, onTick } = {}) {
  const url = `${BASE}/cloud/v2/${task.path}`;
  const started = Date.now();
  let current = task;
  while (!TERMINAL.has(current.state)) {
    if (Date.now() - started > maxMs) throw new Error(`Luau task timed out after ${maxMs}ms in state ${current.state}`);
    await new Promise((r) => setTimeout(r, intervalMs));
    current = await request(key, "GET", url, { prefix: LUAU_PREFIX });
    if (onTick) onTick(current);
  }
  return current;
}

export async function fetchLuauLogs(key, task) {
  const url = `${BASE}/cloud/v2/${task.path}/logs`;
  const res = await request(key, "GET", url, { prefix: LUAU_PREFIX });
  const pages = res?.luauExecutionSessionTaskLogs ?? [];
  return pages.flatMap((p) => p.messages ?? []);
}

/** Publish + run a script + collect results in one call. */
export async function runLuau(key, universeId, placeId, script, opts = {}) {
  const task = await createLuauTask(key, universeId, placeId, script, opts);
  const done = await pollLuauTask(key, task, opts);
  let logs = [];
  try {
    logs = await fetchLuauLogs(key, done);
  } catch (err) {
    // Logs are best-effort; a refusal is not. A task answer that points the logs
    // read at another pair or endpoint stops the run (exit 5), never gets skipped.
    if (err instanceof StageGuardError || String(err?.message).includes("refusing Open Cloud request")) throw err;
  }
  return { task: done, logs, results: done.output?.results ?? null, error: done.error ?? null };
}
