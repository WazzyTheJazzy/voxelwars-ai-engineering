assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-174-pose-feet-check.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; needs _G.D4Install (dress) and the 83 installed FolkMarks; the world is put back to "preopen")
-- The fix measured with the game's own function. FolkRules.compileRoute and FolkRules.poseAt of the place (pure modules, required in Edit) are run over the installed FolkMarks for all nine routes of Content.FolkRoutes,
-- with the five edge chains substituted in (the same substitution as d41-169) and, for the five changed routes, with the routes as they stand in the place (the "before"). The round (Balance.Contest.RoundSeconds) is
-- sampled every 0.1 s of round time; at each pose the feet position's floor is the first collidable surface a ray down from y 8 finds (RespectCanCollide, the Hub.People rigs excluded) and the deviation is feet y minus floor.
-- The samples on the four curb-step legs (e > t and t > e of each pair) are counted apart (they are the exempt step); every other sample must be within 0.05. Also prints each compiled route's total studs (3 D), speed
-- and slack, before and after. The dressings "open" and "halloween" are set with the install's dress() as in d41-169 and the world goes back to "preopen" afterwards.
local STATES = { "open", "halloween" }
local STEP_SECONDS = 0.1
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
assert(D41 and D4 and D41.solidsParams, "load d41-30 and d4-90-install first")
local FolkRules = require(RS.Shared.FolkRules)
local Content = require(RS.Shared.Config.Content)
local Balance = require(RS.Shared.Config.Balance)
local ROUND = Balance.Contest.RoundSeconds
local out = {}

local marks: { [string]: any } = {}
local n = 0
for _, inst in CS:GetTagged("FolkMark") do
	if inst:IsA("Attachment") then
		local frame = inst.WorldCFrame
		local _, yaw = frame:ToOrientation()
		marks[tostring(inst:GetAttribute("MarkId"))] = { position = frame.Position, yaw = yaw }
		n += 1
	end
end
assert(n == 83, "expected 83 installed marks, found " .. n)

local SUBS = {
	{ { "X_B1", "X_V4" }, { "X_B1", "X_B1e", "X_B1t", "X_V4" } },
	{ { "X_V4", "X_B1" }, { "X_V4", "X_B1t", "X_B1e", "X_B1" } },
	{ { "X_V2a", "X_V2b" }, { "X_V2a", "X_V2ae", "X_V2at", "X_V2b" } },
	{ { "X_V2b", "X_V2a" }, { "X_V2b", "X_V2at", "X_V2ae", "X_V2a" } },
}
local function copyStep(step: any): any
	local c = {}
	for k, v in step do
		c[k] = v
	end
	return c
end
local function withEdges(route: any): any
	local steps = {}
	local i = 1
	while i <= #route.steps do
		local hit = false
		for _, sub in SUBS do
			if route.steps[i].mark == sub[1][1] and route.steps[i + 1] and route.steps[i + 1].mark == sub[1][2] then
				table.insert(steps, copyStep(route.steps[i]))
				for k = 2, #sub[2] - 1 do
					table.insert(steps, { mark = sub[2][k], kind = "walk" })
				end
				i += 1
				hit = true
				break
			end
		end
		if not hit then
			table.insert(steps, copyStep(route.steps[i]))
			i += 1
		end
	end
	return { id = route.id, steps = steps }
end
local function isStep(a: string, b: string): boolean
	return (a == "X_B1e" and b == "X_B1t") or (a == "X_B1t" and b == "X_B1e") or (a == "X_V2ae" and b == "X_V2at") or (a == "X_V2at" and b == "X_V2ae")
end

local params = D41.solidsParams()
-- one route: compile, then sample the round
local function check(route: any, label: string): string
	local timeline, problem = FolkRules.compileRoute(route, marks, ROUND)
	if timeline == nil then
		return `{label} {route.id}: DOES NOT COMPILE: {problem}`
	end
	local samples, beyond, worst, worstAt, worstTau, curbSamples, curbWorst = 0, 0, 0, nil :: any, 0, 0, 0
	local tau = 0
	while tau < ROUND do
		local pose = FolkRules.poseAt(timeline, tau)
		local p = pose.position
		local r = workspace:Raycast(Vector3.new(p.X, 8, p.Z), Vector3.new(0, -20, 0), params)
		local dev = if r then p.Y - r.Position.Y else math.huge
		local onCurb = false
		if pose.moving and pose.stepIndex >= 2 then
			local a, b = route.steps[pose.stepIndex - 1].mark, route.steps[pose.stepIndex].mark
			onCurb = isStep(a, b)
		end
		if onCurb then
			curbSamples += 1
			if math.abs(dev) > math.abs(curbWorst) then
				curbWorst = dev
			end
		else
			samples += 1
			if math.abs(dev) > 0.05 then
				beyond += 1
			end
			if math.abs(dev) > math.abs(worst) then
				worst, worstAt, worstTau = dev, p, tau
			end
		end
		tau += STEP_SECONDS
	end
	local curbSeconds = 0
	for _, leg in timeline.legs do
		local a, b = route.steps[leg.stepIndex - 1].mark, route.steps[leg.stepIndex].mark
		if isStep(a, b) then
			curbSeconds += leg.endsAt - leg.startsAt
		end
	end
	return string.format("%s %-10s: %2d steps, %.1f studs (3 D) at %.2f studs/s, slack %.1f s | %d poses off the curb steps: worst feet minus floor %+.3f at round time %.1f (%.1f, %.1f), %d beyond 0.05 | %d poses on the curb steps (%.2f s per round): worst %+.3f", label, route.id, #route.steps, timeline.total, timeline.speed, timeline.slack, samples, worst, worstTau, if worstAt then worstAt.X else 0, if worstAt then worstAt.Z else 0, beyond, curbSamples, curbSeconds, curbWorst)
end

local CHANGED = { rosie = true, bert = true, trip_fern = true, trip_theo = true, trip_mabel = true }
local ok, err = pcall(function()
	for _, STATE in STATES do
		table.insert(out, "=== " .. STATE .. " ===")
		table.insert(out, D4.dress(STATE):split("\n")[1])
		task.wait()
		for _, route in Content.FolkRoutes do
			if CHANGED[route.id] and STATE == "open" then
				table.insert(out, check(route, "BEFORE"))
			end
			table.insert(out, check(withEdges(route), "AFTER "))
		end
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D4.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
