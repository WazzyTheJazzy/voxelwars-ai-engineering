assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-68-capture-scenes.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 109, item 5; Edit; needs _G.D4Install; every object it makes is temporary)
-- The three Edit frames of the follow-up, one MODE per frame, each from the camera of report 104's capture (the open-3 and halloween-4 cameras were recovered from that run's transcript):
--   MODE "open3"    open-3, along the BedWalk from the FieldPath: camera (91, 6, -147) looking at (150, 7, -147), FOV 70; the walk garland head-on at player height. Pre-opening dressing: nothing that
--                   differs between pre-opening and open (the gate, the Halloween set) is in this frame, so the dressing is left alone
--   MODE "hal4"     halloween-4, the BedWalk from the player-camera height: camera (89, 15, -147) looking at (118, 3.5, -143), FOV 70, in the Halloween dressing (JackPiles, lantern faces on the demo
--                   pumpkins). The dressing is switched here and put back by "clear" in the next call
--   MODE "arch"     the arch from the north walk: camera (90, 6.4, -47) looking at (90, 7.2, -80), FOV 70, pre-opening dressing (the closed Gate)
--   MODE "archOpen" the same camera with the gate open (the open dressing; put back by "clear")
--   MODE "clear"    destroy the demo pumpkins and dress "preopen"
-- Demo pumpkins as d4-50: Templates.Pumpkin clones in the Prize palette #f5a43a / #e08b25 standing on the beds' soil, diameters 3.5 / 8.1 / 14.8 / 20 / 12 / 5 (the architecture's planting, Bronze,
-- Gold and maximum sizes), facing the walk; in the Halloween dressing each Face is replaced by one of the six Templates.LanternFaces. They live in Map.FestivalField.D4CaptureDemo until "clear".
local MODE = "open3"
local V = Vector3.new
local FRAMES = {
	open3 = { dress = "preopen", eye = V(91, 6, -147), at = V(150, 7, -147), fov = 70, faces = false },
	hal4 = { dress = "halloween", eye = V(89, 15, -147), at = V(118, 3.5, -143), fov = 70, faces = true },
	arch = { dress = "preopen", eye = V(90, 6.4, -47), at = V(90, 7.2, -80), fov = 70, faces = false },
	archOpen = { dress = "open", eye = V(90, 6.4, -47), at = V(90, 7.2, -80), fov = 70, faces = false },
}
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
local frame = assert(FRAMES[MODE], "MODE must be open3, hal4, arch, archOpen or clear")
table.insert(out, D.dress(frame.dress):split("\n")[1])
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
	if frame.faces then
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
cam.FieldOfView = frame.fov
cam.CFrame = CFrame.lookAt(frame.eye, frame.at)
table.insert(out, string.format("scene %s (dressing %s): 6 demo pumpkins; camera at (%.1f, %.1f, %.1f) looking at (%.1f, %.1f, %.1f), FOV %d", MODE, frame.dress, frame.eye.X, frame.eye.Y, frame.eye.Z, frame.at.X, frame.at.Y, frame.at.Z, frame.fov))
return table.concat(out, "\n")
