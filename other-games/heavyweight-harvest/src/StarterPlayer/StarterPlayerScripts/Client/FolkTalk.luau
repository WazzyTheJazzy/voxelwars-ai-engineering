--!strict
-- FolkTalk: what the fair's people say (architecture-v2-drop4-1 B4's lines, B5; Scripts Detail;
-- the experience handoff 143 sections 3.2 and 6). Every line is a fixed Content.Lines row on one
-- pooled Assets.Ui.FolkSay card (a fair-styled paper card, never the chat window and never
-- DisplayBubble): Adornee the speaker's Head at its badge's anchor (FairLife.badgeOffset), the
-- card raised over a badge as the handoff authored it and lowered to NO_BADGE_OFFSET for a speaker
-- whose badge is not drawn (none, or the camera beyond its Npc.NameDisplayStuds; checked per
-- line), its MaxDistance the line's reach (FolkTalk.SayStuds; a reaction's ReactSayStuds,
-- decision 16 #4); it pops in (PopScale from POP_FROM, the pop token), holds
-- FolkTalk.LineMinSeconds + LineSecondsPerChar a character (at most LineMaxSeconds) and leaves (to
-- LEAVE_SCALE, the leave token). No line names anyone: the words are Content's.
-- - A person speaks after it noticed the player (FairFolk's "Notice": a glance, or a tender
--   looking up), while that notice is fresh (Folk.GlanceRepeatSeconds): its pool in order,
--   greeting first, never a line twice in a session, each line only in its Content.FolkLineWhen
--   context (FolkRules.nextLine); an empty pool leaves it to its gestures.
-- - The budget (B5): one line on screen; FolkTalk.LineGapSeconds between any two starts and
--   SpeakerGapSeconds per speaker, both x LongStayGapScale once the player has stayed
--   LongStaySeconds within LongStayStuds of one spot; none within HostQuietSeconds of a host or
--   keeper line (FairLife.lastLineAt), during a moment or its lock, with a panel open, with the
--   head behind the HUD row (FairLife.headClearAt), outside the Near tier or the card's reach; none
--   in the LineMaxSeconds + HostQuietSeconds before the host's call at the bell, nor from the bell
--   until her call has started (B2: "No text"); none in the session's first QuietAfterJoinSeconds
--   or before TutorialStep MinTutorialStep.
-- - Reactions are priority lines: they skip the gaps and the moments (a weigh-in frames its own
--   shot, as FairLife's lines do) but still wait for an empty card and a clear head, at most
--   Npc.PriorityWaitSeconds, then drop. A grower's bestLine follows FairFolk's "Best" (at most
--   once per FolkTalk.ReactRepeatSeconds per grower); its beatenLine comes BeatenDelaySeconds into
--   a ceremony that froze this player in places 1-3 above that Hub grower (off the podium counts
--   as below; the highest-placed such grower speaks), once per grower per session, never when
--   the player is not on the podium.
-- - Tap to chat (S2): FolkTalk is ActionBubble's Talk provider. Its offer is the nearest shown
--   person with words within Ui.PromptDistanceStuds of the character that can answer now
--   (FairFolk.canAnswer); each person with words carries a client-made Style Custom TalkPrompt on
--   its root (on only while its offer has the bubble's focus). Say hello, that prompt's E or a
--   tap on the person is the player's own request: it skips LineGapSeconds and SpeakerGapSeconds,
--   keeps one line at a time, TapCooldownSeconds, no repeats and the quiet start. A standing person
--   turns to the player for the line and, with no line to give then, waves. A walker answers with
--   its head (FairFolk's S5 glance, held for the answer; decision 31) and never waves, so it is
--   offered and tappable only while that head can turn to the player: a walker walking away is
--   passed by like a person out of reach.
-- Hook: LastLine (the Lines key last said) on Workspace.ClientFx.People.
-- Drop 4.1.1 (buglist #89, experience handoff 179 3.1, 3.3): footprints(out) gives the HUD row's
-- yield (FairClient registers it with Hud) the card while it shows, from its top down to its tail's
-- tip or, while the speaker's badge is drawn, the name plate's bottom; and the badge of the person
-- "Say hello" is offered for, while that offer has the bubble's focus and the badge is drawn.
-- Drop 4.1.3 "The fair's people" (experience handoff 200 H2, H6-H8; buglist #94, #95): Say hello
-- stands on the name tag. The Talk offer also carries the person's id, its drawn tag's plate (with
-- the sun hat's left end) or, with no tag drawn, the tag's anchor, and the other tags drawn now,
-- for ActionBubble's TagHello and HelloFloat. There is no offer during TapCooldownSeconds, while
-- the card shows a line the player asked for, or while the nearest person speaks (review 202 #2),
-- and a world tap's request plays UiTap only when it is taken. The talk target's footprint joins
-- Say hello's own rect (ActionBubble.helloRect).
-- onRender (after FairFolk, before Hud) makes room for a line and for Say hello: any other badge
-- drawn now that meets the target's plate and Say hello, or the card and its speaker's badge,
-- stands aside (Enabled false, TagAside true on the BillboardGui) until RowYield.HoldSeconds after
-- it clears; the target's and the speaker's own badges never do. badgeShown reads the owner's rule
-- (FairFolk's fade), never Enabled, so a step-aside cannot move a card or Say hello off its tag.
-- Drop 4.1.4 (buglist #110, report 205c item 8a): Say hello and a line's card are never drawn over
-- each other. At a line's start, a Say hello still leaving where the card is drawn hides at once
-- (onRender: ActionBubble.clearHelloFrom with the card's footprint at its Label's largest, since its
-- first frame may still hold the last line's size). At its end Say hello comes back for the speaker,
-- and after a line the player asked for, only once the card's leave has ended (Enabled false), not
-- when close() runs.
-- Drop 5 (rebase 185 FolkTalk; report 231a): a line's context gets the fair's games
-- (ClientState.fairLines(), FolkRules.lineContext's third argument), so the "fair" and
-- "game:<id>" lines play only while the fair is open and not paused, and only for an enabled
-- game; and the Talk provider's activate takes the pressed button (ActionBubble's Provider).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FolkRules = require(ReplicatedStorage.Shared.FolkRules)
local ActionBubble = require(script.Parent.ActionBubble)
local ClientState = require(script.Parent.ClientState)
local FairFolk = require(script.Parent.FairFolk)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type Person = FairFolk.Person
type Npc = FairLife.Npc
type Offer = ActionBubble.Offer
type Rect = ActionBubble.Rect
type Tag = ActionBubble.Tag

type Speaker = {
	person: Person,
	used: { [string]: boolean },
	lastLineAt: number,
	lastReactAt: number,
	beatenSaid: boolean,
	noticedAt: number,
	prompt: ProximityPrompt?, -- S2: its TalkPrompt on its root
	hat: boolean, -- Drop 4.1.3 (H2): its badge wears the sun hat (its tag's left end is the hat's)
}

type Request = { speaker: Speaker, key: string, requestedAt: number, beaten: boolean }

-- Drop 4.1.3 (H2): a GuiObject's box in its parent's, read once from its Position, Size and
-- AnchorPoint: on each axis a share of the parent's size plus px, so a frame's rects are numbers.
type Box = {
	xShare: number,
	xPx: number,
	yShare: number,
	yPx: number,
	wShare: number,
	wPx: number,
	hShare: number,
	hPx: number,
}

-- A badge FolkTalk.onRender meets this frame (H8): FairFolk's person or FairLife's NPC, and its
-- billboard's rect.
type BadgeVisit = (
	person: Person?,
	npc: Npc?,
	badge: BillboardGui,
	x0: number,
	y0: number,
	x1: number,
	y1: number
) -> ()

local Talk = Balance.FolkTalk
local Folk = Balance.Folk
local Attr = Content.Attributes

local ASSETS, ASSETS_UI, CARD_TEMPLATE = "Assets", "Ui", "FolkSay"
local CARD, TAIL, TAIL_COVER, LABEL, POP_SCALE = "Card", "Tail", "TailCover", "Label", "PopScale"
local NO_BADGE_OFFSET = -8 -- handoff 143 3.2: a speaker with no badge has its card this low (px)
local POP_FROM = 0.7 -- handoff 143 3.2: in from 0.7 (pop) ...
local LEAVE_SCALE = 0.85 -- ... out to 0.85 (leave)
local TIER_NEAR, STATE_GATHER = "Near", "Gather"
local REACT_NOTICE, REACT_BEST = "Notice", "Best"
local PODIUM_PLACES = 3
local MODE_TALK = "Talk" -- ActionBubble's mode for a person (S2)
local TALK_PROMPT = "TalkPrompt"
local COPY_TALK = "ButtonTalk" -- "Say hello"
local EMOTE_WAVE = "Wave" -- a person with no line to give waves
local KIND_CARD, KIND_BADGE = "Card", "Badge" -- handoff 179 8: the RowYield hook's words
local LABEL_LIMIT = "UISizeConstraint" -- the Label's max: the card's size before it is drawn
local TAIL_TIP_PX = 10 -- handoff 179 3.1: the tail's tip below the card (a 14-px square, turned)
local PLATE_BOTTOM_PX = 4 -- handoff 179 3.1: a drawn badge's plate ends this far above its anchor
local MIN_SCALE = 0.01 -- a pop's floor, so the card's unscaled size can still be read
local BADGE_TEMPLATE, BADGE_PLATE, BADGE_HAT = "FolkBadge", "Plate", "SunHat" -- Drop 4.1.3 (H2)
local SOUND_TAP = "UiTap" -- H6: a world tap's request, once it is taken

local FolkTalk = {}

local _folder: Folder? = nil
local _card: BillboardGui? = nil
local _label: TextLabel? = nil
local _pop: UIScale? = nil
local _pieces: { GuiObject } = {} -- Card, Tail, TailCover: lowered together for a badgeless speaker
local _badgeOffset = 0 -- their authored Y offset (over a badge)
local _speakers: { [Person]: Speaker } = {}
local _current: Speaker? = nil
local _currentPriority = false -- the card's line is a reaction: it reaches Talk.ReactSayStuds
local _token = 0
local _lastLineAt = -math.huge
local _priority: Request? = nil
local _stayAt: Vector3? = nil
local _staySince = 0
local _ceremonySeen = 0
local _localUserId = Players.LocalPlayer.UserId
local _lastTapAt = -math.huge -- S2: the player's last request (TapCooldownSeconds)
local _offerSpeaker: Speaker? = nil -- whom the Talk offer is for
local _tapNear: { Instance } = {} -- the near speakers' rigs, rebuilt for each tap (tapTargets)
-- Drop 4.1.3 (H2): the offer's tag and the other tags drawn now, reused records
local _tag: Tag = { x0 = 0, y0 = 0, x1 = 0, y1 = 0, left = 0 }
local _others: { Rect } = {}
local _otherCount = 0
-- The one Talk offer, reused every frame (its fields change; ActionBubble reads them).
local _offer: Offer = {
	distance = 0,
	point = Vector3.zero,
	mode = MODE_TALK,
	view = nil,
	prompt = nil,
	id = nil,
	tag = nil,
	anchor = nil,
	others = _others,
	otherCount = 0,
}
local _cardFrame: GuiObject? = nil -- the card's Card frame, for its drawn size (Drop 4.1.1)
local _cardMax = Vector2.zero -- its size before it is drawn: the Label's max (handoff 179 3.1)
local _cardPerson: Person? = nil -- whose line the card shows, and the Y offset say() gave it
local _cardOffset = 0
local _currentRequested = false -- Drop 4.1.3 (H6): the card shows a line the player asked for
local _plateBox: Box? = nil -- H2: Assets.Ui.FolkBadge.Plate in its billboard, read at init ...
local _hatBox: Box? = nil -- ... and its SunHat in the plate
-- H8: this frame's protected rects (reused), the badges standing aside, and the pass's clock
local _protected: { Rect } = {}
local _protectedCount = 0
local _asidePeople: { [Person]: boolean } = {}
local _asideNpcs: { [Npc]: boolean } = {}
local _passNow = 0
local _cardReach: Rect = { x0 = 0, y0 = 0, x1 = 0, y1 = 0 } -- Drop 4.1.4 (#110), reused

-- The card ----------------------------------------------------------------------------------------

-- Drop 4.1.4 (#110): whether the card is drawn for this person's line now, from say() to the end of
-- its leave (Enabled), so Say hello comes back for that person only once the card has gone.
local function cardShowsFor(person: Person): boolean
	local card = _card
	return card ~= nil and card.Enabled and _cardPerson == person
end

-- The card leaves; once its leave has ended (Enabled false), Say hello may come back after a line
-- the player asked for (H6; Drop 4.1.4, #110: not while the card still draws).
local function close(token: number)
	if token ~= _token then
		return
	end
	local card, pop = _card, _pop
	_current = nil
	_currentPriority = false
	if card == nil then
		_currentRequested = false
		return
	end
	if pop then
		local tween = Fx.tween(pop, "leave", { Scale = LEAVE_SCALE })
		tween.Completed:Once(function()
			if token == _token and _current == nil then
				card.Enabled = false
				_currentRequested = false -- H6: Say hello may come back
			end
		end)
	else
		card.Enabled = false
		_currentRequested = false
	end
end

local function holdSeconds(text: string): number
	local characters = utf8.len(text) or #text
	return math.min(Talk.LineMaxSeconds, Talk.LineMinSeconds + Talk.LineSecondsPerChar * characters)
end

-- The card's reach for a line: a reaction (bestLine, beatenLine) reaches ReactSayStuds, the Hub
-- growers' 39-50 studs from the Podium ViewMark (decision 16 #4); any other line SayStuds.
local function reachOf(priority: boolean): number
	return if priority then Talk.ReactSayStuds else Talk.SayStuds
end

-- Drop 4.1.3 (H8): whether a person's badge shows by its owner's rule (FairFolk's setAlpha: the
-- person shows, not parked), whatever a step-aside for #94 does to its Enabled.
local function personDrawn(person: Person): boolean
	return person.badge ~= nil and not person.parked and person.alpha < 1
end

-- Whether the speaker's badge is drawn now: it has one, shown by its owner's rule, with the camera
-- within its reach (FairLife.makeBadge's MaxDistance, Npc.NameDisplayStuds). A reaction reaches
-- ReactSayStuds, past the badge's reach, so its card can stand where no badge is drawn (report 152
-- #4).
local function badgeShown(person: Person, head: BasePart): boolean
	local badge = person.badge
	local camera = workspace.CurrentCamera
	if badge == nil or not personDrawn(person) or camera == nil then
		return false
	end
	return (head.Position - camera.CFrame.Position).Magnitude <= badge.MaxDistance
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
	_currentRequested = false -- Drop 4.1.4 (#110): talkTo marks the player's own request after this
	_lastLineAt = now
	speaker.lastLineAt = now
	card.Adornee = head
	card.StudsOffset = FairLife.badgeOffset(person.model, head)
	card.MaxDistance = reachOf(priority)
	local offset = if badgeShown(person, head) then _badgeOffset else NO_BADGE_OFFSET
	_cardPerson, _cardOffset = person, offset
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

-- The rules ------------------------------------------------------------------------------------

local function quietStart(): boolean
	return ClientState.sessionSeconds() < Talk.QuietAfterJoinSeconds
		or ClientState.step() < Talk.MinTutorialStep
end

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

-- The long stay (B5): the player within LongStayStuds of one spot for LongStaySeconds.
local function gapScale(now: number): number
	local root = ClientState.root()
	if root == nil then
		return 1
	end
	local here = root.Position
	local anchor = _stayAt
	if anchor == nil or (here - anchor).Magnitude > Talk.LongStayStuds then
		_stayAt = here
		_staySince = now
		return 1
	end
	return if now - _staySince >= Talk.LongStaySeconds then Talk.LongStayGapScale else 1
end

-- B2's gathering: nothing competes with the host's call at the bell, which Podium rings when the
-- round's last lantern lights (Contest.LanternAtShare's last share of the round). No ordinary line
-- starts in the LineMaxSeconds + HostQuietSeconds before it, nor after it until a host or keeper
-- line has started (her call; HostQuietSeconds then holds), for at most that long. Play showed a
-- line starting in the bell's own second, still on the card at her call.
local function callSoon(): boolean
	local contest = ClientState.contest()
	local length = contest.endsAt - contest.startsAt
	if contest.startsAt <= 0 or length <= 0 then
		return false
	end
	local shares = Balance.Contest.LanternAtShare
	local untilCall = contest.startsAt + shares[#shares] * length - ClientState.serverNow()
	local window = Talk.LineMaxSeconds + Talk.HostQuietSeconds
	if untilCall > 0 then
		return untilCall < window
	end
	-- rung at os.clock() + untilCall (FairLife.lastLineAt is on os.clock too)
	return -untilCall < window and FairLife.lastLineAt() < os.clock() + untilCall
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

-- A noticed person's next line from its pool, in its context; nil when none is left.
local function nextKey(speaker: Speaker): string?
	local person = speaker.person
	local context = FolkRules.lineContext(
		ClientState.seasonNow(),
		person.state == STATE_GATHER,
		ClientState.fairLines()
	)
	return FolkRules.nextLine(person.row.lines, speaker.used, context)
end

-- A priority line: said now if the card is free and the head clear, else kept for
-- Npc.PriorityWaitSeconds.
local function tryPriority(now: number)
	local request = _priority
	if request == nil then
		return
	end
	if now - request.requestedAt > Balance.Npc.PriorityWaitSeconds then
		_priority = nil
		return
	end
	local speaker = request.speaker
	if _current ~= nil or quietStart() or not visible(speaker.person, true, reachOf(true)) then
		return
	end
	_priority = nil
	if say(speaker, request.key, now, true) then
		speaker.lastReactAt = now
		if request.beaten then
			speaker.beatenSaid = true
		end
	end
end

local function requestPriority(speaker: Speaker, key: string?, beaten: boolean)
	if key == nil then
		return
	end
	local now = os.clock()
	_priority = { speaker = speaker, key = key, requestedAt = now, beaten = beaten }
	tryPriority(now)
end

-- FairFolk's reactions: a notice opens the person's next line; "Best" its bestLine.
local function onReaction(person: Person, kind: string)
	local speaker = _speakers[person]
	if speaker == nil then
		return
	end
	local now = os.clock()
	if kind == REACT_NOTICE then
		speaker.noticedAt = now
	elseif kind == REACT_BEST and now - speaker.lastReactAt >= Talk.ReactRepeatSeconds then
		requestPriority(speaker, person.row.bestLine, false)
	end
end

-- The Beaten line (B4): when a ceremony freezes the podium with this player in places 1-3, the
-- highest-placed Hub grower below it (off the podium counts as below, the heavier first) says its
-- beatenLine BeatenDelaySeconds into the ceremony.
local function beatenGrower(contest: ClientState.Contest): number?
	local mine = 0
	local placed: { [number]: number } = {}
	for _, row in contest.podium do
		if row.lbs > 0 and row.userId == _localUserId then
			mine = row.place
		elseif row.lbs > 0 and row.grower > 0 then
			placed[row.grower] = row.place
		end
	end
	if mine == 0 then
		return nil
	end
	local best: number? = nil
	local bestRank = math.huge
	for index, grower in Content.FairGrowers do
		local place = placed[index]
		-- below the player on the podium ranks by place; off it, after every place, by weight
		local rank = if place then place else PODIUM_PLACES + 1 / math.max(grower.lbs, 1)
		if (place == nil or place > mine) and rank < bestRank then
			best, bestRank = index, rank
		end
	end
	return best
end

local function speakerOfGrower(index: number): Speaker?
	for person, speaker in _speakers do
		if person.row.growerIndex == index then
			return speaker
		end
	end
	return nil
end

local function onContest()
	local contest = ClientState.contest()
	local ceremonyUntil = contest.ceremonyUntil
	if not contest.frozen or ceremonyUntil <= 0 or ceremonyUntil == _ceremonySeen then
		return
	end
	_ceremonySeen = ceremonyUntil
	local index = beatenGrower(contest)
	local speaker = if index then speakerOfGrower(index) else nil
	if speaker == nil or speaker.beatenSaid then
		return
	end
	local startedAt = ceremonyUntil - Balance.Contest.CeremonySeconds
	local due = startedAt + Talk.BeatenDelaySeconds - ClientState.serverNow()
	task.delay(math.max(due, 0), function()
		if not speaker.beatenSaid then
			requestPriority(speaker, speaker.person.row.beatenLine, true)
		end
	end)
end

-- Badges on screen (Drop 4.1.1 handoff 179 3; Drop 4.1.3 handoff 200 H2, H8) ------------------

-- A BillboardGui's anchor in the world: its Adornee's position plus StudsOffsetWorldSpace along the
-- world's axes and StudsOffset along the camera's (x right, y up, z toward the camera).
local function anchorOf(gui: BillboardGui, base: Vector3, view: CFrame): Vector3
	local offset = gui.StudsOffset
	return base
		+ gui.StudsOffsetWorldSpace
		+ view.RightVector * offset.X
		+ view.UpVector * offset.Y
		- view.LookVector * offset.Z
end

-- A pixel-sized BillboardGui's rect in GUI space round its projected anchor (x, y): SizeOffset moves
-- it by its own size (FolkSay's and FolkBadge's (0, 0.5) put its bottom edge on the anchor).
local function billboardRect(
	gui: BillboardGui,
	x: number,
	y: number
): (number, number, number, number)
	local width, height = gui.Size.X.Offset, gui.Size.Y.Offset
	local centreX = x + gui.SizeOffset.X * width
	local centreY = y - gui.SizeOffset.Y * height
	return centreX - width / 2, centreY - height / 2, centreX + width / 2, centreY + height / 2
end

local function boxOf(element: GuiObject): Box
	local position, size, anchor = element.Position, element.Size, element.AnchorPoint
	return {
		xShare = position.X.Scale - anchor.X * size.X.Scale,
		xPx = position.X.Offset - anchor.X * size.X.Offset,
		yShare = position.Y.Scale - anchor.Y * size.Y.Scale,
		yPx = position.Y.Offset - anchor.Y * size.Y.Offset,
		wShare = size.X.Scale,
		wPx = size.X.Offset,
		hShare = size.Y.Scale,
		hPx = size.Y.Offset,
	}
end

-- A box placed in its parent's rect (x0, y0)-(x1, y1).
local function boxIn(
	box: Box,
	x0: number,
	y0: number,
	x1: number,
	y1: number
): (number, number, number, number)
	local width, height = x1 - x0, y1 - y0
	local left = x0 + box.xShare * width + box.xPx
	local top = y0 + box.yShare * height + box.yPx
	return left, top, left + box.wShare * width + box.wPx, top + box.hShare * height + box.hPx
end

-- A drawn badge's name plate round its projected anchor (x, y): Assets.Ui.FolkBadge.Plate's box in
-- the billboard's rect (0.88 of its width, 40 px tall, its bottom 4 px up), or the whole billboard
-- without the template.
local function plateRect(
	badge: BillboardGui,
	x: number,
	y: number
): (number, number, number, number)
	local x0, y0, x1, y1 = billboardRect(badge, x, y)
	local plate = _plateBox
	if plate == nil then
		return x0, y0, x1, y1
	end
	return boxIn(plate, x0, y0, x1, y1)
end

-- The plate and its sun hat as one rect (H8's Say hello target), or the plate alone without one.
local function plateWithHat(
	badge: BillboardGui,
	x: number,
	y: number,
	hat: boolean
): (number, number, number, number)
	local x0, y0, x1, y1 = plateRect(badge, x, y)
	local hatBox = _hatBox
	if not hat or hatBox == nil then
		return x0, y0, x1, y1
	end
	local hx0, hy0, hx1, hy1 = boxIn(hatBox, x0, y0, x1, y1)
	return math.min(x0, hx0), math.min(y0, hy0), math.max(x1, hx1), math.max(y1, hy1)
end

-- Every other badge drawn now by its owner's rule (a step-aside still counts: personDrawn,
-- FairLife.badgeDrawn), within its MaxDistance and in front of the camera: FairFolk's people but
-- the ones left out, then the host and the keeper. visit gets each with its billboard's rect; at
-- most about 14 projections.
local function eachOtherBadge(
	camera: Camera,
	view: CFrame,
	skipA: Person?,
	skipB: Person?,
	visit: BadgeVisit
)
	local eye = view.Position
	for _, person in FairFolk.people() do
		local badge, head = person.badge, person.head
		if
			badge
			and head
			and person ~= skipA
			and person ~= skipB
			and personDrawn(person)
			and (head.Position - eye).Magnitude <= badge.MaxDistance
		then
			local point = camera:WorldToScreenPoint(anchorOf(badge, head.Position, view))
			if point.Z > 0 then
				local x0, y0, x1, y1 = billboardRect(badge, point.X, point.Y)
				visit(person, nil, badge, x0, y0, x1, y1)
			end
		end
	end
	for _, npc in FairLife.badgedNpcs() do
		local badge, head = npc.badge, npc.head
		if
			badge
			and head
			and FairLife.badgeDrawn(npc)
			and (head.Position - eye).Magnitude <= badge.MaxDistance
		then
			local point = camera:WorldToScreenPoint(anchorOf(badge, head.Position, view))
			if point.Z > 0 then
				local x0, y0, x1, y1 = billboardRect(badge, point.X, point.Y)
				visit(nil, npc, badge, x0, y0, x1, y1)
			end
		end
	end
end

-- H4's rule 4: each other tag drawn now goes on the offer's list (its records reused).
local function collectOther(
	_person: Person?,
	_npc: Npc?,
	_badge: BillboardGui,
	x0: number,
	y0: number,
	x1: number,
	y1: number
)
	_otherCount += 1
	local rect = _others[_otherCount]
	if rect == nil then
		rect = { x0 = 0, y0 = 0, x1 = 0, y1 = 0 }
		_others[_otherCount] = rect
	end
	rect.x0, rect.y0, rect.x1, rect.y1 = x0, y0, x1, y1
end

-- H2: the offer's id; its tag (the plate, its left end the sun hat's while it wears one) while its
-- badge is drawn (badgeShown) and its anchor projects in front of the camera; else the anchor where
-- the tag would stand (an undrawn badge's, or say()'s point over the head without a badge); and the
-- other tags drawn now (H4's rule 4).
local function describeOffer(speaker: Speaker, head: BasePart)
	local person = speaker.person
	local badge = person.badge
	local camera = workspace.CurrentCamera
	_offer.id = person.id
	_offer.tag = nil
	_offer.anchor = nil
	_otherCount = 0
	_offer.otherCount = 0
	if camera == nil then
		_offer.anchor = head.Position
		return
	end
	local view = camera.CFrame
	if badge and badgeShown(person, head) then
		local point = camera:WorldToScreenPoint(anchorOf(badge, head.Position, view))
		if point.Z > 0 then
			local x0, y0, x1, y1 = plateRect(badge, point.X, point.Y)
			local left = x0
			local hatBox = _hatBox
			if speaker.hat and hatBox then
				local hatLeft = boxIn(hatBox, x0, y0, x1, y1)
				left = math.min(x0, hatLeft)
			end
			_tag.x0, _tag.y0, _tag.x1, _tag.y1, _tag.left = x0, y0, x1, y1, left
			_offer.tag = _tag
		end
	end
	if _offer.tag == nil then
		_offer.anchor = if badge
			then anchorOf(badge, head.Position, view)
			else head.Position + view.UpVector * FairLife.badgeOffset(person.model, head).Y
	end
	eachOtherBadge(camera, view, person, nil, collectOther)
	_offer.otherCount = _otherCount
end

-- Tap to chat (S2) -------------------------------------------------------------------------------

-- The player asked this person to talk: its own request skips LineGapSeconds and
-- SpeakerGapSeconds, but keeps one line at a time, Talk.TapCooldownSeconds, no repeats and the
-- quiet start. A standing person turns to the player while it answers and, with no line to give
-- then, waves; a walker keeps walking and answers with its head (FairFolk.turnToward), and
-- FairFolk.play plays no Wave on it (decision 31). True once the request passed the cooldown (Drop
-- 4.1.3, H6: the world tap's UiTap); a line it starts holds Say hello away until it closes.
local function talkTo(speaker: Speaker): boolean
	local now = os.clock()
	if now - _lastTapAt < Talk.TapCooldownSeconds then
		return false
	end
	_lastTapAt = now
	local person = speaker.person
	local key = if _current == nil and not quietStart() then nextKey(speaker) else nil
	local text = if key then ClientState.line(key) else nil
	local root = ClientState.root()
	if root then
		local hold = if text then holdSeconds(text) else Folk.GlanceSeconds
		FairFolk.turnToward(person, root.Position, hold)
	end
	if key and say(speaker, key, now, false) then
		speaker.used[key] = true
		speaker.noticedAt = -math.huge
		_currentRequested = true
		return true
	end
	FairFolk.play(person, EMOTE_WAVE)
	return true
end

-- ActionBubble's Talk offer: the nearest shown person with words (and a TalkPrompt) within
-- Ui.PromptDistanceStuds of the character that can answer now (FairFolk.canAnswer: a walker only
-- while its head can turn to the player, decision 31), at its head; nil when none is. Drop 4.1.3
-- (H6): nil for everyone during the player's own cooldown (talkTo's gate, so no dead Say hello) and
-- while the card answers a request, whichever ends later; and the offer describes its tag (H2).
-- Review 202 #2: nil too while that nearest person is speaking, so Say hello never stands on its
-- line (a badgeless speaker's card is where HelloFloat would be; a Top dock covers a badged one's);
-- a Say hello that showed for it comes back in silence once the line closes. Drop 4.1.4 (#110):
-- "speaking" and "answers a request" last until the card's leave has ended.
local function offer(): Offer?
	if _currentRequested or os.clock() - _lastTapAt < Talk.TapCooldownSeconds then
		_offerSpeaker = nil
		return nil
	end
	local root = ClientState.root()
	local best: Speaker? = nil
	local bestDistance = Balance.Ui.PromptDistanceStuds
	if root then
		local here = root.Position
		for person, speaker in _speakers do
			local shown = not person.parked and person.alpha <= 0 and not person.switching
			if speaker.prompt and person.head and shown then
				local distance = (person.root.Position - here).Magnitude
				if distance <= bestDistance and FairFolk.canAnswer(person, here) then
					best, bestDistance = speaker, distance
				end
			end
		end
	end
	if best ~= nil and (best == _current or cardShowsFor(best.person)) then
		if best == _offerSpeaker and ActionBubble.focusedOffer() == _offer then
			ActionBubble.noteAnswered(best.prompt) -- it left for the line: back in silence
		end
		best = nil
	end
	_offerSpeaker = best
	local head = if best then best.person.head else nil
	if best == nil or head == nil then
		return nil
	end
	_offer.distance = bestDistance
	_offer.point = head.Position
	_offer.prompt = best.prompt
	describeOffer(best, head)
	return _offer
end

local function activate(_taken: Offer, _button: string)
	local speaker = _offerSpeaker
	if speaker then
		talkTo(speaker)
	end
end

-- The rigs a world tap may hit for FolkTalk, rebuilt for each tap: only the speakers a tap would
-- talk to (not parked, not faded out, within Ui.PromptDistanceStuds of the character, able to
-- answer now: FairFolk.canAnswer). Anyone else (farther away, or a walker walking away) is not on
-- the ray's list, so a tap through them still reaches the pumpkin, the plot, the sign or the stall
-- behind, as before S2.
local function tapTargets(): { Instance }
	table.clear(_tapNear)
	local root = ClientState.root()
	if root == nil then
		return _tapNear
	end
	local here = root.Position
	for person in _speakers do
		if
			not person.parked
			and person.alpha < 1
			and (person.root.Position - here).Magnitude <= Balance.Ui.PromptDistanceStuds
			and FairFolk.canAnswer(person, here)
		then
			table.insert(_tapNear, person.model)
		end
	end
	return _tapNear
end

-- A tap on a speaker's rig (only a near one is on the ray's list) is the player's request. Any
-- hit on a speaker stays this provider's tap (never the stall's), even one that left reach since.
-- Drop 4.1.3 (H6): a request that is taken answers with UiTap, the tap's one sound, and Say hello
-- comes back for the person in silence (ActionBubble.noteAnswered), as after its own press.
local function tapped(part: BasePart): boolean
	local root = ClientState.root()
	for person, speaker in _speakers do
		if part:IsDescendantOf(person.model) then
			local near = root ~= nil
				and (person.root.Position - root.Position).Magnitude
					<= Balance.Ui.PromptDistanceStuds
			if near and not person.parked and talkTo(speaker) then
				Sfx.play(SOUND_TAP)
				ActionBubble.noteAnswered(speaker.prompt)
			end
			return true
		end
	end
	return false
end

-- The top row's yield (Drop 4.1.1, handoff 179 3) ------------------------------------------------

-- The card's footprint: centred on x, its bottom offset px from the billboard's bottom edge (say()'s
-- Y offset), down to its tail's tip, or to the name plate's bottom while the speaker's badge is
-- drawn (the hidden tail and name of frames 06 and 11).
local function cardRect(
	x: number,
	edge: number,
	size: Vector2,
	offset: number,
	badged: boolean
): (number, number, number, number)
	local bottom = edge + offset
	local low = bottom + TAIL_TIP_PX
	if badged then
		low = math.max(low, edge - PLATE_BOTTOM_PX)
	end
	return x - size.X / 2, bottom - size.Y, x + size.X / 2, low
end

-- The card's drawn size without its pop (PopScale), or the Label's max before it is drawn.
local function cardSize(): Vector2
	local frame, pop = _cardFrame, _pop
	local scale = if pop then math.max(pop.Scale, MIN_SCALE) else 1
	local size = if frame then frame.AbsoluteSize / scale else Vector2.zero
	return if size.X >= 1 and size.Y >= 1 then size else _cardMax
end

-- The card while the engine draws it: from say() to the end of its leave (Enabled), with the camera
-- within its MaxDistance of the head; its footprint, or nil first (Drop 4.1.3: also H8's line).
-- Drop 4.1.4 (#110): largest sizes it at least to the Label's max (_cardMax), for a line's first
-- frames, whose drawn size may still be the last line's.
local function cardBox(
	camera: Camera,
	view: CFrame,
	largest: boolean
): (number?, number, number, number)
	local card, person = _card, _cardPerson
	local head = if person then person.head else nil
	if card == nil or person == nil or head == nil or not card.Enabled then
		return nil, 0, 0, 0
	end
	if (head.Position - view.Position).Magnitude > card.MaxDistance then
		return nil, 0, 0, 0
	end
	local point = camera:WorldToScreenPoint(anchorOf(card, head.Position, view))
	local size = cardSize()
	if largest then
		size = Vector2.new(math.max(size.X, _cardMax.X), math.max(size.Y, _cardMax.Y))
	end
	if point.Z <= 0 or size.X < 1 or size.Y < 1 then
		return nil, 0, 0, 0
	end
	local x0, _, x1, edge = billboardRect(card, point.X, point.Y)
	local badged = badgeShown(person, head)
	return cardRect((x0 + x1) / 2, edge, size, _cardOffset, badged)
end

local function cardFootprint(camera: Camera, view: CFrame, out: ClientState.FootprintSink)
	local person = _cardPerson
	local x0, y0, x1, y1 = cardBox(camera, view, false)
	if x0 and person then
		out(KIND_CARD, person.id, x0, y0, x1, y1)
	end
end

-- The talk target's badge (3.3): the person "Say hello" is offered for, only while that offer has
-- the bubble's focus (ActionBubble asks the providers only when no slot, bed or stall has it, so
-- _offerSpeaker alone can be stale): the drawn billboard's whole rect joined with Say hello's own
-- (Drop 4.1.3, H7: ActionBubble.helloRect), or Say hello's alone with no badge drawn.
local function badgeFootprint(camera: Camera, view: CFrame, out: ClientState.FootprintSink)
	local speaker = _offerSpeaker
	if speaker == nil or ActionBubble.focusedOffer() ~= _offer then
		return
	end
	local person = speaker.person
	local badge, head = person.badge, person.head
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	if badge and head and badgeShown(person, head) then
		local point = camera:WorldToScreenPoint(anchorOf(badge, head.Position, view))
		if point.Z > 0 then
			x0, y0, x1, y1 = billboardRect(badge, point.X, point.Y)
		end
	end
	local hello = ActionBubble.helloRect()
	if hello then
		x0, y0 = math.min(x0, hello.x0), math.min(y0, hello.y0)
		x1, y1 = math.max(x1, hello.x1), math.max(y1, hello.y1)
	end
	if x0 <= x1 then
		out(KIND_BADGE, person.id, x0, y0, x1, y1)
	end
end

-- Making room (Drop 4.1.3, handoff 200 H8, buglist #94) -------------------------------------------

local function protect(x0: number, y0: number, x1: number, y1: number)
	_protectedCount += 1
	local rect = _protected[_protectedCount]
	if rect == nil then
		rect = { x0 = 0, y0 = 0, x1 = 0, y1 = 0 }
		_protected[_protectedCount] = rect
	end
	rect.x0, rect.y0, rect.x1, rect.y1 = x0, y0, x1, y1
end

-- (a) Say hello's target while the Talk offer has the focus: its plate with the sun hat (while its
-- badge is drawn) joined with Say hello's own rect. Returns the person, whose badge never steps
-- aside.
local function protectTarget(camera: Camera, view: CFrame): Person?
	local speaker = _offerSpeaker
	if speaker == nil or ActionBubble.focusedOffer() ~= _offer then
		return nil
	end
	local person = speaker.person
	local badge, head = person.badge, person.head
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	if badge and head and badgeShown(person, head) then
		local point = camera:WorldToScreenPoint(anchorOf(badge, head.Position, view))
		if point.Z > 0 then
			x0, y0, x1, y1 = plateWithHat(badge, point.X, point.Y, speaker.hat)
		end
	end
	local hello = ActionBubble.helloRect()
	if hello then
		x0, y0 = math.min(x0, hello.x0), math.min(y0, hello.y0)
		x1, y1 = math.max(x1, hello.x1), math.max(y1, hello.y1)
	end
	if x0 <= x1 then
		protect(x0, y0, x1, y1)
	end
	return person
end

-- (b) The line while the card shows: its footprint joined with its speaker's drawn badge. Returns
-- the speaker, whose badge never steps aside.
local function protectLine(camera: Camera, view: CFrame): Person?
	local card, person = _card, _cardPerson
	if card == nil or person == nil or not card.Enabled then
		return nil
	end
	local x0, y0, x1, y1 = cardBox(camera, view, false)
	local badge, head = person.badge, person.head
	if x0 and badge and head and badgeShown(person, head) then
		local point = camera:WorldToScreenPoint(anchorOf(badge, head.Position, view))
		if point.Z > 0 then
			local bx0, by0, bx1, by1 = billboardRect(badge, point.X, point.Y)
			x0, y0 = math.min(x0, bx0), math.min(y0, by0)
			x1, y1 = math.max(x1, bx1), math.max(y1, by1)
		end
	end
	if x0 then
		protect(x0, y0, x1, y1)
	end
	return person
end

-- Drop 4.1.4 (#110): while the card is drawn, a Say hello still leaving that meets its footprint
-- at its largest hides at once (ActionBubble, whose step ran just before this one).
local function yieldHello(camera: Camera, view: CFrame)
	local x0, y0, x1, y1 = cardBox(camera, view, true)
	if x0 then
		local reach = _cardReach
		reach.x0, reach.y0, reach.x1, reach.y1 = x0, y0, x1, y1
		ActionBubble.clearHelloFrom(reach)
	end
end

-- Whether a rect meets a protected one grown by RowYield.MarginPx on every side (Hud's rule:
-- touching is not meeting).
local function meetsProtected(x0: number, y0: number, x1: number, y1: number): boolean
	local margin = Balance.RowYield.MarginPx
	for index = 1, _protectedCount do
		local rect = _protected[index]
		if
			x0 < rect.x1 + margin
			and x1 > rect.x0 - margin
			and y0 < rect.y1 + margin
			and y1 > rect.y0 - margin
		then
			return true
		end
	end
	return false
end

-- A badge that meets a protected rect stands aside (Enabled false, TagAside on it) until
-- RowYield.HoldSeconds after the last frame it meets one.
local function standAside(
	person: Person?,
	npc: Npc?,
	badge: BillboardGui,
	x0: number,
	y0: number,
	x1: number,
	y1: number
)
	if not meetsProtected(x0, y0, x1, y1) then
		return
	end
	local untilAt = _passNow + Balance.RowYield.HoldSeconds
	if person then
		person.tagAsideUntil = untilAt
		_asidePeople[person] = true
		if badge.Enabled then
			badge.Enabled = false
		end
	elseif npc then
		FairLife.setTagAside(npc, untilAt)
		_asideNpcs[npc] = true
	end
	ClientState.setHook(badge, Attr.TagAside, true)
end

-- Back by the owner's rule at once (FairFolk's setAlpha: shown while the person shows).
local function restorePerson(person: Person)
	_asidePeople[person] = nil
	person.tagAsideUntil = 0
	local badge = person.badge
	if badge then
		local shown = person.alpha < 1
		if badge.Enabled ~= shown then
			badge.Enabled = shown
		end
		ClientState.setHook(badge, Attr.TagAside, nil)
	end
end

local function restoreNpc(npc: Npc)
	_asideNpcs[npc] = nil
	FairLife.setTagAside(npc, 0)
	local badge = npc.badge
	if badge then
		ClientState.setHook(badge, Attr.TagAside, nil)
	end
end

-- Public ---------------------------------------------------------------------------------------

-- Drop 4.1.1 (handoff 179 3.1, 3.3): the card's and the talk target's badge's footprints in GUI
-- space, for the HUD row's yield (Hud.addYieldSource); at most two a frame, none while neither shows.
function FolkTalk.footprints(out: ClientState.FootprintSink)
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	local view = camera.CFrame
	cardFootprint(camera, view, out)
	badgeFootprint(camera, view, out)
end

-- Drop 4.1.3 (H8, buglist #94): every frame after FairFolk (the people have moved) and before Hud,
-- the other badges make room for Say hello and for a line; nothing while neither shows and no badge
-- stands aside. The target's and the speaker's own badges come back at once. Drop 4.1.4 (#110):
-- while a line's card is drawn, Say hello still leaving where it stands hides at once.
function FolkTalk.onRender()
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	local view = camera.CFrame
	_protectedCount = 0
	local target = protectTarget(camera, view)
	local speaker = protectLine(camera, view)
	if speaker then
		yieldHello(camera, view)
	end
	if
		target == nil
		and speaker == nil
		and next(_asidePeople) == nil
		and next(_asideNpcs) == nil
	then
		return
	end
	local now = os.clock()
	_passNow = now
	if target and _asidePeople[target] then
		restorePerson(target)
	end
	if speaker and _asidePeople[speaker] then
		restorePerson(speaker)
	end
	if _protectedCount > 0 then
		eachOtherBadge(camera, view, target, speaker, standAside)
	end
	for person in _asidePeople do
		if now >= person.tagAsideUntil then
			restorePerson(person)
		end
	end
	for npc in _asideNpcs do
		if now >= npc.tagAsideUntil then
			restoreNpc(npc)
		end
	end
end

-- Once per server second: the priority line's wait, the card's speaker still in view, the next
-- line of the freshest notice the budget allows.
function FolkTalk.onSecond()
	local now = os.clock()
	local current = _current
	if current and not visible(current.person, true, reachOf(_currentPriority)) then
		close(_token) -- its speaker walked out of the card's reach or parked
	end
	tryPriority(now)
	local scale = gapScale(now)
	local freshest: Speaker? = nil
	for _, speaker in _speakers do
		local fresh = now - speaker.noticedAt <= Folk.GlanceRepeatSeconds
		if fresh and (freshest == nil or speaker.noticedAt > freshest.noticedAt) then
			freshest = speaker
		end
	end
	if freshest == nil or not canTalk(freshest, now, scale) then
		return
	end
	local key = nextKey(freshest)
	if key and say(freshest, key, now, false) then
		freshest.used[key] = true
		freshest.noticedAt = -math.huge
	end
end

-- The card from Assets.Ui.FolkSay (one, pooled, under the People folder), a speaker per person
-- with lines, FairFolk's reactions and the ceremony's podium.
function FolkTalk.init(folder: Folder)
	_folder = folder
	local ui =
		ClientState.need(ClientState.need(ReplicatedStorage, ASSETS, "Folder"), ASSETS_UI, "Folder")
	local card: BillboardGui = ClientState.need(ui, CARD_TEMPLATE, "BillboardGui"):Clone()
	local frame: GuiObject = ClientState.need(card, CARD, "GuiObject")
	_label = ClientState.need(frame, LABEL, "TextLabel")
	_pop = ClientState.find(card, POP_SCALE, "UIScale")
	_cardFrame = frame
	local limit: UISizeConstraint? = ClientState.find(_label, LABEL_LIMIT, "UISizeConstraint")
	if limit then
		_cardMax = limit.MaxSize
	end
	for _, name in { CARD, TAIL, TAIL_COVER } do
		local piece: GuiObject? = ClientState.find(card, name, "GuiObject")
		if piece then
			table.insert(_pieces, piece)
		end
	end
	_badgeOffset = frame.Position.Y.Offset
	card.Enabled = false
	card.MaxDistance = Talk.SayStuds
	card.Parent = folder
	_card = card
	-- Drop 4.1.3 (H2): the FolkBadge plate's box and its sun hat's, read once
	local badgeTemplate = ClientState.find(ui, BADGE_TEMPLATE, "BillboardGui")
	local plate: GuiObject? = ClientState.find(badgeTemplate, BADGE_PLATE, "GuiObject")
	local hat: GuiObject? = ClientState.find(plate, BADGE_HAT, "GuiObject")
	_plateBox = if plate then boxOf(plate) else nil
	_hatBox = if hat then boxOf(hat) else nil
	for _, person in FairFolk.people() do
		local row = person.row
		if #row.lines > 0 or row.bestLine or row.beatenLine then
			local badgePlate = ClientState.find(person.badge, BADGE_PLATE, "GuiObject")
			local sunHat: GuiObject? = ClientState.find(badgePlate, BADGE_HAT, "GuiObject")
			_speakers[person] = {
				person = person,
				used = {},
				lastLineAt = -math.huge,
				lastReactAt = -math.huge,
				beatenSaid = false,
				noticedAt = -math.huge,
				prompt = nil,
				hat = sunHat ~= nil and sunHat.Visible,
			}
		end
	end
	-- S2: each speaker's TalkPrompt (Style Custom: the bubble is its face; ActionBubble turns it on
	-- only while its offer has the focus), and the Talk provider (its tap targets: the near rigs)
	for person, speaker in _speakers do
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = TALK_PROMPT
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.ActionText = ClientState.copy(COPY_TALK)
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = Balance.Ui.PromptDistanceStuds
		prompt.RequiresLineOfSight = false
		prompt.Enabled = false
		prompt.Parent = person.root
		speaker.prompt = prompt
	end
	ActionBubble.addProvider({
		offer = offer,
		activate = activate,
		tapTargets = tapTargets,
		tapped = tapped,
	})
	FairFolk.onReaction(onReaction)
	ClientState.on(ClientState.Section.Contest, onContest)
end

return FolkTalk
