// GATE: schema-guard
// Player data is the one thing a bad weekly release can destroy permanently.
// This gate refuses a build whose saved-data shape changed without a version
// bump and a migration.
import fs from "node:fs";
import path from "node:path";
import crypto from "node:crypto";

const SNAPSHOT = "releases/.schema-snapshot.json";

/** The text with Luau comments removed (long `--[[ ]]` / `--[=[ ]=]` first, then line `--`). A `--`
 * inside a string is cut too; that can only hide a migration (a false S3), never invent one. */
const stripComments = (text) => text.replace(/--\[(=*)\[[\s\S]*?\]\1\]/g, "").replace(/--[^\n]*/g, "");

/** The body of every `MIGRATIONS ... = { ... }` table literal (braces balanced), in order. The type
 * annotation may span lines, and one wrapper call such as `table.freeze({` is allowed. */
function migrationsTables(code) {
  const bodies = [];
  const re = /\bMIGRATIONS\b[^=]*?=\s*(?:[\w.]+\s*\(\s*)?\{/gi;
  for (let m = re.exec(code); m; m = re.exec(code)) {
    const start = m.index + m[0].length;
    let depth = 1;
    let i = start;
    for (; i < code.length && depth > 0; i++) {
      if (code[i] === "{") depth++;
      else if (code[i] === "}") depth--;
    }
    bodies.push(code.slice(start, depth === 0 ? i - 1 : i));
  }
  return bodies;
}

/**
 * Is there a migration keyed by version `v`? Outside comments, one of:
 *   `MIGRATIONS[v] = ...`; an entry `[v] = ...` inside the `MIGRATIONS = { ... }` table; a
 *   table-entry `[v] = function` (after `{`, `,`, `;` or a line start); `from = v`; or a function
 *   named `migrate<v>` / `migrateV<v>` / `migrateFrom<v>`.
 * Every number is bounded, so `from = 10`, `migrate10` or `SLOTS[1]` never count for v = 1.
 */
export function hasMigrationFrom(text, v) {
  const code = stripComments(text);
  const n = String(v);
  const entry = new RegExp(String.raw`(?:^|[{,;])\s*\[\s*${n}\s*\]\s*=(?!=)`, "m");
  if (new RegExp(String.raw`\bMIGRATIONS\s*\[\s*${n}\s*\]\s*=(?!=)`, "i").test(code)) return true;
  if (migrationsTables(code).some((body) => entry.test(body))) return true;
  if (new RegExp(String.raw`(?:^|[{,;])\s*\[\s*${n}\s*\]\s*=\s*function\b`, "m").test(code)) return true;
  if (new RegExp(String.raw`\bfrom\s*=\s*${n}(?![\w.])`).test(code)) return true;
  return new RegExp(String.raw`\bmigrate_?(?:from_?)?v?_?${n}(?!\w)`, "i").test(code);
}

export function run({ files, gameDir, config }) {
  const findings = [];
  const schemaRel = config.dataSchemaFile;
  if (!schemaRel) return { gate: "schema-guard", stats: { skipped: true }, findings };

  const schemaPath = path.join(gameDir, schemaRel);
  if (!fs.existsSync(schemaPath)) {
    return {
      gate: "schema-guard",
      stats: {},
      findings: [{
        id: "S0", severity: "high", gate: "schema-guard", file: schemaRel, line: 0,
        title: "Configured data schema file does not exist",
        detail: `game.json points dataSchemaFile at ${schemaRel}, which is missing.`,
        remedy: "Fix the path in game.json or add the schema module.",
      }],
    };
  }

  const text = fs.readFileSync(schemaPath, "utf8");
  const hash = crypto.createHash("sha256").update(text).digest("hex").slice(0, 16);
  const versionMatch = /SCHEMA_VERSION\s*=\s*(\d+)/.exec(text);
  const version = versionMatch ? Number(versionMatch[1]) : null;

  if (version === null) {
    findings.push({
      id: "S1", severity: "high", gate: "schema-guard", file: schemaRel, line: 0,
      title: "No SCHEMA_VERSION constant in the data schema",
      detail: "Without a version there is no way to migrate old saves when the shape changes.",
      remedy: "Add `local SCHEMA_VERSION = 1` and store it on every profile.",
    });
  }

  const snapPath = path.join(gameDir, SNAPSHOT);
  const prev = fs.existsSync(snapPath) ? JSON.parse(fs.readFileSync(snapPath, "utf8")) : null;

  if (prev && prev.hash !== hash && version !== null && prev.version === version) {
    findings.push({
      id: "S2", severity: "critical", gate: "schema-guard", file: schemaRel, line: 0,
      title: `Player data shape changed but SCHEMA_VERSION is still ${version}`,
      detail:
        "The saved-profile module differs from the last shipped build while the version constant " +
        "stayed put. Existing players' saves will be read with the wrong shape.",
      remedy: `Bump SCHEMA_VERSION to ${version + 1} and add a migration from ${version}.`,
    });
  }

  if (prev && prev.hash !== hash && version !== null && version > prev.version) {
    if (!hasMigrationFrom(text, prev.version)) {
      findings.push({
        id: "S3", severity: "critical", gate: "schema-guard", file: schemaRel, line: 0,
        title: `SCHEMA_VERSION moved ${prev.version} -> ${version} with no migration for ${prev.version}`,
        detail: "Players still holding a v" + prev.version + " profile have nothing to upgrade them.",
        remedy: `Add a migration entry keyed ${prev.version} that converts old profiles forward.`,
      });
    }
  }

  return {
    gate: "schema-guard",
    stats: { version, hash, previous: prev ?? null },
    snapshot: { path: snapPath, data: { version, hash, at: new Date().toISOString() } },
    findings,
  };
}
