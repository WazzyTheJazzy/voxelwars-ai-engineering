assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-118-growersign-read.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; Edit via execute_luau; READ ONLY)
-- Why the growers' bed-sign overlay shows "Bert's...", "Fair..." and "Tended 25..." in the card captures: the GrowerSign SurfaceGui (ReplicatedStorage.Assets.Ui.GrowerSign, which GrowerBeds clones onto each giant)
-- against the server's SignGui on Bed1.BedSign: every descendant that is a GuiObject, with its class, size, text, font, text size, wrapping, scaling and truncation; the SurfaceGui's own canvas settings; the
-- BedSign part's face and size. Nothing is changed.
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function describe(root: Instance, label: string)
	table.insert(out, label .. ": " .. root:GetFullName() .. " (" .. root.ClassName .. ")")
	if root:IsA("SurfaceGui") then
		table.insert(out, string.format("  SurfaceGui: Face %s, SizingMode %s, PixelsPerStud %s, CanvasSize (%.0f, %.0f), LightInfluence %.2f, AlwaysOnTop %s, MaxDistance %.0f, ZOffset %s, ClipsDescendants %s", tostring(root.Face), tostring(root.SizingMode), tostring(root.PixelsPerStud), root.CanvasSize.X, root.CanvasSize.Y, root.LightInfluence, tostring(root.AlwaysOnTop), root.MaxDistance, tostring(root.ZOffset), tostring(root.ClipsDescendants)))
	end
	for _, d in root:GetDescendants() do
		if d:IsA("GuiObject") then
			local abs = d.AbsoluteSize
			local line = string.format("  %s (%s) size scale (%.2f, %.2f) offset (%d, %d) abs (%.0f, %.0f)", d:GetFullName():sub(#root:GetFullName() + 2), d.ClassName, d.Size.X.Scale, d.Size.Y.Scale, d.Size.X.Offset, d.Size.Y.Offset, abs.X, abs.Y)
			if d:IsA("TextLabel") then
				line ..= string.format(" text %q, font %s, TextSize %d, TextScaled %s, TextWrapped %s, TextTruncate %s, TextXAlignment %s, MaxVisibleGraphemes %d", d.Text, d.FontFace.Family:match("[^/]+$") or tostring(d.Font), d.TextSize, tostring(d.TextScaled), tostring(d.TextWrapped), tostring(d.TextTruncate), tostring(d.TextXAlignment), d.MaxVisibleGraphemes)
			end
			table.insert(out, line)
		elseif d:IsA("UITextSizeConstraint") then
			table.insert(out, string.format("  %s (UITextSizeConstraint) min %d max %d", d:GetFullName():sub(#root:GetFullName() + 2), d.MinTextSize, d.MaxTextSize))
		end
	end
end
local tpl = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui") and RS.Assets.Ui:FindFirstChild("GrowerSign")
if tpl then
	describe(tpl, "template")
else
	table.insert(out, "no ReplicatedStorage.Assets.Ui.GrowerSign")
end
local bed1 = workspace.Map.FestivalField.PrizeBeds:FindFirstChild("Bed1")
local sign = bed1 and bed1:FindFirstChild("BedSign")
local signGui = sign and sign:FindFirstChild("SignGui")
if signGui then
	describe(signGui, "server sign on Bed1.BedSign")
end
if sign then
	table.insert(out, string.format("BedSign part: size (%.1f, %.1f, %.2f), class %s", sign.Size.X, sign.Size.Y, sign.Size.Z, sign.ClassName))
end
return table.concat(out, "\n")
