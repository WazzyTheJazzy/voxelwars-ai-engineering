// Produces a command-channel-safe copy of a playtest suite: the Studio MCP runs
// the chunk directly, and PLAYTEST.md records that `--!strict` and the type
// annotations have to come off first. Exact replacements only — a regex that
// tried to strip annotations generally would eat the string interpolations.
import { readFileSync, writeFileSync } from "node:fs";

const [, , inPath, outPath] = process.argv;
let src = readFileSync(inPath, "utf8");

const REPLACEMENTS = [
  ["--!strict\n", ""],
  ["local checks: { { name: string, ok: boolean, detail: string? } } = {}", "local checks = {}"],
  [
    "local function check(name: string, ok: boolean, detail: string?)",
    "local function check(name, ok, detail)",
  ],
  ["local logErrors: { string } = {}", "local logErrors = {}"],
  ["local nobody = nil :: any", "local nobody = nil"],
  ["local function sameColor(a: Color3, b: Color3): boolean", "local function sameColor(a, b)"],
];

for (const [from, to] of REPLACEMENTS) {
  if (!src.includes(from)) {
    console.error(`MISSING: ${JSON.stringify(from.slice(0, 60))}`);
    process.exit(1);
  }
  src = src.split(from).join(to);
}

// Nothing annotated may survive. `::` casts and `: type` in a local declaration
// are the two shapes that have bitten this before.
const leftovers = src.split("\n").filter((l) => / :: |^local \w+: /.test(l));
if (leftovers.length) {
  console.error("LEFTOVER ANNOTATIONS:\n" + leftovers.join("\n"));
  process.exit(1);
}

writeFileSync(outPath, src);
console.log(`stripped -> ${outPath} (${src.split("\n").length} lines)`);
