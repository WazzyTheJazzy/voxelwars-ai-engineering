=== REVIEW REPORT ===
Cycle: 1 (one-shot game "Giant Pumpkin"; it goes Public this session, with real game passes and developer products)
Studio: 0615d94b-491d-46e4-a6a9-93a06fecb22a (place "Pumpkin Game", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/08-luau-reviewer-client.md
Architecture: T-Interactive/games/giant-pumpkin/architecture.md
Task: LENS C, the client: StarterGui.GardenGui (tree), GardenController and UIAnimations (LocalScripts), checked against the server contract in 03-luau-scripter-core.md; the parallel server fix round is not reviewed here.
Scope: MEDIUM — 6 scripts read in full (3,233 lines: GardenController 1,983, UIAnimations 116, Content 437, Balance 171, Products 115, MonetizationService 411, the last for its Pass_/Price_/notify contract only), 27 integration points checked (7 remote handlers, 12 Ui_Notify fire sites, every attribute writer, Main's join order, Patch1's slots/prompts/anchors/ArrivalPoint, ShopPrompt, PumpkinPreview, the GardenGui tree); out of scope: the server fix round (MonetizationService, PlayerData, Balance, GardenService.updateTag; Game Master's instruction), server-side validation (reports 05 and 06), visual polish (ui-designer, step 4b)
Completeness: every in-scope script read to its last line (GardenController 1,983/1,983 incl. the trailing empty line, UIAnimations 116/116); bytes and hash equal the fresh mirror manifest (15:31:46Z: 64,250 B / djb2 2279471708 and 4,415 B / 3684237162), which equal the scripter's upload
Play session: none (Edit-datamodel tree reads succeeded, which Studio refuses while playing; read-only tools only, nothing started by me)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (the scripter's scratch run on the exact Studio bytes, 14 scripts); the official reports/gate-full-1.json (15:31:59Z, mirror 15:31:46Z, 14 files incl. both client scripts) also shows 0 findings, 0 blocking
- R1 ServerScriptService/Services/GardenService.luau:1724 (Garden_Plant; earlier official run, gate-server-core.json, 12 server files) — resolved, FIX applied by this build: StarterGui/GardenGui/GardenController.client.luau:1509 `Remotes.Garden_Plant:FireServer(slotIndex, seedIndex)`; no issue
- R1 ServerScriptService/Services/GardenService.luau:1725 (Garden_Water) — resolved: GardenController.client.luau:1549 `Remotes.Garden_Water:FireServer(slotIndex)`; no issue
- R1 ServerScriptService/Services/GardenService.luau:1726 (Garden_Harvest) — resolved: GardenController.client.luau:1559 `Remotes.Garden_Harvest:FireServer(slotIndex)`; no issue
- R1 ServerScriptService/Services/GardenService.luau:1727 (Garden_Boost) — resolved: GardenController.client.luau:1552 `Remotes.Garden_Boost:FireServer(slotIndex)`; no issue
- R1 ServerScriptService/Services/ShopService.luau:382 (Shop_BuySeed) — resolved: GardenController.client.luau:1516 `Remotes.Shop_BuySeed:FireServer(stockIndex)`; no issue
- R1 ServerScriptService/Services/ShopService.luau:383 (Shop_BuySlot) — resolved: GardenController.client.luau:1563 `Remotes.Shop_BuySlot:FireServer()`; no issue
- R1 ServerScriptService/Services/ShopService.luau:384 (Gift_Claim) — resolved: GardenController.client.luau:1522 `Remotes.Gift_Claim:FireServer()`; no issue

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 4)

#1 [MEDIUM]: During the guide, slot 2's unaffordable "Unlock" ties with slot 1's Plant/Harvest on the E key
Location: StarterGui.GardenGui.GardenController:670-686 (actionFor) and :1860-1861 (onPlayerAttribute)   (mirror: StarterGui/GardenGui/GardenController.client.luau:672 and :1860)
Expected: the guide's presses at the gate land on slot 1 (architecture Retention Design: the player arrives facing slot 1 with a "Plant 🌱" arrow; PLAY-TEST WALKTHROUGH steps 2, 5 and 7 press E at (−44, 4, −40) and expect slot 1's Plant / Harvest)   Actual: actionFor enables slot 2's ActionPrompt as "Unlock 300 🟡" whenever slot 2 is the next bought slot, affordable or not (scripter interpretation (b), which follows the architecture's "next locked slot" rule). Studio geometry: Patch1.Slot1.PromptAnchor (−44, 2.5, −45) and Patch1.Slot2.PromptAnchor (−44, 2.5, −35) are exactly equidistant from Patch1.Gate.ArrivalPoint (−40, 4, −40) (6.58 studs) and from the walkthrough point (−44, 4, −40) (5.22 studs). Both ActionPrompts are KeyboardKeyCode E / GamepadKeyCode ButtonX, Exclusivity OnePerButton, MaxActivationDistance 12, so only one of them shows and the winner is decided by sub-stud drift. The architecture's patch layout repeats this on all six patches.
Impact: in the first seconds about half of new players see "Unlock 300 🟡 · Slot 2" beside a guide arrow that says "Plant 🌱" on slot 1. Pressing E then gives the toast "Slot 2 opens at 300 🟡" instead of the seed picker. The computer-player's E presses at walkthrough steps 2, 5 and 7 hit slot 2 about as often (no SeedPicker, no harvest), so the walkthrough is flaky. Nothing is lost or charged: 0 coins can never buy the slot.
Fix: luau-scripter — while TutorialStep < Balance.Tutorial.DoneStep, offer Unlock only once it is affordable (no new top-level local), and redraw the prompts when TutorialStep changes. After the guide, interpretation (b) stands as built. No world or architecture change is needed if this lands.
Current code (a), lines 670-686:
```lua
-- What the slot's ActionPrompt does now: plant an empty unlocked slot, harvest a ripe one, unlock
-- the next bought slot, or open the Store at the locked pass slot. nil keeps the prompt off.
local function actionFor(index: number, state: SlotState, nextBought: number): string?
	if state.unlocked then
		if state.crop == "" then
			return ACTION.Plant
		elseif state.ripe then
			return ACTION.Harvest
		end
		return nil
	elseif index == nextBought then
		return ACTION.Unlock
	elseif index == Balance.Slots.PassSlot and extraSlotForSale() then
		return ACTION.Store
	end
	return nil
end
```
Replacement code (a) (complete function, paste as-is):
```lua
-- What the slot's ActionPrompt does now: plant an empty unlocked slot, harvest a ripe one, unlock
-- the next bought slot, or open the Store at the locked pass slot. nil keeps the prompt off.
-- While the guide runs (TutorialStep below Balance.Tutorial.DoneStep) the next bought slot is
-- offered only once affordable: slot 2's PromptAnchor is exactly as far as slot 1's from the
-- gate's ArrivalPoint and from the aisle centre, and both ActionPrompts are E with OnePerButton,
-- so an unaffordable Unlock would take the guide's Plant and Harvest presses about half the time.
local function actionFor(index: number, state: SlotState, nextBought: number): string?
	if state.unlocked then
		if state.crop == "" then
			return ACTION.Plant
		elseif state.ripe then
			return ACTION.Harvest
		end
		return nil
	elseif index == nextBought then
		local guideDone = attrNumber(localPlayer, Attr.TutorialStep) >= Balance.Tutorial.DoneStep
		local affordable = attrNumber(localPlayer, Attr.Coins) >= (SlotPrices[index] or math.huge)
		return if guideDone or affordable then ACTION.Unlock else nil
	elseif index == Balance.Slots.PassSlot and extraSlotForSale() then
		return ACTION.Store
	end
	return nil
end
```
Current code (b), lines 1860-1861:
```lua
	elseif name == Attr.TutorialStep then
		markDirty("cue", "pulses")
```
Replacement code (b):
```lua
	elseif name == Attr.TutorialStep then
		markDirty("prompts", "cue", "pulses")
```
Verification: play session at TutorialStep 0, character at Patch1.Gate.ArrivalPoint and at (−44, 4, −40): Patch1.Slot2.PromptAnchor.ActionPrompt.Enabled reads false on the Client and every E press opens GardenGui.SeedPicker; once TutorialStep reads 6 with Coins below 300, slot 2's prompt reads "Unlock 300 🟡" again within one second.

#2 [LOW]: Slot 5's "+1 Patch Slot ✨" prompt is offered while the Store cannot list the pass
Location: StarterGui.GardenGui.GardenController:665-668 (extraSlotForSale) and :1885-1886 (onSharedAttribute)   (mirror: StarterGui/GardenGui/GardenController.client.luau:665 and :1885)
Expected: the world prompt that opens the Store appears only when the Store shows the ExtraSlot row (renderStore lists a row only once Price_<Key> exists)   Actual: extraSlotForSale checks a real id and not-owned, but not Price_ExtraSlot; MonetizationService publishes the prices in a background loop and retries a failed lookup every Balance.Monetization.PriceRetryRoundSeconds (60 s)
Impact: on a server whose price lookup has not succeeded yet, E at slot 5 opens a Store without the +1 Patch Slot row (or the "The store opens in a moment ✨" label). No purchase, price or grant is affected.
Fix: luau-scripter — add the Price_ExtraSlot presence check and redraw the prompts when a Price_ attribute arrives.
Current code (a), lines 665-668:
```lua
local function extraSlotForSale(): boolean
	return extraSlotPass ~= nil
		and localPlayer:GetAttribute(Attr.PassPrefix .. EXTRA_SLOT_PASS) ~= true
end
```
Replacement code (a):
```lua
-- The pass slot's prompt opens the Store, so it is offered only while the Store lists the pass: a
-- real id, a published Price_ExtraSlot, and not owned.
local function extraSlotForSale(): boolean
	return extraSlotPass ~= nil
		and ReplicatedStorage:GetAttribute(Attr.PricePrefix .. EXTRA_SLOT_PASS) ~= nil
		and localPlayer:GetAttribute(Attr.PassPrefix .. EXTRA_SLOT_PASS) ~= true
end
```
Current code (b), lines 1885-1886:
```lua
	elseif startsWith(name, Attr.PricePrefix) then
		markDirty("store")
```
Replacement code (b):
```lua
	elseif startsWith(name, Attr.PricePrefix) then
		markDirty("store", "prompts")
```

#3 [LOW]: Owned passes read "Buy" until the join pass check publishes Pass_<Key>
Location: StarterGui.GardenGui.GardenController:1114-1133 (renderStore) and :1532-1535 (buyStoreRow)   (mirror: StarterGui/GardenGui/GardenController.client.luau:1116 and :1532)
Expected: an owned pass reads "Owned ✅" and is never prompted   Actual: DataState turns Ready at ServerScriptService.Main:159 (markReady) before MonetizationService.onJoin (Main:160) has finished its UserOwnsGamePassAsync checks (up to PassRetryAttempts tries, PassRetrySeconds apart); in that window Pass_<Key> is nil, renderStore reads it as not owned and the row reads "Buy"
Impact: a tap in the first seconds of a visit opens Roblox's "you already own this item" dialog; nothing is charged or granted. Cosmetic.
Fix: luau-scripter — treat a nil Pass_<Key> as "not known yet": dimmed in renderStore, and no prompt in buyStoreRow. The server always writes true or false at the end of the join check (MonetizationService:155-157) and on a purchase (:177).
Current code (a), lines 1114-1133:
```lua
-- A row shows once the server has published its Price_<Key>; an owned pass reads Owned; a
-- developer product is dimmed while the profile is not Ready.
local function renderStore()
	local ready = isReady()
	local shown: { GuiObject } = {}
	for _, row in storeRows do
		local price = finiteNumber(ReplicatedStorage:GetAttribute(Attr.PricePrefix .. row.key))
		row.frame.Visible = price ~= nil
		if price then
			local owned = row.passId ~= nil
				and localPlayer:GetAttribute(Attr.PassPrefix .. row.key) == true
			row.price.Text = string.format(TEXT.Robux, formatWhole(price))
			row.buy.Text = if owned then TEXT.Owned else TEXT.Buy
			setDimmed(row.buy, owned or (row.productId ~= nil and not ready))
			table.insert(shown, row.frame)
		end
	end
	screen.storeEmpty.Visible = #shown == 0
	layoutRows(screen.storeList, screen.storeLayout, shown)
end
```
Replacement code (a) (complete function):
```lua
-- A row shows once the server has published its Price_<Key>; an owned pass reads Owned. A pass is
-- dimmed until the server's join check has published its Pass_<Key> (DataState turns Ready before
-- that check ends), and a developer product is dimmed while the profile is not Ready.
local function renderStore()
	local ready = isReady()
	local shown: { GuiObject } = {}
	for _, row in storeRows do
		local price = finiteNumber(ReplicatedStorage:GetAttribute(Attr.PricePrefix .. row.key))
		row.frame.Visible = price ~= nil
		if price then
			local passState = if row.passId ~= nil
				then localPlayer:GetAttribute(Attr.PassPrefix .. row.key)
				else nil
			local owned = passState == true
			local passUnknown = row.passId ~= nil and passState == nil
			row.price.Text = string.format(TEXT.Robux, formatWhole(price))
			row.buy.Text = if owned then TEXT.Owned else TEXT.Buy
			setDimmed(row.buy, owned or passUnknown or (row.productId ~= nil and not ready))
			table.insert(shown, row.frame)
		end
	end
	screen.storeEmpty.Visible = #shown == 0
	layoutRows(screen.storeList, screen.storeLayout, shown)
end
```
Current code (b), lines 1532-1535:
```lua
	if passId then
		if localPlayer:GetAttribute(Attr.PassPrefix .. row.key) == true then
			return
		end
```
Replacement code (b):
```lua
	if passId then
		if localPlayer:GetAttribute(Attr.PassPrefix .. row.key) ~= false then
			return -- owned, or the join check has not answered yet
		end
```

#4 [LOW]: PumpkinPreview is waited on without a bound at load
Location: StarterGui.GardenGui.GardenController:425-430 (modelOf), :529-530, :842-859 (stagePreview), :890-894 (buildIndex)   (mirror: StarterGui/GardenGui/GardenController.client.luau:529)
Expected: no endless wait on a child that only one panel needs (Task focus 3); PumpkinPreview feeds only the Index art   Actual: `ReplicatedStorage:WaitForChild("Assets"):WaitForChild("PumpkinPreview")` runs at top level, before any handler is connected (the connections start at :1941)
Impact: none today (ReplicatedStorage.Assets.PumpkinPreview exists with its 5 unions). If it is ever renamed or removed, the controller stalls for good: no HUD, no prompts, no remotes, so the game is unplayable instead of the Index losing its art.
Fix: luau-scripter — resolve it once in buildIndex with FindFirstChild and skip the art when it is missing (net 0 top-level locals: modelOf becomes findPreview).
Current code (a), lines 425-430:
```lua
local function modelOf(instance: Instance): Model
	if instance:IsA("Model") then
		return instance
	end
	error("GardenController: ReplicatedStorage.Assets.PumpkinPreview must be a Model")
end
```
Replacement code (a):
```lua
-- ReplicatedStorage.Assets.PumpkinPreview, looked up once when the Index is first built (never
-- waited on at load): a missing or renamed preview leaves the Index cells without art and warns,
-- instead of stalling every prompt and panel behind an endless WaitForChild.
local function findPreview(): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local preview = if assets then assets:FindFirstChild("PumpkinPreview") else nil
	if preview and preview:IsA("Model") then
		return preview
	end
	warn("GardenController: no ReplicatedStorage.Assets.PumpkinPreview; the Index shows no art")
	return nil
end
```
Current code (b), lines 529-530:
```lua
local previewTemplate =
	modelOf(ReplicatedStorage:WaitForChild("Assets"):WaitForChild("PumpkinPreview"))
```
Replacement code (b):
```lua
local previewTemplate: Model? = nil -- PumpkinPreview, found by buildIndex on the first Index open
```
Current code (c), lines 842-859:
```lua
-- A recoloured PumpkinPreview clone and a camera that frames its bounding sphere from the face side
-- (the face looks at -Z).
local function stagePreview(viewport: ViewportFrame, crop: Crop, mutation: Mutation?)
	local model = previewTemplate:Clone() :: Model
	dressPreview(model, crop, mutation)
	model.Parent = viewport
	local boxCFrame, size = model:GetBoundingBox()
	local fieldOfView = STYLE.PreviewFieldOfView
	local distance = (size.Magnitude / 2) / math.tan(math.rad(fieldOfView / 2))
	local centre = boxCFrame.Position
	local camera = Instance.new("Camera")
	camera.Name = "PreviewCamera"
	camera.FieldOfView = fieldOfView
	camera.CFrame =
		CFrame.lookAt(centre + Vector3.new(0, size.Y * STYLE.PreviewElevation, -distance), centre)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end
```
Replacement code (c) (complete function):
```lua
-- A recoloured PumpkinPreview clone and a camera that frames its bounding sphere from the face side
-- (the face looks at -Z). Without a preview the cell keeps its name and weight, without art.
local function stagePreview(viewport: ViewportFrame, crop: Crop, mutation: Mutation?)
	local template = previewTemplate
	if template == nil then
		return
	end
	local model = template:Clone() :: Model
	dressPreview(model, crop, mutation)
	model.Parent = viewport
	local boxCFrame, size = model:GetBoundingBox()
	local fieldOfView = STYLE.PreviewFieldOfView
	local distance = (size.Magnitude / 2) / math.tan(math.rad(fieldOfView / 2))
	local centre = boxCFrame.Position
	local camera = Instance.new("Camera")
	camera.Name = "PreviewCamera"
	camera.FieldOfView = fieldOfView
	camera.CFrame =
		CFrame.lookAt(centre + Vector3.new(0, size.Y * STYLE.PreviewElevation, -distance), centre)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end
```
Current code (d), lines 890-894:
```lua
local function buildIndex()
	if indexBuilt then
		return
	end
	indexBuilt = true
```
Replacement code (d):
```lua
local function buildIndex()
	if indexBuilt then
		return
	end
	indexBuilt = true
	previewTemplate = findPreview()
```

#5 [LOW]: The architecture's slot-1 glow (client Highlight) is not built
Location: StarterGui.GardenGui.GardenController:763 and :1046-1058 (renderCue)   (mirror: StarterGui/GardenGui/GardenController.client.luau:763 and :1046)
Expected: Retention Design "slot 1, which glows (client Highlight), with a "Plant 🌱" arrow"; Patches zone Life "the slot-1 glow"   Actual: the GuideCue arrow and the CueLabel only; script_grep "Highlight" finds nothing in the place
Impact: a weaker first-60-second cue than designed; the arrow already points at the right slot, so nothing is blocked.
Fix: luau-scripter — add one client-only outline Highlight that follows the guide's slot target while TutorialStep < DoneStep (+1 top-level local: 177 of the 200 limit). Or the Game Master records the arrow as the accepted replacement and this issue closes without code.
Current code (a), line 763:
```lua
local guideCue, cueText = makeGuideCue()
```
Replacement code (a):
```lua
local guideCue, cueText = makeGuideCue()
-- The slot the guide points at also glows (architecture Retention Design: slot 1 "glows (client
-- Highlight)"): one client-only outline Highlight under the camera; renderCue moves it.
local guideGlow = Instance.new("Highlight")
guideGlow.Name = "GuideGlow"
guideGlow.FillTransparency = 1
guideGlow.OutlineColor = Color3.fromHex(STYLE.CueColor)
guideGlow.DepthMode = Enum.HighlightDepthMode.Occluded
guideGlow.Enabled = false
guideGlow.Parent = workspace.CurrentCamera
```
Current code (b), lines 1046-1058:
```lua
local function renderCue()
	local text, adornee = cueTarget()
	local shown = text or ""
	if screen.cueLabel.Text ~= shown then
		screen.cueLabel.Text = shown
	end
	screen.cueLabel.Visible = text ~= nil
	if cueText.Text ~= shown then
		cueText.Text = shown
	end
	guideCue.Adornee = adornee
	guideCue.Enabled = text ~= nil and adornee ~= nil
end
```
Replacement code (b) (complete function):
```lua
local function renderCue()
	local text, adornee = cueTarget()
	local shown = text or ""
	if screen.cueLabel.Text ~= shown then
		screen.cueLabel.Text = shown
	end
	screen.cueLabel.Visible = text ~= nil
	if cueText.Text ~= shown then
		cueText.Text = shown
	end
	guideCue.Adornee = adornee
	guideCue.Enabled = text ~= nil and adornee ~= nil
	-- The guide's slot target glows while the guide runs (not the stall, not the come-back cue).
	local guiding = attrNumber(localPlayer, Attr.TutorialStep) < Balance.Tutorial.DoneStep
	local glowTarget: BasePart? = nil
	if guiding and adornee ~= stallCounter then
		glowTarget = adornee
	end
	guideGlow.Adornee = glowTarget
	guideGlow.Enabled = glowTarget ~= nil
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:368 (grantReceipt :234-265); the client only calls PromptGamePassPurchase / PromptProductPurchase in pcall (GardenController:1536, :1538) and connects no Prompt*PurchaseFinished (script_grep "PurchaseFinished": only MonetizationService:185 and :369, server side)
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:368 (MonetizationService.init, run once from Main:110)
- PolicyService: not applicable, no paid random items or paid trading: seeds are fixed items at a shown coin price; the mutation is a free roll at harvest on real age (GardenService:1234 passes now − plantedAt), never sold; Instant Grow and 2x Growth add growthSec, not age; no trading exists. The questionnaire answer stays Aiden's existing gate.
- Free text between players: none; GardenGui holds 0 TextBox (search_game_tree TextBox: the only hit in the DataModel is Studio's own RobloxPluginGuiService.MaterialPicker UI, not game content); the shout banner shows a server-sent DisplayName (Ui_Notify is server-to-client only, GardenService:873) and the client accepts a name only for Shout* message ids (GardenController:1434-1441)
- Client-supplied amount/reward/position/outcome: none; the 7 fires carry slotIndex (own slot 1..5), seedIndex / stockIndex (a Content.Crops row index) or nothing

SCRIPTER NOTES (reports/04-luau-scripter-client.md), judged:
- Note #1, the STYLE table: ACCEPTED, no change. Named presentation constants (list fractions, dim fade, pulse period, guide-arrow geometry, confetti, Index camera) in one frozen table are not magic numbers; every gameplay number and UI timing already comes from Balance. Moving STYLE into Balance.Ui later is optional and costs no top-level local.
- Note #2, ✅ instead of the brief's ✓: ACCEPTED. U+2705 is Emoji 1.0 with default emoji presentation and is drawn by the emoji fallback like 🟡; U+2713 is a text-presentation Dingbat from the same block as U+2715, which draws an empty box in GothamBold (luau-notes, KNOWN GOTCHAS, Glyphs). Keep ✅ unless a play capture proves ✓ renders.
- (a) slot-5 Store prompt: ACCEPTED, refined by LOW #2. Opening the Store instead of a purchase prompt from the world is the right call.
- (b) Unlock shown when unaffordable: ACCEPTED after the guide; during the guide it is the cause of MEDIUM #1.
- (c) pulses: ACCEPTED (one cue at a time; the Store never pulses).
- (d) products dimmed unless Ready, passes purchasable: ACCEPTED (a pass is a Roblox entitlement, re-checked at join and turned on by the server's PromptGamePassPurchaseFinished; a product receipt waits for a writable profile).
- (e) patch live only once slot 1 reads Unlocked: ACCEPTED and verified: Main:159-165 publishes the slots only after markReady, the pass check and GardenService.onJoin; releasePatch (GardenService:1312-1323) resets every slot to Unlocked false before the next owner, so no stale prompt can appear.
- (f) come-back cue: ACCEPTED.
- (g) extra elements and "Back next year 🎃": ACCEPTED (the never-stuck path; positive copy).
- (h) Grid and FestivalColumn inside IndexPanel.List; run-time rows and cells: ACCEPTED (the walkthrough's run-time paths SeedPicker.List.Row_patch and ShopPanel.List.Row_patch exist once the rows are built at start).
- (i) pixel-sized GuideCue with a fixed TextSize: ACCEPTED (a BillboardGui is world space; this avoids the cycle-12 TextScaled trap). Its text width is under "Not confirmed".
- Note #4, re-running the GUI builder wipes polish: a Game Master note, not code; agreed.

VERIFIED CORRECT:
- Security: the 7 fires are literal `Remotes.<Name>:FireServer(` calls on the one `Remotes` folder with the contract payloads: Garden_Plant(slotIndex, seedIndex) :1509, Shop_BuySeed(stockIndex) :1516, Gift_Claim() :1522, Garden_Water(slotIndex) :1549, Garden_Boost(slotIndex) :1552, Garden_Harvest(slotIndex) :1559, Shop_BuySlot() :1563, matching GardenService onPlant/onWater/onBoost/onHarvest (:1067-1293, wholeInRange on slotIndex and seedIndex) and ShopService onBuySeed/onBuySlot/onGiftClaim (:193-305). Each fire is preceded by the server's own rule (isReady, own patch live, slot state, canBuySeed mirrors stock minus this window's buys, coins and PatchIndex > 0) and nothing on screen changes after a fire except closing the plant picker, so no request is assumed to succeed. Ui_Notify (onNotify :1409-1457): index whole and 1..#Messages, every number finite or nil, a string name required for and only used by Shout* ids, any unfillable placeholder drops the message, Harvest needs crop 1..#Crops, coins and mutation 0..#Mutations. Prompts: only the 15 prompts of the own patch (PatchSlot tag + PatchIndex == own PatchIndex) are claimed, enabled and retexted; unbindPatch disables them; other patches are never touched. Purchases: PromptGamePassPurchase is skipped for an owned pass, PromptProductPurchase runs only while DataState is Ready; no grant, no Prompt*PurchaseFinished.
- Data: the client touches no DataStore; developer products are dimmed (renderStore :1127) and refused (buyStoreRow :1537) unless DataState is Ready, so a receipt never targets an unwritable session; Store rows hide until Price_<Key> exists (:1120-1121); an owned pass reads "Owned ✅" and is dimmed.
- Memory and lifecycle: GardenGui and the GuideCue are ResetOnSpawn false and nothing references the character, so respawns change nothing; the 5 slot AttributeChanged connections live in slotConnections and are dropped by unbindPatch before every rebind (PatchIndex change, or the 1 s retry while a bind is incomplete); rows, gift tiles and Index cells are built once and never destroyed; toasts and leaves are destroyed by task.delay; restTransparency is keyed by buttons that live for the session. Heartbeat: the clock-driven work runs once per server second (bindPatch early-returns when bound, one markDirty, the restock label only while the shop is open); the per-frame animate allocates no table (Vector3 is a native value); markDirty coalesces every attribute burst into one deferred flush, and flush clears flushQueued before rendering, so a failing render can never wedge the queue. WaitForChild is used only on required replicated dependencies (config modules, Remotes and its 8 events, PlayerGui; PumpkinPreview is LOW #4); world lookups (stall, slots, prompts, signs) use FindFirstChild and degrade gracefully (StreamingEnabled is false, so the whole map is present at game.Loaded). DataState Loading/Unsaved: prompts off, shop and gift dimmed, products dimmed, no cue; PatchIndex 0: WaitingFrame with the PatchWaiting copy (Active false, InputSink None, so it never blocks the HUD), shop dimmed (server hasPatch), gift and products still allowed exactly as the server allows them.
- Cross-system: every attribute name comes from Content.Attributes and has one writer: DataState (PlayerData:808/844/846/857), PatchIndex (GardenService:1308/1336), Coins, GrowTokens, TutorialStep, SlotsUnlocked, ShopWindowSeen, GiftReady, GiftTile, Seeds_<id>, ShopBought_<id>, Idx_<id>_<col> (publishPlayer :683-705; columns = Index.Columns + FestivalColumn, :1520-1523), slot Unlocked/Crop/WeightLbs/Ripe/WaterReadyAt/InstantGrows (refreshSlots :651-669, resetSlotAttributes :626-632), Pass_<Key> (MonetizationService:48), Price_<Key> (:300), ShopWindow/NextRestockAt/Stock_<id> (ShopService:132-135). Ui_Notify layouts match every fire site: notify :263, shouts :873 (crop, lbs, 0, mutation, DisplayName), Harvest :1285 (crop, lbs, coins, mutation), RowComplete :1287, TutorialDone :1032, PatchWaiting :1389; ShopService Restock :142, RareRestock :154, FreeSeed :188, SlotUnlocked :265, GiftClaimed :304; MonetizationService PassActive :179 (Passes index), PurchaseThanks :262 (DevProducts index); PlayerData NotSaved :181. Every Balance, Content and Products key the client reads exists. GardenGui tree: all 53 Screen fields with the expected classes, 6 hidden RowTemplates, Tile1..Tile7 with DayLabel/GiftLabel/CheckLabel/TodayStroke, 5 CloseButtons; ResetOnSpawn false, IgnoreGuiInset false, ZIndexBehavior Sibling. World: Patch1.Slot1..5 Models carry PatchIndex/SlotIndex (30 PatchSlot tags per the world-builder report), Soil unions, PromptAnchor with ActionPrompt (E/ButtonX), WaterPrompt (R/ButtonY), BoostPrompt (F/ButtonR1), all Enabled false, HoldDuration 0, ClickablePrompt true, MaxActivationDistance 12; PriceSign.SignGui.Glow on slots 2-5; Workspace.Map.Hub.SeedStall.Counter.ShopPrompt Enabled; ReplicatedStorage.Assets.PumpkinPreview (5 unions); 8 RemoteEvents. Walkthrough: Hud.ButtonBar.ShopButton, SeedPicker.List.Row_patch.PlantButton, ShopPanel.List.Row_patch.BuyButton, ShopPanel.CloseButton, HarvestCard and the TutorialDone toast are all produced by this client; the TutorialStep 0..6 cue flow (plant, water, harvest, stall, plant, then the come-back cue) follows the server's step writes in GardenService/ShopService.
- Conventions: --!strict on line 1 of both scripts; task.* only (no wait/spawn/delay; game.Loaded:Wait is an event wait); Instance.new then Parent last everywhere; 176 top-level locals recounted (limit 200), and the fold lost nothing: every NAME/MESSAGE/MODE/KIND/ACTION key used exists in its frozen table and findScreen fills all 53 Screen fields; gameplay numbers and UI timings from Balance, copy in TEXT, presentation constants in STYLE. UIAnimations: wires every GuiButton including row clones (DescendantAdded then task.defer), weak-keyed table, tweens only BackgroundColor3, the UIStroke colour and its UIScale, so it never fights setDimmed's transparencies; no remotes, state or grants; Balance.Ui.Button* all exist. Its RowTemplate name check never triggers (the templates are Frames/TextLabels; their child buttons are wired and their PressScale is cloned into each row and reused): harmless.
- Copy and UI behaviour: positive copy everywhere (TEXT, Content.Messages, the builder's static labels "🌱 Shop", "📖 Index", "🎁 Gift", "✨ Store", "X"); no "?", no "hurry"; the coin is 🟡; every glyph is Emoji 12 or older (🟡 is 12.0, the rest 1.0-era) plus the Latin-1 × and ·; no spin, reel, odds display or reveal delay (the harvest card shows weight, mutation and coins at once; confetti is 1 s of falling leaves); the Store never pulses.
- Mobile: every action has a touch path: the slot prompts and the ShopPrompt are ClickablePrompt (tap), everything else is a HUD or panel button; each of the 15 GuiButtons carries a TouchMinSize UISizeConstraint (BagButton's reads MinSize 44, 44); sampled elements are Scale-sized (WaitingFrame, StoreButton, CloseButton, the shop BuyButton); no keyboard-only input exists.
- Not confirmed: (1) the OnePerButton tie-break in #1 (playtest step given in #1); (2) --!strict Script Analysis: no analyzer is reachable through the MCP and I read the annotations by eye; open Script Analysis on GardenController once (a type warning would not change run-time behaviour); (3) that the folded Source compiles: the scripter's compile-only check and the enabled script are the evidence; I ran no code (read-only tools only); (4) glyph rendering of ✅, × and the · in the Harvest prompt's ObjectText, and the GuideCue text width (150 px billboard, TextSize 26, no wrap; "Buy a seed at the stall 🌱" is wider than the billboard): playtester capture, confirm nothing is clipped or drawn as a box; (5) that PromptTriggered fires on the Client for prompts enabled only on the Client: the walkthrough's E presses prove it.

WAITING ON AIDEN:
- None

FIX ORDER: #1 first (the only blocking item: actionFor and one markDirty line); LOW #2-#5 at the scripter's next touch in any order (no two edit the same lines; #2 changes extraSlotForSale, which #1's actionFor calls, without changing its signature). Each "Current code" block is an exact, unique substring of the Studio Source (checked against the mirror, same hash); all 12 replacements applied together to a scratch copy pass StyLua --check and Selene with 0 errors, 0 warnings, 0 parse errors (T-Interactive/pipeline/vendor binaries, the game's stylua.toml and selene.toml), and leave 177 top-level locals.

VERDICT: NEEDS FIXES
