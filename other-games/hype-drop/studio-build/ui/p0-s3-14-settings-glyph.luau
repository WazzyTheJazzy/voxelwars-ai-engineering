assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP, luau-scripter fix round 3 (cycle 2, bug list #7), chunk 14: the Settings button shows
-- Content.Copy.ButtonSettings, now U+2261 "≡". The old U+2699 gear (with or without U+FE0F) drew
-- as a fixed grey emoji that TextColor3 cannot tint (about 1.9:1 over a bright frame); the
-- 2026-10-26 glyph capture showed U+2261 drawn and tinted in Sarpanch Bold, while U+26ED and U+2630
-- drew nothing. Only SettingsButton.Text changes; run after chunk 2 (which sets the same text from
-- the same Copy key on a rebuild). Idempotent.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- A fresh require (the Edit VM caches a module required before an edit).
local copy = ReplicatedStorage.Shared.Config.Content:Clone()
local ok, Content = pcall(require, copy)
copy:Destroy()
assert(ok, Content)
local text = Content.Copy.ButtonSettings
assert(type(text) == "string", "Content.Copy.ButtonSettings is missing")

local button = StarterGui.DropGui.Hud:FindFirstChild("SettingsButton")
assert(button and button:IsA("TextButton"), "DropGui.Hud.SettingsButton is missing")
button.Text = text
return string.format("SettingsButton.Text = %q (%d bytes)", button.Text, #button.Text)
