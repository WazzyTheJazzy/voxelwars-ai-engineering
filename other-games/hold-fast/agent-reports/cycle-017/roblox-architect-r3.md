=== CYCLE 17 PATCHES R3 ===
Against C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/8f989eb9-4744-44a1-b0f1-c4c2a555b19c/scratchpad/c17design/architecture.patched2.md. The patches are in file order. Each FIND occurs exactly once (checked with Grep), and no two FINDs overlap. I have no Studio access. I checked the mirror-16a claims against gamemaster/src-mirror (HelmService.luau:205-224, ShipController.luau:186-200, Balance.luau:112-135, PlayerData.luau:1306-1314 and :1561-1564, Main.server.luau:528-529, CargoService.luau:1011-1013). For the Studio reads (HarborSafeZone size (520, 200, 560), Berth-3 HullRoot x -25) I relied on the verifiers' quotes.

### N1 — Decisions: Sinking ship and the carry check (r3)
<<<<<<< FIND
- a thief whose own ship is inside it, or who has no ship, cannot grab.
=======
- a thief cannot grab when his own ship is inside it, is Sinking, or is missing (r3 adds Sinking);
  - a carry lets go while the carrier's own ship is missing, Sinking, inside the grown zone or Protected (r3). An unhelmed ship keeps sailing until `Ship.EmptyGraceSeconds` after its last crew leaves, so it can drift into the band during a carry.
>>>>>>> REPLACE

### N2 — Service tree: CargoService names letGoUnanswerable
<<<<<<< FIND
letGoFromShip, the Studio synthetic carry;
=======
letGoFromShip, [r3] letGoUnanswerable, the Studio synthetic carry;
>>>>>>> REPLACE

### N3 — HullService rule 2 lists the shooter-ship zone rule (r2)
<<<<<<< FIND
- the target HullRoot is outside every SafeZone grown by `Steal.SafeZoneMarginStuds`;
=======
- the target HullRoot is outside every SafeZone grown by `Steal.SafeZoneMarginStuds`;
     - the firing ship's HullRoot is outside it too (r2);
>>>>>>> REPLACE

### N4 — Data Flow check 11: Sinking thief ship
<<<<<<< FIND
A thief with no ship cannot grab (r2);
=======
A thief with no ship, or with a Sinking one, cannot grab (r2, r3);
>>>>>>> REPLACE

### N5 — Steal rules: Sinking thief ship
<<<<<<< FIND
A thief with no ship cannot grab (r2), because his carry must stay answerable by a landed hit on his ship.
=======
A thief with no ship, or with a Sinking one (r3), cannot grab, because his carry must stay answerable by a landed hit on his ship. A Sinking ship takes no hit (HullService rule 1) and respawns at its berth, in safe water.
>>>>>>> REPLACE

### N6 — Steal rules: the carry stays answerable for its whole length
<<<<<<< FIND
Until M5d, crew means the owner alone, so nobody can sail that ship into safe water during his carry. M5d re-checks this.
=======
StealService's Heartbeat (`Steal.CheckHz`) keeps the carry answerable for its whole length (r3). Two gaps make this necessary. An unhelmed ship keeps its SailNotch until `Ship.EmptyGraceSeconds` (5) after its last crew leaves (StopWhenEmpty), which is far enough to sail into the 40-stud band. A carrier whose session stops writing counts as Protected. So while the carrier's own ship is missing, Sinking, inside the grown zone or Protected, the chest lets go (`CargoService.letGoUnanswerable`). M5d extends this to crews.
>>>>>>> REPLACE

### N7 — Let go list: the unanswerable-carry path
<<<<<<< FIND
- the thief leaving: `CargoService.clear` covers carried, racked and held stolen chests;
=======
- the carrier's own ship becoming unanswerable (r3): StealService's Heartbeat calls `CargoService.letGoUnanswerable` at `Steal.CheckHz` while that ship is missing, Sinking, inside the grown zone, or Protected (a session that cannot write);
  - the thief leaving: `CargoService.clear` covers carried, racked and held stolen chests;
>>>>>>> REPLACE

### N8 — Balance CheckHz row names the carry check
<<<<<<< FIND
The prompt, Protected and pair-lock refresh runs 4 times a second
=======
The prompt, Protected and pair-lock refresh, and the carry check (r3), run 4 times a second
>>>>>>> REPLACE

### N9 — Headroom row: StealService gains 2 top-level locals
<<<<<<< FIND
| StealRules / StealService | new | about 4 / about 82 | +196 / +118 (measured in Studio Edit by the r2 verifier; r2 adds no top-level local to either) |
=======
| StealRules / StealService | new | about 4 / about 84 | +196 / +116 (the r2 verifier measured +118 in Studio Edit; r2 adds no top-level local; r3 adds 2 to StealService: `_warnedCarry`, `carryUnanswerable`) |
>>>>>>> REPLACE

### N10 — StealRules.GrabFacts comment
<<<<<<< FIND
-- [r2] the thief has no ship, or its HullRoot is inside the grown SafeZone
=======
-- [r2, r3] the thief has no ship, it is Sinking, or its HullRoot is inside the grown SafeZone
>>>>>>> REPLACE

### N11 — E12 anchor keeps clear's header comment on its function
<<<<<<< FIND
Above `function CargoService.clear`, add (r2):
=======
Above clear's header comment (`-- Main's leave, first of every clear: the carried chest, the rack of the player's ship, the held`; unique in mirror 16a), add (r2), so that the comment stays on its function:
>>>>>>> REPLACE

### N12 — E13b: CargoService.letGoUnanswerable
<<<<<<< FIND
- **E14. Studio-only functions:** after `CargoService.devState`, add:
=======
- **E13b. letGoUnanswerable** (r3): right after `CargoService.letGoFromShip` (E13), add:
```lua
-- [cycle 17 r3] StealService's Heartbeat (OpenSea only): a real carrier's stolen chest lets go while
-- the hit that answers the carry could not land (unanswerable(carrier) is true). Studio synthetic
-- carries are not in _carried. Returns how many let go.
function CargoService.letGoUnanswerable(unanswerable: (Player) -> boolean): number
	local released = 0
	for player, item in table.clone(_carried) do
		if item.stolenFromUserId ~= nil and _carried[player] == item and unanswerable(player) then
			releaseStolen(item)
			released += 1
		end
	end
	return released
end
```
  - **E14. Studio-only functions:** after `CargoService.devState`, add:
>>>>>>> REPLACE

### N13 — CargoService INTERACTION
<<<<<<< FIND
StealService (grabFromRack, canGrab, stealableItem, letGoFromShip, dev*)
=======
StealService (grabFromRack, canGrab, stealableItem, letGoFromShip, letGoUnanswerable, dev*)
>>>>>>> REPLACE

### N14 — HullService applyHit comment, line 1 (findings 2 and 15)
<<<<<<< FIND
-- StealService's decider allows it (the target HullRoot outside every SafeZone grown by 40, and
=======
-- StealService's decider allows it (neither the target's nor the firing ship's HullRoot inside a
>>>>>>> REPLACE

### N15 — HullService applyHit comment, line 2
<<<<<<< FIND
-- neither shooter nor target Protected). No decider: no hit (fail closed). Harbor mode never enters
=======
-- SafeZone grown by 40 (r2), and neither shooter nor target Protected). No decider: no hit (fail
	-- closed). Harbor mode never enters
>>>>>>> REPLACE

### N16 — StealService: carry-check warning flag
<<<<<<< FIND
local _warned: { [Model]: boolean } = {}
=======
local _warned: { [Model]: boolean } = {}
local _warnedCarry = false -- [r3] one warning for the carry check
>>>>>>> REPLACE

### N17 — StealService grabFacts: a Sinking thief ship refuses (findings 1 and 5)
<<<<<<< FIND
thiefShipInZone = thiefHull == nil or inGrownZone(thiefHull.Position),
=======
thiefShipInZone = thiefShip == nil
			or thiefHull == nil
			or thiefShip:GetAttribute("Sinking") == true -- [r3] takes no hit (rule 1), respawns at its berth
			or inGrownZone(thiefHull.Position),
>>>>>>> REPLACE

### N18 — StealService: carryUnanswerable
<<<<<<< FIND
local function onHeartbeat(dt: number)
=======
-- [cycle 17 r3] A carry stays answerable only while a landed hit on the carrier's own ship could land
-- (pvpAllowed's target side): the ship exists, is not Sinking (HullService rule 1), its HullRoot is
-- outside the grown zone, and the carrier is not Protected (a session that cannot write fails closed).
-- An unhelmed ship keeps its SailNotch until Ship.EmptyGraceSeconds after its last crew leaves
-- (StopWhenEmpty), which is far enough to cross into the 40-stud band during a carry.
local function carryUnanswerable(carrier: Player): boolean
	local own = ShipRegistry.getShip(carrier)
	local root = if own then findPart(own, HULL_ROOT_NAME) else nil
	return own == nil
		or root == nil
		or own:GetAttribute("Sinking") == true
		or inGrownZone(root.Position)
		or isPlayerProtected(carrier)
end

local function onHeartbeat(dt: number)
>>>>>>> REPLACE

### N19 — StealService onHeartbeat: run the carry check
<<<<<<< FIND
for key, untilAt in _shieldUntil do -- [r2] expired shields (keyed by owner)
=======
local carryOk, carryErr = pcall(CargoService.letGoUnanswerable, carryUnanswerable) -- [r3]
	if not carryOk and not _warnedCarry then
		_warnedCarry = true -- one line per server
		warn("StealService: the carry check failed: " .. tostring(carryErr))
	end
	for key, untilAt in _shieldUntil do -- [r2] expired shields (keyed by owner)
>>>>>>> REPLACE

### N20 — Terms, Shorthands: SaveNow and PeekStore
<<<<<<< FIND
- 'RaidMe', 'RivalLetGo', 'RivalBank', 'HitOwn' and 'StealRay' each take only the name.
=======
- 'RaidMe', 'RivalLetGo', 'RivalBank', 'HitOwn' and 'StealRay' each take only the name.
        - 'SaveNow' is `DH("SaveNow", "<name>")`. 'PeekStore' (and 'PeekStore A/B') is `DH("PeekStore", <UserId>)`, where the UserId is a number. Main forwards it to PlayerData.devPeekStore, which returns `bad arguments` for a name.
>>>>>>> REPLACE

### N21 — Terms, Apron moves: east
<<<<<<< FIND
- west: `CFrame.new(-345, 52, 110)`. That puts the raw zone at x -605..-85 and the grown zone at -645..-45;
=======
- west: `CFrame.new(-345, 52, 110)`. That puts the raw zone at x -605..-85 and the grown zone at -645..-45;
      - east: `CFrame.new(255, 52, 110)`. That puts the raw zone at x -5..515 and the grown zone at -45..555. Your Berth-3 HullRoot (x -25) is inside the grown zone only, and a port rival (x -65) and its stand point are outside it;
>>>>>>> REPLACE

### N22 — Render gate names N3's E
<<<<<<< FIND
(the Steal hold, BankPrompt, the cannon force-hold, N2's and N4's E)
=======
(the Steal hold, BankPrompt, the cannon force-hold, and N2's, N3's and N4's E)
>>>>>>> REPLACE

### N23 — Helpers: install in step 6
<<<<<<< FIND
Install them after D0 (which reads helpers=false) and before session H: run `node scripts/build-install.mjs --out <scratch>/install.luau` and execute the output in Edit.
=======
Install them in step 6, after the roblox-playtester's PASS (step 5) and before session H, as CLAUDE.md step 6 says: run `node scripts/build-install.mjs --out <scratch>/install.luau` and execute the output in Edit. D0 (step 0) reads helpers=false. Neither the step-3 listing nor Test 1's 47 counts a helper.
>>>>>>> REPLACE

### N24 — Step 8: re-run D0 after the uninstall
<<<<<<< FIND
Step 8 runs scripts/Uninstall.luau in Edit (`AgentHelpers removed (2): …`) before roblox-publisher.
=======
Step 8 runs scripts/Uninstall.luau in Edit (`AgentHelpers removed (2): …`) before roblox-publisher. It then re-runs D0 and expects `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false` (all Dev attributes cleared).
>>>>>>> REPLACE

### N25 — Reviewer focus: r3 checks
<<<<<<< FIND
grabFacts refuses a thief with no ship or with his ship inside it (r2);
=======
grabFacts refuses a thief with no ship, with a Sinking one, or with his ship inside it (r2, r3). StealService's Heartbeat runs carryUnanswerable through CargoService.letGoUnanswerable, under a pcall with one warning. A real carry lets go while the carrier's ship is missing, Sinking, inside the zone or Protected (r3);
>>>>>>> REPLACE

### N26 — TH8: a live thiefShipInZone refusal
<<<<<<< FIND
`DH("SpawnRival", "<name>", 0, "port")` → `rival=Rival_2 key=-1002 …`;
=======
`DH("SpawnRival", "<name>", 0, "port")` → `rival=Rival_2 key=-1002 …`;
         - apron east; within 0.5 s the Steal read has `rival.prompt=true`;
         - teleport to the stand point and run the Steal hold (`Rival_2`) → `enabled=true`. After 1 s, `last=refused safezone` and `Carrying=false`: your own ship's HullRoot (x -25) is inside the grown zone only (r2);
         - apron away;
>>>>>>> REPLACE

### N27 — TH13b: an unanswerable carry lets go (r3)
<<<<<<< FIND
- TH14: the console shows no error and no `StealService:` warn.
=======
- TH13b, an unanswerable carry lets go (r3; the apron is still away from TH12):
         - SpawnRival (port) → `Rival_9 key=-1009 …`;
         - teleport to the stand point and hold → grabbed;
         - apron back, so your Berth-3 HullRoot is inside the zone;
         - within 1 s: `Carrying=false`; the Steal read has no `cargo.carrying` key and has `cargo.floatingFor["-1009"]=1`; after this grab's 41, the toasts contain 42;
         - apron away.
       - TH14: the console shows no error and no `StealService:` warn.
>>>>>>> REPLACE

### N28 — V5: wait for the fall, then Face
<<<<<<< FIND
- teleport to own-local (-5.5, 8, -5) and seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true. Wait 1.5 s (Cannon.LoadSeconds 1) before the first Fire;
=======
- teleport to own-local (-5.5, 8, -5) and wait 2 s. Run Face with `own.CannonPort1.CannonSeat`, then seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true. Wait 1.5 s (Cannon.LoadSeconds 1) before the first Fire;
>>>>>>> REPLACE

### N29 — V9: the ShieldEnd reason
<<<<<<< FIND
- GiveChest Gilded 1; ShieldEnd own (V6's shield is keyed by your UserId); SpawnRival (port); RaidMe → grabbed;
=======
- GiveChest Gilded 1; ShieldEnd own (a guard only: V7 already ended V6's shield, and V8 set none); SpawnRival (port); RaidMe → grabbed;
>>>>>>> REPLACE

### N30 — P1: the AimDown signal is pvp
<<<<<<< FIND
Then Fire 3 shots, each at least 3.5 s after the previous one, with AimDown as in V5;
=======
Then Fire up to 3 shots, each at least 3.5 s after the previous one. If `pvp` still reads "" 2 s after a shot, send AimDown before the next one. Here the hull stays 100 either way, so `rival.hull` cannot tell a miss from a refusal;
>>>>>>> REPLACE

### N31 — P3b: a live shooterzone refusal
<<<<<<< FIND
- Fire twice, 3.5 s apart → `rival.hull` stays 80, `pvp=refused zone`, and `rival.prompt=false`.
=======
- Fire twice, 3.5 s apart → `rival.hull` stays 80, `pvp=refused zone`, and `rival.prompt=false`.
       - P3b, the shooter in the band (r2):
         - apron east;
         - `DH("Mode", -25, 110)` → `inSafe=false` (outside the raw zone, so the cannon still fires);
         - Fire twice, 3.5 s apart → `rival.hull` stays 80, `pvp=refused shooterzone`, and `rival.prompt=true`.
>>>>>>> REPLACE

### N32 — N4: own-local frame
<<<<<<< FIND
- N4: teleport to (3, 8, -2); Face with `own.CannonStarboard1.CannonSeat`.
=======
- N4: teleport to own-local (3, 8, -2) (the hatch stand point), run Face with `own.CannonStarboard1.CannonSeat` and wait 1 s.
>>>>>>> REPLACE

### N33 — M5d amend: the ship can already sail itself in
<<<<<<< FIND
re-check the grab's thiefShipInZone fact for crews (a crewmate could sail the thief's ship into safe water during his carry, where the let-go hit cannot land)
=======
extend the grab's thiefShipInZone fact and the carry check (StealService.carryUnanswerable, r3) to crews. An unhelmed ship can already sail itself into safe water for Ship.EmptyGraceSeconds after its last crew leaves, and a crewmate at the helm could keep sailing it there; the carry check lets the chest go in both cases. Decide whose ship answers a crew carry
>>>>>>> REPLACE

### N34 — L14 setup
<<<<<<< FIND
both ships are anchored at sea, more than 40 studs outside the harbor apron. A has a non-personal chest on the rack.
=======
both ships are anchored at sea, more than 40 studs outside the harbor apron (C's ship too, when C takes the bank step). A has at least two non-personal chests on the rack.
>>>>>>> REPLACE

### N35 — L14 hit while B still carries
<<<<<<< FIND
A fires at B's ship and lands a hit.
=======
While B still carries the chest (before B stows it), A fires at B's ship and lands a hit.
>>>>>>> REPLACE

### N36 — Risk Areas: proof list includes TH13b
<<<<<<< FIND
- thief side: TH4, TH5 and TH8-TH13;
=======
- thief side: TH4, TH5, TH8-TH13 and TH13b;
>>>>>>> REPLACE

### N37 — Risk Areas: LOW r3 entry
<<<<<<< FIND
Accepted while dark. M5c2 adds a stow travel-time floor for stolen chests before M5g.
=======
Accepted while dark. M5c2 adds a stow travel-time floor for stolen chests before M5g.
- **LOW [cycle 17 r3]: an unanswerable carry lets go.** While a carrier's own ship is missing, Sinking, inside the grown zone or Protected, StealService's Heartbeat (OpenSea only) calls `CargoService.letGoUnanswerable` (releaseStolen, ChestSlipped). This also covers a thief whose session stops writing mid-carry (Unsaved, handing off): the rule fails closed in the victim's favour, and value is conserved. Harbor never runs it. Proof: TH13b and the reviewer's walk.
>>>>>>> REPLACE

=== DECISION SUMMARY R3 ===
1. FOLD (as N17 and N10, merged with finding 5). A Sinking ship takes no hit, so a carry that starts from it can never be answered. With N18/N19 the carry would also let go within 0.25 s.
2. FOLD (N14 and N15, merged with finding 15). The comment now names the firing-ship zone rule. I also folded the same gap in the prose rule list (N3).
3. FOLD (N11). Confirmed in mirror 16a: CargoService.luau:1011-1013 has the header comment directly above `function CargoService.clear`.
4. FOLD, with a corrected reason (N6, N7, N8, N9, N12, N13, N16, N18, N19, N25, N27, N33, N37). The claim "a ship left at the helm keeps sailing" is only partly true. HelmService.releaseHelm (mirror :205-224) does leave the notches alone. But ShipController.stepShip (:190-200) stops an empty player ship after Ship.EmptyGraceSeconds 5 (StopWhenEmpty = true; Balance :134-135), and it then slows at 4 studs/s². So an unhelmed ship drifts about 60 studs at 12 studs/s, plus about 18 studs while slowing: still enough to cross into the 40-stud band during a carry. The Protected-mid-carry gap (canWrite false, so isPlayerProtected fails closed) is real as stated (PlayerData :1306-1314). I adopted the verifier's code with these changes:
   - StealService gains 2 top-level locals, so its headroom goes from +118 to +116 (N9).
   - The drill uses "apron back" (a Terms move) instead of a PivotTo, and is numbered TH13b so it does not collide with cycle 16's X1 rows.
   - Every existing carry drill (TH4-TH13, the Steal walkthrough steps 7-9) runs with the apron away, so none of them changes.
5. FOLD (merged into N17, plus N4 and N5). The grab now refuses a Sinking thief ship before the grab can end the thief's protection, set the shield or set the pair lock.
6. FOLD (N32). Without the own-local frame, N4 would put you in the water and every N4 line would fail falsely.
7. FOLD (N21, N26, N31). The geometry checks out against the verifier's Studio read. A raw zone of -5..515 leaves the shooter at x -25 outside it, so the cannon still fires and the refusal is `shooterzone`. A grown zone of -45..555 leaves the rival (x -65) and the stand point outside it. The TH8 refusal comes before any pair lock or shield, and the apron is away again before the real grab, so the r3 carry check does not fire there.
8. FOLD (N23). The step-3 listing and Test 1 must not count GameStateBridge or AgentControl.
9. FOLD (N29). V7's ShieldEnd ended V6's shield, and V8's refused raid set none.
10. FOLD (N28). This waits for the 3-stud teleport fall and runs the Face step, as P1 and P2 do.
11. FOLD (N30). In P1 the hull stays 100 whether the shot was refused or missed, so `pvp` is the signal to watch.
12. FOLD (N22).
13. FOLD (N20). Confirmed in the mirror: Main.server.luau:528-529 forwards PeekStore, and PlayerData.devPeekStore (:1561-1564) returns `bad arguments` unless it gets a number.
14. FOLD (N34, N35). letGoFromShip lets go only a chest that is still carried. Two chests keep "Grab again" possible after the shield. C's ship must also be outside the band (r2, and now r3).
15. FOLD (merged with finding 2 as N14 and N15). It is the same comment at the same line, so one patch serves both findings.
16. FOLD (N24). This matches cycle 16's proof that helpers=false after the uninstall.
Unchanged: live servers stay dark. Every r3 path runs only inside StealService's OpenSea-only Heartbeat or grab, and the Harbor-mode CargoService paths are byte-identical. PlayerSchema is byte-identical. There is no new remote, Balance row, part, tag or attribute.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE