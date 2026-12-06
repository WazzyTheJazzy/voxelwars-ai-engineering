assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 15: undoes the capture aids of chunks 14 and
-- 14b: destroys StarterGui.XdShowtimeLook and returns HeadlineGui.ShowLayer to its built state (X 0.5, the
-- layer and all seven children hidden). Idempotent.
local StarterGui = game:GetService("StarterGui")

local sandbox = StarterGui:FindFirstChild("XdShowtimeLook")
if sandbox then
	sandbox:Destroy()
end
local layer = workspace.Map.Arena.HeadlineScreen.HeadlineGui.ShowLayer
layer.Position = UDim2.fromScale(0.5, 0)
layer.Visible = false
local hidden = {}
for _, child in layer:GetChildren() do
	if child:IsA("GuiObject") then
		child.Visible = false
		table.insert(hidden, child.Name)
	end
end
table.sort(hidden)
local stray = StarterGui:FindFirstChild("XdShowtimeLook") ~= nil
local visible = {}
for _, child in StarterGui.ShowGui:GetChildren() do
	if child:IsA("GuiObject") and child.Visible then
		table.insert(visible, child.Name)
	end
end
return string.format(
	"sandbox gone=%s | ShowLayer X=%g visible=%s, hidden: %s | ShowGui visible children: %s | StarterGui children: %d",
	tostring(not stray),
	layer.Position.X.Scale,
	tostring(layer.Visible),
	table.concat(hidden, ", "),
	if #visible == 0 then "none" else table.concat(visible, ", "),
	#StarterGui:GetChildren()
)
