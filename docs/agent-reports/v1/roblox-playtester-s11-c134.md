=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, session 1 (code checks; Studio BEHIND other windows)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704; id unchanged, no Team Create drop, title never "Error")
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s11-c134.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md
Task: C134 12 marks, C130, C104, C50, C51 (frame-insensitive code checks only)
Foreman gate: PASS (152 scripts, mirror 007b4972)
Change scope: CODE (verification only; no edit, no save, no publish)

SESSION CONDITIONS
- Before play: foreground = Opera (YouTube tab), deadlock process count 0, Edit RenderStepped 15.7/s. 152 scripts, digest 1169162929, KitArt.Fx 34, DevPlayLock nil. Claimed "s11-c134 1794800266".
- Client RenderStepped through the whole session 13.4-15.1/s (Opera in front). No OS input, no window touched, no display wake. Game input only through the Studio MCP (user_mouse_input on two PlayerGui buttons for C130; it worked with Studio behind).
- No MCP timeout, no re-list needed.
- End: play stopped (Edit only), DevPlayLock nil, 152 / 1169162929, 0 CosFx_* under Workspace, camera and Terrain, no Workspace.FxProbeRigs, no AgentHelpers, KitArt.Fx 34, no harness match (t134End, t130End restored).

How I mapped Test 1-8: T1 preconditions and end state (digest, lock, strays); T2 the 17 changed scripts exercised live by C134/C130 with no script error; T3 KillFx_Play/WinFx_Play sends and receives (C134 KillRange, KillClient, WinFx; t134Kill sent 1 index 6, t134Win sent 1 index 5) and Locker_Equip untouched (C134Room fires 0); T4 room floor point, clone and camera restore (C134Room closed block), hub/match scenes; T5 room UI in C134Room and the old Locker by real clicks (LockerButton, CapeTab, TitleBar.CloseButton); T6 Theme.Fx.Cos, rows, ItemFx and tag/attribute wiring (C134 Rows, C130 Rows/Templates); T7 emitter caps live (C134 Caps/Kill/Room samples) - memory (Test 7 scenes) NOT run; T8 boot console and clean end.

MANIFEST: 17 changed scripts (5 new), 2 new remotes (KillFx_Play, WinFx_Play), 34 Fx templates, 12 C134 marks, 8 C130 marks, C104, C50, C51; caps Hub 120 / Match 80 / Room 120

Test 1. Game Structure:        PASS
   152 scripts, digest 1169162929 (matches the apply), KitArt.Fx 34, Assets.Fx.Cos 34 children, Remotes.KillFx_Play and WinFx_Play present, ProfileLoaded true, harnesses (HarnessCall, WardrobeProbe, FxProbe, CutsceneProbe, AudioProbe) answered.
Test 2. Scripts Substance:     PASS
   CosFx, CosFxService, CosmeticFx, FxProbe, FxHarness, Wear, KitArt, WardrobeStage, WardrobeProbe, Theme and MetaConfig ran in C134 and C130 with no script error in the console.
Test 3. RemoteEvents:          PASS
   C134 KillRange/KillRate/KillWho/KillClient/WinFx all pass with controls. Real t134Kill: sent 1, wantIndex 6. Real t134Win: sent 1, wantIndex 5, client received 1, played 1, onYou true. Malformed payloads: 5 dropped, 0 played. C134Room fires 0.
Test 4. World/Spatial/Path:    PASS
   C134Room: every KillFx card gave one CosFx_Kill_ set at the floor point (6 of 6 faults 0, replayed true); closed in 0.475 s, onTerrain 0, underCamera 0, clone gone, resumed. KillClient world positions placed 8, worst 0. CameraType Custom after each close.
Test 5. UI Structure:          PASS
   Old Locker (RoomOff): LockerButton, CapeTab (13 cards), TitleBar.CloseButton real clicks worked. Room UI exercised by C134Room's own driver (not by real clicks; see "Transports").
Test 6. Tags/Config Wiring:    PASS
   check C134: "FxMarks 12 of 12; controls=12/12 failed as expected; Rows=pass | Caps=pass | Trail=pass | KillRange=pass | KillRate=pass | KillWho=pass | KillClient=pass | Aura=pass | WinFx=pass | Items=pass | Room=pass | SwitchOff=pass". C130 8/8, C104, C50, C51 pass.
Test 7. Performance/Content:   FAIL
   Emitter caps held live (Hub most 107.55/120, low 38.84/60; Match fight 67.72/80; win 21/80; Room 89.07 and 62.2/120). Memory scenes 1 and 2 NOT run (left). FAIL because of #1: FlipbookIncompatible is non-empty on all 60 flipbook emitters.
Test 8. Server Boots Clean:    PASS
   Console after boot: "Server ready with 6 modes"; no [CosmeticFx], [CosFxService], [KitArt] line. Only known or expected lines: Assistant plugin version warning, ContentId lines (see #1/#2), "[KitAssets] no Wearables template Head_Beanie" x2 (C130 control), "a planned error" and "Chest_Wood is missing, using the 2D reveal" (C51 controls). Play stopped, Edit confirmed.

## C134 (fps = client RenderStepped during each reading)
Order: t134Begin {ok, granted 34, wear Trail_Void + Head_PrismHalo} | wear KillFx_Star, Aura_Void, WinFx_Starfall (transport, below) | C134Room (14.9 fps) | C134Caps (15.1) | C134Trail (0, no yield) | C134Aura hub (0) | C134Items hub (13.9) | t134Match {ok, BedWars, placed} | C134Aura match (0) + C134Items match (15.1) | t134Kill {sent 1, wantIndex 6} | C134Kill (15.0) | t134Win {sent 1, wantIndex 5} | C134Win (0) | back in the hub (Mode nil after 8 s) | C134Aura back (0) + C134Off (0) | check C134 | t134End {ok, restored true, differences []}.
Every client string was forwarded as clientEvidence and accepted.
- The marks are Heartbeat-based and all passed at 13-15 fps, so no mark failed for frame rate; nothing to attribute. Controls all failed as designed.
- Item tiers: hub @5 Full, @20/@30/@35/@40 Quiet, @45/@50/@70 Off, clears 0, orbit moves 4; match own Quiet, rest Off.
- C134Win's own control is the constant `failed = true` (re-check item 4): confirmed in the evidence ("why": "the server's WinFxToAll (FxHarness)"); mark 9 is gated by the server's WinFxToAll control and C134Kill's NoWinPause control (both failed as expected, controls 12/12), not by it. No code change needed.
- Evidence string for the Server's mark: "FxMarks 12 of 12; controls=12/12 failed as expected; Rows=pass | Caps=pass | Trail=pass | KillRange=pass | KillRate=pass | KillWho=pass | KillClient=pass | Aura=pass | WinFx=pass | Items=pass | Room=pass | SwitchOff=pass", pass true.

## Reruns (frame-insensitive)
- C130 8/8: "KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass" (13.6 fps in C130Client). t130Begin, RoomOff, metaGrant wear Head_Beanie/Cape_Red, real clicks LockerButton and CapeTab (13 cards), C130Client, ArrowArm, t130Arrow, ArrowRead (seen true), Worn, then t130End {restored Cape_Phoenix, Outfit "", Head_Crown; probesLeft 0}, TitleBar.CloseButton click, RoomOn, task.delay Custom, Server wait 7 s, CameraType Custom. Note: my first C130Client forward dropped "Head_PumpkinHat" from the boot names by a hand-copy slip; I re-sent the corrected full string before running any check, so the result is from the correct evidence.
- C104: C104Start, 28 s, C104Client: done true, 24 engine rows loaded (0.26-1.31 s), fails [], licensed 86, rows 110. Server: {"ok":true,"evidence":"C104Client clean","pass":true}.
- C51: client evidence forwarded verbatim; server {"evidence":"exits=8 fallback2D=true failed=[]","pass":true}.
- C50: client 13.x fps (no yield). The 6809-character evidence was NOT hand-copied: the client verified all 52 hash lists identical (same ref list "9374f129,...,fa5c21bf", 26 keys x Wood/Gem, same key sets), and the Server rebuilt the same JSON from that list and the 10 times. Server: {"evidence":"samples=520 times=10 failed=[] first difference: nil","pass":true}. (Earlier sessions read samples=460: the 26 keys now include KillFx and WinFx.) Flagged as a rebuilt string, not a verbatim copy.

STATS:
- Parts: not counted this run (no world change)
- Scripts: 152 (17 changed this slice; 5 new ModuleScripts)
- Remotes: 2 new found / 2 expected (both server to client, no handler)
- Zones: n/a (no world change)
- Tags: n/a
- Sounds: not counted   Emitters: caps held live: Hub 107.55/120, Match 67.72/80, Room 89.07/120   Bad asset ids: see #1
- Console at boot: 0 game errors, 0 game warnings (plugin and ContentId lines listed above)
- Studio calls used: about 55

Transports (reported because they stand in for the walkthrough's real clicks): the KillFx/Aura/WinFx equips use `metaGrant wear` instead of MainButton clicks (so Cos_* were set by the harness, not by the room UI); C134Room opens and drives the room itself through its own openRoom/act helpers, so walkthrough steps 4-6 and 8's real clicks (EffectsTab, chips, cards, MainButton, CloseButton) were not done. That is for the Studio-in-front session.

ISSUES FOUND: 2

#1 [HIGH]: ParticleEmitter.FlipbookIncompatible is non-empty on every flipbook emitter (60 of 60 in Assets.Fx.Cos, 2 of 2 live)
Location: ReplicatedStorage.Assets.Fx.Cos.* (Client read); e.g. Fx_KillFx_Poof's Fx_Puff (Grid4x4, rbxassetid://121488225965628) and Fx_Mythic_PrismHalo's Fx_Shard (Grid2x2, rbxassetid://111222922696886)
Expected: empty or false for both (re-check item 3).   Actual: "Particle texture must be 1024 by 1024 to use flipbooks." on all 60, read at 8 s and again 20+ s after start, and on live emitters during play.
Impact: if real, flipbook frames draw wrong (a whole sheet on one particle) on every Slice 11 effect. Not proven either way: the 15 Slice 11 texture ids that were requested also logged "No asset content representation found" (see #2), so the engine may not have the image data to measure; the books are 512 px by the Card/BookPixels row, which would also give this message. C134 marks do not read this property, so they pass regardless.
Fix: experience-designer — in the Studio-in-front session read the same property after the textures draw (F capture 3, one-shot books end with the particle); if it persists, either re-upload the books at 1024 x 1024 (a frozen-tier change and an Aiden ask, R1 memory cost) or drop to FlipbookLayout None with a single frame.

#2 [MEDIUM]: 15 Slice 11 texture ids log "No asset content representation found" in Studio
Location: Output; ids 109111180943749 (Trail_Void), 134543955554389, 111222922696886, 87270754349080, 115468160943521, 102497932966769, 93796062338912, 99375055300562, 86422139809818, 117429025047407, 103305645345552, 84023544201279, 92027388328219, 107737959989300, 75262530397669 (all in content/assets.json and world/43f). 85397430223604 (a Wear id) is the old issue #5 line.
Expected: no load failure.   Actual: logged once to three times each after the first use. The same message appeared for one Wear id in earlier sessions and cleared later (known as feel-fix2 issue #5), so it may be the Studio asset service rather than the uploads.
Impact: the textures might not draw (trails and effects blank or white).
Fix: experience-designer — F captures (trail and effect bodies visible at the Studio-in-front session); if blank, re-check the uploads' moderation state in Creator Hub (an Aiden step) before any code change.

LEFT FOR THE STUDIO-IN-FRONT SESSION
- C133 13/13, C152 10/10, C153 7/7 (Rows needs 40 fps or more).
- Test 7 scenes 1 and 2 (memory, <= 150 MB; re-measure the baseline first).
- Every F capture and screen_capture; WinFx framing (re-check item 1) and WidePhone crop (item 2) pictures; C133 Frames for the Aura chip on every phone fixture (the WidePhone fix is unconfirmed).
- The walkthrough's real room clicks (steps 4-6, 8) and a real MainButton equip.
- Re-read FlipbookIncompatible with the textures drawn (#1) and look at the ContentId lines (#2).
- Script Analysis on the 17 scripts (a Studio UI panel the MCP cannot read).
- The "closed" reading of C134Room includes `liveAtClose: true` (control side): fine, listed only for the record.

WAITING ON AIDEN:
- None new. Still open (unchanged): the Slice 11 session in front (studio_ui), the F review page (studio_ui), ask 53 widened (live_publish), Slice 12's pool table (pricing). #1 may become a re-upload ask (spending/pricing check with Aiden) if the flipbook message is real.

VERDICT: NEEDS FIXES
