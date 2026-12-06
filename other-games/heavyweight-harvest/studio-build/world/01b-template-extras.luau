-- 01b-template-extras.luau  (world-builder, cycle 1)
-- Adds to ServerStorage.Templates.Pumpkin (template only, not the preview):
--   * Rosette: 0.5-stud, a 5x5x1-voxel disc with the corners cut (2.5 x 2.5 x 0.5 studs), template-local bounds
--     x -1.25..1.25, y 5.5..8.0, z -1.0..-0.5 (the stem's -Z face), Transparency 1, #3d7bd9, one UnionOperation (6th part).
--   * Body.WeightTag (BillboardGui 180x64 offset, LightInfluence 0, MaxDistance 150, AlwaysOnTop false) with
--     WeightLabel (TextLabel, GothamBold, TextSize 28, TextScaled false, cream text + dark stroke) and
--     RipeBar (Frame 1,0 x 0.18,0) holding Fill (Frame; the server sets Size X = RipePct/100 and the colour #e2c25a / #7fc94a).
-- Placeholder text only; the server writes the real text.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local ServerStorage = game:GetService("ServerStorage")
local out = {}

local templates = ServerStorage:FindFirstChild("Templates")
local template = templates and templates:FindFirstChild("Pumpkin")
assert(template, "run 01a first: ServerStorage.Templates.Pumpkin missing")
local body = template:FindFirstChild("Body")
assert(body and body:IsA("BasePart"), "Body missing")

local function hex(h: string): Color3
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16) :: number, tonumber(h:sub(4, 5), 16) :: number, tonumber(h:sub(6, 7), 16) :: number)
end

-- ===== Rosette =====
if not template:FindFirstChild("Rosette") then
	local old = workspace:FindFirstChild("TemplateBuild_Temp")
	if old then
		old:Destroy()
	end
	local temp = Instance.new("Folder")
	temp.Name = "TemplateBuild_Temp"
	temp.Parent = workspace

	local function bar(name: string, size: Vector3, pos: Vector3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = CFrame.new(pos)
		p.Anchored = true
		p.Material = Enum.Material.SmoothPlastic
		p.Color = hex("#3d7bd9")
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = temp
		return p
	end
	-- rows 2-4 are 5 voxels wide, rows 1 and 5 are 3 voxels wide: two overlapping bars make the cut-corner disc
	local horizontal = bar("Rosette_H", Vector3.new(2.5, 1.5, 0.5), Vector3.new(0, 6.75, -0.75)) -- y 6.0..7.5
	local vertical = bar("Rosette_V", Vector3.new(1.5, 2.5, 0.5), Vector3.new(0, 6.75, -0.75)) -- x -0.75..0.75, y 5.5..8.0
	local ok, rosette = pcall(function()
		return horizontal:UnionAsync({ vertical }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	end)
	if ok and rosette then
		horizontal:Destroy()
		vertical:Destroy()
		out[#out + 1] = "Rosette: union of 2 bars (corners cut)"
	else
		out[#out + 1] = "Rosette: UnionAsync FAILED (" .. tostring(rosette) .. "); fell back to one 2.5x2.5x0.5 box (corners not cut)"
		rosette = bar("Rosette", Vector3.new(2.5, 2.5, 0.5), Vector3.new(0, 6.75, -0.75))
		horizontal:Destroy()
		vertical:Destroy()
	end
	rosette.Name = "Rosette"
	if rosette:IsA("PartOperation") then
		rosette.UsePartColor = true
	end
	rosette.Color = hex("#3d7bd9")
	rosette.Material = Enum.Material.SmoothPlastic
	rosette.Transparency = 1
	rosette.Anchored = true
	rosette.CanCollide = false
	rosette.CanTouch = false
	rosette.CanQuery = false
	rosette.CastShadow = true
	rosette.Parent = template
	temp:Destroy()
end

-- ===== Body.WeightTag =====
if not body:FindFirstChild("WeightTag") then
	local cream = hex("#f3e3c3")
	local darkStroke = hex("#2a1a0e")

	local tag = Instance.new("BillboardGui")
	tag.Name = "WeightTag"
	tag.Size = UDim2.fromOffset(180, 64)
	tag.LightInfluence = 0
	tag.MaxDistance = 150
	tag.AlwaysOnTop = false
	tag.StudsOffsetWorldSpace = Vector3.new(0, 6.5, 0) -- default above the stem and rosette; the server sets it explicitly after every ScaleTo

	local label = Instance.new("TextLabel")
	label.Name = "WeightLabel"
	label.AnchorPoint = Vector2.new(0, 0)
	label.Position = UDim2.new(0, 0, 0, 0)
	label.Size = UDim2.new(1, 0, 0.76, 0)
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamBold
	label.TextSize = 28
	label.TextScaled = false
	label.TextWrapped = false
	label.TextColor3 = cream
	label.TextStrokeColor3 = darkStroke
	label.TextStrokeTransparency = 0
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Text = "0 lbs"
	label.Parent = tag

	local bar = Instance.new("Frame")
	bar.Name = "RipeBar"
	bar.Position = UDim2.new(0, 0, 0.82, 0)
	bar.Size = UDim2.new(1, 0, 0.18, 0)
	bar.BackgroundColor3 = hex("#2a1a0e")
	bar.BackgroundTransparency = 0.3
	bar.BorderSizePixel = 0
	bar.ClipsDescendants = true
	local barCorner = Instance.new("UICorner")
	barCorner.Name = "RipeBarCorner"
	barCorner.CornerRadius = UDim.new(0.5, 0)
	barCorner.Parent = bar

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Position = UDim2.new(0, 0, 0, 0)
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = hex("#e2c25a")
	fill.BackgroundTransparency = 0
	fill.BorderSizePixel = 0
	local fillCorner = Instance.new("UICorner")
	fillCorner.Name = "FillCorner"
	fillCorner.CornerRadius = UDim.new(0.5, 0)
	fillCorner.Parent = fill
	fill.Parent = bar

	bar.Parent = tag
	tag.Parent = body
end

-- ===== report =====
local parts = 0
for _, d in ipairs(template:GetDescendants()) do
	if d:IsA("BasePart") then
		parts += 1
	end
end
out[#out + 1] = "Template BaseParts: " .. parts
for _, c in ipairs(template:GetChildren()) do
	if c:IsA("BasePart") then
		out[#out + 1] = string.format("  %s %s size=%s pos=%s transp=%s color=%s UsePartColor=%s collide=%s", c.Name, c.ClassName,
			tostring(c.Size), tostring(c.Position), tostring(c.Transparency), tostring(c.Color),
			tostring(c:IsA("PartOperation") and c.UsePartColor or "n/a"), tostring(c.CanCollide))
	end
end
local t = body:FindFirstChild("WeightTag")
out[#out + 1] = "WeightTag: " .. (t and string.format("%s size=%s light=%s maxDist=%s onTop=%s children=%s", t.ClassName, tostring(t.Size), tostring(t.LightInfluence),
	tostring(t.MaxDistance), tostring(t.AlwaysOnTop), table.concat((function()
		local names = {}
		for _, c in ipairs(t:GetDescendants()) do
			names[#names + 1] = c.Name
		end
		return names
	end)(), ",")) or "MISSING")
local lastTemp = workspace:FindFirstChild("TemplateBuild_Temp")
out[#out + 1] = "TemplateBuild_Temp left in Workspace: " .. tostring(lastTemp ~= nil)
return table.concat(out, "\n")
