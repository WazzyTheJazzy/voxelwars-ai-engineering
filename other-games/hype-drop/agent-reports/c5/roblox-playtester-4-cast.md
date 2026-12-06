=== PLAYTEST REPORT ===

Cycle: 5 (HYPE DROP), playtester run 4 (story cast actors)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c5/roblox-playtester-4-cast.md (NOT written by me; the Game Master files this text there, as the task said)
Architecture: T-Interactive/games/drop/reports/c5/roblox-architect-cast-actors.md (addendum, read in full) over reports/c4/roblox-architect-story.md, with the overrides of reports/c5/world-builder-6-cast-fit.md sections 3-4 (facing 180, visorFront, DeckLeft/DeckRight z -29.5, three shots retuned). Also read: luau-scripter-s7, luau-reviewer-5a, import-cast, c4 roblox-playtester-3 (+ its Test 7 re-run addendum).
Task: structural QA of the cast-actor build (HOOPLA and KNOX as Meshy rigs with 6 published moves; 8 scripts changed): Tests 1-3, 5, 8 as regression; Tests 4, 6, 7 in depth; reviewer drills (b) and (d).
Foreman gate: PASS (0 findings in every gate; reports/c5/gate.json: 36/36 scripts, mirror complete, 0 blocking). Nothing to file as issue #1.
Change scope: CODE — client modules and config only (Content, Assets, Balance, AnimSync, ClientState, StoryCast, Showtime, Main); no server service, remote, schema or Workspace change; client-local marks and shots.

MANIFEST: 36 scripts (8 changed), 10 remotes (unchanged), 3 zones (+ Assets.Story 4 props, Assets.Rigs 3), 6 tags (none new), 31 Balance.Story keys (+4 new, RigYawOffset removed), 5 GUIs (unchanged), part budget 900 (addendum client worst 712; hard 3,000)
- SCRIPTS EXPECTED (changed, all `--!strict`): Content 3,300+ lines (heavy), Showtime 3,900+ (heavy), ClientState 2,900+ (heavy), Balance 900+ (heavy), StoryCast 889 (heavy), AnimSync 694 (heavy), Main 1,400+ (heavy), Assets 289 (light, 15+). The other 28 are unchanged from c4.
- REMOTES EXPECTED: the 10 RemoteEvents of c4, none touched.
- ZONES / PATH: Workspace.Map = Arena, Wings, Booths (spawn Arena.SpawnLocation (0,0.5,0)). Client-local cast marks: WingLeft (-10.5,4,-28, yaw 90), DeckLeft (-5.6,4,-29.5), DeckRight (5.6,4,-29.5), PitCheer (0,0,-15.3). Story spans: P1 to P3 (Prologue), then C1_1 to C1_3 (Chapter 1) to the Club anthem.
- TAGS: Booth 8, CrowdFan 144, CrowdField 32, CameraPoint 9, AgentMarker 8, HeadlineScreen 1 (none new).
- CONFIG KEYS: Balance.Story ActFadeSeconds 0.25, ActNoRestFadeSeconds 0.6, TalkMinSeconds 1.5, MoveLogEntries 24 (RigYawOffset gone); Content ActorStates 8, ActorClips 12, Anims +6, StoryMarks +2, Shots +1 retuned 2, Cast actor facing/visorDrop/visorWidth/visorFront; Assets.Animations +6 ids.
- UI: TapGui, DropGui, ShowGui, TitleGui (+ YouTag billboard); no UI change. New run-time only: LoopVisor BillboardGui (Frame + UICorner).
- BUDGETS: parts 900; Low caps: lights 10, animators with playing tracks 8, GraphicsTexture 160 MB; emitters 20 each / 80 combined (defaults).
- SERVER CREATES AT BOOT: ServerStorage.DevHooks, RS attributes (ServerMode, SetState, ...), leaderstats; client-local Booth<n>.ClientFx.Story_* actors.

Test 1. Game Structure:        PASS
   36 game scripts, 1,308,225 B = the figure given and the mirror's file sizes (AnimSync 23,692, ClientState 101,191, StoryCast 32,224, Showtime 125,722 equal src-mirror): Script 1 (Main), LocalScript 1 (DropClient), ModuleScript 34, plus ServerStorage.AgentHelpers (2 modules, intentional; must be uninstalled before staging). ReplicatedStorage.Remotes holds 10 RemoteEvents. Config has Balance, Content, Products, Assets. Assets.Rigs = Volt, Hoopla, Knox; Assets.Story 4 props. Each new rig: Root (Part, anchored, PrimaryPart), Body (MeshPart; Hoopla 91216174008814, Knox 127409644980086 = the imported ids), AnimationController > Animator, InitialPoses, AnimSaves, 23 Bones with Volt's names and order (Head and headfront present), 0 scripts; extents 6.50 and 7.21 (they include the 1x1x1 Root, so the mesh tops are 6.0 and 6.706). StarterGui: TapGui, DropGui, ShowGui, TitleGui, YouTag. Map = Arena, Wings, Booths. SpawnLocation Map.Arena.SpawnLocation (0,0.5,0), CanCollide, floor Arena.Floor. ServerStorage: RBX_ANIMSAVES, Templates, AuthoringRigs, AgentHelpers; no DevHooks or ClientFx in Edit.

Test 2. Scripts Substance:     PASS
   Every script `--!strict`; 0 NEAR-EMPTY; 0 TODO/FIXME; 0 bare wait( / spawn( / delay( / loadstring (crude scan over all 36). Three PLACEHOLDER hits (Content, ClientState, Notify) are the c4 template-token constants. Lines: Content 3,329 (was 2,940), Showtime 3,949, ClientState 2,948, Main 1,438, Balance 913, StoryCast 889 (was 542), AnimSync 694, Assets 289. Class vs location correct. No script, instance or property was edited by me.

Test 3. RemoteEvents:          PASS
   Unchanged. All 10 have the same handler and caller sets as c4 (Rhythm_TapBatch, Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow, Boost_Use, Mode_Choose, Story_Begin, Story_SceneDone each with a server handler and a client caller; Ui_Notify server to client, 8 server senders, Notify/Hud/Showtime/ClientState receivers). None of the 8 changed scripts holds a remote handler; the gate's remote-audit reads 9 handlers, 11 callers, 0 findings. Runtime: Settings_Set(2,2), (1,2), (1,0) and Mode_Choose(1,0) all took effect (attributes read back).

Test 4. World/Spatial/Path:    PASS
   Marks (Content, fresh require in play): WingLeft (-10.5,4,-28) yaw 90, PitCheer (0,0,-15.3) yaw 0, DeckLeft (-5.6,4,-29.5), DeckRight (5.6,4,-29.5), PitFront unchanged (z -15.3, yaw 180). Edit raycasts, all 8 booths, 5 marks: floor Y exactly the mark Y at the centre and at all four +-1.9 footprint corners (4.00 on Arena.StageDeck, 0.00 in the pit), 0 visible parts inside any 3.8 x 7.2 x 3.8 standing volume. Booth4 DeckBody z -26..-23, x -16..-8: the DeckLeft/DeckRight centres are 3.5 studs behind its edge (world-builder's swept-arm numbers, 1.2 or more, are theirs; I did not re-sweep). Geometric judgment for the marks, observed for the rest.
   Facing (play, Head vs headfront bone world Z, 4 Hz, 1,491 records): HOOPLA at DeckLeft 0.33 to 0.56 once settled (-0.02 only in the first 0.2 s of the WingLeft to DeckLeft turn); KNOX 0.39 to 0.66 always; PIP at PitCheer 0.23 to 0.40 and at DeckRight 0.34 to 0.40 once turned. All face the camera. Body MeshIds: Story_hoopla 91216174008814 = Rigs.Hoopla, Story_knox 127409644980086 = Rigs.Knox; neither equals any Crowd.FanRig Body (94594142088397, which is PIP's).
   Framing (Head-bone screen y / x on a 1578x824 viewport; band .25-.45 expected): HooplaClose y .38-.39, x .49-.50; KnoxClose y .38-.40 in C1_1 and C1_2, x .50-.52; StoryWide HOOPLA .38 (x .44), KNOX .36 (x .56), PIP at DeckRight (P3) .41, PIP at PitCheer .56 (not a hero, above .70); C1_3 StoryWide the same (.38/.36/.56); GarageTV shot: HOOPLA off screen, PIP in the pit, no actor at DeckRight (as the architect required); C1_3 freed KNOX in KnoxClose y .32-.64 (mean .39; hop and dance, eased camera). Capture (StoryWide, C1_3 at 24+ s): HOOPLA left and KNOX right face the camera, heads at about .35, no visor on the freed KNOX. Issue #1 notes TowerClose.
   Visors (KNOX looped, 23 samples at 10 Hz, C1_3 0-2.6 s under Reduced Motion; the same build path as C1_1/C1_2): BillboardGui LoopVisor on Body, Size {1,0},{0.25,0}, StudsOffset (0,0,1.2) camera-space, effective centre 5.85-5.91 studs above the feet (measured eye line 5.92), LightInfluence 0, AlwaysOnTop false, children Frame Band + UICorner. Capture in C1_1 (TowerClose) shows the cyan band across his eyes. HOOPLA's visor is never built (no scene loops him); his row 1.25 / 1.1 / 1.2 equals run 6's measurement.
   Critical path: Prologue and Chapter 1 both ran to the end with no UI click (see below): StoryCleared 1, then 2, Record_bringbackthedrop and Record_everybodysonthelist set.

Test 5. UI Structure:          PASS
   Unchanged: TapGui (1 button), DropGui (42), ShowGui (1), TitleGui (11), YouTag. 0 TextBoxes in StarterGui. The only new UI is the run-time LoopVisor (Frame + UICorner, no text). No free-text remote exists. Kid safety: no breach; the moves seen were open-palm talk, hype overhead, gasp, a finger-wag block by the freed KNOX only, and a fists-up yes; no actor touched another and no looped actor moved.

Test 6. Tags/Config Wiring:    PASS
   Fresh require in a play Server (the Edit VM's require is stale, known gotcha): counts ActorStates 8, ActorClips 12, Anims 32, StoryMarks 9, Shots 16, Cast 10, Scenes 9, Chapters 5. Cast rows equal the overrides (hoopla Rigs/Hoopla facing 180, visor 1.25 / 1.1 / 1.2; knox Rigs/Knox facing 180, 0.8 / 1.0 / 1.2; pip FanRig_B 0.85 SunsetOrange facing 180; props facing 0). All 66 actor and shot scene steps equal the addendum tables (P2, P3, C1_1, C1_2 and C1_3 re-places, C1_3 hoopla idle at 23.6 and gasp at 24.4). ActorStates: all 8 kinds right, every fallback key exists. ActorClips: all 12 have a speaker with an actor asset, a valid state and key. The 6 Anims rows equal the addendum (beatsPerLoop 1, looped false, Action, rmKey as listed). Assets.Animations holds exactly the 6 published ids (Hoopla_Talk 121400055266415, Hoopla_Gasp 126774037730998, Hoopla_Hype 134121348724829, Knox_Block 105144906381429, Knox_Talk 87832088869712, Knox_Yes 97484469602842); every Anims key has a full rbxassetid literal and no Assets key lacks an Anims row. All 6 ids and the two mesh ids are in content/assets.json (verified + detail). Balance.Story: 31 keys, 0 unread; the 4 new keys are read by StoryCast; RigYawOffset has no reader (comment only). The 8 test-hook names are in Content.Attributes and are read only by StoryCast writers (no gameplay reader). Move log in play: `knox:block:Knox_Block`, `knox:yes:Knox_Yes`, `hoopla:gasp:Hoopla_Gasp`, `knox:talk:Knox_Talk` in that order after C1_3. Dead rows: issue #2 (LOW). Tags: 6 applied, 0 phantom, AgentMarker helper-read as in c4.

Test 7. Performance/Content:   PASS
   Method as c4's re-run: effects Low (Settings_Set(2,2), Set_effects read 2), a Client sampler once a second over Workspace + PlayerGui, one 14-minute story session (Mode Story 1, AutoGroove, Prologue, Venue 2 + Chapter 2 begin, to the Club anthem's end), then a second session (arena, Showcase). Animators with playing tracks (cap 8):
   - arena on Low: 7 steady (6 near + DJ); 8 for 2 samples at the first boss Gap (VOLT on the wall); the 13 in the first 6 s is the Medium default before my Low setting landed at 5.9 s (not a Low reading).
   - P1 7 (34 of 34), groove track 1 rig 7, P2 0-4.6 s 7, P2 4.6-26 s (2 rigs) 7 (21 of 21), groove track (2 rigs) 7, P3 7 (27 of 27), bounce anthem 3-7.
   - C1_1 0-22 s (3 rigs) 7 (22 of 22); 22-31 s (VOLT on the wall) 7 and 8 (4 samples of 8 at +1..+4 s); 30.8-35 s (2 rigs) 7.
   - C1_2 7 steady, 8 at 9.6-18.4 s (VoltWall); C1_3 0-15.4 s 7, 8 while VOLT is on the wall 16-24 s, one 8 at 23.6-24.0 s (the 3rd rig enters under the wall), then 7 for all 11 samples after 24 s; Club anthem (3 rigs) 4-7.
   - Nothing above 8 on Low; peaks of 8 only with VOLT on the wall, as the addendum's table. Menus after the chapters 7.
   - Showcase(true) on Low, booth 4 (14 samples): 7 every sample; StoryRigs 0, 0 Story_ children.
   StoryRigs: 1 in P1, 2 from P2 4.6 s to the end of the Prologue, 3 in C1_1 0-30.8 s then 2, 2 through C1_2, 3 from C1_3 23.6 s, 0 at every menu; never above 3 and never more than 2 during a drop or free goal track.
   GraphicsTexture 83.5-83.6 MB of 160 in every window (issue #3), GraphicsMeshParts 8.1 MB. Parts (client Workspace BaseParts): arena 385, Prologue and Chapter 1 windows 388-398, one transient 415 in P2's first 4.6 s, Showcase 639 (Map 618, server 588; back to 340 after Showcase(false)); budget 900. Edit: 341 BaseParts (340 Map + Terrain), 0 unanchored, 91-MeshPart scene unchanged. Showcase on Low: lights 5 (cap 10, not sampled in the story windows), emitters 16 enabled, combined Rate 28 of 80, max Rate 9 of 20; AssetAudit "ok", LightFloor "ok". Bad asset ids: 0 real (StarterGui.ShowGui.VsCard.YouFace.Image is the run-time headshot slot, as c4). No actor was without a playing track in any 4 Hz sample (no A-pose run); the one bind-pose frame at spawn is rule M9's design.

Test 8. Server Boots Clean:    PASS
   Session 1 (fresh Memory profile): get_studio_state Server + Client; boot chunk (12 paths incl. Assets.Rigs.Hoopla, Assets.Rigs.Knox, ServerStorage.DevHooks): 12 found, 0 missing; Remotes 10; ServerMode Arena, SetState Playing, DataState Ready, booth 4 claimed by default. Session 2 boot chunk (after 5 s): 8 of 8 found, 0 missing. Console read after boot, after the full story run (Prologue, Chapter 1, Reduced Motion replay) and after session 2: only Main's stand-in anthem note, PlayerData Memory, DropClient PlayerModule, and one Showtime VoltPlan print. 0 errors; no "attempt to", "not a valid member", "Infinite yield" or "Requested module" line; no StoryCast, AnimSync, Showtime or Content line; Main no longer lists unpublished ids or a missing Animator. Rendering: RenderStepped read 0 at the first play start; one click on Studio's title bar (computer-use, the documented fix, the grant already existed) restored 60 per second without restarting play. Both play sessions stopped; get_studio_state: Edit only. Edit re-check: 341 BaseParts, 36 scripts / 1,308,225 B, ServerStorage unchanged, DevHooks gone, Booth4 has no ClientFx, Remotes 10, Workspace children 3.

DRILLS FROM REVIEW 5a
(b) Knox_Talk under Reduced Motion at C1_3:7 (Settings_Set(1,2), Scene C1_3): PASS. By track identity at 629.9 s: the Knox_Talk track (Speed 1.0, a separate track beside Rival_Groove) has WeightTarget 0.50 (WeightCurrent 0.07, 0.30, then 0.50 for 27 samples; fading out to target 0.00). The held-pose track (Knox_Talk at 0.2, Speed 0, weight 1.00) exists only in the looped 0-2.6 s, which explains the scripter's 1.00 (same Animation name). Same run: Knox_Block and Knox_Yes tracks WeightTarget 0.50, Rival_Groove 0.50 (speed 0.9); `hoopla:gasp:Hoopla_Talk`; knox:talk logged at C1_3:7; Story_knox pivot Y 4.0000 min and max for the whole scene (no nod, no hop).
(d) Prologue cleared, then Chapter 1 from the menu: PASS. After the Prologue clear (208.8 s) StoryRigs 0 and TitleState Menu; the samples at 237, 243 and 244 s read Booth4.ClientFx with no Story_* child; then Chapter(name, 2, true) started C1_1 at 244.6 s and the first sample of C1_1 already shows Story_pip at PitCheer (first record dz 0.40), Story_knox at DeckRight (still, Knox_Talk held, visor), Story_hoopla at DeckLeft, TowerBack. PIP never slid from DeckRight.
(c) skip during a move: NOT RUN. It needs a click on SkipButton (input simulation, computer-player's); I did not do it, and it was not in the task.

WALKTHROUGH CHECKS (all in play, effects Low; the sampler logged each event with its time)
- P1: Story_pip only (plus tarp, streetspeaker), StoryRigs 1. P2:2 (4.8 s): Story_hoopla Rigs.Hoopla at DeckLeft, log `hoopla:idle:Rival_Groove; hoopla:gasp:Hoopla_Gasp`, no hoopla:talk; P2:3: `hoopla:hype:Hoopla_Hype` at the same instant; P2:6: Story_pip at DeckRight, StoryRigs 2.
- P3: P3:1 hype; P3:2, :3, :4 `hoopla:talk:Hoopla_Talk` each at its line's instant; P3:5 no new entry; P3:6 hype; no pip:talk anywhere. Prologue cleared (StoryCleared 1).
- C1_1: knox state still, `knox:still:Knox_Talk`, LoopVisor; C1_1:1 hoopla talk; C1_1:2 (KNOX looped) no knox entry; C1_1:4 and :5 hoopla talk; HOOPLA leaves at 30.8 s (StoryRigs 2). C1_2: tower and PIP at PitCheer present, no knox move entry.
- C1_3: 2.6 s `knox:dance:Rival_Groove` (visor off); C1_3:1 block, C1_3:2 yes, no knox talk on either; HOOPLA spawns at 23.6 s (StoryRigs 3), C1_3:6 `hoopla:gasp:Hoopla_Gasp`, C1_3:7 `knox:talk:Knox_Talk`.
- Club anthem: StoryRigs 3, animators at most 7; chapter cleared (server: StoryCleared 2, Record_everybodysonthelist 1793118107, StoryState "no session"); at the menu ClientFx empty.
- Arena regression (session 2): Mode_Choose(1,0) gave BoothIndex 4, AwaitingMode false, ServerMode Arena, TitleState Hidden, DropGui on; Showcase on Low as above.
Transports used (none is a UI click): DevHooks Mode, AutoGroove, Venue, Chapter, Scene, StoryState, Showcase, AssetAudit, LightFloor; Client FireServer Settings_Set and Mode_Choose(1,0) (in place of the ArenaButton click); the Prologue's P0 Cold Open ran its own timeline, Story was entered through DevHooks Mode from the arena, not the StoryButton. Not run by me: Skip, title buttons, Tour Log replay, real-client reconnect.

STATS:
- Parts: 341 BaseParts in Edit (340 Map + Terrain) / 900; client runtime max 415 (transient), 398 in Chapter 1, Showcase 639 (Map 618)
- Scripts: 36 (Script 1, LocalScript 1, ModuleScript 34) + 2 AgentHelpers modules
- Remotes: 10 found / 10 expected
- Zones: 3 found / 3 expected (+ Assets.Story 4/4, Assets.Rigs 3/3)
- Tags: 6 applied, 0 orphan (AgentMarker is helper-read by design), 0 phantom
- Sounds: 0 in Edit Workspace (25 runtime gear sounds in Showcase)   Emitters: 0 in Edit; Showcase on Low 16 enabled, combined Rate 28 / 80, max Rate 9 / 20   Bad asset ids: 0 (1 flagged: ShowGui.VsCard.YouFace.Image, a run-time slot)
- Console at boot: 0 errors, 0 warnings (3 known notices + 1 VoltPlan print)
- Studio calls used: about 80 Studio MCP calls (over the 25-40 default: two play sessions, the config audits, the sampler polls) plus 3 computer-use calls (list, screenshot, one title-bar click)

ISSUES FOUND: 4

#1 [LOW]: TowerClose shows KNOX's head behind the Dialogue panel
Location: ReplicatedStorage.Shared.Config.Content Shots TowerClose (eye {2,12,-18}, look {10,13.1,-39}, fov 45) with Story_knox at DeckRight (5.6,4,-29.5); scenes C1_1 13.0-22.0 s and C1_3 0-2.4 s
Expected: nothing important below .70 (the Dialogue panel spans y .70-.905, x .03-.77)   Actual: KNOX's Head bone at screen y .49-.82 (mean .80) and x .46-.49 in C1_1, .81-.82 in C1_3; the capture shows his face and visor ghosted through the panel
Impact: cosmetic; the tower, the shot's hero, is not covered
Fix: world-builder — optional: retune TowerClose's look y so KNOX's head leaves the lower band, or accept it as it is (architect's call)

#2 [LOW]: ActorClips rows hoopla/dance and hoopla/still are reached by no scene
Location: ReplicatedStorage.Shared.Config.Content ActorClips (hoopla, dance) and (hoopla, still)
Expected: no dead rows   Actual: HOOPLA is never freed or looped by any scene step, so only his idle, talk, gasp and hype rows ran. The two rows are as the addendum lists them and are reachable by code (free, loop, rule M1 stand-in)
Impact: none; dormant rows
Fix: architect — keep them (parity with KNOX, ready for a later scene) or drop them in a later pass

#3 [LOW]: GraphicsTexture on Low is 16 MB above the c4 baseline before any rig is on stage
Location: client GraphicsTexture, effects Low (arena, story windows, Showcase)
Expected: the addendum's about 67 to about 92 MB with the two new rigs on stage   Actual: 83.5 MB in the arena before the story, 83.5-83.6 MB in every Prologue and Chapter 1 window (rigs on stage or not) and 83.6 MB in Showcase; c4's arena was 67.2 MB. Cause not isolated (the rigs' textures look preloaded at boot; not verified)
Impact: none; 52% of the 160 MB cap
Fix: none — record 83.6 MB as the new Low baseline

#4 [LOW]: the addendum says the rig templates have 24 bones; they have 23
Location: T-Interactive/games/drop/reports/c5/roblox-architect-cast-actors.md, Feature Scope "Precondition"
Expected: 24 bones   Actual: 23 Bone instances on Rigs.Hoopla, Rigs.Knox and Rigs.Volt, same names and order; Head and headfront present
Impact: none (document only)
Fix: architect — correct the line so a rebuild from the text is not wrong

Carried, not re-counted: reviewer LOW #1 (a scene-authored "talk" step is not explicit; static, no scene has one), scripter LOW #2 (CrowdFx fan visors still use the old placement; not tested), scripter LOW #3 (Story_streetspeaker stays on stage from P1 through P3, observed again in the Prologue samples).

WAITING ON AIDEN:
- None new. Already open and unchanged: studio_ui, save the music game place (Rigs.Hoopla, Rigs.Knox, the 6 moves and the 8 changed Sources exist only in the open session until it is saved).

VERDICT: PASS
