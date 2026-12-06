--!strict
--[[
	WardrobeProbe (client, Studio only)
	===================================
	The client half of C133 part 1, the dressing room (architecture-wardrobe.md, Checks). The harness runs on the
	server and no remote reaches it, so the walkthrough carries each answer across, as the other probes do:
	  Client chunk: return game.Players.LocalPlayer.PlayerScripts.Controllers.WardrobeProbe.Run:Invoke("C133Open")
	  Server chunk: call:Invoke("clientEvidence", { id = "C133Open", json = <the string above> })
	MetaUI loads it in Studio with the room on or off. Every reading runs its control inside itself and returns JSON
	with ok, control and real. It drives the room only through Controllers.Wardrobe's Studio functions (the ones the
	buttons call), and the only thing it sends is a Locker_Equip that puts back what a control equipped.
	  "C133Off"       OffPath: the room switched off, the real MetaUI open of the Locker is today's; control: on
	  "C133Off114"    the live-parity boot: no room module, today's Locker, the camera-away attribute never written
	  "C133Open"      the cut's readings; control _Break("NoCut")
	  "C133Turn"      drag, Front/Side/Back, the turn key, TurnTick pacing; control _Break("CameraTurns")
	  "C133TryOn"     one owned and one locked try-on per chip shown, where each shows; control _Break("TryOnEquips")
	  "C133KitOnly"   every Head, Cape and Outfit row worn as kit art, no voxel piece (the Outfit pass under DevSale,
	                  on this client only, when no outfit shows); control: a renamed template
	  "C133Parity"    the clone's worn hat, cape and outfit (a cape's Hinges, a hat's Spin) and tag for the server to
	                  compare, the phone tag; control: a scratch rig
	  "C133Wear"      Wear, a paced Wear all and Take off; control _Break("WearAllUnpaced")
	  "C133Trail"     the Drop Trail lap; control _Break("LapInPlace")
	  "C133Phone"     the phone layout (Theme.Wardrobe.Layout.PhoneMode). PhoneSide (PH-2): Layout "PhoneSide", no Sheet
	                  attribute, the column the content's height less its PhoneSide row's inset, no Handle, the Handle
	                  and a stage tap change neither the Sheet attribute nor the camera, touch off. Sheet: Collapsed,
	                  Expanded, touch off. Control _Break("TouchOn") (PhoneSide reapplies its layout by a phone flip).
	                  PH-2b, once Theme has Layout.Chosen: the group you are on has its tab at the Chosen width with its
	                  Label shown and the others at their own width with their Labels hidden, at rest, after a group
	                  change (the tab underline's centre on the new tab's, Polish on) and after the group is put back.
	                  Control _Break("ChosenOff") with a phone flip and a group change: no tab is named
	  "C133CloseArm"  watches every close from here on (and the server's C133Exit attribute "Q"), reopens after each
	                  one, and makes the CloseButton exit now
	  "C133Close"     the exits it saw; control _Break("KeepStage")
	  "State"         Controllers.Wardrobe.Debug()
	  "RoomOff"       Wardrobe._SetEnabled(false) until "RoomOn": existing checks that open LockerPanel run on today's
	                  Locker (architecture-wardrobe.md, Existing System Interactions)
	  "RoomOn"        Wardrobe._SetEnabled(nil): the Studio switch again
	  "WorldLightOn"  Wardrobe._Break("WorldLight") until "WorldLightOff", C133 Frames Light's control: the next open
	                  keeps the town's lighting state and the shell casts shadows
	  "WorldLightOff" the break off: the next open is the room's own again
	C152 (C133 part 2, Slice 10's wear; its server half is VoxelTest.WearHarness, after t152Begin). Each answer has ok
	(the real path) and control.failed, and every Studio override it used is reset to nil:
	  "C152Hinge"     a scratch preview rig in Cape_Starfall at PreviewSpeed 16, 20.8, then 0, with
	                  AnimationPlayer._SetCapeIdle(false): the hem, each row's angle from its CapeRow motors against
	                  its own weight, the stop's overshoot; then 6 s of the hub's idle sway; control: Sway = false
	  "C152Mythic"    the camera held on the probe rigs: the Prism Halo's turn in 3 s, the Flame Halo's pulse and size,
	                  the Starfall trail's lag, the Void's breath; control _SetMythicRange(0)
	  "C152Hair"      CharacterSkin.Apply on a scratch rig with a carried hair: bare, Head_Crown and Head_Beanie;
	                  control: a Crown whose KitHidesHair is forced true
	  "C152Cards"     fresh Icon3D mounts: Cos_Cape_Starfall's back toward the camera, Cos_Head_StargazerHat's 8 box
	                  corners inside its viewport; control _SetBackOutSlots({})
	  "C152Cull"      UIKit._SetPhone(true) and the camera 100, then 60 studs from the WearHarness probe rig in the
	                  Knight outfit, then 100 from the local rig: hidden and marked KitCulled only far, with the
	                  Torso's skin painted under it (4 or more VW_Skin Textures); near and on the local rig drawn,
	                  unmarked, no Torso skin (R2-S10-OUTFITGAP); control _SetPhone(false)
	C153 (R2-S10-FEEL, the wardrobe's feel; its server half is VoxelTest.FeelHarness, after t153Begin). Each answer has
	ok and control.failed, and every override it used is reset:
	  "C153Played"    Sfx.PlayCount deltas on card taps: Head_Beanie WearCloth, t153Begin's locked Head row its
	                  material (WearRare from Epic up), Cape_Phoenix WearCloth and WearRare, Title_Rookie TryOn; Main on
	                  the Beanie: Equip, Wear and WearCloth, Cos_Head the Beanie; control _Break("GenericTryOnSound")
	  "C153Sparkle"   stage-level Apply then Sparkle(slot, rarity): the Beanie's room burst in WearFeel.Sparkle.RoomColor
	                  (fix round 1), Cape_Phoenix's and Head_PrismHalo's WearSparkle boxes, the room budget, none under
	                  reduced motion; control WardrobeStage._SetBreak("SparkleAnyRarity")
	  "C153Motion"    stage-level Apply(slot, id, true) and AnimationPlayer.DebugTryOn: the Beanie's drop, Cape_Starfall's
	                  rows by the formula, the Knight outfit from the shoulders down, none under the match look; control
	                  UIKit._SetReduced(true)
	  "FlatOff"       Wardrobe._SetFlatCards(false) until "FlatDefault" (R2-S10-ROOMTEX's Test 7 A/B): every kit card mounts
	  "FlatDefault"   Wardrobe._SetFlatCards(nil): the Theme row again
	C134 (Slice 11's effects; its server half is VoxelTest.FxHarness, after t134Begin; the town's readings are
	Controllers.FxProbe's):
	  "C134Room"      the room's previews: the Effects group's KillFx cards (one CosFx_Kill_ set on Terrain at the floor
	                  point under Anchor_Dummy, from the row's template; a re-tap replays), Aura cards (CosFx_Aura on the
	                  clone's root), WinFx cards (CosFx_Win_ on it), each Aura and WinFx card's volumes (R2-S11-MOTEPOINT:
	                  CosmeticFx._HoldersOf on the clone holds exactly its template's joiners, each part's emitter with
	                  CosFx.Volume's Shape and ShapePartial and its Size, within VOLUME_EPSILON), Trail_Void on the lap
	                  (its textured ribbon and stream) and Head_PrismHalo (its effect Full, and its lead, the Corona,
	                  driven by CosmeticFx's clock: Rate 0, Enabled, its Full rate as its DrivenRate within RATE_EPSILON,
	                  its first card out within PREVIEW_WAIT; R2-S11-QUALITYTHIN); the town paused and the room's live
	                  particles (CosmeticFx's and the try-on sparkles) within the cap at every sample; no
	                  Locker_Equip; on close no CosFx_ instance under the camera or on Terrain, no clone, Debug().room 0,
	                  Debug().volumes room and shots 0 and the town back within RESUME_WAIT; control
	                  WardrobeStage._SetBreak("KeepFx", true): the previews and their volumes outlive the close
	With Theme.KitArt on, a try-on of a KillFx, Aura or WinFx row shows as its room preview (C133TryOn), and a Drop Trail
	row with a template shows as that template's ribbon: its Texture and width, white (C133TryOn).
	C133TryOn, C133KitOnly and C133Parity read the clone after a try-on's load and motion have ended (motionDone; the
	load is FEEL fix round 1's: a card's piece goes on once its content has loaded). "State" carries WardrobeStage's
	Debug().load (Wardrobe.Debug's load): the try-ons still loading and the last swap's wait, statuses and frames.
	Every answer carries its id. TryOn and Wear carry server-clock windows (workspace:GetServerTimeNow) for the
	harness's Locker_Equip log; Parity carries the equipped Cos_* it read the clone under.
]]

local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local ClassKits = require(Shared:WaitForChild("ClassKits"))
local Config = require(Shared:WaitForChild("Config"))
local CosFx = require(Shared:WaitForChild("CosFx"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Net = require(Shared:WaitForChild("Net"))
local NameTag = require(Shared:WaitForChild("NameTag"))
local Theme = require(Shared:WaitForChild("Theme"))
local WardrobeRules = require(Shared:WaitForChild("WardrobeRules"))
local Wear = require(Shared:WaitForChild("Wear"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local HubLighting: any = if Theme.Polish.Enabled
	then require(script.Parent:WaitForChild("HubLighting"))
	else nil

local player = Players.LocalPlayer
local META = Config.Meta
local COS = META.Cosmetics
local ROOM = Theme.Wardrobe
local ATTR = ROOM.Attributes
local COPY = META.Wardrobe.Copy
local CUTSCENE_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local LOCKER = META.Wardrobe.Panels.Locker
local EXIT_ATTRIBUTE = "C133Exit" -- the server harness writes "Q" here during t133Exits
-- Waits and tolerances for the readings (test code: none of these is a game tunable).
local SETTLE = 0.5
local CUT_READ = 0.3
local OPEN_TIMEOUT = 3
local CLOSE_TIMEOUT = 3
local TURN_WAIT = 0.8
local KEY_SECONDS = 0.5
local TRY_WAIT = 0.4
local CONFIRM_WAIT = 2.5
local SAMPLE_SECONDS = 1
local REOPEN_TIMEOUT = 20
local CF_EPSILON = 0.001
local TURN_EPSILON = 1
local KEY_TURN = 60
local KEY_EPSILON = 10
local LAP_MIN = 8
local LAP_CONTROL_MAX = 1
local RADIUS_EPSILON = 0.5
local DIFFERENCES_MIN = 5
local HEIGHT_EPSILON = 0.5 -- px: PH-2's column height against its row
local TAB_EPSILON = 0.5 -- px: PH-2b's tab widths against their rows
local UNDERLINE_EPSILON = 2 -- px: PH-2b's tab underline centre against the chosen tab's
local TAB_RAIL_PREFIX = "TabRail_" -- UIKit.SelectTab's underline rail beside a strip: TabRail_<strip name>.Underline
-- C134 (Slice 11): a preview's wait after a tap, a floor point's tolerance in studs, and how long the town may take to
-- resume after the room closes.
local PREVIEW_WAIT = 0.3
local SPOT_EPSILON = 0.01
local WIDTH_EPSILON = 0.001
local RESUME_WAIT = 0.5
local SAMPLE_GAP = 0.1
-- A probe equip waits out the server's Locker_Equip gap first, as the room's paced queue does.
local EQUIP_GAP = (META.Remote.Gaps.Locker_Equip or META.Remote.Gaps.Default)
	+ ROOM.WearAll.GapMargin

export type Deps = {
	Wardrobe: any?,
	Open: (string) -> (),
	Close: () -> (),
	OpenName: () -> string?,
}

local WardrobeProbe = {}

local deps: Deps? = nil
local armed = false
local exits: { { [string]: any } } = {}
local armSnapshot: { [string]: any }? = nil
local beforeOpen: { [string]: any }? = nil
local exitConnection: RBXScriptConnection? = nil

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function room(): any
	local d = deps
	return if d then d.Wardrobe else nil
end

local function playerGui(): Instance?
	return player:FindFirstChildOfClass("PlayerGui")
end

local function find(root: Instance?, path: string): Instance?
	local node = root
	for part in string.gmatch(path, "[^%.]+") do
		if not node then
			return nil
		end
		node = node:FindFirstChild(part)
	end
	return node
end

local function locker(): Instance?
	return find(playerGui(), "HubPanels." .. LOCKER)
end

local function visible(inst: Instance?): boolean
	return inst ~= nil and inst:IsA("GuiObject") and inst.Visible
end

-- A label's text, lower case: UIKit.SetText upper-cases a Title-font label, so readings compare without case.
local function textOf(inst: Instance?): string
	if not inst then
		return ""
	end
	local label = inst:FindFirstChild("Label")
	local target = if inst:IsA("GuiButton") and label then label else inst
	return string.lower(
		if target:IsA("TextLabel") or target:IsA("TextButton") then target.Text else ""
	)
end

local function says(inst: Instance?, text: string): boolean
	return textOf(inst) == string.lower(text)
end

-- The clock the server harness's Locker_Equip log keeps (windows in the evidence).
local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function waitUntil(test: () -> boolean, seconds: number): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait()
	end
	return test()
end

local function camera(): Camera
	return workspace.CurrentCamera
end

local function cfEq(a: CFrame, b: CFrame): boolean
	return a:FuzzyEq(b, CF_EPSILON)
end

local function cfList(cf: CFrame): { number }
	local list = {}
	for _, n in { cf:GetComponents() } do
		table.insert(list, math.floor(n * 10000 + 0.5) / 10000)
	end
	return list
end

local function cameraState(): { [string]: any }
	local cam = camera()
	return {
		Type = cam.CameraType,
		Subject = cam.CameraSubject,
		Fov = cam.FieldOfView,
		CFrame = cam.CFrame,
		Focus = cam.Focus,
	}
end

local function stage(): Instance?
	return camera():FindFirstChild(ROOM.AssetName)
end

local function clone(): Model?
	local s = stage()
	local c = if s then s:FindFirstChild(ROOM.CloneName) else nil
	return if c and c:IsA("Model") then c else nil
end

-- R2-S10-FEEL: a try-on lifts or folds the clone's piece for up to WearFeel.Motion.MaxSeconds, and (fix round 1) a
-- card's piece goes on only once its content has loaded, up to WearFeel.Load.MaxSeconds after the tap. A reading of
-- its worn transforms waits for both to end, never longer than the two plus MOTION_SLACK. AnimationPlayer and
-- WardrobeStage are required here, on first use, so the probe's load order is unchanged.
local MOTION_SLACK = 0.1

local function motionDone()
	local c = clone()
	local animation = require(script.Parent:WaitForChild("AnimationPlayer")) :: any
	local wardrobeStage = require(script.Parent:WaitForChild("WardrobeStage")) :: any
	if not c or type(animation.DebugTryOn) ~= "function" then
		return
	end
	waitUntil(function()
		local load = wardrobeStage.Debug().load
		if load and load.busy then
			return false
		end
		local t = animation.DebugTryOn(c)
		return t == nil or t.active ~= true
	end, ROOM.WearFeel.Load.MaxSeconds + ROOM.WearFeel.Motion.MaxSeconds + MOTION_SLACK)
end

local function countClones(): number
	local n = 0
	for _, inst in workspace:GetDescendants() do
		if inst.Name == ROOM.CloneName and inst:IsA("Model") then
			n += 1
		end
	end
	return n
end

local function root(): BasePart?
	local character = player.Character
	local r = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if r and r:IsA("BasePart") then r else nil
end

local function owns(): boolean
	local w = room()
	return w ~= nil and w.Owns()
end

local function isOpen(): boolean
	local w = room()
	return w ~= nil and w.Debug().state == "Open"
end

local function closeRoom()
	local d = deps
	if d and owns() then
		d.Close()
		waitUntil(function()
			return not owns()
		end, CLOSE_TIMEOUT)
		task.wait(SETTLE)
	end
end

local function openRoom(): boolean
	local d = deps
	if not d then
		return false
	end
	if isOpen() then
		return true
	end
	d.Open(LOCKER)
	local ok = waitUntil(isOpen, OPEN_TIMEOUT)
	task.wait(SETTLE)
	return ok
end

local function view(): { [string]: any }?
	local ok, meta = pcall(function()
		return require(script.Parent:WaitForChild("Meta")) :: any
	end)
	return if ok and meta then meta.Get() else nil
end

local function owned(id: string): boolean
	local row = COS.Rows[id]
	local v = view()
	return row ~= nil and (row.Free == true or (v ~= nil and v.Owned.Cosmetics[id] == true))
end

local function cos(slot: string): string
	local id = player:GetAttribute("Cos_" .. slot)
	return if type(id) == "string" then id else ""
end

local function flags(): { [string]: any }
	return {
		DevSale = player:GetAttribute(META.ClassKits.DevSaleAttribute) == true,
		DevBundleSale = player:GetAttribute(META.ClassKits.DevBundleSaleAttribute) == true,
	}
end

local function act(action: string, arg: any?): any
	local w = room()
	return if w then w._Act(action, arg) else false
end

local function breakRule(name: string, on: boolean)
	local w = room()
	if w then
		w._Break(name, on)
	end
end

local function stageTurn(): number
	local s = stage()
	local turn = if s then s:GetAttribute(ATTR.Turn) else nil
	return if type(turn) == "number" then turn else 0
end

local function lockerSnapshot(): { [string]: string }
	local panel = locker()
	local out: { [string]: string } = {}
	if not panel or not panel:IsA("GuiObject") then
		return out
	end
	out.AnchorPoint = tostring(panel.AnchorPoint)
	out.Position = tostring(panel.Position)
	out.Size = tostring(panel.Size)
	out.BackgroundTransparency = tostring(panel.BackgroundTransparency)
	out.Visible = tostring(panel.Visible)
	local stroke = panel:FindFirstChildOfClass("UIStroke")
	out.Stroke = if stroke then tostring(stroke.Enabled) else "none"
	local constraint = panel:FindFirstChildOfClass("UISizeConstraint")
	out.Constraint = if constraint
		then tostring(constraint.MinSize) .. tostring(constraint.MaxSize)
		else "none"
	local scale = panel:FindFirstChildOfClass("UIScale")
	out.Scale = if scale then tostring(scale.Scale) else "none"
	for _, name in { "TitleBar", "Body", "StudOverlay", "TitleBarFill", "HeaderLine" } do
		local child = panel:FindFirstChild(name)
		out[name] = if child and child:IsA("GuiObject") then tostring(child.Visible) else "none"
	end
	out.Layout = tostring(panel:GetAttribute(ATTR.Layout))
	out.Sheet = tostring(panel:GetAttribute(ATTR.Sheet))
	return out
end

local function sameSnapshot(a: { [string]: string }, b: { [string]: string }): (boolean, { string })
	local diffs: { string } = {}
	for key, value in a do
		if b[key] ~= value then
			table.insert(diffs, key)
		end
	end
	return #diffs == 0, diffs
end

local function encode(out: { [string]: any }): string
	return HttpService:JSONEncode(out)
end

-- ─── C133Off / C133Off114 ──────────────────────────────────────────────────

-- Roblox's PlayerList: the room hides it while open and puts its prior state back on every exit.
local function playerListOn(): boolean
	local ok, on = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList)
	return ok and on == true
end

local function lockerReading(cameraBefore: CFrame): { [string]: any }
	local panel = locker()
	local seen = if panel then panel:FindFirstChild("SeenByOthers", true) else nil
	local world = if seen then seen:FindFirstChild("PreviewWorld") else nil
	local models = 0
	for _, child in if world then world:GetChildren() else {} do
		if child:IsA("Model") then
			models += 1
		end
	end
	local grid = if panel then panel:FindFirstChild("ItemGrid", true) else nil
	local oldCards, roomCards = 0, 0
	for _, card in if grid then grid:GetChildren() else {} do
		local state = card:FindFirstChild("State")
		if says(state, "Tap to wear") or says(state, "Equipped") then
			oldCards += 1
		elseif says(state, COPY.Owned) or says(state, COPY.Wearing) then
			roomCards += 1
		end
	end
	return {
		bodyVisible = visible(find(panel, "Body")),
		previewModels = models,
		cameraCustom = camera().CameraType == Enum.CameraType.Custom,
		cameraUnchanged = cfEq(camera().CFrame, cameraBefore),
		clones = countClones(),
		stage = stage() ~= nil,
		roomHidden = not visible(find(panel, "WardrobeList")) and not visible(
			find(panel, "StageControls")
		) and not visible(find(panel, "WardrobeOffer")),
		oldCards = oldCards,
		roomCards = roomCards,
		playerList = playerListOn(),
	}
end

local function offPass(r: { [string]: any }): boolean
	return r.bodyVisible
		and r.previewModels == 1
		and r.cameraCustom
		and r.cameraUnchanged
		and r.clones == 0
		and not r.stage
		and r.roomHidden
		and r.oldCards > 0
		and r.roomCards == 0
		and r.playerListUntouched == true
end

local function watchCutsceneAttribute(): () -> number
	local writes = 0
	local connection = player:GetAttributeChangedSignal(CUTSCENE_ATTRIBUTE):Connect(function()
		writes += 1
	end)
	return function(): number
		connection:Disconnect()
		return writes
	end
end

local function todaysLocker(): ({ [string]: any }, number)
	local d = deps :: Deps
	local cameraBefore = camera().CFrame
	local listBefore = playerListOn()
	local stop = watchCutsceneAttribute()
	d.Open(LOCKER)
	task.wait(SETTLE)
	local reading = lockerReading(cameraBefore)
	d.Close()
	task.wait(SETTLE)
	-- today's Locker never touches the PlayerList: the same before, while open and after
	reading.playerListUntouched = reading.playerList == listBefore and playerListOn() == listBefore
	return reading, stop()
end

local function c133Off(): string
	local w = room()
	if not w then
		return encode({ ok = false, why = "the room module is not loaded (Theme.Wardrobe off)" })
	end
	closeRoom()
	w._SetEnabled(false)
	local off, writes = todaysLocker()
	w._SetEnabled(nil)
	-- The control: the same readings with the room on must differ in at least DIFFERENCES_MIN.
	local cameraBefore = camera().CFrame
	openRoom()
	local on = lockerReading(cameraBefore)
	closeRoom()
	local differences = 0
	for key, value in off do
		if on[key] ~= value then
			differences += 1
		end
	end
	return encode({
		ok = offPass(off) and writes == 0 and differences >= DIFFERENCES_MIN,
		real = off,
		cutsceneWrites = writes,
		control = on,
		differences = differences,
	})
end

local function c133Off114(): string
	local loaded = room() ~= nil
	if loaded then
		closeRoom()
	end
	local reading, writes = todaysLocker()
	return encode({
		ok = not loaded and offPass(reading) and writes == 0,
		wardrobeLoaded = loaded,
		themeEnabled = ROOM.Enabled,
		real = reading,
		cutsceneWrites = writes,
	})
end

-- ─── C133Open ──────────────────────────────────────────────────────────────

local function openReading(): { [string]: any }
	local s = stage()
	local pivot = if s and s:IsA("Model") then s:GetPivot().Position else Vector3.zero
	local c = clone()
	local anchor = if s then s:FindFirstChild("Anchor_Clone") else nil
	local cloneRoot = if c then c:FindFirstChild("HumanoidRootPart") else nil
	local atAnchor = false
	if anchor and anchor:IsA("BasePart") and cloneRoot and cloneRoot:IsA("BasePart") then
		local want = anchor.Position + Vector3.yAxis * CharacterRig.RootCenterY()
		atAnchor = (cloneRoot.Position - want).Magnitude < RADIUS_EPSILON
	end
	local head = if c then c:FindFirstChild("Head") else nil
	local tag = if head then head:FindFirstChild(ROOM.Tag.Name) else nil
	local described = NameTag.Describe(tag)
	local titleRow = COS.Rows[cos("Title")]
	local wantTitle = if titleRow then titleRow.Name else "none"
	local titleText = described[ROOM.Tag.TitleLabel .. ".Text"] or "none"
	local hud = find(playerGui(), "HubHud")
	local panel = locker()
	local lighting = if HubLighting then HubLighting.State().state else nil
	local r = root()
	return {
		scriptable = camera().CameraType == Enum.CameraType.Scriptable,
		stageAt = (pivot - ROOM.StagePosition).Magnitude < CF_EPSILON * 10,
		clones = countClones(),
		cloneAtAnchor = atAnchor,
		hudHidden = hud ~= nil and hud:IsA("ScreenGui") and not hud.Enabled,
		touchOff = GuiService.TouchControlsEnabled == false,
		stageAway = player:GetAttribute(CUTSCENE_ATTRIBUTE) == true,
		lighting = lighting,
		lightingCutscene = lighting
			== (if META.Hub.World then META.Hub.World.Lighting.Cutscene else nil),
		rootAnchored = r ~= nil and r.Anchored,
		layout = if panel then panel:GetAttribute(ATTR.Layout) else nil,
		titleBarHidden = not visible(find(panel, "TitleBar")),
		bodyHidden = not visible(find(panel, "Body")),
		tagEnabled = described.Enabled == "true",
		title = titleText,
		titleOk = titleText == wantTitle,
		playerListHidden = not playerListOn(),
	}
end

local function openPass(r: { [string]: any }): boolean
	return r.scriptable
		and r.stageAt
		and r.clones == 1
		and r.cloneAtAnchor
		and r.hudHidden
		and r.touchOff
		and r.stageAway
		and r.lightingCutscene
		and r.rootAnchored
		and r.layout == "Side"
		and r.titleBarHidden
		and r.bodyHidden
		and r.tagEnabled
		and r.titleOk
		and r.playerListHidden
end

local function c133Open(): string
	local d = deps
	if not room() or not d then
		return encode({ ok = false, why = "the room module is not loaded" })
	end
	closeRoom()
	breakRule("NoCut", true)
	d.Open(LOCKER)
	waitUntil(isOpen, OPEN_TIMEOUT)
	task.wait(CUT_READ)
	local controlCustom = camera().CameraType ~= Enum.CameraType.Scriptable
	closeRoom()
	breakRule("NoCut", false)
	d.Open(LOCKER)
	local opened = waitUntil(isOpen, OPEN_TIMEOUT)
	task.wait(CUT_READ)
	local real = openReading()
	return encode({
		ok = controlCustom and opened and openPass(real),
		control = { cameraStayedCustom = controlCustom },
		real = real,
	})
end

-- ─── C133Turn ──────────────────────────────────────────────────────────────

local function cloneYaw(): number?
	local s = stage()
	local origin = if s then s:FindFirstChild("Origin") else nil
	local c = clone()
	local r = if c then c:FindFirstChild("HumanoidRootPart") else nil
	if not origin or not origin:IsA("BasePart") or not r or not r:IsA("BasePart") then
		return nil
	end
	local look = origin.CFrame:VectorToObjectSpace(r.CFrame.LookVector)
	return math.deg(math.atan2(-look.X, -look.Z))
end

local function angleGap(a: number, b: number): number
	return math.abs((a - b + 180) % 360 - 180)
end

local function c133Turn(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	act("Chip", META.Wardrobe.DefaultChip)
	task.wait(TURN_WAIT)
	breakRule("CameraTurns", true)
	local camBefore = camera().CFrame
	act("Turn", 200)
	task.wait(TURN_WAIT)
	local controlMoved = not cfEq(camera().CFrame, camBefore)
	breakRule("CameraTurns", false)
	act("Chip", META.Wardrobe.DefaultChip) -- the shot again, from its own camera
	act("Front")
	task.wait(TURN_WAIT)
	local start = stageTurn()
	local camStill = camera().CFrame
	act("Turn", 200)
	task.wait(TURN_WAIT)
	local dragged = stageTurn() - start
	local yaw = cloneYaw()
	local yawOk = yaw ~= nil and angleGap(yaw, stageTurn()) <= TURN_EPSILON
	local cameraStill = cfEq(camera().CFrame, camStill)
	local buttons = {}
	for _, pair in
		{ { "Side", ROOM.Turn.Side }, { "Back", ROOM.Turn.Back }, { "Front", ROOM.Turn.Front } }
	do
		act(pair[1])
		local reached = waitUntil(function()
			return math.abs(stageTurn() - pair[2]) <= TURN_EPSILON
		end, ROOM.Turn.ButtonSeconds + 0.1)
		buttons[pair[1]] = reached
	end
	task.wait(SETTLE)
	local keyStart = stageTurn()
	act("Key", "Right")
	task.wait(KEY_SECONDS)
	act("Key", "")
	local keyTurn = stageTurn() - keyStart
	local w = room()
	local ticks = if w then w.Debug().ticksPerSecondMax else 0
	act("Front")
	local real = {
		dragged = dragged,
		yawOk = yawOk,
		cameraStill = cameraStill,
		buttons = buttons,
		keyTurn = keyTurn,
		ticksPerSecondMax = ticks,
	}
	return encode({
		ok = controlMoved
			and math.abs(dragged - 200 * ROOM.Turn.DegreesPerPixel) <= TURN_EPSILON
			and yawOk
			and cameraStill
			and buttons.Side
			and buttons.Back
			and buttons.Front
			and math.abs(keyTurn - KEY_TURN) <= KEY_EPSILON
			and ticks <= ROOM.Turn.TicksPerSecondMax,
		control = { cameraMoved = controlMoved },
		real = real,
	})
end

-- ─── C133TryOn ─────────────────────────────────────────────────────────────

local function chipsShown(): { string }
	local v = view()
	local list = {}
	for _, g in META.Wardrobe.Groups do
		for _, slot in g.Chips do
			if WardrobeRules.ChipShown(slot, v, flags()) then
				table.insert(list, slot)
			end
		end
	end
	return list
end

local function rowsFor(slot: string): (any, any)
	local v = view()
	local ownedRow, lockedRow = nil, nil
	for _, row in COS.List do
		if row.Slot == slot and v and ClassKits.ShowsInRoom(row, v, flags()) then
			local mine = owned(row.Id)
			if mine and not ownedRow and cos(slot) ~= row.Id then
				ownedRow = row
			elseif not mine and not lockedRow then
				lockedRow = row
			end
		end
	end
	return ownedRow, lockedRow
end

local function feedText(row: any): string
	local text = if row and row.Text then row.Text else COS.DefaultKillLine
	text = string.gsub(text, (string.gsub(META.Wardrobe.Feed.Killer, "%p", "%%%0")), function()
		return player.DisplayName
	end)
	text = string.gsub(text, (string.gsub(META.Wardrobe.Feed.VictimToken, "%p", "%%%0")), function()
		return META.Wardrobe.Feed.Victim
	end)
	return text
end

-- Slice 11: the effects controller (it loads with Theme.KitArt on; required here on first use).
local function fxApi(): any
	return require(script.Parent:WaitForChild("CosmeticFx")) :: any
end

local FX_PREFIX = Theme.Fx.Cos.Prefix
local VOLUME_PREFIX = FX_PREFIX .. "Volume_" -- CosmeticFx's volume parts (R2-S11-MOTEPOINT), then the Attachment's name
local VOLUME_EPSILON = 0.001 -- studs, and ShapePartial: a volume part against its CosFx.Volume plan
local RATE_EPSILON = 0.001 -- a driven lead's DrivenRate against its template's rate (R2-S11-QUALITYTHIN)
local LEAD = Theme.Fx.Cos.Lead -- the lead kinds CosmeticFx's clock emits, and the attribute it writes

-- Slice 11: an effect slot's room preview of this row is playing (Controllers.CosmeticFx's room entries and shots).
local function previewPlays(slot: string, id: string): boolean
	local ok, d = pcall(function()
		return fxApi().Debug()
	end)
	if not ok or type(d) ~= "table" then
		return false
	end
	for _, entry in d.entries do
		if entry.room and entry.kind == slot and entry.id == id and entry.tier ~= "Off" then
			return true
		end
	end
	return false
end

-- Where a try-on of this row shows on the clone or the stage, and whether it does.
local function shows(row: any): boolean
	local c = clone()
	if not c then
		return false
	end
	local slot = row.Slot
	local wornName = Wear.WornName(slot)
	if wornName then
		if not Wear.Template(row.Id) then
			return true -- "Model coming": no piece is the right answer, C133KitOnly reads it
		end
		local piece = c:FindFirstChild(wornName)
		return piece ~= nil and piece:GetAttribute(Theme.KitArt.Attributes.Key) == row.Id
	elseif table.find(COS.LookSlots, slot) then
		return c:GetAttribute("Look" .. slot) == row.Id
	end
	local head = c:FindFirstChild("Head")
	local tag = if head then head:FindFirstChild(ROOM.Tag.Name) else nil
	if slot == "NameColor" then
		local label = if tag then tag:FindFirstChild(ROOM.Tag.NameLabel) else nil
		return label ~= nil
			and label:IsA("TextLabel")
			and row.Color ~= nil
			and label.TextColor3 == row.Color
	elseif slot == "Title" then
		local label = if tag then tag:FindFirstChild(ROOM.Tag.TitleLabel) else nil
		return label ~= nil and label:IsA("TextLabel") and label.Text == row.Name
	elseif slot == "Frame" then
		local s = stage()
		local gui = if s then s:FindFirstChildWhichIsA("SurfaceGui", true) else nil
		local rowFrame = if gui then gui:FindFirstChild("Row" .. ROOM.Board.YouRow) else nil
		local stroke = if rowFrame then rowFrame:FindFirstChildWhichIsA("UIStroke") else nil
		return stroke ~= nil and stroke.Enabled and stroke.Color == row.Color
	elseif slot == "KillMessage" then
		return says(find(locker(), "StageControls.FeedLine"), feedText(row))
	elseif slot == "DropTrail" then
		local r = c:FindFirstChild("HumanoidRootPart")
		local trail = if r then r:FindFirstChild(ROOM.Wear.Trail.Name) else nil
		if not trail or not trail:IsA("Trail") then
			return false
		end
		local keys = trail.Color.Keypoints
		-- Slice 11: a row with a template wears that template's ribbon (white, textured, its rarity's width).
		local look = CosFx.TrailLook(row.Id)
		if look and look.Texture ~= "" then
			local a0, a1 = trail.Attachment0, trail.Attachment1
			local width = if a0 and a1 then (a0.Position - a1.Position).Magnitude else -1
			local white = Color3.new(1, 1, 1)
			return trail.Texture == look.Texture
				and math.abs(width - look.Width) <= WIDTH_EPSILON
				and keys[1].Value == white
				and keys[#keys].Value == white
		end
		local c1 = row.Color or ROOM.Wear.Trail.DefaultColor
		return keys[1].Value == c1 and keys[#keys].Value == (row.Color2 or c1)
	elseif slot == "KillFx" or slot == "Aura" or slot == "WinFx" then
		return previewPlays(slot, row.Id) -- Slice 11: its preview plays on its own chip
	end
	return false
end

local function cosSnapshot(): { [string]: string }
	local out: { [string]: string } = {}
	for _, slot in META.Slots do
		out[slot] = cos(slot)
	end
	return out
end

local function equip(slot: string, id: string)
	task.wait(EQUIP_GAP)
	Net.Get("Locker_Equip"):FireServer(slot, if id == "" then false else id)
	waitUntil(function()
		return cos(slot) == id
	end, CONFIRM_WAIT)
end

local function c133TryOn(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	local w = room()
	local trayBefore = table.clone(w.Debug().tryOns)
	-- The control: a try-on that equips. One owned, wearable, unworn row; it is put back after.
	local controlEquipped = false
	local controlFires = 0
	local controlFrom = serverNow()
	for _, slot in { "Head", "Cape", "Title", "Frame", "KillMessage", "DropTrail", "NameColor" } do
		local ownedRow = rowsFor(slot)
		if ownedRow then
			local was = cos(slot)
			local firesBefore = w.Debug().fires
			breakRule("TryOnEquips", true)
			act("Card", ownedRow.Id)
			breakRule("TryOnEquips", false)
			controlEquipped = waitUntil(function()
				return cos(slot) == ownedRow.Id
			end, CONFIRM_WAIT)
			controlFires = w.Debug().fires - firesBefore
			act("TrayRemove", slot)
			equip(slot, was)
			break
		end
	end
	task.wait(SETTLE)
	local controlTo = serverNow()
	local before = cosSnapshot()
	local from = serverNow()
	local firesBefore = w.Debug().fires
	local results: { [string]: any } = {}
	local all = true
	for _, slot in chipsShown() do
		act("Chip", slot)
		task.wait(TRY_WAIT)
		local ownedRow, lockedRow = rowsFor(slot)
		local entry: { [string]: any } = {}
		for kind, row in { owned = ownedRow, locked = lockedRow } do
			act("Card", row.Id)
			task.wait(TRY_WAIT)
			motionDone()
			local ok = shows(row)
			if slot == "Hair" or slot == "Eyes" then
				local c = clone()
				ok = ok and c ~= nil and c:FindFirstChild(META.Character.HatName) == nil
			end
			entry[kind] = { id = row.Id, shows = ok }
			all = all and ok
			act("TrayRemove", slot)
		end
		results[slot] = entry
	end
	-- The hat comes back after the Hair and Eyes chips.
	act("Chip", "Head")
	task.wait(TRY_WAIT)
	local c = clone()
	local hatBack = cos("Head") == ""
		or (c ~= nil and c:FindFirstChild(META.Character.HatName) ~= nil)
	for _, id in trayBefore do
		act("Card", id) -- the try-ons that were there before come back
	end
	local fires = w.Debug().fires - firesBefore
	local to = serverNow()
	local unchanged = sameSnapshot(before, cosSnapshot())
	return encode({
		ok = controlEquipped and all and hatBack and fires == 0 and unchanged,
		control = {
			equipped = controlEquipped,
			fires = controlFires,
			window = { from = controlFrom, to = controlTo },
		},
		real = {
			chips = results,
			hatBack = hatBack,
			fires = fires,
			cosUnchanged = unchanged,
			window = { from = from, to = to },
			cos = before,
		},
	})
end

-- ─── C133KitOnly ───────────────────────────────────────────────────────────

local function voxelPieces(): number
	local s = stage()
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = if assets then assets:FindFirstChild(Theme.KitArt.FallbackFolder) else nil
	local meshIds: { [string]: boolean } = {}
	for _, template in if models then models:GetChildren() else {} do
		local name = template.Name
		if
			template:IsA("MeshPart")
			and (string.sub(name, 1, 5) == "Head_" or string.sub(name, 1, 9) == "CapeMesh_")
		then
			meshIds[template.MeshId] = true
		end
	end
	local count = 0
	for _, part in if s then s:GetDescendants() else {} do
		if part:IsA("BasePart") then
			local name = part.Name
			local voxelName = string.sub(name, 1, 5) == "Head_"
				or string.sub(name, 1, 9) == "CapeMesh_"
			local voxelMesh = part:IsA("MeshPart") and meshIds[part.MeshId] == true
			if voxelName or voxelMesh then
				count += 1
			end
		end
	end
	return count
end

local function kitPiece(slot: string, id: string): boolean
	local c = clone()
	local name = Wear.WornName(slot)
	local piece = if c and name then c:FindFirstChild(name) else nil
	if
		not piece
		or not piece:IsA("Model")
		or piece:GetAttribute(Theme.KitArt.Attributes.Key) ~= id
	then
		return false
	end
	local attrs = Theme.KitArt.Attributes
	return piece:GetAttribute(attrs.StandIn) == true
		or type(piece:GetAttribute(attrs.Digest)) == "string"
end

local function c133KitOnly(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local wearables = if assets then assets:FindFirstChild("Wearables") else nil
	local beanie = if wearables then wearables:FindFirstChild("Head_Beanie") else nil
	-- The control: Head_Beanie's template renamed on this client only.
	local controlFlagged = false
	local controlDetail: { [string]: any } = {}
	if beanie then
		local name = beanie.Name
		beanie.Name = name .. "_Probe"
		act("Chip", "Head")
		act("Card", "Head_Beanie")
		task.wait(TRY_WAIT)
		local c = clone()
		local noHat = c ~= nil and c:FindFirstChild(META.Character.HatName) == nil
		local stateLabel =
			find(locker(), "WardrobeList.CardGrid." .. ROOM.Cards.Prefix .. "Head_Beanie.State")
		local state = textOf(stateLabel)
		local warned = table.find(KitAssets.Debug().warned, "Head_Beanie") ~= nil
		controlFlagged = noHat and says(stateLabel, COPY.ModelComing) and warned
		controlDetail = { noHat = noHat, state = state, warned = warned }
		act("TrayRemove", "Head")
		beanie.Name = name
	end
	local worn: { [string]: boolean } = {}
	local all = true
	local devSale = META.ClassKits.DevSaleAttribute
	for _, slot in { "Head", "Cape", "Outfit" } do
		-- A Kit outfit shows in the room only to an owner or under the Studio DevSale flag: with no Outfit row
		-- showing, the flag goes on for this pass, on this client only, and back as it was after (an error too).
		local wasDevSale = player:GetAttribute(devSale)
		local forced = false
		if slot == "Outfit" then
			forced = true
			for _, row in COS.List do
				if row.Slot == slot and ClassKits.ShowsInRoom(row, view(), flags()) then
					forced = false
					break
				end
			end
		end
		if forced then
			player:SetAttribute(devSale, true)
			task.wait(TRY_WAIT)
		end
		local passed, passError = pcall(function()
			act("Chip", slot)
			task.wait(TRY_WAIT)
			for _, row in COS.List do
				if row.Slot == slot and ClassKits.ShowsInRoom(row, view(), flags()) then
					act("Card", row.Id)
					task.wait(TRY_WAIT)
					motionDone()
					local ok = kitPiece(slot, row.Id)
					worn[row.Id] = ok
					all = all and ok
				end
			end
			act("TrayRemove", slot)
		end)
		if forced then
			player:SetAttribute(devSale, wasDevSale)
			task.wait(TRY_WAIT)
		end
		if not passed then
			error(passError, 0)
		end
	end
	local s = stage()
	local mannequin = if s then s:FindFirstChild("Mannequin") else nil
	local cape = if mannequin then mannequin:FindFirstChild(ROOM.Wear.CapeName) else nil
	local mannequinOk = cape ~= nil
		and cape:GetAttribute(Theme.KitArt.Attributes.Key) == META.Wardrobe.MannequinCape
	local voxels = voxelPieces()
	return encode({
		ok = controlFlagged and all and voxels == 0 and mannequinOk,
		control = controlDetail,
		real = { worn = worn, voxelPieces = voxels, mannequin = mannequinOk },
	})
end

-- ─── C133Parity ────────────────────────────────────────────────────────────

local function wornJson(info: any): { [string]: any }?
	if not info then
		return nil
	end
	return {
		KitKey = info.KitKey,
		Anchor = info.Anchor,
		Handle = cfList(info.Handle),
		Parts = info.Parts,
		JointC0 = if info.Joint then cfList(info.Joint.C0) else nil,
		JointC1 = if info.Joint then cfList(info.Joint.C1) else nil,
		Hinges = info.Hinges,
		Spin = info.Spin,
	}
end

local function c133Parity(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	local w = room()
	local tray = table.clone(w.Debug().tryOns)
	for _, slot in { "Head", "Cape", "Outfit", "NameColor", "Title" } do
		act("TrayRemove", slot)
	end
	task.wait(TRY_WAIT)
	motionDone()
	local c = clone()
	local worn = if c then Wear.Worn(c) else {}
	local head = if c then c:FindFirstChild("Head") else nil
	local tag = NameTag.Describe(if head then head:FindFirstChild(ROOM.Tag.Name) else nil)
	-- The control: a scratch rig whose cape joint sits 0.1 stud lower must differ.
	local scratch = CharacterRig.Build()
	local capeId = cos("Cape")
	local scratchWorn = nil
	if capeId ~= "" and Wear.Attach(scratch, "Cape", capeId) then
		local motor = scratch:FindFirstChild(Config.Anim.CapeJointName, true)
		if motor and motor:IsA("Motor6D") then
			motor.C0 = motor.C0 * CFrame.new(0, 0.1, 0)
		end
		scratchWorn = Wear.Worn(scratch).Cape
	end
	scratch:Destroy()
	local scratchDiffers = scratchWorn == nil
		or worn.Cape == nil
		or not (
			scratchWorn.Joint
			and worn.Cape.Joint
			and scratchWorn.Joint.C0:FuzzyEq(worn.Cape.Joint.C0, CF_EPSILON)
		)
	-- The phone: the clone's tag is built Enabled while the town tag is hidden (issue #5).
	UIKit._SetPhone(true)
	task.wait(SETTLE)
	local c2 = clone()
	local cloneHead = if c2 then c2:FindFirstChild("Head") else nil
	local cloneTag = if cloneHead then cloneHead:FindFirstChild(ROOM.Tag.Name) else nil
	local character = player.Character
	local townHead = if character then character:FindFirstChild("Head") else nil
	local townTag = if townHead then townHead:FindFirstChild(ROOM.Tag.Name) else nil
	local phoneClone = cloneTag ~= nil and cloneTag:IsA("BillboardGui") and cloneTag.Enabled
	local phoneTown = townTag ~= nil and townTag:IsA("BillboardGui") and not townTag.Enabled
	UIKit._SetPhone(nil)
	task.wait(SETTLE)
	for slot, id in tray do
		if
			slot == "Head"
			or slot == "Cape"
			or slot == "Outfit"
			or slot == "NameColor"
			or slot == "Title"
		then
			act("Card", id)
		end
	end
	return encode({
		ok = scratchDiffers and phoneClone and phoneTown,
		real = {
			Head = wornJson(worn.Head),
			Cape = wornJson(worn.Cape),
			Outfit = wornJson(worn.Outfit),
			Tag = tag,
			phoneCloneTagEnabled = phoneClone,
			phoneTownTagDisabled = phoneTown,
			equipped = cosSnapshot(),
		},
		control = { Cape = wornJson(scratchWorn), differs = scratchDiffers },
	})
end

-- ─── C133Wear ──────────────────────────────────────────────────────────────

local function cardSays(id: string, text: string): boolean
	return says(
		find(locker(), "WardrobeList.CardGrid." .. ROOM.Cards.Prefix .. id .. ".State"),
		text
	)
end

local function takeOff(slot: string, id: string)
	if cos(slot) ~= id then
		return
	end
	act("Chip", slot)
	act("Card", id)
	act("Secondary")
	waitUntil(function()
		return cos(slot) == ""
	end, CONFIRM_WAIT)
	task.wait(SETTLE)
end

local function wearAllIdle(): boolean
	return waitUntil(function()
		local w = room()
		return w ~= nil and not w.Debug().wearAll
	end, CONFIRM_WAIT * 2)
end

local function c133Wear(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	local w = room()
	-- Wear one.
	takeOff("Head", "Head_Beanie")
	act("Chip", "Head")
	act("Card", "Head_Beanie")
	local rings = w.Debug().ringPlays
	act("Main")
	local wornOne = waitUntil(function()
		return cos("Head") == "Head_Beanie"
	end, 1)
	task.wait(TRY_WAIT)
	local wearing = cardSays("Head_Beanie", COPY.Wearing)
	local ringed = w.Debug().ringPlays == rings + 1
	-- The control: unpaced, the second Locker_Equip lands inside the server's gap and is dropped.
	takeOff("Cape", "Cape_Red")
	takeOff("Title", "Title_Rookie")
	local unpacedFrom = serverNow()
	breakRule("WearAllUnpaced", true)
	act("Card", "Cape_Red")
	act("Card", "Title_Rookie")
	act("WearAll")
	task.wait(CONFIRM_WAIT)
	wearAllIdle()
	local controlDropped = not (cos("Cape") == "Cape_Red" and cos("Title") == "Title_Rookie")
	local unpacedTo = serverNow()
	breakRule("WearAllUnpaced", false)
	takeOff("Cape", "Cape_Red")
	takeOff("Title", "Title_Rookie")
	-- Wear all, paced, with a locked hat in the tray: the first Head row shown that this player does not own.
	local _, lockedRow = rowsFor("Head")
	local lockedHat = if lockedRow then lockedRow.Id else ""
	local pacedFrom = serverNow()
	act("Card", "Cape_Red")
	act("Card", "Title_Rookie")
	act("Card", lockedHat)
	act("WearAll")
	local both = waitUntil(function()
		return cos("Cape") == "Cape_Red" and cos("Title") == "Title_Rookie"
	end, CONFIRM_WAIT)
	wearAllIdle()
	local pacedTo = serverNow()
	local crownKept = lockedHat ~= ""
		and w.Debug().tryOns.Head == lockedHat
		and not owned(lockedHat)
	-- Take off.
	takeOff("Title", "Title_Rookie")
	local tookOff = cos("Title") == ""
	act("TrayRemove", "Head")
	return encode({
		ok = wornOne and wearing and ringed and controlDropped and both and crownKept and tookOff,
		control = {
			secondDropped = controlDropped,
			window = { from = unpacedFrom, to = unpacedTo },
		},
		real = {
			wearOne = wornOne,
			cardWearing = wearing,
			ring = ringed,
			wearAll = both,
			lockedKept = crownKept,
			lockedHat = lockedHat,
			takeOff = tookOff,
			window = { from = pacedFrom, to = pacedTo },
		},
	})
end

-- ─── C133Trail ─────────────────────────────────────────────────────────────

local function sampleLap(): (number, number, number)
	local s = stage()
	local origin = if s then s:FindFirstChild("Origin") else nil
	local travelled = 0
	local last: Vector3? = nil
	local worst = 0
	local finished = false
	local connection = RunService.Heartbeat:Connect(function()
		local c = clone()
		local r = if c then c:FindFirstChild("HumanoidRootPart") else nil
		if r and r:IsA("BasePart") then
			if last then
				travelled += (r.Position - last).Magnitude
			end
			last = r.Position
			if origin and origin:IsA("BasePart") then
				local flat = (r.Position - origin.Position) * Vector3.new(1, 0, 1)
				worst = math.max(worst, math.abs(flat.Magnitude - ROOM.Lap.Radius))
			end
		end
	end)
	task.delay(SAMPLE_SECONDS, function()
		finished = true
	end)
	waitUntil(function()
		return finished
	end, SAMPLE_SECONDS * 2)
	connection:Disconnect()
	return travelled, worst, if last then 1 else 0
end

local function trailOn(): boolean
	local c = clone()
	local r = if c then c:FindFirstChild("HumanoidRootPart") else nil
	local trail = if r then r:FindFirstChild(ROOM.Wear.Trail.Name) else nil
	if not trail or not trail:IsA("Trail") or not trail.Enabled or not r then
		return false
	end
	local a0, a1 = trail.Attachment0, trail.Attachment1
	return a0 ~= nil and a1 ~= nil and a0.Parent == r and a1.Parent == r
end

local function c133Trail(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	local trailId = cos("DropTrail")
	if trailId == "" then
		for _, row in COS.List do
			if row.Slot == "DropTrail" and owned(row.Id) then
				trailId = row.Id
				break
			end
		end
	end
	act("Chip", "DropTrail")
	if trailId ~= "" and cos("DropTrail") ~= trailId then
		act("Card", trailId)
	end
	breakRule("LapInPlace", true)
	task.wait(TRY_WAIT)
	local controlMoved = sampleLap()
	breakRule("LapInPlace", false)
	task.wait(TRY_WAIT)
	local moved, radiusGap = sampleLap()
	local trail = trailOn()
	return encode({
		ok = controlMoved < LAP_CONTROL_MAX
			and moved >= LAP_MIN
			and radiusGap <= RADIUS_EPSILON
			and trail,
		control = { moved = controlMoved },
		real = { moved = moved, radiusGap = radiusGap, trail = trail, trailId = trailId },
	})
end

-- ─── C133Phone ─────────────────────────────────────────────────────────────

local function listHeight(): number
	local list = find(locker(), "WardrobeList")
	return if list and list:IsA("GuiObject") then list.Size.Y.Offset else -1
end

local function touchButtonsHidden(): boolean
	local holder = find(playerGui(), "MatchHud.TouchActions")
	local hud = find(playerGui(), "MatchHud")
	if not holder then
		return true
	end
	return not visible(holder) or (hud ~= nil and hud:IsA("ScreenGui") and not hud.Enabled)
end

-- PH-2: the side column's own WardrobeList row (Theme.Wardrobe.Layout.Elements, Path "WardrobeList", PhoneSide).
local function sideColumnSize(): UDim2?
	for _, element in ROOM.Layout.Elements do
		local rows = if element.Path == "WardrobeList" then element.PhoneSide else nil
		if type(rows) == "table" and typeof(rows.Size) == "UDim2" then
			return rows.Size
		end
	end
	return nil
end

-- PH-2b: the chosen group tab's strip and width (Theme.Wardrobe.Layout.Chosen's PhoneSide rows); nil before PH-2b.
local function chosenTab(): (string?, number?)
	local spec = (ROOM.Layout :: any).Chosen
	if type(spec) ~= "table" or type(spec.Strip) ~= "string" or type(spec.PhoneSide) ~= "table" then
		return nil, nil
	end
	local own = spec.PhoneSide[""]
	local size = if type(own) == "table" then own.Size else nil
	return spec.Strip, if typeof(size) == "UDim2" then size.X.Offset else nil
end

-- PH-2b: a tab's own PhoneSide width (its Theme.Wardrobe.Layout.Elements row).
local function tileWidth(path: string): number?
	for _, element in ROOM.Layout.Elements do
		local rows = if element.Path == path then element.PhoneSide else nil
		if type(rows) == "table" and typeof(rows.Size) == "UDim2" then
			return rows.Size.X.Offset
		end
	end
	return nil
end

-- PH-2b: every group tab's width and whether its Label shows. ok: groupId's tab at the Chosen width with its Label
-- shown, every other tab at its own PhoneSide width with its Label hidden.
local function tabsReading(panel: Instance, groupId: string): { [string]: any }
	local strip, chosenWidth = chosenTab()
	local widths: { [string]: number } = {}
	local named: { string } = {}
	local ok = strip ~= nil and chosenWidth ~= nil
	for _, g in META.Wardrobe.Groups do
		local path = tostring(strip) .. "." .. g.Id .. META.Wardrobe.GroupTabSuffix
		local tab = find(panel, path)
		local width = if tab and tab:IsA("GuiObject") then tab.AbsoluteSize.X else -1
		local shown = visible(find(tab, "Label"))
		widths[g.Id] = width
		if shown then
			table.insert(named, g.Id)
		end
		local want = if g.Id == groupId then chosenWidth else tileWidth(path)
		ok = ok
			and want ~= nil
			and math.abs(width - want) <= TAB_EPSILON
			and shown == (g.Id == groupId)
	end
	return { group = groupId, ok = ok, widths = widths, named = named }
end

-- PH-2b: the strip's underline (UIKit.SelectTab) against a tab: the gap between their horizontal centres, and whether
-- the line lies inside its rail (the rail clips it; a rail made on another layout can hide it, look report #7: info).
local function underlineReading(
	panel: Instance,
	stripPath: string,
	tabName: string
): { [string]: any }
	local strip = find(panel, stripPath)
	local rail = if strip and strip.Parent
		then strip.Parent:FindFirstChild(TAB_RAIL_PREFIX .. strip.Name)
		else nil
	local line = find(rail, "Underline")
	local tab = find(strip, tabName)
	if
		not (rail and rail:IsA("GuiObject"))
		or not (line and line:IsA("GuiObject"))
		or not (tab and tab:IsA("GuiObject"))
	then
		return { found = false, gap = -1, inRail = false }
	end
	local lineFrom, lineTo = line.AbsolutePosition, line.AbsolutePosition + line.AbsoluteSize
	local railFrom, railTo = rail.AbsolutePosition, rail.AbsolutePosition + rail.AbsoluteSize
	return {
		found = true,
		gap = math.abs(
			(lineFrom.X + lineTo.X) / 2 - (tab.AbsolutePosition.X + tab.AbsoluteSize.X / 2)
		),
		shown = line.Visible,
		inRail = lineFrom.X >= railFrom.X - 1
			and lineFrom.Y >= railFrom.Y - 1
			and lineTo.X <= railTo.X + 1
			and lineTo.Y <= railTo.Y + 1,
	}
end

-- PH-2b: the first Meta.Wardrobe.Groups Id that is neither a nor b.
local function groupBesides(a: string, b: string?): string
	for _, g in META.Wardrobe.Groups do
		if g.Id ~= a and g.Id ~= b then
			return g.Id
		end
	end
	return a
end

-- PH-2: the side column on a phone. There is no sheet, so the Handle and a stage tap must change nothing; the TouchOn
-- control reapplies the layout through a phone flip (its Handle never does here). PH-2b: the group tabs (see the header).
local function c133PhoneSide(panel: Instance, phoneMode: string): string
	UIKit._SetPhone(true)
	task.wait(Theme.Motion.EaseCam.Duration + SETTLE) -- the flip reframes; the camera must be at rest before the reads
	local list = find(panel, "WardrobeList")
	local size = sideColumnSize()
	local content = if panel:IsA("GuiObject") then panel.AbsoluteSize.Y else -1
	local side: { [string]: any } = {
		layout = panel:GetAttribute(ATTR.Layout),
		sheetNil = panel:GetAttribute(ATTR.Sheet) == nil,
		contentHeight = content,
		listHeight = if list and list:IsA("GuiObject") then list.AbsoluteSize.Y else -1,
		wantHeight = if size then content * size.Y.Scale + size.Y.Offset else -1,
		handleShown = visible(find(panel, "WardrobeList.Handle")),
	}
	-- PH-2b: the group tabs at rest, judged once Theme has Layout.Chosen (before it they are v752's, unjudged).
	local strip = chosenTab()
	local w = room()
	local state = if w then w.Debug() else {}
	local startGroup = tostring(state.group)
	local startChip = tostring(state.chip)
	if strip then
		side.tabsStart = tabsReading(panel, startGroup)
	end
	local camBefore = camera().CFrame
	act("Handle")
	task.wait(Theme.Motion.EaseCam.Duration + TRY_WAIT)
	side.handleSheetNil = panel:GetAttribute(ATTR.Sheet) == nil
	side.handleCameraKept = cfEq(camera().CFrame, camBefore)
	act("Stage")
	task.wait(TRY_WAIT)
	side.stageSheetNil = panel:GetAttribute(ATTR.Sheet) == nil
	side.stageCameraKept = cfEq(camera().CFrame, camBefore)
	side.touchOff = GuiService.TouchControlsEnabled == false
	side.touchButtonsHidden = touchButtonsHidden()
	-- PH-2b: another group's tab takes the name and the underline slides under it (after the camera reads above). The
	-- control: with Choose skipped, a phone flip reapplies the rows and a group change names no tab. Then the start
	-- group and chip come back and the tab is named again.
	local tabControlFailed = true
	if strip then
		local target = groupBesides(startGroup)
		local other = groupBesides(startGroup, target)
		act("Group", target)
		task.wait(TRY_WAIT)
		side.tabsTarget = tabsReading(panel, target)
		side.underline = if Theme.Polish.Enabled
			then underlineReading(panel, strip, target .. META.Wardrobe.GroupTabSuffix)
			else nil
		breakRule("ChosenOff", true)
		UIKit._SetPhone(false)
		task.wait(SETTLE)
		UIKit._SetPhone(true)
		task.wait(TRY_WAIT)
		act("Group", other)
		task.wait(TRY_WAIT)
		local control = tabsReading(panel, other)
		breakRule("ChosenOff", false)
		tabControlFailed = not control.ok and #control.named == 0
		side.tabsControl = control
		act("Chip", startChip)
		task.wait(TRY_WAIT)
		side.tabsRestored = tabsReading(panel, startGroup)
	end
	-- The control: the touch buttons come back over the room.
	breakRule("TouchOn", true)
	UIKit._SetPhone(false)
	task.wait(SETTLE)
	UIKit._SetPhone(true)
	task.wait(TRY_WAIT)
	local controlTouch = GuiService.TouchControlsEnabled == true
	breakRule("TouchOn", false)
	GuiService.TouchControlsEnabled = false
	UIKit._SetPhone(nil)
	task.wait(SETTLE)
	local underline = side.underline
	local tabsPass = strip == nil
		or (
			side.tabsStart.ok
			and side.tabsTarget.ok
			and side.tabsRestored.ok
			and (underline == nil or (underline.found and underline.gap <= UNDERLINE_EPSILON))
		)
	local pass = side.layout == phoneMode
		and side.sheetNil
		and size ~= nil
		and math.abs(side.listHeight - side.wantHeight) <= HEIGHT_EPSILON
		and not side.handleShown
		and side.handleSheetNil
		and side.handleCameraKept
		and side.stageSheetNil
		and side.stageCameraKept
		and side.touchOff
		and side.touchButtonsHidden
		and tabsPass
	return encode({
		ok = pass and controlTouch and tabControlFailed,
		control = { touchOn = controlTouch, chosenOff = if strip then tabControlFailed else nil },
		real = side,
	})
end

local function c133Phone(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	-- PH-2: the configured phone layout; with PhoneMode "Sheet" (the rollback), or no row, today's reading below.
	local phoneMode = (ROOM.Layout :: any).PhoneMode
	if phoneMode == "PhoneSide" then
		return c133PhoneSide(locker() :: Instance, phoneMode)
	end
	local panel = locker() :: Instance
	UIKit._SetPhone(true)
	task.wait(SETTLE)
	local sheet = {
		layout = panel:GetAttribute(ATTR.Layout),
		sheet = panel:GetAttribute(ATTR.Sheet),
		collapsedHeight = listHeight(),
	}
	local s = stage()
	local shot = if s then s:GetAttribute(ATTR.Shot) else nil
	local camBefore = camera().CFrame
	act("Handle")
	task.wait(Theme.Motion.EaseCam.Duration + TRY_WAIT)
	sheet.expanded = panel:GetAttribute(ATTR.Sheet)
	sheet.expandedHeight = listHeight()
	sheet.shotKept = (if s then s:GetAttribute(ATTR.Shot) else nil) == shot
	sheet.reframed = not cfEq(camera().CFrame, camBefore)
	act("Stage")
	task.wait(TRY_WAIT)
	sheet.collapsedAgain = panel:GetAttribute(ATTR.Sheet)
	sheet.touchOff = GuiService.TouchControlsEnabled == false
	sheet.touchButtonsHidden = touchButtonsHidden()
	-- The control: the touch buttons come back over the room.
	breakRule("TouchOn", true)
	act("Handle")
	task.wait(TRY_WAIT)
	local controlTouch = GuiService.TouchControlsEnabled == true
	breakRule("TouchOn", false)
	GuiService.TouchControlsEnabled = false
	act("Stage")
	UIKit._SetPhone(nil)
	task.wait(SETTLE)
	local pass = sheet.layout == "Sheet"
		and sheet.sheet == "Collapsed"
		and sheet.collapsedHeight == ROOM.Layout.SheetCollapsed
		and sheet.expanded == "Expanded"
		and sheet.expandedHeight == ROOM.Layout.SheetExpanded
		and sheet.shotKept
		and sheet.reframed
		and sheet.collapsedAgain == "Collapsed"
		and sheet.touchOff
		and sheet.touchButtonsHidden
	return encode({ ok = pass and controlTouch, control = { touchOn = controlTouch }, real = sheet })
end

-- ─── C133CloseArm / C133Close ──────────────────────────────────────────────

local function recordBeforeOpen()
	local r = root()
	beforeOpen = {
		camera = cameraState(),
		touch = GuiService.TouchControlsEnabled,
		rootAnchored = if r then r.Anchored else false,
		playerList = playerListOn(),
	}
end

local function exitReading(reason: string): { [string]: any }
	local before = beforeOpen
		or {
			camera = cameraState(),
			touch = false,
			rootAnchored = false,
			playerList = playerListOn(),
		}
	local cam = camera()
	local saved = before.camera
	local panel = locker()
	local offer = find(panel, "WardrobeOffer")
	local hud = find(playerGui(), "HubHud")
	local r = root()
	local snapshot = lockerSnapshot()
	local panelOk, panelDiffs = sameSnapshot(armSnapshot or snapshot, snapshot)
	-- A match start or a respawn can swap the character while the room is open: the room then hands the camera to
	-- the new Humanoid (WardrobeStage's close), and the new root is the new owner's to anchor.
	local character = player.Character
	local subject = saved.Subject
	local swapped = not (
		subject
		and subject:IsDescendantOf(workspace)
		and (not subject:IsA("Humanoid") or subject.Parent == character)
	)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return {
		reason = reason,
		cameraType = cam.CameraType == saved.Type,
		swapped = swapped,
		cameraSubject = if swapped
			then cam.CameraSubject == humanoid
			else cam.CameraSubject == saved.Subject,
		fov = math.abs(cam.FieldOfView - saved.Fov) < CF_EPSILON,
		cframe = cfEq(cam.CFrame, saved.CFrame),
		focus = cfEq(cam.Focus, saved.Focus),
		clones = countClones(),
		stage = stage() ~= nil,
		hud = hud ~= nil
			and hud:IsA("ScreenGui")
			and hud.Enabled == (player:GetAttribute("Mode") == nil),
		touch = GuiService.TouchControlsEnabled == before.touch,
		root = reason == "died" or swapped or (r ~= nil and r.Anchored == before.rootAnchored),
		stageAway = player:GetAttribute(CUTSCENE_ATTRIBUTE) ~= true,
		playerList = playerListOn() == before.playerList,
		panel = panelOk,
		panelDiffs = panelDiffs,
		roomHidden = not visible(find(panel, "WardrobeList"))
			and not visible(find(panel, "StageControls")),
		offerHidden = not visible(offer)
			and offer ~= nil
			and offer:GetAttribute(ATTR.OfferSource) == ""
			and offer:GetAttribute(ATTR.OfferId) == "",
	}
end

local function exitPass(e: { [string]: any }): boolean
	return e.cameraType
		and e.cameraSubject
		and e.fov
		and e.cframe
		and e.focus
		and e.clones == 0
		and not e.stage
		and e.hud
		and e.touch
		and e.root
		and e.stageAway
		and e.panel
		and e.roomHidden
		and e.offerHidden
		and e.playerList
end

local function reopenSoon()
	task.spawn(function()
		local ready = waitUntil(function()
			local character = player.Character
			local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
			return armed
				and player:GetAttribute("Mode") == nil
				and humanoid ~= nil
				and humanoid.Health > 0
				and not owns()
		end, REOPEN_TIMEOUT)
		if ready and armed then
			task.wait(SETTLE)
			recordBeforeOpen()
			local d = deps
			if d then
				d.Open(LOCKER)
			end
		end
	end)
end

local function c133CloseArm(): string
	local w = room()
	if not w then
		return encode({ ok = false, why = "the room module is not loaded" })
	end
	closeRoom()
	table.clear(exits)
	armSnapshot = lockerSnapshot()
	armed = true
	w._OnClose(function(reason: string)
		if armed then
			table.insert(exits, exitReading(reason))
			reopenSoon()
		end
	end)
	if exitConnection then
		exitConnection:Disconnect()
	end
	exitConnection = player:GetAttributeChangedSignal(EXIT_ATTRIBUTE):Connect(function()
		local d = deps
		if armed and d and player:GetAttribute(EXIT_ATTRIBUTE) == "Q" then
			d.Close() -- the Q key's own path: MetaUI's closePanels
		end
	end)
	recordBeforeOpen()
	local opened = openRoom()
	-- The CloseButton exit, now; the watcher reopens after it.
	act("Close")
	waitUntil(function()
		return #exits >= 1
	end, CLOSE_TIMEOUT)
	waitUntil(isOpen, REOPEN_TIMEOUT)
	return encode({ ok = opened and #exits >= 1, armed = true, exits = #exits })
end

local function c133Close(): string
	local w = room()
	if not w then
		return encode({ ok = false, why = "the room module is not loaded" })
	end
	armed = false
	w._OnClose(nil)
	if exitConnection then
		exitConnection:Disconnect()
		exitConnection = nil
	end
	local reasons: { [string]: boolean } = {}
	local all = #exits >= 4
	for _, e in exits do
		reasons[e.reason] = true
		all = all and exitPass(e)
	end
	-- The control: the stage stays under the camera after a close.
	openRoom()
	breakRule("KeepStage", true)
	act("Close")
	waitUntil(function()
		return not owns()
	end, CLOSE_TIMEOUT)
	local kept = stage() ~= nil
	breakRule("KeepStage", false)
	local dropped = stage() == nil
	return encode({
		ok = all and kept and dropped and reasons.button == true and reasons.close == true,
		control = { stageKept = kept, droppedAfter = dropped },
		real = { exits = exits, reasons = reasons },
	})
end

-- ─── C152 (Slice 10's wear; its server half is VoxelTest.WearHarness) ──────

-- Ids, waits and bands for the C152 readings (the spec's C152 table; test code: none of these is a game tunable).
local C152 = {
	ProbeAttribute = "WearProbe", -- WearHarness marks its probe rigs with it and names them WearProbe_<n>
	ProbePrefix = "WearProbe_",
	Cape = "Cape_Starfall", -- the hinged cape, and the Mythic trail
	SpinHat = "Head_PrismHalo",
	PulseHat = "Head_FlameHalo",
	BreathCape = "Cape_Void",
	HairShows = "Head_Crown", -- KitHidesHair false
	HairHides = "Head_Beanie",
	BackCard = "Cos_Cape_Starfall",
	TallCard = "Cos_Head_StargazerHat",
	Outfit = "Outfit_Knight_SquiresGambeson",
	Parts = Theme.KitArt.Parts,
	Joints = Theme.KitArt.Joints,
	Attrs = Theme.KitArt.Attributes,
	KitCape = Config.Anim.KitCape,
	Loops = Config.Anim.KitMythic.Loops,
	Looks = META.Character,
	Speed = ROOM.Rig.SpeedAttribute, -- AnimationPlayer's preview speed
	ScanMargin = 0.1, -- past two Anim.ScanSeconds: a rig's wear and the device answers are looked at again
	SpeedSeconds = 1.5, -- at each speed before the hem is read
	HemWalkBand = 4, -- degrees: the hem at a walk is HemWalkDeg +- this
	HemRunBand = 6, -- at a sprint, HemRunDeg +- this
	RowShare = 0.1, -- each row's angle from the torso within this share of w_n * hem
	StopSeconds = 1,
	StopFloor = -8, -- the stop's one overshoot stays above this, and below 0
	IdleSeconds = 6,
	IdleSlack = 1, -- the idle hem stays within IdleDeg + this
	ControlSeconds = 1,
	MythicSeconds = 3, -- past the longest loop (2.4 s); the spin turns 360 * this / KitSpinSeconds
	SpinBand = 6, -- degrees
	FlameSpanMin = 0.25, -- the Flame Halo's Transparency span (DimTransparency 0.3)
	VoidSpanMin = 0.4, -- each Void row glow's span (DimTransparency 0.5)
	ScaleBand = 0.01, -- the size ratio reaches ScaleMin and ScaleMax within this
	LagBand = 0.1, -- seconds: the trail's last glow lags its first by its phase within this
	RestEpsilon = 0.001,
	MythicView = 12, -- studs from the probes' middle, well inside Anim.KitMythic.RangeStuds
	MythicRise = 3,
	CullFar = 100, -- studs either side of Anim.KitOutfit.PhoneCullStuds (90)
	CullNear = 60,
	CullSkin = 4, -- the Torso's skin Textures with no outfit drawn over it: Front, Back, Left, Right (a Band adds 4)
	CardPx = 200,
	CameraRelease = 0.4, -- an MCP chunk puts back the camera type it found when it ends: this lands after
	Corners = {
		Vector3.new(1, 1, 1),
		Vector3.new(1, 1, -1),
		Vector3.new(1, -1, 1),
		Vector3.new(1, -1, -1),
		Vector3.new(-1, 1, 1),
		Vector3.new(-1, 1, -1),
		Vector3.new(-1, -1, 1),
		Vector3.new(-1, -1, -1),
	},
}

type Track = {
	part: BasePart?,
	base: Vector3,
	low: number,
	high: number,
	lowAt: number,
	ratioLow: number,
	ratioHigh: number,
}

local cameraHold: RBXScriptConnection? = nil
local cameraBefore: Enum.CameraType? = nil

-- Required on first use, so a C152 reading changes no module's load order.
local function animationPlayer(): any
	return require(script.Parent:WaitForChild("AnimationPlayer")) :: any
end

local function scanSettle(): number
	return Config.Anim.ScanSeconds * 2 + C152.ScanMargin
end

-- Holds the camera at `at`, Scriptable and set again every frame; nil gives it back as it was.
local function holdCamera(at: CFrame?)
	local hold = cameraHold
	if hold then
		hold:Disconnect()
		cameraHold = nil
	end
	local cam = camera()
	if not at then
		local before = cameraBefore or Enum.CameraType.Custom
		cameraBefore = nil
		cam.CameraType = before
		task.delay(C152.CameraRelease, function()
			if not cameraHold then
				cam.CameraType = before
			end
		end)
		return
	end
	if not cameraBefore then
		cameraBefore = cam.CameraType
	end
	local held: CFrame = at
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = held
	cameraHold = RunService.RenderStepped:Connect(function()
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = held
	end)
end

-- `each(t)` at once and then every frame for `seconds`; the seconds it covered.
local function sampleFor(seconds: number, each: (number) -> ()): number
	local started = os.clock()
	local t = 0
	repeat
		each(t)
		task.wait()
		t = os.clock() - started
	until t >= seconds
	each(t)
	return t
end

local function rootOf(model: Instance?): BasePart?
	local r = if model then model:FindFirstChild("HumanoidRootPart") else nil
	return if r and r:IsA("BasePart") then r else nil
end

local function wornModel(rig: Instance?, slot: string): Model?
	local name = Wear.WornName(slot)
	local worn = if rig and name then rig:FindFirstChild(name) else nil
	return if worn and worn:IsA("Model") then worn else nil
end

local function wornKey(rig: Instance?, slot: string): string?
	local worn = wornModel(rig, slot)
	local key = if worn then worn:GetAttribute(C152.Attrs.Key) else nil
	return if type(key) == "string" then key else nil
end

-- The WearHarness probe rig wearing `id` in `slot`.
local function probeWearing(slot: string, id: string): Model?
	for _, child in workspace:GetChildren() do
		if
			child:IsA("Model")
			and child:GetAttribute(C152.ProbeAttribute) == true
			and string.sub(child.Name, 1, #C152.ProbePrefix) == C152.ProbePrefix
			and wornKey(child, slot) == id
		then
			return child
		end
	end
	return nil
end

-- ─── C152Hinge ─────────────────────────────────────────────────────────────

-- A scratch preview rig in the hinged cape: Shared.Wear on this client and AnimationPlayer's preview path, its speed
-- from PreviewSpeed. Left unparented, so AnimationPlayer counts it near and on screen and nothing else tracks it.
local function capeRig(opts: Wear.Options?): (Model, Model?)
	local rig = CharacterRig.Build()
	local cape = Wear.Attach(rig, "Cape", C152.Cape, opts)
	rig:SetAttribute(C152.Speed, 0)
	animationPlayer().AttachPreview(rig)
	return rig, cape
end

local function hingeMotors(cape: Model?): number
	local prefix = C152.Joints.HingePrefix
	local n = 0
	for _, inst in if cape then cape:GetDescendants() else {} do
		if inst:IsA("Motor6D") and string.sub(inst.Name, 1, #prefix) == prefix then
			n += 1
		end
	end
	return n
end

-- The rows' weights from their KitHinge depths (decision 10), worked out here rather than read from AnimationPlayer.
local function rowWeights(cape: Model?): { number }
	local depths: { number } = {}
	for index = 1, C152.Parts.RowCount do
		local row = if cape then cape:FindFirstChild(C152.Parts.RowPrefix .. index) else nil
		local hinge = if row then row:GetAttribute(C152.Attrs.Hinge) else nil
		if typeof(hinge) ~= "Vector3" then
			break
		end
		table.insert(depths, -hinge.Y)
	end
	local weights: { number } = {}
	local count = #depths
	local tail = if count >= 2 then depths[count] - depths[count - 1] else 0
	local length = if count > 0 then depths[count] + tail else 0
	for index, depth in depths do
		local mid = if index < count then (depth + depths[index + 1]) / 2 else depth + tail / 2
		weights[index] = if length > 0
			then math.clamp(mid / length, 0, 1) ^ C152.KitCape.Exponent
			else 1
	end
	return weights
end

-- Each row's angle from the torso in degrees: its CapeRow motor's turn and every turn above it.
local function rowAngles(cape: Model?): { number }
	local out: { number } = {}
	local sum = 0
	for index = 1, C152.Parts.RowCount do
		local row = if cape then cape:FindFirstChild(C152.Parts.RowPrefix .. index) else nil
		local found = if row then row:FindFirstChild(C152.Joints.HingePrefix .. index) else nil
		local motor = if found and found:IsA("Motor6D") then found else nil
		if not motor then
			break
		end
		local x = (motor :: Motor6D).Transform:ToEulerAnglesXYZ()
		sum += -math.deg(x) -- a row turns by negative X to lift its lower edge (AnimationPlayer)
		out[index] = sum
	end
	return out
end

-- One speed's hem and rows against the bands; faults go to `fails`.
local function hemFaults(
	label: string,
	reading: { [string]: any },
	weights: { number },
	want: number,
	band: number,
	fails: { string }
)
	local hem: number = reading.hem
	if math.abs(hem - want) > band then
		table.insert(fails, string.format("%s hem %.2f (want %g +- %g)", label, hem, want, band))
	end
	local rows: { number } = reading.rows
	for index, weight in weights do
		local expect = weight * hem
		local got = rows[index]
		if
			type(got) ~= "number"
			or math.abs(got - expect) > C152.RowShare * math.abs(expect) + C152.RestEpsilon
		then
			table.insert(
				fails,
				string.format("%s row %d %s vs %.2f", label, index, tostring(got), expect)
			)
		end
	end
	local last = weights[#weights]
	local bottom = rows[#weights]
	if last and type(bottom) == "number" and math.abs(bottom - last * want) > last * band then
		table.insert(
			fails,
			string.format(
				"%s bottom row %.2f (want %.2f +- %.2f)",
				label,
				bottom,
				last * want,
				last * band
			)
		)
	end
end

local function c152Hinge(): string
	if player:GetAttribute("Mode") ~= nil then
		return encode({ ok = false, why = "start in the hub: the idle sway is the hub's" })
	end
	local ap = animationPlayer()
	local kitCape = C152.KitCape
	local walk = Config.Character.WalkSpeed
	local run = walk * Config.Stance.SprintMult
	-- The control first: the same cape with Sway = false hangs rigid, on no CapeRow motor, and no row turns.
	local still, stillCape = capeRig({ Sway = false })
	still:SetAttribute(C152.Speed, walk)
	task.wait(scanSettle() + C152.ControlSeconds)
	local stillWear = ap.DebugWear(still)
	local stillMotors = hingeMotors(stillCape)
	local stillRows = if stillWear then stillWear.rows else 0
	still:Destroy()
	local control = {
		failed = stillCape ~= nil and stillMotors == 0 and stillRows == 0,
		motors = stillMotors,
		rows = stillRows,
	}
	local rig, worn = capeRig(nil)
	local weights = rowWeights(worn)
	local function hem(): number
		local dw = ap.DebugWear(rig)
		return if dw then dw.hem else 0
	end
	local real: { [string]: any } = { weights = weights }
	local ok, err = pcall(function()
		ap._SetCapeIdle(false)
		task.wait(scanSettle())
		rig:SetAttribute(C152.Speed, walk)
		task.wait(C152.SpeedSeconds)
		real.walk = { hem = hem(), rows = rowAngles(worn) }
		rig:SetAttribute(C152.Speed, run)
		task.wait(C152.SpeedSeconds)
		real.run = { hem = hem(), rows = rowAngles(worn) }
		rig:SetAttribute(C152.Speed, 0)
		local low = hem()
		sampleFor(C152.StopSeconds, function()
			low = math.min(low, hem())
		end)
		real.stop = low
		ap._SetCapeIdle(nil)
		local first = hem()
		local idle = { low = first, high = first, far = math.abs(first) }
		sampleFor(C152.IdleSeconds, function()
			local h = hem()
			idle.low, idle.high, idle.far =
				math.min(idle.low, h), math.max(idle.high, h), math.max(idle.far, math.abs(h))
		end)
		real.idle = idle
		local dw = ap.DebugWear(rig)
		real.rows = if dw then dw.rows else 0
	end)
	ap._SetCapeIdle(nil)
	rig:Destroy()
	if not ok then
		return encode({ ok = false, why = tostring(err), control = control })
	end
	local fails: { string } = {}
	local count = C152.Parts.RowCount
	if real.rows ~= count or #weights ~= count then
		table.insert(
			fails,
			string.format("rows %s, weights %d of %d", tostring(real.rows), #weights, count)
		)
	end
	hemFaults("walk", real.walk, weights, kitCape.HemWalkDeg, C152.HemWalkBand, fails)
	hemFaults("run", real.run, weights, kitCape.HemRunDeg, C152.HemRunBand, fails)
	if not (real.stop < 0 and real.stop > C152.StopFloor) then
		table.insert(fails, string.format("stop low %.2f", real.stop))
	end
	local idle = real.idle
	if idle.high - idle.low < kitCape.IdleDeg or idle.far > kitCape.IdleDeg + C152.IdleSlack then
		table.insert(fails, string.format("idle %.2f to %.2f", idle.low, idle.high))
	end
	-- The town character's replicated cape as AnimationPlayer sees it (read, not judged: the server half judges it).
	local town = player.Character
	local townWear = if town then ap.DebugWear(town) else nil
	real.town = { cape = wornKey(town, "Cape"), rows = if townWear then townWear.rows else nil }
	real.fails = fails
	return encode({ ok = #fails == 0, control = control, real = real })
end

-- ─── C152Mythic ────────────────────────────────────────────────────────────

local function newTrack(model: Model?, partName: string, templateId: string): Track
	local found = if model then model:FindFirstChild(partName) else nil
	local part = if found and found:IsA("BasePart") then found else nil
	local template = Wear.Template(templateId)
	local rest = if template then template:FindFirstChild(partName) else nil
	return {
		part = part,
		base = if rest and rest:IsA("BasePart")
			then rest.Size
			elseif part then part.Size
			else Vector3.one,
		low = math.huge,
		high = -math.huge,
		lowAt = 0,
		ratioLow = math.huge,
		ratioHigh = -math.huge,
	}
end

local function readTrack(track: Track, t: number)
	local part = track.part
	if not part then
		return
	end
	local transparency = part.Transparency
	if transparency < track.low then
		track.low, track.lowAt = transparency, t
	end
	track.high = math.max(track.high, transparency)
	local ratio = part.Size.Magnitude / track.base.Magnitude
	track.ratioLow = math.min(track.ratioLow, ratio)
	track.ratioHigh = math.max(track.ratioHigh, ratio)
end

local function trackJson(track: Track): { [string]: any }
	if not track.part then
		return { missing = true }
	end
	return {
		span = track.high - track.low,
		lowAt = track.lowAt,
		ratioLow = track.ratioLow,
		ratioHigh = track.ratioHigh,
	}
end

-- One window on the probes: the spin's turn (unwrapped, scaled to `seconds`) and every loop part tracked.
local function mythicWindow(rigs: { [string]: Model }, seconds: number): { [string]: any }
	local spinHat = wornModel(rigs.spin, "Head")
	local spinPart = if spinHat then spinHat:FindFirstChild(C152.Parts.Spin) else nil
	local found = if spinPart then spinPart:FindFirstChild(C152.Joints.Spin) else nil
	local motor = if found and found:IsA("Motor6D") then found else nil
	local axisValue = if spinPart then spinPart:GetAttribute(C152.Attrs.SpinAxis) else nil
	local axis = if typeof(axisValue) == "Vector3" and axisValue.Magnitude > 0
		then axisValue.Unit
		else Vector3.yAxis
	-- A reference across the axis: the world axis least along it, with its share along the axis taken out.
	local pick = if math.abs(axis.X) < math.abs(axis.Z) then Vector3.xAxis else Vector3.zAxis
	local across = (pick - axis * axis:Dot(pick)).Unit
	local pulseRow, trailRow, breathRow =
		C152.Loops[C152.PulseHat], C152.Loops[C152.Cape], C152.Loops[C152.BreathCape]
	local pulse = newTrack(wornModel(rigs.pulse, "Head"), pulseRow.Parts[1], C152.PulseHat)
	local trailCape = wornModel(rigs.trail, "Cape")
	local first = newTrack(trailCape, trailRow.Parts[1], C152.Cape)
	local last = newTrack(trailCape, trailRow.Parts[#trailRow.Parts], C152.Cape)
	local breath: { [string]: Track } = {}
	for _, name in breathRow.Parts do
		breath[name] = newTrack(wornModel(rigs.breath, "Cape"), name, C152.BreathCape)
	end
	local turned = 0
	local previous: number? = nil
	local elapsed = sampleFor(seconds, function(t: number)
		if motor then
			local turn = motor.Transform:VectorToWorldSpace(across)
			local angle = math.atan2(axis:Dot(across:Cross(turn)), across:Dot(turn))
			if previous then
				turned += (angle - previous + math.pi) % (2 * math.pi) - math.pi
			end
			previous = angle
		end
		readTrack(pulse, t)
		readTrack(first, t)
		readTrack(last, t)
		for _, track in breath do
			readTrack(track, t)
		end
	end)
	local breathOut: { [string]: any } = {}
	for name, track in breath do
		breathOut[name] = trackJson(track)
	end
	local spinSeconds = if spinPart then spinPart:GetAttribute(C152.Attrs.SpinSeconds) else nil
	return {
		elapsed = elapsed,
		motor = motor ~= nil,
		spinSeconds = spinSeconds,
		spin = math.deg(turned) * seconds / math.max(elapsed, seconds),
		pulse = trackJson(pulse),
		trailFirst = trackJson(first),
		trailLast = trackJson(last),
		lag = if first.part and last.part
			then (last.lowAt - first.lowAt) % trailRow.Seconds
			else nil,
		breath = breathOut,
	}
end

local function mythicFaults(w: { [string]: any }): { string }
	local fails: { string } = {}
	local pulseRow, trailRow = C152.Loops[C152.PulseHat], C152.Loops[C152.Cape]
	local spinSeconds = w.spinSeconds
	if type(spinSeconds) ~= "number" or spinSeconds <= 0 or not w.motor then
		table.insert(fails, "no turning Spin")
	elseif math.abs(w.spin - 360 * C152.MythicSeconds / spinSeconds) > C152.SpinBand then
		table.insert(fails, string.format("spin %.1f deg", w.spin))
	end
	local pulse = w.pulse
	if
		pulse.missing
		or pulse.span < C152.FlameSpanMin
		or math.abs(pulse.ratioLow - (pulseRow.ScaleMin or 1)) > C152.ScaleBand
		or math.abs(pulse.ratioHigh - (pulseRow.ScaleMax or 1)) > C152.ScaleBand
	then
		table.insert(fails, "pulse " .. HttpService:JSONEncode(pulse))
	end
	local want = (#trailRow.Parts - 1) * trailRow.PhaseStep * trailRow.Seconds
	if type(w.lag) ~= "number" or math.abs(w.lag - want) > C152.LagBand then
		table.insert(fails, string.format("trail lag %s (want %.2f)", tostring(w.lag), want))
	end
	for name, track in w.breath do
		if track.missing or track.span < C152.VoidSpanMin then
			table.insert(fails, "breath " .. name)
		end
	end
	return fails
end

-- The control's window: every part at rest, the spin still.
local function mythicAtRest(w: { [string]: any }): boolean
	local function still(track: any): boolean
		return not track.missing
			and track.span <= C152.RestEpsilon
			and math.abs(track.ratioLow - 1) <= C152.RestEpsilon
			and math.abs(track.ratioHigh - 1) <= C152.RestEpsilon
	end
	local all = w.motor
		and math.abs(w.spin) <= C152.RestEpsilon
		and still(w.pulse)
		and still(w.trailFirst)
		and still(w.trailLast)
	for _, track in w.breath do
		all = all and still(track)
	end
	return all == true
end

local function c152Mythic(): string
	local ap = animationPlayer()
	local rigs: { [string]: Model } = {}
	local missing: { string } = {}
	for role, want in
		{
			spin = { "Head", C152.SpinHat },
			pulse = { "Head", C152.PulseHat },
			trail = { "Cape", C152.Cape },
			breath = { "Cape", C152.BreathCape },
		}
	do
		local rig = probeWearing(want[1], want[2])
		if rig then
			rigs[role] = rig
		else
			table.insert(missing, want[2])
		end
	end
	if #missing > 0 then
		return encode({
			ok = false,
			why = "no WearProbe rig wears " .. table.concat(missing, ", ") .. ": t152Begin",
		})
	end
	-- The camera on the probes, all of them on screen and inside Anim.KitMythic.RangeStuds.
	local sum, n = Vector3.zero, 0
	local facing = Vector3.zAxis
	for _, rig in rigs do
		local r = rootOf(rig)
		if r then
			sum += r.Position
			n += 1
			facing = r.CFrame.LookVector
		end
	end
	local centre = sum / math.max(n, 1)
	holdCamera(
		CFrame.lookAt(centre + facing * C152.MythicView + Vector3.yAxis * C152.MythicRise, centre)
	)
	local control, real
	local ok, err = pcall(function()
		-- The control first: a range of 0 rests every moving part.
		ap._SetMythicRange(0)
		task.wait(scanSettle())
		control = mythicWindow(rigs, C152.ControlSeconds)
		ap._SetMythicRange(nil)
		task.wait(scanSettle())
		real = mythicWindow(rigs, C152.MythicSeconds)
	end)
	ap._SetMythicRange(nil)
	holdCamera(nil)
	if not ok or not control or not real then
		return encode({ ok = false, why = tostring(err) })
	end
	local live: { [string]: any } = {}
	for role, rig in rigs do
		local dw = ap.DebugWear(rig)
		live[role] = if dw then dw.mythicLive else nil
	end
	local lowEnd = (require(script.Parent:WaitForChild("RewardFx")) :: any).IsLowEnd()
	local fails = mythicFaults(real)
	return encode({
		ok = #fails == 0,
		control = { failed = mythicAtRest(control), window = control },
		real = { window = real, fails = fails, live = live, lowEnd = lowEnd },
	})
end

-- ─── C152Hair ──────────────────────────────────────────────────────────────

-- A Hair row with a carrier (the overlay exists only then; Hair_Default has none): the local look's, else the first.
local function hairWithCarrier(): string?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local looks = if assets then assets:FindFirstChild(C152.Looks.AssetsFolder) else nil
	local folder = if looks then looks:FindFirstChild(C152.Looks.CarrierFolders.Hair) else nil
	local function carried(id: any): boolean
		local decal = if folder and type(id) == "string" then folder:FindFirstChild(id) else nil
		return decal ~= nil and decal:IsA("Decal") and decal.Texture ~= ""
	end
	local character = player.Character
	local mine = if character then character:GetAttribute("LookHair") else nil
	if carried(mine) then
		return mine
	end
	for _, row in COS.List do
		if row.Slot == "Hair" and carried(row.Id) then
			return row.Id
		end
	end
	return nil
end

-- The hair Textures CharacterSkin put on the HairHiddenUnderHat faces.
local function hiddenHair(rig: Model): number
	local n = 0
	for _, part in rig:GetChildren() do
		for _, child in part:GetChildren() do
			if
				child:IsA("Texture")
				and child.Name == C152.Looks.TextureName
				and child.ZIndex == C152.Looks.ZIndex.Hair
				and C152.Looks.HairHiddenUnderHat[child.Face.Name] == true
			then
				n += 1
			end
		end
	end
	return n
end

local function c152Hair(): string
	local hair = hairWithCarrier()
	if not hair then
		return encode({ ok = false, why = "no Hair row has a carrier" })
	end
	local skin = require(script.Parent:WaitForChild("CharacterSkin")) :: any
	local rig = CharacterRig.Build()
	rig:SetAttribute("LookHair", hair)
	-- Paints the rig under `hatId` (none for nil), its KitHidesHair forced when `force` is a boolean.
	local function paintUnder(hatId: string?, force: boolean?): (number, any)
		Wear.Remove(rig, "Head")
		local hat = if hatId then Wear.Attach(rig, "Head", hatId) else nil
		if hat and force ~= nil then
			hat:SetAttribute(C152.Attrs.HidesHair, force)
		end
		skin.Apply(rig)
		return hiddenHair(rig), if hat then hat:GetAttribute(C152.Attrs.HidesHair) else "no hat"
	end
	local bare = paintUnder(nil, nil)
	-- The control first: a Crown that says it hides hair.
	local forced = paintUnder(C152.HairShows, true)
	local crown, crownHides = paintUnder(C152.HairShows, nil)
	local beanie, beanieHides = paintUnder(C152.HairHides, nil)
	rig:Destroy()
	return encode({
		ok = bare > 0 and crown == bare and beanie == 0,
		control = { failed = bare > 0 and forced == 0, hidden = forced },
		real = {
			hair = hair,
			bare = bare,
			crown = crown,
			crownHides = crownHides,
			beanie = beanie,
			beanieHides = beanieHides,
		},
	})
end

-- ─── C152Cards ─────────────────────────────────────────────────────────────

-- A fresh card for `key`: its model's back toward the camera (dot > 0) and its box corners inside the viewport.
local function cardView(icon: any, gui: ScreenGui, key: string): { [string]: any }
	local host = Instance.new("ImageLabel")
	host.Name = "C152Card"
	host.Size = UDim2.fromOffset(C152.CardPx, C152.CardPx)
	host.BackgroundTransparency = 1
	host.Parent = gui
	task.wait()
	local out: { [string]: any } =
		{ mounted = icon.Mount(host, key, { Static = true, NoHover = true }) == true }
	task.wait()
	local frame = host:FindFirstChildWhichIsA("ViewportFrame")
	local viewport = if frame and frame:IsA("ViewportFrame") then frame else nil
	local cam = if viewport then viewport.CurrentCamera else nil
	local world = if viewport then viewport:FindFirstChildWhichIsA("WorldModel") else nil
	local found = if world then world:FindFirstChildWhichIsA("Model") else nil
	local model = if found and found:IsA("Model") then found else nil
	if viewport and cam and model then
		local pivot = model:GetPivot()
		out.backDot = (-pivot.LookVector):Dot((cam.CFrame.Position - pivot.Position).Unit)
		local box, size = model:GetBoundingBox()
		local tanHalf = math.tan(math.rad(cam.FieldOfView) / 2)
		local absolute = viewport.AbsoluteSize
		local aspect = if absolute.X > 0 and absolute.Y > 0 then absolute.X / absolute.Y else 1
		local inside = 0
		for _, sign in C152.Corners do
			local p = cam.CFrame:PointToObjectSpace((box * CFrame.new(size * sign / 2)).Position)
			local depth = -p.Z
			if
				depth > 0
				and math.abs(p.X / depth) <= tanHalf * aspect + C152.RestEpsilon
				and math.abs(p.Y / depth) <= tanHalf + C152.RestEpsilon
			then
				inside += 1
			end
		end
		out.cornersInside = inside
	end
	icon.Release(host)
	host:Destroy()
	return out
end

local function c152Cards(): string
	local icon = require(script.Parent:WaitForChild("Icon3D")) :: any
	local gui = Instance.new("ScreenGui")
	gui.Name = "C152Cards"
	gui.ResetOnSpawn = false
	gui.Parent = playerGui()
	local ok, result = pcall(function(): { [string]: any }
		-- The control first: with no slot backed out, a fresh cape card shows its inside.
		icon._SetBackOutSlots({})
		local control = cardView(icon, gui, C152.BackCard)
		icon._SetBackOutSlots(nil)
		return {
			control = control,
			back = cardView(icon, gui, C152.BackCard),
			tall = cardView(icon, gui, C152.TallCard),
		}
	end)
	icon._SetBackOutSlots(nil)
	gui:Destroy()
	if not ok then
		return encode({ ok = false, why = tostring(result) })
	end
	local control, back, tall = result.control, result.back, result.tall
	return encode({
		ok = type(back.backDot) == "number"
			and back.backDot > 0
			and tall.cornersInside == #C152.Corners,
		control = {
			failed = type(control.backDot) == "number" and control.backDot < 0,
			card = control,
		},
		real = { back = back, tall = tall },
	})
end

-- ─── C152Cull ──────────────────────────────────────────────────────────────

-- Whether every BasePart of `outfit` has LocalTransparencyModifier `value` (false with none), and their values.
local function outfitAt(outfit: Model?, value: number): (boolean, { number })
	local values: { number } = {}
	for _, inst in if outfit then outfit:GetDescendants() else {} do
		if inst:IsA("BasePart") then
			table.insert(values, inst.LocalTransparencyModifier)
		end
	end
	local all = #values > 0
	for _, v in values do
		all = all and math.abs(v - value) <= C152.RestEpsilon
	end
	return all, values
end

-- The VW_Skin Textures CharacterSkin put on `rig`'s Torso (skin and band), and `outfit`'s KitCulled (nil: unmarked).
local function torsoSkin(rig: Instance?, outfit: Model?): (number, any)
	local torso = if rig then rig:FindFirstChild("Torso") else nil
	local count = 0
	for _, child in if torso then torso:GetChildren() else {} do
		if child:IsA("Texture") and child.Name == C152.Looks.TextureName then
			count += 1
		end
	end
	return count, if outfit then outfit:GetAttribute(C152.Attrs.Culled) else nil
end

local function c152Cull(): string
	local rig = probeWearing("Outfit", C152.Outfit)
	local outfit = wornModel(rig, "Outfit")
	local probeRoot = rootOf(rig)
	local localRoot = root()
	local localOutfit = wornModel(player.Character, "Outfit")
	if not outfit or not probeRoot then
		return encode({
			ok = false,
			why = "no WearProbe rig wears " .. C152.Outfit .. ": t152Begin",
		})
	end
	if not localRoot or not localOutfit then
		return encode({ ok = false, why = "the local rig wears no outfit: t152Begin" })
	end
	local probeAt: BasePart, localAt: BasePart = probeRoot, localRoot
	local look = probeAt.CFrame.LookVector
	local level = Vector3.new(look.X, 0, look.Z)
	local away = if level.Magnitude > 0 then level.Unit else Vector3.zAxis
	local function cameraFrom(target: BasePart, studs: number)
		local at = target.Position
		holdCamera(CFrame.lookAt(at + away * studs, at))
		task.wait(scanSettle())
	end
	local readings: { [string]: any } = {}
	local ok, err = pcall(function()
		-- The control first: not a phone, the probe far away stays drawn.
		UIKit._SetPhone(false)
		cameraFrom(probeAt, C152.CullFar)
		readings.controlShown, readings.controlValues = outfitAt(outfit, 0)
		readings.controlSkin, readings.controlCulled = torsoSkin(rig, outfit)
		UIKit._SetPhone(true)
		cameraFrom(probeAt, C152.CullFar)
		readings.far, readings.farValues = outfitAt(outfit, 1)
		readings.farSkin, readings.farCulled = torsoSkin(rig, outfit)
		cameraFrom(probeAt, C152.CullNear)
		readings.near, readings.nearValues = outfitAt(outfit, 0)
		readings.nearSkin, readings.nearCulled = torsoSkin(rig, outfit)
		cameraFrom(localAt, C152.CullFar)
		readings.localShown, readings.localValues = outfitAt(localOutfit, 0)
		readings.localSkin, readings.localCulled = torsoSkin(player.Character, localOutfit)
	end)
	UIKit._SetPhone(nil)
	holdCamera(nil)
	if not ok then
		return encode({ ok = false, why = tostring(err) })
	end
	-- Far, the hidden outfit is marked and the skin is painted under it; near and on the local rig, neither.
	local skinOk = readings.farSkin >= C152.CullSkin
		and readings.farCulled == true
		and readings.nearSkin == 0
		and readings.nearCulled == nil
		and readings.localSkin == 0
		and readings.localCulled == nil
	return encode({
		ok = readings.far == true
			and readings.near == true
			and readings.localShown == true
			and skinOk,
		control = {
			failed = readings.controlShown == true,
			values = readings.controlValues,
			skin = readings.controlSkin,
			culled = readings.controlCulled,
		},
		real = {
			probe = if rig then rig.Name else nil,
			cullStuds = Config.Anim.KitOutfit.PhoneCullStuds,
			far = readings.farValues,
			near = readings.nearValues,
			localRig = readings.localValues,
			skin = {
				far = readings.farSkin,
				near = readings.nearSkin,
				localRig = readings.localSkin,
			},
			culled = {
				far = readings.farCulled,
				near = readings.nearCulled,
				localRig = readings.localCulled,
			},
		},
	})
end

-- ─── C153 (R2-S10-FEEL) ────────────────────────────────────────────────────

-- The wardrobe's feel: sounds, sparkle and try-on motions (roblox-architect-wardrobe-feel.md, Checks), judged by
-- VoxelTest.FeelHarness after t153Begin. Test values only; the game's rows are in Theme.Wardrobe.WearFeel.
-- C153Played counts the room's carried TryOn and Wear rows too (its control, Title_Rookie and Main): if Aiden's F3
-- review drops either row (decision 12), adjust Played's wants in that same step, or Played false-fails.
local C153 = {
	Beanie = "Head_Beanie",
	Phoenix = "Cape_Phoenix",
	Starfall = "Cape_Starfall",
	Prism = "Head_PrismHalo",
	Gambeson = "Outfit_Knight_SquiresGambeson",
	Title = "Title_Rookie",
	MatchClass = "Knight",
	PhoenixColor = "FFB02E",
	TapWait = 0.15, -- a card's sounds play in its tap; this lets the frame finish
	MainWait = 1.5, -- Wear's Cos_Head confirm
	SoundWait = 1, -- after the confirm, Wear's sounds
	LiftSlack = 0.005,
	FoldSlack = 0.5,
	FormulaSlack = 3, -- degrees from the formula at a sample's own elapsed
	RestSlack = 0.001,
	PadSlack = 0.01,
	HeadDoneAt = 0.35, -- fix round 1: Hat 0.25 s (was 0.28 for 0.18 s)
	CapeDoneAt = 0.6,
	OutfitDoneAt = 0.5, -- fix round 1: 2 x 0.075 + 0.25 s (was 0.55 for 0.45 s)
	OutfitWindow = { 0.08, 0.15 },
	SampleMax = 1.2, -- seconds a motion is sampled at most
	SparkleTries = 6,
}

local KINDS = WardrobeRules.SparkleKinds

local function sfx(): any
	return require(script.Parent:WaitForChild("Sfx")) :: any
end

local function stageApi(): any
	return require(script.Parent:WaitForChild("WardrobeStage")) :: any
end

local function rewardFx(): any
	return require(script.Parent:WaitForChild("RewardFx")) :: any
end

-- Every key a card or Wear can play, by Sfx.PlayCount.
local function playCounts(): { [string]: number }
	local feel = ROOM.WearFeel.Sounds
	local keys = { feel.Material.Cloth, feel.Material.Metal, feel.Rare }
	for _, list in { ROOM.Sounds.TryOn, ROOM.Sounds.Wear } do
		for _, key in list do
			table.insert(keys, key)
		end
	end
	local out: { [string]: number } = {}
	for _, key in keys do
		out[key] = sfx().PlayCount(key)
	end
	return out
end

local function countDelta(before: { [string]: number }): { [string]: number }
	local out: { [string]: number } = {}
	for key, n in playCounts() do
		out[key] = n - (before[key] or 0)
	end
	return out
end

-- Every key in `want` moved by its number, and every other key by 0.
local function deltaIs(delta: { [string]: number }, want: { [string]: number }): boolean
	for key, n in delta do
		if n ~= (want[key] or 0) then
			return false
		end
	end
	return true
end

local function tapDelta(id: string): { [string]: number }
	local before = playCounts()
	act("Card", id)
	task.wait(C153.TapWait)
	return countDelta(before)
end

-- t153Begin's locked row, as the server picks it: the first chest Head row this player does not own, not the Beanie.
local function lockedHead(): any
	for _, row in COS.List do
		if
			row.Slot == "Head"
			and not row.Free
			and not row.ProductOnly
			and #(row.Crates or {}) > 0
			and row.Id ~= C153.Beanie
			and not owned(row.Id)
		then
			return row
		end
	end
	return nil
end

-- A card's wanted sounds from the data rows alone (MetaConfig's WearMaterial, Meta.Rarities): its material's key,
-- and Rare from RareFrom up.
local function wantedTryOn(row: any): { [string]: number }
	local feel = ROOM.WearFeel.Sounds
	local material = META.Wardrobe.WearMaterial[row.Id] or META.Wardrobe.WearMaterialDefault
	local want = { [feel.Material[material]] = 1 }
	if META.Rarities[row.Rarity].Rank >= META.Rarities[feel.RareFrom].Rank then
		want[feel.Rare] = 1
	end
	return want
end

local function c153Played(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	local feel = ROOM.WearFeel.Sounds
	local cloth, rare = feel.Material.Cloth, feel.Rare
	local tryOn = ROOM.Sounds.TryOn[1]
	-- The control: 2a's generic try-on sound for every card.
	breakRule("GenericTryOnSound", true)
	local controlDelta = tapDelta(C153.Beanie)
	breakRule("GenericTryOnSound", false)
	act("TrayRemove", "Head")
	local controlFailed = controlDelta[tryOn] == 1 and controlDelta[cloth] == 0
	local beanie = tapDelta(C153.Beanie)
	local beanieOk = deltaIs(beanie, { [cloth] = 1 })
	act("TrayRemove", "Head")
	local locked = lockedHead()
	local lockedDelta = if locked then tapDelta(locked.Id) else {}
	local lockedWant = if locked then wantedTryOn(locked) else {}
	local lockedOk = locked ~= nil and deltaIs(lockedDelta, lockedWant)
	act("TrayRemove", "Head")
	local phoenix = tapDelta(C153.Phoenix)
	local phoenixOk = deltaIs(phoenix, { [cloth] = 1, [rare] = 1 })
	act("TrayRemove", "Cape")
	local title = tapDelta(C153.Title)
	local titleOk = deltaIs(title, { [tryOn] = 1 })
	act("TrayRemove", "Title")
	-- Wear: the Beanie (t153Begin owns it and takes the hat off) by the Main button.
	act("Card", C153.Beanie)
	task.wait(C153.TapWait)
	local before = playCounts()
	act("Main")
	local worn = waitUntil(function()
		return cos("Head") == C153.Beanie
	end, C153.MainWait)
	local wearWant: { [string]: number } = { [cloth] = 1 }
	for _, key in ROOM.Sounds.Wear do
		wearWant[key] = 1
	end
	waitUntil(function()
		return deltaIs(countDelta(before), wearWant)
	end, C153.SoundWait)
	local wear = countDelta(before)
	local wearOk = worn and deltaIs(wear, wearWant)
	act("TrayRemove", "Head")
	return encode({
		ok = beanieOk and lockedOk and phoenixOk and titleOk and wearOk,
		locked = if locked then locked.Id else nil,
		control = { failed = controlFailed, delta = controlDelta },
		real = {
			beanie = beanie,
			locked = {
				id = if locked then locked.Id else nil,
				delta = lockedDelta,
				want = lockedWant,
			},
			phoenix = phoenix,
			title = title,
			wear = { delta = wear, want = wearWant, cosHead = cos("Head"), worn = worn },
		},
	})
end

-- The clone's kit piece in each wear slot, to put back after a stage-level reading.
local function dressOf(c: Model?): { [string]: string }
	local out: { [string]: string } = {}
	local worn = if c then Wear.Worn(c) else {}
	for _, slot in { "Head", "Cape", "Outfit" } do
		local info = worn[slot]
		out[slot] = if info and info.KitKey then info.KitKey else ""
	end
	return out
end

local function redress(wardrobeStage: any, dress: { [string]: string })
	for slot, id in dress do
		wardrobeStage.Apply(slot, id)
	end
end

local function sparkleList(wardrobeStage: any): { any }
	return wardrobeStage.Debug().sparkles or {}
end

local function holders(): number
	local s = stage()
	local n = 0
	for _, inst in if s then s:GetDescendants() else {} do
		if inst.Name == ROOM.WearFeel.Sparkle.HolderName then
			n += 1
		end
	end
	return n
end

local function gradientText(colors: ColorSequence): string
	local hexes: { string } = {}
	for _, key in colors.Keypoints do
		table.insert(hexes, key.Value:ToHex())
	end
	return string.upper(table.concat(hexes, ","))
end

-- Every keypoint of a burst's colour text is `hex` (a flat colour is a sequence of two equal keypoints).
local function everyKey(text: any, hex: string): boolean
	if type(text) ~= "string" or text == "" then
		return false
	end
	for _, key in string.split(text, ",") do
		if string.upper(key) ~= hex then
			return false
		end
	end
	return true
end

-- One burst of id's rarity in slot, after the last one has gone: the new burst's reading.
local function burstOf(wardrobeStage: any, slot: string, id: string): (boolean, any, number)
	task.wait(ROOM.Times.SparkleSeconds + C153.TapWait)
	wardrobeStage.Apply(slot, id)
	local made = wardrobeStage.Sparkle(slot, COS.Rows[id].Rarity)
	local list = sparkleList(wardrobeStage)
	return made, list[#list], #list
end

local function c153Sparkle(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	act("Chip", "Head") -- a hat shows on every chip but Hair and Eyes
	task.wait(C153.TapWait)
	local wardrobeStage = stageApi()
	local c = clone()
	local dress = dressOf(c)
	local low = rewardFx().IsLowEnd()
	local feel = ROOM.WearFeel.Sparkle
	local function wantCount(full: number): number
		return if low then math.max(1, math.floor(full * feel.LowEndShare)) else full
	end
	-- The control: every rarity takes the WearSparkle box.
	wardrobeStage._SetBreak("SparkleAnyRarity", true)
	local _, control = burstOf(wardrobeStage, "Head", C153.Beanie)
	wardrobeStage._SetBreak("SparkleAnyRarity", false)
	local controlFailed = control ~= nil and control.kind == KINDS.Wear
	local fails: { string } = {}
	-- The Beanie: 2a's burst, no box, tinted the neutral RoomColor (fix round 1, F3 #3).
	local made, beanie, beanieCount = burstOf(wardrobeStage, "Head", C153.Beanie)
	local roomCount = if low then ROOM.Sparkle.LowEndCount else ROOM.Sparkle.Count
	if
		not (made and beanieCount == 1 and beanie.kind == KINDS.Room and beanie.count == roomCount)
	then
		table.insert(fails, "Beanie")
	end
	if not (beanie and everyKey(beanie.color, string.upper(feel.RoomColor:ToHex()))) then
		table.insert(fails, "Beanie not neutral")
	end
	if holders() ~= 0 then
		table.insert(fails, "Beanie has a box")
	end
	-- The Phoenix: a box of 12 in Legendary's colour, round the worn cape times Pad.
	local phoenixMade, phoenix = burstOf(wardrobeStage, "Cape", C153.Phoenix)
	local cape = if c then c:FindFirstChild(ROOM.Wear.CapeName) else nil
	local capeSize = Vector3.zero
	if cape and cape:IsA("Model") then
		local _, size = cape:GetBoundingBox()
		capeSize = size
	end
	local box = if phoenix then phoenix.box else nil
	local padded = capeSize * feel.Pad
	local boxOk = box ~= nil
		and box[1] >= padded.X - C153.PadSlack
		and box[2] >= padded.Y - C153.PadSlack
		and box[3] >= padded.Z - C153.PadSlack
	if
		not (
			phoenixMade
			and phoenix
			and phoenix.kind == KINDS.Wear
			and phoenix.count == wantCount(feel.Counts.Legendary)
			and everyKey(phoenix.color, C153.PhoenixColor)
			and boxOk
		)
	then
		table.insert(fails, "Phoenix")
	end
	-- The Prism Halo: 14 in the Mythic gradient.
	local prismMade, prism = burstOf(wardrobeStage, "Head", C153.Prism)
	if
		not (
			prismMade
			and prism
			and prism.kind == KINDS.Wear
			and prism.count == wantCount(feel.Counts.Mythic)
			and string.upper(tostring(prism.color))
				== gradientText(Theme.RarityGradients.Mythic)
		)
	then
		table.insert(fails, "Prism")
	end
	-- Many in one frame: the budget holds and the next one is refused.
	task.wait(ROOM.Times.SparkleSeconds + C153.TapWait)
	wardrobeStage.Apply("Head", C153.Beanie)
	local results: { boolean } = {}
	for _ = 1, C153.SparkleTries do
		local ok = wardrobeStage.Sparkle("Head", COS.Rows[C153.Beanie].Rarity)
		table.insert(results, ok)
		if not ok then
			break
		end
	end
	local total = 0
	for _, burst in sparkleList(wardrobeStage) do
		total += burst.count
	end
	local refused = results[#results] == false
	if
		not (
			refused
			and total <= ROOM.Budgets.RoomParticles
			and total + roomCount > ROOM.Budgets.RoomParticles
		)
	then
		table.insert(fails, "budget")
	end
	-- Reduced motion: no burst.
	task.wait(ROOM.Times.SparkleSeconds + C153.TapWait)
	UIKit._SetReduced(true)
	local reducedMade = wardrobeStage.Sparkle("Head", COS.Rows[C153.Beanie].Rarity)
	local reducedList = #sparkleList(wardrobeStage)
	UIKit._SetReduced(false)
	if reducedMade or reducedList ~= 0 then
		table.insert(fails, "reduced")
	end
	redress(wardrobeStage, dress)
	return encode({
		ok = #fails == 0,
		why = if #fails > 0 then table.concat(fails, ", ") else nil,
		control = { failed = controlFailed, burst = control },
		real = {
			lowEnd = low,
			beanie = beanie,
			phoenix = phoenix,
			capeBounds = { capeSize.X, capeSize.Y, capeSize.Z },
			prism = prism,
			burstsInAFrame = results,
			total = total,
			reduced = { made = reducedMade, live = reducedList },
		},
	})
end

local function tryOnNow(c: Model): any
	return animationPlayer().DebugTryOn(c)
end

local function tryOnCount(c: Model): number
	local t = tryOnNow(c)
	return if t then t.count else 0
end

-- Every lift within slack of `studs`.
local function liftsAt(t: any, studs: number): boolean
	local seen = false
	for _, lift in t.lifts do
		seen = true
		if math.abs(lift - studs) > C153.LiftSlack then
			return false
		end
	end
	return seen
end

-- Samples the clone's try-on every frame until its pose is `doneAt` seconds in (or SampleMax), each through `each`.
local function sampleTryOn(c: Model, doneAt: number, each: (any) -> ()): any
	local started = os.clock()
	local t = tryOnNow(c)
	while t and t.active and t.elapsed < doneAt and os.clock() - started < C153.SampleMax do
		each(t)
		task.wait()
		t = tryOnNow(c)
	end
	task.wait()
	return tryOnNow(c)
end

local function capeFold(index: number, elapsed: number): number
	local row = ROOM.WearFeel.Motion.Cape
	local alpha =
		math.clamp((elapsed - (index - 1) * row.RowGapSeconds) / row.Motion.Duration, 0, 1)
	return row.FoldDegrees
		* (
			1
			- game:GetService("TweenService")
				:GetValue(alpha, row.Motion.Style, row.Motion.Direction)
		)
end

local function hatRest(id: string): CFrame
	local template = Wear.Template(id)
	local handle = if template then template.PrimaryPart else nil
	local attr = if handle then handle:GetAttribute("AttachOffset") else nil
	if typeof(attr) == "CFrame" then
		return attr
	elseif typeof(attr) == "Vector3" then
		return CFrame.new(attr)
	end
	return CFrame.new(Theme.KitArt.Seats.Head)
end

local function c153Motion(): string
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	act("Chip", "Head") -- a hat shows on every chip but Hair and Eyes
	task.wait(C153.TapWait)
	local wardrobeStage = stageApi()
	local c = clone()
	if not c then
		return encode({ ok = false, why = "no clone" })
	end
	local dress = dressOf(c)
	local motion = ROOM.WearFeel.Motion
	local fails: { string } = {}
	-- The control: reduced motion, no motion at all.
	UIKit._SetReduced(true)
	local controlBefore = tryOnCount(c)
	wardrobeStage.Apply("Head", C153.Beanie, true)
	local controlNow = tryOnNow(c)
	UIKit._SetReduced(false)
	local controlFailed = tryOnCount(c) == controlBefore
		and not (controlNow and controlNow.active and liftsAt(controlNow, motion.Hat.LiftStuds))
	-- The hat: dropped from LiftStuds, at rest by HeadDoneAt, the Handle back on its seat.
	local hatBefore = tryOnCount(c)
	wardrobeStage.Apply("Head", C153.Beanie, true)
	local hatFirst = tryOnNow(c)
	if
		not (
			hatFirst
			and hatFirst.active
			and hatFirst.count == hatBefore + 1
			and liftsAt(hatFirst, motion.Hat.LiftStuds)
		)
	then
		table.insert(fails, "hat first frame")
	end
	local hatEnd = sampleTryOn(c, C153.HeadDoneAt, function() end)
	local hatInfo = Wear.Worn(c).Head
	local hatSeat = hatInfo ~= nil and hatInfo.Handle:FuzzyEq(hatRest(C153.Beanie), C153.RestSlack)
	if not (hatEnd and not hatEnd.active and liftsAt(hatEnd, 0) and hatSeat) then
		table.insert(fails, "hat rest")
	end
	-- The cape: folded FoldDegrees, unrolling from the collar, the formula at each sample, at rest by CapeDoneAt.
	wardrobeStage.Apply("Cape", C153.Starfall, true)
	local capeFirst = tryOnNow(c)
	local firstOk = capeFirst ~= nil and capeFirst.slot == "Cape" and #capeFirst.folds > 0
	for _, fold in if capeFirst then capeFirst.folds else {} do
		firstOk = firstOk and math.abs(fold - motion.Cape.FoldDegrees) <= C153.FoldSlack
	end
	if not firstOk then
		table.insert(fails, "cape first frame")
	end
	local samples, sampleFails = 0, 0
	local capeEnd = sampleTryOn(c, C153.CapeDoneAt, function(t: any)
		samples += 1
		for index, fold in t.folds do
			local above = t.folds[index - 1]
			if
				(above and fold < above - 1e-6)
				or math.abs(fold - capeFold(index, t.elapsed)) > C153.FormulaSlack
			then
				sampleFails += 1
			end
		end
	end)
	local capeRest = capeEnd ~= nil and not capeEnd.active
	for _, fold in if capeEnd then capeEnd.folds else {} do
		capeRest = capeRest and fold == 0
	end
	if sampleFails > 0 or samples == 0 or not capeRest then
		table.insert(fails, "cape motion")
	end
	-- The outfit, match look off: lifted LiftStuds, the torso first, then the sleeves, then the legs.
	wardrobeStage.SetMatchLook(nil)
	wardrobeStage.Apply("Outfit", C153.Gambeson, true)
	local outfitFirst = tryOnNow(c)
	if
		not (
			outfitFirst
			and outfitFirst.slot == "Outfit"
			and liftsAt(outfitFirst, motion.Outfit.LiftStuds)
		)
	then
		table.insert(fails, "outfit first frame")
	end
	local window: { [string]: any }? = nil
	local outfitEnd = sampleTryOn(c, C153.OutfitDoneAt, function(t: any)
		if not window and t.elapsed > C153.OutfitWindow[1] and t.elapsed < C153.OutfitWindow[2] then
			window = t
		end
	end)
	local orderOk = false
	if window then
		local torso, arm, legsAt = math.huge, -math.huge, true
		for name, lift in window.lifts do
			local limb = window.limbs[name]
			if limb == "Torso" then
				torso = math.min(torso, lift)
			elseif limb == "Left Arm" or limb == "Right Arm" then
				arm = math.max(arm, lift)
			elseif limb == "Left Leg" or limb == "Right Leg" then
				legsAt = legsAt and math.abs(lift - motion.Outfit.LiftStuds) <= C153.LiftSlack
			end
		end
		orderOk = torso < arm and legsAt
	end
	local outfitInfo = Wear.Worn(c).Outfit
	local outfitRest = outfitEnd ~= nil
		and not outfitEnd.active
		and liftsAt(outfitEnd, 0)
		and outfitInfo ~= nil
		and outfitInfo.Handle:FuzzyEq(CFrame.identity, C153.RestSlack)
	if not orderOk or not outfitRest then
		table.insert(fails, "outfit motion")
	end
	-- The match look on: the outfit appears at rest.
	wardrobeStage.SetMatchLook(C153.MatchClass)
	local matchBefore = tryOnCount(c)
	wardrobeStage.Apply("Outfit", C153.Gambeson, true)
	local matchMoved = tryOnCount(c) ~= matchBefore
	wardrobeStage.SetMatchLook(nil)
	if matchMoved then
		table.insert(fails, "match look moved")
	end
	redress(wardrobeStage, dress)
	return encode({
		ok = #fails == 0,
		why = if #fails > 0 then table.concat(fails, ", ") else nil,
		control = { failed = controlFailed, tryOn = controlNow },
		real = {
			hat = { first = hatFirst, final = hatEnd, seated = hatSeat },
			cape = {
				first = capeFirst,
				final = capeEnd,
				samples = samples,
				sampleFails = sampleFails,
			},
			outfit = { first = outfitFirst, window = window, final = outfitEnd, order = orderOk },
			matchLookMoved = matchMoved,
		},
	})
end

-- ─── Run ───────────────────────────────────────────────────────────────────

-- ─── C134Room (Slice 11) ───────────────────────────────────────────────────

-- The KillFx preview sets on Terrain: each token's attachments, by token.
local function killSets(): { [string]: { Attachment } }
	local sets: { [string]: { Attachment } } = {}
	for _, child in workspace.Terrain:GetChildren() do
		local token = string.match(child.Name, "^" .. FX_PREFIX .. "Kill_(%d+)_")
		if token and child:IsA("Attachment") then
			local list = sets[token] or {}
			table.insert(list, child)
			sets[token] = list
		end
	end
	return sets
end

local function countSets(sets: { [string]: { Attachment } }): (number, string?)
	local n, first = 0, nil
	for token in sets do
		n += 1
		first = first or token
	end
	return n, first
end

local function prefixed(under: Instance?, prefix: string): number
	local n = 0
	for _, inst in if under then under:GetDescendants() else {} do
		if string.sub(inst.Name, 1, #prefix) == prefix then
			n += 1
		end
	end
	return n
end

-- The floor point a KillFx preview plays at: under Anchor_Dummy at Origin's height (Theme.Fx.Cos.Room).
local function floorPoint(): Vector3?
	local s = stage()
	local dummy = if s then s:FindFirstChild(Theme.Fx.Cos.Room.DummyAnchor) else nil
	local floor = if s then s:FindFirstChild(Theme.Fx.Cos.Room.Floor) else nil
	if not dummy or not floor or not dummy:IsA("BasePart") or not floor:IsA("BasePart") then
		return nil
	end
	return Vector3.new(dummy.Position.X, floor.Position.Y, dummy.Position.Z)
end

-- One set of the row's template attachments at the floor point: each copy sits at spot + its template's offset.
local function killSetFaults(id: string, set: { Attachment }, spot: Vector3?): { string }
	local fails: { string } = {}
	local template = CosFx.Template(id)
	if not template or not spot then
		return { id .. ": no template or no floor point" }
	end
	local want = 0
	for _, source in template:GetChildren() do
		if source:IsA("Attachment") then
			want += 1
			local found = false
			for _, copy in set do
				if string.sub(copy.Name, -#source.Name - 1) == "_" .. source.Name then
					found = (copy.WorldPosition - (spot + source.Position)).Magnitude
						<= SPOT_EPSILON
				end
			end
			if not found then
				table.insert(fails, id .. "." .. source.Name .. " is not at the floor point")
			end
		end
	end
	if #set ~= want then
		table.insert(fails, string.format("%s: %d copies, its template has %d", id, #set, want))
	end
	return fails
end

local function sparkleLive(): number
	local n = 0
	for _, burst in stageApi().Debug().sparkles or {} do
		n += burst.count or 0
	end
	return n
end

-- One Aura or WinFx card's volumes on the clone (R2-S11-MOTEPOINT): CosmeticFx._HoldersOf holds exactly the template's
-- joiners (its emitters with a CosFx.Volume plan), each a part named VOLUME_PREFIX .. its Attachment whose one emitter
-- has the plan's Shape and ShapePartial and whose Size is the plan's, within VOLUME_EPSILON. The faults, the parts found
-- and the joiners wanted.
local function cardVolumeFaults(
	model: Model?,
	slot: string,
	id: string
): ({ string }, number, number)
	local template = CosFx.Template(id)
	if not model or not template then
		return { slot .. " " .. id .. ": no clone or no template" }, 0, 0
	end
	local plans: { [string]: CosFx.VolumePlan } = {}
	local want = 0
	for _, source in template:GetChildren() do
		if source:IsA("Attachment") then
			for _, e in source:GetChildren() do
				local plan = CosFx.Volume(e, slot)
				if plan then
					plans[source.Name .. "|" .. e.Name] = plan
					want += 1
				end
			end
		end
	end
	local fails: { string } = {}
	local got = 0
	for _, inst in fxApi()._HoldersOf(model, slot) do
		if typeof(inst) == "Instance" and inst:IsA("BasePart") then
			got += 1
			local emitter = inst:FindFirstChildWhichIsA("ParticleEmitter")
			local named = string.sub(inst.Name, 1, #VOLUME_PREFIX) == VOLUME_PREFIX
			local plan = if emitter and named
				then plans[string.sub(inst.Name, #VOLUME_PREFIX + 1) .. "|" .. emitter.Name]
				else nil
			local size = if plan then inst.Size - plan.Size else nil
			if
				not emitter
				or not plan
				or not size
				or emitter.Shape ~= plan.Shape
				or math.abs(emitter.ShapePartial - plan.Partial) > VOLUME_EPSILON
				or math.max(math.abs(size.X), math.abs(size.Y), math.abs(size.Z))
					> VOLUME_EPSILON
			then
				table.insert(
					fails,
					string.format("%s %s: %s is not its planned volume", slot, id, inst.Name)
				)
			end
		end
	end
	if got ~= want then
		table.insert(
			fails,
			string.format("%s %s: %d volumes, its template plans %d", slot, id, got, want)
		)
	end
	return fails, got, want
end

-- A template emitter's Full rate on this path, as CosmeticFx takes it: RateFull, else Rate (the attribute, else the
-- property); on low-end its LowRate, else that x Item.LowEndRate.
local function fullRateOf(source: ParticleEmitter, lowEnd: boolean): number
	local full, loop, low =
		source:GetAttribute("RateFull"), source:GetAttribute("Rate"), source:GetAttribute("LowRate")
	local base = if type(full) == "number"
		then full
		elseif type(loop) == "number" then loop
		else source.Rate
	if lowEnd then
		return if type(low) == "number" then low else base * Theme.Fx.Cos.Item.LowEndRate
	end
	return base
end

-- An Item card's lead on the clone (R2-S11-QUALITYTHIN): CosmeticFx._HoldersOf holds exactly one lead (CosFx.IsLead),
-- Enabled. While Theme.Fx.Cos.Lead.Driven.Item is on, it runs at Rate 0 with its Full rate as its DrivenRate (the
-- Lead.RateAttribute attribute) and the clock has emitted its first card within PREVIEW_WAIT (the room row's
-- leadEmits); off, it runs at that Rate with no DrivenRate.
local function itemLeadReading(model: Model?, id: string): { [string]: any }
	local fx = fxApi()
	local template = CosFx.Template(id)
	if not model or not template then
		return { ok = false, why = id .. ": no clone or no template" }
	end
	local lowEnd = fx.Debug().lowEnd == true
	local driven = LEAD.Driven.Item == true
	local lead: ParticleEmitter? = nil
	local leads, want = 0, -1
	for _, holder in fx._HoldersOf(model, "Item") do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") then
				local source = template:FindFirstChild(e.Name, true)
				if source and source:IsA("ParticleEmitter") and CosFx.IsLead(source) then
					leads += 1
					lead = e
					want = fullRateOf(source, lowEnd)
				end
			end
		end
	end
	local function emitted(): number
		for _, entry in fx.Debug().entries do
			if entry.room and entry.token == nil and entry.kind == "Item" and entry.id == id then
				return entry.leadEmits or 0
			end
		end
		return -1
	end
	local first = not driven or waitUntil(function()
		return emitted() >= 1
	end, PREVIEW_WAIT)
	local rate = if lead then lead.Rate else nil
	local drivenRate = if lead then lead:GetAttribute(LEAD.RateAttribute) else nil
	local onPath = if driven
		then rate == 0 and type(drivenRate) == "number" and math.abs(drivenRate - want) <= RATE_EPSILON
		else drivenRate == nil and rate ~= nil and math.abs(rate - want) <= RATE_EPSILON
	return {
		ok = leads == 1 and lead ~= nil and lead.Enabled and want > 0 and onPath and first,
		leads = leads,
		driven = driven,
		rate = rate,
		drivenRate = drivenRate,
		want = want,
		enabled = if lead then lead.Enabled else nil,
		emits = emitted(),
		first = first,
	}
end

local function c134Room(): string
	local fx = fxApi()
	local wardrobeStage = stageApi()
	-- The control first: with KeepFx, the previews outlive the close.
	if not openRoom() then
		return encode({ ok = false, why = "the room did not open" })
	end
	wardrobeStage._SetBreak("KeepFx", true)
	local firstKill = CosFx.Order("KillFx")[1]
	local firstAura = CosFx.Order("Aura")[1]
	act("Group", "Effects")
	act("Card", firstAura)
	act("Card", firstKill)
	task.wait(PREVIEW_WAIT)
	closeRoom()
	local keptRoom = fx.Debug().room
	local keptKill = countSets(killSets())
	local keptVolumes = fx.Debug().volumes.room -- the first aura's volume outlives the close too
	wardrobeStage._SetBreak("KeepFx", false)
	fx.ClearPreview()
	local control = {
		failed = keptRoom + keptKill > 0 and keptVolumes > 0,
		keptRoom = keptRoom,
		keptKill = keptKill,
		keptVolumes = keptVolumes,
	}

	if not openRoom() then
		return encode({ ok = false, why = "the room did not open", control = control })
	end
	local w = room()
	local firesBefore = w.Debug().fires
	local fails: { string } = {}
	local most, cap, unpaused, samples, townOn = 0, 0, 0, 0, 0
	local function sample()
		local d = fx.Debug()
		samples += 1
		most = math.max(most, d.live + sparkleLive())
		cap = d.cap
		if d.paused ~= true then
			unpaused += 1
		end
		-- every town effect is off while the room is open, yours too (spec section 6)
		for _, entry in d.entries do
			if not entry.room and entry.token == nil and entry.tier ~= "Off" then
				townOn += 1
			end
		end
	end
	local function hold(seconds: number)
		local deadline = os.clock() + seconds
		repeat
			sample()
			task.wait(SAMPLE_GAP)
		until os.clock() >= deadline
	end
	act("Group", "Effects")
	-- KillFx: each card, then a re-tap, one set at the floor point from its template.
	act("Chip", "KillFx")
	hold(PREVIEW_WAIT)
	local spot = floorPoint()
	local kills: { [string]: any } = {}
	for _, id in CosFx.Order("KillFx") do
		act("Card", id)
		hold(PREVIEW_WAIT)
		local n, token = countSets(killSets())
		local set = if token then killSets()[token] else {}
		local setFaults = killSetFaults(id, set, spot)
		act("Card", id)
		hold(PREVIEW_WAIT)
		local again, tokenAgain = countSets(killSets())
		local replayed = again == 1 and tokenAgain ~= nil and tokenAgain ~= token
		kills[id] = { sets = n, faults = #setFaults, replayed = replayed }
		if n ~= 1 or #setFaults > 0 or not replayed then
			table.insert(
				fails,
				string.format("KillFx %s: sets %d, replayed %s", id, n, tostring(replayed))
			)
			for _, fault in setFaults do
				table.insert(fails, fault)
			end
		end
		act("TrayRemove", "KillFx")
	end
	-- Aura and WinFx: each card on the clone's root, with its volumes (R2-S11-MOTEPOINT) as its template plans them.
	local volumes: { [string]: { got: number, want: number } } = {}
	local function onClone(slot: string, prefix: string): { [string]: boolean }
		local seen: { [string]: boolean } = {}
		act("Chip", slot)
		hold(PREVIEW_WAIT)
		for _, id in CosFx.Order(slot) do
			act("Card", id)
			hold(PREVIEW_WAIT)
			local model = clone()
			local r = rootOf(model)
			local here = prefixed(r, prefix) > 0 and previewPlays(slot, id)
			seen[id] = here
			if not here then
				table.insert(fails, slot .. " " .. id .. " is not on the clone")
			end
			local volumeFails, got, want = cardVolumeFaults(model, slot, id)
			volumes[id] = { got = got, want = want }
			for _, fault in volumeFails do
				table.insert(fails, fault)
			end
			act("TrayRemove", slot)
		end
		return seen
	end
	local auras = onClone("Aura", FX_PREFIX .. "Aura")
	local wins = onClone("WinFx", FX_PREFIX .. "Win_")
	-- The Void trail on the lap: its textured ribbon and its stream.
	act("Chip", "DropTrail")
	act("Card", "Trail_Void")
	hold(PREVIEW_WAIT)
	local r = rootOf(clone())
	local ribbon = if r then r:FindFirstChild(ROOM.Wear.Trail.Name) else nil
	local look = CosFx.TrailLook("Trail_Void")
	local textured = ribbon ~= nil
		and ribbon:IsA("Trail")
		and look ~= nil
		and ribbon.Texture == look.Texture
	local stream = prefixed(r, FX_PREFIX .. "Stream") > 0
	local lapping = wardrobeStage.Debug().lap == true
	if not (textured and stream and lapping) then
		table.insert(
			fails,
			string.format(
				"Trail_Void textured %s stream %s lap %s",
				tostring(textured),
				tostring(stream),
				tostring(lapping)
			)
		)
	end
	act("TrayRemove", "DropTrail")
	-- Head_PrismHalo: its effect on the clone at Full.
	act("Group", "Look")
	act("Card", "Head_PrismHalo")
	hold(PREVIEW_WAIT)
	motionDone()
	local itemFull = false
	for _, entry in fx.Debug().entries do
		-- Full with its attachments on the clone's hat: a tier with nothing attached is not an effect that plays.
		if
			entry.room
			and entry.kind == "Item"
			and entry.id == "Head_PrismHalo"
			and entry.tier == "Full"
			and (entry.attached or 0) > 0
		then
			itemFull = true
		end
	end
	if not itemFull then
		table.insert(fails, "Head_PrismHalo's effect is not Full on the clone")
	end
	-- R2-S11-QUALITYTHIN: its lead (the Corona, Role Body) on the clone, driven by the clock.
	local itemLead = itemLeadReading(clone(), "Head_PrismHalo")
	if not itemLead.ok then
		table.insert(fails, "Head_PrismHalo's lead is not driven on the clone")
	end
	act("TrayRemove", "Head")
	hold(PREVIEW_WAIT)
	-- A KillFx preview still on Terrain at the close: the longest row's, tapped last, so the closed reading below sees
	-- the close's own ClearPreview remove it, never its timer (FxSeconds + ClearPad).
	local closeKill, closeSeconds = firstKill, 0
	for _, id in CosFx.Order("KillFx") do
		local template = CosFx.Template(id)
		local seconds = if template then CosFx.Budget(template).Seconds else 0
		if seconds > closeSeconds then
			closeKill, closeSeconds = id, seconds
		end
	end
	act("Group", "Effects")
	act("Chip", "KillFx")
	hold(PREVIEW_WAIT)
	act("Card", closeKill)
	local tappedAt = os.clock()
	hold(PREVIEW_WAIT)
	local liveAtClose = countSets(killSets()) == 1
	local fires = w.Debug().fires - firesBefore
	-- Close: nothing left, and the town back.
	local d = deps
	if d then
		d.Close()
	end
	waitUntil(function()
		return not owns()
	end, CLOSE_TIMEOUT)
	-- Read at once (Leave runs before the room stops owning): the burst's own timer has not ended it yet.
	local onTerrain = countSets(killSets())
	local closedIn = os.clock() - tappedAt
	local beforeExpiry = closedIn < closeSeconds
	local resumed = waitUntil(function()
		return fx.Debug().paused ~= true
	end, RESUME_WAIT)
	local underCamera = prefixed(camera(), FX_PREFIX)
	local after = fx.Debug().room
	local volumesAfter = fx.Debug().volumes
	local volumesGone = volumesAfter.room == 0 and volumesAfter.shots == 0
	local cloneGone = countClones() == 0
	if not liveAtClose or not beforeExpiry then
		table.insert(
			fails,
			string.format(
				"no KillFx was playing at the close (live %s, closed %.2f s after the tap, its FxSeconds %s)",
				tostring(liveAtClose),
				closedIn,
				tostring(closeSeconds)
			)
		)
	end
	local ok = #fails == 0
		and most <= cap
		and unpaused == 0
		and townOn == 0
		and fires == 0
		and resumed
		and underCamera == 0
		and onTerrain == 0
		and after == 0
		and volumesGone
		and cloneGone
	task.wait(SETTLE)
	return encode({
		ok = ok,
		control = control,
		real = {
			fails = fails,
			kills = kills,
			auras = auras,
			wins = wins,
			volumes = volumes,
			trail = { textured = textured, stream = stream, lap = lapping },
			itemFull = itemFull,
			itemLead = itemLead,
			live = {
				most = most,
				cap = cap,
				samples = samples,
				unpaused = unpaused,
				townOn = townOn,
			},
			fires = fires,
			closed = {
				resumed = resumed,
				underCamera = underCamera,
				onTerrain = onTerrain,
				liveAtClose = liveAtClose,
				closedIn = closedIn,
				closeKill = closeKill,
				room = after,
				volumes = { room = volumesAfter.room, shots = volumesAfter.shots },
				cloneGone = cloneGone,
			},
		},
	})
end

local READINGS: { [string]: () -> string } = {
	C133Off = c133Off,
	C133Off114 = c133Off114,
	C133Open = c133Open,
	C133Turn = c133Turn,
	C133TryOn = c133TryOn,
	C133KitOnly = c133KitOnly,
	C133Parity = c133Parity,
	C133Wear = c133Wear,
	C133Trail = c133Trail,
	C133Phone = c133Phone,
	C133CloseArm = c133CloseArm,
	C133Close = c133Close,
	C152Hinge = c152Hinge,
	C152Mythic = c152Mythic,
	C152Hair = c152Hair,
	C152Cards = c152Cards,
	C152Cull = c152Cull,
	C153Played = c153Played,
	C153Sparkle = c153Sparkle,
	C153Motion = c153Motion,
	C134Room = c134Room,
	-- R2-S10-ROOMTEX's Test 7 A/B (roblox-playtester-s10-e3.md #2): the room's own module, not a chunk's copy.
	FlatOff = function(): string
		local w = room()
		if w then
			w._SetFlatCards(false)
		end
		return encode({ ok = w ~= nil, flatCards = if w then w.Debug().flatCards else nil })
	end,
	FlatDefault = function(): string
		local w = room()
		if w then
			w._SetFlatCards(nil)
		end
		return encode({ ok = w ~= nil, flatCards = if w then w.Debug().flatCards else nil })
	end,
	RoomOff = function(): string
		local w = room()
		if w then
			closeRoom()
			w._SetEnabled(false)
		end
		return encode({ ok = w ~= nil, on = if w then w.On() else false })
	end,
	RoomOn = function(): string
		local w = room()
		if w then
			w._SetEnabled(nil)
		end
		return encode({ ok = w ~= nil, on = if w then w.On() else false })
	end,
	WorldLightOn = function(): string
		local w = room()
		if w then
			w._Break("WorldLight", true)
		end
		return encode({ ok = w ~= nil, worldLight = w ~= nil })
	end,
	WorldLightOff = function(): string
		local w = room()
		if w then
			w._Break("WorldLight", false)
		end
		return encode({ ok = w ~= nil, worldLight = false })
	end,
	State = function(): string
		local w = room()
		return encode({ ok = w ~= nil, state = if w then w.Debug() else nil })
	end,
}

-- Every answer carries its id: MetaHarness's clientEvidence keeps only a reading whose id matches.
local function run(id: unknown): string
	local name = tostring(id)
	local reading = if type(id) == "string" then READINGS[id] else nil
	if not reading then
		return encode({ id = name, ok = false, why = "unknown reading " .. name })
	end
	local ok, result = pcall(reading)
	if not ok then
		if string.find(name, "^C134") then
			-- A C134 reading that stopped part way keeps no preview past its close.
			pcall(function()
				stageApi()._SetBreak("KeepFx", false)
				fxApi().ClearPreview()
			end)
		end
		if string.find(name, "^C153") then
			-- A C153 reading that stopped part way leaves none of its overrides behind.
			pcall(UIKit._SetReduced, false)
			pcall(breakRule, "GenericTryOnSound", false)
			pcall(function()
				local wardrobeStage = stageApi()
				wardrobeStage._SetBreak("SparkleAnyRarity", false)
				wardrobeStage.SetMatchLook(nil)
			end)
		end
		return encode({ id = name, ok = false, why = tostring(result) })
	end
	local decoded, out = pcall(HttpService.JSONDecode, HttpService, result)
	if not decoded or type(out) ~= "table" then
		return encode({ id = name, ok = false, why = "the reading did not encode" })
	end
	out.id = name
	return encode(out)
end

function WardrobeProbe.Init(tools: Deps)
	assert(Config.IsStudio, "WardrobeProbe runs in Studio only")
	deps = tools
	if not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
end

return WardrobeProbe
