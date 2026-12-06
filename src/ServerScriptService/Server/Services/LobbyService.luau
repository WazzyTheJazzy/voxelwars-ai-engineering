--!strict
--[[
	LobbyService
	============
	Binds the hub (Workspace.Map, built by world-builder), returns players to
	it, applies the hub lighting preset (Config.Meta.Hub.LightPresets, with its
	PostFx stack: Lighting.VW_Bloom / VW_Grade / VW_SunRays / VW_Sky and
	Terrain.VW_Clouds, created or updated here), stands the stall keepers on
	their HubNpcSpot parts as blocky rigs (look from the spot's Look* attributes,
	else Meta.Character.NpcLooks[Role]) and drives the lobby sidebar. If
	Workspace.Map never appears it builds the old runtime lobby as a fallback.
	Nothing here depends on Lighting.Technology (Aiden switches Future in Studio).
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Theme = require(Shared:WaitForChild("Theme"))

local Services = script.Parent
local CharacterService = require(Services:WaitForChild("CharacterService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local StatsService = require(Services:WaitForChild("StatsService"))
local CosmeticService = require(Services:WaitForChild("CosmeticService"))
local BotService = require(Services:WaitForChild("BotService"))

local LobbyService = {}

local RESET_ATTRIBUTES =
	{ "Armor", "Iron", "Gold", "Diamond", "Emerald", "Role", "GoldCount", "TeamColor", "Mode" }
local scoreboardRemote = Net.Get("Hud_Scoreboard")
local shopRemote = Net.Get("Shop_Toggle")
local getQueue: ((Player) -> string?)? = nil
local HUB = Config.Meta.Hub
local NPC_TAG = "HubNpcSpot"
local NPC_TEMPLATE_WAIT_SECONDS = 20

local function part(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function buildFallbackLobby()
	local old = workspace:FindFirstChild("Lobby")
	if old then
		old:Destroy()
	end
	local lobby = Instance.new("Model")
	lobby.Name = "Lobby"
	local o = Config.LobbyOrigin

	-- Layered "voxel" island: grass, dirt, stone
	part({
		Name = "Grass",
		Size = Vector3.new(96, 3, 96),
		Position = o,
		Color = Color3.fromRGB(96, 158, 64),
		Material = Enum.Material.Grass,
	}, lobby)
	part({
		Name = "Dirt",
		Size = Vector3.new(90, 6, 90),
		Position = o - Vector3.new(0, 4.5, 0),
		Color = Color3.fromRGB(122, 88, 58),
		Material = Enum.Material.Ground,
	}, lobby)
	part({
		Name = "Stone",
		Size = Vector3.new(72, 9, 72),
		Position = o - Vector3.new(0, 12, 0),
		Color = Color3.fromRGB(120, 120, 120),
		Material = Enum.Material.Slate,
	}, lobby)

	-- Central plaza
	part({
		Name = "Plaza",
		Size = Vector3.new(30, 0.4, 30),
		Position = o + Vector3.new(0, 1.7, 0),
		Color = Color3.fromRGB(200, 196, 186),
		Material = Enum.Material.Cobblestone,
	}, lobby)

	-- Corner towers
	for _, c in
		{
			Vector3.new(1, 0, 1),
			Vector3.new(-1, 0, 1),
			Vector3.new(1, 0, -1),
			Vector3.new(-1, 0, -1),
		}
	do
		local base = o + c * 40
		part({
			Name = "Tower",
			Size = Vector3.new(9, 24, 9),
			Position = base + Vector3.new(0, 13.5, 0),
			Color = Color3.fromRGB(150, 150, 150),
			Material = Enum.Material.Cobblestone,
		}, lobby)
		part({
			Name = "TowerTop",
			Size = Vector3.new(12, 3, 12),
			Position = base + Vector3.new(0, 27, 0),
			Color = Color3.fromRGB(110, 80, 50),
			Material = Enum.Material.WoodPlanks,
		}, lobby)
	end

	-- Title sign
	local sign = part({
		Name = "Sign",
		Size = Vector3.new(36, 10, 1),
		Position = o + Vector3.new(0, 12, -24),
		Color = Color3.fromRGB(30, 30, 36),
		Material = Enum.Material.SmoothPlastic,
	}, lobby)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.PixelsPerStud = 30
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = Theme.Fonts.Body.Face
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 200, 40)
	label.RichText = true
	label.Text = 'VOXELWARS<br/><font color="#ffffff" size="40">Press PLAY to pick a game</font>'
	label.Parent = gui
	gui.Parent = sign
	part({
		Name = "SignPost",
		Size = Vector3.new(1.5, 8, 1.5),
		Position = o + Vector3.new(-14, 5.5, -24),
		Color = Color3.fromRGB(110, 80, 50),
		Material = Enum.Material.Wood,
	}, lobby)
	part({
		Name = "SignPost",
		Size = Vector3.new(1.5, 8, 1.5),
		Position = o + Vector3.new(14, 5.5, -24),
		Color = Color3.fromRGB(110, 80, 50),
		Material = Enum.Material.Wood,
	}, lobby)

	-- Invisible walls so nobody wanders off the edge
	for _, side in
		{ Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }
	do
		local size = if side.X ~= 0 then Vector3.new(1, 40, 96) else Vector3.new(96, 40, 1)
		part({
			Name = "Wall",
			Size = size,
			Position = o + side * 48.5 + Vector3.new(0, 20, 0),
			Transparency = 1,
			CanQuery = false,
		}, lobby)
	end

	lobby.Parent = workspace

	-- Players spawn here by default (also catches anything that bypasses us).
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 0.2, 6)
	spawn.Position = o + Vector3.new(0, 2, 0)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.CanQuery = false
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = lobby
end

local function hubMap(): Instance?
	return workspace:FindFirstChild("Map")
end

-- The hub's spawn row: the town's terrace while HubDress has laid the town out (Workspace.Map's Layout attribute),
-- else Meta.Hub's, as the slice 5 and live hubs have it.
local function spawnRow(map: Instance): (Vector3, number, Vector3)
	local world = HUB.World :: { [string]: any }?
	local layout = if world then world.Layout else nil
	if layout and map:GetAttribute(layout.AppliedAttribute) == true then
		return layout.Spawn.Point, layout.Spawn.Spread, layout.Spawn.Look
	end
	return HUB.SpawnPoint, HUB.SpawnSpread, HUB.SpawnLook
end

function LobbyService.SpawnCFrame(): CFrame
	local map = hubMap()
	if map then
		local point, spread, look = spawnRow(map)
		local pos = point
			+ Vector3.new(math.random(-spread, spread), 0, math.random(-spread, spread))
		return CFrame.lookAt(pos, pos + look)
	end
	local spread = Config.LobbySpawnSpread
	local offset = Vector3.new(math.random(-spread, spread), 2, math.random(-spread, spread))
	return CFrame.new(Config.LobbyOrigin + offset)
end

function LobbyService.SendToLobby(player: Player)
	if player.Parent ~= Players then
		return
	end
	InventoryService.Clear(player)
	CombatService.ClearCredit(player)
	for _, attr in RESET_ATTRIBUTES do
		player:SetAttribute(attr, nil)
	end
	shopRemote:FireClient(player, false)
	local character = CharacterService.Spawn(player, LobbyService.SpawnCFrame())
	if character and player.Parent == Players and not MatchService.GetMatch(player) then
		CosmeticService.Dress(player, character, nil)
	end
end

-- Sets each property row on `inst`; a row the engine rejects is skipped with one warning.
local function setProps(inst: Instance, rows: { [string]: any })
	for key, value in rows do
		local ok = pcall(function()
			(inst :: any)[key] = value
		end)
		if not ok then
			warn("[Lobby] lighting row skipped", inst.Name, key)
		end
	end
end

-- The named code-owned instance of `className` under `parent` (created when missing).
local function owned(parent: Instance, className: string, name: string): Instance
	local existing = parent:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	local created = Instance.new(className)
	created.Name = name
	created.Parent = parent
	return created
end

local POST_FX_CLASSES: { [string]: string } = {
	Bloom = "BloomEffect",
	Grade = "ColorCorrectionEffect",
	SunRays = "SunRaysEffect",
	Sky = "Sky",
}

local function applyPostFx(postFx: { [string]: any }?)
	if not postFx then
		return
	end
	local names = HUB.PostFxNames
	if postFx.Lighting then
		setProps(Lighting, postFx.Lighting)
	end
	if HUB.DisableForeignPostFx then
		-- Run time only: an engine-default effect left in the saved Lighting never stacks.
		for _, child in Lighting:GetChildren() do
			if child:IsA("PostEffect") and string.sub(child.Name, 1, 3) ~= "VW_" then
				child.Enabled = false
			end
		end
	end
	for key, className in POST_FX_CLASSES do
		local rows = postFx[key]
		if rows then
			local inst = owned(Lighting, className, names[key])
			setProps(inst, rows)
			if inst:IsA("PostEffect") then
				inst.Enabled = true
			end
		end
	end
	if postFx.Sky then
		-- Only one Sky renders; any other Sky in Lighting gets the same rows.
		for _, child in Lighting:GetChildren() do
			if child:IsA("Sky") and child.Name ~= names.Sky then
				setProps(child, postFx.Sky)
			end
		end
	end
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if postFx.Clouds and terrain then
		setProps(owned(terrain, "Clouds", names.Clouds), postFx.Clouds)
	end
end

local function applyLighting()
	local preset = HUB.LightPresets[HUB.LightPreset]
	if not preset then
		warn("[Lobby] unknown light preset", HUB.LightPreset)
		return
	end
	Lighting.ClockTime = preset.ClockTime
	Lighting.Brightness = preset.Brightness
	Lighting.Ambient = preset.Ambient
	Lighting.OutdoorAmbient = preset.OutdoorAmbient
	Lighting.ColorShift_Top = preset.ColorShift_Top
	Lighting.EnvironmentDiffuseScale = preset.EnvironmentDiffuseScale
	Lighting.ShadowSoftness = preset.ShadowSoftness
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosphere then
		local created = Instance.new("Atmosphere")
		created.Name = "HubAtmosphere"
		created.Parent = Lighting
		atmosphere = created
	end
	local a = preset.Atmosphere
	local atm = atmosphere :: Atmosphere
	atm.Density = a.Density
	atm.Offset = a.Offset
	atm.Color = a.Color
	atm.Decay = a.Decay
	atm.Haze = a.Haze
	atm.Glare = a.Glare
	applyPostFx(preset.PostFx)
end

--[[
	The keeper look, per slot: the spot's Look<Slot> attribute when it names a row
	of that slot, else the Role's Meta.Character.NpcLooks row (CharacterRig falls
	back to the default look for anything still missing).
]]
local function keeperLook(spot: Instance): { [string]: any }
	local role = spot:GetAttribute("Role")
	local base = if type(role) == "string" then Config.Meta.Character.NpcLooks[role] else nil
	local look: { [string]: any } = {}
	for _, slot in Config.Meta.Cosmetics.LookSlots do
		local id = spot:GetAttribute("Look" .. slot)
		local row = if type(id) == "string" then Config.Meta.Cosmetics.Rows[id] else nil
		if row and row.Slot == slot then
			look[slot] = id
		elseif base then
			look[slot] = (base :: any)[slot]
		end
	end
	return look
end

-- Shopkeepers: a static blocky rig per HubNpcSpot (NpcName, Role, Look*, Facing).
local function spawnNpcs()
	local deadline = os.clock() + NPC_TEMPLATE_WAIT_SECONDS
	while not BotService.TemplateReady and os.clock() < deadline do
		task.wait(0.5)
	end
	for _, spot in CollectionService:GetTagged(NPC_TAG) do
		if not spot:IsA("BasePart") then
			continue
		end
		local rig = BotService.CloneRig()
		if not rig then
			return
		end
		local npcName = spot:GetAttribute("NpcName")
		local name = if type(npcName) == "string" then npcName else "Keeper"
		rig.Name = "Npc_" .. name
		rig:SetAttribute("Role", spot:GetAttribute("Role"))
		CharacterRig.ApplyLook(rig, keeperLook(spot), nil)
		local role = spot:GetAttribute("Role")
		rig:SetAttribute(
			"AnimIdle",
			if type(role) == "string" and HUB.KeeperIdleByRole[role]
				then HUB.KeeperIdleByRole[role]
				else HUB.KeeperIdleClip
		)
		local humanoid = rig:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.DisplayName = name
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
		end
		local facing = spot:GetAttribute("Facing")
		local ground = spot.Position + Vector3.new(0, spot.Size.Y / 2, 0)
		BotService.StandRig(
			rig,
			ground,
			if typeof(facing) == "Vector3" then facing else -Vector3.zAxis
		)
		BotService.AttachKeeperProps(rig) -- after standing it: a prop must not change the rig's bounds
		rig.Parent = BotService.HubActorsFolder()
	end
end

local function bindHub()
	local map = workspace:WaitForChild("Map", HUB.MapWaitSeconds)
	if not map then
		warn("[Lobby] Workspace.Map missing; building the fallback lobby")
		buildFallbackLobby()
		return
	end
	spawnNpcs()
end

function LobbyService.KillY(): number
	return Config.LobbyOrigin.Y - Config.LobbyKillDepth
end

function LobbyService.Init(h: { GetQueue: (Player) -> string?, ModeName: (string) -> string })
	getQueue = h.GetQueue
	applyLighting()
	task.spawn(bindHub)

	Players.PlayerAdded:Connect(function(player)
		task.spawn(LobbyService.SendToLobby, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(LobbyService.SendToLobby, player)
	end

	task.spawn(function()
		while true do
			task.wait(Config.Match.LobbyScoreboardInterval)
			local online = #Players:GetPlayers()
			for _, player in Players:GetPlayers() do
				if not MatchService.GetMatch(player) then
					local queued = getQueue and getQueue(player)
					scoreboardRemote:FireClient(player, "VOXELWARS", {
						"",
						"Wins: <font color='#55ff55'>"
							.. StatsService.Get(player, "Wins")
							.. "</font>",
						"Kills: <font color='#55ff55'>"
							.. StatsService.Get(player, "Kills")
							.. "</font>",
						"Level: <font color='#55ff55'>" .. tostring(
							player:GetAttribute("AccountLevel") or 1
						) .. "</font>",
						"Gold: <font color='#ffc828'>" .. tostring(
							player:GetAttribute("HubGold") or 0
						) .. "</font>",
						"",
						"Online: <font color='#55ffff'>" .. online .. "</font>",
						"Queue: <font color='#ffff55'>" .. (if queued
							then h.ModeName(queued)
							else "None") .. "</font>",
						"",
						"<font color='#aaaaaa'>Press PLAY to pick a game</font>",
					})
				end
			end
		end
	end)
end

return LobbyService
