-- W2 look-pass fix round (voxelwars fidelity build 1, experience-designer-look-2 issues #6, #7, #10). Run LAST, after 36.
-- Needs only plain Instance calls (no _G.VW). Re-run safe: absolute positions and sizes, existing names skipped,
-- skin() touches a part only while it has no MaterialVariant.
--   #6  keeper sightlines: ShopStall and UpgradesStall counters 4.0 -> 3.0 tall (top 204.9 with the trim), counter goods
--       removed or lowered to about 0.8, awning front edge pulled from x 35 (rows B and C reached x 32) to x 39.
--   #7  flat plastic props -> VW_ block variants, keeping each part's Color as the tint; ShopStall counter goods become
--       ServerStorage.ItemModels clones with ReplicatedStorage.Assets.ItemSkins textures.
--   #10 neon lamps and the portal are NOT touched (final lighting only exists at run time): recheck in a play capture.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local MS, RS, SS = game:GetService("MaterialService"), game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local map = workspace.Map
local shop, upg = map.ShopStall, map.UpgradesStall

local function at(p, x, y, z) p.Position = Vector3.new(x or p.Position.X, y or p.Position.Y, z or p.Position.Z) end
local function each(zone, pattern, fn)
	local n = 0
	for _, p in ipairs(zone:GetDescendants()) do
		if p:IsA("BasePart") and p.Name:match(pattern) then
			fn(p)
			n += 1
		end
	end
	return n
end

-- A1. counters: a 6-stud keeper stands behind a 4.4-stud counter and only the head shows. 3.0 tall plus the 0.4 trim keeps the torso visible.
local function lowerCounter(z)
	local c, t = z.Counter, z.CounterTrim
	c.Size = Vector3.new(c.Size.X, 3, c.Size.Z)
	at(c, nil, 203)
	at(t, nil, 204.7)
end
lowerCounter(shop)
lowerCounter(upg)
for _, n in ipairs({ "CounterCornerN", "CounterCornerS" }) do
	local p = shop[n]
	p.Size = Vector3.new(p.Size.X, 3.4, p.Size.Z)
	at(p, nil, 203.2)
end
for i, y in ipairs({ 202.2, 203.2, 204.2 }) do at(shop["CounterBand_" .. i], nil, y) end
each(upg, "^CounterIngot_%d+$", function(p) at(p, nil, 205.0) end)
at(upg.Anvil.AnvilBase, nil, 205.3) -- the counter anvil lives in UpgradesStall.Anvil
at(upg.Anvil.AnvilTop, nil, 206.1)
at(upg.Anvil.AnvilHorn, nil, 206.1)

-- A2. awnings: front edge to x 39 (the AwningA / Awning row is 3 wide at x 40.5), valance and poles move with it.
each(shop, "^AwningB_%d+$", function(p) p:Destroy() end)
each(shop, "^AwningRowC_%d+$", function(p) p:Destroy() end)
each(shop, "^AwningA_%d+$", function(p)
	p.Size = Vector3.new(3, p.Size.Y, p.Size.Z)
	at(p, 40.5)
end)
each(shop, "^ValanceFlap_%d+$", function(p) at(p, 39.2, 208.95) end)
at(shop.AwningPoleN, 39.8)
at(shop.AwningPoleS, 39.8)
each(upg, "^Awning_%d+$", function(p)
	p.Size = Vector3.new(3, p.Size.Y, p.Size.Z)
	at(p, 40.5)
end)
each(upg, "^ValanceFlap_%d+$", function(p) at(p, 39.2, 208.75) end)
at(upg.AwningPoleN, 39.8)
at(upg.AwningPoleS, 39.8)

-- A3. ShopStall counter goods: the two nearest the keeper (z -16.4, -13.6) go; the other four become item meshes, about 0.8 tall, tilted 30 degrees toward the player.
for _, n in ipairs({ "CounterGoods_3", "CounterGoods_4" }) do
	local p = shop:FindFirstChild(n)
	if p then p:Destroy() end
end
local ITEM_SCALE, TILT, TRIM_TOP = 0.5, math.rad(30), 204.9
local slots = {
	{ "CounterGoods_1", "Sword", "IronSword", -22 }, { "CounterGoods_2", "Bow", nil, -19.2 },
	{ "CounterGoods_5", "Pickaxe", "IronPickaxe", -10.8 }, { "CounterGoods_6", "Sword", "StoneSword", -8 },
}
local models = SS:FindFirstChild("ItemModels")
local skins = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("ItemSkins")
local itemsMade = 0
for _, s in ipairs(slots) do
	local name, model, skinId, z = s[1], s[2], s[3], s[4]
	local m = shop:FindFirstChild(name)
	if m and not m:IsA("MeshPart") then
		m:Destroy()
		m = nil
	end
	local src = models and models:FindFirstChild(model)
	if not m and src and src:IsA("MeshPart") then
		m = src:Clone()
		m.Name = name
		m.Size = src.Size * ITEM_SCALE
		m.Anchored, m.CanCollide, m.CanQuery, m.CanTouch, m.CastShadow = true, false, false, false, false
		local carrier = skinId and skins and skins:FindFirstChild(skinId)
		if carrier and carrier:IsA("Decal") then m.TextureID = carrier.Texture end
		m.Parent = shop
		itemsMade += 1
	end
	if m then -- the face the mesh shows toward -X (the player) is the one whose art is not mirrored: local X runs along -Z
		local lift = (m.Size.Y / 2) * math.sin(TILT) + (m.Size.Z / 2) * math.cos(TILT) - 0.03
		m.CFrame = CFrame.fromMatrix(Vector3.new(46, TRIM_TOP + lift, z), Vector3.new(0, 0, -1), Vector3.new(math.cos(TILT), math.sin(TILT), 0))
	end
end

-- B. block variants. Part.Color stays as the tint (an orange pumpkin stays orange). A part that already has a variant is left alone.
local function skin(p, variant, hex, mul)
	local v = MS:FindFirstChild(variant)
	if not v or p.MaterialVariant ~= "" then return 0 end
	p.Material = v.BaseMaterial
	p.MaterialVariant = variant
	if hex then
		p.Color = Color3.fromHex(hex)
	elseif mul then
		local c = p.Color
		p.Color = Color3.new(math.min(c.R * mul, 1), math.min(c.G * mul, 1), math.min(c.B * mul, 1))
	end
	p:SetAttribute("BlockType", (variant:gsub("^VW_", "")))
	return 1
end
local skinned = 0
local function apply(zone, pattern, variant, hex, mul)
	each(zone, pattern, function(p) skinned += skin(p, variant, hex, mul) end)
end

local STEM = "#5F8F3A" -- the leaf art averages about 0.7, so this lands near the old #4A6B2A
for _, zn in ipairs({ "Plaza", "Decor", "Garden" }) do
	local z = map[zn]
	apply(z, "^Pumpkin_%d+$", "VW_Wool")
	apply(z, "^PatchPumpkin_%d+$", "VW_Wool")
	apply(z, "^PumpkinRidge[AB]_%d+$", "VW_Wool")
	apply(z, "^PumpkinStem_%d+$", "VW_Leaves", STEM)
	apply(z, "^PatchStem_%d+$", "VW_Leaves", STEM)
	apply(z, "^PumpkinLeaf[AB]_%d+$", "VW_Leaves", STEM)
	apply(z, "^PatchLeaf_%d+$", "VW_Leaves", STEM)
end
local pad = map.SpawnPad -- the gold slab under the spawn, its bevel and the three floor arrows (Quartz is the light base, so the gold tint holds)
apply(pad, "^GoldTile$", "VW_Quartz")
apply(pad, "^GoldBevel[NESW]$", "VW_Quartz")
apply(pad, "^ArrowDash_%d+$", "VW_Quartz")
apply(shop, "^AwningA_%d+$", "VW_Wool")
apply(shop, "^ValanceFlap_%d+$", "VW_Wool")
apply(shop, "^Sack_%d+$", "VW_Wool")
apply(shop, "^ShelfGoodsLow_%d+$", "VW_Wool")
apply(shop, "^ShelfGoodsHigh_%d+$", "VW_Wool")
apply(upg, "^Awning_%d+$", "VW_Wool")
apply(upg, "^ValanceFlap_%d+$", "VW_Wool")
apply(upg, "^CounterIngot_%d+$", "VW_Quartz")
for _, n in ipairs({ "AnvilBase", "AnvilTop", "AnvilHorn", "AnvilFoot", "AnvilWaist", "AnvilFace", "AnvilHornTip" }) do
	skinned += skin(upg:FindFirstChild(n, true), "VW_Cobble", nil, 1.7) -- same lift the dstone palette row uses (#5E5E66 -> #A0A0A8)
end
for _, zn in ipairs({ "SpawnPad", "Plaza", "Walkways", "Spine", "CrateStage", "LeaderboardRow" }) do
	apply(map[zn], "Lamp.*_Post$", "VW_Log", "#FFFFFF")
	apply(map[zn], "Lamp.*_Cap$", "VW_Brick", "#FFFFFF")
end

local total = 0
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") then total += 1 end
end
return string.format("items=%d skinned=%d mapParts=%d", itemsMade, skinned, total)
