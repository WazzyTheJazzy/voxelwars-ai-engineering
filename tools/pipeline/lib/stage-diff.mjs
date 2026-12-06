// stage-diff: is the place Open Cloud holds the build the mirror recorded?
//
// Pure: no network, no key. The only files it reads are its own data, engine-defaults.json (an
// import), and STAGE_TARGETS from lib/stage-guard.mjs (an import; nothing there runs on import).
// foreman.mjs `stage-diff` reads the inputs and calls stageDiff(); tests/stage-diff.test.mjs
// drives it with in-test fixtures.
//
// Inputs: a place fingerprint of the stage target (pipeline/luau/fingerprint.luau, fetched and
// written by `foreman.mjs probe --fingerprint --version <n>`), the place version <n> it must be,
// the committed mirror manifest (gamemaster/src-mirror/.mirror-manifest.json, written by
// tools/mirror/write-mirror.mjs), and optionally a fingerprint of the Studio session the build
// came from (the same chunk run through the Studio MCP, execute_luau, Edit).
//
// Provenance. The fingerprint must be one probe --fingerprint wrote (its `probe` record: via
// "open-cloud", the guard's universe and place, the pinned version), for <n> (probe.version and
// meta.placeVersion both <n>), of a pair on STAGE_TARGETS (meta.gameId/placeId, which the probe
// record must name too). Anything else is a PROVENANCE finding (DIFFERENT): a Studio fingerprint
// passed as the cloud one, an unpinned probe (the newest version, which on a Team Create place can
// be a save), another version, another place. A --studio file that carries a probe record is one
// too. The record is a label, not a signature: it stops a wrong or stale file, not a forged one.
//
// Scripts. Every mirrored script must be in the cloud at the same path with the same class,
// byte count and djb2 hash and, on a Script or LocalScript, the same runContext and enabled: a
// Script disabled, re-enabled or moved to another RunContext after the mirror has the same bytes
// and behaves differently. A mirrored Script/LocalScript whose runContext or enabled the manifest
// does not record (a mirror written before dump-scripts.luau recorded a disabled script's
// false) cannot be compared: UNREADABLE (side mirror); re-mirror. A cloud script the mirror does
// not hold is an engine default only when engine-defaults.json has a row at its exact path and
// class, in the place's engine layout (below), once per path, with a known bytes/hash and, on a
// Script or LocalScript, the row's runContext and enabled; at such a path with another Source
// (an unreadable one included) or other attributes it is ENGINE CHANGED; a row with no pinned
// attributes, or a cloud copy that did not record them, is UNREADABLE; anything else is
// UNEXPECTED. Raw script counts never compare: a loaded place holds the engine's default scripts
// on top of the game's own (Hold Fast v38/v39: 71 in the cloud, 18 mirrored + 53 engine
// defaults), and a count proves nothing anyway.
//
// Engine layout. The engine puts its player module under StarterPlayerScripts (the test
// experience, v13) or at StarterPlayer.PlayerModule with its own Scripts (Hold Fast, v38, v39;
// Roblox moves it there with Workspace.PlayerScriptsUseInputActionSystem or AuthorityMode
// Server). The fingerprint records those settings under engineFlags when it can read them,
// and when they decide the layout only that one is allowed. They are not scriptable at plugin
// security (Studio) nor in an Open Cloud session (2026-09-26), so they are usually not recorded;
// the layout is then inferred from the engine-default roots present: one layout's -> that one,
// both -> neither is allowed (every script of both is UNEXPECTED). `common` rows
// (RbxCharacterSounds) are in both. The layout found must be the one engine-defaults.json
// `targets` records for the stage pair: another one, none, or a pair with no target row is
// ENGINE_CHANGED, since a setting flipped after the mirror swaps the player's control scripts
// and no side can read the setting.
//
// Studio (--studio). Studio's Edit datamodel holds no engine defaults, so the Studio
// fingerprint's scripts are compared with the mirror with no allowlist at all: a missing,
// changed or class-mismatched script and any extra one is a STUDIO finding. Every other field
// is compared leaf by leaf. meta.placeId/gameId/placeVersion/name are expected to differ
// (another place, or another version of the same one) and are listed apart; tags Studio's
// editor adds to its own UI are ignored; engineFlags compare where both sides read a value;
// Luau's JSONEncode writes an empty table as [], so [] equals {}.
//
// Verdict. DIFFERENT (exit 2) when the provenance fails, a mirrored script is missing, changed
// or of another class in the cloud or in Studio, a cloud or Studio script is UNEXPECTED, the
// cloud place holds ServerStorage.AgentHelpers, or a field differs. Else ENGINE_CHANGED (exit 4)
// when an engine default's Source or attributes are not a known row's, or the engine layout is
// not the target's: never accepted silently, it stays a failed stage until the Game Master
// records the new row or target in engine-defaults.json through a reviewed change. Else
// UNREADABLE (exit 3) when a mirrored script's Source, runContext or enabled could not be read
// on one side, or an engine default's attributes are not pinned or not recorded. Else IDENTICAL
// (exit 0). A known difference is an answer and wins over a changed engine copy, which wins
// over what could not be read.
//
// LIMITS. Paths are GetFullName() strings, so a name holding a dot can pose as a child: a
// Script named "PlayerModule.InputSetup" parented to StarterPlayer has the real InputSetup's
// path. Such a lookalike is caught because every engine-default path is allowed once and its
// Source and attributes must be a known row's: beside the real one it is UNEXPECTED, in its place
// it must carry the engine's exact Source, RunContext and Enabled. An engine default that is
// absent is not reported (the engine inserts it; a place cannot stage its absence). djb2 is a
// transfer check, not a security hash: a match proves the staged place holds the recorded
// Source, not that nobody forged a collision. The fingerprint walks the services
// tools/mirror/dump-scripts.luau walks, which hold every place a script can run from.

import ENGINE_DATA from "./engine-defaults.json" with { type: "json" };
import { STAGE_TARGETS } from "./stage-guard.mjs";

export const VERDICT_EXIT = Object.freeze({ IDENTICAL: 0, DIFFERENT: 2, UNREADABLE: 3, ENGINE_CHANGED: 4 });

const SCRIPT_CLASSES = Object.freeze(["ModuleScript", "Script", "LocalScript"]);
/** The classes that carry RunContext and Enabled (a LocalScript IsA Script). */
const RUNNERS = Object.freeze(["Script", "LocalScript"]);
const ATTRS = Object.freeze(["runContext", "enabled"]);
const isObject = (v) => v !== null && typeof v === "object" && !Array.isArray(v);
const recorded = (v) => v !== null && v !== undefined;
/** `path` is `root` or a descendant of it (by name). */
const under = (path, root) => path === root || path.startsWith(`${root}.`);
const show = (v) => JSON.stringify(v === undefined ? null : v);
/** A short rendering of a value from an input file for a PROVENANCE line (JSON, at most 64 characters). */
const brief = (v) => { const s = show(v) ?? "null"; return s.length > 64 ? `${s.slice(0, 64)}...` : s; };

/**
 * engine-defaults.json, checked and frozen: { format, sources, layouts: { <id>: { roots, why } },
 * targets: { "<universe>/<place>": { layout, seen } }, rows, at(path), targetAt(universe, place) }
 * where at(path) is the path's { layout, class, group, known: [{ bytes, hash, runContext,
 * enabled, seen }] } (runContext/enabled null: not pinned, or a ModuleScript) or null. Throws on a
 * file that breaks the rules its `about` states: every row at or under a root of its layout, one
 * layout and class per path, no repeated copy, runContext and enabled both or neither and only
 * on a Script or LocalScript, every `seen` a named source, no root inside another layout's, every
 * target a "<universe>/<place>" pair naming a player-module layout. Exported so the tests can
 * feed it mutants.
 */
export function engineDefaultsFrom(data) {
  const fail = (why) => { throw new Error(`engine-defaults.json: ${why}`); };
  if (!isObject(data) || data.format !== "t-interactive-engine-defaults/1") fail("not a t-interactive-engine-defaults/1 file");
  if (!isObject(data.sources) || Object.keys(data.sources).length === 0) fail("no sources");
  const named = (seen) => Array.isArray(seen) && seen.length > 0 && seen.every((s) => typeof s === "string" && Object.hasOwn(data.sources, s));
  if (!isObject(data.layouts) || !isObject(data.layouts.common)) fail("no layouts (common included)");
  const layouts = {};
  for (const [id, l] of Object.entries(data.layouts)) {
    if (!isObject(l) || !Array.isArray(l.roots) || l.roots.length === 0 || !l.roots.every((r) => typeof r === "string" && r.length > 0)) fail(`layout ${id} has no roots`);
    layouts[id] = Object.freeze({ roots: Object.freeze([...l.roots]), why: String(l.why ?? "") });
  }
  for (const [a, la] of Object.entries(layouts)) {
    for (const [b, lb] of Object.entries(layouts)) {
      if (a !== b && la.roots.some((ra) => lb.roots.some((rb) => under(ra, rb)))) fail(`a root of layout ${a} sits inside layout ${b}`);
    }
  }
  if (!isObject(data.targets) || Object.keys(data.targets).length === 0) fail("no targets");
  const targets = {};
  for (const [pair, t] of Object.entries(data.targets)) {
    if (!/^[1-9]\d*\/[1-9]\d*$/.test(pair)) fail(`target ${pair} is not <universe>/<place>`);
    if (!isObject(t) || t.layout === "common" || !Object.hasOwn(layouts, t.layout)) fail(`target ${pair} names no player-module layout`);
    if (!named(t.seen)) fail(`target ${pair} seen names no source`);
    targets[pair] = Object.freeze({ layout: t.layout, seen: Object.freeze([...t.seen]) });
  }
  if (!Array.isArray(data.scripts) || data.scripts.length === 0) fail("no scripts");
  const byPath = new Map();
  const rows = data.scripts.map((r, i) => {
    const at = `scripts[${i}]`;
    if (!isObject(r) || !Object.hasOwn(layouts, r.layout)) fail(`${at} names no known layout`);
    const root = typeof r.path === "string" ? layouts[r.layout].roots.find((x) => under(r.path, x)) : undefined;
    if (!root) fail(`${at} path is not at or under a root of layout ${r.layout}`);
    if (!SCRIPT_CLASSES.includes(r.class)) fail(`${at} class is not a script class`);
    if (!Number.isInteger(r.bytes) || r.bytes < 0 || !Number.isInteger(r.hash) || r.hash < 0 || r.hash > 4294967295) fail(`${at} has no bytes and djb2 hash`);
    const pins = ATTRS.filter((a) => Object.hasOwn(r, a));
    if (pins.length && !RUNNERS.includes(r.class)) fail(`${at} pins runContext or enabled on a ${r.class}`);
    if (pins.length === 1) fail(`${at} pins only one of runContext and enabled`);
    if (pins.length && (typeof r.runContext !== "string" || !/^[A-Za-z]+$/.test(r.runContext) || typeof r.enabled !== "boolean")) fail(`${at} runContext is not an enum item name or enabled is not a boolean`);
    if (!named(r.seen)) fail(`${at} seen names no source`);
    const entry = byPath.get(r.path) ?? { layout: r.layout, class: r.class, group: root, known: [] };
    if (entry.layout !== r.layout || entry.class !== r.class) fail(`${at} gives ${r.path} another layout or class`);
    if (entry.known.some((k) => k.bytes === r.bytes && k.hash === r.hash)) fail(`${at} repeats a known copy of ${r.path}`);
    const attrs = pins.length ? { runContext: r.runContext, enabled: r.enabled } : { runContext: null, enabled: null };
    entry.known.push(Object.freeze({ bytes: r.bytes, hash: r.hash, ...attrs, seen: Object.freeze([...r.seen]) }));
    byPath.set(r.path, entry);
    return Object.freeze({ layout: r.layout, path: r.path, class: r.class, bytes: r.bytes, hash: r.hash, ...attrs, seen: Object.freeze([...r.seen]) });
  });
  for (const e of byPath.values()) { Object.freeze(e.known); Object.freeze(e); }
  return Object.freeze({
    format: data.format,
    sources: Object.freeze({ ...data.sources }),
    layouts: Object.freeze(layouts),
    targets: Object.freeze(targets),
    rows: Object.freeze(rows),
    at: (path) => byPath.get(path) ?? null,
    targetAt: (universeId, placeId) => (Object.hasOwn(targets, `${universeId}/${placeId}`) ? targets[`${universeId}/${placeId}`] : null),
  });
}

/** The committed allowlist (engine-defaults.json). */
export const ENGINE_DEFAULTS = engineDefaultsFrom(ENGINE_DATA);

/** The engine-default entry at exactly `path`, or null. */
export function engineDefaultAt(path) {
  return typeof path === "string" ? ENGINE_DEFAULTS.at(path) : null;
}

/** Is (universeId, placeId) a pair on STAGE_TARGETS (lib/stage-guard.mjs)? Numbers, as a fingerprint's meta holds them. */
export function isStagePair(universeId, placeId) {
  return Number.isSafeInteger(universeId) && Number.isSafeInteger(placeId) && Object.hasOwn(STAGE_TARGETS, String(universeId))
    && STAGE_TARGETS[String(universeId)].placeId === placeId;
}

/**
 * Why `cloud` is not a probe --fingerprint of a stage pair at `version` (see the header), as
 * report lines; empty when it is. `studio` (optional) must not carry a probe record.
 */
export function provenanceProblems(cloud, studio, version) {
  const out = [];
  const meta = cloud.meta;
  const p = cloud.probe;
  if (!isObject(p) || p.via !== "open-cloud") {
    out.push("the fingerprint has no probe record: `foreman.mjs probe --fingerprint` did not write it (a Studio fingerprint, an older file or a hand-made one)");
  } else {
    if (p.version === null) out.push(`probed without --version (the newest version, which on a Team Create place can be a save); asked for ${version}`);
    else if (p.version !== version) out.push(`probed at version ${brief(p.version)}; asked for ${version}`);
    if (p.universeId !== meta.gameId || p.placeId !== meta.placeId) {
      out.push(`the probe record names place ${brief(p.placeId)} of universe ${brief(p.universeId)}, the fingerprint place ${brief(meta.placeId)} of universe ${brief(meta.gameId)}`);
    }
  }
  if (meta.placeVersion !== version) out.push(`the fingerprint's meta.placeVersion is ${brief(meta.placeVersion)}; asked for ${version}`);
  if (!isStagePair(meta.gameId, meta.placeId)) out.push(`the fingerprint is of place ${brief(meta.placeId)} of universe ${brief(meta.gameId)}, not a stage target pair (lib/stage-guard.mjs STAGE_TARGETS)`);
  if (studio && Object.hasOwn(studio, "probe")) out.push("the --studio file has a probe record: it is an Open Cloud fingerprint, not the Studio session's");
  return out;
}

/** The settings fingerprint.luau reads (engineFlags) that decide the player module's layout. */
export const ENGINE_FLAGS = Object.freeze(["playerScriptsUseInputActionSystem", "authorityMode", "createDefaultPlayerModule"]);

/**
 * The layout the recorded flags decide, or null when they decide nothing (not recorded, or
 * RolloutState "Default", whose meaning Roblox changes over time). "none": no default player
 * module (CreateDefaultPlayerModule false). Values are the enum item names the chunk records.
 */
export function layoutFromFlags(flags) {
  if (!isObject(flags)) return null;
  const ias = flags.playerScriptsUseInputActionSystem;
  if (flags.createDefaultPlayerModule === false) return "none";
  if (ias === true || ias === "Enabled" || flags.authorityMode === "Server") return "StarterPlayer";
  if (ias === false || ias === "Disabled") return "StarterPlayerScripts";
  return null;
}

/**
 * The engine layout of a place: { layout, source, present, flags }. `layout` is a layout id,
 * "none" (no player-module layout allowed) or "ambiguous" (both present, flags undecided:
 * neither allowed); `source` is "flags" or "inferred"; `present` the layouts whose roots the
 * scripts outside the mirror reach; `flags` the recorded ENGINE_FLAGS (null: none recorded).
 */
export function engineLayout(extras, flags, engine = ENGINE_DEFAULTS) {
  const present = Object.keys(engine.layouts).filter((id) => id !== "common"
    && extras.some((c) => engine.layouts[id].roots.some((r) => under(c.path, r))));
  const read = isObject(flags) ? Object.fromEntries(ENGINE_FLAGS.filter((f) => recorded(flags[f])).map((f) => [f, flags[f]])) : {};
  const shown = Object.keys(read).length ? read : null;
  const fromFlags = layoutFromFlags(read);
  if (fromFlags) return { layout: fromFlags, source: "flags", present, flags: shown };
  return { layout: present.length === 0 ? "none" : present.length === 1 ? present[0] : "ambiguous", source: "inferred", present, flags: shown };
}

/** meta fields that differ between two places (or two versions of one) by nature. */
export const EXPECTED_META = Object.freeze(["placeId", "gameId", "placeVersion", "name"]);

/** Tags Studio's own editor UI carries; they say nothing about the game. */
export function isEditorTag(tag) {
  return tag === "gui-object-defaults" || tag === "size-full" || tag === "TagEditorTagContainer" || String(tag).startsWith("data-testid=");
}

/**
 * A fingerprint from file text: the object, or the JSON string execute_luau / Open Cloud
 * returned, saved as is (double-encoded). Throws a short Error (never quoting the text) when
 * it is not a fingerprint. `label` names the input in the message.
 */
export function parseFingerprint(text, label = "fingerprint") {
  let value;
  try { value = JSON.parse(String(text).replace(/^﻿/, "")); } catch { throw new Error(`${label}: not JSON`); }
  if (typeof value === "string") {
    try { value = JSON.parse(value); } catch { throw new Error(`${label}: a JSON string that is not JSON inside`); }
  }
  if (!isObject(value)) throw new Error(`${label}: not a fingerprint object`);
  if (!isObject(value.meta)) throw new Error(`${label}: no meta object (was it made by pipeline/luau/fingerprint.luau?)`);
  // JSONEncode writes an empty scripts table as [] too, so an array is the only shape.
  if (!Array.isArray(value.scripts)) throw new Error(`${label}: no scripts array`);
  value.scripts.forEach((s, i) => {
    const ok = isObject(s) && typeof s.path === "string" && typeof s.class === "string" && typeof s.sourceReadable === "boolean"
      && (!s.sourceReadable || (Number.isInteger(s.bytes) && Number.isInteger(s.hash)))
      && (!recorded(s.runContext) || typeof s.runContext === "string") && (!recorded(s.enabled) || typeof s.enabled === "boolean");
    if (!ok) throw new Error(`${label}: scripts[${i}] is not { path, class, sourceReadable[, bytes, hash][, runContext, enabled] }`);
  });
  if (recorded(value.engineFlags) && !isObject(value.engineFlags) && !(Array.isArray(value.engineFlags) && value.engineFlags.length === 0)) {
    throw new Error(`${label}: engineFlags is not an object`);
  }
  return value;
}

/**
 * The scripts a mirror manifest records: { path, class, bytes, hash, runContext, enabled,
 * readable }. `files` holds every script whose Source was mirrored; `unreadable` names scripts
 * Studio could not read (path only). runContext / enabled null: not recorded (ModuleScripts;
 * on a Script or LocalScript compareScripts reports it UNREADABLE). Throws unless the manifest
 * is complete and not empty: a comparison against half a mirror would call a stage identical
 * to code nobody mirrored.
 */
export function manifestScripts(manifest) {
  if (!isObject(manifest) || manifest.format !== "t-interactive-mirror/1" || !isObject(manifest.files)) {
    throw new Error("the mirror manifest is not a t-interactive-mirror/1 manifest with files (tools/mirror/write-mirror.mjs writes it)");
  }
  if (manifest.complete !== true) {
    throw new Error(`the mirror manifest is incomplete (${manifest.count}/${manifest.total} scripts); rewrite the mirror before comparing`);
  }
  const list = Object.values(manifest.files).map((f) => ({
    path: f?.path, class: f?.className, bytes: f?.bytes, hash: f?.hash, runContext: f?.runContext ?? null, enabled: f?.enabled ?? null, readable: true,
  }));
  for (const p of Array.isArray(manifest.unreadable) ? manifest.unreadable : []) list.push({ path: p, class: null, bytes: null, hash: null, runContext: null, enabled: null, readable: false });
  list.forEach((m) => {
    if (typeof m.path !== "string" || (m.readable && (typeof m.class !== "string" || !Number.isInteger(m.bytes) || !Number.isInteger(m.hash)))) {
      throw new Error("the mirror manifest has an entry without path, className, bytes and hash");
    }
    if ((m.runContext !== null && typeof m.runContext !== "string") || (m.enabled !== null && typeof m.enabled !== "boolean")) {
      throw new Error("the mirror manifest has an entry whose runContext is not a string or whose enabled is not a boolean");
    }
  });
  if (list.length === 0) throw new Error("the mirror manifest records no scripts; there is nothing to compare");
  return list;
}

const byPath = (a, b) => (a.path < b.path ? -1 : a.path > b.path ? 1 : 0);
/** { bytes, hash } of a mirror or fingerprint entry, or { source: "unreadable" }. */
const sig = (s) => (s.sourceReadable === false || s.readable === false ? { source: "unreadable" } : { bytes: s.bytes, hash: s.hash });
/** runContext / enabled of a fingerprint entry, when recorded. */
const attrsOf = (s) => ({ ...(recorded(s.runContext) ? { runContext: s.runContext } : {}), ...(recorded(s.enabled) ? { enabled: s.enabled } : {}) });

/**
 * On a mirrored Script or LocalScript: the runContext / enabled that `c` contradicts (diffs), that
 * `c` does not record (unknown), and that the mirror does not record (mirrorUnknown).
 */
function attrCheck(m, c, side) {
  const diffs = [];
  const unknown = [];
  const mirrorUnknown = [];
  if (!RUNNERS.includes(m.class)) return { diffs, unknown, mirrorUnknown };
  for (const a of ATTRS) {
    if (!recorded(m[a])) mirrorUnknown.push(a);
    else if (!recorded(c[a])) unknown.push(a);
    else if (c[a] !== m[a]) diffs.push({ field: a, mirror: m[a], [side]: c[a] });
  }
  return { diffs, unknown, mirrorUnknown };
}

/**
 * Compare the mirror's scripts with a fingerprint's (`side` "cloud" or "studio", the key its
 * signatures are reported under). Returns { matched, missing, changed, classMismatch,
 * unreadable, extras }; `extras` are the fingerprint's scripts the mirror does not account for
 * (a duplicate sibling name leaves one of them over), for the caller to classify.
 */
export function compareScripts(mirror, scripts, side = "cloud") {
  const pending = new Map();
  for (const c of scripts) {
    if (!pending.has(c.path)) pending.set(c.path, []);
    pending.get(c.path).push(c);
  }
  const r = { matched: [], missing: [], changed: [], classMismatch: [], unreadable: [], extras: [] };
  for (const m of [...mirror].sort(byPath)) {
    const here = pending.get(m.path) ?? [];
    // Consume the best entry at this path; the rest stay for the extras.
    const take = (pred) => { const i = here.findIndex(pred); return i < 0 ? null : here.splice(i, 1)[0]; };
    if (here.length === 0) { r.missing.push({ path: m.path, class: m.class }); continue; }
    if (!m.readable) {
      const c = take(() => true);
      r.unreadable.push({ path: m.path, class: c.class, side: "mirror", what: "Source", [side]: sig(c) });
      continue;
    }
    const content = (c) => c.class === m.class && c.sourceReadable && c.bytes === m.bytes && c.hash === m.hash;
    const clean = (c) => { const a = attrCheck(m, c, side); return a.diffs.length === 0 && a.unknown.length === 0; };
    const hit = take((c) => content(c) && clean(c)) ?? take(content);
    if (hit) {
      const a = attrCheck(m, hit, side);
      if (a.diffs.length) r.changed.push({ path: m.path, class: m.class, mirror: sig(m), [side]: sig(hit), attrs: a.diffs });
      else if (a.mirrorUnknown.length) r.unreadable.push({ path: m.path, class: m.class, side: "mirror", what: a.mirrorUnknown.join(", "), [side]: { ...sig(hit), ...attrsOf(hit) } });
      else if (a.unknown.length) r.unreadable.push({ path: m.path, class: m.class, side, what: a.unknown.join(", "), mirror: sig(m) });
      else r.matched.push(m.path);
      continue;
    }
    if (take((c) => c.class === m.class && !c.sourceReadable)) { r.unreadable.push({ path: m.path, class: m.class, side, what: "Source", mirror: sig(m) }); continue; }
    const changed = take((c) => c.class === m.class);
    if (changed) { r.changed.push({ path: m.path, class: m.class, mirror: sig(m), [side]: sig(changed) }); continue; }
    const other = take(() => true);
    r.classMismatch.push({ path: m.path, mirror: { class: m.class, ...sig(m) }, [side]: { class: other.class, ...sig(other) } });
  }
  for (const rest of pending.values()) r.extras.push(...rest);
  r.extras.sort(byPath);
  return r;
}

/**
 * Sort the cloud scripts the mirror lacks into engine defaults, ENGINE CHANGED, engine
 * UNREADABLE and UNEXPECTED (see the header). `layout` is engineLayout()'s answer.
 */
export function classifyExtras(extras, layout, engine = ENGINE_DEFAULTS) {
  const allowed = new Set(["common", ...(Object.hasOwn(engine.layouts, layout.layout) ? [layout.layout] : [])]);
  const out = { engineDefault: [], engineChanged: [], engineUnreadable: [], unexpected: [] };
  const groups = new Map();
  for (const c of extras) {
    if (!groups.has(c.path)) groups.set(c.path, []);
    groups.get(c.path).push(c);
  }
  const shown = (c) => ({ path: c.path, class: c.class, ...sig(c), ...attrsOf(c) });
  for (const [p, list] of groups) {
    const entry = engine.at(p);
    if (!entry) { for (const c of list) out.unexpected.push({ ...shown(c), why: "not in the mirror and not an engine default" }); continue; }
    if (!allowed.has(entry.layout)) {
      const why = `an engine default of the ${entry.layout} layout; this place's is ${layout.layout} (${layout.source})`;
      for (const c of list) out.unexpected.push({ ...shown(c), why });
      continue;
    }
    const runner = RUNNERS.includes(entry.class);
    /** The known copy `c` carries (class and Source), or null. */
    const copyOf = (c) => (c.class === entry.class && c.sourceReadable ? entry.known.find((k) => k.bytes === c.bytes && k.hash === c.hash) ?? null : null);
    const attrsMatch = (k, c) => !runner || (k.runContext !== null && c.runContext === k.runContext && c.enabled === k.enabled);
    // One engine copy per path: a known copy with its attributes first, then a known Source, then any of the engine's class.
    let slot = list.findIndex((c) => { const k = copyOf(c); return k !== null && attrsMatch(k, c); });
    if (slot < 0) slot = list.findIndex((c) => copyOf(c) !== null);
    if (slot < 0) slot = list.findIndex((c) => c.class === entry.class);
    const knownList = () => entry.known.map((k) => ({ bytes: k.bytes, hash: k.hash, runContext: k.runContext, enabled: k.enabled, seen: [...k.seen] }));
    list.forEach((c, i) => {
      if (i !== slot) {
        out.unexpected.push({ ...shown(c), why: c.class === entry.class ? "a second script at an engine-default path" : `an engine-default path, but a ${c.class} (the engine's is a ${entry.class})` });
        return;
      }
      const placed = { ...shown(c), layout: entry.layout, group: entry.group };
      const k = copyOf(c);
      if (k === null) out.engineChanged.push({ ...placed, known: knownList() });
      else if (!runner) out.engineDefault.push(placed);
      else if (k.runContext === null) out.engineUnreadable.push({ ...placed, why: "runContext/enabled not pinned in engine-defaults.json for this copy (no fingerprint has recorded them)" });
      else if (!recorded(c.runContext) || !recorded(c.enabled)) out.engineUnreadable.push({ ...placed, why: "runContext/enabled not recorded in the cloud" });
      else if (!attrsMatch(k, c)) {
        out.engineChanged.push({ ...placed, known: knownList(), attrs: ATTRS.filter((a) => c[a] !== k[a]).map((a) => ({ field: a, engine: k[a], cloud: c[a] })) });
      } else out.engineDefault.push(placed);
    });
  }
  for (const k of Object.keys(out)) out[k].sort(byPath);
  return out;
}

/** An empty array and an empty object are the same thing to Luau's JSONEncode; keys sorted. */
function norm(v) {
  if (Array.isArray(v)) return v.length === 0 ? {} : v.map(norm);
  if (isObject(v)) {
    const o = {};
    for (const k of Object.keys(v).sort()) o[k] = norm(v[k]);
    return o;
  }
  return v;
}
const same = (a, b) => JSON.stringify(norm(a)) === JSON.stringify(norm(b));

/**
 * Compare every non-script field of a Studio fingerprint with a cloud one. Returns
 * { differences, expected, ignoredTags }: `expected` holds the meta fields that differ by
 * nature, `ignoredTags` the Studio-editor tags left out. The scripts are compareScripts', the
 * probe record provenanceProblems'.
 */
export function compareFields(studio, cloud) {
  const differences = [];
  const expected = [];
  const ignoredTags = new Set();
  const note = (list, field, s, c) => list.push({ field, studio: s === undefined ? null : s, cloud: c === undefined ? null : c });
  const walk = (prefix, s, c) => {
    const ns = norm(s);
    const nc = norm(c);
    if (isObject(ns) && isObject(nc)) {
      for (const k of [...new Set([...Object.keys(ns), ...Object.keys(nc)])].sort()) walk(`${prefix}.${k}`, ns[k], nc[k]);
      return;
    }
    if (!same(s, c)) note(differences, prefix, s, c);
  };
  const keys = [...new Set([...Object.keys(studio), ...Object.keys(cloud)])].filter((k) => k !== "scripts" && k !== "probe").sort();
  for (const k of keys) {
    if (k === "meta") {
      const s = norm(studio.meta) ?? {};
      const c = norm(cloud.meta) ?? {};
      for (const f of [...new Set([...Object.keys(s), ...Object.keys(c)])].sort()) {
        if (!same(s[f], c[f])) note(EXPECTED_META.includes(f) ? expected : differences, `meta.${f}`, s[f], c[f]);
      }
    } else if (k === "engineFlags") {
      // A flag one context cannot read is not a difference; one both read must agree.
      const s = isObject(studio.engineFlags) ? studio.engineFlags : {};
      const c = isObject(cloud.engineFlags) ? cloud.engineFlags : {};
      for (const f of ENGINE_FLAGS) if (recorded(s[f]) && recorded(c[f]) && !same(s[f], c[f])) note(differences, `engineFlags.${f}`, s[f], c[f]);
    } else if (k === "tags") {
      const game = (t) => {
        const out = {};
        const all = norm(t);
        if (!isObject(all)) return all;
        for (const [tag, n] of Object.entries(all)) { if (isEditorTag(tag)) ignoredTags.add(tag); else out[tag] = n; }
        return out;
      };
      walk("tags", game(studio.tags), game(cloud.tags));
    } else {
      walk(k, studio[k], cloud[k]);
    }
  }
  return { differences, expected, ignoredTags: [...ignoredTags].sort() };
}

/**
 * The whole comparison. `cloud` and `studio` are parsed fingerprints (parseFingerprint),
 * `manifest` the parsed mirror manifest, `version` the place version the cloud fingerprint must
 * be (a positive integer; required); `studio` is optional, `engine` the allowlist (tests pass
 * mutants). Returns the report object foreman.mjs writes, with `verdict` and `exitCode`.
 */
export function stageDiff({ cloud, manifest, studio = null, version, engine = ENGINE_DEFAULTS }) {
  if (!Number.isSafeInteger(version) || version < 1) throw new Error("stage-diff: the place version to compare is required (a positive integer: probe --fingerprint --version <n>)");
  const mirror = manifestScripts(manifest);
  const provenance = provenanceProblems(cloud, studio, version);
  const scripts = compareScripts(mirror, cloud.scripts, "cloud");
  const layout = engineLayout(scripts.extras, cloud.engineFlags, engine);
  const extras = classifyExtras(scripts.extras, layout, engine);
  const meta = cloud.meta;
  const target = engine.targetAt(meta.gameId, meta.placeId);
  let layoutChanged = null;
  if (isStagePair(meta.gameId, meta.placeId)) {
    if (!target) layoutChanged = `no engine layout is recorded for place ${meta.placeId} of universe ${meta.gameId} (engine-defaults.json targets)`;
    else if (layout.layout !== target.layout) layoutChanged = `this place's engine layout is ${layout.layout} (${layout.source}); engine-defaults.json expects ${target.layout} for this stage target (${target.seen.join(", ")})`;
  }
  const agentHelpers = cloud.world?.agentHelpers === true || cloud.scripts.some((s) => under(s.path, "ServerStorage.AgentHelpers"));
  const fields = studio ? compareFields(studio, cloud) : null;
  const st = studio ? compareScripts(mirror, studio.scripts, "studio") : null;
  const studioUnexpected = st ? st.extras.map((c) => ({ path: c.path, class: c.class, ...sig(c), ...attrsOf(c), why: "in Studio, not in the mirror" })) : [];
  const studioDiffers = st ? st.missing.length + st.changed.length + st.classMismatch.length + studioUnexpected.length : 0;
  const differs = provenance.length + scripts.missing.length + scripts.changed.length + scripts.classMismatch.length + extras.unexpected.length
    + (agentHelpers ? 1 : 0) + (fields ? fields.differences.length : 0) + studioDiffers;
  const unreadable = scripts.unreadable.length + extras.engineUnreadable.length + (st ? st.unreadable.length : 0);
  const verdict = differs > 0 ? "DIFFERENT" : extras.engineChanged.length > 0 || layoutChanged ? "ENGINE_CHANGED" : unreadable > 0 ? "UNREADABLE" : "IDENTICAL";
  const groups = {};
  for (const e of extras.engineDefault) groups[e.group] = (groups[e.group] ?? 0) + 1;
  return {
    verdict,
    exitCode: VERDICT_EXIT[verdict],
    version,
    provenance,
    cloud: {
      meta: cloud.meta,
      probe: isObject(cloud.probe) ? cloud.probe : null,
      scripts: cloud.scripts.length,
      sourceReadable: cloud.scripts.filter((s) => s.sourceReadable).length,
      spawns: Array.isArray(cloud.world?.spawns) ? cloud.world.spawns.length : null,
      workspaceParts: cloud.world?.workspaceParts ?? null,
    },
    mirror: { place: manifest.place ?? null, at: manifest.at ?? null, scripts: mirror.length },
    studio: studio ? { meta: studio.meta, scripts: studio.scripts.length } : null,
    counts: {
      provenance: provenance.length,
      matched: scripts.matched.length,
      missing: scripts.missing.length,
      changed: scripts.changed.length,
      classMismatch: scripts.classMismatch.length,
      unreadable: scripts.unreadable.length,
      engineDefault: extras.engineDefault.length,
      engineChanged: extras.engineChanged.length,
      engineUnreadable: extras.engineUnreadable.length,
      layoutChanged: layoutChanged !== null,
      unexpected: extras.unexpected.length,
      fieldDifferences: fields ? fields.differences.length : null,
      studio: st ? {
        matched: st.matched.length, missing: st.missing.length, changed: st.changed.length,
        classMismatch: st.classMismatch.length, unreadable: st.unreadable.length, unexpected: studioUnexpected.length,
      } : null,
    },
    agentHelpers,
    engineLayout: { ...layout, expected: target ? target.layout : null, expectedSeen: target ? [...target.seen] : null, changed: layoutChanged },
    missing: scripts.missing,
    changed: scripts.changed,
    classMismatch: scripts.classMismatch,
    unreadable: scripts.unreadable,
    unexpected: extras.unexpected,
    engineChanged: extras.engineChanged,
    engineUnreadable: extras.engineUnreadable,
    engineDefaults: { data: "T-Interactive/pipeline/lib/engine-defaults.json", groups, scripts: extras.engineDefault },
    studioScripts: st ? { missing: st.missing, changed: st.changed, classMismatch: st.classMismatch, unreadable: st.unreadable, unexpected: studioUnexpected } : null,
    fields: fields ? { compared: true, ...fields } : { compared: false },
    matched: scripts.matched,
  };
}

const sigText = (s) => (s?.source === "unreadable" ? "Source unreadable" : `${s?.bytes}B/${s?.hash}`);
const attrText = (k) => (k.runContext === null ? "" : ` ${k.runContext}/${k.enabled ? "enabled" : "disabled"}`);
const layoutText = (l) => {
  const flags = l.flags ? `flags ${Object.entries(l.flags).map(([k, v]) => `${k} ${show(v)}`).join(", ")}` : "flags not recorded";
  const expected = l.expected ? `; expected ${l.expected} (${l.expectedSeen.join(", ")})` : "; no expected layout";
  if (l.source === "flags") return `${l.layout} (decided by ${flags})${expected}`;
  if (l.layout === "ambiguous") return `ambiguous (${l.present.join(" and ")} both present, ${flags}: neither allowed)${expected}`;
  if (l.layout === "none") return `none (no player-module layout present; ${flags})${expected}`;
  return `${l.layout} (inferred: the only layout present; ${flags})${expected}`;
};

/** The findings of one compareScripts side as report lines, `prefix` "" (cloud) or "STUDIO ". */
function scriptLines(part, side, prefix) {
  const lines = [];
  for (const m of part.missing) lines.push(`  ${prefix}MISSING     ${m.path} (${m.class})`);
  for (const m of part.changed) {
    lines.push(m.attrs
      ? `  ${prefix}CHANGED     ${m.path} (${m.class}): ${m.attrs.map((a) => `${a.field} mirror ${show(a.mirror)}, ${side} ${show(a[side])}`).join("; ")}`
      : `  ${prefix}CHANGED     ${m.path} (${m.class}): mirror ${sigText(m.mirror)}, ${side} ${sigText(m[side])}`);
  }
  for (const m of part.classMismatch) lines.push(`  ${prefix}CLASS       ${m.path}: mirror ${m.mirror.class}, ${side} ${m[side].class}`);
  for (const m of part.unreadable) {
    lines.push(m.what === "Source"
      ? `  ${prefix}UNREADABLE  ${m.path} (${m.class ?? "?"}): Source not readable in the ${m.side}`
      : `  ${prefix}UNREADABLE  ${m.path} (${m.class ?? "?"}): ${m.what} not recorded in the ${m.side}`);
  }
  for (const m of part.unexpected) lines.push(`  ${prefix}UNEXPECTED  ${m.path} (${m.class}${m.source === "unreadable" ? ", Source unreadable" : `, ${m.bytes}B`}): ${m.why}`);
  return lines;
}

/** The lines foreman.mjs prints: one summary line, then one line per finding. */
export function summaryLines(report, reportPath) {
  const c = report.counts;
  const s = c.studio;
  const place = report.mirror.place;
  const probe = report.cloud.probe;
  const lines = [
    `STAGE DIFF ${report.verdict} — cloud place version ${report.cloud.meta?.placeVersion ?? "?"} (${report.cloud.scripts} script(s)) vs mirror of "${place?.name ?? "?"}" (${report.mirror.scripts} script(s)): `
      + `${c.matched} matched, ${c.missing} missing, ${c.changed} changed, ${c.classMismatch} class mismatch, ${c.unreadable} unreadable; `
      + `cloud extras: ${c.engineDefault} engine default(s), ${c.engineChanged} engine changed, ${c.engineUnreadable} engine unreadable, ${c.unexpected} unexpected; `
      + `engine layout ${c.layoutChanged ? "changed" : "as expected"}; `
      + `studio scripts: ${s ? `${s.matched} matched, ${s.missing + s.changed + s.classMismatch + s.unexpected} differing, ${s.unreadable} unreadable` : "not compared (no --studio)"}; `
      + `fields: ${c.fieldDifferences === null ? "not compared (no --studio)" : `${c.fieldDifferences} difference(s)`}; agentHelpers ${report.agentHelpers}; `
      + `provenance: ${c.provenance === 0 ? `probe --fingerprint --version ${probe?.version} of ${probe?.universeId}/${probe?.placeId}` : `${c.provenance} problem(s), --version ${report.version}`}`
      + (reportPath ? ` -> ${reportPath}` : ""),
  ];
  for (const p of report.provenance) lines.push(`  PROVENANCE  ${p}`);
  lines.push(...scriptLines(report, "cloud", ""));
  for (const m of report.engineChanged) {
    lines.push(m.attrs
      ? `  ENGINE CHANGED  ${m.path} (${m.class}): ${m.attrs.map((a) => `${a.field} engine ${show(a.engine)}, cloud ${show(a.cloud)}`).join("; ")}`
      : `  ENGINE CHANGED  ${m.path} (${m.class}): cloud ${sigText(m)}, known ${m.known.map((k) => `${k.bytes}B/${k.hash}${attrText(k)} (${k.seen.join(", ")})`).join(" or ")}`);
  }
  if (report.engineLayout.changed) lines.push(`  ENGINE LAYOUT  ${report.engineLayout.changed}`);
  for (const m of report.engineUnreadable) lines.push(`  UNREADABLE  ${m.path} (${m.class}): ${m.why}`);
  if (report.agentHelpers) lines.push("  AGENT HELPERS  ServerStorage.AgentHelpers is in the cloud place");
  if (report.studioScripts) lines.push(...scriptLines(report.studioScripts, "studio", "STUDIO "));
  if (report.fields.compared) for (const d of report.fields.differences) lines.push(`  FIELD       ${d.field}: studio ${show(d.studio)}, cloud ${show(d.cloud)}`);
  lines.push(`  engine layout: ${layoutText(report.engineLayout)}`);
  const groups = Object.entries(report.engineDefaults.groups).map(([group, n]) => `${group} ${n}`);
  if (groups.length) lines.push(`  engine defaults (allowed, known Source and attributes): ${groups.join(", ")}`);
  if (report.fields.expected?.length) lines.push(`  expected to differ: ${report.fields.expected.map((d) => `${d.field} ${show(d.studio)} -> ${show(d.cloud)}`).join("; ")}`);
  return lines;
}
