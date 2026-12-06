assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243): the undo of this build, one Edit chunk. It removes every
-- instance the build added and puts back what it changed in shipped GUIs: the holes' layout attributes, the 12 gate-rail faces
-- (through _G.XD51Rail.undo, so load ui/v2-d51-01-rail.luau first), and BigButton's PressScale (file 09) in its shipped place,
-- the first UIScale child. Run it only if the build must come out whole; the client hunks that name these GUIs come out with it
-- (ActionBubble's LABEL_COPY rows for LookButton and CheerButton first: init's need() stops the client on a missing button).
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
local buttons = SG.ActionGui.Bubble.Buttons
drop(buttons, "LookButton")
drop(buttons, "CheerButton")
drop(buttons.PropButton.Glyphs, "Ride")
local gui = SG.GameGui
drop(gui.Panel, "Pull")
drop(gui.Panel, "Kite")
drop(gui, "Dial")
drop(gui, "Slider")
drop(gui.Result.PunchLine, "PopScale")
-- BigButton: the shipped order was PressScale (first, the one the engine applies), then PopScale
local big = gui.BigButton
if big:FindFirstChild("PressScale") == nil then
	local pop = big:FindFirstChild("PopScale")
	if pop then
		pop.Parent = nil
	end
	local press = Instance.new("UIScale")
	press.Name = "PressScale"
	press.Parent = big
	if pop then
		pop.Parent = big
	end
	table.insert(done, "GameGui.BigButton.PressScale restored")
end
for _, holes in { SG.CardGui.Panel.Holes, SG.CardGui.Punch.Holes, SG.SatchelGui.Satchel.Pages.RibbonsPage.FairCard.Holes } do
	drop(holes, "Hole4")
	for i = 1, 3 do
		local hole = holes:FindFirstChild("Hole" .. i)
		if hole then
			for _, a in { "Size3", "Position3", "Size4", "Position4" } do
				hole:SetAttribute(a, nil)
			end
		end
	end
end
drop(SG.CardGui.Panel.Games, "Tile_pull")
drop(SG.CardGui.Panel.Games, "Tile_kite")
for _, n in { "SignGui_pull", "SignGui_kite" } do
	drop(RS.Assets.Ui, n)
end
for _, n in { "PedalTractor", "PullSled", "SledPumpkin", "Kite" } do
	drop(RS.Assets.Games, n)
end
for _, n in { "GustStreaks", "CheerPuff" } do
	drop(RS.Assets.Fx, n)
end
local rail = (_G :: any).XD51Rail
local railLine = if rail then rail.undo() else "rail NOT undone: load ui/v2-d51-01-rail.luau and run _G.XD51Rail.undo()"
return "rolled back: " .. (if #done > 0 then table.concat(done, ", ") else "nothing to remove") .. "\n" .. railLine
