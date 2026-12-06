--!strict
--[[
	VoxelCell
	=========
	Release 4 Wave C (scratchpad r4wb/contract.md section 3): the one hit-to-cell rule for a ray that met a VoxelService
	block Part, shared by the server (VoxelService) and the client (Interact, AudioBlocks). A single block names its
	own cell (its Key attribute). A merged box (Config.MapFit.Merge) names the cell under the hit point, stepped INSET
	into the face along the snapped normal and clamped to the box's cells (its BoxMin..BoxMax attributes, world cells).
	The clamp pins the axis along the normal exactly, so a hit on a box face never names a cell outside the box.
	  IsBox(part)                   true when the part carries a Vector3 BoxMin (only merged boxes do)
	  Of(part, position, normal)    the world cell the hit names, or nil (not a block part)
	  KeyOf(part, position, normal) Grid.Key of that cell, or nil
	  INSET                         studs: under half a block, above float32 error at |x| <= 3e4 studs
]]

local Grid = require(script.Parent:WaitForChild("Grid"))

local VoxelCell = {}

VoxelCell.INSET = 0.05

function VoxelCell.IsBox(part: Instance): boolean
	return typeof(part:GetAttribute("BoxMin")) == "Vector3"
end

function VoxelCell.Of(part: Instance, position: Vector3, normal: Vector3): Vector3?
	if not part:IsA("BasePart") or part:GetAttribute("Block") == nil then
		return nil
	end
	local key = part:GetAttribute("Key")
	if type(key) == "string" then
		return Grid.FromKey(key) -- a single block: its own cell
	end
	local lo, hi = part:GetAttribute("BoxMin"), part:GetAttribute("BoxMax")
	if typeof(lo) ~= "Vector3" or typeof(hi) ~= "Vector3" then
		return nil
	end
	return Grid.ToCell(position - Grid.SnapNormal(normal) * VoxelCell.INSET):Max(lo):Min(hi)
end

function VoxelCell.KeyOf(part: Instance, position: Vector3, normal: Vector3): string?
	local cell = VoxelCell.Of(part, position, normal)
	return if cell then Grid.Key(cell) else nil
end

return VoxelCell
