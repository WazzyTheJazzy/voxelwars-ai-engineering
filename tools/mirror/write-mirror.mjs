#!/usr/bin/env node
// write-mirror — the disk half of the script mirror.
//
//   node T-Interactive/tools/mirror/write-mirror.mjs <manifest.json> <page1.json> [page2.json ...]
//        [--out gamemaster/src-mirror] [--prune] [--allow-partial]
//
// Inputs are the JSON strings returned by tools/mirror/dump-scripts.luau (one
// "manifest" call, then as many "page" calls as it takes), saved verbatim to
// files. Output is one file per script under --out, DataModel path preserved,
// Rojo-style suffixes so Foreman's classifier sees the right side:
//
//   ServerScriptService.Services.Round (Script)          -> ServerScriptService/Services/Round.server.luau
//   StarterPlayer.StarterPlayerScripts.Hud (LocalScript)  -> StarterPlayer/StarterPlayerScripts/Hud.client.luau
//   ReplicatedStorage.Shared.Config.Balance (ModuleScript)-> ReplicatedStorage/Shared/Config/Balance.luau
//   a Script that has script children                     -> <path>/init.server.luau
//
// Every transferred Source is re-hashed (djb2, same as the Luau side) and must
// match both the page's own hash and the manifest's; a mismatch means the MCP
// truncated the transfer, and the file is refused rather than silently written
// short. The manifest (.mirror-manifest.json) records what was written, so
// --prune can remove ONLY files this tool wrote earlier and never anything else.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

export const MANIFEST_NAME = ".mirror-manifest.json";
const FORMAT = "t-interactive-mirror/1";

export function djb2(text) {
  const bytes = Buffer.from(text, "utf8");
  let h = 5381;
  for (const b of bytes) h = (h * 33 + b) % 4294967296;
  return h;
}

/** Studio instance names may contain characters that are not legal in file names. */
export function sanitizeName(name) {
  const cleaned = String(name).replace(/[\\/:*?"<>|\u0000-\u001f]/g, "_").replace(/^\.+|\.+$/g, "").trim();
  return cleaned.length ? cleaned : "_unnamed";
}

export function suffixFor(entry) {
  if (entry.className === "ModuleScript") return ".luau";
  if (entry.className === "LocalScript") return ".client.luau";
  if (entry.className === "Script") return entry.runContext === "Client" ? ".client.luau" : ".server.luau";
  return ".luau";
}

function parseDump(text, label) {
  let data;
  try {
    data = JSON.parse(text);
  } catch (err) {
    throw new Error(`${label}: not JSON (${err.message})`);
  }
  // execute_luau results are sometimes saved double-encoded (a JSON string of JSON).
  if (typeof data === "string") data = JSON.parse(data);
  if (data?.format !== FORMAT) throw new Error(`${label}: unexpected format ${JSON.stringify(data?.format)} (expected ${FORMAT})`);
  if (!Array.isArray(data.scripts)) throw new Error(`${label}: no scripts array`);
  return data;
}

/** Relative file path for an entry, given the set of all script paths (for the init convention). */
export function relPathFor(entry, allPaths) {
  const parts = entry.pathParts.map(sanitizeName);
  const dotted = entry.path + ".";
  const hasScriptChildren = [...allPaths].some((p) => p !== entry.path && p.startsWith(dotted));
  const suffix = suffixFor(entry);
  if (hasScriptChildren) return path.posix.join(...parts, `init${suffix}`);
  const last = parts.pop();
  return path.posix.join(...parts, `${last}${suffix}`);
}

/**
 * Merge a manifest dump with page dumps into { entries, problems }.
 * Exported so the tests can drive it without touching the CLI.
 */
export function mergeDumps(dumps) {
  const manifest = dumps.find((d) => d.mode === "manifest");
  if (!manifest) throw new Error("no manifest dump given (run dump-scripts.luau with MODE = \"manifest\" first)");
  const byPath = new Map();
  for (const s of manifest.scripts) byPath.set(s.path, { ...s, source: undefined });
  const problems = [];
  for (const d of dumps) {
    if (d.mode !== "page") continue;
    if (d.place?.placeId !== manifest.place?.placeId || d.total !== manifest.total) {
      problems.push(`page ${d.page ?? "?"}: place/total differs from the manifest (placeId ${d.place?.placeId} vs ${manifest.place?.placeId}, total ${d.total} vs ${manifest.total}) — re-dump everything in one session`);
    }
    for (const s of d.scripts) {
      const m = byPath.get(s.path);
      if (!m) { problems.push(`page ${d.page ?? "?"}: ${s.path} is not in the manifest`); continue; }
      if (typeof s.source !== "string") { problems.push(`${s.path}: Source missing in page ${d.page ?? "?"}`); continue; }
      const h = djb2(s.source);
      if (h !== s.hash || h !== m.hash) {
        problems.push(`${s.path}: hash mismatch (manifest ${m.hash}, page ${s.hash}, received ${h}) — truncated transfer; lower PAGE_SIZE and re-dump this page`);
        continue;
      }
      m.source = s.source;
    }
  }
  const entries = [...byPath.values()];
  const missing = entries.filter((e) => e.sourceReadable !== false && typeof e.source !== "string").map((e) => e.path);
  const unreadable = entries.filter((e) => e.sourceReadable === false).map((e) => e.path);
  return { manifest, entries, problems, missing, unreadable };
}

export function writeMirror(dumps, { out, prune = false, allowPartial = false, now = new Date().toISOString() } = {}) {
  const { manifest, entries, problems, missing, unreadable } = mergeDumps(dumps);
  const complete = missing.length === 0 && problems.length === 0;
  if (!complete && !allowPartial) {
    return { ok: false, complete, written: [], removed: [], problems, missing, unreadable };
  }
  fs.mkdirSync(out, { recursive: true });
  const manifestPath = path.join(out, MANIFEST_NAME);
  const previous = fs.existsSync(manifestPath) ? JSON.parse(fs.readFileSync(manifestPath, "utf8")) : null;

  const allPaths = new Set(entries.map((e) => e.path));
  const files = {};
  const written = [];
  for (const e of entries) {
    if (typeof e.source !== "string") continue;
    const rel = relPathFor(e, allPaths);
    const full = path.join(out, rel);
    fs.mkdirSync(path.dirname(full), { recursive: true });
    // Studio Sources are LF; write bytes as-is so the mirror diffs cleanly.
    fs.writeFileSync(full, e.source, "utf8");
    files[rel] = { path: e.path, className: e.className, runContext: e.runContext ?? null, enabled: e.enabled ?? null, lines: e.lines, bytes: e.bytes, hash: e.hash };
    written.push(rel);
  }

  const removed = [];
  if (prune && previous?.files) {
    for (const rel of Object.keys(previous.files)) {
      if (files[rel]) continue;
      const full = path.join(out, rel);
      if (fs.existsSync(full)) { fs.unlinkSync(full); removed.push(rel); }
    }
    // drop directories the prune emptied (only under out)
    pruneEmptyDirs(out);
  }

  const record = {
    format: FORMAT,
    at: now,
    place: manifest.place,
    complete,
    count: Object.keys(files).length,
    total: manifest.total,
    missing,
    unreadable,
    problems,
    files,
  };
  fs.writeFileSync(manifestPath, JSON.stringify(record, null, 2) + "\n");
  return { ok: complete, complete, written, removed, problems, missing, unreadable, manifestPath };
}

function pruneEmptyDirs(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const full = path.join(dir, entry.name);
    pruneEmptyDirs(full);
    if (fs.readdirSync(full).length === 0) fs.rmdirSync(full);
  }
}

function cli(argv) {
  const args = [...argv];
  const flag = (name) => { const i = args.indexOf(name); if (i === -1) return false; args.splice(i, 1); return true; };
  const opt = (name, dflt) => { const i = args.indexOf(name); if (i === -1) return dflt; const v = args[i + 1]; args.splice(i, 2); return v; };
  const prune = flag("--prune");
  const allowPartial = flag("--allow-partial");
  const out = path.resolve(opt("--out", path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..", "..", "..", "gamemaster", "src-mirror")));
  const inputs = args;
  if (!inputs.length) {
    console.log("usage: write-mirror.mjs <manifest.json> <page.json...> [--out DIR] [--prune] [--allow-partial]");
    process.exit(1);
  }
  const dumps = inputs.map((f) => parseDump(fs.readFileSync(f, "utf8"), f));
  const res = writeMirror(dumps, { out, prune, allowPartial });
  for (const p of res.problems) console.error(`PROBLEM  ${p}`);
  for (const m of res.missing) console.error(`MISSING  ${m} (no page carried its Source)`);
  for (const u of res.unreadable) console.error(`SKIPPED  ${u} (Source not readable at this security level)`);
  if (!res.ok && !allowPartial) {
    console.error(`MIRROR NOT WRITTEN — ${res.problems.length} problem(s), ${res.missing.length} missing. Dump the missing pages and run again, or pass --allow-partial to write what arrived (mirror-gate will refuse an incomplete mirror).`);
    process.exit(2);
  }
  console.log(`mirror: ${res.written.length} file(s) written to ${out}${res.removed.length ? `, ${res.removed.length} pruned` : ""}${res.complete ? "" : " (INCOMPLETE)"}`);
  for (const r of res.removed) console.log(`  pruned ${r}`);
  process.exit(res.complete ? 0 : 3);
}

const invokedDirectly = process.argv[1] && pathToFileURL(path.resolve(process.argv[1])).href === import.meta.url;
if (invokedDirectly) cli(process.argv.slice(2));
