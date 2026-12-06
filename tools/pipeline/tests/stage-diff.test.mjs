// Tests for stage-diff (lib/stage-diff.mjs, lib/engine-defaults.json and `foreman.mjs
// stage-diff`): is the place Open Cloud holds the build the mirror recorded? Pure: every
// fixture is built in this file, nothing touches the network or the key. The CLI cases run
// foreman.mjs with a preload that turns fetch into a recorder that throws and logs every read
// of a file named like the key, and FAIL if either happened.
//
// Covered: the committed allowlist (exact paths from the 2026-09-25 v13 and 2026-09-26 Hold
// Fast v38/v39 fingerprints, the pinned Scripts with their runContext/enabled from v38, the
// per-target layouts, no legacy chat, a file that breaks its rules refused); provenance (a
// Studio fingerprint, an unpinned probe, another version or pair is DIFFERENT); an identical
// place; engine defaults allowed once per path, in the place's layout only (flags, inference,
// ambiguity), with a known Source and attributes, else ENGINE_CHANGED (exit 4) or UNREADABLE;
// the layout the target expects; lookalikes, forks and new modules UNEXPECTED; a hash, byte,
// class, presence, runContext or enabled difference; a mirror that did not record them;
// AgentHelpers; unreadable Source or attributes, and the verdict order DIFFERENT >
// ENGINE_CHANGED > UNREADABLE; duplicate sibling names; --studio: the Studio scripts against
// the mirror with no allowlist, every other field with expected meta differences, ignored
// Studio-editor tags, engineFlags and Luau's [] == {}; input parsing; the CLI's exit codes,
// report file, inputs, flags (--version required, unknown or repeated flags refused) and the
// output/input path guards (case, hard link, link, .secrets, pipeline, not .json, alternate
// data stream, dangling link, a hard-linked output, UNC / SMB loopback aliases when
// \\localhost\C$\ is reachable), with scratch-copy mutation controls proving each guard is
// load-bearing.
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import {
  stageDiff, compareScripts, compareFields, parseFingerprint, manifestScripts, engineDefaultAt, engineDefaultsFrom, engineLayout,
  layoutFromFlags, summaryLines, isStagePair, provenanceProblems, ENGINE_DEFAULTS, ENGINE_FLAGS, EXPECTED_META, VERDICT_EXIT, isEditorTag,
} from "../lib/stage-diff.mjs";
import { STAGE_TARGETS } from "../lib/stage-guard.mjs";
import ENGINE_DATA from "../lib/engine-defaults.json" with { type: "json" };

globalThis.fetch = async () => { throw new Error("network is disabled in stage-diff tests"); };

const HERE = path.dirname(fileURLToPath(import.meta.url));
const PIPELINE = path.resolve(HERE, "..");
const FOREMAN = path.join(PIPELINE, "foreman.mjs");
const REPO_MANIFEST = path.resolve(PIPELINE, "..", "..", "gamemaster", "src-mirror", ".mirror-manifest.json");
const HF_U = 10767863521, HF_P = 111785691949117;
const TEST_U = 94771938, TEST_P = 210134422;

let failures = 0;
function check(label, cond, extra = "") {
  if (cond) console.log(`  PASS  ${label}`);
  else { console.log(`  FAIL  ${label} ${extra}`); failures++; }
}
const clone = (v) => JSON.parse(JSON.stringify(v));
const throwsWith = (fn, frag) => { try { fn(); return false; } catch (e) { return String(e?.message).includes(frag); } };

// --- fixtures -------------------------------------------------------------------------
/** [path, class, bytes, djb2] of a small build (Hold Fast's real rows). */
const GAME = [
  ["ReplicatedStorage.Shared.Config.Balance", "ModuleScript", 7760, 3772895233],
  ["ServerScriptService.Main", "Script", 6612, 3163133240],
  ["StarterGui.ShipHud.HudController", "LocalScript", 25798, 1900740619],
  ["StarterPlayer.StarterPlayerScripts.DeckFollow", "LocalScript", 11802, 1453872251],
];
/** What dump-scripts.luau records for a class: Scripts and LocalScripts "Legacy"/true, modules nothing. */
const attrsFor = (cls) => (cls === "ModuleScript" ? { runContext: null, enabled: null } : { runContext: "Legacy", enabled: true });
function manifestOf(rows = GAME, extra = {}) {
  const files = {};
  for (const [p, c, b, h] of rows) files[`${p.replaceAll(".", "/")}.luau`] = { path: p, className: c, ...attrsFor(c), lines: 1, bytes: b, hash: h };
  return {
    format: "t-interactive-mirror/1", at: "2026-09-26T01:39:19.341Z",
    place: { placeVersion: 5, placeId: HF_P, name: "HOLD FAST", gameId: HF_U },
    complete: true, count: rows.length, total: rows.length, missing: [], unreadable: [], problems: [], files, ...extra,
  };
}
/** A fingerprint entry as the chunk writes it: runContext/enabled only on Scripts and LocalScripts. */
const script = ([p, c, b, h]) => ({ path: p, class: c, sourceReadable: true, bytes: b, hash: h, ...(c === "ModuleScript" ? {} : { runContext: "Legacy", enabled: true }) });

/** The spec: the engine defaults the 2026-09-25 v13 fingerprint held, under StarterPlayerScripts. */
const V13_SPEC = [
  ["PlayerModule", "ModuleScript"], ["PlayerModule.CameraModule", "ModuleScript"], ["PlayerModule.CameraModule.BaseCamera", "ModuleScript"],
  ["PlayerModule.CameraModule.BaseOcclusion", "ModuleScript"], ["PlayerModule.CameraModule.CameraInput", "ModuleScript"],
  ["PlayerModule.CameraModule.CameraToggleStateController", "ModuleScript"], ["PlayerModule.CameraModule.CameraUI", "ModuleScript"],
  ["PlayerModule.CameraModule.CameraUtils", "ModuleScript"], ["PlayerModule.CameraModule.ClassicCamera", "ModuleScript"],
  ["PlayerModule.CameraModule.Invisicam", "ModuleScript"], ["PlayerModule.CameraModule.LegacyCamera", "ModuleScript"],
  ["PlayerModule.CameraModule.MouseLockController", "ModuleScript"], ["PlayerModule.CameraModule.OrbitalCamera", "ModuleScript"],
  ["PlayerModule.CameraModule.Poppercam", "ModuleScript"], ["PlayerModule.CameraModule.TransparencyController", "ModuleScript"],
  ["PlayerModule.CameraModule.VRBaseCamera", "ModuleScript"], ["PlayerModule.CameraModule.VRCamera", "ModuleScript"],
  ["PlayerModule.CameraModule.VRCameraTeleportDetector", "ModuleScript"], ["PlayerModule.CameraModule.VRCameraTeleportDetector.spec", "ModuleScript"],
  ["PlayerModule.CameraModule.VRVehicleCamera", "ModuleScript"], ["PlayerModule.CameraModule.VehicleCamera", "ModuleScript"],
  ["PlayerModule.CameraModule.VehicleCamera.VehicleCameraConfig", "ModuleScript"], ["PlayerModule.CameraModule.VehicleCamera.VehicleCameraCore", "ModuleScript"],
  ["PlayerModule.CameraModule.ZoomController", "ModuleScript"], ["PlayerModule.CameraModule.ZoomController.Popper", "ModuleScript"],
  ["PlayerModule.CommonUtils.CameraWrapper", "ModuleScript"], ["PlayerModule.CommonUtils.CameraWrapper.spec", "ModuleScript"],
  ["PlayerModule.CommonUtils.CharacterUtil", "ModuleScript"], ["PlayerModule.CommonUtils.ConnectionUtil", "ModuleScript"],
  ["PlayerModule.CommonUtils.ConnectionUtil.spec", "ModuleScript"], ["PlayerModule.CommonUtils.FlagUtil", "ModuleScript"],
  ["PlayerModule.ControlModule", "ModuleScript"], ["PlayerModule.ControlModule.AvatarAbilitiesInterface", "ModuleScript"],
  ["PlayerModule.ControlModule.BaseCharacterController", "ModuleScript"], ["PlayerModule.ControlModule.ClickToMoveController", "ModuleScript"],
  ["PlayerModule.ControlModule.ClickToMoveDisplay", "ModuleScript"], ["PlayerModule.ControlModule.DynamicThumbstick", "ModuleScript"],
  ["PlayerModule.ControlModule.Gamepad", "ModuleScript"], ["PlayerModule.ControlModule.Keyboard", "ModuleScript"],
  ["PlayerModule.ControlModule.PathDisplay", "ModuleScript"], ["PlayerModule.ControlModule.TouchJump", "ModuleScript"],
  ["PlayerModule.ControlModule.TouchThumbstick", "ModuleScript"], ["PlayerModule.ControlModule.VRNavigation", "ModuleScript"],
  ["PlayerModule.ControlModule.VehicleController", "ModuleScript"], ["PlayerScriptsLoader", "LocalScript"],
  ["RbxCharacterSounds", "LocalScript"], ["RbxCharacterSounds.AtomicBinding", "ModuleScript"],
].map(([p, c]) => [`StarterPlayer.StarterPlayerScripts.${p}`, c]);

/** The spec: the engine defaults the 2026-09-26 Hold Fast v39 fingerprint held, the newer layout. */
const V39_SPEC = [
  ...["", "CameraModule", "CameraModule.BaseCamera", "CameraModule.BaseOcclusion", "CameraModule.CameraInput", "CameraModule.CameraToggleStateController",
    "CameraModule.CameraUI", "CameraModule.CameraUtils", "CameraModule.ClassicCamera", "CameraModule.Invisicam", "CameraModule.LegacyCamera",
    "CameraModule.MouseLockController", "CameraModule.OrbitalCamera", "CameraModule.Poppercam", "CameraModule.TransparencyController", "CameraModule.VRBaseCamera",
    "CameraModule.VRCamera", "CameraModule.VRCameraTeleportDetector", "CameraModule.VRCameraTeleportDetector.spec", "CameraModule.VRVehicleCamera",
    "CameraModule.VehicleCamera", "CameraModule.VehicleCamera.VehicleCameraConfig", "CameraModule.VehicleCamera.VehicleCameraCore", "CameraModule.ZoomController",
    "CameraModule.ZoomController.Popper", "CommonUtils", "CommonUtils.CameraWrapper", "CommonUtils.CameraWrapper.spec", "CommonUtils.CharacterUtil",
    "CommonUtils.ConnectionUtil", "CommonUtils.ConnectionUtil.spec", "CommonUtils.EventBus", "CommonUtils.FlagUtil", "CommonUtils.PlayerModuleEventBus",
    "ControlModule", "ControlModule.ActionController", "ControlModule.AvatarAbilitiesInterface", "ControlModule.ClassicThumbstick", "ControlModule.ClickToMoveController",
    "ControlModule.ClickToMoveDisplay", "ControlModule.DynamicThumbstick", "ControlModule.InputReplication", "ControlModule.InputSlots", "ControlModule.TouchAbilities",
    "ControlModule.TouchJump", "ControlModule.VehicleController", "ServerAuthority",
  ].map((p) => [`StarterPlayer.PlayerModule${p ? `.${p}` : ""}`, "ModuleScript"]),
  ["StarterPlayer.PlayerModule.InputSetup", "Script"], ["StarterPlayer.PlayerModule.PlayerScriptsLoader", "Script"],
  ["StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityClient", "Script"], ["StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityServer", "Script"],
  ["StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", "LocalScript"], ["StarterPlayer.StarterPlayerScripts.RbxCharacterSounds.AtomicBinding", "ModuleScript"],
];

/** The spec's scripts as the cloud holds them: the engine's real bytes and hash, from the fingerprint
 * named, and the runContext/enabled its row pins (none where the row pins none, as v13 recorded none). */
const engineCopies = (spec, seen) => spec.map(([p, c]) => {
  const k = engineDefaultAt(p)?.known.find((x) => x.seen.includes(seen));
  return { path: p, class: c, sourceReadable: true, bytes: k?.bytes ?? -1, hash: k?.hash ?? -1, ...(k && k.runContext !== null ? { runContext: k.runContext, enabled: k.enabled } : {}) };
});
const V13_DEFAULTS = engineCopies(V13_SPEC, "v13");
const V39_DEFAULTS = engineCopies(V39_SPEC, "v39");

/** Every non-script field of a Hold Fast fingerprint (the 2026-09-25 Studio reference). */
const FIELDS = {
  tags: { Gangplank: 4, Interactable: 7, CourseGate: 4, Goal: 1, Checkpoint: 3, CameraPoint: 3, Buoy: 8, Berth: 4 },
  lighting: { clockTime: 14.5, brightness: 2.5, atmosphereDensity: 0.28 },
  ui: { returnButtonPosition: "{0.410,0},{0.460,0}", returnButtonSize: "{0.180,0},{0.130,0}", sailColumnPosition: "{0.720,0},{0.200,0}" },
  helmSeat: { canQuery: false, canCollide: false, group: "Ships", massless: true, canTouch: false },
  remotes: ["Helm_Command:RemoteEvent", "Ship_ReturnRequest:RemoteEvent", "Ui_Notify:RemoteEvent"],
  collision: { shipsShips: false, groups: ["Characters", "Default", "Gangplanks", "LocalCharacter", "Ships"], charactersShips: false, localCharacterShips: true, shipsGangplanks: false },
  world: {
    zones: { HarborCove: 99, BuoyCourse: 27, Shore: 30 }, voxelKit: false, serverStorageChildren: ["ShipTemplates"],
    spawns: ["Workspace.Map.HarborCove.HarborSpawn"], workspaceChildren: ["Map:Folder", "Terrain:Terrain"], agentHelpers: false,
    workspaceParts: 156, sloopParts: 158,
  },
  engineFlags: { unreadable: ["playerScriptsUseInputActionSystem", "authorityMode", "createDefaultPlayerModule"] },
};
/** The record `foreman.mjs probe --fingerprint --version <v>` adds for the pair it guarded. */
const probeOf = (u = HF_U, p = HF_P, version = 39) => ({ via: "open-cloud", universeId: u, placeId: p, version, at: "2026-09-26T10:00:00.000Z" });
/** A Hold Fast v39 fingerprint. A loaded place always holds the engine's defaults, so a script list
 * that names none of them gets the 53 v39 copies appended (`withEngine` false: none, layout "none"). */
const cloudOf = (scripts = GAME.map(script), over = {}, { withEngine = true } = {}) => ({
  meta: { name: "HOLD FAST", placeId: HF_P, gameId: HF_U, placeVersion: 39 },
  scripts: withEngine && !scripts.some((s) => engineDefaultAt(s.path)) ? [...scripts, ...V39_DEFAULTS] : scripts,
  ...clone(FIELDS), probe: probeOf(), ...over,
});
/** A fingerprint of the test experience at version 13, probed pinned. */
const testCloudOf = (scripts, over = {}) => cloudOf(scripts, { meta: { name: "Game", placeId: TEST_P, gameId: TEST_U, placeVersion: 13 }, probe: probeOf(TEST_U, TEST_P, 13), ...over });
/** A Studio fingerprint: same fields, the Studio session's meta, and the editor's own tags. */
const studioOf = (over = {}) => {
  const s = { meta: { name: "HOLD FAST", placeId: HF_P, gameId: HF_U, placeVersion: 5 }, scripts: GAME.map(script), ...clone(FIELDS), ...over };
  s.tags = { ...s.tags, "gui-object-defaults": 2, "data-testid=--studio-foundation--stylesheet-wrapper": 2, TagEditorTagContainer: 0, "size-full": 2, "data-testid=highlightsToggleCheckboxParent": 0 };
  return s;
};
const diff = (cloud, { manifest = manifestOf(), studio = null, version = cloud.meta?.placeVersion, engine } = {}) => stageDiff({ cloud, manifest, studio, version, ...(engine ? { engine } : {}) });
/** The committed data with the v13 classic PlayerScriptsLoader pinned Legacy/true (as a new fingerprint would record it). */
const PINNED_V13 = (() => {
  const data = clone(ENGINE_DATA);
  const row = data.scripts.find((r) => r.path === "StarterPlayer.StarterPlayerScripts.PlayerScriptsLoader");
  Object.assign(row, { runContext: "Legacy", enabled: true });
  return engineDefaultsFrom(data);
})();
const counts = (r) => JSON.stringify(r.counts);
const withCopy = (list, p, change) => list.map((s) => (s.path === p ? { ...s, ...change } : s));

// --- the allowlist ----------------------------------------------------------------------
console.log("engine defaults: the committed allowlist (lib/engine-defaults.json)");
check("VERDICT_EXIT is IDENTICAL 0, DIFFERENT 2, UNREADABLE 3, ENGINE_CHANGED 4, frozen",
  JSON.stringify(VERDICT_EXIT) === JSON.stringify({ IDENTICAL: 0, DIFFERENT: 2, UNREADABLE: 3, ENGINE_CHANGED: 4 }) && Object.isFrozen(VERDICT_EXIT));
check("EXPECTED_META is placeId, gameId, placeVersion, name",
  JSON.stringify([...EXPECTED_META].sort()) === JSON.stringify(["gameId", "name", "placeId", "placeVersion"]));
check("ENGINE_DEFAULTS, its layouts, rows and every row are frozen",
  Object.isFrozen(ENGINE_DEFAULTS) && Object.isFrozen(ENGINE_DEFAULTS.layouts) && Object.isFrozen(ENGINE_DEFAULTS.rows) && ENGINE_DEFAULTS.rows.every((r) => Object.isFrozen(r) && Object.isFrozen(r.seen)));
check("the data names its seven source fingerprints (v13 test experience; v38, v39, v105r, v132, v196r and v210 Hold Fast) with their dates",
  JSON.stringify(Object.keys(ENGINE_DATA.sources)) === JSON.stringify(["v13", "v38", "v39", "v105r", "v132", "v196r", "v210"]) && /2026-09-25.*94771938.*version 13/.test(ENGINE_DATA.sources.v13)
    && /2026-09-26.*10767863521.*version 38.*--version 38/.test(ENGINE_DATA.sources.v38) && /2026-09-26.*10767863521.*version 39/.test(ENGINE_DATA.sources.v39)
    && /2026-09-28.*10767863521.*version 105.*--version 105/.test(ENGINE_DATA.sources.v105r) && /2026-09-28.*10767863521.*version 132.*--version 132/.test(ENGINE_DATA.sources.v132)
    && /2026-10-07.*10767863521.*version 196.*--version 196/.test(ENGINE_DATA.sources.v196r) && /2026-10-07.*10767863521.*version 210.*--version 210/.test(ENGINE_DATA.sources.v210));
check("targets: Hold Fast's pair expects the StarterPlayer layout (v38, v39, v132, v196r, v210), the test experience's StarterPlayerScripts (v13), frozen",
  JSON.stringify(ENGINE_DEFAULTS.targets) === JSON.stringify({ [`${HF_U}/${HF_P}`]: { layout: "StarterPlayer", seen: ["v38", "v39", "v132", "v196r", "v210"] }, [`${TEST_U}/${TEST_P}`]: { layout: "StarterPlayerScripts", seen: ["v13"] } })
    && Object.isFrozen(ENGINE_DEFAULTS.targets) && ENGINE_DEFAULTS.targetAt(HF_U, HF_P)?.layout === "StarterPlayer" && ENGINE_DEFAULTS.targetAt(TEST_U, HF_P) === null, JSON.stringify(ENGINE_DEFAULTS.targets));
check("every target is a STAGE_TARGETS pair, and every STAGE_TARGETS pair has a target",
  Object.keys(ENGINE_DEFAULTS.targets).every((k) => { const [u, p] = k.split("/").map(Number); return isStagePair(u, p); })
    && Object.entries(STAGE_TARGETS).every(([u, t]) => ENGINE_DEFAULTS.targetAt(Number(u), t.placeId) !== null));
check("isStagePair: the two granted pairs yes; a swapped, partial, string or unknown pair no",
  isStagePair(HF_U, HF_P) && isStagePair(TEST_U, TEST_P) && !isStagePair(TEST_U, HF_P) && !isStagePair(HF_U, TEST_P) && !isStagePair(String(HF_U), HF_P)
    && !isStagePair(HF_U, undefined) && !isStagePair(123, 1));
{
  const byLayout = (id) => ENGINE_DEFAULTS.rows.filter((r) => r.layout === id);
  check("rows: 45 StarterPlayerScripts (PlayerModule + 43 descendants + PlayerScriptsLoader), 59 StarterPlayer (47 modules + 4 Scripts, plus the v132 copies of 2 modules and 1 Script and the v210 copies of 4 modules and 1 Script), 2 common",
    byLayout("StarterPlayerScripts").length === 45 && byLayout("StarterPlayer").length === 59 && byLayout("common").length === 2
      && byLayout("StarterPlayer").filter((r) => r.class === "ModuleScript").length === 53 && byLayout("StarterPlayer").filter((r) => r.class === "Script").length === 6);
  const key = ([p, c]) => `${p}|${c}`;
  const rowsOf = (ids) => [...new Set(ENGINE_DEFAULTS.rows.filter((r) => ids.includes(r.layout)).map((r) => `${r.path}|${r.class}`))].sort();
  check("the v132 and v210 engine updates: exactly VRBaseCamera, VRCamera, ControlModule, its AvatarAbilitiesInterface and InputSlots, and InputSetup hold more than one known copy; 3 rows seen in v105r and v132, 5 in v196r and v210",
    JSON.stringify([...new Set(ENGINE_DEFAULTS.rows.map((r) => r.path))].filter((p) => ENGINE_DEFAULTS.at(p).known.length > 1).sort())
      === JSON.stringify(["StarterPlayer.PlayerModule.CameraModule.VRBaseCamera", "StarterPlayer.PlayerModule.CameraModule.VRCamera", "StarterPlayer.PlayerModule.ControlModule",
        "StarterPlayer.PlayerModule.ControlModule.AvatarAbilitiesInterface", "StarterPlayer.PlayerModule.ControlModule.InputSlots", "StarterPlayer.PlayerModule.InputSetup"])
      && ENGINE_DEFAULTS.rows.filter((r) => r.seen.includes("v132")).every((r) => JSON.stringify(r.seen) === JSON.stringify(["v105r", "v132"]))
      && ENGINE_DEFAULTS.rows.filter((r) => r.seen.includes("v132")).length === 3
      && ENGINE_DEFAULTS.rows.filter((r) => r.seen.includes("v196r") || r.seen.includes("v210")).every((r) => JSON.stringify(r.seen) === JSON.stringify(["v196r", "v210"]))
      && ENGINE_DEFAULTS.rows.filter((r) => r.seen.includes("v210")).length === 5);
  check("the StarterPlayerScripts + common rows are exactly the v13 spec (47 paths and classes)",
    JSON.stringify(rowsOf(["StarterPlayerScripts", "common"])) === JSON.stringify(V13_SPEC.map(key).sort()));
  check("the StarterPlayer + common rows are exactly the v39 spec (53 paths and classes)",
    JSON.stringify(rowsOf(["StarterPlayer", "common"])) === JSON.stringify(V39_SPEC.map(key).sort()));
  check("the v13 and v39 fixtures take real bytes/hash from rows seen in that fingerprint",
    V13_DEFAULTS.length === 47 && V39_DEFAULTS.length === 53 && [...V13_DEFAULTS, ...V39_DEFAULTS].every((s) => s.bytes >= 0 && s.hash >= 0));
}
for (const [p, c, bytes, hash, seen, runContext, enabled] of [
  ["StarterPlayer.PlayerModule.InputSetup", "Script", 10333, 4066865727, "v39", "Server", true],
  ["StarterPlayer.PlayerModule.PlayerScriptsLoader", "Script", 121, 2638914396, "v39", "Client", true],
  ["StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityClient", "Script", 36, 2029284391, "v39", "Client", false],
  ["StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityServer", "Script", 36, 2029284391, "v39", "Server", false],
  ["StarterPlayer.PlayerModule.InputSetup", "Script", 10333, 4066865727, "v38", "Server", true],
  ["StarterPlayer.PlayerModule.InputSetup", "Script", 10705, 3307361537, "v132", "Server", true],
  ["StarterPlayer.PlayerModule.InputSetup", "Script", 10705, 3307361537, "v105r", "Server", true],
  ["StarterPlayer.PlayerModule.ControlModule", "ModuleScript", 36825, 2226546380, "v39", null, null],
  ["StarterPlayer.PlayerModule.ControlModule", "ModuleScript", 36823, 3913864670, "v132", null, null],
  ["StarterPlayer.PlayerModule.ControlModule.AvatarAbilitiesInterface", "ModuleScript", 14266, 524066625, "v39", null, null],
  ["StarterPlayer.PlayerModule.ControlModule.AvatarAbilitiesInterface", "ModuleScript", 14528, 1822730359, "v132", null, null],
  ["StarterPlayer.PlayerModule.InputSetup", "Script", 11005, 2286131603, "v210", "Server", true],
  ["StarterPlayer.PlayerModule.InputSetup", "Script", 11005, 2286131603, "v196r", "Server", true],
  ["StarterPlayer.PlayerModule.ControlModule", "ModuleScript", 37318, 1183109238, "v210", null, null],
  ["StarterPlayer.PlayerModule.ControlModule.InputSlots", "ModuleScript", 9480, 3882425598, "v210", null, null],
  ["StarterPlayer.PlayerModule.CameraModule.VRBaseCamera", "ModuleScript", 11898, 3311833194, "v210", null, null],
  ["StarterPlayer.PlayerModule.CameraModule.VRCamera", "ModuleScript", 17792, 2886379114, "v210", null, null],
  ["StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", "LocalScript", 13029, 3741230837, "v13", "Legacy", true],
  ["StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", "LocalScript", 13029, 3741230837, "v38", "Legacy", true],
  ["StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", "LocalScript", 13029, 3741230837, "v39", "Legacy", true],
  ["StarterPlayer.StarterPlayerScripts.PlayerScriptsLoader", "LocalScript", 193, 3891283922, "v13", null, null],
]) {
  const e = engineDefaultAt(p);
  check(`pinned: ${p} (${c}) ${bytes}B/${hash}, runContext ${runContext}, enabled ${enabled}, seen in ${seen}`,
    e?.class === c && e.known.some((k) => k.bytes === bytes && k.hash === hash && k.runContext === runContext && k.enabled === enabled && k.seen.includes(seen)), JSON.stringify(e));
}
check("v38 held all 53 StarterPlayer + common rows exactly; the 45 classic rows were not seen there",
  ENGINE_DEFAULTS.rows.filter((r) => r.seen.includes("v38")).length === 53 && ENGINE_DEFAULTS.rows.filter((r) => r.layout === "StarterPlayerScripts").every((r) => !r.seen.includes("v38")));
check("runContext/enabled: pinned on exactly the seven Script/LocalScript rows (the five v38 recorded, the v132 InputSetup and the v210 InputSetup), on no ModuleScript, not on the v13 classic PlayerScriptsLoader",
  ENGINE_DEFAULTS.rows.filter((r) => r.runContext !== null).length === 7 && ENGINE_DEFAULTS.rows.every((r) => r.class !== "ModuleScript" || (r.runContext === null && r.enabled === null))
    && ENGINE_DEFAULTS.rows.filter((r) => r.class !== "ModuleScript" && r.runContext === null).map((r) => r.path).join() === "StarterPlayer.StarterPlayerScripts.PlayerScriptsLoader");
check("every layout root is under StarterPlayer: no Chat, no ServerScriptService, nothing else",
  Object.values(ENGINE_DEFAULTS.layouts).every((l) => l.roots.every((r) => r.startsWith("StarterPlayer."))) && ENGINE_DEFAULTS.rows.every((r) => r.path.startsWith("StarterPlayer.")));
for (const [p, c, label] of [
  ["StarterPlayer.StarterPlayerScripts.PlayerModuleX", "ModuleScript", "a sibling whose name starts like PlayerModule"],
  ["StarterPlayer.StarterPlayerScripts.PlayerModule.Evil", "LocalScript", "a LocalScript planted inside PlayerModule"],
  ["StarterPlayer.StarterPlayerScripts.PlayerModule.CommonUtils", "ModuleScript", "a CommonUtils module in the v13 layout (a Folder there)"],
  ["StarterPlayer.StarterPlayerScripts.PlayerScriptsLoader.Payload", "ModuleScript", "a module under PlayerScriptsLoader"],
  ["StarterPlayer.StarterPlayerScripts.RbxCharacterSounds.Extra", "ModuleScript", "a second module under RbxCharacterSounds (only AtomicBinding)"],
  ["StarterPlayer.StarterCharacterScripts.PlayerModule", "ModuleScript", "PlayerModule in StarterCharacterScripts"],
  ["StarterPlayer.PlayerModule.ServerAuthority.Backdoor", "Script", "another Script in the v39 tree"],
  ["StarterPlayer.PlayerModule.ControlModule.Payload", "ModuleScript", "a new module in the v39 tree"],
  ["StarterPlayer.PlayerModuleX", "ModuleScript", "a sibling whose name starts like the v39 PlayerModule"],
  ["ServerScriptService.Backdoor", "Script", "a server Script"],
  ["ServerStorage.AgentHelpers.GameStateBridge", "ModuleScript", "an agent helper"],
  // Legacy chat: no fingerprint has shown it and Hold Fast is TextChatService only.
  ["Chat.ChatServiceRunner", "Script", "legacy chat: Chat.ChatServiceRunner"], ["Chat.ChatServiceRunner.ChatService", "ModuleScript", "legacy chat: its ChatService"],
  ["Chat.ChatScript", "LocalScript", "legacy chat: Chat.ChatScript"], ["Chat.ChatScript.ChatMain", "ModuleScript", "legacy chat: ChatMain"],
  ["Chat.BubbleChat", "LocalScript", "legacy chat: Chat.BubbleChat"], ["Chat.ChatModules.ChatCommandsTeller", "ModuleScript", "legacy chat: a ChatModules module"],
  ["Chat.ClientChatModules.MessageCreatorModules.DefaultChatMessage", "ModuleScript", "legacy chat: a ClientChatModules module"],
  ["ServerScriptService.ChatServiceRunner", "Script", "legacy chat: ServerScriptService.ChatServiceRunner"],
  ["ServerScriptService.ChatServiceRunner.Speaker", "ModuleScript", "legacy chat: its Speaker"],
]) {
  check(`not an engine default: ${label}`, engineDefaultAt(p) === null || engineDefaultAt(p).class !== c);
}
for (const [label, mutate, frag] of [
  ["another format", (d) => { d.format = "x/2"; }, "not a t-interactive-engine-defaults/1 file"],
  ["no common layout", (d) => { delete d.layouts.common; }, "no layouts"],
  ["a row outside its layout's roots", (d) => { d.scripts[0].path = "Chat.ChatServiceRunner"; }, "is not at or under a root"],
  ["a row of an unknown layout", (d) => { d.scripts[0].layout = "Chat"; }, "names no known layout"],
  ["a row with another class for a known path", (d) => { d.scripts.push({ ...d.scripts[0], class: "Script", bytes: 1, hash: 1 }); }, "another layout or class"],
  ["a repeated copy", (d) => { d.scripts.push({ ...d.scripts[0] }); }, "repeats a known copy"],
  ["a row without a hash", (d) => { delete d.scripts[3].hash; }, "has no bytes and djb2 hash"],
  ["a row seen in an unnamed fingerprint", (d) => { d.scripts[3].seen = ["v99"]; }, "seen names no source"],
  ["a class that is not a script class", (d) => { d.scripts[3].class = "Folder"; }, "not a script class"],
  ["a root inside another layout", (d) => { d.layouts.common.roots = ["StarterPlayer.PlayerModule.CameraModule"]; }, "sits inside layout"],
  ["runContext/enabled on a ModuleScript row", (d) => { Object.assign(d.scripts[3], { runContext: "Legacy", enabled: true }); }, "pins runContext or enabled on a ModuleScript"],
  ["a Script row pinning only runContext", (d) => { delete d.scripts.find((r) => r.path.endsWith(".InputSetup")).enabled; }, "pins only one of runContext and enabled"],
  ["a runContext that is not an enum item name", (d) => { d.scripts.find((r) => r.path.endsWith(".InputSetup")).runContext = "Enum.RunContext.Server"; }, "not an enum item name"],
  ["an enabled that is not a boolean", (d) => { d.scripts.find((r) => r.path.endsWith(".InputSetup")).enabled = "true"; }, "enabled is not a boolean"],
  ["no targets", (d) => { delete d.targets; }, "no targets"],
  ["a target that is not <universe>/<place>", (d) => { d.targets["10767863521"] = d.targets[`${HF_U}/${HF_P}`]; }, "is not <universe>/<place>"],
  ["a target naming the common layout", (d) => { d.targets[`${HF_U}/${HF_P}`].layout = "common"; }, "names no player-module layout"],
  ["a target naming no layout", (d) => { d.targets[`${HF_U}/${HF_P}`].layout = "Chat"; }, "names no player-module layout"],
  ["a target seen in an unnamed fingerprint", (d) => { d.targets[`${HF_U}/${HF_P}`].seen = ["v40"]; }, "seen names no source"],
]) {
  const data = clone(ENGINE_DATA);
  mutate(data);
  check(`engineDefaultsFrom refuses ${label}`, throwsWith(() => engineDefaultsFrom(data), frag));
}
{
  const data = clone(ENGINE_DATA);
  const row = data.scripts.find((r) => r.path === "StarterPlayer.PlayerModule.ControlModule");
  data.scripts.push({ ...row, bytes: row.bytes + 1, hash: 12345, seen: ["v39"] });
  const e = engineDefaultsFrom(data).at(row.path);
  check("control: a second known copy of a path (an engine update) is one more row, and both copies are known",
    e?.known.length === ENGINE_DEFAULTS.at(row.path).known.length + 1 && e.known.some((k) => k.hash === 12345) && e.known.some((k) => k.hash === row.hash));
}

// --- engine layout ---------------------------------------------------------------------
console.log("\nengine layout: flags decide, else the roots present");
check("ENGINE_FLAGS are the three settings fingerprint.luau reads",
  JSON.stringify(ENGINE_FLAGS) === JSON.stringify(["playerScriptsUseInputActionSystem", "authorityMode", "createDefaultPlayerModule"]));
for (const [flags, want] of [
  [{ playerScriptsUseInputActionSystem: "Enabled" }, "StarterPlayer"], [{ playerScriptsUseInputActionSystem: true }, "StarterPlayer"],
  [{ authorityMode: "Server" }, "StarterPlayer"], [{ playerScriptsUseInputActionSystem: "Disabled" }, "StarterPlayerScripts"],
  [{ playerScriptsUseInputActionSystem: "Disabled", authorityMode: "Server" }, "StarterPlayer"],
  [{ createDefaultPlayerModule: false, playerScriptsUseInputActionSystem: "Enabled" }, "none"],
  [{ playerScriptsUseInputActionSystem: "Default" }, null], [{ unreadable: ["authorityMode"] }, null], [null, null], [undefined, null],
]) {
  check(`layoutFromFlags(${JSON.stringify(flags)}) -> ${want}`, layoutFromFlags(flags) === want);
}
check("every layout the flags can name is a layout of the data (or none)",
  ["StarterPlayer", "StarterPlayerScripts"].every((id) => Object.hasOwn(ENGINE_DEFAULTS.layouts, id)));
{
  const l = engineLayout(V39_DEFAULTS, FIELDS.engineFlags);
  check("inferred: only the v39 roots present, flags unreadable -> StarterPlayer, source inferred, flags null",
    l.layout === "StarterPlayer" && l.source === "inferred" && l.flags === null && JSON.stringify(l.present) === JSON.stringify(["StarterPlayer"]), JSON.stringify(l));
  const both = engineLayout([...V39_DEFAULTS, ...V13_DEFAULTS], undefined);
  check("inferred: both layouts present -> ambiguous", both.layout === "ambiguous" && both.present.length === 2, JSON.stringify(both));
  const flagged = engineLayout([...V39_DEFAULTS, ...V13_DEFAULTS], { playerScriptsUseInputActionSystem: "Enabled", unreadable: [] });
  check("flags decide even with both present -> StarterPlayer, source flags", flagged.layout === "StarterPlayer" && flagged.source === "flags"
    && JSON.stringify(flagged.flags) === JSON.stringify({ playerScriptsUseInputActionSystem: "Enabled" }), JSON.stringify(flagged));
  const none = engineLayout(GAME.map(script), undefined);
  check("no engine roots present -> none", none.layout === "none" && none.present.length === 0, JSON.stringify(none));
}

// --- scripts ------------------------------------------------------------------------------
console.log("\nscripts: the mirror against the cloud");
{
  const r = diff(cloudOf());
  check("the same scripts (plus the engine's 53 v39 defaults) -> IDENTICAL (exit 0), all four matched", r.verdict === "IDENTICAL" && r.exitCode === 0 && r.counts.matched === 4
    && r.counts.engineDefault === 53 && r.counts.provenance + r.counts.missing + r.counts.changed + r.counts.classMismatch + r.counts.unreadable + r.counts.engineChanged
      + r.counts.engineUnreadable + r.counts.unexpected === 0 && r.counts.layoutChanged === false && r.provenance.length === 0, counts(r));
}
{
  // The test experience (v13 layout): its classic PlayerScriptsLoader has no pinned runContext/enabled yet.
  const loader = "StarterPlayer.StarterPlayerScripts.PlayerScriptsLoader";
  const v13 = withCopy(V13_DEFAULTS, loader, { runContext: "Legacy", enabled: true });
  const r = diff(testCloudOf([...GAME.map(script), ...v13]));
  check("the test experience plus its 47 v13 engine defaults -> UNREADABLE (exit 3): the classic PlayerScriptsLoader's runContext/enabled are not pinned yet",
    r.verdict === "UNREADABLE" && r.exitCode === 3 && r.cloud.scripts === 51 && r.counts.matched === 4 && r.counts.engineDefault === 46 && r.counts.engineUnreadable === 1
      && r.engineUnreadable[0].path === loader && r.engineUnreadable[0].why.includes("not pinned in engine-defaults.json") && r.counts.unexpected === 0
      && r.engineLayout.layout === "StarterPlayerScripts" && r.engineLayout.expected === "StarterPlayerScripts" && r.engineLayout.changed === null, counts(r));
  const pinned = diff(testCloudOf([...GAME.map(script), ...v13]), { engine: PINNED_V13 });
  check("  control: with that row pinned (Legacy/true) -> IDENTICAL: raw counts (51 vs 4) never compare", pinned.verdict === "IDENTICAL" && pinned.counts.engineDefault === 47, counts(pinned));
  check("  grouped by root: PlayerModule 44, PlayerScriptsLoader 1, RbxCharacterSounds 2",
    JSON.stringify(pinned.engineDefaults.groups) === JSON.stringify({
      "StarterPlayer.StarterPlayerScripts.PlayerModule": 44, "StarterPlayer.StarterPlayerScripts.PlayerScriptsLoader": 1, "StarterPlayer.StarterPlayerScripts.RbxCharacterSounds": 2,
    }), JSON.stringify(pinned.engineDefaults.groups));
  check("  each engine default is listed with its bytes, hash, layout and group", pinned.engineDefaults.scripts.length === 47
    && pinned.engineDefaults.scripts.every((s) => Number.isInteger(s.bytes) && Number.isInteger(s.hash) && typeof s.layout === "string" && typeof s.group === "string"));
  const flipped = diff(testCloudOf([...GAME.map(script), ...withCopy(v13, loader, { enabled: false })]), { engine: PINNED_V13 });
  check("  and with it pinned, the loader disabled in the cloud -> ENGINE_CHANGED (enabled engine true, cloud false)",
    flipped.verdict === "ENGINE_CHANGED" && flipped.engineChanged[0]?.attrs?.[0]?.field === "enabled" && flipped.engineChanged[0].attrs[0].engine === true, JSON.stringify(flipped.engineChanged));
}
{
  // Hold Fast v39's real shape: 18 game scripts + 53 engine defaults = 71.
  const r = diff(cloudOf([...GAME.map(script), ...V39_DEFAULTS]));
  check("the v39 layout (StarterPlayer.PlayerModule, 4 Scripts) -> IDENTICAL, 53 engine defaults in two groups",
    r.verdict === "IDENTICAL" && r.counts.engineDefault === 53 && r.counts.unexpected === 0 && r.engineLayout.layout === "StarterPlayer"
      && JSON.stringify(r.engineDefaults.groups) === JSON.stringify({ "StarterPlayer.PlayerModule": 51, "StarterPlayer.StarterPlayerScripts.RbxCharacterSounds": 2 }), `${counts(r)} ${JSON.stringify(r.engineDefaults.groups)}`);
}
const V39 = () => [...GAME.map(script), ...V39_DEFAULTS];
for (const [label, p, change] of [
  ["the ServerAuthorityServer stub replaced by 4 KB of anything", "StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityServer", { bytes: 4096, hash: 999 }],
  ["InputSetup (a Script) modified", "StarterPlayer.PlayerModule.InputSetup", { hash: 1 }],
  ["RbxCharacterSounds (a LocalScript) modified", "StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", { bytes: 13034, hash: 3741230836 }],
  ["ControlModule (required on every client) modified", "StarterPlayer.PlayerModule.ControlModule", { hash: 7 }],
  ["an engine module whose Source the cloud cannot read", "StarterPlayer.PlayerModule.CameraModule", { sourceReadable: false, bytes: undefined, hash: undefined }],
]) {
  const r = diff(cloudOf(withCopy(V39(), p, change)));
  check(`${label} -> ENGINE_CHANGED (exit 4), never IDENTICAL; the known copy is named`,
    r.verdict === "ENGINE_CHANGED" && r.exitCode === 4 && r.counts.engineChanged === 1 && r.engineChanged[0].path === p
      && r.engineChanged[0].known.length >= 1 && r.counts.engineDefault === 52 && r.counts.unexpected === 0, counts(r));
}
// The engine's own Scripts with their exact Source but other attributes (a fork saved in Studio after the mirror).
for (const [label, p, change, field, engineValue] of [
  ["ServerAuthorityServer enabled (the engine ships it disabled)", "StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityServer", { enabled: true }, "enabled", false],
  ["ServerAuthorityClient enabled", "StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityClient", { enabled: true }, "enabled", false],
  ["RbxCharacterSounds disabled", "StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", { enabled: false }, "enabled", true],
  ["InputSetup moved from RunContext Server to Client", "StarterPlayer.PlayerModule.InputSetup", { runContext: "Client" }, "runContext", "Server"],
  ["the StarterPlayer PlayerScriptsLoader moved to RunContext Legacy", "StarterPlayer.PlayerModule.PlayerScriptsLoader", { runContext: "Legacy" }, "runContext", "Client"],
]) {
  const r = diff(cloudOf(withCopy(V39(), p, change)));
  const a = r.engineChanged[0]?.attrs;
  check(`${label}, same Source -> ENGINE_CHANGED (exit 4), the attribute named`, r.verdict === "ENGINE_CHANGED" && r.counts.engineChanged === 1 && r.engineChanged[0].path === p
    && a?.length === 1 && a[0].field === field && a[0].engine === engineValue && a[0].cloud === change[field] && r.counts.engineDefault === 52, JSON.stringify(r.engineChanged));
}
{
  const p = "StarterPlayer.PlayerModule.InputSetup";
  const r = diff(cloudOf(V39().map((s) => (s.path === p ? (({ runContext, enabled, ...rest }) => rest)(s) : s))));
  check("an engine Script whose runContext/enabled the cloud did not record -> UNREADABLE (exit 3), never an engine default",
    r.verdict === "UNREADABLE" && r.counts.engineUnreadable === 1 && r.engineUnreadable[0].path === p && r.engineUnreadable[0].why === "runContext/enabled not recorded in the cloud" && r.counts.engineDefault === 52, JSON.stringify(r.engineUnreadable));
  const twin = diff(cloudOf([...V39(), { ...V39().find((s) => s.path === p), enabled: false }]));
  check("  a disabled twin of InputSetup beside the real one: the real one is the engine default, the twin UNEXPECTED",
    twin.verdict === "DIFFERENT" && twin.counts.engineDefault === 53 && twin.counts.unexpected === 1 && twin.unexpected[0].enabled === false, counts(twin));
}
for (const [label, extra, why] of [
  ["a Script named 'PlayerModule.InputSetup' under StarterPlayer beside the real one (dotted lookalike)",
    { path: "StarterPlayer.PlayerModule.InputSetup", class: "Script", bytes: 50, hash: 1 }, "a second script at an engine-default path"],
  ["the same lookalike carrying InputSetup's exact Source", { path: "StarterPlayer.PlayerModule.InputSetup", class: "Script", bytes: 10333, hash: 4066865727 }, "a second script at an engine-default path"],
  ["a second RbxCharacterSounds", { path: "StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", class: "LocalScript", bytes: 13029, hash: 3741230837 }, "a second script at an engine-default path"],
  ["a new module anywhere in the v39 tree", { path: "StarterPlayer.PlayerModule.CameraModule.Payload", class: "ModuleScript", bytes: 10, hash: 5 }, "not an engine default"],
  ["one more Script in the v39 tree", { path: "StarterPlayer.PlayerModule.ServerAuthority.Backdoor", class: "Script", bytes: 36, hash: 2029284391 }, "not an engine default"],
  ["a server Script at ServerScriptService.ChatServiceRunner", { path: "ServerScriptService.ChatServiceRunner", class: "Script", bytes: 900, hash: 123 }, "not an engine default"],
  ["a Script at Chat.ChatServiceRunner", { path: "Chat.ChatServiceRunner", class: "Script", bytes: 900, hash: 123 }, "not an engine default"],
  ["a server Script nobody mirrored", { path: "ServerScriptService.Backdoor", class: "Script", bytes: 10, hash: 99 }, "not an engine default"],
]) {
  const r = diff(cloudOf([...V39(), { ...extra, sourceReadable: true }]));
  check(`${label} -> DIFFERENT (exit 2), one UNEXPECTED`, r.verdict === "DIFFERENT" && r.exitCode === 2 && r.counts.unexpected === 1
    && r.unexpected[0].path === extra.path && r.unexpected[0].why.includes(why) && r.counts.engineDefault === 53 && r.counts.matched === 4, `${counts(r)} ${JSON.stringify(r.unexpected)}`);
}
{
  const r = diff(cloudOf(withCopy(V39(), "StarterPlayer.PlayerModule.InputSetup", { class: "LocalScript" })));
  check("InputSetup as a LocalScript (the engine's is a Script) -> DIFFERENT, UNEXPECTED", r.verdict === "DIFFERENT" && r.counts.unexpected === 1
    && r.unexpected[0].why.includes("but a LocalScript"), JSON.stringify(r.unexpected));
}
{
  const chat = [["Chat.ChatServiceRunner", "Script"], ["Chat.ChatServiceRunner.ChatService", "ModuleScript"], ["Chat.ChatModules.X", "ModuleScript"], ["Chat.BubbleChat", "LocalScript"]]
    .map(([p, c]) => ({ path: p, class: c, sourceReadable: true, bytes: 1, hash: 1 }));
  const r = diff(cloudOf([...GAME.map(script), ...chat]));
  check("legacy chat scripts present -> DIFFERENT, all four UNEXPECTED (a free-form text channel is never silent)",
    r.verdict === "DIFFERENT" && r.counts.unexpected === 4 && r.counts.engineDefault === 53 && r.unexpected.every((u) => u.path.startsWith("Chat.")), counts(r));
}
{
  // A developer's fork of the classic player module added to a v39-layout place.
  const fork = V13_SPEC.filter(([p]) => !p.includes("RbxCharacterSounds")).map(([p, c]) => ({ path: p, class: c, sourceReadable: true, bytes: 10, hash: 5 }));
  const r = diff(cloudOf([...V39(), ...fork]));
  check("a StarterPlayerScripts PlayerModule + PlayerScriptsLoader fork on a v39-layout place, flags unreadable -> ambiguous, DIFFERENT, both trees UNEXPECTED",
    r.verdict === "DIFFERENT" && r.engineLayout.layout === "ambiguous" && r.counts.unexpected === 45 + 51 && r.counts.engineDefault === 2, `${counts(r)} ${JSON.stringify(r.engineLayout)}`);
  const flagged = diff(cloudOf([...V39(), ...fork], { engineFlags: { playerScriptsUseInputActionSystem: "Enabled", unreadable: [] } }));
  check("  the same with the flags recording the input-action layout -> the fork's 45 UNEXPECTED, the engine's 53 allowed",
    flagged.verdict === "DIFFERENT" && flagged.engineLayout.source === "flags" && flagged.counts.unexpected === 45 && flagged.counts.engineDefault === 53, counts(flagged));
  const realCopies = diff(cloudOf([...V39(), ...V13_DEFAULTS.filter((s) => !s.path.includes("RbxCharacterSounds"))]));
  check("  even with the engine's own v13 Source in the second layout -> ambiguous, DIFFERENT", realCopies.verdict === "DIFFERENT" && realCopies.engineLayout.layout === "ambiguous", counts(realCopies));
}
{
  const r = diff(cloudOf([...GAME.map(script), ...V13_DEFAULTS], { engineFlags: { playerScriptsUseInputActionSystem: "Enabled", unreadable: [] } }));
  check("the v13 layout present but the flags name the input-action layout -> DIFFERENT, its 45 UNEXPECTED, RbxCharacterSounds allowed",
    r.verdict === "DIFFERENT" && r.counts.unexpected === 45 && r.counts.engineDefault === 2 && r.unexpected.every((u) => u.why.includes("StarterPlayerScripts layout")), counts(r));
  const off = diff(cloudOf([...GAME.map(script), ...V39_DEFAULTS], { engineFlags: { createDefaultPlayerModule: false, unreadable: [] } }));
  check("CreateDefaultPlayerModule false recorded -> no player-module layout: the 51 UNEXPECTED", off.verdict === "DIFFERENT" && off.counts.unexpected === 51 && off.engineLayout.layout === "none", counts(off));
  const dflt = diff(cloudOf([...GAME.map(script), ...V39_DEFAULTS], { engineFlags: { playerScriptsUseInputActionSystem: "Default", unreadable: [] } }));
  check("RolloutState Default decides nothing -> inferred, IDENTICAL", dflt.verdict === "IDENTICAL" && dflt.engineLayout.source === "inferred", counts(dflt));
}

console.log("\nengine layout: the one engine-defaults.json `targets` records for the stage pair");
{
  // Hold Fast v38/v39 with its StarterPlayer.PlayerModule tree swapped for the engine's classic 45 rows
  // (PlayerScriptsUseInputActionSystem or AuthorityMode toggled after the mirror): every copy known, the layout not.
  const classic = withCopy(V13_DEFAULTS, "StarterPlayer.StarterPlayerScripts.PlayerScriptsLoader", { runContext: "Legacy", enabled: true });
  const swapped = [...GAME.map(script), ...classic];
  const r = diff(cloudOf(swapped), { engine: PINNED_V13 });
  check("Hold Fast holding the classic StarterPlayerScripts tree instead of its StarterPlayer one -> ENGINE_CHANGED (exit 4), not IDENTICAL",
    r.verdict === "ENGINE_CHANGED" && r.exitCode === 4 && r.counts.layoutChanged === true && r.counts.engineDefault === 47 && r.counts.engineChanged === 0
      && r.engineLayout.layout === "StarterPlayerScripts" && r.engineLayout.expected === "StarterPlayer"
      && r.engineLayout.changed.includes("engine-defaults.json expects StarterPlayer for this stage target (v38, v39, v132, v196r, v210)"), `${counts(r)} ${JSON.stringify(r.engineLayout)}`);
  check("  reported as an ENGINE LAYOUT line", summaryLines(r).some((l) => l.startsWith("  ENGINE LAYOUT  this place's engine layout is StarterPlayerScripts (inferred)")), summaryLines(r).join("\n"));
  const committed = diff(cloudOf(swapped));
  check("  with the committed data (loader not pinned) -> still ENGINE_CHANGED (it wins over UNREADABLE)", committed.verdict === "ENGINE_CHANGED" && committed.counts.engineUnreadable === 1, counts(committed));
  const none = diff(cloudOf(GAME.map(script), {}, { withEngine: false }));
  check("Hold Fast with no engine default at all (layout none) -> ENGINE_CHANGED", none.verdict === "ENGINE_CHANGED" && none.engineLayout.layout === "none" && none.counts.engineDefault === 0, counts(none));
  const onTest = diff(testCloudOf([...GAME.map(script), ...V39_DEFAULTS]));
  check("the test experience holding the StarterPlayer layout (it expects StarterPlayerScripts, v13) -> ENGINE_CHANGED",
    onTest.verdict === "ENGINE_CHANGED" && onTest.engineLayout.expected === "StarterPlayerScripts" && onTest.counts.engineDefault === 53, counts(onTest));
  const data = clone(ENGINE_DATA);
  delete data.targets[`${HF_U}/${HF_P}`];
  const untargeted = diff(cloudOf(), { engine: engineDefaultsFrom(data) });
  check("a stage pair engine-defaults.json has no target for -> ENGINE_CHANGED (no expected layout recorded)",
    untargeted.verdict === "ENGINE_CHANGED" && untargeted.engineLayout.expected === null && untargeted.engineLayout.changed.startsWith("no engine layout is recorded"), JSON.stringify(untargeted.engineLayout));
}

console.log("\nprovenance: only a probe --fingerprint --version <n> file of a stage pair at <n>");
{
  const good = cloudOf();
  check("control: probe's record, version 39, the Hold Fast pair -> no provenance problem", provenanceProblems(good, null, 39).length === 0);
  const studioAsCloud = studioOf({ meta: { name: "HOLD FAST", placeId: HF_P, gameId: HF_U, placeVersion: 39 }, scripts: [...GAME.map(script), ...V39_DEFAULTS] });
  for (const [label, cloud, version, frag, opts = {}] of [
    ["a Studio fingerprint passed as the cloud one (no probe record, same meta, same scripts)", studioAsCloud, 39, "has no probe record"],
    ["a probe record that is not open-cloud", cloudOf(undefined, { probe: { ...probeOf(), via: "studio" } }), 39, "has no probe record"],
    ["an unpinned probe (the newest version, maybe a save)", cloudOf(undefined, { probe: probeOf(HF_U, HF_P, null) }), 39, "probed without --version"],
    ["a file probed at version 38, compared as 39", cloudOf(undefined, { probe: probeOf(HF_U, HF_P, 38), meta: { name: "Game", placeId: HF_P, gameId: HF_U, placeVersion: 38 } }), 39, "probed at version 38; asked for 39"],
    ["--version 99 against a v39 file", cloudOf(), 99, "probed at version 39; asked for 99"],
    ["meta.placeVersion 12 under a v39 probe record", cloudOf(undefined, { meta: { name: "Game", placeId: HF_P, gameId: HF_U, placeVersion: 12 } }), 39, "meta.placeVersion is 12; asked for 39"],
    ["a meta pair that is not a stage target", cloudOf(undefined, { meta: { name: "Game", placeId: 1, gameId: 2, placeVersion: 39 }, probe: probeOf(2, 1, 39) }), 39, "not a stage target pair"],
    ["a probe record naming another pair than the meta", cloudOf(undefined, { probe: probeOf(TEST_U, TEST_P, 39) }), 39, "the probe record names place 210134422 of universe 94771938"],
    ["a swapped pair (test universe, Hold Fast place)", cloudOf(undefined, { meta: { name: "Game", placeId: HF_P, gameId: TEST_U, placeVersion: 39 }, probe: probeOf(TEST_U, HF_P, 39) }), 39, "not a stage target pair"],
    ["a --studio file that carries a probe record (a cloud fingerprint)", cloudOf(), 39, "the --studio file has a probe record", { studio: { ...studioOf(), probe: probeOf() } }],
  ]) {
    const r = diff(cloud, { version, ...opts });
    check(`${label} -> DIFFERENT (exit 2), a PROVENANCE finding`, r.verdict === "DIFFERENT" && r.exitCode === 2 && r.counts.provenance >= 1 && r.provenance.some((p) => p.includes(frag))
      && summaryLines(r).some((l) => l.startsWith("  PROVENANCE  ") && l.includes(frag)), `${JSON.stringify(r.provenance)} ${counts(r)}`);
  }
  const both = diff(studioAsCloud, { version: 39, studio: studioAsCloud });
  check("the same Studio fingerprint as --fingerprint and --studio -> DIFFERENT (PROVENANCE)", both.verdict === "DIFFERENT" && both.counts.provenance === 1, JSON.stringify(both.provenance));
  let err = null;
  try { stageDiff({ cloud: cloudOf(), manifest: manifestOf() }); } catch (e) { err = e; }
  check("stageDiff without a version throws (the CLI requires --version)", err !== null && err.message.includes("the place version to compare is required"), err?.message ?? "(accepted)");
  const accepted = [0, -1, 1.5, "39", null].filter((bad) => !throwsWith(() => stageDiff({ cloud: cloudOf(), manifest: manifestOf(), version: bad }), "the place version to compare is required"));
  check("stageDiff refuses a version that is not a positive integer (0, -1, 1.5, \"39\", null)", accepted.length === 0, JSON.stringify(accepted));
}
{
  const cloud = cloudOf(GAME.map(script));
  cloud.scripts[1] = { ...cloud.scripts[1], hash: cloud.scripts[1].hash + 1 };
  const r = diff(cloud);
  check("a hash mismatch -> DIFFERENT, CHANGED with both signatures", r.verdict === "DIFFERENT" && r.counts.changed === 1 && r.changed[0].path === "ServerScriptService.Main"
    && r.changed[0].mirror.hash === 3163133240 && r.changed[0].cloud.hash === 3163133241 && r.counts.matched === 3, counts(r));
}
{
  const cloud = cloudOf(GAME.map(script));
  cloud.scripts[0] = { ...cloud.scripts[0], bytes: cloud.scripts[0].bytes + 1 };
  const r = diff(cloud);
  check("the same hash with another byte count -> DIFFERENT (CHANGED)", r.verdict === "DIFFERENT" && r.counts.changed === 1, counts(r));
}
for (const [label, p, change, field, want] of [
  ["a mirrored Script disabled after the mirror", "ServerScriptService.Main", { enabled: false }, "enabled", [true, false]],
  ["a mirrored LocalScript disabled after the mirror", "StarterGui.ShipHud.HudController", { enabled: false }, "enabled", [true, false]],
  ["a mirrored Script moved to RunContext Server", "ServerScriptService.Main", { runContext: "Server" }, "runContext", ["Legacy", "Server"]],
  ["a mirrored LocalScript moved to RunContext Client", "StarterPlayer.StarterPlayerScripts.DeckFollow", { runContext: "Client" }, "runContext", ["Legacy", "Client"]],
]) {
  const r = diff(cloudOf(withCopy(GAME.map(script), p, change)));
  const a = r.changed[0]?.attrs?.[0];
  check(`${label} (same bytes and hash) -> DIFFERENT, CHANGED ${field}`, r.verdict === "DIFFERENT" && r.counts.changed === 1 && r.changed[0].path === p
    && a?.field === field && a.mirror === want[0] && a.cloud === want[1], JSON.stringify(r.changed));
}
{
  const manifest = manifestOf();
  Object.values(manifest.files).find((f) => f.path === "ServerScriptService.Main").enabled = false;
  const r = diff(cloudOf(GAME.map(script)), { manifest });
  check("a Script mirrored disabled and enabled in the cloud -> DIFFERENT (CHANGED enabled false -> true)", r.verdict === "DIFFERENT" && r.changed[0]?.attrs?.[0]?.mirror === false, JSON.stringify(r.changed));
}
{
  const bare = GAME.map(script).map(({ runContext, enabled, ...rest }) => rest);
  const r = diff(cloudOf(bare));
  check("runContext/enabled not recorded in the cloud (a fingerprint from before them) -> UNREADABLE, one per Script/LocalScript",
    r.verdict === "UNREADABLE" && r.exitCode === 3 && r.counts.unreadable === 3 && r.unreadable.every((u) => u.side === "cloud" && u.what === "runContext, enabled"), JSON.stringify(r.unreadable));
  const nulls = manifestOf();
  for (const f of Object.values(nulls.files)) { f.runContext = null; f.enabled = null; }
  const off = diff(cloudOf(bare), { manifest: nulls });
  check("  and with nothing recorded in the manifest either -> UNREADABLE (side mirror), never IDENTICAL",
    off.verdict === "UNREADABLE" && off.counts.unreadable === 3 && off.unreadable.every((u) => u.side === "mirror" && u.what === "runContext, enabled"), JSON.stringify(off.unreadable));
}
{
  // A mirror written by dump-scripts.luau before its fix: a disabled Script's enabled became nil.
  const manifest = manifestOf();
  Object.values(manifest.files).find((f) => f.path === "ServerScriptService.Main").enabled = null;
  const r = diff(cloudOf(withCopy(GAME.map(script), "ServerScriptService.Main", { enabled: false })), { manifest });
  check("Main's enabled null in the manifest, Main disabled in the cloud -> UNREADABLE (side mirror, enabled), never IDENTICAL",
    r.verdict === "UNREADABLE" && r.exitCode === 3 && r.counts.unreadable === 1 && r.unreadable[0].side === "mirror" && r.unreadable[0].what === "enabled"
      && r.unreadable[0].cloud?.enabled === false && r.counts.matched === 3, JSON.stringify(r.unreadable));
  const lines = summaryLines(r);
  check("  reported as `UNREADABLE  ServerScriptService.Main (Script): enabled not recorded in the mirror`",
    lines.includes("  UNREADABLE  ServerScriptService.Main (Script): enabled not recorded in the mirror"), lines.join("\n"));
  const none = manifestOf();
  for (const f of Object.values(none.files)) { delete f.runContext; delete f.enabled; }
  const flipped = GAME.map(script).map((s) => (s.class === "ModuleScript" ? s : { ...s, runContext: "Client", enabled: false }));
  const all = diff(cloudOf(flipped), { manifest: none });
  check("  a manifest with no runContext/enabled at all, every game Script flipped to Client/disabled in the cloud -> UNREADABLE x3, never IDENTICAL",
    all.verdict === "UNREADABLE" && all.counts.unreadable === 3 && all.counts.matched === 1, counts(all));
  const moduleOnly = diff(cloudOf(GAME.map(script)), { manifest: none });
  check("  control: ModuleScripts never carry them, so Balance still matches", moduleOnly.matched.includes("ReplicatedStorage.Shared.Config.Balance"), JSON.stringify(moduleOnly.matched));
}
{
  const r = diff(cloudOf(GAME.slice(0, 3).map(script)));
  check("a mirrored script missing from the cloud -> DIFFERENT, MISSING", r.verdict === "DIFFERENT" && r.counts.missing === 1
    && r.missing[0].path === "StarterPlayer.StarterPlayerScripts.DeckFollow" && r.missing[0].class === "LocalScript", counts(r));
}
{
  const r = diff(cloudOf([...V39_DEFAULTS]));
  check("a cloud place holding only engine defaults -> DIFFERENT, all four MISSING", r.verdict === "DIFFERENT" && r.counts.missing === 4 && r.counts.engineDefault === 53, counts(r));
}
{
  const cloud = cloudOf(GAME.map(script));
  cloud.scripts[1] = { ...cloud.scripts[1], class: "LocalScript" };
  const r = diff(cloud);
  check("a class mismatch -> DIFFERENT, CLASS with both classes", r.verdict === "DIFFERENT" && r.counts.classMismatch === 1
    && r.classMismatch[0].mirror.class === "Script" && r.classMismatch[0].cloud.class === "LocalScript", counts(r));
}
{
  const cloud = cloudOf(GAME.map(script));
  cloud.scripts[1] = { path: cloud.scripts[1].path, class: "Script", sourceReadable: false };
  const r = diff(cloud);
  check("a mirrored script whose Source the cloud cannot read -> UNREADABLE (exit 3)", r.verdict === "UNREADABLE" && r.exitCode === 3
    && r.counts.unreadable === 1 && r.unreadable[0].side === "cloud" && r.unreadable[0].what === "Source" && r.counts.matched === 3, counts(r));
}
{
  const cloud = cloudOf(GAME.slice(0, 3).map(script));
  cloud.scripts[1] = { path: cloud.scripts[1].path, class: "Script", sourceReadable: false };
  const r = diff(cloud);
  check("unreadable AND missing -> DIFFERENT wins over UNREADABLE", r.verdict === "DIFFERENT" && r.exitCode === 2 && r.counts.unreadable === 1 && r.counts.missing === 1, counts(r));
}
{
  const unreadable = cloudOf(withCopy(V39(), "ServerScriptService.Main", { sourceReadable: false, bytes: undefined, hash: undefined }));
  unreadable.scripts = withCopy(unreadable.scripts, "StarterPlayer.PlayerModule.ControlModule", { hash: 7 });
  const r = diff(unreadable);
  check("an engine copy changed AND a mirrored Source unreadable -> ENGINE_CHANGED wins over UNREADABLE", r.verdict === "ENGINE_CHANGED" && r.counts.unreadable === 1 && r.counts.engineChanged === 1, counts(r));
  const plus = diff(cloudOf([...withCopy(V39(), "StarterPlayer.PlayerModule.ControlModule", { hash: 7 }), { path: "ServerScriptService.Backdoor", class: "Script", sourceReadable: true, bytes: 1, hash: 1 }]));
  check("  an engine copy changed AND an UNEXPECTED script -> DIFFERENT wins over ENGINE_CHANGED", plus.verdict === "DIFFERENT" && plus.counts.engineChanged === 1 && plus.counts.unexpected === 1, counts(plus));
}
{
  const manifest = manifestOf(GAME, { unreadable: ["ServerScriptService.Legacy"] });
  const r = diff(cloudOf([...GAME.map(script), { path: "ServerScriptService.Legacy", class: "Script", sourceReadable: true, bytes: 3, hash: 3 }]), { manifest });
  check("a script Studio could not read (manifest `unreadable`) -> UNREADABLE, side mirror", r.verdict === "UNREADABLE" && r.unreadable[0]?.side === "mirror", counts(r));
  const gone = diff(cloudOf(GAME.map(script)), { manifest });
  check("  and absent from the cloud -> DIFFERENT (MISSING)", gone.verdict === "DIFFERENT" && gone.counts.missing === 1, counts(gone));
}
{
  const r = diff(cloudOf(GAME.map(script), { world: { ...clone(FIELDS.world), agentHelpers: true } }));
  check("world.agentHelpers true in the cloud -> DIFFERENT", r.verdict === "DIFFERENT" && r.agentHelpers === true, counts(r));
  const s = diff(cloudOf([...GAME.map(script), { path: "ServerStorage.AgentHelpers.GameStateBridge", class: "ModuleScript", sourceReadable: true, bytes: 1, hash: 1 }]));
  check("an AgentHelpers script in the cloud -> DIFFERENT, UNEXPECTED and agentHelpers", s.verdict === "DIFFERENT" && s.agentHelpers === true && s.counts.unexpected === 1, counts(s));
}
{
  const dup = { ...script(GAME[1]), hash: 1 };
  const r = diff(cloudOf([...GAME.map(script), dup]));
  check("two cloud scripts at one mirrored path (duplicate sibling names): one matched, the other UNEXPECTED",
    r.verdict === "DIFFERENT" && r.counts.matched === 4 && r.counts.unexpected === 1 && r.unexpected[0].hash === 1, counts(r));
  const first = diff(cloudOf([dup, ...GAME.map(script)]));
  check("  whichever comes first: the matching one is taken for the mirror", first.counts.matched === 4 && first.counts.changed === 0 && first.counts.unexpected === 1, counts(first));
  const disabledTwin = { ...script(GAME[1]), enabled: false };
  const twins = diff(cloudOf([disabledTwin, ...GAME.map(script)]));
  check("  a disabled twin with the same Source first: the clean one is matched, the twin UNEXPECTED", twins.counts.matched === 4 && twins.counts.changed === 0 && twins.counts.unexpected === 1, counts(twins));
}
{
  const r = compareScripts(manifestScripts(manifestOf()), [...GAME.map(script)].reverse());
  check("compareScripts output is sorted and independent of order", JSON.stringify(r.matched) === JSON.stringify(GAME.map((g) => g[0]).sort()) && r.extras.length === 0, JSON.stringify(r.matched));
}

// --- --studio -------------------------------------------------------------------------------
console.log("\n--studio: the Studio scripts against the mirror (no allowlist), then every other field");
{
  const cloud = cloudOf();
  const r = diff(cloud, { studio: studioOf() });
  check("the same scripts and fields -> IDENTICAL; meta.placeVersion 5 -> 39 is an expected difference, not a finding; the cloud's probe record is not a field",
    r.verdict === "IDENTICAL" && r.fields.compared === true && r.fields.differences.length === 0 && r.counts.studio.matched === 4
      && JSON.stringify(r.fields.expected) === JSON.stringify([{ field: "meta.placeVersion", studio: 5, cloud: 39 }]), JSON.stringify(r.fields));
  check("  the Studio-editor tags were ignored and are listed",
    JSON.stringify(r.fields.ignoredTags) === JSON.stringify(["TagEditorTagContainer", "data-testid=--studio-foundation--stylesheet-wrapper", "data-testid=highlightsToggleCheckboxParent", "gui-object-defaults", "size-full"].sort()), JSON.stringify(r.fields.ignoredTags));
  check("isEditorTag: the four editor forms yes, game tags no",
    ["gui-object-defaults", "size-full", "TagEditorTagContainer", "data-testid=x"].every(isEditorTag) && !["Buoy", "Goal", "data-test", "testid=x"].some(isEditorTag));
}
for (const [label, scripts, want] of [
  ["a script added in Studio after the mirror", [...GAME.map(script), { path: "ServerScriptService.Drift", class: "Script", sourceReadable: true, bytes: 1, hash: 1, runContext: "Legacy", enabled: true }], "unexpected"],
  ["an engine-default path in Studio (Edit holds none; nothing is allowed there)", [...GAME.map(script), { path: "StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", class: "LocalScript", sourceReadable: true, bytes: 13029, hash: 3741230837, runContext: "Legacy", enabled: true }], "unexpected"],
  ["AgentHelpers still in Studio", [...GAME.map(script), { path: "ServerStorage.AgentHelpers.GameStateBridge", class: "ModuleScript", sourceReadable: true, bytes: 1, hash: 1 }], "unexpected"],
  ["a script edited in Studio after the mirror", withCopy(GAME.map(script), "ServerScriptService.Main", { hash: 5 }), "changed"],
  ["a script disabled in Studio after the mirror", withCopy(GAME.map(script), "ServerScriptService.Main", { enabled: false }), "changed"],
  ["a script deleted in Studio after the mirror", GAME.slice(1).map(script), "missing"],
  ["a script's class changed in Studio", withCopy(GAME.map(script), "ServerScriptService.Main", { class: "ModuleScript" }), "classMismatch"],
]) {
  const r = diff(cloudOf(), { studio: studioOf({ scripts }) });
  const lines = summaryLines(r);
  check(`--studio, ${label} -> DIFFERENT, a STUDIO line`, r.verdict === "DIFFERENT" && r.counts.studio[want] === 1 && r.studioScripts[want].length === 1
    && lines.some((l) => l.startsWith("  STUDIO ")) && r.counts.matched === 4, `${JSON.stringify(r.counts.studio)}\n${lines.join("\n")}`);
}
{
  const bare = GAME.map(script).map(({ runContext, enabled, ...rest }) => rest);
  const r = diff(cloudOf(), { studio: studioOf({ scripts: bare }) });
  check("--studio, a Studio fingerprint from before runContext/enabled -> UNREADABLE (studio side)", r.verdict === "UNREADABLE" && r.counts.studio.unreadable === 3
    && r.studioScripts.unreadable.every((u) => u.side === "studio"), JSON.stringify(r.counts.studio));
}
{
  const cloud = cloudOf(GAME.map(script), { meta: { name: "Game", placeId: TEST_P, gameId: TEST_U, placeVersion: 13 } });
  const r = compareFields(studioOf(), cloud);
  check("compareFields: all four meta fields differ -> expected only, no difference", r.expected.length === 4 && r.differences.length === 0, JSON.stringify(r));
}
{
  const studio = studioOf({ world: { ...clone(FIELDS.world), zones: {} }, tags: {} });
  const cloud = cloudOf(GAME.map(script), { world: { ...clone(FIELDS.world), zones: [] }, tags: [] });
  const r = diff(cloud, { studio });
  check("Luau's JSONEncode: an empty table written as [] equals {} (zones, tags)", r.verdict === "IDENTICAL" && r.fields.differences.length === 0, JSON.stringify(r.fields.differences));
}
{
  const cloud = cloudOf(GAME.map(script), { tags: { ...FIELDS.tags, "gui-object-defaults": 9, "data-testid=cloud-only": 1 } });
  const r = diff(cloud, { studio: studioOf() });
  check("editor tags only on the cloud side are ignored too", r.verdict === "IDENTICAL", JSON.stringify(r.fields.differences));
}
{
  const read = { authorityMode: "Server", unreadable: ["playerScriptsUseInputActionSystem", "createDefaultPlayerModule"] };
  const oneSide = diff(cloudOf(GAME.map(script), { engineFlags: read }), { studio: studioOf() });
  check("engineFlags: a flag only one side could read is not a difference", oneSide.verdict === "IDENTICAL" && oneSide.fields.differences.length === 0, JSON.stringify(oneSide.fields.differences));
  const both = diff(cloudOf(GAME.map(script), { engineFlags: read }), { studio: studioOf({ engineFlags: { authorityMode: "Automatic", unreadable: [] } }) });
  check("engineFlags: a flag both sides read and disagree on -> DIFFERENT, FIELD engineFlags.authorityMode",
    both.verdict === "DIFFERENT" && both.fields.differences.length === 1 && both.fields.differences[0].field === "engineFlags.authorityMode", JSON.stringify(both.fields.differences));
}
for (const [label, over, field] of [
  ["the workspace part count", { world: { ...clone(FIELDS.world), workspaceParts: 150 } }, "world.workspaceParts"],
  ["a zone's part count", { world: { ...clone(FIELDS.world), zones: { ...FIELDS.world.zones, Shore: 29 } } }, "world.zones.Shore"],
  ["the spawn list", { world: { ...clone(FIELDS.world), spawns: [] } }, "world.spawns"],
  ["the sloop part count", { world: { ...clone(FIELDS.world), sloopParts: -1 } }, "world.sloopParts"],
  ["a game tag's count", { tags: { ...FIELDS.tags, Buoy: 7 } }, "tags.Buoy"],
  ["a game tag gone", { tags: Object.fromEntries(Object.entries(FIELDS.tags).filter(([t]) => t !== "Berth")) }, "tags.Berth"],
  ["the helm seat", { helmSeat: "missing" }, "helmSeat"],
  ["a helm seat property", { helmSeat: { ...FIELDS.helmSeat, canCollide: true } }, "helmSeat.canCollide"],
  ["a collision rule", { collision: { ...clone(FIELDS.collision), charactersShips: true } }, "collision.charactersShips"],
  ["the remotes", { remotes: FIELDS.remotes.slice(0, 2) }, "remotes"],
  ["a UI position", { ui: { ...FIELDS.ui, returnButtonPosition: "missing" } }, "ui.returnButtonPosition"],
  ["the lighting", { lighting: { ...FIELDS.lighting, atmosphereDensity: "none" } }, "lighting.atmosphereDensity"],
  ["the voxel kit flag", { world: { ...clone(FIELDS.world), voxelKit: true } }, "world.voxelKit"],
  ["a field the Studio run lacks", { extraField: 1 }, "extraField"],
  ["a meta field that is not expected to differ", { meta: { name: "HOLD FAST", placeId: HF_P, gameId: HF_U, placeVersion: 39, scriptScope: "game" } }, "meta.scriptScope"],
]) {
  const r = diff(cloudOf(GAME.map(script), over), { studio: studioOf() });
  const d = r.fields.differences ?? [];
  check(`${label} differs -> DIFFERENT, FIELD ${field}`, r.verdict === "DIFFERENT" && d.length === 1 && d[0].field === field, JSON.stringify(d));
}
{
  const r = diff(cloudOf(GAME.map(script), { tags: { ...FIELDS.tags, Buoy: 7 } }));
  check("without --studio no field and no Studio script is compared (IDENTICAL), and the report says so",
    r.verdict === "IDENTICAL" && r.fields.compared === false && r.counts.fieldDifferences === null && r.counts.studio === null && r.studioScripts === null, JSON.stringify(r.fields));
}
{
  const r = compareFields(studioOf({ scripts: [] }), cloudOf());
  check("compareFields leaves the scripts to compareScripts (no scripts.* field)", !r.differences.some((d) => d.field.startsWith("scripts")));
}

// --- parsing --------------------------------------------------------------------------------
console.log("\ninputs");
{
  const doc = cloudOf();
  const plain = parseFingerprint(JSON.stringify(doc));
  const twice = parseFingerprint(JSON.stringify(JSON.stringify(doc)));
  const bom = parseFingerprint(`\uFEFF${JSON.stringify(doc)}`);
  check("a fingerprint parses as an object, as the double-encoded string execute_luau returns, and with a BOM",
    JSON.stringify(plain) === JSON.stringify(doc) && JSON.stringify(twice) === JSON.stringify(doc) && JSON.stringify(bom) === JSON.stringify(doc));
  check("an empty scripts table (JSONEncode writes [] for it) parses", parseFingerprint(JSON.stringify({ meta: {}, scripts: [] })).scripts.length === 0);
}
const MARKER = "SECRET-MARKER-9f3";
for (const [label, text, frag] of [
  ["not JSON", `{ ${MARKER}`, "not JSON"],
  ["a JSON string that is not JSON inside", JSON.stringify(`{ ${MARKER}`), "not JSON inside"],
  ["an array", JSON.stringify([MARKER]), "not a fingerprint object"],
  ["no meta", JSON.stringify({ scripts: [], note: MARKER }), "no meta object"],
  ["no scripts", JSON.stringify({ meta: { name: MARKER } }), "no scripts array"],
  ["a readable script without a hash", JSON.stringify({ meta: {}, scripts: [{ path: MARKER, class: "Script", sourceReadable: true, bytes: 1 }] }), "scripts[0] is not"],
  ["a script without sourceReadable", JSON.stringify({ meta: {}, scripts: [{ path: MARKER, class: "Script" }] }), "scripts[0] is not"],
  ["a runContext that is not a string", JSON.stringify({ meta: {}, scripts: [{ path: MARKER, class: "Script", sourceReadable: false, runContext: 1 }] }), "scripts[0] is not"],
  ["an enabled that is not a boolean", JSON.stringify({ meta: {}, scripts: [{ path: MARKER, class: "Script", sourceReadable: false, enabled: "yes" }] }), "scripts[0] is not"],
  ["engineFlags that are not an object", JSON.stringify({ meta: {}, scripts: [], engineFlags: MARKER }), "engineFlags is not an object"],
]) {
  let err = null;
  try { parseFingerprint(text, "--fingerprint"); } catch (e) { err = e; }
  check(`parseFingerprint refuses ${label}, never quoting the text`, err !== null && err.message.startsWith("--fingerprint: ") && err.message.includes(frag) && !err.message.includes(MARKER), err?.message ?? "(accepted)");
}
for (const [label, manifest, frag] of [
  ["an incomplete mirror", manifestOf(GAME, { complete: false, count: 3 }), "incomplete (3/4 scripts)"],
  ["another format", { ...manifestOf(), format: "something/2" }, "not a t-interactive-mirror/1 manifest"],
  ["no files", { ...manifestOf(), files: undefined }, "not a t-interactive-mirror/1 manifest"],
  ["an empty mirror", manifestOf([]), "records no scripts"],
  ["an entry without a hash", (() => { const m = manifestOf(); Object.values(m.files)[0].hash = undefined; return m; })(), "without path, className, bytes and hash"],
  ["an entry whose enabled is not a boolean", (() => { const m = manifestOf(); Object.values(m.files)[1].enabled = "true"; return m; })(), "enabled is not a boolean"],
]) {
  let err = null;
  try { stageDiff({ cloud: cloudOf(), manifest, version: 39 }); } catch (e) { err = e; }
  check(`stageDiff refuses ${label}`, err !== null && err.message.includes(frag), err?.message ?? "(accepted)");
}

// --- summary ----------------------------------------------------------------------------------
console.log("\nsummary lines");
{
  const r = diff(cloudOf([...GAME.map(script), ...V39_DEFAULTS]));
  const lines = summaryLines(r, "C:/x/report.json");
  check("IDENTICAL: one summary line (the probed version and pair), the layout and its expectation, then the engine defaults it allowed",
    lines[0] === 'STAGE DIFF IDENTICAL — cloud place version 39 (57 script(s)) vs mirror of "HOLD FAST" (4 script(s)): 4 matched, 0 missing, 0 changed, 0 class mismatch, 0 unreadable; '
      + "cloud extras: 53 engine default(s), 0 engine changed, 0 engine unreadable, 0 unexpected; engine layout as expected; studio scripts: not compared (no --studio); "
      + `fields: not compared (no --studio); agentHelpers false; provenance: probe --fingerprint --version 39 of ${HF_U}/${HF_P} -> C:/x/report.json`
      && lines.includes("  engine layout: StarterPlayer (inferred: the only layout present; flags not recorded); expected StarterPlayer (v38, v39, v132, v196r, v210)")
      && lines.includes("  engine defaults (allowed, known Source and attributes): StarterPlayer.PlayerModule 51, StarterPlayer.StarterPlayerScripts.RbxCharacterSounds 2"), lines.join("\n"));
}
{
  const cloud = cloudOf([...withCopy(GAME.slice(1).map(script), "StarterGui.ShipHud.HudController", { enabled: false }), { path: "ServerScriptService.Backdoor", class: "Script", sourceReadable: true, bytes: 12, hash: 5 }],
    { world: { ...clone(FIELDS.world), workspaceParts: 1 } }, { withEngine: false });
  cloud.scripts[0] = { ...cloud.scripts[0], hash: 1 };
  cloud.scripts.push(...withCopy(V39_DEFAULTS, "StarterPlayer.PlayerModule.InputSetup", { hash: 2 }));
  const lines = summaryLines(diff(cloud, { studio: studioOf({ scripts: [...GAME.map(script), { path: "ServerScriptService.Drift", class: "Script", sourceReadable: true, bytes: 3, hash: 3 }] }) }));
  const has = (s) => lines.some((l) => l.startsWith(s));
  check("DIFFERENT: one line per finding (MISSING, CHANGED, UNEXPECTED, ENGINE CHANGED, STUDIO, FIELD) and the expected meta",
    lines[0].startsWith("STAGE DIFF DIFFERENT — ") && has("  MISSING     ReplicatedStorage.Shared.Config.Balance (ModuleScript)")
      && has("  CHANGED     ServerScriptService.Main (Script): mirror 6612B/3163133240, cloud 6612B/1")
      && has("  CHANGED     StarterGui.ShipHud.HudController (LocalScript): enabled mirror true, cloud false")
      && has("  UNEXPECTED  ServerScriptService.Backdoor (Script, 12B): not in the mirror and not an engine default")
      && has("  ENGINE CHANGED  StarterPlayer.PlayerModule.InputSetup (Script): cloud 10333B/2, known 10333B/4066865727 Server/enabled (v38, v39)")
      && has("  STUDIO UNEXPECTED  ServerScriptService.Drift (Script, 3B): in Studio, not in the mirror")
      && has("  FIELD       world.workspaceParts: studio 156, cloud 1") && has("  expected to differ: meta.placeVersion 5 -> 39"), lines.join("\n"));
  const attr = summaryLines(diff(cloudOf(withCopy(V39(), "StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityServer", { enabled: true }))));
  check("ENGINE CHANGED on attributes: `enabled engine false, cloud true`",
    attr.includes("  ENGINE CHANGED  StarterPlayer.PlayerModule.ServerAuthority.ServerAuthorityServer (Script): enabled engine false, cloud true"), attr.join("\n"));
  const prov = summaryLines(diff(cloudOf(), { version: 40 }));
  check("PROVENANCE: the summary names the problem count and --version, one line per problem",
    prov[0].startsWith("STAGE DIFF DIFFERENT — cloud place version 39") && prov[0].includes("provenance: 2 problem(s), --version 40")
      && prov.includes("  PROVENANCE  probed at version 39; asked for 40") && prov.includes("  PROVENANCE  the fingerprint's meta.placeVersion is 39; asked for 40"), prov.join("\n"));
}

// --- CLI --------------------------------------------------------------------------------------
console.log("\nforeman stage-diff (CLI): no network, no key, exit 0/2/3/4, a JSON report");
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "stage-diff-"));
const scratchRoots = [];
// fetch throws and says so; any read of a file named like the key says so.
const PRELOAD = `(${(() => {
  const fsm = process.getBuiltinModule("node:fs");
  const read = fsm.readFileSync;
  fsm.readFileSync = function (p, ...rest) {
    if (/openapi-key/i.test(String(p))) process.stderr.write("KEY_READ\n");
    return read.call(this, p, ...rest);
  };
  globalThis.fetch = async (u) => { process.stderr.write(`FETCH_CALLED ${u}\n`); throw new Error("offline"); };
}).toString()})();`;
const env = { ...process.env };
delete env.ROBLOX_OPENCLOUD_KEY;
delete env.ROBLOX_OPENCLOUD_KEY_FILE;
/** foreman.mjs (or a scratch copy) with the preload; `raw` skips the no-network/no-key-read check. */
function run(script, args, { raw = false, env: extra = {} } = {}) {
  const r = spawnSync(process.execPath, ["--import", `data:text/javascript,${encodeURIComponent(PRELOAD)}`, script, "stage-diff", ...args], { encoding: "utf8", env: { ...env, ...extra }, timeout: 60000 });
  if (!raw && /FETCH_CALLED|KEY_READ/.test(r.stderr)) check(`stage-diff ${args.join(" ").slice(0, 60)}: no network, no key read`, false, r.stderr);
  return r;
}
const foreman = (args) => run(FOREMAN, args);
const write = (name, value) => { const p = path.join(tmp, name); fs.writeFileSync(p, typeof value === "string" ? value : JSON.stringify(value, null, 2)); return p; };
const why = (r) => `status=${r.status}\n${r.stdout}${r.stderr}`.slice(0, 1500);
const V = ["--version", "39"];
/** Remove the one line of `src` holding `fragment` (a guard), or return `src` unchanged when it is not exactly one line. */
const dropLine = (src, fragment) => {
  const lines = src.split("\n");
  const hits = lines.filter((l) => l.includes(fragment));
  return hits.length === 1 ? lines.filter((l) => !l.includes(fragment)).join("\n") : src;
};
/** A scratch copy: <root>/T-Interactive/pipeline (lib, luau, foreman.mjs through `mutate`), a dummy key in
 * <root>/T-Interactive/.secrets and a stand-in committed manifest; the real repo is never touched. */
function scratchCopy(mutate = (s) => s) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), "stage-diff-scratch-"));
  scratchRoots.push(root);
  const pipe = path.join(root, "T-Interactive", "pipeline");
  fs.mkdirSync(pipe, { recursive: true });
  fs.cpSync(path.join(PIPELINE, "lib"), path.join(pipe, "lib"), { recursive: true });
  fs.cpSync(path.join(PIPELINE, "luau"), path.join(pipe, "luau"), { recursive: true });
  const src = fs.readFileSync(FOREMAN, "utf8");
  const mutated = mutate(src);
  fs.writeFileSync(path.join(pipe, "foreman.mjs"), mutated);
  const secrets = path.join(root, "T-Interactive", ".secrets");
  fs.mkdirSync(secrets);
  const key = path.join(secrets, "openapi-key");
  fs.writeFileSync(key, "dummy-scratch-key-not-real\n");
  const committed = path.join(root, "gamemaster", "src-mirror", ".mirror-manifest.json");
  fs.mkdirSync(path.dirname(committed), { recursive: true });
  fs.writeFileSync(committed, JSON.stringify(manifestOf(), null, 2));
  return { root, pipe, secrets, key, committed, script: path.join(pipe, "foreman.mjs"), applied: mutated !== src };
}
const canSymlink = (() => {
  const probeTarget = path.join(tmp, "symlink-probe-target.json");
  fs.writeFileSync(probeTarget, "{}");
  try { fs.symlinkSync(probeTarget, path.join(tmp, "symlink-probe.json"), "file"); return true; } catch { return false; }
})();
const bytesOf = (p) => (fs.existsSync(p) ? fs.readFileSync(p) : null);
const sameBytes = (a, b) => a !== null && b !== null && Buffer.compare(a, b) === 0;
/** The SMB loopback aliases of a local drive path: \\localhost\C$\..., \\127.0.0.1\C$\..., \\?\UNC\localhost\C$\... */
const uncForms = (p) => {
  const m = /^([A-Za-z]):\\(.*)$/.exec(p);
  return m ? [`\\\\localhost\\${m[1]}$\\${m[2]}`, `\\\\127.0.0.1\\${m[1]}$\\${m[2]}`, `\\\\?\\UNC\\localhost\\${m[1]}$\\${m[2]}`] : [];
};
const uncOk = process.platform === "win32" && fs.existsSync("\\\\localhost\\C$\\") && uncForms(tmp).length === 3 && uncForms(tmp).every((u) => fs.existsSync(u));
const UNC_OUT = "the output must be on a local drive (no UNC or device path)";
try {
  const manifest = write("manifest.json", manifestOf());
  {
    // Saved the way execute_luau hands it back: the JSON string, double-encoded.
    const cloud = write("cloud-identical.json", JSON.stringify(JSON.stringify(cloudOf())));
    const r = foreman(["--fingerprint", cloud, "--manifest", manifest, ...V]);
    const out = path.join(tmp, "cloud-identical.stage-diff.json");
    const rep = fs.existsSync(out) ? JSON.parse(fs.readFileSync(out, "utf8")) : null;
    check("IDENTICAL -> exit 0; the report lands beside the fingerprint as <name>.stage-diff.json and records --version",
      r.status === 0 && r.stdout.startsWith("STAGE DIFF IDENTICAL — cloud place version 39 (57 script(s))") && rep?.verdict === "IDENTICAL"
        && rep.exitCode === 0 && rep.counts.engineDefault === 53 && rep.inputs.manifest === manifest && rep.inputs.version === 39 && rep.version === 39 && typeof rep.at === "string", why(r));
  }
  {
    const cloud = write("cloud-different.json", cloudOf(GAME.slice(0, 3).map(script)));
    const out = path.join(tmp, "reports", "custom.json");
    const r = foreman(["--fingerprint", cloud, "--manifest", manifest, "--out", out, ...V]);
    const rep = fs.existsSync(out) ? JSON.parse(fs.readFileSync(out, "utf8")) : null;
    check("DIFFERENT -> exit 2; --out honoured (folder created); the missing script is named",
      r.status === 2 && r.stdout.includes("  MISSING     StarterPlayer.StarterPlayerScripts.DeckFollow (LocalScript)") && rep?.verdict === "DIFFERENT"
        && rep.missing[0].path === "StarterPlayer.StarterPlayerScripts.DeckFollow", why(r));
  }
  {
    const doc = cloudOf(GAME.map(script));
    doc.scripts[0] = { path: doc.scripts[0].path, class: doc.scripts[0].class, sourceReadable: false };
    const r = foreman(["--fingerprint", write("cloud-unreadable.json", doc), "--manifest", manifest, ...V]);
    check("UNREADABLE -> exit 3", r.status === 3 && r.stdout.startsWith("STAGE DIFF UNREADABLE") && r.stdout.includes("  UNREADABLE  ReplicatedStorage.Shared.Config.Balance"), why(r));
  }
  {
    const doc = cloudOf(withCopy([...GAME.map(script), ...V39_DEFAULTS], "StarterPlayer.StarterPlayerScripts.RbxCharacterSounds", { bytes: 13034, hash: 1 }));
    const out = path.join(tmp, "cloud-engine.stage-diff.json");
    const r = foreman(["--fingerprint", write("cloud-engine.json", doc), "--manifest", manifest, ...V]);
    const rep = fs.existsSync(out) ? JSON.parse(fs.readFileSync(out, "utf8")) : null;
    check("ENGINE_CHANGED -> exit 4, the changed engine copy and its known Source named",
      r.status === 4 && r.stdout.startsWith("STAGE DIFF ENGINE_CHANGED") && r.stdout.includes("  ENGINE CHANGED  StarterPlayer.StarterPlayerScripts.RbxCharacterSounds (LocalScript): cloud 13034B/1, known 13029B/3741230837 Legacy/enabled (v13, v38, v39)")
        && rep?.verdict === "ENGINE_CHANGED" && rep.engineChanged.length === 1, why(r));
  }
  {
    const studio = write("studio.json", JSON.stringify(JSON.stringify(studioOf())));
    const same = foreman(["--fingerprint", write("cloud-fields-same.json", cloudOf()), "--manifest", manifest, "--studio", studio, ...V]);
    check("--studio, same scripts and fields -> exit 0, both compared", same.status === 0 && same.stdout.includes("fields: 0 difference(s)")
      && same.stdout.includes("studio scripts: 4 matched, 0 differing, 0 unreadable"), why(same));
    const other = foreman(["--fingerprint", write("cloud-fields-other.json", cloudOf(GAME.map(script), { world: { ...clone(FIELDS.world), workspaceParts: 0 } })), "--manifest", manifest, "--studio", studio, ...V]);
    check("--studio, the cloud world is empty -> exit 2, FIELD world.workspaceParts", other.status === 2 && other.stdout.includes("  FIELD       world.workspaceParts: studio 156, cloud 0"), why(other));
    const drift = write("studio-drift.json", studioOf({ scripts: withCopy(GAME.map(script), "ServerScriptService.Main", { bytes: 7000, hash: 8 }) }));
    const drifted = foreman(["--fingerprint", write("cloud-fields-drift.json", cloudOf()), "--manifest", manifest, "--studio", drift, ...V]);
    check("--studio, a script edited in Studio after the mirror -> exit 2, STUDIO CHANGED", drifted.status === 2
      && drifted.stdout.includes("  STUDIO CHANGED     ServerScriptService.Main (Script): mirror 6612B/3163133240, studio 7000B/8"), why(drifted));
    // The first review's reproduction: a Studio fingerprint with the real v38 meta passed as the cloud one.
    const studioV38 = write("studio-as-cloud.json", JSON.stringify(JSON.stringify(studioOf({ meta: { name: "HOLD FAST", placeId: HF_P, gameId: HF_U, placeVersion: 38 } }))));
    const asCloud = foreman(["--fingerprint", studioV38, "--manifest", manifest, "--version", "38"]);
    check("a Studio fingerprint (meta = the stage pair at v38) passed as --fingerprint -> exit 2, PROVENANCE, never IDENTICAL",
      asCloud.status === 2 && asCloud.stdout.includes("  PROVENANCE  the fingerprint has no probe record"), why(asCloud));
    const asBoth = foreman(["--fingerprint", studioV38, "--manifest", manifest, "--studio", studioV38, "--version", "38", "--out", path.join(tmp, "as-both.json")]);
    check("  the same file as --fingerprint and --studio -> exit 2", asBoth.status === 2 && asBoth.stdout.includes("  PROVENANCE  "), why(asBoth));
    const v99 = foreman(["--fingerprint", write("cloud-v39.json", cloudOf()), "--manifest", manifest, "--version", "99"]);
    check("--version 99 against a v39 probe file -> exit 2, PROVENANCE (probed at 39, meta 39)", v99.status === 2 && v99.stdout.includes("  PROVENANCE  probed at version 39; asked for 99"), why(v99));
    const unpinned = foreman(["--fingerprint", write("cloud-unpinned.json", cloudOf(undefined, { probe: probeOf(HF_U, HF_P, null) })), "--manifest", manifest, ...V]);
    check("an unpinned probe file -> exit 2, PROVENANCE", unpinned.status === 2 && unpinned.stdout.includes("  PROVENANCE  probed without --version"), why(unpinned));
  }
  {
    // No --manifest: the working tree's gamemaster/src-mirror manifest is the default.
    const real = JSON.parse(fs.readFileSync(REPO_MANIFEST, "utf8"));
    const scripts = Object.values(real.files).map((f) => ({
      path: f.path, class: f.className, sourceReadable: true, bytes: f.bytes, hash: f.hash,
      ...(f.runContext !== null && f.runContext !== undefined ? { runContext: f.runContext } : {}), ...(typeof f.enabled === "boolean" ? { enabled: f.enabled } : {}),
    }));
    const r = foreman(["--fingerprint", write("cloud-repo.json", cloudOf([...scripts, ...V39_DEFAULTS])), ...V]);
    check(`no --manifest -> the gamemaster/src-mirror manifest (${scripts.length} scripts) is used`,
      r.status === 0 && r.stdout.includes(`(${scripts.length} script(s)): ${scripts.length} matched`), why(r));
  }

  console.log("\n  flags: --version required, unknown / repeated / valueless flags and stray arguments refused");
  const c0 = write("c0.json", cloudOf());
  for (const [label, args, frag] of [
    ["no --fingerprint", ["--manifest", manifest, ...V], "usage: foreman.mjs stage-diff"],
    ["--fingerprint without a path", ["--fingerprint", ...V], "usage: foreman.mjs stage-diff"],
    ["no --version", ["--fingerprint", c0, "--manifest", manifest], "stage-diff: --version <n> is required"],
    ["--version 0", ["--fingerprint", c0, "--manifest", manifest, "--version", "0"], "stage-diff: --version must be a positive integer"],
    ["--version with no value", ["--fingerprint", c0, "--manifest", manifest, "--version"], "stage-diff: --version must be a positive integer"],
    ["--version \"\"", ["--fingerprint", c0, "--manifest", manifest, "--version", ""], "stage-diff: --version must be a positive integer"],
    ["a misspelled --studo (would skip the Studio comparison)", ["--fingerprint", c0, "--manifest", manifest, ...V, "--studo", c0], "(unknown flag --studo)"],
    ["a misspelled --verison", ["--fingerprint", c0, "--manifest", manifest, "--verison", "39"], "(unknown flag --verison)"],
    ["probe's --universe", ["--fingerprint", c0, "--manifest", manifest, ...V, "--universe", "1"], "(unknown flag --universe)"],
    ["--version given twice", ["--fingerprint", c0, "--manifest", manifest, ...V, "--version", "40"], "(--version given twice)"],
    ["a stray argument", ["--fingerprint", c0, "stray.json", "--manifest", manifest, ...V], "(unexpected argument; value not shown)"],
    ["--studio with no value", ["--fingerprint", c0, "--manifest", manifest, ...V, "--studio"], "usage: foreman.mjs stage-diff"],
    ["--out with no value", ["--fingerprint", c0, "--manifest", manifest, "--out", ...V], "usage: foreman.mjs stage-diff"],
    ["a fingerprint file that does not exist", ["--fingerprint", path.join(tmp, "nope.json"), "--manifest", manifest, ...V], "--fingerprint not found"],
    ["a fingerprint that is not JSON", ["--fingerprint", write("bad.json", "{"), "--manifest", manifest, ...V], "--fingerprint: not JSON"],
    ["an incomplete mirror manifest", ["--fingerprint", write("c1.json", cloudOf()), "--manifest", write("m-partial.json", manifestOf(GAME, { complete: false })), ...V], "incomplete"],
    ["a manifest that is not JSON", ["--fingerprint", write("c2.json", cloudOf()), "--manifest", write("m-bad.json", "nope"), ...V], "the mirror manifest is not JSON"],
    ["--out naming the fingerprint itself", ["--fingerprint", write("c3.json", cloudOf()), "--manifest", manifest, "--out", path.join(tmp, "c3.json"), ...V], "must not overwrite one of its inputs"],
  ]) {
    const r = foreman(args);
    check(`${label} -> exit 1, FOREMAN ERROR, no report`, r.status === 1 && r.stderr.includes("FOREMAN ERROR: ") && r.stderr.includes(frag) && !r.stdout.includes("STAGE DIFF"), why(r));
  }
  {
    const pasted = "AbC+dEf/GhI9jKl";
    const r = foreman(["--fingerprint", c0, ...V, `--${pasted}`]);
    check("an unknown flag that does not look like a flag name is refused without echoing it", r.status === 1 && r.stderr.includes("(unknown flag (name not shown))") && !r.stderr.includes(pasted), why(r));
  }
  check("the fingerprint --out refused to overwrite is intact", JSON.parse(fs.readFileSync(path.join(tmp, "c3.json"), "utf8")).meta.placeVersion === 39);

  console.log("\n  --out and the inputs: no alias of an input or the key, nothing in .secrets or pipeline, .json only, no link");
  const sc = scratchCopy();
  fs.writeFileSync(path.join(sc.secrets, "fp.json"), JSON.stringify(cloudOf()));
  const scManifest = path.join(sc.root, "manifest.json");
  fs.writeFileSync(scManifest, JSON.stringify(manifestOf(), null, 2));
  const scCloud = path.join(sc.root, "cloud.json");
  fs.writeFileSync(scCloud, JSON.stringify(cloudOf(), null, 2));
  const manifestLink = path.join(sc.root, "manifest-hardlink.json");
  fs.linkSync(scManifest, manifestLink);
  const keyLink = path.join(sc.root, "key-hardlink.json");
  fs.linkSync(sc.key, keyLink);
  const junction = path.join(os.tmpdir(), `stage-diff-junction-${process.pid}`);
  fs.symlinkSync(sc.root, junction, "junction");
  scratchRoots.push(junction);
  const outCases = [
    ["a hard link to the --manifest file", manifestLink, "must not overwrite one of its inputs", scManifest],
    ["the --fingerprint reached through a junction", path.join(junction, "cloud.json"), "must not overwrite one of its inputs", scCloud],
    ["a .luau path", path.join(sc.root, "report.luau"), "the output must be a .json file", null],
    ["the manifest with a trailing dot (Windows drops it)", `${scManifest}.`, "the output must be a .json file", scManifest],
    ["the scratch key file itself", sc.key, "the output must be a .json file", sc.key],
    ["a .json file inside the scratch .secrets", path.join(sc.secrets, "r.json"), "the output cannot be inside T-Interactive/.secrets", null],
    ["the scratch .secrets reached through a junction", path.join(junction, "T-Interactive", ".secrets", "r2.json"), "the output cannot be inside T-Interactive/.secrets", null],
    ["a hard link to the scratch key named .json", keyLink, "the key file", sc.key],
    ["the scratch copy's lib/engine-defaults.json", path.join(sc.pipe, "lib", "engine-defaults.json"), "the output cannot be inside T-Interactive/pipeline", path.join(sc.pipe, "lib", "engine-defaults.json")],
    ["the scratch copy's committed mirror manifest (another --manifest given)", sc.committed, "the committed mirror manifest", sc.committed],
  ];
  // A hard link (outside pipeline) to a file stage-diff loads but does not take as an input.
  const edPath = path.join(sc.pipe, "lib", "engine-defaults.json");
  const edHard = path.join(sc.root, "ed-hard.json");
  fs.linkSync(edPath, edHard);
  // A junction to a folder that does not exist inside the scratch .secrets (realpath cannot follow it).
  const jDangling = path.join(sc.root, "jdangling");
  fs.symlinkSync(path.join(sc.secrets, "newdir"), jDangling, "junction");
  outCases.push(
    ["a stream on the scratch .secrets folder (.secrets:x.json)", `${sc.secrets}:x.json`, "the output must not name an alternate data stream", null],
    ["a stream on a hard link to the scratch key (key-hardlink.json:x.json)", `${keyLink}:x.json`, "the output must not name an alternate data stream", sc.key],
    ["a stream named as a folder (sub:str/r.json)", path.join(sc.root, "sub:str", "r.json"), "the output must not name an alternate data stream", null],
    ["a file under a dangling junction into the scratch .secrets", path.join(jDangling, "r.json"), "a folder on the output path is a dangling link", null],
    ["a hard link to the scratch copy's lib/engine-defaults.json (not an input)", edHard, "the output must not be a hard-linked file", edPath],
  );
  if (process.platform === "win32") {
    outCases.push(["the --fingerprint path upper-cased (win32)", scCloud.toUpperCase(), "must not overwrite one of its inputs", scCloud]);
    outCases.push(["the --manifest path upper-cased (win32)", scManifest.toUpperCase(), "must not overwrite one of its inputs", scManifest]);
    outCases.push(["the scratch .secrets through a \\\\?\\C:\\ device path (win32)", `\\\\?\\${path.join(sc.secrets, "dev.json")}`, "the output cannot be inside T-Interactive/.secrets", null]);
  }
  if (uncOk) {
    for (const u of uncForms(path.join(sc.secrets, "new.json"))) outCases.push([`a .json file in the scratch .secrets as ${u.slice(0, 16)}...`, u, UNC_OUT, null]);
    outCases.push(["the scratch copy's lib/engine-defaults.json as \\\\localhost\\C$", uncForms(edPath)[0], UNC_OUT, edPath]);
    outCases.push(["the scratch copy's committed mirror manifest as \\\\127.0.0.1\\C$", uncForms(sc.committed)[1], UNC_OUT, sc.committed]);
    outCases.push(["the --manifest file as \\\\?\\UNC\\localhost\\C$", uncForms(scManifest)[2], UNC_OUT, scManifest]);
    outCases.push(["a hard link to the scratch key as \\\\localhost\\C$", uncForms(keyLink)[0], UNC_OUT, sc.key]);
  } else {
    console.log("  SKIP  UNC outputs: \\\\localhost\\C$\\ is not reachable here (the local-drive rule is untested in this run)");
  }
  if (canSymlink) {
    const dangling = path.join(sc.root, "dangling.json");
    fs.symlinkSync(path.join(sc.secrets, "planted.json"), dangling, "file");
    outCases.push(["a dangling symlink into the scratch .secrets", dangling, "must not be a symbolic link or junction", null]);
    const toManifest = path.join(sc.root, "to-manifest.json");
    fs.symlinkSync(scManifest, toManifest, "file");
    outCases.push(["a symlink to the --manifest file", toManifest, "must not be a symbolic link or junction", scManifest]);
  } else {
    console.log("  SKIP  symlink outputs: this account cannot create file symlinks (junction cases above still run)");
  }
  for (const [label, out, frag, target] of outCases) {
    const before = target ? bytesOf(target) : null;
    const r = run(sc.script, ["--fingerprint", scCloud, "--manifest", scManifest, "--out", out, ...V]);
    const intact = target ? sameBytes(before, bytesOf(target)) : !fs.existsSync(out) || fs.lstatSync(out).isSymbolicLink();
    check(`--out ${label} -> exit 1, no report, the target byte-identical`, r.status === 1 && r.stderr.includes(frag) && !r.stdout.includes("STAGE DIFF") && intact, why(r));
  }
  check("  the scratch key and .secrets are untouched (only openapi-key and fp.json)", fs.readFileSync(sc.key, "utf8") === "dummy-scratch-key-not-real\n"
    && JSON.stringify(fs.readdirSync(sc.secrets).sort()) === JSON.stringify(["fp.json", "openapi-key"]));
  for (const [label, args] of [
    ["--fingerprint inside the scratch .secrets", ["--fingerprint", path.join(sc.secrets, "fp.json"), "--manifest", scManifest]],
    ["--manifest = the scratch key file", ["--fingerprint", scCloud, "--manifest", sc.key]],
    ["--studio = a hard link to the scratch key", ["--fingerprint", scCloud, "--manifest", scManifest, "--studio", keyLink]],
    ["--fingerprint = the scratch key reached through a junction", ["--fingerprint", path.join(junction, "T-Interactive", ".secrets", "openapi-key"), "--manifest", scManifest]],
  ]) {
    const r = run(sc.script, [...args, "--out", path.join(sc.root, "in-case.json"), ...V]);
    check(`input ${label} -> exit 1 before any read (no KEY_READ), no report`, r.status === 1 && r.stderr.includes("cannot be the key file or inside T-Interactive/.secrets")
      && !/KEY_READ/.test(r.stderr) && !fs.existsSync(path.join(sc.root, "in-case.json")), why(r));
  }
  {
    // --out naming the --studio file: studioPath is one of the inputs assertOutputPath compares.
    const studioFile = path.join(sc.root, "studio.json");
    fs.writeFileSync(studioFile, JSON.stringify(studioOf(), null, 2));
    const before = bytesOf(studioFile);
    const r = run(sc.script, ["--fingerprint", scCloud, "--manifest", scManifest, "--studio", studioFile, "--out", studioFile, ...V]);
    check("--out = the --studio file -> exit 1, must not overwrite one of its inputs, the --studio bytes intact",
      r.status === 1 && r.stderr.includes("--out must not overwrite one of its inputs") && !r.stdout.includes("STAGE DIFF") && sameBytes(before, bytesOf(studioFile)), why(r));
  }
  {
    // ROBLOX_OPENCLOUD_KEY_FILE is one of stage-diff's key files (run() clears it unless a case sets it).
    // The name ends in openapi-key.json so the preload reports any read of it as KEY_READ.
    const envKey = path.join(sc.root, "env-openapi-key.json");
    fs.writeFileSync(envKey, "dummy-env-key-not-real\n");
    const envOpt = { env: { ROBLOX_OPENCLOUD_KEY_FILE: envKey } };
    let before = bytesOf(envKey);
    let r = run(sc.script, ["--fingerprint", scCloud, "--manifest", scManifest, "--out", path.join(junction, "env-openapi-key.json"), ...V], envOpt);
    check("--out = the ROBLOX_OPENCLOUD_KEY_FILE key (.json) through a junction -> exit 1, must not overwrite one of its inputs, the key intact",
      r.status === 1 && r.stderr.includes("--out must not overwrite one of its inputs") && !r.stdout.includes("STAGE DIFF") && sameBytes(before, bytesOf(envKey)), why(r));
    before = bytesOf(envKey);
    r = run(sc.script, ["--fingerprint", scCloud, "--manifest", envKey, "--out", path.join(sc.root, "in-env.json"), ...V], envOpt);
    check("input --manifest = the ROBLOX_OPENCLOUD_KEY_FILE key -> exit 1 before any read (no KEY_READ), no report",
      r.status === 1 && r.stderr.includes("the mirror manifest cannot be the key file or inside T-Interactive/.secrets")
      && !/KEY_READ/.test(r.stderr) && !fs.existsSync(path.join(sc.root, "in-env.json")) && sameBytes(before, bytesOf(envKey)), why(r));
  }
  if (uncOk) {
    const fpInSecrets = path.join(sc.secrets, "fp.json");
    for (const [label, args, frag, target] of [
      ["--manifest as \\\\localhost\\C$, --out the local --manifest", ["--fingerprint", scCloud, "--manifest", uncForms(scManifest)[0], "--out", scManifest], "stage-diff: the mirror manifest must be on a local drive (no UNC or device path)", scManifest],
      ["--fingerprint in the scratch .secrets as \\\\127.0.0.1\\C$", ["--fingerprint", uncForms(fpInSecrets)[1], "--manifest", scManifest, "--out", path.join(sc.root, "in-unc.json")], "stage-diff: --fingerprint must be on a local drive (no UNC or device path)", fpInSecrets],
      ["--studio = a hard link to the scratch key as \\\\?\\UNC\\localhost\\C$", ["--fingerprint", scCloud, "--manifest", scManifest, "--studio", uncForms(keyLink)[2], "--out", path.join(sc.root, "in-unc.json")], "stage-diff: --studio must be on a local drive (no UNC or device path)", sc.key],
      ["--manifest = the scratch key's hard link as \\\\localhost\\C$", ["--fingerprint", scCloud, "--manifest", uncForms(keyLink)[0], "--out", path.join(sc.root, "in-unc.json")], "stage-diff: the mirror manifest must be on a local drive (no UNC or device path)", sc.key],
    ]) {
      const before = bytesOf(target);
      const r = run(sc.script, [...args, ...V]);
      check(`input ${label} -> exit 1 before any read (no KEY_READ), no report, the file intact`, r.status === 1 && r.stderr.includes(frag)
        && !/KEY_READ/.test(r.stderr) && !r.stdout.includes("STAGE DIFF") && !fs.existsSync(path.join(sc.root, "in-unc.json")) && sameBytes(before, bytesOf(target)), why(r));
    }
  } else {
    console.log("  SKIP  UNC inputs: \\\\localhost\\C$\\ is not reachable here (the input local-drive rule is untested in this run)");
  }

  console.log("\n  mutation controls: each guard removed on a scratch copy lets its case through");
  const controls = [
    ["the stage-diff assertOutputPath call", (s) => dropLine(s, 'assertOutputPath("stage-diff",'), (m) => ["--out", m.manifestLink], (m, before) => !sameBytes(before, bytesOf(m.manifest)), "the hard-linked --manifest is overwritten"],
    ["the .json rule", (s) => dropLine(s, 'refuse("the output must be a .json file")'), (m) => ["--out", path.join(m.root, "report.luau")], (m) => fs.existsSync(path.join(m.root, "report.luau")), "report.luau is written"],
    ["the .secrets rule", (s) => dropLine(s, 'refuse("the output cannot be inside T-Interactive/.secrets")'), (m) => ["--out", path.join(m.secrets, "r.json")], (m) => fs.existsSync(path.join(m.secrets, "r.json")), "a report lands in .secrets"],
    ["the pipeline rule", (s) => dropLine(s, 'refuse("the output cannot be inside T-Interactive/pipeline'), (m) => ["--out", path.join(m.pipe, "lib", "engine-defaults.json")], (m, before) => !sameBytes(before, bytesOf(path.join(m.pipe, "lib", "engine-defaults.json"))), "lib/engine-defaults.json is overwritten"],
    // An upper-cased alias of --fingerprint (one name, no hard link), so only the sameFile rule stands in the way.
    ["the sameFile rule", (s) => dropLine(s, "sameFile(p, outPath))) refuse(message)"), (m) => ["--out", m.cloud.toUpperCase()], (m, before) => !sameBytes(before, bytesOf(m.cloud)), "an upper-cased alias of --fingerprint is overwritten"],
    ...(canSymlink ? [["the link rule", (s) => dropLine(s, 'refuse("the output must not be a symbolic link or junction")'), (m) => ["--out", m.toOther], (m, before) => !sameBytes(before, bytesOf(m.other)), "the write follows a symlink and overwrites its target"]] : []),
    ["the alternate-data-stream rule", (s) => dropLine(s, 'refuse("the output must not name an alternate data stream")'), (m) => ["--out", `${m.secrets}:x.json`], (m) => fs.existsSync(`${m.secrets}:x.json`), "a report lands as a stream on the .secrets folder"],
    ["the hard-link rule", (s) => dropLine(s, 'refuse("the output must not be a hard-linked file")'), (m) => ["--out", m.edHard], (m, before) => !sameBytes(before, bytesOf(path.join(m.pipe, "lib", "engine-defaults.json"))), "a hard link to lib/engine-defaults.json overwrites it"],
    ...(uncOk ? [["the output local-drive rule", (s) => dropLine(s, "if (offLocalDrive(id)) refuse("), (m) => ["--out", uncForms(path.join(m.secrets, "u.json"))[0]], (m) => fs.existsSync(path.join(m.secrets, "u.json")), "a \\\\localhost\\C$ alias plants a report in .secrets"]] : []),
  ];
  const watchedBy = {
    "the pipeline rule": (m) => path.join(m.pipe, "lib", "engine-defaults.json"),
    "the hard-link rule": (m) => path.join(m.pipe, "lib", "engine-defaults.json"),
    "the sameFile rule": (m) => m.cloud,
    "the link rule": (m) => m.other,
  };
  for (const [label, mutate, outArgs, broke, what] of controls) {
    const m = scratchCopy(mutate);
    m.manifest = path.join(m.root, "manifest.json");
    fs.writeFileSync(m.manifest, JSON.stringify(manifestOf(), null, 2));
    m.manifestLink = path.join(m.root, "manifest-hardlink.json");
    fs.linkSync(m.manifest, m.manifestLink);
    m.dangling = path.join(m.root, "dangling.json");
    m.other = path.join(m.root, "other.json");
    fs.writeFileSync(m.other, "{\"other\":true}\n");
    m.toOther = path.join(m.root, "to-other.json");
    if (canSymlink) {
      fs.symlinkSync(path.join(m.secrets, "planted.json"), m.dangling, "file");
      fs.symlinkSync(m.other, m.toOther, "file");
    }
    m.edHard = path.join(m.root, "ed-hard.json");
    // Only for its own control: a second name would make lib/engine-defaults.json hard-linked in the others.
    if (label === "the hard-link rule") fs.linkSync(path.join(m.pipe, "lib", "engine-defaults.json"), m.edHard);
    m.cloud = path.join(m.root, "cloud.json");
    fs.writeFileSync(m.cloud, JSON.stringify(cloudOf(), null, 2));
    const watched = (watchedBy[label] ?? ((x) => x.manifest))(m);
    const before = bytesOf(watched);
    const r = run(m.script, ["--fingerprint", m.cloud, "--manifest", m.manifest, ...outArgs(m), ...V], { raw: true });
    check(`control: without ${label}, ${what}`, m.applied && r.status !== 1 && broke(m, before), `applied=${m.applied} ${why(r)}`);
  }
  if (uncOk) {
    const m = scratchCopy((s) => dropLine(s, "if (p && offLocalDrive(pathIdentity(p))) throw"));
    const fp = path.join(m.secrets, "fp.json");
    fs.writeFileSync(fp, JSON.stringify(cloudOf(), null, 2));
    const out = path.join(m.root, "unc-in.json");
    const r = run(m.script, ["--fingerprint", uncForms(fp)[0], "--manifest", m.committed, "--out", out, ...V], { raw: true });
    check("control: without the input local-drive rule, --fingerprint <\\\\localhost\\C$ alias of a file in .secrets> is read and compared",
      m.applied && r.status !== 1 && r.stdout.includes("STAGE DIFF") && fs.existsSync(out), `applied=${m.applied} ${why(r)}`);
  } else {
    console.log("  SKIP  UNC controls: \\\\localhost\\C$\\ is not reachable here");
  }
  {
    const m = scratchCopy((s) => s.replace("if (p && (within(pathIdentity(p), pathIdentity(SECRETS_DIR))", "if (false && (within(pathIdentity(p), pathIdentity(SECRETS_DIR))"));
    const cloud = path.join(m.root, "cloud.json");
    fs.writeFileSync(cloud, JSON.stringify(cloudOf()));
    const r = run(m.script, ["--fingerprint", cloud, "--manifest", m.key, "--out", path.join(m.root, "x.json"), ...V], { raw: true });
    check("control: without the input rule, --manifest = the key file is read (KEY_READ)", m.applied && /KEY_READ/.test(r.stderr) && r.status === 1, `applied=${m.applied} ${why(r)}`);
  }
} finally {
  for (const p of scratchRoots.reverse()) fs.rmSync(p, { recursive: true, force: true });
  fs.rmSync(tmp, { recursive: true, force: true });
}

console.log(`\n${failures === 0 ? "ALL STAGE DIFF TESTS PASSED" : failures + " STAGE DIFF TEST(S) FAILED"}`);
process.exit(failures === 0 ? 0 : 1);
