assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-71-legs-proof.luau (world-builder, giant-pumpkin v2 drop 5 step 0 DRAFT: written in the repo, never run in Studio; Edit via execute_luau; READ ONLY apart from the dressing and the six rigs' torsos, put back)
-- The d41-36 method over the Drop 5 legs: every one of the 132 directed legs (and, for the legs that touch a mark Drop 5 moves, the reverse leg as well: "both directions") planned by the Trail's agent
-- (radius 2, height 5, no jump), each in the dressings of STATES: planner Success at <= 1.03 x the straight leg, leg <= 30, no CROSSING, BODY clear, INSIDE 0, DECOR >= 1.5, and the subject rule (no
-- overlap with the pumpkin, the display or the platform in the real weigh-in shot at D 4 / 8 / 14 / 20 at 16:9 and 844 x 390; a leg that starts or ends at an H_ mark leaves out its first 5 studs, as in
-- d41-36). Run it after stage A and again after stage B: the architecture asks for 0 failures both times. Needs d41-30, d41-32 and d5-70 (the marks come from the world, the chains from d5-70).
-- DRESSING: d41-36 switches the world with _G.D4Install.dress(state) ("preopen" is the saved world; the field legs are skipped in it because the gate is shut). If d4-90-install.luau is not loaded
-- in this session, the proof runs ONCE in the dressing the world is in and says so; the architecture wants the open dressing and, while it lasts, Halloween (STATES below). After a dressed run the
-- world goes back to "preopen". The six rigs' torsos are set non-colliding for the length of the run (the intended runtime world: #64 puts the rigs in the FolkRigs group; the Edit-time false never
-- held, the engine re-enables a rig's torso collision on load, so the d41-90 rows are dropped) and put back, asserted.
-- The moved chains' legs are always printed; PRINT_ALL lists every leg of the states named in it; a failing leg is always listed.
local STATES = { "open", "halloween" }
local PRINT_ALL: { [string]: boolean } = {}
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
local P: any = (_G :: any).D5Proof
assert(D41 and D41.leg and D41.legSubject and P and P.legs, "load d41-30, d41-32 and d5-70-marks-routes first")
local M = P.marks
local RIGS = { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" }

local all: { { string } } = {}
local kindOf: { [string]: string } = {}
for _, lg in P.legs do
	table.insert(all, lg)
	kindOf[lg[1] .. ">" .. lg[2]] = "route"
end
for _, lg in P.reverse do
	table.insert(all, lg)
	kindOf[lg[1] .. ">" .. lg[2]] = "reverse"
end
local isMoved: { [string]: boolean } = {}
for _, lg in P.moved do
	isMoved[lg[1] .. ">" .. lg[2]] = true
end
for _, lg in P.reverse do
	isMoved[lg[1] .. ">" .. lg[2]] = true
end

local out: { string } = {}
local people = workspace.Map.Hub.People
local torsoWas: { [string]: { boolean } } = {}
for _, name in RIGS do
	local rig = people:FindFirstChild(name)
	if rig then
		torsoWas[name] = { (rig :: any).UpperTorso.CanCollide, (rig :: any).LowerTorso.CanCollide }
	end
end
local function setTorsos(value: boolean?)
	for name, was in torsoWas do
		local rig: any = people:FindFirstChild(name)
		rig.UpperTorso.CanCollide = if value == nil then was[1] else value
		rig.LowerTorso.CanCollide = if value == nil then was[2] else value
	end
end

local states = if D4 and D4.dress then STATES else { "as found" }
if not (D4 and D4.dress) then
	table.insert(out, "NOTE: _G.D4Install is not loaded, so the dressing is not switched: the proof runs once in the dressing the world is in. Paste d4-90-install.luau to prove the open and Halloween dressings.")
end
D41.legResults = {}
local totalFails = 0
local runTotal = 0
local ok, err = pcall(function()
	setTorsos(false)
	for _, STATE in states do
		local results: { [string]: any } = {}
		if D4 and D4.dress then
			table.insert(out, D4.dress(STATE):split("\n")[1])
			task.wait()
		end
		D41.buildDecor()
		local t0 = os.clock()
		local n, fails, skipped, worstRatio, minDecor, maxLen = 0, 0, 0, 0, math.huge, 0
		local subjectFails = 0
		local movedRun, movedFail = 0, 0
		for _, lg in all do
			local a, b = M[lg[1]], M[lg[2]]
			assert(a and b, "unknown mark in leg " .. lg[1] .. ">" .. lg[2])
			if STATE == "preopen" and (P.isField(lg[1]) or P.isField(lg[2])) then
				skipped += 1
				continue
			end
			local key = lg[1] .. ">" .. lg[2]
			local home = string.sub(lg[1], 1, 2) == "H_" or string.sub(lg[2], 1, 2) == "H_"
			local r = D41.leg(key, Vector3.new(a.x, a.y, a.z), Vector3.new(b.x, b.y, b.z), if home then "Hub.GrowerTrolleys" else nil)
			local sa, sb = r.from, r.to
			if string.sub(lg[1], 1, 2) == "H_" and r.len > 5 then
				sa = r.from:Lerp(r.to, 5 / r.len)
			elseif string.sub(lg[2], 1, 2) == "H_" and r.len > 5 then
				sb = r.to:Lerp(r.from, 5 / r.len)
			end
			local sok, swhy = D41.legSubject(sa, sb)
			if not sok then
				r.pass = false
				table.insert(r.why, "SUBJECT " .. swhy)
				subjectFails += 1
			end
			results[key] = r
			n += 1
			if isMoved[key] then
				movedRun += 1
				if not r.pass then
					movedFail += 1
				end
			end
			if not r.pass then
				fails += 1
			end
			worstRatio = math.max(worstRatio, r.ratio)
			minDecor = math.min(minDecor, r.decor or math.huge)
			maxLen = math.max(maxLen, r.len)
			if PRINT_ALL[STATE] or not r.pass or isMoved[key] then
				local usedBy = P.used[key]
				table.insert(out, D41.legLine(r) .. "  [" .. (if kindOf[key] == "reverse" then "reverse of a moved leg" else table.concat(usedBy or {}, ",")) .. "]")
			end
		end
		table.insert(out, string.format("%s: %d legs run (%d skipped), %d failing (%d on the subject rule; %d of the %d moved/reverse legs), worst ratio %.3f, longest %.1f, nearest decor %.2f; %.1f s", STATE, n, skipped, fails, subjectFails, movedFail, movedRun, worstRatio, maxLen, minDecor, os.clock() - t0))
		totalFails += fails
		runTotal += n
		D41.legResults[STATE] = results
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
	totalFails += 1
end
setTorsos(nil)
if D4 and D4.dress then
	table.insert(out, D4.dress("preopen"):split("\n")[1])
end
for name, was in torsoWas do
	local rig: any = people:FindFirstChild(name)
	assert(rig.UpperTorso.CanCollide == was[1] and rig.LowerTorso.CanCollide == was[2], name .. "'s torsos were not put back")
end
table.insert(out, "the six rigs' torsos put back as found")

-- a walker passing a person who stands still: the nearest leg that does not start or end at the standing mark (the interaction-point rule asks for 3 studs more of the spots, see d5-73)
for _, id in P.standing do
	local m = M[id]
	local best, who = math.huge, ""
	for _, lg in P.legs do
		if lg[1] ~= id and lg[2] ~= id then
			local a, b = M[lg[1]], M[lg[2]]
			local d = D41.pointSegDist(m.x, m.z, a.x, a.z, b.x, b.z)
			if d < best then
				best, who = d, lg[1] .. ">" .. lg[2]
			end
		end
	end
	table.insert(out, string.format("%-8s (%6.1f, %6.1f) %-6s: nearest other leg %s at %.1f", id, m.x, m.z, m.kind, who, best))
end
table.insert(out, if totalFails == 0 then `LEGS PROOF: 0 failures in {runTotal} leg runs ({#P.legs} legs + {#P.reverse} reverse, {#states} dressing(s))` else `LEGS PROOF: {totalFails} FAILURE(S) in {runTotal} leg runs: the failing legs are listed above`)
return table.concat(out, "\n")
