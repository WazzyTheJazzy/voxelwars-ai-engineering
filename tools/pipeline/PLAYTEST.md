# The runtime gate

Open Cloud **loads** a place without **running** its Scripts, so `foreman verify`
can never tell you whether the round loop advanced, whether the server built its
remotes, or whether a spinner spins. That has to happen in a real play session.

The Roblox Studio MCP can drive one. This is the sequence — it is a step the
agent performs, because the MCP is reachable from a Claude session and not from
a shell.

## Sequence

1. **Open Studio on the build.**
   `powershell -File pipeline\open-staging.ps1` — it opens the local
   `releases/staging.rbxl`, not the cloud place. The `roblox-studio:` protocol
   handler was tried twice on 2026-08-30 and both times produced a generic
   window that never loaded the place; opening the file by path worked every
   time. The bytes are identical to what `stage` published, and the gate proves
   it by matching the build's hash.
   Confirm with `list_roblox_studios` — you want the `staging.rbxl` entry, and
   note its id. **The MCP only attaches when "MCP server" is enabled in Studio's
   Assistant settings**; if `list_roblox_studios` comes back empty, that setting
   is off, not the place.
2. `get_studio_state` → expect `Edit`.
3. `start_stop_play` with `is_start: true`. `get_studio_state` again; you now
   want **Server** in Available DataModels.
4. `execute_luau` with `datamodel_type: "Server"` and the contents of
   `games/gauntlet/playtest/runtime.luau` as `code`. It returns a JSON string.
   (Strip the `--!strict` line and the type annotations — the command channel
   runs the chunk directly.)
5. `get_console_output` — read it even when the suite passes. It carries the
   warnings the suite does not assert on.
6. `start_stop_play` with `is_start: false`. **Always**, including after a
   failure; a Studio left in play blocks the next run.
7. Write the JSON to a file and record it:
   `node pipeline/foreman.mjs playtest-record gauntlet <file>.json`
8. `node pipeline/foreman.mjs ship gauntlet`.

## What the gate enforces

`ship` refuses to publish live unless `releases/last-playtest.json` says `ok`,
carries the **sha256 of exactly the build that would ship**, and is younger than
`playtestMaxAgeMinutes` (90 by default). Keyed on bytes, not on a version number,
because `ship` re-stages before publishing and that would otherwise invalidate
the playtest you just ran on identical content. Change one balance value and the
gate correctly refuses until you re-run it — verified 2026-08-30.

A passing headless `verify` is not enough and is not meant to be. On 2026-08-30
`verify` passed 6/6 while the runtime playtest failed 6 checks: `DataService`
called `GetDataStore` at module scope, which throws in an unpublished place, so
every dependent module failed to require, no remotes were created and nothing was
built. A completely dead server, and the headless suite was green.

`--force` bypasses it. Do not use it. If the playtest fails, either the change is
broken or the suite is wrong — both are worth stopping for.

## When Studio cannot be reached

If the desktop is asleep, Studio is signed out, or no MCP-visible instance has
the staging place open, **do not ship**. Do the week's work, commit it to the
source tree, leave the playtest record stale so the gate stays shut, and say so
in the report. A release nobody watched run is exactly the release that should
wait.
