assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 13b (temporary experiments, kept for the record): how to make GearLand's dust ring lie flat.
-- These ran as three separate execute_luau calls after chunk 13 (the first of them, and the camera Fov / CFrame set and restore calls, ran WITHOUT the GameId assert in the call itself;
-- the place was the same open session, and the chunks before and after carry it). Everything lives in Workspace.P0_FxTest (clones only, the Fx templates are never touched);
-- chunk 14 destroys the folder. Results, read from screen_capture:
--   run 1: chunk 13's GearLand clone with LightEmission 1 / Rate 80 showed nothing at all in two captures (a clone tweaked after it had started emitting; not pursued).
--   run 2: four fresh clones (A baseline, B Drag 0, C Top + SpreadAngle (180,180), D slow) all emitted: soft clouds, shape unreadable (overexposed, LightEmission 1).
--   run 3: small bright sparks, Drag 0, Speed 8, Lifetime 1.5, EmissionDirection Front, from above:
--          SpreadAngle (180, 0)  -> ONE STRAIGHT LINE along Z (a vertical ring in the YZ plane)           -> wrong for a dust ring
--          SpreadAngle (0, 180)  -> a filled disc about the emitter; from the side one thin horizontal line -> flat ring, correct
--   => GearLand.DustRing SpreadAngle = (0, 180) (chunk 3 / 3b).
-- Run through execute_luau (Edit). Section 3 is the one that decided it.
local Fx = game:GetService("ReplicatedStorage").Assets.Fx

local function freshFolder()
	local old = workspace:FindFirstChild("P0_FxTest")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "P0_FxTest"
	folder.Parent = workspace
	return folder
end

local function anchor(folder, name, cframe)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(1, 1, 1)
	p.CFrame = cframe
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Parent = folder
	return p
end

-- section 2: four variants side by side
local folder = freshFolder()
local variants = {
	{ "A_baseline_LE1", -12, function(e) e.LightEmission = 1 e.Rate = 60 end },
	{ "B_noDrag", -4, function(e) e.LightEmission = 1 e.Rate = 60 e.Drag = 0 end },
	{ "C_top_sphere", 4, function(e) e.LightEmission = 1 e.Rate = 60 e.EmissionDirection = Enum.NormalId.Top e.SpreadAngle = Vector2.new(180, 180) end },
	{ "D_front_ring_slow", 12, function(e) e.LightEmission = 1 e.Rate = 60 e.Drag = 0 e.Speed = NumberRange.new(3, 4) e.Lifetime = NumberRange.new(1.5, 2) end },
}
for _, v in ipairs(variants) do
	local p = anchor(folder, "Anchor_" .. v[1], CFrame.new(v[2], 1.5, 30))
	local clone = Fx.GearLand:Clone()
	clone.Name = v[1]
	clone.Parent = p
	local e = clone.DustRing
	e.Enabled = true
	v[3](e)
end
task.wait(2.5)

-- section 3: the geometry test (capture from (0, 40, 30.5) looking at (0, 3, 30), then from (0, 3, 62) looking at (0, 3, 30))
folder = freshFolder()
local p = anchor(folder, "Anchor_RingGeometry", CFrame.new(0, 3, 30))
local clone = Fx.GearLand:Clone()
clone.Parent = p
local e = clone.DustRing
e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
e.Color = ColorSequence.new(Color3.fromHex("FFD34D"))
e.LightEmission = 1
e.Rate = 120
e.Drag = 0
e.Speed = NumberRange.new(8, 8)
e.Lifetime = NumberRange.new(1.5, 1.5)
e.Size = NumberSequence.new(0.5)
e.Transparency = NumberSequence.new(0)
e.Enabled = true
task.wait(2.5) -- capture 1 here with SpreadAngle (180, 0): a line
e.Enabled = false
e.SpreadAngle = Vector2.new(0, 180)
task.wait(2.2)
e.Enabled = true
task.wait(2.5) -- captures 2 and 3 here with SpreadAngle (0, 180): a disc, and a thin line from the side
return "ring tests running in Workspace.P0_FxTest (destroy with chunk 14)"
