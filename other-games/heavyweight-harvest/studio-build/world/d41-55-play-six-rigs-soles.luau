assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-55-play-six-rigs-soles.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; CLIENT datamodel of the play session under ServerStorage.DevPlayLock; READ ONLY)
-- Report 140 #8 says the six Hub rigs' soles stand 0.16 above the floor (pivot floor + 3.19, "soles y 1.16") and that floor + 3.03 puts them on it. Measured here on the client's own copies, Idle playing
-- (FairLife): HumanoidRootPart height, the lowest bounding-box corner of each foot (the sole), the foot parts' centres, and a ray straight down onto the foot from 2 studs above (the mesh's real top).
local RunService = game:GetService("RunService")
local people = workspace:WaitForChild("Map"):WaitForChild("Hub"):WaitForChild("People")
local out = {}
local function lowestCorner(f: BasePart): number
	local low = math.huge
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				low = math.min(low, f.CFrame:PointToWorldSpace(Vector3.new(sx * f.Size.X / 2, sy * f.Size.Y / 2, sz * f.Size.Z / 2)).Y)
			end
		end
	end
	return low
end
for _, n in { "Fairgoer1", "Fairgoer2", "Host", "Keeper" } do
	local rig = people:WaitForChild(n) :: Model
	local root = rig:WaitForChild("HumanoidRootPart") :: BasePart
	local lf, rf = rig:WaitForChild("LeftFoot") :: BasePart, rig:WaitForChild("RightFoot") :: BasePart
	local lo, hi, cen = math.huge, -math.huge, math.huge
	for i = 1, 90 do
		RunService.Heartbeat:Wait()
		local sole = math.min(lowestCorner(lf), lowestCorner(rf))
		lo, hi = math.min(lo, root.Position.Y - sole), math.max(hi, root.Position.Y - sole)
		cen = math.min(cen, root.Position.Y - math.min(lf.Position.Y, rf.Position.Y))
	end
	-- the floor under the rig and the real sole by a ray from below the floor up is not possible; a ray down onto the foot gives its top
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { lf }
	local hit = workspace:Raycast(lf.Position + Vector3.new(0, 3, 0), Vector3.new(0, -6, 0), params)
	table.insert(out, string.format("%-10s HRP y %.3f; HRP minus the lowest sole corner: %.3f..%.3f over 90 frames; HRP minus the lower foot CENTRE %.3f; foot size y %.3f; foot top by ray %s (foot centre %.3f)", n, root.Position.Y, lo, hi, cen, lf.Size.Y, if hit then string.format("%.3f", hit.Position.Y) else "no hit", lf.Position.Y))
end
return table.concat(out, "\n")
