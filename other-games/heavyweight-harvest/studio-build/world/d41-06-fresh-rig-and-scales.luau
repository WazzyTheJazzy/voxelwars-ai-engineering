assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-06-fresh-rig-and-scales.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau)
-- What Players:CreateHumanoidModelFromDescription gives today (a fresh R15 rig from a HumanoidDescription with body colours only) and whether a description's 0.8 scales are honoured.
-- Both rigs go into Workspace.WB141Scratch (this run's own temporary folder; d41-04 destroys it).
local out = {}
local Players = game:GetService("Players")
local scratch = Instance.new("Folder")
scratch.Name = "WB141Scratch"
scratch.Parent = workspace
local function hex(h) return Color3.fromRGB(tonumber(h:sub(2,3),16), tonumber(h:sub(4,5),16), tonumber(h:sub(6,7),16)) end
local desc = Instance.new("HumanoidDescription")
desc.HeadColor = hex("#f0c9a8")
desc.TorsoColor = hex("#e3699b")
desc.LeftArmColor = hex("#e3699b")
desc.RightArmColor = hex("#e3699b")
desc.LeftLegColor = hex("#4f3a28")
desc.RightLegColor = hex("#4f3a28")
local ok, rig = pcall(function() return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15) end)
table.insert(out, "create ok " .. tostring(ok))
rig.Name = "ScratchAdult"
rig.Parent = scratch
local census = {}
for _, d in rig:GetDescendants() do census[d.ClassName] = (census[d.ClassName] or 0) + 1 end
local keys = {}
for k, v in census do table.insert(keys, k .. "=" .. v) end
table.sort(keys)
table.insert(out, "fresh adult census: " .. table.concat(keys, " "))
local hum = rig:FindFirstChildOfClass("Humanoid")
table.insert(out, string.format("hip %.3f; AutomaticScaling %s; scripts: %d", hum.HipHeight, tostring(hum.AutomaticScalingEnabled), #(function() local t = {} for _, d in rig:GetDescendants() do if d:IsA("LuaSourceContainer") then table.insert(t, d) end end return t end)()))
-- the child via a description with 0.8 scales
local d2 = desc:Clone()
d2.HeightScale = 0.8
d2.WidthScale = 0.8
d2.DepthScale = 0.8
d2.HeadScale = 0.8
table.insert(out, string.format("desc scale after set: H %.3f W %.3f D %.3f HeadS %.3f", d2.HeightScale, d2.WidthScale, d2.DepthScale, d2.HeadScale))
local ok2, kid = pcall(function() return Players:CreateHumanoidModelFromDescription(d2, Enum.HumanoidRigType.R15) end)
table.insert(out, "child create ok " .. tostring(ok2))
kid.Name = "ScratchChild"
kid.Parent = scratch
local kh = kid:FindFirstChildOfClass("Humanoid")
table.insert(out, string.format("child hip %.3f; scales: H %s W %s D %s HeadS %s", kh.HipHeight, tostring(kh:FindFirstChild("BodyHeightScale") and kh.BodyHeightScale.Value), tostring(kh:FindFirstChild("BodyWidthScale") and kh.BodyWidthScale.Value), tostring(kh:FindFirstChild("BodyDepthScale") and kh.BodyDepthScale.Value), tostring(kh:FindFirstChild("HeadScale") and kh.HeadScale.Value)))
table.insert(out, string.format("adult head size %s; child head size %s", tostring(rig.Head.Size), tostring(kid.Head.Size)))
table.insert(out, string.format("adult UpperTorso size %s; child %s", tostring(rig.UpperTorso.Size), tostring(kid.UpperTorso.Size)))
-- bounding boxes
local acf, asz = rig:GetBoundingBox()
local kcf, ksz = kid:GetBoundingBox()
table.insert(out, string.format("adult bbox size %.3f %.3f %.3f; child %.3f %.3f %.3f", asz.X, asz.Y, asz.Z, ksz.X, ksz.Y, ksz.Z))
return table.concat(out, "\n")
