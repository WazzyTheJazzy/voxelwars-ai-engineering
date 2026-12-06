<!-- Filed by the Game Master from luau-reviewer's returned message (its harness forbids writing report files). 2026-11-12. Verbatim in substance. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", K2, review round 3, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Architecture: reports/v1/roblox-architect-class-kits.md + reports/v1/game-master-class-kits-amendments.md (A1-A4) + architecture-wardrobe.md (sections 6-8)
Task: review luau-scripter fix round 2 (the WardrobeOffer.Chips Collapsed rows, PerkWithKit → StartItemsWithKit, the renderClassKit change, the new ClassKitButton places); verdict for K2.
Scope: FOCUSED.
- Read in full: WardrobeLayout (260 lines).
- Read in part: the full Theme and MetaUI diffs against HEAD 322db927; MetaUI 720-770 and 1282-1314 live; the ui/32 diff; the ui/99 control code at 878-935, 1000-1110 and 1380-1449.
- 7 integration points: every writer of ClassCard_<Id>.Kit; every reader of PerkWithKit and StartItemsWithKit; the Stagger lift; WardrobeLayout Enter/Apply/Leave; the live properties of all 8 class cards; the saved Chips and UIListLayout values; the TextBox count.
- Out of scope: everything rounds 1 and 2 passed. Live hashes are unchanged for MetaConfig 113701/1244387289, Rewards 50417/3295405079, KitProbe 24376/752794633, KitHarness 55856/1972860636, StatsService 40407/1721791440 and WardrobeLayout 7461/1329744869.
Completeness: every changed line read. Theme 74025/1713140608 and MetaUI 92452/2271069515 live, each `--!strict` on line 1 and ending `return Theme` / `return MetaUI`, equal to the Game Master's post-fix hashes.
Play session: none (Edit only; a game is in front).

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (remote-audit 0 on master, handlers 0 / callers 30; exploit-lint 0, content-lint 0, schema-guard 0 v3 = previous, selene 0, stylua 0; reports/v1/gate-k2-fix2.json)
- No remote, FireServer or handler added; the round 1-2 hand R1/R3 for ClassKit_Buy and Store_PromptProduct still holds.
- The preview R1 on TrainingHarness:4564 remains FALSE POSITIVE, with the Game Master's pipeline GATE-CLEAN pending (#1).

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: remote-audit still blind to Net.Get on master; the preview R1 at TrainingHarness:4564 still needs its GATE-CLEAN (carried from round 1 #3 / round 2 #2)
Location: T-Interactive/pipeline/lib/gates/remote-audit.mjs (master); ServerStorage.VoxelTest.TrainingHarness:4560-4569 (mirror: ServerStorage/VoxelTest/TrainingHarness.luau:4564)
Fix: Game Master (pipeline): merge af6cdc2a with a test-roots exemption for ServerStorage/VoxelTest, then re-run gates.test.mjs. No game code. Waiting on Aiden's OK.

R2-K2-CHIPS (round 2 LOW #1): FIXED by code (check 3); the ui/99 checker judges it with a control that really fails.
R2-K2-PERK: FIXED by code (checks 1 and 4).

THE FOUR CHECKS:
1. With the Kit button hidden (the live state), the class card is exactly as before.
   - renderClassKit (MetaUI:1301-1309) takes `base` from the Kit frame's own Position/Size the first time it sees the frame, reading before writing. So the base is the saved value even if the first render happens with the button shown (Studio DevKitSale or ShopPreview).
   - With `shown` false it writes that base back, which changes nothing. The Perk is no longer written at all, which matches pre-K2.
   - The only other game writer near the Kit frame is renderClass3D (MetaUI:756-760), which sets icons on Kit1..Kit3 and never Position or Size.
   - UIKit.Stagger lifts a card through a UIScale (UIKit:1224-1233), not through child Position.
   - No Theme.Phone row targets ClassesPanel, and ui/99 writes only on clones it destroys.
   - Live, all 8 cards: Kit at (0.03,0.66)/(0.38,0.30), Perk at (0.36,0.2)/(0.62,0.42), BuyButton at (0.43,0.635)/(0.54,0.36) unchanged, ClassKitButton Visible false.
   - startItemsBase is keyed by the 8 Kit frames, and HubPanels has ResetOnSpawn false, so at most 8 entries per session; no connection or task added.
2. No reader of the removed Theme.ClassKits.PerkWithKit.
   - script_grep "PerkWithKit" over all 144 Studio scripts finds no match, and the mirror has none.
   - Only ui/99 mentions it: a comment and the control's own literal `OLD_PERK_WITH_KIT = UDim2.fromScale(0.26, 0.42)`; ui/99 never indexes Theme for it.
   - StartItemsWithKit has one reader (MetaUI:1306) and one definition (Theme:1920); ui/99 fails cleanly if it is missing.
3. The Chips rows restore on Side and Leave (WardrobeLayout.luau read in full):
   - Enter (168-203) keeps the current value of every property any Elements row touches under Side, Collapsed or Expanded (185-191). That includes the six new rows, with `@UIListLayout` resolved via FindFirstChildOfClass (60-61). Enter restores first if entered before (169-171).
   - Apply (205-237) always calls `restore(store)` first (211), then applies only Side rows on the desktop (222-223). The Chips rows have no Side key, so the desktop gets the saved values: (0,8),(0,64) / (1,-16),(0,194), list Vertical, Wraps false, chips (1,0,0,44), all confirmed live.
   - Leave (239-247) restores everything and drops the store.
   - Expanded applies Collapsed then Expanded rows (224); WardrobeOffer has no Expanded rows, so it inherits the 2x2 grid (0 faults measured).
4. Nothing changes behaviour beyond layout, and neither button can swallow the other's taps (live, scale space, identical on all 8 cards):
   - ClassKitButton spans x 0.03-0.41 and BuyButton x 0.43-0.97, both at y 0.635-0.995. The 0.02 gap (3.3 px at 772) means no overlap, so ZIndex (Kit button 2, BuyButton 1, Sibling) never decides a tap.
   - Both buttons are Active true, and a hidden ClassKitButton takes no input.
   - The Kit frame while shown (x 0.03-0.35, y 0.44-0.62) clears the Icon (y to 0.43), the Perk (x from 0.36) and the button (y from 0.635). Its children are ImageLabels, Active false.
   - The handlers (MetaUI:2030 pressClassKit; Class_Unlock / Equip on the BuyButton) are unchanged. No purchase, offer, copy or remote change.
   - ui/99 controls really fail first:
     - the chip control (99:1028-1031) undoes every `WardrobeOffer.Chips*` row and must give more than 0 faults at both phones (1096-1101); it gave 9 per phone;
     - the Perk control (1415-1420) measures each Perk at the old 0.26x0.42 and must fail at least one class per phone (1426-1427); it failed 6/8 at 772 and 5/8 at 844;
     - both feed `pass` and `controlFailed` (1446; 1101).

KID SAFETY:
- Paid grants only in ProcessReceipt (ReceiptService:82, count 1), unchanged.
- PolicyService not applicable.
- Free text none (0 TextBox, live).
- Client-supplied amount/reward/position/outcome none (pack keys only).

VERIFIED CORRECT:
- No handler or caller changed. StatsService byte-identical; schema v3 = previous.
- startItemsBase bounded; no new connection, task or table. WardrobeLayout keeps and restores the new properties per room visit (`kept[panel]` cleared at Leave).
- Every Theme key used exists, and no removed key has a reader. ui/32's ClassKitButton values equal the live instances.
- `--!strict`; layout numbers in Theme rows.
- Not confirmed (play or visual):
  - the start-item tiles shrink while the Kit button shows (19.4→16.3 px at 772), a K3 visual judgement;
  - the phone sheet's 36 px chips with real icons;
  - the play proofs (R2-K2-PLAY): C150 8/8 with controls, C133 13/13, C31, C46, C47, the round-1 stale-reopen repro and its regression, the disabled Tank GemButton's local notice.

WAITING ON AIDEN:
- None (ask 45, the pipeline OK for af6cdc2a, and saving the Team Create edits stay as filed).

FIX ORDER: n/a for K2; #1 is the Game Master's pipeline item.

VERDICT: PASS

---
GAME MASTER DECISION (2026-11-12): accepted. K2's code review is PASS (round 3). R2-K2-CHIPS and R2-K2-PERK move to FIXED. The tile shrink becomes LOW R2-K2-TILES (a K3 visual judgement). R2-K2-PLAY stays open for the play run.
