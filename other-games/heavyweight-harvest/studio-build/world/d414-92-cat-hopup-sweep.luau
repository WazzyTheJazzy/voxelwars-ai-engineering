assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d414-92-cat-hopup-sweep.luau (world-builder, giant-pumpkin v2 Drop 4.1.4 "Marmalade's rounds", report 209b; Edit via execute_luau; READ-ONLY: its only writes are a scratch folder of three ModuleScript clones in
-- ServerStorage (Balance, Content and a CatRules whose two require lines point at the clones), made and destroyed inside ONE non-yielding block, so an Alt+P can never see them: the Edit VM keeps its own copy of a module
-- it has already required, so the placed scripts are not required directly). Playtest 213's posed sweep (issue #1) and its Test 6 fresh-require check, over the CatMarks the world holds:
--   1 posed sweep  CatRules.poseAt through StallCat's own forward kinematics (readRig, bodyFrame and draw copied: each part = body frame * into * joint turn * outOf * rest) along all six timelines (three rounds, with and
--                  without Pip) every DT = 0.02 s; each of his eight parts as its FULL box (a bound: the head union is 202 voxels of a 294-voxel box) against the Counter's box by separating axes, the minimal overlap
--                  (0 when separated) in studs; the HopUp state (his turn, crouch, leap and landing on the counter) per part and per timeline, the Head's seconds above 0.30 and 0.15, and the worst contact of every other state
--   2 what-ifs     the same sweep on copies of the placed marks with CAT_TAKEOFF at each x of WHATIFS (z and y kept; nothing in the world moves): the first is the old mark, so the sweep is checked against 213 #1's numbers
--   3 rules        CatRules.configProblems() and compileAll(placed marks, withPip true) problems on the fresh requires; each round's outing seconds, plain and with Pip (the longer of his timeline and Pip's beat, CatRules'
--                  outingSeconds); and 1,000 cycles of CatRules.cycle: the earliest start and the latest end against the window u 22..62
--   4 the guard    the same whole-timeline sweep against the invisible PlannerGuards.Guard_LanternPost_06 box (CanCollide true for PLAYERS, by design: the lantern round runs inside it), for the placed marks and for the old takeoff,
--                  so the move's one new contact (his body's rear corner at the takeoff against the guard's south-west corner) is a number
-- Prints the numbers; "PROBLEMS: n" at the end counts a compile or config problem, an outing past the window or a scratch left behind.
local WHATIFS = { -36.6, -36.3, -36.0, -35.7 } -- CAT_TAKEOFF's x for the what-ifs; -36.6 is report 209's mark
local DT = 0.02
local CYCLES = 1000
local THRESHOLDS = { 0.30, 0.15 }
local HOPUP = "HopUp"
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local V3 = Vector3.new
local IDENT = CFrame.identity
assert(not RunService:IsRunning(), "Studio is running: Edit only")
assert(SS:FindFirstChild("D414WbScratch") == nil, "a D414WbScratch folder is already in ServerStorage")
local out: { string } = {}
local problems = 0
local function say(s: string)
	table.insert(out, s)
end
-- StallCat's RIG: each part, its joint and the part and Attachment holding that joint's pivot
local RIG = {
	{ part = "Body", joint = "Root", pivotPart = "Body", pivot = "HipPivot" },
	{ part = "Head", joint = "Neck", pivotPart = "Head", pivot = "NeckPivot" },
	{ part = "Eyes", joint = "Neck", pivotPart = "Head", pivot = "NeckPivot" },
	{ part = "Tail", joint = "Tail", pivotPart = "Tail", pivot = "TailPivot" },
	{ part = "LegFL", joint = "FrontLeft", pivotPart = "LegFL", pivot = "ShoulderPivot" },
	{ part = "LegFR", joint = "FrontRight", pivotPart = "LegFR", pivot = "ShoulderPivot" },
	{ part = "LegHL", joint = "HindLeft", pivotPart = "LegHL", pivot = "HipPivot" },
	{ part = "LegHR", joint = "HindRight", pivotPart = "LegHR", pivot = "HipPivot" },
}
-- the CatMarks as StallCat.marksFromWorld reads them
local function marksFromWorld(): { [string]: any }
	local marks: { [string]: any } = {}
	for _, tagged in CS:GetTagged("CatMark") do
		local id = tagged:GetAttribute("MarkId")
		if tagged:IsA("Attachment") and typeof(id) == "string" and marks[id] == nil then
			local frame = (tagged :: Attachment).WorldCFrame
			local _, yaw = frame:ToOrientation()
			marks[id] = { position = frame.Position, yaw = yaw }
		end
	end
	return marks
end
-- StallCat.readRig from the template
local template = assert(RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("People") and RS.Assets.People:FindFirstChild("Marmalade"), "no template") :: Model
local pivot = template:GetPivot()
local rig: { any } = {}
for _, row in RIG do
	local part = template:FindFirstChild(row.part) :: BasePart
	local host = template:FindFirstChild(row.pivotPart) :: BasePart
	local attachment = host:FindFirstChild(row.pivot) :: Attachment
	local at = pivot:PointToObjectSpace(host.CFrame:PointToWorldSpace(attachment.Position))
	table.insert(rig, { name = row.part, joint = row.joint, size = part.Size, rest = pivot:ToObjectSpace(part.CFrame), into = CFrame.new(at), outOf = CFrame.new(-at) })
end
-- StallCat.bodyFrame and draw (no glance, no flick, no yield): every part's frame for a pose
local function frameSet(pose: any): { CFrame }
	local stance = pose.stance
	local joints = stance.joints
	local model = CFrame.new(pose.position) * CFrame.Angles(0, pose.yaw, 0) * CFrame.new(0, -stance.drop, 0)
	local body = rig[1]
	local frame = model * body.into * (joints.Root or IDENT) * body.outOf
	local frames: { CFrame } = { frame * body.rest }
	for index = 2, #rig do
		local piece = rig[index]
		frames[index] = frame * piece.into * (joints[piece.joint] or IDENT) * piece.outOf * piece.rest
	end
	return frames
end
-- separating axes of two oriented boxes: the minimal overlap in studs (0 where they are apart)
local function penetration(cfA: CFrame, sA: Vector3, cfB: CFrame, sB: Vector3): number
	local hA, hB = sA / 2, sB / 2
	local t = cfB.Position - cfA.Position
	if t.Magnitude > hA.Magnitude + hB.Magnitude then
		return 0
	end
	local A = { cfA.RightVector, cfA.UpVector, cfA.LookVector }
	local B = { cfB.RightVector, cfB.UpVector, cfB.LookVector }
	local axes: { Vector3 } = { A[1], A[2], A[3], B[1], B[2], B[3] }
	for _, a in A do
		for _, b in B do
			local c = a:Cross(b)
			if c.Magnitude > 1e-6 then
				table.insert(axes, c.Unit)
			end
		end
	end
	local best = math.huge
	for _, L in axes do
		local rA = hA.X * math.abs(A[1]:Dot(L)) + hA.Y * math.abs(A[2]:Dot(L)) + hA.Z * math.abs(A[3]:Dot(L))
		local rB = hB.X * math.abs(B[1]:Dot(L)) + hB.Y * math.abs(B[2]:Dot(L)) + hB.Z * math.abs(B[3]:Dot(L))
		local overlap = rA + rB - math.abs(t:Dot(L))
		if overlap <= 0 then
			return 0
		end
		best = math.min(best, overlap)
	end
	return best
end
local counter = workspace.Map.Hub.SeedStall.Counter
local counterCF, counterSize = counter.CFrame, counter.Size
local guard = workspace.Map.PlannerGuards.Guard_LanternPost_06
local function worst(map: { [string]: number }, count: number): string
	local list: { { any } } = {}
	for name, depth in map do
		table.insert(list, { name, depth })
	end
	table.sort(list, function(a, b)
		return a[2] > b[2]
	end)
	local cells: { string } = {}
	for i = 1, math.min(count, #list) do
		table.insert(cells, string.format("%s %.2f", list[i][1], list[i][2]))
	end
	return table.concat(cells, ", ")
end
-- one sweep against one solid (the Counter's box or the guard's): HopUp per part (max over the six timelines), the Head's seconds above the thresholds (the most any one timeline has), and the worst contact of every other state when whole
local function sweep(Rules: any, Content: any, plans: any, whole: boolean, solidCF: CFrame, solidSize: Vector3): ({ [string]: number }, { [string]: { number } }, { [string]: { [string]: number } }, { [string]: number })
	local hop: { [string]: number } = {}
	local over: { [string]: { number } } = {}
	local others: { [string]: { [string]: number } } = {}
	local byTimeline: { [string]: number } = {}
	for _, row in rig do
		hop[row.name] = 0
		over[row.name] = { 0, 0 }
	end
	for _, route in Content.CatRoutes do
		local plan = plans[route.id]
		for _, pet in { false, true } do
			local timeline = if plan then (if pet then plan.pet else plan.plain) else nil
			if timeline then
				local label = route.id .. (if pet then "+Pip" else "")
				local tlOver: { [string]: { number } } = {}
				for _, row in rig do
					tlOver[row.name] = { 0, 0 }
				end
				local cycle = { n = 0, routeId = route.id, pet = pet, startsAt = 0, timeline = timeline }
				for k = 0, math.floor(timeline.duration / DT) do
					local pose = Rules.poseAt(cycle, math.min(k * DT, timeline.duration - 1e-6), false)
					local inHop = pose.state == HOPUP
					if whole or inHop then
						local frames = frameSet(pose)
						for index, row in rig do
							local depth = penetration(frames[index], row.size, solidCF, solidSize)
							if inHop then
								hop[row.name] = math.max(hop[row.name], depth)
								byTimeline[label] = math.max(byTimeline[label] or 0, depth)
								for ti, limit in THRESHOLDS do
									if depth > limit then
										tlOver[row.name][ti] += DT
									end
								end
							elseif depth > 0 then
								local bucket = others[pose.state]
								if bucket == nil then
									bucket = {}
									others[pose.state] = bucket
								end
								bucket[row.name] = math.max(bucket[row.name] or 0, depth)
							end
						end
					end
				end
				for _, row in rig do
					for ti = 1, #THRESHOLDS do
						over[row.name][ti] = math.max(over[row.name][ti], tlOver[row.name][ti])
					end
				end
			end
		end
	end
	return hop, over, others, byTimeline
end
local function outingOf(timeline: any): number
	return math.max(timeline.duration, timeline.landedAt + timeline.pipSeconds)
end

local scratch = Instance.new("Folder")
scratch.Name = "D414WbScratch"
scratch.Parent = SS
local ok, err = pcall(function()
	local config = RS.Shared.Config
	local balanceClone = config.Balance:Clone()
	balanceClone.Parent = scratch
	local contentClone = config.Content:Clone()
	contentClone.Parent = scratch
	local rulesClone = RS.Shared.CatRules:Clone()
	local source = rulesClone.Source
	for _, pair in { { "require(ReplicatedStorage.Shared.Config.Balance)", "require(script.Parent.Balance)" }, { "require(ReplicatedStorage.Shared.Config.Content)", "require(script.Parent.Content)" } } do
		local s, e = string.find(source, pair[1], 1, true)
		assert(s, "CatRules no longer holds the line " .. pair[1])
		source = string.sub(source, 1, s - 1) .. pair[2] .. string.sub(source, e + 1)
	end
	rulesClone.Source = source
	rulesClone.Parent = scratch
	local Rules: any = require(rulesClone)
	local Content: any = require(contentClone)
	local Balance: any = require(balanceClone)
	local placed = marksFromWorld()
	local takeoff = assert(placed.CAT_TAKEOFF, "no CAT_TAKEOFF in the world")
	local r, u, l = counterCF.RightVector, counterCF.UpVector, counterCF.LookVector
	local hx = (math.abs(r.X) * counterSize.X + math.abs(u.X) * counterSize.Y + math.abs(l.X) * counterSize.Z) / 2
	local hy = (math.abs(r.Y) * counterSize.X + math.abs(u.Y) * counterSize.Y + math.abs(l.Y) * counterSize.Z) / 2
	local hz = (math.abs(r.Z) * counterSize.X + math.abs(u.Z) * counterSize.Y + math.abs(l.Z) * counterSize.Z) / 2
	say(string.format("placed CAT_TAKEOFF: (%.3f, %.3f, %.3f) yaw %.2f; Counter box (world) x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f; sampled every %.2f s", takeoff.position.X, takeoff.position.Y, takeoff.position.Z, math.deg(takeoff.yaw), counterCF.X - hx, counterCF.X + hx, counterCF.Y - hy, counterCF.Y + hy, counterCF.Z - hz, counterCF.Z + hz, DT))

	-- 2: the what-ifs (copies of the marks; HopUp only)
	for _, x in WHATIFS do
		local marks = table.clone(placed)
		marks.CAT_TAKEOFF = { position = V3(x, takeoff.position.Y, takeoff.position.Z), yaw = takeoff.yaw }
		local plans, issues = Rules.compileAll(marks, true)
		if #issues > 0 then
			problems += #issues
			say(string.format("what-if x %.1f: compile problems: %s", x, table.concat(issues, "; ")))
		end
		local hop, over, _, byTimeline = sweep(Rules, Content, plans, false, counterCF, counterSize)
		say(string.format("what-if CAT_TAKEOFF x %.1f: HopUp vs the Counter: %s | Head above %.2f for %.2f s, above %.2f for %.2f s | by timeline: %s", x, worst(hop, 8), THRESHOLDS[1], over.Head[1], THRESHOLDS[2], over.Head[2], worst(byTimeline, 6)))
	end

	-- 1: the placed marks, whole timelines
	local plans, issues = Rules.compileAll(placed, true)
	local configIssues = Rules.configProblems()
	problems += #issues + #configIssues
	say(string.format("fresh requires: CatRules.configProblems() = %d%s; compileAll(placed marks, withPip true) problems = %d%s", #configIssues, if #configIssues > 0 then " (" .. table.concat(configIssues, "; ") .. ")" else "", #issues, if #issues > 0 then " (" .. table.concat(issues, "; ") .. ")" else ""))
	local hop, over, others, byTimeline = sweep(Rules, Content, plans, true, counterCF, counterSize)
	say(string.format("PLACED marks, HopUp vs the Counter (max over the six timelines): %s", worst(hop, 8)))
	say(string.format("   Head above %.2f for %.2f s and above %.2f for %.2f s; Eyes above %.2f for %.2f s; Body %.2f / %.2f s; LegFL %.2f / %.2f s; LegFR %.2f / %.2f s", THRESHOLDS[1], over.Head[1], THRESHOLDS[2], over.Head[2], THRESHOLDS[1], over.Eyes[1], over.Body[1], over.Body[2], over.LegFL[1], over.LegFL[2], over.LegFR[1], over.LegFR[2]))
	say(string.format("   by timeline (worst part): %s", worst(byTimeline, 6)))
	local states: { string } = {}
	for state in others do
		table.insert(states, state)
	end
	table.sort(states)
	for _, state in states do
		say(string.format("   other state %-8s vs the Counter: %s", state, worst(others[state], 4)))
	end

	-- 4: the planner guard (invisible, players only), whole timelines, the placed marks and the old takeoff
	for _, x in { takeoff.position.X, -36.6 } do
		local marks = table.clone(placed)
		marks.CAT_TAKEOFF = { position = V3(x, takeoff.position.Y, takeoff.position.Z), yaw = takeoff.yaw }
		local guardPlans = Rules.compileAll(marks, true)
		local ghop, _, gothers = sweep(Rules, Content, guardPlans, true, guard.CFrame, guard.Size)
		local cells: { string } = {}
		for state, parts in gothers do
			table.insert(cells, string.format("%s %s", state, worst(parts, 2)))
		end
		table.sort(cells)
		say(string.format("guard (box %s at %s) vs CAT_TAKEOFF x %.1f: HopUp %s | other states: %s", tostring(guard.Size), tostring(guard.Position), x, worst(ghop, 3), table.concat(cells, " | ")))
	end

	-- 3: the outings and the schedule
	local window = Balance.Cat.OutingWindow
	for _, route in Content.CatRoutes do
		local plan = plans[route.id]
		if plan then
			local plain, pet = plan.plain, plan.pet
			local longest = outingOf(plain)
			if pet then
				longest = math.max(longest, outingOf(pet))
			end
			if longest > window[2] - window[1] then
				problems += 1
			end
			say(string.format("round %-8s plain: outing %.3f s (timeline %.3f, hop up lands at %.3f)%s; margin in the window %.2f s", route.id, outingOf(plain), plain.duration, plain.landedAt, if pet then string.format("; with Pip: outing %.3f s (timeline %.3f, lands at %.3f, Pip home %.3f after it)", outingOf(pet), pet.duration, pet.landedAt, pet.pipSeconds) else "", (window[2] - window[1]) - longest))
		end
	end
	local earliest, latest = math.huge, -math.huge
	local byRoute: { [string]: number } = {}
	local pips = 0
	for n = 0, CYCLES - 1 do
		local cycle = Rules.cycle(n, plans, nil, false)
		if cycle then
			earliest = math.min(earliest, cycle.startsAt)
			latest = math.max(latest, cycle.startsAt + outingOf(cycle.timeline))
			byRoute[cycle.routeId] = (byRoute[cycle.routeId] or 0) + 1
			if cycle.pet then
				pips += 1
			end
		end
	end
	if earliest < window[1] - 1e-6 or latest > window[2] + 1e-6 then
		problems += 1
	end
	say(string.format("%d cycles: every outing (Pip's walk home included) inside u %.3f..%.3f (window %d..%d); lantern %d, cornyard %d, wash %d, Pip in %d; Shop.WindowSeconds %d %% CycleSeconds %d = %d", CYCLES, earliest, latest, window[1], window[2], byRoute.lantern or 0, byRoute.cornyard or 0, byRoute.wash or 0, pips, Balance.Shop.WindowSeconds, Balance.Cat.CycleSeconds, Balance.Shop.WindowSeconds % Balance.Cat.CycleSeconds))
end)
scratch:Destroy()
if not ok then
	problems += 1
	say("RAISED: " .. tostring(err))
end
if SS:FindFirstChild("D414WbScratch") then
	problems += 1
	say("the scratch folder is still in ServerStorage")
end
say("PROBLEMS: " .. problems)
return table.concat(out, "\n")
