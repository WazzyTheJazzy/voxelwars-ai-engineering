-- VoxelWars vault (voxel 3D round, slice 1): ReplicatedStorage.Assets.Vault, the treasure-vault room for the chest-opening cutscene.
-- Run in Studio with execute_luau (datamodel Edit). Plain Instance calls only (no _G.VW). Idempotent: it destroys and rebuilds its own Model.
-- Contract: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md section 2. The client clones this once and PivotTos it to Theme.Cutscene.StagePosition.
--
-- Model space (Origin = PrimaryPart = the floor-top centre, so the floor surface is y = 0 and the stage floor sits at StagePosition.Y):
--   interior X -22.5..22.5 (45), Y 0..27, Z -16.5..16.5 (33); 3-stud shell all round, so no sky shows through.
--   chest base centre Anchor_Chest (0, 0.6, 3), front faces -Z. Every camera sits on the -Z side and looks +Z.
--   Looking +Z, screen-RIGHT is -X, so the character at +X appears on the LEFT of the screen.
-- Everything is a Part (no meshes, wedges or cylinders), Anchored, CanCollide / CanQuery / CanTouch false. CastShadow true on the shell only
-- (four walls + ceiling; without the ceiling the sun would shine in). Block look = the MaterialVariants the hub already uses (VW_Stone, VW_Cobble,
-- VW_Quartz tinted gold, VW_Planks, VW_Obsidian). No rarity colour is stored anywhere: the lights below are neutral warm and all start off except ChestKey.
-- Cameras are framed for vertical FieldOfView 70, 16:9; each Cam_* part also carries a FieldOfView attribute (70) for the cutscene script.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, "wrong place")

local RS = game:GetService("ReplicatedStorage")
local MS = game:GetService("MaterialService")
local M = Enum.Material

-- layout constants ------------------------------------------------------------------------------------------------
local HX, HZ, HY = 22.5, 16.5, 27 -- half width, half depth, interior height
local CZ = 3 -- chest centre Z
local GOLD, GOLD_D = "#FFC83D", "#B8923A" -- the hub's two gold tints (SpawnPad GoldTile / GoldBevel)
local KIND = {
	stone = { M.Slate, "VW_Stone" },
	cobble = { M.Cobblestone, "VW_Cobble" },
	quartz = { M.Marble, "VW_Quartz" },
	planks = { M.WoodPlanks, "VW_Planks" },
	log = { M.Wood, "VW_Log" },
	dark = { M.Basalt, "VW_Obsidian" },
}

-- camera rig: position, look-at point, vertical FOV (all framed for 16:9) -------------------------------------------
-- Chosen by a numeric search over NDC bounds (chest 6 x 4.6 x 4, character 3 x 6 x 0.75 at Anchor_Character, a 3.4-stud item at the mouth,
-- at Anchor_ItemRest and at the raised hands), not by eye. NDC is -1..1; screen-left is +X.
--   Wide   : whole back wall in frame, chest drop height 21 at NDC y 0.88, the character's feet at -0.97.
--   Medium : chest + whole character, pair x -0.54..0.53, y -0.69..0.49.
--   Close  : lid x -0.12..0.72 (42% of the width), y -0.22..0.33; the character's upper body at the left edge.
--   Crane  : pitch 20 degrees up; lid, whole character, item at mid-rise, at rest and at the raised hands all inside +-0.85.
--   End    : chest + character + item at rest inside y -0.49..0.58, so the top 21% (text) and bottom 25% (buttons) are free.
local CAMS = {
	Cam_Wide = { pos = Vector3.new(0, 7.5, -15.4), at = Vector3.new(0, 9.0, 3), fov = 70 },
	Cam_Medium = { pos = Vector3.new(2.4, 4.6, -8.8), at = Vector3.new(3.2, 3.0, 3), fov = 70 },
	Cam_Close = { pos = Vector3.new(0, 3.0, -5.4), at = Vector3.new(2.5, 4.5, 3), fov = 70 },
	Cam_Crane = { pos = Vector3.new(2.6, 1.0, -9.5), at = Vector3.new(3.0, 5.6, 3), fov = 70 },
	Cam_End = { pos = Vector3.new(3.0, 3.0, -14.2), at = Vector3.new(3.0, 4.5, 3), fov = 70 },
}

-- model + part helper ---------------------------------------------------------------------------------------------
local assets = RS:FindFirstChild("Assets")
if not assets then
	assets = Instance.new("Folder")
	assets.Name = "Assets"
	assets.Parent = RS
end
local old = assets:FindFirstChild("Vault")
if old then old:Destroy() end

local vault = Instance.new("Model")
vault.Name = "Vault"
local function folder(name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = vault
	return f
end
local Shell, Pillars, Door, Shelves, Props = folder("Shell"), folder("Pillars"), folder("VaultDoor"), folder("Shelves"), folder("Props")

local count = 0
-- B(parent, name, cx, cy, cz, sx, sy, sz, kind, hex, o): o.shadow, o.hidden, o.neon, o.cf
local function B(parent, name, cx, cy, cz, sx, sy, sz, kind, hex, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = o.cf or CFrame.new(cx, cy, cz)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = o.shadow == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local k = KIND[kind]
	if k then
		p.Material = k[1]
		if MS:FindFirstChild(k[2]) then p.MaterialVariant = k[2] end
	else
		p.Material = o.neon and M.Neon or M.SmoothPlastic
	end
	p.Color = Color3.fromHex(hex or "#FFFFFF")
	if o.hidden then p.Transparency = 1 end
	p.Parent = parent
	count += 1
	return p
end
local function marker(name, cf) -- invisible 1 x 1 x 1 anchor / camera / light holder, a direct child of the Vault
	return B(vault, name, 0, 0, 0, 1, 1, 1, nil, "#FFFFFF", { hidden = true, cf = cf })
end

-- shell: floor, ceiling, four walls, bands -----------------------------------------------------------------------
-- neutral stone on purpose: coloured light (the rarity glow) reads truest on grey, and the torches supply the warmth
local WALL, FLOOR, CEIL, TRIM = "#C2BDB5", "#928F8A", "#6E6B67", "#8C8A86"
local COURSE_A, COURSE_B = "#CFCAC2", "#B9B5AE"
B(Shell, "Floor", 0, -1.5, 0, 51, 3, 39, "stone", FLOOR)
B(Shell, "Ceiling", 0, HY + 1.5, 0, 51, 3, 39, "cobble", CEIL, { shadow = true })
B(Shell, "Wall_PosZ", 0, HY / 2, HZ + 1.5, 51, HY, 3, "stone", WALL, { shadow = true })
B(Shell, "Wall_NegZ", 0, HY / 2, -HZ - 1.5, 51, HY, 3, "stone", WALL, { shadow = true })
B(Shell, "Wall_PosX", HX + 1.5, HY / 2, 0, 3, HY, 33, "stone", WALL, { shadow = true })
B(Shell, "Wall_NegX", -HX - 1.5, HY / 2, 0, 3, HY, 33, "stone", WALL, { shadow = true })
local function ring(name, y, h, depth, kind, hex) -- a band that hugs the four interior wall faces without overlapping itself
	B(Shell, name .. "_PosZ", 0, y, HZ - depth / 2, 2 * HX - 2 * depth, h, depth, kind, hex)
	B(Shell, name .. "_NegZ", 0, y, -HZ + depth / 2, 2 * HX - 2 * depth, h, depth, kind, hex)
	B(Shell, name .. "_PosX", HX - depth / 2, y, 0, depth, h, 2 * HZ, kind, hex)
	B(Shell, name .. "_NegX", -HX + depth / 2, y, 0, depth, h, 2 * HZ, kind, hex)
end
ring("Plinth", 1.5, 3, 0.6, "cobble", TRIM)
ring("GoldFrieze", 24.3, 0.6, 0.4, "quartz", GOLD_D)
ring("Cornice", 26.25, 1.5, 0.5, "cobble", TRIM)
for i = 1, 7 do -- stone-brick courses (3 studs each, alternating shade) between the plinth and the gold frieze; the front wall is never seen
	local y, hex = 3 + 3 * (i - 1) + 1.5, (i % 2 == 1) and COURSE_A or COURSE_B
	B(Shell, "Course_PosZ_" .. i, 0, y, HZ - 0.1, 2 * HX - 0.4, 3, 0.2, "stone", hex)
	B(Shell, "Course_PosX_" .. i, HX - 0.1, y, 0, 0.2, 3, 2 * HZ, "stone", hex)
	B(Shell, "Course_NegX_" .. i, -HX + 0.1, y, 0, 0.2, 3, 2 * HZ, "stone", hex)
end
for i, z in ipairs({ -12, -5, 5.5, 9 }) do -- ceiling beams stop at the cornice
	B(Shell, "CeilingBeam_" .. i, 0, 26.25, z, 44, 1.5, 1.5, "planks", "#7A5A3A")
end

-- pillars: cream marble shaft, stone base and cap, four gold bands -------------------------------------------------
local function pillar(name, x, z)
	B(Pillars, name .. "_Shaft", x, 13.5, z, 3, 27, 3, "quartz", "#E2D6BC")
	B(Pillars, name .. "_Base", x, 0.75, z, 4.2, 1.5, 4.2, "cobble", TRIM)
	B(Pillars, name .. "_Cap", x, 26.25, z, 4.2, 1.5, 4.2, "cobble", TRIM)
	for i, y in ipairs({ 4, 10, 16, 22 }) do
		B(Pillars, name .. "_GoldBand_" .. i, x, y, z, 3.6, 1, 3.6, "quartz", GOLD)
	end
end
pillar("Pillar_BackPosX", 9.2, 13.5)
pillar("Pillar_BackNegX", -9.2, 13.5)
pillar("Pillar_MidPosX", 15, 2)
pillar("Pillar_MidNegX", -15, 2)

-- vault door on the back wall: dark iron slab in a gold frame, an iron wheel (square octagon ring, hub and two spokes) and eight gold bolts.
-- Dark and quiet on purpose, so the light beams and the rising item read against it (no gold behind the chest).
local DOOR_FACE = HZ - 1.2 -- the slab's front face
B(Door, "VaultDoor_Slab", 0, 7.5, HZ - 0.6, 12, 15, 1.2, "dark", "#8E8E9C")
B(Door, "VaultDoor_FramePosX", 6.5, 7.5, HZ - 0.9, 1, 15, 1.8, "quartz", GOLD_D) -- posts stop at y 15, the top bar sits on them (no shared faces)
B(Door, "VaultDoor_FrameNegX", -6.5, 7.5, HZ - 0.9, 1, 15, 1.8, "quartz", GOLD_D)
B(Door, "VaultDoor_FrameTop", 0, 15.5, HZ - 0.9, 14, 1, 1.8, "quartz", GOLD_D)
local WHEEL_HEX, WHEEL_Y = "#B4B4C4", 7.5
B(Door, "VaultDoor_WheelHub", 0, WHEEL_Y, DOOR_FACE - 0.4, 1.8, 1.8, 0.8, "dark", WHEEL_HEX)
B(Door, "VaultDoor_WheelSpokeH", 0, WHEEL_Y, DOOR_FACE - 0.25, 6.6, 0.7, 0.5, "dark", WHEEL_HEX)
B(Door, "VaultDoor_WheelSpokeV", 0, WHEEL_Y, DOOR_FACE - 0.25, 0.7, 6.6, 0.5, "dark", WHEEL_HEX)
B(Door, "VaultDoor_WheelRingTop", 0, WHEEL_Y + 3.3, DOOR_FACE - 0.25, 4.4, 0.7, 0.5, "dark", WHEEL_HEX)
B(Door, "VaultDoor_WheelRingBottom", 0, WHEEL_Y - 3.3, DOOR_FACE - 0.25, 4.4, 0.7, 0.5, "dark", WHEEL_HEX)
B(Door, "VaultDoor_WheelRingPosX", 3.3, WHEEL_Y, DOOR_FACE - 0.25, 0.7, 4.4, 0.5, "dark", WHEEL_HEX)
B(Door, "VaultDoor_WheelRingNegX", -3.3, WHEEL_Y, DOOR_FACE - 0.25, 0.7, 4.4, 0.5, "dark", WHEEL_HEX)
for _, sx in ipairs({ 1, -1 }) do
	for _, sy in ipairs({ 1, -1 }) do
		B(Door, string.format("VaultDoor_WheelCorner_%s%s", sx == 1 and "Pos" or "Neg", sy == 1 and "Up" or "Down"),
			sx * 2.75, WHEEL_Y + sy * 2.75, DOOR_FACE - 0.25, 1.1, 1.1, 0.5, "dark", WHEEL_HEX)
	end
end
local BOLTS = { { 5, 1.2 }, { -5, 1.2 }, { 5, 7.5 }, { -5, 7.5 }, { 5, 13.8 }, { -5, 13.8 }, { 0, 1.2 }, { 0, 13.8 } }
for i, b in ipairs(BOLTS) do
	B(Door, "VaultDoor_Bolt_" .. i, b[1], b[2], DOOR_FACE - 0.2, 0.8, 0.8, 0.4, "quartz", GOLD)
end

-- pedestal (two low tiers; the top is 0.6 above the floor) ----------------------------------------------------------
B(Props, "Pedestal_LowerStep", 0, 0.15, CZ, 10, 0.3, 8, "cobble", "#9A9288")
B(Props, "Pedestal_UpperStep", 0, 0.45, CZ, 8, 0.3, 6, "quartz", "#D8CDB6")
B(Props, "Pedestal_GoldRim_Front", 0, 0.675, CZ - 2.85, 8, 0.15, 0.3, "quartz", GOLD)
B(Props, "Pedestal_GoldRim_Back", 0, 0.675, CZ + 2.85, 8, 0.15, 0.3, "quartz", GOLD)
B(Props, "Pedestal_GoldRim_PosX", 3.85, 0.675, CZ, 0.3, 0.15, 5.4, "quartz", GOLD)
B(Props, "Pedestal_GoldRim_NegX", -3.85, 0.675, CZ, 0.3, 0.15, 5.4, "quartz", GOLD)

-- FloorKick: 12 plates around the pedestal that hop on the chest's impact. Top at y 0.15 (clear of the floor top, so no z-fight);
-- the 0.65 below the floor top is hidden in the floor slab. The two plates at the character's corner (+-6.8, -2.6) are left out.
local kick = Instance.new("Folder")
kick.Name = "FloorKick"
kick.Parent = vault
local PLATES = { -- 2.8 square on a 3.4 grid, 0.2 or more between any two, 0.2 or more from the lower step
	{ -3.4, CZ - 5.6 }, { 0, CZ - 5.6 }, { 3.4, CZ - 5.6 },
	{ -6.8, CZ + 5.8 }, { -3.4, CZ + 5.8 }, { 0, CZ + 5.8 }, { 3.4, CZ + 5.8 }, { 6.8, CZ + 5.8 },
	{ 6.8, CZ - 0.4 }, { -6.8, CZ - 0.4 }, { 6.8, CZ + 2.8 }, { -6.8, CZ + 2.8 },
}
for i, xz in ipairs(PLATES) do
	B(kick, string.format("FloorPlate_%02d", i), xz[1], -0.25, xz[2], 2.8, 0.8, 2.8, "stone", (i % 2 == 0) and "#C2B8A8" or "#B0A698")
end

-- gold and crates ---------------------------------------------------------------------------------------------------
local function pile(parent, name, x, y0, z, w, d) -- stepped gold pyramid, three tiers of 0.8 (x/z in world axes)
	B(parent, name .. "_Tier1", x, y0 + 0.4, z, w, 0.8, d, "quartz", GOLD_D)
	B(parent, name .. "_Tier2", x, y0 + 1.2, z, w * 0.72, 0.8, d * 0.78, "quartz", GOLD)
	B(parent, name .. "_Tier3", x, y0 + 2.0, z, w * 0.44, 0.8, d * 0.55, "quartz", GOLD)
end
local function crate(parent, name, x, y0, z, s) -- small closed crate with an iron band 0.05 proud on every side
	B(parent, name, x, y0 + s / 2, z, s, s, s, "planks", "#A07A4C")
	B(parent, name .. "_Band", x, y0 + s / 2, z, s + 0.1, 0.5, s + 0.1, "dark", "#8E8E9C")
end

-- shelf unit: length 9 along u, depth 2.6 from the wall (v), three bays. orient "back": u runs along +X on the +Z wall;
-- orient "side": u runs along +Z on the wall at x = sgn * 22.5. Items are { kind, u } per bay; bay floors are y 0, 4, 8.
local BAY_Y = { 0, 4, 8 }
local function shelfUnit(tag, orient, c, sgn, layout)
	local function box(name, u, y, v, lu, sy, lv, kind, hex)
		if orient == "back" then return B(Shelves, tag .. "_" .. name, c + u, y, HZ - v, lu, sy, lv, kind, hex) end
		return B(Shelves, tag .. "_" .. name, sgn * (HX - v), y, c + u, lv, sy, lu, kind, hex)
	end
	local function world(u, v) -- shelf-local (u, v) to world (x, z)
		if orient == "back" then return c + u, HZ - v end
		return sgn * (HX - v), c + u
	end
	local D = 2.6
	-- board tops are y 4.0, 8.0, 12.1: the last one clears the course seam at y 12 so no two up-facing faces share a plane
	box("PostA", -4.2, 6.05, D / 2, 0.6, 12.1, D, "planks", "#7A5636")
	box("PostB", 4.2, 6.05, D / 2, 0.6, 12.1, D, "planks", "#7A5636")
	for i, y in ipairs({ 3.7, 7.7, 11.8 }) do
		box("Board_" .. i, 0, y, D / 2, 7.8, 0.6, D, "planks", "#8A6440")
	end
	for bay, items in ipairs(layout) do
		local y0 = BAY_Y[bay]
		for n, item in ipairs(items) do
			local x, z = world(item[2], D / 2)
			local nm = string.format("%s_Bay%d_%s%d", tag, bay, item[1], n)
			if item[1] == "pile" then
				if orient == "back" then pile(Shelves, nm, x, y0, z, 3.6, 1.9) else pile(Shelves, nm, x, y0, z, 1.9, 3.6) end
			elseif item[1] == "crate" then
				crate(Shelves, nm, x, y0, z, 1.9)
			elseif item[1] == "bars" then
				if orient == "back" then
					B(Shelves, nm .. "_A", x, y0 + 0.25, z, 1.6, 0.5, 0.8, "quartz", GOLD)
					B(Shelves, nm .. "_B", x + 0.3, y0 + 0.75, z, 1.6, 0.5, 0.8, "quartz", GOLD_D)
				else
					B(Shelves, nm .. "_A", x, y0 + 0.25, z, 0.8, 0.5, 1.6, "quartz", GOLD)
					B(Shelves, nm .. "_B", x, y0 + 0.75, z + 0.3, 0.8, 0.5, 1.6, "quartz", GOLD_D)
				end
			end
		end
	end
end
-- bay interior is u -3.9..3.9 (7.8): a pile is 3.6 wide, a crate 1.9 (band 2.0), two bars 1.6 each
local LAYOUT_A = {
	{ { "pile", -2.1 }, { "crate", 0.75 }, { "crate", 2.85 } },
	{ { "crate", -2.85 }, { "crate", -0.75 }, { "pile", 2.1 } },
	{ { "pile", -2.1 }, { "bars", 1.0 }, { "bars", 2.8 } },
}
local LAYOUT_B = {
	{ { "crate", -2.85 }, { "crate", -0.75 }, { "pile", 2.1 } },
	{ { "pile", -2.1 }, { "bars", 1.0 }, { "bars", 2.8 } },
	{ { "crate", -2.85 }, { "pile", 1.5 } },
}
shelfUnit("Shelf_BackPosX", "back", 16, 1, LAYOUT_A)
shelfUnit("Shelf_BackNegX", "back", -16, 1, LAYOUT_B)
shelfUnit("Shelf_SidePosX", "side", 9, 1, LAYOUT_B)
shelfUnit("Shelf_SideNegX", "side", 9, -1, LAYOUT_A)

-- floor props that frame the pedestal from behind and the sides
pile(Props, "FloorGold_PosX", 4.8, 0, 12.3, 3.6, 1.9)
pile(Props, "FloorGold_NegX", -4.8, 0, 12.3, 3.6, 1.9)
for _, s in ipairs({ 1, -1 }) do
	local n = s == 1 and "PosX" or "NegX"
	crate(Props, "FloorCrate_" .. n .. "_Low", s * 13.4, 0, 8.4, 2.6)
	crate(Props, "FloorCrate_" .. n .. "_High", s * 13.7, 2.6, 8.2, 2)
end

-- torches: the Torch_n part is the flame block (Neon ember, holds the Flame emitter and the Glow light, both off). Stick and bracket sit in Props.
-- Every torch is on a wall plane perpendicular to X: wallX is the face, d points into the room.
local function torch(i, wallX, d, y, z)
	B(Props, "Torch_" .. i .. "_Bracket", wallX + d * 0.2, y, z, 0.4, 1.4, 1.4, "dark", "#6A6A78")
	B(Props, "Torch_" .. i .. "_Stick", wallX + d * 0.8, y, z, 0.8, 2.4, 0.8, "log", "#FFFFFF")
	local flame = B(vault, "Torch_" .. i, wallX + d * 0.8, y + 1.65, z, 0.9, 0.9, 0.9, nil, "#E87A22", { neon = true })
	local fx = Instance.new("ParticleEmitter")
	fx.Name = "Flame"
	fx.Enabled = false
	fx.Texture = "rbxasset://textures/particles/fire_main.dds" -- the engine's own fire sprite (local content, not an uploaded asset)
	fx.Rate = 13
	fx.Lifetime = NumberRange.new(0.45, 0.8)
	fx.Speed = NumberRange.new(1.5, 2.5)
	fx.Acceleration = Vector3.new(0, 4, 0)
	fx.SpreadAngle = Vector2.new(12, 12)
	fx.EmissionDirection = Enum.NormalId.Top
	fx.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0.1) })
	fx.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	fx.Color = ColorSequence.new(Color3.fromRGB(255, 226, 130), Color3.fromRGB(255, 110, 30))
	fx.LightEmission = 1
	fx.Rotation = NumberRange.new(0, 0)
	fx.RotSpeed = NumberRange.new(0, 0)
	fx.Parent = flame
	local glow = Instance.new("PointLight")
	glow.Name = "Glow"
	glow.Enabled = false
	glow.Color = Color3.fromRGB(255, 170, 90)
	glow.Range = 26
	glow.Brightness = 1.6
	glow.Shadows = false
	glow.Parent = flame
end
torch(1, 7.7, -1, 7.2, 13.5) -- on the inner faces of the two back pillars (shaft face x = 9.2 - 1.5), between the gold bands
torch(2, -7.7, 1, 7.2, 13.5)
torch(3, HX, -1, 9, 15.2) -- side walls near the back corners
torch(4, -HX, 1, 9, 15.2)
torch(5, HX, -1, 9, 2.4) -- side walls beside the pedestal
torch(6, -HX, 1, 9, 2.4)

-- anchors, lights and cameras (direct children of the Vault) --------------------------------------------------------
local origin = marker("Origin", CFrame.new(0, 0, 0))
marker("Anchor_Chest", CFrame.new(0, 0.6, CZ))
-- feet of the character, on the floor beside the lower step, facing 45 degrees between the camera (-Z) and the chest (-X). The 3 x 6 x 0.75 rig,
-- turned 45 degrees, has its nearest corner about 2.4 studs from the chest's front-left corner (3, 0.6, 1) and 0.17 clear of the lower step.
local charPos = Vector3.new(6.5, 0, CZ - 3.8)
marker("Anchor_Character", CFrame.lookAt(charPos, charPos + Vector3.new(-1, 0, -1)))
marker("Anchor_ItemRest", CFrame.new(0, 8.6, CZ - 1.2)) -- a 3.4-stud item spans y 6.9..10.3, 1.7 above the chest top, in front of the open lid

local roomLights = { { 13, 14, CZ - 6 }, { -13, 14, CZ - 6 }, { 13, 14, CZ + 8 }, { -13, 14, CZ + 8 } }
for i, p in ipairs(roomLights) do
	local holder = marker("RoomLight_" .. i, CFrame.new(p[1], p[2], p[3]))
	local l = Instance.new("PointLight")
	l.Name = "Light"
	l.Enabled = false
	l.Range = 40
	l.Brightness = 2
	l.Color = Color3.fromRGB(255, 236, 205)
	l.Shadows = false
	l.Parent = holder
end

local keyPos, keyAt = Vector3.new(0, 22, CZ - 9), Vector3.new(0, 2, CZ)
local keyHolder = marker("ChestKey", CFrame.lookAt(keyPos, keyAt))
local key = Instance.new("SpotLight")
key.Name = "Key"
key.Face = Enum.NormalId.Front
key.Angle = 75
key.Range = 48
key.Brightness = 3
key.Color = Color3.fromRGB(255, 232, 200)
key.Shadows = false
key.Enabled = true
key.Parent = keyHolder

for name, c in pairs(CAMS) do
	local cam = marker(name, CFrame.lookAt(c.pos, c.at))
	cam:SetAttribute("FieldOfView", c.fov)
end

vault.PrimaryPart = origin
vault.Parent = assets
return string.format("Vault built: %d parts under %s", count, vault:GetFullName())
