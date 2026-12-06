assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, world-builder run 4, chunk 4: take the temporary Club-view stage away and put the Studio viewport camera back EXACTLY as chunk 1 found it.
-- Run through execute_luau (Edit). Restores the camera from the values chunk 2 stashed on Workspace.WB4_TempStage (attributes CamCFrame / CamFocus / CamFov / CamType) and compares
-- them with the numbers chunk 1 read before anything was touched: type Scriptable, fov 70, CFrame (0, 14, 30) looking down 18.4 degrees, Focus (0, 7.67543983, 11.0263405).
-- Then proves the place is back to Workspace = Map, Terrain, Camera, no WB4 / ClubStage leftovers anywhere, and the tag counts are the architecture's (a leftover clone would add one).
local CollectionService = game:GetService("CollectionService")
local stage = workspace:FindFirstChild("WB4_TempStage")
local out = {}
local cam = workspace.CurrentCamera
if stage then
	local cf, focus, fov, ctype = stage:GetAttribute("CamCFrame"), stage:GetAttribute("CamFocus"), stage:GetAttribute("CamFov"), stage:GetAttribute("CamType")
	assert(typeof(cf) == "CFrame" and typeof(focus) == "CFrame" and type(fov) == "number" and type(ctype) == "string", "the stage lost the camera stash; restore by hand from the chunk 1 numbers")
	cam.CFrame = cf
	cam.Focus = focus
	cam.FieldOfView = fov
	if cam.CameraType.Name ~= ctype then
		cam.CameraType = Enum.CameraType[ctype]
	end
	stage:Destroy()
	out[#out + 1] = "stage destroyed, camera restored from the stash"
else
	out[#out + 1] = "no stage present (already cleaned)"
end

-- compare with the chunk 1 reading (full float precision)
local WANT_CF = { 0, 14, 30, 1, 0, 0, 0, 0.9486830234527588, 0.3162280023097992, 0, -0.3162280023097992, 0.9486830234527588 }
local WANT_FOCUS = { 0, 7.675439834594727, 11.02634048461914, 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function maxDiff(a, b)
	local m = 0
	for i = 1, #a do
		m = math.max(m, math.abs(a[i] - b[i]))
	end
	return m
end
local cfDiff = maxDiff({ cam.CFrame:GetComponents() }, WANT_CF)
local focusDiff = maxDiff({ cam.Focus:GetComponents() }, WANT_FOCUS)
out[#out + 1] = string.format("camera: type %s (want Scriptable), fov %.9g (want 70), CFrame max component diff %.2e, Focus max component diff %.2e", cam.CameraType.Name, cam.FieldOfView, cfDiff, focusDiff)
out[#out + 1] = (cam.CameraType == Enum.CameraType.Scriptable and cam.FieldOfView == 70 and cfDiff < 1e-6 and focusDiff < 1e-6) and "CAMERA RESTORED EXACTLY" or "CAMERA MISMATCH"

local kids = {}
for _, c in ipairs(workspace:GetChildren()) do
	kids[#kids + 1] = c.Name
end
out[#out + 1] = "Workspace children: " .. table.concat(kids, ", ")
local leftovers = {}
for _, d in ipairs(game:GetDescendants()) do
	if d.Name:find("WB4") or d.Name:find("ClubStage") then
		leftovers[#leftovers + 1] = d:GetFullName()
	end
end
out[#out + 1] = "WB4 / ClubStage leftovers: " .. (#leftovers == 0 and "none" or table.concat(leftovers, ", "))
local parts = 0
for _, d in ipairs(workspace.Map:GetDescendants()) do
	if d:IsA("BasePart") then
		parts += 1
	end
end
out[#out + 1] = "BaseParts under Workspace.Map: " .. parts .. " (340 before this run)"
local tags = {}
for _, t in ipairs({ "Booth", "CameraPoint", "CrowdFan", "CrowdField", "AgentMarker", "HeadlineScreen" }) do
	tags[#tags + 1] = t .. "=" .. #CollectionService:GetTagged(t)
end
out[#out + 1] = "tag counts: " .. table.concat(tags, " ") .. " (expected Booth=8 CameraPoint=9 CrowdFan=144 CrowdField=32 AgentMarker=8 HeadlineScreen=1)"
return table.concat(out, "\n")
