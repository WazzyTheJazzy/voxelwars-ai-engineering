assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- STATUS: NOT RUN. A drafted third take of the own tend that no Studio window was free for (the roblox-playtester's sessions held the DevPlayLock after the second take); kept for a follow-up capture run, untested.
-- Note for that run: the own bed's BedSign is a UnionOperation board, which LocalTransparencyModifier does not hide (d41-154 showed its frame), so frame the shot so that the sign stands outside it or accept the blank board.
-- d41-157-play-tend-take3.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; the late-season session started with d41-149's seed and clock 1795262400, after d41-127's kit)
-- The player's own tend again, framed for the ad: the first take (d41-150) held the camera 18 studs from the giant, which then filled the frame, and its burst capture started with the tend, so most of the effect
-- was in the frames but cropped; the second (d41-154) started its capture 1 s late and showed nothing. This one: the camera far enough back to hold the whole giant and the sky over it (25 studs, FOV 52, from the
-- north side of the walk; the walk is z -151..-143, the camera stands at z -154), the own bed's sign hidden on this client (its SurfaceGui and its parts: the sign reads the player's display name), and the tend FIRED
-- AT AN ABSOLUTE machine time (FIRE below, unix seconds, replaced before the run), with the burst capture running in the background from before it (d41-128 with -StartAt FIRE-2.5). The tend itself is the real
-- thing: the character moves beside Bed 1's TendAnchor (client-side PivotTo of the own character, 3.5 studs from the anchor, inside Season.ReachStuds 16) and Remotes.Season_Tend is fired with no payload, what
-- ActionBubble's Tend button sends; the server tends the seeded Prize (day 29, +760 lbs, 14,500 -> 15,260, Gold crossed) and Season.prizeTended shows its beat.
local FIRE = 0 -- replaced before the run
local WB = _G.WB155
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local out = {}
table.insert(out, WB.hideSelf(true))
table.insert(out, WB.round(300))
local bed1 = workspace.Map.FestivalField.PrizeBeds.Bed1
local sign = bed1:FindFirstChild("BedSign")
local hidden = 0
if sign then
	for _, d in sign:GetDescendants() do
		if d:IsA("SurfaceGui") then
			d.Enabled = false
			hidden += 1
		elseif d:IsA("BasePart") then
			d.LocalTransparencyModifier = 1
		end
	end
	if sign:IsA("BasePart") then
		sign.LocalTransparencyModifier = 1
	end
end
table.insert(out, "own bed sign: " .. hidden .. " SurfaceGuis off, parts hidden (" .. sign.ClassName .. ")")
table.insert(out, WB.look(Vector3.new(116, 3.0, -154), Vector3.new(116, 9.0, -129), 52))
task.spawn(function()
	while DateTime.now().UnixTimestampMillis / 1000 < FIRE - 0.7 do
		task.wait(0.02)
	end
	local lp = Players.LocalPlayer
	local character = lp.Character
	local anchor = bed1:FindFirstChild("TendAnchor")
	if character and anchor then
		character:PivotTo(CFrame.new(anchor.Position + Vector3.new(0, 1.5, 3.5)))
	end
	task.wait(0.7)
	RS.Remotes.Season_Tend:FireServer()
	WB.tendLog = string.format("Season_Tend fired at machine %.3f (FIRE %.3f)", DateTime.now().UnixTimestampMillis / 1000, FIRE)
end)
table.insert(out, string.format("armed: machine now %.3f, FIRE %.3f (in %.1f s)", DateTime.now().UnixTimestampMillis / 1000, FIRE, FIRE - DateTime.now().UnixTimestampMillis / 1000))
return table.concat(out, "\n")
