assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, chunk 1: the default R15 rig the four DJ clips are authored and
-- published on. Run in execute_luau, datamodel_type "Edit". It refuses to run twice: destroy
-- Workspace.DJ_R15Rig first to rebuild (then rerun chunk 3, which re-points the ObjectValue).
local Players = game:GetService("Players")

local RIG_NAME = "DJ_R15Rig"
local STAND_AT = Vector3.new(200, 0, 0) -- the rig stands with its feet on y 0 at x 200, z 0
local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0) -- a default rig looks down -Z; turn it to the crowd

if workspace:FindFirstChild(RIG_NAME) then
	return "SKIPPED: Workspace." .. RIG_NAME .. " already exists"
end

local rig = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
rig.Name = RIG_NAME
local humanoid = rig:FindFirstChildOfClass("Humanoid")
local root = rig:FindFirstChild("HumanoidRootPart")
assert(humanoid and root and root:IsA("BasePart"), "rig is missing its Humanoid or HumanoidRootPart")

-- animation data only: no code rides along inside the rig
local removed = {}
for _, inst in rig:GetDescendants() do
	if inst:IsA("LuaSourceContainer") then
		table.insert(removed, inst.ClassName .. " " .. inst.Name)
		inst:Destroy()
	end
end
if not humanoid:FindFirstChildOfClass("Animator") then
	local animator = Instance.new("Animator")
	animator.Parent = humanoid
end

root.Anchored = true
rig:PivotTo(CFrame.new(STAND_AT) * FACE_PLUS_Z)
local boxCFrame, boxSize = rig:GetBoundingBox()
local feetY = boxCFrame.Position.Y - boxSize.Y / 2
rig:PivotTo(rig:GetPivot() + Vector3.new(0, STAND_AT.Y - feetY, 0))
rig.Parent = workspace

local look = root.CFrame.LookVector
return string.format(
	"created %s: root=(%.3f, %.3f, %.3f) look=(%.2f, %.2f, %.2f) anchored=%s hipHeight=%.3f rootSize=%s parts=%d removedScripts=[%s]",
	rig:GetFullName(),
	root.Position.X,
	root.Position.Y,
	root.Position.Z,
	look.X,
	look.Y,
	look.Z,
	tostring(root.Anchored),
	humanoid.HipHeight,
	tostring(root.Size),
	#rig:GetChildren(),
	table.concat(removed, ", ")
)
