=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, session part 2 of 3 (regression reruns, walkthrough step 13), 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704), unchanged all run
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s12-reruns.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md
Task: reruns C40, C27-C29, C50, C51, C52, C123, C130, C133, C134 (+ scene-3 reading), C152, C153
Foreman gate: PASS (mirror-gate a5af3223: 155 scripts, digest 3143621453)
Change scope: CODE (verification only; no edit, save or publish)

MANIFEST: 155 scripts, 12 regression checks (11 harness checks + scene-3 reading), no new remote; caps Hub 120 / Match 80 / Room 120; texture cap 150 MB

Test 1. Game Structure:        PASS
   Edit before: 155 scripts, digest 3143621453, DevPlayLock nil, no AgentHelpers. Edit after: 155 / 3143621453, lock cleared (nil), no AgentHelpers, 0 CosFx_*, 0 CutsceneTrailWisp, no FxProbeRigs, state Edit. Profile restored (Gems 610, HubGold 39796, Head_Crown, Cape_Phoenix, PaidRandomAllowed true).
Test 2. Scripts Substance:     PASS
   MetaHarness, KitArtHarness, WardrobeHarness, WearHarness, FeelHarness, FxHarness, WorldHarness, CutsceneProbe, WardrobeProbe, WorldProbe, FxProbe, AudioProbe all ran live without a script error.
Test 3. RemoteEvents:          PASS
   Crate_Open fired from the client: Wood x5 (C27) and Gem under policy false then true (C29); answers as specified. KillFx_Play/WinFx_Play (t134Kill sent 1 index 6; t134Win sent 1 index 2 = WinFx_Fireworks, played on you). Locker_Equip by real clicks (Cos_Head Head_Beanie, Cos_Cape Cape_Red).
Test 4. World/Spatial/Path:    PASS
   C123 7/7 (see block).
Test 5. UI Structure:          PASS
   C52 pass; C133 13/13; real clicks on LockerButton, HeadTab/HatChip/HeadChip, CapeTab/CapeChip, item cards, MainButton, CloseButton worked.
Test 6. Tags/Config Wiring:    FAIL
   C40 and C130 pass. FAIL because of #1 (C134 Rows).
Test 7. Performance/Content:   PASS
   Caps held (C134 Caps/Kill/Room); scene 3 reading 101.99 MB peak vs 150 (see block). C53 not asked.
Test 8. Server Boots Clean:    PASS
   Console: "[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes"; 0 game errors. Known/expected lines only (see conditions).

STATS:
- Scripts: 155 (digest 3143621453)
- Console: 0 game errors; warnings known/probe-made (ContentId "No asset content representation", [KitAssets] no Wearables template Head_Beanie = C130/C133 control, rbxassetid://1 = C153 Rows control, "a planned error" and Chest_Wood missing = C51 controls, "no 3D model for <id>, showing its icon")
- Studio calls used: about 190

CHECK BLOCKS (each: marks, controls, harness read-back)

C40 PASS. check: {"evidence":"schema=3 hatHeight=0.75 indexAll=81 failed=[]","pass":true}. Index total 81 with KitArt on.

C27 PASS. Before: Server metaPolicy {paidRandom=true} (PaidRandomAllowed true), metaGrant {} baseline. Client Crate_Open("Wood") x5, 1.1 s apart. check: "rolls=5 HubGold delta=-610 (refunds 640) pity=4 expect 4 badRows=0 notOwned=0 Badge_Crates=2". After: t135Policy {} -> PaidRandomAllowed true, known true (restored).
C28 PASS. "20000 rolls per crate within 1.0pp; pity wood=Epic gem=Legendary; failed: " (empty).
C29 PASS (Gem only). metaPolicy false, Crate_Open Gem (client saw PaidRandomAllowed false), metaPolicy true, Crate_Open Gem. check: "sequence=[Error:policy,Roll] Gems delta=-90 (refund 10)". Restored with t135Policy {}.

C50 PASS (see note). check: "samples=520 times=10 failed=[] first difference: nil". Evidence method: the client probe's 6.9 KB JSON was not hand-copied; the client confirmed on the third run that every Wood and Gem case (26 keys each) has the same 10 digests (ref 5004a97e,392cefe8,94ae3a7a,bb8735ed,3de279dd,c71e34f2,de143ac8,286a39db,d020b096,c5d75154, times 0.15..2.19) and the Server rebuilt the identical JSON from that list. NOTE: the FIRST client run (right after my five Wood and two Gem opens) returned mismatch "Wood Common:dup at 0.15s: cues Cut,Torch1 <> cues Cut". The next two runs had no mismatch (all 52 cases identical per crate, Wood and Gem refs equal). I take the first as residue of the real reveals my Crate_Open calls had just played (cue of a running cutscene), not a pre-lid difference between rarities; but it is reproducible state-dependence of the probe, so it is reported. No Gem pre-lid difference was seen in any C50 run (so no firstDifference text for the C135 mark 9 fix).
C51 PASS. Client JSON forwarded verbatim: 8 exits (Skip, Character, Timeout, NewRoll, Wear, Mode, Error, Nice) each ok, enteredStage, difference "", fallback Crate2D true, touchAfter true, State read-back RevealShown false, CameraType Custom, Playing false. check: "exits=8 fallback2D=true failed=[]".
C52 PASS. Client: atlas rbxassetid://74498086087950, keys 186, noCell [], missing [], v3Live 0, v4Cells 31, onAtlas 31, fellTo all 0. check: "keys=186 mesh=106 cube=16 head=20 rig=8 atlas=36 v3Live=0 v4Only=31 onAtlas=31 row=0 hidden=0 v3=0 other=0 noCell=[] missing=[]".

C123 PASS. t123Begin (hidden 14 = HubDress 14, placed fails [], controls failed, VaultMarks 2); walked (60,208.5,79) -> (65.4,204.7,79); Idle, Near (policy false/true), real E press (CratesPanel opened), Answer, CloseButton, t123Rest, t123Fx, Client "C123Client" bridged, t123Tally 7, VaultMarks 7, t123End. check: "C123Server clean | C123Client clean | VaultMarks 7 of 7 | hidden 14 parts, HubDress 14, wanted 14 (live); controls failed: Hidden 1, Placed 1 | client marks passed: Answer,FX,Idle,Near,Rest". Updated Near confirmed: legs woodBlocked true, policyOffWood 0.556 s, policyOn 0.289 s, shown 0.288 s. Driver notes: the first Idle read was Dormant (all lids 0): the CameraType had been left Scriptable by the earlier C50/C51 probes; restored to Custom with task.delay and Idle passed (period 3.20 / 3.80, crest 144.8). Also the HUD LockerButton click opened CratesPanel while the character stood at the Vault prompt (71.6,79); away from it the button works.

C130 PASS 8/8 (second run; first run 7/8 was my driver error). Real clicks: LockerButton, HeadTab, HatChip, ItemCard_Head_Beanie, CapeTab, ItemCard_Cape_Red; C130Client, C130ArrowArm, t130Arrow, C130ArrowRead, t130Server, C130Worn; check: "KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass". t130End restored Cape_Phoenix, Outfit "", Head_Crown, probesLeft 0. FIRST RUN: Sites=FAIL ("arrow none") because I forwarded the arrow reading as id "C130Arrow" as the architecture-kit.md text says (step 8); the harness reads "C130ArrowRead" (KitArtHarness.luau line 1108). I re-ran the whole chain with the right id. Doc fix: architecture-kit.md step 8 (LOW, below). Both switch states: Studio keeps KitArt on, so the switch-off half is not runnable here (known R2-S10-C114OFF): the Rollback mark runs the identity both ways (307 keys, off identity fails 0, on differs 60 of 60 on the client and server) and c114Kit { start=false } read the on-state: pass false, fails list ["KitAssets.Enabled","the boot copy ran","Assets has Wearables","Assets has Fx","kit Models in Workspace","Meta.Slots has Outfit","16 SLICE10_WEAR rows","Equipped.Outfit not kept as written"], atlas "not v6" (the expected on-state reading, as the walkthrough step 12 says).

C133 PASS 13/13. RoomOff at start, RoomOn before the room checks. Sequence: t133Begin, t133Server, C133Off, RoomOn, real LockerButton, C133Open, C133Turn, C133TryOn, C133KitOnly, real clicks (HeadChip, ItemCard_Head_Beanie, MainButton, CapeChip, ItemCard_Cape_Red, MainButton; Cos Head_Beanie / Cape_Red) then C133Parity, C133Wear, C133Trail, C133Phone, C133CloseArm, t133Exits (q, respawned, backInHub, match true, exits 3), C133Close, t133Server, t133Tally 13. check: "WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass". t133End restored true. Strings were hand-copied (no channel Client to Server); the harness accepted them. Frame rate for the timed probes about 15 to 45/s (see conditions).

C134 FAIL 11/12 (Rows). Wear KillFx_Star, Aura_Void, WinFx_Fireworks. Order: t134Begin | C134Room (44.4 fps) | C134Caps (43.9) | C134Trail | C134Aura hub | C134Items hub | t134Match | C134Aura + C134Items match | t134Kill (sent 1, wantIndex 6) | C134Kill (45.0 fps) | t134Win (sent 1, wantIndex 2) | C134Win (onYou true, index 2, WinFx_Fireworks) | hub again | C134Aura (hub, match, back) | C134Off | check | t134End restored true, differences []. check: "FxMarks 11 of 12; controls=12/12 failed as expected; Rows=FAIL Rows row Trail_Bubbles; row Trail_Snow; row Trail_Petals; row Trail_Starlight; row Trail_Storm; row KillFx_Poof; row KillFx_Confetti; row KillFx_Leaves (+13) | control problems 5 | Caps=pass | Trail=pass | KillRange=pass | KillRate=pass | KillWho=pass | KillClient=pass | Aura=pass | WinFx=pass | Items=pass | Room=pass | SwitchOff=pass". The Room mark passes (closed in 0.484 s, room 0, onTerrain 0, underCamera 0, cloneGone, resumed, 6 of 6 kill cards faults 0 replayed true, live most 65.2 of 120). Caps live Hub 107.55/120, Match fight 67.72/80, win 24/80, previews 89.07/120. Cause of Rows (read from FxHarness.luau rowsMark, lines about 366-372; not shown directly by a live read): the 8 listed plus 13 more = all 21 Slice 11 rows fail the check `#(row.Crates or {"?"}) ~= 0 or row.InIndex ~= false`; those rows were in no chest and not in the Index in Slice 11 and Slice 12 now pools them (Wood 43 / Gem 53, InIndex true, C135 marks 1 and 8), so this is a stale harness expectation, not a game fault.
Scene-3 reading (Test 7): after the real kill with KillFx_Star worn and the win with WinFx_Fireworks worn (match then back in the hub), Client GraphicsTexture 101.87 base, 102.52 in the match, 103.01 after the win. CutsceneProbe Hold Gem Mythic with item KillFx_Star, Seek 1.5, 3.2, 4.4, 5.5, 6.5, 7.5: 101.87 at every sample; the same for item WinFx_Fireworks: 101.87 then 101.99 from 5.5 s; peak 101.99 MB, after Release 101.99. Limit 150 MB: PASS. Caveat: it is the chest reveal of those two effect items after those two effects were played, not one scripted chest scene with a win inside; "no 3D model ... showing its icon" lines appeared for both (known probe-time warning).

C152 PASS 10/10. t152Begin (granted 7, wear Cape_Starfall and Knight outfit, probes 3), C152Hair, Cull, Cards, Mythic, Hinge (each ok, control failed, forwarded), t152Server (Equip, Hinge, Schema, Leftovers, Context, Final pass), t152Tally 10. check: "WearMarks 10 of 10; controls=10/10 failed as expected; pending 0; Final=pass | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass". Mythic window 3.0 s, spin 60.0, lag 0.95, pulse 0.92-1.08. t152End: restored true, differences [], probes 0, lockedHead Head_FlameHalo. Server-side Mythic control read false (its control is client-side, which failed).

C153 PASS 7/7. t153Begin; C153FlapArm; keys S+LeftControl 0.7 s, release, 1.5 s, W+LeftControl 0.7 s; C153Flap ok (live 2, control failed); real clicks LockerButton, LookTab, HeadChip, ItemCard_Head_Beanie, MainButton -> Cos_Head Head_Beanie; metaGrant wear Head "" -> Cos_Head ""; C153Rows (45.0 fps, judged 12, control BAD_ID failed); C153Played (33.7 fps); Sparkle; Motion; Stands. check: "FeelMarks 7 of 7; controls=7/7 failed as expected; Rows=pass | Choice=pass | Played=pass | Sparkle=pass | Motion=pass | Stands=pass | Flap=pass". t153End restored true, differences [].

ISSUES FOUND: 2

#1 [HIGH]: C134 mark Rows fails on all 21 Slice 11 rows after Slice 12
Location: ServerStorage.VoxelTest.FxHarness, function rowsMark (src-mirror/ServerStorage/VoxelTest/FxHarness.luau about lines 366-372): the per-row test `#(row.Crates or { "?" }) ~= 0 or row.InIndex ~= false`
Expected: C134 12 / 12 (architecture-slice12-loot.md, Regressions to rerun). Actual: "FxMarks 11 of 12 ... Rows=FAIL Rows row Trail_Bubbles; row Trail_Snow; row Trail_Petals; row Trail_Starlight; row Trail_Storm; row KillFx_Poof; row KillFx_Confetti; row KillFx_Leaves (+13)".
Impact: C134 cannot read 12 / 12, so "Slice 12 complete" (C135 12/12 plus these reruns) is blocked; no player-visible fault (all other C134 marks, caps and the room pass). The cause is read from the source, not shown by a live row dump.
Fix: luau-scripter — update FxHarness rowsMark to expect the Slice 12 sourcing (the 21 rows in the chest pools per LootRules APPROVED_POOLS and InIndex true, or take Crates and InIndex from LootRules instead of the Slice 11 "no chest, not in Index" literal) with a control that still fails; luau-reviewer to read it; rerun C134.

#2 [LOW]: architecture-kit.md C130 step 8 names the arrow evidence id "C130Arrow"; the harness reads "C130ArrowRead"
Location: T-Interactive/games/voxelwars/architecture-kit.md PLAY-TEST WALKTHROUGH step 8 (KitArtHarness.luau line 1108 and 1203)
Expected: the walkthrough's id equals the harness's. Actual: forwarding "C130Arrow" gives C130 7/8 (Sites "arrow none").
Impact: a false C130 FAIL for anyone who follows the document.
Fix: architect (docs) or Game Master — change "C130Arrow" to "C130ArrowRead" in the walkthrough.

Not reported as issues, for the buglist: the C50 first-run transient (above); the LockerButton click opening CratesPanel when the character stands at the Vault prompt (a driver note); after t134End the worn Head_Crown shows 3 `CosFx_Item` instances under Workspace.Partydude896.Cosmetic_Head.Shell in the Client (a worn item effect by design, 0 in Edit).

WAITING ON AIDEN:
- None

Session conditions
 - Foreground at the play start (about 16:3x local): "Claude" (the Claude app), Studio open and not minimised. Processes: RobloxStudioBeta, RobloxPlayerBeta pid 6564 with no window (CPU 656-658 s in part 1), Steam and Epic launchers, Discord, Opera, Spotify, Wallpaper Engine; no game process. About 40 minutes later (before t134Match) the foreground was "VoxelWars - Roblox Studio" and RobloxPlayerBeta 6564 still had no window (CPU 747.8 s, rising, with no game window; I did not touch it); no game process, no window in front. I did not recheck between those two points. No process or window touched, no OS mouse move, no display wake.
 - Client RenderStepped 15/s at play start (Claude in front); about 33.7 to 45/s from the C153 Rows run on (Studio in front). C133 and C152 ran at the 15/s stretch (their marks are time- or Heartbeat-based; every control failed first); C153 Rows ran at 45.0/s, Played at 33.7/s; C134 probes at 43.9 to 45.0/s.
 - No MCP timeout, no studio_id change (0623995e-...c4 throughout).
 - One call was refused by the permission classifier: a Client chunk of mine that used `require` on a game module (HubShowpieces.Debug) against session rule 3. It did not run; I did not retry it.
 - execute_luau resets the camera to Scriptable after calls; I restored Custom with task.delay in each Client chunk (needed for C123 Idle).
 - DevPlayLock set to "s12-reruns 1795019198" before play, cleared after play stopped; Edit read: nil. I took one metaGrant snapshot at the start and restored it (Gems 610, HubGold 39796) before C152; each later check restored itself (t130End, t133End, t152End, t153End, t134End: restored true, differences []).
 - End state proved in Edit: play stopped (Edit), scripts 155, digest 3143621453, DevPlayLock nil, no AgentHelpers, 0 CosFx_* and 0 CutsceneTrailWisp in Workspace and Terrain, no FxProbeRigs. Nothing saved or published. Time taken: over the 60-minute box.

VERDICT: NEEDS FIXES
