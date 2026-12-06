-- v2-97-raycast-render.luau  (world-builder, giant-pumpkin v2 drop 1)  READ ONLY apart from a temporary showcase pumpkin it clones and removes
-- Studio's screen_capture returned a white 3D viewport all run (display state: the UI overlay drew, the world did not). So this draws what a camera would see by casting one ray per pixel (FieldOfView 70, 844 x 390
-- proportions) and prints one letter per ray naming what the ray hit: a semantic picture, not a colour one (a multi-colour union has no readable colour through a raycast).
-- Legend: . sky  , grass  _ path, plaza or aisle  s soil  | fence  A gate arch / owner sign  $ price sign and stakes  L lantern  h hay  c corn  x scarecrow  O show pumpkin  n NPC  N NPC head
--         S stall  C crate  T stage and scale house  D scale display and tower  B records board  Y perimeter tree  ~ bunting  W cart  Q pony  P pumpkin proxy  R rosette  F fence post/rail of another patch  ? other
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local map = workspace.Map
local W, H = 120, 56
local FOV_T = math.tan(math.rad(35))
local ASPECT = 844 / 390
local rp = RaycastParams.new()
local function classify(inst)
	local n = inst.Name
	local model = inst:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then
		return n == "Head" and "N" or "n"
	end
	if inst:FindFirstAncestor("People") then
		return "n"
	end
	if n == "Grass" then return "," end
	if n == "PlazaFloor" or n == "Aisle" or n == "WestPath" or n == "EastPath" or n == "PlazaBorder" or n == "SpawnLocation" then return "_" end
	if n == "Soil" then return "s" end
	if n == "FenceRun" then return "|" end
	if n == "GateArch" or n == "OwnerSign" then return "A" end
	if n == "PriceSign" or n == "PriceSignStakes" then return "$" end
	if inst:FindFirstAncestor("SeedCart") then return (inst:FindFirstAncestor("Pony") and "Q" or "W") end
	if inst:FindFirstAncestor("FreeDecor") then
		if n:find("ShowPumpkin") then return "O" end
		if n == "Scarecrow" then return "x" end
		return "h"
	end
	if inst.Parent and inst.Parent.Name:find("LanternPost") then return "L" end
	if n:find("HayBale") then return "h" end
	if n:find("CornStalks") then return "c" end
	if n == "Scarecrow" then return "x" end
	if n:find("Bunting") then return "~" end
	if n == "StallBody" or n == "Counter" or n == "StallSign" then return "S" end
	if inst.Parent and inst.Parent.Name == "Crates" then return "C" end
	if n == "StageDeck" or n == "ScalePlatform" or n == "ScaleBase" or n == "ScaleDial" then return "T" end
	if n == "ScaleDisplay" or (inst.Parent and inst.Parent.Name == "ScaleTower") then return "D" end
	if n == "BoardFace" or n == "BoardFrame" then return "B" end
	if inst:FindFirstAncestor("Perimeter") then return "Y" end
	if inst:FindFirstAncestor("Patches") then return "F" end
	if inst:FindFirstAncestor("ShowcaseTemp") then return (n == "Rosette") and "R" or "P" end
	return "?"
end
local function render(cf)
	local rows = {}
	for j = 0, H - 1 do
		local ny = 1 - 2 * (j + 0.5) / H
		local row = {}
		for i = 0, W - 1 do
			local nx = 2 * (i + 0.5) / W - 1
			local dir = (cf.LookVector + cf.RightVector * (nx * FOV_T * ASPECT) + cf.UpVector * (ny * FOV_T)).Unit
			local r = workspace:Raycast(cf.Position, dir * 600, rp)
			row[#row + 1] = r and classify(r.Instance) or "."
		end
		rows[#rows + 1] = table.concat(row)
	end
	return table.concat(rows, "\n")
end

local out = {}
local VIEW = "spawn_patch1" -- spawn_patch1 | spawn_patch4 | weigh | stall | cart_start | cart_stop | host
local views = {
	spawn_patch1 = function() return map.Patches.Patch1.Gate.SpawnCameraMark.CFrame end,
	spawn_patch4 = function() return map.Patches.Patch4.Gate.SpawnCameraMark.CFrame end,
	stall = function() return CFrame.lookAt(Vector3.new(0, 7, -2), Vector3.new(0, 4, -16)) end,
	cart_start = function() return CFrame.lookAt(Vector3.new(-40, 8, 40), Vector3.new(-30.5, 3, 55)) end,
	cart_stop = function() return CFrame.lookAt(Vector3.new(-6, 12, 0), Vector3.new(-18, 3, -13)) end,
	host = function() return CFrame.lookAt(Vector3.new(0, 7, 2), Vector3.new(-6, 5, 16)) end,
}
if VIEW == "weigh" then
	local template = game.ServerStorage.Templates.Pumpkin
	local show = template:Clone()
	show.Name = "ShowcaseTemp"
	for _, d in ipairs(show:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanQuery = true
			if d.Name == "Rosette" then
				d.Transparency = 0
			end
		end
	end
	show.Parent = workspace
	show:ScaleTo(12 / 7)
	show:PivotTo(CFrame.new(0, 4, 19))
	local mid = (Vector3.new(0, 10, 19) + map.Hub.WeighStage.ScaleDisplay.Position) / 2
	out[#out + 1] = "VIEW weigh_D12 (from WeighCameraMark)\n" .. render(CFrame.lookAt(map.Hub.WeighStage.WeighCameraMark.Position, mid))
	show:Destroy()
else
	out[#out + 1] = "VIEW " .. VIEW .. "\n" .. render(views[VIEW]())
end
return table.concat(out, "\n")
