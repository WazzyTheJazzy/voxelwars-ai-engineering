=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build compressed into tonight (Aiden), core games first (decision 81): the server lens, round 2, the re-check after step 2c
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/230c-luau-reviewer-drop5-server-recheck.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (GM decisions 1-83) + reports/v2/185-roblox-architect-drop5-rebase.md (wins where it differs; Main's hunks, #64 at runtime) + reviews 230 and 230b + reports 229c (this step), 229a and 229b (the contract)
Task: re-check after step 2c: the 230 (#2-#4) and 230b (#1, #3, #4, #5's Analytics part) fixes as written; Main's 13 new hunks (401 -> 661 lines) in full; Analytics' seven names; PlayerData comment-only; 229c ISSUES #2 and #3; live safety first
Scope: MEDIUM — 1 script read in full (Main, 661 lines) plus the changed and contract regions of 7 more (FairCardService 202-210, 254-262, 365-389, 556-576, 589-598, 826-975, 1040-1116; FairRoundService 396-485; GuessService 520-655; DucklingService 480-643; RegattaService 760-860; Analytics 20-105; PlayerData 24-38, 244); the five fixed services proved byte-exact by an independent rebuild, PlayerData by a code-only hash, Main and Analytics by a line-level diff against 879ec5c; 20 integration points checked; out of scope: the client (3a's FairPlay, FairCard and its other changed scripts, 3b's GuessStand), Balance and Content (3a's) beyond the keys this code reads, and everything 230 and 230b already passed
Completeness: every in-scope script read to its last line, counts matched: Main 1-661 (661 split lines, as the census); Studio 63 scripts, djb2 sum 135,017,438,503 = 229c's STATE LEFT = the mirror the Game Master wrote and committed during this review (21:33:15Z, 0fba586); each of the eight Sources equals 229c's bytes and djb2 (Main 26,079 B 1951896762, FairRoundService 17,684 B 1084776747, FairCardService 39,407 B 3329016452, GuessService 23,273 B 625329643, RegattaService 28,787 B 2461115415, DucklingService 21,055 B 399090264, Analytics 9,569 B 2900099849, PlayerData 49,552 B 3878908201), all --!strict on line 1, no CR
Play session: none (get_studio_state: Edit only); Edit reads only, nothing written to Studio

FOREMAN FINDINGS: none received: gate not run yet this cycle (the prompt); the Game Master's mirror-gate on this exact state landed during the review and is judged here (reports/last-gate.json 21:33:17Z, mirror 21:33:15Z, 63 scripts, sum = Studio): 1 finding (1 blocking), plus the 4 of 229c's scratch gate
- R1 ServerScriptService/Services/GuessService.luau:643 — FIX → issue #1 (sequencing, as 230b #2: a real orphan until step 3b; no client file fires Fair_Guess, and the binding is in the `Remotes.<name>` form remote-audit pairs)
- R1 ServerScriptService/Services/FairRoundService.luau:478, :479, :480 (229c's scratch gate) — closed, absent from the 21:33 run: Client.FairPlay:379 `remotes.Fair_Start:FireServer(gameIndex, START_OPTION)`, :387 `remotes.Fair_Input:FireServer(STROKE_KIND, STROKE_VALUE)` and :395 `remotes.Fair_Leave:FireServer()` fire each remote by its own name with 230's payloads (FairPlay itself is 3a's lens); no issue
- exploit-lint, content-lint, schema-guard (v4), Selene and StyLua: 0 findings on all 63 files in the 21:33 run

ISSUES: 2 (CRITICAL 0, HIGH 1, MEDIUM 0, LOW 1)

#1 [HIGH]: Fair_Guess is bound on the server and no client fires it yet (Foreman R1, blocking; sequencing)
Location: ServerScriptService.Services.GuessService:641-643   (mirror: ServerScriptService/Services/GuessService.luau:643); the fix lands in step 3b's Client.GuessStand
Expected: every client-to-server remote has its literal FireServer site in the same build (Data Flow: "Literal FireServer sites: 15 ... GuessStand 1"; 230b #2)   Actual: script_grep "Fair_Guess" finds Balance:78 (its cooldown), two Content comments (366, 2910), Main:54 and :295, and GuessService only; the place's only Fair_* fire sites are FairPlay:379, 387 and 395
Impact: none for players: onGuess refuses everything while the fair is closed (230b; isOpen() is false on every live server today), and nothing in Studio sends it. mirror-gate fails (high) until the caller lands, so this lens cannot PASS and nothing stages before 3b.
Fix: luau-scripter (step 3b) — Client.GuessStand fires Fair_Guess by the remote's own name, in FairPlay's form (a table of resolved remotes keyed by name), with the steelyard's whole notch 0..Balance.Guess.MaxNotch; never through a bare alias (`guessRemote:FireServer(notch)` hides the site from remote-audit's leaf match); the server handler stays as it is.
Current code (GuessService:641-643; unchanged by this fix):
```lua
	if guessRemote and guessRemote:IsA("RemoteEvent") then
		local Remotes = { Fair_Guess = guessRemote } -- by name, so remote-audit pairs it with its caller
		Remotes.Fair_Guess.OnServerEvent:Connect(onGuess)
```
Replacement code: none on the server. The client site for Client.GuessStand (step 3b), where `remotes` is GuessStand's table of resolved remotes keyed by name, as FairPlay's fairRemotes() returns (FairPlay:368, 375-379):
```lua
	remotes.Fair_Guess:FireServer(notch)
```

#2 [LOW]: FairCardService.init marks itself initialized before its checks, so a failed init leaves recordResult paying (229c ISSUES #3)
Location: ServerScriptService.Services.FairCardService:1097-1113   (mirror: ServerScriptService/Services/FairCardService.luau:1103)
Expected: a fair init that throws leaves the card refusing: recordResult's guard `not _initialized` (FairCardService:889) is that switch, and Main's startFair fence assumes a service that threw is out   Actual: `_initialized = true` (1103) runs before checkConfig (1104, which asserts the fair's rows) and before resolveNotify, the shared attributes, the day roll, the signs and the 1-s pass. If any of them throws, Main warns and boots on (right), but the flag is already true, so recordResult's guard passes while none of the card's own state exists
Impact: none on a live server today: isOpen() is false while Balance.Fair.LiveEnabled is false, and recordResult refuses on that as well. In Studio, and on live servers after the flip, a fair whose rows disagree (a later Balance or Content edit) would still record results and pay punches, the prize and pennant coins by the normal rules, with no FairOpen published, no day roll, no signs and no pass, while the four other fair inits still run. Nothing pays twice (each extra rides in the same update). The only other reader of the flag is init's own re-entry guard (script_grep `_initialized` in FairCardService: 227, 889, 1100, 1103), so setting it last changes nothing on the success path, and Main calls init once.
Fix: luau-scripter — replace FairCardService.init with the block below (one hunk: the flag moves to the end, one comment line is added). From today's bytes: FairCardService 39,498 B, djb2 2852232710, 1,117 lines; StyLua 2.5.2 --check clean and Selene 0.29.0 0 errors, 0 warnings, 0 parse errors with the game's stylua.toml and selene.toml (scratch copy).
Current code:
```lua
-- Checks the config, finds Ui_Notify, publishes the shared attributes, clones and writes the signs,
-- writes the signpost's boards, then starts the 1-s pass. Main runs it after ContestService.init.
function FairCardService.init()
	if _initialized then
		return
	end
	_initialized = true
	checkConfig()
	_notifyRemote = resolveNotify()
	local shared = sharedAt(SeasonService.now())
	_shared = shared
	publishShared(shared)
	rollToday(shared.day)
	resolveSigns(shared)
	writeSignposts()
	RunService.Heartbeat:Connect(onHeartbeat)
end
```
Replacement code (complete function, paste as-is):
```lua
-- Checks the config, finds Ui_Notify, publishes the shared attributes, clones and writes the signs,
-- writes the signpost's boards, then starts the 1-s pass. Main runs it after ContestService.init.
-- _initialized is set last, so an init that throws part-way leaves recordResult refusing.
function FairCardService.init()
	if _initialized then
		return
	end
	checkConfig()
	_notifyRemote = resolveNotify()
	local shared = sharedAt(SeasonService.now())
	_shared = shared
	publishShared(shared)
	rollToday(shared.day)
	resolveSigns(shared)
	writeSignposts()
	RunService.Heartbeat:Connect(onHeartbeat)
	_initialized = true
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (untouched); Main grants nothing and binds no handler; the fair pays gameplay coins and seeds only through FairCardService.recordResult's one PlayerData.update, which refuses while closed (FairCardService:888-895)
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385 (script_grep `ProcessReceipt%s*=[^=]`); PurchaseFinished appears only in MonetizationService's server-side PromptGamePassPurchaseFinished (188, 386), in no client file
- PolicyService: not applicable, no paid random items and no paid trading (the prize is printed by the day, pennants are fixed marks, the guess is a skill question with no stake)
- Free text between players: none; no TextBox belongs to the game (search_game_tree TextBox: only RobloxPluginGuiService.MaterialPicker's, a Studio plugin)
- Client-supplied amount/reward/position/outcome: none; Main adds no handler; Fair_Start takes a FairGames index and an option, Fair_Input a FairInputs index and a whole value 0..maxValue (now named inputValue, 230 #4), Fair_Leave nothing, Fair_Guess a notch; the server stamps the time and measures reach itself

VERIFIED CORRECT:
- Security:
  - Live safety (the first question): if Aiden pressed Alt+P on this state, a live server stays closed, grants nothing, boots, joins and leaves cleanly, and, from the server side, changes nothing a player sees except #64. Closed: Balance:888-889 `Fair = { LiveEnabled = false,`; FairCardService.isOpen (339, untouched: the Studio file is the base plus 230 #3 only) is `LiveEnabled == true or not countsAsLive()`, and countsAsLive is true on every live server; every fair handler and pass refuses while closed (230, 230b) and so does recordResult; no Dev*, Fair*, Guess* or Duck* attribute on ServerStorage, ReplicatedStorage or Workspace, no ServerStorage.AgentHelpers, no _G staging, no Workspace.Runtime in Edit. Grants nothing: above (KID SAFETY). Boots: the four Fair_* RemoteEvents exist (Remotes holds 14); every fair require, init and setPublisher runs in pcall; none of the five services, FairRules or PumpkinLook makes a yielding call (no WaitForChild, :Wait, task.wait, *Async or InvokeClient; one task.defer, RegattaService:649), so the boot cannot hang on the fair either; the three game inits never throw (a problems list, `_ready`, one warning: GuessService:610-652, DucklingService:586-640, RegattaService:783-857). Joins and leaves: through safeCall; GuessService.onJoin and DucklingService.onJoin return while closed (526, 487); the clears are table clears, and FairRoundService.clear's abandon with no round does nothing. What a player sees: writeSignposts (562-576) rewrites a board only on a difference (setText, 254-258) and Content.Text SignpostRegatta "Mill Pond" and SignpostKite "Kite Hill" (Content:1090-1091) are exactly what Board_Regatta and Board_Kite show on both faces now; the SignGui clones are made Enabled = FairOpen (false, 230); Runtime.Guess is an empty folder; the rest is data: ReplicatedStorage FairDay, FairFeatured, FairPrize, FairPaused and FairOpen false (publishShared 592-598) and each player's Card*, Pennant_* and Best_* from the profile at join (onJoin 941-953, publishCard 368-375, publishMarks 378-389), whose display is the client's (3a, 3b); #64 makes the six Hub rigs non-solid to players (the intended change). The Prize board title (217 F2) is not in these eight files.
  - Main's new surface: no remote handler; DevHooks and its Fair op exist only under RunService:IsStudio() (645-654) as a server-only BindableFunction; each fair dev op errors outside Studio as well (FairCardService:1051, FairRoundService:445, RegattaService:715, GuessService:545, DucklingService:509); devFair's errors come back as strings through callDev (612-614).
  - The boot never stops on a Drop 5 failure: #64 (211-217, and trackCharacter 204-209), the five loadFair (253-283), the five startFair and setPublisher (285-305), joinFair (320-330) and leaveFair (335-348) are all fenced, and the fair loads after the game's own eight inits, so it cannot touch them. The one unfenced Drop 5 line is the four Fair_* names in REQUIRED_REMOTES (51-54), by contract (229a REMAINING 1): they are saved RemoteEvents asserted like the ten, so a deleted one fails loudly at boot (Test 8) instead of shipping a fair whose remotes are gone.
- Data:
  - PlayerData: no code byte changed: 1,312 code lines (blank and `--` lines dropped), djb2 1792779659, in Studio and at 879ec5c alike; neither has a long bracket (`--[`, `[[`, `[=` all 0), so no comment line can hide code; comment lines 119 -> 123; the two edits are the Writers paragraph (26-35: FairCardService's fair.card, pennants, bests, coins and seeds in one update per result, GuessService's fair.guess, DucklingService's fair.ducks) and the whole-number map line (244, naming bests). PlayerSchema untouched (schema-guard v4, 0 findings).
  - No DataStore call in Main's new code or in any fix; 230 #3 only skips a nil write into bests.
- Memory and lifecycle:
  - #64: `_characterParts` (148) holds one DescendantAdded watch per player: replaced on every spawn (groupCharacter 187-202 disconnects the last one first), made only once the groups are ready, disconnected and cleared in onPlayerRemoving (453-457) beside `_characterAdded` (448-452) and before leave; a dev Rejoin keeps the same character's watch (leave does not touch it, and the character is not replaced); the Hub.People DescendantAdded (180-182) is one connection for the server's life; trackCharacter runs before placeAtGate on every spawn (433-436) and for a character already present (438-442), in pcall so placeAtGate always runs.
  - The fair's caches are released by leaveFair in 229a's order, first after RateLimiter.clear (413-414): FairRoundService.clear (the regatta's DNF while the profile can still be written), DucklingService, GuessService, FairCardService, then Contest, Season, Shop, Garden, Monetization and PlayerData.release, as before; a player who left during load still gets every clear.
- Cross-system:
  - The 230 and 230b fixes landed as written: an independent rebuild (879ec5c's mirror file plus the replacement blocks extracted from reports 230 and 230b, each an exact, unique match) gives each Studio Source's bytes and djb2 exactly: FairRoundService (230 #2's three pieces, #4) 17,684 B 1084776747; FairCardService (230 #3) 39,407 B 3329016452; GuessService (230b #1's three blocks, #4's hideStand) 23,273 B 625329643; RegattaService (230b #3) 28,787 B 2461115415; DucklingService (230b #4's hideDay) 21,055 B 399090264. 230b #5's Analytics part: GuessMade, DuckFound and DucksAllHome are in Analytics.Custom (81-83); its Balance row is 3a's.
  - Main against 879ec5c (line-level LCS): 385 of the 401 base lines kept in order; the 16 replaced are header lines 3-14 and 20, RUNTIME_SUBFOLDERS (41, now with "Guess", 57), joinData's comment (168) and onDevInvoke's signature (313, now with `fourth`, 558-564); the 18 raw blocks are 229c's 13 hunks at -U3. Analytics keeps all 244 base lines and inserts two 7-line blocks (25-31, 77-83).
  - Main's calls match the callees: init `()` for all five; onJoin and clear `(player: Player)` (FairCardService 941, 956; GuessService 524, 535; DucklingService 485, 496; FairRoundService.clear 400); setPublisher `(publish: (Player) -> ())` (961) with GardenService.publish `(player: Player)` (GardenService:891); dev: FairCardService `(op, first, second, third): string` (1049), FairRoundService and RegattaService `(op): string` (443, 713), GuessService and DucklingService `(op, first): string` (543, 507); DevHooks Fair Result's best reaches FairCardService.dev through onDevInvoke's fifth parameter.
  - The order is 229a's REMAINING 1 exactly: inits after ContestService.init: FairCardService, FairRoundService, RegattaService, GuessService, DucklingService, then setPublisher(GardenService.publish); joins after SeasonService.onJoin: card, guess, ducks (398-399).
  - #64: Content.CollisionGroups FolkRigs and Characters exist (Content:3024-3026, exported at 3224); each group is registered only if missing (157-161); the only collidability change is FolkRigs x Characters false (162-166), so Default still collides with both (raycasts and taps as before), Characters with Characters and FolkRigs with FolkRigs; Main is the place's only CollisionGroup writer (census of every script); Edit's PhysicsService holds Default only, so the groups exist at runtime only. This is Roblox's documented character collision-filtering recipe.
  - Analytics.Custom has exactly the seven names, each its own string, 17 in all; the services use them by these strings: FairRoundService:90 and 302 (FairRoundStarted), FairCardService:215-217 and 834-840 (FairCleared, FairPennant, FairCardFull), GuessService:465, DucklingService:303 and 373; the header's SKU note matches FairCardService:178 (`SKU_PRIZE = "FairCard_"`).
- Conventions:
  - --!strict on line 1 of all eight, no CR, one trailing newline; Main's new code uses no wait, spawn or delay (its task.spawn calls are the existing ones), Instance.new then Name then Parent, named constants (DEV_FAIR, DEV_ROUNDS_OP, DEV_FAIR_MISSING, PEOPLE_PATH) and Content's group names; the 21:33 gate: Selene and StyLua clean on all 63 files.
  - 229c ISSUES #2 (Main's typing), verdict: no strict error in the type-level read. loadFair<T>'s pcall returns T, so each `local X = loadFair(...)` is T? (the module's own type, resolved from the require path); X is refined by `if X then` (also inside joinFair and leaveFair, upvalues never reassigned), by `if X == nil then return end` in devFair, and setPublisher's closure captures the refined `card`; setGroup's `instance:IsA("BasePart")` refines for CollisionGroup; `people` is refined by its nil return; every dev, init, onJoin, clear and setPublisher call matches its declared arity and types (above). Closed by the read; Script Analysis itself is under Not confirmed. 229c ISSUES #3: issue #2 above.
- Not confirmed:
  - Runtime, for the playtester and the GM's drills: Test 8 (both boots clean; Main's "so the fair runs without it" and "collisions stay as they were" lines are warn, not error, by design, so read them as failures); D26 (#64: walking into each of the six Hub rigs at start, after 60 s and after a costume swap never yields Climbing, and the keeper's and Fern's taps still work); D18-D25 on the wired fair, D25's close clearing the players' guess and duckling attributes (230b #4) in play.
  - Script Analysis (the MCP cannot read it; this machine has no Luau type checker).
  - The client: 3a's FairPlay and FairCard keeping everything hidden unless FairOpen; 3b's GuessStand (#1), which takes the lbs, true weight and band from row 35 alone (230b #1; Content.Attributes GuessLbs, GuessTrueLbs and GuessBand have no writer now, 229c ISSUES #6, 3a's Content).
  - 229c's other ISSUES: #1 (G10) environmental, agreed; #4 (#64 not behind LiveEnabled) is 185's design, agreed; #5 (console lines) come from 3a's harness, not this code; #7 is the prompt's.

WAITING ON AIDEN:
- None

FIX ORDER: #1 closes when step 3b lands Client.GuessStand's literal site; then the Game Master's mirror and mirror-gate must show 0 findings. #2 is one independent FairCardService hunk (now, or at the next server touch; check 39,498 B, djb2 2852232710, 1,117 lines). Nothing else is open in this lens: once the gate reads 0 and #2 is applied (or carried as LOW), the next look is the gate result and #2's bytes, not a re-read of Main.

VERDICT: NEEDS FIXES
