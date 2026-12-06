=== CYCLE 14 PATCHES R2 ===

### M1 — Header: the cycle-11 web-check sentence (finding 25)
<<<<<<< FIND
No web check was run this cycle. Cycle 12
=======
No web check was run in cycle 11. Cycle 12
>>>>>>> REPLACE

### M2 — Voxel re-spec M5 line superseded (finding 25)
<<<<<<< FIND
  - The shore steps shrink to x ±(118..140), and the BankZone widens to 260.
=======
  - The shore steps shrink to x ±(118..140), and the BankZone widens to 260. (Superseded in cycle 14: the steps sit at x ±(120..140) with six stubs. The BankZone keeps its box, and the separate HarborSafeZone is the safe water.)
>>>>>>> REPLACE

### M3 — live_publish rule scoped to switch-on builds (finding 19)
<<<<<<< FIND
   - live_publish can be asked only after that test passes.
=======
   - live_publish of a build with the switch on can be asked only after that test passes. A build with the switch off is Harbor-only; that covers every build before M5g, v158 included. So the open live_publish ask (#30) stays valid for it, with the cycle-14 precondition Max Players <= 4 (WAITING ON AIDEN).
>>>>>>> REPLACE

### M4 — Rejected list points at a real file (finding 10)
<<<<<<< FIND
- **Rejected:** listed in the report's DECISION SUMMARY, and recorded in decisions.md at step 8:
=======
- **Rejected:** listed with reasons in gamemaster/reports/cycle-014/roblox-architect.md (DECISION SUMMARY), and recorded in decisions.md at step 8:
>>>>>>> REPLACE

### M5 — Service tree slice labels (finding 26)
<<<<<<< FIND
    CrewService             (ModuleScript) [M5]  crews, invites, CrewShipId
    StealService            (ModuleScript) [M5]  steal rules
=======
    CrewService             (ModuleScript) [M5d]  crews, invites, CrewShipId
    StealService            (ModuleScript) [M5c]  steal rules
>>>>>>> REPLACE

### M6 — Remotes tree slice labels (finding 26)
<<<<<<< FIND
    Crew_Invite             (RemoteEvent) [M5]
    Crew_Respond            (RemoteEvent) [M5]
    Crew_Splash             (RemoteEvent) [M5]
=======
    Crew_Invite             (RemoteEvent) [M5d]
    Crew_Respond            (RemoteEvent) [M5d]
    Crew_Splash             (RemoteEvent) [M5c]
>>>>>>> REPLACE

### M7 — Scripts Detail Main step 4 (finding 17)
<<<<<<< FIND
  4. Set the `ReplicatedStorage` attribute `ServerMode = Balance.World.DefaultServerMode`.
=======
  4. Set the `ReplicatedStorage` attribute `ServerMode`. From cycle 14 it comes from `MatchmakingRules.modeFor`, is fixed for the server's life, and `ServerModeReason` records why (Script Modifications, "Cycle 14", Main c). Before cycle 14 it was `Balance.World.DefaultServerMode`.
>>>>>>> REPLACE

### M8 — Scripts Detail DevHooks Respawn berth and Mode (finding 17)
<<<<<<< FIND
      - otherwise it calls `ShipRegistry.despawn(player)`, then `ShipRegistry.spawnFor(player)`, and returns the new ship's name or `"none"`.
=======
      - otherwise it calls `ShipRegistry.despawn(player)`, then `ShipRegistry.spawnFor(player)`, and returns the new ship's name or `"none"`.
    - [cycle 14] `"Respawn", playerName, berth?`: berth must be a whole number in 1..`World.BerthCount`, else `"bad berth"`, checked before the despawn. It is passed to spawnFor as the preferred berth, which is taken only when it is in the mode's order and free. The op then returns `"<ShipName> berth=<n>"`. `"Mode"` and `"Mode", x, z` are pure reads (Script Modifications, "Cycle 14", Main d-e).
>>>>>>> REPLACE

### M9 — Scripts Detail ShipRegistry init and spawnFor (finding 17)
<<<<<<< FIND
- `init()` warns in two cases:
  - `#CollectionService:GetTagged("Berth") ~= Balance.World.BerthCount`. That count is 4 in M1 and 8 from M5, in every ServerMode, because the map is the same place.
  - `#Balance.World.BerthOrder ~= Balance.World.BerthCount`.
- `spawnFor(player)`:
  1. Take the first free berth in `Balance.World.BerthOrder`. Each berth is a `Berth`-tagged Part, `Workspace.Map.HarborCove.Berth<N>.Bollard`, whose `Parent` is the Berth Model.
=======
- `init()` warns in these cases:
  - `#CollectionService:GetTagged("Berth") ~= Balance.World.BerthCount`. That count is 4 before cycle 14 and 8 from cycle 14 (M5a), in every ServerMode, because the map is the same place.
  - [cycle 14] a bad, repeated or pivot-less index in `World.HarborBerthOrder` or `World.OpenSeaBerthOrder`, `#OpenSeaBerthOrder ~= BerthCount`, or no SafeZone-tagged Part (Script Modifications, "Cycle 14", ShipRegistry d).
- `spawnFor(player)`:
  1. Take the first free berth in the mode's order: `World.HarborBerthOrder` in Harbor, `World.OpenSeaBerthOrder` in OpenSea (cycle 14). A preferred berth is taken only when it is in that order. Each berth is a `Berth`-tagged Part, `Workspace.Map.HarborCove.Berth<N>.Bollard`, whose `Parent` is the Berth Model.
>>>>>>> REPLACE

### M10 — Scripts Detail HudController filter (finding 17)
<<<<<<< FIND
hides a prompt unless `_cannon.inSparring`. The server refuses CannonPrompt and Fire outside the zone.
=======
hides a prompt unless `_cannon.fireZone`. From cycle 14 that is `inSparring` in Harbor mode, and your ship's `InSafeZone == false` in OpenSea. The server refuses CannonPrompt and Fire outside `CannonService.inCannonZone`.
>>>>>>> REPLACE

### M11 — Scripts Detail HudController refilter edge (finding 17)
<<<<<<< FIND
and the `_cannon.inSparring` edge. It never runs
=======
and the `_cannon.inSparring` or `_cannon.fireZone` edge. It never runs
>>>>>>> REPLACE

### M12 — Scripts Detail AiShipService init (findings 17, 22)
<<<<<<< FIND
- **init.** After every init, `task.defer` spawns `Ai.MaxShips` ships with `ShipRegistry.spawnAi("Sparring")`.
=======
- **init.** After every init, `task.defer` spawns `Ai.MaxShips` ships with `ShipRegistry.spawnAi("Sparring")`, in Harbor mode only. From cycle 14 an open-sea server spawns none (Script Modifications, "Cycle 14", AiShipService).
>>>>>>> REPLACE

### M13 — Data Flow Crew_Invite label (finding 26)
<<<<<<< FIND
| Crew_Invite [M5] |
=======
| Crew_Invite [M5d] |
>>>>>>> REPLACE

### M14 — Data Flow Crew_Respond label (finding 26)
<<<<<<< FIND
| Crew_Respond [M5] |
=======
| Crew_Respond [M5d] |
>>>>>>> REPLACE

### M15 — Config: split the shared cooldown row (finding 26)
<<<<<<< FIND
| RemoteCooldowns.Voyage_Request / Crew_Invite / Crew_Respond / Crew_Splash [M5] | number | 2 / 1 / 0.5 / 0.3 | RateLimiter | |
=======
| RemoteCooldowns.Voyage_Request [M5b] | number | 2 | RateLimiter (MatchmakingService) | |
| RemoteCooldowns.Crew_Invite / Crew_Respond [M5d] | number | 1 / 0.5 | RateLimiter (CrewService) | |
| RemoteCooldowns.Crew_Splash [M5c] | number | 0.3 | RateLimiter (StealService) | |
>>>>>>> REPLACE

### M16 — Config Crew label (finding 26)
<<<<<<< FIND
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5] |
=======
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5d] |
>>>>>>> REPLACE

### M17 — Config Steal level-gap label (finding 26)
<<<<<<< FIND
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5] |
=======
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5c] |
>>>>>>> REPLACE

### M18 — Config NewPlayer label (finding 26)
<<<<<<< FIND
| NewPlayer.ProtectedVoyages [M5] |
=======
| NewPlayer.ProtectedVoyages [M5c] |
>>>>>>> REPLACE

### M19 — Streaming Persistent count (findings 9, 21)
<<<<<<< FIND
`Persistent`: 35 parts (Shore 30 including ShoreCamera, Lighthouse 5).
=======
`Persistent`: 43 parts from cycle 14 (Shore 38 including ShoreCamera, BeachUnderPier2/3 and the six stubs; Lighthouse 5). Before cycle 14 it was 35 (Shore 30).
>>>>>>> REPLACE

### M20 — Course buoys CanQuery wording (finding 8)
<<<<<<< FIND
Float and Lamp: CanCollide false, CanQuery true (raycasts still see them).
=======
Float and Lamp: CanCollide false, CanQuery true. Spatial queries and plain raycasts still see them. ProjectileService's and DeckFollow's casts set RespectCanCollide, so cannonballs pass through them.
>>>>>>> REPLACE

### M21 — Shore clearances HarborBounds (finding 24)
<<<<<<< FIND
  - HarborBounds (x ±560, z -860..360, and z ≤ 160 beyond |x| 260) sits 240 studs inside the walls wherever there is open water behind it.
=======
  - HarborBounds is x ±560 and z -900..360 (z -860 before cycle 11), and z ≤ 160 beyond |x| 260. Wherever there is open water behind it, it sits 240 studs inside the walls on the west and east and 200 on the north. From cycle 14 OpenSeaBounds holds the same values until M5e.
>>>>>>> REPLACE

### M22 — "Pier1" is the existing Folder Pier (finding 13)
<<<<<<< FIND
- **HarborCove and Shore additions [M5a, cycle 14]**. Built in cycle 14: HarborCove +77, Shore +8, 85 parts, so Workspace goes from 221 to 306.
=======
- **HarborCove and Shore additions [M5a, cycle 14]**. Built in cycle 14: HarborCove +77, Shore +8, 85 parts, so Workspace goes from 221 to 306.
  - "Pier1" in this document is the existing Folder `HarborCove.Pier` (PierSection01..12). It keeps its name; Pier2 and Pier3 are new Folders beside it.
>>>>>>> REPLACE

### M23 — Stub build recipe (finding 14)
<<<<<<< FIND
  - The shore steps narrow, and six stubs are added (Shore block, key objects). 6 new parts.
=======
  - The shore steps narrow (Size and CFrame writes only), and six stubs are added (Shore block, key objects). 6 new parts.
    - Each stub is a clone of the same-numbered ShoreStep, then given its own Size, CFrame and Name, so it keeps the Shore settings: Anchored, CanCollide true, CanQuery true, SmoothPlastic, sand #E8D39A. CanTouch is false, as on every new part.
>>>>>>> REPLACE

### M24 — Apron reach, east and west edges (finding 30)
<<<<<<< FIND
So an open-sea ship cannot fire over the berths from outside the zone.
=======
So at the north edge an open-sea ship cannot fire over the berths from outside the zone. East and west, beyond the arms (|x| > 260), HarborBounds lets a ship sit at z ≤ 160. That is within reach of Berth6 and Berth8, and only the cove arms (tops 16 and 20) shield those berths. This is harmless in M5a, which has no player-ship damage. M5c adds that damage, so M5c re-proves this or widens the sides of the apron.
>>>>>>> REPLACE

### M25 — Tags CameraPoint slice label and count (finding 26)
<<<<<<< FIND
OpenSeaCamera [M5]) | Shore, HarborCove, BuoyCourse, SparringWaters [M2] (+TreasureIsle M4, +OpenSea M5) | 4 from M2 (3 before; +1 at M4, +1 at M5) |
=======
OpenSeaCamera [M5e]) | Shore, HarborCove, BuoyCourse, SparringWaters [M2] (+TreasureIsle M4, +OpenSea M5e) | 5 from M4 (4 in M2-M3, 3 before; +1 at M5e) |
>>>>>>> REPLACE

### M26 — Tags AiShip count (finding 22)
<<<<<<< FIND
| 0 in Edit; 1 at run time in M2; up to Ai.MaxShips = 2 (M5) |
=======
| 0 in Edit; 1 at run time on a Harbor server (Ai.MaxShips 1; up to 2 if M5f decides Convoy Day); none on an open-sea server (cycle 14) |
>>>>>>> REPLACE

### M27 — Tags ChestSpawn slice label (finding 26)
<<<<<<< FIND
| TreasureIsle (+isles M5) | 8 (+12) |
=======
| TreasureIsle (+isles M5e) | 8 (+12 at M5e) |
>>>>>>> REPLACE

### M28 — Tags BankZone slice label (finding 26)
<<<<<<< FIND
| HarborCove (+Outposts M5) | 1 (+2) |
=======
| HarborCove (+Outposts M5e) | 1 (+2 at M5e) |
>>>>>>> REPLACE

### M29 — ShipRegistry warn under 100 columns, first line (findings 1, 16)
<<<<<<< FIND
warn("ShipRegistry: bad or repeated berth " .. tostring(index) .. " in a berth order")
=======
warn("ShipRegistry: bad or repeated berth " .. tostring(index) .. " in an order")
>>>>>>> REPLACE

### M30 — ShipRegistry warn under 100 columns, second line (findings 1, 16)
<<<<<<< FIND
warn("ShipRegistry: Berth" .. index .. " has no Berth-tagged Bollard with a ShipPivot")
=======
warn("ShipRegistry: Berth" .. index .. " has no Berth-tagged Bollard or ShipPivot")
>>>>>>> REPLACE

### M31 — CannonService stale inSparring comment (finding 27)
<<<<<<< FIND
    - the header, the onCannonPrompt comment and the Fire comment (:198, "inside SparringWaters") say "the cannon zone" where they said SparringWaters.
=======
    - the header, the onCannonPrompt comment and the Fire comment (:198, "inside SparringWaters") say "the cannon zone" where they said SparringWaters.
    - the comment above `inSparring` (:79-80) becomes `-- The ship's HullRoot within Sparring.RadiusStuds (flat) of Sparring.Center: the Harbor-mode` / `-- cannon zone (inCannonZone). No cannon fire over the berths where new players spawn.`
>>>>>>> REPLACE

### M32 — HudController stale refreshInSparring comment (finding 27)
<<<<<<< FIND
  - EDGE CASES:
    - in Harbor, `fireZone == inSparring` on every frame
=======
    - e. The comment above `refreshInSparring` (:1787-1788) becomes `-- [M2] Your ship inside SparringWaters (flat distance), and [cycle 14] the InSparringOnly` / `-- filter's fireZone: either edge refreshes the GateArrow and refilters.`
  - EDGE CASES:
    - in Harbor, `fireZone == inSparring` on every frame
>>>>>>> REPLACE

### M33 — Script Modifications (ShipRegistry): steps 1 and 3 and the init check (finding 15)
<<<<<<< FIND
    - Step 1 takes the first free berth in `World.BerthOrder`. The OpenSea cap counts only ships with `OwnerUserId ~= 0`.
    - Step 3 sets `OwnerOnly` on the ClimbPrompts by ServerMode. Step 4 writes `NamePlate.NameGui.NameLabel`.
    - The init check reads `World.BerthCount` and `#World.BerthOrder`.
=======
    - Step 1 takes the first free berth in the mode's order: `World.HarborBerthOrder` or `World.OpenSeaBerthOrder` (cycle 14). The OpenSea cap counts only ships with `OwnerUserId ~= 0`.
    - Step 3 sets `OwnerOnly` on the ClimbPrompts by ServerMode. Step 4 writes `NamePlate.NameGui.NameLabel`.
    - The init check reads `World.BerthCount` and both berth orders (cycle 14).
>>>>>>> REPLACE

### M34 — Script Modifications (ShipRegistry): READS (finding 15)
<<<<<<< FIND
Balance.World.BerthCount, Balance.World.BerthOrder, Balance.Server.OpenSeaMaxShips [M5]
=======
Balance.World.BerthCount, Balance.World.HarborBerthOrder, Balance.World.OpenSeaBerthOrder [cycle 14], Balance.Server.OpenSeaMaxShips [M5]
>>>>>>> REPLACE

### M35 — W1 proves placement, Anchored and CanTouch of the new pieces (findings 3, 20)
<<<<<<< FIND
table.insert(out, "steps " .. table.concat(steps, " "))
       local params = OverlapParams.new()
=======
table.insert(out, "steps " .. table.concat(steps, " "))
       local newParts, loose = 0, 0
       local function scan(root: Instance?)
       	if not root then return end
       	local list = root:GetDescendants()
       	table.insert(list, root)
       	for _, d in list do
       		if d:IsA("BasePart") then
       			newParts += 1
       			if not d.Anchored or d.CanTouch then loose += 1 end
       		end
       	end
       end
       for _, name in { "Pier2", "Pier3", "HarborSafeZone", "Berth5", "Berth6", "Berth7", "Berth8", "LampPost5", "LampPost6", "LampPost7", "LampPost8" } do
       	scan(cove:FindFirstChild(name))
       end
       for _, name in { "BeachUnderPier2", "BeachUnderPier3", "ShoreStubWest1", "ShoreStubWest2", "ShoreStubWest3", "ShoreStubEast1", "ShoreStubEast2", "ShoreStubEast3" } do
       	scan(shore:FindFirstChild(name))
       end
       table.insert(out, string.format("new=%d loose=%d", newParts, loose))
       local placeBad = {}
       for _, spec in { { "Pier2", 80 }, { "Pier3", -80 } } do
       	local folder = cove:FindFirstChild(spec[1])
       	if not folder or #folder:GetChildren() ~= 6 then table.insert(placeBad, spec[1] .. ":count") end
       	for k = 1, 6 do
       		local s = folder and folder:FindFirstChild(string.format("PierSection%02d", k))
       		local at = Vector3.new(spec[2], 0, 178 + 12 * (k - 1))
       		if not (s and s:IsA("Model") and (s:GetPivot().Position - at).Magnitude < 0.01) then
       			table.insert(placeBad, spec[1] .. "." .. k)
       		end
       	end
       end
       for _, spec in { { 5, 69 }, { 6, 91 }, { 7, -69 }, { 8, -91 } } do
       	local l = cove:FindFirstChild("LampPost" .. spec[1])
       	if not (l and l:IsA("Model") and (l:GetPivot().Position - Vector3.new(spec[2], 4, 238)).Magnitude < 0.01 and l:FindFirstChild("LampLight", true)) then
       		table.insert(placeBad, "LampPost" .. spec[1])
       	end
       end
       for _, spec in { { 2, 80 }, { 3, -80 } } do
       	local b = shore:FindFirstChild("BeachUnderPier" .. spec[1])
       	if not (b and b:IsA("BasePart") and b.Size == Vector3.new(24, 51, 6) and (b.Position - Vector3.new(spec[2], -22.5, 244)).Magnitude < 0.01) then
       		table.insert(placeBad, "BeachUnderPier" .. spec[1])
       	end
       end
       table.insert(out, "placed=" .. (if #placeBad == 0 then "ok" else table.concat(placeBad, ",")))
       local params = OverlapParams.new()
>>>>>>> REPLACE

### M36 — W1 expected line (finding 3)
<<<<<<< FIND
East3=130,20/40,4 | lanes=clear`.
=======
East3=130,20/40,4 | new=85 loose=0 | placed=ok | lanes=clear`.
       - `placed=` names a misplaced or miscounted piece (a Pier2/Pier3 section, LampPost5-8 or its LampLight, BeachUnderPier2/3). A `loose` above 0 means a new part has Anchored false or CanTouch true. Both are world-builder misses. On today's build (before step 1) the chunk reads `new=0 loose=0 | placed=Pier2:count,…`.
>>>>>>> REPLACE

### M37 — Helpers lifecycle, install side (finding 7)
<<<<<<< FIND
(after the reviewer's PASS). Install the helpers and verify that `ServerStorage.AgentHelpers` holds both modules.
=======
(after the reviewer's PASS). Install the helpers and verify that `ServerStorage.AgentHelpers` holds both modules. They stay installed through step 7 (playtester Test 8, calls H and O).
>>>>>>> REPLACE

### M38 — O5 transport, O5a and O5b with the restoring force-hold (findings 2, 12, 18)
<<<<<<< FIND
       - O5, the cannon zone at the berth. Before O5, arm the ball watcher (Server). Then, aboard, run `AgentControl.teleport("<name>", hull.CFrame:PointToWorldSpace(Vector3.new(-5.5, 8, -5)))`, the CannonPort1 stand point. This is a reported transport.
         - a. The Cannon prompt read shows `CannonPort1=false` and all four `=false` (the HUD filter: safe water). Run the force-hold. After 2 s the Sea snippet reads `atCannon=false`: the server refused, through `CannonService.inCannonZone`.
         - b. On the Server, move the apron away: `workspace.Map.HarborCove.HarborSafeZone.CFrame = CFrame.new(0, 52, 5000)` (play datamodel only).
           - Within 1 s: `inSafe=false`, and the prompt read shows `CannonPort1=true` (the filter follows InSafeZone).
           - Hold the prompt with InputHoldBegin/End and no force: `atCannon=true`, then `loaded=true` within 2 s. Note `ballsFired`.
=======
       - O5, the cannon zone at the berth. Before O5, arm the ball watcher (Server). Then, from the pier (not seated), run `AgentControl.teleport("<name>", hull.CFrame:PointToWorldSpace(Vector3.new(-5.5, 8, -5)))`. That is the CannonPort1 stand point on your Berth1 ship, the same point walkthrough step 6 walks to, inside the CannonPrompt's reach. It is a reported transport, and it is also the boarding: CannonService.onCannonPrompt checks reach, not AboardShipId. Wait 2 s after every teleport before any hold.
         - a. The Cannon prompt read shows all four `=false` (the HUD filter: safe water). Run the force-hold (`FORCE = true`). It returns `was=false`, and it puts the prompt back to `Enabled = false` afterwards. After 2 s the Sea snippet reads `atCannon=false`: the server refused, through `CannonService.inCannonZone`.
         - b. On the Server, move the apron away: `workspace.Map.HarborCove.HarborSafeZone.CFrame = CFrame.new(0, 52, 5000)` (play datamodel only).
           - Within 1 s: `inSafe=false`, and the prompt read shows all four `=true`. The filter follows InSafeZone: the force-hold left no prompt enabled.
           - From the same point, run the force-hold with `FORCE = false`, which is a plain hold. It returns `was=true`, and the Sea snippet reads `atCannon=true`, then `loaded=true` within 2 s. Note `ballsFired`.
>>>>>>> REPLACE

### M39 — O5d second refusal (finding 18)
<<<<<<< FIND
         - d. LeaveCannon (the Fire snippet with `LeaveCannon`): `atCannon=false`.
=======
         - d. LeaveCannon (the Fire snippet with `LeaveCannon`): `atCannon=false`. Then, with the apron back at (0, 52, 120), run the O5 teleport to the CannonPort1 stand point again. Wait 2 s, then run the force-hold (`FORCE = true`). It returns `was=false`, and after 2 s the Sea snippet still reads `atCannon=false`. O5b's hold seated you from this same point, so this second refusal comes from the zone, not from a dropped hold.
>>>>>>> REPLACE

### M40 — O5d miss owner (finding 18)
<<<<<<< FIND
     - A miss is HIGH: for the luau-scripter in O1-O2 and O4-O6; for the world-builder on a berth pivot (O3) or a zone read (O4).
=======
     - A miss is HIGH: for the luau-scripter in O1-O2 and O4-O6 (O5d included); for the world-builder on a berth pivot (O3) or a zone read (O4).
>>>>>>> REPLACE

### M41 — Playtester Test 2 (finding 29)
<<<<<<< FIND
     - **Test 3:** 7 remotes, unchanged.
=======
     - **Test 2:** MatchmakingRules holds `modeFor`, with no require, engine call or yield. The 7 changed scripts keep `--!strict`, with no TODO and no deprecated `wait(` or `spawn(`.
     - **Test 3:** 7 remotes, unchanged.
>>>>>>> REPLACE

### M42 — Playtester Test 4 placement and Test 5 (findings 3, 20, 29)
<<<<<<< FIND
       - the ShoreStep and ShoreStub sizes;
       - 1 SpawnLocation, unchanged.
     - **Test 6:**
=======
       - the ShoreStep and ShoreStub sizes;
       - the Pier2/Pier3 section pivots (±80, 0, 178..238), LampPost5-8 with their LampLights, and BeachUnderPier2/3 (W1 `placed=ok`);
       - all 85 new parts Anchored with CanTouch false (W1 `new=85 loose=0`);
       - 1 SpawnLocation, unchanged.
     - **Test 5:** UI unchanged: no new ScreenGui, button, label or TextBox.
     - **Test 6:**
>>>>>>> REPLACE

### M43 — Playtester Test 7 (finding 29)
<<<<<<< FIND
     - **Test 8:** with no Dev attribute
=======
     - **Test 7:** 306 Workspace parts, under the 320 slice. Content and the kid-safety greps are unchanged, and there is no new text channel.
     - **Test 8:** with no Dev attribute
>>>>>>> REPLACE

### M44 — Call H is the regression, not the proof (finding 6)
<<<<<<< FIND
       - It proves the course with non-colliding buoys, and the Harbor cannon rule.
=======
       - It is the regression for the course with non-colliding buoys and for the Harbor cannon rule. W1's `courseBuoysColliding=0` is the proof of the change.
>>>>>>> REPLACE

### M45 — Call H pin-read triage and prompt contents (findings 5, 28)
<<<<<<< FIND
After any call whose result reads `recoveries` above 0, the computer-player runs the pin read (Server) at once and reports its output. A course-buoy name in it is HIGH for the world-builder; any other name goes to the architect as a note.
=======
After any call whose result reads `recoveries` above 0, the computer-player runs the pin read (Server) at once and reports its output. A course-buoy name in it is HIGH for the world-builder. A ShoreStub or ShoreStep name is HIGH for the architect (cycle-14 geometry beside the Berth1/2 and Berth6/8 lanes). Any other name goes to the architect as a note.
       - The Game Master passes the pin read (Open Sea foundations walkthrough) verbatim in call H's prompt.
>>>>>>> REPLACE

### M46 — Call O ball watcher permission (findings 4, 28)
<<<<<<< FIND
clears both after `PLAY SESSION STOPPED: yes`.
=======
clears both after `PLAY SESSION STOPPED: yes`.
       - The call's prompt names the ball watcher as the computer-player's one permitted instrument write, and passes it verbatim.
>>>>>>> REPLACE

### M47 — Step 8: uninstall helpers before D0 (finding 7)
<<<<<<< FIND
- re-run D0: `parts=306 prompts=28
=======
- run scripts/Uninstall.luau (Edit) and verify `ServerStorage.AgentHelpers` is gone, then re-run D0: `parts=306 prompts=28
>>>>>>> REPLACE

### M48 — Step 8 W1 reference (finding 3)
<<<<<<< FIND
       - W1 reads `lanes=clear` and `courseBuoysColliding=0`;
=======
       - W1 reads `courseBuoysColliding=0`, `new=85 loose=0`, `placed=ok` and `lanes=clear`;
>>>>>>> REPLACE

### M49 — next_planned: keep the doc-sync row (finding 11)
<<<<<<< FIND
     - **next_planned:**
       - Drop these rows whole:
=======
     - **next_planned:**
       - Keep the "Doc sync (architect, cycle 13 follow-ups)" row unchanged: M5a folds none of it.
       - Drop these rows whole:
>>>>>>> REPLACE

### M50 — decisions.md Rejected entry (finding 10)
<<<<<<< FIND
       - Rejected: listed in this report's DECISION SUMMARY.
=======
       - Rejected (with reasons from gamemaster/reports/cycle-014/roblox-architect.md, DECISION SUMMARY): floating the rack on an open-sea sink; avatar knockback; reusing the pickup order for the grab (originUserId stays the victim's); releasing the lock before a teleport; tagging the BankZone as the SafeZone; a runtime SetServerMode DevHook; routing as the first slice.
>>>>>>> REPLACE

### M51 — Part Budget AI ships row (finding 22)
<<<<<<< FIND
| 2 x 180 (Ai.MaxShips 2 from M5; an AI ship carries no emblem, so 179 fits) |
=======
| 2 x 180 (budgeted for Ai.MaxShips up to 2, M5f's Convoy Day decision; from cycle 14 practice ships are Harbor-mode only; an AI ship carries no emblem, so 179 fits) |
>>>>>>> REPLACE

### M52 — Walkthrough preamble: call H is the regression (finding 6)
<<<<<<< FIND
which proves the course with non-colliding buoys (`recoveries=0` on every gate steer);
=======
which is the regression for the course with non-colliding buoys (`recoveries=0` on every gate steer; W1's `courseBuoysColliding=0` is the proof of the change);
>>>>>>> REPLACE

### M53 — M1 hazards pin-read triage (finding 5)
<<<<<<< FIND
On a recovery, run the pin read (Open Sea foundations walkthrough). A course-buoy name in it is HIGH for the world-builder.
=======
On a recovery, run the pin read (Open Sea foundations walkthrough). A course-buoy name in it is HIGH for the world-builder. A ShoreStub or ShoreStep name is HIGH for the architect (cycle-14 geometry beside the Berth1/2 and Berth6/8 lanes). Any other name goes to the architect as a note.
>>>>>>> REPLACE

### M54 — Call O setup: who runs the ball watcher (findings 4, 28)
<<<<<<< FIND
- right after join, before step 1, whoever started the session runs the ball watcher (Server) once;
=======
- right after join, before step 1, the computer-player runs the ball watcher (Server) once and reports its `watching 0` line. The computer-player starts and stops this session itself. The watcher is a designed drill instrument, and it is the only write in this call beyond play input and the steering transport. It writes only the ServerStorage attribute `DrillBalls` and one ChildAdded connection in the play datamodel, and stopping play discards both;
>>>>>>> REPLACE

### M55 — Force-hold header (finding 2)
<<<<<<< FIND
Force-hold (Client; Game Master drill O5a only).
=======
Force-hold (Client; Game Master drills O5a, O5b and O5d only; `FORCE = false` makes it a plain hold).
>>>>>>> REPLACE

### M56 — Force-hold FORCE flag (finding 2)
<<<<<<< FIND
local prompt
for _, d in workspace.Ships["Ship_" .. lp.UserId].CannonPort1:GetDescendants() do
=======
local FORCE = true -- O5a and O5d; set false for O5b's plain hold
local prompt
for _, d in workspace.Ships["Ship_" .. lp.UserId].CannonPort1:GetDescendants() do
>>>>>>> REPLACE

### M57 — Force-hold restores Enabled (finding 2)
<<<<<<< FIND
local was = prompt.Enabled
prompt.Enabled = true
prompt:InputHoldBegin()
task.wait(prompt.HoldDuration + 0.1)
prompt:InputHoldEnd()
return "was=" .. tostring(was)
=======
local was = prompt.Enabled
if FORCE then prompt.Enabled = true end
prompt:InputHoldBegin()
task.wait(prompt.HoldDuration + 0.1)
prompt:InputHoldEnd()
if FORCE then prompt.Enabled = was end -- leave the HUD filter's state untouched
return "was=" .. tostring(was)
>>>>>>> REPLACE

### M58 — Call H triage in the walkthrough (finding 5)
<<<<<<< FIND
- On any recovery, the computer-player runs the pin read at once. A course-buoy name in its output is HIGH for the world-builder; any other name goes to the architect as a note.
=======
- On any recovery, the computer-player runs the pin read at once. A course-buoy name in its output is HIGH for the world-builder. A ShoreStub or ShoreStep name is HIGH for the architect (cycle-14 geometry beside the Berth1/2 and Berth6/8 lanes). Any other name goes to the architect as a note.
>>>>>>> REPLACE

### M59 — Risk: buoys no longer collide (findings 6, 8)
<<<<<<< FIND
  - This reverses cycle 4's pin-by-design. The GateTriggers still count gates, and raycasts still see the buoys.
  - Proof: call H, with `recoveries=0` and the pin read on any recovery.
=======
  - This reverses cycle 4's pin-by-design. The GateTriggers still count gates, spatial queries still see the buoys, and cannonballs pass through them.
  - Proof: W1 `courseBuoysColliding=0`. Regression: call H, with `recoveries=0` and the pin read on any recovery.
>>>>>>> REPLACE

### M60 — Risk: part budget stale counts (findings 21, 22)
<<<<<<< FIND
    - Persistent streaming for only 35 parts;
    - `OpenSeaMaxShips = 8` with Pier1-3, `Ai.MaxShips = 2`, and a 246 reserve (252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11's IsleLanding, 257 before cycle 9).
=======
    - Persistent streaming for only 43 parts (35 before cycle 14);
    - `OpenSeaMaxShips = 8` with Pier1-3; `Ai.MaxShips` 1, up to 2 if M5f's Convoy Day decides (budgeted at 2); and a 210 reserve (246 before cycle 14, 252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11's IsleLanding, 257 before cycle 9).
>>>>>>> REPLACE

### M61 — Risk: harbor lanes berth orders (finding 23)
<<<<<<< FIND
  - `World.BerthOrder` fills 1, 2, 3, 4 in M1 (Harbor servers are solo, so only Berth1 is used live). From M5 it fills 1, 2, 5, 6, 7, 8, 3, 4, so up to 6 ships share no lane.
=======
  - `World.HarborBerthOrder` fills 1, 2, 3, 4 on a Harbor server (every live server until M5g; up to 4 players, Pier1 only). `World.OpenSeaBerthOrder` fills 1, 2, 5, 6, 7, 8, 3, 4 (cycle 14), so up to 6 open-sea ships share no lane.
>>>>>>> REPLACE

### M62 — Risk: OpenSeaBounds now vs M5e (finding 24)
<<<<<<< FIND
  - M5: OpenSeaBounds sits 200 studs inside the M5 walls on the west, east and north, and uses the same south cap.
=======
  - M5e: OpenSeaBounds sits 200 studs inside the M5e walls on the west, east and north, and uses the same south cap. From cycle 14 until M5e it equals HarborBounds.
>>>>>>> REPLACE

### M63 — Mobile Checklist reserve (finding 22)
<<<<<<< FIND
including a 246 reserve (252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11)
=======
including a 210 reserve (246 before cycle 14, 252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11)
>>>>>>> REPLACE

### M64 — WAITING ON AIDEN: #30 stays valid (finding 19)
<<<<<<< FIND
For Aiden's information (not a gate yet):
- The live multi-account friends and teleport test is M5g's gate. It runs on the Private stage in a build with the open-sea switch on, and only a pass lets live_publish be asked.
=======
For Aiden's information (not a gate yet):
- The open live_publish ask #30 (v158, Harbor-only) is unchanged. The Max Players <= 4 addendum above is its precondition.
- The live multi-account friends and teleport test is M5g's gate. It runs on the Private stage in a build with the open-sea switch on, and only a pass lets live_publish of such a build be asked.
>>>>>>> REPLACE

=== DECISION SUMMARY R2 ===
Basis: I have no Studio access. Studio facts rely on the verifiers' quoted reads: the clone-source pivots, the StyLua runs and the Studio compile of the W1 block. I checked the patched document, gamemaster/src-mirror (CannonService:79-80, HudController:1449-1460 and :1787-1788, the RespectCanCollide lines), state.json #30 and the cycle-014 report files myself.
1. FOLD (M29, M30): the two warn lines are over 100 columns. I used finding 16's shorter one-line text rather than the wrapped form, so the claim at 5850 holds as written. The message prefix `ShipRegistry:` is unchanged, and H4 greps only that prefix.
2. FOLD (M38, M55-M57): confirmed in the mirror that applyFilter re-enables only prompts it hid, so the unrestored force left CannonPort1 enabled and O5b could pass with a broken filter. The chunk now restores `was`, O5a expects `was=false`, and O5b checks all four prompts and uses FORCE=false.
3. FOLD (M35, M36, M42, M48): W1 now checks placement plus Anchored and CanTouch on all 85 new parts. I checked the count: 18+18+1+28+12 in the cove plus 8 on the shore is 85. The inner `want` is renamed `at` so it does not shadow the berth table.
4. FOLD (M46, M54): the computer-player owns the session, so the watcher is named as its one permitted instrument write. I did not use the finding's "only non-input chunk apart from the steering chunk" wording: the Sea snippet and the prompt read are chunks too, so the text says "only write".
5. FOLD (M45, M53, M58): the stubs are 1 stud from the Berth1/2 lanes, so a stub or step name in a pin read is HIGH for the architect.
6. FOLD (M44, M52, M59): call H is the regression, and W1 `courseBuoysColliding=0` is the proof.
7. FOLD (M37, M47): the helpers stay installed through step 7 and are uninstalled before the step-8 D0.
8. FOLD (M20, M59): confirmed RespectCanCollide = true at ProjectileService.luau:184 and DeckFollow.client.luau:52.
9. FOLD (M19): merged with 21.
10. FOLD (M4, M50): the round-1 report exists at gamemaster/reports/cycle-014/roblox-architect.md and has a DECISION SUMMARY (line 2048). Both references now point there.
11. FOLD (M49).
12. FOLD (M38): the teleport from the pier is the boarding. I dropped the unverified "4 studs from its CannonSeat" figure and kept "inside the CannonPrompt's reach", the same point walkthrough step 6 uses.
13. FOLD (M22).
14. FOLD (M23): I dropped the "taken before the resize" order; Size, CFrame and Name are set after the clone either way. Shore CanTouch false matches the Shore block (4890).
15. FOLD (M33, M34).
16. FOLD (M29, M30): the chosen fix for finding 1.
17. FOLD (M7, M8, M9, M10, M11, M12): Scripts Detail now matches Script Modifications. The Respawn line also says an out-of-order preferred berth falls back (edge case at 6073).
18. FOLD (M38, M39, M40), with one change. I could not find a "#32" about dropped holds in luau-notes.md; I folded the finding anyway because the ambiguity is real. O5a and O5d now wait 2 s after each teleport. O5d's second refusal comes from the same point where O5b's hold succeeded.
19. FOLD (M3, M64): confirmed #30 is an open live_publish ask since 2026-09-29. I put the #30 note under "For Aiden's information" rather than as a bare bullet under the gate entries, so the Game Master does not parse it as a new gate.
20. FOLD (merged into 3; M35, M42): duplicate of finding 3. Its z formula 166+12k equals 178+12(k-1). I used finding 3's block because it also checks Anchored and CanTouch.
21. FOLD (M19, M60).
22. FOLD (M26, M51, M60, M63): Config 4223 says Ai.MaxShips 1, with M5f deciding a second.
23. FOLD (M61).
24. FOLD (M21, M62): the north margin is 200 studs since cycle 11 (-900 against the wall at -1101), so M21 says 240 on the west and east and 200 on the north.
25. FOLD (M1, M2).
26. FOLD (M5, M6, M13-M18, M25, M27, M28). I also moved the Data Flow Crew_Invite and Crew_Respond rows and the Crew config row to M5d, which the finding did not list. CameraPoint's count now reads 5 from M4, matching D0's CameraPoint=5.
27. FOLD (M31, M32): the mirror comments are at CannonService:79-80 and HudController:1787-1788 (the finding said 1786-1787). These are comment-only changes, and StyLua-safe.
28. FOLD (M45, M46, M54).
29. FOLD (M41, M42, M43).
30. FOLD (M24): harmless in M5a; M5c re-proves it.
Slice limits unchanged: dark on live servers, +85 parts (306), 1 new script, 0 remotes, no schema or Content change.

=== WAITING ON AIDEN ===
- None new in R2. The round-1 entry stands unchanged in the patched document: { "gate": "studio_ui", "ask": "Server size, an addendum to #9 (no action while HOLD FAST stays Private): until the open sea is switched on for the public (after your live friends test in M5g), every server is a harbor with 4 berths, so Game Settings > Places > Max Players must be 4 or less before any public launch, or a 5th player gets no ship; once the open sea is on, 8 (one ship per berth) is the recommendation, and more only when crews can seat the extra players. A survey's read-only Studio read showed Players.MaxPlayers 60.", "since": "2026-09-30" }
- The open live_publish ask #30 (v158) stays as it is, with Max Players <= 4 as its precondition.

PATCHES COMPLETE