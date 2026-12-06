--!strict
--[[
	RigPreview (client)
	===================
	A local animated character. It takes over the Locker's "Seen by others" preview; Icon3D uses it for
	class portraits and ChestCutscene for the player's character and a Skin, Hair or Eyes item. Display
	only: nothing here is sent to the server.
	  Clone(look?, gearClass?)     a rig ready to show, with no scripts, tags or name tag. No look: a copy
	                               of the local character. A Cos_ row of a look slot: that copy wearing
	                               it. A class Look: a fresh rig in the class's skin and chest band, as
	                               the Classes hall dresses its mannequins, so it wears none of your hats.
	                               With gearClass (Theme.Polish on) that rig also wears the class's gear
	                               (Shared.ClassGear) and carries its Dress report as GearAdded and GearMs
	  Show(viewport, world, model, camRow)   shows and animates it; camRow is { Height, Distance, LookY, Yaw? }
	  ShowCharacter(viewport, world, camRow) the local character, cloned again only when its look changed
	  Clear(viewport)              ends the animation and removes the rig
	  HeadItem(row, size)          a lone head wearing a Skin, Hair or Eyes row, as a Model
	  AddProp(rig, modelKey)       a KitAssets item in the rig's right hand
	  CloneForStage()              the dressing room's copy of the local character (Controllers.WardrobeStage): it
	                               keeps its name tag, trail, particles and beams for the stage to replace, and loses
	                               scripts, sounds, force fields and tags. Nobody calls it with Theme.Wardrobe off
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local CharacterSkin = require(script.Parent:WaitForChild("CharacterSkin"))
local ClassGear: any = if Theme.Polish.Enabled
	then require(Shared:WaitForChild("ClassGear"))
	else nil

local LOOK_SLOTS = Config.Meta.Cosmetics.LookSlots
local GEAR = Config.Meta.ClassGear -- nil with Theme.Polish off
local LOOK_ATTRIBUTES = { "LookSkin", "LookHair", "LookEyes" }
local STRIPPED_CLASSES = {
	"LuaSourceContainer",
	"BillboardGui",
	"ParticleEmitter",
	"Trail",
	"Beam",
	"ForceField",
	"Sound",
}
local STAGE_STRIPPED = { "LuaSourceContainer", "ForceField", "Sound" }
local player = Players.LocalPlayer

type Shown = { Model: Model, Signature: string? }

local RigPreview = {}

local shown: { [ViewportFrame]: Shown } = {}
local stamps: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
local nextStamp = 0

local function isStripped(inst: Instance): boolean
	for _, class in STRIPPED_CLASSES do
		if inst:IsA(class) then
			return true
		end
	end
	return false
end

local function prepare(model: Model)
	for _, inst in model:GetDescendants() do
		if isStripped(inst) then
			inst:Destroy()
		elseif inst:IsA("BasePart") then
			inst.CanCollide = false
			inst.CanQuery = false
			inst.CanTouch = false
		end
	end
	-- A clone keeps the VW_Rig tag, and on the stage it would be tracked as a real rig.
	for _, tag in CollectionService:GetTags(model) do
		CollectionService:RemoveTag(model, tag)
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.EvaluateStateMachine = false
	end
end

local function cloneCharacter(): Model?
	local character = player.Character
	if not character then
		return nil
	end
	local archivable = character.Archivable
	character.Archivable = true
	local copy = character:Clone()
	character.Archivable = archivable
	return copy
end

function RigPreview.Clone(look: any?, gearClass: string?): Model?
	local copy: Model?
	if look and look.Slot == nil then
		local rig = CharacterRig.Build()
		CharacterRig.ApplyLook(rig, { Skin = look.Skin }, look.Torso)
		if ClassGear and GEAR and type(gearClass) == "string" then
			local report = ClassGear.Dress(rig, gearClass)
			rig:SetAttribute(GEAR.AddedAttribute, report.added)
			rig:SetAttribute(GEAR.MsAttribute, report.ms)
		end
		copy = rig
	else
		copy = cloneCharacter()
		if copy and look and table.find(LOOK_SLOTS, look.Slot) then
			copy:SetAttribute("Look" .. look.Slot, look.Id)
		end
	end
	if not copy then
		return nil
	end
	prepare(copy)
	CharacterSkin.Apply(copy)
	return copy
end

-- The dressing room's clone: a copy of the local character, never a rig built here. It keeps BillboardGuis,
-- Trails, ParticleEmitters and Beams (WardrobeStage swaps the worn pieces and builds the tag itself), so only
-- STAGE_STRIPPED goes. Nothing on it collides, is queried or touches, and it carries no tags.
function RigPreview.CloneForStage(): Model?
	local copy = cloneCharacter()
	if not copy then
		return nil
	end
	for _, inst in copy:GetDescendants() do
		local stripped = false
		for _, class in STAGE_STRIPPED do
			if inst:IsA(class) then
				stripped = true
				break
			end
		end
		if stripped then
			inst:Destroy()
		elseif inst:IsA("BasePart") then
			inst.CanCollide = false
			inst.CanQuery = false
			inst.CanTouch = false
		end
	end
	for _, tag in CollectionService:GetTags(copy) do
		CollectionService:RemoveTag(copy, tag)
	end
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.EvaluateStateMachine = false
	end
	CharacterSkin.Apply(copy)
	return copy
end

function RigPreview.AddProp(rig: Model, modelKey: string)
	local template = KitAssets.Model(modelKey)
	local hand = rig:FindFirstChild("Right Arm")
	if not template or not template:IsA("BasePart") or not hand or not hand:IsA("BasePart") then
		return
	end
	local row = Theme.Voxel3D.ClassProp
	local prop = template:Clone()
	local rest = prop:GetPivot().Rotation:ToObjectSpace(prop.CFrame.Rotation)
	local flat = prop.Size.Z < row.FlatDepth
	local grip = if flat then row.FlatGrip else row.BlockGrip
	prop.Name = "ClassProp"
	prop.Size *= if flat then row.FlatScale else row.BlockScale
	prop.Anchored = false
	prop.Massless = true
	prop.CanCollide = false
	prop.CanQuery = false
	prop.CanTouch = false
	local weld = Instance.new("Weld")
	weld.Part0 = hand
	weld.Part1 = prop
	weld.C0 = CFrame.new(0, -hand.Size.Y / 2, -row.Forward) * grip * rest
	prop.CFrame = hand.CFrame * weld.C0
	weld.Parent = prop
	prop.Parent = rig
end

function RigPreview.Clear(viewport: ViewportFrame)
	local entry = shown[viewport]
	if entry then
		shown[viewport] = nil
		entry.Model:Destroy()
	end
end

local function cameraOf(viewport: ViewportFrame): Camera
	local camera = viewport.CurrentCamera
	if camera and camera.Parent == viewport then
		return camera
	end
	local made = Instance.new("Camera")
	made.Name = "PreviewCamera"
	made.Parent = viewport
	viewport.CurrentCamera = made
	return made
end

function RigPreview.Show(viewport: ViewportFrame, world: Instance, model: Model, camRow: any)
	RigPreview.Clear(viewport)
	world:ClearAllChildren()
	model:PivotTo(CFrame.new())
	model.Parent = world
	AnimationPlayer.AttachPreview(model)
	local yaw = math.rad(camRow.Yaw or 0)
	cameraOf(viewport).CFrame = CFrame.lookAt(
		Vector3.new(
			math.sin(yaw) * camRow.Distance,
			camRow.Height,
			-math.cos(yaw) * camRow.Distance
		),
		Vector3.new(0, camRow.LookY, 0)
	)
	shown[viewport] = { Model = model, Signature = nil }
end

local function touchStamp(character: Model)
	nextStamp += 1
	stamps[character] = nextStamp
end

-- Changes when the server re-dresses the character, or when it is a new character.
local function lookSignature(character: Model): string
	if not stamps[character] then
		touchStamp(character)
		local function onChild()
			touchStamp(character)
		end
		character.ChildAdded:Connect(onChild)
		character.ChildRemoved:Connect(onChild)
	end
	local parts = { tostring(stamps[character]) }
	for _, name in LOOK_ATTRIBUTES do
		table.insert(parts, tostring(character:GetAttribute(name)))
	end
	return table.concat(parts, "|")
end

function RigPreview.ShowCharacter(viewport: ViewportFrame, world: Instance, camRow: any)
	local character = player.Character
	if not character then
		return
	end
	local signature = lookSignature(character)
	local entry = shown[viewport]
	if entry and entry.Signature == signature and entry.Model.Parent then
		return
	end
	local copy = RigPreview.Clone()
	if copy then
		RigPreview.Show(viewport, world, copy, camRow)
		shown[viewport].Signature = signature
	end
end

function RigPreview.HeadItem(row: any, size: number): Model?
	local base = CharacterRig.Build()
	CharacterRig.ApplyLook(base, { [row.Slot] = row.Id }, nil)
	local head = base:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		base:Destroy()
		return nil
	end
	local model = Instance.new("Model")
	model.Name = "HeadItem"
	for _, name in LOOK_ATTRIBUTES do
		model:SetAttribute(name, base:GetAttribute(name))
	end
	head.Size = Vector3.one * size
	head.Anchored = true
	head.CanCollide = false
	head.CanQuery = false
	head.CanTouch = false
	head.CFrame = CFrame.new()
	head.Parent = model
	model.PrimaryPart = head
	base:Destroy()
	CharacterSkin.Apply(model)
	return model
end

return RigPreview
