=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, Slices 6-7, play proofs on the finished REVISION 2 build (luau-scripter, Mode C verification)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I listed Studio again first and the id had not changed.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s67-final-checks.md. My harness does not let me write report files, so this message is the report for the Game Master to file.
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md and architecture-gear.md (REVISION 2). Before any Studio call I read .claude/agents/luau-notes.md, luau-scripter-s67-real-checks.md and luau-scripter-s67-r2-wiring.md. I took the run sheets from architecture.md, -town, -vault, polish-slice1 and polish-slice2.
Mode: C complex feature (verification only; no game code and no test code changed)
Task: C124, C125 (final), C126, the regression set and the S67-1 repro on the REVISION 2 build.

READ THIS FIRST
- **Everything asked for passes in play.** C124 reads ArenaMarks 9, C125 reads GearMarks 9 and C126 passes. The whole regression set passes, C53's shop half included.
  - C124 Sets reads exactly "controls 5/5, item 7 controls 2/2 and isle controls 3/3". The Report isles match ISLES_EXPECTED.
  - C125 Rows reads "cardClips=[Knight=Class_Knight_Card]". C125 Cards reads "knightClip=Class_Knight_Card clipControl=Class_Knight/true".
  - C70 still reads clips=76/76.
- **S67-1, judged:**
  - Bots do die when hit after a natural respawn. Only a lethal hit in the same frame the bot's character is created leaves it alive at -900 health forever: no death, no respawn.
  - A real player cannot reach this today (ISSUES #1). I wrote a candidate fix for bots only and tested its logic on clones. It is no risk to player characters.
- **New game-code finding (#2, MEDIUM).** Every freshly spawned bot is simulated by the nearest player's client for 2-4 frames, at most one brain tick (0.2 s).
  - The cause: the spawn's weld runs after Bot.LoadCharacter has set server ownership, which puts the rig back on automatic ownership.
  - This probably applies to live v53 too, which I have not checked. I flag it for Aiden.
- **Two check failures were caused by the test procedure, not by the game.** Both passed on a rerun done the documented way (ISSUES #3, #4):
  - C53 failed in session 2 only because the Training panel's chest icon stays live after a Training visit. It passed in a fresh session.
  - t125Match first ran on Studio's solo queue match, which has 0 bots. It passed on the harness fallback.
- **real-checks #4 explained.** The Bed Wars ShopPrompt only shows while it is on screen. With the view turned to the shopkeeper, a real E opened the shop. Window focus was not the cause.
- **Sessions.** I ran 3 play sessions. Before each one, no game process was running and there was no foreign DevPlayLock (Riot Client and Steam launchers were open, no game).
  - Rendering stopped once, for under a minute, around 03:59Z (user idle about 1000 s). It recovered by itself. I reran every frame-dependent mark from that stretch afterwards.
- **End state.**
  - Studio is in Edit. There is no lock, no VoxelTest or Workspace attribute (WorldBaseline and C114Edit cleared), no _ScripterVerify and no probe. The place has 127 scripts.
  - Every Source I checked is byte-identical to the start: ArenaDecor, MetaConfig, ClassGear, AnimationDataCard, AnimationPlayer, MetaUI, CutsceneProbe, Theme, CombatService, MatchService, and the Arena, Gear, Bot, Meta and World harnesses.
  - Nothing was saved, published or committed.

CHECKS
| Check | Result | Evidence |
|---|---|---|
| Step 0 (Edit) | READ | StreamingEnabled true, Target 1024, Min 64, Opportunistic, Gravity 196.20 |
| C124 Sets | PROVEN | "PASS 7 modes, fails [], controls 5/5, item 7 controls 2/2 and isle controls 3/3 with one issue each". Isles BW 8/36, SW 16/68, Duels 7/28, TNT 14/54, Spleef 14/54, MM 0/0, Training 7/28. Each control gives exactly 1 issue: (f) "Isle_Grass_2: corner 170.500, -21.000, 169.500 is off the cell lines"; (g) "Team1.BlockIsle_IsleL.Isle_Grass_2: 0 faces, wants one Texture named TopFace"; a-e, h, i and j as in the proof run |
| C124 Dressed | PROVEN | 16 starts, all 10 required starts Full = Admit. BW at 1/2/3/4 teams: live 3143/3531/3919/4307. SW 2959, Duels 3152 (pair 4173), TNT 4469, Spleef 3204, MM 3853, Training 2546. Training was entered by a real E at the gate and left by a real L. The ceiling-0 control left no Decor ("budget") |
| C124 Clear | PROVEN | Probes MM and BW failed as they must, and so did the Slab control. Duels slab offset 0.000 on 3 starts. BW Undersides in build: 24/16/12/20, max half 1.39 |
| C124 Inert | PROVEN | BW: 12 rays and boxes (2 isle boxes), 0 decor hits; Wool on Flowers_Asters (4,-27) placed and broken through Request, flower unchanged. MM: 12, 0 hits. The CanQuery control was found |
| C124 PathSame | PROVEN | A and B both 33 waypoints, worst 0.000; the door gives 34 |
| C124 BedOut | PROVEN | React-off control: no change. Bot broke Red's bed: cloths 2/2 hidden, pane 1/1 dimmed, flag set, Blue unchanged |
| C124 Budget | PROVEN | Pure cases 5/5; control 4843 gives none; real starts give none:budget, none:count and Full = Admit; Training at max 0 gives none:count |
| C124 Shed | PROVEN | Shed off: 0 shed. At ceiling 3632: [AlwaysExtra] shed, Core 0, live 3629. At 0: 6/6 groups shed, live 3537 = fresh |
| C124 Close | PROVEN | Decor 0, dressed 0, live 1970 = fresh, sets unchanged; the stray-Decor control failed |
| C124 (whole) | PROVEN | ArenaMarks 9; `check C124` pass; t124End left no C124Scratch. Max dress cost 8.55 ms |
| C125 Rows | PROVEN | "pieces=23 standIns=0 final=true copied=23 indexAll=44 cardClips=[Knight=Class_Knight_Card] control=[no template Gear_Knight_Shield] failed=[]" |
| C125 Mannequins | PROVEN | "mannequins=8 pieces=23 controlFailed=true". Knight wears ShoulderR+ForearmL, Tank wears both shoulders and ForearmL |
| C125 Cards | PROVEN | Opened with a real E at Bay_Knight. "cards=8 worstMs=0.304 controlFailed=true knightClip=Class_Knight_Card clipControl=Class_Knight/true locker=0 closedRigs=0". Every other card plays Class_<Id>. Low-end portraits are on atlas 131432723560294 |
| C125 Trial / Hat | PROVEN | "lives=8 hat=true controlFailed=true back=Miner"; "combos=40 controlFailed=true"; Beanie "pivot off 0.0000 gear 0"; "Miner head=Gear_Miner_HardHat diff=[]". Real T, then Tab_Class, then Set_Miner clicks |
| C125 FirstPerson | PROVEN | Rendering at 26 fps; Knight first-person LTM 1/1, third-person 0, view-model gear 0. The first VIEW click right after the Set_Knight respawn did not register; the second one did |
| C125 Redress / Hub | PROVEN | "live=0 mannequin=0 controlFailed=true/true"; "hubSpawns=4 equip=true returned=true outside=0" |
| C125 Match | PROVEN on the rerun | The first run, on a real statue queue, got Studio's solo Bed Wars (0 bots), so the control could not run: "failed=[control passed]" (ISSUES #3). The architecture's fallback (harness BW, 1 bot, meta) gave "bots=1 respawned=true duelsGear=0 workspaceParts=3639 gearParts=26 controlFailed=true" |
| C125 (whole) | PROVEN | GearMarks 9; `check C125` pass; t125End ok |
| C126 | PROVEN | "control Kills 3->4->4 named=1 flex=true \| secret Kills 4->4->5 changed=[] named=0 notices=0 flex=false \| failed=[]" (+2 lifetime Kills on the Studio profile) |
| C08 / C09 | PROVEN | "bed breaks rejected los=1 bedAlive=true"; "wool breaks ok=2 bedDestroyed=1 bedAlive=false bedsBroken=1" |
| C10 | PROVEN on the second start | "wool buys=3 places=34 bedsDestroyed=1", about 40 s into match 23. The first start (match 22) had an idle bot (ISSUES #6) |
| C12 / C13 / C14 / C15 | PROVEN | "snow breaks=3 player void deaths=1 winners=1"; "@3 gold pickups=1"; "@2 ok shots=1 @1 killed by @2=1 headline=The murderer has been stopped! winCounted[player]=false"; "player killed by @1=1 @2 killed by @1=1 winners=1" |
| C19 / C21 / C34 / C40 | PROVEN | "activeBots=0 workspaceBots=0 serverStorage=[RigTemplate] harnessArenasLeft=0"; "migrate cases failed=[] of 5"; "map parts=1836 spawn dot=1.00 town failed=[]"; "schema=3 hatHeight=0.95 indexAll=44 failed=[]" |
| C52 | PROVEN | "keys=131 mesh=80 cube=16 head=20 rig=8 atlas=7 v3Live=0 v4Only=31 onAtlas=31 noCell=[] missing=[]" |
| C53 (all three halves) | PROVEN (session 3) | Session 2 failed every panel on "left icons" (liveAfter 1: TrainingHud's Give_Chest icon, ISSUES #4). Session 3, with panels run first in the hub: liveAfter 0 everywhere. Hotbar filled 2, changed. Shop opened by a real E once the shopkeeper was on screen: 6 cells mounted, peakLive 11, 0 loop frames. `check C53` failed=[] |
| C56 | PROVEN | Client half "count 40 version 2ef813e2e35a"; check "clips=40 data=2ef813e2e35a hits=4 smallestGap=0.466". The card clip is not counted in the pack |
| C59 | PROVEN | Player on the -x side (needed 4 starts). "overhang=0.24 guardFrames=25 jump=4.36 slide=2.57 back=3.09 knock=1.01/1.01 pushed=3.00 control=3.00 class=16.0 failed=[]" |
| C60 | PROVEN | "combos=315 worstMove=0.0000 worstLean=0.03 oldFails=270 live=0.011 liveOld=0.253 failed=[]" |
| C62 | PROVEN | "parts=2 item=IronSword followed=GoldenApple bodyHidden=50/50 shownBody=[] ms=0.064" (with C62Cutscene and C62Death) |
| C66 | PROVEN | "applied=8 saved=Builder unowned=Forager refused=true failed=[]" (tRun class in Training, then a real L, then Class_Equip("Forager") fired by TrainingProbe) |
| C70 | PROVEN | "items=37 classes=8 clips=76/76 sounds=98/98 unloaded=1 hud="Training" failed=[]" |
| C115 | PROVEN | "157 saved items, 157 live; 16 of 16 listed zones dressed; undressed as saved: HubWaypoints; the Hides hid 14 parts". Controls clean. Baseline from tools/checks/edit-baseline.luau in Edit (43,602 chars, hidden 14, checkLayout ok) |
| C117 | PROVEN | Sources {Fire 5, Fog 0, Flies 0, Banners 20, Point 16} (counted in Edit from MapTown; wPoints 16): 5 tagged, 5 AmbFire. FogPick: town by day, none picked. Forge door: hub 10 emitters (130.1 particles), lowEnd 10 (65.0), off 0, back 10. Leaves 2. Wobble 1.5 peaks a second, 8%. Fire loop 1 inside the forge. Vault points: 16/16 hub (115.2), 0 lowEnd, 0 off, 16 back |
| C118 | PROVEN | Server 1836 parts, aim 3500. Client in the Vault, chests Idle: Heartbeat 0.60 / 0.45 paused / 0.57 ms; Lighting 0.069 ms, WorldFx 0.046 ms, Showpieces 0.060 ms; 0 paused; frames 38.9 ms |
| C123 | PROVEN | VaultMarks 7 of 7; "hidden 14 parts, HubDress 14, wanted 14 (baseline); controls failed: Hidden 1, Placed 1; client marks passed: Answer,FX,Idle,Near,Rest". Near 0.31 s; policy off 0.54 s, back on 0.31 s. Answer from two real E presses: Wood 14.90° at 0.180 s, Gem 14.93° at 0.218 s, delay 0.080 s, 22 puffs, the sound once. CratesPanel closed with one real click |
| Console | PROVEN | All 3 sessions, server and client LogService: 0 lines with "[ArenaDecor]", "[ClassGear]", "card clip" or "AnimationPlayer". The only non-output lines were my own chunk's error in session 1 ("SignalBehavior is not a valid member of Workspace") |
| S67-1 repro | JUDGED | See ISSUES #1 |
| C114 | NOT RUN | It needs the Theme flip, which is Aiden's call. Command, if he allows it: client `CutsceneProbe.Run:Invoke("C114Gear")`, then `call:Invoke("clientEvidence", { id = "C114Gear", json = <string> })`, then `call:Invoke("c114Gear", {})` |

MEASURED (not asserted)
- Bed Wars, 4 teams, 6 bots: 4,518 Workspace parts 3 s after the start. Client GraphicsTexture 113.4 MB, FrameTime 38.7 ms, SceneTriangleCount 27,532.
- Sky Wars + Duels pair: 4,261 parts, 116.6 MB, 38.9 ms, 10,006 triangles (view toward +X).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- None. No test code needed changing. Sources at the end equal those at the start:
  - ArenaHarness 74135/3836112311
  - GearHarness 49098/2857911236
  - BotHarness 47787/3825552491
  - MetaHarness 132840/3799249890
  - WorldHarness 85327/4122232138
  - CutsceneProbe 67056/1385871515

REMOTES:
- None touched. Transports I used, all real paths:
  - real E at the Training gate, Bay_Knight, ModeStatue_BedWars, the Bed Wars ShopPrompt and the Vault Chests prompt;
  - real L to leave; real T and clicks on Tab_Class, Set_Miner, Set_Knight and ToggleView;
  - real clicks on CloseButton (CratesPanel and ItemShop);
  - TrainingProbe Fire Class_Equip("Forager").
- One camera transport: the client camera was turned once toward the shopkeeper (cam.CFrame set once, as a player turning the view; the Custom camera kept it). Without it the ShopPrompt never shows.

INTERFACE CONTRACT:
- Test only: ArenaMarks, GearMarks and VaultMarks during play. No game attribute or Config key was changed.

INSTANCES CREATED:
- None persist. Temporary ones, each removed and proven gone in the final Edit read:
  - Play: _ScripterVerify_OwnerProbe (RigTemplate clones, destroyed in each chunk) and the harness arenas.
  - Edit: ServerStorage._ScripterVerify (the baseline holder, destroyed in its own chunk); the VoxelTest attributes WorldBaseline and C114Edit (cleared); my two DevPlayLock values (cleared).

ASSETS USED:
- None new.

SCHEMA MODULE: N/A (no profile shape change; C126 added 2 lifetime Kills to the Studio test profile; t125End restored the Head slot; the Beanie stays owned, as C40 does)

FIXES APPLIED:
- N/A (verification run)

VERIFICATION:
- [x] Every script read back: none written. Final hashes listed above; 127 scripts
- [x] Remote cross-reference: no remote touched (R1 N/A)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1 (untouched)
- [x] Every handler: none touched (E5, R3)
- [x] DataStore: none touched (E4); SCHEMA_VERSION = 3
- [x] No magic numbers outside Balance: the proposed fixes use a new Config row (Combat.StuckDeathSeconds); no loadstring (E3); no permission flag (E2)
- [x] Instances proved gone in the final Edit read (no lock, VoxelTest attributes [], Workspace attributes [], no probe)
- [x] Console clean of game-code warnings (LogService, 3 sessions)

ISSUES:
#1 [LOW]: S67-1, a lethal hit in a bot's creation frame leaves it alive forever. A real player cannot reach it today
Location: engine Humanoid; reached through ServerScriptService.Server.Services.CombatService.Damage (`humanoid:TakeDamage(dealt)`)
Expected: Died and HandleDeath on any lethal hit.   Actual:
- Bed Wars, 1 idle bot. Natural deaths (Health 0 on a settled bot), then natural respawns (5 s).
- TakeDamage(1000), the same engine call as Damage with ignoreArmor, at 1 heartbeat (0.037 s) and 3 heartbeats (0.116 s) after the rig appears: Died fires every time. The harness logged 4 damage deaths and the bot respawned.
- The same hit in the frame the rig is created (deferred from ChildAdded, 0 physics steps), 3 times: Health -900, state Running or FallingDown, no Died, no respawn within 12 s.
- The stuck bot stays owned by the player's client indefinitely. Claiming server ownership before that hit still leaves it stuck, so ownership is not the cause.
- ChangeState(Dead) alone does not free it. Claiming ownership and then calling ChangeState(Dead) does.
- A 0.25 s delayed guard fired Died at 0.309 s. Three settled lethal hits died in 2 heartbeats (0.016-0.039 s), so the guard would never act on a normal death.
Impact:
- None today. A player's hit is a remote aimed at a rig the client has already received, so it can never land in the creation frame. Once the rig exists, lethal hits kill, even while the client owns the rig.
- No one-hit kill exists in a mode with respawns: melee tops out at 35 against 100 HP with 0.45 s HitInvulnerability, and the bow (100/1000) exists only in Murder Mystery, where nobody respawns.
- There is no spawn protection. Only server-side damage in the spawn frame reaches this: the harness, or a future hazard or explosion at a spawn.
- If it ever happens, the bot counts as alive forever (ps.Alive), so a Bed Wars team with a broken bed cannot be eliminated.
Fix: luau-scripter, optional and low priority. This is the candidate code; I tested its logic on clones but did not apply it. It is bots only, because a server SetNetworkOwner(nil) on a player's character would take over that player's physics, and server ChangeState on a client-owned humanoid does nothing. Player characters are never touched by it.
In `ReplicatedStorage.Shared.Config`, the `Combat = {` table, add:
```lua
		StuckDeathSeconds = 0.25, -- a bot still alive at <= 0 health this long after a hit is put to Dead (S67-1)
```
In CombatService.Damage, replace
```lua
	humanoid:TakeDamage(dealt)
	MatchEvents.Fire("Damage", {
```
with
```lua
	humanoid:TakeDamage(dealt)
	if humanoid.Health <= 0 and Participant.IsBot(victim) then
		-- A Humanoid brought to 0 in the frame it is made never reaches Dead by itself (S67-1). A normal death is
		-- Dead within two frames, so this only ever acts on that case. Bots only: a player's humanoid is theirs.
		task.delay(Config.Combat.StuckDeathSeconds, function()
			if
				humanoid.Parent ~= nil
				and humanoid.Health <= 0
				and humanoid:GetState() ~= Enum.HumanoidStateType.Dead
			then
				local root = humanoid.RootPart
				if root and not root.Anchored then
					pcall(function()
						root:SetNetworkOwner(nil)
					end)
				end
				humanoid:ChangeState(Enum.HumanoidStateType.Dead)
			end
		end)
	end
	MatchEvents.Fire("Damage", {
```

#2 [MEDIUM]: A freshly spawned bot is simulated by the nearest player's client until the next brain tick
Location: ServerScriptService.Server.Bots.Bot.LoadCharacter (`root:SetNetworkOwner(nil)`); Services.MatchService Match.SpawnPlayer (InventoryService.RefreshHeld welds HeldItem; CosmeticService.Dress); BotService.tickBot re-claims every TickInterval (0.2 s)
Expected: "no client may ever simulate a bot".   Actual:
- Respawns: in 3 of 4 the bot root was owned by the player for 2-4 frames (0.08-0.15 s), with ownership back on automatic, until the next tick. The player was 180 studs away.
- Probe on a RigTemplate clone: claim, then a weld in the same frame, ends on automatic ownership and goes to the player's client the next frame. Weld then claim, or claim, weld and claim again, stays on the server.
- A settled auto bot over 20 s with 10 held-item rebuilds: 0 client-owned frames. So the window is only at spawn, which includes match start.
Impact: during that window, an exploit client near a spawning bot can move or fling it, for example into the void at a Duels or Sky Wars start. The economic value is small. It is likely on live v53, since bots and held items do not depend on Polish; I did not check the live build.
Fix: luau-scripter. In Match.SpawnPlayer (MatchService), replace
```lua
	CosmeticService.Dress(
		player,
		character,
		if team and not self.Mode.HideTeams then team.Color else nil
	)
	MatchEvents.Fire("Spawned", { match = self, participant = player })
```
with
```lua
	CosmeticService.Dress(
		player,
		character,
		if team and not self.Mode.HideTeams then team.Color else nil
	)
	if Participant.IsBot(player) then
		-- The held item's and the cosmetics' welds land in the rig's first frame and put the assembly back on
		-- automatic ownership (Bot.LoadCharacter's claim does not survive them): claim it after the last weld.
		local root = Participant.Root(player)
		if root then
			pcall(function()
				root:SetNetworkOwner(nil)
			end)
		end
	end
	MatchEvents.Fire("Spawned", { match = self, participant = player })
```
The order this relies on was proven on probes. The change itself is untested. To prove it, sample root:GetNetworkOwner() every Heartbeat for 45 frames after each of 4 respawns and expect 0 client frames.

#3 [LOW, test]: t125Match judges a botless queue match
Location: ServerStorage.VoxelTest.GearHarness handlers.t125Match
Expected: the fallback start whenever its control cannot run.   Actual: Studio's queue started a solo Bed Wars (0 bots), and the mark read "failed=[control passed]". The transport label also reads "queue" for a harness-started match.
Impact: test only. It is a false fail, and the transport label is wrong.
Fix: luau-scripter (test code). Replace
```lua
	local match = MatchService.GetMatch(p)
	local transport = "queue"
	if not match or match.Mode.Id ~= "BedWars" then
```
with
```lua
	local match = MatchService.GetMatch(p)
	local transport = if match and match.Source == "harness" then "harness Bed Wars" else "queue"
	local hasBot = false
	for _, member in if match then match.Players else {} do
		if Participant.IsBot(member) then
			hasBot = true
			break
		end
	end
	if not match or match.Mode.Id ~= "BedWars" or not hasBot then
```

#4 [LOW, test]: C53's panel half counts live icons absolutely, so it fails after any Training visit
Location: StarterPlayer...Controllers.CutsceneProbe runC53; ServerStorage.VoxelTest.MetaHarness CHECKS.C53
Expected: each panel leaves nothing of its own.   Actual: after Training, liveAfter is 1 on every panel (PlayerGui.TrainingHud.Panel.Body.Page_Items.Give_Chest.Icon.Icon3D). In a fresh session it is 0 everywhere.
Fix: luau-scripter (test code).
In runC53, before `tools.Open(name)` add:
```lua
		local before = Icon3D.Debug()
		local rigsBefore = previewRigCount()
```
In the panels[name] row add:
```lua
			liveBefore = before.live,
			animatingBefore = before.animating,
			rigsBefore = rigsBefore,
```
In CHECKS.C53, replace `if row.liveAfter ~= 0 or row.animatingAfter ~= 0 or row.rigsAfter ~= 0 then` with:
```lua
		if
			row.liveAfter > (row.liveBefore or 0)
			or row.animatingAfter > (row.animatingBefore or 0)
			or row.rigsAfter > (row.rigsBefore or 0)
		then
```
Until then: run C53's panels before entering Training.

#5 [LOW, observation]: TrainingPanel's chest icon stays live after Training
Location: Controllers.TrainingPanel (`Icon3D.Mount(icon, iconKey, STILL_ICON)` for CHEST_ICON; never released)
Actual: one still (not animating) Icon3D stays live in the hidden TrainingHud for the rest of the session.
Impact: one ViewportFrame of memory, nothing per frame.
Fix: ui-designer or luau-scripter's call. Accept it, or call Icon3D.Release on panel close.

#6 [LOW, unverified]: a harness auto bot did nothing in match 22
Actual: the start ran inside a chunk whose MCP call timed out. Its bot stayed at spawn for 110 s or more: Iron 0, no actions. A scripted Approach still moved it. A fresh start (match 23) worked at once.
Impact: likely a harness artifact of the timed-out call.
Fix: none. Watch for it.

#7 [LOW, explanation of real-checks #4]: the ShopPrompt shows only on screen
Actual: with the shopkeeper behind the camera, PromptShown never fired, even after toggling Enabled. With it on screen, it showed at once and a real E opened ItemShop. The Vault prompt was on screen in the earlier runs.
Fix: Game Master. Face the shopkeeper in C53Shop.

WAITING ON AIDEN:
- live_publish: ISSUES #2 (bots client-owned for up to 0.2 s at each spawn) is probably on live v53. It is not confirmed against the live build, and its exploit value is low (a nearby exploit client could fling a bot at a match start or respawn). Should it ship ahead of the slice, or with it?
- Carried: C114, the Polish-off boot, stays NOT RUN (studio_ui, the Theme flip).

TOTAL: 0 scripts, 0 lines changed; 2 proposed game-code fixes (#1 optional, #2 recommended) and 2 test-code fixes (#3, #4)
READY FOR REVIEW