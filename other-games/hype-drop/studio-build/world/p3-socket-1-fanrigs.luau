assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 1: FanRig_B, FanRig_C, FanRig_D = exact clones of the pilot's FanRig_A with only
-- Body.SurfaceAppearance.ColorMap changed (report 06 C5, D1, D3). Same mesh, 23 bones, Animator, scale, orientation.
-- Idempotent: re-running replaces only FanRig_B/C/D (this cycle's own instances), never FanRig_A.
-- Run through execute_luau, datamodel_type "Edit".
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OUTFIT_COLOR_MAPS = {
	FanRig_B = "rbxassetid://90599218149007",
	FanRig_C = "rbxassetid://134472295005247",
	FanRig_D = "rbxassetid://132448653200123", -- uploaded, may still be in moderation; the Game Master re-checks it
}

local crowd = ReplicatedStorage.Assets.Crowd
local source = crowd:FindFirstChild("FanRig_A")
assert(source and source.PrimaryPart and source:FindFirstChild("Body"), "FanRig_A template missing or incomplete")

local made = {}
for _, name in ipairs({ "FanRig_B", "FanRig_C", "FanRig_D" }) do
	local old = crowd:FindFirstChild(name)
	if old then old:Destroy() end
	local clone = source:Clone()
	clone.Name = name
	local surface = clone.Body:FindFirstChildOfClass("SurfaceAppearance")
	assert(surface, name .. " has no SurfaceAppearance")
	surface.ColorMap = OUTFIT_COLOR_MAPS[name]
	clone.Parent = crowd
	table.insert(made, name)
end
return "created " .. table.concat(made, ", ") .. " under " .. crowd:GetFullName()
