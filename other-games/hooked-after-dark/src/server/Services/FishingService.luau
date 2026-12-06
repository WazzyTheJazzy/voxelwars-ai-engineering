--[[
	FishingService — the core loop, fully server-authoritative.

	Flow:
	  client  Cast:FireServer()
	  server  validates (alive, rod equipped, on dock, facing water, bag not full, cooldown)
	          ROLLS THE FISH NOW (client never decides what it catches)
	          spawns a bobber, waits a random bite time
	  server  Bite:FireClient(token, tier, zoneSize)
	  client  plays the reel minigame
	  client  Reel:FireServer(token, success, usedAuto)
	  server  checks token + timing (can't be faster than MIN_REEL_TIME), grants the fish

	Note: an exploiter can still always send success=true. That's equivalent to the Auto-Reel
	perk, and the timing check means they can't catch faster than a legit perfect player.
]]

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FishData = require(Shared.FishData)
local Formulas = require(Shared.Formulas)
local Assets = require(Shared.Assets)
local DropLogic = require(Shared.DropLogic)
local FishPose = require(Shared.FishPose)
local TweenService = game:GetService("TweenService")
local Remotes = require(Shared.Remotes)

local DataService = require(script.Parent.DataService)
local WorldClock = require(script.Parent.WorldClock)
local WorldBuilder = require(script.Parent.WorldBuilder)
local Util = require(script.Parent.Util)
local QuestService = require(script.Parent.QuestService)

local FishingService = {}

type CastState = {
	token: number,
	mode: string, -- "pool" (waterfall ledge, reel bar) | "drop" (the sinkhole, dodge climb)
	fishId: string,
	kg: number,
	night: boolean,
	deep: boolean,
	tutorial: boolean,
	phase: string, -- "wait" | "bite" | "drop"
	biteAt: number,
	bobber: BasePart,
	mutationMult: number,
	rainbowMult: number,
	climbStart: number,
	climbTime: number,
	mutation: string?, -- decided when the fish bites, so the glow shows on the line
}

local rng = Random.new()
local states: { [Player]: CastState } = {}
local nextToken = 0

---------------------------------------------------------------------------
-- helpers
---------------------------------------------------------------------------
local function isLuckBoosted(): boolean
	local untilTime = ReplicatedStorage:GetAttribute("LuckBoostUntil") or 0
	return os.time() < untilTime
end

local function isFrenzy(): boolean
	return os.time() < (ReplicatedStorage:GetAttribute("FrenzyUntil") or 0)
end



-- Standing on the ring dock around the sinkhole?
function FishingService.onRing(position: Vector3): boolean
	local hole = Config.SINKHOLE_CENTER
	local flat = Vector2.new(position.X - hole.X, position.Z - hole.Z).Magnitude
	return flat >= Config.HOLE_RADIUS - 1 and flat <= Config.RING_OUTER + 1 and position.Y >= Config.DOCK_TOP - 1 and position.Y <= Config.DOCK_TOP + 10
end

-- Which waterfall ledge (index) is this position standing on, if any?
function FishingService.ledgeAt(position: Vector3): number?
	for _, ledge in WorldBuilder.Info.ledges do
		local rel = ledge.cframe:PointToObjectSpace(position)
		local dy = position.Y - ledge.top
		if math.abs(rel.X) <= ledge.size.X / 2 + 1 and math.abs(rel.Z) <= ledge.size.Z / 2 + 1 and dy >= -1 and dy <= 9 then
			return ledge.index
		end
	end
	return nil
end


local function getRodTool(player: Player): Tool?
	local character = player.Character
	local tool = character and character:FindFirstChild("Rod")
	if tool and tool:IsA("Tool") then
		return tool
	end
	return nil
end

local function makeBobber(player: Player, position: Vector3): BasePart
	local bobber = Instance.new("Part")
	bobber.Name = player.Name .. "_Bobber"
	bobber.Shape = Enum.PartType.Ball
	bobber.Size = Vector3.one * 0.7
	bobber.Color = Color3.fromRGB(230, 50, 50)
	bobber.Material = Enum.Material.SmoothPlastic
	bobber.Anchored = true
	bobber.CanCollide = false
	bobber.CanQuery = false
	bobber.Position = position + Vector3.new(0, 0.2, 0)
	local attachment = Instance.new("Attachment")
	attachment.Parent = bobber

	local tool = getRodTool(player)
	local handle = tool and tool:FindFirstChild("Handle")
	local tip = handle and handle:FindFirstChild("Tip")
	if tip and tip:IsA("Attachment") then
		local line = Instance.new("Beam")
		line.Attachment0 = tip
		line.Attachment1 = attachment
		line.Width0 = 0.06
		line.Width1 = 0.06
		line.Color = ColorSequence.new(Color3.fromRGB(240, 240, 240))
		line.FaceCamera = true
		line.CurveSize0 = -2
		line.Segments = 12
		line.LightInfluence = 0.5
		line.Parent = bobber
	end
	bobber.Parent = workspace
	return bobber
end

function FishingService.cancel(player: Player)
	local s = states[player]
	if s then
		if s.bobber then
			s.bobber:Destroy()
		end
		states[player] = nil
	end
end

function FishingService.isBusy(player: Player): boolean
	return states[player] ~= nil
end

-- Re-colour the rod tool to match the equipped rod tier.
function FishingService.updateRodLook(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	local color = (Config.Rods[data.rod] or Config.Rods[1]).color
	local assetName = Assets.rodName(data.rod)
	for _, container in { player:FindFirstChildOfClass("Backpack"), player.Character } do
		local tool = container and container:FindFirstChild("Rod")
		local handle = tool and tool:FindFirstChild("Handle")
		if tool and handle and handle:IsA("BasePart") then
			handle.Color = color
			handle.Material = if data.rod >= 5 then Enum.Material.Neon else Enum.Material.Wood
			-- Blender rod mesh welded onto the (then invisible) handle. Asset tip = its front (-Z);
			-- the handle's tip is +Z, hence the 180° turn.
			local old = tool:FindFirstChild("RodMesh")
			if old then
				old:Destroy()
			end
			local visual = Assets.spawn(assetName, handle.CFrame * CFrame.Angles(0, math.pi, 0), { size = 7, axis = "Z", anchored = false })
			if visual and visual.PrimaryPart then
				local mesh = visual.PrimaryPart
				mesh.Name = "RodMesh"
				mesh.Massless = true
				mesh.CanCollide = false
				mesh.Parent = tool
				visual:Destroy()
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = handle
				weld.Part1 = mesh
				weld.Parent = mesh
				handle.Transparency = 1
				local reel = tool:FindFirstChild("Reel")
				if reel and reel:IsA("BasePart") then
					reel.Transparency = 1
				end
			end
		end
	end
end

---------------------------------------------------------------------------
-- remote handlers
---------------------------------------------------------------------------
local function onCast(player: Player)
	-- Every early exit answers CastFailed so the client never sits on "Casting…".
	-- An empty message = silent reset (no toast).
	local function fail(msg: string)
		Remotes.CastFailed:FireClient(player, msg)
	end
	-- Anti-spam only (casts can't overlap anyway). Kept short so a rejected cast (wrong spot)
	-- doesn't swallow the player's next click.
	if not Util.allow(player, "Cast", Config.CAST_SPAM_INTERVAL) then
		fail("")
		return
	end
	local data = DataService.get(player)
	if not data then
		fail("")
		return
	end
	if states[player] then
		return -- already fishing: ignore extra clicks (never disturb the cast in progress)
	end
	local root = Util.getRoot(player)
	if not root or not getRodTool(player) then
		fail("")
		return
	end

	local ledgeIndex = FishingService.ledgeAt(root.Position)
	local onRing = FishingService.onRing(root.Position)
	if not ledgeIndex and not onRing then
		fail("Go to THE DROP at the end of the pier — or fish a waterfall pool!")
		return
	end
	local capacity = Formulas.capacity(data.bagLevel, player:GetAttribute("Pass_BiggerBag") == true)
	if #data.bag >= capacity then
		fail("Your bag is full! Display fish in your aquarium or sell at the 💰 Fish Market.")
		return
	end

	local night = WorldClock.isNight()
	local rod = Config.Rods[data.rod] or Config.Rods[1]
	local tutorial = data.stats.caught == 0
	local luck = Formulas.luck(data.rod, isLuckBoosted()) * (if isFrenzy() then Config.FRENZY_LUCK_MULT else 1)
	nextToken += 1
	local token = nextToken

	if ledgeIndex then
		-------------------------------------------------------------------
		-- WATERFALL POOL: short cast, reel-bar minigame, boosted mutations
		-------------------------------------------------------------------
		local ledge = Config.Ledges[ledgeIndex]
		local info = WorldBuilder.Info.ledges[ledgeIndex]
		local speciesDepth = Config.Zones[ledge.species].from
		local fishId = if tutorial then Config.TUTORIAL_FISH else FishData.roll(luck, night, speciesDepth, rng)
		local biteTime = if tutorial then Config.TUTORIAL_BITE_TIME else rng:NextNumber(Config.BITE_TIME_MIN, Config.BITE_TIME_MAX) * rod.biteMult
		if not tutorial and data.goldenBait > 0 then
			data.goldenBait -= 1
			biteTime *= Config.GOLDEN_BAIT_BITE_MULT
		end
		states[player] = {
			token = token,
			mode = "pool",
			fishId = fishId,
			kg = FishData.rollKg(fishId, rng),
			night = night,
			deep = ledge.species >= 2,
			tutorial = tutorial,
			phase = "wait",
			biteAt = 0,
			bobber = makeBobber(player, info.pool.Position),
			mutationMult = ledge.mutation,
			rainbowMult = ledge.rainbow,
			climbStart = 0,
			climbTime = 0,
			mutation = if tutorial then nil else Formulas.rollMutation(night, rng, ledge.mutation, ledge.rainbow),
		}
		Util.funnel(player, data, 2)
		DataService.push(player)
		Remotes.CastStarted:FireClient(player, token, info.pool.Position, speciesDepth, ledge.name)
		task.delay(biteTime, function()
			local s = states[player]
			if not s or s.token ~= token or s.phase ~= "wait" then
				return
			end
			s.phase = "bite"
			s.biteAt = os.clock()
			if s.bobber then
				s.bobber.Position -= Vector3.new(0, 0.3, 0)
			end
			local tier = if tutorial then Config.TUTORIAL_REEL_TIER else FishData.byId[s.fishId].tier
			local zone = if tutorial then math.max(rod.zone, Config.TUTORIAL_REEL_ZONE) else rod.zone
			Remotes.Bite:FireClient(player, token, tier, zone, { fishId = s.fishId, mutation = s.mutation, kg = s.kg, pool = info.pool.Position })
			task.delay(Config.REEL_TIMEOUT, function()
				local s2 = states[player]
				if s2 and s2.token == token then
					FishingService.cancel(player)
					Remotes.Escaped:FireClient(player)
				end
			end)
		end)
		return
	end

	-------------------------------------------------------------------
	-- THE DROP: the lure sinks to your line depth, a fish bites, then you
	-- dodge hazards on the way up (client minigame; the server owns timing)
	-------------------------------------------------------------------
	local depth = Formulas.castDistance(data.power)
	if tutorial then
		depth = math.min(depth, 40)
	end
	local fishId = if tutorial then Config.TUTORIAL_FISH else FishData.roll(luck, night, depth, rng)
	local tier = FishData.byId[fishId].tier
	local descend = DropLogic.descendTime(depth)
	local bite = if tutorial then 1 else rng:NextNumber(Config.DROP_BITE_MIN, Config.DROP_BITE_MAX) * rod.biteMult
	if not tutorial and data.goldenBait > 0 then
		data.goldenBait -= 1
		bite *= Config.GOLDEN_BAIT_BITE_MULT
	end
	local climb = DropLogic.climbTime(depth)
	local seed = rng:NextInteger(1, 2 ^ 30)
	local hazards = if tutorial then {} else DropLogic.hazards(depth, tier, night, seed)
	local hole = Config.SINKHOLE_CENTER
	local lure = makeBobber(player, Vector3.new(hole.X + rng:NextNumber(-8, 8), Config.WATER_LEVEL, hole.Z + rng:NextNumber(-8, 8)))
	local now = os.clock()
	states[player] = {
		token = token,
		mode = "drop",
		fishId = fishId,
		kg = FishData.rollKg(fishId, rng),
		night = night,
		deep = depth >= Config.Zones[2].from,
		tutorial = tutorial,
		phase = "drop",
		biteAt = now + descend + bite,
		bobber = lure,
		mutationMult = 1,
		rainbowMult = 1,
		climbStart = now + descend + bite,
		climbTime = climb,
		mutation = if tutorial then nil else Formulas.rollMutation(night, rng),
	}
	-- everyone else sees the lure sink and come back up
	local bottom = lure.Position - Vector3.new(0, depth, 0)
	TweenService:Create(lure, TweenInfo.new(descend, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = bottom }):Play()
	task.delay(descend + bite, function()
		local s = states[player]
		if s and s.token == token and s.bobber then
			TweenService:Create(s.bobber, TweenInfo.new(climb, Enum.EasingStyle.Linear), { Position = bottom + Vector3.new(0, depth, 0) }):Play()
		end
	end)
	task.delay(descend + bite + climb + 20, function()
		local s = states[player]
		if s and s.token == token then
			FishingService.cancel(player)
			Remotes.Escaped:FireClient(player)
		end
	end)
	Util.funnel(player, data, 2)
	DataService.push(player)
	Remotes.DropStart:FireClient(player, {
		token = token,
		depth = depth,
		descend = descend,
		bite = bite,
		climb = climb,
		hazards = hazards,
		tier = tier,
		hearts = Config.DROP_HEARTS,
		light = rod.light or 0,
		tutorial = tutorial,
		fishId = fishId,
		mutation = states[player].mutation,
		kg = states[player].kg,
	})
end

local finishCatch

local function onReel(player: Player, token: any, success: any, usedAuto: any)
	if typeof(token) ~= "number" or typeof(success) ~= "boolean" then
		return
	end
	local s = states[player]
	if not s or s.token ~= token or s.phase ~= "bite" or s.mode ~= "pool" then
		return
	end
	if os.clock() - s.biteAt < Config.MIN_REEL_TIME then
		success = false -- impossible speed: treat as a miss
	end
	finishCatch(player, s, success, usedAuto)
end

-- Hold the catch up over your head for a few seconds — everyone on the server sees it.
function FishingService.holdUp(player: Player, fishId: string, mutation: string?)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return
	end
	local old = character:FindFirstChild("HeldFish")
	if old then
		old:Destroy()
	end
	-- held level above the head, side-on to everyone around (nose toward the player's right),
	-- back up, nose tipped up a little — never upside down (shared/FishPose)
	local pose = CFrame.new((head.CFrame * CFrame.new(0, 3.2, 0)).Position) * FishPose.orient(head.CFrame.RightVector, math.rad(15))
	local model = Assets.fish(fishId, 3.5, pose, mutation)
	model.Name = "HeldFish"
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true -- doesn't weigh the character down
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = head
			weld.Part1 = d
			weld.Parent = d
		end
	end
	model.Parent = character
	-- welded into the character's assembly, which the player's client simulates. Make that explicit
	-- so the held fish never lags behind a moving player (no-op if Roblox already assigned it).
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") and root:CanSetNetworkOwnership() then
		pcall(function()
			root:SetNetworkOwner(player)
		end)
	end
	task.delay(Config.HELD_FISH_SECONDS, function()
		if model.Parent then
			model:Destroy()
		end
	end)
end

-- The Drop result: success can't arrive before the climb could physically be over.
local function onDropResult(player: Player, token: any, success: any, usedAuto: any)
	if typeof(token) ~= "number" or typeof(success) ~= "boolean" then
		return
	end
	local s = states[player]
	if not s or s.token ~= token or s.mode ~= "drop" then
		return
	end
	if success and os.clock() < s.climbStart + s.climbTime * 0.85 then
		success = false -- finished faster than the climb takes: not legit
	end
	finishCatch(player, s, success, usedAuto)
end

function finishCatch(player: Player, s: CastState, success: boolean, usedAuto: any)
	local data = DataService.get(player)
	if not data then
		return
	end
	if usedAuto == true then
		local hasPass = player:GetAttribute("Pass_AutoReel") == true
		if not (hasPass or data.rebirths >= 1) then
			success = false
		else
			success = rng:NextNumber() < (if hasPass then Config.AUTO_REEL_PASS_CHANCE else Config.AUTO_REEL_FREE_CHANCE)
		end
	end

	local fishId, kg, night, deep, tutorial = s.fishId, s.kg, s.night, s.deep, s.tutorial
	FishingService.cancel(player)

	if not success then
		Remotes.Escaped:FireClient(player)
		return
	end

	local capacity = Formulas.capacity(data.bagLevel, player:GetAttribute("Pass_BiggerBag") == true)
	if #data.bag >= capacity then
		Remotes.Escaped:FireClient(player)
		return
	end

	local fish = FishData.byId[fishId]
	local mutation = if tutorial then nil else s.mutation
	local entry = data.index[fishId]
	local isNew = entry == nil
	local isRecord = false
	local newMutation = false
	if isNew then
		entry = { c = 1, kg = kg }
		data.index[fishId] = entry
	else
		entry.c += 1
		if kg > entry.kg then
			entry.kg = kg
			isRecord = true
		end
	end
	if mutation then
		entry.m = entry.m or {}
		newMutation = entry.m[mutation] == nil
		entry.m[mutation] = true
	end
	table.insert(data.bag, { id = fishId, kg = kg, n = night, m = mutation })
	data.stats.caught += 1
	if fish.tier >= 5 then
		data.stats.mythics += 1
	end
	Util.funnel(player, data, 3)

	-- daily quest progress
	QuestService.progress(player, "catch", 1)
	if night then
		QuestService.progress(player, "catchNight", 1)
	end
	if deep then
		QuestService.progress(player, "catchFar", 1)
	end
	if fish.tier >= 3 then
		QuestService.progress(player, "catchRare", 1)
	end
	if isNew then
		QuestService.progress(player, "newIndex", 1)
	end
	DataService.push(player)

	local mult = Formulas.moneyMult(data.rebirths, player:GetAttribute("Pass_DoubleMoney") == true)
	FishingService.holdUp(player, fishId, mutation)
	Remotes.Caught:FireClient(player, {
		id = fishId,
		kg = kg,
		night = night,
		isNew = isNew,
		isRecord = isRecord,
		mutation = mutation,
		newMutation = newMutation,
		value = Formulas.sellValue(fishId, kg, night, mult, mutation),
		income = Formulas.fishIncome(fishId, kg, night, mutation) * mult,
	})

	local rarity = Config.Rarities[fish.tier]
	local m = Formulas.mutation(mutation)
	if fish.tier >= Config.ANNOUNCE_MIN_TIER or (m and (m.id == "Rainbow" or m.id == "Diamond")) then
		local prefix = if m then m.id:upper() .. " " else ""
		Util.announce(string.format("%s caught a %s%s %s (%.1f kg)!", player.DisplayName, prefix, rarity.name:upper(), fish.name, kg), if m then m.color else rarity.color)
		Util.custom(player, "Catch_" .. rarity.name)
	end
	if m then
		Util.custom(player, "Mutation_" .. m.id)
	end
end

---------------------------------------------------------------------------
-- tools
---------------------------------------------------------------------------
local function giveRod(player: Player, character: Model)
	local template = ServerStorage:WaitForChild("Rod") :: Tool
	local backpack = player:WaitForChild("Backpack")
	if backpack:FindFirstChild("Rod") or character:FindFirstChild("Rod") then
		return
	end
	local tool = template:Clone()
	tool.Unequipped:Connect(function()
		FishingService.cancel(player)
	end)
	tool.Parent = backpack
	FishingService.updateRodLook(player)
	-- auto-equip so a brand-new player can cast immediately (fewer steps = better D1)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	task.wait(0.5)
	if tool.Parent == backpack and humanoid.Health > 0 then
		humanoid:EquipTool(tool)
	end
end

function FishingService.init()
	Remotes.Cast.OnServerEvent:Connect(onCast)
	Remotes.Reel.OnServerEvent:Connect(onReel)
	Remotes.DropResult.OnServerEvent:Connect(onDropResult)
	Remotes.CancelCast.OnServerEvent:Connect(function(player)
		FishingService.cancel(player)
	end)

	DataService.onLoaded(function(player)
		Util.funnel(player, DataService.get(player), 1)
		if player.Character then
			task.spawn(giveRod, player, player.Character)
		end
		player.CharacterAdded:Connect(function(character)
			FishingService.cancel(player)
			giveRod(player, character)
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		FishingService.cancel(player)
	end)
end

return FishingService
