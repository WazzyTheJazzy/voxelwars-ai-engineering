-- 47_wardrobe_stage.luau (VoxelWars Release 2 "Wardrobe", 2a, Juniper's Dressing Room; experience-designer build, 2026-11-11).
-- Builds ReplicatedStorage.Assets.Wardrobe, the client-only stage the dressing room clones once and PivotTos to
-- Theme.Wardrobe.StagePosition (architecture-wardrobe.md section 5). Run in Studio with execute_luau (datamodel Edit).
-- Plain Instance calls, no requires. Idempotent: it destroys and rebuilds its own Model. Builds nothing in Workspace.
--
-- Frame (model space): Origin = PrimaryPart = the floor-top centre at the podium's centre. The room's front (the camera
-- side) is -Z; looking +Z, screen-RIGHT is -X (as in the Vault). Interior X -18..18, Y 0..22, Z -18..11, closed on six sides.
-- "Left" in a Name is +X (screen left from the camera, the spec's "stage left": the mannequin); "Right" is -X (the easel
-- and the dummy). Board -> Roblox: (x, y, z)_roblox = (-x_b, z_b, y_b) from reports/v1/wardrobe-board/render/stage.py room_a,
-- so every box below is stage.py's numbers passed through board(); the comments name the stage.py line they come from.
--
-- Pieces: ServerStorage.WorldKit clones (town atlases, no new images) and Parts in the town's MaterialVariants (the
-- world/40_vault.luau KIND table) or SmoothPlastic in the board's hex. Every BasePart: Anchored, CanCollide / CanQuery /
-- CanTouch false, CastShadow false (issue #4: the sun lights the room evenly from frame one). No Sound, no script, no Kit*
-- attribute, no CollectionService tag. WorldKit Glow PointLights stay Enabled = false (the room turns them on).
-- WorldKit pieces lose their invisible Collision_* boxes (CanCollide is off here, so they would only cost parts).
-- WorldKit pivot rule (world/49 header): PivotTo(CFrame.new()) faces a piece +Z, so a piece facing F takes
-- PivotTo(CFrame.lookAt(p, p - F)). Dummy, Easel and Mannequin get a PivotOffset so their GetPivot() equals their anchor.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, "47_wardrobe_stage: wrong place")
assert(
	game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),
	"47_wardrobe_stage: run in Studio, in Edit mode"
)

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local MS = game:GetService("MaterialService")
local CS = game:GetService("CollectionService")
local TS = game:GetService("TextService")
local M = Enum.Material

local KIND = {
	stone = { M.Slate, "VW_Stone" },
	planks = { M.WoodPlanks, "VW_Planks" },
	log = { M.Wood, "VW_Log" },
}
local KIT_KEYS = { "Wardrobe_8", "Bookshelf_Tall", "Mirror_Wall", "Rug_Woven_10", "Sconce_Candle", "Fabric_Rack", "Chair_Wood", "Training_Post" }
local worldKit = SS:FindFirstChild("WorldKit")
assert(worldKit, "47_wardrobe_stage: ServerStorage.WorldKit missing (run world/49 first)")
for _, key in KIT_KEYS do
	assert(worldKit:FindFirstChild(key), "47_wardrobe_stage: missing ServerStorage.WorldKit." .. key)
end

local assets = RS:FindFirstChild("Assets")
if not assets then
	assets = Instance.new("Folder")
	assets.Name = "Assets"
	assets.Parent = RS
end
local old = assets:FindFirstChild("Wardrobe")
if old then
	old:Destroy()
end

local stage = Instance.new("Model")
stage.Name = "Wardrobe"
local function folder(name: string, parent: Instance?): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or stage
	return f
end
local function model(name: string, parent: Instance?): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent or stage
	return m
end

local function prepare(p: BasePart)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
end

local partCount = 0
-- B(parent, name, cframe, size, kind, hex, o): o.hidden (Transparency 1)
local function B(parent: Instance, name: string, cf: CFrame, size: Vector3, kind: string?, hex: string, o: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	prepare(p)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local k = kind and KIND[kind]
	if k then
		p.Material = k[1]
		if MS:FindFirstChild(k[2]) then
			p.MaterialVariant = k[2]
		end
	else
		p.Material = M.SmoothPlastic
	end
	p.Color = Color3.fromHex(hex)
	if o and o.hidden then
		p.Transparency = 1
	end
	p.Parent = parent
	partCount += 1
	return p
end
-- An axis-aligned box from Roblox min/max corners.
local function box(parent: Instance, name: string, lo: Vector3, hi: Vector3, kind: string?, hex: string): Part
	return B(parent, name, CFrame.new((lo + hi) / 2), hi - lo, kind, hex)
end
-- A stage.py box (board lo/hi corners) mirrored into Roblox: X = -x_b, Y = z_b, Z = y_b.
local function board(parent: Instance, name: string, lo: { number }, hi: { number }, kind: string?, hex: string): Part
	return box(parent, name, Vector3.new(-hi[1], lo[3], lo[2]), Vector3.new(-lo[1], hi[3], hi[2]), kind, hex)
end
local function marker(name: string, cf: CFrame): Part
	return B(stage, name, cf, Vector3.one, nil, "#FFFFFF", { hidden = true })
end

-- Anchors (direct children; architecture section 5) --------------------------------------------------------------
local origin = marker("Origin", CFrame.new(0, 0, 0))
local anchorClone = marker("Anchor_Clone", CFrame.new(0, 1, 0)) -- the turntable top, the clone's feet; LookVector -Z
local DUMMY_AT = Vector3.new(-5.6, 0, -1.2)
local anchorDummy = marker("Anchor_Dummy", CFrame.lookAt(DUMMY_AT, Vector3.new(0, 0, 0))) -- LookVector toward the podium
local anchorBoard = marker("Anchor_Board", CFrame.new(-8.5, 0, 3)) -- outside the 6-stud lap; the board faces -Z
local anchorMannequin = marker("Anchor_Mannequin", CFrame.new(8, 0, 5)) -- LookVector -Z

-- Shell: floor, base course, plaster walls, ceiling, timber beams (stage.py room_a 412-441) ------------------------------
local Shell = folder("Shell")
local PLASTER, CEILING, BEAM = "#E6D2A8", "#5A3A22", "#4A2E1B"
board(Shell, "Floor", { -18, -18, -1 }, { 18, 12, 0 }, "planks", "#C8A888") -- 36 x 1 x 30; the board's dark planks
board(Shell, "BaseCourse_Back", { -18, 10, 0 }, { 18, 11, 1.5 }, "stone", "#B9B5AE")
board(Shell, "BaseCourse_Left", { -18, -18, 0 }, { -17, 10, 1.5 }, "stone", "#B9B5AE") -- board x -18 = Roblox +X
board(Shell, "BaseCourse_Right", { 17, -18, 0 }, { 18, 10, 1.5 }, "stone", "#B9B5AE")
board(Shell, "WallBack", { -18, 10.2, 1.5 }, { 18, 11, 22 }, nil, PLASTER) -- 0.8 thick
board(Shell, "WallLeft", { -18.5, -18, 1.5 }, { -17.6, 10.2, 22 }, nil, PLASTER) -- 0.9 thick
board(Shell, "WallRight", { 17.6, -18, 1.5 }, { 18.5, 10.2, 22 }, nil, PLASTER)
board(Shell, "WallFront", { -18, -18.5, 0 }, { 18, -17.6, 22 }, nil, PLASTER)
board(Shell, "Ceiling", { -18, -18, 22 }, { 18, 11, 22.6 }, nil, CEILING)
-- back posts, in Roblox X order (board x 17 .. -17)
for i, xb in { 17, 11, 4.4, -4.4, -11, -17 } do
	board(Shell, "Beam_BackPost_" .. i, { xb - 0.4, 9.6, 1.5 }, { xb + 0.4, 10.3, 22 }, nil, BEAM)
end
for _, row in { { "Low", 8.5 }, { "High", 15.5 } } do
	local z = row[2]
	board(Shell, "Beam_BackRail_" .. row[1], { -18, 9.6, z - 0.35 }, { 18, 10.3, z + 0.35 }, nil, BEAM)
end
for _, side in { { "Left", -17.6 }, { "Right", 17.0 } } do -- board x -17.6 is the Roblox +X (Left) wall
	local xb = side[2]
	for i, yb in { -12, -4, 4 } do
		board(Shell, "Beam_" .. side[1] .. "Post_" .. i, { xb, yb - 0.4, 1.5 }, { xb + 0.6, yb + 0.4, 22 }, nil, BEAM)
	end
	for _, row in { { "Low", 8.5 }, { "High", 15.5 } } do
		local z = row[2]
		board(Shell, "Beam_" .. side[1] .. "Rail_" .. row[1], { xb, -18, z - 0.35 }, { xb + 0.6, 10, z + 0.35 }, nil, BEAM)
	end
end
for i, yb in { -12, -4, 4 } do
	board(Shell, "Beam_Ceiling_" .. i, { -18, yb - 0.4, 20.8 }, { 18, yb + 0.4, 22 }, nil, BEAM)
end

-- Curtain: 16 velvet strips 0.5 wide, depth alternating 0.25, gold valance and lip, two gold side columns (443-456) -------
local Curtain = folder("Curtain")
local REDS = { "#A11D22", "#B92A2C", "#8A1519", "#C03236" }
for k = 0, 15 do
	local xb = -4.0 + 0.5 * k
	local depth = if k % 2 == 0 then 0.25 else 0.0
	board(Curtain, string.format("Strip_%02d", k + 1), { xb, 9.0 + depth, 1.5 }, { xb + 0.5, 9.6, 14.0 }, nil, REDS[k % 4 + 1])
end
board(Curtain, "Valance", { -4.6, 8.8, 14.0 }, { 4.6, 9.7, 15.0 }, nil, "#E8B33A")
board(Curtain, "ValanceLip", { -4.6, 8.75, 14.0 }, { 4.6, 8.85, 15.0 }, nil, "#FFD24A")
board(Curtain, "Column_Left", { -4.6, 8.8, 1.5 }, { -4.1, 9.7, 14.0 }, nil, "#E8B33A")
board(Curtain, "Column_Right", { 4.1, 8.8, 1.5 }, { 4.6, 9.7, 14.0 }, nil, "#E8B33A")

-- Podium: a static voxel base and the turntable that turns with the clone (484-485), row-merged 0.5 cells ---------------
-- One Part per run of same-kind cells in a row (a rim run, the velvet run, a rim run), each row its own shade.
local function disc(parent: Instance, prefix: string, radius: number, y0: number, y1: number, colors: { string }, rimHex: string?): { Part }
	local vox = 0.5
	local n = math.ceil(radius / vox)
	local made = {}
	local row = 0
	for j = -n, n - 1 do
		local cz = (j + 0.5) * vox
		local cells = {}
		for i = -n, n - 1 do
			local cx = (i + 0.5) * vox
			local d = math.sqrt(cx * cx + cz * cz)
			if d <= radius then
				table.insert(cells, { cx = cx, rim = rimHex ~= nil and d > radius - vox * 1.2 })
			end
		end
		if #cells > 0 then
			row += 1
			local start, seg = 1, 0
			for k = 2, #cells + 1 do
				if k > #cells or cells[k].rim ~= cells[start].rim then
					seg += 1
					local x0, x1 = cells[start].cx - vox / 2, cells[k - 1].cx + vox / 2
					local hex = if cells[start].rim then rimHex :: string else colors[(row - 1) % #colors + 1]
					table.insert(made, box(parent, string.format("%s_R%02d_%d", prefix, row, seg),
						Vector3.new(-x1, y0, cz - vox / 2), Vector3.new(-x0, y1, cz + vox / 2), nil, hex))
					start = k
				end
			end
		end
	end
	return made
end
local PodiumBase = folder("PodiumBase")
disc(PodiumBase, "Base", 4.0, 0.0, 0.5, { "#6E4527", "#7A4E2E", "#5E3A20" }, nil)
local Turntable = model("Turntable")
local top = disc(Turntable, "Top", 3.25, 0.5, 1.0, { "#A11D22", "#B22428", "#931A1E" }, "#E8B33A")
local hub = top[math.floor(#top / 2) + 1] -- a part near the middle row carries the model's pivot
Turntable.PrimaryPart = hub
hub.PivotOffset = hub.CFrame:ToObjectSpace(CFrame.new(0, 0, 0)) -- pivot at Origin, so PivotTo(base * CFrame.Angles(0, yaw, 0)) turns it in place

-- WearRing: 24 gold cubes round the podium rim, hidden until the Wear ring plays ------------------------------------------
local WearRing = folder("WearRing")
for i = 1, 24 do
	local a = (i - 1) * 2 * math.pi / 24
	local p = Vector3.new(math.sin(a) * 4.3, 1.0, -math.cos(a) * 4.3)
	B(WearRing, "Cube_" .. i, CFrame.new(p) * CFrame.Angles(0, -a, 0), Vector3.new(0.5, 0.5, 0.5), nil, "#FFC83D", { hidden = true })
end

-- Mannequin, stage left: base, post, the rig's torso and a neck (487-492); the run time hangs Cape_Red through Wear -----
local Mannequin = model("Mannequin")
local manBase = box(Mannequin, "Base", Vector3.new(7.1, 0, 4.3), Vector3.new(8.9, 0.3, 5.7), nil, "#3A2414")
box(Mannequin, "Post", Vector3.new(7.85, 0, 4.85), Vector3.new(8.15, 3.0, 5.15), nil, "#3A2414")
local torso = B(Mannequin, "Torso", CFrame.new(8, 4.125, 5), Vector3.new(1.5, 2.25, 0.75), nil, "#D9C3A0") -- faces -Z, as a rig torso
box(Mannequin, "Neck", Vector3.new(7.7, 5.25, 4.75), Vector3.new(8.3, 5.8, 5.25), nil, "#D9C3A0")
Mannequin.PrimaryPart = manBase
manBase.PivotOffset = manBase.CFrame:ToObjectSpace(anchorMannequin.CFrame)

-- Easel, stage right: three dark legs and the TOP KILLS board, tilted back 8 degrees ---------------------------------
local Easel = model("Easel")
local TILT = math.rad(8)
local boardPart = B(Easel, "Board", CFrame.new(-8.5, 4.4, 3) * CFrame.Angles(TILT, 0, 0), Vector3.new(4, 3, 0.2), nil, "#3A2414")
-- front legs lean back with the board and pass 0.15+ behind its back face; the back leg props it from behind
B(Easel, "Leg_Left", CFrame.new(-8.5 + 1.6, 2.5, 3.05) * CFrame.Angles(TILT, 0, 0), Vector3.new(0.3, 5, 0.3), "log", "#5A3A22")
B(Easel, "Leg_Right", CFrame.new(-8.5 - 1.6, 2.5, 3.05) * CFrame.Angles(TILT, 0, 0), Vector3.new(0.3, 5, 0.3), "log", "#5A3A22")
B(Easel, "Leg_Back", CFrame.new(-8.5, 2.4, 4.0) * CFrame.Angles(-math.rad(14), 0, 0), Vector3.new(0.3, 5, 0.3), "log", "#5A3A22")
Easel.PrimaryPart = boardPart
boardPart.PivotOffset = boardPart.CFrame:ToObjectSpace(anchorBoard.CFrame)

-- BoardGui: 4 x 3 studs at 50 px a stud = a 200 x 150 canvas. Rows at 22 px text = 0.44 studs (Theme.Wardrobe.Board).
local BOARD_PPS, ROW_TEXT = 50, 22
local FONT_BODY = Font.fromEnum(Enum.Font.FredokaOne)
local FONT_TITLE = Font.fromEnum(Enum.Font.LuckiestGuy)
local gui = Instance.new("SurfaceGui")
gui.Name = "BoardGui"
gui.Face = Enum.NormalId.Front
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = BOARD_PPS
gui.LightInfluence = 0 -- the rows keep their true colours under the room light (the town's TOP KILLS sign does the same)
gui.Brightness = 1
gui.AlwaysOnTop = false
gui.ClipsDescendants = true
gui.ResetOnSpawn = false
local face = Instance.new("Frame")
face.Name = "Face"
face.BorderSizePixel = 0
face.BackgroundColor3 = Color3.fromHex("#1D2230")
face.Size = UDim2.fromScale(1, 1)
face.Parent = gui
local function boardText(name: string, text: string, parent: Instance, pos: UDim2, size: UDim2, font: Font, ts: number, color: string, align: Enum.TextXAlignment): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Position = pos
	l.Size = size
	l.FontFace = font
	l.Text = text
	l.TextSize = ts
	l.TextScaled = false
	l.TextWrapped = false
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.TextColor3 = Color3.fromHex(color)
	l.TextXAlignment = align
	l.TextYAlignment = Enum.TextYAlignment.Center
	local s = Instance.new("UIStroke")
	s.Name = "TextOutline"
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Color = Color3.new(0, 0, 0)
	s.Thickness = 1.5
	s.Parent = l
	l.Parent = parent
	return l
end
boardText("Header", "TOP KILLS", gui, UDim2.fromOffset(0, 5), UDim2.new(1, 0, 0, 34), FONT_TITLE, 26, "#FFFFFF", Enum.TextXAlignment.Center)
local SAMPLE_ROWS = { { "MapleMauler", "41" }, { "You", "37" }, { "PixelPike", "29" } } -- Meta.Wardrobe.Board; Row2 is you (DisplayName at run time)
local rowFits, rowWidths = true, {}
for i, s in SAMPLE_ROWS do
	local row = Instance.new("Frame")
	row.Name = "Row" .. i
	row.BorderSizePixel = 0
	row.BackgroundColor3 = Color3.fromHex("#2B3247")
	row.Position = UDim2.fromOffset(10, 43 + (i - 1) * 35)
	row.Size = UDim2.new(1, -20, 0, 30)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = row
	local stroke = Instance.new("UIStroke") -- UIKit.SetFrameStroke recolours it (Theme.Voxel3D.FrameStroke: Name FrameStroke, 3)
	stroke.Name = "FrameStroke"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.fromHex("#000308")
	stroke.Thickness = 3
	stroke.Parent = row
	boardText("Name", s[1], row, UDim2.fromOffset(8, 0), UDim2.new(1, -50, 1, 0), FONT_BODY, ROW_TEXT, "#FFFFFF", Enum.TextXAlignment.Left)
	boardText("Value", s[2], row, UDim2.new(1, -40, 0, 0), UDim2.new(0, 34, 1, 0), FONT_BODY, ROW_TEXT, "#F5C033", Enum.TextXAlignment.Right)
	row.Parent = gui
	local ok, w = pcall(function()
		return TS:GetTextSize(s[1], ROW_TEXT, Enum.Font.FredokaOne, Vector2.new(1000, 100)).X
	end)
	table.insert(rowWidths, if ok then string.format("%s %dpx", s[1], w) else s[1] .. " ?")
	if ok and w > 180 - 50 then
		rowFits = false
	end
end
gui.Parent = boardPart

-- Lights: a warm key from the front, a warm rim from behind, both off until the room opens (507-512) --------------------
local Lights = folder("Lights")
local function spot(holderName: string, lightName: string, pos: Vector3, at: Vector3, hex: string, angle: number, range: number, brightness: number)
	local holder = B(Lights, holderName, CFrame.lookAt(pos, at), Vector3.one, nil, "#FFFFFF", { hidden = true })
	local l = Instance.new("SpotLight")
	l.Name = lightName
	l.Face = Enum.NormalId.Front
	l.Color = Color3.fromHex(hex)
	l.Angle = angle
	l.Range = range
	l.Brightness = brightness
	l.Shadows = false
	l.Enabled = false
	l.Parent = holder
end
spot("KeyLight", "Key", Vector3.new(6, 13, -9), Vector3.new(0, 4, 0), "#FFE7C4", 42, 26, 0.6)
spot("RimLight", "Rim", Vector3.new(-5, 12, 7), Vector3.new(0, 5, 0), "#FFC46B", 40, 22, 0.5)

-- WorldKit pieces --------------------------------------------------------------------------------------------------------
local Props = folder("Props")
local kitCount = 0
local function kit(key: string, name: string, parent: Instance, at: Vector3, facing: Vector3): Model
	local m = (worldKit :: Instance):FindFirstChild(key):Clone() :: Model
	m.Name = name
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Name:match("^Collision") then
			d:Destroy()
		end
	end
	for _, d in m:GetDescendants() do
		for _, tag in CS:GetTags(d) do
			CS:RemoveTag(d, tag)
		end
		if d:IsA("BasePart") then
			prepare(d)
			partCount += 1
		elseif d:IsA("Light") then
			d.Enabled = false
		end
	end
	for _, tag in CS:GetTags(m) do
		CS:RemoveTag(m, tag)
	end
	m:PivotTo(CFrame.lookAt(at, at - facing.Unit))
	m.Parent = parent
	kitCount += 1
	return m
end
local NEG_Z, POS_X, NEG_X = Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0)
-- wardrobes at the back, facing the camera: front face z 6.0, back 9.9 (Wardrobe_8 is 8.6 wide, so x 7.2..15.8)
kit("Wardrobe_8", "Wardrobe_8_Left", Props, Vector3.new(11.5, 0, 8.4), NEG_Z)
kit("Wardrobe_8", "Wardrobe_8_Right", Props, Vector3.new(-11.5, 0, 8.4), NEG_Z)
-- bookshelf on the +X wall at z -6, its back on the beams' face (x 17.0): it stands at x 15.2..17.0
kit("Bookshelf_Tall", "Bookshelf_Tall", Props, Vector3.new(16.15, 0, -6), NEG_X)
-- mirror on the -X wall at z -7.5, its back on the beams' face (x -17.0), centre y 6.0
kit("Mirror_Wall", "Mirror_Wall", Props, Vector3.new(-17.0, 5.69, -7.5), POS_X)
kit("Rug_Woven_10", "Rug_Woven_10", Props, Vector3.new(0, 0, -8), NEG_Z)
-- sconces on the back wall's plaster face (z 10.2). The inner pair keep the board's flame height (y 7.6); the outer pair sit
-- above the wardrobes (flame y 11.2), because Wardrobe_8 (8.6 wide at x +-11.5) covers x +-15.5 below y 8.
for i, s in { { 6.5, 7.6 }, { -6.5, 7.6 }, { 15.5, 11.2 }, { -15.5, 11.2 } } do
	kit("Sconce_Candle", "Sconce_Candle_" .. i, Props, Vector3.new(s[1], s[2] - 10.52, 10.2), NEG_Z)
end
-- the rack against the -X wall beside the mirror (back on the beams' face); the chair beside the bookshelf, facing the podium
kit("Fabric_Rack", "Fabric_Rack", Props, Vector3.new(-16.15, 0, 1.5), POS_X)
kit("Chair_Wood", "Chair_Wood", Props, Vector3.new(13.5, 0, 0.5), Vector3.new(-13.5, 0, -0.5))

-- Dummy, stage right: the town's training post, facing the podium; parented only on Fx chips at run time -----------------
local dummy = kit("Training_Post", "Dummy", stage, DUMMY_AT, -DUMMY_AT)
local post = dummy.PrimaryPart :: BasePart
post.PivotOffset = post.CFrame:ToObjectSpace(anchorDummy.CFrame) -- Dummy:GetPivot() == Anchor_Dummy.CFrame

stage.PrimaryPart = origin
stage.Parent = assets

-- Verify (read-only) ------------------------------------------------------------------------------------------------------
local problems = {}
local REQUIRED = { "Origin", "Anchor_Clone", "Anchor_Dummy", "Anchor_Board", "Anchor_Mannequin", "Turntable", "WearRing", "Mannequin", "Dummy", "Easel", "Lights" }
for _, name in REQUIRED do
	if not stage:FindFirstChild(name) then
		table.insert(problems, "missing " .. name)
	end
end
local function near(a: Vector3, b: Vector3): boolean
	return (a - b).Magnitude < 1e-3
end
if not near(anchorClone.Position, Vector3.new(0, 1, 0)) or anchorClone.CFrame.LookVector:Dot(NEG_Z) < 0.999 then table.insert(problems, "Anchor_Clone") end
if anchorDummy.CFrame.LookVector:Dot((Vector3.zero - DUMMY_AT).Unit) < 0.999 then table.insert(problems, "Anchor_Dummy faces") end
if not near(anchorMannequin.Position, Vector3.new(8, 0, 5)) then table.insert(problems, "Anchor_Mannequin") end
if not near(Turntable:GetPivot().Position, Vector3.zero) then table.insert(problems, "Turntable pivot") end
if not near(dummy:GetPivot().Position, anchorDummy.Position) or not near(Easel:GetPivot().Position, anchorBoard.Position)
	or not near(Mannequin:GetPivot().Position, anchorMannequin.Position) then
	table.insert(problems, "model pivots")
end
if not near(torso.Size, Vector3.new(1.5, 2.25, 0.75)) then table.insert(problems, "Mannequin.Torso size") end
if #WearRing:GetChildren() ~= 24 then table.insert(problems, "WearRing " .. #WearRing:GetChildren()) end
local parts, lit = 0, 0
for _, d in stage:GetDescendants() do
	if d:IsA("BasePart") then
		parts += 1
		if not d.Anchored or d.CanCollide or d.CanQuery or d.CanTouch or d.CastShadow then
			table.insert(problems, "flags " .. d:GetFullName())
		end
	elseif d:IsA("LuaSourceContainer") or d:IsA("Sound") then
		table.insert(problems, "forbidden " .. d.ClassName .. " " .. d:GetFullName())
	elseif d:IsA("Light") and d.Enabled then
		lit += 1
	end
	for attr in d:GetAttributes() do
		if attr:match("^Kit") then
			table.insert(problems, "Kit attribute " .. attr .. " on " .. d:GetFullName())
		end
	end
	if #CS:GetTags(d) > 0 then
		table.insert(problems, "tagged " .. d:GetFullName())
	end
end
if lit > 0 then table.insert(problems, lit .. " lights enabled") end
if parts ~= partCount then table.insert(problems, string.format("part tally %d ~= %d", parts, partCount)) end
if parts > 300 then table.insert(problems, "over the 300-part cap") end
-- the six faces of the interior box X -18..18, Y 0..22, Z -18..11 must each lie on a shell part (sampled every 0.5 stud)
local boxes = {}
for _, p in Shell:GetChildren() do
	if p:IsA("BasePart") then
		table.insert(boxes, { lo = p.Position - p.Size / 2, hi = p.Position + p.Size / 2 })
	end
end
local EPS = 0.01
local function covered(q: Vector3): boolean
	for _, b in boxes do
		if q.X >= b.lo.X - EPS and q.X <= b.hi.X + EPS and q.Y >= b.lo.Y - EPS and q.Y <= b.hi.Y + EPS and q.Z >= b.lo.Z - EPS and q.Z <= b.hi.Z + EPS then
			return true
		end
	end
	return false
end
local LO, HI = Vector3.new(-18, 0, -18), Vector3.new(18, 22, 11)
local holes = 0
local function sweep(axis: string, value: number)
	local a1, a2 = if axis == "X" then "Y" elseif axis == "Y" then "X" else "X", if axis == "Z" then "Y" else "Z"
	local u = (LO :: any)[a1] + 0.25
	while u < (HI :: any)[a1] do
		local v = (LO :: any)[a2] + 0.25
		while v < (HI :: any)[a2] do
			local c = { X = 0, Y = 0, Z = 0 }
			c[axis], c[a1], c[a2] = value, u, v
			if not covered(Vector3.new(c.X, c.Y, c.Z)) then
				holes += 1
			end
			v += 0.5
		end
		u += 0.5
	end
end
sweep("X", LO.X) sweep("X", HI.X) sweep("Y", LO.Y) sweep("Y", HI.Y) sweep("Z", LO.Z) sweep("Z", HI.Z)
if holes > 0 then table.insert(problems, holes .. " shell holes") end
if not rowFits then table.insert(problems, "a board row name is wider than its 130 px column at 22 px") end

local anchorsOk = true
for _, p in problems do
	if p:match("^missing") or p:match("^Anchor") or p:match("pivot") then
		anchorsOk = false
	end
end
local function partsIn(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
return string.format("parts %d worldkit %d anchors %s shell %s", parts, kitCount, if anchorsOk then "ok" else "BAD",
	if holes == 0 then "closed" else "OPEN") .. "\n" .. string.format(
	"shell %d, curtain %d, podium %d, turntable %d, ring %d, mannequin %d, easel %d, lights %d, props %d parts in %d pieces, dummy %d, anchors 5 | board rows: %s | problems: %s",
	partsIn(Shell), partsIn(Curtain), partsIn(PodiumBase), partsIn(Turntable), partsIn(WearRing), partsIn(Mannequin),
	partsIn(Easel), partsIn(Lights), partsIn(Props), #Props:GetChildren(), partsIn(dummy),
	table.concat(rowWidths, ", "), if #problems == 0 then "none" else table.concat(problems, "; "))
