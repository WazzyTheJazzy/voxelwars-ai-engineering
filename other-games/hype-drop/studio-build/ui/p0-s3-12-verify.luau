assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI check (read-only): the UI Brief rules on the built tree.
-- Returns "ok" plus counts, or every failing path. Checks: the named elements exist with the right
-- class; no TextBox; every GuiButton has a UISizeConstraint with MinSize >= Ui.MinTargetPx; every
-- TextLabel and TextButton has a UITextSizeConstraint with MinTextSize >= Ui.MinTextPx; no GuiObject
-- in TapGui or DropGui uses Offset sizing; minute one shows only HypeMeter, GoalChip and BeatRing
-- among the Hud's children; every panel and RowTemplate starts hidden; the YouTag is disabled.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Ui = fresh(ReplicatedStorage.Shared.Config.Balance).Ui

local fails = {}
local function fail(message)
	table.insert(fails, message)
end
local function find(path, className)
	local current = StarterGui
	for name in string.gmatch(path, "[^%.]+") do
		current = current and current:FindFirstChild(name)
	end
	if current == nil then
		fail("missing " .. path)
	elseif className and not current:IsA(className) then
		fail(path .. " is " .. current.ClassName .. ", expected " .. className)
	end
	return current
end

local REQUIRED = {
	{ "TapGui", "ScreenGui" },
	{ "TapGui.TapZone", "TextButton" },
	{ "TapGui.CameraFade", "Frame" },
	{ "YouTag", "BillboardGui" },
	{ "YouTag.YouLabel", "TextLabel" },
	{ "DropGui", "ScreenGui" },
	{ "DropGui.Hud", "Frame" },
	{ "DropGui.Hud.HypeMeter.Fill", "Frame" },
	{ "DropGui.Hud.HypeMeter.HypeLabel", "TextLabel" },
	{ "DropGui.Hud.HypeMeter.DropTag", "TextLabel" },
	{ "DropGui.Hud.CrowdMeter.Fill", "Frame" },
	{ "DropGui.Hud.CrowdMeter.CrowdLabel", "TextLabel" },
	{ "DropGui.Hud.GoalChip", "TextButton" },
	{ "DropGui.Hud.GoalChip.Icon", "ViewportFrame" },
	{ "DropGui.Hud.GoalChip.IconGlyph", "TextLabel" },
	{ "DropGui.Hud.GoalChip.GoalTitle", "TextLabel" },
	{ "DropGui.Hud.GoalChip.GoalProgress", "TextLabel" },
	{ "DropGui.Hud.Counters.CheersLabel", "TextLabel" },
	{ "DropGui.Hud.Counters.FansLabel", "TextLabel" },
	{ "DropGui.Hud.SettingsButton", "TextButton" },
	{ "DropGui.Hud.GearButton", "TextButton" },
	{ "DropGui.Hud.GearButton.Dot", "Frame" },
	{ "DropGui.Hud.LeftColumn.StoreButton", "TextButton" },
	{ "DropGui.Hud.LeftColumn.VenueButton", "TextButton" },
	{ "DropGui.Hud.LeftColumn.StyleButton", "TextButton" },
	{ "DropGui.Hud.BoostBar.HypeShotButton", "TextButton" },
	{ "DropGui.Hud.BoostBar.CrowdPushButton", "TextButton" },
	{ "DropGui.Hud.BeatRing.TargetRing", "Frame" },
	{ "DropGui.Hud.BeatRing.ApproachRing.Ring1", "Frame" },
	{ "DropGui.Hud.BeatRing.ApproachRing.Ring2", "Frame" },
	{ "DropGui.Hud.BeatRing.PatternTicks.Tick1", "Frame" },
	{ "DropGui.Hud.BeatRing.PatternTicks.Tick8", "Frame" },
	{ "DropGui.Hud.BeatRing.TapHint", "TextLabel" },
	{ "DropGui.Hud.BeatRing.JudgeLabel", "TextLabel" },
	{ "DropGui.Hud.BeatRing.ComboLabel.Value", "TextLabel" },
	{ "DropGui.Hud.BeatRing.ComboLabel.Word", "TextLabel" },
	{ "DropGui.Hud.DesktopHint", "TextLabel" },
	{ "DropGui.Hud.HoloTagButton", "TextButton" },
	{ "DropGui.Hud.TugBar.YouFill", "Frame" },
	{ "DropGui.Hud.TugBar.VoltFill", "Frame" },
	{ "DropGui.Hud.TugBar.Knot", "Frame" },
	{ "DropGui.Hud.TugBar.YouLabel", "TextLabel" },
	{ "DropGui.Hud.TugBar.VoltLabel", "TextLabel" },
	{ "DropGui.Hud.SongBar.Fill", "Frame" },
	{ "DropGui.Hud.SongBar.SongLabel", "TextLabel" },
	{ "DropGui.Hud.PayoutCard.CheersLine", "TextLabel" },
	{ "DropGui.Hud.PayoutCard.FansLine", "TextLabel" },
	{ "DropGui.Hud.PayoutCard.PerfectLine", "TextLabel" },
	{ "DropGui.Hud.DropBanner", "TextLabel" },
	{ "DropGui.Hud.HeadlineBanner", "TextLabel" },
	{ "DropGui.Hud.MovingDayCard.CardLabel", "TextLabel" },
	{ "DropGui.Hud.BossResultCard.TitleLabel", "TextLabel" },
	{ "DropGui.Hud.BossResultCard.DetailLabel", "TextLabel" },
	{ "DropGui.Hud.BossResultCard.CloseButton", "TextButton" },
	{ "DropGui.Hud.FanMailCard.MailLabel", "TextLabel" },
	{ "DropGui.Hud.FanMailCard.CloseButton", "TextButton" },
	{ "DropGui.Hud.ToastStack.RowTemplate.ToastLabel", "TextLabel" },
	{ "DropGui.Hud.ShoutBanner.ShoutLabel", "TextLabel" },
	{ "DropGui.GearPanel.Title", "TextLabel" },
	{ "DropGui.GearPanel.CloseButton", "TextButton" },
	{ "DropGui.GearPanel.List", "ScrollingFrame" },
	{ "DropGui.GearPanel.List.RowTemplate.Icon", "ViewportFrame" },
	{ "DropGui.GearPanel.List.RowTemplate.NameLabel", "TextLabel" },
	{ "DropGui.GearPanel.List.RowTemplate.LevelLabel", "TextLabel" },
	{ "DropGui.GearPanel.List.RowTemplate.LevelBar.Fill", "Frame" },
	{ "DropGui.GearPanel.List.RowTemplate.EffectLabel", "TextLabel" },
	{ "DropGui.GearPanel.List.RowTemplate.CostLabel", "TextLabel" },
	{ "DropGui.GearPanel.List.RowTemplate.BuyButton", "TextButton" },
	{ "DropGui.GearPanel.List.RowTemplate.StatusLabel", "TextLabel" },
	{ "DropGui.VenuePanel.CloseButton", "TextButton" },
	{ "DropGui.VenuePanel.CurrentLabel", "TextLabel" },
	{ "DropGui.VenuePanel.NextLabel", "TextLabel" },
	{ "DropGui.VenuePanel.FansBar.Fill", "Frame" },
	{ "DropGui.VenuePanel.FansBar.FansLabel", "TextLabel" },
	{ "DropGui.VenuePanel.GearChecklist.RowTemplate.Icon", "ViewportFrame" },
	{ "DropGui.VenuePanel.GearChecklist.RowTemplate.CheckLabel", "TextLabel" },
	{ "DropGui.VenuePanel.UnlockList.RowTemplate", "TextLabel" },
	{ "DropGui.VenuePanel.KeepNote", "TextLabel" },
	{ "DropGui.VenuePanel.BookButton", "TextButton" },
	{ "DropGui.StylePanel.CloseButton", "TextButton" },
	{ "DropGui.StylePanel.List.RowTemplate.Swatch", "Frame" },
	{ "DropGui.StylePanel.List.RowTemplate.NameLabel", "TextLabel" },
	{ "DropGui.StylePanel.List.RowTemplate.SelectButton", "TextButton" },
	{ "DropGui.StylePanel.List.RowTemplate.LockLabel", "TextLabel" },
	{ "DropGui.StorePanel.CloseButton", "TextButton" },
	{ "DropGui.StorePanel.List.RowTemplate.NameLabel", "TextLabel" },
	{ "DropGui.StorePanel.List.RowTemplate.BlurbLabel", "TextLabel" },
	{ "DropGui.StorePanel.List.RowTemplate.PriceLabel", "TextLabel" },
	{ "DropGui.StorePanel.List.RowTemplate.BuyButton", "TextButton" },
	{ "DropGui.StorePanel.EmptyLabel", "TextLabel" },
	{ "DropGui.SettingsPanel.CloseButton", "TextButton" },
	{ "DropGui.SettingsPanel.List.ReducedMotionRow.ReducedMotionButtons.Auto", "TextButton" },
	{ "DropGui.SettingsPanel.List.ReducedMotionRow.ReducedMotionButtons.Off", "TextButton" },
	{ "DropGui.SettingsPanel.List.ReducedMotionRow.ReducedMotionButtons.On", "TextButton" },
	{ "DropGui.SettingsPanel.List.CameraKickRow.CameraKickToggle", "TextButton" },
	{ "DropGui.SettingsPanel.List.MusicRow.MusicDown", "TextButton" },
	{ "DropGui.SettingsPanel.List.MusicRow.MusicLabel", "TextLabel" },
	{ "DropGui.SettingsPanel.List.MusicRow.MusicUp", "TextButton" },
	{ "DropGui.SettingsPanel.List.SfxRow.SfxDown", "TextButton" },
	{ "DropGui.SettingsPanel.List.SfxRow.SfxLabel", "TextLabel" },
	{ "DropGui.SettingsPanel.List.SfxRow.SfxUp", "TextButton" },
	{ "DropGui.SettingsPanel.List.BeatHelperRow.BeatHelperToggle", "TextButton" },
	{ "DropGui.SettingsPanel.List.EffectsRow.EffectsButtons.Auto", "TextButton" },
	{ "DropGui.SettingsPanel.List.EffectsRow.EffectsButtons.Low", "TextButton" },
	{ "DropGui.SettingsPanel.List.EffectsRow.EffectsButtons.Mid", "TextButton" },
	{ "DropGui.SettingsPanel.List.EffectsRow.EffectsButtons.High", "TextButton" },
	{ "DropGui.SettingsPanel.List.OffsetRow.OffsetDown", "TextButton" },
	{ "DropGui.SettingsPanel.List.OffsetRow.OffsetLabel", "TextLabel" },
	{ "DropGui.SettingsPanel.List.OffsetRow.OffsetUp", "TextButton" },
	{ "DropGui.SettingsPanel.List.CalibrateRow.CalibrateButton", "TextButton" },
	{ "DropGui.SettingsPanel.List.BeatClickRow.BeatClickToggle", "TextButton" },
	{ "DropGui.SettingsPanel.List.LineupRow.LineupButton", "TextButton" },
	{ "DropGui.SettingsPanel.List.InviteRow.InviteButton", "TextButton" },
	{ "DropGui.CalibratePanel.CloseButton", "TextButton" },
	{ "DropGui.CalibratePanel.CalibratePad", "TextButton" },
	{ "DropGui.CalibratePanel.ResultLabel", "TextLabel" },
	{ "DropGui.CalibratePanel.ApplyButton", "TextButton" },
}
for _, entry in REQUIRED do
	find(entry[1], entry[2])
end

local counts = { buttons = 0, texts = 0, objects = 0 }
for _, root in { StarterGui:FindFirstChild("TapGui"), StarterGui:FindFirstChild("DropGui") } do
	if root then
		for _, object in root:GetDescendants() do
			if object:IsA("TextBox") then
				fail("TextBox " .. object:GetFullName())
			end
			if object:IsA("GuiObject") then
				counts.objects += 1
				local size = object.Size
				if size.X.Offset ~= 0 or size.Y.Offset ~= 0 then
					fail("Offset size " .. object:GetFullName())
				end
			end
			if object:IsA("GuiButton") then
				counts.buttons += 1
				local limit = object:FindFirstChildOfClass("UISizeConstraint")
				if limit == nil or limit.MinSize.X < Ui.MinTargetPx or limit.MinSize.Y < Ui.MinTargetPx then
					fail("no 44x44 MinSize " .. object:GetFullName())
				end
			end
			if (object:IsA("TextLabel") or object:IsA("TextButton")) and object.Name ~= "TapZone" then
				counts.texts += 1
				local textLimit = object:FindFirstChildOfClass("UITextSizeConstraint")
				if textLimit == nil or textLimit.MinTextSize < Ui.MinTextPx or not object.TextScaled then
					fail("no MinTextSize 14 " .. object:GetFullName())
				end
			end
			if object.Name == "RowTemplate" and object:IsA("GuiObject") and object.Visible then
				fail("visible RowTemplate " .. object:GetFullName())
			end
		end
	end
end

local hud = find("DropGui.Hud", "Frame")
local shown = {}
if hud then
	for _, child in hud:GetChildren() do
		if child:IsA("GuiObject") and child.Visible then
			table.insert(shown, child.Name)
		end
	end
end
table.sort(shown)
if table.concat(shown, ",") ~= "BeatRing,GoalChip,HypeMeter" then
	fail("minute one shows " .. table.concat(shown, ","))
end
for _, name in { "GearPanel", "VenuePanel", "StylePanel", "StorePanel", "SettingsPanel", "CalibratePanel" } do
	local panel = find("DropGui." .. name, "Frame")
	if panel and (panel.Visible or not panel.Active) then
		fail(name .. " must start hidden and Active")
	end
end
local youTag = find("YouTag", "BillboardGui")
if youTag and youTag.Enabled then
	fail("YouTag must start disabled")
end

if #fails > 0 then
	return #fails .. " FAIL\n" .. table.concat(fails, "\n")
end
return string.format(
	"ok: %d named paths, %d GuiObjects, %d buttons with 44x44, %d texts with MinTextSize 14, minute one shows %s",
	#REQUIRED,
	counts.objects,
	counts.buttons,
	counts.texts,
	table.concat(shown, ",")
)
