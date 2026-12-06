assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-32-diag-hits.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit. READ ONLY apart from the dressing it switches: "open" while it measures, "preopen" put back at the end; needs _G.D4Install)
-- d5-31's 126 routes again (same starts, goals and agent), this time to see WHERE the legs hit: every distinct hit of the 2 x 5 x 2 swept body outside Workspace.Map.FestivalField (the patches and the hub), with the
-- hit point, the leg and whether the leg's CENTRE LINE (a 0.4 x 5 x 0.4 swept block, the leg itself) also hits: "through" = the leg passes through the solid, "graze" = only the body's 1-stud half width touches it.
-- Hits are listed once per (part, hit point rounded to 0.5 studs). Totals for the field solids are printed as counts only.
local D = (_G :: any).D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local patches = map.Patches
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local BODY, THIN = Vector3.new(2, 5, 2), Vector3.new(0.4, 5, 0.4)
local LIFT = 0.6
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.Map%.", ""))
end
local solids = RaycastParams.new()
solids.FilterType = Enum.RaycastFilterType.Exclude
local npcFolder = map.Hub:FindFirstChild("People")
solids.FilterDescendantsInstances = if npcFolder then { npcFolder } else {}
solids.RespectCanCollide = true
local function sweep(a: Vector3, b: Vector3, size: Vector3): RaycastResult?
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if d.Magnitude < 0.01 then
		return nil
	end
	local y = math.max(a.Y, b.Y) + LIFT + BODY.Y / 2
	return workspace:Blockcast(CFrame.new(a.X, y, a.Z), size, d, solids)
end
local ok, err = pcall(function()
	table.insert(out, D.dress("open"):split("\n")[1])
	task.wait()
	local stall = goalOf(map.Hub.SeedStall.CustomerMark)
	local podium = goalOf(map.Hub.Podium.ViewMark)
	local seen: { [string]: boolean } = {}
	local lines = {}
	local fieldBody, fieldThin, patchBody, patchThin, legs = 0, 0, 0, 0, 0
	local fieldBy: { [string]: { number } } = {}
	for n = 1, 6 do
		local patch = patches["Patch" .. n]
		local bed = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
		local arrival = patch.Gate.ArrivalPoint.Position
		local starts = { { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) }, { "gate", GF[n] } }
		for s = 1, 5 do
			local a = patch["Slot" .. s].PromptAnchor
			table.insert(starts, { "slot" .. s, Vector3.new(a.Position.X, feetY, a.Position.Z) })
		end
		for _, st in starts do
			for _, g in { { "bed", bed }, { "stall", stall }, { "podium", podium } } do
				local path = PFS:CreatePath(AGENT)
				path:ComputeAsync(st[2], g[2])
				if path.Status == Enum.PathStatus.Success then
					local pts = {}
					for _, w in path:GetWaypoints() do
						table.insert(pts, w.Position)
					end
					for i = 1, #pts - 1 do
						legs += 1
						local hit = sweep(pts[i], pts[i + 1], BODY)
						if hit then
							local thin = sweep(pts[i], pts[i + 1], THIN)
							local name = short(hit.Instance)
							local inField = string.sub(name, 1, 13) == "FestivalField"
							if inField then
								fieldBody += 1
								if thin then
									fieldThin += 1
								end
								local f = fieldBy[name] or { 0, 0 }
								fieldBy[name] = f
								f[1] += 1
								if thin then
									f[2] += 1
								end
							else
								patchBody += 1
								if thin then
									patchThin += 1
								end
								local key = string.format("%s @ (%.1f, %.1f)", name, math.floor(hit.Position.X * 2 + 0.5) / 2, math.floor(hit.Position.Z * 2 + 0.5) / 2)
								if not seen[key] then
									seen[key] = true
									local a, b = pts[i], pts[i + 1]
									table.insert(lines, string.format("%s | %s %s: leg %d (%.1f, %.1f) -> (%.1f, %.1f) body hit y %.1f | centre line %s", key, `P{n} {st[1]}->{g[1]}`, if thin then "THROUGH" else "graze", i, a.X, a.Z, b.X, b.Z, hit.Position.Y, if thin then "hits " .. short(thin.Instance) .. string.format(" at (%.1f, %.1f)", thin.Position.X, thin.Position.Z) else "clear"))
								end
							end
						end
					end
				end
			end
		end
	end
	table.insert(out, string.format("126 routes, %d legs: patches and hub: body hits %d (centre line through a solid: %d); field: body hits %d (centre line through a solid: %d)", legs, patchBody, patchThin, fieldBody, fieldThin))
	local fk = {}
	for k, v in fieldBy do
		table.insert(fk, string.format("%s body %d centre %d", k, v[1], v[2]))
	end
	table.sort(fk)
	table.insert(out, "field solids: " .. table.concat(fk, " | "))
	table.sort(lines)
	for _, l in lines do
		table.insert(out, l)
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
