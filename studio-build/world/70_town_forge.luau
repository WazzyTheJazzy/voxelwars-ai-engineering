-- 70_town_forge.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit. Rebuilds ServerStorage.MapTown.UpgradesStall only: the Forge, footprint x 60..104, z -13..37, door (60, z 12)
-- 16 x 14 facing -X, red (#D8483A), slate floor. Interior: a solid counter (x 80..83, z 3..21; Bram behind it at (86, 12), the prompt anchor
-- 3 studs in front at (77, 12)), the kit Forge_Hearth at (97, 201.5, 12) (its pocket floor 2.0 over the origin: the kept Coals move to
-- (97, 204, 12)), the kit Anvil at (90, 19) and a quench Barrel at (90, 5), weapon racks and shields, a 3 x 3 chimney from the hearth through
-- the roof to y 258, two chandeliers. Forge courtyard (x 44..60, z -4..28): slate paving, two 1.2-tall solid low walls (x 50..60 at z -4..-3
-- and z 27..28), a striped canopy over the door, a carved board on the header, racks, shields, a grindstone and hay. No gantry posts.
-- The hearth group is not named Forge (the zone keeps a child of that name: the container of Coals).
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_forge: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("UpgradesStall")
local r = V2.room(ctx, { side = 1, z0 = -13, z1 = 37, dc = 12, dw = 16, hex = "#D8483A", floorHex = "#6E6E78", floorMat = Enum.Material.Slate, word = "UPGRADES" })
local box, up, int = r.box, r.Upper, r.Interior
local WOOD, STEEL = "#8B5A2B", "#6E6E78"
box(int, "Counter", 80, 83, 201.5, 205.5, 3, 21, WOOD, { solid = true })
local hearth = V2.put(ctx, int, "Forge_Hearth", "ForgeHearth", V2.at(97, 201.5, 12, 0))
for _, c in ipairs(hearth:GetChildren()) do
	if c:IsA("BasePart") and c.CanCollide then
		c.Size = Vector3.new(math.max(c.Size.X, 1), math.max(c.Size.Y, 1), math.max(c.Size.Z, 1)) -- the four 0.9 post boxes: 1.0 on both thin axes
	end
end
V2.put(ctx, int, "Anvil", "ForgeAnvil", V2.at(90, 201.5, 19, 0))
V2.put(ctx, int, "Barrel", "QuenchBarrel", V2.at(90, 201.5, 5, 0))
box(int, "WeaponRack_North", 70, 80, 203, 208, -10, -9, STEEL)
box(int, "WeaponRack_South", 70, 80, 203, 208, 33, 34, STEEL)
box(int, "Shield_1", 84, 86, 205, 207, -9.3, -9, "#C9302C")
box(int, "Shield_2", 88, 90, 205, 207, -9.3, -9, "#2F7FD6")
box(int, "Shield_3", 85, 87, 205, 207, 33.7, 34, "#D8B040")
box(up, "Chimney", 95.5, 98.5, 215.6, 258, 10.5, 13.5, "#7A3A30")
r.chandelier(1, 82, -1)
r.chandelier(2, 82, 25)
local box2 = V2.box
box2(ctx, "Courtyard", "Courtyard_Paving", 44, 60, 201, 201.5, -4, 28, STEEL, { solid = true, mat = Enum.Material.Slate })
box2(ctx, "Courtyard", "Courtyard_Wall_North", 50, 60, 201.5, 202.7, -4, -3, "#8F8A80", { solid = true })
box2(ctx, "Courtyard", "Courtyard_Wall_South", 50, 60, 201.5, 202.7, 27, 28, "#8F8A80", { solid = true })
for i, c in ipairs({ "#D8483A", "#F2E8D5", "#D8483A" }) do
	box2(ctx, "Courtyard", "CanopyStripe_" .. i, 54, 60, 215.5, 216.5, 4 + (i - 1) * 16 / 3, 4 + i * 16 / 3, c)
end
box2(ctx, "Courtyard", "ForgeBoard", 59.6, 60, 217.5, 219.5, 5, 19, "#5A3A1E")
box2(ctx, "Courtyard", "CourtyardRack_1", 52, 58, 201.5, 205.5, -3, -2.4, STEEL)
box2(ctx, "Courtyard", "CourtyardRack_2", 52, 58, 201.5, 205.5, 26.4, 27, STEEL)
box2(ctx, "Courtyard", "CourtyardShield_1", 53, 55, 205.5, 207.5, -2.4, -2.1, "#C9302C")
box2(ctx, "Courtyard", "CourtyardShield_2", 55, 57, 205.5, 207.5, 26.1, 26.4, "#2F7FD6")
box2(ctx, "Courtyard", "Grindstone_Block", 56, 58, 201.5, 203, 0, 2, "#9A9AA2")
box2(ctx, "Courtyard", "CourtyardHay_1", 46, 48, 201.5, 203.5, 23, 25, "#E0C060")
box2(ctx, "Courtyard", "CourtyardHay_2", 46, 48, 201.5, 203.5, -1, 1, "#E0C060")
V2.publish(ctx)
return V2.verifyTown("UpgradesStall")
