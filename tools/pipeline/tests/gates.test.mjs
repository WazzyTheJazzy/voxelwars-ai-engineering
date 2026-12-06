// Tests for the gate suite itself. A detector nobody tests is a detector that
// quietly stops detecting. `bad/` reproduces the exact shapes that shipped (or
// nearly shipped) broken on Beastlands; `good/` is the corrected form of each.
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { loadSources } from "../lib/source.mjs";
import * as remoteAudit from "../lib/gates/remote-audit.mjs";
import * as exploitLint from "../lib/gates/exploit-lint.mjs";
import * as schemaGuard from "../lib/gates/schema-guard.mjs";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const gates = [remoteAudit, exploitLint];

function analyze(dir) {
  const files = loadSources(path.join(HERE, "fixtures", dir));
  const gameDir = path.join(HERE, "fixtures", dir);
  return gates.flatMap((g) => g.run({ files, gameDir, config: {} }).findings);
}

let failures = 0;
function check(label, cond, extra = "") {
  if (cond) { console.log(`  PASS  ${label}`); }
  else { console.log(`  FAIL  ${label} ${extra}`); failures++; }
}

const bad = analyze("bad");
const has = (id, fileFrag) => bad.some((f) => f.id === id && (!fileFrag || f.file.includes(fileFrag)));

console.log("bad/ fixture — must detect every known-broken shape");
check("R2 inline purchase handler grants from client (BuyEgg)", has("R2", "BuyEgg"));
check("R2 indirect purchase handler grants from client (ui_functions)", has("R2", "ui_functions"));
check("R3 client-named reward accepted (RewardAfterSpin)", bad.some((f) => f.id === "R3" && /RewardAfterSpin/.test(f.title)));
check("R3 client-named amount accepted (Hatch)", bad.some((f) => f.id === "R3" && /Hatch/.test(f.title)));
check("R1 orphan server handler (SecretAdminGrant)", bad.some((f) => f.id === "R1" && /SecretAdminGrant/.test(f.title)));
check("E1 purchases prompted with no ProcessReceipt", has("E1"));
check("E2 permission flag defaults to false", has("E2"));
check("E4 DataStore write without pcall", has("E4"));
check("E5 no rate limiting anywhere", has("E5"));

const good = analyze("good");
const blockingGood = good.filter((f) => ["critical", "high"].includes(f.severity));
console.log("\ngood/ fixture — must be clean of blocking findings");
check("no critical/high findings", blockingGood.length === 0,
  blockingGood.map((f) => `${f.id}:${f.file}:${f.title}`).join(" | "));

// remote-audit: a remote reached through a call (`Net.Get("X")`, `:WaitForChild("X")`), a local
// alias or a constant. Until 2026-11-11 the capture stopped at identifier characters, so the `)`
// before `.OnServerEvent` never matched and VoxelWars (every remote is `Net.Get("X")`) showed 0
// handlers: R1 and R3 never ran on it. Each case is a small server + client tree.
console.log("\nremote-audit — remotes named through a call, an alias or a constant");
{
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "ti-remote-audit-"));
  try {
    const SERVER = "ServerScriptService/Svc.luau";
    const CLIENT = "StarterPlayer/StarterPlayerScripts/Ctl.luau";
    const audit = (tree, config = {}) => {
      const dir = fs.mkdtempSync(path.join(tmp, "case-"));
      for (const [rel, text] of Object.entries(tree)) {
        const full = path.join(dir, ...rel.split("/"));
        fs.mkdirSync(path.dirname(full), { recursive: true });
        fs.writeFileSync(full, `--!strict\n${text}\n`);
      }
      return remoteAudit.run({ files: loadSources(dir), gameDir: dir, config });
    };
    const blocking = (res) => res.findings.filter((f) => ["critical", "high"].includes(f.severity));
    const r1High = (res, name) => res.findings.some((f) => f.id === "R1" && f.severity === "high" && f.title.includes(`\`${name}\``));
    const r1Medium = (res) => res.findings.filter((f) => f.id === "R1" && f.severity === "medium");
    /** Every handler resolved to a literal and has a caller: no finding at all. */
    const pairs = (res) => res.findings.length === 0 && res.stats.handlers > 0 && res.stats.unresolvedHandlers === 0;
    const show = (res) => `${JSON.stringify(res.stats)} ${res.findings.map((f) => `${f.id}/${f.severity}:${f.title}`).join(" | ")}`;

    // The new forms pair up.
    let res = audit({
      [SERVER]: `Net.Get("Shop_Buy").OnServerEvent:Connect(function(player: Player, id: unknown) end)`,
      [CLIENT]: `Net.Get("Shop_Buy"):FireServer("Sword")`,
    });
    check(`Net.Get("X") on both sides pairs (handlers 1, callers 1)`, pairs(res) && res.stats.callers === 1, show(res));
    res = audit({
      [SERVER]: `Remotes:WaitForChild("Shop_Buy", 5).OnServerEvent:Connect(onBuy)`,
      [CLIENT]: `ReplicatedStorage:WaitForChild("Remotes"):FindFirstChild("Shop_Buy", true):FireServer()`,
    });
    check(`:WaitForChild("X", 5) server, :FindFirstChild("X", true) client pair`, pairs(res), show(res));
    res = audit({
      [SERVER]: `local placementRequest = Remotes.get("Placement_Request") :: RemoteFunction\nplacementRequest.OnServerInvoke = function(player, id) return id end`,
      [CLIENT]: `local placementRequest = Remotes.get("Placement_Request") :: RemoteFunction\nlocal ok = placementRequest:InvokeServer(1)`,
    });
    check(`a helper of the same shape, aliased with a cast (Remotes.get("X") :: RemoteFunction) pairs`, pairs(res), show(res));
    res = audit({
      [SERVER]: `local SHOOT_REMOTE = "Combat_Shoot"\nNet.Get(SHOOT_REMOTE).OnServerEvent:Connect(onShoot)`,
      [CLIENT]: `local shootRemote = Net.Get("Combat_Shoot")\nshootRemote:FireServer(direction)`,
    });
    check("a file constant (Net.Get(SHOOT_REMOTE)) and a local alias (shootRemote:FireServer) pair", pairs(res), show(res));
    res = audit({
      [SERVER]: `Net.Get("Queue_Request").OnServerEvent\n\t:Connect(function(player: Player, action: unknown) end)`,
      [CLIENT]: [
        "local queueRemote: RemoteEvent? = nil",
        "local function leave()",
        "\tlocal remote = queueRemote",
        "\tif remote then remote:FireServer(\"Leave\") end",
        "end",
        "function M.Init()",
        "\tqueueRemote = Net.Get(\"Queue_Request\")",
        "end",
      ].join("\n"),
    });
    check("a forward-declared alias assigned in Init, used through a second alias, pairs (multi-line :Connect)", pairs(res), show(res));
    res = audit({
      [SERVER]: `Net.Get("Combat_BowDraw").OnServerEvent:Connect(onDraw)`,
      [CLIENT]: `local bowDrawRemote = if BOW_PATH then Net.Get("Combat_BowDraw") else nil\nif bowDrawRemote then bowDrawRemote:FireServer(true) end`,
    });
    check("an alias set by an if-expression pairs", pairs(res), show(res));
    res = audit({
      [SERVER]: `Net.Get("Combat_Shoot").OnServerEvent:Connect(onShoot)`,
      [CLIENT]: `local shootRemote = Net.Get("Combat_Shoot")\nlocal function wrap(shootRemote: RemoteEvent)\n\treturn shootRemote\nend\nshootRemote:FireServer(direction)`,
    });
    check("a parameter of the same name in an earlier function does not hide the module alias", pairs(res), show(res));
    res = audit({
      [SERVER]: `ReplicatedStorage:WaitForChild("TestCall").OnServerInvoke = function(player, a) return a end`,
      [CLIENT]: `local call = ReplicatedStorage:FindFirstChild("TestCall")\nlocal out = (call :: RemoteFunction):InvokeServer("a")`,
    });
    check("a cast reference ((call :: RemoteFunction):InvokeServer) pairs", pairs(res), show(res));
    res = audit({
      [SERVER]: `local CRATE = "Crate_Open"\nRemotes[CRATE].OnServerEvent:Connect(onOpen)`,
      [CLIENT]: `Remotes["Crate_Open"]:FireServer("Wood")`,
    });
    check("an index by a constant (Remotes[CRATE]) and by a string (Remotes[\"X\"]) pair", pairs(res), show(res));

    // The forms it matched before still work.
    res = audit({
      [SERVER]: `Remotes.Garden_Plant.OnServerEvent:Connect(onPlant)\nremotes.Click_Request.OnServerEvent:Connect(function(player: Player) end)`,
      [CLIENT]: `Remotes.Garden_Plant:FireServer(1)\nlocal remotes = ReplicatedStorage:WaitForChild("Remotes")\nremotes.Click_Request:FireServer()`,
    });
    check("old form: Remotes.X / remotes.X on both sides still pairs", pairs(res) && res.stats.handlers === 2, show(res));
    res = audit({
      [SERVER]: `local placementRequest = getRemote()\nplacementRequest.OnServerInvoke = function(player) return true end`,
      [CLIENT]: `local placementRequest = getRemote()\nplacementRequest:InvokeServer()`,
    });
    check("old behaviour: an alias the gate cannot follow still pairs by its own name", res.findings.length === 0, show(res));

    // Negative cases: what must still be caught.
    res = audit({
      [SERVER]: `local function buy(player: Player, kitKey: unknown) end\nNet.Get("ClassKit_Buy").OnServerEvent:Connect(buy)`,
      [CLIENT]: `-- K2: Net.Get("ClassKit_Buy"):FireServer(key)\nNet.Get("Store_Buy"):FireServer(offerId)`,
    });
    check("NEGATIVE: ClassKit_Buy handled, no client caller (a commented call does not count) -> R1 high",
      r1High(res, "ClassKit_Buy") && blocking(res).length === 1, show(res));
    check("NEGATIVE: the R1 points at the handler's own line", res.findings.find((f) => f.id === "R1")?.line === 3, show(res));
    res = audit({
      [SERVER]: `Net.Get("Shop_Purchase").OnServerEvent:Connect(onPurchase)`,
      [CLIENT]: `Net.Get("Shop_Purchased"):FireServer(id)\nlocal other = Net.Get("Shop_Refund")\nother:FireServer()`,
    });
    check("NEGATIVE: callers of other names (Shop_Purchased, an alias of Shop_Refund) do not satisfy Shop_Purchase -> R1 high",
      r1High(res, "Shop_Purchase"), show(res));
    res = audit({
      [SERVER]: `local ev = Instance.new("RemoteEvent")\nev.OnServerEvent:Connect(onAny)`,
      [CLIENT]: `Net.Get("RemoteEvent"):FireServer()`,
    });
    check("NEGATIVE: Instance.new(\"RemoteEvent\") is not a remote named RemoteEvent (unresolved, not paired)",
      r1Medium(res).length === 1 && res.stats.unresolvedHandlers === 1, show(res));
    res = audit({
      [SERVER]: `local function watch(name: string)\n\tNet.Get(name).OnServerEvent:Connect(function() end)\nend\nNet.Get("Index_Claim").OnServerEvent:Connect(claim)`,
      [CLIENT]: `local function fire(name: string, ...: any)\n\tNet.Get(name):FireServer(...)\nend\nfire("Index_Claim", 1)`,
    });
    check("NEGATIVE: a run-time name (Net.Get(name)) on the client does not satisfy Index_Claim -> R1 high",
      r1High(res, "Index_Claim"), show(res));
    check("NEGATIVE: a run-time name on the server is reported, below the blocking line (R1 medium)",
      r1Medium(res).length === 1 && res.stats.unresolvedHandlers === 1 && res.stats.unresolvedCallers === 1, show(res));
    res = audit({
      [SERVER]: `Net.Get("Spin_Reward").OnServerEvent:Connect(function(player, reward)\n\tgive(player, reward)\nend)`,
      [CLIENT]: `Net.Get("Spin_Reward"):FireServer(500)`,
    });
    check("NEGATIVE: R3 runs through Net.Get (a client-named reward with no validation)",
      res.findings.some((f) => f.id === "R3" && /Spin_Reward/.test(f.title)), show(res));
    res = audit({
      [SERVER]: `Net.Get("Profile_Ready").OnServerEvent:Connect(onReady)\nNet.Get("Gift_Pay").OnServerEvent:Connect(function(player, amount)\n\tpay(player, amount)\nend)`,
      [CLIENT]: `Net.Get("Profile_Ready"):FireServer()\nNet.Get("Gift_Pay"):FireServer(5)`,
    });
    const r3 = res.findings.filter((f) => f.id === "R3");
    check("NEGATIVE: R3 reads each handler's own function (Gift_Pay), never a later handler's for a named one (Profile_Ready)",
      r3.length === 1 && /Gift_Pay/.test(r3[0].title), show(res));
    // Test roots (foreman.json remoteAudit.testRoots): a Studio-only harness listener that names its
    // remote at run time (VoxelWars TrainingHarness tUiWatch) is skipped, and only that.
    const HARNESS = "ServerStorage/VoxelTest/Harness.luau";
    const TEST_ROOTS = { remoteAudit: { testRoots: ["ServerStorage/VoxelTest"] } };
    const watcher = `local function count(name: string)\n\tNet.Get(name).OnServerEvent:Connect(function() end)\nend`;
    res = audit({ [HARNESS]: watcher, [CLIENT]: `Net.Get("Shop_Buy"):FireServer()` });
    check("control: a run-time-named harness listener is R1 medium without testRoots",
      r1Medium(res).length === 1 && res.stats.testRootSkipped === 0, show(res));
    res = audit({ [HARNESS]: watcher, [CLIENT]: `Net.Get("Shop_Buy"):FireServer()` }, TEST_ROOTS);
    check("testRoots: the same listener under ServerStorage/VoxelTest is skipped and counted",
      res.findings.length === 0 && res.stats.testRootSkipped === 1 && res.stats.unresolvedHandlers === 1, show(res));
    res = audit({ [SERVER]: watcher, [CLIENT]: `Net.Get("Shop_Buy"):FireServer()` }, TEST_ROOTS);
    check("NEGATIVE: testRoots does not skip a run-time-named handler outside the root (R1 medium)",
      r1Medium(res).length === 1 && res.stats.testRootSkipped === 0, show(res));
    res = audit({ [HARNESS]: `Net.Get("Debug_Grant").OnServerEvent:Connect(function(player: Player) end)` }, TEST_ROOTS);
    check("NEGATIVE: testRoots never skips a literal-named handler nobody fires (R1 high still blocks)",
      r1High(res, "Debug_Grant") && blocking(res).length === 1, show(res));
    res = audit({ ["ServerStorage/VoxelTestEvil/Harness.luau"]: watcher }, TEST_ROOTS);
    check("NEGATIVE: a folder that only starts with the root's name (VoxelTestEvil) is not inside it",
      r1Medium(res).length === 1 && res.stats.testRootSkipped === 0, show(res));
    res = audit({ [SERVER]: watcher }, { remoteAudit: { testRoots: ["", ".", "/", 7] } });
    check("NEGATIVE: empty, \".\", \"/\" and non-string roots exempt nothing",
      r1Medium(res).length === 1 && res.stats.testRootSkipped === 0, show(res));

    const t0 = Date.now();
    res = audit({ [SERVER]: `local x = ${"a.".repeat(20000)}b\n${"Net.Get(".repeat(2000)}` });
    check("a 40 000-character chain and unbalanced calls scan in under 2 s with no match", res.stats.handlers === 0 && Date.now() - t0 < 2000, `${Date.now() - t0} ms`);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
}

// schema-guard S3: "a migration keyed by the old version" must be a migration, not any `[1]`.
// Each case: a v1 baseline, then a v2 schema whose only difference is the line under test.
console.log("\nschema-guard S3 — the migration check (baseline v1, schema now v2)");
{
  const SCHEMA_REL = "PlayerSchema.luau";
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "ti-schema-guard-"));
  try {
    const s3For = (body) => {
      const dir = fs.mkdtempSync(path.join(tmp, "case-"));
      fs.mkdirSync(path.join(dir, "releases"));
      fs.writeFileSync(path.join(dir, "releases", ".schema-snapshot.json"), JSON.stringify({ version: 1, hash: "0000000000000000" }));
      fs.writeFileSync(path.join(dir, SCHEMA_REL), `--!strict\nlocal SCHEMA_VERSION = 2\n${body}\nreturn { SCHEMA_VERSION = SCHEMA_VERSION }\n`);
      return schemaGuard.run({ files: [], gameDir: dir, config: { dataSchemaFile: SCHEMA_REL } }).findings.some((f) => f.id === "S3");
    };
    const table = (entry) => `local MIGRATIONS: { [number]: (any) -> any } = {\n${entry}\n}`;
    // Real migrations: no S3.
    check("[1] = function inside MIGRATIONS -> no S3", !s3For(table("\t[1] = function(p: any): any\n\t\treturn p\n\tend,")));
    check("[1] = upgradeOne (a named function) inside MIGRATIONS -> no S3", !s3For(`local function upgradeOne(p: any): any\n\treturn p\nend\n${table("\t[1] = upgradeOne,")}`));
    check("MIGRATIONS[1] = function assigned after the table -> no S3", !s3For(`${table("")}\nMIGRATIONS[1] = function(p: any): any\n\treturn p\nend`));
    check("migrations[1] = ... (case-insensitive, as before) -> no S3", !s3For("local migrations = {}\nmigrations[1] = function(p: any): any\n\treturn p\nend"));
    check("{ from = 1, run = f } -> no S3", !s3For("local STEPS = { { from = 1, run = function(p: any): any return p end } }"));
    check("local function migrate1 -> no S3", !s3For("local function migrate1(p: any): any\n\treturn p\nend"));
    check("local function migrateV1 -> no S3", !s3For("local function migrateV1(p: any): any\n\treturn p\nend"));
    // Look-alikes that are not a migration from 1: S3.
    check("SLOTS[1] alone (the reviewer's repro) -> S3", s3For(`local SLOTS = { "a", "b" }\nlocal FIRST_SLOT = SLOTS[1]\n${table("")}`));
    check("list[1] = 5 (an index assignment, not an entry) -> S3", s3For(`local list = {}\nlist[1] = 5\n${table("")}`));
    check("from = 10 for a v1 baseline -> S3", s3For(`local STEPS = { { from = 10 } }\n${table("")}`));
    check("migrate10 for a v1 baseline -> S3", s3For(`local function migrate10(p: any): any\n\treturn p\nend\n${table("")}`));
    check("[2] = function (keyed by the new version) -> S3", s3For(table("\t[2] = function(p: any): any\n\t\treturn p\n\tend,")));
    check("-- [1] = function in a line comment -> S3", s3For(`-- TODO: [1] = function(p) ... end\n${table("")}`));
    check("--[[ migrate1 ]] in a block comment -> S3", s3For(`--[[ migrate1 goes here ]]\n${table("")}`));
    check("[1] = 5 inside another table (not MIGRATIONS) -> S3", s3For(`local DEFAULT_SLOTS = {\n\t[1] = 5,\n}\n${table("")}`));
    // Controls: the unit agrees, and the old loose regex would have passed the look-alikes.
    const OLD = (v) => new RegExp(`\\[\\s*${v}\\s*\\]|from\\s*=\\s*${v}|migrate${v}`, "i");
    check("control: the old regex took SLOTS[1], from = 10 and migrate10 as migrations (the bug)",
      OLD(1).test("local FIRST_SLOT = SLOTS[1]") && OLD(1).test("{ from = 10 }") && OLD(1).test("migrate10"));
    check("control: hasMigrationFrom rejects the same three", !schemaGuard.hasMigrationFrom("local FIRST_SLOT = SLOTS[1]", 1)
      && !schemaGuard.hasMigrationFrom("{ from = 10 }", 1) && !schemaGuard.hasMigrationFrom("migrate10", 1));
    check("control: with no baseline there is no S3 at all", (() => {
      const dir = fs.mkdtempSync(path.join(tmp, "nobase-"));
      fs.writeFileSync(path.join(dir, SCHEMA_REL), "--!strict\nlocal SCHEMA_VERSION = 2\nreturn {}\n");
      return schemaGuard.run({ files: [], gameDir: dir, config: { dataSchemaFile: SCHEMA_REL } }).findings.length === 0;
    })());
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
}

console.log(`\n${failures === 0 ? "ALL GATE TESTS PASSED" : failures + " GATE TEST(S) FAILED"}`);
process.exit(failures === 0 ? 0 : 1);
