<!-- Filed by the Game Master from ui-designer's returned message (its harness writes no report files). 2026-11-12. Verbatim in substance. -->

=== UI REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits pre-K3, R2-K2-TILES judgement, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); Edit throughout; no play session
Architecture: reports/v1/roblox-architect-class-kits.md s8 + game-master-class-kits-amendments.md A1-A4 + ui-designer-k2.md + luau-scripter-k2-fix2.md (CHOSEN PERK LAYOUT)

UI DESIGNED: 0 elements modified (judgement only; temporary clones, all destroyed)

JUDGEMENT: (a) KEEP Theme.ClassKits.StartItemsWithKit = { Position = UDim2.fromScale(0.03, 0.44), Size = UDim2.fromScale(0.32, 0.18) }. R2-K2-TILES closes as accepted; no row change for luau-scripter.

WHAT WAS LOOKED AT:
- Icons: renderClass3D (MetaUI:756-760) sets Kit1..Kit3 from row.Kit via UIKit.SetIcon("Item_<id>"). Every Item_ key is a 64 px pixel-art atlas cell (IconRects.Atlas). Icon3D re-skins the same labels in a running game; the stills show the atlas cells.
- Start items per class:

  | Class | Start items |
  |---|---|
  | Brawler | WoodSword, Steak, Wool |
  | Builder | Wool, Wood, WoodSword |
  | Miner | WoodPickaxe, WoodSword, Wool |
  | Scout | WoodSword, Steak, Wool |
  | Knight | StoneSword, WoodSword, Steak |
  | Forager | IronAxe, Steak, Wood |
  | Medic | GoldenApple, WoodSword, Steak |
  | Tank | WoodSword, Steak, Wool |

- Rendered clones of ClassCard Brawler, Forager, Medic and Knight at 772 (164.7x119.1), 844 (180.4x119.1) and desk (214.4x237.7), each with the Kit frame at StartItemsWithKit, ClassKitButton shown, and the class's real Perk text and atlas icons.
- screen_capture worked first try: three stills (all 12 cards at 1x; Forager, Medic and Knight at 3x).
- The Edit-mode require(Theme) is a stale cached copy with no ClassKits table, so the row values were taken from the Theme Source (line 1920). Theme was not edited.

NUMBERS (clones, card-relative px; they match the scripter's table):

| | 772 | 844 | Desk |
|---|---|---|---|
| Kit frame | 4.9-57.4 x 52.4-73.8 | 5.4-63.0 x 52.4-73.8 | 6.4-74.9 x 104.3-146.9 |
| start-item tile | 16.3 | 17.1 | 21.2 |
| portrait to frame | 1.2 | 1.2 | 33 |
| frame to Perk | 1.6 | 1.8 | 2.1 |
| frame to Kit button | 1.8 | 1.8 | 3.6 |
| Kit button to BuyButton | 3.3 | 3.6 | 4.3 |
| Kit button | 62x44 | 68x44 | 81x52 |
| overlaps (Icon, ClassName, Perk, Kit, ClassKitButton, BuyButton; 4 classes) | 0 | 0 | 0 |

READABILITY:
- The 44 px rule is for tap targets. Kit1..Kit3 are ImageLabels, not buttons, and they carry no text, so neither the 44 px nor the 14 pt rule applies.
- At 1x (16-17 px) the tiles read by colour and silhouette: red steak, yellow golden apple, white wool, brown log. Swords, pickaxe and axe are dark-on-dark, so the stone, wood and iron variants cannot be told apart. At 3x every icon is clear.
- That weakness already exists at the saved 19-21 px (a dark slate backdrop); the Kit button costs 16% of the size (19.4 → 16.3).
- The tiles are a secondary hint. The Perk line names the distinguishing item ("an iron axe and 2 Steak", "a Golden Apple"), and the hub's class strip shows the equipped class's items at about 45 px.
- The tight gaps (1.2-1.8 px) are all between touching card parts, none of them tap targets, and no rect overlaps. The Kit button keeps 44 px and 3.3 px from the BuyButton.

WHY NO NEW VALUE HELPS:
- Tile size is width-bound: a tile is 0.31 × the Kit frame width, and the frame is 0.32 of the card. The frame's right edge sits 1.6-2.1 px from the Perk, so the width cannot grow without overlapping the Perk. Height is not the limit (0.8 × 21.4 = 17.1 px).
- Best case, Size.X 0.325, gives about 16.6 px at 772 with a 0.7 px gap to the Perk: not worth the risk.
- A real gain needs a different card layout (a smaller portrait, or tiles off the card), an architect decision. Not recommended: the information is duplicated and the Kit button is K3 only.

OPTIONAL, NOT REQUIRED (experience-designer, any time): a lighter tile backdrop would help the sword-class icons at every size, including today's 19 px. It is a Kit1..Kit3 backdrop colour property, not Theme.ClassKits.

MOBILE / KID SAFETY:
- Perk TextFits 8/8 at 14 px (unchanged). Touch targets ≥ 44 (Kit button 44 on phones, 52 on desk); the tiles are not tappable.
- No TextBox; no purchase UI created or restyled; no nudges; photosensitivity-safe.

CLEAN-UP: the temporary ScreenGui TmpK2Tiles (12 card clones, 3 UIScale) was destroyed, with 0 T_* or TmpK2Tiles left. Saved values re-read: ClassCard_Brawler.Kit.Position (0.03, 0.66), ClassKitButton.Visible false. 144 scripts. No Source edits, new scripts, play session, save, publish or commit. Console: two lines from the designer's own failed attempts (a nil index on the stale Theme require, a child-name lookup), whose temporary instances were removed.

ISSUES: none (R2-K2-TILES accepted as designed)
WAITING ON AIDEN: none
READY FOR REVIEW

---
GAME MASTER VERIFICATION AND DECISION (2026-11-12, Edit):
- Verified: 144 scripts; no TmpK2Tiles, T_* or VW_ instance outside MaterialService; ClassCard_Brawler.Kit at (0.03, 0.66); ClassKitButton hidden; DevPlayLock nil.
- DECISION: accepted. R2-K2-TILES is closed as designed: the tiles are hints, not targets, their content is duplicated in the Perk, and no value fits better.
- The lighter tile backdrop is an optional polish note for experience-designer (buglist LOW R2-CLASSCARD-TILEBG); it affects today's live cards too, so it is not K2's.
