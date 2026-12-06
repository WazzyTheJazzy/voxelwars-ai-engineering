=== SCRIPTER REPORT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; scripter run 4 of 5)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/luau-scripter-4-client-show.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), amended by T-Interactive/games/drop/reports/06-roblox-architect-rev3-production-plan.md and T-Interactive/games/drop/reports/09-roblox-architect-rev3.1-fit.md (RB1-RB16, F1-F11). An RB block beats rev 3, and rev 3 beats rev 2.
Genre: rhythm clicker / incremental (HYPE DROP)
Content label target: Minimal
Mode: A full build (the Game Master's "Mode create"; run 4 of 5: the four client show modules)
Task: Write StageFx, CrowdFx, AnimSync and HoloShop in StarterPlayer.StarterPlayerScripts.Client, driven by DropClient's init(context), start() and onRender(dt). Include the carried fixes, the AnimProbe measurements and small Config additions.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Client.AnimSync (ModuleScript, 566 lines) — Beat-locked animation clips (rev 3 E2, E3, E6) for the near crowd rigs, DJ VOLT and your own DJ. Loops play at s = (L / b) x bpm / 60, with b doubled from Motion.BeatHalveFromBpm and kept inside Anim.MinSpeed..MaxSpeed. The phase follows ClientState.beatNow, with a resync every Anim.ResyncBeats beats. One-shots land their hitSeconds frame on a beat. Each track's Priority comes from Enum.AnimationPriority[row.priority]. Under Reduced Motion the row's rmKey plays at Anim.RmWeight when the row is rmDamped. An id of "" or a failed load returns nil, so the caller falls back. Clips are preloaded as typed Animation instances.
- StarterPlayer.StarterPlayerScripts.Client.CrowdFx (ModuleScript, 977 lines) — The crowd in tiers (rev 3 D1, D2, E4-E6), one slot per CrowdFan card. Near slots are FanRig clones (Fan<NN>_Near) playing AnimSync clips. CrowdFx adds back the pelvis motion the Animator drops: the Crowd_Jump hop and the per-beat hip dip. Mid slots are FanPose clones (Fan<NN>_Mid) that bob, sway, tilt and hop. Impostor slots are the cards themselves, with _Sway/_Up decal swaps at most once per beat, through StageFx.flashAllowed. Field rows bob. Tiers are reassigned on bar lines, with hysteresis. Clones are pooled with no parent. Wide and Lineup shots use impostors only. Low quality animates only your booth and its neighbours. All motion goes through one BulkMoveTo per frame.
- StarterPlayer.StarterPlayerScripts.Client.HoloShop (ModuleScript, 617 lines) — The next gear's hologram and its tag (A:560-570, RB16, F3, F4). It clones Assets.GearPreview.<id> as Hologram_<id> in Booth<i>.ClientFx, on Anchor_<id>. The look is ForceField in Ultraviolet with a Neon fallback; SurfaceAppearance and TextureID are stripped and every SurfaceGui is Enabled false. The clone fades in, floats and shimmers once, and is retired when the gear lands. HoloShop owns DropGui.Hud.HoloTagButton outright: placement uses the RB16 clamp (Ui.TagBand*, Ui.TagRingGapPx), and it sets Text, colours and Visible. Activated calls ClientState.buyGear(goal.gearIndex); on a refusal it plays CantAfford and wiggles the tag. The Taste runs at the end of your first drop.
- StarterPlayer.StarterPlayerScripts.Client.StageFx (ModuleScript, 3136 lines) — Every booth's show, the arena's show and your DJ (A:515-554, A:1140-1177; rev 3 A4, D5, D7, E1, E4-E7; RB10, RB15, F5-F7). It covers:
  - gear drivers by socket name, scaled by the level tier
  - the flash governor (flashAllowed)
  - the light gate
  - RB15 landings with client-local cables
  - venues and the grade tint
  - the aura on UpperTorso
  - your DJ's clips, with the cheer emote and the Neck-C0 nod as fallbacks
  - the RB10 equaliser and jumbotrons
  - the LED wall (crowd bar, track label, song bar, visualiser, BurstLayer)
  - the SkyRig and WingLights in the headline
  - DJ VOLT in RivalView, or the PixelGrid
  - drop phases and the Moving Day roll call
  - the quality radius and bloom

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1136 lines now; +7 from this run, and run 5 added Copy lines in parallel) — Anims rows now hold the AnimProbe measurements: beatsPerLoop Crowd_Groove 12 -> 13, Crowd_Dance 4 -> 11, Crowd_FistPump 2 -> 3, Crowd_Jump 2 -> 4, Crowd_Jump hitSeconds 0 -> 2.375 and Rival_Groove 12 -> 13. A 7-line comment explains the method. [surgical: one multi_edit with 6 edits inside Anims]
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 561 lines now; +54 from this run) — Adds the 14 keys listed under CONFIG ADDED, each inside its own section. [surgical: two multi_edit calls; the second added Fx.HeadlineBurstGrow and Fx.DeckCycle]

CONFIG ADDED:
- Balance.Boss.ViewFov = 30, Boss.ViewWaistFraction = 0.45, Boss.ViewPadding = 1.15 — RivalView's camera framing VOLT from the waist up (StageFx.buildVolt).
- Balance.Stage.CableWidth = 0.15, Stage.CableColor = "TrussViolet" — RB15 landing and hung-gear cables (StageFx.addCables).
- Balance.Fx.ShellBurst = 4, Fx.RippleBurst = 1, Fx.SparkleBurst = 12, Fx.AuraFlareBurst = 10 — burst sizes for emitters whose templates have no BurstCount. Each burst is multiplied by the gear tier and the quality scale, and capped at Fx.MaxBurstParticles.
- Balance.Fx.HeadlineBurstGrow = 6 — how far the LED wall's BurstLayer ring grows (stepHeadlineBurst).
- Balance.Fx.DeckCycle = { "AuraMagenta", "LaserCyan", "Ultraviolet", "PerfectGold" } — the DeckLights colour cycle during a drop, one step per pulse beat.
- Balance.Ui.TagNudgeDegrees = 4 — HoloShop's wiggle on a refused tap (none under Reduced Motion).
- Balance.Crowd.JumpHopCurve = 23 Hips heights in studs, 1/6 s apart (apex 1.08 at 1.83 s, landing crouch -0.82) — Crowd_Jump's lost pelvis hop (CrowdFx.pelvisOffset).
- Balance.Crowd.HipBobStuds = { Crowd_Groove = 0.34, Crowd_Dance = 0.14, Crowd_Cheer = 0.17, Crowd_FistPump = 0.12 } — each looped clip's dip on its own beats, half the measured hip range.
- Now read for the first time: Boss.ViewAmbient, Boss.ViewLightColor and Boss.ViewLightDirection (run 1's D5 keys, which nothing read before). StageFx.bindArena applies them to RivalView. The values match what the frame ships with, so nothing changes on screen; a Balance edit now takes effect.

REMOTES:
- None. These four client modules fire no remote and handle none. HoloShop's tap calls ClientState.buyGear, which is run 3's only sender of Gear_Buy.

INTERFACE CONTRACT:
- N/A (mode A). The API that other modules call is under API FOR LATER RUNS.

INSTANCES CREATED:
- None in Edit. Nothing was parented into the place: the Edit-mode tests used clones in a nil-parented "SandboxRS" folder, destroyed after each test.
- At run time, client-local only (never replicated):
  - Booth<i>.ClientFx (Folder), holding Hologram_<id> and Taste_<id> (HoloShop), the crowd clones Fan<NN>_Near and Fan<NN>_Mid (CrowdFx), and the cables Cable_<id>_<n> (Beam, StageFx).
  - CableTopPoint Attachments under each booth's AnchorRoot.
  - Fx template clones: the Confetti popper at DeckSpot, GearLand, FogPuff, PyroGlow, HologramShimmer, and AuraWisp on each owner's UpperTorso.
  - HeadlineGui.RivalPanel.PixelGrid (CanvasGroup) with up to 144 Pixel<yy>_<xx> Frames.
  - RivalPanel.RivalView.WorldModel with a Camera and the Volt clone. The WorldModel keeps its default name because the computer-player's step 11 reads that path.
  - Unparented Animation instances (AnimSync).

ASSETS USED:
- None new. The four modules contain no rbxassetid literal. Every id comes from Config.Assets (Animations, Images) and every template from ReplicatedStorage.Assets (Fx, Crowd, GearPreview, Rigs).

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged by this run; SCHEMA_VERSION = 1)

FIXES APPLIED:
- N/A

API FOR LATER RUNS:
- AnimSync
  - bind(animator) -> Binding (exported type AnimSync.Binding); unbind(binding)
  - playLoop(binding, key, phaseBeats?) -> AnimationTrack?; loop(binding) -> (row?, track?)
  - cue(binding, key, beat?) -> AnimationTrack?; cueFrom(binding, key, fromBeat) -> AnimationTrack?
  - stopShot(binding, key); shot(binding, key) -> (row?, track?); freeze(binding, frozen)
  - stopLoop(binding); stopAll(binding); available(key) -> boolean
  - speedFor(beatsPerLoop, length, bpm) -> (speed, beats)
  - init(context); onRender(dt)
- StageFx
  - flashAllowed(key) -> boolean. Keys are "booth<i>", or "booth0" for the arena. Every brightness extreme asks this first: the CrowdFx decal swaps already do, and any new effect must too.
  - init(context); start(); onRender(dt)
- CrowdFx and HoloShop: init(context); onRender(dt). They have no start; DropClient skips a missing start.
- Names other agents can rely on: Booth<i>.ClientFx.Hologram_<id>, HeadlineGui.RivalPanel.RivalView.WorldModel and RivalPanel.PixelGrid. DropGui.Hud.HoloTagButton belongs to HoloShop alone; Hud's line 4 already leaves it out.

WALKTHROUGH EFFECTS (the function that produces each):
- Hologram. Path: Workspace.Map.Booths.Booth4.ClientFx.Hologram_lightbars. The first player gets Booth4, because Stage.AssignOrder starts at 4. Chain:
  1. HoloShop.refresh, on GoalChanged or OwnBooth, when there is a Gear goal and have >= Ui.HologramShowFraction x need.
  2. newHologram clones the preview at Anchor_lightbars into clientFx(booth).
  3. holoLook applies the look.
  4. shimmerAt plays the HologramShimmer burst and its Sfx.
  5. stepHolo fades it in over Motion.Settle and floats it Fx.HoloFloatStuds (no float under Reduced Motion).
- Tag. Path: DropGui.Hud.HoloTagButton.
  - HoloShop.updateTag sets Visible only while there is a target and the camera is in Booth mode.
  - Text is Copy.HoloTagReady when affordable, "Light Bar · TAP TO ADD · 50", with gold text and stroke. Otherwise it is Copy.HoloTagProgress, "Light Bar · <have> / 50".
  - placeTag places it: WorldToScreenPoint, then the Ui.TagBand* clamp, then Ui.TagRingGapPx clear of BeatRing; the band centre when the point is behind the camera.
  - The Activated handler, wired in HoloShop.init, calls ClientState.buyGear. A refusal plays CantAfford and HoloShop.onRender runs the wiggle.
- Gear landing. Chain:
  1. StageFx.addGear runs on Gear.ChildAdded.
  2. startLanding: if SpawnBeat is ahead, the piece hangs Stage.GearDropStuds up on cables (addCables).
  3. stepLanding moves it each frame with BulkMoveTo, eased by Motion.Settle over Stage.GearDropSeconds. Under Reduced Motion it fades in with LocalTransparencyModifier instead.
  4. finishLanding removes the cables (Stage.HungGear pieces keep theirs), bursts GearLand and plays GearCable. It then runs applyTier, writeJumbos and testGear (with GearTest_<id>), and cues DJ_Point.
  Meanwhile HoloShop.retire and stepRetiring remove the hologram once that gear lands.
- Drop phases. StageFx.onDrop handles each phase:
  - Armed: the lasers converge, and DJ_Point plays at the drop beat minus Meter.RiserBeats (Headline.CountdownBeats for the headline).
  - Hush: startHush dims the booth to Hush.LightFraction over Hush.DimSeconds and lights HushSpot; DJ_Hush plays.
  - Start: endHush, then dropFx (popper, owned bursts, LED burst, aura flare, laser fan, DeckLights cycle). DJ_ArmsUp plays, or djCheer if it cannot. DJ_Hush is stopped.
  - End: endDrop, and DJ_Point.
  CrowdFx.onDrop and moodOf move the crowd:
  - armed: Crowd_Cheer and hands up
  - hush: AnimSync.freeze holds the clips
  - downbeat: Crowd_Jump over a Crowd_Dance loop
  - end: back to Crowd_Groove
- Headline.
  - StageFx.onDrop runs the headline branch on every owned booth (boothsFor).
  - setSky and stepSky tilt-fan the SkyRig heads by ±Fx.SkyHeadTiltDegrees with SkyBeam1..16.
  - setGold turns the WingLights gold.
  - stepHeadlineBurst grows the BurstLayer ring.
  - CameraRig.shake runs once you own the Pyro Cannons.
  - The LED wall's writeCrowd, writeTrackLabel, writeSongBar and onBeat/drawsFor visualiser run through the whole set.
- Boss: RivalView or PixelGrid.
  1. StageFx.refreshBoss shows the rival when BossActive is set on a rival track.
  2. showRival calls buildGrid (the 12 x 12 PixelGrid) and buildVolt (WorldModel, Camera and the Volt clone, bound with AnimSync).
  3. showVolt shows RivalView when the rig and its loop clip work; otherwise PixelGrid.Visible becomes true.
  4. stepRival slides the panel in over Boss.IntroSeconds (a fade under Reduced Motion) and plays BossToms on the count-in.
  5. refreshBoss starts the Rival_Groove loop once the track plays.
  6. onBossResult, on BossCleared or BossLost, plays Rival_Bow or Rival_Wave, or bows the grid.

CARRIED FIXES AND DECISIONS (where each one lives):
- Venue and wing lights ship Enabled true:
  - StageFx.onMapDescendant registers every Light under Workspace.Map, with "want" set from its Enabled.
  - refreshGate keeps lights in this order: your booth's, then the SkyRig's, then the WingLights' (not on Low), then the full-fx booths' by distance. It stops at Fx.MaxLightsLow/Mid/High and switches the rest off.
  - A DescendantRemoving handler frees a place under the cap.
- Pelvis motion: CrowdFx.pelvisOffset applies Crowd.JumpHopCurve while Crowd_Jump plays, and otherwise the Crowd.HipBobStuds dip on the clip's own beats.
- Pivots:
  - CrowdFx.newRig: the FanRig root stands on the card's feet.
  - newPose: the feet are the Body's bottom centre, with the pivot at the Body centre 2.25 up.
  - VOLT is framed from his bounding box, so his pivot does not affect the shot.
- DJ_Hush stops on the downbeat: StageFx.onDrop Start calls AnimSync.stopShot.
- Aura: StageFx.buildAura attaches it to UpperTorso (else Torso, else HumanoidRootPart) at Position zero, in the glow colour, with strength = ComboTiers[tier].aura.
- AnimSync priority, Reduced Motion and nil fallback live in AnimSync.playedRow, trackFor, playLoop and cue. DJ_GrooveRm has id "", so it returns nil and StageFx falls back to stepNod (Neck C0).
- Crowd card sizes and CFrames are read from the instances (CrowdFx.addCard, addRow).
- Flash governor:
  - StageFx.flashAllowed and flashSoon gate every brightness change: Neon colour, light, beam and screen brightness, equaliser colour, and CrowdFx's decal swaps.
  - Fx.MaxSweepHz caps the lasers and the SkyRig.
  - These modules make no full-screen flash, and all 33 colour keys they use resolve to non-white colours.
- Per-frame work runs only in onRender: no RenderStepped, Heartbeat or task.wait loops. Each of StageFx, CrowdFx and HoloShop does one BulkMoveTo per frame. Screens are written only when a value changes.
- Sounds: StageFx plays GearCable, GearTest_<id>, BossRewind, BossToms, VenueDoors, FogHiss and SpeakerHum, on your booth only. HoloShop plays HologramShimmer and CantAfford. All 19 keys exist in Balance.Audio.Sfx; every id is 0 today, so they are silent.
- Choices made where the spec is silent (for the architect to confirm):
  - (a) A Level goal (a piece already on stage) puts the tag on the real piece, which shimmers once; no second model goes over a real one.
  - (b) The tag hides in every camera mode except Booth.
  - (c) The Neck-C0 nod fallback is a local Motor6D write, so only you see your own DJ nod. Clips played on your Animator replicate to everyone as usual.
  - (d) A landing is animated only when its SpawnBeat is at most Meter.BarBeats + 2 beats ahead (the slack covers the audio offset). A SpawnBeat from another track's clock just appears in place.

ANIMPROBE (read-only, Edit; ServerStorage.RBX_ANIMSAVES was read, never edited):
- Method: for each imported clip's KeyframeSequence, read the Hips height over time. Fit its minima to an even L / b beat grid and pick the b with the lowest RMS offset that covers at least two thirds of the grid.
- Crowd_Groove and Rival_Groove are one Meshy action (L 6.167 s): b = 13 at 0.09 beat RMS. The pilot's 12 drifted half a dip across the loop.
- Crowd_Dance (L 7.000 s): b = 11 (0.18 RMS; a loosely rhythmic dance).
- Crowd_FistPump (L 1.500 s): b = 3 (0.04 RMS).
- Crowd_Jump (L 3.667 s): b = 4 sets its speed; the landing crouch is at 2.375 s, now its hitSeconds.
- Crowd_Cheer keeps 2, the pilot's measurement (its arm pumps).
- AnimSync.speedFor on fresh clones, at the game's tempos (speed, then b used):

  | clip | 100 bpm | 120 bpm | 128 bpm | 150 bpm (boss) |
  |---|---|---|---|---|
  | Crowd_Groove | 0.791 (b13) | 0.949 (b13) | 1.012 (b13) | 0.593 (b26, under MinSpeed: ISSUE #1) |
  | Rival_Groove | 0.791 (b13) | 0.949 (b13) | 1.012 (b13) | 0.593 (b26, under MinSpeed: ISSUE #1) |
  | Crowd_Dance | 1.061 | 1.273 | 1.358 | 0.795 (b22) |
  | Crowd_Cheer | 1.556 (b2) | 0.933 (b4) | 0.996 (b4) | 1.167 (b4) |
  | Crowd_FistPump | 0.833 | 1.000 | 1.067 | 0.625 (b6) |
  | Crowd_Jump | 1.528 (b4) | 0.917 (b8) | 0.978 (b8) | 1.146 (b8) |
  | Rival_Wave | 1.111 (b8) | 1.333 | 1.422 | 0.833 (b16) |
  | Rival_Bow | 1.597 (b8) | 0.958 (b16) | 1.022 | 1.198 |
  | DJ_Groove, DJ_ArmsUp, DJ_Point | 0.833 | 1.000 | 1.067 | 0.625 (b4) |
  | DJ_Hush | 0.833 (b2) | 1.000 | 1.067 | 1.250 |

  DJ_GrooveRm has id "", so available() is false and the nod fallback runs. Every clip key used is available() today.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each module was written in chunks of at most 18 KB through execute_luau, every chunk starting with the place assert. Each was checked against the local source by bytes, newline count and FNV-1a 32:

    | module | bytes | newlines | FNV-1a 32 |
    |---|---|---|---|
    | AnimSync | 19086 | 566 | 380c1889 |
    | CrowdFx | 30884 | 977 | 9df25792 |
    | HoloShop | 20538 | 617 | 40eee5b3 |
    | StageFx | 92119 | 3136 | dde52969 |

  - StageFx was 91761 B / 3129 / 0bbc9304 before its one surgical multi_edit (the RivalView lighting). That edit was linted locally first and read back at lines 2974-2989.
  - script_read shows "--!strict" on line 1 and "return <Name>" as the last line of all four.
  - Line counts are newline counts; script_read shows one more, empty line.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  None of either here: no FireServer, InvokeServer or OnServerEvent. The scratch mirror-gate's remote-audit found 0 handlers and 0 callers.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  There are no prompts in these modules. The single assignment is ServerScriptService.Services.MonetizationService line 464 (run 2); none was added.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  There are no remote handlers here (client-only). The one input that reaches the server is the tag tap, which goes through ClientState.buyGear (run 3, with its own cooldown refusal).
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1
  These modules hold no DataStore or player-data code. The schema is unchanged.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The four modules read 102 Balance keys.
  - The named constants left in code are names, kinds, light-gate ranks, math facts (FULL_TURN, GOLDEN) and structural counts, each with its reason beside it: SPAWN_SLACK_BEATS 2, PLACE_FRAMES 3, NUDGE_BEATS 2, TOM_BEATS -2/-1.
  - Two timing spans are 2 x Motion.Settle: the Reduced Motion headline ring and the PixelGrid bow.
  - grep found 0 hits for loadstring, wait(, spawn(, delay(, _G, TODO, FIXME, TextBox, FilterString and Prompt.
- [x] Instances proved with search_game_tree / inspect_instance
  - search_game_tree found the four ModuleScripts under StarterPlayer.StarterPlayerScripts.Client.
  - inspect_instance shows HeadlineGui.RivalPanel.RivalView is a ViewportFrame with no children, so StageFx adds the WorldModel and Camera.
  - DropGui.Hud.HoloTagButton is a TextButton with a Stroke UIStroke.
  - The place has 8 Booth, 144 CrowdFan and 32 CrowdField tags; FanRig and FanPose A-D; Assets.Rigs.Volt (Model with an Animator); all 11 GearPreview models and Anchor_<id> on Booth4; and every Fx template these modules use.
- [x] get_console_output clean
  No line comes from this run's writes or tests. The log holds only:
  - lines from an earlier play session that ran before these modules existed: "DropClient: Client.<X> is missing; skipped", and the ContentId "Asset type does not match requested type" lines that run 5's ISSUE #1 traces to DropClient's preload (AnimSync preloads typed Animation instances)
  - run 5's "RUN5 LOADTEST" prints
- [x] Edit-mode load test against cloned config (Done-when item)
  - Shared, Remotes, ClientState, Sfx and the four modules were cloned into a nil-parented sandbox. Every absolute ReplicatedStorage lookup was pointed at the sandbox (7 patched).
  - All six modules required without error.
  - Every API function listed above is present.
  - The test was re-run after the final StageFx edit: all required OK.
- [x] Config and API cross-check against fresh clones. Everything the four modules read exists:
  - 102 Balance keys and 14 Content.Attributes
  - 10 Config.Assets keys
  - 80 ClientState/AnimSync/Sfx/RhythmMath members (plus 5 type-only names)
  - every enum member used
  - the 4 Copy lines, which fill as expected: "CROWD · 3 DJs", "BOSS SET · Midnight Rush", "Light Bar · TAP TO ADD · 50", "Light Bar · 20 / 50"
  - 19 sound keys and 6 Fx templates
  - the Rivals, Venue, Glow, ComboTier and Track row fields
  - 33 colour keys: none unresolved, none white
- [x] Lint and gates
  - StyLua 2.5.2 --check and Selene 0.29.0, with the drop's own stylua.toml and selene.toml: clean (0 errors, 0 warnings). The sources are ASCII only.
  - Foreman mirror-gate preview on a scratch mirror of the four modules: MIRROR GATE PASSED (remote-audit 0, exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0).
  - The scratch mirror used the drop's foreman.json without dataSchemaFile, its lint configs and content/assets.json. Nothing was written to the game's src-mirror.
  - The Balance addition snippets also pass StyLua and Selene.
- [x] Config read-back
  - All 54 Balance lines and the 7 Content comment lines are present in Studio.
  - The six Anims values are confirmed.
  - Line 1 of both modules is --!strict. Their last lines are "return deepFreeze(Balance)" and "})".
- [ ] Runtime behaviour in a play session
  Not run by design: this agent starts no play sessions. Checks for the Game Master's boot session:
  - (a) DropClient's ModulesSkipped attribute names none of AnimSync, CrowdFx, StageFx, HoloShop, and the output has no "<name>.init failed" or ".onRender failed" warn.
  - (b) No "Sfx: Balance.Audio.Sfx has no key", "ClientState: no colour" or "Content.Copy.<key> could not be filled" warn.
  - (c) Booth4.ClientFx holds Fan<NN>_Near and Fan<NN>_Mid models once your booth is assigned.
  - (d) At Cheers >= 50 in Booth mode: Booth4.ClientFx.Hologram_lightbars exists, and HoloTagButton.Visible is true with Text "Light Bar · TAP TO ADD · 50".
  - (e) In the boss track: the Animator of RivalView.WorldModel.Volt has a playing track, or RivalPanel.PixelGrid.Visible is true.
- Local sources (scratch, not committed): C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\scratchpad\run4\src\ (AnimSync.luau, CrowdFx.luau, HoloShop.luau, StageFx.luau; byte-identical to Studio)

ISSUES:
#1 [LOW]: Crowd_Groove and Rival_Groove play at 0.593x at 150 bpm, under Anim.MinSpeed 0.6
Location: StarterPlayer.StarterPlayerScripts.Client.AnimSync speedFor; Content.Anims rows Crowd_Groove and Rival_Groove (b 13)
Expected: every loop speed within Anim.MinSpeed..MaxSpeed (0.6..1.6)   Actual: the boss track (Midnight Rush, 150 bpm) forces half time, b 26, giving 6.167 / 26 x 2.5 = 0.593x. speedFor never halves below half time, because rev 3 line 480 says "The boss at 150 is half-time".
Impact: the groove plays 1.2 % slower than the floor meant to stop clips looking dragged. Beat lock is unaffected and the difference is not visible in practice.
Fix: architect — either keep this (half time wins, as now) or lower Anim.MinSpeed to 0.59 in Balance. No code change is needed either way.

#2 [LOW]: Crowd_Groove beatsPerLoop 12 -> 13 is outside the four rows the task named
Location: ReplicatedStorage.Shared.Config.Content, Anims row Crowd_Groove
Expected: only Rival_Groove, Crowd_Dance, Crowd_FistPump and Crowd_Jump updated   Actual: Crowd_Groove was updated too. It is the same Meshy action as Rival_Groove: the same 6.167 s clip with the same AnimProbe fit, 13 at 0.09 beat RMS. With 12, its dips drift half a beat across the loop.
Impact: the crowd's groove dips land on the beat. The pilot's beat-lock acceptance (#6, phase error against the target) does not depend on b.
Fix: Game Master — keep it, or revert with one multi_edit (Crowd_Groove beatsPerLoop = 12) if the pilot value must stand.

#3 [LOW]: Moving Day's CrowdChant (A:1174) has no player
Location: StarterPlayer.StarterPlayerScripts.Client.StageFx onSwap
Expected: VenueDoors and CrowdChant on the SwapBeat   Actual: only VenueDoors plays. The task's sound list gives StageFx VenueDoors, and Notify plays CrowdChant only on BossCleared.
Impact: Moving Day is quieter than the spec. Every Sfx id is 0 today, so nothing is audible yet anyway.
Fix: Game Master decision, then luau-scripter — add Sfx.play("CrowdChant") beside VenueDoors in StageFx.onSwap for your booth (one line plus an SFX key), or have Notify play it on Swap.

#4 [LOW]: Workspace.ClientAnimatorThrottling is Default
Location: Workspace (property)
Expected: Enabled (rev 3 line 478: "Set Workspace.ClientAnimatorThrottling = Enabled; world-builder sets it in Edit")   Actual: Enum.ClientAnimatorThrottlingMode.Default
Impact: performance only. Far crowd rigs keep animating at full rate on low-end devices. AnimSync's resync already covers throttling drift.
Fix: world-builder — set Workspace.ClientAnimatorThrottling = Enum.ClientAnimatorThrottlingMode.Enabled in Edit.

#5 [LOW]: "CROWD · 1 DJs" on the LED wall in solo play
Location: ReplicatedStorage.Shared.Config.Content Copy.CrowdLabel (run 1's wording), filled by StageFx.writeCrowd with ClientState.activePlayers()
Expected: singular wording for one DJ   Actual: "CROWD · 1 DJs" (the same wording issue as run 5's #3 for HeadlineBanner)
Impact: wording only, mostly in solo play
Fix: architect / ui-designer — add a singular Copy line if wanted; StageFx.writeCrowd would pick it when the count is 1.

#6 [LOW]: Choices made where the spec is silent (for the architect to confirm)
Location: Client.HoloShop, Client.StageFx
Expected: spec wording   Actual: the choices (a) to (d) listed under CARRIED FIXES AND DECISIONS: the Level-goal tag on the real piece, the tag hidden outside Booth mode, a nod only you see, and the SpawnBeat slack.
Impact: none known
Fix: architect — confirm, or name the change.

WAITING ON AIDEN:
- None (new). The open studio_ui place-save gate also covers this run's four modules and the two Config edits; they exist only in the open Studio session until the place is saved.

TOTAL: 6 scripts, 5357 lines (4 new modules, 5296 lines; +61 lines in Balance and Content)
READY FOR REVIEW
