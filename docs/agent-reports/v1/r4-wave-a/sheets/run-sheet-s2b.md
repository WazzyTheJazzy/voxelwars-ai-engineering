## 4b. Session 2b (UI, the rest): C95, C96 and C102, in a fresh play session

Session 2 (2026-11-30, `ROOT4\sessions\S2`) passed C94, C97-C101 and C103 and read C70 (ruling at the end). It left
C95 (its hub click is a BuyButton, which :246 forbids), C96 and C102 (no filed steps). This session runs only those, at
T14, ScalePreview true, lock held, following the only filed runs in `SCRATCH\work2a\tx-bowall.txt` (C95 :20665-20880,
:21209-21390; C96 :20937-21061; C102 :22711-22929). Cited files are under `REPO\T-Interactive\games\voxelwars\src-mirror`.
Frame F1-F6 (F1: ScalePreview true). F6: Studio covered by another window, not minimised (ask 105, state.json:1025; as
in S2\F6-RENDER.txt), then RENDER above 0 and not 1x1. Every check is a [GATE] (A2b's C94-C103 row).

- Real input: user_mouse_input / user_keyboard_input, Client, by instance_path (`LocalPlayer.PlayerGui...`, as in S2;
  [GATE] reads return GetFullName). A miss: the toolX/toolY of UiWhere, UiTabAt or UiShopCost (TrainingProbe.luau:2757,
  :2847, :2816). `click X` = [moveTo X, wait 200, mouseButtonClick left, wait 300]. `Run(c, a, b)` passes b (:2362).
- `WR(c)` = Run's chunk on Controllers.WardrobeProbe. `mark L` = `H("tUiMark", {label = "L", remote = R})`, R = Class_Equip
  (hub*), Shop_Purchase (shop*), Index_MarkSeen (index*); differences count (TrainingHarness.luau:4615-4629).
- Saved data: Studio writes go to `VoxelWarsStats_Studio_v1`, never the live store (Config.luau:267-270; StatsService.luau
  :676), only while Persistent (:816-820, :937-944); boards too (LeaderboardService.luau:70). "One chunk" = one call.
- :246's rule has these exceptions in this session only, by the GM rulings below: the worn class's EQUIPPED
  BuyButton (18e-18g), Training's ItemShop ItemCell_wool.CostButton (18p-18q), and the Index tab presses and opens
  (18m, 18s). Never click another BuyButton or ItemCard, a ClaimButton, a Training Set_/Queue_/LeaveQueue/ResetDummies/
  ToggleAttacker, or another CostButton.
- **GM rulings (2026-11-30, the Game Master, checked in the T14 mirror):**
  1. The worn class's BuyButton is approved: ClassService.luau:137-139 returns before StatsService.Apply when the class
     is already equipped, so it spends and saves nothing. 18e's "Owned" gate stays: any other ButtonState, stop C95.
  2. The wool CostButton in Training is approved: ShopService.luau:194-208 takes the cost from the match attribute
     (Participant.SetAttribute), not from saved data, with no MarketplaceService call in ShopService; Training is
     NoRewards (Training.luau:61) and refills Iron below the floor (:280-287). It spends only Training's match Iron.
  3. The Index presses and opens are approved: markSeen (IndexService.luau:165-186) adds IndexSeen flags only, and
     under Studio every profile write goes to VoxelWarsStats_Studio_v1 (Config.luau:267-270; StatsService.luau:676).
  4. A C95 control that does not land (a missed n+2 or n+3, or the shop's m+2) is CONTROL BROKEN for C95 alone: stop
     C95, record it, go on with C96 and C102. C95 is then fixed offline; it is not a strike.
  5. F6 is "Studio covered by another window, not minimised" (ask 105). Studio in front voids the session (45 Hz).
  6. C70: Session 2's reading stands as a pass (the ruling at the end). No C70 in this session.

18b. [hub] `H("check", {id = "C172"})`: every mark 'not run: ...', none 'switch off'. [GATE]
18c. [hub] Read-only Server, p = Players:GetPlayers()[1]: HubGold, Gems, EquippedClass (CLS), AccountLevel, AccountXp,
     Cos_Skin (StatsService.luau:769-778; CosmeticService.luau:501); `H("metaPing", {})` persistent. [RECORD]
18d. [hub] `WR("RoomOff")`: on false (before any Locker open, MetaUI.luau:704). `H("tUiWatch", {remote = R})` for
     Class_Equip, Shop_Purchase, Index_MarkSeen, Locker_Equip: count 0. One chunk: UiSlow 1; UiReduced, UiTouch,
     UiRefreshStaggers false; UiBreak DeadOff, HoverNoWatch, SameTabMoves false.

**C95 hub half** (TrainingHarness.luau:4700-4750; filed REPORTS\luau-scripter-polish-ui-motion.md:66)
18e. [GATE] UiOpen ClassesPanel; wait 0.8 s. B = ClassCard_<CLS>'s BuyButton: ButtonState "Owned" (worn class only,
     MetaUI.luau:866-867), Visible, Active, centre on screen in its scroller (Tank is last: real wheel notches over the
     body, client-only, then read again). Not Owned: stop C95. Read again after each open.
18f. Control: `Run("UiBreak", "DeadOff", true)`; mark hubOpen = n; click B; wait 0.4 s; mark hubOpenClick: n+1.
     UiSlow 30 (leave 0.12 s x 30, Theme.luau:377). One call [ClassesPanel.TitleBar.CloseButton, click, wait 300, B,
     click]; at once UiFacts ClassesPanel: leaving true. Wait 0.4 s; mark hubLeaveClick: n+2. UiSettle; UiDebug all
     Closed (a fall-through opened one: UiClose, record it); UiSlow 1; UiOpen; 18e; UiSlow 60. Press-through:
     [B, mouseButtonDown left]; keyboard [keyPress Q] (MetaUI.luau:3019-3030); [B, mouseButtonUp left]; at once UiFacts:
     leaving true (false: settle, reopen, redo once; again: UiClose in Q's place). Wait 0.4 s; mark hubPressThrough: n+3.
     UiSettle; UiSlow 1; UiBreak DeadOff false. A missed n+1 is a harness fault, a missed n+2 or n+3 CONTROL BROKEN:
     stop C95 (no strike); C96 and C102 go on.
18g. Real: 18f with DeadOff off, from mark hubOpen = a: a+1 at hubOpenClick, hubLeaveClick and hubPressThrough, leaving
     true at both leave inputs, `Run("C95Client")` dead > 0 after the leave click [RECORD]. A stray landing or a redo
     restarts at hubOpen. UiSettle; UiDebug all Closed.
     - B fires Class_Equip(CLS); for the worn class ClassService.equip returns before Apply (ClassService.luau:137-139):
       it spends nothing and saves nothing. CloseButton and Q: closePanels, no remote (MetaUI.luau:624-657): nothing.

**C96 hover** (TrainingHarness.luau:4671; rows TrainingProbe.luau:1624-1671; filed ui-motion.md:67)
18h. [GATE] UiOpen LockerPanel; wait 0.8 s. One ItemGrid ItemCard_Skin_* State reads "Equipped": CARD (MetaUI.luau
     :1110-1116). Also SeenByOthers (the away point), FIRST = `Run("UiFirstCard", "ItemCard_")` (a Skin card), HubHud
     UpgradesButton outside the panel (UiWhere), no visible HubHud button under CARD. A miss: stop C96.
18i. Control: UiBreak HoverNoWatch true; UiRows. Mouse [SeenByOthers 200, CARD 300]; keyboard [Q, 400]; one chunk: UiRow
     "closedOn" CARD; C96Client. Fails include "a close left the hover on" (TrainingProbe.luau:1656), else CONTROL BROKEN.
18j. Real. One chunk: UiBreak HoverNoWatch false; task.wait(0.3); UiRows; UiOpen LockerPanel; task.wait(0.8). Each row
     is `Run("UiRow", label, CARD)` after the moves named:
     - [SeenByOthers 200, CARD 300] "on": hovering 1, glow 0.93, hover 1.015-1.06. [mouseButtonDown, 300] "pressed":
       hover x 0.94. [mouseButtonUp, 400] "released": hover (C96's one click). [SeenByOthers 400] "off": 0, 1, 1.
     - [CARD 300]; Q 400; one chunk: "closedOn"; UiOpen LockerPanel; task.wait(0.8). [SeenByOthers 200, CARD 300]; one
       chunk: "beforeRebuild"; UiRefresh; task.wait(0.1); "rebuilt".
     - [SeenByOthers 200, CARD 300]; one chunk: "beforeTab"; UiLockerTab "Title"; task.wait(0.1); "tabbed"; UiLockerTab
       "Head"; task.wait(0.6); "touchBefore"; UiTouch true. The same moves; one chunk: "touch"; UiTouch false.
     - [SeenByOthers 200, FIRST 300]; `Run("UiGapTicks", "ItemCard_")` (on FIRST: UIKit.luau:1132).
       [HubHud.LeftGrid.UpgradesButton 400], a move only; "covered".
18k. One chunk: C96Client (fails [], done true); UiClose. ev C96Client; C96 check: "C96Client clean". A fail: read it,
     redo 18j-18k once. The Locker_Equip watch still reads 0.
     - CARD's release fires Activated only; a worn free look sends no Locker_Equip (MetaUI.luau:1129-1134; looks are
       Free, MetaConfig.luau:2098-2108): it spends nothing and saves nothing. The other targets are moves.

**C102 same tab** (TrainingHarness.luau:4679-4698; rows TrainingProbe.luau:2226-2304; filed ui-motion.md:151-161)
Rows run locker, chip, index, train, shop under one C102Start (base, same, other, back each); hub panels refuse in a
match (MetaUI.luau:692), so each pass takes a Training trip. "Same" is the tab whose ButtonState is "Normal" (MetaUI.luau
:987, :1069, :2151; TrainingPanel.luau:481; ItemShop.luau:84). Presses: one call per strip, [X 200, click, 500] x3, 700
after; shop tabs by UiTabAt coordinates, as they reclone (ItemShop.luau:79).
18l. Normalize: UiOpen LockerPanel; wait 0.8 s; UiLockerTab "Head"; SkinChip not Normal: one real click on it; UiClose;
     UiOpen IndexPanel; wait 0.8 s; UiIndexTab "Classes"; UiClose; UiSettle.
18m. Control, hub: UiBreak SameTabMoves true; C102Start. Locker: UiOpen LockerPanel; wait 0.8 s; HeadTab Normal;
     C102Base; HeadTab, FrameTab, HeadTab. Chip: SkinChip Normal; C102Base; SkinChip, HairChip, SkinChip. Index: UiClose;
     wait 0.3 s; UiOpen IndexPanel; wait 0.8 s; ClassesTab Normal; C102Base; mark indexBefore = b (at least 1); click
     ClassesTab; wait 0.6 s; mark indexSame: b+1; then the Index's own HeadTab, then ClassesTab.
18n. Trip 1: UiClose; `H("t63Stage", {reset = false})`; wait 3.1 s; `Run("Enter")`: entered true. Train: Open false;
     UiSettle; Open true; wait 0.5 s; Panel: tabs 6, tab "Items" (else use the one named); C102Base;
     TrainingHud.Panel.Tabs.Tab_Items, Tab_Class, Tab_Items. Shop: Open false; wait 0.3 s; UiShopOpen: opened true; wait
     0.6 s; Tab_Melee exists (the ITEM SHOP keeper, Training.luau:165-176); S = the Tab_ reading Normal, O = another;
     UiTabAt both; C102Base; S, O, S. UiShopClose; J = `Run("C102Client")`; ev; C102 check: pass false, exactly 9 fails
     (locker, chip, index, shop: "the same tab popped the list" and "... faded the list"; "train: the same tab popped
     the list", TrainingPanel.luau:474), 'Index_MarkSeen b -> b+1'. Else harness fault: stop C102. SameTabMoves off.

**C95 shop half**, still in trip 1 (C102Client has stopped the row watcher, TrainingProbe.luau:2279)
18o. Panel open false; UiShopCost open false; `Run("Bow3rd", true)`: third person, mouse free (MatchCamera.luau:10-13,
     :245-249); a closed shop pins a first-person mouse (ItemShop.luau:218). (ToggleView would play UiTab, :566.)
18p. Control: UiBreak DeadOff true; UiShopOpen: opened true; wait 0.5 s. [GATE] W = ItemShop.Panel.Grid.ItemCell_wool
     .CostButton, ButtonState Normal (ItemShop.luau:52), Iron at least 4 (no wool cell: click Tab_Blocks, read again).
     Mark shopBefore = m; click W; wait 0.4 s; mark shopOpenClick: m+1. UiSlow 30; one call [ItemShop.Panel.TitleBar
     .CloseButton, click, wait 300, W, click]; at once UiShopCost.open false and PlayerGui.ItemShop.Enabled true
     (mid-leave, ItemShop.luau:197-200). Wait 0.4 s; mark shopLeaveClick: m+2, else CONTROL BROKEN. UiSettle; UiSlow 1;
     UiBreak DeadOff false. C95 check: pass false, failed=[a Buy click landed during the shop's leave] alone.
18q. Real: UiShopClose if open; 18p with DeadOff off: shopOpenClick = shopBefore+1, shopLeaveClick = shopOpenClick,
     Enabled true at the leave click. UiSettle; UiSlow 1. C95 check: pass, 'hub requests a open a+1 click a+1 leave a+1
     press-through; shop k open k leave; failed=[]'. A fail: read it, redo 18q once.
     - W fires Shop_Purchase("wool"): 4 Iron for 16 Wool (Config.luau:1107-1113; ShopService.luau:194-208). **GM RULING
       2 (approved):** it spends Training's match Iron, about 12 (three landed clicks). Iron is a match attribute refilled to
       999 below 64 (Training.luau:280-287; Config.luau:896-897), Training is NoRewards (Training.luau:10-12, :61): nothing
       is saved; the wool ends at Leave. Safe alternative: an UPGRADES cell (Cost 0, Training.luau:64-77), but UiShopOpen
       takes the first ShopPrompt (TrainingProbe.luau:1465-1472), no probe reaches that keeper, and its grant re-applies
       the spawn loadout (Training.luau:522-530).
     - The shop CloseButton: setOpen(false), no remote (ItemShop.luau:238-241): it spends nothing and saves nothing.
18r. UiShopClose if open; `Run("Bow3rd", false)`; `Run("Leave")`: left true; wait 3 s; UiSettle.

**C102 real pass**, trip 2 (RoomOff still holds)
18s. 18l as reads (normalize first only if one is wrong); C102Start; 18m's strips, no UiBreak; indexSame = indexBefore+1.
18t. 18n's trip; C102 check: pass, 'Index_MarkSeen n -> n+1 on the same page; failed=[]', J fails [], done true; judge by
     these, not the filed numbers (counters run all session, TrainingProbe.luau:2236-2242). A fail: read it; once:
     Leave, 18s-18t.
     - Locker tabs and chips, Training and shop tabs: no remote (MetaUI.luau:995-1000, :1072-1077; TrainingPanel.luau
       :524-527; ItemShop.luau:88-105): they spend nothing and save nothing.
     - Index tabs and the Index open fire Index_MarkSeen(page) each time (MetaUI.luau:2156-2161, :738-739). **GM RULING
       3 (approved):** markSeen adds IndexSeen flags for owned, unseen entries (IndexService.luau:165-186), a saved write in the
       Studio store; flags only, no currency (Gems come only from Index_Claim, :152-163). No safe alternative: the check
       counts this remote. S2's real Index opener click already sent it.
18u. The check reads: C95, C96 and C102 each pass ('kept earlier pass; re-run now:': judge the text after it).
18v. Restore: Open false; UiShopClose; `Run("Leave")`: left true, Mode nil. `WR("RoomOn")`: on true. One chunk: UiSlow 1;
     UiBreak DeadOff, HoverNoWatch, SameTabMoves false; UiTouch, UiReduced, UiRefreshStaggers, Bow3rd false; UiClose;
     UiSettle; UiDebug: slow 1, dead 0, all Closed. 18c again, unchanged (EquippedClass still CLS); Locker_Equip watch 0.
     [GATE] Then F7, and F8 (X2: T14, ScalePreview true, the lock unchanged).

**Ruling on C70's want (step 22).** "Unloaded 0 and sounds 31/31" (:262) and "all 31 sounds" (:260) are stale: 31 was
Config.Meta.Audio at slice 2 (REPORTS\luau-scripter-polish-slice2.md:94, :278); slice 4 moved C70 to AudioMix.AllRows
(luau-scripter-polish-audio.md:39; TrainingProbe.luau:1029; TrainingHarness.luau:1751), 111 rows at T14. C70 only prints
unloaded (TrainingHarness.luau:1785-1798): IsLoaded false 0.05 s after the audition began (TrainingProbe.luau:45,
:1034-1040), and Preload skips the eight Loop rows (AudioMix.luau:629; Config.luau:1725-1792, RoomTone :2922).
**Corrected want:** pass, failed=[], sounds=111/111, missing []; unloaded a [RECORD], expected only among Loop rows (a
non-Loop one is a board finding, not a fail); soundsBefore/After a record (auditions sit in a folder, SoundBoard.luau:82).
**Evidence:** S2 read 111/111, missing [], unloaded AmbGenerator, AmbPortal, AmbFire, then AmbPortal alone; both pass,
failed=[], no kept-pass prefix (S2\s22-C70.txt). Readings since slice 4 show 1-3 (luau-scripter-s67-fixes-2.md:47;
roblox-playtester-r3w1-reruns.md:57); Wave A changed no audio line; uncached loops are an inference. **Ruling:** S2's
C70 stands as a pass: its frame held (F1/F8 T14 ScalePreview true, F5 16.68 ms, F6 render 15, F7 clean of the fourteen)
and its rerun followed the stale want, not a fail. Record both; no strike; no rerun here. Edit :260 to "every
AudioMix.AllRows row, 111 at T14" and :262 to "pass with failed=[] and sounds 111/111; unloaded is a [RECORD]".
