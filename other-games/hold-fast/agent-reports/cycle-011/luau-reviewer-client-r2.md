=== REVIEW REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/luau-reviewer-client-r2.md
Architecture: gamemaster/architecture.md (commit 3d4bb0a: M4 Treasure + U1-U12 + V1-V22; read: V patches, rule 2b, Risk Areas "a kid far from the ship", PLAY-TEST WALKTHROUGH "M2 checks" and "GuideRules check", Part A 4b)
Task: code review round 2 (focused re-review), client and guide scope, after fix round 2 (V): GuideRules rule 2b carrier clause (#1), HudController finder at StowChest (#2), CourseService flow-keyed compass as the lockstep partner.
Scope: FOCUSED — 2 scripts in scope plus 1 lockstep read.
- Read in Studio: every changed hunk with its callers and callees.
  - GuideRules :172-300, :386-560 and the tail :920-935.
  - HudController :360-510, :1570-1745 and :1860-1964 (the tail).
  - CourseService :30-44 and :160-240.
- 9 integration points checked:
  - GuideView's Flow attribute and its active flag;
  - HudController's refreshMarker callers and setOwnShip/onShipRemoved;
  - the ReturnButton rule;
  - refreshCompass;
  - the Carrying guards in HelmService, CannonService, CargoService.onPickup and BoardingService;
  - CargoService's stow checks and death placement.
- Out of scope:
  - TreasureSpawner (cargo reviewer);
  - GuideView, GuideTrail, GuideTrailRules and ShipwrightController, which are byte-identical to mirror 11a (hashes below).
Completeness: every in-scope script read to its last line; the counts match.
- The Studio djb2 of every file equals the mirror 11b manifest:
  - GuideRules 709520287 (935 lines);
  - HudController 550033347 (1964);
  - CourseService 1260204828 (357);
  - GuideView 181630877, GuideTrail 2405616272, GuideTrailRules 590110417, ShipwrightController 1523520435, Balance 4243922259 and Content 3963883704. These are also the 11a values, so nothing else moved.
- Mirror 11a plus my round-1 replacement blocks, applied by plain find (one match each), reproduces mirror 11b byte for byte. That holds for both GuideRules and HudController. So both files are byte-identical outside the hunks.
Play session: none (get_studio_state: Edit only).
- Everything I ran was read-only in Edit: hashing, and loadstring runs of the live Sources in private environments.
- I created, cloned, required, parented or changed no instance. loadstring stands in for the unparented clones: it compiles the live Source text, so the Edit VM's require cache never enters.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Mirror 11b (commit 2bc4d22), 36 scripts: remote-audit 0 (6 handlers, 6 callers), exploit-lint 0, content-lint 0, schema-guard 0 (v2 over the v1 baseline), Selene 0, StyLua 0. Nothing to judge.
- script_grep still finds the same 6 FireServer sites. None of them is in a changed hunk.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)
I am content to leave #1 for a later cycle (next_planned). It does not make this verdict NEEDS FIXES.

#1 [LOW]: A carrier off the ship away from the isle is cued Wait, or to a berth Board the server refuses; before V, steps 5-6 used the off-ship rules (the architect's CONCERN 1)
Location: ReplicatedStorage.Shared.GuideRules:405-407 (treasurePromptServes, Stow) and :496-502 (rule 6, off the ship) (mirror: ReplicatedStorage/Shared/GuideRules.luau:405, :496)
Expected: A kid holding a chest who is not beside a ship moored at the isle is guided back aboard as anyone off the ship is: the ladder from the water or from an unmoored ship, and the gangplank and berth Board at a harbor mooring.
Actual:
- On land with `mooredAt ~= "Isle"`, rule 6 returns Wait. Before V, steps 5-6 fell through to resolveOffShip. My carrier sweep of the live and pre-V Sources, for steps 1-2 and 5-6, gives:
  - on land, ship unmoored: Wait (pre-V: World:LadderPort);
  - on land, ship moored in the harbor: Wait (pre-V: World:Gangplank).
- treasurePromptServes counts a BoardPrompt for a carrier whether or not the ship is moored. For a carrier at the harbor berth bollard with the ship not moored there, the cue is Button:ActionButton (pre-V: World:LadderPort). BoardingService refuses that Board (BoardingService.luau:391-397).
- Step 4 has had both answers since U. V extends them to steps 1-3 and 5-6.
Impact: LOW. The kid is never without a cue, and never stuck.
- Wait makes GuideView report the guide inactive (GuideView.luau:1706-1713). hideFinder is false while carrying (HudController:499-500). So the amber ship finder shows over MastFlag: OwnShipMarker has MaxDistance inf and AlwaysOnTop. It names the same ship the pre-V ladder cue named.
- Entering the water turns the cue to World:<nearLadder> on live code. The ladder's ClimbPrompt boards a carrier (BoardingService.luau:429). DropButton stays available.
- Reachable only three ways:
  - by swimming ashore from a ship anchored outside Landing.MoorStuds (AshorePrompt needs a mooring);
  - through a ship sink, despawn or respawn while the kid is ashore;
  - by a swim of about 700 studs home with a chest.
- Nothing the kid does ashore can change MooredAt: the anchor is aboard, M4 has no crew helm, and landingOf needs AnchorDown.
- In the harbor no cue helps anyway. Stow check 9 refuses any stow more than 250 studs from the pickup (CargoService.luau:358-366, :505), so only Drop ends that carry.
Fix: architect → luau-scripter, next_planned. The architect first rewords V1: "never to the ladder from land" becomes "never to the ladder from land while the isle bollard can board you". The architect also decides whether a carrier more than `Cargo.MaxStowFromPickupStuds` from its pickup should be cued to DropButton instead. The luau-scripter then applies the two blocks below by plain find (one match each) and appends the 5 check rows after the V rows of the M2 checks.
- Proven in Edit on the live Sources, with the blocks applied in memory and never written:
  - the architecture's M2 checks return `0 failed` (21 fight rows, 28 treasure rows, the loop check, coach, cannonSide, CannonMath, the inboard route and both validate() lists);
  - the 5 new rows pass (live code fails 4 of them);
  - over a 7,168-shape sweep, the candidate differs from live only for a carrier off the ship away from the isle, or on a BoardPrompt the server refuses;
  - GuideRules still compiles with +110 extra top-level locals;
  - StyLua `--check` (column 100, tabs) and Selene are clean on the patched file.
- GuideView, HudController and CourseService stay unchanged. A carrier's compass is unaffected.
Current code (GuideRules:405-407):
```lua
	elseif flow == FLOW_STOW then
		return prompt == STOW_PROMPT
			or (s.carrying == true and (prompt == BOARD_PROMPT or prompt == CLIMB_PROMPT))
```
Replacement code (complete block, paste as-is):
```lua
	elseif flow == FLOW_STOW then
		-- [review c11 r2 #1] A BoardPrompt serves a carrier only where BoardingService boards one: the
		-- IsleLanding bollard (shown only while moored at the isle) or a berth while moored there.
		return prompt == STOW_PROMPT
			or (
				s.carrying == true
				and (
					prompt == CLIMB_PROMPT
					or (prompt == BOARD_PROMPT and (s.moored or s.mooredAt == LANDING_ISLE))
				)
			)
```
Current code (GuideRules:496-502):
```lua
	if flow == FLOW_STOW and carrying then
		if s.inWater then
			return worldCue(s.nearLadder)
		end
		return if s.mooredAt == LANDING_ISLE then worldCue(TARGET_ISLE_LANDING) else WAIT_CUE
	end
	return resolveOffShip(s)
```
Replacement code (complete block, paste as-is):
```lua
	-- [review c11 r2 #1] A carrier on land beside a ship moored at the isle walks to the IsleLanding
	-- bollard. Anywhere else a carrier is guided back aboard as anyone off the ship is: the ladder
	-- from the water or from an unmoored ship, the gangplank and berth Board at a harbor mooring.
	if flow == FLOW_STOW and carrying and not s.inWater and s.mooredAt == LANDING_ISLE then
		return worldCue(TARGET_ISLE_LANDING)
	end
	return resolveOffShip(s)
```
Check rows (M2 checks, after the V row `{ w({ treasureStep = 5, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HelmPedestal" }, -- empty-handed: unchanged`). With the candidate: 0 failed. On live code, rows 1, 2, 4 and 5 fail (Wait, Wait, Button:ActionButton, Wait):
```lua
	-- [review c11 r2 #1] a carrier off the ship away from the isle is guided back aboard as anyone is
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true }), "World:LadderPort" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor", moored = true }), "World:Gangplank" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor", moored = true, actionPrompt = "BoardPrompt" }), "Button:ActionButton" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, actionPrompt = "BoardPrompt" }), "World:LadderPort" },
	{ w({ treasureStep = 4, carrying = true, aboard = false, anchorDown = true }), "World:LadderPort" },
```

KID SAFETY:
- Paid grants: no purchases in the place (script_grep ProcessReceipt 0, PurchaseFinished 0).
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable, no paid random or trading. Chest tiers are fixed and shown before pickup, and nothing is tradeable.
- Free text between players: none. The only TextBox in the DataModel is Studio's own RobloxPluginGuiService.MaterialPicker search bar.
- Client-supplied amount/reward/position/outcome: none. The 6 FireServer sites send nothing or indices: Cargo_Drop(), Helm_Command(commandIndex), Cannon_Command(commandIndex), Ship_ReturnRequest(), Shipwright_Equip(slotIndex, optionIndex) and Shipwright_Buy(slotIndex, optionIndex). The V changes touch no remote and no server authority.

VERIFIED CORRECT:
- Byte-for-byte application:
  - GuideRules:457-472 is my round-1 replacement block exactly: the U1 comment, the 3-line review comment, and `if carrying then flow = FLOW_STOW elseif flow == FLOW_STOW and noChest then flow = FLOW_CHEST end`, then the unchanged Chest→Isle remap. It sits where I specified, above treasurePromptServes (:473).
  - HudController has three hunks, each as I specified:
    - `StowChestStepId = "StowChest"` sits at :386, right after FindChestStepId.
    - hideFinder is at :489-502.
    - `refreshMarker() -- [review c11 #2] …` sits at :1627, after refilterAll in the CargoCount branch.
  - refreshMarker is declared at :1581, above onOwnShipAttribute (:1601), so it is in scope. `_cargo`/hideFinder (:432-502), `_guideActive` (:163) and ownShipMarker (:108) are all declared above it.
  - Both the old+blocks=new check and the Studio hashes prove the rest of both files is unchanged.
- Proof on the live Sources (loadstring in private environments, with the live Balance and Content):
  - The architecture's M2 checks, verbatim apart from the require lines, return `0 failed`. That covers 21 fight rows, 28 treasure rows (20 U3 + 8 V), the treasure loop, coach, cannonSide, CannonMath (range, aimAt, muzzleCFrame), the cannon stand point, the inboard route, and both validate() lists.
  - The M1 GuideRules check returns `0 failed`.
  - GuideRules.validate() is empty (0), and so is GuideTrailRules.validate().
  - The pre-V Source (the live one with the carrier clause removed in memory) fails exactly rows 21, 22, 23, 24, 26 and 27 (the helm and ladder cues). Rows 25 and 28 pass both before and after. That matches the scripter's pre-edit proof.
- Local budgets (compile only, N extra top-level locals after line 1):
  - GuideRules +110 compiles and +111 fails at :813 (peak 90);
  - HudController +34 compiles and +35 fails at :1928 (peak 166);
  - GuideView +9 compiles and +10 fails at :1838 (peak 191, byte-unchanged).
- The carrier clause over every snapshot shape a carrier can reach (steps 1-6 × aboard, land, water × moored at the isle, in the harbor or not moored × cargo 0 and 1 × with and without the location's prompt; live compared with pre-V):
  - Aboard: World:HoldHatch, or Button:ActionButton on StowPrompt, at every step and mooring. Pre-V at steps 1-3 and 5-6 this was World:HelmPedestal, a helm that refuses a carrier.
  - On land, moored at the isle: World:IsleLanding, or Button:ActionButton on the bollard's BoardPrompt. Pre-V: World:LadderPort (steps 1-2 and 5-6) or Wait (step 3).
  - On land, not moored at the isle: Wait, or Button:ActionButton on a BoardPrompt (issue #1).
  - In the water: World:LadderPort, or Button:ActionButton on ClimbPrompt. Only step 3's ClimbPrompt changed: pre-V it gave the ladder.
  - Step 3 while carrying is transient: TutorialService's HasChest is `Carrying or cargo >= 1` (TutorialService.luau, grep line 214), so the next tick moves it to 4. V answers it as Stow at once, which is correct.
- Rules 1 and 2 still come first for a carrier. hasShip false, hasCharacter false and sinking each give Wait. TreasureStep 0, 7, 3.5 and TreasureComplete each give Off. The fight chain (FightComplete false) gives the same cue before and after.
- At the helm, a carrier is impossible:
  - HelmService.luau:279-283 refuses the helm to a carrier;
  - CargoService.luau:597-599 (onPickup) refuses a seated player;
  - CannonService.luau:156 refuses a carrier at a cannon.
  - The only live-vs-pre-V differences at the helm are these impossible shapes, and even there the live cue (LeaveHelm with the anchor down) is the right direction.
- Nothing changes for anyone not carrying: over 32,256 shapes (steps 1-7 × 4 locations × 3 moorings × cargo 0/1/3 × anchor × returnShown × raising × 8 prompts × carrying), live equals pre-V for every shape with no chest in hand, and for every step-4 shape.
- GuideFlow and the panel still show the step's own Guide. applyCue writes Flow from `_treasure.flowOf()`, the TreasureSteps row's Guide (GuideView.luau:1686-1689, byte-unchanged). refreshTreasureRow is untouched.
- CourseService lockstep:
  - Its sets (:40-42) and treasureTarget (:179-203) key on `Content.TreasureSteps[step].Guide`. Content's rows are Isle, Anchor, Chest (FindChest = 3), Stow (StowChest = 4), Home, Bank, so today's output is unchanged.
  - lostIsle (:189-192: Chest/Stow flow, not Carrying, cargo < 1, MooredAt ~= "Isle") is exactly the condition under which rule 2b turns Chest or Stow into Isle. A carrier is excluded on both sides.
  - A step with no row (0, 7 or fractional) gives flow "" there and Off in GuideRules.
- One-cue rule at steps 2, 5 and 6 for a carrier:
  - The CompassBar shows only aboard your own ship (refreshCompass :939-940). So aboard, the carrier sees the step's bearing (Isle at 2; Home at 5, and at 6 until moored in the harbor) as a HUD instrument, while the single guide cue is World:HoldHatch, and the finder is hidden aboard.
  - Off the ship there is no compass, and exactly one of the guide cue or the finder shows. This is the pairing round 1 accepted for an empty-handed step 5 (compass Home, cue World:HelmPedestal).
- hideFinder (V #2) paths:
  - Aboard: the finder is already hidden by `not isAboardOwnShip()` (:1590).
  - In the harbor: it needs MooredAt "Isle", so it never hides there.
  - Holding a chest: `not _cargo.carrying()`, so it never hides.
  - With a chest on the rack: the StowChest term needs CargoCount < 1, so it does not hide.
  - After a character reset ashore at step 4: the chest lies where the kid died (placeOnDeath floats it on the ground), CargoCount stays 0, and the finder hides while the kid is at HarborSpawn. The ReturnButton still shows and boards them (:1785-1787). This is the architect's accepted LOW "a kid far from the ship", already in the Risk Areas with its next_planned fix. It widens only from step 3 to step 4, so I do not re-file it.
  - After a ship respawn: the new ship's MooredAt is not "Isle", so the finder shows.
  - The step ids resolve to FindChest 3 and StowChest 4 in the live Content.
- The CargoCount-edge refreshMarker cannot run before the ship or the marker exists:
  - The branch is reached only through the ship's AttributeChanged connection. setOwnShip makes that connection after `_ownShip = ship` (:1644-1646), and disconnects it on the next setOwnShip or on onShipRemoved → setOwnShip(nil) (:1640-1643, :1682-1683).
  - refreshMarker reads `_ownShip`, not the event's ship, and guards a nil ship or a missing MastFlag (Adornee nil, Enabled false). A late MastFlag is refreshed by the WaitForChild task (:1647-1652).
  - The join order is unchanged: wiring runs from :1906, refreshMarker() at :1937, and the guide is started with task.defer at :1963.
  - The cost is one FindFirstChild and a few attribute reads per CargoCount change, not per frame.
- Security, data and memory: no remote, handler, DataStore call, connection or player-keyed table was added. The 6 FireServer sites are unchanged.
- Conventions: `--!strict` is line 1 of both files. The new constant is a row in the frozen CARGO table. The mirror-gate's Selene and StyLua are clean.
- Not confirmed (static read). Checks for the Game Master (my round-1 checks that still apply, plus one new one):
  - (a) #1 of round 1 in play: Part A step 8b (V21).
    - Ashore on the isle at tStep=5 carrying: Client `ShipHud.GuideLayer:GetAttribute("GuideCue")` reads "World:IsleLanding".
    - After the bollard's "⚓ Board", at BoardPoint: it reads "World:HoldHatch".
    - Either miss is a MEDIUM for the luau-scripter.
  - (b) Panel order:
    - In the Fight recorder log, call 3 shows `counter:5/5`, then `counter:1/6` about 3 s later.
    - After Part A's bank it shows `counter:6/6`, and TutorialPanel.Visible is false about 3 s later.
    - A DevHooks Rejoin whose Loading→Ready lands in one client frame might log `counter:5/5`. That is drill-only; report it as LOW if seen.
  - (c) Count-up: sample `ShipHud.DoubloonLabel.Text` every 0.2 s after the bank. It shows intermediate values and reaches "🪙 V" within about 1.2 s. The reduced-motion jump stays untested through the MCP.
  - (d) Buy flow:
    - Tap `Panel.Options.Mint`: SelectedRing is visible and BuyButton reads "Buy 🪙 50", Interactable.
    - Tap BuyButton: PendingRing shows, then BuyButton hides and Mint.Check shows within 1.5 s.
    - With 20 🪙, Midnight reads "Find 130 more 🪙", not Interactable.
  - (e) No Luau type-checker ran: there is no Script Analysis through the MCP and no luau-analyze on this machine. Selene's undefined-name lint is clean.
  - (f) New, optional (about 4 rounds, not an abort): the finder at StowChest. In Part A after step 6 (tStep=4, carrying, moored at the isle):
    1. Click `ShipHud.DropButton`. Within 1 s, Client `PlayerGui.OwnShipMarker.Enabled` is false and GuideCue is "Wait". Before V #2 the marker was true.
    2. Take the chest back with its PickupPrompt: yours, floating holder, pickupPos kept. Continue with step 7.

WAITING ON AIDEN:
- None

FIX ORDER: n/a for this round. #1 (LOW) goes to next_planned together with the architect's LOW "a kid far from the ship". The V1 rewording comes first, then the two GuideRules blocks and the 5 check rows in one scripter pass.

VERDICT: PASS
