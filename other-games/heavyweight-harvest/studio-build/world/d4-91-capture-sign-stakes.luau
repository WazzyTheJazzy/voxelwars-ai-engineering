assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-91-capture-sign-stakes.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113, item 4; Edit; changes nothing in the place: a ScreenGui clone in CoreGui and the Studio camera only)
-- One capture: a bed sign from the BedWalk at player eye height, showing the stakes. Bed1's sign (centre (108, 2, -142), board y 0.5..3.5, its front towards -Z, the walk side), the camera on the
-- walk at (108, 5.5, -145.4) looking at (108, 1.5, -142), FOV 70: eye height 5.5 is the walk's top (y 1) plus 4.5, the eye height the sight-line tests use, and the board is 3.2 studs away
-- (the walk's far edge at z -143 does not hide the stakes from there: the stakes' base at the board's front face is 59.7 degrees below the eye, the walk's edge 61.9). A first frame from z -146.5
-- was taken while Studio was behind another window and showed the old view (see d4-93-front-studio.ps1); its repeat from z -146.5 put the stakes at the walk's edge, so this one stands a stud closer.
-- As in the experience-designer's capture rig (ui/v2-d4-90c-capture-rig.luau, mode "beds") and as in capture 08 of follow-up 112, the words on the board are SAMPLE words on a temporary clone of the
-- SignGui in a ScreenGui in CoreGui (ZOffset 1, Adornee the BedSign): the real SignGui is empty in Edit (the server writes it) and is not touched. d4-92 destroys the clone.
local CoreGui = game:GetService("CoreGui")
local ff = workspace.Map.FestivalField
local NAME = "ZZ_D4Capture113"
local old = CoreGui:FindFirstChild(NAME)
if old then
	old:Destroy()
end
local root = Instance.new("ScreenGui")
root.Name = NAME
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.ResetOnSpawn = false
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.Parent = CoreGui
local sign = ff.PrizeBeds.Bed1.BedSign :: BasePart
local g = sign.SignGui:Clone()
g.Adornee = sign
g.ZOffset = 1
g.Parent = root
local function set(gui: Instance, path: string, text: string)
	local cur: Instance = gui
	for part in string.gmatch(path, "[^%.]+") do
		cur = (cur :: any)[part]
	end
	(cur :: TextLabel).Text = text
end
set(g, "OwnerLabel", "Partydude896's Prize Pumpkin")
set(g, "DaysLabel", "Tended 2 days")
local cam = workspace.CurrentCamera
cam.FieldOfView = 70
cam.CFrame = CFrame.lookAt(Vector3.new(108, 5.5, -145.4), Vector3.new(108, 1.5, -142))
return string.format("sign clone built in CoreGui.%s (the original SignGui untouched: %d instances, parent %s); camera (108, 5.5, -145.4) looking at (108, 1.5, -142), FOV 70; viewport %s", NAME, #sign.SignGui:GetDescendants(), sign.SignGui.Parent.Name, tostring(cam.ViewportSize))
