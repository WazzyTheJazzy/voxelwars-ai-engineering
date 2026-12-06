<!-- Filed by the Game Master from the scripter's final message, 2026-11-10. -->

=== SCRIPTER REPORT ===
Cycle: voxelwars PH-1, phone layout fix after Gate C (live v451, private), luau-scripter build (Mode A, new code)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-listed it and the id is unchanged.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-phone-layout.md. **Not written**: the harness forbids report .md files, so this message is the report for the Game Master to file.
Architecture: reports/v1/experience-designer-phone-look.md (spec) + reports/v1/experience-designer-phone-build.md (HANDOFF)
Mode: A full build (new code; it cuts across shared and client, so the contract is filled in below)
Task: every luau-scripter item of WHO DOES WHAT (1-8), plus ui-designer item 2 (the 99-mobile-check extension). All phone-gated, client only.

Studio was proven equal to the mirror before I edited anything: Studio's djb2 matched the manifest for all 9 existing Studio scripts I touched. ClientMain's "before" value comes from the manifest.

Workflow:
- Every edit was made first on a scratch copy of src-mirror (C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work\src-mirror).
- That copy is Selene 0 errors / 0 warnings and StyLua --check clean, using the game's selene.toml / stylua.toml and the pipeline/vendor binaries.
- The edits went into Studio as surgical multi_edit hunks, generated and verified from the diff.
- Every Studio Source then hashed equal to its linted copy.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.PhoneLayout (ModuleScript, 260 lines, 7874 bytes, djb2 56976471)
  - Name tags on a phone: your own Head.NameTag is hidden, everyone else's (players and bots) is cut to MaxDistance 30. Leaving the phone layout restores the exact earlier Enabled/MaxDistance.
  - Catches tags the server rebuilds (Head.ChildAdded) and forgets the tags of old characters.
  - Studio only: a Run BindableFunction (SetPhone, MenuPress, HudPress, State) so checks can reach the live modules, the way the other probes do.

SCRIPTS MODIFIED (lines are split-count, bytes, djb2 before -> after; all surgical multi_edit):
- ReplicatedStorage.Shared.Theme (ModuleScript, 1143 -> 1197; 42203 -> 45275; 3464987255 -> 3225058921)
  - Adds Theme.Phone.HubHud / MatchHud rows (the spec tables) and Theme.Motion.Tray.FromScale 0.85.
- ReplicatedStorage.Shared.Config (ModuleScript, 2368 -> 2376; 73946 -> 74509; 2124031413 -> 3575678489)
  - Adds Stance.Phone: ButtonSize 56x56, SprintPosition (1,-88,1,-156), CrouchPosition (1,-164,1,-83), RetryFrames 10.
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2804 -> 2817; 96547 -> 97328; 3525702584 -> 908391961)
  - MatchHud.KillFeedLinesPhone 2.
  - NameTag.PhoneMaxDistance 30.
  - Hub.World.Statues.Label.Phone: Width 232, TitleSize 22, StatusSize 14, MaxDistance 45, CheckSeconds 0.25, SwitchStuds 4.
- StarterPlayer.StarterPlayerScripts.Controllers.UIKit (ModuleScript, 2613 -> 2943; 77020 -> 87394; 3372284445 -> 1224945237)
  - New API:
    - UIKit.IsPhone()
    - UIKit._SetPhone(on?), next to _SetTouch, asserts IsStudio
    - WatchPhone(listener): watches the viewport lazily, so requiring the kit still connects nothing
    - ApplyPhoneRows / RestorePhoneRows / PhoneApplied
    - TrayIn / TrayOut / TrayStop
  - Rows support dotted paths, the TeamRow* wildcard, the keys Position, Size, AnchorPoint, SizeConstraint, Visible, MinSize, FillDirection, and ChildStep.
  - Apply keeps every value a row replaces. A second Apply touches only instances that are new since the first (for example AudioToggles built later).
  - A Position row also moves a slide's resting place, so the KillFeed's PushDown keeps the phone position. Restore ends tray motion first.
  - The local isPhone used for PhoneTileSize is unchanged.
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 1926 -> 2055; 62320 -> 66241; 2586895655 -> 3159014160)
  - The tray: MenuButton toggles it, and the HubHud attribute PhoneTray says whether it is open.
  - Opening uses Pop from 0.85 (TrayScale). Closing uses Leave. With reduced motion, both are instant.
  - The tray closes on a tile press, on openPanelNamed, when the cutscene hides the HUD, and when Mode is set. A toggle press keeps it open.
  - Menu badge = Badge_Classes + Badge_Upgrades + Badge_Index. It renders in the renderHud badge loop, hides while the tray is open, and bumps on a rise when Polish is on.
  - WatchPhone(setPhoneHub) runs after wireHud.
  - Tile clicks now go through pressHudButton(path). Desktop behaviour is unchanged.
  - _Test gains MenuPress, HudPress and TrayOpen.
- StarterPlayer.StarterPlayerScripts.Controllers.AudioToggles (ModuleScript, 114 -> 121; 3401 -> 3896; 835196613 -> 3160138289)
  - Builds at the desktop or touch place as before. If the hub's phone rows are already on, it applies its own tray row before the toggles first draw (Visible=false, (0,226,0,56), 112x94, vertical). Restore therefore returns them to the place above.
- StarterPlayer.StarterPlayerScripts.Controllers.Stance (ModuleScript, 456 -> 520; 14544 -> 16658; 3888436363 -> 1588117905)
  - On a phone, placeButtons sizes the CAS buttons to 56x56 and calls SetPosition from Stance.Phone. It keeps the engine's original size and position, and restores them when the phone layout goes off.
  - It retries GetButton: a task.defer, then up to 10 frames.
  - It runs again after setCrouchTitle and on CharacterAdded. Debug() reports phoneButtons, sprintButton and crouchButton.
- StarterPlayer.StarterPlayerScripts.Controllers.ModeStatues (ModuleScript, 551 -> 654; 16135 -> 19594; 3875585979 -> 1246278095)
  - styleLabel is now the one sizing path: full label 320x88, or the compact phone label 232x48 with the Players line hidden and reach 45.
  - Nearest-only on a phone: a 0.25 s timer with a 4-stud hand-over, and Enabled is written only when it changes.
  - Debug() gains phone = { nearest, reach }, plus playersShown, maxDistance and height per label.
- StarterPlayer.StarterPlayerScripts.Controllers.MatchHud (ModuleScript, 752 -> 769; 24666 -> 25391; 3590681878 -> 2204273874)
  - WatchPhone applies or restores Theme.Phone.MatchHud.
  - feedLines() returns KillFeedLinesPhone (2) on a phone; it drives both renderKillFeed and the trim in addKillLine.
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 166 -> 170; 5692 -> 5876; 2911753171 (manifest) -> 1774607591)
  - Starts PhoneLayout.Init.

Repo file changed (not a Studio script): T-Interactive/games/voxelwars/ui/99-mobile-check.luau (401 lines, LF; this is ui-designer item 2)
- Adds a W=772 run next to 844.
- The jump zone is now W-relative: x > W-180, y > H-180.
- HubHud is staged with stand-ins for the run-time AudioToggles, built with the kit's own PriceButton and its Config row.
- The phone runs apply Theme.Phone through a fresh copy of UIKit (cloned into ServerStorage, then ReloadTheme, then destroyed).
- New P.crowd(state) block measures cover on a 2 px raster, the centre window, the touch zone and the thumb zone against the budgets. It covers HubRest, HubTray, MatchRest and MatchFeed at 772, 844 and 1920.

REMOTES:
- None. No new remote and no server change. Hud_Notice was fired from the Server datamodel during the test only, to inject feed lines.

INTERFACE CONTRACT:
- Attributes:
  - HubHud.PhoneLayout (bool) and MatchHud.PhoneLayout (bool): written by UIKit.ApplyPhoneRows / RestorePhoneRows, which MetaUI.setPhoneHub, AudioToggles.build and MatchHud call. Read by MetaUI (phoneHub), AudioToggles and the tests.
  - HubHud.PhoneTray (bool): written by MetaUI (setTray, setPhoneHub). Read by the tests.
- Config keys:
  - Theme.Phone.HubHud: MenuButton{Visible=true}; LeftGrid{Visible=false, Position=(0,88,0,56)}; AudioToggles{Visible=false, AnchorPoint=(0,0), Position=(0,226,0,56), Size=112x94}; AudioToggles.UIListLayout{FillDirection=Vertical}; GoalChip{Position=(0.5,0,1,-70)}; ClassStrip{Visible=false}.
  - Theme.Phone.MatchHud: XpBar{(0.5,0,1,-60)}; Hearts{AnchorPoint (0,1), (0.5,-206,1,-80), 206x20, RelativeXY, ChildStep Heart 0.1}; ArmorRow{same at (0.5,0,1,-80), ChildStep Armor 0.1}; Hearts/ArmorRow.UISizeConstraint{MinSize 0,0}; InfoPanel{(1,-4,0,4)}; InfoPanel.Teams.TeamRow*.TeamName{Size (0.44,0,1,0)}; TeamRow*.BedState{Position (0.56,0,0,0), Size (0.44,0,1,0)}; KillFeed{AnchorPoint (0,0), (0,8,0,4)}.
  - Theme.Motion.Tray.FromScale = 0.85; Config.Stance.Phone (above); MetaConfig MatchHud.KillFeedLinesPhone = 2; MetaConfig NameTag.PhoneMaxDistance = 30; MetaConfig Statues.Label.Phone (above).
- Authority: display only. The client sends nothing new. Every decision stays where it was. The name-tag change is local to this client; CosmeticService is not touched.

INSTANCES CREATED:
- None saved. At run time only: PhoneLayout.Run (BindableFunction, Studio only) and the TrayScale UIScale on LeftGrid and AudioToggles.
- The check chunk's temporary VW_MobileCheck and VW_MobileCheckKit are destroyed; I verified none are left.
- The saved MenuButton is still Visible=false.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved-data change)

FIXES APPLIED:
- N/A
- One defect I found and fixed during my own proof, in PhoneLayout: a respawn parents the old character away instead of destroying it, so its tag's kept entry leaked once per death on a phone. unwatchHead now drops that entry.
  - Before the fix: kept went 1 -> 2 after a respawn. After: it stays at 1. Read back djb2 56976471.

PROOF TABLE
| # | What | Result |
|---|---|---|
| 1a | Desktop numbers recorded BEFORE any edit (extended check, desk 1920x1022) | HubRest 6.3%, MatchRest 5.5%, MatchFeed 6.5%, centre 0. HubHud desk: 79 visible, 0 issues. MatchHud desk: 114 visible, 0 issues. Saved in scratchpad\baseline-before.txt |
| 1b | Phone today, before the edits (calibration) | Hub 30.7% / 29.3% (designer: 32.1 / 30.5). Match 25.1 / 22.9, centre 4840 / 5192 px. Toggles in the jump zone. Tiles in the thumb zone |
| 1c | After the edits, phone rows applied, 772x332 / 844x332 | HubRest 18.3% / 17.5% (≤20) PASS. MatchRest 24.7 / 22.6 (≤26) PASS. MatchFeed 28.6 / 26.2 (≤30) PASS. Centre 0 px, touch 0, thumb 0 at both widths. HubHud 44 visible, 0 issues (44 px, text fits, in bounds, jump zone). Tray open: 75 visible, 0 issues. MatchHud 114 visible, 0 issues |
| 1d | Desktop after the edits | Identical: 6.3 / 5.5 / 6.5%, centre 0. HubHud desk 79 / 0 issues, MatchHud desk 114 / 0. Every panel, moment and ItemShop line equals the baseline |
| 2 | Play, _SetPhone(true), hub | PhoneLayout true on both guis, PhoneTray false. MenuButton shown at (14,56) 52x52. LeftGrid and AudioToggles hidden. ClassStrip hidden. GoalChip at (0.5,0,1,-70) |
| 2 | Tray | MenuPress gives PhoneTray true. LeftGrid at (0,88,0,56) and AudioToggles at (0,226,0,56), vertical, both visible. TrayScale is 0.85 at the press and 1.0 after 0.3 s. Menu badge hidden while open |
| 2 | Real mouse clicks | MenuButton closes the tray. Menu, then two Music clicks: tray stays open and MUSIC is ON again. Classes tile: tray closes and ClassesPanel opens. Menu then PLAY: tray closes and ModePicker opens |
| 2 | Badge sum | Real data (Index=1) shows "1". With Badge_Classes=2 set on this client only (put back to 0 afterwards) it shows "3" |
| 2 | _SetPhone(false) | 45 paths, 99 keys compared with the pre-phone snapshot: **0 differences**. Both guis PhoneLayout false; Menu badge hidden |
| 3 | Statue labels, phone | 6 labels at 232x48, Players hidden, MaxDistance 45. Debug().phone = {reach 45}. None at spawn. 25 studs up the plaza: SkyWars only, at 30.4 studs, while BedWars at 42.6 is also within 45. Walking across: BedWars only, at 28.9. Stable over 4 samples |
| 3 | Name tags, phone | Own tag Enabled=false; Bot_1's MaxDistance 60 -> 30 -> 60. A new tag on a respawned character came up hidden (server-made stand-in, same name, class and parent as AttachNameTag) |
| 4 | Harness BedWars match, 1 idle bot, phone on | Hearts at (0.5,-206,1,-80) 206x20, Heart1..10 at 20 px on a 20.6 px step; ArmorRow same row at (0.5,0,1,-80); XpBar (0.5,0,1,-60); InfoPanel (1,-4,0,4); TeamName 0.44, BedState 0.56/0.44 ("Blue (you)" fits). KillFeed at (8,4): 3 Hud_Notice kill lines give 2 visible, newest first, resting at (8,4) after PushDown. Then "reset" |
| 5 | Desktop session (phone never forced) | Live HubHud/MatchHud against StarterGui: 43 paths, 172 keys, **0 differences**. AudioToggles A(1,1) P(1,-14,1,-14) 230x44 Horizontal. MenuButton hidden. Statues 320x88, Players shown, reach 55. Own tag Enabled 60. Desktop Upgrades click opens the panel; tiles and toggles stay visible |
| 6 | Console | Clean in both sessions: server LogService has only the 3 boot lines, 0 warnings/errors; client 0. Edit console clean after the writes |
| - | CAS Sprint/Crouch | **Proved by code reading only.** A PC session has no ContextActionService touch buttons (Stance.Debug: phoneButtons=true, sprintButton=false, crouchButton=false), so placeButtons finds none and stops after its retries |

Both play sessions: the game check passed before each (foreground was Opera, then Claude; RobloxPlayerBeta had no window; the Riot Client is only a launcher). DevPlayLock was "phone-scripter" during the sessions and is cleared now. Both sessions were stopped; Studio is in Edit.

VERIFICATION:
- [x] Every script read back after writing; Studio djb2 equals the Selene/StyLua-clean copy for all 11; --!strict on line 1; last line `return <Module>` (ClientMain ends `end`); 128 scripts
- [x] Remote cross-reference: no remotes added or changed (R1 n/a)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1 (the existing ReceiptService one, not touched)
- [x] Every handler: no new handlers (E5, R3 n/a)
- [x] No DataStore code touched (E4); SCHEMA_VERSION = N/A
- [x] No magic numbers outside Theme/Config/MetaConfig rows; no loadstring (E3); no permission flag (E2)
- [x] Instances proved: no strays (VW_MobileCheck, VW_MobileCheckKit, PhoneLayout.Run all absent in Edit); MenuButton saved Visible=false
- [x] get_console_output clean
- [ ] Sprint/Crouch CAS size and position on a real touch device
  - A PC session cannot create CAS touch buttons; this needs Aiden's phone session, which the spec already plans.

ISSUES:
#1 [MEDIUM]: ItemShop panel runs past the left of the content area at W=772. It already existed and is not caused by this change; the new 772 run found it.
Location: StarterGui.ItemShop.Panel (600 px wide)
Expected: inside 0..772.   Actual: Panel and its title bar start at x -9; the title icon at x -2. Clean at 844 and at desktop.
Impact: on Aiden's notched iPhone the shop's left edge and title icon sit 9 px into the side inset.
Fix: architect / ui-designer — add an ItemShop phone row to Theme.Phone (ApplyPhoneRows takes any gui), or narrow the panel; luau-scripter wires the row if one is added.

#2 [LOW]: The tray's two columns touch on tall phone viewports
Location: Theme.Phone.HubHud LeftGrid (0,88,0,56) and AudioToggles (0,226,0,56)
Expected: a gap.   Actual: LeftGrid width is RelativeYY with a 148 px max, so content heights above about 389 (viewports about 447..500) push its right edge to 236, overlapping the toggles at 226 by up to 10 px. Fine at 332 and at iPhone Pro Max height. Seen in the PC-forced session.
Impact: cosmetic overlap of a tile edge and a toggle on foldables and rare tall phones.
Fix: architect — for example move the AudioToggles row to (0,244,0,56), or pin the LeftGrid tray size.

#3 [LOW]: XpBar row can touch the hotbar's top on tall phone viewports
Location: Theme.Phone.MatchHud XpBar (0.5,0,1,-60)
Expected: clear of the hotbar.   Actual: the hotbar is 0.1325 x H tall, so overlap starts at content height about 366 (1 px at iPhone Pro Max, 372) and reaches about 10 px at a 500-tall viewport. There is a 4 px gap at 332.
Impact: the XP bar's bottom edge touches the hotbar's top on large phones.
Fix: architect — tie the XpBar offset to the hotbar's height, or accept it.

#4 [LOW]: The tray has no fade
Location: UIKit.TrayIn / TrayOut
Expected: the spec's "UIScale 0.85 to 1 plus a fade".   Actual: UIScale pop and leave only. Fading needs a CanvasGroup (a structure change), and fading every descendant would fight the kit's own transparency writers.
Impact: motion is slightly less soft than specified.
Fix: experience-designer — decide whether to wrap LeftGrid/AudioToggles in a CanvasGroup, or drop the fade.

#5 [LOW]: A bare Player:LoadCharacter() character gets no NameTag. I observed this; I have not confirmed any live flow takes that path.
Location: server spawn path (CosmeticService.AttachNameTag is never called for it)
Expected: a tag on every character.   Actual: no tag within 10 s after a direct LoadCharacter. Returning from a match does tag the character.
Impact: if a hub death respawn uses the bare path, players lose their name tags in the hub.
Fix: luau-scripter (server) — check which respawn paths call CosmeticService.Dress; outside this client-only task.

#6 [LOW] (process): ui/99-mobile-check.luau run as a single execute_luau call finished in Studio but the MCP reply was lost twice ("Target is not reachable"), at about 3 s of work.
Location: ui/99-mobile-check.luau
Expected: one call returns the report.   Actual: run it as the set-up part, then P.crowd / P.check batches (they stay in _G.VWUI). That is how the numbers above were taken.
Fix: Game Master / ui-designer — run it in parts, or split the file into set-up and runs.

Also seen, not new and not mine:
- ShopPanel BuyButton and ItemShop CostButton icons overlap their Labels in the saved state at all three sizes. Same counts before and after the edits; run-time SetPrice lays them out.
- The spec's #11 tablet TouchLift is unchanged, out of scope as the spec says.

WAITING ON AIDEN:
- None

TOTAL: 11 scripts (1 created, 10 modified), 13882 lines (split count), +1003 / -15 this build; plus ui/99-mobile-check.luau (401 lines). Nothing committed: the mirror, gates and commit are the Game Master's.
READY FOR REVIEW
