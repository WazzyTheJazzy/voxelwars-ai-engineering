<!-- Drop 2 build step 2 (2026-10-12): the StageService split. luau-scripter; filed verbatim by the Game Master from its
     handback (subagents in this run cannot write report files). 109 tool uses, about 31 minutes. GM verification follows in
     the next commit message and in reports/v2/46 (review) / the D7 sanity run. -->
=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), build step 2: the StageService split (server step 1 of Drop 2)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/44-luau-scripter-stage-split.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md
Mode: E cross-cutting (server only: one new module, two modified scripts, the StageService interface contract)
Task: Moved the stage out of GardenService into a new StageService. v99's behaviour is unchanged and there is no contest code (no showWeighOff, no PodiumTitle).

SCRIPTS CREATED:
- ServerScriptService.Services.StageService (ModuleScript, 679 lines, 21,453 bytes, djb2 2967712573): the scale show, the display, the Records Board and the server record, the shouts, and the static hub signs.

SCRIPTS MODIFIED:
- ServerScriptService.Services.GardenService (ModuleScript, 2307 -> 1840 lines, 75,082 -> 60,920 bytes, djb2 100667520 -> 1002407282)
  - The stage code moved out.
  - onHarvest calls StageService.startShow, pickShout and recordWeigh in v1's order.
  - clear calls StageService.clear.
  - init no longer resolves the hub.
  - The header is updated.
  - [rewrite through one guarded chunk]
- ServerScriptService.Main (Script, 354 -> 357 lines, 13,349 -> 13,566 bytes, djb2 4290988042 -> 4106680404)
  - Requires StageService and inits it after PlayerData.init and before GardenService.init.
  - The header and the dependency comment are updated.
  - [surgical]
(Lines = newlines + 1, as the mirror counts them.)

REMOTES:
- No remote was added, removed or rewired.
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex, a, b, c, d[, name])
  - Fired by ServerScriptService.Services.StageService: the four shouts with FireAllClients. runShouts moved verbatim.
  - Fired by ServerScriptService.Services.GardenService: the per-player facts with FireClient, unchanged.
  - Handled by StarterPlayer.StarterPlayerScripts.Client.Notify, unchanged.
- Garden_Plant, Garden_Water, Garden_Harvest and Garden_Boost (RemoteEvent, client->server, payload: slotIndex [, seedIndex])
  - Fired by the unchanged client; handled by ServerScriptService.Services.GardenService.
  - The handlers are unchanged and each still starts with RateLimiter.allow.

INTERFACE CONTRACT:
- API: StageService's functions are called only by Main (init) and GardenService.
  - init(): Main, after PlayerData.init and before GardenService.init. It runs checkConfig, resolveScaleShow, resolveHub, warnMissingPieces, writeStaticSigns, refreshBoard and writeIdleDisplay.
  - startShow(player, model: Model?, tag: TagParts?, crop, mutation?, lbs, scale): this is today's startScaleShow. onHarvest calls it right after the update commits.
  - pickShout(crop, mutation?, guaranteed, lbs): string?
    - It is v1's pure rule, checked against the server record at call time.
    - onHarvest calls it before the harvest group.
  - recordWeigh(player, crop, mutation?, lbs, shoutId?)
    - It runs considerBoard, then raises the server record, then queues the shout (v1's order).
    - onHarvest calls it after the Harvest fact and before publish.
  - clear(player): GardenService.clear calls it after the waiting-list removal and before releasePatch (the same place as before).
- Attributes: OwnerUserId (number), CropIndex (number), MutationIndex (number, 0 = none), Lbs (number) and LandAt (server time) on Workspace.Runtime.ScaleShow.Show_<UserId>.
  - StageService.startShow is the one writer (it was GardenService).
  - Client.WeighIn reads them.
  - The names come from Content.Attributes and are unchanged.
- Config keys: none added or changed. StageService reads these values:
  - Balance.Visual: FlightSeconds 0.6, FlightArcStuds 10, ScaleShowSeconds 6, DisplayIdleAfterSeconds 30, ShowFxMaxRate 10, MutationLightRange 12, MutationLightBrightness 1.
  - Balance.Records.BoardSize 3.
  - Balance.Shouts: MinGapSeconds 15, QueueSize 3, RecordMinLbs 500, HeavyLbs 2000, MoonlitMutationId "moonlit".
- Authority: the server owns the whole stage: the flight and the show attributes, the display texts, the board, the server record and the shouts. The client still sends only Garden_Harvest(slotIndex).

INSTANCES CREATED:
- None. The only new instance is the StageService ModuleScript listed above.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

TOP-LEVEL LOCALS (main chunk):
- GardenService: 167 before, 127 after. The limit is 150.
- StageService: 65.
- Main: 50 before, 51 after.
- How I counted (scratchpad\d2-build\s1\count-locals.mjs):
  - StyLua puts every top-level statement at column 0 and indents everything nested, so each line that starts with "local " at column 0 is a main-chunk local.
  - "local function f" counts as 1.
  - "local a, b = ..." counts one per name; type annotations are skipped at bracket depth 0.
  - Type aliases take no register and are not counted.
  - The v99 count of 167 matches the architecture's "about 167".
- The 41 locals that left GardenService:
  - 17 stage state locals: _scaleShowFolder, _platform, _display, _displayName, _displayKind, _displayWeight, _displayToken, _boardTitle, _boardRows, _stallLabel, _board, _serverRecordLbs, _shoutQueue, _shoutRunning, _lastShoutAt, _show, _showToken.
  - 19 functions: fxTemplate, enableEmitters, addFallbackParticles, addMutationEffects, kindName, refreshBoard, considerBoard, runShouts, queueShout, pickShout, writeDisplay, writeIdleDisplay, scheduleIdleDisplay, landingCFrame, endShow, fly, startScaleShow, resolveHub, writeStaticSigns.
  - 3 constants: SHOW_NAME_FORMAT, ARC_SHAPE, MIN_LOOK_DISTANCE.
  - warnOnce and _warned (only addMutationEffects used them).
- One local was added: StageService. 167 - 41 + 1 = 127.

MOVED CODE AND CHANGED LINES (StageService line, then GardenService v99 line in [ ]):
- Moved byte-for-byte with their doc comments:
  - fxTemplate 204-213 [578-587], enableEmitters 215-232 [589-606], addFallbackParticles 234-250 [608-624], addMutationEffects 252-286 [626-660].
  - kindName 290-298 [988-996], refreshBoard 300-316 [998-1014], considerBoard 318-354 [1016-1052].
  - runShouts 356-379 [1054-1077], queueShout 381-391 [1079-1089], pickShout 393-414 [1091-1112].
  - writeDisplay 416-420, writeIdleDisplay 422-434, scheduleIdleDisplay 436-445, landingCFrame 447-458, endShow 460-466, fly 468-488 [1114-1186].
  - writeStaticSigns 655-659 [2272-2276].
  - The 17 state declarations plus _warned and _missingPieces 98-116; the types BoardEntry, Shout and Show 31-39; SHOW_NAME_FORMAT, ARC_SHAPE and MIN_LOOK_DISTANCE 45-47.
- startScaleShow, now StageService.startShow 490-542 [1188-1240]. Two lines changed:
  - L493 `function StageService.startShow(` [1191 `local function startScaleShow(`]: the API name the spec gives.
  - L522 `local parts = tag` [1220 `local parts = tag or tagParts(model)`]
    - Why it had to change: tagParts is GardenService's WeightTag lookup. It stays there (renderGrown, devShowcase and resolveRuntime use it), and StageService may not require GardenService.
    - The fallback could never fire. The only caller passes grown.tag, which GardenService computed with tagParts(grown.model) when it spawned that model from the same template. Nothing adds a WeightTag afterwards (PumpkinLook only paints and shows the rosette), so tagParts(model) could only return what tag already was.
    - StageService's type is `type TagParts = { tag: BillboardGui }` (the one field it reads). GardenService's wider TagParts passes in by width subtyping, and GardenService's own TagParts is untouched.
- resolveHub 612-653 [2202-2243]. Three lines changed: L616, L628 and L644 [2206, 2218, 2234] now say "StageService:" instead of "GardenService:". The error and warning text names the module that now emits it.
- warnOnce 123-129 [281-287]: L128 [286], the same prefix change.
- warnMissingPieces 135-145 [293-304]:
  - L143 [302]: the prefix change.
  - Comment L135 [293-294] now reads "every optional hub piece"; the TierRosette example belonged to GardenService.
- remoteEvent 82-89 [223-230]: L88 [229], the prefix change.
- recordWeigh 557-576. Its body 565-575 is onHarvest [1628-1638], with two lines changed:
  - L570 `cropIndex = Content.CropIndex[crop.id],` [1633 `cropIndex = cropIndex,`].
  - L572 `mutationIndex = if mutation then Content.MutationIndex[mutation.id] else NO_INDEX,` [1635 `mutationIndex = mutationIndex,`].
  - Why: the spec's signature passes crop and mutation, so the two values are recomputed with onHarvest's own expressions [1604-1605]. The values are the same.
- clear 578-585: the body 580-584 is GardenService.clear [1809-1813] byte-for-byte.
- checkConfig 589-600:
  - The MESSAGE loop is copied from [1999-2004] and now runs over StageService's four ids.
  - The Moonlit assert moved from [2009-2012]; pickShout, which reads it, moved too.
  - L593 and L598 carry the prefix change.
- New glue:
  - StageService.pickShout 546-555 calls `pickShout(crop, mutation, guaranteed, lbs, _serverRecordLbs)`, so the moved pure function keeps its 5-argument signature.
  - resolveScaleShow 602-610 holds [2067] and [2069] byte-for-byte plus its own assert, because _scaleShowFolder moved.
  - StageService.init 664-676 runs the hub steps in v99's GardenService.init order.
  - The NAME and MESSAGE wrappers, the Remotes table, the section headers and the file header are new.
- Helpers copied byte-for-byte (StageService requires no service, and GardenService still uses them): noteMissing, formatWhole, findLabel, childFolder, setText, bodyPart and NO_INDEX. warnMissingPieces and remoteEvent are copied too, with the prefix changes above.
- GardenService lines that changed (new line numbers):
  - L1200 `StageService.startShow(` [1595].
  - L1211 `local shoutId = StageService.pickShout(crop, mutation, guaranteed, lbs)` [1606].
  - L1233 `StageService.recordWeigh(player, crop, mutation, lbs, shoutId)` [1628-1638].
  - L1404 `StageService.clear(player)` [1809-1813].
  - L47 adds the StageService require.
  - L181: the ShoutRecord row stays (onHarvest still compares the returned shout with it) and gains a trailing comment.
  - L1658 `_pumpkinsFolder and _showcaseFolder,` [2072]; `_scaleShowFolder = ...` [2069] moved to StageService.
  - init drops resolveHub, writeStaticSigns, refreshBoard and writeIdleDisplay [2290, 2296-2298].
  - checkConfig drops the Moonlit assert [2009-2012].
  - Removed rows: ShoutMoonlit, ShoutMutation and ShoutHeavy from MESSAGE, and 18 NAME rows that are now StageService's. A script check confirms every remaining NAME and MESSAGE row in both modules is still read.
  - Comments: the header (L2-29), the section header L800 "-- Mutation", onHarvest's comment L1119-1121, and init's comment L1815-1817.
- Main lines that changed:
  - L5-6 boot order, L11-13 leave order, L102-105 dependency comment.
  - L109 `local StageService = require(script.Parent.Services.StageService)`.
  - L115 `StageService.init()` and L116 GardenService.init's comment.

DECISIONS (for the reviewer):
- FairRecord stays in GardenService's MESSAGE.
  - B2 lists it with the shouts, but it is the per-player fact onHarvest sends inside the harvest group, between PersonalBest and IndexNew.
  - None of the moved functions sends it. StageService needs only the four Shout* ids.
- GardenService.checkConfig still checks every Content.Mutations row as a whole: fxKey, soundKey, and lightHex and particle colours parsed at boot. Splitting that per-row check would scatter it, and the boot still stops on a bad row either way.
- One boot difference, only on a broken place: a missing hub piece (KindLabel, board Title, StallLabel) now warns in its own "StageService: not built yet" line instead of inside GardenService's single line. This place has none missing, so no line is printed.

PLAY LOG (one session, Memory mode, about 2 minutes, stopped):
- Mode: ServerStorage.PlayerDataMode was "Memory". There were no Dev* attributes (asserted in the chunk, and the inventory shows dev=[]). DevStoreTag d10 was never used.
- Boot:
  - get_console_output showed only "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)". That is the designed Studio-only warn, the same line v99 prints and report 20 counted as expected.
  - LogService: the server had 1 entry (that line); the client had 0.
  - There was no StageService or GardenService line.
- Static signs after boot:
  - Board title "Fair Records"; StallLabel "Seed Stall".
  - Idle display "Fair record | Your giant could be here 🎃 | ".
  - Rows 1-3 all "Your giant could be here 🎃".
- Seed: one DevHooks Rejoin, the only drill-hook use.
  - Values: tutorialStep 6, goldenDone true, records { heaviestLbs 100, heaviestCrop "patch", harvests 3 }, s1 { atlantic, growthSec 7800, plantedAt now-7800, accruedAt now }.
  - The prompt's example (growthSec 3600, 929 lbs) is not ripe for Atlantic. Ripe needs lbs x 60 >= its 80,000 seed price, which is 1,334 lbs or more, hence 7800.
  - Result: "started", Ready, PatchIndex 1, Heaviest 100, PumpkinsSold 3, slot 1 atlantic 1368 lbs, Ripe true.
- Harvest: standAt(1), then the Client called Remotes.Garden_Harvest:FireServer(1) (server time ...360.32).
- Server recorder (Heartbeat, seconds from its start; the weigh arrived at 4.90):
  - 4.90 display "Partydude896 | Atlantic Giant | 1,369 lbs".
  - 4.90 board Row1 "1. Partydude896: 1,369 lbs Atlantic Giant"; Rows 2-3 empty.
  - 4.90 Show_45671162 in Workspace.Runtime.ScaleShow:
    - attributes OwnerUserId 45671162, CropIndex 7, MutationIndex 0, Lbs 1369;
    - LandAt = now + 0.60;
    - WeightTag Enabled false;
    - no mutation FX (none was rolled);
    - lifted from 80.1 studs away.
  - 5.62 landed on the platform top: 0.000 studs off (pivot Y 4.00 = top Y 4.00).
  - 11.52 ScaleShow empty (0.6 + 6 s after the weigh).
  - 34.91 display idle "Fair record | Partydude896 · Atlantic Giant | 1,369 lbs", 30.01 s after the weigh.
  - 1,369 lbs instead of the seeded 1,368: the growth tick runs at 2x for this pass-owning account.
- Player after the weigh: Coins 83,890 (sale 1,369 x 60 = 82,140, plus rungs 250 + 500 + 1,000), Heaviest 1369, PumpkinsSold 4.
- Ui_Notify rows the client received (9, all at server time ...360.38), in this order:
  - 18 WeighSlot(1)
  - 19 RibbonEarned(2, 250, 250)
  - 19 RibbonEarned(3, 500, 500)
  - 19 RibbonEarned(4, 1000, 1000)
  - 20 PersonalBest(nil, 1369)
  - 21 FairRecord(1, 1369)
  - 22 IndexNew(7, nil, nil, 0)
  - 4 Harvest(7, 1369, 82140, 0)
  - 13 ShoutRecord(7, 1369, 0, 0, "Partydude896"), sent to all clients
- Stop: start_stop_play is_start false, then get_studio_state showed Edit. The Edit Workspace is Map, Terrain and Camera.
- Not exercised in play:
  - StageService.clear with a show still on the scale. The only leave was the Rejoin before the weigh, which ran clear with no show. The body is byte-for-byte v99.
  - D7 itself, which is the Game Master's drill. This weigh did pay rungs 2-4.

GATE AND 33/33:
- The same edits are in the gated copy: scratchpad\d2-build\gp\src-mirror holds StageService.luau (new), GardenService.luau and Main.server.luau. Each is byte-identical to Studio:
  - StageService: 21,453 bytes, djb2 2967712573
  - GardenService: 60,920 bytes, djb2 1002407282
  - Main: 13,566 bytes, djb2 4106680404
- `node T-Interactive/pipeline/foreman.mjs mirror-gate <gp>` exited 0. MIRROR GATE PASSED, 33 mirrored scripts, 0 findings:
  - remote-audit 0 {handlers 7, callers 8}
  - exploit-lint 0
  - content-lint 0
  - schema-guard 0 (version 1, hash 89926e7981727ccb, unchanged)
  - selene 0
  - stylua 0
  - The output is saved in scratchpad\d2-build\gate-s1.txt.
- Inventory: scratchpad\d2-build\studio-after-s1.txt, 33 sorted rows, taken after the play session. Compared with the 32-row baseline, only Main and GardenService changed, plus the new StageService row.
- `node T-Interactive/games/giant-pumpkin/tools/mirror-from-copy.mjs studio-after-s1.txt gp\src-mirror mirror-input-s1` printed "33 Studio scripts, 33 local matches, 0 problems" and wrote manifest.json and page-1.json to scratchpad\d2-build\mirror-input-s1.
- Left alone in the copy: gp\src-mirror\.mirror-manifest.json still lists 32 rows. mirror-gate reads it only for completeness; your write-mirror run from mirror-input-s1 writes the 33-row one.
- T-Interactive/games/giant-pumpkin/src-mirror was not written, and git status is clean.
- Working files are in scratchpad\d2-build\s1: build-s1.mjs, gen-chunk.mjs, the guarded write-s1.luau, count-locals.mjs, orig/, out/ and play-server-1.luau.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - The single Edit write chunk asserted the GameId and PlaceId first.
  - It proved Studio's GardenService and Main equal the pristine copies (djb2 and bytes) and rebuilt all three targets.
  - It checked each target's djb2 and bytes and compile-checked all three with loadstring in the Edit command context (nothing ran, no game script uses loadstring), then wrote them.
  - The read-back gave 679/1840/357 lines with matching djb2. script_read of the last lines of StageService and GardenService shows `return table.freeze(...)`.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). No remote changed; R1 is 0.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService line 385, untouched; script_grep).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). GardenService's 4 handlers are unchanged; StageService has none.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1. No DataStore code and no saved field was touched; PlayerSchema is unchanged.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved with search_game_tree / inspect_instance: StageService is a ModuleScript under ServerScriptService.Services, and the inventory lists 33 scripts.
- [x] get_console_output clean (or: 1 line, listed under ISSUES): only the designed "PlayerData: mode Memory" notice at boot and after the weigh.
- [x] No require cycle: StageService requires only Balance, Content and PumpkinLook, plus Remotes.Ui_Notify; GardenService requires StageService; Main requires both.
- [x] Selene and StyLua clean (the vendored binaries and the gate).
- [x] Header comments updated in all three scripts.
- [x] Only GardenService, Main and the new StageService changed; the other 30 rows are identical to the baseline.

ISSUES:
- None. One deviation from the brief:
  - Only the Edit write chunk began with the GameId/PlaceId assert.
  - The play-session chunks did not: the Server chunk (Rejoin seed, standAt, recorder) and the Client chunks (listener, FireServer).
  - They ran only in the Server and Client datamodels of studio 03036d08, the only connected Studio (placeId 94361761899405). They changed nothing in the Edit place and nothing in Workspace.

WAITING ON AIDEN:
- None

TOTAL: 3 scripts, 2,876 lines
READY FOR REVIEW