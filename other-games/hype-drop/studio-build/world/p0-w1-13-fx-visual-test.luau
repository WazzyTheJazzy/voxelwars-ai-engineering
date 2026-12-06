assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 13 (temporary): look at five Fx templates in the viewport. Clones of ReplicatedStorage.Assets.Fx.<Name> are parented to
-- invisible anchors in a temporary Workspace.P0_FxTest folder, with the clone's emitters switched on at a steady Rate (the templates themselves are never touched), so that one
-- capture shows the shape: GearLand (the dust ring must lie flat), PyroGlow, PyroBurst Sparks, AuraWisp, TapSpark. Chunk 14 destroys the folder.
local Fx = game:GetService("ReplicatedStorage").Assets.Fx
local old = workspace:FindFirstChild("P0_FxTest")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "P0_FxTest"
folder.Parent = workspace

local function anchor(name, x)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(1, 1, 1)
	p.CFrame = CFrame.new(x, 1, 30)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Parent = folder
	return p
end

local specs = {
	{ "GearLand", -16, 30 },
	{ "PyroGlow", -8, nil },
	{ "PyroBurst", 0, 30 },
	{ "AuraWisp", 8, nil },
	{ "TapSpark", 16, 30 },
}
for _, s in ipairs(specs) do
	local p = anchor("Anchor_" .. s[1], s[2])
	local clone = Fx[s[1]]:Clone()
	clone.Parent = p
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			if s[3] then
				d.Rate = s[3]
			end
			d.Enabled = true
		elseif d:IsA("PointLight") then
			d.Enabled = true
		end
	end
end
return "test emitters on in Workspace.P0_FxTest: " .. #folder:GetChildren()
