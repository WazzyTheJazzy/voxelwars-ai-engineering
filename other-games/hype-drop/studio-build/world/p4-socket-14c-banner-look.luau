assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 follow-up, chunk 14c (inspection only): a temporary look scene for the stadium BannerPanel, Workspace.P4_Banner at z 300 (far from the Game Master's
-- P4_Look at x 600..900, which is not touched): clone 1 at (400, 84, 300) with the RB12 occluders cloned from Templates.Gear (fireworks rack, jumbotron frames) for the booth view,
-- clone 2 at (440, 84, 300) bare for a close look. screen_capture from (400, 93, 352) toward (400, 93, 300) at Fov 45 is the booth camera; from (440, 91, 326) toward
-- (440, 90.5, 300) is the close view. A decal needs a few seconds to load in Edit mode: the first capture right after the build showed the plain dark panel, a capture 3 s later
-- showed the equaliser. Destroyed by chunk 14d.
local ServerStorage = game:GetService("ServerStorage")
local old = workspace:FindFirstChild("P4_Banner")
if old then old:Destroy() end
local view = Instance.new("Folder")
view.Name = "P4_Banner"
view.Parent = workspace
local function slab(name, size, cf, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = view
	return p
end
local gear = ServerStorage.Templates.Gear
for i, withOccluders in ipairs({ true, false }) do
	local O = Vector3.new(400 + (i - 1) * 40, 84, 300)
	slab("Deck_" .. i, Vector3.new(36, 4, 40), CFrame.new(O + Vector3.new(0, -2, 14)), Color3.fromHex("2A1C4A"))
	slab("Backdrop_" .. i, Vector3.new(36, 24, 1), CFrame.new(O + Vector3.new(0, 18, -5.5)), Color3.fromHex("0B0716"))
	local c = ServerStorage.Templates.Venues.stadium:Clone()
	c.Name = "stadium_" .. i
	c.Parent = view
	c:PivotTo(CFrame.new(O))
	if withOccluders then
		local rack = gear.fireworks:Clone()
		rack.Name = "occluder_fireworks"
		rack.Parent = view
		rack:PivotTo(CFrame.new(O + Vector3.new(0, 11.5, 3.8)))
		local jumbo = gear.jumbotrons:Clone()
		jumbo.Name = "occluder_jumbotrons"
		jumbo.Parent = view
		jumbo:PivotTo(CFrame.new(O + Vector3.new(0, 8, 3.8)))
	end
end
workspace.CurrentCamera.FieldOfView = 45
return "banner look scene built at (400/440, 84, 300)"
