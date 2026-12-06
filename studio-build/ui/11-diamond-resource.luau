-- VoxelWars UI replay, chunk 11: MatchHud.InfoPanel.Resources.Diamond (scripter ask #33). Standalone, idempotent.
-- Same Names and layout as Iron/Gold/Emerald (Frame <Res> with Icon [IconKey Res_<Res>] and Count); the four
-- entries now share the row at 0.25 steps. Res_Diamond is a NEW atlas cell (x 384, y 384) appended last in
-- art/icons/atlas.png, so no existing rect moved; it shows once the Game Master uploads the new atlas.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local res = game:GetService("StarterGui").MatchHud.InfoPanel.Resources
local iron = res:FindFirstChild("Iron")
assert(iron, "Resources.Iron missing")
local d = res:FindFirstChild("Diamond")
if d then d:Destroy() end
d = iron:Clone()
d.Name = "Diamond"
local icon = d:FindFirstChild("Icon") :: ImageLabel
icon:SetAttribute("IconKey", "Res_Diamond")
icon.ImageRectOffset = Vector2.new(384, 384)
icon.ImageRectSize = Vector2.new(64, 64)
local count = d:FindFirstChild("Count") :: TextLabel
count.Text = "0"
count.TextColor3 = Color3.fromHex("#5ae6e6")
d.Parent = res
for i, n in { "Iron", "Gold", "Diamond", "Emerald" } do
	local f = res:FindFirstChild(n) :: Frame
	f.Position = UDim2.fromScale((i - 1) * 0.25, 0)
	f.Size = UDim2.fromScale(0.24, 1)
	f.LayoutOrder = i
	-- icon boxed to 40% of the narrower entry (aspect 1) so it never runs under the Count; Count from x 0.43
	local ic = f:FindFirstChild("Icon") :: ImageLabel
	ic.SizeConstraint = Enum.SizeConstraint.RelativeXY
	ic.Position = UDim2.fromScale(0, 0.1)
	ic.Size = UDim2.fromScale(0.4, 0.8)
	local a = ic:FindFirstChildOfClass("UIAspectRatioConstraint") or Instance.new("UIAspectRatioConstraint")
	a.AspectRatio = 1
	a.AspectType = Enum.AspectType.FitWithinMaxSize
	a.Parent = ic
	local c = f:FindFirstChild("Count") :: TextLabel
	c.Position = UDim2.fromScale(0.43, 0)
	c.Size = UDim2.fromScale(0.57, 1)
end
return "Resources: " .. #res:GetChildren() .. " entries"
