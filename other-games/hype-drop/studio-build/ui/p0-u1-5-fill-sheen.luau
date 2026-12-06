assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 5: one light direction for every meter fill.
-- The HYPE meter's fill already has the brief's magenta-to-violet UIGradient. The other six fills
-- (CROWD, the boss SONG bar, both halves of the boss TUG bar, the Fans bar and the gear-level bar
-- that every GearPanel row clones from its template) are flat colour. Each gets a UIGradient "Sheen":
-- top to bottom (Rotation 90), the fill's own colour at the top and about 70% of it at the bottom, so
-- the bars read as lit from above like the rest of the stage. It multiplies the fill's
-- BackgroundColor3, so the runtime colours (the glow's colour on YouFill, the rival's on VoltFill)
-- and the Size the presenters write keep working. The fills hold no text.
local StarterGui = game:GetService("StarterGui")

local TOP = Color3.new(1, 1, 1)
local BOTTOM = Color3.new(0.7, 0.7, 0.78)
local SHEEN_ROTATION = 90

local FILLS = {
	"DropGui.Hud.CrowdMeter.Fill",
	"DropGui.Hud.SongBar.Fill",
	"DropGui.Hud.TugBar.YouFill",
	"DropGui.Hud.TugBar.VoltFill",
	"DropGui.VenuePanel.FansBar.Fill",
	"DropGui.GearPanel.List.RowTemplate.LevelBar.Fill",
}

local function resolve(path: string): Instance
	local current: Instance = StarterGui
	for name in string.gmatch(path, "[^%.]+") do
		local child = current:FindFirstChild(name)
		assert(child, "missing " .. path .. " at " .. name)
		current = child
	end
	return current
end

local out = {}
for _, path in FILLS do
	local fill = resolve(path)
	assert(fill:IsA("Frame"), path .. " is not a Frame")
	local gradient = fill:FindFirstChildOfClass("UIGradient")
	if gradient == nil then
		gradient = Instance.new("UIGradient")
		gradient.Name = "Sheen"
		gradient.Parent = fill
	end
	gradient.Color = ColorSequence.new(TOP, BOTTOM)
	gradient.Rotation = SHEEN_ROTATION
end
for _, path in FILLS do
	local fill = resolve(path)
	local gradients = {}
	for _, child in fill:GetChildren() do
		if child:IsA("UIGradient") then
			table.insert(gradients, string.format("%s rot=%g %s>%s", child.Name, child.Rotation, child.Color.Keypoints[1].Value:ToHex(), child.Color.Keypoints[#child.Color.Keypoints].Value:ToHex()))
		end
	end
	table.insert(out, string.format("%s: %s", path:gsub("^DropGui%.", ""), table.concat(gradients, "; ")))
end
return table.concat(out, "\n")
