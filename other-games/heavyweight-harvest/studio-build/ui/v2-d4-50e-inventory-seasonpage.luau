-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50e (Edit): SatchelGui.Satchel.Pages.SeasonPage, every
-- section in full. Race rows 2..10 and Evening 2..3 are compared with row 1 / evening 1 by a one-line signature instead of printed.
local inv = _G.UiInv
local SG = game:GetService("StarterGui")
local page = SG.SatchelGui.Satchel.Pages.SeasonPage
local out = {}
table.insert(out, inv.desc(page))
for _, c in page:GetChildren() do
	if c:IsA("GuiObject") then
		local skip = false
		local row = string.match(c.Name, "^Row(%d+)$")
		if c.Name == "WeekRace" or c.Name == "PrizeRace" then
			table.insert(out, "  " .. inv.desc(c))
			for _, r in c:GetChildren() do
				local n = tonumber(string.match(r.Name, "^Row(%d+)$"))
				if n == nil or n == 1 then
					inv.walk(r, 2, 5, out)
				else
					-- compare with Row1 by signature (descendant lines with the row's own name stripped)
					local a, b = {}, {}
					inv.walk(c.Row1, 0, 5, a)
					inv.walk(r, 0, 5, b)
					local same = #a == #b
					if same then for i = 2, #a do if a[i] ~= b[i] then same = false table.insert(out, "    DIFF " .. r.Name .. ": " .. b[i] .. "   vs Row1: " .. a[i]) break end end end
					if n == 10 or not same then table.insert(out, string.format("    %s: %s Row1 (%d lines)", r.Name, if same then "identical to" else "DIFFERENT from", #b)) end
				end
			end
		elseif c.Name == "Evenings" then
			table.insert(out, "  " .. inv.desc(c))
			for _, r in c:GetChildren() do
				if r.Name == "Evening1" or not string.match(r.Name, "^Evening%d$") then
					inv.walk(r, 2, 5, out)
				else
					local a, b = {}, {}
					inv.walk(c.Evening1, 0, 5, a)
					inv.walk(r, 0, 5, b)
					local same = #a == #b
					if same then for i = 2, #a do if a[i] ~= b[i] then same = false break end end end
					table.insert(out, string.format("    %s: %s Evening1 (%d lines)", r.Name, if same then "identical to" else "DIFFERENT from", #b))
				end
			end
		else
			inv.walk(c, 1, 5, out)
		end
	else
		table.insert(out, "  " .. inv.desc(c))
	end
end
return table.concat(out, "\n")
