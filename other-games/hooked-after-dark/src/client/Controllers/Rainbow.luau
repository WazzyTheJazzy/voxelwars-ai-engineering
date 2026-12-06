--[[
	Rainbow (client) — animates everything tagged for rainbow:
	  • UIGradient tagged "RainbowGradient"   → scrolls (rainbow text, buttons, rarity names)
	  • Highlight / PointLight tagged "Rainbow" → hue-cycles (Rainbow-mutation fish)
	  • Models tagged "AquariumFish"            → gently bob and turn in their tanks
	Runs locally only: zero network cost, perfectly smooth.
]]

local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Rainbow = {}

local gradients: { Instance } = {}
local layerFish: { Model } = {}
local layerBase: { [Model]: CFrame } = setmetatable({}, { __mode = "k" }) :: any
local glows: { Instance } = {}
local fish: { Model } = {}
local fishBase: { [Model]: CFrame } = setmetatable({}, { __mode = "k" }) :: any

local function refresh()
	gradients = CollectionService:GetTagged("RainbowGradient")
	glows = CollectionService:GetTagged("Rainbow")
	fish = CollectionService:GetTagged("AquariumFish") :: any
	layerFish = CollectionService:GetTagged("LayerFish") :: any
	-- world billboards flagged Rainbow by the server get a rainbow gradient
	local map = workspace:FindFirstChild("Map")
	if map then
		for _, d in map:GetDescendants() do
			if d:IsA("TextLabel") and d:GetAttribute("Rainbow") and not d:FindFirstChild("Rainbow") then
				d.TextColor3 = Color3.new(1, 1, 1)
				local g = Instance.new("UIGradient")
				g.Name = "Rainbow"
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 70)),
					ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 235, 70)),
					ColorSequenceKeypoint.new(0.66, Color3.fromRGB(70, 170, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 200)),
				})
				g:AddTag("RainbowGradient")
				g.Parent = d
			end
		end
	end
end

local t = 0
RunService.RenderStepped:Connect(function(dt)
	t += dt
	-- scrolling rainbow text
	local offset = (t * 0.6) % 2 - 1
	for _, g in gradients do
		if g.Parent and g:IsA("UIGradient") then
			g.Offset = Vector2.new(offset, 0)
		end
	end
	-- hue-cycling glows
	local color = Color3.fromHSV((t * 0.35) % 1, 0.85, 1)
	for _, inst in glows do
		if inst.Parent then
			if inst:IsA("Highlight") then
				inst.FillColor = color
				inst.OutlineColor = color
			elseif inst:IsA("PointLight") then
				inst.Color = color
			end
		end
	end
	-- shaft residents slowly circle the sinkhole
	for i, model in layerFish do
		if model.Parent then
			local base = layerBase[model]
			if not base then
				base = model:GetPivot()
				layerBase[model] = base
			end
			model:PivotTo(base * CFrame.new(math.sin(t * 0.4 + i) * 6, math.sin(t * 0.9 + i) * 1.5, math.cos(t * 0.4 + i) * 6))
		end
	end
	-- aquarium fish bob & sway (base pose remembered the first time we see each fish)
	for i, model in fish do
		if model.Parent then
			local base = fishBase[model]
			if not base then
				base = model:GetPivot()
				fishBase[model] = base
			end
			local phase = t * 1.4 + i
			model:PivotTo(base * CFrame.new(0, math.sin(phase) * 0.25, 0) * CFrame.Angles(0, math.sin(phase * 0.5) * 0.35, 0))
		end
	end
end)

refresh()
task.spawn(function()
	while true do
		task.wait(1)
		refresh()
	end
end)

return Rainbow
