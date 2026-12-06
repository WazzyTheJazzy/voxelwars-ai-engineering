=== REVIEW REPORT ===
Cycle: voxelwars v1, cartoon UI round, look slice
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-look-slice.md
Architecture: C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md, with reports/v1/experience-designer-ui-art.md
Task: first review of commit 944f327: new Theme, UIKit, Rewards, RewardFx, WalletDisplay, Sfx; edits to MetaUI, MatchHud, UI, MetaConfig.
Scope: MEDIUM — 9 scripts read in full (5,322 lines) plus MetaConfig's changed rows, 14 integration points checked (CrateService, StoreService, ReceiptService, RateLimiter, PolicyGate, HubStatusService, IndexService.UnseenCount, StatsService Apply and Result, MatchService Mode, Meta, ClientMain, harness C27, ui/06 and ui/22-24); out of scope: the rest of MetaConfig (unchanged by this commit), panels not yet restyled beyond the helpers they share, visuals and phone layout (ui-designer).
Completeness: every in-scope script read to its last line; byte counts of all 10 scripts in Studio equal the mirror. Saved GUI facts were read in Studio with a read-only chunk.
Play session: none; Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit cannot see Net.Get handlers, so this was checked by hand: the commit changes no server file and not Net.luau, so no handler or remote changed.

ISSUES: 8 (CRITICAL 0, HIGH 0, MEDIUM 3, LOW 5)

#1 [MEDIUM]: A second tap on Open under lag buys a second crate
Location: StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:1068-1075   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:1068)
Expected: one Open at a time, because nothing on screen answers a press until the Roll arrives.   Actual: the button fires on every tap. The server's gap is only 0.8 s (Meta.Remote.Gaps.Crate_Open), and the frozen wallet gives no sign that the first tap landed.
Impact: at a round trip of about 0.8 s or more, a second tap spends a second price, which on a Gem Crate is Gems bought with Robux. Roll 2 then replaces reveal 1 before its lid opens, so the first item is never shown (#2). A tap inside the gap is dropped with no answer, which leaves the wallet frozen for 3 s.
Fix: luau-scripter — ignore Open while a press is unanswered or inside the server's gap, with the Deny sound as the answer.
Current code:
```lua
	local crates = root:FindFirstChild("CratesPanel")
	for _, crateId in META.Crates.Order do
		local card = crates and crates:FindFirstChild("CrateCard_" .. crateId, true)
		onActivated(card and card:FindFirstChild("OpenButton"), function()
			WalletDisplay.Freeze()
			Net.Get("Crate_Open"):FireServer(crateId)
		end)
	end
```
Replacement code (complete block, paste as-is):
```lua
	local crates = root:FindFirstChild("CratesPanel")
	local lastOpenAt = -math.huge
	for _, crateId in META.Crates.Order do
		local card = crates and crates:FindFirstChild("CrateCard_" .. crateId, true)
		onActivated(card and card:FindFirstChild("OpenButton"), function()
			-- One Open at a time. Under lag a second tap would pay for a second crate, and inside the
			-- server's gap (shared by every crate) it would be dropped with no answer.
			local now = os.clock()
			if WalletDisplay.IsHeld() or now - lastOpenAt < META.Remote.Gaps.Crate_Open then
				sound("Deny")
				return
			end
			lastOpenAt = now
			WalletDisplay.Freeze()
			Net.Get("Crate_Open"):FireServer(crateId)
		end)
	end
```

#2 [MEDIUM]: A match start or a new Roll hides a paid result for good
Location: StarterPlayer.StarterPlayerScripts.Controllers.Rewards:70, 420-426, 472-489, 641-645, 786-790   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau:472)
Expected: the player learns what they paid for. The plan's honesty rule is that the real item appears.   Actual: closeReveal on a Mode change hides the overlay at once, whatever the time. enterEnd(previous, true, true) is followed in the same frame by the next playStoryboard, whose hideLateParts clears that end frame, so its item is never drawn. The scripter listed the match case under DECISIONS TO CHECK; this is the answer.
Impact: opening a crate while queued is a normal thing to do, so a match can start inside the 2.3 s. The price is gone, the item or refund is real, and nothing says what it was. It is only findable in the Locker, and a duplicate's refund is not findable at all.
Fix: luau-scripter — keep the data of a reveal cut short before its end, and show it as a banner once the overlay is gone or the match is over. Keep the jump itself as specified.
Current code:
```lua
local function closeReveal()
	local r = current
	if r then
		r.Ended = true
		cancelActive(r)
	end
	current = nil
	RewardFx.ClearPool(pool)
	local rays = imagePart("Rays")
	if rays then
		UIKit.SpinRays(rays).Stop()
	end
	if moment then
		moment.Visible = false
	end
	WalletDisplay.Release()
	flushBigRolls()
end
```
```lua
	local previous = current
	if previous then
		enterEnd(previous, true, true)
		cancelActive(previous)
	end
```
```lua
	player:GetAttributeChangedSignal("Mode"):Connect(function()
		if player:GetAttribute("Mode") ~= nil and current then
			closeReveal()
		end
	end)
```
Replacement code (complete blocks, paste as-is):
```lua
-- Add after heldBigRolls (line 70).
local missedRolls: { { [string]: any } } = {}
```
```lua
-- Add after flushBigRolls.
-- A result whose reveal was cut short before it showed: a match started, or a new Roll took the
-- overlay. It arrives as a banner once the overlay is gone, so no real item goes unseen.
local function flushMissedRolls()
	local waiting = missedRolls
	missedRolls = {}
	for _, data in waiting do
		local row = META.Cosmetics.Rows[data.itemId]
		local rarity = META.Rarities[data.rarity]
		if row then
			local line = string.format("You got %s (%s)!", row.Name, tostring(data.rarity))
			if data.duplicate == true then
				line = string.format(
					"Duplicate %s (%s): +%s",
					row.Name,
					tostring(data.rarity),
					WalletDisplay.Price(data.currency, data.refund or 0)
				)
			end
			notice(line, if rarity then rarity.Color else nil)
		end
	end
end
```
```lua
local function closeReveal()
	local r = current
	if r then
		if not r.Ended and not r.Preview then
			table.insert(missedRolls, r.Data)
		end
		r.Ended = true
		cancelActive(r)
	end
	current = nil
	RewardFx.ClearPool(pool)
	local rays = imagePart("Rays")
	if rays then
		UIKit.SpinRays(rays).Stop()
	end
	if moment then
		moment.Visible = false
	end
	WalletDisplay.Release()
	if player:GetAttribute("Mode") == nil then
		flushBigRolls()
		flushMissedRolls()
	else
		table.clear(heldBigRolls) -- the hub has heard it; a missed roll waits for the return
	end
end
```
```lua
	local previous = current
	if previous then
		if not previous.Ended and not previous.Preview then
			table.insert(missedRolls, previous.Data)
		end
		enterEnd(previous, true, true)
		cancelActive(previous)
	end
```
```lua
	player:GetAttributeChangedSignal("Mode"):Connect(function()
		if player:GetAttribute("Mode") == nil then
			flushMissedRolls()
		elseif current then
			closeReveal()
		end
	end)
```

#3 [MEDIUM]: The roller's own BigRoll line plays behind the overlay
Location: StarterPlayer.StarterPlayerScripts.Controllers.Rewards:9-13, 451-470   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau:466)
Expected: the announcement is seen when it is released.   Actual: flushBigRolls runs at the end frame, while the overlay stays up until NICE. The ui/23 rebuild made CrateReveal the last child of Moments, with ZIndex 1 like Notice (read in Studio: LevelUp, RewardToast, QueueFound, Notice, Countdown, Victory, Defeated, CrateReveal). Equal siblings draw in child order, so Notice sits under Dim, which is 82% opaque. Before the rebuild CrateReveal was the first child.
Impact: a player who rolls a Legendary or better can miss their own 4 s banner, and every other player has already seen it. Not confirmed at run time: a real Legendary roll with the overlay held open for 4 s shows it.
Fix: luau-scripter — flush only in closeReveal (the block in #2 does), remove the flush from enterEnd, and change the header's last sentence. The scripter's storyboard check "roller's BigRoll held to the end" must now expect the close.
Current code:
```lua
	settleButtons(r)
	if not keepHold then
		WalletDisplay.Release()
		flushBigRolls()
	end
end
```
```lua
	a new Roll does the same to the reveal it interrupts. The wallet is held until the end frame, and
	the roller's own BigRoll announcement waits for it too.
```
Replacement code (complete blocks, paste as-is):
```lua
	settleButtons(r)
	if not keepHold then
		WalletDisplay.Release()
	end
end
```
```lua
	a new Roll does the same to the reveal it interrupts. The wallet is held until the end frame. The
	roller's own BigRoll announcement waits for the overlay to close, because Notice draws under it.
```

#4 [LOW]: HUD badges move before the lid opens
Location: StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:1116-1131   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:1116)
Expected: nothing gives the roll away before the lid.   Actual: the goal line is held but the badges are not. Badge_Index rises for a new item and not for a duplicate (HubStatusService:100, IndexService.UnseenCount:78); Badge_Crates and Badge_Upgrades follow the gold after a refund.
Impact: a new-or-duplicate hint before the lid. It is faint, because HubHud sits under the Scrim and Dim. It says nothing about rarity.
Fix: luau-scripter — move the badge loop inside the existing hold; WalletDisplay.Released already calls renderHud.
Current code:
```lua
	for path, info in HUD_BUTTONS do
		local badge = find(root, path .. ".Badge")
		local count = if info.badge then a[info.badge] or 0 else 0
		setVisible(badge, count > 0)
		setText(find(badge, "Count"), tostring(count))
	end
	-- The goal line can quote the player's gold, so it waits with the wallet during a reveal.
	if not WalletDisplay.IsHeld() then
		local goalText = a.GoalText
```
Replacement code (paste as-is; the rest of the block stays):
```lua
	-- The goal line can quote the player's gold, and the badges count what that gold buys and what
	-- the Index just gained, so they all wait with the wallet during a reveal.
	if not WalletDisplay.IsHeld() then
		for path, info in HUD_BUTTONS do
			local badge = find(root, path .. ".Badge")
			local count = if info.badge then a[info.badge] or 0 else 0
			setVisible(badge, count > 0)
			setText(find(badge, "Count"), tostring(count))
		end
		local goalText = a.GoalText
```

#5 [LOW]: A throwing Drive callback would repeat every frame and never end
Location: StarterPlayer.StarterPlayerScripts.Controllers.RewardFx:81-90   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/RewardFx.luau:81)
Expected: a Drive always ends.   Actual: stop() runs after onAlpha, so a throw skips it for ever. WalletDisplay's counting would then never clear. No current callback can throw; this is hardening before the rollout adds more of them.
Impact: none today. In future, an error every frame and a wallet stuck on the count.
Fix: luau-scripter — stop before the callbacks on the last frame.
Current code:
```lua
	connection = RunService.Heartbeat:Connect(function()
		local progress = math.clamp((os.clock() - started) / seconds, 0, 1)
		onAlpha(TweenService:GetValue(progress, row.Style, row.Direction))
		if progress >= 1 then
			stop()
			if onDone then
				onDone()
			end
		end
	end)
```
Replacement code (complete block, paste as-is):
```lua
	connection = RunService.Heartbeat:Connect(function()
		local progress = math.clamp((os.clock() - started) / seconds, 0, 1)
		local finished = progress >= 1
		if finished then
			stop() -- first, so a throwing callback cannot repeat for ever
		end
		onAlpha(TweenService:GetValue(progress, row.Style, row.Direction))
		if finished and onDone then
			onDone()
		end
	end)
```

#6 [LOW]: The flash budget allows 5 flashes in one second
Location: StarterPlayer.StarterPlayerScripts.Controllers.RewardFx:94-107   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/RewardFx.luau:94)
Expected: at most 3 flashes a second (plan, Budgets).   Actual: a token bucket of 3 that refills at 3 a second gives 3 at once and then one every 0.33 s, so 5 in the first second. Today's only caller is the lid, at most once per 1.25 s, so this cannot happen yet.
Impact: none in this slice. The Medium and Small moments in the rollout could reach it, and this limit protects players who are sensitive to flashing.
Fix: luau-scripter — count flashes in a one-second window.
Current code:
```lua
local flashTokens: number = FX.MaxFlashesPerSecond
local flashStamp = os.clock()

local function takeFlash(): boolean
	local now = os.clock()
	local refill = (now - flashStamp) * FX.MaxFlashesPerSecond
	flashTokens = math.min(FX.MaxFlashesPerSecond, flashTokens + refill)
	flashStamp = now
	if flashTokens < 1 then
		return false
	end
	flashTokens -= 1
	return true
end
```
Replacement code (complete block, paste as-is; also change "a token bucket holds it" to "a one-second window holds it" in the header on line 8):
```lua
local flashTimes: { number } = {}

local function takeFlash(): boolean
	local now = os.clock()
	while flashTimes[1] and now - flashTimes[1] >= 1 do
		table.remove(flashTimes, 1)
	end
	if #flashTimes >= FX.MaxFlashesPerSecond then
		return false
	end
	table.insert(flashTimes, now)
	return true
end
```

#7 [LOW]: Mythic's path sparkles are all red
Location: StarterPlayer.StarterPlayerScripts.Controllers.Rewards:305-308   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau:307)
Expected: "tinted in turn from colors".   Actual: each call bursts one sprite, so Burst's index is always 1 and it always takes colors[1].
Impact: cosmetic; only the landing burst shows the rainbow.
Fix: luau-scripter — replace line 307 with `RewardFx.Burst(pool, RewardFx.CenterOf(item), 1, { colors[(emitted - 1) % #colors + 1] })`.

#8 [LOW]: Reads of Theme rows that should flag under --!strict
Location: ReplicatedStorage.Shared.Theme:259-266, 311-318, 370, 375-379, 382-410, 461-519, 524-533; Controllers.UIKit:266   (mirror: src-mirror/ReplicatedStorage/Shared/Theme.luau:370)
Expected: clean under the analyzer.   Actual: UIKit (182-183, 201, 206, 284, 664), MetaUI (210, 791) and Rewards (696) index sealed Theme tables with a string variable, which is the "Cannot add indexer to table" error in luau-notes. UIKit:266 indexes with a `string?`. Read only: no analyzer on this machine, and buglist #22 already tracks unseen Script Analysis output.
Impact: none at run time.
Fix: luau-scripter — annotate these rows and cast the one key, as GradientRotation already does.
Current code:
```lua
	CurrencyIcons = { HubGold = "Gold", Gems = "Gems", Robux = "Robux" },
```
Replacement code (the same pattern on each row; keep each table's contents):
```lua
	CurrencyIcons = { HubGold = "Gold", Gems = "Gems", Robux = "Robux" } :: { [string]: string },
	AffordableStates = { ... } :: { [string]: string },
	ButtonStates = { ... } :: { [string]: { Gradient: string, Text: string, Active: boolean } },
	Fonts = { ... } :: { [string]: { Enum: Enum.Font, Face: Font, DropScale: number? } },
	Layers = { ... } :: { [string]: number },
	OverlayScaleTypes = { ... } :: { [string]: Enum.ScaleType },
	Overlays = { ... } :: { [string]: { [string]: any } },
	Rarities = { ... } :: { [string]: any }, -- inside Reveal
```
```lua
	-- UIKit.luau:266
	local rotation = Theme.GradientRotation[key :: string] or Theme.GradientRotation.Default
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService (assigned line 63, grant lines 22-43, ledger in StatsService.CommitReceipt); no script has a PurchaseFinished handler; this commit changes no server file.
- ProcessReceipt count: 1 at ReceiptService:63.
- PolicyService: Gem Crate gated at CrateService:113 through PolicyGate, which fails closed (PolicyGate:40, 44); the client hides Open behind BlockedNote (MetaUI:878-880); odds render in CratesPanel (MetaUI:836-851, OddsTable saved Visible). Unchanged here, except the panel's re-render now waits for the hold's end.
- Free text between players: none; 0 TextBoxes in StarterGui, read in Studio. The Notice line shows a Roblox DisplayName and a config item name only.
- Client-supplied amount/reward/position/outcome: none; Crate_Open(crateId) and Locker_Equip(slot, id) keep their payloads, and the slot and id come from the config row of the Roll the server sent.

VERIFIED CORRECT:
- Security:
  - No server handler or remote changed (no server file or Net.luau in the commit).
  - RewardPreview connects only under Config.IsStudio (Rewards:791). ShopPreview is checked twice (MetaUI:721, 1394). Nothing on the server reads either attribute, and a client's attribute write does not replicate, so another player cannot set them and a live client gets nothing.
  - Preview sends nothing: WEAR checks r.Preview (Rewards:768).
- Disabled products:
  - Starter is Enabled=false, ProductId=nil and not in Order, and the BuyButton wiring walks Order only (MetaUI:1061).
  - Store_PromptProduct("Starter") from an exploiter answers Error "disabled" (StoreService:90).
  - ByProductId skips nil ids (MetaConfig:1346-1351), so no receipt can map to it.
  - Passes are read only by MetaUI's renderOffers. No PromptGamePassPurchase or UserOwnsGamePass exists anywhere; PromptProductPurchase exists only at StoreService:94.
  - PassCard and StarterPackRow buttons have no handler. Saved Visible=false on StarterPackRow, PassesTitle, PassRow and both PassCards, read in Studio. offerRobux returns nil on a live server, so the rows stay hidden.
- Honesty:
  - Before LidOpen, playStoryboard reads only crateId (the chest colourway). The rarity, item and refund are first read at LidOpen (Rewards:575-587). Shake, times and sounds come from fixed rows.
  - hideLateParts runs before moment.Visible, so a previous rarity cannot show for a frame.
  - The Item icon is set only at the lid. Nothing reads CrateStage's LastBigRoll on a client.
  - An interrupted reveal plays its reveal sound at t=0 of the next one, as the spec asks; it carries the first roll's rarity, so it spoils nothing about the new one.
  - Only Roll's real row and refund are displayed. The odds table is unchanged and visible on the card before Open.
- Wallet (traced, no path sticks):
  - Every Freeze has a 3 s timer (WalletDisplay:133). A reveal's Hold ends at the End step, a skip, closeReveal, or the 30 s close (Rewards:627).
  - A refused Open releases on Error (Rewards:682); a silently dropped one releases on the timer; an unknown row releases at Rewards:638.
  - A purchase during a hold is counted in at release, because Drive reads live truth. A second Freeze only moves the timer. Leaving persists nothing.
- False information: no. The shown number can run above the truth only during a hold or a count (at most 3 s, or the reveal plus 1.2 s). Affordability colours and the server read the truth, and the overlay's Active frames sink clicks during a reveal. A Robux purchase goes through Roblox's own prompt, so no real-money choice rests on the pill.
- Client safety:
  - ResetOnSpawn is false on all four ScreenGuis (read in Studio), so a reset invalidates nothing.
  - Moments' DisplayOrder is 20 against HubPanels' 10, so Dim covers the panels.
  - Mode is set in the same step as playerMatch (MatchService:677-678) and the guard refuses after that, so a Roll cannot follow Mode and reopen the overlay in a match.
  - A missing moment, part, frame or button is nil-safe with warnOnce. NICE and WEAR missing still clear at 30 s.
  - The pool never creates: 40 saved sprites, takeSprite returns nil when none is free, and FlyToWallet checks Generation. Tween conflicts cancel an old sprite's tween before reuse.
  - All 6 rarity rows exist in Theme.Reveal.Rarities and Meta.Audio. Every motion row used has Info, Style and Direction. lippedSequence's keypoints ascend for each row and tier.
- Memory and lifecycle:
  - Drive connections end themselves or through r.Stops, and all are cancelled on a jump and on close. No per-reveal connection survives.
  - Spins drop on Stop or on a lost Parent. Press handles end on Destroying, and iconWaiting empties after each probe.
  - watchIcon rechecks label.Parent and label.Image before repainting a reused or destroyed label. Module connections are session-long and created once.
- Cross-system:
  - The old UIKit alias is gone: MetaUI's only UI helper call is UIHelpers.SnapPixelTree, and every other UIKit call is a real kit function.
  - setText behaves as before on pixel labels; only Title-font text is upper-cased. RevealSeconds, ItemRiseFraction and flashBeam have no callers left.
  - Remote payloads and Roll fields match CrateService:143-150. Saved names match guiPart's list (ui/23).
- Performance:
  - Idle: one Heartbeat for 6 spins (4 packs, 2 passes), each walking at most about 7 parents and stopping at the first hidden one.
  - Reveal peak: 3-4 Drives and at most 40 tweens. A count re-renders 2 wallets per frame for at most 1.2 s.
  - Session connections added: 6 in Rewards, 2 in MetaUI, 2 from BindTree, 1 spin stepper and 4 for each of 11 kit buttons, 55 in all, plus 2 more in Studio only.
  - Preloads: 8 images in one call at Init; one single-asset call per unchecked id, at most 10 saved images at start with a hard ceiling of Theme's 61 rows; 26 sound rows in one call. BindTree defers one cheap check per added descendant, the same pattern SnapPixelTree already uses.
- Conventions: --!strict on line 1 of all six new modules; task.* only; descriptive names; tunables in Theme and MetaConfig. Selene and StyLua clean.
- Not confirmed (a static read cannot see these):
  - C27's real rolls at a 1 s gap: run C27 with the client attached and read the console.
  - A Gem Crate open, for its colourway, refund pill and wallet count.
  - Another player's BigRoll during and outside a reveal, and #3's draw order.
  - A match starting during a reveal (queue, open, wait for Mode), including #2's banner after the match.
  - Tap to skip through real input and Dim's sink on Touch.
  - Phone sizes, sounds by ear, and the --strict analyzer (#8).

WAITING ON AIDEN:
- pricing: perks and proposed prices for VIP R$199, 2x Gold R$299 and Starter Pack R$99. Nothing is created; the rows stay Enabled=false with nil ids.
- questionnaire: the plan's Wood Crate policy change for pass owners may change the answers; it goes to him with the prices at the look gate.

FIX ORDER: #1, then #2 (it adds the closeReveal block), then #3 (it relies on #2's flush), then #4-#8 in any order. After the fixes, re-run mirror-gate and the storyboard check, then send them back for re-review.

VERDICT: NEEDS FIXES
