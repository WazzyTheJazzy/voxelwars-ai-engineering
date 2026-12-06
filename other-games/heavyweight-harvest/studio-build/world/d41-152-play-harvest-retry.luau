-- d41-152-play-harvest-retry.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel): the first Garden_Harvest of the ceremony session had no effect (the character stood 17.7 studs from
-- Slot1's PromptAnchor at (-39, 2.5, -56); Garden.ReachStuds is 16): stand beside it (client-side PivotTo of the own character) and send the same Garden_Harvest again. Result: "moved beside Slot1's anchor -39, 2.5, -56
-- and fired Garden_Harvest at server time 1792200116.34; ContestEntrants 0" (the count read before the server's reply; a read 6 s later said ContestEntrants 1).
local RS = game:GetService("ReplicatedStorage")
local lp = game:GetService("Players").LocalPlayer
local anchor = workspace.Map.Patches.Patch1.Slot1:FindFirstChild("PromptAnchor")
local character = lp.Character
if anchor and character then
	character:PivotTo(CFrame.new(anchor.Position + Vector3.new(0, 1.5, 2)))
	task.wait(0.5)
	RS.Remotes.Garden_Harvest:FireServer(1)
	return string.format("moved beside Slot1's anchor %s and fired Garden_Harvest at server time %.2f; ContestEntrants %s", tostring(anchor.Position), workspace:GetServerTimeNow(), tostring(RS:GetAttribute("ContestEntrants")))
end
return "no Slot1 PromptAnchor or no character"
