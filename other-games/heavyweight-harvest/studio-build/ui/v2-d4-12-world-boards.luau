assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 12: the field's two race boards (architecture-v2-drop4
-- A4, UI Brief; StandingsService.writeBoard finds RaceFace.RaceGui and its Title, Sub and Row1..Row5 by name, recursively).
-- WeekRaceBoard.RaceFace and PrizeRaceBoard.RaceFace get the same RaceGui (Front, toward the FieldPath; 60 px/stud = 600 x 420), in
-- the Records Board's kit: the wood board, brass nails, a cream panel, a fair-red title band with Title (Luckiest Guy 30 cream,
-- ink outline; "This week's heaviest Porcelain Doll" is 539 px of 548), Sub (Nunito ExtraBold 28, muted: the week board's
-- Copy.WeekRaceNote; the Prize board's stays empty unless the server writes one) and five paper strips with Row1..Row5 (Nunito
-- Heavy 54, ink, one line, "..." past 568 px). Row letters are 0.9 stud: 14.1 px on a phone from the FieldPath's east edge,
-- 11.9 px from its centre, 17 px two studs from the board; "1. Partydude896: 12,345 lbs" fits whole (555 px). A row whose name
-- is longer than about 12 letters loses its weight to the "..." (report ISSUES; the server's row format decides). Only
-- SurfaceGuis are added (no part touched); they ride with their D4 unit. Texts ship empty. One execute_luau call, Edit. Refuses
-- to run twice.
local ff = workspace.Map.FestivalField
local faces = { ff.WeekRaceBoard.RaceFace, ff.PrizeRaceBoard.RaceFace }
for _, face in faces do
	assert(face:IsA("BasePart") and face:FindFirstChild("RaceGui") == nil, face:GetFullName() .. ".RaceGui already built")
end
local woodBoard = workspace.Map.Patches:FindFirstChild("OwnerSign", true).SignGui.Board

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local NXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
local W, H = 600, 420
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function box(x: number, y: number, w: number, h: number): (UDim2, UDim2) -- canvas pixels to Scale
	return UDim2.new(x / W, 0, y / H, 0), UDim2.new(w / W, 0, h / H, 0)
end
local function frame(name: string, color: string, transparency: number, x: number, y: number, w: number, h: number, z: number, parent: Instance): Frame
	local p, s = box(x, y, w, h)
	return make("Frame", { Name = name, BackgroundColor3 = hex(color), BackgroundTransparency = transparency, BorderSizePixel = 0,
		Position = p, Size = s, ZIndex = z }, parent)
end
local function corner(parent: Instance, px: number)
	make("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, px) }, parent)
end
local function stroke(parent: Instance, color: string, thickness: number)
	make("UIStroke", { Name = "Stroke", Color = hex(color), Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end
local function text(name: string, font: Font, size: number, color: string, align: Enum.TextXAlignment, wrap: boolean,
	x: number, y: number, w: number, h: number, z: number, parent: Instance): TextLabel
	local p, s = box(x, y, w, h)
	return make("TextLabel", { Name = name, Text = "", FontFace = font, TextScaled = false, TextSize = size, TextWrapped = wrap,
		TextTruncate = if wrap then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd, TextColor3 = hex(color),
		TextXAlignment = align, TextYAlignment = Enum.TextYAlignment.Center, BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = p, Size = s, ZIndex = z }, parent)
end

local gui = make("SurfaceGui", {
	Name = "RaceGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 60,
	LightInfluence = 0.2, Brightness = 1.05, AlwaysOnTop = false, ZOffset = 0, ClipsDescendants = true, Active = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, nil)
woodBoard:Clone().Parent = gui
for n, at in { Vector2.new(4, 4), Vector2.new(586, 4), Vector2.new(4, 406), Vector2.new(586, 406) } do
	local nail = frame("Nail" .. n, "#c9a13b", 0, at.X, at.Y, 10, 10, 3, gui)
	corner(nail, 5)
	stroke(nail, "#4a2e1a", 1.5)
end
corner(frame("PanelShadow", "#4a2e1a", 0.45, 6, 8, 588, 408, 3, gui), 12)
local panel = frame("Panel", "#f3e3c3", 0, 6, 4, 588, 408, 4, gui)
corner(panel, 12)
stroke(panel, "#4a2e1a", 3)
corner(frame("TitleShadow", "#4a2e1a", 0, 20, 14, 560, 62, 5, gui), 10)
local band = frame("TitleBand", "#c8473a", 0, 20, 10, 560, 62, 6, gui)
corner(band, 10)
stroke(band, "#4a2e1a", 3)
local title = text("Title", LG, 30, "#fff3dc", Enum.TextXAlignment.Center, true, 26, 10, 548, 62, 8, gui)
make("UIStroke", { Name = "Outline", Color = hex("#4a2e1a"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, title)
text("Sub", NXB, 28, "#6b5240", Enum.TextXAlignment.Center, false, 20, 76, 560, 30, 7, gui)
for k = 1, 5 do
	local y = 110 + (k - 1) * 60
	local strip = frame("RowStrip" .. k, "#fbf3df", 0, 10, y, 580, 56, 5, gui)
	corner(strip, 10)
	stroke(strip, "#c9b08a", 2)
	text("Row" .. k, NH, 54, "#4a2e1a", Enum.TextXAlignment.Left, false, 16, y, 568, 56, 7, gui)
end
local count = 0
for _, face in faces do
	local copy = gui:Clone()
	copy.Parent = face
	count += #copy:GetDescendants() + 1
end
gui:Destroy()
return string.format("RaceGui on WeekRaceBoard.RaceFace and PrizeRaceBoard.RaceFace: %d instances under Workspace.Map", count)
