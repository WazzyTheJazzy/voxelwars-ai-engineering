-- 13-wallet-white.luau (VoxelWars fidelity build 1, look pass 2 issue #4, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"), after 01-hubhud and 02-hubpanels-shell. Idempotent.
-- Instances only, no scripts.
--   Numbers: white text with a 1 px black outline in HubHud.Wallet and every panel's TitleBar.WalletPills (Aiden's fix for
--   low-contrast numbers; 2 px closed up the 18-20 pt glyphs). Icons keep their colour.
--   Wallet layout: at 844x390 the wallet is 340x44 (SizeConstraint RelativeYY, 1.024 x 332) and AddButton already sits at its
--   44 px minimum, so the room for a six-digit balance comes from Level as well as from the "+" block's share.
--     Gold.Amount 72.5 px ("151,493g" is 64 at 14 pt, 72 at 16). Gems.Amount 49 px ("12,345" is 48 at 14 pt). Level.Text 40.7 px
--     ("LV 12" is 40 at 14 pt). AddButton stays 44 px at 340 wide, 53 px at 440.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)

local StarterGui = game:GetService("StarterGui")
local WHITE = Color3.fromRGB(255, 255, 255)
local OUTLINE = 1

local function number(label: TextLabel)
	label.TextColor3 = WHITE
	local stroke = label:FindFirstChild("TextOutline")
	if stroke and stroke:IsA("UIStroke") then
		stroke.Thickness = OUTLINE
	end
end

local wallet = StarterGui.HubHud.Wallet
local gold, gems, level = wallet.Gold, wallet.Gems, wallet.Level

-- Label height 0.45: two lines at the 14 pt minimum (28 px) can never fit, so a number can never wrap mid-digit
-- (TextScaled forces TextWrapped on).
gold.Size = UDim2.fromScale(0.33, 1)
gold.Icon.Position = UDim2.fromScale(0.035, 0.16)
gold.Icon.Size = UDim2.fromScale(0.264, 0.68)
gold.Amount.Position = UDim2.fromScale(0.334, 0.275)
gold.Amount.Size = UDim2.fromScale(0.646, 0.45)
number(gold.Amount)

gems.Position = UDim2.fromScale(0.335, 0)
gems.Size = UDim2.fromScale(0.38, 1)
gems.Icon.Position = UDim2.fromScale(0.02, 0.16)
gems.Icon.Size = UDim2.fromScale(0.25, 0.68)
gems.Amount.Position = UDim2.fromScale(0.28, 0.275)
gems.Amount.Size = UDim2.fromScale(0.379, 0.45)
gems.AddButton.Size = UDim2.fromScale(0.32, 1)
number(gems.Amount)

level.Position = UDim2.fromScale(0.715, 0)
level.Size = UDim2.fromScale(0.285, 1)
level.Text.Position = UDim2.fromScale(0.05, 0.275)
level.Text.Size = UDim2.fromScale(0.42, 0.45)
level.XpBar.Position = UDim2.fromScale(0.48, 0.32)
level.XpBar.Size = UDim2.fromScale(0.48, 0.36)

local pills = 0
for _, inst in StarterGui:GetDescendants() do
	if inst.Name == "WalletPills" then
		number(inst.Gold.Amount)
		number(inst.Gems.Amount)
		pills += 1
	end
end
return "wallet numbers white, pills=" .. pills
