local TS = game:GetService("TextService")
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local LUCK = "rbxasset://fonts/families/LuckiestGuy.json"
local function bounds(text, family, weight, size, width)
	local p = Instance.new("GetTextBoundsParams")
	p.Text = text
	p.Font = Font.new(family, weight, Enum.FontStyle.Normal)
	p.Size = size
	p.Width = width or 4000
	local ok, v = pcall(function() return TS:GetTextBoundsAsync(p) end)
	return ok and v or Vector2.new(-1, -1)
end
local out = {}
local H, XB = Enum.FontWeight.Heavy, Enum.FontWeight.ExtraBold
for _, t in { "1. Partydude896: 12,345 lbs", "5. Sophisticated_Gardener: 123,456 lbs", "5. Sophisticated_Gardener: 36,260 lbs", "2. Fern: 980 lbs", "Your pumpkin could be here", "This week's heaviest Porcelain Doll", "This week's heaviest fall pumpkin", "Top Prize Pumpkins", "Boosts and passes count in the weekly race" } do
	table.insert(out, string.format("%-44s NH48 %4d  NH40 %4d  LG44 %4d", t, bounds(t, NUNITO, H, 48).X, bounds(t, NUNITO, H, 40).X, bounds(t, LUCK, Enum.FontWeight.Regular, 44).X))
end
for _, t in { "Partydude896's Prize Pumpkin", "Sophisticated_Gardener's Prize Pumpkin", "Prize bed", "Plant it here", "Tended 37 days", "Final weight: 36,260 lbs", "Prize Pumpkin Field", "Prize Pumpkin", "Until Fri 4:00 PM", "Until Fri 12:00 PM", "Until Fri 30 Oct", "Ripe", "Starts in 1:59", "Prize Pumpkin Season", "The Grand Weigh-Off is done", "Every fall variety is back", "Black Futsu · Fri 30 Oct", "Silver at 7,500 lbs", "Champion at 30,000 lbs", "Now · 19:59 left", "12:07 PM", "Fair evenings", "This week", "Show me" } do
	table.insert(out, string.format("%-40s NH14 %4d NH60 %4d  LG14 %4d LG54 %4d  NXB14 %4d", t, bounds(t, NUNITO, H, 14).X, bounds(t, NUNITO, H, 60).X, bounds(t, LUCK, Enum.FontWeight.Regular, 14).X, bounds(t, LUCK, Enum.FontWeight.Regular, 54).X, bounds(t, NUNITO, XB, 14).X))
end
-- wrapping test: owner label at NH 60 in 440 px
local w = bounds("Partydude896's Prize Pumpkin", NUNITO, H, 60, 440)
local w2 = bounds("Sophisticated_Gardener's Prize Pumpkin", NUNITO, H, 60, 440)
table.insert(out, "wrap NH60 in 440: " .. tostring(w) .. " | long " .. tostring(w2))
local cg = pcall(function() local f = Instance.new("ScreenGui") f.Name = "ZZ_Probe" f.Parent = game:GetService("CoreGui") f:Destroy() end)
table.insert(out, "CoreGui parent ok: " .. tostring(cg))
return table.concat(out, "\n")
