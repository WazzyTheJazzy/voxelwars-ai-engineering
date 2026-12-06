local TS = game:GetService("TextService")
local out = {}
local function lg(text, size)
	return TS:GetTextSize(text, size, Enum.Font.LuckiestGuy, Vector2.new(2000, 200))
end
local function bounds(text, family, weight, size)
	local p = Instance.new("GetTextBoundsParams")
	p.Text = text
	p.Font = Font.new(family, weight, Enum.FontStyle.Normal)
	p.Size = size
	p.Width = 2000
	local ok, v = pcall(function() return TS:GetTextBoundsAsync(p) end)
	return ok and v or Vector2.new(-1, -1)
end
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local LUCK = "rbxasset://fonts/families/LuckiestGuy.json"
for _, t in { "Seeds", "Index", "Treats", "Gift", "Ribbons", "Season", "Weigh-off in 10:00", "Weigh-off in 9:59", "Weigh-off now!", "Weigh-off soon!", "Next weigh-off", "In the weigh-off", "1st so far", "Tended today", "Lantern face", "Tend", "Plant", "Pick a lantern face", "Golden Hour", "Harvest Moon", "Lantern Night", "First Frost", "12:34 left", "19:59 left", "in 1:59", "New this week", "New", "Your Prize Pumpkin!", "Bronze medal reached!", "Champion medal reached!", "Day 37 · 36,260 lbs" } do
	local a = lg(t, 14)
	local b = bounds(t, LUCK, Enum.FontWeight.Regular, 14)
	local c = bounds(t, NUNITO, Enum.FontWeight.Heavy, 14)
	table.insert(out, string.format("%-26s LG14 %3d (async %3d)  NunitoHeavy14 %3d", t, a.X, b.X, c.X))
end
for _, t in { "Next tend in 23h 59m", "Next tend in 2h 40m", "2 of 4 today", "Tend it once a day · Grand Weigh-Off Sat 28 Nov", "Tend daily · Grand Weigh-Off Sat 28 Nov", "Until Fri 30 Oct", "Until Fri 30 Oct, 4:00 PM", "More Moonlit pumpkins", "More Jack-o'-Lantern pumpkins", "Ready to tend", "Plant it at the Prize Pumpkin Field", "It waits for you when a patch is free", "Race ends Fri 30 Oct, 4:00 PM", "Your best: 12,345 lbs · #10", "Not in the top 10 yet", "You: 36,260 lbs · #10", "Boosts and passes count in the weekly race", "Grand Weigh-Off · Sat 28 Nov, 1:00 PM", "44 days to go", "36,260 lbs · Champion medal · +36,260 coins", "Partydude896", "Sophisticated_Gardener", "123,456 lbs", "Tended 37 days" } do
	local c = bounds(t, NUNITO, Enum.FontWeight.Heavy, 14)
	local e = bounds(t, NUNITO, Enum.FontWeight.ExtraBold, 14)
	table.insert(out, string.format("%-46s NunitoHeavy14 %3d  ExtraBold14 %3d  LG14 %3d", t, c.X, e.X, lg(t, 14).X))
end
return table.concat(out, "\n")
