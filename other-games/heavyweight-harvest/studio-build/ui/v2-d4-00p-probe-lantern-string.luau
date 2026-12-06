-- read-only: the lantern string beside the FieldPath against the race boards
local ff = workspace.Map.FestivalField
local out = {}
local ls = ff.Decor:FindFirstChild("LanternString_Path")
for _, p in (ls and ls:GetDescendants() or {}) do
	if p:IsA("BasePart") then
		local cf, size = p.CFrame, p.Size
		table.insert(out, string.format("%s %s pos (%.1f, %.1f, %.1f) size (%.1f, %.1f, %.1f) CanCollide=%s", p.Name, p.ClassName, cf.X, cf.Y, cf.Z, size.X, size.Y, size.Z, tostring(p.CanCollide)))
	end
end
-- which parts block the sight line from a FieldPath eye to the board rows' left ends and title centres
local function rays(board: string)
	local face = ff[board].RaceFace
	local hits = {}
	for _, eye in { Vector3.new(90, 5.5, face.Position.Z), Vector3.new(93.5, 5.5, face.Position.Z), Vector3.new(90, 5.5, face.Position.Z - 6), Vector3.new(90, 5.5, face.Position.Z + 6) } do
		for _, target in { face.Position + Vector3.new(-0.3, 3.0, 0), face.Position + Vector3.new(-0.3, -0.9, 4.2), face.Position + Vector3.new(-0.3, -0.9, -4.2), face.Position + Vector3.new(-0.3, 1.6, 0) } do
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { face }
			local r = workspace:Raycast(eye, target - eye, params)
			if r then
				table.insert(hits, string.format("eye (%.1f, %.1f) -> (%.1f, %.1f, %.1f): %s", eye.X, eye.Z, target.X, target.Y, target.Z, r.Instance:GetFullName():gsub("Workspace.Map.FestivalField.", "")))
			end
		end
	end
	return board .. " blocked sight lines: " .. (if #hits == 0 then "none" else table.concat(hits, " | "))
end
table.insert(out, rays("WeekRaceBoard"))
table.insert(out, rays("PrizeRaceBoard"))
return table.concat(out, "\n")