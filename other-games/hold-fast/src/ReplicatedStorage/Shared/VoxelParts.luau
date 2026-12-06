--!strict
-- VoxelParts: the one safe way to touch a named part of a voxel model.
-- A named part is a BasePart (one box, or a UnionOperation) or a Model (several boxes, or a union
-- that fell back to parts). Scripts never read or write .Position, .CFrame, .Transparency,
-- .Color or .Massless on a voxel named part directly; they come through here. setColor refuses
-- unions, because recolouring a multi-colour union would flatten it.

local CollectionService = game:GetService("CollectionService")

local SHIP_TAG = "Ship"

local VoxelParts = {}

-- {inst} for a BasePart, otherwise every BasePart descendant (empty when none streamed in).
function VoxelParts.baseParts(inst: Instance): { BasePart }
	if inst:IsA("BasePart") then
		return { inst }
	end
	local parts: { BasePart } = {}
	for _, descendant in inst:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
		end
	end
	return parts
end

-- World pivot of a named part. A Model without a PrimaryPart has a WorldPivot physics never moves,
-- so it falls back to the live bounding box instead of a stale pivot.
function VoxelParts.pivotOf(inst: Instance): CFrame
	if inst:IsA("BasePart") then
		return inst.CFrame
	elseif inst:IsA("Model") then
		if inst.PrimaryPart then
			return inst:GetPivot()
		end
		return (inst:GetBoundingBox())
	end
	error("VoxelParts.pivotOf: expected a BasePart or a Model, got " .. inst.ClassName)
end

function VoxelParts.setTransparency(inst: Instance, value: number)
	for _, part in VoxelParts.baseParts(inst) do
		part.Transparency = value
	end
end

-- Recolour a single-key Part. A union errors by design (decision 2).
function VoxelParts.setColor(inst: BasePart, color: Color3)
	assert(
		not inst:IsA("UnionOperation"),
		"VoxelParts.setColor refuses a union: " .. inst:GetFullName()
	)
	inst.Color = color
end

-- The Ship-tagged Model that contains inst, or nil (nil input is a standing player's SeatPart).
function VoxelParts.shipOf(inst: Instance?): Model?
	if inst == nil then
		return nil
	end
	local model = inst:FindFirstAncestorWhichIsA("Model")
	while model and not CollectionService:HasTag(model, SHIP_TAG) do
		model = model:FindFirstAncestorWhichIsA("Model")
	end
	return model
end

-- True if inst (when a BasePart) or any BasePart descendant is Anchored.
function VoxelParts.anyAnchored(inst: Instance): boolean
	for _, part in VoxelParts.baseParts(inst) do
		if part.Anchored then
			return true
		end
	end
	return false
end

return table.freeze(VoxelParts)
