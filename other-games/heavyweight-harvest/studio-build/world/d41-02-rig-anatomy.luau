assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-02-rig-anatomy.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- Fairgoer1's anatomy (class census, direct children, Humanoid, HumanoidDescription, attributes, tags) and the body colours and torso CanCollide of all six Hub.People rigs.
local CS = game:GetService("CollectionService")
local people = workspace.Map.Hub.People
local out = {}
local function fmt(v) return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z) end
local rig = people.Fairgoer1
-- class census
local census = {}
for _, d in rig:GetDescendants() do census[d.ClassName] = (census[d.ClassName] or 0) + 1 end
local keys = {}
for k, v in census do table.insert(keys, k .. "=" .. v) end
table.sort(keys)
table.insert(out, "Fairgoer1 census: " .. table.concat(keys, " "))
table.insert(out, "direct children: ")
for _, c in rig:GetChildren() do
	local extra = ""
	if c:IsA("BasePart") then extra = string.format(" size %s cc=%s cq=%s ct=%s anch=%s massless=%s col=%s", fmt(c.Size), tostring(c.CanCollide), tostring(c.CanQuery), tostring(c.CanTouch), tostring(c.Anchored), tostring(c.Massless), c.Color:ToHex()) end
	table.insert(out, "  " .. c.Name .. " (" .. c.ClassName .. ")" .. extra)
end
local hum = rig:FindFirstChildOfClass("Humanoid")
table.insert(out, string.format("Humanoid: rig=%s hip=%.3f ws=%s esm=%s hdt=%s ddt=%s name=%q usedesc=%s autorotate=%s", hum.RigType.Name, hum.HipHeight, hum.WalkSpeed, tostring(hum.EvaluateStateMachine), hum.HealthDisplayType.Name, hum.DisplayDistanceType.Name, hum.DisplayName, tostring(hum.UseJumpPower), tostring(hum.AutoRotate)))
for _, c in hum:GetChildren() do table.insert(out, "  humanoid child: " .. c.Name .. " (" .. c.ClassName .. ")") end
local hd = hum:FindFirstChildOfClass("HumanoidDescription")
if hd then
	table.insert(out, string.format("HumanoidDescription: head %s torso %s la %s ra %s ll %s rl %s; scales H %.3f W %.3f D %.3f HeadS %.3f; face %s head %s torso %s", hd.HeadColor:ToHex(), hd.TorsoColor:ToHex(), hd.LeftArmColor:ToHex(), hd.RightArmColor:ToHex(), hd.LeftLegColor:ToHex(), hd.RightLegColor:ToHex(), hd.HeightScale, hd.WidthScale, hd.DepthScale, hd.HeadScale, tostring(hd.Face), tostring(hd.Head), tostring(hd.Torso)))
end
table.insert(out, "Attributes:")
for k, v in rig:GetAttributes() do table.insert(out, "  " .. k .. "=" .. tostring(v)) end
table.insert(out, "Tags: " .. table.concat(CS:GetTags(rig), ","))
table.insert(out, "PrimaryPart: " .. tostring(rig.PrimaryPart and rig.PrimaryPart.Name))
-- torso colours of the three growers
for _, n in { "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4", "Host", "Keeper" } do
	local r = people[n]
	table.insert(out, string.format("%s: UpperTorso %s LowerTorso %s Head %s LA %s RA %s LL %s RL %s | UT cc=%s LT cc=%s | pivot %s", n, r.UpperTorso.Color:ToHex(), r.LowerTorso.Color:ToHex(), r.Head.Color:ToHex(), r.LeftUpperArm.Color:ToHex(), r.RightUpperArm.Color:ToHex(), r.LeftUpperLeg.Color:ToHex(), r.RightUpperLeg.Color:ToHex(), tostring(r.UpperTorso.CanCollide), tostring(r.LowerTorso.CanCollide), fmt(r:GetPivot().Position)))
end
-- all BaseParts of Fairgoer1 with canquery/cantouch
local bp = {}
for _, d in rig:GetDescendants() do
	if d:IsA("BasePart") then table.insert(bp, string.format("%s[cc=%s cq=%s ct=%s an=%s ms=%s]", d.Name, tostring(d.CanCollide), tostring(d.CanQuery), tostring(d.CanTouch), tostring(d.Anchored), tostring(d.Massless))) end
end
table.insert(out, "parts: " .. table.concat(bp, "; "))
return table.concat(out, "\n")
