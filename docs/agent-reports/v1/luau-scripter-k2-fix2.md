<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; hashes, rects and results verbatim in substance. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", build step K2 (Class Kits, client half), fix round 2 (two phone layout fixes), 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); Edit only, no play session
Architecture: roblox-architect-class-kits.md (section 8) + game-master-class-kits-amendments.md (A1-A4) + architecture-wardrobe.md (section 8); fixes from ui-designer-k2.md #1 and #2
Mode: E (fix round)
Task: close R2-K2-CHIPS and R2-K2-PERK, and make ui/99 judge both, each with a control.

RESULT: both defects fixed in Edit. ui/99 judges both; both new controls are flagged; every existing ui/99 run gives the same output as before.

SCRIPTS CREATED: none (three temporary checker ModuleScripts, ServerStorage.VW_Ui99A, VW_Ui99B, VW_Ui99ATail, were destroyed; 144 scripts).

SCRIPTS MODIFIED (pre-hash checked inside each write chunk):
- ReplicatedStorage.Shared.Theme: 72905 / 3163406311 / 2013 → 74025 / 1713140608 / 2046 [2 edits]
  - FIX 1: the six WardrobeOffer.Chips Collapsed rows, exactly as ui-designer specified (StyLua-formatted, after the PriceRow.AltLink row, Theme:1284-1313, with a 2-line comment).
  - FIX 2: `ClassKits.PerkWithKit` removed and replaced by `ClassKits.StartItemsWithKit = { Position = UDim2.fromScale(0.03, 0.44), Size = UDim2.fromScale(0.32, 0.18) }` (Theme:1918-1923).
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI: 92130 / 2208404615 / 2782 → 92452 / 2271069515 / 2787 [3 edits]
  - `perkBase` becomes `startItemsBase` (:161-162), and the renderClassKit comment is updated (:1285-1287).
  - renderClassKit no longer narrows the Perk. While ClassKitButton shows, it moves the card's `Kit` frame (the start-item chips) to StartItemsWithKit. While the button is hidden, it restores the frame's saved Position/Size (:1301-1309), using the same kept-base pattern.
- Read-back: bytes and djb2 equal the prepared files; `--!strict` on line 1; last lines `return Theme` / `return MetaUI`; loadstring compile only; Selene 0; StyLua clean.
- Unchanged (live): StatsService 40407/1721791440, MetaConfig 113701/1244387289, WardrobeLayout 7461/1329744869, and every other script.
- No new remote or script; no purchase, offer or copy change.

INSTANCES CHANGED:
- 8 × StarterGui.HubPanels.ClassesPanel.Body.ClassCard_<Id>.ClassKitButton (each checked against the expected before-values):
  - AnchorPoint (1,0) → (0,0)
  - Position {0.97,0},{0.2,0} → {0.03,0},{0.635,0}
  - Size {0.34,0},{0.42,0} → {0.38,0},{0.36,0}
  - Visible false unchanged
- Repo ui/32-class-kits.luau gets the same values (12915/2554819726 → 13033/45382091).
- ServerStorage.VoxelTest attribute WardrobeUi99 was rewritten by the room() run (last run pass=true, controlFailed=true).

WARDROBELAYOUT FINDINGS (code read in full, run on LockerPanel clones at 772 and 844):
1. "@UIListLayout" resolves through FindFirstChildOfClass to the Chips' one UIListLayout.
2. applyRows sets any key through a pcall'd assignment; the clone read Horizontal and Wraps=true.
3. Enter keeps every property any row touches (102, including the 8 new ones), and every Apply calls restore first. Side and Leave give back the saved Chips Position (0,8),(0,64) and Size (1,-16),(0,194), each Chip's Size (1,0,0,44), and the list's Vertical / Wraps=false. Proof: "Side == saved: true" and "Leave == saved: true" at both sizes.
- No Side or Expanded rows needed. Expanded applies Collapsed then Expanded rows, and WardrobeOffer has no Expanded rows.
- Expanded with the offer showing: 772 Chip1 8-383/58-94, Chip2 389-764/58-94, Chip3 8-383/100-136, Chip4 389-764/100-136, 0 faults; 844 8-419 and 425-836 on the same rows, 0 faults.

CHOSEN PERK LAYOUT: the Perk stays full width. ClassKitButton takes the start-item chips' place at the left of the BuyButton's row, and the chips (the Kit frame) move up under the portrait while the button shows. The BuyButton, Icon, ClassName and Perk keep their saved places. Cards are 164.7x119.1 at 772, 180.4x119.1 at 844 and 214.4x237.7 at the desk; there is no free 44 px spot as saved. Measured on clones with each class's real Desc and "KIT OWNED" (card-relative px):

| | 772 | 844 | Desk |
|---|---|---|---|
| Perk (full width) | 59-161 x 24-74 (102x50) | 65-177 x 24-74 (112x50) | 77-210 x 48-147 (133x100) |
| ClassKitButton | 5-68 x 76-120 (63x44) | 5-74 x 76-120 (69x44) | 6-88 x 151-203 (81x52) |
| BuyButton (unchanged) | 71-160 x 76-120 (89x44) | 78-175 x 76-120 (97x44) | 92-208 x 151-203 (116x52) |
| Kit frame while shown | 5-58 x 52-74 | 5-63 x 52-74 | 6-75 x 105-147 |
| start-item tile (saved) | 16.3 px (19.4) | 17.2 px (21.3) | 21.3 px (25.3) |
| Perk TextFits ≥ 14 px | 8/8 | 8/8 | 8/8 |
| overlaps (Icon, ClassName, Perk, Kit, BuyButton, ClassKitButton) | 0 | 0 | 0 |

- Smallest gaps at 772: portrait to chips 1.2 px (to the tiles 3.3); tiles to Kit button 4.7; Kit button to BuyButton 3.3; chips to Perk 1.7.
- "KIT OWNED" and "Kit" fit at the 14 px floor.
- Button hidden (today's live state): 8 of 8 cards have the Kit frame at its saved (0.03,0.66)/(0.38,0.30) and the Perk at (0.36,0.2)/(0.62,0.42); 0 ClassKitButtons visible.
- The shipped narrowed Perk (0.26) was 43x50 at 772 and 47x50 at 844: 6 of 8 and 5 of 8 did not fit; 0 failed at the desk.
- Rejected:
  - Narrowing the Perk about 8 px: the tiles still shrink to about 17 px.
  - Hiding the start items: drops information, so it is the GM's call.
  - A header or corner spot: the ClassName row is 19 px, and there is no 44 px corner.
  - A tab outside the card: the gaps are 5-7 px.
  - No copy change was needed.

CHECKER (ui/99-mobile-check.luau 60076/1434522035 → 68364/782878661, 1461 lines):
- room(): the Chips info line is now a judged check on the Collapsed sheet with the offer, all four chips and both price buttons plus AltLink showing.
  - Every Chip must lie inside the sheet and not intersect PriceRow, GemButton, RobuxButton or AltLink. Expanded is reported as info.
  - The chip control undoes every WardrobeOffer.Chips* row (back to the saved values) and must fault at both phones.
  - controlFailed is true only when both the 200 px sheet control and the chip control are flagged (control.sheetFailed, control.chipsFailed). Existing lines are byte-identical; one line is added per phone.
- kits(): cards are laid out as MetaUI lays them out (Kit frame at StartItemsWithKit, button at its saved place, each class's own Desc in its Perk).
  - Judged: overlap across Icon, ClassName, Perk, Kit, BuyButton and ClassKitButton, and that every Perk fits (TextFits, floor ≥ 14, box ≥ 14).
  - The Perk control (the old 0.26, 0.42) must fail for at least one class at each phone.
  - FAIL if StartItemsWithKit is missing.
- Run as two chunks (split99.mjs, comment lines stripped), each required from a temporary ModuleScript whose Source hash matched the local chunk: A 44089/321004578, B 17612/2052951837.
- Before (old state):
  - room FAIL with 9 judged faults per phone. Chip2 crosses PriceRow, Gem and Robux by 196x12 and AltLink by 160x6, which is new: ui-designer listed only Chip3 and Chip4. Chip3 crosses them by 196x38 and 160x32. Chip4 is off the sheet (y 214-258).
  - kits FAIL (StartItemsWithKit missing).
- After: unchanged lines are HubHud 0; ModePicker, ClassesPanel, UpgradesPanel, LockerPanel, CratesPanel, IndexPanel 0; ShopPanel 15/24 and ItemShop 44 (known R2-UI99-SHOP); Moments 0; MatchHud 0; CROWDING PASS; TrainingHud PASS; the room's existing lines.
- After, room: PASS, sheet control and chip control both flagged.
  - 772: Collapsed 0 faults (Chip1 8-383/58-94, Chip2 389-764/58-94, Chip3 8-383/100-136, Chip4 389-764/100-136), Expanded 0, control 9.
  - 844: Collapsed 0, Expanded 0, control 9.
- After, kits: PASS, the GemButton-on-Title control and the Perk control both flagged, text floor 14.

| | KitCards | Try / Gem | Bundle | ClassKitButtons | Perks fit | Control unfit | Issues |
|---|---|---|---|---|---|---|---|
| Phone772 | 669x112 | 107x56 / 107x56 | 157x50 | 63x44 | 8/8 | 6/8 | 0 |
| Phone844 | 734x122 | 117x61 / 117x61 | 172x55 | 69x44 | 8/8 | 5/8 | 0 |
| Desk | 433x160 | 130x48 / 134x48 | 205x66 | 81x52 | 8/8 | 0/8 | 0 |

SCRATCH MIRROR AND GATE (scratchpad\workk2b):
- Dump K2b1794500473 (no yields; 144 scripts, 18 pages): mirror_from_log 19 tags 0 bad; write-mirror exit 0.
- Diff vs the committed mirror: only Theme, MetaUI and the manifest.
- mirror-gate on the copy: MIRROR GATE PASSED, 0 findings (schema v3 ac396a5502ad4479 = previous).

ISSUES:
#1 [LOW]: the start-item tiles shrink while the Kit button shows (19.4→16.3 px at 772, 21.3→17.2 at 844, 25.3→21.3 at the desk), only while a Kit is on offer. Fix: a visual judgement at K3 with real art (ui-designer / experience-designer); a Theme row value.
#2 [LOW]: a stuck thread from the first layout-check chunk waits forever on a destroyed ServerStorage.VW_LayoutCheck.Shared:WaitForChild("ClassKits"); it touches nothing in the DataModel and a Studio restart clears it. Fix: none needed.
#3 [LOW]: long chunks (the ui/99 room block, about 4.5 s) return "Target is not reachable" while Studio sits behind another window, although they finish. Fix: run ui/99 from a temporary ModuleScript, store the output in an attribute and print VWUI99|<tag>| lines, read them with workk2b\ui99_from_log.mjs, then destroy the module.
#4 [MEDIUM, carried from K2 #1]: play-session proofs still not run (C150 play half, C133, C31, C46, C47). Fix: Game Master, with no game in front and the display awake.

WAITING ON AIDEN:
- None new. The edits sit unsaved in the Team Create session; ask 45 unchanged.

ROLLBACK:
- Theme and MetaUI: write workk2b\Theme.pre.luau and MetaUI.pre.luau back (72905/3163406311, 92130/2208404615).
- The 8 ClassKitButtons: AnchorPoint (1,0), Position (0.97,0.2), Size (0.34,0.42).
- ui/32 and ui/99: git.

TOTAL: 2 scripts modified (+38 lines), 8 instances changed, 2 repo chunks updated
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-12, Edit):
- Live: Theme 74025/1713140608 and MetaUI 92452/2271069515 (first `--!strict`, last `return …`).
- Unchanged: WardrobeLayout 7461/1329744869, MetaConfig 113701/1244387289, StatsService 40407/1721791440.
- 144 scripts, 0 TextBox, no VW_ instance outside MaterialService, DevPlayLock nil.
- All 8 ClassKitButtons: AnchorPoint (0,0), Position (0.03,0.635), Size (0.38,0.36), Visible false. Kit frames at the saved (0.03,0.66)/(0.38,0.30); Perks at (0.36,0.2)/(0.62,0.42).
- WardrobeOffer.Chips saved (0,8),(0,64) / (1,-16),(0,194), list Vertical, Wraps false; WardrobeOffer hidden.
- Repo ui/32 13033/45382091 and ui/99 68364/782878661 match the report.
- Fresh no-yield dump GMk2g1794500724 (144 scripts, 18 pages, 0 bad) → write-mirror exit 0. The mirror's Theme and MetaUI are byte-identical to workk2b's post files; only Theme, MetaUI and the manifest changed.
- mirror-gate: MIRROR GATE PASSED, 0 findings (reports/v1/gate-k2-fix2.json).
- DECISION: accepted for review round 3. #1 recorded for K3's visual judgement. #2 and #3 are tool notes (run sheet). #4 stays R2-K2-PLAY.
