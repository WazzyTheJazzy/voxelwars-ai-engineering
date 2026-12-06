-- d41-119-play-signfix.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; execute_luau with datamodel_type "Client" in a play session; needs _G.WB148 (d41-113); client-local; no place assert: it writes nothing to the place)
-- Adds WB148.signfix(on) to the installed capture kit. The growers' bed-sign overlay (ReplicatedStorage.Assets.Ui.GrowerSign) is authored for an 800 x 600 canvas (OwnerLabel 52, GrowerMark 32, DaysLabel 44 px) but
-- lands on the 6 x 3 stud BedSign at 80 px per stud, a 480 x 240 canvas, so its words read "Rosie's...", "Fair..." and "Tended 30..." (d41-118 reads the properties). signfix(true) sets each label's TextSize to
-- 0.6 of the template's (the canvas ratio 480 / 800), client-side only, so a frame can show the words the sign is meant to read; signfix(false) puts the template's sizes back. A frame taken with it on is a
-- picture of a sized overlay, not of the game as installed, and its file name says so. Nothing is written to the Edit datamodel; the play session's copy goes when play stops.
-- (Superseded by d41-121 after d41-120 measured the cause: this version, run once in the second card session, still left "Mabel's Prize..." and "Fair..." truncated. The one frame it made is not delivered.)
local WB: any = (_G :: any).WB148
assert(WB, "install d41-113 first")
WB.signSeen = WB.signSeen or {}
function WB.signfix(on: boolean): string
	local fx = workspace:FindFirstChild("ClientFx")
	local gf = if fx then fx:FindFirstChild("Growers") else nil
	if gf == nil then
		return "no ClientFx.Growers"
	end
	local n = 0
	for _, m in gf:GetChildren() do
		local sign = m:FindFirstChild("Sign")
		local panel = if sign then sign:FindFirstChild("Panel") else nil
		if panel then
			for _, name in { "OwnerLabel", "GrowerMark", "DaysLabel" } do
				local label = panel:FindFirstChild(name)
				if label and label:IsA("TextLabel") then
					if WB.signSeen[label] == nil then
						WB.signSeen[label] = label.TextSize
					end
					label.TextSize = if on then math.floor(WB.signSeen[label] * 0.6) else WB.signSeen[label]
					n += 1
				end
			end
		end
	end
	return n .. " sign labels " .. (if on then "sized x0.6 (the template's canvas is 800 x 600, the board 480 x 240)" else "back to the template's sizes")
end
return "WB148.signfix ready"
