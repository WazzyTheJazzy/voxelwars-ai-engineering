<!-- Drop 2 client review B (2026-10-13): luau-reviewer, client lens (WeighIn, ContestCard, Hud, GoalPicker, PatchView,
     ActionBubble, Stall, Satchel, RibbonsPage, Balance keys), 6ab59b9..0e9a443; filed verbatim by the Game Master from its
     handback. VERDICT: NEEDS FIXES (1 MEDIUM, 4 LOW) -> client fix round 2, merged with review A (GM decisions 18-21). -->
=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), client review, part B (client lens): the weigh-in, the result card, the HUD, the panels and the small fixes
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/56-luau-reviewer-client-b.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (read: A1-A13, B1, B3.1, B4, B9, B10, B12, B13, C4, E walkthrough and blind play, Game Master decisions 1-17), plus reports/v2/49 (the wiring contract), 50 ("Step 5 must" 1-8), 52 (step-5 notes), 53 and 54
Task: Client part B review of build step 5b (reports/v2/54) and WeighIn's part 1 changes (53), diff 6ab59b9..0e9a443. Scope: ContestCard (rewritten), RibbonsPage (new), WeighIn, Hud, GoalPicker, PatchView, ActionBubble, Stall, Satchel, and Balance's last ten client keys.
Scope: MEDIUM — 9 scripts read in full (5,849 lines), plus Balance (439 lines; the ten new keys are at 189-195 and 250-254); 14 integration points checked (listed under Cross-system); out of scope: the part A modules and the server.
  - Scripts read in full: ContestCard 672, RibbonsPage 201, WeighIn 937, Hud 850, GoalPicker 592, PatchView 659, ActionBubble 738, Stall 483, Satchel 717.
  - Out of scope, part A modules: Podium, WeighQueue, PlotSigns, FairLife, ClientState, Notify and FairClient. I read them only where my modules call them. Fixes #2, #3 and #5 below touch Podium and Notify.
  - Out of scope, server: every server script. The diff touches no ServerScriptService file, so the server is as re-review 52 left it.
Completeness: every in-scope script read to its last line, counts matched (each ends `return <Module>` at the manifest's count).
  - I hashed 15 files in Edit, after a place guard (10770294697 / 94361761899405). All equal .mirror-manifest.json at 0e9a443.
  - In-scope files (lines / bytes / djb2):

    | File | Lines | Bytes | djb2 |
    |---|---|---|---|
    | ContestCard | 672 | 24,070 | 2359433003 |
    | RibbonsPage | 201 | 7,426 | 3445521295 |
    | WeighIn | 937 | 32,906 | 3145096377 |
    | Hud | 850 | 28,057 | 501942686 |
    | GoalPicker | 592 | 21,234 | 3175614744 |
    | PatchView | 659 | 23,334 | 2333673278 |
    | ActionBubble | 738 | 25,179 | 3103787523 |
    | Stall | 483 | 15,923 | 938330828 |
    | Satchel | 717 | 25,810 | 1332011498 |
    | Balance | 439 | 16,408 | 459288354 |

  - The other five hashed files: Podium, Notify, WeighQueue, ClientState and FairClient.
Play session: none (get_studio_state: Edit, Edit datamodel only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Confirmed in reports/last-gate.json, committed in 0e9a443:
  - The run at 2026-10-13T05:52:24.783Z on the mirror written at 05:52:23.833Z.
  - 40 files, 0 findings, 0 blocking.
- My replacement blocks below are lint-clean:
  - I applied them by line range to scratch copies of the five files they touch: scratchpad\rev56b\fix\src, using scratchpad\rev56b\apply.mjs.
  - They pass stylua --check and selene with the game's stylua.toml and selene.toml: 0 errors, 0 warnings.
  - Nothing was written to Studio or the repo.

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 4)

#1 [MEDIUM]: The result card stays on screen over a stall or satchel opened during its hold, so the weigh-off card can sit on the Treats tab's Robux prices
Location: StarterPlayer.StarterPlayerScripts.Client.ContestCard:668 (init's Panel handler; leave 355-389, tryShow 425-446)   (mirror: StarterPlayer/StarterPlayerScripts/Client/ContestCard.luau:668)
Expected: the architecture-v2-drop2 Content Label rule, "nothing contest-related sits near a Robux price". A6: the card is never up over an open stall or satchel; it waits up to CardPanelWaitSeconds, then drops.   Actual: the panel rule is checked only before the card shows (tryShow 434-443).
  - The Panel handler is `tryShow`, which returns while `_showing`. A panel opened during the card's SettleSeconds + CardHoldSeconds (4.35 s) leaves the card and its mini podium up.
  - MomentGui draws at DisplayOrder 40, over SatchelGui and StallGui at 30 (Studio Edit read).
  - At 844x390 the card and the mini podium lie on the satchel's tab row:
    - card: x 55-355, y 119-159;
    - mini podium: x 363-629, y 119-192;
    - satchel: 490x258 at x 166-656, y 120-378; its tabs: x 174-615, y 122-166, with Treats, Gift and Ribbons under the mini podium.
  - Neither the card nor the mini podium is Active. BagButton (x 762-826) and the tabs still take taps.
  - So Bag, then Treats, within the hold puts "+N coins", the rosette and other players' names over the Treats page and its Robux prices.
Impact: for up to 4.35 s the prize card overlaps the paid Treats list. That breaks the Minimal plan's own rule (the task's kid-safety item 9). With any panel open, the card also covers the satchel's tabs and the top of the page.
Fix: luau-scripter — in ContestCard.init, make the Panel handler send a showing card off (leave) when a panel opens, as a full weigh-in already does, and refresh leave's comment.
Current code:
```lua
	ClientState.on(Section.Panel, tryShow)
```
Replacement code (complete block, paste as-is):
```lua
	ClientState.on(Section.Panel, function()
		if _showing and ClientState.openPanelName() ~= nil then
			-- A panel opened over the card (MomentGui draws above SatchelGui and StallGui): the card
			-- leaves into the marker at once, so nothing contest-related stays beside the Treats tab's
			-- Robux prices (architecture-v2-drop2 Content Label) and no panel is covered.
			leave(_showToken)
		end
		tryShow()
	end)
```
Current code (leave's comment, 352-354):
```lua
-- The card leaves into the round marker (leave, its centre toward the marker's, PopScale to 0.2),
-- then hides; the marker appears on the first result, or pops. A full weigh-in that starts while the
-- card holds sends it off at once: the moment's banners take the same slot.
```
Replacement code:
```lua
-- The card leaves into the round marker (leave, its centre toward the marker's, PopScale to 0.2),
-- then hides; the marker appears on the first result, or pops. A full weigh-in that starts while the
-- card holds sends it off at once (the moment's banners take the same slot), and so does a stall or
-- satchel that opens over it.
```
Notes:
- On a first result, leave still stages and reveals the marker. On Treats it stays hidden and appears at full size when Treats closes (Hud:644-648).
- The coin flight still runs at its own delay, and the Contest holder still clears by 3.5 s.
- CardCount still counts the card. A panel can cut CardKind "First" to LeaveSeconds, so the walkthrough's step 8 can also read CardCount ≥ 1.
- If the Game Master wants the card to stay over the other tabs and the stall, the minimum fix is the same block with the condition `Satchel.currentTab() == "Treats"`. ContestCard then requires Client.Satchel. There is no require cycle: Satchel requires only ClientState, Fx, PatchView, RibbonsPage, Sfx and Trail.

#2 [LOW]: A top-three harvest in the last ~2.4 s before a weigh-off shows its pumpkin twice through the ceremony (scale and podium)
Location: StarterPlayer.StarterPlayerScripts.Client.Podium:504-533 (drawNow, called from Podium.ceremony 897-899), with Client.WeighIn:797-800 (the hand-over waits for Podium.ownsShow)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Podium.luau:506)
Expected: one pumpkin at a time (decision 17; WeighIn's header: "the player's pumpkin is never in two places").   Actual: drawNow places such an entry without calling own(show), so the pumpkin shows on the scale and on the podium.
  - The case is an entry whose arc is still pending when row 26 arrives: its show landed less than PodiumHopAfterLandSeconds before the boundary, or this player's own moment had not reached its 2.4 s hop.
  - Every client then sees the server's show on the scale and the same pumpkin hopping on its step at 0.4-1.4 s. The show lives FlightSeconds + ScaleShowSeconds = 6.6 s from its harvest (StageService 508-557).
  - On the harvester's client, WeighIn's copy also stays: the hop is skipped (inCeremony), and onRender's hand-over needs ownsShow. Cleanup then unhides the show.
Impact: in the signature moment, the same pumpkin stands on the scale and on the podium for up to ~4.6 s. Cosmetic. The window is a harvest in the last ~2.4 s of a round, the minute HostCall invites players to weigh.
Fix: Game Master decides between two options; Podium is part A's module, so merge with its review.
  - Keep it: decision 12 already lets a weigh hold the scale at the boundary.
  - One pumpkin: luau-scripter makes drawNow own each drawn player entry's show (the code below).
    - WeighIn's existing hand-over (797-800) then removes the harvester's copy when row 26 arrives.
    - The pumpkin leaves the scale for its step at once, without an arc.
    - The display keeps the weigh's name and weight (decision 12).
Current code:
```lua
-- The standings at once, without motion: the first data (a joiner's view, a frozen podium too) and a
-- ceremony row that came before the last arrival was drawn.
local function drawNow(podium: { PodiumPlace }, roundEndsAt: number)
	local onPodium: { [number]: boolean } = {}
	for index = 1, PLACES do
		local entry = podium[index]
		local shown = if keyOf(entry) then entry else nil
		local display = _displays[index]
		_shown[index] = shown
		if display then
			display.move = nil
			if shown then
				dress(display, shown)
				put(display, seat(index), displayScale(shown.lbs))
				setFade(display, 0)
				if shown.userId == 0 then
					onPodium[shown.grower] = true
				end
			else
				setFade(display, 1)
			end
			setHooks(display, shown)
		end
		writePlate(index, shown)
	end
	for grower in _trolleys do
		fadeTrolley(grower, if onPodium[grower] then 1 else 0, false)
	end
	setShownRound(roundEndsAt)
end
```
Replacement code (complete function, paste as-is):
```lua
-- The standings at once, without motion: the first data (a joiner's view, a frozen podium too) and a
-- ceremony row that came before the last arrival was drawn. A player's pumpkin drawn here stands on its
-- step from now: its show on the scale hides (owned), and WeighIn hands its copy over (one pumpkin).
local function drawNow(podium: { PodiumPlace }, roundEndsAt: number)
	local onPodium: { [number]: boolean } = {}
	for index = 1, PLACES do
		local entry = podium[index]
		local shown = if keyOf(entry) then entry else nil
		local display = _displays[index]
		_shown[index] = shown
		if display then
			display.move = nil
			if shown then
				dress(display, shown)
				put(display, seat(index), displayScale(shown.lbs))
				setFade(display, 0)
				if shown.userId == 0 then
					onPodium[shown.grower] = true
				else
					local show = showOf(shown)
					if show then
						own(show)
					end
				end
			else
				setFade(display, 1)
			end
			setHooks(display, shown)
		end
		writePlate(index, shown)
	end
	for grower in _trolleys do
		fadeTrolley(grower, if onPodium[grower] then 1 else 0, false)
	end
	setShownRound(roundEndsAt)
end
```

#3 [LOW]: hopFrom takes any entry of the player, so a second harvest that raised the entry turns the first pumpkin's hop into the second pumpkin, and the second weigh-in's copy vanishes
Location: StarterPlayer.StarterPlayerScripts.Client.Podium:927-945 (hopFrom) and 627-641 (ownJoinWaits); Client.WeighIn:559-571 (hop)   (mirror: StarterPlayer/StarterPlayerScripts/Client/Podium.luau:930)
Expected: at 2.4 s this weigh's pumpkin arcs to its step (A3), and a weigh-in's copy leaves the scale only by that arc.   Actual: three gaps:
  - (a) Any entry matches. `listed` (Podium:934-937) matches any podium entry with this UserId, not this weigh's lbs. If harvest B raised the entry during weigh-in A, A's hop arcs a display dressed as B from A's pose: arrivalOf takes the hand-over, and join dresses the listed entry. LastHop gets A's rank.
  - (b) B pops on early. afterFull starts the queued full weigh-in B through task.delay (WeighQueue:77-87), so at least one render step runs with no moment. ownJoinWaits (momentRunning, Podium:630) then lets tryDiff pop B's entry onto its step before B's moment begins.
  - (c) B's copy vanishes. At B's 2.4 s, hopFrom finds the entry listed and sets _handOver. applyDiff finds it already drawn (no join), and hopFrom still returns true, so WeighIn destroys B's copy with nothing arcing.
  - To reach this, a second Garden_Harvest must be sent before the first group arrives (the bubble and the prompts lock once the moment begins). That needs a round trip above the 0.4 s rate limit.
Impact: rare (slow connections) and cosmetic:
  - one pumpkin changes crop mid-hop;
  - the next one pops onto the podium early, then vanishes from the scale.
Fix: luau-scripter — in one write (WeighIn.hop is hopFrom's only caller):
  - key hopFrom on (userId, lbs), and re-arc an entry that is already drawn;
  - let ownJoinWaits hold through the moment lock (ClientState.busy);
  - pass the weigh's lbs from WeighIn.hop.
Current code (Podium 927-945):
```lua
-- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: it hops onto its step from cframe.
-- False, and nothing is taken, while a ceremony runs (the re-fill takes it then) or when the shown
-- podium holds no entry of that player (pushed off meanwhile): WeighIn keeps its copy.
function Podium.hopFrom(userId: number, cframe: CFrame): boolean
	if Podium.inCeremony() then
		return false
	end
	local listed = false
	for _, entry in ClientState.contest().podium do
		listed = listed or (entry.userId == userId and keyOf(entry) ~= nil)
	end
	if not listed then
		return false
	end
	_handOver = { userId = userId, cframe = cframe, at = os.clock() }
	_diffDueAt = os.clock()
	tryDiff()
	return true
end
```
Replacement code (complete function, paste as-is):
```lua
-- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: the entry of exactly this weigh
-- (userId and lbs) hops onto its step from cframe. False, and nothing is taken, while a ceremony runs
-- (the re-fill takes it then) or when the shown podium no longer holds this weigh's entry (pushed off,
-- or replaced by a heavier harvest since): WeighIn keeps its copy. An entry already drawn (it popped on
-- between two moments) arcs again from cframe, so the copy never just vanishes from the scale.
function Podium.hopFrom(userId: number, lbs: number, cframe: CFrame): boolean
	if Podium.inCeremony() then
		return false
	end
	local key = string.format(KEY_PLAYER_FORMAT, userId, lbs)
	local listed = false
	for _, entry in ClientState.contest().podium do
		listed = listed or keyOf(entry) == key
	end
	if not listed then
		return false
	end
	for index = 1, PLACES do
		local drawn = _shown[index]
		if drawn and keyOf(drawn) == key then
			local scale = PumpkinLook.scaleFor(drawn.lbs)
			join(
				index,
				drawn,
				{ kind = "arc", cframe = cframe, scale = scale, show = showOf(drawn) }
			)
			return true
		end
	end
	_handOver = { userId = userId, cframe = cframe, at = os.clock() }
	_diffDueAt = os.clock()
	tryDiff()
	return true
end
```
Current code (Podium 627-641):
```lua
-- This player's own new entry waits while their weigh-in moment runs, unless WeighIn handed its
-- pumpkin over (hopFrom): the moment owns that shot, and a first weigh-in stays quiet.
local function ownJoinWaits(podium: { PodiumPlace }): boolean
	if not ClientState.momentRunning() then
		return false
	end
	local handOver = _handOver
	local handed = handOver ~= nil and os.clock() - handOver.at <= HAND_OVER_KEEP_SECONDS
	for _, entry in newEntries(podium) do
		if entry.userId == localPlayer.UserId then
			return not handed
		end
	end
	return false
end
```
Replacement code (complete function, paste as-is):
```lua
-- This player's own new entry waits while their weigh-in moment runs and through the moment lock
-- after it (a queued full weigh-in starts inside it), unless WeighIn handed its pumpkin over
-- (hopFrom): the moment owns that shot, and a first weigh-in stays quiet.
local function ownJoinWaits(podium: { PodiumPlace }): boolean
	if not ClientState.busy() then
		return false
	end
	local handOver = _handOver
	local handed = handOver ~= nil and os.clock() - handOver.at <= HAND_OVER_KEEP_SECONDS
	for _, entry in newEntries(podium) do
		if entry.userId == localPlayer.UserId then
			return not handed
		end
	end
	return false
end
```
Current code (WeighIn 559-571):
```lua
-- PodiumHopAtSeconds (2.4 s): a top-three pumpkin hops from the scale onto its podium step (Podium
-- arcs it from the copy's pose; PodiumHop plays on landing). While a ceremony runs it waits for the
-- podium's re-fill instead (A3), and nothing goes when the podium does not take it.
local function hop(run: Run)
	local rank = contestRank(run.weigh)
	local copy = run.copy
	if run.hopped or copy == nil or rank < 1 or rank > PODIUM_PLACES or Podium.inCeremony() then
		return
	end
	if Podium.hopFrom(localPlayer.UserId, copy:GetPivot()) then
		handOver(run, rank)
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- PodiumHopAtSeconds (2.4 s): a top-three pumpkin hops from the scale onto its podium step (Podium
-- arcs it from the copy's pose; PodiumHop plays on landing). While a ceremony runs it waits for the
-- podium's re-fill instead (A3), and nothing goes when the podium does not take it (this weigh's own
-- entry only: a heavier harvest since replaced it).
local function hop(run: Run)
	local rank = contestRank(run.weigh)
	local copy = run.copy
	if run.hopped or copy == nil or rank < 1 or rank > PODIUM_PLACES or Podium.inCeremony() then
		return
	end
	if Podium.hopFrom(localPlayer.UserId, run.weigh.lbs, copy:GetPivot()) then
		handOver(run, rank)
	end
end
```

#4 [LOW]: Two per-frame allocations added to onRender paths
Location: StarterPlayer.StarterPlayerScripts.Client.ActionBubble:497-516 and 558-561; Client.WeighIn:102 and 160-166   (mirror: StarterPlayer/StarterPlayerScripts/Client/ActionBubble.luau:499)
  - ActionBubble's hudRow is run by place every frame the bubble shows.
  - WeighIn's ownShow is run by onRender every frame of a full moment that has a copy.
Expected: no per-frame allocation in onRender paths (task item 10; B13).   Actual:
  - hudRow builds a { left, right, bottom } table and two Vector2 results per HUD element every frame;
  - ownShow formats "Show_<UserId>" every frame of a moment.
Impact: steady garbage on phones while the bubble shows, which is most of the time at the patch. Small per frame.
Fix: luau-scripter — return four numbers from hudRow, and build the own show's name once.
Current code (ActionBubble 497-516):
```lua
-- The HUD row's span in this gui's pixels (its left, right and bottom edges) over the purse, chip and
-- marker that show, or nil when none shows.
local function hudRow(): { left: number, right: number, bottom: number }?
	local origin = _gui.AbsolutePosition
	local row: { left: number, right: number, bottom: number }? = nil
	for _, element in _hudRow do
		if element.Visible then
			local low = element.AbsolutePosition - origin
			local high = low + element.AbsoluteSize
			if row then
				row.left = math.min(row.left, low.X)
				row.right = math.max(row.right, high.X)
				row.bottom = math.max(row.bottom, high.Y)
			else
				row = { left = low.X, right = high.X, bottom = high.Y }
			end
		end
	end
	return row
end
```
Replacement code (complete function, paste as-is):
```lua
-- The HUD row's span in this gui's pixels over the purse, chip and marker that show: whether any
-- shows, then its left, right and bottom edges. Four numbers, so the per-frame placement builds no
-- table.
local function hudRow(): (boolean, number, number, number)
	local origin = _gui.AbsolutePosition
	local shows, left, right, bottom = false, math.huge, -math.huge, -math.huge
	for _, element in _hudRow do
		if element.Visible then
			local position, size = element.AbsolutePosition, element.AbsoluteSize
			shows = true
			left = math.min(left, position.X - origin.X)
			right = math.max(right, position.X - origin.X + size.X)
			bottom = math.max(bottom, position.Y - origin.Y + size.Y)
		end
	end
	return shows, left, right, bottom
end
```
Current code (ActionBubble 558-561, inside place):
```lua
	local row = hudRow()
	if row and x + half.X > row.left and x - half.X < row.right then
		y = math.max(y, row.bottom + margin + half.Y)
	end
```
Replacement code:
```lua
	local rowShows, rowLeft, rowRight, rowBottom = hudRow()
	if rowShows and x + half.X > rowLeft and x - half.X < rowRight then
		y = math.max(y, rowBottom + margin + half.Y)
	end
```
Current code (WeighIn 102):
```lua
local localPlayer = Players.LocalPlayer
```
Replacement code:
```lua
local localPlayer = Players.LocalPlayer
local OWN_SHOW_NAME = string.format(SHOW_FORMAT, localPlayer.UserId) -- this player's scale show
```
Current code (WeighIn 160-166):
```lua
-- This player's scale show (Workspace.Runtime.ScaleShow.Show_<UserId>), or nil.
local function ownShow(): Instance?
	local shows = _shows
	return if shows
		then shows:FindFirstChild(string.format(SHOW_FORMAT, localPlayer.UserId))
		else nil
end
```
Replacement code (complete function, paste as-is):
```lua
-- This player's scale show (Workspace.Runtime.ScaleShow.Show_<UserId>), or nil. onRender asks every
-- frame of a moment, so the name is built once.
local function ownShow(): Instance?
	local shows = _shows
	return if shows then shows:FindFirstChild(OWN_SHOW_NAME) else nil
end
```

#5 [LOW]: The result card and Notify's NoticeCard can be on screen together, overlapping
Location: StarterPlayer.StarterPlayerScripts.Client.ContestCard:137, 423-446 (tryShow), 495-498, 661; Client.Notify:90-95 (showNext; part A's module)   (mirror: StarterPlayer/StarterPlayerScripts/Client/ContestCard.luau:431)
Expected: one card in that corner of MomentGui at a time.   Actual: tryShow waits for the moment lock and for panels, but showNext waits for the moment lock only.
  - At 844x390 the NoticeCard covers the right part of the card and all of its mini podium:
    - NoticeCard: Position {0.5,0,0.3,0}, AnchorPoint (0.5,0), AR 5.263, ZIndex 20; x 222-622, y 117-193.
    - Card: x 55-355, y 119-159, ZIndex 5.
  - A PurchaseThanks (after a Treats purchase), PassActive or NotSaved notice overlaps the card if it is up when the card comes due, or arrives during the card's hold.
Impact: cosmetic and rare (a notice within seconds of a result).
Fix: luau-scripter — make the card wait while the NoticeCard shows, give ContestCard a showing() function, and make Notify's showNext wait while a card shows (Notify.onSecond already retries every second).
Current code (ContestCard 137):
```lua
local _display: BasePart? = nil
```
Replacement code:
```lua
local _display: BasePart? = nil
local _notice: GuiObject? = nil -- Notify's NoticeCard: it shares this corner of MomentGui
```
Current code (ContestCard 423-446):
```lua
-- The next result shows once its time came, no moment holds the lock and no panel is open; a panel
-- that stays open CardPanelWaitSeconds drops it.
function tryShow()
	local result = _queue[1]
	if _showing or result == nil then
		return
	end
	local now = os.clock()
	if now < result.showAt or ClientState.busy() then
		return -- its own timer, section Moment or the next second calls again
	end
	if ClientState.openPanelName() ~= nil then
		local since = result.panelSince or now
		result.panelSince = since
		if now - since >= Tuning.CardPanelWaitSeconds then
			table.remove(_queue, 1)
			drop()
			tryShow()
		end
		return
	end
	table.remove(_queue, 1)
	show(result)
end
```
Replacement code (complete function, paste as-is):
```lua
-- The next result shows once its time came, no moment holds the lock, no notice is up and no panel
-- is open; a panel that stays open CardPanelWaitSeconds drops it.
function tryShow()
	local result = _queue[1]
	if _showing or result == nil then
		return
	end
	local now = os.clock()
	local notice = _notice
	if now < result.showAt or ClientState.busy() or (notice ~= nil and notice.Visible) then
		return -- its own timer, section Moment or the next second calls again
	end
	if ClientState.openPanelName() ~= nil then
		local since = result.panelSince or now
		result.panelSince = since
		if now - since >= Tuning.CardPanelWaitSeconds then
			table.remove(_queue, 1)
			drop()
			tryShow()
		end
		return
	end
	table.remove(_queue, 1)
	show(result)
end
```
Current code (ContestCard 495-498):
```lua
-- The recorded calls, oldest first (a copy).
function ContestCard.calls(): { Call }
	return table.clone(_calls)
end
```
Replacement code:
```lua
-- The recorded calls, oldest first (a copy).
function ContestCard.calls(): { Call }
	return table.clone(_calls)
end

-- Whether a card is on screen (Notify holds its calm notice until the card has left).
function ContestCard.showing(): boolean
	return _showing
end
```
Current code (ContestCard 661, in init):
```lua
	_display = ClientState.mapPart({ "Hub", "WeighStage", "ScaleDisplay" })
```
Replacement code:
```lua
	_display = ClientState.mapPart({ "Hub", "WeighStage", "ScaleDisplay" })
	_notice = ClientState.find(momentGui, "NoticeCard", "GuiObject")
```
Current code (Notify 90-95):
```lua
-- One calm card at a time, never during a moment (the moment lock).
function showNext()
	local card = _card
	if card == nil or _showing or #_notices == 0 or ClientState.busy() then
		return
	end
```
Replacement code (the rest of showNext is unchanged):
```lua
-- One calm card at a time, never during a moment (the moment lock) or over a weigh-off result card.
function showNext()
	local card = _card
	if card == nil or _showing or #_notices == 0 or ClientState.busy() or ContestCard.showing() then
		return
	end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:385 (the server is unchanged since re-review 52). The only PurchaseFinished handler is the server's PromptGamePassPurchaseFinished (MonetizationService:386); no client file has one. Satchel.buy (251-258) only prompts.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading; contest rewards are deterministic coins.
- Free text between players: none. There is no TextBox in any script, or in StarterGui, ReplicatedStorage, ServerStorage or Workspace (Studio Edit scan: 0). DisplayNames appear only in fixed templates: the card's mini-podium NameLabel (ContestCard:292-298), filled from Podium.snapshot (Player by UserId, else PlateNameAway or the FairGrowers name).
- Client-supplied amount/reward/position/outcome: none.
  - The 8 FireServer sites are textually unchanged: ActionBubble 358, 364, 370, 376, 382; Satchel 147, 669; Stall 251. No remote was added.
  - Every contest element draws only server attributes or rows 25-28. The ripe medal's rank is a local estimate that is never sent.

VERIFIED CORRECT:
- Security:
  - The diff 6ab59b9..0e9a443 has no FireServer line and no remote change (remote-audit: handlers 7, callers 8).
  - Notify validates rows 25-28 as finite numbers before routing them (268-291). ContestCard only displays them (result 467-493, dress 177-226).
  - Kid-safety item 9:
    - No countdown numbers: the marker has pips only, the card shows coins and lbs, and StallLeft is stock.
    - All copy comes from Content.Copy by key.
    - Nothing pressures.
    - The marker hides on Treats (Hud:129-131, 839-843); the card does not yet (issue #1).
- Data:
  - The client writes nothing server-owned.
  - The purse always counts to ClientState.coins() (Hud countTo 260-290), so a holder can delay a count but never double it. The card never computes coins; it shows row 28's b.
  - The Ribbons tab's dot is session-only (Satchel `_rosetteDot`).
- Memory and lifecycle (task items 1-8 and 10):
  - WeighIn (item 1):
    - The timeline (573-626) runs in this order:
      - the host line at HostLineAtSeconds 1.4 (599-602), before the ribbon at 2.0;
      - the place tag at PlaceTagAtSeconds 2.0 (607-610). contestRank (518-520) returns 0 on a first weigh-in or with no ContestEntry, so there is no tag and LastPlaceTag stays 0 (reset at beginFull, 677);
      - the hop at PodiumHopAtSeconds 2.4 (611-614). hop (562-571) needs rank 1-3, not Podium.inCeremony(), and hopFrom returning true;
      - handOver (545-557) destroys the copy and the pin, sets LastHop, and moves the return to ReturnAtPlacedSeconds 3.4;
      - the return loop (620-625) re-reads run.returnSeconds, so a hand-over during the 3.0 wait moves the return to 3.4. A waitUntil that returns at once always meets the check, so the loop cannot spin.
    - Skip (883-907): placeTag(run, true) settles a running tag or creates it at rest; hop hands over at once; finish follows after CoinFlySeconds.
    - The watchdog (790-794) uses run.returnSeconds: it fires at 5.6 s, or 6.0 s after a hop.
    - Cleanup (266-295) destroys run.tag with the overlay, pin and copy. unhide (169-173) keeps Podium-owned shows hidden, and startFull's failure path (730-733) and hideOwnShow's delayed unhide (774-780) use it too.
    - Part 1's ISSUE #1 (797-800): the first frame Podium owns this player's show with the weigh's lbs, the copy and pin go. The re-fill's join through arrivalOf(entry, true) is what owns the show. Report 54 logged the hand-over 0.04 s after the re-fill took the show.
    - Camera: every exit reaches done (300-319), which restores the camera to Custom:
      - the normal return, skip, and the timeline's pcall (698-704);
      - a respawn (922-930), the watchdog, and startFull's failure path;
      - a throw in the skip handler's new placeTag or hop leaves run.skipped set, so the watchdog closes the run at most 6.0 s after its start.
    - Banners slide in from BANNER_FROM_X -0.5 (92, used by setBanner 182-203). The card uses SLIDE_FROM_X -0.5 (ContestCard:77).
    - The Weigh purse holder is taken at beginFull (671) and released by the coin flight (357-359), or by cleanup when no coins flew (288-292).
  - ContestCard (item 2):
    - Timing (467-493):
      - A row 28 that arrives within CEREMONY_TIE_SECONDS (3 s) of a row 26 is due ResultAtSeconds (2.4 s) after that row. Otherwise it is due 2.4 s after itself, with endsAt 0 (B4).
      - tryShow (425-446) waits for that time, for ClientState.busy() (a moment plus the ShowWaitSeconds lock), and for an open panel.
      - The panel wait starts at the first blocked check (panelSince). After CardPanelWaitSeconds (20 s), drop releases the Contest holder, wiggles the bag and reveals the marker. Notify has already set the tab dot (222-224).
      - Retries come from section Moment, section Panel, the card's own timer and onSecond.
    - The three forms (399):
      - Placed for place 1-3. Otherwise First when row 27 came: `_firstPending` is set at 27, cleared at each 26, and consumed by 28. Otherwise Thanks.
      - Copy keys: CardPlaced/CardPlacedDetail, CardFirst/CardFirstDetail, CardThanks/CardThanksDetail. Their placeholders match (Content:583-588).
      - Prize or Thanks plays at show. The colours follow handoff 2. The rosette is the place's, else the entry ribbon.
    - The Contest purse holder:
      - It is taken at row 28 (478). Row 28 arrives before the grant's Coins change (re-review 52: 28 → Coins → 18 → 4 at a boundary harvest), so the sale and the prize carried in that Coins change wait too.
      - It is released when the 8 coins land (flights 341-346; show + 0.35 + 0.5 = 3.25 s after row 26), or by Hud's own 3.5 s clear, which counts with the Coins sound.
      - When the hold has already run out, the card flies only the rosette (348).
    - The mini podium (254-313):
      - It shows only beyond CardMiniPodiumBeyondStuds (60) of ViewMark (flatDistance; math.huge with no character), and only when Podium.snapshot().endsAt is this result's ceremony.
      - Names come from the snapshot taken at row 26: the Player by UserId, else PlateNameAway or the FairGrowers name. The viewer's own row is #c8473a.
      - Text is 14 px × clamp(height / 72.9, 1, 1.35).
      - The decision 14 #1 flip on touch screens (306-312) uses ActionBubble's zone model (meetsMoveZone 230-250) and sets AnchorPoint (0, 1), Position {1, 8, 1, 0}.
    - Hooks: CardKind is set at show and cleared at leave's end (409, 384); CardCount counts shown cards (410).
    - The place tag (554-612):
      - It is a clone of Assets.Ui.PlaceTag, adorned to ScaleDisplay, under PlayerGui.
      - Ranks 1-3 show the Medal with PlaceSoFar; other ranks show EntryIcon with PlaceEntered.
      - It drops in with settle: Size 0.85 → 1 and SizeOffset Y ×0.4 → home. This is a Size tween, not a UIScale (decision 14 #2, report 54's probe). Then the PlaceTag sound and the float swing (527-549).
      - settleTag cancels the tweens and sets the rest pose (503-511). The motion entry clears on Destroying (589-591), and WeighIn destroys the clone in cleanup.
    - The queue holds one entry per row 28, removed when shown or dropped:
      - A card waits at most a moment chain plus 20 s, so cards from different rounds cannot pile up.
      - An older card never borrows a newer snapshot (the endsAt test, 263).
      - `_calls` keeps the newest 20 (147-152).
  - Hud (item 3):
    - Named holders (306-323):
      - Each take stores its own token and schedules its own clear. A holder taken twice keeps the newest timer, and one release clears it.
      - The purse counts only when no holder is left (292-301), and always to Coins.
      - Weigh, Quick (WeighQueue:134-138, 181-183) and Contest each release only their own name.
    - The marker:
      - It is hidden at init (759) and visible only through markerInRow (`_markerOn` or `_staged`, 129-131).
      - onRibbons turns it on at a join with ContestEntered ≥ 1 (591-607; once per join, after ClientState.ribbons() is published).
      - markerIcon stages it at 0.01 for the card to aim at (611-626), and revealMarker turns it on (630-649). Their only callers are ContestCard.leave and drop, which run after a ContestResult. So no path shows the marker before the first result (the blind-play fail condition).
    - The pips:
      - LanternsLit follows ContestRound.lanternsLit, once per server second and on section Contest, written on change (552-578).
      - MarkerPlace is 0, 1-3 or 4 (486-529).
      - The glow fires only on the 4 → 5 change (575-577); a join starts at -1, so it never glows on arrival.
      - weighOffPulse runs at row 26 (652-654; Notify:217).
    - The tap plays UiTap, bumps, and calls Trail.show(ViewMark, "Podium") (581-588).
    - Step-aside and step-back follow the chip (446-481).
    - Hidden while Satchel.currentTab() is "Treats" (839-843). Satchel marks section Panel on open, close and every tab change (345-347).
    - layoutTop (169-202):
      - It centres the purse, chip and marker from unscaled sizes (AbsoluteSize / max(Scale, 0.01)), with a gap of 10 × purse height / 50. The marker is placed by its centre.
      - Pops start at 0.01 (reveal 229, markerIcon 619, revealMarker 645).
      - relayout runs only on an unscaled change above 1 px (205-219).
    - Ghost and Flag (338-377): Ribbon goals only, shown when ghost > progress + 0.01, at Size (ghost, 1) and Position (ghost, 0.5) in the Fill's colour. Running tweens are cancelled first.
  - GoalPicker (item 4): the diff is only Goal.ghost (41), ghost = best = standing (123, 130-131) and the update test (354). Candidates, pick, the hold, SwitchMargin and the done lines are byte-identical.
  - PatchView (item 5):
    - medalPlace (370-380) shows a medal only when all of these hold:
      - ContestEntered ≥ 1 (through ClientState.ribbons);
      - the podium is not frozen;
      - the pumpkin is ripe and its lbs are above ContestEntryLbs;
      - ContestRound.rankFor(lbs, the shown podium, own UserId) ≤ 3. rankFor skips the viewer's own entry and empty places.
    - renderMedals (384-415) writes per slot only when (model, place) changes, and pops 1.15.
    - It covers own slots only (ClientState.slotRefs over serverModel of the bound patch), so never someone else's pumpkin.
    - It runs each server second (437), on slot changes (633), and on sections Contest and Ribbons (635-637). Far compact tags hide Details.
  - ActionBubble (item 6):
    - GainLabel is visible exactly when remaining ≤ 0 and waterGain > 0 (247-253), with the WaterGain copy.
    - The #15 clamp (556-561) runs after the edge clamps and before the touch zones, which still win (562-572).
    - KeyHint over GainLabel (report 54 ISSUE #1): no code change; ui-designer moves one of them.
      - KeyHint is ZIndex 6, Position {0,-6,0.3641,0}, a square 0.2439 of the button's height. GainLabel is ZIndex 5, centred at Y 0.64, 1.38 × the button's width, Y 0.524-0.756. The hint overlaps the left of GainLabel's box.
      - A static move by ui-designer clears it for every input.
      - Hiding the hint in code would drop the R hint exactly while watering is ready.
  - Stall (item 7):
    - The packets and StockLeft come from left(crop) = listed − bought this window (86-91, 104-120).
    - StockLeft is hidden at 0, where Sold out takes over unchanged (121-124).
    - The FireServer at 251 is unchanged.
  - Satchel and RibbonsPage (item 8):
    - Satchel:
      - TABS gains Ribbons (39). Selecting it clears the dot and renders the page (340-344). A tab change marks section Panel (345-347).
      - currentTab (355-357); noteRosette sets the dot, or re-renders the page when its tab is open (443-450); LooksNote is set at init (573).
      - Gift_Claim (669) and Garden_Plant (147) are unchanged. No TextBox.
    - RibbonsPage follows decision 15:
      - White's LbsLabel is "" (84-86).
      - Rosettes at 0 show the Picture at 0.64 and "×0" in #9a8268 (116-125).
      - Gold shows "×k" from RibbonLadder's ordinals for k ≥ 2 (90-97).
      - Heaviest is hidden before the first weigh-in (136).
  - Performance and memory (item 10):
    - Hud and ContestCard do no per-frame work, and the medals run once per second.
    - Every table is bounded: `_calls` (20), the card queue, `_holders` (3 names), `_tagMotion` (cleared on Destroying), `_medals` (≤ 5, cleared on bind).
    - Tweens are cancelled: Hud's `_moves` and its fill, ghost and flag tweens, and ContestCard's tag tweens. A newer tween on the same property replaces the card's slide.
    - The two per-frame allocations are issue #4.
- Cross-system (14 points):
  1. WeighIn ↔ Podium: hopFrom, inCeremony and ownsShow, and the re-fill's arrivalOf, join and own (Podium 347-357, 413-459, 828-860, 930-956).
  2. ContestCard ↔ Podium: snapshot and viewMark (959-966); names are snapshotted at row 26 (878-896).
  3. Podium's ceremony drawNow and ownJoinWaits (issues #2 and #3).
  4. Notify's rows 26-28 (214-224), as review 50's step-5 items 1-2 require:
     - 26 → Podium.ceremony, ContestCard.noteCeremony and Hud.weighOffPulse;
     - 27 → firstEntry;
     - 28 → result, plus Satchel.noteRosette for a place.
  5. Notify's NoticeCard (90-118) against the card's corner (issue #5).
  6. ClientState: busy, momentRunning, openPanelName, contest (frozen = PodiumRoundEndsAt ~= ContestEndsAt, review 50 item 6), ribbons, copy and fill, flatDistance, setHook.
  7. WeighQueue: the Quick holder and afterFull's queued start (77-87, 134-183).
  8. FairClient: RibbonsPage starts between Stall and Satchel (146-150). The render steps hold WeighIn, and the second steps hold Hud, PatchView and ContestCard (183-206).
  9. StageService's show (startShow 508-557): each harvest's model is renamed Show_<UserId> with Lbs and LandAt, the previous show is destroyed, and endShow runs 6.6 s later. So Podium's ownership never carries over to a new show.
  10. ContestRound: rankFor, and lanternsLit with a fractional ContestCeremonyUntil (safe: `now < ceremonyUntil`).
  11. Content: every copy key used exists with matching placeholders (Copy 521-598). The hook names CardKind, CardCount, LastPlaceTag, LastHop, LanternsLit and MarkerPlace match (732-737).
  12. Fx: popIn sets the Scale, then tweens; bump pops, then settles (100-118).
  13. Balance: the ten new keys equal B12, each is read at the line shown, and Balance stays deep-frozen.

      | Key | Value | Read at |
      |---|---|---|
      | Contest.ResultAtSeconds | 2.4 | ContestCard 480 |
      | Contest.CardHoldSeconds | 4 | ContestCard 412 |
      | Contest.CardPanelWaitSeconds | 20 | ContestCard 437 |
      | Contest.CardMiniPodiumBeyondStuds | 60 | ContestCard 261 |
      | Contest.PurseHoldMaxSeconds | 3.5 | Hud 310 |
      | Contest.MarkerGlowSeconds | 1.2 | Hud 543 |
      | WeighIn.HostLineAtSeconds | 1.4 | WeighIn 599 |
      | WeighIn.PlaceTagAtSeconds | 2.0 | WeighIn 607 |
      | WeighIn.PodiumHopAtSeconds | 2.4 | WeighIn 611 |
      | WeighIn.ReturnAtPlacedSeconds | 3.4 | WeighIn 547 |

  14. The Studio GUI (Edit read):
      - DisplayOrders: HudGui 10, ActionGui 20, SatchelGui and StallGui 30, MomentGui 40 (MomentGui ignores the inset).
      - ContestCard: {0.065,0,0.305,0} × {0.45,0,0.104,0}, AR 7.4, max 405 × 54.7. MiniPodium: {1,8,0,0} × {0.887,0,1.8,0}.
      - NoticeCard: ZIndex 20.
      - RoundMarker: an ImageButton with UiSkipAnim true.
      - PlaceTag: 184 × 48, SizeOffset (0, -0.5), AlwaysOnTop, MaxDistance 200.
      - No TextBox, no Dev* attribute, and no ServerStorage.AgentHelpers.
- Conventions:
  - --!strict is line 1 of all 9 scripts and Balance; task.* only.
  - No wait(, spawn(, delay(, loadstring, TODO or InvokeServer in client code.
  - Module constants are named and come from B4 or the handoff (CEREMONY_TIE_SECONDS, SLIDE_FROM_X, TAG_FROM_SHARE, MARKER_PEAK and others). Tunables are in Balance.
- Not confirmed:
  1. Issue #1 in play:
     - Steps: with DevContestRoundSeconds 60 and a thanks entry, during a card's hold tap HudGui.BagButton, then SatchelGui.Satchel.Tabs.TreatsTab. Capture 1 s later.
     - Today: the card and the mini podium draw over the Treats page.
     - After the fix: MomentGui.ContestCard.Visible is false within Motion.LeaveSeconds of the satchel opening, and CardCount still counts the card.
  2. Issue #2 in play: harvest a top-three pumpkin 1.5 s before ContestEndsAt. At T + 1 s on a second client, the parts of Workspace.Runtime.ScaleShow.Show_<id> show LocalTransparencyModifier 0, while ClientFx.Podium.PodiumPumpkinN has UserId = id.
  3. Issue #3:
     - It needs a round trip above 0.4 s. A Client-datamodel drill reproduces it by firing Remotes.Garden_Harvest for a heavier ripe slot 0.45 s after the first; a direct fire bypasses the bubble's lock.
     - Today the first moment sets LastHop while PodiumPumpkinN.Lbs is the second weigh's, and the second moment's copy disappears at 2.4 s with no arc.
  4. The tag's float swing cannot finish. It takes Motion.FloatSeconds (2.5 s, the handoff's timing), but WeighIn destroys the tag with the moment 0.65-1.05 s after the drop settles. The before/after board judges it.
  5. The first reveal while the chip is aside (cosmetic and rare; not filed):
     - If a full weigh-in starts during the first card's hold, stepAside runs before the deferred Moment flush stages the marker. layoutTop stops at `_aside`, so the card aims at the marker's template position.
     - The marker then appears at stepBack, at full size, without its pop.
  6. At a ceremony's end, the pips and the world lanterns can differ by the os.time / GetServerTimeNow skew that review 50 measured in Studio (1.5-2 s). The pips follow ContestCeremonyUntil on os.time's clock; the world lanterns follow the row-arrival timer. Live NTP should agree.
  7. Still read-only, as in report 54:
     - the host line at 1.4 s (no hook);
     - a lone row 28;
     - the touch flip;
     - bagPop on a drop;
     - the watchdog path;
     - the plain stamp width (WeighQueue, part A).
  8. The Ribbons tab exists before the first weigh-in (A10, C4), and its weigh-off rosettes read "×0", faded.
     - Blind play's "any contest UI before the first weigh-in" should be read as HUD and moment UI (the marker, the tag and the card).
     - If the Game Master reads it strictly, hiding ContestTitle and Rosettes until ContestEntered ≥ 1 is a small RibbonsPage change.

WAITING ON AIDEN:
- None:
  - No schema, product, price or pass change. The client sends nothing new.
  - Nothing suggests the live v99 game is exploitable, and Drop 2 is not published.
  - Issue #2 is the Game Master's design call (decisions 12 and 17), not an Aiden gate.

FIX ORDER:
1. #1 first: the only MEDIUM, ContestCard only.
2. #5 also edits ContestCard (a new top-level local at 137, tryShow 423-446, showing() after calls, one init line after 661) and Notify (part A's module). Its lines do not overlap #1's, so it can follow #1 or go in the same write.
3. #3 changes hopFrom's signature. Apply its Podium blocks (627-641, 927-945) and WeighIn.hop (559-571) in one write.
4. #2 waits for the Game Master's call, then edits Podium's drawNow (504-533).
5. Merge the Podium and Notify blocks with part A's fixes to those files, if any.
6. #4 is independent: ActionBubble 497-516 and 558-561, WeighIn 102 and 160-166 (apart from #3's lines).
7. Then mirror and mirror-gate, a FOCUSED re-review of ContestCard, Notify, Podium, WeighIn and ActionBubble, and the play checks in Not confirmed 1-3.

VERDICT: NEEDS FIXES