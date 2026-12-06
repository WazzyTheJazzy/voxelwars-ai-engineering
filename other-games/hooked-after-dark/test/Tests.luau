--!nocheck
--[[
	Hooked After Dark v4 — end-to-end test suite.
	Each test boots a fresh simulated server, joins bot players, and plays the real game code.
	A test FAILS if any check fails OR any script anywhere throws an error.
]]

local Kit = require("./lib/Kit")
local V3 = Kit.V3
local task = Kit.task
local S = Kit.S
local Engine = Kit.Engine
local CFrame = Engine.datatypes.CFrame

local T = {}
local tests = {}
local function test(name, opts, fn)
	if type(opts) == "function" then
		fn, opts = opts, {}
	end
	table.insert(tests, { name = name, fn = fn, timeout = opts.timeout or 300, allowErrors = opts.allowErrors })
end
T.tests = tests

local function shared(w, name)
	return w:serverRequire(w.services.ReplicatedStorage.Shared[name])
end

---------------------------------------------------------------------------
-- BOOT
---------------------------------------------------------------------------
test("boot: server starts clean and builds everything", function(t)
	local w = Kit.boot()
	local map = w.workspace:FindFirstChild("Map")
	t.check(map ~= nil, "Map built")
	t.check(w.services.ServerStorage:FindFirstChild("Rod") ~= nil, "Rod tool template exists")
	t.check(w.services.ServerStorage:FindFirstChild("Lurker") ~= nil, "Lurker template exists")
	t.check(#map.Plots:GetChildren() == 8, "8 aquarium plots")
	local remotes = w.services.ReplicatedStorage:FindFirstChild("Remotes")
	t.check(remotes ~= nil and #remotes:GetChildren() >= 28, "Remotes folder with all events")
	t.check(w.services.ReplicatedStorage:GetAttribute("Phase") == "Day", "clock started (Day)")
	local WB = Kit.serverModule(w, "WorldBuilder")
	t.check(string.sub(WB.Info.pondCheck, 1, 2) == "OK", "pond check passes: " .. WB.Info.pondCheck)
	t.check(map:FindFirstChild("PartWater") == nil, "no fallback water needed")
end)

test("boot: unpublished place (.rbxlx opened from disk) is still fully playable", function(t)
	local w = Kit.boot({ published = false })
	local p, ok = Kit.join(w, "Tester")
	t.require(ok, "player loaded with state")
	Kit.goTo(w, p, "safe")
	t.check(Kit.fishOnce(w, p, 0.15) == "caught", "first cast catches a fish")
end)

test("boot: Studio with API access OFF is playable (no saving)", function(t)
	local w = Kit.boot({ apiAccess = false })
	local p, ok = Kit.join(w, "Tester")
	t.require(ok, "player loaded")
	Kit.goTo(w, p, "safe")
	t.check(Kit.fishOnce(w, p, 0.15) == "caught", "can fish")
end)

---------------------------------------------------------------------------
-- THE STORY + SEEING THE CATCH
---------------------------------------------------------------------------
test("story: new players get the Brainrot Meteor intro (skippable); casting skips it", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Newbie")
	local intro = w:findGui(p, "Intro")
	t.require(Kit.waitUntil(function()
		return intro.Visible
	end, 4), "intro plays for a brand-new player")
	local Config = shared(w, "Config")
	task.wait(0.1)
	t.check(Kit.text(w, p, "IntroCaption") == Config.IntroLines[1], "first line: " .. tostring(Kit.text(w, p, "IntroCaption")))
	t.check(w.workspace.CurrentCamera.CameraType == Engine.Enum.CameraType.Scriptable, "camera tours the lake")
	task.wait(2.5)
	t.check(Kit.text(w, p, "IntroCaption") == Config.IntroLines[2], "it moves on to the next line")
	w:click(p, w:findGui(p, "IntroSkip"))
	task.wait(0.1)
	t.check(not intro.Visible and w.workspace.CurrentCamera.CameraType == Engine.Enum.CameraType.Custom, "skip hands the camera back")
	-- second player: casting immediately skips the intro instead of fighting it
	local q = Kit.join(w, "Eager")
	task.wait(1.6)
	Kit.goTo(w, q, "safe")
	t.check(Kit.fishOnce(w, q, 0.15) == "caught", "casting during the intro works")
	t.check(not w:findGui(q, "Intro").Visible, "the intro got out of the way")
	-- returning players never see it
	local d = Kit.data(w, q)
	t.check(d.stats.caught > 0, "has a catch")
	w:removePlayer(q)
	task.wait(1)
	local q2 = Kit.join(w, "Eager", { userId = q.UserId })
	task.wait(3)
	t.check(not w:findGui(q2, "Intro").Visible, "no intro for returning players")
	_ = d
end)

test("the catch on screen: the hooked fish bites, fights on the line, flies to you, you hold it up", { timeout = 400 }, function(t)
	local w = Kit.boot({ longDay = true })
	local p = Kit.join(w, "Angler")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15) -- tutorial
	local d = Kit.data(w, p)
	d.power = shared(w, "Formulas").powerForDistance(200)
	d.bag = {}
	local Drop = Kit.clientDrop(w, p)
	w:activateTool(p)
	t.require(Kit.waitUntil(function()
		return Drop.state ~= nil
	end, 3), "drop started")
	local st = Drop.state
	t.check(st.fishId ~= nil, "the client knows which fish is down there (" .. tostring(st.fishId) .. ")")
	Kit.waitUntil(function()
		return st.phase == "bite"
	end, 10)
	task.wait(0.2)
	local fx = w.workspace:FindFirstChild("DropFX")
	local hooked = fx and fx:FindFirstChild("HookedFish")
	t.require(hooked ~= nil, "the fish model swims in at the bottom")
	t.check(hooked:GetAttribute("FishId") == st.fishId, "…and it's the fish that will be caught")
	t.check(Kit.screenHas(w, p, "BIT!"), "the screen names the fish that bit")
	Kit.waitUntil(function()
		return st.phase == "climb"
	end, 10)
	task.wait(0.3)
	local lure = fx:FindFirstChild("LocalLure")
	t.check((hooked:GetPivot().Position - lure.Position).Magnitude < 6, "it fights on the line right below the lure")
	local p0 = hooked:GetPivot()
	task.wait(0.1)
	t.check(p0 ~= hooked:GetPivot(), "it thrashes")
	Kit.playDrop(w, p, 0.15)
	t.check(Kit.waitUntil(function()
		return p.Character:FindFirstChild("HeldFish") ~= nil
	end, 2), "you hold your catch up over your head (server-side: everyone sees it)")
	t.check(Kit.screenHas(w, p, "“"), "the catch popup tells its story")
	local held = p.Character:FindFirstChild("HeldFish")
	t.check(held and held:GetAttribute("FishId") == st.fishId, "holding the right fish")
	local bagFish = d.bag[#d.bag]
	t.check(bagFish and bagFish.id == st.fishId and bagFish.m == st.mutation, "bag fish = the one you watched (incl. mutation)")
	t.check(Kit.waitUntil(function()
		return p.Character:FindFirstChild("HeldFish") == nil
	end, 5), "…for a few seconds")
end)

test("fish pose: every frame from bite to hand, the fish is back-up and hangs by its mouth on the line", { timeout = 600 }, function(t)
	local w = Kit.boot({ longDay = true })
	local p = Kit.join(w, "Angler")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15)
	local d = Kit.data(w, p)
	d.power = shared(w, "Formulas").powerForDistance(200)
	d.bag = {}
	local Drop = Kit.clientDrop(w, p)
	-- a sampler that watches every hooked/flying fish model, every frame
	local worstUp, frames, worstMouth, mouthFrames = 1, 0, 0, 0
	local sampling = true
	task.spawn(function()
		while sampling do
			local fx = w.workspace:FindFirstChild("DropFX")
			for _, holder in { fx, w.workspace } do
				if holder then
					for _, m in holder:GetChildren() do
						if m.Name == "HookedFish" and m.PrimaryPart then
							local up = m:GetPivot().UpVector.Y
							worstUp = math.min(worstUp, up)
							frames += 1
						end
					end
				end
			end
			local st = Drop.state
			if st and st.phase == "climb" and not st.done and fx and fx:FindFirstChild("HookedFish") then
				local lure = fx:FindFirstChild("LocalLure")
				local mouth = fx.HookedFish.PrimaryPart:FindFirstChild("Mouth")
				if lure and mouth then
					local hook = lure.Position - V3.new(0, Drop.LEADER, 0)
					worstMouth = math.max(worstMouth, (mouth.WorldPosition - hook).Magnitude)
					mouthFrames += 1
				end
			end
			task.wait(1 / 60)
		end
	end)
	w:activateTool(p)
	t.require(Kit.waitUntil(function()
		return Drop.state ~= nil
	end, 3), "drop started")
	local st = Drop.state
	local fx = w.workspace:FindFirstChild("DropFX")
	-- the main line: surface → lure
	local lure = fx:FindFirstChild("LocalLure")
	local mainLine = false
	for _, b in fx:GetChildren() do
		if b:IsA("Beam") and b.Attachment1 == lure:FindFirstChild("LineEnd") and b.Attachment0 and b.Attachment0.Parent.Name == "LineTop" then
			mainLine = true
		end
	end
	t.check(mainLine, "a line runs from the surface down to the lure")
	Kit.waitUntil(function()
		return st.phase == "climb"
	end, 15)
	task.wait(0.5)
	local hooked = fx:FindFirstChild("HookedFish")
	t.require(hooked ~= nil and hooked.PrimaryPart ~= nil, "hooked fish has a PrimaryPart")
	local mouth = hooked.PrimaryPart:FindFirstChild("Mouth")
	t.require(mouth ~= nil, "hooked fish has a Mouth attachment")
	local leader = false
	for _, b in fx:GetChildren() do
		if b:IsA("Beam") and b.Attachment0 == lure:FindFirstChild("LineEnd") and b.Attachment1 == mouth then
			leader = true
		end
	end
	t.check(leader, "the leader line connects the lure to the fish's mouth")
	local cf = hooked:GetPivot()
	t.check((mouth.WorldPosition - cf.Position):Dot(cf.LookVector) > 1, "the mouth is at the fish's front (-Z)")
	t.check(mouth.WorldPosition.Y > cf.Position.Y, "it hangs nose-up from the hook (mouth above its body)")
	Kit.playDrop(w, p, 0.15)
	t.check(Kit.waitUntil(function()
		return p.Character:FindFirstChild("HeldFish") ~= nil
	end, 2), "landed")
	task.wait(0.8) -- let the fly-to-player arc finish under the sampler
	t.check(mouthFrames > 30 and worstMouth < 0.01, string.format("the mouth stays on the hook every climb frame (%d frames, worst %.3f studs)", mouthFrames, worstMouth))
	t.check(frames > 60 and worstUp > 0.3, string.format("back up on every frame: bite, climb and the flight to you (%d frames, lowest UpVector.Y %.2f)", frames, worstUp))
	-- held up on the server: level-ish, back up, welded into the character, owned by the player
	local held = p.Character:FindFirstChild("HeldFish")
	local hcf = held:GetPivot()
	t.check(hcf.UpVector.Y > 0.9, string.format("the held fish is right-side up (UpVector.Y %.2f)", hcf.UpVector.Y))
	t.check(math.abs(hcf.LookVector.Y) < 0.3, "held level above the head, side-on")
	local part = held.PrimaryPart
	t.check(part and not part.Anchored and part.Massless and part:FindFirstChildOfClass("WeldConstraint") ~= nil, "welded (unanchored, massless) to the character")
	local root = p.Character:FindFirstChild("HumanoidRootPart")
	if root and not root.Anchored then
		t.check(root:GetNetworkOwner() == p, "the player owns the character assembly the fish is welded into")
	end
	-- and a lost fish dives away back-up too
	d.power = shared(w, "Formulas").powerForDistance(800)
	worstUp, frames = 1, 0
	local sawLoss = false
	for _ = 1, 3 do
		task.wait(4)
		w:activateTool(p)
		Kit.waitUntil(function()
			return Drop.state ~= nil
		end, 3)
		local s2 = Drop.state
		Kit.waitUntil(function()
			return s2 == nil or s2.done or Drop.state == nil
		end, 40) -- never dodges
		task.wait(1.2)
		if #d.bag == 1 then
			sawLoss = true
			break
		end
		d.bag = { d.bag[1] }
	end
	sampling = false
	t.check(not sawLoss or worstUp > 0.3, string.format("an escaping fish stays back-up as it dives away (lowest UpVector.Y %.2f)", worstUp))
end)

test("fish pose: the maths never turns a fish upside down, whatever the direction", function(t)
	local w = Kit.boot()
	local FishPose = shared(w, "FishPose")
	local worst = 1
	local dirs = { V3.new(0, 1, 0), V3.new(0, -1, 0), V3.new(0, 1, 0.0001), V3.new(1, 0, 0), V3.new(-3, 5, 2), V3.new(0.2, -9, -0.1), V3.new(0, 0, 0) }
	for _, dir in dirs do
		local r = FishPose.along(dir, V3.new(0, 0, -1))
		worst = math.min(worst, r.UpVector.Y)
		for k = 0, 200 do
			local tt = k * 0.037
			local h = FishPose.hooked(V3.new(0, 0, 0), dir, V3.new(0, 0, -2), tt, 1)
			worst = math.min(worst, h.UpVector.Y)
		end
	end
	t.check(worst > 0.3, string.format("lowest UpVector.Y over every pose: %.2f", worst))
	-- the old bug's case: the lure straight above the fish (a degenerate lookAt)
	local h = FishPose.hooked(V3.new(5, 10, 5), V3.new(0, 1, 0), V3.new(0, 0, -2), 0, 0)
	local mouthWorld = h * V3.new(0, 0, -2)
	t.check((mouthWorld - V3.new(5, 10, 5)).Magnitude < 1e-4, "hooked(): the mouth lands exactly on the hook")
	t.check(h.LookVector.Y > 0.5 and h.LookVector.Y < 0.9, "…hanging nose-up at the hang pitch, not vertical")
end)

test("the catch on screen: an escaped fish swims away; pool fish fight at the bobber", { timeout = 600 }, function(t)
	local w = Kit.boot({ longDay = true })
	local p = Kit.join(w, "Angler")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15)
	local d = Kit.data(w, p)
	d.power = shared(w, "Formulas").powerForDistance(800)
	local Drop = Kit.clientDrop(w, p)
	local sawAway = false
	for _ = 1, 3 do
		d.bag = {}
		w:activateTool(p)
		Kit.waitUntil(function()
			return Drop.state ~= nil
		end, 3)
		local st = Drop.state
		Kit.waitUntil(function()
			return st.done or Drop.state == nil
		end, 30) -- never dodges
		task.wait(0.2)
		for _, c in w.workspace:GetChildren() do
			if c.Name == "HookedFish" then
				sawAway = true
			end
		end
		task.wait(1.5)
		if sawAway then
			break
		end
	end
	t.check(sawAway, "a lost fish visibly swims away")
	t.check(p.Character:FindFirstChild("HeldFish") == nil, "nothing to hold up")
	-- pool fishing on the waterfall
	Kit.goLedge(w, p, 1)
	d.bag = {}
	w:activateTool(p)
	t.require(Kit.waitUntil(function()
		return w.workspace:FindFirstChild("PoolFish") ~= nil
	end, 12), "the fish breaks the surface of the pool on the bite")
	local pf = w.workspace.PoolFish
	local WB = Kit.serverModule(w, "WorldBuilder")
	t.check((pf:GetPivot().Position - WB.Info.ledges[1].pool.Position).Magnitude < 4, "…right at the bobber")
	Kit.playReel(w, p, 0.15)
	t.check(Kit.waitUntil(function()
		return p.Character:FindFirstChild("HeldFish") ~= nil
	end, 2), "landed → held up")
end)

test("story: picnic junk drifts into the sinkhole and sinks toward the Core", { timeout = 200 }, function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Watcher")
	local Config = shared(w, "Config")
	local folder = w.workspace:FindFirstChild("DebrisFX")
	t.require(folder ~= nil, "debris exists")
	t.check(#folder:GetChildren() == Config.DEBRIS_COUNT, "a lake full of floating junk")
	local hole = Config.SINKHOLE_CENTER
	local function avgDist()
		local sum = 0
		for _, m in folder:GetChildren() do
			sum += ((m:GetPivot().Position - hole) * V3.new(1, 0, 1)).Magnitude
		end
		return sum / #folder:GetChildren()
	end
	local d0 = avgDist()
	task.wait(5)
	t.check(avgDist() < d0, "it drifts toward the sinkhole")
	local sank = false
	local start = S.now
	while S.now - start < 90 and not sank do
		for _, m in folder:GetChildren() do
			if m:GetPivot().Position.Y < -3 then
				sank = true
			end
		end
		task.wait(0.5)
	end
	t.check(sank, "pieces get pulled under at the hole")
	t.check(#folder:GetChildren() == Config.DEBRIS_COUNT, "and new junk keeps floating in")
	t.check(string.find(w.workspace.Map.LakeSign:FindFirstChild("Text", true).Text, "HOOK LAKE") ~= nil, "the lake sign tells the story")
	_ = p
end)

---------------------------------------------------------------------------
-- WORLD GEOMETRY (the v3 bugs: "deck glitches in the ground", "pond is just sand")
---------------------------------------------------------------------------
for _, legacy in { false, true } do
test("pond: real water basin with banks; nothing intersects the terrain" .. (if legacy then " (pre-Shorelines water)" else " (Shorelines water)"), function(t)
	local w = Kit.boot({ legacyWater = legacy })
	local Config = shared(w, "Config")
	local map = w.workspace.Map
	-- water along the whole lake, at the surface and deep down; mud bed below
	for _, z in { 6, 200, 500, 900, 1300 } do
		local x = Config.lakeCenterX(z)
		t.check(w:materialAt(V3.new(x, -2, z)) == "Water", "water just below the surface at z=" .. z)
		t.check(w:materialAt(V3.new(x, -30, z)) == "Water", "water 30 studs deep at z=" .. z)
		t.check(w:materialAt(V3.new(x, -38, z)) == "Mud", "mud lake bed at z=" .. z)
		t.check(w:materialAt(V3.new(x, 2, z)) == "Air", "open air above the water at z=" .. z)
	end
	-- the things that were broken in Studio: real water right under the dock, a sloping beach,
	-- a bowl-shaped lake (not a flat-bottomed box), water at the foot of the waterfall
	for _, z in { 4, 12, 24, 34 } do
		t.check(w:materialAt(V3.new(0, -2, z)) == "Water", "water under the pier at z=" .. z)
	end
	local zc = 200
	local cx, hw = Config.lakeCenterX(zc), Config.lakeHalfWidth(zc)
	t.check(w:materialAt(V3.new(cx + hw - 1, -2, zc)) == "Water", "shallow water reaches the edge")
	local beachTop = w:groundTop(cx + hw + 4, zc)
	t.check(beachTop > Config.WATER_LEVEL and beachTop < Config.GROUND_Y, "a beach slopes up from the water (top " .. tostring(beachTop) .. ")")
	t.check(w:materialAt(V3.new(cx + hw + 4, beachTop - 1, zc)) == "Sand", "the beach is sand")
	t.check(w:materialAt(V3.new(cx + hw - 4, -30, zc)) ~= "Water" and w:materialAt(V3.new(cx, -30, zc)) == "Water", "the lake is a bowl (deep in the middle, shallow at the edges)")
	local pool = Kit.serverModule(w, "WorldBuilder").plungePoolCenter()
	t.check(w:materialAt(V3.new(pool.X, -2, pool.Z)) == "Water", "plunge pool under the waterfall")
	-- banks: grass top at y=4 beside the lake and on the plaza
	for _, pos in { V3.new(0, 0, -30), V3.new(Config.lakeCenterX(200) + Config.lakeHalfWidth(200) + Config.BEACH_WIDTH + 8, 0, 200) } do
		t.check(w:groundTop(pos.X, pos.Z) == Config.GROUND_Y, string.format("grass bank at y=%d (got %s)", Config.GROUND_Y, tostring(w:groundTop(pos.X, pos.Z))))
	end
	-- every visible part of the dock clears the terrain by at least 0.5 studs
	local function checkClear(part, label)
		local cf, size = part.CFrame, part.Size
		local bottom = cf.Position.Y - size.Y / 2
		local worst = -math.huge
		for dx = -size.X / 2 + 1, size.X / 2 - 1, 4 do
			for dz = -size.Z / 2 + 1, size.Z / 2 - 1, 4 do
				worst = math.max(worst, w:groundTop(cf.Position.X + dx, cf.Position.Z + dz))
			end
		end
		t.check(bottom >= worst + 0.5, string.format("%s clears the ground (bottom %.1f, ground %.1f)", label, bottom, worst))
	end
	checkClear(map.Pier, "pier deck")
	local rings = 0
	for _, d in map:GetChildren() do
		if d.Name == "RingDeck" then
			rings += 1
			if rings % 6 == 1 then
				checkClear(d, "ring deck segment " .. rings)
			end
		end
	end
	t.check(rings == 24, "ring dock of 24 segments")
	-- THE DROP: open water straight down the sinkhole, rock walls around it
	local hole = Config.SINKHOLE_CENTER
	for _, y in { -10, -100, -400, -800, -1250 } do
		t.check(w:materialAt(V3.new(hole.X, y, hole.Z)) == "Water", "sinkhole water at y=" .. y)
	end
	t.check(w:materialAt(V3.new(hole.X + 50, -500, hole.Z)) == "Basalt", "rock walls around the shaft")
	t.check(w:materialAt(V3.new(hole.X, -1375, hole.Z)) ~= "Water", "the shaft has a bottom")
	for _, d in map:GetChildren() do
		if d:IsA("BasePart") and d.CanCollide and d.Transparency < 1 then
			local flat = ((d.Position - hole) * V3.new(1, 0, 1)).Magnitude
			t.check(not (flat < Config.HOLE_RADIUS - 6 and math.abs(d.Position.Y - Config.DOCK_TOP) < 4), "nothing solid covers the hole: " .. d.Name)
		end
	end
	-- the waterfall pillar
	local tower = Config.TOWER_CENTER
	local core = w:materialAt(V3.new(tower.X, 200, tower.Z))
	t.check(core == "Rock" or core == "Slate", "waterfall spire is solid rock (" .. core .. ")")
	t.check(#map.Waterfall:GetChildren() >= 8, "ledges + waterfall built")
	-- nothing players interact with is buried in terrain
	local function openAbove(part, label)
		local top = part.Position.Y + part.Size.Y / 2
		local m = w:materialAt(V3.new(part.Position.X, top + 1.5, part.Position.Z))
		t.check(m == "Air", label .. " has open air above it (" .. m .. ")")
	end
	openAbove(map.SpawnLocation, "spawn")
	openAbove(map.FishMarket.Counter, "fish market counter")
	openAbove(map.RodShop.Counter, "rod shop counter")
	for i = 1, 5 do
		openAbove(map["Beacon" .. i].Base, "beacon " .. i)
	end
	for _, plot in map.Plots:GetChildren() do
		openAbove(plot.CollectPad, plot.Name .. " collect pad")
	end
	-- every ledge's back edge is anchored in the spire's rock (no floating ledges)
	local WB = Kit.serverModule(w, "WorldBuilder")
	for _, ledge in WB.Info.ledges do
		local back = (ledge.cframe * Kit.Engine.datatypes.CFrame.new(0, 0, ledge.size.Z / 2 - 0.5)).Position
		local m = w:materialAt(V3.new(back.X, ledge.top - 1, back.Z))
		t.check(m == "Rock" or m == "Slate", "ledge " .. ledge.index .. " is anchored in rock (" .. m .. ")")
		-- and the space players stand in is open: nothing buried
		for _, dy in { 1.5, 4, 7 } do
			local front = (ledge.cframe * Kit.Engine.datatypes.CFrame.new(0, 0, -2)).Position
			local above = w:materialAt(V3.new(front.X, ledge.top + dy, front.Z))
			t.check(above == "Air", string.format("ledge %d has open air %.1f studs above its top (%s)", ledge.index, dy, above))
		end
	end
	checkClear(map.SpawnLocation, "spawn pad")
	for _, plot in map.Plots:GetChildren() do
		checkClear(plot.Floor, plot.Name .. " floor")
	end
	-- the ramp starts on the grass and ends at deck height
	local ramp = map.Ramp
	t.check(math.abs((ramp.Position.Y - ramp.Size.Y / 2) - Config.GROUND_Y) < 0.2, "ramp sits on the grass")
	t.check(math.abs((ramp.Position.Y + ramp.Size.Y / 2) - Config.DOCK_TOP) < 0.2, "ramp reaches the deck")
	-- dock posts stand in water, never in the bank
	for _, d in map:GetChildren() do
		if d.Name == "Post" then
			t.check(w:materialAt(V3.new(d.Position.X, -2, d.Position.Z)) == "Water", "post at z=" .. math.floor(d.Position.Z) .. " stands in water")
		end
	end
end)
end

test("pond: if the terrain has no water, a part-based water surface is built automatically", function(t)
	local w = Kit.boot()
	-- simulate an engine where the water never filled
	local terrain = w.workspace.Terrain
	w:runIn(w.serverCtx, function()
		terrain:Clear()
	end)
	local WB = Kit.serverModule(w, "WorldBuilder")
	local status = w:runIn(w.serverCtx, function()
		return WB.verifyPond(w.workspace.Map)
	end)
	t.check(string.find(status, "FALLBACK") ~= nil, "check reports the fallback: " .. status)
	t.check(w.workspace.Map:FindFirstChild("PartWater") ~= nil and #w.workspace.Map.PartWater:GetChildren() > 10, "part water laid along the lake")
end)

---------------------------------------------------------------------------
-- JOIN / +1 POWER
---------------------------------------------------------------------------
test("join: state, rod, plot, leaderstats, HUD and first hint", function(t)
	local w = Kit.boot()
	local joinedAt = S.now
	local p, ok = Kit.join(w, "Tester")
	t.require(ok, "state received")
	t.check(S.now - joinedAt < 4, string.format("state arrived quickly (%.1fs)", S.now - joinedAt))
	t.check(Kit.rodEquipped(p), "rod auto-equipped")
	t.check(p:GetAttribute("Plot") ~= nil, "got an aquarium plot")
	t.check(string.find(Kit.plot(w, p).sign.Text, "Tester") ~= nil, "plot sign shows the owner")
	t.check(p.leaderstats:FindFirstChild("Power") ~= nil, "Power in leaderstats")
	t.check(Kit.text(w, p, "BagText") == "🐟 0/10", "bag shown")
	t.check(string.find(Kit.text(w, p, "HintText") or "", "DROP") ~= nil, "first hint points to THE DROP: " .. tostring(Kit.text(w, p, "HintText")))
	t.check(p.Character.HumanoidRootPart:FindFirstChild("GuideBeam") ~= nil, "gold guide line to the Drop")
end)

test("+1 power: grows every second (x rod), HUD counts, +N pops, zone unlock banner", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Grower")
	local d = Kit.data(w, p)
	local start = d.power
	task.wait(10)
	t.check(math.abs(d.power - start - 10) <= 1, "+1 per second with the Twig Rod (" .. (d.power - start) .. " in 10s)")
	t.check(string.find(Kit.text(w, p, "PowerText") or "", "POWER") ~= nil, "HUD power: " .. tostring(Kit.text(w, p, "PowerText")))
	t.check(Kit.text(w, p, "PowerRate") == "+1/s", "rate shows +1/s")
	local pg = p.PlayerGui:FindFirstChild("PlusOne")
	t.check(pg ~= nil and #pg:GetChildren() >= 1, "+1 popups above the head")
	-- Oak Rod doubles the gain
	d.coins = 100
	Kit.clickMenu(w, p, "Shop")
	Kit.clickText(w, p, "💰 100")
	Kit.clickText(w, p, "^X$")
	local before = d.power
	task.wait(5)
	t.check(math.abs(d.power - before - 10) <= 2, "Oak Rod: +2 per second (" .. (d.power - before) .. " in 5s)")
	t.check(Kit.text(w, p, "PowerRate") == "+2/s", "rate shows +2/s")
	-- crossing into the next zone announces it
	local Formulas = shared(w, "Formulas")
	d.power = Formulas.powerForDistance(61) - 1
	task.wait(1.5)
	t.check(string.find(Kit.text(w, p, "CastText") or "", "Kelp Forest") ~= nil, "cast text shows the new zone: " .. tostring(Kit.text(w, p, "CastText")))
	t.check(Kit.screenHas(w, p, "NEW ZONE UNLOCKED"), "zone unlock banner")
end)

test("zones: cast distance gates which fish can bite", { timeout = 600 }, function(t)
	local w = Kit.boot({ longDay = true })
	local p = Kit.join(w, "Zoner")
	local FishData = shared(w, "FishData")
	local Formulas = shared(w, "Formulas")
	local d = Kit.data(w, p)
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15) -- tutorial
	-- in the Shallows only minDist-0 fish can come out
	local bad = 0
	for _ = 1, 10 do
		d.bag = {}
		if Kit.fishOnce(w, p, 0.12) == "caught" and FishData.byId[d.bag[1].id].minDist > Formulas.castDistance(d.power) then
			bad += 1
		end
	end
	t.check(bad == 0, "shallow casts never catch deep fish")
	-- odds math: deeper water = deeper fish available, fewer commons
	local shallow = FishData.getOdds(1, false, 20)
	local deep = FishData.getOdds(1, false, 400)
	t.check(shallow.TostapaneTunarino == nil and deep.TostapaneTunarino ~= nil, "Legendary only beyond 300m")
	t.check(deep.ToastiniTroutini < shallow.ToastiniTroutini, "fewer commons in deep water")
	t.check(FishData.getOdds(1, false, 1100).PescatriceSuprema == nil and FishData.getOdds(1, true, 1100).PescatriceSuprema ~= nil, "the Secret fish only bites at night in the Rift")
	-- the server really uses the power-based distance
	local seen
	local real = FishData.roll
	FishData.roll = function(luck, night, distance, rng)
		seen = distance
		return real(luck, night, distance, rng)
	end
	d.power = Formulas.powerForDistance(320)
	d.bag = {}
	Kit.fishOnce(w, p, 0.12)
	FishData.roll = real
	t.check(seen ~= nil and math.abs(seen - 320) < 1, "cast distance from Power reaches The Deep (" .. tostring(seen) .. ")")
end)

---------------------------------------------------------------------------
-- FISHING
---------------------------------------------------------------------------
test("onboarding: the first DROP is short, hazard-free and lands a Rare (Croissanto Carpo)", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Tester")
	Kit.goTo(w, p, "safe")
	local Drop = Kit.clientDrop(w, p)
	local castAt = S.now
	w:activateTool(p)
	t.require(Kit.waitUntil(function()
		return Drop.state ~= nil
	end, 3), "the drop starts")
	t.check(#Drop.state.hazards == 0, "tutorial drop has no hazards")
	t.check(Kit.shown(w, p, "DropFrame"), "depth meter shown")
	t.check(w.workspace.CurrentCamera.CameraType == Kit.Engine.Enum.CameraType.Scriptable, "camera rides the lure")
	Kit.waitUntil(function()
		return Drop.state == nil
	end, 15)
	t.check(S.now - castAt < 8, string.format("first catch within 8s (%.1fs)", S.now - castAt))
	task.wait(0.5)
	local d = Kit.data(w, p)
	t.check(d.stats.caught == 1 and d.bag[1] ~= nil and d.bag[1].id == "CroissantoCarpo", "caught Croissanto Carpo")
	t.check(Kit.shown(w, p, "CatchPopup") and Kit.text(w, p, "CatchName") == "Croissanto Carpo", "catch popup")
	t.check(w:findGui(p, "CatchView"):FindFirstChildWhichIsA("Model") ~= nil, "3D fish model in the popup")
	t.check(w.workspace.CurrentCamera.CameraType == Kit.Engine.Enum.CameraType.Custom, "camera handed back")
	t.check(w.workspace:FindFirstChild("DropFX") == nil and w.services.Lighting:FindFirstChild("DropTint") == nil, "drop effects cleaned up")
	t.check(string.find(Kit.text(w, p, "HintText") or "", "AQUARIUM") ~= nil, "next hint → aquarium")
end)

test("onboarding: a sloppy first-timer still lands the first fish (5 tries)", function(t)
	local wins = 0
	for i = 1, 5 do
		local w = Kit.boot()
		local p = Kit.join(w, "Newbie" .. i, { userId = 5000 + i })
		Kit.goTo(w, p, "safe")
		if Kit.fishOnce(w, p, 0.45) == "caught" then
			wins += 1
		end
		w:shutdown()
	end
	t.note("sloppy (0.45s reaction) first-catch wins: " .. wins .. "/5")
	t.check(wins >= 4, "first catch should be nearly guaranteed for new players")
end)

test("casting rules: only from THE DROP ring or a waterfall pool; full bag blocks", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Tester")
	Kit.goTo(w, p, "land")
	t.check(Kit.fishOnce(w, p) == "failed", "can't fish from land")
	t.check(Kit.screenHas(w, p, "THE DROP"), "told where to go")
	Kit.goTo(w, p, "pier")
	t.check(Kit.fishOnce(w, p) == "failed", "can't fish from the pier walkway")
	Kit.goTo(w, p, "deepEast")
	t.check(Kit.fishOnce(w, p, 0.15) == "caught", "any side of the ring works")
	local d = Kit.data(w, p)
	for _ = 1, 9 do
		table.insert(d.bag, { id = "ToastiniTroutini", kg = 0.8, n = false })
	end
	Kit.serverModule(w, "DataService").push(p)
	task.wait(0.2)
	Kit.goTo(w, p, "safe")
	t.check(Kit.fishOnce(w, p) == "failed", "full bag blocks casting")
	t.check(Kit.screenHas(w, p, "full"), "told the bag is full")
end)

test("the drop: difficulty climbs with depth; skill (and rod light) matters deep down", { timeout = 3000 }, function(t)
	local w = Kit.boot({ longDay = true })
	local p = Kit.join(w, "Diver")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15) -- tutorial
	local d = Kit.data(w, p)
	local Formulas = shared(w, "Formulas")
	local function rate(depth, reaction, n)
		d.power = Formulas.powerForDistance(depth)
		local wins, total = 0, 0
		for _ = 1, n do
			d.bag = {}
			local r = Kit.fishOnce(w, p, reaction)
			if r == "caught" then
				wins += 1
				total += 1
			elseif r == "escaped" then
				total += 1
			end
		end
		return wins / math.max(1, total), wins, total
	end
	local res = {}
	for _, depth in { 330, 700, 1100 } do
		for _, reaction in { 0.15, 0.3, 0.45 } do
			local r, wins, total = rate(depth, reaction, 8)
			res[depth .. ":" .. reaction] = r
			t.note(string.format("%4dm  reaction %.2fs: %d/%d landed", depth, reaction, wins, total))
		end
	end
	-- the Abyss Rod's light makes the Core fair for average players
	d.rod = 6
	local r = rate(1100, 0.3, 8)
	t.note(string.format("1100m  reaction 0.30s with the Abyss Rod (light +22): %.0f%%", r * 100))
	t.check(res["330:0.3"] >= 0.75 and res["330:0.45"] >= 0.6, "the Midnight Zone is fair for everyone")
	t.check(res["700:0.15"] >= 0.75, "skilled players handle the Abyss")
	t.check(res["1100:0.45"] < res["330:0.45"], "slow players struggle deep down")
	t.check(r > res["1100:0.3"], "rod light helps in the Core")
end)

test("the drop: a player who never dodges loses deep fish; early 'success' is rejected", { timeout = 600 }, function(t)
	local w = Kit.boot({ longDay = true })
	local p = Kit.join(w, "Statue")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15)
	local d = Kit.data(w, p)
	d.power = shared(w, "Formulas").powerForDistance(700)
	local lost = 0
	for _ = 1, 5 do
		d.bag = {}
		if Kit.fishOnce(w, p, 0.2, true) == "escaped" then -- noReel: never presses a key
			lost += 1
		end
	end
	t.note("never dodging at 700m: lost " .. lost .. "/5")
	t.check(lost >= 3, "standing still in the Abyss usually loses the fish")
	-- forged instant success
	local ctx = w.clients[p]
	local token
	local conn = w:runIn(ctx, function()
		local R = w:requireIn(ctx, w.services.ReplicatedStorage.Shared.Remotes)
		return R.DropStart.OnClientEvent:Connect(function(info)
			token = info.token
			R.DropResult:FireServer(info.token, true, false)
		end)
	end)
	local before = d.stats.caught
	d.bag = {}
	w:activateTool(p)
	Kit.waitUntil(function()
		return token ~= nil
	end, 5)
	task.wait(1)
	t.check(token ~= nil and d.stats.caught == before, "instant forged success rejected")
	conn:Disconnect()
end)

test("the drop: the server lure sinks for everyone to see; layers decorate the shaft", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Diver")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15)
	local d = Kit.data(w, p)
	d.power = shared(w, "Formulas").powerForDistance(400)
	d.bag = {}
	w:activateTool(p)
	task.wait(1.3)
	local lure = w.workspace:FindFirstChild(p.Name .. "_Bobber")
	t.require(lure ~= nil, "server lure exists")
	task.wait(1.5)
	t.check(lure.Position.Y < -300, "lure reached the deep (y=" .. math.floor(lure.Position.Y) .. ")")
	local shaft = w.workspace.Map.Shaft
	local layers = 0
	for _, c in shaft:GetChildren() do
		if string.sub(c.Name, 1, 5) == "Layer" then
			layers += 1
		end
	end
	t.check(layers == 6, "6 depth layers dressed (" .. layers .. ")")
	t.check(shaft:FindFirstChild("BrainrotCore") ~= nil and shaft.BrainrotCore:HasTag("Rainbow"), "the Brainrot Core glows at the bottom")
	t.check(shaft.BrainrotCore.Position.Y < -1300, "…at the very bottom of the shaft")
	local fishCount = 0
	for _, d2 in shaft:GetDescendants() do
		if d2:IsA("Model") and d2:HasTag("LayerFish") then
			fishCount += 1
		end
	end
	t.check(fishCount == 18, "3 resident fish per layer (" .. fishCount .. ")")
	Kit.waitUntil(function()
		return Kit.clientDrop(w, p).state == nil
	end, 30)
end)

test("waterfall: jump grows with Power; every ledge is reachable at its listed power", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Climber")
	local Formulas = shared(w, "Formulas")
	local Config = shared(w, "Config")
	local hum = p.Character.Humanoid
	task.wait(1.2)
	t.check(hum.UseJumpPower and math.abs(hum.JumpPower - Formulas.jumpPower(Kit.data(w, p).power)) < 0.5, "JumpPower follows Power (" .. hum.JumpPower .. ")")
	local prevGap = 0
	for i = 2, #Config.Ledges do
		local gap = Formulas.ledgeGap(i)
		local need = Formulas.powerForJump(gap)
		t.check(gap > prevGap, "ledge " .. i .. " is a bigger jump than the one before")
		t.check(Formulas.jumpHeight(need + 1) >= gap and Formulas.jumpHeight(math.max(0, need - 200)) < gap, string.format("ledge %d: %d studs ↔ %s power", i, gap, Formulas.short(need)))
		t.note(string.format("ledge %d (%s): jump %d, needs %s power", i, Config.Ledges[i].name, gap, Formulas.short(need)))
		prevGap = gap
	end
	Kit.setPower(w, p, Formulas.powerForJump(Formulas.ledgeGap(3)) + 1)
	task.wait(1.2)
	local physicalHeight = hum.JumpPower ^ 2 / (2 * Config.GRAVITY)
	t.check(physicalHeight >= Formulas.ledgeGap(3), string.format("physics: JumpPower %.0f reaches %.1f studs (ledge 3 needs %d)", hum.JumpPower, physicalHeight, Formulas.ledgeGap(3)))
	t.check(string.find(Kit.text(w, p, "JumpText") or "", "next ledge") ~= nil, "HUD shows the next ledge: " .. tostring(Kit.text(w, p, "JumpText")))
end)

test("waterfall: pool fishing uses the reel bar; higher ledges = better mutations", { timeout = 900 }, function(t)
	local w = Kit.boot({ longDay = true })
	local p = Kit.join(w, "Climber")
	local Formulas = shared(w, "Formulas")
	local FishData = shared(w, "FishData")
	local Config = shared(w, "Config")
	local d = Kit.data(w, p)
	Kit.goLedge(w, p, 1)
	t.check(Kit.fishOnce(w, p, 0.15) == "caught", "base pool: tutorial catch with the reel bar")
	-- capture what the server rolls with on the summit
	local realRoll, realMut = FishData.roll, Formulas.rollMutation
	local seenDepth, seenMult, seenRainbow
	FishData.roll = function(luck, night, depth, rng)
		seenDepth = depth
		return realRoll(luck, night, depth, rng)
	end
	Formulas.rollMutation = function(night, rng, mult, rainbow)
		seenMult, seenRainbow = mult, rainbow
		return realMut(night, rng, mult, rainbow)
	end
	Kit.goLedge(w, p, 7)
	d.bag = {}
	local r = Kit.fishOnce(w, p, 0.12)
	FishData.roll, Formulas.rollMutation = realRoll, realMut
	t.check(r == "caught", "summit pool catch (" .. tostring(r) .. ")")
	t.check(seenDepth == Config.Zones[Config.Ledges[7].species].from, "summit rolls its species tier")
	t.check(seenMult == Config.Ledges[7].mutation and seenRainbow == Config.Ledges[7].rainbow, "summit mutation boosts applied")
	-- the boosts really change the odds
	local rng = Kit.Engine.datatypes.Random.new(3)
	local base, summit = 0, 0
	for _ = 1, 40000 do
		if realMut(false, rng) == "Rainbow" then
			base += 1
		end
		if realMut(false, rng, 4, 8) == "Rainbow" then
			summit += 1
		end
	end
	t.note(string.format("Rainbow: ground 1 in %.0f, summit 1 in %.0f", 40000 / math.max(1, base), 40000 / math.max(1, summit)))
	t.check(summit > base * 5, "the summit is far better for Rainbows")
end)

test("selling: market prompt pays exactly, far-away sell is refused", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Tester")
	Kit.goTo(w, p, "safe")
	for _ = 1, 3 do
		Kit.fishOnce(w, p, 0.15)
	end
	local d = Kit.data(w, p)
	t.require(#d.bag >= 1, "have fish to sell")
	local Formulas = shared(w, "Formulas")
	local expected = 0
	for _, f in d.bag do
		expected += Formulas.sellValue(f.id, f.kg, f.n, 1, f.m)
	end
	local ctx = w.clients[p]
	w:runIn(ctx, function()
		w:requireIn(ctx, w.services.ReplicatedStorage.Shared.Remotes).Sell:FireServer()
	end)
	task.wait(0.4)
	t.check(d.coins == 0, "can't sell from the dock")
	Kit.sell(w, p)
	t.check(d.coins == expected, "coins == " .. expected .. " (got " .. d.coins .. ")")
	t.check(#d.bag == 0, "bag emptied")
end)

---------------------------------------------------------------------------
-- AQUARIUM
---------------------------------------------------------------------------
test("aquarium: display via UI → fish in tank → income on the pad → step to collect", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Keeper")
	local d = Kit.data(w, p)
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15) -- Croissanto Carpo
	t.require(#d.bag == 1, "have a fish")
	Kit.displayViaUI(w, p, 1)
	t.check(#d.bag == 0 and #d.aquarium.fish == 1, "moved from bag to aquarium")
	local plot = Kit.plot(w, p)
	local slot1 = plot.slots[1].pedestal
	t.check(slot1:FindFirstChild("Fish_CroissantoCarpo") ~= nil, "fish model sits in tank 1")
	local info = slot1.InfoAnchor.SlotInfo
	t.check(string.find(info.Income.Text, "/s") ~= nil, "tank shows income: " .. info.Income.Text)
	local Formulas = shared(w, "Formulas")
	local f = d.aquarium.fish[1]
	local perSec = Formulas.fishIncome(f.id, f.kg, f.n, f.m)
	task.wait(10)
	t.check(math.abs(d.pending - perSec * 10) <= perSec * 1.5, string.format("~10s of income waiting (%.1f vs %.1f)", d.pending, perSec * 10))
	t.check(string.find(plot.padLabel.Text, "%$") ~= nil, "pad shows the cash: " .. plot.padLabel.Text)
	t.check(string.find(Kit.text(w, p, "HintText") or "", "pad") ~= nil, "hint → collect: " .. tostring(Kit.text(w, p, "HintText")))
	t.check(p.Character.HumanoidRootPart:FindFirstChild("GuideBeam") ~= nil, "gold guide line to the pad")
	-- someone else stepping on my pad gets nothing
	local thief = Kit.join(w, "Thief")
	w:teleport(thief, plot.pad.Position + V3.new(0, 3, 0))
	w:touch(thief, plot.pad)
	task.wait(0.3)
	t.check(Kit.data(w, thief).coins == 0, "only the owner can collect")
	local pending = math.floor(d.pending)
	Kit.collect(w, p)
	t.check(d.coins >= pending and d.coins <= pending + perSec * 2, "collected " .. d.coins)
	t.check(Kit.screenHas(w, p, "%+%$"), "+$ popup")
	-- take it out again
	Kit.clickMenu(w, p, "Fish")
	t.require(Kit.shown(w, p, "Panel"), "aquarium panel open")
	w:click(p, w:findGui(p, "Displayed1"):FindFirstChild("Action"))
	task.wait(0.3)
	t.check(#d.aquarium.fish == 0 and #d.bag == 1, "taken back out into the bag")
	t.check(slot1:FindFirstChild("Fish_CroissantoCarpo") == nil, "tank emptied")
end)

test("aquarium: slot limit, upgrades, and other players see your tanks", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Collector")
	local d = Kit.data(w, p)
	for i = 1, 8 do
		table.insert(d.bag, { id = "PicklePerchio", kg = 0.9, n = false })
	end
	Kit.serverModule(w, "DataService").push(p)
	task.wait(0.2)
	local ctx = w.clients[p]
	local R = w:runIn(ctx, function()
		return w:requireIn(ctx, w.services.ReplicatedStorage.Shared.Remotes)
	end)
	w:runIn(ctx, function()
		for _ = 1, 8 do
			R.Display:FireServer(1)
			task.wait(0.2)
		end
	end)
	task.wait(0.3)
	t.check(#d.aquarium.fish == 6, "6 base slots (" .. #d.aquarium.fish .. ")")
	t.check(#d.bag == 2, "the rest stay in the bag")
	t.check(Kit.screenHas(w, p, "aquarium is full"), "told the aquarium is full (equal fish don't swap)")
	d.coins = 500
	Kit.clickMenu(w, p, "Fish")
	w:click(p, w:findGui(p, "BuySlots"))
	task.wait(0.3)
	t.check(d.aquarium.upgrades == 1 and d.coins == 0, "bought +2 slots")
	w:runIn(ctx, function()
		R.Display:FireServer(1)
		task.wait(0.2)
		R.Display:FireServer(1)
	end)
	task.wait(0.3)
	t.check(#d.aquarium.fish == 8, "8 displayed after the upgrade")
	local plot = Kit.plot(w, p)
	t.check(plot.slots[9].pedestal.InfoAnchor.SlotInfo:FindFirstChild("Locked") ~= nil, "slot 9 still shows a lock")
	-- junk remote args
	w:runIn(ctx, function()
		R.Display:FireServer("1")
		R.Display:FireServer(99)
		R.Undisplay:FireServer(99)
		R.Undisplay:FireServer({})
	end)
	task.wait(0.3)
	t.check(#d.aquarium.fish == 8, "junk Display/Undisplay calls change nothing")
	-- the tanks are server-side instances: everyone sees them
	local other = Kit.join(w, "Visitor")
	t.check(plot.slots[1].pedestal:FindFirstChild("Fish_PicklePerchio") ~= nil, "fish replicated in the world for visitors")
	_ = other
end)

test("aquarium: offline earnings are added (capped, 50%) when you come back", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Sleeper", { userId = 901 })
	local d = Kit.data(w, p)
	table.insert(d.aquarium.fish, { s = 1, id = "PizzarelliPikeroni", kg = 4, n = false })
	w:removePlayer(p)
	task.wait(1)
	-- pretend they left an hour ago
	local saved = Engine.dataStoreBackend.HAD_PlayerData_v4.u_901
	saved.data.lastSeen -= 3600
	local p2 = Kit.join(w, "Sleeper", { userId = 901 })
	local d2 = Kit.data(w, p2)
	local Formulas = shared(w, "Formulas")
	local expected = Formulas.fishIncome("PizzarelliPikeroni", 4, false, nil) * 3600 * 0.5
	t.check(math.abs(d2.pending - expected) <= expected * 0.02 + 70, string.format("offline earnings ≈ %d (got %d)", expected, d2.pending))
	t.check(Kit.waitUntil(function()
		return Kit.screenHas(w, p2, "Welcome back")
	end, 4), "welcome-back banner")
end)

---------------------------------------------------------------------------
-- NIGHT / LURKER
---------------------------------------------------------------------------
test("night + Lurker: warning, strike eats bag, free rescue works once", { timeout = 400 }, function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Tester")
	local bystander = Kit.join(w, "Bystander")
	Kit.goTo(w, bystander, "pier")
	t.require(Kit.waitForPhase(w, "Night", 120), "night arrives")
	local d = Kit.data(w, p)
	local bd = Kit.data(w, bystander)
	for _ = 1, 4 do
		table.insert(d.bag, { id = "PicklePerchio", kg = 0.9, n = true })
		table.insert(bd.bag, { id = "PicklePerchio", kg = 0.9, n = true })
	end
	local ring
	t.require(Kit.waitUntil(function()
		ring = w.workspace:FindFirstChild("LurkerWarning")
		return ring ~= nil
	end, 60), "Lurker warning appears at night")
	w:teleport(p, V3.new(ring.Position.X, 9, ring.Position.Z), V3.new(1, 0, 0))
	t.require(Kit.waitUntil(function()
		return #d.bag == 0
	end, 8), "Lurker ate the bag")
	t.check(#d.lostBag == 4, "lost bag remembered")
	t.check(#bd.bag == 4, "bystander on the pier untouched")
	t.require(Kit.waitUntil(function()
		return Kit.shown(w, p, "Rescue")
	end, 2), "rescue popup")
	w:click(p, w:findGui(p, "RescueButton"))
	task.wait(0.4)
	t.check(#d.bag == 4, "free rescue restored the bag")
	task.wait(5)
	t.check(w.workspace:FindFirstChild("Lurker") == nil, "Lurker sank and was cleaned up")
end)

---------------------------------------------------------------------------
-- SAVING / PURCHASES
---------------------------------------------------------------------------
test("saving: power, aquarium and coins survive leave + rejoin and a server restart", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Saver", { userId = 777 })
	local d = Kit.data(w, p)
	d.coins = 1234
	d.power = 5555
	table.insert(d.aquarium.fish, { s = 1, id = "DonuttoDorado", kg = 2.5, n = false, m = "Gold" })
	w:removePlayer(p)
	task.wait(1)
	local saved = Engine.dataStoreBackend.HAD_PlayerData_v4.u_777
	t.require(saved ~= nil, "saved to DataStore")
	t.check(saved.data.coins == 1234 and saved.data.power >= 5555, "coins + power saved")
	t.check(saved.data.aquarium.fish[1].m == "Gold", "aquarium (with mutation) saved")
	t.check(saved.lock == nil, "session lock released on leave")
	local p2 = Kit.join(w, "Saver", { userId = 777 })
	t.check(Kit.data(w, p2).power >= 5555, "power restored on rejoin")
	t.check(Kit.plot(w, p2).slots[1].pedestal:FindFirstChild("Fish_DonuttoDorado") ~= nil, "aquarium rebuilt on rejoin")
	Kit.data(w, p2).coins = 999
	t.check(w:shutdown(), "BindToClose finished")
	local w2 = Kit.boot({ jobId = "job-B" })
	local p3 = Kit.join(w2, "Saver", { userId = 777 })
	t.check(Kit.data(w2, p3).coins == 999, "server shutdown saved latest coins")
end)

test("saving: a crashed server's session lock blocks, then expires", { timeout = 600 }, function(t)
	local w = Kit.boot({ jobId = "job-A" })
	local p = Kit.join(w, "Hopper", { userId = 888 })
	Kit.data(w, p).coins = 50
	task.wait(1)
	w.serverCtx.dead = true
	for _, ctx in w.clients do
		ctx.dead = true
	end
	w.dead = true
	local w2 = Kit.boot({ jobId = "job-B" })
	w2:addPlayer("Hopper", { userId = 888 })
	Kit.waitUntil(function()
		return #w2.kicked > 0
	end, 60)
	t.check(#w2.kicked == 1, "player kicked while the dead server still holds the lock")
	task.wait(200)
	local _, ok = Kit.join(w2, "Hopper", { userId = 888 })
	t.check(ok, "after lock expiry the player loads")
end)

test("purchases: receipts idempotent, saves retried, passes (2x Power, Bigger Aquarium) apply", function(t)
	local w = Kit.boot({
		configure = function(cfg)
			cfg.Products.CoinsSmall = 111
			cfg.Products.PowerBoost = 333
			cfg.GamePasses.DoublePower = 222
			cfg.GamePasses.BiggerAquarium = 444
		end,
		ownedPasses = { [555] = { [222] = true, [444] = true } },
	})
	local p = Kit.join(w, "Buyer", { userId = 555 })
	task.wait(0.5)
	local d = Kit.data(w, p)
	t.check(p:GetAttribute("Pass_DoublePower") == true, "2x Power detected")
	t.check(Kit.text(w, p, "PowerRate") == "+2/s" or (task.wait(1.2) and Kit.text(w, p, "PowerRate") == "+2/s"), "2x Power: +2/s (" .. tostring(Kit.text(w, p, "PowerRate")) .. ")")
	local Formulas = shared(w, "Formulas")
	t.check(Formulas.aquariumSlots(0, true) == 10, "Bigger Aquarium: 10 slots")
	local decisions = w:purchaseProduct(p, 111, "receipt-1")
	t.check(decisions[1] == "PurchaseGranted", "granted: " .. table.concat(decisions, ","))
	t.check(d.coins == 1000, "coin pack minimum 1K granted (got " .. d.coins .. ")")
	w:purchaseProduct(p, 111, "receipt-1")
	t.check(d.coins == 1000, "same receipt not granted twice")
	w.opts.apiAccess = false
	local dec2 = w:purchaseProduct(p, 111, "receipt-2")
	t.check(dec2[#dec2] == "NotProcessedYet", "not confirmed while saving fails")
	t.check(d.coins == 2000, "granted exactly once in memory (got " .. d.coins .. ")")
	w.opts.apiAccess = true
	local dec3 = w:purchaseProduct(p, 111, "receipt-2")
	t.check(dec3[1] == "PurchaseGranted" and d.coins == 2000, "confirmed once saving recovers, still once")
	local before = d.power
	w:purchaseProduct(p, 333, "receipt-3")
	t.check(d.power - before >= 2 * 60 * 15 - 10, "Power Surge: 15 min of power (" .. (d.power - before) .. ")")
end)

---------------------------------------------------------------------------
-- PROGRESSION FEATURES
---------------------------------------------------------------------------
test("daily reward: claim, refuse double claim, next day ladder", { timeout = 87000 }, function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Tester")
	local d = Kit.data(w, p)
	Kit.clickMenu(w, p, "Daily")
	Kit.clickText(w, p, "^Claim!$")
	task.wait(0.3)
	t.check(d.coins == 100, "day 1 = 100 coins (got " .. d.coins .. ")")
	t.check(w:findText(p, "^Claim!$", true) == nil, "claim button disabled after claiming")
	Engine.S.now += 86400
	Kit.serverModule(w, "DataService").push(p)
	task.wait(0.3)
	Kit.clickText(w, p, "^Claim!$")
	task.wait(0.3)
	t.check(d.coins == 350, "day 2 = +250 (got " .. d.coins .. ")")
end)

test("rebirth: needs Power; resets power/coins/rods; keeps aquarium; multiplies power; auto unlocked", { timeout = 400 }, function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Reborn")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15)
	local d = Kit.data(w, p)
	table.insert(d.aquarium.fish, { s = 1, id = "BurgerfinBassolini", kg = 4.5, n = false })
	d.coins = 5000
	d.rod = 3
	d.ownedRods = { 1, 2, 3 }
	Kit.setPower(w, p, 1000)
	Kit.clickMenu(w, p, "Tale")
	Kit.clickText(w, p, "REBIRTH!")
	task.wait(0.4)
	t.check(d.rebirths == 0, "not enough power → no rebirth")
	t.check(Kit.screenHas(w, p, "Power to Rebirth"), "told how much power is needed")
	task.wait(1.1) -- rebirth requests are rate-limited to 1/s
	Kit.setPower(w, p, 50000)
	Kit.clickMenu(w, p, "Tale")
	Kit.clickText(w, p, "REBIRTH!")
	task.wait(0.4)
	t.check(d.rebirths == 1 and d.coins == 0 and d.rod == 1 and #d.ownedRods == 1 and d.power < 10, "power/coins/rods reset")
	t.check(#d.aquarium.fish == 1, "aquarium kept")
	t.check(d.index.CroissantoCarpo ~= nil, "Index kept")
	local before = d.power
	task.wait(5)
	t.check(math.abs(d.power - before - 10) <= 2, "power gain doubled after rebirth (" .. (d.power - before) .. " in 5s)")
	t.check(Kit.shown(w, p, "Menu_Auto"), "AUTO button unlocked")
	d.bag = {}
	Kit.clickMenu(w, p, "Auto")
	local caught = d.stats.caught
	task.wait(90)
	t.note("auto-fishing caught " .. (d.stats.caught - caught) .. " fish in 90s")
	t.check(d.stats.caught - caught >= 2, "auto-fishing catches fish")
end)

test("quests: 3 daily quests, progress from play, claim once via UI, roll over next day", { timeout = 87000 }, function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Quester")
	local d = Kit.data(w, p)
	t.require(#d.quests.list == 3, "3 quests assigned on join")
	d.quests.list[1] = { id = "catch15", p = 14, done = false }
	Kit.goTo(w, p, "safe")
	t.require(Kit.fishOnce(w, p, 0.15) == "caught", "caught a fish")
	t.check(d.quests.list[1].p == 15, "catch progress counted")
	t.check(Kit.screenHas(w, p, "Quest complete"), "completion toast")
	Kit.clickMenu(w, p, "Quests")
	local coinsBefore = d.coins
	w:click(p, w:findGui(p, "QuestClaim1"))
	task.wait(0.4)
	t.check(d.coins == coinsBefore + 300, "reward paid (" .. (d.coins - coinsBefore) .. ")")
	local ctx = w.clients[p]
	w:runIn(ctx, function()
		local R = w:requireIn(ctx, w.services.ReplicatedStorage.Shared.Remotes)
		R.ClaimQuest:FireServer(1)
		task.wait(0.4)
		R.ClaimQuest:FireServer(2)
		R.ClaimQuest:FireServer("1")
	end)
	task.wait(0.5)
	t.check(d.coins == coinsBefore + 300, "no double claim / no unfinished claim")
	d.quests.list[2] = { id = "display", p = 0, done = false }
	Kit.displayViaUI(w, p, 1)
	t.check(d.quests.list[2].p == 1, "displaying a fish counts for the display quest")
	local oldDay = d.quests.day
	Engine.S.now += 86400
	task.wait(61)
	t.check(d.quests.day == oldDay + 1 and not d.quests.list[1].done, "new quests the next day")
end)

test("mutations: odds, Gold x2 value, animated RAINBOW fish in the aquarium", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Lucky")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15)
	local d = Kit.data(w, p)
	t.check(d.bag[1].m == nil, "tutorial fish is never mutated")
	local Formulas = shared(w, "Formulas")
	local rng = Engine.datatypes.Random.new(7)
	local counts = { Gold = 0, Diamond = 0, Glowing = 0, Rainbow = 0 }
	local N = 60000
	for _ = 1, N do
		local m = Formulas.rollMutation(true, rng)
		if m then
			counts[m] += 1
		end
	end
	t.note(string.format("night: Gold 1/%.0f, Diamond 1/%.0f, Glowing 1/%.0f, Rainbow 1/%.0f", N / counts.Gold, N / counts.Diamond, N / counts.Glowing, N / math.max(1, counts.Rainbow)))
	t.check(math.abs(counts.Gold / N - 1 / 20) < 0.01, "Gold ≈ 1 in 20 (minus rarer rolls)")
	t.check(counts.Rainbow > 0 and math.abs(counts.Rainbow / N - 1 / 400) < 0.0015, "Rainbow ≈ 1 in 400")
	-- force a Rainbow catch
	local real = Formulas.rollMutation
	Formulas.rollMutation = function()
		return "Rainbow"
	end
	d.bag = {}
	t.require(Kit.fishOnce(w, p, 0.15) == "caught", "caught")
	Formulas.rollMutation = real
	local fish = d.bag[1]
	t.check(fish.m == "Rainbow", "bag fish is Rainbow")
	t.check(Kit.screenHas(w, p, "RAINBOW"), "popup says RAINBOW")
	t.check(w:findGui(p, "CatchRarity"):FindFirstChild("Rainbow") ~= nil, "rarity text gets the rainbow gradient")
	t.check(Formulas.sellValue(fish.id, fish.kg, fish.n, 1, "Rainbow") >= Formulas.sellValue(fish.id, fish.kg, fish.n, 1) * 10 - 10, "Rainbow is worth x10")
	Kit.displayViaUI(w, p, 1)
	local model = Kit.plot(w, p).slots[1].pedestal:FindFirstChild("Fish_" .. fish.id)
	t.require(model ~= nil, "rainbow fish in the tank")
	local hl = model:FindFirstChild("MutationGlow")
	t.require(hl ~= nil and hl:HasTag("Rainbow"), "rainbow highlight tagged")
	task.wait(1.2) -- the client's rainbow controller picks it up
	local c1 = hl.FillColor
	task.wait(0.5)
	local c2 = hl.FillColor
	t.check(c1 ~= c2, "rainbow colors animate")
	local p0 = model:GetPivot().Position
	local maxDelta = 0
	for _ = 1, 20 do
		task.wait(0.1)
		maxDelta = math.max(maxDelta, (model:GetPivot().Position - p0).Magnitude)
	end
	t.check(maxDelta > 0.05, string.format("aquarium fish bob in their tank (moved %.2f)", maxDelta))
end)

test("beacons: 5 lit by players → server Frenzy (luck up, no Lurker), bait for helpers, reset", { timeout = 600 }, function(t)
	local w = Kit.boot()
	local a = Kit.join(w, "Alice")
	local b = Kit.join(w, "Bob")
	local da, db = Kit.data(w, a), Kit.data(w, b)
	local map = w.workspace.Map
	local function lightAs(p, i)
		local beacon = map["Beacon" .. i]
		local pos = beacon.Base.Position
		w:teleport(p, V3.new(pos.X, pos.Y + 1, pos.Z - 4), V3.new(0, 0, 1))
		w:triggerPrompt(p, beacon.Base:FindFirstChildOfClass("ProximityPrompt"))
		task.wait(0.5)
	end
	lightAs(a, 1)
	t.check(w.services.ReplicatedStorage:GetAttribute("BeaconsLit") == 0, "can't light without coins")
	da.coins, db.coins = 1000, 1000
	lightAs(a, 1)
	lightAs(a, 2)
	t.check(da.coins == 500, "paid 2 x 250 (" .. da.coins .. ")")
	task.wait(0.3)
	t.check(Kit.screenHas(w, b, "Beacons lit 2/5"), "everyone sees beacon progress")
	lightAs(b, 3)
	lightAs(b, 4)
	local baitA, baitB = da.goldenBait, db.goldenBait
	lightAs(b, 5)
	t.require((w.services.ReplicatedStorage:GetAttribute("FrenzyUntil") or 0) > 0, "FRENZY started")
	t.check(da.goldenBait == baitA + 2 and db.goldenBait == baitB + 2, "both helpers got bait")
	local FishData = shared(w, "FishData")
	local real = FishData.roll
	local seenLuck
	FishData.roll = function(luck, ...)
		seenLuck = luck
		return real(luck, ...)
	end
	Kit.goTo(w, a, "safe")
	Kit.fishOnce(w, a, 0.15)
	Kit.fishOnce(w, a, 0.15)
	FishData.roll = real
	t.check(seenLuck ~= nil and math.abs(seenLuck - 1.5) < 1e-6, "Frenzy luck x1.5 applied (" .. tostring(seenLuck) .. ")")
	Kit.serverModule(w, "WorldClock").skipTo("Night")
	local sawWarning = false
	local start = S.now
	while S.now - start < 60 do
		if w.workspace:FindFirstChild("LurkerWarning") then
			sawWarning = true
		end
		task.wait(0.5)
	end
	t.check(not sawWarning, "Lurker stays down during the Frenzy")
	task.wait(130)
	t.check(w.services.ReplicatedStorage:GetAttribute("BeaconsLit") == 0, "beacons reset after the Frenzy")
end)

test("leaderboards: Power & Income boards global across servers; fallback when unpublished", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Champion", { userId = 4242 })
	local d = Kit.data(w, p)
	d.bestPower = 123456
	table.insert(d.aquarium.fish, { s = 1, id = "RockettoSwordfino", kg = 25, n = false })
	task.wait(6)
	local map = w.workspace.Map
	local pg = map.Leaderboard_Power:FindFirstChildOfClass("SurfaceGui")
	local ig = map.Leaderboard_Income:FindFirstChildOfClass("SurfaceGui")
	t.check(string.find(pg.Rows.Row1.Text, "Champion") and string.find(pg.Rows.Row1.Text, "123K") ~= nil, "power board: " .. pg.Rows.Row1.Text)
	t.check(string.find(ig.Rows.Row1.Text, "%$600/s") ~= nil, "income board: " .. ig.Rows.Row1.Text)
	w:shutdown()
	local w2 = Kit.boot({ jobId = "job-2" })
	task.wait(6)
	local g2 = w2.workspace.Map.Leaderboard_Power:FindFirstChildOfClass("SurfaceGui")
	t.check(string.find(g2.Rows.Row1.Text, "123K") ~= nil, "other server shows the global top: " .. g2.Rows.Row1.Text)
	local w3 = Kit.boot({ published = false })
	local p3 = Kit.join(w3, "Local")
	Kit.data(w3, p3).bestPower = 50
	task.wait(6)
	local g3 = w3.workspace.Map.Leaderboard_Power:FindFirstChildOfClass("SurfaceGui")
	t.check(string.find(g3.Title.Text, "this server") ~= nil and string.find(g3.Rows.Row1.Text, "Local") ~= nil, "fallback rows: " .. g3.Rows.Row1.Text)
end)

---------------------------------------------------------------------------
-- ASSETS (the Blender pack)
---------------------------------------------------------------------------
test("assets: when the Blender pack is imported, the world, tanks, rods and Lurker use the meshes", function(t)
	local w = Kit.World.new(require("./build/Bundle"), {})
	-- a fake imported pack: MeshParts named exactly like the spec
	local folder = Engine.newInstance("Folder", w)
	Engine.instData[folder].props.Name = "Assets"
	local function mesh(name, size)
		local m = Engine.newInstance("MeshPart", w)
		Engine.instData[m].props.Name = name
		Engine.instData[m].props.Size = size
		Engine.setParent(m, folder)
	end
	mesh("Fish_CroissantoCarpo", V3.new(2, 2.4, 4))
	mesh("Dock_Deck", V3.new(10, 1, 10))
	mesh("Dock_Post", V3.new(1.4, 20, 1.4))
	mesh("Lurker_Head", V3.new(26, 22, 28))
	mesh("Lurker_Eye", V3.new(6, 6, 3))
	mesh("Tree_Pine", V3.new(8, 22, 8))
	mesh("Aquarium_Pedestal", V3.new(6, 3, 6))
	mesh("Aquarium_Glass", V3.new(5, 5, 5))
	mesh("Stall_Market", V3.new(14, 11, 10))
	mesh("Rod_Twig", V3.new(0.5, 0.5, 7))
	-- the story group (sizes from assets/story/manifest.json)
	mesh("Lake_Sign", V3.new(7, 9, 1))
	mesh("Brainrot_Meteor", V3.new(30, 26, 30))
	mesh("Debris_Toast", V3.new(1.99, 0.48, 2))
	mesh("Debris_Sneaker", V3.new(1.06, 1.09, 2))
	mesh("Debris_Cup", V3.new(1.24, 2, 1.26))
	mesh("Debris_PizzaBox", V3.new(1.53, 0.7, 2))
	mesh("Debris_Donut", V3.new(2, 0.69, 2))
	mesh("Debris_RubberDuck", V3.new(1.26, 1.43, 2))
	mesh("Debris_Sock", V3.new(1.6, 0.41, 2))
	mesh("Debris_Trumpet", V3.new(0.77, 0.89, 2))
	Engine.setParent(folder, w.services.ReplicatedStorage)
	w:bootServer()
	task.wait(0.3)
	local map = w.workspace.Map
	-- the HD lake sign: no primitive post, the words sit on the sign's own panel, facing the spawn
	local signMesh = map:FindFirstChild("Lake_Sign")
	local plate = map:FindFirstChild("LakeSign")
	t.require(signMesh ~= nil and plate ~= nil, "lake sign mesh + text plate placed")
	t.check(map:FindFirstChild("LakeSignPost") == nil, "no primitive post under the HD sign")
	t.check(plate.Transparency == 1 and plate:FindFirstChildOfClass("SurfaceGui") ~= nil, "the text is a SurfaceGui on an invisible plate")
	t.check(string.find(plate:FindFirstChild("Text", true).Text, "HOOK LAKE") ~= nil, "the sign reads HOOK LAKE")
	local signCF = signMesh:GetPivot()
	local spawnFlat = V3.new(0, 0, -30) - signCF.Position -- players spawn around (0, z = -30)
	local toSpawn = V3.new(spawnFlat.X, 0, spawnFlat.Z).Unit
	t.check(signCF.LookVector:Dot(toSpawn) > 0.8, string.format("the sign's front faces the spawn (dot %.2f)", signCF.LookVector:Dot(toSpawn)))
	t.check(plate.CFrame.LookVector:Dot(signCF.LookVector) > 0.99, "the text faces the same way as the sign")
	local inFront = (plate.Position - signCF.Position):Dot(signCF.LookVector)
	t.check(inFront > 0.2 and inFront < 0.4, string.format("the text sits just in front of the board (%.2f studs)", inFront))
	t.check(math.abs(plate.Position.Y - (signCF.Position.Y + 1.057)) < 0.05, "the text is centred on the panel height")
	-- the meteor at the bottom of the shaft
	t.check(map.Shaft:FindFirstChild("Brainrot_Meteor") ~= nil, "the Brainrot Meteor mesh sits in the shaft")
	t.check(map.Shaft.BrainrotCore.Transparency > 0.5, "the neon core glows through the meteor instead of hiding it")
	local decks = 0
	for _, c in map:GetChildren() do
		if c.Name == "Dock_Deck" then
			decks += 1
		end
	end
	t.check(decks >= 5, "pier deck tiles placed (" .. decks .. ")")
	t.check(map.Pier.Transparency == 1, "primitive pier hidden (still collides)")
	t.check(map.FishMarket:FindFirstChild("Stall_Market") ~= nil, "market stall mesh used")
	t.check(w.services.ServerStorage.Lurker:FindFirstChild("Mesh") ~= nil, "Lurker head mesh used")
	local p = Kit.join(w, "Viewer")
	local rodMesh = p.Character.Rod:FindFirstChild("RodMesh")
	t.check(rodMesh ~= nil and p.Character.Rod.Handle.Transparency == 1, "rod tool shows the Blender rod mesh")
	Kit.goTo(w, p, "safe")
	Kit.fishOnce(w, p, 0.15)
	Kit.displayViaUI(w, p, 1)
	local model = Kit.plot(w, p).slots[1].pedestal:FindFirstChild("Fish_CroissantoCarpo")
	t.require(model ~= nil and model:FindFirstChild("Mesh") ~= nil, "tank uses the fish mesh")
	t.check(math.abs(model.Mesh.Size.Z - 3.6) < 0.01, string.format("fish scaled to 3.6 studs long (%.2f)", model.Mesh.Size.Z))
	t.check(model.Mesh.Anchored and not model.Mesh.CanCollide, "display fish anchored, no collision")
	-- one clear root, pivot at the mesh centre, a mouth at the front
	t.check(model.PrimaryPart == model.Mesh and (model:GetPivot().Position - model.Mesh.Position).Magnitude < 1e-4, "PrimaryPart = the mesh, pivot at its centre")
	local mouth = model.Mesh:FindFirstChild("Mouth")
	local pcf = model:GetPivot()
	t.check(mouth ~= nil and (mouth.WorldPosition - pcf.Position):Dot(pcf.LookVector) > 1.5, "the Mouth attachment sits at the fish's front (-Z)")
	-- the backwards-import fix (Config.ASSET_YAW_DEGREES = 180) must survive every later PivotTo
	local SC = shared(w, "Config")
	local SA = shared(w, "Assets")
	SC.ASSET_YAW_DEGREES = 180
	local f = SA.fish("CroissantoCarpo", 4, CFrame.new(), nil)
	SC.ASSET_YAW_DEGREES = 0
	local target = CFrame.new(10, 5, 3) * CFrame.Angles(0, 1, 0)
	f:PivotTo(target)
	t.check((f:GetPivot().Position - target.Position).Magnitude < 1e-4 and f:GetPivot().LookVector:Dot(target.LookVector) > 0.999, "PivotTo puts the pivot where asked")
	t.check(f.Mesh.CFrame.LookVector:Dot(target.LookVector) < -0.999, "…with the mesh still turned 180° by the yaw fix")
	local m2 = f.Mesh:FindFirstChild("Mouth")
	t.check(m2 and (m2.WorldPosition - target.Position):Dot(target.LookVector) > 1.5, "…and the mouth still at the pivot's front")
	-- the floating picnic junk uses the debris meshes
	local debris = w.workspace:FindFirstChild("DebrisFX")
	t.require(debris ~= nil and #debris:GetChildren() > 0, "debris spawned")
	local meshed = 0
	for _, m in debris:GetChildren() do
		if m:FindFirstChild("Mesh") then
			meshed += 1
		end
	end
	t.check(meshed == #debris:GetChildren(), string.format("every floating piece is a debris mesh (%d/%d)", meshed, #debris:GetChildren()))
end)

---------------------------------------------------------------------------
-- SAFETY / UI / MULTIPLAYER
---------------------------------------------------------------------------
test("anti-exploit: bad remote calls never grant anything or crash the server", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Exploiter")
	Kit.goTo(w, p, "safe")
	local ctx = w.clients[p]
	local R = w:runIn(ctx, function()
		return w:requireIn(ctx, w.services.ReplicatedStorage.Shared.Remotes)
	end)
	local d = Kit.data(w, p)
	w:runIn(ctx, function()
		R.BuyRod:FireServer("2")
		R.BuyRod:FireServer(2.5)
		R.BuyRod:FireServer(99)
		R.BuyRod:FireServer(6)
		R.BuyBag:FireServer()
		R.BuyAquarium:FireServer()
		R.Rebirth:FireServer()
		R.Rescue:FireServer()
		R.Reel:FireServer("x", true)
		R.Reel:FireServer(1, "yes")
		for _ = 1, 50 do
			R.Cast:FireServer()
		end
	end)
	task.wait(0.5)
	local bobbers = 0
	for _, c in w.workspace:GetChildren() do
		if string.find(c.Name, "_Bobber") then
			bobbers += 1
		end
	end
	t.check(bobbers <= 1, "cast spam creates at most one bobber (" .. bobbers .. ")")
	t.check(d.rod == 1 and d.bagLevel == 1 and d.rebirths == 0 and d.aquarium.upgrades == 0, "nothing bought for free")
	-- the spam above legitimately started one (tutorial) drop: let it finish first
	local Fishing = Kit.serverModule(w, "FishingService")
	task.wait(0.5)
	Kit.waitUntil(function()
		return not Fishing.isBusy(p)
	end, 20)
	task.wait(1)
	local caughtBefore = d.stats.caught
	local token
	Kit.goLedge(w, p, 1)
	local conn = w:runIn(ctx, function()
		return R.Bite.OnClientEvent:Connect(function(tok)
			token = tok
			R.Reel:FireServer(tok, true, false)
		end)
	end)
	w:activateTool(p)
	Kit.waitUntil(function()
		return token ~= nil
	end, 12)
	task.wait(0.5)
	t.check(token ~= nil and d.stats.caught == caughtBefore, "instant reel is rejected (token " .. tostring(token) .. ", caught " .. d.stats.caught .. " vs " .. caughtBefore .. ")")
	conn:Disconnect()
end)

test("UI: every panel opens and renders without errors", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Tester")
	for _, key in { "Shop", "Fish", "Index", "Quests", "Tale", "Daily", "Store" } do
		Kit.clickMenu(w, p, key)
		t.check(Kit.shown(w, p, "Panel"), key .. " panel visible")
		Kit.clickMenu(w, p, key)
		t.check(not Kit.shown(w, p, "Panel"), key .. " panel toggles closed")
	end
	Kit.clickMenu(w, p, "Index")
	t.check(Kit.screenHas(w, p, "Fish Index  0/17"), "index title counts 17 fish")
	t.check(Kit.screenHas(w, p, "cast 1000m to unlock"), "locked fish show their distance")
	Kit.clickMenu(w, p, "Store")
	t.check(Kit.screenHas(w, p, "2x Power"), "store sells 2x Power")
end)

test("multiplayer: Legendary catch is announced to everyone", function(t)
	local w = Kit.boot()
	local a = Kit.join(w, "Alice")
	local b = Kit.join(w, "Bob")
	Kit.goTo(w, a, "safe")
	Kit.fishOnce(w, a, 0.15)
	local FishData = shared(w, "FishData")
	local realRoll = FishData.roll
	FishData.roll = function()
		return "TostapaneTunarino"
	end
	local r
	for _ = 1, 4 do
		r = Kit.fishOnce(w, a, 0.12)
		if r == "caught" then
			break
		end
	end
	FishData.roll = realRoll
	t.require(r == "caught", "Alice landed the Legendary")
	t.check(Kit.waitUntil(function()
		return string.find(Kit.text(w, b, "BannerText") or "", "LEGENDARY") ~= nil
	end, 2), "Bob sees the announcement")
	Kit.waitUntil(function()
		return w.prompts.invites >= 1
	end, 5)
	t.check(w.prompts.invites >= 1, "Alice got the invite-friends prompt")
end)

test("respawn: rod comes back once, fishing still works", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Tester")
	w:spawnCharacter(p)
	task.wait(1.5)
	local rods = 0
	for _, c in p.Backpack:GetChildren() do
		if c.Name == "Rod" then
			rods += 1
		end
	end
	if p.Character:FindFirstChild("Rod") then
		rods += 1
	end
	t.check(rods == 1, "exactly one rod after respawn (" .. rods .. ")")
	Kit.goTo(w, p, "safe")
	t.check(Kit.fishOnce(w, p, 0.15) == "caught", "fishing after respawn")
end)

---------------------------------------------------------------------------
-- STUDIO TOOLS
---------------------------------------------------------------------------
test("dev tools (Studio): DEV panel commands all work", function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Dev")
	local d = Kit.data(w, p)
	t.require(Kit.shown(w, p, "DevButton"), "DEV button visible in Studio")
	w:click(p, w:findGui(p, "DevButton"))
	task.wait(0.1)
	local function dev(cmd)
		w:click(p, w:findGui(p, "Dev_" .. cmd))
		task.wait(0.3)
	end
	dev("coins")
	t.check(d.coins == 1000, "+1000 coins")
	dev("power")
	t.check(string.find(Kit.text(w, p, "CastText") or "", "Kelp Forest") ~= nil or (task.wait(1) and string.find(Kit.text(w, p, "CastText") or "", "Kelp Forest") ~= nil), "power jumps to the next zone: " .. tostring(Kit.text(w, p, "CastText")))
	dev("rainbow")
	t.check(#d.bag == 1 and d.bag[1].m == "Rainbow", "rainbow fish given")
	dev("collect")
	t.check(d.pending >= 1000, "cash put on the pad")
	dev("night")
	t.check(Kit.waitForPhase(w, "Night", 2), "skipped to night")
	dev("fillbag")
	t.check(#d.bag == 10, "bag filled")
	Kit.goTo(w, p, "deepEast")
	dev("lurker")
	t.check(Kit.waitUntil(function()
		return #d.bag == 0
	end, 8), "forced Lurker strike hit the player")
	dev("frenzy")
	t.check((w.services.ReplicatedStorage:GetAttribute("FrenzyUntil") or 0) > 0, "dev: all beacons lit → Frenzy")
	dev("day")
	t.check(Kit.waitForPhase(w, "Day", 2), "skipped to day")
	dev("reset")
	d = Kit.data(w, p)
	t.check(d.coins == 0 and d.power < 5, "save reset")
end)

test("dev tools: completely disabled on a live (non-Studio) server", function(t)
	local w = Kit.boot({ isStudio = false })
	local p = Kit.join(w, "Exploiter")
	local d = Kit.data(w, p)
	t.check(w:findGui(p, "DevButton") == nil, "no DEV button for live players")
	local ctx = w.clients[p]
	w:runIn(ctx, function()
		local R = w:requireIn(ctx, w.services.ReplicatedStorage.Shared.Remotes)
		R.DevCommand:FireServer("coins")
		R.DevCommand:FireServer("power")
	end)
	task.wait(0.5)
	t.check(d.coins == 0, "DevCommand ignored on live servers")
end)

test("dev tools: script errors (server and client) show up on screen", { allowErrors = true }, function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Dev")
	w:runIn(w.serverCtx, function()
		task.spawn(function()
			error("INTENTIONAL server test error")
		end)
	end)
	w:runIn(w.clients[p], function()
		task.spawn(function()
			error("INTENTIONAL client test error")
		end)
	end)
	t.check(Kit.waitUntil(function()
		return Kit.shown(w, p, "ErrorBar") and string.find(Kit.text(w, p, "ErrorBar") or "", "2 script errors") ~= nil
	end, 2), "error bar counts both errors")
	w:click(p, w:findGui(p, "ErrorBar"))
	task.wait(0.1)
	t.check(Kit.screenHas(w, p, "INTENTIONAL server test error"), "server error text visible")
end)

---------------------------------------------------------------------------
-- LURKER RAID
---------------------------------------------------------------------------
-- bot: click PULL every `interval` seconds; respect "LET GO!" unless `ignoreThrash`
local function raidBot(w, p, interval, ignoreThrash)
	local button = w:findGui(p, "RaidPull")
	local letGo = w:findGui(p, "RaidLetGo")
	while w.services.ReplicatedStorage:GetAttribute("RaidState") == "active" do
		if button.Visible and (ignoreThrash or not letGo.Visible) then
			w:click(p, button)
		end
		task.wait(interval)
	end
end

test("raid: starts by itself near dawn; the server pulls together, wins loot", { timeout = 600 }, function(t)
	local w = Kit.boot()
	local a = Kit.join(w, "Alice")
	local b = Kit.join(w, "Bob")
	local da, db = Kit.data(w, a), Kit.data(w, b)
	da.power, db.power = 2000, 50
	t.require(Kit.waitUntil(function()
		return w.services.ReplicatedStorage:GetAttribute("RaidState") == "warning"
	end, 200), "the raid begins during the night by itself")
	t.check(Kit.phase(w) == "Night", "it's night")
	t.check(Kit.waitUntil(function()
		return Kit.shown(w, a, "RaidFrame") and Kit.screenHas(w, a, "RISING")
	end, 1), "warning HUD")
	t.check(w.workspace:FindFirstChild("RaidLurker") ~= nil, "the Lurker rises from the sinkhole")
	Kit.waitUntil(function()
		return w.services.ReplicatedStorage:GetAttribute("RaidState") == "active"
	end, 15)
	local maxHp = w.services.ReplicatedStorage:GetAttribute("RaidMaxHP")
	t.note("raid HP for 2 players: " .. tostring(maxHp))
	local coinsA, baitA = da.coins, da.goldenBait
	task.spawn(raidBot, w, a, 0.12)
	raidBot(w, b, 0.2)
	local result = w.services.ReplicatedStorage:GetAttribute("RaidState")
	t.check(result == "won", "the server won (" .. tostring(result) .. ")")
	task.wait(0.5)
	t.check(da.coins - coinsA >= 1000 and da.goldenBait == baitA + 3, "Alice got coins + 3 Golden Bait")
	t.check(Kit.screenHas(w, a, "RAID WON"), "win banner")
	t.check(Kit.waitUntil(function()
		return w.workspace:FindFirstChild("RaidLurker") == nil
	end, 4), "the Lurker sinks away")
end)

test("raid: thrash pulls give slack; nobody pulling = the Lurker eats every bag", { timeout = 400 }, function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Lazy")
	local d = Kit.data(w, p)
	for _ = 1, 3 do
		table.insert(d.bag, { id = "PicklePerchio", kg = 1, n = false })
	end
	local Raid = Kit.serverModule(w, "RaidService")
	task.spawn(Raid.start)
	Kit.waitUntil(function()
		return w.services.ReplicatedStorage:GetAttribute("RaidState") == "active"
	end, 15)
	-- pull down to the first thrash, then keep pulling during it: HP must go UP
	local RS = w.services.ReplicatedStorage
	local ctx = w.clients[p]
	local R = w:runIn(ctx, function()
		return w:requireIn(ctx, RS.Shared.Remotes)
	end)
	d.power = 1e6 -- big pulls
	Kit.waitUntil(function()
		w:runIn(ctx, function()
			R.RaidPull:FireServer(3)
		end)
		task.wait(0.25)
		return (RS:GetAttribute("RaidThrash") or 0) > w.workspace:GetServerTimeNow()
	end, 20)
	local hpAtThrash = RS:GetAttribute("RaidHP")
	w:runIn(ctx, function()
		R.RaidPull:FireServer(3)
	end)
	task.wait(0.3)
	t.check(RS:GetAttribute("RaidHP") > hpAtThrash, "pulling during a thrash heals the Lurker")
	t.check(Kit.waitUntil(function()
		return Kit.shown(w, p, "RaidLetGo")
	end, 1), "LET GO! shown")
	-- autoclicker spam is capped
	local before = RS:GetAttribute("RaidHP")
	task.wait(3.2) -- thrash over
	before = RS:GetAttribute("RaidHP")
	w:runIn(ctx, function()
		R.RaidPull:FireServer(100000)
	end)
	task.wait(0.3)
	local dmgPerPull = 1 + math.log10(1 + d.power)
	t.check(before - RS:GetAttribute("RaidHP") <= dmgPerPull * 12 + 0.01, "a huge pull count is capped at 12/s")
	-- stop pulling: the Lurker wins
	Kit.waitUntil(function()
		return RS:GetAttribute("RaidState") ~= "active"
	end, 45)
	t.check(RS:GetAttribute("RaidState") == "lost", "nobody pulling → raid lost")
	task.wait(0.3)
	t.check(#d.bag == 0 and #d.lostBag == 3, "the Lurker ate the unsold bag")
	t.check(Kit.screenHas(w, p, "swallowed"), "loss banner")
end)

---------------------------------------------------------------------------
-- LAYOUT
---------------------------------------------------------------------------
local function rectOf(inst, vp)
	local sc = inst:FindFirstChild("AutoScale")
	local s = sc and sc.Scale or 1
	local sx = (inst.Size.X.Scale * vp.X + inst.Size.X.Offset) * s
	local sy = (inst.Size.Y.Scale * vp.Y + inst.Size.Y.Offset) * s
	local px = inst.Position.X.Scale * vp.X + inst.Position.X.Offset - inst.AnchorPoint.X * sx
	local py = inst.Position.Y.Scale * vp.Y + inst.Position.Y.Offset - inst.AnchorPoint.Y * sy
	return px, py, sx, sy
end

for _, device in {
	{ name = "phone landscape", vp = Engine.datatypes.Vector2.new(844, 390) },
	{ name = "small phone", vp = Engine.datatypes.Vector2.new(667, 375) },
	{ name = "tablet", vp = Engine.datatypes.Vector2.new(1024, 768) },
	{ name = "desktop", vp = Engine.datatypes.Vector2.new(1920, 1080) },
} do
	test("layout: HUD fits on " .. device.name .. " (" .. device.vp.X .. "x" .. device.vp.Y .. ")", function(t)
		local w = Kit.boot({ viewport = device.vp })
		local p = Kit.join(w, "Mobile")
		local vp = device.vp
		local hud = p.PlayerGui.HUD
		local rects = {}
		for _, name in { "Clock", "PowerPanel", "Menu", "BottomBar", "Hint", "ReelFrame", "Status", "DevButton" } do
			local inst = hud:FindFirstChild(name)
			t.require(inst ~= nil, name .. " exists")
			local x, y, sx, sy = rectOf(inst, vp)
			rects[name] = { x, y, sx, sy }
			t.check(x >= -1 and y >= -1 and x + sx <= vp.X + 1 and y + sy <= vp.Y + 1, string.format("%s on screen (x=%d y=%d w=%d h=%d)", name, x, y, sx, sy))
		end
		local function overlap(a, b)
			local A, B = rects[a], rects[b]
			return A[1] < B[1] + B[3] and B[1] < A[1] + A[3] and A[2] < B[2] + B[4] and B[2] < A[2] + A[4]
		end
		for _, pair in {
			{ "Menu", "BottomBar" }, { "Menu", "Clock" }, { "Menu", "PowerPanel" }, { "Clock", "PowerPanel" },
			{ "Hint", "ReelFrame" }, { "ReelFrame", "BottomBar" }, { "Hint", "BottomBar" }, { "Status", "BottomBar" },
			{ "Menu", "DevButton" }, { "DevButton", "BottomBar" },
		} do
			t.check(not overlap(pair[1], pair[2]), pair[1] .. " doesn't overlap " .. pair[2])
		end
		local px, py, psx, psy = rectOf(hud.Panel, vp)
		t.check(psx >= 300 and psy >= 250 and px >= 0 and py >= 0, string.format("panels usable (%dx%d)", psx, psy))
		t.note(string.format("UI scale %.2f", hud.Menu.AutoScale.Scale))
	end)
end

---------------------------------------------------------------------------
-- PLAYTHROUGH
---------------------------------------------------------------------------
test("playthrough: 60 minutes of bot play (economy + stability)", { timeout = 4000 }, function(t)
	local w = Kit.boot()
	local p = Kit.join(w, "Grinder")
	local d = Kit.data(w, p)
	local Config = shared(w, "Config")
	local Formulas = shared(w, "Formulas")
	local FishData = shared(w, "FishData")
	local start = S.now
	local milestones = {}
	local lastZone = 1
	local function minutes()
		return (S.now - start) / 60
	end
	local function note(text)
		table.insert(milestones, string.format("%5.1f min  %s", minutes(), text))
	end
	local function incomeOf(f)
		return Formulas.fishIncome(f.id, f.kg, f.n, f.m)
	end
	while minutes() < 60 do
		-- buy the next rod when affordable (it multiplies power)
		local nextRod = Config.Rods[d.rod + 1]
		if nextRod and d.coins >= nextRod.price then
			Kit.clickMenu(w, p, "Shop")
			Kit.clickText(w, p, "💰 " .. Formulas.short(nextRod.price))
			Kit.clickText(w, p, "^X$")
			note("bought " .. nextRod.name .. " (power x" .. nextRod.powerMult .. ")")
		end
		-- aquarium upgrades when cheap relative to coins
		local slotPrice = Config.AQUARIUM_SLOT_PRICES[d.aquarium.upgrades + 1]
		if slotPrice and d.coins >= slotPrice * 3 then
			Kit.clickMenu(w, p, "Fish")
			w:click(p, w:findGui(p, "BuySlots"))
			Kit.clickText(w, p, "^X$")
			note("aquarium +2 slots")
		end
		if d.power >= Formulas.rebirthPower(d.rebirths) then
			Kit.clickMenu(w, p, "Tale")
			Kit.clickText(w, p, "REBIRTH!")
			task.wait(0.3)
			note("REBIRTH " .. d.rebirths)
		end
		local zi = Formulas.zoneIndex(Formulas.castDistance(d.power))
		if zi > lastZone then
			lastZone = zi
			note("reached zone " .. Config.Zones[zi].name)
		end
		-- fish a bag full (flee from Lurker warnings)
		local capacity = Formulas.capacity(d.bagLevel, false)
		while #d.bag < capacity and minutes() < 60 do
			local night = Kit.phase(w) == "Night"
			if Kit.shown(w, p, "Warning") or not night then
				Kit.goTo(w, p, "safe")
			else
				Kit.goTo(w, p, "deepEast")
			end
			Kit.fishOnce(w, p, 0.3)
		end
		-- display the best fish (Display swaps out the weakest when the aquarium is full); sell the rest
		table.sort(d.bag, function(a, b)
			return incomeOf(a) > incomeOf(b)
		end)
		Kit.serverModule(w, "DataService").push(p)
		task.wait(0.2)
		for _ = 1, #d.bag do
			if #d.bag == 0 or not w:findGui(p, "Menu_Fish") then
				break
			end
			local before = #d.bag
			local swapsBefore = 0
			for _, f in d.aquarium.fish do
				swapsBefore += incomeOf(f)
			end
			pcall(Kit.displayViaUI, w, p, 1)
			local after = 0
			for _, f in d.aquarium.fish do
				after += incomeOf(f)
			end
			if #d.bag == before and after <= swapsBefore then
				break -- nothing better to show
			end
			table.sort(d.bag, function(a, b)
				return incomeOf(a) > incomeOf(b)
			end)
			Kit.serverModule(w, "DataService").push(p)
			task.wait(0.2)
		end
		if Kit.shown(w, p, "Panel") then
			Kit.clickText(w, p, "^X$")
		end
		Kit.sell(w, p)
		Kit.collect(w, p)
	end
	for _, m in milestones do
		t.note(m)
	end
	local idx = 0
	for _ in d.index do
		idx += 1
	end
	local income = Kit.serverModule(w, "AquariumService").incomePerSecond(p, d)
	t.note(string.format("after 60 min: power %s (cast %dm), coins %s, income $%s/s, rod %d, rebirths %d, caught %d, index %d/17, lurker hits %d",
		Formulas.short(d.power), Formulas.castDistance(d.power), Formulas.short(d.coins), Formulas.short(income), d.rod, d.rebirths, d.stats.caught, idx, d.stats.lurkerHits))
	t.check(d.rod >= 3, "reached the Fiberglass Rod or better within an hour")
	t.check(lastZone >= 3, "reached the Reed Maze or farther within an hour")
	_ = FishData
end)

return T
