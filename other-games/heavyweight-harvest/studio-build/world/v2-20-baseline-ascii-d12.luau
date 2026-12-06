-- v2-20-baseline-ascii-d12.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b)  READ ONLY apart from a temporary 12-stud pumpkin clone it makes and destroys
-- Baseline before the podium: one ray per character from the D-12 weigh-in pose (WeighCameraMark pulled back 6 studs along its look, looking at the middle of the 12-stud pumpkin and the display, as
-- WeighIn.beginFull does), FieldOfView 70, 844 x 390 proportions, 140 x 65 characters. Legend: . sky  , grass  _ plaza/path  T deck, platform, scale house  D display and tower  B records board
--   ~ bunting  L lantern post  h hay  c corn  S stall  n NPC body  N NPC head  H Host head  Y perimeter  P pumpkin  F patch fence  w podium wood  o/t/k podium bands  m cream  ? other
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local map = workspace.Map
local W, H = 140, 65
local FOV_T = math.tan(math.rad(35))
local ASPECT = 844 / 390
local rp = RaycastParams.new()
local function classify(inst)
	local n = inst.Name
	local model = inst:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then
		if model.Name == "Host" and n == "Head" then return "H" end
		return n == "Head" and "N" or "n"
	end
	if n == "Grass" then return "," end
	if n == "PlazaFloor" or n == "Aisle" or n == "WestPath" or n == "EastPath" or n == "PlazaBorder" or n == "SpawnLocation" then return "_" end
	if n == "StageDeck" or n == "ScalePlatform" or n == "ScaleBase" or n == "ScaleDial" then return "T" end
	if n == "ScaleDisplay" or (inst.Parent and inst.Parent.Name == "ScaleTower") then return "D" end
	if n == "BoardFace" or n == "BoardFrame" then return "B" end
	if n:find("Bunting") then return "~" end
	if inst.Parent and inst.Parent.Name:find("LanternPost") then return "L" end
	if n:find("HayBale") then return "h" end
	if n:find("CornStalks") then return "c" end
	if n == "StallBody" or n == "Counter" or n == "StallSign" then return "S" end
	if inst:FindFirstAncestor("Perimeter") then return "Y" end
	if inst:FindFirstAncestor("Patches") then return "F" end
	if inst:FindFirstAncestor("V2Capture_Pumpkin_Temp") then return "P" end
	if inst:FindFirstAncestor("Podium") then
		if n:find("Step") then return "w" end
		return "m"
	end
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
			local r = workspace:Raycast(cf.Position, dir * 800, rp)
			row[#row + 1] = r and classify(r.Instance) or "."
		end
		rows[#rows + 1] = table.concat(row)
	end
	return table.concat(rows, "\n")
end
local clone = workspace:FindFirstChild("V2Capture_Pumpkin_Temp")
if clone then clone:Destroy() end
local prev = game.ReplicatedStorage.Assets.PumpkinPreview
clone = prev:Clone()
clone.Name = "V2Capture_Pumpkin_Temp"
clone.Parent = workspace
clone:ScaleTo(12 / 7)
clone:PivotTo(CFrame.new(0, 4, 19))
for _, d in ipairs(clone:GetDescendants()) do
	if d:IsA("BasePart") then d.CanQuery = true end
end
local mark = map.Hub.WeighStage.WeighCameraMark
local D = 12
local pull = 0 + D * 0.5
local eye = mark.Position - mark.CFrame.LookVector * pull
local centre = Vector3.new(0, 4, 19) + Vector3.new(0, 5 / 2 * (D / 7), 0)
local focus = (centre + map.Hub.WeighStage.ScaleDisplay.Position) / 2
local cam = CFrame.lookAt(eye, focus)
local out = {}
out[#out + 1] = string.format("eye %.3f %.3f %.3f focus %.3f %.3f %.3f", eye.X, eye.Y, eye.Z, focus.X, focus.Y, focus.Z)
out[#out + 1] = render(cam)
clone:Destroy()
return table.concat(out, "\n")
