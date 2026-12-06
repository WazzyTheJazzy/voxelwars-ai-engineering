-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 51e (Edit): which (time zone, sale end) combinations make the stall card's "Until ..." line overflow
-- its 101 px box (812x375 and 667x375) in en-us, using the client's own rule (Client.Stall: "ddd h A" when the local minute is 0, else "ddd h:mm A"). Widths are the
-- engine's own (TextService.GetTextBoundsAsync, Nunito Heavy 14, the floor of the label's UITextSizeConstraint). The instants are the real sale ends: Fri 30 Oct, 6 Nov,
-- 13 Nov and 20 Nov 16:00 UTC and the encore's end, the Grand Weigh-Off, Sat 28 Nov 18:00 UTC. A time zone is emulated by shifting the instant by its offset.
local TS = game:GetService("TextService")
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local ZONES = { { -12, "UTC-12" }, { -11, "UTC-11" }, { -10, "UTC-10" }, { -9.5, "UTC-9:30 (Marquesas)" }, { -9, "UTC-9" }, { -8, "UTC-8" }, { -7, "UTC-7" }, { -6, "UTC-6" }, { -5, "UTC-5" }, { -4, "UTC-4" }, { -3.5, "UTC-3:30 (Newfoundland)" }, { -3, "UTC-3" }, { -2, "UTC-2" }, { -1, "UTC-1" }, { 0, "UTC" }, { 1, "UTC+1" }, { 2, "UTC+2" }, { 3, "UTC+3" }, { 3.5, "UTC+3:30 (Iran)" }, { 4, "UTC+4" }, { 4.5, "UTC+4:30 (Afghanistan)" }, { 5, "UTC+5" }, { 5.5, "UTC+5:30 (India)" }, { 5.75, "UTC+5:45 (Nepal)" }, { 6, "UTC+6" }, { 6.5, "UTC+6:30 (Myanmar)" }, { 7, "UTC+7" }, { 8, "UTC+8" }, { 8.75, "UTC+8:45 (Eucla)" }, { 9, "UTC+9" }, { 9.5, "UTC+9:30 (Adelaide)" }, { 10, "UTC+10" }, { 10.5, "UTC+10:30 (Lord Howe)" }, { 11, "UTC+11" }, { 12, "UTC+12" }, { 12.75, "UTC+12:45 (Chatham)" }, { 13, "UTC+13" }, { 13.75, "UTC+13:45" }, { 14, "UTC+14" } }
local ENDS = { { 1793376000, "Fri 30 Oct" }, { 1793980800, "Fri 6 Nov" }, { 1794585600, "Fri 13 Nov" }, { 1795190400, "Fri 20 Nov" }, { 1795888800, "Sat 28 Nov (finale)" } }
local BOX = 101
local out = {}
local widest, widestText = 0, ""
local over = 0
for _, z in ZONES do
	for _, e in ENDS do
		local dt = DateTime.fromUnixTimestamp(e[1] + math.floor(z[1] * 3600))
		local format = if dt:ToUniversalTime().Minute == 0 then "ddd h A" else "ddd h:mm A"
		local text = "Until " .. dt:FormatUniversalTime(format, "en-us")
		local p = Instance.new("GetTextBoundsParams")
		p.Text = text
		p.Font = NH
		p.Size = 14
		p.Width = 100000
		local w = TS:GetTextBoundsAsync(p).X
		if w > widest then widest, widestText = w, text end
		if w > BOX then
			over += 1
			table.insert(out, string.format("  %-26s sale end %-20s -> %-22q %d px (%d over)", z[2], e[2], text, w, w - BOX))
		end
	end
end
table.insert(out, 1, string.format("en-us, %d zones x %d sale ends = %d combinations: %d overflow the %d px box; widest %q = %d px", #ZONES, #ENDS, #ZONES * #ENDS, over, BOX, widestText, widest))
return table.concat(out, "\n")
