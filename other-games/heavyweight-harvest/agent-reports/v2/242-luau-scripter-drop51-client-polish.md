=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 (fast build; Aiden 2026-10-26: "Let's get Drop 5.1 published asap")
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/242-luau-scripter-drop51-client-polish.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md, with the Drop 5.1 delta (report 239, accepted; it wins over the first brief)
Mode: B targeted fixes (client only, live client modules edited directly in Studio per the GM's ruling on 239 2.4 rule 3)
Task: Drop 5.1 client polish and the props' react hook (H dark behind Balance.Fair.Drop51Open; #75, #116, #31/#118, #73, #65, #72, #114, #115, #33, #91, #60, #61, 234 #4-#6, 234b #7/#11/#12, 232 #2, the offer bubble's height)

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
All 15 are whole-Source writes, each built from exact string hunks over its mirror-654c4ce base, then checked by bytes and djb2 before the write and read back after it (one non-yielding install chunk for the 15, then one for a 2-script delta found in play). Bytes / djb2 / lines, before -> after:
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript): 62,286 / 434607166 / 1600 -> 67,863 / 3954738180 / 1719 — #75 E/ButtonX through ContextActionService while the engine does not show the focused prompt; #115 a leaving bubble keeps its buttons; #72 tend out of reach walks; #33 key caps from KeyboardEnabled [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.CountrysideLife (ModuleScript): 33,967 / 1518897360 / 908 -> 41,854 / 808115060 / 1090 — H: react(model, kind, towards) for Cow, Pond, Scarecrow; reacting movers animate past the ranking [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.Ducklings (ModuleScript): 21,857 / 3770792032 / 671 -> 24,141 / 3092777723 / 704 — #116 the wading leader's trail on the water's surface; 234b #7 the line waits while its leader sits, and a waiting line holds its height [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.FairCard (ModuleScript): 36,987 / 4151021252 / 1062 -> 39,730 / 479394049 / 1117 — 234b #11 the guess punch waits for its reveal; 234 #4 featured first day before the anchor; 234 #5 the second featured hole beside its first [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.FairLife (ModuleScript): 58,396 / 526752568 / 1533 -> 61,781 / 3921149629 / 1613 — #33 Pip's lines stand on a clear KeeperVoice part in front of his counter [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.FairPlay (ModuleScript): 59,091 / 1004079571 / 1749 -> 60,691 / 982898526 / 1784 — the offer bubble stands over the floor under the mark (241 #2, the GM's message) [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.GoalPicker (ModuleScript): 30,578 / 4210061125 / 802 -> 33,466 / 155871256 / 852 — #31/#118 every tap answers; #91 the late plant words [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.GuessStand (ModuleScript): 26,755 / 1798617500 / 771 -> 28,432 / 1675024436 / 804 — 234b #11 the reveal clock; 234b #12 pennant sounds only for a raised pennant; 232 #2 note [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.PropLife (ModuleScript): 11,960 / 1618228221 / 352 -> 12,757 / 2251864063 / 368 — H gate: Pat, the pond's scatter and the hat tips only while Balance.Fair.Drop51Open [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.Satchel (ModuleScript): 29,045 / 481522486 / 786 -> 29,942 / 3994249896 / 804 — #73 the gift pop waits while ActionGui offers something [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.Season (ModuleScript): 31,485 / 2762649743 / 822 -> 33,967 / 1358958768 / 871 — #72 focus by the soil footprint, walkToBed; #61 "D MMM" [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.Stall (ModuleScript): 19,695 / 3847005642 / 573 -> 20,917 / 2668244170 / 605 — #60 "Until Sat" when the full line does not fit [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.StallCat (ModuleScript): 31,726 / 4141766137 / 859 -> 32,122 / 971499157 / 867 — #114 the heart retires on its fade's Completed [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.Trail (ModuleScript): 15,497 / 1371847917 / 455 -> 17,108 / 3427258564 / 485 — #65/#118 press(): a pulse along the dots, PlotSparkle when already there [rewrite]
- StarterPlayer.StarterPlayerScripts.FairClient (LocalScript): 19,777 / 330814829 / 508 -> 20,229 / 2303605832 / 517 — 234 #6 one shared optional-GUI deadline [rewrite]
Final texts (lint clean): scratchpad s242\src\Client\*.luau and s242\src\FairClient.client.luau; hunks in s242\out and s242\out2.

REMOTES:
- None. No remote added, changed or newly fired. Literal FireServer/InvokeServer/purchase/asset/TextBox sites per module are the same count as in the base. The #75 key path calls the same local handlers the engine's PromptTriggered calls (activateOffer, tendPrize, mainAction, water, boost, Stall.open), and the server checks every action as before.

INTERFACE CONTRACT:
- N/A (mode B). New client calls, all local: CountrysideLife.react(model, kind, towards); FairCard.setRevealClock(clock); GuessStand.revealShownAt(); Season.walkToBed(); Trail.press(target, reason). Rows read (all now in 240's Balance and Content): Fair.Drop51Open, Prop.CowLookDegrees/CowLookSeconds/HatTipDegrees, FairCard.GuessPunchAfterSeconds/GuessPunchWaitSeconds, Copy.GoalPrizePlantLate; each read is guarded, so a missing row is inert, never an error.

INSTANCES CREATED:
- None in the place. At run time FairLife makes one client-local part, Workspace.ClientFx.People.KeeperVoice (Part, 0.2 studs, Transparency 1, Anchored, no collide/query/touch/shadow).

ASSETS USED:
- None (bursts use the existing Assets.Fx templates TrailSparkle and PlotSparkle; no new rbxassetid).

SCHEMA MODULE: N/A (PlayerSchema untouched: 9,233 / 2713813554; schema v4 frozen)

FIXES APPLIED:
- H [M] CountrysideLife + PropLife — react(): "Cow" (234b C1/C2): turns toward the player at most Prop.CowLookDegrees off home over the float token, nods as it lands, looks Prop.CowLookSeconds, grazes on; a Pat during a grazing dip lets that dip finish rather than cutting it (found in play, see ISSUES #3). "Pond": the ducks on the nearest duck's Route dart Prop.ScatterStuds away over ScatterSeconds and regroup over RegroupSeconds. "Scarecrow": the Hat joint tips Prop.HatTipDegrees toward the passer-by and back over Motion.FloatSeconds. A reacting mover animates until its reaction ends (239's EDGE). PropLife: answersOpen() = (Balance.Fair :: any).Drop51Open == true; Pat is offered, and the pond's scatter and the hat tips run, only while open; Splash keeps its sound and FX, Sit is unchanged. — VERIFIED in play, open (Studio, Drop51Open true): Cow_04's bubble offered "Pat"; after E it turned from 98.9 to 40.2 degrees off the player over about 2 s (the 60-degree clamp), nodded 24 degrees as it landed, held about 6 s, turned home. Pat mid-dip (second session, after the delta): the dip ran on (12.5 -> 24.6 -> 0 degrees), largest head step 4.3 degrees in one frame (before the delta the head went 16 -> 0 between two samples). Splash: Duck_1/2/3 went +2.95/+2.65/+3.8 studs from the splash point within about 0.6 s and swam back over about 3 s. Scarecrow_02: hat leaned 18.1 degrees, direction dot toward the player 1.00. Dark (Balance attribute DevD51Dark = true, Drop51Open false, FairCard.Holes 3): 8 studs from Cow_04 no bubble, ReactPrompt off, nothing bound; at the pond Splash still offered, and after E no duck moved more than 0.07 studs between 0.05-s samples.
- #75 [M] ActionBubble — each focused prompt (the offer's, the own bed's TendPrompt, the ShopPrompt, the focused slot's three) that is Enabled, HoldDuration 0 and not shown by the engine has its KeyboardKeyCode and GamepadKeyCode bound (BindActionAtPriority, High) to what its trigger does; PromptShown unbinds it at once, PromptHidden binds it again; binds only on a change. — VERIFIED in play: guess stand at 9.9 studs, anchor off screen: ActionBubble_PromptKey1 [E, ButtonX] priority 3000 bound; E opened the guess (GameGui Panel + LeaveButton, GuessStand_Guess/Step bound). Camera on the stand: PromptShown fired, the binding was gone, E (the engine's) opened the guess again. Dock at 5.3 studs, camera up so the anchor was off screen: PromptHidden, binding back; E started the regatta (FairRound "regatta", FairRoundId 1, seated, Boats 6); Backspace left it.
- #116 [L] Ducklings — a leader with ducklings in line lays its trail on the Terrain water's surface (one Include-Terrain ray, IgnoreWater false, from 8 studs over the feet, per such leader per frame). — VERIFIED in play: Duckling5 following a wading leader in the Mill Pond (root y 1.64, bed y -2, water top 0.00 at the duckling) rode at y 1.00 (surface + its lift) in all 12 samples.
- 234b #7 [L] Ducklings — the line also waits while the leader's Humanoid.Sit; and a waiting line no longer gains height (no hop lift while it waits; a duckling hopping in finishes its hop at its spot). — VERIFIED in play: seated (FloorMaterial Air) and carried 15 studs, Duckling3 held at (1.5, 2.00, -11.6) for 2.5 s; standing and walking, it followed again at 2 studs. The first session showed the defect the delta fixes: the same test lifted the duckling 1.0 -> 13.3 studs (ISSUES #4).
- #115 [L] ActionBubble — while the bubble leaves (no focus, or a Talk offer's Say hello) render keeps the last buttons. — VERIFIED in play: walking off from the cow, Mode went "Prop" -> "" with PropButton shown until the bubble hid; 0 frames of a visible empty bubble.
- #33 [L] FairLife + ActionBubble — Pip's lines (speak, the head-clear rule, his bubble footprint) stand on KeeperVoice, 1.5 studs in front of his counter's customer face at his head's height and lane (never pulled back toward the counter when he is out front); ActionBubble's key caps treat a last input of None or Focus as keyboard-ish, so they start from KeyboardEnabled. — VERIFIED in play: KeeperVoice at (-36.5, 6.15, 0.02); head (-41.76, 6.15, 0.02); counter (-39, 2.5, 0) 14x3x2 with its customer face at x -38.0, CustomerMark (-35, 1.1, 0). The key-cap start case is code-read only (LastInputType was MouseMovement at boot).
- Offer bubble height [M] FairPlay (GM message, 241 #2) — the offer point is OFFER_LIFT_STUDS over the floor under the mark (a pcall'd ray 12 studs down, RespectCanCollide, characters and ClientFx excluded, found once per start; the mark itself if nothing is found). — VERIFIED in play (the same ray): guess floor 0.02, bubble 3.02 (was 7.00); regatta planks 1.00 -> 4.00 (was 5.50); pull lanes (on the sleds) 1.00 -> 4.00 (was 7.02); kite terrain 24.02 -> 27.02 (was 31.02). StreamingEnabled is false, so the floor is there at init.
- #31/#118 [M] GoalPicker + Trail — tap(): Prize -> Trail.press to the own bed's TendAnchor, else to Map.FestivalField.Entrance.FieldArch, else a chip bump; Fair Card without a source and goals without a target bump the chip (Fx.bump on PressScale; ButtonFeel already plays UiTap); the rest Trail.press. Trail.press answers like a Find seeds press, and within Trail.ArriveStuds of the target it bursts PlotSparkle there. — VERIFIED: fresh-Shared sandbox require + API (GoalPicker.tap, Trail.press, Trail.show); FieldArch is a UnionOperation (BasePart) at (90, 5.5, -59.5); TrailSparkle and PlotSparkle exist in Assets.Fx. Not tapped in play.
- #65 [M] Trail — popDots bursts TrailSparkle at each dot as the ripple passes (BurstDefault). — VERIFIED: sandbox; not played.
- #73 [M] Satchel — the gift pop also waits while ActionGui.Bubble, TagHello or HelloFloat is Visible. — VERIFIED: the three are direct ActionGui children (Frames); sandbox. Not timed in play. Deviation: ISSUES #1.
- #72 [M] Season + ActionBubble — focusDistance = the nearer of the TendAnchor and the soil footprint; a tend (button or E) that waits only for Season_Tend's reach walks to the TendAnchor (Humanoid:MoveTo, true when it walked) instead of wiggling; the face picker walks first when out of PromptDistanceStuds of the anchor, and closes by anchor distance as before. The server's reach and rules are unchanged. — VERIFIED: sandbox (Season.walkToBed, focusDistance); PrizeBedRefs carries soil and anchor. Not played.
- #91 [M] GoalPicker — from 7 days before the finale, the unplanted Prize goal reads Copy.GoalPrizePlantLate with {date} = the finale's local "D MMM" (240's row, now present: "Plant a Prize Pumpkin · weigh-off {date}"); without the row, GoalPrizePlant as before. — VERIFIED: sandbox (the row has {date}).
- #114 [L] StallCat — a heart goes back to the pool on its fade tween's Completed (clear then; a reused heart is left alone), a timer only when it has no CanvasGroup. — VERIFIED: sandbox; not played.
- #60 [L] Stall — a sale's UntilLabel judged as drawn (the stall and the card visible, the full line on the label, TextFits false) shows "Until Sat" (ddd) until that line or the label's width changes. — VERIFIED: sandbox; not played (needs a wrapping locale).
- #61 [L] Season — FINALE_DATE_FORMAT "D MMM". — VERIFIED: read back.
- 234 #4 [L] FairCard — featuredFirstDay is true before the rotation's anchor. — VERIFIED: read back, sandbox.
- 234 #5 [L] FairCard — fillHoles inserts the featured spare beside its first hole. — VERIFIED: read back, sandbox.
- 234 #6 [L] FairClient — optionalGui shares one deadline (OptionalGuiWaitSeconds from the first wait, then FindFirstChild). — VERIFIED: compiles; both play sessions booted with every gui (Freecam, HudGui, ActionGui, MomentGui, StallGui, SatchelGui, SeasonGui, GameGui, CardGui).
- 234b #11 [M] FairCard + GuessStand — GuessStand registers revealShownAt (set when the reveal's notice shows, flipping or not); FairCard holds a guess punch until that clock passes its arrival, plus GuessPunchAfterSeconds (1.2), never past GuessPunchWaitSeconds (6) after it came; a failing clock is dropped with one warning; FairCard.onSecond retries. GuessStand requires FairCard, never the other way (the client require graph has no cycle). — VERIFIED: sandbox (rows present; setRevealClock takes a clock; revealShownAt() = 0 before a reveal). Not played (a reveal comes at GuessRevealAt).
- 234b #12 [L] GuessStand — PennantFlap and PennantBell ring only when this session's guess raised the tier (FairRules.tiersFor(guess, band) > Pennant_guess at send). — VERIFIED: sandbox, FairRules.tiersFor present in 240's FairRules.
- 232 #2 [L] GuessStand — canGuessNow already reads FairPaused beside GuessOpen; the comment now says why (the server side is 240's). — VERIFIED: read back.
- DEFERRED: 234b #10 (the result card leaving early; FairPlay and Regatta) to wave 3, per the GM.

NEEDS FROM 240:
- None outstanding. Every row this build reads landed during this run (Fair.Drop51Open, Prop.CowLookDegrees 60 / CowLookSeconds 6 / HatTipDegrees 20, FairCard.GuessPunchAfterSeconds 1.2 / GuessPunchWaitSeconds 6, Copy.GoalPrizePlantLate) and passed the fresh-Shared sandbox against 240's Balance, Content and FairRules.
- Ducks.SurfaceCheckSeconds (0.25) is not read by this client (ISSUES #2): keep it for S6 or drop it.
- Not mine, for tracking: Stall.OpenStuds 20 (#85, landed), Guess.RevealFloatStuds removal (#117; no client module reads it), 229c #6 orphan attributes, GuessService's side of 232 #2, 234 #3 PopScale UIScales (ui-designer).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (both install chunks read back bytes and djb2 of every script, exact; census 67 scripts; script_read: ActionBubble ends at 1719 "return ActionBubble", CountrysideLife at 1086 after the first install, Ducklings at 704 "return Ducklings" and CountrysideLife's new lookAt lines 928-933 after the delta)
- [x] Remote cross-reference: no remote added or changed; no new FireServer site (R1 unaffected)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1 (MonetizationService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no server handler touched
- [x] Every DataStore write has a literal pcall( with retry (E4): none touched; SCHEMA_VERSION = 4 (frozen, PlayerSchema untouched)
- [x] No loadstring in game code (E3); no permission flag false (E2); new tunables: ISSUES #6
- [x] Instances proved: KeeperVoice read in play (client-local); FieldArch, ActionGui holders, Fx templates, GameStart marks and PropReaction anchors read in Edit
- [x] get_console_output clean for my scripts: play sessions client 0 errors (5 UIBlox warnings), server 0 errors (the PlayerData Memory-mode note). The Edit console carries other agents' lines (d5-90-install preflight, AssistantCommand), none from these scripts
- [x] Lint: StyLua 2.5.2 --check exit 0 and Selene 0.29.0 (roblox std) 0 errors, 0 warnings on all 15 final texts
- [x] Dry run before writing: 292 checks pass (bases equal mirror 654c4ce, hunks rebuild the finals exactly, compile, fresh-Shared require of base and built, APIs); after 240's Shared landed: 109 checks pass; delta dry run 21 pass
- [x] Play checks under DevPlayLock "luau-scripter-242 <iso>" (04:08:14Z, 04:24:31Z, 04:28:23Z), each stopped by me; lock and Balance's DevD51Dark cleared and read back nil; Studio left in Edit; no ClientFx in Edit; _G staging cleared
- [ ] Studio Script Analysis (strict type check) not read: the MCP has no tool for it; Selene and StyLua do not type-check

ISSUES:
#1 [LOW]: #73 is stricter than 239 4.9's wording
Location: StarterPlayer.StarterPlayerScripts.Client.Satchel (offerUp, Satchel.onSecond)
Expected: 4.9 "waits for a calm second after a plot's Plant or Water bubble changes"   Actual: waits while any ActionGui offer is visible
Impact: with Gift.PopIdleSeconds 3 the literal rule still pops about 3 s after a water press, which is #73 itself; with this rule a player who stays beside a plot keeps the pop until they step away (or open the satchel)
Fix: luau-reviewer — accept, or ask for the literal rule (one function)

#2 [LOW]: #116 is per leader, not per follower
Location: StarterPlayer.StarterPlayerScripts.Client.Ducklings (onSurface, stepTrail)
Expected: 4.3 "one downward ray per follower every Ducks.SurfaceCheckSeconds"   Actual: one ray per wading leader per frame on its trail; followers walk that trail
Impact: none for players (verified on the Mill Pond); Ducks.SurfaceCheckSeconds is unread
Fix: luau-reviewer — accept; 240 keeps or drops the row

#3 [LOW]: the Pat's nod differs from 234b C2 when a grazing dip is under way
Location: StarterPlayer.StarterPlayerScripts.Client.CountrysideLife (lookAt)
Expected: C2 sets dipAt = now + FloatSeconds always   Actual: a dip under way finishes and no nod is added at the landing
Impact: C2's literal line snapped the head up (16 degrees to 0 in one sample, seen in play); now smooth
Fix: luau-reviewer — accept

#4 [MEDIUM, fixed this run]: a waiting duckling line rose every frame
Location: StarterPlayer.StarterPlayerScripts.Client.Ducklings (stepLeader)
Expected: a waiting line holds   Actual (before the delta): target = duck.feet plus the airborne hop lift each frame; a seated leader read FloorMaterial Air (measured with Humanoid.Sit on the ground), so the line climbed (1.0 -> 13.3 studs in about 2 s). The same path ran in the base during any round with the leader in the air (likely the regatta's seated rider; not measured in a boat); 234b #7's seated wait widened it
Impact: fixed and verified in play (held at 2.00)
Fix: luau-scripter — done (2 lines, delta install)

#5 [LOW]: the no-bed Prize trail aims at FieldArch
Location: StarterPlayer.StarterPlayerScripts.Client.GoalPicker (FIELD_ARCH_PATH)
Expected: 4.3 "the Prize Field's gate (Map.FestivalField.Entrance)"   Actual: Map.FestivalField.Entrance.FieldArch, the arch part in that folder (Trail aims at a part)
Impact: none; if world-builder renames the arch, the tap bumps the chip instead
Fix: world-builder — keep the name, or tell luau-scripter

#6 [LOW]: new named constants in-module, not Balance rows
Location: ActionBubble FOCUS_PROMPTS 3; Ducklings WATER_PROBE_STUDS 8; FairLife VOICE_CLEAR_STUDS 1.5, VOICE_SIZE 0.2; FairPlay FLOOR_PROBE_STUDS 12; GoalPicker TAP_BUMP_PEAK 1.12, LATE_PLANT_DAYS 7 (239's "7 days"), LATE_DATE_FORMAT "D MMM"
Expected: every tunable in Balance   Actual: presentation constants beside each module's existing ones (OFFER_LIFT_STUDS, DOT_POP_PEAK), since Balance is 240's this wave
Impact: none at run time
Fix: luau-reviewer — if any should be a row, 240 adds it and luau-scripter reads it

#7 [LOW]: #33 still has a few side views blocked by the stall's frame
Location: Workspace.Map.Hub.SeedStall (StallSign, StallBody)
Expected: Pip's bubble clear from every customer-side view   Actual: in front of the counter clear in all front views; about 3 of 15 side views still cross the stall's frame
Impact: a player standing well to the side may see part of his bubble behind the frame
Fix: world-builder or experience-designer — only if they want the last side views

#8 [LOW]: items verified only statically
Location: #31/#118 chip tap, #65 pulse, #72 far-half tend, #73 gift pop, #114 heart, #60 Until, #61, 234 #4/#5, 234b #11/#12
Expected: a play pass   Actual: fresh-Shared sandbox (require, API, rows) and code reading; no play time spent on them
Impact: unknown until played
Fix: roblox-playtester / computer-player — include them in the 5.1 walkthrough

WAITING ON AIDEN:
- None

TOTAL: 15 scripts, 14,200 lines (525,000 bytes; before 13,451 lines, 489,102 bytes)
ROLLBACK: write the 15 mirror-654c4ce texts back (T-Interactive/games/giant-pumpkin/src-mirror/StarterPlayer/StarterPlayerScripts/...; bytes and djb2 "before" above). Nothing was saved or published.
READY FOR REVIEW
