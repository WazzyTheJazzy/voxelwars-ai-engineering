-- v2-09-leaf-sources.luau  (world-builder, giant-pumpkin v2 drop 1, part B)  -- idempotent
-- DriftLeaves emitter hosts (the client attaches a ParticleEmitter to each): three inert, invisible, flat parts high above the walkways.
--   Workspace.Map.Hub.LeafSource            50 x 0.5 x 50 at (0, 30, 0)      over the plaza
--   Workspace.Map.FairPaths.LeafSourceWest  14 x 0.5 x 100 at (-30.5, 28, 0) over WestPath (x -36..-25, z -61..61)
--   Workspace.Map.FairPaths.LeafSourceEast  14 x 0.5 x 100 at (30.5, 28, 0)  over EastPath
-- Anchored, Transparency 1, no collide, query or touch, no shadow.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}
local map = workspace.Map
local SPECS = {
	{ map.Hub, "LeafSource", Vector3.new(50, 0.5, 50), Vector3.new(0, 30, 0) },
	{ map.FairPaths, "LeafSourceWest", Vector3.new(14, 0.5, 100), Vector3.new(-30.5, 28, 0) },
	{ map.FairPaths, "LeafSourceEast", Vector3.new(14, 0.5, 100), Vector3.new(30.5, 28, 0) },
}
for _, s in ipairs(SPECS) do
	local p = s[1]:FindFirstChild(s[2])
	if not p then
		p = Instance.new("Part")
		p.Name = s[2]
		p.Parent = s[1]
	end
	p.Size = s[3]
	p.CFrame = CFrame.new(s[4])
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	out[#out + 1] = string.format("%s: size=(%g, %g, %g) pos=(%g, %g, %g) inert=%s", p:GetFullName(), p.Size.X, p.Size.Y, p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, tostring(not p.CanCollide and not p.CanQuery and not p.CanTouch))
end
return table.concat(out, "\n")
