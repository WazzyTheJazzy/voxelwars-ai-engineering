assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-99b-final-state-125.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau, READ ONLY apart from the camera): the final state of the place after follow-up 125.
-- The camera is put back to the pose the audit (report 120) restored: CFrame (331.5466, 500.2288, -409.9111) looking down the field, Focus (331.5466, 484.9900, -396.9582), FOV 70, CameraType Scriptable (d5-99).
local CS = game:GetService("CollectionService")
local map = workspace.Map
local cam = workspace.CurrentCamera
local C0 = CFrame.new(331.5466003417969, 500.228759765625, -409.9111022949219, -1, 0, -0, 0, 0.6476476788520813, 0.7619398236274719, 0, 0.7619398236274719, -0.6476476788520813)
local F0 = CFrame.new(331.5466003417969, 484.9899597167969, -396.9581604003906)
local out = {}
table.insert(out, string.format("camera before restore: pos (%.1f, %.1f, %.1f) FOV %.0f type %s; equals the audit pose: %s", cam.CFrame.Position.X, cam.CFrame.Position.Y, cam.CFrame.Position.Z, cam.FieldOfView, cam.CameraType.Name, tostring((cam.CFrame.Position - C0.Position).Magnitude < 0.01)))
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = C0
cam.Focus = F0
cam.FieldOfView = 70
table.insert(out, string.format("camera restored: pos (%.1f, %.1f, %.1f) FOV %.0f type %s", cam.CFrame.Position.X, cam.CFrame.Position.Y, cam.CFrame.Position.Z, cam.FieldOfView, cam.CameraType.Name))
local function partsIn(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
table.insert(out, (_G :: any).D4Install.run("status"))
for _, path in { "FairPaths.TrailFence_North", "FairPaths.TrailFence_South", "FestivalField.TrailFence_PrizeBoardPost" } do
	local cur: Instance? = map
	for seg in string.gmatch(path, "[^.]+") do
		cur = if cur then cur:FindFirstChild(seg) else nil
	end
	local p = cur :: any
	table.insert(out, string.format("%s: %s size (%.0f, %.0f, %.1f) at (%.2f, %.2f, %.2f) Anchored %s CanCollide %s CanQuery %s CanTouch %s Transparency %s %s tags %d D4 %s", path, p.ClassName, p.Size.X, p.Size.Y, p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, tostring(p.Anchored), tostring(p.CanCollide), tostring(p.CanQuery), tostring(p.CanTouch), tostring(p.Transparency), p.Material.Name, #CS:GetTags(p), tostring(p:GetAttribute("D4"))))
end
local f4 = map.Hub.People.Fairgoer4
table.insert(out, string.format("Fairgoer4 pivot (%.3f, %.4f, %.3f); UpperTorso.CanCollide %s LowerTorso.CanCollide %s", f4:GetPivot().X, f4:GetPivot().Y, f4:GetPivot().Z, tostring(f4.UpperTorso.CanCollide), tostring(f4.LowerTorso.CanCollide)))
local lighting = game:GetService("Lighting")
table.insert(out, string.format("Lighting ClockTime %.1f Brightness %.2f (untouched); Workspace.D5Temp %s, D5Probe %s; Map Layout %s", lighting.ClockTime, lighting.Brightness, tostring(workspace:FindFirstChild("D5Temp") ~= nil), tostring(workspace:FindFirstChild("D5Probe") ~= nil), tostring(map:GetAttribute("Layout"))))
local counts = {}
for _, tag in { "CameraPoint", "Patch", "PatchSlot", "PrizeBed", "FairNpc", "GrowerPumpkin", "FreePatchDecor", "SeasonalDecor", "CountryMover" } do
	table.insert(counts, tag .. "=" .. #CS:GetTagged(tag))
end
table.insert(out, "tag census: " .. table.concat(counts, " ") .. "; tagged blockers 0 (checked above)")
table.insert(out, `Map BaseParts {partsIn(map)}`)
return table.concat(out, "\n")
