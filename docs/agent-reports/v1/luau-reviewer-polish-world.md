=== REVIEW REPORT ===
Cycle: VoxelWars polish round, slice 5 (world), step 6 (review of step 4's code)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-world.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md (step 4); contract T-Interactive/games/voxelwars/ui/CONTRACT-polish.md "Slice 5: world"; scripter's account reports/v1/luau-scripter-polish-world.md (read whole, checked as a claim)
Task: Review slice 5's dusk lighting (HubLighting), hub dressing (HubDress), effects (HubWorldFx) and their Studio-only tests, mirror 8e239070..19e15dfb, for correctness, live-path safety, leaks and dead or wrong logic.
Scope: MEDIUM — 6 new scripts read in full (2,313 lines: HubDress 294, HubLighting 471, HubWorldFx 488, WorldProbe 494, MapPrint 137, WorldHarness 429), plus Main (187), LobbyService (450), HubFx (214) and AudioWorld (485) in full; the changed hunks of MetaConfig, ClientMain, MetaHarness and AudioProbe with their context; 17 integration points checked; out of scope: world-builder's MapV2 (not built yet), how dusk looks (Aiden's Gate B), UIKit/T34 (untouched).
Completeness: GAP: MetaConfig (1,751 lines), MetaHarness (4,085), AudioProbe (1,618) and ClientMain (155) were read in every changed hunk plus context (MetaConfig 120-254 and 1529-1751; MetaHarness 60-75, 1041-1096, 2055-2129 and the 4068-4075 hunk; AudioProbe 1-72, 1036-1085, 1180-1211, 1440-1519 and every diff hunk; ClientMain 40-84), not end to end, because the code outside those hunks is unchanged since earlier slices' reviews. Every new script read to its last line, line counts match `wc -l`. Studio spot-checked against the mirror: HubDress 215-233, HubLighting 376-404, AudioProbe 1485-1491, MetaHarness 2087-2103, MetaConfig FromClockTime, all identical.
Play session: none (get_studio_state: Edit only). Read-only calls only; nothing started, stopped or edited.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (2026-11-05T21:44:43Z, 117 scripts; remote-audit, exploit-lint, content-lint, schema-guard v3, selene, stylua all 0)
- remote-audit blind spot (buglist #21, handlers:0) — judged by reading, not from the gate: no added line in `git diff 8e239070 19e15dfb -- src-mirror` contains OnServerEvent, OnServerInvoke, FireServer, InvokeServer, FireClient, Net.Get, MarketplaceService, DataStore, TextBox or loadstring. WorldHarness's commands go through the existing server-only BindableFunction ServerStorage.VoxelTest.HarnessCall (BotHarness.luau:1378, BotHarness.Extend); WorldProbe answers through a client-side BindableFunction under its own ModuleScript (WorldProbe.luau:486-491). No new remote, no new handler. Nothing to judge for R1-R3.

ISSUES: 9 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 8)

#1 [MEDIUM]: fireCap can pass without testing the cap
Location: StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe:1485-1490 and 1507-1509   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/AudioProbe.luau:1488)
Expected: T35 moves C110's cap proof into the probe. With the generator-row proof gone, `fireCap` is the only mark that proves the cap binds, and its own comment says it stands "among more braziers than the cap allows".   Actual: `Cap = true` checks only `sounding == Limits.PlacedLoops`. If PlacedLoops or fewer sources are in reach, every one of them sounds and the mark passes, but the cap never binds. The scripter's run had 7 in reach, so this run proved the cap. The next run won't be on that layout: world-builder's real MapV2 replaces the 6-brazier test zone. With 5 braziers plus the portal near the chosen camera spot, the mark passes and proves nothing.
Impact: the regression can report C110 PASS, with the cap claimed and never tested, on the first run with the real plaza.
Fix: luau-scripter — count the loop sources in reach and fail a Cap mark that has PlacedLoops or fewer. If the real plaza cannot put more than PlacedLoops sources in reach from any spot, the mark then fails by design, and the Game Master picks another proof (for example Studio-only tagged Attachments near the listener, which go through AudioWorld's real tag path).
Current code (1485-1490):
```lua
		if sounding > AUDIO.Limits.PlacedLoops then
			table.insert(fails, tostring(a) .. ": " .. sounding .. " placed loops at once")
		end
		if want and want.Cap and sounding ~= AUDIO.Limits.PlacedLoops then
			table.insert(fails, tostring(a) .. ": " .. sounding .. " placed loops, wants the cap")
		end
```
Replacement code (paste as-is over 1485-1490):
```lua
		if sounding > AUDIO.Limits.PlacedLoops then
			table.insert(fails, tostring(a) .. ": " .. sounding .. " placed loops at once")
		end
		local reach = loopSourcesInReach()
		if want and want.Cap then
			-- "Exactly the cap" proves the cap only when more sources than it are in reach; with fewer, every source
			-- would sound anyway.
			if reach <= AUDIO.Limits.PlacedLoops then
				table.insert(
					fails,
					tostring(a)
						.. ": "
						.. reach
						.. " loop sources in reach, the cap needs more than "
						.. AUDIO.Limits.PlacedLoops
				)
			end
			if sounding ~= AUDIO.Limits.PlacedLoops then
				table.insert(fails, tostring(a) .. ": " .. sounding .. " placed loops, wants the cap")
			end
		end
```
Current code (1507-1509):
```lua
		local kind = if want and want.Control then "control" else "c110"
		marks[kind .. tostring(a)] = { fails = fails, have = have, sounding = sounding }
		out = marks[kind .. tostring(a)]
```
Replacement code:
```lua
		local kind = if want and want.Control then "control" else "c110"
		marks[kind .. tostring(a)] = { fails = fails, have = have, sounding = sounding, reach = reach }
		out = marks[kind .. tostring(a)]
```
New helper, insert directly after `evalLog`'s closing `end` (after line 1207, before `local function run(`):
```lua
-- The sources AudioWorld could give a placed loop from here: every tagged fire and the portal face inside its row's
-- RollMax. Counted apart from AudioWorld, the way it finds them. A hub-only measure: generator pads are not counted.
local function loopSourcesInReach(): number
	local fireRow, portalRow = "AmbFire", "AmbPortal"
	local listener = AudioMix.Listener()
	local count = 0
	local function consider(source: Instance, rowName: string)
		local row = AudioMix.Row(rowName) :: any
		local position: Vector3? = if source:IsA("Attachment")
			then source.WorldPosition
			elseif source:IsA("BasePart") then source.Position
			elseif source:IsA("Model") then source:GetPivot().Position
			else nil
		if position and (position - listener).Magnitude <= (row.RollMax or math.huge) then
			count += 1
		end
	end
	for _, source in CollectionService:GetTagged(WORLD.FireTag) do
		consider(source, fireRow)
	end
	local map = workspace:FindFirstChild(WORLD.MapName)
	for _, d in if map then map:GetDescendants() else {} do
		if d.Name == WORLD.PortalFace and d:IsA("BasePart") then
			consider(d, portalRow)
		end
	end
	return count
end
```

#2 [LOW]: C43's "dressed Plaza" rule false-fails an old lamp world-builder keeps
Location: ServerStorage.VoxelTest.MetaHarness:70-72 and 2087-2102   (mirror: ServerStorage/VoxelTest/MetaHarness.luau:2100)
Expected: C43 (d) flags a wrong shadow setting.   Actual: with the Plaza dressed, every light must be shadowless. The override is redundant for every kit light, because no kit pane name (Building_Timber_A_Pane, Lantern_Post_A_Pane, Lantern_Hanging_A_Pane, Brazier_A_Coals) contains "Lamp", so the old rule already demands Shadows false from them. The control (a kit lantern set to Shadows true) fails under both rules. The only case where the override changes the result is wrong: the scripter's report tells world-builder to put `Keep = true` on old pieces worth keeping, and a kept PlazaLamp_N_Lantern (Shadows true, as saved) would then fail C43.
Impact: a false C43 failure in the regression the first time world-builder keeps an old lamp.
Fix: luau-scripter — go back to the old (d) rule and remove the now-unused HubDress require.
Current code (70-72):
```lua
local HubDress: any = if Theme.Polish.Enabled
	then require(Services:WaitForChild("HubDress"))
	else nil
```
Replacement code: delete those three lines.
Current code (2087-2102):
```lua
	-- (d) Only the Plaza lamp posts cast point-light shadows. With the polish switch on, a Plaza that HubDress dressed
	-- has no old lamp left, so there no light may cast one.
	local shadowed, plain = 0, 0
	local map = workspace:FindFirstChild("Map")
	local plaza = map and map:FindFirstChild("Plaza")
	local plazaDressed = HubDress ~= nil and HubDress.Dressed("Plaza")
	for _, light in if map then map:GetDescendants() else {} do
		if light:IsA("PointLight") then
			local parent = light.Parent
			local isLamp = plaza ~= nil
				and light:IsDescendantOf(plaza)
				and parent ~= nil
				and string.find(parent.Name, "Lamp", 1, true) ~= nil
			if plazaDressed then
				isLamp = false
			end
```
Replacement code (the loop continues unchanged with `if light.Shadows then`):
```lua
	-- (d) Only the Plaza lamp posts cast point-light shadows. This holds for a Plaza HubDress dressed too: no kit
	-- pane's name holds "Lamp", so every kit Glow light must stay shadowless, and an old lamp world-builder kept with
	-- Keep = true still casts its shadow as saved.
	local shadowed, plain = 0, 0
	local map = workspace:FindFirstChild("Map")
	local plaza = map and map:FindFirstChild("Plaza")
	for _, light in if map then map:GetDescendants() else {} do
		if light:IsA("PointLight") then
			local parent = light.Parent
			local isLamp = plaza ~= nil
				and light:IsDescendantOf(plaza)
				and parent ~= nil
				and string.find(parent.Name, "Lamp", 1, true) ~= nil
```

#3 [LOW]: The cutscene clears the plaza's fog and fireflies, so the hub has changed when the camera cuts back
Location: StarterPlayer.StarterPlayerScripts.Controllers.HubWorldFx:242-257   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/HubWorldFx.luau:249)
Expected: the cut back from the Vault returns to the same hub, which is the scripter's own reason for leaving the Glow lights on during the cutscene. The contract asks only for effects "off" in the cutscene, and WorldProbe's "off" mark counts Enabled.   Actual: going inactive for any reason calls `setOn(source, false, true)`, which Clear()s every emitter. The ground fog lives 10-14 s at Rate 0.5, so after every chest opening the plaza comes back with no fog, and the fog takes about one lifetime (~12 s) to fill in again. Fireflies (5-8 s) do the same.
Impact: a visible fog pop after every cutscene (feel, Aiden's look gate). Matches and Training are unaffected, and clearing is right for them.
Fix: luau-scripter — clear only when a Mode is set. For the cutscene, stop emitting and let the particles that are alive finish their lifetimes.
Current code:
```lua
local function evaluate()
	local wasActive = active
	active = hubActive()
	lowEnd = readLowEnd()
	if not active then
		if wasActive or dirty then
			for _, source in sources do
				setOn(source, false, true)
			end
			for _, banner in banners do
				restoreBanner(banner)
			end
		end
		expectedLive = 0
		return
	end
```
Replacement code (the rest of evaluate is unchanged):
```lua
local function evaluate()
	local wasActive = active
	active = hubActive()
	lowEnd = readLowEnd()
	if not active then
		if wasActive or dirty then
			-- A match or Training clears what is alive. The cutscene only stops new particles: it lasts a few seconds,
			-- far away at the Vault, and the fog is still standing when the camera cuts back, as the Glow lights are.
			local clear = player:GetAttribute(MODE_ATTRIBUTE) ~= nil
			for _, source in sources do
				setOn(source, false, clear)
			end
			for _, banner in banners do
				restoreBanner(banner)
			end
		end
		expectedLive = 0
		return
	end
```
(A Mode set during the cutscene marks dirty through the Mode signal, so that path still clears. `_SetPaused` clears on its own.)

#4 [LOW]: After a 10 s timeout, HubLighting's snapshot stays stale for the whole session
Location: StarterPlayer.StarterPlayerScripts.Controllers.HubLighting:384-390   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/HubLighting.luau:385)
Expected: the snapshot is the server's applied GoldenHour.   Actual: if LobbyService.Init's applyLighting reaches this client more than ServerWaitSeconds after game.Loaded (a slow Init earlier in Main's boot order), each WaitForChild times out and the snapshot reads the saved values. `targets` are built from that snapshot once. The late server rows then replicate over the client's dusk. HubLighting still thinks it is in AutumnDusk, the cutscene restores the saved values instead of GoldenHour, and the VW_* instances created late are never managed. No fight is possible otherwise: LobbyService is the only server Lighting writer and writes once (LobbyService.luau:294-323; grep finds no other writer).
Impact: wrong hub and cutscene lighting for that session on the slow-boot path only. Cosmetic.
Fix: luau-scripter — wait, with no deadline, for exactly the VW_* instances the server's preset creates. Until they exist, leave the server's lighting alone. Keep ServerWaitSeconds as the threshold for a "came late" warning, and update its MetaConfig comment (line 1596) to say so.
Current code:
```lua
	-- The server applies its preset before anyone can join; its instances arriving means its rows have too.
	local deadline = os.clock() + LIGHT.ServerWaitSeconds
	for _, slot in POST_FX_SLOTS do
		local parent: Instance = if slot == "Clouds" then workspace.Terrain else Lighting
		parent:WaitForChild(NAMES[slot], math.max(0, deadline - os.clock()))
	end
	task.wait()
```
Replacement code:
```lua
	-- The server applies its preset once (LobbyService.Init) and creates its VW_* instances in that same resumption,
	-- so the ones its preset names being here means its rows are too. Until then this client shows the server's
	-- lighting untouched: a snapshot taken earlier would hold the saved values all session, under the late rows.
	local waitedFrom = os.clock()
	local serverFx = ((PRESETS[HUB.LightPreset] or {}) :: { [string]: any }).PostFx or {}
	for _, slot in POST_FX_SLOTS do
		if serverFx[slot] then
			local parent: Instance = if slot == "Clouds" then workspace.Terrain else Lighting
			while not parent:FindFirstChild(NAMES[slot]) do
				parent.ChildAdded:Wait()
			end
		end
	end
	if os.clock() - waitedFrom > LIGHT.ServerWaitSeconds then
		warn("[HubLighting] the server's lighting came late; this client's lighting starts now")
	end
	task.wait()
```

#5 [LOW]: An error inside HubDress.Run stops the server boot before LobbyService.Init
Location: ServerScriptService.Server.Main:141-144   (mirror: ServerScriptService/Server/Main.server.luau:143)
Expected: a dressing failure leaves the hub working.   Actual: Run is called unprotected. HubDress is driven by content that world-builder edits, so an unexpected throw (for example a reparent that fails partway through the move loop, HubDress.luau:227-230) would end Main, and LobbyService, ClassService, Leaderboard, Training and the hub bots would never start. I found no throwing path in today's code: plan() and refusal() only read, and Destroy/Parent do not throw on ordinary instances. This is a backstop for when the switch goes on.
Impact: a dead hub for that server (Studio today; live once Polish ships).
Fix: luau-scripter — wrap the require and Run in a pcall. A throw can only leave decoration half removed, never a kept contract item, so the hub can still bind.
Current code:
```lua
if Theme.Polish.Enabled then
	-- The finished hub zones are dressed before the first read of the map, which is LobbyService.Init's.
	require(Services:WaitForChild("HubDress")).Run()
end
```
Replacement code:
```lua
if Theme.Polish.Enabled then
	-- The finished hub zones are dressed before the first read of the map, which is LobbyService.Init's. A dressing
	-- that throws must not stop the boot: it can leave decoration half gone, never a kept item, so the hub still binds.
	local ok, err = pcall(function()
		require(Services:WaitForChild("HubDress")).Run()
	end)
	if not ok then
		warn("[Main] HubDress failed; the hub binds as it is:", err)
	end
end
```

#6 [LOW]: HubDress lets an empty source, a loose part or a Tool through
Location: ServerScriptService.Server.Services.HubDress:69-76, 180-204, 262-273; ReplicatedStorage.Shared.MetaConfig:1642-1651; ServerStorage.VoxelTest.WorldHarness:305-310   (mirror: ServerScriptService/Server/Services/HubDress.luau:180)
Expected: MapV2 content that changes gameplay is refused, and a zone is never stripped for nothing.   Actual, three gaps:
(a) An empty MapV2.<Zone> is not refused. The plan says "each chunk rebuilds its own zone", so a world chunk that clears its folder and then stops leaves an empty source. HubDress then removes all of the zone's old art and moves in nothing, while a missing source leaves the zone as it is.
(b) An unanchored BasePart passes. Once in Workspace its physics goes to a nearby client, and an exploiting client can move parts it owns onto prompts and walkways. Today's WorldKit is all anchored (checked: Banner_Red_Cloth Anchored true).
(c) A Tool passes, and a Tool lying in Workspace is picked up by touch.
Also, Holders matches ClassName exactly while refusals use IsA, so a part holding a DragDetector (which IsA ClickDetector) is refused in MapV2 but not kept in the old map.
Impact: none with today's content. These are guards for world-builder's next step.
Fix: luau-scripter — apply the four blocks below, and add the two refusal cases to C119. Then add "a Tool or an unanchored part; an empty MapV2.<Zone> is left as it was" to CONTRACT-polish.md line 92.
Current code (HubDress 69-76):
```lua
local function holdsInteraction(inst: Instance): boolean
	for _, child in inst:GetChildren() do
		if DRESS.KeepHolders[child.ClassName] then
			return true
		end
	end
	return false
end
```
Replacement code:
```lua
local function holdsInteraction(inst: Instance): boolean
	for _, child in inst:GetChildren() do
		for className in DRESS.KeepHolders do
			if child:IsA(className) then
				return true
			end
		end
	end
	return false
end
```
Current code (HubDress 180-204):
```lua
local function refusal(source: Instance, staying: { [string]: boolean }): string?
	for _, child in source:GetChildren() do
		if staying[child.Name] then
			return child:GetFullName() .. " has the name of a part the zone keeps"
		end
	end
	for _, d in source:GetDescendants() do
		if #CollectionService:GetTags(d) > 0 then
			return d:GetFullName() .. " has a tag"
		end
		for _, class in DRESS.RefuseClasses do
			if d:IsA(class) then
				return d:GetFullName() .. " is a " .. class
			end
		end
		local attribute = hasKeepAttribute(d)
		if attribute or d:GetAttribute(DRESS.KeepAttribute) ~= nil then
			return d:GetFullName() .. " has the attribute " .. (attribute or DRESS.KeepAttribute)
		end
		if nameKept(d.Name) then
			return d:GetFullName() .. " has a kept name"
		end
	end
	return nil
end
```
Replacement code:
```lua
local function refusal(source: Instance, staying: { [string]: boolean }): string?
	for _, child in source:GetChildren() do
		if staying[child.Name] then
			return child:GetFullName() .. " has the name of a part the zone keeps"
		end
	end
	local descendants = source:GetDescendants()
	for _, d in descendants do
		if #CollectionService:GetTags(d) > 0 then
			return d:GetFullName() .. " has a tag"
		end
		for _, class in DRESS.RefuseClasses do
			if d:IsA(class) then
				return d:GetFullName() .. " is a " .. class
			end
		end
		local attribute = hasKeepAttribute(d)
		if attribute or d:GetAttribute(DRESS.KeepAttribute) ~= nil then
			return d:GetFullName() .. " has the attribute " .. (attribute or DRESS.KeepAttribute)
		end
		if nameKept(d.Name) then
			return d:GetFullName() .. " has a kept name"
		end
	end
	-- After every other check, so a refusal names the worst thing first. A loose part in Workspace goes to a nearby
	-- client's physics, and an exploiting client moves what it owns: onto a prompt, a walkway, another player.
	if DRESS.RefuseUnanchored then
		for _, d in descendants do
			if d:IsA("BasePart") and not d.Anchored then
				return d:GetFullName() .. " is not anchored"
			end
		end
	end
	return nil
end
```
Current code (HubDress 262-273, inside Run):
```lua
		elseif not source then
			report[name] = "no source"
			warn(
				"[HubDress] ServerStorage."
					.. DRESS.Source
					.. "."
					.. name
					.. " is missing; "
					.. name
					.. " stays as it is"
			)
		else
```
Replacement code:
```lua
		elseif not source then
			report[name] = "no source"
			warn(
				"[HubDress] ServerStorage."
					.. DRESS.Source
					.. "."
					.. name
					.. " is missing; "
					.. name
					.. " stays as it is"
			)
		elseif #source:GetChildren() == 0 then
			-- A world chunk that cleared its zone and stopped would otherwise strip the old art and bring nothing.
			report[name] = "empty source"
			warn("[HubDress] ServerStorage." .. DRESS.Source .. "." .. name .. " is empty; " .. name .. " stays as it is")
		else
```
(The empty check lives in Run, not in DressZone, because WorldHarness.wControls dresses copies from empty Folders on purpose.)
Current code (MetaConfig 1642-1651):
```lua
			-- A MapV2 zone holding one of these (or a tag, a keep attribute or a keep name) is refused whole.
			RefuseClasses = {
				"LuaSourceContainer",
				"ProximityPrompt",
				"ClickDetector",
				"SpawnLocation",
				"Seat",
				"VehicleSeat",
			} :: { string },
		},
```
Replacement code:
```lua
			-- A MapV2 zone holding one of these (or a tag, a keep attribute, a keep name or a loose part) is refused whole.
			RefuseClasses = {
				"LuaSourceContainer",
				"ProximityPrompt",
				"ClickDetector", -- a DragDetector is one too
				"SpawnLocation",
				"Seat",
				"VehicleSeat",
				"BackpackItem", -- a Tool lying in Workspace is picked up by touch
			} :: { string },
			RefuseUnanchored = true, -- every MapV2 part must be Anchored
		},
```
Current code (WorldHarness 305-310, the end of `cases`):
```lua
			collision = function(source)
				local part = Instance.new("Part")
				part.Name = COLLIDING_NAME
				part.Parent = source
			end,
		}
```
Replacement code:
```lua
			collision = function(source)
				local part = Instance.new("Part")
				part.Name = COLLIDING_NAME
				part.Parent = source
			end,
			unanchored = function(source)
				local part = Instance.new("Part")
				part.Name = CONTROL_PART
				part.Anchored = false
				part.Parent = source
			end,
			tool = function(source)
				local tool = Instance.new("Tool")
				tool.Name = CONTROL_PART
				tool.Parent = source
			end,
		}
```
(The existing cases keep their reasons. Their unanchored Parts are refused by the tag, class, name or collision check first, because the anchoring pass runs last.)

#7 [LOW]: The fireflies' clock rule is a second copy of dusk's ClockTime (scripter #6)
Location: ReplicatedStorage.Shared.MetaConfig:1719   (mirror: ReplicatedStorage/Shared/MetaConfig.luau:1719)
Expected: retuning dusk keeps the fireflies.   Actual: `FromClockTime = 17` and AutumnDusk `ClockTime = 17` are two literals. In the hub the rule only matters during the 0.6 s tween in, but tuning dusk to 16.9 by eye would turn the fireflies off for good, silently.
Impact: none today. A tuning trap.
Fix: luau-scripter — derive the row from the preset. AutumnDusk is assigned above Meta.Hub.World in the same block: `FromClockTime = (Meta.Hub.LightPresets :: any).AutumnDusk.ClockTime, -- the hub's dusk: retuning it moves both`

#8 [LOW]: BoardScreen misses a button flush with the window edge (scripter #4)
Location: StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe:1064   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/AudioProbe.luau:1064)
Expected: every button is listed at some scroll.   Actual: an exact float comparison, so Row_Victory's Play_0 at the page bottom (747.47 against 747.48) is never listed at viewport 877, and C111 needs a hand-found click.
Fix: luau-scripter — add `local EDGE_SLACK_PX = 0.5 -- a button flush with the board's edge reads a hair past it in float` after line 52, and change line 1064 to `if y >= top - EDGE_SLACK_PX and y + button.AbsoluteSize.Y <= bottom + EDGE_SLACK_PX then`

#9 [LOW]: The backstop keep rules have no control that can fail (scripter #5)
Location: ServerStorage.VoxelTest.WorldHarness:343-353 (wControls, before `holder:Destroy()`)   (mirror: ServerStorage/VoxelTest/WorldHarness.luau:343)
Expected: each keep rule's control fails for the right reason.   Actual: Keep, Attributes, Classes and Holders lose nothing alone in today's 15 undressed zones, because every such item is also tagged or named. C119 says so honestly ("rules whose drop lost nothing here"). My judgement: keep all four rules. They are the only guard for a future untagged prompt holder, SpawnLocation, attribute-only part or world-builder Keep, and a fixture can prove them.
Impact: none on gameplay. Four rules are unproven.
Fix: luau-scripter — insert the fixture below just before `holder:Destroy()` (line 343), and add `backstops = backstops,` to the `evidence.C119Server` table (lines 344-353).
Replacement code (insert before `holder:Destroy()`):
```lua
	-- The backstops keep nothing alone in today's map, so a fixture gives each a control that fails for the right
	-- reason: one part only that rule keeps, and a loose part. Every rule on: only the loose part goes. One rule
	-- dropped: its part goes too, and no other.
	local BACKSTOPS: { [string]: string } = {
		Keep = "FixtureKeep",
		Attributes = "FixtureAttribute",
		Classes = "FixtureClass",
		Holders = "FixtureHolder",
	}
	local LOOSE = "FixtureLoose"
	local function fixture(): Folder
		local zone = Instance.new("Folder")
		zone.Name = "WorldHarnessFixture"
		local function block(name: string, className: string?): BasePart
			local part = Instance.new(className or "Part") :: BasePart
			part.Name = name
			part.Anchored = true
			part.Size = Vector3.one
			part.Parent = zone
			return part
		end
		block(BACKSTOPS.Keep):SetAttribute(DRESS.KeepAttribute, true)
		block(BACKSTOPS.Attributes):SetAttribute(DRESS.KeepAttributes[1], CONTROL_PART)
		block(BACKSTOPS.Classes, "SpawnLocation")
		local prompt = Instance.new("ProximityPrompt")
		prompt.Parent = block(BACKSTOPS.Holders)
		block(LOOSE)
		zone.Parent = holder
		return zone
	end
	local backstops: { [string]: string } = {}
	for _, rule in { "none", "Keep", "Attributes", "Classes", "Holders" } do
		local zone = fixture()
		local ok, reason =
			HubDress.DressZone(zone, Instance.new("Folder"), if rule == "none" then nil else rule)
		if not ok then
			table.insert(fails, "backstop " .. rule .. ": " .. tostring(reason))
		end
		local gone: { string } = {}
		for keeper, name in BACKSTOPS do
			local present = zone:FindFirstChild(name) ~= nil
			if not present then
				table.insert(gone, name)
			end
			if present == (keeper == rule) then
				table.insert(
					fails,
					"backstop " .. rule .. ": " .. name .. (if present then " stayed" else " went")
				)
			end
		end
		if zone:FindFirstChild(LOOSE) then
			table.insert(fails, "backstop " .. rule .. ": " .. LOOSE .. " stayed")
		end
		table.sort(gone)
		backstops[rule] = table.concat(gone, ",")
		zone:Destroy()
	end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74 (unchanged). Slice 5 adds no purchase, prompt or grant.
- ProcessReceipt count: 1 at ReceiptService.luau:74 (grep across the mirror), untouched.
- PolicyService: gated at ServerScriptService.Server.Services.PolicyGate (unchanged); not applicable to this change, which adds no paid random item or trading.
- Free text between players: none. search_game_tree finds no TextBox in the game (only a Studio plugin's own); this change adds no TextBox, chat, sign or name text.
- Client-supplied amount/reward/position/outcome: none. No handler was added; all slice 5 client code is local display (Lighting copies, emitters, a cloth's local CFrame, local tags).

VERIFIED CORRECT:
- Security: switch-off path. Theme.luau:21/696 makes Polish true only in Studio. Main.server.luau:141-144 gates HubDress. ClientMain.client.luau:55-78 gates both new requires inside the existing Polish block. MetaConfig.luau:1534 builds AutumnDusk and Hub.World only under the switch. `World = nil` (MetaConfig.luau:147) leaves the key absent at run time, and no reader iterates Meta.Hub or LightPresets (indexed reads only: LobbyService.luau:295, MetaHarness.luau:2064). HubDress, HubLighting, HubWorldFx and WorldProbe index World at module top, and nothing requires them with the switch off. MetaHarness's HubDress is nil off, so C43 takes the old rule. LobbyService is byte-identical to 8e239070. Studio-only APIs assert: HubLighting._SetLowEnd/_SetPaused (452, 459), HubWorldFx (465, 472), WorldProbe.Init (485). WorldProbe is required only under Config.IsStudio (HubWorldFx.luau:405-407). WorldHarness is required only by MetaHarness under Polish, and MetaHarness only under Config.IsStudio (Main.server.luau:165-184). MapPrint requires nothing and writes nothing.
- Data: no DataStore call, no saved field, SCHEMA_VERSION 3 unchanged. HubDress destroys only run-time copies, and the saved place keeps Workspace.Map. MapV2 children are moved, not copied, so the server never holds two copies.
- Memory and lifecycle:
  - HubLighting and HubWorldFx each initialise once (`initialized`), from a LocalScript in StarterPlayerScripts that runs once per client. They connect only Player attribute signals, one Heartbeat and Map Descendant signals, and nothing on the character, so a respawn stacks nothing.
  - HubLighting.glows clears on Map.DescendantRemoving (321-325).
  - HubWorldFx clears sources and banners on DescendantRemoving (373-383). Its emitters are children of their anchors and go with them. The client-side AudioFire tag goes with the instance, and AudioWorld drops its emitter on AncestryChanged (AudioWorld.luau:134-138). A streamed-back part is a new instance and is picked up again by DescendantAdded.
  - Tweens: the instant path sets `tween = nil` and then assigns (HubLighting.luau:347-349). A new tween replaces the old one from on-screen values (351). share >= 1 assigns t.To exactly (212-215), and write() skips equal values. A cutscene change mid-tween cancels and assigns at once.
  - Banners: restoreBanner assigns the stored Base CFrame exactly (196-202) on every off path: inactive (251-253), out of keep or range (321-327), low end (near list empty, 303), pause (478-480). The sway rotates about the hinge's world X (Pivot * Rx * Pivot^-1 * Base, 209-212). The kit cloth is anchored with no weld (Studio: Banner_Red.Banner_Red_Cloth, child Hinge only).
  - One writer: the only Lighting writers in the mirror are LobbyService (server, once, 294-323) and HubLighting (client). WorldProbe writes ClockTime and GeographicLatitude only while HubLighting is paused, and puts them back (WorldProbe.luau:376-394). ChestCutscene and RewardFx parent their effects to the camera (ChestCutscene.luau:593, 603; RewardFx.luau:9).
  - Scripter #3 (the deferred cut back), judged: no frame renders GoldenHour at the hub. ChestCutscene.Stop restores the camera (ChestCutscene.luau:1426-1442) and then calls SetHidden(false) (1452-1455) in one synchronous run with no yield between them. MetaUI writes the attribute inside that call (MetaUI.luau:1416). HubLighting's deferred handler resumes at the next invocation point, which comes before the next render, and it does not yield. No fix needed. The suggested Heartbeat poll would land later, not earlier, because Heartbeat comes after a frame's render. Do not apply it.
- Cross-system:
  - HubDress keep rules against gameplay reads. In Studio, Map.Plaza (135 children) and Map.LockerBooth contain only decoration besides PlazaFloor, CameraPoint_Plaza (tag), NpcSpot (tag and attributes), PromptAnchor with StationPrompt (name and holder), LockerFloor and CameraPoint_LockerBooth. No game script reads either zone by name; only the harnesses and probes do. The only map-wide recursive name read is MetaUI.luau:1617 (PortalFace, a keep name). ArenaPortal is a direct child of Map, outside both zones (MetaHarness.luau:1054). Every other map reader works by tag or by a direct Map child outside both zones: LeaderboardRow, CrateStage/Beam, Board_*/Screen/Plate, ClassService and TrainingService zones. No kept name is decoration-dependent: Mirror, SignGui, KeeperMat, DisplayPlinth and Rack* have no reader.
  - Nothing binds before Run. BotService.Init only makes folders and a tick loop (BotService.luau:342-365). QueueService.Init reads no map. Every server Map reader (ClassService:220, CrateService:101, LeaderboardService:373, LobbyService:390, TrainingService:300, BotService.StartHubBots:464) runs after Run in Main.
  - Refusal before change: plan() and refusal() only read, and DressZone returns before any Destroy when refused (HubDress.luau:218-222). C119 shows each refusal leaves the zone hash unchanged.
  - Floors rule: sound for both dressed zones. PlazaFloor is 48x0.5x48 with its top at 201.5. The Rings, inlays and PortalPath are 1 stud wide or CanCollide off, the CornerSteps are 3 wide, and the Locker roofs fall outside the 0.5 band. For future zones the rule is fail-dangerous: a walkable surface thicker than 1 stud, narrower than 4, or above the lowest band (stairs, a dais, an upper floor) goes. When a zone joins Dress.Zones, world-builder marks such surfaces with `Keep = true`, and the walking test proves it.
  - The MapV2 tag hazard on the switch-off path (server GetTagged sees ServerStorage) is caught by C34's exact GetTagged counts (MetaHarness.luau:1065-1070), which run with the switch off too.
  - Mode is the player attribute that LobbyService resets on lobby return (LobbyService.luau:38, 213-215). CutsceneHidden has one writer, MetaUI.luau:1416, under Polish. FireTag is Config.Audio.World.FireTag (Config.luau:2121), and AudioWorld places a tagged Attachment by WorldPosition (AudioWorld.luau:84-85, 402-408).
  - Kit names match ServerStorage.WorldKit in Studio: the Brazier_A MeshPart carries the Fire Attachment, and Brazier_A_Coals carries a Glow PointLight. Config.Audio exists whenever Polish is on (Config.luau:1090-1098), so WorldProbe's AudioWorld require is safe. Main and MetaHarness require the same HubDress module instance, so Dressed() reflects Run.
- Conventions: `--!strict` is line 1 of all six new modules. Only task.* is used, with no wait(, spawn( or delay(. Instance.new is always followed by setting Parent last. Every tunable is a MetaConfig Hub.World row, and the probes' slack values are named constants at their tops. Names are descriptive.
- Performance: evaluate every 0.5 s; wobble at 15 Hz, only within 120 studs; sway writes at most 12 CFrames a frame; the lighting tween runs 0.6 s per Mode change. The scripter measured 0.010 + 0.024 ms a frame for the two bodies, and nothing I read contradicts it.
- Not confirmed:
  - How dusk, the sky, the fog and the sway look (Aiden, Gate B).
  - World-builder's real MapV2 through HubDress. Covered by the walking test, plus four checks: each prompt opens with line of sight (ProximityPrompt RequiresLineOfSight) through the new stall to PromptAnchor; the portal dive's clear-path check (MetaUI.luau:1627) with PLAY and the braziers placed; hub bot line of sight between waypoints (BotNav.luau:345); and the fireCap mark from a spot with more than PlacedLoops sources (#1).
  - Stream-out and back-in of braziers, banners and Glow lights. Walk past StreamingTargetRadius and back, then read C112's counts and WorldProbe "Fx".
  - The cut-back frame (#3 judged by frame order; a capture at the cut would show it).
  - C83 (scripter #1): rerun with Studio in front.
  - The atlas "being generated" (scripter #2): the Game Master checks the upload's status before Gate B.
  - The late-server snapshot path (#4).

WAITING ON AIDEN:
- None (the dusk look, the sun's place and which old pieces to keep are already his at Gate B)

FIX ORDER: #1 first (the only issue that blocks PASS). #6 before #9: both edit WorldHarness.wControls, so add #6's two refusal cases, then #9's fixture. The rest can go in any order. After the fixes, the Game Master re-runs mirror-gate, then C110, C119 and C43 on world-builder's real MapV2.

VERDICT: NEEDS FIXES
