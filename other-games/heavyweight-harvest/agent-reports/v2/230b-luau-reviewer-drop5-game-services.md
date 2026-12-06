=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build (GM decisions 80-82), core games first (decision 81): the server lens, part 2 (the three game services); part 1 is report 230
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/230b-luau-reviewer-drop5-game-services.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A3, A4, A7, A8, A9, Scripts Detail, Data Flow, Config, World Layout, Monetization and Policy, Risk Areas, GM decisions 1-82); reports/v2/185 (wins where it differs); reports/v2/229a (the contract, rules 1-12); reports/v2/229b (this code)
Task: first review of NEW ServerScriptService.Services.RegattaService (853 lines), GuessService (655) and DucklingService (637) at mirror commit 879ec5c, against 229a's contract, the Game Master's two rulings and the hunt list
Scope: MEDIUM — 4 scripts read in full (2,630 lines: the three services and FairRoundService, their dispatcher), plus FairCardService's contract parts (326-395, 464-489, 641-931), FairRules' regatta, guess and ducks functions, PumpkinLook.apply/scaleFor, PlayerData.update/get/canWrite, Analytics.custom, RateLimiter.allow; 16 integration points checked; out of scope: Main, Analytics and PlayerData's header (step 2c), the client (step 3), FairCardService, FairRoundService, FairRules and the config hunks as such (part 1, report 230)
Completeness: every in-scope script read to its last line, counts matched. A read-only Edit chunk recomputed Studio: 61 scripts, djb2 sum 130,616,870,360 (= the mirror at 879ec5c); RegattaService 28,562 B djb2 220595932 853 lines, GuessService 22,970 B 2134078299 655, DucklingService 20,810 B 3712072850 637, FairRoundService 17,392 B 1259423027 485, FairCardService 39,205 B 2141187275 1,112, FairRules 29,287 B 2621417319 775. Every line cited below was also confirmed with script_read.
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 4 received (4 blocking); this lens judges 1, report 230 (part 1) the other 3, by the Game Master's split
- R1 ServerScriptService/Services/GuessService.luau:643 — FIX → issue #2 (a real orphan, not an alias: script_grep "Fair_Guess" finds only Balance:72, comments at Content:361 and :2883, and GuessService; no client file fires any Fair_* remote yet; the caller is step 3's Client.GuessStand)
- R1 ServerScriptService/Services/FairRoundService.luau:478, :479, :480 — judged in report 230 (part 1). Not of record here; from this lens I concur with the reading: the same build-order FIX (step 3's FairPlay literal sites), and the bindings at 478-480 use the `Remotes.<name>` form remote-audit pairs

ISSUES: 5 (CRITICAL 0, HIGH 2, MEDIUM 1, LOW 2)

#1 [HIGH]: the guess's lbs on the Player, beside the public "lbs off", gives every client the day's weight after the first reveal on a server (the 2c ruling is needed but not sufficient)
Location: ServerScriptService.Services.GuessService:321-333 (publishGuess), with the header 17-45 and the constants 84-89   (mirror: ServerScriptService/Services/GuessService.luau:325)
Expected: A7 "The true weight is never published before your reveal"; the task: it never reaches any client before that player's reveal; the Game Master's ruling on 229b #2 (GuessTrueLbs and GuessBand go, the guesser gets the weight from row 35 alone).   Actual: publishGuess writes GuessLbs (the guess, line 325) on the Player from the moment of the guess. At a reveal, FairCardService publishes that player's lbs off twice: the Player attribute Best_guess (announce, FairCardService:803; for a first guess it is the off itself) and the GameSign's TodayLabel "Today's best here: <DisplayName> · N lbs off" (noteTodayBest, FairCardService:477-489, called at 827). A Player's attributes and the sign replicate to every client, so after the first reveal on a server any client reads w = GuessLbs ± N. The mystery's size settles the sign: it pins w within about 6 % (VERIFIED CORRECT, the jitter), so a guess of 420 on a 400-lb pumpkin (N 20, candidates 400 and 440, size read 376..424) gives exactly 400, and with N within 2 % of w both candidates already score "Spot on!". Removing GuessTrueLbs and GuessBand alone leaves this path open; with GuessLbs gone too, the size is the only channel left, which the blueprint accepted.
Impact: from the first reveal on each server, an exploiter scores "Spot on!" every day there: the day's punch and the guess's 850 pennant coins once ever, the stake the blueprint accepted only for the bounded size read. D22's census ("the true weight never published before a reveal") passes while the weight can be derived.
Fix: luau-scripter — in the same 2c edit of GuessService as the ruling, replace the three blocks below, so the Player carries only GuessDay and GuessRevealAt (the lbs, the true weight and the band reach the guesser alone, in row 35). The Game Master then updates the Data Flow's Player row (GuessService: GuessDay, GuessRevealAt), the walkthrough's step 4 (GuessDay 20764 and GuessRevealAt > 0, no GuessLbs) and step 8 (row 35's a 400, b 400, c 4 in place of GuessTrueLbs and GuessBand). Step 3's GuessStand reads none of GuessLbs, GuessTrueLbs or GuessBand: its own guess is what it sent, and row 35 brings the rest. Content.Attributes' GuessLbs, GuessTrueLbs and GuessBand names and their comment (Content.luau:1767-1768, 1780, 1782-1783) then have no writer; 2a's next Content touch may drop or re-word them (no code reads them). From today's bytes the three blocks give GuessService 23,021 B, djb2 2406138650, 649 lines; with #4's hideStand as well, 23,273 B, djb2 625329643, 655 lines. Both variants: StyLua 2.5.2 --check clean and Selene 0.29.0 0/0/0 with the game's configs (scratch copies; NO_BAND goes because its one use goes, NO_LBS stays for dev).
Current code (lines 17-45):
```lua
-- The true weight never reaches a client before a reveal: no attribute, model property or remote
-- argument carries it. A guess stores it in the profile (fair.guess.trueLbs), so a restart or a
-- server hop judges the guess against the pumpkin it was made on. From a reveal on, the guesser's
-- GuessTrueLbs holds it, and a Player's attributes replicate to every client (report 229b,
-- ISSUES #2).
--
-- Fair_Guess(notch), failing silently in v1's order: RateLimiter "Fair_Guess"; a whole notch
-- 0..Guess.MaxNotch; PatchIndex > 0; PlayerData.canWrite; FairCardService.isOpen(); not
-- isPaused(); guessing open (the day's pumpkin stands and the reveal a guess would wait for falls
-- before the next 00:00 UTC of the season clock); no guess today and none waiting for its reveal;
-- the HumanoidRootPart within the Content.FairGames guess row's reachStuds of the GuessAnchor.
-- Then ONE PlayerData.update: fair.guess = { day, lbs = FairRules.notchToLbs(notch), trueLbs,
-- revealAt }, where revealAt = FairRules.revealAt(os.time(), ContestEndsAt, the round's length
-- from ContestService's published ContestStartsAt and ContestEndsAt), on os.time()'s clock like
-- ContestService's rounds. Then GuessDay, GuessLbs and GuessRevealAt, and analytics GuessMade.
--
-- The reveal. Every Fair.PassSeconds, and at a join (onJoin), a present player's guess whose
-- revealAt has passed is revealed: FairCardService.recordResult(player, "guess", { tier = the
-- band (FairRules.bandFor, 0..4), best = the lbs off, extra = revealAt 0 }), one update, then
-- Ui_Notify GuessReveal (a guess lbs, b true lbs, c band, d 1 when the reveal punched today's
-- card: the Outcome's punched) and the player's GuessTrueLbs and GuessBand. A reveal that was not
-- recorded (the Outcome's recorded false) is tried again on the next pass. A guess revealed on a later day than its own (its
-- guesser was away at its reveal) pays its pennants and best with no punch: FairCardService's
-- step 2 reads fair.guess.day, which the extra leaves as it is.
--
-- Attributes (this module is their one writer, each written on change, none while the fair is
-- closed): ReplicatedStorage GuessCrop (a Crops id), GuessOpen and GuessDayShown (the day of the
-- pumpkin on show); each player's GuessDay, GuessLbs, GuessRevealAt, and GuessTrueLbs and
-- GuessBand (0 until that guess is revealed).
```
Replacement code (lines 17-45, paste as-is):
```lua
-- The true weight never reaches a client before its guesser's reveal: no attribute, model
-- property or remote argument carries it, and neither does the guess's lbs, which beside the
-- public lbs off (FairCardService's Best_guess and the sign's TodayLabel) would give it back. A
-- guess stores it in the profile (fair.guess.trueLbs), so a restart or a server hop judges the
-- guess against the pumpkin it was made on; the guesser alone gets it, in Ui_Notify GuessReveal.
--
-- Fair_Guess(notch), failing silently in v1's order: RateLimiter "Fair_Guess"; a whole notch
-- 0..Guess.MaxNotch; PatchIndex > 0; PlayerData.canWrite; FairCardService.isOpen(); not
-- isPaused(); guessing open (the day's pumpkin stands and the reveal a guess would wait for falls
-- before the next 00:00 UTC of the season clock); no guess today and none waiting for its reveal;
-- the HumanoidRootPart within the Content.FairGames guess row's reachStuds of the GuessAnchor.
-- Then ONE PlayerData.update: fair.guess = { day, lbs = FairRules.notchToLbs(notch), trueLbs,
-- revealAt }, where revealAt = FairRules.revealAt(os.time(), ContestEndsAt, the round's length
-- from ContestService's published ContestStartsAt and ContestEndsAt), on os.time()'s clock like
-- ContestService's rounds. Then GuessDay and GuessRevealAt, and analytics GuessMade.
--
-- The reveal. Every Fair.PassSeconds, and at a join (onJoin), a present player's guess whose
-- revealAt has passed is revealed: FairCardService.recordResult(player, "guess", { tier = the
-- band (FairRules.bandFor, 0..4), best = the lbs off, extra = revealAt 0 }), one update, then
-- GuessRevealAt 0 and Ui_Notify GuessReveal to the guesser alone (a guess lbs, b true lbs, c
-- band, d 1 when the reveal punched today's card: the Outcome's punched). A reveal that was not
-- recorded (the Outcome's recorded false) is tried again on the next pass. A guess revealed on a
-- later day than its own (its guesser was away at its reveal) pays its pennants and best with no
-- punch: FairCardService's step 2 reads fair.guess.day, which the extra leaves as it is.
--
-- Attributes (this module is their one writer, each written on change, none while the fair is
-- closed): ReplicatedStorage GuessCrop (a Crops id), GuessOpen and GuessDayShown (the day of the
-- pumpkin on show); each player's GuessDay and GuessRevealAt only. GuessLbs, GuessTrueLbs and
-- GuessBand are never written, because a Player's attributes replicate to every client.
```
Current code (lines 84-89):
```lua
local NO_DAY = 0
local NO_REVEAL = 0
local NO_BAND = 0
local NO_LBS = 0
local NOT_PUNCHED = 0
local PUNCHED = 1
```
Replacement code (paste as-is):
```lua
local NO_DAY = 0
local NO_REVEAL = 0
local NO_LBS = 0
local NOT_PUNCHED = 0
local PUNCHED = 1
```
Current code (lines 321-333):
```lua
-- A player's guess attributes; the true weight and the band only once that guess is revealed.
local function publishGuess(player: Player, guess: FairGuess)
	local revealed = guess.day ~= NO_DAY and guess.revealAt == NO_REVEAL
	setAttr(player, Attr.GuessDay, guess.day)
	setAttr(player, Attr.GuessLbs, guess.lbs)
	setAttr(player, Attr.GuessRevealAt, guess.revealAt)
	setAttr(player, Attr.GuessTrueLbs, if revealed then guess.trueLbs else NO_LBS)
	setAttr(
		player,
		Attr.GuessBand,
		if revealed then FairRules.bandFor(guess.lbs, guess.trueLbs) else NO_BAND
	)
end
```
Replacement code (complete function, paste as-is; its three callers stay as they are):
```lua
-- A player's guess attributes: its day and the reveal it waits for, nothing more. A Player's
-- attributes replicate to every client, so the guess's lbs, the true weight and the band go to the
-- guesser alone, in Ui_Notify GuessReveal (row 35): the lbs beside the public lbs off (Best_guess,
-- the sign's TodayLabel) would give the day's weight back to everyone.
local function publishGuess(player: Player, guess: FairGuess)
	setAttr(player, Attr.GuessDay, guess.day)
	setAttr(player, Attr.GuessRevealAt, guess.revealAt)
end
```

#2 [HIGH]: Fair_Guess is handled on the server but no client fires it in this build (Foreman R1, blocking)
Location: ServerScriptService.Services.GuessService:641-643   (mirror: ServerScriptService/Services/GuessService.luau:643)
Expected: every client-to-server remote has its literal client FireServer site in the same build (Data Flow: "Literal FireServer sites: 15 ... GuessStand 1").   Actual: no client file fires Fair_Guess; every client fire in the place is a literal `Remotes.<Name>:FireServer(...)` (Satchel, Stall, ActionBubble, Season) and none is a Fair_* remote. Client.GuessStand is step 3's. The binding is in the form the gate audits: remote-audit takes the leaf of the expression before `.OnServerEvent` (`Remotes.Fair_Guess` → Fair_Guess) and of the one before `:FireServer(` (remote-audit.mjs RE_SERVER_EVENT, RE_CLIENT_FIRE, leaf()), so a literal client site pairs with it.
Impact: none for players (nothing requires GuessService, the RemoteEvent is created in 2c, and the handler refuses everything while the fair is closed). mirror-gate fails (high) until the caller lands, so nothing stages before step 3.
Fix: luau-scripter (step 3) — Client.GuessStand fires the literal site below; do not reach the remote through an alias (`local remote = Remotes:WaitForChild("Fair_Guess"); remote:FireServer(notch)` hides it from the leaf match and R1 stays), and do not delete the handler (the Data Flow defines Fair_Guess).
Current code:
```lua
	if guessRemote and guessRemote:IsA("RemoteEvent") then
		local Remotes = { Fair_Guess = guessRemote } -- by name, so remote-audit pairs it with its caller
		Remotes.Fair_Guess.OnServerEvent:Connect(onGuess)
```
Replacement code: none on the server (keep 641-643 as they are). The client line for Client.GuessStand, step 3 (notch a whole 0..Balance.Guess.MaxNotch, the steelyard's notch):
```lua
	Remotes.Fair_Guess:FireServer(notch)
```

#3 [MEDIUM]: a stroke that arrives after GO but before the next 10-Hz tick is thrown away
Location: ServerScriptService.Services.RegattaService:661-681 (input; the refusal is line 667)   (mirror: ServerScriptService/Services/RegattaService.luau:667)
Expected: A4 "The first stroke after GO is a good stroke", judged by its arrival on the race clock from RaceStartsAt (GO); D19 "a fixed 47-tap script at Δ 0.80 finishes in 37.7 s ± 0.1".   Actual: the race turns from Gathering to Racing only inside the tick (stepGathering → startRacing, every Fair.TickSeconds 0.1 s plus up to a frame). Until then input refuses at line 667 (`race.state ~= STATE.Racing`) a stroke whose server stamp is already at or after GO, without setting lastStrokeAt, so for up to about 0.12 s after GO a stroke is lost.
Impact: the player loses that stroke's 1.28 studs, about 0.8 s on the beat: with good strokes every 0.85 s a 39.5-s finish (★★★, under 40 s) becomes 40.3 s (★★). The client's ring and boat restarted at its tap, so its prediction runs a stroke ahead and snaps back at the next 5-Hz Progress. The taps that land in the window are the ones timed to GO: anticipating players, and drill scripts in Studio, where latency is near 0. D19's fixed 47-tap script then keeps 46 strokes, 58.88 studs (FairRules' formulas), and never finishes: a DNF at 150 s instead of 37.7 s. 229b's checks started their strokes 0.5 s after GO, which hides it.
Fix: luau-scripter — replace input with the function below: once GO has passed, the first stroke turns the race (startRacing is idempotent for an untouched gathering: every lane is still empty), then it is judged as usual. canStart already refuses joins from GO on, so nothing else changes. From today's bytes: RegattaService 28,787 B, djb2 2461115415, 860 lines (StyLua --check clean, Selene 0/0/0).
Current code:
```lua
local function input(player: Player, kind: string, value: number, t: number)
	if kind ~= STROKE_KIND or value ~= STROKE_VALUE or not FairCardService.isOpen() then
		return
	end
	local race = _race
	local lane = if race then race.byPlayer[player] else nil
	if race == nil or lane == nil or race.state ~= STATE.Racing or lane.done then
		return
	end
	local at = t - race.startsAt
	if not (at >= 0 and at <= Regatta.RaceMaxSeconds) then
		return -- before GO, after the race's end, or not a time
	end
	local last = lane.lastStrokeAt
	local quality, strokeKind = FairRules.strokeQuality(if last then at - last else nil)
	lane.lastStrokeAt = at
	lane.kinds[strokeKind] = (lane.kinds[strokeKind] or 0) + 1
	if quality > 0 then
		table.insert(lane.strokes, { at = at, quality = quality })
	end
end
```
Replacement code (complete function, paste as-is):
```lua
local function input(player: Player, kind: string, value: number, t: number)
	if kind ~= STROKE_KIND or value ~= STROKE_VALUE or not FairCardService.isOpen() then
		return
	end
	local race = _race
	local lane = if race then race.byPlayer[player] else nil
	if race == nil or lane == nil or lane.done then
		return
	end
	if race.state == STATE.Gathering and race.startsAt ~= NO_TIME and t >= race.startsAt then
		-- GO has passed and the next tick has not turned the race yet: a stroke at GO counts.
		startRacing(race)
	end
	if race.state ~= STATE.Racing then
		return
	end
	local at = t - race.startsAt
	if not (at >= 0 and at <= Regatta.RaceMaxSeconds) then
		return -- before GO, after the race's end, or not a time
	end
	local last = lane.lastStrokeAt
	local quality, strokeKind = FairRules.strokeQuality(if last then at - last else nil)
	lane.lastStrokeAt = at
	lane.kinds[strokeKind] = (lane.kinds[strokeKind] or 0) + 1
	if quality > 0 then
		table.insert(lane.strokes, { at = at, quality = quality })
	end
end
```

#4 [LOW]: a Studio close (DevSimulateLive) leaves the players' guess and duckling attributes in place
Location: ServerScriptService.Services.GuessService:307-317 (hideStand); ServerScriptService.Services.DucklingService:214-224 (hideDay)   (mirror: GuessService.luau:308, DucklingService.luau:215)
Expected: both headers, "none while the fair is closed" (GuessService:42-43, DucklingService:30-32), and 229b's note to step 3: "Every fair attribute here is absent while closed: read absent as closed".   Actual: closing removes the ReplicatedStorage attributes only; each player's GuessDay and GuessRevealAt (after #1) and DucksFound, DucksHome and DuckFullDays stay. GuessService also keeps its cached _states, so clearing the attributes alone would stop stateOf from publishing them again on reopening; the block below drops both.
Impact: none on a live server (it never flips, and a closed one never writes these); in Studio (D25) the duck tile or the guess line could show while the fair reads closed.
Fix: luau-scripter — at the next touch, after #1, replace the two functions below. DucklingService from today's bytes: 21,055 B, djb2 399090264, 643 lines (StyLua --check clean, Selene 0/0/0).
Current code (GuessService):
```lua
-- The closed fair: no pumpkin and none of the stand's attributes.
local function hideStand()
	removeMystery()
	if not _shown then
		return
	end
	_shown = false
	setAttr(ReplicatedStorage, Attr.GuessCrop, nil)
	setAttr(ReplicatedStorage, Attr.GuessDayShown, nil)
	setAttr(ReplicatedStorage, Attr.GuessOpen, nil)
end
```
Replacement code (GuessService, complete function, paste as-is):
```lua
-- The closed fair: no pumpkin and none of the stand's or the players' guess attributes. The
-- players' states go too, so a reopening reads each profile afresh and publishes it again.
local function hideStand()
	removeMystery()
	if not _shown then
		return
	end
	_shown = false
	setAttr(ReplicatedStorage, Attr.GuessCrop, nil)
	setAttr(ReplicatedStorage, Attr.GuessDayShown, nil)
	setAttr(ReplicatedStorage, Attr.GuessOpen, nil)
	for player in _states do
		setAttr(player, Attr.GuessDay, nil)
		setAttr(player, Attr.GuessRevealAt, nil)
	end
	table.clear(_states)
end
```
Current code (DucklingService):
```lua
-- The closed fair: none of the duckling attributes.
local function hideDay()
	if not _shown then
		return
	end
	_shown = false
	setAttr(ReplicatedStorage, Attr.DuckDay, nil)
	for duckling = 1, Ducks.Count do
		setAttr(ReplicatedStorage, Attr.DuckSpotPrefix .. duckling, nil)
	end
end
```
Replacement code (DucklingService, complete function, paste as-is; the next open pass publishes them again from the states it keeps):
```lua
-- The closed fair: none of the duckling attributes, the players' included (a reopening's pass
-- publishes them again from the states it keeps).
local function hideDay()
	if not _shown then
		return
	end
	_shown = false
	setAttr(ReplicatedStorage, Attr.DuckDay, nil)
	for duckling = 1, Ducks.Count do
		setAttr(ReplicatedStorage, Attr.DuckSpotPrefix .. duckling, nil)
	end
	for player in _states do
		setAttr(player, Attr.DucksFound, nil)
		setAttr(player, Attr.DucksHome, nil)
		setAttr(player, Attr.DuckFullDays, nil)
	end
end
```

#5 [LOW]: the type-level read: four keys the modules read are not in their tables yet
Location: GuessService:215 and :591 (Balance.Guess.SizeJitterShare), GuessService:465 (Analytics.Custom.GuessMade), DucklingService:297 (Analytics.Custom.DuckFound) and :367 (Analytics.Custom.DucksAllHome)
Expected: Script Analysis clean under --!strict.   Actual: Balance's type (`typeof(Balance)`, deep-frozen) and Analytics' frozen Custom literal are sealed, so the four reads are "Key not found" errors in analysis. At runtime they read nil and are safe: configProblems keeps the stand shut without the jitter row (one warning), and Analytics.custom drops a nil name (isCustomName, inside task.spawn and pcall). No other strict error in the three modules on a line-by-line read: casts only from unknown after a typeof or type refinement, every optional refined before use, the handler table matches FairRoundService.Handlers, and both extras match Result.extra.
Impact: the Guess stand stays shut until the Balance row lands; no other effect.
Fix: Game Master — add `SizeJitterShare = 0.02,` to Balance.Guess (the ruling); luau-scripter (2c) — add `GuessMade = "GuessMade",`, `DuckFound = "DuckFound",` and `DucksAllHome = "DucksAllHome",` to Analytics.Custom (with 2a's four names).

KID SAFETY:
- Paid grants: no purchase path in these modules; the place's only grant site is MonetizationService.processReceipt (untouched); the fair's coins and seeds are gameplay pay through FairCardService.recordResult, never sold.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385 (script_grep `ProcessReceipt%s*=[^=]`); PurchaseFinished appears only in MonetizationService's server-side PromptGamePassPurchaseFinished (lines 188, 386), never in a client file.
- PolicyService: not applicable, no paid random items and no trading. Guess the Weight has no stake: the weight is drawn once per server per day before guessing opens, uniform over 150..1,500 lbs in 10-lb steps (Random NextInteger), the same for every guesser on the server, and every guess inside a band is paid in words, never odds.
- Free text between players: none; the only TextBox in the DataModel is a Studio plugin's (RobloxPluginGuiService.MaterialPicker), and no TextBox belongs to the game.
- Client-supplied amount/reward/position/outcome: none. Fair_Guess takes a notch index (the answer to a skill question; lbs = notch × StepLbs on the server); the band, lbs off, punch and pennants come from the server's stored true weight; the regatta takes intent ("Stroke", 0) with the server's arrival stamp; the ducklings take no input at all.

VERIFIED CORRECT:
- Security:
  - Fair_Guess (onGuess, GuessService:417-466) runs in the task's order and fails silently: RateLimiter "Fair_Guess" (RemoteCooldowns.Fair_Guess 1 s) first; wholeInRange(notch, 0, MaxNotch 200) refuses non-numbers, NaN, ±inf (inf % 1 is NaN) and fractions; PatchIndex ≥ 1; canWrite; isOpen (_ready and FairCardService.isOpen); not isPaused; the window (today's pumpkin stands, a published round, the reveal before the next 00:00 of the season clock); no guess today and none waiting; reach 16 studs from the GuessAnchor; then ONE PlayerData.update that re-checks the day and the waiting reveal inside it (applied flag).
  - The regatta has no remote of its own. FairRoundService runs RateLimiter, typeof/whole/range, PatchIndex, canWrite, isOpen, paused, one round per player and reach (the nearest GameStart within 30) before canStart; canStart takes option 0 only, open, not paused, Idle or a Gathering before GO, not already in, under Lanes 6 (the 7th is "full"); begin re-checks it and ends a lane-less round with task.defer(endRound).
  - The judge is the server's: t is FairRoundService's workspace:GetServerTimeNow() at arrival; input takes kind "Stroke" and value 0 only, re-checks isOpen, Racing, its lane and at in 0..RaceMaxSeconds; strokeQuality judges the gap from the last stroke taken, and a splash sets lastStrokeAt too, so tapping under 0.45 s never makes headway (229b's 1.3 studs in 150 s is the first stroke alone). Kept strokes are bounded (each ≥ 0.768 studs on a 60-stud course). No client time, progress, finish or place enters.
  - Places: placeOf counts every lane with an exact earlier finish (players' finishAt from finishTime's bisection, racers' paceSeconds), after every finish of the tick is known; DNFs (abandon, out of time at 150 s, a leaver) carry no finishAt. A DNF is { tier 0 } with no best or place, and FairRules.cleared needs a "lower" mark above 0, so it punches nothing and wins no pennant.
  - The ducklings bind no remote: finds and homecomings come from the server's view of the HumanoidRootPart (the teleport risk the blueprint accepted).
  - Every path refuses unless FairCardService.isOpen(): RegattaService canStart, input and step (callOff and unpublish); GuessService onGuess, pass (hideStand), revealDue, onJoin and dev's set; DucklingService pass (hideDay), onJoin and dev's set; recordResult itself refuses while closed.
- Data:
  - No DataStore call in the three modules. Every write is PlayerData.update (synchronous: a deep copy, the mutator in pcall, reconcile, commit; PlayerData:1067-1094) or one FairCardService.recordResult.
  - The writes: Fair_Guess one update; a reveal one recordResult whose extra zeroes revealAt only for the same day and revealAt; a find one update (a new day's first find zeroes both masks and keeps fullDays); a partial homecoming one update of home; the full homecoming one recordResult whose extra sets home and fullDays + 1 under the same guards, then Outcome.recorded and a reload; the regatta one recordResult per player per race (a finish, the 150-s DNF or an abandon).
  - Rule 8's values hold: finishDs is whole (toDeciseconds floors), lbs off is whole (both sides are 10-lb steps), and the ducks' tier and best are fullDays + 1.
  - No schema change: only the v4 fields fair.guess and fair.ducks are written.
- Memory and lifecycle:
  - GuessService _states is pruned each pass for departed players and in clear; DucklingService _states, _homeAt and _paraded are pruned each pass (departed, or older than ParadeWindowSeconds) and in clear; RegattaService holds players only in the current race's byPlayer and lanes, freed at Idle (Done + DoneSeconds) or callOff.
  - One Heartbeat connection per service behind _initialized; every step and pass runs in pcall with a re-entry guard and never yields.
  - Runtime.Guess.Mystery is one model, destroyed at the day change and on close, and rebuilt from the same draw (the same scale) if it goes missing; the Guess folder is made only when Main has not made it.
  - The race's transitions: Gathering → Racing → Done → Idle; a gathering that empties goes Idle; closing calls a race off (endRound for every running player, no result), unpublishes the Mill Pond, and FairRoundService's FairOpen watcher abandons any round left.
  - The backup release (rule 11, 229b #4): at Done's end and at callOff, a rider within 5 studs of its lane's course line (half the 10-stud spacing of Lane1Start..Lane6Start; x 97..167) and more than Fair.ExitPivotBeyondStuds 20 from its Lane<k>Exit is pivoted onto the exit, HipHeight plus half the root above it, facing the land; nobody on the dock or ashore is moved. The scripter's reading is the right one: by distance alone a finisher held on the result card would be pivoted mid-card, and a player who walked off would be pulled back.
- Cross-system:
  - 229a's rules 1-12: register once (Round, kinds { "Stroke" }), Guess and Ducks never register (1); no handler yields (2); canStart option 0 (3); begin re-checks canStart (4); strokes only while Racing (5); abandon gives { tier 0 } on every path (6; 229b #6's row 34 after a gathering leave is the client's to word); endRound after every result (7); tiers, bests and place as specified (8); the guess's tier is the band always and row 35's d is Outcome.punched (9); RegattaService fires no Ui_Notify, there is no FireClient in the file (10); the pivot is RegattaService's (11); none of FairRound, FairRoundId, FairOpen, FairDay, FairFeatured, FairPrize, FairPaused, Card*, Pennant_* or Best_* is written (12).
  - Every Content key read exists: 29 Attributes names (LanePrefix, UserId, Racer, Progress, FinishDs, RaceState, RaceId, GatherEndsAt, RaceStartsAt, GameId, PatchIndex, ContestStartsAt, ContestEndsAt, the Guess* and Duck* names, SpotIndex, Area), Tags GameStart, DuckSpot and DuckHome, MessageIndex GuessReveal 35, DuckFound 36 and DucksHome 37, FairRacers in Content order (mabel 39, theo 43.5, rosie 46, fern 49, bert 53), the guess row's reachStuds 16, CropById and DuckAreaById. Every Balance key read exists except Guess.SizeJitterShare (#5).
  - The world in Edit: MillPond Lane1..6Start (102, 0.5, 77..127) and Lane1..6Exit (93, 1.5, 77..127); GameStart "regatta" at Dock.Planks.StartPromptAnchor (93, 2.5, 72) and "guess" at GuessStand.StandCart.CartNorthWest.GuessAnchor (110.5, 1, -84); PumpkinMark (118, 1.5, -84); 16 DuckSpot marks under Workspace.Map, every one with a whole SpotIndex and a known Area; DuckHome at DuckPond.NestBox.Box.HomeMark. Templates.Pumpkin keeps only Body, Ribs, Face, Stem and Leaf once WeightTag and Rosette go, with no attribute but VoxelFormat: the WeightTag's sample "168 lbs" and the rosette's weight-tier colour leave with them, and PumpkinLook.apply paints by crop only.
  - ContestService publishes ContestStartsAt and ContestEndsAt on os.time() (ContestService:202-203), the clock revealAt and the reveal use; guessWindow converts to the season clock with FairCardService.now() - os.time().
- The Game Master's rulings:
  - Guess.SizeJitterShare 0.02 is needed and sufficient for the accepted risk. Needed: without it Body.Size.X / 7 (TemplateDiameterStuds 7, D = cbrt(lbs), unclamped over 150..1,500 lbs at 5.31..11.45 studs) returns the weight exactly. Sufficient: the size then reads w(1 + u)³ with |u| ≤ 0.02, -5.9..+6.1 %, so an exploiter is always within "Close" (★) and the punch, "Very close" (★★) on about 5 days in 6 and "Spot on!" (★★★) on about 1 in 3 (2 in 3 at 0.01). There is one draw per server per day, a rebuild reuses its scale, and no eye sees ±2 % of a diameter.
  - Removing GuessTrueLbs and GuessBand is needed (they carry the weight from the first reveal on) but not sufficient alone: #1.
  - No timing channel: the draw, the model, GuessOpen, the reveal time and the handler's work never depend on the weight.
- Conventions: --!strict on line 1 of all three; task.defer only, no wait, spawn or delay; Instance.new, Name, then Parent (childFolder); every tunable read from Balance or Content; named constants for the sentinels; descriptive names; one module per game; today's bytes pass StyLua 2.5.2 --check and Selene 0.29.0 (0/0/0) with the game's configs.
- Not confirmed:
  - runtime behaviour: D19, D22 and D23 in play after 2c;
  - Script Analysis itself (the MCP cannot read it; my read finds only #5's keys);
  - the server's PivotTo against a character the client still pins (D19's release step; Client.FairPlay must stop pinning when RaceState leaves Done);
  - for the architect (FairRules and Balance, part 1's scope, not a RegattaService defect): a steady rushed rhythm at 0.45-0.50 s finishes in 35.2-39.0 s by FairRules' formulas, under the ★★★ 40-s mark and faster than good strokes on the 0.80 beat (37.2 s from GO); only tapping under 0.45 s gains nothing. If rhythm should beat speed, RushedShare is the row, and D19's "judge's four kinds at their edges" will show it.

WAITING ON AIDEN:
- None

FIX ORDER: #1 (in the same 2c edit of GuessService as the 229b #2 ruling), then #4 (its hideStand block assumes #1's publishGuess; hideDay is independent), #3 (RegattaService.input, independent), #5 (the Balance row and 2c's Analytics names); #2 closes when step 3 lands Client.GuessStand's literal site. Then the mirror, mirror-gate and this lens again.

VERDICT: NEEDS FIXES
