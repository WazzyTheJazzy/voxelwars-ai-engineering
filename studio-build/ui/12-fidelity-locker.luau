-- 12-fidelity-locker.luau (VoxelWars fidelity build 1, E4, experience-designer). execute_luau, Edit. Idempotent.
-- 1) HubPanels.LockerPanel.Body.HeadSections: 4 chips (SkinChip, HairChip, EyesChip, HatChip), hidden by default.
-- 2) LockerPanel.Body.SeenByOthers.PreviewWorld (WorldModel) for the animated preview.
-- 3) Static StarterGui icons: atlas v2 -> v3 (77323326422392; every v2 rect is unchanged), Pixelated except Glow.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local body = game.StarterGui.HubPanels.LockerPanel.Body
local old = body:FindFirstChild("HeadSections")
if old then
	old:Destroy()
end
local RESERVE_PX = 58

local hs = Instance.new("Frame")
hs.Name = "HeadSections"
hs.BackgroundTransparency = 1
hs.Position = UDim2.new(0.21, 0, 0, 0)
hs.Size = UDim2.new(0.43, 0, 0, 52)
hs.Visible = false
hs.ZIndex = 2
hs:SetAttribute("ReservePx", RESERVE_PX)
local list = Instance.new("UIListLayout")
list.FillDirection = Enum.FillDirection.Horizontal
list.HorizontalAlignment = Enum.HorizontalAlignment.Left
list.VerticalAlignment = Enum.VerticalAlignment.Center
list.Padding = UDim.new(0, 4)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = hs

local CHIPS = { { "SkinChip", "Skin", "Skin" }, { "HairChip", "Hair", "Hair" }, { "EyesChip", "Eyes", "Eyes" }, { "HatChip", "Head", "Hats" } }
local tab = body.Tabs.HeadTab
for i, row in CHIPS do
	local b = Instance.new("TextButton")
	b.Name = row[1]
	b.LayoutOrder = i
	b.Text = ""
	b.AutoButtonColor = true
	b.Size = UDim2.new(0.25, -3, 1, 0)
	b.BackgroundColor3 = Color3.fromRGB(43, 47, 58)
	b.BorderSizePixel = 0
	b.ZIndex = 2
	b:SetAttribute("Section", row[2])
	local stroke = Instance.new("UIStroke")
	stroke.Name = "Border"
	stroke.Color = Color3.new(0, 0, 0)
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = b
	local sc = Instance.new("UISizeConstraint")
	sc.MinSize = Vector2.new(52, 52)
	sc.Parent = b
	local l = Instance.new("TextLabel")
	l.Name = "Label"
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Text = row[3]
	l.FontFace = tab.Label.FontFace
	l.TextScaled = false
	l.TextSize = 16
	l.TextColor3 = Color3.fromRGB(244, 245, 250)
	l.ZIndex = 3
	local o = Instance.new("UIStroke")
	o.Name = "TextOutline"
	o.Color = Color3.new(0, 0, 0)
	o.Thickness = 2
	o.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	o.Parent = l
	l.Parent = b
	b.Parent = hs
end
hs.Parent = body

local vp = body.SeenByOthers
if not vp:FindFirstChild("PreviewWorld") then
	local wm = Instance.new("WorldModel")
	wm.Name = "PreviewWorld"
	wm.Parent = vp
end

local V2, V3 = "rbxassetid://130150865611391", "rbxassetid://77323326422392"
local GLOW = "rbxassetid://100581360299627"
local swapped = 0
for _, d in game.StarterGui:GetDescendants() do
	if d:IsA("ImageLabel") or d:IsA("ImageButton") then
		if d.Image == V2 then
			d.Image = V3
			swapped += 1
		end
		if d.Image == GLOW then
			d.ResampleMode = Enum.ResamplerMode.Default
		elseif d.Image ~= "" then
			d.ResampleMode = Enum.ResamplerMode.Pixelated
		end
	end
end
return "HeadSections + PreviewWorld; icons swapped " .. swapped
