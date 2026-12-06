--!strict
--[[
	CosFx
	=====
	Slice 11's effect rules as pure functions (roblox-architect-slice11-vfx.md, Script Modifications CosFx), one answer
	for the server's Services.CosFxService, the client's Controllers.CosmeticFx, Shared.Wear's textured trail and the
	dressing room. It requires Config, Theme and KitAssets only, keeps no instance, makes no connection and never yields
	or throws, so requiring it is safe with the switch off (Shared.Wear requires it on every server and client): then
	Template is nil and nothing that plays an effect is reached.
	  Enabled()                    KitAssets.Enabled(): Theme.KitArt, or its Studio override
	  TemplateKey(id)              a wear row's Meta.Cosmetics.ItemFx key, else a DropTrail, KillFx, Aura or WinFx row's
	                               Fx (Fx_<Id> when the row names none); nil for any other id
	  Template(id)                 while Enabled, the Assets.Fx.Cos Folder for TemplateKey(id) whose KitKey is that key
	                               and KitFamily "Fx", else nil (KitArt.Init copies no stand-in to a live server)
	  ItemFx(wearId)               Meta.Cosmetics.ItemFx[wearId] { Fx, Tier, Name }, or nil (nil with the switch off)
	  Pick(headId?, capeId?)       the wear id whose effect a player shows: Mythic over Legendary, then the hat over the
	                               cape (Theme.Fx.Cos.Item); nil when neither has one
	  Order(slot)                  the slot's row ids in Meta.Cosmetics.List order: the same list on server and client,
	  IndexOf(slot, id)            so the remotes carry an index into it, never a name
	  IdAt(slot, index)
	  Budget(template)             its Fx* attributes { Live, Quiet, Low, LowQuiet, Seconds } (0 when one is missing)
	  IsLead(emitter)              its Role is in Theme.Fx.Cos.Ladder.LeadRoles, or its Attachment's name starts with a
	                               LeadAttachments prefix: what the Min tier keeps (R2-S11-F2 D1)
	  TemplateLive(template, tier, lowEnd)  the emitters' own sum, as tools/kit/make_fx_tex.py live() counts it: each
	                               loop's rate (Full: RateFull or Rate; Quiet: RateQuiet or Rate; low-end: LowRate, else
	                               that rate x Item.LowEndRate) times its longest Lifetime, plus each burst's EmitCount
	                               (LowCount on low-end) times its EmitAt emits; Min: the lead alone at its low-end Quiet
	                               rate on both paths (LowRate, else RateQuiet x Item.LowEndRate); Off is 0; rounded to 0.01
	  TemplateFlashes(template, tier, lowEnd)  the flash events a second its loops make at a tier: the sum over its Flash
	                               emitters of ceil(Flash x that tier's rate) (a one-shot's are its FxFlashes)
	  Quota(scene, kind)           Theme.Fx.Cos.Quotas[scene][kind], or the Studio override; 0 for an unknown pair
	  Worst(slot, field)           the largest Budget field (Live, Quiet, Low, LowQuiet, Seconds) over the slot's templates
	                               ("ItemFx": the item effects)
	  Allocate(list, scene, cap, reserve)  (tiers, ledger): the town's ledger (R2-S11-F2 D2) over every aura, stream
	                               and item candidate. In range: yours, or within Theme.Fx.Cos.Range; the rest Off. Order:
	                               yours, then Distance, Ladder.KindOrder and Index. Each starts at Min (Ladder.Floor, a
	                               Min cost above 0) or Off; then, while your own Full would not fit, the farthest other
	                               character goes Off (hardStop); then Ladder[scene]'s steps upgrade in order, each ending
	                               at its first grant that would pass the cap, or after Count. Pure: { [Key]: Tier } and
	                               { cap, reserve, floor, spent, hardStop, granted } (granted: each step's count)
	  SceneSum(scene, lowEnd, crowd?)  (sum, cap). Hub, MatchFight and MatchWin: Allocate's spent over a synthetic crowd
	                               of `crowd` players in range (default the largest Ladder.DesignCrowd), each wearing the
	                               worst aura (the hub only), stream (not on low-end, not at a win) and item (not at a win
	                               when Item.PauseAtWin), the reserve the match's KillFx quota (and at the win its WinFx)
	                               times the worst; Room: its quotas times the worst template of each kind (the Budgets)
	  MaxCrowd(scene, lowEnd)      the largest such crowd whose floor and your own Full fit: past it the farthest go Off
	  Volume(emitter, slot)        R2-S11-MOTEPOINT: the emission volume an Aura or WinFx emitter takes from its Shape and
	                               ShapeSize attributes (Theme.Fx.Cos.Volume): { Shape, Partial, Size, Lift, Flat, Style,
	                               InOut }, or nil when it stays a point (another slot, no Shape or one Volume.Solids
	                               lacks, no Vector3 ShapeSize, under MinExtent across, or a row naming no Enum item).
	                               Directed (spread under UndirectedSpread): DirectedShape, else the board's solid; flat
	                               (directed, or a Disc solid): Volume.Thin high; ShapePartial RingInner on a Ring's Disc,
	                               0 on any other Disc, else 1; Lift half a Cylinder's height (its Attachment marks the
	                               base). Pure
	  TrailLook(id)                a DropTrail template's ribbon { Width, Lifetime, Length, Texture, LightEmission,
	                               Stream }, or nil
	  CardImage(row)               a card's art from the row's template (decision 13): frame 0 of its Card emitter, tinted
	                               with that emitter's first colour, or a trail's left square; (image, offset, size,
	                               colour) or nil
	  Validate(root?)              C134 Rows: the problems in the 34 templates against their rows and the rules (slots,
	                               budgets, bursts, glow, Card and Animated, flashes, trail widths and lengths, one lead
	                               on each aura and item effect and none elsewhere, Min below the next tier, the volumes
	                               (V1 every Shape a Volume.Solids key with a round ShapeSize, V2 no lead in a volume, V3
	                               every volume's bottom on or above its Feet plane), every SceneSum at each DesignCrowd
	                               within its cap, MaxCrowd at least the largest, and the Volume rows' Enum names). root:
	                               a Folder of fixture templates to judge instead (the control), each found by its name
	  Expected()                   the 34 { Key, Id, Slot, Rarity } Validate judges: the rows' templates, then the items'
	Studio only: _SetQuota(scene, kind, n?) (nil resets; this VM only), _SetLedger(on?) (false: Allocate's steps ignore
	the cap, the C134 Caps control; nil resets; this VM only).
	A template's emitter and attachment attributes are the Template contract's (world/43f): EmitCount, EmitAt ("0;0.15"),
	LowCount on one-shots; Rate and LowRate on loops; RateFull, RateQuiet and Role on items; Card, Animated, Flash;
	Shape (Sphere, Disc, Ring or Cylinder) and ShapeSize (the board's volume, studs, a Vector3) on any emitter.
]]

local Shared = script.Parent
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))

local META = Config.Meta
local COS = META.Cosmetics
local FX = Theme.Fx
local COS_FX = FX.Cos
local KIT_ATTR = Theme.KitArt.Attributes
local QUOTAS = COS_FX.Quotas
local CAPS = COS_FX.Caps
local ITEM = COS_FX.Item
local TRAIL = COS_FX.Trail
local LADDER = COS_FX.Ladder
local GLOW_STEP = COS_FX.GlowStep
local TEMPLATE_PREFIX = COS_FX.TemplatePrefix
local FAMILY = "Fx" -- the Fx family row's Name (Theme.KitArt.Families)
local FX_SLOTS: { [string]: boolean } =
	{ DropTrail = true, KillFx = true, Aura = true, WinFx = true }
local ROW_SLOTS = { "DropTrail", "KillFx", "Aura", "WinFx" } -- the rows' slots in the order Validate reports them
local ITEM_SLOT = "ItemFx" -- an item effect template's KitSlot
local CARD_SLOTS: { [string]: boolean } = { KillFx = true, Aura = true, WinFx = true }
local LEAD_SLOTS: { [string]: boolean } = { Aura = true, ItemFx = true } -- the templates with one lead (D1)
local MYTHIC = "Mythic"
local FULL = "Full"
local QUIET = "Quiet"
local MIN = "Min"
local OFF = "Off"
local TIER_RANK: { [string]: number } = { Off = 0, Min = 1, Quiet = 2, Full = 3 }
local KIND_ITEM = "Item"
local KIND_AURA = "Aura"
local KIND_STREAM = "Stream"
local KIND_ALL = "All" -- a ladder step's Kind for every kind
local WHO_OWN = "Own" -- a ladder step's Who for your own entries (anything else: the others')
local LEDGER_SCENES: { [string]: string } =
	{ Hub = "Hub", MatchFight = "Match", MatchWin = "Match" }
local SYNTH_SPACING = 2 -- studs between SceneSum's synthetic wearers (closer when a crowd would pass Range)
local EPSILON = 1e-9 -- float slack in TemplateFlashes' ceil and MaxCrowd's floor
local EMIT_SEPARATOR = ";"
local TRAIL_A, TRAIL_B, STREAM = "TrailA", "TrailB", "Stream" -- a DropTrail template's attachments
local WIDTH_TOLERANCE = 0.001 -- studs: world/48 E6's trail tolerance
local GLOW_TOLERANCE = 0.001 -- LightEmission: how far over its GlowStep an emitter, trail or beam may read
local GRIDS: { [string]: number } = {
	[Enum.ParticleFlipbookLayout.Grid2x2.Name] = 2,
	[Enum.ParticleFlipbookLayout.Grid4x4.Name] = 4,
	[Enum.ParticleFlipbookLayout.Grid8x8.Name] = 8,
}
-- R2-S11-MOTEPOINT (D2): the emission volumes.
local VOLUME = COS_FX.Volume
local BOARD_RING, BOARD_CYLINDER = "Ring", "Cylinder" -- make_fx_filing.py's Shape names with a rule of their own
local CLOSED_DISC = 0 -- a Disc's ShapePartial with no hole
local WHOLE_SHAPE = 1 -- a Cylinder's or Sphere's ShapePartial: the whole solid (the engine's default)
local SHAPE_TOLERANCE = 0.001 -- studs: a board volume is round (its ShapeSize X and Z alike)
-- The Volume rows' Enum names resolve through these (a name that is no item reads nil: never a throw).
local EMITTER_SHAPES: { [string]: Enum.ParticleEmitterShape } = {}
for _, item in Enum.ParticleEmitterShape:GetEnumItems() do
	EMITTER_SHAPES[item.Name] = item
end
local SHAPE_STYLES: { [string]: Enum.ParticleEmitterShapeStyle } = {}
for _, item in Enum.ParticleEmitterShapeStyle:GetEnumItems() do
	SHAPE_STYLES[item.Name] = item
end
local SHAPE_IN_OUTS: { [string]: Enum.ParticleEmitterShapeInOut } = {}
for _, item in Enum.ParticleEmitterShapeInOut:GetEnumItems() do
	SHAPE_IN_OUTS[item.Name] = item
end

export type Tier = string -- "Full" | "Quiet" | "Min" | "Off"
export type Budget = { Live: number, Quiet: number, Low: number, LowQuiet: number, Seconds: number }
export type ItemFxRow = { Fx: string, Tier: string, Name: string }
export type Cost = { Full: number, Quiet: number?, Min: number } -- this device's live particles per tier
export type Candidate = {
	Key: any,
	Host: any, -- the character
	Kind: string, -- "Item" | "Aura" | "Stream"
	Distance: number,
	Own: boolean,
	Index: number, -- a stable tie-break
	Cost: Cost,
}
export type Ledger = {
	cap: number,
	reserve: number,
	floor: number,
	spent: number,
	hardStop: number,
	granted: { number },
}
export type TrailLook = {
	Width: number,
	Lifetime: number,
	Length: number,
	Texture: string,
	LightEmission: number,
	Stream: boolean,
}
-- An emitter's emission volume (Volume): the part's shape and size, the ShapePartial, the Lift above its Attachment, and
-- the ShapeStyle and ShapeInOut the copy takes.
export type VolumePlan = {
	Shape: Enum.ParticleEmitterShape,
	Partial: number,
	Size: Vector3,
	Lift: number,
	Flat: boolean,
	Style: Enum.ParticleEmitterShapeStyle,
	InOut: Enum.ParticleEmitterShapeInOut,
}
type Step = { Who: string, Kind: string, Tier: string, Count: number }

local CosFx = {}

CosFx.Tiers = { Full = FULL, Quiet = QUIET, Min = MIN, Off = OFF }

local quotaOverride: { [string]: { [string]: number } } = {}
local ledgerOverride: boolean? = nil
local orders: { [string]: { string } } = {}

local function itemTable(): { [string]: ItemFxRow }
	local rows = (COS :: any).ItemFx
	return if type(rows) == "table" then rows else {}
end

local function round2(value: number): number
	return math.floor(value * 100 + 0.5) / 100
end

local function numberAttr(inst: Instance, name: string): number?
	local value = inst:GetAttribute(name)
	return if type(value) == "number" and value == value then value else nil
end

function CosFx.Enabled(): boolean
	return KitAssets.Enabled()
end

function CosFx.ItemFx(wearId: string?): ItemFxRow?
	if type(wearId) ~= "string" then
		return nil
	end
	return itemTable()[wearId]
end

function CosFx.TemplateKey(id: string?): string?
	if type(id) ~= "string" or id == "" then
		return nil
	end
	local item = CosFx.ItemFx(id)
	if item then
		return item.Fx
	end
	local row = COS.Rows[id]
	if not row or not FX_SLOTS[row.Slot] then
		return nil
	end
	return row.Fx or (TEMPLATE_PREFIX .. id)
end

function CosFx.Template(id: string?): Folder?
	if not CosFx.Enabled() then
		return nil
	end
	local key = CosFx.TemplateKey(id)
	if not key then
		return nil
	end
	local template = KitAssets.Model(key)
	if
		not template
		or not template:IsA("Folder")
		or template:GetAttribute(KIT_ATTR.Key) ~= key
		or template:GetAttribute(KIT_ATTR.Family) ~= FAMILY
	then
		return nil
	end
	return template
end

local function rank(list: { string }, value: string): number
	return table.find(list, value) or (#list + 1)
end

function CosFx.Pick(headId: string?, capeId: string?): string?
	local best: string? = nil
	local bestTier, bestSlot = math.huge, math.huge
	local function consider(id: string?, slotName: string)
		local item = CosFx.ItemFx(id)
		if not item or not id then
			return
		end
		local tier = rank(ITEM.TierOrder, item.Tier)
		local slot = rank(ITEM.SlotOrder, slotName)
		if tier < bestTier or (tier == bestTier and slot < bestSlot) then
			best, bestTier, bestSlot = id, tier, slot
		end
	end
	consider(headId, "Head")
	consider(capeId, "Cape")
	return best
end

function CosFx.Order(slot: string): { string }
	if type(slot) ~= "string" then
		return {}
	end
	local cached = orders[slot]
	if not cached then
		cached = {}
		for _, row in COS.List do
			if row.Slot == slot then
				table.insert(cached, row.Id)
			end
		end
		orders[slot] = cached
	end
	return cached
end

function CosFx.IndexOf(slot: string, id: string?): number?
	if type(id) ~= "string" then
		return nil
	end
	return table.find(CosFx.Order(slot), id)
end

function CosFx.IdAt(slot: string, index: number): string?
	if type(index) ~= "number" or index ~= math.floor(index) then
		return nil
	end
	return CosFx.Order(slot)[index]
end

function CosFx.Budget(template: Instance): Budget
	return {
		Live = numberAttr(template, "FxLive") or 0,
		Quiet = numberAttr(template, "FxQuiet") or 0,
		Low = numberAttr(template, "FxLow") or 0,
		LowQuiet = numberAttr(template, "FxLowQuiet") or 0,
		Seconds = numberAttr(template, "FxSeconds") or 0,
	}
end

local function startsWithAny(text: string, prefixes: { string }): boolean
	for _, prefix in prefixes do
		if string.sub(text, 1, #prefix) == prefix then
			return true
		end
	end
	return false
end

function CosFx.IsLead(emitter: Instance): boolean
	local role = emitter:GetAttribute("Role")
	if type(role) == "string" and table.find(LADDER.LeadRoles, role) ~= nil then
		return true
	end
	local parent = emitter.Parent
	return parent ~= nil
		and parent:IsA("Attachment")
		and startsWithAny(parent.Name, LADDER.LeadAttachments)
end

-- A loop emitter's rate at Full or Quiet on this path: Full RateFull or Rate, Quiet RateQuiet or Rate; low-end its
-- LowRate, else that rate x Item.LowEndRate.
local function loopRate(e: ParticleEmitter, tier: Tier, lowEnd: boolean): number
	local loop = numberAttr(e, "Rate") or e.Rate
	local base = if tier == FULL
		then numberAttr(e, "RateFull") or loop
		else numberAttr(e, "RateQuiet") or loop
	local lowRate = numberAttr(e, "LowRate")
	return if not lowEnd then base elseif lowRate then lowRate else base * ITEM.LowEndRate
end

-- A loop emitter's rate at any tier: Min keeps the lead alone at its low-end Quiet rate on both paths (D1).
local function tierRate(e: ParticleEmitter, tier: Tier, lowEnd: boolean): number
	if tier == MIN then
		return if CosFx.IsLead(e) then loopRate(e, QUIET, true) else 0
	elseif tier == FULL or tier == QUIET then
		return loopRate(e, tier, lowEnd)
	end
	return 0
end

-- One emitter's live particles at a tier: a loop's rate times its longest lifetime, or a burst's count times its emits.
local function emitterLive(e: ParticleEmitter, tier: Tier, lowEnd: boolean): number
	local emitCount = numberAttr(e, "EmitCount")
	if emitCount then
		if tier == MIN then
			return 0 -- no lead bursts (Validate)
		end
		local count = if lowEnd then numberAttr(e, "LowCount") or emitCount else emitCount
		local at = e:GetAttribute("EmitAt")
		local emits = if type(at) == "string" then #string.split(at, EMIT_SEPARATOR) else 1
		return count * emits
	end
	return tierRate(e, tier, lowEnd) * e.Lifetime.Max
end

function CosFx.TemplateLive(template: Instance, tier: Tier, lowEnd: boolean): number
	if tier ~= FULL and tier ~= QUIET and tier ~= MIN then
		return 0
	end
	local total = 0
	for _, inst in template:GetDescendants() do
		if inst:IsA("ParticleEmitter") then
			total += emitterLive(inst, tier, lowEnd)
		end
	end
	return round2(total)
end

function CosFx.TemplateFlashes(template: Instance, tier: Tier, lowEnd: boolean): number
	local total = 0
	for _, inst in template:GetDescendants() do
		if inst:IsA("ParticleEmitter") and numberAttr(inst, "EmitCount") == nil then
			local flash = numberAttr(inst, "Flash") or 0
			local events = flash * tierRate(inst, tier, lowEnd)
			if events > 0 then
				total += math.ceil(events - EPSILON)
			end
		end
	end
	return total
end

function CosFx.Quota(scene: string, kind: string): number
	local over = quotaOverride[scene]
	if over and over[kind] ~= nil then
		return over[kind]
	end
	local row = QUOTAS[scene]
	return if row and type(row[kind]) == "number" then row[kind] else 0
end

-- The templates of a slot ("ItemFx": the item effects), resolved now.
local function templatesOf(slot: string): { Folder }
	local out: { Folder } = {}
	if slot == ITEM_SLOT then
		local keys: { string } = {}
		for wearId in itemTable() do
			table.insert(keys, wearId)
		end
		table.sort(keys)
		for _, wearId in keys do
			local template = CosFx.Template(wearId)
			if template then
				table.insert(out, template)
			end
		end
		return out
	end
	for _, id in CosFx.Order(slot) do
		local template = CosFx.Template(id)
		if template then
			table.insert(out, template)
		end
	end
	return out
end

function CosFx.Worst(slot: string, field: string): number
	local most = 0
	for _, template in templatesOf(slot) do
		local value = (CosFx.Budget(template) :: any)[field]
		most = math.max(most, if type(value) == "number" then value else 0)
	end
	return most
end

-- The largest TemplateLive at a tier over the slot's templates (the Min tier has no Fx* attribute).
local function worstLive(slot: string, tier: Tier, lowEnd: boolean): number
	local most = 0
	for _, template in templatesOf(slot) do
		most = math.max(most, CosFx.TemplateLive(template, tier, lowEnd))
	end
	return most
end

-- ─── The ledger (R2-S11-F2 D2) ─────────────────────────────────────────────

-- A cost at a tier: Off 0; nil when the candidate has no cost there (Quiet on an aura or a stream).
local function costAt(cost: Cost, tier: Tier): number?
	if tier == FULL then
		return cost.Full
	elseif tier == QUIET then
		return cost.Quiet
	elseif tier == MIN then
		return cost.Min
	end
	return 0
end

-- A ladder scene's steps: Ladder.Hub or Ladder.Match (a scene with a Floor row); none for any other.
local function stepsOf(scene: string): { Step }
	if type(scene) ~= "string" or LADDER.Floor[scene] == nil then
		return {}
	end
	local steps = (LADDER :: any)[scene]
	return if type(steps) == "table" then steps else {}
end

function CosFx.Allocate(
	list: { Candidate },
	scene: string,
	cap: number,
	reserve: number
): ({ [any]: Tier }, Ledger)
	local out: { [any]: Tier } = {}
	local steps = stepsOf(scene)
	local floorOn = LADDER.Floor[scene] == true
	local granted: { number } = {}
	for index = 1, #steps do
		granted[index] = 0
	end
	local ledger: Ledger = {
		cap = cap,
		reserve = reserve,
		floor = 0,
		spent = reserve,
		hardStop = 0,
		granted = granted,
	}
	-- 1. In range: yours, or within Range; everything else stays Off.
	local order: { Candidate } = {}
	for _, c in list do
		out[c.Key] = OFF
		if c.Own or c.Distance <= COS_FX.Range then
			table.insert(order, c)
		end
	end
	-- 2. Yours first, then by distance, then Ladder.KindOrder, then Index: one order, reproducible.
	table.sort(order, function(a: Candidate, b: Candidate): boolean
		if a.Own ~= b.Own then
			return a.Own
		end
		if a.Distance ~= b.Distance then
			return a.Distance < b.Distance
		end
		local ka, kb = rank(LADDER.KindOrder, a.Kind), rank(LADDER.KindOrder, b.Kind)
		if ka ~= kb then
			return ka < kb
		end
		return a.Index < b.Index
	end)
	-- 3. The floor: Min where the scene floors and Min costs something, else Off.
	local tiers: { Tier } = {}
	local ownUp = 0 -- your own entries' Full over their floor
	for index, c in order do
		local start = if floorOn and c.Cost.Min > 0 then MIN else OFF
		tiers[index] = start
		local base = costAt(c.Cost, start) or 0
		ledger.floor += base
		if c.Own then
			ownUp += math.max(0, c.Cost.Full - base)
		end
	end
	ledger.spent = reserve + ledger.floor
	-- 4. The hard stop: while your own Full would not fit, the farthest other character goes Off entirely.
	local hosts: { any } = {} -- the other characters in range, nearest first
	local listed: { [any]: boolean } = {}
	for _, c in order do
		if not c.Own and not listed[c.Host] then
			listed[c.Host] = true
			table.insert(hosts, c.Host)
		end
	end
	local stopped: { [any]: boolean } = {}
	while ledger.spent + ownUp > cap and #hosts > 0 do
		local far = table.remove(hosts)
		stopped[far] = true
		ledger.hardStop += 1
		for index, c in order do
			if not c.Own and c.Host == far then
				local base = costAt(c.Cost, tiers[index]) or 0
				ledger.floor -= base
				ledger.spent -= base
				tiers[index] = OFF
			end
		end
	end
	-- 5. The steps, in order: nearest first, each ending at its first grant that would pass the cap (no skipping, so
	-- the nearest always comes first), or after Count grants. Studio's _SetLedger(false) ignores the cap (the control).
	local capOn = ledgerOverride ~= false
	for stepIndex, step in steps do
		local want = step.Tier
		local wantRank = TIER_RANK[want] or 0
		local own = step.Who == WHO_OWN
		local count = 0
		for index, c in order do
			local current = tiers[index]
			if
				c.Own == own
				and not stopped[c.Host]
				and (step.Kind == KIND_ALL or step.Kind == c.Kind)
				and (TIER_RANK[current] or 0) < wantRank
			then
				local target = costAt(c.Cost, want)
				if target then
					local delta = target - (costAt(c.Cost, current) or 0)
					if capOn and ledger.spent + delta > cap then
						break
					end
					tiers[index] = want
					ledger.spent += delta
					count += 1
					if step.Count > 0 and count >= step.Count then
						break
					end
				end
			end
		end
		granted[stepIndex] = count
	end
	for index, c in order do
		out[c.Key] = tiers[index]
	end
	return out, ledger
end

-- The worst template of a kind as one synthetic wearer's costs on this path (SceneSum and MaxCrowd).
local function worstCost(kind: string, lowEnd: boolean): Cost
	local live = if lowEnd then "Low" else "Live"
	if kind == KIND_ITEM then
		return {
			Full = CosFx.Worst(ITEM_SLOT, live),
			Quiet = CosFx.Worst(ITEM_SLOT, if lowEnd then "LowQuiet" else "Quiet"),
			Min = worstLive(ITEM_SLOT, MIN, lowEnd),
		}
	elseif kind == KIND_AURA then
		return { Full = CosFx.Worst("Aura", live), Min = worstLive("Aura", MIN, lowEnd) }
	end
	return { Full = CosFx.Worst("DropTrail", live), Min = worstLive("DropTrail", MIN, lowEnd) }
end

-- A crowd scene's kinds, cap and reserve on this path; nil for a scene that is not one (the Room has quotas).
local function crowdScene(scene: string, lowEnd: boolean): ({ string }?, number, number)
	local share = if lowEnd then CAPS.LowEndShare else 1
	local live = if lowEnd then "Low" else "Live"
	if scene == "Hub" then
		local kinds = { KIND_ITEM, KIND_AURA }
		if not lowEnd then
			table.insert(kinds, KIND_STREAM)
		end
		return kinds, CAPS.Hub * share, 0
	end
	local kills = CosFx.Quota("Match", "KillFx") * CosFx.Worst("KillFx", live)
	if scene == "MatchFight" then
		local kinds = { KIND_ITEM }
		if not lowEnd then
			table.insert(kinds, KIND_STREAM)
		end
		return kinds, CAPS.Match * share, kills
	elseif scene == "MatchWin" then
		local kinds: { string } = if ITEM.PauseAtWin then {} else { KIND_ITEM }
		local wins = CosFx.Quota("Match", "WinFx") * CosFx.Worst("WinFx", live)
		return kinds, CAPS.Match * share, kills + wins
	end
	return nil, 0, 0
end

function CosFx.SceneSum(scene: string, lowEnd: boolean, crowd: number?): (number, number)
	local share = if lowEnd then CAPS.LowEndShare else 1
	local live = if lowEnd then "Low" else "Live"
	if scene == "Room" then
		local sum = CosFx.Quota("Room", "Aura") * CosFx.Worst("Aura", live)
			+ CosFx.Quota("Room", "Stream") * CosFx.Worst("DropTrail", live)
			+ CosFx.Quota("Room", "ItemFull") * CosFx.Worst(ITEM_SLOT, live)
			+ CosFx.Quota("Room", "KillFx") * CosFx.Worst("KillFx", live)
			+ CosFx.Quota("Room", "WinFx") * CosFx.Worst("WinFx", live)
			+ CosFx.Quota("Room", "Sparkle") * share
		return round2(sum), CAPS.Hub * share
	end
	local kinds, cap, reserve = crowdScene(scene, lowEnd)
	local ladderScene = LEDGER_SCENES[scene]
	if not kinds or not ladderScene then
		return 0, 0
	end
	local players = 0
	if crowd ~= nil then
		players = crowd
	else
		for _, n in LADDER.DesignCrowd[ladderScene] or {} do
			players = math.max(players, n)
		end
	end
	players = math.max(0, math.floor(players))
	-- you at 0, the others SYNTH_SPACING apart (closer if the last would pass Range): every one in range
	local spacing = math.min(SYNTH_SPACING, COS_FX.Range / math.max(players - 1, 1))
	local costs: { Cost } = {}
	for index, kind in kinds do
		costs[index] = worstCost(kind, lowEnd)
	end
	local list: { Candidate } = {}
	for wearer = 0, players - 1 do
		for index, kind in kinds do
			table.insert(list, {
				Key = #list + 1,
				Host = wearer,
				Kind = kind,
				Distance = wearer * spacing,
				Own = wearer == 0,
				Index = #list + 1,
				Cost = costs[index],
			})
		end
	end
	local _, ledger = CosFx.Allocate(list, ladderScene, cap, reserve)
	return round2(ledger.spent), cap
end

function CosFx.MaxCrowd(scene: string, lowEnd: boolean): number
	local kinds, cap, reserve = crowdScene(scene, lowEnd)
	local ladderScene = LEDGER_SCENES[scene]
	if not kinds or not ladderScene then
		return 0
	end
	local floorOn = LADDER.Floor[ladderScene] == true
	local perOther, ownFull = 0, 0
	for _, kind in kinds do
		local cost = worstCost(kind, lowEnd)
		local base = if floorOn and cost.Min > 0 then cost.Min else 0
		perOther += base
		ownFull += math.max(cost.Full, base)
	end
	local room = cap - reserve - ownFull
	if room < 0 then
		return 0
	elseif perOther <= 0 then
		return math.huge -- nothing floors: every crowd fits
	end
	return 1 + math.floor(room / perOther + EPSILON)
end

-- ─── Emission volumes (R2-S11-MOTEPOINT) ───────────────────────────────────

function CosFx.Volume(emitter: Instance, slot: string): VolumePlan?
	if typeof(emitter) ~= "Instance" or not emitter:IsA("ParticleEmitter") then
		return nil
	end
	if VOLUME.Slots[slot] ~= true then
		return nil
	end
	local board = emitter:GetAttribute("Shape")
	local solid = if type(board) == "string" then VOLUME.Solids[board] else nil
	local extent = emitter:GetAttribute("ShapeSize")
	if solid == nil or typeof(extent) ~= "Vector3" then
		return nil
	end
	local size = extent :: Vector3
	if math.max(size.X, size.Z) < VOLUME.MinExtent then
		return nil
	end
	local spread = emitter.SpreadAngle
	local directed = math.max(spread.X, spread.Y) < VOLUME.UndirectedSpread
	local shape = EMITTER_SHAPES[if directed then VOLUME.DirectedShape else solid]
	local style = SHAPE_STYLES[VOLUME.Style]
	local inOut = SHAPE_IN_OUTS[VOLUME.InOut]
	if shape == nil or style == nil or inOut == nil then
		return nil
	end
	local flat = directed or EMITTER_SHAPES[solid] == Enum.ParticleEmitterShape.Disc
	local partial = if shape ~= Enum.ParticleEmitterShape.Disc
		then WHOLE_SHAPE
		elseif board == BOARD_RING then VOLUME.RingInner
		else CLOSED_DISC
	return {
		Shape = shape,
		Partial = partial,
		Size = Vector3.new(
			size.X,
			if flat then VOLUME.Thin else math.max(size.Y, VOLUME.Thin),
			size.Z
		),
		Lift = if board == BOARD_CYLINDER then size.Y / 2 else 0,
		Flat = flat,
		Style = style,
		InOut = inOut,
	}
end

local function trailParts(template: Instance): (Attachment?, Attachment?, Trail?)
	local a, b = template:FindFirstChild(TRAIL_A), template:FindFirstChild(TRAIL_B)
	local trail = template:FindFirstChildWhichIsA("Trail")
	return if a and a:IsA("Attachment") then a else nil,
		if b and b:IsA("Attachment") then b else nil,
		trail
end

local function hasStream(template: Instance): boolean
	local stream = template:FindFirstChild(STREAM)
	return stream ~= nil and stream:IsA("Attachment") and stream:GetAttribute(STREAM) == true
end

function CosFx.TrailLook(id: string?): TrailLook?
	local row = if type(id) == "string" then COS.Rows[id] else nil
	local template = if row and row.Slot == "DropTrail" then CosFx.Template(id) else nil
	if not template then
		return nil
	end
	local a, b, trail = trailParts(template)
	if not a or not b or not trail then
		return nil
	end
	return {
		Width = (a.Position - b.Position).Magnitude,
		Lifetime = trail.Lifetime,
		Length = trail.TextureLength,
		Texture = trail.Texture,
		LightEmission = trail.LightEmission,
		Stream = hasStream(template),
	}
end

function CosFx.CardImage(row: any): (string?, Vector2?, Vector2?, Color3?)
	if type(row) ~= "table" or type(row.Id) ~= "string" then
		return nil, nil, nil, nil
	end
	local template = CosFx.Template(row.Id)
	if not template then
		return nil, nil, nil, nil
	end
	local card = COS_FX.Card
	if row.Slot == "DropTrail" then
		local _, _, trail = trailParts(template)
		if not trail or trail.Texture == "" then
			return nil, nil, nil, nil
		end
		return trail.Texture,
			Vector2.zero,
			Vector2.new(card.TrailPixels, card.TrailPixels),
			trail.Color.Keypoints[1].Value
	end
	for _, inst in template:GetDescendants() do
		if inst:IsA("ParticleEmitter") and inst:GetAttribute("Card") == true then
			local grid = GRIDS[inst.FlipbookLayout.Name]
			-- frame 0 of the sheet; a texture with no flipbook is one picture (an ImageRectSize of zero is all of it)
			local size = if grid
				then Vector2.new(card.BookPixels / grid, card.BookPixels / grid)
				else Vector2.zero
			return inst.Texture, Vector2.zero, size, inst.Color.Keypoints[1].Value
		end
	end
	return nil, nil, nil, nil
end

-- ─── Validate (C134 Rows) ──────────────────────────────────────────────────

type Expect = { Key: string, Id: string, Slot: string, Rarity: string }

-- The 34 templates the rows name: each DropTrail, KillFx, Aura and WinFx row's, then each item effect's.
local function expected(): { Expect }
	local out: { Expect } = {}
	for _, slot in ROW_SLOTS do
		for _, id in CosFx.Order(slot) do
			local key = CosFx.TemplateKey(id)
			if key then
				table.insert(out, { Key = key, Id = id, Slot = slot, Rarity = COS.Rows[id].Rarity })
			end
		end
	end
	local items: { string } = {}
	for wearId in itemTable() do
		table.insert(items, wearId)
	end
	table.sort(items)
	for _, wearId in items do
		local item = itemTable()[wearId]
		table.insert(out, { Key = item.Fx, Id = wearId, Slot = ITEM_SLOT, Rarity = item.Tier })
	end
	return out
end

local function near(a: number?, b: number?, tolerance: number): boolean
	return a ~= nil and b ~= nil and math.abs(a - b) <= tolerance
end

-- The Min tier's rules (D1): one lead on an aura or item effect and none elsewhere; a lead never flashes, bursts or
-- sits on an orbit; Min above 0 and below the next tier up (an item's Quiet, an aura's Full) on both paths.
local function leadFaults(template: Instance, want: Expect, add: (string) -> ())
	local key = want.Key
	local leads = 0
	for _, inst in template:GetDescendants() do
		if inst:IsA("ParticleEmitter") and CosFx.IsLead(inst) then
			leads += 1
			if (numberAttr(inst, "Flash") or 0) > 0 or numberAttr(inst, "EmitCount") ~= nil then
				add(string.format("%s.%s is a lead that flashes or bursts", key, inst.Name))
			end
			local parent = inst.Parent
			if parent and numberAttr(parent, "OrbitR") ~= nil then
				add(string.format("%s.%s is a lead on an orbit", key, inst.Name))
			end
		end
	end
	local wantLeads = if LEAD_SLOTS[want.Slot] then 1 else 0
	if leads ~= wantLeads then
		add(string.format("%s has %d leads, expected %d", key, leads, wantLeads))
	end
	if wantLeads == 0 then
		return
	end
	local above = if want.Slot == ITEM_SLOT then QUIET else FULL
	for _, lowEnd in { false, true } do
		local minLive = CosFx.TemplateLive(template, MIN, lowEnd)
		local upper = CosFx.TemplateLive(template, above, lowEnd)
		if minLive <= 0 or minLive >= upper then
			add(
				string.format(
					"%s Min %s%s, not above 0 and below its %s %s",
					key,
					tostring(minLive),
					if lowEnd then " (low-end)" else "",
					above,
					tostring(upper)
				)
			)
		end
		-- the hold's proof needs every tier's cost to rise with it: an item's Quiet at or under its Full too
		local full = CosFx.TemplateLive(template, FULL, lowEnd)
		if upper > full then
			add(
				string.format(
					"%s %s %s%s, above its Full %s",
					key,
					above,
					tostring(upper),
					if lowEnd then " (low-end)" else "",
					tostring(full)
				)
			)
		end
	end
end

-- The volume rules (R2-S11-MOTEPOINT, D2). V1: every Shape attribute is a Volume.Solids key and its ShapeSize a round
-- Vector3 (X and Z above 0 and alike, Y at least 0). V2: no lead joins a volume (the ring stays on its floor
-- Attachment). V3: every joiner's volume bottom is on or above its Feet plane (Volume.Thin of slack): its Attachment's
-- height plus the Lift, less half the part's height.
local function volumeFaults(template: Instance, want: Expect, add: (string) -> ())
	local key = want.Key
	for _, inst in template:GetDescendants() do
		if not inst:IsA("ParticleEmitter") then
			continue
		end
		local board = inst:GetAttribute("Shape")
		if board ~= nil then
			local extent = inst:GetAttribute("ShapeSize")
			local size: Vector3? = if typeof(extent) == "Vector3" then extent :: Vector3 else nil
			if
				type(board) ~= "string"
				or VOLUME.Solids[board] == nil
				or size == nil
				or size.X <= 0
				or size.Z <= 0
				or math.abs(size.X - size.Z) > SHAPE_TOLERANCE
				or size.Y < 0
			then
				add(
					string.format(
						"%s.%s Shape %s ShapeSize %s is no board volume",
						key,
						inst.Name,
						tostring(board),
						tostring(extent)
					)
				)
			end
		end
		local plan = CosFx.Volume(inst, want.Slot)
		if plan then
			if CosFx.IsLead(inst) then
				add(string.format("%s.%s is a lead in a volume", key, inst.Name))
			end
			local parent = inst.Parent
			local base = if parent and parent:IsA("Attachment") then parent.Position.Y else 0
			local bottom = base + plan.Lift - plan.Size.Y / 2
			if bottom < -VOLUME.Thin then
				add(
					string.format(
						"%s.%s's volume reaches %s studs under its Feet plane",
						key,
						inst.Name,
						tostring(-bottom)
					)
				)
			end
		end
	end
end

-- The Volume rows name Enum items: DirectedShape and every Solids value a ParticleEmitterShape, Style a
-- ParticleEmitterShapeStyle and InOut a ParticleEmitterShapeInOut (a name that is none turns every volume into a point).
local function volumeRowFaults(add: (string) -> ())
	if EMITTER_SHAPES[VOLUME.DirectedShape] == nil then
		add(
			"Theme.Fx.Cos.Volume.DirectedShape "
				.. tostring(VOLUME.DirectedShape)
				.. " is no ParticleEmitterShape"
		)
	end
	for board, solid in VOLUME.Solids do
		if EMITTER_SHAPES[solid] == nil then
			add(
				string.format(
					"Theme.Fx.Cos.Volume.Solids.%s %s is no ParticleEmitterShape",
					board,
					tostring(solid)
				)
			)
		end
	end
	if SHAPE_STYLES[VOLUME.Style] == nil then
		add(
			"Theme.Fx.Cos.Volume.Style "
				.. tostring(VOLUME.Style)
				.. " is no ParticleEmitterShapeStyle"
		)
	end
	if SHAPE_IN_OUTS[VOLUME.InOut] == nil then
		add(
			"Theme.Fx.Cos.Volume.InOut "
				.. tostring(VOLUME.InOut)
				.. " is no ParticleEmitterShapeInOut"
		)
	end
end

-- One template against its row: slot, budgets, bursts, glow, Card and Animated, flashes, a trail's ribbon, the Min
-- tier's lead and the volumes.
local function templateFaults(template: Instance, want: Expect, add: (string) -> ())
	local key = want.Key
	if not template:IsA("Folder") then
		add(key .. " is not a Folder")
		return
	end
	if template:GetAttribute(KIT_ATTR.Slot) ~= want.Slot then
		add(
			key
				.. " KitSlot "
				.. tostring(template:GetAttribute(KIT_ATTR.Slot))
				.. ", expected "
				.. want.Slot
		)
	end
	local tolerance = COS_FX.BudgetTolerance
	local budget = CosFx.Budget(template)
	for _, pair in
		{
			{ "FxLive", budget.Live, FULL, false },
			{ "FxQuiet", budget.Quiet, QUIET, false },
			{ "FxLow", budget.Low, FULL, true },
			{ "FxLowQuiet", budget.LowQuiet, QUIET, true },
		} :: { { any } }
	do
		local sum = CosFx.TemplateLive(template, pair[3], pair[4])
		if not near(pair[2], sum, tolerance) then
			add(
				string.format(
					"%s %s %s, its emitters %s",
					key,
					pair[1],
					tostring(pair[2]),
					tostring(sum)
				)
			)
		end
	end
	if budget.Live > FX.MaxBurstSprites then
		add(string.format("%s lives %s, over %d", key, tostring(budget.Live), FX.MaxBurstSprites))
	end
	local flashes = numberAttr(template, "FxFlashes") or 0
	if flashes > FX.MaxFlashesPerSecond then
		add(
			string.format(
				"%s flashes %s a second, over %d",
				key,
				tostring(flashes),
				FX.MaxFlashesPerSecond
			)
		)
	end
	local glow = GLOW_STEP[want.Rarity]
	if glow == nil then
		add(key .. " rarity " .. want.Rarity .. " has no GlowStep row")
	end
	local cards, animated = 0, 0
	for _, inst in template:GetDescendants() do
		local light: number? = nil
		if inst:IsA("ParticleEmitter") then
			light = inst.LightEmission
			cards += if inst:GetAttribute("Card") == true then 1 else 0
			animated += if inst:GetAttribute("Animated") == true then 1 else 0
			local count = numberAttr(inst, "EmitCount") or 0
			if count > FX.MaxBurstSprites then
				add(
					string.format(
						"%s.%s emits %s, over %d",
						key,
						inst.Name,
						tostring(count),
						FX.MaxBurstSprites
					)
				)
			end
		elseif inst:IsA("Trail") or inst:IsA("Beam") then
			light = (inst :: any).LightEmission
		end
		if light and glow and light > glow + GLOW_TOLERANCE then
			add(
				string.format(
					"%s.%s LightEmission %s over %s's %s",
					key,
					inst.Name,
					tostring(light),
					want.Rarity,
					tostring(glow)
				)
			)
		end
	end
	local wantCards = if CARD_SLOTS[want.Slot] then 1 else 0
	if cards ~= wantCards then
		add(string.format("%s has %d Card emitters, expected %d", key, cards, wantCards))
	end
	local wantAnimated = if want.Rarity == MYTHIC then 1 else 0
	if animated ~= wantAnimated then
		add(string.format("%s has %d Animated emitters, expected %d", key, animated, wantAnimated))
	end
	if want.Slot == "DropTrail" then
		local a, b, trail = trailParts(template)
		local width = TRAIL.WidthByRarity[want.Rarity]
		local lifetime = TRAIL.LifetimeByRarity[want.Rarity]
		if not a or not b or not trail or not width or not lifetime then
			add(key .. " has no TrailA, TrailB and Trail, or its rarity no width")
		else
			local gap = (a.Position - b.Position).Magnitude
			if not near(gap, width, WIDTH_TOLERANCE) then
				add(
					string.format(
						"%s is %s studs wide, expected %s",
						key,
						tostring(gap),
						tostring(width)
					)
				)
			end
			if not near(trail.TextureLength, TRAIL.LengthPerWidth * width, WIDTH_TOLERANCE) then
				add(
					string.format(
						"%s TextureLength %s, expected %s",
						key,
						tostring(trail.TextureLength),
						tostring(TRAIL.LengthPerWidth * width)
					)
				)
			end
			if not near(trail.Lifetime, lifetime, WIDTH_TOLERANCE) then
				add(
					string.format(
						"%s Lifetime %s, expected %s",
						key,
						tostring(trail.Lifetime),
						tostring(lifetime)
					)
				)
			end
		end
	end
	leadFaults(template, want, add)
	volumeFaults(template, want, add)
end

-- The row a fixture template stands for, found by its name.
local function wantByKey(): { [string]: Expect }
	local out: { [string]: Expect } = {}
	for _, want in expected() do
		out[want.Key] = want
	end
	return out
end

-- Every crowd scene at each Ladder.DesignCrowd within its cap, MaxCrowd at least the largest, and the Room's sum.
local function sceneFaults(add: (string) -> ())
	for _, lowEnd in { false, true } do
		local suffix = if lowEnd then " (low-end)" else ""
		for _, scene in { "Hub", "MatchFight", "MatchWin" } do
			local most = 0
			for _, crowd in LADDER.DesignCrowd[LEDGER_SCENES[scene]] or {} do
				most = math.max(most, crowd)
				local sum, cap = CosFx.SceneSum(scene, lowEnd, crowd)
				if sum > cap then
					add(
						string.format(
							"%s%s at %d sums %s, over its cap %s",
							scene,
							suffix,
							crowd,
							tostring(sum),
							tostring(cap)
						)
					)
				end
			end
			local limit = CosFx.MaxCrowd(scene, lowEnd)
			if limit < most then
				add(
					string.format(
						"%s%s holds %s players, under its design crowd %d",
						scene,
						suffix,
						tostring(limit),
						most
					)
				)
			end
		end
		local sum, cap = CosFx.SceneSum("Room", lowEnd)
		if sum > cap then
			add(
				string.format(
					"Room%s sums %s, over its cap %s",
					suffix,
					tostring(sum),
					tostring(cap)
				)
			)
		end
	end
end

function CosFx.Validate(root: Instance?): { string }
	local problems: { string } = {}
	local function add(text: string)
		table.insert(problems, text)
	end
	if root then
		local byKey = wantByKey()
		for _, template in root:GetChildren() do
			local want = byKey[template.Name]
			if want then
				templateFaults(template, want, add)
			else
				add(template.Name .. " is no row's template")
			end
		end
		return problems
	end
	local list = expected()
	for _, want in list do
		local template = CosFx.Template(want.Id)
		if template then
			templateFaults(template, want, add)
		else
			add("no template " .. want.Key .. " for " .. want.Id)
		end
	end
	sceneFaults(add)
	volumeRowFaults(add)
	return problems
end

function CosFx.Expected(): { { Key: string, Id: string, Slot: string, Rarity: string } }
	return expected()
end

function CosFx._SetQuota(scene: string, kind: string, n: number?)
	assert(Config.IsStudio, "CosFx._SetQuota runs in Studio only")
	local over = quotaOverride[scene]
	if not over then
		over = {}
		quotaOverride[scene] = over
	end
	over[kind] = n
	if next(over) == nil then
		quotaOverride[scene] = nil
	end
end

-- Studio: false makes Allocate's steps ignore the cap (C134 Caps' control); nil resets. The floor and the hard stop
-- run as ever.
function CosFx._SetLedger(on: boolean?)
	assert(Config.IsStudio, "CosFx._SetLedger runs in Studio only")
	assert(on == nil or type(on) == "boolean", "CosFx._SetLedger takes a boolean or nil")
	ledgerOverride = on
end

return CosFx
