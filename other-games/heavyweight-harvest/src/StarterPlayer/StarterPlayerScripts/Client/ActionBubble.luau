--!strict
-- ActionBubble: the action bubble (architecture-v2 C1, Aiden's pick 2A). It focuses the nearest
-- own slot with an action within Ui.PromptDistanceStuds (or a tapped one, walking the avatar
-- there), else the stall within Stall.OpenStuds of its CustomerMark; shows only the C1 mode's
-- buttons; sits beside the target every frame, its top below the HUD row (the purse, the chip and the
-- round marker, and the marker's caption while it shows; architecture-v2-drop2 #15, decision 31)
-- and clear of the thumbstick and jump zones; and enables only the focused slot's prompts (Style
-- Custom: the bubble is their face; E, R, F still trigger).
-- The Water button shows what one watering adds now (WaterGainLbs, #19) while the can is ready.
-- Each action mirrors the server's rule, fires by exact path and never assumes success. It also
-- turns taps and clicks in the world into focus.
-- Drop 4 (architecture-v2-drop4 A2, A5; handoff 1.3, 2): mode "Prize" at the own Prize Pumpkin bed
-- within Ui.PromptDistanceStuds of its TendAnchor (Client.Season's focus): the TendButton shows
-- Season's words (Plant, Tend with "+N lbs", Tended today with "Next tend in 2h 40m" dimmed) and
-- the FaceButton in Halloween week; a tap or E on the own TendPrompt tends when Season says the
-- server would take it (else the button wiggles), and a tap or F opens the lantern-face picker. The
-- bubble stays under each HUD row piece it would overlap (the purse, the chip, the marker, the
-- marker's caption and the event chip), checked one by one, not as one row-wide box.
-- Decision 27 (blind play 127 #1): the stall's ShopPrompt (Style Custom, no face of its own) is on
-- only in mode Stall, and mode Stall also needs the character inside that prompt's reach, so E
-- opens the stall exactly where the bubble shows it.
-- Drop 4.1 S2 (architecture-v2-drop4-1 Script Modifications, Drop 5's specification): addProvider
-- takes another module's offers ({ distance, point, mode, view, prompt }). The own slots, the Prize
-- bed and the stall keep their ranks; a provider's nearest offer takes the focus only when none of
-- them has it (providers rank after the stall). The offer's mode shows its MODE_BUTTONS (Talk: none
-- since Drop 4.1.3), its prompt is the one on, and its button, that prompt or a tap on one of the
-- provider's tap targets activates it. A provider that errors is dropped for the session. Buglist
-- #63: the Prize bubble, and a provider's, hides while a panel is open (FairEvents' rule).
-- Drop 4.1.1 (buglist #89, experience handoff 179 3.3): focusedOffer() is the provider offer that
-- has the focus, so FolkTalk can name the talk target's badge to the HUD row's yield.
-- Drop 4.1.3 "The fair's people" (experience handoff 200 H1, H3-H7; buglist #95): a Talk offer
-- shows no bubble. Say hello stands on the person's name tag instead: ActionGui.TagHello docks at
-- the free end of the drawn plate (offer.tag: right, left, then top), clear of the HUD row, the
-- touch zones and the other tags drawn now, and ActionGui.HelloFloat ("Say hello") stands where the
-- tag would be (offer.anchor), pinned to the nearest edge when that is off screen (the C1 rule).
-- Each pops in (UiTap on a new person's first show; silent when it comes back for the person just
-- answered, or when it changes side or holder), leaves on the press or when the focus moves, and
-- takes the offer when pressed; E on the offer's prompt plays UiTap. helloRect() is the shown one's
-- rect for the HUD row's yield and #94's step-aside. Hooks on ActionGui.Bubble: HelloDock ("Right",
-- "Left", "Top", "Float", "Edge" or "") and HelloFor (the offer's id or "").
-- Drop 4.1.4 (buglist #110): clearHelloFrom(rect) hides at once a Say hello still leaving where a
-- line's card is drawn this frame (FolkTalk, right after this module's step), so the two are never
-- drawn over each other.
-- Drop 5 (architecture-v2-drop5 A3; rebase 185 A3 and ActionBubble; experience handoff 228b section
-- 1; report 231a): modes Game (FairPlay's GameButton) and Prop (PropLife's PropButton). Offers rank
-- by mode first (Balance.Bubble.OfferRank: Game 1, Prop 3, Talk 4; a mode with no row ranks last),
-- then the nearer. A provider's view may carry status (the GameButton's StatusLabel), picture (its
-- Portrait, a Config.Portraits key), glow (its Glow), glyph (the PropButton shows only that
-- Glyphs child: Pat, Splash or Sit; none shows an empty disc) and gameId (the bubble's GameId
-- hook). activate gets the pressed button's name (a prompt's E passes the mode's first button).
-- An offer's clearStuds keeps the bubble's near edge past the target's projected half-width
-- (buglist #95: a cow, a bench). Drop 5 built only these two buttons.
-- Drop 5.1 (buglist #75, reports 171 #2 and 238 #1; report 239 4.9): ProximityPromptService takes
-- a prompt's key only while it shows the prompt, and it shows one only while its point is on
-- screen, so E did nothing while the bubble, pinned to an edge, still offered "[E]". Now each
-- focused prompt (the offer's, the own bed's, the stall's, the focused slot's three) that is on
-- and not shown by the engine has its keys (KeyboardKeyCode and GamepadKeyCode: E and ButtonX for
-- an offer) bound here through ContextActionService, and a press does what that prompt's trigger
-- does; when the engine shows the prompt (PromptShown) its keys are unbound at once, so the
-- engine takes them and the two never both answer one press. The server checks every action as
-- before. #115: a bubble that leaves (its focus gone, or a Talk offer's Say hello taking over)
-- keeps its buttons until it is hidden, never an empty bubble. #72: mode Prize also holds within
-- range of the own bed's soil footprint (Season.focusDistance), and a tend or E that is out of
-- Season_Tend's reach walks the character to the bed's TendAnchor (Season.walkToBed). #33: the key
-- caps start from KeyboardEnabled, before the first input.
-- Drop 5.1 wave 3 (report 239 section 4.3; experience handoff 243b section 1): modes Kite
-- (KiteHill's offer through FairPlay: the GameButton first, so E starts the flight, then the
-- LookButton) and Cheer (Client.Regatta's offer, S4: the CheerButton), ranked by Bubble.OfferRank
-- (Kite 1, Cheer 2). The LookButton shows only while the offer's view carries a lookPicture
-- (KiteHill sets one when two or more looks are owned): its Portrait shows that picture and its
-- Label keeps its own word, and a tap, or F while it shows (a UserInputService key that nothing
-- processed, as the FaceButton's), takes the offer with the button's name. A Cheer offer without a
-- prompt has no E. A button named in two modes is connected once. A LABEL_COPY row whose Copy key
-- is missing keeps the button's built words. refresh() asks for a render on the next frame (a
-- provider's view changed).

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local PatchView = require(script.Parent.PatchView)
local Satchel = require(script.Parent.Satchel)
local Season = require(script.Parent.Season)
local Sfx = require(script.Parent.Sfx)
local Stall = require(script.Parent.Stall)
local Trail = require(script.Parent.Trail)

-- Drop 4.1.3 (handoff 200 H2): a rect in WorldToScreenPoint px (x0, y0 the top-left corner, as in
-- FolkTalk's footprints), and a drawn name tag: its plate and its left end (a grower's sun hat).
export type Rect = { x0: number, y0: number, x1: number, y1: number }
export type Tag = { x0: number, y0: number, x1: number, y1: number, left: number }

-- A provider's offer (S2): how far it is from the character, where the bubble points, its mode (a
-- MODE_BUTTONS key), the words its buttons show (view.label, else their Copy) and the prompt that
-- is on while the offer has the focus. Drop 4.1.3 (H2), optional: whom it is for (id), its drawn
-- tag or, with none, the anchor where the tag would stand, and the other tags drawn now (the first
-- otherCount of others), which Say hello docks clear of.
-- Drop 5 (handoff 228b 1): what a provider's buttons show.
export type OfferView = {
	label: string?,
	status: string?,
	picture: string?,
	gameId: string?,
	glow: boolean?,
	glyph: string?,
	lookPicture: string?, -- Drop 5.1: mode Kite's LookButton Portrait (a Config.Portraits key)
}

export type Offer = {
	distance: number,
	point: Vector3,
	mode: string,
	view: OfferView?,
	clearStuds: number?, -- Drop 5 (#95): the target's half-width the bubble stays past
	prompt: ProximityPrompt?,
	id: string?,
	tag: Tag?,
	anchor: Vector3?,
	others: { Rect }?,
	otherCount: number?,
}

-- A module that offers the bubble something to do (Drop 5's addProvider): offer() every frame,
-- activate(offer) when the player takes it, and optionally the models a world tap may hit and what
-- a tap on one of their parts does (true when the provider took the tap).
export type Provider = {
	offer: () -> Offer?,
	activate: (offer: Offer, button: string) -> (), -- Drop 5: the pressed button's name
	tapTargets: (() -> { Instance })?,
	tapped: ((part: BasePart) -> boolean)?,
}

local Remotes = ClientState.Remotes
local Attr = Content.Attributes
local Tuning = Balance.Bubble

local MODE = table.freeze({
	Empty = "EmptyPlot",
	Pumpkin = "Pumpkin",
	NextPlot = "NextPlot",
	PassPlot = "PassPlot",
	Stall = "Stall",
	Prize = "Prize", -- Drop 4: the own Prize Pumpkin bed
	Talk = "Talk", -- Drop 4.1 S2: FolkTalk's offer, a person to talk to
	Game = "Game", -- Drop 5: FairPlay's offer, a fair game to start
	Prop = "Prop", -- Drop 5: PropLife's offer, a prop that answers back
	Kite = "Kite", -- Drop 5.1: FairPlay's offer for Kite Hill, with the LookButton
	Cheer = "Cheer", -- Drop 5.1 (S4): Client.Regatta's offer, a cheer for the race
})
local PRIZE_FOCUS = -2 -- the focus value of mode Prize (-1 none, 0 the stall, else an own slot)
local PROVIDER_FOCUS = -3 -- the focus value of a provider's offer (S2)
-- A provider mode's buttons, shown alone. Talk has none since Drop 4.1.3 (handoff 200 H1: Say hello
-- stands on the name tag) but keeps its key, since bestOffer takes only a mode listed here.
local MODE_BUTTONS: { [string]: { string } } = {
	[MODE.Talk] = {},
	[MODE.Game] = { "GameButton" }, -- Drop 5 (handoff 228b 1)
	[MODE.Prop] = { "PropButton" },
	-- Drop 5.1 (handoff 243b 1): the GameButton first, so E (the mode's first button) starts
	[MODE.Kite] = { "GameButton", "LookButton" },
	[MODE.Cheer] = { "CheerButton" },
}
-- Growing before buying: an own plot to plant or tend ranks before a plot or the pass to buy.
local RANK: { [string]: number } =
	{ [MODE.Empty] = 1, [MODE.Pumpkin] = 1, [MODE.NextPlot] = 2, [MODE.PassPlot] = 2 }
-- handoff: button widths at design size and the bubble's aspect formula
local WIDTH: { [string]: number } = {
	PlantButton = 66,
	WaterButton = 58,
	BoostButton = 58,
	WeighButton = 66,
	NewPlotButton = 66,
	TreatButton = 66,
	StallButton = 58,
	FindSeedsButton = 66,
	TendButton = 208, -- Drop 4 handoff 2
	FaceButton = 84,
	GameButton = 228, -- Drop 5 handoff 228b 1
	PropButton = 58,
	LookButton = 84, -- Drop 5.1 handoff 243b 1
	CheerButton = 58,
}
-- TendButton is not here: the Prize mode writes its Label per state (Season.focusView).
local LABEL_COPY: { [string]: string } = {
	PlantButton = "ButtonPlant",
	WaterButton = "ButtonWater",
	BoostButton = "ButtonBoost",
	WeighButton = "ButtonWeigh",
	NewPlotButton = "ButtonNewPlot",
	TreatButton = "ButtonTreat",
	StallButton = "ButtonStall",
	FindSeedsButton = "ButtonFindSeeds",
	FaceButton = "ButtonFace",
	GameButton = "ButtonPlay", -- Drop 5: fallback words only; FairPlay words every offer
	PropButton = "ButtonPat", -- Drop 5: fallback words only; PropLife words every offer
	LookButton = "ButtonLook", -- Drop 5.1: its own word, never the offer's
	CheerButton = "ButtonCheer", -- Drop 5.1 (S4): Client.Regatta's cheer
}
local TEND_BUTTON = "TendButton"
local TEND_LABEL_CENTRE_Y = 0.29 -- handoff 2: a Label alone (no status words) sits centred
local FACE_KEY = Enum.KeyCode.F -- handoff 2: F opens the face picker while the FaceButton shows
local LOOK_BUTTON = "LookButton" -- Drop 5.1: mode Kite's second button; F presses it too
local PRIZE_ITEM = "Prize" -- the TendButton's picture (Config.Portraits.Items.Prize)
local BUTTON_GAP_PX, BUBBLE_PAD_PX, DESIGN_HEIGHT_PX = 6, 20, 96
local DESIGN_VIEW_HEIGHT = 390 -- the jump zone is JumpZonePxAt390 at a 390 px tall view
local SIDE_GAP_PX = 14 -- between the target and the bubble
local OPEN_FROM_SCALE, CLOSE_TO_SCALE = 0.7, 0.85 -- handoff
local DIM_ICON, DIM_PRICE, DIM_DISC = 0.45, 0.35, 0.3 -- handoff: NewPlot when unaffordable
local GLOW_FROM, GLOW_TO = 0.4, 0.7 -- handoff: the glow's float
local WIGGLE_DEGREES = 6 -- handoff: a refused NewPlot tap wiggles +-6
local TAP_STUDS = 400
local STALL_LIFT_STUDS = 3 -- the bubble's anchor above the CustomerMark
local WALK_KEEP_DOT = 0.5 -- a tap-walk ends when the avatar heads more than 60 degrees off it
local FOCUS_TIE_STUDS = 1 -- slots this close in distance tie: the rank decides, then the lower slot
local HUD_ROW = { "Purse", "GoalChip", "RoundMarker" } -- HudGui's top row, which the bubble stays under
local CAPTION_PATH = { "RoundMarker", "Caption", "Face" } -- the marker's caption (decision 31)
local TAIL = {
	right = UDim2.fromScale(1, 0.5),
	left = UDim2.fromScale(0, 0.5),
	bottom = UDim2.fromScale(0.5, 1),
	top = UDim2.fromScale(0.5, 0),
}
-- Drop 4.1.3 (handoff 200 H1, H4, H5): Say hello on the name tag
local HELLO_TAG, HELLO_FLOAT, HELLO_BUTTON = "TagHello", "HelloFloat", "Button"
local KIND_TAG, KIND_FLOAT = "Tag", "Float" -- which of ActionGui's two holders shows
-- The HelloDock hook's words; Right, Left and Top are TagHello's sides too.
local DOCK = table.freeze({
	Right = "Right",
	Left = "Left",
	Top = "Top",
	Float = "Float",
	Edge = "Edge",
	None = "",
})
local SIDES = { DOCK.Right, DOCK.Left, DOCK.Top } -- H4's candidates, in order
local FLOAT_ANCHOR = Vector2.new(0.5, 1) -- HelloFloat's bottom centre on the tag's anchor ...
local PINNED_ANCHOR = Vector2.new(0.5, 0.5) -- ... and its centre while pinned to an edge (C1)
local COPY_TALK = "ButtonTalk" -- "Say hello": HelloFloat's words without a view
local SOUND_TAP = "UiTap"
local MIN_POP_SCALE = 0.01 -- a pop's floor, so a holder's unscaled size can still be read
local FOCUS_PROMPTS = 3 -- Drop 5.1 (#75): the most prompts one focus has on (a slot's three) ...
local PROMPT_ACTION = "ActionBubble_PromptKey%d" -- ... each with its ContextActionService action

local localPlayer = Players.LocalPlayer

local ActionBubble = {}

local _gui: ScreenGui = nil :: any
local _bubble: Frame = nil :: any
local _tail: GuiObject? = nil
local _aspect: UIAspectRatioConstraint? = nil
local _popScale: UIScale? = nil
local _buttons: { [string]: GuiButton } = {}
local _glows: { [GuiObject]: Tween } = {}
local _discRest: { [string]: number } = {}
local _focusSlot = -1 -- -1 none, 0 the stall, else an own slot
local _mode = ""
local _dirty = true
local _shown = false
local _closing = 0
local _tapped: number? = nil
local _walkUntil = 0
local _keyboard = false
local _hudRow: { GuiObject } = {}
local _marker: GuiObject? = nil -- HudGui.RoundMarker, for its caption
local _caption: GuiObject? = nil -- HudGui.RoundMarker.Caption (the round's words, Drop 4)
local _captionFace: GuiObject? = nil
local _eventChip: GuiObject? = nil -- HudGui.EventChip (Drop 4)
local _shopPrompt: ProximityPrompt? = nil -- Hub.SeedStall.Counter.ShopPrompt (decision 27)
local _tendLabelHome = UDim2.new() -- the TendButton Label's shipped place and alignment
local _tendLabelAlign = Enum.TextYAlignment.Bottom
local _providers: { Provider } = {} -- S2: addProvider's modules
local _offer: Offer? = nil -- the provider offer that has the focus (PROVIDER_FOCUS)
local _offerProvider: Provider? = nil
local _offerPrompt: ProximityPrompt? = nil -- the offer prompt that is on
local _hello: GuiObject = nil :: any -- Drop 4.1.3 (H1): ActionGui.TagHello ...
local _helloPop: UIScale? = nil
local _helloButton: GuiButton = nil :: any
local _float: GuiObject = nil :: any -- ... and ActionGui.HelloFloat
local _floatPop: UIScale? = nil
local _floatButton: GuiButton = nil :: any
local _floatLabel: TextLabel? = nil
local _floatTail: GuiObject? = nil
local _helloHints: { GuiObject } = {} -- their two KeyHints
local _helloKind = "" -- KIND_TAG or KIND_FLOAT while one shows, else ""
local _helloSide = "" -- TagHello's side (H4), kept while it stays free
local _helloFor = "" -- whose offer shows (offer.id)
local _helloToken = 0 -- each show or leave; a later one drops an earlier leave's hide
local _answeredPrompt: ProximityPrompt? = nil -- H6: the offer just taken comes back in silence
local _helloRect: Rect = { x0 = 0, y0 = 0, x1 = 0, y1 = 0 } -- the shown one's rect (helloRect)
local _leaving: GuiObject? = nil -- Drop 4.1.4 (#110): the holder still leaving, until it hides
local _promptShown: { [ProximityPrompt]: boolean } = {} -- Drop 5.1 (#75): the engine shows these
local _bound: { [number]: ProximityPrompt } = {} -- #75: the prompt whose keys each action holds

-- Providers (S2) ---------------------------------------------------------------------------------

local function dropProvider(provider: Provider, problem: unknown)
	local index = table.find(_providers, provider)
	if index then
		table.remove(_providers, index)
	end
	warn("ActionBubble: a provider failed and is dropped for the session: " .. tostring(problem))
end

-- The best offer among the providers whose mode the bubble knows, and its provider: the lower
-- Bubble.OfferRank first (Drop 5, rebase 185 A3; a mode with no row ranks last), then the nearer.
local function bestOffer(): (Offer?, Provider?)
	local best: Offer? = nil
	local bestProvider: Provider? = nil
	local bestRank = math.huge
	for index = #_providers, 1, -1 do
		local provider = _providers[index]
		local ok, result = pcall(provider.offer)
		local offer: Offer? = if ok then result else nil
		local nearest = best
		if not ok then
			dropProvider(provider, result)
		elseif offer and MODE_BUTTONS[offer.mode] then
			local rank = Tuning.OfferRank[offer.mode] or math.huge
			local nearer = nearest == nil or offer.distance < nearest.distance
			if rank < bestRank or (rank == bestRank and nearer) then
				best, bestProvider, bestRank = offer, provider, rank
			end
		end
	end
	return best, bestProvider
end

-- The focused offer is taken by a press of button (its name; Drop 5: a prompt's E passes the
-- mode's first button).
local function activateOffer(button: string)
	local offer, provider = _offer, _offerProvider
	if offer and provider then
		_answeredPrompt = offer.prompt -- Drop 4.1.3 (H6): Say hello comes back for it in silence
		local ok, problem = pcall(provider.activate, offer, button)
		if not ok then
			dropProvider(provider, problem)
		end
	end
end

-- Focus -----------------------------------------------------------------------------------------

-- A slot's C1 mode, or nil when it offers nothing.
local function slotMode(slotIndex: number): string?
	local state = ClientState.slot(slotIndex)
	if state == nil then
		return nil
	elseif state.unlocked then
		return if state.crop == "" then MODE.Empty else MODE.Pumpkin
	elseif slotIndex == ClientState.nextBoughtSlot() then
		return MODE.NextPlot
	elseif slotIndex == Balance.Slots.PassSlot and ClientState.passPlotOffered() then
		return MODE.PassPlot
	end
	return nil
end

local function anchorDistance(slotIndex: number): number
	local ref = ClientState.slotRef(slotIndex)
	local root = ClientState.root()
	if ref == nil or ref.anchor == nil or root == nil then
		return math.huge
	end
	return (root.Position - ref.anchor.Position).Magnitude
end

-- Whether a slot beats the best so far: the nearer wins, except within FOCUS_TIE_STUDS (the spawn
-- stands between two plots), where the rank decides and then the lower slot.
local function beats(
	slot: number,
	mode: string,
	distance: number,
	best: number,
	bestMode: string,
	bestDistance: number
): boolean
	if best < 0 then
		return true
	elseif math.abs(distance - bestDistance) > FOCUS_TIE_STUDS then
		return distance < bestDistance
	end
	local rank, bestRank = RANK[mode] or 0, RANK[bestMode] or 0
	return rank < bestRank or (rank == bestRank and slot < best)
end

-- Whether E reaches the stall's ShopPrompt from here, by ProximityPromptService's own rule
-- (measured in play, decision 27): the HumanoidRootPart within the prompt's MaxActivationDistance
-- of the centre of its part (the prompt needs no line of sight). With no prompt on a part, the
-- bubble's range alone decides.
local function inShopReach(): boolean
	local prompt = _shopPrompt
	local counter = if prompt then prompt.Parent else nil
	if prompt and counter and counter:IsA("BasePart") then
		local root = ClientState.root()
		local reach = prompt.MaxActivationDistance
		return root ~= nil and (root.Position - counter.Position).Magnitude <= reach
	end
	return true
end

-- The focus now: a tapped slot while its walk runs or once in range, else the nearest slot in
-- range with a mode, else the own Prize Pumpkin bed in range (PRIZE_FOCUS) with no panel open
-- (#63), else the stall (within Stall.OpenStuds of its CustomerMark and E's reach of its
-- ShopPrompt), else a provider's nearest offer with no panel open (PROVIDER_FOCUS, with the offer
-- and its provider); -1 when nothing (and always while a moment runs).
local function chooseFocus(): (number, string, Offer?, Provider?)
	if not ClientState.canAct() or ClientState.busy() then
		return -1, "", nil, nil
	end
	local range = Balance.Ui.PromptDistanceStuds
	local tapped = _tapped
	local humanoid, root = ClientState.humanoid(), ClientState.root()
	local tappedRef = if tapped then ClientState.slotRef(tapped) else nil
	if tappedRef and tappedRef.anchor and humanoid and root and os.clock() < _walkUntil then
		-- the thumbstick or keys took over (Humanoid:Move ends MoveTo): the walk is over
		local toward = (tappedRef.anchor.Position - root.Position) * Vector3.new(1, 0, 1)
		local moving = humanoid.MoveDirection
		if
			moving.Magnitude > 0
			and toward.Magnitude > 0
			and moving:Dot(toward.Unit) < WALK_KEEP_DOT
		then
			_walkUntil = 0
		end
	end
	if tapped then
		local mode = slotMode(tapped)
		if mode and (os.clock() < _walkUntil or anchorDistance(tapped) <= range) then
			return tapped, mode, nil, nil
		end
		_tapped = nil
	end
	local best, bestMode, bestDistance = -1, "", math.huge
	for slotIndex in ClientState.slotRefs() do
		local mode = slotMode(slotIndex)
		local distance = anchorDistance(slotIndex)
		if
			mode
			and distance <= range
			and beats(slotIndex, mode, distance, best, bestMode, bestDistance)
		then
			best, bestMode, bestDistance = slotIndex, mode, distance
		end
	end
	if best > 0 then
		return best, bestMode, nil, nil
	end
	local panelOpen = ClientState.openPanelName() ~= nil
	if not panelOpen and Season.focusDistance() <= range then
		return PRIZE_FOCUS, MODE.Prize, nil, nil
	end
	local mark = ClientState.customerMark()
	if
		mark
		and ClientState.flatDistance(mark.Position) <= Balance.Stall.OpenStuds
		and inShopReach()
	then
		return 0, MODE.Stall, nil, nil
	end
	if not panelOpen then
		local offer, provider = bestOffer()
		if offer then
			return PROVIDER_FOCUS, offer.mode, offer, provider
		end
	end
	return -1, "", nil, nil
end

-- Buttons ---------------------------------------------------------------------------------------

local function setGlow(button: GuiButton, on: boolean)
	local glow = ClientState.find(button, "Glow", "GuiObject")
	if glow == nil or on == glow.Visible then
		return
	end
	glow.Visible = on
	local tween = _glows[glow]
	if tween then
		tween:Cancel()
		_glows[glow] = nil
	end
	if on then
		glow.BackgroundTransparency = GLOW_FROM
		_glows[glow] = Fx.tween(glow, "float", { BackgroundTransparency = GLOW_TO })
	end
end

local function setEnabled(prompt: ProximityPrompt?, enabled: boolean)
	if prompt and prompt.Enabled ~= enabled then
		prompt.Enabled = enabled
	end
end

-- Only the focused slot's prompts are on, and only those its mode offers; the own bed's TendPrompt
-- only in mode Prize; the stall's ShopPrompt only in mode Stall, so E opens the stall only where
-- the bubble shows it (decision 27; Stall opens on its trigger); a provider's offer prompt only
-- while that offer has the focus (S2).
local function setPrompts(focus: number, mode: string)
	for slotIndex, ref in ClientState.slotRefs() do
		local focused = slotIndex == focus
		local pumpkin = focused and mode == MODE.Pumpkin
		local action = focused and (mode ~= MODE.Pumpkin or ClientState.canWeigh(slotIndex))
		setEnabled(ref.action, action)
		setEnabled(ref.water, pumpkin)
		setEnabled(ref.boost, pumpkin and ClientState.canBoost(slotIndex))
	end
	Season.setPrompt(mode == MODE.Prize)
	setEnabled(_shopPrompt, mode == MODE.Stall)
	local offer = _offer
	local offerPrompt = if focus == PROVIDER_FOCUS and offer then offer.prompt else nil
	if _offerPrompt ~= offerPrompt then
		setEnabled(_offerPrompt, false)
		_offerPrompt = offerPrompt
	end
	setEnabled(offerPrompt, offerPrompt ~= nil)
end

-- Mode Prize (handoff 2): the TendButton in Season's words, full colour with its glow while a tap
-- tends, else dimmed (the StatusLabel keeps full colour: it says when); a Label with no status
-- words sits centred. The FaceButton shows the face the Prize wears or would wear.
local function renderPrize()
	local view = Season.focusView()
	local tend, face = _buttons.TendButton, _buttons.FaceButton
	local label = ClientState.find(tend, "Label", "TextLabel")
	if label then
		local alone = view.status == ""
		label.Text = view.label
		label.Position = if alone
			then UDim2.new(_tendLabelHome.X, UDim.new(TEND_LABEL_CENTRE_Y, 0))
			else _tendLabelHome
		label.TextYAlignment = if alone then Enum.TextYAlignment.Center else _tendLabelAlign
		label.TextTransparency = if view.ready then 0 else DIM_PRICE
	end
	local status = ClientState.find(tend, "StatusLabel", "TextLabel")
	if status then
		status.Text = view.status
		status.TextTransparency = 0
	end
	local disc = ClientState.find(tend, "Disc", "GuiObject")
	if disc then
		disc.BackgroundTransparency = if view.ready then (_discRest[TEND_BUTTON] or 0) else DIM_DISC
	end
	local portrait = ClientState.find(tend, "Portrait", "ImageLabel")
	if portrait then
		portrait.ImageTransparency = if view.ready then 0 else DIM_ICON
	end
	setGlow(tend, view.ready)
	ClientState.setPicture(ClientState.find(face, "Portrait", "ImageLabel"), view.faceKey)
end

-- The water button's refill ring fills from the bottom while the can refills (never seconds); while
-- the can is ready its gain tag shows what one watering adds now (B5, #19).
local function renderRing()
	local button = _buttons.WaterButton
	local ring = ClientState.find(button, "RefillRing", "GuiObject")
	local gain = ClientState.find(button, "GainLabel", "TextLabel")
	local state = if _mode == MODE.Pumpkin then ClientState.slot(_focusSlot) else nil
	if state == nil then
		return
	end
	local remaining = state.waterReadyAt - ClientState.serverNow()
	if gain then
		local ready = remaining <= 0 and state.waterGain > 0
		gain.Visible = ready
		if ready then
			gain.Text = ClientState.copy("WaterGain", { lbs = state.waterGain })
		end
	end
	if ring == nil then
		return
	end
	ring.Visible = remaining > 0
	local level = ClientState.find(ring, "Level", "GuiObject")
	local stroke = if level then level:FindFirstChildOfClass("UIStroke") else nil
	local gradient = if stroke then stroke:FindFirstChildOfClass("UIGradient") else nil
	if gradient then
		local filled = math.clamp(1 - remaining / Balance.Garden.WaterCooldownSeconds, 0, 1)
		gradient.Offset = Vector2.new(0, 0.5 - filled)
	end
	setGlow(button, remaining <= 0 and ClientState.step() == Content.TutorialSteps.Planted)
end

-- Drop 5 (handoff 228b 1): a provider button from the offer's view: its Label (the view's words,
-- else the button's Copy), and where the button has them its StatusLabel, its Portrait, its Glow
-- and only the Glyphs child the view names.
local function renderOfferButton(button: GuiButton, copyKey: string?, view: OfferView?)
	local label = ClientState.find(button, "Label", "TextLabel")
	if label then
		local words = if view then view.label else nil
		label.Text = words or (if copyKey then ClientState.copy(copyKey) else "")
	end
	local status = ClientState.find(button, "StatusLabel", "TextLabel")
	if status then
		status.Text = if view then view.status or "" else ""
	end
	local picture = if view then view.picture else nil
	if picture then
		ClientState.setPicture(ClientState.find(button, "Portrait", "ImageLabel"), picture)
	end
	setGlow(button, view ~= nil and view.glow == true)
	local glyphs = ClientState.find(button, "Glyphs", "GuiObject")
	if glyphs then
		local glyph = if view then view.glyph else nil
		for _, child in glyphs:GetChildren() do
			if child:IsA("GuiObject") then
				child.Visible = child.Name == glyph
			end
		end
	end
end

local function render()
	_dirty = false
	local slot, mode = _focusSlot, _mode
	local visible: { [string]: boolean } = {}
	local kinds = ClientState.seedKinds(true)
	if mode == MODE.Empty then
		visible[if #kinds > 0 then "PlantButton" else "FindSeedsButton"] = true
	elseif mode == MODE.Pumpkin then
		visible.WaterButton = true
		visible.BoostButton = ClientState.canBoost(slot)
		visible.WeighButton = ClientState.canWeigh(slot)
	elseif mode == MODE.NextPlot then
		visible.NewPlotButton = true
	elseif mode == MODE.PassPlot then
		visible.TreatButton = true
	elseif mode == MODE.Stall then
		visible.StallButton = true
	elseif mode == MODE.Prize then
		visible.TendButton = true
		visible.FaceButton = Season.faceOffered()
	end
	-- S2: a provider's offer shows its mode's buttons, worded by its view (else their Copy);
	-- Drop 5: with its status line, picture, glow and glyph, and the game it is for (the hook)
	local offer = _offer
	local offerButtons = if slot == PROVIDER_FOCUS then MODE_BUTTONS[mode] else nil
	local gameId = ""
	if offerButtons and offer then
		local view = offer.view
		gameId = if view then view.gameId or "" else ""
		for _, name in offerButtons do
			if name == LOOK_BUTTON then
				-- Drop 5.1 (243b 1): shown only with the view's lookPicture, its own word kept
				local look = if view then view.lookPicture else nil
				if look then
					visible[name] = true
					ClientState.setPicture(
						ClientState.find(_buttons[name], "Portrait", "ImageLabel"),
						look
					)
				end
			else
				visible[name] = true
				renderOfferButton(_buttons[name], LABEL_COPY[name], view)
			end
		end
	end
	-- Drop 4.1.3 (H1): HelloFloat's words (the offer's view, else Copy.ButtonTalk), and Say hello's
	-- key hints while a keyboard is in use
	local floatLabel = _floatLabel
	if floatLabel and offer and slot == PROVIDER_FOCUS and mode == MODE.Talk then
		local view = offer.view
		floatLabel.Text = (if view then view.label else nil) or ClientState.copy(COPY_TALK)
	end
	for _, hint in _helloHints do
		hint.Visible = _keyboard
	end
	-- Drop 5.1 (#115): a bubble that leaves (no focus, or Say hello's turn) keeps its last buttons
	-- until it hides, so its leave never draws an empty bubble
	local face = mode ~= "" and not (slot == PROVIDER_FOCUS and mode == MODE.Talk)
	local width, count = 0, 0
	for name, button in _buttons do
		local on = visible[name] == true
		if face then
			button.Visible = on
		end
		if on then
			width += WIDTH[name] or 0
			count += 1
		end
		local hint = ClientState.find(button, "KeyHint", "GuiObject")
		if hint then
			hint.Visible = _keyboard
		end
	end
	if _aspect and count > 0 then
		_aspect.AspectRatio = (width + BUTTON_GAP_PX * (count - 1) + BUBBLE_PAD_PX)
			/ DESIGN_HEIGHT_PX
	end
	local plant = _buttons.PlantButton
	local portrait = ClientState.find(plant, "SeedPortrait", "ImageLabel")
	if portrait then
		local crop = if #kinds == 1 then Content.Crops[kinds[1]] else nil
		portrait.Image = if crop
			then ClientState.cropImage(crop.id)
			else ClientState.itemImage("SeedBag")
	end
	setGlow(plant, ClientState.step() == Content.TutorialSteps.Start)
	setGlow(_buttons.WeighButton, visible.WeighButton == true)
	local badge = ClientState.find(_buttons.BoostButton, "CountBadge", "GuiObject")
	local tokens = ClientState.find(badge, "CountLabel", "TextLabel")
	if tokens then
		tokens.Text = ClientState.formatWhole(ClientState.pnum(Attr.GrowTokens))
	end
	local newPlot = _buttons.NewPlotButton
	local price = ClientState.slotPrice(if slot > 0 then slot else ClientState.nextBoughtSlot())
	local priceLabel = ClientState.find(newPlot, "PriceLabel", "TextLabel")
	local dim = ClientState.coins() < price
	if priceLabel then
		priceLabel.Text = if price < math.huge then ClientState.formatWhole(price) else ""
		priceLabel.TextTransparency = if dim then DIM_PRICE else 0
	end
	local icon = ClientState.find(newPlot, "Icon", "ImageLabel")
	if icon then
		icon.ImageTransparency = if dim then DIM_ICON else 0
	end
	local disc = ClientState.find(newPlot, "Disc", "GuiObject")
	if disc then
		disc.BackgroundTransparency = if dim then DIM_DISC else (_discRest.NewPlotButton or 0)
	end
	if mode == MODE.Prize then
		renderPrize()
	end
	renderRing()
	setPrompts(slot, mode)
	ClientState.setHook(_bubble, Attr.SlotIndex, math.max(slot, 0))
	ClientState.setHook(_bubble, Attr.Mode, mode)
	ClientState.setHook(_bubble, Attr.GameId, gameId)
end

-- Actions ---------------------------------------------------------------------------------------

local function findSeeds()
	local mark = ClientState.customerMark()
	if mark then
		Trail.show(mark, "FindSeeds")
	end
end

-- One seed kind plants at once; several open the satchel in plant mode for this plot.
local function plant(slot: number)
	local kinds = ClientState.seedKinds(true)
	if #kinds == 0 then
		findSeeds()
	elseif #kinds > 1 then
		Satchel.open("Seeds", slot)
	elseif ClientState.canPlant(slot, kinds[1]) and ClientState.withinReach(slot) then
		PatchView.notePlantSource(slot, _buttons.PlantButton)
		Remotes.Garden_Plant:FireServer(slot, kinds[1])
	end
end

local function water(slot: number)
	if ClientState.canWater(slot) and ClientState.withinReach(slot) then
		Remotes.Garden_Water:FireServer(slot)
	end
end

local function boost(slot: number)
	if ClientState.canBoost(slot) and ClientState.withinReach(slot) then
		Remotes.Garden_Boost:FireServer(slot)
	end
end

local function weigh(slot: number)
	if ClientState.canWeigh(slot) and ClientState.withinReach(slot) then
		Remotes.Garden_Harvest:FireServer(slot)
	end
end

local function newPlot(slot: number)
	if ClientState.canBuySlot(slot) and ClientState.withinReach(slot) then
		Remotes.Shop_BuySlot:FireServer()
	else
		Fx.wiggle(_buttons.NewPlotButton, WIGGLE_DEGREES)
	end
end

local function treat()
	Satchel.open("Treats", 0)
	Satchel.popTreat("ExtraSlot")
end

-- Mode Prize: a TendButton tap or E on the own TendPrompt tends when the server would take it now
-- (Season.canTend mirrors its rule); otherwise the button wiggles and nothing is sent. Drop 5.1
-- (#72): a tend that waits only for the server's reach (the bed's far half) walks the character
-- to the bed's TendAnchor instead.
local function tendPrize()
	if Season.canTend() then
		Season.tend()
	elseif not (ClientState.prize().ready and Season.walkToBed()) then
		Fx.wiggle(_buttons.TendButton, WIGGLE_DEGREES)
	end
end

-- E on the focused slot: the mode's main action.
local function mainAction(slot: number)
	local mode = slotMode(slot)
	if mode == MODE.Empty then
		plant(slot)
	elseif mode == MODE.Pumpkin then
		weigh(slot)
	elseif mode == MODE.NextPlot then
		newPlot(slot)
	elseif mode == MODE.PassPlot then
		treat()
	end
end

local function bindButtons()
	local function on(name: string, action: (number) -> ())
		_buttons[name].Activated:Connect(function()
			if _focusSlot >= 0 then
				action(_focusSlot)
			end
		end)
	end
	on("PlantButton", plant)
	on("WaterButton", water)
	on("BoostButton", boost)
	on("WeighButton", weigh)
	on("NewPlotButton", newPlot)
	on("TreatButton", function()
		treat()
	end)
	on("StallButton", function()
		Stall.open()
	end)
	on("FindSeedsButton", function()
		findSeeds()
	end)
	_buttons.TendButton.Activated:Connect(function()
		if _mode == MODE.Prize then
			tendPrize()
		end
	end)
	_buttons.FaceButton.Activated:Connect(function()
		if _mode == MODE.Prize then
			Season.openFaces()
		end
	end)
	-- S2: a provider mode's button takes the offer that has the focus (Drop 5: with its name; Drop
	-- 5.1: a button two modes list, the GameButton, is connected once)
	local connected: { [string]: boolean } = {}
	for _, names in MODE_BUTTONS do
		for _, name in names do
			if not connected[name] then
				connected[name] = true
				_buttons[name].Activated:Connect(function()
					if _focusSlot == PROVIDER_FOCUS then
						activateOffer(name)
					end
				end)
			end
		end
	end
	-- Drop 4.1.3 (H1): so does Say hello, on the tag or floating (ButtonFeel plays its UiTap)
	for _, button in { _helloButton, _floatButton } do
		button.Activated:Connect(function()
			if _focusSlot == PROVIDER_FOCUS then
				activateOffer(button.Name)
			end
		end)
	end
end

-- What a prompt's trigger does here (the engine's PromptTriggered, and #75's own press): the
-- focused offer's prompt takes the offer, the own bed's TendPrompt tends, a slot's prompts do its
-- actions. The stall's ShopPrompt opens the stall in Stall's own handler.
local function triggered(prompt: ProximityPrompt)
	if _offerPrompt and prompt == _offerPrompt then
		Sfx.play(SOUND_TAP) -- Drop 4.1.3 (H6): E's one sound
		local first = (MODE_BUTTONS[_mode] or {})[1] -- Drop 5: the mode's first button
		return activateOffer(first or "") -- S2: the focused offer's prompt (E)
	end
	if _mode == MODE.Prize and prompt == Season.prompt() then
		return tendPrize()
	end
	for slotIndex, ref in ClientState.slotRefs() do
		if prompt == ref.action then
			return mainAction(slotIndex)
		elseif prompt == ref.water then
			return water(slotIndex)
		elseif prompt == ref.boost then
			return boost(slotIndex)
		end
	end
end

-- Drop 5.1 (#75): the prompts the focus has (the offer's, the own bed's, the stall's or the
-- focused slot's three), by position; a missing one is nil.
local function focusPrompts(): { ProximityPrompt? }
	local ref = if _focusSlot > 0 then ClientState.slotRef(_focusSlot) else nil
	if _focusSlot == PROVIDER_FOCUS then
		return { _offerPrompt }
	elseif _focusSlot == PRIZE_FOCUS then
		return { Season.prompt() }
	elseif _focusSlot == 0 then
		return { _shopPrompt }
	elseif ref then
		return { ref.action, ref.water, ref.boost }
	end
	return {}
end

-- Drop 5.1 (#75): a bound prompt key's press, which the engine does not take while it does not
-- show that prompt: what the prompt's trigger does here (the ShopPrompt's opens the stall, as
-- Stall's own handler does for the engine's trigger). The key stays this module's until unbound.
local function onPromptKey(index: number, state: Enum.UserInputState): Enum.ContextActionResult
	local prompt = _bound[index]
	if
		state == Enum.UserInputState.Begin
		and prompt
		and prompt.Enabled
		and not ClientState.busy()
	then
		if prompt == _shopPrompt then
			Stall.open()
		else
			triggered(prompt)
		end
	end
	return Enum.ContextActionResult.Sink
end

-- Drop 5.1 (#75; report 239 4.9): each focused prompt that is on, triggers on a press (HoldDuration
-- 0) and is not shown by the engine has its keys (KeyboardKeyCode and GamepadKeyCode: E and
-- ButtonX for an offer) bound here; one the engine shows is unbound, so the engine takes its own
-- keys and the two never both answer one press. Binds and unbinds only on a change.
local function syncKeys()
	local focused = focusPrompts()
	for index = 1, FOCUS_PROMPTS do
		local prompt = focused[index]
		local wanted = if prompt
				and prompt.Enabled
				and prompt.HoldDuration <= 0
				and not _promptShown[prompt]
			then prompt
			else nil
		if _bound[index] ~= wanted then
			local action = string.format(PROMPT_ACTION, index)
			if _bound[index] then
				ContextActionService:UnbindAction(action)
				_bound[index] = nil
			end
			if wanted then
				_bound[index] = wanted
				ContextActionService:BindActionAtPriority(
					action,
					function(_name: string, state: Enum.UserInputState, _input: InputObject)
						return onPromptKey(index, state)
					end,
					false,
					Enum.ContextActionPriority.High.Value,
					wanted.KeyboardKeyCode,
					wanted.GamepadKeyCode
				)
			end
		end
	end
end

-- Taps in the world: an own pumpkin or plot, an own plot sign, the stall or its keeper, and a
-- provider's tap targets (S2: the fair's people, as the keeper is).
local function onTap(ray: Ray)
	local include: { Instance } = {}
	for _, ref in ClientState.slotRefs() do
		table.insert(include, ref.model)
	end
	local fx = workspace:FindFirstChild("ClientFx")
	local proxies = if fx then fx:FindFirstChild("Proxies") else nil
	local hub = ClientState.mapChild({ "Hub" })
	for _, instance in { proxies, ClientState.find(hub, "SeedStall", "Model") } :: { Instance? } do
		if instance then
			table.insert(include, instance)
		end
	end
	local keeper = ClientState.mapChild({ "Hub", "People", "Keeper" })
	if keeper then
		table.insert(include, keeper)
	end
	for index = #_providers, 1, -1 do
		local provider = _providers[index]
		local targets = provider.tapTargets
		if targets then
			local ok, list = pcall(targets)
			if ok then
				for _, target in list do
					table.insert(include, target)
				end
			else
				dropProvider(provider, list)
			end
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = include
	local hit = workspace:Raycast(ray.Origin, ray.Direction * TAP_STUDS, params)
	local part = if hit then hit.Instance else nil
	if part == nil or ClientState.busy() then
		return
	end
	for index = #_providers, 1, -1 do
		local provider = _providers[index]
		local tapped = provider.tapped
		if tapped then
			local ok, took = pcall(tapped, part)
			if not ok then
				dropProvider(provider, took)
			elseif took then
				return -- a person (FolkTalk): never the stall behind it
			end
		end
	end
	local slot = 0
	local proxyName = if proxies and part:IsDescendantOf(proxies) then part.Parent else nil
	if proxyName then
		slot = tonumber(string.match(proxyName.Name, "(%d+)$")) or 0
	end
	for slotIndex, ref in ClientState.slotRefs() do
		if ref.sign and part:IsDescendantOf(ref.sign) or part == ref.sign then
			if slotIndex == Balance.Slots.PassSlot and ClientState.passPlotOffered() then
				return treat()
			end
			slot = slotIndex
		elseif part:IsDescendantOf(ref.model) then
			slot = slotIndex
		end
	end
	if slot > 0 and slotMode(slot) then
		_tapped = slot
		_dirty = true
		local humanoid = ClientState.humanoid()
		local ref = ClientState.slotRef(slot)
		if
			humanoid
			and ref
			and ref.anchor
			and anchorDistance(slot) > Balance.Ui.PromptDistanceStuds
		then
			_walkUntil = os.clock() + Tuning.WalkToTimeoutSeconds
			humanoid:MoveTo(ref.anchor.Position)
		end
	elseif slot == 0 and part:IsDescendantOf(hub or workspace) then
		Stall.open()
	end
end

-- Placement -------------------------------------------------------------------------------------

local function overlaps(minA: Vector2, maxA: Vector2, minB: Vector2, maxB: Vector2): boolean
	return minA.X < maxB.X and maxA.X > minB.X and minA.Y < maxB.Y and maxA.Y > minB.Y
end

-- Drop 4 (handoff 1.3): the bubble's centre y pushed below one HUD piece that shows and that the
-- bubble overlaps horizontally (this gui's pixels; half the bubble's size; the edge margin).
-- Numbers only, so the per-frame placement builds no table.
local function pushBelow(
	element: GuiObject?,
	x: number,
	y: number,
	half: Vector2,
	margin: number,
	origin: Vector2
): number
	if element and element.Visible then
		local position, size = element.AbsolutePosition, element.AbsoluteSize
		local left = position.X - origin.X
		if x + half.X > left and x - half.X < left + size.X then
			return math.max(y, position.Y - origin.Y + size.Y + margin + half.Y)
		end
	end
	return y
end

-- Beside the target, clamped inside the ActionGui minus Bubble.EdgeMarginPx, never over the move
-- or jump zone on touch; a target off screen pins the bubble to the nearest edge (C1 rule). Drop 5
-- (buglist #95): clearStuds keeps its near edge past the target's projected half-width, the
-- camera's right vector times clearStuds on screen.
local function place(target: Vector3, clearStuds: number)
	local camera = workspace.CurrentCamera
	local screen = camera:WorldToScreenPoint(target)
	local area = _gui.AbsoluteSize
	local point = Vector2.new(screen.X, screen.Y) - _gui.AbsolutePosition
	local size = _bubble.AbsoluteSize / (if _popScale then math.max(_popScale.Scale, 0.01) else 1)
	local half = size / 2
	local margin = Tuning.EdgeMarginPx
	local tail = "left"
	local clear = 0
	if clearStuds > 0 and screen.Z > 0 then
		local edge = camera:WorldToScreenPoint(target + camera.CFrame.RightVector * clearStuds)
		clear = math.abs(edge.X - screen.X)
	end
	local x, y = point.X + SIDE_GAP_PX + clear + half.X, point.Y
	local inside = screen.Z > 0
		and point.X >= 0
		and point.Y >= 0
		and point.X <= area.X
		and point.Y <= area.Y
	if not inside then
		local direction = point - area / 2
		if screen.Z <= 0 then
			direction = -direction
		end
		local horizontal = math.abs(direction.X) / area.X >= math.abs(direction.Y) / area.Y
		x = if direction.X >= 0 then area.X else 0
		y = if direction.Y >= 0 then area.Y else 0
		tail = if horizontal
			then (if direction.X >= 0 then "right" else "left")
			else (if direction.Y >= 0 then "bottom" else "top")
		if horizontal then
			y = area.Y / 2 + direction.Y
		else
			x = area.X / 2 + direction.X
		end
	elseif x + half.X > area.X - margin then
		x, tail = point.X - SIDE_GAP_PX - clear - half.X, "right"
	end
	x = math.clamp(x, margin + half.X, math.max(margin + half.X, area.X - margin - half.X))
	y = math.clamp(y, margin + half.Y, math.max(margin + half.Y, area.Y - margin - half.Y))
	-- #15: under the HUD row the bubble's top stays below each piece it would overlap: the purse,
	-- the chip and the marker, the marker's caption while it shows, and the event chip (Drop 4,
	-- handoff 1.3: per piece, so the chip at the far left never pushes a bubble in the middle). The
	-- touch zones below still win: a bubble never covers the thumbstick or the jump button.
	local origin = _gui.AbsolutePosition
	for _, element in _hudRow do
		y = pushBelow(element, x, y, half, margin, origin)
	end
	local marker, caption = _marker, _caption
	if marker and caption and marker.Visible and caption.Visible then
		y = pushBelow(_captionFace, x, y, half, margin, origin)
	end
	y = pushBelow(_eventChip, x, y, half, margin, origin)
	if UserInputService.TouchEnabled then
		local moveMin = Vector2.new(0, area.Y * (1 - Tuning.MoveZoneHeightFraction))
		local moveMax = Vector2.new(area.X * Tuning.MoveZoneWidthFraction, area.Y)
		local jump = Tuning.JumpZonePxAt390 * camera.ViewportSize.Y / DESIGN_VIEW_HEIGHT
		local jumpMin = Vector2.new(area.X - jump, area.Y - jump)
		for _, zone in { { moveMin, moveMax }, { jumpMin, area } } do
			if overlaps(Vector2.new(x, y) - half, Vector2.new(x, y) + half, zone[1], zone[2]) then
				y = math.max(margin + half.Y, zone[1].Y - margin - half.Y)
			end
		end
	end
	_bubble.AnchorPoint = Vector2.new(0.5, 0.5)
	_bubble.Position = UDim2.fromOffset(x, y)
	if _tail then
		_tail.Position = TAIL[tail]
	end
end

-- Say hello (Drop 4.1.3, handoff 200 H3-H6) ------------------------------------------------------

-- Whether a rect (this gui's px) meets a HUD row piece that shows, one of the five that place()
-- keeps the bubble under: the purse, the chip, the marker, the marker's caption while it shows and
-- the event chip. Numbers only.
local function meetsPiece(
	element: GuiObject?,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	origin: Vector2
): boolean
	if element == nil or not element.Visible then
		return false
	end
	local position, size = element.AbsolutePosition - origin, element.AbsoluteSize
	return x0 < position.X + size.X
		and x1 > position.X
		and y0 < position.Y + size.Y
		and y1 > position.Y
end

local function meetsHud(x0: number, y0: number, x1: number, y1: number, origin: Vector2): boolean
	for _, element in _hudRow do
		if meetsPiece(element, x0, y0, x1, y1, origin) then
			return true
		end
	end
	local marker, caption = _marker, _caption
	if marker and caption and marker.Visible and caption.Visible then
		if meetsPiece(_captionFace, x0, y0, x1, y1, origin) then
			return true
		end
	end
	return meetsPiece(_eventChip, x0, y0, x1, y1, origin)
end

-- place()'s touch zones in this gui's px: the thumbstick's at the bottom left and the jump
-- button's at the bottom right (JumpZonePxAt390 at a 390 px tall view).
local function meetsMoveZone(x0: number, y0: number, x1: number, y1: number, area: Vector2): boolean
	local top = area.Y * (1 - Tuning.MoveZoneHeightFraction)
	return x0 < area.X * Tuning.MoveZoneWidthFraction and x1 > 0 and y0 < area.Y and y1 > top
end

local function jumpZonePx(): number
	return Tuning.JumpZonePxAt390 * workspace.CurrentCamera.ViewportSize.Y / DESIGN_VIEW_HEIGHT
end

local function meetsJumpZone(x0: number, y0: number, x1: number, y1: number, area: Vector2): boolean
	local jump = jumpZonePx()
	return x0 < area.X and x1 > area.X - jump and y0 < area.Y and y1 > area.Y - jump
end

-- On touch, place()'s rule for a rect (its centre x, its bottom, its size): over the move zone or
-- the jump zone it moves up until its bottom is EdgeMarginPx above that zone (its top kept inside
-- the margin). Returns the bottom.
local function liftOffZones(x: number, bottom: number, size: Vector2, area: Vector2): number
	if not UserInputService.TouchEnabled then
		return bottom
	end
	local margin = Tuning.EdgeMarginPx
	local x0, x1 = x - size.X / 2, x + size.X / 2
	if meetsMoveZone(x0, bottom - size.Y, x1, bottom, area) then
		bottom = math.max(margin + size.Y, area.Y * (1 - Tuning.MoveZoneHeightFraction) - margin)
	end
	if meetsJumpZone(x0, bottom - size.Y, x1, bottom, area) then
		bottom = math.max(margin + size.Y, area.Y - jumpZonePx() - margin)
	end
	return bottom
end

-- The shown holder's rect as placed this frame (this gui's px), kept in WorldToScreenPoint px.
local function setHelloRect(x0: number, y0: number, x1: number, y1: number, origin: Vector2)
	local rect = _helloRect
	rect.x0, rect.y0 = x0 + origin.X, y0 + origin.Y
	rect.x1, rect.y1 = x1 + origin.X, y1 + origin.Y
end

-- H3: a holder's size without its pop (AbsoluteSize / PopScale.Scale), as place() reads the bubble.
local function unscaled(holder: GuiObject, pop: UIScale?): Vector2
	return holder.AbsoluteSize / (if pop then math.max(pop.Scale, MIN_POP_SCALE) else 1)
end

-- H4: TagHello's centre on one side of the plate, in this gui's px, Bubble.TagGapPx off it: the
-- left side measured from the sun hat, the top one centred over the plate (clear of the hat).
local function sideAt(side: string, tag: Tag, origin: Vector2, half: Vector2): (number, number)
	local gap = Tuning.TagGapPx
	local middle = (tag.y0 + tag.y1) / 2 - origin.Y
	if side == DOCK.Left then
		return tag.left - origin.X - gap - half.X, middle
	elseif side == DOCK.Top then
		return (tag.x0 + tag.x1) / 2 - origin.X, tag.y0 - origin.Y - gap - half.Y
	end
	return tag.x1 - origin.X + gap + half.X, middle
end

-- H4: whether TagHello centred at (x, y) is free: inside the area inset by EdgeMarginPx, on no HUD
-- row piece that shows, off the touch zones on touch, and on no other tag drawn now (Hud's rule:
-- each grown by RowYield.MarginPx; touching is not meeting).
local function freeAt(
	x: number,
	y: number,
	half: Vector2,
	offer: Offer,
	origin: Vector2,
	area: Vector2
): boolean
	local margin = Tuning.EdgeMarginPx
	local x0, y0, x1, y1 = x - half.X, y - half.Y, x + half.X, y + half.Y
	if x0 < margin or y0 < margin or x1 > area.X - margin or y1 > area.Y - margin then
		return false
	elseif meetsHud(x0, y0, x1, y1, origin) then
		return false
	elseif
		UserInputService.TouchEnabled
		and (meetsMoveZone(x0, y0, x1, y1, area) or meetsJumpZone(x0, y0, x1, y1, area))
	then
		return false
	end
	local others = offer.others
	if others then
		local grow = Balance.RowYield.MarginPx
		for index = 1, offer.otherCount or 0 do
			local rect = others[index]
			if
				x0 < rect.x1 - origin.X + grow
				and x1 > rect.x0 - origin.X - grow
				and y0 < rect.y1 - origin.Y + grow
				and y1 > rect.y0 - origin.Y - grow
			then
				return false
			end
		end
	end
	return true
end

-- H4: TagHello at the free end of the plate: the side it holds (keep) while that stays free, else
-- the first free of Right, Left and Top; none free, Right clamped into the area and, on touch,
-- lifted off the zones. Returns its side and the dock (the side, or "Edge" when that moved it).
local function placeTag(tag: Tag, offer: Offer, keep: string): (string, string)
	local origin, area = _gui.AbsolutePosition, _gui.AbsoluteSize
	local size = unscaled(_hello, _helloPop)
	local half = size / 2
	local side = DOCK.None
	if keep ~= DOCK.None then
		local x, y = sideAt(keep, tag, origin, half)
		if freeAt(x, y, half, offer, origin, area) then
			side = keep
		end
	end
	if side == DOCK.None then
		for _, candidate in SIDES do
			local x, y = sideAt(candidate, tag, origin, half)
			if freeAt(x, y, half, offer, origin, area) then
				side = candidate
				break
			end
		end
	end
	local dock = side
	if side == DOCK.None then
		side = DOCK.Right
	end
	local x, y = sideAt(side, tag, origin, half)
	if dock == DOCK.None then
		local margin = Tuning.EdgeMarginPx
		local wantX, wantY = x, y
		x = math.clamp(x, margin + half.X, math.max(margin + half.X, area.X - margin - half.X))
		y = math.clamp(y, margin + half.Y, math.max(margin + half.Y, area.Y - margin - half.Y))
		local bottom = y + half.Y
		local lifted = liftOffZones(x, bottom, size, area)
		if lifted ~= bottom then
			y = lifted - half.Y
		end
		dock = if x == wantX and y == wantY then DOCK.Right else DOCK.Edge
	end
	_hello.Position = UDim2.fromOffset(x, y)
	setHelloRect(x - half.X, y - half.Y, x + half.X, y + half.Y, origin)
	return side, dock
end

-- H5: HelloFloat's bottom centre on the tag's anchor (AnchorPoint (0.5, 1), its Tail down at the
-- head), clamped into the area inset by EdgeMarginPx and, on touch, lifted off the zones. With the
-- anchor off screen (behind the camera or outside the area), place()'s C1 rule: its centre pinned
-- to the nearest edge (AnchorPoint (0.5, 0.5)) and its Tail on that side. Returns the dock: "Float"
-- on its anchor, else "Edge".
local function placeFloat(anchor: Vector3): string
	local screen = workspace.CurrentCamera:WorldToScreenPoint(anchor)
	local origin, area = _gui.AbsolutePosition, _gui.AbsoluteSize
	local point = Vector2.new(screen.X, screen.Y) - origin
	local size = unscaled(_float, _floatPop)
	local half = size / 2
	local margin = Tuning.EdgeMarginPx
	local inside = screen.Z > 0
		and point.X >= 0
		and point.Y >= 0
		and point.X <= area.X
		and point.Y <= area.Y
	local dock, pin, tail = DOCK.Edge, FLOAT_ANCHOR, TAIL.bottom
	local x, y = 0, 0
	if inside then
		x = math.clamp(
			point.X,
			margin + half.X,
			math.max(margin + half.X, area.X - margin - half.X)
		)
		y = math.clamp(point.Y, margin + size.Y, math.max(margin + size.Y, area.Y - margin))
		y = liftOffZones(x, y, size, area)
		if x == point.X and y == point.Y then
			dock = DOCK.Float
		end
		setHelloRect(x - half.X, y - size.Y, x + half.X, y, origin)
	else
		local direction = point - area / 2
		if screen.Z <= 0 then
			direction = -direction
		end
		local horizontal = math.abs(direction.X) / area.X >= math.abs(direction.Y) / area.Y
		x = if direction.X >= 0 then area.X else 0
		y = if direction.Y >= 0 then area.Y else 0
		if horizontal then
			y = area.Y / 2 + direction.Y
			tail = if direction.X >= 0 then TAIL.right else TAIL.left
		else
			x = area.X / 2 + direction.X
			tail = if direction.Y >= 0 then TAIL.bottom else TAIL.top
		end
		x = math.clamp(x, margin + half.X, math.max(margin + half.X, area.X - margin - half.X))
		y = math.clamp(y, margin + half.Y, math.max(margin + half.Y, area.Y - margin - half.Y))
		local bottom = y + half.Y
		local lifted = liftOffZones(x, bottom, size, area)
		if lifted ~= bottom then
			y = lifted - half.Y
		end
		pin = PINNED_ANCHOR
		setHelloRect(x - half.X, y - half.Y, x + half.X, y + half.Y, origin)
	end
	if _float.AnchorPoint ~= pin then
		_float.AnchorPoint = pin
	end
	_float.Position = UDim2.fromOffset(x, y)
	local floatTail = _floatTail
	if floatTail and floatTail.Position ~= tail then
		floatTail.Position = tail
	end
	return dock
end

-- Shows one holder with a pop (and UiTap when sound), the other one hidden at once.
local function popHello(kind: string, sound: boolean)
	local holder, pop, other = _hello, _helloPop, _float
	if kind == KIND_FLOAT then
		holder, pop, other = _float, _floatPop, _hello
	end
	_helloToken += 1
	_leaving = nil
	other.Visible = false
	holder.Visible = true
	Fx.popIn(pop, OPEN_FROM_SCALE)
	if sound then
		Sfx.play(SOUND_TAP)
	end
end

-- The holder that shows leaves (to CLOSE_TO_SCALE with the leave token), then hides unless a later
-- show came first (setShown's guard).
local function leaveHello()
	local holder, pop = _hello, _helloPop
	if _helloKind == KIND_FLOAT then
		holder, pop = _float, _floatPop
	end
	_helloKind, _helloSide, _helloFor = "", DOCK.None, ""
	_helloToken += 1
	local token = _helloToken
	if pop == nil then
		holder.Visible = false
		_leaving = nil
		return
	end
	_leaving = holder
	Fx.tween(pop, "leave", { Scale = CLOSE_TO_SCALE })
	task.delay(Balance.Motion.LeaveSeconds, function()
		if _helloToken == token then
			holder.Visible = false
			_leaving = nil
		end
	end)
end

-- H1, H4-H6: Say hello for the Talk offer that has the focus, or nil. TagHello docks at its drawn
-- tag, else HelloFloat stands at the tag's anchor. A new person's first show pops with UiTap, in
-- silence for the prompt just answered (the return); a change of side or of holder pops in silence
-- and hides the other at once; with no offer the shown one leaves. Hooks: HelloDock and HelloFor.
local function setHello(offer: Offer?)
	if offer == nil then
		if _helloKind ~= "" then
			leaveHello()
		end
		ClientState.setHook(_bubble, Attr.HelloDock, DOCK.None)
		ClientState.setHook(_bubble, Attr.HelloFor, "")
		return
	end
	local who = offer.id or ""
	local fresh = _helloKind == "" or who ~= _helloFor
	local tag = offer.tag
	local kind, side, dock = KIND_FLOAT, DOCK.None, DOCK.Float
	if tag then
		local keep = if not fresh and _helloKind == KIND_TAG then _helloSide else DOCK.None
		kind = KIND_TAG
		side, dock = placeTag(tag, offer, keep)
	else
		dock = placeFloat(offer.anchor or offer.point)
	end
	if fresh then
		local quiet = offer.prompt ~= nil and offer.prompt == _answeredPrompt
		_answeredPrompt = nil
		popHello(kind, not quiet)
	elseif kind ~= _helloKind or side ~= _helloSide then
		popHello(kind, false)
	end
	_helloKind, _helloSide, _helloFor = kind, side, who
	ClientState.setHook(_bubble, Attr.HelloDock, dock)
	ClientState.setHook(_bubble, Attr.HelloFor, who)
end

local function setShown(on: boolean)
	if on == _shown then
		return
	end
	_shown = on
	_closing += 1
	local token = _closing
	if on then
		_bubble.Visible = true
		Fx.popIn(_popScale, OPEN_FROM_SCALE)
		Sfx.play("UiTap")
		return
	end
	if _popScale == nil then
		_bubble.Visible = false
		return
	end
	Fx.tween(_popScale, "leave", { Scale = CLOSE_TO_SCALE })
	task.delay(Balance.Motion.LeaveSeconds, function()
		if _closing == token then
			_bubble.Visible = false
		end
	end)
end

-- Every frame: the focus (and its mode, or a provider's offer), the stall's first opening, the
-- placement. A new offer prompt (another person) re-renders. Drop 4.1.3 (H1): a Talk offer shows
-- Say hello on the person's tag instead of the bubble.
function ActionBubble.onRender()
	local slot, mode, offer, provider = chooseFocus()
	local offerPrompt = if offer then offer.prompt else nil
	if slot ~= _focusSlot or mode ~= _mode or offerPrompt ~= _offerPrompt then
		local enteringStall = mode == MODE.Stall and _mode ~= MODE.Stall
		_focusSlot, _mode, _dirty = slot, mode, true
		if enteringStall then
			Stall.openOnce()
		end
	end
	_offer, _offerProvider = offer, provider
	if _dirty then
		render()
	end
	syncKeys() -- Drop 5.1 (#75): the focused prompts' keys, for the ones the engine does not show
	local talk = slot == PROVIDER_FOCUS and mode == MODE.Talk
	setShown(mode ~= "" and not talk)
	setHello(if talk then offer else nil)
	if mode == "" or talk then
		return
	end
	local mark = ClientState.customerMark()
	local target: Vector3? = nil
	local clearStuds = 0 -- Drop 5 (#95): slots, the Prize bed and the stall pass 0
	if mode == MODE.Prize then
		target = Season.focusPoint()
	elseif slot == PROVIDER_FOCUS then
		target = if offer then offer.point else nil
		clearStuds = if offer then offer.clearStuds or 0 else 0
	elseif slot == 0 then
		target = if mark then mark.Position + Vector3.new(0, STALL_LIFT_STUDS, 0) else nil
	else
		target = PatchView.focusPoint(slot)
	end
	if target then
		place(target, clearStuds)
	end
end

-- Once per server second: the refill ring and the clock-driven rules (water readiness).
function ActionBubble.onSecond()
	_dirty = true
end

-- Drop 5.1: a provider's view changed (KiteHill's next look): the bubble renders on the next frame.
function ActionBubble.refresh()
	_dirty = true
end

-- S2 (Drop 5's specification): another module offers the bubble something to do. Its offers rank
-- after the stall; its mode must be a MODE_BUTTONS key. A provider that errors is dropped.
function ActionBubble.addProvider(provider: Provider)
	table.insert(_providers, provider)
end

-- Drop 4.1.1 (handoff 179 3.3): the provider offer that has the focus now, the very table its
-- provider returned (FolkTalk compares it with its own), or nil while a slot, the Prize bed or the
-- stall has the focus, or nothing does.
function ActionBubble.focusedOffer(): Offer?
	return if _focusSlot == PROVIDER_FOCUS then _offer else nil
end

-- Drop 4.1.3 (handoff 200 H7): Say hello's rect as placed this frame, unscaled by its pop, in
-- WorldToScreenPoint px (FolkTalk's footprints' space); nil while neither holder shows or one
-- leaves. The table is reused: read it now.
function ActionBubble.helloRect(): Rect?
	return if _helloKind ~= "" then _helloRect else nil
end

-- Drop 4.1.3 (H6): a provider took the player's request another way (FolkTalk: a world tap on the
-- person), so Say hello comes back for that prompt in silence, as after its own press.
function ActionBubble.noteAnswered(prompt: ProximityPrompt?)
	_answeredPrompt = prompt
end

-- Drop 4.1.4 (buglist #110): a line's card is drawn in rect this frame (WorldToScreenPoint px, as
-- helloRect's), so a Say hello still leaving that meets it (its rect as last placed, which its leave
-- only shrinks) hides at once: the two are never drawn over each other. A holder shown for an offer
-- is left alone (FolkTalk offers nothing for the person speaking).
function ActionBubble.clearHelloFrom(rect: Rect)
	local holder = _leaving
	if holder == nil then
		return
	end
	local own = _helloRect
	if own.x0 < rect.x1 and own.x1 > rect.x0 and own.y0 < rect.y1 and own.y1 > rect.y0 then
		_helloToken += 1 -- its pending hide has nothing left to do
		_leaving = nil
		holder.Visible = false
	end
end

function ActionBubble.init(gui: ScreenGui)
	_gui = gui
	_bubble = ClientState.need(gui, "Bubble", "Frame")
	_tail = ClientState.find(_bubble, "Tail", "GuiObject")
	_aspect = _bubble:FindFirstChildOfClass("UIAspectRatioConstraint")
	_popScale = ClientState.find(_bubble, "PopScale", "UIScale")
	_bubble.Visible = false
	local holder = ClientState.need(_bubble, "Buttons", "Frame")
	for name, key in LABEL_COPY do
		local button = ClientState.need(holder, name, "GuiButton")
		_buttons[name] = button
		local label = ClientState.find(button, "Label", "TextLabel")
		if label and Content.Copy[key] ~= nil then -- Drop 5.1: a missing row keeps the built words
			label.Text = ClientState.copy(key)
		end
		local disc = ClientState.find(button, "Disc", "GuiObject")
		_discRest[name] = if disc then disc.BackgroundTransparency else 0
	end
	local tend = ClientState.need(holder, TEND_BUTTON, "GuiButton")
	_buttons[TEND_BUTTON] = tend
	local tendDisc = ClientState.find(tend, "Disc", "GuiObject")
	_discRest[TEND_BUTTON] = if tendDisc then tendDisc.BackgroundTransparency else 0
	local tendLabel = ClientState.find(tend, "Label", "TextLabel")
	if tendLabel then
		_tendLabelHome = tendLabel.Position
		_tendLabelAlign = tendLabel.TextYAlignment
	end
	local prizeItem = ClientState.itemKey(PRIZE_ITEM)
	ClientState.setPicture(ClientState.find(tend, "Portrait", "ImageLabel"), prizeItem)
	for name, item in { WaterButton = "WateringCan_Tin", BoostButton = "Product_InstantGrow" } do
		local icon = ClientState.find(_buttons[name], "Icon", "ImageLabel")
		if icon then
			icon.Image = ClientState.itemImage(item)
		end
	end
	for _, name in { "NewPlotButton", "StallButton", "FindSeedsButton" } do
		local icon = ClientState.find(_buttons[name], "Icon", "ImageLabel")
		if icon then
			icon.Image = ClientState.itemImage(
				if name == "NewPlotButton" then "Pass_ExtraSlot" else "SeedBag"
			)
		end
	end
	local coin = ClientState.find(_buttons.NewPlotButton, "CoinIcon", "ImageLabel")
	if coin then
		coin.Image = ClientState.itemImage("Coin")
	end
	local treatPortrait = ClientState.find(_buttons.TreatButton, "Portrait", "ImageLabel")
	if treatPortrait then
		treatPortrait.Image = ClientState.itemImage("Pass_ExtraSlot")
	end
	local hud = ClientState.guis().HudGui
	for _, name in HUD_ROW do
		local element = ClientState.find(hud, name, "GuiObject")
		if element then
			table.insert(_hudRow, element)
		end
	end
	_marker = ClientState.find(hud, CAPTION_PATH[1], "GuiObject")
	_caption = ClientState.find(_marker, CAPTION_PATH[2], "GuiObject")
	_captionFace = ClientState.find(_caption, CAPTION_PATH[3], "GuiObject")
	_eventChip = ClientState.find(hud, "EventChip", "GuiObject")
	local counter = ClientState.mapChild({ "Hub", "SeedStall", "Counter" })
	_shopPrompt = ClientState.find(counter, "ShopPrompt", "ProximityPrompt")
	-- Drop 4.1.3 (H1): Say hello's two holders, hidden until a Talk offer has the focus
	_hello = ClientState.need(gui, HELLO_TAG, "GuiObject")
	_helloPop = ClientState.find(_hello, "PopScale", "UIScale")
	_helloButton = ClientState.need(_hello, HELLO_BUTTON, "GuiButton")
	_float = ClientState.need(gui, HELLO_FLOAT, "GuiObject")
	_floatPop = ClientState.find(_float, "PopScale", "UIScale")
	_floatButton = ClientState.need(_float, HELLO_BUTTON, "GuiButton")
	_floatLabel = ClientState.find(_floatButton, "Label", "TextLabel")
	_floatTail = ClientState.find(_floatButton, "Tail", "GuiObject")
	for _, button in { _helloButton, _floatButton } do
		local hint: GuiObject? = ClientState.find(button, "KeyHint", "GuiObject")
		if hint then
			table.insert(_helloHints, hint)
		end
	end
	_hello.Visible = false
	_float.Visible = false
	ClientState.setHook(_bubble, Attr.SlotIndex, 0)
	ClientState.setHook(_bubble, Attr.Mode, "")
	ClientState.setHook(_bubble, Attr.HelloDock, DOCK.None)
	ClientState.setHook(_bubble, Attr.HelloFor, "")
	ClientState.setHook(_bubble, Attr.GameId, "")
	bindButtons()
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if who ~= localPlayer or ClientState.busy() then
			return
		end
		triggered(prompt)
	end)
	-- Drop 5.1 (#75): which prompts the engine shows; a shown one takes back its keys at once
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
		_promptShown[prompt] = true
		syncKeys()
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		_promptShown[prompt] = nil
		syncKeys()
	end)
	UserInputService.TouchTapInWorld:Connect(function(position: Vector2, processedByUI: boolean)
		if not processedByUI then
			onTap(workspace.CurrentCamera:ScreenPointToRay(position.X, position.Y))
		end
	end)
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
			onTap(workspace.CurrentCamera:ScreenPointToRay(input.Position.X, input.Position.Y))
		elseif
			not processed
			and input.KeyCode == FACE_KEY
			and _mode == MODE.Prize
			and _buttons.FaceButton.Visible
		then
			Season.openFaces()
		elseif
			not processed
			and input.KeyCode == FACE_KEY
			and _mode == MODE.Kite
			and _focusSlot == PROVIDER_FOCUS
			and _buttons.LookButton.Visible
			and not ClientState.busy()
		then
			Sfx.play(SOUND_TAP) -- Drop 5.1: F presses the LookButton (a tap has ButtonFeel's)
			activateOffer(LOOK_BUTTON)
		end
	end)
	local function readInput()
		local last = UserInputService:GetLastInputType()
		-- Drop 5.1 (#33; report 239 4.9): before any input the key caps start from KeyboardEnabled,
		-- so the very first bubble shows them on a keyboard
		local unknown = last == Enum.UserInputType.None or last == Enum.UserInputType.Focus
		local keyboardish = unknown
			or last == Enum.UserInputType.Keyboard
			or string.sub(last.Name, 1, 5) == "Mouse"
		local keyboard = UserInputService.KeyboardEnabled and keyboardish
		if keyboard ~= _keyboard then
			_keyboard, _dirty = keyboard, true
		end
	end
	UserInputService.LastInputTypeChanged:Connect(readInput)
	readInput()
	ClientState.onSlots(function()
		_dirty = true
	end)
	local Section = ClientState.Section
	for _, section in { Section.Coins, Section.Seeds, Section.Tokens, Section.Tutorial } do
		ClientState.on(section, function()
			_dirty = true
		end)
	end
	for _, section in { Section.Pass, Section.Sold, Section.Data } do
		ClientState.on(section, function()
			_dirty = true
		end)
	end
	for _, section in { Section.Season, Section.Prize, Section.Patch } do
		ClientState.on(section, function()
			_dirty = true
		end)
	end
end

return ActionBubble
