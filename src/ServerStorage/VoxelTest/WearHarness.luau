--!strict
--[[
	WearHarness (Studio only)
	=========================
	C152, C133 part 2: Slice 10's final hats, capes and class outfits (roblox-architect-wardrobe-s10.md, Harness and
	Checks), added to BotHarness the way WardrobeHarness adds C133. Loaded by MetaHarness. With Theme.KitArt on it
	adds C152: ten marks (VoxelTest.WearHarnessMarks holds them), each running its control first, and
	ServerStorage.VoxelTest's WearMarks counts those passed (Final is PENDING, counted in neither total, while a
	stand-in remains). With the switch off nothing is added: c114Kit (KitArtHarness) reads that state.
	Commands:
	  t152Begin { stills?, wear? }  from the hub. Refuses, changing nothing, unless a chest Head row and
	                     Outfit_Brawler_ScrappersGi are unowned (decision 22 as the Game Master narrowed it at A5: C133's
	                     locked try-on runs only after t152End, whose restore replaces the whole profile with the kept
	                     copy, so the chest Head row has to be unowned only in the profile t152End restores and may be
	                     one GRANTS owns for the session; Equip needs Outfit_Brawler_ScrappersGi unowned in the session
	                     too, so after the grants only that is checked, and a begin that fails there or on a fault says
	                     to run t152End). Then metaGrant { snapshot = true }. The marks: StatsService._Test.Grant
	                     owns only what they need (Cape_Starfall, Head_PrismHalo, Head_Crown, Head_FlameHalo, Head_Beanie,
	                     Cape_Void, Outfit_Knight_SquiresGambeson and the Knight class), the town character wears
	                     Cape_Starfall and the Knight outfit, and the probe rigs are built. stills = true: nothing is
	                     owned; the player wears `wear` ({ Head, Cape, Outfit } ids of those slots; default
	                     Head_PrismHalo, Cape_Starfall and the Knight outfit) through metaGrant's wear, and no probe is
	                     built
	  t152Load { scene } Test 7's scenes. "Room": the hub, dressed (the room itself is the client's). "Match": a harness
	                     Bed Wars of the player, in its class's outfit, and Config.Bots.MaxBotsPerMatch idle bots; each
	                     bot, and a probe rig in the arena for each class left over, wears a different class's gear and
	                     outfit with a hat and a cape (the Tank in Head_Crown and Cape_Frost). "Cutscene": the hub, and
	                     the CutsceneProbe Hold call that plays Cape_Starfall's Gem Chest reveal
	  t152Server         from the hub, after the client readings: Final, Leftovers, Schema, the Hinge and Mythic halves,
	                     Equip, then Context (three harness matches, back in the hub after)
	  t152Tally          the count and every mark
	  t152End            back to the hub, every WearProbe instance removed and then counted (0), metaGrant { restore
	                     = true }, the restored Owned and Equipped compared with t152Begin's copy, and lockedHead: the
	                     chest Head row the restored profile leaves unowned (C133's locked try-on needs one). In a new
	                     server (a play session stopped mid-C152) only the snapshot kept in the Studio store goes back:
	                     ok, recovered and the note "session lost; snapshot restored"
	  check C152         WearMarks 10 of 10
	Probe rigs: server clones of the player's character (Archivable set only on the clone) without its scripts, name
	tag, tools and worn pieces, tagged Config.Character.Rig.Tag, named WearProbe_<n>, attribute WearProbe = true,
	the root anchored, in a row 12 studs in front of the player and facing it: Head_PrismHalo with Cape_Starfall,
	Head_FlameHalo with Cape_Void, and the Knight outfit. Every piece the harness dresses carries WearProbe = true.
	Client readings arrive as clientEvidence from Controllers.WardrobeProbe.Run:Invoke(id) for C152Hinge, C152Mythic,
	C152Hair, C152Cards and C152Cull. C133, C130 and C125 run only after t152End (decision 22).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local Wear = require(Shared:WaitForChild("Wear"))

-- Found, never waited for: a missing module fails MetaHarness's pcall at once instead of holding its Init.
local marksModule = script.Parent:FindFirstChild("WearHarnessMarks")
assert(
	marksModule and marksModule:IsA("ModuleScript"),
	"WearHarness needs VoxelTest.WearHarnessMarks"
)
local Marks = require(marksModule :: ModuleScript) :: any

type Mark = { pass: boolean, controlFailed: boolean, evidence: string, pending: boolean? }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type Kept = {
	cosmetics: { [string]: boolean },
	classes: { [string]: boolean },
	equipped: { [string]: string },
}
type Session = { stills: boolean, kept: Kept }
type ProbeRow = { Role: string, Wear: { [string]: string } }

local META = Config.Meta
local COS = META.Cosmetics
local CLASSES = META.Classes
local RIG_TAG = Config.Character.Rig.Tag
local IDS = Marks.Ids
local CHECK_ID = "C152"
local MARK_ATTRIBUTE = "WearMarks" -- on ServerStorage.VoxelTest: the C152 marks passed
local PROBE_ATTRIBUTE = "WearProbe" -- on every probe rig and on every piece the harness dresses
local PROBE_PREFIX = "WearProbe_"
local WEAR_SLOTS = { "Head", "Cape", "Outfit" }
-- Decision 22: what the marks need owned, for the session only (t152End's restore takes it back).
local GRANTS = {
	"Cape_Starfall",
	"Head_PrismHalo",
	"Head_Crown",
	"Head_FlameHalo",
	"Head_Beanie",
	"Cape_Void",
	"Outfit_Knight_SquiresGambeson",
}
local GRANT_CLASS = "Knight"
-- The town character for the client readings: Hinge's town rows, Cull's local rig.
local BEGIN_WEAR: { [string]: string } = { Cape = IDS.Cape, Outfit = IDS.Outfit }
local STILLS_WEAR: { [string]: string } =
	{ Head = IDS.SpinHat, Cape = IDS.Cape, Outfit = IDS.Outfit }
local PROBES: { ProbeRow } = {
	{ Role = "Spin", Wear = { Head = IDS.SpinHat, Cape = IDS.Cape } },
	{ Role = "Pulse", Wear = { Head = IDS.PulseHat, Cape = IDS.BreathCape } },
	{ Role = "Cull", Wear = { Outfit = IDS.Outfit } },
}
local PROBE_AHEAD = 12 -- studs in front of the player
local PROBE_SPACING = 5 -- studs between probe rigs
local TANK = { Class = "Tank", Head = "Head_Crown", Cape = "Cape_Frost" } -- the match rig the spec names
local MATCH_BOTS = math.min(Config.Bots.MaxBotsPerMatch, #CLASSES.Order - 1)
local CUTSCENE_CHEST = "Gem" -- the reveal Test 7 scene 3 plays
local SCENES: { [string]: boolean } = { Room = true, Match = true, Cutscene = true }
local OUTFIT_SLOT = "Outfit"
local HAT_NAME = META.Character.HatName
local NOT_OWNED = "notowned" -- CosmeticService's refusal code for an id the profile does not own
local RULE_ANY = "Any" -- a Theme.KitArt.OutfitInMatch rule: Context's control
local OUTFIT_PARTS = 6 -- a worn outfit: its Handle and the five pieces Torso, ArmL, ArmR, LegL, LegR
-- Waits (test code: none of these is a game tunable).
local EQUIP_MARGIN = 0.05 -- past the Locker_Equip gap
local EQUIP_GAP = (META.Remote.Gaps.Locker_Equip or META.Remote.Gaps.Default) + EQUIP_MARGIN
local CONFIRM_WAIT = 2
local SPAWN_WAIT = 10 -- a harness match's spawn until its rigs are dressed
local DEATH_WAIT = 15 -- a Bed Wars death until the next life is dressed (bed standing)
local DUELS_SETTLE = 1
local CONTEXT_BOTS = 1 -- the fewest that start a Bed Wars or a Duels

local WearHarness = {}

local evidence: { [string]: any } = {}
local markBaseline: () -> () = function() end
local api: { [string]: Handler } = {}
local handlers: { [string]: Handler } = {}
local server: { [string]: Mark } = {}
local probes: { [string]: Model } = {}
local probeCount = 0
local session: Session? = nil

local mark = Marks.Mark
local waitFor = Marks.WaitFor
local grant = Marks.Grant
local inHub = Marks.InHub
local alive = Marks.Alive
local backToHub = Marks.BackToHub
local wornInfo = Marks.WornInfo

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function player(): Player?
	return Players:GetPlayers()[1]
end

local function rootOf(model: Model?): BasePart?
	local root = if model then model:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function setOf(value: any): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for key, flag in if type(value) == "table" then value else {} do
		if type(key) == "string" and flag == true then
			out[key] = true
		end
	end
	return out
end

local function keptOf(profile: any): Kept
	local equipped: { [string]: string } = {}
	for slot, id in profile.Equipped do
		if type(slot) == "string" and type(id) == "string" then
			equipped[slot] = id
		end
	end
	return {
		cosmetics = setOf(profile.Owned.Cosmetics),
		classes = setOf(profile.Owned.Classes),
		equipped = equipped,
	}
end

-- What differs between t152Begin's copy and the profile now (owned both ways, every Equipped slot).
local function keptFaults(kept: Kept, profile: any): { string }
	local now = keptOf(profile)
	local fails: { string } = {}
	for _, pair in
		{
			{ "Cosmetics", kept.cosmetics, now.cosmetics },
			{ "Classes", kept.classes, now.classes },
		}
	do
		local label, before, after = pair[1] :: string, pair[2] :: any, pair[3] :: any
		for id in after do
			if not before[id] then
				table.insert(fails, label .. " gained " .. id)
			end
		end
		for id in before do
			if not after[id] then
				table.insert(fails, label .. " lost " .. id)
			end
		end
	end
	local slots: { [string]: boolean } = {}
	for slot in kept.equipped do
		slots[slot] = true
	end
	for slot in now.equipped do
		slots[slot] = true
	end
	for slot in slots do
		if (kept.equipped[slot] or "") ~= (now.equipped[slot] or "") then
			table.insert(fails, "Equipped." .. slot)
		end
	end
	table.sort(fails)
	return fails
end

-- A Head row a chest can drop that this player does not own (C133's locked try-on uses one).
local function lockedChestHead(profile: any): string?
	for _, row in COS.List do
		if
			row.Slot == "Head"
			and not row.Free
			and not row.ProductOnly
			and #(row.Crates or {}) > 0
			and profile.Owned.Cosmetics[row.Id] ~= true
		then
			return row.Id
		end
	end
	return nil
end

-- t152Begin's stills wear: { Head, Cape, Outfit } ids of those slots, or the default; nil when malformed.
local function stillsWear(value: any): { [string]: string }?
	if value == nil then
		return table.clone(STILLS_WEAR)
	elseif type(value) ~= "table" then
		return nil
	end
	local out: { [string]: string } = {}
	for slot, id in value do
		local row = if type(id) == "string" then COS.Rows[id] else nil
		if
			type(slot) ~= "string"
			or not table.find(WEAR_SLOTS, slot)
			or not row
			or row.Slot ~= slot
		then
			return nil
		end
		out[slot] = id
	end
	return out
end

local function outfitFor(classId: string): string?
	for _, row in COS.List do
		if row.Slot == "Outfit" and row.ClassId == classId then
			return row.Id
		end
	end
	return nil
end

-- A slot's rows with a kit template, in Cosmetics order, but `skip`.
local function wearPool(slot: string, skip: string): { string }
	local out: { string } = {}
	for _, row in COS.List do
		if row.Slot == slot and row.Id ~= skip and Wear.Template(row.Id) then
			table.insert(out, row.Id)
		end
	end
	return out
end

-- ─── Probe rigs ────────────────────────────────────────────────────────────

local function probeInstances(): { Instance }
	local found: { Instance } = {}
	for _, inst in workspace:GetDescendants() do
		if
			inst:GetAttribute(PROBE_ATTRIBUTE) == true
			or (inst:IsA("Model") and string.sub(inst.Name, 1, #PROBE_PREFIX) == PROBE_PREFIX)
		then
			table.insert(found, inst)
		end
	end
	return found
end

local function removeProbes(): number
	local found = probeInstances()
	for _, inst in found do
		if inst.Parent then
			inst:Destroy()
		end
	end
	table.clear(probes)
	return #found
end

-- Hat first, so ClassGear.Dress leaves the head piece off under it, then the gear, the outfit and the cape. Every
-- worn Model and gear piece is marked, so t152End finds it wherever it was left.
local function dressRig(
	rig: Model,
	wear: { [string]: string },
	classId: string?,
	context: Wear.Options?
): { string }
	local faults: { string } = {}
	local function put(slot: string)
		local id = wear[slot]
		if not id then
			return
		end
		Wear.Remove(rig, slot)
		local model = Wear.Attach(rig, slot, id, context)
		if model then
			model:SetAttribute(PROBE_ATTRIBUTE, true)
		else
			table.insert(faults, slot .. " " .. id .. " not worn")
		end
	end
	put("Head")
	if classId then
		local prefix: string = (META.ClassGear :: any).Prefix
		Marks.Live().ClassGear.Dress(rig, classId)
		for _, child in rig:GetChildren() do
			if string.sub(child.Name, 1, #prefix) == prefix then
				child:SetAttribute(PROBE_ATTRIBUTE, true)
			end
		end
	end
	put("Outfit")
	put("Cape")
	return faults
end

-- A clone of the player's character with nothing of its own on, placed at `at` and not yet parented.
local function makeProbe(p: Player, at: CFrame): Model?
	local character = p.Character
	if not character then
		return nil
	end
	local archivable = character.Archivable
	character.Archivable = true
	local copy: Model? = character:Clone()
	character.Archivable = archivable
	if not copy then
		return nil
	end
	local doomed: { Instance } = {}
	for _, inst in copy:GetDescendants() do
		if
			inst:IsA("LuaSourceContainer")
			or inst:IsA("BillboardGui")
			or inst:IsA("Tool")
			or inst:IsA("ForceField")
		then
			table.insert(doomed, inst)
		end
	end
	for _, inst in doomed do
		if inst.Parent then
			inst:Destroy()
		end
	end
	for _, slot in WEAR_SLOTS do
		Wear.Remove(copy, slot)
	end
	Wear.RemoveTrail(copy)
	Marks.Live().ClassGear.Clear(copy)
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	probeCount += 1
	copy.Name = PROBE_PREFIX .. probeCount
	copy:SetAttribute(PROBE_ATTRIBUTE, true)
	if not CollectionService:HasTag(copy, RIG_TAG) then
		CollectionService:AddTag(copy, RIG_TAG)
	end
	local root = rootOf(copy)
	if root then
		root.Anchored = true
	end
	copy:PivotTo(at)
	return copy
end

-- The n-th of `count` places in a row ahead of `root`, each facing it.
local function probePlace(root: BasePart, index: number, count: number): CFrame
	local across = (index - (count + 1) / 2) * PROBE_SPACING
	return root.CFrame * CFrame.new(across, 0, -PROBE_AHEAD) * CFrame.Angles(0, math.pi, 0)
end

-- ─── Equip and Context: the marks that drive the player ───────────────────

local function field(t: any, key: string): any
	return if type(t) == "table" then t[key] else nil
end

local function equipMark(p: Player): Mark
	local deps = Marks.Live()
	local stats = deps.StatsService
	local function equipped(): string
		local profile = stats.Read(p)
		local id = if profile then profile.Equipped[OUTFIT_SLOT] else nil
		return if type(id) == "string" then id else ""
	end
	local function mirrored(): string
		local id = p:GetAttribute("Cos_" .. OUTFIT_SLOT)
		return if type(id) == "string" then id else ""
	end
	local function send(id: string | boolean)
		task.wait(EQUIP_GAP)
		deps.CosmeticService._TestEquip(p, OUTFIT_SLOT, id)
	end
	local profile = stats.Read(p)
	if not profile then
		return mark(false, false, "no profile")
	end
	if profile.Owned.Cosmetics[IDS.Unowned] == true then
		return mark(false, false, "%s is owned: t152End, then t152Begin", IDS.Unowned)
	end
	local refusals: { string } = {}
	local disconnect = deps.MatchEvents.Connect("MetaResult", function(e: { [string]: any })
		if e.player == p and e.kind == "Error" and field(e.data, "code") == NOT_OWNED then
			table.insert(refusals, tostring(field(e.data, "cosmeticId")))
		end
	end)
	local steps: { [string]: boolean } = {}
	local ok, err = pcall(function()
		send(false)
		send(IDS.Outfit)
		steps.owned = waitFor(CONFIRM_WAIT, function()
			return equipped() == IDS.Outfit and mirrored() == IDS.Outfit
		end)
		send(IDS.Unowned)
		steps.unowned = equipped() == IDS.Outfit and table.find(refusals, IDS.Unowned) ~= nil
		send(IDS.Hat)
		steps.wrongSlot = equipped() == IDS.Outfit
		send(false)
		steps.cleared = waitFor(CONFIRM_WAIT, function()
			return equipped() == "" and mirrored() == ""
		end)
		-- The control: the refused id after an Own op goes on, so ownership is what refused it.
		grant(p, { { Op = "Own", Set = "Cosmetics", Id = IDS.Unowned } })
		send(IDS.Unowned)
		steps.control = waitFor(CONFIRM_WAIT, function()
			return equipped() == IDS.Unowned
		end)
	end)
	disconnect()
	-- The Knight outfit back on for the marks after this one.
	grant(p, { { Op = "Set", Path = "Equipped." .. OUTFIT_SLOT, Value = IDS.Outfit } })
	if p.Character and inHub(p) then
		deps.CosmeticService.Dress(p, p.Character, nil)
	end
	return mark(
		ok
			and steps.owned == true
			and steps.unowned == true
			and steps.wrongSlot == true
			and steps.cleared == true,
		steps.control == true,
		"owned %s, unowned refused %s (%s), Head id refused %s, false clears %s%s | control: after Own accepted %s",
		tostring(steps.owned),
		tostring(steps.unowned),
		table.concat(refusals, ","),
		tostring(steps.wrongSlot),
		tostring(steps.cleared),
		if ok then "" else "; error " .. tostring(err),
		tostring(steps.control)
	)
end

-- ─── Context: harness matches ─────────────────────────────────────────────

local function outfitOn(character: Model?): boolean
	local info = wornInfo(character, OUTFIT_SLOT)
	return info ~= nil and info.KitKey == IDS.Outfit
end

-- "" when the rig wears exactly the class's in-match rows (a worn hat skips HatSkips), else what differs.
local function gearFaults(character: Model?, classId: string): string
	local gear = META.ClassGear :: any
	if not character or not gear then
		return "no character"
	end
	local hatOn = character:FindFirstChild(HAT_NAME) ~= nil
	local want: { [string]: string } = {}
	local n = 0
	for _, row in gear.Pieces[classId] or {} do
		if n >= math.min(gear.InMatchMaxPerRig, gear.MaxPerRig) then
			break
		end
		if not (hatOn and gear.HatSkips[row.Slot]) then
			want[row.Slot] = row.Key
			n += 1
		end
	end
	local worn: { [string]: string } = Marks.Live().ClassGear.Worn(character)
	local faults: { string } = {}
	for slot, key in want do
		if worn[slot] ~= key then
			table.insert(faults, "missing " .. key)
		end
	end
	for slot, key in worn do
		if want[slot] ~= key then
			table.insert(faults, "extra " .. slot .. "=" .. key)
		end
	end
	table.sort(faults)
	return table.concat(faults, ",")
end

local function startMatch(p: Player, mode: string): (any, string?)
	local started = api.start({ mode = mode, bots = CONTEXT_BOTS, meta = true, brains = "idle" })
	if started.ok ~= true then
		return nil, mode .. " did not start: " .. tostring(started.error)
	end
	return Marks.Live().MatchService.GetMatch(p), nil
end

local function closeMatch(match: any)
	if match and match.State ~= "Closed" then
		Marks.Live().MatchService.Close(match)
	end
end

-- A death, and the next life with `test` true; false when no new life came or it never passed.
local function respawned(p: Player, test: (Model) -> boolean): boolean
	local before = p.Character
	local humanoid = if before then before:FindFirstChildOfClass("Humanoid") else nil
	if not humanoid then
		return false
	end
	humanoid.Health = 0
	return waitFor(DEATH_WAIT, function()
		local character = p.Character
		return character ~= nil and character ~= before and alive(p) and test(character)
	end)
end

local function contextMark(p: Player): Mark
	local deps = Marks.Live()
	local profile = deps.StatsService.Read(p)
	if not profile or not p.Character then
		return mark(false, false, "no profile or character")
	end
	if
		profile.Owned.Cosmetics[IDS.Outfit] ~= true
		or profile.Owned.Classes[IDS.OutfitClass] ~= true
	then
		return mark(
			false,
			false,
			"%s or the %s class not owned: t152Begin first",
			IDS.Outfit,
			IDS.OutfitClass
		)
	end
	grant(p, {
		{ Op = "Set", Path = "Equipped." .. OUTFIT_SLOT, Value = IDS.Outfit },
		{ Op = "Set", Path = "Equipped.Head", Value = IDS.Hat },
		{ Op = "Set", Path = "Equipped.Class", Value = IDS.OtherClass },
	})
	deps.CosmeticService.Dress(p, p.Character, nil)
	local hubInfo = wornInfo(p.Character, OUTFIT_SLOT)
	local hubParts = if hubInfo then hubInfo.Parts else 0
	local hubHat = (p.Character :: Model):FindFirstChild(HAT_NAME) ~= nil
	local r: { [string]: any } = {
		hub = outfitOn(p.Character) and hubParts == OUTFIT_PARTS and hubHat,
	}
	local ok, err = pcall(function()
		-- The control first: a Bed Wars as the Brawler under the "Any" rule wears the Knight's outfit.
		Wear._SetOutfitInMatch(RULE_ANY)
		local match, why = startMatch(p, "BedWars")
		r.brawlerStart = why or "ok"
		r.control = match ~= nil
			and waitFor(SPAWN_WAIT, function()
				return outfitOn(p.Character)
			end)
		Wear._SetOutfitInMatch(nil)
		-- The real rule: after a death the Brawler's next life wears none.
		r.brawlerNone = match ~= nil
			and respawned(p, function(character: Model): boolean
				return character:FindFirstChild(HAT_NAME) ~= nil and not outfitOn(character)
			end)
		closeMatch(match)
		-- As the Knight: worn, its gear over it, no head piece under the hat; and again after a death.
		grant(p, { { Op = "Set", Path = "Equipped.Class", Value = IDS.OutfitClass } })
		match, why = startMatch(p, "BedWars")
		r.knightStart = why or "ok"
		r.knight = match ~= nil
			and waitFor(SPAWN_WAIT, function()
				return outfitOn(p.Character) and gearFaults(p.Character, IDS.OutfitClass) == ""
			end)
		r.knightGear = gearFaults(p.Character, IDS.OutfitClass)
		local character = p.Character
		r.hatOverHead = character ~= nil and character:FindFirstChild(HAT_NAME) ~= nil
		r.knightRespawn = match ~= nil
			and respawned(p, function(life: Model): boolean
				return outfitOn(life)
			end)
		closeMatch(match)
		-- A mode without classes.
		match, why = startMatch(p, "Duels")
		r.duelsStart = why or "ok"
		if match then
			task.wait(DUELS_SETTLE)
		end
		r.duelsNone = match ~= nil and alive(p) and not outfitOn(p.Character)
		closeMatch(match)
	end)
	Wear._SetOutfitInMatch(nil)
	r.backInHub = backToHub(p)
	if p.Character then
		deps.CosmeticService.Dress(p, p.Character, nil)
	end
	return mark(
		ok
			and r.hub == true
			and r.knight == true
			and r.hatOverHead == true
			and r.knightRespawn == true
			and r.brawlerNone == true
			and r.duelsNone == true
			and r.backInHub == true,
		r.control == true,
		"hub %s (parts %d, hat %s); Knight %s gear %q hat %s respawn %s; Brawler none %s; Duels none %s; hub again %s%s | control: Any worn as the Brawler %s (%s, %s, %s)",
		tostring(r.hub),
		hubParts,
		tostring(hubHat),
		tostring(r.knight),
		tostring(r.knightGear),
		tostring(r.hatOverHead),
		tostring(r.knightRespawn),
		tostring(r.brawlerNone),
		tostring(r.duelsNone),
		tostring(r.backInHub),
		if ok then "" else "; error " .. tostring(err),
		tostring(r.control),
		tostring(r.brawlerStart),
		tostring(r.knightStart),
		tostring(r.duelsStart)
	)
end

-- ─── Commands ──────────────────────────────────────────────────────────────

handlers.t152Begin = function(args)
	local p = player()
	local deps = Marks.Live()
	local profile = if p then deps.StatsService.Read(p) else nil
	if not p or not profile or not p.Character then
		return { ok = false, error = "no player character" }
	end
	if not inHub(p) then
		return { ok = false, error = "start in the hub" }
	end
	if session then
		return { ok = false, error = "a C152 session is open: t152End first" }
	end
	local stills = args.stills == true
	local wear = if stills then stillsWear(args.wear) else nil
	if stills and not wear then
		return { ok = false, error = "wear takes { Head, Cape, Outfit } ids of those slots" }
	end
	-- Decision 22 (narrowed at A5): refuse before anything changes. The chest Head row is C133's, read in the profile
	-- t152End restores, so one GRANTS owns for the session counts; Equip's id must also stay unowned in the session.
	local lockedHead = lockedChestHead(profile)
	local unowned = profile.Owned.Cosmetics[IDS.Unowned] ~= true
	if not lockedHead or not unowned then
		return {
			ok = false,
			error = "decision 22: a chest Head row and "
				.. IDS.Unowned
				.. " must be unowned before t152Begin",
			lockedHead = lockedHead,
			unowned = unowned,
		}
	end
	local snapshot = api.metaGrant({ snapshot = true })
	if snapshot.ok ~= true then
		return { ok = false, error = "snapshot: " .. tostring(snapshot.error) }
	end
	session = { stills = stills, kept = keptOf(profile) }
	table.clear(server)
	for _, id in Marks.ProbeIds do
		evidence[id] = nil
	end
	local stale = removeProbes()
	probeCount = 0
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	local built: { string } = {}
	local faults: { string } = {}
	if wear then
		local worn = api.metaGrant({ wear = wear })
		if worn.ok ~= true then
			table.insert(faults, "metaGrant wear refused")
		end
	else
		local ops: { any } = {}
		for _, id in GRANTS do
			table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
		end
		table.insert(ops, { Op = "Own", Set = "Classes", Id = GRANT_CLASS })
		for slot, id in BEGIN_WEAR do
			table.insert(ops, { Op = "Set", Path = "Equipped." .. slot, Value = id })
		end
		if not grant(p, ops) then
			table.insert(faults, "grant refused")
		end
		deps.CosmeticService.Dress(p, p.Character, nil)
		local root = rootOf(p.Character)
		for index, row in PROBES do
			local rig = if root then makeProbe(p, probePlace(root, index, #PROBES)) else nil
			if rig then
				for _, fault in dressRig(rig, row.Wear, nil, nil) do
					table.insert(faults, rig.Name .. " " .. fault)
				end
				rig.Parent = workspace
				probes[row.Role] = rig
				table.insert(built, rig.Name .. " " .. row.Role)
			else
				table.insert(faults, row.Role .. " probe not cloned")
			end
		end
	end
	markBaseline()
	-- In the session only Equip's id has to stay unowned: the chest Head row may now be one of GRANTS.
	local after = deps.StatsService.Read(p)
	local stillUnowned = after ~= nil and after.Owned.Cosmetics[IDS.Unowned] ~= true
	local ok = #faults == 0 and stillUnowned
	return {
		ok = ok,
		-- From the snapshot on, the session is open: a begin that failed here is undone by t152End.
		error = if ok then nil else "t152Begin changed the profile: run t152End to restore it",
		unowned = stillUnowned,
		stills = stills,
		snapshot = snapshot,
		granted = if stills then {} else GRANTS,
		class = if stills then nil else GRANT_CLASS,
		wear = wear or BEGIN_WEAR,
		probes = built,
		staleProbesRemoved = stale,
		lockedHead = lockedHead, -- C133's chest Head row: unowned again once t152End restores the profile
		faults = faults,
	}
end

local function loadMatch(p: Player): { [string]: any }
	local deps = Marks.Live()
	local profile = deps.StatsService.Read(p)
	if not profile then
		return { ok = false, error = "no profile" }
	end
	-- The player's class as LoadoutService picks it (Equipped.Class when owned, else the default), in its outfit.
	local classId = profile.Equipped.Class
	if not CLASSES.Rows[classId] or profile.Owned.Classes[classId] ~= true then
		classId = META.Profile.DefaultClass
	end
	local own = outfitFor(classId)
	if own then
		grant(p, { { Op = "Set", Path = "Equipped.Outfit", Value = own } })
	end
	local started = api.start({ mode = "BedWars", bots = MATCH_BOTS, meta = true, brains = "idle" })
	if started.ok ~= true then
		return { ok = false, error = "Bed Wars did not start: " .. tostring(started.error) }
	end
	local match = deps.MatchService.GetMatch(p)
	if not match then
		return { ok = false, error = "no match" }
	end
	local others: { string } = {}
	for _, id in CLASSES.Order do
		if id ~= classId then
			table.insert(others, id)
		end
	end
	local hats, capes = wearPool("Head", TANK.Head), wearPool("Cape", TANK.Cape)
	local function lookFor(index: number, id: string): { [string]: string }
		local wear: { [string]: string } = {}
		local outfit = outfitFor(id)
		if outfit then
			wear.Outfit = outfit
		end
		if id == TANK.Class then
			wear.Head, wear.Cape = TANK.Head, TANK.Cape
		else
			if #hats > 0 then
				wear.Head = hats[(index - 1) % #hats + 1]
			end
			if #capes > 0 then
				wear.Cape = capes[(index - 1) % #capes + 1]
			end
		end
		return wear
	end
	local bots: { any } = {}
	for _, member in match.Players do
		if deps.Participant.IsBot(member) then
			table.insert(bots, member)
		end
	end
	waitFor(SPAWN_WAIT, function(): boolean
		for _, bot in bots do
			if not deps.Participant.Character(bot) then
				return false
			end
		end
		return true
	end)
	local rigs: { { [string]: any } } = {}
	local allDressed = true
	for index, id in others do
		local wear = lookFor(index, id)
		local context: Wear.Options = { Context = "Match", ClassId = id }
		local bot = bots[index]
		local rig: Model? = nil
		if bot then
			rig = deps.Participant.Character(bot)
		else
			-- More classes than the start's bots: a probe rig in the arena beside the player.
			local root = rootOf(p.Character)
			rig = if root
				then makeProbe(p, probePlace(root, index - #bots, #others - #bots))
				else nil
		end
		local faults = if rig then dressRig(rig, wear, id, context) else { "no rig" }
		if rig and not bot then
			rig.Parent = workspace
			probes["Match_" .. id] = rig
		end
		allDressed = allDressed and #faults == 0
		table.insert(rigs, {
			rig = if rig then rig.Name else nil,
			bot = bot ~= nil,
			class = id,
			wear = wear,
			faults = faults,
		})
	end
	markBaseline()
	return {
		ok = allDressed,
		matchId = match.Id,
		player = { class = classId, outfit = own },
		rigs = rigs,
	}
end

handlers.t152Load = function(args)
	local scene = args.scene
	if type(scene) ~= "string" or not SCENES[scene] then
		return { ok = false, error = "scene: Room, Match or Cutscene" }
	end
	local p = player()
	if not p or not p.Character then
		return { ok = false, error = "no player character" }
	end
	if not session then
		return { ok = false, error = "t152Begin first" }
	end
	if scene == "Match" then
		return loadMatch(p)
	end
	local hub = backToHub(p)
	if p.Character then
		Marks.Live().CosmeticService.Dress(p, p.Character, nil)
	end
	markBaseline()
	if scene == "Room" then
		return {
			ok = hub,
			scene = scene,
			client = 'open the Locker room; Controllers.Wardrobe._Act("Chip", slot) through every Head, Cape and '
				.. 'Outfit chip and _Act("Card", id) through its cards',
		}
	end
	local row = COS.Rows[IDS.Cape]
	return {
		ok = hub and row ~= nil,
		scene = scene,
		client = if row then { "Hold", CUTSCENE_CHEST, row.Rarity, false, IDS.Cape } else nil,
		inChest = row ~= nil and table.find(row.Crates or {}, CUTSCENE_CHEST) ~= nil,
		release = { "Release" },
	}
end

handlers.t152Server = function()
	local p = player()
	if not p or not p.Character then
		return { ok = false, error = "no player character" }
	end
	if not inHub(p) then
		return { ok = false, error = "start in the hub" }
	end
	local open = session
	if not open or open.stills then
		return { ok = false, error = "t152Begin (not stills) first" }
	end
	server.Final = Marks.Safe("Final", Marks.Final)
	server.Leftovers = Marks.Safe("Leftovers", Marks.Leftovers)
	server.Schema = Marks.Safe("Schema", Marks.Schema)
	server.Hinge = Marks.Safe("Hinge", function(): Mark
		return Marks.HingeServer(p)
	end)
	server.Mythic = Marks.Safe("Mythic", function(): Mark
		return Marks.MythicServer(probes)
	end)
	server.Equip = Marks.Safe("Equip", function(): Mark
		return equipMark(p)
	end)
	server.Context = Marks.Safe("Context", function(): Mark
		return contextMark(p)
	end)
	markBaseline()
	local results: { [string]: { pass: boolean, controlFailed: boolean, pending: boolean? } } = {}
	for name, m in server do
		results[name] = { pass = m.pass, controlFailed = m.controlFailed, pending = m.pending }
	end
	return { ok = true, server = results }
end

local function notRun(name: string): Mark
	return { pass = false, controlFailed = false, evidence = name .. ": t152Server not run" }
end

local function allMarks(): { [string]: Mark }
	return {
		Final = server.Final or notRun("Final"),
		Hinge = Marks.Join(Marks.Client("C152Hinge"), server.Hinge, true),
		Mythic = Marks.Join(Marks.Client("C152Mythic"), server.Mythic, false),
		Hair = Marks.Client("C152Hair"),
		Context = server.Context or notRun("Context"),
		Equip = server.Equip or notRun("Equip"),
		Schema = server.Schema or notRun("Schema"),
		Cards = Marks.Client("C152Cards"),
		Cull = Marks.Client("C152Cull"),
		Leftovers = server.Leftovers or notRun("Leftovers"),
	}
end

-- Marks passed, controls that failed, marks pending (each counted in neither), and every mark.
local function tally(): (number, number, number, { [string]: Mark })
	local all = allMarks()
	local passed, controls, pending = 0, 0, 0
	for _, name in Marks.Names do
		local m = all[name]
		if m.pending then
			pending += 1
		else
			if m.controlFailed then
				controls += 1
			end
			if m.pass and m.controlFailed then
				passed += 1
			end
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, passed)
	return passed, controls, pending, all
end

handlers.t152Tally = function()
	local n, controls, pending, all = tally()
	return {
		ok = true,
		marks = n,
		of = #Marks.Names,
		controls = controls,
		pending = pending,
		results = all,
	}
end

handlers.t152End = function()
	local p = player()
	local deps = Marks.Live()
	Wear._SetOutfitInMatch(nil)
	local hub = if p then backToHub(p) else false
	local removed = removeProbes()
	local left = #probeInstances()
	local restore = api.metaGrant({ restore = true })
	local profile = if p then deps.StatsService.Read(p) else nil
	local open = session
	local differences: { string } = {}
	if open and profile then
		differences = keptFaults(open.kept, profile)
	elseif open then
		differences = { "no profile" }
	end
	local restored = restore.ok == true and open ~= nil and #differences == 0
	if restored then
		session = nil
	end
	-- No session in this server (a play session stopped mid-C152): the snapshot kept in the Studio store went back.
	local recovered = open == nil and restore.ok == true
	-- C133's locked try-on needs a chest Head row the restored profile leaves unowned.
	local lockedHead = if profile then lockedChestHead(profile) else nil
	local n = tally()
	markBaseline()
	return {
		ok = (restored or recovered) and left == 0,
		restored = restored,
		recovered = recovered,
		note = if recovered then "session lost; snapshot restored" else nil,
		restore = if restore.ok == true then "ok" else tostring(restore.error),
		lockedHead = lockedHead,
		chestHeadLocked = lockedHead ~= nil,
		differences = differences,
		removed = removed,
		probes = left,
		hub = hub,
		marks = n,
	}
end

local function c152(): Check
	local n, controls, pending, all = tally()
	local parts: { string } = {}
	for _, name in Marks.Names do
		local m = all[name]
		table.insert(
			parts,
			name
				.. "="
				.. (
					if m.pending
						then "PENDING " .. m.evidence
						elseif m.pass and m.controlFailed then "pass"
						else "FAIL " .. m.evidence
				)
		)
	end
	return {
		pass = n == #Marks.Names,
		evidence = string.format(
			"WearMarks %d of %d; controls=%d/%d failed as expected; pending %d; ",
			n,
			#Marks.Names,
			controls,
			#Marks.Names,
			pending
		) .. table.concat(parts, " | "),
	}
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

function WearHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"WearHarness runs in Studio only"
	)
	evidence = deps.Evidence
	markBaseline = deps.Mark
	if not Theme.KitArt.Enabled then
		return -- C152 reads the switch on; c114Kit (KitArtHarness) reads it off
	end
	local checks: { [string]: (any) -> Check } = {
		[CHECK_ID] = function(): Check
			local ok, r = pcall(c152)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
	}
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	api = BotHarness.Extend({ checkIds = { CHECK_ID }, checks = checks, handlers = handlers })
	Marks.Bind({ Evidence = evidence })
end

return WearHarness
