=== CYCLE 11 W PATCHES ===

### W1 — Changelog item 15 (V is scoped to V) and item 16: Cycle 11 W
<<<<<<< FIND
    - GuideView, GuideTrail and ShipwrightController stay byte-identical. There is no new top-level local, remote, Balance key, Content row, part, tag or schema change.
=======
    - GuideView, GuideTrail and ShipwrightController stay byte-identical in V (W below then changes one glyph in ShipwrightController). There is no new top-level local, remote, Balance key, Content row, part, tag or schema change.
16. **Cycle 11 W (glyph check).** The Build Order M4 step-4b captures showed the doubloon glyph as an empty box in DoubloonLabel, CargoLabel and the Bank ActionButton (`c11-gilded-lid-slot2.png`). The Game Master then drew every non-ASCII glyph the game uses in GothamBold at 40 px and captured them: 27 code points from the 36 scripts and 21 from the Edit UI and prompt texts (`gamemaster/reports/cycle-011/gamemaster-glyph-check.md`, `c11-glyph-check-all.png`). 35 of the 38 glyphs drawn render. Three render as an empty box:
    - U+1FA99 (coin, Emoji 13.0): the doubloon glyph on every M4 amount (Content, CargoService, HudController, ShipwrightController, five Edit labels and the template BankPrompt);
    - U+1FA9C (ladder, Emoji 13.0): the TutorialSteps Overboard Icon, live since M1;
    - U+2715 (multiplication x) in GothamBold: the cross after the floppy disk in ShipwrightGui's StatusIcon (M3, DataState Unsaved).
    - Emoji 12.0 glyphs render (U+1FA91 🪑, U+1F7E1 🟡), so the gap is Emoji 13.0 plus U+2715.
    - The replacements (the Game Master's decision, drawn and captured the same way in `c11-glyph-check-replacements.png`):
      - the doubloon is 🟡 (U+1F7E1), a plain gold disc. It reads as a coin, and with no "$" it has no cash or gambling look. "🟡 2400", "Buy 🟡 50" and "🧰 6/6 · 🟡 2400" all render;
      - the Overboard Icon is 🏊 (U+1F3CA, a swimmer: "Jump in, climb the ladder");
      - StatusIcon reads "💾❌" (U+274C, a red cross). U+2716 renders dark with low contrast, and U+2717 is also a box.
    - UTF-8 byte lengths do not change (4, 4 and 3 bytes), so no byte budget, file size or line number moves. The ui-designer's width arithmetic (UI Brief, M4) runs on the 🟡 strings at step 5. No width was ever measured on the box.
    - The document follows by one global replace, historical mentions included (for example DoubloonLabel's pre-round-2 text).
      - The UI Brief gains the glyph rule ("Glyphs"), which the ui-designer and the luau-reviewer enforce.
      - The playtester's Test 5 scans for the three code points (Build Order M4 step 6).
      - The UI Brief now gives CloseButton's text as "X" (U+58), as built.
    - The change is text only: 4 scripts (Content, CargoService, HudController, ShipwrightController) and 7 Edit texts ("Cycle 11 W" in Script Modifications). There is no new local, remote, Balance key, Content row, part, tag or schema change. Severity MEDIUM: nothing was blocked, but every doubloon amount showed a box.
>>>>>>> REPLACE

### W2 — Content Label: the doubloon mark
<<<<<<< FIND
  - The bank's lid pop confirms a value already shown and never reveals one.
=======
  - [cycle 11 W] Every doubloon amount is marked with 🟡 (U+1F7E1), a plain gold disc with no "$", sparkle or shine, so an amount reads as a score, not cash.
  - The bank's lid pop confirms a value already shown and never reveals one.
>>>>>>> REPLACE

### W3 — UI Brief: the general glyph rule
<<<<<<< FIND
- **Tutorial guide (cycle 5).** One cue at a time.
=======
- **Glyphs (cycle 11 W).** Every glyph a player sees must render in the engine font set (GothamBold plus the engine emoji font). This covers:
  - GuiObject Text, and ProximityPrompt ActionText and ObjectText;
  - the Content strings (Icon, Hint, Messages Text, DisplayName);
  - every format string a script writes into any of them.
  - Known empty boxes, never to be used: U+1FA99 (coin), U+1FA9C (ladder) and U+2715 (multiplication x, in GothamBold).
  - Emoji 13.0 and later is not safe. Every Emoji 12.0-or-earlier glyph the game used rendered in the cycle-11 check.
  - The doubloon glyph is 🟡 (U+1F7E1) wherever a doubloon amount shows.
  - A glyph new to the game is drawn in GothamBold at 40 px and captured before it ships (the method in `gamemaster/reports/cycle-011/gamemaster-glyph-check.md`). A box on screen is a MEDIUM finding.
  - Enforcement:
    - The ui-designer checks every capture for a box and reports one under MOBILE SAFETY. It never changes Text, so the Game Master routes the swap to the luau-scripter.
    - The luau-reviewer checks every new string literal.
    - The playtester's Test 5 scans for the three known code points (Build Order M4 step 6).
- **Tutorial guide (cycle 5).** One cue at a time.
>>>>>>> REPLACE

### W4 — UI Brief M3: CloseButton reads "X", as built
<<<<<<< FIND
        CloseButton  TextButton Size (0.2,1) "✕", LayoutOrder last (built in Edit)
=======
        CloseButton  TextButton Size (0.2,1) "X" (U+58, as built; cycle 11 W), LayoutOrder last (built in Edit)
>>>>>>> REPLACE

### W5 — UI Brief M4 Kid safety: pointer to the rule
<<<<<<< FIND
    - one glow colour for all chests.
=======
    - one glow colour for all chests;
    - every glyph renders, and the doubloon is 🟡 (UI Brief, "Glyphs"; cycle 11 W).
>>>>>>> REPLACE

### W6 — Script Modifications, Cycle 11 change map: HudController and the W line
<<<<<<< FIND
HudController changes only by its own V fix ("Cycle 11 V" below).
=======
HudController changes only by its own V fix ("Cycle 11 V" below) and by the W glyph swap.
- **Cycle 11 W (glyph swap only; "Cycle 11 W" below):** Content, CargoService, HudController and ShipwrightController, and 7 Edit texts.
>>>>>>> REPLACE

### W7 — Script Modifications, Cycle 11 V: the byte-identical statement scoped to V
<<<<<<< FIND
- GuideView, GuideTrail, GuideTrailRules and ShipwrightController stay byte-identical.
=======
- GuideView, GuideTrail, GuideTrailRules and ShipwrightController stay byte-identical in V. ("Cycle 11 W" below then swaps ShipwrightController's doubloon glyph, text only.)
>>>>>>> REPLACE

### W8 — Script Modifications: the Cycle 11 W block
<<<<<<< FIND
**Cycle 9** (M2 Fight, TYPE B). CURRENTLY = the cycle-8 mirror at commit 3e1fc9e, 20 scripts.
=======
**Cycle 11 W** (glyph check, C-SYSTEMIC; UI Brief, "Glyphs"). CURRENTLY = mirror 11b (commit 2bc4d22, 36 scripts).
- This is a glyph swap only, in 4 scripts and 7 Edit texts:
  - in the scripts, U+1FA99 → 🟡 (U+1F7E1) and U+1FA9C → 🏊 (U+1F3CA);
  - in one Edit text, U+2715 → ❌ (U+274C).
- Every occurrence in each Source changes, comments included, so the Test 5 scan reads 0. After the swap the scripts hold 15 🟡 (Content 3, CargoService 1, HudController 4, ShipwrightController 7) and 1 🏊 (Content).
- The byte lengths match (4 → 4, 4 → 4, 3 → 3), so every file keeps its size and its line numbers. No logic, top-level local, remote, Balance key, Content row, part, tag or schema changes.
- The other 32 scripts stay byte-identical to mirror 11b.

- **Content** (`ReplicatedStorage.Shared.Config.Content`).
  - CURRENTLY: U+1FA99 appears in three places: Messages Banked "+{arg} <U+1FA99> banked!" (Content.luau:243), NeedDoubloons "Find {arg} more <U+1FA99>" (:249), and the TreasureSteps BankIt Icon (:380). U+1FA9C is the TutorialSteps Overboard Icon (:198).
  - CHANGE: Banked, NeedDoubloons and the BankIt Icon take 🟡, and the Overboard Icon takes 🏊. Text only: Ids, row order, row counts and the asserts are unchanged.
- **CargoService** (`ServerScriptService.Services.CargoService`).
  - CURRENTLY: `VALUE_SUFFIX` (CargoService.luau:49) is a space plus U+1FA99. It ends every chest PickupPrompt ObjectText.
  - CHANGE: `local VALUE_SUFFIX = " 🟡"`.
- **HudController** (`StarterGui.ShipHud.HudController`).
  - CURRENTLY: `CARGO.DoubloonFormat` and `CARGO.CargoFormat` (HudController.client.luau:390-391) carry U+1FA99, and so do two comments (:664, :847).
  - CHANGE: `DoubloonFormat = "🟡 %d"` and `CargoFormat = "🧰 %d/%d · 🟡 %d"`, plus 🟡 in both comments.
- **ShipwrightController** (`StarterGui.ShipwrightGui.ShipwrightController`).
  - CURRENTLY: `PRICE_FORMAT`, `WALLET_FORMAT`, `BUY_FORMAT` and `SHORT_FORMAT` (ShipwrightController.client.luau:59-62) carry U+1FA99, and so do three comments (:21, :267, :268).
  - CHANGE: `PRICE_FORMAT = "🟡 %d"` (its trailing comment stays), `WALLET_FORMAT = "🟡 %d"`, `BUY_FORMAT = "Buy 🟡 %d"`, `SHORT_FORMAT = "Find %d more 🟡"`, plus 🟡 in the three comments.
- **Edit texts** (luau-scripter, one execute_luau chunk in Edit; no script):
  - U+1FA99 → 🟡 in the Text of `StarterGui.ShipHud.DoubloonLabel`, `ShipHud.CargoLabel`, `ShipwrightGui.Panel.WalletLabel`, `Panel.BuyButton` and `Panel.Options.OptionTemplate.PriceLabel`;
  - U+1FA99 → 🟡 in `ServerStorage.ShipTemplates.Sloop.HoldHatch.BankPrompt.ActionText` ("🟡 Bank");
  - U+2715 → ❌ in `StarterGui.ShipwrightGui.Panel.StatusIcon.Text` ("💾❌");
  - `ShipwrightGui.Panel.SlotTabs.CloseButton.Text` stays "X". `ServerStorage.M4TemplateBackup` is the pre-M4 template with no BankPrompt, so it is left untouched.
- READS: nothing new.
- EDGE CASES:
  - HudController copies `prompt.ActionText` into ActionButton (HudController.client.luau:1539-1540), so ActionButton reads "🟡 Bank" with no code change. Every runtime ship clones the template.
  - No script compares a prompt or label text with a doubloon string, so no lookup changes.
  - Under Unsaved, DoubloonLabel's grey TextColor3 (#9AA0A6) tints only the number. An emoji keeps its own colours: the replacements capture draws 🟡 yellow beside amber text. The NotSavingBank toast still carries the message.

**Cycle 9** (M2 Fight, TYPE B). CURRENTLY = the cycle-8 mirror at commit 3e1fc9e, 20 scripts.
>>>>>>> REPLACE

### W9 — Build Order M4 step 4, reviewer focus (Kid safety): the glyph rule
<<<<<<< FIND
     - **Kid safety:** R1 and R3 are clean; no TextBox; nothing sold for Robux; no PolicyService need; the word and glow rules (Content Label).
=======
     - **Kid safety:** R1 and R3 are clean; no TextBox; nothing sold for Robux; no PolicyService need; the word and glow rules (Content Label); [cycle 11 W] the glyph rule (UI Brief, "Glyphs"): no U+1FA99, U+1FA9C or U+2715 in any string literal, and 🟡 for the doubloon.
>>>>>>> REPLACE

### W10 — Build Order M4 step 4, reviewer focus (Client): HudController's W change
<<<<<<< FIND
         - HudController changes only in `CARGO.StowChestStepId`, hideFinder and the CargoCount-edge refreshMarker (V);
=======
         - HudController changes only in `CARGO.StowChestStepId`, hideFinder and the CargoCount-edge refreshMarker (V), and in its doubloon glyph (W: `CARGO.DoubloonFormat`, `CARGO.CargoFormat` and two comments);
>>>>>>> REPLACE

### W11 — Build Order M4 step 5, ui-designer: the glyph rule and the pre-W captures
<<<<<<< FIND
     - Run the gambling-look check.
=======
     - Run the gambling-look check and the glyph rule (UI Brief, "Glyphs"; cycle 11 W).
       - The step-4b PNGs predate W. Their doubloon boxes are the known, fixed finding, not a new one, and the lid and carry judgements made on them stand.
       - Before this call, the Game Master repeats step 4b items 1-3, 5 and 6 once after the W swap. It saves the item-3 frame as `gamemaster/reports/cycle-011/c11-glyph-post-w.png`, with DoubloonLabel, CargoLabel, the "🟡 Bank" ActionButton and the default prompt billboard in view, and names that PNG in the Task. The ui-designer judges the glyphs on it and runs the width arithmetic on the 🟡 strings.
>>>>>>> REPLACE

### W12 — Build Order M4 step 6, roblox-playtester Test 5: the glyph scan
<<<<<<< FIND
       - The 7-tile layout itself is read in Part A step 12.
=======
       - The 7-tile layout itself is read in Part A step 12.
       - Cycle 11 W (UI Brief, "Glyphs"): one Edit chunk counts the strings that contain `utf8.char(cp)` (plain `string.find`) for cp in {0x1FA99, 0x1FA9C, 0x2715}, over every LuaSourceContainer Source under ServerScriptService, ReplicatedStorage, StarterPlayer, StarterGui and ServerStorage (Content's rows included) and every Text, ActionText and ObjectText of a TextLabel, TextButton or ProximityPrompt under StarterGui, Workspace and ServerStorage.ShipTemplates; expect 0.
>>>>>>> REPLACE

GLOBAL REPLACE:
```
GLOBAL REPLACE:
- "🪙" -> "🟡" (expected count 36)
- "🪜" -> "🏊" (expected count 1)
- "💾✕" -> "💾❌" (expected count 4)
```
- These counts hold after W1-W12. The patches add none of the three and remove none: the only literal U+2715 they remove is CloseButton's bare glyph in W4, which is not part of "💾✕". Where the counts come from:
  - "🪙": 30 lines, with two each on lines 3304, 4823, 4832 and 4859 and three on 4862;
  - "🪜": line 3691;
  - "💾✕": lines 2842, 4789 and twice on 4832.
- After the replace, the document holds no literal U+1FA99, U+1FA9C or U+2715. The deliberate mentions are all written as code points: item 16, the "Glyphs" rule, W8, W9 and the Test 5 line.

CONCERNS:
- **Glyph choices: I agree with all three and propose no change.**
  - 🟡 is the plainest renderable coin: no "$", no sparkle. It matches the Content Label's "plain earned number" rule, and W2 puts that in the Content Label.
  - 🏊 matches the Overboard hint ("Jump in") better than 🌊.
  - ❌ is the only high-contrast cross that renders.
- **LOW, unverified: phones.** The check ran in Studio on Windows only. Roblox ships its fonts with the client, so phones should match, but no device capture proves it, and the MCP has no device emulation. W11's post-W capture also covers the default ProximityPrompt billboard, which draws in the engine's prompt font rather than GothamBold. The emoji comes from the same fallback, and that frame proves it.
- **LOW, next_planned candidate: an allowlist scan.** Test 5 only scans for the three known code points, so a new Emoji 13.0 glyph added later would only be caught by the capture rule or the reviewer. A stronger check would require every non-ASCII code point in the scripts and Edit texts to be in the rendered set: the 35 that passed plus 🟡, 🏊 and ❌.
- **Accepted: the global replace rewrites history.** Historical lines (for example "Before round 2 it read ...") will show 🟡 and ❌ where the build once held the box glyphs. Item 16 says this.
- **Process: the swap changes 4 scripts after both review PASSes.** CLAUDE.md step 4 needs a re-review. The scope is small, and the reverse-substitution proof below makes it mechanical.

Verify (luau-scripter; the Game Master checks):
- **luau-scripter:**
  - Each of the 4 scripts keeps its `#Source` exactly (mirror 11b sizes).
  - `script_grep` finds 🟡 in exactly Content (3), CargoService (1), HudController (4) and ShipwrightController (7), and 🏊 once in Content.
  - The W12 chunk returns 0 for all three code points.
  - The 7 Edit texts read "🟡 0" (DoubloonLabel), the 🟡 CargoLabel sample, the 🟡 WalletLabel / BuyButton / PriceLabel samples, "🟡 Bank" (BankPrompt ActionText) and "💾❌" (StatusIcon). CloseButton reads "X".
  - StyLua and Selene are clean on the 4 files, and `--!strict` stays on line 1.
- **Game Master:**
  - Take mirror 11c and run mirror-gate. It must PASS with no new finding: no remote, schema or formatting change.
  - Reverse-substitution proof: in each of the 4 changed mirror files, replace every 🟡 with U+1FA99 and every 🏊 with U+1FA9C. Each file must then equal `git show 2bc4d22:<path>` byte for byte. Neither glyph existed in mirror 11b, so the proof is exact. The other 32 files must be identical to 11b.
  - Take the W11 post-W capture (`c11-glyph-post-w.png`): DoubloonLabel, CargoLabel, the ActionButton and the prompt billboard show 🟡, not a box.
  - After W1-W12 and the GLOBAL REPLACE, grep architecture.md for the three literal glyphs: 0 each. Each FIND matched exactly once in order: W1 at line 825 through W12 at line 7166, all checked at f0994f3.

Routing:
- **luau-scripter** (already applying the swap in parallel): the Script Modifications "Cycle 11 W" block is the spec for its work. The block matches the Game Master's list, so no extra work arises. CloseButton needs no change.
- **Game Master:** apply W1-W12, then the GLOBAL REPLACE. Then run mirror 11c, mirror-gate and the reverse-substitution proof, and take the post-W capture before the ui-designer call.
- **luau-reviewer:** a glyph-only re-review of the four diffs, with the proof attached. One reviewer in client scope covers HudController and ShipwrightController; Content and CargoService are text-only.
- **ui-designer:** Build Order M4 step 5 as patched (W11).
- **roblox-playtester:** Test 5 as patched (W12).
- **world-builder:** no work.
- Report path: gamemaster/reports/cycle-011/roblox-architect-w.md. I have no Write tool, so the Game Master files this message verbatim.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
