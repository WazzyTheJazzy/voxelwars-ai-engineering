assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-51-capture-extras.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit; needs _G.D4Install; every object it makes is temporary)
-- The two extra Edit capture scenes of 2026-10-15, and the clean-up that follows them. Each MODE leaves its objects in Map.FestivalField until "clean" removes them (checked).
--   MODE "faces"    D4FaceChart: the six Templates.LanternFaces on six 8-stud Prize-palette pumpkins in a row on the open grass (x 123 + 9.5 i, z -88, fronts toward -Z), camera at (146.75, 6, -117)
--                   looking at (146.75, 4.6, -88), FOV 60 (frame halloween-8). The first chart showed that the first drafts of the kitty and sleepy faces read as angry brows: d4-31 now
--                   holds the second drafts.
--   MODE "giants"   D4TestGiants: six 20-stud giants (the d4-41 recipe) in the beds, camera at WeighCameraMark, FOV 70 (the weigh-in frame)
--   MODE "clean"    destroy D4TestGiants, D4CaptureDemo and D4FaceChart, clear the selection, report the Workspace children (Camera, Map, Terrain)
local MODE = "faces"
local SS = game:GetService("ServerStorage")
local ff = workspace.Map.FestivalField
local out = {}
local BODY, RIBS = Color3.fromRGB(0xf5, 0xa4, 0x3a), Color3.fromRGB(0xe0, 0x8b, 0x25)
local function prep(g: Model)
	for _, d in g:GetDescendants() do
		if d:IsA("BillboardGui") then
			d:Destroy()
		end
	end
	g.Body.Color = BODY
	g.Ribs.Color = RIBS
	g.Rosette.Transparency = 1
end
local function lock(g: Model)
	for _, p in g:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
		end
	end
end
if MODE == "clean" then
	for _, n in { "D4TestGiants", "D4CaptureDemo", "D4FaceChart" } do
		local f = ff:FindFirstChild(n)
		if f then
			f:Destroy()
		end
		table.insert(out, n .. ": " .. (if ff:FindFirstChild(n) then "STILL THERE" else "gone"))
	end
	game:GetService("Selection"):Set({})
	local kids = {}
	for _, c in workspace:GetChildren() do
		table.insert(kids, c.Name)
	end
	table.sort(kids)
	table.insert(out, "Workspace children: " .. table.concat(kids, ", "))
	return table.concat(out, "\n")
end
if MODE == "faces" then
	local old = ff:FindFirstChild("D4FaceChart")
	if old then
		old:Destroy()
	end
	local chart = Instance.new("Folder")
	chart.Name = "D4FaceChart"
	chart.Parent = ff
	for i, id in { "smile", "wink", "stars", "kitty", "wow", "sleepy" } do
		local g = SS.Templates.Pumpkin:Clone()
		g.Name = "Chart_" .. id
		prep(g)
		local f = SS.Templates.LanternFaces["Face_" .. id]:Clone()
		f.CFrame = g.Face.CFrame
		g.Face:Destroy()
		f.Name = "Face"
		f.Parent = g
		g:ScaleTo(8 / 7)
		g:PivotTo(CFrame.new(123 + 9.5 * (i - 1), 1, -88))
		lock(g)
		g.Parent = chart
	end
	local cam = workspace.CurrentCamera
	cam.FieldOfView = 60
	cam.CFrame = CFrame.lookAt(Vector3.new(146.75, 6, -117), Vector3.new(146.75, 4.6, -88))
	return "face chart built; camera set"
end
if MODE == "giants" then
	local old = ff:FindFirstChild("D4TestGiants")
	if old then
		old:Destroy()
	end
	local giants = Instance.new("Folder")
	giants.Name = "D4TestGiants"
	giants.Parent = ff
	local CENTRES = { { 116, -129 }, { 146, -129 }, { 176, -129 }, { 116, -165 }, { 146, -165 }, { 176, -165 } }
	for k, p in CENTRES do
		local g = SS.Templates.Pumpkin:Clone()
		g.Name = "TestGiant_" .. k
		prep(g)
		g.Face.Color = BODY
		g:ScaleTo(20 / 7)
		g:PivotTo(CFrame.new(p[1], 1, p[2]) * CFrame.Angles(0, if k <= 3 then 0 else math.pi, 0))
		lock(g)
		g.Parent = giants
	end
	local mark = workspace.Map.Hub.WeighStage.WeighCameraMark
	local cam = workspace.CurrentCamera
	cam.FieldOfView = 70
	cam.CFrame = mark.CFrame
	return "camera at WeighCameraMark; 6 test giants placed"
end
error("MODE must be faces, giants or clean")
