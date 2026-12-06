=== CYCLE 11 X PATCHES ===
Cycle: 11 | Studio: not provided | Report path: gamemaster/reports/cycle-011/roblox-architect-x.md
Architecture: gamemaster/architecture.md (d7344a5) | Task type: C-SYSTEMIC | Feature: Cycle 11 X (one DisplayName) | Genre: pirate ship sailing / treasure (Hold Fast)

I checked every FIND below against the file on disk. Each one is ASCII, is a single line, and matches exactly once. Apply them in order. None of the replacement texts contains a later FIND.

### X1 — Content row list: Midnight's DisplayName is "Night"
<<<<<<< FIND
  - HullStripes: Mint "Mint" 7FD6B0 (50); Plum "Plum" 8E5AA8 (50); Midnight "Midnight" 2B3A67 (150).
=======
  - HullStripes: Mint "Mint" 7FD6B0 (50); Plum "Plum" 8E5AA8 (50); Midnight "Night" 2B3A67 (150).
    - [cycle 11 X] Midnight's DisplayName is "Night", the UI Brief's recorded fallback (M4 tab arithmetic): "Midnight" measured 61.0 px at 14 px GothamBold against the 57.9 px HullStripes tile (0.48 × 844 / 7). The Id stays Midnight.
>>>>>>> REPLACE

### X2 — UI Brief fallback sentence: applied in cycle 11 X, with the measurement
<<<<<<< FIND
If "Midnight" does not fit its 58 px tile, the row's DisplayName becomes "Night". That is a Content text change, which the ui-designer never makes because it never changes Text. It reports the failure under MOBILE SAFETY, and the Game Master routes it to the luau-scripter as a Content edit. The Id stays Midnight. The rendered proof is Part A step 12's layout read;
=======
If "Midnight" does not fit its 58 px tile, the row's DisplayName becomes "Night". That is a Content text change, which the ui-designer never makes because it never changes Text. It reports the failure under MOBILE SAFETY, and the Game Master routes it to the luau-scripter as a Content edit. The Id stays Midnight. [cycle 11 X] Applied: the ui-designer measured "Midnight" at 61.0 px at 14 px GothamBold against the 57.9 px tile (TextService:GetTextSize with the legacy Enum.Font overload; the Font-struct overload errors in the Edit sandbox). It was the one failure among the 20 rows, and the Game Master made the one-line Content fix `{ Id = "Midnight", DisplayName = "Night", Color = "2B3A67", PriceDoubloons = 150 }`. The rendered proof is Part A step 12's layout read;
>>>>>>> REPLACE

### X3 — Changelog item 17 (after item 16, Cycle 11 W)
<<<<<<< FIND
    - The change is text only: 4 scripts (Content, CargoService, HudController, ShipwrightController) and 7 Edit texts ("Cycle 11 W" in Script Modifications). There is no new local, remote, Balance key, Content row, part, tag or schema change. Severity MEDIUM: nothing was blocked, but every doubloon amount showed a box.
=======
    - The change is text only: 4 scripts (Content, CargoService, HudController, ShipwrightController) and 7 Edit texts ("Cycle 11 W" in Script Modifications). There is no new local, remote, Balance key, Content row, part, tag or schema change. Severity MEDIUM: nothing was blocked, but every doubloon amount showed a box.
17. **Cycle 11 X (one DisplayName).** The ui-designer's width arithmetic (Build Order M4 step 5; ISSUES #1, MEDIUM) measured HullStripes "Midnight" at 61.0 px at 14 px GothamBold against its 57.9 px tile (0.48 × 844 / 7), so the UI Brief's recorded fallback applies: the row's DisplayName is "Night" and its Id stays Midnight (Content only, the Game Master's one-line fix; "Cycle 11 X" in Script Modifications). No other text, local, remote, Balance key, row, part, tag or schema changes.
>>>>>>> REPLACE

### X4 — Script Modifications change map: add the X line
<<<<<<< FIND
- **Cycle 11 W (glyph swap only; "Cycle 11 W" below):** Content, CargoService, HudController and ShipwrightController, and 7 Edit texts.
=======
- **Cycle 11 W (glyph swap only; "Cycle 11 W" below):** Content, CargoService, HudController and ShipwrightController, and 7 Edit texts.
- **Cycle 11 X (one DisplayName; "Cycle 11 X" below):** Content only.
>>>>>>> REPLACE

### X5 — Script Modifications: a tiny "Cycle 11 X" block after "Cycle 11 W" (before "Cycle 9")
<<<<<<< FIND
**Cycle 9** (M2 Fight, TYPE B). CURRENTLY = the cycle-8 mirror at commit 3e1fc9e, 20 scripts. The rules are in Scripts Detail; this list is the change map.
=======
**Cycle 11 X** (one DisplayName, C-SYSTEMIC; UI Brief, M4 tab arithmetic). CURRENTLY = mirror 11c (commit 499bff6, 36 scripts).
- **Content** (`ReplicatedStorage.Shared.Config.Content`).
  - CURRENTLY: `{ Id = "Midnight", DisplayName = "Midnight", Color = "2B3A67", PriceDoubloons = 150 },` (Content.luau:452). ShipwrightController writes `row.DisplayName` into each tile's NameLabel (ShipwrightController.client.luau:747), and "Midnight" measured 61.0 px against the 57.9 px HullStripes tile (ui-designer, cycle 11, ISSUES #1 MEDIUM).
  - CHANGE: `{ Id = "Midnight", DisplayName = "Night", Color = "2B3A67", PriceDoubloons = 150 },` (the Game Master's one-line fix in Studio). The Id, Color, price, row order, row count and asserts are unchanged. The file is 3 bytes shorter, and no line number moves.
  - READS: nothing new. NameLabel is the only place an option row's DisplayName reaches the screen. CargoService's ObjectText reads TreasureTypes DisplayNames, not option rows.
  - EDGE CASES:
    - Tiles are named by Id, and every lookup, remote index, ownership key and save uses the Id. So every walkthrough read that names the tile is unchanged: `Options.Midnight` (Part A step 12, Part B step 3), `stripe=Midnight`, `owned` contains Midnight (Part B step 5), and drill T4's `(1,7)` (Midnight, 150).
    - A saved `ownedCosmetics.Midnight` or `loadout.hullPaint = "Midnight"` loads as before: no migration and no schema change.
    - "Night" is unique among the 20 option DisplayNames, and no Content assert reads DisplayName.
- The other 35 scripts stay byte-identical to mirror 11c. There is no new local, remote, Balance key, Content row, part, tag or schema change.

**Cycle 9** (M2 Fight, TYPE B). CURRENTLY = the cycle-8 mirror at commit 3e1fc9e, 20 scripts. The rules are in Scripts Detail; this list is the change map.
>>>>>>> REPLACE

CONCERNS:
- Item 4 grep (case-insensitive "midnight" and "Night" over the whole document): "Midnight" appears as on-screen text in only 2 places, line 3801 (X1) and the line-4890 fallback sentence (X2). The other five lines (9230, 9357, 9372, 9377, 9381) are walkthrough reads by Id or instance name, so they stay as they are. Line 871's "night storms" has nothing to do with the tile. In the mirror, `row.DisplayName` reaches a tile only at ShipwrightController.client.luau:747. No Toast, Messages row or BuyButton format includes an option's name.
- LOW: "Night" itself was never measured. It must be narrower than "Midnight", because it drops "Mid" and capitalises the n, so I did not write a measured width into the document. If you want the number, run one Edit read: `game:GetService("TextService"):GetTextSize("Night", 14, Enum.Font.GothamBold, Vector2.new(10000, 10000)).X` (expect <= 57.9). Use the legacy Enum.Font overload, because the Font-struct overload errors in the Edit sandbox.
- LOW (optional, not patched): Part A step 12's layout read checks tile bounds, not text. Adding `Options.Midnight.NameLabel.Text = "Night"` to that same Client read would prove X on the rendered path. I left it out because this series keeps the walkthrough's by-Id reads unchanged. Your call.
- Timing: `gamemaster/src-mirror/ReplicatedStorage/Shared/Config/Content.luau:452` already read `DisplayName = "Night"` in the working tree during this run. My first grep, earlier in the same run, found "Midnight" there. X5's CURRENTLY therefore quotes mirror 11c at commit 499bff6, not the working tree.
- Routing, not architecture: the ui-designer's new gotcha (the Font-struct `GetTextSize` overload fails with "Unable to cast Font to Font" in the Edit sandbox, and the legacy Enum.Font overload works) belongs under luau-notes KNOWN GOTCHAS, if you choose to route it there.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
