#!/usr/bin/env node
// Foreman — T-Interactive's build/verify/ship pipeline.
//
//   node foreman.mjs gate   <game>   static gates only (no network, no Roblox)
//   node foreman.mjs build  <game>   rojo build -> .rbxl
//   node foreman.mjs stage  <game>   build the TEST project and publish to the staging place
//   node foreman.mjs verify <game>   run the in-engine test suite on staging via Open Cloud
//   node foreman.mjs ship   <game>   gate -> build -> stage -> verify -> publish to config.live,
//                                    which must itself be an allowlisted, Private stage target
//                                    that is not a build place
//   node foreman.mjs status <game>
//
//   node foreman.mjs mirror-gate [dir]              static gates on the Game Master's script
//                                                   mirror (default ../../gamemaster, srcDir from
//                                                   its foreman.json). Written by tools/mirror/.
//                                                   Never writes the schema snapshot.
//   node foreman.mjs schema-snapshot [dir] --stage-version N --staged-commit SHA
//                                                   no network, no key: record the saved-profile
//                                                   baseline of what was just STAGED as place
//                                                   version N from mirror commit SHA (the one
//                                                   roblox-publisher was given) in
//                                                   <dir>/releases/.schema-snapshot.json
//                                                   { version, hash, at, stageVersion, stagedCommit,
//                                                   commit (HEAD), schemaFile }, which schema-guard
//                                                   (S2/S3) then compares every later mirror-gate
//                                                   against. REFUSED (exit 2, "SCHEMA SNAPSHOT
//                                                   REFUSED —", nothing written) without
//                                                   dataSchemaFile or its file, on an absent or
//                                                   incomplete mirror, on any blocking or
//                                                   schema-guard gate finding, on uncommitted,
//                                                   untracked, ignored, assume-unchanged or
//                                                   skip-worktree changes to the mirror, the schema
//                                                   file or the recorded baseline, when the schema
//                                                   file on disk is not HEAD's blob, when SHA is not
//                                                   an ancestor of HEAD with the same schema blob,
//                                                   without a positive N, through a linked releases/
//                                                   folder, and when the recorded baseline has the
//                                                   same version but another hash (S2) or a higher
//                                                   version. Same version and hash: UNCHANGED, exit 0.
//   node foreman.mjs probe --universe U --place P   run a tiny Luau task on a staged place and
//                                                   print its PlaceVersion + script/part counts
//                                                   (key: ../.secrets/openapi-key, never printed).
//                                                   Raw counts include the engine's default
//                                                   scripts; they never prove what is staged.
//        [--fingerprint <out.json>]                 run luau/fingerprint.luau there instead and
//                                                   write its JSON (redacted) plus a `probe`
//                                                   record (guarded pair, version) to <out.json>
//        [--version N]                              load place version N (a positive integer)
//                                                   instead of the newest one, which on a Team
//                                                   Create place can be a save, not a publish.
//                                                   Either mode fails (exit 3) unless the loaded
//                                                   place is the guarded pair and, with
//                                                   --version, version N; a failed --fingerprint
//                                                   run leaves no <out.json>
//   node foreman.mjs stage-diff --fingerprint <cloud.json> --version N [--manifest <manifest.json>]
//        [--studio <studio-fingerprint.json>] [--out <report.json>]
//                                                   no network, no key: compare a probe
//                                                   --fingerprint --version N file with the
//                                                   committed mirror manifest (and a Studio
//                                                   fingerprint); IDENTICAL exit 0, DIFFERENT 2,
//                                                   UNREADABLE 3, ENGINE_CHANGED 4
//                                                   (lib/stage-diff.mjs, lib/engine-defaults.json)
//
// probe and stage-diff refuse an unknown, repeated or valueless flag and a stray argument, and
// write only a .json file on a local drive (no UNC or device path) that is not a link, not an
// alternate data stream, not reached through a dangling link, not hard-linked, not inside
// T-Interactive/.secrets or T-Interactive/pipeline, and not the key file or one of their inputs
// by any alias (case, link, junction, hard link, SMB loopback share): assertOutputPath.
// stage-diff also refuses an input off a local drive before reading it.
//
// Every stage writes a machine-readable record to games/<game>/releases/.
//
// The CI key is loaded only through loadStageKey(): lib/stage-guard.mjs must first
// find the universe/place PAIR on STAGE_TARGETS (94771938 -> 210134422 test
// experience; 10767863521 -> 111785691949117 Hold Fast, while Private) and the
// public lookup must say the universe is "Private". Otherwise Foreman prints
// "FOREMAN STAGE GUARD: ..." and exits 5 before the key is read. Every Open Cloud
// call uses only the canonical ids the guard returned, never raw flags or
// game.json values, and stage/ship run the guard again right before the upload.
// stage and ship ask with purpose "publish", which also refuses a build place
// (Hold Fast's stage place is the HOLD FAST Team Create place: a Rojo build there
// would replace the team's world); probe (--fingerprint too) and verify ask with
// purpose "luau".
// lib/opencloud.mjs checks the pair again on every request URL.
//
// ship's "live" publish is no exception: it is refused unless config.live is an
// allowlisted, Private stage target that is not a build place. Going public is
// Aiden's live_publish gate, never Foreman's, and never something this key does.
//
// The key is never printed or recorded: lib/opencloud.mjs refuses a key with
// whitespace or control characters, redacts it from request errors and from every
// Open Cloud answer as it is read (2xx included, so task states, errors, logs,
// results and publish answers arrive redacted), the top-level error print below
// and record() redact every key this process loaded (redactKeys), and
// rojo/selene/stylua run without the key's environment variables (childEnv in
// lib/build.mjs).
import fs from "node:fs";
import crypto from "node:crypto";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { loadSources } from "./lib/source.mjs";
import { spawnSync } from "node:child_process";
import { rojoBuild, childEnv } from "./lib/build.mjs";
import { render } from "./lib/report.mjs";
import * as OC from "./lib/opencloud.mjs";
import { runSelene, runStyluaCheck, runStyluaFormat } from "./lib/lint.mjs";
import { assertStageTarget, StageGuardError, REFUSAL_EXIT_CODE, REFUSAL_MARKER } from "./lib/stage-guard.mjs";
import { stageDiff, parseFingerprint, summaryLines } from "./lib/stage-diff.mjs";

import * as remoteAudit from "./lib/gates/remote-audit.mjs";
import * as exploitLint from "./lib/gates/exploit-lint.mjs";
import * as contentLint from "./lib/gates/content-lint.mjs";
import * as schemaGuard from "./lib/gates/schema-guard.mjs";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const GAMES = path.resolve(HERE, "..", "games");
/** The place fingerprint chunk; it also runs unchanged in Studio (execute_luau, Edit). */
const FINGERPRINT_LUAU = path.join(HERE, "luau", "fingerprint.luau");
const MIRROR_MANIFEST = path.resolve(HERE, "..", "..", "gamemaster", "src-mirror", ".mirror-manifest.json");
/** T-Interactive/.secrets and the default key file in it: paths only, never opened here. */
const SECRETS_DIR = path.resolve(HERE, "..", ".secrets");
const DEFAULT_KEY = path.join(SECRETS_DIR, "openapi-key");
const GATES = [remoteAudit, exploitLint, contentLint, schemaGuard];

/**
 * Where `p` really is: the realpath of its nearest existing ancestor (links, junctions, 8.3 names
 * resolved) joined with the rest, lower-cased on win32 (its file names ignore case). Resolves
 * names only; never opens a file.
 */
function pathIdentity(p) {
  let head = path.resolve(p);
  const tail = [];
  for (;;) {
    try { head = fs.realpathSync.native(head); break; } catch { /* not there (yet) */ }
    const up = path.dirname(head);
    if (up === head) break;
    tail.unshift(path.basename(head));
    head = up;
  }
  const full = path.join(head, ...tail);
  return process.platform === "win32" ? full.toLowerCase() : full;
}
/** Is identity `id` the folder identity `dir` or inside it? */
const within = (id, dir) => id === dir || id.startsWith(dir.endsWith(path.sep) ? dir : `${dir}${path.sep}`);

/**
 * Are `a` and `b` one file? When both exist, the same inode (a hard link, a case variant, a link
 * or junction to it, an SMB loopback alias such as \\localhost\C$\..., which reports another
 * device number for the same file index: so the device is not compared, and a cross-volume index
 * collision can only over-refuse); else the same pathIdentity. Metadata only (statSync never
 * opens the file), so the key file can be compared without being read.
 */
function sameFile(a, b) {
  const st = (p) => { try { return fs.statSync(p, { bigint: true }); } catch { return null; } };
  const sa = st(a);
  const sb = st(b);
  if (sa && sb && sa.ino !== 0n && sb.ino !== 0n) return sa.ino === sb.ino;
  return pathIdentity(a) === pathIdentity(b);
}

/** Is `id` (a pathIdentity) off a local drive: a UNC share (\\localhost\C$\..., \\127.0.0.1\C$\...,
 * \\?\UNC\localhost\C$\...) or a device path that did not resolve to a drive letter? Win32 only;
 * \\?\C:\ and \\.\C:\ resolve to c:\ and pass. */
const offLocalDrive = (id) => process.platform === "win32" && !/^[a-z]:\\/.test(id);

/** Is a folder on the path to `p` (or `p` itself) a dangling link or junction: lstat sees it,
 * realpath cannot follow it? Walks up to the nearest ancestor realpath resolves. Opens nothing. */
function danglingLinkOnPath(p) {
  let head = path.resolve(p);
  for (;;) {
    try { fs.realpathSync.native(head); return false; } catch { /* not there, or a link that goes nowhere */ }
    try { fs.lstatSync(head); return true; } catch { /* not there (yet) */ }
    const up = path.dirname(head);
    if (up === head) return false;
    head = up;
  }
}

/**
 * Refuses an output path probe --fingerprint or stage-diff must not write: not a .json file (the
 * chunk, a key file, `name.json.`, `name::$DATA`); an NTFS alternate data stream (`x.json:y.json`,
 * `.secrets:x.json`, `sub:str/x.json`); a symbolic link or junction (the write would follow it, even to a file that
 * does not exist yet); a path through a dangling link or junction (realpath cannot place it);
 * off a local drive (a UNC or device path: \\localhost\C$\... names a local file under another
 * identity); inside T-Interactive/.secrets; inside T-Interactive/pipeline (Foreman's own code and
 * data: luau/fingerprint.luau, lib/engine-defaults.json); any of `inputs` (the key files and the
 * command's inputs) by sameFile; or a hard-linked file (a write in place would reach every other
 * name of it). Every rule runs before the caller removes or writes anything. Throws
 * `<label>: <why>`, never quoting a path. Opens nothing.
 */
function assertOutputPath(label, outPath, inputs, message) {
  const refuse = (why) => { throw new Error(`${label}: ${why}`); };
  if (!/\.json$/i.test(outPath)) refuse("the output must be a .json file");
  // Past the root (C:\, \\?\C:\, \\host\share\) a colon names a stream, in the file name or a folder.
  if (outPath.slice(path.parse(outPath).root.length).includes(":")) refuse("the output must not name an alternate data stream");
  if ((() => { try { return fs.lstatSync(outPath).isSymbolicLink(); } catch { return false; } })()) refuse("the output must not be a symbolic link or junction");
  if (danglingLinkOnPath(outPath)) refuse("a folder on the output path is a dangling link");
  const id = pathIdentity(outPath);
  if (offLocalDrive(id)) refuse("the output must be on a local drive (no UNC or device path)");
  if (within(id, pathIdentity(SECRETS_DIR))) refuse("the output cannot be inside T-Interactive/.secrets");
  if (within(id, pathIdentity(HERE))) refuse("the output cannot be inside T-Interactive/pipeline (Foreman's own code and data)");
  if (inputs.some((p) => typeof p === "string" && p !== "" && sameFile(p, outPath))) refuse(message);
  if ((() => { try { return fs.statSync(outPath).nlink > 1; } catch { return false; } })()) refuse("the output must not be a hard-linked file");
}

/** keyFile in game.json is resolved relative to the game folder, so the path
 * stays valid across sessions (the device VM's absolute home changes). */
function keyPathFor(game) {
  return game.config.keyFile ? path.resolve(game.dir, game.config.keyFile) : undefined;
}

/** The only way Foreman loads the CI key: the stage guard first (pair on
 * STAGE_TARGETS allowing `purpose`, + Private, lib/stage-guard.mjs), then the key.
 * A refusal throws StageGuardError (exit 5) and the key file is never opened.
 * `purpose` is "publish" (the default: stage, ship; refuses a build place) or
 * "luau" (probe, verify). Returns the key with the guard's canonical ids; callers
 * pass ONLY those ids to Open Cloud. */
async function loadStageKey(universeId, placeId, keyPath, { purpose = "publish" } = {}) {
  const target = await assertStageTarget(universeId, placeId, { purpose });
  console.log(`stage guard: universe ${target.universeId} place ${target.placeId} (${target.label}) is Private; purpose ${target.purpose}`);
  return { key: OC.loadKey(keyPath), universeId: target.universeId, placeId: target.placeId };
}

function stagingTarget(game) {
  const t = game.config.staging;
  if (!t?.universeId || !t?.placeId) throw new Error(`${path.join(game.dir, "game.json")} has no staging { universeId, placeId }`);
  return t;
}

function loadGame(slug) {
  const dir = path.join(GAMES, slug);
  const cfgPath = path.join(dir, "game.json");
  if (!fs.existsSync(cfgPath)) {
    throw new Error(`No game.json at ${cfgPath}. Known games: ${fs.existsSync(GAMES) ? fs.readdirSync(GAMES).join(", ") : "(none)"}`);
  }
  return { dir, config: JSON.parse(fs.readFileSync(cfgPath, "utf8")) };
}

/** Content hash of a built place file. The playtest is tied to BYTES, not to a
 * version number: `ship` re-stages before publishing, which would otherwise
 * invalidate the playtest that was just run against identical content. */
function rbxlHash(gameDir, file = "staging.rbxl") {
  const p = path.join(gameDir, "releases", file);
  if (!fs.existsSync(p)) return null;
  return crypto.createHash("sha256").update(fs.readFileSync(p)).digest("hex").slice(0, 16);
}

/** Write releases/<name>. releases/ is committed (step 7's `git add -A`), so the
 * text and the file name go through redactKeys as a second layer behind
 * request(), which already hands back only redacted Open Cloud answers. */
function record(dir, name, data) {
  const rel = path.join(dir, "releases");
  fs.mkdirSync(rel, { recursive: true });
  const file = path.join(rel, OC.redactKeys(name));
  fs.writeFileSync(file, OC.redactKeys(JSON.stringify(data, null, 2)));
  return file;
}

function runGates({ dir, config }) {
  const files = loadSources(path.resolve(dir, config.srcDir ?? "src"));
  const results = [];
  for (const g of GATES) results.push(g.run({ files, gameDir: dir, config }));
  results.push(runSelene(dir, config.srcDir ?? "src"));
  results.push(runStyluaCheck(dir, config.srcDir ?? "src"));
  const report = render(results, { blockOn: config.blockOn ?? ["critical", "high"] });
  // persist the schema snapshot only when the build is otherwise shippable
  const snap = results.find((r) => r.snapshot)?.snapshot;
  return { results, report, files, snapshot: snap };
}

async function cmdGate(slug) {
  const game = loadGame(slug);
  const { report } = runGates(game);
  console.log(report.text);
  record(game.dir, "last-gate.json", { at: new Date().toISOString(), counts: report.counts, findings: report.findings });
  if (report.blocking.length) {
    console.error(`GATE FAILED — ${report.blocking.length} blocking finding(s).`);
    process.exitCode = 2;
  } else {
    console.log("GATE PASSED.");
  }
  return report;
}

function cmdBuild(slug, { project } = {}) {
  const game = loadGame(slug);
  const proj = project ?? "default.project.json";
  const out = path.join(game.dir, "releases", proj.includes("test") ? "staging.rbxl" : "live.rbxl");
  const res = rojoBuild(game.dir, out, proj);
  console.log(`built ${proj} -> ${res.outPath} (${(res.size / 1024).toFixed(1)} KiB)`);
  return { game, ...res };
}

async function cmdStage(slug) {
  const game = loadGame(slug);
  const t = stagingTarget(game);
  const stage = await loadStageKey(t.universeId, t.placeId, keyPathFor(game), { purpose: "publish" });
  const { outPath } = cmdBuild(slug, { project: "test.project.json" });
  // Again right before the upload: the build takes time, and a universe that went
  // public in the meantime must not receive this key.
  const target = await assertStageTarget(stage.universeId, stage.placeId, { purpose: "publish" });
  const res = await OC.publishPlace(stage.key, target.universeId, target.placeId, outPath, { publish: true });
  console.log(`staged to universe ${target.universeId} place ${target.placeId} — version ${res.versionNumber}`);
  record(game.dir, "last-stage.json", {
    at: new Date().toISOString(), ...res,
    target: { universeId: target.universeId, placeId: target.placeId }, buildHash: rbxlHash(game.dir),
  });
  return { game, version: res.versionNumber };
}

const HARNESS = `
local ServerStorage = game:GetService("ServerStorage")
local folder = ServerStorage:FindFirstChild("Tests")
if not folder then return { ok = false, error = "ServerStorage.Tests is missing from this build" } end
local results, passed, failed = {}, 0, 0
for _, module in ipairs(folder:GetChildren()) do
	if module:IsA("ModuleScript") then
		local loaded, fn = pcall(require, module)
		if not loaded then
			failed += 1
			table.insert(results, { name = module.Name, ok = false, error = tostring(fn) })
		else
			local ok, err = pcall(fn)
			if ok then passed += 1 else failed += 1 end
			table.insert(results, { name = module.Name, ok = ok, error = ok and nil or tostring(err) })
		end
	end
end
return { ok = failed == 0, passed = passed, failed = failed, results = results }
`;

async function cmdVerify(slug) {
  const game = loadGame(slug);
  const t = stagingTarget(game);
  const stage = await loadStageKey(t.universeId, t.placeId, keyPathFor(game), { purpose: "luau" });
  console.log(`running in-engine suite on universe ${stage.universeId} place ${stage.placeId} ...`);
  const { task, logs, results, error } = await OC.runLuau(stage.key, stage.universeId, stage.placeId, HARNESS, {
    timeoutSeconds: game.config.testTimeoutSeconds ?? 300,
    onTick: (s) => process.stdout.write(`  state=${s.state}\n`),
  });
  for (const l of logs) console.log(`  [engine] ${typeof l === "string" ? l : JSON.stringify(l)}`);
  if (task.state !== "COMPLETE") {
    console.error(`VERIFY FAILED — task state ${task.state}`, error ? JSON.stringify(error) : "");
    record(game.dir, "last-verify.json", { at: new Date().toISOString(), state: task.state, error, logs });
    process.exitCode = 3;
    return { ok: false };
  }
  const payload = Array.isArray(results) ? results[0] : results;
  console.log(JSON.stringify(payload, null, 2));
  record(game.dir, "last-verify.json", { at: new Date().toISOString(), state: task.state, payload, logs });
  if (!payload?.ok) {
    console.error(`VERIFY FAILED — ${payload?.failed ?? "?"} test(s) failed.`);
    process.exitCode = 3;
    return { ok: false, payload };
  }
  console.log(`VERIFY PASSED — ${payload.passed} test(s).`);
  return { ok: true, payload };
}

async function cmdShip(slug, { force = false } = {}) {
  const game = loadGame(slug);
  const started = new Date().toISOString();

  const gate = runGates(game);
  console.log(gate.report.text);
  if (gate.report.blocking.length && !force) {
    console.error("SHIP ABORTED at the gate.");
    process.exitCode = 2;
    return;
  }

  await cmdStage(slug);
  const verify = await cmdVerify(slug);
  if (!verify.ok && !force) {
    console.error("SHIP ABORTED at in-engine verification.");
    process.exitCode = 3;
    return;
  }

  const stagedVersion = readJson(path.join(game.dir, "releases", "last-stage.json"))?.versionNumber ?? null;
  const playtest = checkPlaytest(game, stagedVersion);
  console.log(`playtest gate: ${playtest.ok ? "OK" : "BLOCKED"} — ${playtest.why}`);

  const live = game.config.live;
  if (!live?.universeId || !live?.placeId) {
    console.log("No live target configured — stopping after staging. (Set config.live to enable auto-publish.)");
    return;
  }
  if (!playtest.ok && !force) {
    console.error("SHIP ABORTED at the playtest gate. Run the Studio play session (pipeline/PLAYTEST.md), record it with `playtest-record`, then ship again.");
    process.exitCode = 4;
    return;
  }

  // The CI key never touches a public experience: this refuses (exit 5) unless
  // config.live is an allowlisted universe/place pair that is not a build place
  // and whose universe is still Private. Making it public is Aiden's
  // live_publish gate, never Foreman's.
  const stage = await loadStageKey(live.universeId, live.placeId, keyPathFor(game), { purpose: "publish" });
  const { outPath } = cmdBuild(slug, { project: "default.project.json" });
  // Again right before the upload, to shrink the window in which it could go public.
  const target = await assertStageTarget(stage.universeId, stage.placeId, { purpose: "publish" });
  const res = await OC.publishPlace(stage.key, target.universeId, target.placeId, outPath, { publish: true });
  console.log(`PUBLISHED config.live — version ${res.versionNumber} to universe ${target.universeId} place ${target.placeId} (Private stage target; going public is Aiden's live_publish)`);

  if (gate.snapshot) {
    fs.mkdirSync(path.dirname(gate.snapshot.path), { recursive: true });
    fs.writeFileSync(gate.snapshot.path, JSON.stringify(gate.snapshot.data, null, 2));
  }
  record(game.dir, `release-${res.versionNumber}.json`, {
    started, finished: new Date().toISOString(),
    liveVersion: res.versionNumber, target: { universeId: target.universeId, placeId: target.placeId },
    gate: { counts: gate.report.counts, findings: gate.report.findings },
    verify: verify.payload ?? null,
  });
  record(game.dir, "last-release.json", { at: new Date().toISOString(), version: res.versionNumber });
}

/**
 * Record the result of a Studio play-session run of playtest/runtime.luau.
 * Open Cloud cannot run the game's Scripts, so runtime behaviour is verified in
 * a real Studio play session through the Roblox Studio MCP and the result is
 * folded back in here. `ship` refuses to publish live without a fresh, passing
 * record for the version it just staged. See pipeline/PLAYTEST.md.
 */
function cmdRecordPlaytest(slug, jsonPath) {
  const game = loadGame(slug);
  if (!jsonPath) throw new Error("usage: foreman.mjs playtest-record <game> <result.json>");
  const payload = JSON.parse(fs.readFileSync(jsonPath, "utf8"));
  const staged = readJson(path.join(game.dir, "releases", "last-stage.json"));
  const entry = {
    at: new Date().toISOString(),
    stagedVersion: staged?.versionNumber ?? null,
    buildHash: rbxlHash(game.dir),
    ok: payload.ok === true,
    passed: payload.passed ?? null,
    failed: payload.failed ?? null,
    checks: payload.checks ?? null,
  };
  record(game.dir, "last-playtest.json", entry);
  const total = (entry.passed ?? 0) + (entry.failed ?? 0);
  console.log(`playtest recorded for build ${entry.buildHash} (staged version ${entry.stagedVersion}): ${entry.ok ? "PASS" : "FAIL"} (${entry.passed}/${total})`);
  if (!entry.ok) {
    for (const c of entry.checks ?? []) if (!c.ok) console.error(`  FAIL ${c.name}${c.detail ? " — " + c.detail : ""}`);
    process.exitCode = 4;
  }
}

/**
 * Static gates on the Game Master's script mirror (`gamemaster/src-mirror/`),
 * which tools/mirror/ writes from a live Studio place through the MCP. There is
 * no game.json for a Studio-first place, so the mirror folder carries its own
 * `foreman.json` (srcDir, blockOn, dataSchemaFile) plus selene.toml/stylua.toml.
 * Refuses an incomplete mirror: a gate that only saw half the scripts would
 * pass code it never read.
 */
function cmdMirrorGate(dirArg, { allowPartial = false } = {}) {
  const dir = path.resolve(dirArg ?? path.resolve(HERE, "..", "..", "gamemaster"));
  const cfgPath = path.join(dir, "foreman.json");
  const config = readJson(cfgPath) ?? {};
  config.srcDir = config.srcDir ?? "src-mirror";
  const src = path.join(dir, config.srcDir);
  if (!fs.existsSync(src)) throw new Error(`no mirror at ${src} — run tools/mirror/dump-scripts.luau + write-mirror.mjs first`);
  const manifest = readJson(path.join(src, ".mirror-manifest.json"));
  if (!manifest) throw new Error(`${src} has no .mirror-manifest.json — the mirror must be written by tools/mirror/write-mirror.mjs, not by hand`);
  if (!manifest.complete && !allowPartial) {
    console.error(`MIRROR GATE REFUSED — the mirror is incomplete (${manifest.count}/${manifest.total} scripts; missing: ${(manifest.missing ?? []).join(", ") || "none"}; problems: ${(manifest.problems ?? []).length}). Dump the missing pages and rewrite the mirror.`);
    process.exitCode = 2;
    return { ok: false, reason: "incomplete mirror" };
  }
  const { report, files } = runGates({ dir, config });
  if (files.length === 0) {
    console.error(`MIRROR GATE REFUSED — ${src} holds no Luau files.`);
    process.exitCode = 2;
    return { ok: false, reason: "empty mirror" };
  }
  console.log(report.text);
  fs.mkdirSync(path.join(dir, "reports"), { recursive: true });
  fs.writeFileSync(path.join(dir, "reports", "last-gate.json"), JSON.stringify({
    at: new Date().toISOString(),
    mirror: { at: manifest.at, place: manifest.place, count: manifest.count, total: manifest.total, complete: manifest.complete },
    files: files.length,
    counts: report.counts,
    blocking: report.blocking.length,
    findings: report.findings,
  }, null, 2));
  if (report.blocking.length) {
    console.error(`MIRROR GATE FAILED — ${report.blocking.length} blocking finding(s) across ${files.length} mirrored script(s).`);
    process.exitCode = 2;
    return { ok: false, report };
  }
  console.log(`MIRROR GATE PASSED — ${files.length} mirrored script(s), place "${manifest.place?.name ?? "?"}" mirrored ${manifest.at}.`);
  return { ok: true, report };
}

/** Where schema-guard reads the last shipped baseline (lib/gates/schema-guard.mjs SNAPSHOT), under the mirror folder. */
const SCHEMA_SNAPSHOT_REL = path.join("releases", ".schema-snapshot.json");
const SCHEMA_SNAPSHOT_USAGE = "usage: foreman.mjs schema-snapshot [dir] --stage-version <n> --staged-commit <sha>";
const SCHEMA_SNAPSHOT_FLAGS = Object.freeze(["stage-version", "staged-commit"]);
const SCHEMA_SNAPSHOT_REFUSED = "SCHEMA SNAPSHOT REFUSED —";
/** Variables that point git at another repository, index or object store than the one around `cwd`. */
const GIT_LOCATION_ENV = Object.freeze(["GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_COMMON_DIR", "GIT_OBJECT_DIRECTORY",
  "GIT_ALTERNATE_OBJECT_DIRECTORIES", "GIT_NAMESPACE", "GIT_CEILING_DIRECTORIES", "GIT_DISCOVERY_ACROSS_FILESYSTEM", "GIT_PREFIX"]);

/** git in `cwd`, pathspecs literal, without the key's environment variables and without any
 * variable that would point it at another repository. Never throws:
 * { status (null when git could not start), stdout, stderr }. */
function runGit(args, cwd) {
  const env = childEnv();
  const drop = new Set(GIT_LOCATION_ENV);
  for (const name of Object.keys(env)) if (drop.has(name.toUpperCase())) delete env[name];
  const res = spawnSync("git", ["--literal-pathspecs", ...args], { cwd, env, encoding: "utf8", timeout: 60000, windowsHide: true, maxBuffer: 64 * 1024 * 1024 });
  return { status: res.error ? null : res.status, stdout: res.stdout ?? "", stderr: `${res.stderr ?? ""}${res.error ? String(res.error.message) : ""}` };
}

/** Write the snapshot to a fresh temp file beside it (O_EXCL: never through a planted link) and
 * rename it into place: never a half-written baseline. A failed rename removes the temp file, so
 * no stray .tmp is left for a later `git add -A`. */
function writeSnapshotFile(file, data) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  const tmp = `${file}.${process.pid}.tmp`;
  fs.writeFileSync(tmp, `${JSON.stringify(data, null, 2)}\n`, { flag: "wx" });
  try { fs.renameSync(tmp, file); } catch (err) { fs.rmSync(tmp, { force: true }); throw err; }
}

/** schema-guard's hash of a schema text (lib/gates/schema-guard.mjs: sha256 of the text, 16 hex). */
const schemaHashOf = (text) => crypto.createHash("sha256").update(text).digest("hex").slice(0, 16);

/**
 * schema-snapshot: record the saved-profile baseline (schema-guard's { version, hash }) of the
 * build that was just STAGED as place version `stageVersion` from mirror commit `stagedCommit`, so
 * schema-guard's S2 (shape changed, version kept) and S3 (version raised with no migration keyed by
 * the old one) have something to compare against. The mirror path never persists runGates'
 * snapshot on its own; this is the one writer for it. It runs the same gates as mirror-gate and
 * persists "only when the build is otherwise shippable": no blocking finding and no schema-guard
 * finding at all (even one blockOn would let through).
 *
 * The baseline is the staged commit's schema, never whatever HEAD happens to hold: `stagedCommit`
 * must be HEAD or an ancestor of it and hold the same schema blob as HEAD, and the schema file on
 * disk must hash like HEAD's blob (so assume-unchanged, skip-worktree or a filter cannot slip other
 * bytes in). Nothing under srcDir, the schema file or the recorded baseline may differ from HEAD
 * (untracked and ignored files included, assume-unchanged / skip-worktree refused), and the schema
 * file must be tracked. releases/ and the baseline file may not be links or junctions.
 * An existing baseline is never papered over: same version with another hash is S2 and refused;
 * same version and hash is UNCHANGED (nothing written); a lower version is refused (a rollback of
 * the profile shape is a decision, not a snapshot); a higher one is written, S3 having passed.
 *
 * `deps` (tests): git(args, cwd) -> { status, stdout, stderr }, gates({ dir, config }) -> runGates'
 * { results, report, files }, now() -> Date, write(file, data). No console output, no exit code:
 * returns { ok, status: "written" | "unchanged" | "refused", line, reason?, path?, snapshot?, previous? }.
 */
function schemaSnapshot(dirArg, { stageVersion, stagedCommit } = {}, deps = {}) {
  const git = deps.git ?? runGit;
  const gates = deps.gates ?? runGates;
  const now = deps.now ?? (() => new Date());
  const write = deps.write ?? writeSnapshotFile;
  const refuse = (why) => ({ ok: false, status: "refused", reason: why, line: `${SCHEMA_SNAPSHOT_REFUSED} ${why}; nothing written.` });
  const dir = path.resolve(dirArg ?? path.resolve(HERE, "..", "..", "gamemaster"));
  const stageText = typeof stageVersion === "number" ? String(stageVersion) : stageVersion;

  if (typeof stageText !== "string" || !/^[1-9]\d*$/.test(stageText) || !Number.isSafeInteger(Number(stageText))) return refuse("--stage-version <n> must be the Published place version this build was staged as (a positive integer)");
  const stagedAs = Number(stageText);
  // A hex commit id only: a name such as HEAD or a branch would let the "staged" commit drift.
  if (typeof stagedCommit !== "string" || !/^[0-9a-fA-F]{7,64}$/.test(stagedCommit)) return refuse("--staged-commit <sha> must be the mirror commit that was staged (the hash roblox-publisher was given, 7-64 hex digits)");
  let config;
  try { config = readJson(path.join(dir, "foreman.json")); } catch { return refuse(`${path.join(dir, "foreman.json")} is not JSON`); }
  if (!config || typeof config !== "object") return refuse(`no foreman.json in ${dir}`);
  config = { ...config, srcDir: config.srcDir ?? "src-mirror" };
  const schemaRel = config.dataSchemaFile;
  if (typeof schemaRel !== "string" || schemaRel.trim() === "") return refuse("foreman.json sets no dataSchemaFile, so there is no saved-profile module to baseline");
  const schemaPath = path.resolve(dir, schemaRel);
  if (!fs.existsSync(schemaPath) || !fs.statSync(schemaPath).isFile()) return refuse(`dataSchemaFile ${schemaRel} does not exist`);
  const src = path.resolve(dir, config.srcDir);
  if (!fs.existsSync(src)) return refuse(`no mirror at ${src}`);
  let manifest;
  try { manifest = readJson(path.join(src, ".mirror-manifest.json")); } catch { return refuse(`${src}/.mirror-manifest.json is not JSON`); }
  if (!manifest) return refuse(`${src} has no .mirror-manifest.json (the mirror must be written by tools/mirror/write-mirror.mjs)`);
  if (manifest.complete !== true) return refuse(`the mirror is incomplete (${manifest.count ?? "?"}/${manifest.total ?? "?"} scripts); a baseline of half a mirror proves nothing`);

  // The baseline lives in this folder: never read or written through a link or junction.
  const snapPath = path.join(dir, SCHEMA_SNAPSHOT_REL);
  const lstat = (p) => { try { return fs.lstatSync(p); } catch { return null; } };
  for (const p of [path.dirname(snapPath), snapPath]) {
    if (lstat(p)?.isSymbolicLink()) return refuse(`${p} is a link or junction; the baseline must live in ${dir} itself`);
  }
  if (!within(pathIdentity(path.dirname(snapPath)), pathIdentity(dir))) return refuse(`${path.dirname(snapPath)} resolves outside ${dir}`);
  const snapExists = lstat(snapPath) !== null;

  // The baseline must be a commit: no local change to the mirror, the schema file or the recorded
  // baseline, untracked and ignored included.
  const slash = (p) => p.split(path.sep).join("/");
  const snapRel = slash(SCHEMA_SNAPSHOT_REL);
  const specs = [...new Set([config.srcDir, schemaRel].map(slash))];
  const status = git(["status", "--porcelain", "--untracked-files=all", "--ignored=matching", "--", ...specs], dir);
  if (status.status !== 0) return refuse(`git status failed in ${dir} (${status.stderr.trim().split("\n")[0] || `exit ${status.status}`}); the baseline must match a commit`);
  const dirty = status.stdout.split("\n").filter((l) => l.trim() !== "");
  if (dirty.length > 0) return refuse(`uncommitted changes under ${specs.join(", ")} (${dirty.length}: ${dirty.slice(0, 5).map((l) => l.trim()).join("; ")}${dirty.length > 5 ? "; ..." : ""}); commit the mirror first so the baseline matches a commit`);
  if (snapExists) {
    const snapStatus = git(["status", "--porcelain", "--untracked-files=all", "--ignored=matching", "--", snapRel], dir);
    if (snapStatus.status !== 0 || snapStatus.stdout.trim() !== "") return refuse(`the existing ${snapRel} is untracked or has uncommitted changes (${snapStatus.stdout.trim().split("\n")[0] || `git exit ${snapStatus.status}`}); commit or restore the existing baseline first`);
  }
  // git status is blind to assume-unchanged (lower-case tag) and skip-worktree (S) entries.
  const flagged = git(["ls-files", "-v", "--", ...specs, ...(snapExists ? [snapRel] : [])], dir);
  if (flagged.status !== 0) return refuse(`git ls-files failed in ${dir}; the baseline must match a commit`);
  const hidden = flagged.stdout.split("\n").filter((l) => l.trim() !== "" && (/^[a-z]/.test(l) || l.startsWith("S ")));
  if (hidden.length > 0) return refuse(`assume-unchanged or skip-worktree entries hide local changes (${hidden.length}: ${hidden.slice(0, 5).map((l) => l.trim()).join("; ")}); clear them (git update-index --no-assume-unchanged / --no-skip-worktree)`);
  if (git(["ls-files", "--error-unmatch", "--", slash(schemaRel)], dir).status !== 0) return refuse(`${schemaRel} is not tracked by git; the baseline must match a commit`);
  const head = git(["rev-parse", "--verify", "HEAD"], dir);
  const commit = head.stdout.trim();
  if (head.status !== 0 || !/^[0-9a-f]{40}(?:[0-9a-f]{24})?$/.test(commit)) return refuse("git rev-parse HEAD did not name a commit");

  // The staged commit: a real commit, HEAD or behind it, holding exactly HEAD's schema blob.
  const staged = git(["rev-parse", "--verify", "--quiet", `${stagedCommit.toLowerCase()}^{commit}`], dir);
  const stagedFull = staged.stdout.trim();
  if (staged.status !== 0 || !/^[0-9a-f]{40}(?:[0-9a-f]{24})?$/.test(stagedFull)) return refuse(`--staged-commit ${stagedCommit} does not name a commit in this repository`);
  const ancestor = git(["merge-base", "--is-ancestor", stagedFull, commit], dir);
  if (ancestor.status !== 0) return refuse(`the staged commit ${stagedFull} is not HEAD or an ancestor of it (${ancestor.status === 1 ? "not an ancestor" : `git exit ${ancestor.status}`})`);
  const blobAt = (rev) => { const r = git(["rev-parse", "--verify", "--quiet", `${rev}:./${slash(schemaRel)}`], dir); return r.status === 0 && r.stdout.trim() !== "" ? r.stdout.trim() : null; };
  const stagedBlob = blobAt(stagedFull);
  const headBlob = blobAt(commit);
  if (!stagedBlob) return refuse(`the staged commit ${stagedFull} has no ${schemaRel}`);
  if (!headBlob || stagedBlob !== headBlob) return refuse(`the schema at HEAD is not the staged one (${schemaRel}: blob ${stagedBlob.slice(0, 12)} at ${stagedFull.slice(0, 12)}, ${headBlob ? `blob ${headBlob.slice(0, 12)}` : "absent"} at HEAD); snapshot right after staging, or stage this build first`);
  const shown = git(["show", `${commit}:./${slash(schemaRel)}`], dir);
  if (shown.status !== 0) return refuse(`git show HEAD:${schemaRel} failed; the baseline must match a commit`);
  const committedHash = schemaHashOf(shown.stdout);

  // The same gates as mirror-gate; persist only when the build is otherwise shippable.
  let run;
  try { run = gates({ dir, config }); } catch (err) { return refuse(`the gates could not run (${err?.message ?? err})`); }
  const { results, report, files } = run;
  if (!files?.length) return refuse(`${src} holds no Luau files`);
  const idsOf = (list) => [...new Set(list.map((f) => `${f.id}${f.file ? ` ${f.file}` : ""}`))].slice(0, 8).join(", ");
  if (report.blocking.length > 0) return refuse(`the gates have ${report.blocking.length} blocking finding(s) (${idsOf(report.blocking)}); run mirror-gate and fix them first`);
  const guard = results.find((r) => r.gate === "schema-guard");
  if (!guard?.snapshot?.data || guard.stats?.skipped) return refuse("schema-guard did not run on the schema file");
  if (guard.findings.length > 0) return refuse(`schema-guard reports ${idsOf(guard.findings)}, whatever blockOn says`);
  const { version, hash } = guard.snapshot.data;
  if (!Number.isSafeInteger(version) || version < 0 || typeof hash !== "string" || !/^[0-9a-f]{16}$/.test(hash)) return refuse("schema-guard found no SCHEMA_VERSION or hash in the schema file");
  if (hash !== committedHash) return refuse(`the schema file on disk hashes ${hash} but HEAD's blob hashes ${committedHash} (assume-unchanged, skip-worktree or a git filter?); the baseline must match a commit`);

  let previous = null;
  try { previous = readJson(snapPath); } catch { return refuse(`the existing ${SCHEMA_SNAPSHOT_REL} is not JSON; restore it from git`); }
  if (snapExists && (previous === null || typeof previous !== "object" || Array.isArray(previous) || !Number.isSafeInteger(previous.version) || typeof previous.hash !== "string")) return refuse(`the existing ${SCHEMA_SNAPSHOT_REL} has no integer version and string hash; restore it from git`);
  if (previous && previous.version === version && previous.hash !== hash) return refuse(`S2: SCHEMA_VERSION is still ${version} but the schema hash moved ${previous.hash} -> ${hash}; bump SCHEMA_VERSION and add a migration from ${version}, never re-snapshot over it`);
  if (previous && previous.version === version) {
    return { ok: true, status: "unchanged", path: snapPath, snapshot: previous, previous,
      line: `SCHEMA SNAPSHOT UNCHANGED — v${version} ${hash} is already the baseline (stage v${previous.stageVersion ?? "?"}, commit ${previous.commit ?? "?"}); nothing written.` };
  }
  if (previous && version < previous.version) return refuse(`SCHEMA_VERSION went down ${previous.version} -> ${version}; saves already at v${previous.version} cannot be read by an older shape`);

  const snapshot = { version, hash, at: now().toISOString(), stageVersion: stagedAs, stagedCommit: stagedFull, commit, schemaFile: schemaRel };
  try { write(snapPath, snapshot); } catch (err) { return refuse(`could not write ${snapPath} (${err?.message ?? err})`); }
  return { ok: true, status: "written", path: snapPath, snapshot, previous,
    line: `SCHEMA SNAPSHOT WRITTEN — v${version} ${hash} (stage v${stagedAs}, commit ${commit}, staged commit ${stagedFull})${previous ? `, replacing v${previous.version} ${previous.hash}` : ""}` };
}

/** CLI: `schema-snapshot [dir] --stage-version <n> --staged-commit <sha>`. Refusals exit 2; usage errors throw (exit 1). */
function cmdSchemaSnapshot(args) {
  const rest = [...args];
  const dirArg = rest.length > 0 && !rest[0].startsWith("--") ? rest.shift() : undefined;
  const flags = parseFlags(rest, SCHEMA_SNAPSHOT_FLAGS, SCHEMA_SNAPSHOT_USAGE);
  const result = schemaSnapshot(dirArg, { stageVersion: flags["stage-version"], stagedCommit: flags["staged-commit"] });
  if (result.ok) console.log(result.line);
  else { console.error(result.line); process.exitCode = 2; }
  return result;
}

const PROBE = `
local n, parts = 0, 0
for _, inst in game:GetDescendants() do
	if inst:IsA("LuaSourceContainer") then n += 1 end
end
for _, inst in game:GetService("Workspace"):GetDescendants() do
	if inst:IsA("BasePart") then parts += 1 end
end
local helpers = game:GetService("ServerStorage"):FindFirstChild("AgentHelpers")
return {
	name = game.Name, placeId = game.PlaceId, gameId = game.GameId, placeVersion = game.PlaceVersion,
	scripts = n, parts = parts, agentHelpersPresent = helpers ~= nil,
	spawnLocations = #game:GetService("Workspace"):GetDescendants() > 0 and (function()
		local c = 0
		for _, inst in game:GetService("Workspace"):GetDescendants() do
			if inst:IsA("SpawnLocation") then c += 1 end
		end
		return c
	end)() or 0,
}
`;

const PROBE_USAGE = "usage: foreman.mjs probe --universe <id> --place <id> [--fingerprint <out.json>] [--version <n>] [--key <path>]";
const PROBE_FLAGS = Object.freeze(["universe", "place", "key", "fingerprint", "version"]);

/** --version for probe or stage-diff (`cmd`): undefined, or a positive safe integer written as
 * plain digits (a place version from Version History). Checked before the guard, so a bad value
 * never costs a lookup or a key read; lib/opencloud.mjs checks it again as digits. */
function versionFlag(flags, cmd) {
  if (flags.version === undefined) return undefined;
  const v = flags.version;
  if (typeof v !== "string" || !/^[1-9]\d*$/.test(v) || !Number.isSafeInteger(Number(v))) {
    throw new Error(`${cmd}: --version must be a positive integer (a place version from Version History)`);
  }
  return Number(v);
}

/**
 * Is the place the Luau task loaded the one asked for? null when it is, else the reason: the
 * loaded game.PlaceId / game.GameId must be the guard's pair, and with --version N,
 * game.PlaceVersion must be N (a version flag Open Cloud ignored would otherwise pass for a
 * pin). Takes the ids, never the key holder.
 */
function loadedPlaceProblem(loaded, universeId, placeId, placeVersion) {
  const show = (v) => JSON.stringify(v === undefined ? null : v);
  if (loaded?.placeId !== placeId || loaded?.gameId !== universeId) {
    return `loaded place ${show(loaded?.placeId)} of universe ${show(loaded?.gameId)}, asked for place ${placeId} of universe ${universeId}`;
  }
  if (placeVersion !== undefined && loaded?.placeVersion !== placeVersion) {
    return `loaded place version ${show(loaded?.placeVersion)}, asked for ${placeVersion}`;
  }
  return null;
}

/**
 * Prove what Open Cloud holds for a staged place, independent of who published
 * it (Foreman, or a human pressing Publish in Studio). Loads the place without
 * running its Scripts, so it can count and read, never observe behaviour.
 * The counts include scripts the engine inserts into every loaded place (the
 * PlayerModule tree and its siblings), so they never match Studio's: compare a
 * staged place with --fingerprint and stage-diff instead.
 */
async function cmdProbe(flags) {
  // The raw flag strings go to the guard as they are; only its canonical ids go on.
  if (typeof flags.universe !== "string" || typeof flags.place !== "string" || (flags.key !== undefined && typeof flags.key !== "string")) {
    throw new Error(PROBE_USAGE);
  }
  const placeVersion = versionFlag(flags, "probe");
  const keyPath = flags.key ? path.resolve(flags.key) : DEFAULT_KEY;
  if (flags.fingerprint !== undefined) return cmdProbeFingerprint(flags, keyPath, placeVersion);
  const stage = await loadStageKey(flags.universe, flags.place, keyPath, { purpose: "luau" });
  console.log(`probing universe ${stage.universeId} place ${stage.placeId}${placeVersion ? ` version ${placeVersion}` : ""} ...`);
  const { task, results, error } = await OC.runLuau(stage.key, stage.universeId, stage.placeId, PROBE, {
    timeoutSeconds: 120,
    placeVersion,
    onTick: (s) => process.stdout.write(`  state=${s.state}\n`),
  });
  if (task.state !== "COMPLETE") {
    console.error(`PROBE FAILED — task state ${task.state}`, error ? JSON.stringify(error) : "");
    process.exitCode = 3;
    return { ok: false };
  }
  const payload = Array.isArray(results) ? results[0] : results;
  console.log(JSON.stringify(payload, null, 2));
  const wrongPlace = loadedPlaceProblem(payload, stage.universeId, stage.placeId, placeVersion);
  if (wrongPlace) {
    console.error(`PROBE FAILED — ${OC.redactKeys(wrongPlace)}`);
    process.exitCode = 3;
    return { ok: false, payload };
  }
  console.log(`PROBE OK — place version ${payload?.placeVersion}, ${payload?.scripts} script(s), ${payload?.parts} part(s)${payload?.agentHelpersPresent ? " — WARNING: ServerStorage.AgentHelpers is still in the staged place" : ""}`);
  return { ok: true, payload };
}

/**
 * probe --fingerprint: the same guard path as probe (purpose "luau"), then
 * luau/fingerprint.luau instead of PROBE, and its JSON written to <out.json>.
 * The chunk returns one JSON string; request() redacted it as a string, and it is
 * redacted again after it is decoded here (a key written with \u escapes inside that
 * string only shows once it is decoded), so the file and the summary never hold it.
 * Nothing is written unless the fingerprint's meta names the guarded pair and, with
 * --version N, version N (loadedPlaceProblem). The file gets a `probe` record (via
 * "open-cloud", the guard's canonical ids, the pinned version or null, the time), which
 * stage-diff requires; any older file at <out.json> is removed first, so a failed run leaves
 * none behind to pass for this one.
 */
async function cmdProbeFingerprint(flags, keyPath, placeVersion) {
  if (typeof flags.fingerprint !== "string") throw new Error(PROBE_USAGE);
  const outPath = path.resolve(flags.fingerprint);
  // Before the guard, so a refusal costs no lookup and no key read.
  assertOutputPath("probe --fingerprint", outPath, [keyPath, DEFAULT_KEY, process.env.ROBLOX_OPENCLOUD_KEY_FILE, FINGERPRINT_LUAU, MIRROR_MANIFEST], "the output file cannot be the key file or an input");
  fs.rmSync(outPath, { force: true });
  const fingerprintChunk = fs.readFileSync(FINGERPRINT_LUAU, "utf8");
  const stage = await loadStageKey(flags.universe, flags.place, keyPath, { purpose: "luau" });
  console.log(`fingerprinting universe ${stage.universeId} place ${stage.placeId}${placeVersion ? ` version ${placeVersion}` : ""} ...`);
  const { task, results, error } = await OC.runLuau(stage.key, stage.universeId, stage.placeId, fingerprintChunk, {
    timeoutSeconds: 300,
    placeVersion,
    onTick: (s) => process.stdout.write(`  state=${s.state}\n`),
  });
  if (task.state !== "COMPLETE") {
    console.error(`PROBE FAILED — task state ${task.state}`, error ? JSON.stringify(error) : "");
    process.exitCode = 3;
    return { ok: false };
  }
  const returned = Array.isArray(results) ? results[0] : results;
  let fingerprint = null;
  try {
    // Decode, then redact the re-encoded text: every escape form is normalised first.
    const text = OC.redactKeys(JSON.stringify(parseFingerprint(typeof returned === "string" ? returned : "null", "the fingerprint result"), null, 2));
    fingerprint = { text, value: JSON.parse(text) };
  } catch (err) {
    console.error(`PROBE FAILED — luau/fingerprint.luau did not return one fingerprint JSON string (${OC.redactKeys(err?.message ?? err)})`);
    process.exitCode = 3;
    return { ok: false };
  }
  // Checked before the file is written: a fingerprint of another place or version is no proof.
  const wrongPlace = loadedPlaceProblem(fingerprint.value.meta, stage.universeId, stage.placeId, placeVersion);
  if (wrongPlace) {
    console.error(`PROBE FAILED — ${OC.redactKeys(wrongPlace)}`);
    process.exitCode = 3;
    return { ok: false };
  }
  const probe = { via: "open-cloud", universeId: stage.universeId, placeId: stage.placeId, version: placeVersion ?? null, at: new Date().toISOString() };
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  fs.writeFileSync(outPath, `${JSON.stringify({ ...fingerprint.value, probe }, null, 2)}\n`);
  const fp = fingerprint.value;
  const readable = fp.scripts.filter((s) => s.sourceReadable === true).length;
  const spawns = Array.isArray(fp.world?.spawns) ? fp.world.spawns.length : "?";
  console.log(`FINGERPRINT OK — place version ${fp.meta.placeVersion}, ${fp.scripts.length} script(s) (${readable} source-readable), workspace parts ${fp.world?.workspaceParts ?? "?"}, spawns ${spawns}, agentHelpers ${fp.world?.agentHelpers ?? "?"} -> ${OC.redactKeys(outPath)}`);
  return { ok: true, fingerprint: fp };
}

const STAGE_DIFF_USAGE = "usage: foreman.mjs stage-diff --fingerprint <cloud.json> --version <n> [--manifest <manifest.json>] [--studio <studio-fingerprint.json>] [--out <report.json>]";
const STAGE_DIFF_FLAGS = Object.freeze(["fingerprint", "version", "manifest", "studio", "out"]);

/**
 * Is the staged place the mirrored build? No network, no key: compares a fingerprint
 * of the stage target (probe --fingerprint --version <n>) with the committed mirror manifest
 * and, with --studio, with a fingerprint of the Studio session (lib/stage-diff.mjs). --version
 * <n> is required: the fingerprint must carry probe's record of the stage pair at <n>, else
 * PROVENANCE (DIFFERENT). Writes a JSON report (default: beside the fingerprint,
 * <name>.stage-diff.json) and exits 0 IDENTICAL, 2 DIFFERENT, 3 UNREADABLE, 4 ENGINE_CHANGED
 * (an engine default whose Source or attributes are not in lib/engine-defaults.json, or an
 * engine layout that is not the target's: a failed stage until a reviewed change lands). It
 * reads nothing inside T-Interactive/.secrets and never the key file.
 */
function cmdStageDiff(flags) {
  if (typeof flags.fingerprint !== "string") throw new Error(STAGE_DIFF_USAGE);
  for (const name of ["manifest", "studio", "out"]) {
    if (flags[name] !== undefined && typeof flags[name] !== "string") throw new Error(STAGE_DIFF_USAGE);
  }
  const version = versionFlag(flags, "stage-diff");
  if (version === undefined) throw new Error("stage-diff: --version <n> is required: the place version the fingerprint was probed at (probe --fingerprint --version <n>)");
  const cloudPath = path.resolve(flags.fingerprint);
  const manifestPath = flags.manifest ? path.resolve(flags.manifest) : MIRROR_MANIFEST;
  const studioPath = flags.studio ? path.resolve(flags.studio) : null;
  const outPath = flags.out ? path.resolve(flags.out) : `${cloudPath.replace(/\.json$/i, "")}.stage-diff.json`;
  const keyFiles = [DEFAULT_KEY, process.env.ROBLOX_OPENCLOUD_KEY_FILE].filter((k) => typeof k === "string" && k !== "");
  for (const [label, p] of [["--fingerprint", cloudPath], ["the mirror manifest", manifestPath], ["--studio", studioPath]]) {
    if (p && offLocalDrive(pathIdentity(p))) throw new Error(`stage-diff: ${label} must be on a local drive (no UNC or device path)`);
    if (p && (within(pathIdentity(p), pathIdentity(SECRETS_DIR)) || keyFiles.some((k) => sameFile(k, p)))) {
      throw new Error(`stage-diff: ${label} cannot be the key file or inside T-Interactive/.secrets`);
    }
  }
  assertOutputPath("stage-diff", outPath, [cloudPath, manifestPath, studioPath, MIRROR_MANIFEST, ...keyFiles], "--out must not overwrite one of its inputs, the committed mirror manifest or the key file");
  const readText = (p, label) => {
    // The path is not shown: a key pasted where a path belongs would be printed.
    if (!fs.existsSync(p)) throw new Error(`stage-diff: ${label} not found (path not shown)`);
    return fs.readFileSync(p, "utf8");
  };
  const cloud = parseFingerprint(readText(cloudPath, "--fingerprint"), "--fingerprint");
  let manifest;
  try { manifest = JSON.parse(readText(manifestPath, "mirror manifest").replace(/^﻿/, "")); } catch (err) {
    throw new Error(err?.message?.startsWith("stage-diff:") ? err.message : "stage-diff: the mirror manifest is not JSON");
  }
  const studio = studioPath ? parseFingerprint(readText(studioPath, "--studio"), "--studio") : null;
  const report = {
    at: new Date().toISOString(),
    inputs: { fingerprint: cloudPath, manifest: manifestPath, studio: studioPath, version },
    ...stageDiff({ cloud, manifest, studio, version }),
  };
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  fs.writeFileSync(outPath, `${JSON.stringify(report, null, 2)}\n`);
  for (const line of summaryLines(report, outPath)) console.log(line);
  process.exitCode = report.exitCode;
  return report;
}

/**
 * `--name value` pairs for probe or stage-diff. Refuses (`usage` plus why) a flag not in
 * `allowed`, a flag given twice and a stray argument, so a typo (`--studo`, `--verison`) can
 * never silently skip a comparison or a version pin. A flag with no value (the last argument,
 * one followed by another flag, or an empty string) is `true`, which every command refuses
 * where it expects a value. Never quotes a value; an unknown name only when it looks like one.
 */
function parseFlags(argv, allowed, usage) {
  const flags = {};
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (!arg.startsWith("--")) throw new Error(`${usage} (unexpected argument; value not shown)`);
    const name = arg.slice(2);
    if (!allowed.includes(name)) throw new Error(`${usage} (unknown flag ${/^[a-z][a-z-]{0,31}$/.test(name) ? `--${name}` : "(name not shown)"})`);
    if (Object.hasOwn(flags, name)) throw new Error(`${usage} (--${name} given twice)`);
    const next = argv[i + 1];
    if (next !== undefined && !next.startsWith("--")) { i++; flags[name] = next === "" ? true : next; } else flags[name] = true;
  }
  return flags;
}

function readJson(p) {
  return fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, "utf8")) : null;
}

/** Gate: is there a fresh, passing playtest for exactly the version we staged? */
function checkPlaytest(game, _stagedVersion) {
  if (game.config.playtestRequired === false) return { ok: true, why: "not required by game.json" };
  const rec = readJson(path.join(game.dir, "releases", "last-playtest.json"));
  if (!rec) return { ok: false, why: "no playtest has ever been recorded — see pipeline/PLAYTEST.md" };
  if (!rec.ok) return { ok: false, why: `the last playtest FAILED (${rec.failed} check(s))` };
  const currentHash = rbxlHash(game.dir);
  if (currentHash && rec.buildHash && rec.buildHash !== currentHash) {
    return { ok: false, why: `the playtest covers build ${rec.buildHash}, but ${currentHash} is what would ship — re-run it` };
  }
  if (!rec.buildHash) {
    return { ok: false, why: "the playtest record predates build hashing — re-run it" };
  }
  const maxAge = (game.config.playtestMaxAgeMinutes ?? 90) * 60000;
  const age = Date.now() - Date.parse(rec.at);
  if (age > maxAge) {
    return { ok: false, why: `the playtest is ${Math.round(age / 60000)} minutes old (limit ${maxAge / 60000})` };
  }
  return { ok: true, why: `passed ${rec.passed} check(s) on staged version ${rec.stagedVersion}` };
}

function cmdStatus(slug) {
  const game = loadGame(slug);
  const rel = path.join(game.dir, "releases");
  console.log(JSON.stringify({
    game: slug,
    config: game.config,
    releases: fs.existsSync(rel) ? fs.readdirSync(rel) : [],
  }, null, 2));
}

// For tests: the schema-snapshot core (git, gates, clock and writer injectable) and its writer.
export { schemaSnapshot, writeSnapshotFile, SCHEMA_SNAPSHOT_REFUSED, SCHEMA_SNAPSHOT_REL };

/** Is this file the program node was started with (the CLI), rather than a module a test imported?
 * pathIdentity resolves links, junctions and case, so a scratch copy or an aliased path still counts.
 * Dispatch is the default: only a test that imports this file and sets FOREMAN_NO_MAIN=1 skips it,
 * so an importing wrapper can never read a silent exit 0 as a passed gate. */
const IS_MAIN = typeof process.argv[1] === "string" && pathIdentity(process.argv[1]) === pathIdentity(fileURLToPath(import.meta.url));
const DISPATCH = IS_MAIN || process.env.FOREMAN_NO_MAIN !== "1";

if (DISPATCH) {
  const [cmd, slug, ...rest] = process.argv.slice(2);
  const force = rest.includes("--force");
  try {
    if (!cmd) { console.log(`usage: foreman.mjs <gate|fmt|build|stage|verify|playtest-record|ship|status> <game>\n       foreman.mjs mirror-gate [dir] [--allow-partial]\n       ${PROBE_USAGE.slice("usage: ".length)}\n       ${STAGE_DIFF_USAGE.slice("usage: ".length)}\n       ${SCHEMA_SNAPSHOT_USAGE.slice("usage: ".length)}`); process.exit(1); }
    const args = [slug, ...rest].filter((a) => a !== undefined);
    if (cmd === "mirror-gate") cmdMirrorGate(slug && !slug.startsWith("--") ? slug : undefined, { allowPartial: [slug, ...rest].includes("--allow-partial") });
    else if (cmd === "probe") await cmdProbe(parseFlags(args, PROBE_FLAGS, PROBE_USAGE));
    else if (cmd === "stage-diff") cmdStageDiff(parseFlags(args, STAGE_DIFF_FLAGS, STAGE_DIFF_USAGE));
    else if (cmd === "schema-snapshot") cmdSchemaSnapshot(args);
    else if (cmd === "gate") await cmdGate(slug);
    else if (cmd === "build") cmdBuild(slug, { project: rest.find((r) => r.endsWith(".json")) });
    else if (cmd === "stage") await cmdStage(slug);
    else if (cmd === "verify") await cmdVerify(slug);
    else if (cmd === "ship") await cmdShip(slug, { force });
    else if (cmd === "fmt") { const g = loadGame(slug); runStyluaFormat(g.dir, g.config.srcDir ?? "src"); console.log("formatted."); }
    else if (cmd === "playtest-record") cmdRecordPlaytest(slug, rest.find((r) => r.endsWith(".json")));
    else if (cmd === "status") cmdStatus(slug);
    else { console.error(`unknown command: ${cmd}`); process.exit(1); }
  } catch (err) {
    // Redacted: an error may quote a key this process loaded.
    const message = OC.redactKeys(err?.message ?? err);
    if (err instanceof StageGuardError) {
      console.error(`${REFUSAL_MARKER} ${message}`);
      process.exit(REFUSAL_EXIT_CODE);
    }
    console.error(`FOREMAN ERROR: ${message}`);
    process.exit(1);
  }
}
