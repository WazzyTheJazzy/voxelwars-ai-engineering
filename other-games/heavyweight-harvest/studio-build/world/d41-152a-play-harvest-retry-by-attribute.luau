-- d41-152a-play-harvest-retry-by-attribute.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel): the FIRST try at standing beside the player's slot 1 after the first Garden_Harvest of the
-- ceremony session had no effect: it looked for the PromptAnchor whose SlotIndex attribute is 1, but the anchors carry no SlotIndex attribute (the slot is the name of their parent, Slot1..Slot5), so it listed
-- "Slot4 slot nil at (-49, 2.5, -72); Slot1 slot nil at (-39, 2.5, -56); ..." and answered "no slot-1 anchor found or no character". Nothing was moved and nothing was sent. d41-152 is the second try.
local RS = game:GetService("ReplicatedStorage")
local lp = game:GetService("Players").LocalPlayer
local patch = workspace.Map.Patches:FindFirstChild("Patch1")
local found
local info = {}
for _, d in patch:GetDescendants() do
	if d.Name == "PromptAnchor" then
		table.insert(info, string.format("%s slot %s at (%.1f, %.1f, %.1f)", d.Parent.Name, tostring(d:GetAttribute("SlotIndex")), d.Position.X, d.Position.Y, d.Position.Z))
		if d:GetAttribute("SlotIndex") == 1 then
			found = d
		end
	end
end
local out = { table.concat(info, "; ") }
local character = lp.Character
if found and character then
	character:PivotTo(CFrame.new(found.Position + Vector3.new(0, 1.5, 2)))
	task.wait(0.5)
	RS.Remotes.Garden_Harvest:FireServer(1)
	table.insert(out, string.format("moved beside slot 1's anchor %s and fired Garden_Harvest at server time %.2f", tostring(found.Position), workspace:GetServerTimeNow()))
else
	table.insert(out, "no slot-1 anchor found or no character")
end
return table.concat(out, "\n")
