assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-50-template-builder.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1, task item 1 + S4; Edit via execute_luau)
-- The builder of the four client-local people (architecture-v2-drop4-1 B7, World Layout "Templates") as _G.D41B, plus a build into a scratch folder to look at what comes out. The same functions are
-- inside world/d41-90-install.luau (apply), verbatim; this file is where they were made and tried. What a template is:
--   BODY       R15 Blocky from Players:CreateHumanoidModelFromDescription (a HumanoidDescription with body colours and scales only: no catalog ids, no clothing, no real user), the engine's default face decal,
--              the rig's Animate script and the Humanoid removed; an AnimationController with the Animator in its place (Roblox's guidance for NPCs that move by our own code; the Humanoid fallback of B7
--              is in the report if the tracks do not drive these AnimationConstraint rigs)
--   PHYSICS    HumanoidRootPart = PrimaryPart, Anchored; every other BasePart unanchored and Massless; every BasePart CanCollide, CanQuery and CanTouch false (UpperTorso and LowerTorso included)
--   LOOK       one voxel hat of the fair's models (shared-assets/voxel/models/giant-pumpkin: StrawHat, FlatCap, Beret, KnitHat; 0.5-stud boxes, UnionAsync into one Handle, SmoothPlastic) recoloured, welded to
--              the head by an AccessoryRigidConstraint the way the six rigs' hats are (Humanoid:AddAccessory does that, and there is no Humanoid here); the child's hat is built at 0.8 voxel size
--   COSTUME    S4: one Halloween hat per template, an Accessory kept beside the template ("<Template>CostumeHat"), built like the six rigs' CostumeHat twins (d4-30): Handle union, HatAttachment on the head's,
--              AccessoryRigidConstraint to the template's Head.HatAttachment, standing where it is worn on the template; attribute HeadOffset (the handle in the head's space) for a clone
--   ATTRIBUTES FolkTemplate (the FairFolk row id) and PivotAboveFeet (HumanoidRootPart height above the soles)
--   CLEAN      no tag, no script, no AnimSaves, at most 19 BaseParts
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local B: any = {}
local G: any = _G
G.D41B = B

local function hex(h: string): Color3
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16) or 0, tonumber(h:sub(4, 5), 16) or 0, tonumber(h:sub(6, 7), 16) or 0)
end
B.hex = hex

-- the four everyday hats (shared-assets/voxel/models/giant-pumpkin/*.json, as v2-06 pasted them)
local MODEL = {
	StrawHat = [==[{"format":"t-interactive-voxel/1","name":"StrawHat","voxelSize":0.5,"origin":[-1.75,0,-1.75],"palette":{"W":"#8a5a35","H":"#e2c25a"},"parts":[{"name":"StrawHat","size":[7,3,7],"offset":[0,0,0],"boxes":[["H",2,0,0,3,1,7],["H",1,0,1,1,1,5],["H",5,0,1,1,1,5],["H",0,0,2,1,1,3],["H",6,0,2,1,1,3],["W",2,1,2,3,1,3],["H",2,2,2,3,1,3]]}]}]==],
	FlatCap = [==[{"format":"t-interactive-voxel/1","name":"FlatCap","voxelSize":0.5,"origin":[-1.25,0,-1.5],"palette":{"D":"#6e4527","V":"#6f8f3a"},"parts":[{"name":"FlatCap","size":[5,2,6],"offset":[0,0,0],"boxes":[["D",1,0,0,3,1,1],["V",1,0,1,3,2,5],["V",0,0,2,1,2,3],["V",4,0,2,1,2,3],["V",0,1,1,1,1,1],["V",4,1,1,1,1,1],["V",0,1,5,1,1,1],["V",4,1,5,1,1,1]]}]}]==],
	Beret = [==[{"format":"t-interactive-voxel/1","name":"Beret","voxelSize":0.5,"origin":[-1.25,0,-1.25],"palette":{"D":"#6e4527","s":"#9e1c15"},"parts":[{"name":"Beret","size":[5,4,5],"offset":[0,0,0],"boxes":[["D",1,0,1,3,1,3],["s",1,1,0,3,1,5],["s",0,1,1,1,1,3],["s",4,1,1,1,1,3],["s",1,2,1,3,1,3],["D",2,3,2,1,1,1]]}]}]==],
	KnitHat = [==[{"format":"t-interactive-voxel/1","name":"KnitHat","voxelSize":0.5,"origin":[-1,0,-1],"palette":{"C":"#f3e3c3","U":"#c8653a"},"parts":[{"name":"KnitHat","size":[4,4,4],"offset":[0,0,0],"boxes":[["C",0,0,0,4,1,4],["U",0,1,0,4,1,4],["U",1,2,0,2,1,4],["U",0,2,1,1,1,2],["U",3,2,1,1,1,2],["C",1,3,1,2,1,2]]}]}]==],
}
-- the sink of a hat into the head, in the head's space (v2-06): the hat's underside centre sits 0.59 - sink above the head centre (the HatAttachment is 0.59 up)
local SINK = { StrawHat = 0.3, FlatCap = 0.3, Beret = 0.3, KnitHat = 0.35 }

-- The people. skin / shirt (torso and arms) / legs are the HumanoidDescription colours; hat = { model, palette overrides }; costume = { design, colours }; scale = nil | the 0.8 of the child
B.SPECS = {
	{ name = "Rosie", id = "rosie", skin = "#e8b88f", shirt = "#e3699b", legs = "#55607a", hat = { "StrawHat", { H = "#f1dca0", W = "#e3699b" }, "SunHat" }, costume = { "starry", "#e3699b" } },
	{ name = "Bert", id = "bert", skin = "#b57a50", shirt = "#c9a46a", legs = "#6e4527", hat = { "FlatCap", { V = "#4a6fa5", D = "#2f4a73" }, "FlatCap" }, costume = { "ears", "#d9a21b" } },
	{ name = "FolkParent", id = "parent", skin = "#d9a47c", shirt = "#b5532a", legs = "#3f3a33", hat = { "Beret", { s = "#7a3b5e", D = "#c9a13b" }, "Beret" }, costume = { "starry", "#3f7d3a" } },
	{ name = "FolkChild", id = "child", skin = "#f0c9a8", shirt = "#f2c230", legs = "#3b7ec4", hat = { "KnitHat", { U = "#3bb3a3", C = "#f3e3c3" }, "KnitHat" }, costume = { "pumpkin" }, scale = 0.8 },
}

-- boxes -> one Part or one UnionOperation. boxes are { hex, x0, y0, z0, x1, y1, z1 } in the frame's space; the parts live in the scratch folder while UnionAsync runs. Returns the result (Anchored,
-- unparented to the model yet: the caller parents it) and the number of boxes.
function B.fuse(scratch: Instance, name: string, frame: CFrame, boxes: { any }): BasePart
	local ps = {}
	for i, b in boxes do
		local size = Vector3.new(b[5] - b[2], b[6] - b[3], b[7] - b[4])
		local p = Instance.new("Part")
		p.Name = name .. "_Box" .. i
		p.Size = size
		p.CFrame = frame * CFrame.new(Vector3.new(b[2], b[3], b[4]) + size / 2)
		p.Color = hex(b[1])
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.Parent = scratch
		ps[i] = p
	end
	local result: any
	if #ps == 1 then
		result = ps[1]
	else
		local first = table.remove(ps, 1) :: Part
		local ok, union = pcall(function()
			return first:UnionAsync(ps, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
		end)
		assert(ok and union, "UnionAsync failed for " .. name .. ": " .. tostring(union))
		union.UsePartColor = false
		result = union
		first:Destroy()
		for _, p in ps do
			p:Destroy()
		end
	end
	result.Name = name
	result.Anchored = true
	result.Parent = nil
	return result
end

-- a JSON hat model -> boxes in the model's own space (pivot = the model origin = the centre of the hat's underside), palette overrides applied, voxel size scaled by `scale`
local function modelBoxes(json: string, palette: { [string]: string }, scale: number): { any }
	local model = HttpService:JSONDecode(json)
	assert(model.format == "t-interactive-voxel/1", "not a voxel model")
	local vs = model.voxelSize * scale
	local origin = Vector3.new(model.origin[1], model.origin[2], model.origin[3]) * scale
	local pal = {}
	for k, h in model.palette do
		pal[k] = palette[k] or h
	end
	local boxes = {}
	for _, spec in model.parts do
		local partOrigin = origin + Vector3.new(spec.offset[1], spec.offset[2], spec.offset[3]) * vs
		for _, b in spec.boxes do
			local mn = partOrigin + Vector3.new(b[2], b[3], b[4]) * vs
			local mx = mn + Vector3.new(b[5], b[6], b[7]) * vs
			table.insert(boxes, { pal[b[1]] or "#ff00ff", mn.X, mn.Y, mn.Z, mx.X, mx.Y, mx.Z })
		end
	end
	return boxes
end

-- The rig: a HumanoidDescription with body colours (and the child's scale), the engine's default face, no script, no Humanoid, an AnimationController with the Animator, the root as PrimaryPart
function B.makeRig(scratch: Instance, spec: any): Model
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor = hex(spec.skin)
	desc.TorsoColor = hex(spec.shirt)
	desc.LeftArmColor = hex(spec.shirt)
	desc.RightArmColor = hex(spec.shirt)
	desc.LeftLegColor = hex(spec.legs)
	desc.RightLegColor = hex(spec.legs)
	if spec.scale then
		desc.HeightScale = spec.scale
		desc.WidthScale = spec.scale
		desc.DepthScale = spec.scale
		desc.HeadScale = spec.scale
	end
	local rig = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	desc:Destroy()
	rig.Name = spec.name
	rig.Parent = scratch
	for _, d in rig:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	local head = rig:WaitForChild("Head") :: BasePart
	if not head:FindFirstChild("face") then
		local face = Instance.new("Decal")
		face.Name = "face"
		face.Texture = "rbxasset://textures/face.png"
		face.Face = Enum.NormalId.Front
		face.Parent = head
	end
	local hum = rig:FindFirstChildOfClass("Humanoid") :: Humanoid
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	local controller = Instance.new("AnimationController")
	controller.Name = "AnimationController"
	animator.Parent = controller
	controller.Parent = rig
	spec.hipHeight = hum.HipHeight
	hum:Destroy()
	rig.PrimaryPart = rig:WaitForChild("HumanoidRootPart") :: BasePart
	rig:PivotTo(CFrame.new(0, 300, 0))
	return rig
end

-- The everyday hat, welded the way Humanoid:AddAccessory welds one (the Humanoid is gone): the handle stands on the head, its HatAttachment coincides with the head's, an
-- AccessoryRigidConstraint joins them. Returns the Accessory.
function B.wearHat(scratch: Instance, rig: Model, spec: any): Accessory
	local modelName, palette, accName = spec.hat[1], spec.hat[2], spec.hat[3]
	local s = spec.scale or 1
	local boxes = modelBoxes(MODEL[modelName], palette, s)
	local handle = B.fuse(scratch, "Handle", CFrame.identity, boxes)
	handle.Parent = scratch
	local head = rig.Head :: BasePart
	local bodyAtt = head:FindFirstChild("HatAttachment") :: Attachment
	local pose = CFrame.new(0, (0.59 - SINK[modelName]) * s, 0) -- the hat's pivot (centre of the underside) in the head's space
	local relH = CFrame.identity:ToObjectSpace(handle.CFrame) -- the handle in the hat's own space (the boxes were built about the identity)
	handle.CFrame = head.CFrame * pose * relH
	local att = Instance.new("Attachment")
	att.Name = "HatAttachment"
	att.CFrame = relH:Inverse() * pose:Inverse() * bodyAtt.CFrame
	att.Parent = handle
	local rc = Instance.new("RigidConstraint")
	rc.Name = "AccessoryRigidConstraint"
	rc.Attachment0 = att
	rc.Attachment1 = bodyAtt
	rc.Parent = handle
	local acc = Instance.new("Accessory")
	acc.Name = accName
	acc.AccessoryType = Enum.AccessoryType.Hat
	handle.Parent = acc
	acc.Parent = rig
	local drift = (att.WorldPosition - bodyAtt.WorldPosition).Magnitude
	assert(drift < 0.001, "hat attachment drift " .. drift)
	return acc
end

-- Physics and cleanliness, last: the root anchored, every other BasePart unanchored and Massless, no part collides, answers a query or a touch
function B.finishPhysics(rig: Model)
	local root = rig.PrimaryPart :: BasePart
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			if d == root then
				d.Anchored = true
			else
				d.Anchored = false
				d.Massless = true
			end
		end
	end
end

-- HumanoidRootPart height above the lowest sole of the two feet, rest pose (an upright foot's bounding box)
function B.pivotAboveFeet(rig: Model): number
	local root = rig.PrimaryPart :: BasePart
	local low = math.huge
	for _, n in { "LeftFoot", "RightFoot" } do
		local f = rig:FindFirstChild(n) :: BasePart
		low = math.min(low, f.Position.Y - f.Size.Y / 2)
	end
	return root.Position.Y - low
end

-- S4: the Halloween hat. Boxes in the head attachment's space (x right, y up, z back; the head's top is y 0), as d4-30.
local C = { PURPLE = "#6b4c9a", GOLD = "#f2c230", PINK = "#f2b58f", ORANGE = "#ef7d22", PUMPKIN = "#f0841c", RIBS = "#db7100", STEM = "#7a6232", LEAF = "#5c9a3c", FACE = "#ffd35c" }
local function box(l: { any }, col: string, x0: number, y0: number, z0: number, x1: number, y1: number, z1: number)
	table.insert(l, { col, math.min(x0, x1), math.min(y0, y1), math.min(z0, z1), math.max(x0, x1), math.max(y0, y1), math.max(z0, z1) })
end
local DESIGNS: { [string]: (any, string?) -> () } = {
	starry = function(l, col)
		box(l, col :: string, -1.5, -0.3, -1.5, 1.5, 0.2, 1.5) -- brim
		box(l, col :: string, -1, 0.2, -1, 1, 0.7, 1)
		box(l, col :: string, -0.75, 0.7, -0.75, 0.75, 1.2, 0.75)
		box(l, col :: string, -0.5, 1.2, -0.5, 0.5, 1.7, 0.5)
		box(l, col :: string, -0.25, 1.7, -0.25, 0.25, 2.2, 0.25)
		box(l, col :: string, 0.25, 1.9, -0.25, 0.75, 2.4, 0.25) -- the tip flops over to one side
		box(l, C.GOLD, -1.1, 0.2, -1.1, 1.1, 0.45, 1.1) -- band
		box(l, C.GOLD, -0.25, 0.7, -1, 0.25, 1.2, -0.75) -- stars: a dot on the front, one on each side
		box(l, C.GOLD, -1.25, 0.3, -0.25, -1, 0.8, 0.25)
		box(l, C.GOLD, 1, 0.3, -0.25, 1.25, 0.8, 0.25)
		box(l, C.GOLD, -0.25, 1.2, -0.75, 0.25, 1.7, -0.5)
	end,
	ears = function(l, col)
		box(l, col :: string, -0.8, -0.3, -0.8, 0.8, 0.1, -0.6) -- the headband: a ring round the crown of the head
		box(l, col :: string, -0.8, -0.3, 0.6, 0.8, 0.1, 0.8)
		box(l, col :: string, -0.8, -0.3, -0.6, -0.6, 0.1, 0.6)
		box(l, col :: string, 0.6, -0.3, -0.6, 0.8, 0.1, 0.6)
		for _, sgn in { -1, 1 } do -- an ear on each side: three steps up
			local x0 = if sgn < 0 then -1.25 else 0.25
			box(l, col :: string, x0, 0.1, -0.25, x0 + 1, 0.6, 0.25)
			box(l, col :: string, x0 + 0.25, 0.6, -0.25, x0 + 0.75, 1.1, 0.25)
			box(l, col :: string, x0 + 0.375, 1.1, -0.25, x0 + 0.625, 1.35, 0.25)
			box(l, C.PINK, x0 + 0.25, 0.1, -0.35, x0 + 0.75, 0.6, -0.25) -- the inner ear
			box(l, C.PINK, x0 + 0.375, 0.6, -0.35, x0 + 0.625, 0.9, -0.25)
		end
	end,
	pumpkin = function(l)
		box(l, C.RIBS, -0.9, -0.3, -0.9, 0.9, 0.2, 0.9)
		box(l, C.PUMPKIN, -1.1, 0.2, -1.1, 1.1, 1.2, 1.1)
		box(l, C.RIBS, -0.9, 1.2, -0.9, 0.9, 1.7, 0.9)
		box(l, C.STEM, -0.25, 1.7, -0.25, 0.25, 2.2, 0.25)
		box(l, C.LEAF, 0.25, 1.7, -0.25, 0.75, 1.95, 0.25)
		box(l, C.RIBS, -0.6, 0.2, -1.2, -0.45, 1.2, -1.1) -- two ribs, 0.1 proud
		box(l, C.RIBS, 0.45, 0.2, -1.2, 0.6, 1.2, -1.1)
		box(l, C.FACE, -0.45, 0.85, -1.2, -0.15, 1.1, -1.1) -- a friendly face in pale yellow
		box(l, C.FACE, 0.15, 0.85, -1.2, 0.45, 1.1, -1.1)
		box(l, C.FACE, -0.4, 0.4, -1.2, 0.4, 0.55, -1.1)
		box(l, C.FACE, -0.55, 0.55, -1.2, -0.4, 0.7, -1.1)
		box(l, C.FACE, 0.4, 0.55, -1.2, 0.55, 0.7, -1.1)
	end,
}
function B.makeCostumeHat(scratch: Instance, rig: Model, spec: any): Accessory
	local s = spec.scale or 1
	local list: { any } = {}
	DESIGNS[spec.costume[1]](list, spec.costume[2])
	if s ~= 1 then
		for _, b in list do
			for i = 2, 7 do
				b[i] *= s
			end
		end
	end
	local head = rig.Head :: BasePart
	local headAtt = head:FindFirstChild("HatAttachment") :: Attachment
	local attWorld = head.CFrame * headAtt.CFrame
	local frame = CFrame.new(attWorld.Position) * attWorld.Rotation
	local handle = B.fuse(scratch, "Handle", frame, list)
	handle.Parent = scratch
	handle.Anchored = false
	local att = Instance.new("Attachment")
	att.Name = "HatAttachment"
	att.CFrame = handle.CFrame:ToObjectSpace(attWorld)
	att.Parent = handle
	local rc = Instance.new("RigidConstraint")
	rc.Name = "AccessoryRigidConstraint"
	rc.Attachment0 = att
	rc.Attachment1 = headAtt
	rc.Parent = handle
	local acc = Instance.new("Accessory")
	acc.Name = spec.name .. "CostumeHat"
	acc.AccessoryType = Enum.AccessoryType.Hat
	handle.Parent = acc
	acc:SetAttribute("HeadOffset", head.CFrame:ToObjectSpace(handle.CFrame))
	for _, d in acc:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Anchored = false
			d.Massless = true
		end
	end
	local drift = (att.WorldPosition - headAtt.WorldPosition).Magnitude
	assert(drift < 0.001, "costume attachment drift " .. drift)
	acc.Parent = nil
	return acc
end

-- one template, finished and standing with its soles on y 0 at the origin; returns the model and its costume hat (both unparented)
function B.buildTemplate(scratch: Instance, spec: any): (Model, Accessory)
	local rig = B.makeRig(scratch, spec)
	B.wearHat(scratch, rig, spec)
	B.finishPhysics(rig)
	local above = math.floor(B.pivotAboveFeet(rig) * 100 + 0.5) / 100
	rig:SetAttribute("FolkTemplate", spec.id)
	rig:SetAttribute("PivotAboveFeet", above)
	rig:PivotTo(CFrame.new(0, above, 0))
	local costume = B.makeCostumeHat(scratch, rig, spec)
	rig.Parent = nil
	return rig, costume
end

-- the numbers of one template for the report
function B.describe(rig: Model, costume: Accessory?): string
	local parts, unanch, collide, query, touch, massless = 0, 0, 0, 0, 0, 0
	local classes: { [string]: number } = {}
	for _, d in rig:GetDescendants() do
		classes[d.ClassName] = (classes[d.ClassName] or 0) + 1
		if d:IsA("BasePart") then
			parts += 1
			if not d.Anchored then
				unanch += 1
			end
			if d.CanCollide then
				collide += 1
			end
			if d.CanQuery then
				query += 1
			end
			if d.CanTouch then
				touch += 1
			end
			if d.Massless then
				massless += 1
			end
		end
	end
	local tags = {}
	for _, d in rig:GetDescendants() do
		for _, t in CS:GetTags(d) do
			table.insert(tags, d.Name .. ":" .. t)
		end
	end
	for _, t in CS:GetTags(rig) do
		table.insert(tags, "model:" .. t)
	end
	local root = rig.PrimaryPart :: BasePart
	local keys = {}
	for k, v in classes do
		table.insert(keys, k .. "=" .. v)
	end
	table.sort(keys)
	return string.format(
		"%s: %d BaseParts (unanchored %d, massless %d, CanCollide %d, CanQuery %d, CanTouch %d), root %s anchored %s, instances %d, attrs FolkTemplate=%s PivotAboveFeet=%s, tags [%s], scripts %d, humanoid %s, controller %s, costume %s | %s",
		rig.Name, parts, unanch, massless, collide, query, touch, root.Name, tostring(root.Anchored), #rig:GetDescendants(), tostring(rig:GetAttribute("FolkTemplate")), tostring(rig:GetAttribute("PivotAboveFeet")), table.concat(tags, ","),
		#(function() local t = {} for _, d in rig:GetDescendants() do if d:IsA("LuaSourceContainer") then table.insert(t, d) end end return t end)(),
		tostring(rig:FindFirstChildOfClass("Humanoid") ~= nil), tostring(rig:FindFirstChildOfClass("AnimationController") ~= nil),
		if costume then string.format("%s (%d part)", costume.Name, #costume:GetDescendants()) else "none", table.concat(keys, " ")
	)
end

-- the trial: all four into Workspace.WB141Scratch.Templates (this file leaves them there; d41-04 destroys the scratch)
local scratch = workspace:FindFirstChild("WB141Scratch") or Instance.new("Folder")
scratch.Name = "WB141Scratch"
scratch.Parent = workspace
local trial = scratch:FindFirstChild("Templates") or Instance.new("Folder")
trial.Name = "Templates"
trial.Parent = scratch
for _, c in trial:GetChildren() do
	c:Destroy()
end
local out = {}
for _, spec in B.SPECS do
	local rig, costume = B.buildTemplate(scratch, spec)
	rig.Parent = trial
	costume.Parent = trial
	table.insert(out, B.describe(rig, costume))
	table.insert(out, string.format("   hip height %.3f; costume hat handle %s", spec.hipHeight or -1, tostring((costume:FindFirstChild("Handle") :: BasePart).Size)))
end
return table.concat(out, "\n")
