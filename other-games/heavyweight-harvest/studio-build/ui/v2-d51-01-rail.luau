assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243): R, the gate rail's Pennants row (architecture 239 section
-- 5.4; decision 82), on the 12 Map SurfaceGuis Workspace.Map.Patches.Patch1..6.Gate.RibbonRail.RailBoard.RailFront/RailBack
-- (the 8 x 2-stud board at 50 px a stud: a 400 x 100 canvas). 0 parts. Registers _G.XD51Rail = { apply, undo, status } and
-- runs nothing by itself; the build ran XD51Rail.apply() once. Every face is identical (read 2026-10-25), so one table serves.
--   Items (GardenService writes each slot's Visible, Picture and CountLabel; untouched): re-laid in the left 0.705 of the board,
--     its list padding 8 -> 6 px, each slot 0.22 -> 0.234 of Items (66 px), the picture 0.74 -> 0.6 tall (60 px), the count
--     badge 0.72 x 0.34 -> 0.9 x 0.3 with TextSize 28 -> 24 ("x99" fits). The list still centres whatever shows.
--   Items.Keepsake (build 2's slot): a copy of Third, LayoutOrder 5, Visible false, no picture; no writer yet. Showing it later
--     needs the slots re-laid for five (0.19 of Items).
--   Pennants (Visible false; FairCardService.writeRail sets Visible = Balance.Fair.Drop51Open and writes the rest): the right 0.27
--     of the board, two strings of bunting, Pennant_guess, _ducks, _regatta on the first (hung from the rope like the ribbons)
--     and Pennant_pull, _kite on the second. Each Pennant_<id>: Hook and Peg (always shown inside the row: an empty peg says a
--     pennant can hang there), Flag (the white Pennant portrait, ImageColor3 = the game's colorHex; Visible = tier >= 1), Star1..3
--     stacked down the flag's middle (Visible = i <= tier: one star always sits at the top, centred), PopScale (UIScale 1, the
--     client's S5 pop).
-- apply() and undo() check every face is in the state they expect before they change anything, so neither can run twice.
-- The world-builder's d5-91 round trip compares a Map inventory with its baseline: run XD51Rail.undo() before it and
-- XD51Rail.apply() after it, or expect exactly R's entries (status() counts them).
local K = _G.XDKit
assert(K, "run v2-d51-00-kit.luau first")
local C = K.C
local OLD = {
	itemsSize = UDim2.fromScale(1, 1), padding = UDim.new(0, 8), slotSize = UDim2.new(0.22, 0, 1, 0), pictureSize = UDim2.new(0, 0, 0.74, 0),
	countSize = UDim2.new(0.72, 0, 0.34, 0), countText = 28,
}
local NEW = {
	itemsSize = UDim2.fromScale(0.705, 1), padding = UDim.new(0, 6), slotSize = UDim2.new(0.234, 0, 1, 0), pictureSize = UDim2.new(0, 0, 0.6, 0),
	countSize = UDim2.new(0.9, 0, 0.3, 0), countText = 24,
}
local SLOTS = { "Ribbon", "First", "Second", "Third" }
local GAMES = { { "guess", "#e0b23a" }, { "ducks", "#f5d547" }, { "regatta", "#2aa89c" }, { "pull", "#d0453a" }, { "kite", "#6fb7e6" } }
local FLAG_H, FLAG_AR = 0.4, 0.82 -- of the 100 px canvas: a 40 px flag, 33 px wide
-- y: the flags' top on the canvas; cordY: the string they hang from (the first row hangs from the rope at the board's top
-- edge); hook: the hook's length from the peg up to that string, as a share of the flag's height
local ROWS = { { y = 0.06, cordY = 0, hook = 0.27, ids = { 1, 2, 3 } }, { y = 0.56, cordY = 0.5, hook = 0.2, ids = { 4, 5 } } }
local STARS = { { 0.34, 0.27 }, { 0.51, 0.22 }, { 0.66, 0.17 } } -- y on the flag, size (share of the flag's width)

local function faces(): { SurfaceGui }
	local list = {}
	for p = 1, 6 do
		local board = workspace.Map.Patches:FindFirstChild("Patch" .. p)
		board = board and board:FindFirstChild("Gate")
		board = board and board:FindFirstChild("RibbonRail")
		board = board and board:FindFirstChild("RailBoard")
		assert(board, "Patch" .. p .. ".Gate.RibbonRail.RailBoard is missing")
		for _, f in { "RailFront", "RailBack" } do
			local gui = board:FindFirstChild(f)
			assert(gui and gui:IsA("SurfaceGui"), board:GetFullName() .. "." .. f .. " is missing")
			table.insert(list, gui)
		end
	end
	return list
end
local function isState(gui: SurfaceGui, s: any): boolean
	local items = gui.Items
	if items.Size ~= s.itemsSize or items.UIListLayout.Padding ~= s.padding then
		return false
	end
	for _, n in SLOTS do
		local slot = items[n]
		if slot.Size ~= s.slotSize or slot.Picture.Size ~= s.pictureSize or slot.CountLabel.Size ~= s.countSize or slot.CountLabel.TextSize ~= s.countText then
			return false
		end
	end
	return true
end
local function setState(gui: SurfaceGui, s: any)
	local items = gui.Items
	items.Size = s.itemsSize
	items.UIListLayout.Padding = s.padding
	for _, n in SLOTS do
		local slot = items[n]
		slot.Size = s.slotSize
		slot.Picture.Size = s.pictureSize
		slot.CountLabel.Size = s.countSize
		slot.CountLabel.TextSize = s.countText
	end
end
local function buildPennants(): Frame
	local row = K.frame("Pennants", nil, { Position = UDim2.fromScale(0.72, 0), Size = UDim2.fromScale(0.27, 1), Visible = false, ZIndex = 1 })
	for r, spec in ROWS do
		if r > 1 then -- the second string's cord, under the first row's points
			local cord = K.frame("Cord" .. r, row, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, spec.cordY + 0.02), Size = UDim2.new(0.9, 0, 0, 3),
				BackgroundColor3 = C.ink, BackgroundTransparency = 0.1, ZIndex = 2 })
			K.corner(cord, 0.5, 0)
		end
		local n = #spec.ids
		for k, gi in spec.ids do
			local g = GAMES[gi]
			local cx = 0.5 + (k - (n + 1) / 2) * 0.335
			local p = K.frame("Pennant_" .. g[1], row, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(cx, spec.y), Size = UDim2.fromScale(0, FLAG_H), ZIndex = 2 })
			K.ar(p, FLAG_AR, "Height")
			K.new("UIScale", { Name = "PopScale", Scale = 1 }, p)
			K.frame("Hook", p, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.12), Size = UDim2.new(0, 3, spec.hook, 0),
				BackgroundColor3 = C.ink, BackgroundTransparency = 0, ZIndex = 2 })
			local peg = K.dot("Peg", p, 0.5, 0.1, 0.2, C.brass, 4)
			K.stroke(peg, 1.5, C.ink)
			K.image("Flag", p, K.IDS.Pennant, "Items.Pennant", { Size = UDim2.fromScale(1, 1), ImageColor3 = Color3.fromHex(g[2]), ZIndex = 3, Visible = false })
			for i, st in STARS do
				local star = K.image("Star" .. i, p, K.IDS.PennantStar, "Items.PennantStar", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, st[1]),
					Size = UDim2.fromScale(st[2], 0), ZIndex = 5, Visible = false })
				K.ar(star, 1, "Width")
			end
		end
	end
	return row
end
local function buildKeepsake(items: Frame): Frame
	local slot = items.Third:Clone()
	slot.Name = "Keepsake"
	slot.LayoutOrder = 5
	slot.Visible = false
	slot.Picture.Image = ""
	slot.CountLabel.Visible = false
	slot.CountLabel.Text = ""
	return slot
end

local R = {}
function R.status(): string
	local newN, oldN, rows, entries = 0, 0, 0, 0
	for _, gui in faces() do
		if isState(gui, NEW) then
			newN += 1
		elseif isState(gui, OLD) then
			oldN += 1
		end
		local pennants = gui:FindFirstChild("Pennants")
		if pennants then
			rows += 1
			entries += 1 + #pennants:GetDescendants()
		end
		local keep = gui.Items:FindFirstChild("Keepsake")
		if keep then
			entries += 1 + #keep:GetDescendants()
		end
	end
	return string.format("rail: %d faces re-laid, %d as shipped, %d Pennants rows; R adds %d Map inventory entries", newN, oldN, rows, entries)
end
function R.apply(): string
	local list = faces()
	for _, gui in list do
		assert(isState(gui, OLD) and gui:FindFirstChild("Pennants") == nil and gui.Items:FindFirstChild("Keepsake") == nil,
			gui:GetFullName() .. " is not as shipped: apply refused")
	end
	for _, gui in list do
		setState(gui, NEW)
		buildKeepsake(gui.Items).Parent = gui.Items
		buildPennants().Parent = gui
	end
	return "applied. " .. R.status()
end
function R.undo(): string
	local list = faces()
	for _, gui in list do
		assert(isState(gui, NEW), gui:GetFullName() .. " is not re-laid: undo refused")
	end
	for _, gui in list do
		setState(gui, OLD)
		local p = gui:FindFirstChild("Pennants")
		if p then
			p:Destroy()
		end
		local keep = gui.Items:FindFirstChild("Keepsake")
		if keep then
			keep:Destroy()
		end
	end
	return "undone. " .. R.status()
end
_G.XD51Rail = R
return "XD51Rail registered. " .. R.status()
