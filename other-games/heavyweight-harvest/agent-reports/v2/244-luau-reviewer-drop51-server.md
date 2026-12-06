=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 (fast build; Aiden: "Let's get Drop 5.1 published asap")
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/244-luau-reviewer-drop51-server.md (filed verbatim by the Game Master from the hand-back: the subagent could not write report files)
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/239-roblox-architect-drop51-delta.md (it wins over architecture-v2-drop5.md; GM decisions 1-88)
Task: SERVER LENS review of luau-scripter 240. New: TractorPullService, KiteService. Modified: Balance, Content, FairRules, Main, FairCardService, Analytics, DucklingService, GuessService, ContestService. Each is diffed against 654c4ce (live v796) and judged twice: dark, then open.
Scope: MEDIUM. 3 scripts read in full (TractorPullService 807, KiteService 530, FairRoundService 485: 1,822 lines). The 9 modified modules were read hunk by hunk against 654c4ce (1,381 changed lines), with every function a hunk touches read in full. 17 integration points checked. Out of scope: 242's 15 client scripts (client lens, W3); RegattaService (untouched, S4 not built); world and GUI pieces (241, 243).
Completeness: every 5.1 hunk was read. Both new modules were read to their last lines, and the tails were seen. The unchanged parts of the 9 modified modules are byte-identical to 654c4ce (the reviewed live build) and were read only around each hunk. For all 16 scripts this review relied on, Studio's bytes and djb2 equal the 7439f75 mirror (for example Balance 39795008, Content 1849812066, FairRules 3329247753, TractorPullService 1287795730, KiteService 3256888999).
Play session: none (get_studio_state shows Edit only; every read was in Edit).

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 4 (CRITICAL 0, HIGH 1, MEDIUM 2, LOW 1)

#1 [HIGH]: A kite slider parked at notch 10 flies 420-430 ft, which wins every kite pennant for one input
Location: ReplicatedStorage.Shared.Config.Balance:1058 (mirror: src-mirror/ReplicatedStorage/Shared/Config/Balance.luau:1058). The value feeds FairRules gustAt/windAt and kiteAdvance.
Expected: delta 239 section 4.7 says "a perfect round is about 535 ft; 400 ft needs about 83 % in the band", and 240 assumes the pennants (200, 300, 400 ft) "still need play".   Actual: the gust starts at 0.55 of the period, in the swing's trough. A slider at share 0.5 is therefore inside the band twice: on the calm swing's crest (centre up to 0.47) and through the whole gust (centre 0.58-0.63). A slider moved once to notch 10 is in the band for 82-83 % of the flight, and 146 of its 450 steps climb at the gust's 20 ft/s. It ends at 420-430 ft at wind phases 0, 0.25, 0.5 and 0.75. Parked notch 11 ends at 317-325 ft, and notches 8-9 at 207-230 ft.
Impact: once 5.1 is open, any player who rests the slider mid-way gets the whole kite pennant ladder (100 + 250 + 500 coins, once ever), the punch, Best_kite and "Today's best here". The kite is dark on live, so nothing is exploitable now.
Evidence: I ported FairRules windAt, inBand, kiteStep and kiteAdvance to Node with the Balance.Kite rows. The port first reproduces 240's own figures: perfect script 535 ft, notch 7 parked 192 ft, idle 0 ft.
Fix: architect to confirm (240 #2 is already with the architect), then luau-scripter. Move the gust onto the swing's crest: GustAtShare 0.55 -> 0.20. Results from the same port:
- best parked flight at any phase: 178 ft (notch 7), which wins no pennant;
- perfect script: 535 ft at all four phases (D21.1);
- 250 ms late: 535 ft (D21.2);
- 600 ms late: 452-457 ft;
- a player using only two notches (one calm, one gust): up to 510 ft;
- configProblems' gust check still holds (start 2.25 s >= GustWarnSeconds 2; end 6.55 s <= 11.25 s).
A parked slider still earns the 100-ft punch (notches 6, 7 and 14-16 reach 109-178 ft). That half of 240 #2 stays the architect's call. Add drill D21.8: a slider parked at each notch 0..20 from GO ends under 200 ft at phases 0, 0.25, 0.5 and 0.75.
Current code:
```lua
		GustAtShare = 0.55,
```
Replacement code (paste as-is):
```lua
		-- review 244 #1: the gust rides the swing's crest, so no slider held still catches both
		-- the calm band and the gust (the best parked flight is 178 ft, under the first pennant)
		GustAtShare = 0.20,
```

#2 [MEDIUM]: 5.1-only config checks run and assert on dark servers, so one 5.1 tuning slip would switch off Drop 5's live fair
Location: ReplicatedStorage.Shared.FairRules:1200-1353 (configProblems' Pull and Kite blocks), asserted by ServerScriptService.Services.FairCardService:1243-1248 (checkConfig, at every server's init). Also FairCardService:1263-1265 and ServerScriptService.Services.DucklingService:636-639 (mirror: same lines).
Expected: decision 88 and delta 2.1 say every 5.1 path is inert on a dark server, and Drop 5's live games never depend on a 5.1-only row.   Actual: every server, dark included, evaluates the Pull, Kite, Pedal/Slider and KiteLooks rules, and checkConfig asserts the list is empty before FairCardService binds anything. The 5.1 Text asserts and the KeepsakeDays check also run while dark.
- Every rule passes today; I re-derived each one by hand. The hazard is the retunes that #1 and 240 #1/#2 now start.
- Values that would fail: a GustAtShare under 0.178 (with GustWarnSeconds 2), a BandSwing over 0.18, a fourth GreenStart row, or a bad KeepsakeDays.
- Any of them makes a dark live server boot with FairCardService.init stopped at checkConfig. Main fences the throw, but there is then no FairOpen and no signs, recordResult refuses every result, and the ducks' _ready is false.
Impact: if Aiden publishes mid-build after one bad 5.1 retune, the guess, the ducks, the regatta and the card stop on every live server.
Fix: luau-scripter. Return from configProblems before the 5.1 blocks while 5.1 is dark, and gate the keepsake check and the 5.1 Text asserts the same way. Studio opens 5.1, so the drills and Test 6 still check every row. In FairRules' header, change "the pull's and the kite's included" to "the pull's and the kite's while Drop 5.1 is open".
Current code (FairRules:1200-1201):
```lua
	-- Drop 5.1: the Tractor Pull.
	local function wholeMultiple(value: number, step: number): boolean
```
Replacement code (paste as-is):
```lua
	-- Drop 5.1's own rows (the pull, the kite, their inputs and looks) are checked only while
	-- 5.1 is open (review 244 #2): dark, they are off, and a slip in one of them must never stop
	-- the live fair, whose FairCardService.checkConfig asserts this list at every server's init.
	-- Studio opens 5.1, so the drills and the playtester's Test 6 still check them all.
	if not Balance.Fair.Drop51Open then
		return problems
	end

	-- Drop 5.1: the Tractor Pull.
	local function wholeMultiple(value: number, step: number): boolean
```
Current code (DucklingService:636-639):
```lua
	check(
		Ducks.KeepsakeDays >= 1 and Ducks.KeepsakeDays % 1 == 0,
		"Ducks.KeepsakeDays must be whole and at least 1"
	)
```
Replacement code (paste as-is):
```lua
	check(
		not Balance.Fair.Drop51Open or (Ducks.KeepsakeDays >= 1 and Ducks.KeepsakeDays % 1 == 0),
		"Ducks.KeepsakeDays must be whole and at least 1 (the keepsake; checked while 5.1 is open)"
	)
```
Current code (FairCardService:1263-1265):
```lua
	for _, key in { "SignpostPull", "SignMarkLoad", "SignMarkLoads", "MarkFeet" } do
		assert(textRow(key) ~= nil, "FairCardService: Content.Text has no " .. key)
	end
```
Replacement code (paste as-is):
```lua
	-- the pull's and the kite's words, needed only while 5.1 is open (review 244 #2)
	if Balance.Fair.Drop51Open then
		for _, key in { "SignpostPull", "SignMarkLoad", "SignMarkLoads", "MarkFeet" } do
			assert(textRow(key) ~= nil, "FairCardService: Content.Text has no " .. key)
		end
	end
```

#3 [MEDIUM]: Kite "Again" is refused from FlyerSpot4-6
Location: ReplicatedStorage.Shared.Config.Content:3048 (mirror: Content.luau:3048). Its only reader is ServerScriptService.Services.FairRoundService:275 (onStart's reach check).
Expected: delta 4.3 says FairPlay's result card offers Again for every Round game. The regatta set the precedent in 231a #2: reachStuds 60, "Again from every lane's exit".   Actual: the kite row's reachStuds is 20, measured in 3D from the kite's only GameStart mark (KiteStand.StartPromptAnchor, (337, 28.02, 146) in Studio).
- KiteHill keeps a flyer on its spot (pose and exit: none).
- FlyerSpot1-6 stand at (338, 24.5, 156..176). A standing root is 10.1, 14.0, 18.0, 22.0, 26.0 and 30.0 studs from the anchor.
- KiteService fills the nearest free spot first, so the 4th to 6th flyers stand out of reach.
- For them, FairPlay's tryAgain sends Fair_Start, onStart drops it silently before canStart, the card leaves, and after Fair.StartWaitSeconds the mode ends with no flight.
Impact: Again does nothing for half the stand whenever four or more kites are up.
Fix: luau-scripter (a Content row; the Game Master's call, as with 231a #2). Set reachStuds to 34. Only FairRoundService.onStart reads it. The StartPrompt's 12 studs still decide where the offer shows, and starting from 34 studs gains nothing, because the client stands itself on its spot.
Current code:
```lua
		reachStuds = 20,
```
Replacement code (paste as-is):
```lua
		reachStuds = 34, -- Fair_Start: the stand, and Again from every FlyerSpot (10-30 studs off)
```

#4 [LOW]: writeOwnRail copies the whole profile on a dark server for nothing
Location: ServerScriptService.Services.FairCardService:706-713
Expected: nothing of R (the gate rail) runs while 5.1 is dark.   Actual: onJoin (every join) and announce (every new pennant) call writeOwnRail. It deep-copies the profile through PlayerData.get before writeRail returns on `not Balance.Fair.Drop51Open`. There is no visible effect.
Impact: none visible; one needless profile copy per join and per new pennant on live.
Fix: luau-scripter, at FairCardService's next touch (together with #2): check the switch and the rail before the copy.
Current code:
```lua
-- The rail of the patch the player holds now (PatchIndex > 0), from its loaded profile.
local function writeOwnRail(player: Player)
	local patchIndex = player:GetAttribute(Attr.PatchIndex)
	if typeof(patchIndex) ~= "number" or patchIndex < 1 or player.Parent ~= Players then
		return
	end
	writeRail(patchIndex, PlayerData.get(player))
end
```
Replacement code (paste as-is):
```lua
-- The rail of the patch the player holds now (PatchIndex > 0), from its loaded profile; nothing,
-- not even the profile's copy, while Drop 5.1 is dark or that patch has no re-laid rail.
local function writeOwnRail(player: Player)
	local patchIndex = player:GetAttribute(Attr.PatchIndex)
	if
		not Balance.Fair.Drop51Open
		or typeof(patchIndex) ~= "number"
		or patchIndex < 1
		or _rails[patchIndex] == nil
		or player.Parent ~= Players
	then
		return
	end
	writeRail(patchIndex, PlayerData.get(player))
end
```

SCRIPTER ISSUES (240), JUDGED:
- #1 [HIGH] pull needle under jitter (with the architect): I concur, and it must be decided before W3. There is a second source of the same drift:
  - Fair_Input's limiter (0.08 s) drops any send that arrives within 0.08 s of the previous one, and FairPlay's 0.1-s gap leaves little margin.
  - Under D20.6's ±80 ms jitter (two independent delays), about 38 % of sends that leave 0.1 s after the previous send are dropped. They come back only with the next 0.25-s repeat.
  - So, depending on W3's repeat clock, up to about one pedal change in seven reaches the server ~0.25 s late. That is 0.055-0.075 of needle, against load 3's graced half-band of 0.115.
  - Publishing the server's needle (240's PullNeedle option) keeps the dial honest whatever the cause. Letting Fair_Input through in bursts of two before the 0.08-s limit applies would also cut the drops at the source.
  - I have not renumbered it here: it belongs to the architect and gates W3, not this build.
- #2 [MEDIUM] parked kite slider (with the architect): superseded by this report's #1 for the pennants. A slider parked at notch 10 reaches 420-430 ft, not 192 ft. Whether a parked slider should still earn the punch (109-178 ft after #1's fix) stays the architect's call.
- #3 [MEDIUM] S4 would trip R1: I agree. Nothing is installed, so there is no gate finding now. Build the handler, the RemoteEvent, REQUIRED_REMOTES and Client.Regatta's literal Fair_Cheer:FireServer site in one W3 chunk (install rule 5).
- #4 [LOW] WheelSpin preloaded while dark: accept as is. A preload is neither seen nor heard, and all three ids are in content/assets.json `verified`. It is not worth a live-module write.
- #5 [LOW] SoundGroup: I agree. Client.Sfx GROUP_OF is W3's (client lens).
- #6 [LOW] Studio runs open between waves: I agree; this is decision 88. It reaches no live server: DROP51_OPEN is computed per VM at load, and a live VM never reads DevD51Dark. PlayerData runs in Memory mode in Studio unless a drill sets DevDataMode.
- #7 [LOW] live-visible polish: I checked both and they are harmless.
  - GuessOpen's only reader is GuessStand.canGuessNow (line 198), which already refuses while FairPaused, and onGuess also refuses while paused. showStand runs every pass, so GuessOpen follows the pause within one pass.
  - Stall.OpenStuds is read only by ActionBubble (client). ShopService's seed buy has no stall reach check, so no server check disagrees with the 20-stud bubble.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (unchanged). No 5.1 file touches MarketplaceService. The only PurchaseFinished handler is MonetizationService's server-side PromptGamePassPurchaseFinished (unchanged).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385 (script_grep).
- PolicyService: not applicable; there are no paid random items and no trading. Nothing is sold. The wind is one deterministic function of server time (FairRules.windAt uses no Random). Kite looks come from a fixed list, unlocked by the player's own Index.
- Free text between players: no TextBox in the game (search_game_tree finds only Studio's own RobloxPluginGuiService.MaterialPicker). Looks are picked from a list, and the new Text and Copy rows are fixed words.
- Client-supplied amount/reward/position/outcome: none. Fair_Start carries a game index and a look index (0..31; KiteService refuses 0, 6 and up, and unowned looks). Fair_Input carries a pedal state (0/1) or a slider notch (0..20), stamped by the server. The server decides feet, height, tier, best, pennants, punches, prizes, the keepsake, and lane and spot assignment.

VERIFIED CORRECT:
- Security:
  - FairRoundService (unchanged, read in full) runs every new path.
    - Fair_Start: RateLimiter 1 s; whole gameIndex 1..#FairGames and option 0..31; registered, enabled and Round; PatchIndex; canWrite; isOpen; not paused; not in a round; a live root within the row's reachStuds of a GameStart mark; then canStart and begin in pcall (abandon if begin throws).
    - Fair_Input: 0.08 s; kind 1..3; value 0..maxValue (Pedal 1, Slider 20); isOpen; the round's game takes that kind; then the server's stamp.
    - Fair_Leave: 0.5 s, then abandon.
  - TractorPullService.canStart requires ready, open, not paused, option 0, not running and a free lane. begin re-checks it, takes the mark's Lane when free, else the nearest free lane on the ground. input keeps only a change of state with a finite stamp.
  - KiteService.canStart requires ready, open, not paused, a whole KiteLooks index, not running, a free spot, a loaded profile, and FairRules.kiteLookOwned on profile.index (the same "crop:mutation id" keys GardenService writes).
  - No handler yields (Analytics runs in task.spawn), so canStart then begin is atomic: two starts can never share a lane or a spot.
  - pullAdvance and kiteAdvance apply events by server stamp on fixed grids. A tick advances only whole elapsed steps, and a later stamp is always later, so a mark never depends on tick timing.
  - The backup release moves only a rider who is in no round, still within 2 studs of where the round left them, inside the lane's swept box, and more than 20 studs from Lane<k>Exit. It moves them onto that server-defined exit.
- Data:
  - No new DataStore call. Results go through FairCardService.recordResult's single PlayerData.update (mutator runs once in pcall, then reconcile, committed atomically).
  - The pull's best (pullMarks floor, 0-150) and the kite's (kiteMark floor) are whole numbers, so reconcile accepts them.
  - The keepsake is a SET-field entry (keepsakes.fair_duckling). It is set inside the full homecoming's update or the join's catch-up, only when absent; Analytics fires only when recorded.
  - SCHEMA_VERSION is 4, and PlayerSchema's djb2 (2713813554) is unchanged.
  - The card: step 3 pays only when prizeDay ~= today. Row 31's d = prizePaid equals the old holes >= Holes on any server with one Holes value (there the filling punch always pays), so a dark server sends exactly v796's rows.
  - On the release day, a 3->4 punch on a paid card sends d = 0 and no row 32. Holes and the punched mask are never lowered, so D36's server half holds on paper.
- Memory and lifecycle:
  - Each new service connects one Heartbeat, and only after an open init; _stepping prevents overlapping steps.
  - _rounds, _byPlayer, _flights and _releases are cleared by closeRound/closeFlight, by clear (from leaveFair), and by the tick for players who left. Each round's changes and events (at most about 12.5 a second, by the limiter) are dropped with the round. callOff runs when the fair closes.
  - FairCardService._patchWatch exists only while open, is guarded against doubles, and is disconnected in clear, which leaveFair runs for every player who leaves.
  - Main: both new services load in loadFair's pcall, init in startFair's pcall after RegattaService, and clear in safeCall after FairRoundService.clear. REQUIRED_REMOTES is unchanged. DevHooks Pull/Kite are Studio-only (dev() errors outside Studio).
- Cross-system, dark first (DROP51_ENABLED false):
  - DROP51_OPEN is false on any non-Studio VM. `local DROP51_ENABLED = false` occurs once (line 59), and Balance carries no DevD51Dark attribute now.
  - The pull and kite rows are disabled, so neither service registers or connects. FairRoundService refuses both starts twice over (no registered entry, row disabled).
  - Holes is 3. RushedGapSeconds is nil, so strokeQuality keeps 0.45.
  - writeSignposts sets Board_Pull's faces Enabled false; Studio shows them already false, with WordLabel "Tractor Pull" never shown.
  - resolveRails and the PatchIndex watch never run. DuckKeepsake is never written. ContestService's boundary test reduces to `#entrants == 0`. Row 34's b is the mark for every Drop 5 game.
  - The configProblems rules all pass in both modes (#2 is about future tuning).
- Cross-system, open (Studio):
  - Lane1-3Start (GameStart, GameId pull, Lane k) are at (70, 4.02, -126/-134/-142) and Lane1-3Exit at (74, 1, laneZ). A rider at the exit is 4 studs from the start, so the pull's Again is in reach.
  - Every StartPrompt is 12 studs and Enabled false in Edit.
  - All 6 patches' RailFront and RailBack hold a Pennants frame (Visible false) with Pennant_<id>, Flag and Star1-3 for the five games.
  - Content's 226 attribute names are unique, and LanePrefix .. k .. UserId matches the regatta's naming.
  - Analytics.Custom holds KiteLook and DuckKeepsake (19 names). The three audio ids are in content/assets.json `verified`.
  - LoadingScreen (CONFIG_MODULES) and FairClient (CONFIG_NAMES) wait for Balance before requiring Content.
- Conventions: --!strict on line 1 of all 11; task.defer only, no wait/spawn/delay; every tunable lives in Balance or Content; local constants are named; Selene and StyLua are clean per the gate.
- Not confirmed:
  - Runtime behaviour: 240's open and dark play sessions are the evidence.
  - #1's figures come from the port, not a play session. D21.8 in Studio shows them: Fire("slider", 10) once after GO, then read Best_kite at KiteStartsAt + 45.
  - #3: hold spots 1-3 with dev("Kite","Hold",1..3), fly from spot 4 and press Again. FairRound should read "kite" again within 2 s; today the start is silently refused.
  - D20, D21, D25b, D36 and D39 are W4's.
  - For W3 (client lens), four points from this server read:
    - FairCard.notePunch still ORs `after >= Card.Holes` (line 946). Until delta 3.5's hunk lands, a release-day 3->4 punch on a paid card would play "Full" with no row 32.
    - The pull's Again must send Fair_Start only after the rider's release onto Lane<k>Exit has replicated. The server measures the 16-stud reach on its own copy of the root, and a rider left 50 ft down the lane is about 54 studs from Lane<k>Start.
    - TractorPullService's header expects the client to release the rider when the result card closes, while delta 4.2 says "while the own lane runs". W3 must pick one; the 13-s backup release works either way.
    - The client must read PullLane, because a start at a taken lane's mark is moved to the nearest free lane.

WAITING ON AIDEN:
- None

FIX ORDER: #2 first, so no retune can take a dark server's fair down. Then #1 once the architect confirms the value, with #3's Content row in the same non-yielding chunk. Then #4, with #2's FairCardService hunk. After the fixes: configProblems must be empty open and dark (DevD51Dark), then D21.1, D21.2, the new D21.8 and D25b.

VERDICT: NEEDS FIXES
