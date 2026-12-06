-- d41-151-play-contest-state-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Server datamodel; READ ONLY): the weigh-off's state through Main's Studio-only hook (DevHooks Contest) and where the
-- player stands. Run in the ceremony session when ContestEntrants still read 0 after the first harvest: it showed only the three fair growers in the standings and the player 17.7 studs from Slot1's anchor.
local hooks = game:GetService("ServerStorage"):WaitForChild("DevHooks", 5)
local player = game:GetService("Players"):GetPlayers()[1]
local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local patch = player and player:GetAttribute("PatchIndex")
return string.format("os.time %d; player %s patch %s at %s; DataState %s\n%s", os.time(), tostring(player and player.Name), tostring(patch), tostring(root and root.Position), tostring(player and player:GetAttribute("DataState")), tostring(hooks and hooks:Invoke("Contest")))
