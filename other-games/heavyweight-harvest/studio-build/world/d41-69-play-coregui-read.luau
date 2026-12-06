assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-69-play-coregui-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; CLIENT datamodel of a play session under ServerStorage.DevPlayLock; READ ONLY)
-- Why the Roblox menu button and pill stayed in the first six capture frames: the children of CoreGui, TopBarApp's children (it is a Folder, not a ScreenGui) and the CoreGui flags.
local cg = game:GetService("CoreGui")
local out = {}
for _, c in cg:GetChildren() do
	local en = "n/a"
	if c:IsA("ScreenGui") then en = tostring(c.Enabled) end
	table.insert(out, c.Name .. ":" .. c.ClassName .. " Enabled=" .. en .. " kids=" .. #c:GetChildren())
end
local tb = cg:FindFirstChild("TopBarApp")
if tb then
	for _, c in tb:GetChildren() do
		table.insert(out, "  TopBarApp/" .. c.Name .. ":" .. c.ClassName .. (if c:IsA("GuiObject") then " Visible=" .. tostring(c.Visible) else ""))
	end
end
local sg = game:GetService("StarterGui")
local flags = {}
for _, t in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Chat, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.SelfView } do
	table.insert(flags, t.Name .. "=" .. tostring(sg:GetCoreGuiEnabled(t)))
end
table.insert(out, "CoreGui flags: " .. table.concat(flags, " "))
return table.concat(out, "\n")
