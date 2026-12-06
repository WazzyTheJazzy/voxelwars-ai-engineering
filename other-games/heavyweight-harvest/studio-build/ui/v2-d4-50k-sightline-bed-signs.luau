-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50k (Edit): which rows of the bed sign's 240 px canvas a player on
-- the BedWalk can see. For each of the six BedSigns (the three south signs face -Z, the three north signs +Z) and a grid of players, a ray goes
-- from the Classic camera (12.5 studs behind the head, the head 4.5 studs over the feet on the walk's top at y 1, pitched 10 / 15 / 20 degrees down)
-- to a point 0.01 stud in front of the sign face, at the canvas column centre, for every 2 px row from 0 to 240. A row is "seen" when nothing
-- (the walk, the fence, a post) stands between. The sign's centre is at y 2, 3 studs tall, so canvas row r is at world y 3.5 - r / 80. The
-- players stand 1.5, 4.5, 6.5 and 8.5 studs in front of the face (the walk is 8 studs wide, its near edge 0.8 stud from the face).
-- Reports, per sign, the LOWEST row that every pose sees and the lowest row that the best-placed pose sees.
local ff = workspace.Map.FestivalField
local out = {}
local function worldY(row: number): number return 3.5 - row / 80 end
for k = 1, 6 do
	local sign = ff.PrizeBeds["Bed" .. k].BedSign
	local look = sign.CFrame.LookVector
	local faceZ = sign.Position.Z + look.Z * 0.2
	local seenByAll, seenByAny = 240, 0
	local blocker = ""
	local poses = 0
	for _, pitch in { 10, 15, 20 } do
		for _, dz in { 1.5, 4.5, 6.5, 8.5 } do
			local feetZ = faceZ + look.Z * dz
			local flat = Vector3.new(0, 0, -look.Z)
			local focus = Vector3.new(sign.Position.X, 5.5, feetZ)
			local p = math.rad(pitch)
			local dir = flat * math.cos(p) - Vector3.yAxis * math.sin(p)
			local camera = focus - dir * 12.5
			poses += 1
			local lowest = -1
			for row = 0, 240, 2 do
				local target = Vector3.new(sign.Position.X, worldY(row), faceZ + look.Z * 0.01)
				local hit = workspace:Raycast(camera, target - camera)
				if hit == nil then
					lowest = row
				elseif row == 0 then
					blocker = hit.Instance:GetFullName()
				end
			end
			seenByAll = math.min(seenByAll, lowest)
			seenByAny = math.max(seenByAny, lowest)
		end
	end
	table.insert(out, string.format("Bed%d sign (y %.2f, face z %.1f, look %.0f): rows seen by every one of %d poses: 0 to %d (world y %.2f); by the best-placed pose: 0 to %d%s", k, sign.Position.Y, faceZ, look.Z, poses, seenByAll, worldY(seenByAll), seenByAny, if blocker ~= "" then "; top row blocked by " .. blocker else ""))
end
return table.concat(out, "\n")
