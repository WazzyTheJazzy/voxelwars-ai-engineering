=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox; live v686 = Drop 4.1.3 "The fair's people"), Drop 4.1.4 "Marmalade's rounds", step 3: the code (report 210)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/210-luau-scripter-cat-rounds.md
Architecture: reports/v2/206-experience-designer-cat-rounds.md (LUAU-SCRIPTER CONTRACT; issues #2, #3, #5, #7), art/board-cat/marks.json and index.html, architecture-v2-drop5.md GM decisions 50-59, 205c item 8a (#110), 207 observations 3 and 5; handoffs 209 (the cat's world) and 211 (CatHeart)
Mode: E cross-cutting
Task: Marmalade's server-clock rounds as a pure module (CatRules) drawn on each client (StallCat), Pip's walk and stroke in FairLife, the keys, buglist #110, 207 observation 5 and mirror drafts; client-only.

SCRIPTS CREATED:
- ReplicatedStorage.Shared.CatRules (ModuleScript, 1069 lines) — the cat's rounds as pure functions of time.
  - The clock: t = workspace:GetServerTimeNow() + Studio's DevCatOffset; n = floor(t / 75); u = t - 75n.
  - The draw: Random.new(Cat.Seed + n) picks the round by its CatRoutes weight, then pet = NextNumber() < PetChance, then the start 22 + NextNumber() * (62 - 22 - duration).
  - compile lays each round out as one timeline: Seat > Rise > HopDown > Walk / Stop (CatAct Sniff, Rub, Look, Wash) > HopUp > (Loaf > Stretch with Pip) > Settle > Seat.
  - poseAt(cycle, u) gives the state, act, place, yaw, stance, eyes and landings. pipAt gives Pip's beat. It also holds rotation and configProblems, which checks Shop.WindowSeconds % 75 and every key.
- StarterPlayer.StarterPlayerScripts.Client.StallCat (ModuleScript, 845 lines) — the drawn cat.
  - It clones Assets.People.Marmalade into Workspace.ClientFx.Cat.
  - Forward kinematics of his 8 parts goes out in one workspace:BulkMoveTo, by tier: Near (within Folk.NearStuds and on screen) every frame; Mid (off screen or out to Folk.FarStuds) once a second with still legs; Far nothing.
  - The overlays: the glance (Seat and Stop only, measured from the head's current frame), a blink every 8-14 s while watching, the tail flick and the local yield.
  - The events: the CatHeart pool, the bell on each landing, dust on floor landings.
  - It sets the hooks, reads DevCatOffset and DevCatForce (Studio only), keeps him seated under ReducedMotion, and hands Pip's beat to FairLife.
  - It stays out quietly when the template is missing, or with one warning when a mark or part is missing or the 4.1.3 cat is back at Hub.SeedStall.Marmalade.

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Client.FairLife (ModuleScript, 1482 -> 1533 lines) [surgical, 22 exact edits in three rounds]
  - The 4.1.3 cat is gone: findCat, poseCat, stepCat, the StallCat type, CAT_PATH and their state. No Hub.SeedStall.Marmalade reference is left.
  - keeperBusy() makes keeperWave skip. keeperHome() returns his feet and yaw for StallCat's lane.
  - keeperPet(beat) places him by PivotTo (only when he has moved), plays Folk.WalkAnimationId at Movement priority at speed / 6.7, and sets KeeperPet.
  - The stroke: Waist, Neck, LeftShoulder and LeftElbow are written in PreSimulation over the Animator's pose. It uses stepHead's base / written bookkeeping and skips EvaluationThrottled frames. On the lean in and out it passes the arm's Lift and Over turns.
- StarterPlayer.StarterPlayerScripts.Client.FolkTalk (ModuleScript, 1161 -> 1205 lines) [surgical] — #110.
  - New cardShowsFor(person).
  - close() lets Say hello back only once the card's leave has ended (Enabled false).
  - say() clears _currentRequested, and offer() holds the speaker off while their card still draws.
  - cardBox can measure at the Label's largest size. yieldHello hands that rect to ActionBubble.clearHelloFrom.
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 1500 -> 1525 lines) [surgical] — #110: a holder that is leaving is tracked as _leaving. New ActionBubble.clearHelloFrom(rect) hides it at once when it meets the card's rect.
- StarterPlayer.StarterPlayerScripts.FairClient (LocalScript, 389 -> 404 lines) [surgical]
  - CatRules added to SHARED_NAMES and "Cat" to CLIENT_FX_FOLDERS.
  - StallCat starts after FairLife, and StallCat.onRender runs after FairLife in the render list.
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 2308 -> 2554 lines) [surgical]
  - CatRoutes: lantern 5, cornyard 2, wash 3.
  - CatPoses (11 rows), CatGait, CatLook and CatRouteById (asserted unique).
  - Tags.CatMark, nine new Attributes and the cat's types.
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 709 -> 793 lines) [surgical]
  - New row Audio.CatBell.
  - The Cat block: the six 4.1.3 keys kept, the board's block, and the additions listed under INTERFACE CONTRACT.

REMOTES:
- None. This drop is client-only: no remote, no server script, no saved data, no schema change, no purchase or id touched.

INTERFACE CONTRACT:
- Attributes (local, written on change):
  - On Workspace.ClientFx.Cat.Marmalade, set by StallCat and read by the playtester:
    - CatState (string): Seat, Rise, HopDown, Walk, Stop, HopUp, Loaf, Stretch, Settle.
    - CatAct (string): "", Sniff, Rub, Look, Wash.
    - CatRoute (string): lantern, cornyard, wash.
    - CatCycle (number): n.
    - CatPet (boolean).
    - CatWatching (boolean): kept from 4.1.3, now on the clone.
    - CatTier (string): Near, Mid, Far.
  - KeeperPet (string: "", Going, Stroking, Back) on Workspace.Map.Hub.People.Keeper, set by FairLife.
  - Studio only, on Workspace.ClientFx.Cat, read by StallCat when RunService:IsStudio():
    - DevCatOffset (number): seconds added to the clock.
    - DevCatForce (string): tokens lantern, cornyard, wash and/or pet.
  - Tag CatMark: Attachments with a MarkId (string). World-builder's 21; StallCat reads them.
- Config keys:
  - Balance.Audio.CatBell = { id = 9113849445, volume = 0.12, speed = 1.6, regionEnd = 0.25, looped = false }. Volume 0 silences it.
  - Balance.Cat, kept: GlanceStuds 12, HeadTurnDegrees 60, WatchSeconds 4, LookAwaySeconds {3, 6}, TailSwingDegrees 12, TailRestSeconds {4, 8}.
  - Balance.Cat, the board's:
    - CycleSeconds 75, OutingWindow {22, 62}, Seed 4140, PetChance 0.5.
    - WalkStudsPerSecond 2.25, RubStudsPerSecond 1.2, StrideDegrees 28, LegStuds 0.8, TurnDegreesPerSecond 300, CornerStuds 0.6.
    - SitTiltDegrees 35, SitDropStuds 0.57, LoafDropStuds 0.6.
    - BlinkEverySeconds {8, 14}, BlinkSeconds 0.6, YieldStuds 1.6, YieldSideStuds 1.0.
    - HeartRiseStuds 1.2, HeartSeconds 1.2.
    - HopDown {Rise 0.35, Turn 0.3, Crouch 0.25, Air 0.42, Land 0.15, Lift 1.5}.
    - HopUp {Turn 0.3, Crouch 0.3, Air 0.5, Land 0.15, Lift 1.8}.
    - Pet {LieSeconds 0.5, StrokeSeconds 1.1, Strokes 3, StretchSeconds 1.0}.
    - Pip {WalkStudsPerSecond 3.5, TurnSeconds 0.35, and the stroke turns, refitted below}.
  - Balance.Cat, added by me (the board's prose turned into keys):
    - RubStrideDegrees 20, CornerMaxDegrees 45 (a corner sharper than this turns in place).
    - BellHearStuds 30, LandDust 2.
    - Pip.StartSeconds 0.2, Pip.StrokeReachSeconds 0.7.
  - Balance.Cat, from 211: HeartPopFrom 0.6, HeartsAtOnce 2, and HeartAboveStuds, which I tuned from 0.35 to 0.4.
  - Balance.Cat.Pip, new for the counter fix (Notes, item 4):
    - WalkFadeSeconds 0.2.
    - LiftLean 0.3, LiftShoulder {xzy -25, 0, 0}, LiftElbow {x 110}.
    - OverLean 0.65, OverShoulder {xzy 40, 0, 0}, OverElbow {x 110}.
  - Balance.Cat.Pip, the stroke turns refitted in play:
    - Waist yx {-18.7, -4.4} (board -13.3, -4.4); Neck yx {-14, -10} (the board's).
    - ShoulderStart xzy {46.9, 6.9, -8.6} (board 49.1, 10.7, -12.7).
    - ShoulderEnd xzy {69.2, 18.3, -33.8} (board 66.1, 25, -35.5).
    - ElbowStart x {72.2} (board 68.5); ElbowEnd x {32.9} (board 33).
  - Content:
    - CatRoutes: steps over MarkIds.
    - CatPoses: Stand, Sit, Crouch, LeapDown, Land, LeapUp, Loaf, Wash, Stretch, Sniff, Rub.
    - CatGait: leg offsets HL 0, FL 0.25, HR 0.5, FR 0.75; neckNod 2; tailLift -8; tailSway 6.
    - CatLook.furHex "#e8862c".
    - Tags.CatMark, plus the Attributes above.
  - Engineering constants stay named locals in UPPER_SNAKE, in the house style: SECOND, EVENT_LATE_SECONDS, PLACE_EPSILON, VIEW_RADIUS_STUDS and the like.
- Authority:
  - The server owns nothing here; every piece is cosmetic and local.
  - Every client draws the same cat at the same server time from Cat.Seed and the cycle number: no remote, no state, no catch-up.
  - The local yield is per client.

INSTANCES CREATED:
- None in Edit; the place holds no new non-script instance of mine.
- At runtime, on each client:
  - Workspace.ClientFx.Cat (Folder), made by FairClient's CLIENT_FX_FOLDERS.
  - Workspace.ClientFx.Cat.Marmalade (Model), StallCat's clone.
  - workspace.Terrain.CatHeartAnchor1 and CatHeartAnchor2 (Attachment), each holding a CatHeart clone.
  - The keeper's KeeperWalk Animation and its track (FairLife).
- Scratch, already removed: ServerStorage.D414ScripterDryRun (Folder). It was made and destroyed inside each Edit dry-run call, and none is left.
- ServerStorage attribute DevPlayLock: set for each of my nine play sessions and cleared in the next Edit call. It is nil now.

ASSETS USED:
- rbxassetid://9113849445 — "Coins Or Keys Jingle 5", already under verified in content/assets.json. It is Balance.Audio.CatBell, played by StallCat through Sfx.playAt on each landing (rolloff 30 studs). It ships only if Aiden likes it (decision 55): volume 0 silences it.

SCHEMA MODULE: N/A

FIXES APPLIED:
- #110 [MEDIUM] StarterPlayer.StarterPlayerScripts.Client.FolkTalk and Client.ActionBubble — Say hello is no longer drawn over the person's line card at either end. At the start it hides at once where it meets the card's footprint; at the end it comes back only once the card's leave has ended. The order is proven under Notes, item 6. — VERIFIED: both Sources are byte-identical to the drafts (djb2 2779888715 and 3243313750). The frame order was proven in code, not measured, because Studio never drew (issue #4).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - All eight Sources equal the drafts byte for byte (bytes and djb2 below), with --!strict on line 1 and the expected last line.
  - Place: 53 scripts (djb2 sum 102285578391) before, 55 (115529400607) now.
- [x] Remote cross-reference: no remote added or changed. remote-audit on a scratch mirror with the eight drafts: 0 findings (9 handlers, 10 callers).
- [x] Purchase-finished handlers untouched; ProcessReceipt assignments in place: 1 (ServerScriptService.Services.MonetizationService, unchanged)
- [x] Every handler: none was added. exploit-lint E1-E5: 0 findings.
- [x] DataStore: none touched. SCHEMA_VERSION = 3 (unchanged; schema-guard 0 findings).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved:
  - In Edit: 21 CatMark attachments; Assets.People.Marmalade (8 parts, PrimaryPart Body); Assets.Ui.CatHeart (BillboardGui, Enabled false); no ClientFx, heart anchor or legacy cat left in Edit.
  - In play: the clone with 8 parts, both heart anchors and every hook.
- [x] get_console_output clean: only the server's "PlayerData: mode Memory" line and Studio's own UIBlox FoundationProvider warnings.
- [x] Gates pre-checked:
  - StyLua --check and Selene (std roblox) are clean on all eight drafts.
  - `foreman.mjs mirror-gate` on a scratch copy of src-mirror with the eight drafts overlaid: MIRROR GATE PASSED, all six families at 0 findings (55 files). The copy was deleted. The real mirror and gate stay the Game Master's.

MIRROR DRAFTS:
Folder: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\ea123f95-0d02-4ebf-ab54-bd3a1f5b2c0e\scratchpad\d414\new\
Every draft is byte-identical to Studio's Source; Studio was checked against these numbers at the end.

| Draft | Studio path | Class | Bytes | djb2 |
|---|---|---|---|---|
| CatRules.luau | ReplicatedStorage.Shared.CatRules | ModuleScript (new) | 40879 | 2778274148 |
| StallCat.luau | StarterPlayer.StarterPlayerScripts.Client.StallCat | ModuleScript (new) | 30944 | 399725885 |
| FairLife.luau | StarterPlayer.StarterPlayerScripts.Client.FairLife | ModuleScript | 58396 | 526752568 |
| FolkTalk.luau | StarterPlayer.StarterPlayerScripts.Client.FolkTalk | ModuleScript | 46526 | 2779888715 |
| ActionBubble.luau | StarterPlayer.StarterPlayerScripts.Client.ActionBubble | ModuleScript | 58181 | 3243313750 |
| FairClient.luau | StarterPlayer.StarterPlayerScripts.FairClient (mirror: FairClient.client.luau) | LocalScript | 15789 | 3260247166 |
| Content.luau | ReplicatedStorage.Shared.Config.Content | ModuleScript | 91557 | 3848063940 |
| Balance.luau | ReplicatedStorage.Shared.Config.Balance | ModuleScript | 36648 | 4000302063 |

Before this run, Studio held (bytes / djb2):
- FairLife 55649 / 1465711261
- FolkTalk 44228 / 246938840
- ActionBubble 57082 / 174307115
- FairClient 15268 / 3647608799
- Content 81978 / 1564408059
- Balance 31884 / 493771945

Those equal today's committed src-mirror.

NOTES (the task's items, with the numbers):

Studio drew no frames in this run.
- In Edit, RenderStepped counted 0 frames in 1 s at every check.
- In play, the client had RenderStepped 0 and a 1x1 viewport.
- So the cat ran in the Mid tier throughout, FairClient's frame steps ran on Heartbeat, no capture was possible, and no ProximityPrompt or notice could start a line.

The nine play sessions (DevPlayLock values; each was cleared in the next Edit call):
- 1792645865: about 5.1 min (issue #6).
- 1792646297
- 1792646577
- 1792647437
- 1792648229
- 1792648475: 4.8 min.
- 1792649105
- 1792649611
- 1792649868
- No other agent's lock appeared at any check. Each DevCat* attribute I set in play was set and cleared in the same Client call.

1. CatRules checks and dry runs (Edit, fresh clones):
   - configProblems 0 and compile problems 0.
   - Outing lengths in seconds (plain / with Pip): lantern 19.46 / 27.40, cornyard 24.67 / 32.62, wash 11.92 / 19.86.
   - Over 1000 cycles: lantern 477, cornyard 221, wash 302 (the weights are 5 : 2 : 3); pet 492. Every outing falls inside u 22.01..62.00.
   - Continuity at 60 Hz over all six timelines: at most 0.372 studs per frame (the hop-down's fall), 7.8 degrees of yaw per frame (the 300 deg/s in-place turns, sine-eased), 8.7 degrees per joint (the leap) and 0.045 of drop. No pops.

2. StallCat in play:
   - Boot is clean: ModulesStarted 28. The clone is under Workspace.ClientFx.Cat with 8 parts.
   - The hooks read CatRoute lantern, CatState Seat, CatTier Mid and CatWatching false.
   - Both heart anchors exist (CatHeart Enabled false, MaxDistance 60), and the legacy cat is absent.
   - The drawn loaf head equals the Edit forward kinematics within 0.0005 studs.
   - Eyes: the engine accepts the runtime change. UsePartColor true with Color #e8862c reads back true, with Transparency 0, at 2.75 s (the first stroke). So the tint path is the one used; the Transparency 1 fallback is coded but not needed.
   - Hearts never spawned here, because they are Near only.
   - Not seen live (issue #3): the glance, blink, flick, yield, hearts, dust, the bell's sound and ReducedMotion.

3. FairClient: StallCat starts after FairLife, and its onRender runs after FairLife's.

4. FairLife and Pip:
   - Timeline from the cat's landing, measured in play. The cat lies down at 0.02 s and stands into the Stretch at 6.75.

     | Seconds | Pip | Cat |
     |---|---|---|
     | 0.22 | Going: turns and steps back in his Idle | lying (Loaf) |
     | 0.55-2.04 | walks the lane | |
     | 2.40 | Stroking: arrives at KEEPER_PET (-41.30, 4.19, 5.20), leans in | |
     | 2.74-6.04 | strokes; hearts would go up at 2.74, 3.84 and 4.94 | eyes shut |
     | 6.40 | Back | |
     | 6.75 | | stands and stretches |
     | 8.11 | | Settle |
     | 8.59 | home at his exact pivot (-41.50, 4.19, 0.00); KeeperPet "" | |
     | 8.76 | | Seat |

   - Walk track: speed 3.5 / 6.7 = 0.52.
   - The stroke: 240 frames, 0 EvaluationThrottled, the shoulder written every frame. Forward kinematics against his live hand: 0.0000.
   - keeperBusy() pauses his wave, and his lines still play.
   - Things it must not break:
     - Badge: FolkBadge on his Head, StudsOffset 2.1, Enabled.
     - ShopPrompt: on the Counter, Enabled.
     - StrawHat: drifts 0.0000 from his head while he walks and strokes.
     - Halloween CostumeHat: parked in ServerStorage.SeasonParked until Mon 26 Oct. It shares the StrawHat's HatAttachment frame.
     - Say hello and the TalkPrompt: none exist on Pip (issue #2).
   - Stroke poses, checked in play. Palm = LeftHand * (0, -0.2, 0); the back's line runs from A (-39.32, 5.0, 4.64) to B (-39.32, 5.0, 5.44); frames are at full lean, lag-corrected.

     | Poses | Worst at A | Worst at B | Mid-stroke off the line | Palm height over the back |
     |---|---|---|---|---|
     | The board's | 0.122 | 0.171 | 0.155 | -0.076..+0.048 |
     | Fitted (session 3) | 0.076 | 0.081 | 0.054 | -0.006..+0.051 |
     | Fitted, final code (session 9, 199 frames) | 0.082 | 0.072 | 0.061 | -0.005..+0.054 |

   - Clearances with the fitted poses, voxel-exact over 20 stroke frames:

     | Piece | Nearest the cat | The board said |
     |---|---|---|
     | StrawHat | 0.52 | 0.64 |
     | Halloween CostumeHat | 0.40 | 0.45 |
     | His Head | 0.12 from the cat's back | |
     | UpperTorso | 0.42 | body 0.32 |

     Nothing touches.
   - The Counter (each arm part's box sampled at 26 points against the Counter part; Pip's Idle hands hang 2.41 studs out from his centre).
     - The first build:
       - The stroke's straight lean blend put his left hand 0.51 into the counter at lean of about 0.55, in and out.
       - The walk's arm swing in the turn-steps went up to 0.99 (right hand, coming back) and 0.75 (left hand, going).
     - Now:
       - The lean blend passes Lift (arm back 25 degrees, elbow 110) then Over (arm forward 40 degrees, elbow 110) before A. It clears the counter except the left forearm resting 0.04 on its edge at A and B, as the poses themselves do.
       - The steps run in his Idle, since CatRules.pipAt gives speed 0 there.
       - The walk is let go Pip.WalkFadeSeconds before each lane end, so its weight is at most 0.08 while he steps (it was 0.92).
     - What is left comes from the lane's distance, not the motion (issue #1): 0.16 to 0.22 along the lane, and 0.31 and 0.46 as he turns in his Idle at its ends.

5. Keys: as under INTERFACE CONTRACT.

6. Buglist #110, proven by frame order, not drawn (Studio never drew).
   - A line's start:
     - say() enables the card from talkTo, which handles the player's tap before the frame's render steps, or from FolkTalk.onSecond. onSecond runs on Heartbeat, so the card is first drawn after the next render steps.
     - In that render pass, ActionBubble.onRender runs first (FairClient's render list). offer() returns nil for the speaking person (best == _current or cardShowsFor), so leaveHello starts the holder's leave and marks it _leaving.
     - Then FolkTalk.onRender runs yieldHello. It measures the card's footprint at its Label's largest (the first frame may still hold the last line's size), and ActionBubble.clearHelloFrom hides the leaving holder at once if their rects meet.
     - Both run before the frame is drawn, so no drawn frame shows both: 0 frames, where 205c measured the 0.27 s leave.
   - A line's end:
     - close() starts the card's leave, but _currentRequested stays set until that leave's Completed sets Enabled false.
     - offer() keeps the speaker out while cardShowsFor(person).
     - The holder can only pop back in a later ActionBubble pass, after Enabled false: 0 frames, where 205c measured the card's 0.19 s leave.
   - Scope: Say hello for the person who is speaking, which is 205c item 8a. A Say hello focused on a different, nearer person while someone else speaks is unchanged.

7. 207 observation 5 is confirmed, and nothing was changed.
   - A tap while another person's card shows reaches talkTo with _current set, so it gets no line key.
   - It runs FairFolk.turnToward(person, root, Folk.GlanceSeconds), then FairFolk.play(person, EMOTE_WAVE). A standing person waves; a walker answers with its head and never waves (decision 31).
   - 205c press 3 saw this path live: the Wave started on Fairgoer4 in the press's frame and lasted 2.09 s.

8. Drafts: as under MIRROR DRAFTS.

211 #2, the heart's height on the new cat (HeartAboveStuds 0.35 -> 0.4)
- Checked on the drawn loaf head, centre (-38.894, 5.734, 4.168), and the Head's voxels from Marmalade_Walk.json.
- The ear tips: left 6.539 and right 6.379, each 0.6 studs to the side of the heart's column. Under the column the head tops out at 6.289.
- With 0.35 the heart's tip started at 6.529, 0.010 under the left ear tip. With 0.4 it starts at 6.579, 0.04 over the ear tips and 0.29 over the head under it.
- The top of the rise: 7.989 at the end of the opaque half, 8.256 at 1.0 s (56% opaque) and 8.289 at the end (0%).
- Pip's plate anchor while he strokes sits at 8.221..8.282. That is FolkBadge: 150 x 62 px, SizeOffset 0.5, the Plate's bottom 4 px over its anchor.
- Modelled on an 844 x 390 phone from the CustomerMark (zoom 10, 12.5 and 18; pitch 10, 20 and 30 degrees), the heart's top stays under the plate. The gap is +0.2..+12.4 px at the fade's end and +6.6..+18.7 px while it is opaque.
- 0.45 would meet 211's "about 0.1 over his ears" (+0.09), but in the closest, flattest view (zoom 10, pitch 10) the heart would cross the plate by up to 0.9 px.

207 observation 4 (the right pillar)
- From the CustomerMark looking at the counter (zoom 10 to 18, pitch 20), rays to 0.5..2.5 studs over CAT_SEAT and CAT_LOAF hit nothing.
- I could not reproduce 207's capture-5 camera, so this is for the look pass.

ISSUES:
#1 [LOW]: Pip's arms still reach into the Counter along his lane and at its ends
Location: Workspace.Map.Hub.WestYard.KEEPER_LANE_HOME and KEEPER_LANE_END (Attachments at x -42.10; art/board-cat/marks.json)
Expected: "his arm never enters the counter" (206, task 4)   Actual: the lane runs 2.10 studs behind the Counter's back face (x -40.00), but his voxel arms reach 2.41 studs sideways from his pivot. In session 9 his counter-side hand and forearm sat up to 0.22 inside the Counter along the lane. As he turns in his Idle at its ends they sat 0.31 inside (left hand, going) and 0.46 (right hand, coming back). The code's own clips are gone (Notes, item 4).
Impact: his hands sit below the counter's top (y 4.0), so from the shop side they are hidden behind the counter. They show only from behind or beside the stall.
Fix: experience-designer and world-builder — move both KEEPER_LANE marks back to x -42.6, keeping z 0 and 5.2, in marks.json and in Studio. That leaves 0.19 studs clear at his 2.41 reach. His two counter steps then become 1.1 and 1.3 studs over Pip.TurnSeconds 0.35 in his Idle; if the look pass finds that glide quick, raise Pip.TurnSeconds (one Balance value, and CatRules derives every time from it). Then luau-scripter re-runs this report's arm sampler.

#2 [LOW]: The contract's Say hello and TalkPrompt on Pip do not exist
Location: 206 LUAU-SCRIPTER CONTRACT, Pip's "must not break" list; task 4
Expected: a client-made TalkPrompt on his root, and Say hello paused during his beat   Actual: FolkTalk's speakers are FairFolk.people(). FairLife keeps the host and the keeper and never releases them (FairLife.release). So Pip carries no TalkPrompt and Say hello never offers him. In play there is no ProximityPrompt under the keeper, and HelloFor is '' at the pet spot. keeperBusy() pauses his wave; his lines still play.
Impact: none for players; one wrong line in the spec.
Fix: experience-designer — correct the contract's list. No code.

#3 [MEDIUM]: The Near-tier cat has not run on a drawn viewport
Location: Client.StallCat (Near tier: the per-frame BulkMoveTo, glance, blink, tail flick, local yield, hearts, DirtPuff, the bell's sound) and the ReducedMotion path
Expected: each one checked live   Actual: Studio drew 0 frames in all nine sessions, so the cat ran in the Mid tier only. These paths are checked by reading the code and by Edit forward kinematics, and ReducedMotion was not toggled.
Impact: an untested path could misbehave where players actually see him.
Fix: roblox-playtester, with a drawn viewport, should check:
- CatTier is "Near" at the counter.
- At most 2 CatHeart are Enabled. StudsOffsetWorldSpace.Y goes 0 to 1.2 and Heart.GroupTransparency 0 to 1 over 1.2 s, and the heart's tip starts 0.04 or more over his ear tips.
- CatWatching is true only in Seat or Stop, and he blinks while watching.
- The bell sounds on each landing, and dust shows on the floor landings.
- Under ReducedMotion he sits still and KeeperPet stays "".

#4 [LOW]: #110 is proven by frame order, not measured
Location: Client.FolkTalk and Client.ActionBubble
Expected: 0 frames measured with 205c's K.geo sampler   Actual: there was no drawn viewport, so no line could start in play.
Impact: none known; the order argument is in Notes, item 6.
Fix: roblox-playtester — run 205c's K.geo pass with a drawn viewport, at both ends of a line, for TagHello and HelloFloat.

#5 [LOW]: CatBell plays in Sfx's "Moments" group
Location: Client.Sfx GROUP_OF has no CatBell row, so it gets DEFAULT_GROUP "Moments"
Expected: a world sound in the World group (a judgement call)   Actual: it follows the Moments group's volume.
Impact: the bell's loudness moves with the moments mix.
Fix: experience-designer decides. If wanted, luau-scripter adds one row (CatBell = "World") to Sfx.GROUP_OF. Decision 55's audition still decides whether it ships.

#6 [LOW]: Play session 1 ran about 5.1 minutes
Location: DevPlayLock "luau-scripter 1792645865"
Expected: at most 5 minutes   Actual: it stopped near 1792646170. Session 6 held the lock 4.8 minutes; the rest held it 0.7 to 3.4 minutes, from set to clear.
Impact: none seen; no other agent's lock appeared at any check.
Fix: none; this is a disclosure.

WAITING ON AIDEN:
- None. The CatBell audition (decision 55) is already the Game Master's, and volume 0 silences it.

TOTAL: 8 scripts (2 new, 6 changed), 9928 lines in their final Sources (+2379 net: 1914 new in CatRules and StallCat, +465 across the six changed)
READY FOR REVIEW
