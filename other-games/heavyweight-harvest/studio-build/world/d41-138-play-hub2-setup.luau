assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-138-play-hub2-setup.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; the second session, the first Hub shoot with the looks)
-- One call after d41-127's kit: hide the own character, Mabel's FolkSay card (WB.say), the round time (tau 60: the family far away, all three growers at home because the field is closed), the three looks on the stage
-- platform (d41-136's text, parameters as its header gives for the Hub session) and a camera timeline of ten poses, seven seconds each, from 12 s after the call: A1-A5 the growers' row, B1-B5 the stage.
-- (Saved after it ran: the file name and this header are the only lines added; the code is as sent.)
local WB = _G.WB155
local out = {}
table.insert(out, WB.hideSelf(true))
table.insert(out, WB.say("mabel", "MabelHello"))
table.insert(out, WB.round(60))
-- ---- d41-136 ----
local RS = game:GetService("ReplicatedStorage")
local Content = require(RS.Shared.Config.Content)
local Balance = require(RS.Shared.Config.Balance)
local PumpkinLook = require(RS.Shared.PumpkinLook)
local Visual = Balance.Visual
local CROP, LBS = "patch", 125
local CENTER, FLOOR_Y, SPACING, FACE_AT = Vector3.new(46, 0, 0), 4.0, 5.4, Vector3.new(20, 0, 0)
local FX = true
local LOOKS = { "golden", "frosted", "moonlit" }
local crop = Content.CropById[CROP]
assert(crop, "no crop " .. CROP)
local folder = WB.stage()
for _, old in folder:GetChildren() do
	if string.sub(old.Name, 1, 11) == "WB155Look_" then
		old:Destroy()
	end
end
local across = (FACE_AT - CENTER) * Vector3.new(1, 0, 1)
across = if across.Magnitude > 0 then across.Unit else Vector3.new(-1, 0, 0)
local sideways = Vector3.new(across.Z, 0, -across.X) -- to the viewer's right when it looks along -across (looking east, right is +Z)
for index, id in LOOKS do
	local mutation = Content.MutationById[id]
	assert(mutation, "no mutation " .. id)
	local model = RS.Assets.PumpkinPreview:Clone()
	model.Name = "WB155Look_" .. id
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
		end
	end
	model:ScaleTo(PumpkinLook.scaleFor(LBS))
	local at = Vector3.new(CENTER.X, FLOOR_Y, CENTER.Z) + sideways * (SPACING * (index - 2))
	model:PivotTo(CFrame.lookAt(at, Vector3.new(FACE_AT.X, FLOOR_Y, FACE_AT.Z)))
	model.Parent = folder
	PumpkinLook.apply(model, crop, mutation)
	PumpkinLook.setRosette(model, LBS)
	local body = model:FindFirstChild("Body")
	if FX and body and body:IsA("BasePart") then
		if mutation.lightHex then
			local light = Instance.new("PointLight")
			light.Name = "MutationLight"
			light.Color = Color3.fromHex(mutation.lightHex)
			light.Range = Visual.MutationLightRange
			light.Brightness = Visual.MutationLightBrightness
			light.Parent = body
		end
		local template = RS.Assets.Fx:FindFirstChild(mutation.fxKey)
		if template then
			local copy = template:Clone()
			copy.CFrame = CFrame.identity
			local list = {}
			for _, e in copy:GetChildren() do
				if e:IsA("ParticleEmitter") then
					table.insert(list, e)
				end
			end
			for _, e in list do
				e.Rate = math.min(e.Rate, Visual.ShowFxMaxRate / #list)
				e.Enabled = true
			end
			copy.Parent = body
		end
	end
	local _, size = model:GetBoundingBox()
	table.insert(out, string.format("%s %s %s: %.0f lbs, scale %.3f, width %.1f at (%.1f, %.1f, %.1f)", mutation.displayName, crop.displayName, mutation.id, LBS, PumpkinLook.scaleFor(LBS), size.X, at.X, at.Y, at.Z))
end
-- ---- the timeline ----
local su = workspace:GetServerTimeNow()
local du = DateTime.now().UnixTimestampMillis / 1000
local t0 = su + 12
table.insert(out, WB.timeline({
	{ dt = 0, eye = Vector3.new(38, 3.5, 19.5), at = Vector3.new(58, 5.7, 19.8), fov = 42 }, -- A1 straight-on lineup
	{ dt = 7, eye = Vector3.new(44, 3.2, 32), at = Vector3.new(58, 5.6, 21), fov = 44 }, -- A2 three-quarter from the south-west
	{ dt = 14, eye = Vector3.new(33, 2.6, 20), at = Vector3.new(58, 5.9, 20), fov = 36 }, -- A3 low, far, straight
	{ dt = 21, eye = Vector3.new(36, 5.6, 8), at = Vector3.new(58, 5.4, 21), fov = 44 }, -- A4 high from the north-west
	{ dt = 28, eye = Vector3.new(42, 3.4, 27), at = Vector3.new(58, 5.8, 23), fov = 34 }, -- A5 tighter on Theo and Mabel
	{ dt = 35, eye = Vector3.new(22, 5.0, 0), at = Vector3.new(46, 5.8, 0), fov = 34 }, -- B1 stage, straight
	{ dt = 42, eye = Vector3.new(26, 5.2, -10), at = Vector3.new(46, 5.6, 0), fov = 34 }, -- B2 stage, three-quarter from the north-west
	{ dt = 49, eye = Vector3.new(28, 8, 9), at = Vector3.new(46, 5.0, 0), fov = 34 }, -- B3 stage, high from the south-west
	{ dt = 56, eye = Vector3.new(32, 4.8, 3), at = Vector3.new(46, 5.4, 1.5), fov = 30 }, -- B4 stage, close
	{ dt = 63, eye = Vector3.new(20, 3.6, 0), at = Vector3.new(46, 5.6, 0), fov = 40 }, -- B5 stage, wide and low
}, t0))
table.insert(out, string.format("server now %.3f; t0 server %.3f = machine %.3f (frames: StartAt machine %.3f, Every 7)", su, t0, du + 12, du + 16))
return table.concat(out, "\n")
