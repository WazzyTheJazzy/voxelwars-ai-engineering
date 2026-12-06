--!strict
--[[
	ClassService
	============
	Class unlocks and equips (remotes Class_Unlock, Class_Equip) and the
	Classes hall mannequins: one static blocky rig per class in its bay
	(Workspace.Map.ClassesHall.Bays.Bay_<ClassId>) wearing the class Look skin
	with a chest band in the class colour, posed Pose_Mannequin by the client,
	holding a single-part ClassProp in its Right Arm, with the bay Plate naming the
	class and how it is gained. The client sends a class id; the server checks
	the row, ownership, funds or level, and applies the ops.
	Class gear (Theme.Polish only; architecture-gear.md section 6): Init copies the gear kit for clients
	(Shared.ClassGear.Init), each mannequin wears its class's pieces, and a MatchEvents "Spawned"
	listener dresses a class player every life in the modes LoadoutService applies to, in the class
	LoadoutService.ClassOf names. Bots, the hub and the other modes stay bare.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local Progression = require(Shared:WaitForChild("Progression"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Theme = require(Shared:WaitForChild("Theme"))
local ClassGear: any = if Theme.Polish.Enabled
	then require(Shared:WaitForChild("ClassGear"))
	else nil

local Services = script.Parent
local Server = Services.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local BotService = require(Services:WaitForChild("BotService"))
local LoadoutService = require(Services:WaitForChild("LoadoutService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local Participant = require(Server:WaitForChild("Participant"))
local RateLimiter = require(Server:WaitForChild("RateLimiter"))

local META = Config.Meta
local CLASSES = META.Classes
local GEAR = META.ClassGear -- nil with Theme.Polish off
local TEMPLATE_WAIT_SECONDS = 20
local PLATE_PIXELS_PER_STUD = 40

local ClassService = {}

-- "4500" -> "4,500" (the same grouping the hub panels use).
local function grouped(n: number): string
	local s = tostring(math.floor(n))
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
	return (string.gsub(out, "^,", ""))
end

-- How a class is gained, in player words (plates and the HUD).
function ClassService.UnlockText(classId: string): string
	local row = CLASSES.Rows[classId]
	if not row then
		return ""
	end
	local u = row.Unlock
	if u.Kind == "Free" then
		return "Free"
	elseif u.Kind == "Gold" then
		return grouped(u.Amount) .. META.Currencies.Soft.Suffix
	elseif u.Kind == "Gems" then
		return grouped(u.Amount) .. " " .. META.Currencies.Premium.DisplayName
	end
	return string.format("Reach LV %d", u.Amount)
end

-- Error code when `player` cannot unlock `classId` now, else nil.
function ClassService.UnlockBlocker(player: Player, classId: string): string?
	local row = CLASSES.Rows[classId]
	local profile = StatsService.Read(player)
	if not row or not profile then
		return "notowned"
	end
	if profile.Owned.Classes[classId] then
		return "owned"
	end
	local u = row.Unlock
	if u.Kind == "Gold" then
		return if profile.HubGold >= u.Amount then nil else "funds"
	elseif u.Kind == "Gems" then
		return if profile.Gems >= u.Amount then nil else "funds"
	elseif u.Kind == "Level" then
		return if Progression.LevelFor(profile.Xp) >= u.Amount then nil else "level"
	end
	return nil
end

local function unlock(player: Player, classId: unknown)
	if not RateLimiter.Guard(player, "Class_Unlock", true, true) then
		return
	end
	if not RateLimiter.IsId(classId) then
		return
	end
	local id = classId :: string
	local row = CLASSES.Rows[id]
	if not row then
		return
	end
	local blocker = ClassService.UnlockBlocker(player, id)
	if blocker then
		StatsService.Result(player, "Error", { code = blocker, classId = id })
		return
	end
	local ops: { StatsService.Op } = { { Op = "Own", Set = "Classes", Id = id } }
	local u = row.Unlock
	if u.Kind == "Gold" then
		table.insert(ops, 1, { Op = "Add", Path = "HubGold", Amount = -u.Amount })
	elseif u.Kind == "Gems" then
		table.insert(ops, 1, { Op = "Add", Path = "Gems", Amount = -u.Amount })
	end
	if StatsService.Apply(player, ops, "Class_Unlock") then
		StatsService.Result(player, "Unlocked", { classId = id })
	end
end

local function equip(player: Player, classId: unknown)
	if not RateLimiter.Guard(player, "Class_Equip", true, true) then
		return
	end
	if not RateLimiter.IsId(classId) then
		return
	end
	local id = classId :: string
	local profile = StatsService.Read(player)
	if not CLASSES.Rows[id] or not profile then
		return
	end
	if not profile.Owned.Classes[id] then
		StatsService.Result(player, "Error", { code = "notowned", classId = id })
		return
	end
	if profile.Equipped.Class == id then
		return
	end
	StatsService.Apply(
		player,
		{ { Op = "Set", Path = "Equipped.Class", Value = id } },
		"Class_Equip"
	)
end

-- ─── Mannequins ────────────────────────────────────────────────────────────

local function faceToward(part: BasePart, direction: Vector3): Enum.NormalId
	local best, bestDot = Enum.NormalId.Front, -math.huge
	for _, normal in Enum.NormalId:GetEnumItems() do
		local d = part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(normal)):Dot(direction)
		if d > bestDot then
			best, bestDot = normal, d
		end
	end
	return best
end

local function fillPlate(plate: Instance?, title: string, subtitle: string, color: Color3)
	if not plate or not plate:IsA("BasePart") then
		return
	end
	local old = plate:FindFirstChild("PlateGui")
	if old then
		old:Destroy()
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "PlateGui"
	gui.Face = faceToward(plate, Vector3.xAxis)
	gui.PixelsPerStud = PLATE_PIXELS_PER_STUD
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(29, 34, 48)
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.FontFace = Theme.Fonts.Body.Face
	label.TextScaled = true
	label.RichText = true
	label.Text = string.format(
		'<font color="#%s">%s</font>\n%s',
		color:ToHex(),
		string.upper(title),
		subtitle
	)
	label.Parent = gui
	gui.Parent = plate
end

-- The class look: its skin row and a chest band in the class colour.
local function lookRig(rig: Model, look: { Skin: string?, Torso: Color3 })
	local skin = look.Skin or META.Character.DefaultLook.Skin
	CharacterRig.ApplyLook(rig, { Skin = skin }, look.Torso)
	rig:SetAttribute("AnimIdle", META.Character.MannequinIdleClip)
end

-- A single-part prop welded into the Right Arm (it follows the pose).
local function addProp(rig: Model, color: Color3)
	local hand = rig:FindFirstChild("Right Arm") or rig:FindFirstChild("RightHand")
	if not hand or not hand:IsA("BasePart") then
		return
	end
	local prop = Instance.new("Part")
	prop.Name = "ClassProp"
	prop.Size = Vector3.new(0.4, 2.4, 0.4)
	prop.Color = color
	prop.Material = Enum.Material.SmoothPlastic
	prop.Anchored = false
	prop.Massless = true
	prop.CanCollide = false
	prop.CanQuery = false
	prop.CanTouch = false
	local grip = CFrame.new(0, -hand.Size.Y / 2, -0.9) * CFrame.Angles(math.rad(90), 0, 0)
	prop.CFrame = hand.CFrame * grip
	local weld = Instance.new("Weld")
	weld.Name = "PropWeld"
	weld.Part0 = hand
	weld.Part1 = prop
	weld.C0 = grip
	weld.Parent = prop
	prop.Parent = rig
end

local function spawnMannequins()
	local deadline = os.clock() + TEMPLATE_WAIT_SECONDS
	while not BotService.TemplateReady and os.clock() < deadline do
		task.wait(0.5)
	end
	local map = workspace:WaitForChild("Map", META.Hub.MapWaitSeconds)
	local hall = map and map:FindFirstChild("ClassesHall")
	local bays = hall and hall:FindFirstChild("Bays")
	if not bays then
		warn("[Meta] ClassesHall.Bays missing; no mannequins")
		return
	end
	local warned = false
	for _, classId in CLASSES.Order do
		local row = CLASSES.Rows[classId]
		local bay = bays:FindFirstChild("Bay_" .. classId)
		local pedestal = bay and bay:FindFirstChild("Pedestal")
		if not pedestal or not pedestal:IsA("BasePart") then
			if not warned then
				warned = true
				warn("[Meta] class bay missing", classId)
			end
			continue
		end
		local rig = BotService.CloneRig()
		if rig then
			rig.Name = "Mannequin_" .. classId
			rig:SetAttribute("ClassId", classId)
			lookRig(rig, row.Look)
			local humanoid = rig:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
			local top = pedestal.Position + Vector3.new(0, pedestal.Size.Y / 2, 0)
			BotService.StandRig(rig, top, Vector3.xAxis)
			addProp(rig, row.Look.Prop)
			if ClassGear then
				ClassGear.Dress(rig, classId)
			end
			rig.Parent = BotService.HubActorsFolder()
		end
		fillPlate(
			bay and bay:FindFirstChild("Plate"),
			row.Name,
			ClassService.UnlockText(classId),
			row.Look.Torso
		)
	end
end

-- Spawned fires in Match.SpawnPlayer after the loadout and CosmeticService.Dress, so a worn hat is
-- already known. It runs inside SpawnPlayer: nothing here yields.
local function dressSpawned(event: { [string]: any })
	local match, p = event.match, event.participant
	if not GEAR or not match or not LoadoutService.Applies(match, p) then
		return
	end
	local character = Participant.Character(p)
	if character then
		ClassGear.Dress(character, LoadoutService.ClassOf(match, p), GEAR.InMatchMaxPerRig)
	end
end

function ClassService.Init()
	if ClassGear and GEAR then
		local ok, err = pcall(ClassGear.Init)
		if not ok then
			warn("[ClassService] gear kit not published", err)
		end
		MatchEvents.Connect("Spawned", dressSpawned)
	end
	Net.Get("Class_Unlock").OnServerEvent:Connect(unlock)
	Net.Get("Class_Equip").OnServerEvent:Connect(equip)
	task.spawn(spawnMannequins)
end

return ClassService
