assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, view chunk 3 (inspection only): clones the Templates.Arena models into Workspace.P4_View at z 250 (Barricade x2, SkyHead, WingTower) and
-- tests the three Texture templates on temporary Transparency 1 Parts (Lattice on the four side faces of a 2 x 32 x 2 post, CrowdStrip1/2 on Face Back of 22 x 5 strips).
-- Destroyed by the clean-up chunk (everything it makes is named Arena_*).
local ServerStorage = game:GetService("ServerStorage")
local arenaT = ServerStorage.Templates.Arena
local view = workspace:FindFirstChild("P4_View") or Instance.new("Folder")
view.Name = "P4_View"
view.Parent = workspace
for _, c in ipairs(view:GetChildren()) do
	if c.Name:sub(1, 6) == "Arena_" then c:Destroy() end
end
local function put(model, name, pos)
	local c = model:Clone()
	c.Name = "Arena_" .. name
	c.Parent = view
	c:PivotTo(CFrame.new(pos))
	return c
end
put(arenaT.Barricade, "Barricade1", Vector3.new(396, 85.5, 250))
put(arenaT.Barricade, "Barricade2", Vector3.new(404, 85.5, 250))
put(arenaT.SkyHead, "SkyHead", Vector3.new(412, 87, 250))
put(arenaT.WingTower, "WingTower", Vector3.new(424, 96, 250))
local post = Instance.new("Part")
post.Name = "Arena_LatticePost"
post.Size = Vector3.new(2, 32, 2)
post.CFrame = CFrame.new(440, 100, 250)
post.Transparency = 1
post.Anchored = true
post.CanCollide = false
post.CanQuery = false
post.CanTouch = false
post.CastShadow = false
for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }) do
	local t = arenaT.Lattice:Clone()
	t.Face = face
	t.Parent = post
end
post.Parent = view
for i, n in ipairs({ "CrowdStrip1", "CrowdStrip2" }) do
	local p = Instance.new("Part")
	p.Name = "Arena_" .. n .. "_test"
	p.Size = Vector3.new(22, 5, 0.1)
	p.CFrame = CFrame.new(462, 86.5 + (i - 1) * 6, 250)
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	local t = arenaT[n]:Clone()
	t.Face = Enum.NormalId.Back
	t.Parent = p
	p.Parent = view
end
workspace.CurrentCamera.FieldOfView = 60
return "arena views placed at z 250"
