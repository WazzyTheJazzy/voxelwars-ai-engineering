=== CYCLE 12 R3 PATCHES ===

### S1 — Line 65 note: the full glyph capture list (finding 3)
<<<<<<< FIND
  - the glyph capture and the voxel-kit task come first: author DigSpot.mjs (asset #31) and capture 🗺, 📜 and ⛏;
=======
  - the glyph capture and the voxel-kit task come first: author DigSpot.mjs (asset #31) and capture 🗺 and ⛏ (each alone and with U+FE0F) and 📜;
>>>>>>> REPLACE

### S2 — Decision 1: the Unsaved tick also drops the map (finding 5)
<<<<<<< FIND
   - A leave or a DevHooks Rejoin drops it (`ChartService.clear` in Main's leave). A character reset or a sink keeps it.
=======
   - A leave or a DevHooks Rejoin (`ChartService.clear` in Main's leave), or the 1 Hz tick when the session's DataState turns `Unsaved` (drill C6), drops it. A character reset or a sink keeps it.
>>>>>>> REPLACE

### S3 — Decision 2: placeOnRack forgets a stray (finding 15)
<<<<<<< FIND
so a stow that threw after registering its item counts as not placed.
=======
so a stow that threw after registering its item counts as not placed, and `placeOnRack` forgets that stray.
>>>>>>> REPLACE

### S4 — countRackItems contract: the stray is forgotten (finding 15)
<<<<<<< FIND
  - Only a rack-list item can be banked. A stow that threw after `placeOnRack` registered its item therefore counts as not placed, and the claim is undone. The stray model is a server fault, and BankService warns about it.
=======
  - Only a rack-list item can be banked. A stow that threw after `placeOnRack` registered its item, but before the rack list took it, therefore counts as not placed, and the claim is undone. `placeOnRack` forgets that stray (its model is destroyed and its registration dropped) and rethrows, so a later stow never lands a second chest on the same slot. BankService warns.
>>>>>>> REPLACE

### S5 — Messages note: the full map-glyph chain (finding 3)
<<<<<<< FIND
(🗺, then 📜, then none)
=======
(🗺, then 🗺️, then 📜, then none)
>>>>>>> REPLACE

### S6 — UI Brief: Glyph text constraint and the accepted audit flag (finding 7)
<<<<<<< FIND
      - The stroke stays Enabled false in Edit.
=======
      - The stroke stays Enabled false in Edit.
    - The ui-designer adds a UITextSizeConstraint (MinTextSize 14) to Glyph, as cycle 10 did for BeaconGlyph, so the audit's SMALL TEXT flag clears.
    - The step-8 audit's NO BACKDROP OR STROKE flag on ChartBeacon.Glyph is expected and accepted: the X gets its UIStroke at run time, and the map glyph shows plain. Never set TextStroke*; list the flag under VERIFICATION with this reason.
>>>>>>> REPLACE

### S7 — Connection Point trigger: M4's no-arrow case (finding 4)
<<<<<<< FIND
      - While the ship is moored there, the compass is empty.
=======
      - While the ship is moored there, the compass is empty.
      - While the ship is moored at home with cargo aboard, M4's rule stands: no arrow, bank first.
>>>>>>> REPLACE

### S8 — Local headroom: one consistent wording (finding 9)
<<<<<<< FIND
  - HudController adds 0 top-level locals: every constant goes into `CARGO`, every rule into `_cargo`, and the tag wiring is an inline loop. There are 0 declared top-level locals, but the inline tag loop keeps 4 loop locals live at top level.
=======
  - HudController adds 0 declared top-level locals: every constant goes into `CARGO`, every rule into `_cargo`, and the tag wiring is an inline loop. The inline tag loop keeps 4 loop locals live at top level.
>>>>>>> REPLACE

### S9 — countRackItems code comment (finding 15)
<<<<<<< FIND
    -- rack list can be banked, so a stow that threw after placeOnRack registered its item counts 0.
=======
    -- rack list can be banked, so a stow that threw before the rack list took its item counts 0 (placeOnRack forgets it).
>>>>>>> REPLACE

### S10 — CargoService: placeOnRack cleans up and rethrows (finding 15)
<<<<<<< FIND
- **BankService.**
  - The header adds "dailyClaims.Chart (grantChart, cycle 12)"
=======
  - `placeOnRack` [cycle 12] forgets a stray and rethrows. Replace its `if not stowInto(ship, item, slot) then forget(item) return false end` with:
    ```lua
    	local ok, stowed = pcall(stowInto, ship, item, slot)
    	if not (ok and stowed) then
    		-- [cycle 12] A stow that failed, or threw before the rack list took the item, leaves no stray: forget
    		-- destroys the model and drops the registration, so freeSlot never hands its slot to a second chest.
    		if table.find(_shipCargo[ship] or {}, item) == nil then
    			forget(item)
    		end
    		if not ok then
    			error(stowed, 0) -- re-raised for the caller's pcall (grantGift, grantChart)
    		end
    		return false
    	end
    	return true
    ```
    - A throw after the rack list took the item keeps the item. It is on the rack and can be banked, and grantChart's count test keeps the claim.
    - stowGift and devGive behave as before apart from the cleanup. For the gift, a forgotten stray makes `hasStreakItem` (which scans `_items`) false, so grantGift now undoes its claim instead of keeping it for a chest that cannot be banked.
- **BankService.**
  - The header adds "dailyClaims.Chart (grantChart, cycle 12)"
>>>>>>> REPLACE

### S11 — MAP_GLYPH comment: the full chain (finding 3)
<<<<<<< FIND
capture's choice (🗺️ or 📜, or "" when none renders)
=======
capture's choice (🗺, 🗺️ or 📜, or "" when none renders)
>>>>>>> REPLACE

### S12 — HudController edge case: one prompt per key (finding 13)
<<<<<<< FIND
      - A chest the kid drops beside the X can outrank Dig on ActionButton (Risk Areas, LOW).
=======
      - A chest the kid drops beside the X can outrank Dig on ActionButton and on the engine prompt (both are E prompts with Exclusivity OnePerButton; Risk Areas, LOW).
>>>>>>> REPLACE

### S13 — Step 0b: the exact header line (finding 8)
<<<<<<< FIND
         - Change the file's header to "31 voxel assets" and its check count to "(144 checks)". check-specs then reads 144/144;
=======
         - Replace line 1 with "# Hold Fast: the 31 voxel assets (30 added 2026-09-25; #31 DigSpot, 2026-09-28)", and in line 5 change "(140 checks)" to "(144 checks)". check-specs then reads 144/144;
>>>>>>> REPLACE

### S14 — Reviewer focus: the placeOnRack cleanup (finding 15)
<<<<<<< FIND
       - the undo is decided by `countRackItems` (the rack list) before and after, never by typeId;
=======
       - the undo is decided by `countRackItems` (the rack list) before and after, never by typeId;
       - `placeOnRack` forgets a stray that is not on the rack list and rethrows, so a stow that threw leaves no second chest on its slot;
>>>>>>> REPLACE

### S15 — Step 4b.4: capture whichever beacon step 0a chose (finding 3)
<<<<<<< FIND
        - Capture the 🗺 beacon and the ChartGui text. Save it as `c12-board-spawn.png`.
=======
        - Capture the map-glyph beacon (the step-0a choice) and the ChartGui text. If step 0a chose no map glyph, there is no beacon, so capture the ChartGui text only. Save it as `c12-board-spawn.png`.
>>>>>>> REPLACE

### S16 — Step 5 ui-designer: Glyph text constraint and the accepted audit flag (finding 7)
<<<<<<< FIND
     - style the Glyph's UIStroke (colour, thickness, transparency; it shows on the X only). TextColor3 stays #FFFFFF, because ChartController reads it as the map colour, and the stroke stays Enabled false in Edit;
=======
     - style the Glyph's UIStroke (colour, thickness, transparency; it shows on the X only). TextColor3 stays #FFFFFF, because ChartController reads it as the map colour, and the stroke stays Enabled false in Edit;
     - add a UITextSizeConstraint (MinTextSize 14) to Glyph, as cycle 10 did for BeaconGlyph. The audit's NO BACKDROP OR STROKE flag on ChartBeacon.Glyph is expected and accepted: the X gets its UIStroke at run time, and the map glyph shows plain. Never set TextStroke*; list the flag under VERIFICATION with this reason;
>>>>>>> REPLACE

### S17 — Step 7c: the correct cycle-11 budget figure (finding 6)
<<<<<<< FIND
Cycle 11's Part A used about 119 calls against 103.
=======
Cycle 11's Part A used about 119 calls against 107.
>>>>>>> REPLACE

### S18 — decisions.md: the full compass rule (finding 4)
<<<<<<< FIND
       - the compass rule (Isle until moored, empty while moored there).
=======
       - the compass rule (Isle until moored at the isle, empty while moored there, and no arrow while moored at home with cargo aboard, as in M4).
>>>>>>> REPLACE

### S19 — Client override: a server-side receipt, an enable poll, and a retry rule (findings 2, 11, 12)
<<<<<<< FIND
  - Run the override in one Client chunk:
    1. Record `old = LocalPlayer:GetAttribute("ChartSpot")`, then run `LocalPlayer:SetAttribute("ChartSpot", "<id>")`. A client write never replicates. HudController's ChartSpot branch runs refilterAll, and the prompt shows as it would for a map holder.
    2. Connect the prompt's `Triggered` and record whether it fired. Call `InputHoldBegin`, wait HoldDuration + 0.1 s, call `InputHoldEnd`, and wait 0.5 s.
    3. Restore `ChartSpot` to `old`. ChartService's setIfChanged never resends an unchanged value, so only this restore puts the client right.
  - Pass only if `Triggered` fired AND the server reads are unchanged: dev claim, state, cargo, and no Chart entry in the recorder.
  - If `Triggered` did not fire, the drill is INCONCLUSIVE, not a pass.
=======
  - The pass needs a server-side receipt. onDigPrompt refuses a wrong or missing map silently (check 4) and logs nothing, so unchanged server reads alone cannot tell a refusal from a trigger that never arrived. A client-side `Triggered` only shows that the client finished its hold.
  - Run three chunks, back to back:
    1. **Arm (Server chunk).** This puts a one-shot observer on that mound's DigPrompt. `DrillDigArm` and `DrillDigSeen` exist only in the play session's ServerStorage. No game script reads them, and they are not Dev attributes.
       ```lua
       local SS = game:GetService("ServerStorage")
       local ID = "<id>"
       local nonce = tostring(os.clock())
       SS:SetAttribute("DrillDigArm", nonce)
       SS:SetAttribute("DrillDigSeen", nil)
       for _, m in game:GetService("CollectionService"):GetTagged("DigSpot") do
       	if m:GetAttribute("DigSpotId") == ID then
       		m.DigPrompt.Triggered:Once(function(p)
       			if SS:GetAttribute("DrillDigArm") == nonce then
       				SS:SetAttribute("DrillDigSeen", p.UserId .. "@" .. ID)
       			end
       		end)
       	end
       end
       return "armed " .. nonce
       ```
    2. **Override (one Client chunk).** It sets the client-only `ChartSpot`. It then polls up to 1 s for HudController's ChartSpot branch (refilterAll → applyFilter) to re-enable the prompt, because the attribute signal may be deferred. It waits 0.2 s so the engine has shown the prompt, holds it, and restores `ChartSpot`. A client write never replicates. ChartService's setIfChanged never resends an unchanged value, so only this restore puts the client right.
       ```lua
       local lp = game:GetService("Players").LocalPlayer
       local ID = "<id>"
       local prompt = nil
       for _, m in game:GetService("CollectionService"):GetTagged("DigSpot") do
       	if m:GetAttribute("DigSpotId") == ID then prompt = m:FindFirstChild("DigPrompt") end
       end
       if prompt == nil then return "INCONCLUSIVE (mound not streamed in)" end
       local old = lp:GetAttribute("ChartSpot")
       lp:SetAttribute("ChartSpot", ID)
       local t0 = os.clock()
       while not prompt.Enabled and os.clock() - t0 < 1 do task.wait() end
       if not prompt.Enabled then
       	lp:SetAttribute("ChartSpot", old)
       	return "INCONCLUSIVE (override not applied)"
       end
       task.wait(0.2)
       local fired = false
       local conn = prompt.Triggered:Connect(function() fired = true end)
       prompt:InputHoldBegin()
       task.wait(prompt.HoldDuration + 0.1)
       prompt:InputHoldEnd()
       task.wait(0.5)
       conn:Disconnect()
       lp:SetAttribute("ChartSpot", old)
       return "clientTriggered=" .. tostring(fired)
       ```
    3. **Read and disarm (Server chunk).** Clearing `DrillDigArm` disarms a `Once` that never fired, so a later real dig cannot set `DrillDigSeen`. Both attributes end cleared.
       ```lua
       local SS = game:GetService("ServerStorage")
       local seen = SS:GetAttribute("DrillDigSeen")
       SS:SetAttribute("DrillDigArm", nil)
       SS:SetAttribute("DrillDigSeen", nil)
       return "seen=" .. tostring(seen)
       ```
  - Pass only if chunk 3 reads `seen=<UserId>@<id>` AND the server reads are unchanged: dev claim, state, cargo, and no Chart entry in the recorder. Record `clientTriggered=` as secondary evidence only.
  - The drill is INCONCLUSIVE, not a pass, if chunk 3 reads `seen=nil` or chunk 2 returns `INCONCLUSIVE (...)`.
    - Retry an INCONCLUSIVE drill once, from chunk 1. A second INCONCLUSIVE counts as a miss: HIGH for C7 and C11, recorded as a test-transport gap.
    - Before routing anything to the luau-scripter, script_read HudController's ChartSpot branch (`elseif name == CARGO.ChartSpotAttribute then refilterAll()`) and the ForChartSpot rule in `_cargo.filtered`. Route only a defect found there.
>>>>>>> REPLACE

### S20 — C7: pass on the server receipt (finding 11)
<<<<<<< FIND
  - Expect `Triggered` to have fired. After 2 s: no Chart entry in the recorder, dev `claim` 0, `state=Held` and `cargo=0`.
=======
  - Expect chunk 3 to read `seen=<UserId>@<id>`. After 2 s: no Chart entry in the recorder, dev `claim` 0, `state=Held` and `cargo=0`.
>>>>>>> REPLACE

### S21 — C8: only the spawns far from the mounds (finding 1)
<<<<<<< FIND
- **C8. A carry never blocks the dig.** Pick up a spawn chest at its stand point (Navigation M4). Teleport to today's dig stand point, still carrying.
=======
- **C8. A carry never blocks the dig.** Pick up a spawn chest whose Base is at least 30 studs (flat) from every mound, at its stand point (Navigation M4). Teleport to today's dig stand point, still carrying.
  - The allowed spawns are (±30,0), (0,−30) and (±21,−21), with Bases at (−350, −760), (−410, −760), (−380, −790), (−359, −781) and (−401, −781). With `Treasure.MaxActive` 6 of 8, at least 3 of them hold a chest.
  - Never use the (0,+30) or (±21,+21) spawns. Their stand points are 12.0-12.2 studs from a mound.
>>>>>>> REPLACE

### S22 — C11: a fallback for the 14-stud drop check (finding 1)
<<<<<<< FIND
and check that the root is more than 14 studs (flat) from every mound. Then fire `Cargo_Drop`.
=======
and check that the root is more than 14 studs (flat) from every mound. If the check fails, teleport 10 studs further from `Treasure.FacePoint` along the same line and check again. Then fire `Cargo_Drop`.
>>>>>>> REPLACE

### S23 — C11: pass on the server receipt (finding 11)
<<<<<<< FIND
run the client override with dev `rowSpot`. Expect `Triggered` to have fired.
=======
run the client override with dev `rowSpot`. Expect chunk 3 to read `seen=<UserId>@<rowSpot>`.
>>>>>>> REPLACE

### S24 — C6 joins the HIGH-if-missed list (finding 10)
<<<<<<< FIND
- C5, C7, C8, C9, C10, C11, C12 and C15 are HIGH if they miss.
=======
- C5, C6, C7, C8, C9, C10, C11, C12 and C15 are HIGH if they miss.
>>>>>>> REPLACE

### S25 — Risk row: Pick up and Dig share E with OnePerButton (finding 13)
<<<<<<< FIND
  - If the kid drops a chest within reach of a mound, its Pick up is nearer than Dig, so ActionButton reads "Pick up".
  - The engine prompt UI still offers Dig, and picking the chest back up also lets the kid dig. Accepted.
=======
  - If the kid drops a chest within reach of a mound, Pick up and Dig are both E prompts with Exclusivity OnePerButton, as every as-built prompt is. The engine prompt UI and ActionButton therefore each show only one of them, and near the chest that is usually Pick up.
  - Picking the chest back up hides Pick up (WhenEmptyHanded). Dig then shows, and the kid digs while carrying. Accepted.
>>>>>>> REPLACE

### S26 — Risk row: proof of the Unsaved drop (finding 10)
<<<<<<< FIND
  - The map drops at leave, when the session turns Unsaved, or after `Charts.MapGraceDays`.
=======
  - The map drops at leave, when the session turns Unsaved, or after `Charts.MapGraceDays`. Proof of the Unsaved drop: C6 (HIGH if it misses).
>>>>>>> REPLACE

### S27 — New Risk LOW: digging while carrying with one free slot (finding 14)
<<<<<<< FIND
- **LOW [cycle 12]: a failed chart stow is silent.**
=======
- **LOW [cycle 12]: digging while carrying with one free slot.** The Chart chest takes the last slot, because freeSlot counts only the rack list.
  - After that the carried isle chest cannot be stowed. The hatch and a drop on the deck both answer RackFull and keep it carried. After a bank at home it is outside `Cargo.MaxStowFromPickupStuds` (250) of its isle pickup point.
  - The kid keeps the 150 Chart chest and in practice leaves the carried one behind (it can be a 400 Gilded chest). The claim and the economy are intact.
  - Accepted: it is the same trap as picking up a chest with a full rack in M4. No carrying refusal is added back, because decision 6 keeps a carry from ever blocking the dig.
- **LOW [cycle 12]: a failed chart stow is silent.**
>>>>>>> REPLACE

=== DECISION SUMMARY ===
All 15 findings were checked against arch_c12r2.md, the mirror (HudController.client.luau, CargoService.luau, BankService.luau), ui-designer.md, cycle-011/computer-player-a.md and hold-fast-assets.md. I agree with all 15 and folded every one. I rejected none.

- **F1 (MEDIUM), S21 and S22.** Confirmed from the spawn grid at (-380+dx, -760+dz) and FacePoint (-380, -713):
  - the (0,+30) stand point (-380, -725) is 12.04 from Dig1 and Dig2;
  - the (+21,+21) and (-21,+21) stand points are 12.16 from Dig4 and Dig3;
  - the five allowed spawns are 38.6 or more from every mound, and their stand points are 33.8 or more.
  - C8 now names the Bases in world coordinates. C11 keeps the fallback, although with an allowed spawn it never fires.
- **F2, F11 and F12, merged into S19, S20 and S23.**
  - The as-built applyFilter re-enables only prompts in `_hiddenPrompts` (lines 1427-1437), so a same-chunk InputHoldBegin can hit a disabled prompt. I used F12's form (poll up to 1 s, then wait 0.2 s) over F2's fixed 0.2 s wait, because it is stronger.
  - F11 is right: a silent refusal at check 4 and a trigger that never arrived look the same. A server-side `Triggered:Once` observer with a nonce is now the pass condition.
  - I named the attributes `DrillDigArm` and `DrillDigSeen` instead of `Dev*`, because `Dev*` means "Edit-only test attributes that PlayerData reads" (line 1150). Chunk 3 clears both, so every "no Dev attribute" check is unaffected.
  - F2(b) is in as written: retry once; a second INCONCLUSIVE is a HIGH miss recorded as a transport gap; check HudController's ChartSpot branch before routing.
- **F3 (LOW), S1, S5, S15 and S11.** Also fixed the ChartController `MAP_GLYPH` comment, which left out plain 🗺.
- **F4 (LOW), S7 and S18.**
- **F5 (LOW), S2.**
- **F6 (LOW), S17.** The source says "~119 tool calls / 107 budgeted".
- **F7 (LOW), S6 and S16.** Confirmed from the audit code in ui-designer.md: TextScaled with no constraint gives SMALL TEXT 0, and BackgroundTransparency 1 with no text stroke gives NO BACKDROP OR STROKE.
- **F8 (LOW), S13.** Line 1 and line 5 match the file's current text.
- **F9 (LOW), S8.**
- **F10 (LOW), S24 and S26.** I made both changes.
- **F13 (LOW), S12 and S25.** The default Exclusivity is OnePerButton, so the engine shows one E prompt, not both.
- **F14 (LOW), S27.** Documented and accepted. Confirmed that freeSlot scans only `_shipCargo` and that withinStowRange uses pickupPos with a 250-stud limit. No carrying refusal is added back.
- **F15 (LOW), S3, S4, S9, S10 and S14.** Confirmed that the as-built placeOnRack registers the item in `_items` before stowInto, and that stowInto adds it to the rack list only near its end (line 401).
  - The fix forgets only an item that is not on the rack list, and rethrows so the callers' pcalls still decide.
  - One knock-on effect is documented: grantGift's `hasStreakItem` scans `_items`, so after a stray is forgotten the gift claim is now undone instead of being kept for a chest that cannot be banked. That is the more correct outcome.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
