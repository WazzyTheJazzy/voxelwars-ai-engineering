assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 7: the shared LED wall, its frame and the WideShot camera point (A:959-966; rev 3 C3, Q19, D5).
--   HeadlineScreen  Part 192x24x1 at (0, 22, -47.5) (y 10..34), #0B0716, tag HeadlineScreen, SurfaceGui HeadlineGui on Back (+Z, toward the crowd)
--   HeadlineGui     Face Back, PixelsPerStud 10 (canvas 1920x240, 8:1 like the wall), LightInfluence 0, Brightness 1.2, ClipsDescendants true. All sizes are Scale.
--                   Readable content sits in the top band (Scale y 0..0.35 = world y 34..26). Children (the wall is 192 studs wide, a booth camera sees about 95 of them,
--                   so the content is two blocks either side of the centre, which stays free for the boss portrait):
--                     Backlight (full-size #0B0716, like PanelGui / JumboGui)
--                     CrowdLabel "CROWD . 6 DJs", CrowdBar > Fill (#2EF2FF)            left block, x 0.10..0.44
--                     TrackLabel "BOSS SET . Midnight Rush", SongBar > Fill (#FFD34D)   right block, x 0.56..0.90
--                     RivalPanel (Frame, UIAspectRatioConstraint 1, 144 x 144 px, centre) > RivalView (ViewportFrame, rev 3 D5); StageFx fills the 144 pixel Frames
--                     VisualiserBars > Bar01..Bar24 (24 Frames, centred on y 0.5 of a band at y 0.36..0.65, the part of the wall that stays above the venue facades)
--                     BurstLayer (Frame + UICorner + UIStroke ring for HeadlineBurst, invisible at rest: stroke Transparency 1)
--   HeadlineFrame   Folder: Top / Bottom (194x1x1.2 at y 34.5 / 9.5), Left / Right (1x26x1.2 at x -96.5 / 96.5), z -47.5, #4A4066
--   WideShot        Part 1x1x1, Transparency 1, no collide / query / touch, CFrame lookAt((0, 30, 100), (0, 16, -40)), tag CameraPoint, attribute BoothIndex 0
-- Run through execute_luau (Edit). Idempotent: these instances are rebuilt.
local CollectionService = game:GetService("CollectionService")
local arena = workspace.Map.Arena

local NIGHT_INK = Color3.fromHex("0B0716")
local STAGE_PURPLE = Color3.fromHex("1E1236")
local TRUSS_VIOLET = Color3.fromHex("4A4066")
local CYAN = Color3.fromHex("2EF2FF")
local GOLD = Color3.fromHex("FFD34D")
local WHITE = Color3.fromHex("F2EEFF")
local SARPANCH_BOLD = Font.new("rbxasset://fonts/families/Sarpanch.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

local function replace(parent, name)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local function decorPart(name, size, cf, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = color
	return p
end

-- HeadlineScreen
replace(arena, "HeadlineScreen")
local screen = decorPart("HeadlineScreen", Vector3.new(192, 24, 1), CFrame.new(0, 22, -47.5), NIGHT_INK)
screen.Parent = arena
CollectionService:AddTag(screen, "HeadlineScreen")

-- HeadlineGui
local gui = Instance.new("SurfaceGui")
gui.Name = "HeadlineGui"
gui.Face = Enum.NormalId.Back
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = 10
gui.CanvasSize = Vector2.new(1920, 240) -- ignored under PixelsPerStud; kept equal to the derived canvas, as PanelGui and JumboGui do
gui.LightInfluence = 0
gui.Brightness = 1.2
gui.AlwaysOnTop = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ClipsDescendants = true
gui.Parent = screen

local function frame(parent, name, pos, size, color, z)
	local f = Instance.new("Frame")
	f.Name = name
	f.Position = pos
	f.Size = size
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.ZIndex = z or 1
	f.Parent = parent
	return f
end

local function label(parent, name, text, pos, size)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Position = pos
	l.Size = size
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Text = text
	l.FontFace = SARPANCH_BOLD
	l.TextSize = 34
	l.TextColor3 = WHITE
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.TextScaled = false
	l.TextWrapped = false
	l.RichText = false
	l.AutoLocalize = false
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.ZIndex = 2
	l.Parent = parent
	return l
end

frame(gui, "Backlight", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), NIGHT_INK, 0)

-- left block: the Crowd meter
label(gui, "CrowdLabel", "CROWD \u{B7} 6 DJs", UDim2.fromScale(0.10, 0.04), UDim2.fromScale(0.34, 0.17))
local crowdBar = frame(gui, "CrowdBar", UDim2.fromScale(0.10, 0.23), UDim2.fromScale(0.34, 0.075), STAGE_PURPLE, 1)
frame(crowdBar, "Fill", UDim2.fromScale(0, 0), UDim2.fromScale(0.35, 1), CYAN, 2)

-- right block: the track and the song progress
label(gui, "TrackLabel", "BOSS SET \u{B7} Midnight Rush", UDim2.fromScale(0.56, 0.04), UDim2.fromScale(0.34, 0.17))
local songBar = frame(gui, "SongBar", UDim2.fromScale(0.56, 0.23), UDim2.fromScale(0.34, 0.075), STAGE_PURPLE, 1)
frame(songBar, "Fill", UDim2.fromScale(0, 0), UDim2.fromScale(0, 1), GOLD, 2)

-- centre: the boss portrait (VOLT), 144 x 144 px = 12 x 12 pixel Frames of 12 px
local rival = Instance.new("Frame")
rival.Name = "RivalPanel"
rival.AnchorPoint = Vector2.new(0.5, 0)
rival.Position = UDim2.fromScale(0.5, 0.04)
rival.Size = UDim2.fromScale(0.075, 0.6)
rival.BackgroundTransparency = 1
rival.BorderSizePixel = 0
rival.ZIndex = 3
rival.Parent = gui
local aspect = Instance.new("UIAspectRatioConstraint")
aspect.Name = "SquareAspect"
aspect.AspectRatio = 1
aspect.AspectType = Enum.AspectType.FitWithinMaxSize
aspect.DominantAxis = Enum.DominantAxis.Height
aspect.Parent = rival
local view = Instance.new("ViewportFrame")
view.Name = "RivalView"
view.Size = UDim2.fromScale(1, 1)
view.BackgroundTransparency = 1
view.BorderSizePixel = 0
view.Ambient = Color3.fromHex("8A7CB0")
view.LightColor = Color3.fromHex("F2EEFF")
view.LightDirection = Vector3.new(-0.3, -1, -0.6)
view.ZIndex = 1
view.Parent = rival

-- the visualiser: 24 bars centred on the band's mid line, authored idle silhouette low at the ends, high in the middle
local bars = Instance.new("Frame")
bars.Name = "VisualiserBars"
bars.Position = UDim2.fromScale(0, 0.36)
bars.Size = UDim2.fromScale(1, 0.29)
bars.BackgroundTransparency = 1
bars.BorderSizePixel = 0
bars.ZIndex = 1
bars.Parent = gui
for k = 1, 24 do
	local h = 0.3 + 0.55 * math.sin(math.pi * (k - 0.5) / 24)
	local bar = frame(bars, string.format("Bar%02d", k), UDim2.fromScale((k - 0.5) / 24, 0.5), UDim2.fromScale(0.028, h), CYAN, 2)
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
end

-- BurstLayer: the headline burst ring (rev 3 Q19), invisible at rest
local burst = Instance.new("Frame")
burst.Name = "BurstLayer"
burst.AnchorPoint = Vector2.new(0.5, 0.5)
burst.Position = UDim2.fromScale(0.5, 0.5)
burst.Size = UDim2.fromScale(0.02, 0.2)
burst.BackgroundTransparency = 1
burst.BorderSizePixel = 0
burst.ZIndex = 5
burst.Parent = gui
local corner = Instance.new("UICorner")
corner.Name = "BurstCorner"
corner.CornerRadius = UDim.new(0.5, 0)
corner.Parent = burst
local stroke = Instance.new("UIStroke")
stroke.Name = "BurstStroke"
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Thickness = 10
stroke.Color = GOLD
stroke.Transparency = 1
stroke.Parent = burst

-- HeadlineFrame
replace(arena, "HeadlineFrame")
local frameFolder = Instance.new("Folder")
frameFolder.Name = "HeadlineFrame"
frameFolder.Parent = arena
for _, spec in ipairs({
	{ "Top", Vector3.new(194, 1, 1.2), CFrame.new(0, 34.5, -47.5) },
	{ "Bottom", Vector3.new(194, 1, 1.2), CFrame.new(0, 9.5, -47.5) },
	{ "Left", Vector3.new(1, 26, 1.2), CFrame.new(-96.5, 22, -47.5) },
	{ "Right", Vector3.new(1, 26, 1.2), CFrame.new(96.5, 22, -47.5) },
}) do
	local p = decorPart(spec[1], spec[2], spec[3], TRUSS_VIOLET)
	p.Parent = frameFolder
end

-- WideShot
replace(arena, "WideShot")
local wide = decorPart("WideShot", Vector3.new(1, 1, 1), CFrame.lookAt(Vector3.new(0, 30, 100), Vector3.new(0, 16, -40)), WHITE)
wide.Transparency = 1
wide.Parent = arena
CollectionService:AddTag(wide, "CameraPoint")
wide:SetAttribute("BoothIndex", 0)

local n = 0
for _, d in ipairs(gui:GetDescendants()) do
	n += 1
end
return string.format("HeadlineScreen tagged %s, HeadlineGui descendants %d, HeadlineFrame parts %d, WideShot tagged %s BoothIndex %s pos %s look %s",
	tostring(CollectionService:HasTag(screen, "HeadlineScreen")), n, #frameFolder:GetChildren(), tostring(CollectionService:HasTag(wide, "CameraPoint")),
	tostring(wide:GetAttribute("BoothIndex")), tostring(wide.Position), tostring(wide.CFrame.LookVector))
