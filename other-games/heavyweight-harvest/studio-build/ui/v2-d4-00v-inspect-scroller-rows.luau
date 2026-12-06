-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), read-only chunk 00v (Edit): the row templates inside the four
-- older ScrollingFrames (Seeds, Treats, Index, Stall), two levels deep, so the scrollbar-inset check fills them with real-looking
-- words. Writes nothing.
local SG = game:GetService("StarterGui")
local out = {}
local function u2(u: UDim2): string
	return string.format("{%.4g,%g,%.4g,%g}", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset)
end
local function walk(i: Instance, depth: number)
	local extra = ""
	if i:IsA("TextLabel") or i:IsA("TextButton") then
		local limit = i:FindFirstChildOfClass("UITextSizeConstraint")
		extra = string.format(" scaled=%s %s text=%q", tostring(i.TextScaled), if limit then (limit.MinTextSize .. "-" .. limit.MaxTextSize) else ("ts" .. i.TextSize), i.Text)
	end
	if i:IsA("GuiObject") then
		table.insert(out, string.format("%s%s (%s) P=%s S=%s%s%s", string.rep("  ", depth), i.Name, i.ClassName, u2(i.Position), u2(i.Size), if i.Visible then "" else " HIDDEN", extra))
	end
	if depth < 2 then
		for _, c in i:GetChildren() do walk(c, depth + 1) end
	end
end
walk(SG.SatchelGui.Satchel.Pages.SeedsPage.List.RowTemplate, 0)
walk(SG.SatchelGui.Satchel.Pages.TreatsPage.List.RowTemplate, 0)
walk(SG.SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate, 0)
local seeds = SG.SatchelGui.Satchel.Pages.SeedsPage
for _, c in seeds:GetChildren() do
	if c:IsA("GuiObject") and c.Name ~= "List" then table.insert(out, "SeedsPage sibling " .. c.Name .. " (" .. c.ClassName .. ") S=" .. u2(c.Size) .. (if c.Visible then "" else " HIDDEN")) end
end
return table.concat(out, "\n")
