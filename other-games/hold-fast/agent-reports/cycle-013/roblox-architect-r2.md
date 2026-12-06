=== CYCLE 13 PATCHES R2 ===

### M1 — Charts changelog: forward note on the retired price copy (finding 29)
<<<<<<< FIND
The take prompt repeats "Chart chest · 150 🟡" in its ObjectText, where a phone can read it.
=======
The take prompt repeats "Chart chest · 150 🟡" in its ObjectText, where a phone can read it. (From cycle 13 both read "Chest worth 150 🟡", bug #42.)
>>>>>>> REPLACE

### M2 — Cycle-13 changelog: ChartController two comment lines; byte-identical list matches Script Modifications (findings 1, 33)
<<<<<<< FIND
- ChartController changes one comment line.
- These stay byte-identical: HudController, CourseService, BoardingService, HelmService, HullService, TutorialService, CargoService, BankService, GuideTrail, GuideTrailRules, both UIAnimations and PlayerSchema.
=======
- ChartController changes two comment lines (3 and 7).
- These stay byte-identical: PlayerSchema, Content, Main, HudController, GuideTrail, GuideTrailRules, both UIAnimations, CourseService, BoardingService, HelmService, HullService, TutorialService, CargoService, BankService, TreasureSpawner, ShipwrightService, LoadoutService, and every other script not listed above.
>>>>>>> REPLACE

### M3 — Changelog: HudController headroom +33 (findings 10, 20)
<<<<<<< FIND
  - HudController is untouched (+37).
=======
  - HudController is untouched (+33).
>>>>>>> REPLACE

### M4 — Changelog: say which #28 (finding 27)
<<<<<<< FIND
renderer notes are marked historical: #28 was a screen wake, not a Studio restart;
=======
renderer notes are marked historical: waiting_on_aiden #28 was a screen wake, not a Studio restart;
>>>>>>> REPLACE

### M5 — Changelog: P50-P52 made resolvable (finding 32)
<<<<<<< FIND
(P50-P52; Charts Part A: isle 2 calls, home 3, no overshoot)
=======
(cycle-12 architect patches P50-P52, gamemaster/reports/cycle-012/roblox-architect.md; Charts Part A: isle 2 calls, home 3, no overshoot)
>>>>>>> REPLACE

### M6 — Changelog: Charts string proof and re-run rule (findings 18, 7)
<<<<<<< FIND
  - the Charts change is one string, read in L2 and C1;
  - either Part A runs only if an L-drill misses.
=======
  - the Charts change is one string, read in L2 and in the playtester's Test 8;
  - either Part A runs only if an L-drill misses. A code or world change made after a drill re-runs that drill first (Build Order cycle 13, step 7c, which replaces the cycle-12 step 7h trigger for this batch).
>>>>>>> REPLACE

### M7 — HudController spec: ActionButton mirrors the engine's pick (finding 24)
<<<<<<< FIND
`ProximityPromptService.PromptShown/PromptHidden` (the nearest shown prompt)
=======
`ProximityPromptService.PromptShown/PromptHidden` (the one E prompt the engine shows; Exclusivity OnePerButton, cycle 13 #33)
>>>>>>> REPLACE

### M8 — GuideRules M4 list: cycle-13 additions (finding 31)
<<<<<<< FIND
  - `REQUIRED_GUIDE_KEYS` gains `TreasureEnabled`;
=======
  - `REQUIRED_GUIDE_KEYS` gains `TreasureEnabled`;
  - [cycle 13 R1] `REQUIRED_GUIDE_KEYS` gains `IsleNearStuds`, and the `Snapshot` type gains `nearIsle: boolean?` (GuideView sets it in the treasure branch; nil reads as near);
>>>>>>> REPLACE

### M9 — Script Modifications: ChartController lines 3 and 7 (finding 1)
<<<<<<< FIND
- **Comment only (1):** ChartController (line 3).
=======
- **Comment only (1):** ChartController (lines 3 and 7).
>>>>>>> REPLACE

### M10 — Script Modifications: HudController +33 (findings 10, 20)
<<<<<<< FIND
  - HudController: untouched (+37).
=======
  - HudController: untouched (+33).
>>>>>>> REPLACE

### M11 — Continuation line after a column-0 fence (finding 23)
<<<<<<< FIND
    with:
=======
  - with:
>>>>>>> REPLACE

### M12 — Continuation line after a column-0 fence (finding 23)
<<<<<<< FIND
    replace line 222 with:
=======
  - replace line 222 with:
>>>>>>> REPLACE

### M13 — Continuation line after a column-0 fence (finding 23)
<<<<<<< FIND
    and replace the comment at :197-198 with:
=======
  - and replace the comment at :197-198 with:
>>>>>>> REPLACE

### M14 — ShipwrightController CHANGE 4: the header's Close bullet (finding 2)
<<<<<<< FIND
  - READS: `PROMPT_NAME` (:36). Map has about 325 descendants, so one scan per open is cheap.
=======
  - CHANGE 4 (comment only, the header; #31): replace line 8 (plain find, one match) `--   character's removal. Close needs no remote; it hides the panel and destroys the preview clone.` with:
```lua
--   character's removal. Close needs no remote; it hides the panel, destroys the preview clone
--   and re-enables the ShipwrightPrompts the open disabled on this client (cycle 13, #31).
```
  - READS: `PROMPT_NAME` (:36). Map has about 325 descendants, so one scan per open is cheap.
>>>>>>> REPLACE

### M15 — ChartController: line 7 also changes (finding 1)
<<<<<<< FIND
- **ChartController** (comment only). Line 3 becomes:
```lua
-- Attachment under Terrain (the ShipwrightController pattern: beaconPoint() and its beacon.Adornee wiring), so streaming never
```
  The old `:336-348 and :894-895` would go stale with #31's insertions. There is no behaviour change.
=======
- **ChartController** (comment only). Line 3 becomes:
```lua
-- Attachment under Terrain (the ShipwrightController pattern: beaconPoint() and its beacon.Adornee wiring), so streaming never
```
  Line 7 (plain find `-- remote and never touches a prompt (HudController owns prompt.Enabled).`, one match) becomes:
```lua
-- remote and never touches a prompt's Enabled (HudController and ShipwrightController write it).
```
  The old `:336-348 and :894-895` would go stale with #31's insertions. Line 7's "HudController owns prompt.Enabled" stops being true once ShipwrightController hides its prompts. There is no behaviour change.
>>>>>>> REPLACE

### M16 — ChartService cycle-12 constants: superseded mark (finding 28)
<<<<<<< FIND
`CHEST_GLYPH = "🧰"`, `VALUE_SEPARATOR = " · "`, `VALUE_SUFFIX = " 🟡"`, and the five grantChart results.
=======
`CHEST_GLYPH = "🧰"`, `VALUE_SEPARATOR = " · "`, `VALUE_SUFFIX = " 🟡"`, and the five grantChart results. [superseded in cycle 13, bug #42: `VALUE_SEPARATOR` and `VALUE_SUFFIX` are replaced by `WORTH_FORMAT = "Chest worth %s 🟡"`; Script Modifications, "Cycle 13"]
>>>>>>> REPLACE

### M17 — Charts HudController note: the engine's pick (finding 24)
<<<<<<< FIND
    - ActionButton mirrors the nearest shown prompt.
=======
    - ActionButton mirrors the prompt the engine shows (OnePerButton; cycle 13, #33).
>>>>>>> REPLACE

### M18 — Renderer note: correct pointer (finding 26)
<<<<<<< FIND
as written further down, behind the render gate (Build Order, "Post-Charts LOW batch (cycle 13)", step 4b).
=======
as written further down, behind the render gate (Build Order, "Post-Charts LOW batch (cycle 13)", "The render gate").
>>>>>>> REPLACE

### M19 — Renderer note: screen wake, not restart (finding 25)
<<<<<<< FIND
       - After the restart, the Game Master works in this order:
=======
       - After the renderer woke, the Game Master worked in this order:
>>>>>>> REPLACE

### M20 — Charts 4b capture: forward note (finding 29)
<<<<<<< FIND
and ObjectText "Chart chest · 150 🟡")
=======
and ObjectText "Chart chest · 150 🟡" in cycle 12; "Chest worth 150 🟡" from cycle 13)
>>>>>>> REPLACE

### M21 — Charts 7a: say which #28 (finding 27)
<<<<<<< FIND
C1-C6 ran once, here, after the renderer woke. #28 was resolved by a screen wake, not a Studio restart.
=======
C1-C6 ran once, here, after the renderer woke. waiting_on_aiden #28 was resolved by a screen wake, not a Studio restart.
>>>>>>> REPLACE

### M22 — Render gate: who starts and stops the display hold, and the command (finding 6)
<<<<<<< FIND
    - Before start_stop_play, start the display hold (T-Interactive/STUDIO.md, Open risks: SetThreadExecutionState) and bring Studio's window to the front.
=======
    - Before start_stop_play, the Game Master starts the display hold (T-Interactive/docs/decisions.md, 2026-09-27: a background PowerShell SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED) loop, time-boxed to the session's wall clock plus 30 min) and brings Studio's window to the front. It stops the hold after play stops (4b, 7a), or after call 3 reports `PLAY SESSION STOPPED: yes`.
>>>>>>> REPLACE

### M23 — Render gate: call 3 uses the block's two runs (finding 6)
<<<<<<< FIND
    - Run it again in the same round as every `bounds=` read and every capture.
=======
    - Run it again in the same round as every `bounds=` read and every capture. In call 3 the block's two Render runs replace this rule (step 7b).
>>>>>>> REPLACE

### M24 — L0: fence indented into its list item; prompt breakdown by root; how 38/7 is read (findings 22, 16)
<<<<<<< FIND
     - a. **L0, the start state** (`execute_luau`, Edit, read-only):
```lua
local SS = game:GetService("ServerStorage")
local n, bad = 0, 0
for _, root in { workspace:FindFirstChild("Map"), SS } do
	if root then
		for _, d in root:GetDescendants() do
			if d:IsA("ProximityPrompt") then
				n += 1
				if d.KeyboardKeyCode ~= Enum.KeyCode.E or d.Exclusivity ~= Enum.ProximityPromptExclusivity.OnePerButton then bad += 1 end
			end
		end
	end
end
local parts = 0
for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then parts += 1 end end
local l = workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel
local g = game:GetService("StarterGui").ChartBeacon.Glyph
local stroke = g:FindFirstChild("GlyphStroke")
local dev = 0
for _, k in { "DevSeedJson", "DevDataMode", "DevStoreTag", "DevDayOffset" } do if SS:GetAttribute(k) ~= nil then dev += 1 end end
return string.format("parts=%d prompts=%d notEOnePerButton=%d | chest scaled=%s wrapped=%s size=%d text=%q | glyph scaled=%s size=%d constraint=%s stroke=%s | dev=%d helpers=%s",
	parts, n, bad, tostring(l.TextScaled), tostring(l.TextWrapped), l.TextSize, l.Text,
	tostring(g.TextScaled), g.TextSize, tostring(g:FindFirstChildOfClass("UITextSizeConstraint") ~= nil),
	if stroke then tostring(stroke.Thickness) else "-", dev, tostring(SS:FindFirstChild("AgentHelpers") ~= nil))
```
       - Expect `parts=221 prompts=24 notEOnePerButton=0 | chest scaled=true wrapped=true size=8 text="" | glyph scaled=false size=48 constraint=false stroke=3 | dev=0 helpers=false`.
         - The review read of 2026-09-29 counted 24 prompts: 12 in Workspace.Map and 12 in ServerStorage (Ashore 1, Bail 1, Bank 1, Board 5, Cannon 4, Chart 1, Climb 2, Dig 4, Helm 1, Repair 1, Shipwright 2, Stow 1).
         - Also expect 38 scripts and Remotes 7.
=======
     - a. **L0, the start state** (`execute_luau`, Edit, read-only):
       ```lua
       local SS = game:GetService("ServerStorage")
       local n, bad = 0, 0
       for _, root in { workspace:FindFirstChild("Map"), SS } do
       	if root then
       		for _, d in root:GetDescendants() do
       			if d:IsA("ProximityPrompt") then
       				n += 1
       				if d.KeyboardKeyCode ~= Enum.KeyCode.E or d.Exclusivity ~= Enum.ProximityPromptExclusivity.OnePerButton then bad += 1 end
       			end
       		end
       	end
       end
       local parts = 0
       for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then parts += 1 end end
       local l = workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel
       local g = game:GetService("StarterGui").ChartBeacon.Glyph
       local stroke = g:FindFirstChild("GlyphStroke")
       local dev = 0
       for _, k in { "DevSeedJson", "DevDataMode", "DevStoreTag", "DevDayOffset" } do if SS:GetAttribute(k) ~= nil then dev += 1 end end
       return string.format("parts=%d prompts=%d notEOnePerButton=%d | chest scaled=%s wrapped=%s size=%d text=%q | glyph scaled=%s size=%d constraint=%s stroke=%s | dev=%d helpers=%s",
       	parts, n, bad, tostring(l.TextScaled), tostring(l.TextWrapped), l.TextSize, l.Text,
       	tostring(g.TextScaled), g.TextSize, tostring(g:FindFirstChildOfClass("UITextSizeConstraint") ~= nil),
       	if stroke then tostring(stroke.Thickness) else "-", dev, tostring(SS:FindFirstChild("AgentHelpers") ~= nil))
       ```
       - Expect `parts=221 prompts=24 notEOnePerButton=0 | chest scaled=true wrapped=true size=8 text="" | glyph scaled=false size=48 constraint=false stroke=3 | dev=0 helpers=false`.
         - The review read of 2026-09-29 counted 24 prompts: 12 in Workspace.Map (Board 5, Shipwright 2, Chart 1, Dig 4) and 12 in ServerStorage (Cannon 4, Climb 2, Ashore 1, Bail 1, Bank 1, Helm 1, Repair 1, Stow 1).
         - Also expect 38 scripts and Remotes 7 (the Game Master's step-3 script listing and `#ReplicatedStorage.Remotes:GetChildren()`).
>>>>>>> REPLACE

### M25 — Step 0c: HudController baseline +33 (findings 10, 20)
<<<<<<< FIND
       - HudController: +37 compiles, +38 fails;
=======
       - HudController: +33 compiles, +34 fails (cycle 12's inline tag loop raised the peak to 167);
>>>>>>> REPLACE

### M26 — Step 0d records the v147 schema baseline; step 0e uses a whole Shared clone and no patch-list id (findings 8, 9, 19)
<<<<<<< FIND
     - d. `gamemaster/releases/.schema-snapshot.json` reads version 2, hash 36631f4f719c5d56.
     - e. **L1's bite proof, before any change** (Edit). Use unparented clones of the LIVE, pre-change Shared.GuideRules, with clones of Config.Balance and Config.Content beside them, as the check block does. Run the M2 checks with L47's 11 cycle-13 rows.
=======
     - d. `gamemaster/releases/.schema-snapshot.json` reads version 2, hash 36631f4f719c5d56. It still names stageVersion 132 / stagedCommit a8accf9, because cycle 12's v147 baseline was never recorded (gamemaster/reports/cycle-012/roblox-publisher-verify.md:30). Record it now, before any build step: `node T-Interactive/pipeline/foreman.mjs schema-snapshot --stage-version 147 --staged-commit 111cfb2` (mirror 12b, script-identical to 720c09b). Then commit the file, which now reads stageVersion 147 with version 2 and the hash unchanged.
     - e. **L1's bite proof, before any change** (Edit). Clone the whole Shared folder, unparented: `local Shared = game:GetService("ReplicatedStorage").Shared:Clone()`. GuideRules, GuideTrailRules and ShipMath require `script.Parent.Config.Balance`, so a lone GuideRules clone cannot require. A plain require of the live module can return a cached pre-edit copy (KNOWN GOTCHAS, cycle 4). Run the M2 checks (Fight walkthrough) with their first line replaced by that clone line, so the block requires only the clones. Include the 11 cycle-13 rows (treasure rows 29-39: #36-1 to #36-5 and R1a-R1f).
>>>>>>> REPLACE

### M27 — L1 harness: fresh whole-Shared clones, exact missing-key edit (finding 9)
<<<<<<< FIND
     - **L1, the pure guide proof** (Edit, against unparented clones of the edited Shared.GuideRules with Config.Balance and Config.Content beside them).
       - The M2 checks (Fight walkthrough, with the 11 cycle-13 rows) and the GuideRules check both return `0 failed`, and GuideRules.validate() is empty.
       - Missing-key check: take a GuideRules clone whose sibling Config.Balance clone has the line `IsleNearStuds = 400,` removed from its Source (string.gsub on the clone's Source; Balance is frozen, so the key cannot be removed at run time). Its validate() names `Balance.Guide.IsleNearStuds is missing`.
=======
     - **L1, the pure guide proof** (Edit, on a fresh `Shared:Clone()` as in step 0e, taken after the scripter's edits).
       - Two blocks must each return `0 failed`, and `require(Shared.GuideRules).validate()` must be empty:
         - the M2 checks (Fight walkthrough, with the 11 cycle-13 rows), with their first line replaced by the clone line;
         - the GuideRules check, with its first line replaced by the clone line plus `local R = require(Shared.GuideRules)`.
       - Missing-key check: take a second fresh `Shared:Clone()`, because the first clone's Balance is already required and cached. Set `Shared.Config.Balance.Source = (string.gsub(Shared.Config.Balance.Source, "\n%s*IsleNearStuds = 400,", ""))`. Balance is frozen, so the key cannot be removed at run time. Then `require(Shared.GuideRules).validate()` names `Balance.Guide.IsleNearStuds is missing`. Destroy both clones.
>>>>>>> REPLACE

### M28 — L2 client read: fence indented into its list item (finding 22)
<<<<<<< FIND
```lua
local l = workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel
return string.format("text=%s bounds=%.0fx%.0f scaled=%s wrapped=%s size=%d", l.Text, l.TextBounds.X, l.TextBounds.Y,
	tostring(l.TextScaled), tostring(l.TextWrapped), l.TextSize)
```
=======
         ```lua
         local l = workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel
         return string.format("text=%s bounds=%.0fx%.0f scaled=%s wrapped=%s size=%d", l.Text, l.TextBounds.X, l.TextBounds.Y,
         	tostring(l.TextScaled), tostring(l.TextWrapped), l.TextSize)
         ```
>>>>>>> REPLACE

### M29 — L5 read: fence indented into its list item (finding 22)
<<<<<<< FIND
```lua
local out = {}
for _, d in workspace.Map:GetDescendants() do
	if d:IsA("ProximityPrompt") and d.Name == "ShipwrightPrompt" then table.insert(out, d.Parent.Name .. "=" .. tostring(d.Enabled)) end
end
table.sort(out)
local lp = game:GetService("Players").LocalPlayer
local gui = lp and lp:FindFirstChild("PlayerGui")
local sw = gui and gui:FindFirstChild("ShipwrightGui")
return (if sw then "open=" .. tostring(sw.Enabled) .. " | " else "") .. table.concat(out, " ")
```
=======
       ```lua
       local out = {}
       for _, d in workspace.Map:GetDescendants() do
       	if d:IsA("ProximityPrompt") and d.Name == "ShipwrightPrompt" then table.insert(out, d.Parent.Name .. "=" .. tostring(d.Enabled)) end
       end
       table.sort(out)
       local lp = game:GetService("Players").LocalPlayer
       local gui = lp and lp:FindFirstChild("PlayerGui")
       local sw = gui and gui:FindFirstChild("ShipwrightGui")
       return (if sw then "open=" .. tostring(sw.Enabled) .. " | " else "") .. table.concat(out, " ")
       ```
>>>>>>> REPLACE

### M30 — L4: an unproven pin keeps #44 open (finding 3)
<<<<<<< FIND
       - A second `moored=` read is a LOW test-transport note, not a miss.
=======
       - A second empty `moored=` read is a LOW test-transport note, not a miss for the build. In cycle 13 it also means #44 is NOT proven: #44 stays open (LOW) with both chunk-3 lines, and step 8 does not move it to FIXED.
>>>>>>> REPLACE

### M31 — Test 2: ChartController lines 3 and 7 (finding 1)
<<<<<<< FIND
and ChartController differs only on line 3.
=======
and ChartController differs only on lines 3 and 7 (comments).
>>>>>>> REPLACE

### M32 — L7d starts aboard, not at the helm (finding 14a)
<<<<<<< FIND
The away-from-isle cases are proven by rows 29-33. Run Treasure Part A steps 5-7: go ashore and pick up a chest.
=======
The away-from-isle cases are proven by rows 29-33. After c you are aboard at BoardPoint, not at the helm. Walk the legs to (3, 8, −2), run Treasure Part A step 5 from its ActionButton bullet ("👣 Go ashore"), then run steps 6-7: go ashore and pick up a chest.
>>>>>>> REPLACE

### M33 — L7: severity for a miss in c (finding 14b)
<<<<<<< FIND
         - A miss in a, b or d is MEDIUM for the luau-scripter.
=======
         - A miss in a, b, c or d is MEDIUM for the luau-scripter (c is the rescue the R1 cue sends a kid to).
>>>>>>> REPLACE

### M34 — Step 7b: render gate for call 3, block minus the server observer, which severity wins (findings 6, 17, 5)
<<<<<<< FIND
       - Pass the Charts walkthrough's "Call 3, cycle 13" block verbatim. It carries the render gate, L8 (#30 pips), L9 (#33 bail reads), L10 (#46 LeaveHelm log), L11 (#45), and the client ladder log for #32.
       - Round budget 134, wall clock 90 min. A miss of a step's pass line is a HIGH finding, as in cycle 12.
=======
       - Before the call, the Game Master applies the render gate's first bullet: the display hold, time-boxed to 120 min, and Studio brought to the front. It stops the hold once the call reports `PLAY SESSION STOPPED: yes`. Inside the call, the block's two Render snippet runs replace "every capture". A capture with no Render run in its round is judged by the block's `capture missed` rule.
       - Pass the Charts walkthrough's "Call 3, cycle 13" block verbatim, except the SERVER-variant ladder observer chunk: that one is the Game Master's only, so leave it out. The block carries the render gate, L8 (#30 pips), L9 (#33 bail reads), L10 (#46 LeaveHelm log), L11 (#45), and the client ladder log for #32.
       - Round budget 134, wall clock 90 min.
         - A miss of an M1 or Fight step's own pass line is a HIGH finding, as in cycle 12.
         - The block's added reads carry their own severities, and those take precedence:
           - an L8 `none` is LOW;
           - L9 and L10 are never failures;
           - L11 follows Fight step 8;
           - a ladder `refused (<gate>)` line is MEDIUM for the luau-scripter.
>>>>>>> REPLACE

### M35 — Step 7c: Part A and drill re-run rule (finding 7)
<<<<<<< FIND
     - c. **Treasure Part A** (M4) runs only if L1 or L7 misses. **Charts Part A** runs only if L2, L3 or L4 misses.
=======
     - c. **Part A re-runs (cycle 13; this replaces the cycle-12 step 7h trigger for this batch).** Treasure Part A (M4) runs only if L1 or L7 misses. Charts Part A runs only if L2, L3 or L4 misses.
       - A code or world change made after a drill has proved it re-runs that drill first:
         - GuideRules, GuideView or Balance after L7: re-run L1 and L7;
         - ChartService or ChestLabel after session S: re-run L2;
         - ShipwrightController: re-run L5;
         - ShipVisuals: re-run L8 (call 3).
       - Every such change still goes through step 4's reviewer loop, the mirror and mirror-gate first. Only a miss in a re-run starts a Part A.
>>>>>>> REPLACE

### M36 — Step 8 pre-flight: re-read the world before Path B; schema baseline after STAGED (findings 11, 8)
<<<<<<< FIND
     - **Pre-flight additions:** no AgentHelpers; no DevSeedJson, DevDataMode, DevStoreTag or DevDayOffset; mirror-gate reports no S2 or S3.
=======
     - **Pre-flight additions:**
       - Re-run L0 (Edit). Expect `parts=221 prompts=24 notEOnePerButton=0 | chest scaled=false wrapped=false size=18 text="" | glyph scaled=false size=48 constraint=false stroke=3 | dev=0 helpers=false`. Path B publishes the Studio session itself, and the mirror does not cover ChestLabel's three property writes.
       - No AgentHelpers, and no DevSeedJson, DevDataMode, DevStoreTag or DevDayOffset.
       - mirror-gate reports no S2 or S3.
     - **After STAGED:** run `node T-Interactive/pipeline/foreman.mjs schema-snapshot --stage-version <the new version> --staged-commit <the cycle-13 mirror commit>` and commit the file (CLAUDE.md step 8).
>>>>>>> REPLACE

### M37 — Step 8: #44 closes only on proof (finding 3)
<<<<<<< FIND
         - #44 (L4);
=======
         - #44 (L4), only on a chunk-3 read of `moored=Isle`. Two empty `moored=` reads keep #44 open as LOW, with the log;
>>>>>>> REPLACE

### M38 — Step 8: P50-P52 made resolvable (finding 32)
<<<<<<< FIND
(P50-P52, and cycle-12 Charts Part A).
=======
(cycle-12 architect patches P50-P52 in gamemaster/reports/cycle-012/roblox-architect.md, and cycle-12 Charts Part A).
>>>>>>> REPLACE

### M39 — Step 8 #32: which climbs count for the harness-artifact test (finding 15)
<<<<<<< FIND
           - every client-moved climb in call 3 boarded;
=======
           - every call-3 climb that reached the ladder by character_navigation after its last AgentControl call boarded;
>>>>>>> REPLACE

### M40 — Step 8 #32: a triggered climb that did not board (finding 15)
<<<<<<< FIND
         - a `refused (<gate>)` line reopens it as MEDIUM for the luau-scripter.
=======
         - a `refused (<gate>)` line reopens it as MEDIUM for the luau-scripter;
         - a client or server `triggered` with no refused line, while AboardShipId is still empty: file a new MEDIUM bug for the luau-scripter (the handler never ran, or something moved the character), with the observer log.
>>>>>>> REPLACE

### M41 — Step 8 #46: the down-without-activated class (finding 15)
<<<<<<< FIND
         - an `activated` miss: a next_planned row for the luau-scripter
=======
         - a `down`-with-no-`activated` miss: keep #46 open (LOW), with the log;
         - an `activated` miss: a next_planned row for the luau-scripter
>>>>>>> REPLACE

### M42 — ROLLBACK line: commit range, full path, revert order (finding 12)
<<<<<<< FIND
     - **ROLLBACK line:** "git revert <cycle-13 commit>; in Studio (Edit) set HarborCove.ChartBoard.Board.ChartGui.ChestLabel TextScaled true, TextWrapped true, TextSize 8 (3 property writes), and re-sync the 7 touched scripts from the reverted mirror. No data step: no schema, saved-field or Content change. Restoring the stage version v147 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
=======
     - **ROLLBACK line:** "git revert --no-edit <step-0d schema-snapshot commit>..<last cycle-13 commit> (every cycle-13 commit after the v147 baseline, which stays); in Studio (Edit) set Workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel TextScaled true, TextWrapped true, TextSize 8 (3 property writes), and re-sync the 7 touched scripts from the reverted mirror (Balance together with GuideRules, so validate() stays clean). No data step: no schema, saved-field or Content change. Restoring the stage version v147 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
>>>>>>> REPLACE

### M43 — M1 Controls: the engine's pick (finding 24)
<<<<<<< FIND
- **E** triggers the nearest prompt: "⚓ Board"
=======
- **E** triggers the prompt the engine shows: "⚓ Board"
>>>>>>> REPLACE

### M44 — M2 Controls: the engine's pick (finding 24)
<<<<<<< FIND
- **E** triggers the nearest shown prompt: Man cannon, Patch hole, Bail water. The same action is `ShipHud.ActionButton`. It mirrors the nearest shown prompt and holds for HoldDuration + Ui.ActionHoldPad.
=======
- **E** triggers the prompt the engine shows (one E prompt at a time; see below): Man cannon, Patch hole, Bail water. The same action is `ShipHud.ActionButton`. It mirrors the prompt the engine shows and holds for HoldDuration + Ui.ActionHoldPad.
>>>>>>> REPLACE

### M45 — M3 Controls: the engine's pick (finding 24)
<<<<<<< FIND
- **E** triggers the nearest shown prompt ("🎨 Shipwright").
=======
- **E** triggers the prompt the engine shows ("🎨 Shipwright").
>>>>>>> REPLACE

### M46 — M4 Controls: the engine's pick (finding 24)
<<<<<<< FIND
- **E** triggers the nearest shown prompt: "🧰 Pick up"
=======
- **E** triggers the prompt the engine shows: "🧰 Pick up"
>>>>>>> REPLACE

### M47 — Treasure Part A step 2: real SailUpButton path (finding 13)
<<<<<<< FIND
Click `HelmPanel.SailUpButton` once (SailNotch 1).
=======
Click `HelmPanel.SailColumn.SailUpButton` once (SailNotch 1).
>>>>>>> REPLACE

### M48 — Charts Part A step 2: real SailUpButton path (finding 13)
<<<<<<< FIND
Click `HelmPanel.SailUpButton` once.
=======
Click `HelmPanel.SailColumn.SailUpButton` once.
>>>>>>> REPLACE

### M49 — Call 3: L8 is an instance read and counts with the renderer asleep (findings 4, 21)
<<<<<<< FIND
- **Render check first** (Guide checks, "Render check first"): run the Render snippet before the first read and again before L8's Pip read. With RenderStepped 0, L8 and every capture read `capture missed` (a test-environment note), not LOW.
=======
- **Render check first** (Guide checks, "Render check first"): run the Render snippet before the first read and again before L8's Pip read. With RenderStepped 0, every capture reads `capture missed` (a test-environment note), not LOW. L8's Pip read is an instance read that does not depend on frames, so it counts either way.
>>>>>>> REPLACE

### M50 — Cycle-12 headroom risk: what cycle 13 did (finding 30)
<<<<<<< FIND
The next guide work (#36, R1) moves state into GuideRules or GuideTrail first.
=======
The next guide work (#36, R1) was done in cycle 13 with one GuideView statement and no new local (still 191/200). Later GuideView state moves into GuideRules or GuideTrail first.
>>>>>>> REPLACE

### M51 — Cycle-13 headroom risk: HudController +33 (findings 10, 20)
<<<<<<< FIND
HudController is untouched (+37). ShipwrightController
=======
HudController is untouched (+33). ShipwrightController
>>>>>>> REPLACE

=== DECISION SUMMARY R2 ===
1. FOLD (M2, M9, M15, M31). Mirror ChartController.client.luau:7 says "(HudController owns prompt.Enabled)", which #31 makes false. The new line is 97 columns. The changelog, the Comment-only line and Test 2 now say "lines 3 and 7".
2. FOLD (M14). Mirror ShipwrightController.client.luau:8 is the Close bullet. CHANGE 4 replaces it with two comment lines (95 and 91 columns). The anchors in CHANGEs 1-3 are plain finds, so the extra line does not move them.
3. FOLD (M30, M37). The C5b retry rule stays as it is for the build. #44 now closes only on a chunk-3 `moored=Isle`.
4. FOLD (M49). Merged with 21. The L8 Pip read is an instance read.
5. FOLD (M34). The step-pass HIGH rule applies to M1/Fight pass lines only. The block's own severities take precedence.
6. FOLD (M22, M23, M34). The hold command is quoted from decisions.md 2026-09-27. The Game Master starts and stops the hold. Call 3's hold runs 120 min (90-min wall clock + 30). The block's two Render runs replace "every capture".
7. FOLD (M35, M6). This explicitly replaces cycle-12 step 7h for the batch. Any change after a drill re-runs that drill before a Part A is considered.
8. FOLD (M26, M36). On disk the snapshot reads stageVersion 132 / a8accf9. roblox-publisher-verify.md:30 left the v147 snapshot undone. 111cfb2 is mirror 12b, script-identical to 720c09b.
9. FOLD (M26, M27). Merged with 19. Mirror GuideRules.luau:15-16, GuideTrailRules.luau:23 and ShipMath.luau:6 require `script.Parent.Config`, so the drills now clone the whole Shared folder. The missing-key test uses a second fresh clone, because the first clone's Balance is already required. The GuideRules check's first line (`require(game:GetService("ReplicatedStorage").Shared.GuideRules)`) is swapped too.
10. FOLD (M3, M10, M25, M51). Merged with 20. luau-reviewer-client.md:91 (cycle 12) measured +33 compiles and +34 fails. The doc's own 5715 and 12463 already say "at most +33".
11. FOLD (M36). The pre-flight re-runs L0, with the post-change expected line.
12. FOLD, amended (M42). The revert range starts after step 0d's v147 baseline commit, so reverting the cycle does not roll the snapshot back to v132. I dropped "(which forces TextWrapped true)": TextScaled wraps the rendered text but does not set the TextWrapped property, so that claim would be false. All three writes stay.
13. FOLD (M47, M48). The mirror (HudController.client.luau:108) and M1 step 4 both use HelmPanel.SailColumn.
14. FOLD (M32, M33). After ReturnButton the character is at BoardPoint, so L7d walks to (3, 8, −2) first. I did not use the verifier's "M2 rescue" wording: c is the R1 rescue (the ReturnButton).
15. FOLD (M39, M40, M41). All three step-8 classes now have an outcome. The harness-artifact test counts only climbs reached by character_navigation after the last AgentControl call.
16. FOLD (M24). The 24 prompts are split by root, with the same totals. The 38/7 source is named.
17. FOLD (M34). The server observer chunk is left out of what the computer-player receives (computer-player.md rule 4).
18. FOLD (M6). C1 does not run in cycle 13. The second read of the string is the playtester's Test 8.
19. FOLD (M26). Merged with 9. "L47" was a patch id and is gone; the text now names the treasure rows 29-39.
20. FOLD. Merged with 10.
21. FOLD. Merged with 4.
22. FOLD (M24, M28, M29). The three fences are indented to their items' content columns (7, 9 and 7), with code bytes otherwise unchanged. Tabs are kept after the added spaces, as in the cycle-12 blocks.
23. FOLD (M11, M12, M13). The continuation lines become 2-space bullets, so no fence moves.
24. FOLD (M7, M17, M43, M44, M45, M46). Lines 2070, 10786 and 10794 are kept on purpose: they say "nearest" for stand points chosen so that the target is the nearest prompt, and that is a true statement.
25. FOLD (M19).
26. FOLD (M18). The pointer now names "The render gate" rather than step 4b.
27. FOLD (M4, M21). Both lines now say waiting_on_aiden #28. Line 9152 already names state.json `waiting_on_aiden` #28 and is unchanged.
28. FOLD (M16).
29. FOLD (M1, M20). This adds forward notes only; the as-run cycle-12 text is kept.
30. FOLD (M50).
31. FOLD (M8).
32. FOLD (M5, M38). P50-P52 exist in gamemaster/reports/cycle-012/roblox-architect.md, which the text now names.
33. FOLD (M2). The changelog list now matches Script Modifications, lines 5476-5479.

Limits held: 0 parts, 0 new scripts, 0 remotes, and no schema or Content change. GuideView stays at 191/200; the ShipwrightController and ChartController additions are comments only.

=== WAITING ON AIDEN ===
- None new in R2. Round 1's list stands unchanged. The render gate raises a `studio_ui` ask only if RenderStepped stays at 0 during a session.

PATCHES COMPLETE