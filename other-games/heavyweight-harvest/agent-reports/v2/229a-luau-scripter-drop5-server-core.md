=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build (GM decision 80), core games first (GM decision 81): luau-scripter step 2a, the server core
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/229a-luau-scripter-drop5-server-core.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (Scripts Detail, Service Architecture, Data Flow, Config, Monetization and Policy, GM decisions 1-81), reports/v2/185 (wins where it differs), reports/v2/226 (INTERFACE CONTRACT, REMAINING FOR STEP 2 items 1-3), reports/v2/228b (section 11, the world-GUI templates)
Mode: E cross-cutting (step 2a of the server: the two shared services and their config rows; the game services are the other scripter's 2b, and Main, Analytics and PlayerData's header are 2c)
Task: Balance Fair.PassSeconds = 1; Content's fairgames loading row from Sat 24 Oct; NEW FairCardService and FairRoundService to the fixed contract; Main not wired

Outcome: step 2a is in Studio, written and read back. FairCardService and FairRoundService are new ModuleScripts in ServerScriptService.Services; Balance and Content changed by hunks. All four went in through ONE non-yielding execute_luau chunk (about 19:1x UTC, 25 Oct), with a pre-write and a post-write sandbox suite, then one more non-yielding chunk (fix 1) changed FairCardService by two hunks, and the suite ran again: `RESULT written 107 pass, 0 FAIL`. Nothing requires the two services yet (Main is 2c), so on a live server nothing changes: no Fair_* RemoteEvent exists, no handler is bound, ReplicatedStorage FairOpen is never set, and Fair.LiveEnabled reads false. The place is safe to publish as it stands. I did not save, publish or start a play session. I did not touch Main, Analytics, PlayerSchema, PlayerData, Config.Portraits, purchases, ProcessReceipt, MonetizationService, Workspace.Map, gamemaster/, or the other scripter's modules (none existed during my run).

SCRIPTS CREATED:
- ServerScriptService.Services.FairCardService (ModuleScript, 1,112 lines; 39,205 B, djb2 2141187275; mirror src-mirror/ServerScriptService/Services/FairCardService.luau) — the Fair Card on the server: isOpen (the live switch), now/today/isPaused/featured, recordResult (ONE PlayerData.update in the blueprint's seven steps, then the announcements), the 1-s pass (FairOpen, FairDay, FairFeatured, FairPrize, FairPaused), the Card*/Pennant_*/Best_* attributes, the GameSign SignGui clones and today's bests, the signpost's game boards, Ui_Notify rows 31-34, analytics, onJoin/clear/setPublisher, dev (Studio: State, Result, Featured). No rail row (GM ruling on issue #2).
- ServerScriptService.Services.FairRoundService (ModuleScript, 485 lines; 17,392 B, djb2 1259423027; mirror src-mirror/ServerScriptService/Services/FairRoundService.luau) — the Fair_Start, Fair_Input and Fair_Leave handlers, one round per player, FairRound/FairRoundId, reach to the game's GameStart marks, dispatch to the registered game, register/endRound/inRound/clear/dev (Studio: State). The only input kind is "Stroke"; there is no Fair_Cheer.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 938 -> 940 lines; 44,088 B djb2 41830768 -> 44,242 B djb2 2162777114) — Fair.PassSeconds = 1 (the fair's 1-s pass, also GuessService's reveal pass), and the Fair comment names it; "DevSimulateLive is set" reads "is true" (the code's test). [rewrite by 1 line hunk]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 3,172 -> 3,201 lines; 115,753 B djb2 2765721043 -> 117,345 B djb2 2746240317) — 7 line hunks:
  - LoadingCards "fairgames": from = 1792800000 (Sat 24 Oct 2026 00:00 UTC). Its to (1794585600) and whileFairOpen true are kept, and FairFeatured.anchor stays 1793980800. (the task)
  - Text: SignMarkUnder "under %s" and SignMarkWithin "within %s%%" (handoff 228b section 10's keys; the signs' Marks.Mark1..3, which FairCardService writes from FairGames' marks), and SignFeatured's words "This week: counts double" -> "×2" (228b's proposal; the sign's badge is drawn for "×2"). The Text comment names the format rows. (ISSUES #3)
  - FairInputs = { { id = "Stroke", maxValue = 0 } } with the FairInput type and FairInputIndex (uniqueness assert, exported): Fair_Input's kind on the wire is this table's index, append only, so the client (step 3) and the server share one definition. (ISSUES #3)
  - The header names the step-2a rows.
  [rewrite by 7 line hunks, one Source assignment]
- Line counts are Source-split counts (string.split on "\n"), as in reports 224 and 226. All four files start with `--!strict`, end with a newline and hold no CR.

REMOTES:
- Fair_Start (RemoteEvent, client->server, payload: gameIndex whole 1..#FairGames, option whole 0..31) fired by: client step 3, FairPlay's literal FireServer site (not written yet), handled by ServerScriptService.Services.FairRoundService (onStart, bound in init; Main 2c creates the RemoteEvent)
- Fair_Input (RemoteEvent, client->server, payload: kind whole 1..#Content.FairInputs (1 = Stroke), value whole 0..FairInputs[kind].maxValue (0 for a stroke)) fired by: client step 3, FairPlay (not written yet), handled by ServerScriptService.Services.FairRoundService (onInput)
- Fair_Leave (RemoteEvent, client->server, payload: none) fired by: client step 3, FairPlay (not written yet), handled by ServerScriptService.Services.FairRoundService (onLeave)
- Ui_Notify (RemoteEvent, server->client, payload: (row index, a, b, c, d), numbers only) — rows 31 FairPunch, 32 FairPrize, 33 FairPennant, 34 FairResult fired by ServerScriptService.Services.FairCardService, read by the client's Notify (unchanged; its rows 31-34 handlers are step 3)
- R1 consequence: the mirror-gate will report Fair_Start, Fair_Input and Fair_Leave as R1 (high) until step 3 ships FairPlay's three FireServer sites (ISSUES #1). A scratch run of `foreman.mjs mirror-gate` on HEAD's mirror plus my four files gave exactly those three findings and nothing else (selene 0, stylua 0, exploit-lint 0, content-lint 0, schema-guard 0).
- Fair_Guess is GuessService's (2b). Fair_Cheer is nowhere (script_grep finds only FairRoundService's comment "There is no Fair_Cheer").

INTERFACE CONTRACT:
- The contract, exactly as given (implemented with these signatures; nothing changed):
  - `FairRoundService.register(gameId: string, handlers: Handlers)` with `export type Handlers = { kinds: { string }, canStart: (player: Player, option: number) -> (boolean, string?), begin: (player: Player, option: number, mark: Mark) -> (), input: (player: Player, kind: string, value: number, t: number) -> (), abandon: (player: Player) -> () }` and `export type Mark = Attachment | BasePart`
  - `FairRoundService.endRound(player: Player, gameId: string)`, `inRound(player: Player): string?`, `clear(player: Player)`, plus `init()` and `dev(op: string): string`
  - `FairCardService.recordResult(player: Player, gameId: string, result: Result): Outcome` with `export type Result = { tier: number, best: number?, place: number?, extra: ((profile: Profile) -> ())? }`
  - `FairCardService.isOpen(): boolean`, `now(): number`, `today(): number`, `isPaused(): boolean`, `featured(): number`, plus `init()`, `onJoin(player)`, `clear(player)`, `setPublisher(fn: (Player) -> ())`, `dev(op, first?, second?, third?): string`
- The Outcome type (FairCardService exports it; the game services read it):
  ```lua
  export type Outcome = {
  	recorded: boolean, -- false: closed, unknown or cut game, not started, unwritable profile, or a refused update (an extra that threw)
  	gameIndex: number, -- the game's Content.FairGames index (0 for an unknown id)
  	day: number, -- the card's day: today on the season clock
  	cleared: boolean, -- the mark clears the game (FairRules.cleared)
  	punched: boolean, -- this result was the game's first clear on today's card (its bit was set)
  	holesAdded: number, -- holes it punched (0 when already punched today, or the card was full)
  	holes: number, -- the card's holes after it
  	full: boolean, -- the card holds FairCard.Holes holes after it
  	prizePaid: boolean, -- this result paid today's prize
  	prizeIndex: number, -- the FairPrizes row paid (0 when none was paid)
  	prizeCoins: number,
  	prizeCropId: string?,
  	prizeSeeds: number,
  	tier: number, -- the pennant tier the mark reaches (0-3)
  	newPennants: { number }, -- the tiers it newly won, lowest first
  	pennantCoins: number, -- the coins they paid
  	pennantTier: number, -- the highest pennant tier held in this game after it
  	best: number?, -- the kept personal best after it (nil: none)
  	newBest: boolean, -- it set a new personal best
  	todayBest: boolean, -- it is this server's best of the day in this game (its sign shows it)
  }
  ```
- Rules the game services rely on (for the Game Master to pass to the 2b scripter):
  1. Register once at init; register asserts on an unknown id, a game that is not kind "Round" (only the regatta this release; Guess and Ducks never register), a second registration, a missing handler, or a kind that is not a Content.FairInputs id.
  2. Handlers never yield. Each runs in pcall: a canStart that throws refuses (one warning); a begin that throws ends the round through abandon; input and abandon errors warn once.
  3. canStart(player, option): FairRoundService has already checked RateLimiter, types and ranges, an enabled registered Round game, PatchIndex > 0, canWrite, isOpen, not paused, not in a round, a live character within the row's reachStuds (regatta 30) of the game's nearest GameStart. The regatta should accept only option 0. Return (false, reason) to refuse; the reason shows only in Studio's dev State.
  4. begin(player, option, mark): FairRound = gameId and FairRoundId + 1 are already set; mark is the nearest GameStart (for the regatta, Dock.Planks.StartPromptAnchor, an Attachment). begin may call endRound.
  5. input(player, "Stroke", 0, t): t = workspace:GetServerTimeNow() at arrival; it arrives only while the fair is open and the player's round is this game's; the game ignores strokes outside its own Racing phase.
  6. abandon(player): on Fair_Leave, on the player's leave (FairRoundService.clear) and when FairOpen turns false; the game gives its DNF (recordResult with tier 0, best nil) and FairRoundService clears the round afterwards whatever the game did.
  7. endRound(player, gameId) after the result; it clears only that game's round.
  8. recordResult: tier is the round's mark in the game's unit (regatta finishDs, 0 for a DNF; guess band 0-4; ducks fullDays + 1); best is a whole number of 0 or more in bestUnit (finishDs; lbs off; days) or nil, and any other value is left out with one warning; place is the regatta's 1-6. extra(profile) runs inside the same update, after the punch, prize, pennants and best; it must not yield, must touch only its own block (fair.guess, fair.ducks), and if it throws nothing is recorded. recordResult never yields and refuses while closed.
  9. **The Guess's punch rule is inside FairCardService:** pass tier = band always. A Guess-kind result punches only when profile.fair.guess.day is today on the season clock (read in the update, before extra runs); a guess revealed on a later day still pays its pennants and best. Use Outcome.punched (or holesAdded > 0) for row 35's d. Do not zero the tier for a late reveal: that would lose its pennants and best.
  10. **FairCardService sends Ui_Notify 34 FairResult for Round games** (the regatta), DNFs included, and also when nothing could be recorded while open (an unwritable profile: the blueprint's "the result card shows the mark"). RegattaService must not send row 34. Rows 31-33 are FairCardService's too; GuessService sends 35 and DucklingService 36-37.
  11. The backup release onto a lane's exit (Balance.Fair.ExitPivotBeyondStuds) is RegattaService's: only it knows the lane's exit (Dock.Planks.Lane<k>Exit). FairRoundService's contract has no exit mark. (ISSUES #4)
  12. Never write FairRound or FairRoundId (FairRoundService's), FairOpen, FairDay, FairFeatured, FairPrize or FairPaused, or the Card*, Pennant_* and Best_* attributes (FairCardService's).
- Attributes:
  - ReplicatedStorage FairOpen (boolean), FairDay (number), FairFeatured (FairGames index), FairPrize (FairPrizes index), FairPaused (boolean) set by FairCardService's 1-s pass (written on change; FairOpen last), read by FairShowcase now and the client from step 3; FairRoundService watches FairOpen.
  - Player CardDay, CardHoles, CardPunched (mask), CardPrizeDay, CardIntroDay, Pennant_<gameId> (0-3), Best_<gameId> (absent until a best exists; a 0 best is a best) set by FairCardService, for the enabled games only. The Card* attributes describe today's card: a card from an older day reads CardHoles 0 and CardPunched 0 with CardDay today, and the profile rolls it at the next result.
  - Player FairRound (game id, "" for none) and FairRoundId (one more than the attribute's value per round) set by FairRoundService.
  - GameStart marks: GameId (read); Lane (Attr.LanePrefix, "Lane") read only in dev State (no mark carries one this release; ISSUES #10).
- Config keys: Balance.Fair.PassSeconds = 1 (new). Read, unchanged: Balance.Fair.LiveEnabled (false), Balance.FairCard (Holes 3, FeaturedPunches 2, PennantCoins {100, 250, 500}, FinalePause*), Balance.RemoteCooldowns.Fair_Start 1 / Fair_Input 0.08 / Fair_Leave 0.5 (RateLimiter's), Content.FairGames, FairPrizes, FairFeatured, GuessBands, FairInputs (new), Text (TodayBest, TodayBestNone, SignClear_<id>, SignPaused, SignFeatured, SignRacers, MarkSeconds, MarkLbsOff, SignMarkUnder, SignMarkWithin, SignpostRegatta, SignpostKite), Messages 31-34, Attributes, Tags.GameStart and GameSign.
- Authority: the server owns the card's day (season clock), the featured game, the pause and the prize; every punch, pennant, best and payout (one PlayerData.update in recordResult); who is in a round; reach; and the stamp time of every input. The client sends a game index and an option, an input kind index and a whole value, or nothing.
- The live switch: isOpen() = Balance.Fair.LiveEnabled == true or the server does not count as live; it counts as live when it is not Studio, or Studio with ServerStorage DevSimulateLive == true. Read live on every call; the pass publishes FairOpen within 1 s.
- The signs (handoff 228b section 11): each GameSign of an enabled game gets SignGui_<gameId> cloned as SignGui (an existing SignGui child is reused), written, Enabled = FairOpen, then parented. Written: ClearLabel (SignClear_<id>, SignPaused while paused), Featured.Visible (the featured game's sign, hidden while paused) and Featured.Label (SignFeatured), Marks.Mark1..3 (regatta "under 50 s / 44 s / 40 s" from marks {499, 439, 399}; guess "within 10% / 5% / 2%" from bands {2, 3, 4}), RacersLabel (SignRacers), TodayLabel (TodayBest with the DisplayName and FairRules.markText, else TodayBestNone). The nest sign's CountLabel is never written by the server (228b question 7: each player's own count; step 3). A sign of a cut game (pull, kite) gets no clone. The signpost: Board_Regatta and Board_Kite FrontGui/BackGui WordLabel get SignpostRegatta and SignpostKite; Board_Pull is never looked up, so its parking cannot break anything.

INSTANCES CREATED:
- None besides the two ModuleScripts above. Every test instance (a temp world Folder, cloned sign GUIs, stub ModuleScripts, module clones) was unparented and destroyed in its chunk. The staged texts lived only in the Edit VM's _G.__d5s2a, cleared at the end.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (relative to T-Interactive/games/giant-pumpkin/; unchanged, SCHEMA_VERSION 4, frozen by decision 16; no shape change: the services write the v4 fields fair.card, pennants and bests through PlayerData.update)

FIXES APPLIED:
- N/A (a build step). Fix 1 below is a change to my own new module before handoff, found in self-review.

HOW THE WRITES WERE MADE:
- **Base, read-only probe first.** 56 scripts, djb2 sum 119,048,047,357. That is HEAD's 119,037,331,768 with one difference: Config.Portraits is 6,437 B djb2 19108592 in Studio against the mirror's 5,305 B djb2 8393003 (the Game Master's module, changed after 32387af; not mine). Balance and Content equalled the mirror rows (44,088 / 41830768 and 115,753 / 2765721043). ServerStorage and ReplicatedStorage had no attributes; Remotes held the 10 shipped RemoteEvents; the GameStart, GameSign and DuckHome tags and the three SignGui templates were as 228b describes.
- **Local build** (scratch s229a/): the two modules written against the mirror's APIs; Balance and Content built from the mirror files by hunks (exact, unique, in order; the backward replay equals the base). StyLua 2.5.2 --check with the game's stylua.toml: clean. Selene 0.29.0 with the game's selene.toml: 0 errors, 0 warnings, 0 parse errors.
- **Staging:** stage-1..4 put FairCardService (two parts), FairRoundService, the 8 hunks and the test harness into _G.__d5s2a, each checked on arrival by bytes and djb2; the hunk sizes matched the local ones byte for byte (UTF-8 kept).
- **Pre-write suite:** `RESULT staged 105 pass, 0 FAIL` (sandbox below).
- **The install:** one chunk, place assert first, IsEdit, both services absent, Balance and Content not open in an editor and at the base hashes; it built and compiled all four texts, checked `--!strict` and the expected hashes, then wrote the two Sources and created the two ModuleScripts (Instance.new, Name, Source, Parent) with no yield, read every one back, and would have put the old Sources back and destroyed the new modules on any failure. It returned `INSTALL d5s2a: PASS, written in one chunk with no yield`.
- **Post-write suite:** `RESULT written 105 pass, 0 FAIL`.
- **Fix 1** (self-review, blueprint "Existing system interactions": "an unwritable profile: the round plays, the result card shows the mark, nothing is recorded"): recordResult sent FairResult only after a commit. Two hunks (the header and the failure branch) make a Round game's FairResult go out when the fair is open but nothing could be recorded (mark, best 0, place). One chunk with the hash check before, a compile, read-back and an in-chunk restore: `FIX 1 PASS: FairCardService 39205 B djb2 2141187275, 1112 lines (was 38736 B djb2 1586371619)`. The suite then ran on the written Sources with two more checks: `RESULT written 107 pass, 0 FAIL`.
- **The sandbox** (no Instance in the DataModel, no attribute anywhere): each module loaded with loadstring and setfenv, with a private require (the staged or written texts for the four, the live Sources for FairRules, SeasonCalendar and DayMath), stub services (PlayerData with a whole-number reconcile check, SeasonService.now on a test clock, Analytics, RateLimiter, PlayerSchema), and fake ReplicatedStorage, ServerStorage, CollectionService, Players and RunService. FairCardService ran against an unparented temp world (sign parts, signpost boards) with the real Assets.Ui templates cloned onto it; FairRoundService against fake GameStart marks, a fake character and the fake remotes' handlers. The 107 checks, at Mon 26 Oct 12:00 UTC (day 20752, regatta featured):
  - config: Fair.PassSeconds 1, LiveEnabled false, FairInputs, the Text rows, fairgames from 1792800000 to 1794585600 with whileFairOpen, the anchor kept, FairRules.configProblems empty;
  - isOpen true in Studio and false with DevSimulateLive; init's shared attributes (FairOpen true, FairDay 20752, FairFeatured 3, FairPrize 5, FairPaused false);
  - the signs: three clones, none on the pull's sign or an unknown id (one warning), the marks "under 50/44/40 s" and "within 10/5/2%", the clear lines, the badge on the regatta only with "×2", the racers line, "Be the first today!", the nest's CountLabel left as the template's, the signpost words;
  - the money path: a 38.0 s regatta punches 2 (featured), wins pennants 1-3 (850 coins, endings 100/350/850, SKU Pennant_regatta), best 380, the notices in order (34, 33 x3, 31), the publisher once, the sign's "Today's best here: Sunny · 38.0 s"; a second regatta punches and pays nothing; another player's 37.0 s takes the sign; a guess on its day fills the card (3 of 3) and pays the day's prize once (3 Lumina seeds, FairPrize 5,0,crop,3) with its extra committed in the same update; the ducks after the full card tick the mask (7) with no hole and no second prize; a late guess pays pennants and its 0 best with no punch; a fractional best is left out with one warning; an extra that throws records nothing; an unwritable profile records nothing but still gets FairResult; a closed fair sends nothing; unknown and cut games record nothing;
  - the day change (Tue 27 Oct): FairDay 20753, FairPrize 6, the cards read empty, the today lines cleared, the next ducks clear punches 1; closing (DevSimulateLive) records nothing, sets FairOpen false and disables the signs, and reopening restores them; the finale pause sets FairPaused, the signs read "After the Grand Weigh-Off" with no badge, and it ends after; dev State, Featured across the anchor weeks (regatta, then ducks) and Result's one-player rule;
  - FairRoundService: register's five refusals and one success; Fair_Start begins the regatta with option 0 and the mark, sets FairRound and FairRoundId 1 and logs FairRoundStarted 3; one round per player; Fair_Input passes only a whole Stroke 0 with the server's time; endRound of another game keeps the round; FairRoundId counts up; Fair_Leave abandons; bad indexes, options, the Guess and the cut pull, out of reach, no patch, unwritable, dead, canStart's refusal (noted "full"), a begin that throws (abandon), paused: all refused; closing the fair ends the running round through abandon; while closed nothing starts and there is nothing to leave; clear abandons.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - The install's and fix 1's own read-backs, then a read-only verify: Balance 44,242 B djb2 2162777114 940 lines, Content 117,345 B djb2 2746240317 3,201 lines, FairCardService 39,205 B djb2 2141187275 1,112 lines, FairRoundService 17,392 B djb2 1259423027 485 lines; each line 1 `--!strict`, each ends with a newline.
  - script_read, last 20 lines of each: FairCardService 1093-1112 ends `return table.freeze(FairCardService)`; FairRoundService 465-485 ends `return table.freeze(FairRoundService)`; Balance 920-940 ends `return deepFreeze(Balance)`; Content 3181-3201 ends `FairInputs = FairInputs,` / `FairInputIndex = FairInputIndex,` / `})`.
  - search_game_tree: ServerScriptService.Services.FairCardService and .FairRoundService, both ModuleScript.
- [x] pcall(require, clone) of each new or changed ModuleScript in Edit: Balance clone loads (Fair.LiveEnabled false, Fair.PassSeconds 1); Content clone loads (FairInputs 1 Stroke, SignFeatured ×2, fairgames from 1792800000); FairCardService and FairRoundService clones load beside stub ModuleScripts (Analytics, PlayerData, PlayerSchema, SeasonService, RateLimiter) and return their full APIs: [clear dev featured init isOpen isPaused now onJoin recordResult setPublisher today] and [clear dev endRound inRound init register].
- [x] Remote cross-reference (R1): the three handlers' client callers are step 3's; R1 flags them until then (ISSUES #1). No client fire was added or changed.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (script_grep `ProcessReceipt%s*=[^=]`: only ServerScriptService.Services.MonetizationService:385, untouched)
- [x] Every handler: RateLimiter first, then typeof, whole and range, then Fair_Start's PatchIndex and canWrite, then isOpen() as the first state check (E5, R3); the arguments are an index, an option, a kind index and a whole value, all range-checked, and no client value names a reward or an amount.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4. No DataStore call in my code: every write goes through PlayerData.update.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). The named locals are unit and protocol facts, each commented: PENNANT_TIERS 3 (A2), DS_PER_SECOND 10, PERCENT 100, WHOLE_EPSILON, OPTION_MAX 31 (a sanity bound on an option index). loadstring appears only in my Edit tool chunks (script_grep "loadstring": no match in any script).
- [x] script_grep: `[^%.%w_:]wait%(` no match; `[^%.%w_]spawn%(` no match; `loadstring` no match; `TODO` no match.
- [x] Fair.LiveEnabled false: from the Balance clone require, the sandbox's loaded Balance, and the Source line `LiveEnabled = false,`.
- [x] Instances proved with search_game_tree / inspect_instance; the census after the last write: **58 scripts, djb2 sum 124,550,123,279** (56 / 119,048,047,357 at the start, plus my two modules and the Balance and Content changes; the sum is exact: -41830768 + 2162777114 - 2765721043 + 2746240317 + 2141187275 + 1259423027). Dev*/Fair* attributes on ReplicatedStorage, ServerStorage and Workspace: none. _G.__d5s2a cleared. IsEdit true; get_studio_state: Edit only.
- [x] get_console_output: nothing from my chunks (ISSUES #9 lists what is there).
- [x] Lint on the same bytes: StyLua --check clean, Selene 0/0/0; a scratch mirror-gate run shows only the three R1 findings. The Game Master's mirror-gate is the gate of record.
- [ ] The type check (Studio's Script Analysis, which --!strict drives)
  Not checked: the MCP cannot read Script Analysis, and loadstring compiles without types (ISSUES #7).
- [ ] Runtime behaviour in a play session
  Not run: the task allows Edit only, and nothing is wired before 2c. The sandbox exercised both modules' paths; D18, D19 and D22-D26 run the live paths after 2c.

ROLLBACK:
- **To the base in one chunk (Edit only), proved by a dry run on the final state:** restore.luau with line 2 set to `local DRY_RUN = false`. It refuses unless all four are this step's exact bytes, rebuilds Balance and Content by the reverse hunks, checks they equal the base, then writes both and destroys the two modules. The dry run returned `RESTORE DRY RUN, nothing written: Balance -> 44088 B djb2 41830768 | Content -> 115753 B djb2 2765721043 | FairCardService and FairRoundService -> removed`. Remove or restore the 2b game services first: they require these two modules.
- **The other way back:** the Balance and Content mirror files at 32387af plus deleting the two modules; the same bytes.
- **The chunk files**, in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\s229a\ (src\ holds the four final texts; tools\ the generators; out\ the chunks, regenerated after fix 1, so stage-1..4 plus install now install the final texts in one go):

  | File | Bytes | djb2 |
  |---|---|---|
  | out\stage-1.luau | 22,813 | 1641810740 |
  | out\stage-2.luau | 17,340 | 2333705162 |
  | out\stage-3.luau | 23,982 | 2361745697 |
  | out\stage-4.luau (the harness) | 30,309 | 2663713123 |
  | out\install.luau | 3,532 | 362663044 |
  | out\fix.luau | 2,736 | 3916698815 |
  | out\verify.luau | 3,960 | 1107318758 |
  | out\restore.luau | 8,021 | 1149832885 |
  | tools\test-body.luau | 29,421 | 3316518049 |

STATE LEFT:
- Studio: Edit only. 58 scripts, djb2 sum 124,550,123,279. No staging in _G, no Dev* or Fair* attribute, no test folder, no AgentHelpers. I did not save or publish, and the MCP cannot. The place is safe to publish: nothing requires the two services, so no handler binds and nothing is granted; FairOpen is never set, so every Drop 5 row, card and sign stays hidden; Fair.LiveEnabled is false. Alt+P stays Aiden's.
- Repo: only this report. The mirror should show two new files (FairCardService.luau, FairRoundService.luau) and two changed ones (Balance.luau, Content.luau) at the bytes and djb2 above, besides the Game Master's Portraits.

ISSUES:
#1 [HIGH]: R1 will flag Fair_Start, Fair_Input and Fair_Leave until the client ships
Location: ServerScriptService.Services.FairRoundService:478-480 (`Remotes.Fair_Start.OnServerEvent:Connect(onStart)` and the next two lines)
Expected: each handler has a client FireServer site in the same build.   Actual: the callers are step 3's FairPlay; a scratch mirror-gate gives exactly these three R1 findings (high) and nothing else. GuessService's Fair_Guess will add a fourth until GuessStand ships.
Impact: none for players (nothing is wired; the handlers refuse while closed). The mirror-gate FAILS from this mirror until step 3, and high blocks; this is the build order, not something to suppress. The handlers are written in the codebase's visible form so R1 and R3 audit them.
Fix: luau-scripter (step 3) — FairPlay's three literal FireServer sites with these payloads; the Game Master runs the gate of record after step 3, or has the reviewer judge the three as "FIX: client step 3".

#2 [LOW]: Fair_Leave checks isOpen(), as the task says; rebase 185 and Test 2 make it the exception
Location: FairRoundService onLeave
Expected: the task: isOpen() as the first state check in each handler. 185 Data Flow: "Fair_Leave ... unchanged (leaving is always allowed)"; the playtester manifest's Test 2: "isOpen() in every Fair_* handler except Fair_Leave".   Actual: I followed the task, and made closing the fair end every running round through the game's abandon (FairOpen's change signal), so a closed fair has no round to leave and nobody is stranded. A live server never flips during its life, so the two readings differ only for up to one 1-s pass in Studio under DevSimulateLive.
Impact: none for players.
Fix: Game Master — confirm; if 185's reading is wanted, luau-scripter deletes the three-line isOpen() check in onLeave.

#3 [LOW]: Content rows beyond the task's one date (for the GM and designer to confirm)
Location: Content.Text SignMarkUnder, SignMarkWithin, SignFeatured; Content.FairInputs, FairInputIndex, type FairInput
Expected: the task named one Content change.   Actual: the signs' marks need words (228b section 10 proposed these two keys and FairCardService is their writer), SignFeatured's old words did not fit the badge the designer drew for "×2" (228b's own proposal, keys kept, nothing else reads SignFeatured), and Fair_Input's kind index needs one shared definition for the client and the server.
Impact: none on live (nothing reads them before FairOpen). SignFeatured now reads "×2"; the host's HostFeatured line still says it in words.
Fix: Game Master / experience-designer — confirm the words; any change is a one-line Content edit (keys stay).

#4 [MEDIUM]: the backup release onto a lane's exit is the game's
Location: Balance.Fair.ExitPivotBeyondStuds (the blueprint's Config table says FairRoundService reads it)
Expected: a server PivotTo the exit mark when a rider is still more than 20 studs off after Done.   Actual: the exits are per lane (Dock.Planks.Lane1Exit..Lane6Exit), which only RegattaService knows; the fixed contract gives FairRoundService no exit mark, so FairRoundService does not pivot.
Impact: a client that never releases its pinned character would leave it at the finish until RegattaService pivots it.
Fix: luau-scripter (2b, RegattaService) — pivot after its result when the character is more than Fair.ExitPivotBeyondStuds from its lane's exit.

#5 [LOW]: the four Analytics names are ignored until step 2c
Location: FairCardService EVENT (FairCleared, FairCardFull, FairPennant), FairRoundService EVENT_ROUND_STARTED (FairRoundStarted)
Expected: logged as Analytics.Custom events.   Actual: Analytics.custom ignores any name not in Analytics.Custom, and those are added in 2c; the economy events (Analytics.coins with the SKUs FairCard_<prizeId> and Pennant_<gameId>) already log.
Impact: none (no play is wired yet).
Fix: luau-scripter (2c) — add FairRoundStarted, FairCleared, FairCardFull, FairPennant, GuessMade, DuckFound and DucksAllHome to Analytics.Custom with these exact strings.

#6 [LOW]: the nest sign shows the template's sample count until the client writes it
Location: the SignGui clone on Countryside.Near.DuckPond.NestBox.Box, CountLabel ("3 of 5 home today")
Expected: each player's own count (228b question 7).   Actual: the server never writes it, by design; until step 3's Client.Ducklings writes its local copy, the sample shows wherever the fair is open (Studio after 2c).
Impact: none on live (the sign is disabled while FairOpen is false).
Fix: luau-scripter (step 3) — Client.Ducklings writes CountLabel from the local player's DucksHome (Text.NestCount with Balance.Ducks.Count).

#7 [LOW]: the type check was not run
Location: the four scripts above
Expected: Script Analysis clean under --!strict.   Actual: not readable through the MCP; loadstring compiles without types. StyLua and Selene are clean, and the code follows the codebase's strict patterns (typeof refinements on unknown, casts only on `unknown` and a union).
Impact: a type error would show only as an analysis warning in Studio.
Fix: luau-reviewer — the type-level read in review.

#8 [MEDIUM]: two cross-scripter rules the 2b services must follow
Location: the contract (INTERFACE CONTRACT rules 9 and 10)
Expected: GuessService passes tier = band always; RegattaService does not send Ui_Notify 34.   Actual: both are FairCardService's by design; a GuessService that zeroed the tier for a late reveal would lose its pennants and best, and a RegattaService that sent row 34 would show the result card twice.
Impact: on the reviewer's lens only, if 2b assumed otherwise.
Fix: Game Master — pass rules 1-12 to the 2b scripter and the reviewer.

#9 [LOW]: console lines that are not from this run's chunks
Location: get_console_output
Expected: nothing new from luau-scripter.   Actual: the D17 PlayerData lines (store GiantPumpkinPlayer_v1_Studio_d17m), UIBlox warnings, `LoadStringEnabled is not a valid member of ServerScriptService` and `AssistantCommand:11: attempt to index nil with 'FontFace'` (both noted in 226), and a new `CFrame is not a valid member of Folder "Workspace.Map.Hub.SeedStall.Crates"` (AssistantCommand line 30, function boxOf), which no chunk of mine names.
Impact: none.
Fix: none needed from me; the author of the boxOf probe owns it.

#10 [LOW]: no GameStart carries a Lane, and Content cannot hold an Attributes.Lane key
Location: Content.Attributes (LanePrefix = "Lane"); FairRoundService LANE_ATTRIBUTE
Expected: the GameStart's Lane (the task's "attributes GameId and Lane").   Actual: Content's attribute-name uniqueness assert forbids a second key whose value is "Lane", so FairRoundService reads the mark's Lane through Attr.LanePrefix, in dev State only; the regatta's one mark has none, and a lane game (S1) reads it from the mark begin receives.
Impact: none this release.
Fix: luau-scripter (Drop 5.1) — keep Attr.LanePrefix as the GameStart's lane name, or rename the attribute.

WAITING ON AIDEN:
- None

REMAINING FOR STEP 2C:
1. **Main:**
   - REQUIRED_REMOTES gets Fair_Start, Fair_Input, Fair_Leave and Fair_Guess; the four RemoteEvents are created idempotently in ReplicatedStorage.Remotes and proved (FairRoundService.init errors if any of its three is missing).
   - RUNTIME_SUBFOLDERS gets "Guess".
   - Init order: ... SeasonService (its dev clock first) ... ContestService > FairCardService.init > FairRoundService.init (after FairCardService, which publishes FairOpen before FairRoundService watches it) > RegattaService > GuessService > DucklingService (they register), then FairCardService.setPublisher(GardenService.publish).
   - Join: FairCardService.onJoin, then GuessService.onJoin and DucklingService.onJoin, after SeasonService.onJoin.
   - Leave: RateLimiter.clear > FairRoundService.clear (abandon gives the regatta's DNF while the profile is still writable) > DucklingService > GuessService > FairCardService.clear > ContestService > SeasonService > ShopService > GardenService > MonetizationService > PlayerData.release.
   - #64 at runtime (rebase 185 Main): the Content.CollisionGroups groups, Hub.People parts and characters.
   - DevHooks op Fair: State > FairCardService.dev("State"); Result <gameId> <mark> [best] > FairCardService.dev("Result", gameId, mark, best) for the one player present (best defaults to the mark for the regatta and the ducks; the guess needs it given); Featured [t] > FairCardService.dev("Featured", t); Rounds > FairRoundService.dev("State"); plus the game services' ops. Main's onDevInvoke takes three arguments after op today, so Result's optional best needs a fourth.
2. **Analytics:** the seven custom names (ISSUES #5), 17 of 100.
3. **PlayerData's header** (with the Game Master's go): the Writers line names FairCardService (fair.card, pennants, bests, and coins and seeds through its prize and pennants), GuessService and DucklingService (decision 16 Q1); review 188 #5's whole-number map comment names bests. Comment-only.
4. **Found here, for routing:** ISSUES #4 and #8 (to 2b), #2 and #3 (Game Master), #6 (step 3). In step 3 the client also reads Content.FairInputIndex.Stroke for Fair_Input's kind, and FairPlay's three literal FireServer sites close ISSUES #1.

TOTAL: 4 scripts, 5,738 lines (FairCardService 1,112 + FairRoundService 485 new; Balance 940 and Content 3,201 changed, 31 lines added to them; 218,184 B)
READY FOR REVIEW
