-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): a one-off preview for capture 12a (read-only for the
-- place). A clone of ActionGui.Bubble in a CoreGui ScreenGui at UIScale 2 near the screen's centre, showing only the
-- hidden S2 TalkButton with its future label "Say hello" (and the StallButton beside it, as the two would sit at the
-- stall), so the waving-hand icon and the label can be looked at. Destroyed by the rig's "cleanup" (same ZZ_ name).
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local old = CoreGui:FindFirstChild("ZZ_D41Capture")
if old then
	old:Destroy()
end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41Capture"
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.Parent = CoreGui
local holder = Instance.new("Frame")
holder.Name = "Holder"
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.fromScale(0.5, 0.5)
holder.Size = UDim2.fromOffset(844, 332)
holder.BackgroundTransparency = 1
holder.Parent = root
local scale = Instance.new("UIScale")
scale.Scale = 2
scale.Parent = holder
local bubble = SG.ActionGui.Bubble:Clone()
bubble.Visible = true
bubble.AnchorPoint = Vector2.new(0.5, 0.5)
bubble.Position = UDim2.fromScale(0.5, 0.5)
for _, b in bubble.Buttons:GetChildren() do
	if b:IsA("GuiButton") then
		b.Visible = b.Name == "TalkButton" or b.Name == "StallButton"
	end
end
bubble.Buttons.TalkButton.Label.Text = "Say hello"
bubble.Buttons.StallButton.Label.Text = "Seeds"
local aspect = bubble:FindFirstChildOfClass("UIAspectRatioConstraint")
if aspect then
	aspect.AspectRatio = (58 + 6 + 66 + 20) / 96
end
bubble.Parent = holder
task.wait()
local talk = bubble.Buttons.TalkButton
return string.format("talk preview: TalkButton %s, icon %s text %q", tostring(talk.AbsoluteSize), tostring(talk.Icon.AbsoluteSize), talk.Icon.Text)
