=== REVIEW REPORT ===
Cycle: 1 (one-shot game "Giant Pumpkin")
Studio: 0615d94b-491d-46e4-a6a9-93a06fecb22a (place "Pumpkin Game", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/06-luau-reviewer-server-gameplay.md
Architecture: T-Interactive/games/giant-pumpkin/architecture.md (numbers from T-Interactive/games/giant-pumpkin/design-brief.md)
Task: Lens B of the server-core review (gameplay correctness, performance, restock determinism) of the 12 Build Order step 2 scripts; first review; scripter report 03-luau-scripter-core.md and its deviations (a)-(j) judged
Scope: FULL — 12 scripts read in full (5,180 lines), 12 integration points checked; out of scope: StarterGui.GardenGui (being written: its frames exist, no script yet) and Lens A (exploits, money, data safety) beyond the mandatory KID SAFETY lines
Completeness: every in-scope script read to its last line, counts matched. All 12 Sources were proved byte-identical to T-Interactive/games/giant-pumpkin/src-mirror (djb2, bytes, lines) at the start and again at the end of the review (12/12 UNCHANGED, no new scripts), then read there in full. Every cited line was re-read from Studio with script_read.
Play session: none (get_studio_state: Edit only); read from Edit only

FOREMAN FINDINGS: 7 received (7 blocking)
- R1 ServerScriptService/Services/GardenService.luau:1724 — FIX → issue #1 (Garden_Plant. No client file exists yet: script_grep "FireServer" returns 0 hits. The handler stays; the caller ships in Build Order step 3.)
- R1 ServerScriptService/Services/GardenService.luau:1725 — FIX → issue #1 (Garden_Water)
- R1 ServerScriptService/Services/GardenService.luau:1726 — FIX → issue #1 (Garden_Harvest)
- R1 ServerScriptService/Services/GardenService.luau:1727 — FIX → issue #1 (Garden_Boost)
- R1 ServerScriptService/Services/ShopService.luau:382 — FIX → issue #1 (Shop_BuySeed)
- R1 ServerScriptService/Services/ShopService.luau:383 — FIX → issue #1 (Shop_BuySlot)
- R1 ServerScriptService/Services/ShopService.luau:384 — FIX → issue #1 (Gift_Claim)
C1 is no longer reported: Products now holds the 7 Creator Hub ids. Every other gate is clean.

ISSUES: 4 (CRITICAL 0, HIGH 1, MEDIUM 1, LOW 2)

#1 [HIGH]: The 7 client-to-server remotes have no caller yet (R1 x7)
Location: ServerScriptService.Services.GardenService:1724-1727 (mirror: ServerScriptService/Services/GardenService.luau:1724); ServerScriptService.Services.ShopService:382-384 (mirror: ServerScriptService/Services/ShopService.luau:382)
Expected: the architecture's GardenController "Fires remotes by exact path ... with no aliases (gate R1)", so every handler has a FireServer call in a client file.   Actual: no client script exists. script_grep "FireServer" finds nothing, and StarterGui.GardenGui holds its frames but no GardenController or UIAnimations yet.
Impact: no effect on players yet. mirror-gate stays FAIL, and the game cannot be played until the controller fires these remotes.
Fix: luau-scripter — in Build Order step 3, fire each remote from GardenController by exact path with the payloads below. Do not delete or alias the handlers. The Game Master then re-runs mirror-gate.
Current code (server; correct, stays as is):
```lua
	Remotes.Garden_Plant.OnServerEvent:Connect(onPlant)
	Remotes.Garden_Water.OnServerEvent:Connect(onWater)
	Remotes.Garden_Harvest.OnServerEvent:Connect(onHarvest)
	Remotes.Garden_Boost.OnServerEvent:Connect(onBoost)
```
```lua
	Remotes.Shop_BuySeed.OnServerEvent:Connect(onBuySeed)
	Remotes.Shop_BuySlot.OnServerEvent:Connect(onBuySlot)
	Remotes.Gift_Claim.OnServerEvent:Connect(onGiftClaim)
```
Replacement code: the call sites GardenController must contain, each in the handler of the named control. R1 keys on the identifier right before `:FireServer(`, so `local ev = Remotes.Garden_Plant; ev:FireServer(...)` keeps the finding open.
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes") :: any

-- SeedPicker.List.Row_<id>.PlantButton, after the ActionPrompt on an empty unlocked slot.
-- slotIndex = the Slot model's SlotIndex attribute (1..5); seedIndex = Content.CropIndex[cropId]
Remotes.Garden_Plant:FireServer(slotIndex, seedIndex)
-- WaterPrompt:
Remotes.Garden_Water:FireServer(slotIndex)
-- ActionPrompt on a slot whose Ripe attribute is true:
Remotes.Garden_Harvest:FireServer(slotIndex)
-- BoostPrompt (GrowTokens >= 1 and InstantGrows < Balance.Garden.MaxInstantGrowsPerPlanting):
Remotes.Garden_Boost:FireServer(slotIndex)
-- ShopPanel.List.Row_<id>.BuyButton; stockIndex = Content.CropIndex[cropId]
Remotes.Shop_BuySeed:FireServer(stockIndex)
-- ActionPrompt on the next locked slot (slot 2 + slotsBought, within Garden.ReachStuds of its PromptAnchor):
Remotes.Shop_BuySlot:FireServer()
-- GiftPanel.ClaimButton (GiftReady true):
Remotes.Gift_Claim:FireServer()
```

#2 [MEDIUM]: The join waits on three game-pass checks in a row before the patch, the free seed and the tutorial appear
Location: ServerScriptService.Services.MonetizationService:114-138 (mirror: ServerScriptService/Services/MonetizationService.luau:115), awaited by ServerScriptService.Main:160-165
Expected: the first seconds of a session still work when MarketplaceService is slow. The architecture's Retention Design places the player at the gate with a free Patch seed and has them plant at 0:08; walkthrough step 1 expects Seeds_patch = 1 within 10 s.   Actual: onJoin checks Growth2x, ExtraSlot and BrassCan one after another. Each checkOwnership makes up to PassRetryAttempts (3) UserOwnsGamePassAsync calls, with PassRetrySeconds (2 s) after each failure. Main runs GardenService.onJoin (offline credit, models, every attribute) and ShopService.onJoin (the free seed) only after it returns. Products now holds the 3 real pass ids, so a failing or throttled MarketplaceService costs about 3 x (4 s + 3 calls) before anything renders, and calls that hang cost more. Until then the joiner stands at their gate in front of a patch that looks unowned: slots in the reset state, no TutorialStep or Seeds_ attributes, no free seed.
Impact: if MarketplaceService slows down at launch, every joiner sees a dead patch for the first 10-20 s. That is the bounce window both the retention design and the walkthrough measure.
Fix: luau-scripter — replace MonetizationService.onJoin with the version below. It keeps the same cache table, the same Studio DevOwnedPasses OR and the same "a purchase during the check stays on" rule, and it still returns only after every check has answered, so the offline credit keeps the confirmed rate. The only change is that the checks run side by side, so the worst case is one retry chain instead of three.
Current code:
```lua
-- Join, after markReady and before GardenService.onJoin (its offline credit uses the rate). Yields.
function MonetizationService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	local owned = _owned[player]
	if owned == nil then
		owned = {}
		_owned[player] = owned
	end
	local devOwned = if RunService:IsStudio() then devOwnedPasses() else {}
	for _, row in Products.Passes do
		local has = devOwned[row.key] == true
		if not has and Products.isRealId(row.gamePassId) then
			has = checkOwnership(player, row.gamePassId)
		end
		if player.Parent ~= Players or _owned[player] ~= owned then
			return
		end
		owned[row.key] = owned[row.key] == true or has -- a purchase during the check stays on
	end
	for _, row in Products.Passes do
		setPassAttribute(player, row.key, owned[row.key] == true)
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- Join, after markReady and before GardenService.onJoin (its offline credit uses the rate). Yields
-- until every pass check has answered. The checks run side by side, so a slow or failing
-- MarketplaceService delays the join by one retry chain, not one chain per pass.
function MonetizationService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	local owned = _owned[player]
	if owned == nil then
		owned = {}
		_owned[player] = owned
	end
	local devOwned = if RunService:IsStudio() then devOwnedPasses() else {}
	local checked: { [string]: boolean } = {}
	local pending = 0
	for _, row in Products.Passes do
		if devOwned[row.key] == true then
			checked[row.key] = true
		elseif Products.isRealId(row.gamePassId) then
			pending += 1
			task.spawn(function()
				local ok, has = pcall(checkOwnership, player, row.gamePassId)
				checked[row.key] = ok and has == true
				pending -= 1
			end)
		end
	end
	while pending > 0 do
		RunService.Heartbeat:Wait()
		if player.Parent ~= Players or _owned[player] ~= owned then
			return
		end
	end
	if player.Parent ~= Players or _owned[player] ~= owned then
		return
	end
	for _, row in Products.Passes do
		-- a purchase during the check stays on
		owned[row.key] = owned[row.key] == true or checked[row.key] == true
	end
	for _, row in Products.Passes do
		setPassAttribute(player, row.key, owned[row.key] == true)
	end
end
```

#3 [LOW]: The weight tag clears the stem but not the Rosette, so on 2,000+ lb giants the rosette covers the tag's ripe bar
Location: ServerScriptService.Services.GardenService:494-535 (updateTag; the offset is at 518-522) (mirror: ServerScriptService/Services/GardenService.luau:518); ReplicatedStorage.Shared.Config.Balance:87-88
Expected: the tag sits Visual.TagGapStuds above the model top (architecture Risk Areas and the Visual table).   Actual: the offset uses TemplateDiameterStuds (7) as the top, but the template's real top is the Rosette at y 8.0 (Studio: Rosette centre at 6.75 with height 2.5; template bounding box 7x8x7). The rosette only appears from RosetteBlueLbs, by which point D is already 12 (scale 1.714). There the tag centre is at 7 x 1.714 + 2 = 14.0 studs and the rosette top at 8 x 1.714 = 13.7 studs, so the clearance is 0.29 studs. The rosette also sits 1.3 studs in front of the tag's plane (on the front of the stem, facing the aisle).
Impact: cosmetic, but it hits exactly the flex pumpkins. From the owner's side the rosette covers the lower part of the tag (the ripe bar).
Fix: luau-scripter — add Balance.Visual.RosetteTopStuds = 8 and use it as the top once the rosette shows. That gives 2.0 studs of clearance at D = 12.
Current code (Balance:87-88):
```lua
		RosetteBlueLbs = 2000,
		RosetteGoldLbs = 3000,
```
Replacement code (Balance):
```lua
		RosetteBlueLbs = 2000,
		RosetteGoldLbs = 3000,
		RosetteTopStuds = 8, -- [cycle 1] the Rosette's top above the template base (architecture: y 5.5..8.0)
```
Current code (GardenService:518-522):
```lua
	tag.StudsOffsetWorldSpace = Vector3.new(
		0,
		(Visual.TemplateDiameterStuds - Visual.BodyHeightStuds / 2) * scale + Visual.TagGapStuds,
		0
	)
```
Replacement code (complete updateTag, GardenService:494-535):
```lua
-- The weight tag: text, ripe bar and an explicit offset above the model top (ScaleTo scales
-- StudsOffsetWorldSpace, so it is rewritten after every ScaleTo, never assumed). The top is the stem
-- (TemplateDiameterStuds) until the Rosette shows (RosetteBlueLbs), then the Rosette's top.
local function updateTag(
	model: Model,
	scale: number,
	lbs: number,
	pct: number,
	ripe: boolean,
	showBar: boolean
)
	local parts = tagParts(model)
	if parts == nil then
		return
	end
	local tag = parts.tag
	local body = model:FindFirstChild(PART_BODY)
	if body and not body:IsA("BasePart") and tag.Adornee == nil then
		tag.Adornee = bodyPart(model)
	end
	if _tagSize then
		tag.Size = _tagSize
	end
	local topStuds = if lbs >= Visual.RosetteBlueLbs
		then Visual.RosetteTopStuds
		else Visual.TemplateDiameterStuds
	tag.MaxDistance = Visual.TagMaxDistance
	tag.StudsOffset = Vector3.zero
	tag.StudsOffsetWorldSpace = Vector3.new(
		0,
		(topStuds - Visual.BodyHeightStuds / 2) * scale + Visual.TagGapStuds,
		0
	)
	if parts.label then
		parts.label.Text = string.format(Text.WeightLbs, formatWhole(lbs))
	end
	if parts.bar then
		parts.bar.Visible = showBar
	end
	local fill = parts.fill
	if fill then
		fill.Size = UDim2.new(pct / PERCENT, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
		fill.BackgroundColor3 =
			Color3.fromHex(if ripe then Visual.RipeBarRipeHex else Visual.RipeBarGrowingHex)
	end
end
```

#4 [LOW]: Seeds of a limited crop become unplantable when its window ends (latent; follows an architecture rule)
Location: ServerScriptService.Services.GardenService:1081-1088 (onPlant) (mirror: ServerScriptService/Services/GardenService.luau:1082); ServerScriptService.Services.ShopService:89-91 (stockFor decides by the window start)
Expected: the weekly live-ops slot adds "a limited giant" as a Content.Crops row with availableFrom/availableUntil (architecture Retention Design).   Actual: onPlant refuses a crop once now >= availableUntil, as the architecture's Garden_Plant rule says. Seeds bought or gifted during the window and not planted in time are therefore stranded for good. stockFor lists crops by the window start, so an availableUntil that is not a multiple of Shop.WindowSeconds keeps selling the crop for the rest of that window after planting already fails.
Impact: none in v1, because every row has availableFrom = availableUntil = 0. The first limited crop would silently strand seeds players paid coins for.
Fix: architect — decide whether held seeds stay plantable (onPlant would then check only availableFrom) and require live-ops rows to start and end on 300 s boundaries. If the architect agrees, luau-scripter applies the replacement below.
Current code:
```lua
	if
		not GardenService.isCropActive(crop, now)
		or profile.slots[key].crop ~= ""
```
Replacement code (only after the architect agrees):
```lua
	if
		(crop.availableFrom ~= 0 and now < crop.availableFrom) -- an ended limited crop's held seeds stay plantable
		or profile.slots[key].crop ~= ""
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:196-227 (grantReceipt, called from processReceipt; assigned once at :305). Passes turn on through the server-side PromptGamePassPurchaseFinished (:162-170, wasPurchased checked). No client code exists yet; the money flow itself is Lens A.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:305 (script_grep "ProcessReceipt": the only assignment in the place)
- PolicyService: not applicable. There are no paid random items and no paid trading. Mutations are free and depend only on real age (GardenService.rollMutation:759-793, age = now - plantedAt at :1233), and every product grants only coins or growTokens.
- Free text between players: none. search_game_tree finds no TextBox in the game (the only hit is Studio's own RobloxPluginGuiService.MaterialPicker), and StarterGui.GardenGui has none. A DisplayName reaches other players only as a server-supplied string.format argument or shout payload.
- Client-supplied amount/reward/position/outcome: none. Every handler takes slotIndex 1..5, seedIndex/stockIndex 1..#Content.Crops, or nothing. Positions (gate, pivots, flight), weights, the mutation and coins are all computed on the server.

VERIFIED CORRECT:
- Security (light pass; Lens A owns it): all 7 handlers begin with RateLimiter.allow (GardenService:1067/1123/1163/1214, ShopService:194/235/272), then a whole-number range check (wholeInRange), the patch check, canWrite, state checks and reach. Each does one update and fails silently.
- Numbers: every Content and Balance row matches the architecture and the brief: 7 crops x 14 columns; 4 mutations (multipliers, shares 40/25/15/20 then 50/30/20/0, colours, Neon flags, lights, particles); the 7 gift tiles; RemoteCooldowns, Garden, Mutation (FestivalEndsAt 1793491200 = 2026-11-01 00:00 UTC), Visual, Shop, Slots {0, 300, 3000, 50000, 0}, Index, Records, Shouts and Tutorial. I also called the real modules (require only, no init, nothing written). Results: W(67 s) = 42 and W(92 s) = 49, matching the walkthrough. Ripe is false at age 29 s, true at 30 s, and false when W x V < C. D(0) = 1, D(125) = 5, D(1728) = 12, D(5000) = 12. At the sweet spot T* each crop sells for 2C (Peanut 4.27 h, Atlantic 8.23 h; Cinderella sells 19,985 instead of 20,000 because of the floor, which is harmless). The 4th harvest is a guaranteed Golden. At 8 h, 29.57% of 20,000 rolls mutated (formula: 29.45%), with festival shares 40.3/24.7/15.1/19.9.
- Formulas in code:
  - Weight and ripeness: weightOf (GardenService:361-363) and isRipe (:366-369). settledGrowth clamps the gap to 0..28800 s and multiplies by the rate (:348-351). That gives full-rate offline growth capped at 8 h per absence; because the cap is on wall time, the 2x pass still doubles an 8 h absence.
  - Water and boost: water adds 60, or 120 with the Brass Can, with a 60 s cooldown. Plant and harvest never touch waterReadyAt (:1099-1104, :1265-1269). Instant Grow adds 3600, at most 3 times per planting, and resets on plant and harvest.
  - Sale and mutation: coins = floor(W x V x mult) (:1235). The mutation age is real time (:1233).
  - Index and records: each Index cell keeps its max; a completed row pays 5x the seed price once (rowsPaid), counting only the four Columns, so jack stays outside (:1256-1264). The personal record stores weight, crop and mutation.
  - Slots and gift: the slot unlock rule is at :394-402, and the next slot costs SlotPrices[2 + slotsBought] (ShopService:246-247). The gift tile is daily.tile % 7 + 1, claim and grant land in one update, and missed days only pause the calendar (ShopService:281-299).
  - Shouts and board: Record (>= 500 and above the server record) beats Moonlit, which beats a Mutation on a shoutOnMutation crop (never the guaranteed Golden), which beats Heavy (>= 2000). There are 15 s between shouts (os.clock), a queue of 3 that drops extras, and one runner thread. The Records Board keeps the top 3, one row per player, sorted by lbs descending, then userId.
- Tutorial: plant moves 0 to 1 (GardenService:1105-1106), water 1 to 2 (:1152-1153), harvest 1 or 2 to 3 (:1270-1271), buying any seed 3 to 4 (ShopService:223-225), replanting 4 to 5 (:1107-1109). Step 6 follows after DoneDelaySeconds, only while the step is still 5 (:1017-1035), and is re-scheduled at join (:1384-1386). PumpkinsSold = records.harvests. The free Patch seed arrives at join (coins 0 < 20, empty bag, nothing planted: ShopService:160-191, onJoin :308-314) and after a harvest or slot purchase. A harvest always pays at least the seed price and Patch is stocked at 6 in every window, so step 3 to 4 is always affordable.
- Join and patches: assignPatch gives the lowest free patch (:1325-1339). A 7th player waits with PatchIndex 0 and a PatchWaiting toast, and is promoted in join order when someone leaves (:1358-1373). In all six patches the ArrivalPoint faces Slot1: dot(LookVector, direction to the Slot1 soil) = 1.000 in Studio. placeAtGate runs on every spawn, waits for the HumanoidRootPart plus one Heartbeat, and checks the character is still current. releasePatch destroys the owner's models, sets OwnerUserId 0, restores the welcome sign, resets slot attributes and shows the price signs again (:1311-1322).
- Performance:
  - Per-frame work: one growth tick per server (a Heartbeat accumulator, every 5 s; settle plus refreshSlots per ready player). The only other per-frame work is two O(1) accumulators (ShopService's 1 s window check and PlayerData's 1 s autosave check) and the 1 s harvest flight, which is bounded, runs one at a time and is cancelled by token.
  - Scaling: ScaleTo runs only when the target differs from the current scale by at least 1% (:603-606), and it is absolute, so sizes never drift. StudsOffsetWorldSpace is rewritten after every ScaleTo (:518-522).
  - Writes: setAttr writes only on change (:188-192), for every player, slot and patch attribute; leaderstats also change only on change.
  - Cost: the template unions use CollisionFidelity Box with CanCollide/CanQuery/CanTouch off, so resizes are cheap. PlayerData.update never yields (deepCopy plus reconcile), so the tick can safely iterate _ready. Runtime is at most 30 pumpkins x 6 parts plus one 6-part show. The Showcase is static and outside the tick.
- Recolour: Body, Ribs and Face take the crop palette or the mutation's colours. The Face stays body-coloured SmoothPlastic and turns Neon #ffd35c only for the Jack-o'-Lantern. Moonlit Ribs go Neon with a #c9b6f2 PointLight; the Jack light is #ffb347. Frost and Sparkle use ParticleEmitters with the engine's default texture (no asset id). UsePartColor is set on every union, and a Model left by a failed union is recoloured part by part. In Studio the template has 6 unions, all with UsePartColor true, and the Rosette at Transparency 1.
- Restock:
  - Purity: stockFor depends only on Content, Balance, ShopSecrets and the window, with isCropActive evaluated at the window start. ShopService has no pairs, math.random or os.clock (script_grep). Each crop gets its own Random.new(w x 1000003 + shopSeed + SALT), so reordering rows cannot change any crop's stock.
  - Tested over the next 288 windows: repeat calls are identical, Patch is 6 in 288 of 288, the Atlantic appears in all 8 pity windows (w % 36 == 23) and in 16 windows per day, and the fallback adds Sugar Pie x3.
  - Secrets: SALT 830264917 and PITY_OFFSET 23 live only in ServerScriptService.Services.ShopSecrets and are range-checked at init.
  - Rollover: shopWindow and shopBought reset inside the same update as the purchase (ShopService:209-227). ShopBought_<id> is published alongside ShopWindowSeen = profile.shopWindow.
  - Toasts: Restock goes to everyone on each window change, and RareRestock names the rarest stocked crop of rarity 3 or more; 136 of the 288 windows carry one. On a rarity tie the first row wins (Jarrahdale over Cinderella); the architecture leaves ties open.
- Memory and lifecycle: the per-player CharacterAdded connection is disconnected on PlayerRemoving (Main:196-213). Per-player tables are cleared on leave: RateLimiter._lastCall, GardenService._patchOf/_ready/_waiting, MonetizationService._owned, PlayerData._sessions and Main's _joined/_joinToken/_characterAdded. A leaving player's scale-show model is destroyed, after which fly and endShow do nothing (token check). Server tables are bounded (_board <= 3, _shoutQueue <= 3). The leave order (Main:178-188) runs GardenService.clear before MonetizationService.clear, so the last settle still uses the pass rate.
- Cross-system: the 8 RemoteEvents exist and match Main's assert. The Ui_Notify layouts match the Content.Messages placeholders (Harvest and shouts: a = crop, b = lbs, c = coins or 0, d = mutation, plus DisplayName; also RowComplete, SlotUnlocked, GiftClaimed, RareRestock, PurchaseThanks, PassActive). Every name the server looks up exists in Studio:
  - Templates.Pumpkin: 6 unions plus Body.WeightTag with WeightLabel and RipeBar.Fill.
  - Tags: 6 Patch and 30 PatchSlot, with their attributes.
  - Each slot: a Soil union, and a PromptAnchor holding 3 prompts.
  - Each patch: Gate.ArrivalPoint, plus a PriceSign on slots 2-5.
  - Hub: ScalePlatform at (0, 3.5, 19), 12x1x12; ScaleDisplay.DisplayGui with NameLabel and WeightLabel; BoardFace.BoardGui with Row1..Row3.
  - The pass keys Growth2x, ExtraSlot and BrassCan exist in Products (asserted at init).
- Deviations (a)-(j):
  - (a) Accepted. Main inits all four services before connecting PlayerAdded (Main:107-110, 337-341), so the default `_ownsPass` (always false) never serves a player.
  - (b) Accepted, and required.
  - (c) Lens A; harmless.
  - (d) Accepted. The values match the architecture's template spec (RipeBar hexes) and the lantern values.
  - (e) Studio-only; Lens A.
  - (f) Accepted.
  - (g) Accepted. A guaranteed Golden can still trigger a weight shout (Record or Heavy), but those texts never name the mutation.
  - (h) Accepted.
  - (i) Accepted.
  - (j) Accepted; the hub names are unique in Studio.
- Conventions: all 12 scripts have --!strict on line 1, use task.* only (no wait( or spawn(), set Parent after the other properties on Instance.new, and freeze their config tables. Gameplay paths have no magic numbers (everything comes from Balance/Content). Selene and StyLua are clean per the gate.
- Not confirmed (runtime checks for roblox-playtester and computer-player):
  - Join latency with the real pass ids (#2): in a play session, time PlayerAdded to Seeds_patch = 1. In a multi-client local test (negative UserIds), watch for "pass check try" warnings.
  - The harvest flight is server-driven, so each frame replicates CFrame updates for 6 parts. Check how smooth it looks on a client (walkthrough step 5).
  - placeAtGate pivots a client-owned character one Heartbeat after spawn. Walkthrough step 1 should show the character near ArrivalPoint within 10 s.
  - The tag/rosette overlap (#3): run DevHooks Showcase(2500) and look from the aisle.

WAITING ON AIDEN:
- None

FIX ORDER: #1 first (Build Order step 3, already in progress); then #2 and #3 in either order (independent); #4 waits on the architect's decision (no effect in v1)

VERDICT: NEEDS FIXES
