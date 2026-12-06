assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 14 (capture aid, temporary): copies the built
-- Letterbox, ShowCard (Result style) and Ticker (in its GearUnbox pop-out state) into a throwaway ScreenGui
-- StarterGui.XdShowtimeLook with everything shown, so one Edit-mode screen_capture can record the look; and
-- shows the LED wall's ShowLayer in its between-songs state (NextPlate, Title, Sub, Count "3"). The real
-- ShowGui stays hidden. Chunk 15 destroys the sandbox and hides ShowLayer again.
local StarterGui = game:GetService("StarterGui")

local old = StarterGui:FindFirstChild("XdShowtimeLook")
if old then
	old:Destroy()
end
local sandbox = Instance.new("ScreenGui")
sandbox.Name = "XdShowtimeLook"
sandbox.DisplayOrder = 9
sandbox.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
sandbox.ResetOnSpawn = false
sandbox.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local source = StarterGui.ShowGui
for _, name in { "Letterbox", "ShowCard", "Ticker" } do
	local copy = source[name]:Clone()
	copy.Visible = true
	copy.Parent = sandbox
end
sandbox.Letterbox.BottomBar.SkipHint.Visible = true
local ticker = sandbox.Ticker
local icon = ticker.Icon
local p = math.clamp(math.floor(icon:GetAttribute("PopHeightFraction") * workspace.CurrentCamera.ViewportSize.Y + 0.5), icon:GetAttribute("PopMinPx"), icon:GetAttribute("PopMaxPx"))
icon.Visible = true
icon.Size = UDim2.fromOffset(p, p)
icon.Stroke.Enabled = true
icon.Sweep.Visible = true
icon.Sweep.Position = UDim2.fromScale(0.45, 0.5)
ticker.Glyph.Visible = false
ticker.TickerLabel.Text = "NEW GEAR · Light Bar · +1 👏 per tap"
-- the Light Bar preview in the pop-out, framed by the Hud icon rule
local preview = game:GetService("ReplicatedStorage").Assets.GearPreview:FindFirstChild("lightbars")
if preview then
	local model = preview:Clone()
	local box, size = model:GetBoundingBox()
	local fov, fill, pitch = 30, 1.15, math.rad(15)
	local distance = size.Magnitude / 2 / math.sin(math.rad(fov) / 2) / fill
	local camera = Instance.new("Camera")
	camera.FieldOfView = fov
	camera.CFrame = CFrame.lookAt(box.Position + Vector3.new(0, math.sin(pitch), math.cos(pitch)) * distance, box.Position)
	camera.Parent = icon
	icon.CurrentCamera = camera
	model.Parent = icon
end
sandbox.Parent = StarterGui

local layer = workspace.Map.Arena.HeadlineScreen.HeadlineGui.ShowLayer
layer.Visible = true
for _, name in { "NextPlate", "Title", "Sub", "Count" } do
	layer[name].Visible = true
end
return string.format("sandbox %d descendants, pop-out %d px, viewport %s; ShowLayer shown", #sandbox:GetDescendants(), p, tostring(workspace.CurrentCamera.ViewportSize))
