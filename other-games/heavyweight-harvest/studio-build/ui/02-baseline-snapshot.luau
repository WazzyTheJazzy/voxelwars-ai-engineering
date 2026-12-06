-- 02-baseline-snapshot.luau: ui-designer, cycle 1, step 4b, step 2 of the work cycle.
-- Stores the properties the polish must not change as the attribute UiDesignerBaseline on
-- StarterGui.GardenGui (JSON of { [fullName] = { ClassName, Visible, Active, Text, ZIndex,
-- Interactable, LayoutOrder, Selectable, ClipsDescendants, AnchorX, AnchorY } } plus __ keys), so the
-- step 8 check can prove none of them moved. The attribute is removed again at the end of the run.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local HttpService = game:GetService("HttpService")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")

local function djb2(s: string): number
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 4294967296
	end
	return h
end

local base: { [string]: any } = {}
local count = 0
for _, o in ipairs(gui:GetDescendants()) do
	if o:IsA("GuiObject") then
		local text = ""
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
			text = o.Text
		end
		base[o:GetFullName()] = {
			o.ClassName,
			o.Visible,
			o.Active,
			text,
			o.ZIndex,
			o.Interactable,
			o.LayoutOrder,
			o.Selectable,
			o.ClipsDescendants,
			o.AnchorPoint.X,
			o.AnchorPoint.Y,
		}
		count += 1
	end
end
base.__enabled = gui.Enabled
base.__displayOrder = gui.DisplayOrder
base.__resetOnSpawn = gui.ResetOnSpawn
base.__ignoreInset = gui.IgnoreGuiInset
base.__zib = gui.ZIndexBehavior.Name
local anim = gui:FindFirstChild("UIAnimations")
if anim and anim:IsA("LuaSourceContainer") then
	base.__uiAnimBytes = #anim.Source
	base.__uiAnimHash = djb2(anim.Source)
end
local encoded = HttpService:JSONEncode(base)
gui:SetAttribute("UiDesignerBaseline", encoded)
return string.format("baseline stored: %d GuiObjects, %d chars, UIAnimations %s bytes hash %s", count, #encoded, tostring(base.__uiAnimBytes), tostring(base.__uiAnimHash))
