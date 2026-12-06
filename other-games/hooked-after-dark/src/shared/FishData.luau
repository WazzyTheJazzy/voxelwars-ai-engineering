--[[
	FishData — the brainrot fish roster + the ONE function that rolls fish.
	Each fish's 3D model is ReplicatedStorage.Assets["Fish_" .. id] (Blender pack); without it,
	a primitive stand-in is built in its colors.

	minDist: minimum cast distance (studs) for the fish to bite (see Config.Zones).
	income:  coins per second while displayed in an aquarium (at average weight, no mutation).
]]

local Config = require(script.Parent.Config)

export type Fish = {
	id: string,
	name: string,
	tier: number,
	minDist: number,
	avgKg: number,
	income: number,
	nightOnly: boolean?,
	color: Color3,
	accent: Color3,
	lore: string?,
}

local FishData = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

FishData.list = {
	-- Common (Shallows)
	{ id = "ToastiniTroutini", name = "Toastini Troutini", tier = 1, minDist = 0, avgKg = 0.8, income = 2, color = rgb(225, 170, 95), accent = rgb(255, 215, 60) , lore = "A trout that ate a whole slice of buttered toast from a picnic blanket. Now it IS the toast." },
	{ id = "SockeyeSockaroni", name = "Sockeye Sockaroni", tier = 1, minDist = 0, avgKg = 1.2, income = 3, color = rgb(240, 130, 110), accent = rgb(245, 245, 240) , lore = "Swallowed a lost gym sock. Smells exactly how you think." },
	{ id = "BubblegumGuppino", name = "Bubblegum Guppino", tier = 1, minDist = 0, avgKg = 0.3, income = 2, color = rgb(250, 140, 190), accent = rgb(240, 60, 140) , lore = "Found a wad of gum stuck under the pier. Has been blowing the same bubble since 2019." },
	{ id = "PicklePerchio", name = "Pickle Perchio", tier = 1, minDist = 0, avgKg = 0.9, income = 4, color = rgb(110, 150, 50), accent = rgb(150, 220, 70) , lore = "Ate a pickle that rolled off a burger. Briny. Bumpy. Proud." },
	-- Rare
	{ id = "CroissantoCarpo", name = "Croissanto Carpo", tier = 2, minDist = 0, avgKg = 2, income = 12, color = rgb(225, 170, 95), accent = rgb(170, 105, 45) , lore = "Inhaled a croissant crumb by crumb until it became flaky all over." },
	{ id = "SneakerinoSalmone", name = "Sneakerino Salmone", tier = 2, minDist = 60, avgKg = 3, income = 15, color = rgb(240, 130, 110), accent = rgb(245, 245, 240) , lore = "Someone kicked a sneaker into the lake. This salmon wore it home." },
	{ id = "DonuttoDorado", name = "Donutto Dorado", tier = 2, minDist = 60, avgKg = 2.5, income = 18, color = rgb(240, 180, 40), accent = rgb(250, 140, 190) , lore = "Swam through a sprinkle donut and never came out the other side." },
	-- Epic
	{ id = "PizzarelliPikeroni", name = "Pizzarelli Pikeroni", tier = 3, minDist = 150, avgKg = 4, income = 60, color = rgb(255, 200, 60), accent = rgb(230, 60, 40) , lore = "A delivery scooter skidded off the bridge. The pizza did not survive. The pike did." },
	{ id = "CappuccinoCatfisho", name = "Cappuccino Catfisho", tier = 3, minDist = 150, avgKg = 5, income = 75, color = rgb(110, 65, 40), accent = rgb(240, 225, 200) , lore = "Lives in a coffee cup that sank near the Core. Has not slept since." },
	{ id = "BurgerfinBassolini", name = "Burgerfin Bassolini", tier = 3, minDist = 150, avgKg = 4.5, income = 90, color = rgb(225, 170, 95), accent = rgb(120, 200, 60) , lore = "Ate an entire cheeseburger, bun and all, then refused to let go of it." },
	-- Legendary
	{ id = "TostapaneTunarino", name = "Tostapane Tunarino", tier = 4, minDist = 300, avgKg = 20, income = 450, color = rgb(215, 220, 230), accent = rgb(225, 170, 95) , lore = "The Meteor pulled a whole toaster off a kitchen windowsill. A tuna moved in." },
	{ id = "RockettoSwordfino", name = "Rocketto Swordfino", tier = 4, minDist = 300, avgKg = 25, income = 600, color = rgb(220, 50, 45), accent = rgb(255, 170, 60) , lore = "Fused with a firework rocket on the 4th of July. Still hasn't come down." },
	-- Mythic
	{ id = "DiscoballAngleroni", name = "Discoball Angleroni", tier = 5, minDist = 600, avgKg = 12, income = 3000, color = rgb(70, 30, 110), accent = rgb(215, 220, 230) , lore = "The Midnight Zone's only party. Its lure is the disco ball from the old lakeside dance hall." },
	{ id = "FridgeonFlounderini", name = "Fridgeon Flounderini", tier = 5, minDist = 600, avgKg = 15, income = 4000, color = rgb(120, 190, 240), accent = rgb(245, 245, 240) , lore = "A refrigerator fell in with the magnets still on it. A flounder lives inside. Stays very fresh." },
	-- Brainrot God
	{ id = "TrumpettoSharkatino", name = "Trumpetto Sharkatino", tier = 6, minDist = 1000, avgKg = 60, income = 25000, color = rgb(130, 130, 138), accent = rgb(210, 170, 80) , lore = "The town band's trumpet player dropped his horn in the lake. You can hear it at night." },
	{ id = "LurkerinoLarvissimo", name = "Lurkerino Larvissimo", tier = 6, minDist = 1000, avgKg = 40, income = 30000, nightOnly = true, color = rgb(15, 75, 85), accent = rgb(255, 240, 120) , lore = "A baby Lurker. Its parent guards the Core, and it is VERY protective." },
	-- Secret
	{ id = "PescatriceSuprema", name = "La Pescatrice Suprema", tier = 7, minDist = 1000, avgKg = 30, income = 250000, nightOnly = true, color = rgb(240, 180, 40), accent = rgb(140, 25, 30) , lore = "Swims closest to the Core of all. They say she was the first fish the Meteor ever touched." },
} :: { Fish }

FishData.byId = {} :: { [string]: Fish }
for _, fish in FishData.list do
	FishData.byId[fish.id] = fish
end

function FishData.assetName(fishId: string): string
	return "Fish_" .. fishId
end

local function eligible(fish: Fish, isNight: boolean, distance: number): boolean
	if distance < fish.minDist then
		return false
	end
	if fish.nightOnly and not isNight then
		return false
	end
	return true
end

-- Returns { [fishId] = probability 0..1 } for a cast of `distance` studs.
function FishData.getOdds(luck: number, isNight: boolean, distance: number): { [string]: number }
	local perTier: { [number]: { Fish } } = {}
	for _, fish in FishData.list do
		if eligible(fish, isNight, distance) then
			perTier[fish.tier] = perTier[fish.tier] or {}
			table.insert(perTier[fish.tier], fish)
		end
	end
	local weights: { [string]: number } = {}
	local total = 0
	for tier, fishes in perTier do
		local w = Config.Rarities[tier].weight * (luck ^ ((tier - 1) * Config.LUCK_EXPONENT_PER_TIER))
		if tier == 1 then
			w /= (1 + distance / Config.COMMON_DEPTH_FADE)
		end
		if isNight and tier >= 3 then
			w *= Config.NIGHT_RARE_BOOST
		end
		local each = w / #fishes
		for _, fish in fishes do
			weights[fish.id] = each
			total += each
		end
	end
	for id, w in weights do
		weights[id] = w / total
	end
	return weights
end

function FishData.roll(luck: number, isNight: boolean, distance: number, rng: Random): string
	local odds = FishData.getOdds(luck, isNight, distance)
	local r = rng:NextNumber()
	local acc = 0
	local last = FishData.list[1].id
	for _, fish in FishData.list do
		local p = odds[fish.id]
		if p then
			acc += p
			last = fish.id
			if r <= acc then
				return fish.id
			end
		end
	end
	return last
end

function FishData.rollKg(fishId: string, rng: Random): number
	local fish = FishData.byId[fishId]
	local factor = 0.6 + (rng:NextNumber() ^ 2) * 1.2
	return math.floor(fish.avgKg * factor * 100 + 0.5) / 100
end

return FishData
