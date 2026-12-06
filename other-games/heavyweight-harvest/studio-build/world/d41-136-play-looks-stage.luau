assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-136-play-looks-stage.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock; needs _G.WB155 from d41-127)
-- Staging for the "What will yours become?" frames, client-local and gone at stop (WB.stop() removes Workspace.WB155Stage): three display pumpkins side by side in the game's own looks, Golden, Frosted and Moonlit,
-- each a clone of ReplicatedStorage.Assets.PumpkinPreview (the model the Podium, the growers' giants and WeighIn's copies use) rendered the way WeighIn.copyFor renders a look: scaled to PumpkinLook.scaleFor(lbs),
-- PumpkinLook.apply(model, crop, mutation) and PumpkinLook.setRosette(model, lbs), then the mutation's PointLight (Moonlit: lightHex, Visual.MutationLightRange and MutationLightBrightness) on the Body and a copy of its
-- Assets.Fx template (GoldSparkle, FrostFlecks, MoonMotes) on the Body at Visual.ShowFxMaxRate particles a second, exactly Fx.attach's work. Nothing here is a look the game does not have: Content.Mutations rows golden,
-- frosted, moonlit on Content.Crops row CROP. The models are anchored, inert (no collision, touch or query), face FACE_AT and stand on FLOOR_Y at CENTER, SPACING apart along the line at right angles to the view.
-- Parameters: the first lines (CROP, LBS, CENTER, FLOOR_Y, SPACING, FACE_AT, FX); the Hub session ran CROP "patch", LBS 125, the stage platform (CENTER (46, 0), FLOOR_Y 4.0), FACE_AT (20, 0).
local WB = _G.WB155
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
local out = {}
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
return table.concat(out, "\n")
