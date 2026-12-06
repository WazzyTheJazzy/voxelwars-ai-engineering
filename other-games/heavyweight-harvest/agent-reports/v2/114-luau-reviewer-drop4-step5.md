=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", focused re-review of build step 5 (the season client) and of review 110's fixes
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/114-luau-reviewer-drop4-step5.md (returned here, not written; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (report 101 + Game Master decisions 1-19), with reports/v2/111, 110 and 108
Task: step 5 client (Season, FairEvents, SeasonPage new; ClientState, FairLife, PatchView, Satchel, Hud, GoalPicker, Stall, ActionBubble, Notify, FairClient changed), review 110 #1-#4, decision 16's words, Portraits data, decision 19 #2 code
Scope: MEDIUM (the Game Master's focused re-review; a new client subsystem across 16 scripts). 17 scripts read in full (11,084 lines): Season 728, FairEvents 388, SeasonPage 524, ClientState 1,097, Hud 1,075, ActionBubble 871, FairLife 818, Satchel 780, PatchView 763, GoalPicker 682, Stall 567, Notify 343, FairClient 273, StandingsService 1,031, plus the dependencies Fx 432, SeasonCalendar 555 and Portraits 157. About 20 integration points checked. Out of scope: the 30 scripts byte-identical to b3c13e4, the world, and the GUIs' look.
Completeness: GAP: SeasonService (1,575) and Content (1,331) were read by hunk with their enclosing functions.
- SeasonService lines read: 500-591, 590-830, 880-1010, 1384-1423, 1460-1575.
- Content lines read: 780-1016, 1065-1222.
- Why: git diff b3c13e4..91a50e5 changes nothing else in them, and review 110 read both in full.
- Every other in-scope script was read to its last line, and the counts match the Edit inventory.
- Mirror equals Studio: 47 scripts, djb2 sum 105,017,761,415 on both sides. I computed it myself over the Studio Sources (Edit, read-only) and over the repo mirror files.
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-d4-step5.json: 47 files, findings [], blocking 0.
  - remote-audit handlers 9, callers 10 (R1 closed).
  - exploit-lint, content-lint and selene 0; stylua 0.
  - schema-guard 0 (v3 63511b45536c0867 over v2 f8bac6048cbe344a).
- Note for the Game Master: content-lint C3 only sees rbxassetid literals. Config.Portraits holds bare numbers, so its 37 Drop 4 ids are invisible to C3, and none of them is in content/assets.json yet (decision 13's play-session PreloadAsync step is still open).

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 3, LOW 2)

#1 [MEDIUM]: The host's Halloween hat floats in mid-air whenever she fades, for every client whose session spans a Halloween boundary
Location: StarterPlayer.StarterPlayerScripts.Client.FairLife:171-209, setup (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairLife.luau:176)
Expected:
- A5/S2 swaps the NPC costume hats one-for-one at the window's edges in a running server: Mon 26 Oct and Mon 2 Nov, both 00:00 UTC.
- The architecture's FairLife note says "re-finds costume hats needs nothing (it never animates hats)".
- FairLife fades the host by setting LocalTransparencyModifier over npc.visuals. That happens at every weigh-off call (Podium:706 toPodium), on her way home (Podium:813/1155 homeFromPodium), at greets (now also the season intro, Season:620) and on the come-back stroll.
Actual:
- npc.visuals is captured once, from model:GetDescendants(), when FairLife.init runs.
- Edit shows Hub.People.Host.BoaterHat with ShowWhen "NotHalloween", and a CostumeHat in SeasonParked with ParkedFrom "Map/Hub/People/Host".
- A piece the server re-parents reaches a running client as a new instance. Its Handle is not in visuals, so it stays at LocalTransparencyModifier 0 while her body fades.
Impact:
- Who: every player in a server across 00:00 UTC Monday (8 PM EDT Sunday, prime time, twice), for the rest of that session.
- What they see: the pumpkin hat hangs alone for Npc.FadeSeconds (0.3 s) as she vanishes. It then jumps to the podium and floats there while she fades in.
- How often: twice per 10-minute round, at the stage where players gather. On 2 Nov the boater hat does the same.
- Clients that join after a boundary are fine.
Fix: luau-scripter — in setup, keep npc.visuals current with DescendantAdded and DescendantRemoving on the NPC model. A piece that arrives takes the NPC's current fade.
Current code:
```lua
	loadTracks(npc)
	return npc
end
```
Replacement code (complete function, paste as-is):
```lua
local function setup(model: Model): Npc
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local head = model:FindFirstChild("Head")
	local pivot = model:GetPivot()
	local boxCFrame, boxSize = model:GetBoundingBox()
	local visuals: { BasePart | Decal } = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			table.insert(visuals, descendant)
		end
	end
	local role = tostring(model:GetAttribute(Attr.Role))
	local npc: Npc = {
		role = role,
		model = model,
		humanoid = humanoid,
		head = if head and head:IsA("BasePart") then head else nil,
		home = pivot,
		lift = pivot.Position.Y - (boxCFrame.Position.Y - boxSize.Y / 2),
		visuals = visuals,
		tracks = {},
		lastLineAt = -math.huge,
		phased = false,
		pending = nil,
	}
	if humanoid then
		local name = if role == ROLE_HOST
			then Content.Names.Host
			elseif role == ROLE_KEEPER then Content.Names.Keeper
			else growerName(model)
		humanoid.DisplayName = name or ""
		humanoid.NameDisplayDistance = Npc.NameDisplayStuds
		humanoid.DisplayDistanceType = if name
			then Enum.HumanoidDisplayDistanceType.Viewer
			else Enum.HumanoidDisplayDistanceType.None
	end
	loadTracks(npc)
	-- Drop 4 (S2): SeasonService re-parents the costume hats onto the fair's people and back while
	-- the server runs, and a re-parented piece reaches this client as a new instance. The painted
	-- pieces stay current: a piece that arrives takes the NPC's fade as it stands and fades with it
	-- from then on (the host's walks to the podium and home, her greets), and one that leaves is
	-- forgotten.
	model.DescendantAdded:Connect(function(descendant: Instance)
		local visual: (BasePart | Decal)? = if descendant:IsA("BasePart")
			then descendant
			elseif descendant:IsA("Decal") then descendant
			else nil
		if visual then
			local first = npc.visuals[1]
			visual.LocalTransparencyModifier = if first then first.LocalTransparencyModifier else 0
			table.insert(npc.visuals, visual)
		end
	end)
	model.DescendantRemoving:Connect(function(descendant: Instance)
		local index = table.find(npc.visuals, descendant :: any)
		if index then
			table.remove(npc.visuals, index)
		end
	end)
	return npc
end
```

#2 [MEDIUM]: The Season page shows wrong schedule words before the opening and from the Grand Weigh-Off on
Location: StarterPlayer.StarterPlayerScripts.Client.SeasonPage:53 (formats), :250-285 renderEvenings, :307-346 renderWeek (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/SeasonPage.luau:280, :310)
Expected:
- Honest schedule words in every season state. Before the opening "nothing is promised" (Connection Point, decision 14).
- The fair evenings are "a published schedule" (honest-timers table).
Actual:
- (a) Before the opening, the Evenings rows show three bare times.
  - That is Thu 22 Oct publish until Fri 23 Oct 16:00 UTC.
  - nextFairEvent before openAt returns slot 0, so the rows are Fri 16:07:30, 17:07:30 and 18:07:30 UTC. They show as "12:07 PM", "1:07 PM" and "2:07 PM" (EDT).
  - A player reads them as today's, and nothing happens then. The chip and the bubble behave correctly in Before.
- (b) From finaleAt to endsAt (Sat 28 Nov 18:00 to Mon 30 Nov 00:00 UTC), shownWeek returns week 5.
  - The WeekCard then reads "This week · Every fall variety is back" with the seed bag.
  - But the encore windows end at finaleAt, and the stall hides all four varieties.
- (c) After endsAt, Evenings is a lone "Fair evenings" title with no rows.
Impact: wrong words at both edges of the season. The finale weekend is the season's peak; the pre-opening day has few players today.
Fix: luau-scripter:
- Give a dated start to an evening that is not on the player's local today.
- Hide the WeekCard from the finale on.
- Hide Evenings when no evening is left.
FormatLocalTime never errors: I tested 24 locales in Edit, and unknown ones fall back to English.
Current code (:53):
```lua
local EVENING_START_FORMAT = "h:mm A"
```
Replacement code (line, paste as-is):
```lua
local EVENING_START_FORMAT = "h:mm A"
local EVENING_DAY_FORMAT = "ddd h:mm A" -- an evening on another local day: "Fri 5:07 PM"
```
Current code (:280, inside renderEvenings):
```lua
					else ClientState.localTime(slot.at, EVENING_START_FORMAT)
```
Replacement code (replaces the whole renderEvenings, :250-285, paste as-is):
```lua
-- An evening's local start in an Evenings row: "5:07 PM" when it starts on the player's local
-- today, else with its day ("Fri 5:07 PM"). Before the opening the first evenings are a day or
-- more away, and a bare time would read as today's.
local function eveningStart(at: number, now: number): string
	local ok, sameDay = pcall(function(): boolean
		local starts = DateTime.fromUnixTimestamp(at):ToLocalTime()
		local today = DateTime.fromUnixTimestamp(now):ToLocalTime()
		return starts.Year == today.Year and starts.Month == today.Month and starts.Day == today.Day
	end)
	return ClientState.localTime(
		at,
		if ok and sameDay then EVENING_START_FORMAT else EVENING_DAY_FORMAT
	)
end

local function renderEvenings(page: Instance, season: ClientState.SeasonInfo, now: number)
	local evenings = ClientState.find(page, "Evenings", "GuiObject")
	local slots = eveningSlots(season.row, now)
	-- No evening left (after the season's end): the section goes instead of standing empty.
	setShown(page, "Evenings", #slots > 0)
	for index = 1, EVENING_ROWS do
		local cell = ClientState.find(evenings, "Evening" .. index, "GuiObject")
		local slot = slots[index]
		local event = if slot then Content.FairEvents[slot.event] else nil
		if cell then
			cell.Visible = event ~= nil
		end
		if slot and event then
			ClientState.setPicture(
				ClientState.find(cell, "Icon", "ImageLabel"),
				ClientState.itemKey(event.portrait)
			)
			setText(cell, "NameLabel", event.displayName)
			local look = Content.MutationById[event.lookId]
			setText(
				cell,
				"LookLabel",
				ClientState.copy("EventLook", { look = if look then look.displayName else "" })
			)
			setText(
				cell,
				"TimeLabel",
				if slot.now
					then ClientState.copy(
						"EventLeft",
						{ time = ClientState.formatClock(slot.at - now) }
					)
					else eveningStart(slot.at, now)
			)
			setShown(cell, "NowGlow", slot.now)
		end
	end
end
```
Current code (:307-313, head of renderWeek):
```lua
local function renderWeek(page: Instance, season: ClientState.SeasonInfo, now: number)
	local card = ClientState.find(page, "WeekCard", "GuiObject")
	local row = season.row
	setShown(page, "WeekCard", row ~= nil)
	if row == nil then
		return
	end
```
Replacement code (complete function, :307-346, paste as-is):
```lua
local function renderWeek(page: Instance, season: ClientState.SeasonInfo, now: number)
	local card = ClientState.find(page, "WeekCard", "GuiObject")
	local row = season.row
	-- From the Grand Weigh-Off on the race weeks are over and the encore's varieties are off the
	-- stall, so the card ("Every fall variety is back") goes; before the opening it shows week 1,
	-- as the field's week board does.
	local shown = row ~= nil and season.state ~= States.Closed
	setShown(page, "WeekCard", shown)
	if row == nil or not shown then
		return
	end
	local week = shownWeek(row, now)
	local name, picture = raceEntry(row.raceCrops[week])
	ClientState.setPicture(ClientState.find(card, "Portrait", "ImageLabel"), picture)
	setText(card, "NameLabel", name)
	local open = season.state == States.Open
	local endsAt = SeasonCalendar.weekEndsAt(row, week)
	setShown(card, "UntilLabel", open)
	setText(
		card,
		"UntilLabel",
		if open
			then ClientState.copy(
				"StallUntil",
				{ date = ClientState.localTime(endsAt, WEEK_UNTIL_FORMAT) }
			)
			else ""
	)
	local nextEntry = row.raceCrops[week + 1]
	local hasNext = open and nextEntry ~= nil
	setShown(card, "NextLabel", hasNext)
	if hasNext then
		local nextName = raceEntry(nextEntry)
		local startsAt = SeasonCalendar.weekStartsAt(row, week + 1)
		setText(
			card,
			"NextLabel",
			ClientState.copy(
				"WeekNext",
				{ crop = nextName, date = ClientState.localTime(startsAt, WEEK_NEXT_FORMAT) }
			)
		)
	end
end
```

#3 [MEDIUM]: On the Grand Weigh-Off's day the come-back chip says "Your Prize Pumpkin grows again tomorrow"
Location: StarterPlayer.StarterPlayerScripts.Client.GoalPicker:439-476, startComeBack (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/GoalPicker.luau:456)
Expected: GoalBackPrize shows only when it is true.
- Tends close at finaleAt, Sat 28 Nov 18:00 UTC (A2, A6).
- Missed-day growth stops before the finale's UTC day (review 110's port).
Actual:
- The line shows whenever PrizeTendDays > 0 and PrizeTendsToday > 0.
- SeasonService publishes PrizeTendsToday for the whole UTC day of the last tend (SeasonService:800-804). That includes Sat 28 Nov, before and after 18:00.
Impact:
- On the finale day, the traffic peak the date was chosen for, a player may tend once more and then wait at the patch past Goals.ComeBackSessionSeconds (480 s).
- That player is told the Prize grows again tomorrow. It never grows again, and at 18:00 the result notice says the opposite.
Fix: luau-scripter — show GoalBackPrize only while the season is open and the next UTC day starts before finaleAt. Otherwise the existing moon and gift branches take over.
Current code (:80-81):
```lua
local TRAIL_PRIZE = "Prize" -- Drop 4: the trail to the own bed's TendAnchor
local PRIZE_ITEM = "Prize" -- Config.Portraits.Items.Prize
```
Replacement code (paste as-is):
```lua
local TRAIL_PRIZE = "Prize" -- Drop 4: the trail to the own bed's TendAnchor
local PRIZE_ITEM = "Prize" -- Config.Portraits.Items.Prize
local SECONDS_PER_DAY = 86400 -- a calendar fact (DayMath's), not a tunable
```
Current code (:455-456):
```lua
	local prize = ClientState.prize()
	if prize.tendDays > 0 and prize.tendsToday > 0 then
```
Replacement code (replaces :439-476, the comment and startComeBack, paste as-is):
```lua
-- Drop 4: GoalBackPrize ("Your Prize Pumpkin grows again tomorrow") only while it is true: the
-- season open and the next UTC day starting before the Grand Weigh-Off closes tends. On the
-- finale's own day, and after it, the Prize Pumpkin has no tomorrow.
local function prizeGrowsTomorrow(): boolean
	local season = ClientState.season()
	local row = season.row
	if row == nil or season.state ~= SeasonCalendar.States.Open then
		return false
	end
	local today = math.floor(ClientState.seasonNow() / SECONDS_PER_DAY)
	return (today + 1) * SECONDS_PER_DAY < row.finaleAt
end

-- The host strolls at the gate; the chip names tomorrow: the Prize Pumpkin once it was tended today
-- and it grows again tomorrow (Drop 4), else the rarest moon crop growing, else tomorrow's gift,
-- else the waiting gift. Never a mutation (they are rolled at harvest).
local function startComeBack()
	_comeBackUsed = true
	FairLife.comeBackStroll(ClientState.patch().hostMark)
	local moon: Crop? = nil
	for slotIndex in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		local crop = if state then Content.CropById[state.crop] else nil
		if crop and crop.moon and (moon == nil or crop.rarity > moon.rarity) then
			moon = crop
		end
	end
	local goal: Goal =
		{ kind = "ComeBack", key = "ComeBack", text = "", image = "", target = "", done = false }
	local prize = ClientState.prize()
	if prize.tendDays > 0 and prize.tendsToday > 0 and prizeGrowsTomorrow() then
		goal.text = ClientState.copy("GoalBackPrize")
		goal.image = ClientState.itemImage(PRIZE_ITEM)
	elseif moon then
		goal.text = ClientState.copy("GoalBackCrop", { crop = moon.displayName })
		goal.image = ClientState.cropImage(moon.id)
	elseif not ClientState.giftReady() then
		local gift = Content.GiftTiles[ClientState.giftTile() % #Content.GiftTiles + 1]
		local crop = ClientState.cropName(gift.cropId or "")
		goal.image = ClientState.itemImage("GiftBox")
		goal.text = if gift.coins
			then ClientState.copy("GoalBackCoins", { coins = gift.coins })
			elseif gift.seeds == 1 then ClientState.copy("GoalBackSeed", { crop = crop })
			else ClientState.copy("GoalBackSeeds", { n = gift.seeds or 0, crop = crop })
	else
		goal.text = ClientState.copy("GoalGiftWaiting")
		goal.image = ClientState.itemImage("GiftBox")
	end
	_comeBack = goal
	evaluate()
end
```

#4 [LOW]: PrizeRaceBoard's Sub line is never written (Game Master decision 19 #2)
Location: ServerScriptService.Services.StandingsService:420-467, writeBoard and writeBoards (mirror: src-mirror/ServerScriptService/Services/StandingsService.luau:454). Also ReplicatedStorage.Shared.Config.Content:831-835 (Text).
Expected: per decision 19 #2, Text.PrizeRaceNote "Boosts and passes never count here" is written into PrizeRaceBoard.RaceFace.RaceGui.Sub, the way the week board's Sub gets WeekRaceNote.
Actual: writeBoards passes nil as the Prize board's sub. The Sub label exists in Edit (TextLabel, TextSize 28, not scaled, the same as the week board's) and stays "".
Impact: the Prize race's purchase-proof rule is not stated beside the week board's "Boosts and passes count in the weekly race". The words are true: the Prize race value is built only from tends and days (review 110).
Fix: luau-scripter — add the Text row and pass it as the Prize board's sub. Both edits are below.
Current code (Content:831-835):
```lua
	RaceEmpty = "Your pumpkin could be here",
	RaceBoardRow = "%d. %s lbs · %s",
	PrizeBedDaysMedal = "Tended %s days · %s", -- the tend-days, then the medal's displayName
	PrizeBedDayMedal = "Tended 1 day · %s", -- PrizeBedDaysMedal when the count is 1
}
```
Replacement code (paste as-is):
```lua
	RaceEmpty = "Your pumpkin could be here",
	RaceBoardRow = "%d. %s lbs · %s",
	PrizeRaceNote = "Boosts and passes never count here", -- the PrizeRaceBoard's Sub (decision 19)
	PrizeBedDaysMedal = "Tended %s days · %s", -- the tend-days, then the medal's displayName
	PrizeBedDayMedal = "Tended 1 day · %s", -- PrizeBedDaysMedal when the count is 1
}
```
Current code (StandingsService:451-454):
```lua
local function writeBoards()
	local map = workspace:FindFirstChild(NAME.Map)
	local field = if map then map:FindFirstChild(NAME.Field) else nil
	writeBoard(field, NAME.PrizeBoard, Text.PrizeRaceTitle, nil, _prize.rows)
```
Replacement code (complete block :420-467, both functions, paste as-is):
```lua
-- The board's title, its sub-line (each board's note: PrizeRaceNote on the Prize board,
-- WeekRaceNote on the week board) and its rows: the shown rows, then Text.RaceEmpty on the first
-- empty row only and "" on the rows after it (decision 16 #5).
local function writeBoard(
	field: Instance?,
	boardName: string,
	title: string,
	sub: string?,
	rows: { Row }
)
	local board = if field then field:FindFirstChild(boardName) else nil
	local face = if board then board:FindFirstChild(NAME.RaceFace) else nil
	local gui = if face then face:FindFirstChild(NAME.RaceGui) else nil
	if gui == nil then
		return
	end
	setText(findLabel(gui, NAME.Title), title)
	if sub then
		setText(findLabel(gui, NAME.Sub), sub)
	end
	for rank = 1, Tuning.BoardRows do
		local row = rows[rank]
		local text = ""
		if row then
			text = boardRow(rank, row)
		elseif rank == #rows + 1 then
			text = Text.RaceEmpty
		end
		setText(findLabel(gui, NAME.RowPrefix .. tostring(rank)), text)
	end
end

local function writeBoards()
	local map = workspace:FindFirstChild(NAME.Map)
	local field = if map then map:FindFirstChild(NAME.Field) else nil
	-- Decision 19: the Prize race is purchase-proof (tends and days only), and its board says so in
	-- plain words, the twin of the week board's note.
	writeBoard(field, NAME.PrizeBoard, Text.PrizeRaceTitle, Text.PrizeRaceNote, _prize.rows)
	local weekRow = _week.row
	if weekRow then
		-- Decision 2: the weekly race counts boosts and passes, and its board says so in plain
		-- words.
		writeBoard(
			field,
			NAME.WeekBoard,
			weekTitle(weekRow, _week.week),
			Content.Copy.WeekRaceNote or "",
			_week.rows
		)
	end
end
```

#5 [LOW]: The ripe beacon's endless bob tween is never cancelled when the beacon goes
Location: StarterPlayer.StarterPlayerScripts.Client.PatchView:51 (type Beacon), :441-447 removeBeacon, :481-483 addBeacon (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/PatchView.luau:482)
Expected: an endless tween ends with its owner. The codebase does this everywhere else: ActionBubble's glows, FairLife's lantern breaths and Satchel's highlight all Cancel their "float" tweens.
Actual:
- addBeacon starts `Fx.tween(gui, "float", ...)` and drops the Tween. In Fx's INFO, "float" has RepeatCount -1 and reverses, so it never ends.
- removeBeacon destroys the attachment without cancelling the tween.
Impact: whether TweenService stops a tween whose instance is destroyed is not documented (Not confirmed). If it does not, each removed beacon leaves a tween writing a destroyed BillboardGui every frame for the rest of the session. That is a handful per session, bounded by ripenings away from the patch.
Fix: luau-scripter — keep the tween in the Beacon record and Cancel it in removeBeacon.
Current code (:51):
```lua
type Beacon = { attachment: Attachment, gui: BillboardGui } -- a ripe call-back over a slot
```
Replacement code (paste as-is):
```lua
-- A ripe call-back over a slot: its attachment, its billboard and the billboard's endless bob.
type Beacon = { attachment: Attachment, gui: BillboardGui, bob: Tween }
```
Current code (:441-447):
```lua
local function removeBeacon(slotIndex: number)
	local beacon = _beacons[slotIndex]
	_beacons[slotIndex] = nil
	if beacon then
		beacon.attachment:Destroy()
	end
end
```
Replacement code (complete function, paste as-is):
```lua
local function removeBeacon(slotIndex: number)
	local beacon = _beacons[slotIndex]
	_beacons[slotIndex] = nil
	if beacon then
		beacon.bob:Cancel() -- the float token repeats forever: it ends with its beacon
		beacon.attachment:Destroy()
	end
end
```
Current code (:481-484):
```lua
	Fx.tween(gui, "pop", { Size = size })
	Fx.tween(gui, "float", { StudsOffsetWorldSpace = Vector3.new(0, BEACON_BOB_STUDS, 0) })
	_beacons[slotIndex] = { attachment = attachment, gui = gui }
end
```
Replacement code (block, paste as-is):
```lua
	Fx.tween(gui, "pop", { Size = size })
	local bob =
		Fx.tween(gui, "float", { StudsOffsetWorldSpace = Vector3.new(0, BEACON_BOB_STUDS, 0) })
	_beacons[slotIndex] = { attachment = attachment, gui = gui, bob = bob }
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385, unchanged.
  - Step 5 adds no product, pass, price or grant.
  - The Treats tab only prompts a purchase (Satchel.buy, in pcall).
- ProcessReceipt count: 1, at MonetizationService:385 (Studio script_grep "ProcessReceipt =").
  - "PurchaseFinished" appears only in the server's PromptGamePassPurchaseFinished handler (MonetizationService:188, 386).
- PolicyService: not applicable. There is no paid random item and no paid trading.
  - The Prize Pumpkin has no roll.
  - Evenings are free, time-based look shares, the same for everyone.
  - Faces are a pick from a list.
  - Looks on coin-bought seeds are the standing questionnaire entry (2026-10-14).
- Free text between players: none.
  - TextBox census: 0 in the DataModel, and 0 in scripts (script_grep).
  - DisplayNames appear only as arguments in fixed templates (RaceBoardRow, PrizeBedOwner) and in the Season tab's race NameLabels.
  - The face is a fixed index. NPC lines come from Content.Lines.
- Client-supplied amount/reward/position/outcome: none.
  - Season_Tend carries no payload (Season:261).
  - Season_Face carries the button's FaceIndex attribute 1..6 (Season:268), validated server-side (review 110).
  - All 10 FireServer sites are literal, with no alias.

VERIFIED CORRECT:
- Security and kid safety:
  - Remotes:
    - Season.tend and pickFace fire by exact path (script_grep, Studio).
    - The client wiggles instead of sending when Season.canTend is false: PrizeReady and the bed within Season.ReachStuds 16, which is wider than the 12-stud focus.
    - onFaceTap checks Halloween, planted, reach, a new face and the 1 s cooldown before sending.
  - No countdown or season prompt beside a Robux price:
    - Robux prices exist only on the satchel's Treats tab (TreatPrice; script search).
    - FairEvents.chipAside and Hud.renderCaption hide the event chip and the round caption while any panel is open: the satchel, the stall or the face picker. The marker also hides on Treats (markerInRow).
    - Satchel.currentTab() returns "" while the satchel is closed, so nothing stays hidden after it closes.
    - The only overlap is the satchel's 0.2 s leave tween.
    - The Season tab's dot (PrizeReady) carries no time words.
  - S5 opt-in:
    - askOptIn runs only as the Planted banner's after-step, so at most once a season per player. _optInAsked is set first, so once a session.
    - It returns in Studio (Season:447).
    - CanPromptOptInAsync and PromptOptIn are each in pcall inside task.spawn, and nothing waits on them.
  - No gambling look:
    - The evening words are EventLook "More Moonlit pumpkins".
    - The chip says "12:34 left" / "Starts in 1:59".
    - shareMultiplier is never shown. No odds, reels or multipliers anywhere.
  - Boost disclosure:
    - WeekRaceBoard.Sub = Copy.WeekRaceNote (StandingsService:459-465).
    - The Season tab's WeekRace.NoteLabel = the same Copy row (SeasonPage:422).
- Season edges:
  - No client path can error at join, at the opening, at Halloween's start or end, or after endsAt:
    - every attribute read goes through ClientState.num, pnum, whole or stringOrEmpty, with defaults;
    - the new modules use ClientState.find, which is nil-safe, and FindFirstChild with nil checks;
    - Portraits.image(nil) returns "", so a missing key is a blank picture, never an error;
    - DateTime and notification calls are in pcall;
    - FairClient inits each module and runs each step in pcall.
  - Every WaitForChild without a timeout targets an instance saved in the place: Shared, Config, SeasonCalendar, Remotes with 10 RemoteEvents (present in Edit), PlayerGui and the 6 ScreenGuis. The new modules call none; Fx's Assets waits time out at 5 s.
  - Before the opening:
    - the chip is hidden (the preview only runs from 16:05:30);
    - there is no Prize mode (Season.focusDistance needs SeasonState Open), and the TendPrompt stays off;
    - there is no Prize goal, no intro and no Season dot;
    - the stall and the Index hide the fall crops;
    - the tab renders; issue #2 (a) is the one wrong line.
  - The opening in a running server:
    - Season.onSeason sees Before→Open and says HostSeasonOpen.
    - ActionBubble, GoalPicker, Satchel and Stall re-render from sections Season and Prize and their second steps.
    - FairEvents previews Golden Hour at 16:05:30 and plays its sound and line at 16:07:30.
  - Halloween:
    - The FaceButton follows Dressing, and closeFaces runs at the end.
    - Lantern Night's boost turns on and off through setSky.
    - No PointLight sits in a swapped piece (18 under Map, 0 in SeasonParked).
  - Finale: Prize mode and the goal end at Closed, and row 30 becomes a notice.
  - After endsAt: the row is nil, so the chip is hidden, the page says SeasonClosed and the WeekCard is hidden.
- Data:
  - No schema change this step (schema-guard v3 over v2).
  - The server changes are the three fixes from 110 plus decision 16's words.
- Review 110 landed exactly as written:
  - #1: RemoteSet (ClientState:146-147), Remotes (:291-292), Season.tend (:260-262) and pickFace (:267-269), the same text as the review's block.
  - #2: writeBody's tail (StandingsService:765-774) byte for byte, and checkConfig `> 0` (:961).
  - #3: readDevClock clears the offset first (SeasonService:1471).
  - #4: queueWrite sets `slot.player = player` (:819-821).
  - Side effects re-checked:
    - kick still waits out the gap from lastAt (:783), so a failed write retries after about 27 s and never spins;
    - clear still keeps a busy or scheduled slot (:872);
    - live, readDevClock removes the attribute on every init.
- Report 111, decisions 1-9: all accepted.
  - 1: the Studio skip; the opt-in can only be seen live.
  - 2: per-light Lantern Night delays (token-guarded).
  - 3: chip and caption hidden under any panel; the Season dot; the Call caption for everyone (Clarity fix 1).
  - 4: banner lock, ContestCard wait, queue of 2, medal replaces tend.
  - 5: the start sound from 1 sale.
  - 6: the intro marked done once due, greeting within 40 studs.
  - 7: KeeperNewVariety on a variety's first 24 h, never in the encore.
  - 8: the moon from WeighCameraMark toward the Windmill bearing, with no absolute position.
  - 9: the display coins use the server's own floor rule.
- Report 111, fixes and issues:
  - Fixes #5 (Season:447) and #6 (FairLife:717-733) are accepted.
  - Issues #1, #3, #5, #6 and #7 are decided by decision 19. #2 is issue #4 here.
  - #4 is verified fixed: Face1-6.Portrait in Edit equal Config.Portraits' six ids.
- Decision 16 and the handoff:
  - Q1: FACE_UNPICKED_ITEM Event_LanternNight (Season:74, :161-164).
  - Q2: RaceBoardRow (StandingsService:416-418); PrizeBedDaysMedal and PrizeBedDayMedal (SeasonService:536-546).
  - Q3: isCropNew (ClientState:724-736) and renderSale (Stall:136-140).
  - Q4: SeasonBag... Items.SeedBag on the encore card (SeasonPage:54, :299-305).
  - #5: RaceEmpty on the first empty row only, on the server (:439-448) and the client (SeasonPage:352-373).
  - #7: the words (Content:986-987, 1006).
  - Prize bubble states and wiggle (Season.focusView, ActionBubble.renderPrize and tendPrize):
    - "+N lbs" = dayGain(tendDays+1) for the day's first tend, extraTendGain(tendDays) for an extra; PrizeTendsToday is 0 on a new UTC day (SeasonService:800-804).
  - Hud caption kinds Countdown, Now, Call (everyone) and Next/Place/Entered (newcomers), with a 4 s hold.
  - GoalPicker TIE_ORDER Ribbon 1, Prize 2, Plot 3, Index 4.
  - Notify rows 29 and 30: numbers only, indexes 1..30 (:282-305).
  - Stall cards follow the season clock: sorted first, NewBadge only in the first sale, Until in local time.
  - Index rows and plant mode by release.
- Memory and lifecycle:
  - 12 new RBXScriptConnections, each bound once at init to a ResetOnSpawn-false GUI (all six ScreenGuis false in Edit):
    - FacePicker CloseButton and Face1-6 (7);
    - EventChip (1);
    - SeasonPage's UIListLayout and ShowMeButton (2);
    - TendButton and FaceButton (2).
  - Plus 18 ClientState.on handlers.
  - Per frame:
    - Season.onRender: one Visible read; distance only while the picker is open.
    - FairEvents.onRender: one WorldPosition write while motes exist.
    - ActionBubble's Prize focus: a cached bed and at most 4 FindFirstChild.
  - Per second, all cheap:
    - Season, FairEvents and Hud caption;
    - GoalPicker's Prize trail;
    - Satchel's 11 release checks, with SeasonPage.render only while its tab shows;
    - Stall.renderSale only while the stall is open;
    - PatchView's 5-slot beacon pass.
  - Timers are token-guarded: banner, picker, chip, caption and lantern restarts. EventGrade is made once, motes are released, the moon is destroyed 2.5 s after the evening.
  - Nothing is character-bound, so nothing leaks across a respawn, and a rejoin is a fresh client. The leftovers are #1 (stale visuals) and #5 (a tween).
- Cross-system:
  - Attributes and keys: every Attr, Copy, Text and Lines key the client uses exists in Content (scripted check: 0 missing).
  - Module calls: every cross-module call resolves to a defined function (scripted check: 0 missing).
  - UI: 44 UI Brief paths are present with the expected classes. FaceIndex is 1..6 on Face1-6.
  - Assets:
    - Fx templates: GoldSparkle, FrostFlecks, TendBurst, WaterSplash, DirtPuff, Confetti, JackGlow.
    - MoonBillboard: MaxDistance inf, Brightness 2.
    - RipeBeacon: Active false, no buttons.
  - Beds: 6 TendPrompts, Enabled false, E, Custom, MaxActivationDistance 12.
  - Ui_Notify layouts:
    - Server row 29 is (tendDays, added, committed.lbs, tendsToday), sent after present() (SeasonService:942-949). Row 30 is (tier, lbs, coins) (:842).
    - The client reads them in the same order.
- Conventions:
  - --!strict is on line 1 of all 47 scripts (Edit census).
  - task.* only. No wait, spawn, delay, loadstring or TODO in the three new modules.
  - Instance.new is followed by Parent.
  - Constants are named UPPER_SNAKE, and tunables come from Balance.Season and Balance.Standings.
- Not confirmed:
  - Strict type analysis: Studio Script Analysis is not reachable through the MCP.
  - S5 can only be seen live. Check after Alt+P with an eligible 13+ account: plant, then the Planted banner, then Roblox's opt-in prompt once, and not again in the session.
  - #5's engine behaviour: does Destroy stop a playing tween?
  - The 37 Drop 4 ids: PreloadAsync Success in a play session, then content/assets.json (decision 13).
  - Test 5 should read PrizeRaceBoard.Sub's fit after #4.
  - #1 runtime proof:
    1. DevSeasonClock 1792972790. Within 10 s Host.CostumeHat is on the host.
    2. At the next call, on the Client, check that CostumeHat.Handle.LocalTransparencyModifier equals Host.Head's mid-fade. Today it stays 0.
  - #2 checks, on the Season tab:
    - clock 1792700000: Evening1.TimeLabel contains a weekday;
    - clock 1795900000: WeekCard.Visible is false;
    - clock 1796000000: Evenings.Visible is false.
  - #3 check: clock 1795870800, tend, then let the come-back beat fire. The chip must not read GoalBackPrize.
  - Informational, no fix asked:
    - At the opening, a player idle at the gate gets the intro greet less than 3 s after HostSeasonOpen. FairLife's 6 s line gap then drops the greet's words, so the host waves silently; the chip and the trail still guide.
    - Season.result holds the purse when row 30 arrives. If the notice waits behind a moment for more than Contest.PurseHoldMaxSeconds (3.5), the coins count before the card's fly. Cosmetic.

WAITING ON AIDEN:
- None

FIX ORDER: #1-#5 are independent; apply them in one fix round.
- FairLife.setup.
- SeasonPage: the format constant, eveningStart, renderEvenings and renderWeek.
- GoalPicker: SECONDS_PER_DAY, prizeGrowsTomorrow and startComeBack.
- Content.Text, plus StandingsService.writeBoard and writeBoards.
- PatchView: the Beacon type, removeBeacon and addBeacon.
Then mirror, run mirror-gate (expect 0 findings), and a focused re-review of those functions. Separately, the Game Master's decision 13 step for the 37 portrait ids in content/assets.json.

VERDICT: NEEDS FIXES