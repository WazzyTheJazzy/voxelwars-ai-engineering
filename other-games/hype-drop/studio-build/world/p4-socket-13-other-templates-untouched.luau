assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 13 (read-only): proves the templates this task must not touch are as they were (report 09 walkthrough step 1): the eleven
-- Templates.Gear models keep their BasePart counts and identity-position pivots, Templates.Booth.DJDeck keeps 3 parts, ReplicatedStorage.Assets keeps its four folders
-- and GearPreview its eleven models. (The view clones of Gear.fireworks and Gear.jumbotrons made for the RB12 occlusion look were clones, destroyed with P4_View.)
local ServerStorage = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local want = { lightbars = 4, haze = 2, speakers = 4, confetti = 2, lasers = 2, ledpanels = 4, mirrorball = 2, sparks = 4, fireworks = 1, jumbotrons = 4, hologram = 2 }
local bad = {}
local gear = ServerStorage.Templates.Gear
for name, n in pairs(want) do
	local m = gear:FindFirstChild(name)
	local c = 0
	if m then
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then c += 1 end
		end
	end
	if c ~= n then bad[#bad + 1] = name .. " " .. c .. " want " .. n end
	local pv = m and m:GetPivot().Position.Magnitude or -1
	if pv > 1e-3 then bad[#bad + 1] = name .. " pivot moved " .. pv end
end
local dc = 0
for _, d in ipairs(ServerStorage.Templates.Booth.DJDeck:GetDescendants()) do
	if d:IsA("BasePart") then dc += 1 end
end
local kids = {}
for _, c in ipairs(RS.Assets:GetChildren()) do kids[#kids + 1] = c.Name end
table.sort(kids)
return string.format("Gear templates: %s | DJDeck BaseParts %d | ReplicatedStorage.Assets: %s (GearPreview holds %d)", #bad == 0 and "all 11 part counts and pivots as in report 09" or table.concat(bad, "; "), dc, table.concat(kids, ", "), #RS.Assets.GearPreview:GetChildren())
