--!strict
--[[
	TrainingService
	===============
	The Training arena's entry, its remotes and its DPS meter (ui/CONTRACT-polish.md). Required only with
	Theme.Polish.Enabled. Everything game-specific is in Modes.Training.

	  Training_Enter ()               the gate's prompt, from the hub only: not in a match, not queued, near the gate.
	                                  Release 4 A2b: queued too while QueueService.TrainWhileQueued() says so
	                                  (Config.Scale.Queue.TrainWhileQueued): he trains while he waits, and the launch
	                                  of his queue takes him out through Training's own leave (scratchpad r4wa2)
	  Training_Give (itemId)          a stack of any item, in the sender's own Training match
	  Training_SetClass (classId)     any class, unowned too, in that match only and never saved
	  Training_ResetDummies ()
	  Training_SetAttacker (on)
	  Training_Stats (total, dps, seconds)  to the arena's owner only, from MatchEvents "Damage"

	Every handler: RateLimiter.Allow first, then type and range, then state. A refusal gets no answer, except the
	two a player has to be told: "Training is full" and a full hotbar. It builds the gate at run time, under
	Workspace.Map.TrainingYard.

	Nothing here keeps a per-arena connection: the gate's prompt and the Damage listener are one each for the whole
	server, and everything an arena holds lives on its match.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BlockCube = require(Shared:WaitForChild("BlockCube"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))

local Services = script.Parent
local Server = Services.Parent
local Participant = require(Server:WaitForChild("Participant"))
local RateLimiter = require(Server:WaitForChild("RateLimiter"))
local BotService = require(Services:WaitForChild("BotService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local MatchService = require(Services:WaitForChild("MatchService"))
local QueueService = require(Services:WaitForChild("QueueService"))
local Mode = require(Server:WaitForChild("Modes"):WaitForChild("Training"))

local TRAINING = Config.Training
local GATE = TRAINING.Gate
local COPY = TRAINING.Copy
local CLASSES = Config.Meta.Classes
local BLOCK = Config.BLOCK
local ENTER = "Training_Enter"
local GIVE = "Training_Give"
local SET_CLASS = "Training_SetClass"
local RESET = "Training_ResetDummies"
local SET_ATTACKER = "Training_SetAttacker"
local STATS = "Training_Stats"
local BOTS_PER_ARENA = #TRAINING.Tiers + 1 -- the row and the fighter

local TrainingService = {}

local noticeRemote = Net.Get("Hud_Notice")
local statsRemote = Net.Get(STATS)
local starting: { [Player]: boolean } = {}
local gatePart: BasePart? = nil
local initialized = false
-- What the handlers did, by remote, for the Studio checks.
local debugRows: { refused: { [string]: { [string]: number } }, accepted: { [string]: number } } =
	{ refused = {}, accepted = {} }

local function refuse(remote: string, reason: string)
	if Config.IsStudio then
		local row = debugRows.refused[remote] or {}
		row[reason] = (row[reason] or 0) + 1
		debugRows.refused[remote] = row
	end
end

local function accept(remote: string)
	if Config.IsStudio then
		debugRows.accepted[remote] = (debugRows.accepted[remote] or 0) + 1
	end
end

-- The sender's own Training match, while it is running.
local function ownMatch(player: Player): any
	local match = MatchService.GetMatch(player)
	if
		match
		and match.Mode.Id == TRAINING.ModeId
		and match.State == "Playing"
		and match.Data.Owner == player
	then
		return match
	end
	return nil
end

function TrainingService.ArenaCount(): number
	local n = 0
	for _, match in MatchService.ListMatches() do
		if match.Mode.Id == TRAINING.ModeId and match.State ~= "Closed" then
			n += 1
		end
	end
	return n
end

-- An arena for `owner`, from the dummies' own pool. Nil when the pool is out or the build failed.
function TrainingService.StartArena(owner: any, source: string): any
	local bots = BotService.AcquireTraining(BOTS_PER_ARENA, TRAINING.ModeId)
	if #bots < BOTS_PER_ARENA then
		return nil
	end
	local list: { any } = { owner }
	for _, bot in bots do
		table.insert(list, bot)
	end
	return MatchService.Start(Mode, list, { Source = source })
end

function TrainingService.Enter(player: Player)
	if not RateLimiter.Allow(player, ENTER) then
		return refuse(ENTER, "rate")
	end
	if player.Parent ~= Players or starting[player] or MatchService.GetMatch(player) then
		return refuse(ENTER, "match")
	end
	if QueueService.GetQueue(player) and not QueueService.TrainWhileQueued() then
		noticeRemote:FireClient(player, COPY.Queued)
		return refuse(ENTER, "queued")
	end
	local root = Participant.Root(player)
	local gate = gatePart
	if
		not root
		or not Participant.Humanoid(player)
		or not gate
		or (root.Position - gate.Position).Magnitude > GATE.PromptRange + GATE.PromptRangeSlack
	then
		return refuse(ENTER, "range")
	end
	if TrainingService.ArenaCount() >= TRAINING.MaxArenas then
		noticeRemote:FireClient(player, COPY.Full)
		return refuse(ENTER, "full")
	end
	starting[player] = true
	local ok, match = pcall(TrainingService.StartArena, player, "training")
	starting[player] = nil
	if not ok then
		warn("[Training] start failed", match)
		-- Start threw after registering the match, and one that never finished starting never closes by itself.
		-- Found by its owner, since a player who left during the start no longer has a match to look up.
		for _, stuck in MatchService.ListMatches() do
			if stuck.Mode.Id == TRAINING.ModeId and stuck.Data.Owner == player then
				MatchService.Close(stuck)
			end
		end
	end
	if not ok or not match then
		noticeRemote:FireClient(player, COPY.Failed)
		return refuse(ENTER, "failed")
	end
	accept(ENTER)
end

function TrainingService.Give(player: Player, itemId: unknown)
	if not RateLimiter.Allow(player, GIVE) then
		return refuse(GIVE, "rate")
	end
	if not RateLimiter.IsId(itemId) then
		return refuse(GIVE, "type")
	end
	local id = itemId :: string
	local item = (Items :: any)[id]
	if type(item) ~= "table" then -- Items also holds the BreakTime function
		return refuse(GIVE, "item")
	end
	local match = ownMatch(player)
	if not match or not match:IsAlive(player) then
		return refuse(GIVE, "state")
	end
	if not InventoryService.CanFit(player, id, 1) then
		noticeRemote:FireClient(player, COPY.HotbarFull)
		return refuse(GIVE, "full")
	end
	InventoryService.Give(player, id, item.MaxStack)
	InventoryService.SelectItem(player, id)
	accept(GIVE)
end

function TrainingService.SetClass(player: Player, classId: unknown)
	if not RateLimiter.Allow(player, SET_CLASS) then
		return refuse(SET_CLASS, "rate")
	end
	if not RateLimiter.IsId(classId) then
		return refuse(SET_CLASS, "type")
	end
	local id = classId :: string
	if not CLASSES.Rows[id] then
		return refuse(SET_CLASS, "class")
	end
	local match = ownMatch(player)
	if not match or not match:IsAlive(player) then
		return refuse(SET_CLASS, "state")
	end
	Mode.SetClass(match, player, id)
	accept(SET_CLASS)
end

local function clearStats(match: any)
	local stats = match.Data.Stats
	stats.Total, stats.StartedAt, stats.LastHit = 0, 0, -math.huge
	Participant.FireClient(statsRemote, match.Data.Owner, 0, 0, 0)
end

function TrainingService.ResetDummies(player: Player)
	if not RateLimiter.Allow(player, RESET) then
		return refuse(RESET, "rate")
	end
	local match = ownMatch(player)
	if not match then
		return refuse(RESET, "state")
	end
	Mode.ResetDummies(match)
	clearStats(match)
	accept(RESET)
end

function TrainingService.SetAttacker(player: Player, on: unknown)
	if not RateLimiter.Allow(player, SET_ATTACKER) then
		return refuse(SET_ATTACKER, "rate")
	end
	if type(on) ~= "boolean" then
		return refuse(SET_ATTACKER, "type")
	end
	local match = ownMatch(player)
	if not match then
		return refuse(SET_ATTACKER, "state")
	end
	Mode.SetAttacker(match, on)
	accept(SET_ATTACKER)
end

-- Damage only the arena's owner dealt, to him only. A hit after DpsIdleSeconds starts the meter over.
local function onDamage(e: { [string]: any })
	local attacker = e.attacker
	local match = if attacker then MatchService.GetMatch(attacker) else nil
	if
		not match
		or match.Mode.Id ~= TRAINING.ModeId
		or match.State ~= "Playing"
		or match.Data.Owner ~= attacker
		or type(e.dealt) ~= "number"
	then
		return
	end
	local stats = match.Data.Stats
	local now = os.clock()
	if now - stats.LastHit > TRAINING.DpsIdleSeconds then
		stats.Total, stats.StartedAt = 0, now
	end
	stats.Total += e.dealt
	stats.LastHit = now
	local seconds = now - stats.StartedAt
	local dps = stats.Total / math.max(seconds, TRAINING.DpsMinSeconds)
	Participant.FireClient(statsRemote, attacker, stats.Total, dps, seconds)
end

-- ─── The gate ──────────────────────────────────────────────────────────────

local function gateBlock(parent: Instance, name: string, blockId: string, at: CFrame)
	local part = BlockCube.Build(blockId, BLOCK, Theme.Voxel3D.Enabled)
	if part then
		part.Name = name
		part.Anchored = true
		part.CFrame = at
		part.Parent = parent
	end
end

local function signFace(sign: BasePart, face: Enum.NormalId)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Sign" .. face.Name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = GATE.SignPixelsPerStud
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Name = "SignText"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = Theme.Fonts.Title.Face
	label.TextScaled = true
	label.TextColor3 = GATE.SignTextColor
	label.TextStrokeTransparency = 0
	label.Text = GATE.SignText
	label.Parent = gui
	gui.Parent = sign
end

-- Where the gate stands: the town's yard across the river while HubDress has laid the town out (Workspace.Map's
-- Layout attribute), else Gate's own row.
local function gatePlace(map: Instance): (Vector3, Vector3)
	local world = Config.Meta.Hub.World :: { [string]: any }?
	local layout = if world then world.Layout else nil
	if layout and map:GetAttribute(layout.AppliedAttribute) == true then
		return layout.TrainingGate.Position, layout.TrainingGate.Facing
	end
	return GATE.Position, GATE.Facing
end

local function buildGate()
	local map = workspace:WaitForChild("Map", Config.Meta.Hub.MapWaitSeconds)
	local yard = map and map:FindFirstChild(GATE.Parent)
	if not map or not yard then
		warn("[Training] no " .. GATE.Parent .. "; no gate")
		return
	end
	local position, facingRow = gatePlace(map)
	local facing = Vector3.new(facingRow.X, 0, facingRow.Z).Unit
	local ground = CFrame.lookAt(position, position + facing)
	local model = Instance.new("Model")
	model.Name = GATE.Name
	for row = 1, GATE.PillarHeight do
		local y = (row - 0.5) * BLOCK
		for _, side in { -1, 1 } do
			local x = side * GATE.PillarOffset * BLOCK
			gateBlock(
				model,
				string.format("Pillar_%d_%d", side, row),
				GATE.PillarBlock,
				ground * CFrame.new(x, y, 0)
			)
		end
	end
	local lintelY = (GATE.PillarHeight + 0.5) * BLOCK
	for column = -GATE.PillarOffset, GATE.PillarOffset do
		gateBlock(
			model,
			"Lintel_" .. column,
			GATE.LintelBlock,
			ground * CFrame.new(column * BLOCK, lintelY, 0)
		)
	end

	local sign = Instance.new("Part")
	sign.Name = "TrainingSign"
	sign.Anchored = true
	sign.Size = GATE.SignSize
	sign.Material = Enum.Material.WoodPlanks
	sign.MaterialVariant = GATE.SignVariant
	sign.Color = GATE.SignColor
	sign.CFrame = ground * CFrame.new(0, (GATE.PillarHeight + 1) * BLOCK + GATE.SignSize.Y / 2, 0)
	signFace(sign, Enum.NormalId.Front)
	signFace(sign, Enum.NormalId.Back)
	sign.Parent = model

	local anchor = Instance.new("Part")
	anchor.Name = "GatePromptAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.CFrame = ground * CFrame.new(0, BLOCK, 0)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = GATE.PromptName
	prompt.ActionText = GATE.PromptAction
	prompt.ObjectText = GATE.PromptObject
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = GATE.PromptRange
	prompt.RequiresLineOfSight = false
	prompt.Parent = anchor
	anchor.Parent = model
	gatePart = anchor
	model.Parent = yard
end

-- ─── Init ──────────────────────────────────────────────────────────────────

-- What the handlers have done, and what is still held per player, for the Studio checks.
function TrainingService.Debug(): { [string]: any }
	local held = 0
	for _ in starting do
		held += 1
	end
	return { refused = debugRows.refused, accepted = debugRows.accepted, starting = held }
end

function TrainingService.ResetDebug()
	debugRows.refused = {}
	debugRows.accepted = {}
end

function TrainingService.Init()
	if initialized then
		return
	end
	initialized = true
	Net.Get(ENTER).OnServerEvent:Connect(TrainingService.Enter)
	Net.Get(GIVE).OnServerEvent:Connect(TrainingService.Give)
	Net.Get(SET_CLASS).OnServerEvent:Connect(TrainingService.SetClass)
	Net.Get(RESET).OnServerEvent:Connect(TrainingService.ResetDummies)
	Net.Get(SET_ATTACKER).OnServerEvent:Connect(TrainingService.SetAttacker)
	MatchEvents.Connect("Damage", onDamage)
	Participant.OnRemoving(function(p)
		if Participant.IsPlayer(p) then
			starting[p] = nil
		end
	end)
	task.spawn(buildGate)
end

return TrainingService
