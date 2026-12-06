assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 5, experience-designer build (report 228): the undo of this build, one Edit chunk.
-- Removes every instance the build added and puts back the two existing templates it touched (the GrowerSign panel's rows,
-- the Ribbons tab rows' attributes). Run it only if the build must come out whole; the luau-scripter's client hunks that
-- name these GUIs must come out with it (FairClient waits at most 10 s for GameGui and CardGui and goes on without them).
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local done = {}
local function drop(parent: Instance?, name: string)
	local c = parent and parent:FindFirstChild(name)
	if c then
		c:Destroy()
		table.insert(done, (parent :: Instance):GetFullName() .. "." .. name)
	end
end
drop(SG, "GameGui")
drop(SG, "CardGui")
local buttons = SG.ActionGui.Bubble.Buttons
drop(buttons, "GameButton")
drop(buttons, "PropButton")
local page = SG.SatchelGui.Satchel.Pages.RibbonsPage
drop(page, "FairCard")
for _, n in { "Ladder", "Rosettes", "Heaviest" } do
	local row = page:FindFirstChild(n) :: GuiObject?
	if row then
		local rp, rs = row:GetAttribute("RestPosition"), row:GetAttribute("RestSize")
		if typeof(rp) == "UDim2" then row.Position = rp end
		if typeof(rs) == "UDim2" then row.Size = rs end
		for _, a in { "RestPosition", "RestSize", "CardPosition", "CardSize" } do
			row:SetAttribute(a, nil)
		end
	end
end
for _, n in { "BestTitle", "ContestTitle" } do
	local t = page:FindFirstChild(n) :: GuiObject?
	if t then
		t:SetAttribute("CardVisible", nil)
		t.Visible = true
	end
end
local panel = RS.Assets.Ui.GrowerSign.Panel
drop(panel, "StoryLabel")
-- the panel's rows as they were before the build (read at the build, report 228)
panel.OwnerLabel.Position = UDim2.new(0.5, 0, 0.105999999, 0)
panel.OwnerLabel.Size = UDim2.new(0.981999993, 0, 0.287999988, 0)
panel.SunHat.Position = UDim2.new(0.298999995, 0, 0.461499989, 0)
panel.GrowerMark.Position = UDim2.new(0.405999988, 0, 0.442000002, 0)
panel.GrowerMark.Size = UDim2.new(0.330000013, 0, 0.172999993, 0)
panel.DaysLabel.Position = UDim2.new(0.5, 0, 0.672999978, 0)
drop(RS.Assets, "Games")
drop(RS.Assets.Fx, "DuckHop")
drop(RS.Assets.Ui, "DuckPeep")
-- the world-GUI templates (replay file 08); clones the code made at boot go with the play session
for _, n in { "SignGui_guess", "SignGui_regatta", "SignGui_ducks", "DockBoard", "StakeGui" } do
	drop(RS.Assets.Ui, n)
end
return "rolled back: " .. (if #done > 0 then table.concat(done, ", ") else "nothing to remove") .. "; GrowerSign rows restored"
