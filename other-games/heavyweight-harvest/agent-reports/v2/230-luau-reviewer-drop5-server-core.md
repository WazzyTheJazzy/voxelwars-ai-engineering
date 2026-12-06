=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build (GM decisions 80-82), core games first (decision 81); the server lens, part 1: the shared layer and the server core
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/230-luau-reviewer-drop5-server-core.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A1-A9, Service Architecture, Scripts Detail, Data Flow, Config, Player Data, Monetization and Policy, Existing system interactions, Scope cut, GM decisions 1-82) + reports/v2/185-roblox-architect-drop5-rebase.md (wins where it differs, decision 9) + reports/v2/226 and 229a (INTERFACE CONTRACT, rules 1-12, ISSUES)
Task: first review of the new FairCardService, FairRoundService and FairRules, and of the Drop 5 hunks in Config.Balance, Config.Content, FolkRules, FairShowcase, LoadingScreen and Portraits (git diff 32387af~1 6331d43), at mirror 6331d43 = Studio
Scope: MEDIUM — 3 scripts read in full (2,372 lines: FairCardService 1,112, FairRoundService 485, FairRules 775) plus every Drop 5 hunk of 6 modules (git diff --stat: Balance 146 lines, Content 662, FolkRules 68, FairShowcase 56, LoadingScreen 1, Portraits 23); 16 integration points checked (PlayerData update/get/canWrite/reconcile/release, Main's join and leave, RateLimiter, Analytics custom/coins, SeasonService.now, GardenService.publish, SeasonCalendar/DayMath, ClientState's RemoteSet and remoteEvent, LoadingScreen loadConfig, FolkTalk's lineContext call, the Studio world's GameStart/GameSign marks, SignGui templates and signpost, Content's message indexes and the shared configProblems, the ProcessReceipt/PurchaseFinished/TextBox census); out of scope: RegattaService, GuessService and DucklingService (step 2b, part 2), Main, Analytics and PlayerData's header (step 2c), every client module (step 3)
Completeness: every in-scope script read to its last line, counts matched (Studio census 58 scripts, djb2 sum 124,550,123,279; each in-scope Source's bytes and djb2 equal its mirror file, so the mirror line numbers below are Studio's; the issue lines were re-read with script_read)
Play session: none (get_studio_state: Edit only); Edit reads only, nothing written to Studio

FOREMAN FINDINGS: 3 received (3 blocking)
- R1 ServerScriptService/Services/FairRoundService.luau:478 — FIX → issue #1 (Fair_Start: real; its caller is step 3's FairPlay, not this code)
- R1 ServerScriptService/Services/FairRoundService.luau:479 — FIX → issue #1 (Fair_Input: the same)
- R1 ServerScriptService/Services/FairRoundService.luau:480 — FIX → issue #1 (Fair_Leave: the same)

ISSUES: 4 (CRITICAL 0, HIGH 1, MEDIUM 1, LOW 2)

#1 [HIGH]: Fair_Start, Fair_Input and Fair_Leave have no client FireServer site yet (R1 x3)
Location: ServerScriptService.Services.FairRoundService:478-480   (mirror: ServerScriptService/Services/FairRoundService.luau:478, 479, 480); the fix lands in StarterPlayer.StarterPlayerScripts.Client.ClientState:140-151 and 298-309 and in the new Client.FairPlay
Expected: every C→S remote has its literal client call site in the same build (Data Flow: "Literal FireServer sites: 15, one per C→S remote (FairPlay 3, ...)")   Actual: init binds the three handlers (`Remotes.Fair_Start.OnServerEvent:Connect(onStart)` and the next two lines); no client or shared file fires them. Today they are unreachable: ReplicatedStorage.Remotes holds only the 10 shipped RemoteEvents (read in Studio), and nothing requires FairRoundService until Main's step 2c.
Impact: nothing for players now. mirror-gate FAILS (high) on every mirror until step 3, so this lens cannot PASS before FairPlay ships. Between Main 2c (the remotes exist) and step 3 the handlers are an exploiter-only surface; every argument is checked and nothing can be granted through them, so the exposure is nil, but the gate is right that no legitimate caller exists. The expected reading holds: real, fixed by step 3, not by this code.
Fix: luau-scripter (step 3) — add the four Fair_* rows to ClientState's RemoteSet and Remotes and write FairPlay's three FireServer sites by each remote's own name (R1 reads the leaf name at the call site, so an alias such as `local ev = Remotes.Fair_Start` hides the caller), with exactly these payloads; ship ClientState's rows only with or after Main's REQUIRED_REMOTES rows, because ClientState's remoteEvent waits with no timeout (ClientState:286-288). GuessStand's literal `Remotes.Fair_Guess:FireServer(notch)` closes the fourth R1 that GuessService (2b) will add.
Current code (ClientState:140-151, then ClientState:298-309; FairPlay does not exist yet):
```lua
export type RemoteSet = {
	Garden_Plant: RemoteEvent,
	Garden_Water: RemoteEvent,
	Garden_Harvest: RemoteEvent,
	Garden_Boost: RemoteEvent,
	Shop_BuySeed: RemoteEvent,
	Shop_BuySlot: RemoteEvent,
	Gift_Claim: RemoteEvent,
	Ui_Notify: RemoteEvent,
	Season_Tend: RemoteEvent, -- Drop 4: no payload (intent: tend my Prize Pumpkin)
	Season_Face: RemoteEvent, -- Drop 4 (S1): a Content.LanternFaces index, 1..6
}
```
```lua
ClientState.Remotes = {
	Garden_Plant = remoteEvent("Garden_Plant"),
	Garden_Water = remoteEvent("Garden_Water"),
	Garden_Harvest = remoteEvent("Garden_Harvest"),
	Garden_Boost = remoteEvent("Garden_Boost"),
	Shop_BuySeed = remoteEvent("Shop_BuySeed"),
	Shop_BuySlot = remoteEvent("Shop_BuySlot"),
	Gift_Claim = remoteEvent("Gift_Claim"),
	Ui_Notify = remoteEvent("Ui_Notify"),
	Season_Tend = remoteEvent("Season_Tend"),
	Season_Face = remoteEvent("Season_Face"),
} :: RemoteSet
```
Replacement code (complete blocks, paste as-is; the third goes into Client.FairPlay, which requires ClientState and Content):
```lua
export type RemoteSet = {
	Garden_Plant: RemoteEvent,
	Garden_Water: RemoteEvent,
	Garden_Harvest: RemoteEvent,
	Garden_Boost: RemoteEvent,
	Shop_BuySeed: RemoteEvent,
	Shop_BuySlot: RemoteEvent,
	Gift_Claim: RemoteEvent,
	Ui_Notify: RemoteEvent,
	Season_Tend: RemoteEvent, -- Drop 4: no payload (intent: tend my Prize Pumpkin)
	Season_Face: RemoteEvent, -- Drop 4 (S1): a Content.LanternFaces index, 1..6
	Fair_Start: RemoteEvent, -- Drop 5: a Content.FairGames index, an option index (regatta 0)
	Fair_Input: RemoteEvent, -- Drop 5: a Content.FairInputs index, a whole value (a stroke: 0)
	Fair_Leave: RemoteEvent, -- Drop 5: no payload (intent: leave my round)
	Fair_Guess: RemoteEvent, -- Drop 5: a steelyard notch, 0..Balance.Guess.MaxNotch
}
```
```lua
ClientState.Remotes = {
	Garden_Plant = remoteEvent("Garden_Plant"),
	Garden_Water = remoteEvent("Garden_Water"),
	Garden_Harvest = remoteEvent("Garden_Harvest"),
	Garden_Boost = remoteEvent("Garden_Boost"),
	Shop_BuySeed = remoteEvent("Shop_BuySeed"),
	Shop_BuySlot = remoteEvent("Shop_BuySlot"),
	Gift_Claim = remoteEvent("Gift_Claim"),
	Ui_Notify = remoteEvent("Ui_Notify"),
	Season_Tend = remoteEvent("Season_Tend"),
	Season_Face = remoteEvent("Season_Face"),
	Fair_Start = remoteEvent("Fair_Start"),
	Fair_Input = remoteEvent("Fair_Input"),
	Fair_Leave = remoteEvent("Fair_Leave"),
	Fair_Guess = remoteEvent("Fair_Guess"),
} :: RemoteSet
```
```lua
-- The round's three remotes, each fired by its own name (R1 reads the remote's name at the call
-- site, so never through an alias). Intent and indexes only: the server stamps the time and
-- decides the start, the race, the mark and the result.
local Remotes = ClientState.Remotes
local STROKE_KIND = Content.FairInputIndex.Stroke -- Fair_Input's kind on the wire (1)
local STROKE_VALUE = 0 -- a stroke carries no value (Content.FairInputs maxValue 0)

-- GameButton on a Round game's offer: its FairGames index and an option (0 for the regatta).
local function startRound(gameId: string, option: number)
	local gameIndex = Content.FairGameIndex[gameId]
	if gameIndex == nil then
		return
	end
	Remotes.Fair_Start:FireServer(gameIndex, option)
end

-- The big button, Space or ButtonA during a round: one paddle stroke.
local function sendStroke()
	Remotes.Fair_Input:FireServer(STROKE_KIND, STROKE_VALUE)
end

-- Leave (×), Backspace or ButtonB: leave my round, no result.
local function leaveRound()
	Remotes.Fair_Leave:FireServer()
end
```

#2 [MEDIUM]: Fair_Leave refuses while the fair is closed; rebase 185 says leaving is always allowed (229a ISSUES #2)
Location: ServerScriptService.Services.FairRoundService:332-344, header 11-13 and 26-27   (mirror: ServerScriptService/Services/FairRoundService.luau:337)
Expected: rebase 185 Data Flow, row Fair_Leave: "unchanged (leaving is always allowed)"; 185 "Unchanged, confirmed": "Only Fair_Start, Fair_Input, Fair_Guess and Fair_Cheer gain the isOpen() check"; the playtester manifest's Test 2: "isOpen() in every Fair_* handler except Fair_Leave". 185 wins where it differs (GM decision 9); the task line "isOpen() as the first state check in each handler" summarised it without the exception.   Actual: onLeave returns early when `not FairCardService.isOpen()`.
Impact: on a live server none: isOpen() is constant for a server's life, so a closed live server never has a round to leave. In Studio (D25) a Leave sent between the DevSimulateLive flip and the next 1-s pass is dropped silently; the round still ends at that pass through abandonAll, so the player gets up to a second of a dead × button. The real costs are contract drift (Test 2 fails as written) and losing the round's escape hatch if the FairOpen-changed path ever does not run (a pass that stopped erroring every second, a game whose round never ends). Leaving grants nothing, and while closed recordResult already refuses the game's DNF (FairCardService:884-892), so the check protects nothing. Verdict on 229a #2: 185's reading; delete the check.
Fix: luau-scripter — replace the three exact pieces below in FairRoundService (two comment blocks and onLeave); nothing else changes.
Current code (three exact pieces: lines 12-13, lines 26-27, lines 332-344):
```lua
-- then Fair_Start's player checks (PatchIndex > 0, canWrite), then FairCardService.isOpen() as the
-- first state check, then the rest of the state.
```
```lua
-- - Fair_Leave (no payload): open; in a round. The game's abandon ends it with no result (the
--   regatta's DNF), then the round is cleared whatever the game did.
```
```lua
-- Fair_Leave (no payload: leave my round).
local function onLeave(player: Player)
	if not RateLimiter.allow(player, REMOTE_LEAVE) then
		return
	end
	if not FairCardService.isOpen() then
		return
	end
	if _rounds[player] == nil then
		return
	end
	abandon(player)
end
```
Replacement code (the same three pieces, in order, paste as-is):
```lua
-- then Fair_Start's player checks (PatchIndex > 0, canWrite), then FairCardService.isOpen() as the
-- first state check (Fair_Start and Fair_Input; leaving is always allowed), then the rest of the
-- state.
```
```lua
-- - Fair_Leave (no payload): in a round, open or not (rebase 185 Data Flow: leaving is always
--   allowed). The game's abandon ends it with no result (the regatta's DNF), then the round is
--   cleared whatever the game did.
```
```lua
-- Fair_Leave (no payload: leave my round). Leaving is always allowed, open or not (rebase 185
-- Data Flow): it grants nothing, and while the fair is closed recordResult refuses the DNF.
local function onLeave(player: Player)
	if not RateLimiter.allow(player, REMOTE_LEAVE) then
		return
	end
	if _rounds[player] == nil then
		return
	end
	abandon(player)
end
```

#3 [LOW]: a number? is written into Profile.bests, a whole-number map (the type-level read)
Location: ServerScriptService.Services.FairCardService:751-754   (mirror: ServerScriptService/Services/FairCardService.luau:754)
Expected: clean under --!strict (226 ISSUES #4, 229a ISSUES #7: the reviewer's type-level read, since Script Analysis cannot be read here)   Actual: `draft.bests[gameId] = FairRules.betterBest(index, kept, best)` writes betterBest's `number?` into `bests: { [string]: number }` (PlayerSchema:112). At runtime it is right: betterBest is nil only when kept is nil too (FairRules:333-344), so the write never deletes a best. Strict analysis is likely to report "Type 'number?' could not be converted into 'number'".
Impact: an analysis warning only; no runtime effect.
Fix: luau-scripter — guard the write (the same behaviour, type-clean).
Current code:
```lua
	-- 5. The better best is kept.
	local kept = draft.bests[gameId]
	local newBest = FairRules.isNewBest(index, kept, best)
	draft.bests[gameId] = FairRules.betterBest(index, kept, best)
```
Replacement code (complete block, paste as-is):
```lua
	-- 5. The better best is kept. betterBest is nil only when there is neither a kept nor a new
	-- best, so the slot is already empty and no nil is written into the whole-number map.
	local kept = draft.bests[gameId]
	local newBest = FairRules.isNewBest(index, kept, best)
	local better = FairRules.betterBest(index, kept, best)
	if better ~= nil then
		draft.bests[gameId] = better
	end
```

#4 [LOW]: onInput names the client's validated input "amount"
Location: ServerScriptService.Services.FairRoundService:303-330   (mirror: ServerScriptService/Services/FairRoundService.luau:313)
Expected: descriptive names; this handler's kid-safety standing rests on the value being an intent (a stroke's 0 now, a pedal state or a slider notch in Drop 5.1), never a quantity   Actual: `local amount = wholeInRange(value, 0, input.maxValue)` is passed on as the game's input value.
Impact: none at runtime; a later reader (or the R3 gate's word list) takes "amount" in a handler for a client-named quantity.
Fix: luau-scripter — replace onInput whole (a rename and the comment; the checks are unchanged).
Current code:
```lua
-- Fair_Input (kind, value).
local function onInput(player: Player, kind: unknown, value: unknown)
	if not RateLimiter.allow(player, REMOTE_INPUT) then
		return
	end
	local kindIndex = wholeInRange(kind, 1, #Content.FairInputs)
	if kindIndex == nil then
		return
	end
	local input = Content.FairInputs[kindIndex]
	local amount = wholeInRange(value, 0, input.maxValue)
	if amount == nil then
		return
	end
	if not FairCardService.isOpen() then
		return
	end
	local round = _rounds[player]
	local entry = if round then _games[round.gameId] else nil
	if entry == nil or not entry.takes[input.id] then
		return
	end
	local ok, err =
		pcall(entry.handlers.input, player, input.id, amount, workspace:GetServerTimeNow())
	if not ok then
		warnOnce("input " .. entry.gameId, entry.gameId .. ": input failed: " .. tostring(err))
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- Fair_Input (kind, value): an input intent (this release: a stroke, value 0), never an amount.
local function onInput(player: Player, kind: unknown, value: unknown)
	if not RateLimiter.allow(player, REMOTE_INPUT) then
		return
	end
	local kindIndex = wholeInRange(kind, 1, #Content.FairInputs)
	if kindIndex == nil then
		return
	end
	local input = Content.FairInputs[kindIndex]
	local inputValue = wholeInRange(value, 0, input.maxValue)
	if inputValue == nil then
		return
	end
	if not FairCardService.isOpen() then
		return
	end
	local round = _rounds[player]
	local entry = if round then _games[round.gameId] else nil
	if entry == nil or not entry.takes[input.id] then
		return
	end
	local ok, err =
		pcall(entry.handlers.input, player, input.id, inputValue, workspace:GetServerTimeNow())
	if not ok then
		warnOnce("input " .. entry.gameId, entry.gameId .. ": input failed: " .. tostring(err))
	end
end
```
(#2-#4 applied to scratch copies of the mirror files: the vendored StyLua --check with the game's stylua.toml exits 0 and Selene with its selene.toml exits 0; FairRoundService stays 485 lines, FairCardService becomes 1,116.)

KID SAFETY:
- Paid grants: no purchase flow in scope; every paid grant stays in MonetizationService's ProcessReceipt (ServerScriptService.Services.MonetizationService:385, untouched). FairCardService pays only gameplay coins and seeds (the printed prize, pennant coins) inside one PlayerData.update; nothing is sold, sped up or randomised for Robux (Monetization and Policy: none new)
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385 (script_grep `ProcessReceipt%s*=`); the only PurchaseFinished handler is the server's PromptGamePassPurchaseFinished (MonetizationService:188, 386), no client one
- PolicyService: not applicable, no paid random item and no paid trading; the prize is printed by the day (FairRules.prizeFor(day) and prizeIndexFor, deterministic), pennants are fixed marks, and the "×2" badge is the featured week's fixed double punch (185 Content Label), so nothing in scope has a chance element or a gambling look
- Free text between players: none; no TextBox anywhere in the place (search_game_tree TextBox finds only a Studio plugin's own GUI). The signs show another player's DisplayName only as a string.format argument (Text.TodayBest, FairCardService:425-428), never as a format string
- Client-supplied amount/reward/position/outcome: none; every handler takes intent or an index: Fair_Start a whole FairGames index and a whole option 0..31 (FairRoundService:253-257), Fair_Input a whole FairInputs index and a whole 0..maxValue, 0 for a stroke (308-316), Fair_Leave nothing; the server stamps the time (GetServerTimeNow, 326), measures reach from its own view of the HumanoidRootPart (272-276), and every mark, place, punch, pennant and payout comes from server state

VERIFIED CORRECT:
- Security: the live switch: isOpen() (FairCardService:339-341) is `Balance.Fair.LiveEnabled == true or not countsAsLive()` and countsAsLive (333-335) is `not IS_STUDIO or ServerStorage DevSimulateLive == true`, so a live server is open only once Balance:853 `LiveEnabled = false` becomes true; Balance is deep-frozen (Balance:35-43, 939), FairRules.configProblems requires a boolean (FairRules:591), ServerStorage is server-only, and publishShared (592-598) is FairOpen's only writer (grep over the mirror), so no client and no other script can open it; a client that sets FairOpen locally only changes its own display, every remote still refuses. Fair_Start (FairRoundService:249-301): RateLimiter first, whole index 1..#FairGames and option 0..OPTION_MAX, a registered, enabled Round row, PatchIndex > 0 and canWrite, then isOpen() as the first state check, then not paused, not in a round, a live character within the row's reachStuds of that game's GameStart under Workspace, canStart in pcall, FairRound and FairRoundId set before begin, a throwing begin ends through abandon. Fair_Input (304-330): RateLimiter, whole kind and value, isOpen(), a round whose game takes that kind. One round per player (269). Every handler fails silently; FairRoundService grants nothing; recordResult refuses while closed, for an unknown or cut game, a non-table result and before init (FairCardService:884-892)
- Data: recordResult (FairCardService:879-931) is ONE PlayerData.update (898-900). PlayerData.update (PlayerData:1067-1094) never yields, runs the mutator once in pcall on a deep copy and commits only a reconcile-clean draft, so an extra that throws, or any fractional, negative or non-finite number, records nothing and the outcome says so (902-908); bestOf keeps only whole bests of 0 or more (650-659) so a bad best is left out instead of refusing the result. The seven steps (683-765): the roll keeps prizeDay and introDay (684-689); the punch needs the day's first clear (FairRules.cleared), the game's bit not set, and is capped at Holes (691-702), so a second clear the same day punches nothing; the prize pays once a day by prizeDay (710-728), including after a rejoin; each pennant pays once ever by its "<gameId>_<tier>" set entry (734-749); the better best (752-754, #3); extra (757-759); introDay on the first punch (762-765). The Guess punches only when fair.guess.day is today, read before extra (693), so a late reveal keeps its pennants and best (rule 9). applyResult and every FairRules function it calls are pure, and the announcements run only after the commit. No DataStore call, no schema change (PlayerSchema v4 untouched; schema-guard clean)
- Memory and lifecycle: FairCardService keeps _cards by Player (cleared in clear, 952-954), _todayBests by game index (cleared each new day, rollToday 464-473; never saved, pays nothing), _signs and _warned bounded by the tagged signs and the game ids; one Heartbeat connection behind _initialized (1095-1109); the 1-s pass (602-636) writes the shared attributes on change, republishes every cached card on a new day, and rewrites the signs only when the day, FairOpen, the featured game or the pause changes. FairRoundService keeps _rounds and the Studio-only _refusals by Player, both cleared in clear (400-403) through the game's abandon; abandonAll copies the players before abandoning (230-238); the three OnServerEvent connections and the FairOpen signal are made once behind _initialized (467-482). No per-player connection in either module
- Cross-system: Content.MessageIndex FairPunch 31, FairPrize 32, FairPennant 33, FairResult 34 (fresh load, 37 rows); every Ui_Notify fire is numbers only (notify 314-328, rows 805-825; the row-34 fallback for an unwritable profile 905-907, rule 10). In Studio the GameStart marks are GuessAnchor (guess) and Dock.Planks.StartPromptAnchor (regatta), the GameSigns RegattaSign, GuessSign and NestBox.Box, all with the right GameId; Assets.Ui SignGui_regatta and SignGui_guess (SurfaceGui) and SignGui_ducks (BillboardGui) are Enabled false with ClearLabel, TodayLabel, RacersLabel, Featured.Label and Marks.Mark1..3 as direct children, exactly as signOf (492-513) reads them; only enabled games get a clone (531-533), written and set Enabled = FairOpen before Parent (553-557); Board_Regatta and Board_Kite have FrontGui and BackGui WordLabels (562-576). RateLimiter rows Fair_Start 1, Fair_Input 0.08, Fair_Leave 0.5 (Balance:69-71); RateLimiter.allow refuses a player who left; Analytics.custom and coins never yield (task.spawn) and ignore an unknown name until 2c; GardenService.publish skips a leaver. Only FairCardService writes Fair*, Card*, Pennant_* and Best_*, and only FairRoundService writes FairRound and FairRoundId (grep). FairRules, FolkRules and SeasonCalendar configProblems are empty (fresh loads, no require cache); FairRules' featured turn is the regatta before the anchor and regatta, ducks, guess after it (pull and kite skipped), the pause is 17:50-18:20 UTC on 28 Nov, and the prize rotates by day. FairShowcase's featuredGame and dayGame rules and the whileFairOpen gate match 185 B6 (the programme at three clocks, open and closed: no game row while closed or paused); FolkRules' "fair" and "game:<id>" conditions, its story check and LoadingScreen:82 match 185 B5 and B6; FolkTalk's two-argument call (FolkTalk:372) keeps every fair line unsaid until step 3 passes fairLines. The 229a ISSUES: #2 is #2 above; #3 (the sign words, FairInputs as one wire definition) and #10 (Lane through Attr.LanePrefix) are sound; #4 and #8 are part 2's checks; #5 is 2c's; #6 is step 3's; #7 is answered by #3 and the note under Not confirmed
- Conventions: all nine in-scope Sources start with --!strict; task.* only, no wait, spawn, delay or loadstring; every tunable in Balance (Fair.PassSeconds, FairCard, RemoteCooldowns), unit facts as commented named locals (PENNANT_TIERS, DS_PER_SECOND, PERCENT, OPTION_MAX); no Instance.new, clones named then parented; remotes named Domain_Action; one module per system; StyLua and Selene clean on the shipped bytes (the gate) and on the scratch copies with #2-#4 applied
- Not confirmed: (a) Script Analysis did not run: the MCP cannot read it and this machine has no Luau type checker, so the type-level read is by hand. It found #3, and one solver-dependent pattern that is not an issue: `local ok, err = pcall(handler, ...)` on handlers typed `-> ()` (FairRoundService:218, 294, 325-326) may draw a CountMismatch under the old type solver; the same idiom already ships in PlayerData:1078 and Analytics:91, and nothing changes at runtime. (b) Runtime: nothing is wired before Main 2c, so D18 (one punch per game per day, featured 2, the prize once, the 00:00 roll, pennants once, the better best, an unwritable profile records nothing), D24 (the featured game across the anchor, the pause refusing starts), D25 (DevSimulateLive: FairOpen false within 2 s, the signs disabled, running rounds abandoned, Fair_Start refused) and Test 8 (both inits boot clean; Main calls inits outside safeCall, so an init error stops its boot) are the proofs. (c) Carried to part 2, 2c and step 3, rules these modules rely on: Main creates Fair_Start, Fair_Input, Fair_Leave and Fair_Guess before FairRoundService.init (it errors on a missing one), inits SeasonService before FairCardService before FairRoundService before the game services, wires setPublisher(GardenService.publish) (else coins from prizes and pennants land in the profile but not in the Coins attribute), calls FairCardService.onJoin after SeasonService.onJoin, and on leave runs FairRoundService.clear, the game services' clears and FairCardService.clear before PlayerData.release (else _rounds and _cards keep the Player); RegattaService's abandon gives at most one result per race (no DNF after a recorded finish, none for a begin that threw or a leave while Gathering, A3 "no result"), calls endRound after its result, owns the exit pivot (229a #4) and never sends row 34; GuessService passes tier = band always, dates fair.guess.day with FairCardService.today() (the season clock) and reveals once; DucklingService records once per day (tier = fullDays + 1); every extra touches only its own block (fair.guess, fair.ducks) and never yields, because recordResult re-reads fair.card after extra (762) and cannot see an extra that replaced it; step 3's ClientState.fairLines() sets fair = FairOpen and not FairPaused (FolkRules' "fair"). (d) The loading page reads FairOpen once when it builds the programme; Walkthrough step 1 (FirstRow "fairgames") shows whether the attribute has replicated by then. (e) FairShowcase.configProblems lists 11 problems, all "picture <game> is not a Portraits.Loading key": the five game frames the GM adds from Studio captures (decision 82), so Test 6 fails until they land; not a code issue

WAITING ON AIDEN:
- None

FIX ORDER: #2 and #4 (one FairRoundService edit: the two comment blocks, onInput and onLeave) and #3 (one FairCardService hunk) now, by luau-scripter, then the GM's mirror and mirror-gate (expect exactly the three R1 findings again and nothing else); #1 closes only with step 3 (ClientState's four rows and FairPlay's three sites), after Main 2c creates the four RemoteEvents. Once #2-#4 are applied and read back, #1 is this lens's only open item, and the client can be written against this server core as it stands.

VERDICT: NEEDS FIXES
