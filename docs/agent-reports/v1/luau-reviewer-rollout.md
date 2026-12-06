=== REVIEW REPORT ===
Cycle: voxelwars v1, cartoon UI round, rollout (one-shot game in T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-rollout.md
Architecture: C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md, with state.json's newest decisions
Task: first review of commit 769502e: passes, 2x Gold, VIP, Starter Pack, reward tiers, Item Shop, restyle run-time writes, harness C44-C49; and the look slice's 8 fixes.
Scope: FULL for the change set — 20 scripts read in full (7,866 lines: PassService, RewardService, ReceiptService, StoreService, CrateService, ShopService, PolicyGate, RateLimiter, Main, Theme, Rewards, WalletDisplay, RewardFx, MetaUI, MatchHud, ItemShop, UI, UIKit, ClientMain, Sfx), the whole diff of MetaConfig, Net, Kit, BedWars, CosmeticService, MatchService, Hud, Hotbar, Interact, ClassService, LeaderboardService, LobbyService, and MetaHarness C22, C44-C49; 16 integration points checked (StatsService Apply, CommitReceipt, receiptTransform, validOp, changed; IndexService; UpgradeService; ClassService; every mode's OnDeath and Title; MatchService End, Eliminate, LeaveMatch; LobbyService.SendToLobby; ui/05, ui/07, ui/25, ui/26; giant-pumpkin MonetizationService). Out of scope: unchanged scripts beyond those points; visuals and phone layout (ui-designer); ui/20-restyle beyond its name contract.
Completeness: every in-scope script read to its last line against wc -l. Read from the hash-checked mirror at the commit (git clean), as the Game Master ordered. Saved GUI facts come from the ui/ chunks, not from Studio.
Play session: running per the Game Master, not started by me; no Studio MCP call made, so a Studio read of the saved GUI is still open.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit is blind to Net.Get handlers, so Store_PromptPass was audited by hand: one client fire (MetaUI:1024), one handler (PassService:255), all checks present. See VERIFIED CORRECT.

ISSUES: 8 (CRITICAL 0, HIGH 1, MEDIUM 2, LOW 5)

#1 [HIGH]: Every ordinary Bed Wars death opens the Defeated moment
Location: ServerScriptService.Server.Modes.BedWars:396-402, ReplicatedStorage.Shared.MetaConfig (MatchHud.EliminateTitles), Controllers.Rewards:1091-1109, Controllers.MatchHud:618   (mirror: src-mirror/ServerScriptService/Server/Modes/BedWars.luau:398)
Expected: only an elimination opens Defeated; a death that respawns stays a feed line, as it was before this commit.   Actual: EliminateTitles holds "YOU DIED!" because Murder Mystery eliminates with that headline (MurderMystery:373). Bed Wars sends the same string for a death with the bed alive (BedWars:398). MatchHud:618 routes by the string alone, so the player gets the full-screen Dim (65% opaque) for 3 s of the 5 s respawn, the Defeat sound, the subtitle "You will respawn in 5 seconds!" and the line "Rewards arrive when the match ends".
Impact: on every respawn death in the main mode, a player whose bed is safe is told they are out. One who believes it and presses Lobby sets ps.Quit (MatchService:770) and loses the match's Gold. C49 misses it because its stand-in records Eliminate calls only, and Title is a no-op there.
Fix: luau-scripter — give the respawn title its own Copy row outside EliminateTitles, and add the respawn case to C49.
Current code (BedWars.luau:396-402):
```lua
	match:Title(
		player,
		"YOU DIED!",
		string.format("You will respawn in %d seconds!", RESPAWN_TIME),
		Kit.Red,
		RESPAWN_TIME - 0.5
	)
```
Replacement code (paste as-is):
```lua
	-- Not an elimination: a headline in MatchHud.EliminateTitles would open the Defeated moment.
	match:Title(
		player,
		Config.Meta.MatchHud.Copy.Respawning,
		string.format("You will respawn in %d seconds!", RESPAWN_TIME),
		Kit.Red,
		RESPAWN_TIME - 0.5
	)
```
MetaConfig, add after `Eliminated = "ELIMINATED",` in MatchHud.Copy (line 948):
```lua
			Respawning = "You died", -- Bed Wars' title for a death that respawns; a feed line, not a moment
```
MetaHarness C49, insert before the loop that restores the resources (`for _, name in hud.Resources do p:SetAttribute(name, saved[name]) end`, line 2573):
```lua
	-- A death that respawns is not an elimination: its title must stay out of EliminateTitles.
	local bedWars: any = require(Server:WaitForChild("Modes"):WaitForChild("BedWars"))
	local respawnTitle = "none"
	local alive: any = setmetatable({}, {
		__index = function(_, method: string): any
			if method == "GetTeam" then
				return function()
					return { Data = { BedAlive = true } }
				end
			elseif method == "Title" then
				return function(_self: any, _who: any, headline: string)
					respawnTitle = headline
				end
			end
			return noop
		end,
	})
	local respawnOk, respawnErr = pcall(bedWars.OnDeath, alive, p, nil)
	if not respawnOk then
		table.insert(fails, "respawn error " .. tostring(respawnErr))
	elseif respawnTitle == "none" or hud.EliminateTitles[respawnTitle] then
		table.insert(fails, "respawn title " .. respawnTitle)
	end
```

#2 [MEDIUM]: A real pass purchase ends silently if the one ownership check reads false
Location: ServerScriptService.Server.Services.PassService:206-231   (mirror: src-mirror/ServerScriptService/Server/Services/PassService.luau:223)
Expected: a player who paid either gets the pass or is told what happens next.   Actual: checkOwnership retries only when the call errors. A clean false ends it after one answer, with no perk, no message and no later check until the next join. The join check has just asked the same question and been answered false, so a cached answer is the case that matters. Studio trusts the signal (line 223), so no harness check and no Studio test can reach this line.
Impact: once ids exist, a buyer of 2x Gold could pay Robux and see nothing until they rejoin. Under-crediting is the rule, and this keeps it: the fix only widens the window and tells the player. Not confirmed: giant-pumpkin reports/09 line 50 quotes Roblox's reference saying the cache updates when the signal fires, and line 66 notes it does not say whether that happens before the server handler runs. My fetch of the reference page today returned no caching text at all. Giant Pumpkin's own proof (state.json line 222) is still open. Do not answer this by trusting wasPurchased: giant-pumpkin reports/05 #3 removed that on purpose, because the signal may be spoofable.
Fix: luau-scripter — re-ask within a bound, and send a message on the last failure.
Current code (PassService.luau:222-230):
```lua
	pending[passId] = true
	local confirmed = Config.IsStudio or checkOwnership(player, passId)
	pending[passId] = nil
	local cached = owned[player]
	if confirmed and cached then
		cached[row.Key] = true
		PassService.Publish(player)
		StatsService.Result(player, "Bought", { pass = row.Key })
	end
```
Replacement code (paste as-is):
```lua
	pending[passId] = true
	local confirmed = Config.IsStudio or confirmPurchase(player, passId)
	pending[passId] = nil
	local cached = owned[player]
	if not cached then
		return
	end
	if confirmed then
		cached[row.Key] = true
		PassService.Publish(player)
		StatsService.Result(player, "Bought", { pass = row.Key })
	else
		StatsService.Result(player, "PassPending", { pass = row.Key })
	end
```
PassService, add before the comment at line 205:
```lua
-- Right after a purchase the answer can still read false, so a false is asked again, within a bound.
local function confirmPurchase(player: Player, passId: number): boolean
	local attempts = PRODUCTS.PassConfirmAttempts
	for attempt = 1, attempts do
		if checkOwnership(player, passId) then
			return true
		end
		if player.Parent ~= Players then
			return false
		end
		if attempt < attempts then
			task.wait(PRODUCTS.PassConfirmSeconds)
		end
	end
	return false
end

```
MetaConfig, add after `PassRetrySeconds = 1,` (line 717):
```lua
		PassConfirmAttempts = 6, -- after a purchase: asks again this many times, PassConfirmSeconds apart
		PassConfirmSeconds = 5,
```
Theme, add after `PassBonus = "%s +%s",` (line 444):
```lua
			PassPending = "Thanks! Your pass turns on the next time you join.",
```
Rewards.onResult, add before `elseif kind == "Error" then` (line 1258):
```lua
	elseif kind == "PassPending" then
		notice(COPY.PassPending, nil)
```

#3 [MEDIUM]: The Locker shows the unapproved Starter items to everyone, with a false source
Location: StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:188-201, 599-600   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:197)
Expected: nothing from the Starter Pack shows until Aiden's OK ("Cards render only with a real id and live price"; the server report says his OK also covers the names).   Actual: the Locker loop lists every row of the slot. Cape_Starter and Title_Starter have Crates = NONE, so sourceText returns "Index reward". Every player sees a locked "Starter Cape" and a locked "Pioneer" that claim to come from the Index, and no Index page grants them.
Impact: a promise the game cannot keep, for items no one can get, under names and art Aiden has not seen. It stays wrong after launch too: the source would still read Index reward instead of the pack.
Fix: luau-scripter — name the pack as the source, and hide a pack's items until the pack is on sale or the item is owned.
Current code (MetaUI.luau:188-201):
```lua
local function sourceText(id: string): string
	local row = META.Cosmetics.Rows[id]
	if not row then
		return ""
	end
	local names = {}
	for _, crateId in row.Crates do
		table.insert(names, META.Crates.Rows[crateId].Name)
	end
	if #names == 0 then
		return "Index reward"
	end
	return table.concat(names, " or ")
end
```
Replacement code (paste as-is):
```lua
-- The pack whose Owns row grants this cosmetic, if any.
local function packOf(id: string): any
	for _, pack in META.Products.Packs do
		if pack.Owns and table.find(pack.Owns, id) then
			return pack
		end
	end
	return nil
end

-- A pack's item stays out of the Locker until the pack is on sale or the player owns the item.
local function shownInLocker(id: string, v: { [string]: any }): boolean
	local pack = packOf(id)
	return pack == nil or pack.Enabled == true or v.Owned.Cosmetics[id] == true
end

local function sourceText(id: string): string
	local row = META.Cosmetics.Rows[id]
	if not row then
		return ""
	end
	local pack = packOf(id)
	if pack then
		return pack.Name
	end
	local names = {}
	for _, crateId in row.Crates do
		table.insert(names, META.Crates.Rows[crateId].Name)
	end
	if #names == 0 then
		return "Index reward"
	end
	return table.concat(names, " or ")
end
```
Current code (MetaUI.luau:599-600):
```lua
	for _, row in META.Cosmetics.List do
		if row.Slot == shown then
```
Replacement code (paste as-is):
```lua
	for _, row in META.Cosmetics.List do
		if row.Slot == shown and shownInLocker(row.Id, v) then
```

#4 [LOW]: 2x Gold's description promises more than the math pays
Location: ReplicatedStorage.Shared.MetaConfig:733   (mirror: src-mirror/ReplicatedStorage/Shared/MetaConfig.luau:733)
Expected: the UI states what a purchase gives; the plan's row is "level rewards and refunds excluded".   Actual: "Doubles the gold you earn in matches". The first-win bonus (150g) and level rewards are paid at match end and are not doubled (RewardService:84, 200).
Impact: a buyer sees a win pay less than double. Nothing is on sale yet, and the row goes to Aiden with the perks.
Fix: luau-scripter — `Desc = "Doubles match gold, not bonuses or level rewards",`

#5 [LOW]: pumpHub's pcall can leave a broken state behind
Location: StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:216-229, Controllers.Rewards:822-840, 912-922   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:218)
Expected: a moment that throws leaves nothing stuck.   Actual: pumpHub releases the wallet and moves on, which is right, but three things survive the throw. A throw in a toast's setup leaves bannerBusy true for the session, so every later Notice, refusal text and BigRoll queues for ever. A throw after banner.Visible or m.Visible skips the task.delay that hides it. The first case also applies to a banner started from the queue, where no pcall exists.
Impact: none today; I traced every call in these paths and found nothing that throws. If one is added, the Notice slot dies silently with one warn in the console.
Fix: luau-scripter — pcall the setup and schedule the hide before the effects.
Current code (MetaUI.luau:216-229):
```lua
		local function run()
			bannerBusy = true
			setup(m)
			m.Visible = true
			task.delay(seconds, function()
```
Replacement code (paste as-is; the rest of the delay's body stays):
```lua
		local function run()
			bannerBusy = true
			-- A setup that throws must not hold the slot for the rest of the session.
			local ok, err = pcall(setup, m)
			if ok then
				m.Visible = true
			else
				warn("[MetaUI] banner " .. name .. " failed: " .. tostring(err))
			end
			task.delay(if ok then seconds else 0, function()
```
Current code (Rewards.luau:822-840; lines 824-836 stay as they are between the two):
```lua
	banner.Visible = true
	RewardFx.Pop(banner, tokens.PopFromScale)
```
```lua
	task.delay(tokens.Seconds, function()
		banner.Visible = false
	end)
	return tokens.Seconds + tokens.GapSeconds
```
Replacement code (paste as-is):
```lua
	banner.Visible = true
	task.delay(tokens.Seconds, function()
		banner.Visible = false
	end)
	RewardFx.Pop(banner, tokens.PopFromScale)
```
```lua
	return tokens.Seconds + tokens.GapSeconds
```
Current code (Rewards.luau:912-922):
```lua
	m.Visible = true
	RewardFx.Pop(title, big.PopFromScale)
	RewardFx.PostPulse(big.LevelBloom)
	RewardFx.WorldBurst("LevelUpRing", characterRoot())
	flyCoins(line, "HubGold", gold, big.Coins)
	flyCoins(line, "Gems", gems, big.Coins)
	local seconds = META.UI.LevelUpSeconds
	task.delay(seconds, function()
		m.Visible = false
	end)
	return seconds
```
Replacement code (paste as-is):
```lua
	m.Visible = true
	local seconds = META.UI.LevelUpSeconds
	task.delay(seconds, function()
		m.Visible = false
	end)
	RewardFx.Pop(title, big.PopFromScale)
	RewardFx.PostPulse(big.LevelBloom)
	RewardFx.WorldBurst("LevelUpRing", characterRoot())
	flyCoins(line, "HubGold", gold, big.Coins)
	flyCoins(line, "Gems", gems, big.Coins)
	return seconds
```

#6 [LOW]: A reward moment's release can end the one-Open-at-a-time guard
Location: StarterPlayer.StarterPlayerScripts.Controllers.Rewards:783-789, Controllers.WalletDisplay:159-170   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau:785)
Expected: IsAwaitingOpen stays true until the Open is answered (look slice #1).   Actual: releaseSoon fires 0.9 s after a moment starts and tests only `current`. An Open pressed in that window is unanswered, so current is nil, and Release clears awaitingOpen and lets the wallet go.
Impact: at a round trip of 0.8 s or more a second tap can buy a second chest, which is the case #1 closed, in a narrower window. The wallet can also show the roll's price or refund before the lid opens.
Fix: luau-scripter — skip the release while an Open is unanswered. HoldMinus must then leave Freeze's timer running, or a dropped Open would hold the wallet for good.
Current code (Rewards.luau:783-789):
```lua
local function releaseSoon()
	task.delay(MOMENTS.FlyLandSeconds, function()
		if not current then
			WalletDisplay.Release()
		end
	end)
end
```
Replacement code (paste as-is):
```lua
local function releaseSoon()
	task.delay(MOMENTS.FlyLandSeconds, function()
		if not current and not WalletDisplay.IsAwaitingOpen() then
			WalletDisplay.Release()
		end
	end)
end
```
Current code (WalletDisplay.luau:160-162; the wasHeld line makes the match unique, because Hold and Freeze have the other two lines):
```lua
	local wasHeld = frozen ~= nil
	startHold()
	holdToken += 1
```
Replacement code (paste as-is):
```lua
	local wasHeld = frozen ~= nil
	startHold()
	-- An unanswered Open keeps its timer, so a press the server dropped still lets go.
	if not awaitingOpen then
		holdToken += 1
	end
```

#7 [LOW]: A reward hold stops the Chests panel showing live odds and the regional block
Location: StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:768-820   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:772)
Expected: odds always render from the rows; only what gives a roll away waits (pity and affordability).   Actual: the whole renderer returns while IsHeld, and every Reward now holds for a second or two after a match. Opening Chests in that window shows the saved text. Today the saved odds equal the rows (ui/05:13-14), but Crates is flagged Placeholder, so a later odds change would leave stale odds on screen at the moment of paying. A restricted player also sees OpenButton until the release; the server still refuses (CrateService:125).
Impact: none on the money today. This protects Aiden's condition that odds are shown.
Fix: luau-scripter — hold only the pity line and the button state.
Current code (MetaUI.luau:768-774):
```lua
renderers.CratesPanel = function()
	local panel = panelOf("CratesPanel")
	local v = view()
	-- Pity and affordability would give a roll away, so this waits for the reveal's end.
	if not panel or not v or WalletDisplay.IsHeld() then
		return
	end
```
Replacement code (paste as-is):
```lua
renderers.CratesPanel = function()
	local panel = panelOf("CratesPanel")
	local v = view()
	if not panel or not v then
		return
	end
	-- Pity and affordability would give a roll away, so those two wait for the reveal's end. Odds,
	-- refunds and the regional block never wait.
	local held = WalletDisplay.IsHeld()
```
Current code (MetaUI.luau:796-805):
```lua
			local pity = v.Pity[crateId] or 0
			setText(
				card:FindFirstChild("PityLine"),
				string.format(
					"%s or better in %d opens (%d left)",
					crate.PityMinRarity,
					crate.PityAt,
					math.max(1, crate.PityAt - pity)
				)
			)
```
Replacement code (paste as-is):
```lua
			if not held then
				local pity = v.Pity[crateId] or 0
				setText(
					card:FindFirstChild("PityLine"),
					string.format(
						"%s or better in %d opens (%d left)",
						crate.PityMinRarity,
						crate.PityAt,
						math.max(1, crate.PityAt - pity)
					)
				)
			end
```
Current code (MetaUI.luau:814):
```lua
			setPriceButton(card:FindFirstChild("OpenButton"), "Open ", crate.Currency, crate.Price)
```
Replacement code (paste as-is):
```lua
			if not held then
				setPriceButton(card:FindFirstChild("OpenButton"), "Open ", crate.Currency, crate.Price)
			end
```

#8 [LOW]: A clone destroyed before its deferred bind leaks connections
Location: StarterPlayer.StarterPlayerScripts.Controllers.UIKit:643-645, Controllers.UI:100-102   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/UIKit.luau:644)
Expected: BindingCounts returns to its idle value.   Actual: both visitors run under task.defer. If a re-render destroys the clone first (queueLookRefresh's deferred render following a Locker render is one route), BindPress connects to a destroyed button whose Destroying never fires again, so its pressHandles entry and 3 connections stay for the session. FitText adds 3 connections the same way.
Impact: a slow leak on a rare path; a few entries per occurrence.
Fix: luau-scripter — check the instance is still under the root when the deferred call runs.
Current code (UIKit.luau:643-645):
```lua
	return root.DescendantAdded:Connect(function(inst)
		task.defer(bindSaved, inst)
	end)
```
Replacement code (paste as-is):
```lua
	return root.DescendantAdded:Connect(function(inst)
		task.defer(function()
			if inst:IsDescendantOf(root) then
				bindSaved(inst)
			end
		end)
	end)
```
Current code (UI.luau:100-102):
```lua
	root.DescendantAdded:Connect(function(inst)
		task.defer(visit, inst)
	end)
```
Replacement code (paste as-is):
```lua
	root.DescendantAdded:Connect(function(inst)
		task.defer(function()
			if inst:IsDescendantOf(root) then
				visit(inst)
			end
		end)
	end)
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:27-54, through StatsService.CommitReceipt (one UpdateAsync with the ledger). Passes grant no currency: PassService calls no Apply and no CommitReceipt; a perk is a multiplier read at payout. No client script has a PurchaseFinished handler; the one handler (PassService:258) is on the server and re-checks ownership.
- ProcessReceipt count: 1 at ReceiptService:74.
- PolicyService: Gem Chest gated at CrateService:125. Both passes gated at PassService:78 (perks) and :177 (prompt), hidden at MetaUI:684-685. PolicyGate fails closed (:40, :44), and an unanswered player reads false. Odds render at MetaUI:783-795 (see #7); server roll at CrateService:134 from Config. Wood Chest has no gate, per Aiden's decision of 2026-11-02, and CrateService's header states the rule.
- Free text between players: none. No script references TextBox and the ui/25 and ui/26 chunks create none. The look slice read 0 in StarterGui; a fresh Studio read is open because a session is running.
- Client-supplied amount/reward/position/outcome: none; Store_PromptPass(key), Store_PromptProduct(key), Shop_Purchase(id) and Crate_Open(id) are ids into server tables.

VERIFIED CORRECT:
- Security, Store_PromptPass (PassService:186-203):
  - Order: RateLimiter.Guard (2 s gap, Meta.Remote.Gaps), RateLimiter.IsId (string, 1-32), row exists, Enabled and real id, CanBuyRandomItem, not owned.
  - With nil ids nothing can prompt: refusal returns "disabled" before promptPass. PromptGamePassPurchase and PromptProductPurchase each exist at one site (PassService:51, StoreService:33). PassByPassId and ByProductId skip nil ids (MetaConfig end), so a spoofed Finished signal finds no row and no receipt maps to Starter. Client rows stay hidden (offerRobux nil outside Studio).
  - Join check: side by side per real id, 3 tries on error, late answers dropped by the `owned[player] == cached` guard, a purchase during the check stays on. Cleared in Participant.OnRemoving (Main:89). A failed check under-credits.
  - No write to the profile. Pass_* attributes have one writer; a client's write does not replicate, and only CosmeticService's badge reads one on the server.
  - DevOwnedPasses needs Config.IsStudio (PassService:61), and its listener connects only in Studio.
- Rewards math (RewardService:57-94):
  - The bot cap uses paidBot before the pass and Daily.BotGold stores that same number. First-win bonus is added after the multiply, level rewards and refunds are separate ops. Summary fields match Compute. The multipliers come from server tables only and read 1 where restricted. C22's input() defaults both to 1, so the old cases keep their numbers. I re-derived C44's six rows by hand and they agree.
- Starter Pack:
  - PackRefusal order is notloaded, owned, disabled. A racing second receipt has a new PurchaseId and still pays Gems; Own is a union; the retry answers "already". Cape_Starter and Title_Starter have Crates = NONE and InIndex = false, so CrateService.Pool and IndexService skip them. StatsService.luau is not in the commit, so the schema and old-profile load are unchanged; schema-guard agrees. A stored id not in Config is kept (C21's retired case).
- Rewards queue, traced for a stuck hold:
  - Every HoldMinus ends in a releaseSoon, a reveal's Release, the pcall's Release or an Error's Release. KeepHold is always followed by playLevelUp. A moment blocked by Mode or a reveal is pumped by onModeChanged, closeReveal or hubBusy's own delay. All entries return numbers (CountSeconds, LevelUpSeconds, Medium rows exist).
  - No double count: only onReward and queueMedium subtract, and a second hold subtracts nothing. playHubReward calls playMedium directly.
  - No lost display: ShownAtEnd is on the same table as pendingRewards; an eliminated player's Reward plays as Medium; ps.Quit stays false for them (MatchService:769), so "Rewards arrive when the match ends" is true for a real elimination. Reward arrives after the title (Match.End sends titles, then pays).
- Spend decisions: priceState reads the server's snapshot, not the shown wallet, and every purchase is re-checked on the server. A shown number above the truth lasts only while an Open is unanswered or a reveal runs, and the overlay sinks clicks during a reveal. Robux goes through Roblox's own prompt.
- Item Shop: Shop_Purchase still sends entry.Id; ShopService's checks are unchanged and only gained the Item field in the catalog. Shown cost is entry.Cost from the server. Short stays tappable (Theme:598), so the "not enough" line still comes from the server. Close paths match the old Hud (X, Q, Backspace, respawn, Shop_Toggle false, and LobbyService:216 on return).
- Restyle:
  - Run-time writes: every button goes through SetButtonState; the BackgroundColor3 writes left are Pip, IndexCell (GradientBase and HeartEmpty, per the contract) and flat swatches. No script still uses UI.Pixel, UI.Bold, UI.Medium, SnapPixel, ChipColors or a removed row.
  - Cost: FitText skips TextScaled labels, which every ThickText is. BindPress holds 4 connections per kit button, idle unless pressed; about 70 saved buttons by the ui chunks (read UIKit.BindingCounts in a session for the real number). Per frame: one Heartbeat for spins, walking up parents to the first hidden one, and Drives that end themselves. A count re-renders the wallets for at most 1.2 s.
  - Flash window: takeFlash is a one-second window of 3, and PostPulse shares it. Reduced motion skips both.
  - WorldBurst: Assets.Fx templates are Attachments holding emitters (ui/07), so GetDescendants finds them and a character parent is valid.
- Harness: C44-C49 live in ServerStorage.VoxelTest.MetaHarness, required only under Config.IsStudio (Main:152) with assertStudio at Init; HarnessCall is a BindableFunction. Every _Test hook asserts IsStudio. RewardPreview (Rewards:1442) and ShopPreview (MetaUI:649, 1342) need Config.IsStudio. No remote reaches any of them.
- Look slice's 8 fixes, each landed: #1 MetaUI:1035-1040 (IsAwaitingOpen is a sound change: a reward hold must not refuse an Open, and the overlay covers a reveal); #2 Rewards:97, 519-521, 696-698, 855-878 (a Medium moment instead of a Notice is sound); #3 Rewards:511-513, 535-538, header :19-20; #4 MetaUI:1087-1093; #5 RewardFx:82-92; #6 RewardFx:96-108, header :8; #7 Rewards:347-352; #8 Theme:281, 273, 326, 382, 391, 422, 590, 602, 608, UIKit:266.
- Cross-system: every Copy, Moments, Fx and Reveal key read exists in Theme; every Meta.UI and MatchHud row read exists. Bought, Unlocked and Claimed fields match their senders (UpgradeService:72, ClassService:106, IndexService:124). FinalKill and Bed kinds match on both sides, with mine set from the breaker (BedWars:318).
- Conventions: --!strict on every script read; task.* only; tunables in Theme and MetaConfig. Selene and StyLua clean per the gate. DevOwnedPasses is a local constant in PassService, matching MonetizationService.
- Not confirmed (a static read cannot see these; none has run in play):
  - #1's fix and the respawn feed line: die with the bed alive in Bed Wars, expect no dim and one feed line. Then C44-C49 and C01-C43 in one session.
  - #2: one real pass purchase on the published place; read Pass_<Key> without a rejoin.
  - Coins flying, tap to skip, Medium over an open panel, a Victory flight toward the HubHud wallet while HubHud is disabled (a look-pass question), the VIP badge beside a long title.
  - A real Reward, Roll and BigRoll with the client attached, and a match starting during a reveal.
  - The CrateBurst at CrateStage from the plan's Reuse line is not added (the scripter listed it under decisions): the Game Master's call, not a defect.
  - --strict analyzer: no analyzer on this machine (buglist #22).

WAITING ON AIDEN:
- pricing: perks and preview prices for VIP R$99, 2x Gold R$149, Starter Pack R$49 (100 Gems, cape, title), the names "Pioneer" and "Starter Cape", and #4's wording. Rows stay Enabled = false with nil ids.
- questionnaire: real money can now reach Gold through 2x Gold and VIP, and Gold buys random Wood Chests; recheck the answers before the next publish.
- spending: once a pass exists, one real purchase of the cheapest pass by an account he chooses, to prove the live confirmation path (#2). Studio test purchases cannot reach it.

FIX ORDER: #1, then #2, #3, then #5 and #6 (both edit Rewards), then #4, #7, #8 in any order. Re-run mirror-gate, C49 and C46, then send it back for re-review.

VERDICT: NEEDS FIXES
