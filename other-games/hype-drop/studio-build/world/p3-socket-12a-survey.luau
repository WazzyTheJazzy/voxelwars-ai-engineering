assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 12a: READ-ONLY survey before the clip fix: Workspace children, every RBX_ANIMSAVES entry (Value and
-- clips with keyframe counts, Loop, Priority) and the model scale of the character templates.
-- Result (2026-10-23): Workspace held Terrain, SpawnLocation, Baseplate, Camera, DJ_R15Rig; entry "Scene" -> Assets.Crowd.FanRig_A held
-- Armature|clip0|baselayer (1 kf) + Crowd_Groove 149 + Crowd_Cheer 46 + Crowd_Dance 169 + Crowd_FistPump 37 + Crowd_Jump 89; two more
-- empty "Scene" entries pointing at nothing; DJ_R15Rig (4 clips); Volt -> Assets.Rigs.Volt held Rival_Wave 129 + Rival_Bow 185.
-- FanRig_A..D scale 0.034615, Volt 0.035294 (Root LookVector (0, 0, 1)).
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local out = {}
local function add(s) out[#out + 1] = s end
local kids = {}
for _, c in ipairs(workspace:GetChildren()) do kids[#kids + 1] = c.Name .. "(" .. c.ClassName .. ")" end
add("Workspace: " .. table.concat(kids, ", "))
local saves = SS:FindFirstChild("RBX_ANIMSAVES")
add("RBX_ANIMSAVES class " .. (saves and saves.ClassName or "MISSING"))
for _, c in ipairs(saves:GetChildren()) do
	local v = c:IsA("ObjectValue") and (c.Value and c.Value:GetFullName() or "nil") or "-"
	local inner = {}
	for _, k in ipairs(c:GetChildren()) do
		inner[#inner + 1] = k.Name .. "[" .. k.ClassName .. (k:IsA("KeyframeSequence") and (" kf=" .. #k:GetKeyframes() .. " loop=" .. tostring(k.Loop) .. " pri=" .. k.Priority.Name) or "") .. "]"
	end
	add(string.format("  %s (%s) -> %s : %s", c.Name, c.ClassName, v, table.concat(inner, "; ")))
end
for _, n in ipairs({ "FanRig_A", "FanRig_B", "FanRig_C", "FanRig_D" }) do
	local m = RS.Assets.Crowd[n]
	add(string.format("%s scale %.6f pivot %s", n, m:GetScale(), tostring(m:GetPivot().Position)))
end
local volt = RS.Assets.Rigs.Volt
add(string.format("Volt scale %.6f pivot %s rootLook %s", volt:GetScale(), tostring(volt:GetPivot().Position), tostring(volt.Root.CFrame.LookVector)))
return table.concat(out, "\n")
