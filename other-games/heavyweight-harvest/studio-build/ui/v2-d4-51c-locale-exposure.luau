-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 51c (Edit): how many (locale, time zone, season instant) combinations make the two labels
-- that failed in chunk 51b overflow. Widths are the engine's own (TextService.GetTextBoundsAsync, Nunito Heavy 14, the floor of the labels' UITextSizeConstraint)
-- against the box widths measured in 51b: the stall card's UntilLabel 107 px at 844x390 and 101 px at 812x375 and 667x375, and the PrizeBanner's DetailLabel
-- 286 / 275 / 265 px at 844x390 / 812x375 / 667x375. Strings: "Until " .. date for the sale ends (the client's stall rule: "ddd h A" on the hour, else
-- "ddd h:mm A"), and "Tend it once a day · Grand Weigh-Off " .. date ("ddd D MMM") for the finale. 19 locales, 39 time zones (the instant shifted by the offset).
local TS = game:GetService("TextService")
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local LOCALES = { "en-us", "en-gb", "es-es", "es-mx", "fr-fr", "de-de", "it-it", "pt-br", "id-id", "pl-pl", "ru-ru", "tr-tr", "vi-vn", "th-th", "ja-jp", "ko-kr", "zh-cn", "zh-tw", "nl-nl" }
local ZONES = { -12, -11, -10, -9.5, -9, -8, -7, -6, -5, -4, -3.5, -3, -2, -1, 0, 1, 2, 3, 3.5, 4, 4.5, 5, 5.5, 5.75, 6, 6.5, 7, 8, 8.75, 9, 9.5, 10, 10.5, 11, 12, 12.75, 13, 13.75, 14 }
local FINALE = 1795888800
local SALE_ENDS = { 1793376000, 1793980800, 1794585600, 1795190400, FINALE }
local widthCache: { [string]: number } = {}
local function width(text: string): number
	local w = widthCache[text]
	if w == nil then
		local p = Instance.new("GetTextBoundsParams")
		p.Text = text
		p.Font = NH
		p.Size = 14
		p.Width = 100000
		w = TS:GetTextBoundsAsync(p).X
		widthCache[text] = w
	end
	return w
end
local function dateText(dt: DateTime, format: string, locale: string): string?
	local ok, text = pcall(function() return dt:FormatUniversalTime(format, locale) end)
	return if ok then text else nil
end
local out = {}
-- 1. the stall's UntilLabel
local until_ = { { "844x390", 107 }, { "812x375 and 667x375", 101 } }
for _, box in until_ do
	local perLocale: { [string]: { number } } = {}
	local total, failing = 0, 0
	local worst, worstText = 0, ""
	for _, locale in LOCALES do
		for _, zone in ZONES do
			for _, t in SALE_ENDS do
				local dt = DateTime.fromUnixTimestamp(t + math.floor(zone * 3600))
				local format = if dt:ToUniversalTime().Minute == 0 then "ddd h A" else "ddd h:mm A"
				local d = dateText(dt, format, locale)
				if d then
					local text = "Until " .. d
					local w = width(text)
					total += 1
					if w > box[2] then
						failing += 1
						perLocale[locale] = perLocale[locale] or { 0, 0 }
						perLocale[locale][1] += 1
						if w > worst then worst, worstText = w, text end
					end
				end
			end
		end
	end
	local parts = {}
	for locale, c in perLocale do table.insert(parts, string.format("%s %d", locale, c[1])) end
	table.sort(parts)
	table.insert(out, string.format("stall UntilLabel at %s (box %d px): %d of %d (locale, zone, instant) combinations overflow; by locale: %s; widest %q = %d px", box[1], box[2], failing, total, if #parts == 0 then "none" else table.concat(parts, ", "), worstText, worst))
end
-- English only, every zone and instant: the widest "Until ..." text
do
	local worst, worstText = 0, ""
	for _, zone in ZONES do
		for _, t in SALE_ENDS do
			local dt = DateTime.fromUnixTimestamp(t + math.floor(zone * 3600))
			local d = dateText(dt, if dt:ToUniversalTime().Minute == 0 then "ddd h A" else "ddd h:mm A", "en-us")
			if d and width("Until " .. d) > worst then worst, worstText = width("Until " .. d), "Until " .. d end
		end
	end
	table.insert(out, string.format("stall UntilLabel, en-us over all 39 zones and 5 sale ends: widest %q = %d px at 14 px (the box is 101 px at 667x375)", worstText, worst))
end
-- 2. the banner's DetailLabel
for _, box in { { "844x390", 286 }, { "812x375", 275 }, { "667x375", 265 } } do
	local perLocale: { [string]: number } = {}
	local total, failing = 0, 0
	local worst, worstText = 0, ""
	for _, locale in LOCALES do
		for _, zone in ZONES do
			local dt = DateTime.fromUnixTimestamp(FINALE + math.floor(zone * 3600))
			local d = dateText(dt, "ddd D MMM", locale)
			if d then
				local text = "Tend it once a day · Grand Weigh-Off " .. d
				local w = width(text)
				total += 1
				if w > box[2] then
					failing += 1
					perLocale[locale] = (perLocale[locale] or 0) + 1
					if w > worst then worst, worstText = w, text end
				end
			end
		end
	end
	local parts = {}
	for locale, c in perLocale do table.insert(parts, string.format("%s %d", locale, c)) end
	table.sort(parts)
	table.insert(out, string.format("banner DetailLabel at %s (box %d px): %d of %d (locale, zone) combinations overflow; by locale: %s; widest %q = %d px", box[1], box[2], failing, total, if #parts == 0 then "none" else table.concat(parts, ", "), worstText, worst))
end
do
	local worst, worstText = 0, ""
	for _, zone in ZONES do
		local dt = DateTime.fromUnixTimestamp(FINALE + math.floor(zone * 3600))
		local d = dateText(dt, "ddd D MMM", "en-us")
		local text = "Tend it once a day · Grand Weigh-Off " .. d
		if d and width(text) > worst then worst, worstText = width(text), text end
	end
	table.insert(out, string.format("banner DetailLabel, en-us over all 39 zones: widest %q = %d px at 14 px (the box is 265 px at 667x375)", worstText, worst))
end
return table.concat(out, "\n")
