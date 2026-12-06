# Smoke cycle prompt (Phase 1 verification)

Run in a FRESH Claude Code session started from the repo root with Studio open on a
throwaway place and the `Roblox_Studio` MCP server loaded (`claude mcp get Roblox_Studio`
shows Connected). Paste everything below the line as the first message.

---

Task: smoke cycle — one button that counts clicks.

You are the Game Master (CLAUDE.md). Roblox Studio is open on the throwaway place "Place1" (File > New; never an archived game, never Beastlands) with "Enable Studio as MCP server" on, and the MCP server Roblox_Studio is attached to this session (tools mcp__Roblox_Studio__*). Aiden is at the PC but will not intervene; work unattended.

Run ONE cycle, steps 1-7 exactly as CLAUDE.md describes, treating the concept "one button that counts clicks" as the genre for this smoke cycle:
1. Load state, note the start time, create gamemaster/reports/cycle-001/, list_roblox_studios and record the studio_id for Place1.
2. roblox-architect writes a short blueprint for the concept: a SpawnLocation, one clickable button in the world (a Part with a ClickDetector or ProximityPrompt, tagged Interactable) AND a ScreenGui TextButton "CountButton" with a TextLabel "TotalLabel"; server-authoritative counting (client sends intent only, server rate-limits and counts), the total published as the player's leaderstat "Clicks" and mirrored to the ReplicatedStorage attribute "TotalClicks"; win condition for the play-test: TotalClicks >= 3. Every tunable in ReplicatedStorage.Shared.Config.Balance. Kits: none. Content label target: Minimal.
3. luau-scripter creates the scripts; world-builder builds the spawn, the button part and a small floor.
4. Mirror + mirror-gate, then luau-reviewer; fix until VERDICT: PASS. 4b: ui-designer polishes the ScreenGui.
5. Mirror + mirror-gate again (must PASS); roblox-playtester (eight tests incl. server boots clean).
6. Install the helpers (node scripts/build-install.mjs), then computer-player plays: it must press the button through MCP input (user_mouse_input on the TextButton by instance path and/or the world button) at least three times and verify TotalClicks >= 3 in a Server snapshot; then stop the play session.
7. Record progress (state.json incl. last_cycle with started/finished/duration_min/agents_called/mcp_calls_estimate/context_estimate), buglist, STUDIO.md "Now" one line, session-log one entry, commit "cycle 1: smoke cycle — click counter" and push.

Do NOT run step 8: no staging, no publishing, no Open Cloud calls, never touch T-Interactive/.secrets. Do not create a universe. If a step cannot be completed, do not fake it: record exactly what failed in the report and in state.json. Leave Studio in Edit mode (start_stop_play is_start false) before you finish. End with the === CYCLE #1 COMPLETE === report including the MEASURED line.
