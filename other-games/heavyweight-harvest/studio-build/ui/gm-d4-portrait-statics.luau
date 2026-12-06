assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- gm-d4-portrait-statics (Game Master, report 111 #4): every GUI image that carries a PortraitKey and still holds an older id
-- (a stand-in or a superseded face) gets the id Config.Portraits now names. Blank images stay blank (scripts fill them).
-- Ran 2026-10-15 ~19:30 UTC in Edit: changed 6 (SeasonGui.FacePicker.Faces.Face1..6.Portrait, the superseded first face ids
-- to the re-rendered ones), left blank 9.
local P = loadstring(game:GetService("ReplicatedStorage").Shared.Config.Portraits.Source)()
local function idFor(key: string): number?
	local parts = string.split(key, ".")
	if parts[1] == "Items" then return P.Items[parts[2]] end
	if parts[1] == "Crops" then local c = P.Crops[parts[2]] return c and c[parts[3]] end
	return nil
end
local changed, blank = {}, {}
for _, root in { game:GetService("StarterGui"), game:GetService("ReplicatedStorage"), workspace } do
	for _, d in root:GetDescendants() do
		local key = d:GetAttribute("PortraitKey")
		if key and (d:IsA("ImageLabel") or d:IsA("ImageButton")) then
			local gui: any = d
			local id = idFor(key)
			local img: string = gui.Image
			local want = "rbxassetid://" .. tostring(id)
			if id and img ~= want then
				if img == "" then
					table.insert(blank, d.Name .. "(" .. key .. ")")
				else
					local path = string.gsub(d:GetFullName(), "^StarterGui%.", "")
					table.insert(changed, path .. " " .. string.gsub(img, "rbxassetid://", "") .. " -> " .. tostring(id))
					gui.Image = want
				end
			end
		end
	end
end
return string.format("changed %d | left blank %d: %s\n%s", #changed, #blank, table.concat(blank, ", "), table.concat(changed, "\n"))
