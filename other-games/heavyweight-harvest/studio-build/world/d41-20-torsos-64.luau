assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-20-torsos-64.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1, task item 3; Edit via execute_luau)
-- Buglist #64: Hub.People.Host, Keeper, Fairgoer1, Fairgoer2 and Fairgoer3 keep colliding UpperTorso and LowerTorso (report 140 2A.1), so a client-local turn or walk of these rigs would shove a
-- character. Set both CanCollide false on the five. OLD values, asserted before anything changes (a rig somebody already changed is never recorded as the original): true, true.
-- UNDO: the same ten rows back to true (world/d41-90-install.luau MODE "undo" does it, and asserts the current value is false first).
-- Fairgoer4 is READ and reported, never changed here.
-- This is the same rows table as d41-90-install.luau; it runs first because every leg proof (the planner sees a colliding torso) must be made on the final world.
local people = workspace:WaitForChild("Map"):WaitForChild("Hub"):WaitForChild("People")
local ROWS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3" }
local PARTS = { "UpperTorso", "LowerTorso" }
local out = {}
local function colliding(rig: Model): { string }
	local t = {}
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide then
			table.insert(t, d.Name)
		end
	end
	table.sort(t)
	return t
end
local nTrue, nFalse = 0, 0
for _, name in ROWS do
	local rig = people:FindFirstChild(name) :: Model
	assert(rig, name .. " not found")
	for _, pn in PARTS do
		local p = rig:FindFirstChild(pn) :: BasePart
		assert(p, name .. "." .. pn .. " not found")
		if p.CanCollide then
			nTrue += 1
		else
			nFalse += 1
		end
	end
end
if nTrue == #ROWS * #PARTS then
	for _, name in ROWS do
		for _, pn in PARTS do
			(people[name][pn] :: BasePart).CanCollide = false
			table.insert(out, `{name}.{pn}: CanCollide true (old) -> false`)
		end
	end
	task.wait()
	for _, name in ROWS do
		for _, pn in PARTS do
			assert(not (people[name][pn] :: BasePart).CanCollide, `{name}.{pn} did not take CanCollide false`)
		end
	end
elseif nFalse == #ROWS * #PARTS then
	table.insert(out, "already applied: all ten rows are false")
else
	error(`mixed state: {nTrue} true, {nFalse} false among the ten rows; nothing changed`)
end
for _, name in { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" } do
	table.insert(out, `{name}: UpperTorso.CanCollide {tostring(people[name].UpperTorso.CanCollide)}, LowerTorso.CanCollide {tostring(people[name].LowerTorso.CanCollide)}; colliding parts in the rig: [{table.concat(colliding(people[name]), ", ")}]`)
end
return table.concat(out, "\n")
