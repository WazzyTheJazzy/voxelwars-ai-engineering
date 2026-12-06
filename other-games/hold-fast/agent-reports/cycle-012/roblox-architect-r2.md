=== CYCLE 12 R2 PATCHES ===
### R1 — Messages count in the task header (finding 23: ChartDropFirst removed)
<<<<<<< FIND
the Chart chest row and 7 Messages)
=======
the Chart chest row and 6 Messages)
>>>>>>> REPLACE

### R2 — Counts: 6 Messages rows (30)
<<<<<<< FIND
and 7 Messages rows (31). Balance gains
=======
and 6 Messages rows (30). Balance gains
>>>>>>> REPLACE

### R3 — Decision 2: the undo is judged on the rack list (finding 13)
<<<<<<< FIND
The test is `CargoService.countOwnItems` before and after, not the typeId, because two chart chests can share one rack across midnight.
=======
The test is `CargoService.countRackItems` (the player's own rack list) before and after, not the typeId, because two chart chests can share one rack across midnight. Only a chest in the rack list can be banked, so a stow that threw after registering its item counts as not placed.
>>>>>>> REPLACE

### R4 — Decision 6: which refusals toast and which stay silent (findings 12, 21, 23)
<<<<<<< FIND
6. **Every refusal answers with a toast:** anchor first, put the chest down first, not saving, hold full, or today's treasure already found. A wrong mound never shows a prompt, so it needs no toast (player experience 6).
=======
6. **Every refusal the kid can fix answers with a toast:** anchor first, not saving, hold full, or today's treasure already found.
   - A carry never blocks the dig. stowChart never touches a carry, and the free-slot check covers capacity. A carrier's pickups are hidden (WhenEmptyHanded), so at the X the only prompt is Dig.
   - Three refusals stay silent:
     - a wrong mound, which never shows a prompt (player experience 6);
     - a ship that is sinking or not back yet, where the ShipSinking and ShipBack toasts already speak;
     - CHART_REFUSED, a server fault that BankService warns about. The claim is undone and the map stays held.
>>>>>>> REPLACE

### R5 — Decision 7: compass while moored at home with cargo (finding 14)
<<<<<<< FIND
     - once the chest is aboard, the map is gone and the existing rule turns the arrow Home.
=======
     - once the chest is aboard, the map is gone and the existing rule turns the arrow Home;
     - while the ship is moored at home with cargo aboard, M4's rule stands: no arrow, bank first. With an empty rack at home, the arrow points at the isle.
>>>>>>> REPLACE

### R6 — Decision 16: Part A round budget (finding 27)
<<<<<<< FIND
(round budget 95).
=======
(round budget 110).
>>>>>>> REPLACE

### R7 — Decision 16: call 2 budget (finding 27)
<<<<<<< FIND
call 2 (budget 55)
=======
call 2 (budget 60)
>>>>>>> REPLACE

### R8 — Service tree: countRackItems (finding 13)
<<<<<<< FIND
[cycle 12] the chart stow (stowChart, countOwnItems)
=======
[cycle 12] the chart stow (stowChart, countRackItems)
>>>>>>> REPLACE

### R9 — Content summary count
<<<<<<< FIND
  - 7 Messages rows (31 in all);
=======
  - 6 Messages rows (30 in all);
>>>>>>> REPLACE

### R10 — Scripts Detail: countRackItems (finding 13)
<<<<<<< FIND
- **`countOwnItems(player, typeId): number`** [cycle 12] counts the player's items of that type in any holder (`_items`). grantChart's undo compares it before and after the stow.
=======
- **`countRackItems(player, typeId): number`** [cycle 12] counts the items of that type in the player's own ship's rack list (`_shipCargo`, holder "rack").
  - grantChart's undo compares it before and after the stow.
  - Only a rack-list item can be banked. A stow that threw after `placeOnRack` registered its item therefore counts as not placed, and the claim is undone. The stray model is a server fault, and BankService warns about it.
>>>>>>> REPLACE

### R11 — Data Flow pushes: no ChartDropFirst
<<<<<<< FIND
ChartAnchorFirst, ChartDropFirst and NotSavingChart.
=======
ChartAnchorFirst and NotSavingChart.
>>>>>>> REPLACE

### R12 — Messages rows: drop ChartDropFirst; NotSavingChart copy true at both sites (findings 5, 11, 23)
<<<<<<< FIND
  30. ChartDropFirst "Put your chest down, then dig" [cycle 12] (ChartService: carrying).
  31. NotSavingChart "No map right now: your progress isn't saving" [cycle 12] (ChartService: an unsaved session, at the take and at the dig).
=======
  30. NotSavingChart "Maps are paused: your progress isn't saving" [cycle 12] (ChartService: an unsaved session, at the take and at the dig). The words are true at both sites, whether a map is held or not. There is no "carrying" row, because a carry never blocks the dig.
>>>>>>> REPLACE

### R13 — UI Brief: the stroke is for the X only (finding 24c)
<<<<<<< FIND
      - a UIStroke (#23262A, 2 px).
=======
      - a UIStroke (#23262A, 2 px), Enabled false in Edit.
        - ChartController turns it on for the X only.
        - The map glyph shows plain, like the proven ShipwrightBeacon glyph (🎨). A stroke on a colour emoji has not been tested.
>>>>>>> REPLACE

### R14 — UI Brief: 6 new rows
<<<<<<< FIND
The 7 new Messages rows use the existing Toast.
=======
The 6 new Messages rows use the existing Toast.
>>>>>>> REPLACE

### R15 — UI Brief, who does what: stroke only, colour fixed, five captures (findings 2, 24)
<<<<<<< FIND
    - The ui-designer polishes the Glyph's stroke and colour, and judges the board text on the step-4b capture from HarborSpawn and the X on the isle capture.
    - The ui-designer also checks the 7 new toasts' widths: 338 px at 14 px GothamBold, as in M4.
=======
    - The ui-designer styles the Glyph's UIStroke: colour, thickness and transparency. The stroke shows on the X only.
      - TextColor3 stays #FFFFFF, because ChartController reads it as the map colour.
      - The stroke stays Enabled false in Edit.
    - The ui-designer judges the five Build Order step-4b captures: the ChartReady toast, the board from HarborSpawn, the take prompt with ActionButton, the X, and the dig prompt with ActionButton.
    - The ui-designer also checks the 6 new toasts' widths: 338 px at 14 px GothamBold, as in M4.
>>>>>>> REPLACE

### R16 — UI Brief glyph fallbacks with U+FE0F (findings 19, 24a)
<<<<<<< FIND
Recorded fallbacks: for the map, 📜 (U+1F4DC), then no glyph; for the dig, plain "Dig".
=======
Recorded fallbacks:
      - for the map: 🗺️ (with U+FE0F), then 📜 (U+1F4DC), then no glyph;
      - for the dig: ⛏️ (U+26CF U+FE0F), then plain "Dig".
      - Both ⛏ and 🗺 default to text presentation, so step 0a draws each one alone and with U+FE0F.
>>>>>>> REPLACE

### R17 — Local headroom, measured (finding 26)
<<<<<<< FIND
It must still compile with loadstring plus 10 extra top-level locals, as in cycle 11.
=======
There are 0 declared top-level locals, but the inline tag loop keeps 4 loop locals live at top level. The peak goes from 166 to 167, so loadstring now compiles with at most +33 (measured read-only in Studio, round 2). It must still compile with loadstring plus 10 extra top-level locals, as in cycle 11.
>>>>>>> REPLACE

### R18 — Content header comment: 6 rows
<<<<<<< FIND
DailyCharts, 7 Messages rows and the Charts asserts."
=======
DailyCharts, 6 Messages rows and the Charts asserts."
>>>>>>> REPLACE

### R19 — Content Messages append: 6 rows, 25-30
<<<<<<< FIND
`Messages` appends 7 rows after NeedDoubloons, under the comment "[cycle 12] ChartService (all seven); positive words only, no 'tomorrow', no streak". The texts are in Config, Messages 25-31, with the step-0a map glyph in ChartReady.
=======
`Messages` appends 6 rows after NeedDoubloons, under the comment "[cycle 12] ChartService (all six); positive words only, no 'tomorrow', no streak". The texts are in Config, Messages 25-30, with the step-0a map glyph in ChartReady.
>>>>>>> REPLACE

### R20 — CargoService.countRackItems replaces countOwnItems (finding 13)
<<<<<<< FIND
    -- [cycle 12] The player's items of this type in any holder (grantChart's undo test).
    function CargoService.countOwnItems(player: Player, typeId: string): number
    	local count = 0
    	for _, item in _items do
    		if item.typeId == typeId and item.originUserId == player.UserId then
=======
    -- [cycle 12] The player's own rack items of this type (grantChart's undo test). Only an item in the
    -- rack list can be banked, so a stow that threw after placeOnRack registered its item counts 0.
    function CargoService.countRackItems(player: Player, typeId: string): number
    	local ship = ShipRegistry.getShip(player)
    	local list = if ship then _shipCargo[ship] else nil
    	if list == nil then
    		return 0
    	end
    	local count = 0
    	for _, item in list do
    		if item.typeId == typeId and item.holder == HOLDER_RACK then
>>>>>>> REPLACE

### R21 — grantChart comment: no carry check
<<<<<<< FIND
the mooring and the carry are checked there). Synchronous;
=======
and the mooring are checked there; a carry never blocks it). Synchronous;
>>>>>>> REPLACE

### R22 — grantChart undo: before count
<<<<<<< FIND
local before = CargoService.countOwnItems(player, typeId)
=======
local before = CargoService.countRackItems(player, typeId)
>>>>>>> REPLACE

### R23 — grantChart undo: after count
<<<<<<< FIND
if CargoService.countOwnItems(player, typeId) > before then
=======
if CargoService.countRackItems(player, typeId) > before then
>>>>>>> REPLACE

### R24 — ChartService constants: DataState instead of Carrying (findings 15, 23)
<<<<<<< FIND
`CARRYING_ATTRIBUTE = "Carrying"`;
=======
`DATA_STATE_ATTRIBUTE = "DataState"` and `DATA_UNSAVED = "Unsaved"` (the tick's map drop). There is no Carrying constant, because a carry never blocks the dig;
>>>>>>> REPLACE

### R25 — ChartService state: _warned (finding 17)
<<<<<<< FIND
local _readyToken: { [Player]: number } = {} -- the latest ChartReady toast per player; monotonic per session
=======
local _readyToken: { [Player]: number } = {} -- the latest ChartReady toast per player; monotonic per session
    local _warned: { [Player]: boolean } = {} -- one refresh warning per player (the CourseService pattern)
>>>>>>> REPLACE

### R26 — onDigPrompt: no carry check; nil or Sinking ship is silent (findings 12, 23)
<<<<<<< FIND
if player:GetAttribute(CARRYING_ATTRIBUTE) == true then -- 7) hands free
    		notify(player, "ChartDropFirst")
    		return
    	end
    	local ship = ShipRegistry.getShip(player) -- 8) anti-teleport: your own ship anchored at the isle, fresh
    	if ship == nil or ship:GetAttribute("Sinking") == true or BoardingService.landingOf(ship) ~= LANDING_ISLE then
=======
local ship = ShipRegistry.getShip(player) -- 7) anti-teleport: your own ship anchored at the isle, fresh (a carry never blocks the dig)
    	if ship == nil or ship:GetAttribute("Sinking") == true then
    		return -- silent: the ShipSinking and ShipBack toasts already speak
    	end
    	if BoardingService.landingOf(ship) ~= LANDING_ISLE then
>>>>>>> REPLACE

### R27 — onDigPrompt: renumber the grant step
<<<<<<< FIND
-- 9) canWrite, gate, free slot, claim, stow
=======
-- 8) canWrite, gate, free slot, claim, stow
>>>>>>> REPLACE

### R28 — Day tick: invite only parented players (finding 18)
<<<<<<< FIND
      - for every player in Players whose `PlayerData.get(player)` is already treasureComplete, set `_invited[player] = true`;
=======
      - for every player in Players that is still parented (`player.Parent == Players`) and whose `PlayerData.get(player)` is already treasureComplete, set `_invited[player] = true`;
>>>>>>> REPLACE

### R29 — Day tick: drop the map when Unsaved; warn once; cost note (findings 15, 16, 17)
<<<<<<< FIND
    - Then, for every player: drop `_maps[player]` when `map.day < today - Charts.MapGraceDays`, and run `pcall(refresh, player, today)`. A failure warns.
=======
    - Then, for every player:
      - drop `_maps[player]` when `map.day < today - Charts.MapGraceDays`;
      - also drop it when `player:GetAttribute(DATA_STATE_ATTRIBUTE) == DATA_UNSAVED`. Unsaved is terminal, so that map could never be dug. stateFor then gives STATE_NONE: the X goes, and the compass falls back to the M4 rules;
      - run `pcall(refresh, player, today)`. A failure warns once per player (`_warned`, the CourseService `_warnedShips` pattern).
    - Cost: stateFor makes one `PlayerData.get` deep copy per player per second while no map is held. This is kept on purpose, because the tick is the one place where every edge meets (Risk Areas, LOW).
>>>>>>> REPLACE

### R30 — clear drops _warned (finding 17)
<<<<<<< FIND
`_maps[player] = nil` and `_invited[player] = nil`;
=======
`_maps[player] = nil`, `_invited[player] = nil` and `_warned[player] = nil`;
>>>>>>> REPLACE

### R31 — Boot warnings: exact corners, board beacon check (findings 6, 20)
<<<<<<< FIND
       - `Charts.BeaconMaxStuds` below the farthest flat distance from a HarborBounds corner to any mound or to `Charts.BoardBeaconPosition`, plus `StarterPlayer.CameraMaxZoomDistance`.
=======
       - `Charts.BeaconMaxStuds` below the farthest flat distance from a corner of `Balance.World.HarborBounds` to any mound or to `Charts.BoardBeaconPosition`, plus `StarterPlayer.CameraMaxZoomDistance`.
         - The corners are the four (MinX or MaxX, MinZ or MaxZ) pairs. ArmSpanX and OutsideArmsMaxZ are ignored.
         - Expected: 1,446.6 (Dig3 to (560, 360)) + 128 = 1,574.6, so the warning stays silent at 2,000.
       - `Charts.BoardBeaconPosition` more than 2 studs (flat) from the ChartBoard's Board, or not above the ChartBoard's top. The top is the Board's sibling Frame at `Position.Y + Size.Y / 2`, which is 11. This catches a board the world-builder moved, which would leave the 🗺 floating over empty pier.
>>>>>>> REPLACE

### R32 — PlayerRemoving cleanup covers every per-player map (finding 18)
<<<<<<< FIND
to drop `_readyToken[player]` after `Charts.ReadyToastDelaySeconds + 1` s
=======
to drop `_readyToken[player]`, `_invited[player]`, `_maps[player]` and `_warned[player]` after `Charts.ReadyToastDelaySeconds + 1` s (a day tick that ran in the leave frame can re-create `_invited`)
>>>>>>> REPLACE

### R33 — CourseService header (finding 14)
<<<<<<< FIND
and shows no arrow while it is".
=======
and shows no arrow while it is, nor while it is moored at home with cargo aboard (M4's bank-first rule)".
>>>>>>> REPLACE

### R34 — CourseService clause: steps aside when bankable at home (finding 14)
<<<<<<< FIND
and cargo < Balance.Cargo.MaxSlots
=======
and cargo < Balance.Cargo.MaxSlots
    		and not (ship:GetAttribute("MooredAt") == LANDING_HARBOR and cargo > 0) -- at home with cargo: M4's rule (bank first)
>>>>>>> REPLACE

### R35 — CourseService edge case (finding 14)
<<<<<<< FIND
    - A full rack falls through to Home: bank first, and the map stays held.
=======
    - A full rack falls through to Home: bank first, and the map stays held.
    - When the ship is moored at home with cargo aboard, the clause steps aside and M4's rule shows no arrow (bank first). When it is moored at home with an empty rack, the arrow points at the isle. `LANDING_HARBOR` already exists (CourseService.luau:35).
>>>>>>> REPLACE

### R36 — ChartController MAP_GLYPH comment (finding 19)
<<<<<<< FIND
local MAP_GLYPH = "🗺" -- the Build Order step-0a capture's choice (📜, or "" when neither renders)
=======
local MAP_GLYPH = "🗺" -- the Build Order step-0a capture's choice (🗺️ or 📜, or "" when none renders)
>>>>>>> REPLACE

### R37 — ChartController: stroke reference, colour fixed (findings 2, 24c)
<<<<<<< FIND
local mapColor = glyph.TextColor3 -- the Edit colour (#FFFFFF, UI Brief)
=======
local mapColor = glyph.TextColor3 -- the Edit colour (#FFFFFF, UI Brief; the ui-designer never changes it)
  local stroke = glyph:FindFirstChildOfClass("UIStroke") -- on for the X only; the map glyph shows plain
>>>>>>> REPLACE

### R38 — ChartController: stroke off for the map glyph
<<<<<<< FIND
glyph.TextColor3 = mapColor
=======
glyph.TextColor3 = mapColor
  		if stroke then
  			stroke.Enabled = false
  		end
>>>>>>> REPLACE

### R39 — ChartController: stroke on for the X
<<<<<<< FIND
glyph.TextColor3 = xColor
=======
glyph.TextColor3 = xColor
  		if stroke then
  			stroke.Enabled = true
  		end
>>>>>>> REPLACE

### R40 — Existing interactions: ActionButton at the X (finding 23)
<<<<<<< FIND
    - ActionButton mirrors the nearest shown prompt. With the 14-stud clearance, Dig and Pick up never compete.
=======
    - ActionButton mirrors the nearest shown prompt.
      - With the 14-stud clearance, Dig and a spawn chest's Pick up never compete.
      - A carrier sees only Dig, because the pickups are WhenEmptyHanded.
      - A chest the kid drops beside the X can outrank Dig on ActionButton (Risk Areas, LOW).
>>>>>>> REPLACE

### R41 — Beacon distance (finding 29)
<<<<<<< FIND
60 studs apart, with different jobs
=======
about 95 studs apart, with different jobs
>>>>>>> REPLACE

### R42 — Unsaved session edge case (findings 5, 15)
<<<<<<< FIND
  - **Unsaved session.** The take and the dig both answer with NotSavingChart. An unsaved kid can hold no map, because the take refuses first. A map held when a session turns Unsaved mid-trip stays held, and the dig then answers NotSavingChart.
=======
  - **Unsaved session.** The take and the dig both answer with NotSavingChart ("Maps are paused: your progress isn't saving", true at both).
    - An unsaved kid can hold no map, because the take refuses first.
    - A map held when a session turns Unsaved mid-trip is dropped by the next tick, because Unsaved is terminal. The X and the Isle arrow go, and the compass falls back to the M4 rules.
>>>>>>> REPLACE

### R43 — Step 0a: draw ⛏ with U+FE0F too (findings 19, 24a)
<<<<<<< FIND
Draw 🗺 U+1F5FA (alone and with U+FE0F), 📜 U+1F4DC and ⛏ U+26CF in GothamBold
=======
Draw 🗺 U+1F5FA and ⛏ U+26CF (each alone and with U+FE0F, because both default to text presentation) and 📜 U+1F4DC in GothamBold
>>>>>>> REPLACE

### R44 — Step 0a: dig glyph choice
<<<<<<< FIND
The dig glyph is ⛏ if it renders; otherwise the ActionText is "Dig".
=======
The dig glyph is the first of ⛏ and ⛏️ that renders; otherwise the ActionText is "Dig".
>>>>>>> REPLACE

### R45 — Step 0b: row #31 in table A, header counts (finding 3)
<<<<<<< FIND
add row #31 to hold-fast-assets.md (`| 31 | DigSpot | Charts (cycle 12) | 1 | 5 box calls, 108 voxels | a 4 x 1.5 x 4 sand mound, GHOST; tagged DigSpot in the place |`);
=======
add row #31 to table A of hold-fast-assets.md: `| 31 | DigSpot | Charts (cycle 12) | 1 | 7 | a 4 x 1.5 x 4 sand mound (108 voxels), GHOST; tagged DigSpot in the place |`.
         - Table A has 6 columns. Boxes is the parts-mode count, and DigSpot.mjs prints "108 voxels → 7 parts".
         - Change the file's header to "31 voxel assets" and its check count to "(144 checks)". check-specs then reads 144/144;
>>>>>>> REPLACE

### R46 — Step 0b: which cells of row #15 (finding 3)
<<<<<<< FIND
update row #15 and ChartBoard.mjs's header comment to "cycle 12 Charts; ChartGui written by the server only". This is a comment only: ChartBoard.json is not regenerated.
=======
in row #15, replace the "Where it would go" cell with "HarborCove pier (10, 4, 222), cycle 12 Charts" and the last cell with "ChartGui written by the server only".
         - Set ChartBoard.mjs's header comment to "cycle 12 Charts; ChartGui written by the server only". This is a comment only: ChartBoard.json is not regenerated.
>>>>>>> REPLACE

### R47 — Step 1a: keep VoxelBuilder's root Model (finding 10)
<<<<<<< FIND
build it in union mode at the given CFrame, and flatten it into the Model `Workspace.Map.HarborCove.ChartBoard` (Atomic);
=======
build it in union mode at the given CFrame, with parent HarborCove.
         - Keep VoxelBuilder's root Model as the Model: it is named ChartBoard, its WorldPivot is the given CFrame, and it holds Board and Frame directly.
         - Set ModelStreamingMode Atomic. Nothing is moved out;
>>>>>>> REPLACE

### R48 — Step 2.4: stroke off in Edit
<<<<<<< FIND
with `Glyph` (TextColor3 #FFFFFF);
=======
with `Glyph` (TextColor3 #FFFFFF, its UIStroke Enabled false);
>>>>>>> REPLACE

### R49 — Step 2 verify: how the scripter checks PlayerSchema (finding 7)
<<<<<<< FIND
       - `PlayerSchema.Source` is byte-equal to the mirror's a8accf9 copy (the same length and hash);
=======
       - `#PlayerSchema.Source` equals the byte length of `gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` (unchanged since a8accf9), and a script_read of the whole script matches that file. The authoritative proof stays with the Game Master in step 3: `git diff --stat a8accf9 -- …PlayerSchema.luau` and mirror-gate (no S2 or S3);
>>>>>>> REPLACE

### R50 — Reviewer focus: countRackItems
<<<<<<< FIND
the undo is decided by `countOwnItems` before and after
=======
the undo is decided by `countRackItems` (the rack list) before and after
>>>>>>> REPLACE

### R51 — Reviewer focus: the dig's checks
<<<<<<< FIND
- the server reach, and not carrying;
=======
- the server reach (a carry is allowed; a nil or Sinking ship returns silently);
>>>>>>> REPLACE

### R52 — Reviewer focus: compass clause
<<<<<<< FIND
Isle while not moored at the isle, empty while moored there.
=======
Isle while not moored at the isle (except when moored at home with cargo aboard, where M4's no-arrow rule stands), empty while moored there.
>>>>>>> REPLACE

### R53 — Step 4b: world-target aim, five captures; step 5 stroke-only (findings 1, 2, 24)
<<<<<<< FIND
     3. Capture from HarborSpawn with the board in view, showing the 🗺 beacon and the ChartGui text. Save it as `c12-board-spawn.png`.
     4. `AgentControl.teleport` to the stand point (6, 7.5, 222) and trigger the ChartPrompt on the Client (InputHoldBegin/End). Expect `state=Held`.
     5. `AgentControl.teleport` to (-380, 9, -710), over the IsleStep. Aim with the Camera yaw snippet (T12) at the held map's mound (the Chart snippet's `mound=`), and capture the X over it. Save it as `c12-x-isle.png`. No ship is needed for this frame.
     6. Stop play and confirm that `get_studio_state` reads Edit. Clear `DevSeedJson` and confirm that no Dev attribute remains on ServerStorage. Run `scripts/Uninstall.luau` and verify that `AgentHelpers` is gone.
     7. Name both PNGs under `gamemaster/reports/cycle-012/` in the ui-designer's Task.
  5. **ui-designer:**
     - style the Glyph's stroke and colour;
     - judge the board text's readability and the X on the two PNGs;
     - check the toast widths for the 7 new rows at 14 px GothamBold against 338 px;
=======
     3. Poll the recorder each second. When it logs `ChartReady:nil` (8 ± 1 s after the join), take a screen_capture at once; the toast lasts `Ui.ToastSeconds`, 3 s. Save it as `c12-toast-ready.png`. If the recorder was armed too late, run DevHooks Rejoin with `S` and try once more.
     4. From HarborSpawn, aim at the Board with the world-target variant of the Camera yaw snippet (Charts walkthrough, after the Chart snippet), target (10, 8, 222). The Board sits about 44° right of the spawn camera's facing. Expect yawToTarget ≤ 5.
        - Capture the 🗺 beacon and the ChartGui text. Save it as `c12-board-spawn.png`.
     5. `AgentControl.teleport` to the stand point (6, 7.5, 222). Run the variant toward (10, 8, 222) again and wait 1 s.
        - Capture the engine take prompt (the map glyph, "Take map", and ObjectText "Chart chest · 150 🟡") and `ShipHud.ActionButton`. Save it as `c12-board-prompt.png`.
     6. Trigger the ChartPrompt on the Client (InputHoldBegin/End). Expect `state=Held`.
     7. `AgentControl.teleport` to (-380, 9, -710), over the IsleStep, and wait 3 s for streaming. Run the variant toward the held map's mound (the Chart snippet's `mound=`).
        - Capture the X over the mound. Save it as `c12-x-isle.png`. No ship is needed.
     8. `AgentControl.teleport` to today's dig stand point (Navigation, Charts; the snippet's `spot=`). Run the variant toward `mound=` and wait 1 s.
        - Capture the engine dig prompt and ActionButton ("⛏ Dig", or the step-0a choice) without triggering it. Save it as `c12-dig-prompt.png`.
     9. Stop play and confirm that `get_studio_state` reads Edit. Clear `DevSeedJson` and confirm that no Dev attribute remains on ServerStorage. Run `scripts/Uninstall.luau` and verify that `AgentHelpers` is gone.
     10. Name the five PNGs under `gamemaster/reports/cycle-012/` in the ui-designer's Task.
  5. **ui-designer:**
     - style the Glyph's UIStroke (colour, thickness, transparency; it shows on the X only). TextColor3 stays #FFFFFF, because ChartController reads it as the map colour, and the stroke stays Enabled false in Edit;
     - on the five PNGs, judge the ChartReady toast, the board text, the take and dig prompts with ActionButton, and the X;
     - check the toast widths for the 6 new rows at 14 px GothamBold against 338 px;
>>>>>>> REPLACE

### R54 — Test 3: 30 Messages
<<<<<<< FIND
31 Messages and 6 TreasureSteps;
=======
30 Messages and 6 TreasureSteps;
>>>>>>> REPLACE

### R55 — Test 5: stroke off in Edit
<<<<<<< FIND
Glyph's Edit TextColor3 is #FFFFFF;
=======
Glyph's Edit TextColor3 is #FFFFFF, and its UIStroke is Enabled false in Edit (ChartController turns it on for the X);
>>>>>>> REPLACE

### R56 — Step 7c: Part A budget (finding 27)
<<<<<<< FIND
     - c. **computer-player call 1: Part A.** Round budget 95, itemized as in cycle 11:
       - movement audit 2;
       - steps 0-1: 11;
       - step 2: 9;
       - steps 3-4: 7;
       - steps 5-8: 18;
       - step 9: 14;
       - steps 10-12: 16;
       - captures and console reads every 4 rounds: 12;
       - slack 6.
       - Wall clock 70 min.
=======
     - c. **computer-player call 1: Part A.** Round budget 110, itemized as in cycle 11:
       - movement audit 2;
       - steps 0-1: 11;
       - step 2: 9;
       - steps 3-4: 9. Step 3 takes 2-3 steering calls: bug #39's furl makes each 45 s call start from rest, which covers about 500 studs;
       - steps 5-8: 18;
       - step 9: 16 (2-3 steering calls home);
       - steps 10-12: 16;
       - captures and console reads every 4 rounds: 12;
       - slack 17.
       - Going over the round budget with every step completed is a note in the report, not a failure.
       - Wall clock 80 min.
>>>>>>> REPLACE

### R57 — Step 7d: the probe and its error-7 fallback (finding 8b)
<<<<<<< FIND
       - re-run the read-only DataStore probe on `HoldFastPlayer_v1_Studio_probe`, as in M3 and M4;
=======
       - re-run the read-only DataStore probe, as in M3 and M4: a `pcall` GetAsync of key `probe` on `DataStoreService:GetDataStore("HoldFastPlayer_v1_Studio_probe")`, never on HoldFastPlayer_v1. If it returns error 7, skip e and f, and the report says "persistence proven on the Memory store only";
>>>>>>> REPLACE

### R58 — Step 7e: call 2 budget (finding 27)
<<<<<<< FIND
Round budget 55 (Part A steps 0-7), wall clock 45 min.
=======
Round budget 60 (Part A steps 0-7, with step 3's 2-3 steering calls), wall clock 50 min. Going over with every step completed is a note, not a failure.
>>>>>>> REPLACE

### R59 — decisions.md list: the carry rule
<<<<<<< FIND
       - the dig's anchored-at-the-isle rule;
=======
       - the dig's anchored-at-the-isle rule, and that a carry never blocks it;
>>>>>>> REPLACE

### R60 — Hold note: 246 reserve (finding 4)
<<<<<<< FIND
from the 252 reserve);
=======
from the 246 reserve (252 before cycle 12's ChartBoard and DigSpots));
>>>>>>> REPLACE

### R61 — PROOF (1) as field checks (finding 28)
<<<<<<< FIND
the Chart snippet reads `state=Done spot= cargo=1 value=150 chart=150/rack/ship`;
=======
the Chart snippet's fields read `state=Done`, `spot=` (empty), `cargo=1`, `value=150` and `chart=150/rack/ship`. They are not adjacent in the line, so judge each field;
>>>>>>> REPLACE

### R62 — World-target variant of the Camera yaw snippet (finding 1)
<<<<<<< FIND
- `today` is `math.floor(os.time() / 86400)` plus any DevDayOffset, as in the Treasure drills.
=======
- `today` is `math.floor(os.time() / 86400)` plus any DevDayOffset, as in the Treasure drills.

Camera yaw snippet, world-target variant. It runs on the Client, for the Game Master's step-4b captures only. It is a designed test transport, so report its use.
- The M1 snippet aims at a ship-local point and needs your ship. On the isle your ship sits about 1,000 studs away and may be streamed out. This variant aims at a world point and needs no ship.
- Set `WORLD_TARGET` to the Board (10, 8, 222) or to the Chart snippet's `mound=`.
- The pass is `yawToTarget` ≤ 5 after 0.5 s.
```lua
local WORLD_TARGET = Vector3.new(10, 8, 222) -- the Board; or the Chart snippet's mound=
local cam = workspace.CurrentCamera
local focus = cam.Focus.Position
local flat = (WORLD_TARGET - focus) * Vector3.new(1, 0, 1)
if flat.Magnitude < 1 then return "at the target" end
local pitch = math.asin(-cam.CFrame.LookVector.Y)
local look = flat.Unit * math.cos(pitch) - Vector3.new(0, math.sin(pitch), 0)
cam.CFrame = CFrame.lookAt(focus - look * (cam.CFrame.Position - focus).Magnitude, focus)
task.wait(0.5)
local after = cam.CFrame.LookVector
local afterFlat = (after * Vector3.new(1, 0, 1)).Unit
return string.format("yawToTarget=%.1f pitch=%.1f", math.deg(math.acos(math.clamp(afterFlat:Dot(flat.Unit), -1, 1))),
	math.deg(math.asin(-after.Y)))
```
>>>>>>> REPLACE

### R63 — Drills header: the client override replaces forcing Enabled (finding 22)
<<<<<<< FIND
- `AgentControl` is allowed for the Game Master only. To prove a server refusal, force a hidden prompt on the Client: set its `Enabled = true`, then `InputHoldBegin`, wait HoldDuration + 0.1 s, then `InputHoldEnd`.
=======
- `AgentControl` is allowed for the Game Master only.
- **The client override** proves a server refusal at a prompt the client hides (C7, C11).
  - Never force `Enabled = true`. HudController's PromptShown path (considerPrompt → watchPrompt → applyFilter) disables a forced prompt again before a 1.5 s hold ends. `Triggered` then never reaches the server, and the drill reads like a refusal without testing one.
  - Run the override in one Client chunk:
    1. Record `old = LocalPlayer:GetAttribute("ChartSpot")`, then run `LocalPlayer:SetAttribute("ChartSpot", "<id>")`. A client write never replicates. HudController's ChartSpot branch runs refilterAll, and the prompt shows as it would for a map holder.
    2. Connect the prompt's `Triggered` and record whether it fired. Call `InputHoldBegin`, wait HoldDuration + 0.1 s, call `InputHoldEnd`, and wait 0.5 s.
    3. Restore `ChartSpot` to `old`. ChartService's setIfChanged never resends an unchanged value, so only this restore puts the client right.
  - Pass only if `Triggered` fired AND the server reads are unchanged: dev claim, state, cargo, and no Chart entry in the recorder.
  - If `Triggered` did not fire, the drill is INCONCLUSIVE, not a pass.
  - The override also proves that the server never reads ChartSpot back as authority.
>>>>>>> REPLACE

### R64 — C0: 30 Messages
<<<<<<< FIND
messages=31 types=5
=======
messages=30 types=5
>>>>>>> REPLACE

### R65 — C2: conditional beacon read (finding 25)
<<<<<<< FIND
  - Within 3 s: `state=Open`, and Client ChartBeacon.Enabled = true with `Glyph.Text` equal to the map glyph.
=======
  - Within 3 s, `state=Open`. On the Client, expect ChartBeacon.Enabled = true with `Glyph.Text` equal to the map glyph.
  - If step 0a chose no map glyph, expect ChartBeacon.Enabled = false instead; then only the ChartReady toast invites. The Game Master states the chosen case.
>>>>>>> REPLACE

### R66 — C6: the Unsaved map drop (finding 15)
<<<<<<< FIND
- **C6. Unsaved.** Run `SeedLock <UserId> -1`, then `SaveNow` ("refused"), then check `data=Unsaved`. Teleport to the board and trigger ChartPrompt.
  - The recorder logs `NotSavingChart:nil`. The map is still held from C4.
=======
- **C6. Unsaved.** Run `SeedLock <UserId> -1`, then `SaveNow` ("refused"), then check `data=Unsaved`.
  - Within 2 s the map held from C4 is dropped, because Unsaved is terminal. `state=` and `spot=` are empty, dev `map` is absent, and Client ChartBeacon.Enabled = false.
  - Teleport to the board and trigger ChartPrompt. The recorder logs `NotSavingChart:nil`, and `state=` stays empty.
>>>>>>> REPLACE

### R67 — C7: wrong mound through the client override (finding 22)
<<<<<<< FIND
- **C7. Wrong mound.** Teleport to a stand point of a mound that is not today's. On the Client, that DigPrompt reads Enabled = false. Force it.
  - After 2 s: no Chart entry in the recorder, dev `claim` 0, `state=Held`.
=======
- **C7. Wrong mound.** Teleport to the stand point of a mound that is not today's. On the Client, that DigPrompt reads Enabled = false.
  - Run the client override (above) with that mound's DigSpotId.
  - Expect `Triggered` to have fired. After 2 s: no Chart entry in the recorder, dev `claim` 0, `state=Held` and `cargo=0`.
>>>>>>> REPLACE

### R68 — C8: a carry never blocks the dig (finding 23)
<<<<<<< FIND
- **C8. Carrying.** Pick up a spawn chest at its stand point (Navigation M4), teleport to today's dig stand point, and trigger DigPrompt.
  - The recorder logs `ChartDropFirst:nil`, and dev `claim` is 0.
  - Fire `Cargo_Drop`; the chest sits on Tier3.
=======
- **C8. A carry never blocks the dig.** Pick up a spawn chest at its stand point (Navigation M4). Teleport to today's dig stand point, still carrying.
  - Client: ActionButton.Text reads the dig text, because a carrier's WhenEmptyHanded pickups are hidden.
  - The snippet reads `carrying=true`.
  - Keep the chest through C9 and C10.
>>>>>>> REPLACE

### R69 — C9: still carrying
<<<<<<< FIND
  - After 2 s: dev `claim` 0, `state=Held`, `cargo=0`, and the console shows `BankService: chart chest not placed; claim undone`.
=======
  - After 2 s: dev `claim` 0, `state=Held`, `cargo=0`, `carrying=true`, and the console shows `BankService: chart chest not placed; claim undone`.
>>>>>>> REPLACE

### R70 — C10: the grant while carrying, as field checks (findings 23, 28)
<<<<<<< FIND
- **C10. The grant.** Trigger DigPrompt.
  - Within 3 s: `state=Done spot= cargo=1 value=150 chart=150/rack/ship`, dev `claim` equals today, and the recorder logs `ChartDug:nil`.
=======
- **C10. The grant, while carrying.** Trigger DigPrompt.
  - Within 3 s, the Chart snippet's fields read `state=Done`, `spot=` (empty), `carrying=true`, `cargo=1`, `value=150` and `chart=150/rack/ship`.
  - Dev `claim` equals today, and the recorder logs `ChartDug:nil`.
>>>>>>> REPLACE

### R71 — C11: drop the chest away from the mounds; the client override (findings 9, 22)
<<<<<<< FIND
- **C11. Same day, again.**
  - Force today's DigPrompt: after 2 s nothing changes (there is no map), `cargo=1`, and `claim` is unchanged.
=======
- **C11. Same day, again.**
  - First, drop the carried chest away from the mounds. Teleport to its own ChestSpawn stand point (Navigation M4) and check that the root is more than 14 studs (flat) from every mound. Then fire `Cargo_Drop`. The chest drops under the root, so Pick up and Dig never show together in C11-C12.
  - At today's dig stand point, run the client override with dev `rowSpot`. Expect `Triggered` to have fired. After 2 s nothing changes: the server holds no map, `cargo=1`, and `claim` is unchanged.
>>>>>>> REPLACE

### R72 — C15: which mirror, and when (finding 8a)
<<<<<<< FIND
- **C15. Greps and schema** (Edit, after the mirror):
=======
- **C15. Greps and schema** (Edit, after C14's stop):
  - It reads the mirror taken before the playtester (CLAUDE.md STEP 5, the reviewed tree).
  - After it, start a fresh session for T1.
>>>>>>> REPLACE

### R73 — Part A step 0: conditional beacon read (finding 25)
<<<<<<< FIND
   - Client: `PlayerGui.ChartBeacon.Enabled = true` (the invitation).
=======
   - Client: `PlayerGui.ChartBeacon.Enabled = true` (the invitation). If step 0a chose no map glyph, expect false instead. The Game Master writes the chosen case into this step.
>>>>>>> REPLACE

### R74 — Part A step 7: field checks, quote verbatim (finding 28)
<<<<<<< FIND
the Chart snippet reads `state=Done spot= cargo=1 value=150 chart=150/rack/ship`, and `dev=` shows `"claim":<today>`;
=======
the Chart snippet's fields read `state=Done`, `spot=` (empty), `cargo=1`, `value=150` and `chart=150/rack/ship`, and `dev=` contains `"claim":<today>`. Quote the whole line verbatim;
>>>>>>> REPLACE

### R75 — Abort list: the override exception
<<<<<<< FIND
- a DigPrompt shows while `spot=` is empty;
=======
- a DigPrompt shows while `spot=` is empty (except during the Game Master's client override in C7 and C11);
>>>>>>> REPLACE

### R76 — Risk Areas, voxel budget: 246 reserve (finding 4)
<<<<<<< FIND
and a 252 reserve (254 before cycle 11's IsleLanding, 257 before cycle 9).
=======
and a 246 reserve (252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11's IsleLanding, 257 before cycle 9).
>>>>>>> REPLACE

### R77 — Risk Areas: beacon distance (finding 29)
<<<<<<< FIND
They sit 60 studs apart
=======
They sit about 95 studs apart
>>>>>>> REPLACE

### R78 — Risk Areas: local headroom, measured (finding 26)
<<<<<<< FIND
HudController adds 0 top-level locals and still compiles with +10.
=======
HudController adds 0 declared top-level locals. The inline tag loop raises the live-local peak from 166 to 167, so loadstring compiles with at most +33 (measured read-only in Studio, round 2). The +10 check still passes.
>>>>>>> REPLACE

### R79 — Risk Areas: four new LOW rows (findings 14, 16, 21, 23)
<<<<<<< FIND
- **LOW [M5, from cycle 12]: charts on more isles.**
=======
- **LOW [cycle 12]: a chest dropped beside the X.** A carrier may dig, and while carrying the only prompt at the X is Dig.
  - If the kid drops a chest within reach of a mound, its Pick up is nearer than Dig, so ActionButton reads "Pick up".
  - The engine prompt UI still offers Dig, and picking the chest back up also lets the kid dig. Accepted.
- **LOW [cycle 12]: the 1 Hz refresh cost.** stateFor makes one `PlayerData.get` deep copy per player per second while no map is held. That is cheap at 4 players. If M5's server size or M6's receipts make it grow, refresh moves to the take, dig, join, clear, DataState and day-change edges.
- **LOW [cycle 12]: a held, undug map on the way home.** A kid who takes a map, racks isle chests and sails home without digging sees the Isle arrow while under way.
  - Moored at home with cargo aboard, M4's rule stands: no arrow, bank first.
  - The map drops at leave, when the session turns Unsaved, or after `Charts.MapGraceDays`.
- **LOW [cycle 12]: a failed chart stow is silent.** CHART_REFUSED (a server fault, such as a missing LootModels chest) sends no toast. BankService warns, the claim is undone, and the map stays held (decision 6).
- **LOW [M5, from cycle 12]: charts on more isles.**
>>>>>>> REPLACE

### R80 — Mobile Checklist: 246 reserve (finding 4)
<<<<<<< FIND
including a 252 reserve (254 before cycle 11)
=======
including a 246 reserve (252 before cycle 12's ChartBoard and DigSpots, 254 before cycle 11)
>>>>>>> REPLACE

=== DECISION SUMMARY ===
Accepted:
- **1 (MEDIUM), camera aim.**
  - Added a world-target variant of the Camera yaw snippet (R62).
  - Step 4b aims with it at the Board and at `mound=`, and "(T12)" is gone (R53).
- **2 (MEDIUM), Glyph colour.** The ui-designer styles only the UIStroke, and TextColor3 stays #FFFFFF (R15, R53, R37, R55).
- **3, DigSpot asset row.**
  - Row #31 goes into table A with Boxes 7 (the verifier's generator run).
  - The header changes to "31 voxel assets" and "(144 checks)" (R45).
  - The row #15 cells are named (R46).
- **4, part reserve.** The reserve is 246 at all three sites (R60, R76, R80).
- **5 and 11, NotSavingChart copy.** The new text is "Maps are paused: your progress isn't saving", which is true at the take and at the dig (R12, R42).
- **6, boot warning corners.** The warning names the corners and the expected 1,574.6 (R31).
- **7, PlayerSchema check.** The scripter compares the length and a script_read against the mirror file. The git diff and mirror-gate stay the proof (R49).
- **8, drill C15 and step 7d.** C15 now names the mirror to read and when to run (R72). Step 7d has the error-7 fallback again (R57).
- **9, floating chest near the mounds.** Folded into C11: the chest is dropped at its own ChestSpawn stand point, more than 14 studs from every mound (R71).
- **10, ChartBoard build.** Keep VoxelBuilder's root Model; nothing is moved out (R47). This is confirmed against VoxelBuilder.luau:127-211.
- **12, sinking or missing ship.** A nil or Sinking ship at the dig is now a silent return (R26).
- **13, the undo test.**
  - `countRackItems` counts the player's own ship's `_shipCargo` list (R3, R8, R10, R20, R22, R23, R50). This is confirmed against CargoService.luau:828-847 and :373-409.
  - Rejected part: the optional `forget` of the stray item. That path is a rare server fault that BankService warns about.
- **14, compass at home.** I chose a variant of the verifier's second option.
  - Moored at home with cargo aboard, the clause steps aside and M4 shows no arrow.
  - With an empty rack at home, the Isle arrow still shows, which is useful after a take.
  - Changed in R5, R33, R34, R35, R52, plus a Risk Areas row (R79).
- **15, Unsaved mid-trip.** The tick drops the map when DataState is "Unsaved" (R24, R29). C6 was rewritten to match (R66).
- **17, repeated warnings.** A `_warned` map means one warning per player; clear and the leave cleanup reset it (R25, R29, R30, R32).
- **18, departed players in the day tick.** The day tick invites only parented players, and the delayed PlayerRemoving drop covers every per-player map (R28, R32).
- **19 and 24a, ⛏ with U+FE0F.** Both glyphs are drawn with and without U+FE0F (R43, R44, R16, R36).
- **20, moved board.** A boot warning fires when the board beacon and the Board drift apart (R31).
- **21, CHART_REFUSED.** It stays silent, now stated in decision 6 and Risk Areas (R4, R79). No new Messages row.
- **22 (HIGH), forced prompts.**
  - Confirmed in HudController.client.luau:1427-1437, :1449-1458 and :1566-1571: applyFilter disables a forced prompt again on PromptShown.
  - The drills now use the client-only ChartSpot override, and a drill without Triggered is INCONCLUSIVE (R63, R67, R71, R75).
- **23 (MEDIUM), dig while carrying.** I took the verifier's alternative, not the copy change: the check that refused a carrier's dig is dropped.
  - Reason: a carrying kid sees "⛏ Dig" on ActionButton, because only WhenEmptyHanded pickups hide. Refusing an action the screen offers breaks instant clarity.
  - The check had no security role. stowChart never touches a carry, and the free-slot check covers capacity.
  - ChartDropFirst is removed, so Messages go from 31 to 30 (R1, R2, R9, R11, R12, R14, R18, R19, R54, R64).
  - C8 now proves that ActionButton shows Dig while carrying, and C9/C10 run while carrying (R68-R70).
- **24b and 24c, captures and stroke.**
  - Three captures were added: the ChartReady toast, the take prompt with ActionButton, and the dig prompt with ActionButton. Five PNGs in all (R53).
  - The UIStroke is on for the X only, following the ShipwrightBeacon pattern (R13, R37-R39).
- **25, beacon reads.** C2 and Part A step 0 are now conditional on the step-0a glyph choice (R65, R73).
- **26, local headroom.** The measured wording (peak 167, +33) is in R17 and R78. The cycle-11 note at the M4 HudController entry is historical and stays.
  - Deferred: adding the loadstring +N method to luau-notes. It is not my file; the Game Master may route it to luau-notes.
- **27, round budgets.** Part A is 110 rounds (step 3 at 2-3 steering calls, step 9 at 16, slack 17, 80 min). Call 2 is 60 rounds. Going over with every step done is a note, not a failure (R6, R7, R56, R58).
- **28, proof wording.** Proofs are written as field checks (R61, R70, R74).
- **29, beacon distance.** Changed to "about 95 studs" (R41, R77). The Shipwright beacon is at (-55.5, 24, 290) in Balance.luau:504.

Partly accepted:
- **16, the 1 Hz refresh.** The tick stays. It is the one place where the day change, map expiry, the Unsaved drop and the invitations meet, and the cost is one deep copy per player per second. The cost is recorded in the tick bullet (R29) and in Risk Areas, with the event-driven fallback for M5/M6 (R79).

Rejected: none outright. Only the optional parts of 13 and 26 above were not taken.

Counts after R2:
- Messages 30, of which 6 new rows (25-30).
- Workspace 221, scripts 38, remotes 7.
- PlayerSchema is byte-identical, and the part reserve is 246.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
