assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 3: readable over the brightest drop frame.
-- A text with no glass behind it (the ring's PERFECT / GOOD, the combo, TAP) or on a coloured meter
-- fill (white on cyan is 1.2:1, white on gold 1.4:1, white on a Chrome glow 1:1) gets a NightInk
-- outline: TextStrokeColor3 = Palette.NightInk, TextStrokeTransparency by how exposed it is.
-- Text on a glass pill already holds about 9:1 over a white frame and gets none. Only the two
-- stroke properties change; Text, TextColor3 (written at run time by Hud and Panels), size and
-- font stay as the scripter built them. No button is touched, so the scripts' TextTransparency
-- dimming of buttons keeps working.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local NIGHT_INK = Color3.fromHex(Content.Palette.NightInk)

local EXPOSED = 0.15 -- over the 3D scene with nothing behind it
local HINT = 0.3 -- TAP inside the ring (it fades with TextTransparency, so keep it soft)
local ON_FILL = 0.35 -- on a coloured meter fill
local ON_ICON = 0.25 -- the gold check over a gear icon

local TARGETS = {
	{ "DropGui.Hud.BeatRing.JudgeLabel", EXPOSED },
	{ "DropGui.Hud.BeatRing.ComboLabel.Value", EXPOSED },
	{ "DropGui.Hud.BeatRing.ComboLabel.Word", EXPOSED },
	{ "DropGui.Hud.BeatRing.TapHint", HINT },
	{ "DropGui.Hud.HypeMeter.HypeLabel", ON_FILL },
	{ "DropGui.Hud.HypeMeter.DropTag", ON_FILL },
	{ "DropGui.Hud.CrowdMeter.CrowdLabel", ON_FILL },
	{ "DropGui.Hud.SongBar.SongLabel", ON_FILL },
	{ "DropGui.Hud.TugBar.YouLabel", ON_FILL },
	{ "DropGui.Hud.TugBar.VoltLabel", ON_FILL },
	{ "DropGui.VenuePanel.FansBar.FansLabel", ON_FILL },
	{ "DropGui.VenuePanel.GearChecklist.RowTemplate.CheckLabel", ON_ICON },
}

local function resolve(path: string): Instance
	local current: Instance = StarterGui
	for name in string.gmatch(path, "[^%.]+") do
		local child = current:FindFirstChild(name)
		assert(child, "missing " .. path .. " at " .. name)
		current = child
	end
	return current
end

local out = {}
for _, row in TARGETS do
	local label = resolve(row[1])
	assert(label:IsA("TextLabel"), row[1] .. " is not a TextLabel")
	label.TextStrokeColor3 = NIGHT_INK
	label.TextStrokeTransparency = row[2]
end
-- Read back.
for _, row in TARGETS do
	local label = resolve(row[1]) :: TextLabel
	table.insert(out, string.format("%s stroke=%s/%g text=%q", row[1]:gsub("^DropGui%.", ""), label.TextStrokeColor3:ToHex(), label.TextStrokeTransparency, label.Text))
end
return table.concat(out, "\n")
