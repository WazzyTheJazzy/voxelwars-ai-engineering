<!-- Filed by the Game Master, 2026-11-10, from workflow wf_1d18de5b-d0b (bridge assist body check against the new crouch pose, TouchCancel, C56 pin). The agent could not write report files; the text below is its returned result, verbatim. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 1 "Controls", fix round for the animdata lens (bodyIn), plus L1 and the C56 pin
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). I re-listed it at the start and after each play stop. It never changed.
Report path: none. My harness forbids report files, so this message is the report.
Architecture: C:/Users/aiden/.claude/plans/published-i-am-testing-rippling-moon.md (Release 1)
Mode: B targeted fixes
Task: A confirm the bodyIn pose mismatch, B fix bodyIn to the rest pose, C L1 TouchCancel, D C56 pin. All of it proved in frame-free play.

The display slept the whole run: RenderStepped was 0 per second in both play sessions and the viewport was 1x1. There was no real input and no screen capture.

Before any write, the Studio hashes of all 4 touched scripts (plus VoxelService and CharacterRig) equalled the mirror at ecd29008.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Controllers.Interact (ModuleScript, 993 -> 1176 lines; 34176/3350362004 -> 41495/4195746017) [surgical, 13 multi_edit hunks, proved byte-exact]
  - bodyIn now tests his rest pose, which is what the server sees.
    - restBoxesOf walks the joints out from HumanoidRootPart. A Motor6D places Part1 at Part0 * C0 * C1:Inverse(), with Transform taken as identity.
    - A Weld, WeldConstraint or accessory weld keeps its current offset. A part not jointed to the root keeps its live CFrame.
    - Parts count if CanQuery is true and the name is not HeldItem or Hitbox, the same filter VoxelService uses.
    - The rest pose is built once per frame and cached; update() clears the cache.
  - meetsCube tests each part box against the cell box with an exact 15-axis separating-axis test (see the deviation note below).
  - The old drawn-body query is kept as drawnBodyIn, behind a Studio-only control _OldBodyIn(on); bodyParams stays because the control uses it.
  - Name, signature, return meaning and callers of bodyIn are unchanged. The box is still B * Config.Input.Bridge.OccupancyScale.
  - New Interact.TouchCancel() (L1): it clears both thumbs and lmb/rmb, then calls endDraw().
  - New Studio-only hooks, gated like _SetBridge: _TestBodyIn(cell) and _TestStep() (runs one update, because no frames are drawn).
  - DebugBridge gains oldBodyIn. Header comments are updated.
- StarterPlayer.StarterPlayerScripts.Controllers.TouchActions (ModuleScript, 430 -> 454 lines; 13689/2919204604 -> 14938/3337673937) [surgical, 4 hunks]
  - releaseAll calls interactApi.TouchCancel() before it releases the rows (L1, the reviewer's code). It runs on hide and on WindowFocusReleased.
  - The Studio-only Run gains commands "OldBodyIn", "BodyIn", "Step" and "Crouch" (live Stance._TestCrouch). The header documents them.
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4178 -> 4178 lines; 133124/3041970111 -> 133153/4195104300) [surgical, 1 line]
  - Now reads: `local C56_DATA_VERSION = "1a6839b341ed" -- the keeper's grip (MetaConfig) is keyed to Keeper_Hammer, unchanged since 2ef813e2e35a`
  - I checked that Keeper_Hammer is byte-identical between edf52257 and ecd29008 (6107 chars).
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2817 -> 2818 lines; 97411/4264821644 -> 97463/3453229585) [surgical, comment only]
  - The ~305 comment now names 1a6839b341ed and adds "that clip is unchanged since 2ef813e2e35a".

REMOTES:
- None new, and no handler changed. The fixed path fires the existing Block_Action, Combat_BowDraw and Combat_Shoot exactly as before.

INTERFACE CONTRACT: N/A

INSTANCES CREATED:
- None persistent.
- In play only, all gone at stop: a client test part BodyInSemanticsProbe (destroyed in the same chunk), _G sampler tables on both sides (cleared), and 2 temporary server OnServerEvent listeners (disconnected).

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- A [MEDIUM] CONFIRMED.
  - Server sees the rest pose. In session 1 (standing Walk, 240 server frames), the server's Right Leg offset from rest was 0.0000 studs and 0.00 degrees, with Motor6D.Transform 0. The client's leg was up to 0.943 studs and 38.4 degrees off rest.
  - Crouch, 4 backward approaches to the island's +X edge, void cell (7,33,470):
    - Client: 272 frames (Crouch_Walk 145, Crouch_Idle 127). The old drawn query hit on 36 frames, legs only.
    - In the last stud before the edge (root x 20.0-21.0) it hit on 29 of 29 walk frames. From x 18.5 to 20.0 it hit on 0 of 51.
    - Server, same window: 369 frames, 119 of them with root x at 19.9 or more. 0 hits. Leg offset from rest 0.0000 studs and 0.00 degrees; the client's leg was up to 1.344 studs and 26.5 degrees off rest.
- B [MEDIUM] Interact — bodyIn now tests the rest pose with the engine's own box test.
  - VERIFIED, PROVE 1: the fixed bodyIn returned false on 272 of 272 sampled frames, including all 36 drawn hits. The server was clear on every one of those frames.
  - VERIFIED, frame-free C161 analogue (real update via Step, real Block_Action placements, emulated 78-degree first-person camera, emulated edge guard 0.1 studs short of the edge):
    - Fixed (row 469): the assist fired on the first band frame for all 4 blocks, at x-edge -0.32 to -0.35. The ghost showed on every band frame. He was held 1 frame on 2 blocks and 0 on the others. Server: 4 of 4 Place ok.
    - Control _OldBodyIn on (row 471): for 2 of the 4 blocks the drawn legs filled the cell through the whole band. There was no ghost until he stopped, and he was held 5 and 6 frames. One block fired late (held 2), and one fired at band entry on a clear walk phase. Server: 4 of 4 ok.
    - In the 3.5 s runs, fixed placed 6 blocks and old placed 7. Held frames were 6 fixed (plus one 0.5 s resend after a single "los" refusal on the first block) against 11 old.
  - VERIFIED, PROVE 2 (4 poses x 48 cells: crouched and standing, square-on and turned 30 degrees):
    - The fixed bodyIn equalled the server's query on 192 of 192 cells. The drawn control equalled it on 183 of 192: 9 cells where the client says body and the server says clear. 4 of those are the cells behind him at leg and torso height, (7,34/35,470/471).
    - His feet cell (5,34,470) and body cell (5,35,470) read true both crouched and standing, and the server agrees.
- C [LOW] L1, TouchActions.releaseAll calls Interact.TouchCancel first.
  - VERIFIED, PROVE 5: touch forced, the bow given in a harness Bed Wars match, Action held.
    - Hide case: the server confirmed the draw after 0.05 s, and I held it 0.52 s past the yes (MinDrawSeconds 0.15). Then I set CutsceneHidden. The server received Combat_BowDraw true, then false, and no Combat_Shoot. Afterwards: shown false, drawing false, primary false, server BowDrawing nil.
    - Normal release (Run Press Action false, which is the exact per-row body the old releaseAll ran): Combat_BowDraw true, then Combat_Shoot, and the harness logged "Shoot release". So the old order shoots and the new one cancels.
    - Desktop is unchanged: TouchCancel does nothing unless a touch flag is set.
- D [LOW] MetaHarness pin and MetaConfig comment.
  - VERIFIED: C56 PASS, "clips=40 data=1a6839b341ed hits=4 smallestGap=0.484 failed=[]".

Deviation from the task text: GetPartBoundsInBox does not test world axis-aligned boxes.
- I probed a turned 0.75x2.25x0.75 part (38 degrees pitch, 45 degrees yaw) with 63000 boxes. The exact 15-axis oriented-box test agreed on 63000 of 63000. A world AABB test disagreed on 3188, all false hits. A 6-axis face-only test disagreed on 1578.
- A Ball part counts by its box, not its sphere.
- So bodyIn matches what the engine actually does, which is what "the server will answer" requires.

VERIFICATION:
- [x] Every script read back after writing: Studio bytes and djb2 equal the linted local copies; --!strict is on line 1 and the last line is the module return. All 129 scripts checked: 125 equal .mirror-manifest.json, and the 4 changed ones equal the copies above.
- [x] Remote cross-reference: no remote or handler change (R1 unaffected).
- [x] Purchase-finished handlers untouched (R2). ProcessReceipt assignments in place: 1 (ReceiptService, untouched).
- [x] No server handler touched (E5, R3).
- [x] No DataStore code (E4). SCHEMA_VERSION N/A.
- [x] No new tunables. PARALLEL_CROSS (1e-6) is a numeric tolerance in the style of the existing inline 1e-3. No loadstring (E3) and no permission flags (E2).
- [x] Selene 0.29.0 (vendored, game selene.toml, std roblox): 0 errors, 0 warnings, 0 parse errors on all 4 files. StyLua 2.5.2 --check with the game stylua.toml: clean.
- [x] PROVE 3, standing path: Use held 1 s at the edge, 61 stepped frames.
  - Bridge target nil on 61 of 61 frames, ghost 0. The assisted-send counter stayed 22 -> 22 and held-back stayed 514 -> 514.
  - Requests named the hovered top face. Row 469: 7 of 7 refused "occupied", as in C161's standing control.
  - In the row 470 run the first send came back "ok" just after a teleport (stray Wool at 6,34,470), then 6 "occupied". The standing code path is unchanged in the diff; its only new statement is `restBoxes = nil`.
- [x] PROVE 4: C60 new 315 of 315, 0 fails, worstMove 0, worstLean 0.028 degrees, live 0.0055. The old-compose control fails 270 of 315.
- [x] Instances proved: TouchActions.Run is not present in Edit, no workspace attributes remain, and the probe part is gone.
- [x] get_console_output clean: the 3 boot lines only, in Edit and in both play sessions.
- [x] Play safety: no game in front at either start (the windowless idle RobloxPlayerBeta 42168 is a leftover). DevPlayLock "bodyin-scripter 1794357314" was set, then cleared to nil. Harness reset gave activeBots 0. Play stopped and get_studio_state shows Edit only. Nothing saved or published, no purchases.
- [ ] Luau type analysis of the --!strict code was not run.
  No luau-analyze on this machine, and Studio's Script Analysis can't be read through the MCP. The new code relies on an `IsA("JointInstance") or IsA("WeldConstraint")` union refinement.
- [ ] Mirror and mirror-gate not refreshed.
  They are the Game Master's job. Studio is now ahead of the mirror for these 4 scripts.

ISSUES:
#1 [LOW]: Crouched places on the top of the block he just stepped off are sent (this behaviour already existed; old and new code do the same)
Location: StarterPlayer.StarterPlayerScripts.Controllers.Interact, bridgeAim ownTop (Config.Input.Bridge.StandSlack 0.5) and update()'s crouched elseif
Expected: no place whose cell he is leaving. Actual: in the emulated camera (eye 0.9 studs above the root, 78 degrees down, aim crossing the top 0.88 studs ahead) every block produced one "Place <support> occupied" after its assisted ok, in both modes. That is 14 refused and 1 accepted (the first block of row 468, leaving Wool at 5,34,468).
Impact: a possible stray block at his shins. C161 with real input saw none (19 of 19 ok), so it may only happen with my emulated camera.
Fix: Game Master — count these in B8 with real input. luau-scripter — only if B8 shows them, extend the hold-back to the block just left.
#2 [LOW]: Real-input bridging still pending
Location: B8 (C161 on AnimationData 1a6839b341ed)
Expected: smooth bridging with the real edge guard and camera. Actual: only proven frame-free with an emulated guard and camera; RenderStepped was 0 throughout.
Impact: none known.
Fix: Game Master / computer-player — when frames run, crouch-walk back, look down about 78 degrees, hold Use: Place ok on every block with no stop, with _OldBodyIn on as the control.

WAITING ON AIDEN:
- None

TOTAL: 4 scripts modified, 8626 lines across the 4, +208 net lines
Linted copies and edit pairs: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\bodyin\ (work\, orig\, edits.*.json)
READY FOR REVIEW
