assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-143-play-hub4-setup.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; the fourth session, its Hub re-shoot)
-- d41-141's Hub part with what the third session's frames showed to change: the growers' poses pulled back so that Mabel's card stays out of the top fifth (R1 low three-quarter from the south-west, R2 three-quarter
-- from the stage deck's south-east corner, R3 straight); the Host hidden WITH her face decal (the decal had stayed in the air at her head as a floating smile in the third session's stage frames: Decals and Textures
-- have their own Transparency, LocalTransparencyModifier does not reach them) and her badge, put back at the end; the stage poses on the Patch Pumpkin looks only (the Lumina set read paler and less distinct,
-- the Patch set is the free starter crop): R4 straight, R5 from the north-west, R6 from the south-west, R7 closer from the north-west. Seven poses, seven seconds each, from 12 s after the call.
local WB = _G.WB155
local RS = game:GetService("ReplicatedStorage")
local Content = require(RS.Shared.Config.Content)
local Balance = require(RS.Shared.Config.Balance)
local PumpkinLook = require(RS.Shared.PumpkinLook)
local Visual = Balance.Visual
local out = {}

function WB.stageLooks(cropId: string, lbs: number, center: Vector3, floorY: number, spacing: number, faceAt: Vector3): string
	local crop = Content.CropById[cropId]
	assert(crop, "no crop " .. cropId)
	local folder = WB.stage()
	for _, old in folder:GetChildren() do
		if string.sub(old.Name, 1, 11) == "WB155Look_" then
			old:Destroy()
		end
	end
	local across = (faceAt - center) * Vector3.new(1, 0, 1)
	across = if across.Magnitude > 0 then across.Unit else Vector3.new(-1, 0, 0)
	local right = Vector3.new(across.Z, 0, -across.X) -- to the viewer's right when it looks along -across (looking east, right is +Z)
	local lines = {}
	for index, id in { "golden", "frosted", "moonlit" } do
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
		model:ScaleTo(PumpkinLook.scaleFor(lbs))
		local at = Vector3.new(center.X, floorY, center.Z) + right * (spacing * (index - 2))
		model:PivotTo(CFrame.lookAt(at, Vector3.new(faceAt.X, floorY, faceAt.Z)))
		model.Parent = folder
		PumpkinLook.apply(model, crop, mutation)
		PumpkinLook.setRosette(model, lbs)
		local body = model:FindFirstChild("Body")
		if body and body:IsA("BasePart") then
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
		table.insert(lines, string.format("%s %s: %.0f lbs, scale %.3f at (%.1f, %.1f, %.1f)", mutation.displayName, crop.displayName, lbs, PumpkinLook.scaleFor(lbs), at.X, at.Y, at.Z))
	end
	return table.concat(lines, "; ")
end

local STAGE_CENTER, STAGE_FLOOR, STAGE_SPACING, STAGE_FACE = Vector3.new(46, 0, 0), 4.0, 5.4, Vector3.new(20, 0, 0)
local host = workspace.Map.Hub.People:FindFirstChild("Host")
local hostSeen: { [Instance]: number } = {}
local function hideHost(on: boolean)
	if host then
		for _, d in host:GetDescendants() do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = if on then 1 else 0
			elseif d:IsA("Decal") or d:IsA("Texture") then
				if hostSeen[d] == nil then
					hostSeen[d] = d.Transparency
				end
				d.Transparency = if on then 1 else hostSeen[d]
			elseif d:IsA("BillboardGui") then
				d.Enabled = not on
			end
		end
	end
end

table.insert(out, WB.hideSelf(true))
table.insert(out, WB.say("mabel", "MabelHello"))
table.insert(out, WB.round(60))
table.insert(out, WB.stageLooks("patch", 125, STAGE_CENTER, STAGE_FLOOR, STAGE_SPACING, STAGE_FACE))
local su = workspace:GetServerTimeNow()
local du = DateTime.now().UnixTimestampMillis / 1000
local t0 = su + 12
table.insert(out, WB.timeline({
	{ dt = 0, eye = Vector3.new(42, 2.6, 37.5), at = Vector3.new(58, 5.6, 22), fov = 38 }, -- R1 low three-quarter from the south-west, pulled back
	{ dt = 7, eye = Vector3.new(50, 4.0, 4), at = Vector3.new(58, 5.4, 20), fov = 42 }, -- R2 three-quarter from the stage deck's south-east corner
	{ dt = 14, eye = Vector3.new(35, 3.3, 21.5), at = Vector3.new(58, 5.7, 20), fov = 40 }, -- R3 straight, mid
	{ dt = 21, eye = Vector3.new(24, 3.8, 0), at = Vector3.new(46, 5.8, 0), fov = 34 }, -- R4 stage straight
	{ dt = 28, eye = Vector3.new(28, 3.6, -11), at = Vector3.new(46, 5.6, 0), fov = 32 }, -- R5 from the north-west
	{ dt = 35, eye = Vector3.new(28, 3.6, 11), at = Vector3.new(46, 5.6, 0), fov = 32 }, -- R6 from the south-west
	{ dt = 42, eye = Vector3.new(31, 3.4, -7.5), at = Vector3.new(46, 5.4, 1), fov = 28 }, -- R7 closer from the north-west
}, t0))
task.delay(12 + 19, hideHost, true)
task.delay(12 + 51, hideHost, false)
table.insert(out, string.format("server now %.3f; t0 server %.3f = machine %.3f (frames: StartAt machine %.3f, Every 7, 7 frames)", su, t0, du + 12, du + 16))
return table.concat(out, "\n")
