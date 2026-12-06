--!strict
--[[
	FeelHarness (Studio only)
	=========================
	C153, R2-S10-FEEL: the wardrobe's feel (roblox-architect-wardrobe-feel.md, Harness and Checks), added to BotHarness
	the way WearHarness adds C152. Loaded by MetaHarness. With Theme.Wardrobe and Theme.KitArt on it adds C153: seven
	marks, each running its control first, and ServerStorage.VoxelTest's FeelMarks counts those passed (a mark passes
	only when its control failed and its real path passed). With either off nothing is added.
	Commands:
	  t153Begin   from the hub. Refuses, changing nothing, unless a chest Head row other than Head_Beanie is unowned
	              (G1's rule); its answer's locked is the first such row, the one C153 Played taps. Then metaGrant
	              { snapshot = true }, StatsService._Test.Grant of Head_Beanie, and metaGrant's wear (no ownership):
	              Cape_Starfall on the town character and no hat, so Played's Wear has something to do
	  t153End     metaGrant { restore = true }, then the restored Owned and Equipped compared with t153Begin's copy. In a
	              new server (a play session stopped mid-C153) only the snapshot kept in the Studio store goes back
	  check C153  FeelMarks 7 of 7. Choice runs here: WardrobeRules' sounds and sparkle for the fixture rows, and
	              ValidateRows and Wear.Validate at 0 problems; control _SetWearMaterial({}) and a fixture theme whose
	              cape unrolls too slowly. The other six are judged from clientEvidence: Rows and Flap
	              (Controllers.AudioProbe C153Rows, C153Flap), Played, Sparkle and Motion (Controllers.WardrobeProbe
	              C153Played, C153Sparkle, C153Motion) and Stands (Controllers.CutsceneProbe C153Stands). Played's server
	              half: Cos_Head is Head_Beanie, and the probe tapped the locked row t153Begin named
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local WardrobeRules = require(Shared:WaitForChild("WardrobeRules"))
local Wear = require(Shared:WaitForChild("Wear"))

-- Found, never waited for: a missing module fails MetaHarness's pcall at once instead of holding its Init.
local marksModule = script.Parent:FindFirstChild("WearHarnessMarks")
assert(
	marksModule and marksModule:IsA("ModuleScript"),
	"FeelHarness needs VoxelTest.WearHarnessMarks"
)
local Marks = require(marksModule :: ModuleScript) :: any

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type Kept = {
	cosmetics: { [string]: boolean },
	classes: { [string]: boolean },
	equipped: { [string]: string },
}
type Session = { kept: Kept, locked: string }

local META = Config.Meta
local COS = META.Cosmetics
local CHECK_ID = "C153"
local MARK_ATTRIBUTE = "FeelMarks" -- on ServerStorage.VoxelTest: the C153 marks passed
local BEANIE = "Head_Beanie"
local STARFALL = "Cape_Starfall"
local MARK_NAMES = { "Rows", "Choice", "Played", "Sparkle", "Motion", "Stands", "Flap" }
-- The client readings, the probe that answers each, and the mark it is.
local CLIENT_MARKS: { [string]: { Id: string, Probe: string } } = {
	Rows = { Id = "C153Rows", Probe = "AudioProbe" },
	Played = { Id = "C153Played", Probe = "WardrobeProbe" },
	Sparkle = { Id = "C153Sparkle", Probe = "WardrobeProbe" },
	Motion = { Id = "C153Motion", Probe = "WardrobeProbe" },
	Stands = { Id = "C153Stands", Probe = "CutsceneProbe" },
	Flap = { Id = "C153Flap", Probe = "AudioProbe" },
}
-- Choice's fixtures (the architecture's Checks): what WardrobeRules must answer for these rows.
local CHOICE_TRY_ON: { [string]: { string } } = {
	Head_Beanie = { "WearCloth" },
	Head_Crown = { "WearMetal", "WearRare" },
	Head_FlameHalo = { "WearMetal", "WearRare" },
	Cape_Starfall = { "WearCloth", "WearRare" },
	Outfit_Knight_SquiresGambeson = { "WearCloth", "WearRare" },
	Outfit_Tank_BulwarkBrigandine = { "WearMetal", "WearRare" },
	Title_Rookie = { "TryOn" },
}
local CHOICE_WEAR: { [string]: { string } } = {
	Head_Beanie = { "Equip", "Wear", "WearCloth" },
	Title_Rookie = { "Equip", "Wear" },
}
type SparkleWant = { Kind: string, Count: number, LowEndCount: number, Colors: string? }
local CHOICE_SPARKLE: { [string]: SparkleWant } = {
	Head_Beanie = { Kind = "Room", Count = 12, LowEndCount = 6, Colors = nil },
	Cape_Phoenix = { Kind = "Wear", Count = 12, LowEndCount = 6, Colors = "FFB02E,FFB02E" },
	Head_StargazerHat = { Kind = "Wear", Count = 10, LowEndCount = 5, Colors = "C07BFF,C07BFF" },
	Cape_Void = { Kind = "Wear", Count = 14, LowEndCount = 7, Colors = "Mythic" },
}
local CONTROL_CROWN = "Head_Crown"
local CONTROL_CROWN_SOUNDS = { "WearCloth", "WearRare" } -- Head_Crown with no metal rows
local CONTROL_ROW_GAP = 0.2 -- a cape row gap that makes the unroll longer than Motion.MaxSeconds

local FeelHarness = {}

local evidence: { [string]: any } = {}
local markBaseline: () -> () = function() end
local api: { [string]: Handler } = {}
local handlers: { [string]: Handler } = {}
local session: Session? = nil

local mark = Marks.Mark
local brief = Marks.Brief
local grant = Marks.Grant

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function player(): Player?
	return Players:GetPlayers()[1]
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

-- What differs between t153Begin's copy and the profile now (owned both ways, every Equipped slot).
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

-- G1's rule: a chest Head row this player does not own, other than the Beanie that t153Begin grants.
local function lockedHead(profile: any): string?
	for _, row in COS.List do
		if
			row.Slot == "Head"
			and not row.Free
			and not row.ProductOnly
			and #(row.Crates or {}) > 0
			and row.Id ~= BEANIE
			and profile.Owned.Cosmetics[row.Id] ~= true
		then
			return row.Id
		end
	end
	return nil
end

local function sameList(a: { string }, b: { string }): boolean
	if #a ~= #b then
		return false
	end
	for index, value in a do
		if b[index] ~= value then
			return false
		end
	end
	return true
end

local function colorsText(colors: ColorSequence?): string?
	if not colors then
		return nil
	end
	local hexes: { string } = {}
	for _, key in colors.Keypoints do
		table.insert(hexes, string.upper(key.Value:ToHex()))
	end
	return table.concat(hexes, ",")
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out: { [any]: any } = {}
	for key, child in value do
		out[key] = deepCopy(child)
	end
	return out
end

-- ─── Marks ─────────────────────────────────────────────────────────────────

-- Choice, on the server: WardrobeRules is pure and shared, so its answers here are the room's.
local function choiceMark(): Mark
	-- The controls: a Crown with no metal rows, and a cape that unrolls too slowly, must both be wrong.
	WardrobeRules._SetWearMaterial({})
	local crown = WardrobeRules.TryOnSounds(COS.Rows[CONTROL_CROWN])
	WardrobeRules._SetWearMaterial(nil)
	local slowTheme = deepCopy(Theme.Wardrobe)
	slowTheme.WearFeel.Motion.Cape.RowGapSeconds = CONTROL_ROW_GAP
	local slow = WardrobeRules.ValidateRows(slowTheme)
	local controlFailed = sameList(crown, CONTROL_CROWN_SOUNDS) and #slow >= 1
	local fails: { string } = {}
	for id, want in CHOICE_TRY_ON do
		local got = WardrobeRules.TryOnSounds(COS.Rows[id])
		if not sameList(got, want) then
			table.insert(fails, "TryOn " .. id .. " " .. table.concat(got, "+"))
		end
	end
	for id, want in CHOICE_WEAR do
		local got = WardrobeRules.WearSounds(COS.Rows[id])
		if not sameList(got, want) then
			table.insert(fails, "Wear " .. id .. " " .. table.concat(got, "+"))
		end
	end
	local mythic = colorsText(Theme.RarityGradients.Mythic)
	for id, want in CHOICE_SPARKLE do
		local got = WardrobeRules.SparkleFor(COS.Rows[id])
		local colors = colorsText(got.Colors)
		local wantColors = if want.Colors == "Mythic" then mythic else want.Colors
		if
			got.Kind ~= want.Kind
			or got.Count ~= want.Count
			or got.LowEndCount ~= want.LowEndCount
			or colors ~= wantColors
		then
			table.insert(
				fails,
				string.format(
					"Sparkle %s %s %d/%d %s",
					id,
					got.Kind,
					got.Count,
					got.LowEndCount,
					tostring(colors)
				)
			)
		end
	end
	local rows = WardrobeRules.ValidateRows()
	local wear = Wear.Validate()
	for _, problem in rows do
		table.insert(fails, "ValidateRows: " .. problem)
	end
	for _, problem in wear do
		table.insert(fails, "Wear.Validate: " .. problem)
	end
	return mark(
		#fails == 0,
		controlFailed,
		"Choice %s | control crown=%s slowProblems=%d",
		if #fails == 0 then "fixtures equal; 0 problems" else Marks.FailList(fails),
		table.concat(crown, "+"),
		#slow
	)
end

local function clientMark(name: string): Mark
	local row = CLIENT_MARKS[name]
	local e = evidence[row.Id]
	if type(e) ~= "table" then
		return mark(
			false,
			false,
			"no %s evidence: run %s.Run:Invoke(%q), then clientEvidence",
			row.Id,
			row.Probe,
			row.Id
		)
	end
	local control = if type(e.control) == "table" then e.control else {}
	return mark(
		e.ok == true,
		control.failed == true,
		"%s ok=%s%s real=%s | control %s",
		row.Id,
		tostring(e.ok),
		if e.why then " why=" .. tostring(e.why) else "",
		brief(e.real),
		brief(control)
	)
end

-- Played's server half: the Beanie the probe's Wear put on is on the server, and the probe tapped t153Begin's row.
local function playedMark(): Mark
	local client = clientMark("Played")
	local p = player()
	local open = session
	local e = evidence[CLIENT_MARKS.Played.Id]
	local cosHead = if p then p:GetAttribute("Cos_Head") else nil
	local lockedSame = open ~= nil and type(e) == "table" and e.locked == open.locked
	return {
		pass = client.pass and cosHead == BEANIE and lockedSame,
		controlFailed = client.controlFailed,
		evidence = string.format(
			"server Cos_Head=%s locked=%s (t153Begin %s) | %s",
			tostring(cosHead),
			tostring(type(e) == "table" and e.locked or nil),
			tostring(open and open.locked),
			client.evidence
		),
	}
end

local function allMarks(): { [string]: Mark }
	local all: { [string]: Mark } = {}
	for name in CLIENT_MARKS do
		all[name] = Marks.Safe(name, function(): Mark
			return clientMark(name)
		end)
	end
	all.Played = Marks.Safe("Played", playedMark)
	all.Choice = Marks.Safe("Choice", choiceMark)
	return all
end

-- Marks passed, controls that failed, and every mark.
local function tally(): (number, number, { [string]: Mark })
	local all = allMarks()
	local passed, controls = 0, 0
	for _, name in MARK_NAMES do
		local m = all[name]
		if m.controlFailed then
			controls += 1
		end
		if m.pass and m.controlFailed then
			passed += 1
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, passed)
	return passed, controls, all
end

-- ─── Commands ──────────────────────────────────────────────────────────────

handlers.t153Begin = function(): { [string]: any }
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	if session then
		return { ok = false, error = "a C153 session is open: run t153End first" }
	end
	if not Marks.InHub(p) or not Marks.Alive(p) then
		return { ok = false, error = "t153Begin runs from the hub, with a live character" }
	end
	local deps = Marks.Live()
	local profile = deps.StatsService.Read(p)
	if not profile then
		return { ok = false, error = "no profile" }
	end
	-- G1's rule, before anything changes.
	local locked = lockedHead(profile)
	if not locked then
		return {
			ok = false,
			error = "G1: a chest Head row other than "
				.. BEANIE
				.. " must be unowned before t153Begin",
		}
	end
	local snapshot = api.metaGrant({ snapshot = true })
	if snapshot.ok ~= true then
		return { ok = false, error = "snapshot: " .. tostring(snapshot.error) }
	end
	session = { kept = keptOf(profile), locked = locked }
	for _, row in CLIENT_MARKS do
		evidence[row.Id] = nil
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	local faults: { string } = {}
	if not grant(p, { { Op = "Own", Set = "Cosmetics", Id = BEANIE } }) then
		table.insert(faults, "grant refused")
	end
	local wear = { Cape = STARFALL, Head = "" }
	local worn = api.metaGrant({ wear = wear })
	if worn.ok ~= true then
		table.insert(faults, "metaGrant wear refused")
	end
	markBaseline()
	local ok = #faults == 0
	return {
		ok = ok,
		-- From the snapshot on, the session is open: a begin that failed here is undone by t153End.
		error = if ok then nil else "t153Begin changed the profile: run t153End to restore it",
		locked = locked,
		granted = { BEANIE },
		wear = wear,
		snapshot = snapshot,
		faults = faults,
	}
end

handlers.t153End = function(): { [string]: any }
	local p = player()
	local deps = Marks.Live()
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
	-- No session in this server (a play session stopped mid-C153): the snapshot kept in the Studio store went back.
	local recovered = open == nil and restore.ok == true
	local n = tally()
	markBaseline()
	return {
		ok = restored or recovered,
		restored = restored,
		recovered = recovered,
		note = if recovered then "session lost; snapshot restored" else nil,
		restore = if restore.ok == true then "ok" else tostring(restore.error),
		differences = differences,
		marks = n,
	}
end

local function c153(): Check
	local n, controls, all = tally()
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = all[name]
		table.insert(
			parts,
			name .. "=" .. (if m.pass and m.controlFailed then "pass" else "FAIL " .. m.evidence)
		)
	end
	return {
		pass = n == #MARK_NAMES,
		evidence = string.format(
			"FeelMarks %d of %d; controls=%d/%d failed as expected; ",
			n,
			#MARK_NAMES,
			controls,
			#MARK_NAMES
		) .. table.concat(parts, " | "),
	}
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

function FeelHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"FeelHarness runs in Studio only"
	)
	evidence = deps.Evidence
	markBaseline = deps.Mark
	if not (Theme.Wardrobe.Enabled and Theme.KitArt.Enabled) then
		return -- C153 reads the room and kit art on; with either off there is nothing to feel
	end
	local checks: { [string]: (any) -> Check } = {
		[CHECK_ID] = function(): Check
			local ok, r = pcall(c153)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
	}
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	api = BotHarness.Extend({ checkIds = { CHECK_ID }, checks = checks, handlers = handlers })
end

return FeelHarness
