=== REVIEW REPORT ===
Cycle: voxelwars polish round, Slices 6-7, closing review, lens FIX ROUND 2 (read-only)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). list_roblox_studios was re-run first and the id is unchanged.
Report path: none given. This is structured output only; no file was written, as the workflow requires.
Architecture: no line was given. Reviewed against T-Interactive/games/voxelwars/architecture-gear.md (t125Match row :1045 and run sheet :1266-1267), luau-scripter-s67-final-checks.md #2-#4 and #7, luau-reviewer-s67-delta-arenas.md #1 and luau-reviewer-s67-delta-gear.md #2.
Task: delta 2dd3c0b6..91b1bb2a. MatchService claimBotRoot in Match.SpawnPlayer (live code), BotHarness C127, GearHarness t125Match fallback and the c114Gear evidence rule, MetaHarness C53 and CutsceneProbe runC53 before counts, world/90 and make_town_art.py rule parity.
Scope: FOCUSED, with lifecycle risk. I read 1 live function plus 4 harness/probe blocks and 2 tool hunks, together with every callee and caller of Match.SpawnPlayer, about 2,900 lines in all:
- Read in full: Participant 291, Bot 134, CharacterService 256, InventoryService 461, CosmeticService 516, LoadoutService 169, BotService 546, MatchEvents 57.
- Read as ranges: MatchService 330-470; ClassService 230-302; AnimationCues 150-216; the SpawnPlayer call sites in BedWars, Duels, MurderMystery and Training; BotHarness 1-100 and 1500-1830; GearHarness 1170-1310 and 1370-1480; MetaHarness 3030-3085; CutsceneProbe 440-625 and 1880-1920.
- 14 integration points checked.
- Out of scope: the rest of MatchService and every file the delta did not touch, which earlier rounds reviewed.
Completeness: every in-scope range was read to its end. The 5 changed Sources match the mirror byte for byte (Studio bytes and djb2 equal the mirror files: MatchService 29521/2822707152, BotHarness 57165/1330256053, GearHarness 49739/2640509474, MetaHarness 133124/3041970111, CutsceneProbe 67857/3403118035). The place has 127 scripts, and there is no DevPlayLock in Workspace, ServerStorage or ReplicatedStorage.
Play session: none. get_studio_state shows Edit. I started none, so the game-process and lock rules never applied.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (gate-s67-fix2.json; remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0)
- Bug #21 (remote-audit misses Net.Get("X").OnServerEvent receivers): the delta adds and changes no remote and no handler. I checked by hand that the 5 changed Sources contain no OnServerEvent or OnServerInvoke. Nothing to judge.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Hub bots get no post-weld claim. Their hat and cape weld after Bot.LoadCharacter's claim, and Match.SpawnPlayer's fix does not cover them.
Location: ServerScriptService.Server.Services.BotService:463-487 (spawnHubBot; DressBotLook at :485)   (mirror: src-mirror/ServerScriptService/Server/Services/BotService.luau:485)
Expected: "no client may ever simulate a bot" (BotService:277). The fix's rule is to claim after the rig's last first-frame weld.
Actual:
- Hub bots never call Match.SpawnPlayer. The task's list of SpawnPlayer callers includes hub bots, but that is not so. Their path is BotService.spawnHubBot → CharacterService.Spawn (Bot.LoadCharacter claims, Bot:125-130) → CosmeticService.DressBotLook.
- DressBotLook (CosmeticService:409-422) welds a hat with a WeldConstraint (attachHead/attachFiledHat:172) and a cape on a Motor6D (attachCape/capeJoint) in the same frame, after the claim.
- Every look in MetaConfig:970-974 has a cape and two have a hat, and all five rows exist. Hub bots are on live (HubBots.Enabled true, InStudio false).
- This is the order the scripter's probe showed ends on automatic ownership (claim then weld: 29/30 client frames at 12 studs). Until the next hub tick re-claims (BotService:276-278, every 0.2 s), the nearest player's client may simulate the hub bot.
Impact: cosmetic. A nearby exploit client could fling a hub stroller for at most 0.2 s at its spawn. Hub bots take no part in matches. It is not confirmed: the scripter's H("hubBots",{n=2}) read 0/45 frames on 2 spawns, but the player's distance was not recorded. LOW, not MEDIUM, because nothing competitive or economic is exposed.
Fix: luau-scripter. Claim the root once more after DressBotLook in spawnHubBot. A hub bot gets no InventoryService rebuild and the Hub brain touches no inventory, so this claim is the last one and needs no defer. Verify with the C127 sampler on hub spawns, the player within 20 studs of the waypoint, 4 spawns, expecting 0 client frames.
Current code:
```lua
	character:SetAttribute("HubIdle", true)
	character:SetAttribute("HubSpawnPos", at)
	bot.Brain.HubIdle = true
	CosmeticService.DressBotLook(bot, character, hubLooks[bot])
	return true
end
```
Replacement code (complete function or block, paste as-is):
```lua
	character:SetAttribute("HubIdle", true)
	character:SetAttribute("HubSpawnPos", at)
	bot.Brain.HubIdle = true
	CosmeticService.DressBotLook(bot, character, hubLooks[bot])
	-- The look's hat and cape weld in the rig's first frame, after Bot.LoadCharacter's claim, which puts the
	-- assembly back on automatic ownership (S67 final-checks #2). Claim it after the last weld: a hub bot gets
	-- no deferred inventory rebuild, so this claim is the last.
	local root = Participant.Root(bot)
	if root then
		pcall(function()
			root:SetNetworkOwner(nil) -- no client may ever simulate a bot
		end)
	end
	return true
end
```

#2 [LOW]: t125Match drops a botless queue Bed Wars match without judging its player, so a queue-only dressing failure turns into a harness pass
Location: ServerStorage.VoxelTest.GearHarness:1179-1202 (handlers.t125Match)   (mirror: src-mirror/ServerStorage/VoxelTest/GearHarness.luau:1179)
Expected: architecture-gear.md:1266 says "it reads this match" (the statue queue match). The harness fallback is only for when no Bed Wars match is available.
Actual:
- In Studio every queue match is botless (Config Bots.StudioQueueBots = 0, FillInStudio = false), so the new `or not hasBot` sends every Studio queue match to the harness start.
- That start is judged on LoadoutService.Applies' harness branch (`match.Source ~= "harness" or match.Data.Meta == true`, LoadoutService:70-74), never the queue branch.
- The old code still reported "player <diff>" for a queue match. The new code discards it. The transport label is now truthful ("harness Bed Wars"), so this is a coverage loss, not a mislabelled pass.
Impact: test only. A regression in queue-match class dressing would pass the Match mark in Studio.
Fix: luau-scripter (test code). Judge the queue match's player before the fallback, then run the control on the harness start as now.
Current code:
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
	-- The control needs a bot: a botless queue match (Studio's solo queue) takes the harness fallback too.
	if not match or match.Mode.Id ~= "BedWars" or not hasBot then
		local started = api.start({ mode = "BedWars", bots = 1, meta = true, brains = "idle" })
		if not started.ok then
			return { ok = false, error = "Bed Wars did not start: " .. tostring(started.error) }
		end
		transport = "harness Bed Wars"
		match = MatchService.GetMatch(p)
	end
	if not match then
		return { ok = false, error = "no match" }
	end
	local bedWars = match
	local fails: { string } = {}
	local classId = LoadoutService.ClassOf(bedWars, p)
```
Replacement code (complete function or block, paste as-is):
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
	local fails: { string } = {}
	local queueJudged = false
	if match and match.Mode.Id == "BedWars" and match.Source ~= "harness" and not hasBot then
		-- A botless queue Bed Wars (Studio's solo queue) cannot run the control, so the fallback below takes it.
		-- Its player is judged first: a queue-only dressing failure is never traded for a harness pass.
		local queueClass = LoadoutService.ClassOf(match, p)
		local function queueDressed(): string
			local character = p.Character
			if not character then
				return "no character"
			end
			return setDiff(character, expected(queueClass, hatOnRig(character), GEAR.InMatchMaxPerRig))
		end
		waitFor(SPAWN_WAIT, function()
			return queueDressed() == ""
		end)
		local queueDiff = queueDressed()
		if queueDiff ~= "" then
			table.insert(fails, "queue player " .. queueDiff)
		end
		queueJudged = true
	end
	-- The control needs a bot: a botless queue match (Studio's solo queue) takes the harness fallback too.
	if not match or match.Mode.Id ~= "BedWars" or not hasBot then
		local started = api.start({ mode = "BedWars", bots = 1, meta = true, brains = "idle" })
		if not started.ok then
			return { ok = false, error = "Bed Wars did not start: " .. tostring(started.error) }
		end
		transport = if queueJudged then "queue player, then harness Bed Wars" else "harness Bed Wars"
		match = MatchService.GetMatch(p)
	end
	if not match then
		return { ok = false, error = "no match" }
	end
	local bedWars = match
	local classId = LoadoutService.ClassOf(bedWars, p)
```
Note: setDiff, expected, hatOnRig, SPAWN_WAIT, waitFor and GEAR are the upvalues t125Match already uses at :1208-1210. The close at :1277 (`transport ~= "queue"`) still closes the harness match.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74. ReceiptService:12 states that nothing runs on PromptProductPurchaseFinished. The PassService PromptGamePassPurchaseFinished handler (:225, :294) is server-side and re-checks ownership. The delta changes none of these.
- ProcessReceipt count: 1, at ReceiptService:74 (script_grep).
- PolicyService: unchanged in this delta (PolicyGate module, reviewed in earlier rounds). Not re-read this round.
- Free text between players: there is no TextBox in the place (Edit inventory: 0).
- Client-supplied amount/reward/position/outcome: none. The delta adds and changes no remote handler.

VERIFIED CORRECT:
- Security:
  - claimBotRoot (MatchService:358-367) runs only inside `if Participant.IsBot(player)` (:398). Participant.IsBot (:24-26) needs a Lua table with IsBot == true, and a Player is userdata, so it can never match a player.
  - Participant.Root resolves bot.Character, which only Bot.LoadCharacter sets (:124), to a RigTemplate clone in Workspace.VoxelBots. Neither harness nor game code assigns bot.Character anywhere else (grep).
  - Every bot caller of SpawnPlayer is a Bot: BedWars:223, Duels:70, MurderMystery:185, SkyWars:218, Spleef:49 and TNTRun:87 respawns, Training dummies :210 and attacker :231. Training's owner (:266) and SetClass (:316-319) are players and skip the claim.
  - The deferred claim is safe after any exit. On release or despawn, DestroyCharacter sets Character to nil first, so Root is nil and nothing happens. A death in the window anchors the root (CharacterService:106-113), so SetNetworkOwner throws inside the pcall. On a void death the falling body goes to the server, which is harmless. If the rig was destroyed or left Workspace, FindFirstChild returns nil or the ownership API throws inside the pcall. A respawn inside the window claims the newer rig, which is also a bot's.
  - The deferred thread cannot fail SpawnPlayer, and Participant.Root cannot throw.
  - No yield was added: SetNetworkOwner and task.defer do not yield, and MatchEvents.Fire runs each listener in a pcall (:45-56), so a listener error cannot skip the claim.
- Ordering and welds after the claim:
  - InventoryService.Clear (:368-373) queues the one deferred Sync before CharacterService.Spawn. Later Give/Take/ReplaceKind calls in loadouts are de-duplicated by SyncQueued (:205-208). So the claim's defer is queued after the Sync rebuild that calls updateHeld (:220).
  - LoadoutService.ApplySpawn/ApplyStartFor and ClassService.dressSpawned (:278-288) act on players only (Applies → IsPlayer, :70-74).
  - CosmeticService.Dress adds no weld for a bot (hat, cape and trail are IsPlayer-only, :393-404). ApplyLook and the BillboardGui name tag create no joints.
  - AnimationCues.onSpawned (:176) sets attributes only.
  - Training's attacker SelectItem selects slot 1, which is already selected, so no queueHeld fires.
  - No server code reparents a bot rig. ArenaDecor's DescendantAdded only counts parts.
- Scripter ISSUES #1 (task.defer FIFO): a Heartbeat claim is not needed now.
  - Both defers are queued in program order within one resumption cycle, and C127 read 0/540 frames.
  - If the order ever changed, the worst case is the pre-fix gap, which BotService.tickBot bounds by re-claiming every Bots.TickInterval 0.2 s (:312-314). C127 in the regression set would show it.
  - A Heartbeat claim would add a connection per spawn that needs its own teardown on death, leave and close. If the reliance is ever to be removed, the better place is a claim at the weld site (InventoryService.updateHeld for bots), not a Heartbeat.
- Test code:
  - C127: the control must run first (:1720). It is fix-independent by design: a manual SetNetworkOwner(player) at the first sampled frame proves the reader sees a client owner. It fails on 0 client frames (:1767).
  - C127 against vacuity: it needs ≥4 Bed Wars starts, ≥4 respawns and ≥4 Duels starts, each with ≥45 sampled frames. It also fails on any unreadable frame, a run error, the player's root not owned by the player at the end, or Polish on without class gear on the player.
  - C127 timing: start rows finish sampling before T127_SETTLE and the kill. Rows are filtered to the match's bot ids, and every connection is disconnected after the pcall.
  - c114Gear: missing evidence fails, and so does an unmounted card while Voxel3D is on. Voxel3D is IS_STUDIO (Theme:18), so it stays on during the C114 Polish flip and the mount is required. With Voxel3D off there is no 3D card and nothing to read, which is the correct N/A.
  - C53: before counts are taken immediately before Open (CutsceneProbe:526-527) and after counts one frame after Close (:542-555). Each panel fails on any net increase (MetaHarness:3069-3073). A panel whose own icons linger fails its own row, so its residue cannot hide in the next panel's baseline. Evidence without before counts is judged against 0.
- Data: the delta has no DataStore call and no schema change (SCHEMA_VERSION 3 per the scripter, unchanged).
- Cross-system:
  - Rule parity: world/90 :534 now requires tpl:IsA("Texture"). World/90 :677 and make_town_art.py:479 split on `minY < highFrom`, equal to ArenaDecor.WallFace:273 `b.Min.Y < wall.HighFrom` and MetaConfig:2581 HighFrom 6.2.
  - World files: world/91-97 are unchanged in git between the two commits, matching the world-builder's identical sha1s.
- Conventions:
  - --!strict is on line 1 of all 5 changed scripts.
  - Only task.* is used; claimBotRoot is a typed local declared before its use.
  - The new constants are Studio-only harness locals in the harness's own style. The live change adds no magic number.
- Not confirmed:
  1. Scripter's session-1 "without the fix" contrast (39/540 client frames). It was reported and not re-observed by me. Re-observing it needs a revert.
  2. Active brains. C127 runs with brains "idle". A first brain tick in the same frame as the spawn that changes the bot's inventory would rebuild the held item after the deferred claim. Its worst case is one 0.2 s tick. Playtest step: t127Owner with real Bed Wars brains over 20 respawns, expecting 0 client frames.
  3. Issue #1's hub-bot gap. See its verification step.

WAITING ON AIDEN:
- live_publish (carried from final-checks and fixes-2, not new): the bot-ownership fix is live code. Should it ship ahead of the slice or with it? The gap is probably on live v53, unconfirmed and of low value.
- studio_ui (carried): C114, the Polish-off boot, stays NOT RUN until the Theme flip is allowed.

FIX ORDER: n/a. #1 and #2 are independent LOWs for the scripter's next touch.

VERDICT: PASS