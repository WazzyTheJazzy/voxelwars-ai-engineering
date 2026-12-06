=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", compressed into tonight (Aiden: "compress everything into tonight"), core games first (decision 81): the client lens, part 1 (step 3a's client core)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/234-luau-reviewer-drop5-client-core.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A1, A3, A11, A12, Scripts Detail, Data Flow, UI Brief, GM decisions 1-83); reports/v2/185 (wins where it differs); reports/v2/228b (the experience handoff); reports/v2/231a (this code: its SHELL API, ISSUES and recorded rulings)
Task: first review of step 3a at mirror commit 0fba586 (= Studio): NEW Client.FairCard (1,042 lines) and Client.FairPlay (1,750), and the step-3a hunks in ActionBubble, ClientState, FolkTalk, GoalPicker, Hud, RibbonsPage, Notify, Sfx, FairClient, Balance and Content (git diff 879ec5c)
Scope: MEDIUM — 5 scripts read in full (3,776 lines: FairPlay 1,750, FairCard 1,042, FairClient 509, Sfx 255, RibbonsPage 220), the other 8 by every step-3a hunk plus the functions each hunk calls or is called by; 18 integration points checked (FairRoundService's three handlers, FairCardService.announce's row order, RegattaService's finish, GuessService:641-646, ContestCard's show/leave/Section.Moment rule, Notify.showNext, Satchel's panel rule, WeighIn's camera and stepAside, Trail.faceAllowed, PatchView's spawn camera, FairLife's greet and line API, Fx and FairRules signatures, FolkRules.lineContext, Hud.stepAside/stepBack/renderChip, ActionBubble's focus, prompts and init, the Studio GUI and world instances, the Config keys); out of scope: Client.Regatta, GuessStand, Ducklings and PropLife (step 3b, part 2), the server (230, 230b; 230c re-checks 2c), Config.Portraits (the Game Master's)
Completeness: every script read in full was read to its last line, counts matched (FairPlay 1,750, FairCard 1,042, FairClient 509, Sfx 255, RibbonsPage 220); in the 8 hunk-reviewed scripts every step-3a hunk was read with its context. A read-only Edit chunk recomputed Studio: 63 scripts, djb2 sum 135,017,438,503 (= the mirror at 0fba586, written 2026-10-25T21:33:15Z), the 13 at 231a's bytes and hashes, all --!strict on line 1.
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 1 received (1 blocking)
- R1 ServerScriptService/Services/GuessService.luau:643 — FIX → issue #1. A real orphan, not an alias: script_grep "Fair_Guess" finds the handler (GuessService:642-643, bound through a by-name table that remote-audit pairs), Balance:78's cooldown, Main:54's REQUIRED_REMOTES, Content comments, and no client FireServer site. Judged as sequencing, as the Game Master asked: the caller is step 3b's GuessStand, and nothing in step 3a changes. The other three Fair_* handlers are paired by FairPlay:379, 387 and 395 (script_grep `Fair_%a+:FireServer%(`).

ISSUES: 6 (CRITICAL 0, HIGH 1, MEDIUM 1, LOW 4)

#1 [HIGH]: Fair_Guess has no client caller until step 3b's GuessStand (R1, sequencing)
Location: ServerScriptService.Services.GuessService:641-646   (mirror: ServerScriptService/Services/GuessService.luau:643)
Expected: every server handler has a literal client FireServer site in the same build (R1; Data Flow: "Literal FireServer sites: 15, one per C→S remote (FairPlay 3, GuessStand 1, ...)").   Actual: no client file fires Fair_Guess; GuessStand is not written yet.
Impact: none for live players: Fair.LiveEnabled is false, so FairCardService.isOpen() is false and onGuess refuses every call. In Studio nobody can guess yet. mirror-gate fails on this one finding until 3b lands, so the cycle cannot pass step 5's gate before then.
Fix: luau-scripter (step 3b) — Client.GuessStand fires Fair_Guess from one literal site, found without waiting as FairPlay finds its three, with the steelyard's whole notch as its only argument. Keep the server binding exactly as it is: do not delete or alias it. No step-3a change.
Current code:
```lua
	if guessRemote and guessRemote:IsA("RemoteEvent") then
		local Remotes = { Fair_Guess = guessRemote } -- by name, so remote-audit pairs it with its caller
		Remotes.Fair_Guess.OnServerEvent:Connect(onGuess)
	else
		table.insert(problems, "ReplicatedStorage.Remotes.Fair_Guess is missing")
	end
```
Replacement code (the server stays as it is; this is the new site for step 3b's Client.GuessStand, which already requires ClientState and has ReplicatedStorage; StyLua 2.5.2 --check clean and Selene 0.29.0 0/0/0 with the game's configs on a scratch module; remote-audit's RE_CLIENT_FIRE takes `Remotes.Fair_Guess` and pairs its leaf with GuessService:643):
```lua
-- Fair_Guess(notch): the intent to guess, the steelyard's notch, a whole 0..Guess.MaxNotch
-- (GuessService judges it). Found without waiting, as FairPlay finds its three: no remote, no send.
local function sendGuess(notch: number): boolean
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote: RemoteEvent? = ClientState.find(folder, "Fair_Guess", "RemoteEvent")
	if remote == nil then
		return false
	end
	local Remotes = { Fair_Guess = remote } -- by name: remote-audit pairs it with GuessService:643
	Remotes.Fair_Guess:FireServer(notch)
	return true
end
```

#2 [MEDIUM]: the punch moment sends a waiting weigh-off result card off unseen
Location: StarterPlayer.StarterPlayerScripts.Client.FairCard:671-691 (playNext), with 131-132 (locals), 649 and 959-984 (init)   (mirror: StarterPlayer/StarterPlayerScripts/Client/FairCard.luau:672)
Expected: A3: "A weigh-off result card already waits for ClientState.busy(), so it shows after Done; it never drops for a round." Calm cards take turns: Notify's notices wait for the weigh-off card (Notify.showNext: `ContestCard.showing()`), and the weigh-off card waits for a notice (ContestCard.tryShow: `notice.Visible`).   Actual: playNext checks only ClientState.busy(). ContestCard holds no moment while its card shows, and its Section.Moment rule (ContestCard:787-792) sends the card off as soon as any moment begins: `leave(_showToken, true)`. Only a profile's first weigh-off resumes after that. After a round that punched, the weigh-off result and the punch both wait for the lock. When the lock frees, 0.5 s after Done, the Section.Moment flush runs ContestCard's handler first (its init is registered earlier in FairClient), and that shows the result card. FairCard.playNext runs next in the same flush and begins "Punch". The next flush sends the result card off one frame after it appeared. The same happens when row 31 arrives during the 4 s a weigh-off card holds (a duck parade's punch), because notePunch calls playNext at once. The two cards also share the left of the screen. MomentGui.ContestCard sits at (0.065, 0.305), size 0.45 x 0.104 before its aspect and size constraints. CardGui.Punch sits at (0.019, 0.187), size 0.40 x 0.27. Both have AnchorPoint (0, 0).
Impact: a player who entered the weigh-off and raced across its end loses the place card ("2nd place!", its mini podium and hold). The coins and the rosette still fly and the marker still shows the place. My estimate is about one first race of the day in ten for players with an entry (a weigh-off every 10 minutes against a race of about a minute). This breaks A3's promise.
Fix: luau-scripter — playNext also waits while MomentGui's ContestCard or NoticeCard is on screen. Make the four exact-string edits below, in order. FairCard.onSecond already retries playNext every second, so the punch plays within a second of the card leaving. This adds no new require: it is ContestCard's own way of seeing Notify's card. After the edits FairCard is 36,987 B, 1,063 lines (Source split), djb2 4151021252. The edited copy passed StyLua 2.5.2 --check and Selene 0.29.0 (0/0/0) with the game's configs (scratch copy of the mirror's bytes, which equal Studio's: 36,143 B, djb2 3420346858).
Current code (edit 1 of 4, lines 131-132):
```lua
local _signs: { [string]: BasePart } = {}
local _areaOf: { [number]: string } = {}
```
Replacement code (paste as-is):
```lua
local _signs: { [string]: BasePart } = {}
local _areaOf: { [number]: string } = {}
local _calmCards: { GuiObject } = {} -- MomentGui's ContestCard and NoticeCard (FairCard.init)
```
Current code (edit 2 of 4, line 649):
```lua
local playNext: () -> ()
```
Replacement code (paste as-is):
```lua
-- Review 234 #2: a calm card on screen (the weigh-off result, a notice: MomentGui draws them over
-- this corner) keeps the punch waiting, as they wait for the moment lock. A moment begun under
-- the weigh-off result sends that card off unseen (ContestCard's Section.Moment rule), so a
-- result that waited through a round would drop for the round's punch (A3).
local function calmCardUp(): boolean
	for _, card in _calmCards do
		if card.Visible then
			return true
		end
	end
	return false
end

local playNext: () -> ()
```
Current code (edit 3 of 4, lines 671-674):
```lua
function playNext()
	if _playing ~= nil or #_queue == 0 or not _open or ClientState.busy() then
		return
	end
```
Replacement code (paste as-is):
```lua
function playNext()
	if _playing ~= nil or #_queue == 0 or not _open or ClientState.busy() or calmCardUp() then
		return
	end
```
Current code (edit 4 of 4, in FairCard.init, lines 982-984):
```lua
	panel.Visible = false
	resetPunch()
	ClientState.setHook(panel, Attr.CardOpen, false)
```
Replacement code (paste as-is):
```lua
	local momentGui = ClientState.guis().MomentGui
	for _, name in { "ContestCard", "NoticeCard" } do
		local card: GuiObject? = ClientState.find(momentGui, name, "GuiObject")
		if card then
			table.insert(_calmCards, card)
		end
	end
	panel.Visible = false
	resetPunch()
	ClientState.setHook(panel, Attr.CardOpen, false)
```
Verify (playtester): in a Studio play session, enter a weigh-off, start the regatta before the weigh-off ends, finish (the day's first race), then press Done. MomentGui.ContestCard should hold its CardHoldSeconds (4 s). CardGui.Punch's PunchKind should turn "Punch" only after ContestCard.Visible turns false.

#3 [LOW]: Leave and the result's punch line never pop, because neither carries a PopScale (Drop 5.1 candidate)
Location: StarterPlayer.StarterPlayerScripts.Client.FairPlay:1659 and :916; StarterGui.GameGui.LeaveButton (children: PressScale, UIAspectRatioConstraint, UISizeConstraint, Shadow, Face, Cross) and StarterGui.GameGui.Result.PunchLine (only a UITextSizeConstraint)
Expected: handoff 228b 2.1 and 8: "BigButton and Leave pop in"; 2.6: PunchLine "pop with PunchClack".   Actual: `ClientState.find(leaveButton, "PopScale", "UIScale")` and the PunchLine's find both return nil. Leave appears and goes with no motion, and the punch line shows without its pop. PunchClack still plays.
Impact: cosmetic.
Fix: ui-designer (step 4b, or Drop 5.1) — add a UIScale named PopScale (Scale 1) under GameGui.LeaveButton and under GameGui.Result.PunchLine. The code already looks for both. No script change.

#4 [LOW]: HostFeatured's "first day" before the rotation's anchor (Drop 5.1 candidate)
Location: StarterPlayer.StarterPlayerScripts.Client.FairCard:752-756 (featuredFirstDay)
Expected: A9 and 185 A1: once per visit, on the featured game's first day.   Actual: before Fri 6 Nov 16:00 UTC the grid's Friday boundaries still count as turns. So the host says "Pumpkin Regatta counts double on your Fair Card this week!" on Fri 30 Oct, when nothing turned, and never on release day, when the Regatta's double week really starts. The line is true whenever it plays.
Impact: cosmetic. The release day goes without the line.
Fix: luau-scripter (Drop 5.1), once the experience-designer picks one of two one-line changes at the top of featuredFirstDay. Either `if t < rotation.anchor then return false end` (no line before the first turn), or `if t < rotation.anchor then return true end` (the Regatta's line once a visit until the anchor, release day included; `_featuredSaid` already limits it to once a visit).

#5 [LOW]: a rebuilt card puts the featured game's second hole last, not beside its first (Drop 5.1 candidate)
Location: StarterPlayer.StarterPlayerScripts.Client.FairCard:239-242 (fillHoles)
Expected: handoff 228b 3.1: "on join build the list from its set bits in Content order (the featured game twice, side by side)".   Actual: the spare hole is appended at the end, so a featured Guess with the ducks reads [guess, ducks, guess]. This happens only at a join or a new day's rebuild. Live punches append in punch order, which is correct.
Impact: cosmetic, the pictures' order only.
Fix: luau-scripter (Drop 5.1) — in the loop at 240-242, replace `table.insert(_holeGames, spare)` with `local at = table.find(_holeGames, spare)` and `table.insert(_holeGames, if at then at + 1 else #_holeGames + 1, spare)`.

#6 [LOW]: the two optional GUI waits run one after the other, so the client can start 20 s late, not 10 (Drop 5.1 candidate)
Location: StarterPlayer.StarterPlayerScripts.FairClient:118-125, 133-134
Expected: rebase 185 FairClient: "FairClient waits 10 s and goes on without them".   Actual: each optionalGui call waits up to Ui.OptionalGuiWaitSeconds. GameGui and CardGui arrive in one batch with the other StarterGui copies, so the two would only ever be missing together, and the client would then hold for 20 s before any module starts. Both ship today, so there is no impact now. This is a safety margin for a bad build.
Fix: luau-scripter (Drop 5.1) — share one deadline. Add `local optionalUntil: number? = nil` above optionalGui. Inside it, set `optionalUntil = optionalUntil or os.clock() + Balance.Ui.OptionalGuiWaitSeconds`, then wait `math.max(0, optionalUntil - os.clock())`.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (untouched). No in-scope script prompts a purchase or connects a PurchaseFinished signal. script_grep "PurchaseFinished" finds only MonetizationService's server-side PromptGamePassPurchaseFinished (9, 188, 386).
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385 (script_grep `ProcessReceipt%s*=`)
- PolicyService: not applicable. Nothing is paid, random or traded: the full card's prize is free, printed before play and the same for everyone that day (FairRules.prizeFor).
- Free text between players: none. The place has no TextBox (search_game_tree finds only Studio's own MaterialPicker plugin GUI). The 18 new Copy rows are fixed strings; FolkTalk's fair lines are fixed Content.Lines rows.
- Client-supplied amount/reward/position/outcome: none. Every handler takes intent or an index: Fair_Start(gameIndex, 0), Fair_Input(1 = Stroke, 0) and Fair_Leave(). Every result, place, pennant, best, punch and prize comes from the server (rows 31-34 and the Card*/Pennant_*/Best_* attributes). The ring's colour, the count-up and "Best today" are display only.

VERIFIED CORRECT:
- Security:
  - FairPlay's three literal sites (379, 387, 395) match FairRoundService (onStart: RateLimiter, wholeInRange 1..#FairGames and 0..OPTION_MAX, the row enabled and Round, PatchIndex, canWrite, isOpen, paused, one round, reach, canStart; onInput: kind 1..#FairInputs, value 0..maxValue, the round takes the kind, server time; onLeave: always allowed).
  - Strokes are throttled client-side at RemoteCooldowns.Fair_Input (0.08 s) and only while Playing; no stroke before GO.
  - The Fair_* remotes are found with FindFirstChild and cached (FairPlay:358-371). ClientState.Remotes and FairClient's REMOTE_NAMES are still the ten shipped remotes, so 230 #1 and decision 83 hold: no client waits for a Fair_* remote.
- Publish safety (FairOpen absent or false):
  - GameGui and CardGui ship Enabled false with ResetOnSpawn false, all children hidden. FairPlay.setOpen and FairCard.onShared enable them only on `FairOpen == true`, and FairPlay.offer() returns nil while closed.
  - Both StartPrompts ship Enabled false, Style Custom, MaxActivationDistance 12, and ActionBubble.setPrompts enables only the focused offer's prompt.
  - GameButton and PropButton exist in ActionGui.Bubble.Buttons, so init's need() loop passes. LookButton and CheerButton are absent and listed in no table.
  - FairClient's two new GUI waits are bounded. Every new module-scope read resolves: 123 Attr keys all inside Content.Attributes; every Copy key the new code names, literal or chosen by a branch (44 checked, Place1-6 included), present with matching placeholders; Portraits keys FairCard/Coin/Game_*; every Balance key. FairRules has no load-time assert.
  - RibbonsPage's Rest* attributes equal today's positions and sizes, and BestTitle and ContestTitle stay visible. With no card source showing, GoalPicker picks exactly as today (TIE_ORDER keeps Index after the rest). Talk-only bubbles rank as before (rank 4, then the nearer). FolkTalk's fair lines stay off (lineContext with fair false). Notify's new rows never arrive.
- Data: no DataStore call, no saved value and no grant in any in-scope script. schema-guard v4 shows 0 findings.
- Memory and lifecycle:
  - Every new connection is made once at init on objects that outlive a respawn (every ScreenGui has ResetOnSpawn false). CAS bindings exist only inside a mode and are unbound in endMode on every exit: Done, Leave, the result timeout, an orphaned round, the fair closing, and a respawn (endMode immediate, which also covers a respawn during the camera's ease).
  - The moment locks are ended on every path: FairRound in finishEnd; Punch in finishPunch after a pcall'd runPunch, or in cancelPunch.
  - Hud.stepAside and stepBack are paired inside the FairRound moment, and WeighIn cannot start one during it (chooseFocus returns -1 while busy; onTap returns while busy).
  - Per-frame work happens only in a mode (FairPlay.onRender returns at once otherwise) and in the bubble's scan of two marks. `_left` is pruned each second. `_starts` is bounded (StreamingEnabled false, 2 marks). The queues are bounded by the day's punches.
  - The camera is Scriptable only inside a mode and back to Custom in finishEnd. Trail.faceAllowed and PatchView's spawn view act only on a Custom camera.
- Cross-system:
  - The require graph is acyclic: GoalPicker and RibbonsPage require neither new module (setCardSource and setCompactCard); FairCard requires GoalPicker, RibbonsPage, FairLife, Trail, Fx and Sfx, never Hud; FairPlay requires ActionBubble and Hud; nothing new requires Notify (185 #4 holds).
  - Notify's routing matches FairCardService.announce: publishCard first, then rows 34, 33 per pennant, 31 and 32. RegattaService records before endRound, so a result is pending before FairRound clears.
  - Notify.register accepts only GuessReveal, DuckFound and DucksHome (Content.Messages rows 35-37, text "") and runs each handler in a pcall that warns once per row.
  - The Fx, Trail and FairLife signatures match (ROLE_HOST "Host"; HostFairGames and HostFeatured are in Content.Lines with {game}).
  - Studio has every GUI name the code wires:
    - GameGui: Panel with Portrait, Title, Line, Aspect, Bounds, Regatta and Guess, each layout with its Panel* attributes; BigButton with PopScale, Label, Face, Ring and Stroke (FromScale 1.45, ToScale 1, the three colours); Result's labels, Again and Done with Label, and Pennant with Flag and Star1-3 PopScale.
    - CardGui: Panel with Holes 1-3 (Picture, Empty), Prize, the Games tiles (Tick, Featured, StatusLabel, Pennants P1-3, ShowMe, the ducks' Areas) and CloseButton; Punch with Holes, Title, Line, Glow, Crumbs Bit1-6 and From/HomePosition.
  - The GameSign parts (RegattaSign, GuessSign, NestBox.Box) carry their GameId. Both GameStart marks have a GameCamera sibling. Bubble.OfferRank is { Game 1, Prop 3, Talk 4 }.
- Conventions:
  - All 13 texts start with --!strict and use task.* only. FairCard and FairPlay contain no wait(, spawn(, delay(, loadstring or TODO. FairPlay's Studio-only FairTest sets Name before Parent. The new Balance rows are commented.
  - Every wired button has a UISizeConstraint MinSize of 44 px or more (BigButton 96; LeaveButton, Again, Done, the Guess controls, CloseButton, ShowMe, OpenButton, GameButton and PropButton 44), and every label in GameGui and CardGui has a MinTextSize of 14 or more.
- Not confirmed:
  - Runtime: no play session (the task allows Edit only). This covers the round's camera ease, pin and release; the punch and full-card moments; and #2's fix. The playtester's Test 8 and the walkthrough show them.
  - The moments at 844x390 and 667x375, which the designer's v2-d5-98 check measured: Test 5's frames decide.
  - Script Analysis (231a #7). By eye I found no definite strict-mode error. The dynamic requires at FairPlay:411 (`require(module)` on the PlayerModule) and FairClient:176 (`pcall(require, found)`) may show as unknown requires; both run inside a pcall.
  - The up-to-2-s start window (`_starting`): a punch card or a weigh-off card that appears inside it can share the screen with the round's start. The weigh-off card is then sent off, as a weigh-in sends it off. This is a playtest note, not an issue.
  - Carried from 231a, not renumbered here: #2 MEDIUM, Again from lanes 4-6 refused by the 30-stud reach (the Game Master's pick is needed before 3b writes Regatta.canStart; Content's regatta reachStuds 60 is the smallest change, and it is a server-side row); #3 GoalDone plays twice on a full card; #4 the purse counts at commit; #5 the grower sign's StoryLabel; #8 the ear check.

WAITING ON AIDEN:
- None

FIX ORDER: #2 now, in step 3a's FairCard (independent of 3b; a FOCUSED re-check of FairCard follows). #1 closes with step 3b's GuessStand and is checked in part 2. The Game Master's pick on 231a #2 should be made before 3b writes Regatta.canStart. #3 goes with step 4b's UI polish if convenient, otherwise Drop 5.1. #4, #5 and #6 are Drop 5.1 candidates.

VERDICT: NEEDS FIXES
