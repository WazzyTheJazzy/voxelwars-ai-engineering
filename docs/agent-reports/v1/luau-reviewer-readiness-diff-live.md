<!-- Filed by the Game Master, 2026-11-10, from workflow wf_63ddeb43-06f (release readiness, lens "diff-live", read-only on git edf52257..ecd29008). The agent could not write report files; the text below is its returned result, verbatim. -->

## VERDICT: PASS

## FINDINGS

### [MEDIUM] T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/AnimationData.luau 3908-4140 (Crouch_Idle, Crouch_Walk), 11610 (Sneak); with Interact.luau:369 (bodyIn), CharacterRig.luau:90, Stance.luau:216

Not confirmed, not a known defect: the new crouch pose (Version 1a6839b341ed) has never run with frames and real input together with the bridge assist and the camera drop. C161 (16 blocks bridged, control 0) and C162 (CameraOffset -0.6 on a real Shift) were proven at 209a6c3b, before this AnimationData was installed at a6ffaaf3. I think a defect is unlikely (about 10-15%), but this is the one runtime path every crouching player on live will hit.

Evidence: roblox-playtester-release1.md PENDING FRAMES: 'The C160-C162 proofs ran before this AnimationData was installed.' computer-player-release1.md: Humanoid.CameraOffset.Y read 0.000 while crouched (no frames, so the tween never ran), and B7/B8 (C162 stills, C161 re-run) were not run. What the new pose changes on the client: the RootJoint P moves from (0,-0.281,-0.281) to (0,-0.368,0.915), the hips are pushed 0.84 back, and CharacterRig.luau:90 makes the Torso collidable. crouch-clips.md says its lower back now reaches about 0.76 studs past the root's back face. Interact.bodyIn (Interact.luau:369) measures the client's animated parts, while VoxelService measures the server's unanimated ones. My own arithmetic says bridging still works. The target cell is beside the support at the support's level, and the server's box (B*0.96) tops out at feetY-0.06. check_pack reports 'Deepest through the floor 0.00', so the legs never enter that cell. The aim follows the HRP plus CameraOffset, not the pose. The only mismatch is a cell directly behind him at body height: the client holds back a place there that the server would accept. That needs third person and is negligible. The pose itself was read back in play (RootJoint pitch -23.9, Neck +23.9, lean 0, rate 1.029) and C60 passes 315/315, but no eye has seen it in Roblox.

Fix: No code change. Before Alt+P, once the display is awake: run B8/C161 on this build (crouch at an island edge, walk back, look down about 78 degrees, hold Use or RMB; expect 8 or more 'Place ok' over the void and 0 falls, with the _SetBridge(false) control still failing). Run B7/C162 too: CameraOffset.Y reaches -0.6 within 0.01 about 0.3 s after crouching and 0 after standing, plus one third-person still of Crouch_Idle and Crouch_Walk. About 5 minutes in all.

### [LOW] T-Interactive/games/voxelwars/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/TouchActions.luau 260-266 (shouldShow); MatchCamera.luau:148-166; Interact.luau:269-286

On touch devices the Action and Use buttons stay up in views that draw no crosshair: Training's third-person view, the match-over view, and while dead. Every touch press aims at an unmarked screen centre there.

Evidence: MatchCamera.refreshMouse enables the crosshair only when `view == "First" and alive and not modal` (MatchCamera.luau:149-152). wanted() returns "Third" for Training with the view button and "Over" after the match (156-166). TouchActions.shouldShow checks only touch, Mode, modal, CutsceneHidden and TouchControlsEnabled (260-266). While shown, touchAiming() makes aimRay use ViewportPointToRay(centre) (Interact.luau:269-283). In third-person Training, Hit, Mine and Place therefore land wherever the centre ray meets the world behind his head. Only the block highlight gives feedback; dummies and bots give none. On the server nothing changes: it refuses as before. Before this release phones had no action path at all, so this is a new gap, not a regression.

Fix: Show the crosshair on touch whenever the buttons show, for example by passing a touch-shown flag to MatchCamera so refreshMouse uses `(view == "First" or (touchShown and view == "Third")) and alive and not modal`. Or have TouchActions hide in "Over" and while dead. Low priority; Aiden's phone run can judge it.

### [LOW] T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/Theme.luau 1220-1232, 1253-1256; UIKit.luau:182-187; TrainingPanel.luau:553-622

Desktop parity is not exact for short windows. IsPhone keys on viewport height (500 or less) alone, so a mouse-and-keyboard player in a short window now gets the new phone rows: InfoPanel and Lobby top left, KillFeed top right, and TrainingHud following the InfoPanel. On v460 the same window had the InfoPanel top right and the KillFeed top left.

Evidence: UIKit.isPhone: `camera.ViewportSize.Y <= Theme.Kit.PhoneMaxHeight` with no TouchEnabled check (UIKit.luau:182-187). In Theme.Phone.MatchHud, InfoPanel changed from `Position = UDim2.new(1, -4, 0, 4)` to `AnchorPoint = Vector2.zero, Position = UDim2.fromOffset(8, 4)`, an 'InfoPanel.LobbyButton' row is new, and KillFeed moved to (1,-8,0,4). Phone.TrainingHud is new and is applied by TrainingPanel's WatchPhone hook. The touch buttons are not built on such a desktop (TouchEnabled false), and clicks, aim and placement are untouched, so this is cosmetic. The rule itself predates this release.

Fix: None needed for Release 1. If exact desktop parity matters, gate MatchHud's and TrainingPanel's phone rows on `UserInputService.TouchEnabled` (or UIKit.isTouch) as well as the height.

### [LOW] T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/Config.luau 568-569 (Stance.Phone); Theme.luau:1242-1245 (TouchActions.Use)

Phone muscle memory changes. Sprint and Crouch have swapped places since v460, and the Crouch toggle (which is what holds the edge guard) sits 12 px under Use. A low Use press mid-bridge can uncrouch a player who is walking backwards over the void.

Evidence: v460 (edf52257 Config:534-535): SprintPosition (1,-88,1,-156) above jump, CrouchPosition (1,-164,1,-83) left of jump. Now: Sprint (1,-164,1,-83) and Crouch (1,-88,1,-160). A returning phone player who taps 'above jump' to sprint now toggles Crouch instead (speed x0.45). Use covers W-92..W-28 x H-236..H-172 and Crouch covers W-88..W-32 x H-160..H-104: a 12 px gap. The bridging flow is 'tap Crouch, then hold Use', and the edge guard exists only while crouched (Stance). touchux already lists it under NOT CONFIRMED. It was a layout decision, not a code defect. Separately, at about 724 pt content width (812-pt iPhones) the Sprint slot overlaps hotbar slot 9 (placement report #2). That is the same rect v460's Crouch button had, so it is not a regression.

Fix: Aiden's phone run should cover it: bridge 10 or more blocks backwards with tap Crouch then hold Use, and check that no stray Crouch tap happens. If it misfires, experience-designer widens the Use-to-Crouch gap; that is Theme and Config rows only.

### [LOW] T-Interactive/games/voxelwars/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/TouchActions.luau 193-212 (release, releaseAll), 415; Interact.luau:578-590, 848-852, 881-890

The correctness lens's L1 is still open. When the buttons hide, or when a phone app is backgrounded, a drawn bow can shoot instead of cancelling, depending on which WindowFocusReleased handler runs first.

Evidence: releaseAll calls release(row), then send(row,false), Interact.TouchPrimary(false), primaryUp() and releaseDraw(), which fires shootRemote if the draw was confirmed for at least MinDrawSeconds. Interact.onFocusLost cancels with endDraw, but only if it runs before TouchActions' handler; both connect WindowFocusReleased. The server accepts the shot while the match is Playing; at match end it refuses. The effect is one arrow at the current crosshair. Touch only.

Fix: Apply the L1 replacement from luau-reviewer-controls-correctness.md (an Interact.TouchCancel() that clears both thumbs and calls endDraw, called first in releaseAll) in the next pass. It does not block.

### [LOW] T-Interactive/games/voxelwars/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau 474-488 (showGhost), 260-266 TouchActions.shouldShow, 313 TouchActions.ensureBuilt

Earlier LOWs, still open and still latent or cosmetic on live: the buttons show on touchscreen laptops and Chromebooks (L4), showGhost reparents to a camera that might be destroyed (bridge #4), and the legacy fallback gui never gets its phone rows (touchux #5).

Evidence: shouldShow keys on UserInputService.TouchEnabled. On hybrid devices that draws the buttons at the tablet places, but mouse aim is unaffected because touchAiming() also needs LastInputType == Touch. Nothing in the place replaces workspace.CurrentCamera: the only Camera instances are ViewportFrame cameras in Icon3D, MetaUI and RigPreview, so `ghostPart.Parent = camera` cannot hit a locked parent today. StarterGui ships MatchHud, so the `gui.Name == HUD_NAME` gate in ensureBuilt never meets the fallback.

Fix: Backlog. No change before this publish.

## COVERED

Read-only lens (diff coverage and live safety) on git diff edf52257..ecd29008 -- src-mirror (14 files). No Studio MCP call and no file edits. The mirror at ecd29008 is identical to c858101e, the tree the playtester (8/8) and the computer-player tested. Foreman last-gate.json was written at mirror stamp 2026-11-10T23:38:25.229Z (the manifest's 'at'): 129 files, 0 blocking, 0 findings. I re-ran the vendored Selene (game selene.toml) and StyLua --check (game stylua.toml) on the 10 changed sources (TouchActions, Interact, Stance, AnimationPlayer, TrainingPanel, UIKit, ClientMain, Config, Theme, MatchHud): both exit 0, no output.

1. HUNK COVERAGE.
- .mirror-manifest.json: write-mirror output. 128 to 129 entries, new TouchActions 13689/2919204604. Playtester Test 1 matched 129/129 by bytes and djb2.
- AnimationData: Version plus only Crouch_Idle (3908), Crouch_Walk (3958) and Sneak (11610); I mapped every hunk to its clip. Covered by crouch-clips.md (check_pack 0 problems, Aiden's strip gate), by playtester Test 1 (391814/1710091370, Version 1a6839b341ed) and by the computer-player's C60 315/315 and pose read. No luau review looked at the pose against bodyIn or collision; I did (finding 1).
- Config: Input.Touch and Input.Bridge, Stance CrouchCameraDrop/Seconds and RootMaxDegCrouch went to the correctness and bridge lenses. The Stance.Phone swap went to placement, touchux and correctness. Training.Panel PhoneButtonGap/MeterGap went to fix1 and r2. StrideStuds.Crouch came after review and is checked in item 6.
- MetaConfig: comment only, covered by placement and correctness.
- Theme: Touch, Bridge.Ghost and the Phone.MatchHud rows were covered by placement, touchux and bridge. Phone.TrainingHud was covered by placement and r2. Line 1235 is the Game Master's comment.
- ClientMain, AnimationPlayer, Interact, Stance, TouchActions and UIKit: correctness, bridge and touchux lenses. Their hashes equal the reviewed ones: Interact 34176/3350362004, TouchActions 13689/2919204604, Stance 17986/2189762588, AnimationPlayer 51660/247114639, UIKit 88782/3233901202, ClientMain 6167/430563413.
- TrainingPanel: fix1 and r2. Line 550 is a Game Master comment.
- MatchHud:481 and CutsceneProbe:1187: Game Master comments.
- Post-review edits proven: I diffed the reviewed working copies (scratchpad fix1/work Config 77400/505794604, Theme 49165/1498315963 and TrainingPanel 22630/2698514042, all equal to r2's hashes; placement/work MetaConfig 97411/4264821644) and 209a6c3b (MatchHud, CutsceneProbe) against ecd29008. The only differences are StrideStuds.Crouch 2.33 to 1.87 and the four comment lines (Theme:1235, TrainingPanel:550, MatchHud:481, CutsceneProbe:1187). No hunk is unreviewed.

2. LIVE GATING.
- Every test hook is gated: UIKit._SetTouch and _SetPhone assert IsStudio and are called only from the Run handlers. WatchTouchForced calls back with forcedTouch, which is false on live, and TouchActions ANDs it with IsStudio.
- The TouchActions Run (421) and PhoneLayout Run (308) are created only under IsStudio. Interact._SetBridge, _OldClickPath, _OldSilentEnd, _TestAction and _TestFocusLost are all AND-ed with IsStudio. CutsceneProbe, TrainingProbe and AudioProbe are required only under Config.IsStudio, IS_STUDIO or Config.IsStudio.
- Require time: Interact now requires Stance, CharacterRig and Grid at module scope. Stance's module scope is pure (no instances, no yields), and the graph has no cycle (Stance needs CharacterRig, Config, Net and UIKit; UIKit needs IconRects, Theme and UI). Interact builds the ghost Part, SelectionBox and params but parents them only in Init.
- Every new WaitForChild targets something shipped (Controllers.TouchActions, Controllers.Stance, Shared.CharacterRig, Grid, Theme). The MatchHud waits use BindWaitSeconds = 10 (MetaConfig:1024). Debug's Stance require is reachable only through Run.

3. DESKTOP PARITY.
- touchAim is set only by TouchActions.apply, which shows nothing without TouchEnabled, so aimRay and touchAiming are as on v460. primaryDown, primaryUp, secondaryDown(false) and secondaryUp are the old bodies statement for statement, and pressFree is unchanged for the mouse.
- placeBlock(key, hoverNormal, hoverBlock) sends what v460 sent. Standing, placeKey, placeNormal and placeOn are key, hoverNormal and hoverBlock, and the resend early return needs bridge ~= nil.
- onPrimary, onSecondary, holdsBow, stepDraw and releaseDraw are unchanged. Hotbar.Changed's new listener is a no-op with no rows.
- New desktop behaviour, all crouched only and all intended: the bridge assist, the hold-back (equal to the server's 'occupied' outside a 0.06-stud band), the CameraOffset drop, no lean, and RootMaxDegCrouch 30 over the crouch base (including uncrouched IsBridging, by design).

4. PHONES AND TABLETS.
- shouldShow needs touch, Mode (set only by MatchService:721 and cleared at 812, which is also MatchHud's inMatch), no modal (applyModal calls SetEnabled(false) before SetModal), CutsceneHidden not set, and TouchControlsEnabled (written only by ChestCutscene and MetaUI). Each has a change hook.
- The buttons are Active TextButtons, each tracking its own InputObject. The holder frame is full-size with Active false, so the thumbstick and buttons underneath still get input.
- UIKit.BindTree's bindSaved binds nothing on them (no ATTR_PRESS). Icon3D.Mount returns early when the key is unchanged, so repaints on Hotbar.Changed cost nothing.
- Phone and tablet rects and gaps of 12 px or more against the modelled engine jump, Sprint and Crouch: verified by placement, touchux and the mobile check. My inset reasoning (MatchHud on CoreUISafeInsets) says a differently inset engine gui only spreads them further apart.
- Item kinds in Items.luau (Block, Food, Gun, Knife, Sword, Tool) are all covered by Input.Touch.

5. SERVER.
- No file under ServerScriptService or ServerStorage is in the diff (git diff --stat is empty). StatsService.luau, Foreman's dataSchemaFile, has blob 7d16ee39fb45088d96891dcac904ceddfedf972b at both edf52257 and ecd29008. Net.luau and Items.luau are not in the diff, and the playtester saw 40/40 remotes.
- The shared modules the server requires gain only inert rows: Config's new tables and one assignment in the existing `do` block, and Theme's new tables. AnimationData is required server-side only by the Studio-only MetaHarness. No new server per-frame work.

6. STRIDESTUDS.CROUCH = 1.87.
- Crouch_Walk Length = 0.5333 (AnimationData:3959) and RefSpeed = 7 (Config:2374) give 0.5333 x 7 / 2 = 1.867, which matches crouch-clips.md's 3.73 studs per cycle.
- The clip plays at strideRate = speed / RefSpeed, so a plant falls every 1.867 studs at any speed. The in-play rate was 1.029 at WalkSpeed 7.2.
- Readers: AudioCharacters:290-293 picks strides.Crouch when the Stance attribute is Crouch, and AudioProbe:551 divides the distance by the same row. StepScale.Crouch is volume only. No other file hard-codes 2.33, 0.6667 or 4.67.

## NOT CHECKED

- Anything in Studio or at runtime: no MCP call and no play session, by instruction.
- Any real phone or tablet. The engine's TouchGui and ContextActionGui insets and slot rects are modelled, not measured.
- Whether a full-size non-Active Frame lets taps through to the hotbar slots and the Lobby button beneath it on a device. I am confident from Roblox's Active rules, but nobody has tested it.
- The new crouch's look in Roblox, and the C161 and C162 re-runs on this AnimationData (finding 1).
- Training third person on touch (finding 2).
- Firing order of the two WindowFocusReleased handlers (finding 5).
- Tablet sizes in touchux's 559-577 pt band, portrait orientation (PH-5), the chat-window overlap of the top-left InfoPanel and Lobby, and phones narrower than 780x302.
- I did not re-derive the AnimationData keys from clips.json or re-run check_pack. I trusted crouch-clips.md for those, plus my spot check that the RootJoint translation is consistent with 'neck over the feet, hips back' under CharacterRig's axis-aligned C0/C1.
- I did not re-audit server handler bodies (VoxelService and the others are byte-identical to v460).
- I did not run mirror-gate myself, because it writes last-gate.json. I read the Game Master's result instead.
- I did not read ui/99-mobile-check.luau, which is a repo tool and not part of the place.
