=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, slice 1
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704). The prompt gave 4f2796dd-b455-496e-af09-b37093b0a153; the id changed when Team Create dropped (issue #11).
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-slice1.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Mode: E cross-cutting
Task: build polish slice 1 in Studio (one swing, keeper fix, stance, new clips, RootAdd compose, lean, first-person hand) and prove it in play. Slice 2 (Training) not touched.

SUMMARY: All eight build items are in, behind `Theme.Polish`, and C02, C41, C42 and C50-C62 pass in one session on the final build. The numbers and stills can't say how it feels at speed. That is Aiden's call, and the sprint swing is the pose to watch. Nothing is saved, published or committed. Studio is in Edit.

Two things need your attention:
- The wallet did not match your figures when I first read it (issue #10). It reads 37,190 gold, 3,540 gems, LV 3, Xp 617, and I returned it to that, not to 37,322 / 3,600 / 577.
- Phones may have no attack at all (issue #1). This is existing behaviour and I only read the code.

SCRIPTS CREATED:
- game.ServerScriptService.Server.Services.StanceService (ModuleScript, 169 lines) — handles Move_Stance, is the one writer of the Stance attribute, works out WalkSpeed from the class speed
- game.StarterPlayer.StarterPlayerScripts.Controllers.Stance (ModuleScript, 450 lines) — keys, touch and gamepad buttons, resend loop, edge guard, moves shift lock off Shift, key hint
- game.StarterPlayer.StarterPlayerScripts.Controllers.ViewModel (ModuleScript, 510 lines) — first-person hand and item, and its small motion player
- game.ReplicatedStorage.Shared.ViewModelClips (ModuleScript, 267 lines) — installed byte-identical from art/anim/ViewModelClips.luau (`cmp` clean)

SCRIPTS MODIFIED: (before is the committed mirror, so before this round)
- game.ReplicatedStorage.Shared.Theme (ModuleScript, 1075 -> 1079) — `Polish = { Enabled = POLISH_ENABLED }`, `POLISH_ENABLED = IS_STUDIO` [surgical]
- game.ReplicatedStorage.Shared.Net (ModuleScript, 101 -> 107) — adds Move_Stance only with Polish on [surgical]
- game.ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1520 -> 1522) — Keeper_Hammer grip C0 from the contract; `Gaps.Move_Stance = 0.1` [surgical]
- game.ReplicatedStorage.Shared.Config (ModuleScript, 860 -> 982) — `Config.Stance`, `Anim.Polish`, `Anim.Polish.ViewModel`; rows behind both switches; RootAdd and RootMaxDeg; Combo and ToolSwing [surgical]
- game.ServerScriptService.Server.Main (Script, 174 -> 179) — StanceService.Init behind the switch [surgical]
- game.StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 88 -> 95) — Stance and ViewModel behind the switch [surgical]
- Controllers.MetaUI (ModuleScript, 1698 -> 1701) — the cutscene sets the Player attribute CutsceneHidden [surgical]
- Controllers.Interact (ModuleScript, 322 -> 340) — missed swing, `_TestAction` (Studio only) [surgical]
- Controllers.AnimationPlayer (ModuleScript, 1223 -> 1449) — layered compose, RootAdd, lean, sneaking reads Stance, stride rate, base choice, air clip fix, KeeperAnswer fades, RestartFade, debug API [surgical]
- Controllers.CutsceneProbe (ModuleScript, 1016 -> 1799) — client halves of C58-C62, tuning ids; PACK_CLIPS +6 with Polish [surgical]
- game.ServerStorage.VoxelTest.MetaHarness (ModuleScript, 3490 -> 4063) — C58-C62, give, c58Setup, c59Stage, c59BotStance; C56 pins the new data; C26's evidence prints the stance (C26 not run this round) [surgical]
- AnimationData was not touched. It reads Version 2ef813e2e35a, 393,205 bytes, same as art/anim (`cmp` clean).

REMOTES:
- Move_Stance (RemoteEvent, client->server, payload: stance: string, one of "Walk", "Sprint", "Crouch") fired by StarterPlayer.StarterPlayerScripts.Controllers.Stance, handled by ServerScriptService.Server.Services.StanceService

Hand audit of Move_Stance, because the remote-audit gate can't see `Net.Get("X").OnServerEvent` (buglist #21; it reports handlers=0):
- The first line of the handler is `RateLimiter.Allow(player, "Move_Stance")`, gap 0.1 s.
- Then `type(stance) == "string"` and the ACCEPTED table. Anything else is dropped with no answer.
- Then a state for this player and Health > 0, so a dead player is refused.
- The client sends a name only. The server works out speed, clamped to 24 at most, so the worst an exploiter gets is what any player gets by tapping Ctrl.
- State is per character, disconnected on CharacterRemoving and Participant.OnRemoving. Nothing grows per player.
- C59 drives junk, the rate limit and death against the real handler.

INTERFACE CONTRACT:
- Attributes:
  - Stance (string) on a player's character, set by StanceService, read by Controllers.Stance and AnimationPlayer on every client. A test handler (c59BotStance) also sets it on a bot, Studio only.
  - CutsceneHidden (boolean) on the Player, set by MetaUI, read by Stance and ViewModel.
- Config keys:
  - Config.Stance: SprintMult 1.3, CrouchMult 0.45, MinSpeed 5, MaxSpeed 24, StopSeconds 0.25, ResendSeconds 0.12, ShiftLockKey M, EdgeDrop 2.
  - Config.Anim.Polish: LeanMaxDeg 7, LeanPerAccel 0.06, LeanSmoothing 8, LeanSampleSeconds 0.1.
  - Config.Anim.Polish.ViewModel: ShowDistance 1, Scale 0.2, ReducedBob 0.25, ItemScale, ItemOffset, KindRest.
  - Rows: RootMaxDeg 38 on Swing, BlockMine, Swing_1/2/3/Single/Heavy, Mine_New, Place_*, Eat_*, Bow_Release_New, Bow_Draw_New, Land_Soft, Kill_Flex, HitFlinch. Swing_Single RestartFade 0.08. Sprint RefSpeed 21. Crouch_Walk RefSpeed 7.
- Authority: the server owns stance and speed. Swing timing, hitboxes, reach, cooldown and damage are unchanged, and C56's 17 pins and C58 read them.

INSTANCES CREATED: (non-script)
- None in Edit. At run time, with Polish on only: Remotes.Move_Stance (built by Net), PlayerGui.StanceHint (PC only, through UIKit), and a Model named ViewModel under the camera while the hand shows.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (already in voxelwars/foreman.json; the saved shape did not change, schema-guard reads version 3)

FIXES APPLIED:
- N/A

FINDINGS YOU ASKED FOR:

Missed swing:
- 5 real clicks at the sky gave 5 Swing_Single locally and 0 attacks at the server.
- It uses the same cooldown as a real attack and doesn't touch the attack path.
- **Other players do not see a missed swing.** Nothing is sent, and Combat_Attack returns on a nil victim before any cue. Showing it would mean changing the attack path or adding a remote, so I left it.

Keeper, Npc_Bram, arm against Torso, per 30 fps frame, 24 s, standing 6 studs in front:
| | Your sample, old data | New data, 3 runs |
|---|---|---|
| Hammer blow, every 2.41 s | 50-74 degrees | peak 35.3, 41.0, 38.5 over about 618 samples |
| Beckon at about 8 s | 59.8, 66.1 | no spike of 30 or more |
| Wave | not given | 34.1-34.5 |
- **Fades add nothing:** no sample went above the clip's own 41.7.
- Control: the same sampler on Swing_3 reads 85-93, so it can fail.
- KeeperAnswer with the base held: Nod, Shrug, Nod now peak at 33-48 (Shrug's own is 44), against 71-116 with the old pop.
- Stills from where a player stands: Bram's hammer stays in his fist and the head is where it should be. The blow lands in front of him, beside the anvil, not on it (issue #8).

Pick and axe through Swing_Single: both read in the hand with the head clear. Pick standing and crouched, axe sprinting. Front-on, a pick is edge-on and reads as a plank, which is its shape from there.

The swing on top of a lean:
- The designer's 46 degrees on a crouch was too much: the head pointed at the floor.
- **I capped the action's turn rather than scaling it: RootMaxDeg = 38** takes from the clip's share only. The smallest share left is 0.453. I also made the neck additive.
- Standing swings lose almost nothing, because Swing_Heavy alone peaks at 38.8.
- Sprint with a swing is still a hard bow from the hips over straight legs at the hit. It lasts a moment and I think it is right, but only Aiden can tell at speed.

Blend, C60, 5 actions across 7 bases (idle, walk, sprint, crouch idle, crouch walk, jump, fall) at 9 clip positions each, 315 combos, tolerance .01 studs and 1 degree:
| | Fails | Worst move | Worst lean |
|---|---|---|---|
| New compose | 0 | 0 | 0.03 degrees |
| Old compose (control) | 270 | 1.147 studs | 46.6 degrees |
The same check on a live rig reads .011-.017 against .25 on the old path.

Restart: spam-clicking peaks at 60-62 degrees per 1/30 s against the clip's own wind-up of 55, so a restart blends rather than pops.

Lean: at 16 studs/s, start 4.34, turn roll 3.08, stop 4.36. Bots reach 3.05. Cap 7. It is zero when dead or in a full-body clip.

Budget, AnimationPlayer ms, same procedure both ways, its 5 s average read over about 24 s:
| Scene | Polish off | Polish on |
|---|---|---|
| Hub, Bram and Maple on screen | .144-.150 | .146-.155 |
| BedWars, 6 idle bots on screen | .206-.224 | .213-.222 |
- There is no measurable cost. The earlier .287 was with bots moving, Polish on, one read, with no off comparison.
- ViewModel costs .18-.52 ms while shown, first person only, and has no parts otherwise.

What the engine hides in first person:
- All 50 of 50 body parts and decals, plus the held item.
- Confirmed by reading LocalTransparencyModifier on each one at camera-to-head .56-.70 (C62: hidden=50, total=50, heldHidden=1). Real scroll zoom gets there too.
- Scroll also changes the hotbar slot. That is existing behaviour.

Stance, real keys:
- Ctrl then W: speed 20.8, base Sprint, rate .99, ends on release.
- Shift: 7.2.
- Gamepad R3 toggled crouch.
- Log through a real jump, sprint jump and crouch jump: `Jump_New, Fall_New, Land_Soft` each time, base returning after.

Edge guard, real keys:
- Arena edge: held at 4.50 from centre. Space rises 4.24 and carries over with W.
- Hub Counter top: held at x=44.32, edge 44.25.
- Uncrouched, he walks off and falls. A 0.5 lip crossed both ways.
- C59: knockback while crouched throws the same as standing (.93 against .93), and pushed off an edge he falls 3.00.
- Hub fences at z about 70.4 stop a player reaching the island's edge, so that edge wasn't tried.

Shift lock:
- A LocalScript may not set DevEnableMouseLock and there is no BoundKeys here, so I rebind the engine's InputBinding keys in CameraContext: Left Shift to M, Right Shift, L3 and R3 to None.
- With the action forced enabled, M gave LockCenter and Left Shift did nothing.
- ControlMode can't be set by script and Aiden's is Classic, so a real shift-lock player wasn't driven.

FORCED-OFF PLAY (Polish false, two sessions, restored and proved by hash):
- No Remotes.Move_Stance, no StanceHint, no Stance attribute, no Stance_Sprint or Stance_Crouch actions, no ViewModel under the camera.
- None of the 6 new rows, no row has RootAdd. Combo is Swing_1, 2, 3 and ToolSwing is Swing_3.
- Camera keys as they were: mouse lock on LeftShift and RightShift, gamepad zoom on R3, reset on L3.
- Real keys: Ctrl tap and Shift+W gave plain Walk at WalkSpeed 16.
- Real clicks at the sky: 3 clicks, no clip. The log was alive, because it recorded Walk moments later.
- C41 PASS. C42 PASS (flinch=Stumble_Back). C56 PASS (clips=34, data=2ef813e2e35a, hits=4, gap .466).
- Console clean.
- The Stance, ViewModel, StanceService and ViewModelClips scripts still exist in the tree, unrequired. `Config.Stance` and `Anim.Polish` stay as plain data tables.
- The new keeper data and grip reach Polish-off too, because AnimationData is shared. They play only with Voxel3D on.
- C58-C62 fail by design with Polish off (`Theme.Polish is off`).

CONTROLS (fresh session, feature off or data unpinned, each restored afterwards):
- C58 FAIL `sword played Swing_1; bot played Swing_1`
- C59 FAIL `not held 4.39 3.00; guard never acted; after jump 3.00; slide 1.99 3.00; ...; rate limit Crouch want Sprint`
- C62 FAIL `left left parts; cutscene left parts; dead left parts; after all left parts`
- C56 FAIL `data 2ef813e2e35a`
- C60 and C61 carry their controls inside the check.

REGRESSION, final build, one session, ChecksPassed 16, ChecksFailed 0:
| Check | Evidence |
|---|---|
| C02 | attacks=3, dealt 18=1 (see retries) |
| C41 | near=ok far=reach wall=los |
| C42 | flinch=Stumble_Back data=2ef813e2e35a |
| C50 | samples=440 times=10 failed=[] |
| C51 | exits=8 fallback2D=true |
| C52 | v3Live=0 v4Only=31 onAtlas=31 noCell=[] |
| C53 | limit=6, failed=[] |
| C54 | firstLifeJump=4.30 |
| C55 | items=37 |
| C56 | clips=40 data=2ef813e2e35a hits=4 gap .466 |
| C57 | frames=4 lines=9 |
| C58 | sword=3 pick=3 axe=3 bare=3 bot=3 spam=3 |
| C59 | overhang=.24 heldDrop=0 guardFrames=24 jump=4.36 slide=2.59 back=3.12 knock=.93/.93 pushed=3.00 control=3.00 class=15.0 |
| C60 | combos=315 worstMove=0 worstLean=.03 oldFails=270 |
| C61 | peak=38.5 samples=618 slow=0 control=92.0 answer=33.2 oldAnswer=71.2 |
| C62 | parts=2 item=IronSword followed=GoldenApple bodyHidden=50/50 |
After this session the only script edit was one guard in CutsceneProbe's `Stance` id so it can read the timing with Polish off. No game code changed and no check was re-run after it; a later Polish-on session read the timing through it and took stills, console clean.

PASSED ONLY ON A RETRY, or failed along the way:
- **C02, on the final build: failed twice, both my sequence.** First I checked before attacking (`attacks=0`). Then I attacked after C53Hotbar, which leaves slot 2 selected, so the hits were an apple for 3 (`dealt 18=0`). With slot 1 selected it dealt 18. Not a build fault, and the run sheet warns of it.
- **C59: failed once on an earlier build.** The client's resend fought the check's server half. I added `_TestMute`; it passed next time and on the final build.
- **C61: the first run spiked 106.8 degrees at t=0.04.** That was the rig's first update from rest. The probe now looks at him before arriving (issue #9).
- **c59Stage refused once** with `no harness match with @1 alive`, because C56 and C58 had killed the bot. The sheet starts a new match there.
- **C50's evidence was rebuilt, not pasted.** All 22 cases per crate printed one digest list, so I built the string from that list. The check still compared it, but it passed through my reading of the printout.

UNPROVEN:
- Feel at speed, all of it.
- Phone buttons, and gamepad L3 (R3 was pressed).
- The reduced-motion bob: the code reads GuiService.ReducedMotionEnabled, but I can't set it.
- A real second client: "seen by a second rig" is a bot whose attribute the harness set, so it proves the reading path, not replication.
- A real shift-lock player.
- Stairs beyond 0.5 lips.
- The first-person bow in motion.
- A real paid or earned chest opening with the hand out: C62Cutscene goes through the preview path into the same vault and the same hide.
- These checks on a young profile, after C20's reset.
- The full C01-C62 run.
- Latency: every stance reading here has none.

CAPTURES: T-Interactive/games/voxelwars/reports/v1/captures-polish-slice1/ (21 files)
- Sprint: sprint-side, sprint-front
- Crouch: crouch-side-pick, crouch-front-hub
- Swing while crouched: crouch-swing-side-final-pick, crouch-swing-front-final-pick, crouch-swing-three-quarter-sword, and two taken before the limit for comparison (crouch-swing-side-46deg-before-limit, crouch-swing-front-before-limit), plus crouch-swing-side-38deg
- Swing while sprinting: sprint-swing-side, sprint-swing-front-axe
- Swing standing, pick: swing-standing-pick
- First person: fp-sword, fp-pick, fp-block, fp-food, fp-bow
- Others: jump-new-side-pick, bram-hammer-up, bram-blow

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. All 88 scripts in Studio match the scratch tree by bytes and djb2 after the switch was restored (88 of 88, 88 in the place).
- [x] Remote cross-reference: Stance fires Move_Stance and StanceService handles it with the same payload. By hand, because the gate can't see Net.Get (buglist #21).
- [x] Purchase-finished handlers are UI-only (R2), none touched; ProcessReceipt not touched.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). One handler added; audited above.
- [x] No DataStore code added (E4); SCHEMA_VERSION unchanged at 3.
- [x] No magic numbers outside Config; no loadstring (E3); no permission flag false (E2).
- [x] Runtime instances proved in play. Move_Stance exists only with Polish on; nothing added in Edit.
- [x] Console clean: only C51's 2 planned lines in the regression session, and only the MCP's 2 camera-type lines in the capture session.
- [x] Foreman on a scratch copy of the final tree: all gates 0 findings, 88 files, PASSED. It used a scratch manifest, so it is a pre-check and not a mirror run; your real mirror and gate still have to happen. The repo mirror was not touched.
- [x] StyLua and Selene clean on the changed scripts.
- [x] Studio in Edit (get_studio_state). Never saved or published.
- [ ] Forced-off regression beyond C41, C42, C56
  Only those three were run off; you listed them as what to see, and the rest of the off path is the old path behind the same switches.
- [ ] Wallet ended at your figures
  It ended as I found it, not as you stated (issue #10).

ISSUES:
#1 [MEDIUM]: Phones may have no way to attack
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.Interact
Expected: a touch path to attack   Actual: it handles MouseButton1 only. Read only, not confirmed on a phone. Existing, not from this round.
Impact: the new phone sprint and crouch buttons would sit beside a game that can't swing.
Fix: luau-scripter — confirm on a phone, then add the touch path as its own item.

#2 [LOW]: The contract's clamp line would undo a crouch
Location: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md, Server line
Expected: clamped to Loadout.WalkSpeedMin   Actual: WalkSpeedMin is 13 and a crouch is 7.2, so I floor Sprint with it and Crouch with a new Stance.MinSpeed 5. This is a deviation.
Impact: none in play. The file is out of date.
Fix: Game Master — update that line. I did not edit the contract.

#3 [LOW]: Other players don't see a missed swing
Location: Controllers.Interact, CombatService Combat_Attack
Expected: a cheap existing cue   Actual: none exists without changing the attack path.
Impact: another player sees nothing when someone swings at air.
Fix: architect — decide if a cue is worth a remote.

#4 [LOW]: The local stance waits one round trip
Location: Controllers.Stance, StanceService
Expected: instant feel   Actual: speed and clips change when the server answers. Studio has no latency, so I have not felt it.
Impact: sprint and crouch may start a beat late online.
Fix: architect — judge it in a live test before adding prediction.

#5 [LOW]: Gamepad loses camera zoom and reset with Polish on
Location: Controllers.Stance moveCameraKeys
Expected: L3 and R3 free for sprint and crouch, per the contract   Actual: the engine's R3 zoom and L3 reset are set to None.
Impact: a gamepad player can't zoom with R3.
Fix: experience-designer — say if another button should take them.

#6 [LOW]: First-person bow and arm edge need a look
Location: Config.Anim.Polish.ViewModel, stills fp-bow and fp-block
Expected: judged in motion   Actual: the bow's rest was tuned on stills only. A thin teal line runs along the arm's near edge at this scale.
Impact: cosmetic.
Fix: experience-designer — look with Aiden's notes.

#7 [LOW]: Sprint swing is the pose most likely to feel wrong
Location: Config row RootMaxDeg, sprint-swing-side
Expected: reads as a swing on the run   Actual: a hard bow from the hips at the hit, capped at 38.
Impact: feel only.
Fix: Aiden's hands. If it's too much, lower RootMaxDeg; it is one number.

#8 [LOW]: Bram's blow lands beside the anvil
Location: Keeper_Hammer clip, stills bram-blow and bram-hammer-up
Expected: hammer meets anvil from a player's view   Actual: it comes down in front of him, with the anvil to one side. No spin.
Impact: cosmetic. Aiden said the keeper looks good apart from the spin.
Fix: experience-designer — only if Aiden notices.

#9 [LOW]: A keeper's first update on coming into view jumps from rest
Location: AnimationPlayer update for rigs off screen, existing behaviour
Expected: no jump   Actual: 106.8 degrees in one update, seen once when the rig was just coming on screen. The frame before he was off screen, so it is probably invisible, but I didn't prove that. It might bear on Aiden's "sometimes spins", though the clip spikes were much the likelier cause.
Impact: at most one frame on first sight.
Fix: luau-scripter — only if Aiden still sees a spin on the new data.

#10 [LOW]: The wallet did not match the stated figures when I started
Location: Aiden's Studio profile
Expected: 37,322 gold, 3,600 gems, LV 3, Xp 577   Actual: 37,190, 3,540, LV 3, Xp 617, on my first read, before any test ran. Probably Aiden's own play; I can't prove that.
Impact: none from this run. Snapshot and restore return to what I found, class and looks unchanged.
Fix: Game Master — check with Aiden if it matters.

#11 [LOW]: Team Create dropped at a play start
Location: Studio session
Expected: steady session   Actual: RCC 288, "shut down this game server for maintenance". Studio reconnected by itself with a new id. My last batch of edits (MetaHarness, AnimationPlayer, CutsceneProbe, Stance) was lost; I pushed it again and the final hash covers it.
Impact: none now.
Fix: none. For the record.

#12 [LOW]: Tan wedge on the horizon in the sprint side stills
Location: stills sprint-side and sprint-swing-side
Expected: clean sky   Actual: a tan wedge sits at the same screen spot in both frames, so it looks to be at infinity, in the sky box. I didn't trace it further and nothing in this round draws it.
Impact: cosmetic.
Fix: experience-designer — look at the sky from that direction.

MCP notes for the team:
- An execute_luau Client chunk puts the camera type back when it ends, so a scripted camera has to be re-applied each frame or after a delay.
- Studio renders nothing (viewport 1x1) at play start until fronted with T-Interactive/games/giant-pumpkin/tools/front.ps1 -Title VoxelWars.

WAITING ON AIDEN:
- None

TOTAL: 15 scripts touched (4 created, 11 modified), 3,145 new lines; 88 scripts in the place

RUN SHEET: C58-C62, AND C56 ON THE NEW DATA

For the tester's one-session run. `H(cmd, args)` is `execute_luau` Server: `return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke(cmd, args)`. `Run(id, ...)` is `execute_luau` Client: `return game.Players.LocalPlayer.PlayerScripts.Controllers.CutsceneProbe.Run:Invoke(id, ...)`. Evidence means `H("clientEvidence", { id = "<id>", json = <the string from Run> })`, with the id matching the string's own.

Before you start:
- Polish must be on. Off, all five fail with `Theme.Polish is off`.
- Front Studio first, or nothing renders and off-screen rigs get no updates: T-Interactive/games/giant-pumpkin/tools/front.ps1 -Title VoxelWars.
- Never `require` a game module in a Server chunk.
- Run C02 before C53Hotbar in any match. C53Hotbar leaves slot 2 selected, and C02 then deals 3 with the apple.
- I have not run these on a young profile after C20's reset.

In the hub, no panel open:
1. **C60:** `Run("C60")`. Its `old.named` list is long, so decode it and set `old.named = {}` before passing it on; the check doesn't read that list. Evidence `C60`, `H("check", { id = "C60" })`. Expect fails 0, worstMove 0, worstLean under 1, oldFails 270, live about .01, liveOld about .25.
2. **C61:** `Run("C61Start")`, then poll `Run("C61")` until it stops saying `pending`, about 24 s. Then `Run("C61Answer")` and `Run("C61Control")`. Evidence `C61`, `C61Answer`, `C61Control`, then check C61. The probe moves the player to Bram. Expect peak at most 45 (I saw 35-41), about 618 samples, control 85-93, answer under oldAnswer. Both Keeper_Wave and Keeper_Beckon must play in the window; they did in all my runs.
3. **C62, cutscene half:** `Run("C62Cutscene")`, evidence `C62Cutscene`. Don't check yet.
4. **C56, client half:** `Run("C56")`, evidence `C56`. Expect count 40, version 2ef813e2e35a.

In a Duels match:
5. `H("start", { mode = "Duels", bots = 1, brains = "idle" })`, wait 4 s. `H("check", { id = "C56" })`. Expect clips=40, hits 3 or 4.
6. **C58:** `H("c58Setup", {})`, then at once `Run("C58")`. Evidence `C58`, check C58. Expect sword, pick, axe and bot on Swing_Single, bare on Swing_Heavy.
7. The bot is usually dead by now. `H("stop", {})`, wait 1 s, start Duels again, wait 5 s.
8. **C59:** `H("c59Stage", {})`, `Run("C59")`, evidence `C59`. `H("c59BotStance", { stance = "Crouch" })`, wait .5 s, `Run("C59Crouch")`, evidence. `H("c59BotStance", { stance = "Sprint", walk = true })`, wait .5 s, `Run("C59Sprint")`, evidence. `H("check", { id = "C59" })`. Do these in one go: C59 mutes the client's stance requests until his next character, and the check takes a new one.
9. `H("stop", {})`, wait 2 s, start Duels again, wait 5 s.
10. **C62:** `Run("C62")`, evidence `C62`. `H("kill", { ref = "@player" })`, `Run("C62Death")`, evidence `C62Death`. `H("check", { id = "C62" })`. `H("stop", {})`.

Totals: CHECK_IDS gains 5, so the full run should read 62 and 0. I have not read that total on this build. A failed check that later passes doesn't stay in ChecksFailed, so read the evidence.

Forced-off session, if you want it again: in Edit, change `local POLISH_ENABLED = IS_STUDIO` to `false` in Shared.Theme, play, run C41, C42 and C56 (count 34), stop, change it back, and check Theme is 38,917 bytes.

READY FOR REVIEW
