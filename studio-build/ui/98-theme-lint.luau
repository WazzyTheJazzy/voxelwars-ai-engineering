-- 98-theme-lint.luau (VoxelWars cartoon UI round, rollout, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Reads only. Lists any Arcade or PressStart2P font left on saved GUI,
-- and any label with text that uses neither LuckiestGuy nor FredokaOne. ServerStorage.UIBackup_Pixel is the old look, so it is skipped.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)

local SG = game:GetService("StarterGui")
local BANNED = { "Arcade", "PressStart2P" }
local ALLOWED = { "LuckiestGuy", "FredokaOne" }

local checked, banned, other = 0, {}, {}
for _, gui in SG:GetChildren() do
	for _, inst in gui:GetDescendants() do
		if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
			checked += 1
			local family = inst.FontFace.Family
			local isBanned = false
			for _, name in BANNED do
				if family:find(name, 1, true) then
					isBanned = true
				end
			end
			if isBanned then
				table.insert(banned, inst:GetFullName() .. " (" .. family .. ")")
			elseif inst.Text ~= "" then
				local fine = false
				for _, name in ALLOWED do
					if family:find(name, 1, true) then
						fine = true
					end
				end
				if not fine then
					table.insert(other, inst:GetFullName() .. " (" .. family .. ")")
				end
			end
		end
	end
end
return string.format("theme lint: %d text objects, %d banned font, %d other font with text%s%s", checked, #banned, #other,
	if #banned > 0 then "\nBANNED:\n" .. table.concat(banned, "\n") else "",
	if #other > 0 then "\nOTHER:\n" .. table.concat(other, "\n") else "")
