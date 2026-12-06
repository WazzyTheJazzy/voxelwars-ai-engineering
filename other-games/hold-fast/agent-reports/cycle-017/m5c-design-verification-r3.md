# Cycle 17 M5c design, round 3: verifier findings on the R2 changes (workflow wf_2542c428-a39)

The architect folded these into the R3 list (roblox-architect-r3.md); its DECISION SUMMARY R3 gives every FOLD/REJECT.

## r2-code: PASS (3)

1. [MEDIUM] architecture.patched2.md StealService block, grabFacts (r3/fmt StealService.luau:244-262); StealRules GrabFacts.thiefShipInZone comment (StealRules.luau:23): R2 meant the new thiefShipInZone fact to keep every carry answerable by a hit on the thief's own ship. A thief whose own ship is Sinking still passes it, though: the ship can be outside the grown zone with its HullRoot present. HullService.applyHit returns false for a Sinking ship (rule 1), so no hit can land on it. After the settle the ship is released, getShip goes nil, and the ship respawns at a berth more than 40 studs inside the apron. Once sunk, nothing answers the carry: letGoFromShip runs only on a landed hit, and CargoService's onShipDespawning lets go only synthetic carries. Scenario: the victim (or an AI duel) sinks the thief's ship while the thief stands on the victim's deck. The thief finishes the 2 s hold, then swims to his respawned berth ship and stows (a carrier cannot helm, so this is the only route). R2's verifier rated the same dodge MEDIUM when the ship was parked in the band instead of sinking. Only the pre-grab case is open: a hit that sinks the ship mid-carry still lands and fires onHit first.
   FIX: In grabFacts replace the r2 line
```lua
		thiefShipInZone = thiefHull == nil or inGrownZone(thiefHull.Position),
```
with
```lua
		-- [r2] no ship, a Sinking ship (rule 1: it takes no hit) or a ship inside the grown zone: the
		-- carry would not be answerable by a hit on the thief's own ship
		thiefShipInZone = thiefShip == nil
			or thiefHull == nil
			or thiefShip:GetAttribute("Sinking") == true
			or inGrownZone(thiefHull.Position),
```
and in StealRules.GrabFacts change the field comment to `-- [r2] the thief has no ship, or it is Sinking, or its HullRoot is inside the grown SafeZone`. This adds no top-level local, so StealService stays at +118. The S1 row `{ { thiefShipInZone = true }, "safezone" }` already covers the pure side. Optionally add a steal-safety row: thief ship Sinking gives `refused safezone`.

2. [LOW] architecture.patched2.md HullService applyHit block (r3/fmt HullService.luau, the rule 2-3 comment inside applyHit): After R2 the in-code comment is stale. It still describes the decider as "the target HullRoot outside every SafeZone grown by 40, and neither shooter nor target Protected". The decider now also refuses when the firing ship's HullRoot is inside the grown zone (shooterInZone). The behaviour is correct; only the comment that reviewers read as the rule is wrong.
   FIX: Replace the two comment lines
```lua
	-- StealService's decider allows it (the target HullRoot outside every SafeZone grown by 40, and
	-- neither shooter nor target Protected). No decider: no hit (fail closed). Harbor mode never enters
```
with
```lua
	-- StealService's decider allows it (the target's and the firing ship's HullRoots outside every
	-- SafeZone grown by 40, and neither shooter nor target Protected). No decider: no hit (fail
	-- closed). Harbor mode never enters
```

3. [LOW] architecture.patched2.md CargoService E12 bullet 'Above `function CargoService.clear`, add (r2)' (~line 7592): Taken literally, the wording places letGoInClear between clear's header comment ("-- Main's leave, first of every clear: …") and `function CargoService.clear`. That separates the doc comment from its function. It compiles either way: releaseStolen (:544) and forget (:191) come first. The r3 build put the block above the header comment instead.
   FIX: Reword the bullet as: Above clear's header comment (`-- Main's leave, first of every clear: the carried chest, the rack of the player's ship, the held`), add (r2): … That anchor is unique in mirror 16a.

Verified:
- Rebuild: r3/splice.py is round 2's splice remapped to architecture.patched2.md, with difflib line mapping and all 35 block starts re-pointed. It adds the r2 changes: the letGoInClear block (doc 7593), the three destroy sites calling letGoInClear, and the HudController two-line `_cargo` anchor (doc 8967 -> 8973) through rep(). Every FIND matched exactly once (71 'ok' anchors, 0 fail). In mirror 16a the bare `treasureRowDone = false,` occurs at :466 and inside :637. The two-line anchor is unique, and the built file has `exclusive = nil, exclusiveBusy = false,` only at :480-481 in the literal.
- Scope: r3/src minus r2/src is exactly R2's code delta. CargoService gains canGrab IsDescendantOf, letGoInClear and its 3 call sites. StealRules gains 2 type fields, thiefShipInZone in grabRefusal and shooterInZone in hitAllowed. StealService gains _shieldUntil keyed by owner at 7 sites, the Heartbeat sweep, thiefShip/thiefHull in grabFacts, firingRoot/shooterInZone in pvpAllowed, and the `refused shooterzone` verdict. The other 9 changed scripts are byte-identical to r2. The tree holds 47 scripts: 10 differ from the mirror and 2 are new. PlayerSchema is unchanged.
- --!strict by reading: ownerKeyOf is defined before shieldUntilOf. victimKey is a local in onGrab before its use. ShipRegistry.getShip(Player): Model? exists. findPart takes Instance, so firingShip: Model is fine. `(item.model :: Model)` is a valid downcast from Model?. letGoInClear(item: CargoItem) uses releaseStolen and forget, both defined earlier. Rack chests are parented under the ship (stowInto -> adoptPart sets inst.Parent = ship), so the new IsDescendantOf test never wrongly empties canGrab. Assigning nil to existing keys while iterating _shieldUntil is legal. No r2 line yields.
- StyLua (vendor stylua.exe, gamemaster/stylua.toml): the R2 lines need no reformatting. The formatted r3/fmt tree passes --check with exit 0. Selene (std roblox) on the 12 changed or new formatted files: 0 errors, 0 warnings, 0 parse errors.
- Foreman mirror-gate on r3/gm, a scratch copy of the whole 47-script formatted tree with gamemaster's foreman.json, selene.toml, stylua.toml, releases/.schema-snapshot.json and r2's 47-count manifest. remote-audit 0 (handlers 9, callers 9), exploit-lint 0, content-lint 0, schema-guard 0 (v2, hash 36631f4f719c5d56, equal to the snapshot), selene 0, stylua 0. 'MIRROR GATE PASSED — 47 mirrored script(s)', blocking 0, exit 0.
- Studio Edit (65a174e4…, read-only; loadstring compile only; nothing written). All 10 live Sources are byte-equal to mirror 16a. The hunks applied in memory produce exactly the formatted byte counts. Headroom base -> patched: Balance +195 -> +195, Content +163 -> +163, ShipRegistry +141 -> +136, BoardingService +140 -> +140, PlayerData +80 -> +80, CargoService +107 -> +99 (doc: about +99), BankService +155 -> +153, HullService +139 -> +137, Main +126 -> +125, HudController +33 -> +33 (at least +30). StealRules +196. StealService +118, measured on the exact raw source (27749 bytes, checksum equal to the local file). Every Source compiles.
- S1 on the r3 StealRules (6320 bytes, loadstring, pure): every doc row, including the new thiefShipInZone grab row and hitShooterZone, gives '0 failed'; the module is frozen. Extra r3 rows also pass: pairlock is checked before thiefShipInZone; thiefShipInZone is checked before standing, hold and notsaving; shooterInZone combined with Protected or Harbor still refuses. A HitFacts table without shooterInZone would be allowed at runtime. Both callers build typed literals that include it, so --!strict guards this.
- S2 on the patched Balance and Content (live Source plus hunks, loadstring, pure): message indices are 37..43. Widths are 231/219/218/241/195/167/243, all at most 338. The output is 'steal=2/300/40/25/25/900/1.5 cooldown=1.6 protected=3 open=false', #Messages is 43 and Balance.Steal is frozen. PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft is 3, so the init assert holds. PlayerSchema is pure.
- Harbor parity: in CargoService.clear, the only difference from mirror 16a is the `stolenFromUserId ~= nil` branch at the 3 sites. Harbor never sets stolenFromUserId, so it always takes forget() as in M4. canGrab, letGoInClear and all of StealService/StealRules are reachable only after StealService.init binds, which needs OpenSea and the BankZone check. HullService's Harbor rules are unchanged by R2.
- No new attribute in any mode: R2 adds no SetAttribute. StealService still writes only the prompt's NotOwnShip and WhenEmptyHanded attributes, on OpenSea prompts, as in r2. The shield and Protected stay in server memory.
- Drill behaviour under the R2 code. TH4-TH13 and V5/P1/P2 fire or grab with the apron away and your ship at Berth 3 (-25, 0, 110), so thiefShipInZone and shooterInZone are false. In P3 (apron west) the grown zone spans x -645..-45: Rival (-65) is inside and your ship (-25) is outside. The decider checks targetInZone before shooterInZone, so 'refused zone' is still the expected verdict. The owner-keyed shield needs the 'ShieldEnd own' added in V7. In V9 that step is harmless but redundant, since V7 already ended V6's shield and V7/V8 set none.
- No repo edits and no git writes; scratch only under c17design/r3 (splice.py, linemap.py, gen.py, hunks.py, c1-c4.luau, src, fmt, gm, r2diff.txt). The untracked cycle-017 *-r2.md reports in the repo are not from this run.

## r2-safety: NEEDS FIXES (2)

1. [MEDIUM] architecture.patched2.md: StealService grabFacts (:8323-8341, thiefShipInZone), the Steal rules text (:4766-4767 'Until M5d, crew means the owner alone, so nobody can sail that ship into safe water during his carry'), Decisions 'Safe water is no shelter' (:1452-1457), the M5d amend (:17558). Checked against mirror 16a HelmService/ShipController/BoardingService/CargoService.: R2 checks the thief's ship only when he grabs. The document claims the ship cannot reach safe water during the carry, and that claim is false in mirror 16a. HelmService.releaseHelm (:205-224) clears only Helmsman/AtHelm and never touches ShipController's notches. Only HullService.setHalted (Sinking) stops a ship (ShipController :187-188, :383; the one caller is HullService :392). So a ship left at the helm keeps sailing at its last SailNotch (Ship.SailSpeeds {0,12,22}). How the dodge works: the thief sets half sail (12 studs/s) toward the harbor and leaves the helm. He crosses to a victim lying just outside the 40-stud band and grabs while his own HullRoot is still outside it, so the grab passes. A moment later his ship enters the band. From then on pvpAllowed refuses every hit on it ('refused zone'), so the landed-hit let-go (HullService.fireHit -> StealService.onHit -> CargoService.letGoFromShip) can never fire. A carrier still moves at 12.8 studs/s (Cargo.CarrySpeedFactor 0.8; there is no swim rule in CargoService.watchCarrier). The ladder ClimbPrompt boards a carrier (BoardingService.boardTo allowCarry=true, :444). Stowing needs only the HullRoot within 250 studs of the victim-hull anchor (withinStowRange). So the thief swims after his ship, climbs aboard, stows and banks, and the victim cannot answer at any point. That is exactly what R2's rule ('his carry must stay answerable by a landed hit on his ship') was meant to stop. The same gap opens when the thief's session stops being writable mid-carry: isPlayerProtected fails closed, his ship counts as Protected, and every hit on it is refused. Value is still conserved, because the chest is banked once and salvage is paid; this is a counterplay and intent defect, not a dupe.
   FIX: Keep the carry answerable for its whole length, not only at the grab. The new code runs only in StealService's OpenSea-only Heartbeat, so Harbor and the live-safety contract are unchanged. CargoService E13, add after CargoService.letGoFromShip:
```lua
-- [cycle 17 r3] StealService's Heartbeat (OpenSea only): a real carrier's stolen chest lets go while
-- the hit that answers the carry could not land (unanswerable(carrier) is true). One frame each.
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
StealService: next to `local _warned`, add `local _warnedCarry = false -- [r3] one warning for the carry check`. Above onHeartbeat, add:
```lua
-- [cycle 17 r3] A carry stays answerable only while a landed hit on the carrier's own ship could
-- land (pvpAllowed's target side): the ship exists, is not Sinking, its HullRoot is outside the grown
-- zone, and the carrier is not Protected (a session that cannot write fails closed). An unhelmed
-- ship keeps its SailNotch, so it can sail into safe water during the carry.
local function carryUnanswerable(carrier: Player): boolean
	local own = ShipRegistry.getShip(carrier)
	local root = if own then findPart(own, HULL_ROOT_NAME) else nil
	return own == nil
		or root == nil
		or own:GetAttribute("Sinking") == true
		or inGrownZone(root.Position)
		or isPlayerProtected(carrier)
end
```
In onHeartbeat, right after the refreshShip loop:
```lua
	local carryOk, carryErr = pcall(CargoService.letGoUnanswerable, carryUnanswerable)
	if not carryOk and not _warnedCarry then
		_warnedCarry = true
		warn("StealService: the carry check failed: " .. tostring(carryErr))
	end
```
Document changes:
- Replace 'Until M5d, crew means the owner alone, so nobody can sail that ship into safe water during his carry. M5d re-checks this.' with 'An unhelmed ship keeps its SailNotch, so the check also runs at Steal.CheckHz for the whole carry: when the carrier's own ship is missing, Sinking, inside the grown zone or Protected, the chest lets go (CargoService.letGoUnanswerable, r3).'
- Add the path to the Let go list ('the carrier's own ship becomes unanswerable').
- Fix the M5d amend to say the ship can already sail itself in.
- Add drill X1: after the real grab from the rival (GrabbedChest), in a Server chunk PivotTo your own ship to its berth (inside the SafeZone) and wait 0.5 s. Expect DH Steal `cargo.carrying == null` and `cargo.floatingFor["<rivalKey>"] == 1` (a synthetic victim floats), plus ChestSlipped.

2. [LOW] architecture.patched2.md StealService grabFacts :8341 (thiefShipInZone): A thief whose own ship is Sinking, but still outside the grown zone, passes the R2 ship rule. Sinking ships are halted and respawn at the berth, which is inside the SafeZone. Every hit on a Sinking ship is refused (HullService.applyHit returns false on state.sinking), so the carry is unanswerable from the first frame. With the MEDIUM fix the chest would let go within 0.25 s, but the grab would still have ended the thief's protection and set the victim's shield and pair lock for a grab that achieved nothing.
   FIX: Refuse it at the grab. Replace the line with:
```lua
		thiefShipInZone = thiefShip == nil
			or thiefHull == nil
			or thiefShip:GetAttribute("Sinking") == true -- [r3] a sinking ship respawns at its berth, in safe water
			or inGrownZone(thiefHull.Position),
```
Then update the GrabFacts comment to '[r2] the thief has no ship, it is Sinking, or its HullRoot is inside the grown SafeZone'. Update the Steal rules bullet the same way ('A thief with no ship, or a Sinking one, cannot grab').

Verified:
- Scratch work is in r3/safety/; other r3 verifiers share r3/. r2.diff is 819 lines and 68 hunks. All R2 code changes were read line by line: StealRules (GrabFacts.thiefShipInZone, HitFacts.shooterInZone, grabRefusal, hitAllowed), the StealService grabFacts/pvpAllowed/onGrab/unbindShip/onHeartbeat/devRaidMe/devShieldEnd/shieldUntilOf changes, CargoService letGoInClear at three sites, and canGrab IsDescendantOf.
- Studio Edit (65a174e4…, mode Edit, read-only): I compiled the StealRules R2 source with loadstring (logic identical, comments condensed) and ran it against every S1 row from patched2 :17239-17285, including thiefShipInZone->safezone and hitShooterZone, plus my added rows hitBothZone and a sweep idiom (setting keys to nil while iterating clears exactly the expired keys). Result: '0 failed'.
- selene (the repo selene.toml) on the extracted StealService and StealRules: 0 errors, 0 warnings, 0 parse errors. StyLua --check flags only line wrapping on lines older than R2 (grabFacts signature, holdOk literal, the ShipSteal literal, bankZones corner, devSpawnRival spot, the init warn). The scripter's StyLua run fixes these; no R2 line is affected.
- shooterInZone, both directions: pvpAllowed refuses when the target HullRoot is in the grown zone ('refused zone') or the firing ship's HullRoot is ('refused shooterzone'). If firingShip was destroyed in flight, FindFirstChild finds no HullRoot, giving 'refused nohull' (fail closed). The firing ship is read when the ball lands (ProjectileService.impact -> HullService.applyHit with ball.firingShip), which errs toward safety.
- AI ships are unchanged: the OpenSea PvP branch requires `shooter ~= nil and not isAiShip(ship)`. A player ball on an AI ship and an AI ball (shooter nil) both take the mirror 16a M2 branches (HullService :509-525). Protected is unchanged: isPlayerProtected(shooter) and isShipProtected(target) are as in R1.
- The let-go by hit depends on the hit landing: fireHit runs only after applyHit passes the decider (HullService :570). So any refusal on the thief's ship (zone, Protected, Sinking) silences the let-go. That is the basis of the MEDIUM finding.
- Mirror 16a facts behind the MEDIUM finding: HelmService refuses a carrier at the helm (:279-281); releaseHelm never resets notches; only Sinking halts a ship (setHalted, one caller); a carrier can swim and climb a ladder (boardTo allowCarry=true :444); CarrySpeedFactor is 0.8 (12.8 studs/s) against SailSpeeds {0,12,22}; MaxStowFromPickupStuds is 250.
- Owner-keyed shield: _shieldUntil is {[number]: number}, read only through shieldUntilOf(ship) = _shieldUntil[ownerKeyOf(ship)] and written at onGrab (victimKey), devRaidMe (player.UserId) and devShieldEnd (ownerKeyOf). unbindShip no longer clears it.
- Sinking and respawn: the new Model has the same OwnerUserId, so refreshShip/grabFacts still see the shield. Rejoin and DevHooks Rejoin: same UserId, so the shield is kept (at most 300 s).
- Heartbeat sweep: it uses the same comparison as the refusal (now >= until opens), so expired and leaver entries go within 1/CheckHz. Keys are bounded by grabs per 300 s, Studio rival keys never repeat, and key 0 is never written (bindShip skips owner key 0). No leak and no stale entry.
- Protected stays live per owner (isShipProtected -> getOwner -> isPlayerProtected). _protected[Model] is only a cache for the Studio read and is cleared at unbindShip. A respawned ship computes it fresh.
- canGrab with IsDescendantOf(ship) matches ShipRegistry.releasePart's own guard (`loot ~= nil and inst:IsDescendantOf(ship)`); both use workspace 'Loot'. adoptPart parents a rack chest to the ship (ShipRegistry :614), so a good rack chest passes. grabFromRack's other nil returns (no character, seated, already carrying, _items mismatch) are refused earlier by grabFacts (character, carrying) or by canGrab itself. So BankService.endProtection is never spent on a grab that moves nothing.
- letGoInClear: mirror 16a clear sets `_shipCargo[ship] = nil` before its rack loop. So releaseStolen's removeFromList works on {} and never edits the list being iterated (no skipped item), and `_carried[player]` is cleared first (no carrier, no endCarry).
- On a pcall failure before the stolen fields clear (releaseStolen :7480-7503), forget() destroys the model and drops it from _items: a loss with a warn, never a dupe. A failure after they clear leaves the item with one holder: on the victim's rack (stowInto part-way), floating for the victim, or an orphan 'carried' item with no _carried entry. None of these can be banked twice. forget never errors.
- Value conservation still holds after R2. None of the R2 changes adds a move or a payout path. shooterInZone and thiefShipInZone only remove hits and grabs. canGrab is only stricter. The shield key changes timing, not value. letGoInClear's failure branch can only lose, never duplicate. thiefPayout + salvage <= value holds for every row (conserve rows pass). Every chest keeps exactly one holder on every path checked.

## r2-drills: NEEDS FIXES (11)

1. [MEDIUM] Build Order M5c, step 6, Session N, N4 (architecture.patched2.md ~line 17541): R2 made N3 and N5 say 'own-local', but N4 still reads 'teleport to (3, 8, -2)' with no frame. The ship is moored at the isle (about (-380, -697)). A literal AgentControl.teleport to world (3, 8, -2) puts the character in the harbor water, so every N4 line fails falsely (ashore=nil, no Go ashore, no AshorePoint arrival) and #55 reopens as MEDIUM for nothing. The expected values (6.34 to the hatch against 7.84 to CannonStarboard1) only hold in the ship's own frame.
   FIX: Replace 'N4: teleport to (3, 8, -2); Face with `own.CannonStarboard1.CannonSeat`.' with 'N4: teleport to own-local (3, 8, -2) (the hatch stand point), run Face with `own.CannonStarboard1.CannonSeat` and wait 1 s.'

2. [MEDIUM] Build Order M5c, Session P (P3 to P4) and Session S (TH8): no live drill for r2's two new refusals: In P1 and P3 the shooter's ship sits at x -25, outside the grown zone, and pvpAllowed tests targetInZone before shooterInZone. So 'refused shooterzone' never appears in any play drill. A wiring error (for example firingShip bound to the target, or the wrong HullRoot) would pass every session, and only the pure S1 row hitShooterZone covers the rule. The same holds for thiefShipInZone: every TH grab has the thief's ship outside the zone, so the r2 getShip(thief) lookup and its zone test are never refused live. A placement that discriminates exists (Studio read, HarborSafeZone size (520, 200, 560)): with the apron at CFrame.new(255, 52, 110), the raw zone is x -5..515 and the grown zone is -45..555. Your Berth-3 HullRoot at x -25 is then inside the grown zone but outside the raw one, so CannonService still fires. Rival_n at x -65 and its stand point at about x -62 are outside the grown zone. On R1 code (and on mirror 16a) both new lines FAIL.
   FIX: (1) Terms, Apron moves, after the west bullet, add: '- east: `CFrame.new(255, 52, 110)`. That puts the raw zone at x -5..515 and the grown zone at -45..555: your Berth-3 HullRoot (x -25) is inside the grown zone only, and a port rival (x -65) is outside it.'
(2) Session P, insert between P3 and P4: '- P3b, the shooter in the band (r2): apron east; `DH("Mode", -25, 110)` → `inSafe=false` (the raw zone, so the cannon still fires); Fire twice, 3.5 s apart → `rival.hull` stays 80, `pvp=refused shooterzone`, and `rival.prompt=true`.'
(3) Session S, TH8: after the SpawnRival line, insert: '- apron east; within 0.5 s `rival.prompt=true`; teleport to the stand point and run the Steal hold (`Rival_2`) → `enabled=true`; after 1 s, `last=refused safezone` and `Carrying=false` (your own ship is in the grown zone, r2); apron away;' then keep 'teleport to the stand point and hold → grabbed'.

3. [MEDIUM] Build Order M5c, Terms, Helpers ('Install them after D0 … and before session H'): Step 0 (D0) comes before steps 2-5. Installing 'after D0' admits an install before the scripter, the step-3 listing and the playtester. CLAUDE.md's step-3 listing counts LuaSourceContainers under ServerStorage, so it would show 49, not 47 (GameStateBridge and AgentControl). Playtester Test 1 ('47 scripts') can then FAIL falsely. The mirror is safe: dump-scripts.luau excludes AgentHelpers (INCLUDE_AGENT_HELPERS = false).
   FIX: Replace the first Helpers bullet with: 'Install them in step 6, after the roblox-playtester's PASS (step 5) and before session H, as CLAUDE.md step 6 says: run `node scripts/build-install.mjs --out <scratch>/install.luau` and execute the output in Edit. D0 (step 0) reads helpers=false, and neither the step-3 listing nor Test 1's 47 counts a helper.'

4. [LOW] Session V, V9: 'ShieldEnd own (V6's shield is keyed by your UserId)' gives the wrong reason. V7 already ran ShieldEnd own, which set your shield to now; the Heartbeat sweep then dropped it, and V8's RaidMe was refused (no new shield). So no shield is running at V9. The step is harmless (`shield=0`), but the note misleads anyone debugging a 'refused shield'.
   FIX: Replace with: 'GiveChest Gilded 1; ShieldEnd own (a guard only: V7 already ended V6's shield, and V8 set none); SpawnRival (port); RaidMe → grabbed;'

5. [LOW] Session V, V5: P1 and P2 now say 'teleport to own-local (-5.5, 8, -5) and wait 2 s' before the force-hold, but V5 still seats straight after the teleport. AgentControl.teleport lands the root 3 studs up (resolveTarget + (0, 3, 0)), so the force-hold can run mid-fall.
   FIX: V5: 'teleport to own-local (-5.5, 8, -5) and wait 2 s. Run Face with `own.CannonPort1.CannonSeat`, then seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true. Wait 1.5 s (Cannon.LoadSeconds 1) before the first Fire;'

6. [LOW] Session P, P1 (the AimDown rule 'as in V5'): V5 sends AimDown when `rival.hull` still reads 100 after 2 s. In P1 the hull stays 100 even on a reached hull (the shot is refused), so the rule cannot tell a miss from a refusal and lowers the aim after every shot. The signal to watch is `pvp`, which is "" in a fresh session until a ball reaches a player hull.
   FIX: P1: 'Then Fire up to 3 shots, each at least 3.5 s after the previous one. If `pvp` still reads "" 2 s after a shot, send AimDown before the next one.'

7. [LOW] Terms, 'Render gate, every hold and read': R2 added an E press to N3 ('Then E (user_keyboard_input, hold 0.6 s) → AtCannon=true'), but the render-gate list still names only 'N2's and N4's E'.
   FIX: Replace '(the Steal hold, BankPrompt, the cannon force-hold, N2's and N4's E)' with '(the Steal hold, BankPrompt, the cannon force-hold, and N2's, N3's and N4's E)'.

8. [LOW] Terms, DH Shorthands (sessions H, S and V write 'PeekStore' and 'PeekStore A/B' bare): Main forwards PeekStore as `forwardDev(op, first, second)`, and PlayerData.devPeekStore returns `bad arguments` unless `first` is a number. The shorthand list says every steal op takes the name first. Call S was fixed, but the Game Master's own drills give no PeekStore form, and the name form fails.
   FIX: Add to Shorthands: "- 'SaveNow' is `DH("SaveNow", "<name>")`; 'PeekStore' is `DH("PeekStore", <UserId>)`, a number (the name returns `bad arguments`)."

9. [LOW] PLAY-TEST WALKTHROUGH, M5g live script L14: (a) CargoService.letGoFromShip releases only a carried chest (it iterates _carried and _synthCarried), so 'The hit' passes only while B is still carrying, not after B stows. (b) With a single chest on A's rack, 'After the shield, B's screen shows Grab again' needs the hit to have returned it first. (c) r2 requires the thief's own ship outside the grown zone, but C's ship has no setup line.
   FIX: Setup: 'both ships are anchored at sea, more than 40 studs outside the harbor apron (C's too, when C takes the bank step). A has at least two non-personal chests on the rack.' The hit: 'While B still carries the chest (before B stows it), A fires at B's ship and lands a hit.'

10. [LOW] Script Modifications, HullService, the replaced applyHit comment: The new comment says the decider allows a hit with 'the target HullRoot outside every SafeZone grown by 40, and neither shooter nor target Protected'. It omits r2's shooter-ship zone rule, so the comment no longer matches StealRules.hitAllowed.
   FIX: Use: '-- StealService's decider allows it (neither the target's nor the firing ship's HullRoot inside a SafeZone grown by 40, and neither shooter nor target Protected; r2).'

11. [LOW] Build Order M5c, step 8 (Helpers bullet 'Step 8 runs scripts/Uninstall.luau …'): Cycle 16's step 8 re-ran D0 after the uninstall to prove helpers=false before the publish. Cycle 17 only checks the uninstall's output line.
   FIX: Append: 'then re-run D0 and expect `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false` (all Dev attributes cleared).'

Verified:
- Diff patched.md → patched2.md read in full (202+/75-); every r2 code change is traced into the StealService, CargoService, HullService, StealRules and HudController text in patched2.
- S1 pure rows rerun in Studio Edit through loadstring on a type-stripped copy of patched2's StealRules (same logic, including thiefShipInZone and shooterInZone): '0 failed '.
- Shorthands match the code. Main forwards (op, name, second, third) to StealService.dev(op, player, first, second). devSpawnRival's first argument is the tier, so DH("SpawnRival",name,"port") returns 'bad tier'. devShieldEnd("own") resolves getShip(player), and ownerKeyOf gives the UserId; it returns 'shield=0'.
- The SpawnRival line format 'rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false' matches: RivalKeyBase -1000 minus _rivalCount, and the name is Rival_<RivalKeyBase - key>. Rivals are one at a time: the previous one is despawned before the spawn, and keys never repeat within a play session.
- Owner-keyed shield chain: TH4/TH7 key on -1001; V1 to V6 key on the UserId (V4, V5, V6 and V7 each need ShieldEnd own, and V7's is correct); V8 is refused 'protected' before the shield check; V9's ShieldEnd is harmless. The Heartbeat sweep and shieldLeft = floor(until-now) give 295..300 and 0 as written.
- Pair locks: TH7 refused pairlock (thief UserId, -1001); V4 RaidMe refused pairlock (-1001, UserId); every later rival has a fresh key, so no later step is locked.
- Counters: TH11 doubloons 175 = 100 + thiefPayout(400,25,25) 75; stolen-only credit leaves voyagesBanked, chestsBanked and valueBanked at G's 1/1/100; robberies 1. TH13: 275 after a salvage of 100 (stampStolen re-stamps stolenFromUserId to you; devRivalBank pays GetPlayerByUserId). V4: 200 and timesRobbed 1. Call S proof: 400 = 100 + 300. G (cycle 15) carries chestsBanked 1, valueBanked 100, voyagesBanked 1.
- R2's own claim checked: P1 and P3 verdicts are unchanged by shooterInZone. With the apron away or west (raw x -605..-85, grown -645..-45), the shooter HullRoot at x -25 is outside, so P1 reads 'refused shooter' and P3 'refused zone' (the target test comes first).
- Studio geometry (Edit read): Pier.PierSection01.Deck is at (0,3.5,106), size 24x1x12, so (-2,7.5,106) is on the deck. Berth3.Gangplank spans x -14.5..-8.5. HarborSafeZone is (0,52,120), size (520,200,560). BankZone covers Berth 3.
- Sloop template (Edit read): HullRoot is the PrimaryPart at local 0; HoldHatch (0,5.5,-7); BailHatch (0,5.5,10) with BailPrompt 'Bail water', reach 10; CannonSeats at (±5.5,5.5,±9) with CannonPrompt reach 8, hold 0; AshorePrompt '👣 Go ashore'. The N1/N3/N4/N5 distances (4.72/6.36, 6.34/7.84, 4.72/7.84, 6.96/8.17) are exact. promptAllows hides the non-winning group members, so cannonS1=false and cannonP1=false hold even out of range.
- Every N1-N5 pass line would FAIL on mirror 16a, which has no nearest-wins: the out-of-range and non-winning prompts stay Enabled, and OnePerButton picks by camera.
- Timing: Bank.HoldSeconds 1 (T7 waits 1.1 s); Landing.AshoreHoldSeconds 0.3 (E held 0.6 s); Cannon.LoadSeconds 1 (1.5 s wait); ReloadSeconds 3 (3.5 s spacing); StealPrompt cooldown 1.6 s, below the 2.3 s hold; AboardGraceSeconds 1, below the 2 s wait after the Pier teleport, before Respawn's busy check.
- AgentControl.teleport adds (0,3,0). resetCharacter is LoadCharacter, and watchCarrier also listens on CharacterRemoving, so TH9's let-go fires.
- PeekStore takes a numeric UserId (PlayerData.devPeekStore). Call S's fix is correct.
- 0b pin: `git diff --stat e5d5ed2 db19793 -- gamemaster/src-mirror` is empty, so mirror 16a equals HEAD's mirror. The ROLLBACK range db19793..<last> excludes db19793 (git A..B semantics), and db19793 is 'cycle 16 verify … cycle 17 step 1'.
- waiting_on_aiden #6, #7 and #35 exist in state.json; #35 is the M5g live friends test. The L14 pair-lock wording is correct: shipOpen ignores pair locks, so the prompt reappears at 5 min and B's grab is refused until 15 min.
- The mirror dump excludes ServerStorage.AgentHelpers (dump-scripts.luau INCLUDE_AGENT_HELPERS = false).
