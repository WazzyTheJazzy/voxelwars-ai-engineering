<!-- Drop 2 client fix round 2 (2026-10-13): luau-scripter, review A (55) and B (56) fixes merged per GM decisions 18-21;
     filed verbatim by the Game Master from its handback. -->
=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), client fix round 2 (both client reviews merged)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/57-luau-scripter-fixes-d2-2.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (Game Master decisions 18-21 read first)
Mode: B targeted fixes
Task: Apply review A (reports/v2/55: 3 MEDIUM, 3 LOW) and review B (reports/v2/56: 1 MEDIUM, 4 LOW) as decisions 18-21 merge them, in Podium, WeighIn, FairLife, ContestCard, Notify and ActionBubble only. Prove the reviews' drills in play.

SUMMARY: All six scripts were written in one guarded chunk. The gated copy passes the gate with 0 findings, and the n/n proof is 40/40. Every required drill passed in play: A#1/B#3, A#2/B#2 (four runs plus a capture), B#1 and B#5 (in both directions). A#3, A#5 and B#4 are proven by read-back. There was one play session with DevContestRoundSeconds 120; it was stopped, the attribute was removed, and 0 Dev* attributes remain. The repo and the repo mirror were not touched: git is clean at c681e77.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
How every write was made [surgical]:
- One execute_luau chunk (scratchpad\d2-build\f2\chunks\f2-01-Podium+WeighIn+FairLife+ContestCard+Notify+ActionBubble.luau) wrote all six scripts.
- It first asserts the place.
- For each script it then:
  - proves that Studio's Source equals the pristine copy (djb2 and bytes);
  - rebuilds the new Source from Studio's own lines plus the review blocks;
  - checks the result's djb2 and bytes;
  - compile-checks it.
- It writes nothing until all six pass.
- Every line outside the hunks is byte-identical.

The six scripts:
- StarterPlayer.StarterPlayerScripts.Client.Podium (ModuleScript, 1247 -> 1263 lines):
  - drawNow owns each drawn player's show (decision 18).
  - hopFrom(userId, lbs, cframe), review B's version (decision 19).
  - ownJoinWaits on ClientState.busy().
  - A#4: LIT_COLOR, the backwards _leaving walk, updateLanterns and makePulseLight.
  - A#6: Podium.lanternsLit is deleted.
- StarterPlayer.StarterPlayerScripts.Client.WeighIn (ModuleScript, 937 -> 938 lines):
  - hop passes run.weigh.lbs in review B's argument order.
  - A#3: startFull returns true.
  - B#4: OWN_SHOW_NAME.
- StarterPlayer.StarterPlayerScripts.Client.FairLife (ModuleScript, 669 -> 681 lines): A#5, dropPriorityLine in greetAt and comeBackStroll.
- StarterPlayer.StarterPlayerScripts.Client.ContestCard (ModuleScript, 672 -> 689 lines):
  - B#1: any panel sends a showing card off (decision 20).
  - B#5: the _notice wait and ContestCard.showing().
- StarterPlayer.StarterPlayerScripts.Client.Notify (ModuleScript, 329 -> 329 lines): B#5, showNext waits while ContestCard.showing().
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 738 -> 735 lines): B#4, hudRow returns four numbers.

How the review blocks were merged:
- No scratch copy was pasted.
- scratchpad\d2-build\f2\tools\apply-f2.mjs cut every replacement block verbatim from the two reviews' code fences, by fence line number. Each block replaced its "current" text only when that text occurred exactly once.
- Checks on the result:
  - ContestCard, Notify and ActionBubble are byte-equal to review B's scratch copies.
  - Podium and WeighIn differ from review B's scratch only by review A's hunks: A#3, A#4 and A#6.

SCRIPT STATS (lines / bytes / djb2):
| Script | Before (Studio at 0e9a443) | After (Studio now) |
|---|---|---|
| Podium | 1247 / 42494 / 2108350307 | 1263 / 43212 / 2198924311 |
| WeighIn | 937 / 32906 / 3145096377 | 938 / 33246 / 1011614709 |
| FairLife | 669 / 20905 / 1439015008 | 681 / 21357 / 70029002 |
| ContestCard | 672 / 24070 / 2359433003 | 689 / 24885 / 3909922707 |
| Notify | 329 / 11086 / 2983341139 | 329 / 11143 / 1377540511 |
| ActionBubble | 738 / 25179 / 3103787523 | 735 / 25238 / 631555800 |

REMOTES:
- None. No remote was added, removed or changed.
  - The 8 FireServer sites are textually unchanged.
  - remote-audit: handlers 7, callers 8, 0 findings.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None at Edit time.
- Session only: ServerStorage attribute DevContestRoundSeconds = 120 (Studio only). It was set before the play session and removed after it. The inventory afterwards reads dev=[].

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; SCHEMA_VERSION 2)

FIXES APPLIED:
- #1 [MEDIUM] (B#1, decision 20) StarterPlayer.StarterPlayerScripts.Client.ContestCard
  - Change: init's Panel handler now calls leave(_showToken) when a card is showing and any panel is open, then calls tryShow (lines 677-685). leave's comment says so (353-356).
  - VERIFIED, play: the card left 0.189 s after the satchel opened during its hold, and CardCount still counted it (drill B#1 below).
- #2 [MEDIUM] (A#2 = B#2, decision 18) StarterPlayer.StarterPlayerScripts.Client.Podium
  - Change: drawNow owns the scale show of every player entry it draws, using review B's block (lines 506-541; own(show) at 526). WeighIn's existing hand-over then removes the copy.
  - VERIFIED, play: four boundary runs. In each, the copy was gone and LastHop = 1 within 0.04 s of row 26. At T+3 s all 6 parts of the show had LocalTransparencyModifier 1. A capture shows the scale empty and the pumpkin on Step1.
- #3 [MEDIUM] (A#1 = B#3, decision 19) Client.Podium and Client.WeighIn
  - Change, Podium: hopFrom(userId, lbs, cframe), review B's block (939-967):
    - it is keyed on string.format(KEY_PLAYER_FORMAT, userId, lbs);
    - it re-arcs an entry that is already drawn.
  - Change, Podium: ownJoinWaits tests ClientState.busy() (637-638).
  - Change, WeighIn: hop calls Podium.hopFrom(localPlayer.UserId, run.weigh.lbs, copy:GetPivot()) (569). This is review B's argument order.
  - Not used: review A's optional-lbs variant.
  - VERIFIED, play: drill A#1/B#3 below. The first moment hops nothing (LastHop 0, and no display ever reads 303). The second moment arcs its own pumpkin, and no copy vanishes without an arc.
- #4 [MEDIUM] (A#3) StarterPlayer.StarterPlayerScripts.Client.WeighIn
  - Change: startFull returns true after a moment that began and then failed, with review A's comments (712-738; `return true` at 722).
  - VERIFIED: script_read 710-738 in Studio. Explained under READ-BACK.
- #5 [LOW] (A#4) StarterPlayer.StarterPlayerScripts.Client.Podium
  - Change:
    - LIT_COLOR module constant (117);
    - updateLanterns and the lantern pulse use it (701-735, 1080);
    - onRender walks _leaving backwards with no table.clone (1045-1047);
    - makePulseLight's colour is LIT_COLOR (1197).
  - VERIFIED: diff against review B's scratch shows only these lines.
  - VERIFIED, play: the backwards walk parked hop-off spares correctly, at 677.378-677.689 and 493.295-493.605. The lantern pulse ran at each of the 8 ceremonies.
- #6 [LOW] (A#5) StarterPlayer.StarterPlayerScripts.Client.FairLife
  - Change: dropPriorityLine (298-303), called in greetAt (371) and comeBackStroll (403). greetAt and comeBackStroll now equal review A's full blocks.
  - VERIFIED: script_read 290-304 and 362-416. Explained under READ-BACK.
- #7 [LOW] (A#6) StarterPlayer.StarterPlayerScripts.Client.Podium
  - Change: Podium.lanternsLit and the blank line after it are deleted.
  - VERIFIED: before the edit, script_grep "lanternsLit" found only Hud's ContestRound.lanternsLit, ContestRound and Content. A repo grep outside src-mirror found no Podium.lanternsLit and no hopFrom( caller.
- #8 [LOW] (B#4) Client.ActionBubble and Client.WeighIn
  - Change, ActionBubble: hudRow returns (shows, left, right, bottom) (500-513), and place reads them (555-558).
  - Change, WeighIn: OWN_SHOW_NAME (103), and ownShow uses it (161-166).
  - VERIFIED: script_read ActionBubble 497-559 and WeighIn 100-166. Explained under READ-BACK.
- #9 [LOW] (B#5) Client.ContestCard and Client.Notify
  - Change, ContestCard:
    - `_notice` (138), set in init (670);
    - tryShow waits while the notice is Visible (434);
    - ContestCard.showing() (504).
  - Change, Notify: showNext also waits while ContestCard.showing() (93).
  - VERIFIED, play: drill B#5 below. A notice up when the card was due held the card until 0.62 s after the notice left. A notice sent during the card's hold waited until 0.43 s after the card left.

READ-BACK EXPLANATIONS (no forced throw, as the task allows):
- A#3:
  - WeighQueue's startFull runs `if not WeighIn.startFull(weigh) then table.insert(_queue, 1, weigh) end`.
  - Before the fix, the branch where beginFull threw after `_run` was set ran finish(started, true) and returned no value. done() had already run afterFull, so nil read as false, the failed weigh went back to the head of the queue, and it replayed after the next moment.
  - It now returns true ("consumed"). This also removes a valueless `return` from a `: boolean` function, a --!strict type error.
- A#5:
  - request() refuses a non-priority line while a priority line is pending ("a priority line keeps its turn").
  - So a HostCall or HostWinners still waiting out the 6 s gap blocked the gate's own greet line, and was later said at the gate.
  - greetAt and comeBackStroll now drop a pending priority line right after `_atPodium = false`. The gate line then speaks, and no podium line follows the host to the gate. homeFromPodium is unchanged, as review A asked.
- B#4:
  - place() runs every frame the bubble shows. hudRow built a { left, right, bottom } table and two Vector2 per element each frame; it now returns four numbers from scalar math.
  - WeighIn.onRender calls ownShow every frame of a moment that has a copy. ownShow formatted "Show_<UserId>" each time; the name is now built once at module load. LocalPlayer.UserId never changes in a session.
  - With A#4, the podium's idle frame no longer clones _leaving or builds a Color3.

DIFF HUNKS (unified; a = Studio at 0e9a443 = the gated mirror, b = Studio now; 26 hunks):
```diff
--- a/ActionBubble.luau
+++ b/ActionBubble.luau
@@ -494,25 +494,22 @@
 	return minA.X < maxB.X and maxA.X > minB.X and minA.Y < maxB.Y and maxA.Y > minB.Y
 end
 
--- The HUD row's span in this gui's pixels (its left, right and bottom edges) over the purse, chip and
--- marker that show, or nil when none shows.
-local function hudRow(): { left: number, right: number, bottom: number }?
+-- The HUD row's span in this gui's pixels over the purse, chip and marker that show: whether any
+-- shows, then its left, right and bottom edges. Four numbers, so the per-frame placement builds no
+-- table.
+local function hudRow(): (boolean, number, number, number)
 	local origin = _gui.AbsolutePosition
-	local row: { left: number, right: number, bottom: number }? = nil
+	local shows, left, right, bottom = false, math.huge, -math.huge, -math.huge
 	for _, element in _hudRow do
 		if element.Visible then
-			local low = element.AbsolutePosition - origin
-			local high = low + element.AbsoluteSize
-			if row then
-				row.left = math.min(row.left, low.X)
-				row.right = math.max(row.right, high.X)
-				row.bottom = math.max(row.bottom, high.Y)
-			else
-				row = { left = low.X, right = high.X, bottom = high.Y }
-			end
+			local position, size = element.AbsolutePosition, element.AbsoluteSize
+			shows = true
+			left = math.min(left, position.X - origin.X)
+			right = math.max(right, position.X - origin.X + size.X)
+			bottom = math.max(bottom, position.Y - origin.Y + size.Y)
 		end
 	end
-	return row
+	return shows, left, right, bottom
 end
 
 -- Beside the target, clamped inside the ActionGui minus Bubble.EdgeMarginPx, never over the move
@@ -555,9 +552,9 @@
 	y = math.clamp(y, margin + half.Y, math.max(margin + half.Y, area.Y - margin - half.Y))
 	-- #15: under the HUD row the bubble's top stays below the row's bottom edge (the touch zones
 	-- below still win: a bubble never covers the thumbstick or the jump button).
-	local row = hudRow()
-	if row and x + half.X > row.left and x - half.X < row.right then
-		y = math.max(y, row.bottom + margin + half.Y)
+	local rowShows, rowLeft, rowRight, rowBottom = hudRow()
+	if rowShows and x + half.X > rowLeft and x - half.X < rowRight then
+		y = math.max(y, rowBottom + margin + half.Y)
 	end
 	if UserInputService.TouchEnabled then
 		local moveMin = Vector2.new(0, area.Y * (1 - Tuning.MoveZoneHeightFraction))
--- a/ContestCard.luau
+++ b/ContestCard.luau
@@ -135,6 +135,7 @@
 local _tagHome = Vector2.zero -- the template's SizeOffset: the tag's top edge on the display's edge
 local _tagSize = UDim2.new()
 local _display: BasePart? = nil
+local _notice: GuiObject? = nil -- Notify's NoticeCard: it shares this corner of MomentGui
 local _tagMotion: { [BillboardGui]: TagMotion } = {}
 local _tagToken = 0
 local _placeColors: { [number]: Color3 } = {}
@@ -351,7 +352,8 @@
 
 -- The card leaves into the round marker (leave, its centre toward the marker's, PopScale to 0.2),
 -- then hides; the marker appears on the first result, or pops. A full weigh-in that starts while the
--- card holds sends it off at once: the moment's banners take the same slot.
+-- card holds sends it off at once (the moment's banners take the same slot), and so does a stall or
+-- satchel that opens over it.
 local function leave(token: number)
 	local card = _card
 	if card == nil or token ~= _showToken or token == _leftToken then
@@ -420,15 +422,16 @@
 	Hud.revealMarker()
 end
 
--- The next result shows once its time came, no moment holds the lock and no panel is open; a panel
--- that stays open CardPanelWaitSeconds drops it.
+-- The next result shows once its time came, no moment holds the lock, no notice is up and no panel
+-- is open; a panel that stays open CardPanelWaitSeconds drops it.
 function tryShow()
 	local result = _queue[1]
 	if _showing or result == nil then
 		return
 	end
 	local now = os.clock()
-	if now < result.showAt or ClientState.busy() then
+	local notice = _notice
+	if now < result.showAt or ClientState.busy() or (notice ~= nil and notice.Visible) then
 		return -- its own timer, section Moment or the next second calls again
 	end
 	if ClientState.openPanelName() ~= nil then
@@ -497,6 +500,11 @@
 	return table.clone(_calls)
 end
 
+-- Whether a card is on screen (Notify holds its calm notice until the card has left).
+function ContestCard.showing(): boolean
+	return _showing
+end
+
 -- The place tag -------------------------------------------------------------------------------------
 
 -- Ends a tag's drop and swing at once: full size, on its edge (a skip).
@@ -659,13 +667,22 @@
 		_tagSize = tag.Size
 	end
 	_display = ClientState.mapPart({ "Hub", "WeighStage", "ScaleDisplay" })
+	_notice = ClientState.find(momentGui, "NoticeCard", "GuiObject")
 	ClientState.on(Section.Moment, function()
 		if _showing and ClientState.momentRunning() then
 			leave(_showToken) -- a full weigh-in began: its banners take this slot
 		end
 		tryShow()
 	end)
-	ClientState.on(Section.Panel, tryShow)
+	ClientState.on(Section.Panel, function()
+		if _showing and ClientState.openPanelName() ~= nil then
+			-- A panel opened over the card (MomentGui draws above SatchelGui and StallGui): the card
+			-- leaves into the marker at once, so nothing contest-related stays beside the Treats tab's
+			-- Robux prices (architecture-v2-drop2 Content Label) and no panel is covered.
+			leave(_showToken)
+		end
+		tryShow()
+	end)
 end
 
 return ContestCard
--- a/FairLife.luau
+++ b/FairLife.luau
@@ -292,6 +292,16 @@
 	request(role, key, values, nil, true)
 end
 
+-- The host leaves for this player's gate (a greet or the come-back stroll), so she skips the podium's
+-- lines (architecture-v2-drop2 A5): a HostCall or HostWinners still waiting for its turn is dropped,
+-- never said at the gate, and never holds back the gate's own line.
+local function dropPriorityLine(npc: Npc)
+	local line = npc.pending
+	if line and line.priority then
+		npc.pending = nil
+	end
+end
+
 -- An emote plays once over Idle, which keeps looping underneath. Looped is set at every play:
 -- the asset's own flag replaces it when the asset finishes loading.
 local function play(npc: Npc?, trackName: string)
@@ -358,6 +368,7 @@
 	end
 	_greeting = true
 	_atPodium = false
+	dropPriorityLine(host)
 	_greetToken += 1
 	local token = _greetToken
 	host.fade = nil -- a walk still fading (home or to the podium) never ends here
@@ -389,6 +400,7 @@
 	end
 	_greeting = true
 	_atPodium = false
+	dropPriorityLine(host)
 	local start = poseOn(host, mark)
 	setVisible(host, 1)
 	host.model:PivotTo(start)
--- a/Notify.luau
+++ b/Notify.luau
@@ -87,10 +87,10 @@
 	end)
 end
 
--- One calm card at a time, never during a moment (the moment lock).
+-- One calm card at a time, never during a moment (the moment lock) or over a weigh-off result card.
 function showNext()
 	local card = _card
-	if card == nil or _showing or #_notices == 0 or ClientState.busy() then
+	if card == nil or _showing or #_notices == 0 or ClientState.busy() or ContestCard.showing() then
 		return
 	end
 	local notice = table.remove(_notices, 1) :: Notice
--- a/Podium.luau
+++ b/Podium.luau
@@ -114,6 +114,7 @@
 local PLAYER_FACE = Color3.fromHex("#fbf3df") -- handoff 7: a player's plate
 local GROWER_FACE = Color3.fromHex("#f6e7b8") -- handoff 7: a grower's plate, straw
 local LANTERN_CORE = Color3.fromHex("#fff0b8") -- handoff 10: a lit lantern's core, the pulse's peak
+local LIT_COLOR = Color3.fromHex(Tuning.PulseLightHex) -- a lit lantern and the light under 1st (B12)
 local PULSE_LIGHT_NAME = "PulseLight"
 local PULSE_LIGHT_SIZE = Vector3.new(0.2, 0.2, 0.2) -- an invisible holder for the light
 local PULSE_LIGHT_FRONT_STUDS = 1 -- the light stands this far in front of Step1's face
@@ -502,7 +503,8 @@
 -- Drawing the standings -------------------------------------------------------------------------
 
 -- The standings at once, without motion: the first data (a joiner's view, a frozen podium too) and a
--- ceremony row that came before the last arrival was drawn.
+-- ceremony row that came before the last arrival was drawn. A player's pumpkin drawn here stands on its
+-- step from now: its show on the scale hides (owned), and WeighIn hands its copy over (one pumpkin).
 local function drawNow(podium: { PodiumPlace }, roundEndsAt: number)
 	local onPodium: { [number]: boolean } = {}
 	for index = 1, PLACES do
@@ -518,6 +520,11 @@
 				setFade(display, 0)
 				if shown.userId == 0 then
 					onPodium[shown.grower] = true
+				else
+					local show = showOf(shown)
+					if show then
+						own(show)
+					end
 				end
 			else
 				setFade(display, 1)
@@ -624,10 +631,11 @@
 	return os.clock() + wait
 end
 
--- This player's own new entry waits while their weigh-in moment runs, unless WeighIn handed its
--- pumpkin over (hopFrom): the moment owns that shot, and a first weigh-in stays quiet.
+-- This player's own new entry waits while their weigh-in moment runs and through the moment lock
+-- after it (a queued full weigh-in starts inside it), unless WeighIn handed its pumpkin over
+-- (hopFrom): the moment owns that shot, and a first weigh-in stays quiet.
 local function ownJoinWaits(podium: { PodiumPlace }): boolean
-	if not ClientState.momentRunning() then
+	if not ClientState.busy() then
 		return false
 	end
 	local handOver = _handOver
@@ -697,7 +705,6 @@
 		return
 	end
 	_lit = target
-	local litColor = Color3.fromHex(Tuning.PulseLightHex)
 	local plucked = false
 	for index = 1, LANTERNS do
 		local lantern = _lanterns[index]
@@ -707,9 +714,9 @@
 			if on and not wasOn then
 				lantern.part.Material = Enum.Material.Neon
 				if quiet then
-					lantern.part.Color = litColor
+					lantern.part.Color = LIT_COLOR
 				else
-					Fx.tween(lantern.part, "settle", { Color = litColor })
+					Fx.tween(lantern.part, "settle", { Color = LIT_COLOR })
 					local hear = Balance.Sfx.LanternHearStuds
 					if not plucked and ClientState.flatDistance(lantern.part.Position) <= hear then
 						plucked = true
@@ -924,20 +931,35 @@
 	end)
 end
 
--- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: it hops onto its step from cframe.
--- False, and nothing is taken, while a ceremony runs (the re-fill takes it then) or when the shown
--- podium holds no entry of that player (pushed off meanwhile): WeighIn keeps its copy.
-function Podium.hopFrom(userId: number, cframe: CFrame): boolean
+-- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: the entry of exactly this weigh
+-- (userId and lbs) hops onto its step from cframe. False, and nothing is taken, while a ceremony runs
+-- (the re-fill takes it then) or when the shown podium no longer holds this weigh's entry (pushed off,
+-- or replaced by a heavier harvest since): WeighIn keeps its copy. An entry already drawn (it popped on
+-- between two moments) arcs again from cframe, so the copy never just vanishes from the scale.
+function Podium.hopFrom(userId: number, lbs: number, cframe: CFrame): boolean
 	if Podium.inCeremony() then
 		return false
 	end
+	local key = string.format(KEY_PLAYER_FORMAT, userId, lbs)
 	local listed = false
 	for _, entry in ClientState.contest().podium do
-		listed = listed or (entry.userId == userId and keyOf(entry) ~= nil)
+		listed = listed or keyOf(entry) == key
 	end
 	if not listed then
 		return false
 	end
+	for index = 1, PLACES do
+		local drawn = _shown[index]
+		if drawn and keyOf(drawn) == key then
+			local scale = PumpkinLook.scaleFor(drawn.lbs)
+			join(
+				index,
+				drawn,
+				{ kind = "arc", cframe = cframe, scale = scale, show = showOf(drawn) }
+			)
+			return true
+		end
+	end
 	_handOver = { userId = userId, cframe = cframe, at = os.clock() }
 	_diffDueAt = os.clock()
 	tryDiff()
@@ -965,11 +987,6 @@
 	return _viewMark
 end
 
--- How many lanterns the podium shows lit (the round marker's pips follow them).
-function Podium.lanternsLit(): number
-	return math.max(_lit, 0)
-end
-
 -- The loops -------------------------------------------------------------------------------------
 
 local function stepDisplay(display: Display, now: number)
@@ -1025,8 +1042,8 @@
 	for _, display in _displays do
 		stepDisplay(display, now)
 	end
-	for _, display in table.clone(_leaving) do
-		stepDisplay(display, now)
+	for index = #_leaving, 1, -1 do -- backwards: a spare that lands is parked out of the list
+		stepDisplay(_leaving[index], now)
 	end
 	for _, trolley in _trolleys do
 		if trolley.startAt > 0 then
@@ -1060,8 +1077,7 @@
 	local lanternAt = _lanternPulseAt
 	if lanternAt then
 		local alpha = math.clamp((now - lanternAt) / Tuning.PulseSeconds, 0, 1)
-		local litColor = Color3.fromHex(Tuning.PulseLightHex)
-		local color = litColor:Lerp(LANTERN_CORE, math.sin(alpha * math.pi))
+		local color = LIT_COLOR:Lerp(LANTERN_CORE, math.sin(alpha * math.pi))
 		for index = 1, math.max(_lit, 0) do
 			local lantern = _lanterns[index]
 			if lantern then
@@ -1178,7 +1194,7 @@
 	local light = Instance.new("PointLight")
 	light.Brightness = 0
 	light.Range = Tuning.PulseLightRange
-	light.Color = Color3.fromHex(Tuning.PulseLightHex)
+	light.Color = LIT_COLOR
 	light.Shadows = false
 	light.Parent = holder
 	holder.Parent = folder
--- a/WeighIn.luau
+++ b/WeighIn.luau
@@ -100,6 +100,7 @@
 local PURSE_HOLDER = "Weigh" -- Hud's named holder for the moment's coins
 
 local localPlayer = Players.LocalPlayer
+local OWN_SHOW_NAME = string.format(SHOW_FORMAT, localPlayer.UserId) -- this player's scale show
 
 local WeighIn = {}
 
@@ -157,12 +158,11 @@
 	end
 end
 
--- This player's scale show (Workspace.Runtime.ScaleShow.Show_<UserId>), or nil.
+-- This player's scale show (Workspace.Runtime.ScaleShow.Show_<UserId>), or nil. onRender asks every
+-- frame of a moment, so the name is built once.
 local function ownShow(): Instance?
 	local shows = _shows
-	return if shows
-		then shows:FindFirstChild(string.format(SHOW_FORMAT, localPlayer.UserId))
-		else nil
+	return if shows then shows:FindFirstChild(OWN_SHOW_NAME) else nil
 end
 
 -- A show the client hid comes back, unless the podium took its pumpkin (it stays hidden then).
@@ -558,14 +558,15 @@
 
 -- PodiumHopAtSeconds (2.4 s): a top-three pumpkin hops from the scale onto its podium step (Podium
 -- arcs it from the copy's pose; PodiumHop plays on landing). While a ceremony runs it waits for the
--- podium's re-fill instead (A3), and nothing goes when the podium does not take it.
+-- podium's re-fill instead (A3), and nothing goes when the podium does not take it (this weigh's own
+-- entry only: a heavier harvest since replaced it).
 local function hop(run: Run)
 	local rank = contestRank(run.weigh)
 	local copy = run.copy
 	if run.hopped or copy == nil or rank < 1 or rank > PODIUM_PLACES or Podium.inCeremony() then
 		return
 	end
-	if Podium.hopFrom(localPlayer.UserId, copy:GetPivot()) then
+	if Podium.hopFrom(localPlayer.UserId, run.weigh.lbs, copy:GetPivot()) then
 		handOver(run, rank)
 	end
 end
@@ -717,8 +718,8 @@
 		warn("WeighIn: the weigh-in could not start: " .. tostring(err))
 		local started = _run
 		if started then
-			finish(started, true)
-			return
+			finish(started, true) -- its moment began and ended at once; done() moved the queue on
+			return true -- consumed: WeighQueue must not queue this weigh again
 		end
 		-- It threw before the moment began: the copy (the claimed proxy or a fresh one) never
 		-- flew, and the owner's show, hidden while its proxy stood in the plot, shows as it does
```

PLAY LOGS:

Session setup:
- One play session, about 16 minutes: started at Unix 1791874604, stopped at about 1791875565, then confirmed back in Edit.
- DevContestRoundSeconds was 120, so there were round boundaries at …4710, …4830, …4950, …5070, …5190, …5310, …5430 and …5550.
- PlayerData mode Memory. DevStoreTag was never set; d10 was never touched.
- Player Partydude896 (UserId 45671162), Patch1. The podium's growers were Mabel 900, Theo 350 and Fern 120.
- Seeds came from DevHooks Rejoin. Harvests were fired from the Client datamodel with Remotes.Garden_Harvest (scheduled with task.delay).

About the logs:
- The recorder is scratchpad\d2-build\f2\play\recorder-f2.luau. It logs on change each Heartbeat, plus every Ui_Notify row.
- Stamps are wall-clock Unix seconds mod 1000. Server and client share this machine's clock, so T is ContestEndsAt.
- `ppN … dScale` is the flat distance of PodiumPumpkinN from ScalePlatform, in 2-stud steps.
- `scale` lists the copies near the scale and the server's shows, each with all parts hidden or shown.

Drill A#1/B#3: two ripe pumpkins in one round (T = …4710, so wall 710.000). Seeds were s1 300 and s2 360; the profile's Heaviest was 100.
```
671.123 DRILL fired Garden_Harvest(1)
671.279 row 19,2,250,250 / row 20,nil,303 / row 25,3,303 / row 4,1,303,303,0   (A: PersonalBest, rank 3)
671.281 weighin kind=Full count=1 tag=0 hop=0
671.611 DRILL fired Garden_Harvest(2)                                          (+0.488 s)
671.731 row 20,nil,362 / row 25,2,362 / row 4,1,362,362,0                       (B raised the entry: rank 2; queued, full)
671.812 scale Proxy_S1(shown),show:Show_45671162[Lbs 362](hidden)
673.292 weighin kind=Full count=1 tag=3 hop=0                                   (A's tag at +2.01)
        -- at A+2.4: hopFrom(uid, 303) found no u:303 entry -> false; no pp line changes; A keeps its copy
674.306 weighin kind= count=1 tag=3 hop=0                                       (A ends normally at +3.03, LastHop 0)
674.966 weighin kind=Full count=2 tag=0 hop=0                                   (B starts; no pp change in the 0.66 s gap: busy())
676.989 weighin kind=Full count=2 tag=2 hop=0
677.378 weighin kind=Full count=2 tag=2 hop=2
677.378 pp2 Lbs=362 UserId=45671162 shown dScale=0                              (display at the copy's pose, the same frame Proxy_S2 leaves the scale)
677.378 scale show:Show_45671162[Lbs 362](hidden)
677.417 pp2 … dScale=2   677.455 dScale=4 … 678.000 pp2 … dScale=26            (the arc to Step2, 0.62 s)
677.378-677.611 pp3 Lbs=350 dScale 26 -> 14 (Theo slides); spares shown -> gone 677.689 (Fern hops off)
678.389 weighin kind= count=2 tag=2 hop=2                                       (B ends at +3.42)
```
Result:
- The first moment hopped nothing. LastHop was 0, and no PodiumPumpkinN ever read Lbs 303.
- The second moment arced its own pumpkin. LastHop was 2, which is B's rank, and PodiumPumpkin2 read Lbs 362 with UserId 45671162: consistent.
- Proxy_S1 left the scale only at A's normal end. Proxy_S2 left only in the frame its arc began.

Drill A#2/B#2: a top-three harvest at T − 1.0 s, four runs. Every run was a full moment with a personal best, rank 1.
| Run | T (Unix) | Harvest fired | lbs | Row 26 | drawNow pp1 = own entry | Copy gone, hop=1 | Probe at T+3 s (Client) |
|---|---|---|---|---|---|---|---|
| 1 | 1791874830 | T−0.966 | 955 | T+0.723 | T+0.726 (955/45671162) | T+0.763 | T+3.001: Show_45671162 Lbs 955, parts 6, LTM 1 on 6; LastHop 1; pp = 955/45671162, 900/0, 350/0 |
| 2 | 1791875070 | T−0.969 | 1103 | T+0.276 | T+0.279 | T+0.315 | T+3.038: parts 6, LTM 1 on 6; LastHop 1 |
| 3 | 1791875190 | T−0.997 | 1200 | T+0.614 | T+0.617 | T+0.654 | not probed (log only) |
| 4 | 1791875310 | T−0.962 | 1301 (Jack-o'-Lantern) | T+0.944 | T+0.947 | T+0.984 | T+3.004: parts 6, LTM 1 on 6; LastHop 1; pp1 1301/45671162 |

In every run:
- the show stayed hidden until the server removed it, at T+5.75 to T+5.78;
- the tag still dropped at +2.0 s ("1st so far");
- the moment ended at +3.42 s;
- the "1st place!" card showed after the moment lock, at T+3.70;
- LastHop equals the rank: row 25 says rank 1 and row 28 says place 1.

CAPTURES:
- The capture for drill A#2/B#2 (run 4) is at scratchpad\d2-build\f2\frames\screen-capture\a2-run4-T+3.4-pose-scale-empty-pumpkin-on-step1.jpg.
  - It was taken with MCP screen_capture, camera (12,16,-8) looking at (12,4,20), between T+3.39 and T+3.79. The recorder logged the tool's temporary camera at 313.393-313.787.
  - Step1 holds the Jack-o'-Lantern pumpkin, and its plate reads "1 Partydude896 1,301 lbs".
  - Mabel 900 stands on the next step and Theo 350 on the last. The host is at the podium, and confetti from the ceremony hops is in the air.
  - The scale platform is empty, although Show_45671162 still existed (hidden) until T+5.78.
- Not used as evidence:
  - pose-test-idle-growers.jpg is the same pose with no drill running.
  - a2-run2-late-T+7.0-refill-not-evidence.jpg landed during the re-fill.
  - a2-run3-T+3.5-player-view-not-evidence.jpg was taken without a pose and shows the player's view.
  - capture-at.ps1's PrintWindow frames (f2\frames\drill-a2) are five byte-identical stale frames.

Drill B#1: a panel opened during a card's hold (T = 1791875550). The entry was 1400 lbs, rank 1, harvested at 490.7. Timed clicks with user_mouse_input on HudGui.BagButton, then SatchelGui.Satchel.Tabs.TreatsTab:
```
550.610 row 26,1791875550,1 / row 28,1,700,1400,1
553.022 card vis=true kind="Placed" count=7 title="1st place!"     (T+3.022)
554.782 satchel vis=true tab=Seeds                                  (T+4.782, 1.76 s into the hold)
554.971 card vis=false kind="" count=7                              (0.189 s later; Motion.LeaveSeconds = 0.2)
555.748 satchel vis=true tab=Treats
```
Result:
- ContestCard.Visible turned false within LeaveSeconds of the satchel opening.
- CardCount still counts the card: it stayed 7.
- The Treats tab never had the card over it.
- Two earlier attempts clicked after the card's 4.35 s hold had already ended (see the harness notes). Those cards left normally and are not counted as evidence.

Drill B#5: a notice up while a result comes due (T = 1791875430). The entry was 510 lbs, rank 2, a quick weigh-in at 349.2. Server-scheduled DevHooks Receipt "InstantGrow" calls were sent at T+1.020 and T+9.033; both returned PurchaseGranted.
```
430.281 row 26,1791875430,1 / row 28,2,170,510,1    (card due at T+2.68)
431.175 row 9,4                                      (PurchaseThanks)
431.176 notice vis=true text="Thank you! Instant Grow added ✨"
437.439 notice vis=false                             (T+7.439)
438.062 card vis=true kind="Placed" count=6 title="2nd place!"   (0.62 s after the notice left: the next second's tryShow)
439.189 row 9,4                                      (second notice arrives during the card's hold: not shown)
442.612 card vis=false count=6                       (the card's normal hold end)
443.039 notice vis=true                              (the queued notice, 0.43 s after the card left)
```
Result: B#5 holds in both directions.
- The card waited until the notice left.
- Notify held its notice while the card showed.

HARNESS NOTES (Studio MCP behaviour, not game issues):
1. The Assistant's execute_luau wrapper restores CameraType when a call spans a camera change.
   - The console shows "The execute_luau changed camera type. Resetting from …".
   - My drill-A#1 fire call returned just after moment A set Scriptable, so the wrapper set Custom at 671.651 for the rest of moment A.
   - An 8 s log poll spanned moment B's end and left the camera Scriptable at 679.908, until a deferred reset at 778.415.
   - Game logic was unaffected: WeighIn reads no CameraType except its respawn fallback. Every later call avoided moment boundaries, and time-critical actions ran in task.delay inside short calls.
   - Candidate KNOWN GOTCHAS line for luau-notes: never keep a Client execute_luau call open across a WeighIn moment's start or end.
2. capture-at.ps1 (PrintWindow) saved five identical stale frames while the Client rendered at 26 fps, so its frames were not used. MCP screen_capture with camera_position and look_at_position worked.
3. Tool latency, measured: user_mouse_input began 4.6-5.1 s, and screen_capture 3.5-3.7 s, after the previous tool returned.
   - That is why two B#1 attempts and two capture attempts landed late.
   - The successful ones were started from a PowerShell wait-until at a computed instant.

GATE AND 40/40 PROOF:
- Pre-check: a temp copy (f2\precheck-gp) with the six new files passed mirror-gate with 0 findings, before Studio was written.
- Gated copy:
  - f2\tools\sync-gp.mjs copied the six files into gp\src-mirror, each only after its lines, bytes and djb2 matched its Studio inventory row.
  - mirror-gate on gp: MIRROR GATE PASSED, 40 mirrored scripts, 0 findings, 0 blocking.
  - Gate counts:
    - remote-audit 0 (handlers 7, callers 8, purchaseRegions 0);
    - exploit-lint 0 (40 files);
    - content-lint 0 (40 files);
    - schema-guard 0 (version 2, hash f8bac6048cbe344a);
    - selene 0;
    - stylua 0 dirty.
  - gp\reports\last-gate.json is at 2026-10-13T06:53:03.535Z, and the console copy is scratchpad\d2-build\gate-f2.txt.
- Local lint: StyLua --check is clean and Selene shows 0 errors and 0 warnings for all six files (f2\lint), with the game's stylua.toml and selene.toml.
- Inventory: scratchpad\d2-build\studio-after-f2.txt has 40 rows.
  - Only the six rows above differ from studio-before-f2.txt, which equals studio-after-c2.txt.
  - The 40 djb2 values sum to 80569915575 (before: 86509351892).
  - The post-play Edit inventory is identical: PREFLIGHT scripts=40, spawns=1, textboxes=0, agentHelpers=false, dev=[].
- mirror-from-copy into scratchpad\d2-build\mirror-input-f2: 40 Studio scripts, 40 local matches, 0 problems. It wrote manifest.json (10,125 bytes) and page-1.json (731,096 bytes).
- gp\src-mirror\.mirror-manifest.json still carries the 05:52:23 mirror header (count 40). The gate counts files on disk, and write-mirror from mirror-input-f2 rewrites the manifest.
- The repo mirror was not written. git status is clean at c681e77.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - Each chunk readback row shows first "--!strict" and last "return <Module>", with lines, bytes and djb2 equal to f2\out.
  - script_read checks: Podium 932-970 and 1254-1263; WeighIn 100-166, 710-738 and 929-938; FairLife 290-304 and 362-416; ActionBubble 497-559.
- [x] Remote cross-reference (R1): no remote touched. The 8 FireServer sites are unchanged, and remote-audit reports 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); none are in client code. ProcessReceipt assignments in place: 1 (MonetizationService:385, untouched; script_grep).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No server handler was touched, and the client sends nothing new.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): none touched; SCHEMA_VERSION = 2.
- [x] No magic numbers outside Balance.
  - LIT_COLOR derives from Balance.Contest.PulseLightHex, and OWN_SHOW_NAME from SHOW_FORMAT. There is no new tunable.
  - No loadstring in game code (E3): the chunk's compile check runs on the MCP side only.
  - No permission flag false (E2).
- [x] Instances proved: no Edit-time instance was created, and DevContestRoundSeconds was removed (dev=[]).
- [x] get_console_output clean of game errors. Only these lines appeared: the Memory-mode PlayerData line, the Assistant's two camera-reset notes (harness note 1) and one VirtualInput "hits CoreGUI" note from user_mouse_input.
- [ ] Review B's re-arc branch in hopFrom (an entry already drawn at the hop) was not reached in play.
  - Across 6 own full moments with a hop or hand-over, no own entry was drawn before its hop, because ownJoinWaits now holds through busy().
  - It is proven by reading. join() re-dresses, owns this weigh's show and arcs from the copy's pose, and WeighIn's handOver destroys the copy in the same call.
- [ ] A#3 (forced throw in beginFull) and A#5 (a greet inside the line gap after a podium line) were not reproduced in play; the task allows read-back. Both are proven by read-back (see READ-BACK EXPLANATIONS).

ISSUES:
- None. No game defect found. The harness notes above are about the Studio MCP and the capture tooling.
- Documentation note for the Game Master (decision 19): B9's signature line should read hopFrom(userId, lbs, cframe).

WAITING ON AIDEN:
- None

FILES (scratchpad\d2-build\):
- f2\orig is the pristine copy (= Studio at 0e9a443), and f2\out is the new copy (= Studio now).
- f2\tools\apply-f2.mjs, gen-chunks.mjs and sync-gp.mjs.
- f2\chunks\f2-01-*.luau, the one write chunk.
- f2\f2-hunks.diff.
- f2\play\recorder-f2.luau.
- f2\frames\screen-capture\.
- studio-after-f2.txt, gate-f2.txt and mirror-input-f2\.

TOTAL: 6 scripts, 4635 lines
READY FOR REVIEW