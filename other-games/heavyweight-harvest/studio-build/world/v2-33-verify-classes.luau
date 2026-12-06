-- v2-33-verify-classes.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b)  READ ONLY
-- Class of every new part (each voxel piece must be ONE UnionOperation: a fallback would be a Model of Parts), the unions' fidelity settings, and the growers' distances to the podium marks.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local map = workspace.Map
local hub = map.Hub
local out = {}
local function add(s) out[#out + 1] = s end
local byClass = {}
local function tally(inst, label)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then
			local k = label .. " " .. d.ClassName
			byClass[k] = (byClass[k] or 0) + 1
			if d:IsA("UnionOperation") then
				add(string.format("  %s.%s UnionOperation CollisionFidelity %s RenderFidelity %s UsePartColor %s size (%.2f, %.2f, %.2f)", label, d.Name, d.CollisionFidelity.Name, d.RenderFidelity.Name, tostring(d.UsePartColor), d.Size.X, d.Size.Y, d.Size.Z))
			end
		end
	end
end
tally(hub.Podium, "Podium")
tally(hub.GrowerTrolleys, "GrowerTrolleys")
for i = 1, 6 do tally(map.Patches["Patch" .. i].Gate.RibbonRail, "Patch" .. i .. ".RibbonRail") end
local keys = {}
for k in pairs(byClass) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do add(string.format("%-40s %d", k, byClass[k])) end
local models = 0
for _, d in ipairs(hub.Podium:GetDescendants()) do if d:IsA("Model") then models += 1 end end
for _, d in ipairs(hub.GrowerTrolleys:GetDescendants()) do if d:IsA("Model") then models += 1 end end
add("nested Models inside Podium / GrowerTrolleys (a fallback would show one): " .. models)
local pm, vm = hub.Podium.PodiumMark.Position, hub.Podium.ViewMark.Position
for _, rig in ipairs(hub.People:GetChildren()) do
	local g = rig:GetAttribute("GrowerIndex")
	if g then
		local r = rig.HumanoidRootPart.Position
		add(string.format("Fairgoer%s (%s) root (%.1f, %.1f): to PodiumMark %.1f studs, to ViewMark %.1f studs, to Step1 centre %.1f studs", tostring(g), rig.Name, r.X, r.Z, (Vector2.new(r.X, r.Z) - Vector2.new(pm.X, pm.Z)).Magnitude, (Vector2.new(r.X, r.Z) - Vector2.new(vm.X, vm.Z)).Magnitude, (Vector2.new(r.X, r.Z) - Vector2.new(19, 20.5)).Magnitude))
	end
end
for _, rig in ipairs(hub.People:GetChildren()) do
	if rig:GetAttribute("GrowerIndex") == nil then
		local r = rig.HumanoidRootPart.Position
		add(string.format("%s root (%.1f, %.1f) (not a grower): to PodiumMark %.1f studs", rig.Name, r.X, r.Z, (Vector2.new(r.X, r.Z) - Vector2.new(pm.X, pm.Z)).Magnitude))
	end
end
add("ReplicatedStorage.Assets.PumpkinPreview still present: " .. tostring(game.ReplicatedStorage.Assets:FindFirstChild("PumpkinPreview") ~= nil))
return table.concat(out, "\n")
