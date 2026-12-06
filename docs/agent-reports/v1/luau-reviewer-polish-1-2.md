=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, polish round, review of slices 1 and 2
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-1-2.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md and C:/Users/aiden/.claude/plans/floofy-wobbling-hamming.md
Task: review everything that changed in slices 1 and 2 (76f6aca, fd6481b), trying hardest to break publish safety, the saved profile, hand-fired remotes and clean-up.
Scope: MEDIUM — 20 scripts read in full (7,568 lines), 14 more by diff or range, 6 integration points checked (LeaveMatch to OnLeave and Close, SendToLobby, ShopService.purchase, VoxelService hooks, CombatService hooks, ChestCutscene's abort); out of scope: AnimationData and PropClipData content (generated; I only compared clips), VoxelTest, TrainingProbe and CutsceneProbe quality (load gating checked).
Completeness: every in-scope new script read to its last line, counts matched. Read in full: TrainingService, Modes/Training, StanceService, Controllers/Stance, TrainingPanel, ViewModel, LoadoutService, MatchService, BotService, ShopService, RewardService, VoxelService, QueueService, CharacterService, InventoryService, BedWars, SkyWars, Main, ClientMain, RateLimiter. By diff or range only: Config, MetaConfig, Net, Theme, Bot, MatchEvents, Interact, ItemShop, MetaUI, AnimationPlayer, CombatService 1-240, Commands 1-150, Participant 60-234, ChestCutscene 555-594 and 1205-1444. ViewModelClips: searched, no require, game access, instances or remotes, so plain data.
Play session: not checked. I made no Studio call and read the mirror at fd6481b, stamped 2026-11-04T07:27:41Z, 93 scripts.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Remote-audit's blind spot (buglist #21) means the pass says nothing about the 6 new remotes. All of them were audited by reading, below.

ISSUES: 10 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 8)

#1 [MEDIUM]: Sharp Start takes back a bought sword in Training
Location: game.ServerScriptService.Server.Services.LoadoutService:111-118   (mirror: ServerScriptService/Server/Services/LoadoutService.luau:111)
Expected: the builder's "Death keeps the hotbar", and a bought row that stays bought.   Actual: ApplySpawn runs ReplaceKind on the first sword on every life and on every Upgrades row.
Impact: with Sharp Start above 0 (owned, or tried at the keeper; Aiden's own profile has it at top level), this happens:
  1. He buys a Diamond Sword at the arena's Item Shop. `BedWars.GrantPurchase` puts it in slot 1, in place of his first sword.
  2. He dies, or buys any Upgrades row. `Mode.GrantPurchase` calls ApplySpawn too.
  3. Slot 1 is now a Stone Sword. The DPS meter then reads a sword he did not choose, with no message.
  Nothing in the builder's report combines a shop sword with a death. Real modes are unaffected: `Trial` is nil there and the replacement keeps today's path.
Fix: luau-scripter — replace the block below, and add a harness case: Sharp Start on, buy Diamond, kill him, read the hotbar.
Current code:
```lua
	if level(kit, "SharpStart") > 0 then
		local sword = UPGRADES.SharpStartItem[modeId]
		if sword and modeId == "BedWars" then
			InventoryService.ReplaceKind(player, "Sword", sword)
		elseif sword and not InventoryService.HasKind(player, "Sword") then
			InventoryService.Give(player, sword, 1)
		end
	end
```
Replacement code (complete function or block, paste as-is):
```lua
	if level(kit, "SharpStart") > 0 then
		local sword = UPGRADES.SharpStartItem[modeId]
		if sword and modeId == "BedWars" then
			-- A trial keeps what he gave or bought himself: only the plain start sword is lifted. No other match has a Trial.
			if
				not match.Data.Trial
				or InventoryService.HasKind(player, "Sword") == Config.Training.StartItem
			then
				InventoryService.ReplaceKind(player, "Sword", sword)
			end
		elseif sword and not InventoryService.HasKind(player, "Sword") then
			InventoryService.Give(player, sword, 1)
		end
	end
```

#2 [MEDIUM]: Training's free blocks have no cap and the arena has no timer
Location: game.ServerScriptService.Server.Modes.Training:375-383, and Services.TrainingService.Give   (mirror: ServerScriptService/Server/Modes/Training.luau:375)
Expected: a bounded arena. In real modes the economy and Mode.Duration bound blocks.   Actual: Training_Give hands out 64 blocks per click at a .15 s gap, nothing runs the match out, and CanPlace checks only the posts.
Impact: the numbers below are worked out from Config, not measured.
  - Holding RMB places 6.25 blocks a second (PlaceRepeat .16), so 10 minutes is 3,750 parts in one arena. The place's budget is 5,000 and the hub alone is 2,161.
  - A modified client reaches 14 a second (MaxBlockActionsPerSecond), about 50,000 parts an hour, up to the build bounds' 55,223 cells.
  - Four arenas multiply that. Every part costs the server until he leaves.
  Leaving cleans it all up, so it is load and not a leak. To measure the cost: place 2,000 blocks in one arena, then read frame time at the plaza from a second client.
Fix: luau-scripter — add the three Config rows, the require and the check below. 500 is my starting figure; tune it at the phone test.
Current code:
```lua
function Mode.CanPlace(match: any, _player: Participant, cell: Vector3): boolean
	local at = cell - match.Arena.OriginCell
	for _, post in match.Data.Posts do
		if at.X == post.X and at.Z == post.Z and at.Y >= 1 and at.Y <= 2 then
			return false -- nobody is entombed where they stand
		end
	end
	return true
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- In Config.Training, after DummyHomeDistance:
		MaxPlacedBlocks = 500, -- free blocks cost nothing and the arena has no timer, so this bounds its parts
		LimitNoticeSeconds = 3,
-- In Config.Training.Copy, after BedBack:
			BlockLimit = "That's the block limit here. Break some to build more.",

-- In Modes/Training, with the other Services requires (BedWars already requires it, so there is no load cycle):
local VoxelService = require(Services:WaitForChild("VoxelService"))

-- Modes/Training, replacing Mode.CanPlace:
function Mode.CanPlace(match: any, _player: Participant, cell: Vector3): boolean
	local at = cell - match.Arena.OriginCell
	for _, post in match.Data.Posts do
		if at.X == post.X and at.Z == post.Z and at.Y >= 1 and at.Y <= 2 then
			return false -- nobody is entombed where they stand
		end
	end
	local placed = 0
	VoxelService.ForEachInArena(match.Arena.Id, function(record: any)
		if record.Placed then
			placed += 1
		end
	end)
	if placed >= TRAINING.MaxPlacedBlocks then
		local now = os.clock()
		if now >= (match.Data.LimitNoticeAt or 0) then
			match.Data.LimitNoticeAt = now + TRAINING.LimitNoticeSeconds
			match:Notice(COPY.BlockLimit)
		end
		return false
	end
	return true
end
```

#3 [LOW]: The selected slot comes back by index after the hotbar closes up
Location: game.ServerScriptService.Server.Modes.Training:245 and :408-410   (mirror: ServerScriptService/Server/Modes/Training.luau:245)
Expected: the same item in his hand after a death.   Actual: Snapshot keeps gaps, but Give fills the first empty slot, so the restored hotbar closes up while Selected stays the old index.
Impact: slots {sword, used-up wool, pick}, pick selected at 3. He comes back with {sword, pick} and slot 3 selected: an empty hand and fist damage until he scrolls.
Fix: luau-scripter — store the item, not the index.
Current code:
```lua
		InventoryService.Select(owner, ps.Data.Selected or 1)
```
```lua
			local _, selected = InventoryService.GetSelected(victim)
			ps.Data.Hotbar = InventoryService.Snapshot(victim)
			ps.Data.Selected = selected
```
Replacement code (complete function or block, paste as-is):
```lua
		if ps.Data.SelectedItem then
			InventoryService.SelectItem(owner, ps.Data.SelectedItem)
		end
```
```lua
			ps.Data.SelectedItem = (InventoryService.GetSelected(victim))
			ps.Data.Hotbar = InventoryService.Snapshot(victim)
```

#4 [LOW]: A start that throws leaves the player in a half-built arena that never closes
Location: game.ServerScriptService.Server.Services.TrainingService:147-156   (mirror: ServerScriptService/Server/Services/TrainingService.luau:147)
Expected: "Training could not start" means he is not in it.   Actual: MatchService.Start pcalls only Build and Setup, so a throw from SpawnAll is caught here with the match still registered in state Spawning. LeaveMatch calls OnLeave only while Playing, so nothing closes it. The arena, 5 dummies and one of the 4 seats are held until the server ends.
Impact: unconfirmed trigger: I found no path that throws today. The same gap exists for queue matches, but this handler is the one that tells the player it failed.
Fix: luau-scripter — close it in the failure branch.
Current code:
```lua
	if not ok then
		warn("[Training] start failed", match)
	end
```
Replacement code (complete function or block, paste as-is):
```lua
	if not ok then
		warn("[Training] start failed", match)
		-- Start threw after registering the match, and one still Spawning never closes by itself.
		local stuck = MatchService.GetMatch(player)
		if stuck and stuck.Mode.Id == TRAINING.ModeId then
			MatchService.Close(stuck)
		end
	end
```

#5 [LOW]: Entering and leaving in a loop builds an arena a second
Location: game.ReplicatedStorage.Shared.MetaConfig:388   (mirror: ReplicatedStorage/Shared/MetaConfig.luau:388)
Expected: a gap that fits the cost.   Actual: Training_Enter's gap is 1 s and leaving's is .25 s. A modified client that places its own character at the gate can loop them, building and destroying about 576 parts and 5 rigs each second for every client. The cap holds and nothing is gained, so this is griefing. Unmeasured.
Impact: the gate is about 90 studs from prompt range at the hub spawn, so even the fastest class at a sprint (23.4) takes over 3.5 s. A 3 s gap costs an honest player nothing and cuts the loop to a third.
Fix: luau-scripter — change the row. The C63-C69 run sheets wait 1.1 s between entries and would need 3.1 s, so this can wait until those sheets are next touched.
Current code:
```lua
			Training_Enter = 1, -- it builds an arena
```
Replacement code (complete function or block, paste as-is):
```lua
			Training_Enter = 3, -- it builds an arena; a sprint from the hub spawn to the gate takes longer than this
```

#6 [LOW]: Stance and ViewModel start on the client's boot thread
Location: game.StarterPlayer.StarterPlayerScripts.ClientMain:54-57   (mirror: StarterPlayer/StarterPlayerScripts/ClientMain.client.luau:54)
Expected: as TrainingPanel does, in its own thread.   Actual: Stance.Init calls Net.Get, which waits up to 10 s and then asserts. A missing Move_Stance, or an error loading either module, stops ClientMain before Hud, Meta, MetaUI, MatchHud and ItemShop start: a client with no UI.
Impact: not reachable today, because Net parents the whole Remotes folder at once. It matters if one of these modules ever fails to load. Behind Polish, so no live change.
Fix: luau-scripter — spawn them.
Current code:
```lua
if Theme.Polish.Enabled then
	require(Controllers:WaitForChild("Stance")).Init()
	require(Controllers:WaitForChild("ViewModel")).Init(Interact)
end
```
Replacement code (complete function or block, paste as-is):
```lua
if Theme.Polish.Enabled then
	task.spawn(function()
		require(Controllers:WaitForChild("Stance")).Init()
	end)
	task.spawn(function()
		require(Controllers:WaitForChild("ViewModel")).Init(Interact)
	end)
end
```

#7 [LOW]: Turning Polish on without Voxel3D gives half a feature and client errors
Location: game.ReplicatedStorage.Shared.Theme:636   (mirror: ReplicatedStorage/Shared/Theme.luau:636)
Expected: the contract's "new rows sit behind both".   Actual: rows and AnimationPlayer's POLISH_ON check both switches, but Net, Main and ClientMain check only Theme.Polish.Enabled. With Polish alone on:
  - the server changes speed while the clips stay as they were;
  - ViewModel's PACK is empty, so `now - lastSwing >= PACK.SwingMinPlaySeconds` errors inside Interact's listener loop on every first-person swing;
  - selecting a bow errors on `PACK.BowSelectSeconds`.
Impact: none today, since all three equal IS_STUDIO. It bites at the sign-off flip.
Fix: luau-scripter — one guard at the row every reader goes through. The forced-off sheet's Theme byte count (38,917) changes with it.
Current code:
```lua
	Polish = { Enabled = POLISH_ENABLED },
```
Replacement code (complete function or block, paste as-is):
```lua
	Polish = { Enabled = POLISH_ENABLED and VOXEL3D_ENABLED }, -- its rows, clips and hand all need the pack
```

#8 [LOW]: StanceService's write only works with deferred signals
Location: game.ServerScriptService.Server.Services.StanceService:64-67   (mirror: ServerScriptService/Server/Services/StanceService.luau:64)
Expected: a write the change handler always recognises.   Actual: Written is set after the write. With immediate signals the handler would see its own write as a new class speed and climb to MaxSpeed.
Impact: not a defect today: the builder's real reading of 20.8 shows it does not happen in this place. It would only appear if Workspace.SignalBehavior changed.
Fix: luau-scripter — set it first as well.
Current code:
```lua
local function writeSpeed(state: State)
	state.Humanoid.WalkSpeed = speedOf(state)
	state.Written = state.Humanoid.WalkSpeed -- what the engine stored, so its change can be recognised
end
```
Replacement code (complete function or block, paste as-is):
```lua
local function writeSpeed(state: State)
	local speed = speedOf(state)
	state.Written = speed -- before the write, so a change signal of any timing recognises it
	state.Humanoid.WalkSpeed = speed
	state.Written = state.Humanoid.WalkSpeed -- what the engine stored
end
```

#9 [LOW]: ArenaCount counts a starting arena twice
Location: game.ServerScriptService.Server.Services.TrainingService:98-100   (mirror: ServerScriptService/Server/Services/TrainingService.luau:98)
Expected: one count per arena.   Actual: Start registers the match before its first yield, so the `starting` loop adds a second count during Kit.Island's one-frame fill yield. A second player in that same frame can read "Training is full" with a seat free. It never lets the cap through.
Impact: a very rare false "full".
Fix: luau-scripter — delete the three lines `for _ in starting do`, `n += 1`, `end` from ArenaCount, and keep `starting` for the re-entry guard.

#10 [LOW]: Nothing frees an idle arena
Location: game.ServerScriptService.Server.Modes.Training (no Duration, by the contract)   (mirror: ServerScriptService/Server/Modes/Training.luau)
Expected: open to everyone, within 4 seats.   Actual: the cap holds, but only leaving frees a seat. Roblox's 20-minute idle kick bounds an honest AFK player. Four modified clients could hold all four seats for the server's life.
Impact: "Training is full" for everyone else, with no gain to the holder.
Fix: architect — decide whether an idle limit is wanted, once a real server shows whether four seats run out. No code proposed until then.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74, untouched by both slices. No client grant added.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: not applicable to these slices: no new paid random or trading. Training's chest is free loot in an unpaid arena, and CrateService still needs the hub.
- Free text between players: none. No TextBox anywhere in game code; the gate's sign is a fixed Config string.
- Client-supplied amount/reward/position/outcome: none. Training_Give and Training_SetClass take an id, a key into the server's own Items and Classes rows. The amount is the row's MaxStack, the effect stays inside the sender's own Training match, and nothing is saved, as the contract says. The rest take a boolean, a stance name or nothing.

VERIFIED CORRECT:
- Publish safety, all three switches off. No line changes live behaviour. Each one you named:
  - BotService: pooledCount equals #ActiveBots, since Training is false on every bot; the newBot extraction keeps the same order; AcquireTraining has no caller.
  - LoadoutService: with Trial and LoadoutMode nil, kitOf, modeOf and ApplyStartFor give the same results in the same order.
  - MatchService and RewardService.MatchHasMeta: `not nil` adds nothing.
  - ShopService.CreateKiosk: BedWars still passes two arguments, so `catalog or ShopCatalog` is the old value.
  - MatchEvents.Count: no caller.
  - BedWars and SkyWars exports: extra fields nothing iterates.
  - MetaConfig: ResourceModes and RespawnTitles are only ever indexed by the Mode attribute, which is never Training live.
  - MetaUI: the Mode test is always true and the attribute write is behind Polish.
  - ItemShop: `Cost = 0` appears only in Modes/Training.
  - Interact: MISSED_SWING is false; `_TestAction` checks IsStudio.
  - AnimationPlayer: POLISH_ON false selects the old compose, "Sneak", "Jump" and "Fall"; RestartFade is nil, so the fade is FadeIn; BaseHeld stays false.
  - Keeper_Hammer grip: unreachable. KeeperIdleByRole is `{}` with Voxel3D off, so AnimIdle is "Idle" and KeeperProps has no such row.
  - AnimationData: I compared every clip. 70 old, 76 new, none removed. Only Keeper_Beckon, Keeper_Hammer and Keeper_Wave changed, and their rows exist only with Voxel3D on. Six clips added.
  - Net: NAMES unchanged when off, and Theme requires nothing, so no load cycle.
  - Main iterates MODE_ORDER by name, so Modes/Training never loads. StanceService and TrainingService are behind the switch.
  - What does ship live: Config.Stance, Config.Training and Anim.Polish as plain data, about 22 KB more AnimationData, and the new modules replicated but never required (V14 already notes the scaffolding).
- Studio-only code: VoxelTest is required only under Main's Config.IsStudio. CutsceneProbe needs Config.IsStudio plus both switches. TrainingProbe is required under IS_STUDIO and asserts it. No live remote reaches any of them.
- Nothing from Training reaches the profile. I traced every writer:
  - MatchService.OnStat has two callers, AddKill and End, and both are guarded.
  - RewardService.pay is reachable only through onMatchEnded, which is guarded twice.
  - In game code, MatchEvents listeners are only AnimationCues and TrainingService, so BedDestroyed, ChestOpened and Death write nothing.
  - Hub writers call RateLimiter.Guard with needsHub true: Class_Unlock, Class_Equip, Upgrade_Buy, Crate_Open, Store_Buy, Index_Claim, Index_MarkSeen, Locker_Equip. Store_PromptProduct and Store_PromptPass only prompt, and a purchase from one is a normal ProcessReceipt grant, as the builder says.
  - StatsService.Touch, which the builder left unread: its body calls `changed`, which sets attributes and queues a sync, with no profile write of its own. Its only callers are HubStatusService, PassService and PolicyGate, never Training.
- Trial and carry-out:
  - Trial lives on match.Data; upgrades are table.clone'd before the overlay, so the profile's table is never touched.
  - SendToLobby clears the hotbar and resets Armor, Iron, Gold, Diamond, Emerald and Mode before its first yield. TrainingClass and TrainingAttacker clear in OnLeave and Cleanup. MatchStartedAt clears in LeaveMatch. BedWars.Start zeroes resources again anyway.
  - The new character resets MaxHealth and WalkSpeed. SpawnPlayer rechecks the match after its yield, and ApplyStartFor guards the [L]-during-SetClass case.
  - The Training id reaches no table that assumes six modes: BRAINS[...] is nil-safe, Config.Modes is indexed only in MatchHud with a nil check, and LoadoutService uses LoadoutMode.
- Remotes, read by hand. All six open with RateLimiter.Allow.
  - Enter refuses starting, in a match (Eliminated included, until LeaveMatch), queued, dead (Participant.Humanoid needs Health above 0), far from the gate and over the cap. It never reads a client value.
  - A queued player cannot be pulled in the gap: launch clears the queue and Start sets the match in one resume.
  - Enter refuses anyone in a match, so it cannot be used to escape a real one. Queue_Request Join refuses while he is in Training.
  - Mid-cutscene Enter is safe: the server has no cutscene state, and ChestCutscene's watchCharacter aborts on the character swap, as for a queue match.
  - Give and SetClass need ownMatch and alive. ResetDummies and SetAttacker need ownMatch. Junk types are dropped. Items holds only rows and BreakTime, so the table test is exact.
  - The 4-arena cap and the dummy pool cannot be beaten: MaxDummies 20 is exactly 4 x 5, AcquireTraining is all or none, and bots are released in the same frame as Close.
  - Real matches are not starved: Acquire and FillCount count pooled bots only, and AcquireTraining evicts no hub bots.
  - Cost 0 rows exist only in Training's clone; BedWars.ShopCatalog is not mutated, and purchase reads the sender's own match's catalog.
  - Move_Stance: the server writes at most 24. No server code freezes a player by WalkSpeed, so Sprint's floor of 13 unfreezes nobody. A new character is a new state at Walk, so class change and respawn drop Sprint. In the cutscene the client's anchored root keeps him still.
- Clean-up and leaks:
  - Owner leaving, by [L] or disconnect: LeaveMatch sets InMatch false and fires OnLeave, endIfNoRealPlayers ends the match with no reward, and the deferred Close wins over the delayed one, which then returns early.
  - Leaving during Loading or Spawning: Mode.Start and ApplyStartFor stand down, endIfNoRealPlayers (Config true) ends the match at the end of Start, and Close follows after EndScreenTime.
  - Close releases every bot and destroys the arena folder; kiosk and chest prompts go with their instances.
  - Per-arena state lives on the match, and TrainingService holds no per-arena connections. StanceService keeps two per character, dropped on CharacterRemoving and unbind. Stance's Died:Once and ViewModel's single render step hold nothing per arena.
  - ViewModel hides on death, cutscene, leaving first person and a new character.
  - The gate's prompt is on an anchored part, read through ProximityPromptService, so a respawn cannot break it.
- Client robustness:
  - [T] and [L] both check gameProcessed, so typing in chat does not fire them. Ctrl and Shift starts check it too; a Shift release always counts.
  - Leaving Training calls setOpen(false), which clears the modal, and the panel's Modal button is hidden with it.
  - moveCameraKeys runs in its own thread with a deadline and a warning, so a failure stays there.
  - TrainingPanel runs in task.spawn. UIKit.SetText and SetButtonState accept nil.
- Rules: --!strict on all seven new scripts; no wait(, spawn(, delay( or loadstring in game code; tunables are in Config; Instance.new then Parent. Selene and StyLua clean by the gate.
- Combat numbers: the Config and MetaConfig diffs change no combat row. CombatService is not in the diff, so attack, reach, cooldown and damage code is untouched. Training's Mode.MeleeDamage is read only for a Training match, so its Knife 1000 (Murder Mystery's own number) reaches no other mode.
- Not confirmed:
  - No code ran in this review; every statement comes from reading the code.
  - #2's and #5's cost is arithmetic, not measured. #2's issue gives a step. For #5, read a second client's frame time during a scripted enter and leave loop.
  - #4's trigger: I found none.
  - Commands.Tick past line 150 and Common.Fight were not read; C67's fighter run covers them.
  - Still only for Aiden or a real device: touch, a real second client, and latency on stance.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #2, independent of each other, then a FOCUSED re-review with C64-C67 run again. #3-#10 at the scripter's next touch of those files; none blocks.

VERDICT: NEEDS FIXES
