<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed to its findings and evidence; readings verbatim in substance. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", slice 2a, frames session part 2 (Build Order step 9 plus the regression set)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Mode: frames and regression session (no script edits)

RESULT: items 1-5 done in one play session of about 8.3 minutes (start about 1794485755, stop about 1794486250); item 6 not run. The display stayed awake throughout (RenderStepped 31-32/s, viewport 1651x1153 at every step); PC idle rose 211 to 669 s. DevPlayLock "2a-frames2 1794485749" claimed and cleared. Session-only ReplicatedStorage.TestCall (clientEvidence forwarder) and PlayerGui.VW_GlyphSheet created and destroyed. No scripts created or modified; Theme 71056/1025973360, Wardrobe 55787/2332456655, WardrobeStage 40563/1746817149, WardrobeProbe 49096/2891624987 unchanged; 143 scripts.

FRAMES READINGS

1. C133 Light re-measure (capseq.ps1 PrintWindow every 0.25 s to 12 s, then 1 s to 36 s; cut = probe return - 0.3 s; meanrgb.ps1).
- Real run, cut 1794485788.848, clone projected box 446,416 231x401. Room state at open: shell CastShadow 0/30, CutsceneHidden true, PlayerList hidden, 6 stage lights Enabled at Brightness 0.00.
  - Clone box, the contract's metric: t+0.53 s 108.69/93.52/93.16 vs t+19.59 s 91.61/84.74/88.38, delta -17.08/-8.78/-4.78: fails as written.
  - Cause: the clone's idle gesture, not light. The box mean is flat at about 106 to 8.3 s, swings 8.3-9.4 s, returns to about 106 from 10.4 to 18.5 s, drops at 19.6 s. Frames 8.57 and 19.59 show the clone raising an arm with the room unchanged (light2-pose-strip.png).
  - Pose-matched box (t+0.53 vs t+18.55, both neutral): -3.31/-3.30/-1.43, within 4.
  - Static regions t+0.53 to t+20.60: wall -0.06/-0.48/-0.46; curtain -1.82/-3.33/-0.95; floor -2.66/-2.62/-0.74; turntable -0.79/-1.34/-0.61. After the pull-in (t+2.65 to t+20.6) every region is within 0.35 per channel.
  - Clone legs (pose-stable, 530,680 90x100): t+0.53 to t+19.59 -3.08/-2.35/-0.49; t+2.65 to t+20.6 -0.06/-0.13/-0.70.
  - The part-1 step (curtain R 179.7 to 207.6 at 8-10 s) is gone; no region steps from 0.5 to 21 s.
- Control, WorldLightOn through the probe, cut 1794485918.312, same box. Room state: shell CastShadow 30/30, CutsceneHidden not set, Lighting in the town state (ClockTime 13.50, Brightness 2.20). Clone box -58.34/-56.71/-60.11; legs -16.40/-25.54/-87.45; wall 228.2 to 156.7, curtain R 173.8 to 109.7, floor R 150.3 to 34.2; shadows land between t+4.9 and t+10.4 s. The control moves far more than 4.
- WorldLightOff, next open: shell 0/30, CutsceneHidden true, ClockTime 16.20, Brightness 1.60 (GoldenHour). The break turns off cleanly.

2. Desktop still at open: PASS. The core PlayerList is gone from the header; the wallet pills (38,982 and 2,765) and the red Close × are clear. After Close the PlayerList (People / Kills / Wins) is back top right and GetCoreGuiEnabled reads true (desk-header-pair.png).

3. Glyphs: PASS. A session-only sheet rendered every Copy row with sample words in LuckiestGuy and FredokaOne at 30 px: ChestButton, ChestsButton, ShopButton, IndexButton, OfferButton (›), Remove (×), TrayPill, OwnedLine, OnYouLine, TwoChestLine, SourceKitLine (·). All 22 render as the glyph, no tofu (glyphs-sheet-crop.png, glyphs-zoom.png). "Free · on you" renders in FredokaOne in the real room UI. No row needs the >/X fallback.

4. White and Emerald cards: read true by eye. The Emerald card's "Aa" icon is green (mean over its 61x61 icon square, dark ground included, 26.5/87.8/64.8); the clone's tag reads "Partydude896" in Emerald against the red curtain; white text, eye-whites and the cream mannequin read white (cards-name-crop.png). Cards are 2D GUI, untouched by the room light and WardrobeGrade.

5. Look stills: Full (Skin), Back (Cape), Head (Hats), Trail (Drop Trail, clone on its lap), Fx (Kill Message: feed line "Partydude896 struck Practice Dummy down" with the dummy), Frame (TOP KILLS board). Chips reached by real clicks (user_mouse_input with instance_path); the Shot attribute confirmed each. Contact sheet look-contact.png. Hats and capes are still the 8a stand-ins; Aiden's Cape is "", so Back shows no cape.

6. NOT RUN: C30, C53 shop half, C57, C62, C81, C87, C89, C125, C130's Locker equips. At 7.6 min PC idle was 669 s (part 1's display slept at about 15 min idle); stopped after items 1-5 rather than risk a sleep mid-equip.

END STATE: Equipped restored exactly (Head_Crown, Cape "", Title_Mythic, Trail_Sparks, Frame_Diamond, Kill_Thunder, Name_Emerald, Skin_Default, Hair_CurlyBlack, Eyes_Green); t133End restored true, clones 0; RoomOn, WorldLight off; town camera Custom on the humanoid; PlayerList on; 0 strays; lock cleared; 143 scripts; console no errors (only execute_luau camera-reset notices). PLAY SESSION STOPPED: yes; Edit.

ISSUES
#1 [MEDIUM]: the C133 Light box metric measures the clone's idle pose, not the light (architecture-wardrobe.md C133 Frames, Light row). Static regions and legs within 3.1 (0.7 after the pull-in); pose-matched box within 3.31. Fix: architect / Game Master: accept a pose-stable reading, or define the 20 s frame as the same pose as the 0.5 s frame; or a Studio-only idle hold during the reading (luau-scripter).
#2 [LOW]: execute_luau's CameraType reset changes the room's saved camera when a chunk closes the room (tool artifact, not 2a): the room then saved Scriptable and C133Open's NoCut control read cameraStayedCustom=false on two later opens; every real reading still passed. Fix: after a chunk-driven close set the town camera in a task.delay after the chunk returns (done here), or close by real input.
#3 [LOW]: the item-6 regressions were not run. Fix: Game Master: schedule them with Aiden active at the PC.

WAITING ON AIDEN:
- studio_ui: phone Collapsed and Expanded stills at 844x390 plus the Follow stills (Studio device emulation).

TOTAL: 0 scripts, 0 lines (no edits)
READY FOR REVIEW

Stills in reports/v1/wardrobe-frames/: light2-real-t0.53s.png, light2-real-t18.55s.png, light2-real-t19.59s.png, light2-control-worldlight-t0.40s.png, light2-control-worldlight-t19.55s.png, light2-pose-strip.png, desk-header-pair.png, glyphs-sheet-crop.png, glyphs-zoom.png, cards-name-crop.png, look-contact.png.

---
GAME MASTER VERIFICATION AND DECISIONS (2026-11-12):
- Studio after the session (Edit): RenderStepped 31/s, viewport 1651x1153, DevPlayLock nil, 143 scripts, no TestCall / AgentHelpers / VW_GlyphSheet; Theme, Wardrobe, WardrobeStage, WardrobeProbe and StatsService (40407/1721791440) hashes as above.
- Looked at desk-header-pair.png (PlayerList gone at open, back after Close: confirmed), light2-pose-strip.png (the arm raise at 8.57 and 19.59 s with the curtain, wall, mannequin and podium unchanged: confirmed), glyphs-sheet-crop.png (› × · render in both fonts: confirmed) and look-contact.png (six shots, each with its chip selected and its sample: board, feed line, dummy).
- #1 decision: C133 Frames Light PASSES on the pose-stable readings (static regions within 0.35 after the pull-in, legs within 3.08, pose-matched box within 3.31; control moves 58-60). The contract's intent is a steady light, and the part-1 step is gone. The Light row is read from now on with both frames in the same idle pose, or on pose-stable regions; recorded in decisions.md for the architect's next edit of architecture-wardrobe.md. No code change; the Theme fallback (lights 0) stays.
- #2: noted for every chunk-driven check (the computer-player brief closes the room by real input).
- #3: the regressions stay NOT RUN for 2a; they are listed in state.json R2-2a next_planned for a session while Aiden is active at the PC, and remain due before the Release 2 publish.
- The clone wears no crown in look-head although Aiden's saved Head is Head_Crown: t133Begin sets Equipped Head, Cape, Title and DropTrail to "" for the session, and t133End restores them. Expected, not a defect. (An earlier draft of this note said the harness keeps Head_Crown unowned; computer-player-2a.md shows Crown is owned in this profile, and the harness picks another unowned head.)
