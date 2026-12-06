assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 07: ReplicatedStorage.Assets.Games' client props
-- for the pull and the kite (architecture 239 section 6.5). Client clones only (outside the arrival preload); every part is
-- anchored, CanCollide, CanQuery and CanTouch false, Massless; no tags, no attributes but the documented ones. Idempotent.
--   PedalTractor: the world's own Tractor1 (Map.Countryside.Near.PullLanes, report 241: Body with Trim merged, and Wheels; the
--     promoted Meshy v2 voxel model) copied, so the moving copy the client draws looks exactly like the idle tractor it hides.
--     Pivot at the base centre, nose -Z (the world's tractors are turned 90 degrees, nose -X: the client pivots the copy to
--     CFrame.new(x, 0, laneZ) * CFrame.Angles(0, math.rad(90), 0), as the world's). Body.RiderSeat at model (0, 2.5, 1.0) facing
--     -Z (the rider's hips, facing the nose; 190 #1); Body.Hitch at the rear, model (0, 0.75, 2.25).
--   PullSled: the world's Sled1 (the Sled part only) copied the same way; Sled.Slot1 (the middle), Slot2 (the front, toward the
--     tractor) and Slot3 (the back) on the deck top, model y 1.0 at z 0, -1.65 and +1.65: PullLoad k fills Slot1..Slot<k>;
--     Sled.Hitch at the front, model (0, 0.5, -2.5).
--   SledPumpkin: Assets.PumpkinPreview's Body and Ribs at 0.243 scale, two parts (no Face, Rosette or Leaf; the Stem fused into
--     the Ribs union, so it wears the ribs' darker shade): 1.7 studs across, 1.6 tall with its stem; both UsePartColor for
--     PumpkinLook.apply(model, crop, mutation). Pivot at the base centre. (The first run built four parts; v2-d51-07b rebuilt it.)
--   Kite: fused from shared-assets/voxel/models/giant-pumpkin/concepts-d5/Kite.json (the Drop 5 board's kite), the sail thinned
--     to 0.3 stud and the spars to 0.3 x 0.5 so the cross shows on both faces: Sail (UsePartColor; the client paints it
--     KiteLooks[KiteLook].sailHex) and Frame (the spars and the tail, cream with red bows). 3.8 x 6.2 x 0.5 studs, the front (-Z)
--     toward the flyer; pivot at the spar crossing, model (0, 4.25, 0), where Frame.Bridle sits 0.4 in front. Kite.Line is the
--     Beam template (Attachment0, Attachment1 nil): the client sets Attachment0 to the flyer's RightGripAttachment and
--     Attachment1 to Frame.Bridle.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local assets = RS.Assets
local games = assets.Games
local lanes = workspace.Map.Countryside.Near.PullLanes
local built = {}

local function clean(root: Instance)
	local list = root:GetDescendants()
	table.insert(list, root)
	for _, d in list do
		for _, tag in CS:GetTags(d) do
			CS:RemoveTag(d, tag)
		end
		for name in d:GetAttributes() do
			d:SetAttribute(name, nil)
		end
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
		end
	end
end
local function attach(part: BasePart, name: string, modelPos: Vector3): Attachment
	local a = Instance.new("Attachment")
	a.Name = name
	a.CFrame = part.CFrame:ToObjectSpace(CFrame.new(modelPos)) -- the model sits at the origin here, axes unturned
	a.Parent = part
	return a
end
local function primary(model: Model, part: BasePart)
	part.PivotOffset = part.CFrame:Inverse() -- keeps the model's pivot at the origin (base centre)
	model.PrimaryPart = part
end

if games:FindFirstChild("PedalTractor") == nil then
	local t = lanes.Tractor1:Clone()
	t.Name = "PedalTractor"
	clean(t)
	t:PivotTo(CFrame.identity)
	primary(t, t.Body)
	attach(t.Body, "RiderSeat", Vector3.new(0, 2.5, 1.0))
	attach(t.Body, "Hitch", Vector3.new(0, 0.75, 2.25))
	t.Parent = games
	table.insert(built, "PedalTractor")
end

if games:FindFirstChild("PullSled") == nil then
	local s = lanes.Sled1:Clone()
	s.Name = "PullSled"
	clean(s)
	s:PivotTo(CFrame.identity)
	primary(s, s.Sled)
	attach(s.Sled, "Slot1", Vector3.new(0, 1.0, 0))
	attach(s.Sled, "Slot2", Vector3.new(0, 1.0, -1.65))
	attach(s.Sled, "Slot3", Vector3.new(0, 1.0, 1.65))
	attach(s.Sled, "Hitch", Vector3.new(0, 0.5, -2.5))
	s.Parent = games
	table.insert(built, "PullSled")
end

if games:FindFirstChild("SledPumpkin") == nil then
	-- two parts (239 6.5 "Body and Ribs"): the stem is fused into the Ribs union, so it takes the ribs' darker shade; no leaf
	local FAR_P = CFrame.new(0, -2000, 40)
	local scratchP = Instance.new("Folder")
	scratchP.Name = "ZZ_XDScratchPumpkin"
	scratchP.Parent = workspace
	local p = assets.PumpkinPreview:Clone()
	p.Name = "SledPumpkin"
	for _, n in { "Face", "Rosette", "Leaf" } do
		local c = p:FindFirstChild(n)
		if c then
			c:Destroy()
		end
	end
	clean(p)
	p:PivotTo(FAR_P)
	p.Parent = scratchP -- UnionAsync needs the parts in the DataModel
	local ok, ribs = pcall(function()
		return p.Ribs:UnionAsync({ p.Stem }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	end)
	assert(ok and ribs, "UnionAsync failed for SledPumpkin.Ribs: " .. tostring(ribs))
	local fused = ribs :: UnionOperation
	fused.Name = "Ribs"
	fused.UsePartColor = true
	fused.Color = p.Ribs.Color
	fused.Material = p.Ribs.Material
	p.Ribs:Destroy()
	p.Stem:Destroy()
	fused.Parent = p
	clean(p)
	p.Parent = nil
	scratchP:Destroy()
	p:PivotTo(CFrame.identity)
	p:ScaleTo(1.7 / 7)
	primary(p, p.Body)
	p.Parent = games
	table.insert(built, "SledPumpkin")
end

if games:FindFirstChild("Kite") == nil then
	local FAR = Vector3.new(0, -2000, 0)
	local scratch = workspace:FindFirstChild("ZZ_XDScratch") or Instance.new("Folder")
	scratch.Name = "ZZ_XDScratch"
	scratch.Parent = workspace
	-- { hex, x0, y0, z0, sx, sy, sz } in model studs
	local SAIL = { { -0.25, 2.5, 0.5, 1.5 }, { -0.75, 3, 0.5, 1 }, { 0.25, 3, 0.5, 1 }, { -1.25, 3.5, 0.5, 0.5 }, { 0.75, 3.5, 0.5, 0.5 },
		{ -1.75, 4, 1.5, 0.5 }, { -0.25, 4, 2, 0.5 }, { -1.25, 4.5, 1, 0.5 }, { -0.25, 4.5, 1.5, 0.5 }, { -0.75, 5, 0.5, 0.5 },
		{ -0.25, 5, 1, 0.5 }, { -0.25, 5.5, 0.5, 0.5 } }
	local FRAME = {
		{ "#6e4527", -0.15, 2.3, -0.25, 0.3, 3.9, 0.5 }, { "#6e4527", -1.9, 4.1, -0.25, 3.8, 0.3, 0.5 }, -- the spars
		{ "#f3e3c3", -0.25, 0, -0.25, 0.5, 2.5, 0.5 }, { "#c8473a", -0.75, 0, -0.25, 0.5, 0.5, 0.5 }, { "#c8473a", 0.25, 0, -0.25, 0.5, 0.5, 0.5 },
		{ "#c8473a", -0.75, 1, -0.25, 0.5, 0.5, 0.5 }, { "#c8473a", 0.25, 1, -0.25, 0.5, 0.5, 0.5 }, -- the tail and its bows
	}
	local function box(hex: string, x: number, y: number, z: number, sx: number, sy: number, sz: number): Part
		local part = Instance.new("Part")
		part.Name = "KiteBox"
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Size = Vector3.new(sx, sy, sz)
		part.CFrame = CFrame.new(FAR + Vector3.new(x, y, z) + part.Size / 2)
		part.Color = Color3.fromHex(hex)
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = scratch
		return part
	end
	local function fuse(name: string, parts: { Part }, usePartColor: boolean): UnionOperation
		local first = table.remove(parts, 1) :: Part
		local ok, union = pcall(function()
			return first:UnionAsync(parts, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
		end)
		first:Destroy()
		for _, p in parts do
			p:Destroy()
		end
		assert(ok and union, "UnionAsync failed for " .. name .. ": " .. tostring(union))
		local u = union :: UnionOperation
		u.Name = name
		u.UsePartColor = usePartColor
		u.Anchored = true
		u.CanCollide = false
		u.CanQuery = false
		u.CanTouch = false
		u.Massless = true
		u.CastShadow = true
		u.CFrame = u.CFrame - FAR
		return u
	end
	local ok, err = pcall(function()
		local sailParts = {}
		for _, b in SAIL do
			table.insert(sailParts, box("#f0841c", b[1], b[2], -0.15, b[3], b[4], 0.3))
		end
		local frameParts = {}
		for _, b in FRAME do
			table.insert(frameParts, box(b[1], b[2], b[3], b[4], b[5], b[6], b[7]))
		end
		local kite = Instance.new("Model")
		kite.Name = "Kite"
		local sail = fuse("Sail", sailParts, true)
		sail.Color = Color3.fromHex("#f0841c") -- the plain look; the client paints KiteLooks[KiteLook].sailHex
		local frame = fuse("Frame", frameParts, false)
		sail.Parent = kite
		frame.Parent = kite
		frame.PivotOffset = frame.CFrame:Inverse() * CFrame.new(0, 4.25, 0) -- the pivot at the spar crossing
		kite.PrimaryPart = frame
		attach(frame, "Bridle", Vector3.new(0, 4.25, -0.4))
		local line = Instance.new("Beam")
		line.Name = "Line"
		line.Color = ColorSequence.new(Color3.fromHex("#4a2e1a"))
		line.Transparency = NumberSequence.new(0.1)
		line.Width0 = 0.08
		line.Width1 = 0.14
		line.FaceCamera = true
		line.Segments = 1
		line.LightInfluence = 0.3
		line.Brightness = 1
		line.Enabled = true
		line.Parent = kite
		kite.Parent = games
	end)
	scratch:Destroy()
	assert(ok, tostring(err))
	table.insert(built, "Kite")
end

local out = {}
for _, n in { "PedalTractor", "PullSled", "SledPumpkin", "Kite" } do
	local m = games:FindFirstChild(n) :: Model
	local cf, size = m:GetBoundingBox()
	local parts, atts = {}, {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, string.format("%s%s", d.Name, if d:IsA("UnionOperation") and (d :: UnionOperation).UsePartColor then "(upc)" else ""))
		elseif d:IsA("Attachment") then
			table.insert(atts, string.format("%s@(%.2f,%.2f,%.2f)", d.Name, d.WorldPosition.X, d.WorldPosition.Y, d.WorldPosition.Z))
		end
	end
	local pivot = m:GetPivot().Position
	table.insert(out, string.format("%s: parts %s; size (%.2f, %.2f, %.2f) centre (%.2f, %.2f, %.2f); pivot (%.2f, %.2f, %.2f); %s", n, table.concat(parts, ","),
		size.X, size.Y, size.Z, cf.Position.X, cf.Position.Y, cf.Position.Z, pivot.X, pivot.Y, pivot.Z, table.concat(atts, " ")))
end
return "built now: " .. (if #built > 0 then table.concat(built, ", ") else "nothing") .. "\n" .. table.concat(out, "\n")
	.. "\nscratch left: " .. tostring(workspace:FindFirstChild("ZZ_XDScratch") ~= nil)
