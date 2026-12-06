import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const VENDOR = path.resolve(HERE, "..", "vendor");

/** The environment variables that carry the CI key or point at it (lib/opencloud.mjs). */
export const KEY_ENV_VARS = Object.freeze(["ROBLOX_OPENCLOUD_KEY", "ROBLOX_OPENCLOUD_KEY_FILE"]);

/**
 * The environment for a child tool (rojo, selene, stylua): process.env plus
 * `extra`, without KEY_ENV_VARS. No build or lint tool needs the CI key, so none
 * gets it. Names compare case-insensitively (Windows environment names do).
 */
export function childEnv(extra = {}) {
  const env = { ...process.env, ...extra };
  const drop = new Set(KEY_ENV_VARS.map((v) => v.toUpperCase()));
  for (const name of Object.keys(env)) if (drop.has(name.toUpperCase())) delete env[name];
  return env;
}

/**
 * Find the rojo binary. The pipeline runs in two places — the Linux VM behind
 * device_bash, and Windows directly (Claude Code) — so resolve rather than
 * assume. Vendored copies live in pipeline/vendor/ and are checked last so a
 * system install always wins.
 */
export function resolveRojo() {
  const candidates = [
    process.env.ROJO_BIN,
    path.join(os.homedir(), ".local", "bin", "rojo"),
    path.join(VENDOR, "rojo.exe"),
    path.join(VENDOR, "rojo"),
  ].filter(Boolean);
  for (const c of candidates) {
    if (fs.existsSync(c)) return c;
  }
  return "rojo"; // fall back to PATH; execFileSync will report if it is absent
}

export function rojoBuild(gameDir, outPath, projectFile = "default.project.json") {
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  const bin = resolveRojo();
  const env = childEnv({ PATH: `${path.join(os.homedir(), ".local", "bin")}${path.delimiter}${process.env.PATH}` });
  let stdout;
  try {
    stdout = execFileSync(bin, ["build", projectFile, "--output", outPath], {
      cwd: gameDir, env, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"],
    });
  } catch (err) {
    const detail = [err.stderr, err.stdout].filter(Boolean).join("\n").trim();
    throw new Error(
      `rojo build failed (using "${bin}").\n${detail || err.message}\n` +
      `If rojo is missing, run pipeline/bootstrap.sh (Linux) or bootstrap.ps1 (Windows).`,
    );
  }
  const size = fs.statSync(outPath).size;
  return { outPath, size, stdout, bin };
}
