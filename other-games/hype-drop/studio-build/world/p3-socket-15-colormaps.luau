assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (correction run), chunk 15: three colour-map swaps, Body.SurfaceAppearance.ColorMap and nothing else.
--   Assets.Crowd.FanRig_D  132448653200123 (never loaded) -> 102867358556096 (new gold outfit, SHORT sleeves)
--   Assets.Crowd.FanPose_B  79672774248025 (never loaded) -> 102781837473948 (same cyan art, re-encoded)
--   Assets.Crowd.FanPose_C 118862509293732               -> 112622644834321 (new violet outfit: short sleeves, deep brown arms)
-- Reads back every SurfaceAppearance property before and after (only ColorMap may differ) and preloads each new id through an
-- ImageLabel and through the SurfaceAppearance itself (ContentProvider:PreloadAsync reports an AssetFetchStatus per id).
local ContentProvider = game:GetService("ContentProvider")
local crowd = game:GetService("ReplicatedStorage").Assets.Crowd
local SWAPS = {
	{ name = "FanRig_D", expectedOld = "rbxassetid://132448653200123", new = "rbxassetid://102867358556096" },
	{ name = "FanPose_B", expectedOld = "rbxassetid://79672774248025", new = "rbxassetid://102781837473948" },
	{ name = "FanPose_C", expectedOld = "rbxassetid://118862509293732", new = "rbxassetid://112622644834321" },
}
local FIELDS = { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap", "AlphaMode" }

local function signature(appearance: SurfaceAppearance): { [string]: string }
	local values = {}
	for _, field in FIELDS do
		values[field] = tostring((appearance :: any)[field])
	end
	return values
end

local out = {}
for _, swap in SWAPS do
	local template = crowd:FindFirstChild(swap.name)
	assert(template, "template " .. swap.name .. " missing")
	local body = template:FindFirstChild("Body")
	assert(body, swap.name .. " has no Body")
	local appearance = body:FindFirstChildOfClass("SurfaceAppearance")
	assert(appearance, swap.name .. ".Body has no SurfaceAppearance")
	local before = signature(appearance)
	assert(before.ColorMap == swap.expectedOld, string.format("%s.Body.SurfaceAppearance.ColorMap is %s, expected %s: not touching it", swap.name, before.ColorMap, swap.expectedOld))
	appearance.ColorMap = swap.new
	local after = signature(appearance)
	local changed = {}
	for _, field in FIELDS do
		if before[field] ~= after[field] then
			table.insert(changed, field)
		end
	end
	-- preload: through an ImageLabel (the typed route used for the first Phase 3 ids) and through the SurfaceAppearance
	local statuses = {}
	local label = Instance.new("ImageLabel")
	label.Name = "P3_ColorMapProbe"
	label.Image = swap.new
	ContentProvider:PreloadAsync({ label }, function(contentId: string, status: Enum.AssetFetchStatus)
		table.insert(statuses, "ImageLabel " .. contentId .. " " .. status.Name)
	end)
	label:Destroy()
	ContentProvider:PreloadAsync({ appearance }, function(contentId: string, status: Enum.AssetFetchStatus)
		if contentId == swap.new then
			table.insert(statuses, "SurfaceAppearance " .. contentId .. " " .. status.Name)
		end
	end)
	table.insert(out, string.format("%s.Body.SurfaceAppearance.ColorMap: %s -> read back %s | changed fields: %s | NormalMap %s RoughnessMap %s MetalnessMap %s AlphaMode %s | preload: %s",
		swap.name, before.ColorMap, after.ColorMap, table.concat(changed, ","), after.NormalMap, after.RoughnessMap, after.MetalnessMap, after.AlphaMode, table.concat(statuses, "; ")))
end
return table.concat(out, "\n")
