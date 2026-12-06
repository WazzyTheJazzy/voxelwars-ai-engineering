assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, view chunk 2 (inspection only): the compact form of v1 used while iterating. Rebuilds only the views named in IDS inside Workspace.P4_View
-- (a deck slab, the dark HeadlineScreen backdrop, the clone, and the RB12 occluders cloned from Templates.Gear: the fireworks rack from the Festival on, the jumbotron
-- frames from the Stadium on) and sets the Studio camera FOV (45 = the game camera). Then screen_capture from (O.x, O.y + 9, O.z + 52) toward (O.x, O.y + 9, O.z)
-- for the booth view (venue pivot O = (400 + 40 (i - 1), 84, 300)). Also removes the TileTest_* plates of v4.
local ServerStorage = game:GetService("ServerStorage")
local IDS = { "stadium" }
local order = { "garage", "club", "festival", "stadium", "space" }
local view = workspace:FindFirstChild("P4_View") or Instance.new("Folder")
view.Name = "P4_View"
view.Parent = workspace
for _, c in ipairs(view:GetChildren()) do
	if c.Name:sub(1, 8) == "TileTest" then c:Destroy() end
end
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
local out = {}
for _, id in ipairs(IDS) do
	for _, c in ipairs(view:GetChildren()) do
		if c.Name == id or c.Name == "Deck_" .. id or c.Name == "Backdrop_" .. id or c.Name == "occluder_fireworks_" .. id or c.Name == "occluder_jumbotrons_" .. id then c:Destroy() end
	end
	local i = table.find(order, id)
	local O = Vector3.new(400 + (i - 1) * 40, 84, 300)
	slab("Deck_" .. id, Vector3.new(36, 4, 40), CFrame.new(O + Vector3.new(0, -2, 14)), Color3.fromHex("2A1C4A"))
	slab("Backdrop_" .. id, Vector3.new(36, 24, 1), CFrame.new(O + Vector3.new(0, 18, -5.5)), Color3.fromHex("0B0716"))
	local c = ServerStorage.Templates.Venues[id]:Clone()
	c.Parent = view
	c:PivotTo(CFrame.new(O))
	local gear = ServerStorage.Templates.Gear
	if i >= 3 then
		local rack = gear.fireworks:Clone()
		rack.Name = "occluder_fireworks_" .. id
		rack.Parent = view
		rack:PivotTo(CFrame.new(O + Vector3.new(0, 11.5, 3.8)))
	end
	if i >= 4 then
		local jumbo = gear.jumbotrons:Clone()
		jumbo.Name = "occluder_jumbotrons_" .. id
		jumbo.Parent = view
		jumbo:PivotTo(CFrame.new(O + Vector3.new(0, 8, 3.8)))
	end
	out[#out + 1] = id .. " at " .. tostring(O)
end
workspace.CurrentCamera.FieldOfView = 45
return table.concat(out, "\n")
