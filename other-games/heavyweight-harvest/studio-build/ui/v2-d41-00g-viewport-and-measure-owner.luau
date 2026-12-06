-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): read-only for the place. The Studio viewport size
-- (for the capture rig), StarterGui.ScreenOrientation (whether a portrait tablet can happen), and the one-line widths of
-- the grower bed-sign owner line at 50-58 px (CoreGui labels, destroyed at the end).
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local out = {}
local camera = workspace.CurrentCamera
table.insert(out, string.format("viewport %d x %d, camera %s fov %g", camera.ViewportSize.X, camera.ViewportSize.Y, tostring(camera.CFrame.Position), camera.FieldOfView))
table.insert(out, "ScreenOrientation " .. SG.ScreenOrientation.Name)
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41Measure"
root.Parent = CoreGui
local heavy = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
local xbold = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
local labels = {}
for _, size in { 50, 52, 54, 56, 58 } do
	for _, name in { "Mabel", "Rosie", "Theo", "Fern", "Bert", "Pip" } do
		local l = Instance.new("TextLabel")
		l.FontFace = heavy
		l.TextSize = size
		l.TextWrapped = false
		l.Size = UDim2.fromOffset(2000, 200)
		l.Text = name .. "'s Prize Pumpkin"
		l.Parent = root
		table.insert(labels, { l = l, what = size .. " " .. l.Text })
	end
end
for _, size in { 30, 32, 34, 36 } do
	local l = Instance.new("TextLabel")
	l.FontFace = xbold
	l.TextSize = size
	l.Size = UDim2.fromOffset(2000, 200)
	l.Text = "Fair grower"
	l.Parent = root
	table.insert(labels, { l = l, what = "mark " .. size })
end
task.wait()
task.wait()
task.wait()
for _, e in labels do
	table.insert(out, string.format("%-32s %6.1f x %5.1f", e.what, e.l.TextBounds.X, e.l.TextBounds.Y))
end
root:Destroy()
return table.concat(out, "\n")
