// Tests for `foreman.mjs schema-snapshot` (schemaSnapshot in foreman.mjs) and its contract with
// schema-guard (lib/gates/schema-guard.mjs).
//
// The mirror path never persisted schema-guard's snapshot, so S2 (shape changed, version kept)
// and S3 (version raised, no migration for the old one) could never fire. schema-snapshot is the
// one writer. These tests drive it in-process on temporary mirrors (fixtures/mirror-clean plus a
// PlayerSchema module) with the REAL gates and a fake git (no repository needed), then prove:
//   - every refusal: nothing written, a "SCHEMA SNAPSHOT REFUSED —" line;
//   - the write (exact fields), the production writer on disk, and the idempotent UNCHANGED case;
//   - the integration: after a snapshot, schema-guard emits S2 / S3, and a "[1]" migration clears S3;
//   - mutation controls: each guard line removed from a scratch copy of foreman.mjs stops the
//     matching refusal (so these tests would notice it going), and each S2/S3 detection vanishes
//     without the recorded snapshot;
//   - real git in a throwaway repository under the temp folder (never this project's repository):
//     dirty, untracked, ignored, assume-unchanged, skip-worktree, a staged commit whose schema is not
//     HEAD's, a GIT_DIR pointing elsewhere, an uncommitted baseline, and the CLI success path;
//   - the CLI: exit 2 on refusal, never writes outside a git work tree, mirror-gate never writes it.
//
// Known equivalent or benign survivors (defense in depth behind a later refusal; no test needed):
// dropping --literal-pathspecs (the paths hold no glob characters); runGit mapping a spawn error to
// status 0 (the empty stdout is refused by the rev-parse check); narrowing the schema-guard-ran check
// to `!guard` (schema-guard only skips without dataSchemaFile, refused earlier, and S0 is blocking).
// Several refusals are killed by their message fragment or an uncaught crash rather than by a write;
// checkRefused matches the fragment, so those mutants still fail this suite.
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import crypto from "node:crypto";
import { spawnSync } from "node:child_process";
import { fileURLToPath, pathToFileURL } from "node:url";
import * as schemaGuard from "../lib/gates/schema-guard.mjs";

// Importing foreman.mjs must not run a command: FOREMAN_NO_MAIN=1 is the tests' opt-out (without it,
// an importing wrapper still dispatches, so it can never read a silent exit 0 as a pass). Set before
// the dynamic import; a static import would be hoisted above it.
process.env.FOREMAN_NO_MAIN = "1";
const { schemaSnapshot, writeSnapshotFile, SCHEMA_SNAPSHOT_REFUSED, SCHEMA_SNAPSHOT_REL } = await import("../foreman.mjs");

const HERE = path.dirname(fileURLToPath(import.meta.url));
const PIPELINE = path.resolve(HERE, "..");
const FOREMAN = path.join(PIPELINE, "foreman.mjs");
const FIXTURE = path.join(HERE, "fixtures", "mirror-clean");
const GAMEMASTER = path.resolve(PIPELINE, "..", "..", "gamemaster");
const SCHEMA_REL = "src-mirror/ServerScriptService/Services/PlayerSchema.luau";
const SHA = "30c16f5" + "0123456789abcdef0123456789abcdef0";      // HEAD
const STAGED = "a5bcaee" + "fedcba9876543210fedcba9876543210f";   // the staged mirror commit
const STAGED_SHORT = STAGED.slice(0, 7);
const NOW = () => new Date("2026-09-28T12:00:00.000Z");

let failures = 0;
function check(label, cond, extra = "") {
  if (cond) console.log(`  PASS  ${label}`);
  else { console.log(`  FAIL  ${label} ${extra}`); failures++; }
}

// ---------------------------------------------------------------------------------------------
// Schema texts (stylua- and selene-clean, like the real PlayerSchema.luau).
const schemaText = ({ version = 1, best = false, migrationKey = null } = {}) => [
  "--!strict",
  "-- PlayerSchema (test fixture): the saved player-profile shape only.",
  "",
  `local SCHEMA_VERSION = ${version}`,
  "",
  "export type Profile = {",
  "\tSCHEMA_VERSION: number,",
  "\tclicks: number,",
  ...(best ? ["\tbest: number,"] : []),
  "}",
  "",
  "local DEFAULTS: Profile = {",
  "\tSCHEMA_VERSION = SCHEMA_VERSION,",
  "\tclicks = 0,",
  ...(best ? ["\tbest = 0,"] : []),
  "}",
  "",
  ...(migrationKey === null
    ? ["local MIGRATIONS: { [number]: (any) -> any } = {}"]
    : [
      "local MIGRATIONS: { [number]: (any) -> any } = {",
      `\t[${migrationKey}] = function(profile: any): any`,
      "\t\tprofile.best = 0",
      "\t\tprofile.SCHEMA_VERSION = SCHEMA_VERSION",
      "\t\treturn profile",
      "\tend,",
      "}",
    ]),
  "",
  "return table.freeze({",
  "\tSCHEMA_VERSION = SCHEMA_VERSION,",
  "\tDEFAULTS = DEFAULTS,",
  "\tMIGRATIONS = MIGRATIONS,",
  "})",
  "",
].join("\n");
const V1 = schemaText();
const V1_CHANGED = schemaText({ best: true });
const V2_NO_MIGRATION = schemaText({ version: 2, best: true });
const V2_MIGRATION = schemaText({ version: 2, best: true, migrationKey: 1 });
const V2_WRONG_KEY = schemaText({ version: 2, best: true, migrationKey: 2 });
const hashOf = (text) => crypto.createHash("sha256").update(text).digest("hex").slice(0, 16);

// ---------------------------------------------------------------------------------------------
const tmpRoots = [];
/** A temporary Game Master folder: foreman.json, selene/stylua config, a complete mirror of
 * fixtures/mirror-clean plus PlayerSchema.luau, and optionally a recorded snapshot. */
function makeMirror({ schema = V1, config = {}, manifest = { complete: true }, snapshot = null, extra = {} } = {}) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "ti-schema-snapshot-"));
  tmpRoots.push(dir);
  for (const f of ["selene.toml", "stylua.toml"]) fs.copyFileSync(path.join(GAMEMASTER, f), path.join(dir, f));
  const cfg = { name: "schema-snapshot test", srcDir: "src-mirror", blockOn: ["critical", "high"], dataSchemaFile: SCHEMA_REL, ...config };
  for (const k of Object.keys(cfg)) if (cfg[k] === undefined) delete cfg[k];
  fs.writeFileSync(path.join(dir, "foreman.json"), JSON.stringify(cfg, null, 2));
  const src = path.join(dir, "src-mirror");
  fs.cpSync(FIXTURE, src, { recursive: true });
  if (schema !== null) {
    fs.mkdirSync(path.dirname(path.join(dir, SCHEMA_REL)), { recursive: true });
    fs.writeFileSync(path.join(dir, SCHEMA_REL), schema);
  }
  for (const [rel, text] of Object.entries(extra)) fs.writeFileSync(path.join(src, rel), text);
  if (manifest !== null) {
    const body = typeof manifest === "string" ? manifest : JSON.stringify({ format: "t-interactive-mirror/1", at: "2026-09-28T00:00:00Z", place: { name: "Fixture" }, count: 5, total: 5, ...manifest }, null, 2);
    fs.writeFileSync(path.join(src, ".mirror-manifest.json"), body);
  }
  if (snapshot !== null) {
    fs.mkdirSync(path.join(dir, "releases"), { recursive: true });
    fs.writeFileSync(path.join(dir, SCHEMA_SNAPSHOT_REL), typeof snapshot === "string" ? snapshot : JSON.stringify(snapshot, null, 2));
  }
  return dir;
}
const setSchema = (dir, text) => fs.writeFileSync(path.join(dir, SCHEMA_REL), text);
const snapFile = (dir) => path.join(dir, SCHEMA_SNAPSHOT_REL);
const bytesOf = (p) => (fs.existsSync(p) ? fs.readFileSync(p) : null);
const sameBytes = (a, b) => (a === null && b === null) || (a !== null && b !== null && Buffer.compare(a, b) === 0);
const SNAP_REL = "releases/.schema-snapshot.json";

/**
 * A git that needs no repository. status: the output/exit for the mirror and schema file;
 * snapStatus: the output for the recorded baseline; lsv: `ls-files -v` output (default: every
 * spec tagged H); tracked: the schema file is tracked; head / staged: what HEAD and `<sha>^{commit}`
 * resolve to (null: they do not); ancestor: merge-base --is-ancestor's exit; headBlob / stagedBlob:
 * the schema blob id at each (null: absent); shown: `git show HEAD:<schema>` (default: the file on
 * disk, as a clean work tree would give; null: git show fails).
 */
function fakeGit({ status = "", statusExit = 0, snapStatus = "", lsv = undefined, lsvExit = 0, tracked = true, head = SHA, staged = STAGED,
  ancestor = 0, headBlob = "b1ob0000", stagedBlob = "b1ob0000", shown = undefined } = {}) {
  const calls = [];
  const ok = (stdout) => ({ status: 0, stdout, stderr: "" });
  const git = (args, cwd) => {
    calls.push({ args, cwd });
    const specs = args.slice(args.indexOf("--") + 1);
    if (args[0] === "status") {
      if (specs.length === 1 && specs[0] === SNAP_REL) return ok(snapStatus);
      return statusExit === 0 ? ok(status) : { status: statusExit, stdout: "", stderr: "fatal: not a git repository (or any of the parent directories): .git\n" };
    }
    if (args[0] === "ls-files" && args[1] === "-v") return lsvExit === 0 ? ok(lsv ?? specs.map((s) => `H ${s}\n`).join("")) : { status: lsvExit, stdout: "", stderr: "fatal\n" };
    if (args[0] === "ls-files") return tracked ? ok(`${args.at(-1)}\n`) : { status: 1, stdout: "", stderr: "error: pathspec did not match any file(s) known to git\n" };
    if (args[0] === "rev-parse") {
      const rev = args.at(-1);
      const none = { status: 128, stdout: "", stderr: "fatal: Needed a single revision\n" };
      if (rev === "HEAD") return head === null ? none : ok(`${head}\n`);
      if (rev.endsWith("^{commit}")) return staged === null ? { status: 1, stdout: "", stderr: "" } : ok(`${staged}\n`);
      if (rev.includes(":./")) {
        const at = rev.slice(0, rev.indexOf(":./"));
        const blob = at === head ? headBlob : stagedBlob;
        return blob === null ? { status: 1, stdout: "", stderr: "" } : ok(`${blob}\n`);
      }
      return none;
    }
    if (args[0] === "merge-base") return { status: ancestor, stdout: "", stderr: ancestor > 1 ? "fatal: bad object\n" : "" };
    if (args[0] === "show") {
      if (shown === null) return { status: 128, stdout: "", stderr: "fatal: path does not exist\n" };
      if (shown !== undefined) return ok(shown);
      const rel = args.at(-1).slice(args.at(-1).indexOf(":./") + 3);
      return ok(fs.readFileSync(path.join(cwd, rel), "utf8"));
    }
    return { status: 1, stdout: "", stderr: `unexpected git ${args.join(" ")}` };
  };
  git.calls = calls;
  return git;
}

/** Run schemaSnapshot (from `mod`, default the real foreman.mjs) with a fake git, a fixed clock and
 * a writer that counts its calls and writes the real file. deps.staged is the --staged-commit value
 * (default the short staged hash; MISSING leaves it out); the rest of deps goes to schemaSnapshot. */
const MISSING = Symbol("flag not given");
function snap(dir, stageVersion = 105, deps = {}, mod = null) {
  const { staged = STAGED_SHORT, ...rest } = deps;
  const writes = [];
  const write = (file, data) => {
    writes.push({ file, data });
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, `${JSON.stringify(data, null, 2)}\n`);
  };
  const fn = mod?.schemaSnapshot ?? schemaSnapshot;
  const r = fn(dir, { stageVersion: stageVersion === MISSING ? undefined : stageVersion, stagedCommit: staged === MISSING ? undefined : staged },
    { git: fakeGit(), now: NOW, write, ...rest });
  return { ...r, writes };
}
const show = (r) => `status=${r.status} line=${r.line}`;

/** A refusal: the marker line, the reason fragment, no write call, the snapshot file untouched. */
function checkRefused(label, dir, run, frag) {
  const before = bytesOf(snapFile(dir));
  const r = run();
  check(`${label} -> REFUSED, nothing written`,
    r.ok === false && r.status === "refused" && r.line.startsWith(`${SCHEMA_SNAPSHOT_REFUSED} `) && r.line.includes(frag)
      && (r.writes ?? []).length === 0 && sameBytes(before, bytesOf(snapFile(dir))), show(r));
  return r;
}

// Gate results as runGates returns them, for the checks that must hold even if a gate misbehaves.
// The default hash is V1's, which the default fake git's `show` gives for a V1 mirror.
const forgedGates = ({ version = 1, hash = hashOf(V1), findings = [], files = [{ path: "x" }], guard = true } = {}) => () => ({
  results: guard ? [{ gate: "schema-guard", stats: { version, hash }, snapshot: { path: "ignored", data: { version, hash, at: "x" } }, findings }] : [],
  report: { blocking: [], findings, counts: {} },
  files,
});
const guardOn = (dir) => schemaGuard.run({ files: [], gameDir: dir, config: { dataSchemaFile: SCHEMA_REL } });
const ids = (g) => g.findings.map((f) => `${f.id}:${f.severity}`).join(",");

const cleanupRoots = () => { for (const d of tmpRoots) fs.rmSync(d, { recursive: true, force: true }); };
try {
  // -------------------------------------------------------------------------------------------
  console.log("foreman.mjs is importable (FOREMAN_NO_MAIN=1 and not the main module: no command runs)");
  check("schemaSnapshot is exported and importing foreman.mjs ran no command", typeof schemaSnapshot === "function" && SCHEMA_SNAPSHOT_REFUSED === "SCHEMA SNAPSHOT REFUSED —");
  check("the snapshot path is the one schema-guard reads", SCHEMA_SNAPSHOT_REL.split(path.sep).join("/") === "releases/.schema-snapshot.json");
  {
    const url = pathToFileURL(FOREMAN).href;
    const env = { ...process.env };
    delete env.FOREMAN_NO_MAIN;
    const wrapped = spawnSync(process.execPath, ["--input-type=module", "-e", `await import(${JSON.stringify(url)});`], { encoding: "utf8", env, timeout: 60000 });
    check("an importing wrapper without FOREMAN_NO_MAIN still dispatches (usage, exit 1: never a silent exit 0)",
      wrapped.status === 1 && wrapped.stdout.includes("usage: foreman.mjs"), `status=${wrapped.status} ${wrapped.stdout}${wrapped.stderr}`.slice(0, 400));
    const optedOut = spawnSync(process.execPath, ["--input-type=module", "-e", `await import(${JSON.stringify(url)});`], { encoding: "utf8", env: { ...env, FOREMAN_NO_MAIN: "1" }, timeout: 60000 });
    check("  control: with FOREMAN_NO_MAIN=1 the same import runs nothing (exit 0, no output)", optedOut.status === 0 && optedOut.stdout === "", `status=${optedOut.status} ${optedOut.stdout}`);
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nthe write (control for every refusal below: this exact setup succeeds)");
  {
    const dir = makeMirror();
    const git = fakeGit();
    const r = snap(dir, 105, { git });
    const want = { version: 1, hash: hashOf(V1), at: NOW().toISOString(), stageVersion: 105, stagedCommit: STAGED, commit: SHA, schemaFile: SCHEMA_REL };
    const onDisk = JSON.parse(fs.readFileSync(snapFile(dir), "utf8"));
    check("a clean, committed, gate-passing mirror is WRITTEN", r.ok === true && r.status === "written" && r.writes.length === 1, show(r));
    check("the success line names version, hash, stage version, HEAD and the staged commit",
      r.line === `SCHEMA SNAPSHOT WRITTEN — v1 ${hashOf(V1)} (stage v105, commit ${SHA}, staged commit ${STAGED})`, r.line);
    check("the file holds exactly { version, hash, at, stageVersion, stagedCommit, commit, schemaFile }",
      JSON.stringify(onDisk) === JSON.stringify(want), JSON.stringify(onDisk));
    check("the hash is schema-guard's (sha256 of the file text, 16 hex)", onDisk.hash === guardOn(dir).stats.hash);
    check("schema-guard reads the written file back as its previous baseline, with no finding",
      (() => { const g = guardOn(dir); return g.findings.length === 0 && g.stats.previous?.version === 1 && g.stats.previous?.hash === hashOf(V1); })());
    const status = git.calls.find((c) => c.args[0] === "status");
    check("git status covers the mirror and the schema file, untracked and ignored included, in the mirror folder",
      JSON.stringify(status?.args) === JSON.stringify(["status", "--porcelain", "--untracked-files=all", "--ignored=matching", "--", "src-mirror", SCHEMA_REL]) && status?.cwd === dir, JSON.stringify(status));
    check("no baseline yet: git status is not asked about it",
      !git.calls.some((c) => c.args[0] === "status" && c.args.at(-1) === SNAP_REL));
    const joined = git.calls.map((c) => c.args.join(" "));
    check("git ls-files -v looks for assume-unchanged / skip-worktree over the mirror and schema file", joined.includes(`ls-files -v -- src-mirror ${SCHEMA_REL}`), joined.join(" | "));
    check("git ls-files proves the schema file is tracked; rev-parse HEAD names the commit",
      joined.includes(`ls-files --error-unmatch -- ${SCHEMA_REL}`) && joined.includes("rev-parse --verify HEAD"));
    check("the staged commit is resolved as a commit, checked as an ancestor of HEAD, and its schema blob compared with HEAD's",
      joined.includes(`rev-parse --verify --quiet ${STAGED_SHORT}^{commit}`) && joined.includes(`merge-base --is-ancestor ${STAGED} ${SHA}`)
        && joined.includes(`rev-parse --verify --quiet ${STAGED}:./${SCHEMA_REL}`) && joined.includes(`rev-parse --verify --quiet ${SHA}:./${SCHEMA_REL}`)
        && joined.includes(`show ${SHA}:./${SCHEMA_REL}`), joined.join(" | "));
    check("a numeric stage version works the same", snap(makeMirror(), 7).line.includes("(stage v7,"));
    check("an upper-case staged hash is accepted and asked lower-case", (() => {
      const g = fakeGit();
      const r2 = snap(makeMirror(), 105, { git: g, staged: STAGED_SHORT.toUpperCase() });
      return r2.status === "written" && g.calls.some((c) => c.args.join(" ") === `rev-parse --verify --quiet ${STAGED_SHORT}^{commit}`);
    })());
    check("HEAD itself may be the staged commit", snap(makeMirror(), 105, { git: fakeGit({ staged: SHA }), staged: SHA }).line.includes(`staged commit ${SHA}`));

    console.log("\nthe idempotent case");
    const bytes = bytesOf(snapFile(dir));
    const again = snap(dir, 106, { now: () => new Date("2027-01-01T00:00:00Z") });
    check("same version and hash -> UNCHANGED, exit ok, no write, bytes identical",
      again.ok === true && again.status === "unchanged" && again.writes.length === 0 && sameBytes(bytes, bytesOf(snapFile(dir))), show(again));
    check("the UNCHANGED line names the recorded stage version and commit",
      again.line === `SCHEMA SNAPSHOT UNCHANGED — v1 ${hashOf(V1)} is already the baseline (stage v105, commit ${SHA}); nothing written.`, again.line);
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nthe production writer (no injected write): the file schema-guard reads is really on disk");
  {
    const dir = makeMirror();
    const r = schemaSnapshot(dir, { stageVersion: 105, stagedCommit: STAGED_SHORT }, { git: fakeGit(), now: NOW });
    const onDisk = fs.existsSync(snapFile(dir)) ? JSON.parse(fs.readFileSync(snapFile(dir), "utf8")) : null;
    check("WRITTEN by writeSnapshotFile: the exact fields are on disk", r.status === "written"
      && JSON.stringify(onDisk) === JSON.stringify({ version: 1, hash: hashOf(V1), at: NOW().toISOString(), stageVersion: 105, stagedCommit: STAGED, commit: SHA, schemaFile: SCHEMA_REL }), `${show(r)} ${JSON.stringify(onDisk)}`);
    const left = fs.existsSync(path.join(dir, "releases")) ? fs.readdirSync(path.join(dir, "releases")) : [];
    check("releases/ holds only .schema-snapshot.json (the temp file was renamed away)", JSON.stringify(left) === JSON.stringify([".schema-snapshot.json"]), JSON.stringify(left));
    setSchema(dir, V1_CHANGED);
    check("and schema-guard bites on that file (S2)", ids(guardOn(dir)) === "S2:critical", ids(guardOn(dir)));

    const blocked = makeMirror();
    const target = path.join(blocked, "releases", ".schema-snapshot.json");
    fs.mkdirSync(path.join(target, "occupied"), { recursive: true });
    let threw = false;
    try { writeSnapshotFile(target, { version: 1 }); } catch { threw = true; }
    check("a failed rename throws and leaves no .tmp behind for `git add -A`",
      threw && JSON.stringify(fs.readdirSync(path.join(blocked, "releases"))) === JSON.stringify([".schema-snapshot.json"]), JSON.stringify(fs.readdirSync(path.join(blocked, "releases"))));
    const failing = makeMirror();
    checkRefused("the writer throws -> REFUSED (could not write), not a crash", failing,
      () => snap(failing, 105, { write: () => { throw new Error("disk full"); } }), "could not write");
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nrefusals (each changes one thing from the control)");
  for (const [label, value] of [["missing", MISSING], ["empty", ""], ["valueless flag (true)", true], ["0", "0"], ["-1", "-1"], ["1.5", "1.5"], ["abc", "abc"],
    ["leading zero", "0105"], ["unsafe integer", "99999999999999999999"], ["number 0", 0], ["number 1.5", 1.5], ["105 with spaces", " 105 "]]) {
    const dir = makeMirror();
    checkRefused(`--stage-version ${label}`, dir, () => snap(dir, value), "--stage-version <n> must be");
  }
  for (const [label, value] of [["missing", MISSING], ["empty", ""], ["valueless flag (true)", true], ["HEAD (a name, not a hash)", "HEAD"], ["master", "master"],
    ["6 hex digits", "a5bcae"], ["non-hex", "a5bcaeg"], ["65 hex digits", "a".repeat(65)], ["with a suffix", `${STAGED_SHORT}^`]]) {
    const dir = makeMirror();
    checkRefused(`--staged-commit ${label}`, dir, () => snap(dir, 105, { staged: value }), "--staged-commit <sha> must be");
  }
  {
    const dir = makeMirror({ config: { dataSchemaFile: undefined } });
    checkRefused("dataSchemaFile unset", dir, () => snap(dir), "sets no dataSchemaFile");
    const blank = makeMirror({ config: { dataSchemaFile: "" } });
    checkRefused("dataSchemaFile empty", blank, () => snap(blank), "sets no dataSchemaFile");
    const missing = makeMirror({ schema: null });
    checkRefused("dataSchemaFile names a missing file", missing, () => snap(missing), `dataSchemaFile ${SCHEMA_REL} does not exist`);
    const folder = makeMirror({ config: { dataSchemaFile: "src-mirror/ServerScriptService/Services" } });
    checkRefused("dataSchemaFile names a folder", folder, () => snap(folder), "dataSchemaFile src-mirror/ServerScriptService/Services does not exist");
    const noCfg = makeMirror();
    fs.rmSync(path.join(noCfg, "foreman.json"));
    checkRefused("no foreman.json", noCfg, () => snap(noCfg), "no foreman.json");
    const badCfg = makeMirror();
    fs.writeFileSync(path.join(badCfg, "foreman.json"), "{ not json");
    checkRefused("foreman.json is not JSON", badCfg, () => snap(badCfg), "foreman.json is not JSON");
  }
  {
    const absent = makeMirror({ config: { srcDir: "no-such-mirror" } });
    checkRefused("the mirror folder is absent", absent, () => snap(absent), "no mirror at");
    const noManifest = makeMirror({ manifest: null });
    checkRefused("the mirror has no .mirror-manifest.json", noManifest, () => snap(noManifest), "has no .mirror-manifest.json");
    const badManifest = makeMirror({ manifest: "{ not json" });
    checkRefused("the manifest is not JSON", badManifest, () => snap(badManifest), ".mirror-manifest.json is not JSON");
    const partial = makeMirror({ manifest: { complete: false, count: 3, total: 5 } });
    checkRefused("the mirror is incomplete (complete false)", partial, () => snap(partial), "the mirror is incomplete (3/5 scripts)");
    const unmarked = makeMirror({ manifest: { complete: undefined } });
    checkRefused("the manifest does not say complete", unmarked, () => snap(unmarked), "the mirror is incomplete");
  }
  {
    const dir = makeMirror();
    checkRefused("uncommitted change to the schema file", dir, () => snap(dir, 105, { git: fakeGit({ status: ` M gamemaster/${SCHEMA_REL}\n` }) }), "uncommitted changes under src-mirror");
    checkRefused("an untracked file in the mirror", dir, () => snap(dir, 105, { git: fakeGit({ status: "?? gamemaster/src-mirror/New.luau\n" }) }), "uncommitted changes");
    checkRefused("an ignored file in the mirror (the gates would read it)", dir, () => snap(dir, 105, { git: fakeGit({ status: "!! gamemaster/src-mirror/Extra.server.luau\n" }) }), "uncommitted changes");
    checkRefused("git status fails (not a work tree)", dir, () => snap(dir, 105, { git: fakeGit({ statusExit: 128 }) }), "git status failed");
    checkRefused("git cannot start", dir, () => snap(dir, 105, { git: () => ({ status: null, stdout: "", stderr: "spawn git ENOENT" }) }), "git status failed");
    checkRefused("an assume-unchanged entry (lower-case tag)", dir, () => snap(dir, 105, { git: fakeGit({ lsv: `H src-mirror/A.luau\nh ${SCHEMA_REL}\n` }) }), "assume-unchanged or skip-worktree");
    checkRefused("a skip-worktree entry (S)", dir, () => snap(dir, 105, { git: fakeGit({ lsv: `S ${SCHEMA_REL}\n` }) }), "assume-unchanged or skip-worktree");
    checkRefused("git ls-files -v fails", dir, () => snap(dir, 105, { git: fakeGit({ lsvExit: 128 }) }), "git ls-files failed");
    checkRefused("the schema file is not tracked", dir, () => snap(dir, 105, { git: fakeGit({ tracked: false }) }), "is not tracked by git");
    checkRefused("HEAD does not resolve", dir, () => snap(dir, 105, { git: fakeGit({ head: null }) }), "did not name a commit");
    checkRefused("HEAD is not a hash", dir, () => snap(dir, 105, { git: fakeGit({ head: "main" }) }), "did not name a commit");
    checkRefused("the staged commit does not resolve", dir, () => snap(dir, 105, { git: fakeGit({ staged: null }) }), `--staged-commit ${STAGED_SHORT} does not name a commit`);
    checkRefused("the staged commit is not an ancestor of HEAD", dir, () => snap(dir, 105, { git: fakeGit({ ancestor: 1 }) }), "is not HEAD or an ancestor of it (not an ancestor)");
    checkRefused("merge-base fails", dir, () => snap(dir, 105, { git: fakeGit({ ancestor: 128 }) }), "is not HEAD or an ancestor of it (git exit 128)");
    checkRefused("the staged commit has no schema file", dir, () => snap(dir, 105, { git: fakeGit({ stagedBlob: null }) }), "has no src-mirror");
    checkRefused("HEAD's schema blob is not the staged one (the drift: M4 shape committed after staging)", dir,
      () => snap(dir, 105, { git: fakeGit({ headBlob: "b1ob1111" }) }), "the schema at HEAD is not the staged one");
    checkRefused("HEAD has no schema file", dir, () => snap(dir, 105, { git: fakeGit({ headBlob: null }) }), "the schema at HEAD is not the staged one");
    checkRefused("git show HEAD:<schema> fails", dir, () => snap(dir, 105, { git: fakeGit({ shown: null }) }), "git show HEAD:");
    checkRefused("the schema file on disk is not HEAD's blob (assume-unchanged or a filter slipped bytes in)", dir,
      () => snap(dir, 105, { git: fakeGit({ shown: V1_CHANGED }) }), "HEAD's blob hashes");
  }
  {
    // remote-audit R1 (high): a handler nobody fires, the shape tests/mirror.test.mjs uses.
    const orphan = "--!strict\nlocal ReplicatedStorage = game:GetService(\"ReplicatedStorage\")\nlocal remotes = ReplicatedStorage:WaitForChild(\"Remotes\")\n"
      + "remotes.Admin_Grant.OnServerEvent:Connect(function(player: Player, amount: number)\n\tprint(player, amount)\nend)\n";
    const bad = makeMirror({ extra: { "ServerScriptService/AdminGrant.server.luau": orphan } });
    checkRefused("a blocking gate finding (R1 orphan handler)", bad, () => snap(bad), "R1 ServerScriptService");
    const noVersion = makeMirror({ schema: V1.replace("local SCHEMA_VERSION = 1", "local VERSION = 1") });
    checkRefused("no SCHEMA_VERSION (S1, blocking)", noVersion, () => snap(noVersion), "S1");
    const noVersionUnblocked = makeMirror({ schema: V1.replace("local SCHEMA_VERSION = 1", "local VERSION = 1"), config: { blockOn: [] } });
    checkRefused("S1 with blockOn [] (schema-guard findings refuse whatever blockOn says)", noVersionUnblocked, () => snap(noVersionUnblocked), "schema-guard reports S1");
    const s3Unblocked = makeMirror({ schema: V2_NO_MIGRATION, config: { blockOn: [] }, snapshot: { version: 1, hash: hashOf(V1) } });
    checkRefused("S3 with blockOn [] (still refused)", s3Unblocked, () => snap(s3Unblocked), "schema-guard reports S3");
    const corrupt = makeMirror({ snapshot: "{ half a baseline" });
    checkRefused("an existing snapshot that is not JSON (the gates cannot run)", corrupt, () => snap(corrupt), "the gates could not run");
    const malformed = makeMirror({ snapshot: { version: "1", hash: hashOf(V1) } });
    checkRefused("an existing snapshot with a string version", malformed, () => snap(malformed), "has no integer version and string hash");
    const literalNull = makeMirror({ snapshot: "null" });
    checkRefused("an existing snapshot holding the literal null (never read as 'no baseline')", literalNull, () => snap(literalNull), "has no integer version and string hash");
    const array = makeMirror({ snapshot: "[]" });
    checkRefused("an existing snapshot holding an array", array, () => snap(array), "has no integer version and string hash");
    const uncommitted = makeMirror({ snapshot: { version: 1, hash: hashOf(V1) } });
    checkRefused("an existing baseline that is untracked", uncommitted, () => snap(uncommitted, 105, { git: fakeGit({ snapStatus: `?? gamemaster/${SNAP_REL}\n` }) }), "commit or restore the existing baseline first");
    checkRefused("an existing baseline with an uncommitted hand edit", uncommitted, () => snap(uncommitted, 105, { git: fakeGit({ snapStatus: ` M gamemaster/${SNAP_REL}\n` }) }), "commit or restore the existing baseline first");
    checkRefused("an existing baseline marked assume-unchanged", uncommitted, () => snap(uncommitted, 105, { git: fakeGit({ lsv: `H src-mirror/A.luau\nh ${SNAP_REL}\n` }) }), "assume-unchanged or skip-worktree");
    const down = makeMirror({ snapshot: { version: 2, hash: hashOf(V2_MIGRATION) } });
    checkRefused("SCHEMA_VERSION lower than the recorded baseline", down, () => snap(down), "SCHEMA_VERSION went down 2 -> 1");
    check("  control: schema-guard itself has no finding for the rollback (the command's check is the only guard)", guardOn(down).findings.length === 0);
  }
  {
    // releases/ as a junction (Node reports junctions as symbolic links): nothing may land outside.
    const outside = fs.mkdtempSync(path.join(os.tmpdir(), "ti-schema-snapshot-outside-"));
    tmpRoots.push(outside);
    const linked = makeMirror();
    fs.symlinkSync(outside, path.join(linked, "releases"), "junction");
    const r = snap(linked);
    check("releases/ is a link or junction -> REFUSED, nothing written in the folder it points to",
      r.status === "refused" && r.line.includes("is a link or junction") && r.writes.length === 0 && fs.readdirSync(outside).length === 0, show(r));
    const fileLinked = makeMirror();
    fs.mkdirSync(path.join(fileLinked, "releases"));
    const realBaseline = path.join(outside, "elsewhere.json");
    fs.writeFileSync(realBaseline, JSON.stringify({ version: 1, hash: hashOf(V1) }));
    let linkedFile = true;
    try { fs.symlinkSync(realBaseline, snapFile(fileLinked), "file"); } catch { linkedFile = false; }
    if (linkedFile) checkRefused("the baseline file is a symbolic link", fileLinked, () => snap(fileLinked), "is a link or junction");
    else console.log("  SKIP  the baseline file is a symbolic link (this account cannot create file symlinks)");
  }
  {
    const s2 = makeMirror({ schema: V1_CHANGED, snapshot: { version: 1, hash: hashOf(V1), stageVersion: 105 } });
    checkRefused("same version, different hash (S2 from the gate)", s2, () => snap(s2), "blocking finding(s) (S2");
    const forged = makeMirror({ snapshot: { version: 1, hash: "0000000000000000" } });
    checkRefused("same version, different hash, even when the gates report nothing (the command's own S2 check)", forged,
      () => snap(forged, 105, { gates: forgedGates() }), "S2: SCHEMA_VERSION is still 1 but the schema hash moved");
    const noGuard = makeMirror();
    checkRefused("schema-guard missing from the gate results", noGuard, () => snap(noGuard, 105, { gates: forgedGates({ guard: false }) }), "schema-guard did not run");
    checkRefused("no Luau files", noGuard, () => snap(noGuard, 105, { gates: forgedGates({ files: [] }) }), "holds no Luau files");
    checkRefused("the gates throw", noGuard, () => snap(noGuard, 105, { gates: () => { throw new Error("selene exploded"); } }), "the gates could not run (selene exploded)");
    checkRefused("schema-guard yields no usable hash", noGuard, () => snap(noGuard, 105, { gates: forgedGates({ hash: "nope" }) }), "found no SCHEMA_VERSION or hash");
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nthe command's own checks, reached with gates that tolerate the input");
  {
    const corrupt = makeMirror({ snapshot: "{ half a baseline" });
    checkRefused("a non-JSON snapshot is never overwritten, even if the gates let it through", corrupt,
      () => snap(corrupt, 105, { gates: forgedGates() }), `the existing ${SCHEMA_SNAPSHOT_REL} is not JSON`);
    const numHash = makeMirror({ snapshot: { version: 1, hash: 5 } });
    checkRefused("an existing snapshot whose hash is not a string", numHash,
      () => snap(numHash, 105, { gates: forgedGates() }), "has no integer version and string hash");
    const noVer = makeMirror();
    checkRefused("schema-guard returns no version", noVer, () => snap(noVer, 105, { gates: forgedGates({ version: null }) }), "found no SCHEMA_VERSION or hash");
    const negVer = makeMirror();
    checkRefused("schema-guard returns a negative version", negVer, () => snap(negVer, 105, { gates: forgedGates({ version: -1 }) }), "found no SCHEMA_VERSION or hash");
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nthe default folder is gamemaster/ (read-only: refused at git before the gates and the writer)");
  {
    const git = fakeGit({ statusExit: 128 });
    const r = schemaSnapshot(undefined, { stageVersion: 105, stagedCommit: STAGED_SHORT }, { git, gates: () => { throw new Error("gates must not run"); }, write: () => { throw new Error("must not write"); } });
    check("no dir -> the git calls run in gamemaster/", r.status === "refused" && git.calls.length > 0 && git.calls[0].cwd === GAMEMASTER && r.line.includes("git status failed"), `${show(r)} cwd=${git.calls[0]?.cwd}`);
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nintegration: after a snapshot, schema-guard enforces S2 / S3");
  {
    const dir = makeMirror();
    check("v1 baseline written", snap(dir).status === "written");
    const baseline = bytesOf(snapFile(dir));

    setSchema(dir, V1_CHANGED);
    const g1 = guardOn(dir);
    check("1. schema text changed, SCHEMA_VERSION still 1 -> S2 (critical)", ids(g1) === "S2:critical", ids(g1));
    checkRefused("   and schema-snapshot refuses to paper over it", dir, () => snap(dir), "S2");
    const control1 = makeMirror({ schema: V1_CHANGED });
    check("   control: the same text with no recorded snapshot -> no S2", guardOn(control1).findings.length === 0, ids(guardOn(control1)));

    setSchema(dir, V2_NO_MIGRATION);
    const g2 = guardOn(dir);
    check("2. SCHEMA_VERSION 1 -> 2 with no migration -> S3 (critical)", ids(g2) === "S3:critical", ids(g2));
    checkRefused("   and schema-snapshot refuses", dir, () => snap(dir, 106), "S3");
    const control2 = makeMirror({ schema: V2_NO_MIGRATION });
    check("   control: the same text with no recorded snapshot -> no S3", guardOn(control2).findings.length === 0, ids(guardOn(control2)));
    setSchema(dir, V2_WRONG_KEY);
    check("   control: a migration keyed [2] (not the old version) -> still S3", ids(guardOn(dir)) === "S3:critical", ids(guardOn(dir)));
    setSchema(dir, V2_NO_MIGRATION.replace("local MIGRATIONS", "local SLOTS = { 1, 2 }\nlocal FIRST_SLOT = SLOTS[1]\nlocal MIGRATIONS"));
    check("   control: SLOTS[1] is not a migration -> still S3 (and schema-snapshot refuses)", ids(guardOn(dir)) === "S3:critical" && snap(dir, 106).status === "refused", ids(guardOn(dir)));

    setSchema(dir, V2_MIGRATION);
    const g3 = guardOn(dir);
    check("3. SCHEMA_VERSION 1 -> 2 with a [1] migration -> no S2, no S3", g3.findings.length === 0, ids(g3));
    check("   the v1 baseline was never touched by the refusals", sameBytes(baseline, bytesOf(snapFile(dir))));
    const up = snap(dir, 106);
    check("   schema-snapshot writes the v2 baseline (a higher version passes once S3 has)", up.status === "written"
      && up.line === `SCHEMA SNAPSHOT WRITTEN — v2 ${hashOf(V2_MIGRATION)} (stage v106, commit ${SHA}, staged commit ${STAGED}), replacing v1 ${hashOf(V1)}`, show(up));
    check("   the file now records v2", JSON.parse(fs.readFileSync(snapFile(dir), "utf8")).version === 2);
    check("   and is UNCHANGED on a re-run", snap(dir, 106).status === "unchanged");
    setSchema(dir, V2_MIGRATION.replace("\tclicks = 0,", "\tclicks = 1,"));
    check("   the new baseline bites: another change at v2 -> S2", ids(guardOn(dir)) === "S2:critical", ids(guardOn(dir)));
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nmutation controls: remove guard lines from a scratch copy, the matching case stops refusing");
  {
    const scratch = fs.mkdtempSync(path.join(os.tmpdir(), "ti-schema-snapshot-mut-"));
    tmpRoots.push(scratch);
    const src = fs.readFileSync(FOREMAN, "utf8");
    /** Drop the lines of foreman.mjs holding each fragment; null unless each is on exactly one line. */
    const dropLines = (fragments) => {
      const lines = src.split("\n");
      if (fragments.some((f) => lines.filter((l) => l.includes(f)).length !== 1)) return null;
      return lines.filter((l) => !fragments.some((f) => l.includes(f))).join("\n");
    };
    let n = 0;
    const load = async (mutated) => {
      const pipe = path.join(scratch, `m${++n}`, "T-Interactive", "pipeline");
      fs.mkdirSync(pipe, { recursive: true });
      fs.cpSync(path.join(PIPELINE, "lib"), path.join(pipe, "lib"), { recursive: true });
      fs.writeFileSync(path.join(pipe, "foreman.mjs"), mutated);
      return import(pathToFileURL(path.join(pipe, "foreman.mjs")).href);
    };
    const orphanExtra = { "ServerScriptService/AdminGrant.server.luau": "--!strict\nlocal ReplicatedStorage = game:GetService(\"ReplicatedStorage\")\nlocal remotes = ReplicatedStorage:WaitForChild(\"Remotes\")\nremotes.Admin_Grant.OnServerEvent:Connect(function(player: Player, amount: number)\n\tprint(player, amount)\nend)\n" };
    const junctioned = () => {
      const outside = fs.mkdtempSync(path.join(os.tmpdir(), "ti-schema-snapshot-outside-"));
      tmpRoots.push(outside);
      const d = makeMirror();
      fs.symlinkSync(outside, path.join(d, "releases"), "junction");
      return [d, 105, {}];
    };
    const mutants = [
      ["the --stage-version check", ["must be the Published place version"], () => [makeMirror(), MISSING, {}]],
      ["the --staged-commit format check", ["must be the mirror commit that was staged"], () => [makeMirror(), 105, { staged: "HEAD", git: fakeGit({ staged: SHA }) }]],
      ["the incomplete-mirror check", ["a baseline of half a mirror proves nothing"], () => [makeMirror({ manifest: { complete: false, count: 3, total: 5 } }), 105, {}]],
      ["the link/junction and resolves-outside checks together", ["is a link or junction", "resolves outside"], junctioned],
      ["the uncommitted-changes check", ["uncommitted changes under"], () => [makeMirror(), 105, { git: fakeGit({ status: " M x\n" }) }]],
      ["the uncommitted-baseline check", ["commit or restore the existing baseline first"], () => [makeMirror({ snapshot: { version: 1, hash: hashOf(V1) }, schema: V2_MIGRATION }), 106, { git: fakeGit({ snapStatus: " M x\n" }) }]],
      ["the assume-unchanged / skip-worktree check", ["assume-unchanged or skip-worktree entries hide"], () => [makeMirror(), 105, { git: fakeGit({ lsv: `h ${SCHEMA_REL}\n` }) }]],
      ["the tracked-by-git check", ["is not tracked by git"], () => [makeMirror(), 105, { git: fakeGit({ tracked: false }) }]],
      ["the ancestor check", ["is not HEAD or an ancestor of it"], () => [makeMirror(), 105, { git: fakeGit({ ancestor: 1 }) }]],
      ["the staged-schema-blob check", ["the schema at HEAD is not the staged one"], () => [makeMirror(), 105, { git: fakeGit({ headBlob: "b1ob1111" }) }]],
      ["the committed-blob hash check", ["HEAD's blob hashes"], () => [makeMirror(), 105, { git: fakeGit({ shown: V1_CHANGED }) }]],
      ["the blocking-finding check", ["run mirror-gate and fix them first"], () => [makeMirror({ extra: orphanExtra }), 105, {}]],
      ["the schema-guard-findings check (blockOn [])", ["whatever blockOn says"], () => [makeMirror({ schema: V2_NO_MIGRATION, config: { blockOn: [] }, snapshot: { version: 1, hash: hashOf(V1) } }), 105, {}]],
      ["the malformed-baseline check (literal null)", ["has no integer version and string hash"], () => [makeMirror({ snapshot: "null" }), 105, {}]],
      // Either line alone is backed by the other (a failed parse leaves previous null, which the
      // malformed check refuses because the file exists), so the pair is the mutant.
      ["the non-JSON and malformed-baseline checks together (gates tolerant)", ["is not JSON; restore it from git", "has no integer version and string hash"], () => [makeMirror({ snapshot: "{ half" }), 105, { gates: forgedGates() }]],
      ["the command's own S2 check", ["never re-snapshot over it"], () => [makeMirror({ snapshot: { version: 1, hash: "0000000000000000" } }), 105, { gates: forgedGates() }]],
      ["the version-went-down check", ["SCHEMA_VERSION went down"], () => [makeMirror({ snapshot: { version: 2, hash: hashOf(V2_MIGRATION) } }), 105, {}]],
    ];
    for (const [label, fragments, setup] of mutants) {
      const mutated = dropLines(fragments);
      if (mutated === null) { check(`mutant applies: ${label}`, false, `(a fragment is not on exactly one line: ${fragments.join(" | ")})`); continue; }
      // The real file and the mutant each get a fresh copy of the same setup.
      const [dir, stageVersion, deps] = setup();
      const real = snap(dir, stageVersion, deps);
      const [dir2, sv2, deps2] = setup();
      let m;
      try { m = snap(dir2, sv2, deps2, await load(mutated)); } catch (err) { m = { status: `threw ${err?.message ?? err}`, line: "" }; }
      check(`without ${label} the case is no longer refused (the real file refuses it)`, real.status === "refused" && m.status !== "refused", `real: ${show(real)} | mutant: ${show(m)}`);
    }
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nCLI");
  // The CLI dispatches although this process set FOREMAN_NO_MAIN=1 (inherited): foreman.mjs is the main module.
  const cli = (args, env = process.env) => spawnSync(process.execPath, [FOREMAN, ...args], { encoding: "utf8", timeout: 180000, env });
  const why = (r) => `status=${r.status}\n${r.stdout}${r.stderr}`.slice(0, 1500);
  {
    const usage = cli([]);
    check("the usage text lists schema-snapshot", usage.status === 1 && usage.stdout.includes("foreman.mjs schema-snapshot [dir] --stage-version <n> --staged-commit <sha>"), why(usage));
    const dir = makeMirror();
    const noFlag = cli(["schema-snapshot", dir, "--staged-commit", STAGED_SHORT]);
    check("no --stage-version -> exit 2, REFUSED, nothing written", noFlag.status === 2 && noFlag.stderr.includes(`${SCHEMA_SNAPSHOT_REFUSED} --stage-version`) && !fs.existsSync(snapFile(dir)), why(noFlag));
    const noStaged = cli(["schema-snapshot", dir, "--stage-version", "105"]);
    check("no --staged-commit -> exit 2, REFUSED, nothing written", noStaged.status === 2 && noStaged.stderr.includes(`${SCHEMA_SNAPSHOT_REFUSED} --staged-commit`) && !fs.existsSync(snapFile(dir)), why(noStaged));
    const zero = cli(["schema-snapshot", dir, "--stage-version", "0", "--staged-commit", STAGED_SHORT]);
    check("--stage-version 0 -> exit 2, REFUSED", zero.status === 2 && zero.stderr.includes(SCHEMA_SNAPSHOT_REFUSED) && !fs.existsSync(snapFile(dir)), why(zero));
    const unknown = cli(["schema-snapshot", dir, "--stage-version", "105", "--staged-commit", STAGED_SHORT, "--force"]);
    check("an unknown flag (--force) -> exit 1 usage, nothing written", unknown.status === 1 && unknown.stderr.includes("FOREMAN ERROR: usage: foreman.mjs schema-snapshot") && !fs.existsSync(snapFile(dir)), why(unknown));
    const noRepo = cli(["schema-snapshot", dir, "--stage-version", "105", "--staged-commit", STAGED_SHORT]);
    check("a valid mirror outside any git commit -> exit 2, REFUSED on git, nothing written (the real git is asked)",
      noRepo.status === 2 && noRepo.stderr.includes(SCHEMA_SNAPSHOT_REFUSED) && /git status failed|uncommitted changes|not tracked by git/.test(noRepo.stderr) && !fs.existsSync(snapFile(dir)), why(noRepo));
    const gate = cli(["mirror-gate", dir]);
    check("mirror-gate passes the same mirror and never writes the snapshot", gate.status === 0 && !fs.existsSync(snapFile(dir)), why(gate));
    // With a recorded baseline, mirror-gate itself now fails a changed shape (S2) and leaves the baseline alone.
    snap(dir);
    const baseline = bytesOf(snapFile(dir));
    setSchema(dir, V1_CHANGED);
    const s2 = cli(["mirror-gate", dir]);
    check("after a snapshot, mirror-gate FAILS a same-version shape change with S2 (exit 2)", s2.status === 2 && /S2/.test(s2.stdout) && /SCHEMA_VERSION is still 1/.test(s2.stdout), why(s2));
    check("mirror-gate left the recorded baseline byte-identical", sameBytes(baseline, bytesOf(snapFile(dir))));
  }

  // -------------------------------------------------------------------------------------------
  console.log("\nreal git in a throwaway repository (runGit, the real writer and the CLI success path)");
  {
    const isolate = { GIT_CONFIG_NOSYSTEM: "1", GIT_CONFIG_GLOBAL: path.join(os.tmpdir(), "ti-schema-snapshot-no-gitconfig"),
      GIT_AUTHOR_NAME: "schema-snapshot test", GIT_AUTHOR_EMAIL: "test@example.invalid", GIT_COMMITTER_NAME: "schema-snapshot test", GIT_COMMITTER_EMAIL: "test@example.invalid" };
    const env = { ...process.env, ...isolate };
    for (const k of ["GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"]) delete env[k];
    const repo = fs.mkdtempSync(path.join(os.tmpdir(), "ti-schema-snapshot-git-"));
    tmpRoots.push(repo);
    const gm = path.join(repo, "gamemaster");
    fs.cpSync(makeMirror(), gm, { recursive: true });
    const git = (...args) => spawnSync("git", args, { cwd: repo, encoding: "utf8", env });
    const commitAll = (msg) => git("add", "-A").status === 0 && git("commit", "-q", "-m", msg).status === 0 && git("rev-parse", "HEAD").stdout.trim();
    const schemaAbs = path.join(gm, SCHEMA_REL);
    const schemaInRepo = `gamemaster/${SCHEMA_REL}`;
    const run = (staged, extraEnv = {}) => cli(["schema-snapshot", gm, "--stage-version", "105", "--staged-commit", staged], { ...env, ...extraEnv });

    check("a throwaway repository with the mirror committed", git("init", "-q").status === 0);
    const A = commitAll("A: the staged build (v1)");
    check("commit A exists", typeof A === "string" && /^[0-9a-f]{40}$/.test(A), String(A));

    fs.appendFileSync(schemaAbs, "-- local edit\n");
    const dirty = run(A.slice(0, 7));
    check("real git: an uncommitted schema edit -> exit 2, uncommitted changes, nothing written",
      dirty.status === 2 && dirty.stderr.includes("uncommitted changes under") && !fs.existsSync(snapFile(gm)), why(dirty));
    fs.writeFileSync(schemaAbs, V1);

    fs.writeFileSync(path.join(gm, "src-mirror", "Stray.luau"), "--!strict\nreturn nil\n");
    const stray = run(A.slice(0, 7));
    check("real git: an untracked file in the mirror -> exit 2, nothing written",
      stray.status === 2 && stray.stderr.includes("uncommitted changes under") && !fs.existsSync(snapFile(gm)), why(stray));
    fs.rmSync(path.join(gm, "src-mirror", "Stray.luau"));

    fs.writeFileSync(path.join(repo, ".git", "info", "exclude"), "*.ignored.luau\n");
    fs.writeFileSync(path.join(gm, "src-mirror", "Extra.ignored.luau"), "--!strict\nreturn nil\n");
    const ignored = run(A.slice(0, 7));
    check("real git: an ignored file the gates would read -> exit 2, nothing written",
      ignored.status === 2 && ignored.stderr.includes("uncommitted changes under") && ignored.stderr.includes("!!") && !fs.existsSync(snapFile(gm)), why(ignored));
    fs.rmSync(path.join(gm, "src-mirror", "Extra.ignored.luau"));

    for (const [flag, undo] of [["--assume-unchanged", "--no-assume-unchanged"], ["--skip-worktree", "--no-skip-worktree"]]) {
      git("update-index", flag, schemaInRepo);
      fs.writeFileSync(schemaAbs, V1_CHANGED);
      const hidden = run(A.slice(0, 7));
      check(`real git: ${flag} on the schema file, then an edit (git status sees nothing) -> exit 2, nothing written`,
        git("status", "--porcelain", "--", schemaInRepo).stdout === "" && hidden.status === 2 && hidden.stderr.includes("assume-unchanged or skip-worktree") && !fs.existsSync(snapFile(gm)), why(hidden));
      fs.writeFileSync(schemaAbs, V1);
      git("update-index", undo, schemaInRepo);
    }

    const unknown = run("deadbeef");
    check("real git: a staged hash that names no commit -> exit 2", unknown.status === 2 && unknown.stderr.includes("does not name a commit"), why(unknown));
    const orphan = git("commit-tree", "HEAD^{tree}", "-m", "not an ancestor").stdout.trim();
    const notAncestor = run(orphan);
    check("real git: a commit that is not an ancestor of HEAD -> exit 2", /^[0-9a-f]{40}$/.test(orphan) && notAncestor.status === 2 && notAncestor.stderr.includes("not an ancestor"), why(notAncestor));

    // The reviewer's drift: A staged, then other mirror code (B) and a same-version shape change (C).
    fs.writeFileSync(path.join(gm, "src-mirror", "Extra.luau"), "--!strict\nreturn nil\n");
    const B = commitAll("B: more mirror code, same schema");
    fs.writeFileSync(schemaAbs, V1_CHANGED);
    const C = commitAll("C: the M4 shape at the same SCHEMA_VERSION");
    const drift = run(A.slice(0, 7));
    check("real git: HEAD's schema is not the staged one (drift after staging) -> exit 2, nothing written",
      Boolean(B && C) && drift.status === 2 && drift.stderr.includes("the schema at HEAD is not the staged one") && !fs.existsSync(snapFile(gm)), why(drift));
    fs.writeFileSync(schemaAbs, V1);
    const D = commitAll("D: the shape change reverted");

    // Control and CLI success path: A's schema blob is HEAD's again; a GIT_DIR pointing at another
    // repository is ignored (the other repo tracks nothing, so obeying it would refuse).
    const other = fs.mkdtempSync(path.join(os.tmpdir(), "ti-schema-snapshot-other-"));
    tmpRoots.push(other);
    spawnSync("git", ["init", "-q"], { cwd: other, env });
    const good = run(A.slice(0, 7), { GIT_DIR: path.join(other, ".git"), GIT_WORK_TREE: other });
    check("real git: a clean commit whose schema is the staged one -> exit 0 and the success line naming HEAD and the staged commit (GIT_DIR elsewhere ignored)",
      good.status === 0 && good.stdout.trim() === `SCHEMA SNAPSHOT WRITTEN — v1 ${hashOf(V1)} (stage v105, commit ${D}, staged commit ${A})`, why(good));
    const onDisk = fs.existsSync(snapFile(gm)) ? JSON.parse(fs.readFileSync(snapFile(gm), "utf8")) : {};
    check("real git: the file records HEAD, the staged commit, stage 105 and the schema file",
      onDisk.commit === D && onDisk.stagedCommit === A && onDisk.stageVersion === 105 && onDisk.version === 1 && onDisk.hash === hashOf(V1) && onDisk.schemaFile === SCHEMA_REL, JSON.stringify(onDisk));
    check("real git: releases/ holds only the baseline", JSON.stringify(fs.readdirSync(path.join(gm, "releases"))) === JSON.stringify([".schema-snapshot.json"]));

    const notCommitted = run(A.slice(0, 7));
    check("real git: a re-run before the baseline is committed -> exit 2, commit or restore it first",
      notCommitted.status === 2 && notCommitted.stderr.includes("commit or restore the existing baseline first"), why(notCommitted));
    const E = commitAll("E: the baseline");
    const again = run(A.slice(0, 7));
    check("real git: a re-run once committed -> exit 0 UNCHANGED", Boolean(E) && again.status === 0 && again.stdout.startsWith("SCHEMA SNAPSHOT UNCHANGED — v1"), why(again));
    const committedBytes = bytesOf(snapFile(gm));
    fs.writeFileSync(snapFile(gm), JSON.stringify({ ...onDisk, hash: hashOf(V1_CHANGED) }, null, 2));
    const edited = run(A.slice(0, 7));
    check("real git: a hand edit to the committed baseline -> exit 2, commit or restore it first",
      edited.status === 2 && edited.stderr.includes("commit or restore the existing baseline first"), why(edited));
    fs.writeFileSync(snapFile(gm), committedBytes);
  }
} finally {
  cleanupRoots();
}

console.log(`\n${failures === 0 ? "ALL SCHEMA SNAPSHOT TESTS PASSED" : failures + " SCHEMA SNAPSHOT TEST(S) FAILED"}`);
process.exit(failures === 0 ? 0 : 1);
