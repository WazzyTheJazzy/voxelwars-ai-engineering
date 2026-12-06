=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 2 re-check (in play)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704; id unchanged, no Team Create drop)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-feel-fix2-recheck.md
Architecture: reports/v1/roblox-architect-wardrobe-feel.md (FEEL spec, C153); change list = luau-scripter-feel-fix2-prep.md (Revision 3, R2.7, section 4, section 5)
Task: prove FEEL fix round 2 (veiled-copy try-on wait, "Quick, then sharpens") in play
Foreman gate: PASS (mirror GMfx21794777611, 147 scripts, commit 1f842341)
Change scope: CODE (WardrobeStage load gate, Theme Load rows, WardrobeRules Load checks)

How I mapped Test 1-8 (in-play re-check, not a structural cycle): T1 session start/end state; T2 the 3 changed scripts proven live by Debug().load.last; T3 Locker_Equip via real Main click (Cos_Head Head_Beanie), harness remotes; T4 what the player sees (frame strips); T5 room UI by real clicks (LockerButton, chips, cards, Main, Secondary, MatchLookToggle, Close); T6 C153 marks + Back to mine; T7 texture memory and regressions that ran; T8 boot, console, clean end.

SESSION CONDITIONS
- Before play: foreground "VoxelWars - Roblox Studio" (GetForegroundWindow); process `deadlock` running in the background (not foreground); Edit; 147 scripts, digest 2384208247 (matches); DevPlayLock nil, claimed "fx2-recheck 1794784216".
- Client RenderStepped: 45/s at session start (viewport 2554x1153, ProfileLoaded true, PrintWindow captures NOT black). During the strips Studio stayed at about 45/s; captures ran at about 11/s (a frame about 90 ms), so a strip resolves a swap to about one capture (+-0.09 s) and cannot show anything shorter than that (the 2-capture-per-swap sampler also adds PrintWindow latency of about one frame: a swap frame can read +0.02 s before it is drawn).
- From the C153 Rows step on, the foreground was Opera (a YouTube tab, the user's own change), not Deadlock and not Studio. Client RenderStepped then read 15/s (270 in 18 s, 15 in 1 s). Deadlock was never in front, so the session continued. The Back to mine strip and later chunks ran at 15/s.
- No MCP timeout, no GPU "Device removed", Studio title never "Error". No OS input, no window moved or focused.
- Ending: play stopped (get_studio_state = Edit only), DevPlayLock nil, 147 scripts, digest 2384208247, 0 TryOnWarm / WardrobeClone / AgentHelpers / Fx2Lab_ strays. No script or world edit, no save, no publish.
- Profile restore: t153End restored true, differences []; kitEnd restore ok true (Gems back to 685, Knight kit buy forgotten). Client attribute DevKitSale was set true on the Client only (gone with the session).

Test 1. Game Structure:        PASS
   Digest 147 / 2384208247 before and after; harness (HarnessCall, WardrobeProbe, AudioProbe, CutsceneProbe) answered; lock claimed and cleared.
Test 2. Scripts Substance:     PASS
   Debug().load.last shows the new fields (rule, drawnMs, textures, trail with phases, afterSwap with meshWaiting): WardrobeStage revision 3 is live. WardrobeRules and Theme Load rows ran in C153 Choice (pass).
Test 3. RemoteEvents:          PASS
   Real Main click on the Beanie: server Cos_Head = Head_Beanie. Take off: server Cos_Outfit "" (Back to mine step 8). No purchase prompt.
Test 4. World/Spatial/Path:    PASS
   All 7 first-tap strips: old state until the swap, new piece drawn and textured from the swap capture, never blank, grey or untextured. See section 1.
Test 5. UI Structure:          PASS
   LockerButton, HeadChip/CapeChip/OutfitChip (OutfitChip shows with client DevKitSale), ItemCard_*, ActionBar.MainButton and SecondaryButton ("Back to mine", "Take off"), StageControls.MatchLookToggle and CloseButton all worked by real clicks. Note issue #3 (a card out of the list's visible area is not clicked).
Test 6. Tags/Config Wiring:    FAIL
   C153 reads 6 of 7: Rows evidence failed 3 of 3 runs (issue #1, HIGH until re-run in front). Flap, Played, Sparkle, Motion, Stands, Choice pass; Back to mine steps 1-9 pass.
Test 7. Performance/Content:   PASS
   GraphicsTexture 109.17 MB after about 20 try-ons, two room visits and the Tank/Gambeson/Back flows (cap 150 MB; round 1 peak 108.92 MB). Flat-card A/B not repeated.
Test 8. Server Boots Clean:    PASS
   Console: "[VoxelWars] Server ready with 6 modes", no game script error. Only expected lines: rbxassetid://1 (C153 Rows BAD_ID control, 3 runs), "a planned error" (C51 control), "Chest_Wood is missing, using the 2D reveal" (C51 fallback), the Assistant plugin version warning. The two ContentId "No asset content representation" lines from round 1 did NOT appear this session.

## 1. First-tap strips (fresh play session; PrintWindow about 11 captures/s; frames in wardrobe-art/feel-fix2/fx2r-*)
Each was a first tap (cold piece, room visit 1) by a real click, read from State.load.last.

| first tap | rule | waited | drawnMs / drawnFrames | textures | trail (mesh, then texture) | afterSwap | what the frames show |
|---|---|---|---|---|---|---|---|
| Beanie (hat) | firstPhase | 0.758 s | 730 / 32 | firstPhase | meshes Loading to Success at 317 ms, texture Loading 389 ms (phase loading1) to Success 758 ms (firstPhase1) | meshWaiting false x3 | bare head with hair to swap-0.18 s; swap+0.02 s hat drawn, red knit with white brim, hair hidden, lifted; swap+0.11 s lifted; +0.32 s cream stars; +0.69 s seated. No blank, no bald frame (round 1's #1 case gone) |
| Phoenix (cape, Back) | resident | 0.193 s | 167 / 8 | idle | one read, all Success (no Loading, no early) | empty | Starfall until swap-0.13 s; swap+0.03 s Phoenix drawn, folded, textured (red/orange); +0.12 s flung out; no capture without a cape (round 1's +0.042 s blank gone). sawWaiting false |
| Plaid Cloak | firstPhase | 0.732 s | 704 / 31 | firstPhase | mesh Loading6 to Success6 at 335 ms, texture loading1 378 ms to firstPhase1 732 ms | meshWaiting false x3 | Phoenix until swap-0.07 s; swap+0.01 s green plaid drawn; unrolls by +0.35 s |
| Gambeson (outfit, look off) | firstPhase | 0.509 s | 491 / 22 | firstPhase | mesh Loading5 to Success5 at 260 ms (early read), texture phases through firstPhase 394-417 ms | empty | base shirt and blue legs to swap-0.10 s; maroon Gambeson drawn at swap+0.00 s; legs lifted +0.10 s; settled by +0.36 s. fetchAtSwap Success 5 + Loading 1 (a sharpening read, allowed) |
| Stargazer (Epic hat) | firstPhase | 0.578 s | 550 / 24 | firstPhase | texture Loading 298 ms to Success 578 ms | meshWaiting false x3 | bare head; swap+0.06 s wizard hat drawn with star, textured; pink sparks +0.16 to +0.35 s; no blank |
| Prism Halo (Mythic hat) | firstPhase | 0.626 s | 595 / 26 | firstPhase | texture Loading 269 ms to Success 626 ms | meshWaiting false x3 | Stargazer to swap-0.03 s; swap+0.06 s halo drawn with six-colour gradient sparks; no blank |
| Tank outfit under match look (Knight, Gambeson first) | firstPhase | 0.615 s | 593 / 10 | idle + firstPhase | two outfit textures, loading1 315 ms to firstPhase1 549 ms | meshWaiting false x3 | Gambeson with Knight shield to swap-0.12 s (and one capture at +0.02 s, drawing latency); +0.09 s Tank outfit textured AND Tank gear (pauldrons) in the same capture, shield gone; no gear-without-outfit capture (round 1's #1 case gone). last.gear "Tank", label "In a match as Tank" |

- Every first tap: timedOut false, cached false, rule firstPhase or resident (never cap), waited 0.19-0.76 s (plan: about 0.15-0.85), drawnMs 167-730 (plan: 150 or more), warmCopies 0 after, afterSwap never meshWaiting true. All inside the 1.2 s cap.
- drawnFrames at least 6 in every case (8 to 32). The Tank read drawnFrames 10 in 593 ms (about 17 fps): the render rate dipped while the strip ran; it still passed the floor.
- Sharpening: the swap frames for the Beanie, Plaid, Stargazer and Prism show the finished texture already at swap+0.02 to +0.06 s: at 11 captures/s I could not see a soft-then-sharp step, so "may be soft for a moment" is neither confirmed nor contradicted here.
- Before the swap, no strip showed sparks, motion or any part of the new piece (veil invisible): PASS.
- Grey-frame diagnosis (R2.8 as corrected): NO blank, grey or untextured frame at or after any swap, so no knob needs turning. The Phoenix (rule resident, no mesh or early read in the trail) drew textured and folded at +0.03 s, which is the case the MinSeconds rule covers: MinSeconds 0.15 held. SettleSeconds 0.15 held for every trail that had an early read (Beanie, Plaid, Gambeson). No `firstPhase` frame was grey.
- Second tap (cached): Back to mine's Gambeson tap read rule resident, waited 0.349, drawnFrames 6 at 15 fps (not "cached"; the look changed, so a new gear copy was needed). A same-visit repeat tap was not isolated.
- Strip limits: about 90 ms per capture; anything under one capture is invisible, and the +0.02 s swap capture can still show the old state. I name frame files by the sheet cell labels (swap+X s and tap+X s are on each cell).

## 2. C153 (each control first; evidence forwarded as the probe returned it, except Rows)
- t153Begin: ok, locked Head_FlameHalo, granted Head_Beanie, wear Cape_Starfall / Head "".
- Flap: C153FlapArm, real LeftControl + S sprints (start, release 0.5 s, start inside the gap), C153Flap: ok true, live 2, gapped 0, fixtures rising true, held/noCape/voxelCape/quiet false, control failed (noCape true). PASS.
- Real clicks: LockerButton, HeadChip, Beanie (strip above), MainButton: server Cos_Head Head_Beanie. Then the step-4/5 reset: metaGrant { wear = { Head = "" } } ok, Cos_Head "". Then CapeChip, Phoenix strip.
- Played (room reopened, new visit): ok true (control TryOn 1 / WearCloth 0 failed; Beanie WearCloth 1; locked FlameHalo WearMetal 1 + WearRare 1; Phoenix WearCloth 1 + WearRare 1; Title TryOn 1; Main Equip 1, Wear 1, WearCloth 1, cosHead Head_Beanie). Forwarded, PASS.
- Sparkle: ok. Control burst Wear 10 grey; Beanie Room burst count 12 colour fff6e6; Phoenix Wear 12 ffb02e, box 2.360x3.521x0.602 vs cape 2.052x3.061x0.524; Prism Wear 14, six colours; total 24; reduced no burst. Forwarded, PASS.
- Motion: ok. Cape folds 36 x5 to 0 in 0.49 s (18 samples, 0 fails); Beanie lift 0.45 to 0, seated; Outfit lifts 0.35, window torso 0.161 < arms 0.335 < legs 0.35, final 0; matchLookMoved false. Forwarded, PASS.
- Rows: ok FALSE in 3 of 3 runs, different rows each time: run 1 "WearCloth onset, TakeOff quiet" (WearCloth onset 0.082); run 2 "WearCloth quiet, CapeFlap quiet, WardrobeClose quiet, TakeOff quiet, Swish quiet"; run 3 "WearCloth onset, WearCloth quiet, TryOn quiet, TakeOff quiet, TurnTick quiet". Loudness of the same row swung widely between runs (CapeFlap 49.1 / 5.7 / 25.4, WearMetal 54.4 / 25.0 / 50.3, TakeOff 7.9 / 5.1 / 7.9; round 1 read TakeOff 49.66). All 12 rows loaded, BAD_ID control failed as expected. Runs 2 and 3 were at Client RenderStepped 15/s with Opera in front; run 1 was before I could read the foreground (the Rows step came right before I saw the 15/s). This round changed no audio row, Theme Audio, or Sfx code, so I read this as a measurement problem at a low render rate, not a regression, but I could not prove it. The Rows evidence was not forwarded (its probe string was ok false and too long to hand-copy twice); the server says "Rows=FAIL no C153Rows evidence".
- Stands (after Close, Server wait 7, camera Custom, no Wardrobe folder): ok true. Control heading failed (frontDot -0.915, helmFrontDot -0.941); real outfitHeading 0.915/0.915, helm heading 0.941/0.941, crown built unparented (anchorError 0.0005 at rest, yaw -180 at the half turn), cape backDot 0.928, gearAdded 2, band d8d8d8, title sways -158 to 162, reduced rise 0. Forwarded, PASS.
- Server check C153: {"ok":true,"pass":false,"evidence":"FeelMarks 6 of 7; controls=6/7 failed as expected; Rows=FAIL no C153Rows evidence | Choice=pass | Played=pass | Sparkle=pass | Motion=pass | Stands=pass | Flap=pass"}. FeelMarks 6.
- t153End: restored true, differences [].

## 3. Back to mine (section 4 steps; Gems-path outfit, no Robux)
1. kitBegin: ok, gems 1000, devBundleSale true.
2. kitGemPath: ok, pass true ("bought ClassKit_Knight for 220 Gems; control failed as expected"); player back in hub (Mode nil).
3. metaGrant { wear = { Outfit = Tank, Class = "Tank" } }: ok; EquippedClass Tank, Cos_Outfit Outfit_Tank_BulwarkBrigandine.
4. Real clicks: LockerButton, OutfitChip, MatchLookToggle: matchLook true, label "In a match as Tank", last.gear Tank.
5. Gambeson card (owned, no lock): Secondary reads "Back to mine"; tryOns Outfit Gambeson; stage matchLook, label "In a match as Knight", load.last.gear "Knight", rule resident, waited 0.349 (15 fps), drawnFrames 6. PASS.
6. SecondaryButton (strip fx2r-sheet-back-to-mine-...): Gambeson with the Knight shield to swap-0.02 s; at +0.16 s the Tank outfit with the Tank gear in the same capture; label "In a match as Tank"; tryOns empty, load.waiting empty, warmCopies 0. No capture shows a body without an outfit under gear or a Gambeson under Tank gear. PASS.
7. Back to mine inside the first-tap wait: NOT RUN (the wait is about 0.5-0.75 s; I did not try to reach it by hand).
8. Take off: tap worn Tank card shows Secondary "Take off", Main "Wearing"; press: server Cos_Outfit "", EquippedClass Tank, label "In a match as Tank", tryOns empty. PASS.
9. kitEnd: ok, restore ok (Gems 685, Knight kit buy forgotten), marks 1.
This closes round 1's issue #3 (block K proven live).

## 4. Regressions
- C51: probe ok (8 exits ok, enteredStage true, fallback2D true); server check {"ok":true,"evidence":"exits=8 fallback2D=true failed=[]","pass":true}. PASS.
- C50: client reading only: 460 samples, 0 digest mismatches across all crates and cases (chunk compared the lists in place). The server check C50 was NOT run (a 6005-character evidence string, not forwarded by hand). Treat as client-side PASS, server check open.
- Test 7 scene 1: GraphicsTexture 109.17 MB, total 1982 MB; cap 150 MB: PASS.
- NOT RUN: C133 13/13, C152 10/10, C104, C130 8/8, and the server half of C50. Why: each is a long real-input or hand-forwarded-evidence walkthrough; after the Opera foreground change Studio rendered at 15/s (the readings of C133/C152 depend on motionDone and frame-timed reads, so I judged any result there unreliable) and the session ran long. C125 is the computer-player's (not attempted).

STATS:
- Parts: not re-measured (no world change)
- Scripts: 147 (digest 2384208247 before and after)
- Remotes: Locker_Equip exercised (Main click, Take off); no remote changed
- Tags: not re-measured
- Sounds: 12 rows judged, all loaded, loudness not stable (issue #1)   Bad asset ids: 0 from the game (rbxassetid://1 is the Rows control)
- Console at boot: 0 game errors, 0 game warnings
- Studio calls used: about 95

ISSUES FOUND: 5

#1 [HIGH]: C153 Rows reads ok false (3 of 3), so C153 is 6/7 today
Location: Controllers.AudioProbe C153Rows; FeelHarness check C153 (Rows)
Expected: Rows ok true, FeelMarks 7 of 7 (round 1: pass, onset and loudness in range).
Actual: ok false each run, each time a different set of rows "quiet" or "onset" (WearCloth, TakeOff, CapeFlap, Swish, TryOn, WardrobeClose, TurnTick); same row loudness swings 5 to 55 between runs. Runs were at Client RenderStepped 15/s with Opera in front (and possibly run 1 as well). No audio code or row changed in round 2.
Impact: the C153 gate cannot read 7/7 from this session; if the audio measure is not just frame-rate sensitive, wear sounds may be quiet or late on a slower client.
Fix: roblox-playtester / Game Master: re-run C153Rows with Studio in front and RenderStepped 40 or more (record fps in the same chunk); if it still fails with a stable fps, luau-scripter: the probe's loudness window is frame-bound, make it time-bound or raise the Swish/TakeOff volume only if a stable run proves it.

#2 [MEDIUM]: Regressions C133 13/13, C152 10/10, C104, C130 8/8 and the server half of C50 not run
Location: n/a (session conditions)
Expected: the Re-runs list (R2.7).
Actual: not run (see section 4). C51, the client half of C50 and Test 7 scene 1 passed.
Impact: the first-tap wait (now 0.19-0.76 s, was 0.04-0.42 s) touches C133 TryOn/KitOnly/Parity timing (motionDone bound 1.8 s); unproven live.
Fix: next playtester session with Studio in front (fps 40 or more): C133, C152, C104, C130, C50 server check, once on the final code.

#3 [LOW]: A card outside the list's visible area is not hit by a real click
Location: LockerPanel.WardrobeList.CardGrid (ScrollingFrame), ItemCard_Head_PrismHalo at y 862 under the ActionBar
Expected: a click aimed at a card in the list taps it.
Actual: the first Prism tap by instance path did nothing visible and dropped the Cape try-on from the tray; after scrolling the card into view (CanvasPosition by chunk) the tap worked.
Impact: probably none for a player (they scroll); a driver trap for the next run: scroll the grid first.
Fix: luau-scripter / Game Master: add "scroll the card into view" to the re-check plan; no game change.

#4 [LOW]: First-tap waits are about half a second (0.5-0.76 s) for every cold piece
Location: Theme Load.MinSeconds 0.15 / SettleSeconds 0.15; WardrobeStage rule firstPhase
Expected: R2.7 says 0.15-0.85 s; Aiden chose "Quick, then sharpens".
Actual: in range, but the sound plays at the tap and the picture comes 0.5-0.76 s later for a hat, cape or outfit (Phoenix, with no early read, 0.19 s). That is the cost of never showing a blank frame.
Impact: a felt delay on a first tap; Aiden's call whether it is "quick" enough.
Fix: Game Master: Aiden to judge by feel; if too long, luau-scripter lowers SettleSeconds or counts one phase for textures that begin at once. Not a defect against R2.7.

#5 [LOW]: R2-2 not measured at another frame rate beyond 45 and 15
Location: Theme Load rows
Expected: floors hold at any frame rate.
Actual: at 15/s the Gambeson tap read drawnFrames 6, drawnMs 331, rule resident, waited 0.349: the frame floor (MinFrames 6) held and the wait grew in frames, not in seconds. No grey frame was seen at 15/s in the one strip that ran there (Back to mine: Tank outfit and gear drawn together).
Impact: none seen.
Fix: none; keep for a low-end device read before live.

WAITING ON AIDEN:
- None (Studio holds unsaved edits from both fix rounds; the Studio save and publish stay his, as before)

VERDICT: NEEDS FIXES
