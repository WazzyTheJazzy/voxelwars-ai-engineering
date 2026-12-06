-- HYPE DROP Phase 2 socketing, 7b: how the emitters were proven to render and which way they emit (run after chunk 7 while Workspace.P2_Preview exists).
-- Findings, all measured with screen_capture in the Edit viewport (Studio window visible):
--   1. Edit-mode particles simulate ONLY while the emitter is in the camera's view. screen_capture sets the camera for one frame, so a plume never
--      builds up. Fix: set workspace.CurrentCamera.CFrame to the capture view, task.wait(10) inside execute_luau, THEN capture with the same view.
--   2. ParticleEmitter.Texture = "" renders NOTHING (confetti with an empty Texture was invisible; with
--      rbxasset://textures/particles/SquareParticle.png it shows magenta/cyan/violet/gold/white squares). sparkles_main.dds and smoke_main.dds render.
--   3. Direction: Attachments built with facing(pos, dir) plus EmissionDirection = Front emit along dir. Upward columns came out of all four sparks
--      bases and the three Fx_Shell attachments; the haze Nozzle plume flew toward +Z (checked from a side camera).
--   4. SurfaceGuis (PanelGui, JumboGui) do NOT render in the Edit-mode capture: a control board with a default SurfaceGui, a bright Frame and a
--      TextLabel showed nothing either. Their content is verified structurally only.
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local root = workspace.P2_Preview
local function slowPlume(modelName, view)
	for _, d in ipairs(root[modelName]:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			-- keep Texture / Color / Size exactly as authored; slow the motion so the plume stays inside the view
			d.Speed = NumberRange.new(3, 4)
			d.Acceleration = Vector3.zero
			d.Drag = 0
			d.SpreadAngle = Vector2.new(0, 0)
			d.Lifetime = NumberRange.new(5, 5)
			d.Rate = 6
			d.Enabled = true
		end
	end
	workspace.CurrentCamera.CFrame = view
	task.wait(11)
end
-- example: confetti, view from the front and above, then screen_capture with camera_position (80, 622, 36) look_at (80, 620, 0)
slowPlume("P2_confetti", CFrame.lookAt(Vector3.new(80, 622, 36), Vector3.new(80, 620, 0)))
return "plume ran for 11 s with the camera held on it"
