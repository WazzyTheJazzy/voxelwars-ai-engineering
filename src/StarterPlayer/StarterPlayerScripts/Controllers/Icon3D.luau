--!strict
--[[
	Icon3D (client)
	===============
	Live 3D icons: a pooled ViewportFrame on an existing ImageLabel, showing the model Shared.KitAssets gives for
	<key> (ReplicatedStorage.Assets.Models.<key> with Theme.KitArt off) or a character rig. Display only.
	  Mount(host, key, opts?)  { Motion, Priority, Static, NoHover }. False when the key has no model, and
	                           the host keeps its image. The image also shows until the model has loaded,
	                           and comes back if the model fails, so a missing model never leaves a blank.
	                           Static: holds its pose unless hovered or Priority, so it costs no frame
	  Play(host, shot)         a one-shot from Theme.Voxel3D.Shots: Settle, Bump or PopSpin
	  BindGrid(scroller)       a panel's scrolling grid: a card mounts only while its row is in view
	  KindOf(key)              "mesh", "cube", "head" or nil: what Mount would show
	  MountRig(host, key, look, clip?, prop?, gearClass?)  a RigPreview portrait in the same budget; prop is an
	                           Assets.Models key for its right hand, gearClass the class whose gear it wears
	  Release(host), BindTree(root), ReleaseTree(root), Debug() -> { live, animating, pooled }
	  SetPaused(on)            nothing moves while the panels are hidden for the chest cutscene
	UIKit.SetIcon reaches this through a hook set in Init, because UIKit must not require it. The hook
	only mounts inside a bound tree, so only the surfaces this slice names go 3D.

	One Heartbeat loop, connected only while something can move. At most Theme.Voxel3D.MaxAnimating
	icons move at once (LowEndMaxAnimating on a low-end device): hovered or priority hosts first, and
	the rest take turns for TurnSeconds. The others hold their three-quarter pose. A portrait counts,
	and AnimationPlayer skips a rig that is not on its turn.
	On a low-end device (Theme.Voxel3D.LowEndUseAtlas) nothing mounts, and every host keeps its v4 atlas image.
	A block with no filed mesh is a textured cube, and a Skin, Hair or Eyes row is a lone head.
	A card shows a cape's outside: a CapeMesh_ part, and with Theme.KitArt on a kit Model whose KitSlot is in
	Theme.Voxel3D.BackOutSlots, turns half round. Studio only: _SetBackOutSlots(set?) (nil = the Theme row).
]]

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BlockCube = require(Shared:WaitForChild("BlockCube"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local RigPreview = require(script.Parent:WaitForChild("RigPreview"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local TOKENS = Theme.Voxel3D
local COSMETICS = Config.Meta.Cosmetics
local ATTR_ICON = "IconKey"
local TWO_PI = 2 * math.pi
local OUTLINE_CORNERS = {
	Vector3.new(1, 1, 1),
	Vector3.new(1, 1, -1),
	Vector3.new(1, -1, 1),
	Vector3.new(1, -1, -1),
}
local IDENTITY = CFrame.identity
-- A kit Model's KitSlot, read only while Theme.KitArt is on (Slice 10 decision 14): with it off no card turns.
local SLOT_ATTRIBUTE: string? = if Theme.KitArt.Enabled then Theme.KitArt.Attributes.Slot else nil

export type MountOptions = {
	Motion: string?,
	Priority: boolean?,
	Static: boolean?,
	NoHover: boolean?,
}
type Grid = { Scroller: ScrollingFrame, Queued: boolean, Connections: { RBXScriptConnection } }
type Slot = { Viewport: ViewportFrame, Camera: Camera, World: WorldModel }
type Entry = {
	Host: ImageLabel,
	Key: string,
	Slot: Slot,
	Model: Instance?,
	Rig: Model?,
	Rest: CFrame,
	Extent: number,
	Motion: string,
	Priority: boolean,
	Static: boolean,
	Shot: string?,
	ShotClock: number,
	Hover: boolean,
	Ready: boolean,
	Animating: boolean,
	Phase: number,
	Offset: CFrame,
	SettleLeft: number,
	HostTransparency: number,
	Connections: { RBXScriptConnection },
}

local Icon3D = {}

local live: { [ImageLabel]: Entry } = {}
local order: { Entry } = {}
local pool: { Slot } = {}
local bound: { [Instance]: boolean } = {}
local grids: { [ScrollingFrame]: Grid } = {}
local loaded: { [string]: boolean } = {}
local forcedLowEnd = false
local loop: RBXScriptConnection? = nil
local paused = false
local dirty = false
local cursor = 0
local turnClock = 0
local warned: { [string]: boolean } = {}
local backOutOverride: { [string]: boolean }? = nil -- the Studio-only override of Theme.Voxel3D.BackOutSlots

local function warnOnce(text: string)
	if not warned[text] then
		warned[text] = true
		warn("[Icon3D] " .. text)
	end
end

local function templateFor(modelKey: string): Instance?
	local template = KitAssets.Model(modelKey)
	if template and (template:IsA("BasePart") or template:IsA("Model")) then
		return template
	end
	return nil
end

local function isLowEnd(): boolean
	return forcedLowEnd or RewardFx.IsLowEnd()
end

local function atlasOnly(): boolean
	return TOKENS.LowEndUseAtlas and isLowEnd()
end

-- A Skin, Hair or Eyes row, by its Cos_ key.
local function lookRow(key: string): any
	local row = COSMETICS.Rows[string.sub(key, 5)]
	if string.sub(key, 1, 4) == "Cos_" and row and table.find(COSMETICS.LookSlots, row.Slot) then
		return row
	end
	return nil
end

-- A block with no filed mesh, by its Item_ key.
local function cubeBlock(key: string): string?
	local id = string.sub(key, 6)
	local item = if string.sub(key, 1, 5) == "Item_" then (Items :: any)[id] else nil
	return if type(item) == "table" and item.Kind == "Block" then id else nil
end

local function isFlat(key: string): boolean
	for _, prefix in TOKENS.FlatPrefixes do
		if string.sub(key, 1, #prefix) == prefix then
			return true
		end
	end
	return false
end

local function newModel(key: string): Instance?
	if isFlat(key) then
		return nil
	end
	local template = templateFor(TOKENS.ModelKeys[key] or key)
	if template then
		return template:Clone()
	end
	local row = lookRow(key)
	if row then
		return RigPreview.HeadItem(row, TOKENS.HeadItemSize)
	end
	local block = cubeBlock(key)
	return if block then BlockCube.BuildTextured(block, TOKENS.CubeStuds) else nil
end

local function newSlot(): Slot
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Icon3D"
	viewport.BackgroundTransparency = 1
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.Ambient = TOKENS.Ambient
	viewport.LightColor = TOKENS.LightColor
	viewport.LightDirection = TOKENS.LightDirection
	viewport.ZIndex = TOKENS.ViewportZIndex
	local camera = Instance.new("Camera")
	camera.FieldOfView = TOKENS.CameraFov
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	local world = Instance.new("WorldModel")
	world.Parent = viewport
	return { Viewport = viewport, Camera = camera, World = world }
end

local function takeSlot(host: ImageLabel): Slot
	local slot = table.remove(pool) or newSlot()
	-- A slot whose host went with an ancestor is locked out of any parent, so it is left behind.
	while not pcall(function()
		slot.Viewport.Parent = host
	end) do
		slot = table.remove(pool) or newSlot()
	end
	slot.Viewport.Visible = false
	slot.Viewport.ImageColor3 = host.ImageColor3
	return slot
end

local function returnSlot(slot: Slot)
	slot.World:ClearAllChildren()
	slot.Viewport.Visible = false
	-- A host that is being destroyed takes its children with it, so that slot cannot come back.
	local returned = pcall(function()
		slot.Viewport.Parent = nil
	end)
	if returned then
		table.insert(pool, slot)
	end
end

local function setOffset(entry: Entry, offset: CFrame)
	entry.Offset = offset
	local model = entry.Model
	if model and model:IsA("BasePart") then
		model.CFrame = offset * entry.Rest
	elseif model and model:IsA("Model") then
		model:PivotTo(offset * entry.Rest)
	end
end

-- Motion rows are Theme.Voxel3D.Motions; Rise is a share of the model's size.
local function motionOffset(entry: Entry): CFrame
	local row = TOKENS.Motions[entry.Motion]
	local t = entry.Phase
	if entry.Motion == "Spin" then
		return CFrame.Angles(0, math.rad(row.DegreesPerSecond) * t, 0)
	end
	local wave = math.sin(t / row.Seconds * TWO_PI)
	if entry.Motion == "Bob" then
		return CFrame.new(0, wave * row.Rise * entry.Extent, 0)
			* CFrame.Angles(0, math.rad(row.Degrees) * wave, 0)
	elseif entry.Motion == "Swing" then
		return CFrame.Angles(0, 0, math.rad(row.Degrees) * wave)
	elseif entry.Motion == "Bounce" then
		return CFrame.new(0, math.abs(wave) * row.Rise * entry.Extent, 0)
	elseif entry.Motion == "Flap" then
		return CFrame.Angles(math.rad(row.Degrees) * wave, 0, 0)
	end
	return CFrame.Angles(math.rad(row.Degrees) * wave * 0.5, 0, math.rad(row.Degrees) * wave)
end

-- A one-shot's offset at alpha, 0 to 1.
local function shotOffset(entry: Entry, name: string, alpha: number): CFrame
	local row = TOKENS.Shots[name]
	if name == "Settle" then
		return CFrame.Angles(
			0,
			math.rad(row.Degrees) * (1 - alpha) * math.sin(alpha * row.Waves * TWO_PI),
			0
		)
	elseif name == "Bump" then
		return CFrame.new(
			TOKENS.CameraFrom.Unit * row.Share * entry.Extent * math.sin(alpha * math.pi)
		)
	end
	return CFrame.Angles(0, TWO_PI * row.Turns * (1 - (1 - alpha) ^ 3), 0)
end

local function setAnimating(entry: Entry, on: boolean)
	if entry.Animating == on then
		return
	end
	entry.Animating = on
	if entry.Rig then
		AnimationPlayer.SetPaused(entry.Rig, not on)
	elseif not on then
		entry.SettleLeft = TOKENS.SettleSeconds
	end
end

local function budget(): number
	return if isLowEnd() then TOKENS.LowEndMaxAnimating else TOKENS.MaxAnimating
end

-- Hovered or priority hosts first, then the rest in turn from the cursor.
local function retake()
	dirty = false
	local limit = budget()
	local chosen: { [Entry]: boolean } = {}
	local taken = 0
	for _, entry in order do
		if taken < limit and entry.Ready and (entry.Hover or entry.Priority) then
			chosen[entry] = true
			taken += 1
		end
	end
	local count = #order
	for offset = 0, count - 1 do
		if taken >= limit then
			break
		end
		local entry = order[(cursor + offset) % count + 1]
		if entry.Ready and not chosen[entry] and not entry.Static then
			chosen[entry] = true
			taken += 1
		end
	end
	if count > 0 then
		cursor = (cursor + limit) % count
	end
	for _, entry in order do
		setAnimating(entry, chosen[entry] == true)
	end
end

-- Whether anything could move next frame. Icons that all hold their pose cost no frame at all.
local function needsLoop(): boolean
	if dirty then
		return true
	end
	for _, entry in order do
		if
			not entry.Static
			or entry.Hover
			or entry.Priority
			or entry.Shot
			or entry.SettleLeft > 0
		then
			return true
		end
	end
	return false
end

local function step(deltaTime: number)
	if paused then
		return
	end
	turnClock += deltaTime
	if dirty or turnClock >= TOKENS.TurnSeconds then
		turnClock = 0
		retake()
	end
	for _, entry in order do
		if entry.Rig then
			continue
		elseif entry.Shot then
			local row = TOKENS.Shots[entry.Shot]
			entry.ShotClock += deltaTime
			local alpha = math.min(1, entry.ShotClock / row.Seconds)
			setOffset(entry, shotOffset(entry, entry.Shot, alpha))
			if alpha >= 1 then
				entry.Shot = nil
				setOffset(entry, IDENTITY)
			end
		elseif entry.Animating then
			entry.Phase += deltaTime
			setOffset(entry, motionOffset(entry))
		elseif entry.SettleLeft > 0 then
			-- Back to the three-quarter pose, from wherever its turn ended.
			local alpha = math.min(1, deltaTime / entry.SettleLeft)
			entry.SettleLeft -= deltaTime
			setOffset(entry, entry.Offset:Lerp(IDENTITY, alpha))
			if entry.SettleLeft <= 0 then
				entry.Phase = 0
			end
		end
	end
	if loop and not needsLoop() then
		loop:Disconnect()
		loop = nil
	end
end

local function syncLoop()
	local wanted = needsLoop()
	if wanted and not loop then
		turnClock = 0
		loop = RunService.Heartbeat:Connect(step)
	elseif not wanted and loop then
		loop:Disconnect()
		loop = nil
	end
end

local function release(entry: Entry)
	local host = entry.Host
	if live[host] ~= entry then
		return
	end
	live[host] = nil
	local index = table.find(order, entry)
	if index then
		table.remove(order, index)
	end
	for _, connection in entry.Connections do
		connection:Disconnect()
	end
	if entry.Rig then
		RigPreview.Clear(entry.Slot.Viewport)
	end
	host.ImageTransparency = entry.HostTransparency
	returnSlot(entry.Slot)
	dirty = true
	syncLoop()
end

local function showEntry(entry: Entry)
	entry.Ready = true
	entry.Slot.Viewport.Visible = true
	entry.Host.ImageTransparency = 1
	dirty = true
	syncLoop()
end

local function newEntry(host: ImageLabel, key: string, motion: string, options: MountOptions): Entry
	local entry: Entry = {
		Host = host,
		Key = key,
		Slot = takeSlot(host),
		Model = nil,
		Rig = nil,
		Rest = IDENTITY,
		Extent = 1,
		Motion = motion,
		Priority = options.Priority == true,
		Static = options.Static == true,
		Shot = nil,
		ShotClock = 0,
		Hover = false,
		Ready = false,
		Animating = false,
		Phase = 0,
		Offset = IDENTITY,
		SettleLeft = 0,
		HostTransparency = host.ImageTransparency,
		Connections = {},
	}
	local function setHover(on: boolean)
		entry.Hover = on
		dirty = true
		syncLoop()
	end
	if options.NoHover ~= true then
		table.insert(
			entry.Connections,
			host.MouseEnter:Connect(function()
				setHover(true)
			end)
		)
		table.insert(
			entry.Connections,
			host.MouseLeave:Connect(function()
				setHover(false)
			end)
		)
	end
	table.insert(
		entry.Connections,
		host.Destroying:Once(function()
			release(entry)
		end)
	)
	live[host] = entry
	table.insert(order, entry)
	syncLoop()
	return entry
end

-- A model centred on the origin, with a camera that fits it from the three-quarter side.
local function placeModel(entry: Entry, clone: Instance)
	local size: Vector3
	if clone:IsA("Model") then
		local box, extents = clone:GetBoundingBox()
		size = extents
		entry.Rest = clone:GetPivot():ToObjectSpace(box):Inverse()
		-- A kit cape's outside is its back too, so a Model whose slot is in the set turns half round.
		local slot = if SLOT_ATTRIBUTE then clone:GetAttribute(SLOT_ATTRIBUTE) else nil
		if type(slot) == "string" and (backOutOverride or TOKENS.BackOutSlots)[slot] then
			entry.Rest = CFrame.Angles(0, math.pi, 0) * entry.Rest
		end
	else
		local part = clone :: BasePart
		size = part.Size
		-- A filed mesh's own frame is turned from its pivot's, and the pivot's front is the model's front.
		entry.Rest = part:GetPivot().Rotation:ToObjectSpace(part.CFrame.Rotation)
		if string.sub(part.Name, 1, #TOKENS.BackOutPrefix) == TOKENS.BackOutPrefix then
			entry.Rest = CFrame.Angles(0, math.pi, 0) * entry.Rest
		end
	end
	local palette = Theme.Art.VoxelPalette
	local parts = clone:GetDescendants()
	table.insert(parts, clone)
	for _, inst in parts do
		if inst:IsA("BasePart") then
			inst.Anchored = true
			if inst:IsA("MeshPart") and palette and palette ~= "" and inst.TextureID == "" then
				inst.TextureID = palette
			end
		end
	end
	entry.Model = clone
	entry.Extent = math.max(size.X, size.Y, size.Z)
	setOffset(entry, IDENTITY)
	clone.Parent = entry.Slot.World
	local absolute = entry.Host.AbsoluteSize
	local aspect = if absolute.Y > 0 and absolute.X > 0 then absolute.X / absolute.Y else 1
	local radius = size.Magnitude / 2
	local halfFov = math.rad(TOKENS.CameraFov) / 2
	local from = TOKENS.CameraFrom.Unit
	local distance = radius * TOKENS.CameraMargin / math.sin(halfFov)
	if aspect < 1 then
		distance /= aspect
	end
	if entry.Motion ~= "Spin" then
		-- Only a full turn needs the whole sphere clear; anything else fits its outline, so a thin item fills
		-- its well. Near corners draw larger, so the depth of the box goes on top.
		local view = CFrame.lookAt(from, Vector3.zero)
		local half = size / 2
		local reach = 0
		for _, sign in OUTLINE_CORNERS do
			local corner = view:VectorToObjectSpace(half * sign)
			reach = math.max(reach, math.abs(corner.Y), math.abs(corner.X) / aspect)
		end
		distance = reach * TOKENS.FitMargin / math.tan(halfFov) + radius
	end
	entry.Slot.Camera.CFrame = CFrame.lookAt(from * distance, Vector3.zero)
end

local function loadModel(entry: Entry, clone: Instance)
	local failed = false
	pcall(ContentProvider.PreloadAsync, ContentProvider, { clone }, function(_, status)
		if status == Enum.AssetFetchStatus.Failure then
			failed = true
		end
	end)
	if live[entry.Host] ~= entry then
		return
	end
	if failed then
		warnOnce("model failed to load: " .. entry.Key)
		release(entry)
	else
		loaded[entry.Key] = true
		showEntry(entry)
	end
end

function Icon3D.Release(host: ImageLabel)
	local entry = live[host]
	if entry then
		release(entry)
	end
end

function Icon3D.Mount(host: ImageLabel, key: string, opts: MountOptions?): boolean
	if not TOKENS.Enabled or not host or not host:IsA("ImageLabel") or atlasOnly() then
		return false
	end
	if host.Parent and TOKENS.FlatHostParents[host.Parent.Name] then
		return false -- a chip this small reads as well on its v4 image, and saves a viewport
	end
	local options: MountOptions = opts or {}
	local existing = live[host]
	if existing and existing.Key == key then
		if options.Priority ~= nil and options.Priority ~= existing.Priority then
			existing.Priority = options.Priority
			dirty = true
			syncLoop()
		end
		host.Visible = true -- a key with no image: SetIcon has just hidden the label
		return true
	end
	if existing then
		release(existing)
	end
	local clone = newModel(key)
	if not clone then
		return false
	end
	local modelKey = TOKENS.ModelKeys[key] or key
	local motion = options.Motion or TOKENS.KeyMotion[modelKey] or TOKENS.DefaultMotion
	if not TOKENS.Motions[motion] then
		motion = TOKENS.DefaultMotion
	end
	local entry = newEntry(host, key, motion, options)
	host.Visible = true
	placeModel(entry, clone)
	-- A re-render has the model already. A block's cube has its colour and no image behind it to wait on.
	if loaded[key] or clone:IsA("Part") then
		showEntry(entry)
	else
		task.spawn(loadModel, entry, clone)
	end
	return true
end

function Icon3D.Play(host: Instance?, shot: string)
	local entry = if host and host:IsA("ImageLabel") then live[host] else nil
	if entry and not entry.Rig and TOKENS.Shots[shot] and not RewardFx.IsReducedMotion() then
		entry.Shot = shot
		entry.ShotClock = 0
		syncLoop()
	end
end

function Icon3D.KindOf(key: string): string?
	if isFlat(key) then
		return nil
	elseif templateFor(TOKENS.ModelKeys[key] or key) then
		return "mesh"
	elseif lookRow(key) then
		return "head"
	end
	return if cubeBlock(key) then "cube" else nil
end

function Icon3D.MountRig(
	host: ImageLabel,
	key: string,
	look: any,
	clipName: string?,
	propKey: string?,
	gearClass: string?
): boolean
	if not TOKENS.Enabled or not host or not host:IsA("ImageLabel") or atlasOnly() then
		return false
	end
	local existing = live[host]
	if existing and existing.Key == key then
		return true
	end
	if existing then
		release(existing)
	end
	local rig = RigPreview.Clone(look, gearClass)
	if not rig then
		return false
	end
	rig.Name = key
	if propKey then
		RigPreview.AddProp(rig, propKey)
	end
	local entry = newEntry(host, key, TOKENS.DefaultMotion, {})
	entry.Rig = rig
	RigPreview.Show(entry.Slot.Viewport, entry.Slot.World, rig, TOKENS.PortraitCamera)
	AnimationPlayer.SetPaused(rig, true)
	AnimationPlayer.Play(rig, clipName or key, { Loop = true })
	showEntry(entry)
	return true
end

local function isBound(host: Instance): boolean
	for root in bound do
		if host:IsDescendantOf(root) then
			return true
		end
	end
	return false
end

local function inGrid(host: Instance): boolean
	for scroller in grids do
		if host:IsDescendantOf(scroller) then
			return true
		end
	end
	return false
end

local function onSetIcon(host: ImageLabel, key: string)
	local existing = live[host]
	if existing and existing.Key == key then
		host.Visible = true -- a key with no image: SetIcon has just hidden the label
		return
	end
	if existing then
		release(existing)
	end
	if key ~= "" and isBound(host) and not inGrid(host) then
		Icon3D.Mount(host, key)
	end
end

-- Mounts every ImageLabel with an IconKey that has a model. SetIcon keeps a bound tree in step.
function Icon3D.BindTree(root: Instance)
	if not TOKENS.Enabled then
		return
	end
	bound[root] = true
	for _, inst in root:GetDescendants() do
		if inst:IsA("ImageLabel") and not inGrid(inst) then
			local key = inst:GetAttribute(ATTR_ICON)
			if type(key) == "string" and key ~= "" then
				Icon3D.Mount(inst, key)
			end
		end
	end
end

local function refreshGrid(grid: Grid)
	local scroller = grid.Scroller
	if grids[scroller] ~= grid then
		return
	end
	local top = scroller.AbsolutePosition.Y
	local bottom = top + scroller.AbsoluteSize.Y
	for _, cell in scroller:GetChildren() do
		local host = cell:FindFirstChild("Icon")
		if cell:IsA("GuiObject") and host and host:IsA("ImageLabel") then
			local key = host:GetAttribute(ATTR_ICON)
			local y = cell.AbsolutePosition.Y
			if
				y + cell.AbsoluteSize.Y > top
				and y < bottom
				and type(key) == "string"
				and key ~= ""
			then
				Icon3D.Mount(host, key)
			else
				Icon3D.Release(host)
			end
		end
	end
end

-- A layout places new cards between frames, so the second Heartbeat reads the right positions.
local function queueGrid(grid: Grid)
	if not grid.Queued then
		grid.Queued = true
		RunService.Heartbeat:Once(function()
			RunService.Heartbeat:Once(function()
				grid.Queued = false
				refreshGrid(grid)
			end)
		end)
	end
end

function Icon3D.BindGrid(scroller: Instance?)
	if
		not TOKENS.Enabled
		or not scroller
		or not scroller:IsA("ScrollingFrame")
		or grids[scroller]
		or atlasOnly()
	then
		return
	end
	local grid: Grid = { Scroller = scroller, Queued = false, Connections = {} }
	local function queue()
		queueGrid(grid)
	end
	grids[scroller] = grid
	for _, name in { "CanvasPosition", "AbsoluteSize", "AbsoluteCanvasSize" } do
		table.insert(grid.Connections, scroller:GetPropertyChangedSignal(name):Connect(queue))
	end
	table.insert(grid.Connections, scroller.ChildAdded:Connect(queue))
	queue()
end

function Icon3D.ReleaseTree(root: Instance)
	bound[root] = nil
	for scroller, grid in grids do
		if scroller:IsDescendantOf(root) then
			grids[scroller] = nil
			for _, connection in grid.Connections do
				connection:Disconnect()
			end
		end
	end
	for _, entry in table.clone(order) do
		if entry.Host:IsDescendantOf(root) then
			release(entry)
		end
	end
end

function Icon3D.SetPaused(on: boolean)
	paused = on
	if on then
		for _, entry in order do
			setAnimating(entry, false)
		end
	else
		dirty = true
	end
end

function Icon3D.Debug(): { live: number, animating: number, pooled: number, looping: boolean }
	local animating = 0
	for _, entry in order do
		if entry.Animating then
			animating += 1
		end
	end
	return { live = #order, animating = animating, pooled = #pool, looping = loop ~= nil }
end

-- Studio only: the low-end path on this machine, for the walkthrough.
function Icon3D._ForceLowEnd(on: boolean)
	assert(RunService:IsStudio(), "Icon3D._ForceLowEnd is Studio only")
	forcedLowEnd = on
end

-- Studio only (Slice 10 decision 21): the slots whose kit Models turn half round on a card, for C152 Cards'
-- control; nil goes back to Theme.Voxel3D.BackOutSlots. It applies from the next Mount of a model.
function Icon3D._SetBackOutSlots(set: { [string]: boolean }?)
	assert(Config.IsStudio, "Icon3D._SetBackOutSlots is Studio only")
	backOutOverride = if set then table.clone(set) else nil
end

function Icon3D.Init()
	if TOKENS.Enabled then
		UIKit.SetIconHook(onSetIcon)
	end
end

return Icon3D
