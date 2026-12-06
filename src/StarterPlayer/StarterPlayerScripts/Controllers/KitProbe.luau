--!strict
--[[
	KitProbe (client, Studio only)
	==============================
	The client half of C150's Shelf and RoomSource marks and of C151's Price and Once (reports/v1/roblox-architect-class-
	kits.md with amendments A1-A5; K3a: reports/v1/roblox-architect-class-kits-k3.md). The harness runs on the server and
	no remote reaches it, so the walkthrough carries each answer across, as the other probes do:
	  Client chunk: return game.Players.LocalPlayer.PlayerScripts.Controllers.KitProbe.Run:Invoke("Shelf", "C150ShelfSale")
	  Server chunk: call:Invoke("clientEvidence", { id = "C150ShelfSale", json = <the string above> }), then for a Shelf
	                or Bundle answer call:Invoke("kitJudge", { id = "C150ShelfSale" })
	Every answer carries its evidence id: the second argument to Run, else "C150" .. the reading's name (C150Unprompted,
	C150RoomOutfit, C150RoomHead, C150RoomCape). MetaUI loads it in Studio. Read-only: it never fires a remote. It opens
	panels and the room through MetaUI's own functions (the ones the stations, tiles and keys call), holds prices through
	MetaUI's Studio price hold (HoldPrices) and drives the room only through Controllers.Wardrobe's Studio functions (the
	ones its buttons call). It takes off every try-on it made. Each reading runs its controls inside itself, puts back
	ShopPreview, the room's Source rule and the price hold, closes everything and returns JSON with ok, real and control;
	ok means it completed with every control run, and the server judges. While the bundle is on sale on some path (its
	row, or DevBundleSale with a real ProductId), a reading waits up to PRICE_WAIT for its price; the wait decides nothing.
	  "Shelf"       the sale state (the rows and the switches: mode "off", "on" or "mixed"), the probe's own bundle price,
	                and what shows: the Shop's KitsTitle, KitGrid, each KitCard and ChampionBundleRow with its BuyButton
	                label, each ClassCard's ClassKitButton, the product-only cards shown and locked on each room chip
	                (Outfit, Head, Cape, Title), and the unprompted count. Controls: ShopPreview on (the Shop and the Classes
	                hall), _SetSourceRule("SourceAlways") (the outfits shown), _SetSourceRule("Release1") (the product-only
	                cards shown) and the price hold (the Champion row). KitHarness's kitJudge compares it with its oracle
	  "Bundle"      (C151Price, C151Owned) the Champion row as the player sees it (shown, Title, Description, the BuyButton
	                label, the Icon, Icon2 and Icon3 images), the probe's own GetProductInfo for the bundle's product (price,
	                Name, Description, icon) and the room's Champion Hat and Cape cards (shown, locked). Control: the row
	                while prices are held, then again after release
	  "RoomOutfit"  DevKitSale on: the 8 class outfits show locked, each reading "Epic · Comes with the <Class> Kit" with
	                its "<Class> Kit ›" button, which opens WardrobeOffer (OfferSource "Kit", OfferId its Kit); a class
	                card's Kit button opens the same sheet with OpenedFrom "Classes", and Close goes back there; no
	                product-only row is in the Index. Control: _SetSourceRule("Release1"), the outfit cards are gone
	  "RoomHead"    the Champion Hat (RoomCape: the Champion Cape): shown exactly while the bundle is on offer to this
	  "RoomCape"    player or owned (A1/A2; DevKitSale and DevBundleSale in its flags); under the line rule it reads
	                "Comes with the Champion Bundle" with "Champion Bundle ›". Control: "Release1", it is gone
	  "Unprompted"  offer surfaces that came up with no tap, click, key or prompt trigger in the PROMPT_WINDOW before,
	                since the probe started (not counting its own readings or the sheet coming back after Get Gems). A
	                prompt trigger is the player's input, as a tap, click or key is. Control: the same watcher on a
	                scratch surface shown by code with no input must count it
	The K2 "Hidden" reading is retired (Shelf replaces it): Run:Invoke("Hidden") answers "unknown reading".
]]

local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassKits = require(Shared:WaitForChild("ClassKits"))
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local Meta = require(script.Parent:WaitForChild("Meta"))

local player = Players.LocalPlayer
local META = Config.Meta
local COS = META.Cosmetics
local PRODUCTS = META.Products
local KITS = META.ClassKits
local KIT_COPY = KITS.Copy
local ROOM_COPY = META.Wardrobe.Copy
local PANELS = META.Wardrobe.Panels
local ATTR = Theme.Wardrobe.Attributes
local CARD_PREFIX = Theme.Wardrobe.Cards.Prefix
local KIT_CARD_PREFIX = "KitCard_"
local CHAMPION_ROW = "ChampionBundleRow"
local PREVIEW_ATTRIBUTE = "ShopPreview"
local RULE_RELEASE1 = "Release1"
local RULE_SOURCE_ALWAYS = "SourceAlways"
local OUTFIT_SLOT = "Outfit"
local HEAD_SLOT = "Head"
local CAPE_SLOT = "Cape"
local BUNDLE_ICONS = { "Icon", "Icon2", "Icon3" } -- the Champion row's images (reported)
local ROOM_CHIPS = { "Outfit", "Head", "Cape", "Title" } -- where product-only rows live
local FROM_CLASS = "Scout" -- the class card RoomOutfit presses
-- Waits for the readings (test code: none of these is a game tunable).
local SETTLE = 0.5
local POLL = 0.05
local OPEN_TIMEOUT = 4
local CLOSE_TIMEOUT = 3
local PROMPT_WINDOW = 3 -- seconds: a surface that shows this long after the last input came up by itself
local EVENTS_KEPT = 10
local PRICE_WAIT = 4 -- seconds a reading waits for the bundle's price while it is on sale (decides nothing)

export type Deps = {
	Wardrobe: any?,
	Open: (string) -> (),
	Close: () -> (),
	OpenName: () -> string?,
	PressClassKit: (string) -> (),
	OfferKey: () -> string?,
	ReopenAt: () -> number?,
	HoldPrices: (boolean) -> (),
}
type Event = { surface: string, at: number, inputAge: number }

local KitProbe = {}

local deps: Deps? = nil
local acting = 0 -- > 0 while a reading drives the UI: what it shows is not unprompted
local lastInputAt = -math.huge
local unprompted: { Event } = {}
local watched = 0

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function room(): any
	local d = deps
	return if d then d.Wardrobe else nil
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

local function panels(): Instance?
	return find(player:FindFirstChildOfClass("PlayerGui"), "HubPanels")
end

local function panel(name: string): Instance?
	return find(panels(), name)
end

-- On screen: it and every GuiObject above it visible, and its ScreenGui enabled.
local function onScreen(inst: Instance?): boolean
	local node = inst
	if not node or not node:IsA("GuiObject") then
		return false
	end
	while node and node:IsA("GuiObject") do
		if not node.Visible then
			return false
		end
		node = node.Parent
	end
	if node and node:IsA("LayerCollector") then
		return node.Enabled
	end
	return false
end

-- A label's text, lower case: UIKit.SetText upper-cases a Title-font label.
local function textOf(inst: Instance?): string
	if not inst then
		return ""
	end
	local label = inst:FindFirstChild("Label")
	local target = if inst:IsA("GuiButton") and label then label else inst
	if target:IsA("TextLabel") or target:IsA("TextButton") then
		return string.lower(target.Text)
	end
	return ""
end

local function encode(value: any): string
	return HttpService:JSONEncode(value)
end

local function view(): { [string]: any }
	return Meta.Get() or { Owned = { Cosmetics = {}, Classes = {} } }
end

local function owns(id: string): boolean
	local v = view()
	return v.Owned ~= nil and v.Owned.Cosmetics ~= nil and v.Owned.Cosmetics[id] == true
end

-- Studio only, as everywhere: the sale switches KitHarness sets (the Gem path, and the bundle's Robux prompt).
local function devSaleOn(): boolean
	return Config.IsStudio and player:GetAttribute(KITS.DevSaleAttribute) == true
end

local function devBundleSaleOn(): boolean
	return Config.IsStudio and player:GetAttribute(KITS.DevBundleSaleAttribute) == true
end

local function kitFlags(): ClassKits.Flags
	return { DevSale = devSaleOn(), DevBundleSale = devBundleSaleOn() }
end

local function waitFor(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait(POLL)
	end
	return test()
end

local function roomState(): string
	local w = room()
	return if w then w.Debug().state else "None"
end

local function packItem(pack: any, slot: string): any
	for _, id in pack.Owns or {} do
		local row = COS.Rows[id]
		if row and row.Slot == slot then
			return row
		end
	end
	return nil
end

local function bundlePack(): any
	return PRODUCTS.Packs[PRODUCTS.BundleKey]
end

-- The sale state as this client's rows and switches have it (kitJudge compares it with the server's): the Kits whose
-- Gem path is on sale, the bundle row on sale, and mode "off" (no Kit and no bundle on any path), "on" (all of them)
-- or "mixed".
local function saleState(): { [string]: any }
	local devSale, devBundleSale = devSaleOn(), devBundleSaleOn()
	local gemOnSale, kitsOn = 0, 0
	for _, key in PRODUCTS.ClassKitOrder do
		local pack = PRODUCTS.Packs[key]
		local onSale = PRODUCTS.IsGemOnSale(pack)
		if onSale then
			gemOnSale += 1
		end
		if onSale or (devSale and type(pack.GemPrice) == "number" and pack.GemPrice > 0) then
			kitsOn += 1
		end
	end
	local b = bundlePack()
	local bundleOnSale = PRODUCTS.IsOnSale(b)
	local bundleOn = bundleOnSale
		or (devBundleSale and type(b.ProductId) == "number" and b.ProductId > 0)
	local mode = if kitsOn == 0 and not bundleOn
		then "off"
		elseif kitsOn == #PRODUCTS.ClassKitOrder and bundleOn then "on"
		else "mixed"
	return {
		devSale = devSale,
		devBundleSale = devBundleSale,
		kitsGemOnSale = gemOnSale,
		bundleOnSale = bundleOnSale,
		bundleOn = bundleOn,
		preview = player:GetAttribute(PREVIEW_ATTRIBUTE) == true,
		mode = mode,
	}
end

-- ─── Driving (the probe's own actions, never counted as unprompted) ────────

local function drive(fn: () -> string): string
	acting += 1
	local ok, result = pcall(fn)
	acting -= 1
	if not ok then
		error(result, 0)
	end
	return result
end

local function openPanel(name: string)
	local d = deps :: Deps
	d.Open(name)
	task.wait(SETTLE)
end

local function closeAll()
	local d = deps :: Deps
	if roomState() ~= "Closed" and roomState() ~= "None" then
		room()._Act("Close")
		waitFor(CLOSE_TIMEOUT, function()
			return roomState() == "Closed"
		end)
		task.wait(SETTLE)
	end
	if d.OpenName() ~= nil then
		d.Close()
		task.wait(SETTLE)
	end
end

local function openRoom(): boolean
	if roomState() == "Open" then
		return true
	end
	closeAll()
	openPanel(PANELS.Locker)
	return waitFor(OPEN_TIMEOUT, function()
		return roomState() == "Open"
	end)
end

local function grid(): Instance?
	return find(panel(PANELS.Locker), "WardrobeList.CardGrid")
end

local function cardFor(id: string): Instance?
	local g = grid()
	return if g then g:FindFirstChild(CARD_PREFIX .. id) else nil
end

-- The room's cards on one chip: every row it lists, and the product-only ones this player does not own.
local function chipCards(slot: string): (number, number)
	room()._Act("Chip", slot)
	local all, locked = 0, 0
	local g = grid()
	for _, child in if g then g:GetChildren() else {} do
		local id = if string.sub(child.Name, 1, #CARD_PREFIX) == CARD_PREFIX
			then string.sub(child.Name, #CARD_PREFIX + 1)
			else nil
		local row = if id then COS.Rows[id] else nil
		if row and row.Slot == slot then
			all += 1
			if row.ProductOnly and row.Free ~= true and not owns(row.Id) then
				locked += 1
			end
		end
	end
	return all, locked
end

local function setPreview(on: boolean)
	player:SetAttribute(PREVIEW_ATTRIBUTE, if on then true else nil)
	task.wait(SETTLE)
end

local function championRow(): Instance?
	local shop = panel(PANELS.Shop)
	return if shop then shop:FindFirstChild(CHAMPION_ROW, true) else nil
end

-- The Shop's Kit surfaces as they are on screen now, each KitCard by its Kit key.
local function shopSurfaces(): { [string]: any }
	local shop = panel(PANELS.Shop)
	local kitGrid = if shop then shop:FindFirstChild("KitGrid", true) else nil
	local cards: { [string]: boolean } = {}
	local found = 0
	for _, key in PRODUCTS.ClassKitOrder do
		local card = if kitGrid
			then kitGrid:FindFirstChild(KIT_CARD_PREFIX .. tostring(PRODUCTS.Packs[key].ClassId))
			else nil
		if card then
			found += 1
		end
		cards[key] = onScreen(card)
	end
	local row = championRow()
	return {
		kitsTitle = onScreen(if shop then shop:FindFirstChild("KitsTitle", true) else nil),
		kitGrid = onScreen(kitGrid),
		cards = cards,
		cardsFound = found,
		champion = onScreen(row),
		championLabel = textOf(find(row, "BuyButton")),
	}
end

-- Every ClassCard's ClassKitButton on screen now, by class.
local function classButtons(): ({ [string]: boolean }, number)
	local classes = panel(PANELS.Classes)
	local shown: { [string]: boolean } = {}
	local found = 0
	for _, classId in META.Classes.Order do
		local card = if classes then classes:FindFirstChild("ClassCard_" .. classId, true) else nil
		local button = if card then card:FindFirstChild("ClassKitButton") else nil
		if button then
			found += 1
		end
		shown[classId] = onScreen(button)
	end
	return shown, found
end

-- The room's product-only cards on one chip: the ids shown and the ones with their Lock, sorted.
local function chipRows(slot: string): { shown: { string }, locked: { string } }
	room()._Act("Chip", slot)
	local shown: { string } = {}
	local locked: { string } = {}
	local g = grid()
	for _, child in if g then g:GetChildren() else {} do
		local id = if string.sub(child.Name, 1, #CARD_PREFIX) == CARD_PREFIX
			then string.sub(child.Name, #CARD_PREFIX + 1)
			else nil
		local row = if id then COS.Rows[id] else nil
		if
			row
			and row.Slot == slot
			and row.ProductOnly
			and child:IsA("GuiObject")
			and child.Visible
		then
			table.insert(shown, row.Id)
			if onScreen(find(child, "Icon.Lock")) then
				table.insert(locked, row.Id)
			end
		end
	end
	table.sort(shown)
	table.sort(locked)
	return { shown = shown, locked = locked }
end

-- The probe's own GetProductInfo for the bundle's developer product; nil when it fails.
local function productInfo(): { [string]: any }?
	local id = bundlePack().ProductId
	if type(id) ~= "number" then
		return nil
	end
	local ok, info =
		pcall(MarketplaceService.GetProductInfo, MarketplaceService, id, Enum.InfoType.Product)
	return if ok and type(info) == "table" then info else nil
end

-- While the bundle is on sale on some path, give MetaUI's price fetch time to show the Champion row (decides nothing).
local function waitPrice(state: { [string]: any })
	if state.bundleOn then
		waitFor(PRICE_WAIT, function(): boolean
			return onScreen(championRow())
		end)
	end
end

-- Runs a reading and always puts back what it touched: ShopPreview as it was, the room's Source rule and the price
-- hold off, every panel and the room closed.
local function restoring(fn: () -> string): string
	local previewWas = player:GetAttribute(PREVIEW_ATTRIBUTE)
	local ok, result = pcall(fn)
	pcall(function()
		local w = room()
		if w then
			w._SetSourceRule(nil)
		end
		local d = deps
		if d then
			d.HoldPrices(false)
		end
		player:SetAttribute(PREVIEW_ATTRIBUTE, previewWas)
		closeAll()
	end)
	if not ok then
		error(result, 0)
	end
	return result
end

-- ─── The unprompted watch ──────────────────────────────────────────────────

-- A surface that comes on screen is unprompted when no reading drove it, no input came in the window before, and it is
-- not the sheet coming back after Get Gems (MetaUI's ReopenAt). Input is a tap, click or key (InputBegan) or a prompt
-- trigger (ProximityPromptService): a prompt trigger is the player's input, as a tap, click or key is.
local function watch(surface: Instance, label: string, counter: { Event }, inputClock: () -> number)
	local was = onScreen(surface)
	local function check()
		local now = onScreen(surface)
		if now and not was and acting == 0 then
			local at = os.clock()
			local d = deps
			local reopen = if d then d.ReopenAt() else nil
			local inputAge = at - inputClock()
			local reopenAge = if reopen then at - reopen else math.huge
			if inputAge > PROMPT_WINDOW and reopenAge > PROMPT_WINDOW then
				table.insert(counter, { surface = label, at = at, inputAge = inputAge })
			end
		end
		was = now
	end
	local node: Instance? = surface
	while node and node:IsA("GuiObject") do
		node:GetPropertyChangedSignal("Visible"):Connect(check)
		node = node.Parent
	end
	if node and node:IsA("LayerCollector") then
		node:GetPropertyChangedSignal("Enabled"):Connect(check)
	end
	watched += 1
end

local function realClock(): number
	return lastInputAt
end

local function noInput(): number
	return -math.huge
end

local function watchSurfaces()
	local shop = panel(PANELS.Shop)
	for _, name in { "KitsTitle", "KitGrid", CHAMPION_ROW } do
		local surface = if shop then shop:FindFirstChild(name, true) else nil
		if surface then
			watch(surface, name, unprompted, realClock)
		end
	end
	local classes = panel(PANELS.Classes)
	for _, classId in META.Classes.Order do
		local card = if classes then classes:FindFirstChild("ClassCard_" .. classId, true) else nil
		local button = if card then card:FindFirstChild("ClassKitButton") else nil
		if button then
			watch(button, "ClassKitButton_" .. classId, unprompted, realClock)
		end
	end
	local sheet = find(panel(PANELS.Locker), "WardrobeOffer")
	if sheet then
		watch(sheet, "WardrobeOffer", unprompted, realClock)
	end
end

local function recentEvents(): { Event }
	local out: { Event } = {}
	for index = math.max(1, #unprompted - EVENTS_KEPT + 1), #unprompted do
		table.insert(out, unprompted[index])
	end
	return out
end

-- ─── Readings ──────────────────────────────────────────────────────────────

-- What the Shop, the Classes hall and the room show this player now (K3 section 3), with its four controls.
local function shelf(): string
	return drive(function(): string
		return restoring(function(): string
			local d = deps :: Deps
			local state = saleState()
			local info = if state.bundleOn then productInfo() else nil
			local probePrice = if info and type(info.PriceInRobux) == "number"
				then info.PriceInRobux
				else nil
			closeAll()
			setPreview(false)
			-- The Shop as the player sees it (with MetaUI's price, if the bundle is on sale), then with ShopPreview.
			openPanel(PANELS.Shop)
			waitPrice(state)
			local shop = shopSurfaces()
			setPreview(true)
			local previewShop = shopSurfaces()
			setPreview(false)
			-- The price hold: the Champion row waits for its price, so it hides while prices are held.
			d.HoldPrices(true)
			task.wait(SETTLE)
			local heldChampion = onScreen(championRow())
			d.HoldPrices(false)
			waitPrice(state)
			-- The Classes hall, then with ShopPreview.
			openPanel(PANELS.Classes)
			local buttons, buttonsFound = classButtons()
			setPreview(true)
			local previewButtons = classButtons()
			setPreview(false)
			-- The room: every chip's product-only cards, then the two Source rules (the controls).
			local roomOpen = openRoom()
			local roomRows: { [string]: any } = {}
			local sourceAlways: { string } = {}
			local release1: { string } = {}
			if roomOpen then
				local w = room()
				for _, slot in ROOM_CHIPS do
					roomRows[slot] = chipRows(slot)
				end
				w._SetSourceRule(RULE_SOURCE_ALWAYS)
				sourceAlways = chipRows(OUTFIT_SLOT).shown
				w._SetSourceRule(RULE_RELEASE1)
				for _, slot in ROOM_CHIPS do
					for _, id in chipRows(slot).shown do
						table.insert(release1, id)
					end
				end
				table.sort(release1)
				w._SetSourceRule(nil)
			end
			return encode({
				ok = roomOpen,
				mode = state.mode,
				state = state,
				probePrice = probePrice,
				real = {
					kitsTitle = shop.kitsTitle,
					kitGrid = shop.kitGrid,
					cards = shop.cards,
					cardsFound = shop.cardsFound,
					champion = shop.champion,
					championLabel = shop.championLabel,
					classButtons = buttons,
					classButtonsFound = buttonsFound,
					roomOpen = roomOpen,
					room = roomRows,
					unprompted = #unprompted,
				},
				control = {
					preview = {
						kitsTitle = previewShop.kitsTitle,
						kitGrid = previewShop.kitGrid,
						cards = previewShop.cards,
						champion = previewShop.champion,
						classButtons = previewButtons,
					},
					sourceAlways = { outfits = sourceAlways },
					release1 = { shown = release1 },
					priceHeld = { champion = heldChampion },
				},
			})
		end)
	end)
end

-- The Champion row as the player sees it, the probe's own product info and the room's hat and cape cards (C151 Price
-- and Once), with the price hold as the control.
local function bundleReading(): string
	return drive(function(): string
		return restoring(function(): string
			local d = deps :: Deps
			local state = saleState()
			local info = productInfo()
			closeAll()
			setPreview(false)
			openPanel(PANELS.Shop)
			waitPrice(state)
			local row = championRow()
			local icons: { [string]: string } = {}
			for _, name in BUNDLE_ICONS do
				local icon = if row then row:FindFirstChild(name) else nil
				icons[name] = if icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton"))
					then icon.Image
					else ""
			end
			local real: { [string]: any } = {
				shown = onScreen(row),
				title = textOf(find(row, "Title")),
				description = textOf(find(row, "Description")),
				label = textOf(find(row, "BuyButton")),
				icons = icons,
			}
			d.HoldPrices(true)
			task.wait(SETTLE)
			local heldShown = onScreen(championRow())
			d.HoldPrices(false)
			waitPrice(state)
			local releasedShown = onScreen(championRow())
			local roomOpen = openRoom()
			real.roomOpen = roomOpen
			if roomOpen then
				local pack = bundlePack()
				for _, slot in { HEAD_SLOT, CAPE_SLOT } do
					local item = packItem(pack, slot)
					local rows = chipRows(slot)
					real[string.lower(slot)] = {
						id = if item then item.Id else "",
						shown = item ~= nil and table.find(rows.shown, item.Id) ~= nil,
						locked = item ~= nil and table.find(rows.locked, item.Id) ~= nil,
					}
				end
			end
			return encode({
				ok = roomOpen,
				state = state,
				probe = {
					ok = info ~= nil,
					price = if info then info.PriceInRobux else nil,
					name = if info then info.Name else nil,
					description = if info then info.Description else nil,
					icon = if info then info.IconImageAssetId else nil,
				},
				real = real,
				control = { heldShown = heldShown, releasedShown = releasedShown },
			})
		end)
	end)
end

-- One outfit card in the open room: its line, its button, and the sheet that button opens.
local function readOutfit(pack: any): { [string]: any }
	local w = room()
	local outfit = packItem(pack, OUTFIT_SLOT)
	local entry: { [string]: any } = { key = pack.Key, id = if outfit then outfit.Id else "" }
	local card = if outfit then cardFor(outfit.Id) else nil
	entry.card = card ~= nil
	if not outfit or not card then
		return entry
	end
	entry.locked = onScreen(find(card, "Icon.Lock"))
	w._Act("Card", outfit.Id)
	local bar = find(panel(PANELS.Locker), "WardrobeList.ActionBar")
	local wantLine = string.format(
		ROOM_COPY.SourceKitLine,
		outfit.Rarity,
		string.format(KIT_COPY.ComesWith, pack.Name)
	)
	entry.line = textOf(find(bar, "ItemLine"))
	entry.lineOk = entry.line == string.lower(wantLine)
	local main = find(bar, "MainButton")
	entry.main = onScreen(main)
	entry.mainLabel = textOf(main)
	entry.mainOk = entry.mainLabel == string.lower(string.format(ROOM_COPY.OfferButton, pack.Name))
	w._Act("Main")
	task.wait(POLL)
	local sheet = find(panel(PANELS.Locker), "WardrobeOffer")
	local d = deps :: Deps
	entry.offerShown = onScreen(sheet)
	entry.offerSource = if sheet then sheet:GetAttribute(ATTR.OfferSource) else nil
	entry.offerId = if sheet then sheet:GetAttribute(ATTR.OfferId) else nil
	entry.filled = d.OfferKey() == pack.Key
		and textOf(find(sheet, "OfferName")) == string.lower(pack.Name)
	entry.gemButton = textOf(find(sheet, "PriceRow.GemButton"))
	entry.offerOk = entry.offerShown
		and entry.offerSource == META.Wardrobe.OfferSources.Kit
		and entry.offerId == pack.Key
		and entry.filled
	w.HideOffer()
	return entry
end

local function roomOutfit(): string
	return drive(function(): string
		local w = room()
		local devSale = devSaleOn()
		local roomOpen = openRoom()
		local outfits = {}
		local allOk = roomOpen
		if roomOpen then
			local all = chipCards(OUTFIT_SLOT)
			for _, key in PRODUCTS.ClassKitOrder do
				local entry = readOutfit(PRODUCTS.Packs[key])
				table.insert(outfits, entry)
				allOk = allOk
					and entry.card == true
					and entry.lineOk == true
					and entry.main == true
					and entry.mainOk == true
					and entry.offerOk == true
			end
			allOk = allOk and all >= #PRODUCTS.ClassKitOrder
			w._Act("TrayRemove", OUTFIT_SLOT)
		end
		-- The control: the Release 1 filter (owned only) leaves no locked outfit.
		local controlCards = -1
		if roomOpen then
			w._SetSourceRule(RULE_RELEASE1)
			local _, lockedUnder = chipCards(OUTFIT_SLOT)
			controlCards = lockedUnder
			w._SetSourceRule(nil)
		end
		closeAll()
		-- A class card's Kit button opens the same sheet, and the room's Close goes back to the Classes hall.
		local d = deps :: Deps
		openPanel(PANELS.Classes)
		d.PressClassKit(FROM_CLASS)
		local fromKey = "ClassKit_" .. FROM_CLASS
		local landed = waitFor(OPEN_TIMEOUT, function()
			return roomState() == "Open" and d.OfferKey() == fromKey
		end)
		local sheet = find(panel(PANELS.Locker), "WardrobeOffer")
		local fromClasses = {
			landed = landed,
			offerSource = if sheet then sheet:GetAttribute(ATTR.OfferSource) else nil,
			offerId = if sheet then sheet:GetAttribute(ATTR.OfferId) else nil,
			openedFrom = if sheet then sheet:GetAttribute(ATTR.OpenedFrom) else nil,
			returnedTo = "",
		}
		if landed then
			w._Act("TrayRemove", OUTFIT_SLOT)
			w._Act("Close")
			waitFor(CLOSE_TIMEOUT + SETTLE, function()
				return roomState() == "Closed" and d.OpenName() == PANELS.Classes
			end)
			fromClasses.returnedTo = d.OpenName() or ""
		end
		closeAll()
		local fromOk = landed
			and fromClasses.offerSource == META.Wardrobe.OfferSources.Kit
			and fromClasses.offerId == fromKey
			and fromClasses.openedFrom == "Classes"
			and fromClasses.returnedTo == PANELS.Classes
		-- No product-only row counts toward the Index (MetaUI's rule: InIndex ~= false).
		local productOnly, inIndex = 0, 0
		for _, row in COS.List do
			if row.ProductOnly then
				productOnly += 1
				if row.InIndex ~= false then
					inIndex += 1
				end
			end
		end
		local controlFailed = controlCards == 0
		return encode({
			ok = devSale and allOk and fromOk and inIndex == 0 and controlFailed,
			devSale = devSale,
			real = {
				roomOpen = roomOpen,
				outfits = outfits,
				fromClasses = fromClasses,
				productOnly = productOnly,
				inIndex = inIndex,
			},
			control = { rule = RULE_RELEASE1, outfitCards = controlCards },
			controlFailed = controlFailed,
		})
	end)
end

-- The Champion Hat or Cape in the room.
local function champion(slot: string): string
	return drive(function(): string
		local w = room()
		local pack = PRODUCTS.Packs[PRODUCTS.BundleKey]
		local item = packItem(pack, slot)
		local v = view()
		local onOffer = ClassKits.OfferAvailable(pack.Key, v, kitFlags())
		local owned = item ~= nil and owns(item.Id)
		local roomOpen = openRoom()
		local real: { [string]: any } = { roomOpen = roomOpen, onOffer = onOffer, owned = owned }
		local controlCards = -1
		if roomOpen and item then
			chipCards(slot)
			real.shown = cardFor(item.Id) ~= nil
			real.shownOk = real.shown == (onOffer or owned)
			-- Under the line rule the card is there whatever the sale: its line and its button.
			w._SetSourceRule(RULE_SOURCE_ALWAYS)
			chipCards(slot)
			real.lineRuleShown = cardFor(item.Id) ~= nil
			if real.lineRuleShown then
				w._Act("Card", item.Id)
				local bar = find(panel(PANELS.Locker), "WardrobeList.ActionBar")
				real.line = textOf(find(bar, "ItemLine"))
				real.lineOk = real.line
					== string.lower(string.format(KIT_COPY.ComesWith, pack.Name))
				local main = find(bar, "MainButton")
				real.mainLabel = textOf(main)
				real.mainOk = onScreen(main)
					and real.mainLabel
						== string.lower(string.format(ROOM_COPY.OfferButton, pack.Name))
				w._Act("TrayRemove", slot)
			end
			w._SetSourceRule(RULE_RELEASE1)
			chipCards(slot)
			controlCards = if cardFor(item.Id) then 1 else 0
			w._SetSourceRule(nil)
		end
		closeAll()
		local controlFailed = controlCards == 0
		return encode({
			ok = roomOpen
				and real.shownOk == true
				and real.lineOk == true
				and real.mainOk == true
				and controlFailed,
			slot = slot,
			id = if item then item.Id else "",
			real = real,
			control = { rule = RULE_RELEASE1, cards = controlCards },
			controlFailed = controlFailed,
		})
	end)
end

local function unpromptedReading(): string
	-- The control: the same watcher on a scratch surface, shown by code with no input, must count it.
	local counted: { Event } = {}
	local gui = Instance.new("ScreenGui")
	gui.Name = "VW_KitProbeScratch"
	gui.ResetOnSpawn = false
	local surface = Instance.new("Frame")
	surface.Name = "Surface"
	surface.BackgroundTransparency = 1
	surface.Size = UDim2.fromOffset(0, 0)
	surface.Visible = false
	surface.Parent = gui
	gui.Parent = player:FindFirstChildOfClass("PlayerGui")
	watch(surface, "Scratch", counted, noInput)
	watched -= 1 -- the scratch surface is not one of the game's
	surface.Visible = true
	task.wait(POLL)
	gui:Destroy()
	local controlFailed = #counted == 1
	return encode({
		ok = #unprompted == 0 and watched > 0 and controlFailed,
		real = { count = #unprompted, watched = watched, events = recentEvents() },
		control = { counted = #counted },
		controlFailed = controlFailed,
	})
end

-- ─── Run ───────────────────────────────────────────────────────────────────

local READINGS: { [string]: () -> string } = {
	Shelf = shelf,
	Bundle = bundleReading,
	RoomOutfit = roomOutfit,
	RoomHead = function(): string
		return champion("Head")
	end,
	RoomCape = function(): string
		return champion("Cape")
	end,
	Unprompted = unpromptedReading,
}

-- Every answer carries its evidence id: MetaHarness's clientEvidence keeps only a reading whose id matches. The id
-- is "C150" .. the reading's name unless a second argument names it (Shelf's "C150ShelfSale", Bundle's "C151Price").
local function run(id: unknown, tag: unknown): string
	local name = tostring(id)
	local evidence = if type(tag) == "string" then tag else "C150" .. name
	local reading = if type(id) == "string" then READINGS[id] else nil
	if not reading then
		return encode({ id = evidence, ok = false, why = "unknown reading " .. name })
	end
	if not room() then
		return encode({
			id = evidence,
			ok = false,
			why = "the dressing room is off (Theme.Wardrobe.Enabled)",
		})
	end
	local ok, result = pcall(reading)
	if not ok then
		return encode({ id = evidence, ok = false, why = tostring(result) })
	end
	local decoded, out = pcall(HttpService.JSONDecode, HttpService, result)
	if not decoded or type(out) ~= "table" then
		return encode({ id = evidence, ok = false, why = "the reading did not encode" })
	end
	out.id = evidence
	return encode(out)
end

function KitProbe.Init(tools: Deps)
	assert(Config.IsStudio, "KitProbe runs in Studio only")
	deps = tools
	-- The player's input: a tap, click or key, or a prompt trigger. A station opens its panel from its prompt's
	-- Triggered, and a trigger is input even when no InputBegan reaches this script (the Studio MCP's E).
	local function markInput()
		lastInputAt = os.clock()
	end
	UserInputService.InputBegan:Connect(markInput)
	ProximityPromptService.PromptTriggered:Connect(markInput)
	ProximityPromptService.PromptButtonHoldBegan:Connect(markInput)
	watchSurfaces()
	if not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
end

return KitProbe
