assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d414-90-cat-install.luau (world-builder, giant-pumpkin v2 Drop 4.1.4 "Marmalade's rounds", report 209; Edit via execute_luau; self-contained: the model is the block below, no registry to load first)
-- The walking Marmalade's world, staged and reversible, in the manner of d413-90 (GM decisions 55 and 59: the client template, the Hub from 200 to 197 of its 205 line). Four UNITS:
--   Template   ReplicatedStorage.Assets.People.Marmalade: a Model of eight UnionOperations (Body, Head, Eyes, Tail, LegFL, LegFR, LegHL, LegHR; PrimaryPart Body) built from models/giant-pumpkin/meshy-folk/Marmalade_Walk.json at 0.8 (the block
--              below) in VoxelBuilder's union mode, Plastic, UsePartColor false; his pivot the middle of the four paws on the floor (-Z his front, +X his right), set on CAT_SEAT, CFrame.new(-39, 4, 5) * CFrame.Angles(0, rad(-90), 0);
--              seven Attachments with no turn of their own at the contract's pivots; every part Anchored, CanCollide / CanQuery / CanTouch false, CastShadow true; no script, tag, attribute or prompt
--   Marks      the 21 CatMark Attachments (tag CatMark, attribute MarkId; a mark's WorldCFrame = CFrame.new(x, y, z) * CFrame.Angles(0, rad(yaw), 0)), each named by its MarkId under the floor part its ray hits
--              (Hub.WestYard, Hub.GreenFloor or Hub.SeedStall.Counter)
--   HostMarks  buglist #109: the seven FairLife marks (Patches.Patch1..6.Gate.HostMark, Hub.Podium.PodiumMark) lowered 0.2 (centre y 1.10 -> 0.90, top 1.20 -> 1.00) so FairLife.poseOn stands the Host's soles on the floor
--   Cat        today's 3-part Hub.SeedStall.Marmalade (Body, Head, Tail, Head.NeckPivot, Tail.TailPivot), PARKED WHOLE (the same instance) at ServerStorage.D414Stage.Superseded.Marmalade, its home recorded in the attribute D414From
-- The template is built complete OFF the Map (a scratch folder in Workspace, destroyed in the same call) and staged at ServerStorage.D414Stage.New.Marmalade. "build" swaps template + marks + Host marks in ONE non-yielding block (an early Alt+P, or a crash,
-- never shows half of it), waits SETTLE_SECONDS and verifies every unit; a failure swaps the whole block back. "undo" is that block reversed (the template goes back to its stage, the marks are destroyed, the Host marks are raised): exact, proved by
-- digest. The park is a separate step and the LAST one: "park" asserts the replacement is applied and verified, then moves the old cat in one non-yielding block (FairLife's 4.1.3 findCat skips a missing cat quietly, and StallCat clones the template),
-- "unpark" brings the same instance home. The Hub goes 200 -> 197 of 205 and the Map 847 -> 844 with the park (the template is a client template: ReplicatedStorage, no Map part).
-- Modes: "status" | "models" | "build" | "undo" | "redo" | "reseat" | "park" | "unpark" | "verify" | "snapshot" and "compare" (LABEL: the digest of each unit's home instances, kept in _G.D414Snaps and read again; "Cat" reads
--        "home <digest>" at the stall and "parked <digest>" in the stage, the digest ignoring D414From, so a park that changes nothing but the parent keeps the same number)
--        "redo" is "build" from the staged template with no settle (non-yielding), for a round trip in one call; "reseat" (report 209b) moves the placed marks to the table's rows in one non-yielding block, e.g. after a mark is retaken
-- ONLY = { "Cat" } names the units a snapshot or compare reads (nil: all four). Edit only (it refuses to run while Studio runs); the write modes refuse while a DevPlayLock other than a world-builder's is set.
-- Nothing in the world marks this install's work: no attribute or tag on the template, the CatMarks or the Host marks (the template and the marks are known by path, name, tag and the verify; the Host marks by path and y), so there is
-- nothing to clear at the preflight except ServerStorage.D414Stage (the parked cat, for the Studio undo): the GM destroys it in one line once the rendered checks pass; after that the undo is Version History.
-- Loaded as two chunks in Studio when pasted (tools/d414-split-install.mjs cuts this file at the -- ==== PART 2 ==== line, drops the comments and the indentation and bridges the locals through _G.D414Core: execute_luau takes about 30 KB;
-- part 1 is about 28 KB, part 2 about 15 KB); as one file it runs whole. Set MODE (and LABEL) in part 2. Once both chunks have run in a Studio session, a mode is one short call: return _G.D414Install.run("unpark").
-- Re-run: paste part 1, then part 2 with MODE = "park" or "unpark" (or "undo", "verify", "status"); in a session where they already ran, return _G.D414Install.run("park").
-- Companions: world/d414-91-cat-proofs.luau (floor rays, corridor rays, template clones, the Host's soles: read-only) and world/d5-74-part-census.luau (CAT_PARKED: Hub 197 of 205, Map 844 after the park).
local MODE = "status"
local ONLY: { string }? = nil
local LABEL: string? = nil
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local V3 = Vector3.new
local STAGE, NEW, OLD, TEMP = "D414Stage", "New", "Superseded", "D414Temp"
local HOME_ATTR, TAG, CAT = "D414From", "CatMark", "Marmalade"
local SCALE = 0.8
local SEAT = CFrame.new(-39, 4, 5) * CFrame.Angles(0, math.rad(-90), 0)
local MATERIAL = Enum.Material.Plastic -- the people's unions are Plastic, UsePartColor false (README "Marmalade in Studio")
local SPLIT_ONE_BOX = true -- a part of one box is built as two touching boxes so it is a UnionOperation like the rest (none of the eight is one box)
local TOL = 0.002
local SETTLE_SECONDS = 0.6
local UNITS = { "Template", "Marks", "HostMarks", "Cat" }
local PART_ORDER = { "Body", "Head", "Eyes", "Tail", "LegFL", "LegFR", "LegHL", "LegHR" }
-- the seven pivots, studs from his pivot at 0.8 (report 206's contract, README "Marmalade_Walk"); Eyes moves with the Head and has none
local ATTACHMENTS = {
	{ part = "Body", name = "HipPivot", at = V3(0, 0.8, 0.5) },
	{ part = "Head", name = "NeckPivot", at = V3(0, 1.6, -0.7) },
	{ part = "Tail", name = "TailPivot", at = V3(0, 1.5, 0.9) },
	{ part = "LegFL", name = "ShoulderPivot", at = V3(-0.5, 0.8, -0.5) },
	{ part = "LegFR", name = "ShoulderPivot", at = V3(0.5, 0.8, -0.5) },
	{ part = "LegHL", name = "HipPivot", at = V3(-0.5, 0.8, 0.5) },
	{ part = "LegHR", name = "HipPivot", at = V3(0.5, 0.8, 0.5) },
}
-- each part's box in model studs, min then max corner: the README's "Marmalade_Walk" table, kept apart from the model block as a second source
local BOXES: { [string]: { number } } = {
	Body = { -0.7, 0.8, -1.1, 0.7, 1.6, 0.9 },
	Head = { -0.7, 1.6, -1.7, 0.7, 3.0, -0.5 },
	Eyes = { -0.5, 2.2, -1.5, 0.5, 2.4, -1.3 },
	Tail = { -0.1, 1.4, 0.7, 0.1, 2.8, 1.3 },
	LegFL = { -0.7, 0, -0.7, -0.3, 0.8, -0.3 },
	LegFR = { 0.3, 0, -0.7, 0.7, 0.8, -0.3 },
	LegHL = { -0.7, 0, 0.3, -0.3, 0.8, 0.7 },
	LegHR = { 0.3, 0, 0.3, 0.7, 0.8, 0.7 },
}
-- the 21 marks (report 206's contract table, art/board-cat/marks.json): id, x, y, z, yaw in degrees
local MARKS: { { any } } = {
	{ "CAT_SEAT", -39.0, 4.0, 5.0, -90 },
	{ "CAT_LOAF", -39.2, 4.0, 5.0, 0 },
	{ "CAT_LAND", -36.0, 1.0, 6.9, -122.3 },
	{ "CAT_TAKEOFF", -35.7, 1.0, 7.6, 51.8 }, -- report 209b (playtest 213 #1): was (-36.6, 1.0, 7.6) yaw 42.7; the yaw is the facing to CAT_SEAT, as marks.json always made it (atan2(3.3, 2.6) = 51.8); MODE "reseat" moves a placed mark to this row
	{ "CAT_A1", -34.6, 1.0, 8.6, 180 },
	{ "CAT_A2", -34.2, 1.0, 10.0, 180 },
	{ "CAT_A3", -34.2, 1.0, 12.2, 180 },
	{ "CAT_A4", -33.0, 1.0, 13.0, -90 },
	{ "CAT_A5", -31.7, 1.0, 12.0, 0 },
	{ "CAT_A6", -31.6, 1.0, 9.8, -90 },
	{ "CAT_A7", -33.6, 1.0, 8.0, 90 },
	{ "CAT_B1", -37.6, 1.0, 9.6, 90 },
	{ "CAT_B2", -43.8, 1.0, 9.8, 90 },
	{ "CAT_B3", -46.1, 1.0, 10.7, 52 },
	{ "CAT_B4", -48.4, 1.0, 12.0, 90 },
	{ "CAT_B5", -42.0, 1.0, 12.2, -90 },
	{ "CAT_B6", -37.8, 1.0, 10.6, -90 },
	{ "CAT_C1", -35.6, 1.0, 9.2, -90 },
	{ "KEEPER_LANE_HOME", -42.6, 1.0, 0.0, 180 }, -- report 241 (buglist #111): was x -42.1; Pip's arms reach 2.41 studs sideways and the counter's back face is x -40.00
	{ "KEEPER_LANE_END", -42.6, 1.0, 5.2, 180 }, -- report 241 (buglist #111): was x -42.1
	{ "KEEPER_PET", -41.3, 1.0, 5.2, -90 },
}
-- buglist #109: the seven FairLife marks, invisible 2 x 0.2 x 2, as read 2026-10-22 (x and z are checked against the part before anything moves)
local HOST_MARKS = {
	{ path = "Map/Patches/Patch1/Gate/HostMark", x = -48.5, z = -51 },
	{ path = "Map/Patches/Patch2/Gate/HostMark", x = -4.5, z = -51 },
	{ path = "Map/Patches/Patch3/Gate/HostMark", x = 39.5, z = -51 },
	{ path = "Map/Patches/Patch4/Gate/HostMark", x = -48.5, z = 51 },
	{ path = "Map/Patches/Patch5/Gate/HostMark", x = -4.5, z = 51 },
	{ path = "Map/Patches/Patch6/Gate/HostMark", x = 39.5, z = 51 },
	{ path = "Map/Hub/Podium/PodiumMark", x = 42.5, z = -12 },
}
local HOST_Y_OLD, HOST_Y_NEW, HOST_SIZE = 1.1, 0.9, V3(2, 0.2, 2)
-- ==== MODEL BEGIN (generated by tools/d414-pack-cat.mjs; do not edit by hand) ====
local CAT_MODEL = [==[{"format":"t-interactive-voxel/1","name":"Marmalade_Walk","voxelSize":0.25,"origin":[-0.875,0,-2.125],"palette":{"C":"#f6e3c0","E":"#2a1a10","G":"#7fc04a","I":"#f4b8b8","N":"#f2a7b0","O":"#e8862c","R":"#c8473a","S":"#c0570d","W":"#ffffff","Y":"#f2c230"},"parts":[{"name":"Body","offset":[0,4,3],"boxes":"O001119C101538O601119O109531O011123O611123S014121S614121O015121O615121S016121S616121O017121O617121S018121S618121O019121O619121Y320111R031712O133511S134511O135511S136511O137511S138511O239311"},{"name":"Head","offset":[0,8,0],"boxes":"C200311O001725C210111N310111C410111O021135E121214N321114E421214O621135O125521O331124O132233O432233O141211O441211S145111O245111S345111O445111S545111I151111I551111O052122O352111O652122S353111O354111"},{"name":"Eyes","offset":[1,11,1],"boxes":"G000211G300211"},{"name":"Tail","offset":[3,7,12],"boxes":"O001112S011112O021112S031112O041112W051112W060112"},{"name":"LegFL","offset":[0,0,5],"boxes":"C000212O010232"},{"name":"LegFR","offset":[5,0,5],"boxes":"C000212O010232"},{"name":"LegHL","offset":[0,0,10],"boxes":"C000212O010222S030212"},{"name":"LegHR","offset":[5,0,10],"boxes":"C000212O010222S030212"}],"rig":{"Body":[0,1,0.625],"Head":[0,2,-0.875],"Eyes":[0,2,-0.875],"Tail":[0,1.875,1.125],"LegFL":[-0.625,1,-0.625],"LegFR":[0.625,1,-0.625],"LegHL":[-0.625,1,0.625],"LegHR":[0.625,1,0.625]},"rigScale":0.8}]==]
-- ==== MODEL END ====

-- ------------------------------------------------------------------------------------------------ helpers
local function resolve(path: string): Instance?
	local cur: Instance? = workspace
	for seg in string.gmatch(path, "[^/]+") do
		cur = if cur then cur:FindFirstChild(seg) else nil
	end
	return cur
end
local function seedStall(): Instance
	return assert(resolve("Map/Hub/SeedStall"), "no Workspace.Map.Hub.SeedStall")
end
local function peopleFolder(): Instance
	return assert(assert(RS:FindFirstChild("Assets"), "no ReplicatedStorage.Assets"):FindFirstChild("People"), "no ReplicatedStorage.Assets.People")
end
local function selfAndDesc(root: Instance): { Instance }
	local t = root:GetDescendants()
	table.insert(t, 1, root)
	return t
end
local function folderIn(parent: Instance, name: string, create: boolean): Instance?
	local f = parent:FindFirstChild(name)
	if f == nil and create then
		local nf = Instance.new("Folder")
		nf.Name = name
		nf.Parent = parent
		f = nf
	end
	return f
end
-- ServerStorage.D414Stage.<kind> (New: the staged template, Superseded: the parked cat); nil when absent and not created
local function slot(kind: string, create: boolean): Instance?
	local root = folderIn(SS, STAGE, create)
	return if root then folderIn(root, kind, create) else nil
end
local function inSlot(kind: string): Instance?
	local s = slot(kind, false)
	return if s then s:FindFirstChild(CAT) else nil
end
local function pruneStage()
	local root = SS:FindFirstChild(STAGE)
	if root == nil then
		return
	end
	for _, kind in root:GetChildren() do
		if #kind:GetChildren() == 0 then
			kind:Destroy()
		end
	end
	if #root:GetChildren() == 0 then
		root:Destroy()
	end
end
local B36 = "0123456789abcdefghijklmnopqrstuvwxyz"
-- the model as the file wrote it: a part's boxes text (7 characters per box: the palette key, then x y z sx sy sz as base-36 digits) expands to the [key,x,y,z,sx,sy,sz] tables
local function decode(): any
	local m = HttpService:JSONDecode(CAT_MODEL)
	assert(m.format == "t-interactive-voxel/1" and m.name == "Marmalade_Walk", "the block is not Marmalade_Walk (t-interactive-voxel/1)")
	for _, p in m.parts do
		local s = p.boxes
		assert(type(s) == "string" and #s % 7 == 0, p.name .. ": the boxes text is not a multiple of 7 characters")
		local list = {}
		for i = 1, #s, 7 do
			local b: { any } = { string.sub(s, i, i) }
			for k = 1, 6 do
				local at = string.find(B36, string.sub(s, i + k, i + k), 1, true)
				assert(at, p.name .. ": a box digit is not base 36")
				b[k + 1] = at - 1
			end
			table.insert(list, b)
		end
		p.boxes = list
	end
	return m
end
local function partSpec(model: any, name: string): any
	for _, p in model.parts do
		if p.name == name then
			return p
		end
	end
	error("model " .. tostring(model.name) .. " has no part " .. name)
end
local function hex(h: string): Color3
	return Color3.fromRGB(tonumber(string.sub(h, 2, 3), 16) or 0, tonumber(string.sub(h, 4, 5), 16) or 0, tonumber(string.sub(h, 6, 7), 16) or 0)
end
local function djb2(s: string): number
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 4294967296
	end
	return h
end
local function rel(inst: Instance, root: Instance): string
	local names: { string }, cur: Instance? = {}, inst
	while cur ~= root do
		if cur == nil then
			return "<outside " .. inst.Name .. ">"
		end
		table.insert(names, 1, cur.Name)
		cur = cur.Parent
	end
	return table.concat(names, "/")
end
local function partsIn(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local function tagsUnder(root: Instance): number
	local n = 0
	for _, d in selfAndDesc(root) do
		n += #CS:GetTags(d)
	end
	return n
end

-- ------------------------------------------------------------------------------------------------ digest (equal digests = equal instances, to the rounding of 0.001)
local function num(n: number): string
	return string.format("%.3f", math.floor(n * 1000 + 0.5) / 1000)
end
local function enc(v: any): string
	local t = typeof(v)
	if t == "number" then
		return num(v)
	elseif t == "Vector3" then
		return num(v.X) .. "," .. num(v.Y) .. "," .. num(v.Z)
	elseif t == "CFrame" then
		local parts = {}
		for _, c in { v:GetComponents() } do
			table.insert(parts, num(c))
		end
		return table.concat(parts, ",")
	elseif t == "Color3" then
		return string.format("%d,%d,%d", math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5))
	elseif t == "Instance" then
		return "<" .. v:GetFullName() .. ">"
	end
	return tostring(v)
end
local DIGEST_PROPS: { { any } } = {
	{ "BasePart", { "Size", "CFrame", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanQuery", "CanTouch", "Massless", "CastShadow", "CollisionGroup", "Locked", "RootPriority", "PivotOffset" } },
	{ "UnionOperation", { "UsePartColor", "RenderFidelity", "CollisionFidelity" } },
	{ "Attachment", { "CFrame" } },
	{ "Model", { "WorldPivot" } },
}
-- (hash, entry count) over every entry "relative path|class|tags|attributes|properties", sorted; skipAttr names an attribute left out (the park's home record); a Model's PrimaryPart is read by its path inside the root,
-- so the digest does not change when the same instance is moved from the stall to the stage and back
local function digestOf(root: Instance, skipAttr: string?): (number, number)
	local entries: { string } = {}
	for _, inst in selfAndDesc(root) do
		local bits: { string } = { rel(inst, root), inst.ClassName }
		if inst:IsA("Model") then
			local primary = (inst :: Model).PrimaryPart
			table.insert(bits, "primary=" .. (if primary then rel(primary, root) else "nil"))
		end
		local tags = CS:GetTags(inst)
		table.sort(tags)
		table.insert(bits, table.concat(tags, ","))
		local attrs: { string } = {}
		for k, v in inst:GetAttributes() do
			if k ~= skipAttr then
				table.insert(attrs, k .. "=" .. enc(v))
			end
		end
		table.sort(attrs)
		table.insert(bits, table.concat(attrs, ","))
		for _, row in DIGEST_PROPS do
			if inst:IsA(row[1]) then
				for _, prop in row[2] do
					local ok, v = pcall(function()
						return (inst :: any)[prop]
					end)
					if ok then
						table.insert(bits, prop .. "=" .. enc(v))
					end
				end
			end
		end
		table.insert(entries, table.concat(bits, "|"))
	end
	table.sort(entries)
	return djb2(table.concat(entries, "\n")), #entries
end

-- ------------------------------------------------------------------------------------------------ geometry
-- the model-space box of a part's boxes at the scale: min and max corners in studs
local function boxOf(model: any, spec: any, scale: number): (Vector3, Vector3)
	local vs: number = model.voxelSize
	local origin = V3(model.origin[1], model.origin[2], model.origin[3])
	local base = origin + V3(spec.offset[1], spec.offset[2], spec.offset[3]) * vs
	local lo, hi = V3(math.huge, math.huge, math.huge), V3(-math.huge, -math.huge, -math.huge)
	for _, b in spec.boxes do
		local a = (base + V3(b[2], b[3], b[4]) * vs) * scale
		local z = a + V3(b[5], b[6], b[7]) * vs * scale
		lo = V3(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z))
		hi = V3(math.max(hi.X, z.X), math.max(hi.Y, z.Y), math.max(hi.Z, z.Z))
	end
	return lo, hi
end
-- a part's boxes as one UnionOperation named name, at pivot (model space -> world), in parent (inside the Workspace); VoxelBuilder's union mode at a scale
local function buildUnion(model: any, spec: any, pivot: CFrame, parent: Instance, name: string, scale: number): BasePart
	local vs: number = model.voxelSize
	local origin = V3(model.origin[1], model.origin[2], model.origin[3])
	local base = origin + V3(spec.offset[1], spec.offset[2], spec.offset[3]) * vs
	local list: { any } = spec.boxes
	if #list == 1 and SPLIT_ONE_BOX then
		local b = list[1]
		local axis, best = 5, b[5]
		for k = 6, 7 do
			if b[k] > best then
				axis, best = k, b[k]
			end
		end
		assert(best >= 2, name .. " is one voxel: nothing to split")
		local one, two = table.clone(b), table.clone(b)
		local half = best // 2
		one[axis] = half
		two[axis] = best - half
		two[axis - 3] = b[axis - 3] + half
		list = { one, two }
	end
	local parts: { BasePart } = {}
	for i, b in list do
		local size = V3(b[5], b[6], b[7]) * vs * scale
		local minCorner = (base + V3(b[2], b[3], b[4]) * vs) * scale
		local box = Instance.new("Part")
		box.Name = string.format("%s_Voxel%03d", name, i)
		box.Size = size
		box.CFrame = pivot * CFrame.new(minCorner + size / 2)
		box.Color = hex(model.palette[b[1]])
		box.Material = MATERIAL
		box.TopSurface = Enum.SurfaceType.Smooth
		box.BottomSurface = Enum.SurfaceType.Smooth
		box.Anchored = true
		box.Parent = parent
		table.insert(parts, box)
	end
	local result: BasePart
	if #parts == 1 then
		result = parts[1]
		result.Name = name
	else
		local first = parts[1]
		local rest = table.move(parts, 2, #parts, 1, {})
		local ok, union = pcall(function()
			return first:UnionAsync(rest, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
		end)
		for _, p in parts do
			p:Destroy()
		end
		assert(ok and union, string.format("the union of %s failed: %s", name, tostring(union)))
		union.Name = name
		union.UsePartColor = false
		union.Anchored = true
		union.Parent = parent
		result = union
	end
	return result
end
local function describe(p: BasePart, pivot: CFrame): string
	local cf = pivot:ToObjectSpace(p.CFrame)
	return string.format("centre (%.3f, %.3f, %.3f) size (%.3f, %.3f, %.3f)", cf.X, cf.Y, cf.Z, p.Size.X, p.Size.Y, p.Size.Z)
end
local function mkTemp(): Instance
	local old = workspace:FindFirstChild(TEMP)
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = TEMP
	f.Parent = workspace
	return f
end
-- the model file's rig (its pivots at scale 1, times rigScale) against the contract's seven pivots: the problems
local function rigProblems(model: any): { string }
	local problems: { string } = {}
	local k: number = model.rigScale
	if math.abs(k - SCALE) > 1e-9 then
		table.insert(problems, "the file's rig scale is " .. tostring(k) .. ", the build's is " .. tostring(SCALE))
	end
	for _, a in ATTACHMENTS do
		local p = model.rig[a.part]
		if p == nil then
			table.insert(problems, a.part .. " has no pivot in the file's rig")
		else
			local d = (V3(p[1], p[2], p[3]) * k - a.at).Magnitude
			if d > 1e-6 then
				table.insert(problems, string.format("%s.%s: the rig says %s, the contract %s", a.part, a.name, tostring(V3(p[1], p[2], p[3]) * k), tostring(a.at)))
			end
		end
	end
	return problems
end

-- ------------------------------------------------------------------------------------------------ the floor under a mark
-- the Hub's three floors a mark may stand on: WestYard and GreenFloor (top y 1.0) and the Counter (top y 4.0)
local function floorCandidates(): { BasePart }
	local list: { BasePart } = {}
	for _, path in { "Map/Hub/WestYard", "Map/Hub/GreenFloor", "Map/Hub/SeedStall/Counter" } do
		local p = resolve(path)
		assert(p and p:IsA("BasePart"), "no floor part " .. path)
		table.insert(list, p :: BasePart)
	end
	return list
end
-- the candidates whose plan contains (x, z) and whose top is at y; the point is read in the part's OWN axes, because the Counter is turned a quarter (its Size is 14 x 3 x 2 but its long side runs along world Z: found
-- by the first build, which rolled back on it)
local function floorSet(x: number, y: number, z: number): { BasePart }
	local set: { BasePart } = {}
	for _, p in floorCandidates() do
		local top = p.Position.Y + p.Size.Y / 2
		local r = p.CFrame:PointToObjectSpace(V3(x, p.Position.Y, z))
		if math.abs(r.X) <= p.Size.X / 2 and math.abs(r.Z) <= p.Size.Z / 2 and math.abs(top - y) < 0.005 then
			table.insert(set, p)
		end
	end
	return set
end
-- the floor ray of d41-90's floorAt: from y 8 down 20 studs, the people left out, CanCollide respected
local function floorRay(x: number, z: number): RaycastResult?
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex: { Instance } = {}
	local people = resolve("Map/Hub/People")
	if people then
		table.insert(ex, people)
	end
	rp.FilterDescendantsInstances = ex
	rp.RespectCanCollide = true
	return workspace:Raycast(V3(x, 8, z), V3(0, -20, 0), rp)
end

-- ------------------------------------------------------------------------------------------------ template
local function verifyTemplate(m: Instance): { string }
	local problems: { string } = {}
	local function bad(s: string)
		table.insert(problems, s)
	end
	if not m:IsA("Model") then
		return { "Marmalade is a " .. m.ClassName }
	end
	local model = decode()
	local pivot = (m :: Model):GetPivot()
	if (pivot.Position - SEAT.Position).Magnitude > TOL or pivot.LookVector:Dot(SEAT.LookVector) < 0.99999 or pivot.UpVector:Dot(SEAT.UpVector) < 0.99999 then
		bad(string.format("the model's pivot is at %s, CAT_SEAT's frame is at %s", tostring(pivot.Position), tostring(SEAT.Position)))
	end
	local primary = (m :: Model).PrimaryPart
	if primary == nil or primary.Name ~= "Body" then
		bad("PrimaryPart is not Body")
	end
	if #m:GetChildren() ~= #PART_ORDER then
		bad(string.format("%d children, expected %d", #m:GetChildren(), #PART_ORDER))
	end
	local feet, footCentre = {}, V3(0, 0, 0)
	for _, name in PART_ORDER do
		local p = m:FindFirstChild(name) :: BasePart?
		if p == nil or not p:IsA("UnionOperation") then
			bad(name .. " is missing or not a UnionOperation")
		else
			if not (p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and p.CastShadow) then
				bad(string.format("%s: Anchored %s CanCollide %s CanQuery %s CanTouch %s CastShadow %s", name, tostring(p.Anchored), tostring(p.CanCollide), tostring(p.CanQuery), tostring(p.CanTouch), tostring(p.CastShadow)))
			end
			if p.UsePartColor then
				bad(name .. " uses its part colour")
			end
			if p.Material ~= MATERIAL then
				bad(string.format("%s is %s, the people's unions are %s", name, p.Material.Name, MATERIAL.Name))
			end
			if p.Transparency ~= 0 or p.Reflectance ~= 0 then
				bad(name .. " is not opaque and matte")
			end
			local lo, hi = boxOf(model, partSpec(model, name), SCALE)
			local c = pivot:ToObjectSpace(p.CFrame)
			if (c.Position - (lo + hi) / 2).Magnitude > TOL or (p.Size - (hi - lo)).Magnitude > TOL or (c.RightVector - V3(1, 0, 0)).Magnitude > 1e-3 or (c.UpVector - V3(0, 1, 0)).Magnitude > 1e-3 then
				bad(string.format("%s is %s, the boxes say centre %s size %s", name, describe(p, pivot), tostring((lo + hi) / 2), tostring(hi - lo)))
			end
			local want = BOXES[name]
			if (lo - V3(want[1], want[2], want[3])).Magnitude > 0.001 or (hi - V3(want[4], want[5], want[6])).Magnitude > 0.001 then
				bad(string.format("%s's boxes are %s to %s, the README's table says %s to %s", name, tostring(lo), tostring(hi), tostring(V3(want[1], want[2], want[3])), tostring(V3(want[4], want[5], want[6]))))
			end
			if string.sub(name, 1, 3) == "Leg" then
				table.insert(feet, name)
				footCentre += c.Position
				if math.abs(c.Position.Y - p.Size.Y / 2) > TOL then
					bad(string.format("%s's bottom is at model y %.3f, not 0: the pivot is on the paws", name, c.Position.Y - p.Size.Y / 2))
				end
			end
		end
	end
	if #feet == 4 then
		local mid = footCentre / 4
		if math.abs(mid.X) > TOL or math.abs(mid.Z) > TOL then
			bad(string.format("the four paws' middle is at model (%.3f, %.3f), not (0, 0)", mid.X, mid.Z))
		end
	end
	local nAtt, nPart, other = 0, 0, {}
	for _, d in m:GetDescendants() do
		if d:IsA("Attachment") then
			nAtt += 1
		elseif d:IsA("BasePart") then
			nPart += 1
		else
			table.insert(other, d.ClassName .. " " .. d.Name)
		end
	end
	if nAtt ~= #ATTACHMENTS or nPart ~= #PART_ORDER or #other > 0 then
		bad(string.format("%d attachments and %d parts, expected %d and %d; other descendants: %s", nAtt, nPart, #ATTACHMENTS, #PART_ORDER, table.concat(other, ", ")))
	end
	for _, a in ATTACHMENTS do
		local host = m:FindFirstChild(a.part)
		local att = if host then host:FindFirstChild(a.name) else nil
		local want = SEAT * CFrame.new(a.at)
		if att == nil or not att:IsA("Attachment") then
			bad(a.part .. "." .. a.name .. " is missing")
		else
			local w = (att :: Attachment).WorldCFrame
			local own = (att :: Attachment).CFrame
			if (w.Position - want.Position).Magnitude > TOL or w.LookVector:Dot(want.LookVector) < 0.99999 or w.UpVector:Dot(want.UpVector) < 0.99999 then
				bad(string.format("%s.%s is at %s, the contract's point is %s", a.part, a.name, tostring(pivot:PointToObjectSpace(w.Position)), tostring(a.at)))
			end
			if (own.RightVector - V3(1, 0, 0)).Magnitude > 1e-4 or (own.UpVector - V3(0, 1, 0)).Magnitude > 1e-4 then
				bad(a.part .. "." .. a.name .. " has a turn of its own")
			end
		end
	end
	if tagsUnder(m) > 0 or next(m:GetAttributes()) ~= nil then
		bad("the template carries a tag or an attribute (FairFolk asserts none on Assets.People)")
	end
	return problems
end
local function templateBuild(): string
	local t0 = os.clock()
	assert(peopleFolder():FindFirstChild(CAT) == nil, "ReplicatedStorage.Assets.People.Marmalade already exists")
	assert(inSlot(NEW) == nil, "the template is already staged")
	local model = decode()
	local rp = rigProblems(model)
	assert(#rp == 0, "the model file's rig is not the contract's: " .. table.concat(rp, "; "))
	local temp = mkTemp()
	local ok, err = pcall(function()
		local m = Instance.new("Model")
		m.Name = CAT
		local made: { [string]: BasePart } = {}
		for _, name in PART_ORDER do
			local np = buildUnion(model, partSpec(model, name), SEAT, temp, name .. "__new", SCALE)
			np.Name = name
			np.Anchored, np.CanCollide, np.CanQuery, np.CanTouch, np.CastShadow = true, false, false, false, true
			np.Material = MATERIAL
			np.Parent = m
			made[name] = np
		end
		for _, a in ATTACHMENTS do
			local host = made[a.part]
			local att = Instance.new("Attachment")
			att.Name = a.name
			-- the point in the part's own space, no rotation: no turn of its own
			att.CFrame = CFrame.new(host.CFrame:PointToObjectSpace((SEAT * CFrame.new(a.at)).Position))
			att.Parent = host
		end
		m.PrimaryPart = made.Body
		made.Body.PivotOffset = made.Body.CFrame:ToObjectSpace(SEAT) -- his pivot is the middle of the paws on the floor, not Body's centre
		local problems = verifyTemplate(m)
		assert(#problems == 0, "the built template fails its own check: " .. table.concat(problems, "; "))
		m.Parent = slot(NEW, true)
	end)
	temp:Destroy()
	if not ok then
		local s = inSlot(NEW)
		if s then
			s:Destroy()
		end
		pruneStage()
		error("build of the template failed: " .. tostring(err), 0)
	end
	return string.format("the template built in %.1f s and staged at ServerStorage.%s.%s.%s (8 unions, 7 attachments)", os.clock() - t0, STAGE, NEW, CAT)
end

-- ------------------------------------------------------------------------------------------------ marks
local function marksNow(): { Attachment }
	local t: { Attachment } = {}
	for _, inst in CS:GetTagged(TAG) do
		if inst:IsA("Attachment") then
			table.insert(t, inst)
		end
	end
	return t
end
local function createMarks()
	local seen: { [string]: boolean } = {}
	for _, row in MARKS do
		local id, x, y, z, yaw = row[1], row[2], row[3], row[4], row[5]
		assert(not seen[id], "duplicate MarkId " .. id)
		seen[id] = true
		local hit = floorRay(x, z)
		assert(hit and math.abs(hit.Position.Y - y) < 0.005, string.format("the floor ray under %s hits y %s, the mark's y is %.2f", id, if hit then string.format("%.4f", hit.Position.Y) else "nothing", y))
		assert(table.find(floorSet(x, y, z), hit.Instance :: any), string.format("the floor ray under %s hits %s, not WestYard, GreenFloor or the Counter at the mark's y", id, hit.Instance:GetFullName()))
		local att = Instance.new("Attachment")
		att.Name = id
		att.Parent = hit.Instance
		att.WorldCFrame = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)
		att:SetAttribute("MarkId", id)
		CS:AddTag(att, TAG)
	end
end
local function verifyMarks(): { string }
	local problems: { string } = {}
	local function bad(s: string)
		table.insert(problems, s)
	end
	local want: { [string]: { any } } = {}
	for _, row in MARKS do
		want[row[1]] = row
	end
	local list = marksNow()
	if #list ~= #MARKS then
		bad(string.format("%d CatMark attachments, expected %d", #list, #MARKS))
	end
	local seen: { [string]: boolean } = {}
	for _, att in list do
		local id = att:GetAttribute("MarkId")
		local row = if type(id) == "string" then want[id] else nil
		if row == nil then
			bad(att:GetFullName() .. " carries MarkId " .. tostring(id) .. ", which is not in the table")
		else
			if seen[id] then
				bad("MarkId " .. id .. " is on two attachments")
			end
			seen[id] = true
			local w = att.WorldCFrame
			local yaw = math.deg(math.atan2(-w.LookVector.X, -w.LookVector.Z))
			local dyaw = math.abs(((yaw - row[5] + 540) % 360) - 180)
			if (w.Position - V3(row[2], row[3], row[4])).Magnitude > 0.001 or dyaw > 0.06 then
				bad(string.format("%s is at %s yaw %.2f, the table says (%.2f, %.2f, %.2f) yaw %s", id, tostring(w.Position), yaw, row[2], row[3], row[4], tostring(row[5])))
			end
			if att.Name ~= id then
				bad(string.format("%s is named %s", id, att.Name))
			end
			if math.abs(w.UpVector.Y - 1) > 1e-4 then
				bad(id .. " is not level")
			end
			local hit = floorRay(row[2], row[4])
			if hit == nil or math.abs(hit.Position.Y - row[3]) > 0.005 then
				bad(string.format("%s: the floor ray hits y %s, the mark's y is %.2f", id, if hit then string.format("%.4f", hit.Position.Y) else "nothing", row[3]))
			elseif att.Parent ~= hit.Instance and not table.find(floorSet(row[2], row[3], row[4]), att.Parent :: any) then
				bad(string.format("%s is under %s, its floor is %s", id, att.Parent and att.Parent:GetFullName() or "nothing", hit.Instance:GetFullName()))
			end
			if att.Parent == nil or not att.Parent:IsA("BasePart") then
				bad(id .. " is not under a part")
			end
			if #CS:GetTags(att) ~= 1 then
				bad(id .. " carries " .. #CS:GetTags(att) .. " tags, expected 1")
			end
		end
	end
	for id in want do
		if not seen[id] then
			bad("no attachment for " .. id)
		end
	end
	return problems
end

-- ------------------------------------------------------------------------------------------------ Host marks (buglist #109)
local function hostPart(row: any): BasePart
	local p = resolve(row.path)
	assert(p and p:IsA("BasePart"), "no " .. row.path)
	return p :: BasePart
end
-- "original" (all seven at centre y 1.10), "lowered" (all seven at 0.90) or "bad" with what differs
local function hostState(): (string, string)
	local atOld, atNew, why = 0, 0, {}
	for _, row in HOST_MARKS do
		local p = resolve(row.path)
		if p == nil or not p:IsA("BasePart") then
			table.insert(why, row.path .. " is missing")
		else
			local part = p :: BasePart
			if math.abs(part.Position.X - row.x) > 0.001 or math.abs(part.Position.Z - row.z) > 0.001 then
				table.insert(why, string.format("%s is at x %.3f z %.3f, not (%.1f, %.1f)", row.path, part.Position.X, part.Position.Z, row.x, row.z))
			end
			if (part.Size - HOST_SIZE).Magnitude > 1e-4 then
				table.insert(why, row.path .. " is " .. tostring(part.Size))
			end
			if math.abs(part.Position.Y - HOST_Y_OLD) < 0.001 then
				atOld += 1
			elseif math.abs(part.Position.Y - HOST_Y_NEW) < 0.001 then
				atNew += 1
			else
				table.insert(why, string.format("%s is at y %.4f", row.path, part.Position.Y))
			end
		end
	end
	if #why > 0 then
		return "bad", table.concat(why, "; ")
	elseif atOld == #HOST_MARKS then
		return "original", ""
	elseif atNew == #HOST_MARKS then
		return "lowered", ""
	end
	return "bad", string.format("%d marks at y 1.10 and %d at y 0.90", atOld, atNew)
end
local function setHostY(y: number)
	for _, row in HOST_MARKS do
		local p = hostPart(row)
		local look = p.CFrame.LookVector
		p.Position = V3(p.Position.X, y, p.Position.Z)
		assert((p.CFrame.LookVector - look).Magnitude < 1e-6, row.path .. " turned when it moved")
	end
end
local function verifyHostMarks(): { string }
	local problems: { string } = {}
	local state, why = hostState()
	if state ~= "lowered" then
		table.insert(problems, "the Host marks are " .. state .. " " .. why)
	end
	for _, row in HOST_MARKS do
		local p = resolve(row.path)
		if p and p:IsA("BasePart") then
			local part = p :: BasePart
			local top = part.Position.Y + part.Size.Y / 2
			if math.abs(top - 1.0) > 0.001 then
				table.insert(problems, string.format("%s's top is at y %.4f, the floor's is 1.0000", row.path, top))
			end
			if not (part.Transparency == 1 and not part.CanCollide and not part.CanQuery and not part.CanTouch and part.Anchored) then
				table.insert(problems, row.path .. " is no longer an invisible, anchored, non-colliding mark")
			end
			local hit = floorRay(part.Position.X, part.Position.Z)
			if hit == nil or math.abs(hit.Position.Y - top) > 0.005 then
				table.insert(problems, string.format("%s: the floor under it is at y %s, its top at %.4f", row.path, if hit then string.format("%.4f", hit.Position.Y) else "nothing", top))
			end
		end
	end
	return problems
end

-- ------------------------------------------------------------------------------------------------ the cat that is parked
local function verifyOldCat(cat: Instance): { string }
	local problems: { string } = {}
	local function bad(s: string)
		table.insert(problems, s)
	end
	if not cat:IsA("Model") then
		return { "the cat is a " .. cat.ClassName }
	end
	local m = cat :: Model
	if m.PrimaryPart == nil or m.PrimaryPart.Name ~= "Body" then
		bad("Marmalade's PrimaryPart is not Body")
	end
	for _, name in { "Body", "Head", "Tail" } do
		local p = m:FindFirstChild(name)
		if p == nil or not p:IsA("UnionOperation") then
			bad(name .. " is missing or not a union")
		end
	end
	local head, tail = m:FindFirstChild("Head"), m:FindFirstChild("Tail")
	if head == nil or head:FindFirstChild("NeckPivot") == nil or tail == nil or tail:FindFirstChild("TailPivot") == nil then
		bad("NeckPivot or TailPivot is missing")
	end
	if #m:GetDescendants() ~= 5 or partsIn(m) ~= 3 or tagsUnder(m) > 0 then
		bad(string.format("%d descendants, %d parts and %d tags, expected 5, 3 and 0", #m:GetDescendants(), partsIn(m), tagsUnder(m)))
	end
	return problems
end

-- ==== PART 2 ====
-- ------------------------------------------------------------------------------------------------ state, swap, verify
local function templateState(): (string, string)
	local applied = peopleFolder():FindFirstChild(CAT)
	local staged = inSlot(NEW)
	if applied and staged then
		return "bad", "Marmalade is both at Assets.People and staged"
	elseif applied then
		return "applied", ""
	elseif staged then
		return "staged", ""
	end
	return "absent", ""
end
local function marksState(): (string, string)
	local n = #marksNow()
	if n == 0 then
		return "absent", ""
	elseif n == #MARKS then
		return "applied", ""
	end
	return "bad", n .. " CatMark attachments"
end
local function catState(): (string, string)
	local home = seedStall():FindFirstChild(CAT)
	local parked = inSlot(OLD)
	if home and parked then
		return "bad", "a Marmalade stands at the stall and another is parked"
	elseif home then
		return "home", ""
	elseif parked then
		return "parked", ""
	end
	return "bad", "no Marmalade at the stall or in the stage"
end
local function allApplied(): boolean
	return (templateState()) == "applied" and (marksState()) == "applied" and (hostState()) == "lowered"
end
-- the whole block in: the staged template to Assets.People, the 21 marks, the seven Host marks lowered; nothing yields; a failure undoes what was done
local function swapIn()
	local did = { template = false, marks = false, host = false }
	local ok, err = pcall(function()
		local m = assert(inSlot(NEW), "the template is not staged")
		m.Parent = peopleFolder()
		did.template = true
		createMarks()
		did.marks = true
		setHostY(HOST_Y_NEW)
		did.host = true
	end)
	if not ok then
		if did.host then
			setHostY(HOST_Y_OLD)
		end
		for _, att in marksNow() do
			att:Destroy()
		end
		if did.template then
			(peopleFolder():FindFirstChild(CAT) :: Instance).Parent = slot(NEW, true)
		end
		pruneStage()
		error(string.format("the swap failed and was rolled back: %s", tostring(err)), 0)
	end
	pruneStage()
end
-- the block out: the Host marks raised, the marks destroyed, the template back to its stage (exact: the same instance returns)
local function swapOut()
	local m = assert(peopleFolder():FindFirstChild(CAT), "no template at Assets.People")
	assert(#marksNow() == #MARKS, "the marks are not the 21 this install made")
	assert((hostState()) == "lowered", "the Host marks are not lowered")
	setHostY(HOST_Y_OLD)
	for _, att in marksNow() do
		att:Destroy()
	end
	m.Parent = slot(NEW, true)
	pruneStage()
end
local function verifyAll(): { string }
	local problems: { string } = {}
	local t = peopleFolder():FindFirstChild(CAT)
	if t == nil then
		table.insert(problems, "Template: no Marmalade at Assets.People")
	else
		for _, p in verifyTemplate(t) do
			table.insert(problems, "Template: " .. p)
		end
	end
	for _, p in verifyMarks() do
		table.insert(problems, "Marks: " .. p)
	end
	for _, p in verifyHostMarks() do
		table.insert(problems, "HostMarks: " .. p)
	end
	local cat, parked = seedStall():FindFirstChild(CAT), inSlot(OLD)
	local which = cat or parked
	if which == nil then
		table.insert(problems, "Cat: neither at the stall nor parked")
	else
		for _, p in verifyOldCat(which) do
			table.insert(problems, "Cat: " .. p)
		end
		if cat and parked then
			table.insert(problems, "Cat: two Marmalades (one at the stall, one parked)")
		end
		if parked and parked:GetAttribute(HOME_ATTR) ~= "Map/Hub/SeedStall" then
			table.insert(problems, "Cat: the parked cat's home is " .. tostring(parked:GetAttribute(HOME_ATTR)))
		end
		if cat and cat:GetAttribute(HOME_ATTR) ~= nil then
			table.insert(problems, "Cat: the cat at the stall carries a home record")
		end
	end
	return problems
end
local function build(): { string }
	local out: { string } = {}
	local ts, tw = templateState()
	local ms, mw = marksState()
	local hs, hw = hostState()
	assert(ts ~= "bad" and ms ~= "bad" and hs ~= "bad", string.format("a unit is bad: template %s %s, marks %s %s, Host marks %s %s", ts, tw, ms, mw, hs, hw))
	if ts == "applied" and ms == "applied" and hs == "lowered" then
		table.insert(out, "the template, the marks and the Host marks are already applied")
		return out
	end
	assert(ms == "absent" and hs == "original" and (ts == "absent" or ts == "staged"), string.format("build wants the place as it was (template absent or staged, marks absent, Host marks original); it is template %s, marks %s, Host marks %s", ts, ms, hs))
	if ts == "absent" then
		table.insert(out, templateBuild())
	end
	local t0 = os.clock()
	swapIn()
	task.wait(SETTLE_SECONDS)
	local problems = verifyAll()
	if #problems > 0 then
		swapOut()
		error(string.format("the block failed the check and was swapped back (template staged, marks gone, Host marks 1.10): %s", table.concat(problems, "; ")), 0)
	end
	table.insert(out, string.format("applied in one block in %.1f s: Assets.People.Marmalade, %d CatMarks, %d Host marks at y %.2f; verify clean", os.clock() - t0, #MARKS, #HOST_MARKS, HOST_Y_NEW))
	return out
end
local function undo(): string
	assert(allApplied(), "undo wants the template, the marks and the Host marks applied")
	assert((catState()) == "home", "unpark the old cat first: an undo never leaves the stall without a cat")
	swapOut()
	return string.format("undone in one block: the template is back at ServerStorage.%s.%s.%s, the %d marks are gone, the Host marks are at y %.2f", STAGE, NEW, CAT, #MARKS, HOST_Y_OLD)
end
-- The block in again from the stage, after an undo: the staged template, the marks from the table, the Host marks lowered. Nothing yields (no settle: the next verify, after a yield, is the settled one), so a round
-- trip unpark > undo > compare > redo > park can run in ONE call and no Alt+P can see the middle; a failure swaps the block back.
local function redo(): string
	local ts, tw = templateState()
	local ms = marksState()
	local hs = hostState()
	assert(ts == "staged" and ms == "absent" and hs == "original", string.format("redo wants the undone state (template staged, marks absent, Host marks at 1.10); it is template %s %s, marks %s, Host marks %s", ts, tw, ms, hs))
	local t0 = os.clock()
	swapIn()
	local problems = verifyAll()
	if #problems > 0 then
		swapOut()
		error(string.format("the block failed the check and was swapped back: %s", table.concat(problems, "; ")), 0)
	end
	return string.format("re-applied in one block in %.3f s (no settle: verify again after a yield): Assets.People.Marmalade, %d CatMarks, %d Host marks at y %.2f; verify clean", os.clock() - t0, #MARKS, #HOST_MARKS, HOST_Y_NEW)
end
-- Report 209b: brings the marks the world holds to the table (position and yaw), each Attachment moved in place under the part its floor ray hits, in ONE non-yielding block; a mark that already stands there is left alone,
-- and a failure (a floor ray that misses, a check that fails) puts every moved mark back. The snapshots before and after are the caller's (MODE "snapshot" in the same call).
local function reseat(): string
	assert((marksState()) == "applied", "reseat wants the 21 marks applied")
	local byId: { [string]: Attachment } = {}
	for _, att in marksNow() do
		byId[tostring(att:GetAttribute("MarkId"))] = att
	end
	local moved: { { any } } = {}
	local lines: { string } = {}
	local ok, err = pcall(function()
		for _, row in MARKS do
			local id, x, y, z, yaw = row[1], row[2], row[3], row[4], row[5]
			local att = assert(byId[id], "no CatMark " .. id)
			local want = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)
			local have = att.WorldCFrame
			local haveYaw = math.deg(math.atan2(-have.LookVector.X, -have.LookVector.Z))
			local dyaw = math.abs(((haveYaw - yaw + 540) % 360) - 180)
			if (have.Position - want.Position).Magnitude > 0.0005 or dyaw > 0.01 then
				local hit = floorRay(x, z)
				assert(hit and math.abs(hit.Position.Y - y) < 0.005, string.format("the floor ray under %s hits y %s, the mark's y is %.2f", id, if hit then string.format("%.4f", hit.Position.Y) else "nothing", y))
				local set = floorSet(x, y, z)
				assert(table.find(set, hit.Instance :: any), string.format("the floor ray under %s hits %s, not WestYard, GreenFloor or the Counter at the mark's y", id, hit.Instance:GetFullName()))
				local was = att.Parent
				table.insert(moved, { att, was, have })
				local note = ""
				if not table.find(set, was :: any) then
					att.Parent = hit.Instance
					note = ", now under " .. hit.Instance.Name
				end
				att.WorldCFrame = want
				table.insert(lines, string.format("%s (%.2f, %.2f, %.2f) yaw %.1f -> (%.2f, %.2f, %.2f) yaw %.1f%s", id, have.X, have.Y, have.Z, haveYaw, x, y, z, yaw, note))
			end
		end
		local problems = verifyMarks()
		assert(#problems == 0, "the reseated marks fail their check: " .. table.concat(problems, "; "))
	end)
	if not ok then
		for i = #moved, 1, -1 do
			local item = moved[i]
			item[1].Parent = item[2]
			item[1].WorldCFrame = item[3]
		end
		error("reseat failed and every moved mark was put back: " .. tostring(err), 0)
	end
	return if #lines == 0 then "reseat: every mark already stands where the table says" else "reseated in one block: " .. table.concat(lines, "; ")
end
local function park(): string
	assert(allApplied(), "park wants the replacement applied first: build")
	local problems = verifyAll()
	assert(#problems == 0, "park wants a clean verify: " .. table.concat(problems, "; "))
	local home = seedStall()
	local cat = assert(home:FindFirstChild(CAT), "no Marmalade stands at the SeedStall")
	assert(inSlot(OLD) == nil, "a Marmalade is already parked")
	local hubBefore = partsIn(resolve("Map/Hub") :: Instance)
	cat:SetAttribute(HOME_ATTR, "Map/Hub/SeedStall")
	cat.Parent = slot(OLD, true)
	pruneStage()
	local hubAfter = partsIn(resolve("Map/Hub") :: Instance)
	return string.format("parked whole at ServerStorage.%s.%s.%s (home Map/Hub/SeedStall recorded in %s); Hub BaseParts %d -> %d", STAGE, OLD, CAT, HOME_ATTR, hubBefore, hubAfter)
end
local function unpark(): string
	local parked = assert(inSlot(OLD), "no Marmalade is parked")
	local home = resolve(tostring(parked:GetAttribute(HOME_ATTR)))
	assert(home and home == seedStall(), "the parked cat's home record is " .. tostring(parked:GetAttribute(HOME_ATTR)))
	assert(seedStall():FindFirstChild(CAT) == nil, "a Marmalade already stands at the stall")
	local hubBefore = partsIn(resolve("Map/Hub") :: Instance)
	parked:SetAttribute(HOME_ATTR, nil)
	parked.Parent = home
	pruneStage()
	return string.format("unparked: the same instance is home at Map/Hub/SeedStall; Hub BaseParts %d -> %d", hubBefore, partsIn(resolve("Map/Hub") :: Instance))
end

-- ------------------------------------------------------------------------------------------------ digests of the units, status
local function unitDigest(unit: string): string
	if unit == "Template" then
		local m = peopleFolder():FindFirstChild(CAT)
		if m == nil then
			return "absent"
		end
		local h, n = digestOf(m)
		return string.format("model %d/%d", h, n)
	elseif unit == "Marks" then
		local list = marksNow()
		if #list == 0 then
			return "absent"
		end
		local entries: { string } = {}
		for _, att in list do
			local h = digestOf(att)
			table.insert(entries, (if att.Parent then rel(att.Parent, workspace) else "nil") .. "|" .. att.Name .. "|" .. h)
		end
		table.sort(entries)
		return string.format("%d marks %d", #list, djb2(table.concat(entries, "\n")))
	elseif unit == "HostMarks" then
		local entries: { string } = {}
		for _, row in HOST_MARKS do
			local p = resolve(row.path)
			if p then
				table.insert(entries, row.path .. "|" .. digestOf(p))
			end
		end
		table.sort(entries)
		return string.format("%d marks %d", #entries, djb2(table.concat(entries, "\n")))
	end
	local home = seedStall():FindFirstChild(CAT)
	if home then
		local h, n = digestOf(home, HOME_ATTR)
		return string.format("home %d/%d", h, n)
	end
	local parked = inSlot(OLD)
	if parked then
		local h, n = digestOf(parked, HOME_ATTR)
		return string.format("parked %d/%d", h, n)
	end
	return "absent"
end
local function chosen(only: { string }?): { string }
	local list: { string } = {}
	for _, unit in UNITS do
		if only == nil or table.find(only, unit) then
			table.insert(list, unit)
		end
	end
	if only then
		for _, unit in only do
			assert(table.find(UNITS, unit), "unknown unit " .. tostring(unit) .. ": " .. table.concat(UNITS, ", "))
		end
	end
	return list
end
local function snapshotUnits(label: string, list: { string }): string
	local snaps = (_G :: any).D414Snaps or {}
	local row: { [string]: string } = snaps[label] or {}
	local lines: { string } = {}
	for _, unit in list do
		row[unit] = unitDigest(unit)
		table.insert(lines, string.format("%-10s %s", unit, row[unit]))
	end
	snaps[label] = row
	;(_G :: any).D414Snaps = snaps
	return table.concat(lines, "\n")
end
local function compareUnits(label: string, list: { string }): string
	local snaps = (_G :: any).D414Snaps
	local row = assert(snaps and snaps[label], "no snapshot " .. label)
	local lines, differ = {}, 0
	for _, unit in list do
		local now = unitDigest(unit)
		local same = now == row[unit]
		if not same then
			differ += 1
		end
		table.insert(lines, string.format("%-10s %s %s", unit, if same then "EQUAL" else "DIFFERS", if same then now else (now .. " | was " .. tostring(row[unit]))))
	end
	table.insert(lines, if differ == 0 then "all equal to snapshot " .. label else differ .. " differ from snapshot " .. label)
	return table.concat(lines, "\n")
end
local function status(): string
	local out: { string } = {}
	local ss = SS:FindFirstChild(STAGE)
	table.insert(out, string.format("D414 cat install | stage %s | DevPlayLock %s", if ss then "present" else "empty", tostring(SS:GetAttribute("DevPlayLock"))))
	if workspace:FindFirstChild(TEMP) then
		table.insert(out, "WARNING: workspace." .. TEMP .. " holds " .. #(workspace[TEMP] :: Instance):GetDescendants() .. " instance(s), the scratch of a run that did not finish: destroy it before a publish")
	end
	local ts, tw = templateState()
	local t = peopleFolder():FindFirstChild(CAT) or inSlot(NEW)
	local unions, attachments = 0, 0
	if t then
		for _, d in t:GetDescendants() do
			if d:IsA("UnionOperation") then
				unions += 1
			elseif d:IsA("Attachment") then
				attachments += 1
			end
		end
	end
	table.insert(out, string.format("%-10s %-9s %s%s", "Template", string.upper(ts), if t then string.format("%d BaseParts (%d unions), %d attachments, at %s", partsIn(t), unions, attachments, t:GetFullName()) else "none", if tw ~= "" then " | " .. tw else ""))
	local ms, mw = marksState()
	table.insert(out, string.format("%-10s %-9s %d CatMark attachments%s", "Marks", string.upper(ms), #marksNow(), if mw ~= "" then " | " .. mw else ""))
	local hs, hw = hostState()
	table.insert(out, string.format("%-10s %-9s %d marks%s", "HostMarks", string.upper(hs), #HOST_MARKS, if hw ~= "" then " | " .. hw else ""))
	local cs, cw = catState()
	table.insert(out, string.format("%-10s %-9s %s%s", "Cat", string.upper(cs), if cs == "home" then "Map/Hub/SeedStall/Marmalade, 3 parts" elseif cs == "parked" then "ServerStorage." .. STAGE .. "." .. OLD .. "." .. CAT .. " (home " .. tostring((inSlot(OLD) :: Instance):GetAttribute(HOME_ATTR)) .. ")" else "none", if cw ~= "" then " | " .. cw else ""))
	local tagged = 0
	for _, d in SS:GetDescendants() do
		if #CS:GetTags(d) > 0 then
			tagged += 1
		end
	end
	local staged = {}
	if ss then
		for _, d in ss:GetDescendants() do
			table.insert(staged, rel(d, ss))
		end
	end
	table.insert(out, string.format("BaseParts: Map %d, Hub %d; CatMark tagged %d; tagged instances under ServerStorage %d (must be 0); D414Stage: %s", partsIn(workspace.Map), partsIn(workspace.Map.Hub), #CS:GetTagged(TAG), tagged, if #staged > 0 then table.concat(staged, ", ") else "empty"))
	return table.concat(out, "\n")
end
-- the model's canon text rebuilt from the pasted block through decode (tools/d414-pack-cat.mjs prints the same hash from the model file): voxelSize, origin, the palette sorted by key, then each part as name|offset|boxes
local function canonHash(): number
	local m = decode()
	local keys: { string } = {}
	for k in m.palette do
		table.insert(keys, k)
	end
	table.sort(keys)
	local pal: { string } = {}
	for _, k in keys do
		table.insert(pal, k .. ":" .. m.palette[k])
	end
	local parts: { string } = {}
	for _, p in m.parts do
		local bs: { string } = {}
		for _, b in p.boxes do
			table.insert(bs, table.concat(b, ","))
		end
		table.insert(parts, p.name .. "|" .. table.concat(p.offset, ",") .. "|" .. table.concat(bs, ";"))
	end
	return djb2(string.format("%s|%s|%s\n%s", tostring(m.voxelSize), table.concat(m.origin, ","), table.concat(pal, ","), table.concat(parts, "\n")))
end
local function guard(mode: string)
	assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
	assert(not RunService:IsRunning(), "Studio is running: this install is Edit-only")
	if mode ~= "status" and mode ~= "models" and mode ~= "verify" and mode ~= "snapshot" and mode ~= "compare" then
		local lock = SS:GetAttribute("DevPlayLock")
		assert(lock == nil or (type(lock) == "string" and string.sub(lock, 1, 13) == "world-builder"), "DevPlayLock is held: " .. tostring(lock))
	end
end
local function run(mode: string, only: { string }?, label: string?): string
	guard(mode)
	local out: { string } = {}
	if mode == "status" then
		return status()
	elseif mode == "models" then
		return string.format("Marmalade_Walk block: %d chars, textDjb2 %d, canonDjb2 %d", #CAT_MODEL, djb2(CAT_MODEL), canonHash())
	elseif mode == "snapshot" then
		return snapshotUnits(assert(label, "MODE snapshot needs LABEL"), chosen(only))
	elseif mode == "compare" then
		return compareUnits(assert(label, "MODE compare needs LABEL"), chosen(only))
	elseif mode == "build" then
		out = build()
	elseif mode == "undo" then
		table.insert(out, undo())
	elseif mode == "redo" then
		table.insert(out, redo())
	elseif mode == "reseat" then
		table.insert(out, reseat())
	elseif mode == "park" then
		table.insert(out, park())
	elseif mode == "unpark" then
		table.insert(out, unpark())
	elseif mode == "verify" then
		local problems = verifyAll()
		table.insert(out, if #problems == 0 then "verify clean: template, marks, Host marks and the cat" else #problems .. " problem(s): " .. table.concat(problems, "; "))
	else
		error("MODE must be status, models, build, undo, redo, reseat, park, unpark, verify, snapshot or compare")
	end
	table.insert(out, status())
	return table.concat(out, "\n")
end
local D414Install: { [string]: any } = {}
D414Install.run = run
D414Install.status = status
D414Install.verify = verifyAll
D414Install.digest = digestOf
D414Install.unitDigest = unitDigest
D414Install.snapshot = function(label: string, only: { string }?): string
	return snapshotUnits(label, chosen(only))
end
D414Install.compare = function(label: string, only: { string }?): string
	return compareUnits(label, chosen(only))
end
;(_G :: any).D414Install = D414Install
return run(MODE, ONLY, LABEL)
