assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-06-plates.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit, in the Drop 3 layout; refuses to run twice)
-- Workspace.Map.Hub.Podium.Plate1..3.PlateGui (#44): the podium plates re-laid for Drop 3 (Plate1/2 5 x 2.5 = 400 x 200 px at 80 px a stud,
-- Plate3 5 x 1.9 = 400 x 152) while the Drop 2 plates (5 x 1.5 = 400 x 120; the swap resizes the parts) draw exactly as before.
-- The method follows the swap rules:
--   * Drop 2 children get only edits that leave their Drop 2 rectangles unchanged: NameLabel, LbsLabel and SunHat are re-anchored at their left- or
--     right-centre, and their centre Y, and the Medal's height, become Scale + Offset lines through two points: the Drop 2 value at 120 px and the
--     Drop 3 value at the plate's own height (each plate has its own instances, so Plate3 gets its own line);
--   * everything else is a new D3 child (D3 = true at birth: undo stages it, apply installs it): a UIScale "Drop3Scale" that makes the name, lbs
--     and empty text bigger, a UISizeConstraint "Drop3Fit" that caps the unscaled box so the scaled one ends at the plate's right edge, a
--     UIAspectRatioConstraint "Drop3Shape" that keeps the sun hat's shape, and the TextLabel GrowerMark.
-- Drop 3 rows: Plate1/2 name 87.4 px (46 x 1.9; at least 14 px on an 844 x 390 phone from the ViewMark, measured by v2-d3-99), "Fair grower"
-- 32 px in the fair red, lbs 45.6 px, the sun hat at the lbs row's right end; Plate3 name 84.2 px, mark 24 px, lbs 34.2 px, a smaller hat.
-- Podium (client) keeps its contract: Face, Medal (PopScale), SunHat, NameLabel, LbsLabel, EmptyLabel and GrowerMark are direct children; it sets
-- GrowerMark's Visible and Text; NameLabel stays left-anchored with Scale X sizes, so its grower width rule (end left of the hat) still computes.
-- The D3 width cap then equals both widths, and the hat sits in the lbs row in Drop 3, so a grower's big name never meets the hat.
local podium = workspace.Map.Hub.Podium
local NXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
local D2H = 120 -- the Drop 2 canvas height
-- Drop 2 centres (px at 120): NameLabel 36.6, LbsLabel 86.4, SunHat 34.8; the Medal 88.8 tall
local PLAN = {
	Plate1 = { h = 200, name = { 0.23, 9 }, lbs = { 0.995, -33 }, hat = { 1.64, -162 }, medal = { 0.09, 78 },
		nameScale = 1.9, lbsScale = 1.2, lbsCap = 230, emptyScale = 1.47, hatScale = nil, mark = { y = 120, h = 34, size = 32 } },
	Plate3 = { h = 152, name = { 0.51333333, -25 }, lbs = { 1.27, -66 }, hat = { 2.88166667, -311 }, medal = { 0.09833333, 77 },
		nameScale = 1.83, lbsScale = 0.9, lbsCap = 276, emptyScale = 1.29, hatScale = 0.8, mark = { y = 101, h = 26, size = 24 } },
}
PLAN.Plate2 = PLAN.Plate1
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end
local function d3(inst: Instance, parent: Instance): Instance -- a Drop 3 child: marked at birth, then parented
	inst:SetAttribute("D3", true)
	inst.Parent = parent
	return inst
end
local function rect(e: GuiObject): string
	return string.format("%.2f,%.2f %.2fx%.2f", e.AbsolutePosition.X, e.AbsolutePosition.Y, e.AbsoluteSize.X, e.AbsoluteSize.Y)
end

local out = {}
for n = 1, 3 do
	local key = "Plate" .. n
	local plan = PLAN[key]
	local gui = podium[key].PlateGui
	assert(gui.AbsoluteSize.Y == plan.h, key .. " canvas is " .. gui.AbsoluteSize.Y .. " px tall, expected " .. plan.h .. " (Drop 3 layout applied?)")
	assert(gui:FindFirstChild("GrowerMark") == nil, key .. " already has GrowerMark")
	local name, lbs, empty, hat, medal = gui.NameLabel, gui.LbsLabel, gui.EmptyLabel, gui.SunHat, gui.Medal
	-- 1. Drop 2 children: re-anchor (the Drop 2 rectangle stays) and two-point centre lines
	local function recentre(e: GuiObject, anchorX: number, line: { number })
		local h2 = e.Size.Y.Scale * D2H + e.Size.Y.Offset
		local top2 = e.Position.Y.Scale * D2H + e.Position.Y.Offset - e.AnchorPoint.Y * h2
		local centre2 = top2 + h2 / 2
		assert(math.abs(line[1] * D2H + line[2] - centre2) < 0.01, e.Name .. " line misses its Drop 2 centre " .. centre2)
		e.AnchorPoint = Vector2.new(anchorX, 0.5)
		e.Position = UDim2.new(e.Position.X.Scale, e.Position.X.Offset, line[1], line[2])
	end
	recentre(name, 0, plan.name)
	recentre(lbs, 0, plan.lbs)
	recentre(hat, 1, plan.hat)
	assert(math.abs(medal.Size.Y.Scale * D2H + medal.Size.Y.Offset - (plan.medal[1] * D2H + plan.medal[2])) < 0.01, "medal line misses 88.8")
	medal.Size = UDim2.new(medal.Size.X.Scale, medal.Size.X.Offset, plan.medal[1], plan.medal[2])
	-- 2. Drop 3 children
	for _, e in { name, lbs, empty, hat } do
		assert(e:FindFirstChild("Drop3Scale") == nil and e:FindFirstChild("Drop3Fit") == nil, e:GetFullName() .. " already has Drop 3 children")
	end
	d3(make("UIScale", { Name = "Drop3Scale", Scale = plan.nameScale }, nil), name)
	d3(make("UISizeConstraint", { Name = "Drop3Fit", MaxSize = Vector2.new(276 / plan.nameScale, 56) }, nil), name)
	d3(make("UIScale", { Name = "Drop3Scale", Scale = plan.lbsScale }, nil), lbs)
	d3(make("UISizeConstraint", { Name = "Drop3Fit", MaxSize = Vector2.new(plan.lbsCap, 46) }, nil), lbs)
	d3(make("UIScale", { Name = "Drop3Scale", Scale = plan.emptyScale }, nil), empty)
	d3(make("UISizeConstraint", { Name = "Drop3Fit", MaxSize = Vector2.new(276 / plan.emptyScale, 10000) }, nil), empty)
	d3(make("UIAspectRatioConstraint", { Name = "Drop3Shape", AspectRatio = 60 / 50.4, AspectType = Enum.AspectType.FitWithinMaxSize,
		DominantAxis = Enum.DominantAxis.Width }, nil), hat)
	if plan.hatScale then
		d3(make("UIScale", { Name = "Drop3Scale", Scale = plan.hatScale }, nil), hat)
	end
	local mark = make("TextLabel", { Name = "GrowerMark", Visible = false, Text = "", FontFace = NXB, TextSize = plan.mark.size, TextScaled = false,
		TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = Color3.fromHex("#c8473a"), TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.285, 0, 0, plan.mark.y), Size = UDim2.new(0.69, 0, 0, plan.mark.h) }, nil)
	d3(mark, gui)
	task.wait()
	table.insert(out, string.format("%s (%dx%d): medal %s | name %s | lbs %s | hat %s | mark %s | empty %s", key, gui.AbsoluteSize.X, gui.AbsoluteSize.Y,
		rect(medal), rect(name), rect(lbs), rect(hat), rect(mark), rect(empty)))
end
return "v2-d3-06-plates:\n" .. table.concat(out, "\n")
