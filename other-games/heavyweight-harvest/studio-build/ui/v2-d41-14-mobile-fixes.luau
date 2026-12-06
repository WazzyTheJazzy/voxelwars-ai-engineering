assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 14: the fixes from
-- the mobile check's first pass (v2-d41-98, 6 problems):
-- 1. SkipButton drew 112 x 43.9 on the phones (the aspect constraint re-derives the height after MinSize): aspect 2.55 ->
--    2.5, so it is 112 x 44.8.
-- 2. Skip's label: ink #4a2e1a on the face's bottom colour #ef7d22 is 4.5:1 at best; it becomes #3a2416 (5.3:1).
-- 3. On a portrait phone the Splash title wraps to two lines and grew up into the pumpkin. Splash and Plain now stack
--    their pieces in a centred UIListLayout (pumpkin, title, status / pumpkin, words), so a wrapped title pushes the
--    others apart instead of covering them, at any size and at any PreferredTextSize.
-- 4. Polish seen in capture 12a: the TalkButton's waving hand may grow to 56 px (MaxTextSize 44 -> 56).
-- Idempotent.
local RF = game:GetService("ReplicatedFirst")
local SG = game:GetService("StarterGui")
local gui = RF:FindFirstChild("LoadingGui")
if gui == nil then
	return "MISSING: ReplicatedFirst.LoadingGui"
end
local out = {}
local skip = gui:FindFirstChild("SkipButton")
if skip then
	local shape = skip:FindFirstChildOfClass("UIAspectRatioConstraint")
	if shape then
		shape.AspectRatio = 2.5
	end
	local label = skip:FindFirstChild("Label")
	if label and label:IsA("TextLabel") then
		label.TextColor3 = Color3.fromHex("#3a2416")
	end
	table.insert(out, string.format("SkipButton aspect %s, label %s", if shape then tostring(shape.AspectRatio) else "?", if label then "#" .. (label :: TextLabel).TextColor3:ToHex() else "?"))
end
local function stack(frame: Instance?, order: { string })
	if frame == nil then
		return
	end
	if frame:FindFirstChildOfClass("UIListLayout") == nil then
		local list = Instance.new("UIListLayout")
		list.FillDirection = Enum.FillDirection.Vertical
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, 8)
		list.Parent = frame
	end
	for i, name in order do
		local piece = frame:FindFirstChild(name)
		if piece and piece:IsA("GuiObject") then
			piece.LayoutOrder = i
		end
	end
	table.insert(out, frame.Name .. " stacked: " .. table.concat(order, ", "))
end
stack(gui:FindFirstChild("Splash"), { "Emblem", "Title", "Status" })
stack(gui:FindFirstChild("Plain"), { "Emblem", "Label" })
local talk = SG:FindFirstChild("ActionGui")
talk = talk and talk:FindFirstChild("Bubble")
talk = talk and talk:FindFirstChild("Buttons")
talk = talk and talk:FindFirstChild("TalkButton")
local icon = talk and talk:FindFirstChild("Icon")
local limit = icon and icon:FindFirstChildOfClass("UITextSizeConstraint")
if limit then
	limit.MaxTextSize = 56
	table.insert(out, "TalkButton.Icon MaxTextSize 56")
end
return table.concat(out, "\n")
