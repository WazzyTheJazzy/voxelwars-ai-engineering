=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 1 re-check (in play)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704; id unchanged, no Team Create drop)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-feel-fix1-recheck.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (C153 spec); change list = luau-scripter-feel-fix1-prep.md (Revision 4, Revision 3 re-check block, "Re-check plan") and luau-scripter-feel-fix1-apply.md
Task: prove FEEL fix round 1 in play (C153 7/7, frame strips, regressions)
Foreman gate: PASS (mirror GMfx11794764756, 147 scripts, totals clean, commit b93e32ef)
Change scope: CODE (10 scripts + WearSparkle template: load-before-swap, motion rows, sparkle, heading, sound rows, rules, match-look hold)

How I mapped Test 1-8 (this was an in-play re-check, not a structural cycle): T1 session start state (digest, lock, display); T2 the 10 changed scripts proven live by C153 and the strips; T3 remotes (Locker_Equip via real Main click, clientEvidence/harness path); T4 what the player sees (frame strips); T5 room UI by real clicks (chips, cards, Main, Secondary, match toggle, Close); T6 C153 7/7 plus tags/config (Rows, Choice, WearFeel values); T7 memory (Test 7 scene 1) and the regression marks that ran; T8 boot and console, and the clean end state.

MANIFEST: 10 changed scripts + 1 template, 7 C153 marks, 1 Balance block (WearFeel), room ScreenGui paths under PlayerGui.HubPanels.LockerPanel; part budget unchanged (not re-measured); memory cap 150 MB

SESSION FACTS
- Before play: foreground window "VoxelWars - Roblox Studio" (GetForegroundWindow); no game process (only Battle.net, steamwebhelper launchers); Edit state; 147 scripts, digest 470214779 (matches); DevPlayLock nil, claimed "fx1-recheck 1794768561".
- Client RenderStepped 45/s, viewport 2554x1153, ProfileLoaded true. Frame strips ran at about 11 captures/s (PrintWindow).
- Ending: play stopped (get_studio_state = Edit only), DevPlayLock nil, 147 scripts, digest 470214779 again, no WardrobeClone / CutsceneStand / WearSparkleBox / AgentHelpers. No script or world edit, no save, no publish, no OS input.
- Profile restore: t153End differences [] (twice: after the main run, and after the Take off / reveal test), t152End differences [] (restored true, probes 0). Player attribute DevKitSale was set true on the Client only and left in that play session (gone with it).

Test 1. Game Structure:        PASS
   Digest 147 / 470214779 before and after; harness (VoxelTest.HarnessCall, FeelHarness, WardrobeProbe, AudioProbe, CutsceneProbe) all answered; lock claimed and cleared.
Test 2. Scripts Substance:     PASS
   The 10 changed scripts are live (WardrobeStage load gate present: Debug().load.last reports id, waited, fetchAtTap, fetchAtSwap; WardrobeRules new checks run in C153 Choice).
Test 3. RemoteEvents:          PASS
   Real Main click on the Beanie fired Locker_Equip and server Cos_Head read Head_Beanie within 1.5 s; Take off cleared Cos_Outfit. No purchase prompt appeared.
Test 4. World/Spatial/Path:    FAIL
   See issue #1 (HIGH): after the swap the render shows the old slot empty or half-dressed for 1-2 captures even though the gate passed.
Test 5. UI Structure:          PASS
   LockerButton, LookTab, HeadChip/CapeChip/OutfitChip, ItemCard_*, ActionBar.MainButton/SecondaryButton, StageControls.CloseButton/MatchLookToggle all reachable and working by real clicks. Note issue #3 (Back to mine is not reachable for outfits).
Test 6. Tags/Config Wiring:    PASS
   C153 7/7, controls 7/7 failed as expected, FeelMarks 7 (details below).
Test 7. Performance/Content:   PASS
   Room peak 108.92 MB GraphicsTexture with real try-ons (start 106.06, end 106.92) against the 150 MB cap.
Test 8. Server Boots Clean:    PASS
   Console shows "[VoxelWars] Server ready with 6 modes", no script error from the game. Only game-adjacent lines: ContentId 85397430223604 / 85871465903650 "No asset content representation" and the expected rbxassetid://1 (C153 Rows BAD_ID control) and "a planned error" (C51 control). The Stack Begin lines are my own failed sampler chunks (wrong enum name), not the game. See issue #6.

## 1. C153 7/7 (each control first; evidence forwarded as the probe returned it)
- t153Begin: ok, locked Head_FlameHalo, granted Head_Beanie, wear Cape_Starfall / Head "".
- Flap: C153FlapArm, then real S + LeftControl sprints (start, release 0.5 s, start inside the gap), then C153Flap: live 2, fixtures rising true and held/noCape/voxelCape/quiet/kitOff false, control FlapEverySprint failed (noCape true). PASS. (gapped read 12 this time against 0 in F1; the pass rule is live 2.)
- Real clicks: room open, LookTab, HeadChip, Beanie: State.load.last id Head_Beanie, timedOut false, waited 0.358 s, statuses Success 2, fetchAtTap Success 2, fetchAtSwap Success 2. MainButton: server Cos_Head Head_Beanie. CapeChip, Cape_Phoenix: waited 0.052, fetchAtTap Success 8, fetchAtSwap Loading 7 / Success 1 (see #1).
- Played: first run ok false because MY real Main click had already put the Beanie on (the probe needs it unworn: its wear half read Equip 0). Reset the worn Head by metaGrant wear Head "" and re-ran: ok true (control TryOn 1 / WearCloth 0 failed as expected; Beanie WearCloth 1; locked FlameHalo WearMetal 1 + WearRare 1; Phoenix WearCloth 1 + WearRare 1; Title TryOn 1; Main Equip 1, Wear 1, WearCloth 1, cosHead Head_Beanie). Only the second reading was forwarded. Driver order issue, not a game fault (see #7).
- Sparkle: ok. Control (SparkleAnyRarity) Beanie got a Wear box, failed. Beanie Room burst, count 12, colour fff6e6,fff6e6 (neutral cream, as required). Phoenix Wear 12, ffb02e, box 2.360x3.521x0.602 vs cape 2.052x3.061x0.524. Prism Wear 14, six gradient colours. frame total 24, burstsInAFrame [true,true,false], reduced: no burst.
- Motion: ok. Control (reduced) Beanie lift 0.009 (no lift), inactive. Beanie first frame active with lifts 0.45 / 0.45, final 0 and seated. Cape folds 36 x5 at start, 0 at 0.49 s, 23 samples, 0 sample fails. Outfit (match look off): first frame every lift 0.35, window (0.087 s) torso 0.149 < arms 0.318 < legs 0.35, final 0 and inactive; matchLookMoved false.
- Rows: C153RowsStart then C153Rows (done, 15.5 s): ok true; control BAD_ID loaded false (Failure). Changed rows: WearRare 9126071452 onset 0.043, loudness 38.24, heard 0.6 (ratio 1.2); TakeOff 9113820124 onset 0.043, loudness 49.66, heard 0.3 (ratio 1.2), volume 0.2; Swish 9119703221 volume 0.4, onset 0.044, loudness 10.554 (thin margin, #5); Wear onsetJudged false, onset 0.132, loudness 25.20; RoomTone loop true, TimeLength 36.011, no onset / loudness. Other 7 rows unchanged (onsets 0.043-0.065).
  - Forwarding note: my first send of the Rows evidence had one retyped value wrong (TurnTick ratio 1.2 for 1). I noticed at once and re-sent the whole string with the probe's value (ratio 1) before the check ran; the check used the corrected copy. This is the same class of slip F1 recorded; evidence still goes by hand-copy because a Client chunk cannot hand a value to a Server chunk any other way.
- Stands (after a real Close and the camera hand-back: Server wait 7 s, Client CameraType Custom, no Wardrobe folder): ok true. Heading control failed: KitFaceDefault frontDot -0.915 (Gambeson), helmFrontDot -0.941. Real: outfitHeading rest 0.915 / still 0.915; helm.heading rest 0.941 / still 0.941 (both > 0.5). Crown: built unparented, anchorError 0.0005 at rest, yaw -180 at the half turn, still1/still2 equal. Cape hanger backDot 0.928, anchorError 0. Gambeson gearAdded 2, band d8d8d8. Title sways -158 to 162. Reduced: rise 0, slide 0.
- Server check C153: {"ok":true,"evidence":"FeelMarks 7 of 7; controls=7/7 failed as expected; Rows=pass | Choice=pass | Played=pass | Sparkle=pass | Motion=pass | Stands=pass | Flap=pass","pass":true}. FeelMarks attribute 7. Choice includes the two new WardrobeRules checks (Load.MaxSeconds, Sparkle.RoomColor) with ValidateRows 0; its control still gives at least 1 problem (it passed as a mark).
- t153End: restored true, differences [].

## 2. Frame strips (PrintWindow, 11/s, tap and swap times from State.load.last; stills in wardrobe-art/feel-fix1/)
Contact sheets: fx1-sheet-beanie-first-tap, -phoenix-first-tap, -stargazer-first-tap, -prism-first-tap, -plaid-first-tap, -gambeson-first-tap, -match-look-tank-first-tap, -match-look-tap-worn-card, -gambeson-reveal-heading, plus a mannequin crop and 8 single stills.

| first tap | waited | fetchAtTap | fetchAtSwap | statuses | what the frames show |
|---|---|---|---|---|---|
| Beanie (hat) | 0.358 s | Success 2 | Success 2 | Success 2 | bare head with hair until swap; at swap+0.083 s the hair is gone, NO hat yet, a few sparks (bald frame); hat first drawn at +0.173 s, lifted with a gap above the head; +0.35 s sparks cream/white four-point stars, no gold; +0.65 s seated |
| Phoenix (cape, Back) | 0.052 s | Success 8 | Loading 7, Success 1 | Success 14 | old Starfall gone at +0.042 s and NO new cape drawn (blank back, one capture); Phoenix visible and flung out at +0.129 s |
| Stargazer (Epic hat) | 0.332 s | Success 3 | Success 3 | Success 4 | hat already drawn at +0.022 s, high, pink sparks round it about as large as the Beanie's stars, for about 1 s; no blank |
| Prism Halo (Mythic hat) | 0.052 s | Success 4 | Success 4 | Success 6 | halo drawn at +0.066 s lifted; gradient sparks (gold/green) above it; no blank; later the clone's head turns (the #8 head turn, LOW) |
| Plaid Cloak (cape) | 0.419 s | Success 7 | Success 7 | Success 12 | cloak drawn at +0.044 s with rows folded, unrolling by +0.14 to +0.3 s, cream sparks, settled by +0.9 s; no blank |
| Gambeson (outfit, look off) | 0.048 s | Success 6 | Success 6 | Success 10 | base clothes until swap; Gambeson drawn at +0.062 s, legs lifted at +0.134 s, settled by about +0.4 s; no blank |

- Hat gap and outfit lift (#2): Beanie shows a clear gap between brim and head at +0.173 s and seated by +0.65 s; no frame dipped into the head. Gambeson legs visibly lifted early, settled by +0.4 s. PASS (probe numbers also match: 0.45 / 0.35).
- Sparkle by rarity (#3): Common cream/white, Epic pink and as large as the Common, Mythic gradient. Phoenix (Legendary, Back) was not seen outside the cape's outline in the captured frames: the burst is orange sparks at the head and collar, and the cape is drawn only from +0.129 s; I cannot confirm the "outside the cape outline from +0.1 to +0.6 s" wording from these 11/s frames. Sparks were drawn with no piece present at Beanie +0.083 s (see #1).
- Reveal heading (#4), Gambeson on the hand-turned clock, crop frames about 0.43 s after each Seek: 4.3 s front (face, buttons, belt, Knight shield toward the camera), 5.5 s back, 7.0 s front. At 3.8 / 3.9 / 4.0 / 4.1 s nothing is visible through the chest's front. The numbers (frontDot +0.915, helm +0.941) are the proof; the frames agree.
- Match-look strip (Revision 4): match look on (Knight, Gambeson tried on first). Before the swap the frames show the Gambeson with the Knight shield (never a bare body under gear): PASS for that part. State after the tap: tryOns Outfit Outfit_Tank_BulwarkBrigandine, matchLook true, label "In a match as Tank", waited 0.039 s, fetchAtTap Success 6, fetchAtSwap Loading 5 / Success 1. Frames: at the swap (+0.004 s) and +0.094 s the clone shows the base teal shirt and blue legs with only the Tank's pauldrons and gloves drawn (gear without outfit); the Tank outfit appears fully at +0.167 s. That breaks the plan's "the swap frame shows the Tank outfit and the Tank's gear together" (#1).
- Take off (Outfit worn via metaGrant wear, look on): Cos_Outfit "" afterwards, tryOns without Outfit, label "In a match as Builder" (the player's own class), stage shows base body with Builder gear. PASS.
- Back to mine: NOT RUN as written. All 8 outfit rows are locked (cards "NEW", none owned; product-only), so WardrobeRules gives Secondary None for them and the button is never visible for an outfit (#3). The nearest reachable path, tapping the worn Gambeson card while the Tank was tried on under the match look, gave: label "In a match as Builder", Secondary "Take off", the Tank gone, the clone showing the base body with Builder gear (no Gambeson cloth drawn under the Builder look). That is consistent with classForLook() (it follows the tried-on outfit, else EquippedClass), but whether a worn Knight outfit should disappear under the Builder look needs a ruling.
- Hat-off case: NOT RUN (needs a cold session before the join preload; accepted by code read, as the prep says).

## 3. Regressions
- C152 10/10: t152Begin ok; C152Hair, Cull, Cards, Mythic, Hinge all ok and forwarded; t152Server all pass; check C152 {"evidence":"WearMarks 10 of 10; controls=10/10 failed as expected; pending 0","pass":true}; WearMarks 10; t152End restored, probes 0, differences []. (Server-side Mythic control read false in the t152Server pre-answer, then true in the tally once the client evidence arrived: normal order.)
- C50: client reading 460 samples, 10 times, all digests equal across every crate and case; forwarded verbatim; check C50 {"evidence":"samples=460 times=10 failed=[] first difference: nil","pass":true}. The F1 Wood Common bloom mismatch did not recur.
- C51: all 8 exits ok, enteredStage true, fallback2D true; check C51 {"evidence":"exits=8 fallback2D=true failed=[]","pass":true}.
- Test 7 scene 1: peak 108.92 MB (start 106.06, end 106.92), 20 real try-ons in two passes plus the first-tap strips; far under 150 MB. The flat-card A/B was not repeated.
- NOT RUN: C133 13/13, C104, C130 8/8 (each a long real-input walkthrough; stopped for session length, and C133 and C130 move the profile), C125 (computer-player's). Say so in the gate: these four stay open.

STATS:
- Parts: not re-measured (no world change this round)
- Scripts: 147 (digest 470214779 before and after)
- Remotes: Locker_Equip exercised; no remote changed
- Tags: not re-measured
- Sounds: 12 rows judged (all loaded, onset and loudness per rows above)   Bad asset ids: 0 from the game (rbxassetid://1 is the Rows control; 2 unexplained ContentId lines, #6)
- Console at boot: 0 game errors, 0 warnings from game scripts; 2 distinct ContentId failures
- Studio calls used: about 120 (strip and probe heavy)

ISSUES FOUND: 7

#1 [HIGH]: Load-before-swap does not stop a blank or half-dressed frame at the swap (render side)
Location: StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage (putOn / load gate), seen with Wardrobe's tap path; frames fx1-sheet-match-look-tank-first-tap, fx1-tank-swap+0.004s-gear-without-outfit, fx1-beanie-swap+0.083s-bald-no-hat-blank, fx1-phoenix-swap+0.042s-no-cape-blank in wardrobe-art/feel-fix1/
Expected: from the swap frame on, the new piece is drawn with its motion and sparkle; every frame before the swap shows the old state; under the match look the swap frame shows the Tank outfit and its gear together; no sparks round an empty slot.
Actual: the gate reads Success at the tap (fetchAtTap all Success) and often at swap, but the render still lags: (a) Tank outfit under match look: swap and +0.09 s frames show the base shirt and legs with only the Tank gear (about 0.15 s, 2 captures), State fetchAtSwap Loading 5 / Success 1; (b) Beanie: at swap+0.083 s hair hidden, hat not drawn yet, sparks already at the head, hat first at +0.173 s; (c) Phoenix: one capture at +0.042 s with the old Starfall gone and no cape, fetchAtSwap Loading 7 / Success 1. Stargazer, Prism, Plaid and Gambeson swapped clean. This is the prep's own ISSUES #1 case, and it happens on first taps of never-shown pieces.
Impact: a visible one to two frame flash of a bald head, a missing cape or an outfit-less body under gear on a try-on, which is exactly what load-before-swap was meant to remove; worst under the match look.
Fix: luau-scripter, then luau-reviewer. Make the gate wait on the clone that is actually shown, not on the template fetch: keep the old piece (and the held look) until the new piece's parts report ContentProvider status Success on the parented copy (the fetchAtSwap table should read all Success), or hold the swap two render frames after parenting, and drop the Sparkle/TryOn start by the same frames. Re-strip Beanie, Phoenix and the Tank match-look tap; fetchAtSwap all Success and no capture without the piece.

#2 [MEDIUM]: First-tap wait is 0.33-0.42 s even when everything is already Success at the tap
Location: WardrobeStage Debug().load.last
Expected: with fetchAtTap all Success the gate adds 1-3 frames (prep, Revision 4).
Actual: waited 0.358 (Beanie), 0.332 (Stargazer), 0.419 (Plaid Cloak), all with fetchAtTap all Success; other first taps waited 0.04-0.05 s. MaxSeconds is 0.5, so Plaid used 84 % of the cap.
Impact: a half-second dead tap on some first taps (sound plays at once, picture 0.4 s later), and little room before a real timeout.
Fix: luau-scripter: find what the gate waits on after Success (likely the parented copy of #1) and fix with #1; then re-read waited on the same first taps.

#3 [MEDIUM]: "Back to mine" cannot be reached for any outfit, so Revision 4's block K was not proven in play
Location: ReplicatedStorage.Shared.WardrobeRules ActionCase (Secondary BackToMine needs an owned, tried-on row); Wardrobe.backToMine
Expected: the plan's Back to mine step (player's own outfit under the player's own class look, stage and label agree).
Actual: all 8 outfit cards are locked (NEW, product-only), so the Secondary button is None. Take off (block J) was proven (Cos_Outfit "", label Builder, Builder gear). The worn-card tap path also gave label Builder with no Gambeson cloth drawn under the Builder look.
Impact: block K stays unproven live; and it is unclear whether a worn Knight outfit should vanish under another class's match look.
Fix: architect / Game Master: rule whether a worn outfit shows under a different class's match look; luau-scripter: if Back to mine is meant to be reachable for outfits, add a harness path (an owned outfit grant through the kit harness) so the next re-check can tap it.

#4 [MEDIUM]: Regressions C133 13/13, C104, C130 8/8 not run; C125 left to computer-player
Location: n/a (session length)
Expected: the Re-runs list in the prep.
Actual: not run (see section 3). C152, C50, C51 and Test 7 scene 1 passed.
Impact: the first-tap wait (#2) and the load gate touch C133 TryOn/KitOnly/Parity timing; they are unproven live.
Fix: next playtester or luau-scripter session: run C133, C104, C130 after #1 is fixed so they run once on the final code.

#5 [LOW]: Swish loudness margin thin; Wear onset 0.132
Location: Config.Audio.Rows Swish (9119703221, volume 0.4)
Expected: loudness at least 10; Wear exempt from onset.
Actual: Swish 10.554 (5.5 % over the limit, F3 predicted 10.56-10.95); Wear onset 0.132 (not judged, by design).
Impact: a later audio swap or a mix change could tip Swish under 10.
Fix: luau-scripter: accept, or raise Swish to 0.42 if the next C153 run reads under 10.5.

#6 [LOW]: Two ContentId load failures at play start of unknown origin
Location: console: rbxassetid://85397430223604 and rbxassetid://85871465903650, "No asset content representation found while do_not_fallback_to_baseline is set to true" (three times each)
Expected: no failed content loads from the game.
Actual: neither id appears in the script mirror or the reports; origin not located (may be Studio/avatar content). rbxassetid://1 and "Failed to load sound rbxassetid://1" come from the C153 Rows BAD_ID control, and "a planned error" from C51's control (expected).
Impact: probably none; if they are a mesh or texture of the new picks they would be missing art.
Fix: luau-scripter: grep the place (not only the mirror) for those two ids; report if they belong to a WearSparkle or kit asset.

#7 [LOW]: Driver note: C153Played needs the Head slot unworn
Location: reports/v1/luau-scripter-feel-fix1-prep.md re-check plan step 3 and WardrobeProbe C153Played
Expected: the plan's step 3 (real Main click on the Beanie) and step 4 (Played) should both run.
Actual: after a real Main click the Beanie is already worn and Played's Equip/Wear/WearCloth deltas read 0 (ok false). I reset with metaGrant wear Head "" and the second run passed.
Impact: none on the game; a trap for the next run.
Fix: luau-scripter / Game Master: in the re-check plan, say "reset Head with metaGrant wear Head \"\" after the real Main click, before C153Played".

WAITING ON AIDEN:
- None

VERDICT: NEEDS FIXES
