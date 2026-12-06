assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-20-race-board-underside.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- d5-19 found FestivalField.WeekRaceBoard.Posts and PrizeRaceBoard.Posts are Box unions that fill 26% of their 1.5 x 11 x 11 box. The board's face stands at y 3..10, so between the two posts
-- there is a 3-stud gap under the face. Rays along x (from the path side) at y 1.0 / 2.0 / 2.8 across the board's width, against that one piece's collision (an Include list of the Posts).
local ff = workspace.Map.FestivalField
local out = {}
for _, name in ipairs({ "WeekRaceBoard", "PrizeRaceBoard" }) do
	local board = ff:FindFirstChild(name)
	local posts = board and board:FindFirstChild("Posts")
	local face = board and board:FindFirstChild("RaceFace")
	if posts and face and posts:IsA("BasePart") and face:IsA("BasePart") then
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { posts }
		local z0 = posts.Position.Z
		local hits, total = {}, 0
		for _, dz in ipairs({ -4.5, -3, -1.5, 0, 1.5, 3, 4.5 }) do
			for _, y in ipairs({ 1.0, 2.0, 2.8 }) do
				total += 1
				local from = Vector3.new(posts.Position.X - 4, y, z0 + dz)
				local hit = workspace:Raycast(from, Vector3.new(8, 0, 0), rp)
				if hit then table.insert(hits, string.format("(dz %.1f, y %.1f)", dz, y)) end
			end
		end
		table.insert(out, string.format("%s.Posts: %s %s size (%.1f, %.1f, %.1f) at (%.1f, %.1f, %.1f); face y %.1f..%.1f; %d of %d rays under the face hit: %s", name, posts.ClassName, (posts :: any).CollisionFidelity.Name, posts.Size.X, posts.Size.Y, posts.Size.Z, posts.Position.X, posts.Position.Y, posts.Position.Z, face.Position.Y - face.Size.Y / 2, face.Position.Y + face.Size.Y / 2, #hits, total, table.concat(hits, " ")))
	else
		table.insert(out, name .. ": missing")
	end
end
return table.concat(out, "\n")
