=== CYCLE 12 T PATCHES ===
Base: gamemaster/architecture.md at 720c09b and later (the Charts revision). There are 23 patches, in file order. Each FIND occurs exactly once in the current file (grep-checked), is copied byte for byte (LF endings, spaces before bullets), and no two FINDs overlap. Sources: the three round-1 reviews in gamemaster/reports/cycle-012/ (luau-reviewer-client.md, luau-reviewer-server.md, luau-reviewer-money.md). The new reads were checked against mirror 12a: ChartService, ChartController, BankService, BoardingService, ShipController, CourseService, Main and scripts/AgentControl.luau.

### T1 — Script Modifications, HudController: the folded ChartSpot edge (client review #1, line 5847)
<<<<<<< FIND
    - a new branch `elseif name == CARGO.ChartSpotAttribute then refilterAll() -- [cycle 12] the ForChartSpot edge`.
=======
    - the ForChartSpot edge: `elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then refilterAll() -- [cycle 12] ChartSpot: the ForChartSpot edge` (folded into the CrewShipId branch, because Selene's if_same_then_else rejects a second branch with the same body, as cycle 11 did for CompassTarget).
>>>>>>> REPLACE

### T2 — Build Order Charts step 3: the renderer note
<<<<<<< FIND
     - **Runtime checks before the review.** C3, C5 and C6 teleport with AgentControl, so first install the helpers:
=======
     - **Cycle 12 as run: the renderer note.** Studio's renderer is asleep until Aiden restarts Studio (state.json `waiting_on_aiden` #28, `studio_ui`), so no play session or capture runs before that restart.
       - The three code reviews already passed on the static code (mirror 12a, commit 720c09b, mirror-gate PASS), so step 4 did not wait for the runtime checks below. Step 4.9 and this step's mirror, gate and schema lines already ran on that tree.
       - After the restart, the Game Master works in this order:
         1. step 0a's glyph capture (client review R1), then it removes the CoreGui test labels `GM_GlyphTest`. A box for 🗺 or ⛏ is a MEDIUM:
            - the luau-scripter moves ChartController's `MAP_GLYPH` (line 16) and Content Messages ChartReady to the first fallback that renders (UI Brief, "Glyphs");
            - the world-builder does the same for the ChartPrompt ActionText, and for the four DigPrompt ActionTexts when ⛏ fails;
         2. step 1f's two captures (the world-builder's report deferred them), then steps 4b, 5 and 6 as written;
         3. the runtime checks below (the helpers, the boot read and C1-C6), together with step 7a. They run once, inside step 7a's C-series, and not as a separate session before the review.
       - Runtime findings then go through the fix loop:
         - a code change, including the glyph swap, goes to the luau-scripter, then back through the luau-reviewer (step 4's loop, until PASS), then through the mirror and mirror-gate. The playtester's affected tests and the drills the change touches run again;
         - a world change goes to the world-builder, and a visual one to the ui-designer.
     - **Runtime checks before the review.** C3, C5 and C6 teleport with AgentControl, so first install the helpers:
>>>>>>> REPLACE

### T3 — Build Order step 7a: the lettered drills and the folded step-3 run
<<<<<<< FIND
     - a. **Game Master:** install the helpers (CLAUDE.md step 6), then run drills C0-C15 on the Memory store.
=======
     - a. **Game Master:** install the helpers (CLAUDE.md step 6), then run drills C0-C15 on the Memory store.
       - The series includes the lettered drills C3b, C5b and C12a (19 drills in all) and the reviewers' added reads: the Beacon snippet, the Server prompt read and the orphan snippet, plus the compass, toast and console reads.
       - Cycle 12 as run: this C-series also carries step 3's pre-review C1-C6 (step 3, the renderer note). C1-C6 run once, here, after Aiden's Studio restart.
>>>>>>> REPLACE

### T4 — Build Order step 7a: severities, and the review loop for runtime findings
<<<<<<< FIND
       - T11's precondition (DevDayOffset cleared) holds, because C13 cleared it.
       - A missed drill is a finding for the luau-scripter.
=======
       - T11's precondition (DevDayOffset cleared) holds, because C13 cleared it.
       - A missed drill is a finding for the luau-scripter, at the severity given by the HIGH line after C15.
       - A code change from any runtime finding goes back through the luau-reviewer (step 4's loop, until PASS), then through the mirror and mirror-gate. Before step 7b, the drills the change touches and the playtester's affected tests run again.
>>>>>>> REPLACE

### T5 — PLAY-TEST WALKTHROUGH, cycle-12 header: the drill ids
<<<<<<< FIND
- the Game Master's drills C0-C15, then the treasure regression drills T1, T3, T7 and T11:
=======
- the Game Master's drills C0-C15 (with the lettered drills C3b, C5b and C12a; 19 in all), then the treasure regression drills T1, T3, T7 and T11:
>>>>>>> REPLACE

### T6 — Charts walkthrough: the Beacon snippet, the Server prompt read and the orphan snippet
<<<<<<< FIND
- `today` is `math.floor(os.time() / 86400)` plus any DevDayOffset, as in the Treasure drills.
=======
- `today` is `math.floor(os.time() / 86400)` plus any DevDayOffset, as in the Treasure drills.

Beacon snippet (Client, read-only; the drills' client reads from the cycle-12 client review, R2-R8). It prints what the client sees: the beacon and its Attachment, the take prompt, every streamed-in DigPrompt, and ActionButton.
```lua
local CS = game:GetService("CollectionService")
local lp = game:GetService("Players").LocalPlayer
local gui = lp:WaitForChild("PlayerGui")
local b = gui:FindFirstChild("ChartBeacon")
local g = b and b:FindFirstChild("Glyph")
local s = g and g:FindFirstChildOfClass("UIStroke")
local points = {}
for _, c in workspace.Terrain:GetChildren() do
	if c.Name == "ChartBeaconPoint" then table.insert(points, c) end
end
local pt = points[1]
local map = workspace:FindFirstChild("Map")
local cove = map and map:FindFirstChild("HarborCove")
local board = cove and cove:FindFirstChild("ChartBoard")
local take = board and board:FindFirstChild("Board") and board.Board:FindFirstChild("ChartPrompt")
local digs = {}
for _, m in CS:GetTagged("DigSpot") do
	local dp = m:FindFirstChild("DigPrompt")
	table.insert(digs, m.Name .. "=" .. (if dp then tostring(dp.Enabled) else "-"))
end
table.sort(digs)
local hud = gui:FindFirstChild("ShipHud")
local action = hud and hud:FindFirstChild("ActionButton")
local function v(p) return if p then string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z) else "-" end
return string.format("beacon=%s glyph=%s color=%s stroke=%s points=%d pointPos=%s adornee=%s maxDist=%s | take=%s | digs=%s | data=%s state=%s spot=%s | action=%s",
	tostring(b and b.Enabled), if g then g.Text else "-", if g then g.TextColor3:ToHex() else "-", tostring(s and s.Enabled),
	#points, v(pt and pt.Position), tostring(b ~= nil and pt ~= nil and b.Adornee == pt), tostring(b and b.MaxDistance),
	tostring(take and take.Enabled), table.concat(digs, " "),
	tostring(lp:GetAttribute("DataState")), tostring(lp:GetAttribute("ChartState")), tostring(lp:GetAttribute("ChartSpot")),
	if action then action.Text else "-")
```
- `color=` is `Glyph.TextColor3:ToHex()`, in lower case with no #. It reads `ffffff` for the map glyph and `ff3b6b` (`Charts.XColorHex`) for the X.
- `stroke=` is the Glyph's UIStroke.
- `points=` counts the `ChartBeaconPoint` Attachments under Terrain. `adornee=true` means ChartBeacon.Adornee is that Attachment.
- `take=nil` means the ChartBoard is streamed out. `digs=` lists only the mounds that are streamed in; at the isle that is all four.
- ChartController writes Glyph.Text only in the Open and Held states. In any other state, while `beacon=false`, `glyph=` keeps the last text, so judge a hidden beacon by `beacon=` alone.

Server prompt read (Server, read-only). No server script writes a prompt's Enabled, so it always reads `DigSpot1=true DigSpot2=true DigSpot3=true DigSpot4=true | take=true`. Only the client hides a prompt.
```lua
local CS = game:GetService("CollectionService")
local out = {}
for _, m in CS:GetTagged("DigSpot") do
	local dp = m:FindFirstChild("DigPrompt")
	table.insert(out, m.Name .. "=" .. (if dp then tostring(dp.Enabled) else "-"))
end
table.sort(out)
local board = workspace.Map.HarborCove:FindFirstChild("ChartBoard")
local take = board and board:FindFirstChild("Board") and board.Board:FindFirstChild("ChartPrompt")
return table.concat(out, " ") .. " | take=" .. tostring(take and take.Enabled)
```

Orphan snippet (Server, read-only; money review). It compares the number of Chest-tagged Bases under your ship with the ship's CargoCount. A carried chest stays in Workspace.Loot, so it is not under the ship.
```lua
local CS = game:GetService("CollectionService")
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
if ship == nil then return "no ship" end
local n = 0
for _, b in CS:GetTagged("Chest") do
	if b:IsDescendantOf(ship) then n += 1 end
end
return n .. "/" .. tostring(ship:GetAttribute("CargoCount"))
```
>>>>>>> REPLACE

### T7 — Drills preamble: the counts, and the folded step-3 run
<<<<<<< FIND
- The luau-scripter runs only C0 (Edit). The Game Master runs C1-C6 first, in Build Order step 3, then C0-C15 in step 7a.
=======
- The luau-scripter runs only C0 (Edit). The Game Master runs C1-C6 first, in Build Order step 3, then C0-C15 in step 7a.
  - C0-C15 includes three lettered drills from the cycle-12 code reviews (C3b, C5b and C12a), so the C-series has 19 drills.
  - The reviewers' other runtime reads sit inside C1-C8, C10, C12 and C14. They use the Beacon snippet, the Server prompt read and the orphan snippet, which follow the Chart snippet.
  - Cycle 12 as run: the renderer slept until Aiden's Studio restart (state.json `waiting_on_aiden` #28), so step 3's C1-C6 run once, inside step 7a's C-series (Build Order step 3, the renderer note).
>>>>>>> REPLACE

### T8 — Client override note: the folded edge and promptAllows (client review #1, line 10903)
<<<<<<< FIND
    - Before routing anything to the luau-scripter, script_read HudController's ChartSpot branch (`elseif name == CARGO.ChartSpotAttribute then refilterAll()`) and the ForChartSpot rule in `_cargo.filtered`. Route only a defect found there.
=======
    - Before routing anything to the luau-scripter, script_read HudController's ChartSpot edge (`elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then`) and the ForChartSpot rule in `_cargo.promptAllows` (tracked through `_cargo.filtered`). Route only a defect found there.
>>>>>>> REPLACE

### T9 — C1: the unseeded join, on both sides (client review R2)
<<<<<<< FIND
  - Client `ChartBoard.Board.ChartPrompt.Enabled = false` and `PlayerGui.ChartBeacon.Enabled = false`;
  - the console has no `ChartService:` warning.
=======
  - Client `ChartBoard.Board.ChartPrompt.Enabled = false` and `PlayerGui.ChartBeacon.Enabled = false`;
  - the console has no `ChartService:` warning;
  - the Beacon snippet reads `beacon=false`, `points=1`, `adornee=true`, `maxDist=2000` and `take=false` (client review R2);
  - the Server prompt read reads `DigSpot1=true DigSpot2=true DigSpot3=true DigSpot4=true | take=true`. Only the client hides a prompt.
>>>>>>> REPLACE

### T10 — C2: the invitation's beacon details (client review R3)
<<<<<<< FIND
  - Within 3 s, `state=Open`. On the Client, expect ChartBeacon.Enabled = true with `Glyph.Text` equal to the map glyph.
=======
  - Within 3 s, `state=Open`. On the Client, expect ChartBeacon.Enabled = true with `Glyph.Text` equal to the map glyph.
  - Once `data=Ready`, the Beacon snippet also reads `color=ffffff`, `stroke=false` and `pointPos=10.0,14.0,222.0` (`Charts.BoardBeaconPosition`). It reads `take=true`, because TreasureComplete is true (client review R3).
>>>>>>> REPLACE

### T11 — C3: the X details, the compass and the toast; new drill C3b (client review R4; server review)
<<<<<<< FIND
  - Trigger it again: another `ChartTaken:nil`, with the same spot and still Held.
=======
  - Trigger it again: another `ChartTaken:nil`, with the same spot and still Held.
  - The Beacon snippet reads `beacon=true glyph=X color=ff3b6b stroke=true`. `pointPos` equals `point=` + (0, 4, 0) within 0.1 (`Charts.XLiftStuds`; client review R4).
  - Within 2 s, the Chart snippet reads `compass=Isle` (Held, cargo 0, the ship at its berth; server review).
  - The recorder logs no `ChartReady` in the 10 s after the first take (server review). C2's toast has already fired, so this read only catches a stray toast. C6's token void proves the void itself.
- **C3b. A reset keeps the map** (decision 1; server review). Run `AgentControl.resetCharacter("<name>")` (Server).
  - Within 3 s, dev `map` holds the same `spotId` as before the reset, and `state=Held`.
  - The Beacon snippet reads `beacon=true glyph=X`. ChartController runs once per session, and ChartBeacon has ResetOnSpawn false.
  - The character now stands at HarborSpawn, and C4 starts from there.
>>>>>>> REPLACE

### T12 — C4: the beacon at Loading (client review R7)
<<<<<<< FIND
  - Take again, which logs `ChartTaken:nil`.
=======
  - The first Beacon snippet read after the Rejoin returns (client review R7):
    - if it caught `data=Loading`, it reads `beacon=false`;
    - if the Memory store had already loaded (`data=Ready`, `state=Open`), it reads `beacon=true` with the map glyph.
    - Record which `data=` it caught.
  - Take again, which logs `ChartTaken:nil`.
>>>>>>> REPLACE

### T13 — C5: prompt visibility per spot (client review R5)
<<<<<<< FIND
- **C5. Not moored.** The ship is at its berth. Teleport to today's dig stand point and trigger DigPrompt.
=======
- **C5. Not moored.** The ship is at its berth. Teleport to today's dig stand point and wait 3 s for streaming.
  - Before the trigger (client review R5):
    - the Beacon snippet's `digs=` reads `true` for today's `DigSpot<n>` (from `spot=Dig<n>`) and `false` for the other three;
    - the Server prompt read shows all four `true`.
  - Trigger DigPrompt.
>>>>>>> REPLACE

### T14 — C6 token void; the Sail step; new drill C5b; C7 re-streamed prompts (server review; client review R6)
<<<<<<< FIND
  - Rejoin with `S` (Ready): `state=Open`.
- **Sail.** Take the map, board, and sail to the isle with the steering chunk (`MODE = "isle"`). Anchor, so `moored=Isle`, and the compass reads empty.
- **C7. Wrong mound.** Teleport to the stand point of a mound that is not today's. On the Client, that DigPrompt reads Enabled = false.
=======
  - Rejoin with `S` (Ready): `state=Open`.
  - **The token void** (server review). The character still stands at the board. Run this Client chunk right after the Rejoin returns. It waits for Open and for the take prompt to show, then takes the map.
    ```lua
    local lp = game:GetService("Players").LocalPlayer
    local cove = workspace.Map:FindFirstChild("HarborCove")
    local board = cove and cove:FindFirstChild("ChartBoard")
    local prompt = board and board:FindFirstChild("Board") and board.Board:FindFirstChild("ChartPrompt")
    if prompt == nil then return "INCONCLUSIVE (board not streamed in)" end
    local function ready() return lp:GetAttribute("ChartState") == "Open" and prompt.Enabled end
    local t0 = os.clock()
    while not ready() and os.clock() - t0 < 6 do task.wait() end
    if not ready() then return "INCONCLUSIVE (not Open with the take prompt shown)" end
    task.wait(0.2)
    prompt:InputHoldBegin()
    task.wait(0.1)
    prompt:InputHoldEnd()
    return string.format("took at +%.1f s", os.clock() - t0)
    ```
    - Expect `took at +<t> s`, then `ChartTaken:nil` and `state=Held`.
    - In the recorder, no `ChartReady` follows that `ChartTaken:nil` within 10 s of the Rejoin's return. The Held state voided the token that the Open edge scheduled.
    - The take came too late to test the void if:
      - a `ChartReady` was logged before the `ChartTaken`;
      - or the chunk returned `INCONCLUSIVE`.
      - In either case, Rejoin with `S` again and run the chunk once more.
    - The Sail step carries this map.
- **Sail.** C6's last take holds the map. Board, and sail to the isle with the steering chunk (`MODE = "isle"`). Anchor, so that `moored=Isle` and the compass reads empty (`compass=`; this is the server review's read while anchored at the isle).
- **C5b. The anchor is read fresh** (decision 3; server review). The dig must refuse while the anchor is up, even while the cached `MooredAt` still says "Isle".
  - MooredAt trails AnchorDown by at most one `Boarding.AboardCheckHz` tick (0.1 s). That is shorter than any MCP round trip, so "raise the anchor and dig within the same second" cannot be timed by hand.
  - Instead, chunk 1 does two writes:
    - it raises the anchor as `BoardingService.landingOf` reads it. It writes only the ship's AnchorDown attribute; ShipController's own state keeps the hull held;
    - it pins `MooredAt` at "Isle" until chunk 3.
    - Both writes are drill-only, like C9's rename.
  - Click `HelmPanel.LeaveHelmButton`, then `AgentControl.teleport` to today's dig stand point (`spot=`) and wait 3 s. Record dev `claim` 0, `state=Held` and `cargo=0`.
  - Run three chunks back to back, with `ID` set to dev `rowSpot`:
    1. **Arm, raise and pin (Server chunk).**
       ```lua
       local SS = game:GetService("ServerStorage")
       local RunService = game:GetService("RunService")
       local CS = game:GetService("CollectionService")
       local p = game:GetService("Players"):GetPlayers()[1]
       local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
       local ID = "<rowSpot>"
       if ship == nil or ship:GetAttribute("MooredAt") ~= "Isle" or ship:GetAttribute("AnchorDown") ~= true then
       	return "INCONCLUSIVE (not anchored at the isle)"
       end
       local nonce = tostring(os.clock())
       SS:SetAttribute("DrillDigArm", nonce)
       SS:SetAttribute("DrillDigSeen", nil)
       for _, m in CS:GetTagged("DigSpot") do
       	if m:GetAttribute("DigSpotId") == ID then
       		m.DigPrompt.Triggered:Once(function(pl)
       			if SS:GetAttribute("DrillDigArm") == nonce then
       				SS:SetAttribute("DrillDigSeen", pl.UserId .. "@" .. ID .. " moored=" .. tostring(ship:GetAttribute("MooredAt"))
       					.. " anchor=" .. tostring(ship:GetAttribute("AnchorDown")))
       			end
       		end)
       	end
       end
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
       return "armed " .. nonce
       ```
    2. **Override (Client chunk):** the client override's chunk 2 (above), with the same `ID`. Today's prompt is already shown, so the chunk holds it at once.
    3. **Read, lower and disarm (Server chunk).**
       ```lua
       local SS = game:GetService("ServerStorage")
       local p = game:GetService("Players"):GetPlayers()[1]
       local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
       local seen = SS:GetAttribute("DrillDigSeen")
       SS:SetAttribute("DrillDigArm", nil) -- disarms a Once that never fired; the pin ends on the next Heartbeat
       SS:SetAttribute("DrillDigSeen", nil)
       if ship then
       	ship:SetAttribute("AnchorDown", true) -- the lower: back to ShipController's own state
       end
       task.wait(0.5) -- BoardingService recomputes MooredAt at 10 Hz
       return "seen=" .. tostring(seen) .. " | now moored=" .. tostring(ship and ship:GetAttribute("MooredAt"))
       	.. " anchor=" .. tostring(ship and ship:GetAttribute("AnchorDown"))
       ```
  - Pass:
    - chunk 3 reads `seen=<UserId>@<rowSpot> moored=Isle anchor=false | now moored=Isle anchor=true`;
    - the recorder logs `ChartAnchorFirst:nil`;
    - after 2 s, dev `claim` is 0, `state=Held` and `cargo=0`.
  - If `seen=` shows an empty `moored=`, the trigger landed in the one frame before the pin undid BoardingService's write. The refusal is still right, but it proves nothing about freshness. Retry once from chunk 1. A second such read is a LOW test-transport note, not a miss.
  - If chunk 3 reads `seen=nil`, or chunk 2 returns `INCONCLUSIVE (...)`, retry once from chunk 1. A second failure counts as a miss.
  - A `ChartDug:nil`, or a `claim` equal to today, is a HIGH miss: the dig trusted the cache. Stop the C-series and route it to the luau-scripter, because C7-C14 need `claim` 0.
  - Then continue with C7. The ship stays moored at the isle.
- **C7. Wrong mound.** Teleport to the stand point of a mound that is not today's. On the Client, that DigPrompt reads Enabled = false.
  - First, wait 3 s at the stand point (client review R6). These are the mounds as streamed after the voyage; the harbor lies about 1,000 studs away.
    - The Beacon snippet's `digs=` reads `true` only for today's `DigSpot<n>`.
    - `action=` is not the dig text, so there is no flash of another spot's "⛏ Dig".
    - The Server prompt read still shows all four `true`.
>>>>>>> REPLACE

### T15 — C8: the compass while carrying (server review)
<<<<<<< FIND
  - The snippet reads `carrying=true`.
  - Keep the chest through C9 and C10.
=======
  - The snippet reads `carrying=true`, and `compass=` is empty: Held, cargo 0, moored at the isle (server review).
  - Keep the chest through C9 and C10.
>>>>>>> REPLACE

### T16 — C10: the follow-up, the hidden beacon and the orphan read (server review; client review R7; money review)
<<<<<<< FIND
  - Dev `claim` equals today, and the recorder logs `ChartDug:nil`.
=======
  - Dev `claim` equals today, and the recorder logs `ChartDug:nil`.
  - **The follow-up** (server review). Read the Chart snippet at once after the recorder shows `ChartDug:nil`.
    - The review asks for a read within 1 s. grantChart's claim, the map's clear and the toast share one server frame, so the first read after the toast must agree.
    - Expect dev `map` absent, `dev=` holding `"claim":<today>`, and `point=nil`.
    - C11's client override is the second trigger on the same day, and it must change nothing.
  - The Beacon snippet reads `beacon=false`, and `digs=` reads `false` for all four mounds (client review R7).
  - The orphan snippet reads `1/1` (money review): the Chart chest is the one Chest Base under the ship.
>>>>>>> REPLACE

### T17 — C12: exactly one toast; new drill C12a; the Home compass (server review; money review)
<<<<<<< FIND
  - Within 2 s: `state=Open`, and the recorder logs `ChartReady:nil` within 10 s.
  - Take the map at the board: `spot=` is the row for today + 1. Teleport back to that spot's stand point.
  - Run Dev `GiveChest <name> Small <slot>` for slots 2-6, so `cargo=6`. Trigger DigPrompt.
=======
  - Within 2 s: `state=Open`. Within 10 s, the recorder logs exactly one `ChartReady:nil` (server review).
  - Take the map at the board: `spot=` is the row for today + 1. Teleport back to that spot's stand point.
  - **C12a. A failed stow with a Chart chest already aboard** (money review). The rack holds C10's Chart chest (`cargo=1`, one `chart=150/rack/ship`). This is the case the count-based undo exists for: a typeId test would find a Chart chest aboard and keep the claim.
    - Count the `BankService: chart chest not placed; claim undone` lines in get_console_output. C9 left one.
    - On the Server, rename `ServerStorage.LootModels.ChestCaptain` to `ChestCaptainOff`. Trigger DigPrompt and wait 2 s.
    - Expect:
      - dev `claim` still the C10 day (not +1), and `state=Held`;
      - `cargo=1`, with exactly one `chart=150/rack/ship`;
      - no Chart toast in the recorder (CHART_REFUSED is silent);
      - exactly one new `BankService: chart chest not placed; claim undone` line in the console, and no `BankService: chart stow errored after placing the chest; claim kept` line.
    - Rename it back to `ChestCaptain` at once, and confirm that `ServerStorage.LootModels.ChestCaptain` exists. A miss is HIGH.
  - Run Dev `GiveChest <name> Small <slot>` for slots 2-6, so `cargo=6`.
    - Within 2 s the snippet reads `compass=Home`. A full rack falls through to Home, even with the map held and the ship moored at the isle (server review).
    - Trigger DigPrompt.
>>>>>>> REPLACE

### T18 — C14: the orphan read and the whole-session console (money review; client review R8)
<<<<<<< FIND
  - Within 3 s the new ship reads `cargo=6` with `chart=150/rack/ship`, and the recorder logs `CargoSaved:nil`.
  - Stop play and clear the Dev attributes.
=======
  - Within 3 s the new ship reads `cargo=6` with `chart=150/rack/ship`, and the recorder logs `CargoSaved:nil`.
  - Then the orphan snippet reads `6/6` (money review): six rack chests are on the new ship, and there is no stray Base.
  - **Console, whole session** (client review R8). Before the stop, read get_console_output as far back as it reaches (C1 checked the boot). Expect:
    - no `ChartController:` line;
    - no `Infinite yield` that names ChartBeacon;
    - no error line from HudController;
    - only two `BankService: chart chest not placed; claim undone` lines, one from C9 and one from C12a.
  - Stop play and clear the Dev attributes.
>>>>>>> REPLACE

### T19 — The drills' HIGH-if-missed line
<<<<<<< FIND
- C5, C6, C7, C8, C9, C10, C11, C12 and C15 are HIGH if they miss.
=======
- C5, C5b, C6, C7, C8, C9, C10, C11, C12, C12a and C15 are HIGH if they miss. So are the orphan reads after C10 and C14, and a HudController error line in C14's console read.
- The following are MEDIUM if they miss, because ChartService refuses on its own and the board, the toasts and the compass still guide:
  - C3b (a kid could take the map again the same day), and C6's token void;
  - the compass reads and the toast counts;
  - the Beacon snippet's fields and `action=`;
  - a `ChartController:` assert, or an `Infinite yield` on ChartBeacon, in C14's console read.
>>>>>>> REPLACE

### T20 — Part B session 2: no second dig, and the same-UTC-day guard (money review item 6)
<<<<<<< FIND
   - With AgentControl, teleport to (6, 7.5, 222) and trigger ChartPrompt. The recorder logs `ChartDone:nil`, and `state=Done`.
   - If session 2 reads `state=Open` with `claim` 0, save-soon did not reach the store before Stop: report a MEDIUM issue.
=======
   - With AgentControl, teleport to (6, 7.5, 222) and trigger ChartPrompt. The recorder logs `ChartDone:nil`, and `state=Done`.
   - Dev `map` stays absent after that take, so no second Chart chest can be dug: onDigPrompt refuses a player who holds no map (money review, item 6).
   - Session 2's `today=` must equal the `today=` in session 1's PROOF 1 line. If the UTC day turned between the sessions, `state=Open` is correct and is not an issue. Run Part B again with the next tag.
   - If session 2 reads `state=Open` with `claim` 0 on the same UTC day, save-soon did not reach the store before Stop: report a MEDIUM issue.
>>>>>>> REPLACE

### T21 — Call 3, M1 step 9: the #32 console read, sharpened (server review)
<<<<<<< FIND
- at M1 step 9 (the ladder), copy any `BoardingService: ClimbPrompt refused (<gate>)` console line into Issues. That is bug #32's evidence. A refusal with no line means the prompt never triggered;
=======
- at M1 step 9 (the ladder), read the console after each climb (server review, bug #32):
  - a climb that puts the character back aboard adds no `BoardingService: ClimbPrompt refused` line;
  - a refused climb adds exactly one line, `BoardingService: ClimbPrompt refused (<gate>) for <name>`. Its gate is one of rate, character, sinking, owner, hullRoot, height, reach or boardTo. Copy that line into Issues: it is bug #32's evidence;
  - a refusal with no line means the prompt never triggered;
  - a refused line after a successful climb, or two lines for one press, is a finding for the luau-scripter;
>>>>>>> REPLACE

### T22 — Risk Areas, chart grant integrity: the proof list
<<<<<<< FIND
  - Proof: drills C9, C10, C11, C12 and C15, and Part B.
=======
  - Proof: drills C9, C10 (with its orphan read), C11, C12 (with C12a), C14's orphan read and C15, and Part B.
>>>>>>> REPLACE

### T23 — Risk Areas, teleporting to the X: the proof list
<<<<<<< FIND
  - Proof: C5 and C7.
=======
  - Proof: C5, C5b (the anchor read fresh while `MooredAt` is stale) and C7.
>>>>>>> REPLACE

CONCERNS
- **C3's toast check does not test the voided toast.** C3's "no ChartReady within 10 s after the take" cannot show that a pending toast was cancelled, because C2 waits for its own toast, so nothing is pending when C3 takes the map. So I kept the reviewer's read at C3 as a stray-toast check, and put the real proof in C6 (T14): a take within the 8 s after C6's Rejoin. It is MEDIUM if it misses.
- **C5b cannot be timed by hand.** "Within the same second" is too slow: MooredAt trails AnchorDown by 0.1 s. So the drill makes two drill-only server writes:
  - AnchorDown on the ship. ShipController's own `anchorDown` stays true, so the hull stays held.
  - A Heartbeat pin that holds MooredAt at "Isle".

  It also records both values at the moment of the trigger, so the evidence shows whether the stale cache was really in place. BoardingService stays MooredAt's only code writer, and C15's greps read source only. If the dig wrongly succeeds, it writes today's claim and blocks C7-C14. The drill says to stop and route it.
- **Part B already had most of the money review's reads.** Session 2 already read PeekStore `"Chart":<today>` and ChartDone. T20 adds only two things: a read that the map is absent (so no second dig can happen), and a guard for a UTC day turning between the sessions.
- **No round budget changes.** Every added read is either in the Game Master's drills, which have no round budget, or sharpens call 3's existing step-9 console read. Part A 110, Part B 60 and call 3 123 stand.
- **Summary lines still say C0-C15.** Lines 17, 71 and 972 (the header, Notes and the Cycle 12 overview) still read "C0-C15". The lettered drills fall inside that range, so I left those lines alone. The drills preamble, step 7a and the walkthrough header now name the 19 drills.
- **R5 runs at today's dig stand point (C5), not at (-380, 9, -710).** All four mounds are within about 30 studs of either point, so the same mounds are streamed in. R6 is C7's read after the voyage.
- **The client-override text at line 10864 is unchanged.** It still says "HudController's ChartSpot branch (refilterAll → applyFilter)". It quotes no code, and the folded edge is still a branch, so it stays.
- **Money review item 7 has no drill.** placeOnRack's rethrow branch cannot be drilled without a code edit, and it rests on the static read.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
