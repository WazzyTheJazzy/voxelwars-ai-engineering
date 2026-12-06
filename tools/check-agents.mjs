#!/usr/bin/env node
// check-agents — a hard gate for the agent files themselves.
//
//   node T-Interactive/tools/check-agents.mjs            # check .claude/agents/*.md
//   node T-Interactive/tools/check-agents.mjs --json     # machine-readable
//
// Every Claude Code subagent file must have valid frontmatter, the section
// skeleton the Game Master relies on, the exact report markers the Game Master
// parses, and none of the upstream (ClaudeBlox) rules this studio rejected.
// A prompt file nobody checks drifts; a marker that drifts breaks the cycle silently.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, "..", "..");
const AGENTS_DIR = path.join(ROOT, ".claude", "agents");

const MODELS = new Set(["opus", "sonnet", "haiku", "inherit"]);
const SECTIONS = ["# WHO YOU ARE", "# INPUTS", "# TOOLS", "# WORK CYCLE", "# RULES", "# OUTPUT FORMAT", "# LIMITATIONS"];
const MAX_LINES = 450;
const WARN_LINES = 400;
const NOTES_MAX_LINES = 650; // raised from 600 in cycle 1: the shared reference is the right home for
// cross-agent MCP gotchas and hit its cap on the first real cycle (see docs/decisions.md 2026-09-22).

/** Markers the Game Master parses. Each must appear verbatim in the file. */
const MARKERS = {
  "roblox-architect": ["— Architecture Document", "HOOK:", "ORIGINALITY CHECK:", "CONTENT LABEL TARGET:", "KITS USED:", "PART BUDGET:", "ARCHITECTURE COMPLETE"],
  "luau-scripter": ["=== SCRIPTER REPORT ===", "SCRIPTS CREATED:", "SCRIPTS MODIFIED:", "REMOTES:", "VERIFICATION:", "READY FOR REVIEW"],
  "world-builder": ["=== WORLD BUILT ===", "ZONES BUILT:", "TAGGED OBJECTS:", "TOTAL PART COUNT:", "SPAWN:", "READY FOR REVIEW"],
  "luau-reviewer": ["=== REVIEW REPORT ===", "FOREMAN FINDINGS:", "VERIFIED CORRECT:", "VERDICT: PASS", "VERDICT: NEEDS FIXES"],
  "ui-designer": ["=== UI REPORT ===", "UI DESIGNED:", "MOBILE SAFETY:", "KID SAFETY:", "READY FOR REVIEW"],
  "roblox-playtester": ["=== PLAYTEST REPORT ===", "Test 1.", "Test 8.", "ISSUES FOUND:", "VERDICT: PASS", "VERDICT: NEEDS FIXES"],
  "computer-player": ["=== TEST REPORT ===", "Level completed:", "GOAL VERIFICATION:", "Issues Found:", "PLAY SESSION STOPPED:"],
  "roblox-publisher": ["=== PUBLISHER REPORT ===", "STAGED", "STAGE BLOCKED", "STAGE FAILED", "Version:", "Universe:", "Place:", "Verification:", "WAITING ON AIDEN:"],
  "luau-notes": ["NOTES ANSWER COMPLETE"],
  // Phase 2 roster (2026-10-11, Giant Pumpkin v2): owns what the player sees, hears and feels.
  "experience-designer": ["=== EXPERIENCE REPORT ===", "Mode:", "PRINCIPLES CHECK:", "HANDOFF:", "READY FOR REVIEW"],
};

const EXPECTED_MODEL = {
  "roblox-architect": "opus", "luau-scripter": "opus", "luau-reviewer": "opus",
  "world-builder": "sonnet", "roblox-playtester": "sonnet", "computer-player": "sonnet",
  "ui-designer": "sonnet", "roblox-publisher": "sonnet", "luau-notes": "haiku",
  "experience-designer": "opus",
};

/** Upstream rules and transports this studio rejected (docs/revamp-plan.md). */
const FORBIDDEN = [
  /never stop/i, /don'?t stop/i, /perpetual/i, /you cannot stop/i, /cannot stop/i,
  /pyautogui/i, /localhost:8585/i, /game_state\.json/i, /actions\.txt/i, /pip install/i,
  /mcp__roblox-studio__run_code/i, /\brun_code\s*\(/, /insert_model/i,
  /--force/,
];

/** Things that must be present in every worker (not luau-notes). */
const REQUIRED_PHRASES = {
  studioId: /studio_id/,
  notes: /luau-notes/,
  reportPath: /Report path/,
};

function parseFrontmatter(text) {
  const m = /^---\r?\n([\s\S]*?)\r?\n---\r?\n/.exec(text);
  if (!m) return null;
  const fm = {};
  for (const line of m[1].split(/\r?\n/)) {
    const kv = /^([A-Za-z_]+):\s*(.*)$/.exec(line);
    if (kv) fm[kv[1]] = kv[2].trim();
  }
  return fm;
}

function checkFile(file) {
  const name = path.basename(file, ".md");
  const text = fs.readFileSync(file, "utf8");
  const lines = text.split(/\r?\n/);
  const errors = [];
  const warnings = [];

  const fm = parseFrontmatter(text);
  if (!fm) errors.push("no YAML frontmatter block");
  else {
    if (fm.name !== name) errors.push(`frontmatter name "${fm.name}" != filename "${name}"`);
    if (!fm.description || fm.description.length < 40) errors.push("description missing or under 40 chars");
    if (!MODELS.has(fm.model)) errors.push(`model "${fm.model}" not one of ${[...MODELS].join("/")}`);
    if (EXPECTED_MODEL[name] && fm.model !== EXPECTED_MODEL[name]) errors.push(`model is "${fm.model}", Phase 1 plan says "${EXPECTED_MODEL[name]}"`);
    if (fm.tools !== undefined && /^\[/.test(fm.tools)) errors.push("tools must be a comma-separated string, not a YAML array");
  }

  const isNotes = name === "luau-notes";
  const max = isNotes ? NOTES_MAX_LINES : MAX_LINES;
  if (lines.length > max) errors.push(`${lines.length} lines exceeds hard max ${max}`);
  else if (!isNotes && lines.length > WARN_LINES) warnings.push(`${lines.length} lines (aim under ${WARN_LINES})`);

  if (!isNotes) {
    let last = -1;
    for (const s of SECTIONS) {
      const idx = lines.findIndex((l) => l.trim() === s);
      if (idx === -1) errors.push(`missing section "${s}"`);
      else if (idx < last) errors.push(`section "${s}" is out of order`);
      else last = idx;
    }
    for (const [k, re] of Object.entries(REQUIRED_PHRASES)) {
      if (!re.test(text)) errors.push(`missing required reference: ${k} (${re})`);
    }
  }

  for (const marker of MARKERS[name] ?? []) {
    if (!text.includes(marker)) errors.push(`missing parse marker "${marker}"`);
  }
  if (!MARKERS[name]) warnings.push("not a Phase 1 agent — no marker table for it");

  lines.forEach((l, i) => {
    for (const re of FORBIDDEN) if (re.test(l)) errors.push(`line ${i + 1}: forbidden pattern ${re} — "${l.trim().slice(0, 90)}"`);
  });

  return { name, file: path.relative(ROOT, file), lines: lines.length, errors, warnings };
}

const json = process.argv.includes("--json");
const files = fs.existsSync(AGENTS_DIR)
  ? fs.readdirSync(AGENTS_DIR).filter((f) => f.endsWith(".md")).map((f) => path.join(AGENTS_DIR, f)).sort()
  : [];
const results = files.map(checkFile);
const expected = Object.keys(MARKERS);
const present = new Set(results.map((r) => r.name));
const missingAgents = expected.filter((n) => !present.has(n));

if (json) {
  console.log(JSON.stringify({ results, missingAgents }, null, 2));
} else {
  for (const r of results) {
    const status = r.errors.length ? "FAIL" : "PASS";
    console.log(`${status}  ${r.file} (${r.lines} lines)`);
    for (const e of r.errors) console.log(`        ERROR    ${e}`);
    for (const w of r.warnings) console.log(`        warning  ${w}`);
  }
  for (const n of missingAgents) console.log(`FAIL  .claude/agents/${n}.md is missing`);
}
const failed = results.filter((r) => r.errors.length).length + missingAgents.length;
if (!json) console.log(failed ? `\n${failed} agent file(s) FAILED` : `\nALL ${results.length} AGENT FILES PASS`);
process.exit(failed ? 1 : 0);
