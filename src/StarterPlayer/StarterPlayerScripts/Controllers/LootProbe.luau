--!strict
--[[
	LootProbe (client, Studio only)
	===============================
	The client half of C135, Slice 12's loot (roblox-architect-slice12-loot.md, Checks marks 8, 9 and 10); its server
	half is ServerStorage.VoxelTest.LootHarness, after t135Begin. No remote reaches the harness, so the walkthrough
	carries each answer across, as the other probes do:
	  Client chunk: return game.Players.LocalPlayer.PlayerScripts.Controllers.LootProbe.Run:Invoke("C135Sheet")
	  Server chunk: call:Invoke("clientEvidence", { id = "C135Sheet", json = <the string above> })
	MetaUI.Init loads it under Config.IsStudio and Theme.KitArt.Enabled and hands it Rewards, Open, Close, OpenName and
	IndexPage. Each reading runs its control first and returns JSON { id, ok, control = { failed }, real }; it resets
	every override it used and closes a panel or a reveal it opened. A reading that cannot run says so in why. It moves
	no currency and sends nothing: the sheet's Buy buttons are inert in the Workshop view, and reveals are previews.
	  "C135Sheet"   (mark 10) in the hub, the policy allowed: control MetaUI._Test().SetSheetBreak("OneDecimal") (the
	                Gem sheet's chances in one decimal differ from Percent). Then for each chest card: its SeeItemsButton
	                shown and at least TouchMin px, the odds header Crates.Copy.OddsHeaderMore; its sheet shown with one
	                ItemOddsRow_<Id> for each LootRules.Table entry in that order, each Chance Meta.Wardrobe.Copy.Percent
	                of the entry, its icon Cos_<Id>, Owned shown exactly when owned, no Buy button, and the title, pity
	                line and note from Crates.Copy. Then the Workshop view (MetaUI._Test().WorkshopView, no server
	                change): BlockedNote shown and OpenButton hidden on both cards; the Workshop title and note; each row
	                not owned with a Buy button of at least TouchMin px reading Copy.WorkshopButton with its price (this
	                week's featured row at its Store price, else LootRules.WorkshopOffer), each owned row Owned with no
	                button, and no Chance. The control counts only rows that exist, so a sheet that never built cannot
	                pass for it. real carries each chest's ids and chances and each row's Workshop price as the record;
	                the harness's Sheet mark takes ok and the control (the client's LootRules is the server's module
	                over the same Config, and marks 2 and 7 hold the server's answers against APPROVED_ODDS and
	                APPROVED_WORKSHOP)
	  "C135Index"   (mark 8) in the hub: control LootRules.IndexEntries("KillFx") over a fixture List with KillFx_Poof
	                moved to Aura (not 6). Then every page's entries against APPROVED_ENTRIES (real carries the id lists
	                for the harness to hold against IndexService.Entries), no Outfit or Season page listed, and in the
	                open Index panel each listed page's tab shown with "found/total", each unlisted one's hidden or
	                missing, and each page's PageReward by the rule: the next tier's "Find n of m", else Copy.RewardsClaimed
	                short of every entry, else "Page complete"; KillFx's Progress line. The Head page must read
	                Copy.RewardsClaimed (t135Begin claims both Head tiers while fewer than all 15 are found), so that
	                leg of the rule is always exercised
	  "C135Reveal"  (mark 9) in the hub, on the hand-turned clock (Rewards._TestApi, ChestCutscene._Seek and _Snapshot):
	                control ChestCutscene._SetBreak("NoFxReveal"): no roll makes an effect instance at RarityPop + AT_POP.
	                Then KillFx_Thunder, WinFx_Beam, Aura_Ember and Trail_Storm (Gem) and KillFx_Poof (Wood): the frames
	                before LidOpen equal the roll's own NoFxReveal baseline, taken straight before it (baselineOf; fix
	                round 1, R2-S12-REVEAL: one baseline per chest, taken first, read what the reveal before it had left
	                on the camera), a differing frame named with its first differing line, and nothing of the effect
	                reveal is there before the lid; at RarityPop + AT_POP the effect is where decision 8 puts it (a KillFx
	                holder within KILL_SLACK of the chest's base plus its template offset, a WinFx or Aura on the rig,
	                the trail on the wisp with its template's texture and width, the wisp moving at least WISP_MOVE in
	                WISP_GAP), the card from its v7 cell (or CosFx.CardImage when there is no cell); a KillFx or WinFx
	                plays again at its ReplaySeconds; CosmeticFx's live sum within its cap at every SAMPLE_GAP; after the
	                close no CosFx_ instance on Terrain or the stage, no wisp, room 0 and the town's scene back within
	                CLOSE_WAIT. Head_PrismHalo keeps its stand and has no effect reveal
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CosFx = require(Shared:WaitForChild("CosFx"))
local IconRects = require(Shared:WaitForChild("IconRects"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local LootRules = require(Shared:WaitForChild("LootRules"))
local Progression = require(Shared:WaitForChild("Progression"))
local Theme = require(Shared:WaitForChild("Theme"))
local ChestCutscene = require(script.Parent:WaitForChild("ChestCutscene"))
local CosmeticFx = require(script.Parent:WaitForChild("CosmeticFx"))
local Meta = require(script.Parent:WaitForChild("Meta"))
local MetaUI = require(script.Parent:WaitForChild("MetaUI"))
local WalletDisplay = require(script.Parent:WaitForChild("WalletDisplay"))

local player = Players.LocalPlayer
local META = Config.Meta
local COPY: any = (META.Crates :: any).Copy -- the gated Slice 12 rows: nil with Theme.KitArt off
local INDEX: any = META.Index
local PERCENT = META.Wardrobe.Copy.Percent
local TIMES = Theme.Cutscene.Times
local FX_REVEAL = Theme.Cutscene.Effects.FxReveal
local REPLAY_SECONDS: { [string]: number } = FX_REVEAL.ReplaySeconds
local WISP_NAME: string = FX_REVEAL.Trail.WispName
local PREFIX = Theme.Fx.Cos.Prefix
local KILL_PREFIX = PREFIX .. "Kill_" -- a KillFx holder CosmeticFx puts on Terrain: Kill_<token>_<template child>
local ROOM_SCENE = "Room" -- CosmeticFx's scene while the camera is away (the room and the chest reveal)
local ROOT_NAME = "HumanoidRootPart" -- the wisp's marker part
local KILL_SLOT, WIN_SLOT, AURA_SLOT, TRAIL_SLOT = "KillFx", "WinFx", "Aura", "DropTrail"
local TRAIL_NAME = Theme.Wardrobe.Wear.Trail.Name
local TOUCH_MIN = Theme.Kit.TouchMin
local POLICY_ATTRIBUTE = "PaidRandomAllowed"
local CRATES_PANEL = "CratesPanel"
local INDEX_PANEL = "IndexPanel"
local SHEET_NAME = "ItemsSheet"
local ROW_PREFIX = "ItemOddsRow_"
local STAGE_ITEM = "CutsceneItem" -- ChestCutscene's rising item Model
-- The approved Index (the P gate, O1 and S0, Aiden 2026-11-16): entries per page. It changes only with Aiden's picks,
-- together with LootHarness's APPROVED_* and MetaHarness's INDEX_ALL_TOTAL.
local APPROVED_ENTRIES: { [string]: number } = {
	Classes = 8,
	Head = 15,
	NameColor = 5,
	Title = 6,
	Frame = 4,
	KillMessage = 5,
	DropTrail = 10,
	Cape = 12,
	KillFx = 6,
	Aura = 5,
	WinFx = 5,
	All = 81,
}
local UNLISTED_PAGES = { "Outfit" } -- O1: no Outfit page
local CLAIMED_PAGE = "Head" -- the page whose tiers t135Begin claims short of every entry (Copy.RewardsClaimed)
local CONTROL_MOVE = { Id = "KillFx_Poof", To = "Aura" } -- C135Index's control fixture: one KillFx row moved
-- C135Reveal's rolls (the Checks table), and the hat that keeps its stand.
local REVEAL_CASES: { { Crate: string, Id: string } } = {
	{ Crate = "Gem", Id = "KillFx_Thunder" },
	{ Crate = "Gem", Id = "WinFx_Beam" },
	{ Crate = "Gem", Id = "Aura_Ember" },
	{ Crate = "Gem", Id = "Trail_Storm" },
	{ Crate = "Wood", Id = "KillFx_Poof" },
}
local STAND_CASE = { Crate = "Gem", Id = "Head_PrismHalo" }
-- Waits and tolerances for the readings (test code: none of these is a game tunable).
local PRE_SHARES = { 0.1, 0.35, 0.6, 0.85, 0.99 } -- of Times.LidOpen: frames before the lid
local AT_POP = 0.3 -- seconds past RarityPop an effect is read
local KILL_SLACK = 0.5 -- studs
local WISP_GAP = 0.5 -- seconds between the wisp's two readings
local WISP_MOVE = 1 -- studs it must move in WISP_GAP
local REPLAY_SLACK = 0.05 -- seconds past a replay's time
local SAMPLE_GAP = 0.1
local CLOSE_WAIT = 0.5 -- seconds after the close for the town to come back
local EPSILON = 0.001

type Tools = {
	Rewards: any,
	Open: (name: string) -> (),
	Close: () -> (),
	OpenName: () -> string?,
	IndexPage: (pageId: string) -> (),
}

local LootProbe = {}

local tools: Tools? = nil

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function encode(out: { [string]: any }): string
	local ok, json = pcall(HttpService.JSONEncode, HttpService, out)
	return if ok then json else HttpService:JSONEncode({ ok = false, why = "encode failed" })
end

local function vector(value: Vector3?): { number }?
	return if value then { value.X, value.Y, value.Z } else nil
end

local function textOf(inst: Instance?): string?
	return if inst and (inst:IsA("TextLabel") or inst:IsA("TextButton")) then inst.Text else nil
end

local function shown(inst: Instance?): boolean
	return inst ~= nil and inst:IsA("GuiObject") and inst.Visible
end

-- A button's smaller side on screen, in px.
local function sidePx(inst: Instance?): number
	if not inst or not inst:IsA("GuiObject") then
		return 0
	end
	return math.min(inst.AbsoluteSize.X, inst.AbsoluteSize.Y)
end

local function panelsGui(): Instance?
	local gui = player:FindFirstChildOfClass("PlayerGui")
	return if gui then gui:FindFirstChild("HubPanels") else nil
end

local function panel(name: string): Instance?
	local root = panelsGui()
	return if root then root:FindFirstChild(name) else nil
end

local function owned(id: string): boolean
	local v = Meta.Get()
	return v ~= nil and v.Owned.Cosmetics[id] == true
end

-- In the hub with no match, reveal or room, and the Slice 12 rows on: else why not.
local function hubWhy(): string?
	if player:GetAttribute("Mode") ~= nil then
		return "runs in the hub, not in a match"
	elseif ChestCutscene.Debug().Playing then
		return "a chest reveal is playing"
	elseif not COPY or not KitAssets.Enabled() then
		return "the Slice 12 rows or KitAssets are off"
	elseif not Meta.Get() then
		return "no profile view yet"
	end
	return nil
end

-- Opens a panel through MetaUI, unless it is the open one; true when this reading opened it.
local function ensurePanel(name: string): boolean
	local t = tools :: Tools
	if t.OpenName() == name then
		return false
	end
	t.Open(name)
	return true
end

-- The sheet's rows in their LayoutOrder, by id.
local function sheetRows(): ({ string }, { [string]: Instance })
	local sheet = panel(CRATES_PANEL)
	local list = if sheet then sheet:FindFirstChild(SHEET_NAME) else nil
	list = if list then list:FindFirstChild("List") else nil
	local rows: { GuiObject } = {}
	local byId: { [string]: Instance } = {}
	for _, child in if list then list:GetChildren() else {} do
		if child:IsA("GuiObject") and string.sub(child.Name, 1, #ROW_PREFIX) == ROW_PREFIX then
			table.insert(rows, child)
			byId[string.sub(child.Name, #ROW_PREFIX + 1)] = child
		end
	end
	table.sort(rows, function(a: GuiObject, b: GuiObject): boolean
		return a.LayoutOrder < b.LayoutOrder
	end)
	local ids: { string } = {}
	for _, row in rows do
		table.insert(ids, string.sub(row.Name, #ROW_PREFIX + 1))
	end
	return ids, byId
end

local function crateCard(crateId: string): Instance?
	local crates = panel(CRATES_PANEL)
	return if crates then crates:FindFirstChild("CrateCard_" .. crateId, true) else nil
end

-- The chests whose cards show (a seasonal row has none under S0).
local function cardCrates(): { string }
	local out: { string } = {}
	for _, crateId in META.Crates.Order do
		if shown(crateCard(crateId)) then
			table.insert(out, crateId)
		end
	end
	return out
end

local function refundRange(crate: any): string
	local low, high = math.huge, 0
	for _, amount in crate.Refund do
		low, high = math.min(low, amount), math.max(high, amount)
	end
	return WalletDisplay.Format(low) .. "-" .. WalletDisplay.Price(crate.Currency, high)
end

-- What the Workshop should ask for an item: this week's featured row at its Store price, else the rules' offer.
local function expectedPrice(id: string): { Currency: string, Price: number }?
	local v = Meta.Get()
	local store = if v then v.Store else nil
	if store and store.FeaturedOfferId == id then
		for _, o in META.Store.Rotation do
			if o.OfferId == id then
				return { Currency = o.Currency, Price = o.Price }
			end
		end
	end
	local row = META.Cosmetics.Rows[id]
	local offer = if row
		then LootRules.WorkshopOffer(row, false, workspace:GetServerTimeNow())
		else nil
	return if offer then { Currency = offer.Currency, Price = offer.Price } else nil
end

-- ─── C135Sheet ─────────────────────────────────────────────────────────────

local function sheetHeader(fails: { string }, crateId: string, title: string, note: string)
	local crates = panel(CRATES_PANEL)
	local sheet = if crates then crates:FindFirstChild(SHEET_NAME) else nil
	local crate = META.Crates.Rows[crateId]
	if not shown(sheet) then
		table.insert(fails, crateId .. ": the sheet did not show")
		return
	end
	local s = sheet :: Instance
	local wantTitle = string.format(title, crate.Name)
	if textOf(s:FindFirstChild("Title")) ~= wantTitle then
		table.insert(fails, crateId .. ": title " .. tostring(textOf(s:FindFirstChild("Title"))))
	end
	local wantPity =
		string.format(COPY.SheetPity, crate.PityMinRarity, crate.PityAt, refundRange(crate))
	if textOf(s:FindFirstChild("PityLine")) ~= wantPity then
		table.insert(
			fails,
			crateId .. ": pity line " .. tostring(textOf(s:FindFirstChild("PityLine")))
		)
	end
	if textOf(s:FindFirstChild("Note")) ~= note then
		table.insert(fails, crateId .. ": note " .. tostring(textOf(s:FindFirstChild("Note"))))
	end
	local close = s:FindFirstChild("CloseButton")
	if sidePx(close) < TOUCH_MIN then
		table.insert(fails, crateId .. ": CloseButton under " .. TOUCH_MIN .. " px")
	end
end

-- One chest's sheet in the chances view: rows, order, chances, icons and owned marks.
local function chanceRead(fails: { string }, crateId: string): { [string]: any }
	local test = MetaUI._Test()
	local card = crateCard(crateId)
	local see = if card then card:FindFirstChild("SeeItemsButton") else nil
	if not shown(see) or sidePx(see) < TOUCH_MIN then
		table.insert(fails, crateId .. ": SeeItemsButton hidden or under " .. TOUCH_MIN .. " px")
	end
	local header = if card then card:FindFirstChild("Header", true) else nil
	if textOf(header) ~= COPY.OddsHeaderMore then
		table.insert(fails, crateId .. ": odds header " .. tostring(textOf(header)))
	end
	test.OpenItems(crateId)
	sheetHeader(fails, crateId, COPY.SheetTitle, COPY.SheetNote)
	local entries = LootRules.Table(crateId)
	local ids, byId = sheetRows()
	local chances: { [string]: number } = {}
	if #ids ~= #entries then
		table.insert(
			fails,
			string.format("%s: %d rows, the rules list %d", crateId, #ids, #entries)
		)
	end
	for index, entry in entries do
		chances[entry.Id] = entry.Chance
		local row = byId[entry.Id]
		if ids[index] ~= entry.Id then
			table.insert(
				fails,
				string.format(
					"%s: row %d is %s, wants %s",
					crateId,
					index,
					tostring(ids[index]),
					entry.Id
				)
			)
		end
		if row then
			local want = string.format(PERCENT, entry.Chance)
			if
				textOf(row:FindFirstChild("Chance")) ~= want
				or not shown(row:FindFirstChild("Chance"))
			then
				table.insert(
					fails,
					string.format(
						"%s: %s chance %s, wants %s",
						crateId,
						entry.Id,
						tostring(textOf(row:FindFirstChild("Chance"))),
						want
					)
				)
			end
			local icon = row:FindFirstChild("Icon")
			if not icon or icon:GetAttribute("IconKey") ~= "Cos_" .. entry.Id then
				table.insert(fails, crateId .. ": " .. entry.Id .. " icon key")
			end
			if shown(row:FindFirstChild("Owned")) ~= owned(entry.Id) then
				table.insert(fails, crateId .. ": " .. entry.Id .. " owned mark")
			end
			if shown(row:FindFirstChild("BuyButton")) then
				table.insert(
					fails,
					crateId .. ": " .. entry.Id .. " shows a Buy button outside the Workshop"
				)
			end
		end
	end
	return { rows = #ids, ids = ids, chances = chances }
end

-- One chest's sheet in the Workshop view: prices, Buy buttons and owned rows.
local function workshopRead(fails: { string }, crateId: string): { [string]: any }
	local test = MetaUI._Test()
	local card = crateCard(crateId)
	if
		not shown(card and card:FindFirstChild("BlockedNote"))
		or shown(card and card:FindFirstChild("OpenButton"))
	then
		table.insert(fails, crateId .. ": Workshop view, BlockedNote not shown or OpenButton shown")
	end
	test.OpenItems(crateId)
	if test.SheetState().mode ~= "Workshop" then
		table.insert(fails, crateId .. ": the sheet is not in Workshop mode")
	end
	sheetHeader(fails, crateId, COPY.WorkshopTitle, COPY.WorkshopNote)
	local _, byId = sheetRows()
	local prices: { [string]: any } = {}
	for _, entry in LootRules.Table(crateId) do
		local row = byId[entry.Id]
		local buy = if row then row:FindFirstChild("BuyButton") else nil
		local want = expectedPrice(entry.Id)
		prices[entry.Id] = if want then { currency = want.Currency, price = want.Price } else false
		if not row then
			table.insert(fails, crateId .. ": no Workshop row for " .. entry.Id)
		elseif owned(entry.Id) then
			if shown(buy) or not shown(row:FindFirstChild("Owned")) then
				table.insert(
					fails,
					crateId .. ": " .. entry.Id .. " owned, yet not read Owned with no button"
				)
			end
		elseif not want then
			table.insert(fails, crateId .. ": " .. entry.Id .. " has no Workshop offer")
		else
			local text =
				string.format(COPY.WorkshopButton, WalletDisplay.Price(want.Currency, want.Price))
			if not shown(buy) or textOf(buy) ~= text then
				table.insert(
					fails,
					string.format(
						"%s: %s Buy %s, wants %s",
						crateId,
						entry.Id,
						tostring(textOf(buy)),
						text
					)
				)
			end
			if sidePx(buy) < TOUCH_MIN then
				table.insert(
					fails,
					crateId .. ": " .. entry.Id .. " Buy button under " .. TOUCH_MIN .. " px"
				)
			end
		end
		if row and shown(row:FindFirstChild("Chance")) then
			table.insert(fails, crateId .. ": " .. entry.Id .. " shows a chance in the Workshop")
		end
	end
	return prices
end

local function c135Sheet(): string
	local why = hubWhy()
	if why then
		return encode({ ok = false, why = "C135Sheet " .. why })
	end
	if player:GetAttribute(POLICY_ATTRIBUTE) ~= true then
		return encode({
			ok = false,
			why = "C135Sheet reads the chances with the policy allowed (t135Policy { allowed = true })",
		})
	end
	local test = MetaUI._Test()
	local opened = ensurePanel(CRATES_PANEL)
	-- The control: one decimal, as the cards read before Slice 12, must not pass for Percent.
	test.SetSheetBreak("OneDecimal", true)
	test.OpenItems("Gem")
	local _, controlRows = sheetRows()
	local differs, missingRows = 0, 0
	for _, entry in LootRules.Table("Gem") do
		local row = controlRows[entry.Id]
		if not row then
			missingRows += 1 -- a row that never built proves nothing about the format
		elseif textOf(row:FindFirstChild("Chance")) ~= string.format(PERCENT, entry.Chance) then
			differs += 1
		end
	end
	test.SetSheetBreak("OneDecimal", false)
	test.CloseItems()
	local control =
		{ failed = missingRows == 0 and differs > 0, differs = differs, missing = missingRows }
	local fails: { string } = {}
	local crates = cardCrates()
	if #crates == 0 then
		table.insert(fails, "no chest card shows")
	end
	local chances: { [string]: any } = {}
	for _, crateId in crates do
		chances[crateId] = chanceRead(fails, crateId)
		test.CloseItems()
	end
	test.WorkshopView(true)
	local workshop: { [string]: any } = {}
	for _, crateId in crates do
		workshop[crateId] = workshopRead(fails, crateId)
		test.CloseItems()
	end
	test.WorkshopView(nil)
	test.CloseItems()
	if opened then
		(tools :: Tools).Close()
	end
	return encode({
		ok = control.failed and #fails == 0,
		control = control,
		real = { crates = chances, workshop = workshop, fails = fails, state = test.SheetState() },
	})
end

-- ─── C135Index ─────────────────────────────────────────────────────────────

-- The PageReward line the panel should show for a page, from the view (MetaUI's rule).
local function rewardWant(pageId: string, entries: { string }, found: number): string
	local v = Meta.Get()
	local page = INDEX.Pages[pageId]
	local claimed = if v then v.IndexClaimed[pageId] or 0 else 0
	for tier = claimed + 1, 2 do
		local r = page.Rewards[tier]
		if r then
			local need = Progression.IndexThreshold(#entries, tier)
			local ownRow = if r.Own then META.Cosmetics.Rows[r.Own] else nil
			local what = if r.Gems
				then string.format("+%d Gems", r.Gems)
				else (if ownRow then ownRow.Name else tostring(r.Own))
			return string.format("Find %d of %d: %s", need, #entries, what)
		end
	end
	return if found < #entries then COPY.RewardsClaimed else "Page complete"
end

local function c135Index(): string
	local why = hubWhy()
	if why then
		return encode({ ok = false, why = "C135Index " .. why })
	end
	-- The control: the real rule over a fixture List with one KillFx row moved to Aura must not count 6.
	local list: { any } = {}
	for _, row in META.Cosmetics.List do
		if row.Id == CONTROL_MOVE.Id then
			local moved = table.clone(row) :: any
			moved.Slot = CONTROL_MOVE.To
			table.insert(list, moved)
		else
			table.insert(list, row)
		end
	end
	local controlCount = #LootRules.IndexEntries("KillFx", { List = list })
	local control = { failed = controlCount ~= APPROVED_ENTRIES.KillFx, killFx = controlCount }
	local fails: { string } = {}
	local now = workspace:GetServerTimeNow()
	local v = Meta.Get() :: { [string]: any }
	local entries: { [string]: { string } } = {}
	local counts: { [string]: number } = {}
	local listed: { string } = {}
	for _, pageId in INDEX.Order do
		local ids = LootRules.IndexEntries(pageId)
		entries[pageId] = ids
		counts[pageId] = #ids
		if LootRules.IndexListed(pageId, now) then
			table.insert(listed, pageId)
		end
	end
	for pageId, want in APPROVED_ENTRIES do
		if counts[pageId] ~= want then
			table.insert(
				fails,
				string.format(
					"%s has %s entries, approved %d",
					pageId,
					tostring(counts[pageId]),
					want
				)
			)
		end
		if not table.find(listed, pageId) then
			table.insert(fails, pageId .. " is not listed")
		end
	end
	local seasonPrefix: string? = INDEX.SeasonPagePrefix
	for _, pageId in listed do
		if table.find(UNLISTED_PAGES, pageId) then
			table.insert(fails, pageId .. " is listed")
		end
		if seasonPrefix and string.sub(pageId, 1, #seasonPrefix) == seasonPrefix then
			table.insert(fails, pageId .. " is listed (S0: no season)")
		end
		if not APPROVED_ENTRIES[pageId] then
			table.insert(fails, pageId .. " is listed and not approved")
		end
	end
	local t = tools :: Tools
	local opened = ensurePanel(INDEX_PANEL)
	local index = panel(INDEX_PANEL)
	local tabs: { [string]: any } = {}
	local rewards: { [string]: string } = {}
	local claimedShown: { string } = {}
	for _, pageId in INDEX.Order do
		local tab = if index then index:FindFirstChild(pageId .. "Tab", true) else nil
		local ids = entries[pageId]
		local found = 0
		for _, id in ids do
			if v.Owned.Classes[id] == true or v.Owned.Cosmetics[id] == true then
				found += 1
			end
		end
		local isListed = table.find(listed, pageId) ~= nil
		local count = textOf(tab and tab:FindFirstChild("Count"))
		tabs[pageId] = { shown = shown(tab), count = count }
		if isListed and (not shown(tab) or count ~= string.format("%d/%d", found, #ids)) then
			table.insert(fails, pageId .. ": tab missing, hidden or counting " .. tostring(count))
		elseif not isListed and shown(tab) then
			table.insert(fails, pageId .. ": an unlisted page's tab shows")
		end
		if isListed then
			t.IndexPage(pageId)
			local reward = if index then index:FindFirstChild("PageReward", true) else nil
			local text = textOf(if reward then reward:FindFirstChild("Text") else nil)
			local want = rewardWant(pageId, ids, found)
			rewards[pageId] = tostring(text)
			if text ~= want then
				table.insert(
					fails,
					string.format("%s: PageReward %s, wants %s", pageId, tostring(text), want)
				)
			end
			if text == COPY.RewardsClaimed then
				table.insert(claimedShown, pageId)
			end
			if pageId == "KillFx" then
				local progress = index and index:FindFirstChild("Progress", true)
				local line = textOf(progress and progress:FindFirstChild("Text"))
				local wantLine =
					string.format("%s: %d / %d found", INDEX.Pages.KillFx.Name, found, #ids)
				if line ~= wantLine then
					table.insert(
						fails,
						"KillFx Progress " .. tostring(line) .. ", wants " .. wantLine
					)
				end
			end
		end
	end
	t.IndexPage(INDEX.Order[1])
	if opened then
		t.Close()
	end
	-- Mark 8's "Rewards claimed" leg must have been read, not only matched where it never applied.
	if not table.find(claimedShown, CLAIMED_PAGE) then
		table.insert(
			fails,
			CLAIMED_PAGE
				.. ": Rewards claimed never shown (t135Begin claims both tiers; fewer than all entries found)"
		)
	end
	return encode({
		ok = control.failed and #fails == 0,
		control = control,
		real = {
			entries = entries,
			counts = counts,
			listed = listed,
			tabs = tabs,
			rewards = rewards,
			rewardsClaimed = claimedShown,
			claimed = v.IndexClaimed,
			fails = fails,
		},
	})
end

-- ─── C135Reveal ────────────────────────────────────────────────────────────

-- The KillFx holders CosmeticFx put straight under Terrain.
local function killHolders(): { Attachment }
	local out: { Attachment } = {}
	for _, inst in workspace.Terrain:GetChildren() do
		if inst:IsA("Attachment") and string.sub(inst.Name, 1, #KILL_PREFIX) == KILL_PREFIX then
			table.insert(out, inst)
		end
	end
	return out
end

-- Every CosFx_ instance on Terrain and on the stage (under the camera while a reveal plays).
local function fxInstances(): (number, number)
	local terrain, stage = 0, 0
	for _, inst in workspace.Terrain:GetChildren() do
		if string.sub(inst.Name, 1, #PREFIX) == PREFIX then
			terrain += 1
		end
	end
	local camera = workspace.CurrentCamera
	for _, inst in if camera then camera:GetDescendants() else {} do
		if string.sub(inst.Name, 1, #PREFIX) == PREFIX then
			stage += 1
		end
	end
	return terrain, stage
end

-- CosmeticFx's own room-preview rows of a kind (a WinFx shot, an Aura entry): what this reveal asked it for, so a town
-- effect the rig's clone brought along never counts.
local function previewRows(kind: string): number
	local count = 0
	for _, row in CosmeticFx.Debug().entries do
		if row.room == true and row.kind == kind then
			count += 1
		end
	end
	return count
end

local function wispOnStage(): Instance?
	local camera = workspace.CurrentCamera
	return if camera then camera:FindFirstChild(WISP_NAME, true) else nil
end

-- What the reveal made, all told: KillFx holders, CosmeticFx's room previews and the wisp.
local function revealMade(): number
	return #killHolders() + CosmeticFx.Debug().room + (if wispOnStage() then 1 else 0)
end

local function preview(api: any, crateId: string, id: string): boolean
	local row = META.Cosmetics.Rows[id]
	if not row then
		return false
	end
	api.Close()
	api.SetProbe(true, nil)
	return api.Preview(crateId, row.Rarity, false, id) == true
end

-- The frames before the lid, as text, and the most of an effect reveal any of them held: its slot read, a KillFx
-- holder, a room preview or the wisp (0, since nothing reads the row before LidOpen).
local function preLid(): ({ string }, number)
	local frames: { string } = {}
	local early = 0
	for index, share in PRE_SHARES do
		ChestCutscene._Seek(TIMES.LidOpen * share)
		frames[index] = ChestCutscene._Snapshot()
		early = math.max(early, revealMade() + (if ChestCutscene.Debug().fx then 1 else 0))
	end
	return frames, early
end

-- The first line two snapshots differ in, "a <> b", or "none" (CutsceneProbe's C50 reading).
local function firstDifference(a: string, b: string): string
	local linesA, linesB = string.split(a, "\n"), string.split(b, "\n")
	for index = 1, math.max(#linesA, #linesB) do
		if linesA[index] ~= linesB[index] then
			return tostring(linesA[index]) .. " <> " .. tostring(linesB[index])
		end
	end
	return "none"
end

-- The first frame two pre-lid runs differ in, with its first differing line, or "none".
local function framesDifference(a: { string }, b: { string }): string
	for index, share in PRE_SHARES do
		if a[index] ~= b[index] then
			return string.format(
				"at %.2f s: %s",
				TIMES.LidOpen * share,
				firstDifference(a[index], b[index])
			)
		end
	end
	return "none"
end

-- A roll's own baseline: the same crate, rarity and id under NoFxReveal, straight before the roll, so no roll is held
-- against a state another roll left. Two pre-lid runs, the second kept. The first settles what the last reveal left in
-- state every reveal shares: RewardFx keeps RewardBloom and RewardGrade on the camera for the session (they are in
-- every frame), and a pulse's tween can lift them back to its peak after Stop cleared them, until the next Stop clears
-- them again. So the baseline and the roll each start from a Stop that came straight after frames short of the lid.
-- carried: where the settling run differed from the baseline, as a record (it is not a fail).
local function baselineOf(api: any, case: { Crate: string, Id: string }): ({ string }?, string)
	ChestCutscene._SetBreak("NoFxReveal", true)
	local runs: { { string } } = {}
	for pass = 1, 2 do
		if not preview(api, case.Crate, case.Id) then
			break
		end
		runs[pass] = preLid()
		api.Close()
	end
	ChestCutscene._SetBreak("NoFxReveal", false)
	local settled, baseline = runs[1], runs[2]
	if not settled or not baseline then
		api.Close()
		return nil, "none"
	end
	return baseline, framesDifference(settled, baseline)
end

-- The KillFx holders against the chest's base plus each template attachment's own offset: the worst error.
local function killError(id: string, base: Vector3): (number, number)
	local template = CosFx.Template(id)
	local worst = 0
	local holders = killHolders()
	for _, holder in holders do
		local name = string.match(holder.Name, "^" .. KILL_PREFIX .. "%d+_(.+)$")
		local source = if template and name then template:FindFirstChild(name) else nil
		local offset = if source and source:IsA("Attachment")
			then source.CFrame
			else CFrame.identity
		worst =
			math.max(worst, (holder.WorldPosition - (CFrame.new(base) * offset).Position).Magnitude)
	end
	return worst, #holders
end

-- The rising card's art: its v7 cell, or its card art when it has no cell.
local function cardRead(id: string): (boolean, { [string]: any })
	local camera = workspace.CurrentCamera
	local item = if camera then camera:FindFirstChild(STAGE_ITEM, true) else nil
	local label = if item then item:FindFirstChildWhichIsA("ImageLabel", true) else nil
	if not label then
		return false, { found = false }
	end
	local rect = IconRects.Rects["Cos_" .. id]
	local facts = {
		image = label.Image,
		offset = { label.ImageRectOffset.X, label.ImageRectOffset.Y },
		cell = rect,
		atlas = IconRects.Atlas,
	}
	if rect then
		return label.Image == IconRects.Atlas and label.ImageRectOffset == Vector2.new(
			rect[1],
			rect[2]
		),
			facts
	end
	local art = CosFx.CardImage(META.Cosmetics.Rows[id])
	return art ~= nil and label.Image == art, facts
end

-- The trail on the wisp: its template's texture and width, and the wisp lapping the card. Seeks on to seekAt +
-- WISP_GAP and returns that clock.
local function trailRead(
	fails: { string },
	id: string,
	from: Vector3?,
	seekAt: number
): (number, { [string]: any })
	local wisp = wispOnStage()
	local root = if wisp then wisp:FindFirstChild(ROOT_NAME) else nil
	local found = if root then root:FindFirstChild(TRAIL_NAME) else nil
	local trail = if found and found:IsA("Trail") then found else nil
	local look = CosFx.TrailLook(id)
	local width = 0
	if trail and trail.Attachment0 and trail.Attachment1 then
		width = (trail.Attachment0.Position - trail.Attachment1.Position).Magnitude
	end
	local later = seekAt + WISP_GAP
	ChestCutscene._Seek(later)
	local after = ChestCutscene.Debug().fx
	local to: Vector3? = if after then after.wispAt else nil
	local moved = if from and to then (to - from).Magnitude else 0
	if
		not trail
		or not look
		or trail.Texture ~= look.Texture
		or math.abs(width - look.Width) > EPSILON
	then
		table.insert(fails, id .. ": the wisp's trail is not its template's")
	end
	if moved < WISP_MOVE then
		table.insert(
			fails,
			string.format("%s: the wisp moved %.2f studs in %.1f s", id, moved, WISP_GAP)
		)
	end
	return later,
		{
			texture = if trail then trail.Texture else nil,
			width = width,
			templateWidth = if look then look.Width else nil,
			moved = moved,
			from = vector(from),
			to = vector(to),
		}
end

-- After the close: nothing of the reveal left, and the town's scene back, within CLOSE_WAIT.
local function closedClean(): (boolean, { [string]: any })
	local closedAt = os.clock()
	local clean = false
	while os.clock() - closedAt <= CLOSE_WAIT do
		local terrain, stage = fxInstances()
		local debug = CosmeticFx.Debug()
		if
			terrain == 0
			and stage == 0
			and wispOnStage() == nil
			and debug.room == 0
			and debug.scene ~= ROOM_SCENE
		then
			clean = true
			break
		end
		task.wait()
	end
	local terrain, stage = fxInstances()
	local debug = CosmeticFx.Debug()
	return clean,
		{
			terrain = terrain,
			stage = stage,
			wisp = wispOnStage() ~= nil,
			room = debug.room,
			scene = debug.scene,
			seconds = os.clock() - closedAt,
		}
end

-- One roll's reading, its frames before the lid held against its own baseline (baselineOf).
local function revealCase(
	api: any,
	case: { Crate: string, Id: string },
	baseline: { string }
): ({ string }, { [string]: any })
	local fails: { string } = {}
	local facts: { [string]: any } = {}
	local id = case.Id
	local row = META.Cosmetics.Rows[id]
	if not row or not preview(api, case.Crate, id) then
		api.Close()
		return { id .. ": the reveal did not start" }, facts
	end
	local frames, early = preLid()
	for index, text in frames do
		if text ~= baseline[index] then
			table.insert(
				fails,
				string.format(
					"%s: the frame at %.2f s differs from the baseline: %s",
					id,
					TIMES.LidOpen * PRE_SHARES[index],
					firstDifference(baseline[index], text)
				)
			)
		end
	end
	if early > 0 then
		table.insert(fails, string.format("%s: %d of its effect reveal before the lid", id, early))
	end
	-- The first seek past RarityPop is where the effect starts: its replays count from there.
	local startedAt = TIMES.RarityPop + AT_POP
	local seekAt = startedAt
	ChestCutscene._Seek(seekAt)
	local fx = ChestCutscene.Debug().fx
	local playsFirst = if fx then fx.plays else 0
	facts.fx = if fx
		then { slot = fx.slot, plays = fx.plays, rigFx = fx.rigFx, wispFx = fx.wispFx }
		else nil
	if not fx or fx.slot ~= row.Slot or fx.plays < 1 then
		table.insert(fails, id .. ": no effect reveal at RarityPop")
	elseif row.Slot == KILL_SLOT then
		local worst, holders = killError(id, fx.baseAt)
		facts.kill = { worst = worst, holders = holders }
		if holders == 0 or worst > KILL_SLACK then
			table.insert(
				fails,
				string.format(
					"%s: %d kill holders, worst %.2f studs from the chest's base",
					id,
					holders,
					worst
				)
			)
		end
	elseif row.Slot == WIN_SLOT or row.Slot == AURA_SLOT then
		local rows = previewRows(row.Slot)
		facts.onRig = { previews = rows, rigFx = fx.rigFx }
		if rows == 0 or fx.rigFx == 0 then
			table.insert(fails, id .. ": no " .. row.Slot .. " preview on the rig")
		end
	elseif row.Slot == TRAIL_SLOT then
		local trail
		seekAt, trail = trailRead(fails, id, fx.wispAt, seekAt)
		facts.trail = trail
	end
	local cardOk, card = cardRead(id)
	facts.card = card
	if not cardOk then
		table.insert(fails, id .. ": the card is neither its v7 cell nor its card art")
	end
	-- Live particles within the cap at every SAMPLE_GAP, on past a KillFx's or WinFx's replay.
	local every = REPLAY_SECONDS[row.Slot]
	-- Never behind the clock: a trail's reading has already sought WISP_GAP past startedAt.
	local endAt = math.max(seekAt, startedAt + (every or 0) + REPLAY_SLACK)
	local worst, over = 0, 0
	repeat
		ChestCutscene._Seek(seekAt)
		local debug = CosmeticFx.Debug()
		worst = math.max(worst, debug.live)
		if debug.live > debug.cap then
			over += 1
		end
		seekAt += SAMPLE_GAP
	until seekAt > endAt + EPSILON
	ChestCutscene._Seek(endAt)
	local last = ChestCutscene.Debug().fx
	local replays = (if last then last.plays else 0) - playsFirst
	facts.live = { worst = worst, over = over, cap = CosmeticFx.Debug().cap }
	facts.replays = replays
	if over > 0 then
		table.insert(
			fails,
			string.format("%s: live particles over the cap in %d samples", id, over)
		)
	end
	if every and replays < 1 then
		table.insert(fails, string.format("%s: no replay %.2f s after it played", id, every))
	end
	api.Close()
	local clean, after = closedClean()
	facts.after = after
	if not clean then
		table.insert(
			fails,
			id .. ": something stayed after the close, or the town did not come back"
		)
	end
	return fails, facts
end

local function c135Reveal(): string
	local why = hubWhy()
	if why then
		return encode({ ok = false, why = "C135Reveal " .. why })
	end
	local t = tools :: Tools
	if t.OpenName() ~= nil then
		t.Close()
	end
	local api = t.Rewards._TestApi()
	-- What the reveal before this reading left behind, as a record: the first roll's settling run against its baseline.
	local _, entry = baselineOf(api, REVEAL_CASES[1])
	-- The control: with NoFxReveal a won effect row rises as its card and plays nothing, for every roll.
	ChestCutscene._SetBreak("NoFxReveal", true)
	local made = -1
	for _, case in REVEAL_CASES do
		if preview(api, case.Crate, case.Id) then
			ChestCutscene._Seek(TIMES.RarityPop + AT_POP)
			made = math.max(made, revealMade())
			api.Close()
		end
	end
	ChestCutscene._SetBreak("NoFxReveal", false)
	local control = { failed = made == 0, made = made }
	local fails: { string } = {}
	local cases: { [string]: any } = {}
	for _, case in REVEAL_CASES do
		local baseline, carried = baselineOf(api, case)
		if not baseline then
			table.insert(
				fails,
				case.Id .. ": no baseline (the stage, the chest or the character is missing)"
			)
			continue
		end
		local caseFails, facts = revealCase(api, case, baseline)
		facts.carried = carried
		cases[case.Id] = facts
		for _, line in caseFails do
			table.insert(fails, line)
		end
	end
	-- The hat keeps its stand and has no effect reveal.
	local stand: { [string]: any } = { started = false }
	if preview(api, STAND_CASE.Crate, STAND_CASE.Id) then
		ChestCutscene._Seek(TIMES.RarityPop + AT_POP)
		local debug = ChestCutscene.Debug()
		stand = {
			started = true,
			stand = debug.Stand ~= nil,
			fx = debug.fx ~= nil,
			made = revealMade(),
		}
		if debug.Stand == nil or debug.fx ~= nil then
			table.insert(fails, STAND_CASE.Id .. ": no stand, or an effect reveal")
		end
	else
		table.insert(fails, STAND_CASE.Id .. ": the reveal did not start")
	end
	api.Close()
	api.SetProbe(false, nil)
	return encode({
		ok = control.failed and #fails == 0,
		control = control,
		real = {
			cases = cases,
			stand = stand,
			fails = fails,
			atlas = IconRects.Atlas,
			entry = entry,
		},
	})
end

-- ─── Run ───────────────────────────────────────────────────────────────────

local READINGS: { [string]: () -> string } = {
	C135Sheet = c135Sheet,
	C135Index = c135Index,
	C135Reveal = c135Reveal,
}

-- Whatever a reading that stopped part way left behind.
local function resetAll()
	local test = MetaUI._Test()
	test.SetSheetBreak("OneDecimal", false)
	test.WorkshopView(nil)
	test.CloseItems()
	ChestCutscene._SetBreak("NoFxReveal", false)
	local t = tools
	if t then
		local api = t.Rewards._TestApi()
		api.Close()
		api.SetProbe(false, nil)
	end
end

local function run(id: unknown): string
	local name = tostring(id)
	local reading = if type(id) == "string" then READINGS[id] else nil
	if not reading then
		return encode({ id = name, ok = false, why = "unknown reading " .. name })
	end
	if not tools then
		return encode({
			id = name,
			ok = false,
			why = "LootProbe has no tools (MetaUI.Init did not start it)",
		})
	end
	local ok, result = pcall(reading)
	if not ok then
		pcall(resetAll)
		return encode({ id = name, ok = false, why = tostring(result) })
	end
	local decoded, out = pcall(HttpService.JSONDecode, HttpService, result)
	if not decoded or type(out) ~= "table" then
		return encode({ id = name, ok = false, why = "the reading did not encode" })
	end
	out.id = name
	return encode(out)
end

function LootProbe.Init(given: Tools)
	assert(Config.IsStudio, "LootProbe runs in Studio only")
	tools = given
	if not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
end

return LootProbe
