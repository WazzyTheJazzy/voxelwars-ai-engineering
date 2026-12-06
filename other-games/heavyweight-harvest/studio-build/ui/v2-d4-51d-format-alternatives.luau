-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 51d (Edit): for the two labels that overflow in some locales (51b, 51c), how wide are
-- candidate replacement date formats, over the same 19 locales x 39 time zones x the real instants, against the same boxes? Widths are the engine's own
-- (TextService.GetTextBoundsAsync, Nunito Heavy 14). Candidates for the stall's "Until ..." (box 101 px at 812x375 and 667x375): the shipped rule (ddd h A on the hour,
-- else ddd h:mm A), a 24-hour clock "ddd H:mm", and the date and hour "ddd H". Candidates for the banner's "Tend it once a day · Grand Weigh-Off ..." (box 265 px at
-- 667x375): the shipped "ddd D MMM", "D MMM" (no weekday) and "ddd D".
local TS = game:GetService("TextService")
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local LOCALES = { "en-us", "en-gb", "es-es", "es-mx", "fr-fr", "de-de", "it-it", "pt-br", "id-id", "pl-pl", "ru-ru", "tr-tr", "vi-vn", "th-th", "ja-jp", "ko-kr", "zh-cn", "zh-tw", "nl-nl" }
local ZONES = { -12, -11, -10, -9.5, -9, -8, -7, -6, -5, -4, -3.5, -3, -2, -1, 0, 1, 2, 3, 3.5, 4, 4.5, 5, 5.5, 5.75, 6, 6.5, 7, 8, 8.75, 9, 9.5, 10, 10.5, 11, 12, 12.75, 13, 13.75, 14 }
local FINALE = 1795888800
local SALE_ENDS = { 1793376000, 1793980800, 1794585600, 1795190400, FINALE }
local cache: { [string]: number } = {}
local function width(text: string): number
	local w = cache[text]
	if w == nil then
		local p = Instance.new("GetTextBoundsParams")
		p.Text = text
		p.Font = NH
		p.Size = 14
		p.Width = 100000
		w = TS:GetTextBoundsAsync(p).X
		cache[text] = w
	end
	return w
end
local out = {}
local function run(title: string, prefix: string, box: number, instants: { number }, formatFor: (DateTime) -> string)
	local worst, worstText, failing, total = 0, "", 0, 0
	for _, locale in LOCALES do
		for _, zone in ZONES do
			for _, t in instants do
				local dt = DateTime.fromUnixTimestamp(t + math.floor(zone * 3600))
				local ok, d = pcall(function() return dt:FormatUniversalTime(formatFor(dt), locale) end)
				if ok then
					total += 1
					local text = prefix .. d
					local w = width(text)
					if w > box then failing += 1 end
					if w > worst then worst, worstText = w, text end
				end
			end
		end
	end
	table.insert(out, string.format("%-44s box %3d px: %4d of %d overflow; widest %q = %d px", title, box, failing, total, worstText, worst))
end
local function shipped(dt: DateTime): string return if dt:ToUniversalTime().Minute == 0 then "ddd h A" else "ddd h:mm A" end
run("stall, shipped (ddd h A / ddd h:mm A)", "Until ", 101, SALE_ENDS, shipped)
run("stall, 24-hour (ddd H:mm)", "Until ", 101, SALE_ENDS, function() return "ddd H:mm" end)
run("stall, 24-hour on the hour (ddd H:00 -> ddd H)", "Until ", 101, SALE_ENDS, function(dt: DateTime) return if dt:ToUniversalTime().Minute == 0 then "ddd H" else "ddd H:mm" end)
run("stall, no weekday (h:mm A / h A)", "Until ", 101, SALE_ENDS, function(dt: DateTime) return if dt:ToUniversalTime().Minute == 0 then "h A" else "h:mm A" end)
run("banner, shipped (ddd D MMM)", "Tend it once a day · Grand Weigh-Off ", 265, { FINALE }, function() return "ddd D MMM" end)
run("banner, no weekday (D MMM)", "Tend it once a day · Grand Weigh-Off ", 265, { FINALE }, function() return "D MMM" end)
run("banner, weekday and day (ddd D)", "Tend it once a day · Grand Weigh-Off ", 265, { FINALE }, function() return "ddd D" end)
return table.concat(out, "\n")
