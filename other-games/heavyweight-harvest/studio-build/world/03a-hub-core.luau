-- 03a-hub-core.luau  (world-builder, cycle 1)
-- Hub script-touched single Parts + their Gui, all exact architecture names/positions:
--   PlazaFloor 56x1x56 (0,0.5,0) #c9a46a | SpawnLocation (the template spawn, moved) 6x1x6 (0,1.5,0) facing +Z (the stage)
--   SeedStall.Counter 14x3x2 (0,2.5,-15) + ShopPrompt | SeedStall.StallSign 12x3x1 (0,10.5,-14.5) SurfaceGui Back "SEEDS"
--   WeighStage.ScalePlatform 12x1x12 (0,3.5,19) brass | WeighStage.ScaleDisplay 10x5x1 (0,9.5,25.5) DisplayGui Front (NameLabel, WeightLabel)
--   RecordsBoard.BoardFace 1x8x12 (22.5,6,0) BoardGui Left (Title, Row1..Row3)
-- Labels carry placeholder text only (the server writes the real text); the stall sign is static by design.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end

local hub = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub")
assert(hub, "run 02 first: Workspace.Map.Hub missing")

local function model(parent, name)
	local m = parent:FindFirstChild(name)
	if m then
		return m
	end
	m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function part(parent, name, size, pos, color, o)
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("BasePart") then
		return existing
	end
	o = o or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(pos)
	p.Anchored = true
	p.CanCollide = o.collide == true
	p.Material = o.material or Enum.Material.SmoothPlastic
	p.Color = hex(color)
	p.Transparency = o.transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if o.inert then
		p.CanQuery = false
		p.CanTouch = false
	end
	p.Parent = parent
	return p
end

local function surfaceGui(p, name, face, ppu)
	local g = p:FindFirstChild(name)
	if g then
		return g
	end
	g = Instance.new("SurfaceGui")
	g.Name = name
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = ppu
	g.LightInfluence = 0
	g.Brightness = 1
	g.AlwaysOnTop = false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = p
	return g
end

local function label(parent, name, text, pos, size, textSize, color, xAlign)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Position = pos
	l.Size = size
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Font = Enum.Font.GothamBold
	l.TextSize = textSize
	l.TextScaled = false
	l.TextWrapped = false
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.TextColor3 = hex(color)
	l.TextXAlignment = xAlign or Enum.TextXAlignment.Center
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.Text = text
	l.Parent = parent
	return l
end

-- ===== plaza floor =====
part(hub, "PlazaFloor", Vector3.new(56, 1, 56), Vector3.new(0, 0.5, 0), "#c9a46a", { collide = true })

-- ===== SpawnLocation: the template spawn, moved here (exactly one SpawnLocation in the place) =====
local sp = hub:FindFirstChild("SpawnLocation") or workspace:FindFirstChild("SpawnLocation")
assert(sp and sp:IsA("SpawnLocation"), "SpawnLocation missing")
sp.Size = Vector3.new(6, 1, 6)
sp.CFrame = CFrame.new(0, 1.5, 0) * CFrame.Angles(0, math.rad(180), 0) -- LookVector +Z, toward the WeighStage
sp.Color = hex("#e8c27a")
sp.Material = Enum.Material.SmoothPlastic
sp.Anchored = true
sp.CanCollide = true
sp.Neutral = true
sp.Duration = 0
sp.Enabled = true
sp.AllowTeamChangeOnTouch = false
sp.Parent = hub
local decal = sp:FindFirstChildOfClass("Decal")
if decal then
	decal.Name = "SpawnPadMark" -- the stock spawn texture (rbxasset://textures/SpawnLocation.png), kept
end

-- ===== SeedStall.Counter + ShopPrompt, StallSign =====
local stall = model(hub, "SeedStall")
local counter = part(stall, "Counter", Vector3.new(14, 3, 2), Vector3.new(0, 2.5, -15), "#8a5a35", { collide = true })
local shop = counter:FindFirstChild("ShopPrompt")
if not shop then
	shop = Instance.new("ProximityPrompt")
	shop.Name = "ShopPrompt"
	shop.ActionText = "Shop"
	shop.ObjectText = "Seed Stall"
	shop.KeyboardKeyCode = Enum.KeyCode.E
	shop.HoldDuration = 0
	shop.MaxActivationDistance = 10
	shop.RequiresLineOfSight = false
	shop.Parent = counter
end
local sign = part(stall, "StallSign", Vector3.new(12, 3, 1), Vector3.new(0, 10.5, -14.5), "#f3e3c3", { collide = false })
local stallGui = surfaceGui(sign, "SignGui", Enum.NormalId.Back, 50)
if not stallGui:FindFirstChild("StallLabel") then
	label(stallGui, "StallLabel", "SEEDS \u{1F331}", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 110, "#c8473a")
end

-- ===== WeighStage.ScalePlatform + ScaleDisplay =====
local stage = model(hub, "WeighStage")
part(stage, "ScalePlatform", Vector3.new(12, 1, 12), Vector3.new(0, 3.5, 19), "#c9a13b", { collide = true })
local display = part(stage, "ScaleDisplay", Vector3.new(10, 5, 1), Vector3.new(0, 9.5, 25.5), "#6e4527", { collide = true })
local displayGui = surfaceGui(display, "DisplayGui", Enum.NormalId.Front, 64) -- canvas 640x320
if not displayGui:FindFirstChild("NameLabel") then
	label(displayGui, "NameLabel", "Fair Scale", UDim2.new(0.05, 0, 0.06, 0), UDim2.new(0.9, 0, 0.28, 0), 40, "#f3e3c3")
	label(displayGui, "WeightLabel", "0 lbs", UDim2.new(0.05, 0, 0.36, 0), UDim2.new(0.9, 0, 0.56, 0), 90, "#e2c25a")
end

-- ===== RecordsBoard.BoardFace =====
local board = model(hub, "RecordsBoard")
local face = part(board, "BoardFace", Vector3.new(1, 8, 12), Vector3.new(22.5, 6, 0), "#f3e3c3", { collide = true })
local boardGui = surfaceGui(face, "BoardGui", Enum.NormalId.Left, 60) -- canvas 720x480
if not boardGui:FindFirstChild("Title") then
	label(boardGui, "Title", "Fair Records", UDim2.new(0, 0, 0.02, 0), UDim2.new(1, 0, 0.18, 0), 54, "#c8473a")
	local rule = Instance.new("Frame")
	rule.Name = "TitleRule"
	rule.Position = UDim2.new(0.06, 0, 0.215, 0)
	rule.Size = UDim2.new(0.88, 0, 0, 4)
	rule.BackgroundColor3 = hex("#8a5a35")
	rule.BorderSizePixel = 0
	rule.Parent = boardGui
	for i = 1, 3 do
		label(boardGui, "Row" .. i, "Your giant could be here \u{1F383}", UDim2.new(0.05, 0, 0.25 + 0.24 * (i - 1), 0), UDim2.new(0.9, 0, 0.2, 0), 32, "#6e4527", Enum.TextXAlignment.Left)
	end
end

-- ===== report =====
local n = 0
for _, d in ipairs(hub:GetDescendants()) do
	if d:IsA("BasePart") then
		n += 1
	end
end
out[#out + 1] = "Hub BaseParts: " .. n
local spawns = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then
		spawns += 1
	end
end
out[#out + 1] = "SpawnLocations in Workspace: " .. spawns .. " at " .. sp:GetFullName() .. " pos=" .. tostring(sp.Position) .. " look=" .. tostring(sp.CFrame.LookVector)
local plat = stage.ScalePlatform
local toStage = (plat.Position - sp.Position).Unit
out[#out + 1] = string.format("spawn facing dot(look, toScalePlatform) = %.3f (must be > 0)", sp.CFrame.LookVector:Dot(toStage))
out[#out + 1] = "ShopPrompt: " .. counter.ShopPrompt.ActionText .. " key=" .. counter.ShopPrompt.KeyboardKeyCode.Name .. " dist=" .. counter.ShopPrompt.MaxActivationDistance
return table.concat(out, "\n")
