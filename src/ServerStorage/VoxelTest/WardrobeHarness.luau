--!strict
--[[
	WardrobeHarness (Studio only)
	=============================
	C133 part 1, the dressing room (architecture-wardrobe.md, Checks), added to BotHarness the way KitArtHarness adds
	C130. Loaded by MetaHarness with Theme.Wardrobe on or off. With it on it adds C133: thirteen marks, each running
	its control inside the mark, and a mark passes only when its control failed and its real path passed.
	ServerStorage.VoxelTest's WardrobeMarks counts them. With it off only c114Wardrobe exists.
	  Rows      WardrobeRules.ValidateRows() and Wear.Validate() find nothing. Control: a rows copy with Head in two
	            groups and a 70 degree Fov has at least 2 problems
	  Shots     every chip shown (rows as shipped and under DevSale) at Desk (Side), Phone844 and Phone772 (Collapsed
	            on its Box or PhoneBox, Expanded on its Detail, Follow at lap angle 0): SolveShot fits, all 8 corners
	            project inside the free rect less its Margin, Fov in [FovMin, FovMax], the camera inside
	            Room.CameraBox; the collapsed phone Frame shot reads BoardRowPx >= MinRowPx. Control: the Head row at
	            Margin 0 in the Phone772 Expanded strip, its box twice as tall: a corner outside. PH-2: Phone844 and
	            Phone772 take Theme.Wardrobe.Layout.PhoneMode; with PhoneSide each is one frame (no sheet), every row
	            through WardrobeRules.ShotRow, and Phone772Sheet keeps the rollback sheet's Collapsed, Expanded and
	            Follow cases (and the control's strip)
	  Sources   ClassKits on fixture views (A1, A2, A4, decision 4): as shipped (since K3b every Class Kit is on
	            sale on Gems and the Champion Bundle is on sale) a non-owner sees exactly the 16 Class Kit rows and
	            a Champion-eligible one (Level 10) the 2 Champion rows too; under DevSale every Class Kit row shows
	            (8 outfits, "Comes with the <Class> Kit", and 8 titles) and the bundle and Starter rows do not; the
	            Champion rule on Level 9 / 10, Starter and Purchased views; an owner sees every row; PerItem == Odds
	            / #CrateService.Pool for every row and chest; the action bar's one-chest, two-chest, Shop and Index
	            cases. Control: the K3a expectation (as shipped no product-only row shows) is refused on the 16 Kit
	            rows, the Release1 rule under DevSale shows 0 outfits and SourceAlways as shipped shows every sourced
	            row (the 2 Champion rows a Level 1 view is not offered among them); each differs from A1
	  OffPath   client C133Off (today's Locker with the room switched off; control: the room on differs in >= 5)
	  Open      client C133Open (control NoCut)
	  Turn      client C133Turn (control CameraTurns)
	  TryOn     client C133TryOn (control TryOnEquips) and here: 0 Locker_Equip events and 0 Cos_* changes in its
	            window, at least 1 event in its control window
	  KitOnly   client C133KitOnly (control: a renamed Head_Beanie template) and here: its reading tried at least one
	            Head, one Cape and one Outfit row (Slice 10)
	  Parity    client C133Parity (control: a scratch rig's lower cape joint) and here: Wear.Worn of the town
	            character equals the clone's for Head, Cape and Outfit, a cape's Hinges and a hat's Spin included
	            (Slice 10), NameTag.Describe equals the clone's (Enabled aside), the scratch cape differs, and the
	            on-path tag equals the off-path tag on every property
	  Wear      client C133Wear (control WearAllUnpaced) and here: the paced Wear all's window holds 2 events at
	            least the Locker_Equip gap apart
	  Trail     client C133Trail (control LapInPlace)
	  Close     client C133Close (control KeepStage) after t133Exits drove its three exits
	  Phone     client C133Phone (control TouchOn) and ui/99's room block (ServerStorage.VoxelTest attribute
	            WardrobeUi99, written by its last Edit run, with its 200 px sheet control)
	Commands: t133Begin, t133Exits, t133Server, t133Tally, t133End, check C133, and with the switch on or off
	c114Wardrobe. Client readings arrive as clientEvidence from Controllers.WardrobeProbe.Run:Invoke(id). Nothing is
	written to the profile except the rows t133Begin grants (they stay owned, as C40's) and the Equipped slots it
	clears; t133End puts every Meta.Slots slot back. WardrobeHarness.PureMarks() runs Rows, Shots and Sources for an
	Edit-mode check (Sources on WardrobeRules.Pool there, CrateService.Pool in play).
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassKits = require(Shared:WaitForChild("ClassKits"))
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local NameTag = require(Shared:WaitForChild("NameTag"))
local Theme = require(Shared:WaitForChild("Theme"))
local WardrobeRules = require(Shared:WaitForChild("WardrobeRules"))
local Wear = require(Shared:WaitForChild("Wear"))

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type LogEntry = { t: number, slot: string, id: string }
type Fixture = { Name: string, Viewport: Vector2, Origin: Vector2, Content: Vector2, Mode: string }

local META = Config.Meta
local COS = META.Cosmetics
local ROOM = Theme.Wardrobe
local COPY = META.Wardrobe.Copy
local KITS = META.ClassKits
local MARK_ATTRIBUTE = "WardrobeMarks" -- on ServerStorage.VoxelTest: the C133 marks passed
local UI99_ATTRIBUTE = "WardrobeUi99" -- on ServerStorage.VoxelTest: ui/99's room block, JSON
local MARK_NAMES = {
	"Rows",
	"Shots",
	"Sources",
	"OffPath",
	"Open",
	"Turn",
	"TryOn",
	"KitOnly",
	"Parity",
	"Wear",
	"Trail",
	"Close",
	"Phone",
}
local PROBE_IDS = {
	"C133Off",
	"C133Open",
	"C133Turn",
	"C133TryOn",
	"C133KitOnly",
	"C133Parity",
	"C133Wear",
	"C133Trail",
	"C133Phone",
	"C133CloseArm",
	"C133Close",
	"State",
}
local EXIT_ATTRIBUTE, EXIT_KEY = "C133Exit", "Q" -- WardrobeProbe's C133CloseArm watches it
local REAL_HAT, REAL_CAPE, REAL_TITLE = "Head_Beanie", "Cape_Red", "Title_Rookie"
local LOCKED_HAT = "Head_Crown"
local GRANT_SLOTS = { "Frame", "KillMessage", "DropTrail" } -- one row each, the first a chest can drop
local CLEARED_SLOTS = { "Head", "Cape", "Title", "DropTrail" }
-- What the clone's worn pieces and tag show (Outfit since Slice 10).
local PARITY_SLOTS = { "Head", "Cape", "NameColor", "Title", "Outfit" }
local PARITY_WORN = { "Head", "Cape", "Outfit" } -- the Wear.Worn slots Parity compares
local KIT_ONLY_SLOTS = { "Head", "Cape", "Outfit" } -- KitOnly's reading tries at least one row of each
-- PH-2: the phone fixtures' layout, Theme.Wardrobe.Layout.PhoneMode ("PhoneSide" or "Sheet"; no row is the sheet).
local PHONE_MODE = if (ROOM.Layout :: any).PhoneMode == "PhoneSide" then "PhoneSide" else "Sheet"
local FIXTURES: { Fixture } = { -- the Shots mark's screens (content under the 58 px top bar)
	{
		Name = "Desk",
		Viewport = Vector2.new(1920, 1080),
		Origin = Vector2.new(0, 58),
		Content = Vector2.new(1920, 1022),
		Mode = "Side",
	},
	{
		Name = "Phone844",
		Viewport = Vector2.new(844, 390),
		Origin = Vector2.new(0, 58),
		Content = Vector2.new(844, 332),
		Mode = PHONE_MODE,
	},
	{
		Name = "Phone772",
		Viewport = Vector2.new(844, 390),
		Origin = Vector2.new(36, 58),
		Content = Vector2.new(772, 332),
		Mode = PHONE_MODE,
	},
}
if PHONE_MODE ~= "Sheet" then
	-- The rollback sheet (PhoneMode "Sheet") at Aiden's size, so its Collapsed, Expanded and Follow cases still run.
	table.insert(FIXTURES, {
		Name = "Phone772Sheet",
		Viewport = Vector2.new(844, 390),
		Origin = Vector2.new(36, 58),
		Content = Vector2.new(772, 332),
		Mode = "Sheet",
	})
end
local SHEET_FIXTURE = FIXTURES[#FIXTURES] -- Phone772 on the sheet (Phone772Sheet with PhoneSide): Shots' control
local SHEETS = { "Collapsed", "Expanded" }
local CONTROL_FOV = 70 -- Rows' control: outside the camera's range
local CONTROL_PROBLEMS_MIN = 2
local CONTROL_TALL = Vector3.new(1, 2, 1) -- Shots' control box: twice as tall
local A1_DEV_SALE_SHOWN = 16 -- decision 4: the 8 outfits and the 8 kit titles (as shipped too, since K3b)
local A2_CHAMPION_ROWS = 2 -- Bundle_Champion's Hat and Cape: shown as shipped to an eligible view (A2)
local OFFPATH_DIFFERENCES_MIN = 5
local LAP_CONTROL_MAX = 1
local EXITS_DRIVEN = 3 -- Q, a Bed Wars start and stop, a reset (the CloseButton is the probe's own)
local EPSILON = 0.001
-- Parity's offsets: the clone stands at Theme.Wardrobe.StagePosition (y 5000), where a float32 position is
-- quantized to 2^-11 (about 0.0005) stud, so an offset read from two world CFrames carries up to about 0.001 of
-- error (measured: the beanie's Handle Y 0.751 on the clone, 0.750 in town). The control's gap is 0.1.
local PARITY_EPSILON = 0.002
local FOLLOW_SAMPLES = 8 -- lap angles at which the Shots mark checks the Follow camera
local FOLLOW_CENTRE_PX = 1 -- the Follow box's centre stays this close to the free rect's centre
local GAP_SLACK = 0.01
local POLL_SECONDS = 0.1
local EXIT_SETTLE = 4 -- a close, the probe's reopen and its cut
local MATCH_SETTLE = 1
local HUB_WAIT = 20
local RESPAWN_WAIT = 20
local BRIEF_MAX = 300
local FAIL_LIST_MAX = 8

local WardrobeHarness = {}

local evidence: { [string]: any } = {}
local markBaseline: () -> () = function() end
local api: { [string]: Handler } = {}
local handlers: { [string]: Handler } = {}
local marks: { [string]: Mark } = {}
local halves: { [string]: Mark } = {}
local equipLog: { LogEntry } = {}
local cosLog: { LogEntry } = {}
local watchers: { RBXScriptConnection } = {}
local saved: { [string]: string }? = nil
local exitsDriven = 0
local liveDeps: any = nil

-- The services a play session needs, required on first use so PureMarks can run in Edit on Shared alone.
local function live(): any
	if not liveDeps then
		local services = ServerScriptService:WaitForChild("Server"):WaitForChild("Services")
		liveDeps = {
			CosmeticService = require(services:WaitForChild("CosmeticService")),
			CrateService = require(services:WaitForChild("CrateService")),
			StatsService = require(services:WaitForChild("StatsService")),
			Net = require(Shared:WaitForChild("Net")),
		}
	end
	return liveDeps
end

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function player(): Player?
	return Players:GetPlayers()[1]
end

local function failList(fails: { string }): string
	local shown = table.move(fails, 1, math.min(#fails, FAIL_LIST_MAX), 1, {})
	return table.concat(shown, "; ")
		.. if #fails > FAIL_LIST_MAX then string.format(" (+%d)", #fails - FAIL_LIST_MAX) else ""
end

local function brief(value: any): string
	local ok, json = pcall(HttpService.JSONEncode, HttpService, value)
	local text = if ok then json else tostring(value)
	return if #text > BRIEF_MAX then string.sub(text, 1, BRIEF_MAX) .. "..." else text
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

local function mark(pass: boolean, controlFailed: boolean, fmt: string, ...: any): Mark
	return { pass = pass, controlFailed = controlFailed, evidence = string.format(fmt, ...) }
end

local function safeMark(name: string, fn: () -> Mark): Mark
	local ok, result = pcall(fn)
	if ok then
		return result
	end
	return { pass = false, controlFailed = false, evidence = name .. " error: " .. tostring(result) }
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

local function clientReading(id: string): any
	local e = evidence[id]
	return if type(e) == "table" then e else nil
end

local function field(t: any, key: string): any
	return if type(t) == "table" then t[key] else nil
end

local function nonOwner(): { [string]: any }
	return { Owned = { Cosmetics = {}, Classes = {} }, Equipped = {}, Level = 1 }
end

local function inHub(p: Player): boolean
	return p:GetAttribute("Mode") == nil
end

-- ─── Rows ──────────────────────────────────────────────────────────────────

local function rowsMark(): Mark
	local problems = WardrobeRules.ValidateRows()
	local wearProblems = Wear.Validate()
	local room = deepCopy(ROOM)
	local rows = deepCopy(META.Wardrobe)
	local headGroup = WardrobeRules.GroupOf("Head")
	for _, group in rows.Groups do
		if group.Id ~= headGroup then
			table.insert(group.Chips, "Head")
			break
		end
	end
	room.Shots.Full.Fov = CONTROL_FOV
	local controlProblems = WardrobeRules.ValidateRows(room, rows)
	return mark(
		#problems == 0 and #wearProblems == 0,
		#controlProblems >= CONTROL_PROBLEMS_MIN,
		"rows %d, wear %d%s | control %d problems (%s)",
		#problems,
		#wearProblems,
		if #problems + #wearProblems > 0
			then ": " .. failList(
				table.move(wearProblems, 1, #wearProblems, #problems + 1, problems)
			)
			else "",
		#controlProblems,
		failList(controlProblems)
	)
end

-- ─── Shots ─────────────────────────────────────────────────────────────────

local CORNERS = {
	Vector3.new(1, 1, 1),
	Vector3.new(1, 1, -1),
	Vector3.new(1, -1, 1),
	Vector3.new(1, -1, -1),
	Vector3.new(-1, 1, 1),
	Vector3.new(-1, 1, -1),
	Vector3.new(-1, -1, 1),
	Vector3.new(-1, -1, -1),
}

-- How many of the box's 8 corners project outside the free rect less the row's Margin (half each side).
local function cornersOutside(
	row: any,
	cf: CFrame,
	fov: number,
	viewport: Vector2,
	free: WardrobeRules.Rect,
	box: WardrobeRules.Box
): number
	local margin = row.Margin or 0
	local insetX, insetY = free.W * margin / 2, free.H * margin / 2
	local outside = 0
	for _, sign in CORNERS do
		local p = WardrobeRules.Project(cf, fov, viewport, box.Center + box.Size * sign / 2)
		if
			p.X < free.X + insetX - EPSILON
			or p.X > free.X + free.W - insetX + EPSILON
			or p.Y < free.Y + insetY - EPSILON
			or p.Y > free.Y + free.H - insetY + EPSILON
		then
			outside += 1
		end
	end
	return outside
end

local function inCage(position: Vector3): boolean
	local cage = ROOM.Room.CameraBox
	return position.X >= cage.Min.X - EPSILON
		and position.Y >= cage.Min.Y - EPSILON
		and position.Z >= cage.Min.Z - EPSILON
		and position.X <= cage.Max.X + EPSILON
		and position.Y <= cage.Max.Y + EPSILON
		and position.Z <= cage.Max.Z + EPSILON
end

local function shotsMark(): Mark
	local camera = ROOM.Camera
	local fails: { string } = {}
	local cases = 0
	-- The Follow sweep, and its controls: the lap offset with no clamp leaves the cage, and the clamp with the shot's
	-- own rotation (round 1's camera) drops the clone off the free rect's centre.
	local followChecks, followUnclamped, followOffCentre = 0, 0, 0
	local view = nonOwner()
	for _, devSale in { false, true } do
		local flags = { DevSale = devSale }
		for _, fixture in FIXTURES do
			for _, sheet in SHEETS do
				if fixture.Mode ~= "Sheet" and sheet ~= "Collapsed" then
					continue -- the desktop (Side) and the side column (PhoneSide) have no sheet: one frame each
				end
				local free = WardrobeRules.FreeRect(
					fixture.Mode,
					sheet,
					fixture.Viewport,
					fixture.Origin,
					fixture.Content
				)
				for _, group in META.Wardrobe.Groups do
					for _, slot in group.Chips do
						if not WardrobeRules.ChipShown(slot, view, flags) then
							continue
						end
						local shotName, shotRow = WardrobeRules.ShotFor(slot)
						local row = WardrobeRules.ShotRow(shotRow, free) -- PH-2: the room's own path
						local box = WardrobeRules.BoxFor(row, free, 0)
						local cf, fov, fits =
							WardrobeRules.SolveShot(row, box, fixture.Viewport, free, nil)
						cases += 1
						local where =
							string.format("%s %s %s(%s)", fixture.Name, sheet, slot, shotName)
						local outside = cornersOutside(row, cf, fov, fixture.Viewport, free, box)
						if not fits or outside > 0 then
							table.insert(fails, string.format("%s %d corners out", where, outside))
						end
						if fov < camera.FovMin or fov > camera.FovMax then
							table.insert(fails, string.format("%s fov %d", where, fov))
						end
						if not inCage(cf.Position) then
							table.insert(fails, where .. " camera outside the cage")
						end
						if free.Detail and row.Detail == "Follow" then
							local cage = ROOM.Room.CameraBox
							local centre = Vector2.new(free.X + free.W / 2, free.Y + free.H / 2)
							for k = 0, FOLLOW_SAMPLES - 1 do
								local angle = 2 * math.pi * k / FOLLOW_SAMPLES
								local target = WardrobeRules.FollowBox(angle).Center
								local followed, followFov = WardrobeRules.FollowCamera(
									cf,
									fov,
									angle,
									fixture.Viewport,
									free
								)
								followChecks += 1
								local label = string.format("%s follow at %.2f rad", where, angle)
								if not inCage(followed.Position) then
									table.insert(fails, label .. " outside the cage")
								end
								local at = WardrobeRules.Project(
									followed,
									followFov,
									fixture.Viewport,
									target
								)
								local off = (at - centre).Magnitude
								if off > FOLLOW_CENTRE_PX then
									table.insert(
										fails,
										string.format("%s %.0f px off centre", label, off)
									)
								end
								if
									followFov < camera.FovMin - EPSILON
									or followFov > camera.FovMax + EPSILON
								then
									table.insert(
										fails,
										string.format("%s fov %.1f", label, followFov)
									)
								end
								local unclamped = cf
									+ (WardrobeRules.LapPoint(angle) - WardrobeRules.LapPoint(0))
								if not inCage(unclamped.Position) then
									followUnclamped += 1
								end
								local clampOnly = unclamped.Rotation
									+ unclamped.Position:Max(cage.Min):Min(cage.Max)
								local drift =
									WardrobeRules.Project(clampOnly, fov, fixture.Viewport, target)
								if (drift - centre).Magnitude > FOLLOW_CENTRE_PX then
									followOffCentre += 1
								end
							end
						end
						if row.MinRowPx and free.Phone and not free.Detail then
							local rowPx = WardrobeRules.BoardRowPx(cf, fov, fixture.Viewport)
							if rowPx < row.MinRowPx then
								table.insert(
									fails,
									string.format("%s board rows %.1f px", where, rowPx)
								)
							end
						end
					end
				end
			end
		end
	end
	-- The control: the Head row at Margin 0 in the Phone772 Expanded strip, judged on a box twice as tall.
	local phone = SHEET_FIXTURE
	local strip =
		WardrobeRules.FreeRect(phone.Mode, "Expanded", phone.Viewport, phone.Origin, phone.Content)
	local _, headRow = WardrobeRules.ShotFor("Head")
	local controlRow = deepCopy(headRow)
	controlRow.Fill = nil
	controlRow.Margin = 0
	local headBox = WardrobeRules.BoxFor(controlRow, strip, 0)
	local cf, fov = WardrobeRules.SolveShot(controlRow, headBox, phone.Viewport, strip, nil)
	local tall = { Center = headBox.Center, Size = headBox.Size * CONTROL_TALL }
	local controlOutside = cornersOutside(controlRow, cf, fov, phone.Viewport, strip, tall)
	return mark(
		#fails == 0 and cases > 0,
		controlOutside > 0 and followUnclamped > 0 and followOffCentre > 0,
		"%d cases, %d follow angles, %d fail%s | control %d corners outside, %d unclamped follow cameras outside the cage, %d clamped-only follow cameras off centre",
		cases,
		followChecks,
		#fails,
		if #fails > 0 then ": " .. failList(fails) else "",
		controlOutside,
		followUnclamped,
		followOffCentre
	)
end

-- ─── Sources ───────────────────────────────────────────────────────────────

type PoolFn = (crateId: string, rarity: string) -> { string }

local function shownCount(rows: { any }, view: any, flags: ClassKits.Flags?): number
	local n = 0
	for _, row in rows do
		if ClassKits.ShowsInRoom(row, view, flags) then
			n += 1
		end
	end
	return n
end

-- The rows whose room show differs from `want` (the Ids that should show): "<Id> shown" or "<Id> hidden".
local function showFaults(
	rows: { any },
	view: any,
	flags: ClassKits.Flags?,
	want: { [string]: boolean }
): { string }
	local faults: { string } = {}
	for _, row in rows do
		local shown = ClassKits.ShowsInRoom(row, view, flags)
		if shown ~= (want[row.Id] == true) then
			table.insert(faults, row.Id .. if shown then " shown" else " hidden")
		end
	end
	return faults
end

local function actionCases(fails: { string }): string
	local state: WardrobeRules.CaseState = {
		TryingOn = true,
		OnYou = false,
		PaidRandomAllowed = true,
		DevSale = false,
		OfferHook = true,
	}
	local found: { [string]: string } = {}
	local view = nonOwner()
	for _, row in COS.List do
		if row.ProductOnly or row.Free then
			continue
		end
		local chests = 0
		for _, crateId in META.Crates.Order do
			local crate = META.Crates.Rows[crateId]
			if crate and crate.Enabled ~= false and WardrobeRules.PerItem(row.Id, crateId) then
				chests += 1
			end
		end
		local kind = if chests == 1 then "one" elseif chests >= 2 then "two" else nil
		if kind and not found[kind] then
			local case = WardrobeRules.ActionCase(row, view, state)
			if case.Main.Kind ~= "Crates" or case.Line == "" then
				table.insert(fails, string.format("%s-chest %s: %s", kind, row.Id, brief(case)))
			end
			found[kind] = row.Id
		end
	end
	for _, offer in META.Store.Rotation do
		local row = COS.Rows[offer.OfferId]
		if row and not row.ProductOnly and not row.Free then
			local shopView = nonOwner()
			shopView.Store = { FeaturedOfferId = offer.OfferId }
			local case = WardrobeRules.ActionCase(row, shopView, state)
			if
				case.Main.Kind ~= "Shop"
				or not string.find(case.Line, tostring(offer.Price), 1, true)
			then
				table.insert(fails, string.format("Shop %s: %s", row.Id, brief(case)))
			end
			found.shop = row.Id
			break
		end
	end
	for _, pageId in META.Index.Order do
		for _, reward in META.Index.Pages[pageId].Rewards do
			local row = if reward.Own then COS.Rows[reward.Own] else nil
			if row and not found.index then
				local case = WardrobeRules.ActionCase(row, view, state)
				if
					case.Main.Kind ~= "Index"
					or case.Main.Page ~= pageId
					or case.Line ~= COPY.IndexLine
				then
					table.insert(fails, string.format("Index %s: %s", row.Id, brief(case)))
				end
				found.index = row.Id
			end
		end
	end
	for _, kind in { "one", "two", "shop", "index" } do
		if not found[kind] then
			table.insert(fails, "no " .. kind .. " action case row")
		end
	end
	return string.format(
		"cases one=%s two=%s shop=%s index=%s",
		tostring(found.one),
		tostring(found.two),
		tostring(found.shop),
		tostring(found.index)
	)
end

local function sourcesMark(pool: PoolFn, poolName: string): Mark
	local fails: { string } = {}
	local productOnly, sourced, kitRows, outfits, championRows = {}, {}, {}, {}, {}
	for _, row in COS.List do
		if row.ProductOnly then
			table.insert(productOnly, row)
			local pack = if type(row.Source) == "string" then ClassKits.Pack(row.Source) else nil
			if row.Source ~= nil then
				table.insert(sourced, row)
			end
			if pack and pack.Kind == KITS.Kind then
				table.insert(kitRows, row)
				if row.Slot == "Outfit" then
					table.insert(outfits, row)
				end
			elseif pack and pack.Kind == KITS.BundleKind then
				table.insert(championRows, row)
			end
		end
	end
	-- Who sees what as shipped: a non-owner the Class Kit rows, a Champion-eligible non-owner those and the
	-- Champion rows. The Starter rows have no Source, so neither sees them.
	local kitIds: { [string]: boolean } = {}
	local eligibleIds: { [string]: boolean } = {}
	for _, row in kitRows do
		kitIds[row.Id] = true
		eligibleIds[row.Id] = true
	end
	for _, row in championRows do
		eligibleIds[row.Id] = true
	end
	local view = nonOwner()
	local devSale: ClassKits.Flags = { DevSale = true }
	-- As shipped since K3b every Class Kit is on sale on Gems (A4), so a non-owner sees exactly its 16 rows, locked
	-- (A1). The Champion rows wait for A2's rule: a Level 1 view is not eligible.
	local shippedShown = shownCount(productOnly, view, nil)
	local shippedFaults = showFaults(productOnly, view, nil, kitIds)
	if #shippedFaults > 0 or shippedShown ~= A1_DEV_SALE_SHOWN then
		table.insert(
			fails,
			string.format("as shipped %d shown: %s", shippedShown, failList(shippedFaults))
		)
	end
	-- Under DevSale every Class Kit row shows (A1), with its source line on the outfits; nothing else does.
	local devShown = shownCount(productOnly, view, devSale)
	if devShown ~= #kitRows or devShown ~= A1_DEV_SALE_SHOWN then
		table.insert(
			fails,
			string.format(
				"DevSale shows %d (kit rows %d, A1 %d)",
				devShown,
				#kitRows,
				A1_DEV_SALE_SHOWN
			)
		)
	end
	for _, row in outfits do
		local pack = ClassKits.Pack(row.Source)
		local want = if pack then string.format(KITS.Copy.ComesWith, pack.Name) else nil
		if not ClassKits.ShowsInRoom(row, view, devSale) or ClassKits.SourceLine(row) ~= want then
			table.insert(fails, row.Id .. " under DevSale: " .. tostring(ClassKits.SourceLine(row)))
		end
	end
	-- The Champion rule (A2) on fixture views.
	local starterFlag = META.Products.Packs.Starter and META.Products.Packs.Starter.OwnedFlag
	local level9 = nonOwner()
	level9.Level = META.Offers.ChampionMinLevel - 1
	local level10 = nonOwner()
	level10.Level = META.Offers.ChampionMinLevel
	local starter = nonOwner()
	if type(starterFlag) == "string" then
		starter.Owned.Cosmetics[starterFlag] = true
	end
	local bought = nonOwner()
	bought.Offers = { Purchased = true }
	local champion = {
		level9 = ClassKits.ChampionEligible(level9),
		level10 = ClassKits.ChampionEligible(level10),
		starter = ClassKits.ChampionEligible(starter),
		purchased = ClassKits.ChampionEligible(bought),
	}
	if
		champion.level9
		or not champion.level10
		or not champion.starter
		or (META.Offers.ChampionAfterPurchase and not champion.purchased)
	then
		table.insert(fails, "Champion rule " .. brief(champion))
	end
	-- As shipped since K3b the Champion Bundle is on sale too, so an eligible non-owner (Level 10) also sees its rows.
	local eligibleShown = shownCount(productOnly, level10, nil)
	local eligibleFaults = showFaults(productOnly, level10, nil, eligibleIds)
	if #eligibleFaults > 0 or #championRows ~= A2_CHAMPION_ROWS then
		table.insert(
			fails,
			string.format(
				"Level 10 as shipped %d shown (Champion rows %d): %s",
				eligibleShown,
				#championRows,
				failList(eligibleFaults)
			)
		)
	end
	-- An owner always sees the row.
	local owner = nonOwner()
	for _, row in productOnly do
		owner.Owned.Cosmetics[row.Id] = true
	end
	local ownerShown = shownCount(productOnly, owner, nil)
	if ownerShown ~= #productOnly then
		table.insert(fails, string.format("owner sees %d of %d", ownerShown, #productOnly))
	end
	-- PerItem is the chest's odds over the rarity's pool, for every row and chest.
	local chances = 0
	local crown: number? = nil
	for _, row in COS.List do
		for _, crateId in row.Crates or {} do
			local crate = META.Crates.Rows[crateId]
			local odds = if crate then crate.Odds[row.Rarity] else nil
			local size = #pool(crateId, row.Rarity)
			local want = if type(odds) == "number" and size > 0 then odds / size else nil
			local got = WardrobeRules.PerItem(row.Id, crateId)
			chances += 1
			if want == nil or got == nil or math.abs(got - want) > EPSILON then
				table.insert(
					fails,
					string.format(
						"PerItem %s %s %s ~= %s",
						row.Id,
						crateId,
						tostring(got),
						tostring(want)
					)
				)
			end
			if row.Id == LOCKED_HAT and crate and crate.PaidRandom then
				crown = got
			end
		end
	end
	local cases = actionCases(fails)
	-- The controls. The K3a expectation (as shipped no product-only row shows) is refused by the same judge, on each
	-- Kit row. The two stand-in rules each give a different answer from A1: Release1 under DevSale shows 0 outfits,
	-- and SourceAlways as shipped shows every sourced row, the 2 Champion rows this Level 1 view is not offered (A2)
	-- among them.
	local k3aRefused = #showFaults(productOnly, view, nil, {})
	local release1 = shownCount(outfits, view, { DevSale = true, Rule = "Release1" })
	local always = shownCount(productOnly, view, { Rule = "SourceAlways" })
	return mark(
		#fails == 0,
		k3aRefused > 0
			and k3aRefused == #kitRows
			and release1 == 0
			and always == #sourced
			and always ~= shippedShown,
		"product-only %d (sourced %d, kit %d, bundle %d): shipped %d, Level 10 %d, DevSale %d; Champion %s; PerItem %d on %s, %s %.2f; %s%s | control K3a %d refused, Release1 outfits %d, SourceAlways %d",
		#productOnly,
		#sourced,
		#kitRows,
		#championRows,
		shippedShown,
		eligibleShown,
		devShown,
		brief(champion),
		chances,
		poolName,
		LOCKED_HAT,
		crown or -1,
		cases,
		if #fails > 0 then " | " .. failList(fails) else "",
		k3aRefused,
		release1,
		always
	)
end

function WardrobeHarness.PureMarks(): { [string]: Mark }
	return {
		Rows = safeMark("Rows", rowsMark),
		Shots = safeMark("Shots", shotsMark),
		Sources = safeMark("Sources", function()
			return sourcesMark(WardrobeRules.Pool, "WardrobeRules.Pool")
		end),
	}
end

-- ─── The Locker_Equip log ──────────────────────────────────────────────────

local function stopWatching()
	for _, connection in watchers do
		connection:Disconnect()
	end
	table.clear(watchers)
end

local function startWatching(p: Player)
	stopWatching()
	table.clear(equipLog)
	table.clear(cosLog)
	-- A second listener beside CosmeticService's: it sees every fire, the ones the rate limit drops too.
	table.insert(
		watchers,
		live().Net
			.Get("Locker_Equip").OnServerEvent
			:Connect(function(who: Player, slot: any, id: any)
				if who == p then
					table.insert(equipLog, {
						t = workspace:GetServerTimeNow(),
						slot = tostring(slot),
						id = tostring(id),
					})
				end
			end)
	)
	table.insert(
		watchers,
		p.AttributeChanged:Connect(function(name: string)
			if string.sub(name, 1, 4) == "Cos_" then
				table.insert(cosLog, {
					t = workspace:GetServerTimeNow(),
					slot = string.sub(name, 5),
					id = tostring(p:GetAttribute(name)),
				})
			end
		end)
	)
	table.insert(
		watchers,
		Players.PlayerRemoving:Connect(function(leaving: Player)
			if leaving == p then
				stopWatching()
			end
		end)
	)
end

-- The log entries inside a reading's server-clock window; nil when the reading carries none.
local function within(log: { LogEntry }, window: any): { LogEntry }?
	local from, to = field(window, "from"), field(window, "to")
	if type(from) ~= "number" or type(to) ~= "number" or to < from then
		return nil
	end
	local out: { LogEntry } = {}
	for _, entry in log do
		if entry.t >= from and entry.t <= to then
			table.insert(out, entry)
		end
	end
	return out
end

local function equipGap(): number
	return META.Remote.Gaps.Locker_Equip or META.Remote.Gaps.Default
end

-- ─── Server halves (t133Server) ────────────────────────────────────────────

local function tryOnServer(): Mark
	local e = clientReading("C133TryOn")
	if not e then
		return mark(false, false, "no C133TryOn evidence")
	end
	local events = within(equipLog, field(e.real, "window"))
	local changes = within(cosLog, field(e.real, "window"))
	local controlEvents = within(equipLog, field(e.control, "window"))
	if not events or not changes or not controlEvents then
		return mark(false, false, "C133TryOn carries no window")
	end
	return mark(
		#events == 0 and #changes == 0,
		#controlEvents >= 1,
		"server: %d Locker_Equip and %d Cos_* changes in the try-on window | control window %d events",
		#events,
		#changes,
		#controlEvents
	)
end

local function wearServer(): Mark
	local e = clientReading("C133Wear")
	if not e then
		return mark(false, false, "no C133Wear evidence")
	end
	local paced = within(equipLog, field(e.real, "window"))
	local unpaced = within(equipLog, field(e.control, "window"))
	if not paced or not unpaced then
		return mark(false, false, "C133Wear carries no window")
	end
	local wanted = { Cape = REAL_CAPE, Title = REAL_TITLE }
	local times: { number } = {}
	for _, entry in paced do
		if wanted[entry.slot] == entry.id then
			table.insert(times, entry.t)
		end
	end
	local minGap = math.huge
	for i = 2, #times do
		minGap = math.min(minGap, times[i] - times[i - 1])
	end
	local unpacedGap = math.huge
	for i = 2, #unpaced do
		unpacedGap = math.min(unpacedGap, unpaced[i].t - unpaced[i - 1].t)
	end
	return mark(
		#times >= 2 and minGap >= equipGap() - GAP_SLACK,
		unpacedGap < equipGap(),
		"server: paced window %d events (%d Cape/Title), min gap %.3f s (gap %.2f) | unpaced window %d events, min gap %.3f s",
		#paced,
		#times,
		if minGap == math.huge then -1 else minGap,
		equipGap(),
		#unpaced,
		if unpacedGap == math.huge then -1 else unpacedGap
	)
end

local function listsEqual(a: any, b: { number }): boolean
	if type(a) ~= "table" or #a ~= #b then
		return false
	end
	for i, v in b do
		if type(a[i]) ~= "number" or math.abs(a[i] - v) > PARITY_EPSILON then
			return false
		end
	end
	return true
end

local function components(cf: CFrame): { number }
	return { cf:GetComponents() }
end

local function wornFaults(server: any, client: any, slot: string, fails: { string })
	if server == nil and client == nil then
		return
	end
	if server == nil or type(client) ~= "table" then
		table.insert(fails, slot .. " worn on one side only")
		return
	end
	if
		server.KitKey ~= client.KitKey
		or server.Anchor ~= client.Anchor
		or server.Parts ~= client.Parts
	then
		table.insert(
			fails,
			string.format(
				"%s %s/%s/%d vs %s/%s/%s",
				slot,
				tostring(server.KitKey),
				server.Anchor,
				server.Parts,
				tostring(client.KitKey),
				tostring(client.Anchor),
				tostring(client.Parts)
			)
		)
	end
	if not listsEqual(client.Handle, components(server.Handle)) then
		table.insert(fails, slot .. " Handle")
	end
	local joint = server.Joint
	if joint then
		if
			not listsEqual(client.JointC0, components(joint.C0))
			or not listsEqual(client.JointC1, components(joint.C1))
		then
			table.insert(fails, slot .. " joint C0/C1")
		end
	elseif client.JointC0 ~= nil then
		table.insert(fails, slot .. " joint on the clone only")
	end
end

-- Slice 10: a cape's CapeRow motors (Hinges) and a hat's HatSpin motor (Spin) match too. The real reading only: the
-- control's scratch cape is judged by wornFaults alone, as before.
local function motionFaults(server: any, client: any, slot: string, fails: { string })
	if server == nil or type(client) ~= "table" then
		return -- wornFaults has flagged a piece worn on one side only
	end
	if server.Hinges ~= client.Hinges or server.Spin ~= client.Spin then
		table.insert(
			fails,
			string.format(
				"%s hinges %s/%s spin %s/%s",
				slot,
				tostring(server.Hinges),
				tostring(client.Hinges),
				tostring(server.Spin),
				tostring(client.Spin)
			)
		)
	end
end

local function tagFaults(a: any, b: any, skipEnabled: boolean, label: string, fails: { string })
	if type(a) ~= "table" or type(b) ~= "table" then
		table.insert(fails, label .. ": no tag reading")
		return
	end
	local keys: { [string]: boolean } = {}
	for k in a do
		keys[k] = true
	end
	for k in b do
		keys[k] = true
	end
	for k in keys do
		if not (skipEnabled and k == "Enabled") and a[k] ~= b[k] then
			table.insert(
				fails,
				string.format("%s %s %s vs %s", label, k, tostring(a[k]), tostring(b[k]))
			)
		end
	end
end

local function tagOf(character: Model): Instance?
	local head = character:FindFirstChild("Head")
	return if head then head:FindFirstChild(ROOM.Tag.Name) else nil
end

local function parityServer(p: Player): Mark
	local e = clientReading("C133Parity")
	local real = field(e, "real")
	local character = p.Character
	if not e or type(real) ~= "table" then
		return mark(false, false, "no C133Parity evidence")
	end
	if not character then
		return mark(false, false, "no character")
	end
	local deps = live()
	local profile = deps.StatsService.Read(p)
	if not profile then
		return mark(false, false, "no profile")
	end
	-- Dress the town character in what the clone was read under, then put it back.
	local want = field(real, "equipped") or {}
	local ops, undo = {}, {}
	for _, slot in PARITY_SLOTS do
		local now = profile.Equipped[slot] or ""
		local target = want[slot]
		if type(target) == "string" and target ~= now then
			table.insert(ops, { Op = "Set", Path = "Equipped." .. slot, Value = target })
			table.insert(undo, { Op = "Set", Path = "Equipped." .. slot, Value = now })
		end
	end
	if #ops > 0 then
		deps.StatsService._Test.Grant(p, ops)
		deps.CosmeticService.Dress(p, character, nil)
	end
	local fails: { string } = {}
	local worn = Wear.Worn(character)
	for _, slot in PARITY_WORN do
		wornFaults(worn[slot], real[slot], slot, fails)
		motionFaults(worn[slot], real[slot], slot, fails)
	end
	local townTag = NameTag.Describe(tagOf(character))
	tagFaults(townTag, real.Tag, true, "tag", fails)
	-- The control: the client's scratch rig, its cape joint 0.1 stud lower, must differ from the town cape.
	local controlFails: { string } = {}
	wornFaults(worn.Cape, field(e.control, "Cape"), "Cape", controlFails)
	-- TagParity: the tag the off path builds (KitAssets off, AttachNameTag) equals the on path's, every property.
	local offTag, onTag
	do
		KitAssets._SetEnabled(false)
		local ok = pcall(deps.CosmeticService.AttachNameTag, p, character, nil)
		offTag = if ok then NameTag.Describe(tagOf(character)) else nil
		KitAssets._SetEnabled(nil)
		pcall(deps.CosmeticService.AttachNameTag, p, character, nil)
		onTag = NameTag.Describe(tagOf(character))
	end
	tagFaults(onTag, offTag, false, "TagParity", fails)
	if #undo > 0 then
		deps.StatsService._Test.Grant(p, undo)
		deps.CosmeticService.Dress(p, character, nil)
	end
	return mark(
		#fails == 0,
		#controlFails > 0,
		"server: %s%s; redressed %d slots | control %s",
		if #fails == 0 then "worn, tag and TagParity equal" else "",
		if #fails > 0 then failList(fails) else "",
		#ops,
		if #controlFails > 0 then failList(controlFails) else "the scratch cape matched"
	)
end

-- ─── Client marks ──────────────────────────────────────────────────────────

local function fromClient(id: string, control: (any) -> boolean): Mark
	local e = clientReading(id)
	if not e then
		return mark(
			false,
			false,
			"no %s evidence: run WardrobeProbe.Run:Invoke(%q), then clientEvidence",
			id,
			id
		)
	end
	local controlFailed = false
	pcall(function()
		controlFailed = control(e) == true
	end)
	return mark(
		e.ok == true,
		controlFailed,
		"%s ok=%s%s real=%s",
		id,
		tostring(e.ok),
		if e.why then " why=" .. tostring(e.why) else "",
		brief(e.real)
	)
end

-- KitOnly's coverage: how many rows of each slot its reading tried (real.worn is id -> worn as kit art).
local function rowsTried(e: any): { [string]: number }
	local out: { [string]: number } = {}
	local worn = field(field(e, "real"), "worn")
	for id in if type(worn) == "table" then worn else {} do
		local row = if type(id) == "string" then COS.Rows[id] else nil
		if row then
			out[row.Slot] = (out[row.Slot] or 0) + 1
		end
	end
	return out
end

local function joinMark(client: Mark, server: Mark?): Mark
	if not server then
		return {
			pass = false,
			controlFailed = client.controlFailed,
			evidence = "server half not run (t133Server) | " .. client.evidence,
		}
	end
	return {
		pass = client.pass and server.pass,
		controlFailed = client.controlFailed and server.controlFailed,
		evidence = server.evidence .. " | " .. client.evidence,
	}
end

local function ui99Reading(): any
	local testFolder = ServerStorage:FindFirstChild("VoxelTest")
	local json = if testFolder then testFolder:GetAttribute(UI99_ATTRIBUTE) else nil
	if type(json) ~= "string" then
		return nil
	end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, json)
	return if ok and type(decoded) == "table" then decoded else nil
end

local function allMarks(): { [string]: Mark }
	local all: { [string]: Mark } = table.clone(marks)
	all.OffPath = fromClient("C133Off", function(e)
		return (e.differences or 0) >= OFFPATH_DIFFERENCES_MIN
	end)
	if not ROOM.Enabled then
		all.OffPath.pass = false
	end
	all.Open = fromClient("C133Open", function(e)
		return e.control.cameraStayedCustom
	end)
	all.Turn = fromClient("C133Turn", function(e)
		return e.control.cameraMoved
	end)
	all.TryOn = joinMark(
		fromClient("C133TryOn", function(e)
			return e.control.equipped
		end),
		halves.TryOn
	)
	local kitOnly = fromClient("C133KitOnly", function(e)
		local c = e.control
		return c.noHat == true
			and c.warned == true
			and string.lower(tostring(c.state)) == string.lower(COPY.ModelComing)
	end)
	local tried = rowsTried(clientReading("C133KitOnly"))
	local counts: { string } = {}
	local covered = true
	for _, slot in KIT_ONLY_SLOTS do
		table.insert(counts, slot .. " " .. (tried[slot] or 0))
		covered = covered and (tried[slot] or 0) > 0
	end
	kitOnly.pass = kitOnly.pass and covered
	kitOnly.evidence = "rows tried " .. table.concat(counts, ", ") .. " | " .. kitOnly.evidence
	all.KitOnly = kitOnly
	all.Parity = joinMark(
		fromClient("C133Parity", function(e)
			return e.control.differs
		end),
		halves.Parity
	)
	all.Wear = joinMark(
		fromClient("C133Wear", function(e)
			return e.control.secondDropped
		end),
		halves.Wear
	)
	all.Trail = fromClient("C133Trail", function(e)
		return (e.control.moved or math.huge) < LAP_CONTROL_MAX
	end)
	local close = fromClient("C133Close", function(e)
		return e.control.stageKept
	end)
	close.pass = close.pass and exitsDriven >= EXITS_DRIVEN
	close.evidence = string.format("t133Exits drove %d | ", exitsDriven) .. close.evidence
	all.Close = close
	local phone = fromClient("C133Phone", function(e)
		return e.control.touchOn
	end)
	local ui99 = ui99Reading()
	phone.pass = phone.pass and ui99 ~= nil and ui99.pass == true
	phone.controlFailed = phone.controlFailed and ui99 ~= nil and ui99.controlFailed == true
	phone.evidence = "ui/99 " .. brief(ui99) .. " | " .. phone.evidence
	all.Phone = phone
	return all
end

local function tally(): (number, number, { [string]: Mark })
	local all = allMarks()
	local passed, controls = 0, 0
	for _, name in MARK_NAMES do
		local m = all[name]
		if m and m.controlFailed then
			controls += 1
		end
		if m and m.pass and m.controlFailed then
			passed += 1
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, passed)
	return passed, controls, all
end

-- ─── Commands ──────────────────────────────────────────────────────────────

local function firstChestRow(slot: string): string?
	for _, row in COS.List do
		if
			row.Slot == slot
			and not row.Free
			and not row.ProductOnly
			and #(row.Crates or {}) > 0
		then
			return row.Id
		end
	end
	return nil
end

handlers.t133Begin = function()
	local p = player()
	local deps = live()
	local profile = if p then deps.StatsService.Read(p) else nil
	if not p or not profile then
		return { ok = false, error = "no player" }
	end
	table.clear(marks)
	table.clear(halves)
	exitsDriven = 0
	for _, id in PROBE_IDS do
		evidence[id] = nil
	end
	if not saved then
		local snapshot: { [string]: string } = {}
		for _, slot in META.Slots do
			snapshot[slot] = profile.Equipped[slot] or ""
		end
		saved = snapshot
	end
	local granted = { REAL_HAT, REAL_CAPE, REAL_TITLE }
	for _, slot in GRANT_SLOTS do
		local id = firstChestRow(slot)
		if id then
			table.insert(granted, id)
		end
	end
	local ops = {}
	for _, id in granted do
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
	end
	for _, slot in CLEARED_SLOTS do
		table.insert(ops, { Op = "Set", Path = "Equipped." .. slot, Value = "" })
	end
	deps.StatsService._Test.Grant(p, ops)
	if p.Character and inHub(p) then
		deps.CosmeticService.Dress(p, p.Character, nil)
	end
	startWatching(p)
	p:SetAttribute(EXIT_ATTRIBUTE, nil)
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	markBaseline()
	-- Wear's locked try-on needs a Head row this player does not own (the probe tries on the first one it shows).
	local lockedHead: string? = nil
	for _, row in COS.List do
		if
			row.Slot == "Head"
			and not row.Free
			and not row.ProductOnly
			and profile.Owned.Cosmetics[row.Id] ~= true
		then
			lockedHead = row.Id
			break
		end
	end
	return {
		ok = lockedHead ~= nil,
		error = if lockedHead == nil
			then "every Head row is owned: Wear's locked try-on needs one locked"
			else nil,
		lockedHead = lockedHead,
		on = ROOM.Enabled,
		granted = granted,
		trail = firstChestRow("DropTrail"),
		saved = saved,
	}
end

-- Q (the probe's watcher calls closePanels), a harness Bed Wars start and stop, a reset; the probe reopens after each.
handlers.t133Exits = function()
	local p = player()
	if not p or not p.Character then
		return { ok = false, error = "no player character" }
	end
	if not inHub(p) then
		return { ok = false, error = "start in the hub" }
	end
	local steps: { [string]: any } = {}
	p:SetAttribute(EXIT_ATTRIBUTE, EXIT_KEY)
	task.wait(EXIT_SETTLE)
	p:SetAttribute(EXIT_ATTRIBUTE, nil)
	steps.q = true
	exitsDriven = 1
	local started = api.start({ mode = "BedWars", bots = 1, meta = true, brains = "idle" })
	steps.match = started.ok == true
	if started.ok then
		task.wait(MATCH_SETTLE)
		api.stop({})
		steps.backInHub = waitFor(HUB_WAIT, function()
			local character = p.Character
			local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
			return inHub(p) and humanoid ~= nil and humanoid.Health > 0
		end)
		task.wait(EXIT_SETTLE)
		exitsDriven = 2
	else
		steps.matchError = started.error
	end
	local before = p.Character
	local humanoid = if before then before:FindFirstChildOfClass("Humanoid") else nil
	if humanoid then
		humanoid.Health = 0 -- the harness reset: the room closes with "died", the probe reopens after the respawn
		steps.respawned = waitFor(RESPAWN_WAIT, function()
			local character = p.Character
			local alive = if character then character:FindFirstChildOfClass("Humanoid") else nil
			return character ~= nil and character ~= before and alive ~= nil and alive.Health > 0
		end)
		task.wait(EXIT_SETTLE)
		if steps.respawned then
			exitsDriven += 1
		end
	end
	markBaseline()
	return { ok = exitsDriven == EXITS_DRIVEN, exits = exitsDriven, steps = steps }
end

handlers.t133Server = function()
	local p = player()
	if not p or not p.Character then
		return { ok = false, error = "no player character" }
	end
	if not inHub(p) then
		return { ok = false, error = "start in the hub" }
	end
	local crates = live().CrateService
	marks.Rows = safeMark("Rows", rowsMark)
	marks.Shots = safeMark("Shots", shotsMark)
	marks.Sources = safeMark("Sources", function()
		return sourcesMark(crates.Pool, "CrateService.Pool")
	end)
	halves.TryOn = safeMark("TryOn", tryOnServer)
	halves.Wear = safeMark("Wear", wearServer)
	halves.Parity = safeMark("Parity", function()
		return parityServer(p)
	end)
	markBaseline()
	local results: { [string]: { pass: boolean, controlFailed: boolean } } = {}
	for name, m in marks do
		results[name] = { pass = m.pass, controlFailed = m.controlFailed }
	end
	for name, m in halves do
		results[name .. "Server"] = { pass = m.pass, controlFailed = m.controlFailed }
	end
	return { ok = true, server = results }
end

handlers.t133Tally = function()
	local n, controls, all = tally()
	return { ok = true, marks = n, of = #MARK_NAMES, controls = controls, results = all }
end

handlers.t133End = function()
	local p = player()
	local deps = live()
	stopWatching()
	local restored = false
	if p then
		p:SetAttribute(EXIT_ATTRIBUTE, nil)
		local snapshot = saved
		if snapshot then
			local ops = {}
			for slot, id in snapshot do
				table.insert(ops, { Op = "Set", Path = "Equipped." .. slot, Value = id })
			end
			restored = deps.StatsService._Test.Grant(p, ops) == true
			if p.Character and inHub(p) then
				deps.CosmeticService.Dress(p, p.Character, nil)
			end
			deps.StatsService._Test.SaveNow(p)
			if restored then
				saved = nil
			end
		end
	end
	local serverClones = 0
	for _, inst in workspace:GetDescendants() do
		if inst.Name == ROOM.CloneName then
			serverClones += 1
		end
	end
	local state = field(clientReading("State"), "state")
	local clientClones = field(state, "clones")
	local n = tally()
	markBaseline()
	return {
		ok = true,
		restored = restored,
		clones = serverClones + (if type(clientClones) == "number" then clientClones else 0),
		clientState = state ~= nil,
		listener = #watchers > 0,
		marks = n,
	}
end

local function c133(): Check
	local n, controls, all = tally()
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = all[name]
		table.insert(
			parts,
			name
				.. "="
				.. (
					if m
						then (if m.pass and m.controlFailed then "pass" else "FAIL " .. m.evidence)
						else "not run"
				)
		)
	end
	return {
		pass = n == #MARK_NAMES,
		evidence = string.format(
			"WardrobeMarks %d of %d; controls=%d/%d failed as expected; ",
			n,
			#MARK_NAMES,
			controls,
			#MARK_NAMES
		) .. table.concat(parts, " | "),
	}
end

-- ─── C114: the switch off ──────────────────────────────────────────────────

-- The live-parity boot: Theme.Wardrobe off, and the client probe C133Off114 (no room module, today's Locker, the
-- camera-away attribute never written by a Locker open). With the switch on it reports the on state with pass false.
handlers.c114Wardrobe = function()
	local fails: { string } = {}
	if ROOM.Enabled then
		table.insert(fails, "Theme.Wardrobe.Enabled")
	end
	local e = clientReading("C133Off114")
	if not e then
		table.insert(fails, "no C133Off114 evidence")
	elseif e.ok ~= true then
		table.insert(fails, "C133Off114 " .. brief(e.real or e.why))
	end
	return {
		ok = true,
		enabled = ROOM.Enabled,
		pass = #fails == 0,
		fails = fails,
		client = if e then e.real else nil,
	}
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

function WardrobeHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		RunService:IsStudio() and ServerStorage:FindFirstChild("VoxelTest"),
		"WardrobeHarness runs in Studio only"
	)
	evidence = deps.Evidence
	markBaseline = deps.Mark
	local mine: { [string]: Handler } = { c114Wardrobe = handlers.c114Wardrobe }
	local checkIds: { string } = {}
	local checks: { [string]: (any) -> Check } = {}
	if ROOM.Enabled then
		mine = handlers
		table.insert(checkIds, "C133")
		checks.C133 = function(): Check
			local ok, r = pcall(c133)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end
	end
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	api = BotHarness.Extend({ checkIds = checkIds, checks = checks, handlers = mine })
end

return WardrobeHarness
