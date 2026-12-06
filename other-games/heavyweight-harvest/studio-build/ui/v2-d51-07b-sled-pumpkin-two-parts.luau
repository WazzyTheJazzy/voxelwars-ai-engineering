assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 07b: the first run of 07 built
-- Assets.Games.SledPumpkin with four parts (Body, Ribs, Stem, Leaf); 239 6.5 asks for "Body and Ribs", and the client-local
-- movers budget (86) counts every part a lane moves. This removes that copy (built by this build) and rebuilds it with 07's
-- current block: two parts, the stem fused into the Ribs. A no-op when SledPumpkin already has two parts (a fresh replay).
local games = game:GetService("ReplicatedStorage").Assets.Games
local p = games:FindFirstChild("SledPumpkin")
if p then
	local n = 0
	for _, d in p:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	if n == 2 then
		return "SledPumpkin already has two parts: nothing to do"
	end
	p:Destroy()
end
return "SledPumpkin removed: run v2-d51-07-games-templates.luau again to rebuild it (two parts)"
