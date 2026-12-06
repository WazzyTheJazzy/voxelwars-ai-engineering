-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): read-only for the place. Measures the 4.1 words in
-- their fonts and sizes (TextBounds of labels in a CoreGui ScreenGui that is not saved and not replicated, destroyed at
-- the end), so the layout and the copy limits are measured, not guessed. Returns one line per sample: width x height.
local CoreGui = game:GetService("CoreGui")
local old = CoreGui:FindFirstChild("ZZ_D41Measure")
if old then old:Destroy() end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41Measure"
root.Parent = CoreGui
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local fonts = {
	Luckiest = Font.fromEnum(Enum.Font.LuckiestGuy),
	Heavy = Font.new(NUNITO, Enum.FontWeight.Heavy),
	ExtraBold = Font.new(NUNITO, Enum.FontWeight.ExtraBold),
	Bold = Font.new(NUNITO, Enum.FontWeight.Bold),
}
type Sample = { group: string, font: string, size: number, width: number, text: string, label: TextLabel? }
local samples: { Sample } = {}
local function add(group: string, font: string, size: number, width: number, texts: { string })
	for _, t in texts do table.insert(samples, { group = group, font = font, size = size, width = width, text = t }) end
end
local names = { "Lantern Night now", "Grand Weigh-Off today", "Halloween weekend", "Prize Pumpkin Season",
	"Grand Weigh-Off results", "Lantern Nights", "Thanks for the season!", "Porcelain Doll week", "Fall varieties are back",
	"Fair evenings", "The Weigh-Off", "Grow a giant", "Harvest Moon now" }
local whens = { "More Jack-o'-Lantern pumpkins", "At 12:00 PM", "Lantern Night every other hour", "Opens Fri 23 Oct, 12:00 PM",
	"Medals for every grower", "Halloween week", "From Mon 26 Oct", "Grand Weigh-Off in 30 days", "Grand Weigh-Off tomorrow",
	"Your giant stays on show", "Until Fri 30 Oct", "Next: Lantern Night, 12:07 PM", "Every 10 minutes", "In your own patch" }
local leads = { "The sky changes, and so do the pumpkins. Weigh one!", "Every Prize Pumpkin is weighed. Medals for every grower.",
	"Lantern-faced giants glow at the Prize Pumpkin Field.", "Grow one free giant all autumn.",
	"See every final weight at the Prize Pumpkin Field.", "Pick a lantern face for your Prize Pumpkin.",
	"Tend your free giant once a day at the Prize Pumpkin Field.", "The weigh-off goes on every 10 minutes.",
	"New at the stall, with a race for the heaviest.", "This week's race: the heaviest fall pumpkin.",
	"A fair evening every hour, each with its own look.", "Weigh your heaviest pumpkin. The top 3 win rosettes.",
	"Plant, water and weigh it on the fair's stage." }
add("headline", "Luckiest", 24, 1000, names)
add("rowname17xb", "ExtraBold", 17, 1000, names)
add("rowname16h", "Heavy", 16, 1000, names)
add("when15b", "Bold", 15, 1000, whens)
add("when14b", "Bold", 14, 1000, whens)
add("chip15h", "Heavy", 15, 1000, whens)
add("lead16h@330", "Heavy", 16, 330, leads)
add("lead16h@300", "Heavy", 16, 300, leads)
add("heading18", "Luckiest", 18, 1000, { "Today at the fair · Fri 23 Oct", "Today at the fair · Wed 25 Nov", "Today at the fair" })
add("owner76@440", "Heavy", 76, 440, { "Rosie's Prize Pumpkin", "Mabel's Prize Pumpkin", "Pip's Prize Pumpkin", "Prize Pumpkin", "Rosie's Prize", "Mabel's" })
add("owner64@440", "Heavy", 64, 440, { "Rosie's Prize Pumpkin", "Mabel's Prize Pumpkin" })
add("owner60@440", "Heavy", 60, 440, { "Rosie's Prize Pumpkin", "Mabel's Prize Pumpkin" })
add("mark", "ExtraBold", 32, 1000, { "Fair grower" })
add("mark", "ExtraBold", 28, 1000, { "Fair grower" })
add("days44", "ExtraBold", 44, 1000, { "Tended 7 days · Bronze", "Tended 34 days · Champion", "Final weight: 35,880 lbs", "Tended 1 day" })
add("days40", "ExtraBold", 40, 1000, { "Tended 34 days · Champion", "Final weight: 35,880 lbs" })
add("say16h@232", "Heavy", 16, 232, { "We growers aren't on the boards. They're yours!", "Three hours after a tend, it can take another!",
	"Every grower gets a medal at the Grand Weigh-Off.", "My Cinderella's 350 lbs. Beat me fair and square!",
	"Have a look at the race boards on the field path.", "Forty autumns growing giants. Still a thrill!" })
add("badge16h", "Heavy", 16, 1000, { "Hattie Marrow", "Pip Furrow", "Mabel" })
add("role14b", "Bold", 14, 1000, { "Fair grower", "Seed stall", "Fair host" })
add("splash40", "Luckiest", 40, 1000, { "Giant Pumpkin Weigh-Off" })
add("splash36", "Luckiest", 36, 1000, { "Giant Pumpkin Weigh-Off" })
add("status16h", "Heavy", 16, 1000, { "Loading the fair", "Almost there" })
add("status14h", "Heavy", 14, 1000, { "Loading the fair", "Almost there", "Ready" })
add("plain22", "Luckiest", 22, 1000, { "Almost there…", "Almost there..." })
add("skip20", "Luckiest", 20, 1000, { "Skip" })
add("trolley", "Heavy", 30, 1000, { "Back for the bell" })
for i, s in samples do
	local l = Instance.new("TextLabel")
	l.Name = "S" .. i
	l.FontFace = fonts[s.font]
	l.TextSize = s.size
	l.TextWrapped = true
	l.Size = UDim2.fromOffset(s.width, 600)
	l.Position = UDim2.fromOffset(0, 0)
	l.BackgroundTransparency = 1
	l.Text = s.text
	l.Parent = root
	s.label = l
end
task.wait()
task.wait()
task.wait()
local out = {}
for _, s in samples do
	local l = s.label :: TextLabel
	table.insert(out, string.format("%-12s %-9s %3d @%4d  %6.1f x %5.1f  %q", s.group, s.font, s.size, s.width, l.TextBounds.X, l.TextBounds.Y, s.text))
end
root:Destroy()
return table.concat(out, "\n")
