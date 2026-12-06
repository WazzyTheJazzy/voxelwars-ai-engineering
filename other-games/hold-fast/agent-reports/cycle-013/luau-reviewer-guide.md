=== REVIEW REPORT ===
Cycle: 13
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-013/luau-reviewer-guide.md
Architecture: gamemaster/architecture.md
Task: Cycle 13 "Post-Charts LOW batch" (TYPE C), guide logic only: Balance (+Guide.IsleNearStuds), GuideRules (#36's two blocks, R1 in rule 6, REQUIRED_GUIDE_KEYS, the V1 comment, the Snapshot field) and GuideView (one nearIsle statement in buildSnapshot's treasure branch), mirror 13a.
Scope: FOCUSED — 3 scripts. GuideRules was read in full (955 lines). Balance and GuideView were read over the changed ranges, their context, headers, callers, callees and tails (about 870 lines). 10 integration points checked. Out of scope: ShipwrightController, ShipVisuals, ChartService and ChartController (the parallel reviewer), and the world-builder's #41 ChestLabel.
Completeness: every in-scope script read to its last line, counts matched. GuideRules 955/955; Balance 648/648 (1-30, 218-320, 560-648); GuideView 1944/1944 (1-120, 448-460, 630-660, 866-960, 1100-1245, 1660-1690, 1730-1944). The unread middles of Balance and GuideView are byte-identical to 720c09b: `git diff 720c09b 68f58a8` shows only the +4-line hunk in each, and the Studio Source length and hash equal the mirror for all three scripts.
Play session: none (get_studio_state: Edit only). Everything below is Edit reads or in-memory loadstring runs. No instance was created and no property was written.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-prereview.json at 2026-09-29T17:59:16Z: 38 files, 0 findings, blocking 0. schema-guard is clean against v2 36631f4f719c5d56. `git diff --name-only 720c09b 68f58a8 -- gamemaster/src-mirror` lists only the 7 planned scripts plus the manifest, so PlayerSchema is byte-identical.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: While the ship is moored at the isle, the carrier rule counts every BoardPrompt as the isle bollard's, and sends a carrier far from the isle to that bollard
Location: ReplicatedStorage.Shared.GuideRules:408-419 (treasurePromptServes, Stow) and :515-521 (rule 6, carrier block)   (mirror: ReplicatedStorage/Shared/GuideRules.luau:408, :515)
Expected: The new comment at :409-411 (Script Modifications "Cycle 13", CHANGE 4) says "A BoardPrompt serves a carrier only where BoardingService boards one".
Actual: The snapshot carries only the prompt's Name (GuideView `Deps.getActionPromptName`), so the clause `s.mooredAt == LANDING_ISLE` also serves your own berth's BoardPrompt:
- That prompt is `Workspace.Map.HarborCove.Berth<N>.Bollard.BoardPrompt`. Its only filter attribute is OwnerOnly=true, and HudController shows it at your berth whatever the mooring (HudController:1426-1434).
- BoardingService.onBoardPrompt refuses it (:398-404): the hull is not within MooredMaxDistance 30 of the berth pivot, and landingOf is "Isle", not "Harbor".
- Off that prompt, rule 6 sends a carrier anywhere on land to World:IsleLanding while the ship is moored at the isle. From the harbor that bollard is more than 800 studs away.
Impact: LOW. The shape needs a carrier on land more than 400 studs from Landing.IsleMoorPoint while the ship is moored at the isle. Only a swim of about 900 studs with a chest gets there:
- the ReturnButton is hidden while carrying (HudController:1809-1811);
- a reset ends the carry (CargoService placeOnDeath, :513-516).
The kid then sees a pointer on a button that does nothing, or a far bollard marker. DropButton ends the carry, and in the water the cue is already their ship's ladder.
This is not a regression. The pre-cycle-13 code served every BoardPrompt for a carrier and cued IsleLanding on any land (proven on the rebuilt 720c09b Source; see VERIFIED CORRECT). It is not exploitable: every server handler refuses on its own. It belongs to the same "long swim with a chest" class as the accepted #36 residual.
Fix: luau-scripter — do not reopen this cycle. At the next GuideRules touch (fold it into the next_planned "#36 residual" guide item), gate the isle case on `s.nearIsle ~= false` in both blocks (plain find, one match each). The architect then appends treasure rows 40-42 below to the M2 checks, after R1f. No berth bollard is within 400 studs of IsleMoorPoint: berths sit at (±10, 102..192), about 820 away. The IsleLanding bollard sits at (-382.5, -676), 46 away. So nearIsle separates the two prompts exactly.
Current code (GuideRules:408-419):
```lua
	elseif flow == FLOW_STOW then
		-- [review c11 r2 #1, cycle 13 bug #36] A BoardPrompt serves a carrier only where
		-- BoardingService boards one: a berth while moored there, or the IsleLanding bollard
		-- (shown only while moored at the isle).
		return prompt == STOW_PROMPT
			or (
				s.carrying == true
				and (
					prompt == CLIMB_PROMPT
					or (prompt == BOARD_PROMPT and (s.moored or s.mooredAt == LANDING_ISLE))
				)
			)
```
Replacement code (complete block, paste as-is):
```lua
	elseif flow == FLOW_STOW then
		-- [review c11 r2 #1, cycle 13 bug #36] A BoardPrompt serves a carrier only where
		-- BoardingService boards one: a berth while moored there, or the IsleLanding bollard
		-- (shown only while moored at the isle). No berth is near the isle, so far from it
		-- (nearIsle false) a mooring at the isle serves no BoardPrompt (cycle 13 review #1).
		return prompt == STOW_PROMPT
			or (
				s.carrying == true
				and (
					prompt == CLIMB_PROMPT
					or (
						prompt == BOARD_PROMPT
						and (s.moored or (s.mooredAt == LANDING_ISLE and s.nearIsle ~= false))
					)
				)
			)
```
Current code (GuideRules:515-521):
```lua
	-- [review c11 r2 #1, cycle 13 bug #36] A carrier on land beside a ship moored at the isle
	-- walks to the IsleLanding bollard. Anywhere else a carrier is guided back aboard as anyone
	-- off the ship is: the ladder from the water or beside an unmoored ship, the gangplank and a
	-- berth's Board at a harbor mooring.
	if flow == FLOW_STOW and carrying and not s.inWater and s.mooredAt == LANDING_ISLE then
		return worldCue(TARGET_ISLE_LANDING)
	end
```
Replacement code (complete block, paste as-is):
```lua
	-- [review c11 r2 #1, cycle 13 bug #36] A carrier on land beside a ship moored at the isle
	-- walks to the IsleLanding bollard; far from the isle (nearIsle false) it does not (cycle 13
	-- review #1). Anywhere else a carrier is guided back aboard as anyone off the ship is: the
	-- ladder from the water or away from a harbor mooring, the gangplank and a berth's Board at a
	-- harbor mooring.
	if
		flow == FLOW_STOW
		and carrying
		and not s.inWater
		and s.mooredAt == LANDING_ISLE
		and s.nearIsle ~= false
	then
		return worldCue(TARGET_ISLE_LANDING)
	end
```
M2 check rows 40-42 (architect, after the R1f row):
```lua
	-- [cycle 13 review #1] far from the isle a carrier is never cued to a refused berth Board or the far bollard (treasure rows 40-42)
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", actionPrompt = "BoardPrompt", nearIsle = false }), "World:LadderPort" }, -- your berth's Board, refused while moored at the isle
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", nearIsle = false }), "World:LadderPort" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", actionPrompt = "BoardPrompt", nearIsle = true }), "Button:ActionButton" }, -- the isle bollard still serves
```
Proven read-only in Edit. The candidate was built in memory from the live lines (35,569 bytes; the same text was formatted in scratch with the vendored StyLua 2.5.2 and gamemaster/stylua.toml, and `--check` is clean). Results:
- The 39 treasure rows plus rows 40-42: live fails 40 and 41 (Button:ActionButton and World:IsleLanding); the candidate gives 0 failed, and validate() is empty.
- A sweep of 64,512 treasure shapes, live against candidate:
  - they differ only for a carrier with nearIsle false and MooredAt "Isle" (432 shapes);
  - plus 240 shapes with moored=true and MooredAt "Isle", which cannot occur (moored needs the hull within 30 of a harbor berth pivot).
- No new local is declared.

KID SAFETY:
- Paid grants: no purchases in the place (script_grep: ProcessReceipt 0 hits, PurchaseFinished 0 hits).
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. There are no paid random items and no trading: chests are free world pickups and nothing is tradeable (script_grep PolicyService 0 hits).
- Free text between players: none. The only TextBox in the DataModel is Studio's own `RobloxPluginGuiService.MaterialPicker…SearchBar` (search_game_tree, TextBox, depth 10).
- Client-supplied amount/reward/position/outcome: none. The 6 FireServer sites send nothing or an index:
  - HudController: Cargo_Drop(), Helm_Command(commandIndex), Cannon_Command(commandIndex), Ship_ReturnRequest();
  - ShipwrightController: Shipwright_Equip(slotIndex, optionIndex), Shipwright_Buy(slotIndex, optionIndex).
  - The guide change is client presentation only. GuideRules is pure, and GuideView fires no remote and writes no server-visible property.

VERIFIED CORRECT:
- Security:
  - No remote, handler, rate limit or server check was added or changed.
  - The #36 carrier rule was compared with BoardingService's real board rules:
    - Berth: onBoardPrompt :370-406 has RateLimiter, a BerthIndex match, inReach, then the hull within MooredMaxDistance 30 of berthPivot or landingOf "Harbor", then boardTo with allowCarry. GuideView's `s.moored` (updatePlaceFields :952-955) is the same test: the hull within MooredMaxDistance of shipPivotFor(own BerthIndex), or MooredAt "Harbor". MooredAt comes from BoardingService's landingOf, which is its only writer (:335-357).
    - Isle bollard: onLandingBoardPrompt :451-471 has RateLimiter, inReach, then LandingId == landingOf(ship), then boardTo with allowCarry. The prompt carries WhenMooredAt=Isle (inspected in Edit), and HudController promptAllows (:554-557) shows it only while MooredAt == "Isle". The guide serves it on `s.mooredAt == "Isle"`.
    - Ladder: onClimbPrompt :409-447 boards a carrier (allowCarry, :443-446), and the guide serves ClimbPrompt to a carrier at any time.
    - The only mismatch is issue #1, which is pre-existing.
  - The blocks match the cycle-11 r2 proposal (gamemaster/reports/cycle-011/luau-reviewer-client-r2.md #1) token for token. Only the comments differ: the cycle-13 tag, and the berth and bollard named in the other order.
- R1 (GuideRules:505-514):
  - The test is `s.nearIsle == false`, so a nil nearIsle stays near.
  - Order: the branch sits after treasurePromptServes (:486), the helm (:489) and aboard (:492), and first inside the off-ship Chest branch, before the ladder and Wait (:513).
  - It never fires for a carrier: carrying remaps the flow to Stow (:478-479). In the sweep, 0 R1 differences involve a carrier.
  - It never fires on the isle: the TreasureIsle part corner farthest from IsleMoorPoint is 201.0 studs (IsleTier1B), inside IsleNearStuds 400. HarborSpawn (0, 4.5, 232) is 942.0 away. Both were measured in Edit and match the Balance comment (:299-302).
- Proofs, all read-only in Edit. Modules were loaded with loadstring in private environments, with Balance and Content taken from their live Sources, which avoids the cycle-4 require cache. No Shared:Clone() instance was created.
  - The pre-cycle-13 GuideRules was rebuilt from the live lines by reversing the five hunks. It is 34,114 bytes with a hash equal to `git show 720c09b:…/GuideRules.luau`, so the diff is exactly the five planned edits.
  - The M2 checks (architecture 10668-10797, verbatim apart from the require lines, 39 treasure rows):
    - new code: `0 failed`;
    - old code: exactly `treasure 29, 30, 32, 33, 34, 35, 38` fail, so all 28 pre-existing treasure rows are unchanged.
  - The fight rows, the loop check, coach, cannonSide, CannonMath, the stand point, the inboard route and both validate() lists pass on both.
  - The M1 GuideRules check (architecture 7515-7575) returns `0 failed` on old and new.
  - validate() is empty. With an in-memory Balance whose one `IsleNearStuds = 400,` line is removed, validate() names `Balance.Guide.IsleNearStuds is missing`.
  - The live Balance.Guide.IsleNearStuds reads 400, and the table is frozen.
  - Treasure differential sweep, old against new, 258,048 shapes (steps 1-7 × carrying × cargo × aboard, helm, land or water × MooredAt "", Isle or Harbor × moored × landingInRange × anchor × returnShown × nearIsle nil, true or false × 8 prompts × gangplank):
    - 232,320 are the same.
    - 960 are R1: not carrying, off the ship, returnShown, nearIsle false. The new cue is Button:ReturnButton; the old one was Wait on land or World:LadderPort in the water.
    - 3,456 are #36a: a carrier with a BoardPrompt, not moored and not MooredAt Isle. Button:ActionButton becomes World:HoldHatch aboard, or World:LadderPort off the ship. The helm shapes in this class cannot occur.
    - 5,760 are #36b: a carrier on land, not MooredAt Isle. Wait becomes World:LadderPort, World:Gangplank or World:BoardPoint.
    - 15,552 are a carrier with returnShown=true, which cannot occur: HudController hides ReturnButton while Carrying (:1809-1811).
    - 0 other.
  - Tutorial and fight sweep: 46,080 shapes, with nearIsle and carrying varied, and 0 differ. M1-M3 guide behaviour is untouched. Charts has no guide chain: the treasure chain is Off once TreasureComplete.
- GuideView (:1233-1236):
  - It is exactly one statement plus its 2-line comment, inside `elseif s.treasure then` after `_treasure.update(s, ship)`.
  - `root` is non-nil there: the guard at :1218-1222 returns first. flatDistance (:453), Balance (:108) and Landing.IsleMoorPoint (Balance:594) are all top-level and non-nil.
  - It never throws per frame. buildSnapshot runs only from rebuild (:1753), which runs only inside `pcall(rebuild)` in GuideView.refresh (:1764-1775). refresh runs on the RefreshHz 5 tick (:1666-1673) and on attribute edges; the render step never builds a snapshot. The statement costs one sqrt per tick and allocates nothing.
  - A stale nearIsle outside treasure mode is unreachable by rule 6:
    - rule 6 needs a valid integer TreasureStep, not TreasureComplete, TreasureEnabled and FightComplete, which is exactly when `s.treasure` is set (:1162-1165, `_treasure.running` :890-896);
    - the early returns at :1175 and :1221 leave hasShip or hasCharacter false (Wait at rule 2) or give Off.
  - `_snapshot` is typed GuideRules.Snapshot (:327), so the field is declared.
- Memory and lifecycle: no connection, table, task or top-level local was added. nearIsle is one field on the existing persistent snapshot.
  - GuideView +9 compiles; +10 fails with "Out of local registers … exceeded limit 200". That is 191/200, unchanged.
  - GuideRules +110 compiles and +111 fails, so its peak is 90, unchanged.
  - Both are compile-only loadstring probes.
- Cross-system:
  - `IsleNearStuds` appears at Balance:302 (after TreasureEnabled, before Trail), GuideRules:226 (REQUIRED_GUIDE_KEYS) and GuideView:1236.
  - `nearIsle` appears only in the GuideRules Snapshot (:66), GuideRules R1 (:510) and GuideView (:1235). script_grep is case-insensitive, so it also shows TutorialService's unrelated NearIsle check.
  - RETURN_BUTTON (:93), buttonCue (:246) and resolveOffShip (:281) are declared above their use.
  - HudController, GuideTrail, GuideTrailRules and BoardingService are byte-identical to 720c09b.
- Conventions:
  - `--!strict` is line 1 of all three scripts.
  - The new tunable lives in Balance.Guide, and there are no magic numbers.
  - The V1 comment (:474-475) and every block match Script Modifications "Cycle 13" word for word.
  - StyLua `--check` is clean on the live GuideRules, and the gate's F1 and Selene are clean.
  - The reworded V1 line :474 measures 102 columns at tab width 4. StyLua does not wrap comments and does not gate them, so this is not an issue.
- Accepted #36 residual (Risk Areas, "a carrier whose ship is out of stow range"). I agree with accepting it this cycle.
  - It needs the ship more than 250 studs from the chest's first pickup (CargoService withinStowRange :356-367). A ship moored at the isle is within 240 of every spawn, so the case needs a ship that never moored there or was lost while its owner was ashore.
  - Before cycle 13 the same kid got Wait, with the amber finder over the same ship, so the new ladder or gangplank cue sends them to the same place.
  - DropButton ends the carry, and the kid is never stuck.
  - The next_planned fix (a DropButton row, `stowReachable`, and a Ui_Notify on a check-9 refusal) is the right one. Issue #1 is the same class and can ride with it.
- Not confirmed (static and in-memory only; these are for the Game Master's session S and L7):
  - (a) L7a-c: after a reset ashore at TreasureStep 3 or 4, at HarborSpawn, the Client reads `ShipHud.GuideLayer:GetAttribute("GuideCue") == "Button:ReturnButton"`, and the pointer sits on ReturnButton. After the rescue, aboard, it reads "World:HoldHatch".
  - (b) On the isle with ReturnButton shown, it reads "Wait" and the beacons lead.
  - (c) L7d: the real isle path to "World:IsleLanding" for a carrier ashore beside the moored ship.
  - A miss on (a) with RenderStepped > 0 is a MEDIUM for the luau-scripter. GuideLayer has no nearIsle debug attribute, so GuideCue is the evidence.
  - Doc note for the architect: at run time nothing calls GuideRules.validate(). A missing Guide key would make treasure-mode rebuilds fail inside refresh's pcall, with one warning, rather than "switch Off". This is the same for every Guide key, and the key is present in a deep-frozen Balance, so there is no action this cycle.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. Issue #1 is LOW, for the next GuideRules touch, together with the next_planned #36-residual item.

VERDICT: PASS
