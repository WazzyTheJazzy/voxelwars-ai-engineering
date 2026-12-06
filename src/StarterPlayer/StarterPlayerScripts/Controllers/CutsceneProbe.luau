--!strict
--[[
	CutsceneProbe (client, Studio only)
	===================================
	The client half of harness checks C50-C53, C55, C57-C62, C125 and C130. The harness runs on the server and no remote
	reaches it, so the walkthrough carries the answer across, the way it reads AnimationDebug:
	  Client chunk: return game.Players.LocalPlayer.PlayerScripts.Controllers.CutsceneProbe.Run:Invoke("C50")
	  Server chunk: local call = game.ServerStorage.VoxelTest.HarnessCall
	                call:Invoke("clientEvidence", { id = "C50", json = <the string above> })
	                return call:Invoke("check", { id = "C50" })
	It previews rolls only, on real source, and moves no currency. The only thing it sends is C53Hotbar's
	change of hotbar slot, through the real Hotbar. MetaUI requires it only under Config.IsStudio.

	For a capture or a measurement, Run also takes:
	  "Hold", crateId, rarity, duplicate, itemId?   a reveal on the hand-turned clock
	  "Seek", seconds                               turns it to a storyboard time
	  "Release"                                     closes it and gives the real clock back
	  "Open", panelName / "Close"                   a panel
	  "Counts"                                      Icon3D.Debug() and the preview rig count
	  "LowEnd", on                                  the low-end path on this machine
	  "State"                                       what every way out must restore
	  "Orbit", yaw, distance, height                holds the camera on the character, 0 = its front; no yaw lets go
	  "Stance"                                      the stance controller and the rig's Base clip, as numbers
	  "ViewModel"                                   the first-person hand, and what the engine hides of the body
	C125 (class gear; its server half is VoxelTest.GearHarness, which judges these readings):
	  "C125Cards"         the Classes panel's 8 portrait rigs and their gear, a classless control rig, the
	                      Locker's rig, the low-end path's portraits, the atlas and the rigs left after closing;
	                      REVISION 2: the clip each card plays, and the Knight card mounted with no clip
	  "C125FirstPerson"   the local character's gear in first person, the view model, and third person again
	  "C114Gear"          the switch-off reading: rows, the boot copy and the atlas as this client sees them,
	                      and the clip the Knight card plays
	C130 (kit art, Slice 8a; its server half is VoxelTest.KitArtHarness, which judges these readings). Probes are
	client-local clones of a voxel template with KitProbe = true in their family's folder, removed before returning:
	  "C130Client"        with the Locker open on its Cape tab: the cape cards' kit Models and a hidden template's
	                      mount (WearOnly), Assets.Wearables' names (Boot), the switch-off identity over the census
	                      (Rollback), what this client can see of the server (ServerOnly), and every client site
	                      through a probe: Icon3D, RigPreview, BowRig, the cutscene chest and item, Preload (Sites)
	  "C130ArrowArm"      a Bow_Arrow probe and a watch on Workspace.ArrowFlights; then the server's t130Arrow
	  "C130ArrowRead"     whether the first FlyingArrow carried the probe; removes the probe and the watch
	  "C130Worn"          the local character's worn hat and cape and the hub bots' worn pieces, by KitKey
	C153 Stands (R2-S10-FEEL, the reveal stands; its server half is VoxelTest.FeelHarness). On the hand-turned clock:
	  "C153Stands"        control ChestCutscene._SetStands(false) (no stand), then Head_Crown on its head stand (built
	                      unparented at 3.0, risen from the mouth at 3.81, on the Handle at 4.3, half turned with the
	                      item at 5.5, still at 7.2 and 7.7), Cape_Starfall's hanger behind its outside, the Knight
	                      outfit on its class mannequin and Head_KnightHelm on its head form, each facing Cam_End at
	                      4.3 and 7.2 (fix round 1; its control ChestCutscene._SetBreak("KitFaceDefault") shows both
	                      backs), Title_Rookie with none and swaying, none with KitAssets._SetEnabled(false), and at
	                      rest with no turn under UIKit._SetReduced(true). Every override is reset
]]

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Theme = require(Shared:WaitForChild("Theme"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local ChestCutscene = require(script.Parent:WaitForChild("ChestCutscene"))
local Icon3D = require(script.Parent:WaitForChild("Icon3D"))
local Hotbar = require(script.Parent:WaitForChild("Hotbar"))
local RigPreview = require(script.Parent:WaitForChild("RigPreview"))
local Interact = require(script.Parent:WaitForChild("Interact"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local WalletDisplay = require(script.Parent:WaitForChild("WalletDisplay"))
local AnimationData = require(Shared:WaitForChild("AnimationData"))
local IconRects = require(Shared:WaitForChild("IconRects"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Stance: any = if Theme.Polish.Enabled
	then require(script.Parent:WaitForChild("Stance"))
	else nil
local ViewModel: any = if Theme.Polish.Enabled
	then require(script.Parent:WaitForChild("ViewModel"))
	else nil

local META = Config.Meta
local player = Players.LocalPlayer
-- Seconds into the storyboard, all before Times.LidOpen; the harness refuses any other.
local SAMPLE_TIMES = { 0.15, 0.3, 0.45, 0.62, 0.9, 1.05, 1.3, 1.6, 1.9, 2.19 }
local MID_SECONDS = 0.6
local THROW_SECONDS = 0.5
local BUDGET_SECONDS = Theme.Voxel3D.TurnSeconds * 2 + 0.5 -- past two changes of turn
local PROBE_CRATE = "Wood"
local PROBE_RARITY = "Rare"
local PROBE_MODE = "ProbeMatch"
local PANEL_NAMES = {
	"UpgradesPanel",
	"CratesPanel",
	"ClassesPanel",
	"LockerPanel",
	"ModePicker",
	"IndexPanel",
	"ShopPanel",
}
local INDEX_ALL = "All"
local SCROLL_STOPS = { 0, 0.5, 1 } -- shares of the scroll range
local SCROLL_SETTLE_SECONDS = 0.25
local STILL_SECONDS = 1.5
local SETTLE_SLACK = 0.3
local FEED_WAIT_SECONDS = 8
local RESOURCE_NAMES = { "Iron", "Gold", "Diamond", "Emerald" }
local IGNORED_ON_MODE = { CratesVisible = true, Touch = true }

export type Deps = {
	Rewards: any,
	Open: (string) -> (),
	Close: () -> (),
	IndexPage: (string) -> (),
	LockerTab: (string) -> (),
}

local CutsceneProbe = {}

local deps: Deps? = nil

local function digest(text: string): string
	local hash = 5381
	for index = 1, #text do
		hash = (hash * 33 + string.byte(text, index)) % 4294967296
	end
	return string.format("%08x", hash)
end

-- Every 2D part the overlay shows, with what would give a rarity away.
local function overlaySignature(moment: Instance?): string
	local lines: { string } = {}
	for _, inst in if moment then moment:GetDescendants() else {} do
		if inst:IsA("GuiObject") and inst.Visible then
			local line = inst.Name .. " " .. inst.BackgroundTransparency
			if inst:IsA("ImageLabel") then
				line ..= " " .. inst.Image .. " " .. tostring(inst.ImageColor3)
			elseif inst:IsA("TextLabel") or inst:IsA("TextButton") then
				line ..= " " .. inst.Text
			end
			table.insert(lines, line)
		end
	end
	table.sort(lines)
	return table.concat(lines, "\n")
end

local function firstDifference(a: string, b: string): string
	local linesA, linesB = string.split(a, "\n"), string.split(b, "\n")
	for index = 1, math.max(#linesA, #linesB) do
		if linesA[index] ~= linesB[index] then
			return tostring(linesA[index]) .. " <> " .. tostring(linesB[index])
		end
	end
	return "none"
end

-- Every way a roll can differ before the lid: each rarity new and duplicate, and one item of each slot.
local function c50Cases(): { { Key: string, Rarity: string, Duplicate: boolean, Item: string? } }
	local cases: { { Key: string, Rarity: string, Duplicate: boolean, Item: string? } } = {}
	for _, rarity in META.RarityOrder do
		table.insert(cases, { Key = rarity, Rarity = rarity, Duplicate = false, Item = nil })
		table.insert(
			cases,
			{ Key = rarity .. ":dup", Rarity = rarity, Duplicate = true, Item = nil }
		)
	end
	local slots: { [string]: boolean } = {}
	for _, row in META.Cosmetics.List do
		if not slots[row.Slot] then
			slots[row.Slot] = true
			table.insert(cases, {
				Key = row.Slot .. ":" .. row.Id,
				Rarity = row.Rarity,
				Duplicate = false,
				Item = row.Id,
			})
		end
	end
	return cases
end

local function runC50(api: any): { [string]: any }
	local crates: { [string]: any } = {}
	local mismatch: string? = nil
	local stalled: string? = nil
	local cases = c50Cases()
	for _, crateId in META.Crates.Order do
		local perCase: { [string]: { string } } = {}
		local baseline: { string } = {}
		for _, entry in cases do
			api.SetProbe(true, nil)
			if not api.Preview(crateId, entry.Rarity, entry.Duplicate, entry.Item) then
				api.Close()
				api.SetProbe(false, nil)
				return { stageMissing = true }
			end
			local digests: { string } = {}
			for index, seconds in SAMPLE_TIMES do
				ChestCutscene._Seek(seconds)
				local text = ChestCutscene._Snapshot() .. "\n" .. overlaySignature(api.Moment())
				-- A clock that never moved compares one frozen frame with itself, and that always matches.
				local want = string.format("clock %.3f\n", seconds)
				if not stalled and string.sub(text, 1, #want) ~= want then
					stalled = string.format("%s %s at %.2fs", crateId, entry.Key, seconds)
				end
				digests[index] = digest(text)
				if not baseline[index] then
					baseline[index] = text
				elseif baseline[index] ~= text and not mismatch then
					local where = string.format("%s %s at %.2fs: ", crateId, entry.Key, seconds)
					mismatch = where .. firstDifference(baseline[index], text)
				end
			end
			api.Close()
			perCase[entry.Key] = digests
		end
		crates[crateId] = perCase
	end
	api.SetProbe(false, nil)
	return { times = SAMPLE_TIMES, crates = crates, mismatch = mismatch, stalled = stalled }
end

local function previewRigCount(): number
	local count = 0
	for name in AnimationPlayer.DebugState().rigs do
		if string.sub(name, 1, 8) == "Preview_" then
			count += 1
		end
	end
	return count
end

local function restoreState(): { [string]: any }
	local camera = workspace.CurrentCamera
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local hud = playerGui and playerGui:FindFirstChild("HubHud")
	local panels = playerGui and playerGui:FindFirstChild("HubPanels")
	local crates = panels and panels:FindFirstChild("CratesPanel")
	local moments = playerGui and playerGui:FindFirstChild("Moments")
	local reveal = moments and moments:FindFirstChild("CrateReveal")
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local debug = ChestCutscene.Debug()
	local cameraChildren: { string } = {}
	for _, child in camera:GetChildren() do
		if child.Name ~= "RewardBloom" and child.Name ~= "RewardGrade" then
			table.insert(cameraChildren, child.Name)
		end
	end
	table.sort(cameraChildren)
	return {
		CameraType = camera.CameraType.Name,
		Subject = if camera.CameraSubject then camera.CameraSubject:GetFullName() else "none",
		Fov = string.format("%.2f", camera.FieldOfView),
		CameraChildren = table.concat(cameraChildren, ","),
		Hud = hud ~= nil and hud:IsA("ScreenGui") and hud.Enabled,
		Panels = panels ~= nil and panels:IsA("ScreenGui") and panels.Enabled,
		CratesVisible = crates ~= nil and crates:IsA("GuiObject") and crates.Visible,
		Touch = GuiService.TouchControlsEnabled,
		Frozen = debug.ControlsFrozen,
		RootAnchored = root ~= nil and root:IsA("BasePart") and root.Anchored,
		WalletHeld = WalletDisplay.IsHeld(),
		RevealShown = reveal ~= nil and reveal:IsA("GuiObject") and reveal.Visible,
		Playing = debug.Playing,
		StageParented = debug.StageParented,
		Wipe = playerGui ~= nil and playerGui:FindFirstChild("ChestWipe") ~= nil,
		PreviewRigs = previewRigCount(),
	}
end

local function stateDifference(
	before: { [string]: any },
	after: { [string]: any },
	ignored: any
): string
	local lines: { string } = {}
	for key, value in before do
		if after[key] ~= value and not (ignored and ignored[key]) then
			table.insert(lines, key .. ": " .. tostring(value) .. " -> " .. tostring(after[key]))
		end
	end
	table.sort(lines)
	return table.concat(lines, "; ")
end

-- True when the cutscene really had the camera, the HUD and the controls.
local function tookOver(): boolean
	local state = restoreState()
	return state.Playing
		and state.Frozen
		and state.RootAnchored
		and state.CameraType == Enum.CameraType.Scriptable.Name
		and state.StageParented
		and state.Hud == false
		and state.Panels == false
end

local function modePath()
	player:SetAttribute("Mode", PROBE_MODE)
	task.wait()
	player:SetAttribute("Mode", nil)
	task.wait()
end

local function endFrameShows(api: any): boolean
	local moment = api.Moment()
	local nice = moment and moment:FindFirstChild("NiceButton")
	local name = moment and moment:FindFirstChild("ItemName")
	return moment ~= nil
		and moment.Visible
		and nice ~= nil
		and nice.Visible
		and name ~= nil
		and name.Visible
end

-- Each row runs one way out. note() reads whether the cutscene really took over; record() keeps what
-- an end frame showed. Nice, Wear and Timeout share closeReveal, the one function their paths call;
-- real buttons, a real timeout and a real death are the computer-player's.
local function exitRows(
	api: any,
	note: () -> (),
	record: (boolean) -> ()
): { { Name: string, Run: () -> (), Ignored: any } }
	local function start()
		api.SetProbe(true, nil)
		api.Preview(PROBE_CRATE, PROBE_RARITY, false)
		ChestCutscene._Seek(MID_SECONDS)
		note()
	end
	local function close()
		start()
		api.Close()
	end
	return {
		{ Name = "Nice", Run = close, Ignored = nil },
		{ Name = "Wear", Run = close, Ignored = nil },
		{ Name = "Timeout", Run = close, Ignored = nil },
		{
			Name = "Mode",
			Run = function()
				start()
				modePath()
			end,
			Ignored = IGNORED_ON_MODE,
		},
		{
			Name = "Character",
			Run = function()
				start()
				ChestCutscene._TestAbort()
			end,
			Ignored = nil,
		},
		{
			Name = "NewRoll",
			Run = function()
				start()
				api.Preview(PROBE_CRATE, PROBE_RARITY, true)
				ChestCutscene._Seek(MID_SECONDS)
				record(tookOver())
				api.Close()
			end,
			Ignored = nil,
		},
		{
			Name = "Skip",
			Run = function()
				start()
				api.Skip()
				record(endFrameShows(api) and tookOver())
				api.Close()
			end,
			Ignored = nil,
		},
		{
			Name = "Error",
			Run = function()
				api.SetProbe(true, THROW_SECONDS)
				api.Preview(PROBE_CRATE, PROBE_RARITY, false)
				ChestCutscene._Seek(THROW_SECONDS / 2)
				note()
				ChestCutscene._Seek(MID_SECONDS)
				local current = api.Current()
				record(
					current ~= nil
						and current.Cutscene == false
						and endFrameShows(api)
						and not tookOver()
				)
				api.Close()
			end,
			Ignored = nil,
		},
	}
end

-- A missing chest model plays the 2D storyboard instead. Renamed on this client only.
local function fallbackRun(api: any): { [string]: any }
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = assets and assets:FindFirstChild("Models")
	local chest = models and models:FindFirstChild("Chest_" .. PROBE_CRATE)
	local realName = if chest then chest.Name else ""
	if chest then
		chest.Name = realName .. "_ProbeHidden"
	end
	api.SetProbe(true, nil)
	api.Preview(PROBE_CRATE, PROBE_RARITY, false)
	local current = api.Current()
	local moment = api.Moment()
	local crate = moment and moment:FindFirstChild("Crate")
	local out = {
		Reveal = current ~= nil,
		Cutscene = current ~= nil and current.Cutscene == true,
		Crate2D = crate ~= nil and crate:IsA("GuiObject") and crate.Visible,
	}
	api.Close()
	if chest then
		chest.Name = realName
	end
	return out
end

local function runC51(api: any, tools: Deps): { [string]: any }
	local exits: { [string]: any } = {}
	local stageMissing = false
	local entered = false
	local midFrame: boolean? = nil
	local rows = exitRows(api, function()
		entered = tookOver()
	end, function(shown: boolean)
		midFrame = shown
	end)
	for _, row in rows do
		tools.Open("CratesPanel")
		task.wait()
		local before = restoreState()
		entered = false
		midFrame = nil
		local ok, err = pcall(row.Run)
		task.wait()
		local after = restoreState()
		exits[row.Name] = {
			ok = ok,
			error = if ok then nil else tostring(err),
			enteredStage = entered,
			midFrame = midFrame,
			difference = stateDifference(before, after, row.Ignored),
		}
		stageMissing = stageMissing or not entered
		tools.Close()
		task.wait()
	end
	api.SetProbe(false, nil)
	local fallback = fallbackRun(api)
	api.SetProbe(false, nil)
	tools.Close()
	return {
		stageMissing = stageMissing,
		exits = exits,
		fallback = fallback,
		touchAfter = GuiService.TouchControlsEnabled,
	}
end

-- Preview rigs AnimationPlayer is really updating, not what Icon3D believes it asked for.
local function movingRigCount(): number
	local count = 0
	for name, row in AnimationPlayer.DebugState().rigs do
		if string.sub(name, 1, 8) == "Preview_" and not row.paused then
			count += 1
		end
	end
	return count
end

local function budgetLimit(): number
	return if RewardFx.IsLowEnd()
		then Theme.Voxel3D.LowEndMaxAnimating
		else Theme.Voxel3D.MaxAnimating
end

-- The Index's All page at the top, the middle and the bottom: live viewports against what fits plus one row.
local function scanIndex(tools: Deps): { [string]: any }
	tools.IndexPage(INDEX_ALL)
	local playerGui = player:FindFirstChild("PlayerGui")
	local panels = playerGui and playerGui:FindFirstChild("HubPanels")
	local grid = panels and panels:FindFirstChild("IndexGrid", true)
	if not grid or not grid:IsA("ScrollingFrame") then
		return { missingGrid = true }
	end
	local out = { cards = 0, stops = {} :: { any } }
	for _, share in SCROLL_STOPS do
		task.wait(SCROLL_SETTLE_SECONDS)
		local range = math.max(0, grid.AbsoluteCanvasSize.Y - grid.AbsoluteSize.Y)
		grid.CanvasPosition = Vector2.new(0, range * share)
		task.wait(SCROLL_SETTLE_SECONDS)
		local top, bottom = grid.AbsolutePosition.Y, grid.AbsolutePosition.Y + grid.AbsoluteSize.Y
		local rows: { [number]: number } = {}
		local rowCount, cards, unmounted, outside = 0, 0, 0, 0
		local columns = 0
		for _, cell in grid:GetChildren() do
			if cell:IsA("GuiObject") and string.sub(cell.Name, 1, 10) == "IndexCell_" then
				cards += 1
				local y = cell.AbsolutePosition.Y
				local inView = y + cell.AbsoluteSize.Y > top and y < bottom
				local icon = cell:FindFirstChild("Icon")
				local mounted = icon ~= nil and icon:FindFirstChild("Icon3D") ~= nil
				local key = if icon then icon:GetAttribute("IconKey") else nil
				if inView then
					rows[y] = (rows[y] or 0) + 1
					columns = math.max(columns, rows[y])
					if not mounted and type(key) == "string" and Icon3D.KindOf(key) then
						unmounted += 1
					end
				elseif mounted then
					outside += 1
				end
			end
		end
		for _ in rows do
			rowCount += 1
		end
		out.cards = cards
		table.insert(out.stops, {
			live = Icon3D.Debug().live,
			allowed = (rowCount + 1) * columns,
			unmounted = unmounted,
			outside = outside,
		})
	end
	grid.CanvasPosition = Vector2.zero
	return out
end

local function runC53(tools: Deps): { [string]: any }
	local limit = budgetLimit()
	local panels: { [string]: any } = {}
	local index: { [string]: any }? = nil
	for _, name in PANEL_NAMES do
		-- What is live before a panel opens is not that panel's (TrainingHud's chest icon stays live after a
		-- Training visit, S67 final-checks #4): C53 judges what each panel leaves against these.
		local before = Icon3D.Debug()
		local rigsBefore = previewRigCount()
		tools.Open(name)
		if name == "IndexPanel" then
			index = scanIndex(tools)
		end
		local peakLive, peakAnimating, peakRigsMoving = 0, 0, 0
		local started = os.clock()
		repeat
			task.wait()
			local counts = Icon3D.Debug()
			peakLive = math.max(peakLive, counts.live)
			peakAnimating = math.max(peakAnimating, counts.animating)
			peakRigsMoving = math.max(peakRigsMoving, movingRigCount())
		until os.clock() - started >= BUDGET_SECONDS
		local rigsOpen = previewRigCount()
		tools.Close()
		task.wait()
		local closed = Icon3D.Debug()
		panels[name] = {
			peakLive = peakLive,
			peakAnimating = peakAnimating,
			peakRigsMoving = peakRigsMoving,
			rigsOpen = rigsOpen,
			liveBefore = before.live,
			animatingBefore = before.animating,
			rigsBefore = rigsBefore,
			liveAfter = closed.live,
			animatingAfter = closed.animating,
			rigsAfter = previewRigCount(),
			pooled = closed.pooled,
		}
	end
	return { limit = limit, panels = panels, index = index }
end

-- What a match surface does while nothing changes. Budget: no Heartbeat loop and nothing moving.
local function sampleStill(seconds: number): { [string]: any }
	local peakLive, peakAnimating, loopFrames, frames = 0, 0, 0, 0
	local started = os.clock()
	repeat
		task.wait()
		local counts = Icon3D.Debug()
		frames += 1
		peakLive = math.max(peakLive, counts.live)
		peakAnimating = math.max(peakAnimating, counts.animating)
		if counts.looping then
			loopFrames += 1
		end
	until os.clock() - started >= seconds
	return {
		peakLive = peakLive,
		peakAnimating = peakAnimating,
		loopFrames = loopFrames,
		frames = frames,
	}
end

local function runC53Hotbar(): { [string]: any }
	local mode = player:GetAttribute("Mode")
	task.wait(STILL_SECONDS)
	local still = sampleStill(STILL_SECONDS)
	local state, selected = Hotbar.GetState()
	local other: number? = nil
	local filled = 0
	for slot = 1, Config.Inventory.SlotCount do
		if state[slot] then
			filled += 1
			if slot ~= selected then
				other = slot
			end
		end
	end
	local settled = nil
	if other then
		Hotbar.Select(other)
		task.wait(Theme.Voxel3D.Shots.Settle.Seconds + SETTLE_SLACK)
		settled = sampleStill(STILL_SECONDS)
	end
	return {
		mode = mode,
		filled = filled,
		still = still,
		afterChange = settled,
		changed = other ~= nil,
	}
end

-- C53's shop half. Run sheet: in a Bed Wars match, stand at the arena's Props.Shopkeeper and turn the camera
-- toward its ShopPrompt before the E (camera.CFrame = CFrame.lookAt(camera.CFrame.Position, the prompt's part
-- position), set once, as a player turning the view): the prompt shows only while it is on screen (S67
-- final-checks #7). Press the real E, then Run("C53Shop") with ItemShop open; evidence C53Shop, then check C53.
local function runC53Shop(): { [string]: any }
	local playerGui = player:FindFirstChild("PlayerGui")
	local shop = playerGui and playerGui:FindFirstChild("ItemShop")
	local open = shop ~= nil and shop:IsA("ScreenGui") and shop.Enabled
	local still = sampleStill(STILL_SECONDS)
	local grid = shop and shop:FindFirstChild("Grid", true)
	local mounted, cells = 0, 0
	if grid then
		for _, cell in grid:GetChildren() do
			if string.sub(cell.Name, 1, 9) == "ItemCell_" then
				cells += 1
				local icon = cell:FindFirstChild("Icon")
				if icon and icon:FindFirstChild("Icon3D") then
					mounted += 1
				end
			end
		end
	end
	return { open = open, still = still, cells = cells, mounted = mounted }
end

-- Every key the flat atlas served: what draws it, and whether any live label is still on the v3 atlas.
local function runC52(): { [string]: any }
	local keys: { string } = {}
	local function add(key: string)
		table.insert(keys, key)
	end
	for _, row in META.Cosmetics.List do
		add("Cos_" .. row.Id)
	end
	for id, item in Items :: any do
		if type(item) == "table" then
			add("Item_" .. id)
		end
	end
	for _, key in Theme.ItemShopIcons do
		add(key)
	end
	add("Item_Boots")
	for _, id in META.Classes.Order do
		add("Class_" .. id)
	end
	for _, row in META.LockerTabs do
		add("Slot_" .. row.Tab)
	end
	for _, id in META.Upgrades.Order do
		add("Upgrade_" .. id)
	end
	for id in Config.Modes do
		add("Mode_" .. id)
	end
	for _, id in RESOURCE_NAMES do
		add("Res_" .. id)
	end
	local counts = { mesh = 0, cube = 0, head = 0, rig = 0, atlas = 0 }
	local missing: { string } = {}
	for _, key in keys do
		local kind = Icon3D.KindOf(key)
		if not kind and string.sub(key, 1, 6) == "Class_" then
			kind = "rig"
		end
		if not kind and IconRects.Rects[key] then
			kind = "atlas"
		end
		if kind then
			counts[kind] += 1
		else
			table.insert(missing, key)
		end
	end
	-- The cells only v4 has, through the real SetIcon: the atlas beats a key's old pixel row.
	local v4Cells, onAtlas = 0, 0
	local notOnAtlas: { string } = {}
	local fellTo = { row = 0, hidden = 0, v3 = 0, other = 0 } -- where a key went if v4 failed to load
	for key, rect in IconRects.V4Only do
		v4Cells += 1
		local label = Instance.new("ImageLabel")
		UIKit.SetIcon(label, key)
		if
			label.Image == IconRects.Atlas
			and label.ImageRectOffset == Vector2.new(rect[1], rect[2])
			and label.Visible
		then
			onAtlas += 1
		else
			table.insert(notOnAtlas, key)
			local fell = if label.Image == IconRects.AtlasV3
				then "v3"
				elseif label.Image ~= "" and label.Image == Theme.Icons[key] then "row"
				elseif not label.Visible then "hidden"
				else "other"
			fellTo[fell] += 1
		end
		label:Destroy()
	end
	local noCell: { string } = {}
	for _, key in keys do
		if not IconRects.Rects[key] then
			table.insert(noCell, key)
		end
	end
	local v3Live = 0
	local playerGui = player:FindFirstChild("PlayerGui")
	for _, inst in if playerGui then playerGui:GetDescendants() else {} do
		if
			(inst:IsA("ImageLabel") or inst:IsA("ImageButton"))
			and inst.Image == IconRects.AtlasV3
		then
			v3Live += 1
		end
	end
	return {
		keys = #keys,
		counts = counts,
		missing = missing,
		v3Live = v3Live,
		atlas = IconRects.Atlas,
		v4Cells = v4Cells,
		onAtlas = onAtlas,
		notOnAtlas = notOnAtlas,
		fellTo = fellTo,
		noCell = noCell,
	}
end

-- Every clip of the voxel animation pack: a row, keys that fit it, and a rig that really moves in it.
local PACK_CLIPS = {
	"Swing_1",
	"Swing_2",
	"Swing_3",
	"Swing_Heavy",
	"Land_Soft",
	"Land_Hard",
	"Stumble_Back",
	"Tumble_Air",
	"Void_Flail",
	"Mine_New",
	"Place_Right",
	"Place_Left",
	"Eat_Steak",
	"Eat_Apple",
	"Bow_Release_New",
	"Bow_Draw_New",
	"Respawn_Pop",
	"Win_Dance1",
	"Win_Dance2",
	"Win_Dance3",
	"Lose_Slump",
	"Kill_Flex",
	"Idle_LookAround",
	"Idle_Stretch",
	"Idle_TapFoot",
	"Idle_Scratch",
	"Portal_Dive",
	"Keeper_Wave",
	"Keeper_Beckon",
	"Keeper_Nod",
	"Keeper_Shrug",
	"Keeper_CountCoins",
	"Keeper_Polish",
	"Keeper_Hammer",
}
if Theme.Polish.Enabled then
	for _, name in
		{ "Swing_Single", "Sprint", "Crouch_Idle", "Crouch_Walk", "Jump_New", "Fall_New" }
	do
		table.insert(PACK_CLIPS, name)
	end
end
local PACK_READ_SECONDS = 0.12
local POSE_WAIT_SECONDS = 3 -- a hidden Studio window updates slowly
local PACK_MIN_MOTION = 0.1 -- radians or studs; Idle itself sways Neck and the shoulders by up to 0.094

-- Whether a clip's own keys leave rest. This rig runs Idle under every clip, and Idle moves Neck and both
-- shoulders, so a Motor6D's Transform cannot say what the clip did.
local function clipMoves(clip: any): boolean
	for _, track in clip.Tracks do
		for _, q in track.Q or {} do
			if 2 * math.acos(math.min(1, math.abs(q[1]))) > PACK_MIN_MOTION then
				return true
			end
		end
		for _, p in track.P or {} do
			if Vector3.new(p[1], p[2], p[3]).Magnitude > PACK_MIN_MOTION then
				return true
			end
		end
	end
	return false
end

local function runC56(): { [string]: any }
	local folder = workspace:FindFirstChild(META.Hub.NpcFolderName)
	local source: Model? = nil
	for _, child in if folder then folder:GetChildren() else {} do
		if child:IsA("Model") and child:GetAttribute("Role") then
			source = child
			break
		end
	end
	if not source then
		return { count = #PACK_CLIPS, noRig = true }
	end
	local rig = source:Clone()
	rig.Name = "C56Rig"
	-- Attached before it is parented, so it is a preview and never a tagged world rig.
	AnimationPlayer.AttachPreview(rig)
	rig:PivotTo(CFrame.new(0, 2000, 0))
	rig.Parent = workspace
	local noRow, noData, badRow, notPlaying, still = {}, {}, {}, {}, {}
	task.wait(PACK_READ_SECONDS)
	local clips = (AnimationData :: any).Clips
	for _, name in PACK_CLIPS do
		local row = Config.Anim.ClipRows[name]
		local clip = clips[name]
		if not row then
			table.insert(noRow, name)
		elseif not clip then
			table.insert(noData, name)
		else
			local fits = clip.Loop == row.Loop
			for joint in clip.Tracks do
				fits = fits and table.find(row.Mask, joint) ~= nil
			end
			if not fits then
				table.insert(badRow, name)
			end
			AnimationPlayer.Play(rig, name)
			task.wait(math.min(PACK_READ_SECONDS, clip.Length / 2))
			local state = AnimationPlayer.DebugState().rigs["Preview_" .. rig.Name]
			if not state or state[string.lower(row.Layer)] ~= name then
				table.insert(notPlaying, name)
			end
			if not clipMoves(clip) then
				table.insert(still, name)
			end
		end
	end
	rig:Destroy()
	return {
		count = #PACK_CLIPS,
		noRow = noRow,
		noData = noData,
		badRow = badRow,
		notPlaying = notPlaying,
		still = still,
		version = (AnimationData :: any).Version,
	}
end

-- What the hotbar would draw for every item row.
local function runC55(): { [string]: any }
	local kinds: { [string]: string } = {}
	for id, item in Items :: any do
		if type(item) == "table" then
			kinds[id] = Icon3D.KindOf("Item_" .. id) or "none"
		end
	end
	return { kinds = kinds }
end

-- The harness's frameFeed sends one real Hud_Notice per Frame row: each line's stroke as it lands.
local function runC57(): { [string]: any }
	local playerGui = player:FindFirstChild("PlayerGui")
	local hud = playerGui and playerGui:FindFirstChild("MatchHud")
	local feed = hud and hud:FindFirstChild("KillFeed")
	local lines: { any } = {}
	local connection = Net.Get("Hud_Notice").OnClientEvent
		:Connect(function(text: unknown, kind: unknown)
			if kind ~= "Kill" and kind ~= "FinalKill" then
				return
			end
			task.defer(function()
				local line = feed and feed:FindFirstChild("Line1")
				local stroke = line and line:FindFirstChild(Theme.Voxel3D.FrameStroke.Name)
				table.insert(lines, {
					text = text,
					shown = line ~= nil and line:IsA("TextLabel") and line.Text == text,
					color = if stroke and stroke:IsA("UIStroke") then stroke.Color:ToHex() else nil,
				})
			end)
		end)
	task.wait(FEED_WAIT_SECONDS)
	connection:Disconnect()
	return { lines = lines }
end

local function runC57Cards(tools: Deps): { [string]: any }
	tools.Open("LockerPanel")
	tools.LockerTab("Frame")
	task.wait()
	local playerGui = player:FindFirstChild("PlayerGui")
	local panels = playerGui and playerGui:FindFirstChild("HubPanels")
	local grid = panels and panels:FindFirstChild("ItemGrid", true)
	local cards: { [string]: string? } = {}
	for _, row in META.Cosmetics.List do
		if row.Slot == "Frame" then
			local card = grid and grid:FindFirstChild("ItemCard_" .. row.Id)
			local border = card and card:FindFirstChild("Border")
			cards[row.Id] = if border and border:IsA("UIStroke") then border.Color:ToHex() else nil
		end
	end
	tools.LockerTab(META.LockerTabs[1].Tab)
	tools.Close()
	return { cards = cards }
end

-- ─── The polish round's checks ─────────────────────────────────────────────

local SETTLE_SECONDS = 0.45
local WAIT_LIMIT_SECONDS = 3

local function waitUntil(test: () -> boolean, seconds: number?): boolean
	local deadline = os.clock() + (seconds or WAIT_LIMIT_SECONDS)
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait()
	end
	return test()
end

local function localRig(): (Model?, BasePart?, Humanoid?)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character and root and root:IsA("BasePart") and humanoid then
		return character, root, humanoid
	end
	return nil, nil, nil
end

-- Every clip rig `name` started since `since`, whose name passes `keep`.
local function clipsSince(since: number, name: string, keep: (string) -> boolean): { string }
	local out: { string } = {}
	for _, row in AnimationPlayer.DebugLog(false) do
		if row.At >= since and row.Rig == name and keep(row.Clip) then
			table.insert(out, row.Clip)
		end
	end
	return out
end

local function isSwingClip(clip: string): boolean
	return string.sub(clip, 1, 5) == "Swing"
end

local C58_SWING_GAP = 0.25
local C58_SWINGS = 3
local C58_SPAM_CLICKS = 8
local C58_SPAM_GAP = 0.05

-- The local rig through the action Interact reports, with this in its hand. Nil id: an empty hand.
local function swingsHolding(itemId: string?): { string }
	local character = player.Character
	if not character then
		return {}
	end
	local state, selected = Hotbar.GetState()
	local slot: number? = nil
	for index = 1, Config.Inventory.SlotCount do
		local row = state[index]
		if (itemId and row and row.Id == itemId) or (not itemId and not row) then
			slot = index
			break
		end
	end
	if not slot then
		return { "no slot" }
	end
	if slot ~= selected then
		Hotbar.Select(slot)
	end
	waitUntil(function()
		local held = character:FindFirstChild("HeldItem")
		return (if held then held:GetAttribute("Item") else nil) == itemId
	end)
	task.wait(SETTLE_SECONDS)
	local since = os.clock()
	for _ = 1, C58_SWINGS do
		Interact._TestAction("Swing")
		task.wait(C58_SWING_GAP)
	end
	return clipsSince(since, character.Name, isSwingClip)
end

local function runC58(): { [string]: any }
	local character = player.Character
	if not character then
		return { noCharacter = true }
	end
	AnimationPlayer.DebugLog(true)
	local started = os.clock()
	local out: { [string]: any } = {
		sword = swingsHolding("WoodSword"),
		pick = swingsHolding("WoodPickaxe"),
		axe = swingsHolding("IronAxe"),
		bare = swingsHolding(nil),
	}
	-- Faster than the gap: the clip waits, however fast he clicks.
	swingsHolding("WoodSword")
	local since = os.clock()
	for _ = 1, C58_SPAM_CLICKS do
		Interact._TestAction("Swing")
		task.wait(C58_SPAM_GAP)
	end
	out.spam = #clipsSince(since, character.Name, isSwingClip)
	out.spamSeconds = C58_SPAM_CLICKS * C58_SPAM_GAP
	task.wait(SETTLE_SECONDS)
	local bots: { string } = {}
	for _, row in AnimationPlayer.DebugLog(false) do
		if row.At >= started and row.Rig ~= character.Name and isSwingClip(row.Clip) then
			table.insert(bots, row.Clip)
		end
	end
	out.bot = bots
	out.gap = (Config.Anim.Voxel :: any).SwingMinPlaySeconds
	return out
end

local C59_FOLLOW_SECONDS = 1.6
local C59_SLIDE_SECONDS = 0.5
local C59_BACK_SECONDS = 0.4
local C59_JUMP_READ_SECONDS = 0.6
local C59_KNOCK = Vector3.new(38, 26, 0) -- Config's knockback, off the +X edge
local C59_PAST_EDGE = 1.5 -- studs past the edge, further than the root reaches back
local C59_RIG_CAMERA = Vector3.new(4, 3, 10)
local WALKER_STEP = "Probe_Walker"

-- Walks through the same Humanoid input the engine's control script uses, one render priority after it and one
-- before the edge guard, so the guard sees what a held key would give it.
local function walk(direction: Vector3, seconds: number)
	local _, _, humanoid = localRig()
	if not humanoid then
		return
	end
	RunService:BindToRenderStep(WALKER_STEP, Enum.RenderPriority.Input.Value + 1, function()
		humanoid:Move(direction, false)
	end)
	task.wait(seconds)
	RunService:UnbindFromRenderStep(WALKER_STEP)
	humanoid:Move(Vector3.zero, false)
end

local function standAt(root: BasePart, at: Vector3)
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = CFrame.new(at)
	task.wait(SETTLE_SECONDS)
end

local function holdCrouch(character: Model, on: boolean)
	Stance._TestCrouch(on)
	local want = if on then "Crouch" else "Walk"
	waitUntil(function()
		return character:GetAttribute(Config.Stance.Attribute) == want
	end)
end

-- On the harness's raised platform (c59Stage), whose edge at +X has a drop of one block to a real floor.
local function runC59(): { [string]: any }
	local character, root, humanoid = localRig()
	local center = player:GetAttribute("C59Stage")
	local half = player:GetAttribute("C59StageHalf")
	if not character or not root or not humanoid then
		return { noStage = true }
	elseif typeof(center) ~= "Vector3" or type(half) ~= "number" then
		return { noStage = true }
	end
	local start = center
	-- How far a blow throws him and how high. The guard never touches velocity.
	local function thrown(): (number, number)
		standAt(root, start)
		local x, y = root.Position.X, root.Position.Y
		root.AssemblyLinearVelocity = C59_KNOCK
		local rise = 0
		local began = os.clock()
		while os.clock() - began < C59_JUMP_READ_SECONDS do
			rise = math.max(rise, root.Position.Y - y)
			task.wait()
		end
		task.wait(SETTLE_SECONDS)
		return root.Position.X - x, rise
	end
	local out: { [string]: any } = { half = half }

	standAt(root, start)
	holdCrouch(character, true)
	out.crouchSpeed = humanoid.WalkSpeed
	local removedBefore = Stance.Debug().guardRemoved
	local y0 = root.Position.Y
	walk(Vector3.xAxis, C59_FOLLOW_SECONDS)
	task.wait(SETTLE_SECONDS)
	out.guardFrames = Stance.Debug().guardRemoved - removedBefore
	out.overhang = root.Position.X - (center.X + half)
	out.heldDrop = y0 - root.Position.Y

	-- A jump at the edge, crouched.
	local jumpFrom = root.Position.Y
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	local peak = jumpFrom
	local jumpStart = os.clock()
	while os.clock() - jumpStart < C59_JUMP_READ_SECONDS do
		peak = math.max(peak, root.Position.Y)
		task.wait()
	end
	task.wait(SETTLE_SECONDS)
	out.jumpRise = peak - jumpFrom
	out.afterJumpDrop = y0 - root.Position.Y

	-- Along the edge, on a diagonal: X is held, Z goes on.
	local z0 = root.Position.Z
	walk(Vector3.new(1, 0, 1).Unit, C59_SLIDE_SECONDS)
	task.wait(SETTLE_SECONDS)
	out.slideZ = root.Position.Z - z0
	out.slideDrop = y0 - root.Position.Y

	-- Back in: an edge never traps him.
	local x0 = root.Position.X
	walk(-Vector3.xAxis, C59_BACK_SECONDS)
	task.wait(SETTLE_SECONDS)
	out.backX = x0 - root.Position.X

	-- A blow, crouched.
	out.knockX, out.knockRise = thrown()

	-- Past the edge with nothing under him, as a push would leave him: the guard stands aside and he falls.
	standAt(root, start + Vector3.new(half + C59_PAST_EDGE, 0, 0))
	out.pushedDrop = y0 - root.Position.Y

	-- The controls: the same blow and the same walk off the same edge, standing up.
	standAt(root, start)
	holdCrouch(character, false)
	out.knockXStanding = thrown()
	standAt(root, start)
	walk(Vector3.xAxis, C59_FOLLOW_SECONDS)
	task.wait(SETTLE_SECONDS)
	out.standingDrop = y0 - root.Position.Y
	standAt(root, start)
	-- The check's server half calls the handler itself, and ends on a new character, which lifts this.
	Stance._TestMute()
	return out
end

-- A bot's rig with the attribute the server set: the clips every other player would be seen in.
-- A rig off the screen gets no update, so the camera goes to it for a moment.
local function runC59Rig(): { [string]: any }
	local camera = workspace.CurrentCamera
	local out: { [string]: any } = {}
	local wasType = camera.CameraType
	for _, model in CollectionService:GetTagged(Config.Character.Rig.Tag) do
		if model:IsA("Model") and model:GetAttribute("BotId") ~= nil then
			local at = model:GetPivot().Position
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = CFrame.lookAt(at + C59_RIG_CAMERA, at)
			task.wait(SETTLE_SECONDS)
			local row = AnimationPlayer.DebugState().rigs[model.Name]
			out[model.Name] = if row then row.base else "no rig"
		end
	end
	camera.CameraType = wasType
	return { bases = out }
end

local C60_BASES = { "Idle", "Walk", "Sprint", "Crouch_Idle", "Crouch_Walk", "Jump_New", "Fall_New" }
local C60_ACTIONS = { "Swing_Single", "Mine_New", "Place_Right", "Eat_Steak", "Bow_Draw_New" }
local C60_SHARES = { 0.1, 0.4, 0.7 }
local C60_POSITION_TOLERANCE = 0.01 -- studs of the RootJoint against Base's
local C60_LEAN_TOLERANCE_DEG = 1 -- degrees against Base's lean with the action's own turn, or part of it, on top
local C60_LIVE_TOLERANCE = 0.08 -- studs: Crouch_Idle's own breath is 0.023 of this
local C60_LIVE_WATCH_SECONDS = 0.3
local C60_SHARE_SLACK = 0.02
local C60_NO_TURN = CFrame.new()

local function angleBetween(a: CFrame, b: CFrame): number
	local _, angle = (a.Rotation:Inverse() * b.Rotation):ToAxisAngle()
	return math.deg(math.abs(angle))
end

local function c60Path(old: boolean): { [string]: any }
	local clips = (AnimationData :: any).Clips
	local smallestShare = 1
	local fails, combos = 0, 0
	local worstMove, worstLean = 0, 0
	local named: { string } = {}
	for _, base in C60_BASES do
		for _, action in C60_ACTIONS do
			local failed = false
			for _, baseShare in C60_SHARES do
				for _, actionShare in C60_SHARES do
					local bt = clips[base].Length * baseShare
					local at = clips[action].Length * actionShare
					local alone = AnimationPlayer.DebugCompose(base, bt, nil, 0, old).RootJoint
					local both = AnimationPlayer.DebugCompose(base, bt, action, at, old).RootJoint
					local own = AnimationPlayer.DebugCompose("Idle", 0, action, at, old).RootJoint
					local moved = (both.Position - alone.Position).Magnitude
					-- What the action added to Base's lean has to be its own turn, whole or cut short by the
					-- row's limit. The old compose throws Base's lean away, so what it adds is something else.
					local added = alone.Rotation:Inverse() * both.Rotation
					local _, addedAngle = added:ToAxisAngle()
					local _, ownAngle = own:ToAxisAngle()
					local share = if math.abs(ownAngle) > 0.001
						then math.abs(addedAngle) / math.abs(ownAngle)
						else 0
					local lean = angleBetween(added, C60_NO_TURN:Lerp(own.Rotation, share))
					if share > 1 + C60_SHARE_SLACK then
						lean = math.max(lean, math.deg(math.abs(addedAngle) - math.abs(ownAngle)))
					end
					smallestShare = math.min(smallestShare, share)
					worstMove = math.max(worstMove, moved)
					worstLean = math.max(worstLean, lean)
					combos += 1
					if moved > C60_POSITION_TOLERANCE or lean > C60_LEAN_TOLERANCE_DEG then
						fails += 1
						failed = true
					end
				end
			end
			if failed then
				table.insert(named, base .. "+" .. action)
			end
		end
	end
	return {
		combos = combos,
		fails = fails,
		worstMove = worstMove,
		worstLean = worstLean,
		smallestShare = smallestShare,
		named = named,
	}
end

-- The live rig, really crouched, really swinging: how far its RootJoint leaves where the crouch had it.
local function c60LiveSwing(motor: Motor6D): number
	local from = 0
	local reads = 0
	local started = os.clock()
	while os.clock() - started < C60_LIVE_WATCH_SECONDS do
		from += motor.Transform.Position.Y
		reads += 1
		task.wait()
	end
	from /= math.max(reads, 1)
	Interact._TestAction("Swing")
	local worst = 0
	started = os.clock()
	while os.clock() - started < C60_LIVE_WATCH_SECONDS do
		worst = math.max(worst, math.abs(motor.Transform.Position.Y - from))
		task.wait()
	end
	return worst
end

local function runC60(): { [string]: any }
	local out: { [string]: any } = {
		new = c60Path(false),
		old = c60Path(true),
		moveTolerance = C60_POSITION_TOLERANCE,
		leanTolerance = C60_LEAN_TOLERANCE_DEG,
		liveTolerance = C60_LIVE_TOLERANCE,
	}
	local character = player.Character
	local motor = character and character:FindFirstChild("RootJoint", true)
	if character and motor and motor:IsA("Motor6D") then
		holdCrouch(character, true)
		task.wait(SETTLE_SECONDS)
		out.live = c60LiveSwing(motor)
		task.wait(SETTLE_SECONDS)
		AnimationPlayer.DebugOldCompose(true)
		task.wait(SETTLE_SECONDS)
		out.liveOld = c60LiveSwing(motor)
		AnimationPlayer.DebugOldCompose(false)
		holdCrouch(character, false)
	end
	return out
end

local C61_KEEPER = "Npc_Bram"
local C61_SECONDS = 24
local C61_FRAME = 1 / 30
local C61_STAND = 6
local C61_CAMERA_OFFSET = Vector3.new(1, 3, 8)
local C61_SPIKE_DEG = 30
local C61_SLOW_FRAMES = 1.5 -- a sample this many frames late is scaled back to one frame, and counted
local C61_CONTROL_CLIP = "Swing_3" -- turns 116 degrees in a frame, by the designer's numbers
local C61_CONTROL_PLAYS = 3
local C61_CONTROL_GAP = 0.5
local C61_ANSWER_SECONDS = 2
local C61_ANSWER_GAP = 0.25
local C61_ANSWER_SETTLE = 1.2 -- past the last answer's fade
local c61Result: { [string]: any }? = nil

local function c61Keeper(): Model?
	local folder = workspace:FindFirstChild(META.Hub.NpcFolderName)
	local keeper = folder and folder:FindFirstChild(C61_KEEPER)
	return if keeper and keeper:IsA("Model") then keeper else nil
end

-- The arm against the Torso, per 30 fps frame, for `seconds`, with what the rig was playing at each spike.
local function c61Sample(keeper: Model, seconds: number): { [string]: any }
	local arm = keeper:FindFirstChild("Right Arm")
	local torso = keeper:FindFirstChild("Torso")
	if not arm or not torso or not arm:IsA("BasePart") or not torso:IsA("BasePart") then
		return { noRig = true }
	end
	local last = torso.CFrame:ToObjectSpace(arm.CFrame)
	local lastAt = os.clock()
	local started = lastAt
	local peak, peakAt, samples, slow = 0, 0, 0, 0
	local peakBase, peakAction: string? = nil, nil
	local spikes: { string } = {}
	while os.clock() - started < seconds do
		RunService.Heartbeat:Wait()
		local now = os.clock()
		if now - lastAt >= C61_FRAME then
			local pose = torso.CFrame:ToObjectSpace(arm.CFrame)
			local elapsed = now - lastAt
			if elapsed > C61_FRAME * C61_SLOW_FRAMES then
				slow += 1
			end
			local turned = angleBetween(last, pose) * math.min(1, C61_FRAME / elapsed)
			samples += 1
			if turned >= C61_SPIKE_DEG then
				local row = AnimationPlayer.DebugState().rigs[keeper.Name]
				local action = if row then row.action else nil
				table.insert(
					spikes,
					string.format("%.2f:%.1f:%s", now - started, turned, tostring(action))
				)
				if turned > peak then
					peakBase, peakAction = if row then row.base else nil, action
				end
			end
			if turned > peak then
				peak, peakAt = turned, now - started
			end
			last, lastAt = pose, now
		end
	end
	return {
		seconds = seconds,
		samples = samples,
		slow = slow,
		peak = peak,
		peakAt = peakAt,
		peakBase = peakBase,
		peakAction = peakAction,
		spikes = spikes,
	}
end

local function runC61Start(): { [string]: any }
	local keeper = c61Keeper()
	local _, root = localRig()
	local keeperRoot = keeper and keeper:FindFirstChild("HumanoidRootPart")
	if not keeper or not root or not keeperRoot or not keeperRoot:IsA("BasePart") then
		return { noKeeper = true }
	end
	local at = keeperRoot.Position + keeperRoot.CFrame.LookVector * C61_STAND
	local standing =
		CFrame.lookAt(at, Vector3.new(keeperRoot.Position.X, at.Y, keeperRoot.Position.Z))
	local view =
		CFrame.lookAt((standing * CFrame.new(C61_CAMERA_OFFSET)).Position, keeperRoot.Position)
	-- A rig off the screen gets no update, so he has to be in view, from behind the player as a player sees him.
	-- And before the player arrives: a rig's first update jumps from rest to its clip, which is not what this measures.
	local camera = workspace.CurrentCamera
	local wasType = camera.CameraType
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = view
	waitUntil(function()
		local row = AnimationPlayer.DebugState().rigs[keeper.Name]
		return row ~= nil and row.base ~= nil
	end)
	task.wait(SETTLE_SECONDS)
	camera.CameraType = wasType
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = standing
	camera.CFrame = view
	AnimationPlayer.DebugLog(true)
	c61Result = nil
	local since = os.clock()
	task.spawn(function()
		local sampled = c61Sample(keeper, C61_SECONDS)
		sampled.started = clipsSince(since, keeper.Name, function(_clip: string): boolean
			return true
		end)
		c61Result = sampled
	end)
	return { started = true, seconds = C61_SECONDS }
end

local function runC61Control(): { [string]: any }
	local keeper = c61Keeper()
	if not keeper then
		return { noKeeper = true }
	end
	local result: { [string]: any }? = nil
	task.spawn(function()
		result = c61Sample(keeper, C61_CONTROL_PLAYS * C61_CONTROL_GAP)
	end)
	for _ = 1, C61_CONTROL_PLAYS do
		AnimationPlayer.Play(keeper, C61_CONTROL_CLIP)
		task.wait(C61_CONTROL_GAP)
	end
	waitUntil(function()
		return result ~= nil
	end)
	local done = result or {}
	return { clip = C61_CONTROL_CLIP, peak = done.peak, samples = done.samples }
end

-- A keeper's answers one after the other, through the real KeeperAnswer, with his own clip held still so only they
-- move him. The old compose pops the arm here, because a Nod has nothing to say about an arm.
local function runC61Answer(): { [string]: any }
	local keeper = c61Keeper()
	if not keeper then
		return { noKeeper = true }
	end
	AnimationPlayer.DebugHold(keeper, "Base", true)
	local function answers(old: boolean): number
		AnimationPlayer.DebugOldCompose(old)
		task.wait(C61_ANSWER_SETTLE)
		local sampled: { [string]: any }? = nil
		task.spawn(function()
			sampled = c61Sample(keeper, C61_ANSWER_SECONDS)
		end)
		AnimationPlayer.KeeperAnswer(keeper, true)
		task.wait(C61_ANSWER_GAP)
		AnimationPlayer.KeeperAnswer(keeper, false)
		task.wait(C61_ANSWER_GAP)
		AnimationPlayer.KeeperAnswer(keeper, true)
		waitUntil(function()
			return sampled ~= nil
		end, C61_ANSWER_SECONDS * 2)
		local done = sampled or {}
		return done.peak or -1
	end
	local new = answers(false)
	local old = answers(true)
	AnimationPlayer.DebugOldCompose(false)
	AnimationPlayer.DebugHold(keeper, "Base", false)
	return { new = new, old = old }
end

-- Clicks at the fastest a restart can come: how far the arm turns in a frame through them, for the report.
local function runSwingSpam(): { [string]: any }
	local character = player.Character
	local arm = character and character:FindFirstChild("Right Arm")
	local torso = character and character:FindFirstChild("Torso")
	if not arm or not torso or not arm:IsA("BasePart") or not torso:IsA("BasePart") then
		return { noRig = true }
	end
	local swinging = true
	task.spawn(function()
		while swinging do
			Interact._TestAction("Swing")
			task.wait((Config.Anim.Voxel :: any).SwingMinPlaySeconds)
		end
	end)
	local last = torso.CFrame:ToObjectSpace(arm.CFrame)
	local lastAt = os.clock()
	local started = lastAt
	local peak, samples = 0, 0
	while os.clock() - started < C61_ANSWER_SECONDS do
		RunService.Heartbeat:Wait()
		local now = os.clock()
		if now - lastAt >= C61_FRAME then
			local pose = torso.CFrame:ToObjectSpace(arm.CFrame)
			peak =
				math.max(peak, angleBetween(last, pose) * math.min(1, C61_FRAME / (now - lastAt)))
			samples += 1
			last, lastAt = pose, now
		end
	end
	swinging = false
	return { peak = peak, samples = samples }
end

local C62_ITEM_WAIT = 2
local C62_CUTSCENE_SECONDS = 0.6

-- What the engine does to the character in first person, read rather than assumed.
local function bodyHidden(): { [string]: any }
	local character = player.Character
	local total, hidden = 0, 0
	local shown: { string } = {}
	for _, inst in if character then character:GetDescendants() else {} do
		if inst:IsA("BasePart") or inst:IsA("Decal") then
			total += 1
			if inst.LocalTransparencyModifier >= 0.99 or inst.Transparency >= 0.99 then
				hidden += 1
			elseif inst:IsA("BasePart") then
				table.insert(shown, inst.Name)
			end
		end
	end
	local held = character and character:FindFirstChild("HeldItem")
	return {
		total = total,
		hidden = hidden,
		shown = shown,
		heldHidden = held ~= nil and held:IsA("BasePart") and held.LocalTransparencyModifier,
	}
end

local function setFirstPerson(on: boolean)
	player.CameraMode = if on then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic
	if not on then
		-- Classic keeps the old zoom until the limit moves.
		local low = player.CameraMinZoomDistance
		player.CameraMinZoomDistance = C61_STAND * 2
		task.wait()
		task.wait()
		player.CameraMinZoomDistance = low
	end
end

local function viewReady(want: boolean): boolean
	return waitUntil(function()
		return ViewModel.Debug().shown == want
	end)
end

local function runC62(): { [string]: any }
	local out: { [string]: any } = {}
	-- Off first: nothing up in third person. A match forces first person now, so this check lets it go for a moment.
	setFirstPerson(false)
	viewReady(false)
	out.thirdPerson = ViewModel.Debug()
	setFirstPerson(true)
	out.shown = viewReady(true)
	task.wait(SETTLE_SECONDS)
	local first = ViewModel.Debug()
	out.first = first
	out.body = bodyHidden()
	out.selected = Hotbar.GetSelected()
	-- It follows the hotbar.
	local state, selected = Hotbar.GetState()
	local other: number? = nil
	for slot, row in state do
		if slot ~= selected and row.Id ~= out.selected then
			other = slot
		end
	end
	if other then
		Hotbar.Select(other)
		out.otherId = state[other].Id
		out.followed = waitUntil(function()
			return ViewModel.Debug().item == state[other :: number].Id
		end, C62_ITEM_WAIT)
		out.equipMotion = ViewModel.Debug().motion
		Hotbar.Select(selected)
		task.wait(SETTLE_SECONDS)
	end
	-- Motions fire from the local actions.
	Interact._TestAction("Swing")
	task.wait(SETTLE_SECONDS / 4)
	out.swingMotion = ViewModel.Debug().motion
	task.wait(SETTLE_SECONDS)
	-- Leaving first person.
	setFirstPerson(false)
	out.leftGone = viewReady(false)
	out.afterLeave = ViewModel.Debug()
	-- It goes back to first person for the death half.
	setFirstPerson(true)
	out.backUp = viewReady(true)
	return out
end

-- The chest cutscene, zoomed in and crouching, in the hub: a match has no cutscene.
local function runC62Cutscene(tools: Deps): { [string]: any }
	local api = tools.Rewards._TestApi()
	local character = player.Character
	if not character then
		return { noCharacter = true }
	end
	local out: { [string]: any } = {}
	setFirstPerson(true)
	viewReady(true)
	holdCrouch(character, true)
	out.crouchedFirst = Stance.Current()
	api.SetProbe(true, nil)
	api.Preview(PROBE_CRATE, PROBE_RARITY, false)
	ChestCutscene._Seek(MID_SECONDS)
	out.tookOver = tookOver()
	task.wait(C62_CUTSCENE_SECONDS)
	out.inCutscene = ViewModel.Debug()
	out.stanceInCutscene = Stance.Current()
	out.attributeInCutscene = character:GetAttribute(Config.Stance.Attribute)
	api.Close()
	api.SetProbe(false, nil)
	out.afterCutscene = viewReady(true)
	setFirstPerson(false)
	out.afterAll = viewReady(false)
	return out
end

-- After the harness has killed him, still in first person.
local function runC62Death(): { [string]: any }
	local _, _, humanoid = localRig()
	waitUntil(function()
		return not humanoid or humanoid.Health <= 0
	end)
	RunService.RenderStepped:Wait()
	RunService.RenderStepped:Wait()
	local out: { [string]: any } = { whileDead = ViewModel.Debug() }
	setFirstPerson(false)
	out.classic = viewReady(false)
	out.afterAll = ViewModel.Debug()
	return out
end

local ORBIT_RELEASE_SECONDS = 0.4
local orbit: RBXScriptConnection? = nil

local function setOrbit(yaw: number?, distance: number?, height: number?)
	if orbit then
		orbit:Disconnect()
		orbit = nil
	end
	local camera = workspace.CurrentCamera
	if not yaw then
		camera.CameraType = Enum.CameraType.Custom
		-- An MCP chunk puts back the camera type it found when it ends, so this has to land after that.
		task.delay(ORBIT_RELEASE_SECONDS, function()
			if not orbit then
				camera.CameraType = Enum.CameraType.Custom
			end
		end)
		return
	end
	orbit = RunService.RenderStepped:Connect(function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local focus = root.Position + Vector3.yAxis * (height or 1.5)
			local from = (root.CFrame * CFrame.Angles(0, math.rad(yaw), 0)).LookVector
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = CFrame.lookAt(focus + from * (distance or 7), focus)
		end
	end)
end

-- ─── C125: class gear ──────────────────────────────────────────────────────

local GEAR = META.ClassGear -- nil with Theme.Polish off
local GEAR_MOUNT_SECONDS = 4
local GEAR_VIEW_SECONDS = 2
local GEAR_SETTLE_SECONDS = 0.3
local GEAR_PREFIX = "ClassGear_" -- Meta.ClassGear.Prefix, for the switch-off reading
local GEAR_ASSETS = "Gear" -- Meta.ClassGear.AssetsFolder
local CARD_CLASS = "Knight" -- the class with a card pose clip (REVISION 2): the clip control and C114Gear

local function isGearName(name: string): boolean
	return string.sub(name, 1, #GEAR_PREFIX) == GEAR_PREFIX
end

-- What a rig wears: slot -> key, the piece count, and the Dress report RigPreview stamped on it.
local function gearReading(rig: Instance?): { [string]: any }
	local reading: { [string]: any } = { mounted = false, worn = {}, count = 0 }
	if GEAR and rig and rig:IsA("Model") then
		reading.mounted = true
		for _, child in rig:GetChildren() do
			if isGearName(child.Name) then
				reading.count += 1
				reading.worn[string.sub(child.Name, #GEAR_PREFIX + 1)] =
					child:GetAttribute(GEAR.PieceAttribute)
			end
		end
		reading.added = rig:GetAttribute(GEAR.AddedAttribute)
		reading.ms = rig:GetAttribute(GEAR.MsAttribute)
	end
	return reading
end

local function hubPanel(name: string): Instance?
	local playerGui = player:FindFirstChild("PlayerGui")
	local panels = playerGui and playerGui:FindFirstChild("HubPanels")
	return panels and panels:FindFirstChild(name)
end

local function classPortrait(classId: string): ImageLabel?
	local panel = hubPanel("ClassesPanel")
	local card = panel and panel:FindFirstChild("ClassCard_" .. classId, true)
	local icon = card and card:FindFirstChild("Icon")
	return if icon and icon:IsA("ImageLabel") then icon else nil
end

-- The rig a portrait host shows: Icon3D.MountRig names it by its key, Class_<Id>.
local function rigIn(icon: ImageLabel?, classId: string): Model?
	local viewport = icon and icon:FindFirstChildOfClass("ViewportFrame")
	local world = viewport and viewport:FindFirstChildOfClass("WorldModel")
	local rig = world and world:FindFirstChild("Class_" .. classId)
	return if rig and rig:IsA("Model") then rig else nil
end

local function portraitRig(classId: string): Model?
	return rigIn(classPortrait(classId), classId)
end

-- The clip a card rig plays, and its Base layer. Icon3D.MountRig names no layer, so the clip's row puts it on
-- Action over every joint (AnimationPlayer's publicRow) while Base holds the preview's Idle: BaseClip reads
-- Base, so the card clip is read from DebugState's action, as C56 reads the pack clips.
local function cardClip(rig: Model?): (string?, string?)
	local state = if rig then AnimationPlayer.DebugState().rigs["Preview_" .. rig.Name] else nil
	return if state then state.action else nil, if state then state.base else nil
end

-- Class portrait rigs anywhere in the player's UI.
local function classRigCount(): number
	local n = 0
	local playerGui = player:FindFirstChild("PlayerGui")
	for _, inst in if playerGui then playerGui:GetDescendants() else {} do
		if inst:IsA("Model") and string.sub(inst.Name, 1, 6) == "Class_" then
			n += 1
		end
	end
	return n
end

local function lockerRig(): Model?
	local panel = hubPanel("LockerPanel")
	for _, inst in if panel then panel:GetDescendants() else {} do
		if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then
			return inst
		end
	end
	return nil
end

local function runC125Cards(tools: Deps): { [string]: any }
	if not GEAR then
		return { error = "polish off" }
	end
	tools.Open("ClassesPanel")
	waitUntil(function()
		for _, classId in META.Classes.Order do
			if not portraitRig(classId) then
				return false
			end
		end
		return true
	end, GEAR_MOUNT_SECONDS)
	local cards: { [string]: any } = {}
	for _, classId in META.Classes.Order do
		local rig = portraitRig(classId)
		local reading = gearReading(rig)
		reading.clip, reading.baseLayer = cardClip(rig)
		cards[classId] = reading
	end
	-- The control: the same class Look with no gear class.
	local first = META.Classes.Rows[META.Classes.Order[1]]
	local bare = RigPreview.Clone(first.Look)
	local control = gearReading(bare)
	control.classId = first.Id
	if bare then
		bare:Destroy()
	end
	tools.Close()
	task.wait(GEAR_SETTLE_SECONDS)
	local closed = { rigs = classRigCount(), live = Icon3D.Debug().live }
	-- The clip control: the Knight card mounted as before REVISION 2, with no card clip, on a host of its own.
	local controlRow = META.Classes.Rows[CARD_CLASS]
	local controlHost = Instance.new("ImageLabel")
	controlHost.Name = "C125ClipControl"
	local controlMounted = controlRow ~= nil
		and Icon3D.MountRig(
			controlHost,
			"Class_" .. controlRow.Id,
			controlRow.Look,
			nil,
			nil,
			controlRow.Id
		)
	local controlClip = if controlMounted then cardClip(rigIn(controlHost, CARD_CLASS)) else nil
	Icon3D.Release(controlHost)
	controlHost:Destroy()
	local clipControl = { classId = CARD_CLASS, mounted = controlMounted, clip = controlClip }
	tools.Open("LockerPanel")
	waitUntil(function()
		return lockerRig() ~= nil
	end, GEAR_MOUNT_SECONDS)
	local seen = lockerRig()
	local locker = { found = seen ~= nil, gear = if seen then gearReading(seen).count else nil }
	tools.Close()
	-- The low-end path: no viewport, and each portrait on the atlas at its Class_ cell.
	Icon3D._ForceLowEnd(true)
	tools.Open("ClassesPanel")
	task.wait(GEAR_SETTLE_SECONDS)
	local lowEnd: { [string]: any } = {}
	for _, classId in META.Classes.Order do
		local icon = classPortrait(classId)
		local viewport = icon and icon:FindFirstChildOfClass("ViewportFrame")
		lowEnd[classId] = {
			viewport = viewport ~= nil and viewport.Visible,
			image = if icon then icon.Image else nil,
			x = if icon then icon.ImageRectOffset.X else nil,
			y = if icon then icon.ImageRectOffset.Y else nil,
		}
	end
	tools.Close()
	Icon3D._ForceLowEnd(false)
	return {
		cards = cards,
		control = control,
		clipControl = clipControl,
		closed = closed,
		locker = locker,
		lowEnd = lowEnd,
		atlas = {
			atlas = IconRects.Atlas,
			v4 = IconRects.AtlasV4,
			v5 = IconRects.AtlasV5,
			v6 = IconRects.AtlasV6,
		},
		names = GEAR.Prefix == GEAR_PREFIX and GEAR.AssetsFolder == GEAR_ASSETS,
	}
end

local function gearView(): { [string]: any }
	local character = player.Character
	local n, low, high = 0, math.huge, -math.huge
	local keys: { string } = {}
	for _, child in if character then character:GetChildren() else {} do
		if isGearName(child.Name) and child:IsA("BasePart") then
			n += 1
			low = math.min(low, child.LocalTransparencyModifier)
			high = math.max(high, child.LocalTransparencyModifier)
			table.insert(
				keys,
				tostring(child:GetAttribute(if GEAR then GEAR.PieceAttribute else ""))
			)
		end
	end
	return {
		count = n,
		minLtm = if n > 0 then low else nil,
		maxLtm = if n > 0 then high else nil,
		keys = keys,
	}
end

local function runC125FirstPerson(): { [string]: any }
	if not GEAR or not ViewModel then
		return { error = "polish off" }
	end
	setFirstPerson(true)
	waitUntil(function()
		local view = gearView()
		return view.count > 0 and view.minLtm >= 0.99
	end, GEAR_VIEW_SECONDS)
	local first = gearView()
	local vm = ViewModel.Debug()
	local vmGear = 0
	for name in vm.parts or {} do
		if isGearName(name) then
			vmGear += 1
		end
	end
	setFirstPerson(false)
	waitUntil(function()
		local view = gearView()
		return view.count > 0 and view.maxLtm <= 0.01
	end, GEAR_VIEW_SECONDS)
	return {
		first = first,
		third = gearView(),
		viewModelGear = vmGear,
		viewModelShown = vm.shown,
		trainingClass = player:GetAttribute(Config.Training.ClassAttribute),
		mode = player:GetAttribute("Mode"),
	}
end

local function runC114Gear(tools: Deps): { [string]: any }
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local character = player.Character
	local worn = 0
	for _, child in if character then character:GetChildren() else {} do
		if isGearName(child.Name) then
			worn += 1
		end
	end
	-- REVISION 2: the clip the Knight card plays; with the switch off it is Class_Knight, as before.
	tools.Open("ClassesPanel")
	waitUntil(function()
		return portraitRig(CARD_CLASS) ~= nil
	end, GEAR_MOUNT_SECONDS)
	local knight = portraitRig(CARD_CLASS)
	local knightCard = if knight then cardClip(knight) else nil
	tools.Close()
	return {
		polish = Theme.Polish.Enabled,
		rows = META.ClassGear ~= nil,
		assetsGear = assets ~= nil and assets:FindFirstChild(GEAR_ASSETS) ~= nil,
		atlas = IconRects.Atlas,
		atlasV5 = IconRects.AtlasV5,
		worn = worn,
		knightMounted = knight ~= nil,
		knightCard = knightCard,
	}
end

-- ─── C130: kit art (Slice 8a) ──────────────────────────────────────────────

local KIT = Theme.KitArt
local KIT_ATTR = KIT.Attributes
local KIT_BOW = Config.Combat.Bow
local KIT_PROBE = "KitProbe"
local KIT_WEARABLES = "Wearables"
local KIT_ITEMS = "Items"
local KIT_CHESTS = "Chests"
local KIT_ITEM = "Item_WoodSword"
local KIT_HAT = "Head_Beanie"
local KIT_CAPE = "Cape_Red"
local KIT_COS_PREFIX = "Cos_"
local KIT_CHEST_PREFIX = "Chest_"
local KIT_ITEM_PREFIX = "Item_"
local KIT_HIDDEN_SUFFIX = "_Hidden"
local KIT_STAVE_SCALE = 2 -- the Bow_Stave probe is twice the voxel's size, so BowRig.Build reads Scale 0.5
local KIT_LAND_SLACK = 0.1 -- seconds past Times.ItemLand: the item has risen and landed
local KIT_LOCKER_PREFIX = "ItemCard_Cape_"
local KIT_VIEWPORT = "Icon3D" -- Icon3D's pooled ViewportFrame
local KIT_ARROW_FOLDER = "ArrowFlights" -- ArrowFlight's folder in Workspace
local KIT_ARROW_NAME = "FlyingArrow"
local KIT_WARM = "CutsceneWarm"
local KIT_STAGE_ITEM = "CutsceneItem"
local KIT_PROP = "ClassProp"
local KIT_CAPE_NAME = "Cosmetic_Cape"
local KIT_BOTS = "VoxelBots"
local KIT_HEAD_CAPE: { [string]: boolean } = { Head = true, Cape = true }

local kitPlanted: { Instance } = {}
local arrowWatch: { seen: boolean, probe: boolean, connection: RBXScriptConnection? } =
	{ seen = false, probe = false, connection = nil }

local function kitAssets(): Instance?
	return ReplicatedStorage:FindFirstChild(KIT.AssetsFolder)
end

local function kitModels(): Instance?
	local assets = kitAssets()
	return if assets then assets:FindFirstChild(KIT.FallbackFolder) else nil
end

local function kitFamily(name: string): any
	for _, family in KIT.Families do
		if family.Name == name then
			return family
		end
	end
	return nil
end

local function kitTarget(name: string): Instance?
	local family = kitFamily(name)
	local node: Instance? = kitAssets()
	for _, child in if family then family.Target else {} do
		node = if node then node:FindFirstChild(child) else nil
	end
	return node
end

-- A client-local probe: a clone of the voxel template with KitProbe, in its family's folder (made here if missing).
local function plantKitProbe(familyName: string, key: string, scale: number?): Instance?
	local family = kitFamily(familyName)
	local models = kitModels()
	local template = if models then models:FindFirstChild(key) else nil
	local parent: Instance? = kitAssets()
	if not family or not template or not parent then
		return nil
	end
	for _, name in family.Target do
		local node = parent :: Instance
		local child = node:FindFirstChild(name)
		if not child then
			local folder = Instance.new("Folder")
			folder.Name = name
			folder.Parent = node
			table.insert(kitPlanted, folder)
			child = folder
		end
		parent = child
	end
	local probe = template:Clone()
	probe:SetAttribute(KIT_PROBE, true)
	if scale and probe:IsA("BasePart") then
		probe.Size *= scale
	end
	probe.Parent = parent
	table.insert(kitPlanted, probe)
	return probe
end

local function clearKitProbes()
	for index = #kitPlanted, 1, -1 do
		kitPlanted[index]:Destroy()
	end
	table.clear(kitPlanted)
end

-- What Icon3D.Mount shows for `key` on a scratch host, released before returning.
local function kitMount(key: string): { [string]: any }
	local host = Instance.new("ImageLabel")
	host.Name = "C130Host"
	local mounted = Icon3D.Mount(host, key, { Static = true, NoHover = true })
	local viewport = host:FindFirstChildOfClass("ViewportFrame")
	local world = if viewport then viewport:FindFirstChildOfClass("WorldModel") else nil
	local model = if world then world:GetChildren()[1] else nil
	local out = {
		mounted = mounted,
		probe = model ~= nil and model:GetAttribute(KIT_PROBE) == true,
		kitKey = if model then model:GetAttribute(KIT_ATTR.Key) else nil,
	}
	Icon3D.Release(host)
	host:Destroy()
	return out
end

local function kitCensusKeys(): { string }
	local seen: { [string]: boolean } = {}
	local keys: { string } = {}
	local function add(key: string)
		if not seen[key] then
			seen[key] = true
			table.insert(keys, key)
		end
	end
	local models = kitModels()
	for _, child in if models then models:GetChildren() else {} do
		add(child.Name)
	end
	for _, row in META.Cosmetics.List do
		add(row.Id)
		add(KIT_COS_PREFIX .. row.Id)
	end
	for id, def in Items :: any do
		if type(def) == "table" and def.Kind ~= nil then
			add(KIT_ITEM_PREFIX .. id)
		end
	end
	for _, crateId in META.Crates.Order do
		add(KIT_CHEST_PREFIX .. crateId)
	end
	add(KIT_BOW.StaveModel)
	add(KIT_BOW.ArrowModel)
	for _, rows in META.Hub.KeeperProps :: any do
		for _, row in rows do
			add(row.Prop)
		end
	end
	return keys
end

-- WearOnly, read first while the Locker is open on its Cape tab.
local function c130Wear(): { [string]: any }
	local wear: { [string]: any } = { cards = 0, mounted = 0, kitKeyed = 0 }
	local panel = hubPanel("LockerPanel")
	wear.lockerOpen = panel ~= nil and panel:IsA("GuiObject") and panel.Visible
	for _, inst in if panel then panel:GetDescendants() else {} do
		if
			inst:IsA("GuiObject")
			and string.sub(inst.Name, 1, #KIT_LOCKER_PREFIX) == KIT_LOCKER_PREFIX
		then
			wear.cards += 1
			local viewport = inst:FindFirstChild(KIT_VIEWPORT, true)
			local world = if viewport then viewport:FindFirstChildOfClass("WorldModel") else nil
			local model = if world then world:GetChildren()[1] else nil
			if model then
				wear.mounted += 1
				if type(model:GetAttribute(KIT_ATTR.Key)) == "string" then
					wear.kitKeyed += 1
				end
			end
		end
	end
	-- The client renames its replicated template locally: the mount must show nothing, never a voxel.
	local wearables = kitTarget(KIT_WEARABLES)
	local beanie = if wearables then wearables:FindFirstChild(KIT_HAT) else nil
	wear.hiddenFound = beanie ~= nil
	if beanie then
		beanie.Name = KIT_HAT .. KIT_HIDDEN_SUFFIX
		local ok, hidden = pcall(kitMount, KIT_COS_PREFIX .. KIT_HAT)
		beanie.Name = KIT_HAT
		KitAssets._ClearWarned()
		wear.hiddenMount = if ok then hidden.mounted else nil
	end
	return wear
end

local function c130Rollback(): { [string]: any }
	local keys = kitCensusKeys()
	local models = kitModels()
	local offDiff: { string } = {}
	KitAssets._SetEnabled(false)
	local ok, err = pcall(function()
		for _, key in keys do
			if
				not rawequal(
					KitAssets.Model(key),
					if models then models:FindFirstChild(key) else nil
				)
			then
				table.insert(offDiff, key)
			end
		end
	end)
	KitAssets._SetEnabled(nil)
	local assets = kitAssets()
	local headCape, differ = 0, 0
	for _, row in META.Cosmetics.List do
		if KIT_HEAD_CAPE[row.Slot] then
			for _, key in { row.Id, KIT_COS_PREFIX .. row.Id } do
				headCape += 1
				local on = KitAssets._Resolve(key, { enabled = true, assets = assets })
				if not rawequal(on, if models then models:FindFirstChild(key) else nil) then
					differ += 1
				end
			end
		end
	end
	return {
		keys = #keys,
		offDiff = #offDiff,
		offFirst = offDiff[1],
		error = if ok then nil else tostring(err),
		themeOk = KIT.Enabled
			== (RunService:IsStudio() and Theme.Polish.Enabled and Theme.Voxel3D.Enabled),
		headCape = headCape,
		differ = differ,
	}
end

local function kitArmorCount(root: Instance): number
	local n = 0
	for _, inst in root:GetDescendants() do
		if inst:GetAttribute(KIT_ATTR.Family) == KIT.ArmorSource then
			n += 1
		end
	end
	return n
end

local function c130ServerOnly(): { [string]: any }
	local fixture = Instance.new("Folder")
	fixture.Name = "C130ArmorFixture"
	local part = Instance.new("Part")
	part.Name = "C130ArmorPart"
	part:SetAttribute(KIT_ATTR.Family, KIT.ArmorSource)
	part.Parent = fixture
	local control = kitArmorCount(fixture)
	fixture:Destroy()
	local assets = kitAssets()
	return {
		serverStorage = #game:GetService("ServerStorage"):GetChildren(),
		armor = kitArmorCount(ReplicatedStorage),
		assetsArmor = assets ~= nil and assets:FindFirstChild(KIT.ArmorSource) ~= nil,
		control = control,
	}
end

-- The stage chest's probe and the risen item's KitKey, outside the warm copies.
local function c130Stage(): (boolean, any)
	local camera = workspace.CurrentCamera
	local chestProbe, itemKey = false, nil
	for _, inst in if camera then camera:GetDescendants() else {} do
		if inst:IsA("Model") and inst.Name ~= KIT_WARM and not inst:FindFirstAncestor(KIT_WARM) then
			if
				inst:GetAttribute(KIT_PROBE) == true
				and string.sub(inst.Name, 1, #KIT_CHEST_PREFIX) == KIT_CHEST_PREFIX
			then
				chestProbe = true
			end
			if inst.Name == KIT_STAGE_ITEM then
				itemKey = inst:GetAttribute(KIT_ATTR.Key)
			end
		end
	end
	return chestProbe, itemKey
end

-- Preload's warm chest after CutsceneWarm is rebuilt: true with the probe, false without, nil when none.
local function c130Warm(): boolean?
	local camera = workspace.CurrentCamera
	local warm = if camera then camera:FindFirstChild(KIT_WARM) else nil
	if warm then
		warm:Destroy()
	end
	ChestCutscene.Preload()
	local rebuilt = if camera then camera:FindFirstChild(KIT_WARM) else nil
	local chest = if rebuilt then rebuilt:FindFirstChild(KIT_CHEST_PREFIX .. PROBE_CRATE) else nil
	return if chest then chest:GetAttribute(KIT_PROBE) == true else nil
end

local function c130Sites(tools: Deps): { [string]: any }
	local sites: { [string]: any } = {}
	plantKitProbe(KIT_ITEMS, KIT_ITEM)
	sites.itemProbe = kitMount(KIT_ITEM).probe
	sites.hatKitKey = kitMount(KIT_COS_PREFIX .. KIT_HAT).kitKey
	sites.capeKitKey = kitMount(KIT_COS_PREFIX .. KIT_CAPE).kitKey
	local rig = CharacterRig.Build()
	RigPreview.AddProp(rig, KIT_ITEM)
	local prop = rig:FindFirstChild(KIT_PROP)
	sites.propProbe = prop ~= nil and prop:GetAttribute(KIT_PROBE) == true
	rig:Destroy()
	if Theme.Polish.Enabled then
		local BowRig = require(script.Parent:WaitForChild("BowRig")) :: any
		local models = kitModels()
		local voxel = if models then models:FindFirstChild(KIT_BOW.StaveModel) else nil
		plantKitProbe(KIT_ITEMS, KIT_BOW.StaveModel, KIT_STAVE_SCALE)
		plantKitProbe(KIT_ITEMS, KIT_BOW.ArrowModel)
		local stave = if voxel and voxel:IsA("BasePart") then voxel:Clone() else nil
		local set = if stave then BowRig.Build(stave) else nil
		sites.bowProbe = set ~= nil and set.ArrowFile:GetAttribute(KIT_PROBE) == true
		sites.bowScale = if set then set.Scale else nil
		if stave then
			stave:Destroy()
		end
	end
	plantKitProbe(KIT_CHESTS, KIT_CHEST_PREFIX .. PROBE_CRATE)
	local api = tools.Rewards._TestApi()
	sites.cutscene = {}
	for _, itemId in { KIT_HAT, KIT_CAPE } do
		api.Close()
		api.SetProbe(true, nil)
		local started = api.Preview(PROBE_CRATE, PROBE_RARITY, false, itemId)
		ChestCutscene._Seek(Theme.Cutscene.Times.ItemLand + KIT_LAND_SLACK)
		local chestProbe, itemKey = c130Stage()
		sites.cutscene[itemId] =
			{ started = started, chestProbe = chestProbe, itemKitKey = itemKey }
		api.Close()
	end
	api.SetProbe(false, nil)
	sites.preloadProbe = c130Warm()
	-- Control: with the switch off the Icon3D item is the voxel template again, with no probe.
	KitAssets._SetEnabled(false)
	local ok, off = pcall(kitMount, KIT_ITEM)
	KitAssets._SetEnabled(nil)
	sites.control = if ok
		then { mounted = off.mounted, probe = off.probe }
		else { error = tostring(off) }
	clearKitProbes()
	sites.preloadClean = c130Warm() == false
	return sites
end

local function runC130Client(tools: Deps): { [string]: any }
	local out: { [string]: any } = { enabled = KitAssets.Enabled(), polish = Theme.Polish.Enabled }
	out.wear = c130Wear()
	local names: { string } = {}
	local wearables = kitTarget(KIT_WEARABLES)
	for _, child in if wearables then wearables:GetChildren() else {} do
		table.insert(names, child.Name)
	end
	table.sort(names)
	out.boot = { names = names }
	out.rollback = c130Rollback()
	out.serverOnly = c130ServerOnly()
	local ok, sites = pcall(c130Sites, tools)
	clearKitProbes()
	KitAssets._SetEnabled(nil)
	out.sites = if ok then sites else { error = tostring(sites) }
	return out
end

local function runC130ArrowArm(): { [string]: any }
	if arrowWatch.connection then
		arrowWatch.connection:Disconnect()
	end
	arrowWatch = { seen = false, probe = false, connection = nil }
	local probe = plantKitProbe(KIT_ITEMS, KIT_BOW.ArrowModel)
	local folder = workspace:FindFirstChild(KIT_ARROW_FOLDER)
	if not probe or not folder then
		clearKitProbes()
		return { armed = false, probe = probe ~= nil, folder = folder ~= nil }
	end
	arrowWatch.connection = folder.ChildAdded:Connect(function(child: Instance)
		if not arrowWatch.seen and child.Name == KIT_ARROW_NAME then
			arrowWatch.seen = true
			arrowWatch.probe = child:GetAttribute(KIT_PROBE) == true
		end
	end)
	return { armed = true }
end

local function runC130ArrowRead(): { [string]: any }
	local out = { seen = arrowWatch.seen, probe = arrowWatch.probe }
	if arrowWatch.connection then
		arrowWatch.connection:Disconnect()
	end
	arrowWatch = { seen = false, probe = false, connection = nil }
	clearKitProbes()
	return out
end

local function kitPiece(character: Instance?, name: string): { [string]: any }
	local inst = if character then character:FindFirstChild(name) else nil
	return {
		worn = inst ~= nil,
		model = inst ~= nil and inst:IsA("Model"),
		kitKey = if inst then inst:GetAttribute(KIT_ATTR.Key) else nil,
	}
end

local function runC130Worn(): { [string]: any }
	local hatName = META.Character.HatName
	local bots = { rigs = 0, worn = 0, kit = 0 }
	local folder = workspace:FindFirstChild(KIT_BOTS)
	for _, rig in if folder then folder:GetChildren() else {} do
		bots.rigs += 1
		for _, name in { hatName, KIT_CAPE_NAME } do
			local inst = rig:FindFirstChild(name)
			if inst then
				bots.worn += 1
				if inst:IsA("Model") and type(inst:GetAttribute(KIT_ATTR.Key)) == "string" then
					bots.kit += 1
				end
			end
		end
	end
	return {
		enabled = KitAssets.Enabled(),
		head = kitPiece(player.Character, hatName),
		cape = kitPiece(player.Character, KIT_CAPE_NAME),
		bots = bots,
	}
end

-- ─── C153 Stands (R2-S10-FEEL) ─────────────────────────────────────────────

-- The reveal stands (roblox-architect-wardrobe-feel.md, Checks), judged by VoxelTest.FeelHarness. Test values only;
-- the game's rows are Theme.Cutscene.Effects.Stands and Times.
local C153_STANDS = {
	Crate = "Gem",
	Crown = "Head_Crown",
	Starfall = "Cape_Starfall",
	Gambeson = "Outfit_Knight_SquiresGambeson",
	Helm = "Head_KnightHelm", -- fix round 1: a kit hat with a front (the Crown is symmetric)
	Title = "Title_Rookie",
	BuiltAt = 3.0, -- after LidOpen, before RarityPop
	RiseAt = 3.81,
	RestAt = 4.3, -- Times.End
	HalfAt = 5.5, -- half the turn
	StillAt = { 7.2, 7.7 },
	MouthSlack = 0.05,
	AnchorSlack = 0.01,
	HalfYaw = 180,
	HalfSlack = 3,
	StillSlack = 1,
	EqualSlack = 0.001, -- degrees: two still frames read the same
	SwayMin = 1, -- degrees a swaying item turns between RestAt and HalfAt
	FrontMin = 0.5, -- fix round 1: the mannequin torso's or hat's front within 60 degrees of the way to Cam_End
}

local function angleOff(a: number, b: number): number
	return math.abs((a - b + 180) % 360 - 180)
end

local function c153Hold(api: any, id: string): boolean
	api.Close()
	api.SetProbe(true, nil)
	local row = META.Cosmetics.Rows[id]
	return row ~= nil and api.Preview(C153_STANDS.Crate, row.Rarity, false, id) == true
end

local function c153StandAt(seconds: number): any
	ChestCutscene._Seek(seconds)
	return ChestCutscene.Debug().Stand
end

-- The rising item's heading in degrees (no stand: its sway is read from this).
local function itemHeading(): number?
	for _, inst in workspace.CurrentCamera:GetDescendants() do
		if inst.Name == KIT_STAGE_ITEM and inst:IsA("Model") then
			local look = inst:GetPivot().LookVector
			return math.deg(math.atan2(-look.X, -look.Z))
		end
	end
	return nil
end

local function runC153Stands(api: any): { [string]: any }
	local stands = C153_STANDS
	local fails: { string } = {}
	local function fail(name: string)
		table.insert(fails, name)
	end
	-- The control: no stands.
	ChestCutscene._SetStands(false)
	local controlStarted = c153Hold(api, stands.Crown)
	local controlStand = c153StandAt(stands.RestAt)
	api.Close()
	ChestCutscene._SetStands(nil)
	local controlFailed = controlStarted and controlStand == nil
	-- Fix round 1 (F3 #4), the heading's control: kit pieces face their slot's row, as before, so the Knight's
	-- mannequin and the Knight Helm on its head form both show Cam_End their backs.
	ChestCutscene._SetBreak("KitFaceDefault", true)
	local headingStarted = c153Hold(api, stands.Gambeson)
	local headingStand = c153StandAt(stands.RestAt)
	api.Close()
	local helmControlStarted = c153Hold(api, stands.Helm)
	local helmControlStand = c153StandAt(stands.RestAt)
	api.Close()
	ChestCutscene._SetBreak("KitFaceDefault", false)
	local headingFront = if headingStand then headingStand.frontDot else nil
	local helmControlFront = if helmControlStand then helmControlStand.frontDot else nil
	local headingControlFailed = headingStarted
		and type(headingFront) == "number"
		and headingFront <= stands.FrontMin
		and helmControlStarted
		and type(helmControlFront) == "number"
		and helmControlFront <= stands.FrontMin
	-- Head_Crown on its head stand.
	local crown: { [string]: any } = { started = c153Hold(api, stands.Crown) }
	crown.built = c153StandAt(stands.BuiltAt)
	crown.rise = c153StandAt(stands.RiseAt)
	crown.rest = c153StandAt(stands.RestAt)
	crown.half = c153StandAt(stands.HalfAt)
	crown.still1 = c153StandAt(stands.StillAt[1])
	crown.still2 = c153StandAt(stands.StillAt[2])
	api.Close()
	local b, r, rest, half = crown.built, crown.rise, crown.rest, crown.half
	local s1, s2 = crown.still1, crown.still2
	if not (crown.started and b and b.kind == "Head" and not b.parented) then
		fail("crown built")
	end
	if not (r and r.parented and r.top <= r.mouth + stands.MouthSlack) then
		fail("crown rise")
	end
	if
		not (
			rest
			and rest.anchorError <= stands.AnchorSlack
			and angleOff(rest.yaw, 0) <= stands.StillSlack
			and rest.bottom < rest.mouth
		)
	then
		fail("crown rest")
	end
	if
		not (
			half
			and half.anchorError <= stands.AnchorSlack
			and angleOff(half.yaw, stands.HalfYaw) <= stands.HalfSlack
			and angleOff(half.itemYaw, stands.HalfYaw) <= stands.HalfSlack
		)
	then
		fail("crown half turn")
	end
	if
		not (
			s1
			and s2
			and angleOff(s1.yaw, 0) <= stands.StillSlack
			and angleOff(s1.yaw, s2.yaw) <= stands.EqualSlack
			and angleOff(s1.itemYaw, s2.itemYaw) <= stands.EqualSlack
		)
	then
		fail("crown still")
	end
	-- Cape_Starfall on its hanger, its outside toward Cam_End.
	local capeStarted = c153Hold(api, stands.Starfall)
	local cape = c153StandAt(stands.RestAt)
	api.Close()
	if
		not (
			capeStarted
			and cape
			and cape.kind == "Cape"
			and cape.anchorError <= stands.AnchorSlack
			and (cape.backDot or 0) > 0
		)
	then
		fail("cape hanger")
	end
	-- The Knight outfit on the Knight's mannequin, its gear on and its band, its front toward Cam_End at rest and
	-- after its turn (fix round 1, F3 #4).
	local outfitStarted = c153Hold(api, stands.Gambeson)
	local outfit = c153StandAt(stands.RestAt)
	local outfitStill = c153StandAt(stands.StillAt[1])
	api.Close()
	local knight = META.Classes.Rows[META.Cosmetics.Rows[stands.Gambeson].ClassId]
	local band = if knight then knight.Look.Torso:ToHex() else ""
	if
		not (
			outfitStarted
			and outfit
			and outfit.kind == "Outfit"
			and outfit.anchorError <= stands.AnchorSlack
			and type(outfit.gearAdded) == "number"
			and outfit.gearAdded > 0
			and string.upper(tostring(outfit.band)) == string.upper(band)
		)
	then
		fail("outfit mannequin")
	end
	local frontRest = if outfit then outfit.frontDot else nil
	local frontStill = if outfitStill then outfitStill.frontDot else nil
	if
		not (
			type(frontRest) == "number"
			and frontRest > stands.FrontMin
			and type(frontStill) == "number"
			and frontStill > stands.FrontMin
		)
	then
		fail("outfit heading")
	end
	-- Head_KnightHelm, a hat with a front, on its head form: its front toward Cam_End at rest and after its turn (fix
	-- round 1, KitHead).
	local helmStarted = c153Hold(api, stands.Helm)
	local helm = c153StandAt(stands.RestAt)
	local helmStill = c153StandAt(stands.StillAt[1])
	api.Close()
	local helmRest = if helm then helm.frontDot else nil
	local helmAfter = if helmStill then helmStill.frontDot else nil
	if
		not (
			helmStarted
			and helm
			and helm.kind == "Head"
			and helm.anchorError <= stands.AnchorSlack
			and type(helmRest) == "number"
			and helmRest > stands.FrontMin
			and type(helmAfter) == "number"
			and helmAfter > stands.FrontMin
		)
	then
		fail("helm heading")
	end
	-- Title_Rookie: no stand, and it sways as before.
	local titleStarted = c153Hold(api, stands.Title)
	local titleStand = c153StandAt(stands.RestAt)
	local swayA = itemHeading()
	c153StandAt(stands.HalfAt)
	local swayB = itemHeading()
	api.Close()
	local swayed = swayA ~= nil and swayB ~= nil and angleOff(swayA, swayB) >= stands.SwayMin
	if not (titleStarted and titleStand == nil and swayed) then
		fail("title")
	end
	-- KitAssets off: the Crown rises alone.
	KitAssets._SetEnabled(false)
	local offStarted = c153Hold(api, stands.Crown)
	local offStand = c153StandAt(stands.RestAt)
	api.Close()
	KitAssets._SetEnabled(nil)
	if not (offStarted and offStand == nil) then
		fail("kit art off")
	end
	-- Reduced motion: at rest from RarityPop, no turn.
	UIKit._SetReduced(true)
	local reducedStarted = c153Hold(api, stands.Crown)
	local reducedRise = c153StandAt(stands.RiseAt)
	local reducedHalf = c153StandAt(stands.HalfAt)
	api.Close()
	UIKit._SetReduced(false)
	if
		not (
			reducedStarted
			and reducedRise
			and reducedRise.parented
			and reducedRise.rise == 0
			and reducedRise.slide == 0
			and angleOff(reducedRise.yaw, 0) <= stands.StillSlack
			and reducedHalf
			and angleOff(reducedHalf.yaw, 0) <= stands.StillSlack
		)
	then
		fail("reduced")
	end
	api.SetProbe(false, nil)
	return {
		ok = #fails == 0,
		why = if #fails > 0 then table.concat(fails, ", ") else nil,
		control = {
			failed = controlFailed and headingControlFailed,
			started = controlStarted,
			stand = controlStand,
			heading = {
				failed = headingControlFailed,
				started = headingStarted,
				frontDot = headingFront,
				helmStarted = helmControlStarted,
				helmFrontDot = helmControlFront,
			},
		},
		real = {
			crown = crown,
			cape = cape,
			outfit = outfit,
			outfitHeading = { rest = frontRest, still = frontStill },
			helm = { rest = helm, heading = { rest = helmRest, still = helmAfter } },
			knightBand = band,
			title = { stand = titleStand, sway = { swayA, swayB } },
			kitOff = offStand,
			reduced = { rise = reducedRise, half = reducedHalf },
		},
	}
end

local function run(id: unknown, a: any?, b: any?, c: any?, d: any?): string
	local tools = deps
	if not tools then
		return HttpService:JSONEncode({ error = "probe has no deps" })
	end
	local api = tools.Rewards._TestApi()
	local out: { [string]: any }
	if id == "C50" then
		out = runC50(api)
	elseif id == "C51" then
		out = runC51(api, tools)
	elseif id == "C52" then
		out = runC52()
	elseif id == "C53" then
		out = runC53(tools)
	elseif id == "C53Hotbar" then
		out = runC53Hotbar()
	elseif id == "C53Shop" then
		out = runC53Shop()
	elseif id == "C55" then
		out = runC55()
	elseif id == "C56" then
		out = runC56()
	elseif id == "PlayLog" then
		out = { log = AnimationPlayer.DebugLog(a == true) }
	elseif id == "PoseClip" then
		-- The local rig, or rig `c`, held `b` seconds into clip `a`, for a look at one frame. No clip lets go.
		local character = c or player.Character
		if character then
			AnimationPlayer.DebugHold(character, "Base", false)
			AnimationPlayer.DebugHold(character, "Action", false)
			AnimationPlayer.DebugHold(character, "React", false)
			if a then
				AnimationPlayer.Play(character, a)
				local field = string.lower(Config.Anim.ClipRows[a].Layer) .. "Time"
				local deadline = os.clock() + b + POSE_WAIT_SECONDS
				while os.clock() < deadline do
					local state = AnimationPlayer.DebugState().rigs[character.Name]
					if state and state[field] >= b then
						break
					end
					task.wait()
				end
				AnimationPlayer.DebugHold(character, Config.Anim.ClipRows[a].Layer, true)
			end
		end
		out = {}
	elseif id == "C58" then
		out = runC58()
	elseif id == "C59" then
		out = runC59()
	elseif id == "C59Crouch" or id == "C59Sprint" then
		out = runC59Rig()
	elseif id == "C60" then
		out = runC60()
	elseif id == "C61Start" then
		out = runC61Start()
	elseif id == "C61" then
		out = c61Result or { pending = true }
	elseif id == "C61Control" then
		out = runC61Control()
	elseif id == "C61Answer" then
		out = runC61Answer()
	elseif id == "SwingSpam" then
		out = runSwingSpam()
	elseif id == "C62" then
		out = runC62()
	elseif id == "C62Cutscene" then
		out = runC62Cutscene(tools)
	elseif id == "C62Death" then
		out = runC62Death()
	elseif id == "C125Cards" then
		out = runC125Cards(tools)
	elseif id == "C125FirstPerson" then
		out = runC125FirstPerson()
	elseif id == "C114Gear" then
		out = runC114Gear(tools)
	elseif id == "C130Client" then
		out = runC130Client(tools)
	elseif id == "C130ArrowArm" then
		out = runC130ArrowArm()
	elseif id == "C130ArrowRead" then
		out = runC130ArrowRead()
	elseif id == "C130Worn" then
		out = runC130Worn()
	elseif id == "C153Stands" then
		local ran, result = pcall(runC153Stands, api)
		if not ran then
			-- A reading that stopped part way leaves none of its overrides behind.
			pcall(api.Close)
			ChestCutscene._SetStands(nil)
			ChestCutscene._SetBreak("KitFaceDefault", false)
			KitAssets._SetEnabled(nil)
			UIKit._SetReduced(false)
			api.SetProbe(false, nil)
			result = {
				ok = false,
				why = "C153Stands stopped: " .. tostring(result),
				control = { failed = false },
			}
		end
		out = result
	elseif id == "Stance" then
		local character = player.Character
		local rig = if character then AnimationPlayer.DebugState().rigs[character.Name] else nil
		local _, root = localRig()
		-- With the switch off there is no Stance, and this still reads the update's cost for the comparison.
		out = if Stance then Stance.Debug() else {}
		out.attribute = if character then character:GetAttribute(Config.Stance.Attribute) else nil
		out.base = if rig then rig.base else nil
		out.baseRate = if rig then rig.baseRate else nil
		out.action = if rig then rig.action else nil
		out.lean = if rig then { rig.leanPitch, rig.leanRoll } else nil
		if root then
			local v = root.AssemblyLinearVelocity
			out.velocity = Vector3.new(v.X, 0, v.Z).Magnitude
			out.position = { root.Position.X, root.Position.Y, root.Position.Z }
		end
		out.ms = AnimationPlayer.DebugState().ms
	elseif id == "ViewModel" then
		out = ViewModel.Debug()
		out.body = bodyHidden()
	elseif id == "FirstPerson" then
		setFirstPerson(a == true)
		out = {}
	elseif id == "ViewTune" then
		-- A look at a hand pose without a restart: kind, offset, tip, facing. It lands on the next change of item.
		local rows = Config.Anim.Polish.ViewModel
		rows.ItemOffset[a] = b
		if c then
			rows.KindRest[a] = { Tip = c, Facing = d }
		end
		out = {}
	elseif id == "C57" then
		out = runC57()
	elseif id == "C57Cards" then
		out = runC57Cards(tools)
	elseif id == "LowEnd" then
		Icon3D._ForceLowEnd(a == true)
		out = {}
	elseif id == "Hold" then
		api.Close()
		api.SetProbe(true, nil)
		out = { started = api.Preview(a, b, c == true, d) }
	elseif id == "Seek" then
		ChestCutscene._Seek(a)
		out = { clock = ChestCutscene.Debug().Clock }
	elseif id == "Orbit" then
		setOrbit(a, b, c)
		out = {}
	elseif id == "State" then
		out = restoreState()
	elseif id == "Mount" then
		out = { ok = Icon3D.Mount(a, b) }
	elseif id == "Unmount" then
		Icon3D.Release(a)
		out = {}
	elseif id == "PauseRig" then
		ChestCutscene._PauseRig(a == true)
		out = {}
	elseif id == "Release" then
		api.Close()
		api.SetProbe(false, nil)
		out = {}
	elseif id == "Open" then
		tools.Open(a)
		out = {}
	elseif id == "Close" then
		tools.Close()
		out = {}
	elseif id == "Counts" then
		out = { icons = Icon3D.Debug(), rigs = previewRigCount() }
	else
		out = { error = "unknown check" }
	end
	out.id = id
	return HttpService:JSONEncode(out)
end

function CutsceneProbe.Init(tools: Deps)
	assert(Config.IsStudio, "CutsceneProbe runs in Studio only")
	deps = tools
	if not script:FindFirstChild("Run") then
		local call = Instance.new("BindableFunction")
		call.Name = "Run"
		call.OnInvoke = run
		call.Parent = script
	end
end

return CutsceneProbe
