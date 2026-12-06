--!strict
-- Portraits: uploaded image ids for the crop portraits (the blend set, Aiden's pick 4B) and the item icons
-- (architecture-v2 B9). Data only. The Game Master writes it from art/portraits/uploaded.json (54 ids
-- uploaded 2026-10-11, and the five Drop 2 contest ids 2026-10-12, with the Studio MCP to Aiden's account; every
-- id preloaded with AssetFetchStatus Success and listed in content/assets.json). Crops[cropId][look]: look is
-- "plain" or a Content.Mutations id. Contest_Entry is the file items/Entry_Ribbon.png.
-- Drop 4 (architecture-v2-drop4 Portraits): the 37 new keys (4 fall crops x 5 looks, and 17 items),
-- uploaded 2026-10-15 with the Studio MCP to Aiden's account (art/portraits/uploaded.json); the items
-- are rendered by tools/portraits_drop4.py.
-- Drop 4.1 (architecture-v2-drop4-1 A1, Game Master decisions 4 and 17): Loading, the loading
-- programme's eight lead pictures by Content.LoadingCards picture key, all real 16:9 frames
-- (art/loading/uploaded.json, uploaded 2026-10-16 to Aiden's account; Field again and Finale from
-- report 148's captures, with the growers' real giants).
-- Drop 5 (architecture-v2-drop5 Portraits, Game Master): the 18 Drop 5 items (the Fair Card, pennants, the five
-- games, the duckling, the four duck areas and the five kite looks), uploaded 2026-10-20. Portraits.Loading's five game
-- frames (Regatta, Guess, Ducks, Pull, Kite) follow from real Studio captures of the built places.

local Portraits = {
	Crops = {
		patch = {
			plain = 105287566497619,
			frosted = 118748963417219,
			golden = 140013167895039,
			moonlit = 107468938648141,
			jack = 119970543177059,
		},
		sugarpie = {
			plain = 75626189099891,
			frosted = 135181148528836,
			golden = 90042495308375,
			moonlit = 140450545719050,
			jack = 113947494754260,
		},
		lumina = {
			plain = 121516879159024,
			frosted = 94908618145526,
			golden = 107902085470452,
			moonlit = 105741142171580,
			jack = 88994768864614,
		},
		jarrahdale = {
			plain = 111960553943806,
			frosted = 77847890730839,
			golden = 115418968044067,
			moonlit = 74552107822792,
			jack = 119355757607322,
		},
		cinderella = {
			plain = 134099930282460,
			frosted = 94414760211354,
			golden = 91127881038183,
			moonlit = 95415255973160,
			jack = 116812137689469,
		},
		peanut = {
			plain = 129500407500137,
			frosted = 97352116106244,
			golden = 97797598873223,
			moonlit = 90549020371422,
			jack = 116594665797098,
		},
		atlantic = {
			plain = 134469064513429,
			frosted = 96223667832495,
			golden = 134258127329039,
			moonlit = 115925499510733,
			jack = 91894763923007,
		},
		-- Drop 4, the fall varieties (the blend set).
		porcelain = {
			plain = 79076948712409,
			frosted = 116737705054014,
			golden = 136855615077604,
			moonlit = 107065715447350,
			jack = 117677466102278,
		},
		blackfutsu = {
			plain = 136298794167580,
			frosted = 116691273983066,
			golden = 88778609232122,
			moonlit = 100265557904221,
			jack = 91281625048587,
		},
		fairytale = {
			plain = 107837656985283,
			frosted = 131651029284171,
			golden = 103273725555260,
			moonlit = 71080605659913,
			jack = 133283837823321,
		},
		kabocha = {
			plain = 70892587231542,
			frosted = 83626766142354,
			golden = 126505997534544,
			moonlit = 93112913035093,
			jack = 98554346069822,
		},
	} :: { [string]: { [string]: number } },
	Items = {
		SeedBag = 113306955136442,
		Coin = 80626085202165,
		GiftBox = 76554977159682,
		IndexBook = 125781631620136,
		Basket = 137216167992448,
		WateringCan_Tin = 117963729094066,
		Pass_Growth2x = 104866356701854,
		Pass_ExtraSlot = 77512209733151,
		Pass_BrassCan = 132155439248555,
		Product_InstantGrow = 88143577884580,
		Product_CoinsS = 130294342458114,
		Product_CoinsM = 90475868964333,
		Product_CoinsL = 86480394382219,
		Rosette_White = 87780080099727,
		Rosette_Green = 128393161709330,
		Rosette_Red = 89881819872672,
		Rosette_Blue = 77356863063927,
		Rosette_Purple = 85466637020537,
		Rosette_Gold = 88928224188100,
		Contest_1st = 82205969881683,
		Contest_2nd = 95854351314127,
		Contest_3rd = 137694057435688,
		Contest_Entry = 111271483259202,
		Bell = 109597020717522,
		-- Drop 4.
		Prize = 91703839428643,
		Medal_Bronze = 111250239977212,
		Medal_Silver = 103741149122137,
		Medal_Gold = 121304956112368,
		Medal_Champion = 118772870599833,
		Medal_Entry = 131469357715948,
		Event_GoldenHour = 105626056947159,
		Event_FirstFrost = 133448689124429,
		Event_HarvestMoon = 114210761770277,
		Event_LanternNight = 120377750651028,
		Face_smile = 129776386438151,
		Face_wink = 80331807471856,
		Face_stars = 109479903119718,
		Face_kitty = 77982389302660,
		Face_wow = 123215215136500,
		Face_sleepy = 126341396593766,
		Moon = 103545499305978,
		-- Drop 5 (architecture-v2-drop5 Portraits; reports/v2/190b): the 18 items rendered by tools/portraits_drop5.py,
		-- uploaded 2026-10-20 with the Studio MCP to Aiden's account (art/portraits/uploaded.json, uploaded_drop5_items).
		FairCard = 109008857654634,
		Pennant = 86355589236929,
		PennantStar = 124959431094186,
		Game_guess = 137895275497163,
		Game_ducks = 122962493191025,
		Game_regatta = 112529188483621,
		Game_pull = 136864647400173,
		Game_kite = 93775664742562,
		Duckling = 78571911931413,
		Area_fair = 110522037015003,
		Area_farm = 78513301308459,
		Area_fields = 102248094261552,
		Area_hill = 93023425364089,
		Kite_plain = 109830453555000,
		Kite_frosted = 125320587521575,
		Kite_golden = 137832081721016,
		Kite_moonlit = 127865810998877,
		Kite_jack = 94793352379287,
	} :: { [string]: number },
	-- Drop 4.1: the loading programme's lead pictures (16:9 frames), all eight real (decision 17).
	Loading = {
		Opening = 80168871180682,
		Field = 113400004303785,
		Week = 108970837515983,
		Evening = 97868697643437,
		Lantern = 93176958983400,
		Finale = 131854057038742,
		Weighoff = 85395617392433,
		Grow = 99875775179381,
		-- Drop 5 (core games first): the games' frames from reports/v2/233-loading-captures, uploaded 2026-10-25 with the Studio MCP
		-- to Aiden's account (art/loading/uploaded.json). Drop 5.1: Pull and Kite are the built lanes and stand (254-world-captures).
		Regatta = 139548534495608,
		Guess = 77659138406823,
		Ducks = 93548328781610,
		Pull = 132700180616916,
		Kite = 89413106331350,
	} :: { [string]: number },
}

-- The content string for an id, or "" for a missing or zero id (callers then show the name without a frame).
function Portraits.image(id: number?): string
	if id == nil or id <= 0 then
		return ""
	end
	return string.format("rbxassetid://%d", id)
end

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

return deepFreeze(Portraits)
