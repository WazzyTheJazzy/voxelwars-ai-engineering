--[[
	WorldBuilder — builds the whole map from code (terrain, pond, dock, plaza, aquarium plots,
	decor). Blender assets from ReplicatedStorage.Assets are used where present; otherwise
	primitive stand-ins. Other services only use WorldBuilder.Info — keep those names.

	Layout (top-down, +Z = out onto the lake, shore at z = 0):

	   lake ... buoys mark the zones by cast distance ...  z up to 1400
	   [  West  ][ Center T ][  East  ]   z 40..50  (end of the pier, deep, Lurker zone)
	              [ pier ]                z -12..40
	   ~~~~~~~~~~~~~ shore z = 0 ~~~~~~~~~~ (grass bank 4 studs above the water)
	   ROD SHOP      SPAWN      FISH MARKET    z ~ -30
	        [leaderboards]                     z ~ -50
	   PLOT PLOT                  PLOT PLOT    z ~ -85, -130   (player aquariums)

	Heights: water surface y=0, grass y=4, dock top y=6 (2 studs above the grass: the deck never
	touches terrain). A ramp leads from the grass up onto the pier.
]]

local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Assets = require(Shared.Assets)
local Formulas = require(Shared.Formulas)

local WorldBuilder = {}

export type Zone = { name: string, cframe: CFrame, size: Vector3 }
export type Slot = { index: number, cframe: CFrame, pedestal: Model, glass: Instance?, fishCFrame: CFrame }
export type Plot = {
	index: number,
	origin: CFrame,
	model: Model,
	slots: { Slot },
	pad: BasePart,
	padLabel: TextLabel,
	sign: TextLabel,
}

WorldBuilder.Info = {
	dockParts = {} :: { BasePart },
	zones = {} :: { Zone },
	sellPrompt = nil :: ProximityPrompt?,
	shopPrompt = nil :: ProximityPrompt?,
	sellPosition = Vector3.zero,
	map = nil :: Folder?,
	beacons = {} :: { { flame: BasePart, prompt: ProximityPrompt } },
	leaderboards = {} :: { [string]: { Title: TextLabel, Rows: Frame } },
	plots = {} :: { Plot },
	spawnPosition = Vector3.zero,
	pondCheck = "not run",
	ringParts = {} :: { BasePart },
	ledges = {} :: { { index: number, cframe: CFrame, top: number, pool: BasePart, size: Vector3 } },
}

local WOOD = Color3.fromRGB(140, 95, 60)
local DARK_WOOD = Color3.fromRGB(90, 60, 38)
local GY = Config.GROUND_Y
local WL = Config.WATER_LEVEL
local DT = Config.DOCK_TOP

local function part(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		if k ~= "Parent" then
			(p :: any)[k] = v
		end
	end
	p.Parent = props.Parent
	return p
end

local function billboard(adornee: BasePart, text: string, color: Color3, offsetY: number, maxDistance: number?, size: UDim2?): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = size or UDim2.fromOffset(240, 60)
	gui.StudsOffset = Vector3.new(0, offsetY, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = maxDistance or 120
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = Color3.new(0, 0, 0)
	stroke.Parent = label
	label.Parent = gui
	gui.Parent = adornee
	return label
end

-- Place a Blender asset (scaled by one axis) or run the fallback builder. Returns the instance.
local function asset(name: string, cframe: CFrame, parent: Instance, opts: { [string]: any }?, fallback: (() -> Instance)?): Instance?
	local m = Assets.spawn(name, cframe, opts)
	if m then
		m.Parent = parent
		return m
	end
	if fallback then
		local f = fallback()
		f.Parent = parent
		return f
	end
	return nil
end

---------------------------------------------------------------------------
-- Terrain: a real basin. Ground (dirt under grass) everywhere, then the lake is carved row by
-- row along z following Config.lakeCenterX / lakeHalfWidth: mud bed, water, air above water.
---------------------------------------------------------------------------
local hills: { { c: Vector3, r: number } } = {}

local function buildTerrain()
	table.clear(hills)
	--[[ IMPORTANT (this is what broke v3/v4): Roblox stores terrain WATER separately from solid
	material, so FillBlock(Water) only fills EMPTY space — it never replaces ground. Every body of
	water is therefore built in three steps: 1) shape it in solid ground, 2) carve it out with Air,
	3) pour Water into the carved space. ]]
	local terrain = workspace.Terrain
	terrain:Clear()
	terrain.WaterColor = Color3.fromRGB(30, 120, 140)
	terrain.WaterTransparency = 0.3
	terrain.WaterReflectance = 0.6
	terrain.WaterWaveSize = 0.2
	terrain.WaterWaveSpeed = 12
	pcall(function()
		terrain:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(95, 165, 70))
		terrain:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(225, 205, 150))
		terrain:SetMaterialColor(Enum.Material.Mud, Color3.fromRGB(70, 58, 45))
	end)

	local depth = Config.LAKE_DEPTH
	local bands = math.floor(depth / 4)
	local x0, x1 = -340, 340
	local z0, z1 = -200, Config.LAKE_LENGTH + 120
	local chunk = 160
	-- 1) land: dirt with a grass top, in chunks (huge single fills can hit engine limits)
	for x = x0, x1 - 1, chunk do
		for z = z0, z1 - 1, chunk do
			local sx = math.min(chunk, x1 - x)
			local sz = math.min(chunk, z1 - z)
			local cx, cz = x + sx / 2, z + sz / 2
			terrain:FillBlock(CFrame.new(cx, (WL - depth - 12 + WL) / 2, cz), Vector3.new(sx, depth + 12, sz), Enum.Material.Ground)
			terrain:FillBlock(CFrame.new(cx, (WL + GY) / 2, cz), Vector3.new(sx, GY - WL, sz), Enum.Material.Grass)
		end
	end
	-- 2) the lake, one 4-stud row at a time along z
	local beach = Config.BEACH_WIDTH
	for z = -8, Config.LAKE_LENGTH - 4, 4 do
		local zc = z + 2
		local zq = math.max(zc, 2)
		local cx = Config.lakeCenterX(zq)
		local hw = Config.lakeHalfWidth(zq)
		if hw > 6 or zc < 0 then
			if zc < 0 then
				-- the beach curving round the near end of the cove (slopes down toward the water)
				local w = (Config.lakeHalfWidth(2) + beach) * math.sqrt(math.max(0, 1 - (zc / 10) ^ 2))
				if w > 2 then
					terrain:FillBlock(CFrame.new(cx, (WL - 4 + GY) / 2, zc), Vector3.new(w * 2 + 12, GY - WL + 4, 4), Enum.Material.Sand)
					terrain:FillBlock(CFrame.new(cx, WL + 3, zc), Vector3.new(w * 2, 2, 4), Enum.Material.Air)
				end
				continue
			end
			-- shape: a sand rim (beach + shallows) and a mud-lined bowl, all solid for now
			terrain:FillBlock(CFrame.new(cx, (WL - 8 + GY) / 2, zc), Vector3.new((hw + beach + 6) * 2, GY - WL + 8, 4), Enum.Material.Sand)
			terrain:FillBlock(CFrame.new(cx, WL - depth / 2 - 6, zc), Vector3.new((hw + 2) * 2, depth + 4, 4), Enum.Material.Mud)
			-- carve: above the waterline (full + half-height bands make a sloping beach)
			terrain:FillBlock(CFrame.new(cx, WL + 2, zc), Vector3.new((hw + 3) * 2, 4, 4), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(cx, WL + 3, zc), Vector3.new((hw + beach) * 2, 2, 4), Enum.Material.Air)
			terrain:FillBlock(CFrame.new(cx, GY + 4, zc), Vector3.new((hw + beach + 2) * 2, 8, 4), Enum.Material.Air)
			-- carve + fill the underwater bowl, band by band (narrower as it gets deeper)
			for k = 0, bands - 1 do
				local w = math.max(6, hw - k * Config.LAKE_SLOPE)
				local cf = CFrame.new(cx, WL - 4 * k - 2, zc)
				local size = Vector3.new(w * 2, 4, 4)
				terrain:FillBlock(cf, size, Enum.Material.Air)
				terrain:FillBlock(cf, size, Enum.Material.Water)
			end
		end
	end
	-- 2b) rolling hills toward the edges of the map (kept away from the lake, plaza, plots, tower)
	local hillRng = Random.new(7)
	local placed = 0
	for _ = 1, 400 do
		if placed >= 22 then
			break
		end
		local hx, hz = hillRng:NextNumber(-330, 330), hillRng:NextNumber(-195, 700)
		local r = hillRng:NextNumber(28, 60)
		local zq = math.clamp(hz, 0, Config.LAKE_LENGTH)
		local farFromLake = math.abs(hx - Config.lakeCenterX(zq)) > Config.lakeHalfWidth(zq) + Config.BEACH_WIDTH + r + 25 or hz < -r - 30
		local tower = Config.TOWER_CENTER
		local farFromTower = (Vector2.new(hx, hz) - Vector2.new(tower.X, tower.Z)).Magnitude > r + 70
		local farFromPlaza = math.abs(hx) > 70 + r or hz < -200 or hz > 60 + r
		local farFromPlots = not (math.abs(hx) > 40 and math.abs(hx) < 200 + r and hz < -40 + r and hz > -175 - r)
		if farFromLake and farFromTower and farFromPlaza and farFromPlots then
			placed += 1
			local c = Vector3.new(hx, GY - r * 0.72, hz)
			terrain:FillBall(c, r, Enum.Material.Grass)
			table.insert(hills, { c = c, r = r })
		end
	end
	-- 2c) cobblestone paths: spawn → pier, spawn → stalls, plaza → plots, plaza → waterfall
	local function path(a: Vector2, b: Vector2, width: number)
		local d = b - a
		local len = d.Magnitude
		local steps = math.ceil(len / 4)
		for i = 0, steps do
			local p = a + d * (i / steps)
			terrain:FillBlock(CFrame.new(p.X, GY - 0.5, p.Y), Vector3.new(width, 1, width), Enum.Material.Cobblestone)
		end
	end
	path(Vector2.new(0, -36), Vector2.new(0, -21), 8)
	path(Vector2.new(-20, -30), Vector2.new(20, -30), 6)
	path(Vector2.new(0, -36), Vector2.new(0, -62), 7)
	path(Vector2.new(-160, -62), Vector2.new(160, -62), 7)
	for _, x in { -150, -95, 95, 150 } do
		path(Vector2.new(x, -62), Vector2.new(x, -68), 6)
		path(Vector2.new(x, -110), Vector2.new(x, -114), 6)
	end
	path(Vector2.new(-185, -62), Vector2.new(-185, -112), 6)
	path(Vector2.new(185, -62), Vector2.new(185, -112), 6)
	path(Vector2.new(-185, -112), Vector2.new(-60, -112), 6)
	path(Vector2.new(60, -112), Vector2.new(185, -112), 6)
	path(Vector2.new(20, -30), Vector2.new(150, -18), 6)
	path(Vector2.new(150, -18), Vector2.new(150, 12), 6)
	-- 3) THE DROP: rock walls, then carve the shaft through the lake bed, then fill it with water
	local hole = Config.SINKHOLE_CENTER
	local wallTop = WL - depth - 4
	terrain:FillCylinder(CFrame.new(hole.X, (wallTop + Config.SHAFT_BOTTOM) / 2, hole.Z), wallTop - Config.SHAFT_BOTTOM, Config.SHAFT_WALL_RADIUS, Enum.Material.Basalt)
	local waterBottom = Config.SHAFT_BOTTOM + 12
	local shaftCF = CFrame.new(hole.X, (WL + waterBottom) / 2, hole.Z)
	terrain:FillCylinder(shaftCF, WL - waterBottom, Config.HOLE_RADIUS - 2, Enum.Material.Air)
	terrain:FillCylinder(shaftCF, WL - waterBottom, Config.HOLE_RADIUS - 2, Enum.Material.Water)
	-- 4) THE WATERFALL: the rock pillar, and a plunge pool where the water lands
	local tower = Config.TOWER_CENTER
	-- an organic rock spire (not a chimney): a rocky mound at the foot, then stacked segments that
	-- taper and bulge as they rise. The core never goes below TOWER_RADIUS - 2 so ledges stay attached.
	-- a modest rocky foot (flush with the grass before the base ledge, so nothing gets buried)
	terrain:FillBall(Vector3.new(tower.X, GY - 28, tower.Z), 46, Enum.Material.Rock)
	terrain:FillBall(Vector3.new(tower.X + 20, GY - 16, tower.Z + 22), 30, Enum.Material.Slate)
	local seg = 22
	for h = -10, Config.TOWER_HEIGHT, seg / 2 do
		local c, r = WorldBuilder.spire(h)
		terrain:FillCylinder(CFrame.new(c.X, GY + h, c.Z), seg, r, if math.floor(h / seg) % 3 == 0 then Enum.Material.Slate else Enum.Material.Rock)
	end
	-- a cap of grass and moss at the summit
	terrain:FillCylinder(CFrame.new(tower.X, GY + Config.TOWER_HEIGHT + 1, tower.Z), 4, Config.TOWER_RADIUS - 2, Enum.Material.Grass)
	local pool = WorldBuilder.plungePoolCenter()
	terrain:FillCylinder(CFrame.new(pool.X, WL - 6, pool.Z), 16, 17, Enum.Material.Sand)
	terrain:FillCylinder(CFrame.new(pool.X, (WL - 10 + GY + 4) / 2, pool.Z), GY + 4 - (WL - 10), 14, Enum.Material.Air)
	terrain:FillCylinder(CFrame.new(pool.X, WL - 5, pool.Z), 10, 14, Enum.Material.Water)
end

-- Height of the grass at (x, z), counting the rolling hills (for placing trees and bushes).
function WorldBuilder.surfaceY(x: number, z: number): number
	local y = GY
	for _, h in hills do
		local d = Vector2.new(x - h.c.X, z - h.c.Z).Magnitude
		if d < h.r then
			y = math.max(y, h.c.Y + math.sqrt(h.r * h.r - d * d))
		end
	end
	return y
end

-- The waterfall spire's centre (x, z) and radius at height h above the grass. Shared by the
-- terrain and the ledge placement, so every ledge is anchored into the rock.
function WorldBuilder.spire(h: number): (Vector3, number)
	local tower = Config.TOWER_CENTER
	local t = math.clamp(h / Config.TOWER_HEIGHT, 0, 1)
	local r = math.max(Config.TOWER_RADIUS - 2, Config.TOWER_RADIUS + 9 * (1 - t) + 4 * math.sin(h / 33) - 2)
	return Vector3.new(tower.X + 3 * math.sin(h / 51), 0, tower.Z + 3 * math.cos(h / 67)), r
end

-- Where the waterfall lands (at the foot of the pillar, on the side the water pours down).
function WorldBuilder.plungePoolCenter(): Vector3
	local tower = Config.TOWER_CENTER
	local a = math.rad(126)
	return Vector3.new(tower.X + math.cos(a) * (Config.TOWER_RADIUS + 12), WL, tower.Z + math.sin(a) * (Config.TOWER_RADIUS + 12))
end

-- Read the voxels back: is there really water in the lake? If not (engine quirk, terrain
-- disabled...), lay a part-based water surface so the pond is never "just sand".
function WorldBuilder.verifyPond(parent: Instance): string
	local terrain = workspace.Terrain
	local ok, water, total = pcall(function()
		local sampleZ = 200
		local cx = Config.lakeCenterX(sampleZ)
		local region = Region3.new(Vector3.new(cx - 16, WL - 12, sampleZ - 16), Vector3.new(cx + 16, WL, sampleZ + 16)):ExpandToGrid(4)
		local materials = terrain:ReadVoxels(region, 4)
		local w, n = 0, 0
		-- index loops: the returned arrays also have a .Size field
		for x = 1, #materials do
			local plane = materials[x]
			for y = 1, #plane do
				local row = plane[y]
				for z = 1, #row do
					n += 1
					if row[z] == Enum.Material.Water then
						w += 1
					end
				end
			end
		end
		return w, n
	end)
	if ok and total > 0 and water / total >= 0.8 then
		-- the sinkhole shaft must be water all the way down too
		local hole = Config.SINKHOLE_CENTER
		local shaftOk = pcall(function()
			local r = Region3.new(Vector3.new(hole.X - 4, -1200, hole.Z - 4), Vector3.new(hole.X + 4, -1188, hole.Z + 4)):ExpandToGrid(4)
			local m = terrain:ReadVoxels(r, 4)
			assert(m[1][1][1] == Enum.Material.Water)
		end)
		return string.format("OK (%d/%d water voxels%s)", water, total, if shaftOk then ", shaft OK" else ", SHAFT MISSING")
	end
	-- fallback water surface
	local folder = Instance.new("Folder")
	folder.Name = "PartWater"
	for z = 0, Config.LAKE_LENGTH - 50, 50 do
		local zc = z + 25
		local hw = Config.lakeHalfWidth(zc)
		part({
			Name = "WaterSurface",
			Size = Vector3.new(hw * 2, 1, 52),
			CFrame = CFrame.new(Config.lakeCenterX(zc), WL - 0.5, zc),
			Color = Color3.fromRGB(35, 125, 150),
			Material = Enum.Material.SmoothPlastic,
			Transparency = 0.25,
			Reflectance = 0.15,
			CanCollide = false,
			CanQuery = false,
			Parent = folder,
		})
	end
	folder.Parent = parent
	local why = if ok then string.format("only %d/%d water voxels", water, total) else ("ReadVoxels failed: " .. tostring(water))
	warn("[WorldBuilder] Pond check FAILED (" .. why .. "). Built a part-based water surface instead.")
	return "FALLBACK (" .. why .. ")"
end

---------------------------------------------------------------------------
-- Scenery
---------------------------------------------------------------------------
local rng = Random.new(42)

local function inLakeArea(x: number, z: number, margin: number): boolean
	if z < -margin or z > Config.LAKE_LENGTH + margin then
		return false
	end
	local zc = math.clamp(z, 0, Config.LAKE_LENGTH)
	return math.abs(x - Config.lakeCenterX(zc)) < Config.lakeHalfWidth(zc) + margin
end

local function reserved(x: number, z: number): boolean
	local tower = Config.TOWER_CENTER
	if (Vector2.new(x, z) - Vector2.new(tower.X, tower.Z)).Magnitude < Config.LEDGE_RING_RADIUS + 25 then
		return true -- waterfall pillar + ledges
	end
	if math.abs(x) < 50 and z > -70 and z < 5 then
		return true -- plaza + dock
	end
	if math.abs(x) > 60 and math.abs(x) < 190 and z < -55 and z > -160 then
		return true -- plots
	end
	return false
end

local function fallbackTree(cframe: CFrame): Model
	local tree = Instance.new("Model")
	tree.Name = "Tree"
	local height = rng:NextNumber(10, 16)
	part({ Name = "Trunk", Size = Vector3.new(1.6, height, 1.6), CFrame = cframe * CFrame.new(0, height / 2, 0), Color = DARK_WOOD, Material = Enum.Material.Wood, Parent = tree })
	local leaf = rng:NextNumber(8, 12)
	part({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * leaf, CFrame = cframe * CFrame.new(0, height + leaf * 0.2, 0), Color = Color3.fromRGB(50 + rng:NextInteger(0, 30), 120 + rng:NextInteger(0, 40), 60), Material = Enum.Material.Grass, CanCollide = false, Parent = tree })
	return tree
end

local function buildScenery(parent: Folder)
	local decor = Instance.new("Folder")
	decor.Name = "Decor"
	decor.Parent = parent
	-- trees on land
	local placed, tries = 0, 0
	while placed < 90 and tries < 4000 do
		tries += 1
		local x = rng:NextNumber(-320, 320)
		local z = rng:NextNumber(-190, 700)
		if not inLakeArea(x, z, 14) and not reserved(x, z) then
			placed += 1
			local cf = CFrame.new(x, WorldBuilder.surfaceY(x, z) - 0.5, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
			local name = if rng:NextNumber() < 0.5 then "Tree_Pine" else "Tree_Round"
			local height = rng:NextNumber(16, 24)
			asset(name, cf * CFrame.new(0, height / 2, 0), decor, { size = height, axis = "Y", collide = true }, function()
				return fallbackTree(cf)
			end)
		end
	end
	-- bushes and boulders scattered on the grass
	local bushes = 0
	for _ = 1, 600 do
		if bushes >= 45 then
			break
		end
		local x = rng:NextNumber(-300, 300)
		local z = rng:NextNumber(-190, 500)
		if not inLakeArea(x, z, Config.BEACH_WIDTH + 6) and not reserved(x, z) then
			bushes += 1
			local s = rng:NextNumber(4, 7)
			local cf = CFrame.new(x, WorldBuilder.surfaceY(x, z) + s * 0.3, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
			asset("Bush", cf, decor, { size = s }, function()
				return part({ Name = "Bush", Shape = Enum.PartType.Ball, Size = Vector3.one * s, CFrame = cf, Color = Color3.fromRGB(60, 140, 60), Material = Enum.Material.Grass, CanCollide = false })
			end)
		end
	end
	-- bank dressing: reeds, cattails and rocks along both banks near the plaza
	for z = 8, 500, 9 do
		for _, side in { -1, 1 } do
			if rng:NextNumber() < 0.7 then
				local x = Config.lakeCenterX(z) + side * (Config.lakeHalfWidth(z) + rng:NextNumber(1, Config.BEACH_WIDTH - 1))
				if math.abs(x) > 40 or z > 60 then
					local roll = rng:NextNumber()
					local cf = CFrame.new(x, WL + 1.5, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
					if roll < 0.45 then
						asset("Reeds", cf * CFrame.new(0, 2.5, 0), decor, { size = 6, axis = "Y" }, function()
							return part({ Name = "Reeds", Size = Vector3.new(2.5, 5, 2.5), CFrame = cf * CFrame.new(0, 2.5, 0), Color = Color3.fromRGB(110, 150, 60), Material = Enum.Material.Grass, CanCollide = false })
						end)
					elseif roll < 0.7 then
						asset("Cattails", cf * CFrame.new(0, 2.5, 0), decor, { size = 6, axis = "Y" })
					else
						local rock = ({ "Rock_A", "Rock_B", "Rock_C" })[rng:NextInteger(1, 3)]
						local s = rng:NextNumber(3, 7)
						asset(rock, cf * CFrame.new(0, s * 0.3, 0), decor, { size = s, collide = true }, function()
							return part({ Name = "Rock", Size = Vector3.new(s, s * 0.7, s * 0.9), CFrame = cf * CFrame.new(0, s * 0.3, 0), Color = Color3.fromRGB(120, 120, 128), Material = Enum.Material.Slate })
						end)
					end
				end
			end
		end
	end
	-- lily pads + flowers in the Lily Pads zone, floating logs further out
	local hole = Config.SINKHOLE_CENTER
	local function nearHole(x: number, z: number): boolean
		return (Vector2.new(x, z) - Vector2.new(hole.X, hole.Z)).Magnitude < Config.RING_OUTER + 12
	end
	for _ = 1, 60 do
		local z = rng:NextNumber(150, 330)
		local hw = Config.lakeHalfWidth(z) - 6
		local x = Config.lakeCenterX(z) + rng:NextNumber(-hw, hw)
		if nearHole(x, z) then
			continue
		end
		local cf = CFrame.new(x, WL + 0.1, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
		local s = rng:NextNumber(3, 5)
		asset("LilyPad", cf, decor, { size = s }, function()
			local pad = part({ Name = "LilyPad", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, s, s), CFrame = cf * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(80, 170, 70), CanCollide = false })
			return pad
		end)
		if rng:NextNumber() < 0.3 then
			asset("LilyFlower", cf * CFrame.new(0.5, 0.5, 0.3), decor, { size = 1.5 })
		end
	end
	for _ = 1, 12 do
		local z = rng:NextNumber(200, 900)
		local hw = Config.lakeHalfWidth(z) - 15
		local x = Config.lakeCenterX(z) + rng:NextNumber(-hw, hw)
		asset("Log", CFrame.new(x, WL + 0.3, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), decor, { size = 10, axis = "X" })
	end
	-- a moored rowboat by the pier
	asset("Boat", CFrame.new(16, WL + 0.6, 14) * CFrame.Angles(0, math.rad(8), 0), decor, { size = 14, axis = "Z" })
end

---------------------------------------------------------------------------
-- The shaft: each depth layer gets its own decor on the walls, coloured lights, a sign and a
-- few resident fish swimming by (the client animates anything tagged "LayerFish").
---------------------------------------------------------------------------
local function buildShaft(parent: Folder)
	local hole = Config.SINKHOLE_CENTER
	local folder = Instance.new("Folder")
	folder.Name = "Shaft"
	folder.Parent = parent
	local FishData = require(Shared.FishData)
	local wallR = Config.HOLE_RADIUS - 5
	-- THE BRAINROT CORE: the meteor that started it all, glowing at the bottom of the shaft
	local coreY = Config.SHAFT_BOTTOM + 30
	local core = part({ Name = "BrainrotCore", Shape = Enum.PartType.Ball, Size = Vector3.one * 22, CFrame = CFrame.new(hole.X, coreY, hole.Z), Color = Color3.fromRGB(255, 120, 220), Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, Parent = folder })
	local meteor = Assets.spawn("Brainrot_Meteor", core.CFrame, { size = 30 })
	if meteor then
		meteor.Parent = folder
		core.Transparency = 0.6
	end
	core:AddTag("Rainbow")
	local coreLight = Instance.new("PointLight")
	coreLight.Range = 60
	coreLight.Brightness = 5
	coreLight.Color = Color3.fromRGB(255, 140, 230)
	coreLight.Parent = core
	coreLight:AddTag("Rainbow")
	-- rainbow motes rising from the Core all the way up the shaft (you dive through them)
	local column = part({ Name = "CoreMotes", Size = Vector3.new(40, 1300, 40), CFrame = CFrame.new(hole.X, (coreY + Config.WATER_LEVEL) / 2, hole.Z), Transparency = 1, CanCollide = false, CanQuery = false, Parent = folder })
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "Motes"
	motes.Shape = Enum.ParticleEmitterShape.Box
	motes.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	motes.Rate = 80
	motes.Lifetime = NumberRange.new(4, 7)
	motes.Speed = NumberRange.new(4, 9)
	motes.EmissionDirection = Enum.NormalId.Top
	motes.Size = NumberSequence.new(0.6, 0)
	motes.LightEmission = 1
	motes.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 230, 80)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(80, 200, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 90, 255)),
	})
	motes.Parent = column
	for i, zone in Config.Zones do
		local top = math.max(zone.from, 8)
		local bottom = if Config.Zones[i + 1] then Config.Zones[i + 1].from else Config.CAST_MAX + 30
		local layer = Instance.new("Folder")
		layer.Name = "Layer" .. i
		layer.Parent = folder
		-- decor on the walls
		local count = math.clamp(math.floor((bottom - top) / 14), 6, 24)
		for _ = 1, count do
			local a = rng:NextNumber(0, math.pi * 2)
			local y = WL - rng:NextNumber(top, bottom)
			local pos = Vector3.new(hole.X + math.cos(a) * wallR, y, hole.Z + math.sin(a) * wallR)
			local cf = CFrame.lookAt(pos, Vector3.new(hole.X, y, hole.Z))
			local name = zone.decor[rng:NextInteger(1, #zone.decor)]
			local size = if name == "Kelp" then rng:NextNumber(16, 26) else rng:NextNumber(5, 9)
			asset(name, cf * CFrame.new(0, size * 0.3, 0), layer, { size = size, axis = "Y" }, function()
				return part({ Name = name, Size = Vector3.new(4, size, 4), CFrame = cf, Color = zone.color, Material = Enum.Material.SmoothPlastic, CanCollide = false, CanQuery = false })
			end)
		end
		-- lights in the layer colour
		for k = 1, 3 do
			local a = (k / 3) * math.pi * 2 + i
			local light = part({ Name = "LayerLight", Size = Vector3.one, CFrame = CFrame.new(hole.X + math.cos(a) * (wallR - 2), WL - (top + bottom) / 2 + (k - 2) * (bottom - top) / 4, hole.Z + math.sin(a) * (wallR - 2)), Transparency = 1, CanCollide = false, CanQuery = false, Parent = layer })
			local pl = Instance.new("PointLight")
			pl.Color = zone.color
			pl.Range = 50
			pl.Brightness = 2
			pl.Parent = light
		end
		-- layer sign
		local signAnchor = part({ Name = "LayerSign", Size = Vector3.one, CFrame = CFrame.new(hole.X, WL - top, hole.Z + wallR - 4), Transparency = 1, CanCollide = false, CanQuery = false, Parent = layer })
		local label = billboard(signAnchor, zone.name:upper() .. "\n" .. zone.from .. "m", zone.color, 0, 160, UDim2.fromOffset(260, 70))
		if zone.rainbow then
			label:SetAttribute("Rainbow", true)
		end
		-- resident fish
		local residents = {}
		for _, f in FishData.list do
			if f.minDist >= zone.from and f.minDist < bottom then
				table.insert(residents, f.id)
			end
		end
		if #residents == 0 then
			residents = { FishData.list[1].id }
		end
		for k = 1, 3 do
			local a = rng:NextNumber(0, math.pi * 2)
			local y = WL - rng:NextNumber(top + 4, bottom - 4)
			local pos = Vector3.new(hole.X + math.cos(a) * (wallR - 8), y, hole.Z + math.sin(a) * (wallR - 8))
			local model = Assets.fish(residents[(k - 1) % #residents + 1], 6, CFrame.lookAt(pos, pos + Vector3.new(-math.sin(a), 0, math.cos(a))))
			model:AddTag("LayerFish")
			model.Parent = layer
		end
	end
end

---------------------------------------------------------------------------
-- Dock (collision = invisible simple parts; looks = Blender deck tiles when available)
---------------------------------------------------------------------------
local function lamp(parent: Instance, position: Vector3)
	part({ Name = "LampPole", Size = Vector3.new(0.4, 6, 0.4), CFrame = CFrame.new(position + Vector3.new(0, 3, 0)), Color = DARK_WOOD, Material = Enum.Material.Wood, Parent = parent })
	local bulb = part({
		Name = "Lamp",
		Size = Vector3.new(1, 1.2, 1),
		CFrame = CFrame.new(position + Vector3.new(0, 6.4, 0)),
		Color = Color3.fromRGB(255, 200, 120),
		Material = Enum.Material.Glass,
		CanCollide = false,
		Parent = parent,
	})
	asset("Lantern", CFrame.new(position + Vector3.new(0, 6.4, 0)), parent, { size = 2, axis = "Y" })
	local light = Instance.new("PointLight")
	light.Range = 22
	light.Brightness = 0
	light.Color = Color3.fromRGB(255, 190, 120)
	light.Shadows = true
	light.Parent = bulb
	CollectionService:AddTag(bulb, "NightLight")
end

local function buildDock(parent: Folder)
	local hole = Config.SINKHOLE_CENTER
	local useTiles = Assets.has("Dock_Deck")
	local useRing = Assets.has("DropRing")
	local pierStart, pierEnd = -12, hole.Z - Config.RING_OUTER + 2
	local pier = part({
		Name = "Pier",
		Size = Vector3.new(10, 1, pierEnd - pierStart),
		CFrame = CFrame.new(0, DT - 0.5, (pierStart + pierEnd) / 2),
		Color = WOOD,
		Material = Enum.Material.WoodPlanks,
		Transparency = if useTiles then 1 else 0,
		Parent = parent,
	})
	pier:SetAttribute("Dock", true)
	table.insert(WorldBuilder.Info.dockParts, pier)
	if useTiles then
		for z = pierStart + 5, pierEnd - 5, 10 do
			asset("Dock_Deck", CFrame.new(0, DT - 0.5, z), parent, { size = 10, axis = "X" })
		end
	end
	-- the ring dock around the sinkhole: collision from 24 deck segments
	local ringR = (Config.HOLE_RADIUS + Config.RING_OUTER) / 2
	local width = Config.RING_OUTER - Config.HOLE_RADIUS
	local segments = 24
	local segLen = 2 * math.pi * Config.RING_OUTER / segments + 0.6
	for k = 0, segments - 1 do
		local a = (k + 0.5) / segments * math.pi * 2
		local pos = Vector3.new(hole.X + math.cos(a) * ringR, DT - 0.5, hole.Z + math.sin(a) * ringR)
		local seg = part({
			Name = "RingDeck",
			Size = Vector3.new(segLen, 1, width),
			CFrame = CFrame.lookAt(pos, Vector3.new(hole.X, DT - 0.5, hole.Z)),
			Color = WOOD,
			Material = Enum.Material.WoodPlanks,
			Transparency = if useRing then 1 else 0,
			Parent = parent,
		})
		seg:SetAttribute("Dock", true)
		table.insert(WorldBuilder.Info.dockParts, seg)
		table.insert(WorldBuilder.Info.ringParts, seg)
	end
	asset("DropRing", CFrame.new(hole.X, DT - 1, hole.Z), parent, { size = Config.RING_OUTER * 2, axis = "X" })
	asset("Sinkhole_Rim", CFrame.new(hole.X, WL + 0.5, hole.Z), parent, { size = 76, axis = "X" })
	-- a glowing ring on the water marks the hole
	part({ Name = "HoleGlow", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, Config.HOLE_RADIUS * 2 - 4, Config.HOLE_RADIUS * 2 - 4), CFrame = CFrame.new(hole.X, WL + 0.05, hole.Z) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(80, 220, 255), Material = Enum.Material.Neon, Transparency = 0.92, CanCollide = false, CanQuery = false, Parent = parent })

	-- ramp from the grass up to the deck (deck is 2 studs above the grass)
	local ramp = Instance.new("WedgePart")
	ramp.Name = "Ramp"
	ramp.Anchored = true
	ramp.Size = Vector3.new(10, DT - GY, 8)
	ramp.CFrame = CFrame.new(0, GY + (DT - GY) / 2 + 0.05, pierStart - 4)
	ramp.Color = WOOD
	ramp.Material = Enum.Material.WoodPlanks
	ramp.Parent = parent

	local function post(x: number, z: number)
		local height = DT - 1 - (WL - 14)
		local cf = CFrame.new(x, (DT - 1 + WL - 14) / 2, z)
		asset("Dock_Post", cf, parent, { size = height, axis = "Y" }, function()
			return part({ Name = "Post", Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, 1.2, 1.2), CFrame = cf * CFrame.Angles(0, 0, math.rad(90)), Color = DARK_WOOD, Material = Enum.Material.Wood })
		end)
	end
	for z = 6, pierEnd - 2, 10 do
		post(-5, z)
		post(5, z)
	end
	if not useRing then
		for k = 0, 11 do
			local a = k / 12 * math.pi * 2
			post(hole.X + math.cos(a) * (Config.RING_OUTER - 1), hole.Z + math.sin(a) * (Config.RING_OUTER - 1))
		end
	end
	for _, z in { 0, 20 } do
		lamp(parent, Vector3.new(-5.5, DT, z))
		lamp(parent, Vector3.new(5.5, DT, z))
	end
	-- ring lamps: evenly spaced, but never in the walkway where the pier joins (angle -90°)
	for k = 0, 5 do
		local a = math.rad(-90 + 30 + k * 60)
		lamp(parent, Vector3.new(hole.X + math.cos(a) * (Config.RING_OUTER - 1), DT, hole.Z + math.sin(a) * (Config.RING_OUTER - 1)))
	end

	-- the lake's welcome sign (the story in one line) beside the path from the spawn to the pier,
	-- turned so its front faces the players walking down from the spawn (z ~ -30)
	local signPos = Vector3.new(-7.5, GY + 4.5, -22)
	local signCF = CFrame.lookAt(signPos, Vector3.new(0, signPos.Y, -34))
	local signVisual = Assets.spawn("Lake_Sign", signCF, { size = 9, axis = "Y", collide = true })
	if signVisual then
		signVisual.Parent = parent
		-- the words are painted on the sign's own cream panel: an invisible plate a hair in front of
		-- it carries the SurfaceGui (Assets.spawn's yaw fix keeps the panel at signCF's front either way)
		local panel = Config.LAKE_SIGN_PANEL
		local plate = part({
			Name = "LakeSign",
			Size = Vector3.new(panel.size.X, panel.size.Y, 0.05),
			CFrame = signCF * CFrame.new(panel.offset + Vector3.new(0, 0, -0.06)),
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Parent = parent,
		})
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 60
		gui.LightInfluence = 0.35 -- reads as paint in daylight, still legible after dark
		gui.MaxDistance = 90
		gui.Parent = plate
		local firstBreak = string.find(Config.PIER_SIGN, "\n", 1, true)
		local titleText = if firstBreak then string.sub(Config.PIER_SIGN, 1, firstBreak - 1) else Config.PIER_SIGN
		local bodyText = if firstBreak then string.sub(Config.PIER_SIGN, firstBreak + 1) else ""
		local ink = Color3.fromRGB(78, 48, 26)
		local title = Instance.new("TextLabel")
		title.Name = "Text"
		title.BackgroundTransparency = 1
		title.Position = UDim2.fromScale(0.05, 0.06)
		title.Size = UDim2.fromScale(0.9, 0.36)
		title.Font = Enum.Font.FredokaOne
		title.TextScaled = true
		title.TextColor3 = ink
		title.Text = titleText
		title.Parent = gui
		local body = Instance.new("TextLabel")
		body.Name = "Body"
		body.BackgroundTransparency = 1
		body.Position = UDim2.fromScale(0.06, 0.46)
		body.Size = UDim2.fromScale(0.88, 0.46)
		body.Font = Enum.Font.FredokaOne
		body.TextScaled = true
		body.TextColor3 = Color3.fromRGB(150, 45, 35)
		body.Text = bodyText
		body.Parent = gui
	else
		part({ Name = "LakeSignPost", Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(-7.5, GY + 3, -22), Color = DARK_WOOD, Material = Enum.Material.Wood, Parent = parent })
		local lakeSign = part({ Name = "LakeSign", Size = Vector3.new(7, 3.5, 0.4), CFrame = signCF * CFrame.new(0, 2, 0), Color = Color3.fromRGB(150, 105, 65), Material = Enum.Material.Wood, Parent = parent })
		billboard(lakeSign, Config.PIER_SIGN, Color3.fromRGB(255, 240, 200), 3.5, 60, UDim2.fromOffset(300, 90))
	end

	-- "THE DROP" signboard on a post at the side of the pier
	part({ Name = "DropSignPost", Size = Vector3.new(0.5, 5, 0.5), CFrame = CFrame.new(5.8, DT + 2.5, pierEnd - 3), Color = DARK_WOOD, Material = Enum.Material.Wood, Parent = parent })
	local sign = part({ Name = "DropSign", Size = Vector3.new(6, 3, 0.3), CFrame = CFrame.new(5.8, DT + 5.5, pierEnd - 3), Color = Color3.fromRGB(30, 60, 90), Material = Enum.Material.Wood, Parent = parent })
	billboard(sign, "⬇ THE DROP ⬇\nClick to drop your line", Color3.fromRGB(120, 230, 255), 2.5, 80)

	-- Lurker strike zones: the four quarters of the ring
	local zy = DT + 4
	for k, name in { "the east ring", "the north ring", "the west ring", "the south ring" } do
		local a = (k - 1) * math.pi / 2
		local c = Vector3.new(hole.X + math.cos(a) * ringR, zy, hole.Z + math.sin(a) * ringR)
		table.insert(WorldBuilder.Info.zones, { name = name, cframe = CFrame.new(c), size = Vector3.new(30, 14, 30) })
	end
end

---------------------------------------------------------------------------
-- Plaza: stalls (facing the spawn), beacons, leaderboards
---------------------------------------------------------------------------
local function stall(parent: Folder, name: string, assetName: string, position: Vector3, roofColor: Color3, sign: string, signColor: Color3): (BasePart, ProximityPrompt)
	local facing = CFrame.lookAt(position, Vector3.new(0, position.Y, position.Z)) -- front (-Z) faces the plaza centre line
	local model = Instance.new("Model")
	model.Name = name
	local visual = Assets.spawn(assetName, facing * CFrame.new(0, 5.5, 0), { size = 14, axis = "X", collide = true })
	if visual then
		visual.Parent = model
	else
		part({ Name = "Floor", Size = Vector3.new(14, 1, 10), CFrame = facing * CFrame.new(0, 0.5, 0), Color = WOOD, Material = Enum.Material.WoodPlanks, Parent = model })
		part({ Name = "Back", Size = Vector3.new(14, 8, 1), CFrame = facing * CFrame.new(0, 5, 4.5), Color = DARK_WOOD, Material = Enum.Material.Wood, Parent = model })
		for _, x in { -6.5, 6.5 } do
			part({ Name = "Pillar", Size = Vector3.new(1, 8, 1), CFrame = facing * CFrame.new(x, 5, -4.5), Color = DARK_WOOD, Material = Enum.Material.Wood, Parent = model })
		end
		part({ Name = "Roof", Size = Vector3.new(16, 1, 12), CFrame = facing * CFrame.new(0, 9.5, 0) * CFrame.Angles(math.rad(8), 0, 0), Color = roofColor, Material = Enum.Material.Fabric, Parent = model })
	end
	-- the counter carries the prompt and sign (invisible when the Blender stall has its own)
	local counter = part({
		Name = "Counter",
		Size = Vector3.new(10, 3, 2),
		CFrame = facing * CFrame.new(0, 2, -3),
		Color = WOOD,
		Material = Enum.Material.Wood,
		Transparency = if visual then 1 else 0,
		CanCollide = visual == nil,
		Parent = model,
	})
	billboard(counter, sign, signColor, 9, 250)
	local prompt = Instance.new("ProximityPrompt")
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = counter
	model.Parent = parent
	return counter, prompt
end

local BEACON_SPOTS = {
	Vector3.new(-80, GY, -8),
	Vector3.new(-45, GY, -8),
	Vector3.new(45, GY, -8),
	Vector3.new(80, GY, -8),
	Vector3.new(-6, DT, Config.SINKHOLE_CENTER.Z - (Config.HOLE_RADIUS + Config.RING_OUTER) / 2),
}

local function buildBeacons(parent: Folder)
	for i, spot in BEACON_SPOTS do
		local model = Instance.new("Model")
		model.Name = "Beacon" .. i
		local base = part({ Name = "Base", Size = Vector3.new(2.4, 4, 2.4), CFrame = CFrame.new(spot + Vector3.new(0, 2, 0)), Color = Color3.fromRGB(110, 110, 120), Material = Enum.Material.Slate, Parent = model })
		local visual = Assets.spawn("Beacon", CFrame.new(spot + Vector3.new(0, 3.5, 0)), { size = 7, axis = "Y", collide = true })
		if visual then
			visual.Parent = model
			base.Transparency = 1
		else
			part({ Name = "Bowl", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 4, 4), CFrame = CFrame.new(spot + Vector3.new(0, 4.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(60, 60, 65), Material = Enum.Material.Metal, Parent = model })
		end
		local flame = part({ Name = "Flame", Shape = Enum.PartType.Ball, Size = Vector3.one * 2.6, CFrame = CFrame.new(spot + Vector3.new(0, 6.3, 0)), Color = Color3.fromRGB(255, 140, 40), Material = Enum.Material.Neon, CanCollide = false, Transparency = 1, Parent = model })
		local light = Instance.new("PointLight")
		light.Range = 30
		light.Brightness = 3
		light.Color = Color3.fromRGB(255, 160, 80)
		light.Enabled = false
		light.Parent = flame
		local fire = Instance.new("ParticleEmitter")
		fire.Rate = 30
		fire.Lifetime = NumberRange.new(0.5, 1)
		fire.Speed = NumberRange.new(3, 6)
		fire.Size = NumberSequence.new(1.2, 0)
		fire.Color = ColorSequence.new(Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 60, 20))
		fire.Enabled = false
		fire.Parent = flame
		local prompt = Instance.new("ProximityPrompt")
		prompt.HoldDuration = 0.5
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = base
		billboard(base, "🔥", Color3.fromRGB(255, 170, 80), 7, 300)
		model.Parent = parent
		table.insert(WorldBuilder.Info.beacons, { flame = flame, prompt = prompt })
	end
end

local function buildLeaderboard(parent: Folder, key: string, position: Vector3)
	-- rotated 180° so the board's front (-Z) faces the spawn (+Z)
	local cf = CFrame.new(position) * CFrame.Angles(0, math.pi, 0)
	local board = part({ Name = "Leaderboard_" .. key, Size = Vector3.new(12, 10, 0.6), CFrame = cf, Color = DARK_WOOD, Material = Enum.Material.Wood, Parent = parent })
	local visual = Assets.spawn("Leaderboard_Board", cf * CFrame.new(0, -1.5, 0.4), { size = 12, axis = "X", collide = true })
	if visual then
		visual.Parent = parent
	end
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = board
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.fromScale(1, 0.14)
	title.BackgroundColor3 = Color3.fromRGB(14, 22, 36)
	title.TextColor3 = Color3.fromRGB(255, 200, 90)
	title.TextScaled = true
	title.Font = Enum.Font.FredokaOne
	title.Text = "Loading…"
	title.Parent = gui
	local rows = Instance.new("Frame")
	rows.Name = "Rows"
	rows.Position = UDim2.fromScale(0, 0.15)
	rows.Size = UDim2.fromScale(1, 0.85)
	rows.BackgroundColor3 = Color3.fromRGB(24, 36, 56)
	rows.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = rows
	for i = 1, Config.LEADERBOARD_SIZE do
		local row = Instance.new("TextLabel")
		row.Name = "Row" .. i
		row.LayoutOrder = i
		row.Size = UDim2.fromScale(1, 1 / Config.LEADERBOARD_SIZE)
		row.BackgroundTransparency = 1
		row.TextColor3 = Color3.new(1, 1, 1)
		row.TextScaled = true
		row.Font = Enum.Font.GothamBold
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.Text = ""
		row.Parent = rows
	end
	WorldBuilder.Info.leaderboards[key] = { Title = title, Rows = rows }
end

---------------------------------------------------------------------------
-- Aquarium plots
---------------------------------------------------------------------------
local PLOT_CENTERS = {
	Vector3.new(-95, GY, -88),
	Vector3.new(95, GY, -88),
	Vector3.new(-150, GY, -88),
	Vector3.new(150, GY, -88),
	Vector3.new(-95, GY, -132),
	Vector3.new(95, GY, -132),
	Vector3.new(-150, GY, -132),
	Vector3.new(150, GY, -132),
}

local function buildPlot(parent: Folder, index: number, center: Vector3): Plot
	-- the plot's front (-Z of origin) faces the plaza
	local origin = CFrame.lookAt(center, Vector3.new(0, center.Y, -40))
	local model = Instance.new("Model")
	model.Name = "Plot" .. index
	local floorTop = GY + 1.5 -- floor bottom 0.5 above the grass: never intersects terrain
	local floor = part({ Name = "Floor", Size = Vector3.new(40, 1, 30), CFrame = origin * CFrame.new(0, floorTop - 0.5 - GY, 0), Color = Color3.fromRGB(160, 115, 75), Material = Enum.Material.WoodPlanks, Parent = model })
	if Assets.has("Plot_Floor") then
		floor.Transparency = 1
		asset("Plot_Floor", floor.CFrame, model, { size = 40, axis = "X" })
	end
	model.PrimaryPart = floor
	-- a step up onto the deck at the front
	local step = Instance.new("WedgePart")
	step.Name = "Step"
	step.Anchored = true
	step.Size = Vector3.new(12, floorTop - GY - 0.05, 3)
	step.CFrame = origin * CFrame.new(0, (floorTop - GY) / 2 + 0.05, -16.5) * CFrame.Angles(0, math.pi, 0)
	step.Color = Color3.fromRGB(160, 115, 75)
	step.Material = Enum.Material.WoodPlanks
	step.Parent = model
	-- slots: 4 columns x 4 rows behind the collect pad
	local slots = {}
	for row = 0, 3 do
		for col = 0, 3 do
			local i = row * 4 + col + 1
			local local_ = CFrame.new(-12 + col * 8, 0, 11 - row * 6)
			local base = origin * CFrame.new(0, floorTop - GY, 0) * local_
			local pedestal = Instance.new("Model")
			pedestal.Name = "Slot" .. i
			local ped = Assets.spawn("Aquarium_Pedestal", base * CFrame.new(0, 1.5, 0), { size = 3, axis = "Y", collide = true })
			if ped then
				for _, c in ped:GetChildren() do
					c.Parent = pedestal
				end
				pedestal.PrimaryPart = ped.PrimaryPart
			else
				local p = part({ Name = "Pedestal", Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 5, 5), CFrame = base * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(110, 75, 50), Material = Enum.Material.Wood, Parent = pedestal })
				pedestal.PrimaryPart = p
			end
			local glass = Assets.spawn("Aquarium_Glass", base * CFrame.new(0, 5.5, 0), { size = 5, axis = "Y" })
			if glass then
				for _, d in glass:GetDescendants() do
					if d:IsA("BasePart") then
						d.Transparency = 0.6
						d.Material = Enum.Material.Glass
					end
				end
				glass.Parent = pedestal
			else
				part({ Name = "Glass", Size = Vector3.new(4.6, 4.6, 4.6), CFrame = base * CFrame.new(0, 5.3, 0), Color = Color3.fromRGB(170, 220, 240), Material = Enum.Material.Glass, Transparency = 0.75, CanCollide = false, Parent = pedestal })
			end
			pedestal.Parent = model
			table.insert(slots, { index = i, cframe = base, pedestal = pedestal, glass = glass, fishCFrame = base * CFrame.new(0, 5.3, 0) * CFrame.Angles(0, math.rad(90), 0) })
		end
	end
	-- collect pad at the front
	local padCF = origin * CFrame.new(0, floorTop - GY + 0.3, -12)
	local pad = part({ Name = "CollectPad", Size = Vector3.new(7, 0.6, 7), CFrame = padCF, Color = Color3.fromRGB(255, 200, 60), Material = Enum.Material.Neon, Parent = model })
	if Assets.has("CollectPad") then
		pad.Transparency = 1
		asset("CollectPad", padCF, model, { size = 8, axis = "X" })
	end
	local padLabel = billboard(pad, "$0", Color3.fromRGB(120, 255, 120), 4, 80, UDim2.fromOffset(200, 50))
	-- owner sign
	local signPart = part({ Name = "SignPost", Size = Vector3.new(0.5, 0.5, 0.5), CFrame = origin * CFrame.new(0, 12, 0), Transparency = 1, CanCollide = false, Parent = model })
	local sign = billboard(signPart, "Empty Plot", Color3.fromRGB(255, 255, 255), 0, 300, UDim2.fromOffset(320, 60))
	model.Parent = parent
	return { index = index, origin = origin, model = model, slots = slots, pad = pad, padLabel = padLabel, sign = sign }
end

---------------------------------------------------------------------------
-- The Waterfall: a rock pillar with ledges spiralling up; each ledge has a fishing pool
---------------------------------------------------------------------------
local function buildWaterfall(parent: Folder)
	local tower = Config.TOWER_CENTER
	local folder = Instance.new("Folder")
	folder.Name = "Waterfall"
	folder.Parent = parent
	for i, ledge in Config.Ledges do
		local a = math.rad(ledge.angle)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local top = GY + ledge.height
		-- the ledge's back edge sinks 1.5 studs into the spire's rock at this height
		local core, radius = WorldBuilder.spire(ledge.height)
		local center = Vector3.new(core.X, top - 2.5, core.Z) + dir * (radius + 7 - 1.5)
		local cf = CFrame.lookAt(center, center + dir) -- front (-Z) faces out, back (+Z) against the pillar
		local model = Instance.new("Model")
		model.Name = "Ledge" .. i
		local slab = part({ Name = "Slab", Size = Vector3.new(18, 5, 14), CFrame = cf, Color = Color3.fromRGB(125, 125, 132), Material = Enum.Material.Slate, Parent = model })
		if Assets.has("Cliff_Ledge") then
			slab.Transparency = 1
			asset("Cliff_Ledge", cf, model, { size = 18, axis = "X", collide = true })
		end
		local pool = part({ Name = "PoolWater", Size = Vector3.new(8, 0.3, 6), CFrame = cf * CFrame.new(0, 2.0, -0.6), Color = Color3.fromRGB(60, 170, 210), Material = Enum.Material.Glass, Transparency = 0.25, CanCollide = false, CanQuery = false, Parent = model })
		local need = math.floor(Formulas.ledgeGap(i))
		local label = billboard(pool, string.format("%s\n🦘 %d jump · ✨ x%s mutations", ledge.name:upper(), need, tostring(ledge.mutation)), if ledge.summit then Color3.new(1, 1, 1) else Color3.fromRGB(150, 230, 255), 6, 140, UDim2.fromOffset(260, 64))
		if ledge.summit then
			label:SetAttribute("Rainbow", true)
			asset("Summit_Shrine", cf * CFrame.new(5, 2.5 + 6, 3), model, { size = 12, axis = "Y", collide = true })
		end
		model.PrimaryPart = slab
		model.Parent = folder
		table.insert(WorldBuilder.Info.ledges, { index = i, cframe = cf, top = top, pool = pool, size = slab.Size })
	end
	-- the waterfall itself
	local wa = math.rad(126)
	local wdir = Vector3.new(math.cos(wa), 0, math.sin(wa))
	local wpos = Vector3.new(tower.X, GY + Config.TOWER_HEIGHT / 2, tower.Z) + wdir * (Config.TOWER_RADIUS + 1)
	-- a soft blue water sheet + streaks of falling water all the way down + mist at the bottom
	local sheet = part({ Name = "WaterfallSheet", Size = Vector3.new(12, Config.TOWER_HEIGHT, 1.5), CFrame = CFrame.lookAt(wpos, wpos + wdir), Color = Color3.fromRGB(120, 190, 225), Material = Enum.Material.SmoothPlastic, Transparency = 0.35, Reflectance = 0.2, CanCollide = false, CanQuery = false, Parent = folder })
	local streaks = Instance.new("ParticleEmitter")
	streaks.Name = "Streaks"
	streaks.Shape = Enum.ParticleEmitterShape.Box
	streaks.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	streaks.Rate = 160
	streaks.Lifetime = NumberRange.new(0.8, 1.4)
	streaks.Speed = NumberRange.new(40, 60)
	streaks.EmissionDirection = Enum.NormalId.Bottom
	streaks.Size = NumberSequence.new(1.2, 2)
	streaks.Transparency = NumberSequence.new(0.2, 0.8)
	streaks.Color = ColorSequence.new(Color3.fromRGB(235, 248, 255))
	streaks.Parent = sheet
	local foot = part({ Name = "WaterfallFoot", Size = Vector3.new(14, 1, 14), CFrame = CFrame.new(WorldBuilder.plungePoolCenter() + Vector3.new(0, 0.5, 0)), Transparency = 1, CanCollide = false, CanQuery = false, Parent = folder })
	local mist = Instance.new("ParticleEmitter")
	mist.Name = "Mist"
	mist.Rate = 50
	mist.Lifetime = NumberRange.new(1.5, 3)
	mist.Speed = NumberRange.new(3, 8)
	mist.SpreadAngle = Vector2.new(60, 60)
	mist.Size = NumberSequence.new(5, 12)
	mist.Transparency = NumberSequence.new(0.4, 1)
	mist.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
	mist.Parent = foot
	asset("Waterfall_Lip", CFrame.lookAt(wpos + Vector3.new(0, Config.TOWER_HEIGHT / 2, 0), wpos + Vector3.new(0, Config.TOWER_HEIGHT / 2, 0) + wdir), folder, { size = 16, axis = "X" })
	for k = 1, 10 do
		local ca = rng:NextNumber(0, math.pi * 2)
		local cy = GY + rng:NextNumber(10, Config.TOWER_HEIGHT - 20)
		local cpos = Vector3.new(tower.X + math.cos(ca) * (Config.TOWER_RADIUS + 2), cy, tower.Z + math.sin(ca) * (Config.TOWER_RADIUS + 2))
		asset(if k % 2 == 0 then "Cliff_Chunk_A" else "Cliff_Chunk_B", CFrame.new(cpos), folder, { size = rng:NextNumber(14, 22), collide = true })
	end
	local sign = part({ Name = "ClimbSign", Size = Vector3.new(6, 3, 0.3), CFrame = CFrame.new(tower.X - 48, GY + 2, tower.Z - 20), Transparency = 1, CanCollide = false, Parent = folder })
	billboard(sign, "🦘 THE WATERFALL 🦘\nClimb higher → better mutations", Color3.fromRGB(150, 230, 255), 4, 400, UDim2.fromOffset(320, 70))
end

---------------------------------------------------------------------------
-- Templates in ServerStorage: the rod tool (per tier) and the Lurker
---------------------------------------------------------------------------
local function buildRodTemplate()
	local tool = Instance.new("Tool")
	tool.Name = "Rod"
	tool.CanBeDropped = false
	tool.ToolTip = "Click / tap to cast"
	-- If the rod points the wrong way on your rig, tweak this (or use a Tool Grip Editor plugin).
	tool.Grip = CFrame.new(0, 0, -3) * CFrame.Angles(math.rad(25), 0, 0)
	local handle = part({ Name = "Handle", Anchored = false, CanCollide = false, Massless = true, Size = Vector3.new(0.25, 0.25, 7), Color = Config.Rods[1].color, Material = Enum.Material.Wood, Parent = tool })
	local tip = Instance.new("Attachment")
	tip.Name = "Tip"
	tip.Position = Vector3.new(0, 0, 3.5)
	tip.Parent = handle
	local reel = part({ Name = "Reel", Anchored = false, CanCollide = false, Massless = true, Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 0.7, 0.7), Color = Color3.fromRGB(60, 60, 70), Material = Enum.Material.Metal, Parent = tool })
	reel.CFrame = handle.CFrame * CFrame.new(0, -0.35, -2)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = reel
	weld.Parent = reel
	tool.Parent = ServerStorage
	return tool
end

local function buildLurkerTemplate()
	local model = Instance.new("Model")
	model.Name = "Lurker"
	local head = part({ Name = "Head", Shape = Enum.PartType.Ball, Size = Vector3.one * 26, Color = Color3.fromRGB(18, 28, 30), Material = Enum.Material.SmoothPlastic, CanCollide = false, CanQuery = false, Parent = model })
	model.PrimaryPart = head
	local function attach(p: BasePart)
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = p
		w.Parent = p
		p.Parent = model
	end
	local headAsset = Assets.spawn("Lurker_Head", head.CFrame, { size = 28, axis = "Z" })
	local eyeOffsets = { Vector3.new(-6, 6, -10), Vector3.new(6, 6, -10) }
	if headAsset and headAsset.PrimaryPart then
		head.Transparency = 1
		for _, d in headAsset:GetDescendants() do
			if d:IsA("BasePart") then
				attach(d)
			end
		end
		eyeOffsets = Config.LURKER_EYE_OFFSETS
	end
	for _, offset in eyeOffsets do
		local yaw = CFrame.Angles(0, math.rad(Config.ASSET_YAW_DEGREES), 0)
		local eyeModel = Assets.spawn("Lurker_Eye", head.CFrame * yaw * CFrame.new(offset) * yaw:Inverse(), { size = 6 })
		local eye: BasePart
		if eyeModel and eyeModel.PrimaryPart then
			eye = eyeModel.PrimaryPart
		else
			eye = part({ Name = "Eye", Shape = Enum.PartType.Ball, Size = Vector3.one * 6, Color = Color3.fromRGB(255, 220, 60) })
			eye.CFrame = head.CFrame * CFrame.new(offset)
			local pupil = part({ Name = "Pupil", Size = Vector3.new(0.8, 4.5, 0.8), Color = Color3.new(0, 0, 0) })
			pupil.CFrame = eye.CFrame * CFrame.new(0, 0, -2.8)
			attach(pupil)
		end
		eye.Material = Enum.Material.Neon
		attach(eye)
	end
	if not headAsset then
		for i = -4, 4 do
			local tooth = Instance.new("WedgePart")
			tooth.Size = Vector3.new(1.4, 3, 1.4)
			tooth.Color = Color3.fromRGB(235, 230, 210)
			tooth.Material = Enum.Material.SmoothPlastic
			tooth.CFrame = head.CFrame * CFrame.new(i * 2.1, -1.5, -12.2 + math.abs(i) * 0.5) * CFrame.Angles(math.rad(180), 0, 0)
			attach(tooth)
		end
	end
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(255, 200, 60)
	glow.Range = 40
	glow.Brightness = 3
	glow.Parent = head
	model.Parent = ServerStorage
	return model
end

---------------------------------------------------------------------------
-- Lighting objects (the client tweens them for day/night)
---------------------------------------------------------------------------
local function buildLighting()
	Lighting.ClockTime = 14
	Lighting.Brightness = 2.2
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.GlobalShadows = true
	local function ensure(className: string, name: string): Instance
		local existing = Lighting:FindFirstChild(name)
		if existing then
			return existing
		end
		local inst = Instance.new(className)
		inst.Name = name
		inst.Parent = Lighting
		return inst
	end
	local atmosphere = ensure("Atmosphere", "Atmosphere") :: Atmosphere
	atmosphere.Density = 0.3
	atmosphere.Haze = 1
	atmosphere.Color = Color3.fromRGB(199, 170, 140)
	atmosphere.Decay = Color3.fromRGB(106, 112, 125)
	ensure("ColorCorrectionEffect", "DayNight")
	local bloom = ensure("BloomEffect", "Bloom") :: BloomEffect
	bloom.Intensity = 0.6
	bloom.Threshold = 1.6
	ensure("SunRaysEffect", "SunRays")
	ensure("Sky", "Sky")
	-- dynamic clouds (lives under Terrain)
	pcall(function()
		local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
		clouds.Cover = 0.55
		clouds.Density = 0.6
		clouds.Color = Color3.fromRGB(255, 250, 245)
		clouds.Parent = workspace.Terrain
	end)
end

---------------------------------------------------------------------------
function WorldBuilder.build()
	local old = workspace:FindFirstChild("Map")
	if old then
		old:Destroy()
	end
	for _, name in { "Rod", "Lurker" } do
		local t = ServerStorage:FindFirstChild(name)
		if t then
			t:Destroy()
		end
	end
	WorldBuilder.Info.dockParts = {}
	WorldBuilder.Info.zones = {}
	WorldBuilder.Info.beacons = {}
	WorldBuilder.Info.leaderboards = {}
	WorldBuilder.Info.plots = {}
	WorldBuilder.Info.ringParts = {}
	WorldBuilder.Info.ledges = {}

	local map = Instance.new("Folder")
	map.Name = "Map"
	map.Parent = workspace
	WorldBuilder.Info.map = map

	buildTerrain()
	buildLighting()
	buildDock(map)
	buildShaft(map)
	buildWaterfall(map)
	buildScenery(map)

	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = CFrame.new(0, GY + 1, -30) -- bottom 0.5 above the grass
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Color = WOOD
	spawn.Material = Enum.Material.WoodPlanks
	spawn.Parent = map
	WorldBuilder.Info.spawnPosition = spawn.Position

	local sellCounter, sellPrompt = stall(map, "FishMarket", "Stall_Market", Vector3.new(24, GY, -30), Color3.fromRGB(60, 160, 90), "💰 FISH MARKET", Color3.fromRGB(255, 220, 80))
	sellPrompt.ActionText = "Sell fish"
	sellPrompt.ObjectText = "Fish Market"
	WorldBuilder.Info.sellPrompt = sellPrompt
	WorldBuilder.Info.sellPosition = sellCounter.Position

	local _, shopPrompt = stall(map, "RodShop", "Stall_RodShop", Vector3.new(-24, GY, -30), Color3.fromRGB(70, 110, 190), "🎣 ROD SHOP", Color3.fromRGB(140, 200, 255))
	shopPrompt.ActionText = "Browse rods"
	shopPrompt.ObjectText = "Rod Shop"
	WorldBuilder.Info.shopPrompt = shopPrompt

	buildBeacons(map)
	buildLeaderboard(map, "Power", Vector3.new(-9, GY + 5.5, -52))
	buildLeaderboard(map, "Income", Vector3.new(9, GY + 5.5, -52))

	local plots = Instance.new("Folder")
	plots.Name = "Plots"
	plots.Parent = map
	for i = 1, Config.PLOT_COUNT do
		table.insert(WorldBuilder.Info.plots, buildPlot(plots, i, PLOT_CENTERS[i]))
	end

	buildRodTemplate()
	buildLurkerTemplate()

	WorldBuilder.Info.pondCheck = WorldBuilder.verifyPond(map)
	print("[WorldBuilder] Pond check: " .. WorldBuilder.Info.pondCheck .. " · assets " .. (if ReplicatedStorage:FindFirstChild("Assets") then "loaded" else "not imported (using stand-ins)"))
end

return WorldBuilder
