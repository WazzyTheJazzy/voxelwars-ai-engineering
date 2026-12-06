assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-42-zone3.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30, -32, -35) and _G.D4Install; READ ONLY apart from the dressing, put back)
-- "Zone 3 restated" for every mark a person stands still on (Kind Gather, Tend, Home): 4 or more studs from every required Trail route, off the lawn (x and z -22..22) and the flower borders (1.5 or
-- more), outside the weigh-in cone, 4 or more studs from a gate opening, and no overlap with the pumpkin, the display or the platform in the real weigh-in shot. The required routes are the d4-98 set
-- of 126 (each patch's ArrivalPoint, gate front and five Slot PromptAnchors to the Seed Stall CustomerMark, the Podium ViewMark and its own bed's TendAnchor = hub 84 + own-bed 42), re-planned here
-- in each dressing with Fairgoer4's torsos non-colliding as in d41-36; the walk-start routes to a bed (6 per bed, 36: report 140's wider set for the beds) are a third column. The nearest distance
-- over the dressings is reported.
local STATES = { "open", "halloween" }
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
assert(D41 and D4 and D41.marks and D41.subjectAt, "load d41-30, d41-32, d41-35 and d4-90-install first")
local M = D41.marks
local out = {}
local best: { [string]: any } = {}
local f4 = workspace.Map.Hub.People.Fairgoer4
local f4was = f4.UpperTorso.CanCollide
local ok, err = pcall(function()
	f4.UpperTorso.CanCollide = false
	f4.LowerTorso.CanCollide = false
	for _, st in STATES do
		table.insert(out, D4.dress(st):split("\n")[1])
		task.wait()
		table.insert(out, D41.routes(st))
		for _, id in D41.markOrder do
			local m = M[id]
			if m.kind == "Gather" or m.kind == "Tend" or m.kind == "Home" then
				local q = D41.zone3(m.x, m.z)
				local b = best[id]
				if not b then
					best[id] = { hub = q.hub, bed = q.bed, walk = q.walk, lawn = q.lawn, flower = q.flower, cone = q.cone, gate = q.gate }
				else
					b.hub, b.bed, b.walk = math.min(b.hub, q.hub), math.min(b.bed, q.bed), math.min(b.walk, q.walk)
				end
			end
		end
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
f4.UpperTorso.CanCollide = f4was
f4.LowerTorso.CanCollide = f4was
table.insert(out, D4.dress("preopen"):split("\n")[1])
table.insert(out, "id       kind    (x, z)            | nearest required route: hub / own-bed / walk-bed | lawn | flower | cone margin | gate | subject overlaps | verdict")
for _, id in D41.markOrder do
	local m = M[id]
	local b = best[id]
	if b then
		local routes = math.min(b.hub, b.bed)
		local sub = D41.subjectAt(m.x, m.z, m.y)
		local pass = routes >= 4 and b.lawn > 0 and b.flower >= 1.5 and b.cone > 0 and b.gate >= 4
		table.insert(out, string.format("%-8s %-7s (%7.2f, %7.2f) | %5.1f / %5.1f / %5.1f | %5.1f | %5.1f | %s | %5.1f | [%s] | %s", id, m.kind, m.x, m.z, b.hub, b.bed, b.walk, b.lawn, b.flower, if b.cone == math.huge then "behind" else string.format("%.1f", b.cone), b.gate, table.concat(sub, ", "):sub(1, 60), if pass and #sub == 0 then "OK" elseif pass then "zone 3 OK, SUBJECT" else "FAIL"))
	end
end
return table.concat(out, "\n")
