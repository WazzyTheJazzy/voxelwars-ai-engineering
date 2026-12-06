--!strict
--[[
	MetaUI (client)
	===============
	Wires the hub UI that experience-designer built (StarterGui HubHud,
	HubPanels, Moments) by Name only. Every element is found with
	WaitForChild / FindFirstChild; a missing one warns once and is skipped.
	  HubHud     profile attributes (HubGold, Gems, AccountLevel, AccountXp,
	             AccountXpNext, EquippedClass, GoalText, GoalProgress, Badge_*)
	  HubPanels  the Profile_Sync snapshot; one panel open at a time; touch
	             controls hidden while open; Q / Backspace / gamepad B closes
	  Moments    QueueFound and Notice (the reward moments are Controllers.Rewards)
	  World      station prompts (HubStation tag; keepers turn their head while one
	             is shown), board YOU lines, statue spin
	The Locker's Head tab is the look editor: HeadSections chips pick Skin, Hair,
	Eyes or Hats. SeenByOthers.PreviewWorld holds a local animated clone of you.
	While Theme.Voxel3D.Enabled, Icon3D and RigPreview draw the panels in Voxel3D.Panels live for as
	long as each is open, and the Locker's clone goes when it closes. While a chest cutscene runs the
	HUD and panels are hidden and the panel that was open comes back after it.
	With Theme.Polish.Enabled panels, tabs, lists and the HUD move (UIKit's motion helpers). Every decision here happens when
	it always did, and only the look waits: a closing panel has already closed for every purpose.
	With Theme.Wardrobe.Enabled (Studio until Release 2) the Locker opens Controllers.Wardrobe's dressing room instead,
	through the M1-M11 lines marked "Wardrobe and"; off, none of them runs and the Locker is today's.
	The Shop's StarterPackRow, PassesTitle and PassRow stay hidden until an offer is on sale with a
	live price, and the passes also where paid random items are restricted. An owned pass reads
	OWNED and an owned Starter Pack hides. In Studio, the player attribute ShopPreview shows them
	all unowned and inert at their PreviewRobux prices, whatever the ids and ownership say.
	Class Kits (K2: reports/v1/roblox-architect-class-kits.md, amendments A1-A4): the Shop's ChampionBundleRow and KitGrid,
	each ClassCard's ClassKitButton and the dressing room's WardrobeOffer sheet show a Kit or the Champion Bundle only while
	Shared.ClassKits.OfferAvailable says it is on offer to this player, or it is owned, or a Studio ShopPreview shows it. A
	Kit sells for Gems only: its buttons fire ClassKit_Buy with the key and the server decides. The bundle's fire
	Store_PromptProduct and it is granted in ProcessReceipt. Try on and the Kit button open the room onto the sheet
	(openOffer), or the Shop at the card without the room. Nothing opens an offer by itself and nothing runs on a
	purchase-finished signal: a card or the sheet reads Owned once Profile_Sync says so. DevKitSale is read only under
	Config.IsStudio, and so is DevBundleSale (K3a: the bundle's Studio test sale, as StoreService.OnSale reads it). In
	Studio only, a price hold (MetaUI._Test().HoldPrices and KitProbe's priceHeld control) keeps every live price nil.
	Loot (Slice 12, roblox-architect-slice12-loot.md): a chest card shows only while Shared.LootRules.IsOpen says its
	window is open, and is blocked by LootRules.Blocked (PaidRandom or PolicyBlocked, unless the policy says allowed);
	its pity counts under LootRules.PityKey; Index pages and their entries are LootRules.IndexListed and IndexEntries, so
	the client lists what the server pays. With KitAssets on and the Slice 12 rows loaded, each card's odds table is a
	tap target (SeeItemsButton) for HubPanels.CratesPanel.ItemsSheet (ui/36): every item of that chest with its exact
	chance (LootRules.Table, Meta.Wardrobe.Copy.Percent), an Owned mark, the pity line and a note. For a known-restricted
	player (PaidRandomAllowed false; nil is still loading) the sheet is the Workshop: each item's fixed price
	(LootRules.WorkshopOffer, this week's featured row at its Store price) and a Buy button that fires Store_Buy with the
	id, and the server decides (StoreService). An Index page with no tab gets one cloned from DropTrailTab, and a page
	whose tiers are all claimed short of every entry reads Rewards claimed. With KitAssets off every path is today's.
	Display only: buttons fire the hub remotes with an id; the server decides.
]]

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassKits = require(Shared:WaitForChild("ClassKits"))
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local LootRules = require(Shared:WaitForChild("LootRules"))
local Net = require(Shared:WaitForChild("Net"))
local Progression = require(Shared:WaitForChild("Progression"))
local Theme = require(Shared:WaitForChild("Theme"))
local Meta = require(script.Parent:WaitForChild("Meta"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local CharacterSkin = require(script.Parent:WaitForChild("CharacterSkin"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local Rewards = require(script.Parent:WaitForChild("Rewards"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UIHelpers = require(script.Parent:WaitForChild("UI"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local WalletDisplay = require(script.Parent:WaitForChild("WalletDisplay"))
local Icon3D = if Theme.Voxel3D.Enabled then require(script.Parent:WaitForChild("Icon3D")) else nil
local RigPreview = if Theme.Voxel3D.Enabled
	then require(script.Parent:WaitForChild("RigPreview"))
	else nil
local Wardrobe = if Theme.Wardrobe.Enabled
	then require(script.Parent:WaitForChild("Wardrobe"))
	else nil

local player = Players.LocalPlayer
local META = Config.Meta
local UI = META.UI
local LB = META.Leaderboards
local QUEUE_TICK_SECONDS = 0.5
local BANNERS: { [string]: boolean } = { RewardToast = true, QueueFound = true, Notice = true }
local PASS_PREFIX = META.Products.PassAttributePrefix
local STARTER_ATTRIBUTE = PASS_PREFIX .. "Starter"
local KITS = META.ClassKits
local KIT_COPY = KITS.Copy
local KIT_THEME = Theme.ClassKits
local ROOM_PANELS = META.Wardrobe.Panels
local OFFER_SOURCES = META.Wardrobe.OfferSources
local BUNDLE_KEY = META.Products.BundleKey
local KIT_CARD_PREFIX = "KitCard_"
local CHAMPION_ROW = "ChampionBundleRow"
local GEMS_TITLE = "GemsTitle" -- the Shop's Gem packs, where Get Gems lands
local OFFER_CHIPS = 4 -- WardrobeOffer.Chips.Chip1..Chip4
local OUTFIT_SLOT, TITLE_SLOT, HEAD_SLOT, CAPE_SLOT = "Outfit", "Title", "Head", "Cape"
-- MetaConfig's Wardrobe.Panels by panel name: where the room's Close goes back to (its OpenedFrom).
local OFFER_FROM: { [string]: string } = {}
for from, panelName in ROOM_PANELS do
	OFFER_FROM[panelName] = from
end
-- Slice 12's every-item sheet and Workshop. CRATE_COPY is the gated MetaConfig block's: nil with Theme.KitArt off.
local CRATE_COPY: any = (META.Crates :: any).Copy
local PERCENT = META.Wardrobe.Copy.Percent -- the room's per-item chance format, so the sheet and the room read alike
local POLICY_ATTRIBUTE = "PaidRandomAllowed" -- PolicyGate's: true allowed, false known restricted, nil still loading
local SHEET_NAME = "ItemsSheet" -- HubPanels.CratesPanel.ItemsSheet (ui/36)
local SEE_ITEMS = "SeeItemsButton" -- over each card's OddsTable (ui/36)
local ODDS_ROW = "ItemOddsRow" -- HubPanels.Templates.ItemOddsRow (ui/36)
local ODDS_ROW_PREFIX = ODDS_ROW .. "_"
local TAB_SOURCE = "DropTrailTab" -- the saved Index tab a page with no tab is cloned from
local WORKSHOP_SOURCE = "Workshop" -- an item's source line where the Workshop sells it to this player
local LOOK_ATTRIBUTES = { "LookSkin", "LookHair", "LookEyes" }
local LOCKER_ROWS: { [string]: { Tab: string, Sections: { string }? } } = {}
for _, row in META.LockerTabs do
	LOCKER_ROWS[row.Tab] = row
end

local STATION_PANELS: { [string]: string } = {
	Portal = "ModePicker",
	Classes = "ClassesPanel",
	Shop = "ShopPanel",
	Upgrades = "UpgradesPanel",
	Locker = "LockerPanel",
	Crates = "CratesPanel",
	Index = "IndexPanel",
}
local PANEL_STATIONS: { [string]: string } = {}
for station, panel in STATION_PANELS do
	PANEL_STATIONS[panel] = station
end
local HUD_BUTTONS: { [string]: { panel: string, badge: string? } } = {
	["LeftGrid.ClassesButton"] = { panel = "ClassesPanel", badge = "Badge_Classes" },
	["LeftGrid.LockerButton"] = { panel = "LockerPanel" },
	["LeftGrid.UpgradesButton"] = { panel = "UpgradesPanel", badge = "Badge_Upgrades" },
	["LeftGrid.IndexButton"] = { panel = "IndexPanel", badge = "Badge_Index" },
	["RightColumn.ShopButton"] = { panel = "ShopPanel" },
	["RightColumn.CratesButton"] = { panel = "CratesPanel", badge = "Badge_Crates" },
}
-- The phone hub's Menu tray (Theme.Phone.HubHud): MenuButton opens and closes these parts, and its badge sums the
-- badges of the HUD_BUTTONS tiles under TRAY_TILES.
local MENU_BUTTON = "MenuButton"
local TRAY_PARTS = { "LeftGrid", "AudioToggles" }
local TRAY_TILES = "LeftGrid."
local TRAY_ATTRIBUTE = "PhoneTray" -- on HubHud: true while the tray is open
local MetaUI = {}

local hud: Instance? = nil
local panels: Instance? = nil
local moments: Instance? = nil
local openPanel: string? = nil
local lockerSlot = META.LockerTabs[1].Tab
local lockerSection = (META.LockerTabs[1].Sections :: { string })[1]
local lockerGridBase: { Position: UDim2, Size: UDim2 }? = nil
local lookRefreshQueued = false
local indexPage = META.Index.Order[1]
local lastLobby: { [string]: any }? = nil
local queuedSince: number? = nil
local onModal: (boolean) -> () = function(_open: boolean) end
local warned: { [string]: boolean } = {}
local touchWasEnabled = true
local cutsceneHidden = false
local trayOpen = false -- the phone hub's Menu tray
local revealOpen = false -- a chest reveal is on screen, buttons and all, with or without a panel under it
local listMotion: string? = nil -- "open" or "tab" while a render may move its list; a refresh never does
local refreshStaggers = false -- a check's control: a refresh that pops the list as an open does
-- The offer sheet K2 fills (Wardrobe.SetOfferHook): what it shows, nil while it is hidden.
type OfferShown = {
	Sheet: Frame,
	Source: string,
	Key: string,
	From: string,
	OwnedAtFill: boolean,
	Landing: boolean,
}
local offerShown: OfferShown? = nil
-- Get Gems: the sheet to bring back when a Gem pack lands or the Shop closes, and when it last came back (a probe reads it).
local pendingReopen: { Source: string, Key: string, From: string, Gems: number }? = nil
local reopenAt: number? = nil
-- A ClassCard's saved start-item row (its Kit frame), back while its Kit button hides.
local startItemsBase: { [Instance]: { Position: UDim2, Size: UDim2 } } = {}
local badgeShown: { [string]: number } = {}
local hudLevel: number? = nil
-- Slice 12: the chest whose ItemsSheet shows (nil while it is hidden), the crate and mode its rows were built for, the
-- Index tabs this file hid or cloned, and in Studio only the sheet's check breaks and the Workshop view (_Test).
local sheetCrate: string? = nil
local sheetBuilt: string? = nil
local hiddenTabs: { [Instance]: boolean } = {}
local sheetBreaks: { [string]: boolean } = {}
local workshopView = false

local statueBase: { [Instance]: CFrame } = {}

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function warnOnce(name: string)
	if not warned[name] then
		warned[name] = true
		warn("[MetaUI] missing " .. name)
	end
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

local function setFill(bar: Instance?, ratio: number, rolled: boolean?)
	local fill = bar and bar:FindFirstChild("Fill")
	if fill and fill:IsA("GuiObject") then
		if Theme.Polish.Enabled then
			UIKit.EaseFill(fill, ratio, rolled)
		else
			fill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
		end
	end
end

local function onActivated(inst: Instance?, fn: () -> ())
	if inst and inst:IsA("GuiButton") then
		inst.Activated:Connect(fn)
	end
end

local setIcon = UIKit.SetIcon
local sound = Sfx.Play

local fmt = WalletDisplay.Format
local price = WalletDisplay.Price

local function view(): { [string]: any }?
	return Meta.Get()
end

-- Slice 12: the server's clock, which a seasonal chest's window and a Season page are read against (unix seconds).
local function serverNow(): number
	return workspace:GetServerTimeNow()
end

-- The every-item sheet and the Workshop exist only with KitAssets on and the Slice 12 rows loaded.
local function sheetOn(): boolean
	return CRATE_COPY ~= nil and KitAssets.Enabled()
end

-- Known restricted: PolicyGate answered no, or failed. Nil is still loading and never the Workshop. Studio only: the
-- Workshop view shows it to any player with no server change (C135 Sheet's Workshop half), and its buttons fire nothing.
local function workshopMode(): boolean
	return (Config.IsStudio and workshopView) or player:GetAttribute(POLICY_ATTRIBUTE) == false
end

-- The Theme.ButtonStates row for a Shop price: its currency's when the balance covers it.
local function priceState(currency: string, amount: number): string
	local v = view()
	local balance = if v then (if currency == "HubGold" then v.HubGold else v.Gems) else 0
	if type(balance) ~= "number" or balance < amount then
		return "Short"
	end
	return Theme.AffordableStates[currency] or "Normal"
end

-- A price and its state. A kit button shows the number beside a currency icon; another the price
-- in words.
local function setPriceButton(button: Instance?, prefix: string, currency: string, amount: number)
	if button and button:FindFirstChild("Icon") then
		UIKit.SetPrice(button, prefix .. fmt(amount), Theme.CurrencyIcons[currency])
	else
		setText(button, prefix .. price(currency, amount))
	end
	UIKit.SetButtonState(button, priceState(currency, amount))
end

local function setPlainButton(button: Instance?, text: string, state: string)
	if button and button:FindFirstChild("Icon") then
		UIKit.SetPrice(button, text, "")
	else
		setText(button, text)
	end
	UIKit.SetButtonState(button, state)
end

local function itemName(id: string): string
	local row = META.Cosmetics.Rows[id]
	return if row then row.Name else id
end

-- The pack whose Owns row grants this cosmetic, if any.
local function packOf(id: string): any
	for _, pack in META.Products.Packs do
		if pack.Owns and table.find(pack.Owns, id) then
			return pack
		end
	end
	return nil
end

local function sourceText(id: string): string
	local row = META.Cosmetics.Rows[id]
	if not row then
		return ""
	end
	local line = ClassKits.SourceLine(row) -- a Kit's or the bundle's item: "Comes with the Knight Kit"
	if line then
		return line
	end
	local pack = packOf(id)
	if pack then
		return pack.Name
	end
	-- Slice 12: where the Workshop sells it to this known-restricted player, that is where it comes from.
	if sheetOn() and workshopMode() and LootRules.WorkshopOffer(row, false, serverNow()) then
		return WORKSHOP_SOURCE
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

-- ─── Moments ───────────────────────────────────────────────────────────────

local bannerQueue: { () -> () } = {}
local bannerBusy = false
local bannerShown: GuiObject? = nil
local bannerRun: (() -> ())? = nil
local bannerToken = 0

-- Starts the next banner. A chest cutscene holds them until it closes: its item name sits in this slot.
local function pumpBanners()
	if bannerBusy or cutsceneHidden then
		return
	end
	local nextBanner = table.remove(bannerQueue, 1)
	if nextBanner then
		nextBanner()
	end
end

local function showFor(name: string, seconds: number, setup: (Instance) -> ())
	local m = find(moments, name)
	if not m or not m:IsA("GuiObject") then
		warnOnce("Moments." .. name)
		return
	end
	-- RewardToast, QueueFound and Notice share one top-centre slot: one at a time.
	if BANNERS[name] then
		local function run()
			bannerBusy = true
			bannerToken += 1
			local token = bannerToken
			-- A setup that throws must not hold the slot for the rest of the session.
			local ok, err = pcall(setup, m)
			if ok then
				m.Visible = true
				UIKit.SlideIn(m)
				bannerShown = m
				bannerRun = run
			else
				warn("[MetaUI] banner " .. name .. " failed: " .. tostring(err))
			end
			task.delay(if ok then seconds else 0, function()
				if token ~= bannerToken then
					return -- a cutscene took this banner back, and it runs again after the close
				end
				UIKit.SlideOut(m)
				bannerShown = nil
				bannerRun = nil
				bannerBusy = false
				pumpBanners()
			end)
		end
		table.insert(bannerQueue, run)
		pumpBanners()
		return
	end
	setup(m)
	m.Visible = true
	local token = (m:GetAttribute("ShowToken") or 0) + 1
	m:SetAttribute("ShowToken", token)
	task.delay(seconds, function()
		if m:GetAttribute("ShowToken") == token then
			m.Visible = false
		end
	end)
end

local function notice(text: string, color: Color3?)
	showFor("Notice", UI.BigRollNoticeSeconds, function(m)
		local label = m:FindFirstChild("Text")
		setText(label, text)
		if label and label:IsA("TextLabel") then
			label.TextColor3 = color or Theme.Colors.TextWhite
		end
	end)
end

-- ─── Panels ────────────────────────────────────────────────────────────────

local renderers: { [string]: () -> () } = {}
-- Set by the Crates panel's renderer below (Slice 12): hides the ItemsSheet and drops its rows.
local closeItems: (quiet: boolean?) -> () = function(_quiet: boolean?) end
-- Set in the Class Kits section, below the Shop's helpers they use.
local refreshOffer: () -> () = function() end
local reopenOffer: () -> () = function() end
local renderClassKit: (Instance, string, { [string]: any }) -> () = function(
	_card: Instance,
	_classId: string,
	_v: { [string]: any }
)
end

-- Live Robux price of a developer product (managed pricing can change it), fetched
-- once per id off the render path; nil until it arrives. Display only.
local robuxPrices: { [string]: number } = {}
local priceFetching: { [string]: boolean } = {}
local pricesHeld = false -- Studio only (holdPrices): no live price while held, so a price-gated row hides
local function robuxPrice(id: number, infoType: Enum.InfoType): number?
	if pricesHeld then
		return nil
	end
	local key = infoType.Name .. tostring(id)
	local cached = robuxPrices[key]
	if cached or priceFetching[key] then
		return cached
	end
	priceFetching[key] = true
	task.spawn(function()
		local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, id, infoType)
		if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
			robuxPrices[key] = info.PriceInRobux
			if openPanel == "ShopPanel" then
				renderers.ShopPanel()
			end
			refreshOffer() -- the bundle's sheet waits for its price too
		else
			priceFetching[key] = nil -- try again on the next render
		end
	end)
	return nil
end

local function panelOf(name: string): Instance?
	return if panels then panels:FindFirstChild(name) else nil
end

-- The live icons and the Locker's clone exist only while their panel shows. name: the panel on screen. One on its way out
-- keeps them until it has gone, and then this runs again.
local function sync3D(name: string?)
	if not Icon3D or not RigPreview then
		return
	end
	for _, other in STATION_PANELS do
		local panel = panelOf(other)
		if panel and other ~= name and not UIKit.IsLeaving(panel) then
			Icon3D.ReleaseTree(panel)
		end
	end
	if name ~= "LockerPanel" then
		local locker = panelOf("LockerPanel")
		local seen = locker and locker:FindFirstChild("SeenByOthers", true)
		if seen and seen:IsA("ViewportFrame") and not (locker and UIKit.IsLeaving(locker)) then
			RigPreview.Clear(seen)
		end
	end
	if Wardrobe and name == "LockerPanel" and Wardrobe.Owns() then
		Wardrobe.Sync3D()
		return
	end
	local panel = if name then panelOf(name) else nil
	if panel and name and Theme.Voxel3D.Panels[name] then
		local gridName = Theme.Voxel3D.Grids[name]
		if gridName then
			Icon3D.BindGrid(panel:FindFirstChild(gridName, true))
		end
		Icon3D.BindTree(panel)
	end
end

-- PLAY breathes only while it is on screen and what the player can do next. It stops for anything that covers or hides it.
local function syncPlayPulse()
	local play = hud and hud:FindFirstChild("PlayButton")
	if Theme.Polish.Enabled and play and play:IsA("GuiObject") then
		UIKit.Pulse(
			play,
			player:GetAttribute("Mode") == nil
				and not cutsceneHidden
				and not revealOpen
				and openPanel == nil
				and not (lastLobby and lastLobby.MyQueue)
		)
	end
end

-- ─── Phone tray ────────────────────────────────────────────────────────────
-- On a phone (UIKit.IsPhone(); rows in Theme.Phone.HubHud) the station tiles and the audio toggles fold behind
-- MenuButton. A tap on it opens or closes the tray. A tile press, any panel opening, the cutscene hiding the HUD and
-- a match starting close it, so the hub always shows again with it closed. A toggle press leaves it open. MenuButton's
-- badge sums the tiles' badges and hides while the tray is open, since the tiles then show their own.

local function phoneHub(): boolean
	return hud ~= nil and UIKit.PhoneApplied(hud :: Instance)
end

local function renderMenuBadge()
	local badge = find(hud, MENU_BUTTON .. ".Badge")
	if not badge then
		return
	end
	if not phoneHub() or trayOpen then
		setVisible(badge, false)
		return
	end
	if WalletDisplay.IsHeld() then
		return -- the badges wait with the wallet during a reveal
	end
	local a = player:GetAttributes()
	local count = 0
	for path, info in HUD_BUTTONS do
		local n = if info.badge then a[info.badge] else nil
		if type(n) == "number" and string.sub(path, 1, #TRAY_TILES) == TRAY_TILES then
			count += n
		end
	end
	setVisible(badge, count > 0)
	setText(find(badge, "Count"), tostring(count))
	if Theme.Polish.Enabled then
		local before = badgeShown[MENU_BUTTON]
		badgeShown[MENU_BUTTON] = count
		if before and count > before then
			RewardFx.Bump(badge)
		end
	end
end

-- Opens or closes the tray. instant: no motion, for a HUD that is hiding anyway.
local function setTray(open: boolean, instant: boolean?)
	local root = hud
	if not root then
		return
	end
	local want = open and phoneHub()
	local changed = want ~= trayOpen
	trayOpen = want
	root:SetAttribute(TRAY_ATTRIBUTE, want)
	if phoneHub() and (changed or instant) then
		for _, name in TRAY_PARTS do
			local part = root:FindFirstChild(name)
			if part and part:IsA("GuiObject") then
				if instant then
					UIKit.TrayStop(part)
					part.Visible = want
				elseif want then
					UIKit.TrayIn(part)
				else
					UIKit.TrayOut(part)
				end
			end
		end
	end
	renderMenuBadge()
end

-- The phone rows on or off, as UIKit.WatchPhone says. Either way the tray starts closed.
local function setPhoneHub(on: boolean)
	local root = hud
	if not root then
		return
	end
	if on then
		UIKit.ApplyPhoneRows(root, Theme.Phone.HubHud)
	else
		UIKit.RestorePhoneRows(root)
	end
	trayOpen = false
	root:SetAttribute(TRAY_ATTRIBUTE, false)
	renderMenuBadge()
end

-- What MenuButton's click calls.
local function pressMenu()
	setTray(not trayOpen)
end

local function panelGone()
	sync3D(openPanel)
end

-- Starts a panel's leave, for one that is closing or being replaced.
local function leavePanel(name: string)
	local panel = panelOf(name)
	if panel and panel:IsA("GuiObject") then
		UIKit.ClosePanel(panel, panelGone)
	end
end

local function closePanels()
	if not panels then
		return
	end
	if Wardrobe and Wardrobe.Owns() then
		Wardrobe.Close("close", nil)
		return
	end
	local was = openPanel
	openPanel = nil
	closeItems(true)
	if Theme.Polish.Enabled then
		for _, name in STATION_PANELS do
			leavePanel(name)
		end
		UIKit.HideScrim(panels:FindFirstChild("Scrim"))
	else
		for _, name in STATION_PANELS do
			setVisible(panelOf(name), false)
		end
		sync3D(nil)
		setVisible(panels:FindFirstChild("Scrim"), false)
	end
	setVisible(panels:FindFirstChild("TestPricesNote"), false)
	if was then
		sound("UiClose")
		GuiService.TouchControlsEnabled = touchWasEnabled
		onModal(cutsceneHidden or revealOpen)
	end
	syncPlayPulse()
	if was == "ShopPanel" then
		reopenOffer() -- Get Gems: the Shop closed, so the sheet comes back
	end
end

-- A render that may move its list. kind: "open" or "tab". Old cards fade in the renderer, new ones pop here.
local function renderMoving(name: string, kind: string)
	local render = renderers[name]
	if render then
		listMotion = kind
		render()
		listMotion = nil
	end
	local panel = panelOf(name)
	local prefixes = Theme.Motion.Stagger.Panels[name]
	if Theme.Polish.Enabled and panel and prefixes then
		UIKit.Stagger(panel, UIKit.Cards(panel, prefixes))
	end
end

-- A tab's press. The same tab again is a refresh, so only a real change moves the list.
local function renderTab(name: string, changed: boolean)
	if changed or UIKit.Broken("SameTabMoves") then
		renderMoving(name, "tab")
	else
		local render = renderers[name]
		if render then
			render()
		end
	end
end

local function openPanelNamed(name: string)
	local panel = panelOf(name)
	if not panel then
		warnOnce("HubPanels." .. name)
		return
	end
	if player:GetAttribute("Mode") ~= nil or cutsceneHidden then
		return
	end
	if name ~= ROOM_PANELS.Shop then
		pendingReopen = nil -- the player went somewhere else after Get Gems
	end
	if Wardrobe and Wardrobe.Owns() and name ~= "LockerPanel" then
		Wardrobe.Close("panel", function()
			openPanelNamed(name)
		end)
		return
	end
	if Wardrobe and name == "LockerPanel" and Wardrobe.On() and Wardrobe.TryOpen(panel) then
		return
	end
	setTray(false)
	if openPanel ~= name then
		closeItems(true) -- Slice 12: the sheet belongs to the Crates panel as it was left
	end
	local wasOpen = openPanel ~= nil
	local fresh = true
	if Theme.Polish.Enabled and panel:IsA("GuiObject") then
		for _, other in STATION_PANELS do
			if other ~= name then
				leavePanel(other)
			end
		end
		fresh = UIKit.OpenPanel(panel, wasOpen)
		UIKit.ShowScrim((panels :: Instance):FindFirstChild("Scrim"))
	else
		for _, other in STATION_PANELS do
			setVisible(panelOf(other), other == name)
		end
		setVisible((panels :: Instance):FindFirstChild("Scrim"), true)
	end
	setVisible(
		(panels :: Instance):FindFirstChild("TestPricesNote"),
		META.ShowTestPriceFooter and META.PricingPlaceholder
	)
	sound("UiOpen")
	if not wasOpen then
		touchWasEnabled = GuiService.TouchControlsEnabled
		GuiService.TouchControlsEnabled = false
		onModal(true)
	end
	openPanel = name
	if name == "IndexPanel" then
		Net.Get("Index_MarkSeen"):FireServer(indexPage)
	elseif name == "ModePicker" then
		Net.Get("Queue_Request"):FireServer("Refresh")
	end
	if fresh then
		listMotion = "open"
	end
	local render = renderers[name]
	if render then
		render()
	end
	listMotion = nil
	sync3D(name)
	local prefixes = Theme.Motion.Stagger.Panels[name]
	if fresh and Theme.Polish.Enabled and prefixes then
		UIKit.Stagger(panel, UIKit.Cards(panel, prefixes))
	end
	syncPlayPulse()
end

function MetaUI.Open(name: string)
	openPanelNamed(name)
end

function MetaUI.Close()
	closePanels()
end

local function wallets()
	local v = view()
	if not v or not panels then
		return
	end
	for _, name in STATION_PANELS do
		local pills = find(panelOf(name), "TitleBar.WalletPills")
		setText(find(pills, "Gold.Amount"), fmt(WalletDisplay.Shown("HubGold", v.HubGold)))
		setText(find(pills, "Gems.Amount"), fmt(WalletDisplay.Shown("Gems", v.Gems)))
	end
end

-- Release 4 A2b, waiting from Training (Config.Scale.Queue.TrainWhileQueued under Scale and Scale.Queue): the card
-- of the queue he is in says when his match starts and that he can practise in Training until then. Off, as before.
local function trainWhileQueuedOn(): boolean
	local scale = Config.Scale
	return scale.Enabled and scale.Queue.Enabled and scale.Queue.TrainWhileQueued
end

local function trainingQueueText(m: any): string
	local copy = Config.Training.QueueCopy
	local countdown = m.Countdown
	if type(countdown) == "number" then
		return string.format(copy.Next, tostring(m.Name), countdown // 60, countdown % 60)
	end
	return string.format(copy.Waiting, tostring(m.Name))
end

renderers.ModePicker = function()
	local panel = panelOf("ModePicker")
	local info = lastLobby
	if not panel or not info then
		return
	end
	for _, m in info.Modes do
		local card = panel:FindFirstChild("ModeCard_" .. m.Id, true)
		if card then
			local queued = info.MyQueue == m.Id
			local status: string
			if queued then
				local waited = if queuedSince then os.clock() - queuedSince else 0
				status = string.format("Finding players %d:%02d", waited // 60, waited % 60)
			elseif m.Queued > 0 then
				status = string.format("%d in queue", m.Queued)
			else
				status = "Bots fill in"
			end
			if m.Countdown then
				status ..= string.format(" · starting in %ds", m.Countdown)
			end
			if queued and trainWhileQueuedOn() then
				status = trainingQueueText(m)
			end
			setText(card:FindFirstChild("Status"), status)
			setText(
				card:FindFirstChild("Players"),
				string.format("%d-%d · %d playing", m.Min, m.Max, m.Playing)
			)
		end
	end
	setVisible(panel:FindFirstChild("LeaveQueueButton", true), info.MyQueue ~= nil)
end

-- A class card's portrait in its own clip, and its kit chips from the row rather than the saved list.
local function renderClass3D(card: Instance, row: any)
	if not Icon3D then
		return
	end
	local kit = card:FindFirstChild("Kit")
	for index = 1, 3 do
		local item = row.Kit[index]
		setIcon(kit and kit:FindFirstChild("Kit" .. index), if item then "Item_" .. item else "")
	end
	local portrait = card:FindFirstChild("Icon")
	if portrait and portrait:IsA("ImageLabel") then
		local prop = if row.Kit[1] then "Item_" .. row.Kit[1] else nil
		-- Gear REVISION 2 (section 6): a CardClips row's pose; nil (Polish off, or no row) plays Class_<Id>.
		local cardClip = if META.ClassGear then META.ClassGear.CardClips[row.Id] else nil
		Icon3D.MountRig(portrait, "Class_" .. row.Id, row.Look, cardClip, prop, row.Id)
	end
end

renderers.ClassesPanel = function()
	local panel = panelOf("ClassesPanel")
	local v = view()
	if not panel or not v then
		return
	end
	for _, classId in META.Classes.Order do
		local row = META.Classes.Rows[classId]
		local card = panel:FindFirstChild("ClassCard_" .. classId, true)
		if card then
			renderClass3D(card, row)
			local owned = v.Owned.Classes[classId] == true
			local equipped = v.Equipped.Class == classId
			setVisible(find(card, "Icon.Lock"), not owned)
			setText(card:FindFirstChild("Perk"), row.Desc)
			local u = row.Unlock
			local button = card:FindFirstChild("BuyButton")
			if equipped then
				setPlainButton(button, "EQUIPPED", "Owned")
			elseif owned then
				setPlainButton(button, "EQUIP", "Normal")
			elseif u.Kind == "Gold" then
				setPriceButton(button, "", "HubGold", u.Amount)
			elseif u.Kind == "Gems" then
				setPriceButton(button, "", "Gems", u.Amount)
			else
				setPlainButton(button, "Reach LV " .. u.Amount, "Short")
			end
			local border = card:FindFirstChild("Border")
			if border and border:IsA("UIStroke") then
				border.Color = if equipped then Theme.Colors.SelectedSlot else Theme.Colors.Border
			end
			renderClassKit(card, classId, v)
		end
	end
end

renderers.UpgradesPanel = function()
	local panel = panelOf("UpgradesPanel")
	local v = view()
	if not panel or not v then
		return
	end
	for _, upgradeId in META.Upgrades.Order do
		local row = META.Upgrades.Rows[upgradeId]
		local card = panel:FindFirstChild("UpgradeCard_" .. upgradeId, true)
		if card then
			local level = v.Upgrades[upgradeId] or 0
			for k = 1, 5 do
				local pip = find(card, "Pips.Pip" .. k)
				if pip and pip:IsA("GuiObject") then
					pip.Visible = k <= row.MaxLevel
					pip.BackgroundColor3 = if k <= level
						then Theme.Colors.PipFull
						else Theme.Colors.PipEmpty
				end
			end
			local cost = row.Costs[level + 1]
			setText(
				card:FindFirstChild("Effect"),
				if cost then "Next: " .. row.Desc else "Max level"
			)
			local button = card:FindFirstChild("BuyButton")
			if cost then
				setPriceButton(button, "", "HubGold", cost)
			else
				setPlainButton(button, "MAX", "Owned")
			end
		end
	end
end

local function cloneTemplate(name: string): Instance?
	local template = find(panels, "Templates." .. name)
	if not template then
		warnOnce("HubPanels.Templates." .. name)
		return nil
	end
	local copy = template:Clone()
	setVisible(copy, true)
	return copy
end

-- On a tab change the old cards fade over the new ones. Their icons stay mounted until they go.
local function fadeOldCards(grid: Instance, prefix: string)
	if listMotion ~= "tab" or not grid:IsA("GuiObject") then
		return
	end
	local cards: { GuiObject } = {}
	for _, child in grid:GetChildren() do
		if child:IsA("GuiObject") and string.sub(child.Name, 1, #prefix) == prefix then
			table.insert(cards, child)
		end
	end
	UIKit.GhostCards(grid, cards, if Icon3D then Icon3D.ReleaseTree else nil)
end

local function clearGrid(grid: Instance, prefix: string)
	if Icon3D then
		Icon3D.ReleaseTree(grid) -- so their viewports go back to the pool
	end
	for _, child in grid:GetChildren() do
		if child:IsA("GuiObject") and string.sub(child.Name, 1, #prefix) == prefix then
			child:Destroy()
		end
	end
end

-- The slot the Locker grid shows: the Head tab's chosen section, else the tab itself.
local function lockerShownSlot(): string
	local row = LOCKER_ROWS[lockerSlot]
	return if row and row.Sections then lockerSection else lockerSlot
end

-- HeadSections chips: shown on the Head tab only, pushing ItemGrid down by ReservePx.
local function renderHeadSections(panel: Instance, grid: Instance)
	local sections = panel:FindFirstChild("HeadSections", true)
	if not sections or not sections:IsA("GuiObject") then
		lockerSection = lockerSlot -- no chip row: the Head tab stays the hats grid
		return
	end
	local row = LOCKER_ROWS[lockerSlot]
	local onHead = row ~= nil and row.Sections ~= nil
	sections.Visible = onHead
	local reserve = sections:GetAttribute("ReservePx")
	if grid:IsA("GuiObject") and type(reserve) == "number" then
		local base = lockerGridBase
		if not base then
			base = { Position = grid.Position, Size = grid.Size }
			lockerGridBase = base
		end
		local shift = UDim2.fromOffset(0, if onHead then reserve else 0)
		grid.Position = (base :: any).Position + shift
		grid.Size = (base :: any).Size - shift
	end
	for section, chipName in META.SectionChips do
		local chip = sections:FindFirstChild(chipName)
		if chip and chip:IsA("GuiButton") then
			UIKit.SetButtonState(chip, if section == lockerSection then "Normal" else "Owned")
			local label = chip:FindFirstChild("Label")
			if label and label:IsA("TextLabel") then
				label:SetAttribute(Theme.Text.FitMaxAttribute, UI.ChipTextMax)
			end
			setText(chip, META.SlotLabels[section])
			if chip:GetAttribute("Wired") ~= true then
				chip:SetAttribute("Wired", true)
				onActivated(chip, function()
					local changed = lockerSection ~= section
					lockerSection = section
					sound("UiTab")
					renderTab("LockerPanel", changed)
				end)
			end
		end
	end
	UIKit.SelectTab(sections, sections:FindFirstChild(META.SectionChips[lockerSection] or ""))
end

-- "Seen by others": a local animated copy of your character in PreviewWorld.
local function renderSeenByOthers(panel: Instance)
	local viewport = panel:FindFirstChild("SeenByOthers", true)
	local character = player.Character
	if not viewport or not viewport:IsA("ViewportFrame") or not character then
		return
	end
	local world = viewport:FindFirstChild("PreviewWorld")
	if not world then
		warnOnce("LockerPanel.SeenByOthers.PreviewWorld")
		return
	end
	if RigPreview then
		RigPreview.ShowCharacter(viewport, world, META.SeenCamera)
		return
	end
	world:ClearAllChildren()
	local oldCamera = viewport:FindFirstChildOfClass("Camera")
	if oldCamera then
		oldCamera:Destroy()
	end
	local archivable = character.Archivable
	character.Archivable = true
	local copy = character:Clone()
	character.Archivable = archivable
	if not copy then
		return
	end
	for _, inst in copy:GetDescendants() do
		if inst:IsA("LuaSourceContainer") then
			inst:Destroy()
		end
	end
	copy:PivotTo(CFrame.new())
	copy.Parent = world
	AnimationPlayer.AttachPreview(copy)
	CharacterSkin.Apply(copy)
	local seen = META.SeenCamera
	local camera = Instance.new("Camera")
	camera.CFrame =
		CFrame.lookAt(Vector3.new(0, seen.Height, -seen.Distance), Vector3.new(0, seen.LookY, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end

renderers.LockerPanel = function()
	if Wardrobe and Wardrobe.Owns() then
		Wardrobe.Render()
		refreshOffer()
		return
	end
	local panel = panelOf("LockerPanel")
	local v = view()
	local grid = panel and panel:FindFirstChild("ItemGrid", true)
	if not panel or not v or not grid then
		return
	end
	fadeOldCards(grid, "ItemCard_")
	for i, tabRow in META.LockerTabs do
		local slot = tabRow.Tab
		local tab = panel:FindFirstChild(slot .. "Tab", true)
		if tab and tab:IsA("GuiObject") then
			UIKit.SetButtonState(tab, if slot == lockerSlot then "Normal" else "Owned")
			if tab:GetAttribute("Wired") ~= true then
				tab:SetAttribute("Wired", true)
				onActivated(tab, function()
					local changed = lockerSlot ~= slot
					lockerSlot = slot
					sound("UiTab")
					renderTab("LockerPanel", changed)
				end)
			end
			tab.LayoutOrder = i
		end
	end
	UIKit.SelectTab(
		panel:FindFirstChild("Tabs", true),
		panel:FindFirstChild(lockerSlot .. "Tab", true)
	)
	renderHeadSections(panel, grid)
	local shown = lockerShownSlot()
	clearGrid(grid, "ItemCard_")
	local equippedId = v.Equipped[shown]
	local defaultId = (META.Character.DefaultLook :: any)[shown]
	local order = 0
	for _, row in META.Cosmetics.List do
		-- A product-only row stays out of the Locker until the player owns it.
		if row.Slot == shown and (not row.ProductOnly or v.Owned.Cosmetics[row.Id] == true) then
			local card = cloneTemplate("ItemCard")
			if card and card:IsA("GuiButton") then
				order += 1
				local free = row.Free == true
				local owned = free or v.Owned.Cosmetics[row.Id] == true
				local equipped = equippedId == row.Id
					or ((equippedId == nil or equippedId == "") and defaultId == row.Id)
				card.Name = "ItemCard_" .. row.Id
				card.LayoutOrder = (if owned then 0 else 100) + order
				setIcon(find(card, "Icon"), "Cos_" .. row.Id)
				setVisible(find(card, "Icon.Lock"), not owned)
				setText(card:FindFirstChild("ItemName"), row.Name)
				local rarity = card:FindFirstChild("Rarity")
				setText(rarity, if free then META.FreeRarityText else row.Rarity)
				UIKit.SetTextGradient(rarity, row.Rarity)
				setText(
					card:FindFirstChild("State"),
					if equipped
						then "Equipped"
						elseif owned then "Tap to wear"
						else sourceText(row.Id)
				)
				local border = card:FindFirstChild("Border")
				if border and border:IsA("UIStroke") then
					border.Color = if equipped
						then Theme.Colors.SelectedSlot
						else Theme.Colors.Border
					-- A Frame's card wears that Frame, as a board row or a feed line would.
					if Theme.Voxel3D.Enabled and shown == "Frame" then
						border.Color = row.Color
						border.Thickness = Theme.Voxel3D.FrameStroke.Thickness
					end
				end
				local id = row.Id
				card.Activated:Connect(function()
					-- A worn free look stays on: "" only means the default look.
					if owned and not (free and equipped) then
						Net.Get("Locker_Equip"):FireServer(shown, if equipped then false else id)
					end
				end)
				card.Parent = grid
			end
		end
	end
	setText(
		find(panel, "Body.Footer.Hint") or panel:FindFirstChild("Hint", true),
		META.LockerHints[shown] or ""
	)
	setText(panel:FindFirstChild("AccountLevel", true), "Account LV " .. tostring(v.Level))
	renderSeenByOthers(panel)
end

local function shopPreviewOn(): boolean
	return Config.IsStudio and player:GetAttribute("ShopPreview") == true
end

-- An optional offer's price: the PreviewRobux row in a Studio ShopPreview, live when on sale, else
-- nil, which keeps it hidden. The preview comes first, and its buttons prompt nothing.
local function offerRobux(row: { [string]: any }, id: number?, infoType: Enum.InfoType): number?
	if shopPreviewOn() then
		return row.PreviewRobux
	end
	if id and META.Products.IsOnSale(row) then
		return robuxPrice(id, infoType)
	end
	return nil
end

local function renderOffer(card: Instance, row: { [string]: any }, robux: number, owned: boolean)
	setText(card:FindFirstChild("Title"), row.Name)
	setText(card:FindFirstChild("Description"), row.Desc)
	local button = card:FindFirstChild("BuyButton")
	if owned then
		setPlainButton(button, "OWNED", "Owned")
	else
		UIKit.SetPrice(button, fmt(robux), Theme.CurrencyIcons.Robux)
		UIKit.SetButtonState(button, "Normal")
	end
end

local function renderOffers(panel: Instance, v: { [string]: any })
	local starter = META.Products.Packs.Starter
	local starterRow = panel:FindFirstChild("StarterPackRow", true)
	local starterHidden = player:GetAttribute(STARTER_ATTRIBUTE) == true and not shopPreviewOn()
	local starterRobux = if starterHidden
		then nil
		else offerRobux(starter, starter.ProductId, Enum.InfoType.Product)
	setVisible(starterRow, starterRobux ~= nil)
	if starterRow and starterRobux then
		renderOffer(starterRow, starter, starterRobux, false)
	end
	-- Passes can reach Gold, and Gold buys random items, so they hide where those are restricted.
	local restricted = not shopPreviewOn()
		and (player:GetAttribute("PaidRandomAllowed") == false or v.PaidRandomAllowed == false)
	local anyPass = false
	for _, key in META.Products.PassOrder do
		local pass = META.Products.Passes[key]
		local card = panel:FindFirstChild("PassCard_" .. key, true)
		local robux = offerRobux(pass, pass.PassId, Enum.InfoType.GamePass)
		local shown = robux ~= nil and not restricted
		setVisible(card, shown)
		if card and robux and shown then
			anyPass = true
			local owned = not shopPreviewOn() and player:GetAttribute(PASS_PREFIX .. key) == true
			renderOffer(card, pass, robux, owned)
			UIKit.SetIcon(card:FindFirstChild("Icon"), pass.IconKey)
		end
	end
	setVisible(panel:FindFirstChild("PassesTitle", true), anyPass)
	setVisible(panel:FindFirstChild("PassRow", true), anyPass)
end

-- ─── Class Kits (K2) ───────────────────────────────────────────────────────
-- reports/v1/roblox-architect-class-kits.md section 8 and amendments A1-A4. One reading of a Kit or the Champion Bundle
-- for this player serves the Shop cards, the Classes button and the offer sheet. Whether it shows is
-- Shared.ClassKits.OfferAvailable (A1/A2); the server's refusals stay the truth for any purchase.

type KitView = {
	Preview: boolean, -- a Studio ShopPreview: shown unowned and inert
	Owned: boolean,
	Shows: boolean, -- on offer to this player, owned, or previewed
	OnSale: boolean, -- a Kit's Gem path, or the bundle with its live price: its button may buy
	Robux: number?, -- the bundle's live price (PreviewRobux in a preview), nil until it loads
	Price: number, -- a Kit's GemPrice
	ClassLine: string,
	Blocked: boolean, -- NeedsClass not owned: the Gems button is disabled and fires nothing
	Short: number, -- Gems a Kit still needs, 0 while the wallet covers it
}
type OfferChip = { Icon: string, Label: string, State: string }

-- Studio only: KitHarness's DevKitSale turns a Kit's Gem path on for this player, as ClassKitService reads it, and
-- its DevBundleSale the Champion Bundle's Robux prompt, as StoreService.OnSale reads it.
local function kitFlags(): ClassKits.Flags
	return {
		DevSale = Config.IsStudio and player:GetAttribute(KITS.DevSaleAttribute) == true,
		DevBundleSale = Config.IsStudio
			and player:GetAttribute(KITS.DevBundleSaleAttribute) == true,
	}
end

-- The bundle's Robux prompt is on sale to this player: its row, or in Studio only DevBundleSale with a real ProductId
-- (StoreService.OnSale's rule; the server decides).
local function bundleOnSale(pack: any): boolean
	return META.Products.IsOnSale(pack)
		or (
			kitFlags().DevBundleSale == true
			and type(pack.ProductId) == "number"
			and pack.ProductId > 0
		)
end

local function className(classId: string?): string
	local row = if classId then META.Classes.Rows[classId] else nil
	return if row then row.Name elseif classId then classId else ""
end

-- A card's ClassLine, Chip3 and the Blocked notice: "You own the Knight", "Includes the Knight class", "Needs the Tank
-- class first", or nothing for the Brawler, who is free for everyone. The OfferLine reads it once the class is owned.
local function kitClassLine(pack: any, v: { [string]: any }): string
	local needs = pack.NeedsClass
	if type(needs) == "string" then
		local copy = if v.Owned.Classes[needs] == true
			then KIT_COPY.OwnsClass
			else KIT_COPY.NeedsClass
		return string.format(copy, className(needs))
	end
	local classId = if type(pack.OwnsClasses) == "table" then pack.OwnsClasses[1] else nil
	if type(classId) ~= "string" then
		return ""
	end
	local copy = if v.Owned.Classes[classId] == true
		then KIT_COPY.OwnsClass
		else KIT_COPY.IncludesClass
	return string.format(copy, className(classId))
end

-- A Kit sheet's OfferLine (A5 item A): while the Kit would add a class the player lacks, "Same stats as earning the
-- Knight", since the class is the one they can earn; otherwise the card's ClassLine.
local function kitOfferLine(pack: any, v: { [string]: any }): string
	local classId = if type(pack.OwnsClasses) == "table" then pack.OwnsClasses[1] else nil
	if
		pack.Kind == KITS.Kind
		and type(classId) == "string"
		and v.Owned.Classes[classId] ~= true
	then
		return string.format(KIT_COPY.HonestUnlock, className(classId))
	end
	return kitClassLine(pack, v)
end

-- A pack's first item in a slot: a Kit's outfit and title, the bundle's hat and cape.
local function packItem(pack: any, slot: string): any
	for _, id in pack.Owns or {} do
		local row = META.Cosmetics.Rows[id]
		if row and row.Slot == slot then
			return row
		end
	end
	return nil
end

local function kitContents(pack: any): string
	local outfit = packItem(pack, OUTFIT_SLOT)
	local title = packItem(pack, TITLE_SLOT)
	return string.format(
		KIT_COPY.Contents,
		if outfit then outfit.Name else "",
		if title then title.Name else ""
	)
end

local function kitView(pack: any, v: { [string]: any }): KitView
	local preview = shopPreviewOn()
	local isKit = pack.Kind == KITS.Kind
	local owned = not preview
		and type(pack.OwnedFlag) == "string"
		and v.Owned.Cosmetics[pack.OwnedFlag] == true
	local onOffer = ClassKits.OfferAvailable(pack.Key, v, kitFlags())
	local robux = if isKit
		then nil
		elseif preview then pack.PreviewRobux
		elseif bundleOnSale(pack) then robuxPrice(pack.ProductId, Enum.InfoType.Product)
		else nil
	if robux and robux <= 0 then
		robux = nil -- never a price of 0
	end
	local gemPrice = if isKit and type(pack.GemPrice) == "number" then pack.GemPrice else 0
	local wallet = if type(v.Gems) == "number" then v.Gems else 0
	local onSale = if isKit then preview or onOffer else (preview or onOffer) and robux ~= nil
	return {
		Preview = preview,
		Owned = owned,
		Shows = owned or onSale,
		OnSale = onSale,
		Robux = robux,
		Price = gemPrice,
		ClassLine = if isKit then kitClassLine(pack, v) else "",
		Blocked = isKit
			and type(pack.NeedsClass) == "string"
			and v.Owned.Classes[pack.NeedsClass] ~= true,
		Short = if isKit then math.max(0, gemPrice - wallet) else 0,
	}
end

-- A Kit's Gems button on its card and on the sheet: OWNED, or "220 Gems" disabled (class first), short or affordable.
-- Short still fires, so the server answers funds with what is missing.
local function setKitBuy(button: Instance?, kv: KitView)
	if kv.Owned then
		setPlainButton(button, KIT_COPY.Owned, "Owned")
		return
	end
	local state = if kv.Blocked
		then "Disabled"
		elseif kv.Short > 0 then "Short"
		else Theme.AffordableStates.Gems
	setPlainButton(button, string.format(KIT_COPY.GemPrice, kv.Price), state)
end

-- The Champion Bundle row, under the Starter Pack: on offer (A2) with its live price, and an owned one hides.
local function renderChampion(panel: Instance, v: { [string]: any })
	local pack = META.Products.Packs[BUNDLE_KEY]
	local row = panel:FindFirstChild(CHAMPION_ROW, true)
	if not pack or not row then
		return
	end
	local kv = kitView(pack, v)
	local robux = kv.Robux
	local shown = kv.OnSale and not kv.Owned and robux ~= nil
	setVisible(row, shown)
	if shown and robux then
		renderOffer(row, pack, robux, false)
	end
end

-- The Class Kits section: a card per Kit on offer or owned; the section hides when no card shows.
local function renderClassKits(panel: Instance, v: { [string]: any })
	local grid = panel:FindFirstChild("KitGrid", true)
	if not grid then
		return
	end
	local shownCards = 0
	for _, key in META.Products.ClassKitOrder do
		local pack = META.Products.Packs[key]
		local card = grid:FindFirstChild(KIT_CARD_PREFIX .. tostring(pack.ClassId))
		if card then
			local kv = kitView(pack, v)
			setVisible(card, kv.Shows)
			if kv.Shows then
				shownCards += 1
				setText(card:FindFirstChild("Title"), pack.Name)
				setText(card:FindFirstChild("Contents"), kitContents(pack))
				setText(card:FindFirstChild("ClassLine"), kv.ClassLine)
				setPlainButton(card:FindFirstChild("TryButton"), KIT_COPY.TryOn, "Normal")
				setKitBuy(card:FindFirstChild("GemButton"), kv)
			end
		end
	end
	local title = panel:FindFirstChild("KitsTitle", true)
	setText(title, KIT_COPY.SectionTitle)
	setVisible(title, shownCards > 0)
	setVisible(grid, shownCards > 0)
end

-- A class card's Kit button: "Kit" opens the sheet, "KIT OWNED" is inert, hidden while the Kit is not on offer. The
-- class's own Gold, Gems or Level button stays where it is, so earning it stays first. The Kit button takes the
-- start-item chips' place beside it and they move up under the portrait; the Perk keeps its width.
renderClassKit = function(card: Instance, classId: string, v: { [string]: any })
	local pack = META.Products.ClassKitByClass[classId]
	local button = card:FindFirstChild("ClassKitButton")
	local kv = if pack then kitView(pack, v) else nil
	local shown = kv ~= nil and kv.Shows
	setVisible(button, shown)
	if kv and shown then
		if kv.Owned then
			setPlainButton(button, KIT_COPY.KitOwned, "Owned")
		else
			setPlainButton(button, KIT_COPY.KitButton, "Normal")
		end
	end
	local startItems = card:FindFirstChild("Kit")
	if startItems and startItems:IsA("GuiObject") then
		local base = startItemsBase[startItems]
			or { Position = startItems.Position, Size = startItems.Size }
		startItemsBase[startItems] = base
		local place = if shown then KIT_THEME.StartItemsWithKit else base
		startItems.Position = place.Position
		startItems.Size = place.Size
	end
end

-- Scrolls the open Shop to one of its rows (a Kit card, the bundle, the Gem packs). An opening panel's UIScale is in the
-- on-screen gap, and the canvas is not scaled.
local function scrollShopTo(name: string)
	local panel = panelOf(ROOM_PANELS.Shop)
	local scroll = panel and panel:FindFirstChild("Scroll", true)
	local target = scroll and scroll:FindFirstChild(name, true)
	if
		not scroll
		or not scroll:IsA("ScrollingFrame")
		or not target
		or not target:IsA("GuiObject")
	then
		return
	end
	local scale = 1
	local at: Instance? = scroll
	while at and not at:IsA("LayerCollector") do
		local uiScale = at:FindFirstChildOfClass("UIScale")
		if uiScale and uiScale.Scale > 0 then
			scale *= uiScale.Scale
		end
		at = at.Parent
	end
	local gap = (target.AbsolutePosition.Y - scroll.AbsolutePosition.Y) / scale
	scroll.CanvasPosition = Vector2.new(0, math.max(0, scroll.CanvasPosition.Y + gap))
end

local function openShopAt(name: string)
	openPanelNamed(ROOM_PANELS.Shop)
	if openPanel == ROOM_PANELS.Shop then
		task.defer(scrollShopTo, name)
	end
end

-- (g) Every way to the offer sheet (Try on, a class card's Kit button, the sheet coming back after Get Gems): the dressing
-- room opens onto the item with the sheet up (Wardrobe.OpenOnto); without the room, the Shop at that card. from: the
-- panel the room's Close goes back to ("Shop" | "Classes" | "Locker"); nil reads the open panel.
local function openOffer(source: string, key: string, from: string?)
	local pack = ClassKits.Pack(key)
	if not pack then
		return
	end
	-- A sheet the player asks for now replaces any Get Gems return still waiting for the Shop to close.
	pendingReopen = nil
	local origin = from or OFFER_FROM[openPanel or ""] or OFFER_FROM[ROOM_PANELS.Locker]
	if Wardrobe and Wardrobe.On() and Wardrobe.OpenOnto(source, key, origin) then
		return
	end
	openShopAt(
		if pack.Kind == KITS.Kind then KIT_CARD_PREFIX .. tostring(pack.ClassId) else CHAMPION_ROW
	)
end

-- A Kit's one buy, from its card or the sheet: the key only, and the server validates, charges and grants
-- (ClassKitService). An owned, previewed or off-sale Kit fires nothing, and one whose class must come first says so.
local function buyKit(key: string)
	local pack = ClassKits.Pack(key)
	local v = view()
	if not pack or pack.Kind ~= KITS.Kind or not v then
		return
	end
	local kv = kitView(pack, v)
	if kv.Preview or kv.Owned or not kv.OnSale then
		return
	end
	if kv.Blocked then
		sound("Deny")
		notice(kv.ClassLine, nil)
		return
	end
	Net.Get("ClassKit_Buy"):FireServer(key)
end

-- The Champion Bundle's prompt, from its row or the sheet. Prompt only; the server grants it in ProcessReceipt.
local function promptBundle()
	local pack = META.Products.Packs[BUNDLE_KEY]
	local v = view()
	if not pack or not v then
		return
	end
	local kv = kitView(pack, v)
	if kv.Preview or kv.Owned or not kv.OnSale or not bundleOnSale(pack) then
		return
	end
	Net.Get("Store_PromptProduct"):FireServer(BUNDLE_KEY)
end

-- A class card's Kit button: the sheet for that class's Kit, back to the Classes hall on Close.
local function pressClassKit(classId: string)
	local pack = META.Products.ClassKitByClass[classId]
	local v = view()
	if not pack or not v then
		return
	end
	local kv = kitView(pack, v)
	if kv.Shows and not kv.Owned then
		openOffer(OFFER_SOURCES.Kit, pack.Key, OFFER_FROM[ROOM_PANELS.Classes])
	end
end

-- (h) The sheet's chips: a Kit's outfit, its title and its class line; the bundle's Gems, hat and cape. An item the
-- player owns reads Owned before any purchase. Chip4 waits for later content (item skins, the class effect).
local function offerChips(pack: any, v: { [string]: any }, kv: KitView): { OfferChip }
	local ownedText = META.Wardrobe.Copy.Owned
	local chips: { OfferChip } = {}
	local function item(row: any, format: string?)
		if row then
			table.insert(chips, {
				Icon = "Cos_" .. row.Id,
				Label = if format then string.format(format, row.Name) else row.Name,
				State = if v.Owned.Cosmetics[row.Id] == true then ownedText else row.Rarity,
			})
		end
	end
	if pack.Kind == KITS.Kind then
		item(packItem(pack, OUTFIT_SLOT), nil)
		item(packItem(pack, TITLE_SLOT), KIT_COPY.TitleChip)
		local classId = pack.NeedsClass
			or (if type(pack.OwnsClasses) == "table" then pack.OwnsClasses[1] else nil)
		if kv.ClassLine ~= "" and type(classId) == "string" then
			table.insert(chips, {
				Icon = "Class_" .. classId,
				Label = kv.ClassLine,
				State = if v.Owned.Classes[classId] == true then ownedText else "",
			})
		end
	else
		table.insert(chips, {
			Icon = Theme.CurrencyIcons.Gems,
			Label = string.format(KIT_COPY.GemPrice, pack.Gems),
			State = "",
		})
		item(packItem(pack, HEAD_SLOT), nil)
		item(packItem(pack, CAPE_SLOT), nil)
	end
	return chips
end

-- The grant landing: Profile_Sync says the Kit or the bundle is owned, so its chips and buttons read Owned, the Wear
-- sound plays, and after Theme.Wardrobe.Times.OfferReturn the sheet goes back to the list at that card.
local function landOffer(shown: OfferShown)
	shown.Landing = true
	for _, key in Theme.Wardrobe.Sounds.Wear do
		sound(key)
	end
	task.delay(Theme.Wardrobe.Times.OfferReturn, function()
		if offerShown == shown and Wardrobe then
			Wardrobe.HideOffer()
		end
	end)
end

refreshOffer = function()
	local shown = offerShown
	local v = view()
	local pack = if shown then ClassKits.Pack(shown.Key) else nil
	if not shown or not v or not pack then
		return
	end
	local sheet = shown.Sheet
	local kv = kitView(pack, v)
	local isKit = pack.Kind == KITS.Kind
	setText(sheet:FindFirstChild("OfferName"), pack.Name)
	setText(
		sheet:FindFirstChild("OfferLine"),
		if isKit then kitOfferLine(pack, v) else pack.Desc or ""
	)
	local chips = offerChips(pack, v, kv)
	for index = 1, OFFER_CHIPS do
		local chip = find(sheet, "Chips.Chip" .. index)
		local row = chips[index]
		setVisible(chip, row ~= nil)
		if chip and row then
			setIcon(chip:FindFirstChild("Icon"), row.Icon)
			setText(chip:FindFirstChild("Label"), row.Label)
			setText(chip:FindFirstChild("State"), row.State)
		end
	end
	-- A4: a Kit sheet's one button is Gems; the bundle's is Robux, its live price only (hidden until it loads).
	local gemButton = find(sheet, "PriceRow.GemButton")
	local robuxButton = find(sheet, "PriceRow.RobuxButton")
	setVisible(gemButton, isKit)
	if isKit then
		setKitBuy(gemButton, kv)
	end
	local robux = kv.Robux
	setVisible(robuxButton, not isKit and (kv.Owned or robux ~= nil))
	if not isKit and kv.Owned then
		setPlainButton(robuxButton, KIT_COPY.Owned, "Owned")
	elseif not isKit and robux then
		setPlainButton(robuxButton, string.format(META.Products.PriceFormat, robux), "Normal")
	end
	-- The one secondary link: the class first ("Tank class ›"), or Gems when short ("Get Gems").
	local altLink = find(sheet, "PriceRow.AltLink")
	local alt = if not isKit
			or kv.Owned
			or kv.Preview
		then nil
		elseif kv.Blocked then string.format(KIT_COPY.ClassLink, className(pack.NeedsClass))
		elseif kv.Short > 0 then KIT_COPY.GetGems
		else nil
	setVisible(altLink, alt ~= nil)
	setText(altLink, alt or "")
	if kv.Owned and not shown.OwnedAtFill and not shown.Landing then
		landOffer(shown)
	end
end

-- The offer hook's Fill (Wardrobe.ShowOffer calls it with the sheet already up and its attributes set).
local function fillOffer(sheet: Frame, source: string, key: string)
	local pack = ClassKits.Pack(key)
	local v = view()
	local from = sheet:GetAttribute(Theme.Wardrobe.Attributes.OpenedFrom)
	offerShown = {
		Sheet = sheet,
		Source = source,
		Key = key,
		From = if type(from) == "string" and from ~= ""
			then from
			else OFFER_FROM[ROOM_PANELS.Locker],
		OwnedAtFill = pack ~= nil and v ~= nil and kitView(pack, v).Owned,
		Landing = false,
	}
	refreshOffer()
end

local function clearOffer(_sheet: Frame)
	offerShown = nil
end

-- The sheet's link. "Tank class ›" leaves through the wipe for the Classes hall. "Get Gems" leaves for the Shop's Gem
-- packs, and the sheet comes back when a pack lands or the Shop closes. Nothing is bought by itself.
local function pressAltLink()
	local shown = offerShown
	local v = view()
	local pack = if shown then ClassKits.Pack(shown.Key) else nil
	if not shown or not v or not pack or not Wardrobe then
		return
	end
	local kv = kitView(pack, v)
	if pack.Kind ~= KITS.Kind or kv.Owned or kv.Preview then
		return
	end
	if kv.Blocked then
		Wardrobe.LeaveTo(ROOM_PANELS.Classes, nil)
	elseif kv.Short > 0 then
		pendingReopen = {
			Source = shown.Source,
			Key = shown.Key,
			From = shown.From,
			Gems = if type(v.Gems) == "number" then v.Gems else 0,
		}
		Wardrobe.Close("source", function()
			openShopAt(GEMS_TITLE)
		end)
	end
end

-- Get Gems' way back: the same Kit's sheet with its try-on, once (a match, a reveal or a queue at the portal end it).
reopenOffer = function()
	local pending = pendingReopen
	pendingReopen = nil
	if not pending or player:GetAttribute("Mode") ~= nil or cutsceneHidden or revealOpen then
		return
	end
	if lastLobby and lastLobby.MyQueue then
		return
	end
	reopenAt = os.clock()
	task.defer(openOffer, pending.Source, pending.Key, pending.From)
end

-- A Gem pack's grant lands while the Shop is open after Get Gems.
local function reopenOnGems()
	local pending = pendingReopen
	local v = view()
	if
		pending
		and v
		and openPanel == ROOM_PANELS.Shop
		and type(v.Gems) == "number"
		and v.Gems > pending.Gems
	then
		reopenOffer()
	end
end

-- KitGrid's cells and its cards' phone places follow the viewport (Theme.ClassKits.Grid, Theme.Phone.ShopPanel).
-- PH-2b: so do the Chests odds' columns (Theme.Phone.CratesPanel); a Theme without the rows changes nothing there.
local function setKitPhone(isPhone: boolean)
	local shop = panelOf(ROOM_PANELS.Shop)
	local grid = shop and shop:FindFirstChild("KitGrid", true)
	local layout = grid and grid:FindFirstChildOfClass("UIGridLayout")
	local cells = if isPhone then KIT_THEME.Grid.Phone else KIT_THEME.Grid.Desk
	if layout then
		layout.CellSize = cells.CellSize
		local ratio = layout:FindFirstChildOfClass("UIAspectRatioConstraint")
		if ratio then
			ratio.AspectRatio = cells.Ratio
		end
	end
	if shop then
		if isPhone then
			UIKit.ApplyPhoneRows(shop, Theme.Phone.ShopPanel)
		else
			UIKit.RestorePhoneRows(shop)
		end
	end
	local crates = panelOf(ROOM_PANELS.Crates)
	local cratesRows = (Theme.Phone :: any).CratesPanel
	if crates and type(cratesRows) == "table" then
		if isPhone then
			UIKit.ApplyPhoneRows(crates, cratesRows)
		elseif UIKit.PhoneApplied(crates) then
			UIKit.RestorePhoneRows(crates) -- only what a phone set: a desktop that never was one writes nothing
		end
	end
end

-- Once, from MetaUI.Init: the grid's phone rows, then the sheet's buttons and the offer hook (with the room only).
local function initClassKits(root: Instance)
	UIKit.WatchPhone(setKitPhone)
	local room = Wardrobe
	local sheet = find(root, ROOM_PANELS.Locker .. ".WardrobeOffer")
	if not room or not sheet then
		return
	end
	onActivated(find(sheet, "PriceRow.GemButton"), function()
		local shown = offerShown
		if shown and shown.Source == OFFER_SOURCES.Kit then
			buyKit(shown.Key)
		end
	end)
	onActivated(find(sheet, "PriceRow.RobuxButton"), function()
		local shown = offerShown
		if shown and shown.Source == OFFER_SOURCES.Bundle then
			promptBundle()
		end
	end)
	onActivated(find(sheet, "PriceRow.AltLink"), pressAltLink)
	room.SetOfferHook({ Fill = fillOffer, Clear = clearOffer })
end

renderers.ShopPanel = function()
	local panel = panelOf("ShopPanel")
	local v = view()
	if not panel or not v then
		return
	end
	renderOffers(panel, v)
	renderChampion(panel, v)
	renderClassKits(panel, v)
	local store = v.Store
	local feat = panel:FindFirstChild("FeaturedCard", true)
	if feat and store then
		local offerId = store.FeaturedOfferId
		local offer = nil
		for _, o in META.Store.Rotation do
			if o.OfferId == offerId then
				offer = o
			end
		end
		local row = META.Cosmetics.Rows[offerId]
		if row and offer then
			UIKit.SetIcon(feat:FindFirstChild("Icon"), "Cos_" .. offerId)
			setText(feat:FindFirstChild("ItemName"), row.Name)
			local rarity = feat:FindFirstChild("Rarity")
			setText(rarity, row.Rarity)
			UIKit.SetTextGradient(rarity, row.Rarity)
			setText(feat:FindFirstChild("Slot"), row.Slot)
			local days = math.max(0, math.ceil((store.EndsAt - os.time()) / 86400))
			setText(feat:FindFirstChild("EndsIn"), string.format("New item in %dd", days))
			local owned = v.Owned.Cosmetics[offerId] == true
			local button = feat:FindFirstChild("BuyButton")
			if owned then
				UIKit.SetPrice(button, "OWNED", "")
			else
				UIKit.SetPrice(button, fmt(offer.Price), Theme.CurrencyIcons[offer.Currency])
			end
			UIKit.SetButtonState(
				button,
				if owned then "Owned" else priceState(offer.Currency, offer.Price)
			)
		end
	end
	for _, key in META.Products.Order do
		local pack = META.Products.Packs[key]
		local card = panel:FindFirstChild("PackCard_" .. key, true)
		if card then
			UIKit.SetIcon(card:FindFirstChild("Icon"), "Pack_" .. key)
			setText(
				card:FindFirstChild("Amount"),
				string.format(META.Products.AmountFormat, pack.Name, fmt(pack.Gems))
			)
			local productId = pack.ProductId
			local live = pack.Enabled and productId ~= nil
			local robux = if live and productId
				then robuxPrice(productId, Enum.InfoType.Product)
				else nil
			local button = card:FindFirstChild("BuyButton")
			if robux then
				UIKit.SetPrice(button, fmt(robux), Theme.CurrencyIcons.Robux)
			else
				UIKit.SetPrice(button, if live then "Buy" else "Coming soon", "")
			end
			UIKit.SetButtonState(button, if live then "Normal" else "Short")
		end
	end
end

-- ─── Slice 12: the every-item sheet and the Workshop ──────────────────────

-- A chest's refunds as one range: "40-400g", "10-250 Gems".
local function refundRange(crate: any): string
	local low, high = math.huge, 0
	for _, amount in crate.Refund do
		low, high = math.min(low, amount), math.max(high, amount)
	end
	return fmt(low) .. "-" .. price(crate.Currency, high)
end

local function chanceText(chance: number): string
	if Config.IsStudio and sheetBreaks.OneDecimal then
		return string.format("%.1f%%", chance) -- C135 Sheet's control: the old one-decimal reading
	end
	return string.format(PERCENT, chance)
end

-- What the Workshop asks of this player for an item, or nil: this week's featured row at its Store price
-- (StoreService takes the featured path first), else LootRules.WorkshopOffer as the server reads it.
local function workshopPrice(id: string, v: { [string]: any }): { Currency: string, Price: number }?
	local row = META.Cosmetics.Rows[id]
	if not row then
		return nil
	end
	local store = v.Store
	if store and store.FeaturedOfferId == id then
		for _, o in META.Store.Rotation do
			if o.OfferId == id then
				return { Currency = o.Currency, Price = o.Price }
			end
		end
	end
	local offer = LootRules.WorkshopOffer(row, false, serverNow())
	return if offer then { Currency = offer.Currency, Price = offer.Price } else nil
end

-- A Workshop row's Buy: the id only, and only for a known-restricted player (never the Studio view). The server finds
-- the offer, checks the policy, ownership and funds, and grants it (StoreService); a refusal shows its notice.
local function buyWorkshop(id: string)
	if Config.IsStudio and workshopView then
		return
	end
	if not sheetOn() or player:GetAttribute(POLICY_ATTRIBUTE) ~= false then
		return
	end
	Net.Get("Store_Buy"):FireServer(id)
end

-- The open chest's rows: built once for each chest and mode (LootRules.Table: rarity order, then list order), then
-- every render sets what can change (owned, the price and its state).
local function renderSheet(panel: Instance, v: { [string]: any })
	local crateId = sheetCrate
	local crate = if crateId then META.Crates.Rows[crateId] else nil
	local sheet = panel:FindFirstChild(SHEET_NAME)
	local list = if sheet then sheet:FindFirstChild("List") else nil
	if not crateId or not crate or not sheet or not list or not sheetOn() then
		return
	end
	local workshop = workshopMode()
	setText(
		sheet:FindFirstChild("Title"),
		string.format(
			if workshop then CRATE_COPY.WorkshopTitle else CRATE_COPY.SheetTitle,
			crate.Name
		)
	)
	setText(
		sheet:FindFirstChild("PityLine"),
		string.format(CRATE_COPY.SheetPity, crate.PityMinRarity, crate.PityAt, refundRange(crate))
	)
	setText(
		sheet:FindFirstChild("Note"),
		if workshop then CRATE_COPY.WorkshopNote else CRATE_COPY.SheetNote
	)
	local chances = LootRules.Table(crateId)
	local built = crateId .. (if workshop then ":Workshop" else ":Chances")
	local rebuilt = sheetBuilt ~= built
	if rebuilt then
		sheetBuilt = built
		clearGrid(list, ODDS_ROW_PREFIX)
		for index, entry in chances do
			local card = cloneTemplate(ODDS_ROW)
			if card and card:IsA("GuiObject") then
				local id = entry.Id
				card.Name = ODDS_ROW_PREFIX .. id
				card.LayoutOrder = index
				setIcon(card:FindFirstChild("Icon"), "Cos_" .. id)
				setText(card:FindFirstChild("ItemName"), itemName(id))
				local rarity = card:FindFirstChild("Rarity")
				setText(rarity, entry.Rarity)
				UIKit.SetTextGradient(rarity, entry.Rarity)
				setText(card:FindFirstChild("Chance"), chanceText(entry.Chance))
				onActivated(card:FindFirstChild("BuyButton"), function()
					buyWorkshop(id)
				end)
				card.Parent = list
			end
		end
	end
	-- An owned mark would give a roll away, so the rows wait for the reveal's end as the card's pity line does.
	if WalletDisplay.IsHeld() and not rebuilt then
		return
	end
	for _, entry in chances do
		local card = list:FindFirstChild(ODDS_ROW_PREFIX .. entry.Id)
		if card then
			local owned = v.Owned.Cosmetics[entry.Id] == true
			local ownedMark = card:FindFirstChild("Owned")
			setText(ownedMark, CRATE_COPY.Owned)
			setVisible(ownedMark, owned)
			setVisible(card:FindFirstChild("Chance"), not workshop)
			local offer = if workshop and not owned then workshopPrice(entry.Id, v) else nil
			local buy = card:FindFirstChild("BuyButton")
			setVisible(buy, offer ~= nil)
			if offer then
				setText(
					buy,
					string.format(CRATE_COPY.WorkshopButton, price(offer.Currency, offer.Price))
				)
				UIKit.SetButtonState(buy, priceState(offer.Currency, offer.Price))
			end
		end
	end
end

-- A card's SeeItemsButton: that chest's sheet over the panel. False when it cannot show (sheet off, panel shut).
local function openItems(crateId: string): boolean
	local panel = panelOf("CratesPanel")
	local sheet = if panel then panel:FindFirstChild(SHEET_NAME) else nil
	local v = view()
	if not sheetOn() or not panel or not sheet or not v or openPanel ~= "CratesPanel" then
		return false
	end
	if not META.Crates.Rows[crateId] then
		return false
	end
	if sheetCrate ~= crateId then
		sheetBuilt = nil
	end
	sheetCrate = crateId
	local list = sheet:FindFirstChild("List")
	if Icon3D and list then
		Icon3D.BindGrid(list) -- a row's model mounts only while the row is in view
	end
	renderSheet(panel, v)
	setVisible(sheet, true)
	if list and list:IsA("ScrollingFrame") then
		list.CanvasPosition = Vector2.zero
	end
	sound("UiTab")
	return true
end

closeItems = function(quiet: boolean?)
	if not sheetCrate and not sheetBuilt then
		return
	end
	sheetCrate = nil
	sheetBuilt = nil
	local sheet = find(panels, "CratesPanel." .. SHEET_NAME)
	local list = if sheet then sheet:FindFirstChild("List") else nil
	if list then
		clearGrid(list, ODDS_ROW_PREFIX)
	end
	setVisible(sheet, false)
	if not quiet then
		sound("UiClose")
	end
end

renderers.CratesPanel = function()
	local panel = panelOf("CratesPanel")
	local v = view()
	if not panel or not v then
		return
	end
	-- Pity and affordability would give a roll away, so those two wait for the reveal's end. Odds,
	-- refunds and the regional block never wait.
	local held = WalletDisplay.IsHeld()
	local now = serverNow()
	local sheet = sheetOn()
	for _, crateId in META.Crates.Order do
		local crate = META.Crates.Rows[crateId]
		local card = panel:FindFirstChild("CrateCard_" .. crateId, true)
		if card then
			-- Slice 12: a chest outside its window (a seasonal one) shows no card.
			local open = LootRules.IsOpen(crate, now)
			if card:IsA("GuiObject") and card.Visible ~= open then
				card.Visible = open
			end
			local total = 0
			for _, w in crate.Odds do
				total += w
			end
			for _, rarity in META.RarityOrder do
				local chance = crate.Odds[rarity]
				local cell = find(card, "OddsTable.Row_" .. rarity .. ".Chance")
				local pct = if chance then chance / total * 100 else 0
				setText(
					cell,
					if chance
						then (if pct == math.floor(pct)
							then string.format("%d%%", pct)
							else string.format("%.1f%%", pct))
						else "not in this chest"
				)
			end
			if not held then
				local pity = LootRules.PityOf(v, crate) -- Slice 12: under its PityKey (seasonal chests share one)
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
			local low, high = math.huge, 0
			for _, amount in crate.Refund do
				low, high = math.min(low, amount), math.max(high, amount)
			end
			setText(
				card:FindFirstChild("RefundLine"),
				string.format("Duplicates refund %s-%s", fmt(low), price(crate.Currency, high))
			)
			if not held then
				setPriceButton(
					card:FindFirstChild("OpenButton"),
					"Open ",
					crate.Currency,
					crate.Price
				)
			end
			-- Slice 12: PaidRandom or PolicyBlocked, unless the policy says allowed (LootRules.Blocked, as CrateService).
			local blocked = LootRules.Blocked(crate, v.PaidRandomAllowed)
				or (Config.IsStudio and workshopView)
			setVisible(card:FindFirstChild("BlockedNote"), blocked)
			setVisible(card:FindFirstChild("OpenButton"), not blocked)
			setVisible(card:FindFirstChild(SEE_ITEMS), sheet)
			if sheet then
				setText(find(card, "OddsTable.Header"), CRATE_COPY.OddsHeaderMore)
			end
		end
	end
	if sheetCrate then
		renderSheet(panel, v)
	end
end

-- Slice 12: the server's rule (IndexService.Entries is LootRules.IndexEntries too), so the client lists what pays.
local function indexEntries(pageId: string): { string }
	return LootRules.IndexEntries(pageId)
end

-- Slice 12: a listed page with no saved tab (Kill Effect, Aura, Win Effect, a Season page) gets a copy of DropTrailTab,
-- with KitAssets on only; UIKit.BindTree's watch on the panels gives it its press and hover. Nil when there is none.
local function pageTab(panel: Instance, pageId: string): Instance?
	local tab = panel:FindFirstChild(pageId .. "Tab", true)
	if tab or not KitAssets.Enabled() then
		return tab
	end
	local source = panel:FindFirstChild(TAB_SOURCE, true)
	local page = META.Index.Pages[pageId]
	if not source or not source.Parent or not page then
		return nil
	end
	local copy = source:Clone()
	copy.Name = pageId .. "Tab"
	copy:SetAttribute("Wired", nil) -- the copy wires its own press below
	setText(copy:FindFirstChild("Label"), page.Name)
	copy.Parent = source.Parent
	return copy
end

renderers.IndexPanel = function()
	local panel = panelOf("IndexPanel")
	local v = view()
	local grid = panel and panel:FindFirstChild("IndexGrid", true)
	if not panel or not v or not grid then
		return
	end
	local function owns(id: string): boolean
		return v.Owned.Classes[id] == true or v.Owned.Cosmetics[id] == true
	end
	-- Slice 12: only listed pages show (LootRules.IndexListed: entries, and a Season page from its start).
	local now = serverNow()
	local listed: { [string]: boolean } = {}
	for _, pageId in META.Index.Order do
		listed[pageId] = LootRules.IndexListed(pageId, now)
	end
	if not listed[indexPage] then
		indexPage = META.Index.Order[1]
	end
	fadeOldCards(grid, "IndexCell_")
	for i, pageId in META.Index.Order do
		local entries = indexEntries(pageId)
		local found = 0
		for _, id in entries do
			if owns(id) then
				found += 1
			end
		end
		local tab = if listed[pageId]
			then pageTab(panel, pageId)
			else panel:FindFirstChild(pageId .. "Tab", true)
		if tab and tab:IsA("GuiObject") and not listed[pageId] then
			hiddenTabs[tab] = true
			tab.Visible = false
		elseif tab and tab:IsA("GuiObject") and hiddenTabs[tab] then
			hiddenTabs[tab] = nil
			tab.Visible = true
		end
		if tab and tab:IsA("GuiObject") and listed[pageId] then
			UIKit.SetButtonState(tab, if pageId == indexPage then "Normal" else "Owned")
			tab.LayoutOrder = i
			setText(tab:FindFirstChild("Count"), string.format("%d/%d", found, #entries))
			if tab:GetAttribute("Wired") ~= true then
				tab:SetAttribute("Wired", true)
				onActivated(tab, function()
					local changed = indexPage ~= pageId
					indexPage = pageId
					sound("UiTab")
					Net.Get("Index_MarkSeen"):FireServer(pageId)
					renderTab("IndexPanel", changed)
				end)
			end
		end
	end
	UIKit.SelectTab(
		panel:FindFirstChild("Pages", true),
		panel:FindFirstChild(indexPage .. "Tab", true)
	)
	local page = META.Index.Pages[indexPage]
	local entries = indexEntries(indexPage)
	local found = 0
	clearGrid(grid, "IndexCell_")
	for i, id in entries do
		local have = owns(id)
		if have then
			found += 1
		end
		local cell = cloneTemplate("IndexCell")
		if cell and cell:IsA("GuiObject") then
			cell.Name = "IndexCell_" .. id
			cell.LayoutOrder = i
			cell.BackgroundColor3 = if have
				then Theme.Colors.GradientBase
				else Theme.Colors.HeartEmpty
			local isClass = META.Classes.Rows[id] ~= nil
			local icon = cell:FindFirstChild("Icon")
			setIcon(icon, (if isClass then "Class_" else "Cos_") .. id)
			if icon and icon:IsA("ImageLabel") and not have then
				-- Missing entries show as a dark silhouette until found. A found one keeps the template's white, or the
				-- tint UIKit.SetIcon gave its card art (Slice 12, under the ATLAS_V7 = "" rollback).
				icon.ImageColor3 = UI.SilhouetteColor
			end
			setText(
				cell:FindFirstChild("ItemName"),
				if isClass then META.Classes.Rows[id].Name else itemName(id)
			)
			setText(
				cell:FindFirstChild("Where"),
				if have then "Found" elseif isClass then "Classes hall" else sourceText(id)
			)
			cell.Parent = grid
		end
	end
	setText(
		find(panel, "Body.Progress.Text"),
		string.format("%s: %d / %d found", page.Name, found, #entries)
	)
	setFill(find(panel, "Body.Progress.Bar"), if #entries > 0 then found / #entries else 0)
	local claimed = v.IndexClaimed[indexPage] or 0
	local nextTier: number? = nil
	for tier = claimed + 1, 2 do
		if page.Rewards[tier] then
			nextTier = tier
			break
		end
	end
	local reward = panel:FindFirstChild("PageReward", true)
	if nextTier then
		local need = Progression.IndexThreshold(#entries, nextTier)
		local r = page.Rewards[nextTier]
		local what = if r.Gems then string.format("+%d Gems", r.Gems) else itemName(r.Own or "")
		setText(find(reward, "Text"), string.format("Find %d of %d: %s", need, #entries, what))
		setVisible(find(reward, "ClaimButton"), found >= need)
		if reward then
			reward:SetAttribute("Tier", nextTier)
		end
	else
		-- Slice 12: every tier claimed on a page that has since grown reads honestly, not "Page complete".
		local claimedText = if CRATE_COPY and found < #entries
			then CRATE_COPY.RewardsClaimed
			else nil
		setText(find(reward, "Text"), claimedText or "Page complete")
		setVisible(find(reward, "ClaimButton"), false)
	end
end

local function renderAll()
	wallets()
	if openPanel then
		if refreshStaggers then
			renderMoving(openPanel, "open")
		else
			local render = renderers[openPanel]
			if render then
				render()
			end
		end
	end
end

-- Studio only (MetaUI._Test().HoldPrices and KitProbe's priceHeld control): while held every live price answers nil,
-- so a row that waits for its price hides; on release the cached price shows again.
local function holdPrices(on: boolean)
	assert(Config.IsStudio, "MetaUI's price hold is Studio only")
	pricesHeld = on
	renderAll()
	refreshOffer()
end

local function wirePanels(root: Instance)
	for _, name in STATION_PANELS do
		local panel = root:WaitForChild(name, UI.BindWaitSeconds)
		if not panel then
			warnOnce("HubPanels." .. name)
		else
			onActivated(find(panel, "TitleBar.CloseButton"), closePanels)
		end
	end
	onActivated(root:FindFirstChild("Scrim"), closePanels)
	local picker = root:FindFirstChild("ModePicker")
	if picker then
		for _, card in picker:GetDescendants() do
			local modeId = string.match(card.Name, "^ModeCard_(.+)$")
			if modeId and card:IsA("GuiButton") then
				card.Activated:Connect(function()
					local queueRemote = Net.Get("Queue_Request")
					if lastLobby and lastLobby.MyQueue == modeId then
						queueRemote:FireServer("Leave")
					else
						queueRemote:FireServer("Join", modeId)
					end
				end)
			end
		end
		onActivated(picker:FindFirstChild("LeaveQueueButton", true), function()
			Net.Get("Queue_Request"):FireServer("Leave")
		end)
	end
	local classes = root:FindFirstChild("ClassesPanel")
	for _, classId in META.Classes.Order do
		local card = classes and classes:FindFirstChild("ClassCard_" .. classId, true)
		onActivated(card and card:FindFirstChild("BuyButton"), function()
			local v = view()
			if v and v.Owned.Classes[classId] then
				Net.Get("Class_Equip"):FireServer(classId)
			else
				Net.Get("Class_Unlock"):FireServer(classId)
			end
		end)
	end
	local upgrades = root:FindFirstChild("UpgradesPanel")
	for _, upgradeId in META.Upgrades.Order do
		local card = upgrades and upgrades:FindFirstChild("UpgradeCard_" .. upgradeId, true)
		onActivated(card and card:FindFirstChild("BuyButton"), function()
			Net.Get("Upgrade_Buy"):FireServer(upgradeId)
		end)
	end
	local shop = root:FindFirstChild("ShopPanel")
	local feat = shop and shop:FindFirstChild("FeaturedCard", true)
	onActivated(feat and feat:FindFirstChild("BuyButton"), function()
		local v = view()
		if v and v.Store then
			Net.Get("Store_Buy"):FireServer(v.Store.FeaturedOfferId)
		end
	end)
	for _, key in META.Products.Order do
		local card = shop and shop:FindFirstChild("PackCard_" .. key, true)
		onActivated(card and card:FindFirstChild("BuyButton"), function()
			-- Prompt only; Gems are granted by the server's ProcessReceipt.
			Net.Get("Store_PromptProduct"):FireServer(key)
		end)
	end
	local starterRow = shop and shop:FindFirstChild("StarterPackRow", true)
	onActivated(starterRow and starterRow:FindFirstChild("BuyButton"), function()
		local starter = META.Products.Packs.Starter
		if
			not shopPreviewOn()
			and META.Products.IsOnSale(starter)
			and player:GetAttribute(STARTER_ATTRIBUTE) ~= true
		then
			-- Prompt only; the server grants it in ProcessReceipt.
			Net.Get("Store_PromptProduct"):FireServer("Starter")
		end
	end)
	for _, key in META.Products.PassOrder do
		local card = shop and shop:FindFirstChild("PassCard_" .. key, true)
		onActivated(card and card:FindFirstChild("BuyButton"), function()
			local pass = META.Products.Passes[key]
			if
				not shopPreviewOn()
				and META.Products.IsOnSale(pass)
				and player:GetAttribute(PASS_PREFIX .. key) ~= true
			then
				Net.Get("Store_PromptPass"):FireServer(key)
			end
		end)
	end
	local crates = root:FindFirstChild("CratesPanel")
	local lastOpenAt = -math.huge
	for _, crateId in META.Crates.Order do
		local card = crates and crates:FindFirstChild("CrateCard_" .. crateId, true)
		onActivated(card and card:FindFirstChild("OpenButton"), function()
			-- One Open at a time. Under lag a second tap would pay for a second crate, and inside the
			-- server's gap (shared by every crate) it would be dropped with no answer.
			local now = os.clock()
			if WalletDisplay.IsAwaitingOpen() or now - lastOpenAt < META.Remote.Gaps.Crate_Open then
				sound("Deny")
				return
			end
			lastOpenAt = now
			WalletDisplay.Freeze()
			Net.Get("Crate_Open"):FireServer(crateId)
		end)
		-- Slice 12: the odds table opens that chest's every-item sheet (shown only with KitAssets on).
		onActivated(card and card:FindFirstChild(SEE_ITEMS), function()
			openItems(crateId)
		end)
	end
	local itemsSheet = crates and crates:FindFirstChild(SHEET_NAME)
	onActivated(itemsSheet and itemsSheet:FindFirstChild("CloseButton"), function()
		closeItems(false)
	end)
	local index = root:FindFirstChild("IndexPanel")
	local reward = index and index:FindFirstChild("PageReward", true)
	onActivated(reward and reward:FindFirstChild("ClaimButton"), function()
		local tier = reward and reward:GetAttribute("Tier")
		if type(tier) == "number" then
			Net.Get("Index_Claim"):FireServer(indexPage, tier)
		end
	end)
	-- Class Kits: Try on and a class card's Kit button open the sheet; the Gems button buys; the bundle prompts.
	for _, key in META.Products.ClassKitOrder do
		local pack = META.Products.Packs[key]
		local classId = tostring(pack.ClassId)
		local card = shop and shop:FindFirstChild(KIT_CARD_PREFIX .. classId, true)
		onActivated(card and card:FindFirstChild("TryButton"), function()
			openOffer(OFFER_SOURCES.Kit, key, nil)
		end)
		onActivated(card and card:FindFirstChild("GemButton"), function()
			buyKit(key)
		end)
		local classCard = classes and classes:FindFirstChild("ClassCard_" .. classId, true)
		onActivated(classCard and classCard:FindFirstChild("ClassKitButton"), function()
			pressClassKit(classId)
		end)
	end
	local champion = shop and shop:FindFirstChild(CHAMPION_ROW, true)
	onActivated(champion and champion:FindFirstChild("BuyButton"), promptBundle)
	-- Board samples are design placeholders; live cards are built from Config.
	for _, inst in root:GetDescendants() do
		if inst:GetAttribute("Sample") == true then
			inst:Destroy()
		end
	end
end

-- ─── HUD ───────────────────────────────────────────────────────────────────

local function renderHubWallet()
	local root = hud
	if root then
		local a = player:GetAttributes()
		setText(
			find(root, "Wallet.Gold.Amount"),
			fmt(WalletDisplay.Shown("HubGold", a.HubGold or 0))
		)
		setText(find(root, "Wallet.Gems.Amount"), fmt(WalletDisplay.Shown("Gems", a.Gems or 0)))
	end
end

local function renderHud()
	local root = hud
	if not root then
		return
	end
	local a = player:GetAttributes()
	renderHubWallet()
	setText(find(root, "Wallet.Level.Text"), "LV " .. tostring(a.AccountLevel or 1))
	local xpNext = a.AccountXpNext or 0
	local level = a.AccountLevel
	local rolled = type(level) == "number" and hudLevel ~= nil and level > hudLevel
	hudLevel = if type(level) == "number" then level else hudLevel
	setFill(
		find(root, "Wallet.Level.XpBar"),
		if xpNext > 0 then (a.AccountXp or 0) / xpNext else 1,
		rolled
	)
	-- The goal line can quote the player's gold, and the badges count what that gold buys and what
	-- the Index just gained, so they all wait with the wallet during a reveal.
	if not WalletDisplay.IsHeld() then
		for path, info in HUD_BUTTONS do
			local badge = find(root, path .. ".Badge")
			local count = if info.badge then a[info.badge] or 0 else 0
			setVisible(badge, count > 0)
			setText(find(badge, "Count"), tostring(count))
			if Theme.Polish.Enabled then
				local before = badgeShown[path]
				badgeShown[path] = count
				if before and before ~= count and count > 0 then
					RewardFx.Bump(badge)
				end
			end
		end
		renderMenuBadge()
		local goalText = a.GoalText
		local chip = root:FindFirstChild("GoalChip")
		setVisible(chip, type(goalText) == "string" and goalText ~= "")
		setText(find(chip, "Text"), if type(goalText) == "string" then goalText else "")
		local progress = a.GoalProgress
		setVisible(find(chip, "Bar"), type(progress) == "number" and progress >= 0)
		setFill(find(chip, "Bar"), if type(progress) == "number" then progress else 0)
	end
	local classId = a.EquippedClass
	local row = if type(classId) == "string" then META.Classes.Rows[classId] else nil
	if row then
		local strip = root:FindFirstChild("ClassStrip")
		setText(find(strip, "ClassName"), row.Name)
		setIcon(find(strip, "ClassIcon"), "Class_" .. row.Id)
		local counts: { [string]: number } = {}
		for _, entry in row.StartItems.BedWars or {} do
			counts[entry.Item] = entry.Count
		end
		for i = 1, 3 do
			local item = row.Kit[i]
			setIcon(find(strip, "KitSlot" .. i .. ".Icon"), if item then "Item_" .. item else "")
			local n = if item then counts[item] else nil
			setText(
				find(strip, "KitSlot" .. i .. ".Count"),
				if n and n > 1 then tostring(n) else ""
			)
		end
	end
	local play = root:FindFirstChild("PlayButton")
	if lastLobby and lastLobby.MyQueue and queuedSince then
		local waited = os.clock() - queuedSince
		setText(play, string.format("IN QUEUE %d:%02d", waited // 60, waited % 60))
	else
		setText(play, "PLAY")
	end
	if root:IsA("ScreenGui") then
		root.Enabled = player:GetAttribute("Mode") == nil and not cutsceneHidden
		if Wardrobe and Wardrobe.HidesHud() then
			root.Enabled = false
		end
	end
	syncPlayPulse()
end

-- The chest cutscene hides the HUD and panels and stops interaction. The panel that was open stays
-- open underneath, and comes back with them.
local function setCutsceneHidden(hidden: boolean)
	if hidden and Wardrobe and Wardrobe.Owns() then
		Wardrobe.Close("reveal", nil)
	end
	if hidden then
		setTray(false, true)
	end
	cutsceneHidden = hidden
	if Theme.Polish.Enabled then
		player:SetAttribute(Config.Anim.Polish.CutsceneAttribute, hidden) -- Stance and ViewModel stand down
	end
	if hidden and bannerShown and bannerRun then
		-- The cut takes the slot back. The banner goes to the front of the queue and shows in full after
		-- the close, so neither one on screen nor one a replaced cutscene just released is lost.
		bannerShown.Visible = false
		UIKit.SlideStop(bannerShown)
		table.insert(bannerQueue, 1, bannerRun)
		bannerShown = nil
		bannerRun = nil
		bannerBusy = false
		bannerToken += 1
	end
	if hidden then
		for name in BANNERS do
			local banner = find(moments, name)
			if banner and banner:IsA("GuiObject") then
				UIKit.SlideStop(banner) -- one that had already timed out was on its way up
			end
		end
	end
	if panels and panels:IsA("ScreenGui") then
		panels.Enabled = not hidden
	end
	if Icon3D then
		Icon3D.SetPaused(hidden)
	end
	if not hidden then
		-- What the cutscene saved can be out of date: a match start closes the panel under it.
		GuiService.TouchControlsEnabled = if openPanel then false else touchWasEnabled
	end
	onModal(hidden or revealOpen or openPanel ~= nil)
	renderHud()
	pumpBanners()
end

local function setRevealOpen(open: boolean)
	if open and Wardrobe and Wardrobe.Owns() then
		Wardrobe.Close("reveal", nil)
	end
	revealOpen = open
	onModal(cutsceneHidden or open or openPanel ~= nil)
	syncPlayPulse()
end

-- What a HUD_BUTTONS tile's click calls. A tray tile closes the tray even when no panel may open.
local function pressHudButton(path: string)
	local info = HUD_BUTTONS[path]
	if not info then
		return
	end
	if string.sub(path, 1, #TRAY_TILES) == TRAY_TILES then
		setTray(false)
	end
	openPanelNamed(info.panel)
end

local function wireHud(root: Instance)
	for path in HUD_BUTTONS do
		local button = find(root, path)
		if not button then
			warnOnce("HubHud." .. path)
		end
		onActivated(button, function()
			pressHudButton(path)
		end)
	end
	local menu = root:FindFirstChild(MENU_BUTTON)
	if not menu then
		warnOnce("HubHud." .. MENU_BUTTON)
	end
	onActivated(menu, pressMenu)
	onActivated(find(root, "Wallet.Gems.AddButton"), function()
		openPanelNamed("ShopPanel")
	end)
	onActivated(root:FindFirstChild("PlayButton"), function()
		openPanelNamed("ModePicker")
	end)
end

-- ─── World ─────────────────────────────────────────────────────────────────

-- The stall keeper rig for a station (Workspace.HubActors, Role attribute).
local function keeperFor(station: string): Model?
	local folder = workspace:FindFirstChild(META.Hub.NpcFolderName)
	for _, child in if folder then folder:GetChildren() else {} do
		if child:IsA("Model") and child:GetAttribute("Role") == station then
			return child
		end
	end
	return nil
end

-- The Locker preview follows the look and the hat once the server has re-dressed the character.
local function queueLookRefresh()
	if lookRefreshQueued or openPanel ~= "LockerPanel" then
		return
	end
	lookRefreshQueued = true
	task.defer(function()
		lookRefreshQueued = false
		if openPanel == "LockerPanel" then
			renderers.LockerPanel()
		end
	end)
end

local function watchLook(character: Model)
	for _, name in LOOK_ATTRIBUTES do
		character:GetAttributeChangedSignal(name):Connect(queueLookRefresh)
	end
	local function onChild(child: Instance)
		if child.Name == META.Character.HatName then
			queueLookRefresh()
		end
	end
	character.ChildAdded:Connect(onChild)
	character.ChildRemoved:Connect(onChild)
end

local stopPortalDive: (() -> ())? = nil

local function wireStation(part: Instance)
	local prompt = part:FindFirstChild("StationPrompt")
		or part:FindFirstChildOfClass("ProximityPrompt")
	local station = part:GetAttribute("Station")
	if not prompt or not prompt:IsA("ProximityPrompt") or type(station) ~= "string" then
		return
	end
	local panelName = STATION_PANELS[station]
	if panelName then
		prompt.Triggered:Connect(function()
			local keeper = if META.Hub.KeeperRoles[station] then keeperFor(station) else nil
			if keeper then
				AnimationPlayer.KeeperNear(keeper, false) -- he has opened it: no beckon
			end
			openPanelNamed(panelName)
		end)
	end
	if META.Hub.KeeperRoles[station] then
		prompt.PromptShown:Connect(function()
			local keeper = keeperFor(station)
			local character = player.Character
			local head = character and character:FindFirstChild("Head")
			if keeper and head and head:IsA("BasePart") then
				AnimationPlayer.LookAt(keeper, head)
			end
			if keeper then
				AnimationPlayer.KeeperNear(keeper, true)
			end
		end)
		prompt.PromptHidden:Connect(function()
			local keeper = keeperFor(station)
			if keeper then
				AnimationPlayer.LookAt(keeper, nil)
				AnimationPlayer.KeeperNear(keeper, false)
			end
		end)
	end
end

-- A purchase at a keeper's panel: a nod, or a shrug if the server said no. Display only.
local function keeperAnswers(kind: string)
	local station = if openPanel then PANEL_STATIONS[openPanel] else nil
	local keeper = if station and META.Hub.KeeperRoles[station] then keeperFor(station) else nil
	if keeper and (kind == "Bought" or kind == "Unlocked") then
		AnimationPlayer.KeeperAnswer(keeper, true)
	elseif keeper and kind == "Error" then
		AnimationPlayer.KeeperAnswer(keeper, false)
	end
end

-- Portal_Dive carries his Torso, which collides, this far ahead of the root. No dive into a solid.
local function portalDiveClear(
	character: Model,
	root: BasePart,
	face: BasePart,
	studs: number
): boolean
	local torso = character:FindFirstChild("Torso")
	local flat = (face.Position - root.Position) * Vector3.new(1, 0, 1)
	if not torso or not torso:IsA("BasePart") or flat.Magnitude < 0.1 then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.RespectCanCollide = true
	local from = CFrame.lookAt(root.Position, root.Position + flat)
	return workspace:Blockcast(from, torso.Size, flat.Unit * studs, params) == nil
end

-- He dives as his queue's countdown ends, if he is standing at the portal: the match then replaces the
-- character. Leaving the queue lets go. A queue joined from anywhere else has no dive.
local function updatePortalDive(snapshot: { [string]: any })
	local pack = Config.Anim.Voxel
	if not pack then
		return
	end
	local countdown: number? = nil
	for _, row in snapshot.Modes or {} do
		if row.Id == snapshot.MyQueue then
			countdown = row.Countdown
		end
	end
	if not countdown then
		if stopPortalDive then
			stopPortalDive()
			stopPortalDive = nil
		end
		return
	end
	if
		stopPortalDive
		or cutsceneHidden
		or countdown > pack.PortalDiveAtCountdown
		or player:GetAttribute("Mode") ~= nil
	then
		return
	end
	local map = workspace:FindFirstChild("Map")
	local face = map and map:FindFirstChild(META.Hub.Fx.PortalFace, true)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		face
		and face:IsA("BasePart")
		and character
		and root
		and root:IsA("BasePart")
		and (face.Position - root.Position).Magnitude <= pack.PortalDiveRange
		and portalDiveClear(character, root, face, pack.PortalDiveClearStuds)
	then
		closePanels()
		stopPortalDive = AnimationPlayer.PortalDive(face)
	end
end

local function renderBoards()
	local map = workspace:FindFirstChild("Map")
	local row = map and map:FindFirstChild("LeaderboardRow")
	local v = view()
	if not row then
		return
	end
	for _, gui in row:GetDescendants() do
		if gui:IsA("SurfaceGui") and gui.Name == "BoardGui" then
			local boardId = gui:GetAttribute("Board")
			local you = gui:FindFirstChild("You")
			local ids = string.split(tostring(gui:GetAttribute("TopIds") or ""), ",")
			local values = string.split(tostring(gui:GetAttribute("TopValues") or ""), ",")
			local rank = table.find(ids, tostring(player.UserId))
			local text = LB.YouEmptyText
			if rank then
				text = string.format("YOU  #%d  %s", rank, values[rank] or "")
			elseif v and type(boardId) == "string" and v.Season then
				local value = v.Season[LB.Field[boardId]]
				if type(value) == "number" and value > 0 then
					local shown = if boardId == "FastestWin"
						then string.format("%.1fs", value / 10)
						else tostring(value)
					text = "YOU  " .. shown .. "  (not in the top 10 yet)"
				end
			end
			setText(you, text)
		end
	end
end

local function spinStatues()
	local map = workspace:FindFirstChild("Map")
	local row = map and map:FindFirstChild("LeaderboardRow")
	if not row then
		return
	end
	local angle = (os.clock() / LB.StatueSpinSeconds) % 1 * 2 * math.pi
	for _, slot in CollectionService:GetTagged("LeaderboardStatueSlot") do
		local statue = slot.Parent and slot.Parent:FindFirstChild("Statue")
		if statue and statue:IsA("Model") then
			local base = statueBase[statue]
			if not base then
				base = statue:GetPivot()
				statueBase[statue] = base
				statue.Destroying:Once(function()
					statueBase[statue] = nil
				end)
			end
			statue:PivotTo((base :: CFrame) * CFrame.Angles(0, angle, 0))
		end
	end
end

-- ─── Init ──────────────────────────────────────────────────────────────────

local function onModeChanged()
	local inMatch = player:GetAttribute("Mode") ~= nil
	if inMatch then
		setTray(false, true)
		closePanels()
		if player:GetAttribute("Mode") ~= Config.Training.ModeId then -- no queue found anything
			sound("MatchFound")
			showFor("QueueFound", 1.5, function() end)
		end
	end
	renderHud()
end

-- hubNotices: the legacy notice strip is not built, so hub Hud_Notice lines
-- (queue joins, shop messages) use the Notice banner here.
function MetaUI.Init(modalChanged: (boolean) -> (), hubNotices: boolean): boolean
	onModal = modalChanged
	if hubNotices then
		Net.Get("Hud_Notice").OnClientEvent:Connect(function(text: unknown)
			if type(text) == "string" and player:GetAttribute("Mode") == nil then
				notice(text, nil)
			end
		end)
	end
	local playerGui = player:WaitForChild("PlayerGui")
	hud = playerGui:WaitForChild("HubHud", UI.BindWaitSeconds)
	panels = playerGui:WaitForChild("HubPanels", UI.BindWaitSeconds)
	moments = playerGui:WaitForChild("Moments", UI.BindWaitSeconds)
	if not hud then
		warnOnce("PlayerGui.HubHud")
	end
	if not moments then
		warnOnce("PlayerGui.Moments")
	end
	if panels then
		wirePanels(panels)
		local shopPanel = panels:FindFirstChild("ShopPanel")
		if shopPanel then
			UIKit.WrapListCards(shopPanel, Theme.Motion.Stagger.Panels.ShopPanel)
			local scroll = shopPanel:FindFirstChild("Scroll", true)
			if scroll and scroll:IsA("ScrollingFrame") then
				UIKit.FitCanvas(scroll)
			end
		end
	else
		warnOnce("PlayerGui.HubPanels")
	end
	if hud then
		wireHud(hud)
		UIKit.WatchPhone(setPhoneHub) -- Theme.Phone.HubHud while the viewport is a phone's
	end
	-- BindTree starts the saved rays, so it comes before Rewards.Init stops them on a low-end device.
	for _, root in { hud, panels, moments } do
		UIHelpers.FitTree(root :: Instance)
		UIKit.BindTree(root :: Instance)
	end
	UIKit.SetHoverSound(function()
		sound("UiHover")
	end)
	if Theme.Polish.Enabled then
		UIKit.SetClickSound(Sfx.Click)
	end
	for _, root in { hud, panels } do
		UIKit.BindHoverTree(root :: Instance)
	end
	if Icon3D then
		Icon3D.Init()
	end
	Rewards.Init(moments, notice, showFor, setCutsceneHidden, setRevealOpen)
	if Wardrobe and panels then
		-- The room's two bookkeeping hooks: everything openPanelNamed and closePanels do for a panel, here for the room.
		local root = panels :: Instance
		Wardrobe.Init(root, {
			BeginRoom = function()
				setTray(false)
				local wasOpen = openPanel ~= nil
				for _, other in STATION_PANELS do
					if other ~= "LockerPanel" then
						if Theme.Polish.Enabled then
							leavePanel(other)
						else
							setVisible(panelOf(other), false)
						end
					end
				end
				if Theme.Polish.Enabled then
					UIKit.HideScrim(root:FindFirstChild("Scrim"))
				else
					setVisible(root:FindFirstChild("Scrim"), false)
				end
				setVisible(root:FindFirstChild("TestPricesNote"), false)
				sound("UiOpen")
				if not wasOpen then
					touchWasEnabled = GuiService.TouchControlsEnabled
					GuiService.TouchControlsEnabled = false
					onModal(true)
				end
				openPanel = "LockerPanel"
				syncPlayPulse()
			end,
			EndRoom = function()
				openPanel = nil
				GuiService.TouchControlsEnabled = touchWasEnabled
				onModal(cutsceneHidden or revealOpen)
				sync3D(nil)
				renderHud()
				syncPlayPulse()
			end,
			OpenPanel = openPanelNamed,
			OpenIndex = function(pageId: string)
				indexPage = pageId
				openPanelNamed("IndexPanel")
			end,
			View = view,
			RenderHud = renderHud,
			-- The cutscene's camera-away attribute; MetaUI stays its one writer.
			SetStageAway = function(on: boolean)
				if Theme.Polish.Enabled then
					player:SetAttribute(Config.Anim.Polish.CutsceneAttribute, on)
				end
			end,
			Busy = function(): boolean
				return cutsceneHidden or revealOpen
			end,
		})
	end
	if panels then
		initClassKits(panels)
	end
	WalletDisplay.Changed:Connect(function()
		renderHubWallet()
		wallets()
	end)
	WalletDisplay.Released:Connect(function()
		renderHud()
		renderAll()
	end)
	local function renderOpenShop()
		if openPanel == "ShopPanel" then
			renderers.ShopPanel()
		end
	end
	player:GetAttributeChangedSignal("PaidRandomAllowed"):Connect(renderOpenShop)
	-- Slice 12: the policy's answer turns the open sheet into the Workshop and back (with KitAssets on only).
	player:GetAttributeChangedSignal(POLICY_ATTRIBUTE):Connect(function()
		if openPanel == "CratesPanel" and sheetOn() then
			renderers.CratesPanel()
		end
	end)
	player:GetAttributeChangedSignal(STARTER_ATTRIBUTE):Connect(renderOpenShop)
	for _, key in META.Products.PassOrder do
		player:GetAttributeChangedSignal(PASS_PREFIX .. key):Connect(renderOpenShop)
	end
	if Config.IsStudio then
		player:GetAttributeChangedSignal("ShopPreview"):Connect(renderOpenShop)
		-- The Studio Kit switches (KitHarness's DevKitSale and DevBundleSale, ShopPreview) on the Classes cards and the
		-- sheet too.
		player:GetAttributeChangedSignal(KITS.DevSaleAttribute):Connect(renderAll)
		player:GetAttributeChangedSignal(KITS.DevBundleSaleAttribute):Connect(renderAll)
		player:GetAttributeChangedSignal("ShopPreview"):Connect(renderAll)
	end
	player.CharacterAdded:Connect(watchLook)
	if player.Character then
		watchLook(player.Character)
	end

	for _, attr in
		{
			"HubGold",
			"Gems",
			"AccountLevel",
			"AccountXp",
			"AccountXpNext",
			"EquippedClass",
			"GoalText",
			"GoalProgress",
			"Badge_Crates",
			"Badge_Classes",
			"Badge_Upgrades",
			"Badge_Index",
		}
	do
		player:GetAttributeChangedSignal(attr):Connect(renderHud)
	end
	player:GetAttributeChangedSignal("Mode"):Connect(onModeChanged)
	Meta.Changed:Connect(function()
		renderAll()
		renderBoards()
	end)
	Meta.Changed:Connect(reopenOnGems)
	Net.Get("Lobby_Snapshot").OnClientEvent:Connect(function(info: unknown)
		if type(info) ~= "table" then
			return
		end
		local snapshot = info :: { [string]: any }
		if snapshot.MyQueue and not (lastLobby and lastLobby.MyQueue) then
			queuedSince = os.clock()
		elseif not snapshot.MyQueue then
			queuedSince = nil
		end
		lastLobby = snapshot
		renderHud()
		if openPanel == "ModePicker" then
			renderers.ModePicker()
		end
		updatePortalDive(snapshot)
	end)
	Meta.Result:Connect(keeperAnswers)

	for _, part in CollectionService:GetTagged("HubStation") do
		wireStation(part)
	end
	CollectionService:GetInstanceAddedSignal("HubStation"):Connect(wireStation)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not openPanel or cutsceneHidden then
			return
		end
		local key = input.KeyCode
		if
			key == Enum.KeyCode.Q
			or key == Enum.KeyCode.Backspace
			or key == Enum.KeyCode.ButtonB
		then
			closePanels()
		end
	end)

	-- Board YOU lines follow the server's TopIds; statues turn once per StatueSpinSeconds.
	task.spawn(function()
		while true do
			renderBoards()
			task.wait(LB.RefreshSeconds / 4)
		end
	end)
	RunService.RenderStepped:Connect(spinStatues)
	task.spawn(function()
		while true do
			task.wait(QUEUE_TICK_SECONDS)
			if queuedSince and player:GetAttribute("Mode") == nil then
				renderHud()
				if openPanel == "ModePicker" then
					renderers.ModePicker()
				end
			end
		end
	end)

	renderHud()
	if Config.IsStudio and Theme.Cutscene.Enabled and Theme.Voxel3D.Enabled then
		require(script.Parent:WaitForChild("CutsceneProbe")).Init({
			Rewards = Rewards,
			-- The older checks read a state one frame on, so theirs arrive at once. Polish's own checks go through MetaUI.Open.
			Open = function(name: string)
				openPanelNamed(name)
				if Theme.Polish.Enabled then
					UIKit._Settle()
				end
			end,
			Close = function()
				closePanels()
				if Theme.Polish.Enabled then
					UIKit._Settle()
				end
			end,
			IndexPage = function(pageId: string)
				indexPage = pageId
				renderers.IndexPanel()
			end,
			LockerTab = function(slot: string)
				lockerSlot = slot
				renderers.LockerPanel()
			end,
		})
	end
	if Config.IsStudio then
		require(script.Parent:WaitForChild("WardrobeProbe")).Init({
			Wardrobe = Wardrobe,
			Open = function(name: string)
				openPanelNamed(name)
				if Theme.Polish.Enabled then
					UIKit._Settle()
				end
			end,
			Close = closePanels,
			OpenName = function(): string?
				return openPanel
			end,
		})
		require(script.Parent:WaitForChild("KitProbe")).Init({
			Wardrobe = Wardrobe,
			Open = function(name: string)
				openPanelNamed(name)
				if Theme.Polish.Enabled then
					UIKit._Settle()
				end
			end,
			Close = closePanels,
			OpenName = function(): string?
				return openPanel
			end,
			PressClassKit = pressClassKit,
			OfferKey = function(): string?
				return if offerShown then offerShown.Key else nil
			end,
			ReopenAt = function(): number?
				return reopenAt
			end,
			HoldPrices = holdPrices,
		})
	end
	-- Slice 12: C135's client half (Controllers.LootProbe), in Studio with the Release 2 switch on only. Spawned, so a
	-- probe not written yet (an earlier apply step) is waited for briefly and then skipped.
	if Config.IsStudio and Theme.KitArt.Enabled then
		task.spawn(function()
			local probe = script.Parent:WaitForChild("LootProbe", UI.BindWaitSeconds)
			if not probe or not probe:IsA("ModuleScript") then
				return
			end
			local started, probeError = pcall(function()
				(require(probe) :: any).Init({
					Rewards = Rewards,
					Open = function(name: string)
						openPanelNamed(name)
						if Theme.Polish.Enabled then
							UIKit._Settle()
						end
					end,
					Close = function()
						closePanels()
						if Theme.Polish.Enabled then
							UIKit._Settle()
						end
					end,
					OpenName = function(): string?
						return openPanel
					end,
					IndexPage = function(pageId: string)
						indexPage = pageId
						renderers.IndexPanel()
					end,
				})
			end)
			if not started then
				warn("[MetaUI] LootProbe failed to start", probeError)
			end
		end)
	end
	return panels ~= nil
end

-- What Polish's checks reach in with. Studio only.
function MetaUI._Test(): { [string]: any }
	assert(Config.IsStudio, "MetaUI._Test is Studio only")
	return {
		OpenName = function(): string?
			return openPanel
		end,
		Refresh = renderAll,
		HoldPrices = holdPrices,
		Notice = notice,
		ShowFor = showFor,
		CutsceneHidden = setCutsceneHidden,
		RefreshStaggers = function(on: boolean)
			refreshStaggers = on
		end,
		Moving = renderMoving,
		LockerTab = function(slot: string)
			lockerSlot = slot
			renderMoving("LockerPanel", "tab")
		end,
		IndexTab = function(pageId: string)
			indexPage = pageId
			renderMoving("IndexPanel", "tab")
		end,
		Queue = function(): number
			return #bannerQueue
		end,
		MenuPress = pressMenu,
		HudPress = function(path: string): boolean
			pressHudButton(path)
			return HUD_BUTTONS[path] ~= nil
		end,
		TrayOpen = function(): boolean
			return trayOpen
		end,
		Wardrobe = function(): { [string]: any }?
			return if Wardrobe then Wardrobe.Debug() else nil
		end,
		-- Slice 12 (C135 Sheet, Controllers.LootProbe): the every-item sheet as a tap opens and closes it.
		OpenItems = openItems,
		CloseItems = function()
			closeItems(true)
		end,
		SheetState = function(): { [string]: any }
			local sheet = find(panels, "CratesPanel." .. SHEET_NAME)
			local list = if sheet then sheet:FindFirstChild("List") else nil
			local rows = 0
			for _, child in if list then list:GetChildren() else {} do
				if string.sub(child.Name, 1, #ODDS_ROW_PREFIX) == ODDS_ROW_PREFIX then
					rows += 1
				end
			end
			return {
				on = sheetOn(),
				open = sheetCrate ~= nil
					and sheet ~= nil
					and sheet:IsA("GuiObject")
					and sheet.Visible,
				crateId = sheetCrate,
				mode = if workshopMode() then "Workshop" else "Chances",
				built = sheetBuilt,
				rows = rows,
			}
		end,
		-- "OneDecimal": the sheet's chances in one decimal, as the cards read before Slice 12 (C135 Sheet's control).
		-- The next build of the rows reads it.
		SetSheetBreak = function(name: string, on: boolean)
			sheetBreaks[name] = if on then true else nil
			sheetBuilt = nil
			if openPanel == "CratesPanel" then
				renderers.CratesPanel()
			end
		end,
		-- The cards and the sheet as a known-restricted player sees them, with no server change; the Buy buttons fire
		-- nothing while it is on (C135 Sheet's Workshop half). Off (false or nil) gives the real answer back.
		WorkshopView = function(on: boolean?)
			workshopView = on == true
			sheetBuilt = nil
			if openPanel == "CratesPanel" then
				renderers.CratesPanel()
			end
		end,
	}
end

return MetaUI
