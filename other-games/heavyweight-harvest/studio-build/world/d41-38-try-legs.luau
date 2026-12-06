assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-38-try-legs.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30, -32) and _G.D4Install)
-- The connector tester: a list of { name, ax, az, bx, bz } legs between points chosen by hand (feet on whatever floor is there), each proved in BOTH directions with the same code as d41-36, in one
-- dressing (STATE), the world back to "preopen" afterwards. Fairgoer4's torsos are non-colliding for the run (as d41-36). Used again and again with different PAIRS while the connectors were placed;
-- the marks that came out are the ones in d41-35 / d41-90.
local STATE = "open"
local PAIRS = {
	{ "P1-(-20,-25)", -28, -12, -20, -25 },
	{ "(-20,-25)-N9", -20, -25, -30, -31 },
	{ "P1-(-22,-26)", -28, -12, -22, -26 },
	{ "(-22,-26)-N9", -22, -26, -30, -31 },
	{ "XV2a-b z-104", 96.5, -104, 122, -104 },
	{ "XV2a-b z-104.75", 96.5, -104.75, 122, -104.75 },
	{ "XV2a-b z-105.5", 96.5, -105.5, 122, -105.5 },
	{ "R2-XV2a z-104.75", 89, -92, 96.5, -104.75 },
	{ "XV2b-XV2 (122,-104.75)-(146,-108)", 122, -104.75, 146, -108 },
}
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
assert(D41 and D4 and D41.subjectAt, "load d41-30, d41-32 and d4-90-install first")
local out = {}
local f4 = workspace.Map.Hub.People.Fairgoer4
local f4was = f4.UpperTorso.CanCollide
local ok, err = pcall(function()
	table.insert(out, D4.dress(STATE):split("\n")[1])
	f4.UpperTorso.CanCollide = false
	f4.LowerTorso.CanCollide = false
	task.wait()
	D41.buildDecor()
	for _, p in PAIRS do
		local fa = assert(D41.floorAt(p[2], p[3]), "no floor at " .. p[1])
		local fb = assert(D41.floorAt(p[4], p[5]), "no floor at " .. p[1])
		for _, dir in { 1, 2 } do
			local a, b = if dir == 1 then fa else fb, if dir == 1 then fb else fa
			local r = D41.leg(p[1] .. (if dir == 1 then " >" else " <"), a, b)
			local sok, swhy = D41.legSubject(a, b)
			if not sok then
				r.pass = false
				table.insert(r.why, "SUBJECT " .. swhy)
			end
			table.insert(out, D41.legLine(r))
		end
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
f4.UpperTorso.CanCollide = f4was
f4.LowerTorso.CanCollide = f4was
table.insert(out, D4.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
