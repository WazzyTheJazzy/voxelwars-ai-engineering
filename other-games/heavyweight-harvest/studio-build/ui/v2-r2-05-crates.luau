assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-r2-05-crates.luau  (experience-designer, giant-pumpkin v2 drop 1, build run 2) -- idempotent; execute_luau (Edit).
-- ReplicatedStorage.Assets.Ui.CrateGui (paper Tag + Picture, each held in shape by a UIAspectRatioConstraint "Aspect" so the same
-- template reads on a 1.5 x 1.5 face and a 2 x 1.5 face) and its copies (Name CrateGui) on Hub.SeedStall.Crates.Crate1..4
-- (Face Back = the plaza side) and FairPaths.SeedCart.CartCrate1..3 (Face Right = the plaza side when the cart stands at CartStop
-- heading east; the hub side while it rolls down WestPath). Picture images are samples; the client sets crop portraits.
local PAPER, DARK = "#fbf3df", "#6e4527"
local CROP = { -- Portraits.Crops[id].plain
	patch = "rbxassetid://105287566497619", sugarpie = "rbxassetid://75626189099891", lumina = "rbxassetid://121516879159024",
	jarrahdale = "rbxassetid://111960553943806", cinderella = "rbxassetid://134099930282460", peanut = "rbxassetid://129500407500137",
	atlantic = "rbxassetid://134469064513429",
}
local template = game.ReplicatedStorage.Assets.Ui.CrateGui
for _, c in template:GetChildren() do c:Destroy() end
template.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
template.PixelsPerStud = 64
template.LightInfluence = 0.3
template.Brightness = 1.1
template.ZOffset = 0.5
template.AlwaysOnTop = false
template.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local tag = Instance.new("Frame")
tag.Name = "Tag"
tag.AnchorPoint = Vector2.new(0.5, 0.5)
tag.Position = UDim2.fromScale(0.5, 0.5)
tag.Size = UDim2.fromScale(1, 0.88)
tag.BackgroundColor3 = Color3.fromHex(PAPER)
tag.BorderSizePixel = 0
tag.ZIndex = 1
local tagAspect = Instance.new("UIAspectRatioConstraint")
tagAspect.Name = "Aspect"
tagAspect.AspectRatio = 0.92
tagAspect.Parent = tag
local corner = Instance.new("UICorner")
corner.Name = "Corner"
corner.CornerRadius = UDim.new(0.14, 0)
corner.Parent = tag
local stroke = Instance.new("UIStroke")
stroke.Name = "Stroke"
stroke.Color = Color3.fromHex(DARK)
stroke.Thickness = 4
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.LineJoinMode = Enum.LineJoinMode.Round
stroke.Parent = tag
tag.Parent = template
local pic = Instance.new("ImageLabel")
pic.Name = "Picture"
pic.AnchorPoint = Vector2.new(0.5, 0.5)
pic.Position = UDim2.fromScale(0.5, 0.5)
pic.Size = UDim2.fromScale(1, 0.72)
pic.BackgroundTransparency = 1
pic.BorderSizePixel = 0
pic.ScaleType = Enum.ScaleType.Fit
pic.Image = CROP.lumina
pic.ZIndex = 2
local picAspect = Instance.new("UIAspectRatioConstraint")
picAspect.Name = "Aspect"
picAspect.AspectRatio = 1
picAspect.Parent = pic
pic.Parent = template

local out = {}
local function place(part: BasePart, face: Enum.NormalId, crop: string)
	local old = part:FindFirstChild("CrateGui")
	if old then old:Destroy() end
	local g = template:Clone()
	g.Name = "CrateGui"
	g.Face = face
	g.Picture.Image = CROP[crop]
	g.Enabled = true
	g.Parent = part
	table.insert(out, string.format("%s face=%s abs=%s pic=%s", part:GetFullName(), face.Name, tostring(g.AbsoluteSize), tostring(g.Picture.AbsoluteSize)))
end
local crates = workspace.Map.Hub.SeedStall.Crates
for i, crop in { "jarrahdale", "lumina", "sugarpie", "patch" } do place(crates["Crate" .. i], Enum.NormalId.Back, crop) end
local cart = workspace.Map.FairPaths.SeedCart
for i, crop in { "cinderella", "peanut", "atlantic" } do place(cart["CartCrate" .. i], Enum.NormalId.Right, crop) end
return table.concat(out, "\n")
