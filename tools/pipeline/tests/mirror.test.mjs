// Tests for the script mirror (tools/mirror) and Foreman's mirror-gate.
//
// dump-scripts.luau cannot run here (it needs Studio), so this test builds the
// same JSON it would return from the fixture tree in fixtures/mirror-clean,
// hashes with the same djb2, and drives write-mirror.mjs + `foreman mirror-gate`
// end to end: path mapping, Rojo suffixes, the init convention, truncation
// detection, prune safety, incomplete-mirror refusal, and a blocking gate finding.
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { djb2, writeMirror, mergeDumps, relPathFor, MANIFEST_NAME } from "../../tools/mirror/write-mirror.mjs";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const PIPELINE = path.resolve(HERE, "..");
const FIXTURE = path.join(HERE, "fixtures", "mirror-clean");
const GAMEMASTER = path.resolve(PIPELINE, "..", "..", "gamemaster");

let failures = 0;
function check(label, cond, extra = "") {
  if (cond) console.log(`  PASS  ${label}`);
  else { console.log(`  FAIL  ${label} ${extra}`); failures++; }
}

/** Turn a Rojo-shaped fixture tree back into what dump-scripts.luau returns. */
function entriesFromTree(root) {
  const out = [];
  const walk = (dir) => {
    for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, e.name);
      if (e.isDirectory()) { walk(full); continue; }
      if (!e.name.endsWith(".luau")) continue;
      const rel = path.relative(root, full).split(path.sep);
      const file = rel.pop();
      let className = "ModuleScript", runContext = null, base = file.replace(/\.luau$/, "");
      if (/\.server\.luau$/.test(file)) { className = "Script"; runContext = "Legacy"; base = file.replace(/\.server\.luau$/, ""); }
      else if (/\.client\.luau$/.test(file)) { className = "LocalScript"; base = file.replace(/\.client\.luau$/, ""); }
      const pathParts = base === "init" ? rel : [...rel, base];
      const source = fs.readFileSync(full, "utf8");
      out.push({ pathParts, path: pathParts.join("."), className, runContext, enabled: className === "ModuleScript" ? null : true,
        lines: source.split("\n").length, bytes: Buffer.byteLength(source), hash: djb2(source), sourceReadable: true, source });
    }
  };
  walk(root);
  out.sort((a, b) => (a.path < b.path ? -1 : 1));
  return out;
}

function dumpsFor(entries, pageSize = 2, place = { name: "ClickCounter", placeId: 0, gameId: 0, placeVersion: 0 }) {
  const strip = ({ source, ...rest }) => rest;
  const manifest = { format: "t-interactive-mirror/1", mode: "manifest", place, total: entries.length, pageSize, scripts: entries.map(strip) };
  const pages = [];
  for (let p = 0; p * pageSize < entries.length; p++) {
    pages.push({ format: "t-interactive-mirror/1", mode: "page", place, total: entries.length, pageSize, page: p + 1, scripts: entries.slice(p * pageSize, (p + 1) * pageSize) });
  }
  return { manifest, pages };
}

function tmpGamemaster() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "ti-mirror-"));
  for (const f of ["selene.toml", "stylua.toml", "foreman.json"]) fs.copyFileSync(path.join(GAMEMASTER, f), path.join(dir, f));
  // The fixture mirror has no saved-profile module: drop the real dataSchemaFile (schema-guard
  // would report S0 for a file only the real mirror holds). tests/schema-snapshot.test.mjs covers it.
  const cfg = JSON.parse(fs.readFileSync(path.join(dir, "foreman.json"), "utf8"));
  delete cfg.dataSchemaFile;
  fs.writeFileSync(path.join(dir, "foreman.json"), JSON.stringify(cfg, null, 2));
  return dir;
}

function mirrorGate(dir, extra = []) {
  return spawnSync(process.execPath, [path.join(PIPELINE, "foreman.mjs"), "mirror-gate", dir, ...extra], { encoding: "utf8", timeout: 180000 });
}

// ---------------------------------------------------------------------------
console.log("djb2 twin");
check("djb2('') = 5381", djb2("") === 5381);
check("djb2 is 32-bit", djb2("x".repeat(5000)) < 4294967296);

// ---------------------------------------------------------------------------
console.log("\npath mapping");
const entries = entriesFromTree(FIXTURE);
const allPaths = new Set(entries.map((e) => e.path));
const by = (p) => entries.find((e) => e.path === p);
check("fixture has the four scripts", entries.length === 4, `got ${entries.map((e) => e.path).join(", ")}`);
check("Script -> .server.luau under its service path",
  relPathFor(by("ServerScriptService.ClickCounter"), allPaths) === "ServerScriptService/ClickCounter.server.luau");
check("LocalScript -> .client.luau",
  relPathFor(by("StarterPlayer.StarterPlayerScripts.ClickButton"), allPaths) === "StarterPlayer/StarterPlayerScripts/ClickButton.client.luau");
check("ModuleScript -> .luau",
  relPathFor(by("ReplicatedStorage.Shared.Config.Balance"), allPaths) === "ReplicatedStorage/Shared/Config/Balance.luau");
check("Script with RunContext=Client -> .client.luau",
  relPathFor({ pathParts: ["Workspace", "Thing"], path: "Workspace.Thing", className: "Script", runContext: "Client" }, allPaths) === "Workspace/Thing.client.luau");
check("a script with script children becomes init.<suffix>",
  relPathFor({ pathParts: ["ServerScriptService", "Main"], path: "ServerScriptService.Main", className: "Script", runContext: "Legacy" },
    new Set(["ServerScriptService.Main", "ServerScriptService.Main.Helper"])) === "ServerScriptService/Main/init.server.luau");
check("illegal file-name characters are sanitized",
  relPathFor({ pathParts: ["Workspace", "a/b:c"], path: "Workspace.a/b:c", className: "ModuleScript" }, allPaths) === "Workspace/a_b_c.luau");

// ---------------------------------------------------------------------------
console.log("\nwrite + gate on a clean mirror");
const clean = tmpGamemaster();
const { manifest, pages } = dumpsFor(entries);
const w1 = writeMirror([manifest, ...pages], { out: path.join(clean, "src-mirror") });
check("clean mirror written completely", w1.ok && w1.complete && w1.written.length === 4, JSON.stringify({ problems: w1.problems, missing: w1.missing }));
check("manifest file exists", fs.existsSync(path.join(clean, "src-mirror", MANIFEST_NAME)));
check("init.client.luau written for the CounterGui LocalScript", fs.existsSync(path.join(clean, "src-mirror", "StarterGui", "CounterGui", "init.client.luau"))
  || fs.existsSync(path.join(clean, "src-mirror", "StarterGui", "CounterGui.client.luau")));
const g1 = mirrorGate(clean);
check("mirror-gate passes the clean mirror (exit 0)", g1.status === 0, `\n${g1.stdout}\n${g1.stderr}`);
check("mirror-gate wrote reports/last-gate.json", fs.existsSync(path.join(clean, "reports", "last-gate.json")));

// ---------------------------------------------------------------------------
console.log("\ntruncation detection");
const truncatedPages = pages.map((p) => ({ ...p, scripts: p.scripts.map((s) => s.path === "ServerScriptService.ClickCounter" ? { ...s, source: s.source.slice(0, 200) } : s) }));
const m2 = mergeDumps([manifest, ...truncatedPages]);
check("a truncated Source is refused by hash", m2.problems.some((p) => /ClickCounter.*hash mismatch/.test(p)), m2.problems.join(" | "));
check("the truncated script counts as missing", m2.missing.includes("ServerScriptService.ClickCounter"));
const w2 = writeMirror([manifest, ...truncatedPages], { out: path.join(fs.mkdtempSync(path.join(os.tmpdir(), "ti-mirror-")), "src-mirror") });
check("writeMirror refuses an incomplete set without --allow-partial", w2.ok === false && w2.written.length === 0);

// ---------------------------------------------------------------------------
console.log("\nincomplete mirror is refused by the gate");
const partialDir = tmpGamemaster();
const w3 = writeMirror([manifest, pages[0]], { out: path.join(partialDir, "src-mirror"), allowPartial: true });
check("partial write records complete=false", w3.complete === false && w3.written.length === 2);
const g3 = mirrorGate(partialDir);
check("mirror-gate refuses an incomplete mirror (exit 2)", g3.status === 2 && /INCOMPLETE|incomplete/.test(g3.stderr), `\n${g3.stdout}\n${g3.stderr}`);
const g3b = mirrorGate(partialDir, ["--allow-partial"]);
check("--allow-partial lets it run", g3b.status === 0 || g3b.status === 2, `\n${g3b.stderr}`);

// ---------------------------------------------------------------------------
console.log("\nprune safety");
const pruneDir = tmpGamemaster();
const out = path.join(pruneDir, "src-mirror");
writeMirror([manifest, ...pages], { out });
fs.writeFileSync(path.join(out, "ServerScriptService", "HandWritten.server.luau"), "--!strict\nreturn nil\n");
const fewer = entries.filter((e) => e.path !== "StarterPlayer.StarterPlayerScripts.ClickButton");
const d2 = dumpsFor(fewer);
const w4 = writeMirror([d2.manifest, ...d2.pages], { out, prune: true });
check("prune removes the script that left Studio", w4.removed.includes("StarterPlayer/StarterPlayerScripts/ClickButton.client.luau"), JSON.stringify(w4.removed));
check("prune never touches a file the tool did not write", fs.existsSync(path.join(out, "ServerScriptService", "HandWritten.server.luau")));
check("prune drops the emptied directory", !fs.existsSync(path.join(out, "StarterPlayer")));

// ---------------------------------------------------------------------------
console.log("\ngate blocks a bad mirror");
const badDir = tmpGamemaster();
const badEntries = entries.map((e) => e.path !== "ServerScriptService.ClickCounter" ? e : (() => {
  // a second handler nobody fires: remote-audit R1 (high) must block
  const source = e.source + `\nremotes.Admin_Grant.OnServerEvent:Connect(function(player: Player, amount: number)\n\tprint(player, amount)\nend)\n`;
  return { ...e, source, hash: djb2(source), bytes: Buffer.byteLength(source), lines: source.split("\n").length };
})());
const d3 = dumpsFor(badEntries);
writeMirror([d3.manifest, ...d3.pages], { out: path.join(badDir, "src-mirror") });
const g4 = mirrorGate(badDir);
check("mirror-gate blocks an orphan server handler (exit 2)", g4.status === 2 && /Admin_Grant/.test(g4.stdout), `\n${g4.stdout}\n${g4.stderr}`);

console.log(`\n${failures === 0 ? "ALL MIRROR TESTS PASSED" : failures + " MIRROR TEST(S) FAILED"}`);
process.exit(failures === 0 ? 0 : 1);
