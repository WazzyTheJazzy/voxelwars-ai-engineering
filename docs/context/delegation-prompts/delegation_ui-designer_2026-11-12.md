# ui-designer: Judge class card start-item tiles

2026-11-12T18:05:45.110Z · session 07ec0b0e · 3259 characters

---

Cycle: VoxelWars Release 2 "Wardrobe", Class Kits pre-K3, the start-item tile size on a Kit-on-offer class card (judgement), 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). Re-list first. Studio is in Edit; stay in Edit. No play session.
Report path: T-Interactive/games/voxelwars/reports/v1/ui-designer-k2-tiles.md (return the text; the Game Master files it)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-class-kits.md (section 8 UI) + reports/v1/game-master-class-kits-amendments.md (A1-A4) + your earlier K2 report reports/v1/ui-designer-k2.md
Task: judge buglist R2-K2-TILES and recommend keep or a value change.

THE ITEM (reports/v1/luau-scripter-k2-fix2.md, "CHOSEN PERK LAYOUT"; read it first):
- To keep the Perk full width, a class card that shows its ClassKitButton moves the start-item frame (ClassCard_<Id>.Kit, holding Kit1..Kit3 icons) up under the portrait to Theme.ClassKits.StartItemsWithKit = { Position = UDim2.fromScale(0.03, 0.44), Size = UDim2.fromScale(0.32, 0.18) }. ClassKitButton takes its old place left of the BuyButton.
- The tiles shrink while the button shows:

  | | 772 | 844 | Desk |
  |---|---|---|---|
  | Saved tile | 19.4 px | 21.3 px | 25.3 px |
  | With the Kit button | 16.3 px | 17.2 px | 21.3 px |

- Gaps at 772 are tight: portrait to the chip frame 1.2 px (to the tiles 3.3); tiles to the Kit button 4.7; chip frame to the Perk box 1.7.
- With the button hidden (the live state today, rows as shipped) the card is unchanged.
- The Kit button shows only while a Kit is on offer, which is K3.

WHAT TO DO:
1. Look at the real start-item icons. renderClass3D (MetaUI ~:756-760) sets Kit1..Kit3 images from the class's start items; read which icons each class gets.
2. Render a card in the Kit-on-offer layout at 772x332 and 844x332 content, and at the desk, on a temporary clone only:
   - in Edit, a temporary ScreenGui under StarterGui shows in the viewport when StarterGui.ShowDevelopmentGui is on;
   - set the clone's Kit frame to StartItemsWithKit, show its ClassKitButton, and fill Kit1..Kit3 with that class's real icons;
   - screen_capture it if the capture works; if it times out twice, judge from the measured rects.
   Look at at least two classes with busy icons. Destroy every temporary instance.
3. Judge: are 16-17 px tiles readable on a phone as start-item hints? The 44 px rule is for tap targets and these are not tappable; check that.
4. Recommend one of:
   - (a) keep;
   - (b) a new StartItemsWithKit value (Position/Size), with measured rects proving no overlap with the Icon, ClassName, Perk, ClassKitButton or BuyButton at 772, 844 and desk, and the resulting tile px;
   - (c) a different layout idea for the architect.
   Theme is a ModuleScript Source: do not edit it. Return the exact row for luau-scripter.

HARD RULES: no script Source edits, no new scripts (144 stay), saved instances unchanged (Visible flags as saved), no play session, execute_luau chunks short and non-yielding, no save, publish or commit, every temporary instance destroyed (report the clean-up).

Return the === UI REPORT === with the judgement, the numbers, any stills, the recommendation, WAITING ON AIDEN, and READY FOR REVIEW.
