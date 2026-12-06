-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): the world templates' text check (read-only for the
-- place). Clones in CoreGui (not saved, not replicated, destroyed at the end), adorned to real parts so they lay out:
-- FolkBadge with every name and role, FolkSay with each of the handoff's 48 final lines (one line on the card must take at
-- most two lines: TextBounds.Y <= 32 and TextFits), GrowerSign with all six growers' owner lines and the longest days
-- lines, TrolleyCard with its words. It also checks the 50-character rule on every line and lists the longest.
local CoreGui = game:GetService("CoreGui")
local RS = game:GetService("ReplicatedStorage")
local old = CoreGui:FindFirstChild("ZZ_D41Measure")
if old then
	old:Destroy()
end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41Measure"
root.Parent = CoreGui
local LINES: { { string } } = {
	{ "RosieHello", "Morning! My giant's drinking well today." },
	{ "RosieWait", "The field opens soon. I can't wait!" },
	{ "RosieTip1", "Tend it once a day. It grows more every day!" },
	{ "RosieTip2", "Missed a day? It still grows a little." },
	{ "RosieTip3", "Up to four tends a day, three hours apart!" },
	{ "RosieTip4", "We growers aren't on the boards. They're yours!" },
	{ "RosieTip5", "Pick a lantern face for your giant this week!" },
	{ "RosieBest", "Ooh, that's your best one yet!" },
	{ "BertHello", "Ah, hello. Lovely weather for pumpkins." },
	{ "BertWait", "Field's not open yet. Soon, though." },
	{ "BertTip1", "I tend mine once a day. Slow and steady." },
	{ "BertTip2", "I rest on Sundays. It still grows a little!" },
	{ "BertTip3", "The weigh-off's every ten minutes. Good fun!" },
	{ "BertTip4", "Every grower gets a medal at the Grand Weigh-Off." },
	{ "BertTip5", "Have a look at the race boards on the field path." },
	{ "BertBest", "Now that's a fine pumpkin." },
	{ "MabelHello", "Forty autumns growing giants. Still a thrill!" },
	{ "MabelTip1", "My Jarrahdale's 900 lbs. Think you can beat it?" },
	{ "MabelTip2", "Four tends a day. That's my secret." },
	{ "MabelTip3", "Big pumpkins need patience. And water." },
	{ "MabelTip4", "Each new ribbon brings bonus coins, dear." },
	{ "MabelBest", "Now that's a pumpkin!" },
	{ "MabelBeaten", "Well grown! You beat my Jarrahdale." },
	{ "TheoHello", "Did you see the scale? I measure everything!" },
	{ "TheoTip1", "Every watering adds pounds. I keep a chart!" },
	{ "TheoTip2", "Golden Hour means more Golden pumpkins!" },
	{ "TheoTip3", "My Cinderella's 350 lbs. Beat me fair and square!" },
	{ "TheoTip4", "Heavier pumpkins sell for more coins!" },
	{ "TheoBest", "A personal best! I saw it on the scale!" },
	{ "TheoBeaten", "Whoa, you beat my Cinderella! Well grown!" },
	{ "FernHello", "Shh, my pumpkins are napping. Hello!" },
	{ "FernTip1", "I sing to my Sugar Pies every morning." },
	{ "FernTip2", "Moon seeds grow while you're away!" },
	{ "FernTip3", "Small pumpkins are sweet. Big ones win, though!" },
	{ "FernTip4", "My Sugar Pie is 120 lbs. Isn't she lovely?" },
	{ "FernBest", "Lovely! What a beauty." },
	{ "FernBeaten", "Oh, well done! You beat my Sugar Pie." },
	{ "FamilyHello1", "Lovely day for the fair!" },
	{ "FamilyGather", "Here comes the weigh-off!" },
	{ "FamilyHello2", "Have you seen the giants on the stage?" },
	{ "FamilyGolden", "What a golden evening!" },
	{ "FamilyLantern", "Look at all the lantern faces!" },
	{ "FamilyHello3", "Those Prize Pumpkins are huge this year!" },
	{ "FamilyHello4", "We come for the weigh-off every time." },
	{ "KidHello", "Pumpkins! Pumpkins everywhere!" },
	{ "BoardHello", "I check the Records Board every day." },
	{ "BoardTip1", "Your name could go up here one day!" },
	{ "BoardTip2", "The heaviest pumpkins end up on this board!" },
}
local out: { string } = {}
local issues = 0
local function note(ok: boolean, text: string)
	if not ok then
		issues += 1
	end
	if not ok then
		table.insert(out, "  FAIL " .. text)
	end
end
local head = workspace.Map.Hub.People.Fairgoer2:FindFirstChild("Head") :: BasePart
-- FolkSay: one clone per line
local says = {}
for _, entry in LINES do
	note(utf8.len(entry[2]) <= 50, string.format("%s is %d characters", entry[1], utf8.len(entry[2]) or -1))
	local s = RS.Assets.Ui.FolkSay:Clone()
	s.Enabled = true
	s.Adornee = head
	s.Card.Label.Text = entry[2]
	s.Parent = root
	table.insert(says, { key = entry[1], gui = s })
end
-- FolkBadge
local badges = {}
for _, pair in { { "Hattie Marrow", "Fair host" }, { "Pip Furrow", "Seed stall" }, { "Fern", "Fair grower" }, { "Theo", "Fair grower" },
	{ "Mabel", "Fair grower" }, { "Rosie", "Fair grower" }, { "Bert", "Fair grower" } } do
	local b = RS.Assets.Ui.FolkBadge:Clone()
	b.Adornee = head
	b.Plate.NameLabel.Text = pair[1]
	b.Plate.Role.Text = pair[2]
	b.Parent = root
	table.insert(badges, b)
end
-- GrowerSign
local signs = {}
local sign = workspace.Map.FestivalField.PrizeBeds.Bed4.BedSign
for _, owner in { "Pip", "Fern", "Theo", "Rosie", "Bert", "Mabel" } do
	for _, days in { "Tended 36 days · Champion", "Final weight: 35,880 lbs", "Tended 1 day" } do
		local g = RS.Assets.Ui.GrowerSign:Clone()
		g.Adornee = sign
		g.Panel.OwnerLabel.Text = owner .. "'s Prize Pumpkin"
		g.Panel.GrowerMark.Text = "Fair grower"
		g.Panel.DaysLabel.Text = days
		g.Parent = root
		table.insert(signs, g)
	end
end
local trolley = RS.Assets.Ui.TrolleyCard:Clone()
trolley.Enabled = true
trolley.Adornee = workspace.Map.Hub.GrowerTrolleys.Trolley1.Cart
trolley.Card.Label.Text = "Back for the bell"
trolley.Parent = root
task.wait()
task.wait()
task.wait()
local tallest, widest = 0, 0
for _, e in says do
	local l = e.gui.Card.Label :: TextLabel
	tallest = math.max(tallest, l.TextBounds.Y)
	widest = math.max(widest, l.TextBounds.X)
	note(l.TextFits and l.TextBounds.Y <= 32.5, string.format("FolkSay %s: %d x %d, fits %s", e.key, l.TextBounds.X, l.TextBounds.Y, tostring(l.TextFits)))
end
table.insert(out, string.format("FolkSay: %d lines, every one two lines or fewer: text up to %d x %d px in the 236 px column; card %s", #says,
	widest, tallest, tostring(says[1].gui.Card.AbsoluteSize)))
for _, b in badges do
	local n, r = b.Plate.NameLabel :: TextLabel, b.Plate.Role :: TextLabel
	note(n.TextFits and r.TextFits, string.format("FolkBadge %q / %q: %d and %d px of %d", n.Text, r.Text, n.TextBounds.X, r.TextBounds.X, n.AbsoluteSize.X))
end
table.insert(out, string.format("FolkBadge: 7 name/role pairs checked; plate %s", tostring(badges[1].Plate.AbsoluteSize)))
local worstOwner = 0
for _, g in signs do
	local o, m, d = g.Panel.OwnerLabel :: TextLabel, g.Panel.GrowerMark :: TextLabel, g.Panel.DaysLabel :: TextLabel
	worstOwner = math.max(worstOwner, o.TextBounds.X)
	note(o.TextFits and m.TextFits and d.TextFits, string.format("GrowerSign %q / %q: owner %d of %d, days %d of %d", o.Text, d.Text, o.TextBounds.X, o.AbsoluteSize.X, d.TextBounds.X, d.AbsoluteSize.X))
end
table.insert(out, string.format("GrowerSign: 18 owner/days pairs checked; widest owner %d px of %d; canvas %s", worstOwner,
	signs[1].Panel.OwnerLabel.AbsoluteSize.X, tostring(signs[1].AbsoluteSize)))
local tl = trolley.Card.Label :: TextLabel
note(tl.TextFits, string.format("TrolleyCard label %d x %d in %d x %d", tl.TextBounds.X, tl.TextBounds.Y, tl.AbsoluteSize.X, tl.AbsoluteSize.Y))
table.insert(out, string.format("TrolleyCard: %q %d x %d in %d x %d (canvas %s)", tl.Text, tl.TextBounds.X, tl.TextBounds.Y, tl.AbsoluteSize.X, tl.AbsoluteSize.Y, tostring(trolley.AbsoluteSize)))
root:Destroy()
table.insert(out, 1, string.format("v2-d41-98c-world-text-check: %d problem(s)", issues))
return table.concat(out, "\n")
