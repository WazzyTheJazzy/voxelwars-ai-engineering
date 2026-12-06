=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 3 Wave 1, step 13a reruns (Wave 1 gameplay previewed on)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), id unchanged after re-list; play session already running, never restarted
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-r3w1-reruns.md
Architecture: r3w1-prep/contract-full.md, r3w1-prep/tests.md
Foreman gate: PASS
Change scope: CODE, Wave 1 gameplay (gravity 115, held knockback, 0.5 s immunity, crit x1.5, fall damage), runtime checks only
Start state read: GameplayPreview true, workspace.Gravity 115, DevPlayLock "r3w1-apply 1795480369" (never touched).

SUMMARY: 59 check lines run. PASS 53 (counting C63 and C57 after notes). FAIL 4 (C59, C61, C89, and C03/C12 only as the literal-flow note below, both then PASS). Not run: C64, C75-C88, C90-C103, C107, C109 (see NOT RUN). C124 Sets PASS with the margins asked.

== 1. MetaHarness C54-C62 ==
C54 PASS  {"evidence":"firstLifeJump=4.30 expected=4.30"}
C55 PASS  items=37 failed=[]
C56 PASS  clips=40 data=1a6839b341ed hits=3 smallestGap=0.599 failed=[]
C57 PASS  frames=4 lines=9 failed=[]
C58 PASS  sword=3 pick=3 axe=3 bare=3 bot=3 spam=2 failed=[]
C59 FAIL (run twice, same line both times)  overhang=-0.15 heldDrop=0.00 guardFrames=15 jump=4.36 slide=2.55 back=2.64 knock=1.01/1.01 pushed=3.00 control=3.00 class=14.0 failed=[bot sprinting Idle want Sprint]
   2nd run: overhang=-0.18 ... back=2.79 knock=1.01/1.01 ... failed=[bot sprinting Idle want Sprint]
C60 PASS  combos=315 worstMove=0.0000 worstLean=0.03 oldFails=270 oldMove=1.147 oldLean=39.3 live=0.005 liveOld=0.350 failed=[]
C61 FAIL (run twice, different reasons)  1st: peak=49.2 at=0.03 clip=Keeper_Wave samples=555 slow=85 control=74.3 answer=36.7 oldAnswer=82.5 failed=[peak 49.2]
   2nd: peak=39.9 at=8.27 clip=Keeper_Hammer samples=556 slow=82 control=116.1 answer=34.9 oldAnswer=81.7 failed=[never played Keeper_Wave; never played Keeper_Beckon]
C62 PASS  parts=2 item=IronSword followed=GoldenApple bodyHidden=59/59 shownBody=[] ms=0.051 failed=[]

== 2. BotHarness C01-C19 (plus C128, C129) ==
C01 PASS  HarnessCall=true templateReady=true players=1 activeBots=0
C02 PASS  ok attacks=1 melee hits dealt 18=1
C03 PASS (only after repositioning, see FAILS)  deaths=1 winners=1 winCounted=false wins 0->0 kills 9->9   (the literal flow first read: deaths=0 winners=0 winCounted=nil wins 0->0 kills 9->9, pass false)
C04 PASS  hits=6 deaths=1 winners=1 botKills=1
C05 PASS  player void deaths by @1=1
C06 PASS  @3 void-killed @2
C07 PASS  chestsOpened=1 slots=6 armor=0.4 promptEnabled=false
C08 PASS  bed breaks rejected los=1 bedAlive=true
C09 PASS  wool breaks ok=2 bedDestroyed=1 bedAlive=false bedsBroken=1
C10 PASS  wool buys=3 places=34 bedsDestroyed=1
C11 PASS  player void deaths=1 deaths without killer=1 winners=1
C12 PASS (on the second poll, about 100 s)  snow breaks=3 player void deaths=1 winners=1   (first poll: snow breaks=2 player void deaths=0 winners=0)
C13 PASS  @3 gold pickups=1
C14 PASS  @2 ok shots=1 @1 killed by @2=1 headline=The murderer has been stopped! winCounted[player]=false
C15 PASS  player killed by @1=1 @2 killed by @1=1 winners=1 headline=The murderer killed everyone!
C16 PASS  queue Duels match with 1 bot=35 snapshot Bots=1 seen=true  (ping before stop: activeBots 1; stop returned matchId 35; after: activeBots 0)
C17 PASS  fill passed=9 failed=0 launch passed=10 failed=0 launch failed=[]
C18 PASS  players=1 botPlayers=0 leaderstatsOnBots=0 skippedBotFires=436 [Bots] log lines=0
C19 PASS  activeBots=0 workspaceBots=0 serverStorage=[RigTemplate] harnessArenasLeft=0
C128 PASS  want source=queue bots=3; default source=queue bots=3 inMatch=true queueBotsMax=3 launchedAfter=10.5 activeBefore=0 hubBots=0 | race source=queue bots=3 inMatch=true queueBotsMax=0 launchedAfter=10.3 activeBefore=0 hubBots=0; failed=[]
C129 PASS  ... #2 velocity wall reached=false after=nil still=12.1 ... | #3 live pressed reached=true after=1.08 ... | #4 live spawn reached=true after=1.93 ... | #5 live wall reached=true after=5.97 ... | #6 velocity pressed reached=true after=1.1 ... data; failed=[]
(C02/C04 printed no "(crits=n at 27.0)" suffix: no crit landed in those runs. C02 hit read 18, as before.)

== 3. TrainingHarness C63-C103 (the part run) ==
C63 PASS (2nd attempt; 1st attempt failed on my staging: player still in Training when t63Place ran, "the hub took a block: noblock")  enter=true queued=1 range=1 match=1 full=1 banner="Training is full. Try again soon." burst=26->90 give.rate=2 race=3->4 failed=[]
C65 PASS  items=37 eat=2 hit=5 mine+hit=6 place=23 shoot=1 failed=[]   (no "crits=" tail)
C66 PASS  applied=8 saved=Tank unowned=Forager refused=true failed=[]
C67 PASS  none=30.0 chain=22.5 iron=18.0 diamond=13.5 respawn=3.07 fighter=true seats=16 dummies=5 failed=[]
C68 PASS  total=67.5 events=67.5 dps=59.6 time=1.13 hits=3 seen=23 label="Total 67.5" failed=[]
C69 PASS  arenas=0 bots=0 parts 1979->1979 blocks=0 hotbar=0 failed=[]
C70 PASS  items=37 classes=8 clips=76/76 sounds=111/111 unloaded=2 hud="Training" rows=[Class = Tank | Dummies = 4 / 4 | Fighter = Off | Bed = Bed safe] failed=[]
C71 PASS  lifted=StoneSword steps=[...] real=StoneSword level=1 failed=[]
C72 PASS  start=9 toLimit=3 refused=20/20 lines=2 seen=true freed=true again=true real=500 last=true over=rule records=1041 allow=0.068ms/0.104ms refuse=0.065ms/0.127ms place=0.305ms overPlace=0.323ms failed=[]
C73 PASS  before=IronPickaxe@3 after=IronPickaxe@2 held=IronPickaxe client=IronPickaxe@2 failed=[]
C74 PASS  early state=Spawning arenas=0 bots=0 walked=11.2 queue=Duels; late state=Playing arenas=0 bots=0 walked=11.2 queue=Duels; left state=Spawning arenas=0 bots=0 walked=11.3 queue=Duels seat=true failed=[]
C89 FAIL  half held=0.52 speed=78.2 g=60.2 range=142 off=0.0 full held=1.07 speed=179.8 g=59.8 range=521 off=0.0 block=block dummy=character/100 weak=character/100 limb=character/false up=block pointing=1.000 over 0 stuck=2 failed=[the arrows were hardly seen to fly: 0]

== 4. AudioHarness ==
C107, C109: NOT RUN (see NOT RUN).
C108: not run in full. Partial Wave 1 pin only: aLogs clear, Duels hits, aDamageCheck answered {"ok":true,"rows":4,"fails":[]} (crit rows in the log read dealt 27 for IronSword armor 0.4, and 7.5 for a 5-damage fist crit, i.e. x1.5). The full C108 client probe was not run.

== 5. C124 Sets, play session, workspace.Gravity 115 ==
C124 Sets PASS  Sets: PASS 7 modes, fails [], controls 5/5, item 7 controls 2/2 and isle controls 3/3 with one issue each, isles [BedWars 8/36 reach 8, tightest Team1.Home 39.0 of 35.3; Duels 7/28 reach 0, tightest none; MurderMystery 0/0 reach 0, tightest none; SkyWars 16/68 reach 16, tightest Ruin@0 42.0 of 39.2; Spleef 14/54 reach 7, tightest Peak@180 30.0 of 20.5; TNTRun 14/54 reach 7, tightest Quarry@0 34.2 of 22.5; Training 7/28 reach 7, tightest SideE 33.0 of 31.3]
   Margins at 115: Bed Wars 3.7, Sky Wars 2.8, Training 1.7 (all as predicted). Whole C124 reads ArenaMarks 1 of 9 (Dressed, Clear etc. not run, expected: only Sets was asked). t124End called.

== NOT RUN (time box and no single run sheet; none is a Wave 1 gameplay pin) ==
C64 (needs real L key and economy phases), C75-C88, C90-C103 (camera, bow input, UI motion, panels, hover, banners: client probes with bespoke sheets scattered across reports), C107 and C109 (AudioHarness step streams, 12 and 26 marks), full C108. C89's server side and numbers did run (above). tests.md #2 (aFloor strip 24 blocks over Training) was therefore not exercised.

== FAILS and my reading ==
1. C59 (both runs): only failure is "bot sprinting Idle want Sprint" after c59BotStance Sprint walk=true. I confirmed the bot's Stance attribute read Sprint and WalkSpeed 14, yet the client saw base animation "Idle": the bot is not actually moving (probably the idle bot is stopped or blocked, or the walk request lapses). It is not the throw slack: knock=1.01/1.01 (crouch equals standing) and all throw/jump/slide numbers pass, so tests.md #7's feared C59 slack failure did NOT occur. Reading: test-only/flaky staging of the sprinting bot, possibly a Wave 1 interaction (immunity/hold stopping the walk) but I saw no evidence for it. NEEDS a human look at c59BotStance with walk=true at 115.
2. C61 (both runs): Keeper_Wave/Keeper_Beckon cutscene pose-speed probe; the peak (49.2 vs max 45) was at t=0.03 s on a keeper clip, the second run never played Wave/Beckon at all. Pure client animation timing (slow=82-85, samples 555 vs about 618 expected); nothing to do with gravity, knockback, crits or fall damage. Flaky/test-only (client frame rate and clip scheduling).
3. C89: server flight numbers are right at 115 (g=60.2/59.8 are the arrow's own gravity, not workspace's; speeds 78.2/179.8; range 142/521). The only fail is the client-side "arrows hardly seen to fly: 0" (steps 0), a client frame/render observation. Test-only/flaky, not a Wave 1 effect.
4. C03 (a real Wave 1 effect on the literal run sheet, not a game fault): after the first hit the held knockback throws the idle bot about 9 studs, out of attack reach, and the 0.5 s immunity removes the rest, so the sheet's "7 attacks 0.6 s apart" landed 3 of 8 and C03 read deaths=0. With the client re-closing to 3.5 studs before each swing the bot died and C03 PASSED. The run sheet's loop needs a re-approach step (or the check a different driver); C02/C04 are unaffected.
5. C12: timing only (needed a second poll); the check passes.

Notes: C04 evidence did not print crits, so the 27.0 crit path was seen only in the C108 log. C16's earlier t74 evidence shows queue=Duels left over in the player state; harmless.

== END STATE ==
Play session still RUNNING (Server+Client). Player in the hub (Mode nil), no match active (ping activeBots 0), no harness match left. I created no TestCall relays or probes (TestCall absent). t124End, t74After, t69Release and tPatch {} (cleared) were run. DevPlayLock read back "r3w1-apply 1795480369" (unchanged). GameplayPreview true. workspace.Gravity 115. Session counters now ChecksPassed 40, ChecksFailed 4 (includes my earlier mis-staged attempts and C124's unrun marks). Console not inspected for errors after the final step.
I did not stop/restart play, write any Source, save or publish.

ISSUES FOUND: 3
#1 [MEDIUM]: C03 run-sheet loop under held knockback
Location: architecture.md PLAY-TEST WALKTHROUGH step 2 (C03 loop)
Expected: 7 swings kill the bot  Actual: bot thrown out of reach, deaths=0
Impact: test-only
Fix: luau-scripter (Tests) - add a re-approach between swings in the sheet

#2 [MEDIUM]: C59 sprint-bot step fails at gravity 115 ("bot sprinting Idle want Sprint")
Location: MetaHarness C59, c59BotStance walk=true
Fix: luau-scripter (Tests) - investigate whether the bot's walk stops under Wave 1 or the stage is flaky

#3 [LOW]: C61 and C89 client-timing fails; unrelated to Wave 1
Fix: none for Wave 1; rerun when the display is fronted

WAITING ON AIDEN:
- None

VERDICT: NEEDS FIXES

== BASELINE (preview off) ==
Session: new play session, GameplayPreview nil, workspace.Gravity 196.2, client RenderStepped measured 15/s at the start (Heartbeat 60/s); same Studio id. Same steps as before.

C59 PASS (run once)  overhang=-0.18 heldDrop=0.00 guardFrames=15 jump=4.39 slide=2.38 back=2.76 knock=1.01/1.01 pushed=3.00 control=3.00 class=14.0 failed=[]   (C59Sprint bases: Bot_1 "Sprint"; stage "stand" -25.5, the -x side)
C61 PASS (run once)  peak=39.4 at=13.88 clip=Keeper_Hammer samples=563 slow=83 control=82.1 answer=43.5 oldAnswer=64.3 failed=[]   (Keeper_Wave and Keeper_Beckon both played; RenderStepped 15/s)
C89 FAIL (run once; identical failure to the preview run)  half held=0.50 speed=75.2 g=60.1 range=134 off=0.0 full held=1.07 speed=179.7 g=60.0 range=520 off=0.0 block=block dummy=character/100 weak=character/100 limb=character/false up=block pointing=1.000 over 0 stuck=2 failed=[the arrows were hardly seen to fly: 0]
C108 NOT RUN in full: AudioProbe has no single C108 driver; C108Client is 13 hand-staged marks (hit and miss, weapon kinds, armour, bow draw/cancel/release, bot's bow) that I could not reconstruct from the repo sheets. Server half only: aDamageCheck {"ok":true,"rows":3,"fails":[]} after 4 Duels hits, no crit rows (gravity 196.2, no crits expected).

READING
- C89: FAILS ON THE OLD GAMEPLAY TOO, with the same single message "arrows hardly seen to fly: 0" (client steps 0 at 15 fps). Environmental / pre-existing, not Wave 1.
- C61: PASSES at baseline, but it failed two different ways in my two preview runs (a 49.2 spike at t=0.03 on the first Keeper_Wave frame; then Wave and Beckon never started), and its pass band is frame-rate sensitive (samples 555-563 here and there). One baseline pass does not prove a Wave 1 effect: Keeper clips have nothing to do with gravity, knockback, crit or fall damage. Most likely flaky timing; a second preview run would settle it.
- C59: PASSES at baseline, so not shown environmental. Caveat that weakens a "Wave 1 effect" reading: the sheet says the player must be on the -x side, and my preview runs staged at x=+28.5 (both times), while this baseline staged at x=-25.5. The sprint-bot step fails on the +x side by the harness's own known side issue (the bot hits the barrier within .75 s). So the preview fail may be the staging side, not Wave 1. All other C59 numbers matched between the two sessions (jump 4.36/4.39, knock 1.01/1.01), so Wave 1 did not change them. To settle: rerun C59 in a preview session staged on the -x side.
- Verdict: C89 pre-existing/environmental; C61 probably flaky; C59 unresolved (staging side differs).

END STATE (baseline): play session running, preview nil, gravity 196.2, player in the hub (Mode nil), activeBots 0, DevPlayLock unchanged "r3w1-apply 1795480369", no probes created, nothing written.

== PREVIEW RERUN ==
Session: new play session, GameplayPreview true, workspace.Gravity 115, RenderStepped 15/s (measured at start and over the whole C61 window), same Studio id.

C59 PASS (run once, staged on the -x side: "stand" -25.5, 108.35, 1501.5)  overhang=-0.18 heldDrop=0.00 guardFrames=15 jump=4.36 slide=2.36 back=2.88 knock=1.01/1.01 pushed=3.00 control=3.00 class=14.0 failed=[]   (C59Sprint bases: Bot_1 "Sprint")
C61 PASS (run once, RenderStepped 15.0/s)  peak=36.5 at=0.20 clip=Keeper_Wave samples=561 slow=92 control=73.2 answer=31.7 oldAnswer=61.5 failed=[]   (Keeper_Wave and Keeper_Beckon both played)

READING
- C59: NOT a Wave 1 effect. With the player on the -x side, as the run sheet requires, it passes with preview on at gravity 115, and the numbers match the baseline (jump 4.36 vs 4.39, knock 1.01/1.01). The earlier fail came from staging on the +x side (x=+28.5 both times), the harness's known side issue. Note the run sheet's side is not controlled by the harness: c59Stage chose +x in the first preview session and -x in the next two, so C59 can flake on the side alone.
- C61: NOT a Wave 1 effect. It passes with preview on at 15 fps (peak 36.5, both keeper clips played). Its two earlier preview fails were a start-of-window spike and clips that never started: flaky client timing, now 1 pass at baseline and 1 pass with preview on.
- C89 (not rerun here) failed identically at baseline and with preview on, so it is environmental as well.
- Net: all three earlier fails (C59, C61, C89) are test-only or environmental. The only genuine Wave 1 effect I found is C03's run-sheet loop (held knockback throws the bot out of reach; passes with re-approach).

END STATE: play session running, preview true, gravity 115, player in the hub (Mode nil), activeBots 0, DevPlayLock unchanged "r3w1-apply 1795480369", no probes left, nothing written.
