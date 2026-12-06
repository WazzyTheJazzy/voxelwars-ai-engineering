assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 7: HeadlineGui.ShowLayer (FD6, spec 4.3),
-- part 2: Eyes, Sparks, Title, Sub and Count. Replaces those five by name; run after chunk 6. Canvas pixels:
-- the layer is 345.6 x 240 px (10 px per stud). Positions match RivalPanel docked at the same X (144 px
-- square at y 0.04): VOLT's shades sit at about y 0.29 of the section, 52 px wide (measured from the Volt
-- rig's bounding box and RivalView's waist-up framing), so the Eyes light up exactly where his real shades
-- appear when the black fades out.
-- Eyes: sunglasses, never eyes: two chunky LaserCyan pixel lenses (a 6x2-pixel top and an inset bottom row,
-- 4 px pixels) joined by a Bridge across the top, plus one 4-point ChromeWhite Glint (two thin crossed
-- Frames) on the right lens's top-right corner. Sparks: Spark1..8, 6 px squares (0.6 stud), gold and cyan,
-- on a ring around VOLT's head; they drift outward and fade, never flash. Count, Title and Sub carry the
-- between-songs line and the 3-2-1 (Title and Sub sit on NextPlate; Count can sit over VOLT in a boss gap).
-- VISIBLE BAND: the venue backdrop in front of the wall hides it below world y 19.8 (garage) to 24.1 (Space
-- Stage) from the booth camera (18.5 to 23.1 from the VoltWall shot), so only the top 0.41 of the section is
-- visible in every venue: Title, Sub, Count, Eyes and the head sparks all sit inside it. Title and Sub show
-- from the gap start; on heard beat -3 the Count replaces them in the same band.
-- Everything hidden; the samples are the between-songs line.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Balance = fresh(ReplicatedStorage.Shared.Config.Balance)
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local Ui = Balance.Ui
local Palette = Content.Palette

local function hex(name)
	local value = Palette[name]
	assert(type(value) == "string", "Content.Palette." .. name .. " is missing")
	return Color3.fromHex(value)
end
local function new(className, props, parent)
	local instance = Instance.new(className)
	for key, value in props do
		instance[key] = value
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end
local function block(name, x, y, w, h, colour, z, parent)
	return new("Frame", {
		Name = name,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = colour,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = z,
	}, parent)
end

local NUMBERS = Font.new(Ui.FontNumbers)
local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local LAYER_PX = Vector2.new(345.6, 240) -- 0.18 x 1920 by 240
local HEAD = Vector2.new(0.5, 0.29) -- VOLT's shades and head centre in the section (Scale)
local EYES_PX = Vector2.new(52, 12)
local GLINT_PX = 14
local SPARK_PX = 6
local CYAN = hex("LaserCyan")
local WHITE = hex("ChromeWhite")

local gui = workspace.Map.Arena.HeadlineScreen:FindFirstChild("HeadlineGui")
local layer = gui and gui:FindFirstChild("ShowLayer")
assert(layer and layer:IsA("Frame"), "HeadlineGui.ShowLayer is missing: run chunk 6 first")
for _, name in { "Eyes", "Sparks", "Title", "Sub", "Count" } do
	local old = layer:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- Eyes (local pixel grid 52 x 12: each lens 24 px wide, 8 px top band + a 16 px bottom row inset 4 px).
local eyes = new("Frame", {
	Name = "Eyes",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(HEAD.X, HEAD.Y),
	Size = UDim2.fromScale(EYES_PX.X / LAYER_PX.X, EYES_PX.Y / LAYER_PX.Y),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 3,
})
eyes:SetAttribute("FadeSeconds", 0.3)
for _, lens in { { "EyeL", 0 }, { "EyeR", 28 } } do
	local frame = block(lens[1], lens[2] / EYES_PX.X, 0, 24 / EYES_PX.X, 8 / EYES_PX.Y, CYAN, 3, eyes)
	block("Lower", 4 / 24, 1, 16 / 24, 0.5, CYAN, 3, frame)
end
block("Bridge", 24 / EYES_PX.X, 0, 4 / EYES_PX.X, 4 / EYES_PX.Y, CYAN, 3, eyes)
local glint = new("Frame", {
	Name = "Glint",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.fromScale(GLINT_PX / EYES_PX.X, GLINT_PX / EYES_PX.Y),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 4,
}, eyes)
for _, arm in { { "GlintH", 1, 2 / GLINT_PX }, { "GlintV", 2 / GLINT_PX, 1 } } do
	new("Frame", {
		Name = arm[1],
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(arm[2], arm[3]),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
	}, glint)
end
eyes.Parent = layer

-- Sparks: a ring around the head (ellipse 44 x 32 px, every other spark a little further out).
local sparks = new("Frame", {
	Name = "Sparks",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 4,
})
sparks:SetAttribute("DriftMinStuds", 1)
sparks:SetAttribute("DriftMaxStuds", 2)
sparks:SetAttribute("DriftSeconds", 0.6)
local centre = Vector2.new(HEAD.X * LAYER_PX.X, HEAD.Y * LAYER_PX.Y)
for index = 1, 8 do
	local angle = math.rad((index - 1) * 45 + 15)
	local wide = index % 2 == 0
	local rx = if wide then 50 else 44
	local ry = if wide then 36 else 32
	local point = centre + Vector2.new(rx * math.cos(angle), -ry * math.sin(angle))
	new("Frame", {
		Name = "Spark" .. index,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(point.X / LAYER_PX.X, point.Y / LAYER_PX.Y),
		Size = UDim2.fromScale(SPARK_PX / LAYER_PX.X, SPARK_PX / LAYER_PX.Y),
		BackgroundColor3 = if index % 2 == 1 then hex("PerfectGold") else CYAN,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
	}, sparks)
end
sparks.Parent = layer

-- Title and Sub: the between-songs line on NextPlate, inside the visible band (y 0.025..0.31).
new("TextLabel", {
	Name = "Title",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.025),
	Size = UDim2.fromScale(0.94, 0.16),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	Text = "NEXT · Groove Line",
	FontFace = LABELS,
	TextSize = 36,
	TextScaled = false,
	TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextColor3 = WHITE,
	ZIndex = 5,
}, layer)
new("TextLabel", {
	Name = "Sub",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.19),
	Size = UDim2.fromScale(0.94, 0.12),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	Text = "120 BPM",
	FontFace = NUMBERS,
	TextSize = 26,
	TextScaled = false,
	TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextColor3 = hex("ChromeShade"),
	ZIndex = 5,
}, layer)

-- Count: 3, 2, 1 (and GO) at 120 px on the canvas (12 studs; digits about 86 px, y 0.03..0.39), replacing
-- Title and Sub in the visible band from heard beat -3.
local count = new("TextLabel", {
	Name = "Count",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.21),
	Size = UDim2.fromScale(1, 0.4),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	Text = "3",
	FontFace = NUMBERS,
	TextSize = 120,
	TextScaled = false,
	TextWrapped = false,
	TextColor3 = CYAN,
	ZIndex = 6,
})
new("UIStroke", {
	Name = "Stroke",
	Color = hex("NightInk"),
	Thickness = 3,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
}, count)
new("UIScale", { Name = "PopScale", Scale = 1 }, count)
count.Parent = layer

local names = {}
for _, child in layer:GetChildren() do
	table.insert(names, child.Name .. "(" .. #child:GetDescendants() .. ")")
end
table.sort(names)
return string.format("ShowLayer children: %s | total %d descendants", table.concat(names, ", "), #layer:GetDescendants())
