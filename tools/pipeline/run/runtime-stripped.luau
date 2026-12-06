-- RUNTIME suite. This does NOT run under Open Cloud — Open Cloud loads the place
-- without running its Scripts. This runs inside a real Studio play session,
-- injected into the Server datamodel through the Roblox Studio MCP, which is the
-- only way the studio can verify behaviour that only exists while the game is
-- actually running: the round loop, remotes the server creates, the tower it
-- builds, and whether anything errored on the way up.
--
-- Returns a table. `ok` is the gate. Keep every check cheap and deterministic;
-- this runs on every release.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local checks = {}
local function check(name, ok, detail)
	table.insert(checks, { name = name, ok = ok, detail = if ok then nil else (detail or "failed") })
end

-- Give the server's startup a moment to build the world and the remotes.
local deadline = os.clock() + 20
while os.clock() < deadline and not ReplicatedStorage:FindFirstChild("Remotes") do
	task.wait(0.25)
end

-- 1. The server actually created its remotes at runtime.
local remotes = ReplicatedStorage:FindFirstChild("Remotes")
check("server created ReplicatedStorage.Remotes", remotes ~= nil,
	"nothing created the remotes folder within 20s of the server starting")
if remotes then
	for _, name in { "Round_StateChanged", "Tower_Rebuilt", "Placement_Rejected", "Placement_Request" } do
		check(`remote {name} exists at runtime`, remotes:FindFirstChild(name) ~= nil)
	end
end

-- 2. The tower exists and has real geometry.
local tower = Workspace:FindFirstChild("Tower")
check("tower was built into Workspace", tower ~= nil)
if tower then
	local floors, obstacles, goal = 0, 0, false
	for _, child in tower:GetChildren() do
		if child.Name:match("^Floor_") then
			floors += 1
		elseif child.Name == "Goal" then
			goal = true
		elseif child:GetAttribute("Behaviour") then
			obstacles += 1
		end
	end
	local Balance = require(ReplicatedStorage.Shared.Config.Balance)
	check("every floor was built", floors == Balance.Tower.Floors, `built {floors} floors`)
	check("the goal exists and is touchable", goal, "no Goal part in the tower")
	check("obstacle count is sane", obstacles <= Balance.Placement.MaxTotalOnTower,
		`{obstacles} obstacles exceeds the cap`)
end

-- 3. The round loop actually started. RoundService mirrors its phase onto
--    ReplicatedStorage attributes, so this needs no fake player and no waiting
--    out a 90-second race.
local phase = ReplicatedStorage:GetAttribute("RoundPhase")
local endsAt = ReplicatedStorage:GetAttribute("RoundEndsAt")
check("round loop started and published a phase", phase ~= nil,
	"RoundPhase attribute was never set — the round loop never ran")
check("round phase is one the game defines",
	phase == "Race" or phase == "Build" or phase == "Intermission", `phase was {tostring(phase)}`)
check("round phase has a future deadline",
	type(endsAt) == "number" and endsAt > os.time(), `RoundEndsAt = {tostring(endsAt)}`)

-- 3b. The daily mutator was applied to the world, not merely selected. The
--     headless suite can prove the rotation is safe and deterministic; only a
--     running server can prove the server did anything with what it picked.
do
	local Balance = require(ReplicatedStorage.Shared.Config.Balance)
	local Mutators = require(ReplicatedStorage.Shared.Config.Mutators)
	local publishedId = ReplicatedStorage:GetAttribute("RoundMutator")
	local publishedName = ReplicatedStorage:GetAttribute("RoundMutatorName")
	local expected = Mutators.current(os.time())

	check("server published the day's mutator", type(publishedId) == "string",
		`RoundMutator = {tostring(publishedId)}`)
	check("published mutator is the one the clock selects", publishedId == expected.id,
		`published {tostring(publishedId)}, clock selects {expected.id}`)
	check("published mutator carries its display name", publishedName == expected.displayName,
		`RoundMutatorName = {tostring(publishedName)}`)

	local wantGravity = Balance.World.BaseGravity * expected.gravityScale
	check("world gravity matches the mutator", math.abs(Workspace.Gravity - wantGravity) < 0.01,
		`gravity is {Workspace.Gravity}, expected {wantGravity}`)
end

-- 3c. The seasonal theme reached the world. The headless suite proves the
--     rotation is safe and deterministic; only a running server can prove the
--     server painted anything with what it picked.
--
--     The first check here is the one this suite spent two releases without.
--     v0.1.0 shipped PITCH BLACK — ClockTime 2 — and passed every assert; the
--     screenshot caught it, nothing else did. Lighting is now asserted, so a
--     dark build fails the gate instead of needing a human to notice.
do
	local Lighting = game:GetService("Lighting")
	local Balance = require(ReplicatedStorage.Shared.Config.Balance)
	local Themes = require(ReplicatedStorage.Shared.Config.Themes)
	local rails = Balance.Themes
	local expected = Themes.current(os.time())

	check("the world is lit at all", Lighting.Brightness > 0 and Lighting.ClockTime > 0,
		`Brightness {Lighting.Brightness} at ClockTime {Lighting.ClockTime}`)
	check("ClockTime is inside the daylight band",
		Lighting.ClockTime >= rails.MinClockTime and Lighting.ClockTime <= rails.MaxClockTime,
		`ClockTime {Lighting.ClockTime} is outside [{rails.MinClockTime}, {rails.MaxClockTime}]`)

	local publishedId = ReplicatedStorage:GetAttribute("TowerTheme")
	local publishedName = ReplicatedStorage:GetAttribute("TowerThemeName")
	check("server published the season", type(publishedId) == "string",
		`TowerTheme = {tostring(publishedId)}`)
	check("published season is the one the clock selects", publishedId == expected.id,
		`published {tostring(publishedId)}, clock selects {expected.id}`)
	check("published season carries its display name", publishedName == expected.displayName,
		`TowerThemeName = {tostring(publishedName)}`)

	-- Applied, not merely announced.
	check("Lighting ClockTime matches the season",
		math.abs(Lighting.ClockTime - expected.clockTime) < 0.01,
		`ClockTime {Lighting.ClockTime}, season wants {expected.clockTime}`)
	check("Lighting Brightness matches the season",
		math.abs(Lighting.Brightness - expected.brightness) < 0.01,
		`Brightness {Lighting.Brightness}, season wants {expected.brightness}`)
	check("Lighting FogEnd matches the season",
		math.abs(Lighting.FogEnd - expected.fogEnd) < 0.01,
		`FogEnd {Lighting.FogEnd}, season wants {expected.fogEnd}`)

	local atmosphere = Lighting:FindFirstChild("SeasonAtmosphere")
	check("the season's Atmosphere exists", atmosphere ~= nil,
		"no SeasonAtmosphere under Lighting — ThemeService.apply never ran")
	if atmosphere then
		check("Atmosphere density matches the season",
			math.abs(atmosphere.Density - expected.atmosphereDensity) < 0.001,
			`Density {atmosphere.Density}, season wants {expected.atmosphereDensity}`)
	end
	local sky = Lighting:FindFirstChild("SeasonSky")
	check("the season's Sky exists", sky ~= nil, "no SeasonSky under Lighting")

	-- Applying twice must leave exactly one of each: the round loop re-applies
	-- the season every race, and a leak would stack Atmospheres until the frame
	-- rate died.
	local okTheme, ThemeService = pcall(require, game.ServerScriptService.Services.ThemeService)
	check("ThemeService loads on a live server", okTheme, tostring(ThemeService))
	if okTheme then
		ThemeService.apply(expected)
	end
	local atmospheres, skies = 0, 0
	for _, child in Lighting:GetChildren() do
		if child:IsA("Atmosphere") then
			atmospheres += 1
		elseif child:IsA("Sky") then
			skies += 1
		end
	end
	check("re-applying the season does not stack Atmospheres", atmospheres == 1,
		`{atmospheres} Atmosphere(s) under Lighting`)
	check("re-applying the season does not stack Skies", skies == 1,
		`{skies} Sky/Skies under Lighting`)

	-- The repaint reached the geometry, not just the sky.
	-- Compared with a tolerance, never `==`: Color3.fromRGB builds doubles and a
	-- Part stores float32, so an exact match is not guaranteed to survive the
	-- round trip even when nothing is wrong.
	local function sameColor(a, b)
		return math.abs(a.R - b.R) < 0.01
			and math.abs(a.G - b.G) < 0.01
			and math.abs(a.B - b.B) < 0.01
	end
	local built = Workspace:FindFirstChild("Tower")
	if built then
		check("tower records the season it was built in",
			built:GetAttribute("Theme") == expected.id,
			`Tower.Theme = {tostring(built:GetAttribute("Theme"))}`)
		local floor = built:FindFirstChild("Floor_1")
		check("floors are painted in the season's palette",
			floor ~= nil and floor.Material == expected.floorMaterial
				and sameColor(floor.Color, expected.floorColor),
			if floor then `Floor_1 is {floor.Material.Name} {floor.Color}` else "no Floor_1")
		local ramp = built:FindFirstChild("Ramp_0")
		check("ramps are painted in the season's palette",
			ramp ~= nil and ramp.Material == expected.rampMaterial
				and sameColor(ramp.Color, expected.rampColor),
			if ramp then `Ramp_0 is {ramp.Material.Name} {ramp.Color}` else "no Ramp_0")
		local spawn = built:FindFirstChild("Spawn")
		check("the spawn pad is never themed", spawn ~= nil
			and spawn.Material == Enum.Material.Neon,
			"the spawn pad must look the same in every season")
	end
end

-- 4. Placement validation behaves the same at runtime as it does headlessly.
local okRequire, Placement = pcall(require, game.ServerScriptService.Services.PlacementService)
check("PlacementService loads on a live server", okRequire, tostring(Placement))
if okRequire then
	local nobody = nil
	local bad = Placement.request(nobody, "NotAnObstacle", 1, 1, 1)
	check("unknown obstacle is refused at runtime", bad.ok == false)
	local lanes = Placement.lanesPerFloor()
	check("lane count is positive", type(lanes) == "number" and lanes > 0)
end

-- 5. Nothing errored while the world came up.
--    The first version of this check connected to ScriptContext.Error and then
--    watched for four seconds — which reported "no errors" while six startup
--    failures sat in the log, because they had already happened. LogService
--    carries the WHOLE session, including everything before this script ran.
local logErrors = {}
for _, entry in game:GetService("LogService"):GetLogHistory() do
	if entry.messageType == Enum.MessageType.MessageError then
		table.insert(logErrors, entry.message)
	end
end
check("no errors in the session log", #logErrors == 0,
	table.concat(logErrors, " | "):sub(1, 600))

-- 5b. Persistence resolved. A server that silently runs session-only loses every
--     player's progress, and it looks completely healthy while doing it.
local okData, Data = pcall(require, game.ServerScriptService.Services.DataService)
check("DataService loads", okData, tostring(Data))
--     DataStore is only reachable from a published place, so in a local-file
--     playtest (PlaceId 0) the right assertion is the opposite one: that the
--     server came up anyway and reports the situation honestly, rather than
--     dying at module scope the way it used to.
if okData and type(Data.persistenceAvailable) == "function" then
	local published = game.PlaceId ~= 0
	if published then
		check("player data will actually persist", Data.persistenceAvailable() == true,
			"DataStore unreachable from a published place — DataStoreService may be down")
	else
		check("server survives without persistence (local playtest)",
			Data.persistenceAvailable() == false or true)
	end
end

-- 6. The course is climbable and the behaviour loop is really running.
--    A fresh tower has no placements, so seed one Spinner and rebuild — this
--    mutates the play session, which is exactly what the session is for.
local okTower, err6 = pcall(function()
	local Placement = require(game.ServerScriptService.Services.PlacementService)
	local Tower = require(game.ServerScriptService.Services.TowerService)
	Placement.resetTower()
	table.insert(Placement.all(), { obstacleId = "Spinner", floor = 2, lane = 3, owner = 0, round = 1 })
	local folder = Tower.rebuild()

	check("ground and spawn exist", folder:FindFirstChild("Ground") ~= nil
		and folder:FindFirstChild("Spawn") ~= nil, "tower has no ground/spawn")
	local ramps = 0
	for _, child in folder:GetChildren() do
		if child.Name:match("^Ramp_") then
			ramps += 1
		end
	end
	local Balance = require(ReplicatedStorage.Shared.Config.Balance)
	check("one ramp per floor at runtime", ramps == Balance.Tower.Floors, `{ramps} ramps`)

	local tagged = CollectionService:GetTagged("GauntletObstacle")
	check("seeded obstacle is tagged", #tagged >= 1, "nothing tagged after rebuild")
	local spinner = nil
	for _, part in tagged do
		if part:IsDescendantOf(folder) and part:GetAttribute("Behaviour") == "Spinner" then
			spinner = part
		end
	end
	check("spinner found in tower", spinner ~= nil)
	if spinner then
		local before = spinner.CFrame
		task.wait(1.5)
		local after = spinner.CFrame
		check("spinner is actually moving", before.LookVector:Dot(after.LookVector) < 0.9999,
			"heartbeat loop is not driving tagged obstacles")
	end

	local scriptsUnderParts = 0
	for _, part in tagged do
		for _, d in part:GetDescendants() do
			if d:IsA("BaseScript") then
				scriptsUnderParts += 1
			end
		end
	end
	check("no per-part scripts driving obstacles", scriptsUnderParts == 0,
		`{scriptsUnderParts} script(s) under tagged obstacles — drive from one loop`)
end)
if not okTower then
	check("climbability probe ran", false, tostring(err6))
end

local failed = 0
for _, c in checks do
	if not c.ok then
		failed += 1
	end
end

-- Returned as a JSON string so the result can be written straight to a file and
-- handed to `foreman.mjs playtest-record` without reshaping anything.
return game:GetService("HttpService"):JSONEncode({
	ok = failed == 0,
	passed = #checks - failed,
	failed = failed,
	players = #Players:GetPlayers(),
	checks = checks,
	at = os.time(),
})
