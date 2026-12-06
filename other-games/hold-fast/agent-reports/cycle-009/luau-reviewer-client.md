=== REVIEW REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/luau-reviewer-client.md
Architecture: gamemaster/architecture.md (M2 Fight revision)
Task: review round 1 of cycle 9 (M2 Fight), client scope.
Scope: MEDIUM — 7 scripts (7,495 lines): HudController read in full (1,402 lines); GuideView, GuideTrail, GuideRules, GuideTrailRules, ShipVisuals and DeckFollow read as their full diff against 776faa9 plus every changed function, its callers and the M1 code it hooks into; the CannonPanel and HullGauge trees and the template prompts inspected read-only. 18 integration points checked. Out of scope: the server services (a separate report covers them; read here only where the client depends on them) and UIAnimations (unchanged, djb2 3772548571).
Completeness: GAP: the unchanged M1 lines of GuideView (1,784), GuideTrail (1,670), GuideRules (773), GuideTrailRules (958), ShipVisuals (609) and DeckFollow (299) were read only where an M2 hunk touches them. They are byte-identical to 776faa9, which was reviewed and staged as v59. Every M2 hunk was read in full. Studio djb2 equals the mirror for all 26 scripts (I recomputed it in Edit).
Play session: none (get_studio_state: Edit; I read Edit only and started no session)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- No gate finding to judge (remote-audit 0, handlers 3 and callers 3; exploit-lint 0; content-lint 0; schema-guard skipped; selene 0; stylua 0).

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 3, LOW 0)

#1 [MEDIUM]: A held aim button keeps aiming after the release when the thumb or cursor slides off the button
Location: StarterGui.ShipHud.HudController:824-858, wireCannonButtons   (mirror: StarterGui/ShipHud/HudController.client.luau:831-848)
Expected: Aim repeats only while the button is held, and stops on release (UI Brief "Aim repeats every Ui.AimRepeatSeconds while held"; HudController M2 spec).
Actual: The repeat stops only in the button's own `InputEnded` (840-848). A GuiObject's InputEnded for MouseButton1 or Touch does not fire when the release lands outside the button. UIAnimations works around the same engine behaviour with `MouseLeave` (UIAnimations.client.luau:47-50). The repeat thread (startAimRepeat, 640-658) then keeps firing `Cannon_Command` every 0.15 s until another aim press, a leave, or a lost seat.
Impact: On a phone, a thumb that slides off AimLeft/AimRight/AimUp/AimDown before lifting swings the barrel to its limit (24° yaw, 12°/-5° pitch) and keeps it there. Pressing FIRE then misses, and the guide's aim coach cues a fight against the runaway aim. The remote keeps firing at about 6.7 Hz until the player finds out that tapping another aim button stops it. There is no exploit, because the server clamps and rate-limits.
Fix: luau-scripter — replace wireCannonButtons with the block below. It watches the pressing InputObject itself (the engine's draggable-GUI pattern: `input.Changed` until UserInputState is End) and keeps the button's InputEnded as a second stop.
Current code:
```lua
-- The cannon buttons: aim buttons fire on press and repeat while held (mouse or touch), FIRE and
-- LeaveCannon once per press. Found by name under CannonPanel.
local function wireCannonButtons(panel: Instance)
	for commandIndex, row in Content.CannonCommands do
		local button = panel:FindFirstChild(row.Button, true)
		if button and button:IsA("GuiButton") then
			if isAimCommand(commandIndex) then
				button.InputBegan:Connect(function(input: InputObject)
					local kind = input.UserInputType
					if
						kind == Enum.UserInputType.MouseButton1
						or kind == Enum.UserInputType.Touch
					then
						startAimRepeat(commandIndex)
					end
				end)
				button.InputEnded:Connect(function(input: InputObject)
					local kind = input.UserInputType
					if
						kind == Enum.UserInputType.MouseButton1
						or kind == Enum.UserInputType.Touch
					then
						stopAimRepeat(commandIndex)
					end
				end)
			else
				button.Activated:Connect(function()
					fireCannonCommand(commandIndex)
				end)
			end
		else
			warn("ShipHud: CannonPanel has no button named " .. row.Button)
		end
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- The cannon buttons: aim buttons fire on press and repeat while held (mouse or touch), FIRE and
-- LeaveCannon once per press. Found by name under CannonPanel. A hold ends when its own input
-- ends, wherever the release lands: a thumb or cursor that slides off the button before it lets
-- go never reaches the button's InputEnded, so the pressing InputObject itself is watched.
local function wireCannonButtons(panel: Instance)
	for commandIndex, row in Content.CannonCommands do
		local button = panel:FindFirstChild(row.Button, true)
		if button and button:IsA("GuiButton") then
			if isAimCommand(commandIndex) then
				button.InputBegan:Connect(function(input: InputObject)
					local kind = input.UserInputType
					if
						kind ~= Enum.UserInputType.MouseButton1
						and kind ~= Enum.UserInputType.Touch
					then
						return
					end
					local function ended(): boolean
						local state = input.UserInputState
						return state == Enum.UserInputState.End
							or state == Enum.UserInputState.Cancel
					end
					startAimRepeat(commandIndex)
					if ended() then
						stopAimRepeat(commandIndex) -- a tap already over when this handler ran
						return
					end
					local watch: RBXScriptConnection? = nil
					watch = input.Changed:Connect(function()
						if ended() then
							stopAimRepeat(commandIndex)
							local connection = watch
							if connection then
								connection:Disconnect()
							end
						end
					end)
				end)
				button.InputEnded:Connect(function(input: InputObject)
					local kind = input.UserInputType
					if
						kind == Enum.UserInputType.MouseButton1
						or kind == Enum.UserInputType.Touch
					then
						stopAimRepeat(commandIndex)
					end
				end)
			else
				button.Activated:Connect(function()
					fireCannonCommand(commandIndex)
				end)
			end
		else
			warn("ShipHud: CannonPanel has no button named " .. row.Button)
		end
	end
end
```
Verification: in play, `user_mouse_input` presses down on CannonPanel.AimRow.AimLeftButton, moves 200 px off it, then releases. Read the seated cannon's AimYawDeg (Server) 1 s later and again 2 s later. They must match. Before this fix they climb to 24.

#2 [MEDIUM]: Your own ship's prompts stay offered while it is Sinking, and the server refuses every one of them
Location: StarterGui.ShipHud.HudController:932-959 (promptAllowed) and 1148-1150 (onOwnShipAttribute)   (mirror: StarterGui/ShipHud/HudController.client.luau:935, 1148)
Expected: The task's hunt rule is that the prompt filters never show a prompt the server refuses. On a Sinking ship the server refuses HelmPrompt (HelmService.luau:259), ClimbPrompt and BoardPrompt (BoardingService.luau:301, 337), CannonPrompt (CannonService.luau:146), and RepairPrompt and BailPrompt (HullService.luau:233).
Actual: promptAllowed has no Sinking test, and the Sinking edge only refreshes the finder (1148-1150).
- The settling hull is in SinkingShips, so the character drops through the deck into the water beside it.
- For the whole Sink.Seconds (8 s), the ActionButton mirrors the nearest of "Take helm" (reach 10), "Climb aboard" (8), "Man cannon" (8) or "Bail water" (10). The engine prompt shows the same prompt.
- Pressing it does nothing. The guide meanwhile says Wait (fight rule 1: sinking), and ReturnButton is correctly hidden.
Impact: After a sink (any duel after FightComplete), a swimmer gets a big action button that silently does nothing for 8 s. That is the "server refuses a prompt the client shows" dead end this filter exists to prevent.
Fix: luau-scripter — replace promptAllowed and the Sinking branch of onOwnShipAttribute with the blocks below. Only prompts the filter hid are ever re-enabled (applyFilter, unchanged). A sunk ship is destroyed and respawned as a new Model, so nothing needs re-enabling. refilterAll gains one more edge-only trigger, still never per tick.
- Game Master: fold this into the architecture's HudController "Prompt filter attributes" bullet: a flagged prompt also hides while the ship it serves (for a berth prompt, your ship) is Sinking, and refilterAll also runs on your ship's Sinking edge.
Current code (block A):
```lua
-- Unflagged prompts always show. A flagged berth prompt shows only at your ship's berth; a flagged
-- ship prompt only on your ship (or your crew's ship, [M5] CrewShipId). [M2] Any prompt must also
-- pass its filter conditions.
local function promptAllowed(prompt: ProximityPrompt): boolean
	if not conditionsAllow(prompt) then
		return false
	end
	if prompt:GetAttribute(OWNER_ONLY_ATTRIBUTE) ~= true then
		return true
	end
	local holder = prompt.Parent
	if holder and holder:IsA("BasePart") and CollectionService:HasTag(holder, BERTH_TAG) then
		local ownShip = _ownShip
		local berthIndex = holder:GetAttribute("BerthIndex")
		return ownShip ~= nil
			and typeof(berthIndex) == "number"
			and ownShip:GetAttribute("BerthIndex") == berthIndex
	end
	local holderShip = VoxelParts.shipOf(holder)
	if holderShip == nil then
		return true -- flagged, but neither a ship nor a berth prompt: nothing to filter
	end
	local shipId = holderShip:GetAttribute("ShipId")
	if typeof(shipId) ~= "string" then
		return false
	end
	return shipId == ownShipId or shipId == localPlayer:GetAttribute("CrewShipId")
end
```
Replacement code (block A, complete function, paste as-is):
```lua
-- Unflagged prompts always show. A flagged berth prompt shows only at your ship's berth; a flagged
-- ship prompt only on your ship (or your crew's ship, [M5] CrewShipId). [M2] Any prompt must also
-- pass its filter conditions, and no flagged prompt shows while the ship it serves is Sinking: the
-- server refuses every one of them then (Helm, Climb, Board, Cannon, Repair and Bail).
local function promptAllowed(prompt: ProximityPrompt): boolean
	if not conditionsAllow(prompt) then
		return false
	end
	if prompt:GetAttribute(OWNER_ONLY_ATTRIBUTE) ~= true then
		return true
	end
	local holder = prompt.Parent
	if holder and holder:IsA("BasePart") and CollectionService:HasTag(holder, BERTH_TAG) then
		local ownShip = _ownShip
		local berthIndex = holder:GetAttribute("BerthIndex")
		return ownShip ~= nil
			and ownShip:GetAttribute("Sinking") ~= true
			and typeof(berthIndex) == "number"
			and ownShip:GetAttribute("BerthIndex") == berthIndex
	end
	local holderShip = VoxelParts.shipOf(holder)
	if holderShip == nil then
		return true -- flagged, but neither a ship nor a berth prompt: nothing to filter
	end
	if holderShip:GetAttribute("Sinking") == true then
		return false -- [M2] a settling hull: every server handler refuses
	end
	local shipId = holderShip:GetAttribute("ShipId")
	if typeof(shipId) ~= "string" then
		return false
	end
	return shipId == ownShipId or shipId == localPlayer:GetAttribute("CrewShipId")
end
```
Current code (block B):
```lua
	elseif name == "Sinking" then
		refreshMarker() -- [M2]
	end
```
Replacement code (block B, paste as-is):
```lua
	elseif name == "Sinking" then
		refreshMarker() -- [M2]
		refilterAll() -- [M2] a settling hull's prompts hide (the server refuses them)
	end
```
Verification: in play, after a sink, the client read of every ProximityPrompt under your ship reads Enabled false within one frame of Sinking = true. ActionButton.Visible stays false while you swim beside the hull.

#3 [MEDIUM]: The playtester's cannon sweep cannot pass on this ship's geometry, and the X-travel detour text contradicts "no via leaves the deck"
Location: gamemaster/architecture.md:5836-5839 (M2 checks, the playtester sweep) and 1691-1694 (GuideTrailRules M2, Inboard detours)   (code: ReplicatedStorage.Shared.GuideTrailRules.detour 479-569 and inboardAwayFrom 617-634; mirror ReplicatedStorage/Shared/GuideTrailRules.luau:509-556)
Expected: A sweep criterion that correct code can meet, and a detour rule that keeps every via on the deck.
Actual:
- Geometry (template, read in Edit): the Capstan box is x ±2, z -14..-10, and the fore cannons are x ±(4.5..9.5), z -10..-8.
- With the 2-stud ObstaclePadStuds, those padded boxes overlap. Between them they cover the whole deck width (x -10..10) at z -12..-8.
- So every route from the bow to aft crosses a pad by construction. The sweep also starts feet inside the pads themselves.
- My sweep of the current Sources over the template shape (8,162 routes, loaded with loadstring, no clone):
  - 0 vias with |x| > 10, and at most 10 of 14 vertices;
  - 2 routes through a cannon part: feet (±2,-11), squeezed between the capstan and a fore cannon, to JumpPort or JumpStarboard;
  - for feet aft of z -8 and outside every padded cannon box: 0 routes through a cannon part and 45 of 4,585 through a padded box. The closest approach to a cannon part is 1.41 studs, which is shallow wing grazes near RampFoot.
- The literal "A detour along X keeps the ordinary rule … The other-side fallback is off" put vias at x = ±11.5, off the deck. The scripter's example: (0,10) to CannonPort2 went through CannonPort2B at (-11.5,12) and back through the cannon.
- The scripter's deckEdge change (luau-scripter-b ISSUES #2) keeps the fallback for X-travel only, and drops any corner past the deck edge.
- My judgement: that change is correct and I accept it.
  - It is gated on deckEdge, which only the cannons pass. For every other obstacle, `fallback` equals the old `awayFrom == nil`, so M1 and swim routes are unchanged.
  - The architecture's M2 check chunk, re-run here on the current Sources, reads `0 failed` with Feet>CannonPort2A>BoardPoint 13.02.
  - The example now reads Feet(0,10)>CannonPort2A(-2.5,6)>CannonPort2(-5.5,5).
Impact: No code defect is left, but the playtester's sweep as written fails on geometry. That would bounce a correct build back to the scripter, and the spec text disagrees with the reviewed code.
Fix: architect. Replace the two passages below (no code change). The Game Master applies the text to architecture.md and passes it to roblox-playtester.
Current text (architecture.md:1691-1694):
```text
    - A detour along Z then takes the inboard side.
    - A detour along X keeps the ordinary rule, because the centre offset on Z is 0.
    - The other-side fallback is off, as for swim obstacles.
    - No via ever leaves the deck.
```
Replacement text:
```text
    - A detour along Z then takes the inboard side, with no other-side fallback.
    - A detour along X keeps the ordinary side rule and its other-side fallback (awayFrom gives no side there, because the centre offset on Z is 0).
    - For these boxes detour also takes deckEdge = shape.deckHalfX: a side whose vias would leave the deck does not count as clear, and a via past the deck edge is never inserted.
    - No via ever leaves the deck.
```
Current text (architecture.md:5836-5839):
```text
- The playtester also sweeps ship routes over the cannon shape: the four cannon boxes, x ∓(4.5..9.5), z ±(8..10), added to the check's shape.
  - The feet start from every whole-stud deck point.
  - The targets are HelmPedestal, Capstan, BoardPoint, JumpPort/JumpStarboard and the two aft stand points.
  - Expect no segment through a padded cannon box (touching counts as clear), no via with |x| > 10, and 0 routes longer than MaxVertices.
```
Replacement text:
```text
- The playtester also sweeps ship routes over the cannon shape: the four cannon boxes, x ∓(4.5..9.5), z ±(8..10), added to the check's shape.
  - The feet start from every whole-stud deck point outside every obstacle part.
  - The targets are HelmPedestal, Capstan, BoardPoint, JumpPort/JumpStarboard and the two aft stand points.
  - Over every foot, expect no via with |x| > 10 and no route at MaxVertices.
  - For feet aft of z −8 and outside every padded cannon box, expect no segment through a cannon part itself (touching counts as clear). Report the closest approach to a cannon part; do not fail on it. Cycle 9 measured 1.41 studs: 45 of 4,585 routes graze a pad.
  - Forward of z −8 the capstan and fore-cannon pads overlap across the whole deck, so a route from the bow crosses a pad by construction. The 2 routes from (±2, −11) to the jump points clip a fore cannon's corner. Both are accepted.
```

KID SAFETY:
- Paid grants: no purchases in place. script_grep "PurchaseFinished" finds 0, and the client has no purchase prompt.
- ProcessReceipt count: 0, because no products are sold (script_grep "ProcessReceipt" finds 0).
- PolicyService: not applicable. There are no paid random items and no trading.
- Free text between players: none. search_game_tree finds 0 TextBox in the game; its only hit is Studio's own RobloxPluginGuiService.MaterialPicker. PracticeGui shows the constant "Practice Ship" (ShipVisuals PRACTICE_LABEL_TEXT). Toasts come from Content.Messages with numeric tokens only.
- Client-supplied amount/reward/position/outcome: none.
  - The only client fires are Helm_Command(index), Cannon_Command(index) and Ship_ReturnRequest() (script_grep FireServer: 3 sites).
  - The Cannon_Command index always comes from iterating Content.CannonCommands (HudController 688, 827), and fireCannonCommand is gated on AtCannon (619-624).
  - CannonService.onCannonCommand (236-283) checks, in order:
    - the per-kind rate key from the raw payload first;
    - typeof, integer and NaN, and the range;
    - the bound CannonSeat, and the occupant together with the SeatStation claim;
    - the owner, not Sinking, TutorialComplete;
    - then Loaded, readyAt and inSparring for Fire.
  - The server computes the muzzle and the ball.
- Minimal label, client side:
  - Script greps find 0 hits each for Explosion, `Instance.new("Fire"`, TakeDamage, `.Health =`, `.MaxHealth =` and BreakJoints. HumanoidStateType.Dead appears only as server `GetState() ==` reads.
  - The effects are a grey puff, a white splash, wood chips, a gold confetti burst, bubbles and a LocalTransparencyModifier fade. All use the default particle texture with LightEmission 0.
  - Nothing flashes, and there is no fire, smoke column or blast look.
  - Toast words are kind: "Hit! {arg} more to go", "Practice ship sunk! ⚓".

VERIFIED CORRECT:
- Security:
  - HudController fires Cannon_Command only with a CannonCommands row index, and only while AtCannon.
  - The keys are bound only in refreshCannonPanel while AtCannon (782-795). They are unbound when AtCannon clears and on CharacterRemoving (1378-1380). LeaveCannon's Space is never bound (690).
  - Keyboard aim repeat stops on End/Cancel, on a new aim, and on leave (633-680).
  - The prompt filter re-enables only prompts it hid itself (_hiddenPrompts, 962-972), and the server never writes a prompt's Enabled (grep of ServerScriptService: 0).
  - The template's M1 prompts carry only OwnerOnly: HelmPrompt, ClimbPrompt ×2, and BoardPrompt ×4 in Workspace. conditionsAllow therefore never hides an M1 prompt.
  - The M2 prompts carry these flags: CannonPrompt OwnerOnly + AfterTutorial + InSparringOnly; BailPrompt OwnerOnly + WhenLeaking; RepairPrompt OwnerOnly.
  - The client's inSparring (1237-1251) is the same flat test as CannonService.inSparring (81-88).
  - refilterAll runs only on these edges: TutorialComplete (1214), leaking (1144-1147), inSparring (1246-1250), BerthIndex and CrewShipId.
- Data: nothing in scope. M2 is session-only, and no client script touches a DataStore.
- Memory and lifecycle:
  - GuideView holds 189 top-level locals. I recompiled it: +11 compiles and +12 fails with "Out of local registers". HudController compiles at +38 and fails at +39.
  - The GuideView diff touches no render code, so there is no new per-frame lookup or allocation. The fight snapshot runs at the tick (Guide.RefreshHz 5): GetTagged("AiShip") once per tick, and CannonMath is loaded lazily in pcall and warned about once.
  - ShipVisuals:
    - Every new per-ship connection sits in binding.connections and is disconnected in unbindShip.
    - _sinkFades is cleared on unbind or when Parent is nil.
    - A ball's Impact connection disconnects itself and dies with the ball (ProjectileService Destroy at 64 and 93).
    - The FX attachments are built once under Terrain and reused.
    - Sinking is reset only on a new Model (HullService 653), so a faded ship is never reused.
  - DeckFollow fix (scripter part A #2, judged): the ray runs in LocalCharacter.
    - Main (30-56) makes LocalCharacter non-colliding with AiShips, SinkingShips and Cannonballs, and leaves Ships and Default colliding. So the ray can only find a deck the character can stand on. A practice hull sweeping through yours, or a settling hull, can never take the lock.
    - The added Sinking check clears the lock for the frames before the group change replicates.
    - LocalCharacter is registered in Edit. The fix is correct.
  - GuideTrail: the tilt is ineligible while snapshot.fight (tiltTick 726), and Balance TiltSteps {1, 2} is unchanged. ensureShape now skips an absent obstacle, and still retries one that is present but unreadable.
- Cross-system:
  - Rule-by-rule checks:
    - GuideRules.resolveFight and resolveAtCannon match the spec rules 1-6 one by one.
    - aimCoach's sign matches CannonService (AimRight = -AimStepDeg, 186-188).
    - GuideView aims with CannonMath.aimAt from VoxelParts.pivotOf(cannon), the pivot the server fires from (CannonService 210).
    - cannonSide's prediction equals AiShipService.duelGeometry (222-231).
    - The fight gate target (lane exit, then Sparring.Center) equals CourseService's M2 bearing.
  - The architecture's M2 check chunk, re-run on the current Sources, reads `0 failed`, and both validate() lists are empty.
  - One cue at a time through the chain:
    - GateArrow shows only outside SparringWaters during the chain (514-515).
    - OwnShipMarker hides while a guide cue shows, and while your ship is Sinking (1123-1126).
    - At a cannon the guide gives only Button or Wait cues, and the trail draws only for a standing World cue.
    - At the helm, Cannon and Fire flows cue LeaveHelmButton.
  - UI tree, read in Edit:
    - CannonPanel and HullGauge match the UI Brief's Scale values with 0 offsets.
    - Button heights as a share of the screen are AimLeft/Right 0.126, LeaveCannon 0.12, FireButton 0.14 and AimUp/Down 0.151, each with MinTouchSize 44x44.
    - ClipsDescendants is false on every element.
    - FireLabel sits at ZIndex 2 over ReloadFill at ZIndex 1 (ZIndexBehavior Sibling), and no script writes FireLabel.
    - HullGauge is Active false at y 0.125, clear of the player-list corner (y < 0.12).
    - Nothing overlaps TutorialPanel (y ≤ 0.11), CompassBar (x 0.35-0.65) or Toast (x 0.30-0.70). HelmPanel, ActionButton and ReturnButton are hidden at a cannon (1064-1066, 891).
    - Every cannon and gauge name is unique under ShipHud.
  - Content has 14 Messages, 6 CannonCommands (A/D/W/S/F/Space), 5 FightSteps, and the 6 CannonCommand GuideButtons rows.
  - The SparringBuoy has the Buoy tag and Sparring = true, and ShipVisuals lampColor turns it amber at FightStep 1-2.
- Conventions:
  - All 7 scripts start with `--!strict` and use task.* only.
  - New constants live in frozen CANNON and FIGHT tables or UPPER_SNAKE art constants. Counts and times are Balance.Ui rows.
  - There is no rbxassetid, TODO or deprecated `wait(`/`spawn(`.
- Replacement blocks: each current-code block in #1 and #2 string-finds exactly once in Studio's HudController Source. The Source patched with all three replacements compiles (loadstring in Edit; nothing written, 1,430 lines).
- Not confirmed (static read):
  - #1's engine behaviour (release off a button): see the verification step under #1.
  - The sink visuals (bubbles, fade, confetti) and DeckFollow letting a character drop through a Sinking hull. The Fight walkthrough's loss and win reads cover them (scripter ISSUES #3).
  - The KeyCap "F" left of the FireButton pointer overlaps PitchColumn's right edge by about 25 px at 1651x1153. It is the same geometry as M1's AnchorButton "R" KeyCap over SailColumn. The ui-designer judges it on the captures.
  - PracticeGui readability at the 70-stud duel is the ui-designer's call.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #2 are independent edits to HudController and can go in one pass. #3 is the architect's text change and can run in parallel, but it must land before roblox-playtester runs the M2 sweep. Then mirror, run mirror-gate, and return to the reviewer.

VERDICT: NEEDS FIXES
