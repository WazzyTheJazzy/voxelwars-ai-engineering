=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build compressed into tonight, core games first (GM decision 81): luau-scripter step 3b-1, Client.Regatta
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/231b-luau-scripter-drop5-client-regatta.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A3, A4, Scripts Detail "Client.Regatta", Data Flow, UI Brief, GM decisions 1-83), with reports/v2/185 (it wins where it differs: the racers are the named growers and people), 231a's SHELL API, 229b as fixed by 229c, and the handoff 228b
Mode: C complex feature (one new client module: the physical layer of client-local boats, the race drawn from the server's attributes, and the wiring into FairPlay's shell and the dock board)
Task: NEW StarterPlayer.StarterPlayerScripts.Client.Regatta, written to step 3a's shell; client-local under Workspace.ClientFx.Games; inert unless ReplicatedStorage FairOpen is true

Outcome: Client.Regatta is in Studio, written in one non-yielding chunk at about 22:10 UTC on 25 Oct, read back and verified.
- Before the write, the staged text passed a sandbox suite: `RESULT staged 77 pass, 0 FAIL`. The install compared the written Source with that text by bytes and djb2, so the tested text is the written text.
- Census: 66 -> 67 scripts, djb2 sum 140,559,717,938. The delta is exactly this module's djb2 (437299428). The other scripter's (3b-2) GuessStand, Ducklings and PropLife were already in, and none of their files changed between my before and after counts.
- Safe to publish now. On a live server FairOpen is never true, so Regatta.onRender returns at its first check. The cloned dock board stays Enabled false, no boat is made, startable() is false (and FairPlay offers nothing while closed), and the module has no remote. In Studio play the fair opens and the regatta is now offered and playable through FairPlay.
- I did not save, publish, start a play session or commit. I touched no other script: no FairPlay, FairCard, server module, Balance, Content, Config.Portraits, PlayerSchema or PlayerData. I also left out gamemaster/, the HOLD FAST place, .secrets and other games.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Client.Regatta (ModuleScript, 1,488 lines; 50,915 B, djb2 437299428; mirror src-mirror/StarterPlayer/StarterPlayerScripts/Client/Regatta.luau) — the Pumpkin Regatta on the client:
  - **FairPlay.register("regatta", { kind = "Round", ... })** at init, with button ButtonRace, words BigReady / RaceGo / BigPaddle, and layout Regatta. The handlers:
    - offerable and canStart: true only while a start would be taken. That is a published race that is Idle, or Gathering before GO with a free lane this player has not joined (rebase 185: no offer that cannot start). Again's tryAgain therefore waits through Racing and Done until the race is Idle.
    - line: "Next race in 0:05" while a race gathers; otherwise nil, so FairPlay's punch or best line shows.
    - begin and finish: the round's state.
    - stroke: the judge's display (below).
    - pose: the rider's pinned CFrame on its boat's Fittings.RiderSeat while its lane is in the race (Gathering, Racing or Done); nil once RaceState leaves Done (it goes Idle and the lanes clear).
    - exit: the lane's Dock.Planks.Lane<k>Exit, facing the land, the same pivot as RegattaService's backup release.
    - camera: the dock's GameCamera, moved along the course by the own boat's progress (eased over Motion.EaseCamSeconds), so the own boat keeps its start framing to the banner.
    - boats: the race's boat count, kept for the round, for "1st of 6".
    - result: row 34's place.
  - **Phases** from the Mill Pond's attributes: Gathering (RaceStartsAt 0); Countdown with goAt = RaceStartsAt; Playing from GO, even while the pond still reads Gathering (229c's GO stroke); Result at the own FinishDs (FairPlay's big button leaves) or once the race is Done (a DNF). After Result (set here, or by FairPlay from row 34) no other phase is set that round.
  - **Panel line** (setLine) on each phase change and once a second: "6 boats ready" (LineBoats) while gathering; then "Finish for a punch" while today's punch is open; else "Pennant: under 44 s" (the next pennant's mark, worded as FairCardService words the signs, (mark + 1) / 10 s); else LinePunched with the best, or LinePunchedPlain.
  - **The boats** (Workspace.ClientFx.Games.Regatta.Boat_Lane<k>): one per filled lane while a race gathers, runs or is done, and while the camera is within Fair.RenderWithinStuds of PondCentre or a round runs. Each is a clone with a Paddle clone at its PaddleGrip, every part anchored and CanCollide, CanQuery and CanTouch false. All parts move in one workspace:BulkMoveTo a frame.
    - Own boat: Assets.Games.PumpkinBoat painted by PumpkinLook.apply from HeaviestCrop and HeaviestMutation (Content.Crops[1] when nothing has been weighed). Its progress is predicted with FairRules.progressAt from the strokes this client sent, each judged by FairRules.strokeQuality on its sent gap. It eases toward the server's 5-Hz Lane<k>Progress: each new sample is compared with the prediction one network round trip earlier (Player:GetNetworkPing), and the drift settles over Regatta.StrokeGlideSeconds.
    - Racers: Assets.Games.RacerBoat_<id>, never repainted, at FairRules.racerProgress(paceSeconds, now - RaceStartsAt).
    - Another player's boat: a PumpkinBoat in their look, under their character while it rides its lane (within half the lanes' spacing). Otherwise it eases toward their Lane<k>Progress over Fair.PublishSeconds.
    - Every boat: draft 0.25 under PondCentre's surface, bob ±0.15 on the server clock (so a rider's own client and every other draw the same bob), never backward within a race, stops with its centre on the course's end (x 162). Racers paddle at pace / (CourseStuds / StrokeStuds), about 47 strokes a course. Riders paddle on RingSeconds while their boat moves.
    - A player's mutated boat carries its look's FX (Mutation.fxKey) on Body through Fx.attach, at most 2 a second.
  - **The judge's display** (FairPlay draws the ring; FairRules.strokeQuality is display only):
    - good: the full paddle sweep (30° forward to 40° back over 0.35 s, then recover over 0.3 s, leaned 25° out); PaddleSplash and WaterSplash 10 at the blade; the surge (the nose up 2° with pop, then settle) and WaterSplash 8 at the Bow.
    - late: the full sweep and 10.
    - rushed: a 60% sweep and 6.
    - splash: a short flick and a soft plop (PaddleSplash at volume 0.5, speed 0.8), no burst.
    - "Steady!" pops after each Regatta.SteadyStrokes good strokes in a row (3, 6, ...) and leaves after 1.5 s or at the next stroke that is not good.
    - GO rings WeighOffBell at the StartPromptAnchor (Sfx.BellRollOffMaxStuds), once a race, heard near the pond, never late.
    - The own finish plays Claps (Sfx.ClapsMinGapSeconds) and Confetti 40 at the banner over the lane, before the result lock, because row 34 may arrive first.
  - **The panel** (GameGui.Panel.Regatta):
    - TimeLabel: "0:08" (the gathering), "3"/"2"/"1", the race clock "0:31", the finish "37.1 s" (FairRules.markText).
    - PlaceLabel: "" until GO, then the own place from the lanes (finished lanes first, then progress) until row 34's place stands. It bumps on a change.
    - Standings.Lane1..6: visible per filled lane; X = progress / CourseStuds; the racer's FairFolk shirtHex (rebase 185 A4) or the player's pumpkin body colour; the own dot at 1.55 with ZIndex 7 and You on, the others at 1.15 with ZIndex 5. After the race the strip keeps its last standings.
    - Steady (Label set to RaceSteady at init).
  - **The dock board**: Assets.Ui.DockBoard cloned onto Dock.Planks.DockBoardAnchor, Enabled while FairOpen and the race is published. It reads "Next race in 0:05" / "6 boats ready" while gathering, "Race on!" / "6 boats ready" while racing or done, and "Race any time" with the count hidden at Idle. It is written when RaceState changes and once a second.
  - **Hook**: Workspace.ClientFx.Games attribute Boats (the boats drawn, written on change).
  - **Robustness**: the Mill Pond's marks are resolved lazily (once a second while missing) and the templates on first need; a missing piece warns once and is left undrawn. init throws only if FairPlay.register asserts.

SCRIPTS MODIFIED:
- None

REMOTES:
- None added, and Regatta has no FireServer site.
  - A start, each stroke and a leave go through FairPlay's three literal sites (Client.FairPlay:379, 387, 395) to FairRoundService, then RegattaService.
  - Fair_Cheer (S4) is cut this release.
  - Studio's Remotes hold Fair_Start, Fair_Input, Fair_Leave and Fair_Guess as RemoteEvents (verify chunk).

INTERFACE CONTRACT:
- Attributes read. All are server-owned and absent while the fair is closed; absent reads as no race.
  - Workspace.Map.GlasshouseGarden.MillPond (RegattaService): RaceState, RaceId, GatherEndsAt, RaceStartsAt, Lane<k>UserId, Lane<k>Racer, Lane<k>Progress, Lane<k>FinishDs.
  - Each lane player's HeaviestCrop and HeaviestMutation.
  - Through ClientState: fairOpen, card().punched, pennant("regatta") and best("regatta").
- Attributes written: only the client-local test hook Boats on Workspace.ClientFx.Games.
- Config keys read (all exist; no new key):
  - Balance.Regatta: Lanes 6, CourseStuds 60, StrokeStuds 1.28, StrokeGlideSeconds 0.6, RaceMaxSeconds 150, SteadyStrokes 3, RingSeconds 0.8 (FairRules reads the judge's).
  - Balance.Fair: RenderWithinStuds 250, PublishSeconds 0.2, GoWordsSeconds 1.
  - Balance.Motion: PopSeconds, SettleSeconds, LeaveSeconds, FloatSeconds, EaseCamSeconds.
  - Balance.Sfx: BellRollOffMaxStuds 250, ClapsMinGapSeconds 4.
  - Balance.Audio: PaddleSplash, WeighOffBell, Claps.
  - Content: Attributes, FairRacers, FairFolkById (shirtHex), CropById, Crops[1], MutationById (fxKey), the regatta's FairGames marks {499, 439, 399}, and Text.MarkSeconds.
  - Copy: ButtonRace, BigReady, RaceGo, BigPaddle, LineNextRace, LineBoats, RaceGoalPunch, RaceGoalPennant, LinePunched, LinePunchedPlain, RaceSteady, Place1-6, DockIdle, DockRacing. The sandbox's "every copy key filled" check passes on the current Content.
- Named visual constants (handoff 228b sections 6 and 2.2, each commented in the module): draft 0.25; bob 0.15; lean 25°; sweep 30°/-40° over 0.35 s plus a 0.3-s recovery; swing shares 1/1/0.6/0.2; bursts 10/10/6 at the blade and 8 at the bow; Confetti 40; plop 0.5/0.8; look FX 2/s; Steady 1.5 s; dots 1.55/1.15 at ZIndex 7/5; and BACK_OVERSHOOT 1.70158 (the Back easing constant).
- Authority: the server owns the race, the lanes, every stroke's judge, progress, finish, mark, place, pennant and punch. The client sends nothing of its own here; the prediction, the place before row 34 and the judge's colours are display only.
- Require graph, with no cycle: Regatta requires Balance, Content, FairRules, PumpkinLook, ClientState, FairPlay, Fx and Sfx. Nothing requires Regatta except FairClient's optionalModule("Regatta") (FairClient:184), which starts it after FairPlay.

INSTANCES CREATED:
- In the DataModel: only the ModuleScript above.
- At runtime, on each client only:
  - Workspace.ClientFx.Games.Regatta (Folder) — the boats' holder.
  - Boat_Lane<k> (Model, 4 parts with the Paddle) — per filled lane while drawn; destroyed when the lane empties, the camera leaves 250 studs, or the fair closes.
  - DockBoard (BillboardGui) under MillPond.Dock.Planks.DockBoardAnchor — the dock board.
  - PlayerGui.GameGui.Panel.Regatta.PlaceLabel.PopScale (UIScale) — made only if the label has none, so the place can bump.
  - The look's FX Attachment (Fx.attach) on a mutated player boat's Body.

ASSETS USED:
- None. The templates are the experience-designer's (Assets.Games, Assets.Ui.DockBoard, Assets.Fx WaterSplash, Confetti and the look FX). The sounds are existing Balance.Audio rows. The code holds no rbxassetid.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (relative to T-Interactive/games/giant-pumpkin/; unchanged, SCHEMA_VERSION 4; this module saves nothing)

FIXES APPLIED:
- N/A (a build step)

HOW THE WRITE WAS MADE:
- Local build in scratch s231b/: StyLua 2.5.2 `--check` clean with the game's stylua.toml; Selene 0.29.0 with the game's selene.toml gave 0 errors, 0 warnings and 0 parse errors.
- Staging: three chunks put the text into _G.__d5s3b1 (Edit VM only). Each part was checked by bytes and djb2, and the whole was checked and compiled ("STAGED part 3; whole 50915 B djb2 437299428, 1488 lines, compiles").
- The sandbox (`RESULT staged 77 pass, 0 FAIL`):
  - How it ran: the text was loaded with loadstring and setfenv, beside stubs of ClientState, FairPlay, Fx and Sfx and a fresh clone of ReplicatedStorage.Shared (231a #6). It used fake Players (two riders with R15 hips) and a fake workspace (camera, BulkMoveTo). The world was an unparented clone of the real MillPond and the panel an unparented clone of StarterGui.GameGui; the real templates were cloned only. Nothing was parented into the DataModel.
  - Cases:
    - register, words and every handler;
    - closed and unpublished: no offer, no boat, no pin, board off;
    - Idle: offer, board "Race any time";
    - gathering: phase, lines, board, 6 boats, the look, RacerBoats, draft, the quiet parts, the blade in the water, the pin on RiderSeat (x 101.5, z 97, hips at seat height), exit, camera, the dots and their colours;
    - countdown with GO;
    - Playing at GO and the bell;
    - strokes: the good stroke's FX, Steady after 3, the prediction within 0.06 of FairRules.progressAt with the emulated server, place, clock, the plop, never backward under a correction;
    - Mabel and Bert by pace;
    - the finish: Result, Claps, Confetti 40, x 162, "37.1 s", "1st";
    - boats() 6;
    - the pin held through Done and released at Idle;
    - exit kept, boats gone, the start offered again;
    - a watched race: their boat under their rider at 12.5, their look and its FX, easing to their Progress off the water;
    - the 250-stud gate both ways;
    - closing;
    - every copy key, and no warnings.
- The install was one chunk. It asserted the place, IsEdit, the staged bytes and djb2, the header, the compile, Client.Regatta absent, and Client.FairPlay at 3a's bytes (59,091 B djb2 1004079571). Then, with no yield: Instance.new, Name, Source, Parent, and a read-back of bytes, djb2, parent and lines. Any failure would have destroyed the new module. It returned `INSTALL d5s3b1: PASS, one chunk, no yield. Client.Regatta 50915 B djb2 437299428, 1488 lines. Census 66 -> 67 scripts, djb2 sum 140122418510 -> 140559717938 (delta 437299428)`.
- I did not re-run the suite on the written Source (usage). The install proved that Source equal to the tested text.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - script_read 1-3 starts `--!strict`.
  - script_read 1468-1488 ends with the register table's last handlers, then `bindPanel()`, `resolvePond()`, `_initialized = true`, the FairShared handler, `setOpen(ClientState.fairOpen())`, `end`, `return Regatta`.
  - Verify chunk: ModuleScript, 50,915 B, djb2 437299428, 1,488 lines, CR false, ends with a newline, "as built true".
- [x] Remote cross-reference (R1): no remote added and no handler added; the regatta's three remotes stay FairPlay's literal sites.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1. script_grep `ProcessReceipt%s*=[^=]` finds only ServerScriptService.Services.MonetizationService:385, untouched. Regatta prompts nothing.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): N/A, no server handler. Regatta sends nothing.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4. There is no DataStore call.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Every tunable read is a Balance key. The module's literals are the named, commented handoff visuals listed above. script_grep `loadstring` finds nothing.
- [x] Instances proved with search_game_tree / inspect_instance (through the verify chunk, read-only):
  - census 67 scripts, sum 140,559,717,938, IsEdit true;
  - the clone require beside stub siblings and a fresh Shared loads (table) with init, onRender and onSecond;
  - the four Fair_* RemoteEvents are present;
  - no attribute on ReplicatedStorage, ServerStorage or Workspace; MillPond carries only D5;
  - DockBoardAnchor has 0 children in Edit, because the board is a runtime clone;
  - the StarterGui PlaceLabel is unchanged (1 child);
  - no AgentHelpers; StreamingEnabled false;
  - _G.__d5s3b1 cleared.
- [x] get_console_output clean: nothing from my chunks (no Regatta or Verify231b line). Present, and not mine: the D17 PlayerData lines, other agents' AssistantCommand errors, 3a's Verify231a lines and UIBlox warnings.
- [x] script_grep `[^%.%w_:]wait%(`, `[^%.%w_]spawn%(`, `loadstring` and `TODO`: no match in any script.
- [ ] The type check (Studio's Script Analysis)
  Not checked: the MCP cannot read Script Analysis (ISSUES #6).
- [ ] Runtime behaviour in a play session
  Not run: the task is Edit only, and the Game Master runs the play checks next (ISSUES #7).

ROLLBACK:
- One chunk: s231b/out/restore.luau with line 1 set to `local DRY_RUN = false`.
  - It removes Client.Regatta only while its Source is exactly this build (50,915 B, djb2 437299428), and refuses otherwise.
  - Without the module, FairClient's optionalModule finds nothing and leaves the regatta off. FairPlay then offers no round game (its offers need a registered game), and no other script requires Regatta.
- The other way back is deleting the ModuleScript by hand.
- Scratch files, in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\s231b\:

  | File | Bytes | djb2 |
  |---|---|---|
  | src\StarterPlayer\StarterPlayerScripts\Client\Regatta.luau | 50,915 | 437299428 |
  | out\stage-1.luau / stage-2.luau / stage-3.luau | 21,139 / 16,883 / 15,503 | 3988584647 / 2234264076 / 276121095 |
  | out\test-staged.luau / test-written.luau | 20,855 / 20,856 | 2040218474 / 1183688223 |
  | out\install.luau | 2,328 | 1520658901 |
  | out\verify.luau | 4,075 | 453486222 |
  | out\restore.luau | 872 | 2978206310 |
  | out\clear.luau | 120 | 2924482076 |
  | tools\gen.mjs (writes out\ from src\ and tools\test-body.luau) | 10,328 | 312466451 |

STATE LEFT:
- Studio:
  - Edit only; 67 scripts, djb2 sum 140,559,717,938.
  - No _G staging, no Dev*/Fair* attribute, no test instance.
  - I did not save or publish, and the MCP cannot. The place is safe to publish (Outcome). Alt+P stays Aiden's.
- Repo: only this report. The next mirror adds one file, Client/Regatta.luau, at the bytes and djb2 above.

ISSUES:
#1 [MEDIUM]: Again from lanes 4-6 is still refused for reach (231a #2, unchanged)
Location: Content.FairGames regatta reachStuds 30 against Dock.Planks.StartPromptAnchor (93, 2.5, 72); the release onto Lane4Exit..Lane6Exit (35, 45 and 55 studs away)
Expected: Again works from every lane.   Actual: Regatta releases a rider on its own lane's exit (as RegattaService's backup does). From lanes 4-6, FairRoundService refuses Again's Fair_Start, and FairPlay ends the mode 2 s later. A lone player (lane 3, 25 studs) is fine.
Impact: in a race of four or more players, those in lanes 4-6 see Again end the mode and must walk back to the dock's start.
Fix: Game Master or 3b-2 (who owns Content tonight) — Content's regatta reachStuds to 60. This is the smallest fix, and I did not touch Content.

#2 [LOW]: the rider's seat height is measured, not yet seen (handoff 228b question 2)
Location: Client.Regatta rootAboveHips and pose
Expected: the hips on the plank, the head under the banner.   Actual: pose = the boat's RiderSeat raised by the rider's own root-to-hip depth (R15 LowerTorso.LeftHipRigAttachment; for R6, half the root's height), so any avatar size sits with its hips on the seat. The sandbox proves the arithmetic; no eye has seen it.
Impact: if the sit animation moves the hips, the rider may sit a little high or low.
Fix: Game Master — look at the first play capture. If the rider is off, luau-scripter changes one line (a constant offset).

#3 [LOW]: the race camera follows the own boat down the course
Location: Client.Regatta cameraNow
Expected: handoff 8 says "the camera eases to the GameCamera".   Actual: it eases there, then the GameCamera's CFrame moves along the course by the own boat's eased progress (x 80 at the start, x 140 at the finish). The finish is 82 studs from the fixed mark, and the boat would be small there in the signature moment.
Impact: a choice of shot. Nothing breaks.
Fix: experience-designer or Game Master — if the fixed view is wanted, cameraNow returns nil (one line) and FairPlay uses the mark's GameCamera.

#4 [LOW]: the bubble's gathering line is "Next race in 0:05" alone
Location: Client.Regatta offerLine
Expected: handoff 1, "Next race in 0:05 · 3 boats ready".   Actual: Content has no row that joins the two; a hard-coded separator would be copy in code; Content is 3b-2's tonight.
Impact: the bubble omits the boat count. The panel's Line and the dock board show it.
Fix: optional row (ROWS NEEDED), then luau-scripter makes one hunk.

#5 [LOW]: "{n} boats ready" counts the racers too
Location: Client.Regatta goalLine and writeBoard (LineBoats)
Expected: the handoff's sample says "3 boats ready".   Actual: n is every filled lane. The server seats racers in every lane no player takes, so a race reads "6 boats ready". Counting only players would print "1 boats ready" with no singular row.
Impact: none on play. The number is always 6 with five racers.
Fix: experience-designer — keep it, or ask for players only plus a singular Copy row.

#6 [LOW]: the strict type check was not run
Location: Client.Regatta (--!strict)
Expected: Script Analysis clean.   Actual: not readable through the MCP. Selene and StyLua are clean, the text compiles, and the annotations follow FairPlay's style (typed FairPlay.Round, Content.Crop, Content.Mutation, Content.FairRacer, Sfx.PlayOptions).
Impact: at most an analysis warning.
Fix: Game Master or roblox-playtester — a glance at Script Analysis when a human is at the machine.

#7 [LOW]: runtime not play-tested here
Location: the whole module
Expected: D19 and the walkthrough's steps 4-6 in play.   Actual: Edit only, by the task. The sandbox exercised every path with the real templates, world marks and GUI.
Impact: an untested interaction with the live FairPlay or the physics of the pin.
Fix: Game Master — the play checks next. Transport: Workspace.ClientFx.Games.FairTest:Fire("start") then Fire("tap") every 0.8 s. Watch the Boats hook (6), MillPond Lane3FinishDs, PlayerGui.GameGui.Panel.Regatta and the rider on the seat.

#8 [LOW]: optional polish left out
Location: Client.Regatta
Expected: handoff extras.   Actual:
  - the racers paddle but make no splash or sound (only the own strokes splash);
  - no Hud yield source for the dock board (rebase 185 A4: only if Test 5 shows it under the HUD row; the anchor is at (93, 5, 79));
  - no cheer (S4 is cut).
Impact: none on play.
Fix: experience-designer decides after the first look. Each is a small luau-scripter follow-up.

ROWS NEEDED:
- None required.
- Optional, for ISSUES #4: Content.Copy LineNextRaceBoats = "Next race in {time} · {n} boats ready" (34 characters with n 6, under the 2-line status label's room).

WAITING ON AIDEN:
- None. No product, price, paid random item or trade, and nothing goes live. Fair.LiveEnabled stays false.

TOTAL: 1 script, 1,488 lines (50,915 B)
READY FOR REVIEW
