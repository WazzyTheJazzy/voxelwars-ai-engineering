=== SCRIPTER REPORT ===
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments), luau-scripter run S3 (client hooks), PHASE 1 of 2 (Edit mode only; no play session started)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351, universe 10772403712; Team Create)
Report path: T-Interactive/games/drop/reports/c2/luau-scripter-s3-client-hooks.md
Architecture: T-Interactive/games/drop/reports/c2/roblox-architect-showtime.md (Showtime spec), with reports/c2/experience-designer-build.md (the HANDOFF), experience-spec-showtime.md section 4, and the S2 contract (reports/c2/luau-scripter-s2-server-config.md, Phase 1 and the Phase 2a addendum)
Mode: E cross-cutting (the client half of Showtime: the hooks that run S4's Showtime and ShowFx call)
Task: Showtime Build Order step 4 (run S3, client hooks). Modules: ClientState, CameraRig, StageFx, CrowdFx, Hud, Notify, MusicSync, DropClient and Client.Sfx. Config: Rival_Challenge b 4, VoltEntrance 4.2, and the VOLT turn rows. Fixes: S2 #1, S2 #7, buglist #5, #10 and #19, build #3 and #4, and ShowGui in the font fallback. The game still plays without ShowFx and Showtime.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
Lines are newline counts. Hashes are FNV-1a 32 of the Studio Source, and each equals its linted local file. Every file is a full local rewrite, sent as 279 byte-offset hunks and applied to the live Source in one all-or-nothing commit (VERIFICATION has the method). [rewrite, hunk-applied]
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 732 -> 742 lines, 32680 -> 33253 B, f110479d -> c09d7a51) — Five new Showtime rows after TitleSeconds, each commented: VoltTurnDelaySeconds 0.2, VoltTurnSeconds 1.2, VoltWobbleDegrees 6, VoltWobbleHz 1.5, VoltWobbleSeconds 1.6. Nothing else changed. [1 hunk]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1542 -> 1547 lines, 46333 -> 46680 B, 7cbb0464 -> 9b1681f2) — Two values, each commented: Anims Rival_Challenge beatsPerLoop 7 -> 4 (the Game Master's decision on S2 #9) and Moments VoltEntrance longSeconds 3.6 -> 4.2 (S4 retimes the entrance). [3 hunks]
- StarterPlayer.StarterPlayerScripts.Client.ClientState (ModuleScript, 2200 -> 2378 lines, 71657 -> 79638 B, a835d88b -> 5fc26163) — [17 hunks]
  - Showtime state: showtimeReady/setShowtimeReady, showtime/setShowtime with the ShowtimeChanged signal, zone/setZone with the Zone signal.
  - The Shout signal, CameraModes.Showtime, the ShowtimeState type and Context.showGui.
  - New readers: displayBpm, countInStart, boothCentreX, wallDockX and tickerY. tickerY uses the Ticker's rest Y and its LetterboxY attribute, both captured at init.
  - ShowGui is now in the font fallback.
  - SetState now fires from onRender, right after applyTrack. A Gap's handlers therefore already see the coming track's clock.
- StarterPlayer.StarterPlayerScripts.Client.Sfx (ModuleScript, 220 -> 258 lines, 6739 -> 8714 B, 792cdf3c -> 74092ff9) — [14 hunks]
  - Balance.Audio.SfxShape now applies. play seeks to startAt, and stops stopAfter seconds of file time later unless that pooled Sound played again (per-sound serials). Its volume is the row's x the caller's.
  - loop takes the row's startAt and volume only.
  - New: PlayOptions.semitones and Sfx.shapeVolume(key).
- StarterPlayer.StarterPlayerScripts.Client.MusicSync (ModuleScript, 406 -> 419 lines, 12876 -> 13512 B, 68db2b86 -> 60fe8b2a) — [7 hunks]
  - The crowd bed is multiplied by SfxShape.CrowdBed.volume.
  - CountTick plays on server beats -CountInBeats..-1 of every Gap, except while calibrating. BeatClick also plays on those beats while it is wanted.
  - A beat later than ResyncDriftSeconds plays nothing.
- StarterPlayer.StarterPlayerScripts.Client.CameraRig (ModuleScript, 337 -> 510 lines, 11154 -> 18364 B, e810c9c1 -> 5998256c) — [23 hunks]
  - The Showtime camera mode: playShot, fadeShot, releaseShot and shot over Content.Shots, framed at your booth's centre X.
  - Safety: a lost booth goes to NoBooth. A playable beat, or the count-in window, sends the camera home over SkipReturnSeconds.
  - In The Zone, the FOV creeps in Booth mode, only while juice is on.
  - The Moving Day pull-back plays only when Showtime is absent.
- StarterPlayer.StarterPlayerScripts.Client.CrowdFx (ModuleScript, 995 -> 1645 lines, 31681 -> 54838 B, 80eb9939 -> eee858e4) — [79 hunks]
  - showMood: Content.CrowdMoods moods (beat, hey, wave, none/phones, hop).
  - In The Zone: your pit plays the Hey mood and the CrowdHey chant.
  - Run-ins: near rigs on Crowd_Run move through BulkMoveTo, from the sides or the back; Reduced Motion fades them in. Field rows rise.
  - Both fire only on gameplay FansVisible rises, never at a join or an owner change (S2 #7).
  - holdArrivals, runIn and backRowHands (pooled).
  - The roll call starts from beat 0 after a swap at a track's end.
- StarterPlayer.StarterPlayerScripts.Client.StageFx (ModuleScript, 3174 -> 3907 lines, 93702 -> 120563 B, ffac6aaf -> e4b9447f) — [70 hunks]
  - flashSoon is exported. The TierRing bloom and TierGlint (FD3.5). holdVenueLights and snapVenueLight, both governed.
  - djPlay, djLoop and djLoopPlaying; DJ_Scratch plays on a combo step-up.
  - VOLT:
    - API: rivalPlay, rivalSettle, rivalHold and rivalShown.
    - The win turn, wobble and bow.
    - The Rival_Wave fallback for the intro.
    - The panel docks on the wall above your booth.
    - The panel is held under Showtime.
  - sweepSpot and cancelSweep re-aim the HushSpot; a hush wins over a sweep. fireAll.
  - VenueDoors and CrowdChant play only without Showtime. The roll call's base beat is fixed.
- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript, 1215 -> 1825 lines, 40535 -> 63052 B, af3feb4d -> cfa70900) — [41 hunks]
  - The count-in: CountLabel 3-2-1-GO, CountHint, and ghost rings on the count beats.
  - Approach rings fade in (buglist #5). The ZoneTrail.
  - The cinematic fade, which also locks HoloTagButton.
  - SongLabel uses displayBpm (S2 #1).
  - DesktopHint gives way to HoloTagButton (buglist #19).
  - MovingDayCard shows only without Showtime (buglist #10).
  - The Perfect CrowdHey is muted In The Zone.
- StarterPlayer.StarterPlayerScripts.Client.Notify (ModuleScript, 464 -> 533 lines, 14414 -> 17583 B, 8242432f -> dcfb7ee2) — [15 hunks]
  - While Showtime is ready: no BossResultCard (its sounds stay), no GearLanded or VenueBooked toast, and shouts go to ClientState.Shout (buglist #10, build #4).
  - New: skipToast and fanMailShowing.
  - ToastStack lifts above a visible ShowGui.Ticker (build #4).
- StarterPlayer.StarterPlayerScripts.DropClient (LocalScript, 332 -> 349 lines, 11491 -> 12466 B, cba7d905 -> 0dc2d4b0) — [9 hunks]
  - The boot order gains ShowFx (after StageFx) and Showtime (after ButtonFeel, before Notify). Both are optional: a missing one is skipped without a warning and still listed in ModulesSkipped.
  - PlayerGui.ShowGui joins the context (FindFirstChild, else WaitForChild with a 2 s timeout).

REMOTES:
- None. No remote was added, changed or newly fired: every hook is client-local. Foreman's remote-audit still counts 6 handlers and 6 callers, with 0 findings.

INTERFACE CONTRACT: (binding for run S4; the signatures are exactly as they stand in Studio)
- Readiness, and what becomes Showtime's job:
  - Showtime's init calls ClientState.setShowtimeReady() once. Until then, and whenever Showtime is absent, every module plays as it did before Showtime.
  - While ClientState.showtimeReady() is true, nothing else shows or plays these moments, so Showtime must:
    - VOLT's intro in the boss Gap: call StageFx.rivalPlay("intro"). StageFx only checks that the clip or its Rival_Wave fallback is playable.
    - His reaction: call rivalPlay("win") or rivalPlay("lose") at Boss Victory or Boss Loss. StageFx holds the panel until ClientState.countInStart(); rivalHold moves that.
    - The Venue Unlock card: Hud shows no MovingDayCard.
    - VenueDoors and CrowdChant at the swap: StageFx plays neither.
    - The boss result card: Notify shows no BossResultCard, but CrowdChant and CrowdAww -> Applause still play.
    - The GearLanded and VenueBooked lines: no toast.
    - Every shout: Notify fires ClientState.Shout(text, messageId) instead of the ShoutBanner, so the ticker must listen to Shout.
  - ShowBpm text takes ClientState.displayBpm(bpm) (S2 #1).
  - ClientState.setZone(on) is Showtime's alone: it judges In The Zone. Hud, CameraRig and CrowdFx follow the Zone signal.
  - ClientState.setShowtime(state) runs on every moment's start, change and end (nil). state.cinematic drives Hud's fade.
- ClientState:
  - export type ShowtimeState = { id: string, version: string, cinematic: boolean }. id is a Content.Moments id; version is a Content.Values Version* value.
  - export type Context gains showGui: ScreenGui?. CameraModes gains Showtime = "Showtime".
  - Signals (pure Luau; handlers run synchronously, each one pcall-guarded):
    - ClientState.ShowtimeChanged: fires (state: ShowtimeState?, previous: ShowtimeState?) when any field changes, and (nil, previous) when the moment ends.
    - ClientState.Zone: fires (on: boolean) on a change.
    - ClientState.Shout: fires (text: string, messageId: string). Notify fires it only while Showtime is ready.
  - function ClientState.displayBpm(bpm: number): number — math.floor(bpm + 0.5).
  - function ClientState.countInStart(): number — the server time at which heard beat -Showtime.CountInBeats of the track named by the ReplicatedStorage attributes is heard. In a Gap, that is the coming track. It is read from the attributes, so it is right in the very frame a Gap begins. math.huge before any track. Close windows Showtime.HudReturnSeconds before it.
  - function ClientState.boothCentreX(index: number): number? — the booth model's pivot X, or its CameraPoint's X until the model streams in, else nil.
  - function ClientState.wallDockX(): number — the HeadlineGui Scale X (0..1) right above your booth, clamped by half of ShowLayer's Scale width. With no booth, it uses the first Stage.AssignOrder booth; before the wall is known, 0.5. ShowFx puts ShowLayer at this X, and StageFx docks the RivalPanel there.
  - function ClientState.tickerY(letterbox: number): number — ShowGui.Ticker's Position.Y.Scale for letterbox 0..1: its rest Y as built, lerped toward its LetterboxY attribute (build issue #3). Showtime writes it every frame while the bars slide. It returns 1 before ShowGui is known.
  - function ClientState.showtimeReady(): boolean / function ClientState.setShowtimeReady()
  - function ClientState.showtime(): ShowtimeState? (a frozen copy) / function ClientState.setShowtime(state: ShowtimeState?)
  - function ClientState.zone(): boolean / function ClientState.setZone(on: boolean)
- Sfx:
  - export type PlayOptions gains semitones: number?. PlaybackSpeed x 2^(semitones / 12) applies on top of speed. This covers LightSnap +1 per light, TierUp +2 per tier, and BuildPop's +0.03 per part through speed.
  - opts.volume multiplies the row's SfxShape volume.
  - function Sfx.play(key: string, opts: PlayOptions?): Sound? — unchanged signature. It now seeks startAt and stops after stopAfter / speed seconds unless the same pooled Sound played again.
  - function Sfx.loop(key: string, parent: Instance?): Sound? — unchanged signature. It applies the row's startAt (first pass only) and volume.
  - function Sfx.shapeVolume(key: string): number — the row's volume, 1 when the key has no row or no volume.
- CameraRig (shots are Content.Shots ids, framed at your booth's centre X plus the row's eye and look):
  - function CameraRig.playShot(shotId: string, seconds: number?): boolean — eases with Motion.EaseCam over seconds (EaseCam's own by default). Under Reduced Motion it becomes fadeShot. Returns false for an unknown shot, no booth, an open panel, a held lineup, or a mode other than Booth or Showtime.
  - function CameraRig.fadeShot(shotId: string?): boolean — cuts at the middle of the NightInk cross-fade. nil goes home, and returns false when no shot is held.
  - function CameraRig.releaseShot(seconds: number?) — goes home over seconds (EaseCam's by default; a skip passes Showtime.SkipReturnSeconds), as a cross-fade under Reduced Motion. Nothing happens when no shot is held.
  - function CameraRig.shot(): string? — the shot held now.
  - Without being asked, a held shot goes home over SkipReturnSeconds on two events: a playable beat while Playing, and serverNow >= countInStart - HudReturnSeconds. A lost booth goes to NoBooth. setLineup drops a pending fade.
- StageFx (booth keys are "booth<i>"; "booth0" is the arena):
  - function StageFx.flashSoon(key: string, apply: () -> ()) — the flash governor. It runs apply now if key may show an extreme, else in its first allowed frame, after every earlier change still waiting.
  - function StageFx.holdVenueLights(boothIndex: number, held: boolean) — governed. Held, the backdrop's lights and pulse parts and every piece's glows go dark. false releases them.
  - function StageFx.snapVenueLight(boothIndex: number): number — snaps the next held step on, governed. The backdrop comes first, then each piece in Content.Gear order. It returns the snap number (1, 2, ...) for LightSnap's pitch, or 0 once nothing is held.
  - function StageFx.djPlay(key: string, beat: number?): boolean — a Content.Anims one-shot with its hit on heard beat `beat` (or now). Returns false when it cannot play.
  - function StageFx.djLoop(key: string?): string? — sets your DJ's loop; nil means DJ_Groove. It returns what plays: the asked key, DJ_Groove, or nil for the nod.
  - function StageFx.djLoopPlaying(): string?
  - function StageFx.rivalPlay(which: string, beat: number?): boolean
    - which is "intro" | "loop" | "win" | "lose" | "bow". Returns false when the panel is down or the rig cannot play the clip; the pixel grid stands in then.
    - "intro" falls back to Rival_Wave.
    - "win" (Rival_Spin), once the clip plays:
      - one full yaw about his bounding-box centre over VoltTurnSeconds (Sine InOut), starting VoltTurnDelaySeconds in;
      - then a roll about his feet of VoltWobbleDegrees at VoltWobbleHz, fading over VoltWobbleSeconds;
      - the rig returns to rest; none of this under Reduced Motion;
      - Rival_Bow follows when the clip ends, or once its start is overdue.
    - "bow" stops a win clip that is still playing.
  - function StageFx.rivalSettle() — the slide-in or fade-in finishes now (FD3.2).
  - function StageFx.rivalHold(untilTime: number) — the panel stays up after the boss row until server time untilTime. It never brings back a hidden panel.
  - function StageFx.rivalShown(): boolean
  - function StageFx.sweepSpot(boothIndex: number, from: Vector3, to: Vector3, seconds: number): boolean — HushSpot, re-aimed on this client only, at Showtime.UnboxSpotBrightness, switched on and off through the governor. Returns false during a hush, and a hush starting cancels the sweep. Under Reduced Motion it aims at the midpoint and fades with a sine.
  - function StageFx.cancelSweep(boothIndex: number)
  - function StageFx.fireAll(boothIndex: number, factor: number) — every owned piece's test effect, without the GearTest sounds. Full-fx booths only.
  - Automatic, needing no call from Showtime:
    - The TierRing bloom and its silent burst on a tier-raising level or the max level, and the TierGlint on pieces of tier 2 and up. TierUp's sound is Showtime's.
    - DJ_Scratch on a combo step-up below the top tier.
    - Holds release when the next track plays.
- CrowdFx:
  - CrowdFx.RunFrom = { Sides = "sides", Back = "back" } (frozen).
  - function CrowdFx.showMood(booth: number, moodId: string?, untilBeat: number?) — a Content.CrowdMoods id: Clap, Wave, Phones, Hey or Celebrate. booth 0 means every booth, and a booth's own mood beats the all-booths one. It ends at heard beat untilBeat (nil: never by itself), when the track clock changes, or when nil clears it. Drop moods always win.
  - function CrowdFx.runIn(booth: number, from: string, count: number?): number — waiting arrivals run in and waiting rows rise. With nothing waiting and nobody running, the `count` outermost fans run instead (the milestone case). Returns how many fans started; 0 on a booth that is not animated, which shows any waiting fans at rest.
  - function CrowdFx.holdArrivals(booth: number, held: boolean) — held, new fans and rows wait hidden for runIn. Released, they simply stand. The next track playing releases a hold.
  - function CrowdFx.backRowHands(booth: number): { Vector3 } — RightHand bone positions of the visible near back-row rigs. The list is pooled: read it before the next call.
- Notify:
  - function Notify.skipToast(messageId: string) — drops the next toast of that Content.Messages id. Cleared on the next Track.
  - function Notify.fanMailShowing(): boolean — no ShowCard over FanMailCard (buglist #10).
- Hud: no new public function. It follows ShowtimeChanged and Zone, and reads the build's hooks:
  - BeatRing.CountLabel and its attributes CountSize, CountPalette, GoSize, GoPalette, plus its PopScale and Stroke.
  - BeatRing.ZoneTrail with RmScale, and Trail<n> with LagBeats.
  - Hud.CountHint.
  - Hud.HoloTagButton: Hud only fades it and sets Active and Interactable; it never writes its Visible.
- DropClient: BOOT_ORDER is ClientState, Sfx, MusicSync, AnimSync, CameraRig, CrowdFx, StageFx, ShowFx, HoloShop, Hud, Panels, ButtonFeel, Showtime, Notify, BeatInput. The onRender order is the same. ShowFx and Showtime are optional.
- Attributes: no new attribute is written. Read only:
  - ShowGui.Ticker.LetterboxY (number; ClientState);
  - Assets.Fx.TierRing WidthFactor (number; StageFx);
  - the Hud hooks above (Hud);
  - player Fans (CrowdFx's settled-owner rule);
  - DropClient still writes ModulesStarted (number) and ModulesSkipped (string).
- Config keys:
  - New: Balance.Showtime.VoltTurnDelaySeconds = 0.2, VoltTurnSeconds = 1.2, VoltWobbleDegrees = 6, VoltWobbleHz = 1.5, VoltWobbleSeconds = 1.6.
  - Changed: Content Anims Rival_Challenge.beatsPerLoop = 4 and Moments VoltEntrance.longSeconds = 4.2.
  - Read from S2: Showtime CountInBeats, HudReturnSeconds, SkipReturnSeconds, ZoneCreepFov, ZoneCreepBeats, ZoneHeyEvery, WaveBeatsAcross, RunInStuds, RunInBeats, TierRingSeconds, TierRingGrow, TierGlintRate and UnboxSpotBrightness; Ui.ApproachFadeInFraction; Ui.TagRingGapPx; Audio.SfxShape.
- Authority: everything here is presentation on one client. No remote, no server decision, no saved state.

INSTANCES CREATED:
- None in the place.
  - At runtime the client clones these, all destroyed by its own code:
    - a TierRingPoint Attachment and a TierRing BillboardGui per bloom, destroyed after TierRingSeconds;
    - a TierGlint_<gearId> Attachment per piece of tier 2 or more, destroyed with the piece.
  - The Edit-time test clones were parented to nil and destroyed. A search found no leftovers, and shared.S3Patch and shared.S3New were cleared.

ASSETS USED:
- None (no new asset id)

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (relative to T-Interactive/games/drop/; untouched, SCHEMA_VERSION 1)

FIXES APPLIED:
- S2 #1 [LOW] Client.Hud — SongLabel shows ClientState.displayBpm(bpm), and ShowBpm is S4's through the same function. VERIFIED: in the fresh-clone sandbox, a boss row at TrackBpm 144.625 rendered "Midnight Rush · 145 BPM", and displayBpm(124.625) = 125.
- S2 #7 [LOW] Client.CrowdFx — rises arriving in a frame are run in only when the booth's owner counted as settled before it: the owner's Fans attribute was there in an earlier frame. A join or an owner change only stands the fans there. VERIFIED: static read-back and load; play check P5.
- buglist #5 [LOW] Client.Hud — approach rings fade in over the first Ui.ApproachFadeInFraction (0.3) of the close, and the count-in ghost rings follow the same curve. VERIFIED: static; play check P3.
- buglist #10 [LOW] Client.Notify and Client.Hud — while Showtime is ready, ShoutBanner hands off to ClientState.Shout, and MovingDayCard and BossResultCard stand down (fallbacks only). fanMailShowing is exported for S4. VERIFIED: static; play check P18 (fallbacks) and S4 (with Showtime).
- buglist #19 [LOW] Client.Hud — DesktopHint is hidden while HoloTagButton is Visible, and a change to the tag's Visible re-runs the hint. VERIFIED: static (the sandbox has no clock, so desktopHintWanted is false there); play check P9.
- build #3 Client.ClientState — tickerY(letterbox) is the hook (rest Y -> LetterboxY). VERIFIED: the sandbox returns 1 before ShowGui is known; play check P11.
- build #4 Client.Notify — while Showtime is ready, no VenueBooked or GearLanded toast; ToastStack's bottom stays Ui.TagRingGapPx above a visible Ticker. VERIFIED: static; play check P10.
- Font fallback, Client.ClientState — checkFonts now also runs applyFontFallback(context.showGui). VERIFIED: read-back of the source.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - All 11 Sources read back at the target FNV and byte count, with the line counts listed above.
  - Line 1 is "--!strict" in all 11. The last lines are "return <Module>" (Balance "return deepFreeze(Balance)", Content "})", DropClient "end)").
  - script_read tails ended as written: StageFx 3888-3907, Hud 1806-1825, ClientState 2359-2378.
  - script_grep finds stepSweep(booth, now) at StageFx:3880 and stepTierRings(now) at StageFx:3882.
- [x] The live place equals the local tree. After the commit, all 30 scripts in the place were hashed: 30/30 equal the local tree, which is the 19 untouched scripts plus these 11.
- [x] Method. Hunks came from diff --unified=0 against the S2 baselines, and a local replay reproduced every file. They went to Studio's shared table in 7 upload chunks.
  - A dry run replayed them on the live Sources with no write. All 11 matched their before-hash and gave the target bytes and FNV.
  - The commit chunk re-checked all 11 live hashes first (all or nothing: other agents work in this place), then set Source and read back 11/11.
  - Every chunk opened with the place assert.
- [x] Fresh-clone static load (the Edit require cache is stale): 57 checks ok, 0 FAIL. The test (scratchpad s3/sandbox-test.luau) used:
  - clones of Shared and all 13 Client modules carrying the new Sources;
  - ReplicatedStorage.Shared rewritten to the sandbox, with a fake player and a fake ReplicatedStorage;
  - clones of DropGui, TapGui, YouTag and ShowGui; everything parented to nil and destroyed after.
  It covered:
  - Loads: Balance (its SfxShape load asserts pass), Content, Assets, Products and RhythmMath. All 13 modules in boot order. DropClient compiles as a function body.
  - Every new API above is present: 6 modules, 37 functions. The 3 signals, CameraModes.Showtime, and the frozen CrowdFx.RunFrom.
  - Values: displayBpm 124.625 -> 125, 124.4 -> 124, 145 -> 145. countInStart is math.huge, then 998.5 for start 1000 at 120 BPM.
  - Before init: tickerY 1, wallDockX 0.5, boothCentreX nil.
  - setShowtime fires once with a frozen copy, not again for the same state, and (nil, previous) on clear. Zone fires on a change only.
  - The Balance VoltTurn and VoltWobble rows, Rival_Challenge b 4, VoltEntrance 4.2. Sfx.shapeVolume: CrowdBed 2, CountTick 1.5, no row 1.
  - Hud with the built GUI: init and start run. CountLabel, ZoneTrail and CountHint are found and hidden at rest.
  - A forced cinematic setShowtime: after Motion.Leave, none of the 13 HUD pieces checked was visible (HypeMeter, GoalChip and BeatRing had been). HoloTagButton read Active false, Interactable false, BackgroundTransparency 1.
  - After setShowtime(nil) and Motion.Settle, the HUD and the tag were exactly as before. Hud.onRender never threw.
- [x] Scratch mirror-gate preview of the full tree, with the drop's foreman.json, selene.toml, stylua.toml and the current content/assets.json (scratchpad gate-s3): MIRROR GATE PASSED, 30 scripts.
  - Totals: clean. remote-audit 0 (6 handlers, 6 callers), exploit-lint 0, content-lint 0, schema-guard 0 (version 1), selene 0, stylua 0 dirty.
- [x] StyLua --check is clean, and Selene reports 0 errors and 0 warnings, on the 11 files (T-Interactive/pipeline/vendor binaries, the drop's configs).
- [x] Remote cross-reference: no remote touched; every handler still has a caller (R1).
- [x] Purchase-finished handlers untouched (UI-only, R2). ProcessReceipt assignments in place: 1 (MonetizationService:464).
- [x] Every handler: no server handler changed; E5 and R3 clean.
- [x] Every DataStore write has a literal pcall( (E4): no DataStore code touched. SCHEMA_VERSION = 1, unchanged.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Every tunable is a Balance key; three look values from the spec are named constants (ISSUES #2).
  - script_grep finds no loadstring, no TODO, and no bare wait( or spawn(; the only hits are signal :Wait() calls, none of them new.
- [x] Instances: none created in the place (above).
- [x] get_console_output: no line from this run's writes or loads.
  - Present from other agents: ContentProvider PreloadAsync callback errors from a command chunk, "Time is not a valid member of AnimationRigData" from an AssistantCommand, asset-processing notices, SpeechToText 429s.
  - Mine, earlier in this run: one read-only probe error, "SignalBehavior is not a valid member of Workspace".
  - No game-script error.
- [x] Kid safety: no TextBox and no player-to-player text; ShowGui text is fixed Content copy. No purchase path touched, no paid random item. Every new light snap goes through flashSoon:
  - tier ring creation; venue hold, release and snaps; sweep on and off; fireAll through the governed test burst.
  - The Reduced Motion sweep is a smooth sine ramp over its seconds, not a flash.
- [ ] Luau strict type check
  Not run: no luau-analyze on this machine, and Studio's Script Analysis is not readable through the MCP. The code compiles and loads and Selene is clean; types need the reviewer's eye or Studio's Script Analysis.
- [ ] Behaviour in a play session
  Phase 1 forbids play sessions: see PLAY CHECKS PENDING.

PLAY CHECKS PENDING (Phase 2, once the Game Master says "PHASE 2: play sessions allowed"):
- P0 Probe first: does an execute_luau require in the Client datamodel reach the game's own module instances?
  - Run `local CS = require(game.Players.LocalPlayer.PlayerScripts.Client.ClientState) return CS.hasClock(), CS.boothIndex()` during a track. false/0 means it is a separate copy.
  - If it is, P7 and P12-P17 run through S4's DevShowtime path, or a temporary Studio-only client hook if the Game Master wants one. None is added in Phase 1.
- P1 Boot: DropClient reads ModulesStarted = 13 and ModulesSkipped = "ShowFx,Showtime". No "DropClient:" warning and no "ClientState: a ... handler failed" warning. The server boots clean.
- P2 The count-in, in every Gap:
  - CountLabel pops 3, 2, 1 on heard beats -3..-1 (Reduced Motion: fades), then GO on beat 0, which leaves at once. TAP hides during the digits.
  - Ghost rings (ChromeShade, 2 px, half transparent) close on -3..-1. CountHint sits under the ring while TutorialStep < Tutorial.DoneStep.
  - CountTick sounds once per count beat, and BeatClick on them while wanted. Nothing while calibrating.
- P3 Approach rings fade in over the first 30% of their close (buglist #5). No ring is visible at full scale at its start.
- P4 Tier rings and glints (DevHooks gear level across a tier):
  - TierRing blooms around the piece (x1.6 over 0.6 s; Reduced Motion: fade only) with a silent burst.
  - TierGlint at the piece's centre from tier 2 (Rate 0.5 x (tier - 1) x the quality scale).
  - Nothing at a join or a clone. A level reaching the last venue's cap blooms once.
- P5 Run-ins (DevHooks Fans 99 -> 150 on your booth):
  - New fans run in from the nearest pit side over 2 beats: near rigs on Crowd_Run, facing their way, turning to the stage. Field rows rise by their height. Reduced Motion fades them.
  - A rejoin with a fan profile, or an owner change, runs nothing in (S2 #7).
- P6 On a boss row, the RivalPanel's X equals ClientState.wallDockX(), above your booth. The slide keeps it.
- P7 VOLT, without Showtime:
  - onBossResult plays win or lose as before, whenever the panel is still up.
  - Through the hook: rivalPlay("win") turns him once after 0.2 s over 1.2 s, wobbles 6 degrees at 1.5 Hz decaying over 1.6 s, and returns the rig to rest. Then Rival_Bow.
  - Reduced Motion: no turn, no wobble, and the bow still follows.
- P8 The roll call after a swap at a track's end (DevHooks Venue book) starts on beat 0 of the next track, in StageFx and in CrowdFx's cheer.
- P9 On desktop, DesktopHint hides while HoloTagButton is Visible and comes back when it hides (buglist #19).
- P10 Ticker.Visible = true lifts ToastStack's bottom to 8 px above the Ticker; it returns when the Ticker hides.
- P11 tickerY: with a ShowGui present, tickerY(0) is the rest Y and tickerY(1) is LetterboxY.
- P12 HUD fade (cinematic setShowtime, in a Gap):
  - Out over Motion.Leave: HoloTagButton takes no taps, and the HUD buttons ignore taps.
  - Back over Motion.Settle on nil.
  - Back by itself at countInStart - 0.4 s. A moment on the old track's closing beats may hide it.
- P13 CameraRig: playShot, fadeShot and releaseShot on VenueHero and VictoryPush.
  - It returns home at the count-in window, and to NoBooth when the booth is lost.
  - Reduced Motion uses the cross-fade.
- P14 Zone: setZone(true) gives:
  - an FOV creep of -2 degrees over 8 beats (Booth mode; not under Reduced Motion or with cameraKick off);
  - the ZoneTrail rings (Reduced Motion: Trail1 still, at RmScale);
  - the pit on Hey with a CrowdHey chant every 2 beats (paused in a hush), and Hud's Perfect CrowdHey muted.
  setZone(false) winds the trail and the creep down over 2 beats.
- P15 DJ: combo x2 and x3 step-ups play DJ_Scratch on the next beat. djLoop("DJ_HeadBang") plays it, or DJ_Groove when it is unpublished. Needs S1's DJ clips.
- P16 Holds:
  - holdArrivals plus runIn(booth, "back").
  - holdVenueLights plus the snapVenueLight steps, governed, numbered 1, 2, ...
  - Both release when the next track plays.
- P17 sweepSpot, cancelSweep and fireAll on your booth: governed, and refused during a hush.
- P18 Phase 0 regression with Showtime absent: these still work:
  - the minute-one reveal, panels, calibration;
  - the boss tug bar and VOLT's intro (Rival_Challenge, falling back to Rival_Wave);
  - MovingDayCard, BossResultCard, ShoutBanner, and the GearLanded and VenueBooked toasts;
  - drop and headline, payout, fan mail;
  - the fix round 3 fixes (font fallback, the desktop hint, TapHint stroke, CrowdMeter vs DropBanner, Panels scroll keep, locked ADD).
- P19 SfxShape (Sound reads on the client):
  - CrowdBed Volume x2;
  - LightSnap stops at 0.4 s;
  - GearTest_fireworks stops at 4 s;
  - WallGlitch and SpotSweep start at 0.15 s and 0.4 s;
  - BuildPopAlt plays at 0.65.

ISSUES:
#1 [LOW]: Strict-mode types are unchecked
Location: the 11 scripts above
Expected: a strict type check of every edited script.   Actual: no analyzer here, and Script Analysis is not readable through the MCP.
Impact: a type error would only show as a red underline in Studio's Script Analysis. Runtime is unaffected: the scripts compile and load.
Fix: luau-reviewer — read Script Analysis in Studio, or run luau-analyze if one is added to pipeline/vendor.

#2 [LOW]: Three spec-fixed look values are named constants, not Balance rows
Location: Client.Hud: GHOST_TRANSPARENCY 0.5, GHOST_THICKNESS 2 (experience-spec 4.2), ZONE_EXIT_BEATS 2 (FD3.6). Client.CameraRig: ZONE_EXIT_BEATS 2.
Expected: every tunable is a Balance key.   Actual: these are named, commented constants, because this brief allowed config edits only where it said.
Impact: none at runtime; a tweak needs a script edit.
Fix: Game Master or architect — say whether they become Balance.Showtime rows. S4 or a later run moves them: one Balance edit and three lines.

#3 [LOW]: S2 #10 is still open (Showtime.VenueBuildStyle is not checked at boot)
Location: ServerScriptService.Main checkShowtimeRows; Showtime (S4)
Expected: a bad value fails in Studio, and Showtime falls back to Print.   Actual: unchanged; Main was off limits in this run.
Impact: a typo would leave Showtime to guess the build style.
Fix: luau-scripter (S4) — the Main check, and Showtime's Print fallback.

#4 [LOW]: Reviewer-1 #6 (the crowd bed switches at booking) is routed to run S3, but arrived after this brief
Location: StarterPlayer.StarterPlayerScripts.Client.MusicSync applyBed (bound to Section.Venue); luau-reviewer-1-server-config.md #6
Expected: the bed's crowdBedMult follows the room on stage (your booth's Backdrop VenueId).   Actual: it follows VenueIndex, which changes at booking, up to a song early.
Impact: cosmetic. The Garage bed jumps to the Club level mid-song.
Fix: luau-scripter (S3 Phase 2 or S4, on the Game Master's word) — take crowdBedMult from the own booth's Backdrop VenueId, as StageFx.applyTint does, and re-apply the bed when the swap lands. About 10 lines in MusicSync. Not done here because it was not in this brief.

#5 [LOW]: VOLT's win clip and bow can outlast the panel's hold
Location: StageFx.rivalPlay("win") and stepRival's hold (countInStart)
Expected: the spin and the bow finish on the wall.
Actual:
- In the post-boss Gap, the hold ends at countInStart, about 6.2-6.6 s in on 100-129 BPM rows.
- Rival_Spin runs 4.65-6.0 s on the next row's clock, then the bow follows (reviewer-1 #4).
- If Showtime cues "win" late, the panel can hide mid-bow. The hide resets the turn and the bow cleanly.
Impact: cosmetic.
Fix: architect (reviewer-1 #4: choose the bow timing), then S4 — start "win" at the Gap's start, and/or call rivalPlay("bow") earlier, or rivalHold to a later time.

#6 [LOW]: Visible and audible changes that ship even without Showtime (spec-intended; listed so P18 expects them)
Location: Hud, MusicSync, StageFx, CrowdFx, Sfx
Expected: n/a.
Actual: these are new without Showtime:
- the count-in in every Gap: digits, GO, ghost rings, CountHint, CountTick, and BeatClick on the count beats;
- approach rings fade in;
- tier rings and glints;
- run-ins on gameplay rises;
- the roll call starts on beat 0 after an end-of-track swap;
- the RivalPanel docks above your booth;
- VOLT's win turn, wobble and bow;
- DesktopHint gives way to the tag;
- Audio.SfxShape (volumes up to x2, seeks, stops; the crowd bed x2).
Impact: the build sounds and looks different from Phase 0 in these places.
Fix: none needed; roblox-playtester and computer-player expect them.

#7 [INFO]: This run's writes exist only in the open Team Create session
Location: the 11 scripts above
Expected: n/a.   Actual: the place has not been saved; I never save or publish.
Impact: until it is saved, these writes are not in a place version.
Fix: Aiden — the existing studio_ui save gate (below).

WAITING ON AIDEN:
- No new gate. The existing studio_ui ask, recorded from S2's report, covers these 11 writes: save the music game place once the Showtime build is verified. Until then the writes live only in the open Team Create session.

TOTAL: 11 scripts, 14113 lines
READY FOR REVIEW

=== SCRIPTER REPORT ADDENDUM: PHASE 2 PROGRESS AT PAUSE ===
Cycle: 2, luau-scripter run S3, PHASE 2 (play sessions allowed). Paused on the Game Master's word.
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351, universe 10772403712; Team Create)
State at pause:
- Edit mode (get_studio_state), and no play session runs.
- 30 scripts, 844,607 B, exactly the Phase 2 commit below; nothing is half-written.
- No ClientTestHook or ClientTestHookCall exists anywhere, and the Workspace holds Map, Terrain and Camera.
- Nothing was saved or published.

FIXES APPLIED (one commit, Edit mode):
- Method:
  - Hunks from the linted local files; a dry run replayed them on the live Sources, each at its before-hash.
  - A fresh-clone sandbox load: 39 checks ok, 0 fail. The 13 modules load and DropClient compiles; the new Balance rows read 0.5 / 2 / 2.
  - Hud's init, the cinematic fade and a zone on/off threw nothing.
  - Commit: all 6 live hashes re-checked, then Source set, read back 6/6.
  - Scratch mirror-gate of the full tree: PASSED, 0 findings. StyLua and Selene clean.
- ReplicatedStorage.Shared.Config.Balance (742 -> 748 lines, 33253 -> 33627 B, c09d7a51 -> b236080a) — Ui.GhostRingTransparency 0.5, Ui.GhostRingThicknessPx 2, Showtime.ZoneExitBeats 2 (your item 3).
- ReplicatedStorage.Shared.Config.Content (1547 lines, 46680 -> 46583 B, 9b1681f2 -> fcfc1fac) — the two stale "" clauses (S2 #11, your item 2).
- StarterPlayer.StarterPlayerScripts.Client.AnimSync (566 lines, 19126 -> 19106 B, 65eff4af -> d4fa87c9) — the "(DJ_GrooveRm today)" clause (item 2).
- Client.CameraRig (510 lines, 18364 -> 18292 B, 5998256c -> cb043033) — reads Showtime.ZoneExitBeats (item 3).
- Client.Hud (1825 -> 1820 lines, 63052 -> 62795 B, cfa70900 -> e6008eb0) — the ghost look and the exit beats now come from Balance (item 3).
- Client.MusicSync (419 -> 470 lines, 13512 -> 15617 B, 60fe8b2a -> b6188b61) — the crowd bed follows your booth's Backdrop VenueId, not the booking (review-1 #6, your item 1).
- Review round 2 replaces all three of those items: #10's names (Ui.GhostRingThickness), #11's comment texts plus StageFx:44, and #12's MusicSync block. See PENDING.

TEST HOOK (approved; your four conditions held):
- T-Interactive/games/drop/tools/client-test-hook.luau:
  - A play-session-only chunk, MODE "install" or "remove". It asserts Studio and a running Client datamodel.
  - It creates a runtime LocalScript plus a BindableFunction in PlayerScripts. The hook calls only an allowlist of client presentation functions: no remote, no server state. setShowtimeReady is refused by the allowlist.
  - Installed once in session 1, removed before the stop. In Edit afterwards no such instance exists.

PLAY CHECKS (session 1, about 15 min, Partydude896 on Booth 4, Memory mode).
Evidence came from a client recorder, a test harness removed before the stop: GUI changes, DropSfx plays and stops, DJ and VOLT AnimationPlayed, crowd movers, tier fx, and ring transparency by close progress.
- P0 — fresh copies: a Client-datamodel require of ClientState gave hasClock false and no context while a track played.
- P1 PASS:
  - ModulesStarted 13, ModulesSkipped "ShowFx,Showtime".
  - The whole session's console held only the two known lines (PlayerData Memory mode; PlayerModule late).
- P2 PASS, on 4 Gaps:
  - CountTick (vol 1.500, speed 1.000) on raw beats -2.99, -1.99, -0.99.
  - CountLabel "3"/"2"/"1" at size 34 on those beats, "GO" at size 28 on 0.01, hidden by 0.34-0.49.
  - CountHint shown from -3 to about +0.4. TapHint hidden from about -2.6 to 0.01.
  - Boss Gap: BossToms on -1.97 and -0.96.
- P3 PASS, approach ring transparency by close progress (thousands of frames):
  - normal: 0-0.1: 0.667-1.000 | 0.1-0.2: 0.334-0.666 | 0.2-0.3: 0.000-0.333 | 0.3+: 0.000
  - ghost (ChromeShade, thickness 2): 0-0.1: 0.84-0.98 | 0.1-0.2: 0.71-0.80 | 0.2-0.3: 0.52-0.66 | 0.3+: 0.500
- P4 PASS:
  - lightbars 4 -> 5 (tier 1 -> 2): TierRing size 19.80 at 110.69, gone at 111.69 (0.6 s).
  - TierGlint_lightbars under AnchorRoot with Rate 0.30, enabled.
  - No GearTest sound. No ring at the level-1 clones or at level 4.
- P5 PASS (gameplay rises):
  - Fans 99 -> 150 (FansVisible 4 -> 6): Fan05 and Fan06 ran in, path = net 10.1 and 12.1 studs in about 1.1 s.
  - Every gear rise ran in its new fans the same way.
- P5 FAIL, dev Rejoin case:
  - At DevHooks Rejoin the player's Fans attribute persists, so the owner settles one frame before FansVisible rises.
  - 13 fans ran in from their side starts (net 0 from rest).
  - Review round 2 #8 (RunInSettleSeconds 1) covers this, so it is to be re-run.
- P6 PASS: RivalPanel X 0.4375 = ClientState.wallDockX() (booth centre X -12).
- P7 PASS:
  - rivalPlay("win") -> true; yaw from 0.23 s, full 360 at 1.38 s; roll up to 5.38 degrees, last at 2.98 s; the rig back at rest exactly.
  - Rival_Bow played 8.27 s after Rival_Spin (speed 0.58), as the clip ended.
- P8 PASS:
  - A swap at a track's end: VenueDoors + MovingDayCard at old beat 129.01.
  - Roll call on the next track: GearTest_lightbars 0.01, haze 1.02, speakers 2.02 (vol 1.5), confetti 3.03.
- P9 NOT RUN: DesktopHint only shows on the first track after a join. Next session, first thing.
- P10 PASS: Ticker.Visible forced true lifts ToastStack from Y 0.9700 to 0.8823, its bottom exactly 8.0 px above the ticker; it goes back to 0.9700.
- P11 PASS: tickerY(0) 0.96 (rest Y), tickerY(0.5) 0.93, tickerY(1) 0.90 (LetterboxY).
- P12 PASS, in a boss Gap:
  - setShowtime cinematic at -5.90: HoloTagButton Active/Interactable false at -5.85; GoalChip and BeatRing hidden at -5.67.
  - Back by themselves at -1.61 (due -1.64), with the moment still cinematic.
- P13 PASS, in Gaps:
  - playShot VenueHero frames (-12, 13, 18) at fov 52 and goes home at -1.61.
  - releaseShot goes home. fadeShot VenueCrane cuts 0.18 s in (overlay min 0.50); fadeShot(nil) home.
  - Unknown shot -> false.
  - During Playing a shot goes home at once (by design).
- P14 PASS:
  - FOV 50.00 -> 48.00 after 8 zone beats, back to 50.00.
  - ZoneTrail shows 3 rings and hides 0.98 s after setZone(false) (2 beats = 0.96 s).
  - Near rigs Crowd_Groove x12 -> Crowd_FistPump x12 in the zone -> Crowd_Groove x12.
- P15 PARTIAL:
  - DJ_Scratch on the beat after the x2 step (ComboStep 61.10 -> scratch 62.03). The x3 step's scratch did not show: the track ended on its step beat.
  - djLoop was outside the approved hook scope.
- P16 PASS:
  - holdArrivals kept the 2 new fans of Fans 10,000 (FansVisible 16 -> 18) from running. runIn(4, "back") -> 2, both ran 12.9-13.0 studs from behind.
  - Lights:
    - The hold darkened NeonArch, BackGlow and the light bar's Neon (0.67 -> 0.00).
    - snapVenueLight -> 1 (the backdrop back), -> 2 (the light bar back), -> 0.
    - holdVenueLights(false) restored all.
- P17 PASS:
  - sweepSpot -> true, lit at 3.00, aim along the bar 0.00 / 0.20 / 0.67 / 0.98, then off and home.
  - cancelSweep: off and home.
  - fireAll -> no GearTest or FogHiss sound.
- P18 PASS with a finding:
  - Without Showtime, these all showed: MovingDayCard, BossResultCard (boss win), ShoutBanner, the VenueBooked toast, VenueDoors, BossRewind, BossToms, and VOLT's Rival_Challenge intro then Rival_Groove.
  - Finding: the intro plays on the old track's tempo, at speed 0.86 after groove and 0.93 after neon, not the ~1.05 of the S2 #9 decision. The panel shows from ClientState's deferred section flush, which runs before onRender's applyTrack.
  - Fix prepared, not committed: StageFx cues that intro from stepRival on the same frame's render (introPending).
- P19 PASS:
  - CountTick vol 1.500; GearTest_speakers 1.500.
  - Crowd bed 0.2400 at the Club booking (no change) -> 0.3200 at the swap's landing (Backdrop "club").
- Observation (LOW, for S4 or the architect): runIn(booth, from, count) with nothing waiting re-runs already-visible fans by teleporting them to their side start (2-3 studs at the pit edge) before they run back.

PENDING (nothing of this is in Studio; no commit was started):
- Review round 2 fixes: none applied in Studio yet. Prepared locally in the scratchpad (s3p2b/src):
  - The reviewer's 30 edits (#1-#8, #10, #11, #12), applied to the reviewed base, reproduce review2-verify byte for byte.
  - Plus #9 option 2 (Balance.Set.BossGapSeconds 6.5) and the P18 intro fix in StageFx.
  - Not yet linted, uploaded or hash-checked. On resume I re-check every live hash before any write.
- Then:
  - The gate preview.
  - The play re-runs: P2, P8 and the reviewer's #2 check (book a venue, two more tracks, near fans on Crowd_Groove in the second Gap and on beat 1 of the third track).
  - P5 dev Rejoin (#8), #1 readiness (no Showtime: the fallbacks still run), #3 creep blend, #4 fadeShot, #6 sweep start, P9, P15 x3, and P18 intro speed.
  - The final Phase 2 report with sizes and hashes.

WAITING ON AIDEN:
- No new gate. The existing studio_ui ask (save the place) covers these writes.

PLAY SESSION STOPPED: yes (get_studio_state: Edit)
PAUSED (Phase 2 not complete)

=== SCRIPTER REPORT ADDENDUM: PHASE 2 FINAL (review round 2 applied, play checks) ===
Cycle: 2, luau-scripter run S3, PHASE 2 (play sessions allowed), resumed after the pause
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (Studio restarted during the break; place "music game", placeId 106505494394351, universe 10772403712; Team Create)
Report path: T-Interactive/games/drop/reports/c2/luau-scripter-s3-client-hooks.md (appended under PHASE 2 PROGRESS AT PAUSE)
Mode: B targeted fixes (review round 2) + verification (play checks)
Task:
- Apply review round 2 (#1-#8, #10-#12), Balance.Set.BossGapSeconds 6.5 (#9 option 2) and the no-Showtime VOLT intro tempo fix.
- Re-run every check those touch, plus the reviewer's #2 cheer check, P5 after #8, P9 and the P15 x3 retry.

Studio at the end:
- Edit mode (get_studio_state); 30 scripts, 849,304 B.
- No ClientTestHook or ClientTestHookCall anywhere; no leftover shared tables; Workspace holds Map, Terrain and Camera.
- Nothing saved or published.
At the resume, all 30 scripts hash-matched my Phase 2 record (844,607 B) before anything was written.

SCRIPTS MODIFIED (Phase 2):
Lines are newline counts; hashes are FNV-1a 32 of the Studio Source, each equal to its linted local file.
- Commit 2 (12 files, one all-or-nothing hash-checked commit):
  - It carries the reviewer's exact blocks: applied to the reviewed base they reproduce review2-verify byte for byte.
  - Plus #9, the intro fix and one header comment.
  - It replaces commit 1's versions of my items 1-3 wherever they overlap.
- Commit 3: one CrowdFx fix found in play.
- ReplicatedStorage.Shared.Config.Balance (ModuleScript; 742 -> 748 -> 750 lines; 33253 -> 33627 -> 33821 B; c09d7a51 -> b236080a -> 253cbd23):
  - Set.BossGapSeconds 6 -> 6.5 (#9).
  - Ui.GhostRingTransparency 0.5 and Ui.GhostRingThickness 2 (#10; commit 1's GhostRingThicknessPx is gone).
  - Showtime.ZoneExitBeats 2 (#10); Showtime.RunInSettleSeconds 1 (#8).
- ReplicatedStorage.Shared.Config.Content (1547 lines; 46680 -> 46583 -> 46604 B; 9b1681f2 -> fcfc1fac -> 5ba115d2) — #11's two comment lines.
- Client.AnimSync (566 lines; 19126 -> 19106 -> 19106 B; 65eff4af -> d4fa87c9 -> 94cb7423) — #11's comment line.
- Client.CameraRig (510 -> 524 lines; 18364 -> 18292 -> 18871 B; 5998256c -> cb043033 -> e3d0c710):
  - #3: the zone creep is folded into the booth pose before the blend.
  - #4: fadeCut without an overlay takes the pending shot.
  - #10: ZONE_EXIT_BEATS from Showtime.ZoneExitBeats.
- Client.ClientState (2378 -> 2379 lines; 79638 -> 79751 B; 5fc26163 -> 5d322183) — #1: the readiness comments (DropClient sets it).
- Client.CrowdFx (1645 -> 1679 -> 1686 lines; 54838 -> 56292 -> 56656 B; eee858e4 -> 1e87f34d -> 1cd6abb8):
  - #2: the cheer is a window on one track clock, dropped on Track; beat < 0 counts as past the end.
  - #8: settledOwner with RunInSettleSeconds.
  - Commit 3: an OwnerUserId change resets the settle (see P5).
- Client.Hud (1825 -> 1820 -> 1825 lines; 63052 -> 62795 -> 63130 B; cfa70900 -> e6008eb0 -> 1058152b) — #10: GHOST_* and ZONE_EXIT_BEATS read Balance.
- Client.MusicSync (419 -> 470 -> 453 lines; 13512 -> 15617 -> 15019 B; 60fe8b2a -> b6188b61 -> 10083878):
  - #12: the reviewer's stageVenue/watchStage block replaces mine.
  - The header comment now describes the room-follow behaviour; the block had left the old "your venue's crowdBedMult" text.
- Client.Panels (1134 -> 1136 lines; 38560 -> 38715 B; 3f27e5d8 -> 86d8d9ea) — #5: no scroll save while a pop-in is restoring.
- Client.Sfx (258 -> 265 lines; 8714 -> 8937 B; 74092ff9 -> 2b11d98f) — #7: playThen follows Ended or Stopped, whichever fires first.
- Client.StageFx (3907 -> 3927 lines; 120563 -> 121708 B; e4b9447f -> e165eed1):
  - #2: the roll call treats beat < 0 as past the end.
  - #6: the sweep's clock starts when its light may come on.
  - #11: the StageFx:44 comment.
  - P18 fix: the no-Showtime boss-Gap intro is cued from stepRival on the same frame's render (introPending), so it runs on the boss clock.
- StarterPlayer.StarterPlayerScripts.DropClient (LocalScript; 349 -> 367 lines; 12466 -> 13178 B; 0dc2d4b0 -> aae2d116) — #1: readiness is set once, after the start loop, only when Showtime started.
Not written in Phase 2: Notify dcfb7ee2, HoloShop 40eee5b3, BeatInput faa99b65, ButtonFeel 398ef14e, and every server and S2 file (Assets 5dc0b800, StageService 14b9d30d, Main 421f4246, the rest unchanged).

METHOD (every commit):
- Local edits, then StyLua --check clean and Selene 0/0/0 with the drop's configs.
- Byte-offset hunks; a dry run on the live Sources: before-hash, replay, target bytes and FNV.
- A fresh-clone sandbox load:
  - commit 2: 21 checks ok, including the new Balance rows, all 13 modules, DropClient compiling, showtimeReady false at load, and the Hud fade out and back;
  - commit 3: 13/13 requires.
- The commit re-checked every live hash first, then set Source and read back each file.
- Every chunk opened with the place assert.
- Scratch mirror-gate on the full tree after commits 2 and 3: MIRROR GATE PASSED, 30 scripts, 0 findings in all six gates (remote-audit 6 handlers / 6 callers).
- The live tree after commit 2 equals the gate tree byte for byte (848,940 B), and after commit 3 it is 849,304 B.

INTERFACE CONTRACT CHANGES for S4 (no public signature changed):
- #1: Showtime must NOT call ClientState.setShowtimeReady.
  - DropClient sets readiness once, after its start loop, only when Showtime's require, init and start all succeeded.
  - A Showtime that fails anywhere in its boot leaves every fallback running.
- Balance rows S4 may read: Ui.GhostRingTransparency, Ui.GhostRingThickness, Showtime.ZoneExitBeats, Showtime.RunInSettleSeconds. Set.BossGapSeconds is now 6.5.
- CrowdFx.runIn's pending arrivals now count only RunInSettleSeconds after the owner settled (#8); the signature is unchanged.
- StageFx: without Showtime, the boss-Gap intro plays one frame later, on the boss clock. With Showtime, rivalPlay("intro") is unchanged.

PLAY CHECKS. Three sessions in all, each stopped with get_studio_state Edit:
- Session 1: before the pause, with the old studio id; results in the pause section.
- Session 2: after commit 2.
- Session 3: after commit 3.
Every session's console held only the two known lines (PlayerData Memory mode; PlayerModule late). No error and no warning came from these scripts.
- P0 — Client-datamodel requires are fresh copies, so the approved test hook was used: tools/client-test-hook.luau. It was installed at runtime in sessions 1 and 2, removed before each stop, and in Edit no instance exists.
- P1 PASS (sessions 1-3): ModulesStarted 13, ModulesSkipped "ShowFx,Showtime".
- #1 PASS (session 2):
  - The hook's ClientState.showtimeReady() reads false with no Showtime module.
  - Every fallback ran: VenueDoors and MovingDayCard at the swap, the VenueBooked toast, ShoutBanner, BossResultCard after the boss loss, VOLT's intro.
- P2 PASS (sessions 1 and 2): CountTick vol 1.500 on raw beats -3/-2/-1 of every Gap; CountLabel 3/2/1 (size 34), then GO (size 28) leaving at once; CountHint shown; TapHint hidden.
- P3 PASS (session 2: about 16,000 normal and 500 ghost ring frames):
  - normal: 0-0.1 = 0.667-1.000 | 0.1-0.2 = 0.334-0.667 | 0.2-0.3 = 0.000-0.333 | 0.3+ = 0
  - ghost (ChromeShade, thickness 2 = Ui.GhostRingThickness): 0.84-1.00 | 0.67-0.83 | 0.51-0.67 | 0.500
- P4 PASS (session 1; StageFx tier code unchanged since): TierRing 19.80 for 0.6 s, TierGlint rate 0.30, silent, no ring at clones.
- P5 PASS after #8 and commit 3:
  - Session 2: gameplay rises (Fans 150, the four gear) ran in at path = net 10-12 studs.
  - The dev Rejoin still ran 13 fans in. The owner's 0-and-back flicker reaches the client inside one render frame, so the polled settle never reset.
  - Commit 3 resets the settle on every OwnerUserId change event.
  - Session 3: Fans 150 ran Fan05/06 in (9.9 / 11.9 studs). The dev Rejoin (owner 0 -> back, FansVisible 4 -> 6) ran nothing in. Fans 1000, 2.5 s later, ran Fan07/08 in.
- P6 PASS (session 1): RivalPanel X 0.4375 = wallDockX(); session 2 shows the same 0.438.
- P7 PASS (session 1): full 360 turn by 1.38 s, a wobble of at most 5.38 degrees ending at 2.98 s, the rig back at rest, then Rival_Bow.
- P8 PASS (session 2, Club booked at beat 121 of the groove):
  - VenueDoors and MovingDayCard at old beat 129.00.
  - Roll call GearTest_lightbars 0.01, haze 1.01, speakers 2.01 (vol 1.5), confetti 3.01 on the next track.
- #2 cheer check PASS (session 2), the reviewer's check:
  - In the 10 s swap Gap the near fans stayed on Crowd_Groove x12.
  - Crowd_Cheer x12 from beat 0.29 of the next track, back to Crowd_Groove x12 at 4.27 (4 pieces).
  - The second Gap (the boss Gap), beat 1 of the third track (boss1), the boss row, the after-boss Gap and the next track: Crowd_Groove x12 throughout, with no change logged.
- P9 PASS (session 3, first track after the join): HoloTag false -> DesktopHint true; HoloTag true -> DesktopHint false in the same frame; false -> true again.
- P10 PASS (session 1): ToastStack's bottom exactly 8.0 px above a visible Ticker, and back.
- P11 PASS (session 1): tickerY 0.96 / 0.93 / 0.90.
- P12 PASS (session 1): the cinematic fade out, then back at countInStart - 0.4 with the moment still on. Re-checked by the commit 2 sandbox.
- P13 PASS (session 1): playShot, releaseShot, fadeShot and fadeShot(nil); an unknown shot is refused.
- #3 PASS (session 2), zone on, then a Gap:
  - FOV 48.00 (crept).
  - playShot VenueHero blends 48 -> 52 (largest frame step 0.194).
  - releaseShot blends 52 -> 48 (step 0.178), ending on the crept FOV with no snap.
  - Zone off: 48 -> 50 (step 0.046).
- #4 static only: every client has TapGui.CameraFade, so the no-overlay branch cannot run; the block is the reviewer's.
- P14 PASS (session 1): creep -2.00, ZoneTrail with 3 rings, near rigs Crowd_FistPump in the zone.
- P15 PASS (session 2, AutoGroove on boss1):
  - Combo 8 at beat 52.00 -> DJ_Scratch at 53.02.
  - Combo 24 at beat 73.00 -> DJ_Scratch at 74.03.
  - The x4 (top) step played no scratch.
  - djLoop was outside the approved hook scope.
- P16 PASS (session 1): holdArrivals plus runIn(4, "back") 12.9-13.0 studs; holdVenueLights and the snaps 1 -> 2 -> 0, governed.
- P17 PASS (session 1); #6 (session 2):
  - sweepSpot started at 0.00 when lit, both right after fireAll and right after a governed light hold.
  - The governor never actually delayed the light in either try (lit 0.01-0.02 s after the call), so the delayed path is verified statically.
- P18 PASS with the fix (session 2): VOLT Rival_Challenge in the boss Gap at speed 1.046 (read from his Animator) and 1.05 (recorder). Session 1 showed 0.86 / 0.93.
- #9 PASS (session 2):
  - Boss Gaps of 6.46 s (natural) and 6.50 s (DevHooks Track).
  - The after-boss Gap stays 7.96-8.0 s; the swap Gap stays 10 s.
- #5 static only (Panels' pop-in timing).
- #7: the Ended path played CrowdAww (vol 1.5) then Applause 5.67 s later after a boss loss. The Stopped path is static: no key has a stopAfter on CrowdAww.
- P19 PASS (sessions 1 and 2, #12): the crowd bed held 0.2400 through the booking and became 0.3200 in the frame the backdrop turned "club". CountTick 1.5, GearTest_speakers 1.5.

ISSUES (Phase 2; still open):
#P2-1 [LOW]: runIn with a count teleports already-visible fans to their side start before they run back
Location: Client.CrowdFx runIn (the "nothing waiting" milestone branch)
Expected: a smooth re-run.   Actual: session 1, runIn(4, "sides", 3) jumped the two edge fans 3 studs outward in one frame, then they ran back.
Impact: cosmetic; only when S4 calls runIn with a count (the 18-fan milestone).
Fix: architect or S4 — choose whether the milestone hops in place instead. I left it as contracted.

#P2-2 [LOW]: #4's no-overlay branch, #5's pop-in timing, #6's delayed-light case and #7's Stopped path were not exercised in play
Location: CameraRig fadeCut, Panels hidePanel, StageFx sweepSpot, Sfx.playThen
Expected: runtime proof.   Actual: each needs a condition the place does not produce today: no CameraFade, a close mid pop-in, a governor wait, a stopAfter on CrowdAww.
Impact: none known. Every block is the reviewer's and lint-clean.
Fix: luau-reviewer — accept as static, or name a harness.

#P2-3 [INFO]: CameraRig's booth pose is a new table every frame
Location: CameraRig boothPose (Phase 0) and #3's creep pose
Expected: no per-frame allocation (the brief).   Actual: Phase 0's boothPose and lerpPose already allocate per frame; #3 adds one small table per frame only while In The Zone.
Impact: negligible.
Fix: none unless the reviewer wants a pooled pose.

Earlier issues: #1 (strict types unchecked) stands. #2 (named constants) is closed by #10. #3 (S2 #10) is closed by S2 2b-1's Main check; Showtime's Print fallback is S4's. #4 (reviewer-1 #6) is closed by #12. #5 (VOLT bow vs hold) stands for the architect (reviewer-1 #4).

WAITING ON AIDEN:
- No new gate. The existing studio_ui ask covers these writes: save the place once the Showtime build is verified.

PLAY SESSION STOPPED: yes (get_studio_state: Edit)
TOTAL: 12 scripts written in Phase 2 (commit 1: 6, commit 2: 12, commit 3: 1, overlapping), 15,425 lines in their final versions
READY FOR REVIEW
