--!strict
--[[
	BowRig (client)
	===============
	The bow's string and its nocked arrow, built here on Bow_Stave because the mesh has neither. Required only with
	Theme.Polish.Enabled. Display only: nothing here reaches the server, and every part has CanQuery, CanTouch and
	CanCollide off and casts no shadow.

	At rest the string runs straight from limb tip to limb tip and there is no arrow. While the bow is drawn the nock
	comes back with the draw, pulling both halves of the string, and an arrow lies from the nock through the bow, until
	its iron end is back at the arrow rest. Where those are comes from the attachments the filing chunk put on the mesh.

	Every character's held bow has one, the player's own, other players' and bots', on the character's HeldItem, so it
	dies with the item. Other rigs are drawn while the server's attribute says so; the player's own follows Interact.
	ViewModel builds its own on the first-person bow with Build and Place.

	API: Init(interact), Build(stave) -> set?, Place(set, drawnSeconds?), Debug().
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BowFlight = require(Shared:WaitForChild("BowFlight"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))

local player = Players.LocalPlayer
local BOW = Config.Combat.Bow
local DRAW_ATTRIBUTE = BOW.DrawAttribute
local RIG_TAG = Config.Character.Rig.Tag
local HELD_NAME = "HeldItem"
local TOP_NAME = "BowStringTop"
local BOTTOM_NAME = "BowStringBottom"
local ARROW_NAME = "NockedArrow"
local STRING_EPSILON = 0.001 -- studs of change in a string's length worth a write

export type Set = {
	Stave: BasePart,
	ArrowFile: BasePart,
	Scale: number,
	TopAt: Vector3,
	BottomAt: Vector3,
	NockAt: Vector3,
	Pull: number,
	ArrowLength: number,
	Top: Part,
	Bottom: Part,
	Arrow: BasePart?,
}

type Rig = { Set: Set, DrawnSince: number? }

local BowRig = {}

local rigs: { [BasePart]: Rig | false } = {} -- false: a held item that is not a bow with a string
local drawSeconds: () -> number? = function()
	return nil
end
local initialized = false

local function setFlags(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
end

local function stringPart(stave: BasePart, name: string, scale: number): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Material = Enum.Material.SmoothPlastic
	part.Color = BOW.StringColor
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = Vector3.new(BOW.StringThickness * scale, BOW.StringThickness * scale, 1)
	setFlags(part)
	part.LocalTransparencyModifier = stave.LocalTransparencyModifier
	part.Parent = stave
	return part
end

local function attachmentAt(stave: BasePart, name: string): Vector3?
	local attachment = stave:FindFirstChild(name)
	return if attachment and attachment:IsA("Attachment") then attachment.Position else nil
end

-- A string and nothing drawn on `stave`, or nil when it is not the filed bow. The mesh may have been scaled, and
-- attachments do not scale with it.
function BowRig.Build(stave: BasePart): Set?
	local staveFile = KitAssets.Model(BOW.StaveModel)
	local arrowFile = KitAssets.Model(BOW.ArrowModel)
	local top = attachmentAt(stave, "LimbTop")
	local bottom = attachmentAt(stave, "LimbBottom")
	local nock = attachmentAt(stave, "Nock")
	local rest = attachmentAt(stave, "ArrowRest")
	if
		not staveFile
		or not staveFile:IsA("BasePart")
		or not arrowFile
		or not arrowFile:IsA("BasePart")
		or not top
		or not bottom
		or not nock
		or not rest
	then
		return nil
	end
	local scale = stave.Size.Y / staveFile.Size.Y
	local arrowLength = arrowFile.Size.X * scale
	return {
		Stave = stave,
		ArrowFile = arrowFile,
		Scale = scale,
		TopAt = top * scale,
		BottomAt = bottom * scale,
		NockAt = nock * scale,
		Pull = arrowLength - (rest.X - nock.X) * scale,
		ArrowLength = arrowLength,
		Top = stringPart(stave, TOP_NAME, scale),
		Bottom = stringPart(stave, BOTTOM_NAME, scale),
		Arrow = nil,
	}
end

local function stringBetween(part: Part, from: Vector3, to: Vector3)
	local length = (to - from).Magnitude
	if math.abs(part.Size.Z - length) > STRING_EPSILON then
		part.Size = Vector3.new(part.Size.X, part.Size.Y, length)
	end
	part.CFrame = CFrame.lookAt((from + to) / 2, to)
end

-- This frame's string and arrow: `seconds` is how long the bow has been drawn, or nil when it is not.
function BowRig.Place(set: Set, seconds: number?)
	local frame = set.Stave.CFrame
	local back = if seconds then set.Pull * BowFlight.Fraction(seconds) else 0
	local nock = set.NockAt - Vector3.xAxis * back
	local nockWorld = frame:PointToWorldSpace(nock)
	stringBetween(set.Top, frame:PointToWorldSpace(set.TopAt), nockWorld)
	stringBetween(set.Bottom, frame:PointToWorldSpace(set.BottomAt), nockWorld)
	local arrow = set.Arrow
	if seconds then
		if not arrow then
			local made = set.ArrowFile:Clone()
			made.Name = ARROW_NAME
			made.Size *= set.Scale
			setFlags(made)
			made.LocalTransparencyModifier = set.Stave.LocalTransparencyModifier
			made.Parent = set.Stave
			set.Arrow = made
			arrow = made
		end
		-- Both meshes run along their own X toward the iron end, so the arrow lies in the bow's own frame.
		(arrow :: BasePart).CFrame = frame
			* CFrame.new(nock.X + set.ArrowLength / 2, nock.Y, nock.Z)
	elseif arrow then
		arrow:Destroy()
		set.Arrow = nil
	end
end

local function isBow(held: BasePart): boolean
	local itemId = held:GetAttribute("Item")
	local item = if type(itemId) == "string" then (Items :: any)[itemId] else nil
	return type(item) == "table" and item.Kind == "Gun"
end

local function step()
	-- A character the server destroys leaves this client's copy whole, just out of the world.
	for held in rigs do
		if not held:IsDescendantOf(workspace) then
			rigs[held] = nil
		end
	end
	for _, model in CollectionService:GetTagged(RIG_TAG) do
		local held = model:FindFirstChild(HELD_NAME)
		if held and held:IsA("BasePart") and rigs[held] == nil then
			local set = if isBow(held) then BowRig.Build(held) else nil
			rigs[held] = if set then { Set = set, DrawnSince = nil } else false
		end
	end
	local now = os.clock()
	for held, rig in rigs do
		if rig then
			local model = held.Parent
			local seconds: number?
			if model == player.Character then
				seconds = drawSeconds()
			elseif model and model:GetAttribute(DRAW_ATTRIBUTE) == true then
				local since = rig.DrawnSince or now
				rig.DrawnSince = since
				seconds = now - since
			else
				rig.DrawnSince = nil
			end
			BowRig.Place(rig.Set, seconds)
		end
	end
end

-- What a check can read: the strung bows on characters, and how many have an arrow on them now.
function BowRig.Debug(): { [string]: any }
	local strung, nocked = 0, 0
	for _, rig in rigs do
		if rig then
			strung += 1
			if rig.Set.Arrow then
				nocked += 1
			end
		end
	end
	return { strung = strung, nocked = nocked }
end

function BowRig.Init(interact: any)
	if initialized then
		return
	end
	initialized = true
	drawSeconds = interact.DrawSeconds
	RunService.RenderStepped:Connect(step)
end

return BowRig
