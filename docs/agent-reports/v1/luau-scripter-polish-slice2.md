=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, slice 2
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-slice2.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md; plan C:/Users/aiden/.claude/plans/floofy-wobbling-hamming.md
Mode: E cross-cutting
Task: build the Training arena in Studio behind Theme.Polish.Enabled and prove it in play.

SUMMARY:
The Training arena is built and works end to end with real input. I walked to the gate, pressed E, opened the panel with real clicks, gave myself an Iron Sword, hit the Iron Dummy three times, read the meter ("Total 54.0, DPS 31.6, Time 1.7s") and left with a real L.
On the final build, one session passed 33 checks with 0 failed: C63-C70 plus the regression set. C59 passed on its second try (see EVIDENCE). Every new check except C70 was seen failing under a control. C70's control was weaker: hand-written evidence (see CONTROLS).
Nothing saves from inside Training: 0 profile operations and a deep compare showed no change across the economy and class drives. The same drive with NoRewards forced off wrote 10 changes.
A real phone, a real second player, heard sound and feel are not proven (see UNPROVEN). The full check run was not done: the C01-C62 list here is a subset.
Nothing is saved, published or committed. Studio is in Edit, console clean. Studio and my scratch tree hold the same 93 scripts, combined djb2 920317874 at the last check; no script has changed since. I did not touch the repo mirror, as told.

SCRIPTS CREATED:
- ServerScriptService.Server.Modes.Training (ModuleScript, 556 lines) — the mode: arena build, spawning, keepers, generators, bed, chest, dummies, fighter, damage rules, Tick timers, Cleanup
- ServerScriptService.Server.Services.TrainingService (ModuleScript, 398 lines) — the five handlers, StartArena, the gate, the DPS meter
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingPanel (ModuleScript, 556 lines) — HUD button, panel tabs, meter, Studio-only clip viewer and sound board
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe (ModuleScript, 448 lines) — client half of the checks; Init asserts Config.IsStudio
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 1631 lines) — C63-C70, controls (tPatch), budget tools

SCRIPTS MODIFIED:
Before counts are from the repo's src-mirror, last commit. All are additions behind Polish or small guards; each is byte-compared by the hash proof above. "Surgical" throughout.
- ReplicatedStorage.Shared.Config (ModuleScript, 982 -> 1143) — Config.Training block [surgical]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1522 -> 1528) — Gaps rows, ResourceModes.Training, RespawnTitles.Training [surgical]
- ReplicatedStorage.Shared.Net (ModuleScript, 107 -> 125) — six Training remotes, only with Polish on [surgical]
- ServerScriptService.Server.Main (Script, 179 -> 182) — TrainingService.Init behind Polish [surgical]
- ServerScriptService.Server.Bots.Bot (ModuleScript, 132 -> 134) — Training field [surgical]
- ServerScriptService.Server.Services.BotService (ModuleScript, 510 -> 546) — AcquireTraining, a pool outside MaxBotsPerServer; ActiveCount and Acquire use pooledCount [surgical]
- ServerScriptService.Server.Services.MatchService (ModuleScript, 950 -> 953) — NoRewards guards: AddKill's OnStat, Match.End `counted`, the onMatchEnded call, bots-joining notices [surgical]
- ServerScriptService.Server.Services.RewardService (ModuleScript, 252 -> 253) — MatchHasMeta false for NoRewards [surgical]
- ServerScriptService.Server.Services.LoadoutService (ModuleScript, 126 -> 163) — kitOf with the Trial overlay; modeOf, ClassOf, UpgradeLevel, ApplyStartFor [surgical]
- ServerScriptService.Server.Services.ShopService (ModuleScript, 255 -> 260) — CreateKiosk takes an optional catalog [surgical]
- ServerScriptService.Server.Services.MatchEvents (ModuleScript, 52 -> 57) — Count [surgical]
- ServerScriptService.Server.Modes.BedWars (ModuleScript, 555 -> 559) — exports AddGenerator, TickGenerators [surgical]
- ServerScriptService.Server.Modes.SkyWars (ModuleScript, 255 -> 257) — exports AddChest [surgical]
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 95 -> 103) — trainingModal and TrainingPanel behind Polish [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer (ModuleScript, 1449 -> 1478) — DebugViewClip, Studio only [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.ItemShop (ModuleScript, 226 -> 230) — Cost 0 shows FREE [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 1701 -> 1703) — no MatchFound or QueueFound for Training [surgical]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4063 -> 4069) — calls TrainingHarness.Init behind Polish; well under the 200,000-character write limit [surgical]
Not touched: AnimationData, Theme (it was flipped for the forced-off session and restored: 38,917 bytes, djb2 1238342141), combat numbers in any existing row.

REMOTES:
- Training_Enter (RemoteEvent, client->server, payload: none) fired by Controllers.TrainingPanel from the gate's ProximityPrompt.PromptTriggered, handled by Services.TrainingService.Enter
- Training_Give (RemoteEvent, client->server, payload: itemId string) fired by Controllers.TrainingPanel Items tab, handled by TrainingService.Give
- Training_SetClass (RemoteEvent, client->server, payload: classId string) fired by Controllers.TrainingPanel Class tab, handled by TrainingService.SetClass
- Training_ResetDummies (RemoteEvent, client->server, payload: none) fired by Controllers.TrainingPanel Dummies tab, handled by TrainingService.ResetDummies
- Training_SetAttacker (RemoteEvent, client->server, payload: on boolean) fired by Controllers.TrainingPanel Dummies tab, handled by TrainingService.SetAttacker
- Training_Stats (RemoteEvent, server->client, payload: total number, dps number, seconds number) fired by TrainingService's meter to the arena's owner only, read by Controllers.TrainingPanel

HANDLER AUDIT (written by hand: Foreman's remote-audit cannot see Net.Get("X").OnServerEvent, buglist #21, so it reads handlers=0):
Each handler's first statement is RateLimiter.Allow with its own Gaps row: Enter 1 s, Give .15 s, SetClass .75 s, ResetDummies 1 s, SetAttacker .5 s. I grepped who fires each: only TrainingPanel and, in Studio, TrainingProbe. None fires from a purchase handler.
- Enter: Allow; player still parented; not already starting; not in a match; not queued (notice Queued); root and humanoid exist; distance to the gate within PromptRange 16 + slack 4; arena cap 4 (notice Full); starting flag held across a pcall'd StartArena (notice Failed). No client values read. The position comes from the server's own character.
- Give: Allow; itemId passes IsId; Items row exists and is a table (BreakTime in that table is a function, so a bare index would have passed); ownMatch (Mode is Training, Playing, he is the Owner); alive; CanFit (notice HotbarFull). The amount is the row's MaxStack, never the client's. The client sends only an id. It selects the item.
- SetClass: Allow; IsId; Classes Rows[id] exists; ownMatch; alive. It writes match.Data.Trial and never the profile. Ownership is deliberately not required, in this match only.
- ResetDummies: Allow; ownMatch. Reads no arguments.
- SetAttacker: Allow; typeof boolean; ownMatch.
- Training_Stats: Participant.FireClient to the Owner only. There is no FireAllClients in TrainingService (grep clean).
- Every other refusal is silent. Only Queued, Full, Failed and HotbarFull speak, and those are honest player states, not error detail.
- New client values reach no ProcessReceipt, no store and no profile. There are no MarketplaceService calls, purchase prompts, TextBox, InvokeClient or DataStore calls in the five new files (grep clean).

INTERFACE CONTRACT:
- Attributes: TrainingClass (string) and TrainingAttacker (boolean) on the Player, set by Modes.Training, read by Controllers.TrainingPanel
- Config keys: Config.Training.ModeId, ClassAttribute, AttackerAttribute, MaxArenas = 4, Resources = 999, ResourceFloor = 64, MaxDummies = 20, DummyRespawn = 3, PlayerRespawn = 2, TitleSeconds = 2, BedRespawn = 5, ChestRefill = 8, DummyHomeDistance = 2.5, LoadoutMode, StartItem = WoodSword, AttackerItem = StoneSword, AttackerName = "Fighter Bot", UpgradeCurrency = Iron, DpsIdleSeconds = 6, DpsMinSeconds = 1, Tiers, Arena (Spawn (0,0,0), AttackerCell (0,0,-2)), Gate (Position (32,201.5,-45), Facing (0,0,1), PillarOffset 2, SignSize (18,5,0.6), PromptRange 16, PromptRangeSlack 4), Copy, Panel. MetaConfig: Gaps rows, ResourceModes.Training, RespawnTitles.Training.
- Authority: the server owns arena creation, seat count, range, item amounts, class and upgrade overlays (match.Data.Trial), damage, resources, respawn timers, and the meter. The client sends intent or an id only.
- Mode.NoRewards: read by MatchService and RewardService. Mode.MeleeDamage: Knife uses Murder Mystery's KnifeDamage.

INSTANCES CREATED: (all made at run time with Polish on; nothing was placed in the saved tree except the five scripts above)
- ReplicatedStorage.Remotes.Training_* (6 RemoteEvents) — the remotes above
- Workspace.Map.TrainingYard.TrainingGate (Model, 15 parts) — the entry gate with its ProximityPrompt; built by TrainingService.Init
- Workspace.Arenas.Arena<n>_Training (Folder) — one per live Training match, removed on leave
- PlayerGui.TrainingHud (ScreenGui) with OpenButton, DpsMeter, Panel — Training only, built through UIKit

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau
SCHEMA_VERSION 3; shape unchanged, hash ac396a5502ad4479 from the scratch gate.

FIXES APPLIED:
- N/A

EVIDENCE (final build, one session, ChecksPassed 33, ChecksFailed 0):
New checks
- C63 entry and refusals: enter=true queued=1 range=1 match=1 full=1, banner "Training is full. Try again soon.", burst 26->90, Give refused at rate=2
- C64 economy and no leak: [L] 16.6 s steps=19 ops=0 changes=0; end of match 16.1 s steps=12 ops=0 changes=0, Source "training", winCounted=false
- C65 items: items=37 eat=2 hit=5 mine+hit=6 place=23 shoot=1
- C66 class trial: applied=8 saved=Knight unowned=Forager refused=true outside Training
- C67 dummies: none=30 chain=22.5 iron=18 diamond=13.5 respawn=3.11 fighter=true seats=16 dummies=5
- C68 meter: total=67.5 events=67.5 dps=66.7 time=1.01 hits=3 seen=24, label "Total 67.5"
- C69 clean exit: arenas=0 bots=0 parts 2161->2161 blocks=0 hotbar=0
- C70 panel: items=37 classes=8 clips=76/76 sounds=31/31 unloaded=0, hud "Training" rows Class/Dummies/Fighter/Bed
Regression
- C02: attacks=1, dealt 18=1
- C03: deaths=1 winners=1 winCounted=false wins 0->0 kills 0->0
- C07: chestsOpened=1 slots=5 promptEnabled=false
- C08: los=1 bedAlive=true
- C09: wool ok=2 bedDestroyed=1 bedsBroken=1
- C10: wool buys=3 places=34 bedsDestroyed=1
- C17: 9/0
- C18: botPlayers=0 skippedBotFires=399
- C19: activeBots=0 harnessArenasLeft=0
- C23: reward gold=276 computed=276 hubGoldRise=276 botGoldRise=63/63 banked 2->1 (non-vacuous: waited 11.5 s before attacking)
- C41: near=ok far=reach wall=los hitboxPlace=ok bodyPlace=occupied
- C42: flinch=HitFlinch data=2ef813e2e35a
- C50: samples=440 times=10
- C51: exits=8 fallback2D=true
- C52: v3Live=0 v4Only=31 onAtlas=31 noCell=[]
- C53: limit=6; hotbar filled=2 changed=true; shop open mounted=6
- C54: 4.30
- C55: items=37
- C56: clips=40 hits=4 gap .466
- C57: frames=4 lines=9
- C58: sword/pick/axe/bare/bot/spam=3 each
- C59: overhang=.06 heldDrop=0 guardFrames=25 jump=4.36 slide=2.59 back=3.06 knock=1.01/.93 pushed=3.00 control=3.00 class=15.0
- C60: combos=315 worstMove=0 worstLean=.03 oldFails=270 live=.011 liveOld=.253
- C61: peak=39.4 samples=617 control=91.4 answer=32.9 oldAnswer=72.5
- C62: parts=2 bodyHidden=50/50
Passed only on a retry
- C59, tries=2. First run: "bot sprinting Idle want Sprint". The harness walks the bot +30 x, and with the player spawned on the +x side the bot hits the barrier within about .75 s. A partial redo failed because the check needs its stage. A full redo with the player on the -x side passed. This is a harness weakness (issue #10), not a build fault.
- Before the final build, C67 failed "came back in 2.64" in an earlier session. That was my timing; the harness now times from the death event. It passed first time in the final session.
Not run on this build: C01, C04-C06, C11-C16, C20-C22, C24-C40, C43-C49. The 70/0 full total has not been read.

CONTROLS (each one fails when the thing it guards is broken):
- C63, patch queue+cap+rate: enter=true queued=0 full=0, banner "Training could not start. Try again." (the dummy pool ceiling caught it), burst 26->218; failures: entered while queued, no queued message, rate limit did not hold, rate limit refused nothing, cap refused nothing, no full message.
- C64, NoRewards forced off: phase 1 by [L] stayed changes=0, because a quitter is never paid. Phase 2, ended with him as winner (MinRealOpponents 0, KillsOnBots true): winCounted=true, ops=3, 10 changes: BestStreak 0->1, WinBonus.Banked 2->1, Kills 0->1, HubGold 37190->37666, Matches 21->22, Wins 0->1, CurrentStreak 0->1, Season.BestStreak 0->1, Xp 617->766, Daily.BotGold 39->46. Restored after.
- C65, nobuild: all 23 blocks "place nobuild".
- C66, Applies false: applied=0, e.g. "Medic: health 100 want 120, no GoldenApple", "Tank: health 100 want 125, speed 16 want 14".
- C67, reset no-op: "RESET left a hurt dummy". Armor Diamond=0: "Diamond dealt 30.0 lost 30.0 want 13.5".
- C68, unrecorded hit: meter 77.50 vs events 67.50, stats seen 25 for 3 hits.
- C69, OnLeave no-op: arenas=1 bots=5 parts 2161->2777 blocks=549.
- C70: failed with hand-written hub evidence (enabled false, zero counts). That evidence was typed by me, not produced by breaking the panel. The real hub read showed enabled=false.

REAL INPUT (final build):
- character_navigation to the gate, real E entered. Real clicks: OpenButton, Tab_Items, Give_IronSword, CloseButton. Walked to (7.5,105,1497), three real LMB clicks on the Iron Dummy: meter "Total 54.0, DPS 31.6, Time 1.7s" (18 each). Real L left. Real E at the Upgrades keeper showed the FREE rows.
- My first Give click landed on a hidden page: the panel remembered the Sounds tab from C70 (issue #5).
- Real leave by p:Kick inside Training: players=0, 1.5 s later blocks=0 arenas=0 bots=0 identities=1 matches=0 trainingArenas=0 workspaceParts=2151.
- Full hotbar on screen, last session: Give refused "full", Line1 of MatchHud.KillFeed read "Your hotbar is full!" visible=true, seen in hotbar-full.jpg.

FORCED-OFF SESSION (POLISH_ENABLED set false, then restored):
No Training or Stance remotes, no gate, no TrainingHud, no probe Run, no StanceHint; tRun "unknown command", C63 "unknown check". C41 pass. C42 pass (flinch=Stumble_Back). C56 pass (clips=34 hits=3 gap .505). Console clean. Theme restored: 38,917 bytes, djb2 1238342141. POLISH_ENABLED = IS_STUDIO, so all of this stays off in a live server.

MEASURED:
- Gate 15 parts. Own arena 575-576 parts (blocks 549-550, props 26), dummies 32 parts (8 each), fighter 8 more.
- Hub workspace 2161, in arena about 2778. Map 2050 with the gate.
- AnimationPlayer ms: own arena 0.196 (3 visible). 4 arenas with the other dummies gathered in view (moved 12, visible 12): .262, .316, .311. The others were bot-owned arenas with one client, not four players.

SAVE-PATH AUDIT (what I searched and what I found):
- Grep across ServerScriptService for StatsService.(Apply|Add|Result and friends), MatchEvents.Connect, OnStat, AddKill, SetAsync/UpdateAsync/IncrementAsync.
- Grep for Achievement|Quest: no such code exists.
- Grep for direct `profile.X =` writes: only StatsService `profile.Lock = nil` and `_Test` Day lines. Modes folder has no profile writes.
- StatsService.Apply callers: ClassService unlock and equip, UpgradeService, CrateService, CosmeticService Locker_Equip, IndexService claim and markSeen, StoreService Store_Buy. All use RateLimiter.Guard needsHub=true, so they are refused in a match.
- RewardService.pay: skipped by NoRewards. FinalKills, Season, Daily and streak ops live only there.
- StatsService.Add: reached only through OnStat, now guarded in AddKill.
- Paid: ReceiptService and CommitReceipt untouched and independent of matches. Store_PromptProduct and Store_PromptPass use needsHub=false and only prompt. They are pre-existing, I did not add them, and no UI reaches them in Training. A hand-fired remote could still prompt inside Training; it would be a normal purchase granted through ProcessReceipt.
- LeaderboardService SetAsync writes its own store from profile values, not the profile.
- StatsService.Touch (HubStatus, Pass, Policy): a sync or notify by its name and callers. I did not read its body in detail.
- Run time: 0 profile ops across both C64 phases and C66, plus a deep compare of Profile and Pending.

WALLET AND LOOKS:
- First read: 37,190 gold, 3,540 gems, LV 3, Xp 617, class Knight (matches the slice 1 figures).
- Snapshot and restore ran twice: after the C64 control and after C23's real payout (37,466, Xp 676). Last restore returned 37190/3540/LV3/Xp617, snapshot forgotten=true.
- Last read, final session: HubGold 37190, Gems 3540, Xp 617, Class Knight, LV 3.
- Looks, last read: Cape_Starter, Trail_Sparks, Eyes_Amber, Frame_Diamond, Hair_LongBrown, Head_KnightHelm, Kill_Thunder, Name_Emerald, Skin empty, Title_Starter.
- I did not write out his looks on the first read, so I cannot show a before and after for them. The snapshot is the whole profile and none of the checks I ran is meant to change looks, so I expect them unchanged. That is an expectation, not a comparison. Aiden can spot a wrong one at a glance.

MY MISTAKE: in session 2 I wrote a require(StatsService) in a Server chunk. That risks a rebuilt Net. It came after the wallet restore. I took no results from that session afterwards and restarted. None of the figures above come from it.

CAPTURES (T-Interactive/games/voxelwars/reports/v1/captures-polish-slice2/, all viewed by me):
gate-from-plaza.jpg, gate-prompt-window.jpg (PrintWindow; screen_capture does not draw the prompt), arena-overview.jpg, panel-items.jpg, panel-class.jpg, panel-dummies.jpg, panel-clips.jpg, panel-sounds.jpg, dps-meter.jpg, upgrades-keeper.jpg, budget-gathered-dummies.jpg, hotbar-full.jpg.
panel-class, panel-clips, panel-sounds and panel-dummies were taken one build earlier, with Spawn at z=2. The panel itself is identical.

DEVIATIONS AND ADDITIONS (his or the reviewer's to overrule):
- The gate sits at the East walkway's north end, (32,201.5,-45), parented under TrainingYard. In the yard's middle the stalls hid it from the plaza.
- A [T] key opens the panel as well as the button, because first person has no cursor.
- Knife deals Murder Mystery's 1000 in Training (Mode.MeleeDamage). Bow is the default 100 and ignores armour; Murder Mystery's is 1000. No existing number changed.
- RESET also restores bed, chest, mine row and meter.
- Death keeps the hotbar.
- MetaUI skips the match-found moment for Training.
- C70 is an extra check, for the panel and the viewers.
- TrainingHarness and TrainingProbe are separate modules, so MetaHarness stays well under 200,000 characters.

UNPROVEN:
- A real phone or touch: panel buttons were exercised by mouse and Activated, not a finger. The prompt on a phone is unseen.
- A real second player. Owner-only meter is shown by a bot-owner arena, the seen count and the code.
- All sound by ear: only loaded=true and unloaded=0. The sound board does not say what they sound like.
- Each clip by eye: the log shows all 76 started. I watched only what appears in the captures.
- Feel, in any part of this. Latency: Studio has none to speak of.
- A young profile. Aiden's Studio profile owns every upgrade at top level, so for him each Upgrades row says "That is its top level". The grant path was proven by a harness-lowered Trial level, not by a real low profile.
- The real Foreman mirror-gate. I ran it on a scratch copy only.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (93 scripts, 1,766,240 bytes and combined djb2 920317874 on both Studio and tree)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). Done by hand; the gate is blind to Net.Get handlers (#21)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); no new DataStore call; SCHEMA_VERSION = 3
- [x] No magic numbers outside Config.Training (this project's Balance); no loadstring (E3); no permission flag false (E2)
- [x] Instances proved at run time (gate, arena, HUD reads in play; forced-off session shows them gone)
- [x] get_console_output clean
- [x] StyLua --check and Selene clean on the tree. Foreman mirror-gate on a scratch copy: all gates 0 findings, 93 files, PASSED; remote-audit handlers=0 callers=24 (blind spot #21). A pre-check, not the real mirror.

ISSUES:
#1 [LOW]: Upgrades keeper still titled ITEM SHOP, flat swatches
Location: Controllers.ItemShop, Training's upgrade rows
Expected: an upgrades title and icons   Actual: the title says ITEM SHOP, rows have swatches and no icons
Impact: cosmetic. See upgrades-keeper.jpg.
Fix: ui-designer or experience-designer — after Aiden has played it.

#2 [LOW]: Gold Rush upgrade row does nothing here
Location: Modes.Training ShopCatalog
Expected: every free row has an effect   Actual: nothing is earned in Training, so it cannot show
Impact: a free row that looks inert.
Fix: luau-scripter — drop the row if Aiden minds it.

#3 [LOW]: "GO" flash on entry
Location: Controllers.MatchHud countdown
Expected: no countdown   Actual: MatchHud's countdown has no grace row, so a "GO" flashes
Impact: cosmetic.
Fix: luau-scripter — a Mode flag, if Aiden minds it.

#4 [LOW]: Feed line "TRAINING · Loading map..." on entry
Location: MatchHud.KillFeed
Expected: quiet entry   Actual: the shared line shows
Impact: cosmetic.
Fix: luau-scripter — skip it for Training, if wanted.

#5 [LOW]: Panel remembers the last tab
Location: Controllers.TrainingPanel
Expected: arguable   Actual: reopening shows the last tab. In my run the Sounds tab was left from C70, so a click missed
Impact: only after using a Studio-only tab.
Fix: luau-scripter — open on Items each time, if wanted.

#6 [LOW]: "[L] leaves" copy on touch
Location: Config.Training.Copy.StartSubtitle
Expected: copy that fits touch   Actual: names a key
Impact: copy only. An on-screen "[L] Lobby" button is drawn beside it; I left with the real L key and did not click or tap that button.
Fix: luau-scripter — follows Aiden's answer on buglist P1.

#7 [LOW]: Dummies show armour only in their name
Location: Modes.Training dummy tiers
Expected: armour visible on the body   Actual: "Iron Dummy" over a bare body. See hotbar-full.jpg.
Impact: readable by name only.
Fix: experience-designer — dress them if wanted.

#8 [LOW]: Fighter and dummies wear ordinary bot looks
Location: Modes.Training
Expected: read as training targets   Actual: they look like any bot
Impact: cosmetic.
Fix: experience-designer.

#9 [LOW]: C23's V10 still possible if the wait is skipped
Location: VoxelTest C23 run sheet
Expected: pass   Actual: the sheet's wait over 10 s is required or the check is vacuous and V10 fires
Impact: test only.
Fix: follow the sheet.

#10 [LOW]: C59 depends on which side of the arena the player spawned
Location: VoxelTest C59 stage
Expected: side-independent   Actual: on the +x side the bot hits the barrier within about .75 s and the sprint read fails
Impact: test only; a false fail until redone.
Fix: luau-scripter — pick the walk direction from the player's side. Not done this slice; the harness file is mine to change next round.

WAITING ON AIDEN:
- None

RUN SHEET (C63-C70):
Front Studio first (T-Interactive/games/giant-pumpkin/tools/front.ps1 -Title VoxelWars), Polish on. `H(c,a)` is a Server chunk on ServerStorage.VoxelTest.HarnessCall:Invoke. `Run` is a Client chunk on Controllers.TrainingProbe.Run:Invoke. "ev" means pass the returned JSON to H("clientEvidence",{id,json}). Never require a game module in a Server chunk. Poll H("tPoll",{drive=name}) after a tRun.
- C63: H("t63Stage",{}); wait 1.2; Run("C63Hub") ev; Run("C63Inside") ev; Run("Leave"); wait 1; H("start",{mode="Duels",bots=1,brains="idle"}); wait 1; Run("C63Duels") ev; H("stop",{}); wait 2; H("t63Stage",{far=true,reset=false}); wait 1.2; Run("Fire","Training_Enter",{}); wait .3; H("t63Stage",{reset=false}); H("trainingFill",{n=4}); wait .5; Run("C63Cap") ev; H("trainingClear",{}); H("t63Place",{}); H("check",{id="C63"}). Control first: H("tPatch",{names={"queue","cap","rate"}}), then H("tPatch",{}).
- C64: H("t64Begin",{phase=1}); wait 1.1; Run("Enter"); H("tRun",{drive="economy",phase=1}); poll (about 16 s); real L key; H("t64Finish",{phase=1}); H("t64Begin",{phase=2}); wait 1.1; Run("Enter"); H("tRun",{drive="economy",phase=2,short=true}); poll; H("t64End",{}); H("t64Finish",{phase=2}); check C64. Control: tPatch noRewards first, then H("metaGrant",{restore=true}) in the hub and snapshot again. Take a snapshot at session start if you run the control.
- C65: in Training, H("tRun",{drive="items"}); poll (60-70 s); check. Control: nobuild.
- C66: H("tRun",{drive="class"}); poll; leave; H("t66Outside",{phase="before"}) names the unowned class; Run("Fire","Class_Equip",{id}); wait .5; H("t66Outside",{}); check. Control: loadout.
- C67: H("tRun",{drive="dummies"}); poll (about 30 s); check. Controls: reset; armor (before Enter).
- C68: n = statsSeen from Run("C68Client"); H("tRun",{drive="meter",seen=n}); poll; Run("C68Client") ev; check. Control: control=true.
- C69: in the hub H("t69Before",{}); wait 1.1; Run("Enter"); H("t69Busy",{}); real L; wait .7; H("t69Now",{}); Run("C69Client") ev; H("t63Stage",{}); wait 1.1; Run("Enter"); H("t69Leave",{}); wait 1.5; H("t69Release",{}); check. Control: leave, after t69Before.
- C70: in Training, Run("C70Panel"), Run("C70Clips"), Run("C70Sounds"), Run("C70Hud"), ev each; Run("Open",false); check. It plays all 31 sounds.
- Budget tools: H("trainingFill",{n=3}), H("tPatch",{names={"home"}}), H("trainingGather",{}), H("trainingParts",{}).
- Regression order: the slice-1 and slice-3 run sheets. C02 before C53Hotbar in any match. For C23, wait over 10 s before the attack. For C59, the player must be on the -x side.
- Totals: CHECK_IDS gain 8, so a full run should read 70 and 0. Not read on this build.
- Forced-off: set `local POLISH_ENABLED = false` in Shared.Theme, run C41, C42, C56 (count 34), restore `local POLISH_ENABLED = IS_STUDIO`, Theme 38,917 bytes.
- Studio rules: a foreign DevPlayLock or a play session you did not start means stop and report. Restore the wallet with H("metaGrant",{restore=true}) after any control or payout, in the hub.

TOTAL: 23 scripts, 3921 lines (net: 5 created with 3,589 lines, 2,079 of them test-only; 18 modified, +332. Place: 93 scripts, 60,549 lines)
READY FOR REVIEW
