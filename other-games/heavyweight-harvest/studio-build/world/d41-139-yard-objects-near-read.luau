assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-139-yard-objects-near-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY)
-- What is the brown block with the gold stripe at the left of the growers' frames (A1, A3 of the Hub session: eye (38, 3.5, 19.5) looking east): every BasePart of Workspace.Map within 7 studs of (46, 3.5, 14),
-- with its full path, position and size, and the same for the tall post at the right (near (66, 4, 38)). Writes nothing.
local out = {}
local function near(centre: Vector3, radius: number, label: string)
	table.insert(out, "-- " .. label .. " near (" .. centre.X .. ", " .. centre.Y .. ", " .. centre.Z .. ") radius " .. radius)
	for _, d in workspace.Map:GetDescendants() do
		if d:IsA("BasePart") and (d.Position - centre).Magnitude <= radius + d.Size.Magnitude / 2 then
			table.insert(out, string.format("%s at (%.1f, %.1f, %.1f) size (%.1f, %.1f, %.1f)", d:GetFullName():gsub("^Workspace%.Map%.", ""), d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z))
		end
	end
end
near(Vector3.new(46, 3.5, 14), 4, "the block at the left")
near(Vector3.new(66, 4, 38), 4, "the post at the right")
return table.concat(out, "\n")
