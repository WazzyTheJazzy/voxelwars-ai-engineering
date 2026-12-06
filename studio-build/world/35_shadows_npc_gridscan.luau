-- W1: CastShadow discipline, PointLight.Shadows discipline, HubNpcSpot look attributes, read-only 3-grid wall scan.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local CS = game:GetService("CollectionService")
local map = workspace.Map
local off, total = 0, 0
for _, p in ipairs(map:GetDescendants()) do
	if p:IsA("BasePart") then
		total += 1
		local s = p.Size
		local tiny = s.X < 1 and s.Y < 1 and s.Z < 1
		local stone = p.Parent.Name == "HubIsland" and p.Name:match("^Stone%d$") ~= nil
		if (tiny or stone or p.Transparency >= 1) and p.CastShadow then p.CastShadow = false; off += 1 end
	end
end
local on, offL = 0, 0
for _, l in ipairs(map:GetDescendants()) do
	if l:IsA("PointLight") then
		local isPlaza = l.Parent.Name:match("^PlazaLamp_%d+_Lantern$") ~= nil and l.Parent.Parent.Name == "Plaza"
		if isPlaza then l.Shadows = true; on += 1 elseif l.Shadows then l.Shadows = false; offL += 1 end
	end
end
-- HubNpcSpot look attributes (Meta.Character.NpcLooks rows 1-3; TorsoColor/LegsColor kept until LobbyService stops reading them)
local looks = {
	Shop = { "Skin_Clay", "Hair_CurlyBrown", "Eyes_WideHazel" },
	Upgrades = { "Skin_Ash", "Hair_BuzzDark", "Eyes_NarrowGrey" },
	Locker = { "Skin_Frost", "Hair_LongBlonde", "Eyes_RoundBlue" },
}
local npc = 0
for _, s in ipairs(CS:GetTagged("HubNpcSpot")) do
	local l = looks[s:GetAttribute("Role")]
	if l then s:SetAttribute("LookSkin", l[1]); s:SetAttribute("LookHair", l[2]); s:SetAttribute("LookEyes", l[3]); npc += 1 end
end
-- read-only: textured wall-like parts whose long dimensions are not multiples of 3
local bad = {}
for _, p in ipairs(map:GetDescendants()) do
	if p:IsA("BasePart") and p:GetAttribute("BlockType") and p.Name:match("Wall") then
		local d = {}
		for _, v in ipairs({ p.Size.X, p.Size.Y, p.Size.Z }) do if v > 3 and math.abs(v / 3 - math.floor(v / 3 + 0.5)) > 0.01 then d[#d + 1] = v end end
		if #d > 0 then bad[#bad + 1] = p.Parent.Name .. "/" .. p.Name .. " " .. tostring(p.Size) end
	end
end
return string.format("parts %d, CastShadow off +%d; plaza shadow lights %d, other lights set false %d; npc spots %d; offgrid walls %d: %s", total, off, on, offL, npc, #bad, table.concat(bad, " | "))
