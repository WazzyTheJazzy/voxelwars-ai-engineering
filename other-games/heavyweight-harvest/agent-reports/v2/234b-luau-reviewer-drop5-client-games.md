=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", compressed into tonight (Aiden: "compress everything into tonight"), core games first (decision 81): the client lens, part 2 (step 3b's four game modules)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405); no Studio call made, as the Game Master told me: the mirror at 70eb25a was reviewed instead
Report path: T-Interactive/games/giant-pumpkin/reports/v2/234b-luau-reviewer-drop5-client-games.md (not written: this harness refuses report files from subagents, so the Game Master files this text verbatim)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A3, A4, A7, A8, A10, Scripts Detail, Data Flow, UI Brief, GM decisions 1-83); reports/v2/185 (wins where it differs); 228b (the handoff); 231a (the SHELL API); 229b and 229c (the server contract); 231b and 231c (this code)
Task: first review of step 3b at mirror commit 70eb25a (= Studio): NEW Client.Regatta, GuessStand, Ducklings and PropLife, and 231c's hunks in Hud, GrowerBeds, Balance and Content (git diff 0fba586 70eb25a); the Game Master's two questions on 231c #1 (Pat) and #2 (the reveal's card)
Scope: MEDIUM — 4 scripts read in full (3,221 lines: Regatta 1,488, GuessStand 722, Ducklings 669, PropLife 342) and every hunk of the diff with its context (Hud 1, GrowerBeds 6, Balance 4, Content 3; FairCardService and FairCard in the same diff match 230c LOW #2's and 234 #2's predicted bytes); 14 integration points checked: FairPlay's Handlers, phases, pin, release, endMode, noteResult, showResult and tryAgain; FairClient's starts and steps; Notify (register, notice, showNext); ClientState's fair getters; FairRules' regatta and guess functions; Fx (float, burst, attach); Sfx (rowOf, playAt); PumpkinLook (apply, colors); CountrysideLife's cow movers; ActionBubble.place; RegattaService (publish, step, endRace, releaseRiders, callOff, abandon, input); GuessService (onGuess, revealDue, publishGuess, onJoin); DucklingService (find, goHome, parade); world/d5-23-pieces-b.luau (HayBenches, the cows' ReactAnchors, the NestBox); out of scope: FairPlay's and FairCard's own logic (234, PASS), the server (230-230c)
Completeness: every in-scope script read to its last line, counts matched (Regatta 1,488 ends `return Regatta`; GuessStand 722 `return GuessStand`; Ducklings 669 `return Ducklings`; PropLife 342 `return PropLife`); all 67 mirror files re-hashed equal to .mirror-manifest.json (djb2 sum 141,290,392,332, the Game Master's figure)
Play session: not checked (no Studio call made: the Game Master's play sessions run in Studio); runtime claims below are marked Not confirmed where only a play session can prove them

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Re-run by me on a scratch copy of the mirror at 70eb25a (T-Interactive/pipeline/foreman.mjs mirror-gate, the game's foreman.json, selene.toml and stylua.toml): 0 findings in 67 files; remote-audit handlers 13, callers 14 (GuessStand:342 pairs Fair_Guess).
- With every edit this report asks for applied to that copy (tonight's set, the optional #2 (c) and the LOW hunks): still 0 findings; StyLua 2.5.2 --check and Selene 0.29.0 clean on each changed file.

ISSUES: 13 (CRITICAL 0, HIGH 2, MEDIUM 3, LOW 8)

#1 [HIGH]: a reveal of a guess from another day or server turns today's stake card into that pumpkin's weight
Location: StarterPlayer.StarterPlayerScripts.Client.GuessStand:569-582 (onReveal; `day = shownDay()` at 580), with 423-437 (stakeState) and 439-463 (renderStake)   (mirror: StarterPlayer/StarterPlayerScripts/Client/GuessStand.luau:580)
Expected: A7 and the module's own header: the stake shows "the true weight once it was revealed here", on that pumpkin's day; the card never shows a weight that is not this pumpkin's.   Actual: onReveal stamps every row 35 with GuessDayShown. That is the day of the pumpkin on show now, not the day of the pumpkin the guess was judged on. GuessService reveals a due guess at the next join and in its 1-s pass, whatever day or server the guess was made on (GuessService:20-21 and 38-40; onJoin 524-533 calls revealDue 355-403, which keeps GuessDay at the guess's day). So take a player who guessed yesterday, left before the weigh-off and joins today. They get row 35 with yesterday's weight; stakeState (429-431) answers Revealed for today's pumpkin; and renderStake writes StakeLbs with yesterday's weight on today's "?" card. canGuessNow (164-174) is true for them today (GuessDay is yesterday's, GuessRevealAt 0). Once they guess, Revealed still wins over Waiting (429 before 432), so the wrong weight stays on the card all day. A same-day server hop does the same with the first server's weight on the second server's pumpkin.
Impact: the returning player (A11's day-4 loop: guess on the way to the Prize, leave, come back) reads a confident number on the mystery pumpkin's own tag. They guess it and lose the day's punch and any pennant. Nothing is leaked (it is the player's own old answer), so this is a correctness defect, not an exploit.
Fix: luau-scripter — remember the last guess this session sent (its FairDay and lbs; no mode resets them). A reveal gets its day only when it reveals that guess (GuessDay and the lbs agree); otherwise its day is 0, so a foreign reveal shows in words alone. Three edits in GuessStand; the literal Fair_Guess site stays byte-identical.
Current code (edit G1, line 115):
```lua
local _sentNotch = 0
```
Replacement code (paste as-is):
```lua
local _sentNotch = 0
-- The last guess this session sent, its FairDay and lbs (no mode resets them): a reveal turns the
-- stake over only for that guess, so the card never shows another pumpkin's weight (review 234b).
local _sentDay = 0
local _sentLbs = -1
```
Current code (edit G2, lines 327-350, the whole function):
```lua
-- Guess: the notch, nothing else (the server takes the lbs from it, the reach and the day).
local function sendGuess()
	if not _live then
		return
	end
	if _sentAt > 0 or not canGuessNow() then
		refuse()
		return
	end
	local Remotes = guessRemotes()
	if Remotes == nil then
		refuse()
		return
	end
	local notch = _notch
	Remotes.Fair_Guess:FireServer(notch)
	_sentAt = os.clock()
	_sentNotch = notch
	_accepted = false
	_dragging = false
	stopHold()
	Sfx.play("Buy")
	setGuessButton(true)
end
```
Replacement code (paste as-is):
```lua
-- Guess: the notch, nothing else (the server takes the lbs from it, the reach and the day).
local function sendGuess()
	if not _live then
		return
	end
	if _sentAt > 0 or not canGuessNow() then
		refuse()
		return
	end
	local Remotes = guessRemotes()
	if Remotes == nil then
		refuse()
		return
	end
	local notch = _notch
	Remotes.Fair_Guess:FireServer(notch)
	_sentAt = os.clock()
	_sentNotch = notch
	_sentDay = ClientState.fairShared().day
	_sentLbs = FairRules.notchToLbs(notch)
	_accepted = false
	_dragging = false
	stopHold()
	Sfx.play("Buy")
	setGuessButton(true)
end
```
Current code (edit G3, lines 568-582, the whole function):
```lua
-- Row 35, kept until no moment runs (Notify hands it over as it arrives).
local function onReveal(a: number?, b: number?, c: number?, d: number?)
	local guessLbs = ClientState.whole(a, 0, FairRules.notchToLbs(Guess.MaxNotch))
	local actual = ClientState.whole(b, 0, Guess.MaxLbs)
	if guessLbs == nil or actual == nil then
		return
	end
	_pending = {
		guess = guessLbs,
		actual = actual,
		band = ClientState.whole(c, 0, #Content.GuessBands) or 0,
		punched = d == 1,
		day = shownDay(),
	}
end
```
Replacement code (paste as-is):
```lua
-- Row 35, kept until no moment runs (Notify hands it over as it arrives). Its day is the pumpkin's
-- only when it reveals the guess this session sent (that FairDay and lbs, with GuessDay, which a
-- reveal leaves as it was); a guess from another day or server is revealed in words alone, so the
-- stake never shows another pumpkin's weight (review 234b).
local function onReveal(a: number?, b: number?, c: number?, d: number?)
	local guessLbs = ClientState.whole(a, 0, FairRules.notchToLbs(Guess.MaxNotch))
	local actual = ClientState.whole(b, 0, Guess.MaxLbs)
	if guessLbs == nil or actual == nil then
		return
	end
	local ours = _sentDay > 0 and ClientState.guess().day == _sentDay and guessLbs == _sentLbs
	_pending = {
		guess = guessLbs,
		actual = actual,
		band = ClientState.whole(c, 0, #Content.GuessBands) or 0,
		punched = d == 1,
		day = if ours then _sentDay else 0,
	}
end
```
Verify (playtester):
1. DevHooks `Fair Guess 400`; guess 420; leave before the weigh-off ends.
2. Set DevSeasonClock one day later and rejoin. The reveal reads "It weighed 400 lbs...", and Workspace.Map.FestivalField.GuessStand.Stake.StakeGui has StakeState "" (not "Revealed").
3. A guess made and revealed in one session still flips the card (StakeState "Revealed").

#2 [HIGH]: Pat is a dead button, and its first tap logs a warning (the Game Master's question on 231c #1: not (a); (b) tonight; (c) for Drop 5.1; code for both)
Location: StarterPlayer.StarterPlayerScripts.Client.PropLife:156-183 (offer), 255-275 (use; `Sfx.playAt("CountryMoo", at)` at 267), 95-107 (react); StarterPlayer.StarterPlayerScripts.Client.CountrysideLife (909 lines, no `react`); StarterPlayer.StarterPlayerScripts.Client.Sfx:79-86 (rowOf)   (mirror: StarterPlayer/StarterPlayerScripts/Client/PropLife.luau:169, :267)
Expected:
- A10 prop 1, which is in decision 81's first-release list ("props 1-5 and 7-10"): "Tap Pat: the cow turns its head to you, nods and moos softly (the CountryMoo row, if the Game Master finds a licensed take)".
- Rebase 185's rule for offers: no offer that cannot start.
- Test 8: no warnings from game scripts, and a key with no take is silent.
Actual:
- Every cow offers Pat (heart glyph).
- A tap calls `Sfx.playAt("CountryMoo", at)`. Balance.Audio has no CountryMoo row (report 222 found no licensed take), so Sfx.rowOf warns "Sfx: Balance.Audio has no row CountryMoo" the first time.
- Then react() finds no hook and returns. The 5-s cooldown hides the bubble, so the tap's only visible result is the bubble vanishing for 5 s.
- CountrysideLife's own one-shots check `Balance.Audio[key] ~= nil` first (pickOneShot:799); PropLife does not.
Impact: a visible MUST feature that does nothing, at the farm's paddock, plus a console warning in every session that pats a cow. Splash is fine (WaterSplash, CountryQuack and Water answer it), and the hat tips are invisible either way.
Fix: luau-scripter.
- Tonight, option (b): offer Pat only while CountrysideLife has the hook, and play CountryMoo only when its row exists. This is self-healing: when 5.1 adds the hook, Pat appears with no PropLife change.
- Option (a), shipping as is, is the dead button above.
- Option (c), the cow's answer, is the block after these. It fits tonight only if the Game Master wants prop 1 in this release and can look at one Pat in a rendered session (the cow's facing and the nod). The Drop 3 grazing dip, `CFrame.Angles(-nod, 0, 0)` on Head, already proves the head looks along the model's -Z, which (c) turns toward the player.
- Hiding Pat until 5.1 is the Game Master's scope call, as decision 82 ruled for the rail's pennants; it is not one of Aiden's gates.
Current code (edit P1, header lines 17-19):
```lua
--   CountrysideLife.react(model, kind, towards) is the blueprint's hook (Script Modifications,
--   CountrysideLife); until that module has it, Pat and Splash answer with their sound and FX
--   alone and the hats stay as they are.
```
Replacement code (paste as-is):
```lua
--   CountrysideLife.react(model, kind, towards) is the blueprint's hook (Script Modifications,
--   CountrysideLife); until that module has it, no cow offers Pat (a button that does nothing:
--   review 234b), Splash answers with its sound and FX alone and the hats stay as they are.
```
Current code (edit P2, line 67):
```lua
local POND_SPLASH = 12 -- handoff 228b section 8: WaterSplash 12 at the PondReactAnchor
```
Replacement code (paste as-is):
```lua
local POND_SPLASH = 12 -- handoff 228b section 8: WaterSplash 12 at the PondReactAnchor
local MOO_KEY = "CountryMoo" -- A13's cow row: none yet, so Pat is silent without a warning
```
Current code (edit P3, line 109; the new function goes in front of this comment):
```lua
-- The prop's half-width on the ground: its model's extents (a seat: its part's).
```
Replacement code (paste as-is):
```lua
-- A cow answers only through CountrysideLife's hook (the head turn and nod; CountryMoo has no
-- take): until that module has it, no Pat is offered, so no button does nothing (review 234b).
local function answers(prop: Prop): boolean
	return prop.kind ~= KIND.Cow or typeof((CountrysideLife :: any).react) == "function"
end

-- The prop's half-width on the ground: its model's extents (a seat: its part's).
```
Current code (edit P4, lines 167-169 in offer):
```lua
	for _, mark in _marks do
		local prop = propOf(mark)
		if prop and now >= prop.readyAt then
```
Replacement code (paste as-is):
```lua
	for _, mark in _marks do
		local prop = propOf(mark)
		if prop and now >= prop.readyAt and answers(prop) then
```
Current code (edit P5, lines 265-268 in use):
```lua
	prop.readyAt = os.clock() + Prop.ReactCooldownSeconds
	if prop.kind == KIND.Cow then
		Sfx.playAt("CountryMoo", at)
		react(prop.model, KIND.Cow, root.Position)
```
Replacement code (paste as-is):
```lua
	prop.readyAt = os.clock() + Prop.ReactCooldownSeconds
	if prop.kind == KIND.Cow then
		if Balance.Audio[MOO_KEY] ~= nil then -- CountrysideLife's rule: no row, no sound, no word
			Sfx.playAt(MOO_KEY, at)
		end
		react(prop.model, KIND.Cow, root.Position)
```
Option (c), the cow's answer (Drop 5.1, or tonight on the Game Master's call; P1-P5 stay as they are with it). CountrysideLife, edit C1 (line 110):
```lua
local EXTRA_GAP_SHARE = 1 -- a key plays again 1 to 1 + this of its MinGapSeconds later
```
Replacement code (paste as-is):
```lua
local EXTRA_GAP_SHARE = 1 -- a key plays again 1 to 1 + this of its MinGapSeconds later
local COW = "Cow" -- the MoverKind Pat answers (Drop 5, A10)
```
CountrysideLife, edit C2 (line 868; the new function goes in front of this comment):
```lua
-- Every frame: the active movers and the flock, in one BulkMoveTo. A running moment keeps the
```
Replacement code (paste as-is):
```lua
-- Drop 5 (A10, prop 1; review 234b): a prop answers a tap. "Cow": the cow turns toward towards,
-- at most Prop.CowLookDegrees off its home heading, over the float token; it nods as it arrives,
-- looks Prop.CowLookSeconds, then grazes on (stepCow turns it home). A mover the ranking left
-- still animates until the next ranking. Other kinds do nothing yet (the pond's scatter and the
-- hat tip are Drop 5.1's); PropLife plays their sound and FX.
function CountrysideLife.react(model: Instance, kind: string, towards: Vector3)
	if kind ~= COW then
		return
	end
	for _, mover in _movers do
		local mine = mover.model == model or model:IsDescendantOf(mover.model)
		if mover.kind == COW and mover.alive and mine then
			local now = os.clock()
			local look = flat(mover.home:VectorToObjectSpace(towards - mover.position))
			local limit = math.rad(Balance.Prop.CowLookDegrees)
			mover.turnFrom = cowYaw(mover, now)
			mover.turnTo = if look.Magnitude > MIN_LOOK
				then math.clamp(yawOf(look), -limit, limit)
				else mover.turnFrom
			mover.turnAt = now
			mover.nextTurnAt = now + Balance.Prop.CowLookSeconds
			mover.dipAt = now + Motion.FloatSeconds
			mover.nextDipAt = mover.dipAt
				+ Country.CowBobSeconds
				+ between(Country.CowBobEverySeconds)
			mover.active = true
			return
		end
	end
end

-- Every frame: the active movers and the flock, in one BulkMoveTo. A running moment keeps the
```
Balance, edit C3 (after #5's B2; the two values are proposals for the experience-designer):
```lua
		SitClearMaxStuds = 3,
```
Replacement code (paste as-is):
```lua
		SitClearMaxStuds = 3,
		-- Pat (CountrysideLife.react, A10 prop 1): the cow turns toward the player at most
		-- CowLookDegrees off its home heading (over the float token), nods, and looks for
		-- CowLookSeconds before it grazes on (proposals; the experience-designer may change them)
		CowLookDegrees = 60,
		CowLookSeconds = 6,
```
Verify:
- (b) In play, within 12 studs of Workspace.Map.Countryside.Near.Animals.Cow_01, ActionGui.Bubble's Mode is never "Prop" for the cow, and the console has no "no row CountryMoo" line. Splash at the nest box still offers.
- (c) A rendered Pat: the cow eases round toward the character, within 60 degrees, nods after about 2.5 s, and grazes on after 6 s. The console stays clean.

#3 [MEDIUM]: the guess's reveal is a small float that can land on the weigh-off result card, not A7's calm notice card (the Game Master's question on 231c #2: yes, the one-hunk Notify.notice export is the right fix; code below)
Location: StarterPlayer.StarterPlayerScripts.Client.GuessStand:491-504 (playReveal; `Fx.float` at 495), StarterPlayer.StarterPlayerScripts.Client.Notify:154-157 (the local notice)   (mirror: StarterPlayer/StarterPlayerScripts/Client/GuessStand.luau:495)
Expected: A7: "A notice card for you alone: It weighed 402 lbs. You guessed 420: 18 lbs off. Very close!". Calm cards take turns: Notify.showNext waits for `ClientState.busy()` and `ContestCard.showing()`.
Actual:
- The sentence, about 60 characters, goes into Fx.float's pooled 260 x 44 px FloatText over the character (Fx:354-392). It rises and fades over Ui.NoticeSeconds (6 s), and its GoalDone or pennant sounds play at once.
- The reveal lands at a weigh-off round's end (FairRules.revealAt; GuessService's 1-s pass). That is the moment ContestCard shows the result card to entrants, and ContestCard holds no moment (234 #2), so the float and its chime fall on the weigh-off card.
Impact: the guess's payoff is hard to read on a phone and collides with the weigh-off result for every entrant. Nothing is lost: the stake and the punch card still carry it.
Fix: luau-scripter.
- Export Notify's existing calm card as Notify.notice (one hunk; it already takes an onShow), and call it from playReveal with the game's picture.
- When the stake does not flip, the reveal's sounds ride the card's onShow, so they play as the card shows.
- No new require: GuessStand already requires Notify, and Notify does not require GuessStand. FairCard's calmCardUp (234 #2) already waits for this card.
- Balance.Guess.RevealFloatStuds is then read by nobody: drop the row in 5.1.
Current code (edit N1, Notify header lines 20-21):
```lua
-- with Notify.register (step 3b's GuessStand and Ducklings), each handler in a pcall that is
-- reported once and never stops the others. Numbers only, validated as every row is.
```
Replacement code (paste as-is):
```lua
-- with Notify.register (step 3b's GuessStand and Ducklings), each handler in a pcall that is
-- reported once and never stops the others. Numbers only, validated as every row is. Notify.notice
-- queues another module's calm notice as its own are (GuessStand's reveal, A7; review 234b).
```
Current code (edit N2, Notify lines 154-157):
```lua
local function notice(text: string, image: string, onShow: ((GuiObject?) -> ())?)
	table.insert(_notices, { text = text, image = image, onShow = onShow })
	showNext()
end
```
Replacement code (paste as-is):
```lua
local function notice(text: string, image: string, onShow: ((GuiObject?) -> ())?)
	table.insert(_notices, { text = text, image = image, onShow = onShow })
	showNext()
end

-- Drop 5 (review 234b; A7): another module's calm notice, queued as Notify's own are (one card at a
-- time, never during a moment or over a weigh-off result card): GuessStand's reveal, for its
-- player alone; onShow runs as the card shows. Words and a picture only; it grants nothing.
function Notify.notice(text: string, image: string, onShow: ((GuiObject?) -> ())?)
	notice(text, image, onShow)
end
```
Current code (edit G4, GuessStand header lines 23-26):
```lua
--   true lbs, c the band 0..#GuessBands, d 1 when it punched today's card) plays once no moment
--   runs: its words float over the guesser for Ui.NoticeSeconds (this player's alone), and within
--   Guess.FlipWithinStuds of the stake its "?" folds and the true weight unfolds, counting up with
--   WeighTick; then PennantFlap and PennantBell for a pennant's band, or GoalDone for a punch.
```
Replacement code (paste as-is):
```lua
--   true lbs, c the band 0..#GuessBands, d 1 when it punched today's card) plays once no moment
--   runs: its words on Notify's calm notice card (this player's alone; A7), and, when it is the
--   guess this session sent on the pumpkin on show, within Guess.FlipWithinStuds of the stake
--   its "?" folds and the true weight unfolds, counting up with WeighTick; then PennantFlap and
--   PennantBell for a pennant's band, or GoalDone for a punch.
```
Current code (edit G5, GuessStand line 90):
```lua
local PENNANT_BAND = Content.FairGames[FairRules.gameIndex(GAME_ID)].marks[1] -- the first pennant
```
Replacement code (paste as-is):
```lua
local PENNANT_BAND = Content.FairGames[FairRules.gameIndex(GAME_ID)].marks[1] -- the first pennant
local GUESS_PORTRAIT = Content.FairGames[FairRules.gameIndex(GAME_ID)].portrait -- the notice's
```
Current code (edit G6, GuessStand lines 491-505, the function's head to `gui.Enabled = true`; the rest of playReveal is unchanged):
```lua
local function playReveal(reveal: Reveal)
	_revealed = reveal
	local root = ClientState.root()
	if root then
		Fx.float(root, revealWords(reveal), Balance.Ui.NoticeSeconds, Guess.RevealFloatStuds)
	end
	local stake = stakePart()
	local gui = _stakeGui
	local near = stake ~= nil and ClientState.flatDistance(stake.Position) <= Guess.FlipWithinStuds
	if gui == nil or not near or reveal.day ~= shownDay() then
		renderStake()
		revealSounds(reveal)
		return
	end
	gui.Enabled = true
```
Replacement code (paste as-is):
```lua
local function playReveal(reveal: Reveal)
	_revealed = reveal
	local stake = stakePart()
	local gui = _stakeGui
	local near = stake ~= nil and ClientState.flatDistance(stake.Position) <= Guess.FlipWithinStuds
	local flips = gui ~= nil and near and reveal.day == shownDay()
	-- A7: the calm notice card for this player alone, queued as Notify's own notices are (one card
	-- at a time, never during a moment or over the weigh-off result card); with no flip to end on,
	-- the reveal's sounds play as the card shows (review 234b)
	local onShow = if flips
		then nil
		else function()
			revealSounds(reveal)
		end
	Notify.notice(revealWords(reveal), ClientState.itemImage(GUESS_PORTRAIT), onShow)
	if gui == nil or not flips then
		renderStake()
		return
	end
	gui.Enabled = true
```
Verify (playtester):
1. Enter the weigh-off, guess, and stay away from the stake.
2. At the round's end, MomentGui.ContestCard shows its hold, then MomentGui.NoticeCard shows "It weighed ..." with the Game_guess portrait.
3. GoalDone or the pennant's flick plays as that card shows, not before.

#4 [MEDIUM]: A3's input map for the guess is half-built: no Enter or ButtonA to guess, no Left/Right, so a pad player may have no way to send a guess
Location: StarterPlayer.StarterPlayerScripts.Client.GuessStand:271-307 (onStepAction, bindSteps), 401-415 (begin, finish)   (mirror: StarterPlayer/StarterPlayerScripts/Client/GuessStand.luau:286, :295)
Expected: A3's input map: Guess "A/D or Left/Right ±10 lbs; Enter guesses"; gamepad "the left stick's X moves the weight; ButtonA guesses".   Actual: the step action binds A, D, DPadLeft, DPadRight and Thumbstick1. Nothing guesses from a key or a pad: the GuessButton answers Activated only. FairPlay binds Space and ButtonA for Round games only (FairPlay:842-862).
Impact: a keyboard player must reach for the mouse (minor). A gamepad player can move the weight but has no input that sends the guess, unless Roblox's GUI selection happens to reach the button. That selection is driven by the D-pad, which this step action sinks at High priority.
Fix: luau-scripter.
- Enter, KeypadEnter and ButtonA call sendGuess while the panel shows: bound in begin, unbound in finish.
- ButtonA is passed through while GuiService has a selected object, so a pad that is on a button presses that button.
- Left and Right join the steps.
- sendGuess's own guards already refuse a second send (a wiggle).
Current code (edit G7, header lines 12-14):
```lua
--   Guess.StartNotch (drag along the beam, A/D, the D-pad or the left stick; -10 and +10 held
--   repeat after Guess.RepeatDelaySeconds every Guess.RepeatEverySeconds), the lbs (a bump on
--   each change, UiTap every Guess.TickEveryLbs crossed), Guess and the how-to line.
```
Replacement code (paste as-is):
```lua
--   Guess.StartNotch (drag along the beam, A/D or Left/Right, the D-pad or the left stick;
--   -10 and +10 held repeat after Guess.RepeatDelaySeconds every Guess.RepeatEverySeconds), the
--   lbs (a bump on each change, UiTap every Guess.TickEveryLbs crossed), Guess (Enter or ButtonA
--   too: A3's input map) and the how-to line.
```
Current code (edit G8, lines 34-35):
```lua
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
```
Replacement code (paste as-is):
```lua
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
```
Current code (edit G9, line 83):
```lua
local STEP_ACTION = "GuessStand_Step"
```
Replacement code (paste as-is):
```lua
local STEP_ACTION = "GuessStand_Step"
local GUESS_ACTION = "GuessStand_Guess" -- Enter and ButtonA guess (A3's input map)
```
Current code (edit G10, lines 270-287, the function's head; the rest of onStepAction is unchanged):
```lua
-- A/D, the D-pad and the left stick (bound only while the panel shows, sunk at high priority).
local function onStepAction(
	_name: string,
	state: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	local key = input.KeyCode
	if key == Enum.KeyCode.Thumbstick1 then
		local x = input.Position.X
		if math.abs(x) >= Guess.StickDeadzone and state ~= Enum.UserInputState.End then
			startHold(if x > 0 then 1 else -1, STICK_SOURCE)
		else
			stopHold(STICK_SOURCE)
		end
		return Enum.ContextActionResult.Sink
	end
	local direction = if key == Enum.KeyCode.A or key == Enum.KeyCode.DPadLeft then -1 else 1
	if state == Enum.UserInputState.Begin then
```
Replacement code (paste as-is):
```lua
-- A/D, Left/Right, the D-pad and the left stick (bound only while the panel shows, sunk at high
-- priority).
local function onStepAction(
	_name: string,
	state: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	local key = input.KeyCode
	if key == Enum.KeyCode.Thumbstick1 then
		local x = input.Position.X
		if math.abs(x) >= Guess.StickDeadzone and state ~= Enum.UserInputState.End then
			startHold(if x > 0 then 1 else -1, STICK_SOURCE)
		else
			stopHold(STICK_SOURCE)
		end
		return Enum.ContextActionResult.Sink
	end
	local left = key == Enum.KeyCode.A or key == Enum.KeyCode.Left or key == Enum.KeyCode.DPadLeft
	local direction = if left then -1 else 1
	if state == Enum.UserInputState.Begin then
```
Current code (edit G11, lines 295-307, the whole function):
```lua
local function bindSteps()
	ContextActionService:BindActionAtPriority(
		STEP_ACTION,
		onStepAction,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.A,
		Enum.KeyCode.D,
		Enum.KeyCode.DPadLeft,
		Enum.KeyCode.DPadRight,
		Enum.KeyCode.Thumbstick1
	)
end
```
Replacement code (paste as-is):
```lua
local function bindSteps()
	ContextActionService:BindActionAtPriority(
		STEP_ACTION,
		onStepAction,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.A,
		Enum.KeyCode.D,
		Enum.KeyCode.Left,
		Enum.KeyCode.Right,
		Enum.KeyCode.DPadLeft,
		Enum.KeyCode.DPadRight,
		Enum.KeyCode.Thumbstick1
	)
end
```
Current code (edit G12, line 352; the new function goes in front of this comment, after #1's sendGuess):
```lua
-- The result card once the server took the guess (its words rewritten each second).
```
Replacement code (paste as-is):
```lua
-- Enter and ButtonA guess (A3's input map), bound only while the panel shows. A pad that is on
-- one of the panel's buttons (GuiService selection) keeps ButtonA for that button.
local function onGuessAction(
	_name: string,
	state: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	if input.KeyCode == Enum.KeyCode.ButtonA and GuiService.SelectedObject ~= nil then
		return Enum.ContextActionResult.Pass
	end
	if state == Enum.UserInputState.Begin then
		sendGuess()
	end
	return Enum.ContextActionResult.Sink
end

-- The result card once the server took the guess (its words rewritten each second).
```
Current code (edit G13, lines 401-408, the whole function):
```lua
local function begin(_round: Round)
	_live = true
	_sentAt, _sentNotch, _accepted = 0, 0, false
	_dragging, _dragInput, _hold = false, nil, nil
	setGuessButton(false)
	renderPanel()
	bindSteps()
end
```
Replacement code (paste as-is):
```lua
local function begin(_round: Round)
	_live = true
	_sentAt, _sentNotch, _accepted = 0, 0, false
	_dragging, _dragInput, _hold = false, nil, nil
	setGuessButton(false)
	renderPanel()
	bindSteps()
	ContextActionService:BindActionAtPriority(
		GUESS_ACTION,
		onGuessAction,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.Return,
		Enum.KeyCode.KeypadEnter,
		Enum.KeyCode.ButtonA
	)
end
```
Current code (edit G14, lines 410-415, the whole function):
```lua
local function finish(_round: Round)
	_live = false
	_sentAt, _accepted = 0, false
	_dragging, _dragInput, _hold = false, nil, nil
	ContextActionService:UnbindAction(STEP_ACTION)
end
```
Replacement code (paste as-is):
```lua
local function finish(_round: Round)
	_live = false
	_sentAt, _accepted = 0, false
	_dragging, _dragInput, _hold = false, nil, nil
	ContextActionService:UnbindAction(STEP_ACTION)
	ContextActionService:UnbindAction(GUESS_ACTION)
end
```
Verify (playtester): in the guess's mode, Left and Right step 10 lbs, and Enter sends one Fair_Guess (a second Enter wiggles the button). After Done, the A, D, Left, Right and Enter keys reach the game again: ContextActionService:GetAllBoundActionInfo has no GuessStand_Guess or GuessStand_Step.

#5 [MEDIUM]: the Sit bubble at the Mill Pond's four bench seats stands about 17 studs aside (half the two-bench union), not beside the seat
Location: StarterPlayer.StarterPlayerScripts.Client.PropLife:110-118 (halfWidth) and 148 (clearStuds); world/d5-23-pieces-b.luau:94-104 (HayBenches: `fuse("HayBenches", ...)`, "two benches 28 studs apart in one union", its four SitSpots parented to the union); StarterPlayer.StarterPlayerScripts.Client.ActionBubble:929-999 (place)   (mirror: StarterPlayer/StarterPlayerScripts/Client/PropLife.luau:148)
Expected: #95, as rebase 185 A10 words it: the bubble stands beside the cow, nest box or seat, never over it.   Actual: a seat's clearStuds is halfWidth(mark.Parent), the part the SitSpot is attached to. For the Mill Pond that part is one union of both benches (x 109..143; each bench is 6 long, at x 112 and 140), so clearStuds is about 17. ActionBubble.place pushes the bubble's near edge past the projection of 17 studs along the camera's right, then flips it to the other side or clamps it at the screen edge. The other 17 seats sit on single benches, stacks or blankets (2-3 studs: the scripter's sandbox read 3 for FieldBench1).
Impact: at the regatta's own spectator benches, the Sit bubble floats over the pond, over another seat, or at the screen's edge on a phone. It works, but it reads as belonging to nothing.
Fix: luau-scripter — cap a seat's clearStuds at a new Balance row, Prop.SitClearMaxStuds = 3. That is the tested single-bench value, so the 17 other seats do not change. Balance lands with or before PropLife, because propOf reads the row.
Current code (edit P6, PropLife header lines 10-12):
```lua
--   with the mark's ReactPrompt or SitPrompt as E. The offer's clearStuds is its prop's half-width
--   (the model's extents, read once), so the bubble stands beside the cow or seat, never over it
--   (buglist #95).
```
Replacement code (paste as-is):
```lua
--   with the mark's ReactPrompt or SitPrompt as E. The offer's clearStuds is its prop's half-width
--   (the model's extents, read once; a seat's at most Prop.SitClearMaxStuds, since one union can
--   hold two benches), so the bubble stands beside the cow or seat, never over it (buglist #95).
```
Current code (edit P7, PropLife line 148 in propOf):
```lua
			clearStuds = halfWidth(model),
```
Replacement code (paste as-is):
```lua
			clearStuds = if kind == KIND.Sit
				then math.min(halfWidth(model), Prop.SitClearMaxStuds)
				else halfWidth(model),
```
Current code (edit B1, Balance line 39):
```lua
-- seat's reach, lift, grace and walk in Prop (GuessStand, Ducklings and PropLife).
```
Replacement code (paste as-is):
```lua
-- seat's reach, lift, grace and walk in Prop (GuessStand, Ducklings and PropLife). Review 234b:
-- Prop.SitClearMaxStuds (a seat's bubble clearance, PropLife).
```
Current code (edit B2, Balance line 1014):
```lua
		SitWalkSeconds = 3,
```
Replacement code (paste as-is):
```lua
		SitWalkSeconds = 3,
		-- a seat's bubble stands at most SitClearMaxStuds past its mark (#95): one union can hold
		-- two benches (the Mill Pond's HayBenches), whose half-width is not one seat's
		SitClearMaxStuds = 3,
```
Verify (playtester, 844x390): stand at Workspace.Map.GlasshouseGarden.MillPond.HayBenches.SitSpot2. ActionGui.Bubble's Mode is "Prop", and the bubble's centre is within about 150 px of the seat's screen point, on the seat's side.

#6 [LOW]: other players' ducklings may hop nonstop (Drop 5.1 candidate; a three-line hunk, safe tonight)
Location: StarterPlayer.StarterPlayerScripts.Client.Ducklings:485 (stepTrail)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Ducklings.luau:485)
Expected: handoff 228b section 6: followers hop when their leader jumps.   Actual: `leader.airborne` reads Humanoid.FloorMaterial for every leader. FloorMaterial is the character owner's own reading and does not replicate, so for another player's humanoid this client sees its default (Air). Their followers then bounce twice a second, all the time.
Impact: cosmetic. Every parade but your own bounces nonstop.
Fix: luau-scripter — only the local player's line reads FloorMaterial.
Current code (edit D1, line 485):
```lua
	leader.airborne = humanoid ~= nil and humanoid.FloorMaterial == AIR
```
Replacement code (paste as-is):
```lua
	-- FloorMaterial is the owner's own (it does not replicate): only the local player's line hops
	leader.airborne = leader.player == localPlayer
		and humanoid ~= nil
		and humanoid.FloorMaterial == AIR
```
Not confirmed: a two-client play check (watch the other player's line while they stand still) shows whether it bounces today.

#7 [LOW]: the ducklings step onto the pond beside a finished rider, then jump back to the dock (Drop 5.1 candidate)
Location: StarterPlayer.StarterPlayerScripts.Client.Ducklings:479-502 (stepTrail), against ServerScriptService.Services.RegattaService:481-487 (record, then endRound at the finish)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Ducklings.luau:486)
Expected: handoff 6: the ducklings "wait at a game's edge" while the leader plays.   Actual: the wait is FairRound ~= "". The server ends the round at the finish, but Client.Regatta keeps the rider pinned on the boat until Done (the player's) or Idle (4 s after the last finish). The trail then jumps about 70 studs onto the water. The followers stand on the pond behind the boat until the release teleports the rider, and them, back to the dock.
Impact: cosmetic, only for a player who races with ducklings in tow.
Fix: luau-scripter (5.1) — in stepTrail, wait also while the leader is seated: `if (typeof(playing) == "string" and playing ~= "") or (humanoid ~= nil and humanoid.Sit) then` (the pin and PropLife's seats both set Sit). Check in two clients that another player's Sit reaches this client.

#8 [LOW]: the slower racers snap to the finish line when the race turns Done (Drop 5.1 candidate)
Location: StarterPlayer.StarterPlayerScripts.Client.Regatta:821-827 (targetOf), against ServerScriptService.Services.RegattaService:435-447 (endRace gives the racers still on the course their FinishDs at Done)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Regatta.luau:821)
Expected: the racers keep their published paces (A4).   Actual: targetOf checks `view.finishDs > 0` before the racer's pace, so a racer still paddling at Done is drawn at x 162 that frame. A solo player who finishes in 38 s sees Bert's boat (53 s) jump about 17 studs.
Impact: cosmetic, in the seconds after the signature finish.
Fix: luau-scripter (5.1; the experience-designer may prefer the snap) — a racer's boat follows its pace to the end. FairRules.racerProgress reaches the course exactly at the pace, so a racer needs no finishDs.
Current code (edit R1, lines 821-827):
```lua
	if view.finishDs > 0 then
		return Tuning.CourseStuds
	end
	local racer = racerOf(view)
	if racer then
		return FairRules.racerProgress(racer.paceSeconds, clock)
	end
```
Replacement code (paste as-is):
```lua
	local racer = racerOf(view)
	if racer then
		return FairRules.racerProgress(racer.paceSeconds, clock) -- to the end at its pace, no snap
	end
	if view.finishDs > 0 then
		return Tuning.CourseStuds
	end
```

#9 [LOW]: the dock board reads "Race any time" during the finale pause (Drop 5.1 candidate)
Location: StarterPlayer.StarterPlayerScripts.Client.Regatta:1338 (writeBoard)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Regatta.luau:1338)
Expected: A9: "signs and bubbles read 'After the Grand Weigh-Off'".   Actual: an Idle race in the pause shows DockIdle, while FairPlay offers nothing (paused) and the server refuses starts.
Impact: a misleading line for 30 minutes on Sat 28 Nov.
Fix: luau-scripter — LinePaused (already in Content.Copy) while FairPaused. A race already gathering or running keeps its lines.
Current code (edit R2, line 1338):
```lua
	local title, count = ClientState.copy("DockIdle"), ""
```
Replacement code (paste as-is):
```lua
	local paused = ClientState.fairShared().paused -- A9: no race starts in the finale's pause
	local title, count = ClientState.copy(if paused then "LinePaused" else "DockIdle"), ""
```

#10 [LOW]: in a solo race the result card shows over an empty pond (Drop 5.1 candidate, the experience-designer's call)
Location: ServerScriptService.Services.RegattaService:588-590 (Done to Idle after Regatta.DoneSeconds 4); Client.Regatta drawBoats 850-906 and pose 1209-1211; Client.FairPlay showResult 986-1035 (the card comes Fair.ResultAfterSeconds 3 after row 34, then counts for 0.6-1.2 s)   (mirror: ServerScriptService/Services/RegattaService.luau:588)
Expected: Signature moment 1: the finish, "then the result card", with the boats on the water.   Actual: 4 s after the last finish the lanes clear. The boats vanish, the pin releases the rider to the dock exit, and the race camera eases back to the dock, all while the card has been up about 1 s and is still counting.
Impact: cosmetic, on the ad's own moment. The Game Master's captures of the finish (its first 3 s) are not affected.
Fix: experience-designer, then luau-scripter (5.1). Either Regatta.DoneSeconds becomes at least Fair.ResultAfterSeconds + Motion.CountMaxSeconds + a beat (a server Balance row; it also delays Again), or the own boat stays drawn while the mode shows. No code tonight.

#11 [LOW]: a reveal that punches shows the punch card before its words (Drop 5.1 candidate)
Location: ServerScriptService.Services.GuessService:374-402 (recordResult sends rows 34, 33 and 31 inside it; row 35 comes after); StarterPlayer.StarterPlayerScripts.Client.FairCard notePunch (the punch moment starts at row 31)   (mirror: ServerScriptService/Services/GuessService.luau:395)
Expected: handoff 8: the reveal's notice first, then the punch.   Actual: FairCard plays "Punch! n of 3" with the guess's picture, then the reveal (a float today, the notice card after #3) waits for that moment to end.
Impact: the order reads backwards, though both beats still show.
Fix: architect or experience-designer (5.1). Either GuessService sends row 35 before recordResult's rows, or FairCard holds a guess's punch until GuessStand has played its reveal. No code tonight.

#12 [LOW]: the reveal rings PennantFlap and PennantBell for any band from Close up, even when no new pennant was won (Drop 5.1 candidate)
Location: StarterPlayer.StarterPlayerScripts.Client.GuessStand:482-489 (revealSounds)   (mirror: StarterPlayer/StarterPlayerScripts/Client/GuessStand.luau:485)
Expected: A2: a pennant pays once, and its sound marks a new one.   Actual: `reveal.band >= PENNANT_BAND` rings for a player who won that tier days ago.
Impact: cosmetic.
Fix: luau-scripter (5.1) — keep `ClientState.pennant("guess")` from the guess's acceptance, and ring only when the reveal raised it (or listen for row 33, as FairPlay does in a round).

#13 [LOW]: the type-level read: a probable Script Analysis warning at the parade's float
Location: StarterPlayer.StarterPlayerScripts.Client.Ducklings:436-437 (onHome)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Ducklings.luau:437)
Expected: --!strict clean.   Actual: FindFirstAncestorWhichIsA returns Instance? in the type definitions, and line 437 assigns it to `BasePart?`. It is a BasePart at run time. No other definite strict-mode error was found by eye in the four modules (see Not confirmed).
Impact: an analysis warning only.
Fix: luau-scripter — refine with IsA.
Current code (edit D2, line 437):
```lua
		local over: BasePart? = sign or ClientState.root()
```
Replacement code (paste as-is):
```lua
		local over: BasePart? = if sign and sign:IsA("BasePart") then sign else ClientState.root()
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (untouched). No in-scope script prompts a purchase or connects PurchaseFinished; PurchaseFinished appears only in MonetizationService (server).
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385 (grep `ProcessReceipt\s*=` over the 67 mirrored scripts).
- PolicyService: not applicable. Nothing is paid, random or traded. The guess's weight is fixed before guessing, is the same for everyone on the server, and every guess inside a band is paid. The regatta's places are never paid. The ducklings are found by distance on the server.
- Free text between players: none. The four modules create no TextBox; every label they write is a Content.Copy or Content.Text row filled with numbers, a crop name or a Copy key.
- Client-supplied amount/reward/position/outcome: none.
  - GuessStand's one site sends a notch, a whole 0..Guess.MaxNotch: the answer's index. GuessService computes the lbs and judges against its stored weight.
  - Regatta, Ducklings and PropLife send nothing. The regatta's strokes are FairPlay's intent-only Fair_Input(1, 0) (part 1).

VERIFIED CORRECT:
- Security:
  - GuessStand:342 `Remotes.Fair_Guess:FireServer(notch)` is the place's only Fair_Guess caller: a literal site the gate pairs with GuessService:643. The remote is found with FindFirstChild (152-156) and never waited for. setNotch (210-222) clamps and rounds the notch, and the send refuses while one is pending or canGuessNow is false.
  - GuessService.onGuess (417-466) re-checks everything: the rate limit, a whole notch, PatchIndex, canWrite, isOpen, paused, the window, one guess a day, and reach 16. The client never names a weight.
  - The true weight reaches the client only in row 35's b. onReveal validates it (a whole 0..Guess.MaxLbs), and the guesser alone sees it.
  - No client file reads Attr.GuessLbs, GuessTrueLbs or GuessBand, or the Mystery model; the one "GuessLbs" is the Copy key "{lbs} lbs". ClientState.guess() is day and revealAt only, so decision 83 holds.
  - Regatta draws only. The race, every stroke's judge (RegattaService.input on the server's stamp and gaps), progress, finish, place and DNF are the server's. The client's prediction, its place before row 34 and the ring's colour are display only.
  - The regatta's reachStuds 60 is a server reach for Fair_Start. The offer still needs Ui.PromptDistanceStuds (12), and a free race grants nothing. A standing root at Lane6Exit (93, 1.5, 127) is 55.04 studs from the StartPromptAnchor (93, 2.5, 72), so Again works from every exit.
- Publish safety (FairOpen absent or false): nothing new shows, nothing fires, nothing blocks.
  - Regatta.onRender returns at once (1410-1413) with `_pose` nil, so there is no pin. The cloned DockBoard stays Enabled false (writeBoard: `_open and race.published`). startable() is false, so FairPlay offers no race.
  - GuessStand's canGuessNow is false (no offer). The StakeGui clone stays off (stakeState NONE), and a reveal needs a row 35 the closed server never sends.
  - Ducklings.onSecond draws nothing (`shared.open and ducks.day > 0`) and clears everything on a close. PropLife offers nothing and stands a sitter up.
  - GrowerBeds writes the story only while FairOpen, and its first build writes "" (hidden). Hud's GoalDone skip applies to kind FairCard only.
  - There is no WaitForChild, :Wait() or task.wait in the four modules. FairClient requires them in pcall (optionalModule) and starts them in pcall (Regatta and GuessStand only once FairPlay started). It runs their steps only once they started (steps() keeps live[name]).
- Data: no DataStore call, saved value or grant in any in-scope script; schema-guard v4 (caffd607e8eae291) has 0 findings.
- Memory and lifecycle:
  - Regatta draws at most 6 boat models of 4 parts under Workspace.ClientFx.Games.Regatta, moved in one BulkMoveTo with reused arrays. A boat is released when its lane empties, when the camera is past Fair.RenderWithinStuds (250) of PondCentre with no round, or on a close; a look's FX attachment dies with its boat. `_strokes` is cleared per race and bounded by the finish (about 105 strokes at most). `_motion` is fixed at 6, and ClientState.on is connected once.
  - GuessStand makes seven connections at init, on persistent objects (GameGui is ResetOnSpawn false; UserInputService). Its ContextActionService bindings live from begin to finish, and FairPlay calls finish on every end, a respawn included.
  - Ducklings keys `_leaders` by Player, prunes it on PlayerRemoving and each second, and limits it to players within Fair.ParadeWithinStuds (150). A leader's trail holds at most 14 points. `_homeShown` and `_paraded` are per day and mask, cleared on a day change and a close. At most 5 hidden ducklings, each with its peep.
  - PropLife's `_props` and `_hatAt` key static marks and movers (StreamingEnabled false). The seat pin ends on a jump, a move after the grace, a respawn (the new humanoid's Sit is false) and a close.
- The pin and release, against RegattaService's backup pivot: they agree, whoever moves first.
  - pose() is non-nil only while the own lane is in a race. Once RaceState is Idle, ownLane is 0 and `_pose` is nil, so FairPlay.renderPin releases the rider onto exitPoint(): the lane's Lane<k>Exit, `state.lane` kept from the last frame.
  - RegattaService.releaseRiders pivots at the same Idle step, and only a rider still on its lane's water more than 20 studs from that exit. Its target is the same: Lane<k>Exit, lifted HipHeight + half the root, facing the land. The client's `at - _forward` equals the server's `target - course`.
  - A pivot that lands while the client still pins for a frame is overridden by the pin, then by the same release.
  - Done, x, the result timeout and the fair closing all release through FairPlay.endMode, which calls release before finish, so exitPoint still has `_round`. On a respawn the new character stands where it spawned (mode.pinned false), and the server does not move it, because it is off the water. A rider who walked off is never moved.
- Cross-system:
  - Regatta's 12 handlers and GuessStand's Local game match FairPlay.Handlers.
  - Notify.register's GuessReveal, DuckFound and DucksHome are REGISTRABLE. Their layouts match GuessService.notify (35: guess lbs, true lbs, band, punched) and DucklingService.notify (36: duckling, count found; 37: home count, parade). Row 37's repeat is idempotent (day:mask keys).
  - The Mill Pond's attribute names come through Content.Attributes and equal RegattaService.publish's.
  - Every Copy key the modules name exists, as do Text.MarkSeconds and NestCount. Every Balance key read exists, and every Audio row played exists except CountryMoo (#2).
  - Tags come from Content.Tags (DuckSpot, DuckHome, GameSign, PropReaction, SitSpot, CountryMover), as world/d5-23 attaches them. The cows' ReactAnchor is on Cow_<n>.Body, the pond's on NestBox.Box.
  - The hunks:
    - Content: reachStuds 60 and Copy.GuessSent.
    - Balance: 14 new rows, all read.
    - Hud: the GoalDone skip, so a full card chimes once (231a #3).
    - GrowerBeds: the StoryLabel, whose six GrowerStory* keys exist (217 F1, 231a #5).
    - FairCardService's and FairCard's diffs equal 230c LOW #2's and 234 #2's predicted bytes (39,498 B, djb2 2852232710; 36,987 B, djb2 4151021252). So 231c #4's "+91 B" is the Game Master's 230c fix.
- Conventions: --!strict on line 1 of all four modules; task.* only; Instance.new, then Name, then Parent (the Regatta and Ducklings folders, the PlaceLabel PopScale, the clones). Every tunable read is a Balance row. The modules' literals are named, commented handoff visuals and protocol facts.
- Not confirmed (a static read cannot see these; each is a playtest step):
  - Script Analysis (the MCP cannot read it). By eye, no definite strict-mode error beyond #13; `(CountrysideLife :: any).react` is a deliberate dynamic lookup.
  - The rider's seat height and sit pose (231b #2; rootAboveHips per avatar), and PropLife's SitRootLiftStuds 1.5 on a bench, a stack and a blanket.
  - The steelyard drag's x on a notched phone (CoreUISafeInsets; 231c #5).
  - #6's bounce and #7's Sit replication, in two clients.
  - Again from a far lane right at Idle. FairPlay.tryAgain runs once a second, and its Fair_Start may reach the server before the release's new position replicates; the server would then refuse it, FairPlay ends the mode after 2 s, and the player walks to the start. Press Again five times from lane 6; if any is refused, the fix is a short wait after the release before tryAgain sends (5.1).
  - The DockBoard under the HUD row at 844x390 and 667x375 (rebase 185 A4; Test 5), and DuckPeep's and the count float's legibility.
  - Carried from 231b and 231c, not renumbered, each the experience-designer's call: the race camera follows the own boat (231b #3); the bubble's gathering line has no boat count (#4); "6 boats ready" counts the racers (#5); the racers make no splash (#8); there is no Guess offer after a guess (231c #3).

WAITING ON AIDEN:
- None. No product, price, paid random item, trade or live change. Hiding Pat until 5.1 (#2 (b)) is the Game Master's scope call, not one of Aiden's gates.

FIX ORDER:
1. One install. Balance (B1, B2; C3 too if #2 (c) is taken) and Notify (N1, N2) come first: PropLife reads Prop.SitClearMaxStuds in propOf, and GuessStand calls Notify.notice at its first reveal.
2. GuessStand: #1 (G1-G3), #3 (G4-G6), #4 (G7-G14). The edits touch separate text and can go in any order; G12 goes after #1's G2, in front of the showGuessed comment.
3. PropLife: #2 (b) (P1-P5) and #5 (P6, P7). With (c), add C1 and C2 to CountrysideLife; P1-P5 stay.
4. The LOW hunks (D1, D2, R1, R2) only if the Game Master takes them tonight; the rest are 5.1.

Predicted results, built and gated on a scratch copy of the mirror (Source-split line counts, LF):

| Script | Bytes | Lines | djb2 |
|---|---|---|---|
| GuessStand | 26,755 | 772 | 1798617500 |
| Notify | 15,593 | 409 | 1179119621 |
| PropLife | 11,960 | 353 | 1618228221 |
| Balance | 49,200 | 1,025 | 1123906353 |
| Balance with C3 | 49,509 | 1,030 | 3265627825 |
| CountrysideLife with (c) | 35,338 | 941 | 293296783 |
| Ducklings with D1 and D2 | 21,857 | 672 | 3770792032 |
| Regatta with R1 and R2 | 51,075 | 1,489 | 2878762132 |

The mirror's djb2 sum would be 139,796,130,872 for tonight's set, 140,712,251,767 with (c), 144,947,840,782 with the LOW hunks, and 145,863,961,677 with both.

Byte-exact copies are in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\r234b\:
- tools\edits.py holds every edit by id (`python -I edits.py apply <copy of the game folder> <ids>`).
- fix\src-mirror\ is tonight's set; fix_c\, fix_lows\ and fix_all\ add the options.

Then the mirror, mirror-gate (expect 0 findings), and a FOCUSED re-check of GuessStand, Notify, PropLife and Balance (and CountrysideLife with (c)).

VERDICT: NEEDS FIXES