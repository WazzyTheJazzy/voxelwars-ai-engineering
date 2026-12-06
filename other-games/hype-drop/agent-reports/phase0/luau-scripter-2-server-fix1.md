=== SCRIPTER REPORT ===
Cycle: 1 (HYPE DROP Phase 0; fix round 1, server)
Studio: 70c5f27e-7def-417d-a392-06136f729f0d (place "music game", placeId 106505494394351), PlaceVersion 109 after the place closed at 22:57 and reopened. Balance and RateLimiter were written before the close on studio_id 8bd24564-0554-4884-ac3a-dc94a1856842 and are present in v109. ProgressionService, RhythmService and Analytics were written after your GO.
Report path: T-Interactive/games/drop/reports/phase0/luau-scripter-2-server-fix1.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), amended by reports/06-roblox-architect-rev3-production-plan.md (revision 3) and reports/09-roblox-architect-rev3.1-fit.md (revision 3.1); an RB block beats rev 3, and rev 3 beats rev 2
Mode: B targeted fixes
Task: Apply the four fixes in reports/phase0/luau-reviewer-1-server.md: #1 a RateLimiter token bucket with Balance.RemoteBursts (Rhythm_TapBatch = 3); #2 ProgressionService stamps lastSeen and playSeconds every Data.AutosaveSeconds and in clear; #3 RhythmService.onTapBatch drops the Playing check; #4 Balance.Analytics.CalibrationLogGapSeconds plus a per-player CalibrationApplied gap in Analytics. The client side of #1 (the client reviewer's #3) is not part of this round.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 561 -> 572 lines) — adds RemoteBursts { Rhythm_TapBatch = 3 } after RemoteCooldowns (#1) and Analytics.CalibrationLogGapSeconds = 60 (#4). The text is the reviewer's, verbatim. One multi_edit with 2 exact-string edits; nothing else touched [surgical]
- ServerScriptService.Services.RateLimiter (ModuleScript, 37 -> 53 lines) — a token bucket per player and key. It refills one call per RemoteCooldowns gap and holds Balance.RemoteBursts[key] calls (1 when the key has no row, which is the old minimum gap). This is the reviewer's whole replacement module, verbatim (#1) [rewrite]
- ServerScriptService.Services.ProgressionService (ModuleScript, 736 -> 764 lines) — the review's six edits (a)-(f), verbatim (#2):
  - Session.stampedAt replaces startedAt, and _stampAccumulator is added.
  - playSeconds counts from the last stamp.
  - New stamp(player, session) and onHeartbeat(dt). onHeartbeat runs every Data.AutosaveSeconds and stamps each session whose player.Parent == Players and PlayerData.canWrite is true.
  - onJoin seeds stampedAt, clear does one last stamp, and init connects RunService.Heartbeat.
  [rewrite, 3 chunks]
- ServerScriptService.Services.RhythmService (ModuleScript, 1064 -> 1067 lines) — in onTapBatch, "or not track.playing" is removed from the guard and the reviewer's three comment lines are added (lines 722-727) (#3) [surgical]
- ServerScriptService.Services.Analytics (ModuleScript, 386 -> 401 lines) — the review's edits b, c and d, verbatim (#4):
  - A per-player _calibrationAt table.
  - custom() logs CalibrationApplied at most once per player per Balance.Analytics.CalibrationLogGapSeconds, and never recreates the entry of a player who has left.
  - clear() forgets the player.
  [rewrite, 2 chunks]

CONFIG ADDED:
- Balance.RemoteBursts = { Rhythm_TapBatch = 3 } :: { [string]: number } (lines 43-49)
- Balance.Analytics.CalibrationLogGapSeconds = 60 (lines 483-485)

REMOTES:
- No remote was added, renamed or removed, and no payload changed. Two handlers behave differently now:
- Rhythm_TapBatch (RemoteEvent, client->server, payload: {number}) fired by StarterPlayer.StarterPlayerScripts.Client.BeatInput:103, handled by ServerScriptService.Services.RhythmService (onTapBatch: burst 3 in RateLimiter, no Playing check)
- Settings_Set (RemoteEvent, client->server, payload: (settingIndex: number, valueIndex: number)) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState:1192, handled by ServerScriptService.Services.ProgressionService (onSettingsSet: its CalibrationApplied event is now rate-limited inside Analytics)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- #1 [MEDIUM] ReplicatedStorage.Shared.Config.Balance + ServerScriptService.Services.RateLimiter — added the RemoteBursts block after RemoteCooldowns, then replaced RateLimiter's _lastCall minimum gap with the reviewer's token bucket. This is your recorded decision to depart from "RateLimiter verbatim" (A:126, A:311). Balance was written first, so RateLimiter never reads a missing table — VERIFIED:
  - Balance went from 21268 bytes / FNV edb7d50a to 21890 / 4d64c26a. That is byte-identical to the repo mirror's Balance with the same two anchored edits applied locally, so nothing else moved. "RemoteBursts =" appears once (line 47). A fresh clone requires to RemoteBursts.Rhythm_TapBatch = 3, and the table is frozen.
  - RateLimiter went from 1124 / 8ad64918 to 1771 / 3b6c04f2, equal to the local file.
  - Behaviour, tested on a clone wired to a fresh Balance clone:
    - Rhythm_TapBatch, four calls in one frame: allow, allow, allow, refuse. 0.12 s later: one more allowed, then refused. After 0.35 s idle the bucket is back to 3 (YYYn) and never goes higher.
    - Gear_Buy (no burst row): Ynn in one frame; refused at 0.1 s; allowed 0.22 s after the last allowed call, then refused; Yn after 1 s idle. That is exactly the old 0.2 s minimum gap.
    - An unknown key uses Default 0.25 with burst 1. clear(player) resets. A player with Parent nil is refused and gets no entry.
- #2 [MEDIUM] ServerScriptService.Services.ProgressionService — applied the six edits: (a) Session.stampedAt, (b) _stampAccumulator, (c) playSeconds from the last stamp plus stamp() and onHeartbeat(), (d) onJoin seeds stampedAt, (e) clear does one last stamp, (f) init connects RunService.Heartbeat(onHeartbeat). Six changes, so it went in as one full rewrite in 3 chunks — VERIFIED:
  - 25697 / 2e050f1d -> 26912 / 4d645057, equal to the local file. The chunk byte counts came back as planned: 11942, 23913, 26912.
  - "startedAt" occurs 0 times and "stampedAt" 5 times. There is one "local function stamp(" and one "RunService.Heartbeat:Connect(onHeartbeat)" (line 761). Lines 753-764, read back, end at "return table.freeze(ProgressionService)".
  - stamp relies on PlayerData.update(player, mutator): boolean (PlayerData:1154), which never yields. It returns false while the session is releasing or on any reconcile warning; the seconds then stay unstamped and the next stamp picks them up. It also relies on PlayerData.canWrite (PlayerData:1216).
  - The stamp writes only existing whole-number fields (lastSeen, stats.playSeconds), so the saved shape does not change.
- #3 [LOW] ServerScriptService.Services.RhythmService — the onTapBatch guard is now "if state == nil or track == nil then", followed by the reviewer's three comment lines. One exact-string multi_edit — VERIFIED:
  - 35841 / 7f67aa4e -> 36077 / 25430b65, equal to the local file. The old guard text occurs 0 times and the new one once. Lines 717-731 read back.
  - canUseHypeShot keeps its own "not track.playing" check, so a Hype Shot is still refused in a Gap.
  - Checked against SetService: startTrack runs RhythmService.onTrackStart when the Gap begins, before any Gap batch can arrive. So syncSerial and bossHits = 0 happen first, and a beat-0 tap scored in the Gap keeps its slot, combo and boss hit.
  - A late tap for the track that just ended maps to a negative slot of the next track and is refused, as before.
- #4 [LOW] ReplicatedStorage.Shared.Config.Balance + ServerScriptService.Services.Analytics — the Balance key went in with the same multi_edit as #1. In Analytics: (b) _calibrationAt, (c) the CalibrationApplied gate in custom() with its comment, (d) clear() forgets the player. Three edits, so one full rewrite in 2 chunks — VERIFIED:
  - 11878 / 23257df7 -> 12588 / 6871d2b5, equal to the local file (chunk byte counts 11986, 12588).
  - Behaviour, tested on a clone wired to a fresh Balance (gap cut to 0.3 s for the test) and a stand-in Players folder:
    - The first CalibrationApplied is logged; two more inside the gap are suppressed; VenueReady is unaffected.
    - It is logged again after the gap, and at once after clear().
    - Once the player has left it is suppressed and no entry is recreated.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Final check at 23:22:48 (PlaceVersion 109): Balance 21890 / 4d64c26a, RateLimiter 1771 / 3b6c04f2, ProgressionService 26912 / 4d645057, RhythmService 36077 / 25430b65, Analytics 12588 / 6871d2b5. Each equals its local file in bytes and FNV-1a, and each starts with "--!strict".
  - Line counts as the mirror counts them: 572, 53, 764, 1067, 401.
  - Tails checked: ProgressionService by script_read 753-764, RhythmService by its last 40 bytes. Hash equality covers every byte of all five.
  - Every execute_luau chunk that wrote started with the GameId/PlaceId assert.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  No remote, handler or caller changed. Gate preview remote-audit: 0 findings (6 handlers, 6 callers).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  script_grep "ProcessReceipt =" finds only MonetizationService:464. MonetizationService is untouched (402cfd3c).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  The check order is unchanged. RateLimiter.allow is still the first call of all six handlers, and its API (allow, clear) and Main's clear on PlayerRemoving are unchanged.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1
  No DataStore call was added. PlayerData (677e66b3) and PlayerSchema (30860893) are untouched, and no profile field was added.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  The new tunables are the two Balance keys. The stamp interval reuses Balance.Data.AutosaveSeconds (60).
- [x] Instances proved with search_game_tree / inspect_instance
  No instance was created. All five scripts were found by full path with the expected class during the hash checks.
- [x] get_console_output clean (or: 1 line, listed under ISSUES)
  One error line came from my own Edit-mode test, not from game code (ISSUES #1). The other lines are earlier play-session and asset-generation notices from other runs.
- [x] Load test: a nil-parented clone of ServerScriptService.Services requires all nine modules without error after the writes.
- [x] Lint and gate preview:
  - StyLua --check and Selene, with the drop's stylua.toml and selene.toml, on the four service files: 0 dirty, 0 errors, 0 warnings.
  - Foreman gate preview: a scratch copy of games/drop/src-mirror (mirrored 02:01Z) with these four files and the patched Balance, each hash-equal to Studio. Results: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (version 1, hash cde498cc7e4916ab), selene 0, stylua 0. MIRROR GATE PASSED, 30 scripts.
  - Nothing was written to games/drop/src-mirror.
  - Five new comment lines (the reviewer's verbatim text: Balance 43, 44, 483; Analytics 131, 283) run 101-103 columns. StyLua does not wrap comments, and no gate flags them.
- [ ] Runtime behaviour in a play session
  Not run, by design: I do not start play sessions. Two checks are for roblox-playtester or computer-player:
  - #2: the review's Store-mode drill. With DevDataMode "Store", play 3 minutes, then call DevHooks PeekStore(userId) without leaving. stats.playSeconds should have grown, and lastSeen should be no older than about 2 x Data.AutosaveSeconds.
  - #1: fire two tap batches in one frame; TapsScored should rise by 2.

ISSUES:
#1 [LOW]: One error line in the Output comes from my own Edit-mode test, not from game code
Location: Studio Output, "RateLimiter:31: attempt to index nil with 'Rhythm_TapBatch'", stack "Script 'RateLimiter', Line 31 - function allow / Script 'AssistantCommand', Line 22"
Expected: no error   Actual: before the place closed, I required a RateLimiter clone from the command bar. The command bar caches require() per ModuleScript for the session, so the clone got the Balance table cached before my edit, which had no RemoteBursts. The same test on a clone wired to a fresh Balance clone passed (FIXES APPLIED #1).
Impact: none for players. A play session and a live server load every module fresh, and Balance's Source holds RemoteBursts (hash verified). An Edit-mode test that requires a Config module after it was edited in the same session can show the same kind of error.
Fix: luau-reviewer and roblox-playtester — no code change: ignore this line (its stack ends in "AssistantCommand"). For Edit-mode tests of edited modules, require clones wired to a fresh Balance clone, or test in a play session. The MCP cannot clear the Output.

WAITING ON AIDEN:
- pricing: already open as gate #5 (do not duplicate); this round does not change it.
- studio_ui: already open as gate #4 (do not duplicate); this round does not change it.
- studio_ui: save a place version that holds this round's five scripts. The edits live in the Team Create session. PlaceVersion 109 already holds Balance and RateLimiter; ProgressionService, RhythmService and Analytics were written after it. Fold this into the Game Master's open save step; do not add a new gate.

TOTAL: 5 scripts, 2857 lines (net +73: Balance +11, RateLimiter +16, ProgressionService +28, RhythmService +3, Analytics +15)
READY FOR REVIEW
