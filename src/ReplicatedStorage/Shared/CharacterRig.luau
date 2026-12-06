--!strict
--[[
	CharacterRig
	============
	The one blocky character (architecture-fidelity section 5): Humanoid R6, R6
	part and Motor6D names, Minecraft proportions at Config.Character.Rig.PxStuds
	studs per skin pixel (6 studs tall). Players, bots, mannequins, keepers and
	statues all come from Build(), so one Config table is the only geometry.

	  Build(): Model                    parts, Motor6Ds, Hitbox, Humanoid, tag, RigVersion
	  InstallStarterCharacter()         server: StarterPlayer.StarterCharacter (idempotent)
	  JointFrames()                     { [motor]: { C0, C1 } } derived from Rig.Pivots
	  FeetY(character): number?         ground height under the rig (R6 and R15 formulas)
	  IsRig(model): boolean
	  ResolveLook(look?)                a valid { Skin, Hair, Eyes } (missing -> default)
	  ApplyLook(model, look?, team?)    server: Look* + TeamColor attributes, fallback colours
	Legs hang from the HumanoidRootPart, not the Torso: torso motion never drags them.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Config = require(script.Parent:WaitForChild("Config"))

local RIG = Config.Character.Rig
local META = Config.Meta
local LOOK_SLOTS = META.Cosmetics.LookSlots
local ROOT_NAME = "HumanoidRootPart"
local PART_MATERIAL = Enum.Material.SmoothPlastic

export type Look = { Skin: string, Hair: string, Eyes: string }
export type JointFrame = { C0: CFrame, C1: CFrame }

local CharacterRig = {}

local function px(v: Vector3): Vector3
	return v * RIG.PxStuds
end

-- The HumanoidRootPart centre height in studs (feet at 0).
function CharacterRig.RootCenterY(): number
	return RIG.R6LegLength + RIG.HipHeight + RIG.RootSize.Y / 2
end

-- Centre of a named rig part in rig space (feet at y = 0).
local function centerOf(partName: string): Vector3
	if partName == ROOT_NAME then
		return Vector3.new(0, CharacterRig.RootCenterY(), 0)
	end
	return px(RIG.Parts[partName].Center)
end

function CharacterRig.JointFrames(): { [string]: JointFrame }
	local frames: { [string]: JointFrame } = {}
	for name, joint in RIG.Pivots do
		local pivot = px(joint.Pivot)
		frames[name] = {
			C0 = CFrame.new(pivot - centerOf(joint.Part0)),
			C1 = CFrame.new(pivot - centerOf(joint.Part1)),
		}
	end
	return frames
end

local function newPart(name: string, size: Vector3, center: Vector3, parent: Model): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = CFrame.new(center)
	part.Material = PART_MATERIAL
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CanCollide = false
	part.Anchored = false
	part.Parent = parent
	return part
end

-- A fresh rig standing with its feet at the origin, facing -Z. Not parented.
function CharacterRig.Build(): Model
	local model = Instance.new("Model")
	model.Name = "VW_Rig"
	local root = newPart(ROOT_NAME, RIG.RootSize, centerOf(ROOT_NAME), model)
	root.Transparency = 1
	local parts: { [string]: Part } = { [ROOT_NAME] = root }
	for name, row in RIG.Parts do
		local part = newPart(name, px(row.Size), centerOf(name), model)
		parts[name] = part
	end
	parts.Torso.CanCollide = true
	parts.Head.CanCollide = RIG.HeadCanCollide

	local hitboxRow = RIG.Hitbox
	local hitbox =
		newPart(RIG.HitboxName, hitboxRow.Size, centerOf(ROOT_NAME) + hitboxRow.Offset, model)
	hitbox.Transparency = 1
	hitbox.CanQuery = true
	hitbox.CanTouch = false
	hitbox.Massless = true
	local weld = Instance.new("Weld")
	weld.Name = "HitboxWeld"
	weld.Part0 = root
	weld.Part1 = hitbox
	weld.C0 = CFrame.new(hitboxRow.Offset)
	weld.Parent = hitbox

	for name, frame in CharacterRig.JointFrames() do
		local joint = RIG.Pivots[name]
		local part0, part1 = parts[joint.Part0], parts[joint.Part1]
		local motor = Instance.new("Motor6D")
		motor.Name = name
		motor.Part0 = part0
		motor.Part1 = part1
		motor.C0 = frame.C0
		motor.C1 = frame.C1
		motor.Parent = part0
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R6
	humanoid.HipHeight = RIG.HipHeight
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = true
	humanoid.Parent = model

	model.PrimaryPart = root
	model:SetAttribute("RigVersion", RIG.Version)
	CollectionService:AddTag(model, RIG.Tag)
	return model
end

function CharacterRig.IsRig(model: Instance?): boolean
	return model ~= nil and model:IsA("Model") and CollectionService:HasTag(model, RIG.Tag)
end

--[[
	Server only: StarterPlayer.StarterCharacter becomes the blocky rig and avatar
	appearance loading is off. Runs before any LoadCharacter (CharacterAutoLoads
	is false); a second call replaces an older rig version and is otherwise a no-op.
]]
function CharacterRig.InstallStarterCharacter()
	assert(RunService:IsServer(), "InstallStarterCharacter runs on the server")
	local StarterPlayer = game:GetService("StarterPlayer")
	StarterPlayer.LoadCharacterAppearance = false
	local existing = StarterPlayer:FindFirstChild("StarterCharacter")
	if existing and existing:GetAttribute("RigVersion") == RIG.Version then
		return
	end
	if existing then
		existing:Destroy()
	end
	local rig = CharacterRig.Build()
	rig.Name = "StarterCharacter"
	rig.Parent = StarterPlayer
end

-- Height of the ground the rig stands on (nil without a root and humanoid).
function CharacterRig.FeetY(character: Model?): number?
	if not character then
		return nil
	end
	local root = character:FindFirstChild(ROOT_NAME)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid then
		return nil
	end
	local bottom = root.Position.Y - root.Size.Y / 2
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		-- R6: the engine stands the root on the real leg length plus HipHeight.
		return bottom - RIG.R6LegLength - humanoid.HipHeight
	end
	return bottom - humanoid.HipHeight
end

-- A valid look: every slot a row of that slot, else the default.
function CharacterRig.ResolveLook(look: { [string]: any }?): Look
	local default = META.Character.DefaultLook
	local out: { [string]: string } = {}
	for _, slot in LOOK_SLOTS do
		local id = if look then look[slot] else nil
		local row = if type(id) == "string" then META.Cosmetics.Rows[id] else nil
		out[slot] = if row and row.Slot == slot then id else (default :: any)[slot]
	end
	return out :: any
end

--[[
	Server only: the look attributes clients build skins from, TeamColor (the
	chest band; cleared when nil) and the fallback part colours that show when
	textures are missing or the rig is far away.
]]
function CharacterRig.ApplyLook(model: Model, look: { [string]: any }?, teamColor: Color3?)
	local resolved = CharacterRig.ResolveLook(look)
	model:SetAttribute("LookSkin", resolved.Skin)
	model:SetAttribute("LookHair", resolved.Hair)
	model:SetAttribute("LookEyes", resolved.Eyes)
	model:SetAttribute("TeamColor", teamColor)
	local skinRow = META.Cosmetics.Rows[resolved.Skin]
	local fallback = skinRow and skinRow.Fallback
	if not fallback then
		return
	end
	local colours: { [string]: Color3? } = {
		Head = fallback.Head,
		Torso = fallback.Torso,
		["Right Arm"] = fallback.Arms,
		["Left Arm"] = fallback.Arms,
		["Right Leg"] = fallback.Legs,
		["Left Leg"] = fallback.Legs,
	}
	for name, colour in colours do
		local part = model:FindFirstChild(name)
		if colour and part and part:IsA("BasePart") then
			part.Color = colour
		end
	end
end

return CharacterRig
