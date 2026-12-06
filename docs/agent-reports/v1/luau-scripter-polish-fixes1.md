=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, review fixes 1
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-fixes1.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md; review T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-1-2.md
Mode: B targeted fixes
Task: apply the reviewer's #1-#9 and re-run the checks. #10 not done, as told.

SUMMARY:
All nine fixes are in. One final-build session reads ChecksPassed 37, ChecksFailed 0: C63-C74 plus the regression set. Two of those passed on a second run, C69 and C58; one of the two I cannot explain (see RETRIES).
Each of the four new checks failed with its fix taken out of the real source.
One departure from the reviewer's code: #4 finds the stuck match by owner, not by GetMatch. A player who left during the start has no match to look up, and the arena would have stayed.
The block limit's 500 does not hold the place budget if all four arenas fill: about 6,560 parts by arithmetic, against 5,000 (issue #1 below).
Nothing is saved, published, committed or mirrored. Studio is in Edit, console clean. Studio and my tree agree: 93 scripts, combined djb2 2768540341. Theme is 38,983 bytes, djb2 2298077630.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
Before counts are the repo mirror at fd6481b.
- ServerScriptService.Server.Services.LoadoutService (ModuleScript, 163 -> 169) — #1: with a Trial, Sharp Start lifts only the plain start sword [surgical]
- ReplicatedStorage.Shared.Config (ModuleScript, 1143 -> 1146) — #2: MaxPlacedBlocks, LimitNoticeSeconds, Copy.BlockLimit [surgical]
- ServerScriptService.Server.Modes.Training (ModuleScript, 556 -> 572) — #2 the limit in CanPlace; #3 the selected item by id [surgical]
- ServerScriptService.Server.Services.TrainingService (ModuleScript, 398 -> 402) — #4 the failure branch closes the arena; #9 ArenaCount's starting loop removed [surgical]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1528 -> 1528) — #5: Gaps.Training_Enter = 3 [surgical]
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 103 -> 107) — #6: Stance and ViewModel init in their own threads [surgical]
- ReplicatedStorage.Shared.Theme (ModuleScript, 1079 -> 1079) — #7: Polish needs both switches [surgical]
- ServerScriptService.Server.Services.StanceService (ModuleScript, 169 -> 171) — #8: Written set before the write as well [surgical]
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 1631 -> 2257) — C71-C74, t63Race [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe (ModuleScript, 448 -> 526) — client halves of C72-C74 [surgical]
Combat numbers: none changed. The only rows added to Config are the three in #2.

REMOTES:
- None added or changed in shape. Training_Enter's gap goes from 1 s to 3 s.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau
SCHEMA_VERSION 3, shape unchanged, hash ac396a5502ad4479 from the scratch gate.

FIXES APPLIED:
- #1 [MEDIUM] LoadoutService — as the reviewer wrote it, comment reworded to "the player". HasKind returns the first sword's id, as you confirmed. — VERIFIED: C71, control below. Real Bed Wars keeps the old path: real=StoneSword level=1, read in a harness Bed Wars match with Data.Meta turned on for one call, not a queue match.
- #2 [MEDIUM] Modes/Training, Config — as written; requires VoxelService, which BedWars already requires. — VERIFIED: C72, control below.
- #3 [LOW] Modes/Training — as written. — VERIFIED: C73, control below.
- #4 [LOW] TrainingService.Enter — changed from the proposal: it scans ListMatches for a Training match whose Data.Owner is the player, instead of GetMatch. LeaveMatch clears playerMatch, so in the "left" phase the reviewer's lookup would find nothing. That is from reading the code; I did not run the reviewer's version. — VERIFIED: C74's three phases, control below.
- #5 [LOW] MetaConfig — as written. Waits: TrainingProbe already reads the gap from Config at all four places and TrainingHarness has no 1.1 s wait, so no code wait changed. The run sheet below changes from 1.1 to 3.1. The old sheet stays in the slice 2 report as history. — VERIFIED: every entry in the final session.
- #6 [LOW] ClientMain — as written. Confirmed by reading and grep: Hud, Meta, MetaUI, MatchHud, ItemShop, HubFx and TrainingPanel never refer to Stance or ViewModel. Only CutsceneProbe requires them, Studio only, and it uses them when a check runs, not at load. ViewModel.Init does not yield, and Stance.Init yields only if Remotes is missing, so its listener order behind AnimationPlayer is unchanged. — VERIFIED: C58, C59, C60, C62 pass on the new order.
- #7 [LOW] Theme — as written. Theme 38,917 -> 38,983 bytes, djb2 2298077630. — VERIFIED: the Voxel3D-off boot below.
- #8 [LOW] StanceService — as written. — VERIFIED: C59 only: class=15.0, normal signals. Immediate signals were not run.
- #9 [LOW] TrainingService.ArenaCount — loop removed. Confirmed first, nothing yields between the cap check and registration: Enter's lines after the check, AcquireTraining, pooledCount, newBot, Bot.new, Participant.RegisterBot (a table write), then MatchService.Start through allocateSlot, the Instance.new and Parent lines, Grid.ToCell and setmetatable, to `matches[slot] = match`. Start's first yield is later, in Build. `starting` stays as the re-entry guard. — VERIFIED at run time: t63Race reads the count in the entry's own frame, race=3->4, and C63's cap test still refuses.
- #10 not done, as told.

HANDLERS AND SAVE PATHS THESE FIXES TOUCHED:
- Training_Enter: gap and failure branch only. RateLimiter.Allow is still first; every other refusal is unchanged.
- The failure branch's Close never calls Match.End, so it pays nothing, on top of NoRewards.
- Block_Action: CanPlace gains a refusal, "rule", which is the same path the posts use. The notice text is a fixed Config string, and a refused block costs no wool (C72).
- Shop_Purchase: the Upgrades row's ApplySpawn path changes only where a Trial exists.
- LoadoutService: still reads the profile only. No save path was touched. C64 ops=0 changes=0 in both phases, and C66 passes.
- Move_Stance: the handler is unchanged; only its internal write order moved.

EVIDENCE (final build, one session, ChecksPassed 37, ChecksFailed 0):
New checks
- C71: lifted=StoneSword; bought, died, row, then given, each sword/hand/held: DiamondSword/DiamondSword/DiamondSword three times, then DiamondSword/IronSword/IronSword before and after a death. real=StoneSword level=1.
- C72: start=9 toLimit=3 refused=20/20 lines=2 seen=true freed=true again=true real=500 last=true over=rule records=1041.
  - CanPlace at the real 500: allowed call mean 0.058 ms, max 0.075; refused call mean 0.063, max 0.079. Inside the real placement: 0.318 ms for the last block allowed, 0.333 ms for the first refused.
  - The arena then held 1,067 parts and the workspace 3,261.
- C73: before=IronPickaxe@3 after=IronPickaxe@2 held=IronPickaxe client=IronPickaxe@2.
- C74: early state=Spawning, late state=Playing, left state=Spawning. Each: arenas=0 bots=0 walked=11.2 queue=Duels, banner "Training could not start. Try again." Then a real entry: seat=true.
Earlier Training checks
- C63: enter=true queued=1 range=1 match=1 full=1 banner "Training is full. Try again soon." burst=26->90 give.rate=2 race=3->4
- C64: [L] 16.6s steps=19 ops=0 changes=0; end 16.1s steps=12 ops=0 changes=0
- C65: items=37 eat=2 hit=5 mine+hit=6 place=23 shoot=1
- C66: applied=8 saved=Knight unowned=Forager refused=true
- C67: none=30 chain=22.5 iron=18 diamond=13.5 respawn=3.11 fighter=true seats=16 dummies=5
- C68: total=67.5 events=67.5 dps=65.4 time=1.03 hits=3 seen=24
- C69: arenas=0 bots=0 parts 2161->2161 blocks=0 hotbar=0 (second run)
- C70: items=37 classes=8 clips=76/76 sounds=31/31 unloaded=0
Regression
- C02: attacks=1, dealt 18=1
- C03: deaths=1 winners=1 winCounted=false wins 0->0 kills 0->0
- C07: chestsOpened=1 slots=4 promptEnabled=false
- C08: los=1 bedAlive=true
- C09: wool ok=2 bedDestroyed=1 bedsBroken=1
- C10: wool buys=3 places=34 bedsDestroyed=1
- C17: 9/0
- C18: botPlayers=0 skippedBotFires=573
- C19: activeBots=0 harnessArenasLeft=0
- C23: reward gold=276 computed=276 hubGoldRise=276 botGoldRise=63/63 banked 2->1 (waited 11.5 s before attacking)
- C41: near=ok far=reach wall=los hitboxPlace=ok bodyPlace=occupied
- C42: flinch=Stumble_Back data=2ef813e2e35a
- C50: samples=440 times=10
- C51: exits=8 fallback2D=true
- C52: v3Live=0 v4Only=31 onAtlas=31 noCell=[]
- C53: limit=6, shop mounted=6, hotbar filled=2 changed=true
- C54: 4.30
- C55: items=37
- C56: clips=40 hits=4 gap .467
- C57: frames=4 lines=9
- C58: sword/pick/axe/bare/bot/spam=3 each (second run)
- C59: overhang=-.00 heldDrop=0 guardFrames=26 jump=4.35 slide=2.59 back=3.06 knock=1.01/.93 pushed=3.00 control=3.00 class=15.0
- C60: combos=315 worstMove=0 worstLean=.03 oldFails=270 live=.011 liveOld=.253
- C61: peak=38.6 samples=618 control=82.5 answer=28.3 oldAnswer=70.9
- C62: parts=2 bodyHidden=50/50

RETRIES:
- C69: the first run failed "parts 2145 -> 2161". I took t69Before 3 s into the session, before the hub had finished; it reads 2161 from then on. A full redo in the same session passed. My ordering. I did not trace which 16 parts arrive late.
- C58: the first run failed. c58Setup returned "no harness match with @1 alive" 4.5 s into a fresh Duels match, straight after the C08/C09 Bed Wars stage, so the tools were never given ("sword played no slot"). A fresh Duels match passed.
  - I could not reproduce it: two more rounds of Bed Wars then Duels both set up at 4.5 s with both rigs at 100, but those rounds left out C53Shop and t71Real. Cause not found.
- C59's stage restarted twice (tries=3) until the player spawned on the -x side, the known harness weakness from slice 2. The check itself passed on its first run.
- While building the checks, outside the final session: C73 failed when run after limitReal, because placing is refused at the limit, so the sheet runs it first. C74's probe read a stale "Joined the Duels queue." banner, so it now waits for the failure text.

CONTROLS (one session, the fix blocks taken out of the real Source in Studio, then put back and the hashes checked; no hand-written evidence):
- C71, old block: died StoneSword/StoneSword/StoneSword, row StoneSword/StoneSword/StoneSword, given died StoneSword/IronSword/IronSword. The harness puts the Diamond back between steps, so each step fails on its own.
- C72, limit off: refused=0/20 lines=0 seen=false freed=false again=false over=ok, 9 failures.
- C73, old index: after=nil@3 held=nil client=nil@3, "hand nil held nil in slot 3".
- C74, no close: early and late stay in Training with arenas=1 bots=5 and could not queue; left has the player back in the hub with arenas=1 bots=5 still held; no real entry afterwards.
- The throw in C74 is the harness's: it swaps Mode.SpawnAll or Mode.Start. The reviewer found no real trigger, and neither did I.

REAL INPUT (final build):
- character_navigation to the gate, real E entered. Real clicks: OpenButton, Give_IronSword, CloseButton.
- Walked to the shop, real E. Real clicks: Tab_Melee, ItemCell_diamondsword.CostButton, close. Real key 1 selected slot 1.
- Real clicks: OpenButton, Tab_Dummies, ToggleAttacker, CloseButton. The fighter killed the player in 4.0 s, "Partydude896 was toppled by Fighter Bot"; back after 2.2 s.
- After the death: hotbar DiamondSword, Wool 24, GoldenApple, IronSword. Client selected DiamondSword, slot 1. HeldItem DiamondSword. This profile has Sharp Start at level 1, so this is issue #1's real path.
- Fighter off by real click. Walked to the Iron Dummy, three real LMB clicks: "Total 63.0, DPS 36.8, Time 1.7s".
- Real L: Mode nil, blocks=0 arenas=0 bots=0 parts=2161.
- Captures, viewed: T-Interactive/games/voxelwars/reports/v1/captures-polish-fixes1/ shop-after-gate-and-give.jpg, after-fighter-death-diamond-in-slot-1.jpg, meter-diamond-on-iron-dummy.jpg.

SWITCH SESSIONS:
- Polish off (POLISH_ENABLED false, Theme 38,979): no Training or Stance remotes, no gate, no TrainingHud, no probe Run, no StanceHint. tRun "unknown command"; C63 and C71 "unknown check". C41 pass, C42 pass (flinch=Stumble_Back), C56 pass (clips=34 hits=4 gap .465). Console clean.
- Voxel3D off, POLISH_ENABLED untouched (Theme 38,979): one short boot. No Move_Stance or Training remotes (27 remotes in all), no gate, no TrainingHud, no probe Run, no StanceHint, walkSpeed 16. Console clean. A boot only: nothing was played in that state, and CUTSCENE_ENABLED stayed on.
- Restored: Theme 38,983 bytes, djb2 2298077630.

WALLET AND LOOKS:
- First read this round: 37,190 gold, 3,540 gems, LV 3, Xp 617, class Knight.
- Looks before: Cos_Cape=Cape_Starter Cos_DropTrail=Trail_Sparks Cos_Eyes=Eyes_Amber Cos_Frame=Frame_Diamond Cos_Hair=Hair_LongBrown Cos_Head=Head_KnightHelm Cos_KillMessage=Kill_Thunder Cos_NameColor=Name_Emerald Cos_Skin= Cos_Title=Title_Starter
- C23 paid for real (37,466, Xp 676). The snapshot restored it, forgotten=true.
- Last full read, after the real-input run: 37,190 gold, 3,540 gems, Xp 617, Knight, LV 3. Looks after: the same ten values, line for line.
- The two switch boots read 37,190, 3,540, LV 3.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (93 scripts, combined djb2 2768540341 on both Studio and tree)
- [x] Remote cross-reference: no remote added or changed in shape (R1). Hand check only; the gate is blind to Net.Get handlers (#21)
- [x] Purchase-finished handlers are UI-only (R2), untouched; ProcessReceipt assignments in place: 1
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): unchanged, re-read for Enter
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): no new DataStore call; SCHEMA_VERSION = 3
- [x] No magic numbers outside Config in game code; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved at run time (gate, arena, HUD; both switch boots show them gone)
- [x] get_console_output clean at the end. The final-build session also shows the check's own lines: three "[Training] start failed ... C74: a planned error", and the two ChestCutscene lines C51 plants
- [x] StyLua --check and Selene clean on the tree. Foreman mirror-gate on a scratch copy: all gates 0 findings, 93 files, PASSED; remote-audit handlers=0 callers=24 (#21). A pre-check, not the real mirror.

UNPROVEN:
- Four arenas full at once: the part figure in issue #1 is arithmetic.
- #8 under immediate signals.
- A real trigger for #4.
- Real phone or touch, a second real client, feel. C72's notice was read on one client.
- CHECK_IDS is now 74. The full C01-C74 total has not been read: C01, C04-C06, C11-C16, C20-C22, C24-C40, C43-C49 did not run.

ISSUES:
#1 [LOW]: 500 blocks in all four arenas passes the place's part budget
Location: Config.Training.MaxPlacedBlocks
Expected: under 5,000 parts   Actual: one full arena measured 3,261 in the workspace. Four is about 2,161 + 4 x 1,100 = 6,560, by arithmetic
Impact: only if four players all build to the limit in one server.
Fix: architect — tune the row at the phone test, as the reviewer said. By the same arithmetic, four arenas stay under 5,000 only at a limit of about 100, because four empty arenas already reach about 4,620. It is one Config value, and whether 5,000 is the right ceiling for this is the architect's call.

#2 [LOW]: The 9 mine-row blocks count toward the limit
Location: Modes/Training CanPlace, placeMineRow
Expected: 500 free blocks   Actual: 491, since start=9. RESET can also put row blocks back past the limit, at most 9
Impact: harmless.
Fix: none needed unless the copy should promise a number; it does not.

#3 [LOW]: Selected item by id picks the first stack, and an empty hand comes back on slot 1
Location: Modes/Training ownerLoadout
Expected: the same slot   Actual: Wool split across slots 2 and 9 with 9 selected comes back on 2, the same item in hand. A player who died empty-handed comes back on slot 1. From reading; not run
Impact: small.
Fix: none proposed.

#4 [LOW]: A Wood Sword first in the hotbar is lifted even if it was given
Location: LoadoutService.ApplySpawn
Expected: "bought or given" stays   Actual: the start sword and a given Wood Sword look the same. The first sword is only Wood when Sharp Start was off, and buying the Sharp Start row then lifts it, which is what the row is for. The shop sells no Wood Sword. From reading; not run
Impact: none that I can reach.
Fix: none proposed.

#5 [LOW]: C58's one failed setup is unexplained
Location: VoxelTest c58Setup, after the C08/C09 stage
Expected: setup at 4.5 s   Actual: "no harness match with @1 alive" once, not reproduced
Impact: test only, as far as I can tell; I do not know the cause.
Fix: luau-scripter — log who is not alive if it recurs.

WAITING ON AIDEN:
- None

RUN SHEET (what changed; C65-C68 and C70 are as in the slice 2 report):
Front Studio first. H is a Server chunk on HarnessCall, Run a Client chunk on Controllers.TrainingProbe.Run, "ev" passes the JSON to clientEvidence with the same id. Never require a game module in a Server chunk. Every wait between entries is now 3.1 s.
- C63: H("t63Stage",{}); wait 3.1; Run("C63Hub") ev; Run("C63Inside") ev; Run("Leave"); wait 1; H("start",{mode="Duels",bots=1,brains="idle"}); wait 1; Run("C63Duels") ev; H("stop",{}); wait 2; H("t63Stage",{far=true,reset=false}); wait 3.1; Run("Fire","Training_Enter",{}); wait .3; H("t63Stage",{reset=false}); H("trainingFill",{n=4}); wait .5; Run("C63Cap") ev; H("trainingClear",{}); wait 3.2; H("t63Race",{}); wait 1; Run("Leave"); H("trainingClear",{}); wait 1; H("t63Place",{}); H("check",{id="C63"}).
- C64: as before, with wait 3.1 after each t64Begin.
- C69: take t69Before only once the hub has settled: it must read the same parts as a later hub read (2161 here), so not in the session's first seconds. Then wait 3.1 before each Enter.
- C71: in Training, H("tRun",{drive="sharp"}), poll. Later, in a Bed Wars harness match, H("t71Real",{}), then check C71.
- C73: in Training and before limitReal, H("tRun",{drive="selected"}), poll; Run("C73Client") ev; check C73.
- C72: Run("C72Watch") straight after entering; H("tRun",{drive="limit"}), poll; Run("C72Client") ev; H("tRun",{drive="limitReal"}), poll; check C72; then leave, because that arena is at the limit.
- C74, for each phase early, late, left with its id C74Early, C74Late, C74Left: H("t74Arm",{phase=...}); Run(id) ev (it waits the gap itself); H("t74After",{phase=...}). Then H("t63Stage",{reset=false}); wait 3.1; Run("Enter"); H("t74Seat",{}); check C74; Run("Leave"). The check's three warn lines are expected. H("t74Clear",{}) is for a control session only.
- Controls for C71-C74: in Edit, put the old blocks back in LoadoutService, Modes/Training (CanPlace, both Selected lines) and TrainingService's failure branch, run the above, restore, check hashes.
- Forced off: set `local POLISH_ENABLED = false` in Shared.Theme, run C41, C42, C56 (count 34), restore `local POLISH_ENABLED = IS_STUDIO`, Theme 38,983 bytes.
- Voxel3D off: set `local VOXEL3D_ENABLED = false`, boot, read remotes and gate, restore `local VOXEL3D_ENABLED = IS_STUDIO`, Theme 38,983 bytes.

TOTAL: 10 scripts, 739 lines (net, 626 of them TrainingHarness and 78 TrainingProbe, 35 in game code. Place: 93 scripts, 61,288 lines)
READY FOR REVIEW
