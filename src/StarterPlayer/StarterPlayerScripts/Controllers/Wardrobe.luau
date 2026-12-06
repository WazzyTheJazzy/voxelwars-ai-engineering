--!strict
--[[
	Wardrobe (client)
	=================
	Juniper's dressing room (architecture-wardrobe.md section 7, 2a): opening the Locker cuts to a far-off stage where a
	clone of you stands on a turntable; a tap tries an item on the clone only, Wear sends today's Locker_Equip, and Wear
	all pages through the owned try-ons past the remote's gap. Display only: the one thing it sends is Locker_Equip with a
	slot and an id (or false), exactly as today's Locker does (and since Slice 12 a Workshop item's Store_Buy with its id),
	and the server decides. MetaUI requires it only while
	Theme.Wardrobe.Enabled, so with the switch off (every live server and client) none of this exists.
	It shares the cutscene's "camera away" player attribute through Hooks.SetStageAway (MetaUI stays its one writer):
	HubLighting, the music duck, the town's pauses and the touch buttons all follow it while the room is open.
	While open it also hides Roblox's PlayerList (it sits over the list's header and Close) and puts back its prior state.
	  Init(panels, hooks)          once, from MetaUI.Init
	  On()                         the switch: a Studio override, else Theme.Wardrobe.Enabled and KitAssets.Enabled()
	  Owns()                       the room holds LockerPanel: opening, open or closing
	  HidesHud()                   from the open's cut to the close's cut
	  TryOpen(panel, onto?)        false (nothing changed, one warning) when the stage, the view, a living character or
	                               the room's GUI is missing, or Hooks.Busy(): MetaUI then opens today's Locker
	  Close(reason, after?)        "close" | "panel" | "source": the wipe; "match" | "died" | "reveal" | "error": at once
	                               and synchronous, as is any close while a Mode is set or the character is dead
	  Render(), Sync3D(), LeaveTo(panelName, pageId?), OpenOnto(source, key, from)
	  ShowOffer(source, key), HideOffer(), SetOfferHook(hook?)   K2's offer sheet; 2a builds the frame only
	  Debug()
	Cards (R2-S10-ROOMTEX): while Theme.Wardrobe.Cards.Flat is on and atlas-v6 is the atlas in use,
	a Head, Cape or Outfit card that is not selected shows its own atlas cell, and only the selected
	card mounts its model. A key with no cell there mounts as before (Static unless selected). The
	clone still wears the real item on every try-on.
	Feel (R2-S10-FEEL): a card's try-on plays its piece's motion on the clone, its sparkle by rarity, and its sounds from
	Shared.WardrobeRules (a Head, Cape or Outfit card by material, Epic and up with the rare chime); Wear and Wear all
	add the material's sound to 2a's. The offer sheet's grant keeps Sounds.Wear (MetaUI). FEEL fix round 1: the piece
	goes on once its meshes and textures have loaded (WardrobeStage.TryOnPiece, capped by WearFeel.Load), and its sparkle
	and motion start then; the card, the tray and the sounds answer the tap at once.
	Studio only: _SetEnabled(on?), _Break(name, on), _SetSourceRule(rule?), _Act(action, arg?), _OnClose(fn?).
	Also Studio only: _SetFlatCards(on?), the cards rule's override (nil: the Theme row). _Break("GenericTryOnSound")
	plays 2a's Sounds.TryOn for every card (C153 Played's control).
	Slice 11 (roblox-architect-slice11-vfx.md decisions 12 and 13): a Slice 11 row with no atlas cell shows its effect's own
	art (Shared.CosFx.CardImage); an item with an effect notes it in the action bar (WardrobeRules.ItemFxNote); and every
	tap on a KillFx or WinFx card, the worn one too, plays its preview again (WardrobeStage.Replay). Locker_Equip is
	still the one thing sent.
	Slice 12 (roblox-architect-slice12-loot.md, Wardrobe): the case state says whether PolicyGate has answered
	(PolicyKnown: PaidRandomAllowed is not nil) and the server's clock (Now, for a seasonal chest). Where every chest that
	holds a locked item is closed to a known-restricted player, WardrobeRules gives its Workshop case, and the main
	button fires Store_Buy with that item's id: the server finds the offer, checks the policy, ownership and funds, and
	grants it (StoreService). A refused buy shows the existing notice. Locker_Equip is unchanged.
	PH-2 (Aiden's "A, side column"): on a phone the layout is Theme.Wardrobe.Layout.PhoneMode, "PhoneSide" (the list in a
	full-height column on the right) or "Sheet" (2a's bottom sheet, the one-row rollback); a Theme without the row keeps
	the sheet. In PhoneSide the tray is the Wear all pill (Copy.WearAll with the wearable count, shown while something
	is tried on), the match switch shows on the Look group as on the desktop, the Handle and a stage tap change nothing
	(there is no sheet), and Debug().sheet is nil. Nothing sent changes.
	PH-2b (Aiden: "Fix the cutoff text"): on the side column the group tab you are on shows its picture and its name
	(WardrobeLayout.Choose with Theme.Wardrobe.Layout.Chosen, on every render before the tab underline is placed);
	the others show their pictures. Side and the sheet have no Chosen rows, so they are unchanged. Studio only:
	_Break("ChosenOff") skips Choose (C133 Phone's tab control).
]]

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassKits = require(Shared:WaitForChild("ClassKits"))
local Config = require(Shared:WaitForChild("Config"))
local CosFx = require(Shared:WaitForChild("CosFx"))
local IconRects = require(Shared:WaitForChild("IconRects"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local NameTag = require(Shared:WaitForChild("NameTag"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local WardrobeRules = require(Shared:WaitForChild("WardrobeRules"))
local Wear = require(Shared:WaitForChild("Wear"))
-- R2-S10-FEEL: the room's bed (Sounds.Room) is a Loop row; AudioMix.Play sounds a row once in a pooled voice, so the bed
-- plays as an AudioMix long instead (AudioMusic's way): it loops and keeps its voice.
local AudioMix: any = if Theme.Polish.Enabled
	then require(script.Parent:WaitForChild("AudioMix"))
	else nil
local Icon3D = require(script.Parent:WaitForChild("Icon3D"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local WalletDisplay = require(script.Parent:WaitForChild("WalletDisplay"))
local WardrobeLayout = require(script.Parent:WaitForChild("WardrobeLayout"))
local WardrobeStage = require(script.Parent:WaitForChild("WardrobeStage"))

local player = Players.LocalPlayer
local META = Config.Meta
local COS = META.Cosmetics
local ROOM_META = META.Wardrobe
local COPY = ROOM_META.Copy
local ROOM = Theme.Wardrobe
local ATTR = ROOM.Attributes
local TIMES = ROOM.Times
local SOUNDS = ROOM.Sounds
local CARDS = ROOM.Cards
local TRAY = ROOM.Tray
local INPUT = ROOM.Input
local UNSET = Theme.Kit.ViewportUnsetMax
local LOOK_SLOTS = COS.LookSlots
local DEFAULT_LOOK = META.Character.DefaultLook :: any
local KIT_SLOTS: { [string]: boolean } = { Head = true, Cape = true, Outfit = true }
local INSTANT: { [string]: boolean } = { match = true, died = true, reveal = true, error = true }
local SIDE = "Side"
local SHEET = "Sheet"
local COLLAPSED = "Collapsed"
local EXPANDED = "Expanded"
local PHONE_SIDE = "PhoneSide" -- PH-2: the phone's side column
local COS_PREFIX = "Cos_"
local FX_REPLAY_SLOTS: { [string]: boolean } = { KillFx = true, WinFx = true } -- Slice 11: a tap replays these
local LOCKER = ROOM_META.Panels.Locker
local CLOSE_BUTTON = "button" -- the room's own CloseButton: closes from the offer sheet too

export type Hooks = {
	BeginRoom: () -> (),
	EndRoom: () -> (),
	OpenPanel: (string) -> (),
	OpenIndex: (string) -> (),
	View: () -> { [string]: any }?,
	RenderHud: () -> (),
	SetStageAway: (boolean) -> (),
	Busy: () -> boolean,
}
export type Onto = { Source: string, Key: string, From: string } -- From: "Locker" | "Shop" | "Classes"
export type OfferHook = {
	Fill: (sheet: Frame, source: string, key: string) -> (),
	Clear: ((sheet: Frame) -> ())?,
}

local Wardrobe = {}

local panels: Instance? = nil
local hooks: Hooks? = nil
local override: boolean? = nil
local roomState = "Closed" -- "Closed" | "Opening" | "Open" | "Closing"
local sequence = 0 -- each open and close; a step from an older one does nothing
local hudHidden = false
local group: string = ROOM_META.DefaultGroup
local chip: string = ROOM_META.DefaultChip
local tryOns: { [string]: string } = {} -- slot -> id, for the session
local trayOrder: { string } = {} -- slots, in the order they were tried
local selected: { [string]: string } = {} -- slot -> the card the action bar shows
local seenOwned: { [string]: boolean }? = nil
local newIds: { [string]: boolean } = {}
local layoutMode = SIDE
local sheetState = COLLAPSED
local roomConnections: { RBXScriptConnection } = {}
local pending: { [string]: boolean } = {}
local lastFireAt = -math.huge
local fires = 0
local wearAllRunning = false
local offerHook: OfferHook? = nil
local offer: { Source: string, Key: string }? = nil
local openedFrom: string? = nil
local afterClose: (() -> ())? = nil
local hintShown = false
local hintVisible = false
local hintToken = 0
local matchLookOn = false
local dragFrom: Vector2? = nil
local dragMoved = 0
local handleFrom: Vector2? = nil
local pinchZoom = 1
local keyLeft = false
local keyRight = false
local stick = 0
local breaks: { [string]: boolean } = {}
local sourceRule: string? = nil
local flatOverride: boolean? = nil -- _SetFlatCards (Studio): overrides Theme.Wardrobe.Cards.Flat
local roomBed: Sound? = nil -- R2-S10-FEEL: Sounds.Room's long Sound while the room is open

-- The room's bed on open: a Loop row as an AudioMix long; a one-shot row, or no AudioMix, through Sfx as before.
local function startRoomBed()
	if roomBed then
		return
	end
	local row = if AudioMix then AudioMix.Row(SOUNDS.Room) else nil
	if row and row.Loop == true then
		local bed = AudioMix.NewLong(SOUNDS.Room, AudioMix.VoiceFolder())
		roomBed = bed
		bed:Play()
	else
		Sfx.Play(SOUNDS.Room)
	end
end

-- The bed on close: the long fades over RoomFadeSeconds and is destroyed; a one-shot row fades through Sfx.
local function stopRoomBed()
	local bed = roomBed
	roomBed = nil
	if bed then
		AudioMix.Fade(bed, 0, SOUNDS.RoomFadeSeconds, function()
			bed:Destroy()
		end)
	else
		Sfx.FadeOut({ SOUNDS.Room }, SOUNDS.RoomFadeSeconds)
	end
end
local closeWatcher: ((reason: string) -> ())? = nil
local warned: { [string]: boolean } = {}

local function warnOnce(text: string)
	if not warned[text] then
		warned[text] = true
		warn("[Wardrobe] " .. text)
	end
end

local function safely(step: () -> ())
	local ok, err = pcall(step)
	if not ok then
		warn("[Wardrobe] a step failed: " .. tostring(err))
	end
end

local function reduced(): boolean
	return RewardFx.IsReducedMotion()
end

local function playSounds(keys: { string })
	for _, key in keys do
		Sfx.Play(key)
	end
end

local function lockerPanel(): Instance?
	return if panels then panels:FindFirstChild(LOCKER) else nil
end

local function find(root: Instance?, path: string): Instance?
	local node = root
	for part in string.gmatch(path, "[^%.]+") do
		if not node then
			return nil
		end
		node = node:FindFirstChild(part)
	end
	return node
end

local function el(path: string): Instance?
	return find(lockerPanel(), path)
end

local function setText(inst: Instance?, text: string)
	if not inst then
		return
	end
	local label = inst:FindFirstChild("Label")
	local target = if inst:IsA("GuiButton") and label then label else inst
	UIKit.SetText(target, text)
end

local function setVisible(inst: Instance?, visible: boolean)
	if inst and inst:IsA("GuiObject") then
		inst.Visible = visible
	end
end

local function onActivated(inst: Instance?, fn: () -> ())
	if inst and inst:IsA("GuiButton") and inst:GetAttribute(CARDS.WiredAttribute) ~= true then
		inst:SetAttribute(CARDS.WiredAttribute, true)
		inst.Activated:Connect(function()
			if roomState == "Open" then
				safely(fn)
			end
		end)
	end
end

local function view(): { [string]: any }?
	local h = hooks
	return if h then h.View() else nil
end

local function flags(): ClassKits.Flags
	return {
		DevSale = Config.IsStudio and player:GetAttribute(META.ClassKits.DevSaleAttribute) == true,
		DevBundleSale = Config.IsStudio
			and player:GetAttribute(META.ClassKits.DevBundleSaleAttribute) == true,
		Rule = sourceRule,
	}
end

local function isOwned(row: any, v: { [string]: any }?): boolean
	return row.Free == true or (v ~= nil and v.Owned.Cosmetics[row.Id] == true)
end

-- What the server says you wear in a slot ("" = the default look, or nothing).
local function wornId(slot: string): string
	local id = player:GetAttribute(COS_PREFIX .. slot)
	if type(id) == "string" and id ~= "" then
		return id
	end
	if table.find(LOOK_SLOTS, slot) then
		return DEFAULT_LOOK[slot]
	end
	return ""
end

local function shownId(slot: string): string
	return tryOns[slot] or wornId(slot)
end

local function allSlots(): { string }
	local slots: { string } = {}
	for _, g in ROOM_META.Groups do
		for _, slot in g.Chips do
			table.insert(slots, slot)
		end
	end
	return slots
end

local function aliveHumanoid(): Humanoid?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return if humanoid and humanoid.Health > 0 then humanoid else nil
end

-- ─── Layout ────────────────────────────────────────────────────────────────

local function contentRect(): (Vector2, Vector2, Vector2)
	local camera = workspace.CurrentCamera
	local viewport = if camera then camera.ViewportSize else ROOM.Camera.NominalViewport
	if viewport.X <= UNSET or viewport.Y <= UNSET then
		viewport = ROOM.Camera.NominalViewport
	end
	local inset = GuiService:GetGuiInset()
	local panel = lockerPanel()
	local gui = if panel then panel.Parent else nil
	if
		gui
		and gui:IsA("GuiBase2d")
		and gui.AbsoluteSize.X > UNSET
		and gui.AbsoluteSize.Y > UNSET
	then
		return viewport, inset + gui.AbsolutePosition, gui.AbsoluteSize
	end
	return viewport, inset, viewport - inset
end

local function freeRect(): WardrobeRules.Rect
	local viewport, origin, size = contentRect()
	return WardrobeRules.FreeRect(layoutMode, sheetState, viewport, origin, size)
end

-- PH-2: the phone's layout (Theme.Wardrobe.Layout.PhoneMode). A Theme without the row, or any other value, is the sheet.
local function phoneLayout(): string
	local mode = (ROOM.Layout :: any).PhoneMode
	return if mode == PHONE_SIDE then PHONE_SIDE else SHEET
end

local render: () -> ()

local function applyLayout()
	local panel = lockerPanel()
	if not panel then
		return
	end
	local _, _, size = contentRect()
	WardrobeLayout.Apply(panel, layoutMode, sheetState, size)
	WardrobeStage.SetFree(freeRect())
	if breaks.TouchOn then
		GuiService.TouchControlsEnabled = true -- a check's control: the touch buttons come back over the room
	end
	render()
end

local function setSheet(state: string)
	if layoutMode ~= SHEET or sheetState == state then
		return
	end
	sheetState = state
	applyLayout()
end

-- ─── The stage's state ─────────────────────────────────────────────────────

local function tagSpec(): NameTag.Spec
	return { Name = player.DisplayName, Color = ROOM.Tag.DefaultColor, Title = nil }
end

local function vipOn(): boolean
	return player:GetAttribute(META.NameTag.VipAttribute) == true
end

local function dressMap(): { [string]: string }
	local dress: { [string]: string } = {}
	for _, slot in allSlots() do
		dress[slot] = shownId(slot)
	end
	return dress
end

local function setStageAttribute(name: string, value: any)
	local model = WardrobeStage.Model()
	if model then
		model:SetAttribute(name, value)
	end
end

local function removeTray(slot: string)
	tryOns[slot] = nil
	local index = table.find(trayOrder, slot)
	if index then
		table.remove(trayOrder, index)
	end
	setStageAttribute(ATTR.TryOns, #trayOrder)
end

local function addTray(slot: string, id: string)
	tryOns[slot] = id
	if not table.find(trayOrder, slot) then
		table.insert(trayOrder, slot)
	end
	setStageAttribute(ATTR.TryOns, #trayOrder)
end

local function classForLook(): string?
	local outfit = tryOns.Outfit
	local row = if outfit then COS.Rows[outfit] else nil
	if row and type(row.ClassId) == "string" then
		return row.ClassId
	end
	local equipped = player:GetAttribute("EquippedClass")
	return if type(equipped) == "string" then equipped else nil
end

-- ─── Locker_Equip, paced ───────────────────────────────────────────────────

local function fire(slot: string, value: string | boolean)
	Net.Get("Locker_Equip"):FireServer(slot, value)
	lastFireAt = os.clock()
	fires += 1
end

local function waitForAttribute(name: string, want: any, seconds: number): boolean
	if player:GetAttribute(name) == want then
		return true
	end
	local thread = coroutine.running()
	local done = false
	local connection: RBXScriptConnection? = nil
	local function finish(result: boolean)
		if done then
			return
		end
		done = true
		if connection then
			connection:Disconnect()
		end
		task.spawn(thread, result)
	end
	connection = player:GetAttributeChangedSignal(name):Connect(function()
		if player:GetAttribute(name) == want then
			finish(true)
		end
	end)
	task.delay(seconds, function()
		finish(false)
	end)
	return coroutine.yield()
end

-- One Locker_Equip at least the remote's gap after the last, then up to ConfirmSeconds for Cos_<slot>. Yields.
local function sendPaced(slot: string, value: string | boolean): boolean
	if pending[slot] then
		return false
	end
	pending[slot] = true
	local gaps = META.Remote.Gaps
	local gap = (gaps.Locker_Equip or gaps.Default) + ROOM.WearAll.GapMargin
	local holdFor = lastFireAt + gap - os.clock()
	if holdFor > 0 and not breaks.WearAllUnpaced then
		task.wait(holdFor)
	end
	if roomState ~= "Open" then
		pending[slot] = nil
		return false
	end
	fire(slot, value)
	render()
	local want = if value == false then "" else value
	local confirmed = waitForAttribute(COS_PREFIX .. slot, want, ROOM.WearAll.ConfirmSeconds)
	pending[slot] = nil
	return confirmed
end

local function wearOne(slot: string, id: string)
	if pending[slot] or not WardrobeRules.Wearable(slot) then
		return
	end
	task.spawn(function()
		if sendPaced(slot, id) then
			playSounds(WardrobeRules.WearSounds(COS.Rows[id]))
			WardrobeStage.Ring()
			removeTray(slot)
		end
		render()
	end)
end

local function takeOff(slot: string)
	if pending[slot] or not WardrobeRules.Wearable(slot) then
		return
	end
	task.spawn(function()
		if sendPaced(slot, false) then
			playSounds(SOUNDS.TakeOff)
			removeTray(slot)
			selected[slot] = nil
			WardrobeStage.Apply(slot, wornId(slot))
			if matchLookOn and slot == "Outfit" then
				WardrobeStage.SetMatchLook(classForLook()) -- the look follows the outfit now shown
			end
		end
		render()
	end)
end

local function wearAll()
	if wearAllRunning then
		return
	end
	local v = view()
	local queue: { string } = {}
	for _, slot in trayOrder do
		local id = tryOns[slot]
		local row = if id then COS.Rows[id] else nil
		if row and isOwned(row, v) and WardrobeRules.Wearable(slot) and wornId(slot) ~= id then
			table.insert(queue, slot)
		end
	end
	if #queue == 0 then
		return
	end
	wearAllRunning = true
	task.spawn(function()
		local any = false
		for _, slot in queue do
			if roomState ~= "Open" then
				break
			end
			local id = tryOns[slot]
			if id and sendPaced(slot, id) then
				any = true
				playSounds(WardrobeRules.WearSounds(COS.Rows[id]))
				removeTray(slot)
			end
			render()
		end
		if any then
			WardrobeStage.Ring()
		end
		wearAllRunning = false
		render()
	end)
end

local function backToMine(slot: string)
	if not tryOns[slot] then
		return
	end
	removeTray(slot)
	selected[slot] = nil
	WardrobeStage.Apply(slot, wornId(slot))
	if matchLookOn and slot == "Outfit" then
		WardrobeStage.SetMatchLook(classForLook()) -- the look follows the outfit now shown
	end
	playSounds(SOUNDS.TakeOff)
	render()
end

-- ─── Rendering ─────────────────────────────────────────────────────────────

local function rowsOf(slot: string, v: { [string]: any }): { any }
	local rows = {}
	local f = flags()
	for _, row in COS.List do
		if row.Slot == slot and ClassKits.ShowsInRoom(row, v, f) then
			table.insert(rows, row)
		end
	end
	return rows
end

local function chipHasNew(slot: string): boolean
	for id in newIds do
		local row = COS.Rows[id]
		if row and row.Slot == slot then
			return true
		end
	end
	return false
end

local function shownChips(groupId: string, v: { [string]: any }): { string }
	local list: { string } = {}
	local f = flags()
	for _, g in ROOM_META.Groups do
		if g.Id == groupId then
			for _, slot in g.Chips do
				if WardrobeRules.ChipShown(slot, v, f) then
					table.insert(list, slot)
				end
			end
		end
	end
	return list
end

local function selectedRow(): any
	local id = selected[chip] or tryOns[chip] or wornId(chip)
	local row = if id ~= "" then COS.Rows[id] else nil
	return if row and row.Slot == chip then row else nil
end

local function renderHeader(v: { [string]: any })
	setText(el("WardrobeList.Header.Title"), COPY.Title)
	local pills = el("WardrobeList.Header.WalletPills")
	setText(
		find(pills, "Gold.Amount"),
		WalletDisplay.Format(WalletDisplay.Shown("HubGold", v.HubGold or 0))
	)
	setText(
		find(pills, "Gems.Amount"),
		WalletDisplay.Format(WalletDisplay.Shown("Gems", v.Gems or 0))
	)
end

local function renderGroups()
	local strip = el("WardrobeList.Groups")
	for _, g in ROOM_META.Groups do
		local tab = find(strip, g.Id .. ROOM_META.GroupTabSuffix)
		if tab then
			setText(tab, g.Label)
			UIKit.SetIcon(tab:FindFirstChild("Icon"), g.Icon)
			UIKit.SetButtonState(tab, if g.Id == group then "Normal" else "Owned")
			local hasNew = false
			for _, slot in g.Chips do
				hasNew = hasNew or chipHasNew(slot)
			end
			setVisible(tab:FindFirstChild("Dot"), hasNew)
		end
	end
	-- PH-2b: the chosen tab takes its full width at once; SelectTab's underline reads its size a Heartbeat later.
	local panel = lockerPanel()
	if panel and not breaks.ChosenOff then
		WardrobeLayout.Choose(panel, group .. ROOM_META.GroupTabSuffix)
	end
	UIKit.SelectTab(strip, find(strip, group .. ROOM_META.GroupTabSuffix))
end

local function renderChips(v: { [string]: any })
	local sections = el("WardrobeList.Sections")
	if not sections then
		return
	end
	local shown = shownChips(group, v)
	for _, slot in allSlots() do
		local button = sections:FindFirstChild(slot .. ROOM_META.ChipSuffix)
		if button then
			local visible = table.find(shown, slot) ~= nil
			setVisible(button, visible)
			if visible then
				setText(button, ROOM_META.ChipLabels[slot])
				UIKit.SetButtonState(button, if slot == chip then "Normal" else "Owned")
				setVisible(button:FindFirstChild("Dot"), chipHasNew(slot))
			end
		end
	end
	UIKit.SelectTab(sections, sections:FindFirstChild(chip .. ROOM_META.ChipSuffix))
end

-- R2-S10-ROOMTEX: whether a kit card that is not selected stays on its image. The rule (Theme's
-- Wardrobe.Cards.Flat, or its Studio override) holds only while atlas-v6 is the atlas in use: its
-- hat, cape and outfit cells are drawn from the kit models (Slice 10 decision 17), and v5's hat and
-- cape cells are older art. SetIcon must also have put the key's own cell on the label, read as C52
-- reads it (IconRects.Rects, at its place, on that atlas). A key with no cell, or an atlas that
-- failed to load, mounts its model as before.
local function flatCard(icon: ImageLabel, key: string): boolean
	local on = if flatOverride ~= nil then flatOverride else CARDS.Flat
	local rect = IconRects.Rects[key]
	return on
		and IconRects.AtlasV6 ~= ""
		and IconRects.Atlas == IconRects.AtlasV6
		and rect ~= nil
		and icon.Image == IconRects.Atlas
		and icon.ImageRectOffset == Vector2.new(rect[1], rect[2])
end

local function mountIcon(icon: Instance?, row: any, isSelected: boolean)
	if not icon or not icon:IsA("ImageLabel") then
		return
	end
	local label: ImageLabel = icon
	local key = COS_PREFIX .. row.Id
	Icon3D.Release(label)
	UIKit.SetIcon(label, key)
	if IconRects.Rects[key] == nil then
		-- Slice 11 (decision 13): a row with no atlas cell shows frame 0 of its effect's card emitter (a trail: the left
		-- square of its ribbon), tinted with that emitter's first colour. Slice 12 brings the cells.
		local image, offset, size, color = CosFx.CardImage(row)
		if image and offset and size and color then
			label.Image = image
			label.ImageRectOffset = offset
			label.ImageRectSize = size
			label.ImageColor3 = color
			label.Visible = true
		end
	end
	if not KIT_SLOTS[row.Slot] or not Wear.Template(row.Id) then
		return
	end
	if isSelected or not flatCard(label, key) then
		Icon3D.Mount(label, key, { Static = not isSelected, Priority = isSelected, NoHover = true })
		return
	end
	Icon3D.Release(label) -- a bound tree's SetIcon hook may have mounted it (Icon3D onSetIcon)
	-- If atlas-v6 fails after this render, UIKit's watcher moves the label off the atlas (a v6-only
	-- cell hides, a live cell goes to v3's older art): the card then mounts as before. The
	-- re-mount's SetIcon hides a v6-only key again, so a locked card puts its Icon back up for its
	-- Lock, as renderCards and Sync3D do (showLock).
	label:GetPropertyChangedSignal("Image"):Once(function()
		if roomState == "Open" and label.Parent and label.Image ~= IconRects.Atlas then
			local lock = label:FindFirstChild("Lock")
			local locked = if lock and lock:IsA("GuiObject") then lock.Visible else false
			local current = selectedRow()
			mountIcon(label, row, current ~= nil and current.Id == row.Id)
			if locked then
				label.Visible = true
			end
		end
	end)
end

-- A card's Lock sits inside its Icon, and SetIcon hides the Icon of a key with no art (a v6-only
-- cell while atlas-v6 failed to load; the Kit titles before E3): a locked card keeps its Icon up,
-- so the Lock shows.
local function showLock(icon: Instance?, locked: boolean)
	if locked and icon and icon:IsA("GuiObject") then
		icon.Visible = true
	end
	setVisible(find(icon, "Lock"), locked)
end

local function cardState(row: any, owned: boolean, worn: boolean, tried: boolean): string
	if KIT_SLOTS[row.Slot] and not Wear.Template(row.Id) then
		return COPY.ModelComing
	elseif worn then
		return COPY.Wearing
	elseif tried then
		return COPY.TryingOn
	elseif owned then
		return COPY.Owned
	end
	return ""
end

local onCard: (row: any) -> ()

local function renderCards(v: { [string]: any })
	local grid = el("WardrobeList.CardGrid")
	local template = find(panels, "Templates." .. CARDS.Template)
	if not grid or not template then
		return
	end
	Icon3D.ReleaseTree(grid)
	for _, child in grid:GetChildren() do
		if string.sub(child.Name, 1, #CARDS.Prefix) == CARDS.Prefix then
			child:Destroy()
		end
	end
	local order = 0
	local current = selectedRow()
	for _, row in rowsOf(chip, v) do
		local card = template:Clone()
		order += 1
		local owned = isOwned(row, v)
		local worn = wornId(row.Slot) == row.Id
		local tried = tryOns[row.Slot] == row.Id
		card.Name = CARDS.Prefix .. row.Id
		setVisible(card, true)
		if card:IsA("GuiObject") then
			card.LayoutOrder = (if owned then 0 else CARDS.LockedOrder) + order
		end
		local icon = card:FindFirstChild("Icon")
		mountIcon(icon, row, current ~= nil and current.Id == row.Id)
		showLock(icon, not owned)
		local badge = card:FindFirstChild("NewBadge")
		setVisible(badge, newIds[row.Id] == true)
		setText(badge, COPY.New)
		setText(card:FindFirstChild("ItemName"), row.Name)
		local rarity = card:FindFirstChild("Rarity")
		setText(rarity, if row.Free then META.FreeRarityText else row.Rarity)
		UIKit.SetTextGradient(rarity, row.Rarity)
		setText(card:FindFirstChild("State"), cardState(row, owned, worn, tried))
		local border = card:FindFirstChild("Border")
		if border and border:IsA("UIStroke") then
			local frame = row.Slot == "Frame" and row.Color ~= nil
			border.Color = if frame
				then row.Color
				elseif worn then Theme.Colors.SelectedSlot
				elseif tried then ROOM.Edges.TryOn
				else Theme.Colors.Border
			border.Thickness = if frame
					or worn
					or tried
				then ROOM.Edges.Thickness
				else border.Thickness
		end
		if row.Slot == "Frame" and tried and icon then
			local glow = Instance.new("UIStroke")
			glow.Name = CARDS.GlowName
			glow.Color = ROOM.Edges.TryOn
			glow.Thickness = ROOM.Edges.Thickness
			glow.Parent = icon
		end
		if card:IsA("GuiButton") then
			card.Activated:Connect(function()
				if roomState == "Open" then
					safely(function()
						onCard(row)
					end)
				end
			end)
		end
		card.Parent = grid
	end
end

local function trayChip(slot: string, id: string, parent: Instance, index: number)
	local row = COS.Rows[id]
	local chipButton = Instance.new("TextButton")
	chipButton.Name = TRAY.ChipPrefix .. slot
	chipButton.Text = ""
	chipButton.AutomaticSize = Enum.AutomaticSize.X
	chipButton.Size = UDim2.fromOffset(TRAY.MinWidth, TRAY.Height)
	chipButton.LayoutOrder = index
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromScale(0, 1)
	label.Position = UDim2.fromOffset(TRAY.Padding, 0)
	label.FontFace = Theme.Fonts.Body.Face
	label.TextSize = TRAY.TextSize
	label.TextColor3 = Theme.Colors.TextWhite
	label.Text = if row then row.Name else id
	label.Parent = chipButton
	local padding = Instance.new("UIPadding")
	padding.PaddingRight = UDim.new(0, TRAY.RemoveSize + TRAY.Padding)
	padding.Parent = chipButton
	local remove = Instance.new("TextButton")
	remove.Name = "RemoveButton"
	remove.AnchorPoint = Vector2.new(1, 0.5)
	remove.Position = UDim2.new(1, TRAY.RemoveSize + TRAY.Padding, 0.5, 0)
	remove.Size = UDim2.fromOffset(TRAY.RemoveSize, TRAY.RemoveSize)
	remove.BackgroundTransparency = 1
	remove.FontFace = Theme.Fonts.Body.Face
	remove.TextSize = TRAY.TextSize
	remove.TextColor3 = Theme.Colors.TextWhite
	remove.Text = COPY.Remove
	remove.Parent = chipButton
	UIKit.SetButtonState(chipButton, "Owned")
	chipButton.Activated:Connect(function()
		if roomState == "Open" and row then
			safely(function()
				group = WardrobeRules.GroupOf(slot) or group
				chip = slot
				selected[slot] = id
				WardrobeStage.SetChip(slot, freeRect())
				render()
			end)
		end
	end)
	remove.Activated:Connect(function()
		if roomState == "Open" then
			safely(function()
				backToMine(slot)
			end)
		end
	end)
	chipButton.Parent = parent
end

local function renderTray(v: { [string]: any })
	local tray = el("WardrobeList.TryOnTray")
	if not tray then
		return
	end
	for _, child in tray:GetChildren() do
		if string.sub(child.Name, 1, #TRAY.ChipPrefix) == TRAY.ChipPrefix then
			child:Destroy()
		end
	end
	local expandedSheet = layoutMode == SHEET and sheetState == EXPANDED
	local pill = expandedSheet or layoutMode == PHONE_SIDE -- PH-2: the side column's row 1 holds the pill only
	local wearable = 0
	for index, slot in trayOrder do
		local id = tryOns[slot]
		local row = if id then COS.Rows[id] else nil
		if row and isOwned(row, v) and WardrobeRules.Wearable(slot) and wornId(slot) ~= id then
			wearable += 1
		end
		if id and not pill then
			trayChip(slot, id, tray, index)
		end
	end
	local button = tray:FindFirstChild("WearAllButton")
	setVisible(button, #trayOrder > 0)
	if layoutMode == PHONE_SIDE then
		setVisible(tray, #trayOrder > 0) -- PH-2: the pill shows only while something is tried on
	end
	setText(
		button,
		if expandedSheet
			then string.format(COPY.TrayPill, #trayOrder)
			else string.format(COPY.WearAll, wearable)
	)
	UIKit.SetButtonState(
		button,
		if wearable > 0 and not wearAllRunning then "Normal" else "Disabled"
	)
	if button and button:IsA("GuiObject") then
		button.LayoutOrder = TRAY.WearAllOrder
	end
end

local function currentCase(v: { [string]: any }): (any, WardrobeRules.Case?)
	local row = selectedRow()
	if not row then
		return nil, nil
	end
	local case = WardrobeRules.ActionCase(row, v, {
		TryingOn = tryOns[row.Slot] == row.Id,
		OnYou = wornId(row.Slot) == row.Id,
		PaidRandomAllowed = player:GetAttribute("PaidRandomAllowed") == true,
		-- Slice 12: nil is PolicyGate still loading, never the Workshop; Now is the server's clock (a season's window).
		PolicyKnown = player:GetAttribute("PaidRandomAllowed") ~= nil,
		Now = workspace:GetServerTimeNow(),
		DevSale = flags().DevSale == true,
		OfferHook = offerHook ~= nil,
		PriceText = WalletDisplay.Price,
	})
	return row, case
end

local function renderActionBar(v: { [string]: any })
	local bar = el("WardrobeList.ActionBar")
	if not bar then
		return
	end
	local row, case = currentCase(v)
	local main = bar:FindFirstChild("MainButton")
	local secondary = bar:FindFirstChild("SecondaryButton")
	local collapsed = layoutMode == SHEET and sheetState == COLLAPSED
	if not row or not case then
		setText(bar:FindFirstChild("ItemName"), ROOM_META.ChipLabels[chip] or chip)
		setText(bar:FindFirstChild("ItemLine"), ROOM_META.Hints[chip] or "")
		setText(bar:FindFirstChild("ItemNote"), "")
		setVisible(main, false)
		setVisible(secondary, false)
		return
	end
	setText(bar:FindFirstChild("ItemName"), row.Name)
	setText(bar:FindFirstChild("ItemLine"), case.Line)
	setText(
		bar:FindFirstChild("ItemNote"),
		case.Note or WardrobeRules.ItemFxNote(row) or ROOM_META.Notes[chip] or ""
	)
	setVisible(bar:FindFirstChild("ItemNote"), layoutMode == SIDE)
	setVisible(main, case.Main.Kind ~= "None")
	setText(main, case.Main.Label)
	local busy = pending[row.Slot] == true or wearAllRunning
	UIKit.SetButtonState(
		main,
		if case.Main.Kind == "Wearing" then "Owned" elseif busy then "Disabled" else "Normal"
	)
	setVisible(secondary, case.Secondary.Kind ~= "None" and not collapsed)
	setText(secondary, case.Secondary.Label)
	UIKit.SetButtonState(secondary, if busy then "Disabled" else "Owned")
end

local function renderStageControls()
	local controls = el("StageControls")
	setText(find(controls, "FrontButton"), COPY.Front)
	setText(find(controls, "SideButton"), COPY.Side)
	setText(find(controls, "BackButton"), COPY.Back)
	setText(find(controls, "TurnHint"), COPY.TurnHint)
	setVisible(
		find(controls, "TurnHint"),
		hintVisible and not (layoutMode == SHEET and sheetState == EXPANDED)
	)
	local toggle = find(controls, "MatchLookToggle")
	local classId = classForLook()
	local class = if classId then META.Classes.Rows[classId] else nil
	setText(find(toggle, "Label"), string.format(COPY.MatchLook, if class then class.Name else ""))
	setText(find(toggle, "State"), if matchLookOn then COPY.MatchLookOn else COPY.MatchLookOff)
	local layoutAllows = layoutMode == SIDE or layoutMode == PHONE_SIDE or sheetState == EXPANDED
	setVisible(toggle, group == ROOM_META.DefaultGroup and layoutAllows and class ~= nil)
end

-- A feed token as a literal gsub pattern: a future token with -, . or % still matches itself.
local function literal(token: string): string
	return (string.gsub(token, "%p", "%%%0"))
end

local function renderFeed()
	local feed = el("StageControls.FeedLine")
	if not feed then
		return
	end
	local showing = chip == "KillMessage" and offer == nil
	setVisible(feed, showing)
	if not showing then
		return
	end
	local id = shownId("KillMessage")
	local row = if id ~= "" then COS.Rows[id] else nil
	local text = if row and row.Text then row.Text else COS.DefaultKillLine
	local killer = player.DisplayName
	text = string.gsub(text, literal(ROOM_META.Feed.Killer), function()
		return killer
	end)
	text = string.gsub(text, literal(ROOM_META.Feed.VictimToken), function()
		return ROOM_META.Feed.Victim
	end)
	setText(feed, text)
	if feed:IsA("TextLabel") then
		feed.TextColor3 = Theme.Colors.KillMine
	end
end

render = function()
	if roomState ~= "Open" then
		return
	end
	local v = view()
	if not v then
		return
	end
	renderHeader(v)
	renderGroups()
	renderChips(v)
	setText(el("WardrobeList.RoomHint"), ROOM_META.Hints[chip] or "")
	renderCards(v)
	renderTray(v)
	renderActionBar(v)
	renderStageControls()
	renderFeed()
end

-- ─── Choosing ──────────────────────────────────────────────────────────────

local function setChip(slot: string, quiet: boolean?)
	if not table.find(allSlots(), slot) then
		return
	end
	local changed = slot ~= chip
	chip = slot
	group = WardrobeRules.GroupOf(slot) or group
	if changed and not quiet then
		playSounds(SOUNDS.Tab)
	end
	WardrobeStage.SetChip(slot, freeRect())
	if matchLookOn then
		WardrobeStage.SetMatchLook(classForLook())
	end
	render()
end

local function setGroup(groupId: string)
	local v = view()
	if not v then
		return
	end
	local chips = shownChips(groupId, v)
	if #chips == 0 then
		return
	end
	group = groupId
	setChip(if table.find(chips, chip) then chip else chips[1])
end

local function cycleGroup(step: number)
	local index = 1
	for i, g in ROOM_META.Groups do
		if g.Id == group then
			index = i
		end
	end
	local count = #ROOM_META.Groups
	setGroup(ROOM_META.Groups[(index - 1 + step) % count + 1].Id)
end

onCard = function(row: any)
	local slot = row.Slot
	selected[slot] = row.Id
	newIds[row.Id] = nil
	local worn = wornId(slot)
	if worn == row.Id then
		if tryOns[slot] then
			removeTray(slot)
			WardrobeStage.Apply(slot, worn)
		end
	else
		if breaks.TryOnEquips and isOwned(row, view()) and WardrobeRules.Wearable(slot) then
			fire(slot, row.Id) -- a check's control: a try-on that equips
		end
		addTray(slot, row.Id)
		-- R2-S10-FEEL: the sparkle's box is the piece at rest; its motion starts after it, still before that frame
		-- renders, so the motion's first pose is what the player sees. Fix round 1 (F3 #1): all three wait for the
		-- piece's meshes and textures (at most WearFeel.Load.MaxSeconds), so nothing plays on empty air.
		WardrobeStage.TryOnPiece(slot, row.Id, KIT_SLOTS[slot] == true, row.Rarity)
	end
	playSounds(if breaks.GenericTryOnSound then SOUNDS.TryOn else WardrobeRules.TryOnSounds(row))
	render()
	if matchLookOn and slot == "Outfit" then
		WardrobeStage.SetMatchLook(classForLook())
	end
	local card = el("WardrobeList.CardGrid." .. CARDS.Prefix .. row.Id)
	if card and not reduced() then
		RewardFx.Bump(card)
	end
	if FX_REPLAY_SLOTS[slot] then
		WardrobeStage.Replay(slot) -- Slice 11: every tap shows its effect again, the worn card's too
	end
end

local function onMain()
	local v = view()
	if not v then
		return
	end
	local row, case = currentCase(v)
	if not row or not case then
		return
	end
	local main = case.Main
	if main.Kind == "Wear" then
		wearOne(row.Slot, row.Id)
	elseif main.Kind == "Crates" or main.Kind == "Shop" then
		playSounds(SOUNDS.Button)
		Wardrobe.LeaveTo(main.Panel or ROOM_META.Panels.Crates, nil)
	elseif main.Kind == "Index" then
		playSounds(SOUNDS.Button)
		Wardrobe.LeaveTo(main.Panel or ROOM_META.Panels.Index, main.Page)
	elseif main.Kind == "Offer" and main.Source and main.Key then
		Wardrobe.ShowOffer(main.Source, main.Key)
	elseif main.Kind == "Workshop" and main.Key then
		-- Slice 12: the item's id only; StoreService finds the Workshop offer and decides.
		playSounds(SOUNDS.Button)
		Net.Get("Store_Buy"):FireServer(main.Key)
	end
end

local function onSecondary()
	local v = view()
	if not v then
		return
	end
	local row, case = currentCase(v)
	if not row or not case then
		return
	end
	if case.Secondary.Kind == "TakeOff" then
		takeOff(row.Slot)
	elseif case.Secondary.Kind == "BackToMine" then
		backToMine(row.Slot)
	end
end

local function turnButton(degrees: number)
	playSounds(SOUNDS.Button)
	WardrobeStage.TurnTo(degrees, ROOM.Turn.ButtonSeconds)
end

local function dismissHint()
	hintToken += 1
	hintVisible = false
	setVisible(el("StageControls.TurnHint"), false)
end

local function toggleMatchLook()
	matchLookOn = not matchLookOn
	WardrobeStage.SetMatchLook(if matchLookOn then classForLook() else nil)
	playSounds(SOUNDS.Button)
	render()
end

local function toggleSheet()
	setSheet(if sheetState == EXPANDED then COLLAPSED else EXPANDED)
end

-- ─── Input ─────────────────────────────────────────────────────────────────

local function updateTurnInput()
	local key = (if keyRight then 1 else 0) - (if keyLeft then 1 else 0)
	WardrobeStage.SetTurnInput(key, stick)
end

local function onTurnAction(
	_name: string,
	inputState: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	local down = inputState == Enum.UserInputState.Begin or inputState == Enum.UserInputState.Change
	if input.KeyCode == Enum.KeyCode.Left then
		keyLeft = down
	elseif input.KeyCode == Enum.KeyCode.Right then
		keyRight = down
	elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
		local x = input.Position.X
		stick = if math.abs(x) >= ROOM.Turn.StickDeadZone
				and inputState ~= Enum.UserInputState.End
			then x
			else 0
	end
	if down then
		dismissHint()
	end
	updateTurnInput()
	return Enum.ContextActionResult.Sink
end

local function onWearAction(
	_name: string,
	inputState: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	local v = view()
	if inputState == Enum.UserInputState.Begin and v then
		local _, case = currentCase(v)
		if case and case.Main.Kind == "Wear" then
			safely(onMain)
			return Enum.ContextActionResult.Sink
		end
	end
	return Enum.ContextActionResult.Pass
end

local function onGroupAction(
	_name: string,
	inputState: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	if inputState == Enum.UserInputState.Begin then
		safely(function()
			cycleGroup(if input.KeyCode == Enum.KeyCode.ButtonL1 then -1 else 1)
		end)
	end
	return Enum.ContextActionResult.Sink
end

local function onEscapeAction(
	_name: string,
	inputState: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if inputState == Enum.UserInputState.Begin then
		if offer then
			Wardrobe.HideOffer()
		else
			Wardrobe.Close("close", nil)
		end
	end
	return Enum.ContextActionResult.Sink
end

local function bindInput()
	local actions = INPUT.Actions
	local priority = INPUT.Priority
	ContextActionService:BindActionAtPriority(
		actions.Turn,
		onTurnAction,
		false,
		priority,
		Enum.KeyCode.Left,
		Enum.KeyCode.Right,
		Enum.KeyCode.Thumbstick2
	)
	ContextActionService:BindActionAtPriority(
		actions.Wear,
		onWearAction,
		false,
		priority,
		Enum.KeyCode.Return
	)
	ContextActionService:BindActionAtPriority(
		actions.Group,
		onGroupAction,
		false,
		priority,
		Enum.KeyCode.ButtonL1,
		Enum.KeyCode.ButtonR1
	)
	ContextActionService:BindActionAtPriority(
		actions.Escape,
		onEscapeAction,
		false,
		priority,
		Enum.KeyCode.Escape
	)
end

local function unbindInput()
	for _, name in INPUT.Actions do
		ContextActionService:UnbindAction(name)
	end
	keyLeft = false
	keyRight = false
	stick = 0
	dragFrom = nil
	handleFrom = nil
	WardrobeStage.SetTurnInput(0, 0)
end

local function isPointer(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function onInputBegan(input: InputObject, processed: boolean)
	if processed or roomState ~= "Open" or not isPointer(input) then
		return
	end
	dragFrom = Vector2.new(input.Position.X, input.Position.Y)
	dragMoved = 0
end

local function onInputChanged(input: InputObject, processed: boolean)
	if roomState ~= "Open" then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		if not processed then
			WardrobeStage.Zoom(WardrobeStage.ZoomLevel() - input.Position.Z * ROOM.Camera.WheelStep)
		end
		return
	end
	local from = dragFrom
	if
		from
		and (
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		)
	then
		local here = Vector2.new(input.Position.X, input.Position.Y)
		local dx = here.X - from.X
		dragFrom = here
		dragMoved += math.abs(dx)
		if dx ~= 0 then
			WardrobeStage.TurnBy(dx * ROOM.Turn.DegreesPerPixel)
			dismissHint()
		end
	end
end

local function onInputEnded(input: InputObject, _processed: boolean)
	if not isPointer(input) or not dragFrom then
		return
	end
	dragFrom = nil
	-- A tap on the stage (not a drag) folds the expanded sheet away.
	if roomState == "Open" and dragMoved < INPUT.TapPixels and sheetState == EXPANDED then
		setSheet(COLLAPSED)
	end
end

local function onPinch(
	_points: { Vector2 },
	scale: number,
	_velocity: number,
	inputState: Enum.UserInputState,
	processed: boolean
)
	if processed or roomState ~= "Open" then
		return
	end
	if inputState == Enum.UserInputState.Begin then
		pinchZoom = WardrobeStage.ZoomLevel()
	elseif scale > 0 then
		WardrobeStage.Zoom(pinchZoom / scale)
	end
end

local function watchHandle(handle: Instance?)
	if
		not handle
		or not handle:IsA("GuiButton")
		or handle:GetAttribute(CARDS.WiredAttribute) == true
	then
		return
	end
	handle:SetAttribute(CARDS.WiredAttribute, true)
	handle.InputBegan:Connect(function(input: InputObject)
		if isPointer(input) then
			handleFrom = Vector2.new(input.Position.X, input.Position.Y)
		end
	end)
	handle.InputEnded:Connect(function(input: InputObject)
		local from = handleFrom
		handleFrom = nil
		if roomState ~= "Open" or not from or not isPointer(input) then
			return
		end
		local pulled = input.Position.Y - from.Y
		if pulled >= ROOM.Layout.HandlePullPixels then
			setSheet(COLLAPSED)
		elseif math.abs(pulled) < INPUT.TapPixels then
			toggleSheet()
		end
	end)
end

-- ─── Open ──────────────────────────────────────────────────────────────────

local function connect(connection: RBXScriptConnection)
	table.insert(roomConnections, connection)
end

local function disconnectAll()
	for _, connection in roomConnections do
		connection:Disconnect()
	end
	table.clear(roomConnections)
end

local function snapshotNew(v: { [string]: any })
	local owned = v.Owned.Cosmetics
	local before = seenOwned
	if before then
		for id, has in owned do
			if has == true and not before[id] and COS.Rows[id] then
				newIds[id] = true
			end
		end
	end
	seenOwned = table.clone(owned)
end

local function showHint(myToken: number)
	if hintShown or reduced() then
		return
	end
	hintShown = true
	hintToken += 1
	hintVisible = true
	local mine = hintToken
	render()
	task.delay(TIMES.HintSeconds, function()
		if mine == hintToken and myToken == sequence then
			dismissHint()
		end
	end)
end

local closeNow: (reason: string) -> ()

local function watchRoom()
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid then
		connect(humanoid.Died:Connect(function()
			Wardrobe.Close("died", nil)
		end))
	end
	connect(player.CharacterRemoving:Connect(function()
		Wardrobe.Close("died", nil)
	end))
	connect(player.CharacterAdded:Connect(function()
		Wardrobe.Close("died", nil)
	end))
	connect(player:GetAttributeChangedSignal("Mode"):Connect(function()
		if player:GetAttribute("Mode") ~= nil then
			Wardrobe.Close("match", nil)
		end
	end))
	for _, slot in META.Slots do
		connect(player:GetAttributeChangedSignal(COS_PREFIX .. slot):Connect(function()
			if not tryOns[slot] then
				WardrobeStage.Apply(slot, wornId(slot))
			end
			render()
		end))
	end
	connect(player:GetAttributeChangedSignal(META.NameTag.VipAttribute):Connect(function()
		WardrobeStage.SetTag(tagSpec(), vipOn())
	end))
	connect(player:GetAttributeChangedSignal("PaidRandomAllowed"):Connect(render))
	if Config.IsStudio then
		connect(player:GetAttributeChangedSignal(META.ClassKits.DevSaleAttribute):Connect(render))
		connect(
			player:GetAttributeChangedSignal(META.ClassKits.DevBundleSaleAttribute):Connect(render)
		)
	end
	connect(UserInputService.InputBegan:Connect(onInputBegan))
	connect(UserInputService.InputChanged:Connect(onInputChanged))
	connect(UserInputService.InputEnded:Connect(onInputEnded))
	connect(UserInputService.TouchPinch:Connect(onPinch))
end

local function landOnto(onto: Onto)
	local pack = ClassKits.Pack(onto.Key)
	if not pack then
		return
	end
	openedFrom = onto.From
	local landing: string? = nil
	for _, id in pack.Owns or {} do
		local row = COS.Rows[id]
		if row and (row.Slot == "Outfit" or row.Slot == "Head" or row.Slot == "Cape") then
			landing = landing or row.Slot
			selected[row.Slot] = id
			if wornId(row.Slot) ~= id then
				addTray(row.Slot, id)
				WardrobeStage.Apply(row.Slot, id)
			end
		end
	end
	if landing then
		setChip(landing, true)
	end
	if offerHook then
		Wardrobe.ShowOffer(onto.Source, onto.Key)
	end
end

local function settled(myToken: number, onto: Onto?)
	if myToken ~= sequence or roomState ~= "Open" then
		return
	end
	if onto then
		landOnto(onto)
	else
		local grid = el("WardrobeList.CardGrid")
		local prefixes = Theme.Motion.Stagger.Panels[LOCKER]
		if grid and prefixes then
			UIKit.Stagger(grid, UIKit.Cards(grid, prefixes))
		end
	end
	showHint(myToken)
end

-- Roblox's PlayerList, hidden from the cut to finish(): its state when the room hid it, nil while not hidden.
local playerListPrior: boolean? = nil

local function hidePlayerList()
	if playerListPrior ~= nil then
		return
	end
	local ok, enabled = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList)
	if not ok then
		return
	end
	playerListPrior = enabled == true
	if enabled then
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, false)
	end
end

local function restorePlayerList()
	local prior = playerListPrior
	playerListPrior = nil
	if prior then
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, true)
	end
end

local function cut(myToken: number, onto: Onto?)
	if myToken ~= sequence or roomState ~= "Opening" then
		return
	end
	-- The cover takes Times.Cut, and the room's own Died and Mode listeners connect only below (watchRoom).
	if player:GetAttribute("Mode") ~= nil then
		closeNow("match")
		return
	elseif aliveHumanoid() == nil then
		closeNow("died")
		return
	end
	local panel = lockerPanel()
	local h = hooks
	local camera = workspace.CurrentCamera
	local v = view()
	local ok, err = pcall(function()
		assert(panel and h and camera and v, "the room lost its panel, hooks, camera or view")
		if not WardrobeStage.Enter(camera, dressMap(), tagSpec(), vipOn()) then
			error("the stage did not enter")
		end
		snapshotNew(v)
		roomState = "Open"
		if not breaks.WorldLight then
			h.SetStageAway(true) -- Studio's WorldLight control leaves the town's lighting state on
		end
		hidePlayerList()
		hudHidden = true
		h.RenderHud()
		WardrobeLayout.Enter(panel)
		watchHandle(el("WardrobeList.Handle"))
		if panel:IsA("GuiObject") then
			panel.Visible = true
		end
		bindInput()
		watchRoom()
		setStageAttribute(ATTR.TryOns, #trayOrder)
		startRoomBed()
		applyLayout()
		WardrobeStage.SetChip(chip, freeRect(), true)
		render()
		WardrobeStage.PullIn(TIMES.Settle - TIMES.Uncover)
	end)
	if not ok then
		warn("[Wardrobe] the open failed: " .. tostring(err))
		closeNow("error")
		return
	end
	task.delay(TIMES.Uncover - TIMES.Cut, function()
		if myToken == sequence then
			WardrobeStage.Uncover()
		end
	end)
	task.delay(TIMES.Settle - TIMES.Cut, function()
		settled(myToken, onto)
	end)
end

-- Why the room cannot open now, or nil.
local function whyNot(panel: Instance): string?
	local h = hooks
	if not h then
		return "not initialised"
	end
	if h.Busy() then
		return "a reveal or cutscene is on screen"
	end
	if player:GetAttribute("Mode") ~= nil then
		return "a match is on"
	end
	if not workspace.CurrentCamera then
		return "no camera"
	end
	local character = player.Character
	if not aliveHumanoid() or not character or not character:FindFirstChild("HumanoidRootPart") then
		return "no living character"
	end
	if not view() then
		return "no profile yet"
	end
	for _, name in { "WardrobeList", "StageControls", "WardrobeOffer" } do
		if not panel:FindFirstChild(name) then
			return "LockerPanel." .. name .. " is missing"
		end
	end
	if not find(panels, "Templates." .. CARDS.Template) then
		return "HubPanels.Templates." .. CARDS.Template .. " is missing"
	end
	if not WardrobeStage.Load() then
		return "the stage is missing"
	end
	return nil
end

-- ─── Close ─────────────────────────────────────────────────────────────────

local function clearRoomGui()
	local grid = el("WardrobeList.CardGrid")
	if grid then
		Icon3D.ReleaseTree(grid)
		for _, child in grid:GetChildren() do
			if string.sub(child.Name, 1, #CARDS.Prefix) == CARDS.Prefix then
				child:Destroy()
			end
		end
	end
	local tray = el("WardrobeList.TryOnTray")
	if tray then
		for _, child in tray:GetChildren() do
			if string.sub(child.Name, 1, #TRAY.ChipPrefix) == TRAY.ChipPrefix then
				child:Destroy()
			end
		end
	end
end

local function resetOffer()
	local sheet = el("WardrobeOffer")
	local hook = offerHook
	if offer and hook and hook.Clear and sheet and sheet:IsA("Frame") then
		hook.Clear(sheet)
	end
	offer = nil
	if sheet then
		setVisible(sheet, false)
		sheet:SetAttribute(ATTR.OfferSource, "")
		sheet:SetAttribute(ATTR.OfferId, "")
		sheet:SetAttribute(ATTR.OpenedFrom, "")
	end
end

local function finish(reason: string)
	if roomState == "Closed" then
		return
	end
	local panel = lockerPanel()
	local h = hooks
	safely(unbindInput)
	safely(disconnectAll)
	safely(dismissHint)
	safely(WardrobeStage.Leave)
	safely(clearRoomGui)
	safely(resetOffer)
	safely(function()
		if panel then
			WardrobeLayout.Leave(panel)
			if panel:IsA("GuiObject") then
				panel.Visible = false
			end
			for _, name in { "WardrobeList", "StageControls", "WardrobeOffer" } do
				setVisible(panel:FindFirstChild(name), false)
			end
		end
	end)
	safely(function()
		stopRoomBed()
	end)
	safely(function()
		if h then
			h.SetStageAway(false)
		end
	end)
	safely(restorePlayerList)
	matchLookOn = false
	hudHidden = false
	roomState = "Closed"
	if h then
		safely(h.EndRoom)
	end
	local watcher = closeWatcher
	if watcher then
		safely(function()
			watcher(reason)
		end)
	end
end

local function runAfter(reason: string)
	local after = afterClose
	afterClose = nil
	local from = openedFrom
	openedFrom = nil
	local h = hooks
	if after then
		safely(after)
	elseif (reason == "close" or reason == CLOSE_BUTTON) and from and h then
		local panelName = (ROOM_META.Panels :: { [string]: string })[from]
		if panelName and panelName ~= LOCKER then
			safely(function()
				h.OpenPanel(panelName)
			end)
		end
	end
end

closeNow = function(reason: string)
	sequence += 1
	finish(reason)
	WardrobeStage.Uncover(true)
	runAfter(reason)
end

local function closeWithWipe(reason: string)
	roomState = "Closing"
	sequence += 1
	local myToken = sequence
	playSounds(SOUNDS.Close)
	setVisible(el("WardrobeList"), false)
	setVisible(el("WardrobeOffer"), false)
	WardrobeStage.Cover(function()
		if myToken ~= sequence then
			return
		end
		finish(reason)
		task.delay(TIMES.CloseUncover - TIMES.CloseCut, function()
			if myToken == sequence then
				WardrobeStage.Uncover()
				runAfter(reason)
			end
		end)
	end, reduced())
end

-- ─── Public ────────────────────────────────────────────────────────────────

function Wardrobe.Init(root: Instance, roomHooks: Hooks)
	panels = root
	hooks = roomHooks
	local panel = lockerPanel()
	if not panel then
		warnOnce("HubPanels." .. LOCKER .. " is missing")
		return
	end
	UIKit.WatchPhone(function(isPhone: boolean)
		local mode = if isPhone then phoneLayout() else SIDE
		if mode ~= layoutMode then
			layoutMode = mode
			sheetState = COLLAPSED
			if roomState == "Open" then
				safely(applyLayout)
			end
		end
	end)
	for _, g in ROOM_META.Groups do
		local id = g.Id
		onActivated(el("WardrobeList.Groups." .. id .. ROOM_META.GroupTabSuffix), function()
			setGroup(id)
		end)
	end
	for _, slot in allSlots() do
		onActivated(el("WardrobeList.Sections." .. slot .. ROOM_META.ChipSuffix), function()
			setChip(slot)
		end)
	end
	onActivated(el("WardrobeList.TryOnTray.WearAllButton"), wearAll)
	onActivated(el("WardrobeList.ActionBar.MainButton"), onMain)
	onActivated(el("WardrobeList.ActionBar.SecondaryButton"), onSecondary)
	onActivated(el("StageControls.CloseButton"), function()
		Wardrobe.Close(CLOSE_BUTTON, nil)
	end)
	onActivated(el("StageControls.FrontButton"), function()
		turnButton(ROOM.Turn.Front)
	end)
	onActivated(el("StageControls.SideButton"), function()
		turnButton(ROOM.Turn.Side)
	end)
	onActivated(el("StageControls.BackButton"), function()
		turnButton(ROOM.Turn.Back)
	end)
	onActivated(el("StageControls.MatchLookToggle"), toggleMatchLook)
	onActivated(el("WardrobeOffer.BackButton"), function()
		Wardrobe.HideOffer()
	end)
	WardrobeStage.SetFlexListener(function()
		local feed = el("StageControls.FeedLine")
		if feed and not reduced() then
			RewardFx.Bump(feed)
		end
	end)
end

function Wardrobe.On(): boolean
	if override ~= nil then
		return override
	end
	return Theme.Wardrobe.Enabled and KitAssets.Enabled()
end

function Wardrobe.Owns(): boolean
	return roomState ~= "Closed"
end

function Wardrobe.HidesHud(): boolean
	return hudHidden
end

function Wardrobe.TryOpen(panel: Instance, onto: Onto?): boolean
	if roomState ~= "Closed" then
		if onto and roomState == "Open" then
			safely(function()
				landOnto(onto)
			end)
		end
		return true
	end
	if not Wardrobe.On() then
		return false
	end
	local reason = whyNot(panel)
	if reason then
		warnOnce("the room cannot open (" .. reason .. "); today's Locker opens instead")
		return false
	end
	local h = hooks :: Hooks
	sequence += 1
	local myToken = sequence
	roomState = "Opening"
	openedFrom = if onto then onto.From else nil
	afterClose = nil
	local ok, err = pcall(h.BeginRoom)
	if not ok then
		warn("[Wardrobe] BeginRoom failed: " .. tostring(err))
	end
	playSounds(SOUNDS.Open)
	if breaks.NoCut then
		-- A check's control: the room opens with no cut, so the camera never leaves the town.
		task.defer(function()
			if myToken == sequence and roomState == "Opening" then
				cut(myToken, onto)
			end
		end)
		return true
	end
	WardrobeStage.Cover(function()
		cut(myToken, onto)
	end, reduced())
	return true
end

function Wardrobe.Close(reason: string, after: (() -> ())?)
	if roomState == "Closed" then
		return
	end
	if after then
		afterClose = after
	end
	-- Q, Backspace and B (MetaUI's closePanels) go back from the offer sheet first.
	if
		reason == "close"
		and offer
		and roomState == "Open"
		and player:GetAttribute("Mode") == nil
	then
		Wardrobe.HideOffer()
		return
	end
	-- A match or a death closes at once whoever asked first (MetaUI's closePanels hears a Mode before the room does).
	if player:GetAttribute("Mode") ~= nil then
		reason = "match"
	elseif aliveHumanoid() == nil then
		reason = "died"
	end
	local instant = INSTANT[reason] == true or roomState == "Opening"
	if instant then
		closeNow(reason)
		return
	end
	if roomState == "Closing" then
		return
	end
	closeWithWipe(reason)
end

function Wardrobe.Render()
	safely(render)
end

function Wardrobe.Sync3D()
	if roomState ~= "Open" then
		return
	end
	local grid = el("WardrobeList.CardGrid")
	local current = selectedRow()
	for _, row in COS.List do
		if row.Slot == chip then
			local card = if grid then grid:FindFirstChild(CARDS.Prefix .. row.Id) else nil
			if card then
				-- A re-mount runs SetIcon again: the Lock renderCards chose stays on its card.
				local icon = card:FindFirstChild("Icon")
				local lock = find(icon, "Lock")
				local locked = if lock and lock:IsA("GuiObject") then lock.Visible else false
				mountIcon(icon, row, current ~= nil and current.Id == row.Id)
				showLock(icon, locked)
			end
		end
	end
end

function Wardrobe.LeaveTo(panelName: string, pageId: string?)
	local h = hooks
	if not h then
		return
	end
	Wardrobe.Close("source", function()
		if pageId then
			h.OpenIndex(pageId)
		else
			h.OpenPanel(panelName)
		end
	end)
end

function Wardrobe.OpenOnto(source: string, key: string, from: string): boolean
	if not ClassKits.Pack(key) then
		return false
	end
	local panel = lockerPanel()
	if not panel then
		return false
	end
	return Wardrobe.TryOpen(panel, { Source = source, Key = key, From = from })
end

function Wardrobe.ShowOffer(source: string, key: string): boolean
	local hook = offerHook
	local sheet = el("WardrobeOffer")
	if
		roomState ~= "Open"
		or not hook
		or not sheet
		or not sheet:IsA("Frame")
		or not ClassKits.Pack(key)
	then
		return false
	end
	offer = { Source = source, Key = key }
	playSounds(SOUNDS.Offer)
	setVisible(el("WardrobeList"), false)
	sheet:SetAttribute(ATTR.OfferSource, source)
	sheet:SetAttribute(ATTR.OfferId, key)
	sheet:SetAttribute(ATTR.Prompted, true)
	sheet:SetAttribute(ATTR.OpenedFrom, openedFrom or "")
	sheet.Visible = true
	safely(function()
		hook.Fill(sheet, source, key)
	end)
	WardrobeStage.SetShot(ROOM.ChipShots.Skin)
	renderFeed()
	return true
end

function Wardrobe.HideOffer()
	if not offer then
		return
	end
	resetOffer()
	setVisible(el("WardrobeList"), roomState == "Open")
	WardrobeStage.SetShot(nil)
	playSounds(SOUNDS.Button)
	render()
end

function Wardrobe.SetOfferHook(hook: OfferHook?)
	offerHook = hook
	render()
end

local function countClones(): number
	local count = 0
	for _, inst in workspace:GetDescendants() do
		if inst.Name == ROOM.CloneName and inst:IsA("Model") then
			count += 1
		end
	end
	return count
end

function Wardrobe.Debug(): { [string]: any }
	local stage = WardrobeStage.Debug()
	return {
		open = roomState == "Open",
		state = roomState,
		group = group,
		chip = chip,
		shot = stage.shot,
		tryOns = table.clone(tryOns),
		tray = table.clone(trayOrder),
		layout = layoutMode,
		sheet = if layoutMode == PHONE_SIDE then nil else sheetState, -- PH-2: the side column has no sheet
		offer = if offer then { source = offer.Source, key = offer.Key } else nil,
		turn = stage.turn,
		zoom = stage.zoom,
		ringPlays = stage.ringPlays,
		stageParented = stage.parented,
		clones = countClones(),
		fires = fires,
		pending = table.clone(pending),
		wearAll = wearAllRunning,
		hudHidden = hudHidden,
		matchLook = matchLookOn,
		ticksPerSecondMax = stage.ticksPerSecondMax,
		fits = stage.fits,
		flatCards = if flatOverride ~= nil then flatOverride else CARDS.Flat,
		load = stage.load, -- FEEL fix round 1: WardrobeStage's try-on loads (WardrobeProbe "State")
	}
end

-- ─── Studio only ───────────────────────────────────────────────────────────

local STAGE_BREAKS: { [string]: boolean } =
	{ NoCut = true, CameraTurns = true, LapInPlace = true, KeepStage = true, WorldLight = true }

function Wardrobe._SetEnabled(on: boolean?)
	assert(Config.IsStudio, "Wardrobe._SetEnabled is Studio only")
	override = on
end

function Wardrobe._Break(name: string, on: boolean)
	assert(Config.IsStudio, "Wardrobe._Break is Studio only")
	breaks[name] = if on then true else nil
	if STAGE_BREAKS[name] then
		WardrobeStage._SetBreak(name, on)
	end
end

function Wardrobe._SetSourceRule(rule: string?)
	assert(Config.IsStudio, "Wardrobe._SetSourceRule is Studio only")
	sourceRule = rule
	render()
end

-- R2-S10-ROOMTEX: the cards rule for a check's control and Test 7's A/B in one session (Theme is
-- frozen); nil goes back to Theme.Wardrobe.Cards.Flat. The open room's cards follow at once. Until
-- atlas-v6 is the atlas in use it changes nothing: every kit card mounts either way.
function Wardrobe._SetFlatCards(on: boolean?)
	assert(Config.IsStudio, "Wardrobe._SetFlatCards is Studio only")
	flatOverride = on
	render()
end

function Wardrobe._OnClose(fn: ((reason: string) -> ())?)
	assert(Config.IsStudio, "Wardrobe._OnClose is Studio only")
	closeWatcher = fn
end

-- The same functions the buttons, keys and gestures call, for the checks.
function Wardrobe._Act(action: string, arg: any?): any
	assert(Config.IsStudio, "Wardrobe._Act is Studio only")
	if action == "Close" then
		Wardrobe.Close(CLOSE_BUTTON, nil)
		return true
	end
	if roomState ~= "Open" then
		return false
	end
	if action == "Group" then
		setGroup(tostring(arg))
	elseif action == "Chip" then
		setChip(tostring(arg))
	elseif action == "Card" then
		local row = COS.Rows[tostring(arg)]
		if not row then
			return false
		end
		if row.Slot ~= chip then
			setChip(row.Slot, true)
		end
		onCard(row)
	elseif action == "Main" then
		onMain()
	elseif action == "Secondary" then
		onSecondary()
	elseif action == "WearAll" then
		wearAll()
	elseif action == "TrayRemove" then
		backToMine(tostring(arg))
	elseif action == "Front" then
		turnButton(ROOM.Turn.Front)
	elseif action == "Side" then
		turnButton(ROOM.Turn.Side)
	elseif action == "Back" then
		turnButton(ROOM.Turn.Back)
	elseif action == "Turn" then
		WardrobeStage.TurnBy((tonumber(arg) or 0) * ROOM.Turn.DegreesPerPixel)
		dismissHint()
	elseif action == "Key" then
		keyLeft = arg == "Left"
		keyRight = arg == "Right"
		updateTurnInput()
	elseif action == "Zoom" then
		WardrobeStage.Zoom(tonumber(arg) or 1)
	elseif action == "Handle" then
		toggleSheet()
	elseif action == "Stage" then
		setSheet(COLLAPSED)
	elseif action == "MatchLook" then
		toggleMatchLook()
	else
		return false
	end
	return true
end

return Wardrobe
