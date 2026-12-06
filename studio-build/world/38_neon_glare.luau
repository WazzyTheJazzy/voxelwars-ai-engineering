-- 38_neon_glare.luau (VoxelWars fidelity build 1, look pass). execute_luau, Edit. Run once, after 37.
-- Under the GoldenHour preset the portal face and lanterns blew out to flat colour.
-- Every Neon part in Workspace.Map goes 25% darker, which keeps the glow and lets the hue through.
-- Not idempotent: it multiplies the current colour, so run it only on a place that has not had it.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local KEEP = 0.75
local changed = 0
for _, part in workspace.Map:GetDescendants() do
	if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
		local c = part.Color
		part.Color = Color3.new(c.R * KEEP, c.G * KEEP, c.B * KEEP)
		changed += 1
	end
end
return "neon parts darkened=" .. changed
