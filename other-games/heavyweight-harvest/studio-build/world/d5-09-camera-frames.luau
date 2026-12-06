-- d5-09-camera-frames.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). Edit. Moves ONLY the Studio camera (workspace.CurrentCamera); touches nothing else.
-- The 42 frames of reports/v2/120-world-captures/, each a camera position and a look-at point (eye = walk height + 4.5 for the player-height frames: floors top y 1 -> 5.5, terrain y 0 -> 4.5,
-- the windmill's hill top y 24 -> 28.5, a mesa top y 13 -> 17.5; the CameraPoint overviews use the CameraPoint parts' own position, LookAt and FieldOfView).
-- Each frame was one call of this chunk with FRAME set to its key, followed by
--   world/d4-93-front-studio.ps1 (once, at the start: Studio does not redraw its 3D viewport while another window is in front) and
--   world/d4-62-capture-jpg.ps1 -Title "Giant Pumpkin Weigh-Off" -OutPath <name>.jpg -Quality 88 (PrintWindow of the maximised window, the whole 3D viewport, 2272 x 1153)
-- The audit's own camera (found at 331.5, 500.2, -409.9, looking down, FOV 70, Scriptable) was put back at the end by d5-99-camera-restore (the last lines of this file).
local FRAME = "overview-ground-CameraPoint"
local V = Vector3.new
local FRAMES: { [string]: { pos: Vector3, look: Vector3, fov: number } } = {
	["overview-ground-CameraPoint"] = { pos = V(0, 170, 200), look = V(0, 0, 0), fov = 70 },
	["overview-hub-CameraPoint"] = { pos = V(-60, 40, -70), look = V(0, 4, 0), fov = 70 },
	["overview-patches-CameraPoint"] = { pos = V(0, 120, 160), look = V(0, 2, -20), fov = 70 },
	["overview-fairpaths-CameraPoint"] = { pos = V(-150, 30, 72), look = V(-100, 2, 15), fov = 70 },
	["overview-countryside-CameraPoint"] = { pos = V(0, 120, 260), look = V(0, 0, -100), fov = 70 },
	["overview-festivalfield-CameraPoint"] = { pos = V(60, 40, -20), look = V(143, 2, -122), fov = 70 },
	["overview-morepatches-CameraPoint"] = { pos = V(-150, 70, 0), look = V(-88, 5, 0), fov = 90 },
	["overview-marketlane-CameraPoint"] = { pos = V(-110, 25, 90), look = V(-157, 2, 15), fov = 70 },
	["overview-glasshousegarden-CameraPoint"] = { pos = V(60, 40, 25), look = V(128, 2, 104), fov = 70 },
	["closed-plot7-gate-from-the-northwalk"] = { pos = V(-72, 5.5, -39), look = V(-92, 3, -55), fov = 70 },
	["closed-plot8-gate-from-the-southwalk"] = { pos = V(-72, 5.5, 39), look = V(-92, 3, 55), fov = 70 },
	["closed-marketlane-from-the-road"] = { pos = V(-116, 4.5, 15), look = V(-165, 3, 15), fov = 70 },
	["closed-glasshouse-gate-from-the-path"] = { pos = V(90, 5.5, 47), look = V(100, 3.5, 70), fov = 70 },
	["closed-glasshouse-garden-interior-over-the-fence"] = { pos = V(100, 5.5, 63), look = V(130, 2, 112), fov = 70 },
	["deadprop-green-picnic-spot-pumpkin-cluster-hay-bale-north-west"] = { pos = V(8, 5.5, 10), look = V(-10, 2, -8), fov = 70 },
	["deadprop-green-picnic-spot-hay-bale-stack-pumpkin-cluster-south"] = { pos = V(-10, 5.5, -8), look = V(4, 2, 18), fov = 70 },
	["deadprop-hub-scarecrow-and-corn-in-the-stall-yard"] = { pos = V(-48, 5.5, -3), look = V(-58, 4, -11), fov = 70 },
	["district-hub-green-from-the-spawn-looking-east"] = { pos = V(-8, 5.5, 4), look = V(34, 7, -4), fov = 70 },
	["deadprop-farmstead-yard-barn-silo-farmhouse"] = { pos = V(-65, 4.5, -134), look = V(-62, 9, -185), fov = 70 },
	["deadprop-cows-in-the-paddock"] = { pos = V(-120, 4.5, -128), look = V(-145, 3, -168), fov = 70 },
	["deadprop-duck-pond-ducks-and-reeds"] = { pos = V(-3, 4.5, -134), look = V(-3, 1, -157), fov = 70 },
	["deadprop-tractor-in-the-tractor-field"] = { pos = V(12, 4.5, -142), look = V(12, 3, -116), fov = 70 },
	["deadprop-scarecrow-in-the-south-corn-field"] = { pos = V(40, 4.5, 138), look = V(40, 4, 160), fov = 70 },
	["deadprop-windmill-and-its-stepped-hill-from-the-east-fields"] = { pos = V(250, 4.5, 120), look = V(358, 34, 155), fov = 70 },
	["deadprop-windmill-door-and-sails-at-the-hill-top"] = { pos = V(342, 28.5, 150), look = V(357, 29, 154), fov = 70 },
	["deadprop-hot-air-balloon-over-the-far-hills"] = { pos = V(470, 4.5, 0), look = V(650, 150, 0), fov = 70 },
	["defect-road-copse-tree-inside-the-poplar-row-north"] = { pos = V(-95, 4.5, 15), look = V(-84, 9, 3), fov = 70 },
	["defect-tree-trunk-standing-on-the-south-walk"] = { pos = V(-80, 5.5, 44), look = V(-90, 5, 36), fov = 70 },
	["defect-camera-ends-inside-the-tree-belt-behind-the-north-patches"] = { pos = V(-12, 9, -110), look = V(-20, 5, -96), fov = 70 },
	["defect-east-stubble-gate-sealed-by-a-box-and-walk-through-hedges"] = { pos = V(82, 4.5, 0), look = V(97, 2.5, 0), fov = 70 },
	["district-patches-free-patch-3-from-the-northwalk-edit-state-signs-and-decor-both-shown"] = { pos = V(24, 5.5, -39), look = V(44, 4, -60), fov = 70 },
	["district-fairpaths-the-country-road-west-through-the-poplars-to-the-fair-arch"] = { pos = V(-75, 4.5, 15), look = V(-200, 8, 15), fov = 70 },
	["deadprop-middle-ring-hedge-sector-copse-and-furniture-bales-north-west"] = { pos = V(-260, 4.5, -130), look = V(-340, 5, -215), fov = 70 },
	["defect-east-boundary-invisible-wall-halfway-up-a-far-hill"] = { pos = V(588, 24.1, 0), look = V(640, 38, 0), fov = 70 },
	["district-festivalfield-gate-and-arch-from-the-north-walk-before-the-opening"] = { pos = V(90, 5.5, -44), look = V(90, 5, -64), fov = 70 },
	["defect-barn-front-corner-trim-and-wall-share-cells-closeup"] = { pos = V(-64, 2.8, -158), look = V(-73, 1.6, -168), fov = 70 },
	["deadprop-silo-ladder-you-cannot-climb"] = { pos = V(-60, 4.5, -206), look = V(-60, 11, -196), fov = 70 },
	["deadprop-middle-ring-furniture-scarecrow-north-of-the-prize-field"] = { pos = V(128, 4.5, -208), look = V(120, 4, -225), fov = 70 },
	["deadprop-low-ring-mesa-top-a-player-can-climb-looking-back-at-the-fair"] = { pos = V(50, 17.5, -508), look = V(0, 10, 0), fov = 70 },
	["defect-country-road-runs-on-past-the-invisible-west-wall"] = { pos = V(-575, 4.5, 50), look = V(-660, 6, 62), fov = 70 },
	["defect-fairgoer4-stands-on-the-records-board-corner"] = { pos = V(-4, 5.5, -30), look = V(-20, 6, -45.5), fov = 70 },
	["defect-poplar-trunk-meets-canopy-hatching-z-fight-closeup"] = { pos = V(-222, 2.5, 17), look = V(-228, 4.2, 9), fov = 70 },
}
local f = FRAMES[FRAME]
assert(f, "no such frame: " .. FRAME)
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = f.fov
cam.CFrame = CFrame.lookAt(f.pos, f.look)
cam.Focus = CFrame.new(f.look)
return string.format("camera at (%.1f, %.1f, %.1f) FOV %d for %s", cam.CFrame.Position.X, cam.CFrame.Position.Y, cam.CFrame.Position.Z, cam.FieldOfView, FRAME)

--[[ d5-99-camera-restore (run last; the audit's own camera, read by d5-01-baseline):
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.CFrame = CFrame.new(331.5466003417969, 500.228759765625, -409.9111022949219, -1, 0, -0, 0, 0.6476476788520813, 0.7619398236274719, 0, 0.7619398236274719, -0.6476476788520813)
cam.Focus = CFrame.new(331.5466003417969, 484.9899597167969, -396.9581604003906)
cam.FieldOfView = 70
]]
