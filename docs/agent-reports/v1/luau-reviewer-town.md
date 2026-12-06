=== REVIEW REPORT ===
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town), step 4 review
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-town.md
Architecture: T-Interactive/games/voxelwars/architecture-town.md (companions architecture-hub.md, architecture.md; world report reports/v1/world-builder-town-greybox.md; code reports reports/v1/luau-scripter-town-code.md and luau-scripter-town-checks.md)
Task: review the town's code (18 scripts): HubDress town path, its readers, InteriorFade/MatchCamera, HubWalks MaxWalk, the Studio checks' town branches, and the scripter's two phase-2 issues plus the Game Master's C121 decision
Scope: MEDIUM (an 18-script change set on a codebase reviewed before; the large harnesses were reviewed diff-first). 5 scripts read in full (HubDress 761, InteriorFade 352, MatchCamera 365, HubWalks 327, ClientMain 161 = 1,966 lines). Every changed hunk of the other 13 read with context against bffcde4a (MetaConfig +367, WorldHarness +433, MapPrint +308, WorldProbe +222, TrainingHarness +77, MetaHarness +74, LobbyService, TrainingService, HubLighting, HubWorldFx, ModeStatues, TrainingProbe, Config), plus targeted reads (WorldHarness wHubBots 1140-1300 and C121, TrainingProbe standAtPrompt, ModeStatues header and Init). 14 integration points checked: Main boot order, Brains.Hub, BotService hub bots, ChestCutscene, AudioWorld, LeaderboardService, ClassService, Interact, MetaUI/HubFx statue slots, PolicyGate, ReceiptService, PassService, StarterPlayer camera occlusion, MapTown contents. Out of scope: lines no hunk touched, which earlier cycles reviewed. The earlier 8a274935 WorldProbe probe fix was already committed before this round.
Completeness: GAP by design. Unchanged regions of MetaConfig, Config, LobbyService, TrainingService, HubLighting, HubWorldFx, ModeStatues, TrainingProbe, WorldProbe, MapPrint, WorldHarness, MetaHarness and TrainingHarness were not re-read. Every changed hunk was read. All 18 Studio Sources equal the mirror byte for byte (bytes and djb2 computed in Edit, matching .mirror-manifest.json at 2026-11-06T16:24:47Z), so the mirror line numbers below are Studio Source lines. The cited lines were also confirmed with script_read.
Play session: none (get_studio_state: Edit; I read the Edit datamodel only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (121 scripts, 0 findings in remote-audit, exploit-lint, content-lint, schema-guard, Selene, StyLua; 2026-11-06T16:24:47Z)

SCRIPTER ISSUES JUDGED:
- Phase 1 #1 (HubWalks rebuild hitch): resolved in phase 2. MaxWalk 90, town only (HubWalks.luau:203-220). The code only shuts pairs and never opens one. Slice 5 reach is nil. The measured 14.5 ms is accepted (see Not confirmed).
- Phase 1 #2 (C115 baseline needs expected): resolved. C115 town passed with baseline.expected (phase 2), and WorldHarness:282-288 fails loudly without it.
- Phase 2 #1 (C121 live run is chance-dependent): FIX, issue #2. The Game Master's decision (start at 17/25, require a door crossing, 0 stuck, report entries) is sound and makes the crossing deterministic. 17 and 25 each have exactly one open walk, out through the door (Brains.Hub resync → NearestClear → Options). Three amendments go with it: keep a minimum run time, require the placement, and update the walkthrough.
- Phase 2 #2 (portal probe stand on a step junction): concur, LOW, issue #7. It stands on Dais_StepB's edge, 6 studs from a 10-stud prompt, so it cannot leave range.

ISSUES: 7 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 5)

#1 [MEDIUM]: Town checks miss row errors that throw during the apply, after the first Drop; a check that throws skips both dressings
Location: ServerScriptService.Server.Services.HubDress:399-443 (stepOf), 447-530 (checkTown), 598-640 (runTown); new helper after 359   (mirror: T-Interactive/games/voxelwars/src-mirror/ServerScriptService/Server/Services/HubDress.luau:399)
Expected: all or nothing (architecture section 4 and Risk Areas: "never half-moved"). Every row that can make runTown fail is caught before inst:Destroy() at :609. A bad row falls back to the slice 5 dressing.
Actual: three kinds of row error pass checkTown and throw only during the apply.
- (a) A Part row's Attributes are checked only as "a table" (:432). An illegal name (RBX prefix, a space, over 100 characters) or value type (a table, an Instance) throws at target:SetAttribute (:545), after the Drops.
- (b) The template is not checked for Archivable. Clone() then returns nil, and clone.Name (:615) throws after the Drops and Moves.
- (c) A Layout zone that is also a Drop, or a zone listed twice, passes. The first makes DressZone parent art into a destroyed folder (throws). The second makes the second DressZone find an empty source and strip the town art the first one brought in. An illegal AppliedAttribute throws at :631, after everything.
Also, checkTown itself throws on a nil or non-string row (e.g. resolve with nil). Main:144 catches that, so neither the town nor slice 5 is dressed. Today's rows trip none of these: Edit shows Waypoint_01 Archivable true and the only Attributes are LookAt Vector3s.
Impact: one bad config row on a later edit gives the half-moved map the architecture rules out. Kept items are moved, TownLayout is unset, so LobbyService spawns players at slice 5's (0,201.6,56) on the town's grand stairs. Main's comment "never a kept item" is then false. Polish is Studio-only today, so this is a test-place risk now and a live risk the day Polish ships.
Fix: luau-scripter — add attributeProblem after droppedUnder, replace stepOf, checkTown and runTown with the blocks below (only checks are added; the apply order is unchanged).
Current code:
```lua
	elseif row.Attributes ~= nil and type(row.Attributes) ~= "table" then
		return nil, path .. ": Attributes is not a table"
	end
	return {
		Path = path,
		Target = target,
		CFrame = row.CFrame,
		Size = row.Size,
		Attributes = row.Attributes,
	},
		nil
end
```
```lua
	local template = resolve(map, layout.WaypointTemplate)
	local holder = if template then template.Parent else nil
	if not template or not template:IsA("BasePart") or not holder then
		table.insert(problems, "no BasePart " .. tostring(layout.WaypointTemplate) .. " to clone")
	else
		town.Template = template
```
```lua
	local root = ServerStorage:FindFirstChild(layout.Source)
	local town, problems = checkTown(map, root, layout)
	if #problems > 0 then
```
Replacement code (complete functions, paste as-is; attributeProblem goes right after droppedUnder's `end` at :359):
```lua
-- An unparented scratch instance: the engine itself says whether an attribute name and value can be set, so no Layout
-- row is found bad by a throw halfway through the town.
local attributeProbe = Instance.new("Configuration")

local function attributeProblem(name: string, value: any): string?
	local ok, err = pcall(function()
		attributeProbe:SetAttribute(name, value)
	end)
	if not ok then
		return "the attribute " .. name .. " cannot be set (" .. tostring(err) .. ")"
	end
	attributeProbe:SetAttribute(name, nil)
	return nil
end
```
```lua
-- One Moves row against the map: its step, or why it cannot run.
local function stepOf(
	map: Instance,
	row: { [string]: any },
	gone: { [Instance]: boolean }
): (Step?, string?)
	local path = row.Path
	local target = if type(path) == "string" then resolve(map, path) else nil
	if not target then
		return nil, "no " .. tostring(path) .. " to move"
	elseif droppedUnder(target, gone) then
		return nil, tostring(path) .. " is dropped before it moves"
	end
	local offset = row.Offset
	if offset ~= nil then
		if typeof(offset) ~= "Vector3" then
			return nil, path .. ": Offset is not a Vector3"
		elseif not (target:IsA("Folder") or target:IsA("Model")) then
			return nil,
				path
					.. " is a "
					.. target.ClassName
					.. ", and a group row needs a Folder or a Model"
		elseif row.Yaw ~= nil and (type(row.Yaw) ~= "number" or not target:IsA("Model")) then
			return nil, path .. ": Yaw needs a number and a Model, not a " .. target.ClassName
		end
		return { Path = path, Target = target, Offset = offset, Yaw = row.Yaw }, nil
	end
	if typeof(row.CFrame) ~= "CFrame" then
		return nil, path .. ": a row needs a CFrame or an Offset"
	elseif not target:IsA("BasePart") then
		return nil, path .. " is a " .. target.ClassName .. ", and a Part row needs a BasePart"
	elseif row.Size ~= nil and typeof(row.Size) ~= "Vector3" then
		return nil, path .. ": Size is not a Vector3"
	elseif row.Attributes ~= nil and type(row.Attributes) ~= "table" then
		return nil, path .. ": Attributes is not a table"
	end
	-- Every attribute the row sets, tried on the probe: SetAttribute throws on a bad name or value, and after the Drops
	-- a throw would leave the map half moved.
	for key, value in row.Attributes or {} do
		local problem = if type(key) == "string"
			then attributeProblem(key, value)
			else "an attribute name is not a string"
		if problem then
			return nil, path .. ": " .. problem
		end
	end
	return {
		Path = path,
		Target = target,
		CFrame = row.CFrame,
		Size = row.Size,
		Attributes = row.Attributes,
	},
		nil
end
```
```lua
-- Every check of the town against the map as it is now, changing nothing: the resolved town, and every problem found
-- (the first is the warning's reason). Everything runTown does that could throw is tried here first.
local function checkTown(
	map: Instance,
	root: Instance?,
	layout: { [string]: any }
): (Town, { string })
	local problems: { string } = {}
	local town: Town = { Drops = {}, Steps = {}, Template = nil, Adds = {}, Zones = {} }
	if not root then
		table.insert(problems, "no ServerStorage." .. tostring(layout.Source))
	end
	local applied = layout.AppliedAttribute
	local appliedProblem = if type(applied) == "string"
		then attributeProblem(applied, true)
		else "it is not a string"
	if appliedProblem then
		table.insert(problems, "AppliedAttribute: " .. appliedProblem)
	end
	local gone: { [Instance]: boolean } = {}
	for _, path in layout.Drops do
		local inst = if type(path) == "string" then resolve(map, path) else nil
		if inst then
			table.insert(town.Drops, inst)
			gone[inst] = true
		else
			table.insert(problems, "no " .. tostring(path) .. " to drop")
		end
	end
	for _, row in layout.Moves do
		local step, why = stepOf(map, row, gone)
		if step then
			table.insert(town.Steps, step)
		else
			table.insert(problems, tostring(why))
		end
	end
	local templatePath = layout.WaypointTemplate
	local template = if type(templatePath) == "string" then resolve(map, templatePath) else nil
	local holder = if template then template.Parent else nil
	if not template or not template:IsA("BasePart") or not holder then
		table.insert(problems, "no BasePart " .. tostring(templatePath) .. " to clone")
	elseif not template.Archivable then
		-- Clone() returns nil for it, and the first Add would throw after the Drops.
		table.insert(problems, tostring(templatePath) .. " is not Archivable, so it cannot be cloned")
	elseif droppedUnder(template, gone) then
		table.insert(problems, tostring(templatePath) .. " is dropped before it is cloned")
	else
		town.Template = template
		local taken: { [string]: boolean } = {}
		for _, child in holder:GetChildren() do
			taken[child.Name] = true
		end
		for _, add in layout.Adds do
			if type(add.Name) ~= "string" or typeof(add.CFrame) ~= "CFrame" then
				table.insert(problems, "an Add needs a Name and a CFrame: " .. tostring(add.Name))
			elseif taken[add.Name] then
				table.insert(problems, "the Add " .. add.Name .. " takes a name already used")
			else
				taken[add.Name] = true
				table.insert(town.Adds, { Name = add.Name, CFrame = add.CFrame })
			end
		end
	end
	local boxes = boxesAfter(town.Steps)
	local listed: { [string]: boolean } = {}
	for _, name in layout.Zones do
		local zone = map:FindFirstChild(name)
		local source = if root then root:FindFirstChild(name) else nil
		if listed[name] then
			-- A second DressZone would find its source empty and strip the town art the first one brought in.
			table.insert(problems, name .. " is listed twice in Layout.Zones")
			continue
		end
		listed[name] = true
		if not zone then
			table.insert(problems, "no " .. map:GetFullName() .. "." .. name)
			continue
		elseif droppedUnder(zone, gone) then
			-- Its dressing would parent the town art into a destroyed folder, after the Drops.
			table.insert(problems, name .. " is a Layout zone and is dropped")
			continue
		end
		local _, staying, _, floorKeepers = plan(zone, nil, gone, boxes)
		if #floorKeepers > 0 then
			table.insert(
				problems,
				name
					.. ": the Floors rule would keep "
					.. pathOf(floorKeepers[1], map)
					.. (if #floorKeepers > 1 then " (+" .. (#floorKeepers - 1) .. ")" else "")
			)
		end
		if not root then
			continue
		elseif not source then
			table.insert(problems, "no " .. root:GetFullName() .. "." .. name)
		elseif #source:GetChildren() == 0 then
			table.insert(problems, source:GetFullName() .. " is empty")
		else
			local refused = refusal(source, staying)
			if refused then
				table.insert(problems, name .. ": " .. refused)
			elseif #floorKeepers == 0 then
				table.insert(town.Zones, { Name = name, Zone = zone, Source = source })
			end
		end
	end
	return town, problems
end
```
```lua
-- The town, all or nothing: nil once it stands, else why it was skipped (nothing has changed then).
local function runTown(map: Instance?, layout: { [string]: any }): string?
	if not map then
		return "no Workspace." .. DRESS.MapName
	end
	local root = if type(layout.Source) == "string" then ServerStorage:FindFirstChild(layout.Source) else nil
	-- The checks change nothing, so a row that makes one of them throw is a reason to skip like any other, and the
	-- slice 5 dressing still runs (Main's pcall would otherwise skip both).
	local checked, town, problems = pcall(checkTown, map, root, layout)
	if not checked then
		return "the Layout rows could not be checked: " .. tostring(town)
	end
	if #problems > 0 then
		return problems[1] .. (if #problems > 1 then " (+" .. (#problems - 1) .. " more)" else "")
	end
	-- Nothing below refuses or throws: every check above was made against the zones as they will stand, and every
	-- attribute, the template and the zone list were tried first.
	for _, inst in town.Drops do
		inst:Destroy()
	end
	local parts = applySteps(town.Steps)
	local template = town.Template :: BasePart
	for _, add in town.Adds do
		local clone = template:Clone()
		clone.Name = add.Name
		clone.CFrame = add.CFrame
		clone.Parent = template.Parent
	end
	for _, entry in town.Zones do
		local ok, reason, stats = HubDress.DressZone(entry.Zone, entry.Source)
		if ok and stats then
			dressed[entry.Name] = true
			report[entry.Name] = stats
		else
			report[entry.Name] = tostring(reason)
			warn("[HubDress] " .. entry.Name .. " stays as it is: " .. tostring(reason))
		end
	end
	remember(town, map, layout)
	layoutApplied = true
	map:SetAttribute(layout.AppliedAttribute, true)
	report.Layout = {
		applied = true,
		moved = #town.Steps,
		parts = parts,
		added = #town.Adds,
		dropped = #town.Drops,
	}
	return nil
end
```
Verify: Edit dry run, HubDress.CheckLayout on the saved map through a clone-require. Expect today's rows: 0 problems on the map side. Planted controls, each must be caught: a Moves row with Attributes = { ["Bad Name"] = 1 }, a Zones list with "Plaza" twice, and a Drop of "Plaza".

#2 [MEDIUM]: C121's town live run passes by chance; apply the Game Master's decision with three amendments
Location: ServerStorage.VoxelTest.WorldHarness:23-26 (header), 126-128 (constants), 1162-1290 (wHubBots)   (mirror: T-Interactive/games/voxelwars/src-mirror/ServerStorage/VoxelTest/WorldHarness.luau:126)
Expected: a deterministic C121 the cycle can gate on. Game Master's rule: start both bots inside (waypoints 17 and 25), require each to cross a door at least once, 0 stuck, entering a room reported but not required.
Actual: the bots start at door waypoints 16/24, where the inside walk is offered 1 time in 4. Phase 2 failed with 1 of 2. If the rule is applied as stated, three gaps remain:
- (a) The loop breaks as soon as every bot has crossed a door. Starting inside, that is the first walk, about 3 s, so "0 stuck" would cover two walks instead of slice 5's 120 s.
- (b) placeBots' result is reported (row.placed) but never required. An unplaced bot puts the run back on chance.
- (c) The walkthrough step 11 passes at = {"Waypoint_16","Waypoint_24"}, which would override the new default.
Impact: no player impact. As written, C121 cannot be relied on as a gate, and with the rule alone it would pass on almost no evidence.
Fix: luau-scripter — replace the header lines, the three constants and wHubBots as below. Game Master: in architecture-town.md section 7 (C121 row) and walkthrough step 11, change the start waypoints to 17 and 25 (or drop `at`) and the criterion to "each bot crosses a door, 0 stuck".
Current code:
```lua
	expected = MapPrint.Expected in Edit), C118 aims at TOWN_PART_AIM with the town's source, C121 wants every intended
	walk open and a live run from the door waypoints until each bot has been into a room and out; with it false every
	check reads as before.
```
```lua
local TOWN_LIVE_SECONDS = 240 -- C121's live run, at most: it ends once every bot has been into a room and out
local TOWN_LIVE_AT = { "Waypoint_16", "Waypoint_24" } -- the Shop's and the Locker's door waypoints
local TOWN_BOT_LIFT = 3 -- studs over a waypoint a placed bot starts, to land on the floor
```
```lua
	if town then
		row.placed = placeBots(m, if type(args.at) == "table" then args.at else TOWN_LIVE_AT)
	end
	task.spawn(function()
		local started = os.clock()
		local last: { [any]: Vector3 } = {}
		local walked, most = 0, 0
		local volumes = if town then roomVolumes(m) else {}
		local trips: { [any]: { inside: boolean, entered: boolean, left: boolean } } = {}
```
Replacement code (header lines, constants, and the complete handler):
```lua
	expected = MapPrint.Expected in Edit), C118 aims at TOWN_PART_AIM with the town's source, C121 wants every intended
	walk open and a live run from inside two rooms in which every bot crosses a door and none sticks; with it false
	every check reads as before.
```
```lua
local TOWN_LIVE_SECONDS = 240 -- C121's live run, at most
local TOWN_LIVE_MIN_SECONDS = 120 -- and at least (slice 5's whole run), so its 0 stuck covers more than the walks out
-- Inside the Shop and the Locker: each one's only open walk is out through its door (C121Server proves 16-17 and 24-25
-- open), so every bot crosses a door on its first walk instead of 1 time in 4 from a door waypoint.
local TOWN_LIVE_AT = { "Waypoint_17", "Waypoint_25" }
local TOWN_BOT_LIFT = 3 -- studs over a waypoint a placed bot starts, to land on the floor
```
```lua
handlers.wHubBots = function(args)
	local m = map()
	local town = m ~= nil and townOn(m)
	local seconds = tonumber(args.seconds) or (if town then TOWN_LIVE_SECONDS else LIVE_SECONDS)
	local count = math.clamp(math.floor(tonumber(args.count) or LIVE_BOTS), 1, LIVE_BOTS_MAX)
	local row: { [string]: any } = { id = "C121Bots", done = false, fails = {}, seconds = seconds }
	evidence.C121Bots = row
	if not m then
		table.insert(row.fails, "no map")
		row.done = true
		return row
	end
	HubBrain._Stats(true)
	BotService.SetHubBotsOverride(count)
	if town then
		-- Stood inside a room, a bot's only open walk is out through its door: the crossing is not left to chance, so
		-- a bot that could not be stood there fails the run.
		local placed = placeBots(m, if type(args.at) == "table" then args.at else TOWN_LIVE_AT)
		row.placed = placed
		if #placed < count then
			table.insert(
				row.fails,
				string.format("%d of %d bots stood on their start waypoints", #placed, count)
			)
		end
	end
	task.spawn(function()
		local started = os.clock()
		local last: { [any]: Vector3 } = {}
		local walked, most = 0, 0
		local volumes = if town then roomVolumes(m) else {}
		-- Per bot: in a room at the last sample, its door crossings either way, and how many of them were walks in.
		local trips: { [any]: { inside: boolean, crossed: number, entered: number } } = {}
		while os.clock() - started < seconds do
			local bots = BotService.HubBots()
			most = math.max(most, #bots)
			local done = 0
			for _, bot in bots do
				local character = (bot :: any).Character
				local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
				if root and root:IsA("BasePart") then
					local before = last[bot]
					if before then
						walked += Vector3.new(
							root.Position.X - before.X,
							0,
							root.Position.Z - before.Z
						).Magnitude
					end
					last[bot] = root.Position
					if town then
						local inRoom = inAny(volumes, root.Position)
						local trip = trips[bot]
						if not trip then
							trip = { inside = inRoom, crossed = 0, entered = 0 }
							trips[bot] = trip
						elseif inRoom ~= trip.inside then
							trip.inside = inRoom
							trip.crossed += 1
							if inRoom then
								trip.entered += 1
							end
						end
						if trip.crossed > 0 then
							done += 1
						end
					end
				end
			end
			-- Every bot has crossed a door, and the run has gone on long enough for 0 stuck to mean something.
			if town and done >= count and os.clock() - started >= TOWN_LIVE_MIN_SECONDS then
				break
			end
			task.wait(LIVE_SAMPLE_SECONDS)
		end
		if town then
			local crossed, entered = 0, 0
			for _, trip in trips do
				if trip.crossed > 0 then
					crossed += 1
				end
				entered += trip.entered
			end
			row.doorCrossers = crossed
			row.roomEntries = entered -- reported, not required (the Game Master's C121 rule, 2026-11-06)
			row.ranSeconds = math.floor(os.clock() - started)
			if crossed < count then
				table.insert(row.fails, string.format("%d of %d bots crossed a door", crossed, count))
			end
		end
		local counts, log = HubBrain._Stats(false)
		BotService.SetHubBotsOverride(nil)
		local solids = solidsOf(m)
		local notMap: { string } = {}
		for _, entry in log do
			local to = entry.To
			if to and typeof(entry.From) == "Vector3" then
				local hit = sampledBlocker(
					entry.From,
					to.Position,
					to.Position.Y - WALKS.FloorBelow,
					solids
				)
				if entry.Kind == "walk" and hit then
					table.insert(
						row.fails,
						"a walk to "
							.. to.Name
							.. " from "
							.. tostring(entry.From)
							.. " clips "
							.. hit:GetFullName()
					)
				elseif entry.Kind == "stuck" then
					if hit then
						table.insert(
							row.fails,
							"stuck on the map: toward " .. to.Name .. " at " .. hit:GetFullName()
						)
					else
						table.insert(notMap, to.Name)
					end
				end
			end
		end
		if (counts.walk or 0) == 0 then
			table.insert(row.fails, "no walk started")
		end
		if town and (counts.stuck or 0) > 0 then
			table.insert(row.fails, counts.stuck .. " stuck in the town, which wants none")
		end
		if most < count then
			table.insert(row.fails, string.format("only %d of %d hub bots came", most, count))
		end
		row.counts = counts
		row.logged = #log
		row.bots = most
		row.walked = math.floor(walked)
		row.stuckNotMap = notMap
		row.left = #BotService.HubBots()
		row.done = true
	end)
	return { ok = true, seconds = seconds, bots = count }
end
```
Verify: a play session with the town on, running H("wHubBots") twice. Expect each time: placed = {Waypoint_17, Waypoint_25}, doorCrossers 2, ranSeconds 120 or more, stuck 0, C121 PASS. Control: at = {"Waypoint_16","Waypoint_24"} may still fail by chance, and that is expected.

#3 [LOW]: ModeStatues reads the label reach once, and never again when TownLayout arrives
Location: StarterPlayer.StarterPlayerScripts.Controllers.ModeStatues:474-494 (Init); labelReach at 236-248   (mirror: .../Controllers/ModeStatues.luau:474)
Expected: like HubLighting (re-applies on the attribute, :428-434) and InteriorFade (waits for it, :315-323), the labels follow TownLayout whenever it lands.   Actual: gui.MaxDistance = labelReach() only in makeLabel. HubDress dresses the Plaza (statues arrive) before it sets the attribute, so a client connected during HubDress.Run would keep 70.
Impact: only if a client connects before Run finishes (normally impossible: Run runs in Main's first resumption). The cost is labels showing beyond 55.
Fix: luau-scripter — replace Init with the block below.
Current code:
```lua
	map = found
	found.DescendantAdded:Connect(onAdded)
	found.DescendantRemoving:Connect(onRemoving)
	for _, d in found:GetDescendants() do
		onAdded(d)
	end
end
```
Replacement code:
```lua
	map = found
	found.DescendantAdded:Connect(onAdded)
	found.DescendantRemoving:Connect(onRemoving)
	-- HubDress sets the town's attribute after it has dressed the Plaza, so a label made in between took slice 5's reach.
	local layout = WORLD.Layout
	if layout then
		found:GetAttributeChangedSignal(layout.AppliedAttribute):Connect(function()
			local reach = labelReach()
			for _, statue in statues do
				local gui = statue.Label
				if gui then
					gui.MaxDistance = reach
				end
			end
		end)
	end
	for _, d in found:GetDescendants() do
		onAdded(d)
	end
end
```

#4 [LOW]: Layout.ShadowLights is a dead row; C43 hard-codes its values
Location: ServerStorage.VoxelTest.MetaHarness:179-182; ReplicatedStorage.Shared.MetaConfig (Layout.ShadowLights)   (mirror: .../ServerStorage/VoxelTest/MetaHarness.luau:179)
Expected: C43 (d) reads Layout.ShadowLights (architecture section 7).   Actual: nothing in the place reads ShadowLights (repo grep). MetaHarness duplicates "Chandelier" and 2, so a designer changing the row would not move the check.
Fix: luau-scripter — replace the two constants (MetaHarness's META local is defined at :72).
Current code:
```lua
-- C43 (d): beside the Plaza's lamps, a light under a part named Chandelier* in a building zone may cast shadows, at
-- most this many per building.
local TOWN_SHADOW_PREFIX = "Chandelier"
local TOWN_SHADOWS_PER_BUILDING = 2
```
Replacement code:
```lua
-- C43 (d): beside the Plaza's lamps, a light under a part named Layout.ShadowLights.Prefix in a building zone may cast
-- shadows, at most Layout.ShadowLights.PerBuilding per building. With no Layout (Polish off) the town branch never runs.
local TOWN_WORLD = META.Hub.World :: { [string]: any }?
local TOWN_SHADOW_ROW: { [string]: any } = if TOWN_WORLD and TOWN_WORLD.Layout
	then TOWN_WORLD.Layout.ShadowLights
	else {}
local TOWN_SHADOW_PREFIX: string = TOWN_SHADOW_ROW.Prefix or ""
local TOWN_SHADOWS_PER_BUILDING: number = TOWN_SHADOW_ROW.PerBuilding or 0
```

#5 [LOW]: HubDress.Expected and its expected/remember bookkeeping have no caller
Location: ServerScriptService.Server.Services.HubDress:35-36, 59-66, 97, 574-595, 629, 740-744   (mirror: .../Services/HubDress.luau:741)
Expected: no dead code in a server module.   Actual: nothing calls HubDress.Expected (repo grep). The scripter deliberately built C115 on MapPrint.Expected (correction 15), so the API and the remember() pass are unused.
Fix: luau-scripter — after #1, delete:
- `export type Placement = {...}` with its comment (:59-66);
- `local expected: { [string]: Placement } = {}` (:97);
- `local function remember(...) ... end` (:574-595);
- the line `	remember(town, map, layout)` (:629, also in #1's runTown);
- `function HubDress.Expected(...) ... end` with its comment (:740-744);
- and change the header's "LayoutApplied(), Expected(path), CheckLayout(map, root?, layout)" to "LayoutApplied(), CheckLayout(map, root?, layout)".

#6 [LOW]: The architecture's chest-on-plinth check (C115-Layout) is not implemented
Location: ServerStorage.VoxelTest.WorldHarness:299-301 (contractFails, after the uncovered loop)   (mirror: .../ServerStorage/VoxelTest/WorldHarness.luau:300)
Expected: "C115-Layout checks each body on its plinth (bottom 205.0 ± 0.05, centred ± 0.1)" (Risk Areas). It is an oracle independent of both HubDress's and MapPrint.Expected's identical Yaw arithmetic.   Actual: no such check.
- My Edit read: both CrateDisplay pivots equal their bounding-box centres, (54,208.981,60) and (62,209.988,60), with bottoms 205.000.
- Plinth_Wood and Plinth_Gem tops are 205.000 at (86,73) and (86,85).
- So the rows are right today.
Fix: luau-scripter — add the constants after :154 and the block after the uncovered loop.
Current code:
```lua
	for _, path in if expected then expected.uncovered else {} do
		table.insert(fails, "kept in a Layout zone and moved by no row: " .. path)
	end
```
Replacement code:
```lua
	for _, path in if expected then expected.uncovered else {} do
		table.insert(fails, "kept in a Layout zone and moved by no row: " .. path)
	end
	if town then
		-- The two chests on their plinths, from the live map alone (architecture-town.md, Risk Areas): no Layout
		-- arithmetic, so a wrong Yaw or Offset shows here even when HubDress and MapPrint.Expected agree on it.
		for _, pairRow in TOWN_PLINTHS do
			local display, plinth = find(m, pairRow.Display), find(m, pairRow.Plinth)
			if not display or not display:IsA("Model") or not plinth or not plinth:IsA("BasePart") then
				table.insert(fails, "no " .. pairRow.Display .. " or " .. pairRow.Plinth)
			else
				local box, size = display:GetBoundingBox()
				local rise = (box.Position.Y - size.Y / 2) - (plinth.Position.Y + plinth.Size.Y / 2)
				local off = Vector3.new(box.Position.X - plinth.Position.X, 0, box.Position.Z - plinth.Position.Z).Magnitude
				if math.abs(rise) > TOWN_PLINTH_RISE_SLACK or off > TOWN_PLINTH_CENTRE_SLACK then
					table.insert(
						fails,
						string.format("%s stands %.2f over its plinth and %.2f off its centre", pairRow.Display, rise, off)
					)
				end
			end
		end
	end
```
```lua
-- C115 in the town: each chest's box on its plinth's top and centre (architecture-town.md, Risk Areas).
local TOWN_PLINTHS = {
	{ Display = "CrateStage.CrateDisplay_Wood", Plinth = "CrateStage.Building.Interior.Plinth_Wood" },
	{ Display = "CrateStage.CrateDisplay_Gem", Plinth = "CrateStage.Building.Interior.Plinth_Gem" },
}
local TOWN_PLINTH_RISE_SLACK = 0.05
local TOWN_PLINTH_CENTRE_SLACK = 0.1
```

#7 [LOW]: TrainingProbe's portal stand lands on the Dais_StepB/StepA edge (scripter phase 2 #2)
Location: StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe:713   (mirror: .../Controllers/TrainingProbe.luau:713)
Expected: open, flat floor (architecture section 7 "all on open floor").   Actual: (0, -60) is the edge between StepB (top 202.5) and StepA (top 202.0). It is still 6 studs from a 10-stud prompt. Only TrainingProbe's own play run could show a problem.
Fix: luau-scripter, only if TrainingProbe's portal step fails when frames return (otherwise leave it). Add `local PORTAL_TOWN_STAND = 9 -- the town's portal: on the paving in front of the dais steps (z -57), 9 studs inside the prompt's 10` after :82. Change :713 to `local at = anchor.Position + flat * (if town and anchor.Parent and anchor.Parent.Name == "ArenaPortal" then PORTAL_TOWN_STAND else STATION_STAND)`.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74 (untouched this round). PassService:225/294 is a server-side PromptGamePassPurchaseFinished that re-checks ownership, not a client grant. No purchase code is in the change set.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74 (script_grep "ProcessReceipt =").
- PolicyService: gated at ServerScriptService.Server.Services.PolicyGate:31-52 and fails closed (pcall error → paidRandom false, :44). Unchanged; the town adds no paid random item or trading.
- Free text between players: none. No TextBox in the place (search_game_tree found only a Studio plugin's own TextBox; script_grep "TextBox" 0 hits), and no text path was added.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed (scan of every added line: 0 RemoteEvent, FireServer, OnServerEvent or Net.Get).
  - Workspace.Map.TownLayout has one writer, HubDress:631 (script_grep). Its server readers (LobbyService:200, TrainingService:304, HubWalks:206) read the server's own copy.
  - InteriorFade and MatchCamera write only this client's LocalTransparencyModifier and zoom limits.
  - WorldProbeTown is a player attribute written only by the server-side WorldHarness.

VERIFIED CORRECT:
- Security:
  - The Studio checks cannot run live. WorldHarness, MetaHarness, TrainingHarness and MapPrint sit in ServerStorage.VoxelTest, required only under Config.IsStudio (Main:171-190). WorldProbe is required only under Config.IsStudio (HubWorldFx:445) and asserts it (WorldProbe:1442). TrainingProbe likewise (TrainingPanel:571, assert :2896).
  - SetHubBotsOverride asserts IsStudio (BotService:529), and so does HubWalks._ForceOpen (:319).
  - MapTown holds 0 tags, prompts, scripts, seats or spawns (Edit read), and the town path's refusal() re-checks that at boot.
- Data: no DataStore, profile or schema change (StatsService SCHEMA_VERSION 3 untouched; S0-S3 clean); no new store calls.
- Atomicity as it stands:
  - Run and runTown are synchronous: no yield between check and apply.
  - checkTown makes no writes and completes before the first Destroy (:604-609).
  - Its predicted boxes equal the applied ones: Part rows set Size then exact CFrame; Model rows PivotTo(pivot+offset); Yaw rows use the same turnedPivot as boxesAfter; Folder rows add the offset to each part and to each pivot-only Model.
  - So the post-check DressZone cannot refuse except at a float boundary of the Floors thresholds.
  - Gaps are in #1 only.
- Layout.Enabled false parity:
  - dressFromDress (:643-699) is bffcde4a's Run body verbatim.
  - floorsOf/plan with nil gone/boxes compute the old extents(d) exactly.
  - report.Layout is written only when Enabled.
  - Every reader takes its old row without the attribute: HubWalks reach nil; HubWorldFx fogAwake true; HubLighting/ModeStatues/LobbyService/TrainingService/TrainingProbe/MatchCamera indoor never set.
  - SunnyDay sets exactly AutumnDusk's key set (incl. the 6 skybox and 4 celestial Sky keys), so the HubLighting snapshot is unchanged.
- Polish off:
  - HubDress is required only under Theme.Polish (Main:141); InteriorFade only under Polish (ClientMain:112-121).
  - HubWalks is reached only via Brains.Hub when WALKS exists (Hub.lua:29-32).
  - LobbyService guards HUB.World nil (:198); TrainingService is required only under Polish (Main:164).
  - All new MetaConfig rows sit inside `if Theme.Polish.Enabled`.
- Memory and lifecycle:
  - InteriorFade connects once (started guard, :284-297).
  - wanted/shown are cleared on reset and fade-out (:182-190, :256-262); a streamed-out part leaves shown (:254-255); rooms are re-read on any BasePart add/remove in a building zone.
  - No per-frame allocation: the idle frame is two GetAttribute calls and next(); choose every 0.1 s reuses its tables.
  - Exit paths:
    - leaving the volume → SetIndoor(false) and a fade to 0 in 0.25 s;
    - Mode set (match, queue, Training) → instant reset, both by signal (:291-295) and in step (:267-271);
    - death/respawn → root outside or nil → out;
    - chest cutscene → holds, camera away;
    - streaming → stale re-read.
  - It touches only BaseParts under Map.<six zones>.Building.Walls/Ceiling/Upper: MapTown art, never a character or a kept part. DevCameraOcclusionMode is Zoom, so no Invisicam fights it; the only other LTM writers are ViewModel/BowRig on viewmodel parts.
  - MatchCamera.SetIndoor bumps zoomToken so a pending push cannot restore the hub limits inside (:267). Leaving runs backToHub with the outside zoom; the Mode handler clears indoor (:337); readHubZoom is skipped indoors (:358). Either order of the two Mode handlers ends in First with hub limits.
  - WorldHarness stopWalk disconnects every C122 listener and ends the Hall sampler.
- Cross-system:
  - HubDress.Run (Main:145) runs before LobbyService.Init (:151) and every map-reading Init (Class, Crate, Leaderboard, Training). No server or client module caches a map position at module scope (grep of top-level locals).
  - Pivot readers stay right:
    - ChestCutscene clones Assets.Models.Chest_* and Assets.Vault, never the map's CrateDisplays;
    - AudioWorld tags Coals by name+parent and reads its Position;
    - LeaderboardService placeStatue reads slot.Position live, and StatueSlot sits inside each moved Board_*;
    - Interact dummyPop reads the Dummy pivot live.
  - The moved groups (CrateDisplay_*, Board_*, Bays, Dummy_*) hold no nested Model (Edit), so PivotTo's nested-pivot behaviour never matters.
  - Every tagged kept item has a row: HubNpcSpot 3, ClassPedestal 8, LeaderboardStatueSlot 3, LeaderboardBoard 3, CrateDisplay 2, TrainingDummy 4, CameraPoint 16.
  - The 15 HubStation anchors' Station attributes match C122's visit keys.
  - TOWN_WALKS (91 pairs) matches architecture section 3 row by row. The longest intended walk is 80 (32-53), under MaxWalk 90. NearestClear/ClearFrom still test geometry for any long resync walk.
- Conventions:
  - --!strict is line 1 of all 18 scripts, and each ends in its return (ClientMain in `end`).
  - No wait/spawn/delay in added lines.
  - Every game tunable is a MetaConfig/Config row (InteriorFade.*, Layout.*, HubWalks.MaxWalk, IndoorMaxZoom, TownMaxDistance, GroundFog.FromClockTime, SunnyDay); harness and probe literals are named constants.
  - The literal "TownLayout" in the five check files is accepted as an independent oracle (a rename would fail C34 loudly).
- Not confirmed (static read; for roblox-playtester / computer-player / Gate L):
  - InteriorFade in practice: Upper LTM ≥0.95 inside, CameraMaxZoomDistance ≤12, Upper back to 0 within 1 s, walls between camera and head at 0.8. Walkthrough steps 2-3 and C122Client.
  - Camera outdoors along a facade. ShopStall.Building's Walls, Ceiling, Upper and Facade are CanCollide false and Collision is CanQuery false (Edit read), so the engine's Popper never pulls the camera in front of a building. Standing off the door line along a facade with zoom over 3, the camera can sit inside the building and show the front wall's inner face instead of the character. Step: stand at (54, 204.5, -40) facing -X with zoom 15 and screen_capture. Owner if real: architect/world-builder (Gate L), not a code fix.
  - The HubWalks rebuild (14.5 ms measured) is a one-frame server hitch on each statue swap and the gate build; acceptable, watch it at Gate L.
  - C122Client has no control proving its sampler fails without a fade. Its "entered" comes from InteriorFade.Debug().inside, so a room InteriorFade never recognises fails as "never entered", which is correct.
  - After #2, C121's 0-stuck can still trip if the two bots meet head-on in an aisle; row.stuckNotMap names it.

WAITING ON AIDEN:
- None. The architecture's Gate L and Gate S (studio_ui) stand as already filed. The facade-camera observation under Not confirmed belongs to Gate L's walk.

FIX ORDER: #1 and #2 are independent; apply both. Then #5 (it deletes the remember() line that #1's runTown keeps), then #3, #4, #6. #7 only if TrainingProbe's portal step fails. After #2, the Game Master updates architecture-town.md section 7 C121 and walkthrough step 11.

VERDICT: NEEDS FIXES
