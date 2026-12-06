--!strict
--[[
	SkinLayout
	==========
	Where each rig face reads its pixels from (architecture-fidelity rev 2 A).
	Pure data and math; CharacterSkin builds client-local Textures from it.

	Atlases are grids of 16-px cells. The skin atlas is 8 x 8 cells, one per
	body-part face: cell = PartIndex * 6 + FaceIndex, cx = cell % 8, cy = cell // 8.
	Face order is Blender's (+X, -X, +Y, -Y, +Z, -Z), mapped to Roblox NormalIds
	through the rig axis map (X_R = -x, Y_R = z, Z_R = y). The generator bakes every
	flip a Roblox Texture cannot do into the uploaded (Roblox-oriented) atlas.

	Kinds:
	  Skin  8 x 8 cells, every visible face of every part
	  Band  1 x 1: one white mask image stretched over each Torso side
	  Hair  6 x 1 strip: one cell per Head face in face order (Bottom unused)
	  Eyes  1 x 1: the Head Front face
]]

export type Region = { cx: number, cy: number, nx: number, ny: number }
export type Crop = {
	StudsPerTileU: number,
	StudsPerTileV: number,
	OffsetStudsU: number,
	OffsetStudsV: number,
}

local SkinLayout = {}

SkinLayout.CellsPerRow = 8
-- Art px along a cell's side, in every kind (the skin atlas: 128 art px over Grids.Skin's 8).
SkinLayout.CellPixels = 16
SkinLayout.FacesPerPart = 6
SkinLayout.PartIndex = {
	Torso = 0,
	Head = 1,
	["Right Arm"] = 2,
	["Left Arm"] = 3,
	["Right Leg"] = 4,
	["Left Leg"] = 5,
} :: { [string]: number }

-- Blender face order -> Roblox face.
SkinLayout.FaceOrder = {
	Enum.NormalId.Left, -- +X
	Enum.NormalId.Right, -- -X
	Enum.NormalId.Back, -- +Y
	Enum.NormalId.Front, -- -Y
	Enum.NormalId.Top, -- +Z
	Enum.NormalId.Bottom, -- -Z
} :: { Enum.NormalId }

-- Faces that get no Skin Texture (29 per rig): faces nobody sees, and the arms' hand ends, whose pack cell carries
-- the short-sleeve shirt rows (R2-S10-HANDEND); the bare part there shows the look's Fallback.Arms skin tone.
SkinLayout.Hidden = {
	Head = { Bottom = true },
	Torso = { Top = true, Bottom = true },
	["Right Arm"] = { Bottom = true },
	["Left Arm"] = { Bottom = true },
	["Right Leg"] = { Top = true },
	["Left Leg"] = { Top = true },
} :: { [string]: { [string]: boolean } }

-- Faces a worn kit outfit piece covers (R2-S10-OUTFITGAP). A Texture draws through a garment's thin sides (0.003-0.012
-- studs proud), so CharacterSkin paints no Skin or Band there while Theme.KitArt is on and a piece sits on the part.
-- A sleeve keeps its arm's front, back and outer side: the hand shows below the cuff. A leg keeps its Bottom (the sole
-- covers it; an outfit without one shows the skin there, not the flat leg colour).
SkinLayout.HiddenUnderOutfit = {
	Torso = { Front = true, Back = true, Left = true, Right = true },
	["Right Arm"] = { Left = true, Top = true },
	["Left Arm"] = { Right = true, Top = true },
	["Right Leg"] = { Front = true, Back = true, Left = true, Right = true },
	["Left Leg"] = { Front = true, Back = true, Left = true, Right = true },
} :: { [string]: { [string]: boolean } }

SkinLayout.Grids = {
	Skin = Vector2.new(8, 8),
	Band = Vector2.new(1, 1),
	Hair = Vector2.new(6, 1),
	Eyes = Vector2.new(1, 1),
} :: { [string]: Vector2 }

-- 0-based face index of `face` in FaceOrder.
function SkinLayout.FaceIndex(face: Enum.NormalId): number
	return (table.find(SkinLayout.FaceOrder, face) or 1) - 1
end

function SkinLayout.IsHidden(partName: string, face: Enum.NormalId): boolean
	local hidden = SkinLayout.Hidden[partName]
	return hidden ~= nil and hidden[face.Name] == true
end

-- Whether a worn outfit piece on `partName` covers `face` (CharacterSkin asks only for parts under one).
function SkinLayout.IsHiddenUnderOutfit(partName: string, face: Enum.NormalId): boolean
	local hidden = SkinLayout.HiddenUnderOutfit[partName]
	return hidden ~= nil and hidden[face.Name] == true
end

-- The cell a part face reads in an atlas of `kind`, or nil when that kind has none.
function SkinLayout.Region(kind: string, partName: string, face: Enum.NormalId): Region?
	local grid = SkinLayout.Grids[kind]
	if not grid then
		return nil
	end
	local faceIndex = SkinLayout.FaceIndex(face)
	if kind == "Hair" then
		if partName ~= "Head" or face == Enum.NormalId.Bottom then
			return nil
		end
		return { cx = faceIndex, cy = 0, nx = grid.X, ny = grid.Y }
	elseif kind == "Band" then
		if partName ~= "Torso" or face == Enum.NormalId.Top or face == Enum.NormalId.Bottom then
			return nil
		end
		return { cx = 0, cy = 0, nx = grid.X, ny = grid.Y }
	elseif kind == "Eyes" then
		if partName ~= "Head" or face ~= Enum.NormalId.Front then
			return nil
		end
		return { cx = 0, cy = 0, nx = grid.X, ny = grid.Y }
	end
	local partIndex = SkinLayout.PartIndex[partName]
	if partIndex == nil then
		return nil
	end
	local cell = partIndex * SkinLayout.FacesPerPart + faceIndex
	return {
		cx = cell % SkinLayout.CellsPerRow,
		cy = cell // SkinLayout.CellsPerRow,
		nx = grid.X,
		ny = grid.Y,
	}
end

-- Width and height in studs of a box face (U along the face's horizontal).
function SkinLayout.FaceSize(size: Vector3, face: Enum.NormalId): Vector2
	if face == Enum.NormalId.Front or face == Enum.NormalId.Back then
		return Vector2.new(size.X, size.Y)
	elseif face == Enum.NormalId.Left or face == Enum.NormalId.Right then
		return Vector2.new(size.Z, size.Y)
	end
	return Vector2.new(size.X, size.Z)
end

-- Texture tiling that shows one cell across a face of `faceSize` studs. With `insetPixels` (art px,
-- over 0 and under half a cell) that much stays off the face on every edge of the cell, so texture
-- filtering never reads the next cell (R2-S10-SKINEDGE). No inset, or one that would leave no cell,
-- gives exactly the whole cell, as before.
-- Offsets are positive: Roblox samples at (position + offset) / tile (seen on the Skin_Debug rig).
function SkinLayout.Crop(region: Region, faceSize: Vector2, insetPixels: number?): Crop
	local inset = insetPixels or 0
	if not (inset > 0 and inset * 2 < SkinLayout.CellPixels) then
		return {
			StudsPerTileU = faceSize.X * region.nx,
			StudsPerTileV = faceSize.Y * region.ny,
			OffsetStudsU = region.cx * faceSize.X,
			OffsetStudsV = region.cy * faceSize.Y,
		}
	end
	local edge = inset / SkinLayout.CellPixels -- of a cell
	local span = 1 - 2 * edge -- of a cell, shown across the face
	local tileU = faceSize.X * region.nx / span
	local tileV = faceSize.Y * region.ny / span
	return {
		StudsPerTileU = tileU,
		StudsPerTileV = tileV,
		OffsetStudsU = (region.cx + edge) * tileU / region.nx,
		OffsetStudsV = (region.cy + edge) * tileV / region.ny,
	}
end

return SkinLayout
