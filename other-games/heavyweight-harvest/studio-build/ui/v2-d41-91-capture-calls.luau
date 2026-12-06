-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16): every short execute_luau call
-- (Edit) of this run that is not a file of its own, in the order it ran, each block verbatim with its time (UTC) and what it
-- returned. The numbers are the run's execute_luau call numbers (55 calls; every other call is a ui/v2-d41-* file and equals
-- it byte for byte). None of these writes to the place: they build and move only CoreGui previews (not saved, not
-- replicated) and the Studio camera, through the capture rig that v2-d41-90, 90b, 90c and 90d installed as _G.D41Capture.
-- Each frame was then saved by world/d4-62-capture-jpg.ps1 -Title "Giant Pumpkin Weigh-Off" -Crop "10,174,2566,1327" into
-- reports/v2/142-design-captures/ (the frame line names the file; 12a came from v2-d41-92). Call 014 failed (row.Name);
-- call 054, the last, is the rig's cleanup. Run each block on its own, never this file as a whole.

-- ==== call 014 at 2026-10-16T15:15:35.025Z (execute_luau, Edit; verbatim below) ====
-- returned: (error) attempt to index string with 'Text'
-- frame: none
-- note: failed: rig 90 read row.Name, which is the Instance's Name property (a string), so row.Name.Text errored; chunk 06 renamed the rows' Name to NameLabel and rig 90b reads NameLabel; call 017 is this call again
return _G.D41Capture("phone844")

-- ==== call 017 at 2026-10-16T15:17:26.482Z (execute_luau, Edit; verbatim below) ====
-- returned: phone844: built 844x390 at 2x, Wide
-- frame: reports/v2/142-design-captures/01a-phone-844x390-programme-halloween-first-pass.jpg
return _G.D41Capture("phone844")

-- ==== call 018 at 2026-10-16T15:19:12.810Z (execute_luau, Edit; verbatim below) ====
-- returned: phone667: built 667x375 at 2x, Wide
-- frame: reports/v2/142-design-captures/02a-phone-667x375-programme-release-day-first-pass.jpg
return _G.D41Capture("phone667")

-- ==== call 019 at 2026-10-16T15:19:51.215Z (execute_luau, Edit; verbatim below) ====
-- returned: desktop: built 1920x1080 at 1x, Wide
-- frame: reports/v2/142-design-captures/03a-desktop-1920x1080-programme-golden-hour-first-pass.jpg
return _G.D41Capture("desktop")

-- ==== call 020 at 2026-10-16T15:21:52.889Z (execute_luau, Edit; verbatim below) ====
-- returned: tablet: built 768x1024 at 1.05x, Tall
-- frame: reports/v2/142-design-captures/04a-tablet-768x1024-programme-tall-first-pass.jpg
return _G.D41Capture("tablet")

-- ==== call 021 at 2026-10-16T15:22:42.062Z (execute_luau, Edit; verbatim below) ====
-- returned: splash844: built 844x390 at 2x, Wide
-- frame: reports/v2/142-design-captures/05a-phone-844x390-splash-first-pass.jpg
return _G.D41Capture("splash844")

-- ==== call 022 at 2026-10-16T15:23:03.046Z (execute_luau, Edit; verbatim below) ====
-- returned: plain844: built 844x390 at 2x, Wide
-- frame: reports/v2/142-design-captures/06a-phone-844x390-plain-first-pass.jpg
return _G.D41Capture("plain844")

-- ==== call 025 at 2026-10-16T15:25:56.941Z (execute_luau, Edit; verbatim below) ====
-- returned: desktop: built 1920x1080 at 1x, Wide, Fit 1.80
-- frame: reports/v2/142-design-captures/03b-desktop-1920x1080-programme-golden-hour-fit.jpg
return _G.D41Capture("desktop")

-- ==== call 026 at 2026-10-16T15:26:24.677Z (execute_luau, Edit; verbatim below) ====
-- returned: tablet: built 768x1024 at 1.05x, Tall, Fit 1.51
-- frame: reports/v2/142-design-captures/04b-tablet-768x1024-programme-tall-fit.jpg
return _G.D41Capture("tablet")

-- ==== call 027 at 2026-10-16T15:26:42.854Z (execute_luau, Edit; verbatim below) ====
-- returned: phone800: built 800x360 at 2x, Wide, Fit 1.00
-- frame: reports/v2/142-design-captures/07a-phone-800x360-programme-halloween.jpg
return _G.D41Capture("phone800")

-- ==== call 028 at 2026-10-16T15:27:11.967Z (execute_luau, Edit; verbatim below) ====
-- returned: portraitphone: built 390x844 at 1.3x, Tall, Fit 1.00
-- frame: reports/v2/142-design-captures/08a-phone-portrait-390x844-programme-tall.jpg
return _G.D41Capture("portraitphone")

-- ==== call 036 at 2026-10-16T15:35:58.748Z (execute_luau, Edit; verbatim below) ====
-- returned: badge: built on Fairgoer1..3, a FolkSay line on Fairgoer2
-- frame: reports/v2/142-design-captures/09a-world-growers-row-badges-and-say-card.jpg
return _G.D41Capture("badge")

-- ==== call 039 at 2026-10-16T15:38:01.359Z (execute_luau, Edit; verbatim below) ====
-- returned: badge: built on Fairgoer1..3, a FolkSay line on Fairgoer2
-- frame: reports/v2/142-design-captures/09b-world-growers-row-badges-and-say-card-fixed.jpg
return _G.D41Capture("badge")

-- ==== call 040 at 2026-10-16T15:38:20.205Z (execute_luau, Edit; verbatim below) ====
-- returned: sign: built on Bed4 and Bed5
-- frame: reports/v2/142-design-captures/10a-world-grower-signs-bed4-bed5.jpg
return _G.D41Capture("sign")

-- ==== call 041 at 2026-10-16T15:38:45.934Z (execute_luau, Edit; verbatim below) ====
-- returned: camera: sign close-up from the BedWalk
-- frame: reports/v2/142-design-captures/10b-world-grower-sign-bed4-from-the-walk.jpg
-- note: moves only the Studio camera (a close-up of Bed4's sign from the BedWalk); the rig's cleanup (call 054) put the camera back
workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(112, 5.2, -142.5), Vector3.new(110, 2.3, -152))
return "camera: sign close-up from the BedWalk"

-- ==== call 042 at 2026-10-16T15:40:22.446Z (execute_luau, Edit; verbatim below) ====
-- returned: signpair: a player's sign on Bed1, a grower's on Bed2
-- frame: reports/v2/142-design-captures/10c-world-player-sign-beside-grower-sign.jpg
return _G.D41Capture("signpair")

-- ==== call 043 at 2026-10-16T15:40:41.947Z (execute_luau, Edit; verbatim below) ====
-- returned: trolley: built on Trolley1.Cart (Face Left)
-- frame: reports/v2/142-design-captures/11a-world-trolley-card-s1.jpg
return _G.D41Capture("trolley")

-- ==== call 044 at 2026-10-16T15:41:14.521Z (execute_luau, Edit; verbatim below) ====
-- returned: trolley card moved to Trolley3.Cart; camera north of Mabel
-- frame: reports/v2/142-design-captures/11b-world-trolley-card-s1-trolley3.jpg
-- note: moves only the rig's CoreGui TrolleyCard clone (Fern stood in front of Trolley1) and the Studio camera
local rig = game:GetService("CoreGui"):FindFirstChild("ZZ_D41Capture")
local card = rig and rig:FindFirstChild("TrolleyCard")
if card == nil then return "no trolley clone" end
card.Adornee = workspace.Map.Hub.GrowerTrolleys.Trolley3.Cart
workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(55.5, 3.6, 33), Vector3.new(59, 1.9, 26.4))
return "trolley card moved to Trolley3.Cart; camera north of Mabel"

-- ==== call 046 at 2026-10-16T15:42:12.778Z (execute_luau, Edit; verbatim below) ====
-- returned: phone844: built 844x390 at 2x, Wide, Fit 1.00
-- frame: reports/v2/142-design-captures/01b-phone-844x390-programme-halloween.jpg
return _G.D41Capture("phone844")

-- ==== call 047 at 2026-10-16T15:42:33.531Z (execute_luau, Edit; verbatim below) ====
-- returned: plain844: built 844x390 at 2x, Wide, Fit 1.00
-- frame: reports/v2/142-design-captures/06b-phone-844x390-plain-with-emblem.jpg
return _G.D41Capture("plain844")

-- ==== call 054 at 2026-10-16T16:03:03.020Z (execute_luau, Edit; verbatim below) ====
-- returned: cleaned up: rig removed, camera restored
-- frame: none
-- note: the rig's cleanup: ZZ_D41Capture removed, the editor camera restored from _G.D41CaptureView; its own comment calls it "call 20", the twentieth of these calls that ran
-- v2-d41-91 call 20: the capture rig's cleanup (restores the editor camera saved by the rig, removes ZZ_D41Capture).
if _G.D41Capture then
	return _G.D41Capture("cleanup")
end
local CoreGui = game:GetService("CoreGui")
local left = {}
for _, name in { "ZZ_D41Capture", "ZZ_D41MobileCheck", "ZZ_D41Measure" } do
	local g = CoreGui:FindFirstChild(name)
	if g then
		table.insert(left, name)
		g:Destroy()
	end
end
local cam = "camera not saved by the rig"
if _G.D41CaptureView then
	workspace.CurrentCamera.CFrame = _G.D41CaptureView.cframe
	workspace.CurrentCamera.FieldOfView = _G.D41CaptureView.fov
	_G.D41CaptureView = nil
	cam = "camera restored"
end
return string.format("no rig function in _G; removed %d CoreGui rig(s) %s; %s", #left, table.concat(left, ", "), cam)
