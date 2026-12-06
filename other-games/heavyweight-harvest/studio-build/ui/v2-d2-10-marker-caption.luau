-- Giant Pumpkin v2 Drop 2, experience-designer clarity pass (2026-10-13), replay file 10: the round marker's first-time
-- caption (reports/v2/66; Game Master decision 30: at most one new small GUI element). One execute_luau call, Edit.
-- Builds HudGui.RoundMarker.Caption: a paper tag hanging from the marker on a short cord, in the PlaceTag's painted kit
-- (paper #fbf3df, ink #4a2e1a, stroke #6e4527, Luckiest Guy). It ships hidden and empty; Hud shows it (handoff in the
-- report). It is a child of the marker, so it hides with it on the Treats tab, steps aside with it in a full weigh-in and
-- never changes the marker's AbsoluteSize (the HUD row's layout reads that). Refuses to run twice.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local SG = game:GetService("StarterGui")
local marker = SG.HudGui.RoundMarker
assert(marker:IsA("ImageButton"), "RoundMarker is not an ImageButton")
assert(marker:FindFirstChild("Caption") == nil, "Caption already built")

local INK, PAPER, EDGE = Color3.fromHex("#4a2e1a"), Color3.fromHex("#fbf3df"), Color3.fromHex("#6e4527")
local LUCKIEST = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)

local caption = Instance.new("Frame")
caption.Name = "Caption"
caption.BackgroundTransparency = 1
caption.BorderSizePixel = 0
caption.Active = false
caption.AnchorPoint = Vector2.new(0.5, 0) -- hangs from the marker's bottom centre
caption.Position = UDim2.new(0.5, 0, 1, 2) -- 2 px under the marker's face, over its 3 px shadow
caption.Size = UDim2.new(1.4, 0, 0.66, 0) -- of the marker: 154 x 33 px at 844x390, 135.5 x 29 at 667x375
caption.ZIndex = 6
caption.Visible = false -- Hud shows it (first-time captions only)
caption:SetAttribute("CaptionKind", "") -- test hook: "Next", "Entered", "Place" while shown

local pop = Instance.new("UIScale")
pop.Name = "PopScale"
pop.Scale = 1
pop.Parent = caption

local cord = Instance.new("Frame")
cord.Name = "Cord"
cord.BackgroundColor3 = INK
cord.BorderSizePixel = 0
cord.AnchorPoint = Vector2.new(0.5, 0)
cord.Position = UDim2.new(0.5, 0, 0, 0)
cord.Size = UDim2.new(0, 2, 0.26, 0)
cord.ZIndex = 6
cord.Parent = caption

local shadow = Instance.new("Frame")
shadow.Name = "Shadow"
shadow.BackgroundColor3 = INK
shadow.BorderSizePixel = 0
shadow.AnchorPoint = Vector2.new(0.5, 0)
shadow.Position = UDim2.new(0.5, 0, 0.26, 2)
shadow.Size = UDim2.new(1, 0, 0.74, 0)
shadow.ZIndex = 6
local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, 8)
shadowCorner.Parent = shadow
shadow.Parent = caption

local face = Instance.new("Frame")
face.Name = "Face"
face.BackgroundColor3 = PAPER
face.BorderSizePixel = 0
face.AnchorPoint = Vector2.new(0.5, 0)
face.Position = UDim2.new(0.5, 0, 0.26, 0)
face.Size = UDim2.new(1, 0, 0.74, 0)
face.ZIndex = 7
local faceCorner = Instance.new("UICorner")
faceCorner.CornerRadius = UDim.new(0, 8)
faceCorner.Parent = face
local stroke = Instance.new("UIStroke")
stroke.Name = "Stroke"
stroke.Color = EDGE
stroke.Thickness = 2
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = face
face.Parent = caption

local label = Instance.new("TextLabel")
label.Name = "CaptionLabel"
label.BackgroundTransparency = 1
label.BorderSizePixel = 0
label.AnchorPoint = Vector2.new(0.5, 0.5)
label.Position = UDim2.new(0.5, 0, 0.5, 1) -- Luckiest Guy sits a pixel high
label.Size = UDim2.new(1, -12, 1, -6)
label.FontFace = LUCKIEST
label.TextScaled = true
label.TextWrapped = true
label.TextColor3 = INK
label.TextXAlignment = Enum.TextXAlignment.Center
label.TextYAlignment = Enum.TextYAlignment.Center
label.Text = "" -- runtime text ships empty (C4)
label.ZIndex = 8
local limit = Instance.new("UITextSizeConstraint")
limit.MinTextSize = 14
limit.MaxTextSize = 18
limit.Parent = label
label.Parent = face

caption.Parent = marker
return "built " .. caption:GetFullName() .. " with " .. #caption:GetDescendants() .. " descendants"
