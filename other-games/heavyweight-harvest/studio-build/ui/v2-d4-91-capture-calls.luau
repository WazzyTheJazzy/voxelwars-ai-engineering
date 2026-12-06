-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15): every call of the capture rig (v2-d4-90, 90b, 90c installed
-- _G.D4Capture) in the order it ran, each block verbatim with its time and what it returned. They build only in CoreGui (not
-- saved, not replicated) and move only the Studio camera; each frame was then saved by world/d4-capture.ps1 into
-- reports/v2/107-design-captures/. Call 046 failed (FaceN.Selected was the GuiObject property; replay file 16 renamed the ring).
-- Calls 066 and 075 restate the moon offset in the Window's object space: a BillboardGui's StudsOffsetWorldSpace turned with
-- its rotated Adornee here (Window is turned 65.5 degrees; measured in v2-d4-92). The final cleanup call is appended last.

-- ==== call 033 at 2026-10-15T16:31:40.578Z (execute_luau, Edit; verbatim below) ====
-- returned: hud: built
return _G.D4Capture("hud")

-- ==== call 034 at 2026-10-15T16:32:55.991Z (execute_luau, Edit; verbatim below) ====
-- returned: hud: built
return _G.D4Capture("hud")

-- ==== call 035 at 2026-10-15T16:33:24.599Z (execute_luau, Edit; verbatim below) ====
-- returned: banner: built
return _G.D4Capture("banner")

-- ==== call 036 at 2026-10-15T16:33:37.974Z (execute_luau, Edit; verbatim below) ====
-- returned: season: built, page content 1154 px
return _G.D4Capture("season")

-- ==== call 037 at 2026-10-15T16:33:59.608Z (execute_luau, Edit; verbatim below) ====
-- returned: races: built, page content 1154 px
return _G.D4Capture("races")

-- ==== call 038 at 2026-10-15T16:34:28.800Z (execute_luau, Edit; verbatim below) ====
-- returned: 0, 997.986267
local p = game:GetService("CoreGui").ZZ_D4Capture.Device.Safe.Satchel.Satchel.Pages.SeasonPage; p.CanvasPosition = Vector2.new(0, p.CanvasPosition.Y + (p.WeekRace.AbsolutePosition.Y - p.AbsolutePosition.Y) - 8); task.wait(); return tostring(p.CanvasPosition)

-- ==== call 041 at 2026-10-15T16:37:19.987Z (execute_luau, Edit; verbatim below) ====
-- returned: hud: built
return _G.D4Capture("hud")

-- ==== call 042 at 2026-10-15T16:37:33.081Z (execute_luau, Edit; verbatim below) ====
-- returned: banner: built
return _G.D4Capture("banner")

-- ==== call 043 at 2026-10-15T16:37:43.428Z (execute_luau, Edit; verbatim below) ====
-- returned: season: built, page content 1154 px
return _G.D4Capture("season")

-- ==== call 044 at 2026-10-15T16:38:06.002Z (execute_luau, Edit; verbatim below) ====
-- returned: races: built, page content 1154 px
return _G.D4Capture("races")

-- ==== call 045 at 2026-10-15T16:38:18.421Z (execute_luau, Edit; verbatim below) ====
-- returned: 0, 523.574219
_G.D4Capture("season"); local p = game:GetService("CoreGui").ZZ_D4Capture.Device.Safe.Satchel.Satchel.Pages.SeasonPage; p.CanvasPosition = Vector2.new(0, p.CanvasPosition.Y + (p.Evenings.AbsolutePosition.Y - p.AbsolutePosition.Y) - 8); task.wait(); return tostring(p.CanvasPosition)

-- ==== call 046 at 2026-10-15T16:38:31.018Z (execute_luau, Edit; verbatim below) ====
-- returned: sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Tools.ExecuteLuauTool:86: sabuiltin_Assistant.rbxm.Assistant.Packages._I...
return _G.D4Capture("faces")

-- ==== call 050 at 2026-10-15T16:41:57.503Z (execute_luau, Edit; verbatim below) ====
-- returned: faces: built
return _G.D4Capture("faces")

-- ==== call 051 at 2026-10-15T16:42:16.771Z (execute_luau, Edit; verbatim below) ====
-- returned: stall: built
return _G.D4Capture("stall")

-- ==== call 052 at 2026-10-15T16:42:31.095Z (execute_luau, Edit; verbatim below) ====
-- returned: boards: built
return _G.D4Capture("boards")

-- ==== call 054 at 2026-10-15T16:43:24.689Z (execute_luau, Edit; verbatim below) ====
-- returned: beds: built
return _G.D4Capture("beds")

-- ==== call 055 at 2026-10-15T16:43:51.871Z (execute_luau, Edit; verbatim below) ====
-- returned: beds: camera on Bed2's sign from the walk
_G.D4Capture("beds"); workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(131, 6.5, -152), Vector3.new(136, 2.2, -142)); workspace.CurrentCamera.FieldOfView = 70; return "beds: camera on Bed2's sign from the walk"

-- ==== call 056 at 2026-10-15T16:44:33.526Z (execute_luau, Edit; verbatim below) ====
-- returned: arch: built
return _G.D4Capture("arch")

-- ==== call 057 at 2026-10-15T16:44:45.278Z (execute_luau, Edit; verbatim below) ====
-- returned: moon: built at (657, 119, 289)
return _G.D4Capture("moon")

-- ==== call 066 at 2026-10-15T16:53:58.908Z (execute_luau, Edit; verbatim below) ====
-- returned: moon: built at (657, 119, 289); offset given in the Window's object space 1.7527313232421875, 82.6156997680664, 328.9239196777344
local CoreGui = game:GetService("CoreGui")
for _, g in CoreGui:GetChildren() do if string.sub(g.Name, 1, 16) == "ZZ_D4CaptureMoon" or string.sub(g.Name, 1, 17) == "ZZ_D4CaptureProbe" then g:Destroy() end end
local msg = _G.D4Capture("moon")
local moon = CoreGui.ZZ_D4Capture.MoonBillboard
local a = moon.Adornee :: BasePart
moon.StudsOffsetWorldSpace = a.CFrame:VectorToObjectSpace(moon.StudsOffsetWorldSpace) -- the offset rides the adornee's rotation (Window is turned 65.5 degrees)
return msg .. "; offset given in the Window's object space " .. tostring(moon.StudsOffsetWorldSpace)

-- ==== call 073 at 2026-10-15T17:01:10.411Z (execute_luau, Edit; verbatim below) ====
-- returned: beds: built; camera: a player on the walk centre facing the south signs (Classic camera 12.5 studs behind, 15 degrees down)
local msg = _G.D4Capture("beds"); workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(123, 8.74, -159.6), Vector3.new(123, 3.2, -142)); workspace.CurrentCamera.FieldOfView = 70; return msg .. "; camera: a player on the walk centre facing the south signs (Classic camera 12.5 studs behind, 15 degrees down)"

-- ==== call 074 at 2026-10-15T17:01:55.477Z (execute_luau, Edit; verbatim below) ====
-- returned: faces: built
return _G.D4Capture("faces")

-- ==== call 075 at 2026-10-15T17:02:16.752Z (execute_luau, Edit; verbatim below) ====
-- returned: moon: built at (657, 119, 289); offset in the Window's object space 1.7527313232421875, 82.6156997680664, 328.9239196777344; Brightness 2
local msg = _G.D4Capture("moon"); local moon = game:GetService("CoreGui").ZZ_D4Capture.MoonBillboard; local a = moon.Adornee :: BasePart; moon.StudsOffsetWorldSpace = a.CFrame:VectorToObjectSpace(moon.StudsOffsetWorldSpace); return msg .. "; offset in the Window's object space " .. tostring(moon.StudsOffsetWorldSpace) .. "; Brightness " .. moon.Brightness

-- ==== call 082 at 2026-10-15T17:05:26.250Z (execute_luau, Edit; verbatim below) ====
-- returned: faces: built
return _G.D4Capture("faces")

-- ==== call 084 at 2026-10-15T17:08:26.851Z (execute_luau, Edit; verbatim below) ====
-- returned: cleaned up: camera restored, rig removed
return _G.D4Capture("cleanup")

-- ==== call 085 at 2026-10-15T17:08:35.302Z (execute_luau, Edit; verbatim below) ====
-- returned: CoreGui ZZ_ left: none | _G.D4Capture nil | camera 89, 15, -147 FOV 70
local left = {}
for _, c in game:GetService("CoreGui"):GetChildren() do
	if string.sub(c.Name, 1, 3) == "ZZ_" then left[#left + 1] = c.Name end
end
local cam = workspace.CurrentCamera
return string.format("CoreGui ZZ_ left: %s | _G.D4Capture %s | camera %s FOV %.0f", if #left == 0 then "none" else table.concat(left, ", "), tostring(_G.D4Capture), tostring(cam.CFrame.Position), cam.FieldOfView)
