=== SCRIPTER REPORT ===
Cycle: 5 (HYPE DROP), run S7 (story cast actors)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351, GameId 10772403712)
Report path: T-Interactive/games/drop/reports/c5/luau-scripter-s7-cast-actors.md (returned here for the Game Master to file; I wrote no report file)
Architecture: T-Interactive/games/drop/reports/c5/roblox-architect-cast-actors.md, over reports/c4/roblox-architect-story.md, with the Game Master's Phase 2 overrides from reports/c5/world-builder-6-cast-fit.md (HIGH #1-#3) and reports/c5/import-cast.md (the 6 ids)
Mode: E cross-cutting (client and config, plus one optional server boot warning)
Task: addendum Build Order step 3 (3a-3f), then walkthrough steps 0-10 in Studio as the proof

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (one all-or-nothing commit; every Source read back by FNV and bytes):
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 2939 -> 3328 lines, fdb89568 -> cc0816f5) [rewrite of sections; rows append-only]
  - Types: CastActor gains facing, visorDrop?, visorWidth? and visorFront?; new ActorState and ActorClip types.
  - Values: Act* and State* entries.
  - Cast rows:
    - every row has `facing`;
    - hoopla and knox are now Rigs.Hoopla and Rigs.Knox, facing 180;
    - visor values: hoopla 1.25 / 1.1 / 1.2, knox 0.8 / 1.0 / 1.2;
    - PIP keeps facing 180.
  - New tables: ActorStates (8 rows) and ActorClips (12 rows), plus ActorStateById and ActorClipByCast.
  - Appended: 6 acting Anims rows; StoryMarks WingLeft and PitCheer; the HooplaClose shot.
  - Changed rows:
    - DeckLeft and DeckRight moved to z -29.5;
    - KnoxClose look {5.6, 8.4, -29.5};
    - HooplaClose look {-5.6, 7.2, -29.5};
    - StoryWide look {0, 2, -30}.
  - Scenes: P2, P3, C1_1, C1_2 and C1_3 steps as the addendum lists them; no scene's seconds changed.
  - Every load assert the addendum names, plus visorFront nil or >= 0.
  - 8 test-hook names in Attributes. No new Copy key.
- ReplicatedStorage.Shared.Config.Assets (279 -> 288, 4c08d7dc -> 6cfcda2a) [surgical]: the 6 published animation ids and an updated header.
- ReplicatedStorage.Shared.Config.Balance (907 -> 912, 2026ce7f -> 662a4977) [surgical]: Story.RigYawOffset removed; ActFadeSeconds 0.25, ActNoRestFadeSeconds 0.6, TalkMinSeconds 1.5 and MoveLogEntries 24 added.
- StarterPlayer.StarterPlayerScripts.Client.AnimSync (566 -> 693, 94cb7423 -> f77baf7c) [surgical, additive]
  - New act, hold and unhold.
  - The Binding type gains holdTrack and holdAt; the Shot type gains optional natural, fadeOut and stopping.
  - onRender fades a natural shot out at its clip end and keeps a held frame on its time.
  - unbind and stopAll also drop the hold.
  - Arena paths are unchanged.
- StarterPlayer.StarterPlayerScripts.Client.ClientState (2916 -> 2947, 9adbae16 -> 4f99daea) [surgical]
  - New signature `buildVisor(adornee, topAbove, scale, dropStuds?, widthStuds?, frontStuds?)`. frontStuds is a camera-space `StudsOffset = (0, 0, front × scale)`. With nil arguments the output is the same as before (proven in the load test), so CrowdFx is unchanged.
  - New actorClip and actorState.
- StarterPlayer.StarterPlayerScripts.Client.StoryCast (543 -> 887, b0bbbddf -> 807b1712) [rewrite]
  - Rules M1-M10, with the yaw taken from each Cast row's facing.
  - A new rig counts at once, but its first clip starts on the next onRender (pendingArg / pendingMove).
  - New speak; the visor is built from the Cast row.
  - Test hooks: CastId, MarkId, ActorTemplate, ActorState and ActorClip on each actor model; StoryRigs, StoryMoveLog and StoryMoveCount on ShowGui.
- StarterPlayer.StarterPlayerScripts.Client.Showtime (3942 -> 3948, 6bbf7c59 -> 7c3387bb) [surgical]: `StoryCastApi.speak`, and `speak(step.speaker)` right after the StoryLine hook. The call is inside showLine, so no new module-scope local.
- ServerScriptService.Main (1424 -> 1437, 0807147d -> bd4efda9) [surgical, optional 3f]: the boot warning now also notes a speaker template with no Animator. It does not fire today.

REMOTES:
- None (no remote added, removed or changed; 10 RemoteEvents, every handler and caller untouched)

INTERFACE CONTRACT:
- Attributes (all client-local test hooks, written by StoryCast, never read by gameplay):
  - on each Story_<castId> model: CastId, MarkId, ActorTemplate, ActorState (idle / dance / still / anim), ActorClip;
  - on ShowGui: StoryRigs, StoryMoveLog ("<cast>:<state>:<playedKey>", the newest 24 entries joined by ";", never reset), StoryMoveCount.
- Config keys:
  - Balance.Story.ActFadeSeconds = 0.25, ActNoRestFadeSeconds = 0.6, TalkMinSeconds = 1.5, MoveLogEntries = 24; RigYawOffset removed;
  - Content: ActorStates, ActorClips, ActorStateById, ActorClipByCast; Cast actor facing / visorDrop / visorWidth / visorFront; the Anims, StoryMarks and Shots rows listed above;
  - Assets.Animations: the 6 ids.
- Seams:
  - AnimSync.act(binding, key, fromSeconds, fadeIn, fadeOut): AnimationTrack?
  - AnimSync.hold(binding, key, atSeconds): AnimationTrack?
  - AnimSync.unhold(binding)
  - ClientState.buildVisor(..., dropStuds?, widthStuds?, frontStuds?)
  - ClientState.actorClip(castId, stateId) and ClientState.actorState(stateId)
  - StoryCast.speak(castId)
- Who reads DeckLeft and DeckRight (you asked):
  - Only Content scene steps, resolved by StoryCast through the step's ref. No code names a mark.
  - Shots that depend on them were retuned: KnoxClose, HooplaClose and StoryWide.
  - The GarageTV shot's eye at (5, 10, -27) does not conflict: no actor stands at DeckRight during it (P2 13-22 s), and PIP moves there at 22.0, when the shot releases.
  - TowerClose sight line over KNOX was cleared by world-builder run 6.
- Authority: unchanged. Actors are client-local and the server never sees them. Your decisions 1-7 were applied as you answered them:
  - no Talk on a rig's spawn frame;
  - a stance id ends the loop;
  - no hop on a skip;
  - the M1 Crowd_Groove frame hold;
  - the hooks live in Content.Attributes.

INSTANCES CREATED:
- None persistent.
  - The throwaway ServerStorage.S7LoadTest was created and destroyed inside the load test; absent afterwards.
  - shared.S7Cast was cleared by the commit.
  - Runtime only, client side: the Booth<n>.ClientFx.Story_* actors, as before.

ASSETS USED:
- rbxassetid://121400055266415 — Hoopla_Talk (Assets.Animations; HOOPLA's talk and held still pose)
- rbxassetid://126774037730998 — Hoopla_Gasp
- rbxassetid://134121348724829 — Hoopla_Hype
- rbxassetid://105144906381429 — Knox_Block
- rbxassetid://87832088869712 — Knox_Talk (KNOX's talk and held still pose)
- rbxassetid://97484469602842 — Knox_Yes
- All six are already in content/assets.json `verified`; C3 is clean against the repo's current file.

SCHEMA MODULE: N/A (no player-data change; PlayerSchema untouched, SCHEMA_VERSION 2)

FIXES APPLIED:
- N/A (Mode E). world-builder run 6 HIGH #1 (facing 180), #2 (visorFront through buildVisor's camera-space StudsOffset, plus the measured visor rows) and #3 (deck marks at z -29.5, with the three shot rows) are built in as your decisions.
  - VERIFIED: facing is proven by headfront.z − Head.z.
  - VERIFIED: the visor is proven by captures.
  - VERIFIED: the marks are proven by the MarkId hooks.
  - All three are listed under the walkthrough below.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - Evidence: the commit's read-back of all 8 (FNV and bytes; first line "--!strict", last line "return <Module>" / "end"), then the verify chunk.
  - Verify result: 36 game scripts, 1,308,225 B, all match the after hashes.
  - The same check after both play sessions: unchanged.
- [x] Remote cross-reference (R1): no remote touched. The scratch mirror-gate's remote-audit found 9 handlers, 11 callers and 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService, untouched).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler was written or changed.
- [x] Every DataStore write has a literal pcall( (E4): no DataStore code changed. SCHEMA_VERSION = 2.
- [x] No magic numbers outside Balance: the new tunables are Balance.Story keys and Content rows; the named constants are technical (separators, ACT_SPEED 1, HOLD_SLACK_SECONDS). No loadstring in game code (E3; used only in my Studio compile check). No permission flag set to false (E2).
- [x] Instances proved: the preflight found Rigs.Hoopla (6.50 bbox) and Rigs.Knox (7.21), each with a Body MeshPart and an AnimationController > Animator. The load test, verify and Edit checks found no leftovers.
- [x] get_console_output clean. Edit and all three play sessions show only the three known lines (stand-in anthems, PlayerData Memory, DropClient PlayerModule). No StoryCast, AnimSync, Showtime or Content error or warning. Main no longer lists unpublished ids or a missing Animator.
- Offline pipeline (scratchpad\s7\tools\check-all.sh, on the final tree):
  - StyLua clean and Selene 0 / 0 / 0 on the 8 files.
  - Contract check: 1,852 references, 0 missing. This includes 1,061 module-member references; S6's member check had silently matched nothing, and that is fixed.
  - check-c5.mjs passes. It replays the load asserts and the run 6 values, then runs a JS port of rules M1-M9 over the Prologue and Chapter 1, chained and scene by scene, in published, FALLBACK and Reduced Motion modes. With the new marks and the published lengths:
    - every walkthrough log expectation holds;
    - every Low-cap span holds;
    - every fx target is on stage.
  - Scratch mirror-gate PASSED with every gate at 0 findings (schema v2, C3 clean against the repo's assets.json).
  - Uploads replayed offline to all 8 FNVs.
- Studio chunk sequence:
  - preflight OK: 36 scripts, 1,273,643 B, every hash equal to src-mirror;
  - 3 uploads;
  - dry run OK: all 8 at their FNVs, and each compiled with loadstring (compile only), which covers the 200-register limit;
  - load test: Content loaded with its asserts (32 anims, 8 states, 12 clips, 9 marks, 16 shots); ClientState, AnimSync, CrowdFx, StageFx, StoryCast, Showtime and StoryClient all required;
  - commit with read-back;
  - verify.
- Walkthrough proof (published ids, effects Low; it reads PASS, not FALLBACK):
  - 0 PASS: both rigs have a Body MeshPart and an Animator; Assets.Animations holds the 6 ids.
  - 1 PASS: in P1 there is Story_pip and no Story_hoopla; StoryRigs 1.
  - 2 PASS:
    - at P2:2, Story_hoopla has ActorTemplate Rigs.Hoopla and MarkId DeckLeft;
    - its Body.MeshId equals Rigs.Hoopla's and no FanRig's;
    - log `hoopla:idle:Rival_Groove; hoopla:gasp:Hoopla_Gasp`, with no talk after;
    - P2:3 gives `hoopla:hype:Hoopla_Hype` at 0.00 s, and the Animator plays Hoopla_Hype;
    - after P2:6, PIP's MarkId is DeckRight and StoryRigs is 2;
    - HOOPLA's headfront.z − Head.z is 0.34 to 0.56 (faces the camera).
  - 3 PASS:
    - groove track: StoryRigs 2 with 7 Animators;
    - P3:1 hype; P3:2, P3:3 and P3:4 `hoopla:talk:Hoopla_Talk`, each 0.00 s after its line;
    - P3:5 nothing; P3:6 hype; no `pip:talk` anywhere.
  - 4 PASS: StoryCleared 1.
  - 5 PASS:
    - C1_1: Story_knox is Rigs.Knox at DeckRight, state still, with a LoopVisor; HOOPLA at DeckLeft; PIP at PitCheer; StoryRigs 3;
    - facing values 0.618 / 0.33 / 0.25;
    - C1_1:1, C1_1:4 and C1_1:5 give hoopla talk;
    - C1_1:2 adds no knox entry, and KNOX stays still;
    - after the VoltWall shot HOOPLA is gone and StoryRigs is 2;
    - the sampler reads 7 before 22 s and 8 only from 23 to 26 s.
  - 6 PASS: the neon track runs at StoryRigs 2 with 7 Animators; in C1_2 the tower and PIP are present and no knox entry appears.
  - 7 PASS:
    - 2.60 s `knox:dance:Rival_Groove`, visor off, state dance;
    - C1_3:1 `knox:block:Knox_Block` and C1_3:2 `knox:yes:Knox_Yes` (Block faded to 0), with no knox talk on either;
    - HOOPLA spawns at 23.62 s; C1_3:6 gives `hoopla:gasp:Hoopla_Gasp`; C1_3:7 gives `knox:talk:Knox_Talk`;
    - StoryRigs 3 from 23.6 s; the sampler reads 8 only while VOLT is on the wall, and 7 after 24 s.
  - 8 PASS:
    - Club anthem: StoryRigs 3, at most 7 Animators;
    - StoryCleared 2 and Record_everybodysonthelist = 1793115976;
    - at the menu: no Story_* left, TitleState Menu.
  - 9 PASS (Reduced Motion, Scene C1_3): Block and Yes at WeightTarget 0.50; `hoopla:gasp:Hoopla_Talk`; KNOX's pivot y stayed at 4.000 for all 1,920 frames (no nod, no hop).
  - 10 PASS (new session, arena):
    - SkipButton then ArenaButton gave BoothIndex 4, AwaitingMode false, Arena, TitleState Hidden, DropGui on;
    - Showcase on Low: 7 Animators every second;
    - StoryRigs 0; no Story_* actors.
- Screen captures, in C:\Users\aiden\.claude\projects\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\tool-results\
  - C1_1, KnoxClose shot: mcp-Roblox_Studio-blob-1793115784048-454l9t.jpg. KNOX faces the camera with the cyan band across his eyes. The same shot in session 3: mcp-Roblox_Studio-blob-1793116226267-226glo.jpg.
  - C1_1, booth camera as the replayed hold began: mcp-Roblox_Studio-blob-1793116262917-4villl.jpg. HOOPLA at DeckLeft faces the camera, KNOX at DeckRight wears the band, PIP is in the pit. State read: C1_1, StoryRigs 3, KNOX still with a visor.
  - C1_3, StoryWide: mcp-Roblox_Studio-blob-1793115898820-gymdsp.jpg. HOOPLA faces the camera, mid-Gasp; the freed KNOX dances with no visor.
- Play sessions: three started and three stopped by me; get_studio_state shows Edit after each. Nothing saved or published. The AgentHelpers were left untouched.
- Rendering: Studio was not rendering at the first play start (RenderStepped 0/s). I stopped play, brought Studio forward through computer use (the one Studio title-bar click), restarted, and got 53-54/s.

ISSUES:
#1 [LOW]: Talk's Reduced Motion weight on KNOX was not isolated in play
Location: StarterPlayer.StarterPlayerScripts.Client.AnimSync (act's weight via playedRow); walkthrough step 9
Expected: Knox_Talk plays at 0.5 under Reduced Motion (row rmDamped)   Actual: my sampler reported 1.00, because the held still pose (Knox_Talk at 0.2, weight 1 by design) shares the Animation name with the talk move. The step-9 clips (Block, Yes) read 0.50 as required.
Impact: none known; act uses the same playedRow weight path that gave Block and Yes 0.5.
Fix: roblox-playtester — if wanted, read the talk track's WeightTarget by track identity (not by name) during C1_3:7 under Reduced Motion.

#2 [LOW]: the crowd's fan visors still use the old placement (world-builder run 6 issue #6)
Location: Client.CrowdFx setVisor -> ClientState.buildVisor(rig.body, rig.visorTop, 1)
Expected: a band across the fans' eyes   Actual: world-builder saw two cheek blobs on the FanRig_D control; CrowdFx's calls are unchanged by this run, as required.
Impact: the looped fans' visors read weakly. Pre-existing; arena and story fans alike.
Fix: architect — decide drop and front values for FanRigs. buildVisor now takes frontStuds, so the fix is two arguments in CrowdFx plus Balance rows.

#3 [LOW]: Story_streetspeaker stays on stage from P1 through P3
Location: Content.Scenes P1 (no leave step for streetspeaker; S6 / c4 spec behaviour)
Expected: unspecified   Actual: the prop stays at its StreetSpeaker mark until the chapter clears.
Impact: none seen (it is out of the deck shots); not part of this feature and not changed.
Fix: architect — add a leave step if the street speaker should not linger.

Notes (no action):
- screen_capture's camera arguments do not override the scripted game camera in play; framing a shot means capturing inside its window.
- A rig shows its bind pose for exactly one frame at spawn, by rule M9's design (well under the 1 s abort line).

WAITING ON AIDEN:
- studio_ui (already filed by the architect; no new ask): save the music game place. The 8 Sources from this run, Rigs.Hoopla and Rigs.Knox and the 6 moves exist only in the open session until it is saved. Saving is not publishing.

TOTAL: 8 scripts modified (0 created), 14,082 lines in those 8. Live tree: 36 game scripts, 1,308,225 B.
Files:
- edited tree: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\scratchpad\s7\src (equal to live by FNV)
- tools: ...\scratchpad\s7\tools (check-all.sh, contract.mjs, check-c5.mjs, make-chunks.mjs, set-values.mjs)
- chunks: ...\scratchpad\s7\chunks
- values applied: ...\scratchpad\s7\phase2-values.json
READY FOR REVIEW
