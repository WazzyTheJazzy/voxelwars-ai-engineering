assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 08: the second look
-- fix, after capture 07a (an 800 x 360 Android phone): the fifth row ended 2 px under the SkipButton's top edge. The
-- Heading box goes from 26 to 22 px (its 18 px text still has 4 px of air) and the SkipButton from 112 x 46 to 112 x 44
-- (aspect 2.45 -> 2.55, MinSize (112, 44), MaxSize (124, 48)), so five 44 px rows clear Skip by 6 px on a 360 px tall
-- phone, and by more on the 375 and 390 px ones. Idempotent.
local RF = game:GetService("ReplicatedFirst")
local gui = RF:FindFirstChild("LoadingGui")
if gui == nil then
	return "MISSING: ReplicatedFirst.LoadingGui"
end
local out = {}
local heading = gui:FindFirstChild("Programme") and gui.Programme:FindFirstChild("List") and gui.Programme.List:FindFirstChild("Heading")
if heading then
	heading.Size = UDim2.new(1, 0, 0, 22)
	table.insert(out, "Heading.Size " .. tostring(heading.Size))
end
local skip = gui:FindFirstChild("SkipButton")
if skip then
	local shape = skip:FindFirstChildOfClass("UIAspectRatioConstraint")
	local limit = skip:FindFirstChildOfClass("UISizeConstraint")
	if shape and limit then
		shape.AspectRatio = 2.55
		limit.MinSize = Vector2.new(112, 44)
		limit.MaxSize = Vector2.new(124, 48)
		table.insert(out, string.format("SkipButton aspect %g, min %s, max %s", shape.AspectRatio, tostring(limit.MinSize), tostring(limit.MaxSize)))
	end
end
return table.concat(out, "\n")
