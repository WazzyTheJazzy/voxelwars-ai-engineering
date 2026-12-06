-- HYPE DROP pilot P8 chunk 3: remove the import leftovers once the templates exist, then verify.
-- Preview helper (run before the captures, delete afterwards):
--   local prev = Instance.new("Folder"); prev.Name = "P8_Preview"; prev.Parent = workspace
--   local sp = game.ServerStorage.Templates.Gear.speakers:Clone(); sp:PivotTo(CFrame.new(0, 0, -21)); sp.Parent = prev
--   local fan = game.ReplicatedStorage.Assets.Crowd.FanRig_A:Clone(); fan:PivotTo(CFrame.new(0, 0, -8)); fan.Parent = prev
--   capture from (0, 6, 12) looking at (0, 4, -21), then (0, 4, -3) looking at (0, 2.5, -8); then prev:Destroy()
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local tpl = SS.Templates.Gear.speakers
local prevCopy = RS.Assets.GearPreview.speakers
local fan = RS.Assets.Crowd.FanRig_A
assert(tpl.PrimaryPart and prevCopy.PrimaryPart and fan.PrimaryPart, "templates incomplete, do not delete the imports")

-- import leftovers (the names contain a literal dot: "speakers.Stack", "speakers.Cone")
for _, name in ipairs({ "speakers.Stack", "speakers.Cone" }) do
	local leftover = workspace:FindFirstChild(name)
	if leftover then leftover:Destroy() end
end
local pv = workspace:FindFirstChild("P8_Preview")
if pv then pv:Destroy() end
assert(workspace:FindFirstChild("FanRig_A") == nil, "Workspace.FanRig_A still present")

local out = {}
local function a2(p)
	return p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow
		and p.CollisionFidelity == Enum.CollisionFidelity.Box and p.RenderFidelity == Enum.RenderFidelity.Automatic
		and p.DoubleSided == false
end
for _, model in ipairs({ tpl, prevCopy }) do
	local bad, n = {}, 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
			if not a2(d) then table.insert(bad, d.Name) end
		end
	end
	local fp = model:GetPivot().Position
	out[#out + 1] = string.format("%s parts=%d a2Bad=[%s] pivot=(%.2f,%.2f,%.2f) primary=%s", model:GetFullName(), n,
		table.concat(bad, ","), fp.X, fp.Y, fp.Z, model.PrimaryPart.Name)
	for _, nm in ipairs({ "StackL", "StackR", "ConeL", "ConeR" }) do
		local p = model[nm]
		out[#out + 1] = string.format("  %s size=(%.3f,%.3f,%.3f) pos=(%.3f,%.3f,%.3f) look=(%.0f,%.0f,%.0f)", nm, p.Size.X, p.Size.Y,
			p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, p.CFrame.LookVector.X, p.CFrame.LookVector.Y, p.CFrame.LookVector.Z)
	end
	local cone = model.ConeL
	out[#out + 1] = string.format("  ConeL BaseSize attr=%s front z=%.3f; StackL front panel z~1.81",
		tostring(cone:GetAttribute("BaseSize")), cone.Position.Z + cone.Size.Z / 2)
	for _, nm in ipairs({ "CableTop", "Fx_Ripple", "Ripple", "SpeakerHum" }) do
		local c = 0
		for _, d in ipairs(model:GetDescendants()) do if d.Name == nm then c += 1 end end
		out[#out + 1] = "  " .. nm .. " x" .. c
	end
end
local fb = fan.Body
local bones = 0
for _, d in ipairs(fan:GetDescendants()) do if d:IsA("Bone") then bones += 1 end end
out[#out + 1] = string.format("FanRig_A bodySize=(%.3f,%.3f,%.3f) bodyPos=(%.3f,%.3f,%.3f) bones=%d pivot=%s primary=%s bodyLook=(%.0f,%.0f,%.0f) bodyAnch=%s metal=%q",
	fb.Size.X, fb.Size.Y, fb.Size.Z, fb.Position.X, fb.Position.Y, fb.Position.Z, bones, tostring(fan:GetPivot().Position),
	fan.PrimaryPart.Name, fb.CFrame.LookVector.X, fb.CFrame.LookVector.Y, fb.CFrame.LookVector.Z, tostring(fb.Anchored),
	fb.SurfaceAppearance.MetalnessMap)
out[#out + 1] = string.format("  Root size=%s transp=%s anch=%s cq=%s ct=%s cc=%s; AnimationController=%s Animator=%s InitialPoses=%s AnimSaves=%s",
	tostring(fan.Root.Size), tostring(fan.Root.Transparency), tostring(fan.Root.Anchored), tostring(fan.Root.CanQuery),
	tostring(fan.Root.CanTouch), tostring(fan.Root.CanCollide), tostring(fan:FindFirstChild("AnimationController") ~= nil),
	tostring(fan.AnimationController:FindFirstChild("Animator") ~= nil), tostring(fan:FindFirstChild("InitialPoses") ~= nil),
	tostring(fan:FindFirstChild("AnimSaves") ~= nil))
local wsKids = {}
for _, c in ipairs(workspace:GetChildren()) do table.insert(wsKids, c.Name) end
out[#out + 1] = "Workspace children: " .. table.concat(wsKids, ", ")
return table.concat(out, "\n")
