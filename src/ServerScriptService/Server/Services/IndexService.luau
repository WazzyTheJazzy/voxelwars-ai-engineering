--!strict
--[[
	IndexService
	============
	The collection book (remotes Index_Claim, Index_MarkSeen). Pages come from
	Config.Meta.Index.Pages: Classes, one per cosmetic slot, and All. A page's
	entries are server-derived; Found = the entries the player owns. Tier 1
	needs half (rounded up), tier 2 all; a page claims its tiers in order
	(All has tier 2 only). Rewards are Gems or an owned title, never Gold.
	Slice 12: a page's entries are Shared.LootRules.IndexEntries (with Theme.KitArt on: the Kill Effect, Aura and
	Win Effect pages, and a Season<n> page per seasonal chest, which lists only that season's rows). A page that is
	not LootRules.IndexListed (no entries, or a Season page before its season starts) answers "tier" to a claim and
	is not marked seen, so an empty page never pays. A Season page stays claimable after its season ends.
	Studio only: _TestClaim(player, pageId, tier, fixture?) runs the real claim on a fixture's Pages, List, Crates and
	Now and returns its answer (nothing reaches the client); _SetBreak("AllowEmpty", on?) skips the listed test
	(C135's control).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local LootRules = require(Shared:WaitForChild("LootRules"))
local Net = require(Shared:WaitForChild("Net"))
local Progression = require(Shared:WaitForChild("Progression"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local RateLimiter = require(Services.Parent:WaitForChild("RateLimiter"))

type ResultFn = (Player, string, { [string]: any }?) -> ()

local META = Config.Meta
local INDEX = META.Index
local MAX_TIER = 2
local BREAKS: { [string]: boolean } = { AllowEmpty = true }

local IndexService = {}

local entriesCache: { [string]: { string } } = {}
local breaks: { [string]: boolean } = {} -- _SetBreak (Studio): a check's control

-- Every id on a page (classes and cosmetics that are in the Index).
function IndexService.Entries(pageId: string): { string }
	local cached = entriesCache[pageId]
	if cached then
		return cached
	end
	local list = LootRules.IndexEntries(pageId)
	entriesCache[pageId] = list
	return list
end

local function owns(profile: any, id: string): boolean
	return profile.Owned.Classes[id] == true or profile.Owned.Cosmetics[id] == true
end

local function foundIn(profile: any, entries: { string }): { string }
	local found = {}
	for _, id in entries do
		if owns(profile, id) then
			table.insert(found, id)
		end
	end
	return found
end

function IndexService.Found(profile: any, pageId: string): { string }
	return foundIn(profile, IndexService.Entries(pageId))
end

local function nextTierOf(profile: any, page: any, pageId: string): number?
	local claimed = profile.IndexClaimed[pageId] or 0
	for tier = claimed + 1, MAX_TIER do
		if page.Rewards[tier] then
			return tier
		end
	end
	return nil
end

-- The next claimable tier number of a page (or nil when all are claimed).
function IndexService.NextTier(profile: any, pageId: string): number?
	return nextTierOf(profile, INDEX.Pages[pageId], pageId)
end

-- Owned and unseen, over every listed page once (with no Season page that is All's entries).
function IndexService.UnseenCount(profile: any): number
	local now = os.time()
	local counted: { [string]: boolean } = {}
	local n = 0
	for _, pageId in INDEX.Order do
		if LootRules.IndexListed(pageId, now) then
			for _, id in IndexService.Entries(pageId) do
				if not counted[id] then
					counted[id] = true
					if owns(profile, id) and not profile.IndexSeen[id] then
						n += 1
					end
				end
			end
		end
	end
	return n
end

-- The claim after the guard and the argument checks. fx nil: Config's pages and rows, and the cached entries.
local function claimWith(
	player: Player,
	id: string,
	tier: number,
	fx: LootRules.Fixture?,
	now: number,
	result: ResultFn
)
	local pages = if fx and fx.Pages then fx.Pages else INDEX.Pages
	local page = pages[id]
	local profile = StatsService.Read(player)
	if not page or not profile then
		return
	end
	if not breaks.AllowEmpty and not LootRules.IndexListed(id, now, fx) then
		result(player, "Error", { code = "tier", pageId = id })
		return
	end
	local entries = if fx then LootRules.IndexEntries(id, fx) else IndexService.Entries(id)
	local found = #foundIn(profile, entries)
	if
		tier ~= nextTierOf(profile, page, id)
		or found < Progression.IndexThreshold(#entries, tier)
	then
		result(player, "Error", { code = "tier", pageId = id })
		return
	end
	local reward = page.Rewards[tier]
	local ops: { StatsService.Op } = { { Op = "Max", Path = "IndexClaimed." .. id, Value = tier } }
	if reward.Gems and reward.Gems > 0 then
		table.insert(ops, { Op = "Add", Path = "Gems", Amount = reward.Gems })
	end
	if reward.Own then
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = reward.Own })
	end
	if StatsService.Apply(player, ops, "Index_Claim") then
		result(
			player,
			"Claimed",
			{ pageId = id, tier = tier, gems = reward.Gems, own = reward.Own }
		)
	end
end

local function claim(player: Player, pageId: unknown, tier: unknown)
	if not RateLimiter.Guard(player, "Index_Claim", true, true) then
		return
	end
	if not RateLimiter.IsId(pageId) or type(tier) ~= "number" then
		return
	end
	if tier ~= tier or tier ~= math.floor(tier) or tier < 1 or tier > MAX_TIER then
		return
	end
	claimWith(player, pageId :: string, tier, nil, os.time(), StatsService.Result)
end

local function markSeen(player: Player, pageId: unknown)
	if not RateLimiter.Guard(player, "Index_MarkSeen", true, true) then
		return
	end
	if not RateLimiter.IsId(pageId) then
		return
	end
	local id = pageId :: string
	local profile = StatsService.Read(player)
	if not INDEX.Pages[id] or not profile or not LootRules.IndexListed(id, os.time()) then
		return
	end
	local ops: { StatsService.Op } = {}
	for _, entry in IndexService.Found(profile, id) do
		if not profile.IndexSeen[entry] then
			table.insert(ops, { Op = "Own", Set = "IndexSeen", Id = entry })
		end
	end
	if #ops > 0 then
		StatsService.Apply(player, ops, "Index_MarkSeen")
	end
end

-- Studio only (LootHarness C135): the real claim past the remote guard. fixture: Pages, List, Crates and Order (the
-- LootRules fixture) and Now (server time). Returns the answer it would send (kind and data; nil when it sent none).
function IndexService._TestClaim(
	player: Player,
	pageId: string,
	tier: number,
	fixture: { [string]: any }?
): (string?, { [string]: any }?)
	assert(Config.IsStudio, "IndexService test hook runs in Studio only")
	local f = fixture or {}
	local fx: LootRules.Fixture? = if f.Pages
			or f.List
			or f.Crates
			or f.Order
		then { Pages = f.Pages, List = f.List, Crates = f.Crates, Order = f.Order }
		else nil
	local kind: string? = nil
	local data: { [string]: any }? = nil
	claimWith(
		player,
		pageId,
		tier,
		fx,
		if type(f.Now) == "number" then f.Now else os.time(),
		function(_who: Player, k: string, d: { [string]: any }?)
			kind, data = k, d
		end
	)
	return kind, data
end

function IndexService._SetBreak(name: string, on: boolean?)
	assert(Config.IsStudio, "IndexService test hook runs in Studio only")
	assert(BREAKS[name], "IndexService._SetBreak takes AllowEmpty")
	breaks[name] = if on then true else nil
end

function IndexService.Init()
	Net.Get("Index_Claim").OnServerEvent:Connect(claim)
	Net.Get("Index_MarkSeen").OnServerEvent:Connect(markSeen)
end

return IndexService
