assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-169-edge-legs-proof.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; needs _G.D41 with its marks loaded from the 83-row d41-35, and _G.D4Install (dress))
-- (FIRST RUN, on the install with the t marks 0.5 stud beyond the slab's face: in both dressings 10 of the 12 new legs passed every clause and X_V4 > X_B1t and X_V2b > X_V2at failed BODY (the block, half width 1.0,
-- overlaps the slab's top 0.4 stud at the end of a leg that ends on the Terrain 0.47 / 0.49 stud from the face; d41-170 measured the clearance it needs); the 0.5-stud sampling of a 0.5-stud leg sees only its two ends,
-- so the curb step was invisible to it. The t marks were then moved to 1.03 and 1.02 studs beyond the face (d41-171, the round trip again) and this chunk was run again, with the fine sampling of the curb steps and the
-- family child's four pair legs added to the whole-network check; the second run is the proof the report quotes. The text below is the second run's.)
-- 1. The twelve new directed legs, each way, proved as table 2 of report 141 (world/d41-36's method: planner Success at <= 1.03 x the straight leg, leg <= 30, no CROSSING, BODY clear, INSIDE 0, DECOR >= 1.5, SUBJECT in the
--    weigh-in shot) in the "open" and "halloween" dressings (the field is shut in "preopen"): X_B1 > X_B1e > X_B1t > X_V4 and back, X_V2a > X_V2ae > X_V2at > X_V2b and back. The world goes back to "preopen" afterwards
--    (pcall'd, asserted). The two short legs of each pair, e > t and t > e, are curb steps (a 0.98 drop over 0.5 stud) and are exempt from the soles clause only.
-- 2. The 0.5-stud feet-height check (the playtester's report 154 issue #2 method): every 0.5 stud along a leg (and at its end) the feet height FolkRules.poseAt draws, the straight interpolation between the two marks' y as
--    the installed FolkMark attachments stand (read from the world, not from the draft table), minus the floor a ray down finds there (the first collidable surface, RespectCanCollide, the Hub.People rigs excluded);
--    within 0.05 is a pass. Run on the new legs and, as a whole-network check, on every unique directed leg of the nine routes of Content.FolkRoutes with the five edge chains substituted in (the substitution is made here
--    from the routes as they stand in the place, so the chains it prints are the exact replacement) plus the family child's four pair legs (C5 > C6, C6 > C5, C7 > C8, C8 > C7, the playtester's 124 included them); also on the
--    four old legs the new chains stop using, to show what they were. The four curb steps (e > t and t > e on each pair) are also sampled every 0.02 stud, because a 0.5-stud sampling of a leg about a stud long sees too little.
local STATES = { "open", "halloween" }
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
assert(D41 and D4 and D41.marks and D41.marks.X_B1e and D41.legSubject, "load d41-30, d41-32 and the 83-row d41-35, and d4-90-install first")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local M = D41.marks
local out = {}

-- the installed marks (what FairFolk reads): feet position by MarkId
local installed: { [string]: Vector3 } = {}
for _, inst in CS:GetTagged("FolkMark") do
	if inst:IsA("Attachment") then
		installed[tostring(inst:GetAttribute("MarkId"))] = inst.WorldCFrame.Position
	end
end
local nInstalled = 0
for _ in installed do
	nInstalled += 1
end
assert(nInstalled == 83, "expected 83 installed marks, found " .. nInstalled)

-- the new directed legs
local NEW: { { string } } = {}
for _, chain in { { "X_B1", "X_B1e", "X_B1t", "X_V4" }, { "X_V2a", "X_V2ae", "X_V2at", "X_V2b" } } do
	for i = 1, #chain - 1 do
		table.insert(NEW, { chain[i], chain[i + 1] })
	end
	for i = #chain, 2, -1 do
		table.insert(NEW, { chain[i], chain[i - 1] })
	end
end
local function isStep(a: string, b: string): boolean
	return (a == "X_B1e" and b == "X_B1t") or (a == "X_B1t" and b == "X_B1e") or (a == "X_V2ae" and b == "X_V2at") or (a == "X_V2at" and b == "X_V2ae")
end

-- the feet-height check of one directed leg
local function feetCheck(a: string, b: string): (number, number, number, number)
	local pa, pb = installed[a], installed[b]
	local len = math.sqrt((pb.X - pa.X) ^ 2 + (pb.Z - pa.Z) ^ 2)
	local params = D41.solidsParams()
	local n = math.max(1, math.ceil(len / 0.5))
	local worst, worstAt, bad = 0, 0, 0
	for i = 0, n do
		local s = math.min(i * 0.5, len)
		local f = if len > 0 then s / len else 0
		local x, z = pa.X + (pb.X - pa.X) * f, pa.Z + (pb.Z - pa.Z) * f
		local feet = pa.Y + (pb.Y - pa.Y) * f
		local r = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -20, 0), params)
		local dev = if r then feet - r.Position.Y else math.huge
		if math.abs(dev) > math.abs(worst) then
			worst, worstAt = dev, s
		end
		if math.abs(dev) > 0.05 then
			bad += 1
		end
	end
	return worst, worstAt, bad, n + 1
end

-- the same check at 0.02 stud, for the curb steps
local function fineStep(a: string, b: string): string
	local pa, pb = installed[a], installed[b]
	local len = math.sqrt((pb.X - pa.X) ^ 2 + (pb.Z - pa.Z) ^ 2)
	local params = D41.solidsParams()
	local n = math.ceil(len / 0.02)
	local step = len / n
	local worst, worstAt, beyond = 0, 0, 0
	for i = 0, n do
		local s = i * step
		local f = s / len
		local x, z = pa.X + (pb.X - pa.X) * f, pa.Z + (pb.Z - pa.Z) * f
		local feet = pa.Y + (pb.Y - pa.Y) * f
		local r = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -20, 0), params)
		local dev = if r then feet - r.Position.Y else math.huge
		if math.abs(dev) > math.abs(worst) then
			worst, worstAt = dev, s
		end
		if math.abs(dev) > 0.05 then
			beyond += step
		end
	end
	return string.format("%s>%s: %.3f studs, worst feet minus floor %+.3f at %.2f studs, %.2f studs of it beyond 0.05", a, b, len, worst, worstAt, beyond)
end

-- the routes with the edge chains substituted in
local Content = require(RS.Shared.Config.Content)
local SUBS = {
	{ { "X_B1", "X_V4" }, { "X_B1", "X_B1e", "X_B1t", "X_V4" } },
	{ { "X_V4", "X_B1" }, { "X_V4", "X_B1t", "X_B1e", "X_B1" } },
	{ { "X_V2a", "X_V2b" }, { "X_V2a", "X_V2ae", "X_V2at", "X_V2b" } },
	{ { "X_V2b", "X_V2a" }, { "X_V2b", "X_V2at", "X_V2ae", "X_V2a" } },
}
local routeChains: { [string]: { string } } = {}
local oldChains: { [string]: { string } } = {}
local order: { string } = {}
for _, route in Content.FolkRoutes do
	local marks: { string } = {}
	for _, step in route.steps do
		table.insert(marks, step.mark)
	end
	oldChains[route.id] = marks
	local new: { string } = {}
	local i = 1
	while i <= #marks do
		local hit = false
		for _, sub in SUBS do
			if marks[i] == sub[1][1] and marks[i + 1] == sub[1][2] then
				for k = 1, #sub[2] - 1 do
					table.insert(new, sub[2][k])
				end
				i += 1 -- the pair's second mark is the next iteration's first
				hit = true
				break
			end
		end
		if not hit then
			table.insert(new, marks[i])
			i += 1
		end
	end
	routeChains[route.id] = new
	table.insert(order, route.id)
end
for _, id in order do
	local a, b = oldChains[id], routeChains[id]
	if #a ~= #b then
		table.insert(out, string.format("CHAIN %s (%d steps, was %d): %s", id, #b, #a, table.concat(b, " ")))
	end
end
table.insert(out, "routes whose chain did not change: " .. (function()
	local t = {}
	for _, id in order do
		if #oldChains[id] == #routeChains[id] then
			table.insert(t, id)
		end
	end
	return table.concat(t, ", ")
end)())

-- every unique directed leg of the new chains (a step on the same mark as the one before is a stand, not a leg)
local legs: { { string } } = {}
local seen: { [string]: boolean } = {}
local usedBy: { [string]: { string } } = {}
for _, id in order do
	local chain = routeChains[id]
	for i = 1, #chain - 1 do
		if chain[i] ~= chain[i + 1] then
			local key = chain[i] .. ">" .. chain[i + 1]
			if not seen[key] then
				seen[key] = true
				table.insert(legs, { chain[i], chain[i + 1] })
				usedBy[key] = {}
			end
			if not table.find(usedBy[key], id) then
				table.insert(usedBy[key], id)
			end
		end
	end
end
for _, pr in { { "C5", "C6" }, { "C6", "C5" }, { "C7", "C8" }, { "C8", "C7" } } do -- the family child's pair legs
	local key = pr[1] .. ">" .. pr[2]
	if not seen[key] then
		seen[key] = true
		table.insert(legs, pr)
		usedBy[key] = { "child pair" }
	end
end
table.sort(legs, function(x, y)
	return x[1] .. ">" .. x[2] < y[1] .. ">" .. y[2]
end)
table.insert(out, string.format("the nine routes and the child's pair legs use %d unique directed legs (%d of them new)", #legs, (function()
	local n = 0
	for _, lg in legs do
		for _, nw in NEW do
			if nw[1] == lg[1] and nw[2] == lg[2] then
				n += 1
			end
		end
	end
	return n
end)()))

-- the old legs, for the record
for _, lg in { { "X_B1", "X_V4" }, { "X_V4", "X_B1" }, { "X_V2a", "X_V2b" }, { "X_V2b", "X_V2a" } } do
	local w, at, bad, n = feetCheck(lg[1], lg[2])
	table.insert(out, string.format("OLD leg %s>%s (no longer used): worst feet minus floor %+.3f at %.1f studs, %d of %d samples beyond 0.05", lg[1], lg[2], w, at, bad, n))
end

local ok, err = pcall(function()
	for _, STATE in STATES do
		table.insert(out, "=== " .. STATE .. " ===")
		table.insert(out, D4.dress(STATE):split("\n")[1])
		task.wait()
		D41.buildDecor()
		-- 1. the twelve new legs
		local fails, stepsOk = 0, 0
		for _, lg in NEW do
			local a, b = M[lg[1]], M[lg[2]]
			local id = lg[1] .. ">" .. lg[2]
			local r = D41.leg(id, Vector3.new(a.x, a.y, a.z), Vector3.new(b.x, b.y, b.z), nil)
			local sok, swhy = D41.legSubject(r.from, r.to)
			if not sok then
				r.pass = false
				table.insert(r.why, "SUBJECT " .. swhy)
			end
			local w, at, bad, n = feetCheck(lg[1], lg[2])
			local soles = math.abs(w) <= 0.05
			local step = isStep(lg[1], lg[2])
			if not r.pass or (not soles and not step) then
				fails += 1
			end
			if step and r.pass then
				stepsOk += 1
			end
			table.insert(out, string.format("%s | soles: worst feet-floor %+.3f at %.2f studs, %d of %d samples beyond 0.05 -> %s", D41.legLine(r), w, at, bad, n, if soles then "within 0.05" elseif step then "curb step (exempt)" else "FAIL"))
		end
		table.insert(out, string.format("%s: %d new legs run, %d failing (the soles clause is counted on the 8 legs that are not curb steps); the 4 curb steps pass every other clause: %d of 4", STATE, #NEW, fails, stepsOk))
		for _, lg in NEW do
			if isStep(lg[1], lg[2]) then
				table.insert(out, "  curb step at 0.02 stud: " .. fineStep(lg[1], lg[2]))
			end
		end
		-- 2. the whole network
		local wcount, wfail = 0, {}
		for _, lg in legs do
			local w, at, bad = feetCheck(lg[1], lg[2])
			wcount += 1
			if math.abs(w) > 0.05 then
				table.insert(wfail, string.format("%s>%s %+.3f at %.1f%s", lg[1], lg[2], w, at, if isStep(lg[1], lg[2]) then " (curb step)" else ""))
			end
		end
		table.insert(out, string.format("%s: feet-height check on all %d unique directed legs (the nine routes and the child's pair legs): %d within 0.05, %d beyond: [%s]", STATE, wcount, wcount - #wfail, #wfail, table.concat(wfail, "; ")))
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D4.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
