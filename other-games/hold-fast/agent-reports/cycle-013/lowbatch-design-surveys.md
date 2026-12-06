# Cycle 13 design surveys (workflow wf_c975e7d0-ed4, 4 lenses)

### guide-hud-code
I checked everything in Studio in Edit mode, read-only. Nothing was created or written, and I made no repo or git writes. GuideRules, GuideView and UIAnimations in Studio are the same byte size as the current mirror, so the file:line citations above hold.

- **#36:** the cycle-11 reviewer's fix still applies unchanged. GuideRules has not changed since mirror 11b, and cycle 12's HudController and CourseService edits are not on this path. I re-ran it in memory against the live code: all existing treasure rows plus the 5 new rows pass (live code fails 4 of them), and the other guide checks still return 0. Top-level-local headroom stays at +110.
- **Residual R1:** fix it with one new snapshot field (`nearIsle`), one new Balance key (Guide.IsleNearStuds = 400) with its REQUIRED_GUIDE_KEYS row, and one extra line in GuideView. The kid is then pointed to the ReturnButton after a reset ashore. This adds no new top-level local: GuideView stays at 191 of 200, and the patched file compiles with the same +9 headroom. HudController is not touched. The change only affects a kid on land, far from the isle, with the ReturnButton showing, at steps 3-4. Measured distances: HarborSpawn is 942 studs from the isle mooring point, and the isle's farthest edge is 201.
- **#33:** HudController already picks by distance and would have chosen "Bail water". The Bail prompt was never shown by the engine. Either all the E prompts showing one at a time (every one is set to OnePerButton) or the WhenLeaking filter hid it. No deck stand point near the bail hatch clears every hole and cannon prompt. So the fix is doc-only (reword walkthrough step 9.3 and the prompt lines), plus a short read-only drill to tell the two causes apart.
- **#43:** doc-only. The Beacon snippet should print `hidden` while ActionButton is not visible. Clearing the Text in HudController would change a TextScaled button while it is hidden, which is the same engine trap as #40.
- **#46:** no cause found in code. The button is interactive, nothing overlays it, the panel only changes on AtHelm, the press animation shrinks it about 3 px, and the server rate limit (0.15 s) does not explain the timings. The MCP click path is the likely cause but not proven, so I propose a diagnostic drill instead of a fix.
- **#28:** can be a Balance-only change (NearCameraStuds 11) proven by a camera read, or accepted.

Overall this cycle's guide/HUD scope needs no new remote, script, schema change or part, and HudController stays untouched. The code edits are GuideRules (#36 and R1), one GuideView line and 2 Balance keys (IsleNearStuds; NearCameraStuds only if #28 is not accepted). The rest is doc-only.

Scratch proof script: C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/scratchpad/c13design/proof.luau
1. [LOW] ReplicatedStorage/Shared/GuideRules.luau:405-407 (treasurePromptServes, Stow) and :496-502 (rule 6, carrier off the ship); server side BoardingService.luau:370-405 (onBoardPrompt: the moored refusal is now at :398-404, not :391-397 as cited in cycle 11): #36 is confirmed on the current code. GuideRules is byte-identical to mirror 11b: git log shows no change since 2bc4d22, and the Studio Source is 34114 bytes, the same as the mirror. Cycle 12 changed only HudController (the AfterTreasure/ForChartSpot filters and glyphs) and CourseService (the post-chain chart compass). Neither is on this path, and the TreasureSteps Guide flows are unchanged. Two live behaviours are wrong: (1) a carrier on land whose ship is not moored at the isle gets Wait; (2) a carrier beside a berth BoardPrompt gets Button:ActionButton while the ship is not moored, and BoardingService.onBoardPrompt refuses that Board (:398-404). I re-proved the cycle 11 r2 blocks in Edit, in memory only, with a loadstring of the live Source, setfenv, and nothing written. The 28 existing treasure rows plus the 5 #36 rows give 0 failures on the patched code. On live code, #36 rows 1, 2, 4 and 5 fail (Wait, Wait, Button:ActionButton, Wait), the same result the reviewer got. validate() is 0 on both. Over a 21,504-shape sweep, every difference for a carrier falls in one of four groups: a carrier off the ship away from the isle; a BoardPrompt the server refuses; aboard with a BoardPrompt in reach, which now goes to HoldHatch (correct); and shapes that cannot happen (carrier at the helm, or carrier with ReturnButton shown, which HudController:1808-1810 hides while Carrying). Top-level-local headroom is +110 before and after (peak 90).
   PROPOSAL: Apply the two cycle-011 luau-reviewer-client-r2.md #1 blocks unchanged, by plain find (one match each):

Block 1, replacing `\t\treturn prompt == STOW_PROMPT\n\t\t\tor (s.carrying == true and (prompt == BOARD_PROMPT or prompt == CLIMB_PROMPT))`:
```lua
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
Block 2, replacing lines 496-502 (`if flow == FLOW_STOW and carrying then ... end\n\treturn resolveOffShip(s)`):
```lua
	-- [review c11 r2 #1] A carrier on land beside a ship moored at the isle walks to the IsleLanding
	-- bollard. Anywhere else a carrier is guided back aboard as anyone off the ship is: the ladder
	-- from the water or from an unmoored ship, the gangplank and berth Board at a harbor mooring.
	if flow == FLOW_STOW and carrying and not s.inWater and s.mooredAt == LANDING_ISLE then
		return worldCue(TARGET_ISLE_LANDING)
	end
	return resolveOffShip(s)
```
The architect first rewords V1 to "never to the ladder from land while the isle bollard can board you". Local impact: 0 new locals; GuideView, HudController and CourseService are untouched. Proof: a pure GuideRules check in Edit through a :Clone() require (or the loadstring method above). Append these 5 rows after the architecture's M2-checks V row "empty-handed: unchanged" (~architecture.md:10095) and expect 0 failed:
```lua
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true }), "World:LadderPort" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor", moored = true }), "World:Gangplank" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor", moored = true, actionPrompt = "BoardPrompt" }), "Button:ActionButton" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, actionPrompt = "BoardPrompt" }), "World:LadderPort" },
	{ w({ treasureStep = 4, carrying = true, aboard = false, anchorDown = true }), "World:LadderPort" },
```
No play drill is needed: the shape is reachable only by a swim of about 700 studs or a respawn while ashore.
2. [LOW] GuideRules.luau:492-495 (rule 6, Chest off the ship), :57-65 (Snapshot type), :171-222 (REQUIRED_GUIDE_KEYS); GuideView.luau:1231-1233 (buildSnapshot, treasure branch); Balance.luau Guide (after TreasureEnabled, ~:298); architecture Risk Areas ~11652: Residual R1 is confirmed. After a character reset ashore at treasure step 3, or at step 4 with the chest dropped, the kid respawns at HarborSpawn while the ship stays moored at the isle. Flow resolves to Chest because MooredAt is Isle, so there is no remap. Rule 6 then returns Wait unless the kid is in the water (GuideRules:493-494). hideFinder (HudController:501-511) also hides the ship finder, because it keys on MooredAt only. The ReturnButton shows, since HudController:1372-1392 counts more than 60 studs from the hull, but nothing cues it. I measured in Edit: HarborSpawn is 942 studs (flat) from Landing.IsleMoorPoint, and the farthest TreasureIsle part edge is 201. So Treasure.IsleWatersStuds (200) is too tight to use as "on the isle": a kid at the isle's far tip would be sent to Return and skip the chest. A separate threshold of 400 splits the two cleanly.
   PROPOSAL: Four small edits, with no new top-level local anywhere.

(1) GuideRules rule 6. Replace
```lua
	if flow == FLOW_CHEST then
		return if s.inWater then worldCue(s.nearLadder) else WAIT_CUE
	end
```
with
```lua
	if flow == FLOW_CHEST then
		if s.inWater then
			return worldCue(s.nearLadder)
		end
		-- [cycle 13 R1] Far from the isle (a reset ashore respawns you at HarborSpawn), the ReturnButton
		-- boards you; on the isle it would skip the chest, so the beacons lead there.
		return if s.returnShown and s.nearIsle == false then buttonCue(RETURN_BUTTON) else WAIT_CUE
	end
```
(2) Snapshot type, after the `bankable` field:
```lua
	nearIsle: boolean?, -- [cycle 13 R1] within Guide.IsleNearStuds (flat) of Landing.IsleMoorPoint; nil reads as near
```
(3) REQUIRED_GUIDE_KEYS, after "TreasureEnabled":
```lua
	"IsleNearStuds", -- [cycle 13 R1] GuideView's nearIsle
```
and Balance.Guide, after TreasureEnabled:
```lua
		-- [cycle 13 R1] Your character within this (flat) of Landing.IsleMoorPoint is on the isle for the
		-- treasure guide; farther (HarborSpawn is 942) at FindChest cues the ReturnButton. The isle's
		-- farthest edge is 201, so 400 never cues the rescue on the isle.
		IsleNearStuds = 400,
```
(4) GuideView buildSnapshot. Replace `\t\t_treasure.update(s, ship)\n\tend\nend\n` with
```lua
		_treasure.update(s, ship)
		-- [cycle 13 R1] Far from the isle (a reset ashore respawns you at HarborSpawn), rule 6 cues the rescue.
		s.nearIsle = flatDistance(root.Position, Balance.Landing.IsleMoorPoint) <= Balance.Guide.IsleNearStuds
	end
end
```
`root` is non-nil here because of the guard at the "resolve waits" return. flatDistance (:453) and Balance (:108) are already top-level.

HudController stays unchanged: once the cue is Button:ReturnButton the guide is active, so the finder stays hidden through _guideActive (HudController:1613-1617). That holds the one-cue rule.

Measured in Edit: the patched GuideView compiles, with headroom +9 before and after (191/200 unchanged). The patched GuideRules keeps headroom +110.

A non-carrier sweep (16,128 shapes) differs from live ONLY at: land, returnShown, nearIsle == false, flow Chest (step 3 or 4 moored at the isle, plus the transient step 3 with cargo 1). Nil nearIsle keeps every existing row unchanged.

Pure check rows (all pass on the patch; live fails the first two with Wait):
```lua
	-- [cycle 13 R1] a reset ashore at steps 3-4: far from the isle the rescue is cued; on the isle the beacons lead
	{ w({ aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = false }), "Button:ReturnButton" },
	{ w({ treasureStep = 4, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = false }), "Button:ReturnButton" },
	{ w({ aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = true }), "Wait" },
	{ w({ aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = false, nearIsle = false }), "Wait" },
	{ w({ aboard = false, inWater = true, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = false }), "World:LadderPort" },
```
Play drill (Game Master or computer-player; about 4 rounds):
1. At treasure step 3 moored at the isle, go ashore and reset the character.
2. At HarborSpawn, Client `ShipHud.GuideLayer:GetAttribute("GuideCue")` reads "Button:ReturnButton" within 1 s of ReturnButton.Visible.
3. Click ReturnButton. Aboard, GuideCue reads "World:HoldHatch".
4. Go ashore and walk more than 60 studs from the hull on the isle. GuideCue stays "Wait" (the beacons lead).

Also remove the "a kid far from the ship" LOW from Risk Areas (~11652) and the matching sentence at ~6100.
3. [LOW] HudController.client.luau:1527-1566 (nearestShownPrompt / refreshActionButton), :1586-1598 (onPromptShown/Hidden), :1406 (WhenLeaking filter); ServerStorage.ShipTemplates.Sloop.BailHatch.BailPrompt (OwnerOnly, WhenLeaking, Exclusivity OnePerButton); architecture PLAY-TEST WALKTHROUGH Fight step 9.3 (~10246) and the E line (~10147): #33: HudController already chooses by distance, and it would have picked Bail. nearestShownPrompt takes the smallest root-to-holder distance among _shownPrompts, which is filled only by ProximityPromptService.PromptShown. With Bail at 7.3 studs and a hole at 11.1, Bail wins whenever both are shown. So the BailPrompt was NOT shown by the engine at that moment. Measured in Edit, the two causes the code allows:
(a) Every one of the 12 E prompt kinds (Board, Climb, Helm, Cannon, Repair, Bail, Stow, Ashore, Bank, Dig, Chart, Shipwright) has Exclusivity OnePerButton. The engine shows one E prompt at a time, and its pick is not HudController's distance rule.
(b) BailPrompt carries WhenLeaking, which HudController disables while WaterLevel is 0 (:1406, :1639-1641).
A priority rule in HudController cannot fix this, because the hidden prompt never reaches it. The stand point cannot fix it either. At (0,8,3.5), hole slots 2 and 5 are 11.4 studs away, inside RepairPrompt's 12. I grid-searched the deck: no point within 9 of BailHatch (0,5.5,10) is more than 12.5 from every HoleSlot and more than 8.5 from every CannonSeat (±5.5,5.5,±9). The only thin window is around (0,8,15) on the quarterdeck ramp foot, with margins of about 0.5 stud.
   PROPOSAL: Doc-only; keep HudController as it is (headroom 33, untouched).

(1) Architecture E line (~10147) and UI Brief ActionButton line (~1760, ~5958): append "All E prompts are Exclusivity OnePerButton: the engine shows one E prompt at a time, and ActionButton mirrors the nearest of the prompts the engine shows (with one E prompt shown, that one)."

(2) Fight step 9.3: replace "check that ActionButton reads \"Bail water\", and click it." with "read the Fight snippet's `holes`. If ActionButton reads \"Bail water\", click it. If it reads \"Patch hole\" while `holes` ≥ 1 (a hole at slot 2 or 5 is 11.4 studs away, inside RepairPrompt's 12, and only one E prompt shows at a time), that is expected: patch it (count it under step 2) and read again. Report step 3 as not isolated, not a failure, if a hole stays open until the sink."

(3) One read-only Client drill decides (a) against (b); run it once in the next regression at the bail point with water > 0:
```lua
local PPS = game:GetService("ProximityPromptService")
local hud = game.Players.LocalPlayer.PlayerGui.ShipHud
local log = {}
_G.C13Prompts = { PPS.PromptShown:Connect(function(p) table.insert(log, "shown:" .. p.Name) hud:SetAttribute("C13PromptLog", table.concat(log, ";")) end),
	PPS.PromptHidden:Connect(function(p) table.insert(log, "hidden:" .. p.Name) hud:SetAttribute("C13PromptLog", table.concat(log, ";")) end) }
```
then read `C13PromptLog`, `ship.BailHatch.BailPrompt.Enabled` and `ship:GetAttribute("WaterLevel")`. If BailPrompt.Enabled is true, WaterLevel > 0 and only RepairPrompt is shown, the cause is (a). If BailPrompt.Enabled is false, it is (b).

Do not switch Bail or Repair to AlwaysShow: E would then drive both prompts, and both billboards would draw.
4. [LOW] HudController.client.luau:1551-1566 (refreshActionButton keeps Text on hide); StarterGui.ShipHud.ActionButton (TextScaled=true, TextWrapped=true); architecture Beacon snippet ~10838-10844, drill C7 ~11153, Part A ~11258, the read rule ~10900: #43 is confirmed. When no prompt is shown, refreshActionButton sets Visible false and leaves Text as it was: `if prompt and actionButton.Text ~= prompt.ActionText` only writes while a prompt exists. So any read of ActionButton.Text while it is hidden is stale; drill C7 and the Part A read at ~11258 both saw "⛏ Dig". Changing HudController to clear Text on hide would edit a 70 KB script (headroom 33) for a test-tool artifact. It would also make a TextScaled button change Text while not visible, the same engine trap that broke the Charts X (#40, TextBounds 0,0). The player never sees the hidden Text.
   PROPOSAL: Doc-only; no HudController change.

(1) Beacon snippet: replace the last format argument `if action then action.Text else "-")` with
```lua
	if action then (if action.Visible then action.Text else "hidden") else "-")
```
and add the bullet: "- `action=hidden` means ShipHud.ActionButton is not showing. A hidden ActionButton keeps its last Text (HudController refreshActionButton), so judge it by Visible first."

(2) Drill C7 (~11153): "`action=` is `hidden` or a text that is not the dig text."

(3) ~11258: "that spot's DigPrompt.Enabled = false, and ActionButton is hidden (`Visible` false) or its Text is not the dig text."

(4) The read rule at ~10900: prefix "Read `ShipHud.ActionButton.Visible`, then `.Text` (Text is meaningful only while Visible)".

Proof: re-run drill C7 at a wrong mound and expect `action=hidden`, where cycle 12 read the stale "⛏ Dig".
5. [LOW] HudController.client.luau:1916-1924 (LeaveHelmButton.Activated → fireHelmCommand), :1011-1016 (client AtHelm guard), :1063-1071 (refreshHelm, HelmPanel.Visible's only writer); UIAnimations.client.luau:32-54; HelmService.luau:334-375 (onHelmCommand, silent drops); Balance.RemoteCooldowns.Helm_Command 0.15 (Balance.luau:47): #46: I found no cause in the code, so I propose no fix.

Checked in Edit:
- LeaveHelmButton is a TextButton with Active=true, Interactable=true, Modal=false, ZIndex 1, 198x138 in Edit (198x105 in play).
- No GuiObject in ShipHud other than a button is Active: GuideLayer (Z 5) and GuideHalo, GuidePointer and EdgeArrow are all Active=false, so none of them sinks the click.
- ShipwrightGui is Enabled=false at rest, and no other ScreenGui exists.
- HelmPanel.Visible changes only on AtHelm.
- UIAnimations only tweens a UIScale to 0.97 (moving each edge at most about 3 px) and BackgroundColor3. It never touches Active, Visible, Position or Size.
- Server side, onHelmCommand drops a command silently only when it comes within 0.15 s of the previous Helm_Command, when the character is not seated in its own HelmSeat, or while Sinking. The first miss came about 0.4 s after RudderCenter and the second more than 20 s after the last command, so the rate limit does not explain them. The report says AtHelm stayed true.

The evidence (a click after a 300 ms hover wait always worked; the misses came right after a cursor jump, a RudderCenter click or a moveTo) fits the MCP user_mouse_input path best: a press hit-tested before the move to the new cursor position was processed. That is not proven.
   PROPOSAL: No code change. Add a diagnostic drill for the next regression run (Game Master, play session; it adds temporary log connections only):

Client, armed once while AtHelm:
```lua
local lp = game.Players.LocalPlayer
local b = lp.PlayerGui.ShipHud.HelmPanel.LeaveHelmButton
local UIS = game:GetService("UserInputService")
local log = {}
local function add(s) table.insert(log, string.format("%s@%.3f", s, os.clock())) lp.PlayerGui.ShipHud:SetAttribute("C13LeaveLog", table.concat(log, ";")) end
_G.C13Leave = {
	UIS.InputBegan:Connect(function(i, gp) if i.UserInputType == Enum.UserInputType.MouseButton1 then
		local top = lp.PlayerGui:GetGuiObjectsAtPosition(i.Position.X, i.Position.Y)[1]
		add(string.format("in(%d,%d,gp=%s,top=%s)", i.Position.X, i.Position.Y, tostring(gp), if top then top.Name else "-")) end end),
	b.MouseButton1Down:Connect(function() add("down") end),
	b.MouseButton1Up:Connect(function() add("up") end),
	b.Activated:Connect(function() add("activated") end),
	lp:GetAttributeChangedSignal("AtHelm"):Connect(function() add("AtHelm=" .. tostring(lp:GetAttribute("AtHelm"))) end),
}
```
Server: a temporary `Helm_Command.OnServerEvent` listener that warns the command index and os.clock().

Then run 8 LeaveHelm clicks: 4 straight after a RudderCenter click (no hover), and 4 after a 300 ms hover.

Classify each miss:
- `in` without `down`, or `top` not LeaveHelmButton: the hit-test or transport. This is doc-only: the walkthrough rule becomes "hover 300 ms on a HUD button before clicking; if AtHelm is still true after 1 s, click once more (a transport retry, not a bug)".
- `activated` but no server line: the client guard or the network. Look at fireHelmCommand's AtHelm read.
- A server line but AtHelm stays true: a HelmService refusal. Add a Studio-only refusal warn like cycle 12's climbRefused and route it to the luau-scripter.
- No `in` at all: the injection was lost (MCP).

Keep #46 open with owner Game Master (diagnostic) until the drill has run.
6. [LOW] Balance.luau:371 (Guide.Trail.NearCameraStuds = 9); GuideTrail.luau:1483-1492 (a chevron shows only while its centre is visible and centre.Z >= NearCameraStuds): #28 is guide-trail code. The rule hides a chevron by its CENTRE depth only, so a chevron just past 9 studs seen edge-on can still fill the lower screen. That matches the pale slab in trail-c8-step6-capstan.png. Raising the key is a Balance-only change: GuideTrail and GuideTrailRules stay untouched, validate() only needs NearCameraStuds to be non-negative (GuideTrailRules:140, :181), and no local is added.
   PROPOSAL: Architect's choice. Either accept (cosmetic; step 6 only), or set `NearCameraStuds = 11` in Balance.Guide.Trail with the comment "-- [cycle 13 #28] a chevron whose centre is nearer than this hides; 9 left an edge-on near chevron as a glowing slab at step 6".

Prove it with a play-session Client read at tutorial step 6 from the normal walking camera: every chevron's `camera:WorldToScreenPoint(mid).Z` and whether it is drawn, plus a screen_capture. Pass: no drawn chevron has Z < 11, and GuideTrail's on-screen count still reaches OnScreenMinChevrons, so the edge arrow does not come back. If the count drops, keep 9 and accept.

### visuals-copy
I checked the six lens items against the mirror code, the architecture, the named captures and a read-only Studio session (Edit datamodel only; nothing written, no play started).

- **DOC SYNC #40 (MEDIUM):** the most important one. The UI Brief (5227, 5230, 5253), Build Order step 5 (8885) and Test 5 still describe a TextScaled Glyph with a UITextSizeConstraint. Anyone following them would bring back the #40 bug. Studio shows the as-built Glyph: TextScaled false, TextSize 48, GlyphStroke 3 px, no constraint. The exact replacement text is in the finding, plus a `bounds=` (TextBounds) field for the Beacon snippet; drills 7a read 44x48 for the map glyph and 29x48 for the X.
- **#42 (LOW):** recommend the copy "Chest worth 150 🟡", changed only in ChartService (one new constant, line 222 rewritten, top-level locals 81 to 80). It adds no new glyph, and the board line "🧰 Chest worth 150 🟡" measures 172 px at 18 px GothamBold. 13 architecture lines need the new string.
- **#41 (LOW):** world-builder sets ChestLabel TextScaled false, TextSize 18, TextWrapped false. The text then fits on one line for either copy (176 px current, 172 px new, label 180 px).
- **#31 (LOW):** ShipwrightController disables the two ShipwrightPrompts on this client while the panel is open and restores them in closePanel. Nothing else writes their Enabled (not the server, not HudController's filter). Top-level locals 109 to 112.
- **#30 (LOW):** a 4 px UICorner on each PracticeGui pip, matching the HelmPanel and CannonPanel pips. Top-level locals 94 to 95.
- **#28 (LOW):** recommend closing as accepted. The slab is pale yellow, and the trail colours chevrons yellow only at the target end of the route (GuideTrail.luau:1437), so it is not a near-the-feet chevron and NearCameraStuds is the wrong lever. An optional one-read check is included in case the architect wants proof first.

These changes add no remote, script, part or save-shape change. GuideView and HudController are untouched by this lens.
1. [MEDIUM] gamemaster/architecture.md UI Brief "Charts UI" 5227, 5230, 5253; Build Order Charts step 5 at 8885; step 6 Test 5 at 8906-8910; Charts walkthrough Beacon snippet 10838-10849, C2 11019, C3 11026 (DOC SYNC #40): The docs still describe the pre-#40 Glyph. 5227 says "GothamBold, TextScaled". 5230 says the UIStroke is 2 px. 5253 and 8885 tell the ui-designer to add a UITextSizeConstraint (MinTextSize 14). A ui-designer or scripter who follows the Brief would put the #40 HIGH bug back: the X never draws after a take off-screen. Studio (Edit, read-only, today) shows the as-built Glyph: TextScaled false, TextWrapped true, TextSize 48, GothamBold, TextColor3 ffffff, Size (1,1), BT 1, TextStrokeTransparency 1, no UITextSizeConstraint. Its child UIStroke is named GlyphStroke: 23262a, Thickness 3, Transparency 0, Enabled false. Test 5 never checks TextScaled, and the Beacon snippet has no TextBounds field, but drills 7a judged #40 by TextBounds (gamemaster-drills-7a.md:84: X 29x48, map glyph 44x48, 0 only at boot).
   PROPOSAL: Owner: architect (doc). Five exact replacements.

(1) Line 5227 becomes: `      - Size (1,1), BackgroundTransparency 1, GothamBold, TextScaled false, TextSize 48, and no UITextSizeConstraint (bug #40, cycle 12: a TextScaled BillboardGui label whose Text changes while it is off-screen never lays out and reads TextBounds 0,0; luau-notes KNOWN GOTCHAS, "TextScaled traps");`

(2) Line 5230 becomes: `      - a UIStroke named GlyphStroke (#23262A, 3 px, Transparency 0), Enabled false in Edit.`

(3) Line 5253 and step-5 line 8885 both become: `    - No UITextSizeConstraint on Glyph: it is fixed TextSize 48, so the audit's SMALL TEXT flag does not arise. Never turn TextScaled back on (#40).` Keep 8885's second sentence (NO BACKDROP OR STROKE) as it is.

(4) Test 5 (after 8908) gains: `- Glyph is TextScaled false with TextSize 48 and has no UITextSizeConstraint; GlyphStroke is 3 px.`

(5) Beacon snippet. Add a field before `| take=`: format ` bounds=%s`, argument `if g then string.format("%dx%d", g.TextBounds.X, g.TextBounds.Y) else "-"`. After line 10849 add the note: `- bounds= is Glyph.TextBounds. While beacon=true it must be non-zero: 44x48 for 🗺 and 29x48 for X (cycle 12 drills 7a). 0x0 while beacon=true is bug #40. Judge a beacon by bounds=, never by glyph= alone.` Then add `bounds=44x48` to the C2 read (11019) and `bounds=29x48` to the C3 read (11026).

Coordinate with #43, which edits the same format line: add `actionVisible=%s` / `tostring(action and action.Visible)` there in the same patch.

Proof: the Studio Edit read above, plus a Beacon snippet run in the next play session showing bounds= non-zero.
2. [LOW] ServerScriptService/Services/ChartService.luau:58-60 and :197-225 (renderBoard; the valueText at :222); architecture copy lines 1018, 4608, 5241, 5244, 5661-5662, 6707, 8829, 8919, 11010, 11011, 11235, 11236, 11719 (#42): c12-board-prompt.png shows the engine prompt reading "Chart chest · 150 🟡" above "🗺 Take map", with the HUD wallet at "🟡 0" beside it. A kid can read 150 as the map's price. The M4 rule says a free action never looks like a purchase. The bare "· N 🟡" shape is the same shape as the Shipwright's price copy ("Buy 🟡 %d", PRICE_FORMAT "🟡 %d", ShipwrightController:59-61). CargoService:322 uses the same "X chest · N 🟡" shape on chest pickups, but there the chest is in the kid's hands, not next to a take-it button. ChartService is the only writer of this string, so the fix is a one-file change.
   PROPOSAL: Recommendation: change the copy to say "worth". Owner: luau-scripter (ChartService only; CargoService keeps its pickup format).

Replace ChartService lines 59-60 (`VALUE_SEPARATOR`, `VALUE_SUFFIX`, used only at :222) with:
```lua
local WORTH_FORMAT = "Chest worth %d 🟡" -- [cycle 13, #42] a value you win, never a price
```
and line 222 with:
```lua
		local valueText = string.format(WORTH_FORMAT, bonus.Value)
```
Lines 224-225 stay as they are, so the board reads "🧰 Chest worth 150 🟡" and ChartPrompt.ObjectText reads "Chest worth 150 🟡". Top-level locals go from 81 to 80.

Why this string:
- "worth" is a first-reader word.
- It says the 150 is what you get, not what you pay.
- It adds no urgency, odds or reveal word (Minimal label).

Glyph rule: 🧰 U+1F9F0 and 🟡 U+1F7E1 were proven in cycle 11 W and cycle 12 step 0a (c12-glyph-check.png). No new code point is added, and U+00B7 leaves this string.

Width, from TextService:GetTextSize with Enum.Font.GothamBold in Edit today: "🧰 Chest worth 150 🟡" is 172x18 at 18 px, which fits the 180 x 42.5 ChestLabel on one line (see #41). "🧰 Chart chest worth 150 🟡" does not fit at 18 px ("🧰 Chart chest · worth 150 🟡" is 229 px), so "Chart" is dropped. The board is itself the chart, and IsleLabel names the isle. The engine prompt sizes itself to its ObjectText.

Doc (architect): change "Chart chest · 150 🟡" to "Chest worth 150 🟡" and "🧰 Chart chest · 150 🟡" to "🧰 Chest worth 150 🟡" at the 13 listed lines. At 5661-5662 also change the formula to `string.format(WORTH_FORMAT, bonus.Value)`. Content's DisplayName "Chart chest" and the toast "A chart chest is on your ship! 🧰" stay.

If the architect keeps the old copy instead, the reason must be written down: every chest prompt since M4 uses "X chest · N 🟡", and a kid has already banked chests before the board appears (AfterTreasure).

Proof: a play-session Server read of the ChestLabel Text and the ObjectText, and a capture of the prompt at (6, 7.5, 222) like c12-board-prompt.png.
3. [LOW] Workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel (Edit instance); UI Brief 5240; Build Order Charts step 1a at 8780 (#41): Edit read today: ChestLabel is 180 x 42.5 px (SurfaceGui canvas 200 x 125 at PPS 50), TextScaled true, TextWrapped true, TextSize 8. Measured with GetTextSize (GothamBold), "🧰 Chart chest · 150 🟡" is 199 px wide at 20 px and 176 px at 18 px. TextScaled therefore picks about 20-21 px on two lines, and the 🟡 wraps onto line 2 alone (c12-board-zoom.png). TextScaled forces TextWrapped, so setting TextWrapped false alone turns scaling off and leaves 8 px text.
   PROPOSAL: Owner: world-builder. Three Edit property writes on ChestLabel, in this order: `TextScaled = false`, `TextSize = 18`, `TextWrapped = false`. Leave Text, Position, Size, font and colour as they are.

Widths at 18 px:
- the current copy: 176 px (4 px spare in the 180 px label);
- the #42 copy "🧰 Chest worth 150 🟡": 172 px.

With wrapping off, a few px of overflow would stay centred inside the 200 px canvas and never wrap. 18 px sits under IsleLabel's scaled title (about 26 px for "🏝 Treasure Isle", 166 px at 24), so the hierarchy holds. The fixed TextSize also removes the #40 layout trap from this label.

Optional, same pass: IsleLabel `TextScaled = false`, `TextSize = 24`, `TextWrapped = false`. It is safe today because Isles has one row, so its Text never changes, but this makes the board immune to the #40 trap.

Doc (architect):
- 5240 becomes: `    - Both labels: BackgroundTransparency 1, GothamBold, TextColor3 #23262A, Text "" in Edit. ChestLabel is TextScaled false, TextSize 18, TextWrapped false (one line; #41). IsleLabel is TextScaled [or TextSize 24 if the option is taken].`
- Step 1a line 8780 gains `(ChestLabel TextScaled false, TextSize 18, TextWrapped false)`.

Proof: in a play session (Client), ChestLabel.TextBounds.Y is 18 (one line, not 36) and TextBounds.X is 180 or less, plus a zoom capture of the board like c12-board-zoom.png with the 🟡 on line 1.
4. [LOW] StarterGui/ShipwrightGui/ShipwrightController.client.luau:149-170 (state), :759-769 (closePanel), :771-792 (openPanel) (#31): ui-c10-preview-sail.png shows the engine billboard "[E] 🎨 Shipwright" at the panel's left edge (about x 500-690, y 660-730) behind the semi-transparent Panel (BackgroundTransparency 0.2, DisplayOrder 5). Studio has two ShipwrightPrompts: HarbormasterHut.Counter and FigureheadPlinth.Plinth (Tab "Figurehead"). Both have Style Default and Enabled true. They carry no filter attribute, so HudController's filter (applyFilter, HudController:1449-1460) never tracks them, and no server script writes their Enabled (ShipwrightService:85-100). A client-local Enabled write therefore conflicts with nothing. Every close path already goes through closePanel: CloseButton, ShipwrightOpen false, AtHelm/AtCannon, CharacterRemoving, and the failed open confirm.
   PROPOSAL: Owner: luau-scripter. Add one state local and two helpers; top-level locals go from 109 to 112.

After line 170:
```lua
local _hiddenPrompts: { ProximityPrompt } = {} -- [cycle 13, #31] ShipwrightPrompts the open panel hid
```
Before closePanel:
```lua
-- [cycle 13, #31] While the panel is open, the ShipwrightPrompts' engine billboards hide on this
-- client only (the server never writes their Enabled); the close gives back exactly those it hid.
local function hideShipwrightPrompts()
	local map = workspace:FindFirstChild("Map")
	if map == nil then
		return
	end
	for _, descendant in map:GetDescendants() do
		if descendant:IsA("ProximityPrompt") and descendant.Name == PROMPT_NAME and descendant.Enabled then
			descendant.Enabled = false
			table.insert(_hiddenPrompts, descendant)
		end
	end
end

local function restoreShipwrightPrompts()
	for _, prompt in _hiddenPrompts do
		if prompt.Parent then
			prompt.Enabled = true
		end
	end
	table.clear(_hiddenPrompts)
end
```
Call `restoreShipwrightPrompts()` in closePanel after `clearPreview()`, and `hideShipwrightPrompts()` in openPanel after `screenGui.Enabled = true`. Map has 325 descendants (Edit read), so one scan per open is trivial. A prompt that streams out and back in returns as a new instance with Enabled true, and the stale entry is skipped by the Parent check.

Doc: UI Brief "M3 Shipwright UI" line 5152 ("While Enabled:") gains `; the ShipwrightPrompts are disabled on this client and restored on close (#31).`

Proof, in a play session:
- Client: with ShipwrightGui.Enabled true, both ShipwrightPrompt.Enabled read false; after CloseButton both read true, and the Counter prompt shows again at 3-5 studs.
- Server: both still read Enabled true throughout.
- A capture like ui-c10-preview-sail.png with no billboard at the panel's left edge.
5. [LOW] StarterPlayer/StarterPlayerScripts/ShipVisuals.client.luau:66-75 (constants), :219-226 (refreshPips pip creation) (#30): refreshPips creates each `PipN` Frame with only Name, LayoutOrder, BorderSizePixel, Parent, Size and colour, and no UICorner, so the pips are square (cycle-009/ui-designer.md:214-228). Every other pip in the game has a 4 px corner; Edit read today: SailGauge Pip0-2, RudderGauge PipL2..PipR2, PitchMarker and YawMarker all have UICorner (0, 4). Pip size: Ai.Health 60 / Cannon.Damage 20 gives 3 pips, each about 43 x 16 px (0.8/3 of 160 px by 0.8 of 19.8 px). 4 px suits that size. The loop bound `#pips:GetChildren()` counts only PlankPips' own children (the UIListLayout and the pips), so a UICorner under each pip does not change it.
   PROPOSAL: Owner: luau-scripter. Top-level locals go from 94 to 95. After line 75:
```lua
local PIP_CORNER = UDim.new(0, 4) -- [cycle 13, #30] the game's pip corner (HelmPanel and CannonPanel pips)
```
In refreshPips, replace lines 223-224 (`newPip.BorderSizePixel = 0` / `newPip.Parent = pips`) with:
```lua
				newPip.BorderSizePixel = 0
				local corner = Instance.new("UICorner")
				corner.Name = "PipCorner"
				corner.CornerRadius = PIP_CORNER
				corner.Parent = newPip
				newPip.Parent = pips
```
Doc: UI Brief line 5115 gains `, each with a 4 px UICorner (#30)`.

Proof: in a play session (Client), with Ai_1 present, each MastFlag.PracticeGui.PlankPips.Pip1..3 has one UICorner (0,4); a capture at the 70-stud duel shows rounded pips.
6. [LOW] ReplicatedStorage/Shared/Config/Balance.luau:369-371 (Guide.Trail.NearCameraStuds 9); StarterGui/ShipHud/GuideTrail.luau:119-121 (palette), :1437 (setSlotBand by route u), :1483-1492 (the depth gate) (#28): The buglist's guess for #28 is that the slab is a chevron "just past NearCameraStuds" near the feet, but the code argues against it. GuideTrail colours each chevron by its position along the route (GuideTrailRules.band(u, uMin, uMax), :1437, ColorSteps 6): pink-red FF3B6B at the feet, orange FF7A2F in the middle, yellow FFD24A at the target. The slab in trail-c8-step6-capstan.png is pale yellow, which is Neon FFD24A with bloom, so it sits in the target half of the route, not at the feet. Two consequences:
- Raising NearCameraStuds to 11-12 would hide the goal-end chevron exactly when the kid's back is to the goal.
- At default camera zoom (about 12.5 studs, an engine default not checked in this place) it would also hide chevrons at the avatar's own depth. That lowers the `clear` count that gates the edge arrow (OnScreenMinChevrons 2).
The cycle-8 ui-designer rated its own read "moderate" confidence (ui-designer-r2.md:127-132). The shape may not be a chevron at all, and the frame's other yellow block (centre, behind the prompt) is unexplained. No read has confirmed it since cycle 8.
   PROPOSAL: Recommendation: close #28 as accepted, with the reason recorded in the buglist FIXED/closed line. Step 6 is a walk-the-deck beat, and the trail band colour shows the shape is at the target end, so NearCameraStuds is the wrong lever. Owner: architect (decision only, no code, no Balance change).

If the architect wants proof first, the computer-player can run one optional Client read at M1 step 6 in the cycle-13 regression, with a capture:
```lua
local cam = workspace.CurrentCamera
local f = cam:FindFirstChild("GuideTrail")
local out = {}
for _, p in (f and f:GetChildren() or {}) do
	if p:IsA("BasePart") and p.Transparency == 0 and string.find(p.Name, "Mid") then
		local s, on = cam:WorldToViewportPoint(p.Position)
		table.insert(out, string.format("%s depth=%.1f color=%s on=%s", p.Name, s.Z, p.Color:ToHex(), tostring(on)))
	end
end
return table.concat(out, " | ")
```
If the nearest drawn chevron reads depth 9-12 with color ffd24a, #28 is the target-end chevron, and accepting it stands. Only a pink-red (ff3b6b) chevron at depth 9-11 would justify testing NearCameraStuds 11.

### walkthrough-tooling
Walkthrough and tooling review for cycle 13. Nothing was edited in the repo, Studio or git. Studio was used only for Edit reads and loadstring compile checks. All 31 proposed patches are byte-exact, and each FIND is unique in the current gamemaster/architecture.md. A Node check confirmed the patches apply in order: 11835 lines become 11857. They are in C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/scratchpad/c13design/patches.txt, with verify.js and the applied copy architecture.patched.md. The patched Beacon snippet, C5b chunk 1 and the steering fragment compile in Studio (loadstring).

1. Top finding (HIGH): #38 and #39 are already fixed. Cycle 12 folded both into the doc. #39's furl-on-timeout and re-raise was proven live (Charts Part A: isle 2 calls, home 3, no overshoot). The buglist and next_planned were never updated, so this cycle should close them rather than re-fix. Adding "drop the sail within N studs" would duplicate the existing chunk logic.

2. #33 (MEDIUM) is engine exclusivity, not a HudController priority. Every ship prompt is E with OnePerButton, and HudController mirrors the nearest prompt the engine has shown. The bail stand point is also 11.42 studs from HoleSlot2 and HoleSlot5 (reach 12) and only 8.17 from the aft CannonSeats (reach 8). That is why Bail water has never been clicked in cycles 9-12. The fix is doc-only: a three-way ActionButton read in step 9.3 and corrected Navigation numbers.

3. #43 (MEDIUM): the Beacon snippet gains `bounds=` (TextBounds, which is also #40's check) and prints `action=(hidden)` while the button is hidden. C7 and Part A step 8 are re-worded to match, with no HudController change.

4. #44 (MEDIUM): the C5b pin moves to GetAttributeChangedSignal("MooredAt") and is connected before the raise, so it can prove the anchor is read fresh.

5. #45: step 8 becomes "one PracticeBack within 0.5 s of added:Ai_1, in either order".

6. Other drift found:
   - M1 steps 6 and 10: CourseComplete can fire at step 5 at an agent's cadence (seen in cycles 11 and 12).
   - The steering chunk's Modes list is mis-nested. Spar mode cannot return to the buoy after FightComplete; an optional hull-frame bearing fix is included and was sign-checked against ShipMath.
   - Treasure Part A wording lags the chunk's "timeout (furled; call again)", and its ShipwrightReady timing is anchored to TreasureComplete, which the recorder does not log (use `TreasureStep:7`).
   - The MCP screen_capture does not draw BillboardGuis, which affects the PracticeGui check and #30.
   - The #32 ladder console read should be permanent in M1 step 9. Decision: keep #32 open one more call-3 run, then close it if quiet.
   - #46: add a retry-and-record rule for LeaveHelmButton.
   - DOC SYNC #40 lines in the UI Brief, Build Order step 5 and Test 5 are included.
   - The three cycle-12 renderer notes should be marked historical. They also wrongly say "Studio restart": #28 was resolved by a screen wake.
   - For #42, the 9 exact-string copy sites that must change together are listed.
1. [HIGH] gamemaster/buglist.md #38 and #39; gamemaster/state.json next_planned rows 'Tooling: fix the steering chunk's isle/home coast between calls (#39)', 'Guide follow-ups ... bugs #36-#38' and 'Bugs #32 ... and #35'; architecture.md:959-963 (cycle 12 folded bugs), 9293, 9365-9371, 9432-9443, 10650, 10702, 10718: #38 and #39 are already fixed in the architecture. Cycle 12 folded both (architecture.md:962-963, P50-P52 in cycle-012/roblox-architect.md), but the buglist and next_planned still list them as open, and the cycle-13 brief treats them as open work. #39 is proven live. The chunk now furls on an isle or home timeout and raises the sail again on the next call (9365-9371, 9432-9443). Cycle 12 Charts Part A took 2 isle calls and 3 home calls with no overshoot (computer-player-a.md:37, 58, 70), Part B session 1 took 2 isle calls (computer-player-b.md:32), and the drills' Sail step needed 1 call. #38's doc fix is in: step 1 arms the recorder (10650), step 10 expects banked=C and Banked:V (10702), and step 14 expects chestsBanked:C (10718). Only the Treasure Part A has not been run live since then (Build Order 7h did not trigger). Re-fixing #39 with 'drop sail within N studs' would duplicate or conflict with the existing furl and re-raise logic. #35 also sits in next_planned after it was fixed in cycle 12.
   PROPOSAL: Close in the buglist (move to FIXED): '#39: the steering chunk's isle/home modes centre the rudder and furl on a 45 s timeout, returning "timeout (furled; call again)", and the next call raises the sail to half (architecture Steering chunk; cycle-12 P50-P52). Proven in cycle 12 Charts Part A (isle 2 calls, home 3, no overshoot) and Part B (isle 2) — fixed cycle 12' and '#38: Treasure Part A arms the Fight recorder at step 1, and step 10 / step 14 read banked=C / "chestsBanked":C (doc) — fixed cycle 12 (doc; first live run is the next Treasure Part A)'. In next_planned, drop '(#39)' from the Tooling row, '#38' from the Guide follow-ups row (leaving #36 and R1), and '#35' from the '#32 and #35' row. No chunk code change is needed for #39. The only chunk doc change is P13 below, which adds the timeout behaviour to the Modes bullet and fixes its nesting.
2. [MEDIUM] architecture.md:10170 (Fight Navigation, the bail stand point), 10246-10248 (loss drill 9.3); HudController.client.luau:1527-1564 (nearestShownPrompt / refreshActionButton), 1939-1940; Studio template ServerStorage.ShipTemplates.Sloop: #33 is not a HudController 'Patch > Bail' priority. HudController mirrors the nearest prompt among those the engine has shown (PromptShown/PromptHidden only; 1527-1548, 1939-1940). Studio read, Edit: every ship prompt (Cannon, Climb, Bail, Stow, Bank, Ashore, and RepairPrompt on ProjectileParts.HolePatch) is KeyboardKeyCode E with Exclusivity OnePerButton, so the engine shows one E prompt at a time and makes the choice itself. The doc's geometry claim is also wrong. From (0,8,3.5), HoleSlot2 and HoleSlot5 (±10.2,3,4) are 11.42 studs away, inside RepairPrompt's reach of 12. The aft CannonSeats are 8.17 away (reach 8), which leaves a 0.17 margin against the walk chunk's 2-stud arrival tolerance: cycle 12 arrived at (1.29,8.63,3.27), 7.8 from CannonStarboard2's seat. As a result, 'Bail water' has never been clicked by computer-player in cycles 9, 10, 11 or 12.
   PROPOSAL: Doc-only (no geometry change fits: no deck point within 10 of BailHatch (0,5.5,10) is both beyond 12 of slots 2/5 and beyond 8 of the aft seats). Patches P10, P11 and P12 in the scratch patches.txt apply cleanly and are unique.
P10 FIND (10170): '  - **The bail stand point** is (0, 8, 3.5): 7.0 studs from the BailHatch and 8.2 from the nearest CannonSeat. The leg from a cannon stand point is straight. From a patch stand point, walk that slot's legs in reverse to its first leg point, then go straight to (0, 8, 3.5). The straight line from slots 1/4 crosses the fore cannon box (round 3).'
REPLACE: '  - **The bail stand point** is (0, 8, 3.5): 6.96 studs from the BailHatch (reach 10) and 8.17 from both aft CannonSeats (reach 8). The leg from a cannon stand point is straight. From a patch stand point, walk that slot's legs in reverse to its first leg point, then go straight to (0, 8, 3.5). The straight line from slots 1/4 crosses the fore cannon box (round 3).\n    - [cycle 13, bug #33] It is NOT outside every RepairPrompt: HoleSlot2 and HoleSlot5 (±10.2, 3, 4) are 11.42 studs away, inside RepairPrompt's reach of 12 (slots 1/3/4/6 are 19.2-20.1 away). Every ship prompt uses E with Exclusivity OnePerButton, so the engine shows one E prompt at a time, and ActionButton mirrors the nearest of the prompts the engine shows (HudController `nearestShownPrompt`, over PromptShown). That is how "Patch hole" at 11.1 won over "Bail water" at 6.9-7.3 in cycles 10 and 12. There is no Patch > Bail priority in HudController.\n    - The Under-way walk ends a leg within 2 studs, so an arrival can also land inside an aft CannonSeat's reach (cycle 12 call 3 stood at (1.29, 8.63, 3.27), 7.8 from CannonStarboard2's seat).'
P11 FIND (10246): '   3. **Bail.** Water stays after a patch. While `water` > 0, walk to (0, 8, 3.5) (from a patch stand point, by that slot's legs in reverse; see Navigation), check that ActionButton reads "Bail water", and click it.'
REPLACE: '   3. **Bail.** Water stays after a patch. While `water` > 0, walk to (0, 8, 3.5) (from a patch stand point, by that slot's legs in reverse; see Navigation), read ActionButton, and act on what it reads (cycle 13, bug #33):\n      - "Bail water": click it. Expect `water` to drop by 0.1, floored at 0.\n      - "Patch hole": a hole in slot 2 or 5 is open within RepairPrompt's reach (Navigation, the bail stand point). This is the engine's one-E-prompt choice, not a finding. Patch it from its own patch stand point (step 2), then walk back and read again. Bail can be isolated only while `patches=` names no slot 2 or 5.\n      - "Man cannon": the arrival landed inside an aft CannonSeat's reach. Run one more Under-way walk leg to (0, 8, 3.5) and read again.\n      - Act on the Fight snippet within one round of each read; do not stop to read source mid-drill (cycle 12 call 3 lost the bail window that way).'
P12 FIND (10247-10248): '      - Expect `water` to drop by 0.1, floored at 0.\n      - If the ship sinks before this step, report step 3 as not reached (not a failure) and go on to step 5's reads.'
REPLACE: '      - If the ship sinks before a "Bail water" click, report step 3 as not reached (not a failure) and go on to step 5's reads. Cycles 9-12 never reached it, so say which of the three reads you saw.'
Decision for #33: close as 'engine exclusivity, documented; no HudController change'. If Aiden wants Bail to win, that would be a template change (a world-builder Exclusivity or KeyCode change on RepairPrompt), which is outside a LOW batch.
3. [MEDIUM] architecture.md:10838-10843 (Beacon snippet), 10849 (its notes), 11153 (drill C7), 11258 (Charts Part A step 8); HudController.client.luau:1551-1564: #43: the Beacon snippet prints `action=` from ShipHud.ActionButton.Text even while the button is hidden. refreshActionButton hides the button when no prompt is shown and writes Text only when a prompt exists, so a hidden button keeps its last text. Drill C7 therefore missed as written (`action=⛏ Dig` with Visible=false; gamemaster-drills-7a.md:97-100, finding 1). Part A step 8 hit the same thing (cycle-012/computer-player-a.md #1: Visible=false, Text '⛏ Dig'). Separately, #40 says Beacon checks should read TextBounds, but the snippet has no TextBounds field, so #40's regression (TextBounds 0,0) is not observable through it.
   PROPOSAL: Doc-only (leave HudController untouched; this costs no local headroom). The Luau compiled in Studio Edit via loadstring (compile only).
P05 FIND (10838-10843, tabs at line starts):
return string.format("beacon=%s glyph=%s color=%s stroke=%s points=%d pointPos=%s adornee=%s maxDist=%s | take=%s | digs=%s | data=%s state=%s spot=%s | action=%s",
	tostring(b and b.Enabled), if g then g.Text else "-", if g then g.TextColor3:ToHex() else "-", tostring(s and s.Enabled),
	#points, v(pt and pt.Position), tostring(b ~= nil and pt ~= nil and b.Adornee == pt), tostring(b and b.MaxDistance),
	tostring(take and take.Enabled), table.concat(digs, " "),
	tostring(lp:GetAttribute("DataState")), tostring(lp:GetAttribute("ChartState")), tostring(lp:GetAttribute("ChartSpot")),
	if action then action.Text else "-")
REPLACE:
return string.format("beacon=%s glyph=%s bounds=%s color=%s stroke=%s points=%d pointPos=%s adornee=%s maxDist=%s | take=%s | digs=%s | data=%s state=%s spot=%s | action=%s",
	tostring(b and b.Enabled), if g then g.Text else "-", if g then string.format("%.0fx%.0f", g.TextBounds.X, g.TextBounds.Y) else "-",
	if g then g.TextColor3:ToHex() else "-", tostring(s and s.Enabled),
	#points, v(pt and pt.Position), tostring(b ~= nil and pt ~= nil and b.Adornee == pt), tostring(b and b.MaxDistance),
	tostring(take and take.Enabled), table.concat(digs, " "),
	tostring(lp:GetAttribute("DataState")), tostring(lp:GetAttribute("ChartState")), tostring(lp:GetAttribute("ChartSpot")),
	if action == nil then "-" elseif action.Visible then action.Text else "(hidden)") -- [cycle 13, bug #43] HudController keeps the last Text on hide
P06: after the line '- ChartController writes Glyph.Text only in the Open and Held states. In any other state, while `beacon=false`, `glyph=` keeps the last text, so judge a hidden beacon by `beacon=` alone.' (10849), append:
'- `bounds=` is `Glyph.TextBounds` (cycle 13, bug #40's check). While `beacon=true` and the beacon is in view, a drawn glyph reads non-zero: cycle 12 read `29x48` for the X at TextSize 48, after six takes and at the isle. `0x0` while `beacon=true` is #40's signature (a label that never laid out), a HIGH finding.\n- `action=` prints ActionButton.Text only while the button is Visible, and `(hidden)` otherwise (cycle 13, bug #43). HudController keeps the last Text when it hides the button (HudController `refreshActionButton`), so a hidden button once read a stale "⛏ Dig" (drill C7 and Part A step 8, cycle 12).'
P07 FIND (11153): '    - `action=` is not the dig text, so there is no flash of another spot's "⛏ Dig".' REPLACE: '    - `action=` reads `(hidden)` or a text that is not the dig text, so there is no flash of another spot's "⛏ Dig" (cycle 12 read the stale hidden text; bug #43).'
P08 FIND (11258): '   - Client: that spot's DigPrompt.Enabled = false, and ActionButton.Text is not the dig text.' REPLACE: '   - Client: that spot's DigPrompt.Enabled = false, and ActionButton.Visible = false, or, if it is visible, its Text is not the dig text. HudController keeps the last Text on a hidden button, so judge a hidden button by Visible alone (bug #43; cycle 12 read Visible=false with a stale "⛏ Dig").'
4. [MEDIUM] architecture.md:11083-11141 (drill C5b chunks 1 and 3), 11146 (its retry rule); BoardingService.luau:336-357 (setShipAttributeIfChanged in the 10 Hz Heartbeat): #44: C5b's pin is a RunService.Heartbeat connection. BoardingService writes MooredAt='' from its own Heartbeat at 10 Hz, and that write landed after the pin in 2 of 2 attempts, so `seen=` read `moored= anchor=false` both times (gamemaster-drills-7a.md:89-93). The refusal itself was proven, but the drill cannot show that the dig reads the anchor fresh rather than the cached MooredAt, even though C5b is on the HIGH list. The pin also connected after the raise, and chunk 3's comment says it ends 'on the next Heartbeat'.
   PROPOSAL: Pin on the attribute's own change signal, connected before the raise. The handler undoes BoardingService's write inline (Immediate signals) or right after BoardingService's Heartbeat callback (Deferred signals), before the prompt's Triggered handlers run. The chunk compiled in Studio Edit via loadstring. Lines inside the code block start with 7 spaces and then tabs, exactly as the current block does; the byte-exact text is in scratch patches.txt P01-P04.
P01 FIND (11085-11087): '       local SS = game:GetService("ServerStorage")\n       local RunService = game:GetService("RunService")\n       local CS = game:GetService("CollectionService")' REPLACE: '       local SS = game:GetService("ServerStorage")\n       local CS = game:GetService("CollectionService")'
P02 FIND (11107-11123):
       ship:SetAttribute("AnchorDown", false) -- the raise, as landingOf reads it; ShipController's own state keeps the hull held
       local pin
       pin = RunService.Heartbeat:Connect(function()
       	if SS:GetAttribute("DrillDigArm") ~= nonce or ship.Parent == nil then
       		pin:Disconnect()
       		return
       	end
       	if ship:GetAttribute("MooredAt") ~= "Isle" then
       		ship:SetAttribute("MooredAt", "Isle") -- the stale cache: BoardingService writes "" at 10 Hz, and this puts "Isle" back
       	end
       end)
       task.delay(20, function() -- a safety lower if chunk 3 never runs
       	if SS:GetAttribute("DrillDigArm") == nonce then
       		SS:SetAttribute("DrillDigArm", nil)
       		ship:SetAttribute("AnchorDown", true)
       	end
       end)
REPLACE:
       local pin
       pin = ship:GetAttributeChangedSignal("MooredAt"):Connect(function() -- [cycle 13, bug #44] was a Heartbeat pin, which lost to BoardingService's own Heartbeat write
       	if SS:GetAttribute("DrillDigArm") ~= nonce or ship.Parent == nil then
       		pin:Disconnect()
       		return
       	end
       	if ship:GetAttribute("MooredAt") ~= "Isle" then
       		ship:SetAttribute("MooredAt", "Isle") -- the stale cache: BoardingService's 10 Hz write of "" is undone on that write itself, before any prompt handler runs
       	end
       end)
       ship:SetAttribute("AnchorDown", false) -- the raise, as landingOf reads it; ShipController's own state keeps the hull held. The pin is already connected, so the first "" write is caught
       task.delay(20, function() -- a safety lower if chunk 3 never runs; it always ends the pin
       	pin:Disconnect()
       	if SS:GetAttribute("DrillDigArm") == nonce then
       		SS:SetAttribute("DrillDigArm", nil)
       		ship:SetAttribute("AnchorDown", true)
       	end
       end)
P03 FIND (11133): '       SS:SetAttribute("DrillDigArm", nil) -- disarms a Once that never fired; the pin ends on the next Heartbeat' REPLACE: '       SS:SetAttribute("DrillDigArm", nil) -- disarms a Once that never fired; the pin ends at its next MooredAt change, or at chunk 1's 20 s safety'
P04 FIND (11146): '  - If `seen=` shows an empty `moored=`, the trigger landed in the one frame before the pin undid BoardingService's write. The refusal is still right, but it proves nothing about freshness. Retry once from chunk 1. A second such read is a LOW test-transport note, not a miss.' REPLACE: '  - If `seen=` shows an empty `moored=`, the pin did not undo BoardingService's write before the trigger. The refusal is still right, but it proves nothing about freshness. Retry once from chunk 1. A second such read is a LOW test-transport note, not a miss.\n    - Cycle 12 ran a Heartbeat pin, and 2 of 2 reads were `moored=`: BoardingService's 10 Hz Heartbeat write landed after the pin's (bug #44, gamemaster-drills-7a.md finding 2). From cycle 13 the pin answers `GetAttributeChangedSignal("MooredAt")`, so it restores "Isle" on the write itself (inline under Immediate signals, at the end of BoardingService's Heartbeat callback under Deferred), before the prompt's Triggered handlers run.'
The pass line at 11143 (`seen=<UserId>@<rowSpot> moored=Isle anchor=false | now moored=Isle anchor=true`) stays. Only C5b needs to re-run.
5. [LOW] architecture.md:10235 (Fight walkthrough step 8): #45: step 8 requires `PracticeBack` to follow `added:Ai_1` with 'none before it'. The Ui_Notify remote and the ship's replication reach the client on separate channels, so their order is not fixed: cycle 12 call 3 logged `PracticeBack:nil@...378.67;added:Ai_1@...378.68`, exactly one of each (computer-player-regression.md #1).
   PROPOSAL: P09 FIND (10235): '   - Exactly one `PracticeBack` entry follows it. There is none before it, and none without a new ship (cycle 9 delta).' REPLACE: '   - Exactly one `PracticeBack` entry lies within 0.5 s of `added:Ai_1`, in either order, and there is none without a new ship (cycle 9 delta). The Ui_Notify remote and the ship's replication reach the client on different channels, so their order is not fixed: cycle 12 call 3 logged `PracticeBack:nil` 10 ms before `added:Ai_1` (bug #45).' This is the only walkthrough line that states the order. Server-side 2693 and 11574 are unaffected.
6. [LOW] architecture.md:9829 (M1 step 6) and 9864 (M1 step 10): Drift seen in both cycle 11 and cycle 12 call 3 (cycle-011/computer-player-regression.md:45-48; cycle-012/computer-player-regression.md, Route M1 steps 5-10). At a 10-25 s agent round trip, the unattended ship sails on through Gates 2, 3 and the Finish during steps 5-7, so `CourseComplete` fires at TutorialStep 5. The ship then runs into a cove arm (Speed 0 with the sail set), and step 10 is already met. The doc says only that CourseGate 'may read 2 by step 7'. Cycle 11 also found that the deck walk credits TutorialStep 6 only while under way. After the scrape, the spar chunk from the cove arm pinned 3 times and returned 'stuck' once (cycle 12).
   PROPOSAL: P22 FIND (9829): '   - The ship then runs unattended at 12 studs/s on Gate2's centre line for 40-70 s, clear of every buoy; the finish flags do not collide. It may cross Gate2 with you aboard, so `CourseGate` may read 2 by step 7.' REPLACE: the same line, plus '\n     - At an agent's 10-25 s round trip it can run on through Gate3 and the FinishGate, so `CourseComplete` may already be true at TutorialStep 5 (cycles 11 and 12 call 3; CourseService does not wait for TutorialStep). It may then run into a cove arm and stop (`Speed` 0 with the sail set; Hazards). The deck walk credits TutorialStep 6 only under way: if `Speed < 8`, go back to the helm, run the steering chunk with `MODE = "aim"`, and walk again (cycle 11).'
P23 FIND (9864): '    - Expect `CourseGate` to reach 4, and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.' REPLACE: the same line, plus '\n    - If `CourseComplete` already read true before this step (step 6's note), the climb in step 9 takes TutorialStep from 7 to 9 at once and step 10 is already met. Skip the steering: take the helm, read the Proof snippet, and go on. The Fight's step 1 then starts from rest: raise the anchor, set `SailNotch` 1, and run the spar chunk (its "Only if … Speed below 1" branch).'
7. [LOW] architecture.md:9278-9282 (steering chunk Modes list) and 9412-9413 (the chunk's rel read): Two drifts. (1) The Modes list nests spar's three sub-bullets (the 60-stud stop, 'spar reached', and 'no longer returns at FightStep >= 2') under the isle/home bullet. It also lacks the cycle-12 timeout behaviour (furl, then 'timeout (furled; call again)') and names only 'M4 Part A' although Charts Part A uses isle and home. (2) After FightComplete, CourseService aims NextGate* at the treasure chain (CompassTarget Isle), so spar mode steers toward the isle. That is why cycle 9 and cycle 12 call 3 could not sail back to re-stage the loss drill (cycle-009/computer-player-r2.md:73; cycle-012 regression Issue #2).
   PROPOSAL: P13 (doc, 9278-9282): replace those five lines with '    - `MODE = "spar"` (M2 step 1): steers at the practice buoy, whose NextGate* CourseService publishes while the fight runs. [cycle 13] From FightComplete CourseService aims NextGate* at the treasure chain (CompassTarget "Isle"), so spar mode then takes the buoy's bearing from the hull's own frame instead. A re-staged loss drill can sail back (cycle 9 and cycle 12 call 3 could not).', then the three spar sub-bullets unchanged, then '    - `MODE = "isle"` and `MODE = "home"` (M4 and Charts Part A, steps 3 and 9) steer at … with the TreasureStep.' (the current 9279 text with 'M4 Part A steps 3 and 9' changed to 'M4 and Charts Part A, steps 3 and 9'), then '      - On a 45 s timeout they centre the rudder, furl, and return "timeout (furled; call again)". The next call raises the sail to half and goes on (bug #39, fixed cycle 12). Cycle 12 Charts Part A: isle 2 calls, home 3 calls, no overshoot; Part B session 1: isle 2 calls.' (Exact FIND and REPLACE are in patches.txt P13.)
P14 (tooling; optional, drop it together with P13's [cycle 13] sentence if unwanted) FIND (9412-9413, two leading tabs):
		local rel = ship:GetAttribute("NextGateRelDeg") or 0
		if MODE == "aim" and math.abs(rel) <= 5 then
REPLACE:
		local rel = ship:GetAttribute("NextGateRelDeg") or 0
		if MODE == "spar" and lp:GetAttribute("FightComplete") == true then -- [cycle 13] NextGate* now leads the treasure chain; aim at the buoy from the hull frame (bow -Z, +X starboard, ShipMath's sign)
			local l = hull.CFrame:PointToObjectSpace(Balance.Sparring.Center)
			rel = math.deg(math.atan2(l.X, -l.Z))
		end
		if MODE == "aim" and math.abs(rel) <= 5 then
Verified in Studio Edit: the Sloop HullRoot LookVector is (0,0,-1) and the Figurehead sits at local z -34.5. ShipMath.relDeg is positive clockwise (starboard), so atan2(l.X, -l.Z) has the same sign as NextGateRelDeg. The fragment compiles (loadstring). gateDistance() for spar already uses Sparring.Center, and the M2 path (FightComplete false) is byte-unchanged.
8. [LOW] architecture.md:10657 (Treasure Part A step 3), 10692 (step 9), 10705 (step 10 Log read): The Treasure Part A wording lags the cycle-12 chunk. Step 3 says 'again on "timeout"', but the chunk now returns 'timeout (furled; call again)', which the Charts Part A (11242) words as 'any result that starts with "timeout"'. Step 10 times the ShipwrightReady toast 'after TreasureComplete', but the Fight recorder does not log TreasureComplete. It does log TreasureStep, and TutorialService sets TreasureStep=7 and TreasureComplete=true in the same tick (TutorialService.luau:309-312), with the Ui_Notify entry `ShipwrightReady:nil`.
   PROPOSAL: P15 FIND (10657): '3. **Sail to the isle.** Run the steering chunk with `MODE = "isle"`, and again on "timeout", up to 240 s in all. Expect "isle reached", `tStep ≥ 2` and `range=Isle`.' REPLACE: '3. **Sail to the isle.** Run the steering chunk with `MODE = "isle"`. Call it again on any result that starts with "timeout" (the chunk furls on a timeout and raises the sail again on the next call; bug #39), up to 240 s in all. Expect "isle reached", `tStep ≥ 2` and `range=Isle`.'
P16 FIND (10692): '   - Expect `compass=Home`. Run the steering chunk with `MODE = "home"`, and again on timeout, up to 240 s. Expect "home reached".' REPLACE: '   - Expect `compass=Home`. Run the steering chunk with `MODE = "home"`, calling it again on any result that starts with "timeout", up to 240 s. Expect "home reached".'
P17 FIND (10705): '    - Within 7 s of the bank (the 4 s delay, one TutorialService tick, replication, and the read): Client `ShipwrightBeacon.Enabled = true`. Read the Log for `toast:The Shipwright is open! 🎨` at `Shipwright.ReadyToastDelaySeconds` ± 0.5 s after TreasureComplete.' REPLACE: '    - Within 7 s of the bank (the 4 s delay, one TutorialService tick, replication, and the read): Client `ShipwrightBeacon.Enabled = true`. Read the Log for `ShipwrightReady:nil` (and `toast:The Shipwright is open! 🎨`) at `Shipwright.ReadyToastDelaySeconds` ± 0.5 s after the `TreasureStep:7` entry. The recorder does not log TreasureComplete; TutorialService sets `TreasureStep = 7` and `TreasureComplete = true` in the same tick (TutorialService:309-312).'
9. [LOW] architecture.md:8813 (Build Order Charts step 3), 8923 (step 7a), 10921 (Charts Drills header); state.json waiting_on_aiden #28: Three cycle-12 'as run' renderer notes are written in the present tense ('is asleep until Aiden restarts Studio', 'after Aiden's Studio restart'). They are also factually wrong now: #28 was resolved on 2026-09-29 by 'I turned my screen back on', and Studio painted again without a restart. A later reader could skip step 3's pre-review runtime checks, or wait for a restart that is not needed.
   PROPOSAL: Mark them historical, keep the history, and correct the cause.
P19 FIND (8813): '     - **Cycle 12 as run: the renderer note.** Studio's renderer is asleep until Aiden restarts Studio (state.json `waiting_on_aiden` #28, `studio_ui`), so no play session or capture runs before that restart.' REPLACE: '     - **Cycle 12 as run: the renderer note (historical; #28 resolved 2026-09-29).** Studio's renderer was asleep (state.json `waiting_on_aiden` #28, `studio_ui`), so no play session or capture ran until it woke. It woke without a Studio restart: Aiden turned his screen back on, and Studio painted at once. The steps below record how cycle 12 ran; a later cycle runs step 3's runtime checks before the review, as written further down.'
P20 FIND (8923): '       - Cycle 12 as run: this C-series also carries step 3's pre-review C1-C6 (step 3, the renderer note). C1-C6 run once, here, after Aiden's Studio restart.' REPLACE: '       - Cycle 12 as run (historical): this C-series also carried step 3's pre-review C1-C6 (step 3, the renderer note). C1-C6 ran once, here, after the renderer woke (#28 resolved by a screen wake, not a Studio restart).'
P21 FIND (10921): '  - Cycle 12 as run: the renderer slept until Aiden's Studio restart (state.json `waiting_on_aiden` #28), so step 3's C1-C6 run once, inside step 7a's C-series (Build Order step 3, the renderer note).' REPLACE: '  - Cycle 12 as run (historical): the renderer slept until #28 was resolved (a screen wake, not a Studio restart; state.json `waiting_on_aiden` #28), so step 3's C1-C6 ran once, inside step 7a's C-series (Build Order step 3, the renderer note).'
The other cycle-12 notes I checked stay as they are (9133-9140, 8934 budget, 'Cycle 11's Part A used about 119 calls').
10. [LOW] architecture.md:5227, 5230, 5253 (UI Brief 'Charts UI'), 8885 (Build Order Charts step 5), 8906-8909 (playtester Test 5): DOC SYNC #40. The Studio Edit read shows the as-built StarterGui.ChartBeacon.Glyph is TextScaled=false, TextSize 48, TextWrapped true, GothamBold, with one UIStroke `GlyphStroke` of Thickness 3 (Enabled false) and no UITextSizeConstraint. The Brief still says TextScaled, a 2 px stroke and 'adds a UITextSizeConstraint'. Build Order step 5 tells the ui-designer to add one, and Test 5 does not pin TextScaled false. A future ui-designer pass following the doc would bring back the bug that stopped the X drawing.
   PROPOSAL: P27 FIND (5227): '      - Size (1,1), BackgroundTransparency 1, GothamBold, TextScaled;' REPLACE: '      - Size (1,1), BackgroundTransparency 1, GothamBold, TextScaled false, TextSize 48 (cycle 12, bug #40: a TextScaled label whose Text changes while its billboard is off-screen never lays out, TextBounds 0,0, so the X never drew);'
P28 FIND (5230): '      - a UIStroke (#23262A, 2 px), Enabled false in Edit.' REPLACE: '      - a UIStroke `GlyphStroke` (#23262A, 3 px as built), Enabled false in Edit.'
P29 FIND (5253): '    - The ui-designer adds a UITextSizeConstraint (MinTextSize 14) to Glyph, as cycle 10 did for BeaconGlyph, so the audit's SMALL TEXT flag clears.' REPLACE: '    - Glyph has NO UITextSizeConstraint (cycle 12, bug #40). A UITextSizeConstraint acts only on TextScaled text, and TextSize 48 clears the audit's SMALL TEXT flag on its own. Never turn TextScaled back on for this label.'
P30 FIND (8885): '     - add a UITextSizeConstraint (MinTextSize 14) to Glyph, as cycle 10 did for BeaconGlyph. The audit's NO BACKDROP OR STROKE flag …' (the whole line; see patches.txt). REPLACE starts with '     - (as built, cycle 12 bug #40) set Glyph TextScaled false and TextSize 48, with no UITextSizeConstraint; a TextScaled label changed off-screen never lays out.', and the rest of the line is unchanged.
P31: after '       - Glyph's Edit TextColor3 is #FFFFFF, and its UIStroke is Enabled false in Edit (ChartController turns it on for the X);' (8908), add '       - Glyph is TextScaled false with TextSize 48, and has no UITextSizeConstraint (bug #40). A run-time check reads `Glyph.TextBounds`, never TextScaled (the Beacon snippet's `bounds=`);'.
This overlaps the UI lens, but these are the test and Build Order lines the brief named.
11. [LOW] architecture.md:9855 (M1 step 9) vs 11293-11297 (Charts 'Call 3' block); buglist #32: #32's console read ('BoardingService: ClimbPrompt refused (<gate>)') exists only in the cycle-12 Charts call-3 block. A later regression that runs 'as cycle 11's call 3' would drop it. The evidence so far: cycle 11 refused 3 of 4 climbs, and cycle 12 accepted 4 of 4 with the diagnostics armed and printed 0 lines (computer-player-regression.md #3). A forced-refusal drill is not practical from the client. Client reach (8) is below the server's reach plus slack (8 + ServerSlackStuds 6). After a first climb the character is aboard and out of prompt range, so the rate gate cannot be hit. Forcing the height gate needs a mid-fall teleport race.
   PROPOSAL: Decision: keep #32 open for one more regression (cycle 13's call 3), with no forced drill. Close it at cycle 13 step 7 if a second call-3 run prints 0 refused lines, as 'not reproduced across 8 climbs with diagnostics armed; the diagnostics stay, and a refused line reopens it'. To make the read permanent, P25 FIND (9855): '   - Expect `AboardShipId` set and `TutorialStep=8`.' REPLACE: the same line, plus '\n   - After each climb attempt, read get_console_output (bug #32, from cycle 12's call-3 block). An accepted climb adds no `BoardingService: ClimbPrompt refused` line. A refused one adds exactly one line, `BoardingService: ClimbPrompt refused (<gate>) for <name>`: copy it into Issues. A refusal with no line means the prompt never triggered.'
12. [LOW] architecture.md:9258 (Controls, after the HelmPanel buttons); buglist #46: #46: LeaveHelmButton ignored the first click 2 of 4 times in cycle 12 call 3. The second click always worked. The walkthrough gives no retry rule, so a player can lose rounds, or report the helm as stuck. Studio Edit read: LeaveHelmButton is a TextButton with Active true, AutoButtonColor false and Selectable true. The root cause is the ui-designer's to find (UIAnimations tween or re-layout), not the walkthrough's.
   PROPOSAL: P24 FIND (9258): '- **Rescue:** `ShipHud.ReturnButton`.' REPLACE: '- **Rescue:** `ShipHud.ReturnButton`.\n- **LeaveHelmButton** (bug #46, cycle 12): after each click, read `AtHelm` within 1 s. If it is still true, click once more and note it under Issues with the time since the last helm command. Cycle 12 call 3 saw 2 of 4 first clicks ignored; the second click always worked.' Keep #46 open for the ui-designer. The walkthrough then records the timing data needed to confirm or clear it.
13. [LOW] architecture.md:10214 (Fight step 4 capture): Fight step 4 judges PracticeGui readability (a BillboardGui, and #30's pips) from an MCP screen_capture. In cycle 12 the MCP frame drew no BillboardGuis (computer-player-a.md, Screenshots note), and in call 3 its 3D viewport was white, so no one saw PracticeGui. If #30's UICorner change lands this cycle, this step is its only visual check.
   PROPOSAL: P26 FIND (10214): '   - Take one screen_capture at dist 60..85. The PracticeGui label and pips must be readable (cycle 9 delta, pixel-sized).' REPLACE: the same line, plus '\n     - The MCP screen_capture frame has not drawn BillboardGuis (cycle 12 Part A), and in cycle 12 call 3 its 3D viewport was white. Judge PracticeGui only from a frame that shows the world, such as `T-Interactive/tools/capture-studio.ps1` (PrintWindow). Otherwise write "capture missed": that is not a failure.'
14. [LOW] architecture.md:9133 (PLAY-TEST WALKTHROUGH header); copy sites for #41/#42 at 5241, 5244, 8829, 8875, 8919, 11010, 11011, 11235, 11236 and ChartService.luau:197: The walkthrough header only names the cycle-12 run order. Cycle 13 needs its own paragraph saying what re-runs. If #42 changes the '🧰 Chart chest · 150 🟡' copy (or #41 its layout), the exact strings are asserted in 9 architecture lines plus a ChartService comment, and every one must move with it, or drills C1 and Part A step 1 will miss as written.
   PROPOSAL: P18 FIND (9133): '**Cycle 12 (Charts).** The quality gate runs "Charts walkthrough (cycle 12)" at the end of this section, in the order given by Build Order "Charts (cycle 12)" step 7:' REPLACE: '**Cycle 13 (Post-Charts LOW batch).** No walkthrough is new. The quality gate re-runs only what the batch touches, as its Build Order step 7 lists: computer-player call 3 (the unseeded M1 + Fight regression, with the Charts call-3 reads, the patched Fight steps 8 and 9.3, and the #32 ladder read), plus the Charts drills whose reads the batch changed (C1 and Part A step 1 for any ChestLabel or ObjectText copy, C5b's pin, C7's `action=`). Charts Part A runs again only if a Charts string or HudController's ActionButton code changes.\n\n' followed by the original line. For #42, if the copy becomes e.g. 'worth 150 🟡', update lines 5241, 5244, 8829, 8875, 8919, 11010, 11011, 11235 and 11236 together (each is an exact-string expectation), and run the glyph rule on any new code point.

### server-sim
Nothing here is a BLOCKER or HIGH, and none of the three items needs game code, a new remote, part or schema change this cycle.

- **#32 (ladder climb refused):** downgrade from MEDIUM to LOW and keep it open for one more regression. The cycle-12 warn lines only fire once the server receives the climb, so they cannot see a climb the engine drops before that. All refused climbs in cycles 10-11 (6 of 7) came right after AgentControl moved the swimmer from the server. All 4 cycle-12 climbs came after client movement and succeeded. The next regression adds a read-only server listener on the ladder prompts and two climbs after an AgentControl move. Close in cycle 14 if every climb succeeds, or as a test-harness artifact if the refusals show no server trigger.
- **#33 (ActionButton reads Patch, not Bail):** keep the code and fix the docs. The server checks both prompts' reach the same way. All 25 prompts use E with one shown per key, so the engine picks the one E prompt and the ActionButton mirrors it. The engine does not pick by distance alone: it chose a Patch prompt 11.1 studs away over Bail 6.9 away. At the bail stand point, the hole slots 2 and 5 are 11.42 studs away (reach 12) and the BailHatch 6.96 (reach 10). No stand point or reach change leaves more than 0.5 stud of margin, and patching first is the right order anyway. Replacement text for walkthrough step 9.3 and the "nearest shown prompt" wording (1760, 5958, 10147, 10157, 10165, 10358, 10516, 10899) is in the finding.
- **#29 (practice ship through your hull):** accept, with Risk Areas text. It is cosmetic only (the practice ship collides with no ship or character, and deals no damage). Both proposed fixes put the proven approach at risk; the tested braking variant sent 4-21% of approaches into the 90 s respawn. Avoidance goes to next_planned for M5.
- **Mirror scan:** the only code-vs-doc inconsistency is ChartController.client.luau:3. It cites ShipwrightController line numbers that are correct today but will go stale on any edit there (#31 is open on that script). Every Balance key is read somewhere, and no other comment cites line numbers.

Studio was used read-only in Edit mode (prompt properties and template geometry). Nothing was written; the only scratch files are the scan scripts under scratchpad/c13design/.
1. [MEDIUM] #32. ServerScriptService/Services/BoardingService.luau:117-122 (climbRefused) and :409-447 (onClimbPrompt). Evidence in reports/cycle-010/computer-player-regression.md #1, cycle-011/computer-player-regression.md #2 and cycle-012/computer-player-regression.md #3.: The cycle-12 diagnostics only fire after the server's Triggered handler runs. They cannot see a climb that the engine drops before Triggered: a hold the client cancelled, or a trigger the engine refused on the server side. So '0 refused lines' in cycle 12 shows only that the 4 climbs succeeded. The evidence points to a harness precondition. Every refused climb (c10: 3 of 3; c11: 3 of 4) came right after AgentControl moved the swimmer from the SERVER: teleport (PivotTo) in c10, moveTo re-issued twice in c11 (the first landed 43 studs short). All 4 cycle-12 climbs came after client-driven movement (the Under-way walk chunk, no AgentControl) and succeeded. That covered all three input paths: E held, InputHoldBegin, and the ActionButton. The template prompt is sound: E, OnePerButton, HoldDuration 0.3, reach 8, no line of sight needed, OwnerOnly. It has no competing E prompt near the ladder (read in Edit: CannonPort2 seat 12.6 studs away, BailHatch 14.5, HelmPedestal about 28). RemoteCooldowns has no ClimbPrompt entry, so Default 0.2 s applies, and that cannot refuse attempts made seconds apart.
   PROPOSAL: Decision: downgrade #32 to LOW and keep it open for ONE more regression. No game-code change. Keep the Studio-only warn lines permanently; they cost nothing live.

Add to the M1 step 9 regression, in the architecture near line 11293, this drill:
"Ladder observer (Server, read-only, armed before the first climb): for Ship_<UserId>.LadderPort.ClimbPrompt and LadderStarboard.ClimbPrompt connect PromptButtonHoldBegan, PromptButtonHoldEnded and Triggered, and log `<event>:<player>@<os.clock()>`. Climb at least 4 times: 2 after reaching the ladder water point by client movement (the Under-way walk chunk or character_navigation), and 2 after `AgentControl.moveTo(<name>, <ladder water point>, 15)` (the cycle-11 precondition). For each refused climb (AboardShipId still empty after a full hold), record: the server root distance to the ladder and root.Y - HullRoot.Y (Server); the client root distance (Client); the observer lines; and any `BoardingService: ClimbPrompt refused (<gate>)` line."

Classify each refusal as follows:
- A refused line: a server gate. Fix that gate next cycle.
- Triggered without a line: boardTo succeeded and something else moved the character. Log it as a new bug.
- HoldBegan/HoldEnded without Triggered, or no server events at all: the engine or the input dropped it, not game code.

Close rule for cycle 14: if all climbs succeed, close #32 as not reproduced. If refusals happen only after AgentControl and show no Triggered, close it as a harness artifact. Then add a luau-notes KNOWN GOTCHA: 'after AgentControl.teleport or moveTo moves a swimmer, a ProximityPrompt hold can be dropped before Triggered; reach prompt stand points by client movement.' No forced-refusal drill: the 8 warn sites were diffed in cycle-012/luau-reviewer-server.md, and forcing a gate needs a runtime state mutation, which costs more than it proves.

Risk Areas text (under MEDIUM: pathfinding onto an unanchored ship):
"LOW: ladder climb refusals (bug #32). Cycles 10-11 saw 6 of 7 refused climbs, all right after a server-driven AgentControl move. Cycle 12 saw 4 of 4 succeed after client movement. BoardingService warns (Studio only) at each of its 8 refusal gates. ReturnButton rescues a stuck swimmer after Boarding.ReturnInWaterSeconds (15 s) or ReturnMinDistance (60)."

Risk to M1-M4/Charts: none (doc and drill only).
2. [LOW] #33. StarterGui/ShipHud/HudController.client.luau:1500-1578 (nearestShownPrompt, refreshActionButton, onPromptShown). ServerScriptService/Services/HullService.luau:233-241, 334-337, 671-674. Architecture 10147, 10157, 10165, 10170, 10246, 1760, 5958, 10358, 10516, 10899; HudController header line 9.: The server side is consistent. HullService re-checks reach with prompt.MaxActivationDistance + Prompts.ServerSlackStuds (6) for both prompts, and Bail stays enabled while WaterLevel > 0. The cause is the engine. The Edit read shows all 25 ProximityPrompts use KeyboardKeyCode E with Exclusivity OnePerButton. The engine therefore shows only ONE E prompt at a time, so HudController's _shownPrompts never holds more than one entry, and its 'nearest' loop never chooses anything: the ActionButton mirrors the engine's pick. The engine's pick is not pure distance. Cycle 10 picked Patch at 11.1 studs over Bail at 6.9; cycle 12 picked Patch at 11.13 over Bail at 7.34. Geometry from the Edit read: HoleSlot2 and HoleSlot5 are 11.42 studs from the bail stand point (0,8,3.5), inside RepairPromptMaxDistance 12. BailHatch is 6.96 studs away, inside 10. Moving the stand point does not help. On the centre line, the only points with every slot more than 12 studs away and both aft CannonSeats more than 8 away lie in z 14.2-16.1, with margins of 0.3-0.5 stud. Cutting RepairPromptMaxDistance to 11 leaves a 0.42-stud margin. Both are fragile. A HudController priority rule would make the button disagree with E. Patch-before-Bail is also the right order for a kid: open holes keep refilling the water.
   PROPOSAL: Decision: keep HudController and HullService as they are (0 code, 0 parts). Align the documents.

(1) Replace Fight walkthrough step 9.3 (architecture ~10246) with:
"3. **Bail.** Water stays after a patch. While `water` > 0, walk to (0, 8, 3.5) (see Navigation) and read ActionButton. Every prompt is an E prompt with Exclusivity OnePerButton, so the engine shows one and ActionButton mirrors it. A RepairPrompt on slot 2 or 5 (11.4 studs from this point, reach 12) can outrank BailPrompt (7.0, reach 10), and patching first is intended. If it reads \"Patch hole\", click it (expect `holes` -1 and `HolePatched`) and read again. When it reads \"Bail water\", click it and expect `water` to drop by 0.1, floored at 0. If it has not read \"Bail water\" after 3 reads, report step 3 as not isolated (coverage, not a failure) and go on to step 4."

(2) Controls line 10147 becomes:
"- **E** triggers the one E prompt the engine shows. Every prompt is E with Exclusivity OnePerButton, and the engine's pick favours the camera direction, not only distance. The prompts are Man cannon, Patch hole and Bail water. `ShipHud.ActionButton` mirrors that shown prompt and holds for HoldDuration + Ui.ActionHoldPad, so E and the button always do the same thing."
Apply the same wording change ('the nearest shown prompt' -> 'the shown prompt, one per key') at 1760, 5958, 10157, 10165, 10358, 10516 and 10899. For HudController.client.luau:9, change the comment only if HudController is edited anyway for #43.

(3) Risk Areas entry:
"LOW [M2]: Patch outranks Bail (bug #33, accepted cycle 13). All prompts share E and OnePerButton, so the engine picks one per key and ActionButton mirrors it. At the bail point a slot-2/5 patch in reach often wins. Patching first is the right order: open holes keep refilling the hold. A kid who wants Bail steps aft toward the BailHatch."

Drill: the new step 9.3 itself. Risk to M1-M4/Charts: none.
3. [LOW] #29. ServerScriptService/Services/AiShipService.luau:440-495 (approach), :521-539 (patrol), :201-221 (nearestTarget). Balance.luau:451-477 (Ai.*). Evidence: reports/cycle-009/luau-reviewer-r2.md #2 (lines 357-371). Architecture Risk Areas 11568-11576; collision group decision ~1464-1467.: The practice ship can still overlap a player's hull in two cases. (a) About 1 approach in 20 (twin: 4.2-5.5%). 53 of 72 overlaps started with the AI within 90 studs, on or next to its patrol leg. At PatrolSailNotch 1 (12 studs/s, 42-stud radius) it cannot turn away in time, and approach()'s side-step and rounding branches only help from farther out. (b) patrol() steers by waypoints only, so it passes through any ship it is not duelling. The effect is visual only: AiShips collide with no ship, character or LocalCharacter (built that way to avoid shoving a standing kid overboard), no damage is applied, and DeckFollow ignores AiShips. The reviewer's two fixes each carry a real regression risk to the proven M2 approach (0 respawns in 9,000 twin runs). The brake variant of (ii) stalled 4-21% of approaches into the 90 s respawn, which is worse for a kid than a pass-through. Option (i), holding the approach while within 90 studs, was never twin-tested and changes the M2 walkthrough step 2 timing (Duel within 100 s).
   PROPOSAL: Decision: accept; no code change this cycle. Add to next_planned for M5 (Ai.MaxShips 2, OpenSea up to 8 ships): 'AI patrol avoidance: patrol steers off any ship within Ai.KeepAwayStuds, twin-tested for respawn rate before merge.'

Risk Areas text, placed after 'HIGH [M2]: the practice ship's approach':
"- **LOW [M2]: the practice ship can sail through a hull (bug #29, accepted cycle 13).** AiShips collide with no ship or character, so an overlap is visual only: no damage, no shove, and DeckFollow ignores AiShips. It happens in about 1 fight in 20 (review twin 4.2-5.5%), when you anchor on or next to its patrol leg and it is already within about 90 studs as the approach starts. At 12 studs/s and a 42-stud turn radius it cannot turn away in time. Patrol also steers by waypoints only, so it passes through any ship it is not duelling. Rejected: KeepAwayStuds braking in patrol (the twin cut overlaps to 1-2% but stalled 4-21% of approaches into the 90 s respawn), and holding the approach while within 90 studs (untested; it changes walkthrough step 2's 100 s bound). Revisit at M5, where patrol meets many ships (next_planned)."

Drill proving it stays cosmetic: the playtester's Test 8 play session (Server) reads PhysicsService:CollisionGroupsAreCollidable("AiShips", g) for g in Ships, Characters and LocalCharacter, and expects false for all three. Risk to M1-M4/Charts: none.
4. [LOW] StarterPlayer/StarterPlayerScripts/ChartController.client.luau:3: The header comment cites line numbers in another script: '(the ShipwrightController pattern, :336-348 and :894-895)'. Today they are correct (ShipwrightController.client.luau:336-348 is beaconPoint(), :894-895 sets beacon.MaxDistance and beacon.Adornee). #31 is an open ShipwrightController item, and any edit above line 336 will make the reference stale without anyone noticing. The rest of the mirror is clean: every one of the ~560 Balance keys is referenced outside Balance.luau or inside it, and every Balance.Charts key (11) is read by ChartService or ChartController. No other comment in the 38 scripts cites line numbers.
   PROPOSAL: If ChartController is touched in cycle 13 (or bundled as a comment-only change in the scripter's batch), replace line 3 with:
`-- Attachment under Terrain (the ShipwrightController pattern: beaconPoint() and its beacon.Adornee wiring), so streaming never`
Otherwise log it for the next ChartController change. No behaviour change, no local-count impact.