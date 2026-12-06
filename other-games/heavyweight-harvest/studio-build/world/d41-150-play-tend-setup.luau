assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-150-play-tend-setup.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; the late-season session started with d41-149's seed and clock 1795262400)
-- Setup for the two tends of "One free giant, all autumn": the own character hidden, the people on the round time at which Rosie stands at her bed (tau 300: T4W, tending) and Bert at his (T5W), and the
-- player's OWN bed sign hidden on this client (Workspace.Map.FestivalField.PrizeBeds.Bed1.BedSign.SignGui.Enabled = false: it reads the player's display name, which no frame may show; the sign is back with
-- WB.stop() / the end of the session, and is nothing the server sees). The own tend (WB.ownTend): the character is moved beside Bed 1 (the walk side, 3.5 studs from the bed's TendAnchor: inside
-- Season.ReachStuds 16, a client-side PivotTo of the player's own character) and Remotes.Season_Tend is fired with no payload, exactly what ActionBubble's Tend button sends; the server tends the seeded
-- Prize (day 29, +760 lbs, 14,500 -> 15,260: Gold) and Season.prizeTended shows its beat (Water, WaterSplash at the foot, TendBurst at the giant's top, "+760 lbs", the medal confetti). The camera is held on Bed 1's
-- giant from the walk. (_G.WB155 from d41-127 must be installed.)
local WB = _G.WB155
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local out = {}
table.insert(out, WB.hideSelf(true))
table.insert(out, WB.round(300))
local bed1 = workspace.Map.FestivalField.PrizeBeds.Bed1
local sign = bed1:FindFirstChild("BedSign")
local gui = if sign then sign:FindFirstChild("SignGui") else nil
if gui and gui:IsA("SurfaceGui") then
	WB.ownSign = { gui = gui, was = gui.Enabled }
	gui.Enabled = false
end
table.insert(out, "own bed sign hidden: " .. tostring(gui ~= nil))
function WB.ownTend(): string
	local lp = Players.LocalPlayer
	local character = lp.Character
	local anchor = bed1:FindFirstChild("TendAnchor")
	if character == nil or anchor == nil then
		return "no character or no TendAnchor"
	end
	character:PivotTo(CFrame.new(anchor.Position + Vector3.new(0, 1.5, 3.5)))
	task.wait(0.6) -- the move reaches the server
	RS.Remotes.Season_Tend:FireServer()
	return string.format("moved beside the TendAnchor %s and fired Season_Tend at server time %.2f", tostring(anchor.Position), workspace:GetServerTimeNow())
end
local prev = WB.stop
function WB.stop()
	local own = WB.ownSign
	if own and own.gui.Parent then
		own.gui.Enabled = own.was
	end
	prev()
end
table.insert(out, WB.look(Vector3.new(116, 3.6, -147), Vector3.new(116, 8, -129), 58))
local ownBed = workspace:FindFirstChild("Runtime") and workspace.Runtime:FindFirstChild("Prize")
table.insert(out, "Runtime.Prize children: " .. (if ownBed then #ownBed:GetChildren() else -1) .. "; Bed1 OwnerUserId " .. tostring(bed1:GetAttribute("OwnerUserId")))
table.insert(out, WB.growers())
return table.concat(out, "\n")
