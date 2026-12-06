assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-90-install.luau (world-builder, giant-pumpkin v2 drop 4.1 "The fair comes alive", build step 1; Edit via execute_luau)
-- The 4.1 world install: ONE reversible switch for the world pieces of the 4.1 patch (architecture-v2-drop4-1 World Layout, B7, Tags, Game Master decisions 6 and 7). It never touches Terrain's voxels,
-- Lighting, a script, ServerStorage, the Map's parts or the dressing; it adds no BasePart to the Map (Map stays 827, Hub 199). Covers:
--   torsos   buglist #64: UpperTorso and LowerTorso CanCollide true -> false on Hub.People.Host, Keeper, Fairgoer1, Fairgoer2, Fairgoer3 (report 140 2A.1: true on those five) and, with WITH_FAIRGOER4 = true (the
--            follow-up of report 145: his two rows were true although reports 125 and 140 said false), Fairgoer4: all six rigs. OLD values asserted (true) before the change (world/d41-20-torsos-64.luau read the
--            first ten as true and set them false) and written back by undo (asserted false first). Each rig is handled on its own: both rows true = change, both rows already false = left alone, one of each = an
--            error before anything changes. Use the same flag for apply and undo.
--   hats     buglist #8 of report 141 (follow-up, report 145): the Handle of each of the six Hub rigs' Halloween CostumeHat (UnionOperations that were CanCollide true): on the rig while the Halloween dressing
--            shows it, otherwise in ServerStorage.SeasonParked (ParkedFrom "Map/Hub/People/<rig>"). true -> false, the old value asserted, written back by undo; each rig on its own like the torsos. Nothing else
--            in SeasonParked changes. MEASURED LATER IN THE SAME RUN (d41-99 to d41-102): the engine owns a worn Handle's CanCollide. About one second after a hat goes onto a Humanoid rig (dress "halloween")
--            it is set false, and about one second after the hat comes off (dress "open" or "preopen", or the live SeasonService at runtime) it is set true, whatever was written; a value written while the hat
--            is worn or parked stays until the next attach or detach. So these rows hold in the place as saved only until a dressing pass takes the hats off the rigs again: after any Edit-time dress() run MODE "apply" again
--            (it is idempotent: a Handle already false is left alone). Worn on a rig, a Handle is non-colliding from about one second after the hat goes on, whatever value the place was saved with.
--   people   ReplicatedStorage.Assets.People: the templates Rosie, Bert, FolkParent and FolkChild (R15 Blocky from a HumanoidDescription, AnimationController + Animator, root anchored, every other part
--            unanchored and Massless, no part collides / queries / touches, one voxel hat each, attributes FolkTemplate, PivotAboveFeet and WalkStudsPerSecond (the natural ground speed of the walk 913402848
--            in studs per second, measured in play: 6.68 for the adults, 5.39 for the child; it wins over Balance.Folk.WalkAnimStudsPerSecond as PivotAboveFeet wins over Folk.PivotAboveFeetStuds), no tag) and,
--            beside them, S4's costume hats RosieCostumeHat, BertCostumeHat, FolkParentCostumeHat and FolkChildCostumeHat (see d41-50 for the build, d41-52 and d41-53 for the play test that proved it)
--   faces    ReplicatedStorage.Assets.LanternFaces: copies of the six faces in ServerStorage.Templates.LanternFaces (S4); ServerStorage is not touched
--   marks    the FolkMarks: one Attachment per MarkId named Folk_<MarkId>, tagged FolkMark, attributes MarkId (string) and Kind ("Walk", "Stop", "Gather", "Tend" or "Home"), on the floor part under it
--            (found by a ray from y 8 down, the Hub.People rigs excluded) or on Workspace.Terrain where the ground is bare; WorldCFrame = the feet and the yaw (CFrame.Angles(0, rad(yaw), 0): yaw 0
--            faces -Z, 90 faces -X). 0 parts.
--   MODE "status"   what is there and whether it is right (counts, flags, tags, deviations)
--   MODE "apply"    torsos -> hats -> faces -> people -> marks, each part idempotent (already there and complete = left alone; half there, or there from an older text of this file = an error before anything
--                   changes: run undo first)
--   MODE "undo"     marks -> people -> faces -> hats -> torsos back. Afterwards the Map inventory equals world/d4-1-baseline.json (the inventory records neither CanCollide nor anything outside Map; the T and
--                   X_V marks on Terrain are counted separately: none left)
-- Cache: running this file leaves _G.D41Install; later calls in the same Studio session use `return _G.D41Install.run("undo")`.
-- (The follow-up run of report 145 pasted this file's final text into Studio and then used the cached module for the applies, undos and statuses after it. The "MEASURED LATER IN THE SAME RUN" paragraph under
-- "hats" and this note are comments written after that paste; no code line has changed since.)
local MODE = "status" -- "status" | "apply" | "undo"
local WITH_FAIRGOER4 = true

local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local MAP = workspace:WaitForChild("Map")
local TERRAIN = workspace.Terrain
local TAG = "FolkMark"

-- ---------------------------------------------------------------- data
local TORSO_RIGS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3" }
if WITH_FAIRGOER4 then
	table.insert(TORSO_RIGS, "Fairgoer4")
end
local TORSO_PARTS = { "UpperTorso", "LowerTorso" }

-- { MarkId, x, z, Kind, yaw }: the feet (the floor's y is read from the world), and the yaw in degrees. 83 marks: the 79 of reports 141 and 145 (d41-35 / d41-36 / d41-42 prove them) and, from fix round 3
-- (report 159, the playtester's report 154 issue #2), four edge marks X_B1e, X_B1t, X_V2ae and X_V2at: on each of the two field legs X_B1 > X_V4 and X_V2a > X_V2b whose floor steps from the FieldPath slab's top (y 1.0) down
-- to the bare Terrain (y 0.02) partway along, an "e" mark on the slab's top edge (0.01 stud inside it, so that the ray hits the slab) and a "t" mark on the Terrain just beyond it toward the leg's far end, so that
-- FolkRules.poseAt's straight feet-height interpolation between marks no longer spans the step. The t marks stand 1.02 to 1.03 studs beyond the slab's face, not 0.5: the table-2 proof's BODY test (a 2 x 5 x 2 block,
-- half width 1.0, lifted 0.6 above the higher end) fails the leg that ends on a t mark nearer than 1.0 to the face (d41-169 first run, d41-170). d41-165 reads the edges, d41-166 checks the first four
-- positions, d41-167 and d41-171 load this table into the cached module, d41-168 reads the marks back, d41-169 proves the legs.
local MARKS = {
	{ "C2", 19, -38, "Gather", -144.6 }, -- moved from (26, -9) by the follow-up of report 145 (item 3): out of frame in every weigh-in shot, see d41-72
	{ "C5", 46.5, 22, "Gather", 1.3 },
	{ "C6", 49, 25.5, "Gather", 6.7 },
	{ "C7", 59, 32, "Gather", 22.1 },
	{ "C8", 62, 35, "Gather", 24.6 },
	{ "C9", 54.5, -30.5, "Gather", 164.4 },
	{ "C10", 58.5, -32.5, "Gather", 159 },
	{ "N1", -30, -41.5, "Walk", -90 },
	{ "N2", -22, -41.5, "Stop", 0 },
	{ "N3", 3, -41.5, "Walk", -90 },
	{ "N4", 28, -41.5, "Walk", -90 },
	{ "N5", 43, -41.5, "Stop", 0 },
	{ "N6", 43, -31, "Walk", 90 },
	{ "N7", 18, -31, "Walk", 90 },
	{ "N8", -7, -31, "Walk", 90 },
	{ "N9", -30, -31, "Walk", 0 },
	{ "P1", -28, -12, "Walk", -180 },
	{ "P2", -28, -3.5, "Stop", 90 },
	{ "P3", -28, 8, "Walk", -90 },
	{ "P4", -10, 8, "Walk", 0 },
	{ "P5", -10, -12, "Walk", 90 },
	{ "S1", -30, 41.5, "Walk", -90 },
	{ "S2", -6, 41.5, "Stop", 180 },
	{ "S3", 18, 41.5, "Walk", -90 },
	{ "S4", 43, 41.5, "Stop", 180 },
	{ "S5", 43, 31, "Walk", 90 },
	{ "S6", 18, 31, "Walk", 90 },
	{ "S7", -7, 31, "Walk", 90 },
	{ "S8", -30, 31, "Walk", -180 },
	{ "F1", 34, 20, "Walk", -125 },
	{ "F2", 44, 27, "Stop", -4 },
	{ "F3", 54, 34, "Walk", 125.5 },
	{ "F4", 47, 39, "Walk", 49.4 },
	{ "F5", 40, 33, "Walk", 45 },
	{ "F6", 34, 27, "Walk", 0 },
	{ "R1", 89, -62, "Stop", 0 },
	{ "R2", 89, -92, "Walk", 0 },
	{ "R3", 89, -122, "Walk", 0 },
	{ "R4", 89, -140, "Walk", 0 },
	{ "R5", 91.5, -140, "Walk", 180 },
	{ "R6", 91.5, -122, "Walk", 180 },
	{ "R7", 91.5, -92, "Walk", 180 },
	{ "R8", 91.5, -62, "Walk", 180 },
	{ "T4W", 102, -165, "Tend", -90 },
	{ "T5W", 132, -165, "Tend", -90 },
	{ "T2R", 146, -115, "Tend", 0 },
	{ "T3R", 176, -115, "Tend", 0 },
	{ "T6R", 176, -179, "Tend", 180 },
	{ "H_BOARD", -12.5, -45.5, "Home", 69.4 },
	{ "H_FERN", 58, 14, "Home", 90 },
	{ "H_THEO", 58, 20, "Home", 90 },
	{ "H_MABEL", 58, 26, "Home", 90 },
	{ "X_N1W", -44, -41.5, "Stop", 0 },
	{ "X_S1W", -44, 41.5, "Stop", 180 },
	{ "X_E1", 60, -41.5, "Walk", -90 },
	{ "X_E2", 77, -41.5, "Walk", -74.9 },
	{ "X_E3", 90, -45, "Walk", 0 },
	{ "X_G1", 90, -56, "Walk", 9.5 },
	{ "X_F4S4", 45, 40.25, "Walk", 122 },
	{ "X_S8P3", -29, 19.5, "Walk", -5 },
	{ "X_P1N9", -20, -25, "Walk", 59 },
	{ "X_C2N3", 14, -25, "Walk", 33.7 },
	{ "X_N3HB", -12.5, -41.5, "Walk", 0 },
	{ "X_N6C7", -9, -10, "Walk", 175.5 },
	{ "X_N6C7b", -10.5, 9, "Walk", 175.7 },
	{ "X_N6C7c", -12, 29, "Walk", -111.8 },
	{ "X_Y1", 50, 30.5, "Walk", 94.1 },
	{ "X_Y2", 52, -36.4, "Walk", -57.5 },
	{ "X_B1", 94, -148, "Walk", -15.5 },
	{ "X_B1e", 94.83, -150.99, "Walk", -15.5 }, -- fix round 3: on the BedWalk's top edge (its south face is z -151), on the line X_B1 > X_V4; floor y 1.0
	{ "X_B1t", 95.12, -152.03, "Walk", -15.5 }, -- fix round 3: on the Terrain 1.03 studs beyond the edge on the line toward X_V4 (1.08 from X_B1e); floor y 0.02. First placed 0.5 stud on (94.96, -151.47): the proof's BODY test then failed the leg that ends on it (d41-170)
	{ "X_V4", 96.5, -157, "Walk", -34.5 },
	{ "X_V5a", 96.5, -180.4, "Walk", -90 },
	{ "X_V5b", 113.5, -180.4, "Walk", -90 },
	{ "X_B2", 131, -180.4, "Walk", -176.3 },
	{ "X_V6", 156, -180.4, "Walk", -94 },
	{ "X_V2a", 92.5, -85, "Walk", -90 },
	{ "X_V2ae", 93.99, -85, "Walk", -90 }, -- fix round 3: on the FieldPath's top edge (its east face is x 94), on the line X_V2a > X_V2b; floor y 1.0
	{ "X_V2at", 95.02, -85, "Walk", -90 }, -- fix round 3: on the Terrain 1.02 studs beyond the edge on the line toward X_V2b (1.03 from X_V2ae); floor y 0.02. First placed 0.5 stud on (94.49, -85): BODY, as for X_B1t
	{ "X_V2b", 101, -85, "Walk", -90 },
	{ "X_V2c", 127, -85, "Walk", -51.7 },
	{ "X_V2", 146, -100, "Walk", 0 },
	{ "X_V3", 174, -100, "Walk", -7.6 },
}

-- ---------------------------------------------------------------- the template builder (d41-50, verbatim except pivotAboveFeet, which measures the lowest corner of each foot as d41-53 did in play)
local B: any = {}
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

-- The people. skin / shirt (torso and arms) / legs are the HumanoidDescription colours; hat = { model, palette overrides, accessory name }; costume = { design, colour }; scale = nil | the 0.8 of the child;
-- pivot = PivotAboveFeet, the root's height above the lowest sole while the rig is animated, measured in play by d41-53 (Idle, 4 s: 3.185 and 2.567; the six Hub rigs 3.191, d41-55) and rounded to 0.01.
-- (The bare rest pose measures 3.19 and 2.55 here; the child's Idle pose stands 0.017 taller on its legs, and the animated value is the one that matters.)
-- walk = WalkStudsPerSecond, the natural ground speed of the walk 913402848 at AdjustSpeed 1 (a planted foot does not slide), measured in play by d41-53: 6.68 studs/s for the adults, 5.39 for the 0.8 child (report 141 2.3).
B.SPECS = {
	{ name = "Rosie", id = "rosie", pivot = 3.19, walk = 6.68, skin = "#e8b88f", shirt = "#e3699b", legs = "#55607a", hat = { "StrawHat", { H = "#f1dca0", W = "#e3699b" }, "SunHat" }, costume = { "starry", "#e3699b" } },
	{ name = "Bert", id = "bert", pivot = 3.19, walk = 6.68, skin = "#b57a50", shirt = "#c9a46a", legs = "#6e4527", hat = { "FlatCap", { V = "#4a6fa5", D = "#2f4a73" }, "FlatCap" }, costume = { "ears", "#d9a21b" } },
	{ name = "FolkParent", id = "parent", pivot = 3.19, walk = 6.68, skin = "#d9a47c", shirt = "#b5532a", legs = "#3f3a33", hat = { "Beret", { s = "#7a3b5e", D = "#c9a13b" }, "Beret" }, costume = { "starry", "#3f7d3a" } },
	{ name = "FolkChild", id = "child", pivot = 2.57, walk = 5.39, skin = "#f0c9a8", shirt = "#f2c230", legs = "#3b7ec4", hat = { "KnitHat", { U = "#3bb3a3", C = "#f3e3c3" }, "KnitHat" }, costume = { "pumpkin" }, scale = 0.8 },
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

-- HumanoidRootPart height above the lowest sole (the lowest bounding-box corner of the two feet), rest pose. The Idle track does not change it (d41-53: 3.185 / 2.566 in 181 frames of Idle, the
-- six Hub rigs 3.191 in 90): the soles are on the floor at this value. (Report 140's 3.03 is the distance from the root to the foot PART'S CENTRE: floor + 3.03 sinks the soles 0.157.)
function B.pivotAboveFeet(rig: Model): number
	local root = rig.PrimaryPart :: BasePart
	local low = math.huge
	for _, n in { "LeftFoot", "RightFoot" } do
		local f = rig:FindFirstChild(n) :: BasePart
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					low = math.min(low, f.CFrame:PointToWorldSpace(Vector3.new(sx * f.Size.X / 2, sy * f.Size.Y / 2, sz * f.Size.Z / 2)).Y)
				end
			end
		end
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
	local rest = B.pivotAboveFeet(rig)
	assert(math.abs(rest - spec.pivot) < 0.03, `{spec.name}: the rest pose measures {rest}, the animated PivotAboveFeet is {spec.pivot}: the rig changed`)
	rig:SetAttribute("FolkTemplate", spec.id)
	rig:SetAttribute("PivotAboveFeet", spec.pivot)
	rig:SetAttribute("WalkStudsPerSecond", spec.walk)
	rig:PivotTo(CFrame.new(0, rest, 0))
	local costume = B.makeCostumeHat(scratch, rig, spec)
	rig.Parent = nil
	return rig, costume
end

-- ---------------------------------------------------------------- helpers
local function solids(): RaycastParams
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local ex: { Instance } = {}
	local people = MAP.Hub:FindFirstChild("People")
	if people then
		table.insert(ex, people)
	end
	p.FilterDescendantsInstances = ex
	p.RespectCanCollide = true
	return p
end
local function floorAt(x: number, z: number): (Vector3, Instance)
	local r = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -20, 0), solids())
	assert(r, `no floor under ({x}, {z})`)
	return r.Position, r.Instance
end
local function assets(): Folder
	return RS:WaitForChild("Assets") :: Folder
end
local function marksNow(): { Attachment }
	local t = {}
	for _, inst in CS:GetTagged(TAG) do
		if inst:IsA("Attachment") and string.sub(inst.Name, 1, 5) == "Folk_" then
			table.insert(t, inst)
		end
	end
	return t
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
local function tagsUnder(root: Instance): { string }
	local t = {}
	local list = root:GetDescendants()
	table.insert(list, 1, root)
	for _, d in list do
		for _, tag in CS:GetTags(d) do
			table.insert(t, d:GetFullName() .. " [" .. tag .. "]")
		end
	end
	return t
end
-- one rig's two torso rows: "true" (both collide: the old value), "false" (both off) or "mixed"
local function torsoRig(name: string): string
	local rig = MAP.Hub.People:FindFirstChild(name) :: Model
	assert(rig, name .. " not found")
	local nTrue = 0
	for _, pn in TORSO_PARTS do
		local p = rig:FindFirstChild(pn) :: BasePart
		assert(p, name .. "." .. pn .. " not found")
		if p.CanCollide then
			nTrue += 1
		end
	end
	return if nTrue == #TORSO_PARTS then "true" elseif nTrue == 0 then "false" else "mixed"
end
-- every rig in TORSO_RIGS from `from` to `to` (both "true"/"false"); a rig already at `to` is left alone; a mixed rig is an error before anything changes
local function moveTorsos(from: string, to: string): string
	local todo, done = {}, {}
	for _, name in TORSO_RIGS do
		local s = torsoRig(name)
		assert(s ~= "mixed", `torsos: {name} has one row true and one false; nothing changed`)
		table.insert(if s == from then todo else done, name)
	end
	for _, name in todo do
		for _, pn in TORSO_PARTS do
			(MAP.Hub.People[name][pn] :: BasePart).CanCollide = (to == "true")
		end
	end
	task.wait()
	for _, name in todo do
		assert(torsoRig(name) == to, `torsos: {name} did not take CanCollide {to}`)
	end
	return `torsos: {#todo * #TORSO_PARTS} rows {from} -> {to} ({table.concat(todo, ", ")}); {#done} rig(s) already {to} ({table.concat(done, ", ")})`
end

-- the six costume hats (report 141 issue #8): the Handle of each rig's CostumeHat, on the rig while a dressing shows it, else the parked one whose ParkedFrom names the rig
local HAT_RIGS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" }
local function costumeHandle(name: string): BasePart
	local rig = MAP.Hub.People:FindFirstChild(name)
	local hat: Instance? = if rig then rig:FindFirstChild("CostumeHat") else nil
	if not hat then
		local parked = SS:FindFirstChild("SeasonParked")
		if parked then
			for _, c in parked:GetChildren() do
				if c.Name == "CostumeHat" and c:GetAttribute("ParkedFrom") == "Map/Hub/People/" .. name then
					hat = c
					break
				end
			end
		end
	end
	assert(hat, "no CostumeHat for " .. name .. " (neither on the rig nor parked)")
	local handle = (hat :: Instance):FindFirstChild("Handle")
	assert(handle and handle:IsA("BasePart"), name .. "'s CostumeHat has no Handle")
	return handle :: BasePart
end
local function hatRig(name: string): string
	return if costumeHandle(name).CanCollide then "true" else "false"
end
-- every rig's Handle from `from` to `to` ("true" or "false"); a Handle already at `to` is left alone
local function moveHats(from: string, to: string): string
	local todo, done = {}, {}
	for _, name in HAT_RIGS do
		table.insert(if hatRig(name) == from then todo else done, name)
	end
	for _, name in todo do
		costumeHandle(name).CanCollide = (to == "true")
	end
	task.wait()
	for _, name in todo do
		assert(hatRig(name) == to, `hats: {name}'s Handle did not take CanCollide {to}`)
	end
	return `hats: {#todo} Handle(s) {from} -> {to} ({table.concat(todo, ", ")}); {#done} already {to} ({table.concat(done, ", ")})`
end

-- ---------------------------------------------------------------- APPLY
local function applyTorsos(): string
	return moveTorsos("true", "false")
end
local function applyHats(): string
	return moveHats("true", "false")
end

local function applyFaces(): string
	local a = assets()
	local have = a:FindFirstChild("LanternFaces")
	local src = SS:WaitForChild("Templates"):WaitForChild("LanternFaces")
	if have then
		assert(#have:GetChildren() == #src:GetChildren(), "Assets.LanternFaces exists but is not complete: run undo")
		return `faces: already there ({#have:GetChildren()})`
	end
	local f = Instance.new("Folder")
	f.Name = "LanternFaces"
	for _, face in src:GetChildren() do
		face:Clone().Parent = f
	end
	f.Parent = a
	assert(#f:GetChildren() == 6 and #tagsUnder(f) == 0, "LanternFaces copy is wrong")
	return `faces: Assets.LanternFaces has {#f:GetChildren()} copies ({partsIn(f)} parts); ServerStorage untouched`
end

local function applyPeople(): string
	local a = assets()
	local have = a:FindFirstChild("People")
	if have then
		assert(#have:GetChildren() == #B.SPECS * 2, "Assets.People exists but is not complete: run undo")
		for _, spec in B.SPECS do
			local m = have:FindFirstChild(spec.name)
			assert(m and m:GetAttribute("PivotAboveFeet") == spec.pivot and m:GetAttribute("WalkStudsPerSecond") == spec.walk, `Assets.People.{spec.name} is from an older text of this file (PivotAboveFeet or WalkStudsPerSecond differs): run undo first`)
		end
		return `people: already there ({#have:GetChildren()} children)`
	end
	local scratch = Instance.new("Folder")
	scratch.Name = "WB141Build"
	scratch.Parent = workspace
	local folder = Instance.new("Folder")
	folder.Name = "People"
	local lines = {}
	local ok, err = pcall(function()
		for _, spec in B.SPECS do
			local rig, costume = B.buildTemplate(scratch, spec)
			rig.Parent = folder
			costume.Parent = folder
			table.insert(lines, `{spec.name} {partsIn(rig)} parts, PivotAboveFeet {rig:GetAttribute("PivotAboveFeet")}, WalkStudsPerSecond {rig:GetAttribute("WalkStudsPerSecond")}, {costume.Name}`)
		end
	end)
	scratch:Destroy()
	assert(ok, "people: build failed: " .. tostring(err))
	folder.Parent = a
	assert(#tagsUnder(folder) == 0, "people: a tag under Assets.People")
	return "people: " .. table.concat(lines, "; ")
end

local function applyMarks(): string
	local have = marksNow()
	if #have > 0 then
		assert(#have == #MARKS, `marks: {#have} of {#MARKS} exist: run undo`)
		local want: { [string]: any } = {}
		for _, row in MARKS do
			want[row[1]] = row
		end
		for _, att in have do
			local row = want[tostring(att:GetAttribute("MarkId"))]
			assert(row, `marks: {att.Name} is not in this file's table: run undo first`)
			local wcf = att.WorldCFrame
			local yaw = math.deg(math.atan2(-wcf.LookVector.X, -wcf.LookVector.Z))
			local dyaw = math.abs(((yaw - row[5] + 540) % 360) - 180)
			assert(math.abs(wcf.X - row[2]) < 0.01 and math.abs(wcf.Z - row[3]) < 0.01 and dyaw < 0.06 and att:GetAttribute("Kind") == row[4], `marks: {row[1]} differs from this file's table (an older text of this file put it elsewhere): run undo first`)
		end
		return `marks: already there ({#have}, all as this file's table says)`
	end
	local seen: { [string]: boolean } = {}
	local onTerrain = 0
	for _, row in MARKS do
		local id, x, z, kind, yaw = row[1], row[2], row[3], row[4], row[5]
		assert(not seen[id], "duplicate MarkId " .. id)
		seen[id] = true
		local pos, hit = floorAt(x, z)
		local parent: Instance = if hit:IsA("Terrain") then TERRAIN else hit
		assert(parent == TERRAIN or parent:IsDescendantOf(MAP), `floor under {id} is {hit:GetFullName()}`)
		local att = Instance.new("Attachment")
		att.Name = "Folk_" .. id
		att.Parent = parent
		att.WorldCFrame = CFrame.new(x, math.floor(pos.Y * 100 + 0.5) / 100, z) * CFrame.Angles(0, math.rad(yaw), 0)
		att:SetAttribute("MarkId", id)
		att:SetAttribute("Kind", kind)
		CS:AddTag(att, TAG)
		if parent == TERRAIN then
			onTerrain += 1
		end
	end
	local now = marksNow()
	assert(#now == #MARKS, `marks: {#now} tagged, expected {#MARKS}`)
	return `marks: {#MARKS} FolkMark attachments ({onTerrain} on Workspace.Terrain, {#MARKS - onTerrain} on Map floor parts)`
end

-- ---------------------------------------------------------------- UNDO
local function undoMarks(): string
	local list = marksNow()
	for _, inst in list do
		inst:Destroy()
	end
	local left = marksNow()
	assert(#left == 0, "marks left: " .. #left)
	return `marks: {#list} destroyed`
end
local function undoFolder(name: string): string
	local f = assets():FindFirstChild(name)
	if f then
		local n = #f:GetChildren()
		f:Destroy()
		return `{name}: destroyed ({n} children)`
	end
	return `{name}: not there`
end
local function undoTorsos(): string
	return moveTorsos("false", "true")
end
local function undoHats(): string
	return moveHats("false", "true")
end

-- ---------------------------------------------------------------- status
local function status(): string
	local out = {}
	-- torsos
	local rows = {}
	for _, name in { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" } do
		local rig = MAP.Hub.People:FindFirstChild(name)
		table.insert(rows, `{name} {tostring(rig and (rig.UpperTorso :: BasePart).CanCollide)}/{tostring(rig and (rig.LowerTorso :: BasePart).CanCollide)}`)
	end
	table.insert(out, "torsos CanCollide (upper/lower): " .. table.concat(rows, ", "))
	local hrows = {}
	for _, name in HAT_RIGS do
		local ok, st = pcall(hatRig, name)
		table.insert(hrows, `{name} {if ok then st else "MISSING"}`)
	end
	table.insert(out, "costume hat Handles CanCollide: " .. table.concat(hrows, ", "))
	-- people
	local people = assets():FindFirstChild("People")
	if people then
		for _, c in people:GetChildren() do
			if c:IsA("Model") then
				local n, anch, coll, query, touch, massless = 0, 0, 0, 0, 0, 0
				for _, d in c:GetDescendants() do
					if d:IsA("BasePart") then
						n += 1
						anch += if d.Anchored then 1 else 0
						coll += if d.CanCollide then 1 else 0
						query += if d.CanQuery then 1 else 0
						touch += if d.CanTouch then 1 else 0
						massless += if d.Massless then 1 else 0
					end
				end
				local root = c.PrimaryPart
				table.insert(out, `{c.Name}: {n} BaseParts, anchored {anch} (the root {tostring(root and root.Anchored)}), massless {massless}, CanCollide {coll}, CanQuery {query}, CanTouch {touch}; AnimationController {tostring(c:FindFirstChildOfClass("AnimationController") ~= nil)}, Humanoid {tostring(c:FindFirstChildOfClass("Humanoid") ~= nil)}; FolkTemplate {tostring(c:GetAttribute("FolkTemplate"))}, PivotAboveFeet {tostring(c:GetAttribute("PivotAboveFeet"))}, WalkStudsPerSecond {tostring(c:GetAttribute("WalkStudsPerSecond"))}; tags {#tagsUnder(c)}`)
			else
				table.insert(out, `{c.Name} ({c.ClassName}): {partsIn(c)} part, HeadOffset {tostring(c:GetAttribute("HeadOffset") ~= nil)}, tags {#tagsUnder(c)}`)
			end
		end
	else
		table.insert(out, "Assets.People: not there")
	end
	local faces = assets():FindFirstChild("LanternFaces")
	table.insert(out, "Assets.LanternFaces: " .. (if faces then `{#faces:GetChildren()} copies, tags {#tagsUnder(faces)}` else "not there"))
	-- marks
	local list = marksNow()
	local byKind: { [string]: number } = {}
	local terrainN, worst, bad = 0, 0, {}
	local terrainIds: { string } = {}
	local want: { [string]: any } = {}
	for _, row in MARKS do
		want[row[1]] = row
	end
	local ids: { [string]: boolean } = {}
	for _, att in list do
		local id = att:GetAttribute("MarkId") :: string?
		local kind = att:GetAttribute("Kind") :: string?
		if id == nil or kind == nil or string.sub(att.Name, 6) ~= id or ids[id] then
			table.insert(bad, att:GetFullName())
		else
			ids[id] = true
			byKind[kind] = (byKind[kind] or 0) + 1
			local row = want[id]
			if row then
				local wcf = att.WorldCFrame
				local lx, lz = wcf.LookVector.X, wcf.LookVector.Z
				local yaw = math.deg(math.atan2(-lx, -lz))
				local dyaw = math.abs(((yaw - row[5] + 540) % 360) - 180)
				worst = math.max(worst, math.sqrt((wcf.Position.X - row[2]) ^ 2 + (wcf.Position.Z - row[3]) ^ 2), dyaw / 100)
				if kind ~= row[4] then
					table.insert(bad, id .. " kind")
				end
			else
				table.insert(bad, id .. " not in the table")
			end
		end
		if att.Parent == TERRAIN then
			terrainN += 1
			table.insert(terrainIds, tostring(att:GetAttribute("MarkId")))
		end
	end
	table.sort(terrainIds)
	local kt = {}
	for k, v in byKind do
		table.insert(kt, k .. "=" .. v)
	end
	table.sort(kt)
	table.insert(out, `FolkMark: {#list} tagged of {#MARKS} (Terrain {terrainN}: {table.concat(terrainIds, " ")}); kinds {table.concat(kt, " ")}; worst deviation {string.format("%.4f", worst)}; problems [{table.concat(bad, ", "):sub(1, 200)}]`)
	-- totals
	local mapParts, hubParts = partsIn(MAP), partsIn(MAP.Hub)
	local rsTags, ssTags = tagsUnder(RS), tagsUnder(SS)
	table.insert(out, `BaseParts: Map {mapParts}, Hub {hubParts}; FairNpc tagged {#CS:GetTagged("FairNpc")}; tags under ReplicatedStorage {#rsTags}, under ServerStorage {#ssTags}`)
	return table.concat(out, "\n")
end

local D41Install = {}
function D41Install.run(mode: string): string
	-- RETIRED (Drop 5 step 0, rebase 185 World Layout 3): once world/d5-90-install.luau MODE "finalize41" has run, Workspace.Map carries D41Install = "final". apply and undo then REFUSE: an undo
	-- would delete the FolkMarks, Assets.People and Assets.LanternFaces the live game needs, and an apply would write the six rigs' torso rows (#64) that the engine undoes on load (Main's collision
	-- groups fix #64 at runtime now). status still works; the hat rows live on in d5-90 MODE "hats". (Added after the file's last run; no other line changed.)
	if mode ~= "status" and MAP:GetAttribute("D41Install") == "final" then
		error("d41-90 REFUSED: this install was finalized (Map attribute D41Install = final); apply and undo are retired and changed nothing. Use MODE status, or world/d5-90-install.luau (MODE hats for the hat rows).", 0)
	end
	if mode == "status" then
		return status()
	elseif mode == "apply" then
		local out = { applyTorsos(), applyHats(), applyFaces(), applyPeople(), applyMarks() }
		return table.concat(out, "\n") .. "\n" .. status()
	elseif mode == "undo" then
		local out = { undoMarks(), undoFolder("People"), undoFolder("LanternFaces"), undoHats(), undoTorsos() }
		return table.concat(out, "\n") .. "\n" .. status()
	end
	error("MODE must be status, apply or undo")
end
D41Install.status = status
D41Install.MARKS = MARKS
D41Install.SPECS = B.SPECS
;(_G :: any).D41Install = D41Install
return D41Install.run(MODE)
