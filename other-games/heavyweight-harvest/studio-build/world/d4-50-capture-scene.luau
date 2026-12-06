assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-50-capture-scene.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit; needs _G.D4Install)
-- Sets one capture scene for the Edit-mode frames of the field: the dressing (open or halloween), TEMPORARY demo Prize Pumpkins in Map.FestivalField.D4CaptureDemo and the Studio camera.
--   MODE "scene"  dress STATE, build the demo pumpkins (Templates.Pumpkin clones in the Prize palette #f5a43a / #e08b25 standing on the beds' soil, facing the walk; the diameters
--                 3.5 / 8.1 / 14.8 / 20 / 12 / 5 are what the architecture gives for planting, Bronze, Gold and the maximum; in the Halloween dressing each Face is replaced by one of the six
--                 Templates.LanternFaces, which also proves they fit), then put the camera at EYE looking at AT (FieldOfView FOV)
--   MODE "clear"  destroy the demo pumpkins and dress "preopen"
-- The demo is removed by "clear"; the report says so and the final state check proves it.
local MODE = "scene"
local STATE = "open" -- "open" | "halloween"
local EYE, AT, FOV = Vector3.new(60, 40, -20), Vector3.new(143, 2, -122), 70
local D = _G.D4Install
assert(D, "run d4-90-install first")
local SS = game:GetService("ServerStorage")
local ff = workspace.Map.FestivalField
local out = {}
local old = ff:FindFirstChild("D4CaptureDemo")
if old then
	old:Destroy()
end
if MODE == "clear" then
	table.insert(out, D.dress("preopen"):split("\n")[1])
	table.insert(out, "demo pumpkins: " .. tostring(ff:FindFirstChild("D4CaptureDemo") ~= nil and "STILL THERE" or "gone"))
	return table.concat(out, "\n")
end
table.insert(out, D.dress(STATE))
local demo = Instance.new("Folder")
demo.Name = "D4CaptureDemo"
demo.Parent = ff
local CENTRES = { { 116, -129 }, { 146, -129 }, { 176, -129 }, { 116, -165 }, { 146, -165 }, { 176, -165 } }
local DIAM = { 8.1, 14.8, 20, 3.5, 12, 5 }
local FACES = { "smile", "wink", "stars", "kitty", "wow", "sleepy" }
local BODY, RIBS = Color3.fromRGB(0xf5, 0xa4, 0x3a), Color3.fromRGB(0xe0, 0x8b, 0x25)
for k, c in CENTRES do
	local g = SS.Templates.Pumpkin:Clone()
	g.Name = "DemoPrize_" .. k
	for _, d in g:GetDescendants() do
		if d:IsA("BillboardGui") then
			d:Destroy()
		end
	end
	g.Body.Color = BODY
	g.Ribs.Color = RIBS
	g.Face.Color = BODY
	g.Rosette.Transparency = 1
	if STATE == "halloween" then
		local f = SS.Templates.LanternFaces["Face_" .. FACES[k]]:Clone()
		f.CFrame = g.Face.CFrame
		g.Face:Destroy()
		f.Name = "Face"
		f.Parent = g
	end
	g:ScaleTo(DIAM[k] / 7)
	g:PivotTo(CFrame.new(c[1], 1, c[2]) * CFrame.Angles(0, if k <= 3 then 0 else math.pi, 0))
	for _, p in g:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
		end
	end
	g.Parent = demo
end
local cam = workspace.CurrentCamera
cam.FieldOfView = FOV
cam.CFrame = CFrame.lookAt(EYE, AT)
table.insert(out, string.format("scene %s: 6 demo pumpkins; camera at (%.1f, %.1f, %.1f) looking at (%.1f, %.1f, %.1f), FOV %d", STATE, EYE.X, EYE.Y, EYE.Z, AT.X, AT.Y, AT.Z, FOV))
return table.concat(out, "\n")
