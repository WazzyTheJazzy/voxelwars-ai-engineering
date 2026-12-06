<!-- Filed by the Game Master from luau-scripter's returned report (its harness forbids report files). 2026-11-13. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Slice 10 step D4 (pilot play check), 2026-11-13
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). I re-listed it at the start and the id was unchanged.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-d4.md. My harness forbids writing report files, so this text is the report and nothing was written to that path.
Architecture: reports/v1/roblox-architect-wardrobe-s10.md (Build Order (d) step 4, Checks 546-598, PLAY-TEST WALKTHROUGH 746-797) plus reports/v1/game-master-s10-amendments.md (G1)
Mode: checks and stills only. One play session; no script edits, no world edits, no save, no publish, no commit.
Task: t152Begin, C152 (9/10, Final PENDING), explicit pilot readings (hinge, spin, glow), t152End, stills W-P1..W-P4, end state

RESULT:
- C152 read WearMarks 9 of 10, with controls 9/10 failed as expected and 1 pending. Final is PENDING: 127 problems on 34 stand-ins.
  - Final's control now runs on a real template ("control Head_AcornCap untextured: 1 problems", controlFailed true). On stand-ins it was "no real template yet".
- Every pilot reading agrees with the spec:
  - Starfall and Champion hinge rows: standing ±[0.08, 0.44, 1.00, 1.71, 2.55], walking 16 [0.50, 2.91, 6.60, 11.30, 16.90], sprinting 20.8 [1.51, 8.74, 19.79, 33.91, 50.69].
  - Prism Halo spin: 93.51° in 4.674 s (18 s per turn predicts 93.48°).
  - Starfall Row1-5 glow: spans 0.50; Row5 lags Row1 by 0.964 s (spec 0.96 ± 0.1).
- Orientation (issue #6): no front/back flip on either real cape.
  - The outside pattern (Starfall's stars, Champion's sun) faces away from the body.
  - The rows hang from the collar and lift away from the back.
  - The numbers agree: each row sits behind the torso, its front face points away from the body, and a lift moves it backward.
- 13 stills are saved. t152End restored the profile after each of the 4 begins (differences []), leaving 0 WearProbe instances.
- The end state is proven in Edit (below). No reading disagreed with the spec, so the run did not stop early.

PC CHECK
- 17:15:45 UTC: the foreground was "Claude" (pid 52020). I polled every 20 s; on poll 1, at 17:16:16, RobloxStudioBeta "VoxelWars - Roblox Studio" was in front.
- Own call, right before play, 17:16:46 UTC:
  - Foreground: RobloxStudioBeta pid 10756 "VoxelWars - Roblox Studio".
  - No deadlock, project8 or Bodycam process.
  - RobloxPlayerBeta pid 56080 has MainWindowHandle 0.
  - PC idle 0 s, so someone was using the PC. LogonUI none.
- I sent no OS input, moved no mouse and did not touch the display. The only input was game input through the Studio MCP (user_keyboard_input and character_navigation).

SESSION
- Edit pre-check, 17:15 UTC:
  - get_studio_state Edit; DevPlayLock nil on Workspace and on ServerStorage; no service attributes; VoxelTest held WardrobeUi99 only.
  - Scripts: 146 scripts, 11210 chars, aggregate 3059338621. The b3a recipe over the committed voxelwars src-mirror/.mirror-manifest.json gives 146 / 11210 / 3059338621.
  - Workspace held 2012 BaseParts.
  - Wearables: Cape_Starfall 12 parts, 11 textured MeshParts, 5 KitHinge rows. Cape_Champion 8 parts, 7 textured, 5 rows. Head_PrismHalo 4 parts, 3 textured, with Spin. Head_AcornCap 2 parts, 1 textured. The other 34 are stand-ins.
- Lock "s10-d4 1794590213" was claimed on Workspace at 17:16:53. One play session ran from about 17:17:00 to 17:34:00. The lock was cleared in Edit at 17:34:16.
- At play start the Client read RenderStepped 25/1 s, viewport 1651x877, camera Custom, WalkSpeed 16, Mode nil. At the end it read 25/1 s again.
- A session-only ReplicatedStorage.TestCall (a RemoteFunction that forwards only clientEvidence to HarnessCall) was made in the play server and destroyed before stop.
- No game module was required from execute_luau. Commands went through ServerStorage.VoxelTest.HarnessCall:Invoke, the C152 readings through Controllers.WardrobeProbe.Run, and the explicit readings through direct Motor6D.Transform and Transparency reads.
- Baseline, 17:17:49:
  - metaPing `{"ok":true,"profileLoaded":true,"persistent":true,"schema":3}`.
  - Player: HubGold 38982, Gems 2765, AccountLevel 5, EquippedClass Builder, Mode nil.
  - Cos_: Head_Crown, Cape "", Outfit "", DropTrail Trail_Sparks, Title_Mythic, Frame_Diamond, Kill_Thunder, NameColor "", Skin_Default, Hair_CurlyBlack, Eyes_Green.
  - Pass_VIP, Pass_Gold2x and Pass_Starter true; every Pass_ClassKit_* and Pass_Bundle_Champion false; no Dev* attribute.
  - Assets.Wearables: 38 templates, 204 parts. Real: Cape_Champion, Cape_Starfall, Head_AcornCap, Head_PrismHalo.

A. C152
1. t152Begin (0.6 s): `{"ok":true,"probes":["WearProbe_1 Spin","WearProbe_2 Pulse","WearProbe_3 Cull"],"stills":false,"snapshot":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706},"granted":["Cape_Starfall","Head_PrismHalo","Head_Crown","Head_FlameHalo","Head_Beanie","Cape_Void","Outfit_Knight_SquiresGambeson"],"faults":[],"unowned":true,"staleProbesRemoved":0,"wear":{"Cape":"Cape_Starfall","Outfit":"Outfit_Knight_SquiresGambeson"},"lockedHead":"Head_FlameHalo","class":"Knight"}`
2. Client readings. Each ack was `{"ok":true,"id":"<id>"}` and the camera read Custom after each one.
   - C152Hinge (12.3 s): `{"ok":true,"id":"C152Hinge","control":{"rows":0,"failed":true,"motors":0},"real":{"stop":-5.99999612138349,"run":{"hem":59.99996121383462,"rows":[1.5071411112402569,8.74070503193468,19.792617906233035,33.9084537506825,50.691951456621968]},"idle":{"low":-3.0157164093105499,"high":3.0166883964490638,"far":3.0166883964490638},"weights":[0.025118862718081559,0.14567800318710337,0.32987693574720108,0.5651410012176266,0.8448663301502118],"fails":[],"rows":5,"town":{"cape":"Cape_Starfall","rows":5},"walk":{"hem":19.9999812928433,"rows":[0.5020211451517586,2.913211110855075,6.59718804537005,11.302466091004107,16.896971160437177]}}}`
   - C152Mythic (5.3 s): ok true, fails [].
     - Control: failed true, spin 0, every span 0, ratios 1.
     - Real: spin 60.0051627608577 in 3.003 s, spinSeconds 18.
     - Pulse span 0.2998, ratioLow 0.92003, ratioHigh 1.07992.
     - Trail lag 0.9664042999967932; trailFirst span 0.49976, trailLast span 0.49991.
     - Breath Row2-5_Glow spans 0.49971.
     - lowEnd false; live {"breath":true,"spin":true,"pulse":true,"trail":true}.
   - C152Hair (0.0 s): `{"ok":true,"id":"C152Hair","control":{"failed":true,"hidden":0},"real":{"crownHides":false,"beanieHides":true,"hair":"Hair_CurlyBlack","beanie":0,"crown":2,"bare":2}}`
   - C152Cards (0.2 s): `{"ok":true,"id":"C152Cards","control":{"failed":true,"card":{"mounted":true,"backDot":-0.7561036348342896,"cornersInside":8}},"real":{"back":{"mounted":true,"backDot":0.771304190158844,"cornersInside":8},"tall":{"mounted":true,"backDot":-0.7037510275840759,"cornersInside":8}}}`
   - C152Cull (2.5 s): `{"ok":true,"id":"C152Cull","control":{"failed":true,"values":[0,0,0,0,0,0]},"real":{"cullStuds":90,"far":[1,1,1,1,1,1],"probe":"WearProbe_3","near":[0,0,0,0,0,0],"localRig":[0,0,0,0,0,0]}}`
   - The Studio overrides (_SetCapeIdle, _SetMythicRange, _SetBackOutSlots, _SetPhone) were set only inside the probe readings, and each reading resets them to nil. I set no override of my own.
3. t152Server (14.6 s): `{"ok":true,"server":{"Equip":{"controlFailed":true,"pass":true},"Hinge":{"controlFailed":true,"pass":true},"Schema":{"controlFailed":true,"pass":true},"Leftovers":{"controlFailed":true,"pass":true},"Mythic":{"controlFailed":false,"pass":true},"Context":{"controlFailed":true,"pass":true},"Final":{"controlFailed":true,"pass":false,"pending":true}}}`
4. check C152 (0.0 s): `{"ok":true,"evidence":"WearMarks 9 of 10; controls=9/10 failed as expected; pending 1; Final=PENDING PENDING (stand-ins remain) final: 127 problems, 34 stand-ins: Wearables.Outfit_Medic_FieldMedic: Torso is not a textured MeshPart; ... (+119) | control Head_AcornCap untextured: 1 problems | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass","pass":false,"id":"C152"}`
   - Same Server chunk, 17:18:48: WearMarks 9, Check_C152 false. pass false is expected while Final is PENDING.
5. t152Tally: marks 9 of 10, controls 9, pending 1. The server parts of the mark evidence:
   - Hinge: "server: template rows 5 worst gap 0.014; worn motors 5 chained 5, CapeJoint 1, wiring 0.0000 | control: Sway = false hinges 0"
   - Mythic: "server: HatSpin Head -> Spin; loops Cape_Starfall 5/5, Cape_Void 4/4, Head_FlameHalo 1/1"
   - Leftovers: "templates 38 parts 204, copy equal, leftovers 0 | control flagged 1 (Workspace.C152LeftoverControl.W1_Hat_AcornCap)"
   - Equip: "owned true, unowned refused true (Outfit_Brawler_ScrappersGi), Head id refused true, false clears true | control: after Own accepted true"
   - Schema: "none=\"\" v3, owned=\"Outfit_Knight_SquiresGambeson\" v3, unowned=\"\" v3 | control: a Head id in Outfit loads \"\""
   - Context: "hub true (parts 6, hat true); Knight true gear \"\" hat true respawn true; Brawler none true; Duels none true; hub again true | control: Any worn as the Brawler true (ok, ok, ok)"

B. EXPLICIT PILOT READINGS IN THE C152 SESSION (Client, 4.54 s window, unix 1794590387718 to 1794590392256)
- Wiring as worn. On the town character and on WearProbe_1, both in the real Cape_Starfall (KitDigest 46ece00a8a86e40166c724b54f17f5dbca0b0680, no KitStandIn):
  - CapeRow1@Row1 (Collar->Row1), CapeRow2@Row2 (Row1->Row2), CapeRow3@Row3 (Row2->Row3), CapeRow4@Row4 (Row3->Row4), CapeRow5@Row5 (Row4->Row5), CapeJoint@Handle (Torso->Handle).
  - WearProbe_1 Head_PrismHalo (KitDigest 95e2f48b352fb92aff6d794009e019cefdc94bb8): HatSpin@Spin (Head->Spin).
  - Spin attributes: KitSpinAxis 0,1,0; KitSpinSeconds 18; KitSpinPivot 0,0,0; KitOffset 0,0.75,0; KitMesh W1_Hat_PrismHalo_Spin.
- Hinge, standing (each row's angle from the torso, in degrees, summed down the CapeRow chain):
  - Town Starfall: low [-0.079,-0.443,-0.998,-1.707,-2.55], high [0.079,0.442,0.997,1.706,2.549].
  - WearProbe_1 Starfall: low [-0.079,-0.443,-0.998,-1.708,-2.551], high [0.079,0.442,0.997,1.706,2.549].
  - That is the hub idle sway, hem ±3.0 (IdleDeg 3).
- Mythic spin on the real Prism Halo (WearProbe_1, 29.2 studs from the camera):
  - HatSpin.Transform at 1794590387718: "0, 0, 0, -0.168358088, 0, 0.98572582, 0, 0.999999881, 0, -0.98572582, 0, -0.168358088"
  - At 1794590392256 (4.538 s later): "0, 0, 0, -0.983262897, -0, -0.18219246, 0, 1, -0, 0.18219246, 0, -0.983262897"
  - Yaw 99.69° then -169.5°, which is +90.8° wrapped. Unwrapped frame by frame: 90.03°. 18 s per turn predicts 90.76°.
- Starfall row glow loop (WearProbe_1, 2.4 s, Config.Anim.KitMythic.Loops.Cape_Starfall: Seconds 1.2, DimTransparency 0.5, PhaseStep 0.2):

  | Glow | Transparency low / high | Span | Lowest at | Lag behind Row1 |
  |---|---|---|---|---|
  | Row1_Glow | 0.001 / 0.5 | 0.499 | 1.638 s | 0 |
  | Row2_Glow | 0 / 0.5 | 0.5 | 0.700 s | 0.262 |
  | Row3_Glow | 0 / 0.5 | 0.5 | 0.933 s | 0.495 |
  | Row4_Glow | 0 / 0.5 | 0.5 | 1.168 s | 0.730 |
  | Row5_Glow | 0 / 0.5 | 0.5 | 1.402 s | 0.964 |

  Expected lags: 0.24, 0.48, 0.72, 0.96. The rows pulse in order down the cape.
- t152End (1.1 s): `{"ok":true,"chestHeadLocked":true,"recovered":false,"restored":true,"marks":9,"hub":true,"probes":0,"removed":8,"lockedHead":"Head_FlameHalo","restore":"ok","differences":[]}`. Same chunk: 0 WearProbe, 0 WardrobeClone, every listed player attribute at its baseline.

C. STILLS
Method:
- Camera: Client BindToRenderStep "VW_D4Hold" at Last+10, setting Scriptable and the CFrame every frame.
- Capture: cap.ps1 or capseq.ps1 (PrintWindow, cropped to the 1651x877 viewport).
- Readings: a background Client sampler logged unix ms, speed, Stance, WalkSpeed and the five row angles every 0.1 s.
- Movement: real game input through user_keyboard_input (W, or W+D, then LeftControl, the Stance SprintKey). Positioning used character_navigation.
- Frames: 13 JPG in T-Interactive/games/voxelwars/reports/v1/wardrobe-art/s10-pilot/.

Session 1: t152Begin { stills = true } (0.6 s, 17:20:45).
- Return: `{"ok":true,"probes":[],"stills":true,"snapshot":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706},"granted":[],"faults":[],"unowned":true,"staleProbesRemoved":0,"wear":{"Cape":"Cape_Starfall","Outfit":"Outfit_Knight_SquiresGambeson","Head":"Head_PrismHalo"},"lockedHead":"Head_FlameHalo"}`
- Worn: Cape_Starfall (real), Head_PrismHalo (real), Outfit_Knight_SquiresGambeson (stand-in).

W-P1, Prism Halo (hold on the head, 5.2 studs; LocalTransparencyModifier 0 on Head, Shell, Handle, Spin and Shell_Glow):
- w-p1-prismhalo-frame1.jpg, grabbed at about 1794590529392: HatSpin yaw 54.12°, unwrapped 193.79.
- w-p1-prismhalo-frame2.jpg, grabbed at about 1794590534066: yaw 147.63°, unwrapped 287.30.
- 4.674 s apart, turned 93.51° (18 s per turn predicts 93.48°). The crystal ring is visibly turned between the two frames.

W-P2, Starfall from behind. A straight run north along x = -55 on the plaza (y 202, 160 studs clear), with the camera fixed 8.5 studs behind the root.
- Standing (hub idle): rows swing between ±[0.08, 0.44, 1.00, 1.71, 2.55].
- Walking: speed 16, Stance Walk, WalkSpeed 16, rows steady at [0.50, 2.91, 6.60, 11.30, 16.90]; the first sample read 17.85 at the bottom.
- Sprinting: speed 20.8, Stance Sprint, WalkSpeed 20.8, rows steady at [1.51, 8.74, 19.79, 33.91, 50.69]; the spring peak read 54.04 at the bottom.
- Stop: the bottom row fell to -7.37 about 0.23 s after the stop, hem about -8.7, with the hub idle sway on (see ISSUES #3).
- Town glow during the run: Row1 and Row5 cycle 0 to 0.5 with a period of about 1.2 s, Row5's dimmest moment about 0.93 s after Row1's (0.1 s sampling).
- Stills: w-p2-starfall-back-standing.jpg (1794590604829), w-p2-starfall-back-walking16.jpg (1794590608180), w-p2-starfall-back-sprinting20_8.jpg (1794590611463).
- What they show:
  - The navy outside with the stars and the shooting star faces the camera behind, so the star pattern is on the outside.
  - The rows hang from the collar clasp.
  - The player's own Drop Trail (Trail_Sparks) draws a translucent tan ribbon straight behind the character. In the walking and sprinting frames it lies across the middle of the cape.
- So I ran W-P2 again as a rear three-quarter: W+D eastward along z = 48, camera 6 studs west and south of the root, so the ribbon falls beside the cape.
  - w-p2-starfall-rear34-walking16.jpg (1794590902927): rows [0.50, 2.91, 6.60, 11.30, 16.90].
  - w-p2-starfall-rear34-sprinting20_8.jpg (1794590905837): rows [1.51, 8.74, 19.79, 33.91, 50.69]; stop low -7.53 at the bottom.
  - Both show the stars on the outside and the rows lifting away from the back, steeply at the sprint.
- Orientation numbers (standing, town character, Torso LookVector (0,0,-1)):
  - Row1-5 centres in torso space: Z +0.542, +0.587, +0.647, +0.714, +0.783, all behind the back.
  - Each row's LookVector · torso LookVector = -1: its front face points away from the body.
  - Every Row_Glow is the same, -1.
  - A -10° turn on each CapeRow Transform (the lift direction) moves that row's centre -0.054 / -0.054 / -0.054 / -0.054 / -0.050 studs along the torso's forward (that is, backward, away from the body) and +0.014 to +0.018 up.
  - Every motor axis is world X. The Handle's LookVector equals the torso's.
- t152End: `{"ok":true,"chestHeadLocked":true,"recovered":false,"restored":true,"marks":0,"hub":true,"probes":0,"removed":0,"lockedHead":"Head_FlameHalo","restore":"ok","differences":[]}`, 0 WearProbe. Cos_Head Head_Crown, Cape "", Outfit "".

Session 2: t152Begin { stills = true, wear = { Head = "Head_ChampionHat", Cape = "Cape_Champion" } } (17:29:17).
- Return: `{"ok":true,"probes":[],"stills":true,"snapshot":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706},"granted":[],"faults":[],"unowned":true,"staleProbesRemoved":0,"wear":{"Cape":"Cape_Champion","Head":"Head_ChampionHat"},"lockedHead":"Head_FlameHalo"}`
- Worn: Cape_Champion (real, KitDigest 24790569a87449d52cfa9a886714e8caffce724b), Head_ChampionHat (stand-in).

W-P3, Champion Cape. The Champion Hat is still a stand-in: it shows as a plain pink box.
- Motors and hinges:
  - CapeJoint@Handle (Torso->Handle) and CapeRow1..5 chained Collar->Row1 ... Row4->Row5.
  - KitHinge rows: (0, 0, 0.02), (0, -0.6, 0.0536), (0, -1.2, 0.1087), (0, -1.8, 0.1765), (0, -2.4, 0.2541).
- Hinge readings:
  - Standing (3.2 s): low [-0.08,-0.44,-1,-1.71,-2.55], high [0.08,0.44,1,1.71,2.55].
  - Walking (W+D east): speed 16, Walk, rows [0.50, 2.91, 6.60, 11.30, 16.90].
  - Sprinting: speed 20.8, Sprint, WalkSpeed 20.8, rows [1.51, 8.74, 19.79, 33.91, 50.69].
  - Stop: low -4.92 at the bottom.
- Stills:
  - w-p3-champion-front.jpg: the cape hangs behind; only its gold-trimmed edge shows at the side.
  - w-p3-champion-back.jpg: blue outside with the gold sun emblem, gold trim and clasp, and white and blue hem stripes. The outside faces away from the body and hangs from the collar.
  - w-p3-champion-rear34-walking16.jpg (1794591044508) and w-p3-champion-rear34-sprinting20_8.jpg (1794591047422): the emblem side is outside and the rows lift away from the back.
- t152End: same return as above (restored true, differences [], probes 0).

Session 3: t152Begin { stills = true, wear = { Head = "Head_AcornCap" } } (17:31:27).
- Return: `{"ok":true,"probes":[],"stills":true,"snapshot":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706},"granted":[],"faults":[],"unowned":true,"staleProbesRemoved":0,"wear":{"Head":"Head_AcornCap"},"lockedHead":"Head_FlameHalo"}`
- Worn: Head_AcornCap (real): KitDigest f44fb9e69f4301ef6c4e8ba74bcfcc8779c02ff2, KitHidesHair true, Handle Part plus Shell MeshPart (textured). LocalTransparencyModifier 0.

W-P4, Acorn Cap:
- w-p4-acorncap-front.jpg and w-p4-acorncap-threequarter.jpg (front-right).
- The scaled acorn texture reads clearly and the hair is hidden.
- The bent stem sits on the character's right of centre, as in the board render (w0r2-board/img/hat-AcornCap.jpg).
- In the hub's light the stem reads bright yellow; the board render shows it tan-orange.

Camera hand-back and close-out:
1. A Client chunk unbound VW_D4Hold and armed task.delay(4, Custom) at 1794591203189.
2. A Server chunk waited 7 s and ran t152End: `{"ok":true,"chestHeadLocked":true,"recovered":false,"restored":true,"marks":0,"hub":true,"probes":0,"removed":0,"lockedHead":"Head_FlameHalo","restore":"ok","differences":[]}`. 0 WearProbe, 0 WardrobeClone, and every listed player attribute equals the 17:17:49 baseline.
3. A fresh Client chunk read camera Custom (subject Humanoid), CameraMode Classic, RenderStepped 25/1 s, 0 client WardrobeClone, the VW_D4Run and VW_D4Spin scratch attributes nil, Mode nil.
4. TestCall was destroyed. Server strays: 0 (TestCall, AgentHelpers, WardrobeClone, WearProbe*, WearProbe or KitProbe attribute, VW_*Scratch, C152LeftoverControl, C152Card). No Dev* attribute on the player.
- The play copy of VoxelTest ended with ArenaMarks 0, Check_C152 false, ChecksFailed 1, ChecksPassed 0 and WearMarks 0. Each stills t152Begin sets WearMarks back to 0; it read 9 at 17:18:48, right after check C152.

LOGS (get_console_output, before stop):
- Game lines: "[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)", "[VoxelWars] Server ready with 6 modes".
- 12 lines of "ContentId: rbxassetid://<id> failed due to: Asset content representation is being generated", 3 for each of four ids. In Edit those ids proved to be exactly the 4 pilot TextureIDs:
  - 108287160730656: Head_PrismHalo Shell, Shell_Glow and Spin.
  - 131831037254918: Head_AcornCap Shell.
  - 80966953469821: Cape_Starfall Collar, Row1-5 and Row1-5_Glow.
  - 128969996349286: Cape_Champion Collar, Collar_Glow and Row1-5.
  - Every one of those textures drew in the stills. See ISSUES #1.
- 1 x "The execute_luau changed camera type. Resetting from Enum.CameraType.Scriptable back to Enum.CameraType.Custom" (expected with the hold).
- No error, no StoreService or ReceiptService line, and no purchase prompt.

SCRIPTS CREATED:
- None
SCRIPTS MODIFIED:
- None
REMOTES:
- None. No remote was added or changed. ReplicatedStorage.TestCall was a play-server-only test bridge, destroyed before stop.
INTERFACE CONTRACT:
- N/A
INSTANCES CREATED:
- ReplicatedStorage.TestCall (RemoteFunction, play server only): the clientEvidence forwarder, destroyed before stop.
- Workspace attribute DevPlayLock "s10-d4 1794590213" (Edit): claimed and cleared.
- Client-only, play only: RenderStep binding "VW_D4Hold" (unbound), and LocalPlayer attributes VW_D4Spin and VW_D4Run (sampler scratch, set to nil).
ASSETS USED:
- None
SCHEMA MODULE: N/A
FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Play stopped; get_studio_state reads Edit. DevPlayLock was "s10-d4 1794590213" and is now nil on Workspace and on ServerStorage.
- [x] Scripts unchanged. Edit at 17:34:16 reads 146 scripts, 11210 chars, aggregate 3059338621. That equals the start of the run and the committed mirror manifest (b3a recipe).
- [x] No TestCall, AgentHelpers, WardrobeClone, WearProbe*, WearProbe attribute, VW_*Scratch or C152LeftoverControl in Edit (Workspace, ReplicatedStorage, ServerStorage, StarterGui, StarterPlayer).
- [x] VoxelTest attributes: WardrobeUi99 only. Workspace, ReplicatedStorage and ServerStorage carry no attributes.
- [x] Workspace BaseParts 2012.
- [x] KitArt.Wearables: 4 real (Cape_Champion, Cape_Starfall, Head_AcornCap, Head_PrismHalo) and 34 stand-ins; 38 templates, 204 parts.
- [x] The profile is at its baseline. All four t152End returns read restored true with differences [], and the player attributes after the last one equal the baseline.
- [x] No Studio override was set by me. The probe readings reset theirs to nil.
- [x] Every check ran once; none was retried.
- [ ] The profile was not dumped key by key.
  The proof is t152End's differences [] (Owned and Equipped against the pre-begin copy) plus the attribute read. The run read no field-level diff of the stored record.

ISSUES (no game defect found; no reading disagreed with the spec):
#1 [LOW]: Console says the 4 pilot textures are still having their content representation generated
Location: get_console_output during play; the TextureIDs above (ServerStorage.KitArt.Wearables pilot templates)
Expected: no ContentId line. Actual: 12 lines, "ContentId: rbxassetid://<id> failed due to: Asset content representation is being generated", 3 for each of 108287160730656, 131831037254918, 80966953469821 and 128969996349286.
Impact: none seen. Every pilot texture drew in all 13 stills. A reader that needs another representation of the image (for example an EditableImage read) may fail until Roblox finishes generating it.
Fix: Game Master. Look for the same lines at the next session (D5 or E1). If they persist once the uploads are hours old, re-read the ids against uploaded-wear.json and content/assets.json.

#2 [LOW, stills]: The player's own Drop Trail ribbon covers the straight-behind walking and sprinting frames
Location: W-P2 back frames; Cos_DropTrail Trail_Sparks (baseline)
Expected: a clear view of the cape from behind while moving. Actual: a translucent tan ribbon trails straight behind the character, across the middle of the cape.
Impact: none on the game. The rear three-quarter frames (w-p2-starfall-rear34-*, w-p3-champion-rear34-*) show the moving cape clear of it.
Fix: roblox-architect or Game Master, for E2's W stills. Either shoot moving capes from three-quarter, or add DropTrail "" to the stills wear. That needs a WearHarness change: today stillsWear accepts Head, Cape and Outfit only.

#3 [LOW, note]: In the hub, the stop overshoot reads larger than the spec's stop band
Location: town character in the hub, after a real stop from a sprint
Expected: the spec's band, a negative excursion in (−8, 0), defined with _SetCapeIdle(false). C152Hinge read stop -5.99999612138349 there, a pass.
Actual (hub idle sway on, not judged): bottom-row low -7.37 and -7.53 on Starfall (hem about -8.7 and -8.9), and -4.92 on Champion (hem about -5.8).
Impact: a back-swing of up to about 9° can show on a stop in the hub. It is consistent with the 10% spring overshoot plus the ±3° idle sway, but this run did not separate the two.
Fix: none needed for D4. Optionally roblox-architect states whether the band also applies with the idle on.

#4 [INFO]: The Champion Hat in W-P3 is still a stand-in (plain pink box). W-P3 judges only the real Cape_Champion.

PLAY SESSION STOPPED: yes
WAITING ON AIDEN:
- None new. C152 Final stays PENDING until the other 34 items are imported (D5). The stills are ready for review with the W set.

TOTAL: 0 scripts, 0 lines (checks and stills only)
READY FOR REVIEW
