assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), file 99: clears what the finisher left in memory and any scratch object.
-- The preflight wants _G without designer entries and no ZZ_ rig in CoreGui, StarterGui or ReplicatedStorage.
_G.UI250 = nil
_G.UI250Base = nil
_G.UI250DryRoot = nil
_G.UI250DryField = nil
local cleared = {}
local core = game:GetService("CoreGui"):FindFirstChild("ZZ_UI250Rig")
if core then
	core:Destroy()
	table.insert(cleared, "CoreGui.ZZ_UI250Rig")
end
local dry = game:GetService("ReplicatedStorage"):FindFirstChild("ZZ_UI250Dry")
if dry then
	dry:Destroy()
	table.insert(cleared, "ReplicatedStorage.ZZ_UI250Dry")
end
local lock = game:GetService("ServerStorage"):GetAttribute("DevPlayLock")
if type(lock) == "string" and lock:sub(1, 15) == "ui-designer-250" then
	game:GetService("ServerStorage"):SetAttribute("DevPlayLock", nil)
	table.insert(cleared, "ServerStorage DevPlayLock (mine)")
end
return "cleared: " .. (#cleared > 0 and table.concat(cleared, ", ") or "nothing else") .. "; _G.UI250 = " .. tostring(_G.UI250) .. ", _G.UI250Base = " .. tostring(_G.UI250Base)
