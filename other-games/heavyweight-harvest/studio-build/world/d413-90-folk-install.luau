assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d413-90-folk-install.luau (world-builder, giant-pumpkin v2 Drop 4.1.3 "The fair's people", reports 199 and 204; Edit via execute_luau; needs world/d413-22-folk-models.luau)
-- The staged, reversible swap of the fair's whole cast for its frame A voxel rigs (GM decisions 44 and 49: "A, tag, alive, bun, keep all"), and Marmalade's seat (decision 45). The cast is twelve UNITS:
--   ten rigs   Hub.People (kind "hub": Host Hattie, Keeper Pip, Fairgoer1 Fern, Fairgoer2 Theo, Fairgoer3 Mabel, Fairgoer4 the Records Board regular) and
--              ReplicatedStorage.Assets.People (kind "template": Rosie, Bert, FolkParent, FolkChild at 0.8), each with its costume hat
--   StallBody  the SeedStall's union minus Drop 1's counter goods at the +Z end (one SubtractAsync, 0 parts), the original parked
--   Marmalade  the fair cat at SeedStall, a model of three unions (README "Marmalade in Studio")
-- One unit is built complete OFF the Map and staged at ServerStorage.D413Stage.New.<Unit>; the Map is not touched until APPLY, which swaps every chosen unit in ONE non-yielding block (an early Alt+P, or a
-- crash, never shows half a cast), then waits SETTLE_SECONDS (a union's CollisionFidelity and a Humanoid's re-fit land after a yield) and verifies every unit against the parked original; a failure swaps the
-- whole block back. The originals are parked WHOLE at ServerStorage.D413Stage.Superseded.<Unit> (the same instances; UNDO brings them home, exact: D413Install.snapshot / compare prove it by digest).
--   RIG BUILD  a Clone of today's rig, built on a nil-parented copy (a Humanoid alive in the Workspace re-seats new parts onto the old parts' centres and re-fits them within a quarter second: so the clone's
--              Humanoid has AutomaticScalingEnabled false and BodyTypeScale and BodyProportionScale 0, and every constraint is disabled during the surgery). Each of the 15 R15 MeshParts becomes a UnionOperation of
--              the same name built from the model's boxes (rig space: +X the rig's right, -Z its front, y 0 at the soles, placed on the HumanoidRootPart's frame and scaled by the unit's scale), flags copied
--              (Anchored, CanCollide, CanQuery, CanTouch, Massless, CastShadow, CollisionGroup, RootPriority), every Attachment and constraint MOVED to its new part with its WorldCFrame kept, the NoCollisionConstraints
--              re-pointed, the face Decal, FaceControls and WrapTargets left behind (the face is painted on the head), the head's Hat and Hair attachments lifted to the new head top and its face attachments
--              re-seated, the everyday cap's Handle rebuilt from the model's Hat part (a rig with no cap, Fairgoer4, has none), the accessories the model carries in its body left behind (Apron, BowTie, Scarf: `drop`),
--              and a new costume hat built from the Halloween model's Hat part: a hub rig's goes to ServerStorage.SeasonParked (ParkedFrom and ShowWhen of the old one; no constraint: the engine welds it to
--              Head.HatAttachment when SeasonService wears it), a template's stays beside the template (<Name>CostumeHat) with its AccessoryRigidConstraint, HatAttachment and a HeadOffset attribute (the Handle's CFrame
--              in the NEW head's space, which FairFolk's putOn uses). Every name the scripts read stays; the model's joints are checked against today's rig before anything is built (JOINT_TOL).
-- Modes: "status" | "models" | "build" (stage only) | "apply" (build what is absent, then swap) | "undo" | "rebuild" (undo what is applied, drop the staged copy, build again from the registry, apply: one call)
--        | "verify" | "hats" (the six Hub rigs' costume Handles non-colliding) | "dress" (STATE preopen | open | halloween | after: the rule d4-90's dress applies)
--        | "snapshot" and "compare" (LABEL: the digest of each chosen unit's home instances, kept in _G.D413Snaps and read again; rebuild with a LABEL keeps the digests of the originals it just brought home)
-- ONLY = { "Fairgoer2" } names the units a run touches (nil: all twelve). The install needs the preopen dressing (caps at home, costume hats parked); Edit only (it refuses to run while Studio runs).
-- Loaded as two chunks in Studio when pasted (tools/d413-split-engine.mjs cuts this file at the -- ==== PART 2 ==== line and bridges the locals through _G.D413Core); as one file it runs whole.
local MODE = "status"
local ONLY: { string }? = nil
local STATE: string? = nil
local LABEL: string? = nil
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local V3 = Vector3.new
local MODELS: { [string]: string } = (_G :: any).D413Models
assert(MODELS, "load world/d413-22-folk-models.luau first")
local STAGE, NEW, OLD, TEMP = "D413Stage", "New", "Superseded", "D413Temp"
local HOME_ATTR, TAGS_ATTR, MARK_ATTR = "D413From", "D413Tags", "D413"
local BODY = { "Head", "UpperTorso", "LowerTorso", "RightUpperArm", "RightLowerArm", "RightHand", "RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftUpperArm", "LeftLowerArm", "LeftHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" }
local JOINTS: { [string]: string } = { Head = "Neck", UpperTorso = "Waist", LowerTorso = "Root", RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow", RightHand = "RightWrist", RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee", RightFoot = "RightAnkle", LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow", LeftHand = "LeftWrist", LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee", LeftFoot = "LeftAnkle" }
local HEAD_ATTACHMENTS_TOP = { HatAttachment = true, HairAttachment = true } -- lifted to the new head top
local HEAD_ATTACHMENTS_FACE = { FaceCenterAttachment = true, FaceFrontAttachment = true } -- re-seated on the new head's face
-- one row per rig: kind (hub: Hub.People, tags FairNpc, costume parked in SeasonParked; template: Assets.People, no tag, costume beside it), the person, the everyday model, the Halloween model whose Hat part is the costume,
-- the everyday cap's Accessory (nil: none), the accessories left behind because the model carries them in its body, the template's costume hat name, the unit's scale
local RIGS: { [string]: any } = {
	Host = { kind = "hub", who = "Hattie", model = "Hattie_A", costume = "Hattie_A_Halloween", cap = "BoaterHat", drop = { "BowTie" } },
	Keeper = { kind = "hub", who = "Pip", model = "Pip_A", costume = "Pip_A_Halloween", cap = "StrawHat", drop = { "Apron" } },
	Fairgoer1 = { kind = "hub", who = "Fern", model = "Fern_A", costume = "Fern_A_Halloween", cap = "KnitHat", drop = {} },
	Fairgoer2 = { kind = "hub", who = "Theo", model = "Theo_A", costume = "Theo_A_Halloween", cap = "FlatCap", drop = {} },
	Fairgoer3 = { kind = "hub", who = "Mabel", model = "Mabel_A", costume = "Mabel_A_Halloween", cap = "Beret", drop = {} },
	Fairgoer4 = { kind = "hub", who = "the regular", model = "Board_A", costume = "Board_A_Halloween", drop = { "Scarf" } },
	Rosie = { kind = "template", who = "Rosie", model = "Rosie_A", costume = "Rosie_A_Halloween", cap = "SunHat", drop = {}, costumeName = "RosieCostumeHat" },
	Bert = { kind = "template", who = "Bert", model = "Bert_A", costume = "Bert_A_Halloween", cap = "FlatCap", drop = {}, costumeName = "BertCostumeHat" },
	FolkParent = { kind = "template", who = "the parent", model = "Parent_A", costume = "Parent_A_Halloween", cap = "Beret", drop = {}, costumeName = "FolkParentCostumeHat" },
	FolkChild = { kind = "template", who = "the child", model = "Child_A", costume = "Child_A_Halloween", cap = "KnitHat", drop = {}, costumeName = "FolkChildCostumeHat", scale = 0.8 },
}
local ORDER = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4", "Rosie", "Bert", "FolkParent", "FolkChild", "StallBody", "Marmalade" }
local KIND: { [string]: string } = { StallBody = "stall", Marmalade = "cat" }
for name in RIGS do
	KIND[name] = "rig"
end
local HAT_RIGS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" }
-- the stall: Drop 1's counter goods at the +Z end are a solid box in world x -40..-39, y 4..6, z 3..6 (a crate and three packets; read by rays); the cutter is a little larger than the box on every side that is air
-- (x -40.1..-38.5, y 3.9..6.5, z 2.9..6.1), so no coplanar face is left for the boolean to trip on
local GOODS = { x0 = -40, x1 = -39, y0 = 4, y1 = 6, z0 = 3, z1 = 6 }
local CUT_CENTRE, CUT_SIZE = V3(-39.3, 5.2, 4.5), V3(1.6, 2.6, 3.2)
-- Marmalade (README "Marmalade in Studio"): built at scale 0.8 from Marmalade.json, her model pivot the bottom centre of her footprint, set on the counter's +Z end facing the customers
local CAT = { scale = 0.8, place = CFrame.new(-39, 4, 5) * CFrame.Angles(0, math.rad(-90), 0), neck = V3(-0.1, 1.4, -0.1), tail = V3(0.9, 0.2, 0.9) }
local SPLIT_ONE_BOX = true -- a part of one box is built as two touching boxes, so it is a UnionOperation like the rest (a plain Part would take BodyColors' colour)
local TOL = 0.002
local JOINT_TOL = 0.02 -- the model's joint pivots against today's rig (measured 0.003 on every rig)
local SETTLE_SECONDS = 0.6
-- Plastic, not the voxel README's old SmoothPlastic (report 199, now rule 6 for characters): in the afternoon sun a SmoothPlastic rig whose face looks into the sun reads bleached (dark trousers pale, the painted face washed out)
local MATERIAL = Enum.Material.Plastic

-- ------------------------------------------------------------------------------------------------ helpers
local function seasonParked(): Instance
	return assert(SS:FindFirstChild("SeasonParked"), "no ServerStorage.SeasonParked")
end
local function homeOf(spec: any): Instance
	if spec.kind == "hub" then
		return workspace.Map.Hub.People
	end
	return assert(assert(RS:FindFirstChild("Assets"), "no ReplicatedStorage.Assets"):FindFirstChild("People"), "no ReplicatedStorage.Assets.People")
end
local function costumeHome(spec: any): Instance
	if spec.kind == "hub" then
		return seasonParked()
	end
	return homeOf(spec)
end
local function costumeName(spec: any): string
	return spec.costumeName or "CostumeHat"
end
local function pathOf(unit: string): string
	local spec = RIGS[unit]
	if spec and spec.kind == "template" then
		return "ReplicatedStorage/Assets/People/" .. unit
	end
	return "Map/Hub/People/" .. unit
end
local function seedStall(): Instance
	return workspace.Map.Hub.SeedStall
end
local function selfAndDesc(root: Instance): { Instance }
	local t = root:GetDescendants()
	table.insert(t, 1, root)
	return t
end
local function stripTags(root: Instance, attr: string)
	for _, inst in selfAndDesc(root) do
		local tags = CS:GetTags(inst)
		if #tags > 0 then
			inst:SetAttribute(attr, table.concat(tags, ","))
			for _, tag in tags do
				CS:RemoveTag(inst, tag)
			end
		end
	end
end
local function restoreTags(root: Instance, attr: string)
	for _, inst in selfAndDesc(root) do
		local s = inst:GetAttribute(attr)
		if s then
			for tag in string.gmatch(s :: string, "[^,]+") do
				CS:AddTag(inst, tag)
			end
			inst:SetAttribute(attr, nil)
		end
	end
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
-- ServerStorage.D413Stage.<kind>.<unit>: the folder holding the Model (or union) and the costume hat of one unit (nil when absent and not created)
local function stageUnit(kind: string, unit: string, create: boolean): Instance?
	local root = folderIn(SS, STAGE, create)
	local k = if root then folderIn(root, kind, create) else nil
	return if k then folderIn(k, unit, create) else nil
end
local function pruneStage()
	local root = SS:FindFirstChild(STAGE)
	if root == nil then
		return
	end
	for _, kind in root:GetChildren() do
		for _, unit in kind:GetChildren() do
			if #unit:GetChildren() == 0 then
				unit:Destroy()
			end
		end
		if #kind:GetChildren() == 0 then
			kind:Destroy()
		end
	end
	if #root:GetChildren() == 0 then
		root:Destroy()
	end
end
-- the costume hat of a rig: mine = the one this install built (attribute D413), else the original
local function costumeOf(unit: string, mine: boolean): Instance?
	local spec = RIGS[unit]
	for _, c in costumeHome(spec):GetChildren() do
		if c.Name == costumeName(spec) and ((c:GetAttribute(MARK_ATTR) == true) == mine) and (spec.kind ~= "hub" or c:GetAttribute("ParkedFrom") == pathOf(unit)) then
			return c
		end
	end
	return nil
end
local B36 = "0123456789abcdefghijklmnopqrstuvwxyz"
-- a registered model as the file wrote it: a part's boxes text (7 characters per box: the palette key, then x y z sx sy sz as base-36 digits) expands to the [key,x,y,z,sx,sy,sz] tables, "rig":true to the shared joint table
local function decode(name: string): any
	local text = assert(MODELS[name], "no model " .. name)
	local m = HttpService:JSONDecode(text)
	assert(m.format == "t-interactive-voxel/1", name .. " is not a t-interactive-voxel/1 model")
	for _, p in m.parts do
		local s = p.boxes
		if type(s) == "string" then
			assert(#s % 7 == 0, name .. " " .. p.name .. ": the boxes text is not a multiple of 7 characters")
			local list = {}
			for i = 1, #s, 7 do
				local b: { any } = { string.sub(s, i, i) }
				for k = 1, 6 do
					local at = string.find(B36, string.sub(s, i + k, i + k), 1, true)
					assert(at, name .. " " .. p.name .. ": a box digit is not base 36")
					b[k + 1] = at - 1
				end
				table.insert(list, b)
			end
			p.boxes = list
		end
	end
	if m.rig == true then
		m.rig = HttpService:JSONDecode(assert(MODELS.__rig, "no model __rig"))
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
local function unionsIn(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("UnionOperation") then
			n += 1
		end
	end
	return n
end
local function soleOf(model: Instance): number
	local soleY = math.huge
	for _, n in { "RightFoot", "LeftFoot" } do
		local foot = model:FindFirstChild(n) :: BasePart
		soleY = math.min(soleY, foot.Position.Y - foot.Size.Y / 2)
	end
	return soleY
end

-- ------------------------------------------------------------------------------------------------ digest (a rig or any instance: equal digests = equal instances, to the rounding of 0.001)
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
	{ "BasePart", { "Size", "CFrame", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanQuery", "CanTouch", "Massless", "CastShadow", "CollisionGroup", "Locked", "RootPriority" } },
	{ "UnionOperation", { "UsePartColor", "RenderFidelity", "CollisionFidelity" } },
	{ "MeshPart", { "MeshId", "TextureID", "RenderFidelity", "CollisionFidelity" } },
	{ "Attachment", { "CFrame" } },
	{ "Constraint", { "Enabled" } },
	{ "NoCollisionConstraint", { "Enabled" } },
	{ "AnimationConstraint", { "IsKinematic" } },
	{ "Humanoid", { "RigType", "HipHeight", "AutomaticScalingEnabled", "MaxHealth", "UseJumpPower", "DisplayDistanceType", "HealthDisplayType", "RequiresNeck", "AutoRotate", "PlatformStand", "BreakJointsOnDeath", "NameDisplayDistance" } },
	{ "Accessory", { "AccessoryType" } },
	{ "ValueBase", { "Value" } },
	{ "BodyColors", { "HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3" } },
	{ "Decal", { "Texture", "Face", "Color3", "Transparency" } },
	{ "ProximityPrompt", { "ActionText", "ObjectText", "MaxActivationDistance", "HoldDuration", "Enabled", "RequiresLineOfSight" } },
}
-- (hash, entry count) over every entry "relative path|class|tags|attributes|properties" (and, for a joint, its ends by relative path), sorted
local function digestOf(root: Instance): (number, number)
	local entries: { string } = {}
	for _, inst in selfAndDesc(root) do
		local bits: { string } = { rel(inst, root), inst.ClassName }
		local tags = CS:GetTags(inst)
		table.sort(tags)
		table.insert(bits, table.concat(tags, ","))
		local attrs: { string } = {}
		for k, v in inst:GetAttributes() do
			table.insert(attrs, k .. "=" .. enc(v))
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
		if inst:IsA("Constraint") then
			local c: any = inst
			local a0, a1 = c.Attachment0, c.Attachment1
			table.insert(bits, "ends=" .. (if a0 then rel(a0, root) else "nil") .. "|" .. (if a1 then rel(a1, root) else "nil"))
		elseif inst:IsA("NoCollisionConstraint") then
			local c: any = inst
			local p0, p1 = c.Part0, c.Part1
			table.insert(bits, "ends=" .. (if p0 then rel(p0, root) else "nil") .. "|" .. (if p1 then rel(p1, root) else "nil"))
		end
		table.insert(entries, table.concat(bits, "|"))
	end
	table.sort(entries)
	return djb2(table.concat(entries, "\n")), #entries
end
local function unitDigest(unit: string): string
	local kind = KIND[unit]
	if kind == "rig" then
		local spec = RIGS[unit]
		local m = homeOf(spec):FindFirstChild(unit)
		local c: Instance? = nil
		for _, x in costumeHome(spec):GetChildren() do
			if x.Name == costumeName(spec) and (spec.kind ~= "hub" or x:GetAttribute("ParkedFrom") == pathOf(unit)) then
				c = x
			end
		end
		local mh, mn = 0, 0
		if m then
			mh, mn = digestOf(m)
		end
		local ch, cn = 0, 0
		if c then
			ch, cn = digestOf(c)
		end
		return string.format("rig %d/%d costume %d/%d", mh, mn, ch, cn)
	elseif kind == "stall" then
		local s = seedStall():FindFirstChild("StallBody")
		local sh, sn = 0, 0
		if s then
			sh, sn = digestOf(s)
		end
		return string.format("union %d/%d", sh, sn)
	end
	local m = seedStall():FindFirstChild("Marmalade")
	if m == nil then
		return "absent"
	end
	local h, n = digestOf(m)
	return string.format("model %d/%d", h, n)
end

-- ------------------------------------------------------------------------------------------------ geometry
-- the rig-space box of a part's boxes: min and max corners in studs (scaled)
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
-- a part's boxes as one UnionOperation named name, at pivot (rig space -> world), in parent (inside the Workspace)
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
local function copyFlags(old: BasePart, new: BasePart)
	new.Anchored = old.Anchored
	new.CanCollide = old.CanCollide
	new.CanQuery = old.CanQuery
	new.CanTouch = old.CanTouch
	new.Massless = old.Massless
	new.CastShadow = old.CastShadow
	new.Locked = old.Locked
	new.CollisionGroup = old.CollisionGroup
	new.RootPriority = old.RootPriority
	new.Transparency = 0
	new.Reflectance = 0
	new.Material = MATERIAL
end
local function isConstraint(i: Instance): boolean
	return i:IsA("Constraint") or i:IsA("NoCollisionConstraint") or i:IsA("WeldConstraint")
end
-- every Attachment and constraint of old moves to new (the same instances, so every reference to them stays); an Attachment keeps its world frame. The attachment is unparented, given
-- its frame in the NEW part's space and only then parented: a live joint re-seats its part at once, so parenting it first (the old local frame) would drag the new part onto the old one
local function moveJoints(old: BasePart, new: BasePart)
	for _, child in old:GetChildren() do
		if child:IsA("Attachment") then
			local att = child :: Attachment
			local world = att.WorldCFrame
			att.Parent = nil
			att.CFrame = new.CFrame:ToObjectSpace(world)
			att.Parent = new
			local original = att:FindFirstChild("OriginalPosition")
			if original and original:IsA("Vector3Value") then
				original.Value = att.Position
			end
		elseif isConstraint(child) then
			child.Parent = new
		end
	end
	local size = old:FindFirstChild("OriginalSize")
	if size and size:IsA("Vector3Value") then
		local fresh = size:Clone() :: Vector3Value
		fresh.Value = new.Size
		fresh.Parent = new
	end
end
local function describe(p: BasePart, pivot: CFrame): string
	local cf = pivot:ToObjectSpace(p.CFrame)
	local _, yaw, _ = cf:ToOrientation()
	return string.format("centre (%.3f, %.3f, %.3f) size (%.3f, %.3f, %.3f) yaw %.1f", cf.X, cf.Y, cf.Z, p.Size.X, p.Size.Y, p.Size.Z, math.deg(yaw))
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
-- where each of the model's joints stands against the rig in hand (the part's <Joint>RigAttachment, in the pivot's frame, against the model's pivot x and y, z 0, at the unit's scale): the problems over JOINT_TOL
local function jointProblems(rig: Instance, model: any, pivot: CFrame, scale: number): { string }
	local problems: { string } = {}
	local rigParts = if model.rig then model.rig.parts else nil
	if rigParts == nil then
		return problems
	end
	for _, name in BODY do
		local r = rigParts[name]
		local part = rig:FindFirstChild(name)
		local att = if part then part:FindFirstChild(JOINTS[name] .. "RigAttachment") else nil
		if r == nil or att == nil then
			table.insert(problems, name .. ": no joint to compare")
		else
			local p = pivot:PointToObjectSpace((att :: Attachment).WorldPosition)
			local d = math.max(math.abs(p.X - r.pivot[1] * scale), math.abs(p.Y - r.pivot[2] * scale), math.abs(p.Z))
			if d > JOINT_TOL then
				table.insert(problems, string.format("%s joint %s stands %.3f off the model's pivot", name, JOINTS[name], d))
			end
		end
	end
	return problems
end

-- ------------------------------------------------------------------------------------------------ build
local function buildRig(unit: string): string
	local spec = RIGS[unit]
	assert(spec, "no such rig " .. unit)
	local scale: number = spec.scale or 1
	local t0 = os.clock()
	local orig = assert(homeOf(spec):FindFirstChild(unit), "no " .. pathOf(unit))
	assert(orig:IsA("Model") and orig:GetAttribute(MARK_ATTR) == nil, unit .. " is not the original rig")
	if spec.cap then
		local cap = orig:FindFirstChild(spec.cap)
		assert(cap and cap:IsA("Accessory"), unit .. " has no " .. spec.cap .. " at home: dress the world to preopen first")
	end
	for _, d in spec.drop do
		local acc = orig:FindFirstChild(d)
		assert(acc and acc:IsA("Accessory"), unit .. " has no " .. d .. " to leave behind")
	end
	assert(orig:FindFirstChild("CostumeHat") == nil, unit .. " wears its CostumeHat: dress the world to preopen first")
	local oldCostume = assert(costumeOf(unit, false), "no costume hat for " .. unit)
	assert(stageUnit(NEW, unit, false) == nil, unit .. " is already staged")
	local model = decode(spec.model)
	local costumeModel = decode(spec.costume)
	local hrp = orig:FindFirstChild("HumanoidRootPart") :: BasePart
	assert(hrp, unit .. " has no HumanoidRootPart")
	local soleY = soleOf(orig)
	local pivot = hrp.CFrame * CFrame.new(0, soleY - hrp.Position.Y, 0)
	local joints = jointProblems(orig, model, pivot, scale)
	assert(#joints == 0, unit .. ": the model's joints are not where today's rig has them: " .. table.concat(joints, "; "))
	local temp = mkTemp()
	local ok, err = pcall(function()
		local clone = orig:Clone()
		local hum = clone:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.AutomaticScalingEnabled = false
			for _, scaleName in { "BodyTypeScale", "BodyProportionScale" } do
				local value = hum:FindFirstChild(scaleName)
				assert(value and value:IsA("NumberValue"), unit .. " has no Humanoid." .. scaleName)
				value.Value = 0
			end
		end
		for _, d in spec.drop do
			clone[d]:Destroy()
		end
		local enabled: { [Instance]: boolean } = {}
		for _, d in clone:GetDescendants() do
			if d:IsA("Constraint") or d:IsA("NoCollisionConstraint") then
				enabled[d] = (d :: any).Enabled
				;(d :: any).Enabled = false
			end
		end
		local replaced: { [Instance]: BasePart } = {}
		for _, name in BODY do
			local old = clone:FindFirstChild(name)
			assert(old and old:IsA("BasePart"), unit .. " has no " .. name)
			local np = buildUnion(model, partSpec(model, name), pivot, temp, name .. "__new", scale)
			copyFlags(old :: BasePart, np)
			moveJoints(old :: BasePart, np)
			replaced[old] = np
			local lo, hi = boxOf(model, partSpec(model, name), scale)
			local c = pivot:ToObjectSpace(np.CFrame)
			local want = (lo + hi) / 2
			assert(
				(c.Position - want).Magnitude < TOL and (np.Size - (hi - lo)).Magnitude < TOL and (c.RightVector - V3(1, 0, 0)).Magnitude < 1e-3 and (c.UpVector - V3(0, 1, 0)).Magnitude < 1e-3,
				string.format("%s %s: built %s, the boxes say centre %s size %s", unit, name, describe(np, pivot), tostring(want), tostring(hi - lo))
			)
		end
		for _, np in replaced do
			for _, d in np:GetChildren() do
				if d:IsA("NoCollisionConstraint") then
					local nc = d :: NoCollisionConstraint
					local p0, p1 = nc.Part0, nc.Part1
					if p0 and replaced[p0] then
						nc.Part0 = replaced[p0]
					end
					if p1 and replaced[p1] then
						nc.Part1 = replaced[p1]
					end
				end
			end
		end
		for old, np in replaced do
			local name = old.Name
			old:Destroy()
			np.Name = name
			np.Parent = clone
		end
		local head = clone.Head :: BasePart
		local hlo, hhi = boxOf(model, partSpec(model, "Head"), scale)
		local topY = hhi.Y
		local midY = (hlo.Y + hhi.Y) / 2
		local frontZ = hlo.Z
		for _, a in head:GetChildren() do
			if a:IsA("Attachment") then
				local att = a :: Attachment
				local rot = att.WorldCFrame.Rotation
				local rigPos: Vector3? = nil
				if HEAD_ATTACHMENTS_TOP[att.Name] then
					rigPos = V3(0, topY, 0)
				elseif att.Name == "FaceCenterAttachment" then
					rigPos = V3(0, midY, 0)
				elseif att.Name == "FaceFrontAttachment" then
					rigPos = V3(0, midY, frontZ)
				end
				if rigPos then
					att.WorldCFrame = CFrame.new(pivot:PointToWorldSpace(rigPos)) * rot
					local original = att:FindFirstChild("OriginalPosition")
					if original and original:IsA("Vector3Value") then
						original.Value = att.Position
					end
				end
			end
		end
		local headTop = (head :: any):FindFirstChild("HatAttachment") :: Attachment
		if spec.cap then
			local capOld = clone[spec.cap].Handle :: BasePart
			local capNew = buildUnion(model, partSpec(model, "Hat"), pivot, temp, "Handle__new", scale)
			copyFlags(capOld, capNew)
			moveJoints(capOld, capNew)
			local capAtt = capNew:FindFirstChild("HatAttachment") :: Attachment
			capAtt.WorldCFrame = headTop.WorldCFrame
			capOld:Destroy()
			capNew.Name = "Handle"
			capNew.Parent = clone[spec.cap]
		end
		local costume = Instance.new("Accessory")
		costume.Name = costumeName(spec)
		costume.AccessoryType = (oldCostume :: Accessory).AccessoryType
		for k, v in oldCostume:GetAttributes() do
			costume:SetAttribute(k, v)
		end
		costume:SetAttribute(MARK_ATTR, true)
		local oldHandle = oldCostume:FindFirstChild("Handle") :: BasePart
		assert(oldHandle, "the old costume hat has no Handle")
		local handle = buildUnion(costumeModel, partSpec(costumeModel, "Hat"), pivot, temp, "Handle", scale)
		copyFlags(oldHandle, handle)
		local att = Instance.new("Attachment")
		att.Name = "HatAttachment"
		att.Parent = handle
		att.WorldCFrame = headTop.WorldCFrame
		if oldHandle:FindFirstChild("OriginalSize") then
			local size = Instance.new("Vector3Value")
			size.Name = "OriginalSize"
			size.Value = handle.Size
			size.Parent = handle
		end
		if spec.kind == "template" then
			-- a clone puts the hat on itself (FairFolk.putOn: Handle at head.CFrame * HeadOffset, the constraint's Attachment1 on the clone's head attachment): the constraint and the offset are the template's
			local rc = Instance.new("RigidConstraint")
			rc.Name = "AccessoryRigidConstraint"
			rc.Attachment0 = att
			rc.Attachment1 = headTop
			rc.Parent = handle
			costume:SetAttribute("HeadOffset", head.CFrame:ToObjectSpace(handle.CFrame))
		end
		handle.Parent = costume
		for _, d in clone:GetDescendants() do
			if d:IsA("Constraint") or d:IsA("NoCollisionConstraint") then
				local x: any = d
				local ends = if d:IsA("NoCollisionConstraint") then { x.Part0, x.Part1 } else { x.Attachment0, x.Attachment1 }
				for _, e in ends do
					assert(e == nil or e:IsDescendantOf(clone), string.format("joint %s ends on %s, outside the new rig", d.Name, tostring(e)))
				end
			end
		end
		for d, was in enabled do
			if d.Parent then
				(d :: any).Enabled = was
			end
		end
		clone:SetAttribute(MARK_ATTR, true)
		stripTags(clone, TAGS_ATTR)
		local folder = stageUnit(NEW, unit, true) :: Instance
		clone.Parent = folder
		costume.Parent = folder
	end)
	temp:Destroy()
	if not ok then
		local f = stageUnit(NEW, unit, false)
		if f then
			f:Destroy()
		end
		pruneStage()
		error(string.format("build of %s failed: %s", unit, tostring(err)), 0)
	end
	return string.format("%s (%s) built in %.1f s and staged at ServerStorage.%s.%s.%s", unit, spec.who, os.clock() - t0, STAGE, NEW, unit)
end
-- the pair of unions of one set of rays: every difference between the original and the result lies inside the goods box
local function stallBuild(): string
	local t0 = os.clock()
	local home = seedStall()
	local orig = home:FindFirstChild("StallBody")
	assert(orig and orig:IsA("UnionOperation") and orig:GetAttribute(MARK_ATTR) == nil, "StallBody is not the original union")
	assert(#CS:GetTags(orig) == 0 and next(orig:GetAttributes()) == nil, "StallBody carries a tag or an attribute: this install keeps none")
	assert(stageUnit(NEW, "StallBody", false) == nil, "StallBody is already staged")
	local temp = mkTemp()
	local report = ""
	local ok, err = pcall(function()
		local cutter = Instance.new("Part")
		cutter.Name = "GoodsCutter"
		cutter.Anchored = true
		cutter.CanCollide = false
		cutter.Size = CUT_SIZE
		cutter.CFrame = CFrame.new(CUT_CENTRE)
		cutter.Parent = temp
		local result = (orig :: UnionOperation):SubtractAsync({ cutter }, (orig :: UnionOperation).CollisionFidelity, (orig :: UnionOperation).RenderFidelity)
		result.Name = "StallBody"
		local o = orig :: UnionOperation
		result.UsePartColor = o.UsePartColor
		result.Anchored, result.CanCollide, result.CanQuery, result.CanTouch = o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch
		result.CastShadow, result.Locked, result.Massless, result.CollisionGroup, result.RootPriority = o.CastShadow, o.Locked, o.Massless, o.CollisionGroup, o.RootPriority
		result.Material, result.Reflectance, result.Transparency, result.Color = o.Material, o.Reflectance, o.Transparency, o.Color
		for _, c in o:GetChildren() do
			c:Clone().Parent = result -- the side signs (two SurfaceGuis): a union made by a boolean carries no children, the parked original keeps its own
		end
		result.Parent = temp
		-- (a) what the cutter took out is the goods box: the original inside the cutter (IntersectAsync) has the goods box for its bounding box. (A boolean between two nearly equal solids, original minus result, leaves
		-- slivers all over whose bounding box and volume mean nothing: measured 2026-10-21, it gave a 13 x 8 x 7 box and "result minus original" 3.1 of mass. The part's Mass, its volume times its density, is exact.)
		local removed = o:IntersectAsync({ cutter }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
		removed.Parent = temp
		local cf, hs = removed.CFrame, removed.Size / 2
		local ex = math.abs(cf.RightVector.X) * hs.X + math.abs(cf.UpVector.X) * hs.Y + math.abs(cf.LookVector.X) * hs.Z
		local ey = math.abs(cf.RightVector.Y) * hs.X + math.abs(cf.UpVector.Y) * hs.Y + math.abs(cf.LookVector.Y) * hs.Z
		local ez = math.abs(cf.RightVector.Z) * hs.X + math.abs(cf.UpVector.Z) * hs.Y + math.abs(cf.LookVector.Z) * hs.Z
		local box = { cf.X - ex, cf.X + ex, cf.Y - ey, cf.Y + ey, cf.Z - ez, cf.Z + ez }
		local want = { GOODS.x0, GOODS.x1, GOODS.y0, GOODS.y1, GOODS.z0, GOODS.z1 }
		for i = 1, 6 do
			assert(math.abs(box[i] - want[i]) < 0.02, string.format("the removed volume is x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f, not the goods box", box[1], box[2], box[3], box[4], box[5], box[6]))
		end
		-- (b) the volumes account: the result is the original less exactly that volume (nothing else went, nothing came)
		local gone = o.Mass - result.Mass
		assert(removed.Mass > 0.1 and math.abs(gone - removed.Mass) < 0.01, string.format("the result is %.4f lighter than the original, the goods box weighs %.4f", gone, removed.Mass))
		-- (c) rays over the whole footprint agree everywhere outside the goods box (after a yield: a union's collision geometry lands when the chunk yields)
		task.wait(0.5)
		local rpO, rpN = RaycastParams.new(), RaycastParams.new()
		rpO.FilterType, rpN.FilterType = Enum.RaycastFilterType.Include, Enum.RaycastFilterType.Include
		rpO.FilterDescendantsInstances, rpN.FilterDescendantsInstances = { o }, { result }
		local rays, outside, inside = 0, 0, 0
		local function cmp(origin: Vector3, dir: Vector3)
			local a, b = workspace:Raycast(origin, dir, rpO), workspace:Raycast(origin, dir, rpN)
			rays += 1
			local pa, pb = if a then a.Position else nil, if b then b.Position else nil
			if not ((pa == nil and pb == nil) or (pa ~= nil and pb ~= nil and (pa - pb).Magnitude < 0.01)) then
				local p = (pa or pb) :: Vector3
				if p.X >= GOODS.x0 - 0.02 and p.X <= GOODS.x1 + 0.02 and p.Y >= GOODS.y0 - 0.02 and p.Y <= GOODS.y1 + 0.02 and p.Z >= GOODS.z0 - 0.02 and p.Z <= GOODS.z1 + 0.02 then
					inside += 1
				else
					outside += 1
				end
			end
		end
		for x = -46.5, -38.5, 0.5 do
			for z = -8.5, 8.5, 0.5 do
				cmp(V3(x, 14, z), V3(0, -14, 0))
			end
		end
		for y = 1.25, 11.75, 0.5 do
			for z = -8.5, 8.5, 0.5 do
				cmp(V3(-37, y, z), V3(-10, 0, 0))
			end
			for x = -46.5, -38.75, 0.5 do
				cmp(V3(x, y, 9), V3(0, 0, -18))
				cmp(V3(x, y, -9), V3(0, 0, 18))
			end
		end
		assert(outside == 0 and inside > 0, string.format("rays: %d outside the goods box differ, %d inside", outside, inside))
		report = string.format("removed volume x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f (the goods box, mass %.2f of %.2f), %d rays: 0 differ outside the box, %d inside", box[1], box[2], box[3], box[4], box[5], box[6], removed.Mass, o.Mass, rays, inside)
		result:SetAttribute(MARK_ATTR, true)
		local folder = stageUnit(NEW, "StallBody", true) :: Instance
		result.Parent = folder
	end)
	temp:Destroy()
	if not ok then
		local f = stageUnit(NEW, "StallBody", false)
		if f then
			f:Destroy()
		end
		pruneStage()
		error("build of StallBody failed: " .. tostring(err), 0)
	end
	return string.format("StallBody built in %.1f s and staged: %s", os.clock() - t0, report)
end
local function catBuild(): string
	local t0 = os.clock()
	assert(seedStall():FindFirstChild("Marmalade") == nil, "Marmalade already stands at the SeedStall")
	assert(stageUnit(NEW, "Marmalade", false) == nil, "Marmalade is already staged")
	local model = decode("Marmalade")
	local temp = mkTemp()
	local ok, err = pcall(function()
		local m = Instance.new("Model")
		m.Name = "Marmalade"
		local made: { [string]: BasePart } = {}
		for _, name in { "Body", "Head", "Tail" } do
			local np = buildUnion(model, partSpec(model, name), CAT.place, temp, name .. "__new", CAT.scale)
			np.Name = name
			np.Anchored, np.CanCollide, np.CanQuery, np.CanTouch, np.CastShadow = true, false, false, false, true
			np.Material = MATERIAL
			np.Parent = m
			made[name] = np
		end
		local neck = Instance.new("Attachment")
		neck.Name = "NeckPivot"
		neck.Parent = made.Head
		neck.WorldCFrame = CAT.place * CFrame.new(CAT.neck)
		local tail = Instance.new("Attachment")
		tail.Name = "TailPivot"
		tail.Parent = made.Tail
		tail.WorldCFrame = CAT.place * CFrame.new(CAT.tail)
		m.PrimaryPart = made.Body
		made.Body.PivotOffset = made.Body.CFrame:ToObjectSpace(CAT.place) -- her pivot is the model origin (the footprint's bottom centre), not Body's centre
		m:SetAttribute(MARK_ATTR, true)
		m.Parent = stageUnit(NEW, "Marmalade", true)
	end)
	temp:Destroy()
	if not ok then
		local f = stageUnit(NEW, "Marmalade", false)
		if f then
			f:Destroy()
		end
		pruneStage()
		error("build of Marmalade failed: " .. tostring(err), 0)
	end
	return string.format("Marmalade built in %.1f s and staged at ServerStorage.%s.%s.Marmalade", os.clock() - t0, STAGE, NEW)
end

-- ==== PART 2 ====
-- ------------------------------------------------------------------------------------------------ state and swap
local function stateOf(unit: string): (string, string)
	local kind = KIND[unit]
	if kind == "rig" then
		local spec = RIGS[unit]
		local home = homeOf(spec):FindFirstChild(unit)
		local staged = stageUnit(NEW, unit, false)
		local parked = stageUnit(OLD, unit, false)
		if home == nil then
			return "bad", "no " .. pathOf(unit)
		end
		local mine = home:GetAttribute(MARK_ATTR) == true
		if mine and parked and parked:FindFirstChild(unit) then
			return "applied", ""
		elseif not mine and parked == nil then
			return if staged then "staged" else "absent", ""
		end
		return "bad", string.format("%s is %s, Superseded %s, New %s", pathOf(unit), if mine then "the new rig" else "the original", tostring(parked ~= nil), tostring(staged ~= nil))
	elseif kind == "stall" then
		local home = seedStall():FindFirstChild("StallBody")
		local staged = stageUnit(NEW, "StallBody", false)
		local parked = stageUnit(OLD, "StallBody", false)
		if home == nil then
			return "bad", "no SeedStall.StallBody"
		end
		local mine = home:GetAttribute(MARK_ATTR) == true
		if mine and parked and parked:FindFirstChild("StallBody") then
			return "applied", ""
		elseif not mine and parked == nil then
			return if staged then "staged" else "absent", ""
		end
		return "bad", string.format("StallBody is %s, Superseded %s, New %s", if mine then "the new union" else "the original", tostring(parked ~= nil), tostring(staged ~= nil))
	end
	local stands = seedStall():FindFirstChild("Marmalade")
	local staged = stageUnit(NEW, "Marmalade", false)
	if stands then
		return if stands:GetAttribute(MARK_ATTR) == true then "applied" else "bad", if stands:GetAttribute(MARK_ATTR) == true then "" else "a Marmalade that is not this install's stands at the SeedStall"
	end
	return if staged and staged:FindFirstChild("Marmalade") then "staged" else "absent", ""
end
local function swapIn(unit: string)
	local kind = KIND[unit]
	if kind == "rig" then
		local spec = RIGS[unit]
		local home = homeOf(spec)
		local orig = home:FindFirstChild(unit) :: Instance
		local folder = assert(stageUnit(NEW, unit, false), unit .. " is not staged")
		local newModel = assert(folder:FindFirstChild(unit), "no staged Model")
		local newCostume = assert(folder:FindFirstChild(costumeName(spec)), "no staged costume hat")
		local oldCostume = assert(costumeOf(unit, false), "no costume hat for " .. unit)
		local parked = stageUnit(OLD, unit, true) :: Instance
		local steps = 0
		local ok, err = pcall(function()
			orig:SetAttribute(HOME_ATTR, pathOf(unit))
			stripTags(orig, TAGS_ATTR)
			orig.Parent = parked
			steps = 1
			oldCostume.Parent = parked
			steps = 2
			restoreTags(newModel, TAGS_ATTR)
			newModel.Parent = home
			steps = 3
			newCostume.Parent = costumeHome(spec)
			steps = 4
		end)
		if not ok then
			if steps >= 3 then
				stripTags(newModel, TAGS_ATTR)
				newModel.Parent = folder
			end
			if steps >= 2 then
				oldCostume.Parent = costumeHome(spec)
			end
			if steps >= 1 then
				restoreTags(orig, TAGS_ATTR)
				orig:SetAttribute(HOME_ATTR, nil)
				orig.Parent = home
			end
			pruneStage()
			error(string.format("swap of %s failed at step %d: %s (rolled back)", unit, steps, tostring(err)), 0)
		end
	elseif kind == "stall" then
		local home = seedStall()
		local orig = home:FindFirstChild("StallBody") :: Instance
		local folder = assert(stageUnit(NEW, "StallBody", false), "StallBody is not staged")
		local new = assert(folder:FindFirstChild("StallBody"), "no staged union")
		local parked = stageUnit(OLD, "StallBody", true) :: Instance
		orig:SetAttribute(HOME_ATTR, "Map/Hub/SeedStall")
		orig.Parent = parked
		new.Parent = home
	else
		local folder = assert(stageUnit(NEW, "Marmalade", false), "Marmalade is not staged")
		local cat = assert(folder:FindFirstChild("Marmalade"), "no staged Marmalade")
		cat.Parent = seedStall()
	end
	pruneStage()
end
local function swapOut(unit: string)
	local kind = KIND[unit]
	if kind == "rig" then
		local spec = RIGS[unit]
		local home = homeOf(spec)
		local newModel = home:FindFirstChild(unit) :: Instance
		assert(newModel and newModel:GetAttribute(MARK_ATTR) == true, unit .. " is not this install's")
		local parked = assert(stageUnit(OLD, unit, false), "nothing parked for " .. unit)
		local orig = assert(parked:FindFirstChild(unit), "the original Model is not parked")
		local origCostume = assert(parked:FindFirstChild(costumeName(spec)), "the original costume hat is not parked")
		local newCostume = assert(costumeOf(unit, true), "the new costume hat is not at " .. costumeHome(spec):GetFullName())
		local folder = stageUnit(NEW, unit, true) :: Instance
		stripTags(newModel, TAGS_ATTR)
		newModel.Parent = folder
		newCostume.Parent = folder
		restoreTags(orig, TAGS_ATTR)
		orig:SetAttribute(HOME_ATTR, nil)
		orig.Parent = home
		origCostume.Parent = costumeHome(spec)
	elseif kind == "stall" then
		local home = seedStall()
		local new = home:FindFirstChild("StallBody") :: Instance
		assert(new and new:GetAttribute(MARK_ATTR) == true, "StallBody is not this install's")
		local parked = assert(stageUnit(OLD, "StallBody", false), "nothing parked for StallBody")
		local orig = assert(parked:FindFirstChild("StallBody"), "the original union is not parked")
		local folder = stageUnit(NEW, "StallBody", true) :: Instance
		new.Parent = folder
		orig:SetAttribute(HOME_ATTR, nil)
		orig.Parent = home
	else
		local cat = seedStall():FindFirstChild("Marmalade") :: Instance
		assert(cat and cat:GetAttribute(MARK_ATTR) == true, "Marmalade is not this install's")
		cat.Parent = stageUnit(NEW, "Marmalade", true)
	end
	pruneStage()
end

-- ------------------------------------------------------------------------------------------------ verify
local function verifyRig(unit: string): { string }
	local problems: { string } = {}
	local function bad(s: string)
		table.insert(problems, s)
	end
	local spec = RIGS[unit]
	local scale: number = spec.scale or 1
	local new = homeOf(spec):FindFirstChild(unit) :: Model?
	local parked = stageUnit(OLD, unit, false)
	local orig = if parked then parked:FindFirstChild(unit) else nil
	if new == nil or orig == nil then
		return { "nothing to compare: the rig is not applied" }
	end
	local model = decode(spec.model)
	local dropped: { [string]: boolean } = {}
	for _, d in spec.drop do
		dropped[d] = true
	end
	-- an instance the new rig is expected to lack: the face Decal, FaceControls and WrapTargets, and everything under an accessory the model carries in its body
	local function removed(i: Instance): boolean
		if i:IsA("WrapTarget") or i:IsA("FaceControls") or (i:IsA("Decal") and i.Name == "face") then
			return true
		end
		local cur: Instance? = i
		while cur and cur ~= orig do
			if cur.Parent == orig and dropped[cur.Name] then
				return true
			end
			cur = cur.Parent
		end
		return false
	end
	for k, v in orig:GetAttributes() do
		if k ~= HOME_ATTR and k ~= TAGS_ATTR and new:GetAttribute(k) ~= v then
			bad(string.format("attribute %s is %s, the original had %s", k, tostring(new:GetAttribute(k)), tostring(v)))
		end
	end
	local wantTags = {}
	for tag in string.gmatch((orig:GetAttribute(TAGS_ATTR) :: string?) or "", "[^,]+") do
		table.insert(wantTags, tag)
	end
	local haveTags = CS:GetTags(new)
	table.sort(wantTags)
	table.sort(haveTags)
	if table.concat(wantTags, ",") ~= table.concat(haveTags, ",") then
		bad("tags " .. table.concat(haveTags, ",") .. " vs the original's " .. table.concat(wantTags, ","))
	end
	local function relCount(root: Instance, skip: ((Instance) -> boolean)?): { [string]: number }
		local c: { [string]: number } = {}
		for _, d in root:GetDescendants() do
			if d.ClassName ~= "Status" and not (skip and skip(d)) then
				local k = rel(d, root)
				c[k] = (c[k] or 0) + 1
			end
		end
		return c
	end
	local a, b = relCount(orig, removed), relCount(new)
	for k, n in a do
		if (b[k] or 0) ~= n then
			bad(string.format("%s: %d in the new rig, %d expected", k, b[k] or 0, n))
		end
	end
	for k, n in b do
		if a[k] == nil then
			bad(string.format("%s: %d in the new rig, not in the original", k, n))
		end
	end
	for _, name in BODY do
		local o, n = orig:FindFirstChild(name) :: BasePart?, new:FindFirstChild(name) :: BasePart?
		if o == nil or n == nil then
			bad(name .. " missing")
		else
			if not n:IsA("UnionOperation") then
				bad(name .. " is a " .. n.ClassName)
			end
			for _, prop in { "Anchored", "CanCollide", "CanQuery", "CanTouch", "Massless", "CastShadow", "CollisionGroup" } do
				if (o :: any)[prop] ~= (n :: any)[prop] then
					bad(string.format("%s.%s is %s, the original %s", name, prop, tostring((n :: any)[prop]), tostring((o :: any)[prop])))
				end
			end
			if (n :: any).UsePartColor then
				bad(name .. " uses its part colour")
			end
			if n.Material ~= MATERIAL then
				bad(string.format("%s is %s, the rig is %s (SmoothPlastic bleaches in the afternoon sun, report 199)", name, n.Material.Name, MATERIAL.Name))
			end
		end
	end
	for _, d in orig:GetDescendants() do
		if d:IsA("Attachment") and not removed(d) then
			local k = rel(d, orig)
			local twin: Instance? = new
			for seg in string.gmatch(k, "[^/]+") do
				twin = if twin then twin:FindFirstChild(seg) else nil
			end
			if twin == nil or not twin:IsA("Attachment") then
				bad("attachment " .. k .. " missing")
			else
				local isHead = string.sub(k, 1, 5) == "Head/" and (HEAD_ATTACHMENTS_TOP[d.Name] or HEAD_ATTACHMENTS_FACE[d.Name])
				local isCap = spec.cap ~= nil and k == spec.cap .. "/Handle/HatAttachment"
				local w0, w1 = (d :: Attachment).WorldCFrame, (twin :: Attachment).WorldCFrame
				if not isHead and not isCap and not ((w0.Position - w1.Position).Magnitude < 1e-3 and w0.LookVector:Dot(w1.LookVector) > 0.99999 and w0.UpVector:Dot(w1.UpVector) > 0.99999) then
					bad(string.format("attachment %s moved: %s vs %s", k, tostring(w1.Position), tostring(w0.Position)))
				end
			end
		end
	end
	local nh, oh = new:FindFirstChildOfClass("Humanoid"), orig:FindFirstChildOfClass("Humanoid")
	if (nh == nil) ~= (oh == nil) then
		bad("Humanoid present on one rig only")
	elseif nh and oh then
		for _, prop in { "RigType", "HipHeight", "RequiresNeck", "AutoRotate", "PlatformStand", "BreakJointsOnDeath", "DisplayDistanceType", "HealthDisplayType", "MaxHealth", "UseJumpPower", "NameDisplayDistance" } do
			if (nh :: any)[prop] ~= (oh :: any)[prop] then
				bad(string.format("Humanoid.%s is %s, the original's %s", prop, tostring((nh :: any)[prop]), tostring((oh :: any)[prop])))
			end
		end
		if nh.AutomaticScalingEnabled then
			bad("Humanoid.AutomaticScalingEnabled is on: it would re-fit the built parts")
		end
		for _, s in { "BodyTypeScale", "BodyProportionScale" } do
			local v = nh:FindFirstChild(s)
			if v == nil or (v :: any).Value ~= 0 then
				bad("Humanoid." .. s .. " is not 0")
			end
		end
		for _, s in { "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale" } do
			local v, w = nh:FindFirstChild(s), oh:FindFirstChild(s)
			if v == nil or w == nil or (v :: any).Value ~= (w :: any).Value then
				bad("Humanoid." .. s .. " differs from the original's")
			end
		end
	end
	local function ends(c: Instance, root: Instance): string
		local x: any = c
		local function r(i: Instance?): string
			return if i then rel(i, root) else "nil"
		end
		if c:IsA("NoCollisionConstraint") then
			return r(x.Part0) .. " | " .. r(x.Part1)
		end
		return r(x.Attachment0) .. " | " .. r(x.Attachment1)
	end
	for _, d in orig:GetDescendants() do
		if (d:IsA("Constraint") or d:IsA("NoCollisionConstraint")) and not removed(d) then
			local k = rel(d, orig)
			local twin: Instance? = new
			for seg in string.gmatch(k, "[^/]+") do
				twin = if twin then twin:FindFirstChild(seg) else nil
			end
			if twin == nil then
				bad("joint " .. k .. " missing")
			else
				if (twin :: any).Enabled ~= (d :: any).Enabled then
					bad(string.format("joint %s Enabled is %s, the original's %s", k, tostring((twin :: any).Enabled), tostring((d :: any).Enabled)))
				end
				if twin.ClassName ~= d.ClassName then
					bad(string.format("joint %s is a %s, the original a %s", k, twin.ClassName, d.ClassName))
				end
				if ends(twin, new) ~= ends(d, orig) then
					bad(string.format("joint %s ends %s, the original's %s", k, ends(twin, new), ends(d, orig)))
				end
			end
		end
	end
	local head = new:FindFirstChild("Head") :: BasePart?
	local hrp = new:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hat = if head then head:FindFirstChild("HatAttachment") else nil
	if head == nil or hrp == nil or hat == nil then
		bad("Head, HumanoidRootPart or Head.HatAttachment missing")
	else
		local soleNew, soleOld = soleOf(new), soleOf(orig)
		if math.abs(soleNew - soleOld) > TOL then
			bad(string.format("the new soles are at y %.4f, the original's at %.4f", soleNew, soleOld))
		end
		local pivot = (hrp :: BasePart).CFrame * CFrame.new(0, soleNew - hrp.Position.Y, 0)
		for _, name in BODY do
			local p = new:FindFirstChild(name) :: BasePart?
			if p then
				local plo, phi = boxOf(model, partSpec(model, name), scale)
				local c = pivot:ToObjectSpace(p.CFrame)
				if (c.Position - (plo + phi) / 2).Magnitude > TOL or (p.Size - (phi - plo)).Magnitude > TOL or (c.RightVector - V3(1, 0, 0)).Magnitude > 1e-3 or (c.UpVector - V3(0, 1, 0)).Magnitude > 1e-3 then
					bad(string.format("%s stands at (%.3f, %.3f, %.3f) size (%.3f, %.3f, %.3f), built at %s size %s", name, c.X, c.Y, c.Z, p.Size.X, p.Size.Y, p.Size.Z, tostring((plo + phi) / 2), tostring(phi - plo)))
				end
			end
		end
		for _, problem in jointProblems(new, model, pivot, scale) do
			bad(problem)
		end
		local lo, hi = boxOf(model, partSpec(model, "Head"), scale)
		local top = pivot:PointToWorldSpace(V3(0, hi.Y, 0))
		local mid = pivot:PointToWorldSpace(V3(0, (lo.Y + hi.Y) / 2, 0))
		local front = pivot:PointToWorldSpace(V3(0, (lo.Y + hi.Y) / 2, lo.Z))
		for name, want in { HatAttachment = top, HairAttachment = top, FaceCenterAttachment = mid, FaceFrontAttachment = front } do
			local att = (head :: BasePart):FindFirstChild(name) :: Attachment?
			if att == nil or (att.WorldPosition - want).Magnitude > TOL then
				bad(string.format("Head.%s at %s, the new head wants %s", name, if att then tostring(att.WorldPosition) else "nothing", tostring(want)))
			end
		end
		local accessories = 0
		for _, c in new:GetChildren() do
			if c:IsA("Accessory") then
				accessories += 1
			end
		end
		if accessories ~= (if spec.cap then 1 else 0) then
			bad(string.format("%d accessories on the new rig, expected %d", accessories, if spec.cap then 1 else 0))
		end
		for _, d in spec.drop do
			if new:FindFirstChild(d) then
				bad(d .. " is still on the new rig (the model carries it in its body)")
			end
		end
		if spec.cap then
			local capAcc = new:FindFirstChild(spec.cap)
			local capHandle = if capAcc then capAcc:FindFirstChild("Handle") else nil
			local oldCap = orig:FindFirstChild(spec.cap)
			local oldHandle = if oldCap then oldCap:FindFirstChild("Handle") else nil
			if capHandle == nil or not capHandle:IsA("UnionOperation") then
				bad(spec.cap .. ".Handle is not a union")
			else
				local capAtt = capHandle:FindFirstChild("HatAttachment") :: Attachment?
				if capAtt == nil or (capAtt.WorldPosition - (hat :: Attachment).WorldPosition).Magnitude > TOL then
					bad(spec.cap .. " HatAttachment does not coincide with the head's")
				end
				if (capHandle :: BasePart).Material ~= MATERIAL then
					bad(spec.cap .. ".Handle is " .. (capHandle :: BasePart).Material.Name .. ", the rig is " .. MATERIAL.Name)
				end
				if oldHandle then
					for _, prop in { "Anchored", "CanCollide", "CanQuery", "CanTouch", "Massless", "CastShadow" } do
						if (capHandle :: any)[prop] ~= (oldHandle :: any)[prop] then
							bad(string.format("%s.Handle.%s is %s, the original's %s", spec.cap, prop, tostring((capHandle :: any)[prop]), tostring((oldHandle :: any)[prop])))
						end
					end
				end
			end
			if capAcc and oldCap then
				for k, v in oldCap:GetAttributes() do
					if capAcc:GetAttribute(k) ~= v then
						bad(string.format("%s attribute %s is %s, the original's %s", spec.cap, k, tostring(capAcc:GetAttribute(k)), tostring(v)))
					end
				end
			end
		end
		local costume = costumeOf(unit, true)
		if costume == nil then
			bad("the new costume hat is not at " .. costumeHome(spec):GetFullName())
		else
			local oldCostume = parked and parked:FindFirstChild(costumeName(spec))
			if oldCostume then
				for k, v in oldCostume:GetAttributes() do
					if k ~= "HeadOffset" and costume:GetAttribute(k) ~= v then
						bad(string.format("costume hat attribute %s is %s, the original's %s", k, tostring(costume:GetAttribute(k)), tostring(v)))
					end
				end
			end
			local h = costume:FindFirstChild("Handle")
			if h == nil or not h:IsA("UnionOperation") then
				bad("costume hat Handle is not a union")
			else
				local costumeAtt = h:FindFirstChild("HatAttachment") :: Attachment?
				if costumeAtt == nil or (costumeAtt.WorldPosition - (hat :: Attachment).WorldPosition).Magnitude > TOL then
					bad("costume hat Handle's HatAttachment does not coincide with the new Head.HatAttachment")
				end
				if (h :: BasePart).CanCollide then
					bad("costume hat Handle collides")
				end
				if (h :: BasePart).Material ~= MATERIAL then
					bad("costume hat Handle is " .. (h :: BasePart).Material.Name .. ", the rig is " .. MATERIAL.Name)
				end
				local oldH = if oldCostume then oldCostume:FindFirstChild("Handle") else nil
				if oldH then
					for _, prop in { "Anchored", "CanQuery", "CanTouch", "Massless", "CastShadow" } do
						if (h :: any)[prop] ~= (oldH :: any)[prop] then
							bad(string.format("costume hat Handle.%s is %s, the original's %s", prop, tostring((h :: any)[prop]), tostring((oldH :: any)[prop])))
						end
					end
				end
				if spec.kind == "template" then
					local rc = h:FindFirstChild("AccessoryRigidConstraint") :: RigidConstraint?
					if rc == nil or rc.Attachment0 ~= costumeAtt or rc.Attachment1 ~= hat then
						bad("costume hat's AccessoryRigidConstraint does not join its HatAttachment to the new Head.HatAttachment")
					end
					local offset = costume:GetAttribute("HeadOffset")
					if typeof(offset) ~= "CFrame" or ((offset :: CFrame).Position - (head :: BasePart).CFrame:ToObjectSpace((h :: BasePart).CFrame).Position).Magnitude > 0.001 then
						bad("costume hat's HeadOffset is not its Handle in the new head's space")
					end
				end
			end
		end
	end
	local n = partsIn(new)
	local wantParts = 16 + (if spec.cap then 1 else 0)
	if n ~= wantParts then
		bad(string.format("%d BaseParts, expected %d", n, wantParts))
	end
	return problems
end
local function verifyStall(): { string }
	local problems: { string } = {}
	local function bad(s: string)
		table.insert(problems, s)
	end
	local home = seedStall()
	local new = home:FindFirstChild("StallBody") :: UnionOperation?
	local parked = stageUnit(OLD, "StallBody", false)
	local orig = if parked then parked:FindFirstChild("StallBody") else nil
	if new == nil or orig == nil then
		return { "nothing to compare: the stall is not applied" }
	end
	local o = orig :: UnionOperation
	local n = new :: UnionOperation
	if not n:IsA("UnionOperation") then
		return { "StallBody is a " .. n.ClassName }
	end
	for _, prop in { "Anchored", "CanCollide", "CanQuery", "CanTouch", "CastShadow", "Locked", "Massless", "CollisionGroup", "Material", "Reflectance", "Transparency", "Color", "UsePartColor", "CollisionFidelity", "RenderFidelity" } do
		if (n :: any)[prop] ~= (o :: any)[prop] then
			bad(string.format("StallBody.%s is %s, the original's %s", prop, tostring((n :: any)[prop]), tostring((o :: any)[prop])))
		end
	end
	if (n.Size - o.Size).Magnitude > 0.01 or (n.Position - o.Position).Magnitude > 0.01 then
		bad(string.format("StallBody is %s at %s, the original %s at %s", tostring(n.Size), tostring(n.Position), tostring(o.Size), tostring(o.Position)))
	end
	-- the volume that went is the goods box and nothing else: its volume times the material's density (a part's Mass is exact where a boolean's bounding box is not)
	local wantGone = (GOODS.x1 - GOODS.x0) * (GOODS.y1 - GOODS.y0) * (GOODS.z1 - GOODS.z0) * PhysicalProperties.new(n.Material).Density
	if math.abs((o.Mass - n.Mass) - wantGone) > 0.05 then
		bad(string.format("the new union is %.3f lighter than the original, the goods box weighs %.3f", o.Mass - n.Mass, wantGone))
	end
	for _, c in o:GetChildren() do
		local twin = n:FindFirstChild(c.Name)
		if twin == nil or twin.ClassName ~= c.ClassName or #twin:GetDescendants() ~= #c:GetDescendants() then
			bad("the original's child " .. c.Name .. " is not on the new union")
		end
	end
	if #n:GetChildren() ~= #o:GetChildren() then
		bad(string.format("%d children on the new union, the original has %d", #n:GetChildren(), #o:GetChildren()))
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { n }
	-- the goods box is empty (rays along +X through it from x -41 go on to the back wall), the mirror goods at z -6..-3 stand
	for _, y in { 4.5, 5.5 } do
		for _, z in { 3.5, 4.5, 5.5 } do
			local hit = workspace:Raycast(V3(-41, y, z), V3(4, 0, 0), rp)
			if hit and hit.Position.X > -40.5 then
				bad(string.format("something of StallBody stands in the goods box at y %.1f z %.1f (x %.2f)", y, z, hit.Position.X))
			end
		end
		for _, z in { -3.5, -4.5, -5.5 } do
			local hit = workspace:Raycast(V3(-41, y, z), V3(4, 0, 0), rp)
			if hit == nil or math.abs(hit.Position.X - GOODS.x0) > 0.02 then
				bad(string.format("the mirror goods at y %.1f z %.1f are not there (hit %s)", y, z, if hit then tostring(hit.Position.X) else "none"))
			end
		end
	end
	return problems
end
local function verifyCat(): { string }
	local problems: { string } = {}
	local function bad(s: string)
		table.insert(problems, s)
	end
	local cat = seedStall():FindFirstChild("Marmalade") :: Model?
	if cat == nil then
		return { "Marmalade does not stand at the SeedStall" }
	end
	local model = decode("Marmalade")
	if cat.PrimaryPart == nil or cat.PrimaryPart.Name ~= "Body" then
		bad("Marmalade's PrimaryPart is not Body")
	end
	if (cat:GetPivot().Position - CAT.place.Position).Magnitude > TOL or cat:GetPivot().LookVector:Dot(CAT.place.LookVector) < 0.99999 then
		bad("Marmalade's pivot is not the model origin placed on the counter")
	end
	if #CS:GetTags(cat) > 0 or #cat:GetDescendants() ~= 5 then
		bad(string.format("Marmalade has %d descendants and %d tags, expected 3 parts + 2 attachments and none", #cat:GetDescendants(), #CS:GetTags(cat)))
	end
	local lowest, frontMost = math.huge, -math.huge
	for _, name in { "Body", "Head", "Tail" } do
		local p = cat:FindFirstChild(name) :: BasePart?
		if p == nil or not p:IsA("UnionOperation") then
			bad(name .. " is missing or not a union")
		else
			if not (p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and p.CastShadow) or p.UsePartColor or p.Material ~= MATERIAL then
				bad(string.format("%s: Anchored %s CanCollide %s CanQuery %s CanTouch %s CastShadow %s UsePartColor %s Material %s", name, tostring(p.Anchored), tostring(p.CanCollide), tostring(p.CanQuery), tostring(p.CanTouch), tostring(p.CastShadow), tostring(p.UsePartColor), p.Material.Name))
			end
			local lo, hi = boxOf(model, partSpec(model, name), CAT.scale)
			local c = CAT.place:ToObjectSpace(p.CFrame)
			if (c.Position - (lo + hi) / 2).Magnitude > TOL or (p.Size - (hi - lo)).Magnitude > TOL then
				bad(string.format("%s stands at %s size %s, the boxes say %s size %s", name, tostring(c.Position), tostring(p.Size), tostring((lo + hi) / 2), tostring(hi - lo)))
			end
			local cf, hs = p.CFrame, p.Size / 2
			lowest = math.min(lowest, cf.Y - (math.abs(cf.RightVector.Y) * hs.X + math.abs(cf.UpVector.Y) * hs.Y + math.abs(cf.LookVector.Y) * hs.Z))
			frontMost = math.max(frontMost, cf.X + (math.abs(cf.RightVector.X) * hs.X + math.abs(cf.UpVector.X) * hs.Y + math.abs(cf.LookVector.X) * hs.Z))
			-- GetPartsInPart on a probe of her box shrunk 0.05 on every face. (GetPartBoundsInBox tests bounding boxes only: the hub's BuntingPoleColliders union is 134 x 16 x 79 and "meets" everything; luau-notes:
			-- a probe that only touches a face counts as a hit, and she rests exactly on the counter's top.)
			local probe = Instance.new("Part")
			probe.Anchored = true
			probe.CanCollide = false
			probe.Transparency = 1
			probe.CFrame = p.CFrame
			probe.Size = p.Size - V3(0.1, 0.1, 0.1)
			probe.Parent = workspace
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			params.FilterDescendantsInstances = { workspace.Map }
			local hits = workspace:GetPartsInPart(probe, params)
			probe:Destroy()
			if #hits > 0 then
				local names = {}
				for _, h in hits do
					table.insert(names, h:GetFullName())
				end
				bad(name .. " meets " .. table.concat(names, ", "))
			end
		end
	end
	if math.abs(lowest - 4) > 0.005 then
		bad(string.format("Marmalade's base is at y %.3f, the counter's top is 4", lowest))
	end
	if frontMost > -38 + 0.005 then
		bad(string.format("Marmalade reaches x %.3f, no further out than -38 is allowed", frontMost))
	end
	local head, tail = cat:FindFirstChild("Head"), cat:FindFirstChild("Tail")
	for _, row in { { head, "NeckPivot", CAT.neck }, { tail, "TailPivot", CAT.tail } } do
		local att = if row[1] then (row[1] :: Instance):FindFirstChild(row[2] :: string) else nil
		local want = CAT.place * CFrame.new(row[3] :: Vector3)
		if att == nil or not att:IsA("Attachment") or ((att :: Attachment).WorldCFrame.Position - want.Position).Magnitude > TOL or (att :: Attachment).WorldCFrame.LookVector:Dot(want.LookVector) < 0.99999 then
			bad(tostring(row[2]) .. " is not at the model point with no turn of its own")
		end
	end
	return problems
end
local function verify(unit: string): { string }
	local kind = KIND[unit]
	if kind == "rig" then
		return verifyRig(unit)
	elseif kind == "stall" then
		return verifyStall()
	end
	return verifyCat()
end

-- ------------------------------------------------------------------------------------------------ the dressing and the hats
local DRESS_STATES = { preopen = { open = false, hal = false }, open = { open = true, hal = false }, halloween = { open = true, hal = true }, after = { open = true, hal = false } }
local function shown(sw: string, open: boolean, hal: boolean): boolean
	if sw == "FieldOpen" then
		return open
	elseif sw == "FieldNotOpen" then
		return not open
	elseif sw == "Halloween" then
		return hal
	elseif sw == "NotHalloween" then
		return not hal
	end
	error("unknown ShowWhen " .. tostring(sw))
end
-- the rule SeasonService applies and d4-90's dress copies: every Map piece with a ShowWhen that does not show is parked (ParkedFrom its path), every parked piece that shows goes home
local function dress(state: string): string
	local st = assert(DRESS_STATES[state], "STATE must be preopen, open, halloween or after")
	local map = workspace.Map
	local atHome, inStore = {}, {}
	for _, d in map:GetDescendants() do
		if d:GetAttribute("ShowWhen") then
			table.insert(atHome, d)
		end
	end
	for _, c in seasonParked():GetChildren() do
		if c:GetAttribute("ShowWhen") then
			table.insert(inStore, c)
		end
	end
	local hidden, revealed = 0, 0
	for _, p in atHome do
		if not shown(p:GetAttribute("ShowWhen") :: string, st.open, st.hal) then
			for _, inst in selfAndDesc(p) do
				assert(#CS:GetTags(inst) == 0, "a swapped piece carries no tag: " .. inst:GetFullName())
			end
			p:SetAttribute("ParkedFrom", "Map/" .. rel(p.Parent :: Instance, map))
			p.Parent = seasonParked()
			hidden += 1
		end
	end
	for _, p in inStore do
		if shown(p:GetAttribute("ShowWhen") :: string, st.open, st.hal) then
			local home: Instance? = map
			for seg in string.gmatch((string.gsub(p:GetAttribute("ParkedFrom") :: string, "^Map/?", "")), "[^/]+") do
				home = if home then home:FindFirstChild(seg) else nil
			end
			assert(home, "unpark: no home for " .. p.Name .. " (" .. tostring(p:GetAttribute("ParkedFrom")) .. ")")
			p.Parent = home
			p:SetAttribute("ParkedFrom", nil)
			revealed += 1
		end
	end
	return `dress {state}: {hidden} pieces parked, {revealed} shown (open {tostring(st.open)}, halloween {tostring(st.hal)})`
end
local function costumeHandle(name: string): BasePart
	local rig = workspace.Map.Hub.People:FindFirstChild(name)
	local hat: Instance? = if rig then rig:FindFirstChild("CostumeHat") else nil
	if not hat then
		for _, c in seasonParked():GetChildren() do
			if c.Name == "CostumeHat" and c:GetAttribute("ParkedFrom") == "Map/Hub/People/" .. name then
				hat = c
				break
			end
		end
	end
	assert(hat, "no CostumeHat for " .. name .. " (neither on the rig nor parked)")
	local handle = (hat :: Instance):FindFirstChild("Handle")
	assert(handle and handle:IsA("BasePart"), name .. "'s CostumeHat has no Handle")
	return handle :: BasePart
end
-- the engine flips a worn or parked costume Handle's CanCollide to true about a second after it goes on or comes off: run this after any Edit-time dress pass (a copy of d5-90's hats mode)
local function hats(): string
	local did, was = {}, {}
	for _, name in HAT_RIGS do
		local h = costumeHandle(name)
		if h.CanCollide then
			h.CanCollide = false
			table.insert(did, name)
		else
			table.insert(was, name)
		end
	end
	task.wait()
	for _, name in HAT_RIGS do
		assert(not costumeHandle(name).CanCollide, name .. "'s Handle did not take CanCollide false")
	end
	return string.format("hats: %d Handle(s) set false (%s); %d already false (%s)", #did, table.concat(did, ", "), #was, table.concat(was, ", "))
end

-- ------------------------------------------------------------------------------------------------ status and the modes
local function status(): string
	local out: { string } = {}
	local ss = SS:FindFirstChild(STAGE)
	table.insert(out, string.format("D413 folk install | stage %s | units registered %d | DevPlayLock %s", if ss then "present" else "empty", #ORDER, tostring(SS:GetAttribute("DevPlayLock"))))
	if workspace:FindFirstChild(TEMP) then
		table.insert(out, "WARNING: workspace." .. TEMP .. " holds " .. #(workspace[TEMP] :: Instance):GetDescendants() .. " instance(s), the scratch of a run that did not finish: destroy it before a publish")
	end
	for _, unit in ORDER do
		local st, why = stateOf(unit)
		local kind = KIND[unit]
		local detail = ""
		if kind == "rig" then
			local spec = RIGS[unit]
			local home = homeOf(spec):FindFirstChild(unit)
			detail = string.format("%s %s: BaseParts %d, unions %d", spec.kind, spec.who, if home then partsIn(home) else 0, if home then unionsIn(home) else 0)
		elseif kind == "stall" then
			local home = seedStall():FindFirstChild("StallBody")
			detail = if home then string.format("union %s at %s", tostring((home :: BasePart).Size), tostring((home :: BasePart).Position)) else "none"
		else
			local home = seedStall():FindFirstChild("Marmalade")
			detail = if home then string.format("model of %d parts", partsIn(home)) else "not standing"
		end
		table.insert(out, string.format("%-10s %-8s %s%s", unit, string.upper(st), detail, if why ~= "" then " | " .. why else ""))
	end
	local tagged = 0
	for _, d in SS:GetDescendants() do
		if #CS:GetTags(d) > 0 then
			tagged += 1
		end
	end
	local hub = workspace.Map.Hub
	table.insert(out, string.format("BaseParts: Map %d, Hub %d; unions: workspace %d; tagged instances under ServerStorage %d (must be 0); SeasonParked %d pieces", partsIn(workspace.Map), partsIn(hub), unionsIn(workspace), tagged, #seasonParked():GetChildren()))
	return table.concat(out, "\n")
end
local function chosen(only: { string }?): { string }
	local list: { string } = {}
	for _, unit in ORDER do
		if only == nil or table.find(only, unit) then
			table.insert(list, unit)
		end
	end
	if only then
		for _, unit in only do
			assert(KIND[unit], "unknown unit " .. tostring(unit) .. ": registered " .. table.concat(ORDER, ", "))
		end
	end
	return list
end
local function buildUnit(unit: string): string
	local kind = KIND[unit]
	if kind == "rig" then
		return buildRig(unit)
	elseif kind == "stall" then
		return stallBuild()
	end
	return catBuild()
end
-- every chosen unit swapped in ONE non-yielding block (a unit that fails rolls itself back, and the block rolls back the units already in), then the settle and the verify of every unit; a problem swaps the whole block back
local function applyUnits(list: { string }): string
	for _, unit in list do
		local st, why = stateOf(unit)
		assert(st == "staged", unit .. " is " .. st .. " (" .. why .. "): apply wants it staged")
	end
	local t0 = os.clock()
	local done: { string } = {}
	local ok, err = pcall(function()
		for _, unit in list do
			swapIn(unit)
			table.insert(done, unit)
		end
	end)
	if not ok then
		for i = #done, 1, -1 do
			swapOut(done[i])
		end
		error(string.format("the swap of %d unit(s) failed and was rolled back: %s", #list, tostring(err)), 0)
	end
	task.wait(SETTLE_SECONDS)
	local problems: { string } = {}
	for _, unit in list do
		local okv, found = pcall(verify, unit)
		if okv then
			for _, p in found :: { string } do
				table.insert(problems, unit .. ": " .. p)
			end
		else
			table.insert(problems, unit .. ": the check itself raised " .. tostring(found))
		end
	end
	if #problems > 0 then
		for i = #list, 1, -1 do
			swapOut(list[i])
		end
		error(string.format("%d unit(s) failed the check and the whole block was swapped back: %s", #list, table.concat(problems, "; ")), 0)
	end
	return string.format("%d unit(s) applied in one block (%s) in %.1f s: the originals are parked whole, the new ones stand, verify clean on every one", #list, table.concat(list, ", "), os.clock() - t0)
end
local function undoUnits(list: { string })
	for _, unit in list do
		local st, why = stateOf(unit)
		assert(st == "applied", unit .. " is " .. st .. " (" .. why .. "): nothing to undo")
	end
	local done: { string } = {}
	local ok, err = pcall(function()
		for i = #list, 1, -1 do
			swapOut(list[i])
			table.insert(done, list[i])
		end
	end)
	if not ok then
		for i = #done, 1, -1 do
			swapIn(done[i])
		end
		error(string.format("the undo failed and was rolled back: %s", tostring(err)), 0)
	end
end
local function guard(mode: string)
	assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
	assert(not RunService:IsRunning(), "Studio is running: this install is Edit-only")
	if mode ~= "status" and mode ~= "models" and mode ~= "verify" then
		local lock = SS:GetAttribute("DevPlayLock")
		assert(lock == nil or (type(lock) == "string" and string.sub(lock, 1, 13) == "world-builder"), "DevPlayLock is held: " .. tostring(lock))
	end
end
-- the model's canon text rebuilt from the pasted registry through decode (tools/d413-pack-folk.mjs prints the same hash from the model file): voxelSize, origin, the palette sorted by key, then each part as name|offset|boxes
local function canonHash(name: string): number
	local m = decode(name)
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
-- snapshot: the digest of what stands at home for each unit, kept under a label (merged into the label's earlier rows); compare: the same read again, unit by unit, against that label (the undo round trip: EQUAL, to the rounding of 0.001)
local function snapshotUnits(label: string, list: { string }): string
	local snaps = (_G :: any).D413Snaps or {}
	local row: { [string]: string } = snaps[label] or {}
	local lines: { string } = {}
	for _, unit in list do
		row[unit] = unitDigest(unit)
		table.insert(lines, string.format("%-10s %s", unit, row[unit]))
	end
	snaps[label] = row
	;(_G :: any).D413Snaps = snaps
	return table.concat(lines, "\n")
end
local function compareUnits(label: string, list: { string }): string
	local snaps = (_G :: any).D413Snaps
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
local function run(mode: string, only: { string }?, state: string?, label: string?): string
	guard(mode)
	local out: { string } = {}
	if mode == "status" then
		return status()
	elseif mode == "hats" then
		return hats()
	elseif mode == "dress" then
		return dress(assert(state, "MODE dress needs STATE"))
	elseif mode == "snapshot" then
		return snapshotUnits(assert(label, "MODE snapshot needs LABEL"), chosen(only))
	elseif mode == "compare" then
		return compareUnits(assert(label, "MODE compare needs LABEL"), chosen(only))
	elseif mode == "models" then
		local names = {}
		for name in MODELS do
			table.insert(names, name)
		end
		table.sort(names)
		for _, name in names do
			table.insert(out, string.format("%s %d %d %d", name, djb2(MODELS[name]), #MODELS[name], if name == "__rig" then 0 else canonHash(name)))
		end
		return table.concat(out, "\n")
	end
	local list = chosen(only)
	if mode == "build" then
		for _, unit in list do
			local st, why = stateOf(unit)
			assert(st == "absent", unit .. " is " .. st .. " (" .. why .. "): build wants the original alone")
			table.insert(out, buildUnit(unit))
		end
	elseif mode == "apply" then
		local todo: { string } = {}
		for _, unit in list do
			local st, why = stateOf(unit)
			assert(st == "absent" or st == "staged" or st == "applied", unit .. " is " .. st .. " (" .. why .. ")")
			if st == "applied" then
				table.insert(out, unit .. " is already applied")
			else
				if st == "absent" then
					table.insert(out, buildUnit(unit))
				end
				table.insert(todo, unit)
			end
		end
		if #todo > 0 then
			table.insert(out, applyUnits(todo))
		end
	elseif mode == "undo" then
		undoUnits(list)
		table.insert(out, string.format("%d unit(s) undone in one block (%s): the originals are home, the new ones are staged", #list, table.concat(list, ", ")))
	elseif mode == "rebuild" then
		local applied: { string } = {}
		for _, unit in list do
			local st, why = stateOf(unit)
			assert(st ~= "bad", unit .. " is bad: " .. why)
			if st == "applied" then
				table.insert(applied, unit)
			end
		end
		if #applied > 0 then
			undoUnits(applied)
			table.insert(out, string.format("undone first (one block): %s", table.concat(applied, ", ")))
			if label then
				table.insert(out, "originals at home, digests kept under " .. label .. ":\n" .. snapshotUnits(label, applied))
			end
		end
		for _, unit in list do
			local staged = stageUnit(NEW, unit, false)
			if staged then
				staged:Destroy()
			end
		end
		pruneStage()
		for _, unit in list do
			table.insert(out, buildUnit(unit))
		end
		table.insert(out, applyUnits(list))
	elseif mode == "verify" then
		for _, unit in list do
			local problems = verify(unit)
			table.insert(out, string.format("%s: %s", unit, if #problems == 0 then "verify clean" else #problems .. " problem(s): " .. table.concat(problems, "; ")))
		end
	else
		error("MODE must be status, models, build, apply, undo, rebuild, verify, hats, dress, snapshot or compare")
	end
	table.insert(out, status())
	return table.concat(out, "\n")
end
local D413Install: { [string]: any } = {}
D413Install.run = run
D413Install.status = status
D413Install.verify = verify
D413Install.state = stateOf
D413Install.digest = digestOf
D413Install.unitDigest = unitDigest
D413Install.RIGS = RIGS
D413Install.ORDER = ORDER
D413Install.snapshot = function(label: string, only: { string }?): string
	return snapshotUnits(label, chosen(only))
end
D413Install.compare = function(label: string, only: { string }?): string
	return compareUnits(label, chosen(only))
end
;(_G :: any).D413Install = D413Install
return run(MODE, ONLY, STATE, LABEL)
