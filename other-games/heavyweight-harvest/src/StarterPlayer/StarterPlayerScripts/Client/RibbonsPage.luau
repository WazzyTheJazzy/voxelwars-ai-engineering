--!strict
-- RibbonsPage: the satchel's Ribbons tab (architecture-v2-drop2 A10, B9; handoff 4; Game Master
-- decision 15). Personal best: the six ladder ribbons from Heaviest, White from the first weigh-in;
-- the earned ones bright, the next one outlined with its weight, later ones faded, Gold with its count
-- once it repeats (White is not a rung, so its weight line is empty). Weigh-off rosettes: 1st, 2nd and
-- 3rd with their counts and the entry ribbon with Entered, faded at 0. Your heaviest: its weight and
-- kind beside its portrait, from the first weigh-in on. Read only: it draws what the server published
-- and decides nothing; Satchel shows the page and calls render when the tab opens.
-- Drop 5 (experience handoff 228b section 4; report 231a): the compact Fair Card at the page's top,
-- drawn by the card's module through setCompactCard (FairCard.renderCompact, which also moves the
-- page's rows to their Card* or Rest* layout), on every render and whenever the fair or the card
-- changes. RibbonsPage requires nothing of the card, so the requires make no cycle (GoalPicker ->
-- Satchel -> RibbonsPage, and the card's module requires GoalPicker).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Config.Content)
local RibbonLadder = require(ReplicatedStorage.Shared.RibbonLadder)
local ClientState = require(script.Parent.ClientState)

local Attr = Content.Attributes
local Section = ClientState.Section

local CELL_PREFIX = "Ribbon_" -- Ladder.Ribbon_<Content.Ribbons id>
local INK = Color3.fromHex("#4a2e1a") -- handoff 4: an earned or next ribbon's weight, a count
local LATER = Color3.fromHex("#9a8268") -- a later rung's weight; a rosette's count at 0 (decision 15)
local FADED = 0.64 -- a ribbon not earned yet; a rosette at 0 (decision 15)
local ENTRY_PLACE = 0 -- Content.ContestRibbons: the entry ribbon's place
-- The rosette cells in order, with the Content.ContestRibbons place each shows.
local ROSETTES: { { name: string, place: number } } = {
	{ name = "First", place = 1 },
	{ name = "Second", place = 2 },
	{ name = "Third", place = 3 },
	{ name = "Entry", place = ENTRY_PLACE },
}

local localPlayer = Players.LocalPlayer

-- The ladder's base rungs (the Content.Ribbons rows with rung = true); the last one repeats.
local BASE_RUNGS = 0
local LAST_RUNG_ID = ""
for _, ribbon in Content.Ribbons do
	if ribbon.rung then
		BASE_RUNGS += 1
		LAST_RUNG_ID = ribbon.id
	end
end

local RibbonsPage = {}

local _page: GuiObject? = nil
local _compact: ((page: GuiObject) -> ())? = nil -- Drop 5: the compact Fair Card's renderer

local function setText(parent: Instance?, name: string, text: string)
	local label = ClientState.find(parent, name, "TextLabel")
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function attrString(name: string): string
	local value = localPlayer:GetAttribute(name)
	return if typeof(value) == "string" then value else ""
end

-- The ladder: earned, next (outlined) or later, for Heaviest (White once anything was weighed).
local function renderLadder(page: GuiObject, heaviest: number, weighed: boolean)
	local ladder = ClientState.find(page, "Ladder", "GuiObject")
	local tier = RibbonLadder.tierFor(heaviest)
	local nextId: string? = nil
	for _, ribbon in Content.Ribbons do
		local earned = if ribbon.rung then weighed and heaviest >= ribbon.lbs else weighed
		if not earned and nextId == nil then
			nextId = ribbon.id
		end
		local cell = ClientState.find(ladder, CELL_PREFIX .. ribbon.id, "GuiObject")
		if cell then
			local isNext = ribbon.id == nextId
			local picture = ClientState.find(cell, "Picture", "ImageLabel")
			if picture then
				picture.ImageTransparency = if earned then 0 else FADED
			end
			local outline = ClientState.find(cell, "NextOutline", "GuiObject")
			if outline then
				outline.Visible = isNext
			end
			local lbs = ClientState.find(cell, "LbsLabel", "TextLabel")
			if lbs then
				lbs.Text = if ribbon.rung
					then ClientState.copy("RibbonsNext", { lbs = ribbon.lbs })
					else ""
				lbs.TextColor3 = if earned or isNext then INK else LATER
			end
			-- Gold repeats every Ribbons.GoldRepeatLbs: its count once there are two or more.
			local held = if ribbon.id == LAST_RUNG_ID and earned
				then tier.ordinal - BASE_RUNGS + 1
				else 0
			setText(
				cell,
				"CountLabel",
				if held >= 2 then ClientState.copy("RibbonsCount", { n = held }) else ""
			)
		end
	end
end

-- The weigh-off rosettes and the entry ribbon with their counts (faded, "x0", at 0).
local function renderRosettes(page: GuiObject)
	local rosettes = ClientState.find(page, "Rosettes", "GuiObject")
	local kept = ClientState.ribbons()
	local counts: { [number]: number } = {
		[1] = if kept then kept.firsts else 0,
		[2] = if kept then kept.seconds else 0,
		[3] = if kept then kept.thirds else 0,
		[ENTRY_PLACE] = if kept then kept.entered else 0,
	}
	for _, row in ROSETTES do
		local cell = ClientState.find(rosettes, row.name, "GuiObject")
		if cell then
			local n = counts[row.place] or 0
			local picture = ClientState.find(cell, "Picture", "ImageLabel")
			if picture then
				picture.ImageTransparency = if n > 0 then 0 else FADED
			end
			local label = ClientState.find(cell, "CountLabel", "TextLabel")
			if label then
				local key = if row.place == ENTRY_PLACE then "RibbonsEntered" else "RibbonsCount"
				label.Text = ClientState.copy(key, { n = n })
				label.TextColor3 = if n > 0 then INK else LATER
			end
		end
	end
end

-- Your heaviest: its weight and kind (the look, then the crop) beside its portrait.
local function renderHeaviest(page: GuiObject, heaviest: number, weighed: boolean)
	local row = ClientState.find(page, "Heaviest", "GuiObject")
	if row == nil then
		return
	end
	row.Visible = weighed
	if not weighed then
		return
	end
	local crop = Content.CropById[attrString(Attr.HeaviestCrop)]
	local mutation = Content.MutationById[attrString(Attr.HeaviestMutation)]
	local portrait = ClientState.find(row, "Portrait", "ImageLabel")
	if portrait then
		portrait.Image = if crop
			then ClientState.cropImage(crop.id, if mutation then mutation.id else nil)
			else ""
	end
	local kind = if crop and mutation
		then mutation.displayName .. " " .. crop.displayName
		elseif crop then crop.displayName
		else ""
	local text = ClientState.copy("RibbonsHeaviest", { lbs = heaviest, crop = kind })
	setText(row, "HeaviestLabel", (string.gsub(text, "%s+$", "")))
end

-- Draws the whole page from the published attributes (cheap: a few dozen labels).
function RibbonsPage.render()
	local page = _page
	if page == nil then
		return
	end
	local heaviest = ClientState.pnum(Attr.Heaviest)
	local weighed = ClientState.sold() >= 1 or heaviest > 0
	renderLadder(page, heaviest, weighed)
	renderRosettes(page)
	renderHeaviest(page, heaviest, weighed)
	local compact = _compact
	if compact then
		compact(page)
	end
end

-- Drop 5: the card's module draws the compact Fair Card (and the rows' layout) with render.
function RibbonsPage.setCompactCard(render: (page: GuiObject) -> ())
	_compact = render
	RibbonsPage.render()
end

function RibbonsPage.init(page: GuiObject)
	_page = page
	setText(page, "BestTitle", ClientState.copy("RibbonsBest"))
	setText(page, "ContestTitle", ClientState.copy("RibbonsContest"))
	local ladder = ClientState.find(page, "Ladder", "GuiObject")
	for _, ribbon in Content.Ribbons do
		local cell = ClientState.find(ladder, CELL_PREFIX .. ribbon.id, "GuiObject")
		local picture = ClientState.find(cell, "Picture", "ImageLabel")
		if picture then
			picture.Image = ClientState.itemImage(ribbon.portrait)
		end
	end
	local rosettes = ClientState.find(page, "Rosettes", "GuiObject")
	for _, row in ROSETTES do
		local picture = ClientState.find(
			ClientState.find(rosettes, row.name, "GuiObject"),
			"Picture",
			"ImageLabel"
		)
		for _, ribbon in Content.ContestRibbons do
			if picture and ribbon.place == row.place then
				picture.Image = ClientState.itemImage(ribbon.portrait)
			end
		end
	end
	for _, section in { Section.Heaviest, Section.Sold, Section.Ribbons, Section.Data } do
		ClientState.on(section, RibbonsPage.render)
	end
	for _, section in { Section.Fair, Section.FairShared } do
		ClientState.on(section, RibbonsPage.render)
	end
	RibbonsPage.render()
end

return RibbonsPage
