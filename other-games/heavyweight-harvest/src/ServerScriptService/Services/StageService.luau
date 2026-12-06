--!strict
-- StageService: the fair's stage, the world output of every weigh (architecture-v2-drop2 B2). It
-- flies each harvested pumpkin to the fair scale and sits it there for Visual.ScaleShowSeconds in
-- its look and mutation FX, with the show attributes every client plays the landing from
-- (OwnerUserId, CropIndex, MutationIndex, Lbs, LandAt); writes the scale display (the weigh, then
-- the fair record once idle after Visual.DisplayIdleAfterSeconds); keeps the server's Records Board
-- and the server record; sends the fair shouts (Ui_Notify to every client, at most
-- Shouts.QueueSize waiting, at least Shouts.MinGapSeconds apart); and writes the static hub signs
-- (the stall label, the board title, and the podium title by its exact path).
--
-- Drop 2 (architecture-v2-drop2 B2): showWeighOff(seconds) puts the weigh-off line on the display at
-- a weigh-off (ContestService) unless a pumpkin is still on the scale, then the display goes idle
-- through the weigh's token rule. The record shout's id is exported (RecordShoutId), so
-- GardenService's FairRecord fact cannot drift.
--
-- Drop 3 (architecture-v2-drop3 C4): fly lifts by PumpkinLook.flightArcStuds of the flight's flat
-- span (the owner's copies fly by the same rule), and writeStaticSigns also writes the arch title,
-- the Records Board's sub-line and the four signpost words, each found by its exact path and
-- quietly skipped while it is not built (the Drop 2 layout has none of them).
--
-- Split out of GardenService in Drop 2 with v99's behaviour unchanged: GardenService.onHarvest
-- calls startShow, pickShout and recordWeigh in v1's order, and GardenService.clear calls clear. It
-- uses only Balance, Content, PumpkinLook and Remotes.Ui_Notify, so GardenService requires it with
-- no cycle; Main inits it after PlayerData and before GardenService. The hub's optional pieces (the
-- display KindLabel, the board Title, the StallLabel, the Fx templates) are reported in one warning
-- and skipped, so a play session never stops on a decoration.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)

type Crop = Content.Crop
type Mutation = Content.Mutation

-- The piece of GardenService's TagParts the show touches: the WeightTag, switched off on the scale.
type TagParts = { tag: BillboardGui }

type BoardEntry = { userId: number, name: string, lbs: number, cropId: string, mutationId: string }
type Shout = {
	messageId: string,
	cropIndex: number,
	lbs: number,
	mutationIndex: number,
	name: string,
}
type Show = { model: Model, userId: number, token: number }

local Visual = Balance.Visual
local Attr = Content.Attributes
local Text = Content.Text

local SHOW_NAME_FORMAT = "Show_%d"
local ARC_SHAPE = 4 -- 4a(1 - a) peaks at 1 when a = 0.5
local MIN_LOOK_DISTANCE = 0.01
local NO_INDEX = 0 -- Ui_Notify: no mutation
-- The instance names this service looks up (the hub, the Runtime folder, the Fx templates).
local NAME = table.freeze({
	Runtime = "Runtime",
	ScaleShow = "ScaleShow",
	Assets = "Assets",
	Fx = "Fx",
	Body = "Body",
	WeightLabel = "WeightLabel",
	MutationLight = "MutationLight",
	MutationParticles = "MutationParticles",
	Map = "Map",
	ScalePlatform = "ScalePlatform",
	ScaleDisplay = "ScaleDisplay",
	DisplayGui = "DisplayGui",
	NameLabel = "NameLabel",
	KindLabel = "KindLabel",
	BoardFace = "BoardFace",
	BoardGui = "BoardGui",
	BoardTitle = "Title",
	BoardRowPrefix = "Row",
	SeedStall = "SeedStall",
	StallSign = "StallSign",
	StallLabel = "StallLabel",
	Hub = "Hub",
	Podium = "Podium",
	TitleBoard = "TitleBoard",
	TitleGui = "TitleGui",
	TitleLabel = "TitleLabel",
	-- Drop 3: the arch, the Records Board's sub-line and the signpost, by exact path
	FairPaths = "FairPaths",
	FairArch = "FairArch",
	SignBoard = "SignBoard",
	SignGui = "SignGui",
	RecordsBoard = "RecordsBoard",
	SubLabel = "SubLabel",
	Signpost = "Signpost",
	SignpostStall = "Board_Stall",
	SignpostStage = "Board_Stage",
	SignpostPatches = "Board_Patches",
	SignpostRecords = "Board_Records",
	FrontGui = "FrontGui",
	BackGui = "BackGui",
	WordLabel = "WordLabel",
})

-- The Content.Messages ids this service sends: the fair shouts.
local MESSAGE = table.freeze({
	ShoutRecord = "ShoutRecord",
	ShoutMoonlit = "ShoutMoonlit",
	ShoutMutation = "ShoutMutation",
	ShoutHeavy = "ShoutHeavy",
})

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("StageService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local StageService = {}

-- The shout that marks a new fair record. GardenService sends its FairRecord fact when pickShout
-- returns it; one definition, so the two modules cannot drift apart.
StageService.RecordShoutId = MESSAGE.ShoutRecord

local _initialized = false
local _scaleShowFolder: Folder? = nil
local _platform: BasePart? = nil
local _display: BasePart? = nil
local _displayName: TextLabel? = nil
local _displayKind: TextLabel? = nil
local _displayWeight: TextLabel? = nil
local _displayToken = 0 -- bumped by every weigh; the idle display waits for its own token
local _boardTitle: TextLabel? = nil
local _boardRows: { [number]: TextLabel } = {}
local _stallLabel: TextLabel? = nil
local _board: { BoardEntry } = {}
local _serverRecordLbs = 0
local _shoutQueue: { Shout } = {}
local _shoutRunning = false
local _lastShoutAt = -math.huge
local _show: Show? = nil
local _showToken = 0
local _warned: { [string]: boolean } = {}
local _missingPieces: { [string]: number } = {} -- world and GUI pieces not built yet, by name

-- Helpers ----------------------------------------------------------------------------------------

-- warnOnce came with addMutationEffects; the others are copies of GardenService's helpers (this
-- module requires no service).

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("StageService: " .. message)
end

local function noteMissing(piece: string)
	_missingPieces[piece] = (_missingPieces[piece] or 0) + 1
end

-- One warning at init for every optional hub piece the place does not have yet.
local function warnMissingPieces()
	local pieces: { string } = {}
	for piece, count in _missingPieces do
		table.insert(pieces, piece .. " x" .. count)
	end
	if #pieces > 0 then
		table.sort(pieces)
		warn("StageService: not built yet, skipped: " .. table.concat(pieces, ", "))
	end
end

local function formatWhole(value: number): string
	local digits = string.format("%d", math.floor(value))
	local sign = ""
	if string.sub(digits, 1, 1) == "-" then
		sign = "-"
		digits = string.sub(digits, 2)
	end
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	if string.sub(grouped, 1, 1) == "," then
		grouped = string.sub(grouped, 2)
	end
	return sign .. grouped
end

local function findLabel(parent: Instance?, name: string): TextLabel?
	local child = if parent then parent:FindFirstChild(name, true) else nil
	if child and child:IsA("TextLabel") then
		return child
	end
	return nil
end

local function childFolder(parent: Instance?, name: string): Folder?
	local child = if parent then parent:FindFirstChild(name) else nil
	if child and child:IsA("Folder") then
		return child
	end
	return nil
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

-- The part that carries the WeightTag, the light and the particles.
local function bodyPart(model: Model): BasePart?
	local body = model:FindFirstChild(NAME.Body)
	if body == nil then
		return nil
	end
	if body:IsA("BasePart") then
		return body
	end
	if body:IsA("Model") and body.PrimaryPart then
		return body.PrimaryPart
	end
	local first = body:FindFirstChildWhichIsA("BasePart", true)
	if first and first:IsA("BasePart") then
		return first
	end
	return nil
end

-- The scale show's mutation FX -------------------------------------------------------------------

-- The mutation's ReplicatedStorage.Assets.Fx template (an Attachment of emitters), or nil.
local function fxTemplate(key: string): Attachment?
	local assets = ReplicatedStorage:FindFirstChild(NAME.Assets)
	local folder = if assets then assets:FindFirstChild(NAME.Fx) else nil
	local template = if folder then folder:FindFirstChild(key) else nil
	if template and template:IsA("Attachment") then
		return template
	end
	return nil
end

-- Every emitter under root on at its template's continuous Rate, all of them together at most
-- Visual.ShowFxMaxRate particles per second.
local function enableEmitters(root: Instance)
	local emitters: { ParticleEmitter } = {}
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("ParticleEmitter") then
			table.insert(emitters, descendant)
		end
	end
	if #emitters == 0 then
		return
	end
	local share = Visual.ShowFxMaxRate / #emitters
	for _, emitter in emitters do
		emitter.Rate = math.min(emitter.Rate, share)
		emitter.Enabled = true
	end
end

-- v1's particle look (Content.ParticleStyles), used only when the mutation's Fx template is missing.
local function addFallbackParticles(body: BasePart, mutation: Mutation)
	local style = Content.ParticleStyles[mutation.particles]
	if style == nil then
		return
	end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = NAME.MutationParticles
	emitter.Color = ColorSequence.new(Color3.fromHex(style.colorHex))
	emitter.Rate = math.min(style.rate, Visual.ShowFxMaxRate)
	emitter.Lifetime = NumberRange.new(style.lifetime)
	emitter.Speed = NumberRange.new(style.speed)
	emitter.Size = NumberSequence.new(style.sizeStuds)
	emitter.LightEmission = style.lightEmission
	emitter.SpreadAngle = Vector2.new(style.spreadDegrees, style.spreadDegrees)
	emitter.Parent = body
end

-- The scale show's mutation FX: v1's light (Moonlit, Jack-o'-Lantern) and a clone of the mutation's
-- Assets.Fx template on the body, its authored offset scaled with the model.
local function addMutationEffects(model: Model, mutation: Mutation, scale: number)
	local body = bodyPart(model)
	if body == nil then
		return
	end
	local lightHex = mutation.lightHex
	if lightHex then
		local light = Instance.new("PointLight")
		light.Name = NAME.MutationLight
		light.Color = Color3.fromHex(lightHex)
		light.Range = Visual.MutationLightRange
		light.Brightness = Visual.MutationLightBrightness
		light.Parent = body
	end
	local template = fxTemplate(mutation.fxKey)
	if template == nil then
		warnOnce(
			NAME.Fx .. mutation.fxKey,
			"ReplicatedStorage.Assets.Fx."
				.. mutation.fxKey
				.. " is missing; a "
				.. mutation.id
				.. " weigh uses its ParticleStyles look"
		)
		addFallbackParticles(body, mutation)
		return
	end
	local fx = template:Clone() :: Attachment
	fx.Name = NAME.MutationParticles
	fx.Position = fx.Position * scale
	enableEmitters(fx)
	fx.Parent = body
end

-- The display, the Records Board, the shouts, the scale ------------------------------------------

local function kindName(cropId: string, mutationId: string): string
	local crop = Content.CropById[cropId]
	local cropName = if crop then crop.displayName else cropId
	local mutation = Content.MutationById[mutationId]
	if mutation then
		return mutation.displayName .. " " .. cropName
	end
	return cropName
end

local function refreshBoard()
	for rank = 1, Balance.Records.BoardSize do
		local row = _boardRows[rank]
		if row then
			local entry = _board[rank]
			row.Text = if entry
				then string.format(
					Text.BoardRow,
					rank,
					entry.name,
					formatWhole(entry.lbs),
					kindName(entry.cropId, entry.mutationId)
				)
				else Text.BoardEmptyRow
		end
	end
end

-- The server's top BoardSize harvests, one row per player (their heaviest weighed here).
local function considerBoard(player: Player, crop: Crop, mutation: Mutation?, lbs: number)
	local mutationId = if mutation then mutation.id else ""
	local existing: BoardEntry? = nil
	for _, entry in _board do
		if entry.userId == player.UserId then
			existing = entry
		end
	end
	if existing then
		if lbs <= existing.lbs then
			return
		end
		existing.lbs = lbs
		existing.cropId = crop.id
		existing.mutationId = mutationId
		existing.name = player.DisplayName
	else
		table.insert(_board, {
			userId = player.UserId,
			name = player.DisplayName,
			lbs = lbs,
			cropId = crop.id,
			mutationId = mutationId,
		})
	end
	table.sort(_board, function(a: BoardEntry, b: BoardEntry): boolean
		if a.lbs ~= b.lbs then
			return a.lbs > b.lbs
		end
		return a.userId < b.userId
	end)
	while #_board > Balance.Records.BoardSize do
		table.remove(_board)
	end
	refreshBoard()
end

local function runShouts()
	while #_shoutQueue > 0 do
		local waitSeconds = _lastShoutAt + Balance.Shouts.MinGapSeconds - os.clock()
		if waitSeconds > 0 then
			task.wait(waitSeconds)
		end
		local shout = table.remove(_shoutQueue, 1)
		if shout then
			_lastShoutAt = os.clock()
			local messageIndex = Content.MessageIndex[shout.messageId]
			if messageIndex then
				Remotes.Ui_Notify:FireAllClients(
					messageIndex,
					shout.cropIndex,
					shout.lbs,
					0,
					shout.mutationIndex,
					shout.name
				)
			end
		end
	end
	_shoutRunning = false
end

-- At most QueueSize shouts wait; extras are dropped. Shouts go out at least MinGapSeconds apart.
local function queueShout(shout: Shout)
	if #_shoutQueue >= Balance.Shouts.QueueSize then
		return
	end
	table.insert(_shoutQueue, shout)
	if not _shoutRunning then
		_shoutRunning = true
		task.spawn(runShouts)
	end
end

-- The shout of a harvest, the most notable rule first: a new server record of RecordMinLbs or more,
-- any Moonlit, any mutation on a shoutOnMutation crop (never the guaranteed Golden), any harvest of
-- HeavyLbs or more. Pure: the server record to beat is an argument; nil when nothing is shouted.
local function pickShout(
	crop: Crop,
	mutation: Mutation?,
	guaranteed: boolean,
	lbs: number,
	serverRecordLbs: number
): string?
	local shouts = Balance.Shouts
	if lbs >= shouts.RecordMinLbs and lbs > serverRecordLbs then
		return MESSAGE.ShoutRecord
	elseif mutation and mutation.id == shouts.MoonlitMutationId then
		return MESSAGE.ShoutMoonlit
	elseif mutation and not guaranteed and crop.shoutOnMutation then
		return MESSAGE.ShoutMutation
	elseif lbs >= shouts.HeavyLbs then
		return MESSAGE.ShoutHeavy
	end
	return nil
end

local function writeDisplay(name: string, kind: string, weight: string)
	setText(_displayName, name)
	setText(_displayKind, kind)
	setText(_displayWeight, weight)
end

-- The idle display: the server's top board row under DisplayIdleTitle, or DisplayIdleEmpty.
local function writeIdleDisplay()
	local top = _board[1]
	if top then
		writeDisplay(
			Text.DisplayIdleTitle,
			string.format(Text.DisplayIdleHolder, top.name, kindName(top.cropId, top.mutationId)),
			string.format(Text.WeightLbs, formatWhole(top.lbs))
		)
	else
		writeDisplay(Text.DisplayIdleTitle, Text.DisplayIdleEmpty, "")
	end
end

-- DisplayIdleAfterSeconds after the last weigh (or seconds after the weigh-off line), the display goes
-- idle (it is never stale). Every call takes a new token, so only the newest line goes idle.
local function scheduleIdleDisplay(seconds: number?)
	_displayToken += 1
	local token = _displayToken
	task.delay(seconds or Visual.DisplayIdleAfterSeconds, function()
		if _displayToken == token then
			writeIdleDisplay()
		end
	end)
end

-- The platform's top centre, facing away from the display (towards the plaza).
local function landingCFrame(platform: BasePart): CFrame
	local top = platform.Position + Vector3.new(0, platform.Size.Y / 2, 0)
	local display = _display
	if display then
		local away = Vector3.new(top.X - display.Position.X, 0, top.Z - display.Position.Z)
		if away.Magnitude >= MIN_LOOK_DISTANCE then
			return CFrame.lookAt(top, top + away)
		end
	end
	return CFrame.new(top)
end

local function endShow(token: number)
	local show = _show
	if show and show.token == token then
		_show = nil
		show.model:Destroy()
	end
end

-- The flight to the scale: FlightSeconds on a 4a(1 - a) arc PumpkinLook.flightArcStuds high, by
-- the flight's flat span (Drop 3), the rule the owner's copy flies by too.
local function fly(model: Model, token: number)
	local platform = _platform
	if platform == nil then
		return
	end
	local start = model:GetPivot()
	local landing = landingCFrame(platform)
	local offset = landing.Position - start.Position
	local arc = PumpkinLook.flightArcStuds(Vector3.new(offset.X, 0, offset.Z).Magnitude)
	local elapsed = 0
	while elapsed < Visual.FlightSeconds do
		elapsed += RunService.Heartbeat:Wait()
		if model.Parent == nil or _showToken ~= token then
			return
		end
		local alpha = math.min(elapsed / Visual.FlightSeconds, 1)
		local lift = ARC_SHAPE * alpha * (1 - alpha) * arc
		model:PivotTo(start:Lerp(landing, alpha) + Vector3.new(0, lift, 0))
	end
	if model.Parent ~= nil and _showToken == token then
		model:PivotTo(landing)
	end
end

-- One weigh at a time: the harvested model, in its look and mutation FX from the lift (no reveal),
-- flies to the scale, sits there ScaleShowSeconds and is removed. Its weight tag is off; its
-- attributes let every client play the landing at LandAt. The display shows the weigh, then goes idle.
function StageService.startShow(
	player: Player,
	model: Model?,
	tag: TagParts?,
	crop: Crop,
	mutation: Mutation?,
	lbs: number,
	scale: number
)
	local previous = _show
	if previous then
		_show = nil
		previous.model:Destroy()
	end
	local mutationId = if mutation then mutation.id else ""
	writeDisplay(
		player.DisplayName,
		kindName(crop.id, mutationId),
		string.format(Text.WeightLbs, formatWhole(lbs))
	)
	scheduleIdleDisplay()
	local folder = _scaleShowFolder
	if model == nil or folder == nil then
		return
	end
	PumpkinLook.apply(model, crop, mutation)
	if mutation then
		addMutationEffects(model, mutation, scale)
	end
	local parts = tag
	if parts then
		parts.tag.Enabled = false
	end
	PumpkinLook.setRosette(model, lbs)
	model.Name = string.format(SHOW_NAME_FORMAT, player.UserId)
	model:SetAttribute(Attr.OwnerUserId, player.UserId)
	model:SetAttribute(Attr.CropIndex, Content.CropIndex[crop.id])
	model:SetAttribute(
		Attr.MutationIndex,
		if mutation then Content.MutationIndex[mutation.id] else NO_INDEX
	)
	model:SetAttribute(Attr.Lbs, lbs)
	model:SetAttribute(Attr.LandAt, workspace:GetServerTimeNow() + Visual.FlightSeconds)
	model.Parent = folder
	_showToken += 1
	local token = _showToken
	_show = { model = model, userId = player.UserId, token = token }
	task.spawn(fly, model, token)
	task.delay(Visual.FlightSeconds + Visual.ScaleShowSeconds, endShow, token)
end

-- The API for GardenService ----------------------------------------------------------------------

-- The shout of a harvest against the server record now (pickShout's v1 rule). GardenService sends
-- FairRecord to the grower when it is ShoutRecord.
function StageService.pickShout(
	crop: Crop,
	mutation: Mutation?,
	guaranteed: boolean,
	lbs: number
): string?
	return pickShout(crop, mutation, guaranteed, lbs, _serverRecordLbs)
end

-- After the harvest group: the board, then the server record, then the shout (v1's order).
function StageService.recordWeigh(
	player: Player,
	crop: Crop,
	mutation: Mutation?,
	lbs: number,
	shoutId: string?
)
	considerBoard(player, crop, mutation, lbs)
	_serverRecordLbs = math.max(_serverRecordLbs, lbs)
	if shoutId then
		queueShout({
			messageId = shoutId,
			cropIndex = Content.CropIndex[crop.id],
			lbs = lbs,
			mutationIndex = if mutation then Content.MutationIndex[mutation.id] else NO_INDEX,
			name = player.DisplayName,
		})
	end
end

-- Leave (GardenService.clear, before the patch is released): the player's scale show goes.
function StageService.clear(player: Player)
	local show = _show
	if show and show.userId == player.UserId then
		_show = nil
		show.model:Destroy()
	end
end

-- The API for ContestService ---------------------------------------------------------------------

-- The weigh-off (ContestService, at a boundary with an entrant): DisplayWeighOff on the name line,
-- the kind and weight lines empty, then idle after seconds through the same token rule as a weigh
-- (a weigh during it replaces it, as any weigh does). While a scale show is active (a pumpkin still
-- on the scale) it does nothing for that ceremony and is never deferred: the weigh-in keeps its
-- line, and the podium carries the weigh-off (architecture-v2-drop2, Game Master decision 12).
function StageService.showWeighOff(seconds: number)
	if _show ~= nil then
		return
	end
	writeDisplay(Text.DisplayWeighOff, "", "")
	scheduleIdleDisplay(seconds)
end

-- Init -------------------------------------------------------------------------------------------

local function checkConfig()
	for _, messageId in MESSAGE do
		assert(
			Content.MessageIndex[messageId] ~= nil,
			"StageService: Content.Messages has no " .. messageId
		)
	end
	assert(
		Content.MutationById[Balance.Shouts.MoonlitMutationId] ~= nil,
		"StageService: Shouts.MoonlitMutationId is not a mutation"
	)
end

-- Workspace.Runtime.ScaleShow, where the weighed pumpkins sit (Main makes it before init).
local function resolveScaleShow()
	local runtime = workspace:FindFirstChild(NAME.Runtime)
	_scaleShowFolder = childFolder(runtime, NAME.ScaleShow)
	assert(
		_scaleShowFolder,
		"StageService: Workspace.Runtime.ScaleShow is missing (Main makes it before init)"
	)
end

local function resolveHub()
	local map = workspace:FindFirstChild(NAME.Map)
	local platform = if map then map:FindFirstChild(NAME.ScalePlatform, true) else nil
	if platform == nil or not platform:IsA("BasePart") then
		error("StageService: Workspace.Map has no ScalePlatform")
	end
	_platform = platform :: BasePart
	local display = if map then map:FindFirstChild(NAME.ScaleDisplay, true) else nil
	if display and display:IsA("BasePart") then
		_display = display
		local gui = display:FindFirstChild(NAME.DisplayGui)
		_displayName = findLabel(gui, NAME.NameLabel)
		_displayKind = findLabel(gui, NAME.KindLabel)
		_displayWeight = findLabel(gui, NAME.WeightLabel)
	end
	if _displayName == nil or _displayWeight == nil then
		warn("StageService: ScaleDisplay.DisplayGui labels are missing; the weigh shows no text")
	end
	if _displayKind == nil then
		noteMissing(NAME.DisplayGui .. "." .. NAME.KindLabel)
	end
	local boardFace = if map then map:FindFirstChild(NAME.BoardFace, true) else nil
	local boardGui = if boardFace then boardFace:FindFirstChild(NAME.BoardGui) else nil
	_boardTitle = findLabel(boardGui, NAME.BoardTitle)
	if _boardTitle == nil then
		noteMissing(NAME.BoardGui .. "." .. NAME.BoardTitle)
	end
	for rank = 1, Balance.Records.BoardSize do
		local row = findLabel(boardGui, NAME.BoardRowPrefix .. rank)
		if row then
			_boardRows[rank] = row
		else
			warn("StageService: RecordsBoard.BoardFace.BoardGui has no Row" .. rank)
		end
	end
	local stall = if map then map:FindFirstChild(NAME.SeedStall, true) else nil
	local stallSign = if stall then stall:FindFirstChild(NAME.StallSign) else nil
	_stallLabel = findLabel(stallSign, NAME.StallLabel)
	if _stallLabel == nil then
		noteMissing(NAME.StallSign .. "." .. NAME.StallLabel)
	end
end

-- The stall sign and the Records Board title, then (architecture-v2-drop3 C4) the arch title, the
-- board's sub-line and the four signpost words, each found by its exact path under Workspace.Map
-- (never a name search) and quietly skipped while it is not built (the Drop 2 layout has none).
local function writeStaticSigns()
	setText(_stallLabel, Text.StallSign)
	setText(_boardTitle, Text.BoardTitle)
	local function childAt(root: Instance?, path: { string }): Instance?
		local node = root
		for _, name in path do
			node = if node then node:FindFirstChild(name) else nil
		end
		return node
	end
	local function writeAt(root: Instance?, path: { string }, text: string)
		local label = childAt(root, path)
		if label and label:IsA("TextLabel") then
			setText(label, text)
		end
	end
	local map = workspace:FindFirstChild(NAME.Map)
	local sign = { NAME.FairPaths, NAME.FairArch, NAME.SignBoard, NAME.SignGui, NAME.TitleLabel }
	writeAt(map, sign, Text.ArchTitle)
	local sub = { NAME.Hub, NAME.RecordsBoard, NAME.BoardFace, NAME.BoardGui, NAME.SubLabel }
	writeAt(map, sub, Text.BoardSubtitle)
	local signpost = childAt(map, { NAME.Hub, NAME.Signpost })
	local words = {
		{ board = NAME.SignpostStall, text = Text.SignpostStall },
		{ board = NAME.SignpostStage, text = Text.SignpostStage },
		{ board = NAME.SignpostPatches, text = Text.SignpostPatches },
		{ board = NAME.SignpostRecords, text = Text.SignpostRecords },
	}
	for _, word in words do
		for _, face in { NAME.FrontGui, NAME.BackGui } do
			writeAt(signpost, { word.board, face, NAME.WordLabel }, word.text)
		end
	end
end

-- The podium's static title (architecture-v2-drop2 C1), found by its exact path
-- Workspace.Map.Hub.Podium.TitleBoard.TitleGui.TitleLabel (never a name search) and written once.
-- Quietly skipped until the experience-designer builds TitleGui.
local function writePodiumTitle()
	local path =
		{ NAME.Map, NAME.Hub, NAME.Podium, NAME.TitleBoard, NAME.TitleGui, NAME.TitleLabel }
	local node: Instance? = workspace
	for _, name in path do
		node = if node then node:FindFirstChild(name) else nil
	end
	if node and node:IsA("TextLabel") then
		setText(node, Text.PodiumTitle)
	end
end

-- Checks its config, finds the ScaleShow folder, the scale, the display, the board and the stall
-- sign, then writes the static signs (and the podium title), the board and the idle display. Main
-- runs it after PlayerData.init and before GardenService.init.
function StageService.init()
	if _initialized then
		return
	end
	_initialized = true
	checkConfig()
	resolveScaleShow()
	resolveHub()
	warnMissingPieces()
	writeStaticSigns()
	writePodiumTitle()
	refreshBoard()
	writeIdleDisplay()
end

return table.freeze(StageService)
