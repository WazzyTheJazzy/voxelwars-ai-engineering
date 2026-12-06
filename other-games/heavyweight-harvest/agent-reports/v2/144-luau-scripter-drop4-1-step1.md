=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", build step 1
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/144-luau-scripter-drop4-1-step1.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (Game Master decisions 1-8, plus your three amendments of 2026-10-16, handoff 143 and report 141 #2)
Mode: E cross-cutting
Task: Timeline step 1. FolkRules and FairShowcase (pure), the Config rows, Portraits.Loading, ReplicatedFirst.LoadingScreen, FairClient's Loading moment, PatchView's greet condition, and the play proofs.

Summary: all eight scripts are in Studio and match the gated scratch copy byte for byte. The gate passes with 0 findings. Every play proof passed except one: a Skip that closes the screen with ClosedBy "Skip" could not be timed through the MCP (issue #3). To make the proofs measurable I made two additions you did not ask for. FairClient now writes two test hooks, and the Studio dev hooks now live on the LoadingScreen script, because attributes on ReplicatedFirst itself never reach a client (issue #1). FolkRoutes are still B2's drafts, as your second amendment allows; step 2 replaces them (issue #2).

SCRIPTS CREATED:
- ReplicatedStorage.Shared.FolkRules (ModuleScript, 966 lines). Pure; reads no clock and touches no Instance. Exports compileRoute, poseAt, legSpeeds, slack, growerLbs, roundIndex, rotaFor, lineContext, lineAllowed, nextLine and configProblems. Mirror path: ReplicatedStorage/Shared/FolkRules.luau.
- ReplicatedStorage.Shared.FairShowcase (ModuleScript, 492 lines). Pure; exports programmeAt(t, {locale?, universal?}) and the frozen Rules (A1), plus configProblems. Mirror path: ReplicatedStorage/Shared/FairShowcase.luau.
- ReplicatedFirst.LoadingScreen (LocalScript, 1223 lines). Covers A2-A6 and handoff 143 section 2; its only tuning literals are HARD_CAP_SECONDS 15 and SKIP_AFTER_SECONDS 1. Mirror path: ReplicatedFirst/LoadingScreen.client.luau.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 566 -> 660 lines) [surgical, append-only].
  - New tables: Loading (PreloadSeconds 4, ClientWaitSeconds 3, MaxRows 5, LeadCycleSeconds 3, FadeSeconds 0.35, MomentCapSeconds 20, FirstMinuteSounds, FirstMinuteGuis, FirstMinuteMap), Folk and FolkTalk, every key with its default.
  - New Loading keys so LoadingScreen keeps no other literals: LeadSwapAt 0.5, SkipPopFrom 0.9, ShimmerSeconds 1.2, ShimmerRestAt 0.5.
  - Folk values from your second amendment (report 141 #2): WalkAnimationId 913402848, WalkAnimStudsPerSecond 6.7, PivotAboveFeetStuds 3.19. A template's own PivotAboveFeet or WalkStudsPerSecond wins over these.
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1332 -> 2146 lines) [surgical, append-only, keys never changed].
  - New tables: LoadingCards (13), FairFolk (9), FolkRoutes (9, B2 draft steps), FolkLineWhen (16).
  - Lines: 48 keys, with the handoff's final words (section 6). The pools are in the handoff's order. BertTip5 gets a new FolkLineWhen entry, "seasonOpen".
  - Copy: the A1 and A2 keys with the handoff's final words (section 7). With them, 0 rows exceed A1's limits of 24, 30 and 60 characters.
  - New types; 24 Attributes names (WalkStudsPerSecond included); Tags.FolkMark.
  - Duplicate guards for the three new tables and for attribute names.
- ReplicatedStorage.Shared.Config.Portraits (ModuleScript, 157 -> 174 lines) [surgical].
  - New table Loading with 8 keys.
  - Real ids: Opening 80168871180682, Field 115646186862093, Weighoff 85395617392433, Week 108970837515983, Lantern 93176958983400, Evening 97868697643437, Grow 99875775179381.
  - Finale = 118772870599833, commented "stand-in until the Game Master's upload: Items.Medal_Champion".
- StarterPlayer.StarterPlayerScripts.FairClient (LocalScript, 273 -> 352 lines) [surgical].
  - SHARED_NAMES gains "FolkRules"; CLIENT_FX_FOLDERS gains "People" and "Growers"; STARTED_HOOK is now Content.Attributes.ModulesStarted.
  - The A4 Loading moment: it connects before it checks, and ends on the gui's Phase "Done", on Destroying, on leaving PlayerGui, or at Loading.MomentCapSeconds.
  - Two test hooks I added: LoadingMomentEnd ("Done", "Gone", "Cap" or "None") and LoadingMomentSeconds.
  - It does not require GrowerBeds, FairFolk or FolkTalk.
- StarterPlayer.StarterPlayerScripts.Client.PatchView (ModuleScript, 766 -> 767 lines) [surgical]. The greet condition is now `if _greetPending and ClientState.canAct() and not ClientState.busy() then`. Verified with script_grep: the new text is present and the old `fresh and not ClientState.busy` is gone.

Line counts here are Studio's (newlines + 1; every file ends with a newline).

REMOTES:
- None. No remote added, handled or fired. remote-audit still counts 9 handlers and 10 callers, and ReplicatedStorage.Remotes still has 10 children.

INTERFACE CONTRACT:
- Attributes:
  - LoadingPhase, ClosedBy, ShownSeconds, Rows (the rows shown), FirstRow, PreloadDone and PreloadTotal: written by ReplicatedFirst.LoadingScreen on itself, read by tests.
  - PlayerGui.LoadingGui Phase (string): written by LoadingScreen (Splash, Programme, Plain, Leaving, Done), read by FairClient, which ends its moment on "Done".
  - LoadingGui.Programme Arrangement (string, "Wide" or "Tall"): written by LoadingScreen as a hook.
  - FairClient ModulesStarted (number): written by FairClient, read by LoadingScreen before it leaves.
  - FairClient LoadingMomentEnd (string) and LoadingMomentSeconds (number): written by FairClient, read by tests.
  - DevSkipLoading and DevLoadingIgnoreLoaded (bool, Studio only): set by testers on ReplicatedFirst.LoadingScreen, read by LoadingScreen.
  - PortraitKey on Lead.Picture, Lead.Glyph and RowK.Icon: written by LoadingScreen.
  - ReplicatedStorage SeasonClockOffset (existing, written by the server): read by LoadingScreen and FairShowcase callers.
  - Template attributes PivotAboveFeet, WalkStudsPerSecond and FolkTemplate (world-builder): read in step 2.
- Config keys:
  - Balance.Loading.{PreloadSeconds 4, ClientWaitSeconds 3, MaxRows 5, LeadCycleSeconds 3, FadeSeconds 0.35, MomentCapSeconds 20, LeadSwapAt 0.5, SkipPopFrom 0.9, ShimmerSeconds 1.2, ShimmerRestAt 0.5, FirstMinuteSounds, FirstMinuteGuis, FirstMinuteMap}.
  - Balance.Folk.{PivotAboveFeetStuds 3.19, WalkAnimationId 913402848, WalkAnimStudsPerSecond 6.7, plus the other drop 4.1 keys}.
  - Balance.FolkTalk.* as listed in the architecture.
  - Motion tokens used by LoadingScreen: SettleSeconds (the programme settling in), EaseCamSeconds (the cross-fade), PopSeconds (the Skip pop), CountMinSeconds (the fill).
- Authority: everything in this step is client-side presentation. Every server script is byte-identical to 913f539. The schema stays v3. Grower weights are derived on the client from the server's own Prize rules and the server clock.

INSTANCES CREATED:
- None. The only instances I created are the three scripts. No Dev*, ProbeLog or WatchLog attribute is left anywhere in the place.

ASSETS USED:
- Portraits.Loading.Opening rbxassetid://80168871180682
- Portraits.Loading.Field rbxassetid://115646186862093
- Portraits.Loading.Weighoff rbxassetid://85395617392433
- Portraits.Loading.Week rbxassetid://108970837515983
- Portraits.Loading.Lantern rbxassetid://93176958983400
- Portraits.Loading.Evening rbxassetid://97868697643437
- Portraits.Loading.Grow rbxassetid://99875775179381
- Finale stand-in rbxassetid://118772870599833 (Items.Medal_Champion, already verified)
- Balance.Folk.WalkAnimationId 913402848, preloaded by LoadingScreen's first-minute preload.
- Preload in Play: every one of these returned AssetFetchStatus Success, the seven pictures on ImageLabels and the walk on an Animation. Per decision 4 the seven new picture ids and the walk id can go into content/assets.json under "verified". C3 does not scan plain numbers, so the gate cannot catch a missing one.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every write was a guarded chunk: it asserts the place, checks the original's bytes and djb2, replays exact plain-find hunks, checks the result's hash, compiles, writes, then reads back bytes and djb2. script_read tails match, and --!strict is line 1 of all eight.
- [x] Studio has 50 scripts with djb2 sum 106953760395, equal to the gated scratch copy row by row. Exactly 8 differ from 913f539, and all 13 server scripts are identical to it.
- [x] Remote cross-reference: nothing added (R1 clean).
- [x] Purchase-finished handlers untouched (R2). ProcessReceipt assignments in place: 1 (unchanged, server).
- [x] No handlers in this step; RateLimiter is unchanged (E5, R3).
- [x] No DataStore code in this step (E4). SCHEMA_VERSION = 3, hash 63511b45536c0867, unchanged against the stage-361 snapshot.
- [x] No magic numbers outside Balance and the gui; no loadstring in game code (E3); no permission flag (E2); no 0 ids (C1).
- [x] Mirror gate on the final gated copy: MIRROR GATE PASSED, 50 files. remote-audit, exploit-lint, content-lint, schema-guard, Selene and StyLua all report 0 findings.
- [x] Instances proved: ReplicatedFirst holds LoadingBackdrop, LoadingGui (Phase "Splash", in the designer's ship state, untouched) and LoadingScreen (no attributes).
- [x] Edit unit cases, through a fresh loader (each module compiled from its Source, so Studio's require cache never serves an old draft):
  - growerLbs reproduces B3's table:
    - Thu 22 Oct 12:00: all 0.
    - Thu 29 Oct 12:30: pip 1820/7, fern 1820/7, theo 2145/7, mabel 2875/7 medal 1, rosie 2520/7 medal 1, bert 1250/5. This equals the walkthrough's step-5 table.
    - Sat 28 Nov 19:00: pip 20720, fern 20720, theo 25620, mabel 35880 Champion, rosie 30800 Champion, bert 16570.
  - compileRoute on the nine draft routes with stub X marks: every leg speed 5.00 (inside 3.5-7), slack from 373.3 to 483.6 s (all at least 0).
  - FairShowcase first rows at nine clocks, in UTC and local time: opening, eveningnow, lantern, eveningnow, season, season, finaleday, results, over. 0 rows over A1's limits, 0 unfilled placeholders, configProblems 0.
  - 48 folk lines, the longest 49 characters (max 50); FolkLineWhen 16 entries; FolkRules.configProblems 0.
  - The line pools allow the right keys at each clock. Thu 29 Oct: rosie Hello and Tip1-5. Thu 22 Oct: rosie Hello, Wait, Tip4; bert Hello, Wait, Tip3.
- [x] Play proofs. Twelve sessions, each under the DevPlayLock and 37-120 s long; the lock and every Dev* attribute were cleared after each. Natural boots (screen time from LoadingScreen's start):

  | Clock (UTC) | ClosedBy | ShownSeconds | FirstRow | Rows | Preload | Moment end | Moment held | Moment began |
  |---|---|---|---|---|---|---|---|---|
  | Thu 22 Oct 12:00 | Ready | 3.12 s | opening | 4 | 17/17 | Done | 2.37 s | 1.10 s |
  | Thu 29 Oct 12:30 | Ready | 2.92 s | lantern | 5 | 17/17 | Done | 2.35 s | 0.92 s |
  | Tue 1 Dec 12:00 | Ready | 2.78 s | over | 3 | 17/17 | Done | 2.41 s | 0.72 s |
  | Thu 29 Oct, final versions | Ready | 3.22 s | lantern | 5 | 17/17 | Done | 1.11 s | 2.46 s |

  - The screen left by itself every time, between 2.78 and 3.22 s, well inside 15 s.
  - "Moment end Done" means the moment ended in the same frame as Done, which is 0.35 s (FadeSeconds) after the leave starts.
  - The first three boots ran before the amendment edits to Balance and Portraits and the dev-hook move. None of those touches the natural boot path except the walk id, and the final-versions boot covers that.
  - Every boot was a fresh Memory profile (TutorialStep 0) and heard HostWelcome. HudGui was enabled and both loading guis were gone.
- [x] Cap drill (DevLoadingIgnoreLoaded on the script), four runs:
  - ClosedBy "Cap" at 15.016 s, 15.010 s, 15.014 s and 15.014 s.
  - LoadingMomentEnd "Done" after 14.33 s, 14.35 s, 14.31 s and 14.05 s. The moment ended at the cap leave's Done, not at the 20 s backstop.
  - Watcher timeline (client time): Leaving 12.37, Done 12.72, LoadingMomentEnd Done 12.72, host HostWelcome 14.02. So HostWelcome came 1.30 s after LoadingPhase "Done".
- [ ] Skip that closes the screen with ClosedBy "Skip" (after Loaded) was not exercised live. See issue #3.
  What was proved: in the cap drill, the Return key at 13.8 s into the screen switched it to Plain, then the cap closed it 0.36 s from Leaving to Done. DevSkipLoading gives ClosedBy "Dev" at once, the guis are never parented, FairClient's moment reads "None", and HostWelcome still plays.
- [x] Logs in every session:
  - Client: no warnings or errors from game scripts. The only lines were my own MCP tool errors (a loadstring attempt; VirtualInput hitting CoreGui).
  - Server: one MessageWarning, "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)". This is v361's designed Studio-only notice from unchanged server code.
- [x] get_console_output: only that PlayerData notice.

ISSUES:
#1 [MEDIUM]: The loading dev hooks cannot live on ReplicatedFirst
Location: architecture A2, "ReplicatedFirst attributes the preflight removes"; ReplicatedFirst.LoadingScreen
Expected: DevLoadingIgnoreLoaded on ReplicatedFirst reaches the client.   Actual: in play the server read true and the client read nil, still nil at 50 s. Attributes on the ReplicatedFirst service never replicate.
Impact: as specified, the cap drill and DevSkipLoading would silently do nothing.
Fix: luau-scripter, done. LoadingScreen reads both hooks off its own script, ReplicatedFirst.LoadingScreen; an instance's attributes replicate with it. Architect and Game Master: restate A2, make the preflight's Dev* sweep cover ReplicatedFirst.LoadingScreen, and have Test 8 set `ReplicatedFirst.LoadingScreen:SetAttribute("DevLoadingIgnoreLoaded", true)`.
#2 [MEDIUM]: FolkRoutes are still B2's drafts
Location: Content.FolkRoutes (9 rows)
Expected: rows from report 141 section 4, "THE ROUTES AS PROVED", using only its directed legs and its 79 MarkIds, with handoff 143 section 5's pauses, acts and shares.   Actual: the draft rows. They were finished and installed before your second amendment arrived, so per that amendment step 2 replaces them.
Impact: none at run time in step 1, since nothing compiles routes until FairFolk (step 2). A Test 6 check that every route mark is a FolkMark would fail until then.
Fix: luau-scripter, step 2.
- Use the proved chains: family, family_child_anchor, family_child_linger, rosie, rosie_away, bert via X_Y2, bert_away, board, and the three trips with their backs.
- Apply handoff 143's differences from my drafts:
  - rosie_away and bert_away linger at the end with act Watch;
  - rosie_away's N2 act is Look, and bert_away gains an N3 pause of 6 s with act Look;
  - bert's C10 linger act is Watch;
  - the trips' home anchors use act Watch.
- Re-run the compileRoute unit cases on the real FolkMarks.
#3 [LOW]: A Skip that closes the screen cannot be timed through the MCP
Location: walkthrough step 2 and Test 8, "Skip works after 1 s"
Expected: ClosedBy "Skip".   Actual:
- The screen leaves 2.8-3.2 s after it starts, but the first MCP call lands 6-11 s into the client.
- user_mouse_input on PlayerGui.LoadingGui.SkipButton failed twice: "VirtualInput::SendMousePosition: position (142.9, 118.9) hits CoreGUI" (then 367.0, 214.3). Its first try returned "Instance not found".
- user_keyboard_input Return works; it is how Plain was proved.
Impact: a tester will see ClosedBy "Ready", which the walkthrough accepts. The Skip-to-close code is the same skip() as the proved Plain path, taking its `_loaded` branch.
Fix: computer-player and roblox-playtester: use the keyboard (Return) and the cap drill for Skip. Game Master: accept the evidence above.
#4 [LOW]: Handoff 143's open question Q4 is still open
Location: LoadingGui.Programme.Lead.Line
Expected: the architect's answer.   Actual: at Larger and Largest text sizes only the rows' When lines hide (A6); Lead.Line stays.
Impact: at Largest, the Line may overlap the headline.
Fix: architect decides. If yes, it is one setShown line in showWords.
#5 [LOW]: Q6, ClientState.portraitImage has no "Loading." branch
Location: StarterPlayerScripts.Client.ClientState (outside this step's list)
Expected: PortraitKey "Loading.<Name>" resolves.   Actual: LoadingScreen sets its own images, so nothing breaks in play. A verify chunk that resolves PortraitKey through ClientState gets "".
Impact: tests only.
Fix: luau-scripter, a one-line branch later, if a verifier needs it.
#6 [LOW]: Optional handoff motions not built
Location: LoadingScreen
Expected: per handoff 2.1, Splash.Status "may breathe", and the new dot and outline get a pop.   Actual: no breathing, which would need a new tunable for a Splash that shows under 1 s. No pop, because Dots.DotK and RowK.Highlight have no UIScale in the built tree.
Impact: cosmetic.
Fix: experience-designer adds the UIScales (and asks for the breathing) if wanted; luau-scripter then wires them.
#7 [LOW]: The lantern card's "soon" date reads as a local date
Location: FairShowcase window rule (LoadLanternWhenSoon "From {date}")
Expected: the document's "From Mon 26 Oct".   Actual: "From Sun 25 Oct" in US Eastern. The window opens Mon 26 Oct 00:00 UTC, and A1 shows local dates.
Impact: correct for each player's clock, but different from the document's text.
Fix: architect or designer confirms the local reading.
#8 [LOW]: On the draft family route the child crosses its parent
Location: FolkRules.poseAt, follower on the family route
Expected: the child keeps clear of the parent.   Actual: it passes within 0.12 studs of the parent at the two there-and-back pauses (τ about 61.8 and 98.1).
Impact: cosmetic, for a moment.
Fix: luau-scripter, step 2: re-check on the proved chains and FairFolk's renderer.
#9 [LOW]: Deviations from the architecture text, for the record
Location: Balance.Loading, FairClient, Content.Attributes
Expected: the architecture's tables and hook list.   Actual:
- four Balance.Loading keys added (LeadSwapAt, SkipPopFrom, ShimmerSeconds, ShimmerRestAt);
- two FairClient hooks added (LoadingMomentEnd, LoadingMomentSeconds);
- Attributes.WalkStudsPerSecond added;
- 48 lines rather than 46 (your amendment);
- LoadingScreen implements handoff 143 sections 2.1-2.6 rather than the brief's simpler fade, within its contract:
  - the leave turns the words off at once and lifts the backdrop (Quad In);
  - the Skip pops in and is the gamepad's selection;
  - the Skip moves to the programme's corner at the Fit scale, with its limits and text scaled;
  - the overflow rule hides rows past the Skip's top;
  - the lead cross-fades on the ease-cam token, and its words swap at LeadSwapAt;
  - the shimmer slides before Loaded, and the fill counts up on the count token;
  - PreferredTransparency scales the chip, the dots and the row outlines, never the scrim.
- Earlier step-1 decisions still stand:
  - anchorArrive and anchorLeave are optional, defaulting to Balance's 520 and 14 (the handoff's values);
  - rota names a route id, and `follows` and `whenOne` are new fields;
  - pip is named "Pip";
  - faces and the three Hub growers' shirtHex stay nil until S4 and the world-builder's colours;
  - "days to go" counts local calendar days;
  - progress counts preload items.
Impact: none at run time.
Fix: architect adds these rows to the Balance table and the hook list.

WAITING ON AIDEN:
- None

GATED COPY: C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/0b16eaeb-709a-42a2-a23b-600d78c66e29/scratchpad/d41s1/gate (mirror-gate PASSED). I did not touch src-mirror.

CHANGED AND NEW SCRIPTS (bytes, djb2 with h = (h*33 + byte) mod 2^32 from 5381):
- ReplicatedFirst.LoadingScreen (LocalScript, new): 39142 bytes, djb2 1381257619
- ReplicatedStorage.Shared.FolkRules (ModuleScript, new): 32544 bytes, djb2 1148332473
- ReplicatedStorage.Shared.FairShowcase (ModuleScript, new): 17637 bytes, djb2 2159964102
- ReplicatedStorage.Shared.Config.Balance (ModuleScript): 23252/958536563 -> 28545 bytes, djb2 711955861
- ReplicatedStorage.Shared.Config.Content (ModuleScript): 46114/2716572962 -> 74464 bytes, djb2 30106474
- ReplicatedStorage.Shared.Config.Portraits (ModuleScript): 4603/1626500490 -> 5506 bytes, djb2 1294634195
- StarterPlayer.StarterPlayerScripts.FairClient (LocalScript): 10150/3837548631 -> 13273 bytes, djb2 2418987814
- StarterPlayer.StarterPlayerScripts.Client.PatchView (ModuleScript): 27742/593981413 -> 27871 bytes, djb2 3661511603
- Studio total: 50 scripts, djb2 sum 106953760395

TOTAL: 8 scripts, 6780 lines
READY FOR REVIEW
