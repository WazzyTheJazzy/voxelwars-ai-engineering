I've added the sign finding as #1 [HIGH] and renumbered the rest; the full updated report is below.

**The sign fix:** I recommend neither tested fix as given. Put the sign template's own PixelsPerStud (80) back inside `setScale`, straight after its `ScaleTo` call, which is the only one in GrowerBeds. The Sign stays where the walkthrough reads it (`Grower_<id>.Sign`).
- **Not 133.3:** the server's own bed sign also uses PixelsPerStud 80. At 133.3 the grower's sign text renders at 60% of that size, so it no longer matches the player's sign beside it.
- **80 already fits:** using the world-builder's own measurements, the labels at 80 are 439.9, 133.8 and 439.9 px wide. The text needs 396-425, 132 and 360-378 px.
- **Moving the Sign onto the BedSign:** this also works. But it puts a client-only GUI inside a server-owned map part and changes the path the walkthrough and Test 5 read. It also needs its own cleanup code. That is more change for the same result.

**Why HIGH rather than your MEDIUM:** from about a week after the opening, every grower sign is cut off on every render. That includes the "Fair grower" mark, which tells players a giant is not another player's.

The verdict stays NEEDS FIXES: 1 HIGH, 4 MEDIUM, 4 LOW. Decision 17 also needs the new Field and Finale picture ids written into Config.Portraits; at 47ca2d0 it still has the Medal_Champion stand-in for Finale and the old Field frame.

=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", review of build steps 1 and 2 (the MUSTs M1-M5, client lens)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/147-luau-reviewer-drop4-1.md (not written by me; the Game Master files this message)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (read whole, Game Master decisions 1-17 included; 17 read for this update)
Task: The prompt had no `Task:` line; I took the task from its Cycle and Scope lines. First review of Drop 4.1 M1-M5 at mirror 47ca2d0: 13 scripts changed since 913f539 (6 new, 7 modified), with every server script required unchanged. Updated at the Game Master's request with report 148 #16 (decision 17); the snapshot is still 47ca2d0.
Scope: FULL for the change set — 8 scripts read in full (6,550 lines) plus the 4.1 hunks and context of the other 5 (Balance +95, Content +915, Portraits +17, PatchView, WeighIn); 14 integration points checked (ClientState moments, busy, contest and prize; Podium hop and call; WeighIn cheer and watch; SeasonService tend, missed days, renderPrize, fieldOpen, onFace and faceAt; SeasonCalendar; ContestRound; SeasonPage; Fx; Products; MonetizationService; every busy() reader). Out of scope: the 40 unchanged scripts beyond those points (`git diff 913f539 47ca2d0` on ServerScriptService and ServerStorage is empty, so all 16 server scripts are byte-identical), the S1-S6 SHOULDs (not built), the world proofs and the visuals (world-builder, ui-designer).
Completeness: Every in-scope script was read to its last line, and the line counts equal the manifest (LoadingScreen 1224, FairShowcase 492, FolkRules 966, GrowerBeds 562, FairFolk 1533, FolkTalk 371, FairClient 373, FairLife 1029). Studio equals the mirror: an Edit read of all 53 scripts gave djb2 sum 116,349,778,168, and the eight checked files match their manifest hashes. Every line cited below is therefore Studio's.
Play session: none at the start or the end (get_studio_state: Edit). One Edit read was refused mid-review while another agent's session ran (not started by me). I retried in Edit after it ended.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-d41-step2.json: 53 files, 0 findings, 0 blocking (remote-audit 9 handlers / 10 callers, exploit-lint, content-lint, schema-guard v3 63511b45536c0867, selene, stylua). There is nothing to judge.

ISSUES: 9 (CRITICAL 0, HIGH 1, MEDIUM 4, LOW 4)
(The code blocks below are indented with tabs, as the source is.)

#1 [HIGH]: Every grower bed sign renders only its first word and an ellipsis, because ScaleTo shrinks the Sign's PixelsPerStud
Location: StarterPlayer.StarterPlayerScripts.Client.GrowerBeds:217 (build: `sign.Parent = model`), 224-231 (setScale)   (mirror: StarterPlayer/StarterPlayerScripts/Client/GrowerBeds.luau:228)
Expected: B3 and handoff 3.3 say the GrowerSign overlay copies SignGui's canvas: SizingMode PixelsPerStud 80, a 480 x 240 canvas on the 6 x 3 BedSign. That is the server SignGui's own density (Edit read: PixelsPerStud 80, OwnerLabel 76 px). At that density OwnerLabel (52 px), GrowerMark (32 px) and DaysLabel (44 px) fit, and the designer's check put the widest owner line at 425 of 439 px. The grower's sign then reads as the same sign as a player's beside it.   Actual: build parents each Sign to the giant model (217). Model:ScaleTo in setScale (228), the only ScaleTo in the module, divides every descendant SurfaceGui's PixelsPerStud by the giant's scale. Report 148 §4 measured 40.5-53.7 at the Field clock (giant scales 1.49-1.97): the canvas shrinks to 243-322 px wide, TextFits is false on 15 of 15 labels, and TextTruncate AtEnd leaves "Rosie's..." / "Fair..." / "Tended 19...". Below the template's 7 studs (scale < 1, roughly the first week after the opening) the canvas grows instead, and the words render smaller than designed. Report 146 read only the Text properties, so no proof caught it.
Impact: from about a week after the opening, every grower's sign is unreadable past its first word. That includes the "Fair grower" mark that B6 and the Risk Areas rely on so a grower's giant is never taken for a player's (the people's badges still say it). Every loading card or fresh-eyes frame near a sign shows it. I rate it HIGH, not decision 17's MEDIUM, because an M2 MUST is broken on every render for most of the season.
Judgement of the two tested fixes: restore the template's own PixelsPerStud (80) straight after the one ScaleTo call, and keep the Sign where handoff 3.3 and the walkthrough put it (Grower_<id>.Sign).
- Not 133.3 (800 / BedSign.Size.X). It makes an 800 x 400 canvas, so every label's text renders at 60% of the server sign's size beside it, and the grower's sign stops reading as the same sign. It is not needed either. Report 148's own figures give the needed widths: 396-425, 132 and 360-378 px. The labels scale with the density: 733 x 99, 223 x 59 and 733 x 76 px at 133.3 are 439.9 x 59.4, 133.8 x 35.4 and 439.9 x 45.6 px at 80, against 52, 32 and 44 px text. So 15 of 15 fit at 80.
- Parenting the Sign to the BedSign would also keep 80. But it puts a client-local GUI into a server-owned Map part, changes the contract path that walkthrough step 5 and Test 5 read, and needs its own destroy in build() and its own disable on park. That is more change for the same result.
- build() needs nothing: a fresh clone at scale 1 carries the template's 80.
Verification: in play at the Field clock (DevSeasonClock 1794312000), each `Workspace.ClientFx.Growers.Grower_<id>.Sign` must read PixelsPerStud 80 during and after a pop, a tend swell and a shrink, and TextFits must be true on all 15 labels. Then take a rendered capture of Rosie's sign (decision 17: proved by a capture, not a Text read). GrowerMark has only about 2 px to spare at 80 (132 of 133.8 px). If any capture shows "Fair...", the experience-designer widens GrowerMark in Assets.Ui.GrowerSign (Size X from 0.30 to about 0.33 of the panel); that is a template change, not a reason for 133.3.
Fix: luau-scripter — put the template's PixelsPerStud back after every ScaleTo.
Current code:
```lua
-- Model:ScaleTo scales about the pivot, the soil's top centre, so the giant keeps its footing.
local function setScale(giant: Giant, scale: number)
	local model = giant.model
	if model and scale > 0 and math.abs(scale - giant.scale) > SCALE_EPSILON then
		model:ScaleTo(scale)
		giant.scale = scale
	end
end
```
Replacement code (complete functions, paste as-is):
```lua
-- Model:ScaleTo scales every descendant SurfaceGui's PixelsPerStud with the giant (report 148 #16:
-- 80 / scale), but the Sign is adorned to the bed's BedSign, which never scales. Its density goes
-- back to the template's own (80, the server SignGui's: a 480 x 240 canvas on the 6 x 3 sign, the
-- one its labels are laid out for) after every ScaleTo.
local function keepSignDensity(giant: Giant)
	local sign, template = giant.sign, _signTemplate
	if sign and template and sign.PixelsPerStud ~= template.PixelsPerStud then
		sign.PixelsPerStud = template.PixelsPerStud
	end
end

-- Model:ScaleTo scales about the pivot, the soil's top centre, so the giant keeps its footing.
local function setScale(giant: Giant, scale: number)
	local model = giant.model
	if model and scale > 0 and math.abs(scale - giant.scale) > SCALE_EPSILON then
		model:ScaleTo(scale)
		giant.scale = scale
		keepSignDensity(giant)
	end
end
```

#2 [MEDIUM]: Space (and ButtonA with nothing selected) probably never skips, because the key handler drops processed input
Location: ReplicatedFirst.LoadingScreen:1080-1087   (mirror: ReplicatedFirst/LoadingScreen.client.luau:1083)
Expected: A2, A6 and handoff 2.1 say Skip works from 1 s by touch and mouse (Activated), Enter or Space, and gamepad ButtonA or ButtonB, never Escape.   Actual: the UserInputService handler calls skip() only when `processed` is false. CharacterAutoLoads is true in this place (Edit read), so the character spawns under the curtain and the default PlayerModule binds jump to Space and ButtonA through ContextActionService. Roblox reports input that ContextActionService observes as gameProcessedEvent. So Space most likely never reaches skip(), and the character jumps under the curtain instead. Report 144 proved Return only. Touch, mouse, Enter and an A press on the selected SkipButton (Activated) are unaffected; if a gamepad connects after 1 s, only B still works. Escape is correctly absent.
Impact: a keyboard player presses Space on the programme and nothing happens. The screen still leaves by itself (about 3 s) or at the cap, so this is not a trap, but one of A6's required keys is probably dead.
Verification: in play, wait for the character, then send `user_keyboard_input` Space at about 2 s. LoadingScreen's LoadingPhase must turn "Plain" (before Loaded), or ClosedBy must read "Skip" (after Loaded). If it already does, the fix below is still harmless.
Fix: luau-scripter — gate the skip keys on a focused TextBox (typing in chat) instead of on `processed`.
Current code:
```lua
	table.insert(
		_connections,
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if not processed and SKIP_KEYS[input.KeyCode] then
				skip()
			end
		end)
	)
```
Replacement code (complete block, paste as-is):
```lua
	table.insert(
		_connections,
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if not SKIP_KEYS[input.KeyCode] then
				return
			end
			-- The character's controls bind Space and ButtonA through ContextActionService, which
			-- marks them processed: only typing (a focused TextBox, the chat bar) keeps a skip key
			-- from skipping. skip() is idempotent, so Activated and this both firing is harmless.
			if processed and UserInputService:GetFocusedTextBox() ~= nil then
				return
			end
			skip()
		end)
	)
```

#3 [MEDIUM]: A folk card can be on screen when the host rings the bell (B2: "No text" at 540)
Location: StarterPlayer.StarterPlayerScripts.Client.FolkTalk:176-188   (mirror: StarterPlayer/StarterPlayerScripts/Client/FolkTalk.luau:183)
Expected: B2's gathering table reads "540 (the bell, HostCall) | The crowd shifts on its idles. No text, so nothing competes with the host"; handoff 4.3 says the same, and B5 says no line within HostQuietSeconds of a host line.   Actual: canTalk refuses only a line that would start within 6 s after the host's or keeper's last line (FairLife.lastLineAt). Nothing looks ahead to the call, which Podium.startCall (Podium:699-707) makes when the round's last lantern lights (Contest.LanternAtShare[5] 0.9, τ 540). A line that starts at τ 534-539 holds 4-6 s, so it is still on the card when the host appears at the podium with HostCall. The five gathered people stand at C2/C5/C6/C9/C10 from τ 520, and FamilyGather ("Here comes the weigh-off!", gated "gather") is exactly the line for that window.
Impact: at Signature Moment 2 (fresh-eyes frame 5, "the gathering at the call") a folk card can show beside the host's call bubble.
Verification: stand within 15 studs in front of the family at C5 from τ 525. At the HostCall bubble, `Workspace.ClientFx.People.FolkSay.Enabled` must be false.
Fix: luau-scripter — refuse an ordinary line in the LineMaxSeconds + HostQuietSeconds (12 s) before the call; reactions (priority lines) are untouched. This block calls #4's visible(person, priority, reach), so land #3 and #4 in one FolkTalk write.
Current code:
```lua
local function canTalk(speaker: Speaker, now: number, scale: number): boolean
	if _current ~= nil or quietStart() or not visible(speaker.person, false) then
		return false
	end
	if ClientState.busy() or ClientState.openPanelName() ~= nil then
		return false
	end
	if now - FairLife.lastLineAt() < Talk.HostQuietSeconds then
		return false
	end
	return now - _lastLineAt >= Talk.LineGapSeconds * scale
		and now - speaker.lastLineAt >= Talk.SpeakerGapSeconds * scale
end
```
Replacement code (complete functions, paste as-is):
```lua
-- B2's gathering: nothing competes with the host's call at the bell, which Podium rings when the
-- round's last lantern lights (Contest.LanternAtShare's last share of the round). No ordinary line
-- starts in the LineMaxSeconds + HostQuietSeconds before it, so the card is empty when she speaks.
local function callSoon(): boolean
	local contest = ClientState.contest()
	local length = contest.endsAt - contest.startsAt
	if contest.startsAt <= 0 or length <= 0 then
		return false
	end
	local shares = Balance.Contest.LanternAtShare
	local untilCall = contest.startsAt + shares[#shares] * length - ClientState.serverNow()
	return untilCall > 0 and untilCall < Talk.LineMaxSeconds + Talk.HostQuietSeconds
end

local function canTalk(speaker: Speaker, now: number, scale: number): boolean
	if _current ~= nil or quietStart() or not visible(speaker.person, false, reachOf(false)) then
		return false
	end
	if ClientState.busy() or ClientState.openPanelName() ~= nil then
		return false
	end
	if now - FairLife.lastLineAt() < Talk.HostQuietSeconds or callSoon() then
		return false
	end
	return now - _lastLineAt >= Talk.LineGapSeconds * scale
		and now - speaker.lastLineAt >= Talk.SpeakerGapSeconds * scale
end
```

#4 [MEDIUM]: Game Master decision 16 #4 is not built: reaction lines still stop at 40 studs
Location: StarterPlayer.StarterPlayerScripts.Client.FolkTalk:75, 86-105, 112-138, 147-158, 209, 213, 310, 326; ReplicatedStorage.Shared.Config.Balance:653   (mirror: StarterPlayer/StarterPlayerScripts/Client/FolkTalk.luau:154, ReplicatedStorage/Shared/Config/Balance.luau:653)
Expected: decision 16 #4 says the Best and Beaten lines (priority lines) reach 60 studs (Balance.FolkTalk.ReactSayStuds), with FolkSay's MaxDistance set for that line.   Actual: there is no ReactSayStuds row. visible() drops every speaker beyond Talk.SayStuds 40 (line 154), and say() never sets card.MaxDistance, which stays at the 40 that FolkTalk.init sets (line 350).
Impact: the Hub growers stand 39-50 studs from the Podium ViewMark (report 146 #4). A player watching the weigh-off from there seldom sees "Well grown! You beat my Jarrahdale.", because the line waits 6 s (Npc.PriorityWaitSeconds) and then drops. The Best line has the same limit.
Fix: luau-scripter — add the Balance row, and carry the priority through say(), visible() and the close check.
Current code (each a separate exact-string edit):
```lua
		SayStuds = 40, -- the card's MaxDistance
```
```lua
local _current: Speaker? = nil
```
```lua
local function close(token: number)
	if token ~= _token then
		return
	end
	local card, pop = _card, _pop
	_current = nil
	if card == nil then
		return
	end
	if pop then
		local tween = Fx.tween(pop, "leave", { Scale = LEAVE_SCALE })
		tween.Completed:Once(function()
			if token == _token and _current == nil then
				card.Enabled = false
			end
		end)
	else
		card.Enabled = false
	end
end
```
```lua
local function say(speaker: Speaker, key: string, now: number): boolean
	local card, label = _card, _label
	local person = speaker.person
	local head = person.head
	local text = ClientState.line(key)
	if card == nil or label == nil or head == nil or text == nil or text == "" then
		return false
	end
	_token += 1
	local token = _token
	_current = speaker
	_lastLineAt = now
	speaker.lastLineAt = now
	card.Adornee = head
	card.StudsOffset = FairLife.badgeOffset(person.model, head)
	local offset = if person.badge then _badgeOffset else NO_BADGE_OFFSET
	for _, piece in _pieces do
		local position = piece.Position
		piece.Position = UDim2.new(position.X, UDim.new(position.Y.Scale, offset))
	end
	label.Text = text
	card.Enabled = true
	Fx.popIn(_pop, POP_FROM)
	ClientState.setHook(_folder :: Folder, Attr.LastLine, key)
	task.delay(holdSeconds(text), close, token)
	return true
end
```
```lua
-- Whether the card would show over this speaker now: shown in the Near tier, within the card's
-- reach, its head clear of the HUD row (a running moment frames its own shot for a priority line).
local function visible(person: Person, priority: boolean): boolean
	local head = person.head
	if head == nil or person.parked or person.alpha >= 1 or person.tier ~= TIER_NEAR then
		return false
	end
	if person.distance > Talk.SayStuds then
		return false
	end
	return (priority and ClientState.momentRunning()) or FairLife.headClearAt(head.Position)
end
```
```lua
	if _current ~= nil or quietStart() or not visible(speaker.person, true) then
```
```lua
	if say(speaker, request.key, now) then
```
```lua
	if current and not visible(current.person, true) then
```
```lua
	if key and say(freshest, key, now) then
```
Replacement code (in the same order; canTalk's call is in #3's block):
```lua
		SayStuds = 40, -- the card's MaxDistance
		ReactSayStuds = 60, -- a reaction line's reach (decision 16 #4)
```
```lua
local _current: Speaker? = nil
local _currentPriority = false -- the card's line is a reaction: it reaches Talk.ReactSayStuds
```
```lua
local function close(token: number)
	if token ~= _token then
		return
	end
	local card, pop = _card, _pop
	_current = nil
	_currentPriority = false
	if card == nil then
		return
	end
	if pop then
		local tween = Fx.tween(pop, "leave", { Scale = LEAVE_SCALE })
		tween.Completed:Once(function()
			if token == _token and _current == nil then
				card.Enabled = false
			end
		end)
	else
		card.Enabled = false
	end
end
```
```lua
-- The card's reach for a line: a reaction (bestLine, beatenLine) reaches ReactSayStuds, the Hub
-- growers' 39-50 studs from the Podium ViewMark (decision 16 #4); any other line SayStuds.
local function reachOf(priority: boolean): number
	return if priority then Talk.ReactSayStuds else Talk.SayStuds
end

local function say(speaker: Speaker, key: string, now: number, priority: boolean): boolean
	local card, label = _card, _label
	local person = speaker.person
	local head = person.head
	local text = ClientState.line(key)
	if card == nil or label == nil or head == nil or text == nil or text == "" then
		return false
	end
	_token += 1
	local token = _token
	_current = speaker
	_currentPriority = priority
	_lastLineAt = now
	speaker.lastLineAt = now
	card.Adornee = head
	card.StudsOffset = FairLife.badgeOffset(person.model, head)
	card.MaxDistance = reachOf(priority)
	local offset = if person.badge then _badgeOffset else NO_BADGE_OFFSET
	for _, piece in _pieces do
		local position = piece.Position
		piece.Position = UDim2.new(position.X, UDim.new(position.Y.Scale, offset))
	end
	label.Text = text
	card.Enabled = true
	Fx.popIn(_pop, POP_FROM)
	ClientState.setHook(_folder :: Folder, Attr.LastLine, key)
	task.delay(holdSeconds(text), close, token)
	return true
end
```
```lua
-- Whether the card would show over this speaker now: shown in the Near tier, within reach (the
-- line's, reachOf), its head clear of the HUD row (a running moment frames its own shot for a
-- priority line).
local function visible(person: Person, priority: boolean, reach: number): boolean
	local head = person.head
	if head == nil or person.parked or person.alpha >= 1 or person.tier ~= TIER_NEAR then
		return false
	end
	if person.distance > reach then
		return false
	end
	return (priority and ClientState.momentRunning()) or FairLife.headClearAt(head.Position)
end
```
```lua
	if _current ~= nil or quietStart() or not visible(speaker.person, true, reachOf(true)) then
```
```lua
	if say(speaker, request.key, now, true) then
```
```lua
	if current and not visible(current.person, true, reachOf(_currentPriority)) then
```
```lua
	if key and say(freshest, key, now, false) then
```

#5 [MEDIUM]: The growers' giants vanish at the season's end while players' Prizes stay on show
Location: StarterPlayer.StarterPlayerScripts.Client.GrowerBeds:349-357   (mirror: StarterPlayer/StarterPlayerScripts/Client/GrowerBeds.luau:351)
Expected: B3 says a giant shows while its bed is free "and once the season has opened", with no end. SeasonService keeps every planted Prize on show after endsAt (SeasonService:1146: "The field opens with the first season and stays open, its final Prizes on show"; renderPrize 691-725 keeps the model while the block is planted, until a newer season rolls it over). The programme's "over" row says "Your giant stays on show".   Actual: seasonFor returns nil once SeasonCalendar.seasonAt(t) leaves Open and Closed (t ≥ endsAt, Mon 30 Nov 00:00 UTC). update() then hides all five giants and their overlays. Meanwhile FairFolk.fieldOpen() (FairFolk:298-306) still sends Rosie and Bert on their field routes to tend Beds 4 and 5 every round.
Impact: from 30 Nov the live field is empty again (Drop 4's look), and Rosie and Bert point at bare soil. Test 8's Tue 1 Dec 12:00 boot shows it.
Fix: luau-scripter — after a season's end, keep the latest opened season's giants on show at their final weights. growerLbs already holds the weight from finaleAt, and update() already writes PrizeBedFinal after it. Also change the comment at 289-290 from "a season that ends parks it quietly" to "a newer season that has not planted it yet parks it quietly". If the architect wants the field empty after the season instead, B2 must send Rosie and Bert on their away routes after endsAt; the two must agree. Land this with #1 in one GrowerBeds write.
Current code:
```lua
-- The season row whose window holds t (open, or closed after its finale), or nil: before the
-- opening and after the season's end no giant stands.
local function seasonFor(t: number): Season?
	local row, state = SeasonCalendar.seasonAt(t)
	if state == States.Open or state == States.Closed then
		return row
	end
	return nil
end
```
Replacement code (complete function, paste as-is):
```lua
-- The season row whose giants stand at t: the open season, or the closed one after its finale;
-- and after a season's end, until a newer one opens, the latest season that opened, its giants
-- at their final weights, as players' Prizes stay on show (SeasonService keeps a planted block's
-- model until a newer season rolls it over: "the field ... stays open, its final Prizes on show").
-- nil before the first opening.
local function seasonFor(t: number): Season?
	local row, state = SeasonCalendar.seasonAt(t)
	if state == States.Open or state == States.Closed then
		return row
	end
	local latest: Season? = nil
	for _, candidate in Content.Seasons do
		if t >= candidate.openAt and (latest == nil or candidate.openAt > latest.openAt) then
			latest = candidate
		end
	end
	return latest
end
```

#6 [LOW]: LoadingScreen has two paths outside the "everything after the cap runs inside pcall" contract
Location: ReplicatedFirst.LoadingScreen:1159-1166, 1210-1216, 924-933   (mirror: ReplicatedFirst/LoadingScreen.client.luau:1162)
Expected: A2 says everything after the cap runs inside pcall, and the screen can never outlive the cap.   Actual:
(a) show() records `_backdrop` and `_shown` only after both guis are parented. If `gui.Parent = playerGui` (1162) ever threw, the full-screen LoadingBackdrop (DisplayOrder 100, its Fill swallowing taps) would stay in PlayerGui with no owner, because the failure branch (1186-1195) only marks `_left`. This is not reachable today (WaitForChild just returned both ScreenGuis), but it is the only path I found where a curtain could outlive the cap.
(b) onLoaded (game.Loaded or task.defer) and the SeasonClockOffset re-render run unwrapped. Each sets its state before anything that could fail (onLoaded sets `_loaded` first), so neither can strand the screen; an error would only print.
Impact: none observed; this is hardening for a live public join.
Fix: luau-scripter — own the backdrop as soon as it is parented, and wrap the two handlers in pcall.
Current code (three separate edits):
```lua
	backdrop.ResetOnSpawn = false
	gui.ResetOnSpawn = false
	backdrop.Parent = playerGui
	gui.Parent = playerGui
	_backdrop, _gui = backdrop, gui
	_shown = true
	ReplicatedFirst:RemoveDefaultLoadingScreen()
	setPhase(PHASE.Splash)
```
```lua
if not devFlag(DEV_IGNORE_LOADED) then
	if game:IsLoaded() then
		task.defer(onLoaded)
	else
		table.insert(_connections, game.Loaded:Connect(onLoaded))
	end
end
```
```lua
			:Connect(function()
				if not _left and not _plain then
					renderProgramme()
					settleLayout()
				end
			end)
```
Replacement code:
```lua
	backdrop.ResetOnSpawn = false
	gui.ResetOnSpawn = false
	backdrop.Parent = playerGui
	_backdrop = backdrop -- owned from here: if anything below fails, leave() takes the curtain down
	_shown = true
	gui.Parent = playerGui
	_gui = gui
	ReplicatedFirst:RemoveDefaultLoadingScreen()
	setPhase(PHASE.Splash)
```
```lua
local function onLoadedGuarded()
	local ok, problem = pcall(onLoaded)
	if not ok then
		warn("LoadingScreen: the Loaded step failed: " .. tostring(problem))
	end
end
if not devFlag(DEV_IGNORE_LOADED) then
	if game:IsLoaded() then
		task.defer(onLoadedGuarded)
	else
		table.insert(_connections, game.Loaded:Connect(onLoadedGuarded))
	end
end
```
```lua
			:Connect(function()
				if not _left and not _plain then
					pcall(renderProgramme)
					settleLayout()
				end
			end)
```

#7 [LOW]: FairFolk.onRender allocates tables every frame
Location: StarterPlayer.StarterPlayerScripts.Client.FairFolk:754-780, 1069   (mirror: StarterPlayer/StarterPlayerScripts/Client/FairFolk.luau:773)
Expected: the Game Master's phone check asks for one BulkMoveTo, no per-frame table or Instance allocation in the hot path, and tiers ranked once a second.   Actual: there is one BulkMoveTo per frame (800), no Instance is made per frame, and tiers are ranked once a second (rankTiers runs in onSecond). However, each frame builds a Clock table (773-779) and turnSlots' one-cell table (762), and every FolkRules.poseAt call returns a fresh Pose: one per stepped person, plus eight for the child's childWant look-ahead and one per yield look-ahead. That is about 18 small tables a frame, roughly 1,100 a second at 60 fps.
Impact: a small, steady garbage-collection load. With 8 people it is not a phone risk, hence LOW. Test 7's MicroProfiler (stepAnimation and GC) decides whether the Pose tables need an out-table parameter on the pure FolkRules.poseAt.
Fix: luau-scripter, at the next touch of FairFolk — reuse a module-level Clock and slots table (the block below). After this replacement, the remaining `local slots = turnSlots(now)` in onSecond (line 1069) becomes `local slots = turnSlots(now, { 0 })`.
Current code:
```lua
-- The turns that may start now: Folk.MaxTurning less the people turning in or back.
local function turnSlots(now: number): { number }
	local busy = 0
	for _, person in _people do
		if turning(person.turn, now) then
			busy += 1
		end
	end
	return { Folk.MaxTurning - busy }
end

-- Every frame: fades, poses, sidesteps, yields and turns, in one BulkMoveTo.
function FairFolk.onRender(dt: number)
	if #_people == 0 then
		return
	end
	local now = os.clock()
	local tau, live = roundClock()
	local root = ClientState.root()
	local clock: Clock = {
		tau = tau,
		live = live,
		dt = dt,
		now = now,
		player = if root then root.Position else nil,
	}
	local slots = turnSlots(now)
```
Replacement code (the rest of onRender, from `table.clear(_moveParts)` on, is unchanged):
```lua
-- The turns that may start now: Folk.MaxTurning less the people turning in or back, written into
-- slots (one cell, reused, so the frame step allocates no table for it).
local function turnSlots(now: number, slots: { number }): { number }
	local busy = 0
	for _, person in _people do
		if turning(person.turn, now) then
			busy += 1
		end
	end
	slots[1] = Folk.MaxTurning - busy
	return slots
end

local _frameClock: Clock = { tau = 0, live = false, dt = 0, now = 0, player = nil }
local _frameSlots: { number } = { 0 }

-- Every frame: fades, poses, sidesteps, yields and turns, in one BulkMoveTo.
function FairFolk.onRender(dt: number)
	if #_people == 0 then
		return
	end
	local now = os.clock()
	local tau, live = roundClock()
	local root = ClientState.root()
	local clock = _frameClock
	clock.tau, clock.live, clock.dt, clock.now = tau, live, dt, now
	clock.player = if root then root.Position else nil
	local slots = turnSlots(now, _frameSlots)
```

#8 [LOW]: The evenings row's "when" goes past A1's 30 characters in the last half hour of each local day
Location: ReplicatedStorage.Shared.FairShowcase:232-236; ReplicatedStorage.Shared.Config.Balance:583   (mirror: ReplicatedStorage/Shared/FairShowcase.luau:235)
Expected: A1 allows a "when" of 30 characters or fewer.   Actual: when the next evening starts after the player's local midnight, eveningStart adds the weekday ("ddd h:mm A"). "Next: Lantern Night, Sat 12:07 AM" is 33 characters, and "Next: Harvest Moon, Sat 1:07 AM" is 31. Evenings start every hour at :07:30 (evenings everySeconds 3600, offsetSeconds 450), so this holds from :27:30 to midnight every local day. The handoff's fit check used the 29-character same-day form, and report 144's nine clocks never hit this case.
Impact: cosmetic; the row can wrap to two lines at 667x375 and push the fifth row under the overflow rule.
Fix: luau-scripter — show the time alone for an evening within half a day, using a Balance.Loading row that lands with this change.
Current code:
```lua
		ShimmerRestAt = 0.5, -- with reduced motion it rests still here, a fraction of the track
```
```lua
-- An evening's local start: its time on the shown day, else with its day ("Fri 5:07 PM").
local function eveningStart(clock: Clock, at: number): string
	local sameDay = clock.dayOf(at) == clock.dayOf(clock.t)
	return clock.format(at, if sameDay then FORMAT_TIME else FORMAT_DAY_TIME)
end
```
Replacement code:
```lua
		ShimmerRestAt = 0.5, -- with reduced motion it rests still here, a fraction of the track
		EveningWeekdayAfterSeconds = 43200, -- an evening further off shows its weekday
```
```lua
-- An evening's local start: its time on the shown day or within
-- Loading.EveningWeekdayAfterSeconds ("12:07 AM" reads right at 11:40 PM), else with its day
-- ("Fri 5:07 PM"), so the when line keeps A1's 30 characters.
local function eveningStart(clock: Clock, at: number): string
	local sameDay = clock.dayOf(at) == clock.dayOf(clock.t)
	local soon = at - clock.t < Balance.Loading.EveningWeekdayAfterSeconds
	return clock.format(at, if sameDay or soon then FORMAT_TIME else FORMAT_DAY_TIME)
end
```

#9 [LOW]: "Grand Weigh-Off in {n} days" counts local calendar days, while A1 and the Season tab count whole 24-hour days
Location: ReplicatedStorage.Shared.FairShowcase:274-276, compared with StarterPlayer.StarterPlayerScripts.Client.SeasonPage:106   (mirror: ReplicatedStorage/Shared/FairShowcase.luau:274)
Expected: A1 reads "Days to go. SeasonPage's rule: floor((finaleAt − t) / 86400), shown from 1."   Actual: the code computes `local days = clock.dayOf(row.finaleAt) - clock.dayOf(clock.t)`. This is report 144 #9's "days to go counts local calendar days"; decision 14 #9 accepts that issue's additions but does not name this one. The two counts differ by one for part of every day: on Fri 23 Oct at 4 PM US Eastern the programme says 36 days and the Season tab's DaysLeftLabel says 35.
Impact: cosmetic inconsistency between the join screen and the Season tab. The calendar count is the better reading: it agrees with finaleDay's local day and the "tomorrow" row, whereas SeasonPage's floor rule hides its line on the evening before the finale.
Fix: architect — either record the local-calendar count in A1 (and align SeasonPage when it is next on a change list; it is on 4.1's unchanged list), or have FairShowcase use the floor rule. No code change until decided.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385, unchanged since 913f539. None of the 13 scripts references MarketplaceService, Products, a pass or a purchase-finished handler.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable; 4.1 has no paid random item and no paid trading. Growers' weights are derived on the client, and "more Golden pumpkins" refers to the existing free look share.
- Free text between players: none. There is no TextBox in ReplicatedFirst, ReplicatedStorage, StarterGui, StarterPlayer or Workspace (Edit read). Folk lines are fixed Content.Lines rows on a BillboardGui card (FolkSay), never TextChatService. Names on badges and signs come only from Content.
- Client-supplied amount/reward/position/outcome: none. No handler, remote or FireServer site was added, and the 9 handlers and 10 callers are byte-identical to 913f539.

VERIFIED CORRECT:
- Security: no FireServer, InvokeServer, OnServerEvent, remote or MarketplaceService reference in the 13 scripts, and the 16 server scripts are byte-identical to 913f539 (empty git diff). Every write the new code makes is client-local:
  - hooks on ReplicatedFirst.LoadingScreen, LoadingGui.Phase and Programme.Arrangement (LoadingScreen 149-153, 241-250, 445);
  - FairClient's own script (238, 254-255, 293);
  - the ClientFx People and Growers folders and their client-made models;
  - FolkId, FolkState and FolkTier on the four Hub rigs (FairFolk 900, 1090, 1516-1518). These are new names the server never writes or reads.
  
  Nothing writes Players, leaderstats or a server-owned attribute. The new modules only read server attributes: ContestStartsAt/EndsAt/CeremonyUntil, Podium*, OwnerUserId, BedIndex, Role, GrowerIndex, Home, SeasonClockOffset, TutorialStep and PrizeTendsToday.
- Data: there is no DataStore call, and schema v3 63511b45536c0867 is unchanged (gate). Content's new duplicate guards (Content:2171-2202) run on the server at require too. They pass on this data (both scripter boots and the play runs in decisions 14 and 16); a future duplicate key would stop the whole game at boot, which any Studio play catches before a publish. A grower's giant never reaches a board, StandingsService or Fair Records: it is a Workspace.ClientFx model, and decision 16's honesty check found no ClientFx on the server. GrowerBeds, FolkRules and FairFolk read no pass, product or purchase.
- growerLbs (FolkRules:611-687) applies SeasonService.tendBlock and missedDays (SeasonService:359-395, 455-495) rule for rule:
  - planting is tend-day 1 at dayGain(1);
  - a UTC day's first tend adds dayGain(k), with no gap needed;
  - an extra tend needs ExtraTendGapSeconds since the last tend and tendsToday < TendsPerDay (the first tend included), and adds floor(dayGain(k) × ExtraTendShare) through SeasonCalendar.extraTendGain;
  - each passed UTC day with no tend adds NeglectLbsPerDay, never on the plant day or the finale's day;
  - tends close at finaleAt.
  
  My independent port reproduces B3 at the three clocks: all 0 on Thu 22 Oct 12:00; pip 1820/7, fern 1820/7, theo 2145/7, rosie 2520/7, bert 1250/5, mabel 2875/7 on Thu 29 Oct 12:30; and 20720, 20720, 25620, 30800, 16570, 35880 at the Grand Weigh-Off.
- Loading screen (area 1):
  - The cap (1179) is the first statement after the definitions, before show(). show() waits for PlayerGui and both guis with the time left (1132-1134). RemoveDefaultLoadingScreen (1165) comes after both parents (1161-1162); the Studio-only DevSkip path removes it and leaves without showing anything.
  - show, showSkip, bindInput, loadConfig and the Heartbeat step run inside pcall, and a step error leaves at once (1202-1208). Every WaitForChild (897-910, 1132-1134) carries the time left.
  - Every way it can hang ends:
    - no Loaded → the cap;
    - config missing → Splash, then Ready at Loaded or the cap;
    - PreloadAsync hanging → PreloadSeconds;
    - FairClient silent → ClientWaitSeconds;
    - early Skip → Plain until Loaded or the cap.
  - leave() runs once and falls back to finish() on any error. It disconnects all 8 connections (Heartbeat, Loaded, three Skip button signals, UserInputService, AbsoluteSize, SeasonClockOffset), cancels the tweens and releases the gamepad selection. finish() sets Phase "Done" before destroying both guis.
  - Skip appears at SKIP_AFTER_SECONDS, and skip() is gated by `_skipShown`. The keys are Return, KeypadEnter, Space, ButtonA and ButtonB, never Escape (88-94; Space see #2).
  - Dev hooks: devFlag (157) needs RunService:IsStudio() and reads the script's own attributes. DevRoundOffset is read only under `_isStudio` (FairFolk 291-292). No Dev* attribute is set now on LoadingScreen, ReplicatedFirst or ServerStorage (Edit read).
  - Literals: only 15 and 1, besides the 0/1 transparency ends and the -1 tween repeat count (I scanned every numeric literal outside comments and strings).
- FairClient handshake (A4):
  - It finds PlayerGui.LoadingGui without waiting (236).
  - It connects Phase, Destroying and AncestryChanged (257-278) before checking Done and the parent (279-285), and schedules the MomentCapSeconds backstop before beginMoment (286-287).
  - The whole hold is pcall'd (289) and runs before ModulesStarted (293), which the screen waits for.
  - endMoment clears only "Loading" and adds the ShowWaitSeconds lock.
  - Every A4 beat waits on busy(): Notify 103/160, Satchel 569, Season 379/632, GoalPicker 395-576, ActionBubble 198/571/833, ContestCard 545, Podium 649, Stall 553. PatchView:717 is A4's line exactly. WeighIn:515 is the one-line change.
- FairLife release (area 4):
  - In FairFolk.init, every check that can fail comes before release (1486): configProblems, the Assets.People need, the tag asserts on every template and clone (1426-1448), the marks, the clones and every compile. After release come only table writes, nil-safe makeBadge, setHook on existing Attributes names, ensureTracks (LoadAnimation pcall'd) and handler registration, none of which can throw on this config. So a FairFolk that fails leaves the four in `_npcs`, and FairLife drives them as at 913f539.
  - Released records leave every `_npcs` loop (onRender, onSecond, watch, cheer). Their DescendantAdded and DescendantRemoving closures keep npc.visuals current, and FairFolk shares that same table (person.visuals = npc.visuals, 1490) and the badge (npc.badge, 1509). A re-parented costume hat therefore fades with its wearer and refits the badge.
  - callHandlers pcall's each handler and warns once (714-722).
  - The host's and keeper's beats, the keeper's wave and tap, Podium:792's cheer() (now passing "Podium") and WeighIn 585/863's watch are unchanged. The host and keeper now wear a FolkBadge in place of the Humanoid name (302-312, 523-529), as the Script Modifications section asks.
- FairFolk (areas 5 and 7):
  - Movement and budgets:
    - one BulkMoveTo per frame (800); the once-a-second one at 1093 moves only walkers over the budget;
    - tiers are ranked once a second;
    - caps: 12 animated with the host and keeper counted (846-854, 905-912), 6 walking (922-932), MaxTurning 3 (731, 755-763);
    - clones are parked with Parent nil (484) and unparked whole (487-500);
    - tracks are created once (378-402).
  - Routes compile only from FolkMark Attachments (1266-1286). All 79 marks sit outside every ShowWhen piece (Edit read), so the routes compile in every dressing.
  - The routes are 141 §4's chains (Bert via X_Y2) and 145's board_direct, and every directed leg is in 141's table 2 or 145 §3.4. There is no absolute world position in the eight code files.
  - Poses stand at feet + PivotAboveFeet (475; the template attribute wins, else Folk 3.19). The walk plays at speed / WalkStudsPerSecond (712; attribute 6.68 or 5.39, else 6.7).
  - The gathering: anchorArrive defaults to 520 (FolkRules:234), and the gather marks are C2/C5/C6/C9/C10. The turn to the PodiumMark starts at share 0.9 (540) and turns back by anchorLeave 14.
  - "Podium" cheers come only from Podium's 1st-place hop (789-793), so DevRoundOffset moves the routines but never the cheer.
- GrowerBeds (area 6):
  - bedTaken (359-362) is OwnerUserId ~= 0 or the player's own PatchIndex, so the player's bed is never a grower's. The first pass waits for a PatchIndex (453-455).
  - Each OwnerUserId change re-runs every giant at once (550-554): a taken bed disables its overlay that instant and shrinks the giant with a DirtPuff, and a freed bed pops one back.
  - The overlay is a GrowerSign clone (Face Front, ZOffset 1 over SignGui's 0, AlwaysOnTop false, MaxDistance 0; Edit read) adorned to BedSign. GrowerBeds never writes SignGui. Its density is #1.
  - The Halloween face is SeasonCalendar.dressingOn(row, "halloween", t) with the Jack faceHex, SeasonService's own rule (faceAt 595-603).
  - Giants ≤ 5 by construction.
- FolkTalk (area 7):
  - one pooled FolkSay BillboardGui (AlwaysOnTop false, MaxDistance 40; Edit read), never TextChatService;
  - one line at a time;
  - LineGapSeconds and SpeakerGapSeconds, both × LongStayGapScale after LongStaySeconds within LongStayStuds (161-188);
  - HostQuietSeconds after a host or keeper line (183; before the call see #3);
  - quiet while busy() or a panel is open (180), with the head behind the HUD row (157), outside the Near tier or beyond reach (149-158);
  - QuietAfterJoinSeconds and MinTutorialStep (142-145) hold every line;
  - pools are drawn in order without repeats via FolkRules.nextLine and FolkLineWhen;
  - priority lines wait for an empty card and a clear head for at most PriorityWaitSeconds, then drop;
  - bestLine at most once per ReactRepeatSeconds per grower (239);
  - beatenLine once per grower per session, only with the player in places 1-3, said by the highest-placed Hub grower below the player (off the podium counts as below), BeatenDelaySeconds after the ceremony start (247-301).
- Words (area 3): I read all 48 Lines and the 51 new Copy rows.
  - No line or row names a player; BoardTip1 "Your name could go up here one day!" names no one.
  - No price, Robux, pass, offer, odds, "hurry" or seconds countdown; the "Until {date}" rows are dates, as A1 specifies, and RosieTip3 states the tend rule.
  - Nothing negative.
  - Every line is 49 characters or fewer. The programme words are within A1's limits except #8's filled case.
  - The facts hold against config:
    - Mabel 900, Theo 350 and Fern 120 lbs match FairGrowers;
    - four tends three hours apart match TendsPerDay 4 and ExtraTendGapSeconds 10800;
    - a missed day still adds 50 lbs (NeglectLbsPerDay);
    - "every ten minutes" matches RoundSeconds 600;
    - lantern faces are free (onFace checks no pass);
    - Moon seeds are ordinary stall crops;
    - every grower gets at least the Entry medal (PrizeMedalEntry).
  - People: there is no Player object anywhere. Named people wear a FolkBadge with a Content name and a Copy role; visitors and Fairgoer4 wear none (FairFolk 1500-1515). There is no tag under Assets.People, Assets.PumpkinPreview or Assets.Ui (Edit read), and FairFolk asserts it.
- Memory and lifecycle:
  - LoadingScreen as above.
  - FairClient's hold disconnects its three connections (250-252).
  - FairFolk, GrowerBeds and FolkTalk connect once at init: the handler lists, two ClientState sections, and six OwnerUserId listeners on persistent beds.
  - Pools are bounded: 4 clones, at most 5 giants (build destroys the old model and its Sign), one card, badges made once, pooled Fx bursts.
  - Every delayed callback re-checks a token, `_left` or `_plain`. No player-keyed table exists.
- Cross-system:
  - Labels follow the built tree (NameLabel, decision 10 Q2).
  - Every hook name is a Content.Attributes row, and the duplicate guard passes.
  - ClientState.Section.Prize and Contest exist, and Fx.tween always returns a Tween.
  - FairClient starts FolkTalk only if FairFolk started (209), and steps GrowerBeds and FairFolk per frame and all three per second.
  - FolkRules.Kinds match Content's step kinds.
  - setScale holds GrowerBeds' only ScaleTo (228), so #1's fix covers every scaling path.
- Conventions: --!strict is line 1 of all 13 scripts. They use task.* only, with no wait(, spawn(, delay(, loadstring, _G or TODO. Instances are created with Instance.new and parented last. Local motion constants are named and commented as in FairLife. FairFolk at 1,533 lines is one cohesive system.
- Builders' issues judged:
  - Report 144:
    - #1 resolved (dev hooks on the script, Studio-gated);
    - #2 resolved in step 2 (routes as proved);
    - #3 accepted: after Loaded, skip() is leave("Skip"), the same function the proved Plain path uses (but see #2);
    - #4 resolved (LoadingScreen:735);
    - #5, #6 and #7 accepted;
    - #8 superseded by 146 #5;
    - #9: the four Loading keys, the two FairClient test hooks, WalkStudsPerSecond, 48 lines, the handoff's motion, the optional anchor defaults, the rota/follows/whenOne fields, "Pip", the growers' shirtHex and counting preload items are all accepted. "Days to go counts local calendar days" becomes #9.
  - Report 146:
    - #1-#3 are walkthrough amendments (decision 16), not code;
    - #4 becomes #4;
    - #5 accepted (the child's room logic, FairFolk:598-699);
    - #6 accepted;
    - #7 → Not confirmed;
    - #8: Folk.MaxTurning (used only by turnSlots), FairFolk.onReaction (a pcall'd list; FolkTalk is its only consumer) and FairLife.makeBadge, fitBadge and badgeOffset (nil-safe, read-only maths) are accepted.
  - Report 148: #16 becomes #1, with the fix judged there; #17 and #18 are capture and seed facts, no code.
- Game Master decisions 9-17:
  - 9 ✓.
  - 10: Q1 48 ✓; Q2 ✓; Q3 n/a (S1 not built); Q4 ✓; Q5 accepted at 146 #6; Q6 ✓ (FairShowcase's "Loading." branch, ClientState unchanged); Q7 → Not confirmed.
  - 11 and 12: the constants (3.19, 913402848, 6.7, the template attributes win) and the routes ✓; #9 n/a.
  - 13: seven real pictures at 47ca2d0 ✓.
  - 14 ✓.
  - 15: board_direct ✓.
  - 16: #1-#3 and #7 are walkthrough or drill items; #4 is not built (issue #4); #5, #6 and #8 ✓.
  - 17: #16 → issue #1, with 80 restored rather than 133.3. The new Field (113400004303785) and Finale (131854057038742) ids are the Game Master's Config.Portraits data fix in the fix round; at 47ca2d0, Portraits.Loading.Finale is still the Medal_Champion stand-in and Field the 140/01b frame.
- Not confirmed (runtime; for roblox-playtester and computer-player):
  - #1: PixelsPerStud 80 through a pop, a tend swell and a shrink, TextFits on all 15 labels, and a rendered sign capture.
  - #2: press Space at about 2 s in play.
  - #3: a FolkSay card at the HostCall with the player near C5.
  - The Best drill (146 #7): the bestLine path was read only.
  - Decision 10 Q7: a tap on the curtain where the jump button will stand must never jump.
  - Test 7's MicroProfiler (stepAnimation, GC) for #7.
  - #8's wrap at 667x375 (dev clock about 23:40 local).
  - #5 at dev clock Tue 1 Dec 12:00.
  - The preload of the two new picture ids once they are in Config.Portraits (decision 17).
  - Workspace.SignalBehavior cannot be read at plugin level. The handshake's connect-then-check order is safe in both modes, because Phase is set before Destroy and finish is idempotent.
  - The boot timings, the 15.01 s cap, Giants 5, Gathered 5 and the Test 7 counts come from reports 144 and 146 and decisions 14 and 16; I did not re-run them.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #5 in one GrowerBeds write. #3 and #4 in one FolkTalk write, because #3's canTalk calls #4's visible(person, priority, reach); #4's Balance row goes in the same pass. Then #2. The LOWs #6-#8 can wait for their files' next touch, with #8's Balance row landing with #8's FairShowcase change. #9 waits for the architect. The Game Master's Portraits ids (decision 17) can share the Balance/Portraits pass. The focused re-review then reads GrowerBeds:224-231 and 349-357, FolkTalk, LoadingScreen:1080-1087 and the config rows, with a rendered sign capture for #1.

VERDICT: NEEDS FIXES
