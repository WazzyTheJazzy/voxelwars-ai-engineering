assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-73-interaction-points.luau (world-builder, giant-pumpkin v2 drop 5 step 0 DRAFT: written in the repo, never run in Studio; Edit via execute_luau; READ ONLY; needs d41-30 and d5-70)
-- Two Test 4 proofs of reports/v2/185 (World Layout 4 and 1), geometric, on what the world holds:
-- 1. THE INTERACTION-POINT RULE. Every DuckSpot, SitSpot, PropReaction anchor, RideSpot, GameStart (the regatta, the pull lanes, the kite stand and the GuessAnchor), FlyerSpot and lane exit stands >= 3 studs
--    from the centre line of every FolkRoute leg (the 132 of d5-70, in the plan) and from every FolkMark where a person stands still (pause, linger, tend, gather, home); GameStarts, PropReactions,
--    SitSpots and RideSpots also stand >= 14 studs from those stand-still marks. People never collide and only yield to the LOCAL character, so a walker would walk through a hidden duckling, another
--    player sitting down, or a player at a prompt. A spot that fails moves along its prop; a proved leg is never moved for a spot.
--    The points are read from the world: the Attachments tagged DuckSpot, SitSpot, PropReaction, RideSpot and GameStart under Workspace.Map, and the Attachments named FlyerSpot<n> and Lane<n>Exit.
--    Run it after stage B (before it, only the stage A points that exist are counted and the counts say so).
-- 2. THE CART. The Guess stand's cart (StandCart, four TrolleyCart units in a 2 x 2 bed, x 114..122 and z -87..-81, at x 116 or 120 and z -85.5 or -82.5: GM decision 22 translated by the layout plan's
--    (+13, 0, -2), reports/v2/192 G2) stands >= 4 studs from every FolkRoute leg after the trips' crossing moved to z -104.5 (the plan measures 16.9). It is measured on the built StandCart when stage B is
--    applied, else on the footprint the TrolleyCart model gives at those places. The GuessAnchor (110.5, 1, -84) is read from the world like every GameStart: the plan measures it 30.8 from the nearest
--    stand-still mark (R1; the rule asks 14). Every point the layout plan moves is read from the world, so this chunk is the re-run the plan asks for under the interaction rule: the GuessAnchor, the
--    GuessStand's GameCamera, the PullSign's lane exits (Lane<n>Exit, unchanged at x 74) and the KiteSign's neighbours are checked where they now stand.
-- 3. THE DUCK SPOTS' OWN CLAUSES (World Layout, Lost Ducklings): each DuckSpot stands 4 or more studs from a Trail route (the required routes of d41-30: hub, own-bed and walk-bed polylines; it needs
--    D41.req, which d41-42-zone3.luau or D41.routes("open") fills; without it that clause is reported as not run), and every DuckSpot and every game stand is reachable by the no-jump path agent from the
--    green (FolkMark X_N6C7, the green's west side): the planner must report Success.
-- 4. THE GUESS SIGN'S SIGHTLINE (report 190b Part 3): the GuessSign, now at (110, 2, -76) (the layout plan's translation of (97, 0, -74), the sign on the ground), hides none of the Stake's card from the
--    GameCamera (103, 9, -72) (11 x 11 samples; 0 expected, a failure otherwise). The translation is rigid, so 187d's proof (the card hides 0 of 441 samples) holds unchanged; this measures it again.
local CS = game:GetService("CollectionService")
local MAP = workspace:WaitForChild("Map")
local D41: any = (_G :: any).D41
local P: any = (_G :: any).D5Proof
assert(D41 and D41.pointSegDist and D41.segRectDist and P and P.legs and P.standing, "load d41-30 and d5-70-marks-routes first")
local M = P.marks

local NEAR_LEG, NEAR_STANDING, NEAR_STANDING_STRICT, CART_LEG = 3, 3, 14, 4
-- the Tags table of architecture-v2-drop5 (World Layout, Tags) and the two untagged classes. SitSpot is 21, not the table's 22: decision 18 (report 187b) skips HayBaleStack_04's seat, which no point of
-- its top face can place 14 studs from P2 (SIT_SKIP in d5-23-pieces-b.luau); the table's number comes back with that seat, or with one found elsewhere on the green.
-- Drop 5, CORE GAMES FIRST (Aiden, 2026-10-24, the Game Master's scope change): the pull lanes (B04: three GameStarts and three lane exits), the kite game (B07: one GameStart and six FlyerSpots) and S3's
-- RideSpot are held, so CORE_ONLY reads GameStart 2 (regatta, guess), RideSpot 0, FlyerSpot 0 and LaneExit 6 (the six regatta lanes'); false is the whole stage B for the follow-up release
local CORE_ONLY = false -- Drop 5.1 (report 241): the pull lanes (B04) and the kite game (B07) stand, so the whole stage B is read; true is the core-games release (Drop 5)
local EXPECT_FULL: { [string]: number } = { GameStart = 6, DuckSpot = 16, PropReaction = 5, SitSpot = 21, RideSpot = 1, FlyerSpot = 6, LaneExit = 9 } -- RideSpot 1: B14, S3's trailer ride spot on the big tractor's Trailer (Drop 5.1, report 239 5.3)
local EXPECT_CORE: { [string]: number } = { GameStart = 2, DuckSpot = 16, PropReaction = 5, SitSpot = 21, RideSpot = 0, FlyerSpot = 0, LaneExit = 6 }
local EXPECT: { [string]: number } = if CORE_ONLY then EXPECT_CORE else EXPECT_FULL
local STRICT: { [string]: boolean } = { GameStart = true, PropReaction = true, SitSpot = true, RideSpot = true }

type Point = { cls: string, name: string, x: number, z: number }
local points: { Point } = {}
local function rel(inst: Instance): string
	return (string.gsub(inst:GetFullName(), "^Workspace%.Map%.", ""))
end
for _, tag in { "GameStart", "DuckSpot", "PropReaction", "SitSpot", "RideSpot" } do
	for _, inst in CS:GetTagged(tag) do
		if inst:IsA("Attachment") and inst:IsDescendantOf(MAP) then
			local pos = inst.WorldPosition
			table.insert(points, { cls = tag, name = rel(inst), x = pos.X, z = pos.Z })
		end
	end
end
for _, d in MAP:GetDescendants() do
	if d:IsA("Attachment") then
		local cls = if string.match(d.Name, "^FlyerSpot%d+$") then "FlyerSpot" elseif string.match(d.Name, "^Lane%d+Exit$") then "LaneExit" else nil
		if cls then
			local pos = d.WorldPosition
			table.insert(points, { cls = cls, name = rel(d), x = pos.X, z = pos.Z })
		end
	end
end

local out: { string } = {}
local failing = 0
local perClass: { [string]: { n: number, leg: number, legWho: string, mark: number, markWho: string, fails: number } } = {}
for _, p in points do
	local legBest, legWho = math.huge, ""
	for _, lg in P.legs do
		local a, b = M[lg[1]], M[lg[2]]
		local d = D41.pointSegDist(p.x, p.z, a.x, a.z, b.x, b.z)
		if d < legBest then
			legBest, legWho = d, lg[1] .. ">" .. lg[2]
		end
	end
	local markBest, markWho = math.huge, ""
	for _, id in P.standing do
		local m = M[id]
		local d = math.sqrt((p.x - m.x) ^ 2 + (p.z - m.z) ^ 2)
		if d < markBest then
			markBest, markWho = d, id
		end
	end
	local strict = STRICT[p.cls] == true
	local pass = legBest >= NEAR_LEG and markBest >= NEAR_STANDING and (not strict or markBest >= NEAR_STANDING_STRICT)
	local c = perClass[p.cls]
	if not c then
		c = { n = 0, leg = math.huge, legWho = "", mark = math.huge, markWho = "", fails = 0 }
		perClass[p.cls] = c
	end
	c.n += 1
	if legBest < c.leg then
		c.leg, c.legWho = legBest, legWho
	end
	if markBest < c.mark then
		c.mark, c.markWho = markBest, markWho
	end
	if not pass then
		c.fails += 1
		failing += 1
		table.insert(out, string.format("FAIL %-12s %-58s (%7.1f, %7.1f): nearest leg %.1f %s, nearest standing mark %.1f %s%s", p.cls, p.name, p.x, p.z, legBest, legWho, markBest, markWho, if strict then " (needs 14 from a standing mark, 3 from a leg)" else " (needs 3)"))
	end
end
local classNames: { string } = {}
for cls in EXPECT do
	table.insert(classNames, cls)
end
table.sort(classNames)
local countOff = 0
for _, cls in classNames do
	local c = perClass[cls] or { n = 0, leg = math.huge, legWho = "-", mark = math.huge, markWho = "-", fails = 0 }
	if c.n ~= EXPECT[cls] then
		countOff += 1
	end
	table.insert(out, string.format("%-12s %2d points (the Tags table: %2d)%s | nearest leg %s at %.1f | nearest standing mark %s at %.1f | %d failing", cls, c.n, EXPECT[cls], if c.n == EXPECT[cls] then "" else " COUNT DIFFERS", c.legWho, c.leg, c.markWho, c.mark, c.fails))
end

-- 2. the cart
local function cartRect(): (number, number, number, number, string)
	local field = MAP:FindFirstChild("FestivalField")
	local stand = field and field:FindFirstChild("GuessStand")
	local cart = stand and stand:FindFirstChild("StandCart")
	if cart then
		local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
		for _, d in cart:GetDescendants() do
			if d:IsA("BasePart") then
				local cf, sz = d.CFrame, d.Size
				local hx = (math.abs(cf.RightVector.X) * sz.X + math.abs(cf.UpVector.X) * sz.Y + math.abs(cf.LookVector.X) * sz.Z) / 2
				local hz = (math.abs(cf.RightVector.Z) * sz.X + math.abs(cf.UpVector.Z) * sz.Y + math.abs(cf.LookVector.Z) * sz.Z) / 2
				x0, x1 = math.min(x0, cf.X - hx), math.max(x1, cf.X + hx)
				z0, z1 = math.min(z0, cf.Z - hz), math.max(z1, cf.Z + hz)
			end
		end
		return x0, x1, z0, z1, "the built FestivalField.GuessStand.StandCart"
	end
	local L: any = (_G :: any).D5Lib
	assert(L and L.haveModel("TrolleyCart"), "neither the StandCart is built nor the TrolleyCart model registered (load d5-20-lib and d5-22-models)")
	local cm = L.decode("TrolleyCart")
	local boxes = {}
	for _, dx in { 116, 120 } do
		for _, dz in { -85.5, -82.5 } do
			for _, b in L.boxesOf(cm, "Cart", dx, 0, dz, nil) do
				table.insert(boxes, b)
			end
		end
	end
	local c, s = L.boxBounds(boxes)
	return c.X - s.X / 2, c.X + s.X / 2, c.Z - s.Z / 2, c.Z + s.Z / 2, "planned from the TrolleyCart model, four units at x 116 and 120, z -85.5 and -82.5 (stage B not applied)"
end
local x0, x1, z0, z1, cartWhat = cartRect()
local cx, cz, hx, hz = (x0 + x1) / 2, (z0 + z1) / 2, (x1 - x0) / 2, (z1 - z0) / 2
local cartBest, cartWho = math.huge, ""
for _, lg in P.legs do
	local a, b = M[lg[1]], M[lg[2]]
	local d = D41.segRectDist(a.x, a.z, b.x, b.z, cx, cz, 1, 0, hx, hz)
	if d < cartBest then
		cartBest, cartWho = d, lg[1] .. ">" .. lg[2]
	end
end
table.insert(out, string.format("StandCart footprint x %.2f..%.2f, z %.2f..%.2f (%s): nearest FolkRoute leg %s at %.2f (needs %d or more): %s", x0, x1, z0, z1, cartWhat, cartWho, cartBest, CART_LEG, if cartBest >= CART_LEG then "PASS" else "FAIL"))
if cartBest < CART_LEG then
	failing += 1
end

-- 3. the DuckSpots: 4 or more from a required Trail route, and reachable on foot (no jump) from the green
local DUCK_TRAIL = 4
local req = D41.req
if req then
	local worst, worstWho, bad = math.huge, "", 0
	for _, p in points do
		if p.cls == "DuckSpot" then
			local best = math.huge
			for _, set in { req.hub, req.bed } do
				for _, r in set do
					for i = 1, #r.pts - 1 do
						local a, b = r.pts[i], r.pts[i + 1]
						best = math.min(best, D41.pointSegDist(p.x, p.z, a.X, a.Z, b.X, b.Z))
					end
				end
			end
			if best < worst then
				worst, worstWho = best, p.name
			end
			if best < DUCK_TRAIL then
				bad += 1
				table.insert(out, string.format("FAIL DuckSpot %s is %.1f studs from a required Trail route (needs %d)", p.name, best, DUCK_TRAIL))
			end
		end
	end
	failing += bad
	table.insert(out, string.format("DuckSpots against the required Trail routes (%s dressing): nearest %.1f at %s, %d under %d studs", tostring(req.tag), worst, worstWho, bad, DUCK_TRAIL))
else
	table.insert(out, "DuckSpots against the required Trail routes: NOT RUN (D41.req is empty: run d41-42-zone3.luau or D41.routes(\"open\") first)")
end
local green = M.X_N6C7
assert(green, "no FolkMark X_N6C7 (the green's west side)")
local reachN, reachBad = 0, 0
for _, p in points do
	local startsHere = p.cls == "GameStart" and (string.find(p.name, "Lane%d") == nil or string.find(p.name, "Lane1Start") ~= nil)
	if p.cls == "DuckSpot" or startsHere then
		local floorPos = D41.floorAt(p.x, p.z)
		if not floorPos then
			-- D41.floorAt casts from a low height and cannot see the windmill's summit (Spot16 at (353, 24, 153), the Kite Hill top, report 227): a second ray from y 60 reads the floor there
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			local hub = MAP:FindFirstChild("Hub")
			local people = if hub then hub:FindFirstChild("People") else nil
			rp.FilterDescendantsInstances = if people then { people } else {}
			rp.RespectCanCollide = true
			local hit = workspace:Raycast(Vector3.new(p.x, 60, p.z), Vector3.new(0, -120, 0), rp)
			floorPos = if hit then hit.Position else nil
		end
		if not floorPos then
			reachBad += 1
			table.insert(out, string.format("FAIL reach %s %s: no floor under (%.1f, %.1f)", p.cls, p.name, p.x, p.z))
			continue
		end
		local status = D41.plan(Vector3.new(green.x, green.y + 0.1, green.z), floorPos + Vector3.new(0, 0.1, 0))
		reachN += 1
		if status ~= "Success" then
			reachBad += 1
			table.insert(out, string.format("FAIL reach %s %s at (%.1f, %.1f): the planner says %s from the green", p.cls, p.name, p.x, p.z, status))
		end
	end
end
failing += reachBad
table.insert(out, string.format("reach on foot from the green (X_N6C7): %d targets planned (the DuckSpots, the regatta, guess and kite stands and the first pull lane), %d not reachable", reachN, reachBad))

-- 4. THE GUESS SIGN'S SIGHTLINE (report 190b Part 3). GuessSign stands at (110, 2, -76), 6 wide and 4 tall, on the ground (at z -76 beside the old stand it hid 58 percent of the card: 187c measured it, 190 #4
--    asked; the layout plan moves the unit by (+13, 0, -2)); the GameCamera is at (103, 9, -72) and the Stake's card (2.5 wide, y 1..3.5, the "?" on its -X face) at (111.5, 0, -81). Sample the card's face on an 11 x 11 grid and count the samples whose straight line from the
--    camera passes through the sign's box: 0 are expected, and any is a failure. Read from the built parts, so it runs once stage B is applied.
local function hitsBox(part: BasePart, a: Vector3, b: Vector3): boolean
	local o = part.CFrame:PointToObjectSpace(a)
	local d = part.CFrame:PointToObjectSpace(b) - o
	local h = part.Size / 2
	local t0, t1 = 0, 1
	for _, axis in { "X", "Y", "Z" } do
		local oa, da, ha = (o :: any)[axis], (d :: any)[axis], (h :: any)[axis]
		if math.abs(da) < 1e-9 then
			if math.abs(oa) > ha then
				return false
			end
		else
			local s0, s1 = (-ha - oa) / da, (ha - oa) / da
			if s0 > s1 then
				s0, s1 = s1, s0
			end
			t0, t1 = math.max(t0, s0), math.min(t1, s1)
			if t0 > t1 then
				return false
			end
		end
	end
	return true
end
local guessField = MAP:FindFirstChild("FestivalField")
local guessStand = guessField and guessField:FindFirstChild("GuessStand")
local guessSign = guessStand and guessStand:FindFirstChild("GuessSign")
local guessStake = guessStand and guessStand:FindFirstChild("Stake")
local guessCamera = guessStand and guessStand:FindFirstChild("GameCamera", true)
if guessSign and guessSign:IsA("BasePart") and guessStake and guessStake:IsA("BasePart") and guessCamera and guessCamera:IsA("Attachment") then
	local camPos = guessCamera.WorldPosition
	local cardHalfY = guessStake.Size.Y / 2
	local hidden, total, lowHidden, lowTotal = 0, 0, 0, 0
	for i = 0, 10 do
		for j = 0, 10 do
			-- the card is the upper 2.5 studs of the Stake (the 1-stud post under it is not the card); its face is the -Z side of the union, which the 90 degree turn puts on -X
			local ly = -cardHalfY + 1 + (2 * cardHalfY - 1) * j / 10
			local lx = (i / 10 - 0.5) * guessStake.Size.X
			local target = guessStake.CFrame:PointToWorldSpace(Vector3.new(lx, ly, -guessStake.Size.Z / 2))
			local covered = hitsBox(guessSign, camPos, target)
			total += 1
			if covered then
				hidden += 1
			end
			if j <= 3 then
				lowTotal += 1
				if covered then
					lowHidden += 1
				end
			end
		end
	end
	table.insert(out, string.format("GuessSign sightline (190b Part 3): the sign at (%.1f, %.1f, %.1f) hides %d of %d samples of the Stake's card from the GameCamera (%.0f%%; 0 expected), %d of the %d in its lowest four rows (the \"?\" dot): %s", guessSign.Position.X, guessSign.Position.Y, guessSign.Position.Z, hidden, total, 100 * hidden / total, lowHidden, lowTotal, if hidden == 0 then "PASS" else "FAIL"))
	if hidden > 0 then
		failing += 1
	end
else
	table.insert(out, "GuessSign sightline (190b Part 3): NOT RUN (the Guess stand's GuessSign, Stake and GameCamera are not built: stage B not applied)")
end

table.insert(out, if failing == 0 and countOff == 0 then `INTERACTION POINTS: PASS ({#points} points, the cart {string.format("%.1f", cartBest)} from the nearest leg)` elseif failing == 0 then `INTERACTION POINTS: the rule holds for the {#points} points found, but {countOff} class count(s) differ from the Tags table (stage B not applied yet, or a prop missing)` else `INTERACTION POINTS: {failing} FAIL (the FAIL lines above): a spot moves along its prop, a leg never moves for a spot; a spot that cannot is the architect's call; a sign sightline that fails is the designer's`)
return table.concat(out, "\n")
