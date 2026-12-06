assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- read-only: spawn and a last look at the blockers' neighbourhood bookkeeping (d5-49-final-reads.luau, world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau)
-- Result when it ran: Hub.SpawnLocation at (0, 1.5, 0), enabled, Neutral; ServerStorage holds AgentHelpers, Drop4Stage, SeasonParked, Templates; the Records Board's BoardGui is on the BoardFace's Left face, which looks to
-- +Z (the walk), and the frame's BackFaceGui on its Right face (to -Z).
local out = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("SpawnLocation") then
		table.insert(out, string.format("%s at (%.2f, %.2f, %.2f) Enabled %s Neutral %s CanCollide %s", d:GetFullName(), d.Position.X, d.Position.Y, d.Position.Z, tostring(d.Enabled), tostring(d.Neutral), tostring(d.CanCollide)))
	end
end
local ss = game:GetService("ServerStorage")
table.insert(out, "ServerStorage: " .. (function()
	local t = {}
	for _, c in ss:GetChildren() do
		table.insert(t, c.Name)
	end
	table.sort(t)
	return table.concat(t, ", ")
end)())
local board = workspace.Map.Hub.RecordsBoard
local face = board.BoardFace :: BasePart
table.insert(out, string.format("BoardFace look vector (%.2f, %.2f, %.2f), SurfaceGuis: %s", face.CFrame.LookVector.X, face.CFrame.LookVector.Y, face.CFrame.LookVector.Z, (function()
	local t = {}
	for _, d in board:GetDescendants() do
		if d:IsA("SurfaceGui") then
			table.insert(t, d:GetFullName():gsub("^Workspace%.Map%.", "") .. " face " .. d.Face.Name)
		end
	end
	return table.concat(t, "; ")
end)()))
return table.concat(out, "\n")
