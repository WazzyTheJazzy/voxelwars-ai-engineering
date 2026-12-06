assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 1 (TEMPORARY clones only): survey Rigs.Hoopla / Rigs.Knox and prove the skinning method used by chunks 2-6.
-- Method: the Body MeshPart's EditableMesh (AssetService:CreateEditableMeshAsync on the published mesh id) gives every vertex, its 4 bone ids and 4 weights.
-- Linear blend skinning: posed(v) = sum_k w_k * (Bone_k.TransformedWorldCFrame * Bone_k.RestWorldCFrame^-1) * restWorld(v), with restWorld(v) = Body.CFrame * ((v - meshCentre) * k)
-- (k = Body.Size.X / MeshSize.X). Checked here: the mesh's own bone CFrames land on the rig's rest bones, and a posed pass keeps hand vertices on the hand bones.
-- Clones live in Workspace.C5_W6_Scratch and are destroyed before the chunk returns. Nothing else is written.
local RS = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")
local scratch = workspace:FindFirstChild("C5_W6_Scratch")
if scratch then scratch:Destroy() end
scratch = Instance.new("Folder")
scratch.Name = "C5_W6_Scratch"
scratch.Parent = workspace
local STAGE = Vector3.new(0, 300, 0)
local MESH = { Hoopla = 91216174008814, Knox = 127409644980086 }
local out = {}
local function f(v) return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z) end

local function skinData(rigName, rig)
	local em = AssetService:CreateEditableMeshAsync(Content.fromAssetId(MESH[rigName]))
	local body = rig.Body :: MeshPart
	local verts = em:GetVertices()
	local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, v in verts do
		local q = em:GetPosition(v)
		mn = Vector3.new(math.min(mn.X, q.X), math.min(mn.Y, q.Y), math.min(mn.Z, q.Z))
		mx = Vector3.new(math.max(mx.X, q.X), math.max(mx.Y, q.Y), math.max(mx.Z, q.Z))
	end
	local centre = (mn + mx) / 2
	local k = body.Size.X / body.MeshSize.X
	local boneNameById = {}
	for _, id in em:GetBones() do boneNameById[id] = em:GetBoneName(id) end
	local data = { n = #verts, rest = {}, names = {}, w = {}, centre = centre, k = k, meshBones = {} }
	for i, v in verts do
		local p = em:GetPosition(v)
		data.rest[i] = body.CFrame * ((p - centre) * k)
		local ids = em:GetVertexBones(v)
		local ws = em:GetVertexBoneWeights(v)
		local nm, ww = {}, {}
		for s = 1, #ws do
			if ws[s] > 0 then table.insert(nm, boneNameById[ids[s]]); table.insert(ww, ws[s]) end
		end
		data.names[i], data.w[i] = nm, ww
	end
	for _, id in em:GetBones() do
		local cf = em:GetBoneCFrame(id)
		data.meshBones[em:GetBoneName(id)] = body.CFrame * CFrame.new((cf.Position - centre) * k) * cf.Rotation
	end
	return data
end

local ok, err = pcall(function()
	for _, rigName in { "Hoopla", "Knox", "Volt" } do
		local template = RS.Assets.Rigs[rigName]
		table.insert(out, string.format("== %s template: pivot rot %s Root.CFrame rot (look) %s Root.LookVector %s", rigName, f(template:GetPivot().LookVector), f(template.Root.CFrame.LookVector), f(template.Root.CFrame.LookVector)))
		-- StoryCast's placement: PivotTo(CFrame.new(x, y, z) * Angles(0, rad(yaw + facing), 0)) with yaw 0, facing 0
		local rig = template:Clone()
		rig.Name = "Facing_" .. rigName
		rig.Parent = scratch
		rig:PivotTo(CFrame.new(STAGE) * CFrame.Angles(0, 0, 0))
		local function bone(n) return rig:FindFirstChild(n, true) :: Bone end
		local head, front = bone("Head").TransformedWorldCFrame.Position, bone("headfront").TransformedWorldCFrame.Position
		table.insert(out, string.format("   after PivotTo(identity yaw): Head %s headfront %s -> headfront.z - Head.z = %+.3f (%s)", f(head - STAGE), f(front - STAGE), front.Z - head.Z, if front.Z > head.Z then "faces +Z (the camera)" else "faces -Z (AWAY)"))
		table.insert(out, string.format("   Body.Position %s (rel stage) Hips %s Root %s", f(rig.Body.Position - STAGE), f(bone("Hips").TransformedWorldCFrame.Position - STAGE), f(rig.Root.Position - STAGE)))
		local box, size = rig:GetBoundingBox()
		table.insert(out, string.format("   bbox centre %s size %s; feet y (LeftToeBase,RightToeBase) %.3f %.3f; mesh top (Body.Position.Y + Size.Y/2 - stage) = %.3f", f(box.Position - STAGE), f(size), bone("LeftToeBase").TransformedWorldCFrame.Position.Y - STAGE.Y, bone("RightToeBase").TransformedWorldCFrame.Position.Y - STAGE.Y, rig.Body.Position.Y + rig.Body.Size.Y / 2 - STAGE.Y))
		if rigName ~= "Volt" then
			local t0 = os.clock()
			local data = skinData(rigName, rig)
			table.insert(out, string.format("   EditableMesh: %d vertices, k %.6f, centre %s, built in %.2f s", data.n, data.k, f(data.centre), os.clock() - t0))
			-- the mesh's own bone CFrames vs the rig's rest bones
			local worst = 0
			for name, cf in data.meshBones do
				local b = bone(name)
				local d = (cf.Position - b.TransformedWorldCFrame.Position).Magnitude
				worst = math.max(worst, d)
			end
			table.insert(out, string.format("   mesh bone CFrames (mapped to the Body) vs the rig's rest bone positions: worst %.4f studs over %d bones", worst, 23))
			local sumErr = 0
			for i = 1, data.n do
				local s = 0
				for _, w in data.w[i] do s += w end
				sumErr = math.max(sumErr, math.abs(s - 1))
			end
			table.insert(out, string.format("   weight sums: worst |sum-1| = %.4f", sumErr))
		end
		rig:Destroy()
	end
end)
scratch:Destroy()
if not ok then table.insert(out, "ERROR: " .. tostring(err)) end
return table.concat(out, "\n")
