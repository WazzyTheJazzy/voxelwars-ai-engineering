assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-05-records.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit, in the Drop 3 layout; refuses to run twice)
-- Workspace.Map.Hub.RecordsBoard.BoardFace.BoardGui (720 x 480: 12 x 8 studs at 60 px a stud; a Drop 2 piece that only moves in Drop 3).
-- #32: "Players' best" (Text.BoardSubtitle, written by StageService to the direct child SubLabel) reads as a sub-line under "Fair Records".
-- The swap rules decide the method:
--   * the Drop 3 additions are new children with D3 = true at birth, so undo stages them and the Drop 2 board has none of them:
--     SubTabShadow and SubTab (a cream tab hanging from the red title band) and one UIScale "Drop3Scale" (0.88) under each of
--     RowStrip1..3 and Row1..3, which shrinks each row toward its own bottom centre and frees 11.5 px above the first row for the tab;
--   * the only edits to Drop 2 children are AnchorPoint (0, 0) -> (0.5, 1) on those six, with Position moved by the same amount, so the Drop 2
--     board draws exactly as before (checked against a before/after snapshot of every AbsolutePosition and AbsoluteSize);
--   * SubLabel itself is stage A's D3 child: re-laid here (Nunito ExtraBold 44, fair red, centred on the tab).
-- Drop 3 result: title band 33-113 as before; the tab 96-140 (shadow to 145); rows 147.5-232, 253.5-338, 359.5-444 (row text 35.2 px, two lines as
-- in Drop 2, because a UIScale keeps the line breaks). Row1..3 and Title stay direct children (StageService finds them by name).
local gui = workspace.Map.Hub.RecordsBoard.BoardFace.BoardGui
assert(gui:FindFirstChild("SubTab") == nil, "SubTab exists")
local sub = gui:FindFirstChild("SubLabel")
assert(sub and sub:IsA("TextLabel") and sub:GetAttribute("D3") == true, "no D3 SubLabel (Drop 3 layout not applied?)")
local NXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
local ROW_SCALE = 0.88
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end
local function hex(h: string): Color3
	return Color3.fromHex(h)
end

-- 1. re-anchor the six row pieces at their bottom centre, keeping their Drop 2 rectangles
local out = {}
for _, name in { "RowStrip1", "Row1", "RowStrip2", "Row2", "RowStrip3", "Row3" } do
	local e = gui:FindFirstChild(name) :: GuiObject
	assert(e, "no " .. name)
	assert(e:FindFirstChild("Drop3Scale") == nil, name .. " already has Drop3Scale")
	local before = { e.AbsolutePosition, e.AbsoluteSize }
	local old, new = e.AnchorPoint, Vector2.new(0.5, 1)
	local d = new - old
	local p, s = e.Position, e.Size
	e.Position = UDim2.new(p.X.Scale + s.X.Scale * d.X, p.X.Offset + math.round(s.X.Offset * d.X), p.Y.Scale + s.Y.Scale * d.Y, p.Y.Offset + math.round(s.Y.Offset * d.Y))
	e.AnchorPoint = new
	task.wait()
	local moved = (e.AbsolutePosition - before[1]).Magnitude + (e.AbsoluteSize - before[2]).Magnitude
	assert(moved < 0.05, name .. " moved by " .. moved .. " px when re-anchored")
	-- 2. the Drop 3 shrink (a D3 child: staged by undo, installed by apply)
	local scale = make("UIScale", { Name = "Drop3Scale", Scale = ROW_SCALE }, nil)
	scale:SetAttribute("D3", true)
	scale.Parent = e
	table.insert(out, name)
end

-- 3. the tab and its shadow, hanging from the title band (D3 children)
local shadow = make("Frame", { Name = "SubTabShadow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 123), Size = UDim2.fromOffset(252, 44),
	BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 7 }, nil)
make("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, 10) }, shadow)
shadow:SetAttribute("D3", true)
shadow.Parent = gui
local tab = make("Frame", { Name = "SubTab", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 118), Size = UDim2.fromOffset(252, 44),
	BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 8 }, nil)
make("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, 10) }, tab)
make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#4a2e1a"), Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, tab)
tab:SetAttribute("D3", true)
tab.Parent = gui

-- 4. the sub-line on the tab (stage A's D3 SubLabel, re-laid)
sub.AnchorPoint = Vector2.new(0.5, 0.5)
sub.Position = UDim2.new(0.5, 0, 0, 118)
sub.Size = UDim2.fromOffset(236, 44)
sub.FontFace = NXB
sub.TextSize = 44
sub.TextScaled = false
sub.TextWrapped = false
sub.TextTruncate = Enum.TextTruncate.AtEnd
sub.TextColor3 = hex("#c8473a")
sub.TextXAlignment = Enum.TextXAlignment.Center
sub.TextYAlignment = Enum.TextYAlignment.Center
sub.BackgroundTransparency = 1
sub.ZIndex = 9
sub.Text = "Players' best" -- the same words StageService writes (Text.BoardSubtitle)
task.wait()
local r1 = gui.RowStrip1
return string.format("v2-d3-05-records: re-anchored %s; tab y %d-%d; SubLabel %q %dx%d fits %s; RowStrip1 now y %.1f-%.1f x %.1f-%.1f; Row1 text size %.1f",
	table.concat(out, ", "), tab.AbsolutePosition.Y, tab.AbsolutePosition.Y + tab.AbsoluteSize.Y, sub.Text, sub.TextBounds.X, sub.TextBounds.Y,
	tostring(sub.TextFits), r1.AbsolutePosition.Y, r1.AbsolutePosition.Y + r1.AbsoluteSize.Y, r1.AbsolutePosition.X, r1.AbsolutePosition.X + r1.AbsoluteSize.X,
	gui.Row1.TextSize * ROW_SCALE)
