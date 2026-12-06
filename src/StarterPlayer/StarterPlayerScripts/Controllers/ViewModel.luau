--!strict
--[[
	ViewModel (client)
	==================
	The first-person hand (ui/CONTRACT-polish.md). Required only with Theme.Polish.Enabled. One arm and the held
	item, built locally under the camera while the camera's zoom, its distance to its focus, is within
	Anim.Polish.ViewModel.ShowDistance, and destroyed when it is not. The engine's camera hides the whole character
	up close, the held item included, so this is all he sees of himself. Display only: nothing here reaches the
	server, and its parts have CanQuery, CanTouch and CanCollide off and cast no shadow.

	The arm wears the character's look through CharacterSkin. The item is a copy of the character's HeldItem at
	the same grip (a block is BlockCube's textured cube, since a MaterialVariant only tiles on a small part), so
	whatever InventoryService holds for the hotbar is what shows.

	Motions are Shared.ViewModelClips, whose header gives the format: Idle or Walk underneath, one other on top
	that adds to it. They fire from Interact's local actions, the ones the third-person clips use, with the same
	gap on a swing. Nothing stays behind on leaving first person, on death or in the cutscene.

	A bow rests with the other items and comes up only while Interact says it is drawn: BowDraw over FullDrawSeconds,
	then a small tremble for as long as it is held, and BowRelease back to rest on any end. BowRig strings it. While it
	is drawn this module narrows Camera.FieldOfView, Minecraft's way, and is the only thing that does in a match; the
	chest cutscene's own use is in the hub. Any end of the draw puts it back, and reduced motion leaves it alone.

	API: Init(interact), Debug().
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BlockCube = require(Shared:WaitForChild("BlockCube"))
local BowFlight = require(Shared:WaitForChild("BowFlight"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local ViewModelClips = require(Shared:WaitForChild("ViewModelClips"))
local BowRig = require(script.Parent:WaitForChild("BowRig"))
local CharacterSkin = require(script.Parent:WaitForChild("CharacterSkin"))

local player = Players.LocalPlayer
local ANIM = Config.Anim
local INV = Config.Inventory
local PACK: { [string]: any } = ANIM.Voxel or {}
local VM = ANIM.Polish.ViewModel
local BOW = Config.Combat.Bow
local SCALE = VM.Scale
local HIDDEN_ATTRIBUTE = ANIM.Polish.CutsceneAttribute
local UNDER_ACTION = ViewModelClips.BaseWeightUnderAction
local MODEL_NAME = "ViewModel"
local ARM_NAME = "Right Arm" -- the name CharacterSkin paints by
local ITEM_NAME = "ViewItem"
local HELD_NAME = "HeldItem"
local STEP_NAME = "ViewModel"
local LOOK_ATTRIBUTES = { "LookSkin", "LookHair", "LookEyes", "TeamColor" }
local STATS_WINDOW = ANIM.StatsWindowSeconds

type Key = { T: number, P: Vector3, R: Vector3, Ease: (number) -> number }
type Motion = {
	Name: string,
	Length: number,
	Loop: boolean,
	HoldLast: boolean,
	BlendIn: number,
	BlendOut: number,
	RefSpeed: number?,
	LoopFrom: number?,
	Keys: { Key },
}
type Top = {
	Motion: Motion,
	T: number,
	Rate: number,
	Blend: number,
	FromP: Vector3,
	FromR: Vector3,
	Out: number,
	Stopping: boolean,
}
type View = {
	Model: Model,
	Arm: Part,
	Character: Model,
	Item: BasePart?,
	Bow: BowRig.Set?,
	ItemId: string?,
	ItemGrip: CFrame,
	ItemRest: CFrame,
	ItemOffset: Vector3,
	ItemBlade: Vector3,
	Fist: Vector3,
	Shoulder: Vector3,
	LastFist: Vector3,
	LastTilt: CFrame,
}

local EASES: { [string]: (number) -> number } = {
	Linear = function(a: number): number
		return a
	end,
	In = function(a: number): number
		return a * a
	end,
	Out = function(a: number): number
		return 1 - (1 - a) * (1 - a)
	end,
	Sine = function(a: number): number
		return 0.5 - 0.5 * math.cos(a * math.pi)
	end,
}

local function vector(row: { number }): Vector3
	return Vector3.new(row[1], row[2], row[3])
end

local MOTIONS: { [string]: Motion } = {}
for name, raw in ViewModelClips.Motions do
	local keys: { Key } = {}
	for index, key in raw.Keys do
		keys[index] = { T = key.T, P = vector(key.P), R = vector(key.R), Ease = EASES[key.E] }
	end
	MOTIONS[name] = {
		Name = name,
		Length = raw.Length,
		Loop = raw.Loop,
		HoldLast = raw.HoldLast,
		BlendIn = raw.BlendIn,
		BlendOut = raw.BlendOut,
		RefSpeed = raw.RefSpeed,
		LoopFrom = raw.LoopFrom,
		Keys = keys,
	}
end

-- A rotation whose Y is `up` and whose Z is as near `facing` as can be.
local function basis(up: Vector3, facing: Vector3): CFrame
	local y = up.Unit
	local z = (facing - y * facing:Dot(y)).Unit
	return CFrame.fromMatrix(Vector3.zero, y:Cross(z), y, z)
end

-- The hand at rest, in camera space: a filed item's blade along ItemTip with its flat toward ItemFlatFacing. The
-- grip rows (Config.Inventory.HeldGripsVoxel) stand a flat item in the hand with a quarter turn about Y, and that
-- is undone here, so every item keeps its own row.
local BLADE_IN_MODEL = basis(VM.BladeInModel, Vector3.zAxis):Inverse()
local QUARTER_TURN = CFrame.Angles(0, math.rad(90), 0)

local ViewModel = {}

local view: View? = nil
local top: Top? = nil
local topP, topR = Vector3.zero, Vector3.zero -- what the top motion gave last frame
local topWeight = 0
local baseHeld = 0 -- how far a motion on top holds the base down: it lets go over FadeSeconds, not on one frame
local idleTime, walkTime, walkBlend = 0, 0, 0
local lastSwing = 0
local isBreaking: () -> boolean = function()
	return false
end
local drawSeconds: () -> number? = function()
	return nil
end
local fovBase: number? = nil -- the camera's own field of view, while a draw narrows it
local fovCamera: Camera? = nil
local fovPower = 0
local keepFov = false -- a check's control: the field of view stays where a draw left it
local statTotal, statSteps, statStart, statMs = 0, 0, os.clock(), 0
local initialized = false
local oldShowRule = false -- a check's control: first person judged by the camera's distance to the head

local function sample(motion: Motion, t: number): (Vector3, Vector3)
	local keys = motion.Keys
	local count = #keys
	if t <= 0 then
		return keys[1].P, keys[1].R
	end
	for index = 1, count - 1 do
		local a, b = keys[index], keys[index + 1]
		if t < b.T then
			local eased = a.Ease((t - a.T) / (b.T - a.T))
			return a.P:Lerp(b.P, eased), a.R:Lerp(b.R, eased)
		end
	end
	return keys[count].P, keys[count].R
end

-- A motion on top, from the pose the top was in: never a snap, however often it restarts.
local function startMotion(name: string, rate: number?, at: number?)
	top = {
		Motion = MOTIONS[name],
		T = at or 0,
		Rate = rate or 1,
		Blend = 0,
		FromP = topP,
		FromR = topR,
		Out = 0,
		Stopping = false,
	}
end

-- A weight going up to 1 over `seconds`. Some motions have no blend at all.
local function rise(value: number, dt: number, seconds: number): number
	return if seconds > 0 then math.min(1, value + dt / seconds) else 1
end

local function stepTop(dt: number)
	local current = top
	if not current then
		topP, topR, topWeight = Vector3.zero, Vector3.zero, 0
		return
	end
	local motion = current.Motion
	current.T += dt * current.Rate
	local loopFrom = if current.Rate > 0 then motion.LoopFrom else nil
	if loopFrom and GuiService.ReducedMotionEnabled then
		current.T = math.min(current.T, loopFrom) -- no tremble with reduced motion
	end
	if current.T >= motion.Length then
		if motion.Loop then
			current.T %= motion.Length
		elseif loopFrom then
			current.T = loopFrom + (current.T - motion.Length)
		else
			current.T = motion.Length
			if not motion.HoldLast then
				current.Stopping = true
			end
		end
	end
	if current.Stopping then
		current.Out = rise(current.Out, dt, motion.BlendOut)
		if current.Out >= 1 then
			top = nil
			topP, topR, topWeight = Vector3.zero, Vector3.zero, 0
			return
		end
	end
	current.Blend = rise(current.Blend, dt, motion.BlendIn)
	local p, r = sample(motion, current.T)
	local keep = 1 - current.Out
	topP = current.FromP:Lerp(p, current.Blend) * keep
	topR = current.FromR:Lerp(r, current.Blend) * keep
	topWeight = math.min(rise(topWeight, dt, motion.BlendIn), keep)
end

local function stepBase(dt: number, speed: number): (Vector3, Vector3)
	local idle, walk = MOTIONS.Idle, MOTIONS.Walk
	local goal = if speed >= ANIM.WalkThreshold then 1 else 0
	local change = dt / VM.FadeSeconds
	walkBlend = if goal > walkBlend
		then math.min(goal, walkBlend + change)
		else math.max(goal, walkBlend - change)
	local rate =
		math.clamp(speed / (walk.RefSpeed or ANIM.WalkRefSpeed), ANIM.RateMin, ANIM.RateMax)
	idleTime = (idleTime + dt) % idle.Length
	walkTime = (walkTime + dt * rate) % walk.Length
	local ip, ir = sample(idle, idleTime)
	local wp, wr = sample(walk, walkTime)
	return ip:Lerp(wp, walkBlend), ir:Lerp(wr, walkBlend)
end

local function itemScale(def: any): number
	return SCALE * (VM.ItemScale[def.Tool] or VM.ItemScale[def.Kind] or VM.ItemScale.Default)
end

local function setFlags(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	part.LocalTransparencyModifier = 0
end

-- Each face of the arm keeps to the skin of its cell, by the rows' note.
local function cropArm(arm: Part)
	for _, child in arm:GetChildren() do
		if child:IsA("Texture") and child.Face == Enum.NormalId.Bottom then
			local cellU = arm.Size.X / child.StudsPerTileU
			local cellV = arm.Size.Z / child.StudsPerTileV
			local firstU = child.OffsetStudsU / child.StudsPerTileU + cellU * VM.ArmCellInset
			local firstV = child.OffsetStudsV / child.StudsPerTileV + cellV * VM.ArmCapSleeve
			child.StudsPerTileU = arm.Size.X / (cellU * (1 - 2 * VM.ArmCellInset))
			child.StudsPerTileV = arm.Size.Z / (cellV * (1 - VM.ArmCapSleeve - VM.ArmCellInset))
			child.OffsetStudsU = firstU * child.StudsPerTileU
			child.OffsetStudsV = firstV * child.StudsPerTileV
		elseif child:IsA("Texture") and child.Face ~= Enum.NormalId.Top then
			child.StudsPerTileV *= 1 + VM.ArmCellInset
			child.OffsetStudsV *= 1 + VM.ArmCellInset
		end
	end
end

local function paintArm(current: View)
	local character = current.Character
	local real = character:FindFirstChild(ARM_NAME)
	if real and real:IsA("BasePart") then
		current.Arm.Color = real.Color
	end
	for _, name in LOOK_ATTRIBUTES do
		current.Model:SetAttribute(name, character:GetAttribute(name))
	end
	CharacterSkin.Apply(current.Model)
	cropArm(current.Arm)
end

-- The copy of what the character holds. The grip is the weld's, in the hand's own frame, at this hand's scale.
local function setItem(current: View, held: Instance?, first: boolean)
	local itemId = if held then held:GetAttribute("Item") else nil
	local id: string? = if type(itemId) == "string" then itemId else nil
	if id == current.ItemId then
		return
	end
	if current.Item then
		current.Item:Destroy()
		current.Item = nil
	end
	current.Bow = nil
	current.ItemId = id
	local def = if id then (Items :: any)[id] else nil
	current.Fist, current.Shoulder = VM.FistPosition, VM.Shoulder
	if held and held:IsA("BasePart") and type(def) == "table" then
		local part: BasePart? = nil
		if def.Kind == "Block" and def.Block then
			part = BlockCube.BuildTextured(def.Block, INV.HeldBlockSize * itemScale(def))
		else
			part = held:Clone()
			if part then
				part.Size *= itemScale(def)
				for _, child in part:GetChildren() do
					-- The joint, and BowRig's string on the character's bow: this one gets its own.
					if child:IsA("JointInstance") or child:IsA("BasePart") then
						child:Destroy()
					end
				end
			end
		end
		local weld = held:FindFirstChildWhichIsA("Weld")
		if part and weld then
			local hand = current.Character:FindFirstChild(ARM_NAME)
			local handY = if hand and hand:IsA("BasePart") then hand.Size.Y else 0
			local grip = CFrame.new(0, handY / 2, INV.HeldGripForward) * weld.C0
			local fromFist = grip * weld.C1:Inverse()
			current.ItemGrip = CFrame.new(fromFist.Position * itemScale(def)) * fromFist.Rotation
			local rest = VM.KindRest[def.Tool] or VM.KindRest[def.Kind]
			current.Fist = rest and rest.Fist or VM.HoldFistPosition
			current.Shoulder = rest and rest.Shoulder or VM.HoldShoulder
			current.ItemBlade = (rest and (rest.Head or rest.Tip) or VM.ItemTip).Unit
			if rest and rest.Head and rest.Limb then
				local head = rest.Head.Unit
				local limb = (rest.Limb - head * rest.Limb:Dot(head)).Unit
				current.ItemRest = CFrame.fromMatrix(Vector3.zero, head, limb, head:Cross(limb))
					* fromFist.Rotation:Inverse()
			elseif rest and rest.Yaw then
				current.ItemRest = CFrame.Angles(0, math.rad(rest.Yaw), 0)
			elseif rest and rest.Tip and rest.Facing then
				local turn = if rest.Turn
					then CFrame.Angles(0, math.rad(rest.Turn), 0)
					else grip.Rotation:Inverse()
				current.ItemRest = basis(rest.Tip, rest.Facing) * BLADE_IN_MODEL * turn
			else
				current.ItemRest = basis(VM.ItemTip, VM.ItemFlatFacing)
					* BLADE_IN_MODEL
					* QUARTER_TURN
			end
			current.ItemOffset = (
				VM.ItemOffset[def.Tool]
				or VM.ItemOffset[def.Kind]
				or Vector3.zero
			) * SCALE
			part.Name = ITEM_NAME
			setFlags(part)
			part.Parent = current.Model
			current.Item = part
			if def.Kind == "Gun" then
				current.Bow = BowRig.Build(part)
			end
		elseif part then
			part:Destroy()
		end
	end
	if not first then
		startMotion("Equip")
	end
end

local function restoreFov()
	local camera = fovCamera
	if camera and fovBase and not keepFov then
		camera.FieldOfView = fovBase
	end
	fovBase, fovCamera, fovPower = nil, nil, 0
end

-- The field of view for how far the bow is drawn. It follows the draw in and eases back out.
local function stepFov(camera: Camera, seconds: number?, dt: number)
	local goal = if seconds and not GuiService.ReducedMotionEnabled
		then BowFlight.Power(seconds)
		else 0
	if goal > 0 and not fovBase then
		fovBase, fovCamera = camera.FieldOfView, camera
	end
	local base = fovBase
	if not base then
		return
	end
	fovPower = math.max(goal, fovPower - dt / BOW.FovEaseSeconds)
	if fovPower <= 0 then
		restoreFov()
	else
		camera.FieldOfView = base * (1 - BOW.FovNarrow * fovPower * fovPower)
	end
end

-- The hand follows Interact's draw. A still for a check has rate 0, and is left alone.
local function stepBow(seconds: number?)
	local draw = MOTIONS.BowDraw
	local playing = top
	if seconds then
		if not playing or playing.Motion ~= draw or playing.Stopping then
			startMotion(draw.Name, 1 / BOW.FullDrawSeconds, seconds / BOW.FullDrawSeconds)
		end
	elseif playing and playing.Motion == draw and playing.Rate > 0 then
		startMotion("BowRelease")
	end
end

local function hide()
	restoreFov()
	local current = view
	if current then
		view = nil
		current.Model:Destroy()
	end
	top = nil
	topP, topR, topWeight = Vector3.zero, Vector3.zero, 0
	baseHeld = 0
	walkBlend = 0
end

local function show(character: Model, camera: Camera)
	local model = Instance.new("Model")
	model.Name = MODEL_NAME
	local arm = Instance.new("Part")
	arm.Name = ARM_NAME
	arm.Size = Vector3.new(VM.ArmThickness, VM.ArmLength, VM.ArmThickness) * SCALE
	arm.Material = Enum.Material.SmoothPlastic
	arm.TopSurface = Enum.SurfaceType.Smooth
	arm.BottomSurface = Enum.SurfaceType.Smooth
	setFlags(arm)
	arm.Parent = model
	local current: View = {
		Model = model,
		Arm = arm,
		Character = character,
		Item = nil,
		Bow = nil,
		ItemId = nil,
		ItemGrip = CFrame.identity,
		ItemRest = CFrame.identity,
		ItemOffset = Vector3.zero,
		ItemBlade = VM.ItemTip.Unit,
		Fist = VM.FistPosition,
		Shoulder = VM.Shoulder,
		LastFist = Vector3.zero,
		LastTilt = CFrame.identity,
	}
	paintArm(current)
	view = current
	setItem(current, character:FindFirstChild(HELD_NAME), true)
	model.Parent = camera
end

local function place(current: View, camera: Camera, p: Vector3, r: Vector3)
	local cameraFrame = camera.CFrame
	current.LastFist = (current.Fist + p) * SCALE
	local fist = cameraFrame:PointToWorldSpace(current.LastFist)
	local item = current.Item
	if item then
		local tilt = CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
		current.LastTilt = tilt
		item.CFrame = CFrame.new(fist)
			* cameraFrame.Rotation
			* tilt
			* CFrame.new(current.ItemOffset)
			* current.ItemRest
			* current.ItemGrip
	end
	-- The arm takes no R: it is aimed from the fist at a fixed point off the screen, so it never stands up in view.
	local shoulder = cameraFrame:PointToWorldSpace(current.Shoulder * SCALE)
	local y = (shoulder - fist).Unit
	local up = cameraFrame.UpVector
	local z = (up - y * up:Dot(y)).Unit
	current.Arm.CFrame = CFrame.fromMatrix(fist, y:Cross(z), y, z)
		* CFrame.new(0, VM.ArmLength * SCALE / 2, 0)
end

local function wantedHere(camera: Camera?, character: Model?, humanoid: Humanoid?): boolean
	if not camera or not character or not humanoid or humanoid.Health <= 0 then
		return false
	end
	if player:GetAttribute(HIDDEN_ATTRIBUTE) == true then
		return false
	end
	if oldShowRule then
		local head = character:FindFirstChild("Head")
		return head ~= nil
			and head:IsA("BasePart")
			and (camera.CFrame.Position - head.Position).Magnitude <= VM.ShowDistance
	end
	-- The zoom and not the head: a third-person clip on the rig swings the head a stud and more from the camera.
	return (camera.CFrame.Position - camera.Focus.Position).Magnitude <= VM.ShowDistance
end

local function step(dt: number)
	local started = os.clock()
	local camera = workspace.CurrentCamera
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not camera or not character or not wantedHere(camera, character, humanoid) then
		if view then
			hide()
		end
		return
	end
	if view and view.Character ~= character then
		hide()
	end
	if not view then
		show(character, camera)
	end
	local current = view :: View
	setItem(current, character:FindFirstChild(HELD_NAME), false)
	if isBreaking() then
		local playing = top
		if not playing or playing.Stopping then
			startMotion("Mine")
		end
	else
		local playing = top
		if playing and playing.Motion.Name == "Mine" then
			playing.Stopping = true
		end
	end
	local seconds = drawSeconds()
	stepBow(seconds)
	stepFov(camera, seconds, dt)
	local root = character:FindFirstChild("HumanoidRootPart")
	local v = if root and root:IsA("BasePart") then root.AssemblyLinearVelocity else Vector3.zero
	local speed = Vector3.new(v.X, 0, v.Z).Magnitude
	stepTop(dt)
	local baseP, baseR = stepBase(dt, speed)
	baseHeld = math.max(topWeight, baseHeld - dt / VM.FadeSeconds)
	local keep = (1 + (UNDER_ACTION - 1) * baseHeld)
		* (if GuiService.ReducedMotionEnabled then VM.ReducedBob else 1)
	place(current, camera, baseP * keep + topP, baseR * keep + topR)
	if current.Bow then
		BowRig.Place(current.Bow, seconds)
	end
	local finished = os.clock()
	statTotal += finished - started
	statSteps += 1
	if finished - statStart >= STATS_WINDOW then
		statMs = statTotal / statSteps * 1000
		statTotal, statSteps, statStart = 0, 0, finished
	end
end

local function onLocalAction(clipId: string)
	if not view then
		return
	end
	if clipId == "Swing" then
		local now = os.clock()
		if now - lastSwing >= PACK.SwingMinPlaySeconds then
			lastSwing = now
			startMotion("Swing")
		end
	elseif clipId == "BlockPlace" then
		startMotion("Place")
	elseif clipId == "Eat" then
		startMotion("Eat")
	end
end

-- A check's still: one motion held at `at` seconds, or nothing with no name.
function ViewModel.DebugPose(name: string?, at: number?)
	if name then
		startMotion(name, 0, at)
	else
		top = nil
	end
end

-- A check's retune: the next frame builds the item again from the Config rows as they are now.
function ViewModel.DebugRebuild()
	local current = view
	if current then
		current.ItemId = "?"
		paintArm(current)
	end
end

-- A check's control: on, first person is judged the way that lost the hand at the end of a swing. Studio only.
function ViewModel._OldShowRule(on: boolean)
	oldShowRule = on and Config.IsStudio
end

-- A check's control: on, nothing puts the field of view back. Studio only.
function ViewModel._KeepFov(on: boolean)
	keepFov = on and Config.IsStudio
end

-- The item and the arm in camera space, for the checks that judge the pose by numbers.
function ViewModel.DebugFrames(): { [string]: any }?
	local camera = workspace.CurrentCamera
	local current = view
	local item = if current then current.Item else nil
	if not camera or not current or not item then
		return nil
	end
	return {
		id = current.ItemId,
		item = camera.CFrame:ToObjectSpace(item.CFrame),
		size = item.Size,
		arm = camera.CFrame:ToObjectSpace(current.Arm.CFrame),
		armSize = current.Arm.Size,
		fist = current.LastFist,
		blade = current.LastTilt:VectorToWorldSpace(current.ItemBlade),
		bow = current.Bow,
	}
end

-- What a check can read: is it up, what holds it up, and what is under the camera right now.
function ViewModel.Debug(): { [string]: any }
	local camera = workspace.CurrentCamera
	local model = if camera then camera:FindFirstChild(MODEL_NAME) else nil
	local parts: { [string]: { [string]: any } } = {}
	local count = 0
	for _, part in if model then model:GetDescendants() else {} do
		if part:IsA("BasePart") then
			count += 1
			parts[part.Name] = {
				query = part.CanQuery,
				touch = part.CanTouch,
				collide = part.CanCollide,
				shadow = part.CastShadow,
				anchored = part.Anchored,
				textures = #part:GetChildren(),
				parent = part.Parent and part.Parent.Name or "",
			}
		end
	end
	local current = view
	local playing = top
	return {
		shown = current ~= nil,
		models = if camera and model then 1 else 0,
		partCount = count,
		parts = parts,
		item = if current then current.ItemId else nil,
		motion = if playing then playing.Motion.Name else nil,
		ms = statMs,
	}
end

function ViewModel.Init(interact: any)
	if initialized then
		return
	end
	initialized = true
	isBreaking = interact.IsBreaking
	drawSeconds = interact.DrawSeconds
	interact.OnLocalAction(onLocalAction)
	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Camera.Value + 1, step)
end

return ViewModel
