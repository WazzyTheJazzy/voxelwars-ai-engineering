assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-73-capture-boards.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112, item 4; Edit; changes nothing in the place: CoreGui clones and the Studio camera only)
-- Capture 08 of report 107 (the race boards from the FieldPath) again, with the lantern string moved off the path. The experience-designer shot that frame from (80, 9.5, -106) looking at (99, 6.5, -106),
-- FOV 70, over the corn west of the path; with the string now on the path's west edge (x 85) that spot is BEHIND the string, so this frame is taken from the path itself:
-- camera (86.5, 9.5, -106) looking at (99, 6.5, -106), FOV 70, 12.5 studs from the boards' faces; both boards (z -121..-111 and -101..-91) lie inside the frame (51 degrees either side of the
-- axis against 54 degrees of half field of view at this aspect). The boards' own SurfaceGuis are left exactly as they are; as in the experience-designer's capture rig (ui/v2-d4-90c-capture-rig.luau,
-- mode "boards") the words on them are SAMPLE words on temporary clones of the two RaceGuis in a ScreenGui in CoreGui (ZOffset 1, Adornee the RaceFace), destroyed by MODE "clear"; the sample
-- words are the rig's own, so the frame compares one to one with capture 08.
--   MODE "boards"  build the two clones and put the camera there; MODE "clear"  destroy them
local MODE = "boards"
local CoreGui = game:GetService("CoreGui")
local ff = workspace.Map.FestivalField
local NAME = "ZZ_D4Capture112"
local old = CoreGui:FindFirstChild(NAME)
if old then
	old:Destroy()
end
if MODE == "clear" then
	return "cleared: " .. tostring(CoreGui:FindFirstChild(NAME) == nil)
end
assert(MODE == "boards", "MODE must be boards or clear")
local root = Instance.new("ScreenGui")
root.Name = NAME
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.ResetOnSpawn = false
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.Parent = CoreGui
local function surfaceClone(gui: SurfaceGui, adornee: BasePart): SurfaceGui
	local c = gui:Clone()
	c.Adornee = adornee
	c.ZOffset = 1
	c.Parent = root
	return c
end
local function set(gui: Instance, path: string, text: string)
	local cur: Instance = gui
	for part in string.gmatch(path, "[^%.]+") do
		cur = (cur :: any)[part]
	end
	(cur :: TextLabel).Text = text
end
local week = surfaceClone(ff.WeekRaceBoard.RaceFace.RaceGui, ff.WeekRaceBoard.RaceFace)
set(week, "Title", "This week's heaviest Porcelain Doll")
set(week, "Sub", "Boosts and passes count in the weekly race")
for k, row in { "1. SunnyGrower: 1,284 lbs", "2. Fernleaf: 1,102 lbs", "3. OakAndAcorn: 980 lbs", "4. HarvestHal: 776 lbs", "5. MossyBoots: 731 lbs" } do
	set(week, "Row" .. k, row)
end
local prize = surfaceClone(ff.PrizeRaceBoard.RaceFace.RaceGui, ff.PrizeRaceBoard.RaceFace)
set(prize, "Title", "Top Prize Pumpkins")
for k, row in { "1. SunnyGrower: 2,140 lbs", "2. MossyBoots: 1,960 lbs", "3. Fernleaf: 1,520 lbs", "4. Partydude896: 470 lbs", "Your pumpkin could be here" } do
	set(prize, "Row" .. k, row)
end
local cam = workspace.CurrentCamera
cam.FieldOfView = 70
cam.CFrame = CFrame.lookAt(Vector3.new(86.5, 9.5, -106), Vector3.new(99, 6.5, -106))
return string.format("boards: clones built in CoreGui.%s (the originals untouched); camera (86.5, 9.5, -106) looking at (99, 6.5, -106), FOV 70; viewport %s", NAME, tostring(cam.ViewportSize))
