-- 21-backup.luau (VoxelWars cartoon UI round, look slice, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent: runs once, then skips.
-- Clones the four pixel-era ScreenGuis to ServerStorage.UIBackup_Pixel, so the old look can be restored.
-- Run it before 22, 23 and 24, which rebuild parts of them.
-- Restore: destroy the StarterGui copy, then parent the backup's copy of the ScreenGui to StarterGui.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)

local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local NAMES = { "HubHud", "HubPanels", "Moments", "MatchHud" }

local existing = ServerStorage:FindFirstChild("UIBackup_Pixel")
if existing then
	return "UIBackup_Pixel already exists, skipped: " .. #existing:GetDescendants() .. " descendants"
end

local folder = Instance.new("Folder")
folder.Name = "UIBackup_Pixel"
local out = {}
for _, name in NAMES do
	local source = StarterGui:FindFirstChild(name)
	assert(source, "missing StarterGui." .. name)
	source:Clone().Parent = folder
	table.insert(out, name .. "=" .. #source:GetDescendants())
end
folder.Parent = ServerStorage
return "UIBackup_Pixel created: " .. table.concat(out, " ")
