<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-11. Condensed to its findings and evidence; the full text is in this session's transcript. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, slice 2a, frames session part 1 of 3 (Build Order step 9 plus the regression set)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (VoxelWars), re-listed, unchanged
Mode: frames and regression session (no script edits)

RESULT: stopped early. Studio stopped drawing about 5 minutes into play (RenderStepped 0/s; PC idle 965 s, not locked, Studio not minimized): the display slept. One play start, 1794458320 to about 1794458762 (7.4 of 35 min). DevPlayLock `2a-frames 1794458305` claimed and cleared. Equipped restored exactly by t133End (Head_Crown, Cape "", Title_Mythic, Trail_Sparks, Frame_Diamond, Kill_Thunder, Name_Emerald, Skin_Default, Hair_CurlyBlack, Eyes_Green). 0 strays, 143 scripts, no script edits. A session-only ReplicatedStorage.TestCall RemoteFunction (C87 precedent) was created in the play server and destroyed before stop. PLAY SESSION STOPPED: yes; Edit.
Precondition note: a RobloxPlayerBeta process (pid 59856, started 23:27:59) existed with only hidden windows (MainWindowHandle 0, 169 MB); treated as no game window.

C133 FRAMES
- Light — FAIL. PrintWindow sequence (4 fps to 9 s, 1 fps to 32 s) stamped on the cut's clock; mean RGB over the clone's projected box (viewport rect 435,391 254x441).
  | Run | Frame | Mean R, G, B | Δ |
  |---|---|---|---|
  | Real | t+0.61 s | 119.19, 98.02, 91.08 | |
  | Real | t+19.92 s | 131.32, 101.05, 85.66 | +12.13, +3.03, −5.42 (limit ±4) |
  | Control | t+0.60 s | 121.76, 108.94, 114.26 | |
  | Control | t+19.95 s | 88.71, 64.77, 58.39 | −33.05, −44.17, −55.87 |
  The control differs by more, as required, but `_Break("WorldLight")` does not exist in 2a's code; it was emulated (CastShadow on for the 50 Shell and Curtain parts, CutsceneHidden false, restored after). A scene-wide brightness step lands 8-10 s after the cut (Curtain R 179.7 → 207.6, Floor 108.4 → 114.8, clone ~120 → ~131) while ClockTime 16.20, Brightness 1.60, ExposureCompensation 0, Ambient/OutdoorAmbient, Atmosphere, VW_Grade, Bloom, WardrobeGrade and the 6 stage lights stayed constant from t+0.5 to t+15 s. Inference (not proven): the engine's lighting settling at the far stage after the cut, issue #4. White/Emerald card colours not read (display slept).
  Stills: reports/v1/wardrobe-frames/light-real-t0.6s.png, light-real-t8.8s.png, light-real-t19.9s.png, light-control-worldlight-t0.6s.png, light-control-worldlight-t20.0s.png.
- Test 7 — PASS: GraphicsTexture 113.0 MB with the room open, 113.1 MB after C133TryOn visited every chip (limit 150); client total 2342 MB.
- Glyphs — NOT RUN (display slept). Rows using them: `›` Meta.Wardrobe.Copy.ChestButton, ChestsButton, ShopButton, IndexButton, OfferButton; `×` Copy.Remove; `·` Copy.TrayPill, OwnedLine, OnYouLine, TwoChestLine, SourceKitLine. Fonts: Title LuckiestGuy, Body FredokaOne.
- Look stills — NOT RUN (Head and Back captures came back stale after the display slept; moved to scratchpad/frames/stale/). Phone Collapsed/Expanded and the Follow stills at 844x390 and 667x375 need Studio's device emulation (a Studio UI step); PENDING.

REGRESSION SET — NOT RUN (the session stopped). Frame-free-capable: C127, C150 K1 marks, C30, C50, C51, C52, C60, c114Gear/c114Kit. Need frames or real input: C53 shop half, C57, C62, C81, C87, C89, C125, C130's Locker equips. C162 has no harness id: "C162 Crouch" was only planned; its harness part is C60, the rest (CameraOffset -0.6 on LeftShift) is a computer-player step.

ISSUES
#1 [HIGH]: the C133 Frames Light reading fails (+12.13/+3.03/−5.42 from a brightness step 8-10 s after the cut) — architect/Game Master to decide (pre-warm, hold the cover, or the contract's fallback).
#2 [MEDIUM]: `_Break("WorldLight")` (contract, C133 Frames Light control) was never built — luau-scripter, Studio-only break.
#3 [MEDIUM]: on desktop, Roblox's core PlayerList sits over the room header's wallet pills and the red Close × (light-real-t0.6s.png) — architect/experience-designer to choose.
#4 [LOW]: phone and Follow stills cannot be taken through the MCP; they need Studio device emulation.

Capture tools (scratchpad; the repo's capture-studio.ps1 targets the HOLD FAST window): scratchpad/frames/cap.ps1, capseq.ps1, meanrgb.ps1.
READY FOR REVIEW

---
GAME MASTER VERIFICATION AND DECISIONS (2026-11-11):
- Looked at light-real-t0.6s.png and light-real-t19.9s.png: the PlayerList overlap on the header and the Close × is real (People / Partydude896 / Kills 2,765 Wins over the wallet pills and the ×). Studio in Edit, 143 scripts, DevPlayLock nil.
- #1: the contract already named this risk (architecture-wardrobe.md Risk Areas, "world lights reaching the stage 10-20 s late", fallback "set the rows to 0 (one Theme edit)"). Decision: apply the fallback now (Theme.Wardrobe.Lights Key/Rim/Candle 0), then re-measure Light in the next frames session; if the step remains, it goes to roblox-architect for diagnosis.
- #2: luau-scripter builds `_Break("WorldLight")` per the contract.
- #3: decision: the room hides the core PlayerList while open and restores its prior state on every exit (C133 Open/Close readings extended).
- #4: phone and Follow stills move to a Studio device-emulation step (Aiden, studio_ui) or to Aiden's phone check before the Release 2 publish.
