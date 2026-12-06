-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): the read-only verify of everything this run built,
-- against the handoff (reports/v2/143). It checks: every Name the handoff gives exists as a direct-child chain; the two
-- ScreenGuis' properties; ship state (every label a script writes is empty; every piece a script shows is hidden; the
-- authored words are the handoff's); PortraitKey on every portrait ImageLabel; no TextScaled under ReplicatedFirst and
-- the world templates (A6; the bubble's TalkButton follows the bubble's own TextScaled rule); text 14 px or more; no
-- TextBox; no default font; one modifier per type per element; no child named like a property of its parent (the
-- row.Name trap); no CollectionService tag on any new instance; StarterGui holds no preview copy; no capture rig is left
-- in CoreGui; and it counts the instances per tree.
local RF = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local SG = game:GetService("StarterGui")
local CS = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local out: { string } = {}
local problems = 0
local checked = 0
local function check(ok: boolean, what: string)
	checked += 1
	if not ok then
		problems += 1
		table.insert(out, "  FAIL " .. what)
	end
end
local function at(root: Instance?, path: string): Instance?
	local cur = root
	for part in string.gmatch(path, "[^%.]+") do
		cur = if cur then cur:FindFirstChild(part) else nil
	end
	return cur
end
local backdrop = RF:FindFirstChild("LoadingBackdrop")
local gui = RF:FindFirstChild("LoadingGui")
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
local buttons = at(SG, "ActionGui.Bubble.Buttons")
local trees: { [string]: Instance? } = {
	LoadingBackdrop = backdrop,
	LoadingGui = gui,
	FolkBadge = ui and ui:FindFirstChild("FolkBadge"),
	FolkSay = ui and ui:FindFirstChild("FolkSay"),
	GrowerSign = ui and ui:FindFirstChild("GrowerSign"),
	TrolleyCard = ui and ui:FindFirstChild("TrolleyCard"),
	TalkButton = buttons and buttons:FindFirstChild("TalkButton"),
}
for name, tree in trees do
	check(tree ~= nil, "exists: " .. name)
end
-- 1. Names (the handoff's paths)
local NAMES: { [string]: { string } } = {
	LoadingBackdrop = { "Fill", "Fill.Gradient", "Bunting", "Bunting.Cord", "Bunting.Flags", "Bunting.Flags.Flag01", "Bunting.Flags.Flag32" },
	LoadingGui = { "Splash", "Splash.Emblem", "Splash.Title", "Splash.Status", "Programme", "Programme.Bounds", "Programme.Fit",
		"Programme.Lead", "Programme.Lead.Picture", "Programme.Lead.PictureNext", "Programme.Lead.Glyph", "Programme.Lead.Scrim",
		"Programme.Lead.Chip", "Programme.Lead.Headline", "Programme.Lead.Line", "Programme.Lead.Dots", "Programme.Lead.Dots.Dot1",
		"Programme.Lead.Dots.Dot5", "Programme.List", "Programme.List.Heading", "Programme.Footer", "Programme.Footer.Progress",
		"Programme.Footer.Progress.Track", "Programme.Footer.Progress.Fill", "Programme.Footer.Progress.Shimmer",
		"Programme.Footer.Status", "Preload", "Preload.Slot01", "Preload.Slot10", "SkipButton", "SkipButton.Label",
		"SkipButton.PressScale", "Plain", "Plain.Label", "Plain.Emblem" },
	FolkBadge = { "Plate", "Plate.NameLabel", "Plate.Role", "Plate.SunHat", "PlateShadow" },
	FolkSay = { "Card", "Card.Label", "Tail", "TailCover", "PopScale" },
	GrowerSign = { "Board", "Panel", "Panel.OwnerLabel", "Panel.GrowerMark", "Panel.SunHat", "Panel.DaysLabel", "PanelShadow" },
	TrolleyCard = { "Card", "Card.Label", "Card.Bell" },
	TalkButton = { "Icon", "Label", "KeyHint", "PressScale", "Disc", "DiscShadow" },
}
for k = 1, 5 do
	for _, child in { "", ".Icon", ".NameLabel", ".When", ".Highlight", ".Highlight.Arrow" } do
		table.insert(NAMES.LoadingGui, "Programme.List.Row" .. k .. child)
	end
end
for tree, paths in NAMES do
	for _, p in paths do
		check(at(trees[tree], p) ~= nil, "name: " .. tree .. "." .. p)
	end
end
-- 2. the ScreenGuis
if backdrop and gui then
	local b, g = backdrop :: ScreenGui, gui :: ScreenGui
	check(b.ResetOnSpawn == false and g.ResetOnSpawn == false, "both ResetOnSpawn false")
	check(b.ScreenInsets == Enum.ScreenInsets.None and b.IgnoreGuiInset == true and b.DisplayOrder == 100, "LoadingBackdrop: ScreenInsets None, IgnoreGuiInset true, DisplayOrder 100")
	check(g.ScreenInsets == Enum.ScreenInsets.CoreUISafeInsets and g.DisplayOrder == 101, "LoadingGui: CoreUISafeInsets, DisplayOrder 101")
	check(g:GetAttribute("Phase") == "Splash", "LoadingGui Phase \"Splash\"")
	for _, d in b:GetDescendants() do
		check(not (d:IsA("ImageLabel") or d:IsA("ImageButton") or d:IsA("TextLabel")), "LoadingBackdrop frames only: " .. d:GetFullName())
	end
end
-- 3. ship state
local AUTHORED: { [string]: string } = {
	["LoadingGui.Splash.Title"] = "Giant Pumpkin Weigh-Off",
	["LoadingGui.Splash.Status"] = "Loading the fair",
	["LoadingGui.Plain.Label"] = "Almost there…",
	["LoadingGui.SkipButton.Label"] = "Skip",
	["TalkButton.Icon"] = utf8.char(0x1F44B),
	["TalkButton.KeyHint"] = "E",
}
local HIDDEN = { "LoadingGui.Programme", "LoadingGui.Plain", "LoadingGui.SkipButton", "LoadingGui.Preload", "LoadingGui.Programme.Lead.Glyph",
	"LoadingGui.Programme.Lead.Dots", "LoadingGui.Programme.Footer.Progress.Shimmer", "FolkBadge.Plate.SunHat", "TalkButton", "TalkButton.KeyHint" }
for k = 1, 5 do
	table.insert(HIDDEN, "LoadingGui.Programme.List.Row" .. k .. ".Highlight")
end
for tree, root in trees do
	if root then
		for _, d in root:GetDescendants() do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				local rel = tree .. "." .. (d:GetFullName():sub(#root:GetFullName() + 2))
				local want = AUTHORED[rel]
				if want then
					check(d.Text == want, string.format("authored %s = %q (is %q)", rel, want, d.Text))
				else
					check(d.Text == "", string.format("ships empty: %s (is %q)", rel, d.Text))
				end
			end
		end
	end
end
for _, rel in HIDDEN do
	local tree, rest = string.match(rel, "^(%w+)%.?(.*)$")
	local inst = if rest == "" then trees[tree :: string] else at(trees[tree :: string], rest :: string)
	check(inst ~= nil and inst:IsA("GuiObject") and not inst.Visible, "ships hidden: " .. rel)
end
check(gui ~= nil and (gui :: any).Splash.Visible == true, "Splash ships visible")
check(trees.FolkSay ~= nil and (trees.FolkSay :: any).Enabled == false, "FolkSay ships Enabled false")
check(trees.TrolleyCard ~= nil and (trees.TrolleyCard :: any).Enabled == false, "TrolleyCard ships Enabled false")
-- 4. pictures
local portraits = 0
for _, root in trees do
	if root then
		for _, d in root:GetDescendants() do
			if d:IsA("ImageLabel") and d.Parent and d.Parent.Name ~= "Preload" then
				portraits += 1
				check(type(d:GetAttribute("PortraitKey")) == "string", "PortraitKey on " .. d:GetFullName())
				if d.Name ~= "Bell" then
					check(d.Image == "", "dynamic picture ships Image \"\": " .. d:GetFullName())
				end
			end
		end
	end
end
-- 5-9. text rules, modifiers, names
local textCount, textBoxes = 0, 0
for tree, root in trees do
	if root then
		for _, d in root:GetDescendants() do
			if d:IsA("TextBox") then
				textBoxes += 1
			end
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				textCount += 1
				check(d.Font ~= Enum.Font.SourceSans and d.Font ~= Enum.Font.Legacy, "no default font: " .. d:GetFullName())
				if tree ~= "TalkButton" then
					check(not d.TextScaled, "fixed TextSize (A6): " .. d:GetFullName())
					check(d.TextSize >= 14, string.format("text 14 px or more: %s (%d)", d:GetFullName(), d.TextSize))
				end
			end
			local counts: { [string]: number } = {}
			for _, c in d:GetChildren() do
				if c:IsA("UIBase") then
					counts[c.ClassName] = (counts[c.ClassName] or 0) + 1
				end
				-- dotted access must reach the child: a property, a method or a same-named sibling would shadow it
				local ok, got = pcall(function()
					return (d :: any)[c.Name]
				end)
				check(ok and got == c, "dotted access reaches " .. c:GetFullName())
			end
			for cls, n in counts do
				check(n <= 1, string.format("one %s per element: %s has %d", cls, d:GetFullName(), n))
			end
			check(#CS:GetTags(d) == 0, "no tag: " .. d:GetFullName())
		end
		check(#CS:GetTags(root) == 0, "no tag: " .. root:GetFullName())
	end
end
check(textBoxes == 0, "no TextBox")
-- 10. no previews left
for _, c in SG:GetChildren() do
	check(not string.find(c.Name, "^ZZ_") and c.Name ~= "LoadingGui" and c.Name ~= "LoadingBackdrop", "StarterGui holds no preview copy: " .. c.Name)
end
for _, name in { "ZZ_D41Capture", "ZZ_D41MobileCheck", "ZZ_D41Measure" } do
	check(CoreGui:FindFirstChild(name) == nil, "no rig left in CoreGui: " .. name)
end
-- counts
local counts = {}
for name, root in trees do
	table.insert(counts, string.format("%s %d", name, if root then #root:GetDescendants() + 1 else 0))
end
table.sort(counts)
table.insert(out, 1, string.format("v2-d41-99-verify: %d checked, %d problem(s); %d text labels, %d pictures, %d TextBoxes; instances: %s",
	checked, problems, textCount, portraits, textBoxes, table.concat(counts, ", ")))
return table.concat(out, "\n")
