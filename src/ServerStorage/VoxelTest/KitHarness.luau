--!strict
--[[
	KitHarness (Studio only)
	========================
	C150, the Class Kits (reports/v1/roblox-architect-class-kits.md, amendments A1-A5), and C151, the Champion Bundle
	(K3a: reports/v1/roblox-architect-class-kits-k3.md), added to BotHarness the way GearHarness adds C125. Loaded by
	MetaHarness. Every mark runs its control inside the mark and passes only when the control failed and the real path
	passed. KitMarks and BundleMarks on ServerStorage.VoxelTest count the marks passed; C150 passes only with all eight
	and C151 only with all five.
	C150 server marks (build step K1; K3a changes said so):
	  Rows       the Rows validator finds nothing in Products and Cosmetics: 8 Kits in Classes.Order
	             and 1 bundle; every Owns id has exactly one row, product-only, InIndex false, in no
	             chest, Source = its seller; a Kit owns one outfit of its class and one title;
	             OwnedFlag = Key with no row; OwnsClasses nil or { ClassId }, NeedsClass only on a
	             non-default class without it; a Kit has GemPrice > 0, Enabled false and no ProductId,
	             PreviewRobux or DuplicateGems, and is not in ByProductId; Enabled implies an id; the
	             bundle's id is in ByProductId with PreviewRobux <= 399; no product-only id in a chest
	             pool, the Store rotation, an Index reward or a bot look; K3a: the 8 Kits' GemEnabled and
	             the bundle's Enabled share one value (all off before K3b, all on after), else "mixed sale
	             state". Control: the same validator on stand-in rows (the Knight outfit in the Wood Chest,
	             the Knight Kit Enabled, and K3a's C: only the Tank Kit's GemEnabled flipped)
	  Ledger     the Champion Bundle on stored records (StatsService._Test.Receipt): granted with its
	             hat, cape and flag; the same PurchaseId "already" with the record unchanged; a new one
	             pays exactly 250 Gems again and nothing else; HubGold never moves; PackRefusal (its
	             three-argument form) answers "disabled" for all eight Kits, owned or not. Control: the
	             Release 1 GrantOps (no OwnedFlag op) leaves Bundle_Champion unowned, so it could sell twice
	  Live       (play, kitReceipts) the bundle's real receipt path on the live profile: StoreService.OnSale
	             (K3a); with DevBundleSale cleared for one call the bundle answers "disabled" with no prompt
	             while its row is off (K3b: "none", 1 prompt); with the switch restored "none", and the
	             stand-in prompt receives exactly 3730470072, which ByProductId maps to the bundle row; all
	             eight Kit keys "disabled" with no prompt; ReceiptService.Process with that id granted once
	             (PurchaseGranted, ledger entry, flag, Pass_Bundle_Champion, Bought), the same PurchaseId again
	             changes nothing, then "owned"; prompts (row on and 1 or 0) + 1, every one to 3730470072.
	             Control: a "retry" with a fresh PurchaseId counts as a second grant
	  Class      the Gem path on stored records: owning the Knight, the Knight Kit costs exactly the
	             GemPrice with HubGold unchanged; without the Medic, the Medic Kit adds the Medic;
	             without the Tank, the Tank Kit answers "classfirst". Control: a stand-in GemOps that
	             also charges the class's Gold unlock
	  GemPath    refusals on stored records (funds, disabled, owned, classfirst, notloaded) and
	             (play, kitGemPath) the real ClassKit_Buy handler (ClassKitService._TestBuy): funds with
	             short 120 at 100 Gems and the profile unchanged; "disabled" on a stand-in clone of the Medic
	             Kit row (GemEnabled false, no DevKitSale; K3a, so it holds with the real rows on; the
	             shared Packs table is never written); classfirst; junk (42, false, "NoSuchKey", 200 x "x",
	             "GemPouch", "Bundle_Champion") with no ops and no result; one real buy (-GemPrice, granted
	             once, the class added, HubGold unchanged), then owned, and inmatch in a harness Duels.
	             Control: a GemRefusal stand-in without the funds check lets a 100-Gem wallet own the Kit
	  Reconcile  on stored records with stand-in rows: an owner gets a stand-in product-only id with
	             Gems, HubGold, Classes and Receipts unchanged, a stand-in chest id is refused, a
	             non-owner gets nothing, and the real rows give back exactly a missing Kit title.
	             (play) the same through ClassKitService._TestReconcile on the live profile, and the
	             real load listener: Title_Squire taken from a Knight Kit owner comes back on a "load"
	             change. Control: no reconcile (a change that is not a load) leaves the id missing
	C150 client marks (build step K2), each joined with its Config half (also in PureMarks):
	  Shelf      (K3a, replaces Hidden) Config: Shared.ClassKits (OfferAvailable for the 9 keys, ShowsInRoom for every
	             product-only row, ChampionEligible) equals the oracle over 6 records (stranger, Level 10, Starter
	             owner, purchaser, all-Kits owner, bundle owner) x 4 switch states (none, DevKitSale, DevBundleSale,
	             both). Controls: an OfferAvailable without the Champion eligibility, the SourceAlways rule and the
	             Release1 rule each disagree with the oracle somewhere. Client: KitProbe "Shelf" as C150ShelfShipped
	             (no switch) and C150ShelfSale (after kitBegin), each judged the moment it is sent (kitJudge) against
	             the oracle for the profile and switches then: the Shop's KitCards, KitsTitle, KitGrid and Champion
	             row (its label's digits = the probe's own price), the class buttons and each room chip's product-only
	             cards shown and locked; the client's sale state equal to the server's, mode never "mixed"; 0
	             unprompted, and C150Unprompted, when sent, counted 0. Every applicable control (preview,
	             sourceAlways, release1, priceHeld) differs, at least one per reading
	  RoomSource DevKitSale on (A1): the 8 outfits show locked with "Epic · Comes with the <Class> Kit" and the
	             "<Class> Kit ›" button that opens WardrobeOffer (OfferSource "Kit", OfferId the Kit); a class card's Kit
	             button opens it from the Classes hall and Close goes back there; the Champion Hat and Cape read "Comes
	             with the Champion Bundle" and show only while the bundle is on offer (KitProbe's RoomHead and RoomCape
	             put DevKitSale and DevBundleSale in their flags); no product-only row in the Index (KitProbe RoomOutfit,
	             RoomHead, RoomCape as C150RoomOutfit, C150RoomHead, C150RoomCape). Control:
	             Wardrobe._SetSourceRule("Release1"), the owned-only filter, leaves no outfit card
	The oracle (K3 section 3) is built from the raw rows, the record (Progression's level from its Xp, the ledger) and
	the switches; it never calls Shared.ClassKits. A product-only row shows when owned or its Source is on offer, and is
	locked when not owned; the Champion row shows when the bundle is on offer and the probe's own price is a number.
	C151 marks (K3a: Aiden's one Studio test purchase, inside its own metaGrant snapshot window):
	  Prompt     (bundlePrompt) the live player with a stand-in prompt: the switch off "disabled", 0 prompts (row off;
	             K3b: "none", 1); the switch on "none", exactly one prompt to 3730470072; a stand-in bundle row with no
	             ProductId plus the switch "disabled"; the 8 Kits "disabled" with both switches. Control: stand-in rows
	             whose bundle carries ProductId 1 are caught by the id assertion
	  Price      KitProbe "Bundle" as C151Price, judged at once: the row shows; its BuyButton label's digits equal the
	             probe's own GetProductInfo(3730470072).PriceInRobux (> 0); Title and Description equal the row's Name
	             and Desc, and GetProductInfo's Name and Description equal them too; ShopPreview off. Reported only:
	             Icon2/Icon3 and the product icon. Control: MetaUI's price hold hides the row, and it shows after release
	  Eligible   stored v3 records (fresh; the last Xp of Level 9; the first Xp of Level 10; the Starter flag only; one
	             ledger entry only; a bundle owner at Level 10): ChampionEligible and OfferAvailable(Bundle, view,
	             { DevBundleSale = true }) equal the oracle. Live: StatsService.View's Level = FromXp(Xp),
	             Offers.Purchased = (ledger not empty), ChampionEligible(view) = the oracle. Control: an eligibility
	             without the Level threshold disagrees on the fresh record
	  Purchase   (bundleRead, against bundleArm's copy) Aiden's real Studio test purchase: exactly one new Receipts key
	             (not "TEST-K-"); Gems exactly +250; Owned.Cosmetics gains exactly the hat, the cape and the flag; every
	             other field deep-equal (the session Lock aside); Pass_Bundle_Champion true; exactly one Bought (key
	             Bundle_Champion, pack 3730470072); no Error. Control: the same check over a stand-in with a second +250
	             and a second receipt rejects it
	  Once       (bundleRead) "owned" with 0 prompts (switch on); the real PurchaseId replayed through
	             ReceiptService.Process: PurchaseGranted, the profile deep-equal, 0 Bought; and KitProbe "Bundle" as
	             C151Owned, judged at once: the Champion row hidden, the room's hat and cape cards shown with no Lock.
	             Control: a fresh PurchaseId through Process changes the profile (+250)
	Commands: kitBegin (refused during a C151 run; metaGrant snapshot; the Knight, the Tank and every Kit and bundle id
	unowned in memory and in the Studio store; 1000 Gems; A2 pinned with an Xp op when no rule holds; DevKitSale and
	DevBundleSale on), kitGems { gems }, kitGemPath, kitReceipts, kitJudge { id } (a Shelf or Bundle answer, judged the
	moment it is sent and kept for the session), kitTally, kitEnd (DevKitSale and DevBundleSale off; metaGrant restore);
	bundleBegin (refused during a C150 run or with a kept snapshot; metaGrant snapshot; the bundle's ids unowned in
	memory and in the Studio store; A2 pinned; DevBundleSale on, DevKitSale off), bundlePrompt, bundleArm, bundleRead,
	bundleEnd (DevBundleSale off; metaGrant restore). check { id = "C150" } runs Rows, Ledger, Class, Reconcile, Shelf
	and RoomSource and tallies (Reconcile's live part wants kitGemPath first; Shelf and RoomSource want their client
	evidence, sent and judged before kitGemPath buys the Knight Kit). check { id = "C151" } runs Eligible, joins Price
	and Once with their judged readings, and tallies BundleMarks.
	DevBundleSale is written only here, on the play session's Player. Nothing here assigns ProcessReceipt.
	KitHarness.PureMarks() runs every part that needs no running server, for an Edit-mode check.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassKits = require(Shared:WaitForChild("ClassKits"))
local Config = require(Shared:WaitForChild("Config"))
local Progression = require(Shared:WaitForChild("Progression"))

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")
local RateLimiter = require(Server:WaitForChild("RateLimiter"))
local StatsService = require(Services:WaitForChild("StatsService"))
local ReceiptService = require(Services:WaitForChild("ReceiptService"))
local StoreService = require(Services:WaitForChild("StoreService"))
local ClassKitService = require(Services:WaitForChild("ClassKitService"))
local CrateService = require(Services:WaitForChild("CrateService"))
local PassService = require(Services:WaitForChild("PassService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type Entry = { [string]: any }

local META = Config.Meta
local PRODUCTS = META.Products
local KITS = META.ClassKits
local COSMETICS = META.Cosmetics
local CLASSES = META.Classes
local DEFAULT_CLASS = META.Profile.DefaultClass
local GEMS = META.Currencies.Premium.Id
local GOLD = META.Currencies.Soft.Id
local DEV_SALE = KITS.DevSaleAttribute
local DEV_BUNDLE_SALE = KITS.DevBundleSaleAttribute -- written only here, on the play session's Player
local OFFERS = META.Offers
local PASS_PREFIX = PRODUCTS.PassAttributePrefix
local MARK_ATTRIBUTE = "KitMarks" -- on ServerStorage.VoxelTest: the C150 marks passed
local MARK_NAMES =
	{ "Rows", "Ledger", "Live", "Class", "GemPath", "Reconcile", "Shelf", "RoomSource" }
local BUNDLE_MARK_ATTRIBUTE = "BundleMarks" -- on ServerStorage.VoxelTest: the C151 marks passed
local BUNDLE_MARK_NAMES = { "Prompt", "Price", "Eligible", "Purchase", "Once" }
-- The client evidence (MetaHarness clientEvidence ids) and the room rules KitProbe's controls use.
local SHELF_SHIPPED_EVIDENCE = "C150ShelfShipped"
local SHELF_SALE_EVIDENCE = "C150ShelfSale"
local UNPROMPTED_EVIDENCE = "C150Unprompted"
local OUTFIT_EVIDENCE = "C150RoomOutfit"
local HEAD_EVIDENCE = "C150RoomHead"
local CAPE_EVIDENCE = "C150RoomCape"
local BUNDLE_PRICE_EVIDENCE = "C151Price"
local BUNDLE_OWNED_EVIDENCE = "C151Owned"
local RULE_RELEASE1 = "Release1"
local RULE_SOURCE_ALWAYS = "SourceAlways"
local FROM_CLASSES = "Classes" -- the sheet's OpenedFrom from a class card's Kit button
local FROM_CLASSES_KIT = "ClassKit_Scout" -- the Kit KitProbe's RoomOutfit opens from the Classes hall
local ROBUX_CAP = 399 -- no product above R$399 (the spec's price ceiling)
local START_GEMS = 1000
local FUNDS_GEMS = 100
local RECORD_GOLD = 10000 -- a stored record's Gold, enough for any class unlock
local GOLD_UNLOCK = "Gold" -- ClassRow.Unlock.Kind of a Gold price
local OUTFIT_SLOT = "Outfit"
local TITLE_SLOT = "Title"
local FIXED_START_CLASSES = { "Knight", "Tank" } -- kitBegin takes these
local OWNED_CLASS_KIT = "ClassKit_Knight" -- Class: the player owns its class
local NEW_CLASS_KIT = "ClassKit_Medic" -- Class: the player does not
local NEEDS_CLASS_KIT = "ClassKit_Tank"
local BUY_KIT = "ClassKit_Knight" -- GemPath's one real buy, and the Kit Reconcile reads after it
local FUNDS_KIT = "ClassKit_Medic"
local RECONCILE_TAKEN = "Title_Squire" -- the id the live Reconcile takes away and expects back
local STAND_IN_EXTRA = "Test_KitExtra" -- product-only, sold by the stand-in Kit: Reconcile adds it
local STAND_IN_PLAIN = "Test_KitPlain" -- not product-only and in a chest: Reconcile refuses it
local CONTROL_OUTFIT = "Outfit_Knight_SquiresGambeson"
local CONTROL_CRATE = "Wood"
local CONTROL_KIT = "ClassKit_Knight"
local INMATCH_MODE = "Duels"
local MATCH_LEAVE_SECONDS = 15
local RECEIPT_PREFIX = "TEST-K-"
local RANDOM_MIN, RANDOM_MAX = 1000, 9999
local JUNK_LENGTH = 200
local FAIL_LIST_MAX = 8
local POLL_SECONDS = 0.1 -- waitFor's test interval
local BUNDLE_PRODUCT_ID = 3730470072 -- the Champion Bundle's developer product (K1): every bundle prompt goes here
local CONTROL_PRODUCT_ID = 1 -- C151 Prompt's control: a stand-in bundle row with a wrong id
local CONTROL_HALF_KIT = "ClassKit_Tank" -- Rows' control C: only this Kit's GemEnabled flipped
local ROOM_SLOTS = { "Outfit", "Head", "Cape", "Title" } -- the room chips that hold product-only rows
local BUNDLE_READ_SECONDS = 15 -- bundleRead waits this long for the real receipt
local CONTROL_RECEIPT = "control-second" -- Purchase's control: a second receipt on a stand-in

local KitHarness = {}

local markBaseline: () -> () = function() end
local api: { [string]: Handler } = {}
local handlers: { [string]: Handler } = {}
local marks: { [string]: Mark } = {}
local clientEvidence: { [string]: any } = {} -- MetaHarness's, from Init
local opsLog: { Entry } = {}
local resultLog: { Entry } = {}
local run = { active = false }
local bundleMarks: { [string]: Mark } = {}
local judged: { [string]: { [string]: any } } = {} -- kitJudge's judgments, kept for the session
local bundleRun: { active: boolean, armed: { [string]: any }?, onceServer: Mark? } =
	{ active = false, armed = nil, onceServer = nil }
local initialized = false

-- ─── Helpers ──────────────────────────────────────────────────────────────

local function player(): Player?
	return Players:GetPlayers()[1]
end

local function profileOf(p: Player?): any
	return if p then StatsService.Read(p) else nil
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = deepCopy(v)
	end
	return out
end

local function deepEqual(a: any, b: any): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not deepEqual(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local function failList(fails: { string }): string
	local shown = table.move(fails, 1, math.min(#fails, FAIL_LIST_MAX), 1, {})
	return table.concat(shown, "; ")
		.. if #fails > FAIL_LIST_MAX then string.format(" (+%d)", #fails - FAIL_LIST_MAX) else ""
end

-- A mark passes only when nothing failed and its control failed.
local function newMark(fails: { string }, controlFailed: boolean, detail: string): Mark
	local parts =
		{ detail, if controlFailed then "control failed as expected" else "CONTROL PASSED" }
	if #fails > 0 then
		table.insert(parts, "failed=[" .. failList(fails) .. "]")
	end
	return {
		pass = #fails == 0 and controlFailed,
		controlFailed = controlFailed,
		evidence = table.concat(parts, "; "),
	}
end

local function joinMarks(pure: Mark, live: Mark): Mark
	return {
		pass = pure.pass and live.pass,
		controlFailed = pure.controlFailed and live.controlFailed,
		evidence = "records: " .. pure.evidence .. " | live: " .. live.evidence,
	}
end

local function inHub(p: Player): boolean
	return p:GetAttribute("Mode") == nil
end

local function kit(key: string): any
	return PRODUCTS.Packs[key]
end

local function bundle(): any
	return PRODUCTS.Packs[PRODUCTS.BundleKey]
end

-- Every Kit and the bundle, the rows Reconcile reads.
local function sellerRows(): { any }
	local rows = ClassKitService.Rows()
	table.insert(rows, bundle())
	return rows
end

-- Every id a Kit or the bundle grants: their Owns ids and their flags.
local function sellerIds(): { string }
	local ids: { string } = {}
	for _, row in sellerRows() do
		for _, id in row.Owns or {} do
			table.insert(ids, id)
		end
		table.insert(ids, row.OwnedFlag)
	end
	return ids
end

-- A stored record as a new player has it, with a known wallet.
local function freshRecord(): any
	local record = StatsService._Test.Migrate({ SchemaVersion = 2 })
	record[GEMS] = START_GEMS
	record[GOLD] = RECORD_GOLD
	return record
end

local function ownsAll(record: any, row: any): boolean
	for _, id in row.Owns or {} do
		if not record.Owned.Cosmetics[id] then
			return false
		end
	end
	return record.Owned.Cosmetics[row.OwnedFlag] == true
end

local function resultsSince(from: number, p: Player, kind: string): { { [string]: any } }
	local out = {}
	for i = from + 1, #resultLog do
		local e = resultLog[i]
		if e.player == p and e.kind == kind then
			table.insert(out, e.data)
		end
	end
	return out
end

local function anyResultSince(from: number, p: Player): boolean
	for i = from + 1, #resultLog do
		if resultLog[i].player == p then
			return true
		end
	end
	return false
end

local function anyOpsSince(from: number, p: Player): boolean
	for i = from + 1, #opsLog do
		if opsLog[i].player == p then
			return true
		end
	end
	return false
end

local function opsReasonSince(from: number, p: Player, reason: string): boolean
	for i = from + 1, #opsLog do
		local e = opsLog[i]
		if e.player == p and e.reason == reason then
			return true
		end
	end
	return false
end

local function lastError(from: number, p: Player): { [string]: any }?
	local errors = resultsSince(from, p, "Error")
	return errors[#errors]
end

local function setGems(p: Player, amount: number)
	local now = profileOf(p)[GEMS]
	if now ~= amount then
		StatsService._Test.Grant(p, { { Op = "Add", Path = GEMS, Amount = amount - now } })
	end
end

local function waitFor(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait(POLL_SECONDS)
	end
	return test()
end

-- ─── The oracle (K3 section 3): the rows, the record and the switches; never Shared.ClassKits ──

type Switches = { devSale: boolean, devBundleSale: boolean }

local function ownsId(record: any, id: any): boolean
	return type(id) == "string" and record.Owned.Cosmetics[id] == true
end

local function grantRow(record: any, row: any)
	for _, id in row.Owns or {} do
		record.Owned.Cosmetics[id] = true
	end
	record.Owned.Cosmetics[row.OwnedFlag] = true
end

-- The first total Xp of a level, on Progression's curve.
local function firstXpOf(level: number): number
	local xp = 0
	for n = 1, level - 1 do
		xp += Progression.XpForNext(n)
	end
	return xp
end

-- The Profile_Sync view Shared.ClassKits reads, from a record: Level from its Xp, Offers.Purchased from its ledger.
local function viewOf(record: any): { [string]: any }
	return {
		Owned = record.Owned,
		Equipped = record.Equipped,
		Level = Progression.LevelFor(record.Xp),
		Offers = { Purchased = next(record.Receipts) ~= nil },
	}
end

-- A2 on a record: Level >= Offers.ChampionMinLevel, the Starter flag, or (ChampionAfterPurchase) a receipt.
local function oracleEligible(record: any): boolean
	if Progression.LevelFor(record.Xp) >= OFFERS.ChampionMinLevel then
		return true
	end
	local starter = PRODUCTS.Packs.Starter
	if starter and ownsId(record, starter.OwnedFlag) then
		return true
	end
	return OFFERS.ChampionAfterPurchase == true and next(record.Receipts) ~= nil
end

local function oracleKitOn(row: any, sw: Switches): boolean
	return type(row.GemPrice) == "number"
		and row.GemPrice > 0
		and (row.GemEnabled == true or sw.devSale)
end

local function oracleBundleOn(row: any, sw: Switches): boolean
	return type(row.ProductId) == "number"
		and row.ProductId > 0
		and (row.Enabled == true or sw.devBundleSale)
end

local function oracleOffer(key: string, record: any, sw: Switches): boolean
	local row = PRODUCTS.Packs[key]
	if not row or ownsId(record, row.OwnedFlag) then
		return false
	elseif row.Kind == KITS.Kind then
		return oracleKitOn(row, sw)
	elseif row.Kind == KITS.BundleKind then
		return oracleBundleOn(row, sw) and oracleEligible(record)
	end
	return false
end

-- A product-only row in the room: shown when owned or its Source is on offer.
local function oracleShows(row: any, record: any, sw: Switches): boolean
	return ownsId(record, row.Id)
		or (type(row.Source) == "string" and oracleOffer(row.Source, record, sw))
end

-- "off": no Kit and no bundle on, on any path; "on": all 8 Kits and the bundle; else "mixed".
local function oracleMode(sw: Switches): string
	local kitsOn = 0
	for _, key in PRODUCTS.ClassKitOrder do
		if oracleKitOn(PRODUCTS.Packs[key], sw) then
			kitsOn += 1
		end
	end
	local bundleOn = oracleBundleOn(bundle(), sw)
	if kitsOn == 0 and not bundleOn then
		return "off"
	elseif kitsOn == #PRODUCTS.ClassKitOrder and bundleOn then
		return "on"
	end
	return "mixed"
end

-- What the client must show this player now (K3 section 3).
local function oracleShelf(record: any, sw: Switches, probePrice: any): { [string]: any }
	local cards: { [string]: boolean } = {}
	local classButtons: { [string]: boolean } = {}
	local anyCard = false
	for _, key in PRODUCTS.ClassKitOrder do
		local row = kit(key)
		local shown = ownsId(record, row.OwnedFlag) or oracleOffer(key, record, sw)
		cards[key] = shown
		classButtons[row.ClassId] = shown
		anyCard = anyCard or shown
	end
	local roomRows: { [string]: { shown: { string }, locked: { string } } } = {}
	for _, slot in ROOM_SLOTS do
		roomRows[slot] = { shown = {}, locked = {} }
	end
	for _, row in COSMETICS.List do
		local slotRows = roomRows[row.Slot]
		if row.ProductOnly and slotRows and oracleShows(row, record, sw) then
			table.insert(slotRows.shown, row.Id)
			if not ownsId(record, row.Id) then
				table.insert(slotRows.locked, row.Id)
			end
		end
	end
	for _, slotRows in roomRows do
		table.sort(slotRows.shown)
		table.sort(slotRows.locked)
	end
	return {
		cards = cards,
		classButtons = classButtons,
		kitsTitle = anyCard,
		kitGrid = anyCard,
		champion = oracleOffer(PRODUCTS.BundleKey, record, sw)
			and type(probePrice) == "number"
			and probePrice > 0,
		room = roomRows,
		mode = oracleMode(sw),
		eligible = oracleEligible(record),
	}
end

local function switchesOf(p: Player): Switches
	return {
		devSale = p:GetAttribute(DEV_SALE) == true,
		devBundleSale = p:GetAttribute(DEV_BUNDLE_SALE) == true,
	}
end

-- The sale state as the server's rows and this player's switches have it (kitJudge compares the client's).
local function serverSaleState(p: Player): { [string]: any }
	local sw = switchesOf(p)
	local gemOnSale = 0
	for _, key in PRODUCTS.ClassKitOrder do
		if PRODUCTS.IsGemOnSale(kit(key)) then
			gemOnSale += 1
		end
	end
	return {
		devSale = sw.devSale,
		devBundleSale = sw.devBundleSale,
		kitsGemOnSale = gemOnSale,
		bundleOnSale = PRODUCTS.IsOnSale(bundle()),
		mode = oracleMode(sw),
	}
end

-- The A2 rule that holds for a record, or nil.
local function eligibleBy(record: any): string?
	if Progression.LevelFor(record.Xp) >= OFFERS.ChampionMinLevel then
		return "level"
	end
	local starter = PRODUCTS.Packs.Starter
	if starter and ownsId(record, starter.OwnedFlag) then
		return "starter"
	elseif OFFERS.ChampionAfterPurchase == true and next(record.Receipts) ~= nil then
		return "purchase"
	end
	return nil
end

-- Pins A2 for a run: with no rule holding, adds Xp (Op "Add", Path "Xp", as RewardService does) up to the first Xp of
-- Offers.ChampionMinLevel. A harness match pays no meta (RewardService.MatchHasMeta), so no level reward lands; the
-- metaGrant restore puts the Xp back.
local function pinEligible(p: Player): (string?, boolean)
	local live = profileOf(p)
	local by = eligibleBy(live)
	if by then
		return by, false
	end
	local need = firstXpOf(OFFERS.ChampionMinLevel) - live.Xp
	StatsService._Test.Grant(p, { { Op = "Add", Path = "Xp", Amount = need } })
	return eligibleBy(profileOf(p)), true
end

local function digitsOf(text: any): string
	return (string.gsub(tostring(text), "%D", ""))
end

-- ─── Rows ─────────────────────────────────────────────────────────────────

type RowsInput = {
	packs: { [string]: any },
	order: { string },
	byClass: { [string]: any },
	byProductId: { [number]: any },
	bundleKey: string,
	rows: { [string]: any },
	list: { any },
	pool: (string, string) -> { string },
}

local function realRowsInput(): RowsInput
	return {
		packs = PRODUCTS.Packs,
		order = PRODUCTS.ClassKitOrder,
		byClass = PRODUCTS.ClassKitByClass,
		byProductId = PRODUCTS.ByProductId,
		bundleKey = PRODUCTS.BundleKey,
		rows = COSMETICS.Rows,
		list = COSMETICS.List,
		pool = CrateService.Pool,
	}
end

-- CrateService.Pool's rule over a stand-in list.
local function poolFrom(list: { any }): (string, string) -> { string }
	return function(crateId: string, rarity: string): { string }
		local out = {}
		for _, row in list do
			if row.Rarity == rarity and table.find(row.Crates, crateId) then
				table.insert(out, row.Id)
			end
		end
		return out
	end
end

local function checkSellerOwns(
	input: RowsInput,
	key: string,
	row: any,
	productOnly: { [string]: string },
	problem: (string) -> ()
): (number, number)
	local outfits, titles = 0, 0
	for _, id in row.Owns or {} do
		local cosmetic = input.rows[id]
		local copies = 0
		for _, listed in input.list do
			if listed.Id == id then
				copies += 1
			end
		end
		if not cosmetic or copies ~= 1 then
			problem(id .. " has " .. copies .. " rows")
			continue
		end
		if
			cosmetic.ProductOnly ~= true
			or cosmetic.InIndex ~= false
			or #cosmetic.Crates > 0
			or cosmetic.Free == true
		then
			problem(id .. " is not product-only")
		end
		if cosmetic.Source ~= key then
			problem(id .. " Source " .. tostring(cosmetic.Source))
		end
		if #id > META.Remote.IdMaxLength then
			problem(id .. " is too long")
		end
		if productOnly[id] then
			problem(id .. " is sold twice")
		end
		productOnly[id] = key
		if cosmetic.Slot == OUTFIT_SLOT then
			outfits += 1
			if cosmetic.ClassId ~= row.ClassId then
				problem(id .. " ClassId " .. tostring(cosmetic.ClassId))
			end
		elseif cosmetic.Slot == TITLE_SLOT then
			titles += 1
		end
	end
	return outfits, titles
end

local function checkKitRow(input: RowsInput, key: string, row: any, problem: (string) -> ())
	local classes = row.OwnsClasses
	if classes ~= nil and not (#classes == 1 and classes[1] == row.ClassId) then
		problem(key .. " OwnsClasses")
	end
	local needs = row.NeedsClass
	if needs ~= nil and (classes ~= nil or needs ~= row.ClassId or needs == DEFAULT_CLASS) then
		problem(key .. " NeedsClass")
	end
	if classes == nil and needs == nil and row.ClassId ~= DEFAULT_CLASS then
		problem(key .. " neither grants nor needs its class")
	end
	if not (type(row.GemPrice) == "number" and row.GemPrice > 0) then
		problem(key .. " GemPrice")
	end
	if
		row.Enabled ~= false
		or row.ProductId ~= nil
		or row.PreviewRobux ~= nil
		or row.DuplicateGems ~= nil
	then
		problem(key .. " has a Robux field or is Enabled")
	end
	for _, pack in input.byProductId do
		if pack == row then
			problem(key .. " is in ByProductId")
		end
	end
end

local function checkBundleRow(input: RowsInput, key: string, row: any, problem: (string) -> ())
	local id = row.ProductId
	if not (type(id) == "number" and id > 0) or input.byProductId[id] ~= row then
		problem(key .. " ProductId " .. tostring(id))
	end
	if not (type(row.PreviewRobux) == "number" and row.PreviewRobux <= ROBUX_CAP) then
		problem(key .. " PreviewRobux " .. tostring(row.PreviewRobux))
	end
	if not (row.Gems > 0) then
		problem(key .. " Gems")
	end
end

-- Product-only ids anywhere a player could get them without the sale.
local function checkReach(
	input: RowsInput,
	productOnly: { [string]: string },
	problem: (string) -> ()
)
	for _, crateId in META.Crates.Order do
		for _, rarity in META.RarityOrder do
			for _, id in input.pool(crateId, rarity) do
				if productOnly[id] then
					problem(id .. " is in the " .. crateId .. " pool")
				end
			end
		end
	end
	for _, offer in META.Store.Rotation do
		if productOnly[offer.OfferId] then
			problem(offer.OfferId .. " is a store offer")
		end
	end
	for _, page in META.Index.Pages do
		for _, reward in page.Rewards do
			if reward.Own and productOnly[reward.Own] then
				problem(reward.Own .. " is an Index reward")
			end
		end
	end
	local looks: { any } = {}
	for _, look in META.Character.BotLooks do
		table.insert(looks, look)
	end
	for _, look in META.Character.NpcLooks do
		table.insert(looks, look)
	end
	for _, look in META.HubBots.Looks do
		table.insert(looks, look)
	end
	for _, look in looks do
		for _, id in look do
			if productOnly[id] then
				problem(id .. " is in a bot look")
			end
		end
	end
end

-- Every problem with the Kit and bundle rows; empty when they hold the spec's contract.
local function rowProblems(input: RowsInput): { string }
	local problems: { string } = {}
	local function problem(text: string)
		table.insert(problems, text)
	end
	if #input.order ~= #CLASSES.Order then
		problem("ClassKitOrder has " .. #input.order)
	end
	local sellers: { [string]: any } = {}
	for i, classId in CLASSES.Order do
		local key = input.order[i]
		local row = if key then input.packs[key] else nil
		if not row then
			problem("no Kit for " .. classId)
			continue
		end
		if row.Key ~= key or row.Kind ~= KITS.Kind or row.ClassId ~= classId then
			problem(key .. " key, kind or class")
		end
		if input.byClass[classId] ~= row then
			problem("ClassKitByClass " .. classId)
		end
		sellers[key] = row
	end
	local kitCount, bundleCount = 0, 0
	for key, row in input.packs do
		if row.Kind == KITS.Kind then
			kitCount += 1
			if not sellers[key] then
				problem(key .. " is not in ClassKitOrder")
			end
		elseif row.Kind == KITS.BundleKind then
			bundleCount += 1
			sellers[key] = row
			if key ~= input.bundleKey then
				problem(key .. " is not the BundleKey")
			end
		end
		local id = row.ProductId
		if row.Enabled == true and not (type(id) == "number" and id > 0) then
			problem(key .. " is Enabled with no ProductId")
		end
	end
	if kitCount ~= #CLASSES.Order or bundleCount ~= 1 then
		problem(string.format("%d Kit rows and %d bundle rows", kitCount, bundleCount))
	end
	-- One sale state (K3): the 8 Kits' GemEnabled and the bundle's Enabled are all true or all false.
	local rowsOn, rowsOff = 0, 0
	local saleRows = {}
	for _, key in input.order do
		table.insert(saleRows, { input.packs[key], "GemEnabled" })
	end
	table.insert(saleRows, { input.packs[input.bundleKey], "Enabled" })
	for _, entry in saleRows do
		local row = entry[1]
		if row and row[entry[2]] == true then
			rowsOn += 1
		elseif row then
			rowsOff += 1
		end
	end
	if rowsOn > 0 and rowsOff > 0 then
		problem(string.format("mixed sale state: %d rows on, %d off", rowsOn, rowsOff))
	end
	local productOnly: { [string]: string } = {}
	for key, row in sellers do
		local flag = row.OwnedFlag
		if flag ~= key or input.rows[flag] ~= nil or table.find(row.Owns or {}, flag) then
			problem(key .. " OwnedFlag " .. tostring(flag))
		end
		if row.Reconcile ~= true or #(row.Owns or {}) == 0 then
			problem(key .. " Reconcile or Owns")
		end
		local outfits, titles = checkSellerOwns(input, key, row, productOnly, problem)
		if row.Kind == KITS.Kind then
			if outfits ~= 1 or titles ~= 1 then
				problem(string.format("%s owns %d outfits and %d titles", key, outfits, titles))
			end
			checkKitRow(input, key, row, problem)
		else
			checkBundleRow(input, key, row, problem)
		end
	end
	for _, cosmetic in input.list do
		if cosmetic.Source ~= nil and productOnly[cosmetic.Id] ~= cosmetic.Source then
			problem(cosmetic.Id .. " names a Source that does not sell it")
		end
	end
	checkReach(input, productOnly, problem)
	return problems
end

local function mentions(problems: { string }, needle: string): boolean
	for _, text in problems do
		if string.find(text, needle, 1, true) then
			return true
		end
	end
	return false
end

local function rowsMark(): Mark
	local real = realRowsInput()
	local found = rowProblems(real)
	-- Control A: the Knight outfit also in the Wood Chest.
	local outfit = table.clone(real.rows[CONTROL_OUTFIT])
	outfit.Crates = { CONTROL_CRATE }
	local rowsA = table.clone(real.rows)
	rowsA[CONTROL_OUTFIT] = outfit
	local listA = {}
	for _, row in real.list do
		table.insert(listA, if row.Id == CONTROL_OUTFIT then outfit else row)
	end
	local inputA = table.clone(real)
	inputA.rows, inputA.list, inputA.pool = rowsA, listA, poolFrom(listA)
	local caughtA = mentions(rowProblems(inputA), CONTROL_OUTFIT)
	-- Control B: the Knight Kit Enabled with no ProductId.
	local enabled = table.clone(real.packs[CONTROL_KIT])
	enabled.Enabled = true
	local packsB = table.clone(real.packs)
	packsB[CONTROL_KIT] = enabled
	local byClassB = table.clone(real.byClass)
	byClassB[enabled.ClassId] = enabled
	local inputB = table.clone(real)
	inputB.packs, inputB.byClass = packsB, byClassB
	local caughtB = mentions(rowProblems(inputB), CONTROL_KIT)
	-- Control C (K3): only the Tank Kit's GemEnabled flipped, a half flip.
	local half = table.clone(real.packs[CONTROL_HALF_KIT])
	half.GemEnabled = not (half.GemEnabled == true)
	local packsC = table.clone(real.packs)
	packsC[CONTROL_HALF_KIT] = half
	local byClassC = table.clone(real.byClass)
	byClassC[half.ClassId] = half
	local inputC = table.clone(real)
	inputC.packs, inputC.byClass = packsC, byClassC
	local caughtC = mentions(rowProblems(inputC), "mixed sale state")
	return newMark(
		found,
		caughtA and caughtB and caughtC,
		string.format(
			"%d Kits, %d problems; stand-in outfit in a chest caught=%s, stand-in Kit Enabled caught=%s, stand-in half flip caught=%s",
			#ClassKitService.Rows(),
			#found,
			tostring(caughtA),
			tostring(caughtB),
			tostring(caughtC)
		)
	)
end

-- ─── Ledger and Live (the Champion Bundle's receipts) ─────────────────────

-- The GrantOps Release 1 shipped: Gems and Owns, no OwnedFlag op. Ledger's control.
local function release1GrantOps(pack: any): { StatsService.Op }
	local ops: { StatsService.Op } = { { Op = "Add", Path = GEMS, Amount = pack.Gems } }
	for _, id in pack.Owns or {} do
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
	end
	return ops
end

local function ledgerMark(): Mark
	local T = StatsService._Test
	local row = bundle()
	local fails: { string } = {}
	local fresh = freshRecord()
	local ops = ReceiptService.GrantOps(row)
	local st1, rec1 = T.Receipt(fresh, "K-1", ops)
	local st2: string, st3: string, rec3: any = "none", "none", nil
	if rec1 then
		local before = deepCopy(rec1)
		local rec2
		st2, rec2 = T.Receipt(rec1, "K-1", ops)
		if rec2 ~= nil or not deepEqual(before, rec1) then
			table.insert(fails, "replay changed the record")
		end
		st3, rec3 = T.Receipt(rec1, "K-2", ops)
	end
	if st1 ~= "granted" or st2 ~= "already" or st3 ~= "granted" or not rec1 or not rec3 then
		table.insert(fails, string.format("ledger %s/%s/%s", st1, st2, st3))
	else
		if rec1[GEMS] ~= fresh[GEMS] + row.Gems or not ownsAll(rec1, row) then
			table.insert(fails, "first grant")
		end
		local expected = deepCopy(rec1)
		expected[GEMS] += row.Gems
		expected.Receipts["K-2"] = rec3.Receipts["K-2"]
		if not deepEqual(expected, rec3) then
			table.insert(fails, "a new PurchaseId paid more than its Gems")
		end
		if rec1[GOLD] ~= fresh[GOLD] or rec3[GOLD] ~= fresh[GOLD] then
			table.insert(fails, "HubGold moved")
		end
		if StoreService.PackRefusal(row, rec1, true) ~= "owned" then
			table.insert(fails, "owner not refused")
		end
	end
	local freshCode = if PRODUCTS.IsOnSale(row) then nil else "disabled"
	if StoreService.PackRefusal(row, fresh, true) ~= freshCode then
		table.insert(fails, "fresh bundle refusal")
	end
	local owner = deepCopy(fresh)
	for _, kitRow in ClassKitService.Rows() do
		owner.Owned.Cosmetics[kitRow.OwnedFlag] = true
	end
	local kitsRefused = 0
	for _, kitRow in ClassKitService.Rows() do
		local a = StoreService.PackRefusal(kitRow, fresh, true)
		local b = StoreService.PackRefusal(kitRow, owner, true)
		if a == "disabled" and b == "disabled" then
			kitsRefused += 1
		else
			table.insert(fails, string.format("%s %s/%s", kitRow.Key, tostring(a), tostring(b)))
		end
	end
	local _, control = T.Receipt(fresh, "K-1", release1GrantOps(row))
	local controlFailed = control ~= nil
		and not control.Owned.Cosmetics[row.OwnedFlag]
		and StoreService.PackRefusal(row, control, true) ~= "owned"
	return newMark(
		fails,
		controlFailed,
		string.format(
			"bundle %s/%s/%s, +%d Gems a receipt; Kits refused disabled %d/%d",
			st1,
			st2,
			st3,
			row.Gems,
			kitsRefused,
			#ClassKitService.Rows()
		)
	)
end

local function liveMark(p: Player): (Mark, { [string]: any })
	local row = bundle()
	local fails: { string } = {}
	local prompted: { number } = {}
	local function stand(_who: Player, productId: number)
		table.insert(prompted, productId)
	end
	local function refusal(key: string): string
		RateLimiter.Clear(p)
		local from = #resultLog
		StoreService._TestPrompt(p, key, stand)
		local e = lastError(from, p)
		return if e then tostring(e.code) else "none"
	end
	local rowOn = PRODUCTS.IsOnSale(row)
	-- DevBundleSale cleared for one call: the row's own state decides.
	local switchWas = p:GetAttribute(DEV_BUNDLE_SALE)
	p:SetAttribute(DEV_BUNDLE_SALE, nil)
	local offCode = refusal(row.Key)
	local offPrompts = #prompted
	p:SetAttribute(DEV_BUNDLE_SALE, switchWas)
	if
		offCode ~= (if rowOn then "none" else "disabled")
		or offPrompts ~= (if rowOn then 1 else 0)
	then
		table.insert(fails, string.format("switch off: %s, %d prompts", offCode, offPrompts))
	end
	-- The switch restored (kitBegin sets it): StoreService.OnSale says on sale, and the prompt goes to the bundle's id.
	local onSale = StoreService.OnSale(p, row)
	local onCode = refusal(row.Key)
	if not onSale or onCode ~= "none" then
		table.insert(fails, string.format("switch on: OnSale %s, %s", tostring(onSale), onCode))
	end
	if row.ProductId ~= BUNDLE_PRODUCT_ID or PRODUCTS.ByProductId[BUNDLE_PRODUCT_ID] ~= row then
		table.insert(fails, "ByProductId[" .. BUNDLE_PRODUCT_ID .. "] is not the bundle row")
	end
	local kitFrom = #prompted
	local kitsRefused = 0
	for _, kitRow in ClassKitService.Rows() do
		local code = refusal(kitRow.Key)
		if code == "disabled" then
			kitsRefused += 1
		else
			table.insert(fails, kitRow.Key .. " " .. code)
		end
	end
	if #prompted ~= kitFrom then
		table.insert(fails, "a Kit prompted Robux")
	end
	local granted = Enum.ProductPurchaseDecision.PurchaseGranted
	local gems0 = profileOf(p)[GEMS]
	local id = RECEIPT_PREFIX .. os.time() .. "-" .. math.random(RANDOM_MIN, RANDOM_MAX)
	local receipt = { PlayerId = p.UserId, ProductId = row.ProductId, PurchaseId = id }
	local from = #resultLog
	local first = ReceiptService.Process(receipt)
	local live = profileOf(p)
	local grantedOnce = first == granted
		and live[GEMS] == gems0 + row.Gems
		and live.Receipts[id] ~= nil
		and ownsAll(live, row)
		and p:GetAttribute(PASS_PREFIX .. row.Key) == true
		and #resultsSince(from, p, "Bought") == 1
	if not grantedOnce then
		table.insert(fails, "first receipt")
	end
	local snapshot = deepCopy(profileOf(p))
	from = #resultLog
	local again = ReceiptService.Process(receipt)
	local unchanged = again == granted
		and deepEqual(snapshot, profileOf(p))
		and #resultsSince(from, p, "Bought") == 0
	if not unchanged then
		table.insert(fails, "the replay changed the profile")
	end
	if refusal(row.Key) ~= "owned" then
		table.insert(fails, "owner not refused")
	end
	local expected = (if rowOn then 1 else 0) + 1
	local wrongIds = 0
	for _, productId in prompted do
		if productId ~= BUNDLE_PRODUCT_ID then
			wrongIds += 1
		end
	end
	if #prompted ~= expected or wrongIds > 0 then
		table.insert(
			fails,
			string.format("prompted %d of %d (%d to another id)", #prompted, expected, wrongIds)
		)
	end
	-- Control: a "retry" with a fresh PurchaseId is a new purchase, so it must show as a change.
	local beforeControl = deepCopy(profileOf(p))
	ReceiptService.Process({
		PlayerId = p.UserId,
		ProductId = row.ProductId,
		PurchaseId = id .. "-new",
	})
	local controlFailed = not deepEqual(beforeControl, profileOf(p))
	local summary = {
		granted = if grantedOnce then 1 else 0,
		replayed = 1,
		changedOnReplay = if unchanged then 0 else 1,
		prompts = #prompted,
		expected = expected,
		promptedId = prompted[#prompted],
	}
	local mark = newMark(
		fails,
		controlFailed,
		string.format(
			"granted=%d replayed=1 changedOnReplay=%d promptedId=%s prompts=%d of %d; switch off %s, on %s; Kits disabled %d/%d",
			summary.granted,
			summary.changedOnReplay,
			tostring(summary.promptedId),
			#prompted,
			expected,
			offCode,
			onCode,
			kitsRefused,
			#ClassKitService.Rows()
		)
	)
	return mark, summary
end

-- ─── Class and GemPath (the Gem path) ─────────────────────────────────────

-- A Gem buy on a stored record: the refusal, else the record after the ops.
local function buyOn(
	record: any,
	row: any,
	refuse: (any, any, boolean, boolean) -> string?,
	opsOf: (any, any) -> { StatsService.Op }
): (string?, any)
	local code = refuse(row, record, true, true)
	if code then
		return code, record
	end
	return nil, StatsService._Test.Merge(record, opsOf(row, record))
end

local function classMark(): Mark
	local fails: { string } = {}
	local refuse, gemOps = ClassKitService.GemRefusal, ClassKitService.GemOps
	local knight = kit(OWNED_CLASS_KIT)
	local owner = freshRecord()
	owner.Owned.Classes[knight.ClassId] = true
	local code, after = buyOn(owner, knight, refuse, gemOps)
	if
		code ~= nil
		or after[GEMS] ~= owner[GEMS] - knight.GemPrice
		or after[GOLD] ~= owner[GOLD]
		or not after.Owned.Classes[knight.ClassId]
		or not ownsAll(after, knight)
	then
		table.insert(fails, "owning the class: " .. tostring(code))
	end
	local medic = kit(NEW_CLASS_KIT)
	local learner = freshRecord()
	local code2, after2 = buyOn(learner, medic, refuse, gemOps)
	if
		code2 ~= nil
		or learner.Owned.Classes[medic.ClassId]
		or not after2.Owned.Classes[medic.ClassId]
		or after2[GOLD] ~= learner[GOLD]
		or after2[GEMS] ~= learner[GEMS] - medic.GemPrice
	then
		table.insert(fails, "without the class: " .. tostring(code2))
	end
	local tank = kit(NEEDS_CLASS_KIT)
	local code3, after3 = buyOn(freshRecord(), tank, refuse, gemOps)
	if code3 ~= "classfirst" or after3.Owned.Cosmetics[tank.OwnedFlag] then
		table.insert(fails, "without the Tank: " .. tostring(code3))
	end
	-- Control: a GemOps that also charges the class's Gold unlock.
	local function overcharge(row: any, record: any): { StatsService.Op }
		local ops = gemOps(row, record)
		local unlock = CLASSES.Rows[row.ClassId].Unlock
		if unlock.Kind == GOLD_UNLOCK then
			table.insert(ops, { Op = "Add", Path = GOLD, Amount = -unlock.Amount })
		end
		return ops
	end
	local _, charged = buyOn(owner, knight, refuse, overcharge)
	return newMark(
		fails,
		charged[GOLD] ~= owner[GOLD],
		string.format(
			"owning %s: -%d Gems, Gold +-0; %s added; %s %s",
			knight.ClassId,
			knight.GemPrice,
			medic.ClassId,
			tank.Key,
			tostring(code3)
		)
	)
end

local function gemPathPure(): Mark
	local fails: { string } = {}
	local refuse = ClassKitService.GemRefusal
	local row = kit(FUNDS_KIT)
	local poor = freshRecord()
	poor[GEMS] = FUNDS_GEMS
	local cases = {
		{ "funds", refuse(row, poor, true, true) },
		{ "disabled", refuse(row, freshRecord(), true, false) },
		{ "notloaded", refuse(row, freshRecord(), false, true) },
		{ "classfirst", refuse(kit(NEEDS_CLASS_KIT), freshRecord(), true, true) },
	}
	local owner = freshRecord()
	owner.Owned.Cosmetics[row.OwnedFlag] = true
	table.insert(cases, { "owned", refuse(row, owner, true, true) })
	for _, case in cases do
		if case[1] ~= case[2] then
			table.insert(fails, case[1] .. " got " .. tostring(case[2]))
		end
	end
	if refuse(row, freshRecord(), true, true) ~= nil then
		table.insert(fails, "a full wallet refused")
	end
	-- Control: a GemRefusal without the funds check lets the 100-Gem wallet own the Kit.
	local function noFunds(r: any, record: any, loaded: boolean, onSale: boolean): string?
		local code = refuse(r, record, loaded, onSale)
		return if code == "funds" then nil else code
	end
	local _, bought = buyOn(poor, row, noFunds, ClassKitService.GemOps)
	return newMark(
		fails,
		bought.Owned.Cosmetics[row.OwnedFlag] == true,
		string.format("%d refusals read", #cases)
	)
end

local function gemPathLive(p: Player): Mark
	local fails: { string } = {}
	local function buy(key: any, rows: { [string]: any }?): number
		RateLimiter.Clear(p)
		local from = #resultLog
		ClassKitService._TestBuy(p, key, rows)
		return from
	end
	local function expectCode(
		key: string,
		want: string,
		rows: { [string]: any }?
	): { [string]: any }?
		local from = buy(key, rows)
		local e = lastError(from, p)
		if not e or e.code ~= want then
			table.insert(fails, key .. " wanted " .. want .. ", got " .. tostring(e and e.code))
		end
		return e
	end
	local row = kit(FUNDS_KIT)
	setGems(p, FUNDS_GEMS)
	local before = deepCopy(profileOf(p))
	local e = expectCode(FUNDS_KIT, "funds")
	if not e or e.short ~= row.GemPrice - FUNDS_GEMS or e.currency ~= GEMS then
		table.insert(fails, "short " .. tostring(e and e.short))
	end
	if not deepEqual(before, profileOf(p)) then
		table.insert(fails, "a refusal changed the profile")
	end
	setGems(p, START_GEMS)
	-- "disabled" on a stand-in clone of the Kit row (GemEnabled false, no DevKitSale), so it holds with the real rows on
	-- (R2-K3-GEMPATH). The shared Packs table is never written.
	local standRows = table.clone(PRODUCTS.Packs)
	local standRow = table.clone(row)
	standRow.GemEnabled = false
	standRows[FUNDS_KIT] = standRow
	p:SetAttribute(DEV_SALE, nil)
	expectCode(FUNDS_KIT, "disabled", standRows)
	p:SetAttribute(DEV_SALE, true)
	expectCode(NEEDS_CLASS_KIT, "classfirst")
	local junk: { any } = {
		42,
		false,
		"NoSuchKey",
		string.rep("x", JUNK_LENGTH),
		"GemPouch",
		PRODUCTS.BundleKey,
	}
	local quiet = 0
	for _, value in junk do
		local opsFrom = #opsLog
		local from = buy(value)
		if anyResultSince(from, p) or anyOpsSince(opsFrom, p) then
			table.insert(fails, "junk " .. tostring(value):sub(1, 16) .. " answered")
		else
			quiet += 1
		end
	end
	local target = kit(BUY_KIT)
	local start = deepCopy(profileOf(p))
	local from = buy(BUY_KIT)
	local live = profileOf(p)
	local bought = resultsSince(from, p, "Bought")
	if
		#bought ~= 1
		or bought[1].classKit ~= BUY_KIT
		or live[GEMS] ~= start[GEMS] - target.GemPrice
		or live[GOLD] ~= start[GOLD]
		or not ownsAll(live, target)
		or not live.Owned.Classes[target.ClassId]
	then
		table.insert(fails, "the real buy")
	end
	local gemsAfter = live[GEMS]
	expectCode(BUY_KIT, "owned")
	if profileOf(p)[GEMS] ~= gemsAfter then
		table.insert(fails, "a second buy charged")
	end
	local started = api.start({ mode = INMATCH_MODE, bots = 1, brains = "idle" })
	if started.ok then
		expectCode(FUNDS_KIT, "inmatch")
		api.stop({ matchId = started.matchId })
		if not waitFor(MATCH_LEAVE_SECONDS, function()
			return inHub(p)
		end) then
			table.insert(fails, "still in the match")
		end
	else
		table.insert(fails, "inmatch not run: " .. tostring(started.error))
	end
	-- This part's control is the records part's (gemPathPure), joined into the same mark.
	return newMark(
		fails,
		true,
		string.format(
			"disabled on a stand-in row; junk quiet %d/%d; bought %s for %d Gems",
			quiet,
			#junk,
			BUY_KIT,
			target.GemPrice
		)
	)
end

-- ─── Reconcile ────────────────────────────────────────────────────────────

-- A stand-in Kit row with two more Owns ids, and the cosmetic rows that know them.
local function reconcileStandIns(key: string): (any, { [string]: any })
	local row = table.clone(kit(key))
	local owns = table.clone(row.Owns)
	table.insert(owns, STAND_IN_EXTRA)
	table.insert(owns, STAND_IN_PLAIN)
	row.Owns = owns
	local rows = table.clone(COSMETICS.Rows)
	rows[STAND_IN_EXTRA] = {
		Id = STAND_IN_EXTRA,
		Slot = TITLE_SLOT,
		Name = STAND_IN_EXTRA,
		Rarity = "Epic",
		Crates = {},
		InIndex = false,
		ProductOnly = true,
		Source = key,
	}
	rows[STAND_IN_PLAIN] = {
		Id = STAND_IN_PLAIN,
		Slot = TITLE_SLOT,
		Name = STAND_IN_PLAIN,
		Rarity = "Epic",
		Crates = { CONTROL_CRATE },
		Source = key,
	}
	return row, rows
end

local function reconcilePure(): Mark
	local T = StatsService._Test
	local fails: { string } = {}
	local target = kit(BUY_KIT)
	local standRow, standRows = reconcileStandIns(BUY_KIT)
	local owner = freshRecord()
	for _, id in target.Owns do
		owner.Owned.Cosmetics[id] = true
	end
	owner.Owned.Cosmetics[target.OwnedFlag] = true
	local ops = ClassKitService.ReconcileOps({ standRow }, owner, standRows)
	local after = T.Merge(owner, ops)
	if
		#ops ~= 1
		or not after.Owned.Cosmetics[STAND_IN_EXTRA]
		or after.Owned.Cosmetics[STAND_IN_PLAIN]
		or after[GEMS] ~= owner[GEMS]
		or after[GOLD] ~= owner[GOLD]
		or not deepEqual(after.Owned.Classes, owner.Owned.Classes)
		or not deepEqual(after.Receipts, owner.Receipts)
	then
		table.insert(fails, "owner " .. #ops .. " ops")
	end
	if #ClassKitService.ReconcileOps({ standRow }, freshRecord(), standRows) ~= 0 then
		table.insert(fails, "a non-owner got ids")
	end
	local partial = deepCopy(owner)
	partial.Owned.Cosmetics[RECONCILE_TAKEN] = nil
	local real = ClassKitService.ReconcileOps(sellerRows(), partial)
	if #real ~= 1 or real[1].Id ~= RECONCILE_TAKEN then
		table.insert(fails, "real rows gave " .. #real .. " ops")
	end
	if #ClassKitService.ReconcileOps(sellerRows(), owner) ~= 0 then
		table.insert(fails, "a full owner got ids")
	end
	-- Control: with no reconcile the owner lacks the stand-in id.
	return newMark(
		fails,
		owner.Owned.Cosmetics[STAND_IN_EXTRA] ~= true,
		"stand-in id added, chest id refused, non-owner untouched"
	)
end

local function reconcileLive(p: Player): Mark
	local fails: { string } = {}
	local target = kit(BUY_KIT)
	local live = profileOf(p)
	if not live.Owned.Cosmetics[target.OwnedFlag] then
		return newMark({ "run kitGemPath first: no Kit owner" }, false, "not run")
	end
	local standRow, standRows = reconcileStandIns(BUY_KIT)
	local before = deepCopy(live)
	local opsFrom = #opsLog
	local added = ClassKitService._TestReconcile(p, { standRow }, standRows)
	live = profileOf(p)
	if
		added ~= 1
		or not live.Owned.Cosmetics[STAND_IN_EXTRA]
		or live.Owned.Cosmetics[STAND_IN_PLAIN]
		or live[GEMS] ~= before[GEMS]
		or live[GOLD] ~= before[GOLD]
		or not deepEqual(live.Owned.Classes, before.Owned.Classes)
		or not deepEqual(live.Receipts, before.Receipts)
		or not opsReasonSince(opsFrom, p, "ClassKit_Reconcile")
	then
		table.insert(fails, "stand-in owner added " .. added)
	end
	local otherRow = reconcileStandIns(FUNDS_KIT)
	if
		not live.Owned.Cosmetics[otherRow.OwnedFlag]
		and ClassKitService._TestReconcile(p, { otherRow }, standRows) ~= 0
	then
		table.insert(fails, "a non-owner got ids")
	end
	-- The real load listener, with its control: a change that is not a load reconciles nothing.
	live.Owned.Cosmetics[RECONCILE_TAKEN] = nil
	StatsService.Touch(p, "harness")
	local controlFailed = profileOf(p).Owned.Cosmetics[RECONCILE_TAKEN] ~= true
	StatsService.Touch(p, "load")
	if profileOf(p).Owned.Cosmetics[RECONCILE_TAKEN] ~= true then
		table.insert(fails, RECONCILE_TAKEN .. " not back after a load")
	end
	return newMark(fails, controlFailed, "stand-in added; " .. RECONCILE_TAKEN .. " back at load")
end

-- ─── Shelf and RoomSource (K2, K3a: Config plus the client's KitProbe evidence) ─────────

local function evidenceOf(id: string): any
	local e = clientEvidence[id]
	return if type(e) == "table" then e else nil
end

-- A non-owner with nothing bought, below the Champion level (A2): the view the room judges.
local function strangerView(): { [string]: any }
	return {
		Owned = { Cosmetics = {}, Classes = {} },
		Equipped = {},
		Level = 1,
		Offers = { Purchased = false },
	}
end

local function kitOutfit(key: string): any
	for _, id in kit(key).Owns or {} do
		local row = COSMETICS.Rows[id]
		if row and row.Slot == OUTFIT_SLOT then
			return row
		end
	end
	return nil
end

-- The six records Shelf's matrix judges (K3 section 3), as stored v3 records.
local function shelfRecords(): { { name: string, record: any } }
	local level = freshRecord()
	level.Xp = firstXpOf(OFFERS.ChampionMinLevel)
	local starter = freshRecord()
	starter.Owned.Cosmetics[PRODUCTS.Packs.Starter.OwnedFlag] = true
	local purchaser = freshRecord()
	purchaser.Receipts["K-PURCHASE"] = os.time()
	local kitsOwner = freshRecord()
	for _, row in ClassKitService.Rows() do
		grantRow(kitsOwner, row)
	end
	local bundleOwner = freshRecord()
	grantRow(bundleOwner, bundle())
	return {
		{ name = "stranger", record = freshRecord() },
		{ name = "level" .. OFFERS.ChampionMinLevel, record = level },
		{ name = "starter", record = starter },
		{ name = "purchaser", record = purchaser },
		{ name = "kitsOwner", record = kitsOwner },
		{ name = "bundleOwner", record = bundleOwner },
	}
end

local SWITCH_STATES: { { name: string, devSale: boolean, devBundleSale: boolean } } = {
	{ name = "none", devSale = false, devBundleSale = false },
	{ name = "DevKitSale", devSale = true, devBundleSale = false },
	{ name = "DevBundleSale", devSale = false, devBundleSale = true },
	{ name = "both", devSale = true, devBundleSale = true },
}

-- Config's half of Shelf: Shared.ClassKits equals the oracle in every cell of 6 records x 4 switch states. Controls:
-- an OfferAvailable without the Champion eligibility, the SourceAlways rule and the Release1 rule each disagree.
local function shelfPure(): Mark
	local fails: { string } = {}
	local comparisons, noEligibility, sourceAlways, release1 = 0, 0, 0, 0
	local productOnly: { any } = {}
	for _, row in COSMETICS.List do
		if row.ProductOnly then
			table.insert(productOnly, row)
		end
	end
	-- Control 1: the bundle on sale and not owned, with no A2 check.
	local function noEligibilityOffer(key: string, v: any, flags: ClassKits.Flags): boolean
		local row = ClassKits.Pack(key)
		if row and row.Kind == KITS.BundleKind then
			local devBundle = flags.DevBundleSale == true
				and type(row.ProductId) == "number"
				and row.ProductId > 0
			return v.Owned.Cosmetics[row.OwnedFlag] ~= true
				and (PRODUCTS.IsOnSale(row) or devBundle)
		end
		return ClassKits.OfferAvailable(key, v, flags)
	end
	local records = shelfRecords()
	for _, case in records do
		local v = viewOf(case.record)
		for _, sw in SWITCH_STATES do
			local where = case.name .. "/" .. sw.name
			local flags: ClassKits.Flags =
				{ DevSale = sw.devSale, DevBundleSale = sw.devBundleSale }
			for _, row in sellerRows() do
				comparisons += 1
				local want = oracleOffer(row.Key, case.record, sw)
				if ClassKits.OfferAvailable(row.Key, v, flags) ~= want then
					table.insert(fails, where .. " offer " .. row.Key)
				end
				if noEligibilityOffer(row.Key, v, flags) ~= want then
					noEligibility += 1
				end
			end
			local always: ClassKits.Flags = {
				DevSale = sw.devSale,
				DevBundleSale = sw.devBundleSale,
				Rule = RULE_SOURCE_ALWAYS,
			}
			local ownedOnly: ClassKits.Flags =
				{ DevSale = sw.devSale, DevBundleSale = sw.devBundleSale, Rule = RULE_RELEASE1 }
			for _, row in productOnly do
				comparisons += 1
				local want = oracleShows(row, case.record, sw)
				if ClassKits.ShowsInRoom(row, v, flags) ~= want then
					table.insert(fails, where .. " room " .. row.Id)
				end
				if ClassKits.ShowsInRoom(row, v, always) ~= want then
					sourceAlways += 1
				end
				if ClassKits.ShowsInRoom(row, v, ownedOnly) ~= want then
					release1 += 1
				end
			end
			comparisons += 1
			if ClassKits.ChampionEligible(v) ~= oracleEligible(case.record) then
				table.insert(fails, where .. " ChampionEligible")
			end
		end
	end
	return newMark(
		fails,
		noEligibility > 0 and sourceAlways > 0 and release1 > 0,
		string.format(
			"%d records x %d switch states, %d comparisons, %d disagree; controls disagree: no eligibility %d, SourceAlways %d, Release1 %d",
			#records,
			#SWITCH_STATES,
			comparisons,
			#fails,
			noEligibility,
			sourceAlways,
			release1
		)
	)
end

-- The client's half of Shelf: both readings judged (kitJudge) and passed, and C150Unprompted, when sent, counted 0.
local function shelfClient(): Mark
	local fails: { string } = {}
	local parts: { string } = {}
	local controls = true
	for _, id in { SHELF_SHIPPED_EVIDENCE, SHELF_SALE_EVIDENCE } do
		local j = judged[id]
		if not j then
			table.insert(
				fails,
				string.format("no judgment: send %s, then kitJudge { id = %q }", id, id)
			)
			controls = false
		else
			if not j.pass then
				table.insert(fails, id .. ": " .. j.evidence)
			end
			controls = controls and j.controlFailed == true
			table.insert(parts, id .. " " .. j.evidence)
		end
	end
	local unprompted = evidenceOf(UNPROMPTED_EVIDENCE)
	if unprompted and not (type(unprompted.real) == "table" and unprompted.real.count == 0) then
		table.insert(fails, UNPROMPTED_EVIDENCE .. " counted an unprompted offer")
	end
	table.insert(parts, UNPROMPTED_EVIDENCE .. (if unprompted then " sent" else " not sent"))
	return newMark(fails, controls, table.concat(parts, " || "))
end

local function listText(list: any): string
	return if type(list) == "table" then table.concat(list, ",") else tostring(list)
end

local function sameList(got: any, want: { string }): boolean
	if type(got) ~= "table" then
		return false
	end
	local copy = table.clone(got)
	table.sort(copy)
	return listText(copy) == listText(want)
end

local function sameState(state: any, server: { [string]: any }, fails: { string })
	local s = if type(state) == "table" then state else {}
	for _, key in { "devSale", "devBundleSale", "kitsGemOnSale", "bundleOnSale", "mode" } do
		if s[key] ~= server[key] then
			table.insert(
				fails,
				string.format(
					"sale state %s: client %s, server %s",
					key,
					tostring(s[key]),
					tostring(server[key])
				)
			)
		end
	end
end

-- A Shelf answer against the oracle for this profile and these switches now.
local function judgeShelf(e: any, p: Player): { [string]: any }
	local fails: { string } = {}
	local function want(okay: boolean, what: string)
		if not okay then
			table.insert(fails, what)
		end
	end
	local server = serverSaleState(p)
	sameState(e.state, server, fails)
	want(e.ok == true, "the reading did not complete: " .. tostring(e.why))
	want(server.mode ~= "mixed", "mixed sale state")
	local x = oracleShelf(profileOf(p), switchesOf(p), e.probePrice)
	local real = if type(e.real) == "table" then e.real else {}
	local control = if type(e.control) == "table" then e.control else {}
	local cards = if type(real.cards) == "table" then real.cards else {}
	local buttons = if type(real.classButtons) == "table" then real.classButtons else {}
	local kits = #PRODUCTS.ClassKitOrder
	want(
		real.cardsFound == kits and real.classButtonsFound == kits,
		"KitCards or ClassKitButtons missing"
	)
	local shownCards = 0
	for _, key in PRODUCTS.ClassKitOrder do
		local classId = kit(key).ClassId
		want((cards[key] == true) == x.cards[key], key .. " card " .. tostring(cards[key]))
		want(
			(buttons[classId] == true) == x.classButtons[classId],
			classId .. " Kit button " .. tostring(buttons[classId])
		)
		if x.cards[key] then
			shownCards += 1
		end
	end
	want(
		(real.kitsTitle == true) == x.kitsTitle and (real.kitGrid == true) == x.kitGrid,
		"KitsTitle or KitGrid"
	)
	want(
		(real.champion == true) == x.champion,
		string.format(
			"ChampionBundleRow %s, oracle %s",
			tostring(real.champion),
			tostring(x.champion)
		)
	)
	if x.champion and real.champion == true then
		want(
			digitsOf(real.championLabel) == tostring(math.floor(e.probePrice)),
			string.format(
				"Champion label %q, price %s",
				tostring(real.championLabel),
				tostring(e.probePrice)
			)
		)
	end
	want(real.roomOpen == true, "the room did not open")
	local roomReal = if type(real.room) == "table" then real.room else {}
	local roomParts: { string } = {}
	local notOwnedShown: { string } = {}
	for _, slot in ROOM_SLOTS do
		local got = if type(roomReal[slot]) == "table" then roomReal[slot] else {}
		local exp = x.room[slot]
		want(sameList(got.shown, exp.shown), slot .. " shown [" .. listText(got.shown) .. "]")
		want(sameList(got.locked, exp.locked), slot .. " locked [" .. listText(got.locked) .. "]")
		table.insert(
			roomParts,
			string.format("%s %d shown %d locked", slot, #exp.shown, #exp.locked)
		)
		for _, id in exp.locked do
			table.insert(notOwnedShown, id)
		end
	end
	want(real.unprompted == 0, "an offer came up by itself: " .. tostring(real.unprompted))
	-- The controls: each applies only where the oracle lets it differ; every applicable one must differ.
	local applicable: { string } = {}
	local differ: { string } = {}
	local function applyControl(name: string, applies: boolean, differs: boolean)
		if applies then
			table.insert(applicable, name)
			if differs then
				table.insert(differ, name)
			end
		end
	end
	local preview = if type(control.preview) == "table" then control.preview else {}
	local previewCards = if type(preview.cards) == "table" then preview.cards else {}
	local previewButtons = if type(preview.classButtons) == "table"
		then preview.classButtons
		else {}
	local previewApplies, previewDiffers = false, false
	for _, key in PRODUCTS.ClassKitOrder do
		local classId = kit(key).ClassId
		if not x.cards[key] then
			previewApplies = true
			previewDiffers = previewDiffers or previewCards[key] == true
		end
		if not x.classButtons[classId] then
			previewApplies = true
			previewDiffers = previewDiffers or previewButtons[classId] == true
		end
	end
	if not x.kitsTitle then
		previewApplies = true
		previewDiffers = previewDiffers or preview.kitsTitle == true
	end
	if not x.champion then
		previewApplies = true
		previewDiffers = previewDiffers or preview.champion == true
	end
	applyControl("preview", previewApplies, previewDiffers)
	local always = if type(control.sourceAlways) == "table"
		then control.sourceAlways.outfits
		else nil
	local alwaysShown: { [string]: boolean } = {}
	for _, id in if type(always) == "table" then always else {} do
		alwaysShown[id] = true
	end
	local outfitShown: { [string]: boolean } = {}
	for _, id in x.room.Outfit.shown do
		outfitShown[id] = true
	end
	local alwaysApplies, alwaysDiffers = false, false
	for _, row in COSMETICS.List do
		if
			row.ProductOnly
			and row.Slot == "Outfit"
			and row.Source ~= nil
			and not outfitShown[row.Id]
		then
			alwaysApplies = true
			alwaysDiffers = alwaysDiffers or alwaysShown[row.Id] == true
		end
	end
	applyControl("sourceAlways", alwaysApplies, alwaysDiffers)
	local release1Shown: { [string]: boolean } = {}
	local r1 = if type(control.release1) == "table" then control.release1.shown else nil
	for _, id in if type(r1) == "table" then r1 else {} do
		release1Shown[id] = true
	end
	local release1Differs = false
	for _, id in notOwnedShown do
		release1Differs = release1Differs or release1Shown[id] ~= true
	end
	applyControl("release1", #notOwnedShown > 0, release1Differs)
	local held = if type(control.priceHeld) == "table" then control.priceHeld.champion else nil
	applyControl("priceHeld", x.champion, held == false)
	local controlFailed = #applicable > 0 and #differ == #applicable
	local evidence = string.format(
		"mode %s; cards %d of %d shown as the oracle; champion %s (label %s, price %s); room %s; unprompted %s; controls applicable [%s], differ [%s]",
		server.mode,
		shownCards,
		kits,
		tostring(x.champion),
		tostring(real.championLabel),
		tostring(e.probePrice),
		table.concat(roomParts, ", "),
		tostring(real.unprompted),
		table.concat(applicable, ","),
		table.concat(differ, ",")
	) .. if #fails > 0 then "; failed=[" .. failList(fails) .. "]" else ""
	return {
		pass = #fails == 0 and controlFailed,
		controlFailed = controlFailed,
		mode = server.mode,
		evidence = evidence,
	}
end

-- C151 Price: a Bundle answer while the bundle is on offer.
local function judgeBundlePrice(e: any, p: Player): { [string]: any }
	local fails: { string } = {}
	local function want(okay: boolean, what: string)
		if not okay then
			table.insert(fails, what)
		end
	end
	local row = bundle()
	local server = serverSaleState(p)
	sameState(e.state, server, fails)
	local state = if type(e.state) == "table" then e.state else {}
	local real = if type(e.real) == "table" then e.real else {}
	local probe = if type(e.probe) == "table" then e.probe else {}
	local control = if type(e.control) == "table" then e.control else {}
	local icons = if type(real.icons) == "table" then real.icons else {}
	local price = probe.price
	local priced = type(price) == "number" and price > 0
	want(e.ok == true, "the reading did not complete: " .. tostring(e.why))
	want(state.preview ~= true, "ShopPreview was on")
	want(real.shown == true, "the Champion row is hidden")
	want(priced, "the probe's price " .. tostring(price))
	want(
		priced and digitsOf(real.label) == tostring(math.floor(price)),
		"label " .. tostring(real.label)
	)
	want(real.title == string.lower(row.Name), "Title " .. tostring(real.title))
	want(real.description == string.lower(row.Desc), "Description " .. tostring(real.description))
	want(probe.name == row.Name, "GetProductInfo Name " .. tostring(probe.name))
	want(
		probe.description == row.Desc,
		"GetProductInfo Description " .. tostring(probe.description)
	)
	local controlFailed = control.heldShown == false and control.releasedShown == true
	local evidence = string.format(
		"row shown %s, label %s = price %s; Title and Description as the row %s; product Name and Description as the row %s | reported: Icon %q, Icon2 %q, Icon3 %q, product icon %s; control: held shown %s, released shown %s",
		tostring(real.shown),
		tostring(real.label),
		tostring(price),
		tostring(
			real.title == string.lower(row.Name) and real.description == string.lower(row.Desc)
		),
		tostring(probe.name == row.Name and probe.description == row.Desc),
		tostring(icons.Icon),
		tostring(icons.Icon2),
		tostring(icons.Icon3),
		tostring(probe.icon),
		tostring(control.heldShown),
		tostring(control.releasedShown)
	) .. if #fails > 0 then "; failed=[" .. failList(fails) .. "]" else ""
	return {
		pass = #fails == 0 and controlFailed,
		controlFailed = controlFailed,
		mode = server.mode,
		evidence = evidence,
	}
end

-- C151 Once's client half: a Bundle answer once the bundle is owned. Its control is Once's server half.
local function judgeBundleOwned(e: any, p: Player): { [string]: any }
	local fails: { string } = {}
	local server = serverSaleState(p)
	sameState(e.state, server, fails)
	local real = if type(e.real) == "table" then e.real else {}
	local head = if type(real.head) == "table" then real.head else {}
	local cape = if type(real.cape) == "table" then real.cape else {}
	if e.ok ~= true then
		table.insert(fails, "the reading did not complete: " .. tostring(e.why))
	end
	if real.shown ~= false then
		table.insert(fails, "the Champion row still shows")
	end
	for _, card in { head, cape } do
		if card.shown ~= true or card.locked ~= false then
			table.insert(
				fails,
				string.format(
					"%s shown %s, locked %s",
					tostring(card.id),
					tostring(card.shown),
					tostring(card.locked)
				)
			)
		end
	end
	return {
		pass = #fails == 0,
		controlFailed = true,
		mode = server.mode,
		evidence = string.format(
			"row hidden %s; %s shown %s locked %s; %s shown %s locked %s; control: Once's server half",
			tostring(real.shown == false),
			tostring(head.id),
			tostring(head.shown),
			tostring(head.locked),
			tostring(cape.id),
			tostring(cape.shown),
			tostring(cape.locked)
		) .. if #fails > 0 then "; failed=[" .. failList(fails) .. "]" else "",
	}
end

local JUDGES: { [string]: (any, Player) -> { [string]: any } } = {
	[SHELF_SHIPPED_EVIDENCE] = judgeShelf,
	[SHELF_SALE_EVIDENCE] = judgeShelf,
	[BUNDLE_PRICE_EVIDENCE] = judgeBundlePrice,
	[BUNDLE_OWNED_EVIDENCE] = judgeBundleOwned,
}

-- Judges a stored Shelf or Bundle answer the moment it is sent, against the profile, the switches and Config now, and
-- keeps the judgment for the session (kitBegin does not clear it).
handlers.kitJudge = function(args)
	local id = args.id
	local judge = if type(id) == "string" then JUDGES[id] else nil
	local p = player()
	if not judge then
		return { ok = false, error = "not a judged reading: " .. tostring(id) }
	elseif not p or not StatsService.IsLoaded(p) then
		return { ok = false, error = "no player with a loaded profile" }
	end
	local e = evidenceOf(id)
	if not e then
		return {
			ok = false,
			error = "no client evidence " .. id .. ": send it with clientEvidence first",
		}
	end
	local j = judge(e, p)
	judged[id] = j
	markBaseline()
	return {
		ok = true,
		id = id,
		pass = j.pass,
		mode = j.mode,
		controlFailed = j.controlFailed,
		evidence = j.evidence,
	}
end

-- Config's half of RoomSource: with the Gem path on (DevKitSale), each outfit shows locked with "Comes with the <Kit>",
-- the Champion items read "Comes with the Champion Bundle", and no product-only row is in the Index. Control: the
-- Release 1 rule (owned only) shows no outfit.
local function roomSourcePure(): Mark
	local fails: { string } = {}
	local v = strangerView()
	local on = { DevSale = true }
	local release1 = 0
	for _, key in PRODUCTS.ClassKitOrder do
		local outfit = kitOutfit(key)
		if not outfit then
			table.insert(fails, key .. " has no outfit")
		else
			if not ClassKits.ShowsInRoom(outfit, v, on) then
				table.insert(fails, outfit.Id .. " hidden with DevKitSale")
			end
			if
				ClassKits.SourceLine(outfit) ~= string.format(KITS.Copy.ComesWith, kit(key).Name)
			then
				table.insert(fails, outfit.Id .. " line")
			end
			if ClassKits.ShowsInRoom(outfit, v, { DevSale = true, Rule = RULE_RELEASE1 }) then
				release1 += 1
			end
		end
	end
	local champion = bundle()
	for _, id in champion.Owns or {} do
		local row = COSMETICS.Rows[id]
		if
			not row
			or ClassKits.SourceLine(row) ~= string.format(KITS.Copy.ComesWith, champion.Name)
		then
			table.insert(fails, id .. " line")
		end
	end
	local productOnly, inIndex = 0, 0
	for _, row in COSMETICS.List do
		if row.ProductOnly then
			productOnly += 1
			if row.InIndex ~= false then
				inIndex += 1
			end
		end
	end
	if inIndex > 0 then
		table.insert(fails, string.format("%d product-only rows in the Index", inIndex))
	end
	return newMark(
		fails,
		release1 == 0,
		string.format(
			"%d product-only rows, %d in the Index; Release 1 rule outfits %d",
			productOnly,
			inIndex,
			release1
		)
	)
end

-- The client's half of RoomSource (KitProbe "RoomOutfit", "RoomHead" and "RoomCape" with DevKitSale on).
local function roomSourceClient(): Mark
	local outfit = evidenceOf(OUTFIT_EVIDENCE)
	local head = evidenceOf(HEAD_EVIDENCE)
	local cape = evidenceOf(CAPE_EVIDENCE)
	if not outfit or not head or not cape then
		return newMark({
			string.format(
				"no client evidence: run KitProbe RoomOutfit, RoomHead and RoomCape, then clientEvidence %s, %s, %s",
				OUTFIT_EVIDENCE,
				HEAD_EVIDENCE,
				CAPE_EVIDENCE
			),
		}, false, "client")
	end
	local fails: { string } = {}
	local function want(okay: boolean, what: string)
		if not okay then
			table.insert(fails, what)
		end
	end
	local real = if type(outfit.real) == "table" then outfit.real else {}
	local outfits = if type(real.outfits) == "table" then real.outfits else {}
	want(outfit.devSale == true, "DevKitSale was off")
	want(real.roomOpen == true, "the room did not open")
	want(#outfits == #PRODUCTS.ClassKitOrder, string.format("%d outfits read", #outfits))
	local good = 0
	for _, entry in outfits do
		if
			entry.card == true
			and entry.lineOk == true
			and entry.main == true
			and entry.mainOk == true
			and entry.offerOk == true
		then
			good += 1
		else
			table.insert(fails, tostring(entry.key) .. ": line " .. tostring(entry.line))
		end
	end
	local from = if type(real.fromClasses) == "table" then real.fromClasses else {}
	want(
		from.landed == true
			and from.offerSource == META.Wardrobe.OfferSources.Kit
			and from.offerId == FROM_CLASSES_KIT
			and from.openedFrom == FROM_CLASSES
			and from.returnedTo == META.Wardrobe.Panels.Classes,
		"the Classes Kit button's sheet"
	)
	want(real.inIndex == 0, "product-only rows in the Index")
	for _, e in { head, cape } do
		local r = if type(e.real) == "table" then e.real else {}
		want(
			r.roomOpen == true and r.shownOk == true and r.lineOk == true and r.mainOk == true,
			tostring(e.slot) .. " " .. tostring(r.line)
		)
	end
	local control = if type(outfit.control) == "table" then outfit.control else {}
	local headControl = if type(head.control) == "table" then head.control else {}
	local capeControl = if type(cape.control) == "table" then cape.control else {}
	local controlFailed = control.outfitCards == 0
		and headControl.cards == 0
		and capeControl.cards == 0
	return newMark(
		fails,
		controlFailed,
		string.format(
			"outfits %d of %d with line, button and sheet; from Classes %s (%s, %s); Champion lines %s/%s; control Release1 outfits %s, hat %s, cape %s",
			good,
			#PRODUCTS.ClassKitOrder,
			tostring(from.landed),
			tostring(from.offerId),
			tostring(from.returnedTo),
			tostring(type(head.real) == "table" and head.real.lineOk),
			tostring(type(cape.real) == "table" and cape.real.lineOk),
			tostring(control.outfitCards),
			tostring(headControl.cards),
			tostring(capeControl.cards)
		)
	)
end

local function joinAs(a: Mark, b: Mark, labelA: string, labelB: string): Mark
	return {
		pass = a.pass and b.pass,
		controlFailed = a.controlFailed and b.controlFailed,
		evidence = labelA .. ": " .. a.evidence .. " | " .. labelB .. ": " .. b.evidence,
	}
end

local function joinClient(pure: Mark, client: Mark): Mark
	return {
		pass = pure.pass and client.pass,
		controlFailed = pure.controlFailed and client.controlFailed,
		evidence = "config: " .. pure.evidence .. " | client: " .. client.evidence,
	}
end

-- ─── Tally, commands and the check ────────────────────────────────────────

local function tally(): number
	local n = 0
	for _, name in MARK_NAMES do
		local m = marks[name]
		if m and m.pass then
			n += 1
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, n)
	return n
end

local function needsRun(): (Player?, string?)
	local p = player()
	if not p or not StatsService.IsLoaded(p) then
		return nil, "no player with a loaded profile"
	elseif not run.active then
		return nil, "run kitBegin first"
	elseif not inHub(p) then
		return nil, "the player must be in the hub"
	end
	return p, nil
end

-- Takes the Kit and bundle ids and the fixed-start classes, in memory and in the Studio store.
local function forget(p: Player, ids: { string }, classes: { string }): boolean
	local live = profileOf(p)
	for _, id in ids do
		live.Owned.Cosmetics[id] = nil
	end
	for _, classId in classes do
		live.Owned.Classes[classId] = nil
	end
	local resets: { StatsService.Op } = {}
	for _, slot in META.Slots do
		if table.find(ids, live.Equipped[slot]) then
			table.insert(resets, { Op = "Set", Path = "Equipped." .. slot, Value = "" })
		end
	end
	if table.find(classes, live.Equipped.Class) then
		table.insert(resets, { Op = "Set", Path = "Equipped.Class", Value = DEFAULT_CLASS })
	end
	if #resets > 0 then
		StatsService._Test.Grant(p, resets)
	end
	local session = StatsService._Test.Session(p)
	local clean = true
	if session and session.Persistent then
		clean = false
		local store = DataStoreService:GetDataStore(Config.StudioDataStoreName)
		for _ = 1, Config.Stats.RetryAttempts do
			local ok = pcall(store.UpdateAsync, store, "p_" .. p.UserId, function(old: any)
				if type(old) == "table" and type(old.Owned) == "table" then
					local owned = old.Owned
					for _, id in ids do
						if type(owned.Cosmetics) == "table" then
							owned.Cosmetics[id] = nil
						end
					end
					for _, classId in classes do
						if type(owned.Classes) == "table" then
							owned.Classes[classId] = nil
						end
					end
				end
				return old
			end)
			if ok then
				clean = true
				break
			end
			task.wait(Config.Stats.RetryBaseSeconds)
		end
	end
	PassService.Publish(p)
	StatsService.Touch(p, "harness")
	return clean
end

handlers.kitBegin = function()
	local p = player()
	if not p or not StatsService.IsLoaded(p) then
		return { ok = false, error = "no player with a loaded profile" }
	elseif bundleRun.active then
		return { ok = false, error = "a C151 run is active: run bundleEnd first" }
	elseif not inHub(p) then
		return { ok = false, error = "begin in the hub" }
	end
	local snap = api.metaGrant({ snapshot = true })
	if snap.ok ~= true then
		return { ok = false, error = "snapshot: " .. tostring(snap.error) }
	end
	StatsService._Test.SaveNow(p)
	local clean = forget(p, sellerIds(), FIXED_START_CLASSES)
	setGems(p, START_GEMS)
	local by, pinned = pinEligible(p)
	p:SetAttribute(DEV_SALE, true)
	p:SetAttribute(DEV_BUNDLE_SALE, true)
	table.clear(marks)
	table.clear(opsLog)
	table.clear(resultLog)
	run.active = true
	markBaseline()
	local ok = clean and by ~= nil
	return {
		ok = ok,
		gems = profileOf(p)[GEMS],
		devBundleSale = p:GetAttribute(DEV_BUNDLE_SALE) == true,
		eligibleBy = by,
		pinned = pinned,
		error = if clean
			then (if ok then nil else "eligibility not pinned: run kitEnd to restore")
			else "Studio store not cleaned: run kitEnd to restore",
	}
end

handlers.kitGems = function(args)
	local p, why = needsRun()
	local gems = tonumber(args.gems)
	if not p then
		return { ok = false, error = why }
	elseif not gems or gems < 0 or gems ~= math.floor(gems) then
		return { ok = false, error = "gems must be a whole number >= 0" }
	end
	setGems(p, gems)
	return { ok = true, gems = profileOf(p)[GEMS] }
end

handlers.kitGemPath = function()
	local p, why = needsRun()
	if not p then
		return { ok = false, error = why }
	end
	marks.GemPath = joinMarks(gemPathPure(), gemPathLive(p))
	markBaseline()
	return { ok = true, pass = marks.GemPath.pass, evidence = marks.GemPath.evidence }
end

handlers.kitReceipts = function()
	local p, why = needsRun()
	if not p then
		return { ok = false, error = why }
	end
	local mark, summary = liveMark(p)
	marks.Live = mark
	markBaseline()
	return {
		ok = true,
		granted = summary.granted,
		replayed = summary.replayed,
		changedOnReplay = summary.changedOnReplay,
		pass = mark.pass,
		evidence = mark.evidence,
	}
end

handlers.kitTally = function()
	local n = tally()
	return { ok = true, marks = n, of = #MARK_NAMES, results = marks }
end

handlers.kitEnd = function()
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	p:SetAttribute(DEV_SALE, nil)
	p:SetAttribute(DEV_BUNDLE_SALE, nil)
	local restored = api.metaGrant({ restore = true })
	run.active = false
	local n = tally()
	markBaseline()
	return { ok = restored.ok == true, restore = restored, marks = n }
end

-- ─── C151, the Champion Bundle (K3 section 4) ─────────────────────────────

local function bundleIds(): { string }
	local row = bundle()
	local ids = table.clone(row.Owns or {})
	table.insert(ids, row.OwnedFlag)
	return ids
end

local function bundleTally(): number
	local n = 0
	for _, name in BUNDLE_MARK_NAMES do
		local m = bundleMarks[name]
		if m and m.pass then
			n += 1
		end
	end
	script.Parent:SetAttribute(BUNDLE_MARK_ATTRIBUTE, n)
	return n
end

local function needsBundleRun(): (Player?, string?)
	local p = player()
	if not p or not StatsService.IsLoaded(p) then
		return nil, "no player with a loaded profile"
	elseif not bundleRun.active then
		return nil, "run bundleBegin first"
	elseif not inHub(p) then
		return nil, "the player must be in the hub"
	end
	return p, nil
end

-- Prompt: the real Store_PromptProduct handler with a stand-in for the Roblox prompt, both switch states.
local function bundlePromptMark(p: Player): Mark
	local row = bundle()
	local fails: { string } = {}
	local prompted: { number } = {}
	local function stand(_who: Player, productId: number)
		table.insert(prompted, productId)
	end
	local function call(key: string, rows: { [string]: any }?): (string, { number })
		RateLimiter.Clear(p)
		local from, promptsFrom = #resultLog, #prompted
		StoreService._TestPrompt(p, key, stand, rows)
		local e = lastError(from, p)
		local code = if e then tostring(e.code) else "none"
		return code, table.move(prompted, promptsFrom + 1, #prompted, 1, {})
	end
	-- The id assertion: exactly one prompt, to the bundle's developer product.
	local function oneToBundle(ids: { number }): boolean
		return #ids == 1 and ids[1] == BUNDLE_PRODUCT_ID
	end
	local rowOn = PRODUCTS.IsOnSale(row)
	local bundleWas, kitWas = p:GetAttribute(DEV_BUNDLE_SALE), p:GetAttribute(DEV_SALE)
	p:SetAttribute(DEV_BUNDLE_SALE, nil)
	local offCode, offIds = call(row.Key)
	if offCode ~= (if rowOn then "none" else "disabled") or #offIds ~= (if rowOn then 1 else 0) then
		table.insert(fails, string.format("switch off: %s, %d prompts", offCode, #offIds))
	end
	p:SetAttribute(DEV_BUNDLE_SALE, true)
	local onCode, onIds = call(row.Key)
	if onCode ~= "none" or not oneToBundle(onIds) then
		table.insert(fails, string.format("switch on: %s, prompts [%s]", onCode, listText(onIds)))
	end
	-- A stand-in bundle row with no ProductId, the switch on: still "disabled".
	local noId = table.clone(row)
	noId.ProductId = nil
	local rowsNoId = table.clone(PRODUCTS.Packs)
	rowsNoId[row.Key] = noId
	local noIdCode, noIdIds = call(row.Key, rowsNoId)
	if noIdCode ~= "disabled" or #noIdIds > 0 then
		table.insert(fails, string.format("no-id row: %s, %d prompts", noIdCode, #noIdIds))
	end
	-- The 8 Kits with both switches on.
	p:SetAttribute(DEV_SALE, true)
	local kitsRefused = 0
	for _, kitRow in ClassKitService.Rows() do
		local code, ids = call(kitRow.Key)
		if code == "disabled" and #ids == 0 then
			kitsRefused += 1
		else
			table.insert(fails, string.format("%s %s, %d prompts", kitRow.Key, code, #ids))
		end
	end
	-- Control: stand-in rows whose bundle carries ProductId 1; the id assertion must catch the prompt.
	local wrong = table.clone(row)
	wrong.ProductId = CONTROL_PRODUCT_ID
	local rowsWrong = table.clone(PRODUCTS.Packs)
	rowsWrong[row.Key] = wrong
	local _, wrongIds = call(row.Key, rowsWrong)
	local controlFailed = #wrongIds == 1 and not oneToBundle(wrongIds)
	p:SetAttribute(DEV_SALE, kitWas)
	p:SetAttribute(DEV_BUNDLE_SALE, bundleWas)
	return newMark(
		fails,
		controlFailed,
		string.format(
			"switch off: %s, %d prompts | switch on: %s, %d prompt to %s | no-id row %s | Kits disabled %d/%d; control (wrong id) %s",
			offCode,
			#offIds,
			onCode,
			#onIds,
			tostring(onIds[1]),
			noIdCode,
			kitsRefused,
			#ClassKitService.Rows(),
			if controlFailed then "caught" else "MISSED"
		)
	)
end

-- Purchase: after against the armed copy, for exactly one real Studio receipt of the bundle.
local function purchaseFindings(before: any, after: any): ({ string }, { [string]: any })
	local row = bundle()
	local fails: { string } = {}
	local newKeys: { string } = {}
	for key in after.Receipts do
		if before.Receipts[key] == nil then
			table.insert(newKeys, key)
		end
	end
	table.sort(newKeys)
	local harnessId = false
	for _, key in newKeys do
		harnessId = harnessId or string.sub(key, 1, #RECEIPT_PREFIX) == RECEIPT_PREFIX
	end
	if #newKeys ~= 1 or harnessId then
		table.insert(
			fails,
			string.format("%d new receipts (harness id %s)", #newKeys, tostring(harnessId))
		)
	end
	local gems = after[GEMS] - before[GEMS]
	if gems ~= row.Gems then
		table.insert(fails, "Gems +" .. gems)
	end
	local gained: { string } = {}
	for key, value in after.Owned.Cosmetics do
		if value == true and before.Owned.Cosmetics[key] ~= true then
			table.insert(gained, key)
		end
	end
	table.sort(gained)
	local wanted = bundleIds()
	table.sort(wanted)
	if listText(gained) ~= listText(wanted) then
		table.insert(fails, "owned gained [" .. listText(gained) .. "]")
	end
	-- Every other field deep-equal; Lock is the session's, not the player's data.
	local other: { string } = {}
	for key, value in after do
		if
			key ~= GEMS
			and key ~= "Receipts"
			and key ~= "Owned"
			and key ~= "Lock"
			and not deepEqual(value, before[key])
		then
			table.insert(other, key)
		end
	end
	for key in before do
		if after[key] == nil and key ~= "Lock" then
			table.insert(other, key)
		end
	end
	for key, value in after.Owned do
		if key ~= "Cosmetics" and not deepEqual(value, before.Owned[key]) then
			table.insert(other, "Owned." .. key)
		end
	end
	for key, value in before.Owned.Cosmetics do
		if value == true and after.Owned.Cosmetics[key] ~= true then
			table.insert(other, "lost " .. key)
		end
	end
	if #other > 0 then
		table.insert(fails, "other changes [" .. listText(other) .. "]")
	end
	return fails,
		{
			receipts = #newKeys,
			key = newKeys[1],
			harnessId = harnessId,
			gems = gems,
			owns = gained,
			otherChanges = #other,
		}
end

-- The stored v3 records C151 Eligible judges.
local function eligibleRecords(): { { name: string, record: any } }
	local level9 = freshRecord()
	level9.Xp = firstXpOf(OFFERS.ChampionMinLevel) - 1
	local level10 = freshRecord()
	level10.Xp = firstXpOf(OFFERS.ChampionMinLevel)
	local starter = freshRecord()
	starter.Owned.Cosmetics[PRODUCTS.Packs.Starter.OwnedFlag] = true
	local ledger = freshRecord()
	ledger.Receipts["K-LEDGER"] = os.time()
	local owner = freshRecord()
	owner.Xp = firstXpOf(OFFERS.ChampionMinLevel)
	grantRow(owner, bundle())
	return {
		{ name = "fresh", record = freshRecord() },
		{ name = "level9last", record = level9 },
		{ name = "level10first", record = level10 },
		{ name = "starterOnly", record = starter },
		{ name = "ledgerOnly", record = ledger },
		{ name = "ownerLevel10", record = owner },
	}
end

-- Eligible's records half: ChampionEligible and the bundle's OfferAvailable with DevBundleSale equal the oracle.
-- Control: an eligibility without the Level threshold disagrees on the fresh record.
local function eligiblePure(): Mark
	local fails: { string } = {}
	local row = bundle()
	local flags: ClassKits.Flags = { DevBundleSale = true }
	local sw: Switches = { devSale = false, devBundleSale = true }
	local results: { string } = {}
	local records = eligibleRecords()
	for _, case in records do
		local v = viewOf(case.record)
		local eligible = oracleEligible(case.record)
		local offer = oracleOffer(row.Key, case.record, sw)
		if ClassKits.ChampionEligible(v) ~= eligible then
			table.insert(fails, case.name .. " ChampionEligible")
		end
		if ClassKits.OfferAvailable(row.Key, v, flags) ~= offer then
			table.insert(fails, case.name .. " OfferAvailable")
		end
		table.insert(
			results,
			string.format(
				"%s %s/%s",
				case.name,
				if eligible then "eligible" else "not",
				if offer then "offer" else "none"
			)
		)
	end
	local function noThreshold(v: any): boolean
		local starter = PRODUCTS.Packs.Starter
		return (type(v.Level) == "number" and v.Level >= 1)
			or v.Owned.Cosmetics[starter.OwnedFlag] == true
			or (type(v.Offers) == "table" and v.Offers.Purchased == true)
	end
	local fresh = records[1].record
	local controlFailed = noThreshold(viewOf(fresh)) ~= oracleEligible(fresh)
	return newMark(fails, controlFailed, table.concat(results, ", "))
end

-- Eligible's live half: the live view's Level, Offers.Purchased and ChampionEligible against the profile.
local function eligibleLive(p: Player): Mark
	local fails: { string } = {}
	local live = profileOf(p)
	local v = StatsService.View(p)
	if not v then
		return newMark({ "no view" }, true, "live")
	end
	local level = Progression.LevelFor(live.Xp)
	local purchased = next(live.Receipts) ~= nil
	if v.Level ~= level then
		table.insert(fails, string.format("view Level %s, FromXp %d", tostring(v.Level), level))
	end
	if type(v.Offers) ~= "table" or v.Offers.Purchased ~= purchased then
		table.insert(fails, "view Offers.Purchased")
	end
	if ClassKits.ChampionEligible(v) ~= oracleEligible(live) then
		table.insert(fails, "ChampionEligible on the live view")
	end
	-- This part's control is the records part's (eligiblePure), joined into the same mark.
	return newMark(
		fails,
		true,
		string.format(
			"view Level %s, Purchased %s, eligible %s",
			tostring(v.Level),
			tostring(purchased),
			tostring(oracleEligible(live))
		)
	)
end

local function judgedMark(id: string): Mark
	local j = judged[id]
	if not j then
		return newMark(
			{ string.format("no judgment: send %s, then kitJudge { id = %q }", id, id) },
			false,
			id
		)
	end
	return {
		pass = j.pass == true,
		controlFailed = j.controlFailed == true,
		evidence = id .. ": " .. j.evidence,
	}
end

handlers.bundleBegin = function()
	local p = player()
	if not p or not StatsService.IsLoaded(p) then
		return { ok = false, error = "no player with a loaded profile" }
	elseif run.active then
		return { ok = false, error = "a C150 run is active: run kitEnd first" }
	elseif bundleRun.active then
		return { ok = false, error = "a C151 run is active: run bundleEnd first" }
	elseif not inHub(p) then
		return { ok = false, error = "begin in the hub" }
	end
	local snap = api.metaGrant({ snapshot = true })
	if snap.ok ~= true then
		return { ok = false, error = "snapshot: " .. tostring(snap.error) }
	end
	StatsService._Test.SaveNow(p)
	local clean = forget(p, bundleIds(), {})
	local by, pinned = pinEligible(p)
	p:SetAttribute(DEV_SALE, nil)
	p:SetAttribute(DEV_BUNDLE_SALE, true)
	table.clear(bundleMarks)
	bundleRun.active = true
	bundleRun.armed = nil
	bundleRun.onceServer = nil
	bundleTally()
	markBaseline()
	local ok = clean and by ~= nil
	return {
		ok = ok,
		devBundleSale = p:GetAttribute(DEV_BUNDLE_SALE) == true,
		eligibleBy = by,
		pinned = pinned,
		owned = ownsId(profileOf(p), bundle().OwnedFlag),
		error = if clean
			then (if ok then nil else "eligibility not pinned: run bundleEnd to restore")
			else "Studio store not cleaned: run bundleEnd to restore",
	}
end

handlers.bundlePrompt = function()
	local p, why = needsBundleRun()
	if not p then
		return { ok = false, error = why }
	end
	bundleMarks.Prompt = bundlePromptMark(p)
	bundleTally()
	markBaseline()
	return { ok = true, pass = bundleMarks.Prompt.pass, evidence = bundleMarks.Prompt.evidence }
end

-- A deep copy of the profile and the log positions, just before Aiden's purchase.
handlers.bundleArm = function()
	local p, why = needsBundleRun()
	if not p then
		return { ok = false, error = why }
	end
	local live = profileOf(p)
	if ownsId(live, bundle().OwnedFlag) then
		return { ok = false, error = "the bundle is owned: run bundleEnd" }
	end
	bundleRun.armed = { profile = deepCopy(live), results = #resultLog, at = os.time() }
	return { ok = true, armed = true }
end

-- Waits for the real receipt, then Purchase and Once's server half.
handlers.bundleRead = function()
	local p, why = needsBundleRun()
	if not p then
		return { ok = false, error = why }
	end
	local armed = bundleRun.armed
	if not armed then
		return { ok = false, error = "run bundleArm first" }
	end
	local row = bundle()
	local before = armed.profile
	waitFor(BUNDLE_READ_SECONDS, function(): boolean
		for key in profileOf(p).Receipts do
			if before.Receipts[key] == nil then
				return true
			end
		end
		return false
	end)
	local after = deepCopy(profileOf(p))
	local fails, facts = purchaseFindings(before, after)
	local bought = resultsSince(armed.results, p, "Bought")
	local errors = resultsSince(armed.results, p, "Error")
	if #bought ~= 1 or bought[1].key ~= row.Key or bought[1].pack ~= BUNDLE_PRODUCT_ID then
		table.insert(fails, string.format("%d Bought", #bought))
	end
	if #errors > 0 then
		table.insert(fails, #errors .. " Error results")
	end
	local passOn = p:GetAttribute(PASS_PREFIX .. row.Key) == true
	if not passOn then
		table.insert(fails, PASS_PREFIX .. row.Key .. " not true")
	end
	local rowEnabledAtGrant = row.Enabled == true
	-- Control: the same check over a stand-in with a second +250 and a second receipt must reject it.
	local stand = deepCopy(after)
	stand[GEMS] += row.Gems
	stand.Receipts[CONTROL_RECEIPT] = os.time()
	local controlFails = purchaseFindings(before, stand)
	bundleMarks.Purchase = newMark(
		fails,
		#controlFails > 0,
		string.format(
			"receipts %d (harness id %s), Gems +%d, owns [%s], Pass %s, Bought %d, errors %d, other changes %d, row Enabled=%s at grant",
			facts.receipts,
			tostring(facts.harnessId),
			facts.gems,
			listText(facts.owns),
			tostring(passOn),
			#bought,
			#errors,
			facts.otherChanges,
			tostring(rowEnabledAtGrant)
		)
	)
	-- Once, the server half: "owned" with no prompt, then the real PurchaseId replayed changes nothing.
	local onceFails: { string } = {}
	local prompts = 0
	RateLimiter.Clear(p)
	local from = #resultLog
	StoreService._TestPrompt(p, row.Key, function(_who: Player, _productId: number)
		prompts += 1
	end)
	local e = lastError(from, p)
	local refusal = if e then tostring(e.code) else "none"
	if refusal ~= "owned" or prompts > 0 then
		table.insert(onceFails, string.format("refusal %s, %d prompts", refusal, prompts))
	end
	local granted = Enum.ProductPurchaseDecision.PurchaseGranted
	local replay, replayChanged, replayBought = "none", false, 0
	if facts.key then
		local snapshot = deepCopy(profileOf(p))
		local replayFrom = #resultLog
		local decision = ReceiptService.Process({
			PlayerId = p.UserId,
			ProductId = row.ProductId,
			PurchaseId = facts.key,
		})
		replay = decision.Name
		replayChanged = not deepEqual(snapshot, profileOf(p))
		replayBought = #resultsSince(replayFrom, p, "Bought")
		if decision ~= granted or replayChanged or replayBought > 0 then
			table.insert(onceFails, "the replay changed something")
		end
	else
		table.insert(onceFails, "no real receipt to replay")
	end
	-- Control: a fresh PurchaseId through Process is a new purchase, so the profile changes (+250).
	local beforeControl = deepCopy(profileOf(p))
	ReceiptService.Process({
		PlayerId = p.UserId,
		ProductId = row.ProductId,
		PurchaseId = RECEIPT_PREFIX .. os.time() .. "-" .. math.random(RANDOM_MIN, RANDOM_MAX),
	})
	local changed = not deepEqual(beforeControl, profileOf(p))
	bundleRun.onceServer = newMark(
		onceFails,
		changed,
		string.format(
			"refusal %s, %d prompts; replay %s, changed %s, Bought %d",
			refusal,
			prompts,
			replay,
			tostring(replayChanged),
			replayBought
		)
	)
	bundleTally()
	markBaseline()
	return {
		ok = true,
		purchase = {
			receipts = facts.receipts,
			harnessId = facts.harnessId,
			gems = facts.gems,
			owns = facts.owns,
			pass = bundleMarks.Purchase.pass,
			bought = #bought,
			errors = #errors,
			otherChanges = facts.otherChanges,
			rowEnabledAtGrant = rowEnabledAtGrant,
			evidence = bundleMarks.Purchase.evidence,
		},
		once = {
			refusal = refusal,
			prompts = prompts,
			replay = replay,
			replayChanged = replayChanged,
			replayBought = replayBought,
			control = if changed then "changed" else "UNCHANGED",
		},
	}
end

handlers.bundleEnd = function()
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	p:SetAttribute(DEV_BUNDLE_SALE, nil)
	local restored = api.metaGrant({ restore = true })
	bundleRun.active = false
	bundleRun.armed = nil
	local n = bundleTally()
	markBaseline()
	return { ok = restored.ok == true, restore = restored, marks = n }
end

local function c151(): { pass: boolean, evidence: string }
	local p = player()
	local pure = eligiblePure()
	bundleMarks.Eligible = if p and StatsService.IsLoaded(p)
		then joinMarks(pure, eligibleLive(p))
		else newMark(
			{ "the live part needs a loaded player" },
			pure.controlFailed,
			"records: " .. pure.evidence
		)
	bundleMarks.Price = judgedMark(BUNDLE_PRICE_EVIDENCE)
	local onceServer = bundleRun.onceServer
	bundleMarks.Once = if onceServer
		then joinAs(onceServer, judgedMark(BUNDLE_OWNED_EVIDENCE), "server", "client")
		else newMark({ "run bundleRead first" }, false, "server half")
	local n = bundleTally()
	local controls = 0
	local parts: { string } = {}
	for _, name in BUNDLE_MARK_NAMES do
		local m = bundleMarks[name]
		if m and m.controlFailed then
			controls += 1
		end
		local state = if m then (if m.pass then "pass" else "FAIL " .. m.evidence) else "not run"
		table.insert(parts, name .. "=" .. state)
	end
	return {
		pass = n == #BUNDLE_MARK_NAMES,
		evidence = string.format(
			"BundleMarks %d of %d; controls=%d/%d failed as expected; ",
			n,
			#BUNDLE_MARK_NAMES,
			controls,
			#BUNDLE_MARK_NAMES
		) .. table.concat(parts, " | "),
	}
end

local function c150(): { pass: boolean, evidence: string }
	marks.Rows = rowsMark()
	marks.Ledger = ledgerMark()
	marks.Class = classMark()
	marks.Shelf = joinClient(shelfPure(), shelfClient())
	marks.RoomSource = joinClient(roomSourcePure(), roomSourceClient())
	local p = needsRun()
	local pure = reconcilePure()
	if p then
		marks.Reconcile = joinMarks(pure, reconcileLive(p))
	else
		local fails = { "the live part needs kitBegin and kitGemPath" }
		marks.Reconcile = newMark(fails, pure.controlFailed, "records: " .. pure.evidence)
	end
	local n = tally()
	local controls = 0
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = marks[name]
		if m and m.controlFailed then
			controls += 1
		end
		local state = if m then (if m.pass then "pass" else "FAIL " .. m.evidence) else "not run"
		table.insert(parts, name .. "=" .. state)
	end
	return {
		pass = n == #MARK_NAMES,
		evidence = string.format(
			"KitMarks %d of %d; controls=%d/%d failed as expected; ",
			n,
			#MARK_NAMES,
			controls,
			#MARK_NAMES
		) .. table.concat(parts, " | "),
	}
end

-- The parts of every mark that need no running server: stored records, pure functions and Config (C150's, and C151
-- Eligible's records half). Edit mode can run it from a fresh copy of the modules.
function KitHarness.PureMarks(): { [string]: Mark }
	return {
		Rows = rowsMark(),
		Ledger = ledgerMark(),
		Class = classMark(),
		GemPath = gemPathPure(),
		Reconcile = reconcilePure(),
		Shelf = shelfPure(),
		RoomSource = roomSourcePure(),
		Eligible = eligiblePure(),
	}
end

local function subscribe()
	MatchEvents.Connect("ProfileOps", function(e)
		table.insert(opsLog, { player = e.player, reason = e.reason })
	end)
	MatchEvents.Connect("MetaResult", function(e)
		table.insert(resultLog, { player = e.player, kind = e.kind, data = e.data })
	end)
end

function KitHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"), "KitHarness: Studio only")
	if initialized then
		return
	end
	initialized = true
	markBaseline = deps.Mark
	clientEvidence = deps.Evidence
	subscribe()
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	api = BotHarness.Extend({
		checkIds = { "C150", "C151" },
		checks = {
			C150 = function()
				local ok, r = pcall(c150)
				markBaseline()
				if not ok then
					return { pass = false, evidence = "check error: " .. tostring(r) }
				end
				return r
			end,
			C151 = function()
				local ok, r = pcall(c151)
				markBaseline()
				if not ok then
					return { pass = false, evidence = "check error: " .. tostring(r) }
				end
				return r
			end,
		},
		handlers = handlers,
	})
end

return KitHarness
