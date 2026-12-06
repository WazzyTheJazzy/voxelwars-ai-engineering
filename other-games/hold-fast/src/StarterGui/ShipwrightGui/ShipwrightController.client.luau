--!strict
-- ShipwrightController: wires StarterGui.ShipwrightGui and StarterGui.ShipwrightBeacon (UI Brief,
-- "M3 Shipwright UI"). Everything it does is a client-only visual.
-- - Open: the local player's ShipwrightPrompt trigger opens the panel on the prompt's ShipwrightTab
--   (the Plinth's is "Figurehead"), else on the last tab (HullStripe the first time). If the server
--   has not confirmed with ShipwrightOpen within Shipwright.OpenConfirmSeconds, it closes again.
-- - Close: CloseButton, ShipwrightOpen turning false, AtHelm or AtCannon turning true, and the
--   character's removal. Close needs no remote; it hides the panel, destroys the preview clone
--   and re-enables the ShipwrightPrompts the open disabled on this client (cycle 13, #31).
-- - Tabs and tiles: the four slot tabs and CloseButton are built in Edit. Only the option tiles are
--   cloned, one per Content.LoadoutOptions row, named by the row Id. The check and the equipped
--   ring follow the Loadout<SlotId> attribute only: the client never decides ownership.
-- - Sending: a tap queues that slot's latest pick behind a pending ring; one Shipwright_Equip per
--   Shipwright.SendGapSeconds carries (slotIndex, optionIndex); an unconfirmed pick snaps back after
--   Shipwright.PendingSeconds. Tiles are dimmed and sending is off unless DataState is "Ready".
-- - Preview: a stripped clone of your own ship in ShipPreview, rebuilt only while the panel is open.
-- - Beacon: the landmark over the Counter, shown after your first bank until you open the
--   Shipwright, while every look is the default or you can afford a look you do not own.
-- - M4 (cycle 11): a look you do not own shows its real swatch or glyph and a plain doubloon price
--   (PriceLabel). A tap selects it (SelectedRing; a colour row recolours only the preview clone);
--   BuyButton then buys and equips it with one Shipwright_Buy (slotIndex, optionIndex), one buy in
--   flight at a time, or reads "Find <n> more 🟡" while the wallet is short. WalletLabel shows
--   Doubloons. Owned is display only, by exact token from OwnedCosmetics; the server decides.
-- It never writes a tile's BackgroundColor3 (UIAnimations tweens that back on hover), and the
-- client sends an index pair only: never a colour, an Id, a price or an outcome.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local Content =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Content"))

local PROMPT_NAME = "ShipwrightPrompt"
local TAB_ATTRIBUTE = "ShipwrightTab" -- on a ShipwrightPrompt: the tab it opens
local OPEN_ATTRIBUTE = "ShipwrightOpen" -- ShipwrightService's confirmation (player attribute)
local DATA_STATE_ATTRIBUTE = "DataState"
local LOADOUT_ATTRIBUTE_PREFIX = "Loadout" -- "Loadout" .. slot Id holds the equipped row Id
local SELECTED_ATTRIBUTE = "Selected" -- tab attribute: true on the tab shown (ui-designer styles it)
local DATA_READY = "Ready"
local DATA_UNSAVED = "Unsaved"
local SHIP_TAG = "Ship"
local SHIP_ID_PREFIX = "Ship_"
local SHIPS_FOLDER_NAME = "Ships"
local PREVIEW_NAME = "PreviewShip"
local PREVIEW_CAMERA_NAME = "PreviewCamera"
local TEMPLATE_NAME = "OptionTemplate"
local BEACON_POINT_NAME = "ShipwrightBeaconPoint"
local SHOWN_SAIL_NAME = "SailFull"
local HIDDEN_SAIL_NAMES = { "SailHalf", "SailFurled" }
local SHOWN_TRANSPARENCY = 0
local HIDDEN_TRANSPARENCY = 1
local TREASURE_COMPLETE_ATTRIBUTE = "TreasureComplete" -- [M4] the beacon waits for the first bank
local DOUBLOONS_ATTRIBUTE = "Doubloons" -- [M4] PlayerData: the wallet (display only)
local OWNED_ATTRIBUTE = "OwnedCosmetics" -- [M4] PlayerData: owned look Ids joined with ","
local OWNED_SEPARATOR = ","
local PRICE_FORMAT = "🟡 %d" -- [M4] a plain earned-doubloon price: no sale, timer or lock
local WALLET_FORMAT = "🟡 %d"
local BUY_FORMAT = "Buy 🟡 %d"
local SHORT_FORMAT = "Find %d more 🟡"
-- [M4] The preview clone's Parts a colour slot recolours (LoadoutService's own Parts). A selected
-- look you do not own shows here only; the real ship is never touched.
local PREVIEW_COLOR_PARTS: { [string]: { string } } = {
	HullStripe = { "HullStripePort", "HullStripeStarboard" },
	SailPattern = { "SailFull", "SailHalf", "SailFurled" },
	Flag = { "MastFlag" },
}
-- What the preview clone never carries: the UI Brief's prompts, GUIs, effects, lights and joints,
-- plus anything that could run, sound or push inside the panel.
local STRIPPED_CLASSES = {
	"ProximityPrompt",
	"BillboardGui",
	"SurfaceGui",
	"ParticleEmitter",
	"Light",
	"JointInstance",
	"WeldConstraint",
	"Constraint",
	"Sound",
	"BaseScript",
}

-- The Content.LoadoutSlots row fields this script reads.
type SlotRow = { Id: string, Default: string }

-- [M4] The Content.LoadoutOptions row fields the buy flow reads.
type OptionRow = { Id: string, Color: string?, PriceDoubloons: number }

-- [M4] The one buy in flight: a row of a slot, until OwnedCosmetics names it or
-- Shipwright.PendingSeconds pass.
type Buy = { slotId: string, rowId: string, token: number }

-- A slot's latest pick: queued until the sender fires it, then pending until the server's
-- Loadout<SlotId> names it or Shipwright.PendingSeconds pass.
type Pick = {
	slotIndex: number,
	optionIndex: number,
	rowId: string,
	sentAt: number?, -- os.clock() of the send; nil while queued
	token: number,
}

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local function waitFor(parent: Instance, name: string, className: string): Instance
	local child = parent:WaitForChild(name)
	assert(child:IsA(className), "Shipwright: " .. child:GetFullName() .. " is not a " .. className)
	return child
end

local screenGui = script:FindFirstAncestorOfClass("ScreenGui")
assert(screenGui, "ShipwrightController must sit inside the ShipwrightGui ScreenGui")

local panel = waitFor(screenGui, "Panel", "Frame") :: Frame
local preview = waitFor(panel, "ShipPreview", "ViewportFrame") :: ViewportFrame

-- Camera instances never replicate, so the Edit-built PreviewCamera does not reach PlayerGui: use
-- one if it is there, else make the client's own. aimPreviewCamera makes it CurrentCamera.
local function previewCameraOf(viewport: ViewportFrame): Camera
	local existing = viewport:FindFirstChild(PREVIEW_CAMERA_NAME)
	if existing and existing:IsA("Camera") then
		return existing
	end
	local camera = Instance.new("Camera")
	camera.Name = PREVIEW_CAMERA_NAME
	camera.Parent = viewport
	return camera
end

local previewCamera = previewCameraOf(preview)
local slotTabs = waitFor(panel, "SlotTabs", "Frame") :: Frame
local closeButton = waitFor(slotTabs, "CloseButton", "TextButton") :: TextButton
local optionsFrame = waitFor(panel, "Options", "Frame") :: Frame
local optionTemplate = waitFor(optionsFrame, TEMPLATE_NAME, "TextButton") :: TextButton
local statusIcon = waitFor(panel, "StatusIcon", "TextLabel") :: TextLabel
local walletLabel = waitFor(panel, "WalletLabel", "TextLabel") :: TextLabel -- [M4]
local buyButton = waitFor(panel, "BuyButton", "TextButton") :: TextButton -- [M4]
local beacon = waitFor(playerGui, "ShipwrightBeacon", "BillboardGui") :: BillboardGui

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local Remotes = {
	Shipwright_Equip = waitFor(remotesFolder, "Shipwright_Equip", "RemoteEvent") :: RemoteEvent,
	Shipwright_Buy = waitFor(remotesFolder, "Shipwright_Buy", "RemoteEvent") :: RemoteEvent, -- [M4]
}

local _open = false
local _openToken = 0 -- a newer open or a close cancels the pending open confirm
local _currentSlot = 1 -- the tab shown, an index into Content.LoadoutSlots (HullStripe first)
local _tabButtons: { [string]: TextButton } = {}
local _tiles: { [string]: TextButton } = {} -- the current tab's tiles, by row Id
local _picks: { [string]: Pick } = {} -- by slot Id: the latest pick the server has not confirmed
local _sendQueue: { string } = {} -- slot Ids whose pick is queued, oldest first
local _lastSendAt = -math.huge
local _senderScheduled = false
local _pickToken = 0
local _previewClone: Model? = nil
local _previewToken = 0 -- one preview rebuild pending at most: a newer request re-arms it
local _openedThisSession = false
local _beaconWaiting = false -- a live TreasureComplete [M4]: the beacon waits for its toast
local _beaconToken = 0
local _selected: { [string]: string } = {} -- [M4] by slot Id: the unowned row picked to buy
local _buy: Buy? = nil -- [M4] the one buy in flight
local _buyToken = 0
-- DataState changes handled so far. Signals are deferred, so a handler reads the newest attribute
-- values: a FightComplete restored at join already reads DataState "Ready" in its own handler, and
-- only the Ready change queued right behind it tells a restore from a live edge.
local _dataStateEvents = 0
-- [cycle 13, #31] ShipwrightPrompts the open panel hid
local _hiddenPrompts: { ProximityPrompt } = {}

-- State -----------------------------------------------------------------------------------------

local function dataState(): string?
	local value = localPlayer:GetAttribute(DATA_STATE_ATTRIBUTE)
	return if typeof(value) == "string" then value else nil
end

-- Loaded: the server's data load has finished (saved or not).
local function dataLoaded(): boolean
	local state = dataState()
	return state == DATA_READY or state == DATA_UNSAVED
end

local function canSend(): boolean
	return dataState() == DATA_READY
end

local function equippedId(slot: SlotRow): string?
	local value = localPlayer:GetAttribute(LOADOUT_ATTRIBUTE_PREFIX .. slot.Id)
	return if typeof(value) == "string" then value else nil
end

local function allDefaults(): boolean
	for _, slot in Content.LoadoutSlots do
		if equippedId(slot) ~= slot.Default then
			return false
		end
	end
	return true
end

-- [M4] The wallet, display only: Doubloons as a whole number (0 while unset).
local function doubloons(): number
	local value = localPlayer:GetAttribute(DOUBLOONS_ATTRIBUTE)
	if typeof(value) == "number" and value == value and math.abs(value) ~= math.huge then
		return math.max(0, math.floor(value))
	end
	return 0
end

-- [M4] Owned, for display only (the server decides every buy and equip): the slot's default, a
-- free row, or an exact token of OwnedCosmetics. Never string.find: Sunset, SunGold and Sunrise
-- share prefixes.
local function isOwned(slot: SlotRow, row: OptionRow): boolean
	if row.Id == slot.Default or row.PriceDoubloons == 0 then
		return true
	end
	local owned = localPlayer:GetAttribute(OWNED_ATTRIBUTE)
	return typeof(owned) == "string"
		and table.find(string.split(owned, OWNED_SEPARATOR), row.Id) ~= nil
end

-- [M4] A slot's row by Id, and its option index.
local function findRow(slot: SlotRow, rowId: string?): (OptionRow?, number?)
	local rows = Content.LoadoutOptions[slot.Id]
	if rows == nil or rowId == nil then
		return nil, nil
	end
	for optionIndex, row in rows do
		if row.Id == rowId then
			return row, optionIndex
		end
	end
	return nil, nil
end

-- [M4] True while some priced look you do not own costs no more than your wallet.
local function canAffordNewLook(): boolean
	local wallet = doubloons()
	for _, slot in Content.LoadoutSlots do
		local rows = Content.LoadoutOptions[slot.Id]
		if rows then
			for _, row in rows do
				if
					row.PriceDoubloons > 0
					and row.PriceDoubloons <= wallet
					and not isOwned(slot, row)
				then
					return true
				end
			end
		end
	end
	return false
end

-- Tiles -----------------------------------------------------------------------------------------

local function setChildVisible(parent: Instance, childName: string, visible: boolean)
	local child = parent:FindFirstChild(childName)
	if child and child:IsA("GuiObject") and child.Visible ~= visible then
		child.Visible = visible
	end
end

-- [M4] BuyButton for the shown tab's selection: "Buy 🟡 <price>" while your wallet covers it and
-- the data is Ready, else a dimmed "Find <n> more 🟡" that cannot be pressed; dimmed too while a
-- buy is in flight. Hidden with no selection, or once the selection is owned.
local function refreshBuy()
	local slot: SlotRow? = Content.LoadoutSlots[_currentSlot]
	local row = if slot then findRow(slot, _selected[slot.Id]) else nil
	local visible = slot ~= nil and row ~= nil and not isOwned(slot, row)
	if buyButton.Visible ~= visible then
		buyButton.Visible = visible
	end
	if row == nil or not visible then
		return
	end
	local price = row.PriceDoubloons
	local shortBy = price - doubloons()
	local ready = shortBy <= 0 and canSend() and _buy == nil
	local text = if shortBy > 0
		then string.format(SHORT_FORMAT, shortBy)
		else string.format(BUY_FORMAT, price)
	if buyButton.Text ~= text then
		buyButton.Text = text
	end
	if buyButton.Interactable ~= ready then
		buyButton.Interactable = ready
	end
	setChildVisible(buyButton, "Dim", not ready)
end

-- The current tab's check, rings and dimming, and the unsaved icon. Rings and dimming are child
-- Frames toggled by Visible, plus the tile's Interactable: never its BackgroundColor3. [M4] Also
-- the price on a look you do not own, the selection ring, the wallet and BuyButton.
local function refreshTiles()
	local ready = canSend()
	statusIcon.Visible = dataState() == DATA_UNSAVED
	local walletText = string.format(WALLET_FORMAT, doubloons())
	if walletLabel.Text ~= walletText then
		walletLabel.Text = walletText
	end
	refreshBuy()
	local slot: SlotRow? = Content.LoadoutSlots[_currentSlot]
	if slot == nil then
		return
	end
	local equipped = equippedId(slot)
	local pick = _picks[slot.Id]
	local buy = _buy
	local selected = _selected[slot.Id]
	for rowId, tile in _tiles do
		local isEquipped = rowId == equipped
		local row = findRow(slot, rowId)
		local buying = buy ~= nil and buy.slotId == slot.Id and buy.rowId == rowId
		setChildVisible(tile, "Check", isEquipped)
		setChildVisible(tile, "EquippedRing", isEquipped)
		setChildVisible(
			tile,
			"PendingRing",
			(pick ~= nil and pick.rowId == rowId and not isEquipped) or buying
		)
		setChildVisible(tile, "PriceLabel", row ~= nil and not isOwned(slot, row))
		setChildVisible(tile, "SelectedRing", rowId == selected)
		setChildVisible(tile, "Dim", not ready)
		if tile.Interactable ~= ready then
			tile.Interactable = ready
		end
	end
end

-- Beacon ----------------------------------------------------------------------------------------

-- The beacon's anchor over the Counter: a local Attachment under Terrain (whose frame is the world).
local function beaconPoint(): Attachment
	local terrain = workspace.Terrain
	local existing = terrain:FindFirstChild(BEACON_POINT_NAME)
	if existing and existing:IsA("Attachment") then
		return existing
	end
	local point = Instance.new("Attachment")
	point.Name = BEACON_POINT_NAME
	point.Position = Balance.Shipwright.BeaconPosition
	point.Parent = terrain
	return point
end

-- Shown only while the data is Ready (an unsaved session cannot equip), [M4] the treasure chain is
-- complete (your first bank), the panel is shut, the Shipwright has not been opened this session,
-- and every slot has its default or [M4] you can afford a look you do not own; and not before the
-- ShipwrightReady toast after a live TreasureComplete.
local function refreshBeacon()
	local wanted = dataState() == DATA_READY
		and localPlayer:GetAttribute(TREASURE_COMPLETE_ATTRIBUTE) == true
		and not _open
		and not _openedThisSession
		and not _beaconWaiting
		and (allDefaults() or canAffordNewLook())
	if beacon.Enabled ~= wanted then
		beacon.Enabled = wanted
	end
end

-- [M4] A live TreasureComplete (turning true while the data already reads loaded; it was
-- FightComplete in M3) holds the beacon for Shipwright.ReadyToastDelaySeconds, so it lands with
-- "The Shipwright is open!" and not with the bank moment. A TreasureComplete restored at join shows
-- it at once: either the data still reads Loading, or a DataState change is handled right behind
-- it in the same batch (the deferred check below releases the hold before the frame renders).
local function onTreasureComplete()
	if localPlayer:GetAttribute(TREASURE_COMPLETE_ATTRIBUTE) == true and dataLoaded() then
		_beaconWaiting = true
		_beaconToken += 1
		local token = _beaconToken
		local stamp = _dataStateEvents
		task.defer(function()
			if _beaconToken == token and _dataStateEvents ~= stamp then
				_beaconWaiting = false -- restored at join: its DataState edge came with it
				refreshBeacon()
			end
		end)
		task.delay(Balance.Shipwright.ReadyToastDelaySeconds, function()
			if _beaconToken == token then
				_beaconWaiting = false
				refreshBeacon()
			end
		end)
	end
	refreshBeacon()
end

-- Preview ---------------------------------------------------------------------------------------

local function ownShip(): Model?
	local ships = workspace:FindFirstChild(SHIPS_FOLDER_NAME)
	local ship = if ships then ships:FindFirstChild(SHIP_ID_PREFIX .. localPlayer.UserId) else nil
	if ship and ship:IsA("Model") then
		return ship
	end
	return nil
end

local function isStripped(instance: Instance): boolean
	for _, className in STRIPPED_CLASSES do
		if instance:IsA(className) then
			return true
		end
	end
	return false
end

local function setSailShown(copy: Model, sailName: string, shown: boolean)
	local sail = copy:FindFirstChild(sailName)
	if sail and sail:IsA("BasePart") then
		sail.Transparency = if shown then SHOWN_TRANSPARENCY else HIDDEN_TRANSPARENCY
	end
end

-- A copy of your ship for the preview, stripped before it is parented anywhere: a Clone has no
-- parent, so no tag signal has fired for it yet. With no tag, HudController, ShipVisuals and
-- GuideView never see it; it carries no OwnerUserId or ShipId, and no prompt, GUI, effect, light
-- or joint. It shows the full sail and sits at the origin, so the ship-local PreviewViews apply.
local function strippedCopy(ship: Model): Model?
	local copy: Model? = ship:Clone()
	if copy == nil then
		return nil -- not Archivable: show nothing
	end
	local everything = copy:GetDescendants()
	table.insert(everything, copy)
	for _, instance in everything do
		for _, tag in instance:GetTags() do
			instance:RemoveTag(tag)
		end
	end
	copy.Name = PREVIEW_NAME
	copy:SetAttribute("OwnerUserId", nil)
	copy:SetAttribute("ShipId", nil)
	for _, instance in everything do
		if instance ~= copy and isStripped(instance) then
			instance:Destroy()
		end
	end
	for _, instance in copy:GetDescendants() do
		if instance:IsA("BasePart") then
			instance.LocalTransparencyModifier = SHOWN_TRANSPARENCY -- no sink fade in the preview
		end
	end
	setSailShown(copy, SHOWN_SAIL_NAME, true)
	for _, sailName in HIDDEN_SAIL_NAMES do
		setSailShown(copy, sailName, false)
	end
	copy:PivotTo(CFrame.identity)
	return copy
end

local function clearPreview()
	local copy = _previewClone
	_previewClone = nil
	if copy then
		copy:Destroy()
	end
end

-- [M4] Each selected colour row recolours the clone's Parts for its slot (PREVIEW_COLOR_PARTS),
-- client-only. A figurehead row has no colour, and its model sits in ServerStorage, out of the
-- client's reach, so its preview does not change. A rebuild from the real ship undoes it.
local function recolourPreview()
	local copy = _previewClone
	if copy == nil then
		return
	end
	for slotId, rowId in _selected do
		local slotIndex = Content.LoadoutSlotIndex[slotId]
		local slot: SlotRow? = if slotIndex then Content.LoadoutSlots[slotIndex] else nil
		local row = if slot then findRow(slot, rowId) else nil
		local color = if row then row.Color else nil
		local partNames = PREVIEW_COLOR_PARTS[slotId]
		if color and partNames then
			local shown = Color3.fromHex(color)
			for _, partName in partNames do
				local part = copy:FindFirstChild(partName)
				if part and part:IsA("BasePart") and not part:IsA("UnionOperation") then
					part.Color = shown
				end
			end
		end
	end
end

-- Destroys the old clone and, while the panel is open, clones Workspace.Ships.Ship_<UserId>
-- (PersistentPerPlayer, so always present for you); with no ship it shows nothing. [M4] The
-- selected colour rows show on the new clone.
local function rebuildPreview()
	clearPreview()
	if not _open then
		return
	end
	local ship = ownShip()
	if ship == nil then
		return
	end
	local copy = strippedCopy(ship)
	if copy then
		copy.Parent = preview
		_previewClone = copy
		recolourPreview()
	end
end

-- One rebuild Shipwright.PreviewRefreshSeconds after the last request, and only while open: a
-- newer request re-arms the one timer. There is no per-frame work.
local function schedulePreview()
	if not _open then
		return
	end
	_previewToken += 1
	local token = _previewToken
	task.delay(Balance.Shipwright.PreviewRefreshSeconds, function()
		if _previewToken == token and _open then
			rebuildPreview()
		end
	end)
end

-- The current tab's ship-local camera (Shipwright.PreviewViews). The player's camera is never
-- touched and nothing animates, so reduced motion needs no branch.
local function aimPreviewCamera()
	local shipwright = Balance.Shipwright
	previewCamera.FieldOfView = shipwright.PreviewFieldOfView
	local slot: SlotRow? = Content.LoadoutSlots[_currentSlot]
	local view = if slot then shipwright.PreviewViews[slot.Id] else nil
	if view then
		previewCamera.CFrame = CFrame.lookAt(view.From, view.LookAt)
	end
	if preview.CurrentCamera ~= previewCamera then
		preview.CurrentCamera = previewCamera
	end
end

-- Sending ---------------------------------------------------------------------------------------

local function dropQueuedPicks()
	table.clear(_picks)
	table.clear(_sendQueue)
end

local function sendPick(slotId: string, pick: Pick)
	local now = os.clock()
	pick.sentAt = now
	_lastSendAt = now
	local slotIndex, optionIndex = pick.slotIndex, pick.optionIndex
	Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)
	local token = pick.token
	task.delay(Balance.Shipwright.PendingSeconds, function()
		local current = _picks[slotId]
		if current and current.token == token then
			_picks[slotId] = nil -- never confirmed: the pending ring goes, the check stays put
			refreshTiles()
		end
	end)
end

-- Fires the queued picks oldest first, at most one per Shipwright.SendGapSeconds (well above the
-- server's cooldown, so network jitter never drops a paced send), and only while DataState is Ready.
local function pumpSender()
	if _senderScheduled then
		return
	end
	while #_sendQueue > 0 do
		local waitSeconds = _lastSendAt + Balance.Shipwright.SendGapSeconds - os.clock()
		if waitSeconds > 0 then
			_senderScheduled = true
			task.delay(waitSeconds, function()
				_senderScheduled = false
				pumpSender()
			end)
			return
		end
		local slotId = table.remove(_sendQueue, 1)
		local pick = if slotId then _picks[slotId] else nil
		if slotId and pick and pick.sentAt == nil and canSend() then
			sendPick(slotId, pick)
		end
	end
end

-- A tap on a tile: the equipped tile sends nothing (it only withdraws this slot's pick if that is
-- still queued, so the slot's latest pick is the look it already has); any other tile becomes the
-- slot's latest pick behind a pending ring. [M4] A look you do not own is selected instead, for
-- BuyButton (a stray tap never spends); an owned tile clears the slot's selection.
local function onTilePressed(slotIndex: number, optionIndex: number)
	if not _open or not canSend() then
		return
	end
	local slot: SlotRow? = Content.LoadoutSlots[slotIndex]
	local rows = if slot then Content.LoadoutOptions[slot.Id] else nil
	local row = if rows then rows[optionIndex] else nil
	if slot == nil or row == nil then
		return
	end
	if not isOwned(slot, row) then
		if _selected[slot.Id] ~= row.Id then
			_selected[slot.Id] = row.Id
			recolourPreview()
			refreshTiles()
		end
		return
	end
	if _selected[slot.Id] ~= nil then
		_selected[slot.Id] = nil
		schedulePreview() -- the real look comes back on the preview
		refreshTiles()
	end
	local existing = _picks[slot.Id]
	if row.Id == equippedId(slot) then
		if existing and existing.sentAt == nil then
			_picks[slot.Id] = nil
			refreshTiles()
		end
		return
	end
	if existing and existing.rowId == row.Id then
		return -- already queued or on its way
	end
	_pickToken += 1
	_picks[slot.Id] = {
		slotIndex = slotIndex,
		optionIndex = optionIndex,
		rowId = row.Id,
		sentAt = nil,
		token = _pickToken,
	}
	if table.find(_sendQueue, slot.Id) == nil then
		table.insert(_sendQueue, slot.Id)
	end
	refreshTiles()
	pumpSender()
end

-- [M4] BuyButton: one Shipwright_Buy in flight at a time, for the shown tab's selection. The client
-- sends the slot and option indices only; the server checks the price, the wallet and ownership,
-- then buys and equips in one update. Unconfirmed after Shipwright.PendingSeconds, the pending
-- ring snaps back and the selection stays.
local function onBuyPressed()
	if not _open or not canSend() or _buy ~= nil then
		return
	end
	local slotIndex = _currentSlot
	local slot: SlotRow? = Content.LoadoutSlots[slotIndex]
	if slot == nil then
		return
	end
	local row, optionIndex = findRow(slot, _selected[slot.Id])
	if
		row == nil
		or optionIndex == nil
		or isOwned(slot, row)
		or doubloons() < row.PriceDoubloons
	then
		return
	end
	_buyToken += 1
	local token = _buyToken
	_buy = { slotId = slot.Id, rowId = row.Id, token = token }
	Remotes.Shipwright_Buy:FireServer(slotIndex, optionIndex)
	refreshTiles()
	task.delay(Balance.Shipwright.PendingSeconds, function()
		local buy = _buy
		if buy and buy.token == token then
			_buy = nil
			refreshTiles()
		end
	end)
end

-- [M4] A buy lands as an OwnedCosmetics and a Loadout<SlotId> change, in either order: the buy in
-- flight clears once its row is owned, and a selection clears once its row is owned and equipped.
local function settleBuys()
	local buy = _buy
	if buy then
		local slotIndex = Content.LoadoutSlotIndex[buy.slotId]
		local slot: SlotRow? = if slotIndex then Content.LoadoutSlots[slotIndex] else nil
		local row = if slot then findRow(slot, buy.rowId) else nil
		if slot and row and isOwned(slot, row) then
			_buy = nil
		end
	end
	for _, slot in Content.LoadoutSlots do
		local row = findRow(slot, _selected[slot.Id])
		if row and isOwned(slot, row) and equippedId(slot) == row.Id then
			_selected[slot.Id] = nil
		end
	end
end

-- Panel -----------------------------------------------------------------------------------------

-- Shows a slot's tab: rebuilds Options with one OptionTemplate clone per row, named by the row Id.
-- A row with an Icon shows its Glyph (on its Swatch when it also has a Color); a row with no Icon
-- shows only its Swatch; every tile shows its DisplayName.
local function showTab(slotIndex: number)
	local slot: SlotRow? = Content.LoadoutSlots[slotIndex]
	if slot == nil then
		return
	end
	_currentSlot = slotIndex
	for slotId, tab in _tabButtons do
		tab:SetAttribute(SELECTED_ATTRIBUTE, slotId == slot.Id)
	end
	for _, oldTile in _tiles do
		oldTile:Destroy()
	end
	table.clear(_tiles)
	local rows = Content.LoadoutOptions[slot.Id]
	if rows == nil then
		warn("Shipwright: Content.LoadoutOptions has no rows for " .. slot.Id)
		rows = {}
	end
	for optionIndex, row in rows do
		local tile = optionTemplate:Clone()
		tile.Name = row.Id
		tile.LayoutOrder = optionIndex
		tile.Visible = true
		-- [M4] Up to 7 tiles share the row: the template's (0.25, 1) fits only 4.
		tile.Size = UDim2.fromScale(1 / math.max(#rows, 4), 1)
		local priceLabel = tile:FindFirstChild("PriceLabel")
		if priceLabel and priceLabel:IsA("TextLabel") then
			priceLabel.Text = string.format(PRICE_FORMAT, row.PriceDoubloons)
		end
		local swatch = tile:FindFirstChild("Swatch")
		if swatch and swatch:IsA("GuiObject") then
			local color = row.Color
			swatch.Visible = color ~= nil
			if color then
				swatch.BackgroundColor3 = Color3.fromHex(color)
			end
		end
		local glyph = tile:FindFirstChild("Glyph")
		if glyph and glyph:IsA("TextLabel") then
			local icon = row.Icon
			glyph.Visible = icon ~= nil
			glyph.Text = icon or ""
		end
		local nameLabel = tile:FindFirstChild("NameLabel")
		if nameLabel and nameLabel:IsA("TextLabel") then
			nameLabel.Text = row.DisplayName
		end
		tile.Activated:Connect(function()
			onTilePressed(slotIndex, optionIndex)
		end)
		tile.Parent = optionsFrame
		_tiles[row.Id] = tile
	end
	refreshTiles()
	aimPreviewCamera()
end

-- [cycle 13, #31] While the panel is open, the ShipwrightPrompts' engine billboards hide on this
-- client only (the server never writes their Enabled); the close gives back exactly those it hid.
local function hideShipwrightPrompts()
	local map = workspace:FindFirstChild("Map")
	if map == nil then
		return
	end
	for _, descendant in map:GetDescendants() do
		if
			descendant:IsA("ProximityPrompt")
			and descendant.Name == PROMPT_NAME
			and descendant.Enabled
		then
			descendant.Enabled = false
			table.insert(_hiddenPrompts, descendant)
		end
	end
end

local function restoreShipwrightPrompts()
	for _, prompt in _hiddenPrompts do
		if prompt.Parent then
			prompt.Enabled = true
		end
	end
	table.clear(_hiddenPrompts)
end

local function closePanel()
	_openToken += 1
	_previewToken += 1
	_open = false
	table.clear(_selected) -- [M4] a selection lasts while the panel is open
	if screenGui.Enabled then
		screenGui.Enabled = false
	end
	clearPreview()
	restoreShipwrightPrompts()
	refreshBeacon()
end

local function openPanel(tabId: string?)
	if _open then
		return -- already open: a second trigger keeps the tab and the preview
	end
	_open = true
	_openedThisSession = true
	screenGui.Enabled = true
	hideShipwrightPrompts()
	local tabIndex = if tabId then Content.LoadoutSlotIndex[tabId] else nil
	showTab(tabIndex or _currentSlot)
	_previewToken += 1
	rebuildPreview()
	refreshBeacon()
	_openToken += 1
	local token = _openToken
	task.delay(Balance.Shipwright.OpenConfirmSeconds, function()
		if _openToken == token and _open and localPlayer:GetAttribute(OPEN_ATTRIBUTE) ~= true then
			closePanel() -- the server refused the open
		end
	end)
end

-- Signals ---------------------------------------------------------------------------------------

local function onPromptTriggered(prompt: ProximityPrompt, player: Player?)
	if player ~= nil and player ~= localPlayer then
		return
	end
	if prompt.Name ~= PROMPT_NAME then
		return
	end
	if
		localPlayer:GetAttribute("AtHelm") == true
		or localPlayer:GetAttribute("AtCannon") == true
	then
		return
	end
	local tab = prompt:GetAttribute(TAB_ATTRIBUTE)
	openPanel(if typeof(tab) == "string" then tab else nil)
end

-- A Loadout<SlotId> change confirms a pick that names it, redraws that slot's tiles, re-arms the
-- preview and re-checks the beacon.
local function onLoadoutChanged(attributeName: string)
	for slotIndex, slot in Content.LoadoutSlots do
		if attributeName == LOADOUT_ATTRIBUTE_PREFIX .. slot.Id then
			local pick = _picks[slot.Id]
			if pick and pick.rowId == equippedId(slot) then
				_picks[slot.Id] = nil
			end
			settleBuys() -- [M4] a bought look arrives equipped
			if slotIndex == _currentSlot then
				refreshTiles()
			end
			schedulePreview()
			refreshBeacon()
			return
		end
	end
end

local function onPlayerAttribute(name: string)
	if name == OPEN_ATTRIBUTE then
		if _open and localPlayer:GetAttribute(OPEN_ATTRIBUTE) ~= true then
			closePanel()
		end
	elseif name == "AtHelm" or name == "AtCannon" then
		if _open and localPlayer:GetAttribute(name) == true then
			closePanel()
		end
	elseif name == DATA_STATE_ATTRIBUTE then
		_dataStateEvents += 1
		if not canSend() then
			dropQueuedPicks() -- sending is off: nothing queued goes out later
			if next(_selected) ~= nil then
				table.clear(_selected) -- [M4] and nothing waits to be bought
				schedulePreview()
			end
		end
		refreshTiles()
		refreshBeacon()
	elseif name == TREASURE_COMPLETE_ATTRIBUTE then
		onTreasureComplete() -- [M4] the beacon moved from FightComplete to the first bank
	elseif name == DOUBLOONS_ATTRIBUTE then
		refreshTiles() -- [M4] WalletLabel and BuyButton
		refreshBeacon()
	elseif name == OWNED_ATTRIBUTE then
		settleBuys() -- [M4] a bought look is owned now
		refreshTiles()
		refreshBeacon()
	elseif string.sub(name, 1, #LOADOUT_ATTRIBUTE_PREFIX) == LOADOUT_ATTRIBUTE_PREFIX then
		onLoadoutChanged(name)
	end
end

local function onShipAdded(instance: Instance)
	if instance:IsA("Model") and instance:GetAttribute("OwnerUserId") == localPlayer.UserId then
		schedulePreview() -- a respawned ship: redraw once it has replicated
	end
end

-- Wiring ----------------------------------------------------------------------------------------

for slotIndex, slot in Content.LoadoutSlots do
	local tab = slotTabs:FindFirstChild(slot.Id)
	if tab and tab:IsA("TextButton") then
		_tabButtons[slot.Id] = tab
		tab.Activated:Connect(function()
			if _open then
				showTab(slotIndex)
			end
		end)
	else
		warn("Shipwright: SlotTabs has no TextButton named " .. slot.Id)
	end
end

closeButton.Activated:Connect(closePanel)
buyButton.Activated:Connect(onBuyPressed) -- [M4]
ProximityPromptService.PromptTriggered:Connect(onPromptTriggered)
localPlayer.AttributeChanged:Connect(onPlayerAttribute)
localPlayer.CharacterRemoving:Connect(closePanel)
CollectionService:GetInstanceAddedSignal(SHIP_TAG):Connect(onShipAdded)

beacon.MaxDistance = Balance.Shipwright.BeaconMaxStuds
beacon.Adornee = beaconPoint()
screenGui.Enabled = false -- shut until a prompt opens it
showTab(_currentSlot)
refreshBeacon()
