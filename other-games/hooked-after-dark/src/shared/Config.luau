--[[
	Config — every tunable number lives here so you can balance without touching logic.
	Shared by server and client (client only READS it for display; the server is the authority).

	v4: "+1 Cast Power every second". Power grows every second you play; more power = longer
	casts = farther zones of the lake = rarer brainrot fish. Fish you display in your aquarium
	earn money every second.
]]

local Config = {}

Config.GAME_TITLE = "+1 CAST POWER"
Config.GAME_SUBTITLE = "Hooked After Dark"

-- THE STORY (why the fish are made of toast and toasters): told by the first-join intro, the
-- pier sign and a lore line on every fish.
Config.LakeName = "Hook Lake"
Config.IntroLines = {
	"Years ago, a meteor made of pure BRAINROT crashed into Hook Lake…",
	"It punched a hole straight down. Its Core still glows at the bottom.",
	"Anything that sinks near it… changes. Toast. Sneakers. A whole toaster.",
	"And the fish that swallow them become something new.",
	"Grab your rod. Drop your line. Catch the weirdest fish in the world.",
}
Config.PIER_SIGN = "HOOK LAKE · est. 1952\nSince the Meteor: please do NOT feed\nthe fish your lunch."
Config.DEBRIS_COUNT = 14 -- picnic junk drifting into the sinkhole (client-side visuals)
Config.DebrisAssets = { "Debris_Toast", "Debris_Sneaker", "Debris_Cup", "Debris_PizzaBox", "Debris_Donut", "Debris_RubberDuck", "Debris_Sock", "Debris_Trumpet" }
Config.HELD_FISH_SECONDS = 3.5 -- you hold your catch up for everyone to see

---------------------------------------------------------------------------
-- WORLD (studs). Shore runs along z = 0; the lake extends toward +Z.
---------------------------------------------------------------------------
Config.GROUND_Y = 4 -- top of the grass
Config.WATER_LEVEL = 0 -- water surface
Config.LAKE_DEPTH = 36 -- deepest point of the lake bowl (the sides slope up to the beach)
Config.LAKE_SLOPE = 2.5 -- the bowl narrows by this many studs (each side) per 4 studs of depth
Config.BEACH_WIDTH = 9 -- sandy slope between the waterline and the grass
Config.LAKE_LENGTH = 1400 -- lake spans z = 0 .. LAKE_LENGTH
Config.DOCK_TOP = 6 -- top surface of the dock planks (2 studs above the grass: no clipping)
Config.DOCK_END_Z = 50 -- far edge of the T at the end of the pier
-- Lake outline: centre line and half-width as a function of z (shared by terrain + cast checks)
function Config.lakeCenterX(z: number): number
	return 45 * math.sin(z / 260) + 9 * math.sin(z / 61 + 2)
end
function Config.lakeHalfWidth(z: number): number
	-- big gentle bends + small wobbles so the shoreline reads natural, not ruler-straight
	local w = 105 + 25 * math.sin(z / 170 + 1) + 11 * math.sin(z / 43 + 0.5) + 5 * math.sin(z / 17)
	local R = 70 -- the near end is a rounded (elliptical) cove, not a straight wall
	if z < R then
		w *= math.sqrt(math.max(0, 1 - ((R - z) / R) ^ 2))
	end
	if z > Config.LAKE_LENGTH - 80 then -- round off the far end
		w *= math.max(0.2, (Config.LAKE_LENGTH - z) / 80)
	end
	return w
end

-- Depth layers of The Drop: line depth (studs) decides which fish can bite.
-- (Called "Zones" in code; `from` = depth where the layer starts.)
Config.Zones = {
	{ name = "Sunlit Shallows", visibility = 70, from = 0, color = Color3.fromRGB(120, 220, 230), decor = { "Rock_A", "Reeds" }, tint = Color3.fromRGB(190, 240, 255) },
	{ name = "Kelp Forest", visibility = 58, from = 60, color = Color3.fromRGB(150, 230, 120), decor = { "Kelp", "Kelp", "Rock_B" }, tint = Color3.fromRGB(150, 230, 170) },
	{ name = "Twilight Reef", visibility = 46, from = 150, color = Color3.fromRGB(255, 150, 120), decor = { "Coral_A", "Coral_B" }, tint = Color3.fromRGB(120, 140, 220) },
	{ name = "Midnight Zone", visibility = 38, from = 300, color = Color3.fromRGB(80, 140, 255), decor = { "GlowMushroom", "Anchor" }, tint = Color3.fromRGB(70, 90, 190) },
	{ name = "The Abyss", visibility = 36, from = 600, color = Color3.fromRGB(190, 90, 255), decor = { "Crystal_Abyss", "Bones" }, tint = Color3.fromRGB(90, 50, 150) },
	{ name = "Brainrot Core", visibility = 34, from = 1000, color = Color3.fromRGB(255, 80, 160), rainbow = true, decor = { "Crystal_Rainbow" }, tint = Color3.fromRGB(200, 120, 220) },
}

---------------------------------------------------------------------------
-- THE DROP: a bottomless sinkhole at the end of the pier
---------------------------------------------------------------------------
Config.SINKHOLE_CENTER = Vector3.new(0, 0, 84)
Config.HOLE_RADIUS = 34 -- open water inside the ring dock
Config.RING_OUTER = 46 -- outer edge of the ring dock
Config.SHAFT_WALL_RADIUS = 60 -- rock walls of the shaft below the lake bed
Config.SHAFT_BOTTOM = -1380
Config.DROP_DESCENT_SPEED = 300 -- studs/s the lure sinks
Config.DROP_BITE_MIN = 1.5
Config.DROP_BITE_MAX = 4
Config.DROP_CLIMB_BASE = 2.5 -- reel-up time = base + depth / per
Config.DROP_CLIMB_PER = 220
Config.DROP_LANES = 3
Config.DROP_LANE_SPACING = 10
Config.DROP_HEARTS = 3
Config.DROP_HAZARD_RATE = 1.4 -- hazards per second of climb (+ per tier, + at night)
Config.DROP_HAZARD_RATE_PER_TIER = 0.3
Config.DROP_HAZARD_RATE_NIGHT = 0.4
Config.DROP_HAZARD_MIN_GAP = 0.32 -- seconds between hazards
Config.DROP_WALL_CHANCE = 0.3 -- chance a hazard is a wall of two (only one lane free)
Config.DROP_TENTACLE_DEPTH = 300 -- Lurker tentacles (2 lanes wide) appear from here down

---------------------------------------------------------------------------
-- THE WATERFALL: +1 Jump climb with fishing pools on the ledges
---------------------------------------------------------------------------
Config.TOWER_CENTER = Vector3.new(178, 4, 40)
Config.TOWER_RADIUS = 26
Config.TOWER_HEIGHT = 400
-- height = ledge top above the grass; species = which depth layer's fish bite there;
-- mutation / rainbow = mutation-chance multipliers ("climb for mutations, dive for species")
Config.Ledges = {
	{ name = "Base Pool", height = 1.5, angle = 200, species = 1, mutation = 1, rainbow = 1 },
	{ name = "Mossy Ledge", height = 22, angle = 252, species = 2, mutation = 1.5, rainbow = 2 },
	{ name = "Mist Ledge", height = 52, angle = 304, species = 3, mutation = 2, rainbow = 3 },
	{ name = "Eagle Ledge", height = 102, angle = 356, species = 3, mutation = 2.5, rainbow = 4 },
	{ name = "Cloud Ledge", height = 172, angle = 48, species = 4, mutation = 3, rainbow = 5 },
	{ name = "Sky Ledge", height = 262, angle = 100, species = 4, mutation = 3.5, rainbow = 6 },
	{ name = "Rainbow Summit", height = 382, angle = 152, species = 5, mutation = 4, rainbow = 8, summit = true },
}
Config.LEDGE_RING_RADIUS = 37 -- ledge centres sit this far from the pillar axis
Config.GRAVITY = 196.2
Config.JUMP_BASE = 7.2 -- jump height (studs) = base + k * sqrt(power), capped
Config.JUMP_K = 1.25
Config.JUMP_MAX = 140

---------------------------------------------------------------------------
-- +1 POWER
---------------------------------------------------------------------------
Config.POWER_PER_SECOND = 1 -- the "+1"; multiplied by rod, rebirths and passes
Config.CAST_BASE = 15 -- cast distance = CAST_BASE + CAST_K * sqrt(power)
Config.CAST_K = 4
Config.CAST_MAX = 1300

---------------------------------------------------------------------------
-- DAY / NIGHT (seconds)
---------------------------------------------------------------------------
Config.DAY_LENGTH = 360
Config.NIGHT_LENGTH = 180
Config.DUSK_WARNING = 30
Config.STUDIO_FAST_CYCLE = true
Config.STUDIO_DAY_LENGTH = 75
Config.STUDIO_NIGHT_LENGTH = 75

---------------------------------------------------------------------------
-- FISHING
---------------------------------------------------------------------------
Config.CAST_SPAM_INTERVAL = 0.25
Config.BITE_TIME_MIN = 3
Config.BITE_TIME_MAX = 8
Config.MIN_REEL_TIME = 1.2 -- server rejects a "success" faster than this after the bite (anti-exploit)
Config.REEL_TIMEOUT = 25
Config.NIGHT_VALUE_MULT = 1.5 -- fish caught at night are worth more
Config.NIGHT_RARE_BOOST = 1.6 -- Epic+ weights multiplied at night
Config.LUCK_EXPONENT_PER_TIER = 0.3 -- weight *= luck ^ ((tier-1) * this)
Config.COMMON_DEPTH_FADE = 150 -- common weight /= (1 + distance / this): deep water has fewer commons
Config.TUTORIAL_FISH = "CroissantoCarpo" -- the guaranteed first catch (a Rare)
Config.TUTORIAL_BITE_TIME = 1.5
Config.ANNOUNCE_MIN_TIER = 4 -- Legendary+ catches are announced to the whole server
Config.GOLDEN_BAIT_BITE_MULT = 0.5 -- golden bait halves bite time (never changes odds)
Config.SELL_RANGE = 16
Config.SELL_SECONDS = 20 -- a fish sells for SELL_SECONDS x its income per second

-- Reel minigame (pools on the waterfall ledges; tuned with test/tools/minigame_sim.py + the bot tests)
Config.REEL_LINE_SPEED = 0.8
Config.REEL_GAIN = 0.4
Config.REEL_LOSS = 0.3
Config.REEL_START = 0.3
Config.REEL_ZONE_SPEED = { 0.30, 0.42, 0.55, 0.75, 0.95, 1.1, 1.2 }
Config.REEL_DART_RATE = { 0, 0.1, 0.25, 0.5, 0.9, 1.1, 1.3 }
Config.TUTORIAL_REEL_TIER = 1
Config.TUTORIAL_REEL_ZONE = 0.42

---------------------------------------------------------------------------
-- RARITIES (rainbow = animated rainbow name/border everywhere it's shown)
---------------------------------------------------------------------------
Config.Rarities = {
	{ name = "Common", weight = 60, color = Color3.fromRGB(210, 210, 210) },
	{ name = "Rare", weight = 25, color = Color3.fromRGB(80, 160, 255) },
	{ name = "Epic", weight = 10, color = Color3.fromRGB(190, 100, 255) },
	{ name = "Legendary", weight = 4, color = Color3.fromRGB(255, 190, 40) },
	{ name = "Mythic", weight = 0.9, color = Color3.fromRGB(255, 60, 90) },
	{ name = "Brainrot God", weight = 0.1, color = Color3.fromRGB(255, 255, 255), rainbow = true },
	{ name = "Secret", weight = 0.004, color = Color3.fromRGB(20, 20, 20), rainbow = true },
}

---------------------------------------------------------------------------
-- MUTATIONS (rolled on every catch, server side; odds shown in the Fish Index)
---------------------------------------------------------------------------
Config.Mutations = {
	{ id = "Gold", chance = 1 / 20, mult = 2, color = Color3.fromRGB(255, 200, 40) },
	{ id = "Diamond", chance = 1 / 75, mult = 4, color = Color3.fromRGB(120, 230, 255) },
	{ id = "Glowing", chance = 1 / 60, mult = 3, nightOnly = true, color = Color3.fromRGB(120, 255, 200) },
	{ id = "Rainbow", chance = 1 / 400, mult = 10, rainbow = true, color = Color3.fromRGB(255, 255, 255) },
}

---------------------------------------------------------------------------
-- RODS (powerMult multiplies the +1/s; luck favours rarer tiers; light = how much farther you
-- see hazards in the dark during THE DROP climb)
---------------------------------------------------------------------------
Config.Rods = {
	{ name = "Twig Rod", light = 0, asset = "Rod_Twig", price = 0, powerMult = 1, luck = 1.0, zone = 0.30, biteMult = 1.0, color = Color3.fromRGB(139, 94, 60) },
	{ name = "Oak Rod", light = 2, asset = "Rod_Oak", price = 100, powerMult = 2, luck = 1.1, zone = 0.33, biteMult = 0.9, color = Color3.fromRGB(181, 128, 72) },
	{ name = "Fiberglass Rod", light = 5, asset = "Rod_Fiberglass", price = 1500, powerMult = 4, luck = 1.25, zone = 0.36, biteMult = 0.8, color = Color3.fromRGB(230, 230, 240) },
	{ name = "Carbon Rod", light = 9, asset = "Rod_Carbon", price = 20000, powerMult = 8, luck = 1.45, zone = 0.40, biteMult = 0.7, color = Color3.fromRGB(40, 40, 48) },
	{ name = "Lantern Rod", light = 16, asset = "Rod_Lantern", price = 750000, powerMult = 16, luck = 1.7, zone = 0.44, biteMult = 0.6, color = Color3.fromRGB(255, 170, 60) },
	{ name = "Abyss Rod", light = 22, asset = "Rod_Abyss", price = 15000000, powerMult = 32, luck = 2.0, zone = 0.48, biteMult = 0.5, color = Color3.fromRGB(90, 40, 160) },
}

Config.PASS_BAG_BONUS = 10
Config.Bags = {
	{ capacity = 10, price = 0 },
	{ capacity = 15, price = 250 },
	{ capacity = 20, price = 2500 },
	{ capacity = 30, price = 25000 },
	{ capacity = 40, price = 250000 },
}

---------------------------------------------------------------------------
-- AQUARIUM PLOTS (display fish → $ per second, collected from your pad)
---------------------------------------------------------------------------
Config.PLOT_COUNT = 8
Config.AQUARIUM_BASE_SLOTS = 6
Config.AQUARIUM_MAX_SLOTS = 16
Config.AQUARIUM_SLOT_PRICES = { 500, 5000, 50000, 500000, 5000000 } -- each buys +2 slots
Config.PASS_AQUARIUM_BONUS = 4
Config.OFFLINE_CAP_SECONDS = 7200 -- offline earnings cap (2h)
Config.OFFLINE_RATE = 0.5 -- offline earnings at 50%

---------------------------------------------------------------------------
-- REBIRTH (resets power, coins, rods & bag upgrades; keeps fish, aquarium and Index)
---------------------------------------------------------------------------
Config.REBIRTH_POWER_BASE = 50000
Config.REBIRTH_POWER_GROWTH = 4
Config.REBIRTH_INCOME_BONUS = 0.25 -- +25% income per rebirth; power gain x(1 + rebirths)

---------------------------------------------------------------------------
-- LURKER
---------------------------------------------------------------------------
Config.LURKER_FIRST_DELAY = 8
Config.LURKER_INTERVAL_MIN = 25
Config.LURKER_INTERVAL_MAX = 40
Config.LURKER_WARNING = 5
Config.RESCUE_WINDOW = 90
-- Where the two Lurker_Eye meshes sit relative to the Lurker_Head mesh centre (Roblox axes,
-- head size 26x22x28 facing -Z). Overridden from the Blender manifest once the pack is imported.
Config.LURKER_EYE_OFFSETS = { Vector3.new(-6.28, 4.04, -10.53), Vector3.new(6.28, 4.04, -10.53) } -- from assets/world/manifest.json
-- the blank cream text panel on the Lake_Sign asset (studs, from the bbox centre, front = -Z), from assets/story/manifest.json
Config.LAKE_SIGN_PANEL = { offset = Vector3.new(-0.085, 1.057, -0.2), size = Vector2.new(4.42, 2.307) }

-- If imported Blender assets face BACKWARDS in Studio (fish swimming tail-first, rod tips toward
-- the player, the Lurker facing away), set this to 180. Applies to every asset from the pack.
Config.ASSET_YAW_DEGREES = 0

---------------------------------------------------------------------------
-- LURKER RAID (end of every night: the whole server reels the Lurker in together)
---------------------------------------------------------------------------
Config.RAID_START_BEFORE_DAWN = 55 -- raid warning begins when the night has this many seconds left
Config.RAID_WARNING = 8
Config.RAID_DURATION = 40
Config.RAID_HP_BASE = 500 -- HP = base * players ^ exponent
Config.RAID_HP_EXPONENT = 0.8
Config.RAID_MAX_PULLS_PER_SECOND = 12 -- per player (anti autoclicker)
Config.RAID_THRASH_AT = { 0.66, 0.33 } -- HP fractions where the Lurker thrashes
Config.RAID_THRASH_TIME = 3 -- seconds of "LET GO!" (pulls during a thrash give it slack)
Config.RAID_MIN_PULLS = 10 -- pulls needed to count as a participant
Config.RAID_GOD_CHANCE = 0.08 -- each participant: chance of a Lurkerino Larvissimo (Brainrot God)
Config.RAID_TOP_GOD_CHANCE = 0.25 -- the top puller's chance
Config.RAID_COIN_SECONDS = 120 -- reward = this many seconds of your aquarium income (min 1K)

---------------------------------------------------------------------------
-- DAILY REWARDS
---------------------------------------------------------------------------
Config.DailyRewards = {
	{ coins = 100 },
	{ coins = 250 },
	{ bait = 3 },
	{ power = 600 },
	{ bait = 5 },
	{ coins = 2500 },
	{ coins = 10000, bait = 10, power = 3000 },
}
Config.VIP_DAILY_BAIT = 2
Config.PREMIUM_DAILY_BAIT = 2

---------------------------------------------------------------------------
-- DAILY QUESTS
---------------------------------------------------------------------------
Config.QUESTS_PER_DAY = 3
Config.QuestPool = {
	{ id = "catch15", text = "Catch 15 fish", stat = "catch", goal = 15, coins = 300 },
	{ id = "night4", text = "Catch 4 fish at night", stat = "catchNight", goal = 4, bait = 3 },
	{ id = "rare3", text = "Catch 3 Rare-or-better fish", stat = "catchRare", goal = 3, coins = 500 },
	{ id = "sell", text = "Sell 2,000 coins of fish", stat = "sellCoins", goal = 2000, bait = 2 },
	{ id = "far", text = "Catch 5 fish beyond the Shallows", stat = "catchFar", goal = 5, coins = 400 },
	{ id = "new1", text = "Add a new fish to your Index", stat = "newIndex", goal = 1, bait = 3 },
	{ id = "display", text = "Display a fish in your aquarium", stat = "display", goal = 1, coins = 300 },
	{ id = "beacon", text = "Light a beacon", stat = "beacon", goal = 1, bait = 2 },
}
Config.QUEST_REBIRTH_SCALE = 1 -- coin rewards x(1 + rebirths * this)

---------------------------------------------------------------------------
-- BEACONS & FRENZY
---------------------------------------------------------------------------
Config.BEACON_COST = 250
Config.FRENZY_DURATION = 180
Config.FRENZY_LUCK_MULT = 1.5
Config.FRENZY_CONTRIBUTOR_BAIT = 2

---------------------------------------------------------------------------
-- LEADERBOARDS
---------------------------------------------------------------------------
Config.LEADERBOARD_INTERVAL = 120
Config.LEADERBOARD_SIZE = 10

---------------------------------------------------------------------------
-- MONETIZATION — paste IDs from the Creator Dashboard (0 = disabled / hidden in live store)
---------------------------------------------------------------------------
Config.GamePasses = {
	DoublePower = 0, -- 299 R$
	DoubleMoney = 0, -- 299 R$
	BiggerAquarium = 0, -- 199 R$
	BiggerBag = 0, -- 99 R$
	AutoReel = 0, -- 249 R$
	VIP = 0, -- 199 R$
}
Config.PassInfo = {
	DoublePower = { title = "2x Power", desc = "+2 Cast Power every second instead of +1 (stacks with everything)", price = 299 },
	DoubleMoney = { title = "2x Money", desc = "Double aquarium income and sell prices", price = 299 },
	BiggerAquarium = { title = "Bigger Aquarium", desc = "+4 display slots forever", price = 199 },
	BiggerBag = { title = "Bigger Bag", desc = "+10 bag slots forever", price = 99 },
	AutoReel = { title = "Auto-Reel", desc = "AFK fishing at 70% catch rate (free players get 40% after 1st rebirth)", price = 249 },
	VIP = { title = "VIP", desc = "+2 Golden Bait on every daily claim", price = 199 },
}
Config.Products = {
	CoinsSmall = 0,
	CoinsMedium = 0,
	CoinsLarge = 0,
	GoldenBait5 = 0,
	LuckBoost = 0,
	PowerBoost = 0,
	BagRescue = 0,
}
Config.ProductInfo = {
	CoinsSmall = { title = "Pouch of Coins", desc = "10 min of your aquarium income (min 1K)", price = 49, minutes = 10, min = 1000 },
	CoinsMedium = { title = "Chest of Coins", desc = "40 min of your aquarium income (min 5K)", price = 149, minutes = 40, min = 5000 },
	CoinsLarge = { title = "Vault of Coins", desc = "2.5 h of your aquarium income (min 25K)", price = 449, minutes = 150, min = 25000 },
	GoldenBait5 = { title = "Golden Bait x5", desc = "Halves bite time. Does NOT change odds.", price = 79 },
	LuckBoost = { title = "Server Luck Boost", desc = "x1.5 luck for EVERYONE in the server for 15 min", price = 149 },
	PowerBoost = { title = "Power Surge", desc = "Instantly gain 15 minutes of Cast Power", price = 99, minutes = 15 },
	BagRescue = { title = "Bag Rescue", desc = "Get back the bag the Lurker ate", price = 25 },
}
Config.LUCK_BOOST_MULT = 1.5
Config.LUCK_BOOST_DURATION = 900
Config.AUTO_REEL_FREE_CHANCE = 0.4
Config.AUTO_REEL_PASS_CHANCE = 0.7

---------------------------------------------------------------------------
-- DATA
---------------------------------------------------------------------------
Config.DATASTORE_NAME = "HAD_PlayerData_v4"
Config.AUTOSAVE_INTERVAL = 60
Config.LOCK_EXPIRE = 180

---------------------------------------------------------------------------
-- SOUNDS — paste rbxassetid:// IDs from the Creator Store (empty = silent)
---------------------------------------------------------------------------
Config.Sounds = {
	Cast = "",
	Bite = "",
	Catch = "",
	RareCatch = "",
	Sell = "",
	Roar = "",
	Warning = "",
	PowerTick = "",
	Collect = "",
}

return Config
