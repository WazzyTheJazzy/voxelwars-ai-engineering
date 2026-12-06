// Source tree scanner. Classifies every Luau file by where it runs in the
// DataModel, because almost every security question is really "which side is
// this on?". Classification is by path first (authoritative in a Rojo tree),
// then by filename suffix (.server.lua / .client.lua) as a fallback.
import fs from "node:fs";
import path from "node:path";

const SERVER_ROOTS = ["ServerScriptService", "ServerStorage"];
const CLIENT_ROOTS = ["StarterPlayer", "StarterPlayerScripts", "StarterCharacterScripts", "StarterGui", "ReplicatedFirst", "PlayerScripts"];
const SHARED_ROOTS = ["ReplicatedStorage", "Workspace", "Lighting", "SoundService"];

export function classify(relPath) {
  const parts = relPath.split(path.sep);
  const base = path.basename(relPath);
  if (/\.server\.(lua|luau)$/i.test(base)) return "server";
  if (/\.client\.(lua|luau)$/i.test(base)) return "client";
  for (const p of parts) {
    if (SERVER_ROOTS.includes(p)) return "server";
    if (CLIENT_ROOTS.includes(p)) return "client";
  }
  for (const p of parts) if (SHARED_ROOTS.includes(p)) return "shared";
  return "unknown";
}

export function walk(root, { exts = [".lua", ".luau"] } = {}) {
  const out = [];
  if (!fs.existsSync(root)) return out;
  const stack = [root];
  while (stack.length) {
    const dir = stack.pop();
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) {
        if (entry.name === ".git" || entry.name === "node_modules") continue;
        stack.push(full);
      } else if (exts.some((e) => entry.name.toLowerCase().endsWith(e))) {
        out.push(full);
      }
    }
  }
  return out.sort();
}

export function loadSources(root) {
  return walk(root).map((full) => {
    const rel = path.relative(root, full);
    const text = fs.readFileSync(full, "utf8");
    return { full, rel, side: classify(rel), text, clean: stripComments(text), lines: text.split("\n") };
  });
}

/** Line number (1-based) for a character index. */
export function lineAt(text, index) {
  return text.slice(0, index).split("\n").length;
}

/** The n lines around a line number, for readable findings. */
export function context(file, line, before = 2, after = 2) {
  const s = Math.max(0, line - 1 - before);
  const e = Math.min(file.lines.length, line + after);
  return file.lines.slice(s, e).map((l, i) => `${s + i + 1}| ${l}`).join("\n");
}

/**
 * Blank out Luau comments while preserving every byte offset and line number,
 * so findings still point at the right line. Matching against raw source makes
 * a commented-out call look live, which produces confident nonsense.
 */
export function stripComments(text) {
  const out = text.split("");
  let i = 0;
  const n = text.length;
  let inString = null; // quote char
  while (i < n) {
    const c = text[i];
    const next = text[i + 1];
    if (inString) {
      if (c === "\\") { i += 2; continue; }
      if (c === inString) inString = null;
      i++;
      continue;
    }
    if (c === '"' || c === "'") { inString = c; i++; continue; }
    if (c === "-" && next === "-") {
      // long comment --[[ ... ]] or --[==[ ... ]==]
      const long = /^--\[(=*)\[/.exec(text.slice(i, i + 12));
      if (long) {
        const close = `]${long[1]}]`;
        const end = text.indexOf(close, i + long[0].length);
        const stop = end === -1 ? n : end + close.length;
        for (let k = i; k < stop; k++) if (out[k] !== "\n") out[k] = " ";
        i = stop;
        continue;
      }
      let k = i;
      while (k < n && text[k] !== "\n") { out[k] = " "; k++; }
      i = k;
      continue;
    }
    i++;
  }
  return out.join("");
}

const OPENERS = /\b(function|then|do)\b/g;
const CLOSERS = /\bend\b/g;

/**
 * From a `function` keyword index, return [start, end) of the whole function
 * body by balancing Luau block keywords. Approximate but stable enough to tell
 * "this call happens inside that handler" from "this call is elsewhere".
 */
export function extractBlock(text, startIndex, limit = 20000) {
  const slice = text.slice(startIndex, startIndex + limit);
  const events = [];
  let m;
  OPENERS.lastIndex = 0;
  while ((m = OPENERS.exec(slice)) !== null) {
    const before = slice.slice(Math.max(0, m.index - 10), m.index);
    if (m[1] === "then" && /elseif\s*$|elseif[^\n]*$/.test(before)) continue;
    events.push({ i: m.index, delta: 1 });
  }
  CLOSERS.lastIndex = 0;
  while ((m = CLOSERS.exec(slice)) !== null) events.push({ i: m.index, delta: -1 });
  events.sort((a, b) => a.i - b.i);
  let depth = 0;
  for (const e of events) {
    depth += e.delta;
    if (depth === 0) return [startIndex, startIndex + e.i + 3];
  }
  return [startIndex, startIndex + Math.min(slice.length, 2500)];
}
