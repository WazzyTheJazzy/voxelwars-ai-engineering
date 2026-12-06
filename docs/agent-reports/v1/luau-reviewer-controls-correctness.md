<!-- Filed by the Game Master, 2026-11-10, from workflow wf_c54cc920-029 (correctness lens). The agent could not write report files; the text below is its returned result, verbatim. -->

## VERDICT: PASS

## FINDINGS

### L1 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.TouchActions:208-212 (releaseAll), :224-229 (press Watch), :415 (WindowFocusReleased); Interact:578-589 (onFocusLost)

When the buttons hide (Mode cleared at match end, CutsceneHidden, TouchControlsEnabled off), a touch is cancelled, or the window loses focus, TouchActions calls release(), which runs Interact.TouchPrimary(false), then primaryUp, then releaseDraw. A bow draw already held past MinDrawSeconds therefore fires an arrow. Interact's own rule for a lost focus is to cancel the draw (onFocusLost calls endDraw). Both modules connect WindowFocusReleased, so the outcome depends on which handler runs first. Opening a modal is safe, because applyModal calls Interact.SetEnabled(false) before TouchActions.SetModal. Touch only: mouse and desktop behaviour is unchanged.

Fix:

Interact.luau, add after Interact.TouchSecondary:

-- TouchActions hid its buttons or the window lost focus: both thumbs let go and a draw is cancelled, never shot, as a
-- lost focus does for the mouse.
function Interact.TouchCancel()
	if touchPrimary or touchSecondary then
		touchPrimary, touchSecondary = false, false
		lmbDown, rmbDown = false, false
		endDraw()
	end
end

TouchActions.luau, replace

local function releaseAll()
	for _, row in rows do
		release(row)
	end
end

with

local function releaseAll()
	if interactApi then
		interactApi.TouchCancel() -- hidden or out of focus: a held draw is cancelled, never shot
	end
	for _, row in rows do
		release(row) -- Interact already let go, so this only resets the button's look
	end
end

### L2 [LOW] ReplicatedStorage.Shared.Theme:1251-1254 (Phone.TrainingHud, placement step) against StarterGui.MatchHud.InfoPanel (SizeConstraint RelativeYY, Size 0.59 x 0.4337 of height, UISizeConstraint Min 196x144 Max 260x190)

OpenButton (290,4) and DpsMeter (8,152) are fixed offsets that assume the InfoPanel stays at its 196x144 minimum, which holds only while the content height is 332 or less. The InfoPanel grows with height: its right edge is 8 + clamp(0.59H, 196, 260) and its bottom is 4 + clamp(0.4337H, 144, 190). The Training button starts to overlap the Lobby button at a content height of about 346, and the meter overlaps the InfoPanel from about 341. On a 932x430-class phone (content about 351) the overlaps are about 3 px and 4 px. Near the 500 px phone limit (content about 421) they are about 44 px and 35 px. Separately, at 667 content width the 260-px-minimum KillFeed (399..659) sits under the Training button (DisplayOrder 6 over 4). Aiden's iPhone (772x332) is clear, with gaps of 8 px and 4 px. This is a layout matter, so the owner is ui-designer / experience-designer.

### L3 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.MatchHud:481

The comment is stale since the placement step moved the phone KillFeed to the top right (Theme.Phone.MatchHud.KillFeed AnchorPoint (1,0), (1,-8,0,4)). The MetaConfig:1040 comment was updated, but this one was not.

Fix:

Current: -- How many lines the feed shows: fewer on a phone, where it sits in the top left corner.
Replacement: -- How many lines the feed shows: fewer on a phone, where it sits in the top right corner.

### L4 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.TouchActions:260-266 (shouldShow)

Visibility keys on UserInputService.TouchEnabled, as the plan chose. A touchscreen Windows laptop used with mouse and keyboard therefore shows the two buttons on its match HUD (at the tablet places). Mouse aim and clicks are unaffected, because touchAiming() also requires GetLastInputType() == Touch. Only the HUD differs. If this matters, a later pass could also require the last input or PreferredInput to be touch. Not seen on such a device.

### L5 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:710-711 (showGhost) and :867-878 (secondaryUp click path)

With the mouse not LockCenter (pressFree true, for example a free-mouse third-person Training view), a crouched player holding a block sees the bridge ghost. The hold path is off, though, and a click goes through secondaryUp, which places on hoverBlock/hoverNormal and ignores both the assist and the held-back rules. The ghost then promises a cell the click never asks for, and the click is usually refused as 'occupied'. First-person matches (LockCenter) and touch (pressFree false) are unaffected. A fix could hide the ghost while the mouse is free, or route the click through the same placeKey.

## VERIFIED CORRECT

Inputs and scope. The prompt had no Cycle or Report path lines. The harness forbids report files, so these findings are returned only here. Scope is MEDIUM: the 8 controls scripts (the 17c3bbb1..209a6c3b mirror diff), the 4 placement scripts, and their integration points (MatchHud, Hotbar, AudioBlocks, VoxelService occupancy, UIKit phone rows, Grid, CharacterRig). Every in-scope source was read to its end, either in full or as diff plus surrounding code. Studio is identical by hash, so the reads are the Studio truth.

Studio state. Edit mode, with no play session; I started none. The studio id is still bdf0a278-d263-42d3-86b0-806352972559 (place 102398406188704). The place has 129 scripts, DevPlayLock is nil, and there is no AnimationData_New.

Hashes. Studio bytes and djb2 equal the mirror at 209a6c3b for:
- Interact 34176/3350362004
- TouchActions 13689/2919204604
- Stance 17986/2189762588
- AnimationPlayer 51660/247114639
- UIKit 88782/3233901202
- ClientMain 6167/430563413
- MatchHud, MatchCamera, Grid and CharacterRig
Studio also equals the placement step's linted local copies byte for byte: Theme 48948/1843888662, Config 77127/268185665, MetaConfig 97411/4264821644 and TrainingPanel 19566/3399052135. Their diff against the mirror is exactly the stated rows: the 7 Theme rows, the 2 Stance.Phone rows, 1 MetaConfig comment, and the TrainingPanel Theme require plus the WatchPhone hook. I re-ran Selene with the voxelwars selene.toml (0 errors, 0 warnings, 0 parse errors) and StyLua --check (clean) on those 4. All files keep --!strict on line 1.

Foreman. mirror-gate PASSED at 209a6c3b with 0 findings, so there is nothing to judge.

Mouse parity (against 17c3bbb1):
- primaryDown, primaryUp, secondaryDown(false) and secondaryUp are the old InputBegan/InputEnded bodies statement for statement. In secondaryDown(false), pressFree = not false and MouseBehavior ~= LockCenter, which is the old expression.
- placeBlock(key, hoverNormal, hoverBlock) sends and notifies exactly what the old placeBlock(key) did.
- aimRay only gains `or touchAiming()`. On a mouse-only PC that is always false: the touch flags are set only by TouchActions, which builds nothing without TouchEnabled or a Studio force.
- Standing hold-to-place: placeKey = key, placeNormal = hoverNormal, placeOn = hoverBlock and bridge = nil, so the send condition and its arguments are the old ones. The new early return (line 733) is at the end of update. The heldBackFrames branch cannot be reached while standing.
- SetEnabled and onFocusLost only add clearing of the touch flags.
- Desktop changes exist only while crouched: the bridge assist, held-back sends, the camera drop, no lean, and RootMaxDegCrouch 30. These are plan 1b and 1c as designed.
- Scripter note #5 is acceptable. With B=3 and the 0.4-stud edge-guard overhang, a hit on the top of his own block (ownTop) means his body overlaps that cell, so the server already refused those sends as 'occupied'.

Bridge assist:
- bodyIn mirrors VoxelService.cellOccupiedByCharacter exactly: Include filter, a box of B*0.96, and HeldItem and Hitbox skipped.
- The ghost part has CanQuery false, so hover raycasts and overlap queries ignore it.
- No remote or server handler changed. The request still names a block key and a face, and the server checks reach, sight, rule, occupancy and rate.
- AudioBlocks.OnPlaceTry accepts the support block and the horizontal normal.
- There is no require cycle: Stance requires only CharacterRig, Config, Net and UIKit. Stance.Current() is safe before Init (humanoid nil gives Walk).
- Per-frame cost while crouched with a block: at most 2 raycasts and 2 GetPartBoundsInBox calls.

TouchActions:
- The show rule is touch (or Studio force), Mode set, no modal, no CutsceneHidden, and TouchControlsEnabled on. Each input to it has a change hook: the Mode and CutsceneHidden attribute signals, the TouchControlsEnabled property signal, SetModal from applyModal, and WatchTouchForced.
- Hiding releases both rows.
- Init is idempotent, and every connection is made once for the module's lifetime. The per-press InputObject watch is disconnected on release.
- MatchHud has ResetOnSpawn false, so the frame survives respawn.
- SetModal before Init only records the state.
- applyModal disables Interact before it hides the buttons, so no stale press survives a modal.
- Icons repaint on Hotbar.Changed (which fires on every slot or selection change) and when the buttons show.
- Buttons built late get the phone rows through PhoneApplied plus ApplyPhoneRows, which skips rows already applied.
- The Run BindableFunction and _SetBridge are Studio only.

UIKit: _SetTouch asserts Studio and notifies a cloned listener list through task.spawn. WatchTouchForced calls the listener once, returns an unsubscribe, and has a single caller.

AnimationPlayer: crouchPose reads the Base layer's clip (Crouch_Idle or Crouch_Walk, gated by POLISH_ON). Both layeredAt call sites pass the crouched flag. The standing limit is still RootMaxDeg. applyLean only adds `not crouchPose`. Both apply to every rig.

Stance updateCameraDrop:
- Current() returns Walk on stand, death (Health 0), and CutsceneHidden, so the drop tweens back to 0 in each case.
- A new humanoid forces a fresh evaluation, and the old tween is cancelled first.
- Reduced motion sets CameraOffset directly.
- Heartbeat cost is one Current() call plus a compare per frame; a tween is created only on a change.
- Stance is the only CameraOffset writer in the place.
- With a menu open, the crouch persists (Shift held, or the phone toggle on), consistent with the body staying crouched on the server.

Placement:
- The rows use only PHONE_KEYS (AnchorPoint, Position, Size).
- "InfoPanel.LobbyButton" resolves to a real child. InfoPanel has ClipsDescendants false, so the button at (1,6) still draws outside the panel.
- RestorePhoneRows writes back every recorded key, including the new AnchorPoints.
- OpenButton and DpsMeter are direct children of the TrainingHud root. Card uses the default AnchorPoint of 0.
- The WatchPhone hook sits in Init, which runs once, after BindHoverTree; phoneWrite updates slide rests. Desktop and tablet are unchanged.
- Stance.Phone and touch geometry at 772x332:
  - Sprint 608..664 x 249..305
  - Crouch 684..740 x 172..228
  - Action 596..668 x 156..228
  - Use 680..744 x 96..160
  - engine jump 677..747 x 242..312
  The gaps are 13, 14, 16, 21 and 12 px, as the comments state.

Kid safety:
- One ProcessReceipt assignment (ReceiptService:74).
- PurchaseFinished appears only on the server, where PassService re-checks ownership.
- PolicyGate is untouched (GetPolicyInfoForPlayerAsync in PolicyGate).
- The game has no TextBox.
- No handler takes an amount, reward, position or outcome; the touch path reuses the mouse's remotes unchanged.

## NOT CONFIRMED

- Mirror and gate after the placement: Studio is now ahead of the mirror for Theme, Config, MetaConfig and TrainingPanel. The Game Master must run write-mirror and then mirror-gate before the playtester. My Selene and StyLua runs on those 4 copies were clean.
- Crowding budget: whether the new rows meet it at 772 and 844 (scripter #1) is not measured. The ui-designer's 99-mobile-check update is still pending, and it should also run a taller phone (content about 351) for L2.
- Device checks: on-device reach and placement on Aiden's phone, the tablet Theme.Touch places against the engine's Sprint and Crouch slots, and how the -0.6 first-person camera drop looks. These belong to C162 stills and Aiden's phone run.
- L1 signal order: which WindowFocusReleased handler runs first, Interact's or TouchActions'. A phone test would show it: hold a drawn bow on Action, then background the app.
- L4: the buttons on touchscreen laptops have not been seen on such a device.
- L5: not seen in a free-mouse third-person Training session.
- No play session was started by this review.
