--[[
	RaidService — THE LURKER RAID. Near the end of every night the Lurker bites EVERY line at once
	and the whole server reels it in together (tug of war):

	  idle → warning (countdown) → active (pull! pull!) → won / lost → idle

	• Each player's pulls deal 1 + log10(1 + Power) damage, so everyone helps and strong players
	  help more, without one whale soloing it.
	• At 66% and 33% HP the Lurker THRASHES for a few seconds: pulls during a thrash give it slack
	  (heal it). The UI screams "LET GO!".
	• Win → every participant gets coins, Golden Bait and a chance at a Lurkerino Larvissimo.
	  Lose → the Lurker eats everyone's unsold bag.
	State replicates through ReplicatedStorage attributes (RaidState, RaidHP, RaidMaxHP,
	RaidEnds, RaidThrash) so every client draws the same bar.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)
local FishData = require(Shared.FishData)
local Remotes = require(Shared.Remotes)
local Assets = require(Shared.Assets)

local DataService = require(script.Parent.DataService)
local WorldClock = require(script.Parent.WorldClock)
local AquariumService = require(script.Parent.AquariumService)
local FishingService = require(script.Parent.FishingService)
local Util = require(script.Parent.Util)

local RaidService = {}
local rng = Random.new()

local state = "idle"
local hp, maxHp = 0, 0
local pulls: { [Player]: number } = {}
local buckets: { [Player]: { tokens: number, last: number } } = {}
local thrashUntil = 0
local thrashDone: { [number]: boolean } = {}
local lurker: Model? = nil

local function set(name: string, value: any)
	ReplicatedStorage:SetAttribute(name, value)
end

function RaidService.state(): string
	return state
end

local function pullDamage(data: any): number
	return 1 + math.log10(1 + data.power)
end

local function onPull(player: Player, count: any)
	if state ~= "active" or typeof(count) ~= "number" or count ~= count then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	-- token bucket: at most RAID_MAX_PULLS_PER_SECOND per player
	local now = os.clock()
	local b = buckets[player]
	if not b then
		b = { tokens = Config.RAID_MAX_PULLS_PER_SECOND, last = now }
		buckets[player] = b
	end
	b.tokens = math.min(Config.RAID_MAX_PULLS_PER_SECOND, b.tokens + (now - b.last) * Config.RAID_MAX_PULLS_PER_SECOND)
	b.last = now
	local n = math.clamp(math.floor(count), 0, math.floor(b.tokens))
	if n <= 0 then
		return
	end
	b.tokens -= n
	local dmg = pullDamage(data) * n
	if os.clock() < thrashUntil then
		hp = math.min(maxHp, hp + dmg * 0.5) -- slack!
	else
		hp = math.max(0, hp - dmg)
		pulls[player] = (pulls[player] or 0) + n
	end
	set("RaidHP", hp)
	-- thrash thresholds
	for i, frac in Config.RAID_THRASH_AT do
		if not thrashDone[i] and hp <= maxHp * frac and hp > 0 then
			thrashDone[i] = true
			thrashUntil = os.clock() + Config.RAID_THRASH_TIME
			set("RaidThrash", workspace:GetServerTimeNow() + Config.RAID_THRASH_TIME)
		end
	end
end

local function spawnLurker()
	local template = ServerStorage:FindFirstChild("Lurker") :: Model?
	if not template then
		return
	end
	local model = template:Clone()
	model.Name = "RaidLurker"
	local hole = Config.SINKHOLE_CENTER
	local head = model.PrimaryPart
	if head then
		head.CFrame = CFrame.new(hole.X, -40, hole.Z) * CFrame.Angles(0, math.pi, 0)
		model.Parent = workspace
		TweenService:Create(head, TweenInfo.new(1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = CFrame.new(hole.X, 10, hole.Z) * CFrame.Angles(0, math.pi, 0) }):Play()
	end
	-- tentacles around the hole
	for k = 0, 3 do
		local a = k / 4 * math.pi * 2 + math.pi / 4
		local base = Vector3.new(hole.X + math.cos(a) * 24, -8, hole.Z + math.sin(a) * 24)
		local t = Assets.spawn("Lurker_Tentacle", CFrame.lookAt(base, Vector3.new(hole.X, -8, hole.Z)) * CFrame.new(0, 15, 0), { size = 30, axis = "Y" })
		if not t then
			t = Instance.new("Model")
			local p = Instance.new("Part")
			p.Name = "Tentacle"
			p.Anchored = true
			p.CanCollide = false
			p.Size = Vector3.new(4, 30, 4)
			p.Color = Color3.fromRGB(15, 75, 85)
			p.CFrame = CFrame.new(base + Vector3.new(0, 15, 0))
			p.Parent = t
			t.PrimaryPart = p
		end
		t.Name = "RaidTentacle"
		t:AddTag("RaidTentacle")
		t.Parent = model
	end
	lurker = model
end

local function despawnLurker()
	local model = lurker
	lurker = nil
	if model and model.PrimaryPart then
		local head = model.PrimaryPart
		local tween = TweenService:Create(head, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = head.CFrame - Vector3.new(0, 60, 0) })
		tween:Play()
		task.delay(1.3, function()
			model:Destroy()
		end)
	elseif model then
		model:Destroy()
	end
end

local function reward(won: boolean)
	local top, topPulls = nil, 0
	for player, n in pulls do
		if n > topPulls then
			top, topPulls = player, n
		end
	end
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data then
			local n = pulls[player] or 0
			if won and n >= Config.RAID_MIN_PULLS then
				local coins = math.floor(math.max(1000, AquariumService.incomePerSecond(player, data) * Config.RAID_COIN_SECONDS))
				data.coins += coins
				data.lifetimeCoins += coins
				data.goldenBait += 3
				local gotGod = rng:NextNumber() < (if player == top then Config.RAID_TOP_GOD_CHANCE else Config.RAID_GOD_CHANCE)
				local fishName = nil
				if gotGod then
					local fish = FishData.byId.LurkerinoLarvissimo
					local capacity = Formulas.capacity(data.bagLevel, player:GetAttribute("Pass_BiggerBag") == true)
					if #data.bag < capacity then
						table.insert(data.bag, { id = fish.id, kg = fish.avgKg, n = true })
						fishName = fish.name
						Util.announce("🦑 " .. player.DisplayName .. " pulled a LURKERINO LARVISSIMO out of the raid!", Color3.fromRGB(255, 240, 120))
					end
				end
				DataService.push(player)
				Remotes.RaidResult:FireClient(player, true, { coins = coins, bait = 3, fish = fishName, pulls = n, top = player == top })
				Util.custom(player, "RaidWin", n)
			elseif won then
				Remotes.RaidResult:FireClient(player, true, { pulls = n, tooFew = true })
			else
				-- the Lurker wins: it eats every unsold bag
				local lost = #data.bag
				if lost > 0 then
					FishingService.cancel(player)
					data.lostBag = data.bag
					data.lostAt = os.time()
					data.bag = {}
					DataService.push(player)
				end
				Remotes.RaidResult:FireClient(player, false, { lost = lost, pulls = n })
				Util.custom(player, "RaidLoss", n)
			end
		end
	end
end

function RaidService.start()
	if state ~= "idle" then
		return
	end
	state = "warning"
	set("RaidState", "warning")
	set("RaidEnds", workspace:GetServerTimeNow() + Config.RAID_WARNING)
	Util.announce("🌊 THE LURKER IS COMING FOR EVERY LINE… GET READY TO PULL!", Color3.fromRGB(255, 90, 90))
	spawnLurker()
	task.wait(Config.RAID_WARNING)
	local count = math.max(1, #Players:GetPlayers())
	maxHp = math.floor(Config.RAID_HP_BASE * count ^ Config.RAID_HP_EXPONENT)
	hp = maxHp
	pulls = {}
	buckets = {}
	thrashDone = {}
	thrashUntil = 0
	state = "active"
	set("RaidMaxHP", maxHp)
	set("RaidHP", hp)
	set("RaidThrash", 0)
	set("RaidEnds", workspace:GetServerTimeNow() + Config.RAID_DURATION)
	set("RaidState", "active")
	local started = os.clock()
	while os.clock() - started < Config.RAID_DURATION and hp > 0 do
		task.wait(0.1)
	end
	local won = hp <= 0
	state = if won then "won" else "lost"
	set("RaidState", state)
	if won then
		Util.announce("🎉 THE SERVER REELED IN THE LURKER! Loot for everyone who pulled!", Color3.fromRGB(120, 255, 140))
	else
		Util.announce("🦷 The Lurker won… it swallowed every unsold bag.", Color3.fromRGB(255, 90, 90))
	end
	reward(won)
	despawnLurker()
	task.wait(5)
	state = "idle"
	set("RaidState", "idle")
end

function RaidService.init()
	set("RaidState", "idle")
	Remotes.RaidPull.OnServerEvent:Connect(onPull)
	Players.PlayerRemoving:Connect(function(player)
		pulls[player] = nil
		buckets[player] = nil
	end)
	-- start the raid when the night has RAID_START_BEFORE_DAWN seconds left
	WorldClock.Changed.Event:Connect(function(phase)
		if phase ~= "Night" then
			return
		end
		task.spawn(function()
			local wait = WorldClock.secondsLeft() - Config.RAID_START_BEFORE_DAWN
			if wait > 0 then
				task.wait(wait)
			end
			if WorldClock.isNight() and #Players:GetPlayers() > 0 then
				RaidService.start()
			end
		end)
	end)
end

return RaidService
