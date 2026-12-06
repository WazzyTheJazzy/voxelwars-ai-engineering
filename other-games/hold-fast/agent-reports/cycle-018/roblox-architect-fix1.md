=== CYCLE 18 FIX ROUND 1 PATCHES ===

### F1 — Changelog: the "Fix round 1 (cycle 18)" entry
<<<<<<< FIND
- folding in #61.

## Cycle 17 (M5c Steal, TYPE B)
=======
- folding in #61.

**Fix round 1 (cycle 18).** Source: Game Master drill session SP (gamemaster/reports/cycle-018/gamemaster-sessions-sp.md). The session scored 9/12. Its three MISS rows (SP1, SP3 and SP5) share one root cause, and each is HIGH. Sessions H and P passed (gamemaster-sessions-hp.md). The fix stays dark on live servers.

- **Finding.**
  - SP1's Dummy read gave `anchored=16/16 collide=2 touch=0`, where `collide=0` was expected. The two colliding parts were UpperTorso and LowerTorso, on the Server and on the Client. canQuery was [] and the Humanoid's state read FallingDown.
  - SP3's and SP5's `SpawnRival (port)` then answered `refused blocked`. The blockers were `Workspace.RivalCarrier.UpperTorso` and `.LowerTorso`: the empty-handed carrier stands on the old rival, inside the new rival's clearance box.
  - The runner got past it by spawning a farstarboard rival first. Every later row passed, with the rivals renamed.
- **Cause.**
  - buildCarrier sets CanCollide false on every part. The engine then turns CanCollide back on for an R15's torso parts, and `EvaluateStateMachine = false` does not stop it. The design's line "nothing re-enables collision on the anchored dummy" was wrong.
    - SP1 measured this, and that read is the primary evidence.
    - It matches community reports (https://devforum.roblox.com/t/2482315, "NPC's collision is off, but when i playtest it turns back on"; the replies name LowerTorso and HumanoidRootPart).
    - The docs do not describe it.
  - A CanCollide part ignores CanQuery: "CanCollide must be disabled for CanQuery to take effect" (https://create.roblox.com/docs/reference/engine/classes/BasePart#CanQuery). So the two anchored torsos:
    - were physical obstacles. An avatar walking into the dummy could be blocked or pushed out, against Aiden's #7 and the walkthrough's hazard line;
    - were visible to every query run in a group that collides with Default. That is rivalSpotBlocked (OverlapParams, Default), CargoService.dropRay (Default), ProjectileService's ball ray (Cannonballs collides with Default), GuideTrail's world rays (Default) and DeckFollow's ground ray (LocalCharacter, RespectCanCollide).
    - Two queries are unaffected: BoardingService.standingOn, which is box math with no ray, and placeCarrier's deck ray, which includes only the rival ship.
- **Decision: (c), a Studio-only collision group plus the spawn-check exclusion.**
  - **The group `DevNoCollide`.**
    - StealService.carrierGroupReady registers it at first use, in Studio only, through RaidMe "carry".
    - It makes the group non-collidable with Default, with itself and with every registered group, then checks each pair with CollisionGroupsAreCollidable.
    - buildCarrier puts every dummy part in the group, the `rig=min` root included.
    - If the setup fails, devRaidCarry answers `refused carriergroup` before any rig or grab.
  - **Why it holds.** The engine forces CanCollide, not CollisionGroup.
    - Physics between two parts follows their groups. "Under default configuration, objects in all groups collide with each other" (https://create.roblox.com/docs/workspace/collisions), which is why every pair is set explicitly.
    - Every raycast and overlap runs in a group. "Parts in collision groups that are set to not collide with this group are ignored. If this property is omitted, the raycast assumes the Default collision group" (https://create.roblox.com/docs/reference/engine/datatypes/RaycastParams#CollisionGroup). OverlapParams follows the same rule (https://create.roblox.com/docs/reference/engine/datatypes/OverlapParams#CollisionGroup).
    - So no avatar group, ball, drop ray, trail ray, ground ray or spawn check can touch the dummy, whatever its CanCollide reads.
    - PhysicsService (https://create.roblox.com/docs/reference/engine/classes/PhysicsService):
      - RegisterCollisionGroup has "a slight performance overhead", paid here once per Studio session;
      - the limit is 32 groups, and the place uses 9: Default, Main's 7 and this one;
      - CollisionGroupSetCollidable throws on an unregistered group, and the pcall catches it;
      - CollisionGroupsAreCollidable returns true for an unregistered group, so a failed registration can never pass the check.
    - The clients run the physics that move the avatars, so they must get the group and its pairs mid-session.
      - BasePart.CollisionGroup replicates: "the engine internally replicates the value through another private property" (https://create.roblox.com/docs/reference/engine/classes/BasePart#CollisionGroup).
      - The Collisions guide's character example registers its group in a server Script at run time.
      - Nothing in this place proves it yet. Main's 7 groups are already saved in the place (an Edit read lists Default and the 7), so Main's boot registration is a no-op.
      - The SP1 Dummy read (Client) and the Walk-in read measure it, and a bad client value is a MISS.
  - **rivalSpotBlocked also excludes `_rivalCarrier.model`.**
    - The carrier goes with its rival (onShipDespawning), and devSpawnRival despawns that rival once the check passes. So the carrier is never an obstacle to the next spawn.
    - The group alone already hides the dummy from this Default-group check. The exclusion states the rule without relying on group semantics.
  - **Live.** No live server registers the group.
    - carrierGroupReady's first statement returns false outside Studio.
    - Its only caller is devRaidCarry, which is reached only through StealService.dev. StealService.dev errors outside Studio, then returns `dark` unless `_live`.
    - On load, the module gains only `game:GetService("PhysicsService")` and two string constants.
    - Main, which registers the 7 live groups, is byte-identical.
- **Rejected:**
  - (b) alone. It clears SP3 and SP5, but the dummy stays a physical obstacle and stays visible to the other four queries.
  - Setting CanCollide false again after parenting, or on every Stepped. It races the Humanoid's override on both server and client (the Client read showed both torsos too), and a per-frame connection is a hack.
  - Destroying the Humanoid after the build. placeCarrier's HipHeight, the no-name/no-health rules and the Dummy read rely on it, and nothing documents how a Humanoid-less R15 looks.
  - `HumanoidStateType.Physics`. It needs `ChangeState`, which is on the reviewer's kid-safety grep list. Nothing documents that it stops the torso override, and SP read FallingDown with the state machine off.
  - Registering the group in Main at boot. That is a live-reachable change (a new group on every live server) for a Studio-only dummy.
  - Dropping the carrier before the check in devSpawnRival. A refused spawn would lose the carrier while its rival stays.
- **Drill changes.**
  - The Dummy read now proves the group: `group=n/n pushers=0 seen=0`. `collide` becomes informational.
  - New: a Client Dummy read, which is decisive for the client side, and a Walk-in read (your root put where the dummy's is: no push, and the deck below you).
  - SP3 and SP5 forbid the farstarboard workaround.
- **Doc-sync** (from the drill notes):
  - **Cam on dummy (held).** The Assistant resets CameraType after every chunk, so the camera is held inside one chunk while a background capture runs.
    - The chunk returns its wall-clock window, and a capture outside it is VOID.
    - studio-front2.ps1 moves from the session scratchpad to `T-Interactive/tools/` (Game Master tooling).
  - **The arm order.** The Render snippet, the Toast log arm and the State spy run in the render-gate round in every session. A Toast label fallback covers a 44 that fires before the arm.
  - **The 15 reading.** A throttled window reads about 15 RenderStepped, not 0.
    - In U2 the window was minimized and still reported foreground.
    - In SP it was shown and not iconic, and still read 15 (an unfocused throttle).
    - The gate passes at 15, and capture-studio.ps1 now refuses a minimized window.
- **Re-run:**
  - Session SPR: SP0, SP1 without its capture, SP3, SP4, SP5 and SP10.
  - Then computer-player SC on the fixed build.
  - The SP rows not in SPR, and sessions H, P, U1 and U2, stand (Build Order, "Fix round 1 re-run").
- **Counts:**
  - 0 parts. 48 scripts, of which only StealService changes. 13 remotes.
  - No Balance, Content, attribute, tag, template or schema change.
  - StealService headroom goes from about +78 to about +74.
  - One repo tool is added: T-Interactive/tools/studio-front2.ps1 (Game Master).

## Cycle 17 (M5c Steal, TYPE B)
>>>>>>> REPLACE

### F2 — Script Modifications: the "Cycle 18 fix round 1" block at the top of "Cycle 18"
<<<<<<< FIND
CURRENTLY = the cycle-17 mirror at a4da3e6 (47 scripts, 11 remotes; staged as v210). Anchors are quoted from that mirror. The cycle-17 section follows, from the next bold "Cycle 17" line.
- **Order:**
=======
CURRENTLY = the cycle-17 mirror at a4da3e6 (47 scripts, 11 remotes; staged as v210). Anchors are quoted from that mirror. The cycle-17 section follows, from the next bold "Cycle 17" line.
- **Cycle 18 fix round 1.** This block fixes session SP's HIGH: the RivalCarrier's engine-forced torso collision. The decision is in the changelog, "Fix round 1 (cycle 18)". CURRENTLY = mirror 18a (commit cf6c006: 48 scripts, 13 remotes). Line numbers below are mirror 18a's (StealService.luau:line).
  - **Changed (1):** StealService.
    - Every other script is byte-identical to mirror 18a, in particular Main, PlayerSchema, PlayerData, CargoService, BoardingService, HullService, ProjectileService, DeckFollow and GuideTrail.
    - There is no Balance, Content, remote, attribute, tag, template or world change. No collision group is created in Edit.
  - **Supersedes:**
    - S17's buildCarrier and devRaidCarry (below);
    - the cycle-17 rivalSpotBlocked (cycle-17 StealService, NEW).
    - placeCarrier, devRaidMe and StealService.dev are unchanged.
  - **Method:** seven edits, FX1-FX7. The luau-scripter rewrites the whole Source from mirror 18a, chunked at function boundaries (luau-notes). Every other line stays byte-identical. StyLua is the formatter of record.
  - **Headroom:** about +78 goes to about +74. The four new top-level locals are PhysicsService, CARRIER_COLLISION_GROUP, DEFAULT_COLLISION_GROUP and carrierGroupReady. The reviewer re-measures, and anything below +30 stops the build.
  - **Live safety.** The only new statements that run on a live server are the FX2 GetService and the two FX3 string constants, all at module load. Every other change is reachable only through StealService.dev, which errors outside Studio:
    - carrierGroupReady, whose first statement is the IsStudio return, is called only by devRaidCarry;
    - buildCarrier is called only by devRaidCarry;
    - devRaidCarry is called only by StealService.dev;
    - rivalSpotBlocked is called only by devSpawnRival, which is called only by StealService.dev.
  - **FX1. Header.** After `-- ops RaidMe "carry", SpawnRival "farport"/"farstarboard", SinkOwn, GraceStart and GraceEnd.` (:17) add:
```lua
-- [cycle 18 fix round 1] The Studio RivalCarrier sits in DevNoCollide, a collision group registered at first
-- use (Studio only) that collides with no group: the engine forces an R15's torso CanCollide back on.
```
  - **FX2. Services.** After `local HttpService = game:GetService("HttpService")` (:20) add:
```lua
local PhysicsService = game:GetService("PhysicsService") -- [cycle 18 fix round 1] carrierGroupReady only
```
  - **FX3. Constants.** After `local GRABBED_PREFIX = "grabbed " -- [cycle 18] devRaidMe's success reply starts with this` (:56) add:
```lua
local CARRIER_COLLISION_GROUP = "DevNoCollide" -- [cycle 18 fix round 1] Studio only: collides with no group
local DEFAULT_COLLISION_GROUP = "Default"
```
  - **FX4. rivalSpotBlocked.** Replace it, with its two comment lines (:902-931), by:
```lua
-- A rival spot must be open water: no colliding part (a pier, a bollard) in a hull-sized box. Ships,
-- loose chests, characters, terrain water and the zone volumes are not obstacles. [cycle 18 fix round 1] Nor is
-- the RivalCarrier: it goes with its rival (onShipDespawning), which devSpawnRival despawns once this passes.
local function rivalSpotBlocked(pivot: CFrame): boolean
	local exclude: { Instance } = { workspace.Terrain }
	for _, folderName in { "Ships", "Loot" } do
		local folder = workspace:FindFirstChild(folderName)
		if folder then
			table.insert(exclude, folder)
		end
	end
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(exclude, other.Character)
		end
	end
	local carrier = _rivalCarrier -- [cycle 18 fix round 1]
	if carrier ~= nil then
		table.insert(exclude, carrier.model)
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	local box = pivot * Balance.Dev.RivalClearanceOffset
	for _, part in workspace:GetPartBoundsInBox(box, Balance.Dev.RivalClearanceSize, params) do
		if
			part.CanCollide
			and not CollectionService:HasTag(part, SAFE_ZONE_TAG)
			and not CollectionService:HasTag(part, BANK_ZONE_TAG)
		then
			return true
		end
	end
	return false
end
```
  - **FX5. carrierGroupReady (new).** Add it before the buildCarrier comment (`-- [cycle 18, M5c2] Studio only (RaidMe "carry"): the RivalCarrier is built BEFORE the grab, …`, :990):
```lua
-- [cycle 18 fix round 1] Studio only (RaidMe "carry"): CARRIER_COLLISION_GROUP exists and collides with no
-- group, itself and Default included. The engine turns CanCollide back on for an R15's UpperTorso and LowerTorso
-- (SP1 read collide=2 with EvaluateStateMachine false), and a CanCollide part ignores CanQuery. A group that
-- collides with nothing holds in physics and in every spatial query run in a group (Raycast/OverlapParams
-- CollisionGroup, Default when unset). Registered at first use, so no live server ever holds it; paired again at
-- every carry. False on any error (an unregistered group and the 32-group limit both throw).
local function carrierGroupReady(): boolean
	if not RunService:IsStudio() then
		return false
	end
	local group = CARRIER_COLLISION_GROUP
	local ok, ready = pcall(function(): boolean
		if not PhysicsService:IsCollisionGroupRegistered(group) then
			PhysicsService:RegisterCollisionGroup(group)
		end
		local names = { DEFAULT_COLLISION_GROUP }
		for _, info in PhysicsService:GetRegisteredCollisionGroups() do
			table.insert(names, info.name)
		end
		for _, name in names do
			PhysicsService:CollisionGroupSetCollidable(group, name, false)
		end
		for _, name in names do
			if PhysicsService:CollisionGroupsAreCollidable(group, name) then
				return false
			end
		end
		return true
	end)
	return ok and ready == true
end
```
  - **FX6. buildCarrier.** Replace it, with its four comment lines (:990-1041), by:
```lua
-- [cycle 18, M5c2] Studio only (RaidMe "carry"): the RivalCarrier is built BEFORE the grab, because the R15 build
-- yields (it loads the default body) and the chest's grabbedAt must start at the grab. An R15 from a blank
-- HumanoidDescription, else a 1-part rig. Every part is Anchored with CanTouch and CanQuery false; no name or
-- health shows. [cycle 18 fix round 1] Every part is also in CARRIER_COLLISION_GROUP (devRaidCarry checked that it
-- collides with no group), so it can never push an avatar or answer a query, whatever the engine does to CanCollide.
local function buildCarrier(): (Model, string)
	local built, made = pcall(function(): Model
		return Players:CreateHumanoidModelFromDescriptionAsync(
			Instance.new("HumanoidDescription"),
			Enum.HumanoidRigType.R15
		)
	end)
	local rig = "R15"
	local model: Model
	if
		built
		and typeof(made) == "Instance"
		and made:IsA("Model")
		and findPart(made, HUMANOID_ROOT_NAME) ~= nil
		and made:FindFirstChildOfClass("Humanoid") ~= nil
	then
		model = made
	else
		if built and typeof(made) == "Instance" then
			made:Destroy()
		end
		rig = "min"
		model = Instance.new("Model")
		local rootPart = Instance.new("Part")
		rootPart.Name = HUMANOID_ROOT_NAME
		rootPart.Size = Vector3.new(2, 2, 1)
		rootPart.Parent = model
		local fallbackHumanoid = Instance.new("Humanoid")
		fallbackHumanoid.RequiresNeck = false -- no Head: it must never enter Dead
		fallbackHumanoid.BreakJointsOnDeath = false
		fallbackHumanoid.Parent = model
		model.PrimaryPart = rootPart
	end
	model.Name = CARRIER_NAME
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false -- no state logic (it does not stop the forced torso CanCollide)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.CollisionGroup = CARRIER_COLLISION_GROUP -- [cycle 18 fix round 1]
		end
	end
	return model, rig
end
```
  - **FX7. devRaidCarry.** Replace it, with its three comment lines (:1158-1170), by:
```lua
-- [cycle 18, M5c2] Studio only: RaidMe "carry". The rig is built first (it yields), then devRaidMe's grab under
-- every target-side rule, then, in the grab's frame, placeCarrier. A refused grab destroys the rig and leaves any
-- existing RivalCarrier alone. [cycle 18 fix round 1] Without a collide-nothing group there is no rig and no grab.
local function devRaidCarry(player: Player): string
	if not carrierGroupReady() then
		return "refused carriergroup"
	end
	local model, rig = buildCarrier()
	local reply = devRaidMe(player, nil)
	local rival = _rival
	if rival == nil or string.sub(reply, 1, #GRABBED_PREFIX) ~= GRABBED_PREFIX then
		model:Destroy()
		return reply
	end
	return reply .. placeCarrier(rival, model, rig)
end
```
  - **Interactions and edge cases.**
    - The splash search (carriesFrom, StealRules.splashMiss) reads `dummy.root.Position` as server math. Groups do not change it.
    - placeCarrier's deck ray includes only `{ rival.ship }` and runs in Default, so it is unchanged.
    - The chest in the dummy's hands stays in Loot. It is CanCollide/CanQuery false in Default, as before.
    - The ChaseMarker Adornee, the census (`FindFirstChild("RivalCarrier")`) and the Steal read's `carrier` are unchanged.
    - After the dummy goes, the group stays registered, holding no part, until play stops. It never persists to Edit.
    - Two carries in a row: registration is skipped and the pairs are set again, so the call is idempotent.
    - A group registered after a carry would be paired at the next carry. None is: Main's 7 groups are saved in the place, and Main's boot registration is idempotent.
    - The clients get the group mid-session. BasePart.CollisionGroup replicates (BasePart docs), but the group's pairs reaching a client has not been measured in this place. SP1's Dummy read (Client) and Walk-in read are the proof, and a bad client value is a MISS (HIGH).
    - `refused carriergroup` grabs nothing: no shield, pair lock or toast. SC's "lacks `carrier=RivalCarrier`" abort catches it.
    - No player character's CollisionGroup is written by this change. BoardingService and DeckFollow are untouched.
- **Order:**
>>>>>>> REPLACE

### F3 — S17: point at the fix round
<<<<<<< FIND
- **S17. RaidMe "carry".**
=======
- **S17. RaidMe "carry".** [cycle 18 fix round 1: buildCarrier and devRaidCarry are superseded by the "Cycle 18 fix round 1" block at the top of this section.]
>>>>>>> REPLACE

### F4 — Cycle-17 StealService (NEW): rivalSpotBlocked superseded
<<<<<<< FIND
devRaidMe (with STOW_MODE) and StealService.dev are superseded by the "Cycle 17 fix round 1" block at the top of this section.]:
=======
devRaidMe (with STOW_MODE) and StealService.dev are superseded by the "Cycle 17 fix round 1" block at the top of this section; rivalSpotBlocked is superseded by the "Cycle 18 fix round 1" block (Script Modifications, "Cycle 18").]:
>>>>>>> REPLACE

### F5 — Terms: the Dummy read (Server), the Dummy read (Client) and the Walk-in read
<<<<<<< FIND
    - **Dummy read** (Server):
      ```lua
      local d = workspace.RivalCarrier
      local h = d:FindFirstChildOfClass("Humanoid")
      local n, a, c, t = 0, 0, 0, 0
      for _, x in d:GetDescendants() do if x:IsA("BasePart") then n += 1 if x.Anchored then a += 1 end if x.CanCollide then c += 1 end if x.CanTouch then t += 1 end end end
      return string.format("parent=%s display=%s health=%s state=%s anchored=%d/%d collide=%d touch=%d", d.Parent.Name, h.DisplayDistanceType.Name, h.HealthDisplayType.Name, tostring(h.EvaluateStateMachine), a, n, c, t)
      ```
=======
    - **Dummy read** (Server) [fix round 1: it proves the collide-nothing group; `collide` is informational]:
      ```lua
      local PS = game:GetService("PhysicsService")
      local d = workspace.RivalCarrier
      local h = d:FindFirstChildOfClass("Humanoid")
      local groups = { "Default" }
      for _, g in PS:GetRegisteredCollisionGroups() do if g.name ~= "Default" then groups[#groups + 1] = g.name end end
      local n, a, c, t, inGroup, pushers = 0, 0, 0, 0, 0, 0
      for _, x in d:GetDescendants() do
      	if x:IsA("BasePart") then
      		n += 1
      		if x.Anchored then a += 1 end
      		if x.CanCollide then c += 1 end
      		if x.CanTouch then t += 1 end
      		if x.CollisionGroup == "DevNoCollide" then inGroup += 1 end
      		for _, g in groups do if PS:CollisionGroupsAreCollidable(x.CollisionGroup, g) then pushers += 1 break end end
      	end
      end
      local cf, size = d:GetBoundingBox()
      local seen = 0
      for _, x in workspace:GetPartBoundsInBox(cf, size + Vector3.new(2, 2, 2)) do if x:IsDescendantOf(d) then seen += 1 end end
      return string.format("parent=%s display=%s health=%s state=%s anchored=%d/%d group=%d/%d pushers=%d touch=%d seen=%d groups=%d collide=%d", d.Parent.Name, h.DisplayDistanceType.Name, h.HealthDisplayType.Name, tostring(h.EvaluateStateMachine), a, n, inGroup, n, pushers, t, seen, #groups, c)
      ```
      - `pushers` counts parts whose group collides with any registered group, Default included, whatever their CanCollide.
      - `seen` counts dummy parts that a default-group overlap query returns.
      - `collide` is what the engine forces. It is informational; SP read 2.
    - **Dummy read (Client)** [fix round 1; decisive for the client, whose physics moves your avatar]:
      ```lua
      local PS = game:GetService("PhysicsService")
      local d = workspace:WaitForChild("RivalCarrier", 5)
      local groups = { "Default" }
      for _, g in PS:GetRegisteredCollisionGroups() do if g.name ~= "Default" then groups[#groups + 1] = g.name end end
      local n, inGroup, pushers, c = 0, 0, 0, 0
      for _, x in d:GetDescendants() do
      	if x:IsA("BasePart") then
      		n += 1
      		if x.CanCollide then c += 1 end
      		if x.CollisionGroup == "DevNoCollide" then inGroup += 1 end
      		for _, g in groups do if PS:CollisionGroupsAreCollidable(x.CollisionGroup, g) then pushers += 1 break end end
      	end
      end
      return string.format("client group=%d/%d pushers=%d groups=%d collide=%d", inGroup, n, pushers, #groups, c)
      ```
    - **Walk-in read** (Client; the stand-in teleport is a reported transport). It puts your root where the dummy's root is, then reads that nothing pushed you and that the floor below you is the deck:
      ```lua
      local lp = game.Players.LocalPlayer
      local hrp = lp.Character.HumanoidRootPart
      local d = workspace:WaitForChild("RivalCarrier", 5)
      local dr = d:FindFirstChild("HumanoidRootPart")
      local before = dr.Position
      hrp.CFrame = dr.CFrame -- the walk-in stand-in (reported)
      task.wait(1.5)
      local p = RaycastParams.new()
      p.FilterType = Enum.RaycastFilterType.Exclude
      p.FilterDescendantsInstances = { lp.Character }
      p.CollisionGroup = hrp.CollisionGroup
      p.RespectCanCollide = true
      local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -8, 0), p)
      local flat = (hrp.Position - dr.Position) * Vector3.new(1, 0, 1)
      return string.format("walkIn flat=%.2f v=%.2f under=%s dummyMoved=%.3f", flat.Magnitude, hrp.AssemblyLinearVelocity.Magnitude, hit and hit.Instance:GetFullName() or "nil", (dr.Position - before).Magnitude)
      ```
>>>>>>> REPLACE

### F6 — Terms: Cam on dummy (held)
<<<<<<< FIND
    - **Cam on dummy** (Client; after it, the capture; then Client `workspace.CurrentCamera.CameraType = Enum.CameraType.Custom`):
      ```lua
      local d = workspace:WaitForChild("RivalCarrier", 5)
      local cam = workspace.CurrentCamera
      cam.CameraType = Enum.CameraType.Scriptable
      local p = d:GetPivot().Position
      cam.CFrame = CFrame.lookAt(p + Vector3.new(10, 6, 10), p + Vector3.new(0, 3, 0))
      task.wait(0.5)
      return "cam on dummy"
      ```
=======
    - **Cam on dummy (held)** [fix round 1 doc-sync].
      - Studio's Assistant resets `Workspace.CurrentCamera.CameraType` to Custom after every execute_luau chunk (console: "The execute_luau changed camera type. Resetting …"). So a camera set in one chunk is gone before a capture in a later step.
      - The camera is therefore held inside one chunk while the capture runs. This is the method of gamemaster-captures-u.md U2 attempt 4, which SP1 also used.
      1. From the repo root, start one background shell command (Bash tool, run_in_background):
         `powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& 'T-Interactive/tools/studio-front2.ps1'; Start-Sleep 4; 'capture start ' + (Get-Date -Format 'HH:mm:ss.ff'); & 'T-Interactive/tools/capture-studio.ps1' -OutPath '<png>'; 'capture end ' + (Get-Date -Format 'HH:mm:ss.ff')"`
         studio-front2.ps1 restores, maximizes and fronts the HOLD FAST window. It is a cycle-18 Game Master tool, saved UTF-8 with BOM.
      2. At once, run this Client chunk. It re-applies the view every frame for 12.5 s. It is the capture's render gate, because it counts RenderStepped across the hold:
         ```lua
         local RunService = game:GetService("RunService")
         local d = workspace:WaitForChild("RivalCarrier", 5)
         local cam = workspace.CurrentCamera
         local p = d:GetPivot().Position
         local view = CFrame.lookAt(p + Vector3.new(10, 6, 10), p + Vector3.new(0, 3, 0))
         local frames, t0, wallStart = 0, os.clock(), os.date("%H:%M:%S")
         local conn = RunService.RenderStepped:Connect(function()
         	frames += 1
         	cam.CameraType = Enum.CameraType.Scriptable
         	cam.CFrame = view
         end)
         task.wait(12.5)
         conn:Disconnect()
         local cm = game.Players.LocalPlayer.PlayerGui:FindFirstChild("ChaseMarker")
         local ad = cm and cm.Adornee
         local held = os.clock() - t0
         return string.format("cam on dummy (held %.1f s) renderSteppedPerSecond=%.1f camType=%s chase=%s uid=%s wall=%s..%s", held, frames / held, cam.CameraType.Name, tostring(cm and cm.Enabled), ad and tostring(ad:GetAttribute("Uid")) or "nil", wallStart, os.date("%H:%M:%S"))
         ```
         - Expect `cam on dummy (held 12.5 s) renderSteppedPerSecond=<r> camType=Scriptable chase=true uid=<u> wall=<a>..<b>`, with r > 0.
         - The shell's `capture start` time must fall between a and b (to the second).
         - A capture outside a..b is VOID (test method). Repeat steps 1-3 once.
      3. Restore the camera (Client): `workspace.CurrentCamera.CameraType = Enum.CameraType.Custom return "camType=" .. workspace.CurrentCamera.CameraType.Name` → `camType=Custom`.
      4. capture-studio.ps1 throws on a minimized window (cycle 18 tool fix). That capture is VOID (test environment), never a FAIL: run `T-Interactive/tools/studio-front2.ps1`, then repeat steps 1-3 once. Judge the PNG with the Read tool.
>>>>>>> REPLACE

### F7 — Render gate: the throttled-window note and the capture's gate
<<<<<<< FIND
    With 0, that row is VOID, never a FAIL.
=======
    With 0, that row is VOID, never a FAIL.

    [fix round 1 doc-sync] A minimized or unfocused HOLD FAST window can read about 15, not 0. The gate passes at 15.
    - In U2 the window was found minimized during play (iconic, still reported foreground) at 15 (gamemaster-captures-u.md, attempts 1 and 3).
    - In SP most reads were 15 with the window shown and not iconic, which is Studio's unfocused throttle.
    - For a capture, Cam on dummy (held) first runs `T-Interactive/tools/studio-front2.ps1`, and capture-studio.ps1 refuses a minimized window (step 4 of that Term).
    - For a capture-studio.ps1 run, that round's Render snippet is the Cam on dummy (held) chunk's `renderSteppedPerSecond`: it counts RenderStepped across the hold, which contains the capture. No separate Render snippet is run. With 0, the capture is VOID.
>>>>>>> REPLACE

### F8 — U2: the held method
<<<<<<< FIND
run Cam on dummy, then `capture-studio.ps1 -OutPath gamemaster/reports/cycle-018/c18-chase-marker-4b.png`.
=======
run Cam on dummy (held) with `<png>` = `gamemaster/reports/cycle-018/c18-chase-marker-4b.png` (U2 passed this way, as attempt 4).
>>>>>>> REPLACE

### F9 — Step 6: the arm order in every session; session H
<<<<<<< FIND
  6. **Game Master drill sessions** (Memory store; the helpers are installed; arm the Toast log at the start of each session):
     - **Session H, Harbor parity** (Edit: DevSeedJson = G, no DevServerMode). Arm the state spy.
=======
  6. **Game Master drill sessions** (Memory store; the helpers are installed).
     - **Arm order, every session (H, P, SP and SPR)** [fix round 1 doc-sync]:
       - The render-gate round is the first Client chunk after `Game Started`. Before any DH op, it runs the Render snippet, then the Toast log arm, then the State spy. Append `gameTime=<workspace.DistributedGameTime>` to its reply.
       - Why: StealService sends the session's first ProtectedVoyages (44) `Steal.VoyagesToastDelaySeconds` (12 s) after the join push, so a later arm misses it.
       - When that reply's gameTime is 12 or more, judge a 44 expected near join by the **Toast label read** (Client): `local t = game.Players.LocalPlayer.PlayerGui.ShipHud.Toast return t.ClassName .. " visible=" .. tostring(t.Visible) .. " | text=" .. t.Text`.
         - It is valid only while the Toast log is still empty.
         - Expect `text=Protected voyages left: 3 🛡️` (step 0e's glyph).
         - Batch 1 proved P1's 44 this way.
     - **Session H, Harbor parity** (Edit: DevSeedJson = G, no DevServerMode). The state spy is armed in the render-gate round (the arm order).
>>>>>>> REPLACE

### F10 — P1: the 44 fallback
<<<<<<< FIND
within 20 s of join, the toasts contain 44.
=======
within 20 s of join, the toasts contain 44. When the render-gate reply's gameTime is 12 or more, the Toast label read shows it instead (the arm order).
>>>>>>> REPLACE

### F11 — SP0: the spy is already armed
<<<<<<< FIND
- **SP0:** arm the state spy. Pier respawn
=======
- **SP0:** (the Toast log and the state spy were armed in the render-gate round: the arm order). Pier respawn
>>>>>>> REPLACE

### F12 — SP1: the new Dummy reads, the capture by the held method, and the Walk-in read
<<<<<<< FIND
         - 1 s after the carry, the Dummy read → `parent=Workspace display=None health=AlwaysOff state=false anchored=<n>/<n> collide=0 touch=0`;
         - run Cam on dummy, then `capture-studio.ps1 -OutPath gamemaster/reports/cycle-018/c18-chase-marker.png`, then restore the camera. Expect the gold 🧰 disc above the chest and no name.
=======
         - 1 s after the carry, the Dummy read (Server) → `parent=Workspace display=None health=AlwaysOff state=false anchored=<n>/<n> group=<n>/<n> pushers=0 touch=0 seen=0 groups=<k> collide=<c>`:
           - k ≥ 9: Default, Main's 7 and DevNoCollide;
           - `<c>` is informational, 0..n (SP read 2);
           - with `rig=min`, n=1;
           - [fix round 1] this replaces the `collide=0` line. SP's mirror-18a build would now read `group=0/16 pushers=16 seen=2 collide=2`: every part sat in Default, which collides with Default, and only the two forced-CanCollide torsos answered the overlap;
         - then the Dummy read (Client) → `client group=<n>/<n> pushers=0 groups=<k> collide=<c>`, with the same n and k.
           - Any other `group`, or a `pushers` above 0, is a MISS (HIGH): the client, whose physics moves your avatar, does not hold the group or its pairs.
           - If the chunk errors on a PhysicsService call, record the error as a test-method note. The Walk-in read then carries the client side;
         - Cam on dummy (held) with `<png>` = `gamemaster/reports/cycle-018/c18-chase-marker.png`, then restore the camera. Expect the gold 🧰 disc above the chest and no name;
         - the Walk-in read → `walkIn flat=<f> v=<v> under=Workspace.Ships.Rival_1.… dummyMoved=0.000` (any path under Rival_1), with f < 1.00 and v < 0.50.
           - `under=Workspace.RivalCarrier.…`, or f ≥ 1.00, is a MISS (HIGH): the dummy can push or carry an avatar.
           - Then teleport to own-local (0, 8, 6) and wait 2 s.
>>>>>>> REPLACE

### F13 — SP3: the standing carrier is no obstacle, and no workaround
<<<<<<< FIND
         - SpawnRival (port) → `rival=Rival_2 key=-1002 …`. The Steal read has no `carrier` key, and the census reads `carrier=false`;
=======
         - [fix round 1] The Steal read first shows `carrier.standing=true holding=false`: the empty-handed RivalCarrier still stands on Rival_1, inside the port spot's clearance box. Then SpawnRival (port) → `rival=Rival_2 key=-1002 …`. The Steal read has no `carrier` key, and the census reads `carrier=false`. A `refused blocked` is a MISS (HIGH). Never work around it with another spawn;
>>>>>>> REPLACE

### F14 — SP5: the same
<<<<<<< FIND
         - SpawnRival (port) → `rival=Rival_3 key=-1003 …`;
=======
         - [fix round 1] The Steal read first shows `carrier.standing=true holding=false`: SP4's splashed carrier still stands on Rival_2. Then SpawnRival (port) → `rival=Rival_3 key=-1003 …`. A `refused blocked` is a MISS (HIGH). Never work around it;
>>>>>>> REPLACE

### F15 — Build Order: the fix round 1 re-run
<<<<<<< FIND
       - A miss in SP1-SP9 is HIGH, for the luau-scripter. SP1's capture is judged by the Game Master and the ui-designer.
=======
       - A miss in SP1-SP9 is HIGH, for the luau-scripter. SP1's capture is judged by the Game Master and the ui-designer.
     - **Fix round 1 re-run** (cycle 18; the Script Modifications block "Cycle 18 fix round 1"). Run in this order:
       0. **Game Master tooling.** Copy the cycle-18 studio-front2.ps1 verbatim from this session's scratchpad (`…\8f989eb9-4744-44a1-b0f1-c4c2a555b19c\scratchpad\studio-front2.ps1`, which starts with EF BB BF) to `T-Interactive/tools/studio-front2.ps1`. Keep it UTF-8 with BOM (CLAUDE.md) and commit it with the fix, so Cam on dummy (held) runs from the repo in any session.
       1. **luau-scripter:** FX1-FX7 on StealService. Verify in Edit:
          - the listing shows 48 scripts and 13 remotes, and D0 is unchanged (`parts=306`);
          - script_grep, counting StealService lines only (Main also matches `RegisterCollisionGroup`):
            - `DevNoCollide`: 2 hits (the FX1 header comment and the FX3 constant);
            - `RegisterCollisionGroup`: 1 hit;
            - `carrierGroupReady`: 3 hits (the FX2 comment, the FX5 definition and the FX7 call);
          - `game:GetService("PhysicsService"):IsCollisionGroupRegistered("DevNoCollide")` → false.
       2. **Mirror and mirror-gate:** PASS. The diff against mirror 18a (cf6c006) touches only StealService.
       3. **luau-reviewer**, with the fix diff as its focus:
          - **Live:**
            - The only new statements that run on load are the PhysicsService GetService and the two FX3 strings.
            - carrierGroupReady's first statement is the IsStudio return, and its only caller is devRaidCarry.
            - buildCarrier and devRaidCarry are reached only through StealService.dev (Studio error, then `_live`). rivalSpotBlocked is reached only through devSpawnRival.
            - Main is byte-identical, so no live group is added.
          - **Order:** carrierGroupReady runs before buildCarrier and devRaidMe. A false answer builds and grabs nothing: no shield, pair lock or toast.
          - **The group:**
            - Registration and the pair writes sit inside the pcall.
            - The check covers Default, the group itself and every registered group. `ok and ready == true` fails closed.
            - Every BasePart in buildCarrier's one loop gets the group, the `rig=min` root included.
          - **rivalSpotBlocked:** the exclusion reads `_rivalCarrier` (no Workspace name lookup), and onShipDespawning still drops the carrier with its rival.
          - **Kid safety:** the step-3 grep list is still clean: no ChangeState, PlatformStand or velocity write. No player character's CollisionGroup is written by the diff.
          - **Data:** the PlayerSchema diff is empty, and the `PlayerData.update` sites are unchanged.
          - **Headroom:** about +74. At least +30 is required.
       4. **roblox-playtester:** Tests 1-8, with step 5's expectations unchanged.
       5. **Session SPR** (Edit: DevServerMode = "OpenSea", DevSeedJson = GV with today's `loginDay`, as in SP; the arm order).
          - It runs these rows verbatim, in order: SP0; SP1, every line except Cam on dummy (held) and its capture; SP3; SP4; SP5; SP10.
          - Rivals and keys are the doc's (Rival_1..Rival_3, -1001..-1003). There is no workaround spawn.
          - After play stops, the Edit read also shows `IsCollisionGroupRegistered("DevNoCollide")` → false, `rivalCarrier=false` and `dev=0`.
          - **Why these rows:**
            - SP1 carries the new Dummy reads (Server, and the decisive Client one) and the Walk-in read;
            - SP3 and SP5 hold the two MISS lines: a port spawn with an empty-handed carrier standing in the box;
            - SP4 is the splash, with Push reads A and B on the regrouped dummy. It also links SP3 to SP5 (Rival_2, u2);
            - SP10 is the session's console, census and M18State check (`|<u1>]` then `|0]`).
          - **What stands:**
            - SP1's capture (c18-chase-marker.png): a collision group changes no visual property;
            - SP1b and SP2: the splash's refusals and cooldown are untouched, and both ran on Rival_1 before any workaround;
            - SP6-SP9: no carrier stands in their spawn boxes. SP6's far spawn takes the carrier away with its rival, and SP8 spawns with none. Their renames are cosmetic, because keys are read from the replies;
            - session H: its DevHooks answer `dark` before any carrier code, and the only live-load change is a GetService;
            - session P: it builds no carrier. P1's 44, judged by the HUD label, is now the documented fallback;
            - U1 and U2;
            - every SP line that passed on the workaround path and sits inside the re-run rows is measured again, so it needs no separate re-run.
          - A miss in SPR is HIGH, for the luau-scripter.
       6. **computer-player calls:**
          - call SC after SPR passes, on the fixed build: "Splash and chase walkthrough (M5c2, cycle 18)" verbatim, with the updated hazard line. Nothing else in it changes. Its step 5 builds the carrier through the changed devRaidCarry, so an SC run on mirror 18a, if one ran, does not count;
          - calls H and T as planned.
>>>>>>> REPLACE

### F16 — Step 8 decisions.md: the group
<<<<<<< FIND
       - the anchored RivalCarrier, built before its grab;
=======
       - the anchored RivalCarrier, built before its grab, in DevNoCollide. That is a Studio-only collision group, registered at first use, that collides with no group. The engine forces an R15's torso CanCollide, and a CanCollide part ignores CanQuery (fix round 1);
>>>>>>> REPLACE

### F17 — Walkthrough hazard line
<<<<<<< FIND
- `Workspace.RivalCarrier`: it does not collide, so you can walk through it. That is expected.
=======
- `Workspace.RivalCarrier`: its parts are in DevNoCollide, a collision group that collides with nothing (fix round 1). You can walk through it, and that is expected. Step 7's route never needs to.
>>>>>>> REPLACE

=== DECISION SUMMARY ===
- **Root cause.** The engine turns CanCollide back on for the R15 RivalCarrier's UpperTorso and LowerTorso, even with `EvaluateStateMachine=false`. A CanCollide part ignores CanQuery, so the anchored torsos:
  - are physical obstacles, against Aiden's #7 and the walkthrough's hazard line;
  - are visible to every Default-group query. That includes rivalSpotBlocked, which is why SP3 and SP5 got `refused blocked`.
- **Decision (c): a Studio-only collision group `DevNoCollide`, plus excluding `_rivalCarrier.model` in rivalSpotBlocked.**
  - StealService.carrierGroupReady registers the group at the first RaidMe "carry", in Studio only.
  - It pairs the group as non-collidable with Default, itself and every registered group, then verifies each pair.
  - buildCarrier puts every part in the group.
  - devRaidCarry refuses (`refused carriergroup`) before any rig or grab if the setup fails.
  - Only StealService changes: 4 new top-level locals, headroom about +74.
- **Live:** inert. On a live server only `GetService("PhysicsService")` and two string constants run. Main and PlayerSchema are byte-identical, and there is no new remote.
- **Rejected:**
  - (b) alone;
  - setting CanCollide again, or on every Stepped;
  - destroying the Humanoid;
  - HumanoidStateType.Physics (ChangeState is on the grep list, and nothing documents that it works);
  - registering the group in Main (live-reachable);
  - dropping the carrier before the check.
- **Verifier findings folded:**
  - #1: the grep counts, scoped to StealService.
  - #2: the replication rationale is corrected, since Main's 7 groups are saved in the place, so boot registration proves nothing. The Client Dummy read is now decisive.
  - #3 and #6: the mirror-18a counterfactual is `pushers=16 seen=2 collide=2`.
  - #4 and #9: the 15 reading is minimized in U2, and shown but unfocused in SP.
  - #7: studio-front2.ps1 goes into the repo, with the exact background command.
  - #8: the hold chunk returns `wall=a..b`, and a capture outside that window is VOID.
  - #10: `under=` is a Rival_1 path prefix.
  - #11: the hold chunk is the capture's render gate.
  - #5 is folded in part (`DevNoCollide` is 2 hits) and rejected in part. `carrierGroupReady` is 3 hits, not 2, because FX2's comment "carrierGroupReady only" also matches. Finding #1 has it right.
- **Queries checked in mirror 18a:**
  - fixed: rivalSpotBlocked, CargoService.dropRay, ProjectileService's ball ray, GuideTrail's world rays and DeckFollow's ground ray;
  - unaffected: rackRay and placeCarrier's ray (both include the ship only), and BoardingService.standingOn (box math).
- **Re-run:**
  1. Game Master copies the tool.
  2. Fix.
  3. Mirror and gate.
  4. Reviewer (focus in F15).
  5. Playtester 1-8.
  6. Session SPR (SP0, SP1 without the capture, SP3, SP4, SP5, SP10).
  7. computer-player SC on the fixed build, then H and T.
- **What a verifier must read** (I have no Studio access, so I measured nothing):
  - SPR's SP1 Dummy read on the Server and the Client (the Client is decisive for runtime group replication, which this place has never measured), and the Walk-in read;
  - SP3's and SP5's SpawnRival replies;
  - the Edit reads before and after play: `DevNoCollide` is never registered in Edit.
- **Sources:**
  - https://create.roblox.com/docs/reference/engine/classes/BasePart#CanQuery
  - https://create.roblox.com/docs/reference/engine/classes/BasePart#CollisionGroup
  - https://create.roblox.com/docs/reference/engine/datatypes/RaycastParams#CollisionGroup
  - https://create.roblox.com/docs/reference/engine/datatypes/OverlapParams#CollisionGroup
  - https://create.roblox.com/docs/reference/engine/classes/PhysicsService
  - https://create.roblox.com/docs/workspace/collisions
  - https://devforum.roblox.com/t/2482315 (community report; SP1's read is the primary evidence)
- **Files:**
  - C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md
  - C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\src-mirror\ServerScriptService\Services\StealService.luau
  - C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\reports\cycle-018\gamemaster-sessions-sp.md
  - C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\reports\cycle-018\gamemaster-captures-u.md
  - C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\8f989eb9-4744-44a1-b0f1-c4c2a555b19c\scratchpad\studio-front2.ps1 (copy to T-Interactive/tools/)
  - Report path: gamemaster/reports/cycle-018/roblox-architect-fix1.md

=== WAITING ON AIDEN ===
- None. There is no price, descriptor, spend, universe or Studio UI action. PlayerSchema is byte-identical. The finding is Studio-only, and nothing live is exploitable.

PATCHES COMPLETE