// Selene (static analysis with the Roblox std) and StyLua (format) as gate
// inputs. Both are resolved per-platform like rojo; both degrade to a skipped
// stat rather than a crash when the binary is absent, so `gate` still runs on
// a machine that has not bootstrapped — but a skip is reported, never silent.
// Neither ever sees the CI key: both run with childEnv() (lib/build.mjs).
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { childEnv } from "./build.mjs";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const VENDOR = path.resolve(HERE, "..", "vendor");

function resolveBin(name) {
  const candidates = [
    process.env[`${name.toUpperCase()}_BIN`],
    path.join(os.homedir(), ".local", "bin", name),
    path.join(VENDOR, `${name}.exe`),
    path.join(VENDOR, name),
  ].filter(Boolean);
  for (const c of candidates) if (fs.existsSync(c)) return c;
  return null;
}

export function runSelene(gameDir, srcDir = "src") {
  const bin = resolveBin("selene");
  if (!bin) return { gate: "selene", stats: { skipped: "binary not installed — run bootstrap" }, findings: [] };
  const res = spawnSync(bin, ["--display-style", "quiet", "--no-summary", srcDir], {
    cwd: gameDir, env: childEnv(), encoding: "utf8", timeout: 120000,
  });
  const out = `${res.stdout ?? ""}${res.stderr ?? ""}`.trim();
  const findings = [];
  // quiet style: src/path/file.luau:12:3: warning[lint_name]: message
  for (const line of out.split("\n")) {
    const m = /^(.+?):(\d+):\d+:\s*(error|warning)\[([\w-]+)\]:\s*(.+)$/.exec(line.trim());
    if (!m) continue;
    findings.push({
      id: m[3] === "error" ? "L1" : "L2",
      severity: m[3] === "error" ? "high" : "low",
      gate: "selene",
      file: m[1],
      line: Number(m[2]),
      title: `[${m[4]}] ${m[5]}`,
      detail: `Selene ${m[3]} (${m[4]}).`,
      remedy: m[3] === "error" ? "Fix before shipping — Selene errors are real defects." : "Advisory; clean up when touching the file.",
    });
  }
  if (res.status !== 0 && findings.length === 0 && out) {
    findings.push({
      id: "L0", severity: "high", gate: "selene", file: srcDir, line: 0,
      title: "Selene failed to run", detail: out.slice(0, 800), remedy: "Fix the selene.toml / std generation problem.",
    });
  }
  return { gate: "selene", stats: { exit: res.status, findings: findings.length }, findings };
}

export function runStyluaCheck(gameDir, srcDir = "src") {
  const bin = resolveBin("stylua");
  if (!bin) return { gate: "stylua", stats: { skipped: "binary not installed — run bootstrap" }, findings: [] };
  const res = spawnSync(bin, ["--check", srcDir], { cwd: gameDir, env: childEnv(), encoding: "utf8", timeout: 120000 });
  const dirty = (`${res.stdout ?? ""}`.match(/^Diff in (.+):$/gm) ?? []).map((l) => l.replace(/^Diff in |:$/g, ""));
  const findings = dirty.map((f) => ({
    id: "F1", severity: "low", gate: "stylua", file: f, line: 0,
    title: "File is not stylua-formatted",
    detail: "Formatting drift. Non-blocking, but it makes diffs noisy.",
    remedy: `Run: node foreman.mjs fmt <game>`,
  }));
  return { gate: "stylua", stats: { exit: res.status, dirty: dirty.length }, findings };
}

export function runStyluaFormat(gameDir, srcDir = "src") {
  const bin = resolveBin("stylua");
  if (!bin) throw new Error("stylua not installed — run bootstrap first");
  const res = spawnSync(bin, [srcDir], { cwd: gameDir, env: childEnv(), encoding: "utf8", timeout: 120000 });
  if (res.status !== 0) throw new Error(`stylua failed: ${res.stderr}`);
  return true;
}
