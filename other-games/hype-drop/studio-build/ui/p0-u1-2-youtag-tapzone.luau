assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 2: the two fixes outside the glass style.
-- 1. StarterGui.YouTag.YouLabel (review item #11, luau-reviewer-2-client-core.md issue #2): a TextScaled
--    label in a BillboardGui can render blank (luau-notes, TextScaled traps), so it gets TextScaled
--    false, TextWrapped false (TextWrapped false would turn TextScaled off anyway) and a fixed
--    TextSize that fits the 72x30 Offset billboard. YouTag keeps its Offset size: a world tag keeps
--    one pixel size at every distance.
-- 2. StarterGui.TapGui.TapZone: the beat pad has no text and no look, but its empty Text still
--    carried the engine's default font at 8 px. It gets the label font at the 14 px floor so no
--    default font and no sub-14 text is left in the tree. Nothing it shows changes.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- A fresh require (the Edit VM caches a module required before an edit).
local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Ui = fresh(ReplicatedStorage.Shared.Config.Balance).Ui

local YOU_TEXT_SIZE = 20 -- fits the 72x30 billboard: "YOU" is about 31x20 px at this size
local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)

local youLabel = StarterGui.YouTag.YouLabel
youLabel.TextScaled = false
youLabel.TextWrapped = false
youLabel.TextSize = YOU_TEXT_SIZE

local tapZone = StarterGui.TapGui.TapZone
tapZone.FontFace = LABELS
tapZone.TextSize = Ui.MinTextPx

-- Read back from the instances.
local out = {}
table.insert(out, string.format("YouLabel TextScaled=%s TextWrapped=%s TextSize=%d Text=%q size=%s", tostring(youLabel.TextScaled), tostring(youLabel.TextWrapped), youLabel.TextSize, youLabel.Text, tostring(youLabel.Parent.Size)))
table.insert(out, string.format("TapZone Font=%s TextSize=%d Text=%q Active=%s", tostring(tapZone.FontFace.Family), tapZone.TextSize, tapZone.Text, tostring(tapZone.Active)))
return table.concat(out, "\n")
