=== CYCLE 9 DELTA PATCHES ===

### N1 — Overview: the win patches your ship; after that, water can sink you only in a duel you started (findings 1, 29)
<<<<<<< FIND
- Water is capped at 0.8 until your fight is complete, so the first fight never sinks you by water.
=======
- Water is capped at 0.8 until your fight is complete, so the first fight never sinks you by water.
- When you win, the crew patches your ship: holes and water go to 0 and health to full (HullService.onFightComplete).
- After that, water can sink you only during a duel you started: the practice ship is provoked against you (cycle 9 delta).
>>>>>>> REPLACE

### N2 — Main: register the AiShips collision group (finding 13)
<<<<<<< FIND
  - **Step 2.** Also register `Cannonballs` and `SinkingShips`, and set these pairs non-colliding:
=======
  - **Step 2.** Also register `Cannonballs`, `SinkingShips` and `AiShips` (cycle 9 delta), and set these pairs non-colliding:
>>>>>>> REPLACE

### N3 — Main: the AiShips pairs (finding 13)
<<<<<<< FIND
    - SinkingShips with Characters, LocalCharacter, Ships, SinkingShips and Gangplanks.
=======
    - SinkingShips with Characters, LocalCharacter, Ships, SinkingShips and Gangplanks.
    - AiShips with Ships, AiShips, Characters, LocalCharacter, Gangplanks and SinkingShips (cycle 9 delta). AiShips keeps colliding with Default and Cannonballs.
>>>>>>> REPLACE

### N4 — Require graph: add the TutorialService → HullService edge (finding 29)
<<<<<<< FIND
    - HullService reaches CannonService and AiShipService only through its `onHit`, `onSinking` and `onSunk` listeners.
=======
    - HullService reaches CannonService and AiShipService only through its `onHit`, `onSinking` and `onSunk` listeners.
    - TutorialService → HullService, for onFightComplete (cycle 9 delta). HullService never requires TutorialService, so there is still no cycle.
>>>>>>> REPLACE

### N5 — spawnAi: AI ships use the AiShips group (finding 13)
<<<<<<< FIND
  - Steps 5-6 are as in spawnFor.
=======
  - Steps 5-6 are as in spawnFor, with one exception: every BasePart's CollisionGroup is `AiShips`, not `Ships` (cycle 9 delta; Main registers the group).
    - AiShips does not collide with Ships, AiShips, Characters, LocalCharacter, Gangplanks or SinkingShips. It keeps colliding with Default and Cannonballs.
    - Why: each client's LocalCharacter collides with `Ships`. A patrolling practice ship that sweeps through a player's ship would shove a standing character on that player's client, and could push them overboard.
    - Balls still hit the practice ship, and the map still stops it. On a sink, SinkingShips replaces the group as before.
>>>>>>> REPLACE

### N6 — adoptPart: use the ship's own group (finding 13)
<<<<<<< FIND
     - set `CollisionGroup "Ships"`, `Massless true`, `CanTouch false`;
=======
     - set `CollisionGroup` to the ship's group: `"AiShips"` when `OwnerUserId == 0`, else `"Ships"` (cycle 9 delta). Also set `Massless true` and `CanTouch false`;
>>>>>>> REPLACE

### N7 — ShipRegistry: new despawnAi (findings 2, 45)
<<<<<<< FIND
  - `getShip(player)`, `getShipById(id)` (player and, from M2, AI ships), `getOwner(ship)` (nil for AI ships), and `getAiShips(): { Model }` [M2].
=======
  - `getShip(player)`, `getShipById(id)` (player and, from M2, AI ships), `getOwner(ship)` (nil for AI ships), and `getAiShips(): { Model }` [M2].
  - `despawnAi(ship)` [M2, cycle 9 delta] mirrors `despawn(player)` (ShipRegistry.luau:336-343): it calls `release(ship)` synchronously, then `ship:Destroy()`.
    - release disconnects the Destroying hook. So `_aiShips[ship]` is already clear when the caller's next `spawnAi` looks for a free index, under Deferred and Immediate signal behaviour alike.
    - Every deliberate AI destroy uses it: AiShipService's approach timeout and the end of HullService's settle.
    - A bare `ship:Destroy()` followed by `spawnAi` in the same thread finds no free index under Deferred signals (Ai.MaxShips 1) and returns nil.
>>>>>>> REPLACE

### N8 — sinkDespawn: retry once if the respawn fails (finding 10)
<<<<<<< FIND
    - sets `_respawnThreads[owner] = task.delay(respawnSeconds, …)`. That thread clears the hold, calls `spawnFor(owner, berth)` if the owner is still in the game, and fires the `onShipRespawned(player, ship)` listeners.
=======
    - sets `_respawnThreads[owner] = task.delay(respawnSeconds, …)`. That thread clears the hold, calls `spawnFor(owner, berth)` if the owner is still in the game, and fires the `onShipRespawned(player, ship)` listeners.
    - If `spawnFor` returns nil (template missing, or a listener error and abortSpawn), the thread warns, holds the berth for the owner again and retries once after `Sink.RespawnSeconds` (cycle 9 delta).
      - The retry is a new `_respawnThreads[owner]`, so despawn still cancels it.
      - After a second nil it sends `Ui_Notify(HarborFull)` and clears the hold, so the berth is never held forever.
>>>>>>> REPLACE

### N9 — ShipController: an AttachedShips attribute for Test 8 (finding 35)
<<<<<<< FIND
  - `count(): number`: the number of attached ships, for the playtester's leak check.
=======
  - `count(): number`: the number of attached ships.
    - It also writes `Workspace.Ships:SetAttribute("AttachedShips", n)` on every attach and detach (cycle 9 delta).
    - Why: a require from `execute_luau` runs in the MCP's own VM, which caches modules separately (luau-notes, KNOWN GOTCHAS). The playtester's leak check therefore reads the attribute, never `count()`.
>>>>>>> REPLACE

### N10 — BoardingService: refuse every entry point on a Sinking ship (finding 6)
<<<<<<< FIND
  - `isAboard(player, ship)` returns false at once when `ship:GetAttribute("Sinking") == true`. A character inside a settling hull's AboardVolume is in the water: InWater is true, and the usual ReturnButton rules apply.
=======
  - `isAboard(player, ship)` returns false at once when `ship:GetAttribute("Sinking") == true`. A character inside a settling hull's AboardVolume is in the water: InWater is true, and the usual ReturnButton rules apply.
  - Every entry point refuses a Sinking ship (cycle 9 delta), matching the Ship_ReturnRequest guard (BoardingService.luau:355):
    - `onClimbPrompt`, after its rate limit and guard: `if ship:GetAttribute("Sinking") == true then return end`;
    - `onBoardPrompt`, right after its ship lookup;
    - `boardTo` itself, as a backstop.
    - Why: a swimmer beside a settling hull passes the climb test easily, because HullRoot sinks 7 studs. They would then loop: placed on a deck that no longer collides, and dropped back into the water.
>>>>>>> REPLACE

### N11 — HelmService.forceRelease: always clear an occupant (finding 4)
<<<<<<< FIND
  - `forceRelease(ship)`: if the helm is claimed, it calls `releaseHelm(ship)` first (claim cleared, attributes cleared, deferred hand-back, never placed), then unseats HelmSeat. With no helmsman it does nothing. HullService calls it when a sink starts.
=======
  - `forceRelease(ship)`: HullService calls it when a sink starts.
    - If the helm is claimed, it first calls `releaseHelm(ship)`: the claim and attributes are cleared, the hand-back is deferred, and the character is never placed.
    - Then, claimed or not, it destroys `HelmSeat.SeatWeld` whenever `HelmSeat.Occupant ~= nil` (cycle 9 delta).
    - For an unclaimed occupant (the refused-Sit window) it also queues `handBack(Players:GetPlayerFromCharacter(HelmSeat.Occupant.Parent))` when that returns a player. That occupant no longer rides the sinking hull and gets destroyed with it.
>>>>>>> REPLACE

### N12 — TutorialService: the crew patches the ship at FightComplete (finding 29)
<<<<<<< FIND
    - Past the last row, `FightComplete = true`.
=======
    - Past the last row, `FightComplete = true`. In the same tick it calls `pcall(HullService.onFightComplete, player)`: the crew patches her (cycle 9 delta).
>>>>>>> REPLACE

### N13 — HudController: pass the mirrored prompt to GuideView (finding 15)
<<<<<<< FIND
  - It then calls `GuideView.start({ hud, getOwnShip, getActionPromptName, getRaisingUntil, onActiveChanged })` in pcall; a throw warns once and drops the guide. Until the guide has started, the refresh calls below are no-ops.
=======
  - It then calls `GuideView.start({ hud, getOwnShip, getActionPromptName, getRaisingUntil, onActiveChanged, getActionPrompt })` in pcall; a throw warns once and drops the guide. Until the guide has started, the refresh calls below are no-ops.
    - `getActionPrompt` (cycle 9 delta) is written inline in the deps table as `getActionPrompt = function() return _actionPrompt end`, so HudController gains no top-level local.
    - It returns the ProximityPrompt the ActionButton mirrors, or nil.
>>>>>>> REPLACE

### N14 — HudController: no finder arrow over a sinking ship (finding 24)
<<<<<<< FIND
  - `onActiveChanged(active)` stores `_guideActive` and calls `refreshMarker`, which sets `ownShipMarker.Enabled = not isAboardOwnShip() and not _guideActive` (one arrow at a time).
=======
  - `onActiveChanged(active)` stores `_guideActive` and calls `refreshMarker`, which sets `ownShipMarker.Enabled = not isAboardOwnShip() and not _guideActive` (one arrow at a time).
    - From cycle 9 (delta) it sets `ownShipMarker.Enabled = not isAboardOwnShip() and not _guideActive and ship:GetAttribute("Sinking") ~= true`.
    - refreshMarker also runs when your own ship's Sinking changes, so the amber finder never invites a swimmer to a hull that is fading away.
>>>>>>> REPLACE

### N15 — HudController: GateArrow only outside SparringWaters during the fight; the `_cannon.inSparring` edge (findings 25, 21)
<<<<<<< FIND
  - **GateArrow.** The compass arrow shows while CourseComplete is not true, or while FightStep is 1..#FightSteps without FightComplete.
=======
  - **GateArrow** (cycle 9 delta). The compass arrow shows while CourseComplete is not true. During the fight chain (FightStep 1..#FightSteps without FightComplete) it shows only while your ship is outside SparringWaters (`_cannon.inSparring` false).
    - Inside the zone, fight steps 2-5 cue the anchor, a cannon or FIRE. A second arrow pointing at the buoy would contradict them.
    - A ship back at its berth after a sink gets the arrow again. At the helm it is the only off-screen direction, because the guide's edge arrow never shows there.
  - **`_cannon.inSparring`** (cycle 9 delta) is true while your ship's HullRoot is within `Sparring.RadiusStuds` (flat distance) of `Sparring.Center`. onHeartbeat updates it, and its edge refreshes GateArrow and runs refilterAll.
>>>>>>> REPLACE

### N16 — HudController: FightStepDone never overwrites a fresh toast (finding 17)
<<<<<<< FIND
    - `onUiNotify` fills `{fightsteps}`, and plays the step pulse for FightStepDone as for StepDone.
=======
    - `onUiNotify` fills `{fightsteps}`, and plays the step pulse for FightStepDone as for StepDone.
    - **No overwrite** (cycle 9 delta), for FightStepDone only: if the Toast is visible and was shown less than `Ui.ToastSeconds` ago, play the pulse and skip `showToast`.
      - showToast stores `_cannon.toastShownAt = os.clock()`, so no top-level local is added.
      - HullService sends "Hit! 2 more to go" and "Practice ship sunk! ⚓" up to 0.25 s before TutorialService's FightStepDone. Both now stay readable for their full 3 s.
      - M1's StepDone is unchanged.
>>>>>>> REPLACE

### N17 — HudController: the InSparringOnly filter and the new refilter edge (finding 21)
<<<<<<< FIND
    - `refilterAll` runs on a TutorialComplete change and on the own-ship leaking edge (WaterLevel crossing 0), never on every WaterLevel tick.
=======
    - `InSparringOnly == true` (CannonPrompt, cycle 9 delta) hides a prompt unless `_cannon.inSparring`. The server refuses CannonPrompt and Fire outside the zone.
    - `refilterAll` runs on three edges: a TutorialComplete change, the own-ship leaking edge (WaterLevel crossing 0), and the `_cannon.inSparring` edge. It never runs on every WaterLevel tick or Heartbeat.
>>>>>>> REPLACE

### N18 — GuideRules snapshot: actionOnTarget (finding 15)
<<<<<<< FIND
    - `fight: boolean`, `fightStep: number?`, `fightComplete`, `atCannon`, `inSparring`, `sinking`, `loaded`, `wrongCannon: boolean`;
=======
    - `fight: boolean`, `fightStep: number?`, `fightComplete`, `atCannon`, `inSparring`, `sinking`, `loaded`, `wrongCannon`, `actionOnTarget: boolean`;
    - `actionOnTarget` (cycle 9 delta) is true when the ActionButton's CannonPrompt belongs to cannonTarget's cannon on your own ship;
>>>>>>> REPLACE

### N19 — GuideRules resolve rule 6: side-checked ActionButton cue (finding 15)
<<<<<<< FIND
       - Cannon or Fire → ActionButton when actionPrompt is CannonPrompt, else World:<cannonTarget>.
=======
       - Cannon or Fire → ActionButton when actionPrompt is CannonPrompt **and actionOnTarget**, else World:<cannonTarget> (cycle 9 delta).
       - Why: the ActionButton mirrors the nearest shown prompt on either side. Without the side test, the LeaveCannon exit placed a player 1.5 studs from a wrong-side seat, and the guide cued them straight back into it, forever.
>>>>>>> REPLACE

### N20 — GuideRules: pure cannonSide (finding 16)
<<<<<<< FIND
    - Positive yaw turns the barrel left, so AimRight lowers AimYawDeg.
=======
    - Positive yaw turns the barrel left, so AimRight lowers AimYawDeg.
  - **`cannonSide(current: string, centerLocalX: number, duelLocalX: number?): string`** is pure (cycle 9 delta). It returns CannonPort2 or CannonStarboard2:
    - When duelLocalX is given (the practice ship is in Duel against you), it applies the ladderSide rule to it: CannonStarboard2 above +Guide.SideHysteresisStuds, CannonPort2 below −Guide.SideHysteresisStuds, else current.
    - Otherwise it returns the predicted duel side using AiShipService's own rule for s: CannonStarboard2 when centerLocalX ≥ 0, else CannonPort2. There is no hysteresis here, because an anchored ship does not move.
>>>>>>> REPLACE

### N21 — GuideView: load CannonMath lazily (finding 23)
<<<<<<< FIND
  - GuideRules and ShipMath, which only the guide needs, are found under `ReplicatedStorage.Shared` with FindFirstChild (or WaitForChild with a short, named timeout) and required only when found.
=======
  - GuideRules and ShipMath, which only the guide needs, are found under `ReplicatedStorage.Shared` with FindFirstChild (or WaitForChild with a short, named timeout) and required only when found.
  - **CannonMath** (cycle 9 delta) is not in REQUIRED_MODULES and is never a top-level local.
    - `_fight.cannonMath` is loaded lazily on the first fight-mode tick: `ReplicatedStorage.Shared:FindFirstChild("CannonMath")`, required in pcall.
    - A miss warns once and stays false. While it is absent, aimHint is nil (Wait at the cannon), and the M1 guide is unaffected.
    - The count stays at exactly two new top-level locals (189).
>>>>>>> REPLACE

### N22 — GuideView: predicted cannonTarget, and actionOnTarget (findings 15, 16)
<<<<<<< FIND
  - **`cannonTarget`:**
    - CannonPort2 while the practice ship's X, local to your HullRoot, is below −Guide.SideHysteresisStuds;
    - CannonStarboard2 above +SideHysteresisStuds;
    - held in between. It starts as CannonPort2, and with no practice ship it keeps its value.
=======
  - **`cannonTarget`** (cycle 9 delta) = `GuideRules.cannonSide(_fight.cannonTarget, HullRoot.CFrame:PointToObjectSpace(Balance.Sparring.Center).X, duelX)`.
    - duelX is the practice ship's HullRoot X, local to your HullRoot, while that ship's AiState is Duel and its DuelTargetUserId is LocalPlayer.UserId. Otherwise duelX is nil.
    - cannonTarget starts as CannonPort2.
    - During Approach the practice ship circles and side-steps across your beam. The cue already names the side it will park on, because P is placed on the side nearer the centre, and it never flips mid-walk.
  - **`actionOnTarget`** (cycle 9 delta) is true only when all of these hold:
    - `deps.getActionPrompt()` is named CannonPrompt;
    - its Parent is a CannonSeat whose Parent is a cannon Model under your own ship;
    - that cannon's side (Port or Starboard in its name) equals cannonTarget's.
    - It is read at the tick and on refresh().
>>>>>>> REPLACE

### N23 — SeatStation exit: hand back on a Sinking ship (finding 4)
<<<<<<< FIND
  - It ends unplaced on the helm's guards (the player left, the same Humanoid re-claimed this seat, the guard fails, the Humanoid is Dead or not in Workspace), and also when the ship is Sinking.
=======
  - It ends unplaced on the helm's guards: the player left, the same Humanoid re-claimed this seat, the guard fails, or the Humanoid is Dead or not in Workspace.
  - **A Sinking ship** (cycle 9 delta) is treated like HelmService's ship-gone branch.
    - There is no placement, but the thread keeps waiting while `humanoid.SeatPart ~= nil or root.AssemblyRootPart ~= root`. Then it calls `handBackNow(player)` and ends: `if sinking then if waiting then return "wait" end; handBackNow(player); return "done" end`.
    - Why: a gunner may leave just before a sink begins, while the SeatWeld lingers. They are now handed back instead of staying server-owned and frozen.
>>>>>>> REPLACE

### N24 — SeatStation.forceRelease: always clear an occupant (finding 4)
<<<<<<< FIND
- `forceRelease(seat)`: the claim first (onRelease, a deferred hand-back, never placed), then unseat.
=======
- `forceRelease(seat)`: the claim first (onRelease, a deferred hand-back, never placed), then unseat.
  - The unseat always destroys the SeatWeld when `seat.Occupant ~= nil`, claimed or not (cycle 9 delta).
  - For an unclaimed occupant (the refused-Sit window) it also queues `handBack(Players:GetPlayerFromCharacter(seat.Occupant.Parent))` when that returns a player.
>>>>>>> REPLACE

### N25 — ProjectileService: run each ball in pcall (finding 8)
<<<<<<< FIND
  - a ball past `Cannon.BallMaxLifeSeconds` is destroyed silently.
=======
  - a ball past `Cannon.BallMaxLifeSeconds` is destroyed silently;
  - each ball's step and impact run inside `pcall` (cycle 9 delta, like every M1 loop). A failure warns once per ball and destroys that ball, so one listener error never aborts the loop or skips the BulkMoveTo.
>>>>>>> REPLACE

### N26 — CannonPrompt: refused outside SparringWaters in M2 (finding 21)
<<<<<<< FIND
  5. `TutorialComplete == true`;
  6. SeatPart is nil, and the seat has no occupant and no claim;
=======
  5. `TutorialComplete == true`;
  5a. the ship's HullRoot is within `Sparring.RadiusStuds` (flat distance) of `Sparring.Center`. This is M2 only; M5's SafeZone rules replace it (cycle 9 delta);
  6. SeatPart is nil, and the seat has no occupant and no claim;
>>>>>>> REPLACE

### N27 — CannonService: claim token and per-player reload (finding 11)
<<<<<<< FIND
- **onClaim:** player `AtCannon = true`; cannon `Gunner = UserId` and Loaded false; Loaded true after `Cannon.LoadSeconds` if the claim still holds.
=======
- **onClaim:** player `AtCannon = true`; cannon `Gunner = UserId` and Loaded false; Loaded true after `Cannon.LoadSeconds` if the claim still holds.
  - **Claim token** (cycle 9 delta). Each claim does `_claimToken[seat] += 1` and remembers the value.
    - The load timer and the reload timer set Loaded true only while `_claimToken[seat] == token` and the same player still holds the claim.
    - So a fast leave and re-sit never leaves two timers running.
  - **Per-player reload.** `_readyAt[player]` is kept beside the cannon's readyAt, and Fire needs `now >= math.max(cannonReadyAt, _readyAt[player])`.
    - A gunner who fires, leaves and sits at a second cannon (loaded in 1 s) still waits out `Cannon.ReloadSeconds`.
    - `clear(player)` drops the entry.
>>>>>>> REPLACE

### N28 — CannonService Fire: set both readyAt values (finding 11)
<<<<<<< FIND
    - If a ball fired: Loaded false and readyAt = now + `Cannon.ReloadSeconds`. Loaded goes true then, if the same player still holds the claim.
=======
    - If a ball fired: Loaded false, and both the cannon's readyAt and `_readyAt[player]` are set to now + `Cannon.ReloadSeconds`. Loaded goes true at that time, if the same claim token still holds.
>>>>>>> REPLACE

### N29 — HullService: AI hits from a departed player earn no credit (finding 7)
<<<<<<< FIND
- **AI hit by a player:**
  - record `_hitters[ai][player] = now`;
=======
- **AI hit by a player.** The steps below run only while `shooter.Parent == Players` (cycle 9 delta). A ball from a player who has left still deals its damage, but records no hitter, no PracticeHits and no toast, so nothing holds a departed Player.
  - record `_hitters[ai][player] = now`;
>>>>>>> REPLACE

### N30 — HullService: no Leak toast in the first fight (finding 26)
<<<<<<< FIND
  - The first hole on a player ship sends `Ui_Notify(Leak)`.
=======
  - The first hole on a player ship sends `Ui_Notify(Leak)`, but only once the owner's FightComplete is true (cycle 9 delta).
    - Why: in the first fight the water cap and the mercy rule make patching unnecessary, and the guide cues FIRE. A toast there would only pull a child off the cannon with no cue to follow.
>>>>>>> REPLACE

### N31 — HullService water: AI ships take no water; the cap holds unless a live provoked duel is on (findings 1, 5)
<<<<<<< FIND
  - WaterLevel += Holes × `WaterPerHolePerSecond` × dt;
  - capped at `Hull.PracticeWaterCap` while the owner's FightComplete is not true;
=======
  - AI ships (OwnerUserId 0) take no water (cycle 9 delta). Their WaterLevel stays 0, and setRideOffset is never called for them.
    - An AI ship sinks by health only, so its sink credit always has hitters.
  - WaterLevel += Holes × `WaterPerHolePerSecond` × dt;
  - Water is capped at `Hull.PracticeWaterCap` unless the owner's FightComplete is true AND a live duel is on (cycle 9 delta):
    ```lua
    local liveDuel = false
    for _, ai in ShipRegistry.getAiShips() do
    	if ai:GetAttribute("DuelTargetUserId") == owner.UserId and ai:GetAttribute("Provoked") == true and ai:GetAttribute("Sinking") ~= true then
    		liveDuel = true
    	end
    end
    local cap = if owner:GetAttribute("FightComplete") == true and liveDuel then 1 else Balance.Hull.PracticeWaterCap
    ```
    - After a win, the practice ship is Sinking or respawned (Provoked false), so the cap holds. A re-provoked duel lifts it, as in the loss drill;
>>>>>>> REPLACE

### N32 — Repair and Bail cooldowns at 0.8 × the hold (finding 12)
<<<<<<< FIND
  - RateLimiter `RepairPrompt` / `BailPrompt` (the cooldowns equal the holds);
=======
  - RateLimiter `RepairPrompt` / `BailPrompt`. The cooldowns are 0.8 × the holds, 1.2 s and 0.8 s: a hold-skip flood is still refused, and a second hold that arrives early under network jitter is not eaten;
>>>>>>> REPLACE

### N33 — HullService settle end: use despawnAi (finding 2)
<<<<<<< FIND
  - At the end, if the ship still exists: a player ship → `ShipRegistry.sinkDespawn(ship, Sink.RespawnSeconds)`; an AI ship → fire `onSunk(ship)`, then `ship:Destroy()`.
=======
  - At the end, if the ship still exists:
    - a player ship → `ShipRegistry.sinkDespawn(ship, Sink.RespawnSeconds)`;
    - an AI ship → fire `onSunk(ship)`, then `ShipRegistry.despawnAi(ship)` (cycle 9 delta; never a bare `ship:Destroy()`).
>>>>>>> REPLACE

### N34 — HullService: pcall listeners, onFightComplete, restoreIfIdle (findings 8, 29, 5)
<<<<<<< FIND
- **Listeners** `onHit`, `onSinking` and `onSunk`, so HullService requires neither CannonService nor AiShipService. `unbindShip`, and `clear(player)` drops `_hitters` entries.
=======
- **Listeners** `onHit`, `onSinking` and `onSunk`, so HullService requires neither CannonService nor AiShipService. `unbindShip`, and `clear(player)` drops `_hitters` entries.
  - Every listener runs through `pcall(listener, ...)` (cycle 9 delta), as ShipRegistry.release does (ShipRegistry.luau:120-125).
    - A failure warns once per listener: "HullService: <event> listener failed: <err>".
    - The next listener and the caller still run, so ProjectileService's loop is never aborted.
- **`onFightComplete(player)`** (cycle 9 delta). TutorialService calls it, in pcall, in the tick that sets FightComplete. On the owner's ship, unless it is Sinking:
  - destroy every HolePatch and free its slot;
  - set Holes 0, WaterLevel 0, holeCredit 0 and HullHealth = MaxHealth;
  - call `ShipController.setRideOffset(ship, 0)`.
  - Without it, the win often leaves 2 holes and water at the 0.8 cap. Lifting the cap would then sink the ship about 10 s after the victory.
  - The loss drill starts from a clean, anchored ship.
- **`restoreIfIdle(ai)`** (cycle 9 delta), AI ships only.
  - It returns at once while any `_hitters[ai]` entry is within `Ai.SinkCreditSeconds`, or while the ship is Sinking.
  - Otherwise it destroys the ship's HolePatches, sets Holes 0, HullHealth = MaxHealth and holeCredit 0, and clears `_hitters[ai]`.
  - AiShipService calls it on every Patrol Think tick. A practice ship damaged by a player who left or weighed anchor is whole again for the next player: three hits, and the step-4 read of 40/60.
>>>>>>> REPLACE

### N35 — AiShipService: respawn listener honours _noRespawn; PracticeBack only on a real ship (findings 2, 45)
<<<<<<< FIND
  - Through `ShipRegistry.onShipDespawning`, any AI ship released for any reason (a sink or a destroy) respawns after `Ai.RespawnSeconds`, with `Ui_Notify(PracticeBack)` to every player whose FightStep ≥ 1.
=======
  - Through `ShipRegistry.onShipDespawning`, any AI ship released for any reason (a sink or a destroy) respawns after `Ai.RespawnSeconds`.
    - The listener first checks `_noRespawn[ship]`. When it is set, the listener clears it and schedules nothing (cycle 9 delta).
    - `Ui_Notify(PracticeBack)` goes to every player whose FightStep ≥ 1 only when that `spawnAi` returns a ship. A nil spawn never announces a ship that is not there.
>>>>>>> REPLACE

### N36 — AiShipService Patrol: clamp every carrot to the leash; restore when idle (findings 9, 5)
<<<<<<< FIND
  - Beyond `Ai.LeashStuds` from the centre, the carrot is the centre.
  - The nearest valid target becomes `DuelTargetUserId`, and the state goes to Approach.
=======
  - Beyond `Ai.LeashStuds` from the centre, the carrot is the centre.
  - **Every carrot** (a waypoint, E, a side step or P) is clamped to the flat disc of radius `Ai.LeashStuds` (190) round `Sparring.Center` before steering (cycle 9 delta).
    - That keeps x ≥ -550, 10 studs inside HarborBounds, so ShipController's out-of-bounds turn never fights the AI.
  - The nearest valid target becomes `DuelTargetUserId`, and the state goes to Approach.
  - Every Patrol Think tick calls `HullService.restoreIfIdle(ship)` (cycle 9 delta).
>>>>>>> REPLACE

### N37 — AiShipService: define s exactly (finding 16)
<<<<<<< FIND
  - The duel point P = target HullRoot CFrame * (s × `Ai.DuelRangeStuds`, 0, 0), where s puts P nearer Sparring.Center.
=======
  - The duel point P = target HullRoot CFrame * (s × `Ai.DuelRangeStuds`, 0, 0), where s puts P nearer Sparring.Center:
    - `s = if target.HullRoot.CFrame:PointToObjectSpace(Sparring.Center).X >= 0 then 1 else -1`. A tie goes to starboard.
    - GuideRules.cannonSide predicts the same side (cycle 9 delta).
>>>>>>> REPLACE

### N38 — AiShipService approach timeout: despawn synchronously (findings 2, 45)
<<<<<<< FIND
  - After `Ai.ApproachTimeoutSeconds` in Approach, it destroys the AI and calls `spawnAi("Sparring", a CFrame at P with the target's heading)`, going straight to Duel.
=======
  - After `Ai.ApproachTimeoutSeconds` in Approach (cycle 9 delta):
    1. `_noRespawn[ship] = true`;
    2. `ShipRegistry.despawnAi(ship)`: release runs synchronously, so the index is free;
    3. `spawnAi("Sparring", a CFrame at P with the target's heading)`, going straight to Duel with the same DuelTargetUserId.
    - No 15 s respawn is queued for the destroyed ship, and no PracticeBack is sent.
    - If spawnAi returns nil, it warns and schedules `spawnAi("Sparring")` itself after `Ai.RespawnSeconds`.
>>>>>>> REPLACE

### N39 — AiShipService: relative AimMotor writes (finding 14)
<<<<<<< FIND
    - `CannonMath.aimAt` is clamped to the cannon limits, and AimMotor.C0 is set for the look;
=======
    - `CannonMath.aimAt` is clamped to the cannon limits, and AimMotor.C0 is set for the look (cycle 9 delta):
      - AiShipService records `baseC0[cannon] = AimMotor.C0` per cannon at spawn. CannonService.bindShip returns for AI ships, so it records none.
      - It writes `baseC0 * CFrame.fromOrientation(rad(pitch), rad(yaw), 0)`, as CannonService does. An absolute write would drop the trunnion offset and sink the barrel into the carriage;
>>>>>>> REPLACE

### N40 — Data Flow: Cannon_Command without the shared key; per-player reload; Fire only in SparringWaters (findings 3, 11, 21)
<<<<<<< FIND
1) `RateLimiter.allow(player,"Cannon_Command")` (the flood guard) 2) `typeof == "number"`, integer, not NaN, `1..#Content.CannonCommands` 3) the kind's key: `Cannon_Fire` for Fire, else `Cannon_Aim` 4) the character guard passes and `humanoid.SeatPart ~= nil` (rejected before any lookup); the SeatPart is a CannonSeat bound in CannonService's seat table; `seat.Occupant == humanoid` and `SeatStation.occupantOf(seat) == player` 5) the ship: the player owns it (crew [M5]); not `Sinking`; the player's `TutorialComplete == true` 6) state: Aim only inside the limits; Fire only when `Loaded` and `now >= readyAt`; not in a SafeZone [M5].
=======
1) `typeof == "number"`, integer, not NaN, `1..#Content.CannonCommands` 2) the kind's key, the only rate limit: `RateLimiter.allow(player, if row.Id == "Fire" then "Cannon_Fire" elseif row.Id == "LeaveCannon" then "Cannon_Leave" else "Cannon_Aim")` (no shared flood key, cycle 9 delta) 3) the character guard passes and `humanoid.SeatPart ~= nil` (rejected before any lookup); the SeatPart is a CannonSeat bound in CannonService's seat table; `seat.Occupant == humanoid` and `SeatStation.occupantOf(seat) == player` 4) the ship: the player owns it (crew [M5]); not `Sinking`; the player's `TutorialComplete == true` 5) state: Aim only inside the limits; Fire only when `Loaded` and `now >= math.max(readyAt[cannon], readyAt[player])` (so switching cannons never beats `Cannon.ReloadSeconds`); Fire only while the ship's HullRoot is within `Sparring.RadiusStuds` (flat) of `Sparring.Center`, until M5's SafeZone rules replace it (no cannon fire over the berths where new players spawn); not in a SafeZone [M5].
>>>>>>> REPLACE

### N41 — Balance: RemoteCooldowns rows (findings 3, 12)
<<<<<<< FIND
| RemoteCooldowns.Cannon_Command [M2] | number | 0.08 | RateLimiter (CannonService) | a flood guard, checked before the per-kind key |
| RemoteCooldowns.Cannon_Aim / Cannon_Fire [M2] | number | 0.1 / 0.3 | RateLimiter (CannonService) | one key per kind, so an aim press never eats a Fire. The client repeats aim every Ui.AimRepeatSeconds |
| RemoteCooldowns.CannonPrompt / RepairPrompt / BailPrompt [M2] | number | 0.5 / 1.5 / 1.0 | RateLimiter (CannonService, HullService) | RepairPrompt and BailPrompt equal their holds, so skipping the hold gains nothing |
=======
| RemoteCooldowns.Cannon_Aim / Cannon_Fire / Cannon_Leave [M2] | number | 0.1 / 0.3 / 0.3 | RateLimiter (CannonService) | one key per kind and no shared key, so an aim repeat never eats a Fire or a LeaveCannon (cycle 9 delta: a shared 0.08 s Cannon_Command key dropped about half the Fire presses made while an aim key was held). The keys cap the rate at 10 aims, 3.3 fires and 3.3 leaves a second. The client repeats aim every Ui.AimRepeatSeconds |
| RemoteCooldowns.CannonPrompt / RepairPrompt / BailPrompt [M2] | number | 0.5 / 1.2 / 0.8 | RateLimiter (CannonService, HullService) | RepairPrompt and BailPrompt are 0.8 × their holds (1.5 / 1.0): skipping the hold still gains nothing, and a second hold that lands early under jitter is not eaten (cycle 9 delta) |
>>>>>>> REPLACE

### N42 — Balance: the PracticeWaterCap rationale (findings 1, 29)
<<<<<<< FIND
| Hull.PracticeWaterCap [M2] | number | 0.8 | HullService | while the owner's FightComplete is false, water never sinks the ship, so the first fight is lost only by health, which the mercy rule protects |
=======
| Hull.PracticeWaterCap [M2] | number | 0.8 | HullService | water never passes this unless the owner's FightComplete is true AND an AI ship is duelling them, Provoked and not Sinking. The first fight is lost only by health, which the mercy rule protects. The crew patches her after the practice win (HullService.onFightComplete). After that, water sinks you only in a duel you started, as in the loss drill (cycle 9 delta) |
>>>>>>> REPLACE

### N43 — Balance: Ai.LeashStuds 190 (finding 9)
<<<<<<< FIND
| Ai.PatrolSailNotch / ArriveStuds / LeashStuds [M2] | number | 1 / 40 / 220 | AiShipService | half sail (12 studs/s, turn radius 126); a waypoint counts within 40; beyond 220 from the centre it heads back |
=======
| Ai.PatrolSailNotch / ArriveStuds / LeashStuds [M2] | number | 1 / 40 / 190 | AiShipService | half sail (12 studs/s, turn radius 126); a waypoint counts within 40; every carrot (waypoint, E, side step, P) is clamped to within 190 of the centre, so x ≥ -550, 10 studs inside HarborBounds' MinX -560 (cycle 9 delta; 220 allowed x -580, where ShipController's out-of-bounds turn fought the AI) |
>>>>>>> REPLACE

### N44 — Content: the FightStepDone wording (finding 28)
<<<<<<< FIND
  7. FightStepDone "Fight step {arg}/{fightsteps} done" (HudController fills `{fightsteps}` = #FightSteps)
=======
  7. FightStepDone "Practice step {arg}/{fightsteps} done" (HudController fills `{fightsteps}` = #FightSteps). Cycle 9 delta: "practice", as in the rest of the M2 wording.
>>>>>>> REPLACE

### N45 — Voxel assets, step d: the notes count the cannons (finding 40)
<<<<<<< FIND
    - d. Sloop.mjs's generated notes gain the M2 counts: 175 BaseParts, 170 RootWelds + 4 AimMotors. `hold-fast-assets.md` marks the M2 re-author done.
=======
    - d. Sloop.mjs's generated notes gain the M2 counts.
      - Add `const CANNON = 12, MOTOR_PART1 = 4;` beside `FUNCTIONAL`.
      - Print `a ship is ${voxelParts + FUNCTIONAL + CANNON} BaseParts` and `${voxelParts + FUNCTIONAL + CANNON - 1 - MOTOR_PART1}` RootWelds, plus 4 AimMotors. That gives 175 / 170.
      - List BailHatch (the BailPrompt holder) among the single-box parts.
      - Without CANNON the notes print 163 / 162, which is neither the M1 nor the M2 number.
      - `hold-fast-assets.md` marks the M2 re-author done, and its "127 checks" becomes "134 checks".
>>>>>>> REPLACE

### N46 — Voxel assets, step e: the exact check-specs Sloop block (finding 36)
<<<<<<< FIND
    - e. check-specs.mjs gains a Sloop block:
      - BailHatch `box: [-2,5,8,2,6,12], one: true, keys: 'q'`, and Rails `keys: 'Rq'`;
      - no Rails voxel in x ±(9..10), y 5..7, z ±(8..10), with the q cap at y 7..8 over each port;
      - Rails 44 boxes and the Sloop 215, with at most 12 keys;
      - a placement check: the Cannon voxels at the 4 cannon frames, plus a 2x1x2 seat at cannon-local (0,0.5,2.5), share no voxel with the Sloop. It reads 16 overlaps on the M1 Sloop.
=======
    - e. check-specs.mjs gains this standalone block, inserted just before `console.log(results.join('\n'))`.
      - Why standalone: `checkModel('Sloop', …)` requires every part name, and `sloopFrame` matches exact min corners, so neither can express these checks.
      - The block uses the file's own `load`, `voxels`, `check`, `eq` and `fmt`.
      - It adds 7 checks, 134 in all. It was tested at `scratchpad/m2verify/sloopblock.mjs`: 134/134 ok on the re-authored Sloop, and 5 FAIL on the M1 Sloop, including "16 overlaps".
      - Placement: every Sloop voxel is supersampled into 8 half-voxels, and the seat voxels (x -1..1, y 0..1, z 1.5..3.5) are added. Each cannon-local voxel centre (cx, y, cz) maps to x' = fx + s·cz, z' = fz − s·cx, y' = 5 + y, with (fx, fz, s) in {(-8,-9,1), (-8,9,1), (8,-9,-1), (8,9,-1)}. Positive s is port (+π/2), negative is starboard.
      ```js
      // Sloop M2 re-author (architecture, Voxel assets to author, M2 e): only the parts this cycle touches.
      {
      	const sloop = load('Sloop');
      	const part = (n) => sloop.parts.find((p) => p.name === n);
      	const hatch = part('BailHatch'), rails = part('Rails');
      	const hv = hatch && voxels(sloop, hatch), rv = rails && voxels(sloop, rails);
      	check('Sloop.BailHatch bounds x -2..2, y 5..6, z 8..12', !!hv && eq(hv.lo, [-2, 5, 8]) && eq(hv.hi, [2, 6, 12]), hv ? fmt(hv.lo, hv.hi) : 'missing');
      	check('Sloop.BailHatch is one box, key q', !!hatch && hatch.boxes.length === 1 && [...hv.keys].join('') === 'q', 'not one q box');
      	check('Sloop.Rails keys in Rq', !!rv && [...rv.keys].every((k) => 'Rq'.includes(k)), 'other keys');
      	const inPort = (v) => Math.abs(v.x + 0.5) >= 9 && Math.abs(v.x + 0.5) <= 10 && Math.abs(v.z + 0.5) >= 8 && Math.abs(v.z + 0.5) <= 10;
      	check('Sloop.Rails open at the 4 gun ports (y 5..7)', !!rv && rv.out.filter((v) => inPort(v) && v.y < 7).length === 0, 'post voxel in a port');
      	check('Sloop.Rails cap over each port (y 7..8)', !!rv && rv.out.filter((v) => inPort(v) && v.y === 7).length === 8, 'cap missing');
      	const total = sloop.parts.reduce((n, p) => n + p.boxes.length, 0);
      	check('Sloop 215 boxes, Rails 44, <= 12 keys', total === 215 && rails?.boxes.length === 44 && Object.keys(sloop.palette).length <= 12, `${total} boxes, Rails ${rails?.boxes.length}`);
      	const taken = new Set();
      	for (const p of sloop.parts) for (const v of voxels(sloop, p).out) for (const dx of [0, 0.5]) for (const dy of [0, 0.5]) for (const dz of [0, 0.5]) taken.add(`${v.x + dx},${v.y + dy},${v.z + dz}`);
      	const cannon = load('Cannon');
      	const cv = cannon.parts.flatMap((p) => voxels(cannon, p).out);
      	for (let x = -1; x < 1; x += 0.5) for (let y = 0; y < 1; y += 0.5) for (let z = 1.5; z < 3.5; z += 0.5) cv.push({ x, y, z });
      	let hits = 0;
      	for (const [fx, fz, s] of [[-8, -9, 1], [-8, 9, 1], [8, -9, -1], [8, 9, -1]]) for (const v of cv) {
      		const cx = v.x + 0.25, cz = v.z + 0.25;
      		if (taken.has(`${fx + s * cz - 0.25},${5 + v.y},${fz - s * cx - 0.25}`)) hits++;
      	}
      	check('Sloop shares no voxel with the 4 cannons and seats', hits === 0, `${hits} overlaps (16 on the M1 Sloop)`);
      }
      ```
>>>>>>> REPLACE

### N47 — SparringWaters clearance note (finding 9)
<<<<<<< FIND
  - The patrol's worst drift, about 170 from the centre (x ≥ -530), stays inside HarborBounds (MinX -560).
=======
  - Every AI carrot is clamped to within `Ai.LeashStuds` (190) of the centre (cycle 9 delta).
    - So x ≥ -550, 10 studs inside HarborBounds (MinX -560). The patrol hexagon itself reaches x -473.
    - The old 220 leash allowed carrots at x -580, where the out-of-bounds turn fought the AI.
>>>>>>> REPLACE

### N48 — Sloop block: the CannonPrompt attribute (finding 21)
<<<<<<< FIND
Attributes `OwnerOnly = true` and `AfterTutorial = true`.
=======
Attributes `OwnerOnly = true`, `AfterTutorial = true` and `InSparringOnly = true` (cycle 9 delta).
>>>>>>> REPLACE

### N49 — Tags: the third client-filter attribute (finding 21)
<<<<<<< FIND
M2 adds two client-filter attributes. The server never writes Enabled on a flagged prompt, and every handler refuses on its own.
=======
M2 adds three client-filter attributes (the third comes from the cycle-9 delta). The server never writes Enabled on a flagged prompt, and every handler refuses on its own.
- `InSparringOnly: boolean` on CannonPrompt: hidden unless your ship is inside SparringWaters. The server refuses CannonPrompt and Fire outside the zone until M5's SafeZone rules exist.
>>>>>>> REPLACE

### N50 — UI Brief: FIRE button position, and a label above the reload fill (findings 18, 19)
<<<<<<< FIND
    FireButton    "FIRE" Pos (0.84,0.27) Size (0.14,0.15); child ReloadFill (Frame, AnchorPoint (0,1), Pos (0,1), Size (1, 0..1))
=======
    FireButton    Text "" Pos (0.86,0.27) Size (0.12,0.14)   (cycle 9 delta: x 0.86..0.98, y 0.27..0.41; 0.03 clear of PitchColumn and of LeaveCannonButton)
      ReloadFill  Frame AnchorPoint (0,1), Pos (0,1), Size (1, 0..1), ZIndex 1, its own UICorner (never parent clipping)
      FireLabel   TextLabel "FIRE" Size (1,1), BackgroundTransparency 1, ZIndex 2, TextScaled; UITextSizeConstraint MinTextSize 14   (drawn above a full ReloadFill)
>>>>>>> REPLACE

### N51 — UI Brief: a readable HullGauge (finding 27)
<<<<<<< FIND
  HullGauge       Frame Pos (0.84,0.13) Size (0.14,0.05), Visible false, Active false   [M2]
    HullIcon "🛠" (0.2,0.5) at (0,0)     HullBar (0.78,0.4) at (0.22,0.05) > HullFill (Size X = HullHealth / MaxHealth)
    WaterIcon "💧" (0.2,0.5) at (0,0.5)   WaterBar (0.78,0.4) at (0.22,0.55) > WaterFill (Size X = WaterLevel)
=======
  HullGauge       Frame Pos (0.84,0.125) Size (0.14,0.06), Visible false, Active false   [M2] (cycle 9 delta: no icon cells, the bar colours carry the meaning; ui-designer checks it at 844x390)
    HullBar (1,0.45) at (0,0) > HullFill (Size X = HullHealth / MaxHealth)
    WaterBar (1,0.45) at (0,0.55) > WaterFill (Size X = WaterLevel)
>>>>>>> REPLACE

### N52 — UI Brief: the FireButton pointer row (finding 19)
<<<<<<< FIND
    | FireButton [M2] | Top | x 0.89-0.93, y 0.19-0.26 | below HullGauge (y ≤ 0.18) |
=======
    | FireButton [M2] | Top | x 0.90-0.94, y 0.19-0.26 | below HullGauge (y ≤ 0.185) |
>>>>>>> REPLACE

### N53 — UI Brief: the clipping rule covers the cannon controls (finding 22)
<<<<<<< FIND
  - **Clipping.** The GuideButtons targets and every ancestor up to ShipHud (HelmPanel, SailColumn, RudderRow) keep ClipsDescendants false.
=======
  - **Clipping.** The GuideButtons targets and every ancestor up to ShipHud keep ClipsDescendants false. That covers HelmPanel, SailColumn and RudderRow, and from cycle 9 (delta) CannonPanel, PitchColumn, AimRow and the cannon buttons, FireButton included.
    - ReloadFill rounds its own corners with a UICorner, never through FireButton's clipping.
    - The playtester checks this in Test 5.
>>>>>>> REPLACE

### N54 — UI Brief: the Leak toast note (finding 26)
<<<<<<< FIND
    - A first hole also shows the "Leak! Patch the hole" toast.
=======
    - A first hole also shows the "Leak! Patch the hole" toast once your fight is complete. HullService sends none in the first fight (cycle 9 delta).
>>>>>>> REPLACE

### N55 — UI Brief: PracticeGui sized in pixels (finding 20)
<<<<<<< FIND
    - It sits on the practice ship's MastFlag: Size 8x2 studs, StudsOffset (0,6,0), AlwaysOnTop false, LightInfluence 0.
=======
    - It sits on the practice ship's MastFlag: Size `UDim2.fromOffset(160, 44)`, StudsOffset (0,6,0), MaxDistance 400, AlwaysOnTop false, LightInfluence 0.
      - Cycle 9 delta: it was 8x2 studs, about 8 px tall at the 70-stud duel. Pixel sizing keeps it readable at any range.
      - BillboardGui offsets are not ScreenGui Offset sizing, so the Scale rule is unaffected.
    - Inside it, the TextLabel sits at Scale (1,0.55), TextScaled, with UITextSizeConstraint MinTextSize 14. The pip row sits at Scale (1,0.45) below it.
>>>>>>> REPLACE

### N56 — UI Brief: the script-owned list (finding 18)
<<<<<<< FIND
  - **Script-owned:** CannonPanel and HullGauge Visible, the marker positions, the fill sizes, and PracticeGui.
=======
  - **Script-owned:** CannonPanel and HullGauge Visible, the marker positions, the fill sizes (ReloadFill Size included), FireLabel.Text, and PracticeGui.
>>>>>>> REPLACE

### N57 — Script Modifications: the Balance change list (findings 3, 9)
<<<<<<< FIND
    - RemoteCooldowns + Cannon_Command, Cannon_Aim, Cannon_Fire, CannonPrompt, RepairPrompt, BailPrompt.
=======
    - RemoteCooldowns + Cannon_Aim, Cannon_Fire, Cannon_Leave, CannonPrompt, RepairPrompt, BailPrompt. There is no Cannon_Command key (cycle 9 delta).
    - Ai.LeashStuds 190. The Hull.PracticeWaterCap comment reads "the crew patches her after the practice win".
>>>>>>> REPLACE

### N58 — Script Modifications: ShipRegistry (findings 2, 10, 13, 35)
<<<<<<< FIND
  - CHANGE: `_aiShips`, spawnAi, release, getShipById, getAiShips, adoptPart, spawnFor(player, preferredBerth?), sinkDespawn and held berths, onShipRespawned, and despawn cancelling a pending respawn.
  - EDGE CASES: a player who leaves during the hold frees the berth and cancels the respawn. Three AI respawns leave ShipController.count() equal to the ship count.
=======
  - CHANGE: `_aiShips`, spawnAi, release, getShipById, getAiShips, adoptPart, spawnFor(player, preferredBerth?), sinkDespawn and held berths, onShipRespawned, and despawn cancelling a pending respawn.
  - CHANGE (cycle 9 delta): despawnAi, the AiShips collision group, and sinkDespawn's one retry.
  - EDGE CASES:
    - A player who leaves during the hold frees the berth and cancels the respawn.
    - After three AI respawns, `Workspace.Ships.AttachedShips` equals the ship count.
    - A timeout respawn under Deferred signals still finds index 1 free.
>>>>>>> REPLACE

### N59 — Script Modifications: HelmService edge case (finding 4)
<<<<<<< FIND
  - EDGE CASES: forceRelease with no helmsman does nothing.
=======
  - EDGE CASES: forceRelease with no helmsman and an empty seat does nothing. An unclaimed occupant is unseated and handed back (cycle 9 delta).
>>>>>>> REPLACE

### N60 — Build Order step 0: the check count (finding 36)
<<<<<<< FIND
   - Verify that `node src/hold-fast/check-specs.mjs` reports 0 FAIL, the new Sloop block included, and that Sloop.json has 215 boxes with Rails 44.
=======
   - Verify that `node src/hold-fast/check-specs.mjs` reports 0 FAIL in 134 checks (127 plus the 7 checks of the Sloop block), and that Sloop.json has 215 boxes with Rails 44.
>>>>>>> REPLACE

### N61 — Build Order step 1: the world-builder's tag expectation (finding 41)
<<<<<<< FIND
1. **world-builder**, in Edit. The report reads `TOTAL PART COUNT: 159 / 250`, with the template's 175 reported separately.
=======
1. **world-builder**, in Edit. The report reads `TOTAL PART COUNT: 159 / 250`, with the template's 175 reported separately.
   - Its `TAGGED OBJECTS:` line reads Interactable 12, excluding `ServerStorage.M2TemplateBackup`. A raw count reads 15 while the backup exists.
>>>>>>> REPLACE

### N62 — Build Order step 1f: a restore path that works after step e (finding 37)
<<<<<<< FIND
     1. Destroy `Workspace.TemplateBuild` (with the patched Sloop in it) and `ServerStorage.ProjectileParts`.
=======
     1. Destroy the patched Sloop wherever it is, `Workspace.TemplateBuild.Sloop` or `ServerStorage.ShipTemplates.Sloop`, plus `Workspace.TemplateBuild` and `ServerStorage.ProjectileParts`. Cycle 9 delta: a check that fails after step e finds the patched Sloop already moved.
>>>>>>> REPLACE

### N63 — Chunk a: the AiShips group (finding 13)
<<<<<<< FIND
for _, group in { "Cannonballs", "SinkingShips" } do
=======
for _, group in { "Cannonballs", "SinkingShips", "AiShips" } do
>>>>>>> REPLACE

### N64 — Chunk a: the AiShips pairs (finding 13)
<<<<<<< FIND
	{ "SinkingShips", "Ships" }, { "SinkingShips", "SinkingShips" }, { "SinkingShips", "Gangplanks" },
=======
	{ "SinkingShips", "Ships" }, { "SinkingShips", "SinkingShips" }, { "SinkingShips", "Gangplanks" },
	{ "AiShips", "Ships" }, { "AiShips", "AiShips" }, { "AiShips", "Characters" }, { "AiShips", "LocalCharacter" },
	{ "AiShips", "Gangplanks" }, { "AiShips", "SinkingShips" },
>>>>>>> REPLACE

### N65 — Chunk c: assert the template exists and is alone (finding 37)
<<<<<<< FIND
local sloop = (SS:FindFirstChild("ShipTemplates") :: Folder):FindFirstChild("Sloop") :: Model
assert(sloop:FindFirstChild("CannonPort1") == nil, "Sloop already patched")
=======
local templates = SS:FindFirstChild("ShipTemplates") :: Folder
local sloop = templates:FindFirstChild("Sloop") :: Model
assert(sloop, "ShipTemplates.Sloop missing: restore it from M2TemplateBackup (step 1f)")
assert(#templates:GetChildren() == 1, "two templates")
assert(sloop:FindFirstChild("CannonPort1") == nil, "Sloop already patched")
>>>>>>> REPLACE

### N66 — Chunk c: skip the Rails/BailHatch lift on a template rebuilt from the new Sloop.json (finding 43)
<<<<<<< FIND
-- 1. Rails (40 -> 44) and BailHatch from the re-authored Sloop.json, parts mode, same pivot.
local sloopModel = VoxelBuilder.decode((kit:FindFirstChild("Sloop") :: StringValue).Value)
local keep = {}
for _, p in sloopModel.parts do
	if p.name == "Rails" or p.name == "BailHatch" then
		table.insert(keep, p)
	end
end
assert(#keep == 2, "Sloop.json lacks Rails or BailHatch: install the re-authored Sloop (M2 step 0)")
sloopModel.parts = keep
local lifted = VoxelBuilder.build(sloopModel, { parent = build, pivot = F0, mode = "parts" })
;(sloop:FindFirstChild("Rails") :: Instance):Destroy() -- its RootWelds are parented to their Part1s
;(lifted:FindFirstChild("Rails") :: Instance).Parent = sloop
local hatch = lifted:FindFirstChild("BailHatch") :: BasePart
hatch.Parent = sloop
lifted:Destroy()
=======
-- 1. Rails (40 -> 44) and BailHatch from the re-authored Sloop.json, parts mode, same pivot.
--    A template rebuilt from scratch with the cycle-9 Sloop.json (M1 step 4) already has both: skip the lift.
local hatch = sloop:FindFirstChild("BailHatch") :: BasePart?
if not (hatch and #(sloop:FindFirstChild("Rails") :: Instance):GetChildren() == 44) then
	assert(hatch == nil, "BailHatch present but Rails is not 44 parts: rebuild the template (M1 step 4)")
	local sloopModel = VoxelBuilder.decode((kit:FindFirstChild("Sloop") :: StringValue).Value)
	local keep = {}
	for _, p in sloopModel.parts do
		if p.name == "Rails" or p.name == "BailHatch" then
			table.insert(keep, p)
		end
	end
	assert(#keep == 2, "Sloop.json lacks Rails or BailHatch: install the re-authored Sloop (M2 step 0)")
	sloopModel.parts = keep
	local lifted = VoxelBuilder.build(sloopModel, { parent = build, pivot = F0, mode = "parts" })
	;(sloop:FindFirstChild("Rails") :: Instance):Destroy() -- its RootWelds are parented to their Part1s
	;(lifted:FindFirstChild("Rails") :: Instance).Parent = sloop
	hatch = lifted:FindFirstChild("BailHatch") :: BasePart
	;(hatch :: BasePart).Parent = sloop
	lifted:Destroy()
end
assert(hatch, "no BailHatch after the lift")
>>>>>>> REPLACE

### N67 — Chunk c: set InSparringOnly on each CannonPrompt (finding 21)
<<<<<<< FIND
	prompt:SetAttribute("AfterTutorial", true)
=======
	prompt:SetAttribute("AfterTutorial", true)
	prompt:SetAttribute("InSparringOnly", true)
>>>>>>> REPLACE

### N68 — Chunk d: verify InSparringOnly (finding 21)
<<<<<<< FIND
p:GetAttribute("AfterTutorial") == true) then bad(name .. " CannonPrompt") end
=======
p:GetAttribute("AfterTutorial") == true and p:GetAttribute("InSparringOnly") == true) then bad(name .. " CannonPrompt") end
>>>>>>> REPLACE

### N69 — M1 step 4.7: the counts after a rebuild from the new Sloop.json (finding 43)
<<<<<<< FIND
      - **The template must be exactly 158 BaseParts with 157 RootWelds.**
=======
      - **The template must be exactly 158 BaseParts with 157 RootWelds.** With the cycle-9 Sloop.json, a from-scratch rebuild reads `parts=163 rootWelds=162` instead: Rails 44 and BailHatch are already in it, and chunk c then skips its lift.
>>>>>>> REPLACE

### N70 — M1 cross-check: exclude the backup from the tag count (finding 41)
<<<<<<< FIND
From M2: Buoy 9, Interactable 12 (the template gains 4 CannonSeats and BailHatch), CameraPoint 4.
=======
From M2: Buoy 9, Interactable 12 (the template gains 4 CannonSeats and BailHatch), CameraPoint 4. The Interactable count excludes `ServerStorage.M2TemplateBackup`, which adds 3 more (15 raw) while it exists.
>>>>>>> REPLACE

### N71 — Kid-safety grep: catch compound MaxHealth writes (finding 44)
<<<<<<< FIND
       - `%.MaxHealth%s*=[^=]`
=======
       - `%.MaxHealth%s*[%-%+%*/]?=[^=]`
>>>>>>> REPLACE

### N72 — Reviewer focus: validation (findings 3, 6, 11, 21)
<<<<<<< FIND
   - **Validation:** Cannon_Command's order and its three keys; the CannonPrompt, RepairPrompt and BailPrompt handlers (aboard, reach, not Sinking).
=======
   - **Validation:**
     - Cannon_Command's order and its three per-kind keys (Cannon_Aim, Cannon_Fire, Cannon_Leave; no shared key);
     - Fire and CannonPrompt only inside SparringWaters;
     - the per-player readyAt and the claim token;
     - the CannonPrompt, RepairPrompt and BailPrompt handlers (aboard, reach, not Sinking);
     - the Sinking guards on Climb, Board and boardTo;
     - despawnAi on every deliberate AI destroy.
>>>>>>> REPLACE

### N73 — Playtester Test 5: clipping and the FIRE label (finding 22)
<<<<<<< FIND
   - **Test 5:**
     - CannonPanel and HullGauge use Scale;
=======
   - **Test 5:**
     - CannonPanel and HullGauge use Scale;
     - ClipsDescendants is false on CannonPanel, PitchColumn, AimRow and every cannon button, FireButton included, and FireLabel draws above ReloadFill (ZIndex 2 over 1);
>>>>>>> REPLACE

### N74 — Playtester Test 8: one destroy round per call, read the attribute, check the AiShips pairs (findings 35, 13)
<<<<<<< FIND
     - after three `Ai_1:Destroy()` and respawn rounds (a Server chunk, waiting about 15 s each), `ShipController.count()` equals the number of ships in Workspace.Ships;
     - `PhysicsService:CollisionGroupsAreCollidable` is false for (Cannonballs, Characters), (Cannonballs, LocalCharacter), (Cannonballs, SinkingShips), (Cannonballs, Gangplanks), (SinkingShips, Characters), (SinkingShips, LocalCharacter), (SinkingShips, Ships), (SinkingShips, SinkingShips) and (SinkingShips, Gangplanks);
     - it is true for (Cannonballs, Ships) and (Cannonballs, Default).
=======
     - three `Ai_1:Destroy()` and respawn rounds, one per Server `execute_luau` call (cycle 9 delta):
       - each call destroys the ship, then polls for a new `Ai_1` for up to `Ai.RespawnSeconds + 5` (20 s) before it returns;
       - after each round, `Workspace.Ships:GetAttribute("AttachedShips")` equals `#Workspace.Ships:GetChildren()`;
       - never read `ShipController.count()` from the MCP's VM, which caches its own copy of the module;
     - `PhysicsService:CollisionGroupsAreCollidable` is false for (Cannonballs, Characters), (Cannonballs, LocalCharacter), (Cannonballs, SinkingShips), (Cannonballs, Gangplanks), (SinkingShips, Characters), (SinkingShips, LocalCharacter), (SinkingShips, Ships), (SinkingShips, SinkingShips) and (SinkingShips, Gangplanks);
     - from the cycle-9 delta it is also false for (AiShips, Ships), (AiShips, AiShips), (AiShips, Characters), (AiShips, LocalCharacter), (AiShips, Gangplanks) and (AiShips, SinkingShips);
     - it is true for (Cannonballs, Ships), (Cannonballs, Default), (Cannonballs, AiShips) and (AiShips, Default);
     - every BasePart of `Ai_1` is in `AiShips`.
>>>>>>> REPLACE

### N75 — Build Order step 7: round budget and regression scope (findings 31, 39)
<<<<<<< FIND
   - Round budget: 70 (the M1 regression 30, and M2 40). At the budget, stop play and report the last step reached.
   - Run the M1 walkthrough (steps 1-10 and the Proof read; skip step 11), then the Fight walkthrough, in the same session.
=======
   - Round budget: 110: the M1 regression 45, M2 through the step-6 proof 35, and M2 steps 7-9 30 (cycle 9 delta). M1 alone cost about 48-60 rounds in cycles 7 and 8.
     - At the budget, stop play and report the last step reached.
     - If the M1 share runs out with `CourseComplete=true`, go straight to M2 step 1.
   - Run the M1 walkthrough in the same session, then the Fight walkthrough:
     - steps 1-10;
     - then the Proof snippet, which is step 11's first action;
     - skip the rest of step 11: no AnchorButton click and no stop.
   - In the regression keep only:
     - the server expectations;
     - the Guide snippet cue reads;
     - the Motion probe (it drops the anchor at step 7);
     - one screen_capture.
   - Skip the Trail and Visibility snippets, the ride probe, the Camera yaw snippet and the other captures. Cycle 8 proved them, and no trail geometry changed except the aft-cannon vias.
>>>>>>> REPLACE

### N76 — Build Order step 8: M2TemplateBackup in the publisher pre-flight, and next_planned (findings 42, 33)
<<<<<<< FIND
   - Destroy `ServerStorage.M2TemplateBackup` in step 8's pre-flight.
=======
   - Destroy `ServerStorage.M2TemplateBackup` in step 8's pre-flight, and confirm it is gone before Path B. The HOLD FAST session is also the stage, so a publish takes the whole place.
   - Add `ServerStorage.M2TemplateBackup absent` to the pre-flight list in the roblox-publisher prompt and to the Game Master's step-8 checklist.
   - If the cycle ends before step 8 (the gate stays shut), record `M2TemplateBackup present` in `state.json.pending_fixes` (owner: Game Master), so the next run removes it before any stage.
>>>>>>> REPLACE

### N77 — next_planned: prompt precedence (finding 33)
<<<<<<< FIND
     - M3 saves tutorialComplete and the fight flags.
=======
     - M3 saves tutorialComplete and the fight flags.
     - prompt precedence: RepairPrompt and BailPrompt over CannonPrompt, so a real player's E patches rather than mans a cannon. One way: the client filter hides CannonPrompts while leaking, outside FightStep 3-4. This comes from the cycle-9 stand-point audit.
>>>>>>> REPLACE

### N78 — Steering chunk: spar mode prose (finding 30)
<<<<<<< FIND
    - `MODE = "spar"` (M2 step 1): steers at the practice buoy, whose NextGate* CourseService publishes. It returns "spar reached" at `FightStep >= 2`, or within `Sparring.RadiusStuds - 30` of `Sparring.Center`.
=======
    - `MODE = "spar"` (M2 step 1): steers at the practice buoy, whose NextGate* CourseService publishes.
      - Within `Sparring.RadiusStuds * 0.4` (60 studs) of `Sparring.Center` it presses RudderCenter, then SailDown until `SailNotch == 0`, then waits until `Speed < 1` (10 s at most).
      - It then returns "spar reached" with dist and FightStep.
      - It no longer returns at `FightStep >= 2` (cycle 9 delta). That fires at the 150-stud edge, and the AnchorButton click 10-25 s later came 120-300 studs further on, possibly outside the 300-stud zone.
>>>>>>> REPLACE

### N79 — Steering chunk: spar mode code (finding 30)
<<<<<<< FIND
	if MODE == "spar" and ((lp:GetAttribute("FightStep") or 0) >= 2 or gateDistance() < Balance.Sparring.RadiusStuds - 30) then
		result = "spar reached"
		break
	end
=======
	if MODE == "spar" and gateDistance() < Balance.Sparring.RadiusStuds * 0.4 then -- stop near the buoy, so the anchor lands well inside the zone
		press("RudderCenter")
		presses += 1
		local stopBy = os.clock() + 10
		while (ship:GetAttribute("SailNotch") or 0) > 0 and os.clock() < stopBy do
			press("SailDown")
			presses += 1
		end
		while (ship:GetAttribute("Speed") or 0) >= 1 and os.clock() < stopBy do
			task.wait(0.2)
		end
		lastDistance = gateDistance()
		result = "spar reached FightStep=" .. tostring(lp:GetAttribute("FightStep"))
		break
	end
>>>>>>> REPLACE

### N80 — PLAY-TEST WALKTHROUGH intro: the regression boundary (finding 39)
<<<<<<< FIND
**Cycle 9 (M2).** The quality gate runs this M1 walkthrough first, as a regression: steps 1-10 and the Proof read. Skip step 11 entirely: do not drop the anchor or stop play.
=======
**Cycle 9 (M2).** The quality gate runs this M1 walkthrough first, as a regression: steps 1-10, then the Proof snippet (step 11's first action).
- Skip the rest of step 11: do not click AnchorButton or stop play.
- The ship keeps sailing north at about 12 studs/s after the finish, and HarborBounds MinZ -860 is about 22 s away. So run the M2 spar chunk before any extra Guide read (cycle 9 delta).
>>>>>>> REPLACE

### N81 — PLAY-TEST WALKTHROUGH intro: the round budget (finding 31)
<<<<<<< FIND
- Round budget: 70 (M1 30, M2 40).
=======
- Round budget: 110: M1 45, M2 to the step-6 proof 35, and M2 steps 7-9 30.
  - The regression keeps the server expectations, the Guide cue reads, the Motion probe and one screen_capture.
  - It skips the Trail and Visibility snippets, the ride probe, the Camera yaw snippet and the other captures (Build Order M2 step 7).
>>>>>>> REPLACE

### N82 — M1 Abort list: judge Ai_1's presence at M1 step 1 (finding 38)
<<<<<<< FIND
- `Remotes.Helm_Command` is missing;
=======
- `Remotes.Helm_Command` is missing;
- from cycle 9, `Workspace.Ships.Ai_1` does not exist within 10 s of play start (judged at M1 step 1);
>>>>>>> REPLACE

### N83 — Fight walkthrough: one clear abort rule (finding 38)
<<<<<<< FIND
**Abort rules.** From M2 step 1 on, only the M2 Abort list below applies.
- M1's HullRoot-Y/UpVector rule and its "no Ship_<UserId>" rule are suspended for your ship while `Sinking` is true and during the 16 s respawn.
- They never apply to `Ai_1`.
=======
**Abort rules** (cycle 9 delta). From M2 step 1 the M2 list below replaces the M1 list. Two M1 rules carry over, for your ship only:
- the HullRoot-Y/UpVector rule;
- the no-`Ship_<UserId>` rule.
- Both are suspended while your ship is `Sinking` and during the 16 s respawn, and neither applies to `Ai_1`.
- Falling through a Sinking deck is expected: SinkingShips collides with no character.
>>>>>>> REPLACE

### N84 — Fight snippet: Provoked and both network owners (findings 38, 1)
<<<<<<< FIND
return string.format("FightStep=%s FightComplete=%s ShipsSunk=%s PracticeHits=%s AtCannon=%s | ai=%s state=%s duel=%s health=%s/%s sinking=%s dist=%s | own health=%s/%s water=%s holes=%s patches=%s sinking=%s berth=%s | hp=%s/%s explosions=%d balls=%d",
	a(p, "FightStep"), a(p, "FightComplete"), a(p, "ShipsSunk"), a(p, "PracticeHits"), a(p, "AtCannon"),
	tostring(ai ~= nil), a(ai, "AiState"), a(ai, "DuelTargetUserId"), a(ai, "HullHealth"), a(ai, "MaxHealth"), a(ai, "Sinking"), dist,
	a(own, "HullHealth"), a(own, "MaxHealth"), a(own, "WaterLevel"), a(own, "Holes"), table.concat(slots, ","), a(own, "Sinking"), a(own, "BerthIndex"),
=======
local function netOwner(ship)
	local r = ship and ship:FindFirstChild("HullRoot")
	if not (r and r:IsA("BasePart")) then return "-" end
	local o = r:GetNetworkOwner()
	return if o then o.Name else "server"
end
return string.format("FightStep=%s FightComplete=%s ShipsSunk=%s PracticeHits=%s AtCannon=%s | ai=%s state=%s duel=%s prov=%s health=%s/%s sinking=%s dist=%s aiOwner=%s | own health=%s/%s water=%s holes=%s patches=%s sinking=%s berth=%s ownOwner=%s | hp=%s/%s explosions=%d balls=%d",
	a(p, "FightStep"), a(p, "FightComplete"), a(p, "ShipsSunk"), a(p, "PracticeHits"), a(p, "AtCannon"),
	tostring(ai ~= nil), a(ai, "AiState"), a(ai, "DuelTargetUserId"), a(ai, "Provoked"), a(ai, "HullHealth"), a(ai, "MaxHealth"), a(ai, "Sinking"), dist, netOwner(ai),
	a(own, "HullHealth"), a(own, "MaxHealth"), a(own, "WaterLevel"), a(own, "Holes"), table.concat(slots, ","), a(own, "Sinking"), a(own, "BerthIndex"), netOwner(own),
>>>>>>> REPLACE

### N85 — Fight walkthrough: the Fight recorder and the Log read (finding 32)
<<<<<<< FIND
M2 checks (`execute_luau`). Run them in a play session, or in Edit against unparented clones, as with the GuideRules check. Expect `0 failed`:
=======
Fight recorder (Client; cycle 9 delta). It is a designed transport like the Motion probe, so report its use.
- Arm it once, after M2 step 3. It returns at once and keeps logging until play stops. It also picks up the respawned ship through `Ships.ChildAdded`. Arming it again supersedes the old recorder.
- Each event appends `name:arg@t` to the client-only LocalPlayer attribute `M2Log`, which holds at most 40 entries. `t` is `workspace:GetServerTimeNow()`.
- Judge every short-lived event from timestamp differences in the log: a 0.45 s ball flight, a 3 s toast, Loaded=false, "within N s".
- If a Log read taken after a server-confirmed event (a new `PracticeHits`) shows only `armed`, the MCP did not keep the connections. Report that as a test-environment note and judge from the server reads.
```lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = require(ReplicatedStorage.Shared.Config.Content)
local lp = Players.LocalPlayer
local run = (lp:GetAttribute("M2Run") or 0) + 1
lp:SetAttribute("M2Run", run) -- an older recorder sees this and stops logging
local names = {}
for id, index in Content.MessageIndex do names[index] = id end
local function log(entry)
	if lp:GetAttribute("M2Run") ~= run then return end
	local list = string.split(lp:GetAttribute("M2Log") or "", ";")
	if list[1] == "" then table.remove(list, 1) end
	table.insert(list, string.format("%s@%.2f", entry, workspace:GetServerTimeNow()))
	while #list > 40 do table.remove(list, 1) end
	lp:SetAttribute("M2Log", table.concat(list, ";"))
end
ReplicatedStorage.Remotes.Ui_Notify.OnClientEvent:Connect(function(index, arg)
	log(tostring(names[index] or index) .. ":" .. tostring(arg))
end)
workspace:WaitForChild("Projectiles").ChildAdded:Connect(function(ball)
	log("ball:" .. tostring(ball:GetAttribute("FromShipId")))
end)
local ships = workspace:WaitForChild("Ships")
local function watchShip(ship)
	if ship.Name ~= "Ship_" .. lp.UserId and string.sub(ship.Name, 1, 3) ~= "Ai_" then return end
	ship:GetAttributeChangedSignal("Sinking"):Connect(function() log(ship.Name .. ".Sinking:" .. tostring(ship:GetAttribute("Sinking"))) end)
	if ship.Name == "Ship_" .. lp.UserId then
		for _, cannon in ship:GetChildren() do
			if cannon:IsA("Model") and string.sub(cannon.Name, 1, 6) == "Cannon" then
				cannon:GetAttributeChangedSignal("Loaded"):Connect(function() log(cannon.Name .. ".Loaded:" .. tostring(cannon:GetAttribute("Loaded"))) end)
			end
		end
	end
end
for _, ship in ships:GetChildren() do watchShip(ship) end
ships.ChildAdded:Connect(function(ship) log("added:" .. ship.Name) watchShip(ship) end)
for _, name in { "PracticeHits", "ShipsSunk", "FightStep", "FightComplete", "AtCannon" } do
	lp:GetAttributeChangedSignal(name):Connect(function() log(name .. ":" .. tostring(lp:GetAttribute(name))) end)
end
log("armed")
return "recorder armed, run " .. run
```
Log read (Client), after each action whose effect is short-lived:
```lua
local lp = game:GetService("Players").LocalPlayer
return string.format("now=%.2f run=%s log=%s", workspace:GetServerTimeNow(), tostring(lp:GetAttribute("M2Run")), tostring(lp:GetAttribute("M2Log")))
```

M2 checks (`execute_luau`). Run them in a play session, or in Edit against unparented clones, as with the GuideRules check. Expect `0 failed`:
>>>>>>> REPLACE

### N86 — M2 checks: the actionOnTarget rows (finding 15)
<<<<<<< FIND
	{ z({ fightStep = 3, actionPrompt = "CannonPrompt" }), "Button:ActionButton" },
=======
	{ z({ fightStep = 3, actionPrompt = "CannonPrompt", actionOnTarget = true }), "Button:ActionButton" },
	{ z({ fightStep = 3, actionPrompt = "CannonPrompt", actionOnTarget = false }), "World:CannonPort2" },
>>>>>>> REPLACE

### N87 — M2 checks: pin cannonSide (finding 16)
<<<<<<< FIND
local function close(a, b, e) return a ~= nil and math.abs(a - b) <= e end
=======
for i, c in { { "CannonPort2", 5, nil, "CannonStarboard2" }, { "CannonStarboard2", -5, nil, "CannonPort2" }, { "CannonPort2", 0, nil, "CannonStarboard2" },
	{ "CannonPort2", -5, 1, "CannonPort2" }, { "CannonPort2", -5, 3, "CannonStarboard2" }, { "CannonStarboard2", 5, -3, "CannonPort2" } } do
	if R.cannonSide(c[1], c[2], c[3]) ~= c[4] then table.insert(fails, "cannonSide " .. i) end
end
local function close(a, b, e) return a ~= nil and math.abs(a - b) <= e end
>>>>>>> REPLACE

### N88 — Controls (M2): hold prompts go through the ActionButton (finding 33)
<<<<<<< FIND
- **E** triggers the nearest prompt: Man cannon, Patch hole, Bail water. The same action is `ShipHud.ActionButton`.
=======
- **E** triggers the nearest shown prompt: Man cannon, Patch hole, Bail water. The same action is `ShipHud.ActionButton`. It mirrors the nearest shown prompt and holds for HoldDuration + Ui.ActionHoldPad.
  - RepairPrompt (1.5 s) and BailPrompt (1.0 s) are hold prompts, so a tapped E never completes them.
  - For a patch or a bail, always read the ActionButton's text first, then click `ShipHud.ActionButton` (cycle 9 delta).
>>>>>>> REPLACE

### N89 — Navigation (M2): stand points where the target prompt is the nearest (finding 33)
<<<<<<< FIND
  - A patch stand point is (±6, 8, slot z), or (±6, 11, 20) on the quarterdeck. Slots 1-3 are port, at z −12, 4 and 20; slots 4-6 are starboard.
  - The bail stand point is (3, 8, 7).
=======
  - **Patch stand points** (cycle 9 delta). At each one the target prompt is the nearest shown prompt, and no CannonPrompt is within 8.
    - The old points were 3.9-5.6 studs from a CannonSeat, so E and the ActionButton manned a cannon instead.
    - Slots 1-3 are port (sx = −1), at z −12, 4 and 20. Slots 4-6 are starboard (sx = +1).
    - Slots 1/4: (sx × 7.5, 8, −16.5), 7.3 studs from the patch. Legs `{ (sx × 3.5, 8, 6), (sx × 3.5, 8, −16.5), (sx × 7.5, 8, −16.5) }`.
    - Slots 2/5: (sx × 7.5, 8, 1.5), 6.2 studs from the patch. Legs `{ (sx × 3.5, 8, 3.5), (sx × 7.5, 8, 1.5) }`.
    - Slots 3/6: (sx × 6, 11, 21), 9.1 studs from the patch. Legs `{ (sx × 3.5, 8, 6), (0, 8, 13), (0, 11, 21), (sx × 6, 11, 21) }`.
  - **The bail stand point** is (0, 8, 3.5): 7.0 studs from the BailHatch and 8.2 from the nearest CannonSeat. The leg from a cannon stand point is straight.
  - Legs start at the cannon stand point (sx × 5.5, 8, 5). They run inboard of the cannon boxes (|x| ≤ 3.5) and clear of the Capstan (x −2..2, z −14..−10).
>>>>>>> REPLACE

### N90 — M2 step 1: continue from the Proof read (finding 39)
<<<<<<< FIND
1. **Sail to the practice buoy.** Continue from M1 step 10, at the helm with the course done; do not stop play.
=======
1. **Sail to the practice buoy.** Continue from M1 step 10 and the Proof snippet, at the helm with the course done. Do not click AnchorButton or stop play.
   - Run the spar chunk before any extra Guide read: the ship is still sailing north at about 12 studs/s (cycle 9 delta).
>>>>>>> REPLACE

### N91 — M2 step 2: recovery if the ship stopped outside the zone (finding 30)
<<<<<<< FIND
   - Within 6 s: `AnchorDown=true`, `Speed < 1`, `FightStep=3`, and GuideCue Button:LeaveHelmButton.
=======
   - Within 6 s: `AnchorDown=true`, `Speed < 1`, `FightStep=3`, and GuideCue Button:LeaveHelmButton.
   - If `FightStep` still reads 2 six seconds after `AnchorDown=true`, the ship stopped outside the zone (cycle 9 delta). Recover in this order:
     1. click AnchorButton to raise the anchor;
     2. click SailUpButton to notch 1;
     3. run the spar chunk again;
     4. click AnchorButton.
>>>>>>> REPLACE

### N92 — M2 step 3: check the side rule, arm the recorder (findings 15, 16, 32)
<<<<<<< FIND
   - Click `LeaveHelmButton`, and expect `AtHelm=false`. GuideCue is World:CannonPort2 or World:CannonStarboard2, for the side the practice ship is on.
   - Run the Under-way walk (Client) with `LEGS = { Vector3.new(3, 11, 24), Vector3.new(0, 8, 14), Vector3.new(sx * 5.5, 8, 5) }`.
=======
   - Click `LeaveHelmButton`, and expect `AtHelm=false`.
     - GuideCue is World:CannonPort2 or World:CannonStarboard2, for the duel side (GuideRules.cannonSide, cycle 9 delta).
     - The duel side is the side of your ship nearer `Sparring.Center`, until the practice ship is in Duel against you. From then on it is the side that ship is on.
     - sx is −1 for CannonPort2 and +1 for CannonStarboard2.
   - Run the Under-way walk (Client) with `LEGS = { Vector3.new(3, 11, 24), Vector3.new(0, 8, 14), Vector3.new(-sx * 5.5, 8, 5) }`. This goes to the wrong-side stand point first.
     - Expect ActionButton "Man cannon" (the wrong-side aft prompt, 4.7 studs away), with GuideCue still World:CannonPort2 or World:CannonStarboard2 and never Button:ActionButton (actionOnTarget, cycle 9 delta).
   - Then run it again with `LEGS = { Vector3.new(sx * 5.5, 8, 5) }`.
   - Arm the Fight recorder (Client).
>>>>>>> REPLACE

### N93 — M2 step 4: judge the shot from the log; check PracticeGui (findings 32, 17, 20)
<<<<<<< FIND
   - Click `CannonPanel.FireButton`. Expect:
     - a ball in `Workspace.Projectiles` within 0.3 s, and `Loaded=false`;
     - within 2 s: the AI's health at 40/60, `PracticeHits=1`, `FightStep=5`, and the toast "Hit! 2 more to go".
   - A miss (no drop): wait for Loaded and repeat. Six misses in a row, with cue Button:FireButton at dist 60..85, is a HIGH issue.
=======
   - Click `CannonPanel.FireButton`, then run the Log read (Client) and the Fight snippet.
     - Judge from the log's timestamps (cycle 9 delta). A 10-25 s round trip cannot see a 0.45 s flight or a 3 s toast.
   - The log shows `ball:Ship_<UserId>` within 0.3 s of the click, and `<cannon>.Loaded:false` right after it.
   - On a hit, within 2 s of the ball:
     - `PracticeHit:2` and a `FightStepDone` entry in the log;
     - the Fight snippet reads the AI's health at 40/60, `PracticeHits=1` and `FightStep=5`;
     - a Toast still visible at the next Client read shows "Hit! 2 more to go". FightStepDone no longer overwrites it.
   - No `ball:` entry after a click on a Button:FireButton cue with Loaded true means a dead FireButton. Report a HIGH issue at once.
   - A ball with no `PracticeHit` is a miss. Wait for `Loaded:true` in the log and fire again. Six misses in a row, with cue Button:FireButton at dist 60..85, is a HIGH issue.
   - Take one screen_capture at dist 60..85. The PracticeGui label and pips must be readable (cycle 9 delta, pixel-sized).
>>>>>>> REPLACE

### N94 — M2 step 6: proof by timestamps; the ship is patched (findings 32, 29)
<<<<<<< FIND
6. **Proof.** Within 2 s of the AI's `Sinking`, run the Proof snippet. Expect `ShipsSunk >= 1`, `FightComplete=true` and `TutorialComplete=true`.
   - Take a screen_capture of the settling practice ship: confetti and empty pips.
=======
6. **Proof.** Run the Proof snippet and the Log read.
   - Expect `ShipsSunk >= 1`, `FightComplete=true` and `TutorialComplete=true`.
   - The log shows `ShipsSunk:1` within 2 s of `Ai_1.Sinking:true`, judged by the timestamp difference (cycle 9 delta).
   - The Fight snippet reads your ship at `holes=0 water=0`, with health at max: HullService.onFightComplete, the crew patches her.
   - Take a screen_capture of the settling practice ship, showing empty pips on a readable PracticeGui. The 1-s confetti is not judged.
>>>>>>> REPLACE

### N95 — M2 step 8: the respawn and one honest PracticeBack (findings 32, 45)
<<<<<<< FIND
8. **It comes back.** Within 28 s of the AI's Sinking (Sink.Seconds 8 + Ai.RespawnSeconds 15 + 5):
   - `Workspace.Ships.Ai_1` exists again, with health 60/60;
   - `state` is Patrol, Approach or Duel;
   - the toast reads "The practice ship is back!".
=======
8. **It comes back.** Run the Log read. It shows `added:Ai_1` within 28 s of `Ai_1.Sinking:true` (Sink.Seconds 8 + Ai.RespawnSeconds 15 + 5).
   - Exactly one `PracticeBack` entry follows it. There is none before it, and none without a new ship (cycle 9 delta).
   - Then the Fight snippet:
     - `Workspace.Ships.Ai_1` exists again, with health 60/60;
     - `state` is Patrol, Approach or Duel.
>>>>>>> REPLACE

### N96 — M2 step 9: reorder the loss drill to fit the flood (findings 34, 1, 29, 33)
<<<<<<< FIND
9. **Loss drill** (time box 300 s). A failure here is a MEDIUM issue, not an abort.
   1. Stay anchored. Once the AI is in Duel, man the cannon again and fire until one hit lands. Then leave the cannon and stand still at the stand point.
   2. Expect the AI to fire about every 6 s. `holes` reaches 1, then 2, then holds at 2 across 3 reads over 15 s: the mercy rule.
   3. Run the Under-way walk to a patch's stand point and press E ("Patch hole"). Expect `holes` −1, health +15, and the toast "Hole patched!".
   4. With `water` > 0, run the Under-way walk to (3, 8, 7) and press E ("Bail water"). Expect `water` to drop by 0.1.
   5. Stand still until your ship reads `sinking=true`, from water or health. Expect:
      - you are in the water, with `hp` at max and `InWater` true;
      - ReturnButton hidden;
      - the toast "Your ship will be back in 16 s ⚓".
   6. Within 19 s of Sinking, expect:
      - a new `Ship_<UserId>` at the same `berth`;
      - `AboardShipId = Ship_<UserId>`;
      - `ShipsSunk` and `FightComplete` unchanged;
      - the toast "Your ship is back!".
=======
9. **Loss drill.** A failure here is a MEDIUM issue, not an abort. Your ship starts whole (step 6), anchored and in the zone.
   1. **Provoke.** Once the AI is in Duel against you, man the cannon again and fire until one hit lands (`PracticeHit` in the log). Then leave the cannon and stand at the cannon stand point.
      - The Fight snippet reads `prov=true`, so the water cap is lifted for this duel.
   2. **Patch first.** Steps 2-5 share a 300 s time box.
      - At `holes` ≥ 1 (it may read 2 by the time you arrive), walk at once to a holed slot's patch stand point. `patches=` names the slots; see Navigation.
      - Check that ActionButton reads "Patch hole", then click `ShipHud.ActionButton`.
      - Expect `holes` −1, health +15 (capped at max), and `HolePatched` in the log.
   3. **Bail.** Water stays after a patch. While `water` > 0, walk to (0, 8, 3.5), check that ActionButton reads "Bail water", and click it.
      - Expect `water` to drop by 0.1, floored at 0.
      - If the ship sinks before this step, report step 3 as not reached (not a failure) and go on to step 5's reads.
   4. **Mercy.** Stay at the bail point. Expect `holes` to reach 2 and then hold at 2 across 2 reads taken 6 s apart, while `water` rises. The AI holds fire.
   5. **Sink.** Stand still until your ship reads `sinking=true`. Two holes fill the hold at 0.02/s. Expect:
      - you are in the water, with `hp` at max and `InWater` true;
      - ReturnButton hidden;
      - `ShipSinking:16` in the log, for the toast "Your ship will be back in 16 s ⚓".
   6. Within 19 s of `Ship_<UserId>.Sinking:true` in the log, expect:
      - a new `Ship_<UserId>` at the same `berth`;
      - `AboardShipId = Ship_<UserId>`;
      - `ShipsSunk` and `FightComplete` unchanged;
      - `ShipBack` in the log, for the toast "Your ship is back!".
>>>>>>> REPLACE

### N97 — M2 Guide reads, row 3: the wrong-side stand point (finding 15)
<<<<<<< FIND
| 3 | Fight 3 → 4 | standing: World:CannonPort2 or World:CannonStarboard2 → Button:ActionButton → seated: Wait for up to one tick |
=======
| 3 | Fight 3 → 4 | at the wrong-side stand point: World:<target> while ActionButton reads Man cannon (actionOnTarget false) → at the target stand point: Button:ActionButton → seated: Wait for up to one tick |
>>>>>>> REPLACE

### N98 — M2 Abort list: Ai_1's presence moves to M1 step 1 (finding 38)
<<<<<<< FIND
- `Remotes.Cannon_Command` is missing, or `Ai_1` does not exist within 10 s of play start.
=======
- `Remotes.Cannon_Command` is missing. (`Ai_1` within 10 s of play start is judged at M1 step 1: see the M1 Abort list.)
>>>>>>> REPLACE

### N99 — M2 Abort list: read the network owners (finding 38)
<<<<<<< FIND
- `HullRoot:GetNetworkOwner()` returns a Player on either ship.
=======
- `HullRoot:GetNetworkOwner()` returns a Player on either ship. The Fight snippet's `aiOwner` and `ownOwner` must read `server`, or `-` while a ship is missing.
>>>>>>> REPLACE

### N100 — Risk Areas: the approach fallback (finding 2)
<<<<<<< FIND
    - a respawn at the duel point after `Ai.ApproachTimeoutSeconds`;
=======
    - a respawn at the duel point after `Ai.ApproachTimeoutSeconds`, through `ShipRegistry.despawnAi`. The index is free under Deferred and Immediate signals alike, and no stale 15 s respawn or false PracticeBack follows (cycle 9 delta);
>>>>>>> REPLACE

### N101 — Gate #7 restatement: add the frequency fact (finding 28)
<<<<<<< FIND
- This cycle's evidence: the Fight walkthrough reads Humanoid.Health = MaxHealth and 0 blast objects at every read, through a win and a loss.
=======
- This cycle's evidence: the Fight walkthrough reads Humanoid.Health = MaxHealth and 0 blast objects at every read, through a win and a loss.
- Ship-only cannon fire can be repeated from M2, because the practice ship respawns. How often the violence happens is what decides the label: Minimal allows occasional mild violence, and repeated mild violence reads as Mild. That questionnaire answer is Aiden's, under the same open gate #7.
>>>>>>> REPLACE

### N102 — Notes for the Game Master: the Sloop.json counts (finding 40)
<<<<<<< FIND
    - 158 BaseParts and 157 RootWelds, each parented to its Part1;
=======
    - 175 BaseParts and 170 RootWelds plus 4 AimMotors (158/157 in M1), each RootWeld parented to its Part1;
>>>>>>> REPLACE

=== DECISION SUMMARY ===
1. HIGH, water cap lifted at the win (1 and 29, merged): accepted. Both fixes apply together.
   - The cap now holds unless FightComplete is true and a live, Provoked, not-Sinking duel targets the owner. That code is in HullService (N31).
   - onFightComplete clears holes, water and health at the win (N34, N12, N4). Health is restored too: the verifier suggested only holes and water, and a full repair is the clearer player story.
   - Either fix alone leaves a gap. With the cap rule alone, a win at 0.8 water sinks within seconds of the next duel. With the repair alone, a stray post-win ball reopens a hole and sinks the ship about 100 s later.
   - Also updated: the Overview (N1), the Balance rationale (N42) and walkthrough step 6 (N94).
2. HIGH, Destroying hook and deferred signals, plus the stale respawn and PracticeBack (2 and 45): accepted. Checked against the mirror: release runs only from the Destroying connection (ShipRegistry.luau:305-307) and is idempotent (115-140). Fixed with despawnAi (N7), `_noRespawn` and the timeout path (N35, N38), the settle end (N33) and the risk note (N100).
3. MEDIUM, shared Cannon_Command key eats Fire presses: accepted. The mirror's RateLimiter stamps every allowed call (RateLimiter.luau:29). There are now three per-kind keys and no shared key (N40, N41, N57, N72).
4. MEDIUM, sinking seat exit and unclaimed occupants: accepted (N23, N24, N11, N59).
5. MEDIUM, AI water and damage that persists: accepted. AI ships take no water, and restoreIfIdle runs on Patrol ticks (N31, N34, N36). Patrol ticks catch every case, including hits taken while patrolling, where hooking only the Duel→Patrol edge would miss some.
6. LOW, no Sinking guard on Climb or Board: accepted (N10).
7. LOW, a departed shooter keeps credit: accepted with the verifier's first option, no credit when `shooter.Parent ~= Players`. That needs no new ProjectileService API (N29).
8. LOW, no pcall around ball steps and listeners: accepted (N25, N34).
9. LOW, the leash passes HarborBounds: accepted, both ways (Leash 190 and carrot clamping) (N36, N43, N47).
10. LOW, a respawn that returns nil: accepted, with one retry, then HarborFull and the hold cleared (N8).
11. LOW, switching cannons to dodge the reload, and duplicate timers: accepted (N27, N28, N40).
12. LOW, cooldowns equal to the holds: accepted, now 1.2 s and 0.8 s (N32, N41).
13. LOW, the patrolling AI shoves characters: accepted. I chose the AiShips collision group over steering, because it holds by construction in every state, Approach toward another player included. Changes: N2, N3, N5, N6, N63, N64, N74.
14. LOW, AI C0 writes without baseC0: accepted (N39).
15. HIGH, the wrong-cannon cue loop: accepted. Changes: the actionOnTarget snapshot field, a getActionPrompt dep written inline so HudController gets no new top-level local, rule 6, a check row, and a walkthrough read at the wrong-side stand point without sitting (N13, N18, N19, N22, N86, N92, N97).
16. MEDIUM, cannonTarget flips during Approach: accepted.
    - The new pure GuideRules.cannonSide predicts from the centre side, and uses the live X with hysteresis only once the ship is in Duel against you (N20, N22, N87).
    - AiShipService's s tie rule is now explicit (N37). Hysteresis is dropped on the prediction because an anchored ship does not move, and with it the prediction mirrors the AI's rule exactly.
17. MEDIUM, toasts overwritten: accepted with the first option: skip showToast for FightStepDone within Ui.ToastSeconds, and keep the pulse (N16). M1's StepDone is untouched.
18. MEDIUM, ReloadFill covers FIRE: accepted (N50, N56).
19. MEDIUM, FIRE spacing: accepted. Checked: x 0.86..0.98, y 0.27..0.41, 0.03 clear of PitchColumn (0.83) and of LeaveCannonButton (0.44). Its pointer spans y 0.193..0.263, below HullGauge at 0.185 (N50, N52).
20. MEDIUM, PracticeGui unreadable at range: accepted (N55, plus the capture in N93).
21. MEDIUM, cannon fire near the berths: accepted, with a correction. The claim that balls "chip other players' hulls" is wrong: applyHit rule 3 already refuses player balls on player ships, so those land as "World" with no damage. The splash-and-puff harassment point stands. So CannonPrompt and Fire are refused outside SparringWaters until M5, with the InSparringOnly filter (N26, N40, N17, N48, N49, N67, N68, N72).
22. LOW, the clipping rule: accepted (N53, N73).
23. LOW, the CannonMath load and the local ceiling: accepted (N21).
24. LOW, the finder over a sinking ship: accepted (N14).
25. LOW, GateArrow conflicts with the guide: accepted, modified. It hides inside SparringWaters rather than showing only at FightStep 1, because a ship respawned at its berth at FightStep ≥ 2 still needs the helm direction: the guide's edge arrow never shows at the helm (N15).
26. LOW, the Leak toast in the first fight: accepted (N30, N54).
27. LOW, the HullGauge is tiny: accepted, both options (no icons, and 0.06 tall at y 0.125) (N51).
28. LOW, gate #7 frequency and the wording: accepted (N101, N44). This restates open gate #7 and adds no new gate.
29. HIGH: merged into item 1.
30. HIGH, spar returns too early: accepted. The chunk stops within 60 studs, then step 2 anchors, with a recovery path (N78, N79, N91).
31. HIGH, round budget: accepted. The budget is 110, with a slimmer regression (N75, N81).
32. HIGH, events too short to observe: accepted.
    - The Fight recorder and the Log read are added, and steps 4, 6, 8 and 9 are judged by timestamp (N85, N93, N94, N95, N96).
    - Risk: whether the MCP keeps the recorder's connections alive after the chunk returns is not proven. The Motion probe's explicit Disconnect suggests it does. A fallback rule is included.
33. MEDIUM, stand points nearer a CannonPrompt, and tapped hold prompts: accepted.
    - I recomputed every distance: slots 1/4 are 7.27 from the patch and 8.15 from the nearest seat; slots 2/5 are 6.23 and 8.15; slots 3/6 are 9.11 and 13.2; the bail point is 6.96 from the hatch and 8.17 from the nearest seat.
    - Changes are in N88 and N89. The precedence item is in next_planned (N77).
34. MEDIUM, loss drill order: accepted, with "holes ≥ 1", since a 2nd hole may open during the walk, and a not-reached rule for the bail (N96).
35. MEDIUM, the Test 8 VM cache: accepted (N9, N74, N58).
36. MEDIUM, the check-specs spec: accepted. I verified that the tested block exists at `C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/scratchpad/m2verify/sloopblock.mjs` (7 checks, 127 + 7 = 134) and that the helpers exist in check-specs.orig.mjs. The block is inlined verbatim (N46, N60).
37. MEDIUM, the restore path after step e: accepted (N62, N65).
38. MEDIUM, contradictory abort rules: accepted (N82, N83, N84, N98, N99).
39. LOW, step 11 and ongoing sailing: accepted (N75, N80, N90).
40. LOW, Sloop.mjs notes print 163/162: accepted. Confirmed against the scratch Sloop.mjs:290-300 (N45, N102).
41. LOW, the backup inflates the Interactable count: accepted (N61, N70).
42. LOW, the backup is not in the publisher pre-flight: accepted (N76).
43. LOW, a from-scratch rebuild gives a second BailHatch: accepted (N66, N69).
44. LOW, the MaxHealth grep misses compound writes: accepted (N71).
45. Merged into item 2.

None rejected. Only item 21 was partly wrong, and its fix still stands.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
