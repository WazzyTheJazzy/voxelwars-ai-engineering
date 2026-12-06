// Stage guard: the CI key (T-Interactive/.secrets/openapi-key) only ever touches
// a universe/place pair Aiden granted, and only while that universe is Private.
//
// Every Foreman command that loads the key calls assertStageTarget() first:
//   1. universe and place must both be positive safe integers written as plain
//      digits (checked offline, before any network);
//   2. the pair must be on STAGE_TARGETS: the universe is a stage target AND the
//      place is that universe's stage place (offline);
//   3. a "publish" purpose (stage, ship) is refused on a build place, a place a
//      Studio session builds in, where a Rojo build would replace the team's
//      world (offline). Luau execution (probe, verify) does not persist, so it
//      stays allowed there;
//   4. the public, key-less develop.roblox.com lookup must say the universe is
//      "Private".
// Anything else (Public, not found, HTTP error, network error, bad JSON, an answer
// for a different universe) refuses. Fail closed: going public is Aiden's
// live_publish gate, never a stage, so a refusal is the safe outcome.
//
// On success it returns canonical Numbers { universeId, placeId }. Callers use
// ONLY those for Open Cloud URLs, never the raw flag or game.json values, so a
// value like "210134422/../../../999/places/888" can never reach a URL.
// lib/opencloud.mjs runs steps 1-3 (assertStagePair) again on every request URL,
// so even a call site that skipped the guard cannot send the key anywhere else.
//
// A refusal is a StageGuardError with exitCode REFUSAL_EXIT_CODE (5) and a `kind`:
//   "universe"      not a valid universe id / not a stage target / place is not
//                   the stage place of that universe / place "is a build place;
//                   Foreman never publishes to it"      -> Aiden's `universe` gate
//   "live_publish"  the universe is Public or Friends   -> Aiden's `live_publish` gate
//   "transient"     the privacy lookup could not prove Private ("is unknown
//                   (privacy lookup ...)")              -> retry later
//   "request"       lib/opencloud.mjs refused a request it would not build itself:
//                   an id that is not plain digits, a URL off apis.roblox.com or off
//                   the endpoints Foreman uses, a traversal or percent-encoding, a
//                   method the endpoint does not take. Message:
//                   "refusing Open Cloud request: <why>; <policy> [Open Cloud client
//                   check on the request URL]" (requestRefusal)  -> a Foreman defect or
//                   an unexpected Open Cloud answer; no Aiden gate, do not retry
// Foreman prints it on stderr after the marker REFUSAL_MARKER.
//
// This module never reads, receives or sends the key.

/**
 * The only universe -> place pairs the CI key may be used against. Adding one, or
 * clearing a buildPlace flag, is Aiden's call and lands as a reviewed change here.
 *   94771938 -> 210134422           the test experience; default stage for any game
 *                                   without its own place
 *   10767863521 -> 111785691949117  Hold Fast's own place, only while it is Private
 *                                   (Aiden, 2026-09-25, "B"). buildPlace: it is also
 *                                   the HOLD FAST Team Create place the team builds
 *                                   in, so Foreman never publishes to it (a
 *                                   scripts-only Rojo build would wipe the world);
 *                                   probe/verify Luau tasks are allowed
 * Being listed is not enough: the universe must also be Private at call time.
 */
export const STAGE_TARGETS = Object.freeze({
  "94771938": Object.freeze({ placeId: 210134422, label: "test experience", buildPlace: false }),
  "10767863521": Object.freeze({ placeId: 111785691949117, label: "Hold Fast, while Private", buildPlace: true }),
});

/** What the key is about to do: "publish" writes a place version; "luau" runs a
 * non-persisting Luau execution task. The default everywhere is the strict one. */
export const PURPOSES = Object.freeze(["publish", "luau"]);

/** Foreman's exit code for a stage-guard refusal (4 already means other things). */
export const REFUSAL_EXIT_CODE = 5;

/** The stderr marker Foreman prints before a refusal message. */
export const REFUSAL_MARKER = "FOREMAN STAGE GUARD:";

/** How every kind "request" refusal message starts. */
export const REQUEST_REFUSAL = "refusing Open Cloud request:";

const LOOKUP = "https://develop.roblox.com/v1/universes/multiget";
const POLICY = "the CI key never touches a live or unverified experience";

export class StageGuardError extends Error {
  constructor(message, kind) {
    super(message);
    this.name = "StageGuardError";
    this.kind = kind;
    this.exitCode = REFUSAL_EXIT_CODE;
  }
}

function refuse(kind, subject, what, detail) {
  return new StageGuardError(`refusing: ${subject} ${what}${detail ? ` (${detail})` : ""}; ${POLICY}`, kind);
}

/**
 * A kind "request" refusal for lib/opencloud.mjs's choke point:
 * "refusing Open Cloud request: <why>; <policy>[ <where>]". `why` must never
 * carry the key (the choke point passes ids and fixed text only).
 */
export function requestRefusal(why, where = "") {
  return new StageGuardError(`${REQUEST_REFUSAL} ${why}; ${POLICY}${where ? ` ${where}` : ""}`, "request");
}

/** Canonical decimal string for a positive safe integer id written as plain digits, or null. */
function canonicalId(value) {
  if (typeof value !== "number" && typeof value !== "string") return null;
  const s = String(value);
  if (!/^[1-9]\d*$/.test(s) || !Number.isSafeInteger(Number(s))) return null;
  return s;
}

/** A short, printable rendering of a rejected value (never the key: ids only).
 * Strings are quoted; numbers, null and undefined print as themselves; anything
 * else leads with its type, so an array or an object with a toString() can never
 * pass for a plain id in the message ("array [94771938]", "object {}"). */
function shown(value) {
  try {
    if (typeof value === "string") return JSON.stringify(value.slice(0, 64));
    if (typeof value === "number" || value === null || value === undefined) return String(value);
    if (typeof value === "object") {
      let json;
      try { json = JSON.stringify(value); } catch { json = undefined; }
      const kind = Array.isArray(value) ? "array" : "object";
      if (typeof json !== "string") return `${kind} (unserializable)`;
      return `${kind} ${json.length > 48 ? `${json.slice(0, 48)}...` : json}`;
    }
    if (typeof value === "bigint" || typeof value === "boolean") return `${typeof value} ${String(value)}`;
    return typeof value; // function, symbol
  } catch {
    return "(unprintable)";
  }
}

function targetList() {
  return Object.entries(STAGE_TARGETS).map(([u, t]) => `${u} -> place ${t.placeId} ${t.label}`).join("; ");
}

/**
 * The offline half of the guard (steps 1-3). Throws StageGuardError unless
 * (universeId, placeId) is a pair on STAGE_TARGETS that allows `purpose`
 * ("publish" by default, the strict one). Returns { universeId, placeId, target }
 * with canonical Numbers. No network. lib/opencloud.mjs calls this on every
 * request URL.
 */
export function assertStagePair(universeId, placeId, { purpose = "publish" } = {}) {
  if (!PURPOSES.includes(purpose)) {
    throw new TypeError(`stage guard: unknown purpose ${shown(purpose)}; expected one of ${PURPOSES.join(", ")}`);
  }
  const u = canonicalId(universeId);
  if (!u) throw refuse("universe", `universe ${shown(universeId)}`, "is not a valid universe id");
  if (!Object.hasOwn(STAGE_TARGETS, u)) {
    throw refuse("universe", `universe ${u}`, "is not a stage target", `stage targets: ${targetList()}`);
  }
  const target = STAGE_TARGETS[u];
  const p = canonicalId(placeId);
  if (!p) {
    throw refuse("universe", `place ${shown(placeId)}`, `is not the stage place of universe ${u}`,
      `not a valid place id; the stage place of ${u} is ${target.placeId}`);
  }
  if (p !== String(target.placeId)) {
    throw refuse("universe", `place ${p}`, `is not the stage place of universe ${u}`,
      `the stage place of ${u} is ${target.placeId}`);
  }
  // Anything but an explicit `buildPlace: false` counts as a build place.
  if (purpose === "publish" && target.buildPlace !== false) {
    throw refuse("universe", `place ${p}`, "is a build place; Foreman never publishes to it",
      `${target.label}: a Studio session builds in it and a Rojo build would replace that world; `
      + "probe and verify stay allowed; publishing there needs Aiden's approval as a reviewed STAGE_TARGETS change");
  }
  return { universeId: Number(u), placeId: Number(p), target };
}

/**
 * Throws StageGuardError unless (universeId, placeId) is a pair on STAGE_TARGETS
 * that allows `purpose` ("publish" by default; "luau" for probe/verify) and the
 * public universe lookup says the universe is Private. Resolves to
 * { universeId, placeId, label, name, privacyType, purpose } with universeId and
 * placeId as canonical Numbers. `fetchImpl` is injectable for tests.
 */
export async function assertStageTarget(universeId, placeId, { fetchImpl = globalThis.fetch, timeoutMs = 15000, purpose = "publish" } = {}) {
  const pair = assertStagePair(universeId, placeId, { purpose });
  const u = String(pair.universeId);

  // Public endpoint: no key, no cookies, no redirects followed.
  const unknown = (detail) => refuse("transient", `universe ${u}`, "is unknown", `privacy lookup ${detail}`);
  let text;
  try {
    if (typeof fetchImpl !== "function") throw new Error("no fetch available");
    const init = { method: "GET", headers: { Accept: "application/json" }, redirect: "error" };
    if (typeof AbortSignal?.timeout === "function") init.signal = AbortSignal.timeout(timeoutMs);
    const res = await fetchImpl(`${LOOKUP}?ids=${u}`, init);
    if (!res?.ok) throw unknown(`answered HTTP ${res?.status ?? "?"}`);
    text = await res.text();
  } catch (err) {
    if (err instanceof StageGuardError) throw err;
    throw unknown(`failed: ${err?.message ?? err}`);
  }

  let body;
  try { body = JSON.parse(text); } catch { throw unknown("returned invalid JSON"); }
  const entry = Array.isArray(body?.data) ? body.data[0] : undefined;
  if (!entry || typeof entry !== "object") throw unknown("returned no universe");
  if (canonicalId(entry.id) !== u) {
    throw unknown(`answered for universe ${String(entry.id).slice(0, 32)}`);
  }
  const privacy = typeof entry.privacyType === "string" && /^[A-Za-z]{1,32}$/.test(entry.privacyType)
    ? entry.privacyType : null;
  if (privacy === "Public" || privacy === "Friends") {
    throw refuse("live_publish", `universe ${u}`, `is ${privacy}`, "a non-Private universe is Aiden's live_publish gate, not a stage");
  }
  if (privacy !== "Private") {
    throw unknown(privacy ? `returned privacyType ${privacy}` : "returned no usable privacyType");
  }

  return {
    universeId: pair.universeId,
    placeId: pair.placeId,
    label: pair.target.label,
    name: typeof entry.name === "string" ? entry.name : null,
    privacyType: privacy,
    purpose,
  };
}
