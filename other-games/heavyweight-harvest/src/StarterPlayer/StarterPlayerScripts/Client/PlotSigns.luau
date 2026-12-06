--!strict
-- PlotSigns: the own patch's plot invitations and signs (architecture-v2 A1, C4; split out of
-- PatchView by architecture-v2-drop2 B9). Empty open plots invite (PlotInvite bobbing over the soil
-- and a glow ring); the owner's next plot sign glows and sparkles while the coins cover it; the
-- unlock beat lifts and fades the sign, rakes the ring in and sparkles. placeRing is shared with
-- PatchView's ripe ring. The gate rail (architecture-v2-drop2 A10): a rosette won this session pops
-- onto the owner's rail (its Picture grows from the hook, so its neighbours keep still; decision 14
-- #5) with GateSparkle and a PlotSparkle burst, only once the rail is on screen within
-- Contest.RailInViewStuds; until then it waits, hidden. It writes no server-owned value: the server
-- writes the rail's items, pictures and counts.
-- Drop 5.1 (S5, report 239 4.3; handoff 243b 4.2 and 7): the rail's pennant pop, only while
-- Balance.Fair.Drop51Open. A game's Pennant_<gameId> tier that rose this session (the tiers the
-- session first sees are what the rail already shows) is a new pennant: its rail pennant
-- (RailFront and RailBack's Pennants.Pennant_<gameId>) waits at PopScale 0 until the rail is on
-- screen within Contest.RailInViewStuds, then pops (pop), its shown stars growing in one by one
-- Fair.StarGapSeconds apart, with PennantFlap, PennantBell Fair.BellAfterFlapSeconds later, and the
-- rosettes' GateSparkle and PlotSparkle burst. The tier rises before FairCardService shows the new
-- flag (the same announce writes the attribute, then row 33, then the rail), so the pennant hides
-- before it shows. FairCardService writes only Visible; PopScale and the stars' Size are this
-- client's.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type SlotRef = ClientState.SlotRef
type Invite = { gui: BillboardGui, ring: Model?, tweens: { Tween } }
type Glow = { gui: GuiObject?, tween: Tween?, sparkle: Attachment? }

local Motion = Balance.Motion
local Tuning = Balance.Contest
local Fair = Balance.Fair
local Attr = Content.Attributes

local MIN_RING_WIDTH = 0.02 -- a ring template narrower than this scales from this width
local RING_MARGIN_STUDS = 2 -- the ripe ring reaches this far past the pumpkin
local RING_RAKE_SHARE = 1.6 -- an unlock's ring rakes in from this share of its size
local SIGN_LIFT_STUDS = 3 -- handoff 11.2: an unlocked plot's sign lifts 3 studs as it fades ...
local SIGN_LIFT_SECONDS = 0.4 -- ... over 0.4 s (two leave lengths)
local SPARKLE_DELAY = 0.2 -- A1: the unlock's Sparkle plays at 0.2 s
local INVITE_BOB_STUDS = 0.4 -- handoff: PlotInvite bobs 3.0 to 3.4 studs
local INVITE_GLOW_FROM, INVITE_GLOW_TO = 0.62, 0.8 -- handoff: the invite glow's pulse
local SIGN_GLOW_TO = 0.45 -- handoff 11.2: Glow.BackgroundTransparency breathes 0 to 0.45
local SIGN_FRONT = CFrame.new(0, 0, -0.6) -- handoff 11.2: PlotSparkle sits before the Front face
local UNLOCK_SPARKLES = 20 -- handoff 11.2: the unlock's PlotSparkle burst
local RAIL_PATH = { "Gate", "RibbonRail", "RailBoard" } -- under the own Patch model
local RAIL_FACES = { "RailFront", "RailBack" }
local RAIL_ROSETTES = { "First", "Second", "Third" } -- the rail's rosette items, in place order
local RAIL_SPARKLE_OUT_STUDS = 0.6 -- handoff 7: the burst sits this far off the face, toward the eye
-- Drop 5.1 (S5): the rail's Pennants row (FairCardService's names, handoff 243b 4.2)
local RAIL_PENNANTS, PENNANT_PREFIX = "Pennants", "Pennant_" -- .. a FairGames id
local STAR_PREFIX, PENNANT_STARS = "Star", 3 -- Star1..Star3, one per tier
local POP_SCALE = "PopScale"

local localPlayer = Players.LocalPlayer

local PlotSigns = {}

local _folder: Folder? = nil
local _props: Instance? = nil
local _inviteTemplate: BillboardGui? = nil
local _invites: { [number]: Invite } = {}
local _glows: { [number]: Glow } = {}
local _signShown: { [number]: boolean } = {}
local _signLook: { [number]: number } = {} -- each shown sign's Transparency, for the unlock lift
local _rakeIn: { [number]: boolean } = {}
local _railSeen: { number }? = nil -- the kept rosette counts last seen this session (1st, 2nd, 3rd)
local _railPending: { [string]: boolean } = {} -- rail items whose new rosette waits to be seen
local _pictureHome: { [ImageLabel]: UDim2 } = {} -- each rail Picture's size as built
local _pennantSeen: { [string]: number } = {} -- Drop 5.1 (S5): each game's tier as last seen
local _pennantPending: { [string]: boolean } = {} -- games whose new pennant waits to pop
local _pennantHidden: { [UIScale]: boolean } = {} -- the pennants' PopScales held at 0 meanwhile
local _starHome: { [GuiObject]: UDim2 } = {} -- each rail star's size as built

local function soilTop(soil: BasePart): Vector3
	return soil.Position + Vector3.new(0, soil.Size.Y / 2, 0)
end

-- A glow ring (Assets.Props.GlowRing) on the soil, sized for a pumpkin of diameter studs (0 keeps
-- the authored size); rake makes it rake in from the soil edges (settle).
function PlotSigns.placeRing(soil: BasePart, diameter: number, rake: boolean): Model?
	local template = ClientState.find(_props, "GlowRing", "Model")
	if template == nil or _folder == nil then
		return nil
	end
	local ring = template:Clone()
	local _, size = ring:GetBoundingBox()
	local width = math.max(size.X, MIN_RING_WIDTH)
	local scale = if diameter > 0
		then math.clamp((diameter + RING_MARGIN_STUDS) / width, 1, soil.Size.X / width)
		else 1
	ring:PivotTo(CFrame.new(soilTop(soil) + Vector3.new(0, size.Y / 2, 0)))
	ring:ScaleTo(if rake then scale * RING_RAKE_SHARE else scale)
	ring.Parent = _folder
	if rake then
		local value = Instance.new("NumberValue")
		value.Value = scale * RING_RAKE_SHARE
		value.Changed:Connect(function(current: number)
			ring:ScaleTo(current)
		end)
		Fx.tween(value, "settle", { Value = scale }).Completed:Once(function()
			value:Destroy()
		end)
	end
	return ring
end

local function setInvite(slotIndex: number, ref: SlotRef, on: boolean)
	local invite = _invites[slotIndex]
	if on == (invite ~= nil) then
		return
	end
	if invite then
		_invites[slotIndex] = nil
		for _, tween in invite.tweens do
			tween:Cancel()
		end
		invite.gui:Destroy()
		if invite.ring then
			invite.ring:Destroy()
		end
		return
	end
	local soil, template = ref.soil, _inviteTemplate
	if soil == nil or template == nil then
		return
	end
	local gui = template:Clone()
	gui.Adornee = soil
	local bag = ClientState.find(gui, "SeedBag", "ImageLabel")
	if bag then
		bag.Image = ClientState.itemImage("SeedBag")
	end
	gui.Parent = _folder
	local lifted = gui.StudsOffsetWorldSpace + Vector3.new(0, INVITE_BOB_STUDS, 0)
	local tweens = { Fx.tween(gui, "float", { StudsOffsetWorldSpace = lifted }) }
	local glow = ClientState.find(gui, "Glow", "GuiObject")
	if glow then
		glow.BackgroundTransparency = INVITE_GLOW_FROM
		local goal = { BackgroundTransparency = INVITE_GLOW_TO }
		table.insert(tweens, Fx.tween(glow, "float", goal, Motion.PlotInvitePulseSeconds))
	end
	local rake = _rakeIn[slotIndex] == true
	_rakeIn[slotIndex] = nil
	_invites[slotIndex] = { gui = gui, ring = PlotSigns.placeRing(soil, 0, rake), tweens = tweens }
end

local function setGlow(slotIndex: number, ref: SlotRef, on: boolean, gui: GuiObject?)
	local glow = _glows[slotIndex]
	if on == (glow ~= nil) then
		return
	end
	if glow then
		_glows[slotIndex] = nil
		if glow.tween then
			glow.tween:Cancel()
		end
		if glow.gui then
			glow.gui.Visible = false
		end
		Fx.release(glow.sparkle)
		return
	end
	local created: Glow = { gui = gui }
	if gui then
		gui.Visible = true
		gui.BackgroundTransparency = 0
		local goal = { BackgroundTransparency = SIGN_GLOW_TO }
		created.tween = Fx.tween(gui, "float", goal, Motion.PlotInvitePulseSeconds)
	end
	created.sparkle = if ref.sign then Fx.attach("PlotSparkle", ref.sign, SIGN_FRONT) else nil
	_glows[slotIndex] = created
end

-- Empty open plots invite; the owner's next plot sign glows and sparkles while the coins cover it.
function PlotSigns.render()
	local nextSlot = ClientState.nextBoughtSlot()
	local live = ClientState.canAct()
	local affordable = live
		and nextSlot > 0
		and ClientState.coins() >= ClientState.slotPrice(nextSlot)
	for slotIndex, ref in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		setInvite(slotIndex, ref, live and state ~= nil and state.unlocked and state.crop == "")
		local signGui = ClientState.find(ref.sign, "SignGui", "SurfaceGui")
		local shown = signGui ~= nil and signGui.Enabled
		_signShown[slotIndex] = _signShown[slotIndex] or shown
		if shown and ref.sign then
			_signLook[slotIndex] = ref.sign.Transparency
		end
		local glow = ClientState.find(signGui, "Glow", "GuiObject")
		setGlow(slotIndex, ref, shown and affordable and slotIndex == nextSlot, glow)
	end
end

-- PatchView rebinds the own patch (PatchIndex changed): the old slots' invites and glows go, and
-- the signs seen so far are forgotten. Drop 5.1 (S5): a pennant held hidden on the old rail shows
-- again there (a waiting one hides on the new rail, PlotSigns.onSecond).
function PlotSigns.unbind()
	for slotIndex, ref in ClientState.slotRefs() do
		setInvite(slotIndex, ref, false)
		setGlow(slotIndex, ref, false, nil)
	end
	table.clear(_signShown)
	table.clear(_signLook)
	for scale in _pennantHidden do
		scale.Scale = 1
	end
	table.clear(_pennantHidden)
end

-- The unlock beat (SlotUnlocked, or PassActive for the pass plot): the sign lifts and fades, the
-- ring rakes in, sparkles.
function PlotSigns.slotUnlocked(slotIndex: number)
	local ref = ClientState.slotRef(slotIndex)
	if ref == nil then
		return
	end
	Sfx.play("Unlock")
	task.delay(SPARKLE_DELAY, Sfx.play, "Sparkle")
	local sign, soil, folder = ref.sign, ref.soil, _folder
	if sign and folder and _signShown[slotIndex] then
		_signShown[slotIndex] = nil
		Fx.fadeLift(sign, folder, SIGN_LIFT_STUDS, SIGN_LIFT_SECONDS, _signLook[slotIndex] or 0)
		Fx.burst("PlotSparkle", sign.CFrame * SIGN_FRONT, UNLOCK_SPARKLES)
	elseif soil then
		Fx.burst("PlotSparkle", soilTop(soil), UNLOCK_SPARKLES)
	end
	_rakeIn[slotIndex] = true
	setInvite(slotIndex, ref, false)
	PlotSigns.render()
end

-- The gate rail ----------------------------------------------------------------------------------

local function railBoard(): BasePart?
	local node: Instance? = ClientState.patch().model
	for _, name in RAIL_PATH do
		node = if node then node:FindFirstChild(name) else nil
	end
	return if node and node:IsA("BasePart") then node else nil
end

-- One rail item's Picture and CountLabel on both faces.
local function railPieces(board: BasePart, itemName: string): { GuiObject }
	local pieces: { GuiObject } = {}
	for _, faceName in RAIL_FACES do
		local face = board:FindFirstChild(faceName)
		local item =
			ClientState.find(ClientState.find(face, "Items", "GuiObject"), itemName, "GuiObject")
		for _, name in { "Picture", "CountLabel" } do
			local piece = ClientState.find(item, name, "GuiObject")
			if piece then
				table.insert(pieces, piece)
			end
		end
	end
	return pieces
end

local function homeOf(picture: ImageLabel): UDim2
	local home = _pictureHome[picture]
	if home == nil then
		home = picture.Size
		_pictureHome[picture] = home
	end
	return home
end

-- A new rosette waits hidden (its Picture at no size, its count unseen) until it pops on.
local function hideRosette(board: BasePart, itemName: string)
	for _, piece in railPieces(board, itemName) do
		if piece:IsA("ImageLabel") then
			local home = homeOf(piece)
			piece.Size = UDim2.new(home.X.Scale, home.X.Offset, 0, 0)
		else
			piece.Visible = false
		end
	end
end

local function popRosettes(board: BasePart)
	for itemName in _railPending do
		for _, piece in railPieces(board, itemName) do
			if piece:IsA("ImageLabel") then
				Fx.tween(piece, "pop", { Size = homeOf(piece) })
			else
				piece.Visible = true
			end
		end
	end
	table.clear(_railPending)
end

-- The rail's pop: GateSparkle and a PlotSparkle burst on the face toward the viewer (rosettes and,
-- Drop 5.1, pennants share one).
local function sparkleRail(board: BasePart)
	local eye = workspace.CurrentCamera.CFrame.Position
	local normal = board.CFrame.LookVector
	if normal:Dot(eye - board.Position) < 0 then
		normal = -normal -- the burst sits on the face toward the viewer
	end
	Fx.burst("PlotSparkle", board.Position + normal * RAIL_SPARKLE_OUT_STUDS, Tuning.RailSparkles)
	Sfx.playAt("GateSparkle", board)
end

-- Drop 5.1 (S5): one game's pennant on both rail faces (Pennants.Pennant_<gameId>).
local function pennantFrames(board: BasePart, gameId: string): { GuiObject }
	local frames: { GuiObject } = {}
	for _, faceName in RAIL_FACES do
		local pennants =
			ClientState.find(board:FindFirstChild(faceName), RAIL_PENNANTS, "GuiObject")
		local frame: GuiObject? = ClientState.find(pennants, PENNANT_PREFIX .. gameId, "GuiObject")
		if frame then
			table.insert(frames, frame)
		end
	end
	return frames
end

-- A new pennant waits hidden: its PopScale held at 0 on both faces.
local function hidePennant(board: BasePart, gameId: string)
	for _, frame in pennantFrames(board, gameId) do
		local scale: UIScale? = ClientState.find(frame, POP_SCALE, "UIScale")
		if scale then
			scale.Scale = 0
			_pennantHidden[scale] = true
		end
	end
end

local function starHomeOf(star: GuiObject): UDim2
	local home = _starHome[star]
	if home == nil then
		home = star.Size
		_starHome[star] = home
	end
	return home
end

-- The waiting pennants pop on: each PopScale 0 -> 1 (pop), then each star the server shows grows
-- in from no size, Fair.StarGapSeconds apart; PennantFlap, then PennantBell.
local function popPennants(board: BasePart)
	for gameId in _pennantPending do
		for _, frame in pennantFrames(board, gameId) do
			local scale: UIScale? = ClientState.find(frame, POP_SCALE, "UIScale")
			if scale then
				_pennantHidden[scale] = nil
				Fx.popIn(scale, 0)
			end
			for tier = 1, PENNANT_STARS do
				local star: GuiObject? = ClientState.find(frame, STAR_PREFIX .. tier, "GuiObject")
				if star and star.Visible then
					local shown: GuiObject = star
					local home = starHomeOf(shown)
					shown.Size = UDim2.new()
					task.delay(Motion.PopSeconds + (tier - 1) * Fair.StarGapSeconds, function()
						Fx.tween(shown, "pop", { Size = home })
					end)
				end
			end
		end
	end
	table.clear(_pennantPending)
	Sfx.playAt("PennantFlap", board)
	task.delay(Fair.BellAfterFlapSeconds, Sfx.playAt, "PennantBell", board)
end

-- Drop 5.1 (S5), section Fair: a game's pennant tier that rose this session waits to pop on the
-- rail; the tiers first seen are what the rail already shows (an attribute going absent, the fair
-- closing, forgets its tier). Nothing while 5.1 is dark.
local function onPennants()
	if not Balance.Fair.Drop51Open then
		return
	end
	local board = railBoard()
	for _, fairGame in Content.FairGames do
		local tier = ClientState.finite(localPlayer:GetAttribute(Attr.PennantPrefix .. fairGame.id))
		local seen = _pennantSeen[fairGame.id]
		if tier == nil then
			_pennantSeen[fairGame.id] = nil
		elseif seen == nil then
			_pennantSeen[fairGame.id] = tier
		elseif tier > seen then
			_pennantSeen[fairGame.id] = tier
			_pennantPending[fairGame.id] = true
			if board then
				hidePennant(board, fairGame.id)
			end
		end
	end
end

-- Section Ribbons: a kept count that rose this session is a rosette waiting to pop on the rail. The
-- counts the session starts with are what the rail already shows.
local function onRibbons()
	local counts = ClientState.ribbons()
	if counts == nil then
		return
	end
	local now = { counts.firsts, counts.seconds, counts.thirds }
	local seen = _railSeen
	_railSeen = now
	if seen == nil then
		return
	end
	local board = railBoard()
	for place, itemName in RAIL_ROSETTES do
		if now[place] > seen[place] then
			_railPending[itemName] = true
			if board then
				hideRosette(board, itemName)
			end
		end
	end
end

-- Once per server second: a waiting rosette (Drop 5.1: or pennant) pops on once the rail is on
-- screen within Contest.RailInViewStuds of the camera. A pennant won before the rail was bound
-- (a player still waiting for a patch) waits hidden on it too.
function PlotSigns.onSecond()
	if next(_railPending) == nil and next(_pennantPending) == nil then
		return
	end
	local board = railBoard()
	if board == nil then
		return
	end
	for gameId in _pennantPending do
		hidePennant(board, gameId)
	end
	local camera = workspace.CurrentCamera
	if (camera.CFrame.Position - board.Position).Magnitude > Tuning.RailInViewStuds then
		return
	end
	local _, onScreen = camera:WorldToViewportPoint(board.Position)
	if onScreen then
		popRosettes(board)
		if next(_pennantPending) ~= nil then
			popPennants(board)
		end
		sparkleRail(board)
	end
end

-- Before PatchView.init (it binds the slots): the templates and the folder; the plots re-render on
-- the data, coins, patch and unlocked changes (PatchView renders them after slot changes); the rail
-- watches the kept counts and (Drop 5.1) the pennant tiers.
function PlotSigns.init(folder: Folder)
	_folder = folder
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	_props = ClientState.find(assets, "Props", "Folder")
	local ui = ClientState.find(assets, "Ui", "Folder")
	_inviteTemplate = ClientState.find(ui, "PlotInvite", "BillboardGui")
	local Section = ClientState.Section
	for _, section in { Section.Data, Section.Coins, Section.Patch, Section.Unlocked } do
		ClientState.on(section, PlotSigns.render)
	end
	ClientState.on(Section.Ribbons, onRibbons)
	ClientState.on(Section.Fair, onPennants)
end

return PlotSigns
