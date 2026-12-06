=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Slice 10 phase (b), B3 part 1 (play on stand-ins v2), 2026-11-13
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); re-listed at start, same id, no Team Create drop
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-b3a.md
Architecture: reports/v1/roblox-architect-wardrobe-s10.md (Build Order (b), Checks 546-598, PLAY-TEST WALKTHROUGH 746-797) + reports/v1/game-master-s10-amendments.md (wins; G1)
Mode: checks only (one play session; no script edits, no world edits, no save, no publish, no commit)
Task: t152Begin, check C152 (9 of 10, Final PENDING), t152End; then C133, C130 in both switch states, C125

RESULT:
- C152: WearMarks 9 of 10, controls 9/10 failed as expected, pending 1 (Final PENDING on the 38 stand-ins). Every other mark passes.
- t152End restored the snapshot: restored true, differences [], chestHeadLocked true, 0 WearProbe instances.
- C133 13/13. C130 8/8 with the switches on, and again 8/8 with them off. WearOnly reads "outfit Outfit_Knight_SquiresGambeson" in both runs.
- C125 9/9, with a class outfit worn under the gear.
- No game defect was found. The end state is proven below.

PC CHECK (own call, right before play, 12:38:33 UTC):
- Foreground: RobloxStudioBeta pid 10756 "VoxelWars - Roblox Studio".
- No deadlock, project8 or Bodycam process. RobloxPlayerBeta pid 20408 has MainWindowHandle 0.
- PC idle was 679 s.
- No OS input was sent, the display was not touched, and no power setting was changed.

SESSION:
- Pre-check in Edit at 12:38:22 UTC: get_studio_state Edit; DevPlayLock nil; no service attributes.
- Lock "s10-b3a 1794573518" claimed at 12:38:38 UTC. One play session ran from about 12:38:45 to 12:53:30 UTC. The lock was cleared in Edit at 12:53:35.
- A session-only ReplicatedStorage.TestCall (a RemoteFunction that forwards only clientEvidence to HarnessCall) was made in the play server and destroyed before stop.
- No game module was required from execute_luau. Every command went through ServerStorage.VoxelTest.HarnessCall:Invoke, and every client reading through the Run BindableFunctions of WardrobeProbe and CutsceneProbe.
- Baseline at 12:39:07 UTC:
  - HubGold 38982, Gems 2765, AccountLevel 5, EquippedClass Builder, Mode nil.
  - Cos_: Head_Crown, Cape "", Outfit "", Title_Mythic, Trail_Sparks, Frame_Diamond, Kill_Thunder, NameColor "", Skin_Default, Hair_CurlyBlack, Eyes_Green.
  - Pass_VIP, Pass_Gold2x and Pass_Starter true; every Pass_ClassKit_* and Pass_Bundle_Champion false.
  - No Dev* attribute on the player. VoxelTest held ArenaMarks, ChecksFailed, ChecksPassed and WardrobeUi99 (play copy).
- metaPing `{"ok":true,"profileLoaded":true,"persistent":true,"schema":3}`; Assets.Wearables held 38 templates.
RENDERSTEPPED (Client): 27/1 s at the start (viewport 1651, 1153, camera Custom), 31/1 s before C133 (12:40:55), 31/1 s before each C130 run, 16/0.5 s at C125FirstPerson, 30/1 s at the end. It never read 0, so no check was skipped for frames.

A. C152 (WearHarness)
1. t152Begin (0.6 s): `{"ok":true,"probes":["WearProbe_1 Spin","WearProbe_2 Pulse","WearProbe_3 Cull"],"stills":false,"snapshot":{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706},"granted":["Cape_Starfall","Head_PrismHalo","Head_Crown","Head_FlameHalo","Head_Beanie","Cape_Void","Outfit_Knight_SquiresGambeson"],"faults":[],"unowned":true,"staleProbesRemoved":0,"wear":{"Cape":"Cape_Starfall","Outfit":"Outfit_Knight_SquiresGambeson"},"lockedHead":"Head_FlameHalo","class":"Knight"}`
2. Client readings. Each was forwarded, each ack was {"ok":true,"id":"<id>"}, and the camera read Custom after each one.
   - C152Hinge (12.3 s): `{"ok":true,"id":"C152Hinge","control":{"rows":0,"failed":true,"motors":0},"real":{"stop":-5.877344021044739,"run":{"hem":59.99996032007659,"rows":[1.5071411112402569,8.74070503193468,19.792617906233035,33.9084537506825,50.691951456621968]},"idle":{"low":-3.014742341406114,"high":3.015150738439212,"far":3.015150738439212},"weights":[0.025118862718081559,0.14567800318710337,0.32987693574720108,0.5651410012176266,0.8448663301502118],"fails":[],"rows":5,"town":{"cape":"Cape_Starfall","rows":5},"walk":{"hem":19.99998016004799,"rows":[0.5020211451517586,2.913211110855075,6.59718804537005,11.302466091004107,16.896971160437177]}}}`
   - C152Mythic (5.3 s). Control: failed true, spin 0, every span 0, ratios 1. Real:
     - fails [], spin 59.99565784231337 in 3.02 s, spinSeconds 18;
     - pulse span 0.2999488850309717, ratioLow 0.9200130944457113, ratioHigh 1.079985876347911;
     - trail lag 0.950307000009343, trailFirst span 0.49986829622866937, trailLast span 0.49944366122508657;
     - breath Row2-Row5_Glow spans 0.4999564903355349;
     - lowEnd false; live {"breath":true,"spin":true,"pulse":true,"trail":true}.
   - C152Hair (0.0 s): `{"ok":true,"id":"C152Hair","control":{"failed":true,"hidden":0},"real":{"crownHides":false,"beanieHides":true,"hair":"Hair_CurlyBlack","beanie":0,"crown":2,"bare":2}}`
   - C152Cards (0.6 s): `{"ok":true,"id":"C152Cards","control":{"failed":true,"card":{"mounted":true,"backDot":-0.7561036348342896,"cornersInside":8}},"real":{"back":{"mounted":true,"backDot":0.771304190158844,"cornersInside":8},"tall":{"mounted":true,"backDot":-0.7037510275840759,"cornersInside":8}}}`
   - C152Cull (2.5 s): `{"ok":true,"id":"C152Cull","control":{"failed":true,"values":[0,0,0,0,0,0]},"real":{"cullStuds":90,"far":[1,1,1,1,1,1],"probe":"WearProbe_3","near":[0,0,0,0,0,0],"localRig":[0,0,0,0,0,0]}}`
   - Overrides: AnimationPlayer._SetCapeIdle and _SetMythicRange, Icon3D._SetBackOutSlots and UIKit._SetPhone were set only by the readings, which reset each one to nil (WardrobeProbe :1783-1800, :2035-2039, :2191-2200, :2262-2273). Wear._SetOutfitInMatch was set and reset by Context and reset again by t152End.
3. t152Server (13.7 s, from the hub): `{"ok":true,"server":{"Equip":{"controlFailed":true,"pass":true},"Hinge":{"controlFailed":true,"pass":true},"Schema":{"controlFailed":true,"pass":true},"Leftovers":{"controlFailed":true,"pass":true},"Mythic":{"controlFailed":false,"pass":true},"Context":{"controlFailed":true,"pass":true},"Final":{"controlFailed":false,"pass":false,"pending":true}}}`
   - Mythic's server half has no control of its own; the client's _SetMythicRange(0) stands for it.
4. check C152: `{"ok":true,"evidence":"WearMarks 9 of 10; controls=9/10 failed as expected; pending 1; Final=PENDING PENDING (stand-ins remain) final: 142 problems, 38 stand-ins: Wearables.Outfit_Medic_FieldMedic: Torso is not a textured MeshPart; Wearables.Outfit_Medic_FieldMedic: ArmL is not a textured MeshPart; Wearables.Outfit_Medic_FieldMedic: ArmR is not a textured MeshPart; Wearables.Outfit_Medic_FieldMedic: LegL is not a textured MeshPart; Wearables.Outfit_Medic_FieldMedic: LegR is not a textured MeshPart; Wearables.Outfit_Miner_LamplightCoveralls: Torso is not a textured MeshPart; Wearables.Outfit_Miner_LamplightCoveralls: ArmL is not a textured MeshPart; Wearables.Outfit_Miner_LamplightCoveralls: ArmR is not a textured MeshPart (+134) | control no real template yet | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass","pass":false,"id":"C152"}`
   - Proof read in the same Server chunk, 0.00 s after the check: WearMarks 9, Check_C152 false. pass false is expected while Final is PENDING. "C133 complete" needs C152 10/10 after the real art (D4/E4).
5. t152Tally: marks 9 of 10, controls 9, pending 1. The server parts of each mark's evidence, verbatim:
   - Hinge: `server: template rows 5 worst gap 0.014; worn motors 5 chained 5, CapeJoint 1, wiring 0.0000 | control: Sway = false hinges 0`
   - Mythic: `server: HatSpin Head -> Spin; loops Cape_Starfall 5/5, Cape_Void 4/4, Head_FlameHalo 1/1`
   - Context: `hub true (parts 6, hat true); Knight true gear "" hat true respawn true; Brawler none true; Duels none true; hub again true | control: Any worn as the Brawler true (ok, ok, ok)`
   - Equip: `owned true, unowned refused true (Outfit_Brawler_ScrappersGi), Head id refused true, false clears true | control: after Own accepted true`
   - Schema: `none="" v3, owned="Outfit_Knight_SquiresGambeson" v3, unowned="" v3 | control: a Head id in Outfit loads ""`
   - Leftovers: `templates 38 parts 204, copy equal, leftovers 0 | control flagged 1 (Workspace.C152LeftoverControl.W1_Hat_AcornCap)`
   - Hair, Cards and Cull: the client readings above.
6. t152Load Match (0.2 s; Test 7 scene 2's rigs). It read Mode BedWars, 4 WearProbe models in Workspace (3 hub probes and WearProbe_4) and Workspace parts 4740. Return:
   `{"ok":true,"player":{"outfit":"Outfit_Knight_SquiresGambeson","class":"Knight"},"matchId":4,"rigs":[{"faults":[],"wear":{"Cape":"Cape_Red","Outfit":"Outfit_Brawler_ScrappersGi","Head":"Head_PumpkinHat"},"bot":true,"class":"Brawler","rig":"Bot_4"},{"faults":[],"wear":{"Cape":"Cape_Autumn","Outfit":"Outfit_Builder_SiteOveralls","Head":"Head_Beanie"},"bot":true,"class":"Builder","rig":"Bot_5"},{"faults":[],"wear":{"Cape":"Cape_Knight","Outfit":"Outfit_Miner_LamplightCoveralls","Head":"Head_KnightHelm"},"bot":true,"class":"Miner","rig":"Bot_6"},{"faults":[],"wear":{"Cape":"Cape_Emerald","Outfit":"Outfit_Scout_TrailRanger","Head":"Head_FlameHalo"},"bot":true,"class":"Scout","rig":"Bot_7"},{"faults":[],"wear":{"Cape":"Cape_Phoenix","Outfit":"Outfit_Forager_HedgerowSmock","Head":"Head_ChampionHat"},"bot":true,"class":"Forager","rig":"Bot_8"},{"faults":[],"wear":{"Cape":"Cape_Starfall","Outfit":"Outfit_Medic_FieldMedic","Head":"Head_AcornCap"},"bot":true,"class":"Medic","rig":"Bot_9"},{"faults":[],"wear":{"Cape":"Cape_Frost","Outfit":"Outfit_Tank_BulwarkBrigandine","Head":"Head_Crown"},"bot":false,"class":"Tank","rig":"WearProbe_4"}]}`
   - That is 6 bots plus 1 probe rig (the Tank in Head_Crown and Cape_Frost), with 0 faults.
   - Measured on the Client 2 s later (informational, not a formal Test 7): `Match scene: GraphicsTexture 116.8 MB; rigs with kit wear 11, worn parts 174, max per rig 20; cam Custom; Mode BedWars`. Both are under the caps: 150 MB, and 22 worn parts per rig. Triangles were not measured.
7. t152End (1.6 s): `{"ok":true,"chestHeadLocked":true,"recovered":false,"restored":true,"marks":9,"hub":true,"probes":0,"removed":15,"lockedHead":"Head_FlameHalo","restore":"ok","differences":[]}`
   - Same chunk: 0 WearProbe instances, 0 WardrobeClone. Player attributes equal the baseline: HubGold 38982, Gems 2765, AccountLevel 5, Builder, Mode nil, every Cos_ as at the start, Pass_ClassKit_Knight false.

B. REHEARSAL BLOCK. metaGrant { snapshot = true } was taken right after t152End: `{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706}`
C133 (RoomOn, both K3 switches nil):
- t133Begin: `{"ok":true,"trail":"Trail_Leaves","saved":{"KillMessage":"Kill_Thunder","Head":"Head_Crown","Cape":"","DropTrail":"Trail_Sparks","NameColor":"","Title":"Title_Mythic","Skin":"Skin_Default","Eyes":"Eyes_Green","Frame":"Frame_Diamond","Outfit":"","Hair":"Hair_CurlyBlack"},"on":true,"lockedHead":"Head_FlameHalo","granted":["Head_Beanie","Cape_Red","Title_Rookie","Frame_Oak","Kill_Bonk","Trail_Leaves"]}`
- Readings. Each was ok true, forwarded and accepted.
  - Batch 1: C133Off 2.5 s (differences 9), C133Open 1.6 s, C133Trail 3.0 s (moved 16.52, control moved 0), C133Turn 5.6 s, C133TryOn 13.4 s (real fires 0, control fires 1).
  - Batch 2: C133KitOnly 18.6 s (control "model coming", warned true), C133Wear 6.6 s, C133Parity 1.5 s, C133Phone 3.0 s.
  - The room stayed open between readings (State: Open, chip DropTrail), so the camera read Scriptable then. That is expected.
- Exits:
  - C133CloseArm (2.3 s): `{"ok":true,"id":"C133CloseArm","exits":1,"armed":true}`
  - t133Exits (15.0 s): `{"ok":true,"steps":{"q":true,"respawned":true,"backInHub":true,"match":true},"exits":3}`
  - C133Close (0.2 s): ok true. Reasons button, close, match (swapped true) and died, each with clones 0 and panelDiffs []. Control {"droppedAfter":true,"stageKept":true}.
- Camera hand-back, as the run sheet says:
  1. A fresh Client chunk read Scriptable and armed task.delay(4, Custom).
  2. A Server chunk waited task.wait(7).
  3. A fresh Client chunk read Custom (subject Humanoid) with the room Closed (clones 0). Its State reading was forwarded too.
- t133Server: `{"ok":true,"server":{"Sources":{"pass":true,"controlFailed":true},"TryOnServer":{"pass":true,"controlFailed":true},"Rows":{"pass":true,"controlFailed":true},"Shots":{"pass":true,"controlFailed":true},"WearServer":{"pass":true,"controlFailed":true},"ParityServer":{"pass":true,"controlFailed":true}}}`. t133Tally: 13 of 13, controls 13.
- check C133: `{"ok":true,"evidence":"WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass","pass":true,"id":"C133"}`. WardrobeMarks 13.
- Two mark evidence heads:
  - KitOnly `rows tried Head 15, Cape 13, Outfit 8 | ...`. This is Slice 10's Outfit row.
  - Parity `server: worn, tag and TagParity equal; redressed 0 slots | control Cape Handle; Cape joint C0/C1 | ...`
- t133End: `{"ok":true,"clones":0,"clientState":true,"listener":false,"marks":13,"restored":true}`. Cos_ came back as before: Head_Crown, Cape "", Outfit "", Trail_Sparks, Title_Mythic.

C130 run 1, switches on: WardrobeProbe RoomOff `{"ok":true,"on":false,"id":"RoomOff"}`; then DevKitSale and DevBundleSale true on the Player (12:43:43 UTC).
- t130Begin: `{"ok":true,"saved":{"Cape":"","Outfit":"","Head":"Head_Crown"},"boot":{"ms":3.936400171369314,"ran":true,"skippedStandIns":0,"families":{"Wearables":204}},"theme":true,"enabled":true}`
- Real clicks, user_mouse_input on LocalPlayer.PlayerGui paths. Nothing else ran while they did.
  - HubHud.LeftGrid.LockerButton opened the legacy LockerPanel (camera Custom).
  - Then LockerPanel.Body.Tabs.HeadTab, Body.HeadSections.HatChip, then Body.ItemGrid.ItemCard_Head_Beanie (Cos_Head became Head_Beanie).
  - Then Body.Tabs.CapeTab and Body.ItemGrid.ItemCard_Cape_Red.
- C130Client (0.2 s; Cos_Head Head_Beanie, Cos_Cape Cape_Red, Cos_Outfit Outfit_Knight_SquiresGambeson, Locker open). Accepted. Readings:
  - rollback {"offDiff":0,"differ":60,"keys":265,"headCape":60,"themeOk":true};
  - wear {"mounted":10,"hiddenMount":false,"lockerOpen":true,"hiddenFound":true,"cards":13,"kitKeyed":10};
  - serverOnly {"serverStorage":0,"control":1,"armor":0,"assetsArmor":false};
  - sites hatKitKey "Head_Beanie", capeKitKey "Cape_Red", bowScale 0.5, control {"mounted":true,"probe":false};
  - boot names: the 38 Wearables keys.
- Then a real click on TitleBar.CloseButton; a fresh chunk read Locker false and camera Custom.
- C130ArrowArm `{"id":"C130ArrowArm","armed":true}`; t130Arrow `{"ok":true,"id":990001}`; C130ArrowRead `{"seen":true,"probe":true,"id":"C130ArrowRead"}`.
- C130Worn: `{"enabled":true,"head":{"worn":true,"kitKey":"Head_Beanie","model":true},"cape":{"worn":true,"kitKey":"Cape_Red","model":true},"bots":{"kit":4,"worn":4,"rigs":2},"id":"C130Worn"}`
- t130Server (1.0 s): every mark pass true with controlFailed true, except ServerOnly's server half (controlFailed false; the client detector's control joins in the tally). inHub true. t130Tally: 8 of 8, controls 8.
- WearOnly: `outfit Outfit_Knight_SquiresGambeson; 2 hub bots, 4 bot pieces; hidden: none true, warned true, back true; fails []; control: switch off hat MeshPart | client cards 13 mounted 10 kit 10 hidden false; worn Head_Beanie/Cape_Red bots 4/4`
- Templates: `validate 0 []; stand-ins 38; missing 0 []; control problems 2`
- check C130: `{"ok":true,"evidence":"KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass","pass":true,"id":"C130"}`. KitArtMarks 8.
- t130End: `{"ok":true,"restored":{"Cape":"","Outfit":"","Head":"Head_Crown"},"marks":8,"probesLeft":0}`. Then DevKitSale and DevBundleSale were set to nil, and both read nil.

C130 run 2, switches off: both nil, still RoomOff (12:45:17 UTC).
- t130Begin returned the same string as run 1.
- The same six real clicks; C130Client was accepted with the same readings (rollback offDiff 0, differ 60; wear mounted 10, cards 13).
- A real CloseButton click, then C130ArrowArm armed, t130Arrow `{"ok":true,"id":990001}` and C130ArrowRead seen true.
- C130Worn: `{"enabled":true,"head":{"worn":true,"kitKey":"Head_Beanie","model":true},"cape":{"worn":true,"kitKey":"Cape_Red","model":true},"bots":{"kit":3,"worn":3,"rigs":2},"id":"C130Worn"}`
- t130Server (0.9 s): the same results as run 1. t130Tally: 8 of 8, controls 8.
  - t130Begin clears the marks, so this tally is run 2's own. The check below has no "kept earlier pass" prefix.
- WearOnly: `outfit Outfit_Knight_SquiresGambeson; 2 hub bots, 3 bot pieces; hidden: none true, warned true, back true; fails []; control: switch off hat MeshPart | client cards 13 mounted 10 kit 10 hidden false; worn Head_Beanie/Cape_Red bots 3/3`
- Templates: `validate 0 []; stand-ins 38; missing 0 []; control problems 2`
- check C130: `{"ok":true,"evidence":"KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass","pass":true,"id":"C130"}`
- t130End: `{"ok":true,"restored":{"Cape":"","Outfit":"","Head":"Head_Crown"},"marks":8,"probesLeft":0}`. Cos_Head Head_Crown, Cape "", Outfit "".

C125 (GearHarness; still RoomOff, both switches nil):
- Spec :580 asks for "a class outfit worn under the gear". I set it with metaGrant { wear = { Outfit = "Outfit_Builder_SiteOveralls" } }, which returned `{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765}`. Cos_Outfit then read Outfit_Builder_SiteOveralls and Cosmetic_Outfit was worn. EquippedClass is Builder. The rehearsal snapshot puts it back.
- t125Begin { final = true }: `{"ok":true,"rows":{"pass":true,"evidence":"pieces=23 standIns=0 final=true copied=23 indexAll=44 cardClips=[Knight=Class_Knight_Card] control=[no template Gear_Knight_Shield] failed=[]"},"hubControlFailed":true,"mannequins":{"pass":true,"evidence":"mannequins=8 pieces=23 controlFailed=true failed=[]"}}`. The hub character had 0 gear.
- Cards:
  - character_navigation took the player to ClassesHall.Bays.Bay_Knight.PromptAnchor (1.9 studs from it). A real E opened ClassesPanel.
  - C125Cards (0.7 s) was accepted: 8 cards mounted; the Knight played Class_Knight_Card with 2 pieces; the others played Class_<Id> with 3 pieces each; ms 0.16-0.29.
  - A real click on ClassesPanel.TitleBar.CloseButton closed the panel.
- t125Hat { on = true }: `{"ok":true,"beanie":{"pass":true,"evidence":"pivot off 0.0000 gear 0"},"inHub":true}`
- Training:
  - character_navigation went to TrainingGate.GatePromptAnchor (0.4 studs); a real E entered Training.
  - It read Mode Training, TrainingClass Builder, gear ClassGear_Belt=Gear_Builder_ToolBelt and ClassGear_ForearmL=Gear_Builder_GloveL, hat true and outfit true. So the outfit is worn under the gear and no head piece shows under the hat.
- Real T, then real clicks on Panel.Tabs.Tab_Class and Body.Page_Class.Class_Miner.Set_Miner. It read TrainingClass Miner, ClassGear_Belt=Gear_Miner_OreSack and ClassGear_ForearmL=Gear_Miner_Lantern, hat true.
- t125Trial (8.0 s): `{"ok":true,"trial":{"pass":true,"evidence":"lives=8 hat=true controlFailed=true back=Miner failed=[]"}}`
- t125Hats: `{"ok":true,"hats":{"pass":true,"evidence":"combos=40 controlFailed=true failed=[]"}}`
- t125Hat { on = false } (0.8 s): `{"ok":true,"back":{"pass":true,"evidence":"Miner head=Gear_Miner_HardHat diff=[]"}}`. It added ClassGear_Head=Gear_Miner_HardHat; Cos_Head "".
- A real click on Class_Knight.Set_Knight gave TrainingClass Knight with ClassGear_ForearmL and ClassGear_ShoulderR. The camera was already LockFirstPerson.
- C125FirstPerson (0.1 s), accepted: `{"viewModelShown":true,"trainingClass":"Knight","mode":"Training","id":"C125FirstPerson","first":{"maxLtm":1,"minLtm":1,"count":2,"keys":["Gear_Knight_Shield","Gear_Knight_Pauldron"]},"viewModelGear":0,"third":{"maxLtm":0,"minLtm":0,"count":2,"keys":["Gear_Knight_Shield","Gear_Knight_Pauldron"]}}`. The CameraMode then read Classic.
- t125Redress: `{"ok":true,"redress":{"pass":true,"evidence":"live=0 mannequin=0 controlFailed=true/true failed=[]"}}`
- A real L left Training: Mode nil, hub gear 0, outfit worn. Tally 8 of 9; Hub `hubSpawns=2 equip=true returned=true outside=0 controlFailed=true failed=[]`.
- Match:
  - character_navigation went to the Bed Wars mode statue (5.3 studs from its PromptPoint). A real E queued, and the match started 8.9 s later.
  - The player wore ClassGear_Belt, ClassGear_ForearmL and ClassGear_Head with the outfit.
  - t125Match (5.7 s): `{"ok":true,"gearParts":26,"workspaceParts":3662,"match":{"pass":true,"evidence":"class=Builder bots=3 respawned=true duelsGear=0 workspaceParts=3662 gearParts=26 classPlayers=1 transport=queue controlFailed=true failed=[]"}}`. Back in the hub with 0 gear.
- t125Tally: 9 of 9. GearMarks 9, ChecksPassed 3.
- check C125: `{"ok":true,"evidence":"GearMarks 9 of 9; Rows=pass | Mannequins=pass | Hub=pass | Cards=pass | Trial=pass | Hat=pass | FirstPerson=pass | Redress=pass | Match=pass","pass":true,"id":"C125"}`
- Per-mark evidence from the tally: Cards `cards=8 worstMs=0.289 controlFailed=true knightClip=Class_Knight_Card clipControl=Class_Knight/true locker=0 closedRigs=0 failed=[]`; Hat `hats=combos=40 controlFailed=true failed=[] beanie=pivot off 0.0000 gear 0 back=Miner head=Gear_Miner_HardHat diff=[] failed=[]`; FirstPerson `class=Knight pieces=2 firstMin=1 thirdMax=0 viewModel=0 controlFailed=true failed=[]`.
- t125End: `{"ok":true,"marks":9}`; Cos_Head Head_Crown.

Close-out in play:
- RoomOn `{"ok":true,"on":true,"id":"RoomOn"}`. Camera Custom, CameraMode Classic, no visible panel, 0 client WardrobeClone.
- metaGrant { restore = true }: `{"ok":true,"AccountLevel":5,"HubGold":38982,"Gems":2765,"Xp":1706,"forgotten":true}`. After it, every listed player attribute equals the baseline: wallet, level, class, Mode nil, all Cos_, all Pass_, and no Dev* attribute.
- TestCall destroyed. Server strays 0 (no TestCall, AgentHelpers, WardrobeClone, WearProbe_*, WearProbe or KitProbe attribute, VW_*Scratch, C152LeftoverControl or C152Card).

LOGS (get_console_output, before stop):
- Game lines: "[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)", "[VoxelWars] Server ready with 6 modes".
- 4 × "[KitAssets] no Wearables template Head_Beanie", all expected. They are the hidden-template controls of C133KitOnly and the two C130 WearOnly runs.
- 2 × the Assistant's "The execute_luau changed camera type. Resetting…" notices: Scriptable→Custom, then Custom→Scriptable. The second came after C133Close, and the run sheet's 4 s hand-back cleared it.
- No error, no [ClassGear], StoreService, ReceiptService, KitProbe or KitHarness line, and no purchase prompt. No Robux button was clicked.

SCRIPTS CREATED:
- None
SCRIPTS MODIFIED:
- None
REMOTES:
- None (no remote added or changed; ReplicatedStorage.TestCall was a play-server-only test bridge, destroyed before stop)
INTERFACE CONTRACT:
- N/A
INSTANCES CREATED:
- ReplicatedStorage.TestCall (RemoteFunction, play server only): the clientEvidence forwarder, destroyed before stop.
- Workspace attribute DevPlayLock "s10-b3a 1794573518" (Edit): claimed and cleared.
ASSETS USED:
- None
SCHEMA MODULE: N/A
FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Scripts unchanged. The recipe: every LuaSourceContainer in dump-scripts' service list, AgentHelpers excluded, one line per script "path|ClassName|bytes|djb2", sorted, joined with "\n", then djb2.
  - Before (12:38:22) and after (12:53:35 UTC), Studio read 146 scripts, 11210 chars, aggregate 3059338621.
  - The same recipe over the committed src-mirror/.mirror-manifest.json gives 146 / 11210 / 3059338621. StatsService reads 40407/1721791440 on both sides.
- [x] Play stopped and get_studio_state reads Edit. DevPlayLock was "s10-b3a 1794573518"; it is cleared and now nil.
- [x] No TestCall, AgentHelpers, WardrobeClone, WearProbe_* model or WearProbe attribute, or VW_*Scratch in Edit.
  - Workspace, ReplicatedStorage and ServerStorage carry no attributes. VoxelTest holds WardrobeUi99 only, as before.
  - No Dev* attribute is on the player (play) or on VoxelTest (Edit).
- [x] The profile is back at the snapshot baseline.
  - t152End's differences [] proves that Owned.Cosmetics, Owned.Classes and every Equipped slot equal the pre-t152Begin copy.
  - The rehearsal snapshot was taken right after that. Its restore (a full profile replace, forgotten true) takes back t133Begin's and t130Begin's grants and the C125 outfit wear.
  - The player attributes read after the restore equal the 12:39 baseline.
- [x] Every Studio-only override was reset to nil after use. The probe readings reset _SetCapeIdle, _SetMythicRange, _SetBackOutSlots and _SetPhone. Context and t152End reset _SetOutfitInMatch. RoomOn reset Wardrobe._SetEnabled. DevKitSale and DevBundleSale are nil.
- [x] Edit world unchanged: 2012 Workspace BaseParts; Wearables 38 templates, 204 parts, 38 KitStandIn.
- [x] Every check above ran once; none was retried.
- [ ] Owned.Cosmetics was not dumped key by key.
  The proof is t152End's differences [] plus the full-replace restore. The run read no field-level diff of the final profile.

ISSUES (no game defect found):
#1 [LOW]: "C130 in both switch states" — what was run and what could not be
Location: the task's C130 lines; spec :578; ServerStorage.VoxelTest.KitArtHarness Init (C130 exists only with Theme.KitArt.Enabled)
Expected: C130 8/8 in both switch states.   Actual: 8/8 with the K3 Studio switches (DevKitSale and DevBundleSale on the Player) on, and again with both nil. Both runs used WardrobeProbe RoomOff, because C130's clicks are on the legacy Locker. That is how R2-K3-REHEARSAL defined both states (luau-scripter-k3a-rerun.md, computer-player-k3a.md).
Impact:
- No C130 run can switch off Theme.KitArt itself. With it off only c114Kit exists, and flipping Theme is a source edit.
- KitArtHarness's KitAssets._SetEnabled(false) is applied and reset to nil inside the marks (Rollback, Sites, WearOnly's control).
- The Theme switch-off reading stays where B2 #1b put it: the release preflight's Polish-off c114Kit.
Fix: Game Master — if the spec's "both switch states" meant something else, name it in the run sheet; otherwise nothing to do.

#2 [LOW, not confirmed]: C133 Parity's Slice 10 outfit comparison may have compared no outfit with no outfit
Location: ServerStorage.VoxelTest.WardrobeHarness t133Begin (clears the Equipped slots, Outfit "" saved), parityServer; Controllers.WardrobeProbe c133Parity
Expected: Parity compares a worn Outfit (spec :572, "Parity adds Outfit").   Actual: the town character's Cos_Outfit was "" at t133Begin. The read evidence head names Head_Beanie and Cape_Red only, and this run did not read whether C133Wear left an outfit worn before C133Parity.
Impact: the same shape as the A5 review's C130 WearOnly #3. Parity can pass without exercising its Outfit row. No player impact.
Fix: luau-scripter (test code) — read the full C133Parity JSON at the next C133 run. If its Outfit entry is empty, wear an owned or Set outfit before C133Parity, as t130Begin does for WearOnly, and fail the mark when the Outfit slot exists and none is worn.

#3 [LOW, test note]: the C125 run differs from its walkthrough in two transports
Location: architecture-gear.md walkthrough steps 7 and 10
- Step 7, VIEW: after the Set_Knight respawn, Training was already in LockFirstPerson. The VIEW clicks were not sent; C125FirstPerson's own setFirstPerson(true/false) did the toggle, and it ended in Classic.
- Step 7, Set_Miner: the second Set_Miner click was not sent, because t125Hat { on = false } runs TrainingService.SetClass itself.
- Step 10, the queue: the Bed Wars queue was real (statue E, 3 bots), so transport is "queue".
Impact: none on the marks.
Fix: none needed. Optionally, roblox-architect notes the first-person default in the walkthrough.

PLAY SESSION STOPPED: yes
WAITING ON AIDEN:
- None new. C152 Final stays PENDING until the real art lands (Ask U, D4/E4). Ask V, the save after the stand-in session, is already filed and is Aiden's.

TOTAL: 0 scripts, 0 lines (checks only)
READY FOR REVIEW
