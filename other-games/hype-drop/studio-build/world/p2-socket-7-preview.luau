-- HYPE DROP Phase 2 socketing, preview scene (temporary; destroyed by chunk 8). Clones each gear template, the DJDeck and the headphones on a
-- default R15 dummy into Workspace.P2_Preview in a row at y 610 (templates keep their local frame, origin = the anchor), turns on the
-- emitters, lights and beams of the CLONES only (so the real templates stay Enabled=false), and returns the camera table for screen_capture.
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local old = workspace:FindFirstChild("P2_Preview")
if old then old:Destroy() end
local root = Instance.new("Folder")
root.Name = "P2_Preview"
root.Parent = workspace

local Y0 = 610
local ORDER = { "lightbars", "haze", "confetti", "lasers", "ledpanels", "mirrorball", "sparks", "fireworks", "jumbotrons", "hologram", "speakers" }
-- front camera per id: { distance, lookY offset from Y0 }
local CAM = {
	lightbars = { 11, -0.7 }, haze = { 9, 0.8 }, confetti = { 8, 1.5 }, lasers = { 9, 0 }, ledpanels = { 18, 3.8 },
	mirrorball = { 16, 4 }, sparks = { 16, 0.75 }, fireworks = { 10, 1 }, jumbotrons = { 20, 3.6 }, hologram = { 14, 5 }, speakers = { 18, 4 },
}

-- wall behind everything
local wall = Instance.new("Part")
wall.Name = "P2_Wall"
wall.Anchored = true
wall.CanCollide = false
wall.Material = Enum.Material.SmoothPlastic
wall.Color = Color3.fromRGB(70, 66, 96)
wall.Size = Vector3.new(560, 60, 1)
wall.CFrame = CFrame.new(230, Y0 + 12, -8)
wall.Parent = root

-- target for beams (an invisible part with attachments ~30 studs in front and 20 below)
local function makeTarget(x)
	local tgt = Instance.new("Part")
	tgt.Name = "P2_BeamTarget"
	tgt.Anchored = true
	tgt.CanCollide = false
	tgt.Transparency = 1
	tgt.Size = Vector3.new(1, 1, 1)
	tgt.Position = Vector3.new(x, Y0 - 12, 26)
	tgt.Parent = root
	return tgt
end

local out = {}
local x = 0
for _, id in ipairs(ORDER) do
	local m = SS.Templates.Gear[id]:Clone()
	m.Name = "P2_" .. id
	m.Parent = root
	m:PivotTo(CFrame.new(x, Y0, 0))
	local tgt = makeTarget(x)
	local n = 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			d.Rate = math.max(d.Rate, 25)
			d.Enabled = true
		elseif d:IsA("Light") then
			d.Enabled = true
		elseif d:IsA("Beam") then
			n += 1
			local a1 = Instance.new("Attachment")
			a1.Name = "P2_End" .. n
			a1.Parent = tgt
			a1.WorldPosition = tgt.Position + Vector3.new((n - 3) * 3, 0, 0)
			d.Attachment1 = a1
			d.Enabled = true
		end
	end
	local cam = CAM[id]
	out[#out + 1] = string.format("%s: x=%d  camera (%d, %.2f, %.1f) look (%d, %.2f, 0)", id, x, x, Y0 + cam[2], cam[1], x, Y0 + cam[2])
	x += 40
end

-- DJDeck
do
	local deck = SS.Templates.Booth.DJDeck:Clone()
	deck.Name = "P2_DJDeck"
	deck.Parent = root
	deck:PivotTo(CFrame.new(x, Y0, 0))
	out[#out + 1] = string.format("DJDeck: x=%d front camera (%d, %.2f, 10) look (%d, %.2f, 0); top view camera (%d, %.2f, 6) look (%d, %.2f, 0)", x, x, Y0 + 2.5, x, Y0 + 2, x, Y0 + 12, x, Y0 + 3.6)
	x += 40
end

-- default R15 dummy wearing the headphones, facing +Z
do
	local dummy = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	dummy.Name = "P2_Dummy"
	dummy.Parent = root
	dummy:PivotTo(CFrame.new(x, Y0 + 3.5, 0) * CFrame.Angles(0, math.pi, 0))
	for _, p in ipairs(dummy:GetDescendants()) do
		if p:IsA("BasePart") then p.Anchored = true end
	end
	local acc = RS.Assets.Accessories.DJHeadphones:Clone()
	local hum = dummy:FindFirstChildOfClass("Humanoid")
	local ok, err = pcall(function() hum:AddAccessory(acc) end)
	local head = dummy.Head
	local handle = acc:FindFirstChild("Handle")
	if handle then
		handle.Anchored = true
		-- Edit mode does not run the accessory weld: place the Handle where the engine's AccessoryRigidConstraint puts it at runtime
		handle.CFrame = head.CFrame * head.HatAttachment.CFrame * handle.HatAttachment.CFrame:Inverse()
	end
	out[#out + 1] = string.format("headphones: AddAccessory ok=%s %s; head at (%.2f, %.2f, %.2f); handle at %s", tostring(ok), ok and "" or tostring(err), head.Position.X, head.Position.Y, head.Position.Z, handle and tostring(handle.Position) or "none")
	out[#out + 1] = string.format("headphones cameras: front (%.2f, %.2f, %.2f) look head; side (%.2f, %.2f, %.2f) look head", head.Position.X, head.Position.Y, head.Position.Z + 5, head.Position.X + 5, head.Position.Y, head.Position.Z)
end
return table.concat(out, "\n")
