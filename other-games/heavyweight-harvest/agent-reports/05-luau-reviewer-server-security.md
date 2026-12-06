=== REVIEW REPORT ===
Cycle: 1 (one-shot game "Giant Pumpkin"; goes Public this session with real game passes and developer products)
Studio: 0615d94b-491d-46e4-a6a9-93a06fecb22a (place "Pumpkin Game", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/05-luau-reviewer-server-security.md
Architecture: T-Interactive/games/giant-pumpkin/architecture.md
Task: Lens A of the server-core review (exploits, money, kid safety) of the 12 Build Order step 2 scripts; first review; the client (StarterGui.GardenGui) is out of scope and treated as "any client"
Scope: FULL (lens A) — 12 scripts read in full (5,180 lines), 9 integration points checked (8 remotes vs handlers and client fires; the one ProcessReceipt; Products ids vs state.json products; every RunService:IsStudio gate; ServerStorage and ReplicatedStorage contents; TextBox inventory; every DataStore call site; deprecated-API grep; the remote-audit gate source, for the exact shape the R1 fix needs); out of scope: StarterGui.GardenGui (being written now), world and visuals, lens B depth (lifecycle, performance, conventions) except where it touches money or data
Completeness: every in-scope script read to its last line, counts matched (Studio = mirror manifest of 2026-10-11 14:22 UTC: Balance 167, Content 436, Products 114, DayMath 15, PlayerSchema 112, RateLimiter 37, ShopSecrets 9, Main 341, MonetizationService 347, ShopService 412, PlayerData 1459, GardenService 1731, each plus its trailing newline)
Play session: none (the Edit datamodel answered every read; get_studio_state not called, since the caller limited me to script_read / script_grep / search_game_tree / inspect_instance)

FOREMAN FINDINGS: 7 received (7 blocking)
- R1 ServerScriptService/Services/GardenService.luau:1724 — FIX → issue #1
- R1 ServerScriptService/Services/GardenService.luau:1725 — FIX → issue #1
- R1 ServerScriptService/Services/GardenService.luau:1726 — FIX → issue #1
- R1 ServerScriptService/Services/GardenService.luau:1727 — FIX → issue #1
- R1 ServerScriptService/Services/ShopService.luau:382 — FIX → issue #1
- R1 ServerScriptService/Services/ShopService.luau:383 — FIX → issue #1
- R1 ServerScriptService/Services/ShopService.luau:384 — FIX → issue #1
  The gate is correct: script_grep "FireServer" finds no call site anywhere in the place. The handlers are not dead code, though. Each one is a row in the architecture's Data Flow table, so the gate's generic remedy ("delete the handler") would be wrong. The fix is to ship the client half with exact-name fires.

ISSUES: 4 (CRITICAL 0, HIGH 2, MEDIUM 1, LOW 1)

#1 [HIGH]: Foreman R1 x7: no client fires any of the 7 client-to-server remotes yet
Location: ServerScriptService.Services.GardenService:1724-1727 (mirror: ServerScriptService/Services/GardenService.luau:1724) and ServerScriptService.Services.ShopService:382-384 (mirror: ServerScriptService/Services/ShopService.luau:382). The fix lands in StarterGui.GardenGui.GardenController, which is not built yet
Expected: the architecture says GardenController "fires remotes by exact path ... with no aliases (gate R1)", so every handler has a client caller with the same payload.   Actual: the place has no FireServer call at all. The client is Build Order step 3, still in progress.
Impact: mirror-gate FAILS with 7 blocking findings until the client lands. Without a client nobody can plant, water, harvest, boost, buy or claim, so the game cannot be played.
Fix: luau-scripter — in GardenController, fire each remote by its exact name with the payloads below. Do not use a local alias or `Remotes:WaitForChild("X"):FireServer()`: the gate's regex only reads the identifier written directly before `:FireServer(`. Keep every `Prompt*PurchaseFinished` handler UI-only, because a FireServer inside one is R2 (CRITICAL). The Store panel only calls `MarketplaceService:PromptGamePassPurchase` / `PromptProductPurchase`.
Current code (server handlers: correct, keep them as they are):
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
Replacement code (client call sites in GardenController; put each call in its button or prompt handler):
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = ReplicatedStorage:WaitForChild("Remotes") :: any
local REMOTE_NAMES = {
	"Garden_Plant",
	"Garden_Water",
	"Garden_Harvest",
	"Garden_Boost",
	"Shop_BuySeed",
	"Shop_BuySlot",
	"Gift_Claim",
	"Ui_Notify",
}
for _, remoteName in REMOTE_NAMES do
	Remotes:WaitForChild(remoteName) -- wait once at start, then always call by exact path
end

-- SeedPicker Row_<id>.PlantButton: slot 1..5, seedIndex = Content.CropIndex[cropId]
Remotes.Garden_Plant:FireServer(slotIndex, seedIndex)
-- WaterPrompt (R)
Remotes.Garden_Water:FireServer(slotIndex)
-- ActionPrompt (E) on a ripe slot
Remotes.Garden_Harvest:FireServer(slotIndex)
-- BoostPrompt (F)
Remotes.Garden_Boost:FireServer(slotIndex)
-- ShopPanel Row_<id>.BuyButton: stockIndex = Content.CropIndex[cropId]
Remotes.Shop_BuySeed:FireServer(stockIndex)
-- ActionPrompt (E) on the next locked slot (the server buys slot 2 + slotsBought)
Remotes.Shop_BuySlot:FireServer()
-- GiftPanel ClaimButton
Remotes.Gift_Claim:FireServer()
```

#2 [HIGH]: ProcessReceipt returns NotProcessedYet immediately while the profile is still loading, so a pending receipt that Roblox re-sends at join is refused again
Location: ServerScriptService.Services.MonetizationService:194-227, grantReceipt (mirror: ServerScriptService/Services/MonetizationService.luau:201); ServerScriptService.Services.PlayerData:1118-1126, canWrite (mirror: ServerScriptService/Services/PlayerData.luau:1119); ReplicatedStorage.Shared.Config.Balance:142-146
Expected: per the task, "NotProcessedYet until the profile is Ready and writable": a receipt is granted as soon as this server can write it.   Actual: grantReceipt checks canWrite once and returns NotProcessedYet immediately while DataState is "Loading". Loading covers the load, one Heartbeat and markReady, and can last about 40 s when the previous server still holds the lock (LockWaitSeconds 12 plus polls) or a same-server release is still running (up to CloseBudgetSeconds 25). Roblox re-sends an unprocessed receipt when the player next joins a server, which is exactly when this profile is still loading. That is why ProfileService's receipt example yields in GetPlayerProfileAsync until the profile loads.
Impact: suppose a player's first grant attempt failed: saveNow waited out an autosave, the visit was Unsaved, the player left mid-purchase, or the server shut down. That player paid real Robux and can stay unpaid across rejoins, because each re-send lands in the Loading window and is refused again. It never double-grants. This is the "Robux taken, nothing delivered" failure, so fix it before going Public.
Fix: luau-scripter — add PlayerData.waitForWritable. It yields until canWrite, and returns false once the profile resolves unwritable, the player leaves, the server closes or the timeout passes. Add Balance.Monetization.ReceiptLoadWaitSeconds = 60. In grantReceipt, call waitForWritable instead of the single canWrite check. The architecture's rule (no write possible → NotProcessedYet) still holds; the receipt now only waits for a profile that is still on its way to Ready.
Current code (Balance, lines 142-146):
```lua
	Monetization = {
		PassRetryAttempts = 3,
		PassRetrySeconds = 2,
		ReceiptLedgerSize = 100,
	},
```
Replacement code (Balance):
```lua
	Monetization = {
		PassRetryAttempts = 3,
		PassRetrySeconds = 2,
		ReceiptLedgerSize = 100,
		ReceiptLoadWaitSeconds = 60, -- ProcessReceipt waits this long for a profile still loading
	},
```
Current code (PlayerData, lines 1118-1126):
```lua
-- Loaded, writable, not releasing and DataState Ready.
function PlayerData.canWrite(player: Player): boolean
	local session = _sessions[player]
	return session ~= nil
		and session.state == STATE_RESOLVED
		and session.writable
		and not session.releasing
		and player:GetAttribute(DATA_STATE) == DATA_STATE_READY
end
```
Replacement code (PlayerData; canWrite unchanged, two additions after it):
```lua
-- Loaded, writable, not releasing and DataState Ready.
function PlayerData.canWrite(player: Player): boolean
	local session = _sessions[player]
	return session ~= nil
		and session.state == STATE_RESOLVED
		and session.writable
		and not session.releasing
		and player:GetAttribute(DATA_STATE) == DATA_STATE_READY
end

-- Still on the way to Ready: no session yet (PlayerAdded not handled), the load running, or a
-- writable load whose markReady has not run yet.
local function isStillLoading(player: Player, session: Session?): boolean
	if session == nil or session.state == STATE_LOADING then
		return true
	end
	return session.state == STATE_RESOLVED
		and session.writable
		and not session.releasing
		and player:GetAttribute(DATA_STATE) == DATA_STATE_LOADING
end

-- Yields until canWrite(player) (true), or until the profile resolves unwritable, the player leaves,
-- the server closes or timeoutSeconds pass (false). ProcessReceipt waits here: Roblox re-sends a
-- pending receipt when the player joins, while the profile is still loading.
function PlayerData.waitForWritable(player: Player, timeoutSeconds: number): boolean
	local deadline = os.clock() + timeoutSeconds
	while player.Parent == Players and not _closing do
		if PlayerData.canWrite(player) then
			return true
		end
		if not isStillLoading(player, _sessions[player]) or os.clock() >= deadline then
			return false
		end
		RunService.Heartbeat:Wait()
	end
	return false
end
```
Current code (MonetizationService, lines 194-227):
```lua
-- The grant: one update holds the ledger check, the grant and the ledger entry; then the save. The
-- second result is true when this call paid (false for a receipt already in the ledger).
local function grantReceipt(
	player: Player,
	row: DevProduct,
	purchaseKey: string
): (Enum.ProductPurchaseDecision, boolean)
	if not PlayerData.canWrite(player) then
		return NOT_PROCESSED, false
	end
	local paid = false
	local updated = PlayerData.update(player, function(draft: Profile)
		paid = false
		if draft.receipts[purchaseKey] ~= nil then
			return -- already granted: idempotent
		end
		draft.coins += row.coins or 0
		draft.growTokens += row.growTokens or 0
		draft.receipts[purchaseKey] = os.time()
		trimLedger(draft.receipts)
		paid = true
	end)
	if not updated then
		return NOT_PROCESSED, false
	end
	if not PlayerData.saveNow(player) then
		return NOT_PROCESSED, false -- Roblox retries; the ledger stops a second grant
	end
	GardenService.publish(player)
	if paid then
		GardenService.notify(player, "PurchaseThanks", rowIndex(Products.DevProducts, row))
	end
	return GRANTED, paid
end
```
Replacement code (MonetizationService, complete function):
```lua
-- The grant: one update holds the ledger check, the grant and the ledger entry; then the save. The
-- second result is true when this call paid (false for a receipt already in the ledger). A receipt
-- that arrives while the profile loads (Roblox re-sends pending receipts at join) waits for it.
local function grantReceipt(
	player: Player,
	row: DevProduct,
	purchaseKey: string
): (Enum.ProductPurchaseDecision, boolean)
	if not PlayerData.waitForWritable(player, Tuning.ReceiptLoadWaitSeconds) then
		return NOT_PROCESSED, false
	end
	local paid = false
	local updated = PlayerData.update(player, function(draft: Profile)
		paid = false
		if draft.receipts[purchaseKey] ~= nil then
			return -- already granted: idempotent
		end
		draft.coins += row.coins or 0
		draft.growTokens += row.growTokens or 0
		draft.receipts[purchaseKey] = os.time()
		trimLedger(draft.receipts)
		paid = true
	end)
	if not updated then
		return NOT_PROCESSED, false
	end
	if not PlayerData.saveNow(player) then
		return NOT_PROCESSED, false -- Roblox retries; the ledger stops a second grant
	end
	GardenService.publish(player)
	if paid then
		GardenService.notify(player, "PurchaseThanks", rowIndex(Products.DevProducts, row))
	end
	return GRANTED, paid
end
```

#3 [MEDIUM]: A pass turns on from the server-side PromptGamePassPurchaseFinished signal alone, with no ownership check
Location: ServerScriptService.Services.MonetizationService:162-170 (mirror: ServerScriptService/Services/MonetizationService.luau:162), plus lines 42-43 and 293-295
Expected: a pass is a paid grant, so the server confirms ownership with Roblox (UserOwnsGamePassAsync, as onJoin already does) before turning it on.   Actual: onPassPurchaseFinished calls activatePass whenever wasPurchased is true and the id is a known pass. The purchase prompt behind this signal runs in the client's CoreScripts, and the engine entry point `SignalPromptGamePassPurchaseFinished` exists in this Studio build (binary string check). A static read cannot confirm whether an elevated exploit executor can push that signal to the server in 2026, hence MEDIUM rather than HIGH.
Impact: if the signal can be spoofed, an exploiter gets 2x Growth, +1 Patch Slot or the Brass Can for the session without paying, and the coins earned faster are saved. Real buyers are unaffected: Roblox documents that UserOwnsGamePassAsync returns true after an in-game purchase. DevHooks PassGrant calls activatePass directly, so drills do not change.
Fix: luau-scripter — confirm ownership with checkOwnership before activatePass. Studio keeps trusting the signal, since Studio test purchases cannot be confirmed. Allow one confirmation per pass in flight, and clear the guard on leave.
Current code (lines 42-43):
```lua
local _initialized = false
local _owned: { [Player]: { [string]: boolean } } = {}
```
Replacement code:
```lua
local _initialized = false
local _owned: { [Player]: { [string]: boolean } } = {}
local _confirming: { [Player]: { [number]: boolean } } = {} -- pass ids whose purchase is being confirmed
```
Current code (lines 162-170):
```lua
local function onPassPurchaseFinished(player: Player, gamePassId: number, wasPurchased: boolean)
	if not wasPurchased then
		return
	end
	local row = Products.PassById[gamePassId]
	if row then
		activatePass(player, row)
	end
end
```
Replacement code (complete function):
```lua
-- The signal reports a prompt the client closed, so the pass turns on only once Roblox confirms the
-- ownership (UserOwnsGamePassAsync answers true after an in-game purchase). Studio test purchases
-- cannot be confirmed, so Studio trusts the signal. A failed check leaves the pass to the next join.
local function onPassPurchaseFinished(player: Player, gamePassId: number, wasPurchased: boolean)
	if not wasPurchased then
		return
	end
	local row = Products.PassById[gamePassId]
	if row == nil or MonetizationService.ownsPass(player, row.key) then
		return
	end
	local pending = _confirming[player]
	if pending == nil then
		pending = {}
		_confirming[player] = pending
	end
	if pending[gamePassId] then
		return -- one confirmation per pass at a time
	end
	pending[gamePassId] = true
	local confirmed = RunService:IsStudio() or checkOwnership(player, gamePassId)
	pending[gamePassId] = nil
	if confirmed then
		activatePass(player, row)
	end
end
```
Current code (lines 293-295):
```lua
function MonetizationService.clear(player: Player)
	_owned[player] = nil
end
```
Replacement code:
```lua
function MonetizationService.clear(player: Player)
	_owned[player] = nil
	_confirming[player] = nil
end
```

#4 [LOW]: A Store price that fails 3 lookups at server start stays missing for the rest of that server's life
Location: ServerScriptService.Services.MonetizationService:257-291 (mirror: ServerScriptService/Services/MonetizationService.luau:280); ReplicatedStorage.Shared.Config.Balance Monetization
Expected: the architecture's "spawned pcall loop" keeps every Price_<Key> available.   Actual: publishPrices runs once, and publishPrice gives up after PassRetryAttempts (3 tries, 2 s apart). The interface contract says the client hides any Store row that has no Price_<Key>.
Impact: if Roblox's web API has a blip at server start, that pass or product cannot be bought on that server until it restarts. Sales are lost, but no player loses Robux. (A client-side alternative: show the row with a placeholder price and prompt anyway, since Roblox's prompt shows the real price.)
Fix: luau-scripter — make publishPrice return true/false, and have publishPrices retry the failed rows every Balance.Monetization.PriceRetryRoundSeconds (60) until all are set. Apply after #2, because it edits the same Balance block.
Current code (Balance, after #2):
```lua
		ReceiptLoadWaitSeconds = 60, -- ProcessReceipt waits this long for a profile still loading
	},
```
Replacement code (Balance):
```lua
		ReceiptLoadWaitSeconds = 60, -- ProcessReceipt waits this long for a profile still loading
		PriceRetryRoundSeconds = 60, -- a failed Price_<Key> lookup is tried again this often
	},
```
Current code (MonetizationService, lines 257-291):
```lua
local function publishPrice(key: string, id: number, infoType: Enum.InfoType)
	for attempt = 1, Tuning.PassRetryAttempts do
		local ok, info =
			pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, infoType)
		if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
			ReplicatedStorage:SetAttribute(Attr.PricePrefix .. key, info.PriceInRobux)
			return
		end
		warn(
			"MonetizationService: price of "
				.. key
				.. " try "
				.. attempt
				.. " failed: "
				.. tostring(info)
		)
		if attempt < Tuning.PassRetryAttempts then
			task.wait(Tuning.PassRetrySeconds)
		end
	end
end

-- Price_<Key> for every row with a real id (a hidden row gets none). Runs in its own thread.
local function publishPrices()
	for _, row in Products.Passes do
		if Products.isRealId(row.gamePassId) then
			publishPrice(row.key, row.gamePassId, Enum.InfoType.GamePass)
		end
	end
	for _, row in Products.DevProducts do
		if Products.isRealId(row.productId) then
			publishPrice(row.key, row.productId, Enum.InfoType.Product)
		end
	end
end
```
Replacement code (complete block):
```lua
local function publishPrice(key: string, id: number, infoType: Enum.InfoType): boolean
	for attempt = 1, Tuning.PassRetryAttempts do
		local ok, info =
			pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, infoType)
		if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
			ReplicatedStorage:SetAttribute(Attr.PricePrefix .. key, info.PriceInRobux)
			return true
		end
		warn(
			"MonetizationService: price of "
				.. key
				.. " try "
				.. attempt
				.. " failed: "
				.. tostring(info)
		)
		if attempt < Tuning.PassRetryAttempts then
			task.wait(Tuning.PassRetrySeconds)
		end
	end
	return false
end

type PriceRow = { key: string, id: number, infoType: Enum.InfoType }

-- Price_<Key> for every row with a real id (a hidden row gets none). Runs in its own thread; a row
-- whose lookup failed is tried again every PriceRetryRoundSeconds until it is set, so a failure at
-- server start never hides that Store row for the server's whole life.
local function publishPrices()
	local pending: { PriceRow } = {}
	for _, row in Products.Passes do
		if Products.isRealId(row.gamePassId) then
			table.insert(
				pending,
				{ key = row.key, id = row.gamePassId, infoType = Enum.InfoType.GamePass }
			)
		end
	end
	for _, row in Products.DevProducts do
		if Products.isRealId(row.productId) then
			table.insert(
				pending,
				{ key = row.key, id = row.productId, infoType = Enum.InfoType.Product }
			)
		end
	end
	while #pending > 0 do
		local failed: { PriceRow } = {}
		for _, row in pending do
			if not publishPrice(row.key, row.id, row.infoType) then
				table.insert(failed, row)
			end
		end
		pending = failed
		if #pending > 0 then
			task.wait(Tuning.PriceRetryRoundSeconds)
		end
	end
end
```

KID SAFETY:
- Paid grants: developer products are granted only in ProcessReceipt at ServerScriptService.Services.MonetizationService (processReceipt → grantReceipt: one update with the ledger, then saveNow). Passes come from UserOwnsGamePassAsync at join and the server-side PromptGamePassPurchaseFinished (issue #3 hardens it). No client purchase code exists yet.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:305 (script_grep "ProcessReceipt": every other hit is a comment)
- PolicyService: not applicable, since nothing paid is random and there is no paid trading. Mutations are free and rolled from real age only; Instant Grow adds a fixed 3,600 s; coin packs and passes are deterministic.
- Free text between players: none. The place has no TextBox: search_game_tree finds only Studio's own plugin GUI under RobloxPluginGuiService. The server writes only Roblox DisplayNames, into fixed templates (Content.Text OwnerSign and BoardRow, the scale NameLabel, the shout argument).
- Client-supplied amount/reward/position/outcome: none. The Garden remotes take slotIndex (Garden_Plant also seedIndex), Shop_BuySeed takes a Content.Crops index, and Shop_BuySlot and Gift_Claim ignore every argument. The server decides every weight, coin, mutation, stock, price and position.

VERIFIED CORRECT:
- Security:
  - All 7 handlers start with RateLimiter.allow(player, "<Remote>") (GardenService 1067/1123/1163/1214; ShopService 194/235/272).
  - wholeInRange rejects non-numbers, NaN, ±inf, fractions and out-of-range values (GardenService 208-217, ShopService 65-74).
  - Garden_Plant (1066-1120): checks seedIndex 1..#Crops, slotIndex 1..5, an own patch (_patchOf), canWrite, unlocked, crop active, empty slot, a seed held and reach. The update re-checks the empty slot and the seed.
  - Garden_Water (1122-1160) and Garden_Boost (1162-1199): check planted, then the cooldown (Water) or the token and the 3-per-planting cap (Boost), then reach. All are re-checked inside the update.
  - Garden_Harvest (1213-1292): checks ripeness on a settled copy, rolls the mutation from real age, and makes the sale in one update that re-checks crop and plantedAt. Nothing yields between the check and the update, so neither a second request nor the 5 s tick can double-sell.
  - Shop_BuySeed (193-231): checks a Crops index, hasPatch, canWrite, listed stock and coins, and applies the per-window limit inside the update. shopWindow and shopBought are saved, so a server hop never refills a window.
  - Shop_BuySlot (234-267): sells the next slot only, priced from Balance, with reach and a re-check of slotsBought.
  - Gift_Claim (271-305): the day check, the grant and the daily stamp happen in one update.
  - Studio-only surfaces:
    - DevHooks is created only under RunService:IsStudio() (Main 326-335), in ServerStorage.
    - Every dev() errors outside Studio (PlayerData 1379, GardenService 1485, ShopService 391, MonetizationService 319).
    - DevOwnedPasses (MonetizationService 124), DevSeedJson (PlayerData 692), DevDayOffset (PlayerData 1100) and DevDataMode/DevStoreTag (PlayerData 1414) are read only in Studio.
    - In Edit, ServerStorage holds only Templates: no DevHooks, no Dev* attributes, no AgentHelpers.
  - ShopSecrets stays in ServerScriptService. ReplicatedStorage holds only Assets, Remotes and the Shared config.
- Money:
  - The place has exactly one ProcessReceipt assignment.
  - The grant, the ledger entry and the trim happen in one PlayerData.update (MonetizationService 205-215), with `paid` reset at the top of the mutator.
  - If the update or saveNow returns false, the receipt gets NotProcessedYet. PurchaseGranted, the publish and the thanks toast happen only after the save has landed.
  - Double-grant paths, walked and closed:
    - Roblox retries: the ledger stops a second grant.
    - Two receipts at once: saveNow serialises on session.saving, and each snapshot holds its own grant.
    - The player leaves mid-receipt: the release snapshot holds the grant and the ledger entry, and a later saveNow finds the session releasing.
    - Server hop or session-lock takeover: every save transform requires its own lock id, so a write after a takeover or a release is refused.
    - Ledger trim: the newest 100 entries are kept, so a trimmed entry would need 100 newer purchases before its retry.
  - Grants match Products: CoinsS 3,000, CoinsM 15,000 and CoinsL 60,000 coins; InstantGrow +1 growToken. All 7 ids match state.json products, so C1 is cleared.
  - Passes:
    - UserOwnsGamePassAsync runs in pcall, 3 tries 2 s apart (92-112), cached in _owned and mirrored to the Pass_<Key> attributes.
    - Growth2x settles before the rate flips (153-156).
    - ExtraSlot opens slot 5 through isUnlocked (GardenService 394-402) and publish.
    - BrassCan adds PassWaterSeconds (GardenService 1140-1142).
    - A pass check that fails at join under-credits for that session; the architecture accepts this under Risk Areas.
  - GetProductInfoAsync is a member name in the installed Studio build (binary string check). Whether it succeeds at runtime is under Not confirmed.
- Data:
  - Studio never opens GiantPumpkinPlayer_v1:
    - Live servers use Data.StoreName (PlayerData 1414-1416).
    - Studio uses Memory, or StoreName.."_Studio_"..tag (1418-1447).
    - resolveStore refuses the launch name in Studio (475-479), and Main asserts the name (61-64).
  - Every store call is pcall(store.UpdateAsync, ...) inside withRetry (the dev GetAsync also runs in pcall), and the store resolves lazily on the first load (459-488).
  - Session lock:
    - Acquire never overwrites a corrupt, unversioned or newer value (608-626).
    - Acquire refuses a fresh foreign lock, then takes that same lock over after LockWaitSeconds (751-758), so a stale lock frees in about 12-15 s.
    - Saves require our own lock (881-888), and the release writes _lock = nil (890).
  - update (1057-1084) never yields. It refuses a non-writable or releasing session, and any draft that reconcile would change (NaN, ±inf, negative, fraction, wrong type).
  - Every writer stays in whole numbers: settledGrowth 350, weightOf 362 and the sale's coins 1235 all use math.floor.
  - Saving and release:
    - saveNow (1132-1159) waits up to 10 s for an autosave in flight and returns true only on "saved".
    - Autosave runs every 60 s.
    - BindToClose releases every session within 25 s (1027-1049).
    - Release on leave runs after GardenService's final settle (Main 178-188), and a same-server rejoin waits for it (_releasing, PlayerData 677-688).
- Memory and lifecycle:
  - Every player-keyed table is cleared on leave (Main 206-215; RateLimiter.clear; GardenService.clear 1395-1415; MonetizationService.clear 293-295; PlayerData.release 1019-1023).
  - A late remote from a leaving player cannot recreate a RateLimiter entry (RateLimiter 15-17).
  - joinData stops on a stale join token (Main 138-166).
- Growth and fairness:
  - settledGrowth caps each gap at 8 h and clamps a future accruedAt to 0 (GardenService 348-351), using server os.time only.
  - A future plantedAt is never ripe, and its mutation age clamps to 0 (768).
  - The roll uses only now − plantedAt (1233). Water, boost and Instant Grow change growthSec, never plantedAt.
  - The tick settles only players whose join credit has run (_ready, 1434), so a pass owner's offline gap is never settled at 1x first.
  - The never-stuck seed needs fewer than 20 coins, no seed held and nothing planted (ShopService 160-191). Every harvest pays at least the seed price (20 or more), so the free seed cannot be farmed.
- Cross-system:
  - The 8 RemoteEvents exist under ReplicatedStorage.Remotes, and Main asserts them (67-75).
  - Ui_Notify has no server handler (server-to-client only). Its payloads match the Content layouts: numbers, plus a DisplayName in shouts.
  - The place has no FireServer, OnServerInvoke, loadstring, SetAsync, RemoveAsync, IncrementAsync, PolicyService or TextBox.
- Deviations (a)-(j), lens A:
  - (a) Safe: the handed-in lookups default to fail-closed (false, no-op), and init sets them before Main connects PlayerAdded (Main 107-110, then 337-341).
  - (b) Correct and needed: the final settle still sees Growth2x (Main 181-182).
  - (c) No id, key or grant changed.
  - (d) No money value changed.
  - (e) Studio-only.
  - (f) and (g) Kid-safe: DisplayName in fixed templates only.
  - (h) Every Garden remote and both shop purchases refuse a waiting player (no patch). Gift_Claim stays allowed, as the architecture says.
  - (i) Guarded by tutorialStep == Replanted inside the update.
  - (j) Server-side tags only.
- Conventions: --!strict is on line 1 of all 12 scripts. Only task.* is used (no bare wait, spawn or delay per script_grep). Every tunable lives in Balance, and remotes are named Domain_Action.
- Not confirmed:
  - (1) That the server boots clean and Main's asserts pass in a play session (playtester Test 8).
  - (2) That the seven Price_<Key> attributes appear on ReplicatedStorage within about 10 s of server start (Server datamodel). A missing one hides that Store row.
  - (3) After #2: in one Server-datamodel chunk, run DevHooks FailNext(2), task.spawn Rejoin(name), task.wait(0.2), then Receipt(name, "CoinsS", "drill-load-1"). Expect "PurchaseGranted" once DataState turns Ready and Coins +3,000 exactly once. Sending the same purchaseId again should return "PurchaseGranted (already in ledger)". Today's code returns "NotProcessedYet".
  - (4) After #3: that UserOwnsGamePassAsync answers true right after a real in-game pass purchase. Roblox documents that it does; one real purchase on the published place would prove it.
  - (5) For the client lens: no TextBox anywhere; the Store stays hidden unless DataState == "Ready" and Price_<Key> exists; every Prompt*PurchaseFinished handler is UI-only (R2).

WAITING ON AIDEN:
- None

FIX ORDER: #2 first, in this order: the Balance key, then PlayerData.waitForWritable, then MonetizationService.grantReceipt. Then #3 and #4 in the same MonetizationService rewrite (#4's Balance edit follows #2's). #1 is independent and lands with GardenController (in progress). Then mirror and mirror-gate, then re-review. Do not set the experience Public before #2 and #3 are applied and re-reviewed.

VERDICT: NEEDS FIXES
