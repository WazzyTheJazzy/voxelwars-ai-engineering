-- 27-killfeed.luau (VoxelWars cartoon UI round, fixes from the play-through, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent, in place, names unchanged. Instances only, no scripts.
-- MatchHud.KillFeed: lines wrap instead of cutting off, and stack by themselves, so the longest real line keeps the breaker's
-- name at desktop and at 844x390. The feed is narrow enough on a phone to stay clear of LobbyButton (its left edge is 562).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)

local feed = game:GetService("StarterGui"):FindFirstChild("MatchHud").KillFeed
local LINE_GAP_PX = 2
local TEXT_INSET_PX = 6
local TEXT_INSET_Y_PX = 2

feed.AutomaticSize = Enum.AutomaticSize.Y
feed.Size = UDim2.new(0.31, 0, 0, 0)
local limit = feed:FindFirstChildOfClass("UISizeConstraint") or Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(480, math.huge)
limit.MinSize = Vector2.new(260, 0)
limit.Parent = feed

local layout = feed:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout")
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Padding = UDim.new(0, LINE_GAP_PX)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = feed

for index = 1, 3 do
	local line = feed["Line" .. index]
	line.AutomaticSize = Enum.AutomaticSize.Y
	line.LayoutOrder = index
	line.Size = UDim2.new(1, 0, 0, 0)
	line.TextTruncate = Enum.TextTruncate.None
	line.TextWrapped = true
	local padding = line:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding")
	padding.PaddingBottom = UDim.new(0, TEXT_INSET_Y_PX)
	padding.PaddingLeft = UDim.new(0, TEXT_INSET_PX)
	padding.PaddingRight = UDim.new(0, TEXT_INSET_PX)
	padding.PaddingTop = UDim.new(0, TEXT_INSET_Y_PX)
	padding.Parent = line
	if not line:FindFirstChildOfClass("UICorner") then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = line
	end
end

return "KillFeed wraps"
