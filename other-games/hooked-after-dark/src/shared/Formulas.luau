--[[
	Formulas — pure math shared by server (authoritative) and client (display only).
]]

local Config = require(script.Parent.Config)
local FishData = require(script.Parent.FishData)

local Formulas = {}

---------------------------------------------------------------------------
-- capacity / multipliers
---------------------------------------------------------------------------
function Formulas.capacity(bagLevel: number, hasBagPass: boolean): number
	local bag = Config.Bags[bagLevel] or Config.Bags[1]
	return bag.capacity + (if hasBagPass then Config.PASS_BAG_BONUS else 0)
end

function Formulas.aquariumSlots(slotUpgrades: number, hasPass: boolean): number
	return math.min(Config.AQUARIUM_MAX_SLOTS, Config.AQUARIUM_BASE_SLOTS + slotUpgrades * 2) + (if hasPass then Config.PASS_AQUARIUM_BONUS else 0)
end

-- Money multiplier for selling AND aquarium income.
function Formulas.moneyMult(rebirths: number, hasDoubleMoney: boolean): number
	return (1 + rebirths * Config.REBIRTH_INCOME_BONUS) * (if hasDoubleMoney then 2 else 1)
end
Formulas.sellMult = Formulas.moneyMult

function Formulas.luck(rodIndex: number, boostActive: boolean): number
	local rod = Config.Rods[rodIndex] or Config.Rods[1]
	return rod.luck * (if boostActive then Config.LUCK_BOOST_MULT else 1)
end

---------------------------------------------------------------------------
-- +1 power
---------------------------------------------------------------------------
function Formulas.powerPerSecond(rodIndex: number, rebirths: number, hasDoublePower: boolean): number
	local rod = Config.Rods[rodIndex] or Config.Rods[1]
	return Config.POWER_PER_SECOND * rod.powerMult * (1 + rebirths) * (if hasDoublePower then 2 else 1)
end

function Formulas.castDistance(power: number): number
	return math.min(Config.CAST_MAX, Config.CAST_BASE + Config.CAST_K * math.sqrt(math.max(0, power)))
end

-- Power needed to reach a cast distance (inverse of castDistance).
function Formulas.powerForDistance(distance: number): number
	local d = math.max(0, distance - Config.CAST_BASE) / Config.CAST_K
	return d * d
end

function Formulas.zoneIndex(distance: number): number
	local index = 1
	for i, zone in Config.Zones do
		if distance >= zone.from then
			index = i
		end
	end
	return index
end

function Formulas.rebirthPower(rebirths: number): number
	return math.floor(Config.REBIRTH_POWER_BASE * Config.REBIRTH_POWER_GROWTH ^ rebirths)
end
Formulas.rebirthCost = Formulas.rebirthPower

---------------------------------------------------------------------------
-- fish value
---------------------------------------------------------------------------
function Formulas.mutation(id: string?): any
	if not id then
		return nil
	end
	for _, m in Config.Mutations do
		if m.id == id then
			return m
		end
	end
	return nil
end

-- Coins per second this fish earns in an aquarium (before the player's money multiplier).
function Formulas.fishIncome(fishId: string, kg: number, caughtAtNight: boolean, mutation: string?): number
	local fish = FishData.byId[fishId]
	if not fish then
		return 0
	end
	local v = fish.income * (kg / fish.avgKg)
	if caughtAtNight then
		v *= Config.NIGHT_VALUE_MULT
	end
	local m = Formulas.mutation(mutation)
	if m then
		v *= m.mult
	end
	return v
end

function Formulas.fishValue(fishId: string, kg: number, caughtAtNight: boolean, mutation: string?): number
	return Formulas.fishIncome(fishId, kg, caughtAtNight, mutation) * Config.SELL_SECONDS
end

function Formulas.sellValue(fishId: string, kg: number, caughtAtNight: boolean, mult: number, mutation: string?): number
	return math.max(1, math.floor(Formulas.fishValue(fishId, kg, caughtAtNight, mutation) * mult))
end

-- Mutation roll (server). Rarest first. `mult` boosts all chances, `rainbowMult` the Rainbow
-- chance (the waterfall ledges use these: climb higher for better mutations).
function Formulas.rollMutation(isNight: boolean, rng: Random, mult: number?, rainbowMult: number?): string?
	for i = #Config.Mutations, 1, -1 do
		local m = Config.Mutations[i]
		local chance = m.chance * (if m.rainbow then (rainbowMult or 1) else (mult or 1))
		if (not m.nightOnly or isNight) and rng:NextNumber() < chance then
			return m.id
		end
	end
	return nil
end

---------------------------------------------------------------------------
-- +1 jump (the waterfall climb)
---------------------------------------------------------------------------
function Formulas.jumpHeight(power: number): number
	return math.min(Config.JUMP_MAX, Config.JUMP_BASE + Config.JUMP_K * math.sqrt(math.max(0, power)))
end

-- Humanoid.JumpPower that reaches jumpHeight(power) under Config.GRAVITY.
function Formulas.jumpPower(power: number): number
	return math.sqrt(2 * Config.GRAVITY * Formulas.jumpHeight(power))
end

-- Power needed to jump `height` studs.
function Formulas.powerForJump(height: number): number
	local d = math.max(0, height - Config.JUMP_BASE) / Config.JUMP_K
	return d * d
end

-- Height the player must jump to get from ledge i-1 onto ledge i (with 1 stud of margin).
function Formulas.ledgeGap(i: number): number
	local prev = if i > 1 then Config.Ledges[i - 1].height else 0
	return Config.Ledges[i].height - prev + 1
end

function Formulas.questCoins(base: number, rebirths: number): number
	return math.floor(base * (1 + rebirths * Config.QUEST_REBIRTH_SCALE))
end

---------------------------------------------------------------------------
-- misc
---------------------------------------------------------------------------
function Formulas.today(): number
	return math.floor(os.time() / 86400)
end

function Formulas.comma(n: number): string
	local s = tostring(math.floor(n))
	local formatted, k = s, 0
	repeat
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
	until k == 0
	return formatted
end

-- 950 → "950", 12_345 → "12.3K", 4_500_000 → "4.5M" ... (big numbers are half the fun)
local SUFFIXES = { "K", "M", "B", "T", "Qa", "Qi", "Sx" }
function Formulas.short(n: number): string
	n = math.floor(n)
	if math.abs(n) < 1000 then
		return tostring(n)
	end
	local i = 0
	local v = n
	while math.abs(v) >= 1000 and i < #SUFFIXES do
		v /= 1000
		i += 1
	end
	local text = if math.abs(v) >= 100 then string.format("%d", math.floor(v)) else string.format("%.1f", math.floor(v * 10) / 10)
	text = string.gsub(text, "%.0$", "")
	return text .. SUFFIXES[i]
end

-- Is a horizontal point over the lake (with a margin from the banks)?
function Formulas.inLake(x: number, z: number, margin: number?): boolean
	if z < 2 or z > Config.LAKE_LENGTH - 4 then
		return false
	end
	return math.abs(x - Config.lakeCenterX(z)) <= Config.lakeHalfWidth(z) - (margin or 3)
end

return Formulas
