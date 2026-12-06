<!-- Filed by the Game Master from the scripter's final message, 2026-11-10. -->

=== SCRIPTER REPORT ===
Cycle: voxelwars Release 1 "Controls" (after v460, live and private), luau-scripter build
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). I re-listed it before writing and after each play stop, and it never changed.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-controls.md. My harness says not to write report files, so this is the full report for the Game Master to file.
Architecture: C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md (Release 1: 1a, 1b, and the "Client feel" part of 1c)
Mode: E (cross-cutting)
Task: touch buttons, bridge assist, and the crouch camera drop with no lean. AnimationData and the crouch clips were not touched.

Before writing, the Studio hashes of all 7 scripts I touch matched the mirror (commit 0bab45a6, 128 scripts). There are now 129 scripts. Every write was proved by byte count plus djb2 against a local copy that passed Selene and StyLua.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.TouchActions (ModuleScript, 431 lines, 13689 bytes, djb2 2919204604)
  - Two buttons, Action and Use, in a "TouchActions" frame inside PlayerGui.MatchHud. They show only when UserInputService.TouchEnabled is true (or touch is forced in Studio) and the player's Mode attribute is set (a match or Training).
  - Hidden when a modal is open (SetModal from ClientMain), when CutsceneHidden is set, and when GuiService.TouchControlsEnabled is false.
  - Icons follow the held item's Kind (its own icon, otherwise the button's default). Use is dimmed when the held item can't be used.
  - A press goes to Interact.TouchPrimary or TouchSecondary. It sends nothing itself.
  - A device without touch builds nothing.
  - Studio-only BindableFunction "Run" with commands SetTouch, Press, SetBridge and State.

SCRIPTS MODIFIED (bytes/djb2 before -> after):
- StarterPlayer.StarterPlayerScripts.Controllers.Interact (ModuleScript, 628 -> 994 lines; 20466/1523735482 -> 34176/3350362004) [rewrite, existing lines byte-identical]
  - The mouse handler bodies are now primaryDown, primaryUp, secondaryDown(touch) and secondaryUp. The mouse calls them exactly as before.
  - New: TouchPrimary(down), TouchSecondary(down), SetTouchAim(on). aimRay uses the screen centre for a thumb. SetEnabled and onFocusLost also clear the touch state.
  - placeBlock now takes (key, normal, block) explicitly.
  - Bridge assist (crouched with a block in hand only) and a client-only ghost outline (BridgeGhost part plus a SelectionBox under the camera).
  - Crouched only: a place whose cell holds his own body, or one on the top of his own block, is not sent.
  - Studio-only _SetBridge(on) control, plus DebugTouch() and DebugBridge().
- StarterPlayer.StarterPlayerScripts.Controllers.Stance (ModuleScript, 520 -> 560 lines; 16658/1588117905 -> 17986/2189762588) [surgical, 6 edits]
  - updateCameraDrop runs on Heartbeat. While Current() is Crouch it tweens Humanoid.CameraOffset to (0, CrouchCameraDrop, 0), and back to 0 otherwise. It sets the value at once with reduced motion. Local only.
  - Debug() gains cameraDrop and cameraGoal.
- StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer (ModuleScript, 1583 -> 1603 lines; 50905/1025838799 -> 51660/247114639) [surgical, 6 edits]
  - New crouchPose(rig): true when the Base clip is Crouch_Idle or Crouch_Walk, which covers Stance Crouch and bridging.
  - layeredAt takes a `crouched` flag and uses the row's RootMaxDegCrouch instead of RootMaxDeg.
  - applyLean treats crouched as not free, so the lean eases to 0 instead of popping.
- StarterPlayer.StarterPlayerScripts.Controllers.UIKit (ModuleScript, 2955 -> 2974 lines; 88140/3879173881 -> 3233901202, 88782 bytes) [surgical, 1 edit]
  - _SetTouch now notifies listeners.
  - New UIKit.WatchTouchForced(listener).
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 170 -> 176 lines; 5876/1774607591 -> 6167/430563413) [surgical, 4 edits]
  - Requires TouchActions, calls TouchActions.SetModal(open) in applyModal, and spawns TouchActions.Init(Interact, Hotbar).
- ReplicatedStorage.Shared.Config (ModuleScript, 2376 -> 2411 lines; 74509/3575678489 -> 77102/2453009699) [surgical, 3 edits]
  - New Input.Touch and Input.Bridge blocks.
  - Stance gains CrouchCameraDrop = -0.6 and CrouchCameraSeconds = 0.15.
  - The polish clip rows gain RootMaxDegCrouch = 30.
- ReplicatedStorage.Shared.Theme (ModuleScript, 1200 -> 1254 lines; 45576/4081829495 -> 47825/498781718) [surgical, 3 edits; the last moved the phone rows after measuring]
  - Theme.Touch holds the tablet places (right edge, under the InfoPanel and above the ContextButtonFrame) and the look.
  - Theme.Bridge.Ghost holds the ghost's look.
  - Theme.Phone.MatchHud gains "TouchActions.Action" and "TouchActions.Use" rows: top line, about the middle, both 56x56.
- Repo, not a Studio script: T-Interactive/games/voxelwars/ui/99-mobile-check.luau (+42 lines)
  - New addTouch(f), called by stage() for MatchHud's phone runs, so the crowding check now measures the touch buttons.
  - It mirrors TouchActions' builder with the kit's fresh Theme, because an Edit require keeps the old Theme. Nothing has been committed.

REMOTES:
- None new and no handler changed. The touch path fires the existing Block_Action ("BreakStart", "Break", "Place"), Combat_Attack, Combat_UseItem, Combat_BowDraw and Combat_Shoot through the mouse's own functions. No server script was edited.

INTERFACE CONTRACT:
- Attributes read, none written:
  - Player "Mode" (match or Training)
  - Player Config.Anim.Polish.CutsceneAttribute ("CutsceneHidden"; MetaUI is its writer)
  - Character Config.Stance.Attribute (AnimationPlayer reads it via the crouch clips)
  - Block parts' "Block" and "Key"
- Config keys:
  - Input.Touch: ActionKinds, ActionIcon "Sword", UseKinds, UseIcon "Plus", ActionLabels, ActionLabel, UseLabels, UseLabel, FallbackDisplayOrder 4
  - Input.Bridge: Enabled true, EdgeBand 1.25, MissReach 3, MissLateral 0.5, MinDownward 0.2, TopFaceMin 0.9, FootSlack 0.5, StandSlack 0.5, SupportProbe 0.6, EmptyProbe 1, OccupancyScale 0.96 (equal to VoxelService's OCCUPANCY_SCALE), ResendSeconds 0.5
  - Stance: CrouchCameraDrop -0.6, CrouchCameraSeconds 0.15
  - Anim rows: RootMaxDegCrouch 30
- Theme rows: Touch.Action and Touch.Use (AnchorPoint, Position, Size), the look rows, Bridge.Ghost, and Phone.MatchHud["TouchActions.Action" / "TouchActions.Use"].
- Bridge rule:
  - Heading: the view's horizontal direction snapped to a grid axis.
  - When the crosshair is on the top face of his own block, within EdgeBand of an edge on that axis, or when it misses every block while pointing down past the edge he faces (≤ MissReach past it on that block's top plane), the place target becomes that block with the normal toward the edge.
  - It fires only if the cell beside is empty and holds no part of his body. The same cell is not asked for again within 0.5 s.
- Authority: unchanged. The client names a block key and a face, as before. The server still checks reach, line of sight, bounds, mode rule, occupancy and rate.

INSTANCES CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.TouchActions (ModuleScript): see above.
- At run time, client only:
  - PlayerGui.MatchHud.TouchActions (Frame), built on touch devices only.
  - Camera.BridgeGhost (Part: CanQuery, CanCollide and CanTouch false, Transparency 1) and Camera.BridgeGhostOutline (SelectionBox).
  - A Studio-only TouchActions.Run BindableFunction.
- Temporary measuring guis (VW_MobileCheck, VW_MobileCheckKit, VW_TabletProbe) were destroyed; I checked each one is gone.

ASSETS USED:
- None new. Icons are existing Theme.Icons keys (Sword, Plus) and existing Item_<id> keys.

SCHEMA MODULE: N/A (no saved-data change)

FIXES APPLIED: N/A

PROOF (each check has a control that fails first):
| Check | Result | Evidence |
|---|---|---|
| C160 desktop, 0 differences | PASS | Fresh session, harness Bed Wars, no _SetTouch: TouchActions built=false. MatchHud children are the original six (ArmorRow, Hearts, Hotbar, InfoPanel, KillFeed, XpBar). A real left click on the bot gave "@player Attack ok" and 20 damage. |
| C160 hub hides | PASS | _SetTouch(true) in the hub: shown=false and nothing built. Back in the hub after the match: shown=false. |
| C160 shown in Bed Wars and Training | PASS | With _SetTouch(true), both buttons are visible in the harness Bed Wars and in Training (entered through the real TrainingGatePrompt). I saw them on a screen capture: "Use" and "Hit" at the right edge. |
| C160 Action tap swings at a bot | PASS | Bot health 100 -> 80. The server log shows "@player Attack ok" and melee WoodSword 20. |
| C160 Action hold breaks a placed block | PASS | Wool 1,35,470 was gone after a 0.75 s hold (BreakStart then Break). Breaking was true mid-hold. |
| C160 Use hold places | PASS | A 0.9 s hold, uncrouched, sent "Place ok" x3. Two more were refused "rule": that is the mode's own pillar rule on the old uncrouched path, unchanged. |
| C160 Use tap eats a golden apple when hurt | PASS | Health was set to 50 through the harness, Use was tapped: "UseItem ok" and health 55 -> 95. The icon showed Item_GoldenApple and "Eat". |
| C160 Action hold/release draws and shoots the bow (Training) | PASS | In Training (bow given with the harness's `give`; not tested through the Training panel): the client was drawing mid-hold. tBowRow showed started 1, held 1.32 s, power 1, shots 1, results release 1. |
| C160 hides in a modal | PASS | A real T key opened the Training panel: modal, hidden, press refused, Interact disabled. T again closed it and the buttons came back. |
| C160 hides in the cutscene | PASS | Setting CutsceneHidden=true hid the buttons and a press was refused; false brought them back. TouchControlsEnabled=false also hides them. |
| C160 mobile check, 772 and 844 | PARTIAL | Zones are clean at both widths (centre 0 px, touch zone 0, thumb zone 0, issues 0). Cover at 844 is within budget: 24.87% at rest, 28.42% with the feed. Cover at 772 is over budget: 27.19% at rest (budget 26) and 31.04% with the feed (budget 30). See #1. |
| C161 control: assist off (_SetBridge false), same walk | FAILS AS IT SHOULD | Shift held, S held, look down 78°, right mouse held: he stopped at the edge (z 1431.1) and did not fall. The server log had 50 of 50 "Place occupied" and 0 blocks over the void. |
| C161 bridge assist on, real input | PASS | Same inputs, run 3.5 blocks back from the edge. 19 of 19 "Place ok" and 0 refused. 16 Wool cells over the void, 0,33,477..492 in one line. He went z 1424 -> 1524 at a constant Y of 105.25 and 100 health, so no fall. 19 assisted sends, ghost seen. |
| C161 uncrouched targeting unchanged | PASS | Standing at the same edge with the right button held: every request named the support's top face and was refused "occupied" (the old behaviour). The client's assisted-send count stayed at 19. Standing, the code path is the old one exactly: placeKey = key, normal = hoverNormal, block = hoverBlock. |
| C162 camera drop | PASS | Real Shift: Stance Crouch and CameraOffset (0, -0.6, 0). Release: 0, 0, 0. |
| C162 no lean while crouched | PASS | Crouch-walking with a 35° turn: max leanPitch 0.000 and leanRoll 0.000 (base Crouch_Walk). Control, standing, same walk and turn: leanPitch 2.08 and leanRoll 0.17. |
| Lint | PASS | Selene (roblox std) shows 0 errors and 0 warnings on all 8 files. StyLua --check is clean. |
| Console | PASS | 0 errors and 0 warnings on the client and the server in both play sessions. |
| Play safety | PASS | Game check before play: no game in front; the windowless idle RobloxPlayerBeta (13:22) is a leftover. DevPlayLock "controls-scripter 1794344376" was set and is now cleared (nil). Harness is reset, Studio is back in Edit. |

VERIFICATION:
- [x] Every script was read back after writing: byte count and djb2 equal the local linted file, and --!strict is on line 1 of all 8.
- [x] Remote cross-reference: no new remote or handler. The touch path uses the mouse's existing callers (R1 unaffected).
- [x] Purchase-finished handlers: none touched (R2). ProcessReceipt assignments are not touched (client-only change).
- [x] Server handlers are not touched (E5, R3). Client presses are refused while hidden or disabled.
- [x] No DataStore code (E4). SCHEMA_VERSION N/A.
- [x] Every tunable is a Config or Theme row. No loadstring (E3) and no permission flags (E2).
- [x] Instances proved: TouchActions is a ModuleScript under Controllers. The run-time frame, ghost and Run were seen in play. Edit-mode leftovers are none.
- [x] Console clean (Edit-mode log shows only the boot lines and an older mirror dump; both play sessions show 0 errors and warnings).

ISSUES:
#1 [MEDIUM]: The phone crowding budget can't hold two ≥56-pt buttons at 772 x 332
Location: Theme.Phone.MatchHud["TouchActions.*"], reports/v1/experience-designer-phone-look.md CROWDING BUDGET
Expected: match cover ≤ 26% at rest and ≤ 30% with the feed, at 772 and 844.
Actual: 772 is 27.19% / 31.04%; 844 is 24.87% / 28.42%.
- The 772 baseline is 24.74%, so there is 1.26% headroom. Two 56x56 buttons in free space add 2.45% wherever they go.
- Zones are clean. The fix is arithmetic, not placement.
Impact: none on play; the check's budget line fails at 772.
Fix: experience-designer decides one of:
- (a) a touch-device budget of 28% at rest and 32% with the feed (the buttons are controls, not clutter), or
- (b) hide the XpBar on phones in matches (−2.6%), or
- (c) a different layout. Any of these is Theme rows only.

#2 [MEDIUM]: The phone buttons sit at the top middle, not the suggested right-edge column
Location: Theme.Phone.MatchHud
Expected: a right-edge column above the jump corner.
Actual: on phones the right edge is the InfoPanel from y 4 to 148, and the touch zone starts at 152, so no 56-pt column fits at 772 (the suggested (1,-80,1,-250) lands on the InfoPanel). I placed the pair on the top line around the middle: Use 321..377 and Action 385..441 x 6..62 at 772. That is 53 px short of the Lobby button and clear of the kill feed (ends at 268). It also clears both at 844 and 932, and at 667 by 0.5 px.
Impact: reachable, but a stretch for the right thumb.
Fix: Aiden's phone run judges reach. experience-designer can retune the rows or move the InfoPanel; no code change.

#3 [LOW]: The match HUD already fails the zones at 667 x 317 (iPhone SE/8 class), before these buttons
Location: StarterGui.MatchHud phone rows
Expected: zones clean.
Actual: base layout already fails: centre 1176 px covered and 18 items in the touch zone (hotbar, InfoPanel, XpBar). The spec only budgets 772 and 844.
Fix: experience-designer, if small phones matter.

#4 [LOW]: Tablet places are measured but not seen on a device
Location: Theme.Touch
Actual: Action 928..1000 x 247..319 and Use 852..916 x 251..315 at 1024x710. Clean of the InfoPanel (ends at y 194) and above the ContextButtonFrame (y ≥ 0.5H). The engine's tablet Sprint and Crouch defaults can't be measured from a PC.
Fix: Aiden's tablet, if any.

#5 [LOW]: Behaviour note on purpose, crouched only
While crouched, a place on the top of the block he stands on is never sent. That cell is his body's ("occupied"), or the bridge's last block's neighbour, where it would land at his shins. Standing is unchanged. The reviewer should confirm this is acceptable.

#6 [LOW]: Docs left for the Game Master
Per the plan, buglist P1 and T6, ask 23 and the architecture "Every action has a touch path" ticks wait for Aiden's phone run. The mirror is not refreshed: write-mirror and mirror-gate are the Game Master's.

WAITING ON AIDEN:
- None from this build. The phone run (swing, break, place, eat, bow, bridging, crouch view) is already Release 1's planned step.

TOTAL: 8 scripts (1 created, 7 modified), 8403 lines across the 8; +461 net lines
READY FOR REVIEW
