--!strict
--[[
	Interact
	========
	Mouse interaction: block highlight, hold-to-break with progress, right-click
	place (hold to bridge), melee attacks on players, shooting, eating, and
	applying server knockback.

	LMB  attack a player or [BOT] in reach / shoot (bow) / hold to break a block
	     / hit a hub training dummy (a local damage number only: no remote, no reward)
	RMB  place the held block (hold to keep placing) / eat held food
	With Theme.Polish.Enabled, a left click with nothing to hit or break still plays the swing on this client: it
	sends nothing, and goes through AnimationPlayer's gap like any other swing.

	With Theme.Polish.Enabled the bow is Minecraft's. Holding the button draws, once the cooldown lets it, and letting
	go at MinDrawSeconds or past it shoots. Sooner, it cancels. Changing item, a menu, death and the server's own word
	cancel it too, and then it takes a new press. With the bow in hand the button never breaks a block or swings.
	The draw's clock here starts when the server says yes, which is after its own clock started, so the server never
	refuses an honest release for being short. The arm shows the draw from the press.

	OnLocalAction(fn) tells the AnimationPlayer what the player just did, for instant
	feedback (Swing, BlockPlace, Eat, BowRelease); IsBreaking and IsBridging report the
	continuous states. They only move this client's rig: the server decides every result.

	Release 3 Wave 1 (Config.Gameplay; scratchpad r3w1/contract.md 2.7), off while Config.Gameplay.Enabled is false:
	  OnMining(fn)      with Debris on, each frame of a timed break in progress (not an instant or a finished one, whose
	                    chips the server's Block_Changed draws) tells fn where the crosshair meets the block, that face's
	                    normal and the block's id. Controllers.FeelFx throws the chips and paces them.
	  Combat_Knockback  a second argument, true, is the server asking for a held push: with Knockback on here too,
	                    Shared.KnockbackHold carries it until he lands. Otherwise, or with that module missing or failing,
	                    the velocity is set as it always was.

	Touch (Controllers.TouchActions): TouchPrimary(down) and TouchSecondary(down) are the two mouse buttons for a
	thumb, through the same handlers (primaryDown, primaryUp, secondaryDown, secondaryUp), so the remotes and every rule
	here are the mouse's. A touch press is never a camera drag, and while SetTouchAim is on (the buttons are shown) a
	touch aims from the middle of the view, where the crosshair is. SetEnabled and a lost window focus lift both.
	TouchCancel (TouchActions hid its buttons, or the window lost focus) lifts both too, and a drawn bow is cancelled,
	never shot, as a lost focus does for the mouse.

	Bridge assist (Config.Input.Bridge, with Theme.Polish.Enabled), crouched with a block in hand only. The heading is
	the view's horizontal direction snapped to a grid axis. When the crosshair is on the top face of the block he stands
	on, within EdgeBand of one of its two edges on that axis, or misses every block while pointing down past the edge he
	faces (where the aim crosses his block's top plane: at most MissReach past that edge and MissLateral past its
	ends), the place target becomes that block with the horizontal normal toward the edge: the cell beside it at his
	feet, as BotNav bridges. Only when that cell holds no block and not his own body. A client-only ghost outline
	(Theme.Bridge.Ghost) shows the cell while it would be placed. Crouched, a place whose cell holds his own body is not
	sent, since the server refuses it ("occupied"), and nor is one on the top of his own block (a cell his body or the
	bridge's last block's neighbour holds: on a bridge it would land at his shins). Standing, targeting is exactly as
	before. The server checks reach, sight, occupancy, mode rules and rate as it always has: the assist only picks which
	face the request names.

	"His own body" in both rules is his body as the server has it: every part at its rest pose. The animation here
	writes Motor6D.Transform, which never replicates, so the server's box (VoxelService.cellOccupiedByCharacter) meets
	his limbs where the joints put them with no clip, while the crouch draws his legs back and down over the very cell a
	bridge fills. Tested against the drawn body, the assist would drop out on most crouch-walk frames.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local VoxelCell = require(Shared:WaitForChild("VoxelCell"))

local player = Players.LocalPlayer
local PLACE_REPEAT = Config.Input.PlaceRepeat
local INSTANT_REPEAT = Config.Input.InstantBreakRepeat
local HOVER_RANGE = Config.Input.HoverRange
local SHOT_RANGE = Config.Combat.ShotRange -- matches CombatService's hitscan length
local MISSED_SWING = Theme.Polish.Enabled and Config.Anim.Voxel ~= nil
local PLACE_GUARD = Theme.Polish.Enabled -- off, a held button places wherever the view goes, as it always has
local INPUT = Config.Input
local BOW_PATH = Theme.Polish.Enabled
local BowFlight: any = if BOW_PATH then require(Shared:WaitForChild("BowFlight")) else nil
local BOW = Config.Combat.Bow
local DRAW_ATTRIBUTE = BOW.DrawAttribute
local BRIDGE = INPUT.Bridge
local BRIDGE_PATH = Theme.Polish.Enabled -- crouching is the polish round's
local Stance: any = if BRIDGE_PATH then require(script.Parent:WaitForChild("Stance")) else nil
local B = Config.BLOCK
local HITBOX_NAME = Config.Character.Rig.HitboxName
local GHOST = Theme.Bridge.Ghost
local WORLD_AXES = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }
local PARALLEL_CROSS = 1e-6 -- a crossing of two unit axes with a squared length below this: the two were parallel
local GAMEPLAY = Config.Gameplay -- the same table, so each use reads the rows as they are now
local HOLD_MODULE = "KnockbackHold" -- Shared's, resolved at the first held push so nothing here waits on it

-- Shared.KnockbackHold, as far as this file uses it.
type HoldApi = { Apply: (root: BasePart, kb: Vector3) -> () }

type Draw = {
	Character: Model,
	PressedAt: number,
	ClockAt: number, -- what the arm and the power count from
	ConfirmedAt: number?,
	SentAt: number,
}

-- The bridge assist's place: the block he stands on, the normal toward its edge, and the cell beside it.
type Bridge = { Key: string, Normal: Vector3, Block: BasePart, Cell: Vector3 }

-- One of his parts as the server has it: its box at the rest pose (CFrame and half its size).
type RestBox = { CFrame: CFrame, Half: Vector3 }

local Interact = {}

local getSelected: () -> string? = function()
	return nil
end
local enabled = true

local blockRemote = Net.Get("Block_Action")
local attackRemote = Net.Get("Combat_Attack")
local shootRemote = Net.Get("Combat_Shoot")
local useRemote = Net.Get("Combat_UseItem")
local bowDrawRemote = if BOW_PATH then Net.Get("Combat_BowDraw") else nil

local highlight: SelectionBox = Instance.new("SelectionBox")
local hoverBlock: BasePart? = nil
local hoverNormal: Vector3 = Vector3.yAxis
local hoverPoint: Vector3 = Vector3.zero -- where this frame's hover ray met hoverBlock
local hoverCell: Vector3? = nil -- Wave C: the cell a hovered merged box names
local hoverKey: string? = nil -- its Grid key
local cellPart: Part? = nil -- Wave C: cellProxy's Part, made at its first use
local hoverTarget: Instance? = nil -- a Player, or a [BOT] character Model
local hoverDummy: Model? = nil -- a hub TrainingDummy model in reach
local lmbDown, rmbDown = false, false
local breaking: { Key: string, Start: number, Needed: number }? = nil
local lastInstant = 0
local lastPlace = 0
local lastShot = 0
local lastPlaced = -math.huge
local pressLook = Vector3.zAxis -- where the view was when the place button went down
local pressAt = 0
local pressFree = false -- the mouse was free at the press: this press may be a camera drag
local placeSpent = false -- the view has turned too far: nothing more until the button is released
local actionListeners: { (string) -> () } = {}
local draw: Draw? = nil
local drawSpent = false -- a draw ended with the button still down: the next one takes a new press
local oldClickPath = false -- a check's control: the click that fired at once
local oldSilentEnd = false -- a check's control: the server ended it, so tell it nothing
local ownShotListeners: { (Vector3, Vector3) -> () } = {}
local placeListeners: { (string, Vector3, BasePart?) -> () } = {}
local dummyListeners: { () -> () } = {}
local miningListeners: { (Vector3, Vector3, string) -> () } = {}
local holdApi: HoldApi? = nil -- Shared.KnockbackHold once resolved
local holdFailed = false -- it was missing or would not load: every push is set as before
local touchPrimary, touchSecondary = false, false -- a thumb on TouchActions' Action or Use button
local touchAim = false -- TouchActions' buttons are shown: a touch aims from the middle of the view
local bridgeOff = false -- a check's control: the assist off, as before it existed. Studio only
local oldBodyIn = false -- a check's control: bodyIn tests the body as drawn here, as it first did. Studio only
local bridgeNow: Bridge? = nil -- this frame's assisted place, for the ghost and the checks
local bridgeLastKey: string? = nil -- the last cell the assist asked for, and when
local bridgeLastAt = -math.huge
local bridgeSent = 0 -- for the checks: places the assist asked for, and frames a crouched place was held back
local heldBackFrames = 0
local restBoxes: { RestBox }? = nil -- his rest pose, built once a frame when bodyIn first needs it; update clears it
local restCharacter: Model? = nil -- the character restBoxes is for
local ghostPart: Part = Instance.new("Part")
local ghostBox: SelectionBox = Instance.new("SelectionBox")
local downParams = RaycastParams.new()
downParams.FilterType = Enum.RaycastFilterType.Exclude
local cellParams = OverlapParams.new()
cellParams.FilterType = Enum.RaycastFilterType.Exclude
local bodyParams = OverlapParams.new()
bodyParams.FilterType = Enum.RaycastFilterType.Include

local function localAction(clipId: string)
	for _, listener in actionListeners do
		listener(clipId)
	end
end

-- `fn` receives Swing, BlockPlace, Eat or BowRelease as the player does them.
function Interact.OnLocalAction(fn: (string) -> ())
	table.insert(actionListeners, fn)
end

-- `fn` receives the block's key, the face's normal and the block, as the player asks to place on it.
function Interact.OnPlaceTry(fn: (string, Vector3, BasePart?) -> ())
	table.insert(placeListeners, fn)
end

-- `fn` runs when a hit lands on a hub training dummy, which is a local pop and never reaches the server.
function Interact.OnDummyPop(fn: () -> ())
	table.insert(dummyListeners, fn)
end

-- `fn` receives where the crosshair meets the block being mined, that face's normal and the block's id, each frame of
-- a timed break in progress, while Config.Gameplay's Debris is on (Controllers.FeelFx's chips).
function Interact.OnMining(fn: (position: Vector3, normal: Vector3, blockId: string) -> ())
	table.insert(miningListeners, fn)
end

-- As though the player had just done it. Studio's checks only.
function Interact._TestAction(clipId: string)
	if RunService:IsStudio() then
		localAction(clipId)
	end
end

function Interact.IsBreaking(): boolean
	return breaking ~= nil
end

-- The block being mined, or nil.
function Interact.MiningBlock(): string?
	if not breaking or not hoverBlock then
		return nil
	end
	local blockId = hoverBlock:GetAttribute("Block")
	return if type(blockId) == "string" then blockId else nil
end

-- How long the bow in hand has been drawn, as far as this client can show it, or nil. It goes back to nil when the
-- server has said nothing for ConfirmSeconds, as it will in a countdown.
function Interact.DrawSeconds(): number?
	local current = draw
	if not current then
		return nil
	end
	local now = os.clock()
	if not current.ConfirmedAt and now - current.PressedAt > BOW.ConfirmSeconds then
		return nil
	end
	return now - current.ClockAt
end

function Interact.IsDrawing(): boolean
	return Interact.DrawSeconds() ~= nil
end

-- `fn` receives the origin and velocity of the arrow the player has just let go, before the server has heard.
function Interact.OnOwnShot(fn: (Vector3, Vector3) -> ())
	table.insert(ownShotListeners, fn)
end

-- A check's control: on, a click with the bow fires at once and a hold breaks blocks, as before the Minecraft bow. Studio only.
function Interact._OldClickPath(on: boolean)
	oldClickPath = on and RunService:IsStudio()
end

-- A check's control: on, a draw the server ended goes without a word back, as it first did. Studio only.
function Interact._OldSilentEnd(on: boolean)
	oldSilentEnd = on and RunService:IsStudio()
end

-- What a check can read.
function Interact.DebugDraw(): { [string]: any }
	local current = draw
	return {
		drawing = current ~= nil,
		confirmed = current ~= nil and current.ConfirmedAt ~= nil,
		seconds = Interact.DrawSeconds(),
		spent = drawSpent,
		button = lmbDown,
		sinceShot = os.clock() - lastShot,
	}
end

-- The draw is over with no shot, and the server hears, even when it was the one that ended it (stepDraw says why).
local function endDraw()
	if draw then
		draw = nil
		drawSpent = lmbDown
		if bowDrawRemote then
			bowDrawRemote:FireServer(false)
		end
	end
end

-- Holding the place button and still placing blocks (a bridge in progress).
function Interact.IsBridging(): boolean
	return rmbDown and not placeSpent and os.clock() - lastPlaced <= Config.Anim.BridgeWindow
end

function Interact.SetEnabled(on: boolean)
	enabled = on
	if not on then
		endDraw()
		lmbDown, rmbDown = false, false
		touchPrimary, touchSecondary = false, false
		breaking = nil
	end
end

-- TouchActions' buttons are shown (on) or hidden: while on, a touch aims from the middle of the view.
function Interact.SetTouchAim(on: boolean)
	touchAim = on
end

-- A check's control: off, the bridge assist stands aside and crouched placing is as it was before it. Studio only.
function Interact._SetBridge(on: boolean)
	bridgeOff = not on and RunService:IsStudio()
end

-- A check's control: on, bodyIn tests his body as this client draws it, as before it tested the rest pose. Studio only.
function Interact._OldBodyIn(on: boolean)
	oldBodyIn = on and RunService:IsStudio()
end

local function head(): BasePart?
	local character = player.Character
	local h = character and character:FindFirstChild("Head")
	return if h and h:IsA("BasePart") then h else nil
end

-- A thumb on a touch button, or a touch device's last input while the buttons are shown.
local function touchAiming(): boolean
	return touchPrimary
		or touchSecondary
		or (touchAim and UserInputService:GetLastInputType() == Enum.UserInputType.Touch)
end

local function aimRay(): Ray
	local camera = workspace.CurrentCamera
	-- A locked mouse aims from the middle of the view, where the crosshair is. So does a thumb.
	if
		(PLACE_GUARD and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter)
		or touchAiming()
	then
		local size = camera.ViewportSize
		return camera:ViewportPointToRay(size.X / 2, size.Y / 2)
	end
	local loc = UserInputService:GetMouseLocation()
	return camera:ViewportPointToRay(loc.X, loc.Y)
end

-- Where the aim points now, for Studio's checks.
function Interact.DebugAim(): Vector3
	return aimRay().Direction
end

-- Direction from the head to whatever is under the crosshair.
local function shotDirection(): Vector3?
	local h = head()
	local character = player.Character
	if not h or not character then
		return nil
	end
	local ray = aimRay()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(ray.Origin, ray.Direction * SHOT_RANGE, params)
	local target = if result then result.Position else ray.Origin + ray.Direction * SHOT_RANGE
	local dir = target - h.Position
	return if dir.Magnitude > 0.5 then dir.Unit else nil
end

-- How near the view still is to where it was at the press: the cosine of the angle.
local function pressTurn(): number
	return workspace.CurrentCamera.CFrame.LookVector:Dot(pressLook)
end

-- `key` is the block the request names and `normal` its face; `block` is that block's part.
local function placeBlock(key: string, normal: Vector3, block: BasePart?)
	local itemId = getSelected()
	local item = if itemId then Items[itemId] else nil
	if item and item.Kind == "Block" then
		lastPlace = os.clock()
		lastPlaced = lastPlace
		blockRemote:FireServer("Place", key, normal)
		localAction("BlockPlace")
		for _, listener in placeListeners do
			listener(key, normal, block)
		end
	end
end

local function selectedItem(): any
	local itemId = getSelected()
	return if itemId then Items[itemId] else nil
end

-- ─── Bridge assist ─────────────────────────────────────────────────────────

local function crouched(): boolean
	return Stance ~= nil and Stance.Current() == "Crouch"
end

-- A part VoxelService keys: its Key, or nil for anything that is not a block.
local function blockKey(part: Instance?): string?
	if part and part:IsA("BasePart") and part:GetAttribute("Block") ~= nil then
		local key = part:GetAttribute("Key")
		return if type(key) == "string" then key else nil
	end
	return nil
end

local function cellOf(part: BasePart): Vector3?
	local key = blockKey(part)
	return if key then Grid.FromKey(key) else nil
end

-- No block in the cell yet.
local function cellEmpty(cell: Vector3, character: Model): boolean
	cellParams.FilterDescendantsInstances = { character, ghostPart }
	local box = Vector3.one * BRIDGE.EmptyProbe
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(Grid.Center(cell)), box, cellParams) do
		if part:GetAttribute("Block") ~= nil then
			return false
		end
	end
	return true
end

-- The control's answer (_OldBodyIn): the server's box over his body as this client draws it.
local function drawnBodyIn(cell: Vector3, character: Model): boolean
	bodyParams.FilterDescendantsInstances = { character }
	local box = Vector3.one * (B * BRIDGE.OccupancyScale)
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(Grid.Center(cell)), box, bodyParams) do
		if part.Name ~= "HeldItem" and part.Name ~= HITBOX_NAME then
			return true
		end
	end
	return false
end

-- A part the server's box looks at: one the query can meet, and not the held item or the Hitbox (VoxelService skips
-- both by name).
local function countsAsBody(part: BasePart): boolean
	return part.CanQuery and part.Name ~= "HeldItem" and part.Name ~= HITBOX_NAME
end

-- Every part of his that the server's box can meet, where the server has it this frame. The server never sees this
-- client's Motor6D.Transform (the animation), so a jointed part sits at its rest pose: walked out from the
-- HumanoidRootPart, a Motor6D holds Part1 at Part0 * C0 * C1:Inverse(). A part held by any other joint (a Weld, an
-- accessory's, a WeldConstraint) keeps the offset it has now, and a part jointed to nothing keeps where it is.
local function restBoxesOf(character: Model): { RestBox }
	local cached = restBoxes
	if cached and restCharacter == character then
		return cached
	end
	local parts: { BasePart } = {}
	local links: { [BasePart]: { { To: BasePart, Offset: CFrame } } } = {}
	local function add(a: BasePart, b: BasePart, ab: CFrame)
		local list = links[a]
		if list then
			table.insert(list, { To = b, Offset = ab })
		else
			links[a] = { { To = b, Offset = ab } }
		end
	end
	-- `offset` is Part1 seen from Part0 (nil: Part1 now, seen from Part0 now), and the walk goes either way along it.
	local function link(p0: BasePart?, p1: BasePart?, offset: CFrame?, holds: boolean)
		if p0 and p1 and holds then
			local held = offset or p0.CFrame:ToObjectSpace(p1.CFrame)
			add(p0, p1, held)
			add(p1, p0, held:Inverse())
		end
	end
	for _, item in character:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(parts, item)
		elseif item:IsA("Motor6D") then
			link(item.Part0, item.Part1, item.C0 * item.C1:Inverse(), item.Enabled)
		elseif item:IsA("JointInstance") or item:IsA("WeldConstraint") then
			link(item.Part0, item.Part1, nil, item.Enabled)
		end
	end
	local rest: { [BasePart]: CFrame } = {}
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		rest[root] = root.CFrame
		local queue: { BasePart } = { root }
		local index = 1
		while queue[index] do
			local from = queue[index]
			index += 1
			for _, edge in links[from] or {} do
				if not rest[edge.To] then
					rest[edge.To] = rest[from] * edge.Offset
					table.insert(queue, edge.To)
				end
			end
		end
	end
	local boxes: { RestBox } = {}
	for _, part in parts do
		if countsAsBody(part) then
			table.insert(boxes, { CFrame = rest[part] or part.CFrame, Half = part.Size / 2 })
		end
	end
	restCharacter, restBoxes = character, boxes
	return boxes
end

-- The two boxes do not overlap along `axis`: the part's box (centre offset `d` from the cube's centre, its axes r, u,
-- l and half size `half`) and the cube of half side `h` on the world's axes. A crossing too short to have a direction
-- of its own came from two parallel axes, which the face axes already test.
local function apart(
	axis: Vector3,
	d: Vector3,
	r: Vector3,
	u: Vector3,
	l: Vector3,
	half: Vector3,
	h: number
): boolean
	if axis:Dot(axis) < PARALLEL_CROSS then
		return false
	end
	local reach = half.X * math.abs(r:Dot(axis))
		+ half.Y * math.abs(u:Dot(axis))
		+ half.Z * math.abs(l:Dot(axis))
	local cube = h * (math.abs(axis.X) + math.abs(axis.Y) + math.abs(axis.Z))
	return math.abs(d:Dot(axis)) >= reach + cube
end

-- A part's box against the cell's box as GetPartBoundsInBox tests them: the part's own turned box, not the
-- world-aligned box around it (measured in Studio: an exact match on 63000 probes of a turned limb). Separating
-- axes: the world's three, the part's three, and the nine crossings of the two.
local function meetsCube(box: RestBox, center: Vector3, h: number): boolean
	local cf = box.CFrame
	local d = cf.Position - center
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	for _, world in WORLD_AXES do
		if apart(world, d, r, u, l, box.Half, h) then
			return false
		end
	end
	for _, own in { r, u, l } do
		if apart(own, d, r, u, l, box.Half, h) then
			return false
		end
		for _, world in WORLD_AXES do
			if apart(world:Cross(own), d, r, u, l, box.Half, h) then
				return false
			end
		end
	end
	return true
end

-- His own body is in the cell, by the server's own box: a place there is refused. The box meets his body as the server
-- has it, at the rest pose (restBoxesOf), so that the client asks for exactly what the server would place: the crouch
-- draws his legs back and down over the very cell a bridge fills, where the server's legs never are.
local function bodyIn(cell: Vector3, character: Model): boolean
	if oldBodyIn then
		return drawnBodyIn(cell, character)
	end
	local center = Grid.Center(cell)
	local h = B * BRIDGE.OccupancyScale / 2
	for _, box in restBoxesOf(character) do
		if meetsCube(box, center, h) then
			return true
		end
	end
	return false
end

-- What bodyIn answers for `cell` now, from a fresh rest pose, or nil with no character. Studio's checks only.
function Interact._TestBodyIn(cell: Vector3): boolean?
	local character = player.Character
	if not RunService:IsStudio() or not character then
		return nil
	end
	restBoxes = nil
	return bodyIn(cell, character)
end

-- The block under his feet: under his middle, else SupportProbe studs behind it on the heading's axis (at an edge
-- his middle may be over the drop).
-- Wave C (scratchpad r4wb/contract.md section 8, C7): and its cell; a merged box names the cell under the ray.
local function supportUnder(
	character: Model,
	root: BasePart,
	feetY: number,
	axis: Vector3
): (BasePart?, Vector3?)
	downParams.FilterDescendantsInstances = { character, ghostPart }
	local down = Vector3.new(0, -2 * BRIDGE.FootSlack, 0)
	for _, back in { 0, BRIDGE.SupportProbe } do
		local at = root.Position - axis * back
		local origin = Vector3.new(at.X, feetY + BRIDGE.FootSlack, at.Z)
		local hit = workspace:Raycast(origin, down, downParams)
		if hit and blockKey(hit.Instance) then
			return hit.Instance :: BasePart, cellOf(hit.Instance :: BasePart)
		end
		if hit and VoxelCell.IsBox(hit.Instance) then
			local cell = VoxelCell.Of(hit.Instance, hit.Position, hit.Normal)
			if cell then
				return hit.Instance :: BasePart, cell
			end
		end
	end
	return nil, nil
end

-- Crouched with a block in hand: where the assist places instead of where the crosshair points, or nil (the rule is
-- in the header), and whether the crosshair is on the top of his own block, where nothing else may go: that cell is
-- his body's, or the bridge's last block's neighbour.
local function bridgeAim(character: Model, ray: Ray, result: RaycastResult?): (Bridge?, boolean)
	local root = character:FindFirstChild("HumanoidRootPart")
	local feetY = CharacterRig.FeetY(character)
	local flat = Vector3.new(ray.Direction.X, 0, ray.Direction.Z)
	if not root or not root:IsA("BasePart") or not feetY or flat.Magnitude < 1e-3 then
		return nil, false
	end
	local axis = Grid.SnapNormal(flat)
	local half = B / 2
	local hovered = hoverBlock
	local support: BasePart? = nil
	local supportCell: Vector3? = nil -- Wave C: support's cell when support is a merged box
	local normal: Vector3? = nil
	local ownTop = false
	if
		hovered
		and result
		and result.Instance == hovered
		and result.Normal.Y > BRIDGE.TopFaceMin
	then
		-- The top of the block he stands on, near one of its edges on the heading's axis.
		-- Wave C (scratchpad r4wb/contract.md section 8, C8): a merged box is measured from the hovered cell.
		local box = VoxelCell.IsBox(hovered)
		local centre = if box and hoverCell then Grid.Center(hoverCell) else hovered.Position
		local sizeY = if box then B else hovered.Size.Y
		local top = centre.Y + sizeY / 2
		local stand = root.Position - centre
		if
			math.abs(top - feetY) <= BRIDGE.FootSlack
			and math.abs(stand.X) <= half + BRIDGE.StandSlack
			and math.abs(stand.Z) <= half + BRIDGE.StandSlack
		then
			ownTop = true
			local along = (result.Position - centre):Dot(axis)
			if half - along <= BRIDGE.EdgeBand then
				support, normal = hovered, axis
				if box then
					supportCell = hoverCell
				end
			elseif half + along <= BRIDGE.EdgeBand then
				support, normal = hovered, -axis
				if box then
					supportCell = hoverCell
				end
			end
		end
	elseif
		not hovered
		and not hoverTarget
		and not hoverDummy
		and ray.Direction.Y <= -BRIDGE.MinDownward
	then
		-- Into the void past the edge he faces, where the aim crosses his block's top plane.
		local under, underCell = supportUnder(character, root, feetY, axis)
		if under then
			-- Wave C (section 8, C8): a merged box is measured from the cell under him.
			local box = VoxelCell.IsBox(under)
			local centre = if box and underCell then Grid.Center(underCell) else under.Position
			local sizeY = if box then B else under.Size.Y
			local top = centre.Y + sizeY / 2
			local across = (ray.Origin + ray.Direction * ((top - ray.Origin.Y) / ray.Direction.Y))
				- centre
			local past = across:Dot(axis) - half
			local side = math.abs(across:Dot(Vector3.new(-axis.Z, 0, axis.X)))
			if past > 0 and past <= BRIDGE.MissReach and side <= half + BRIDGE.MissLateral then
				support, normal = under, axis
				if box then
					supportCell = underCell
				end
			end
		end
	end
	if not support or not normal then
		return nil, ownTop
	end
	local key: string? = nil
	local cell: Vector3? = nil
	if VoxelCell.IsBox(support) then
		cell = supportCell
		key = if cell then Grid.Key(cell) else nil
	else
		key = blockKey(support)
		cell = cellOf(support)
	end
	if not key or not cell then
		return nil, ownTop
	end
	local target = cell + normal
	if not cellEmpty(target, character) or bodyIn(target, character) then
		return nil, ownTop
	end
	return { Key = key, Normal = normal, Block = support, Cell = target }, ownTop
end

-- The ghost outline on the cell the assist would fill, or nowhere.
local function showGhost(bridge: Bridge?)
	if not bridge then
		if ghostBox.Adornee then
			ghostBox.Adornee = nil
		end
		return
	end
	local camera = workspace.CurrentCamera
	if ghostPart.Parent ~= camera then
		ghostPart.Parent = camera
		ghostBox.Parent = camera
	end
	ghostPart.CFrame = CFrame.new(Grid.Center(bridge.Cell))
	ghostBox.Adornee = ghostPart
end

-- Wave C (scratchpad r4wb/contract.md section 8, C2): the outline on one cell of a merged box. The SelectionBox
-- adorns this see-through cell instead of the box. Made at its first use; nothing touches, hits or stands on it, and
-- CanQuery false keeps it out of every ray and box query here. Moved to `cell` and returned.
local function cellProxy(cell: Vector3): BasePart
	local proxy = cellPart
	if not proxy then
		local made = Instance.new("Part")
		made.Name = "BlockHighlightCell"
		made.Anchored = true
		made.CanCollide = false
		made.CanQuery = false
		made.CanTouch = false
		made.CastShadow = false
		made.Transparency = 1
		made.Size = Vector3.one * B
		made.CFrame = CFrame.new(Grid.Center(cell))
		made.Parent = workspace.CurrentCamera
		cellPart = made
		return made
	end
	proxy.CFrame = CFrame.new(Grid.Center(cell))
	return proxy
end

-- The bow is in hand, and the button is its: nothing here breaks a block or swings.
local function holdsBow(): boolean
	local item = selectedItem()
	return BOW_PATH and not oldClickPath and item ~= nil and item.Kind == "Gun"
end

local function stepDraw()
	local now = os.clock()
	local item = selectedItem()
	local bowInHand = holdsBow()
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local living = humanoid ~= nil and humanoid.Health > 0
	local onServer = character ~= nil and character:GetAttribute(DRAW_ATTRIBUTE) == true
	local current = draw
	if current then
		if not enabled or not bowInHand or not living or character ~= current.Character then
			endDraw()
		elseif current.ConfirmedAt then
			if not onServer then
				-- The server has no draw now, but a request of ours may still be on its way: a quick second press can be
				-- confirmed by the first press's stale yes. Tell it, or that request starts a draw nobody here is holding.
				if oldSilentEnd then
					draw = nil
					drawSpent = lmbDown
				else
					endDraw()
				end
			end
		elseif onServer then
			current.ConfirmedAt = now
			if now - current.PressedAt > BOW.ConfirmSeconds then
				current.ClockAt = now -- it had gone back to rest, so it draws from the start
			end
		elseif now - current.SentAt >= BOW.ResendSeconds and bowDrawRemote then
			current.SentAt = now
			bowDrawRemote:FireServer(true)
		end
	elseif
		lmbDown
		and not drawSpent
		and enabled
		and bowInHand
		and living
		and character
		and not onServer -- an earlier draw's end is still on its way
		and now - lastShot >= (item.Cooldown or 1)
		and bowDrawRemote
	then
		draw = {
			Character = character,
			PressedAt = now,
			ClockAt = now,
			ConfirmedAt = nil,
			SentAt = now,
		}
		bowDrawRemote:FireServer(true)
	end
end

-- The button came up. A draw the server has held long enough shoots; anything else is a cancel.
local function releaseDraw()
	local current = draw
	if not current then
		return
	end
	local now = os.clock()
	local confirmedAt = current.ConfirmedAt
	local direction = if confirmedAt and now - confirmedAt >= BOW.MinDrawSeconds
		then shotDirection()
		else nil
	local h = head()
	if not direction or not h then
		endDraw()
		return
	end
	draw = nil
	lastShot = now
	shootRemote:FireServer(direction)
	localAction("BowRelease")
	local velocity = direction * (BowFlight.Power(now - current.ClockAt) * BowFlight.Speed)
	for _, listener in ownShotListeners do
		listener(h.Position, velocity)
	end
end

-- A button let go in another window may never come back as InputEnded. Cancel, or the next click shoots. A press
-- still waiting out the cooldown goes too, or it would draw with nobody holding the button.
local function onFocusLost()
	if BOW_PATH then
		lmbDown = false
		endDraw()
	end
	-- A thumb on a touch button goes with the window, whatever its InputEnded says later.
	if touchPrimary or touchSecondary then
		touchPrimary, touchSecondary = false, false
		lmbDown, rmbDown = false, false
		endDraw()
	end
end

-- As though the window had just lost focus. Studio's checks only: a chunk cannot fire the engine's signal.
function Interact._TestFocusLost()
	if RunService:IsStudio() then
		onFocusLost()
	end
end

-- This frame of a timed break, to every OnMining listener. Each runs on its own thread, so a fault in an effect never
-- stops the frame: the place logic below still runs.
local function mined(blockId: string)
	for _, listener in miningListeners do
		task.spawn(listener, hoverPoint, hoverNormal, blockId)
	end
end

local function update()
	restBoxes = nil -- his rest pose is this frame's
	if BOW_PATH then
		stepDraw()
	end
	hoverBlock, hoverTarget, hoverDummy, hoverCell, hoverKey = nil, nil, nil, nil, nil
	local character = player.Character
	local h = head()
	if not enabled or not character or not h then
		highlight.Adornee = nil
		bridgeNow = nil
		showGhost(nil)
		return
	end
	local ray = aimRay()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(ray.Origin, ray.Direction * HOVER_RANGE, params)
	if result then
		local part = result.Instance
		local model = part:FindFirstAncestorOfClass("Model")
		local other: Instance? = model
			and (
				Players:GetPlayerFromCharacter(model)
				or (if model:GetAttribute("BotId") ~= nil then model else nil)
			)
		local dummy = part:FindFirstAncestorWhichIsA("Model")
		while dummy and dummy:GetAttribute("TrainingDummy") ~= true do
			dummy = dummy:FindFirstAncestorWhichIsA("Model")
		end
		if dummy and (result.Position - h.Position).Magnitude <= Config.AttackReach then
			hoverDummy = dummy
		elseif other and other ~= player then
			if (result.Position - h.Position).Magnitude <= Config.AttackReach then
				hoverTarget = other
			end
		elseif part:GetAttribute("Block") then
			if VoxelCell.IsBox(part) then
				-- Wave C (scratchpad r4wb/contract.md section 8, C1): the cell the hit names on a
				-- merged box, in reach by that cell's centre
				local cell = VoxelCell.Of(part, result.Position, result.Normal)
				if cell and (Grid.Center(cell) - h.Position).Magnitude <= Config.BlockReach then
					hoverBlock = part :: BasePart
					hoverCell, hoverKey = cell, Grid.Key(cell)
					hoverNormal = result.Normal
					hoverPoint = result.Position
				end
			elseif (part.Position - h.Position).Magnitude <= Config.BlockReach then
				hoverBlock = part
				hoverNormal = result.Normal
				hoverPoint = result.Position
			end
		end
	end
	-- Wave C (section 8, C2): on a merged box the outline is on the hovered cell, not the whole box.
	highlight.Adornee = if hoverBlock
			and hoverCell
			and VoxelCell.IsBox(hoverBlock)
		then cellProxy(hoverCell)
		else hoverBlock

	-- Hold-to-break
	local key = if hoverBlock
		then (if VoxelCell.IsBox(hoverBlock) then hoverKey else hoverBlock:GetAttribute("Key"))
		else nil
	local blockId = if hoverBlock then hoverBlock:GetAttribute("Block") else nil
	if
		lmbDown
		and type(key) == "string"
		and type(blockId) == "string"
		and not hoverTarget
		and not holdsBow()
	then
		local needed = Items.BreakTime(blockId, getSelected())
		if needed == math.huge then
			breaking = nil
		elseif needed == 0 then
			if os.clock() - lastInstant >= INSTANT_REPEAT then
				lastInstant = os.clock()
				blockRemote:FireServer("Break", key)
			end
			breaking = nil
		else
			if not breaking or breaking.Key ~= key then
				breaking = { Key = key, Start = os.clock(), Needed = needed }
				blockRemote:FireServer("BreakStart", key)
			end
			local current = breaking :: { Key: string, Start: number, Needed: number }
			local progress = (os.clock() - current.Start) / current.Needed
			if progress >= 1 then
				blockRemote:FireServer("Break", key)
				breaking = nil
				progress = 0
			end
			highlight.SurfaceTransparency = 1 - math.clamp(progress, 0, 1) * 0.65
			if
				breaking
				and #miningListeners > 0
				and GAMEPLAY.Enabled
				and GAMEPLAY.Debris.Enabled
			then
				mined(blockId)
			end
		end
	else
		breaking = nil
	end
	if not breaking then
		highlight.SurfaceTransparency = 1
	end

	-- Hold-to-place (bridging). Crouched with a block, the assist may name another face.
	local placeKey: string? = if type(key) == "string" then key else nil
	local placeNormal, placeOn = hoverNormal, hoverBlock
	local bridge: Bridge? = nil
	local item = selectedItem()
	if
		BRIDGE_PATH
		and BRIDGE.Enabled
		and not bridgeOff
		and item ~= nil
		and item.Kind == "Block"
		and crouched()
	then
		local found, ownTop = bridgeAim(character, ray, result)
		bridge = found
		if found then
			placeKey, placeNormal, placeOn = found.Key, found.Normal, found.Block
		elseif ownTop then
			placeKey = nil -- the top of his own block: his body's cell, or beside the bridge's last block
		elseif placeOn then
			local cell = if VoxelCell.IsBox(placeOn) then hoverCell else cellOf(placeOn)
			if cell and bodyIn(cell + Grid.SnapNormal(placeNormal), character) then
				placeKey = nil -- his own body is in that cell: the server would refuse it
			end
		end
	end
	bridgeNow = bridge
	showGhost(bridge)
	if
		PLACE_GUARD
		and rmbDown
		and not placeSpent
		and pressTurn() < math.cos(math.rad(INPUT.PlaceTurnStopDeg))
	then
		placeSpent = true
	end
	if
		rmbDown
		and not placeSpent
		and not pressFree
		and placeKey
		and os.clock() - lastPlace >= PLACE_REPEAT
	then
		local cellKey = if bridge then Grid.Key(bridge.Cell) else nil
		if
			cellKey
			and cellKey == bridgeLastKey
			and os.clock() - bridgeLastAt < BRIDGE.ResendSeconds
		then
			return -- that block is still on its way: asking again would be refused ("exists")
		end
		if bridge then
			bridgeLastKey, bridgeLastAt = cellKey, os.clock()
			bridgeSent += 1
		end
		placeBlock(placeKey, placeNormal, placeOn)
	elseif
		rmbDown
		and not placeSpent
		and not pressFree
		and type(key) == "string"
		and not placeKey
	then
		heldBackFrames += 1
	end
end

-- One frame of the update, as RenderStepped runs it. Studio's checks only: while the display sleeps Studio draws no
-- frames, so nothing else steps it, and a chunk cannot fire the engine's signal.
function Interact._TestStep()
	if RunService:IsStudio() then
		update()
	end
end

-- Client-only damage number over a training dummy. Fires no remote.
local function dummyPop(model: Model, damage: number)
	local _, size = model:GetBoundingBox()
	local anchor = Instance.new("Attachment")
	anchor.Name = "HitPopAnchor"
	anchor.WorldPosition = model:GetPivot().Position + Vector3.new(0, size.Y / 2 + 0.5, 0)
	anchor.Parent = workspace.Terrain
	local gui = Instance.new("BillboardGui")
	gui.Name = "HitPop"
	gui.Size = UDim2.fromOffset(80, 30)
	gui.AlwaysOnTop = true
	gui.Adornee = anchor
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = Theme.Fonts.Title.Face
	label.TextSize = 24
	label.TextColor3 = Theme.Colors.HitPop
	label.TextStrokeTransparency = 0
	label.Text = string.format(Config.Meta.Training.DummyHitText, damage)
	label.Parent = gui
	gui.Parent = anchor
	local start = os.clock()
	local rise = Config.Meta.Training.PopRise
	local seconds = Config.Meta.Training.PopSeconds
	local connection: RBXScriptConnection? = nil
	connection = RunService.Heartbeat:Connect(function()
		local t = (os.clock() - start) / seconds
		if t >= 1 then
			if connection then
				connection:Disconnect()
			end
			anchor:Destroy()
			return
		end
		gui.StudsOffsetWorldSpace = Vector3.new(0, rise * t, 0)
		label.TextTransparency = t
		label.TextStrokeTransparency = t
	end)
end

-- A block under the crosshair that holding the button would break.
local function canBreakHovered(): boolean
	local blockId = if hoverBlock then hoverBlock:GetAttribute("Block") else nil
	return type(blockId) == "string" and Items.BreakTime(blockId, getSelected()) ~= math.huge
end

local function onPrimary()
	if holdsBow() then
		return -- the draw starts in update, while the button stays down
	end
	local itemId = getSelected()
	local item = if itemId then Items[itemId] else nil
	if hoverDummy and not (item and item.Kind == "Gun") then
		local damage = if item and item.Damage then item.Damage else Config.FistDamage
		dummyPop(hoverDummy, damage)
		localAction("Swing")
		for _, listener in dummyListeners do
			listener()
		end
		return
	end
	if item and item.Kind == "Gun" then
		if os.clock() - lastShot >= (item.Cooldown or 1) then
			local direction = shotDirection()
			if direction then
				lastShot = os.clock()
				shootRemote:FireServer(direction)
				localAction("BowRelease")
			end
		end
		return
	end
	if hoverTarget then
		attackRemote:FireServer(hoverTarget)
		localAction("Swing")
	elseif MISSED_SWING and not canBreakHovered() then
		localAction("Swing")
	end
end

local function onSecondary()
	local itemId = getSelected()
	local item = if itemId then Items[itemId] else nil
	if item and item.Kind == "Food" then
		useRemote:FireServer()
		localAction("Eat")
	end
end

-- The two buttons' presses and releases, the mouse's and a thumb's alike.
local function primaryDown()
	lmbDown = true
	drawSpent = false
	onPrimary()
end

local function primaryUp()
	lmbDown = false
	drawSpent = false
	releaseDraw()
end

-- `touch`: a thumb, whose press is never a camera drag.
local function secondaryDown(touch: boolean)
	rmbDown = true
	lastPlace = 0
	if PLACE_GUARD then
		pressLook = workspace.CurrentCamera.CFrame.LookVector
		pressAt = os.clock()
		pressFree = not touch and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter
		placeSpent = false
	end
	onSecondary()
end

local function secondaryUp()
	-- With the mouse free, the camera drag owns the held button: only a short, still press is a click.
	local clicked = pressFree
		and rmbDown
		and os.clock() - pressAt < INPUT.PlaceClickSeconds
		and pressTurn() >= math.cos(math.rad(INPUT.PlaceClickTurnDeg))
	rmbDown = false
	local key = if clicked and hoverBlock
		then (if VoxelCell.IsBox(hoverBlock) then hoverKey else hoverBlock:GetAttribute("Key"))
		else nil
	if type(key) == "string" then
		placeBlock(key, hoverNormal, hoverBlock)
	end
end

-- TouchActions' Action button: the left mouse button's press (true) and release (false).
function Interact.TouchPrimary(down: boolean)
	if down and enabled and not touchPrimary then
		touchPrimary = true
		primaryDown()
	elseif not down and touchPrimary then
		touchPrimary = false
		primaryUp()
	end
end

-- TouchActions' Use button: the right mouse button's.
function Interact.TouchSecondary(down: boolean)
	if down and enabled and not touchSecondary then
		touchSecondary = true
		secondaryDown(true)
	elseif not down and touchSecondary then
		touchSecondary = false
		secondaryUp()
	end
end

-- TouchActions hid its buttons or the window lost focus: both thumbs let go and a draw is cancelled, never shot, as a
-- lost focus does for the mouse.
function Interact.TouchCancel()
	if touchPrimary or touchSecondary then
		touchPrimary, touchSecondary = false, false
		lmbDown, rmbDown = false, false
		endDraw()
	end
end

-- What a check can read: the touch presses and the bridge assist.
function Interact.DebugTouch(): { [string]: any }
	return {
		primary = touchPrimary,
		secondary = touchSecondary,
		aim = touchAim,
		aiming = touchAiming(),
		lmb = lmbDown,
		rmb = rmbDown,
		pressFree = pressFree,
		placeSpent = placeSpent,
		enabled = enabled,
		breaking = breaking ~= nil,
		drawing = draw ~= nil,
	}
end

function Interact.DebugBridge(): { [string]: any }
	local bridge = bridgeNow
	local adornee = highlight.Adornee
	return {
		on = BRIDGE_PATH and BRIDGE.Enabled and not bridgeOff,
		crouched = crouched(),
		target = if bridge then Grid.Key(bridge.Cell) else nil,
		support = if bridge then bridge.Key else nil,
		normal = if bridge then tostring(bridge.Normal) else nil,
		ghost = ghostBox.Adornee ~= nil,
		sent = bridgeSent,
		heldBackFrames = heldBackFrames,
		oldBodyIn = oldBodyIn,
		hover = if hoverBlock
			then (if VoxelCell.IsBox(hoverBlock) then hoverKey else hoverBlock:GetAttribute("Key"))
			else nil,
		hoverNormal = tostring(hoverNormal),
		-- Wave C (scratchpad r4wb/contract.md section 8, C5): a box hovered, and the outline's cell
		hoverBox = hoverBlock ~= nil and VoxelCell.IsBox(hoverBlock),
		outline = if adornee and adornee:IsA("BasePart")
			then Grid.Key(Grid.ToCell(adornee.Position))
			else nil,
	}
end

-- The server's held push on his own root (Shared.KnockbackHold): true once it is applied. False when the module is
-- missing or will not load, or Apply fails; the caller then sets the velocity as it always has.
local function heldPush(root: BasePart, velocity: Vector3): boolean
	if not holdApi and not holdFailed then
		local module = Shared:FindFirstChild(HOLD_MODULE)
		local loaded, found = pcall(function(): any
			return if module and module:IsA("ModuleScript") then require(module) :: any else nil
		end)
		if loaded and type(found) == "table" and type(found.Apply) == "function" then
			holdApi = found
		else
			holdFailed = true
			warn("[Interact] KnockbackHold unavailable; knockback is set as before:", found)
		end
	end
	local api = holdApi
	if not api then
		return false
	end
	local ok, err = pcall(api.Apply, root, velocity)
	if not ok then
		warn("[Interact] KnockbackHold.Apply failed; knockback is set as before:", err)
	end
	return ok
end

function Interact.Init(selectedFn: () -> string?)
	getSelected = selectedFn

	highlight.Name = "BlockHighlight"
	highlight.Color3 = Color3.new(0, 0, 0)
	highlight.LineThickness = 0.025
	highlight.SurfaceColor3 = Color3.new(0, 0, 0)
	highlight.SurfaceTransparency = 1
	highlight.Parent = workspace.CurrentCamera

	-- The bridge assist's ghost: a see-through cell nothing can touch, hit or stand on, and its outline.
	ghostPart.Name = "BridgeGhost"
	ghostPart.Anchored = true
	ghostPart.CanCollide = false
	ghostPart.CanQuery = false
	ghostPart.CanTouch = false
	ghostPart.CastShadow = false
	ghostPart.Transparency = 1
	ghostPart.Size = Vector3.one * B
	ghostPart.Parent = workspace.CurrentCamera
	ghostBox.Name = "BridgeGhostOutline"
	ghostBox.Color3 = GHOST.Color3
	ghostBox.LineThickness = GHOST.LineThickness
	ghostBox.Transparency = GHOST.Transparency
	ghostBox.SurfaceColor3 = GHOST.SurfaceColor3
	ghostBox.SurfaceTransparency = GHOST.SurfaceTransparency
	ghostBox.Parent = workspace.CurrentCamera

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not enabled then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			primaryDown()
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			secondaryDown(false)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			primaryUp()
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			secondaryUp()
		end
	end)
	UserInputService.WindowFocusReleased:Connect(onFocusLost)

	Net.Get("Combat_Knockback").OnClientEvent:Connect(function(velocity: unknown, hold: unknown)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if typeof(velocity) == "Vector3" and root and root:IsA("BasePart") then
			if
				hold == true
				and GAMEPLAY.Enabled
				and GAMEPLAY.Knockback.Enabled
				and heldPush(root, velocity)
			then
				return
			end
			root.AssemblyLinearVelocity = velocity
		end
	end)

	RunService.RenderStepped:Connect(update)
end

return Interact
