=== REVIEW REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/luau-reviewer-cargo.md
Architecture: gamemaster/architecture.md (M4 Treasure revision plus the U-patches, commit 6a851ec)
Task: code review round 1 of cycle 11 (M4 Treasure), CARGO AND SERVER scope.
Scope: MEDIUM — 2 scripts read in full (CargoService 1066 + TreasureSpawner 148 = 1214 lines). 9 more were read as full diffs against d12aecc, with each changed function re-read in Studio: BoardingService, HelmService, CannonService, CourseService, TutorialService, Main, HullService, Balance and Content. I also checked 17 integration points. Out of scope: PlayerData, PlayerSchema, BankService and ShipwrightService (the money/data reviewer), and HudController, GuideView, GuideTrail and ShipwrightController (the client/guide reviewer). I read GuideRules rule 2b only for the U2 match.
Completeness: every in-scope script was read to its last line and the counts match. CargoService (1066 lines, 34722 bytes) and TreasureSpawner (148 lines, 4429 bytes) were read from the mirror. Their byte counts equal Studio's (inventory chunk) and .mirror-manifest.json, and every line cited below was re-read with script_read. The inventory holds 36 scripts, all --!strict, with no ServerStorage.AgentHelpers.
Play session: none (get_studio_state: Edit, only the Edit datamodel); Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- 36 scripts. remote-audit 0 (6 handlers, 6 callers), exploit-lint 0, content-lint 0, selene 0, stylua 0, schema-guard clean (v2 vs the v1 baseline); blocking 0. Nothing to judge.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: The CourseService compass keys on hard-coded step numbers, while GuideRules rule 2b keys on each row's Guide flow
Location: ServerScriptService.Services.CourseService:36-40 and :175-201   (mirror: gamemaster/src-mirror/ServerScriptService/Services/CourseService.luau:36)
Expected: the U2 test stays in lockstep with GuideRules rule 2b. Rule 2b (GuideRules.luau:460-466) reads `Content.TreasureSteps[step].Guide` ("Chest", "Stow").   Actual: the test matches today (steps 3-4 are Guide Chest/Stow; not Carrying, `CargoCount < 1`, `MooredAt ~= "Isle"`), but it keys on the constants CHEST_STEP 3, STOW_STEP 4, ISLE_STEP_LAST 2 and HOME_STEP_FIRST 5.
Impact: none today. If a TreasureSteps row is inserted or reordered (house rule: new content is a config row), the guide and the compass arrow split with no warning. The kid then gets a Wait at the helm with no arrow, which is the exact bug U2 fixed.
Fix: luau-scripter, at the next touch of CourseService: replace the four step constants with Guide-flow sets and read the flow from the step's row.
Current code:
```lua
local LANDING_HARBOR = "Harbor"
local ISLE_STEP_LAST = 2 -- treasure steps 1-2 sail to the isle and moor there
local HOME_STEP_FIRST = 5 -- treasure steps 5-6 sail home and bank
local LANDING_ISLE = "Isle" -- [U2] the MooredAt value of the isle landing (BoardingService)
local CHEST_STEP = 3 -- [U2] treasure step 3 (FindChest)
local STOW_STEP = 4 -- [U2] treasure step 4 (StowChest)
```
```lua
-- [M4] The treasure compass target after the course and the fight: its CompassTarget name and
-- world point, or COMPASS_NONE and nil.
local function treasureTarget(owner: Player, ship: Model, position: Vector3): (string, Vector3?)
	local stepValue = owner:GetAttribute("TreasureStep")
	local step = if typeof(stepValue) == "number" then stepValue else 0
	local complete = owner:GetAttribute("TreasureComplete") == true
	local cargoValue = ship:GetAttribute("CargoCount")
	local cargo = if typeof(cargoValue) == "number" then cargoValue else 0
	-- [U2] Steps 3-4 with no chest in hand or on the rack point back at the isle until the ship is
	-- moored there: GuideRules guides them as the Isle step on the same test (rule 2b).
	local lostIsle = step >= CHEST_STEP
		and step <= STOW_STEP
		and owner:GetAttribute("Carrying") ~= true
		and cargo < 1
		and ship:GetAttribute("MooredAt") ~= LANDING_ISLE
	if not complete and ((step >= 1 and step <= ISLE_STEP_LAST) or lostIsle) then
		return COMPASS_ISLE, laneExitPoint(ship, position) or Balance.Landing.IsleMoorPoint
	end
	local homeStep = step >= HOME_STEP_FIRST and step <= #Content.TreasureSteps
	if
		ship:GetAttribute("MooredAt") ~= LANDING_HARBOR
		and ((not complete and homeStep) or (complete and cargo > 0))
	then
		return COMPASS_HOME, Balance.Landing.HarborMoorPoint
	end
	return COMPASS_NONE, nil
end
```
Replacement code (complete block and function, paste as-is):
```lua
local LANDING_HARBOR = "Harbor"
local LANDING_ISLE = "Isle" -- [U2] the MooredAt value of the isle landing (BoardingService)
-- [M4] The compass keys on the Content.TreasureSteps Guide flow, the same key that
-- GuideRules.resolveTreasure dispatches on (rule 2b). A new or reordered row then never splits the
-- compass from the guide.
local ISLE_FLOWS: { [string]: boolean } = { Isle = true, Anchor = true } -- sail there, moor there
local CHEST_FLOWS: { [string]: boolean } = { Chest = true, Stow = true } -- [U2] rule 2b's steps
local HOME_FLOWS: { [string]: boolean } = { Home = true, Bank = true } -- sail home, bank
```
```lua
-- [M4] The treasure compass target after the course and the fight: its CompassTarget name and
-- world point, or COMPASS_NONE and nil. The step's Guide flow decides, as in GuideRules.
local function treasureTarget(owner: Player, ship: Model, position: Vector3): (string, Vector3?)
	local stepValue = owner:GetAttribute("TreasureStep")
	local step = if typeof(stepValue) == "number" then stepValue else 0
	local row = Content.TreasureSteps[step]
	local flow = if row then row.Guide else ""
	local complete = owner:GetAttribute("TreasureComplete") == true
	local cargoValue = ship:GetAttribute("CargoCount")
	local cargo = if typeof(cargoValue) == "number" then cargoValue else 0
	-- [U2] Chest and Stow with no chest in hand or on the rack point back at the isle until the
	-- ship is moored there: GuideRules guides them as the Isle step on the same test (rule 2b).
	local lostIsle = CHEST_FLOWS[flow] == true
		and owner:GetAttribute("Carrying") ~= true
		and cargo < 1
		and ship:GetAttribute("MooredAt") ~= LANDING_ISLE
	if not complete and (ISLE_FLOWS[flow] == true or lostIsle) then
		return COMPASS_ISLE, laneExitPoint(ship, position) or Balance.Landing.IsleMoorPoint
	end
	if
		ship:GetAttribute("MooredAt") ~= LANDING_HARBOR
		and ((not complete and HOME_FLOWS[flow] == true) or (complete and cargo > 0))
	then
		return COMPASS_HOME, Balance.Landing.HarborMoorPoint
	end
	return COMPASS_NONE, nil
end
```
With today's rows this gives the same output for every step: rows 1-2 are Isle/Anchor, 3-4 Chest/Stow and 5-6 Home/Bank; 0 and 7 have no row. Re-run the M2/U3 GuideRules checks after the edit.

#2 [LOW]: Nothing checks at boot that every chest spawn is within stow range of a moored ship
Location: ServerScriptService.Services.TreasureSpawner:123-131   (mirror: gamemaster/src-mirror/ServerScriptService/Services/TreasureSpawner.luau:123)
Expected: the invariant behind Cargo.MaxStowFromPickupStuds holds: (farthest ChestSpawn from Landing.IsleMoorPoint) + Landing.MoorStuds <= MaxStowFromPickupStuds. Today that is 160 + 80 = 240 <= 250 (ChestSpawn4 at (-380, 6.5, -790), read in Edit).   Actual: the invariant lives only in a Balance comment.
Impact: none today. If an isle edit or a Balance change breaks it, a chest from the far point can be picked up and carried aboard, but the stow check refuses it silently (the anti-teleport check). Drop on your own deck also keeps it carried. The chain then holds at StowChest with no toast, which is a silent dead end for a kid.
Fix: luau-scripter, at the next touch of TreasureSpawner: add a boot warning after the point-count warning.
Current code:
```lua
	if #_points ~= EXPECTED_POINTS then
		warn(
			string.format(
				"TreasureSpawner: %d ChestSpawn-tagged Parts, expected %d",
				#_points,
				EXPECTED_POINTS
			)
		)
	end
```
Replacement code (complete block, paste as-is):
```lua
	if #_points ~= EXPECTED_POINTS then
		warn(
			string.format(
				"TreasureSpawner: %d ChestSpawn-tagged Parts, expected %d",
				#_points,
				EXPECTED_POINTS
			)
		)
	end
	-- A chest from a point farther than Cargo.MaxStowFromPickupStuds - Landing.MoorStuds (flat) from
	-- the isle mooring could never be stowed from a ship moored there: the anti-teleport check would
	-- refuse it silently and hold the chain at StowChest. Say so at boot.
	local stowReach = Balance.Cargo.MaxStowFromPickupStuds - Balance.Landing.MoorStuds
	for _, point in _points do
		local offset = (point.part.Position - Balance.Landing.IsleMoorPoint) * Vector3.new(1, 0, 1)
		if offset.Magnitude > stowReach then
			warn(
				string.format(
					"TreasureSpawner: %s is %.0f studs from Landing.IsleMoorPoint, beyond the %.0f a moored ship can stow from",
					point.part.Name,
					offset.Magnitude,
					stowReach
				)
			)
		end
	end
```

KID SAFETY:
- Paid grants: no purchases in the place. MarketplaceService, PromptProductPurchase and PurchaseFinished have 0 hits (mirror grep plus Studio script_grep). Doubloons are earned only.
- ProcessReceipt count: 0, no products sold (Studio script_grep: no matches).
- PolicyService: not applicable. There are no paid random items and no trading. Chest tiers are free, fixed and shown before pickup (ObjectText `DisplayName · value 🪙`), every tier has one glow colour (Cargo.GlowColorHex FFD27A) and one beacon glyph, and there is no Robux path.
- Free text between players: none. The game has no TextBox; the only TextBox in the DataModel is Studio's MaterialPicker plugin under RobloxPluginGuiService. Content has 0 hits for rare, legendary, lucky, odds, mystery or spin, and the M4 Messages rows are positive only.
- Client-supplied amount/reward/position/outcome: none. Cargo_Drop takes nothing (CargoService.luau:1060-1062 ignores extra arguments), and the server's own drop ray decides the outcome. The Pickup, Stow, Ashore and IsleLanding Board prompts carry no payload. Shipwright_Buy and Shipwright_Equip take only slotIndex and optionIndex (indices; the money reviewer owns their checks).

VERIFIED CORRECT:
- Security:
  - PickupPrompt (CargoService.luau:593-666) runs its checks in spec order: rate limit "PickupPrompt"; getCharacter (alive) and SeatPart nil; empty-handed; `_items[uid] == item`; holder is spawn, or floating with `originUserId == player.UserId` (:610, so floating loot is ForUserId-only on the server as well as by the prompt attribute); then inReach.
  - StowPrompt (:669-687) and stowSlot (:482-509) run rate limit, guard, a carry, owner, not Sinking, `_carried[player] == item`, isAboard, hatch inReach, free slot (else RackFull), then the anti-teleport check: flat HullRoot to pickupPos <= 250, and nil pickupPos is refused (:358-366).
  - Cargo_Drop (:693-722) runs rate limit, the carry, the guard, then the server ray. Another ship's deck (an AI ship included) refuses the drop; your own deck runs stowSlot with no hatch reach, and a refusal keeps the chest carried.
  - AshorePrompt (BoardingService.luau:432-457) runs its 8 guards in spec order and pivots only to the AshorePoint attachments resolved at init: IsleLanding.Bollard.AshorePoint (-380, 7.5, -697) and HarborSpawn.AshorePoint (0, 8, 232), both present.
  - The IsleLanding BoardPrompt (:407-425) runs rate limit "BoardPrompt", guard and SeatPart, own ship not Sinking, inReach, then `landingOf == LandingId` (the bollard's LandingId attribute is "Isle").
  - boardTo (:243-262) refuses a carrier unless allowCarry is true. Its callers (Studio grep) are the berth, ladder and isle prompts with `true`, and Ship_ReturnRequest and onShipRespawned with no argument.
  - The berth clause (:392-398) is `dist > MooredMaxDistance and landingOf ~= "Harbor"`, with the BerthIndex check unchanged.
  - Carriers are refused at the helm (HelmService.luau:281) and at the cannon (CannonService.luau:156). The ladder allows a carrier, per Decision 2.
  - The anti-teleport check holds: ships move only on the server, and the BankZone (x -140..140, z 60..250) is more than 850 studs flat from every ChestSpawn.
- Data: CargoService requires no PlayerData and never writes a profile, and unbanked cargo is memory only. stowGift re-checks ship, Sinking and free slot, stows through placeOnRack/stowInto with pickupPos nil, and never touches a carry. devGive and devState each start with the `RunService:IsStudio()` error guard (:986, :1008), and devGive validates typeId, a whole slot in 1..6, and a free slot.
- Memory and lifecycle:
  - The pickup order (:621-665) is: prompt destroyed, spawn listeners, holder, originUserId, `pickupPos = item.pickupPos or base.Position` (set once), `base.Anchored = false` before the parts go massless and non-colliding, beacon off, PivotTo, CarryWeld, `_carried`, Carrying, then `WalkSpeed = StarterPlayer.CharacterWalkSpeed * 0.8` (12.8, never a multiple) and the watch. All of it runs in one frame with no yield. LootModels read in Edit: Base anchored, Lid unanchored on LidMotor, Lid Massless, PivotOffset puts the pivot at the base bottom, no prompt in any model.
  - stowInto (:373-409) destroys CarryWeld (and any PickupPrompt) before PivotTo and adoptPart. floatItem (:415-447) destroys CarryWeld before PivotTo and the anchor. Both end a carry only through `carrierOf(item)`, which is the `_carried[player] == item` test, so a gift or restore never ends a carry.
  - Death (placeOnDeath :515-552, onCarrierDown :554-572) calls none of getCharacter, isAboard or inReach. It runs in pcall; on failure a still-carried chest is forgotten. Every branch ends in endCarry or unwatch, and WalkSpeed is left alone for a dead humanoid (Health > 0 guard).
  - clear (:942-980) destroys the carried chest, the rack, the held rack and the player's own floating items, then disconnects the watch, sets Carrying false while parented, and restores the speed on a live humanoid.
  - onShipDespawning (:767-792) disconnects the StowPrompt connection and holds the items as data (model nil, holder "held") only for an owner still in Players; getOwner is still set while release runs its listeners (ShipRegistry.luau:146-176). onShipPreparing (:797-824) takes `_held` and sets it nil first, re-clones each chest and restores it through stowInto at its old slot (slotTaken guards against a double chest), publishes, and defers CargoSaved. goLive then unanchors the restored chests.
  - Every Connect has an owner: prompt connections die with their prompt, the watch disconnects in unwatch, and the stow connections disconnect on despawn. BoardingService's AshorePrompt connection sits in `_shipConnections` (unbindShip), and `_landingConnections` unbinds on tag removal. The Heartbeat connections are module-lifetime.
  - `_carried`, `_watch`, `_held` and the player's floating items are cleared in clear. `_items` is bounded: 6 spawn, 20 floating, 6 per rack.
- Cross-system:
  - Cargo_Drop fires with nothing (HudController `Remotes.Cargo_Drop:FireServer()`) and is handled with nothing.
  - RemoteCooldowns has PickupPrompt, StowPrompt, AshorePrompt, Cargo_Drop and Shipwright_Buy; BoardPrompt uses Default.
  - The Sloop template's HoldHatch holds StowPrompt, BankPrompt and AshorePrompt, and RackBase holds Slot1..6 Attachments. Every seat has CanTouch false, so no carrier can be seated by touch.
  - Tags: Landing 1, BankZone 1, ChestSpawn 8, Berth 4.
  - The Messages rows RackFull, CargoSaved, TreasureStepDone and GiftChest exist.
  - Each attribute has one writer: Carrying, CargoCount, CargoValue and the Base Holder/TypeId/Value/Uid attributes plus the Chest tag belong to CargoService; MooredAt and LandingInRange to BoardingService; CompassTarget to CourseService; TreasureStep and TreasureComplete to TutorialService. The only WalkSpeed writer in the place is CargoService.
  - The require graph has no cycle: CargoService requires BoardingService, RateLimiter, ShipRegistry and VoxelParts; TreasureSpawner and BankService require CargoService; ShipwrightService requires BankService. BoardingService, HelmService, CourseService and TutorialService read attributes only.
  - Main's init order is as specified: LoadoutService, CargoService, TreasureSpawner, BankService, then ShipwrightService, so the restore runs after the look. The leave order is RateLimiter.clear, CargoService.clear, the M3 clears, ShipRegistry.despawn, then PlayerData.release. Workspace.Loot is created, and REQUIRED_REMOTES holds 7.
  - CompassTarget U2 (CourseService.luau:185-189) equals rule 2b (GuideRules.luau:460-466): not Carrying, CargoCount < 1 and MooredAt ~= "Isle" on steps 3-4 (Guide Chest/Stow). Nil attributes resolve the same way on both sides.
  - TreasureSpawner (:44-90, :132-143) spawns only rows with Weight > 0 (Streak is 0), stops at `active >= MaxActive` (6), sets `readyAt = now + 60` at pickup, and computes the pivot as base-bottom with yaw only toward FacePoint. No spawn lies on FacePoint's XZ, so lookAt is never degenerate.
  - The TutorialService checks NearIsle, MooredAtIsle, HasChest, ChestStowed, MooredAtHarbor and Banked match the spec and read attributes only.
  - Ai_1 is untouched: AiShipService and ShipRegistry are byte-identical to d12aecc, CargoService and BoardingService return early from bindShip for OwnerUserId 0, rangeOf returns "" for AI ships, and CourseService skips AI ships.
- Conventions: --!strict on all 36 scripts. The in-scope files use no wait(, spawn(, delay( or two-argument Instance.new. Every M4 tunable is in Balance.Cargo, Treasure, Landing or RemoteCooldowns, and the values match the architecture's Config rows (3613-3625). Content's asserts cover TreasureTypes (whole Value >= 1, whole Weight >= 0, the model in CHEST_MODELS, one spawnable row, Streak present with Weight 0).
- Not confirmed (runtime, for the Game Master in step 7a; a Server datamodel chunk unless noted):
  - (a) The carry follows a teleport. After a T10 pickup, trigger the IsleLanding BoardPrompt, then read `local r=plr.Character.HumanoidRootPart; local b=<chest>.Base; return b.AssemblyRootPart==r, (b:GetPivot().Position-(r.CFrame*Balance.Cargo.CarryOffset).Position).Magnitude`. Expect `true` and a value under 0.5. Also expect `plr.Character.Humanoid.WalkSpeed == 12.8`.
  - (b) Stow re-roots the chest. After StowPrompt, expect `b.AssemblyRootPart == ship.HullRoot`, `b:FindFirstChild("CarryWeld") == nil`, `b:FindFirstChild("PickupPrompt") == nil`, Holder "rack", WalkSpeed 16 and Carrying false.
  - (c) The death rule. While carrying on the isle ground, run `plr.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)` (a drill write, not game code). DevHooks "Cargo" should read carrying null and floatingOwn 1, Carrying should be false, and the chest's PickupPrompt ForUserId should equal the UserId. Repeat with `plr:LoadCharacter()` for the CharacterRemoving path.
  - (d) Anti-teleport (the T10 bullet). AgentControl.teleport to (0, 8, 232) while carrying, then board at your berth and trigger StowPrompt. Expect the rack unchanged and Carrying still true; then Drop, and the chest sits by HarborSpawn.
  - (e) Refill. After a pickup, a spawn chest appears within 1-2 s at one of the free points: 6 of 8 points are active, so the two never-filled points are ready at once, by spec. The taken point refills only 60 s after its pickup.
- Observations (not issues):
  - A chest can be banked before FightComplete, because nothing gates the isle, pickup or bank on the chain. A profile restored with treasureComplete but not fightComplete then gets `TreasureStep = 1` from tickFight's live FightComplete while TreasureComplete stays true. The HUD (treasureRunning), GuideRules and CourseService all key on TreasureComplete, so nothing shows. This is harmless; the architect may note it.
  - The anti-teleport refusal is silent by spec. A kid who anchors outside Landing.MoorStuds more than about 250 studs from the chest's spawn and climbs aboard with a chest can neither stow nor drop it on deck. The recovery is to go overboard and Drop. The architect may note this for next_planned.
  - ServerStorage.M4TemplateBackup is planned for removal in the step-8 pre-flight (m4-design-surveys.md:353). It is not code, and no script reads it (getTemplate reads ShipTemplates.Sloop).
  - The Game Master runtime note "dirty=true after no-seed Rejoins" is PlayerData and goes to the money/data reviewer.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. #1 and #2 are independent LOW issues for the scripter's next touch of CourseService and TreasureSpawner.

VERDICT: PASS
