assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-30-floors.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, swapped state, needs d3-20-lib)
-- B2: Hub.GreenFloor, Lawn_1..4, WestYard, StageYard; FairPaths.NorthWalk, SouthWalk, FestivalPath, GlasshousePath. Idempotent: a piece that exists is left alone.
local B = _G.D3B
assert(B and workspace.Map:GetAttribute("Layout") == "Drop3", "load d3-20-lib and apply the swap first")
local hub, paths = workspace.Map.Hub, workspace.Map.FairPaths
local V = Vector3.new
local FLOOR = { cc = true, ct = true }
local made = {}
local function floor(parent, name, size, pos)
	if parent:FindFirstChild(name) then
		return
	end
	B.part(parent, name, size, CFrame.new(pos), "#c9a46a", FLOOR)
	table.insert(made, parent.Name .. "." .. name)
end
floor(hub, "GreenFloor", V(76, 1, 76), V(0, 0.5, 0))
floor(hub, "WestYard", V(27, 1, 35), V(-48.5, 0.5, 3.5))
floor(hub, "StageYard", V(31, 1, 82), V(50.5, 0.5, 0))
for i, x in { -16.5, -5.5, 5.5, 16.5 } do
	local name = "Lawn_" .. i
	if not hub:FindFirstChild(name) then
		B.part(hub, name, V(11, 0.2, 44), CFrame.new(x, 1.1, 0), if i % 2 == 1 then "#84ab4f" else "#779c45", { cc = false, cq = false, ct = false })
		table.insert(made, "Hub." .. name)
	end
end
floor(paths, "NorthWalk", V(208, 1, 13), V(-8, 0.5, -41.5))
floor(paths, "SouthWalk", V(208, 1, 13), V(-8, 0.5, 41.5))
-- stage B: both district paths are trimmed to 13 long (z 45..58, 8 wide as in stage A) so they stay out of the districts' Bounds (B5 zone 5)
floor(paths, "FestivalPath", V(8, 1, 13), V(90, 0.5, -51.5))
floor(paths, "GlasshousePath", V(8, 1, 13), V(90, 0.5, 51.5))
return #made .. " made: " .. table.concat(made, ", ")
