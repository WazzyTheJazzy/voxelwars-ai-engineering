--!strict
-- PumpkinLook: the one look rule for every pumpkin model (architecture-v2 B5): the server's runtime and
-- scale-show pumpkins (GardenService) and the client's proxies and weigh-in copies all call it, so the
-- world matches the uploaded portraits. Pure: it keeps no state and only paints the model it is given.
--
-- Colours: a blend mutation mixes the crop palette toward the mutation colour exactly as
-- tools/portraits.py mix() does: sRGB integers 0-255 per channel (no gamma), out = crop + (mutation -
-- crop) * t evaluated in that order in double precision, rounded half to even (Python 3 round), clamped
-- to 0..255. Body mixes palette.body toward mutation.body, ribs mix palette.ribs toward mutation.ribs,
-- with t = the Mutations row's blend. The Face is the body colour in SmoothPlastic; Moonlit ribs are
-- Neon; the Jack-o'-Lantern (blend 0, no body or ribs) keeps the crop colours with a Neon face. A plain
-- pumpkin is the crop palette.
-- The stem rosette shows from Visual.StemRosetteFromLbs in the colour of the ribbon tier the weight has
-- reached (Gold from 2,000 lbs), hidden below. The diameter, scale and pivot rules are v1's
-- GardenService rules, moved here unchanged so server and client agree.
-- Drop 3 (architecture-v2-drop3 C4): flightArcStuds, the flight's arc by its flat span, the one
-- rule StageService's flight and the owner's copies (WeighIn, WeighQueue) share.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RibbonLadder = require(script.Parent.RibbonLadder)

type Crop = Content.Crop
type Mutation = Content.Mutation

export type Look = {
	body: Color3,
	ribs: Color3,
	face: Color3,
	bodyMaterial: Enum.Material,
	ribsMaterial: Enum.Material,
	faceMaterial: Enum.Material,
}

local Visual = Balance.Visual

local PART_BODY = "Body"
local PART_RIBS = "Ribs"
local PART_FACE = "Face"
local PART_ROSETTE = "Rosette"
local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local CHANNEL_MAX = 255
local HEX_BASE = 16
local HEX_DIGITS = 6 -- "rrggbb"
local RED_DIGIT, GREEN_DIGIT, BLUE_DIGIT = 1, 3, 5
local HALF = 0.5
local EVEN = 2
local ONE_THIRD = 1 / 3
local MIN_LOOK_DISTANCE = 0.01
local HIDDEN = 1 -- Transparency of a hidden part
local SHOWN = 0

local PumpkinLook = {}

local function channel(digits: string, first: number): number
	local value = tonumber(string.sub(digits, first, first + 1), HEX_BASE)
	assert(value ~= nil, "PumpkinLook: bad colour digits " .. digits)
	return value :: number
end

-- "#rrggbb" (the leading # optional) -> three integers 0..255.
local function channels(hex: string): (number, number, number)
	local digits = if string.sub(hex, 1, 1) == "#" then string.sub(hex, 2) else hex
	assert(#digits == HEX_DIGITS, "PumpkinLook: bad colour " .. hex)
	return channel(digits, RED_DIGIT), channel(digits, GREEN_DIGIT), channel(digits, BLUE_DIGIT)
end

-- Python 3 round(): to the nearest integer, a tie to the even neighbour.
local function roundHalfEven(value: number): number
	local floor = math.floor(value)
	local fraction = value - floor
	if fraction > HALF then
		return floor + 1
	elseif fraction < HALF then
		return floor
	end
	return if floor % EVEN == 0 then floor else floor + 1
end

local function mixChannel(from: number, to: number, t: number): number
	return math.clamp(roundHalfEven(from + (to - from) * t), 0, CHANNEL_MAX)
end

-- portraits.py mix(a, b, t) as three integers 0..255.
function PumpkinLook.mixRgb(fromHex: string, toHex: string, t: number): (number, number, number)
	local r1, g1, b1 = channels(fromHex)
	local r2, g2, b2 = channels(toHex)
	return mixChannel(r1, r2, t), mixChannel(g1, g2, t), mixChannel(b1, b2, t)
end

-- portraits.py mix(a, b, t) as a Color3.
function PumpkinLook.mix(fromHex: string, toHex: string, t: number): Color3
	return Color3.fromRGB(PumpkinLook.mixRgb(fromHex, toHex, t))
end

local function fromHex(hex: string): Color3
	return Color3.fromRGB(channels(hex))
end

-- The colours and materials of a crop, plain or with its mutation.
function PumpkinLook.colors(crop: Crop, mutation: Mutation?): Look
	local palette = crop.palette
	local body = fromHex(palette.body)
	local ribs = fromHex(palette.ribs)
	local ribsMaterial = SMOOTH
	local face = body
	local faceMaterial = SMOOTH
	if mutation then
		local mutationBody = mutation.body
		local mutationRibs = mutation.ribs
		if mutationBody then
			body = PumpkinLook.mix(palette.body, mutationBody, mutation.blend)
		end
		if mutationRibs then
			ribs = PumpkinLook.mix(palette.ribs, mutationRibs, mutation.blend)
		end
		face = body
		if mutation.ribsNeon then
			ribsMaterial = NEON
		end
		local faceHex = mutation.faceHex
		if mutation.faceNeon and faceHex then
			face = fromHex(faceHex)
			faceMaterial = NEON
		end
	end
	return {
		body = body,
		ribs = ribs,
		face = face,
		bodyMaterial = SMOOTH,
		ribsMaterial = ribsMaterial,
		faceMaterial = faceMaterial,
	}
end

-- Every BasePart in target: target itself when it is one (a union), else its descendants (a Model
-- left behind by a failed union).
local function forEachPart(target: Instance?, callback: (BasePart) -> ())
	if target == nil then
		return
	end
	if target:IsA("BasePart") then
		callback(target)
	end
	for _, descendant in target:GetDescendants() do
		if descendant:IsA("BasePart") then
			callback(descendant)
		end
	end
end

local function paintAll(target: Instance?, color: Color3, material: Enum.Material)
	forEachPart(target, function(part: BasePart)
		if part:IsA("UnionOperation") then
			part.UsePartColor = true
		end
		part.Color = color
		part.Material = material
	end)
end

-- Paints the model's Body, Ribs and Face (unions with UsePartColor; a fallback Model loops its parts).
function PumpkinLook.apply(model: Model, crop: Crop, mutation: Mutation?)
	local look = PumpkinLook.colors(crop, mutation)
	paintAll(model:FindFirstChild(PART_BODY), look.body, look.bodyMaterial)
	paintAll(model:FindFirstChild(PART_RIBS), look.ribs, look.ribsMaterial)
	paintAll(model:FindFirstChild(PART_FACE), look.face, look.faceMaterial)
end

local _ribbonColors: { [string]: Color3 } = {}
for _, ribbon in Content.Ribbons do
	_ribbonColors[ribbon.id] = fromHex(ribbon.colorHex)
end

-- The stem rosette: shown in the colour of the weight's ribbon tier from Visual.StemRosetteFromLbs,
-- hidden below. Writes only what changes.
function PumpkinLook.setRosette(model: Model, lbs: number)
	local color = if lbs >= Visual.StemRosetteFromLbs
		then _ribbonColors[RibbonLadder.tierFor(lbs).ribbonId]
		else nil
	forEachPart(model:FindFirstChild(PART_ROSETTE), function(part: BasePart)
		if color then
			if part:IsA("UnionOperation") and not part.UsePartColor then
				part.UsePartColor = true
			end
			if part.Color ~= color then
				part.Color = color
			end
			if part.Transparency ~= SHOWN then
				part.Transparency = SHOWN
			end
		elseif part.Transparency ~= HIDDEN then
			part.Transparency = HIDDEN
		end
	end)
end

-- D = clamp(cbrt(W), MinDiameterStuds, MaxDiameterStuds) studs.
function PumpkinLook.diameterOf(lbs: number): number
	return math.clamp(
		math.max(lbs, 0) ^ ONE_THIRD,
		Visual.MinDiameterStuds,
		Visual.MaxDiameterStuds
	)
end

-- The ScaleTo factor of the template (TemplateDiameterStuds across) at lbs.
function PumpkinLook.scaleFor(lbs: number): number
	return PumpkinLook.diameterOf(lbs) / Visual.TemplateDiameterStuds
end

-- The lift of a flight of span flat studs (architecture-v2-drop3 C3): span x
-- Visual.FlightArcPerStud, kept within Visual.FlightArcStuds and Visual.FlightArcMaxStuds, so a
-- long flight still lands as a lob. A span of 0 or less (or not a number) gives FlightArcStuds.
function PumpkinLook.flightArcStuds(span: number): number
	if not (span > 0) then
		return Visual.FlightArcStuds
	end
	return math.clamp(
		span * Visual.FlightArcPerStud,
		Visual.FlightArcStuds,
		Visual.FlightArcMaxStuds
	)
end

-- A slot's pumpkin pivot: the soil's top centre, facing the slot's aisle side (its PromptAnchor), so
-- the face looks at the owner.
function PumpkinLook.slotPivot(soil: BasePart, anchor: BasePart): CFrame
	local base = Vector3.new(soil.Position.X, soil.Position.Y + soil.Size.Y / 2, soil.Position.Z)
	local toward = Vector3.new(anchor.Position.X, base.Y, anchor.Position.Z)
	if (toward - base).Magnitude < MIN_LOOK_DISTANCE then
		return CFrame.new(base)
	end
	return CFrame.lookAt(base, toward)
end

return table.freeze(PumpkinLook)
