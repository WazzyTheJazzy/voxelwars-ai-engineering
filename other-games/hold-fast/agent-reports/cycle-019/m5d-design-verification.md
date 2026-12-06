# Cycle 19 M5d design: round-1 verification (wf_c1f81b5c-1ab)

## executability: NEEDS FIXES

1. [HIGH] <<<<<<< FIND
       - **H6**, Return parity: from HarborSpawn, wait 2 s; ReturnButton click (user_mouse_input, `LocalPlayer.PlayerGui.ShipHud.ReturnButton`) → within 2 s `AboardShipId == "Ship_<uid>"`.
=======
       - **H6**, Return parity: Pier respawn (`Ship_<uid> berth=3`; Berth 3 is in the Harbor order), then teleport (reported) to HarborSpawn (0, 4.5, 232), about 124 studs from the Berth-3 HullRoot. The join berth will not do: Berth 1 at (-25, 0, 200) is about 41 studs from HarborSpawn, and both the server and the button need more than `Boarding.ReturnMinDistance` (60). Wait 2 s; ReturnButton click (user_mouse_input, `LocalPlayer.PlayerGui.ShipHud.ReturnButton`) → within 2 s `AboardShipId == "Ship_<uid>"`.
>>>>>>> REPLACE: Session H6 (Harbor Return parity) cannot pass as written. In Harbor the G-seeded ship spawns at Berth 1, ShipPivot (-25, 0, 200). From HarborSpawn (0, 4.5, 232) that is about 41 studs. BoardingService.onReturnRequest refuses unless the player has been in the water for ReturnInWaterSeconds or is more than Boarding.ReturnMinDistance (60) from the HullRoot (mirror 18b BoardingService:543-549). The client ReturnButton uses the same rule, so it stays hidden. The drill would log a false HIGH against luau-scripter and block the quality gate.
   FIX: Move the ship to Berth 3 first. Berth 3 is in Harbor's order {1,2,3,4}, and its HullRoot is about 124 studs from HarborSpawn, so the Return is allowed. An alternative is to teleport the player more than 60 studs from Berth 1 before the click.
2. [MEDIUM] <<<<<<< FIND
Prompt read, Face, force-hold, Steal census, Steal read, Toast log arm and read, cannon controls, the render gates and the arm order,
=======
Prompt read, Face, force-hold, Steal census, the cycle-18 Census (it extends the Steal census with `playerAttrs` and `carrier`; every "census reads playerAttrs=0" below means this one), the Push read, Steal read, Toast log arm and read, cannon controls, the render gates and the arm order,
>>>>>>> REPLACE: Two read snippets used by the drills are not among the carried-over Terms. CM7 uses the "Push read", and CC5 and CM10 expect "the census reads playerAttrs=0". Both are cycle-18 Terms: "Push read" and "Census", which extends cycle 17's census. The cycle-19 Terms line carries only cycle 17's "Steal census", and its output (`steal=%d point=%d attrs=%d`) has no playerAttrs field. The Game Master has to guess which snippet to run.
   FIX: Add the cycle-18 "Census" and "Push read" to the carry-over list, and say that `playerAttrs` comes from that Census.
3. [MEDIUM] <<<<<<< FIND
The cannon stand point is rival-local (-5.5, 8, -5) with `CannonPort1.CannonSeat`. The hatch stand point is the cycle-17 Term on `Rival_<n>`.
=======
The cannon stand point is rival-local (-5.5, 8, -5) with `CannonPort1.CannonSeat`. The **rival hatch stand point** is rival-local (3, 8, -2), the M4 hatch stand point. It is 6.3 studs from HoldHatch at HullRoot-local (0, 5.5, -7), inside the BankPrompt's 8. It is not cycle 17's StealPoint stand point (3, 8, -13). **Face (rival)** is the Face snippet with its `own` line replaced by `local own = workspace.Ships["Rival_1"]` (or `Rival_2`), and target `own.HoldHatch`, `own.HelmPedestal` or `own.CannonPort1.CannonSeat`. Every session uses the same points on your own ship. (Template read, cycle 19: HelmPedestal (0, 9.5, 27), HelmPrompt max 10; CannonPort1.CannonSeat (-5.5, 5.5, -9), CannonPrompt max 8.)
>>>>>>> REPLACE
<<<<<<< FIND
- It is given these Terms verbatim from Build Order "M5d1 Crew core (cycle 19)": the Crew read, the Crew HUD read, the apron moves, the rival helm stand point, Face, force-hold, the Toast log arm and read, and the Render snippet.
=======
- It is given these Terms verbatim from Build Order "M5d1 Crew core (cycle 19)": the Crew read, the Crew HUD read, the apron moves, the rival helm stand point, the rival hatch stand point, Face (rival), force-hold, the Toast log arm and read, and the Render snippet.
>>>>>>> REPLACE: Two Terms are ambiguous on Rival_1, and call CR receives neither. (1) The doc says the hatch stand point is "the cycle-17 Term on Rival_<n>", but cycle 17's "Stand point" is rival-local (3, 8, -13), the StealPoint spot. The template's HoldHatch is at HullRoot-local (0, 5.5, -7), so that spot is 7.2 studs from the BankPrompt (MaxActivationDistance 8), on the edge of reach. M4's hatch stand point is (3, 8, -2), 6.3 studs away. (2) The Face Term is hard-coded to `own = workspace.Ships["Ship_" .. lp.UserId]`, but CM4, CM6, CM8 and call CR steps 5 and 7 face Rival_1 parts. Call CR's setup list omits the hatch stand point, so the computer-player must guess where to stand for step 5.
   FIX: Define the rival hatch stand point as rival-local (3, 8, -2) and add a Face (rival) variant. Give both to call CR.
4. [LOW] <<<<<<< FIND
         - a second CrewBank → `refused empty`.
=======
         - wait 2 s (the lid beat holds `_bankBusy` for about 0.9 s), then a second CrewBank → `refused empty`.
>>>>>>> REPLACE: In CM9, the second CrewBank comes right after the first, with no wait. devCrewBank checks `_bankBusy[ship]` before the rack. lidBeat holds that flag for about LidStaggerSeconds 0.3 + LidBeatSeconds 0.6. If both calls run in one chunk or round, the reply is `refused busy`, not `refused empty`.
   FIX: Wait 2 s before the second CrewBank.
5. [LOW] <<<<<<< FIND
         - the Crew read shows `role=none hops=0 synthPaid={}`;
=======
         - the Crew read shows `"role":"none"`, `"hops":0`, `"members":[]` and `"synthPaid":[]` (JSONEncode writes an empty table as `[]`);
>>>>>>> REPLACE: H1 expects the Crew read to show `synthPaid={}`. HttpService:JSONEncode of an empty Luau table returns `[]`, so the reply is `"synthPaid":[]`, and `members` is also `[]`. A literal comparison fails.
   FIX: State the empty-table encoding.
6. [LOW] <<<<<<< FIND
       - `CrewShipId` hits only HudController (the lines at :611, :1543 and :1859);
=======
       - `CrewShipId` hits only HudController: :611, :1513 (a comment), :1543 and :1859;
>>>>>>> REPLACE: Step 0d says `CrewShipId` hits only HudController at :611, :1543 and :1859. Mirror 18b also has the hit HudController:1513, a comment, so script_grep returns 4 lines.
   FIX: List all four lines.
7. [LOW] <<<<<<< FIND
  `ownValue > amount` cannot happen: each own part ≤ its doubloon part, because ownPayout ≤ total.
=======
  `ownValue > amount` cannot happen for a member's share, because ownShare ≤ share when ownPayout ≤ total. For the captain it can happen when k*(share - ownShare) > stolenPayout (own 5, stolen 1, k 2). So bankCrew clamps the captain's own part, which is a valueBanked stat and never doubloons: `captainOwn = math.min(captainOwn, captainPart)`, placed right after the two `CrewRules.bankShares` calls. C1 adds `for own = 0, 60 do for st = 0, 60 do for k = 0, 3 do local s, c = C.bankShares(own + st, k) local os, co = C.bankShares(own, k) if math.min(co, c) > c or os > s then bad += 1 end end end end`.
>>>>>>> REPLACE: The claim that `ownValue > amount` cannot happen in creditPart is false for the captain's part. With captainOwn = own - k*ownShare and captainPart = total - k*share, captainOwn > captainPart when k*(share - ownShare) > stolenPayout. Example: own 5, stolen 1, k 2 gives share 2, ownShare 1, captainPart 2, captainOwn 3, and creditPart refuses. The whole crew bank then fails with NotSavingBank. Today's content cannot reach it: the smallest stolen payout is Small 50, minus 25% salvage, times LowTargetPayoutPercent 25, which is about 9, and that is at least k(k+1) for k ≤ 2 and safe for k = 3 at this margin. Still, the proof given is wrong, and C1 never tests the own/total pair.
   FIX: Clamp the captain's own part before the write, and correct the sentence. It is a stat only, so value conservation is unchanged.
8. [LOW] <<<<<<< FIND
  - a member's compass and course gates follow his own laid-up ship;
=======
  - a member's HUD (CompassBar, gauges, HullGauge, CargoLabel, OwnShipMarker) follows the crew ship. Course gates (CourseService, keyed by owner) and GuideView stay on the owner's own ship and progress, which is harmless because crews are graduated only;
>>>>>>> REPLACE: A LOW risk line says "a member's compass and course gates follow his own laid-up ship". After this cycle, HudController's `_ownShip` is the commanded ship, the crew ship. So CompassBar, the gauges, HullGauge, CargoLabel and the marker follow the crew ship's attributes. Only GuideView (tutorial) and the server CourseService, keyed by owner, stay on the owner. The reviewer and playtester would test the wrong expectation.
   FIX: Correct the risk line.
9. [LOW] <<<<<<< FIND
- **Teams:** none. No script touches the Teams service (playertester asserts 0 children).
=======
- **AboardShipId readers** (unchanged code; for a member the value now names the crew ship; accepted):
  - Main:428 isOccupied (Respawn answers `busy` for a member aboard the crew ship);
  - StealService:609 splashLead (it leads for a member aboard a real crew ship; a rival's id is not in getShipById, so it uses the root, as before);
  - BoardingService:710 onShipRespawned (it boards only the owner).
  - AiShipService:600 (provoke uses getShip(shooter)): a member's shot on an AI ship targets his laid-up ship in safe water. This is accepted for M5d1, and it is noted for M5e.
- **Teams:** none. No script touches the Teams service (playertester asserts 0 children).
>>>>>>> REPLACE: Three server readers of AboardShipId, whose meaning changes for a member (it now names the crew ship), are in neither the site table nor the owner-only list. (1) Main:428 isOccupied: DevHooks Respawn answers `busy` for a member aboard the crew ship. (2) StealService:609 splashLead: it now leads for a member aboard a real captain's ship; for a rival, getShipById returns nil and falls back to the root. (3) BoardingService:710 onShipRespawned. Also, AiShipService:600 provoke uses getShip(shooter), so a member who fires on an AI ship makes it target his laid-up ship. The reviewer has to work these out alone.
   FIX: Add a line under the owner-only list that names these readers and their accepted M5d1 behaviour.
10. [LOW] <<<<<<< FIND
There are no `Crew_*` remotes and no new GUI.
=======
There is no new remote (Crew_Splash from cycle 18 is unchanged) and no new GUI.
>>>>>>> REPLACE: Wording: "There are no `Crew_*` remotes", but `Crew_Splash` (cycle 18) is a Crew_* remote and stays. Some older lines also still describe the pre-M5d owner rule and were not updated: ~2993 "countAboard: the owner in M1, the crew from M5", ~3021 "the player owns the ship (crew from M5)" and ~3969 "the owner (crew [M5])" in the patched document. Script Modifications is authoritative, so this only reads as a contradiction.
   FIX: Say "no new Crew_* remotes". Optionally tag the stale lines "[cycle 19: CrewService.canCommand, see Script Modifications]".

Verified:
- The patch list was written to scratchpad/c19design/patches-draft.md with the harness indentation removed. It ends with "PATCHES COMPLETE". apply_patches.mjs applied 40/40 with exit 0, giving architecture.patched.md (27,554 lines).
- check_md.mjs: 1 issue, the known baseline Shore-table "|x|" row (line 6435). Code fences are balanced.
- Header '# Hold Fast — Architecture Document'; HOOK, ORIGINALITY CHECK: PASS, CONTENT LABEL TARGET: Minimal, KITS USED: none; PART BUDGET: 2800 (<5000); ARCHITECTURE COMPLETE is the last line.
- Remotes table: no new remote. The 3 planned M5d2 rows each carry validation (Crew_State has no OnServerEvent handler). Live remotes stay at 13, matching Studio (ReplicatedStorage.Remotes = 13).
- All 63 quoted mirror-18b anchors exist exactly once. Line numbers match, except that devDespawnRival's function line is 880, with the comment at 879. The 9 multi-line 'replace:' blocks (HelmService, CannonService x2, HullService x2, CargoService onDrop, StealRules grabRefusal, StealService grabFacts, HudController onPlayerAttribute) each match once.
- The repeated anchor `local ship = ShipRegistry.getShip(player)` (5 hits in BoardingService) is always pinned by function name and line (333/368/392/473/534).
- Every API the new code uses exists with a matching signature. HelmService: _helmsman, forceRelease, claimHelm, handBack, unseat, releaseHelm. CannonService: _shipCannons with state.seat. SeatStation: occupantOf, forceRelease, claim(binding, player, humanoid). BankService: credit, isWholeAmount, LANDING_HARBOR, OPEN_SEA_MODE, notify(player,id,arg?), lidBeat(player,ship,models). StealService: isPlayerProtected, isRivalShip, ownerKeyOf, PlayerData required, pvpAllowed(ship, shooter, firingShip). Main: findPlayer, callDev, onDevInvoke(op, first, second, third). HudController: CollectionService, SHIP_TAG='Ship' (ShipRegistry uses the same), setOwnShip, _shipPromptWatch, considerPrompt, scanPrompts.
- Exported types exist: StealRules.BankSplit (ownCount, ownPayout, stolenCount, stolenPayout, robberies, salvage), CargoService.CargoItem, PlayerData.Profile and PlayerData.update/get/canWrite. canWrite fails during a handoff, so CM5's skip works.
- Require graph has no cycle. CrewService requires only ShipRegistry, PlayerData, MatchmakingRules, CrewRules, Balance and Content. ShipRegistry and PlayerData require no service that needs CrewService. MatchmakingRules is pure.
- Boot order: ShipRegistry.init caches _bootMode before PlayerData.init, so CrewService.init (placed after PlayerData.init) reads the right mode. Its onShipDespawning listener registers before HelmService and CannonService unbind, so seats are released while still bound.
- Rivals: ShipId = ship.Name ('Rival_1' for key -1001), AnchorDown true, every service binds them (isPlayerShip because OwnerUserId ≠ 0; BankService binds because the key ≠ 0). A port rival at (-65, 110) sits inside BankZone (x -140..140, z 60..250), so CrewBank's moor check passes. SpawnRival despawns the previous rival, so CM9's toast 51 holds.
- Content: Messages has 45 rows with ProtectedShot last, so the new rows are 46-53. 13 = ShipSinking and 18 = Banked. Captain 150 + Gilded 400 = 550 and Small 50 + Captain 150 = 200, so CC2's 183/183/184 (own 184), CC3's 100/100 and CM9's 275/275 are correct.
- Speeds: notch 1 is 12 studs/s at acceleration 3, so Speed ≥ 10 at 8 s holds. Anchor drop is instant; RaiseSeconds 2 is under the 3 s wait. Sink 8 + 8 s is under CC4's 20 s.
- Return from HarborSpawn to Rival_1 is about 138 studs (over 60), so CM3 and call CR step 4 are fine. Only H6 fails (see the issue).
- StealService refreshes Protected and the push at Steal.CheckHz 4 (0.25 s), so CC1's 0.5 s windows are achievable. The Steal read's own.protected and view fields come from refreshShip and _sent.
- Template geometry (Studio Edit read): HelmPedestal (0, 9.5, 27), HelmPrompt max 10 with OwnerOnly and WhenEmptyHanded. The rival helm stand point (3, 11, 21) is 6.9 from it and the cannon stand point (-5.5, 8, -5) is 4.7 from CannonPort1.CannonSeat (max 8). BankPrompt is hold 0, max 8, OwnerOnly and WhenBankable.
- Studio Edit read: 48 scripts, 13 remotes, Teams children 0, StarterGui.ShipHud has 18 children, OwnShipMarker is a BillboardGui, Sloop has 179 parts, HarborSpawn is at (0, 4.5, 232), no helpers, no ServerStorage Dev attributes. Workspace BaseParts are 307 including Terrain, consistent with D0's 306.
- Step 0d greps: mirror 18b has 0 hits for CrewService, CrewRules, canCommand, shipFor, devRivalShip, CrewShare and CaptainBanks.
- Harbor reductions hold as written: countAboard, updatePlayer and onHeartbeat (the served == ship branch is skipped), the Helm and SeatStation re-claims (same player, same test), promptAllowed, the beginSinking and applyHit toasts, onBankPrompt (the solo block is byte-identical behind a nil plan), HudController onShipAdded (ShipId == 'Ship_'..UserId iff OwnerUserId is yours, both set before parenting) and :1543.
- C1 and C2 snippets: the GrabFacts table G covers every field grabRefusal reads; the case count is about 200; the bankShares invariants are correct. The C2 width and index checks are well-formed.

## correctness-safety: NEEDS FIXES

1. [MEDIUM] CS (CrewService), after setCrewShipId:
```lua
-- [cycle 19] A real member keeps a real captain's crew ship streamed (ShipRegistry makes it persistent for its
-- owner only): HudController's commanded ship, ReturnButton and marker need it at any distance. Never errors.
local function setPersistent(ship: Model?, player: Player?, on: boolean)
	if ship == nil or player == nil or ship.ModelStreamingMode ~= Enum.ModelStreamingMode.PersistentPerPlayer then
		return
	end
	pcall(function()
		if on then
			ship:AddPersistentPlayer(player)
		else
			ship:RemovePersistentPlayer(player)
		end
	end)
end
```
In removeMember, inside `if player ~= nil then`, after `local ship = captainShip(crew)`:
```lua
		setPersistent(ship, player, false)
```
In join, after `setCrewShipId(joiner, formed.shipId)`:
```lua
	setPersistent(ship, joiner, true)
```
In CrewService.init, after the onShipDespawning bind:
```lua
	ShipRegistry.onShipSpawned(function(ship: Model)
		local crew = crewOfShip(ship) -- a captain's crew ship came back (sink respawn, DevHooks Respawn)
		if crew ~= nil then
			for _, member in crew.members do
				setPersistent(ship, member.player, true)
			end
		end
	end)
```
Risk Areas, LOW [cycle 19]: add "a member's crew ship is streaming-persistent for him (AddPersistentPlayer); proven by the reviewer and in L15 only".: The crew ship is not streaming-persistent for members, so the member HUD loses the ship far from it. Workspace.StreamingEnabled is true (read in Edit on d88416d3). ShipRegistry.spawnFor sets ModelStreamingMode PersistentPerPlayer and calls AddPersistentPlayer(owner) only (ShipRegistry.luau:464-466). For anyone else, the captain's Ship_<uid> behaves as Atomic and streams out beyond the streaming radius. HudController then runs onShipRemoved, so _ownShip becomes nil. HudController.returnButtonWanted (:1468-1472) returns false when _ownShip is nil, so a member far from his crew ship loses the ReturnButton exactly when the rescue is needed. He also loses the OwnShipMarker, CargoLabel, HullGauge and the berth/OwnerOnly filters. The server's Ship_ReturnRequest (shipFor) would still work, but no client button fires it. No drill catches this: CC uses synthetic members, CM and CR use Atomic Studio rivals, and every drill distance is far below the streaming radius.
   FIX: In CrewService, keep every real member persistent on a real captain's crew ship:
- add on join;
- remove in removeMember;
- re-add when the crew ship respawns (an onShipSpawned listener bound after `_live`, so it never exists on a Harbor server).

Skip non-PersistentPerPlayer models (Studio rivals). Every engine call goes in pcall, because a spawn listener that throws aborts the spawn.

Proof: the reviewer's diff. Add one line to the M5d2 L15 live step: a member 1,500 studs away still sees ReturnButton and boards with it. Add Risk Areas LOW: streaming persistence is proven only live.
2. [MEDIUM] ST (StealService). Drop the `shooterProtected = isShipProtected(firingShip)` replacement, so :531 stays `		shooterProtected = isPlayerProtected(shooter),`. Keep `endGrace(ownerKeyOf(firingShip))`. Replace the protectionOf block with:
```lua
-- [cycle 18] The player's own view of protection: Protected only for a writable profile with voyages left, and the
-- voyages left (0 while the session cannot write). The server's fail-closed rule is unchanged.
local function ownProtection(player: Player): (boolean, number)
	local profile = if PlayerData.canWrite(player) then PlayerData.get(player) else nil
	if profile == nil then
		return false, 0
	end
	local left = profile.stats.protectedVoyagesLeft
	return StealRules.isProtected(true, left), left
end

-- [cycle 19] The badge: in a crew, Protected also needs the crew ship to be Protected; voyages left stay your own.
local function protectionOf(player: Player): (boolean, number)
	local protected, left = ownProtection(player)
	if protected and CrewService.inCrew(player) then
		local crewShip = CrewService.shipFor(player)
		protected = crewShip ~= nil and isShipProtected(crewShip)
	end
	return protected, left
end
```
In tellProtectedShot, replace `local protected = protectionOf(shooter)` with `local protected = ownProtection(shooter) -- [cycle 19] your own protection refused the shot`.

Headroom: StealService gains one more top-level local, so +71.

P20, last sentence, becomes: "The shooter side stays the shooter's own Protected (unchanged), so a Protected player never lands a hit from any ship.": Protected laundering through the shooter side. The patch changes pvpAllowed's `shooterProtected = isPlayerProtected(shooter)` (StealService.luau:531) to `isShipProtected(firingShip)`. The crew ship is unprotected whenever any member is, so a Protected member (protectedVoyagesLeft > 0, for example a newbie in a veteran's crew) can now land PvP hits from the crew ship. Nothing ends his protection: only a grab or a bank decrements it. After CrewLeave he sails his own ship, still Protected and immune, minutes after attacking other players. Solo play never allows this: a Protected shooter's ball never lands, and Content row 45 says "Protected ships can't hit or be hit".

The change is also unnecessary. The shooter needs canCommand Cannon, so he is the captain or a member, and if the shooter is unprotected the ship is unprotected too. isPlayerProtected(shooter) therefore already covers every case the ship test covers.

A second problem: tellProtectedShot now uses the changed protectionOf (the crew-ship view). A Protected member whose shot is refused would get no ProtectedShot toast, and his badge would show not-Protected.
   FIX: Keep pvpAllowed:531 byte-identical (`shooterProtected = isPlayerProtected(shooter)`). Keep only the endGrace(ownerKeyOf(firingShip)) change.

Give tellProtectedShot the player's own view: split the cycle-18 protectionOf body into ownProtection, and let the crew-aware protectionOf call it.

Update the rule text in P7, P20, P21, P29 (the ST bullet, the closing sentence and the StealService header), P37 and the decision list: the shooter side stays the shooter's own Protected, so a Protected player never lands a hit from any ship.

Proof: add a CC step:
1. AddSynth(0, true), so the crew ship is unprotected while the captain has 3 voyages.
2. Apron away, SpawnRival port, man a cannon and Fire at the rival.
3. The Steal read shows `pvp="refused shooter"`, and the toasts contain 45.
3. [LOW] BK creditPart guard becomes:
```lua
	if not isWholeAmount(amount, Balance.Bank.MaxPayout) or ownValue < 0 or ownValue % 1 ~= 0 then
```
Replace "`ownValue > amount` cannot happen: each own part ≤ its doubloon part, because ownPayout ≤ total." with "ownValue is only a stat (valueBanked). The captain's own part can exceed his doubloon part by the floor carry (own 203, stolen 5, three members: 53 against 52), so it is not compared with amount."

C1, append:
```lua
local s6, c6 = C.bankShares(208, 3) local o6, oc6 = C.bankShares(203, 3) check("carryShare", s6 .. "/" .. c6, "52/52") check("carryOwn", o6 .. "/" .. oc6, "50/53")
```: bankCrew can refuse a valid crew bank with a misleading NotSavingBank toast, and the patch's claim that it cannot is false. creditPart refuses `ownValue > amount`, and the patch says "`ownValue > amount` cannot happen". For the members that holds, because ownShare ≤ share. For the captain it does not, because floors of the own part and of the total can carry differently. Counterexample: ownPayout 203, stolenPayout 5, 3 eligible members. That gives total 208, share 52, captainPart 52, ownShare 50 and captainOwn 53, which is more than 52. The captain's write is refused, bankCrew returns "refused captain", and a writable captain hears NotSavingBank. With today's Content (the smallest stolen payout is 37) and tierOf == 0 this cannot be reached, so it is latent. valueBanked is a stat, not currency, so value is still conserved.
   FIX: Drop the `ownValue > amount` clause from creditPart. ownValue only feeds stats.valueBanked; the doubloon amount is checked separately. Correct the sentence after the creditPart block. Add a C1 row that pins the case.
4. [LOW] P31 Terms: replace "…force-hold, Steal census, Steal read, Toast log arm and read…" with "…force-hold, Steal census, Census (cycle 18's, with playerAttrs), Push read, the hatch stand point (cycle 17's, on Rival_<n>), Steal read, Toast log arm and read…".

P35 Setup: replace "the apron moves, the rival helm stand point, Face, force-hold" with "the apron moves, the rival helm stand point, the hatch stand point (cycle 17's Term, on Rival_1), Face, force-hold".: The P31 Terms carry-over list does not match the drills that use it. CC5 and CM10 expect "the census reads playerAttrs=0", but the carried-over "Steal census" is cycle 17's, which has no playerAttrs field. The playerAttrs field belongs to cycle 18's "Census" Term. CM7 uses "the Push read's `me` … hp=100", but "Push read" (a cycle-18 Term) is not carried over. Call CR step 5 sends the computer-player to "Rival_1's hatch stand point", but its Setup does not hand over the cycle-17 hatch stand point Term, which is a missing input for a blind player.
   FIX: Name the cycle-18 Census and Push read in P31's carry-over list. Add the hatch stand point Term to call CR's Setup in P35.

Verified:
- All 40 FIND anchors (P1-P40) match architecture.md exactly once (node scan; LF file). P13, P16 and P38 multi-line blocks were checked by eye.
- Every mirror-18b line anchor in P29 was spot-checked against the source: BoardingService 219-226/333/357-381/392/473/497/534; HelmService 270-272/296-331/454-466; CannonService 156-165/285-287/407-425; SeatStation 271-287; HullService 221-248/413-418/559-571; CargoService 693-703/741/931/936; BankService 17/27/66/162/241-258/260-342/519-534; StealService 19/32/171-178/197-207/331/401/516-548; StealRules 6/13-33/166-201; Main 20/214/234/348-374/626; ShipRegistry 10/879-890; HudController 89/246-248/1543/1783-1793/1859-1860; Balance 10/749/750/766; Content 20/307 (ProtectedShot is row 45, so 46-53 are free).
- Harbor parity holds per site. CrewService.init returns before `_live`, so crewOfPlayer and crewOfShip are always nil on Harbor. canCommand is then CrewRules.canCommand({live=false}) = isOwner for each of the six constant verbs. membersOf returns the frozen EMPTY, so countAboard = 1 or 0 as before. shipFor = getShip, so the onHeartbeat served-ship branch never runs. HelmService and SeatStation re-claim: `occupantPlayer ~= nil and getOwner == occupantPlayer` is the same as `owner ~= nil and occupantPlayer == owner`. On the BankPrompt, Stow and Bank are both isOwner, so CaptainBanks never fires and the nil plan runs the byte-identical solo block. HullService and StealService playersOf = {owner}. HudController commandedShipId() = ownShipId, and onShipAdded's ShipId test equals the OwnerUserId test, because spawnFor names Ship_<uid> and setSpawnAttributes writes both before parenting.
- Require graph: PlayerData requires only PlayerSchema and config; MatchmakingRules and CrewRules are pure; ShipRegistry requires no service. No cycle comes from BoardingService, SeatStation, HelmService, HullService, CannonService, CargoService, BankService or StealService requiring CrewService. Main inits ShipRegistry first, so CrewService.init reads the cached boot mode. CrewService's despawn listener is registered before every other service's, so seats are released while the ship is still bound.
- Value conservation: bankShares conserves exactly (captain = total - share*k, remainder ≤ k). Member own parts ≤ share and moveBackOwn ≤ moveBack. PlayerData.update never yields and has no numeric caps (reconcile only clamps negative or fractional values), so a member write that passes canWrite in the same frame cannot fail. The move-back 'lost' branch is unreachable. There is no yield between plan, captain write, takeForBank and member writes. Salvage runs once. No key can appear twice in a crew (joinerInCrew, captainIsMember, captainIsJoiner). Synthetic payees reach devPay, which returns false outside Studio.
- Studio-only surfaces: CrewService.dev, ShipRegistry.devRivalShip, BankService.devCrewBank and devCrewBankLast error outside Studio. captainShip and join guard devRivalShip with IsStudio. `_synth` is written only by devAddSynth. bankPlan's synthetic writable needs IsStudio. No client value reaches a membership or split decision, and no remote is added, so R1-R3 have nothing new. E1-E5 and C1-C3 patterns are not triggered by the new code.
- Steal layer: grabRefusal order own → crewhop → crew → sinking. sameCrew covers the crew ship and crewmates' laid-up ships. hopLocked covers both directions through pairKey, and disband locks every member pair. Members cannot carry stolen chests in M5d1: a floating chest is pickable only by its originUserId, and joining refuses a carrier. So canCommand Stow at stowSlot, onDrop and placeOnDeath opens no stolen path. carryUnanswerable(captain) uses getShip(captain), which is the crew ship. endGrace(ownerKeyOf(firingShip)) equals endGrace(shooter.UserId) for a solo ship.
- #7 and kid safety: the leave and disband paths use HelmService.forceRelease and SeatStation.forceRelease (releaseHelm/release without leftSeat, which hand back and never place). No PivotTo, velocity or Health write is added. Toast rows name nobody. There is no TextBox, remote or FireAllClients. Teams has 0 children (Edit read). CrewShipId's only writer is CrewService.setCrewShipId, and no server code reads it.
- Studio facts (Edit, read-only): Workspace.StreamingEnabled = true; Teams children = 0. DeckFollow is ship-agnostic, so members are carried on a moving deck. ShipController.isPlayerShip is true for rivals, so StopWhenEmpty uses membersOf on a Studio rival crew ship (CM6). BankService, HelmService and CannonService bind rivals (OwnerUserId ≠ 0), so the CM4 and CR step 5 CaptainBanks path works. devSpawnRival despawns the previous rival through release(), so CM9's CrewEnded fires.

## testability: NEEDS FIXES

1. [HIGH] P31 Terms, replace the bullet
"- **Rival helm stand point:** rival-local (3, 11, 21), converted with `Rival_<n>.HullRoot.CFrame:PointToWorldSpace`. The cannon stand point is rival-local (-5.5, 8, -5) with `CannonPort1.CannonSeat`. The hatch stand point is the cycle-17 Term on `Rival_<n>`."
with:
"- **Rival stand points** (rival-local; convert with `Rival_<n>.HullRoot.CFrame:PointToWorldSpace`, reach with AgentControl.teleport, wait 2 s):
  - helm (3, 11, 21): 6.9 from HelmPedestal (0, 9.5, 27), HelmPrompt reach 10;
  - hatch (3, 8, -2): 6.3 from HoldHatch (0, 5.5, -7), BankPrompt reach 8;
  - CannonPort1 (-5.5, 8, -5);
  - CannonStarboard1 (5.5, 8, -5).
  - The cycle-17 rival 'Stand point' (3, 8, -13) stays the StealPrompt point only.
- **Crew hold** (Client; one chunk: it faces, render-gates and holds, because the Assistant resets CameraType after every chunk). `SHIP` is `Rival_<n>` or `Ship_<uid>`. `PATH` is `{"HoldHatch","BankPrompt"}`, `{"HelmPedestal","HelmPrompt"}` or `{"CannonPort1","CannonSeat","CannonPrompt"}`. `FORCE` is always false in M5d1 drills.
```lua
local SHIP, PATH, FORCE = "Rival_1", { "HoldHatch", "BankPrompt" }, false
local RunService = game:GetService("RunService")
local lp = game.Players.LocalPlayer
local p = workspace.Ships:FindFirstChild(SHIP)
for _, n in PATH do p = p and p:FindFirstChild(n) end
if not (p and p:IsA("ProximityPrompt")) then return "no prompt" end
local h = p.Parent
local at = if h:IsA("Attachment") then h.WorldPosition else h.Position
local root = lp.Character.HumanoidRootPart
local cam = workspace.CurrentCamera
local frames = 0
local conn = RunService.RenderStepped:Connect(function()
	frames += 1
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 4, 0), at)
end)
task.wait(0.3)
local was = p.Enabled
if FORCE then p.Enabled = true end
p:InputHoldBegin()
task.wait(p.HoldDuration + 0.1)
p:InputHoldEnd()
if FORCE then p.Enabled = was end
conn:Disconnect()
cam.CameraType = Enum.CameraType.Custom
return string.format("was=%s dist=%.1f frames=%d moored=%s", tostring(was), (at - root.Position).Magnitude, frames, tostring(workspace.Ships[SHIP]:GetAttribute("MooredAt")))
```
  Expect `was=true`, `dist` ≤ the prompt's reach and `frames > 0`. With `frames=0` the hold is VOID: front Studio and repeat. A BankPrompt hold also reads `moored=Harbor`."
Then:
- CM4: replace "Face HoldHatch and hold the BankPrompt" with "the Crew hold (`Rival_1`, HoldHatch.BankPrompt) → `was=true … moored=Harbor`".
- CM6: replace "Face Rival_1.HelmPedestal from its helm stand point; force-hold the HelmPrompt" with "from the rival helm stand point, the Crew hold (`Rival_1`, HelmPedestal.HelmPrompt) → `was=true`".
- CM8: replace "Face `Rival_1.CannonPort1.CannonSeat` from its stand point; force-hold" with "from the rival CannonPort1 stand point, the Crew hold (`Rival_1`, CannonPort1.CannonSeat.CannonPrompt) → `was=true`".
- P35 Setup: in "the Crew read, the Crew HUD read, the apron moves, the rival helm stand point, Face, force-hold, the Toast log arm and read, and the Render snippet", replace "the rival helm stand point, Face, force-hold" with "the rival stand points, the Crew hold (used only as the fallback when E does not trigger after two presses; report it)".: The member-side holds can't be run as written on Rival_<n>. Four problems:
- P31 says "The hatch stand point is the cycle-17 Term on Rival_<n>", but cycle 17 has no such term. Its rival "Stand point" is (3, 8, -13), the StealPrompt spot. The hatch stand point (3, 8, -2) is an M4 own-ship point.
- The carried-over "Face" term hard-codes `own = workspace.Ships["Ship_" .. lp.UserId]`.
- The carried-over "force-hold" (Open Sea foundations walkthrough) hard-codes `workspace.Ships["Ship_" .. lp.UserId].CannonPort1` and CannonPrompt. Run verbatim in CM8 it seats you at your OWN ship's cannon, so `Rival_1.CannonPort1.Gunner == <uid>` fails. No force-hold exists for a HelmPrompt at all (CM6).
- "force-hold" leaves FORCE unspecified. FORCE = true bypasses the HUD filter, so CM6 and CM8 would never show that HudController's commanded-ship change makes the crew ship's OwnerOnly prompts visible to a member (`was=true`).
Also, the face and the hold sit in separate chunks. The Assistant resets CameraType after every execute_luau chunk (the cycle-18 lesson), so each hold must face, render-gate and hold inside one chunk, as the Steal hold already does.
This affects CM4, CM6 and CM8, plus CR steps 5 and 7, which name 'face Rival_1.HoldHatch/HelmPedestal' while being handed only the own-ship Face.
   FIX: Define rival stand points and one parameterized single-chunk 'Crew hold' (face + render gate + hold + the HUD-filter result) in P31's Terms. Use it with FORCE = false in CM4, CM6, CM8 and CM8b, so the expected `was=true` proves the HUD shows the member the crew ship's prompts. Hand it to call CR in place of Face and force-hold.
2. [MEDIUM] P31 step 7, replace
"call T: Part A of the Treasure walkthrough (M4), in Harbor mode. This is the stow, drop, ashore, landing-board and bank regression;"
with
"call T: Part A of the Treasure walkthrough (M4), in Harbor mode, with one change:
- at Part A's stow step, standing at the hatch stand point (3, 8, -2) and carrying, click `LocalPlayer.PlayerGui.ShipHud.DropButton` (user_mouse_input; ClientUiQuery `center` as the fallback) instead of the StowPrompt;
- within 2 s, `Carrying == false` and the ship reads `CargoCount == 1` (onDrop's own-deck auto-stow through stowSlot: sites 18 and 21);
- the rest of Part A is verbatim.
This is the ashore, landing-board, drop/stow and bank regression. Site 19 (placeOnDeath) and site 20 (the stolen-drop branch, open sea only) rest on the diff."
In P7 "Play proof", replace "computer-player call T (ashore, landing board, stow, drop, bank)." with "computer-player call T (ashore, landing board, drop-to-stow, bank).": The Harbor regression does not cover a refactored path that the patch says it covers. P7's live-safety contract and the decision summary say computer-player call T covers "ashore, landing board, stow, drop, bank". But call T is Part A of the Treasure walkthrough, and that walkthrough says: "`ShipHud.DropButton` drops a carried chest. Part A does not use it."
- Sites 20 and 21 (CargoService.onDrop) therefore get no Harbor play proof.
- Site 19 (placeOnDeath) has none either. This is acknowledged as diff-only.
- T10, the Game Master's drop/death drill, cannot stand in. It teleports after the pickup, so `Cargo.MaxStowFromPickupStuds` refuses the auto-stow, and the result is identical whether or not the owner check passed (it does not discriminate).
   FIX: Change call T so the stow at the moored isle goes through the DropButton's own-deck auto-stow. It passes the anti-teleport rule, it runs stowSlot (site 18) and the onDrop own-deck branch (site 21), and the Part A proof is unchanged. Correct the coverage text to match.
3. [MEDIUM] P31 CM7, replace
"- the Push read's `me` is within 3 studs of the helm and `hp=100` (never placed)."
with
"- **Seat read** (Server), once while seated just before CrewLeave (S0) and once 1 s after (S1):
```lua
local P = game.Players["<name>"]
local hrp, hum = P.Character.HumanoidRootPart, P.Character:FindFirstChildOfClass("Humanoid")
local l = workspace.Ships.Rival_1.HullRoot.CFrame:PointToObjectSpace(hrp.Position)
return string.format("local=%.2f,%.2f,%.2f v=%.2f hp=%d seat=%s", l.X, l.Y, l.Z, hrp.AssemblyLinearVelocity.Magnitude, hum.Health, tostring(hum.SeatPart))
```
  - Expect S1: `seat=nil`, |X| ≤ 1.5, |Z − 29.5| ≤ 2, `hp=100`, and the flat (X, Z) distance from S0 ≤ 1.5.
  - A read with X within 0.5 of 3 (Helm.ExitOffset) means the helm exit placed the avatar. That is HIGH (#7), for the luau-scripter.": CM7's #7 proof ("the Push read's `me` is within 3 studs of the helm and `hp=100` (never placed)") cannot tell placed from not placed.
- The helm exit that a placed avatar would get is Helm.ExitOffset (3, 8, 29.5), exactly 3 studs from HelmSeat (0, 8.5, 29.5) (template read).
- The Push read prints world coordinates and the RivalCarrier fields, not a distance to the helm.
- forceRelease (claim first, then unseat) leaves the root at the seat's centre line, x ≈ 0 rival-local. A placed exit puts it at x ≈ 3.
   FIX: Read the root rival-local before and after CrewLeave, and require that it stayed on the seat's centre line, not at ExitOffset.
4. [MEDIUM] P31 session CC, insert after CC4:
"- **CC4b**, the shooter side is the firing ship's Protected:
  - state: members -2001 (3, true) and -2005 (3, false), so the crew ship is not Protected; the captain's own voyagesLeft is 1 (G 3 − CC2 − CC3);
  - Pier respawn; apron away; SpawnRival (port) → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`;
  - teleport to own-local (-5.5, 8, -5); the Crew hold (`Ship_<uid>`, CannonPort1.CannonSeat.CannonPrompt) → AtCannon=true; wait 1.5 s;
  - AimDown, then Fire up to 3 shots 3.5 s apart until the Steal read shows `pvp=allowed` and `rival.hull=80`. The old rule answers `refused shooter`. The toasts contain no 45;
  - LeaveCannon; apron back.
  - CC5's expected reply is unchanged (`disbanded members=2`). SpawnRival takes no synthetic key, so the CrewAddSynth keys are unchanged."

P31 session CM, insert after CM8:
"- **CM8b**, the grace belongs to the firing ship:
  - still in Rival_1's crew; apron east (`CFrame.new(255, 52, 110)`);
  - from the rival CannonStarboard1 stand point, the Crew hold (`Rival_1`, CannonStarboard1.CannonSeat.CannonPrompt) → AtCannon=true; wait 1.5 s;
  - `DH("GraceStart", "<name>", "rival")` → `graceLeft=60`;
  - AimDown, then Fire up to 3 shots 3.5 s apart until the Steal read's `pvp` reads `refused zone` (a ball landed on Ship_<uid>). Then the Steal read shows `rival.graceLeft=0` and `own.hull=100`. The old rule leaves `rival.graceLeft` above 50;
  - LeaveCannon; apron back."

P37, in the MEDIUM risk, replace "Proof: CC1 and the reviewer." with "Proof: CC1, CC4b, CM8b and the reviewer.": Two changed PvP lines have no play proof, though the Risk Areas name "CC1 and the reviewer" as the proof:
- StealService.pvpAllowed now ends `endGrace(ownerKeyOf(firingShip))`;
- the shooter side is now `isShipProtected(firingShip)`.
CC1 exercises only the target side and the badge. Both changes can be shown discriminatingly with one client and no damage to the player's own ship:
1. A captain who is Protected, with an unwritable synthetic member, fires at a port rival. The old code answers `refused shooter`; the new code answers `allowed`.
2. A member at Rival_1's starboard cannon fires at his own laid-up ship with the apron moved east. Ship_<uid>'s HullRoot (x -25) is then inside the grown zone only, Rival_1 (x -65) is outside both, and Fire is allowed (inCannonZone). The decider runs, endGrace comes before the zone check, and the verdict is `refused zone`, so no hull damage. The old code ends the player's grace; the new code ends the rival's.
   FIX: Add CC4b and CM8b.
5. [MEDIUM] P31 session CM, insert before CM10:
"- **CM9b**, a leave by Rejoin (Main's leave runs CrewService.clear first):
  - still in Rival_2's crew after CM9;
  - `DH("Rejoin", "<name>", GV)` → `started`;
  - within 2 s: CrewShipId nil, the toasts contain 50, and the Crew read shows `role=none` and `hops=1`;
  - then `DH("CrewJoinRival", "<name>", -1002)` → `refused crewhop`."

P31 session CC, insert before CC5:
"- **CC4c**:
  - `DH("CrewAddSynth", "<name>", 3, true)` → `… size=4 key=-2006`, then `DH("CrewAddSynth", "<name>")` → `refused full`;
  - `DH("Rejoin", "<name>", G)` → `started`; within 2 s: CrewShipId nil and the Crew read shows `role=none`;
  - Pier respawn."

Replace CC5 with:
"**CC5**, the disband:
- `DH("CrewAddSynth", "<name>", 3, true)` → `joined captain=<uid> ship=Ship_<uid> size=2 key=-2008`;
- CrewLeave → `disbanded members=1`;
- within 1 s: CrewShipId nil, and the Crew read shows `role=none`.": Main's leave now runs `CrewService.clear` first on every server. That is the Rejoin and PlayerRemoving path, which disbands a captain's crew or removes a member, releases his seats and clears CrewShipId. No drill exercises it:
- CC5 and CM7 use the DevHooks CrewLeave, which calls disband or leaveCrew directly;
- a solo client cannot leave the server, but DevHooks Rejoin runs the same `leave(player, true)` (Main devRejoin).
   FIX: Add a Rejoin-while-crewed drill to CM and to CC.
6. [MEDIUM] P31, replace H6 with:
"- **H6**, Return parity:
  - `AgentControl.teleport("<name>", Vector3.new(0, 4.5, 232))` (HarborSpawn; reported); wait 2 s;
  - in one Client round: the Render snippet (RenderStepped > 0) and `LocalPlayer.PlayerGui.ShipHud.ReturnButton.Visible == true`;
  - ReturnButton click (user_mouse_input, instance path `LocalPlayer.PlayerGui.ShipHud.ReturnButton`; ClientUiQuery `center` as the fallback) → within 2 s, `AboardShipId == "Ship_<uid>"`.
  - Visible false at a distance of more than 60 studs is a HIGH miss. RenderStepped 0 is VOID."
In CM3 and P35 step 4, insert before the click: "read `ShipHud.ReturnButton.Visible == true` and the Render snippet in the same round".: H6, the Return parity check, can't run as written. It starts "from HarborSpawn", but the step before it (H5 = cycle 18's H6) ends with a Pier respawn: the player stands at (-2, 7.5, 106), about 23 studs from Berth 3's HullRoot. That is below Boarding.ReturnMinDistance (60), so the HUD hides the ReturnButton and the server's Return refuses. No teleport is specified.
The click is also a tap with no Visible precondition and no render gate in its round. CM3 and CR step 4 lack the same precondition.
   FIX: Teleport explicitly, then check visibility and render in the same round as the click.
7. [LOW] P37, in the LOW [cycle 19] block, append:
"- The member side of `playersOf` (ShipSinking 13, Leak, Raided) and a member's berth and landing board (sites 4 and 5) have no solo drill: SinkOwn and HitOwn target your own ship only, and a Studio rival has no berth. They rest on the diff and C1, and on M5d2's L15 (a real two-account crew). Optional in M5d2: `DH(\"SinkOwn\", \"<name>\", \"rival\")` → HullService.devSink(`_rival.ship`); expect toast 13 for a member aboard, then 51 when the rival is released."
P36, L15: append "…, the ShipSinking, Leak and Raided toasts on the member's client, and a member's board at the captain's berth.": The member side of `playersOf` has no drill and no DevHooks route:
- ShipSinking (site 16), Leak (site 17) and Raided (StealService.onGrab), each sent to a real member;
- a member's board at the captain's berth or the isle landing (sites 4 and 5, crew branch).
Why no route exists:
- SinkOwn and HitOwn target only your own ship, and HitOwn makes no hole;
- a Studio rival has BerthIndex 0;
- no op gives another ship a crew that the player could rob.
In solo these branches are proven only by the diff. The patch's Risk and live-safety text does not say so for the open-sea side.
   FIX: State it explicitly and hand it to L15. Optionally add a Studio-only "rival" target to SinkOwn after the reviewer confirms the rival settle and release path.
8. [LOW] P31 step 0d, replace
"- `CrewShipId` hits only HudController (the lines at :611, :1543 and :1859);"
with
"- `CrewShipId` has exactly 4 hits, all in StarterGui.ShipHud.HudController. script_grep counts non-blank lines only, so its numbers are 564, 1413 (a comment), 1443 and 1738; the mirror's are :611, :1513, :1543 and :1859. Match on content: `holderId == localPlayer:GetAttribute(\"CrewShipId\")`, the `[M5] CrewShipId` comment, `shipId == ownShipId or shipId == localPlayer:GetAttribute(\"CrewShipId\")` and `elseif name == \"CrewShipId\"`.": Step 0d's expected `CrewShipId` grep doesn't match what script_grep returns:
- script_grep finds 4 hits, not 3 (the comment at mirror :1513 also matches);
- script_grep numbers lines without counting blank lines. Live read: 564, 1413, 1443, 1738, against mirror 611, 1513, 1543, 1859.
   FIX: Expect 4 hits, by script_grep's own line numbers and the content.
9. [LOW] - P31 step 2, C1: replace "Expect `<n> cases 0 failed ` (n is about 200)." with "Expect exactly `202 cases 0 failed `."
- P31 H1: replace "the Crew read shows `role=none hops=0 synthPaid={}`" with "the Crew read shows `\"role\":\"none\"`, `\"hops\":0`, `\"members\":[]` and `\"synthPaid\":[]` (JSONEncode writes an empty table as [])".
- P31 CM9: replace "a second CrewBank → `refused empty`." with "wait 2 s (the lid pop holds `_bankBusy` for 0.9 s), then a second CrewBank → `refused empty`.": Several expected output lines are not what the code produces:
- C1's expected line is given as "about 200" cases. The chunk's check() calls count to exactly 202.
- H1 expects the Crew read `synthPaid={}`, but HttpService:JSONEncode of an empty table returns `[]`. So does `members`.
- CM9's "a second CrewBank → refused empty" depends on timing: devCrewBank tests `_bankBusy` before the rack, and lidBeat holds busy for 0.3 + 0.6 s with two chests. A fast second call returns `refused busy`.
   FIX: Make the expected lines exact.
10. [LOW] P35 Setup, replace "- The render gate has passed." with "- The computer-player's first Client round after Game Started runs the Render snippet (RenderStepped > 0) and then the Toast log arm (the arm order). Step 1's 'run the Toast log arm' is that round."
P31 Terms, add: "- **Toast log indices** add 13 ShipSinking, 46 CrewShare, 47 CrewShareMissed, 48 CaptainBanks, 49 CrewJoined, 50 CrewLeft, 51 CrewEnded, 52 CrewMateJoined and 53 CrewMateLeft.": CR (P35) says in Setup "The render gate has passed", but also "The computer-player starts and stops the session". The render gate cannot pass before the session exists. The arm order, which puts the Render snippet, then the Toast log arm, in the first Client chunk after Game Started, is not given to CR.
The Terms also do not extend the Toast log index list (cycle 17: 9 … 43; cycle 18: 44, 45) with the indices the drills cite: 13 ShipSinking and 46-53.
   FIX: Make the render gate and the arm CR's own first round, and extend the index list.
11. [LOW] P31 Terms, add: "- **Crew census** (Server): `local n = 0 for _, pl in game.Players:GetPlayers() do for k in pl:GetAttributes() do if k == \"CrewShipId\" or k == \"ShipId\" then n += 1 end end end return \"crewAttrs=\" .. n`. Expect `crewAttrs=0` wherever a drill expects no crew."
In CC5 and CM10, replace "the census reads `playerAttrs=0`" with "the Crew census reads `crewAttrs=0`".
In the 'No two-client tooling' Term, replace "The Game Master greps its own chunk log for these names at step 4" with "At step 4 and at step 7 the Game Master greps `gamemaster/reports/cycle-019/` (every Client and Server chunk is filed there verbatim) for these names. The expected count is 0.": Two checks don't prove what they claim:
- CC5 and CM10 use "the census reads `playerAttrs=0`" as a crew-cleanup proof. The cycle-18 census counts only player attributes matching ^Chase, ^Shield, ^Protected and ^Grace, so it cannot see CrewShipId or a stray ShipId.
- The 'No two-client tooling' grep at step 4 targets "its own chunk log", which is not a defined file.
   FIX: Extend the census and name the grep target.
12. [LOW] P31 CM1, append:
"- `DH(\"CrewJoinRival\", \"<name>\", -1001)` again while a member → `refused increw`."
In P31 CM0, after the Pier respawn, add:
"- `DH(\"GiveChest\", \"<name>\", \"Small\", 1)` → `given`; apron back; SpawnRival is not needed yet;
- `DH(\"CrewJoinRival\", \"<name>\", -1001)` → `refused norival`;
- then, after CM1's SpawnRival with the apron back: → `refused cargo`;
- then `DH(\"Respawn\", \"<name>\", 3)` (Pier respawn; the held rack is restored) does not empty the rack, so use `DH(\"Rejoin\", \"<name>\", GV)` + Pier respawn before CM1."
If this ordering is too heavy, drop the `cargo` row and keep `increw` only.: In play, only two join refusals are exercised: `laidup` (CM1) and `crewhop` (CM8). The facts CrewService itself derives for the other refusals go untested in play, though C1 covers the pure rule:
- `increw`, from `_crewOf`;
- `cargo`, from the own CargoCount;
- `full`, from `crewSize`. CC4c above now covers this one.
Each is a cheap, discriminating single-client step.
   FIX: Add two one-line steps to CM1.

Verified:
- Main.onDevInvoke passes (op, first, second, third). The patch's `CrewService.dev(op, target, second, third)` maps `DH("CrewAddSynth", name, left, writable)` to `devAddSynth(player, left, writable)` correctly, and Handoff is forwarded through `forwardDev(op, target, second)` ("ok saved" / "ended").
- Main init order: ShipRegistry.init comes first, so serverMode is cached before CrewService.init. CrewService.init runs before ShipController, Boarding, Helm and Cannon init, so its onShipDespawning listener runs first. On a rival despawn, the disband's onMemberLeft listeners (HelmService/CannonService forceRelease) run while the rival is still bound and still in `_rivalShips`, so devRivalShip resolves it.
- StealService.devSpawnRival despawns the previous rival (ShipRegistry.devDespawnRival → release → despawn listeners). So CM9's 'toasts contain 51' follows from CrewService's listener disbanding a synthetic captain's crew. `_rivalCount` starts at 0 in each play session, so Rival_1 has key -1001.
- Ledger arithmetic checks out against CrewRules.bankShares and the bankCrew line format:
- CC2: 550/n=3 → share 183, captain 184, sum 550; own split 183/183/184;
- CC3: 200/n=2 with -2005 skipped → 100/100;
- CM5: n=1 → `share=550 captain=-1001:550 members=none skipped=<uid> sum=550`;
- CM9 and CR: 275/275.
Chest values come from Content.TreasureTypes (Small 50, Captain 150, Gilded 400) and Dev.RivalRackTypes {Captain, Gilded} = 550.
- CM9's Session deltas (doubloons +275, valueBanked +275, voyagesBanked +1, chestsBanked +0) follow from creditPart(member, 275, 275, 0, voyage=true, 0). Rival rack items are not stolen, so bankSplit counts them as own.
- CrewProbe's string.format argument order matches H1's expected line. On Harbor, `live=false` makes canCommand equal isOwner for every verb, including the AI practice ship, so parity is k/k with k = 6 × #Workspace.Ships.
- H2: on Harbor every CrewService.dev mutator returns `dark`. devCrewBank returns `refused nocrew` (bankPlan is nil because crewOfShip is gated by `_live`). CrewBankLast returns `none`.
- CM6 discriminates: ShipController's StopWhenEmpty applies to rivals (isPlayerShip = OwnerUserId ≠ 0). The old countAboard returns 0 for an ownerless rival, so target speed stays 0; the new membersOf counts the seated member. Notch 1 = 12 studs/s at Acceleration 3, so Speed ≥ 10 within 8 s. HelmCommands keys R/W/S exist in Content.
- The Rival_1 spot (-65, 0, 110) is inside BankZone (x -140..140, z 60..250), and spawn sets AnchorDown true. So devCrewBank's landingOf check passes, and the new BoardingService branch writes MooredAt=Harbor, which the HUD's WhenBankable filter needs for a member's BankPrompt.
- HudController: CargoFormat "🧰 %d/%d · 🟡 %d" with Cargo.MaxSlots 6 gives the expected `cargo=true/🧰 2/6 · 🟡 550`. Rivals carry tag "Ship" and ShipId "Rival_n" (setSpawnAttributes), so the CrewShipId edge's GetTagged(SHIP_TAG) search can select them. onShipRemoved clears `_ownShip`. Studio Edit has the OwnShipMarker BillboardGui.
- Template reads in Edit (studio d88416d3, read-only):
- HelmPedestal (0, 9.5, 27); HelmPrompt under HelmPedestal, reach 10, HoldDuration 0, OwnerOnly true;
- HelmSeat (0, 8.5, 29.5);
- HoldHatch.BankPrompt, reach 8, HoldDuration 0;
- CannonPort1.CannonSeat (-5.5, 5.5, -9), with CannonPrompt under the seat, reach 8;
- MastFlag is a Part.
- Edit state: Teams has 0 children; Content.Messages = 45 (13 ShipSinking, 18 Banked); ShipHud has 18 children; no ServerStorage Dev attributes; helpers=false. GetTextSize at 14 px GothamBold for the 8 new toasts: 124, 272, 257, 150, 240, 250, 194, 180, all ≤ 338.
- In mirror 18b, CrewService, CrewRules, canCommand, shipFor, devRivalShip, CrewShare, CaptainBanks and StudioTestService each have 0 hits. CrewShipId appears only in HudController (4 lines). Ship_ hard-codes exist only in HudController, GuideView, CrewController and ShipwrightController. DeckFollow is generic (VoxelParts.shipOf).
- C1's chunk is internally consistent:
- all check() calls total 202;
- StealRules and Balance require nothing, so clones require cleanly;
- the G grab table is complete, and the nil crewHop/crewMember fields read as 'no';
- the bankShares invariants hold for k = 0..3.
- CM1's `refused laidup` then `joined` follows joinRefusal's order:
- captainShipOk, full and crewhop come before the real-joiner rows;
- a GV joiner is graduated, not seated and not carrying;
- own CargoCount is published as 0 at bindShip;
- the apron moves change ShipRegistry.inSafeZone.
- CM9's Steal hold reaches `refused crewhop`:
- after CrewLeave, CrewShipId is cleared, so the NotOwnShip filter shows Rival_2's StealPrompt;
- a rival is never Protected, and the apron is away, so the prompt exists;
- crewhop sits right after `own` in the patched grabRefusal, ahead of every zone and reach check.
- CannonService's Fire requires inCannonZone(firing ship), and HullService.applyHit calls the PvP decider for every player ball on a player ship in OpenSea, before any zone verdict. So the proposed CM8b (apron east, member fires from Rival_1 at Ship_<uid>) ends the rival's grace with `refused zone` and does no hull damage.

