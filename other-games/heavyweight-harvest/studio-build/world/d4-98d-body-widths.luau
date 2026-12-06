assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-98d-body-widths.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau; needs _G.D4Install, leaves the field pre-opening and the blockers restored).
-- How much of the swept-body count of d4-98 is a graze? The same 126 required routes (d4-98 "required"), the same Trail agent, the same sweep (a Blockcast along each leg at the higher waypoint + 0.6, RespectCanCollide,
-- NPC rigs excluded), with the body 0.2, 1 and 2 studs wide (the character's own width is 2; the planner's agent radius is 2): legs touched by a real patch or hub part, by a blocker, by a field part. BEFORE = the three
-- blockers' CanCollide false (restored and asserted), AFTER = as built. A leg a 0.2-wide body can walk without touching anything has its centre line clear of every face.
local D = (_G :: any).D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local patches = map.Patches
local blockers = { map.FairPaths.TrailFence_North, map.FairPaths.TrailFence_South, ff.TrailFence_PrizeBoardPost }
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local LIFT, feetY = 0.6, 1.1
local WIDTHS = { 0.2, 1, 2 }
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local npcFolder = map.Hub:FindFirstChild("People")
local solids = RaycastParams.new()
solids.FilterType = Enum.RaycastFilterType.Exclude
solids.FilterDescendantsInstances = if npcFolder then { npcFolder } else {}
solids.RespectCanCollide = true
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.Map%.", ""))
end
local list = {}
local stall = goalOf(map.Hub.SeedStall.CustomerMark)
local podium = goalOf(map.Hub.Podium.ViewMark)
local beds = {}
for n = 1, 6 do
	beds[n] = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
end
for n = 1, 6 do
	local patch = patches["Patch" .. n]
	local arrival = patch.Gate.ArrivalPoint.Position
	local starts = { Vector3.new(arrival.X, feetY, arrival.Z), GF[n] }
	for s = 1, 5 do
		local a = patch["Slot" .. s].PromptAnchor
		table.insert(starts, Vector3.new(a.Position.X, feetY, a.Position.Z))
	end
	for _, st in starts do
		for _, g in { beds[n], stall, podium } do
			table.insert(list, { st, g })
		end
	end
end
local function measure(state: string)
	local routes = {}
	for _, sp in list do
		local path = PFS:CreatePath(AGENT)
		local ok = pcall(function()
			path:ComputeAsync(sp[1], sp[2])
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			local pts = {}
			for _, w in path:GetWaypoints() do
				table.insert(pts, w.Position)
			end
			table.insert(routes, pts)
		end
	end
	local legs = 0
	local cnt: { [number]: { real: number, block: number, field: number } } = {}
	for _, w in WIDTHS do
		cnt[w] = { real = 0, block = 0, field = 0 }
	end
	for _, pts in routes do
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
			if d.Magnitude >= 0.01 then
				legs += 1
				for _, w in WIDTHS do
					local hit = workspace:Blockcast(CFrame.new(a.X, math.max(a.Y, b.Y) + LIFT + 2.5, a.Z), Vector3.new(w, 5, w), d, solids)
					if hit then
						if string.sub(hit.Instance.Name, 1, 10) == "TrailFence" then
							cnt[w].block += 1
						elseif string.sub(short(hit.Instance), 1, 13) == "FestivalField" then
							cnt[w].field += 1
						else
							cnt[w].real += 1
						end
					end
				end
			end
		end
	end
	local parts = {}
	for _, w in WIDTHS do
		parts[#parts + 1] = string.format("%.1f wide: real patch/hub %d, blocker %d, field %d (%d legs hit)", w, cnt[w].real, cnt[w].block, cnt[w].field, cnt[w].real + cnt[w].block + cnt[w].field)
	end
	table.insert(out, string.format("%s: %d routes, %d legs | %s", state, #routes, legs, table.concat(parts, " | ")))
end
local function setBlockers(on: boolean)
	for _, b in blockers do
		b.CanCollide = on
	end
	task.wait()
	task.wait()
	task.wait()
	for _, b in blockers do
		assert(b.CanCollide == on, b.Name .. " CanCollide did not take")
	end
end
local ok, err = pcall(function()
	table.insert(out, D.dress("open"):split("\n")[1])
	task.wait()
	setBlockers(false)
	measure("BEFORE (blockers off)")
	setBlockers(true)
	measure("AFTER (blockers as built)")
end)
for _, b in blockers do
	b.CanCollide = true
end
task.wait()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
for _, b in blockers do
	assert(b.CanCollide and not b.CanQuery, b.Name .. " not restored")
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. "; blockers restored")
return table.concat(out, "\n")
