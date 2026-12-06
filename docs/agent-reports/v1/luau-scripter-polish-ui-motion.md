=== SCRIPTER REPORT ===
Cycle: polish round, slice 3 (UI motion)
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-ui-motion.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md, plan floofy-wobbling-hamming.md slice 3
Mode: E cross-cutting
Task: UI motion behind Theme.Polish.Enabled, built at runtime, with Polish off exactly today's snap. No saved StarterGui change was needed.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (bytes, djb2. Studio = tree. Base d095beb; not saved, mirrored or committed)
- ReplicatedStorage.Shared.Theme (42331, 4249479984): Motion rows and knobs [surgical]
- ReplicatedStorage.Shared.Config (46974, 3644862195): UiHover Sfx row, only with Polish on [surgical]
- Controllers.UIKit (74624, 2663994033): OpenPanel, ClosePanel, ShowScrim, HideScrim, IsLeaving, BindHover, BindHoverTree, Stagger, Cards, WrapListCards, Pulse, SelectTab, GhostCards, FadeOutPage, PageBack, EaseFill, SlideIn, SlideOut, SlideStop, PushDown, Reduced, MotionInfo; Studio-only _SetSlowdown, _SetReduced, _SetTouch, _Break, _EnterHover, _Settle; one scale record per gui, which BindPress now shares [surgical]
- Controllers.UI (6400, 4091246417): FitText ignores a motion's scale (see choices) [surgical]
- Controllers.MetaUI (61475, 4201946735): panels, tabs, lists, banners, badges, PLAY, fills [surgical]
- Controllers.ItemShop (8733, 553850483): panel motion, tabs, list; `shopOpen` replaces reading gui.Enabled as state [surgical]
- Controllers.TrainingPanel (19694, 3595478429): same; `panelOpen` replaces reading panel.Visible as state [surgical]
- Controllers.MatchHud (24666, 3590681878): feed push, XP ease, hotbar pop honours Reduced [surgical]
- Controllers.RewardFx (13449, 1292320648): Pop reuses MotionInfo, snaps under Reduced with Polish on; IsReducedMotion reads UIKit.Reduced [surgical]
- Controllers.WalletDisplay (6219, 581298670): TargetFor skips a leaving panel [surgical]
- Controllers.Icon3D (22345, 2482242789): takeSlot skips a pool slot whose viewport is destroyed [surgical]
- Controllers.TrainingProbe (86654, 285498959), VoxelTest.TrainingHarness (155916, 1363035964): C94-C101, Studio only [surgical]
- Combined hash, Studio and tree: 98 scripts, 841246821. Interact untouched (103245292), so T24 is not applied.

REMOTES:
- None. No new remote, attribute or saved key.

INTERFACE CONTRACT:
- Authority: unchanged. Motion is client look only. openPanel, onModal, MenuMouse, TouchControlsEnabled, sounds and remotes fire when they did.
- Numbers I chose, all in Theme.Motion:
  - Panel: open .2 Back Out from scale .94 and 14 px low. Leave .12 Quad In to scale .9 and 10 px down. Scrim .2 in, .12 out.
  - Hover: .09 in, .12 out. Lift adds 8 px of width (4 px in a scrolling list), clamped to 1.015-1.06. Wash transparency .93, rim .2, rim 2 px inside the edge. Tick gap .07. Cover re-check .1. Tick row UiHover: clickfast.wav, volume .14, speed 1.5.
  - Tabs: underline .16 Quad Out, 4 px, 72% of the tab's width, 8 px above its bottom. Old content fades in .12, at most 16 cards.
  - Lists: pop .13 Back Out from scale .8, gap .03 or less, whole list .25 or less, first 12 cards. The Index's All page: 44 cards, 12 moved, .25 s.
  - PLAY: 1.035, .9 s each way, Sine. Stops with a panel, a reveal, a cutscene, a match or a queue.
  - Badge: RewardFx.Bump, unchanged at 1.25. Banners: .2 Quart Out down from above the screen, .12 back up. Feed: .14, a 22 px row, at most 3 rows of push.
  - Fills: .3 Quad Out. A level-up runs to full in .12, then from 0 to the true ratio.
- Choices:
  - CanvasGroup for whole panels: rejected, tried on the Locker and looked at. Viewports render and the fade works, but text outlines go visibly grey even at transparency 0, and leaving it dull at rest or swapping in and out costs quality or a visible flick. So panels use scale, rise and the Scrim fade, as you offered. Evidence: stills 00 and 00b.
  - Cross-fade does use a CanvasGroup, only for what is leaving and only for .12 s: old cards in view are moved into a ghost, and Training's old page goes in and comes back. The dull outlines don't read at that length (stills 06, 14).
  - Panel to panel: the old one scales away under the new one, which draws one ZIndex higher until it lands. The Scrim doesn't move.
  - Dead on close: every GuiObject in the panel gets Active false, Modal buttons lose Modal, restored at the end or on a reopen. So a click there neither lands nor sinks: it goes to the world as today. SetButtonState during a leave is remembered, not applied.
  - One UIScale per gui: scale = rest x hover x press, worked out from one record, so press, hover, pop and pulse can't fight. PLAY's pulse pauses under hover and press.
  - UIListLayout: a UIScale on a child moves its siblings (measured). So list children lift nothing (glow only) and don't pop. The Shop's rows are the exception: each card sits in a runtime `Slot_` frame in the layout, sizes identical (PackCard 212.5x216.8, FeaturedCard 874x132.4). Lookups by name are recursive, so nothing else changed. UIGridLayout scales around the cell's centre, so grids need no help.
  - FitText: it listens to AbsoluteSize, so under a UIScale it would refit against the scaled size every frame and shrink text twice. It now fits the size at rest and skips non-resizes (Polish on only).
  - Kill feed: the whole KillFeed frame slides down one row, so old lines glide and the new one enters from above; no Position tween inside the layout.
  - 3D icons and the Locker's rig stay until the leave ends. CutsceneProbe's Open and Close settle at once, so older checks that read one frame later see what they did.
  - Hotbar: it already popped with Theme.Motion.Pop, so I only made it honour Reduced. Wallet numbers: no count on spending, not on your list.
  - Reduced: panels, Scrim, lists, slides and fills go straight to their end states; hover is glow only, no lift.
- Not moved: the chest cutscene and reveal, MediumBanner, LevelUp, Countdown. RewardFx.Pop under Reduced is the one shared change they can see.

INSTANCES CREATED: (all at runtime, Polish on only)
- PanelScale, HoverGlow, TabRail_<strip> + Underline, Slot_<card>, TabGhost, PageGhost

ASSETS USED:
- None new. UiHover reuses rbxasset://sounds/clickfast.wav.

SCHEMA MODULE: N/A

FIXES APPLIED: N/A

VERIFICATION: (controls ran first and failed for the right reason; real run after)
- [x] C94 panels. Control NoToken: "reopen LockerPanel: visible false". Real clicks through all 7 HUD openers and the X: 22 log rows, mouse and touch changed in the same frame as openPanel. 30 spam open/closes, reopen in the leave, panel to panel with the Scrim fixed at .45, match start, cutscene in mid-open and mid-leave, Training panel and Item Shop toggled: all exact. PASS
- [x] C95 dead on close. Control DeadOff: Class_Equip count 1 -> 2, Shop_Purchase 1 -> 2 (FAIL). Real, counted on the server: hub click during the leave 3 -> 3, press begun before Q 3 -> 3, shop 3 -> 3. No real gold spent: equip of the worn class, and Training's unsaved shop. C27 and C28 not run. PASS
- [x] C96 hover. Control HoverNoWatch: "a close left the hover on". Real: lift 1.0219, with press .9606, released 1.0219, off 1.000. Cleared by close, rebuild and tab. No hover or tick on touch, none on the HUD under the Scrim, one tick inside the gap. Frame card plus its Buy button lift together (still 15). PASS
- [x] C97 stagger. Controls: a refresh that restarts it FAILS, an interrupted pop that keeps its scale FAILS at .800. Real: refresh mid-pop no restart, close and tab mid-pop every card at 1, cap holds. PASS
- [x] C98 banners. Control SlideKeep: off its place at y -34. Real: order first, second, QueueFound, last; take-back mid-slide lands at rest and shows again in full; 20 cut-short slides, no drift; 9 feed lines back at {0,4}. PASS
- [x] C99 fills. Control FillStale ends on the wrong ratio. Real: mid .684, retarget .4, rollover top 1 then low .015, ended .25, back on the true .613. PASS
- [x] C100 reduced. Control ReducedOff FAILS. Real through the override: 0 tweens against 14-16, no stagger, no pulse, no bounce, banner at rest at once, every end state equal to the normal path. PASS
- [x] C101 leaks. Control LeakGhost: gui 3637 -> 5613. Real, 50 cycles: gui 3357 -> 3357, instances 61783 -> 61783, lifts 112, binds 116, sounds 33, ghosts, dead, staggers and hovering 0, 1 tween (PLAY). Idle in the hub with the pulse on and off: 1 and 0 tweens, frame 44 ms, render CPU 43 ms, 22.75 fps both ways. The sample can't resolve the pulse's own cost. PASS
- [x] Regression, one session: C65, C83, C85, C86, C62, C56, C60, C41, C42, C50, C51, C87, C90 all PASS. Controls run first and failing: C83 (MenuMouseOff), C85 (OldShowRule), C86 (OldRollPath), C87 (BowOldClick), C90 (BowKeepFov).
- [x] Polish-off boot: panel visible and Scrim at .45 in the same frame, close the same, no PanelScale, rail, Slot_ or glow, PLAY still, XP snaps, no TrainingHud (still 16). Voxel3D-off boot: real click opens and closes, same snap. Both consoles clean.
- [x] Console: only C51's planned error, C83's forced 2D line and the tool's camera reset.
- [x] Wallet and looks before and after: HubGold 37604, Gems 2680, Xp 745, Knight, LV 3, all ten Cos_ rows identical.
- [x] Ends in Edit, no bridges, no DevPlayLock, Theme restored. Selene, StyLua and mirror-gate clean on the scratch tree. Keep-awake process stopped; it and one zero-pixel mouse move were needed to keep Studio rendering.
- Retries and why:
  - C94 first read the state before the Mode attribute's signal: test fixed.
  - C96 first counted PLAY's pulse as a lifted card: test fixed.
  - C101Idle first turned the pulse off with a call the HUD turned back on: test now uses Reduced, in a later session with only that probe change.
  - C85, C87 and C90 failed once when I ran them straight after the shop test, standing at the keeper. Slot 4 held bought wool, and the keeper's prompt button was under the crosshair (see Issue 1). Passed from a fresh arena.

Stills: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/captures-polish-ui-motion/. My read of each:
- 00, 00b CanvasGroup test: 00 is a Frame above, the group at transparency 0 below, and the group's text outlines are grey. 00b at .5 fades well.
- 01 panel opening, Locker stagger: good; a card at .8 keeps its 3 px border and text outline, slightly heavy, not a problem at .13 s.
- 02 Shop stagger midway: good.
- 03 panel leaving: good. With no fade, the last frame is a cut at .9; only play can say if that reads.
- 04, 05 hover on and off: good after two rounds. The first wash greyed the card and the clip ate its border, so the wash went lighter and the rim moved inside. First-row and first-column cards in a scroller still lose about 2 of the black border's 3 px to the clip while hovered.
- 06 Locker tab: true cross with the underline mid-slide. It exposed a bug, now fixed, where cards stacked in the ghost.
- 07, 08 PLAY rest and peak: 305 to 315 px wide. At peak its top nearly touches the class strip.
- 09 badge: fine. 10 banner: fine. 11 feed: fine. 12 XP: fine.
- 13 Item Shop, 14 Training tab: fine. 15 Frame card and button. 16 Polish off.
- The white underline is the plainest thing here. It reads, but it may want the theme's gold or a thicker line.

ISSUES:
#1 [LOW]: A prompt under the crosshair eats a click (not from this slice)
Location: ProximityPrompt UI, seen at the Training kiosk
Expected: a click at the keeper swings. Actual: InputBegan processed=true, TextButton ACTIVE under the centre, no swing.
Impact: right at a keeper the click goes to the prompt's button, not to a swing. It is the engine's prompt UI, and nothing in this slice touches it. I did not run it on the old code.
Fix: experience-designer or luau-scripter, your call whether it matters.
#2 [LOW]: Rule 2 is proven for clicks, not for a gamepad's selected button
Location: killTree
Expected: dead for all input. Actual: Active false should cover it; no gamepad was run.
Impact: small. Fix: none unless a gamepad test shows it.

Unproven: feel at speed, any phone (CanvasGroup cost, UIScale on TextScaled labels, touch hover beyond the override), the hover tick's sound, a real second player, pulse cost at sub-frame scale, and the real GuiService setting (the override drives the same Reduced()).

Aiden should look first at:
1. Panels at full speed, especially the hard end of the leave with no fade.
2. Tab changes in the Locker.
3. Hover on cards.
4. PLAY's pulse.
Then lists on open.

WAITING ON AIDEN:
- None. Feel notes welcome.

TOTAL: 0 scripts created, 13 modified, 98 in the place
READY FOR REVIEW


=== SCRIPTER REPORT ===
Fix round after the review of slice 3 (PASS, 2 LOW)
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f
Mode: B targeted fixes
Task: #1 the tab already chosen replays its motion; #2 a scroll during the underline's slide leaves it off its tab.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (bytes before -> after, djb2 after)
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 61475 -> 61906, 1850152903): renderTab, and the three tab handlers call it [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.ItemShop (ModuleScript, 8733 -> 8843, 1298503040): the tab handler ghosts and pops only on a change [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingPanel (ModuleScript, 19694 -> 19741, 3246830777): the press passes whether the tab changed [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.UIKit (ModuleScript, 74624 -> 74981, 216861034): TabBar.Slide, stopped before either placement in placeLine; UIKit.Broken [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.Sfx (ModuleScript, 2977 -> 3274, 3181731769): a Studio-only play count, Sfx.PlayCount [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe (ModuleScript, 86654 -> 92163, 2072393700): C102, C103 and their helpers [surgical]
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 155916 -> 156621, 3524844527): C102, C103 [surgical]

Unchanged: Theme 42331 4249479984 (off and restored for the boot), Interact 19579 103245292 (T24 not applied).
Place: 98 scripts, combined 3863349218, Studio = tree.

DEVIATIONS FROM THE REVIEWER'S REPLACEMENTS:
1. Each pasted replacement carries one control clause. renderTab, ItemShop and TrainingPanel add `or UIKit.Broken("SameTabMoves")` to the changed test. placeLine adds `and not broken.SlideLeftAlone` to the cancel. Live code reads them, and only UIKit._Break sets them, which asserts Studio, so both are false on a live client.
2. UIKit.Broken is new: a reader with no assert, since live code calls it. The alternative was a controller's copy of the old handler, and a control has to break the real path.
3. Sfx was not in the brief. A real tab press leaves Played at 0, IsPlaying false and TimePosition 0, because PlayLocalSound leaves no handle, so nothing could show UiTab still plays. The count sits behind Config.IsStudio. The sound itself is unchanged.

CHECKS: controls first, real mouse presses throughout.

C102, same tab: PASS, control FAILS.
Each strip: base, press the chosen tab, press another, press back.
| Strip | Same tab: staggers, ghosts, UiTab | Another tab: staggers, ghosts, UiTab | Control, same tab |
|---|---|---|---|
| Locker Tabs | 20 -> 20, 0 -> 0, 15 -> 16 | 21, 1, 17 | 1 -> 2, 0 -> 1 |
| Locker chips | 22 -> 22, 2 -> 2, 18 -> 19 | 23, 3, 20 | 4 -> 5, 3 -> 4 |
| Index Pages | 25 -> 25, 4 -> 4, 21 -> 22 | 26, 5, 23 | 8 -> 9, 6 -> 7 |
| Training | 28 -> 28, 6 -> 6, 24 -> 25 | 29, 7, 26 | 12 -> 13, 9 -> 9 |
| Item Shop | 31 -> 31, 8 -> 8, 27 -> 28 | 32, 9, 29 | 16 -> 17, 11 -> 12 |
Control: "Index_MarkSeen 1 -> 2 on the same page; failed=[...]", 9 failures across all five strips. Training's old same-tab press popped with no ghost, so its control fails on the pop alone.
Real: "Index_MarkSeen 5 -> 6 on the same page; failed=[]". The remote still fires on the same page.
Render still runs on the same tab: in the Locker, ItemCard_Skin_Tan was a new instance after the press. This was measured once by hand and is not part of the check.

C103, scroll in the slide: PASS, control FAILS. Locker strip, slowdown 30, two real wheel notches.
- Control: pressed y -129.8 at canvas 40, scrolled canvas 240, ended y 199.0, x -0.4. "the line ended -0.40,199.00 off its tab".
- Real: pressed y 44.2 at canvas 40, scrolled canvas 240 with y 0.094, ended y 0.0, x -0.4.
The check also fails if the line was not sliding or the strip did not move, so a run with no slide or no scroll cannot pass.
The Locker's Tabs and the Index's Pages both fit at this window (canvas 485 = window 485), so the probe's UiStrip gives the Locker strip a 1000 px canvas for the check and puts it back after. The wheel was real.

Regression, one session: C94, C96, C97, C100, C101 all PASS.
C101 idle: 22.5 fps with the idle pulse running (1), 22.75 with it stopped (0), heartbeat 0 in both.

Polish off, one boot: pressing the chosen tab kept the Skin cards. Pressing another swapped to the Frame cards (4) with no ghost and no TabRail, and every UIScale read 1 straight after (a 60 ms wait plus the call's latency, so this read alone would miss a very short pop). Console clean.

Gates on the scratch tree: StyLua clean, Selene clean, mirror-gate PASS, blocking 0. The real mirror and gate are yours.

END STATE:
- Wallet: HubGold 37604, Gems 2680, Xp 745, Knight, the same in all four reads (start and end of both test sessions; not read in the Polish-off boot).
- Looks: AccountLevel 3, AccountXp 245, Cos_Cape=Cape_Starter Cos_DropTrail=Trail_Sparks Cos_Eyes=Eyes_Amber Cos_Frame=Frame_Diamond Cos_Hair=Hair_LongBrown Cos_Head=Head_Crown Cos_KillMessage=Kill_Thunder Cos_NameColor=Name_Emerald Cos_Skin=Skin_Tan Cos_Title=Title_Starter. Same as before.
- Edit mode, no bridges, no DevPlayLock, HttpService off, Theme restored, keep-awake process stopped, console clean.
- Not committed, not mirrored, no File > Save.

RETRIES:
1. C94 failed once: "close: icons left mounted 1", when it ran in the same session as C102, after Training had been entered. I listed the live icons: the one left is TrainingHud...Page_Items.Give_Chest.Icon.Icon3D, the Training panel's still icon, which stays with its gui. It ran clean in a fresh session, iconsAfterClose 0, with no code change. So C94Client assumes Training has not been entered yet, a limit of the check that I left as it is. It also shows that session's same-tab presses, the five real ones on the new path included, left no other icon mounted.
2. Three of my chunks read .count and .wallet off HarnessCall's reply, which is a JSON string, and got nil. Read again correctly. No effect on any result.

UNPROVEN:
- A resize during the slide. It takes the same placeLine path, but only a scroll was run, as the check asked.
- The Index strip for C103. Same UIKit code, Locker only.
- Feel at speed, and any phone, as before.

ISSUES:
- None

WAITING ON AIDEN:
- None

TOTAL: 0 scripts created, 7 modified, 98 in the place
READY FOR REVIEW
