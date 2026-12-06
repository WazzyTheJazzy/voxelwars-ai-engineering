--!strict
-- DropClient: the client's boot (architecture.md A:474-476; revision 3 A4; luau-scripter run 3). It
-- waits for the game, the config, the 10 remotes and the two ScreenGuis, turns the PlayerModule
-- controls and the touch controls off (the avatar never walks: the whole screen is the tap pad), hands
-- every Client module one context (ClientState.setContext) and runs one lifecycle in the boot order
-- of revision 3 A4 with Showtime's two modules (reports/c2/roblox-architect-showtime.md, Script
-- Modifications): ClientState, Sfx, MusicSync, AnimSync, CameraRig, CrowdFx, StageFx, ShowFx,
-- HoloShop, Hud, Panels, ButtonFeel, Showtime, Notify, BeatInput (ButtonFeel, outside A4's list,
-- runs after the presenters so their buttons exist; it also wires later clones). PlayerGui.ShowGui
-- joins the context when it is there.
-- Lifecycle: every module is required, then init(context) runs for each in order, then start() for
-- each that has one. A module that is missing or throws (in its require, init or start) is skipped
-- with a warning naming it and the rest go on; ShowFx and Showtime are optional, so their absence
-- skips them without a warning and the game plays as it did before them. BeatInput needs only
-- ClientState and Sfx, so the tap path (TapZone and Space to Rhythm_TapBatch) works whatever else
-- fails.
-- It owns the one frame dispatcher: each live module's onRender(dt) runs in boot order just after the
-- camera step (ClientState first: the beat clock and the cues; CameraRig before anything that
-- projects through the camera), and from Heartbeat while rendering stalls (a minimised client, a
-- Studio viewport nobody draws). Then it preloads your own booth before the rest
-- (Perf.PreloadOwnFirst). Test hooks on this script: ModulesStarted (a count), ModulesSkipped (names).
-- The story's arena fallback (reports/c4/roblox-architect-story.md, run S5): an arena server now
-- waits for a mode choice before it gives you a booth. While no StoryClient (the title) has started,
-- this script chooses LIVE ARENA for you, once, as soon as your profile has resolved (Ready or
-- Unsaved: the arena writes nothing, so an Unsaved profile still gets its booth at once).
-- The story (reports/c4/roblox-architect-story.md, run S6): StoryCast boots after ShowFx (optional,
-- like ShowFx) and StoryClient after Showtime; PlayerGui.TitleGui joins the context when it arrives
-- within the same short wait as ShowGui.

local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

type Lifecycle = {
	init: ((any) -> ())?,
	start: (() -> ())?,
	onRender: ((number) -> ())?,
	setContext: ((any) -> ())?,
}
type Entry = { name: string, module: Lifecycle }

local BOOT_ORDER = {
	"ClientState",
	"Sfx",
	"MusicSync",
	"AnimSync",
	"CameraRig",
	"CrowdFx",
	"StageFx",
	"ShowFx",
	"StoryCast",
	"HoloShop",
	"Hud",
	"Panels",
	"ButtonFeel",
	"Showtime",
	"StoryClient",
	"Notify",
	"BeatInput",
}
-- Showtime's modules: when one is absent it is skipped quietly (every other module then plays its
-- moments as before Showtime; ClientState.showtimeReady() stays false). StoryCast too: without it
-- the story's actor and prop steps skip.
local SHOWTIME = "Showtime"
local OPTIONAL: { [string]: boolean } = { ShowFx = true, [SHOWTIME] = true, StoryCast = true }
local CONFIG_NAMES = { "Balance", "Content", "Products", "Assets" }
local SHARED_NAMES = { "RhythmMath", "DayMath" }
local GUI_WAIT_SECONDS = 15 -- how long boot waits for PlayerGui to receive TapGui and DropGui
-- ShowGui arrives with TapGui and DropGui (StarterGui copies them together); a place without it
-- boots after this short wait without it.
local OPTIONAL_GUI_WAIT_SECONDS = 2
local PLAYER_MODULE_WAIT_SECONDS = 10
local BOOTH_WAIT_SECONDS = 30 -- how long the preload waits for your booth before loading the rest
local RENDER_STEP = "DropClient"
local RENDER_STALL_SECONDS = 0.5 -- no render step for this long: Heartbeat runs the frame steps
local HOOK_STARTED = "ModulesStarted"
local HOOK_SKIPPED = "ModulesSkipped"
local STORY_CLIENT = "StoryClient" -- the title's module (run S6); while it never starts, the fallback runs
local REMOTE_MODE_CHOOSE = "Mode_Choose"
local NO_CHAPTER = 0 -- Mode_Choose's chapterIndex for the arena

local player = Players.LocalPlayer
local shared = ReplicatedStorage:WaitForChild("Shared")
local config = shared:WaitForChild("Config")
for _, name in CONFIG_NAMES do
	config:WaitForChild(name)
end
for _, name in SHARED_NAMES do
	shared:WaitForChild(name)
end
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local remotes = ReplicatedStorage:WaitForChild("Remotes")
for _, name in Content.RemoteNames do
	remotes:WaitForChild(name)
end

-- Controls: the server anchors the DJ on the deck; Space, ButtonA and every tap belong to BeatInput.
-- Three layers, so no single one decides it: GuiService.TouchControlsEnabled = false (the
-- ControlModule hides its TouchGui and turns its touch controller off while it is false);
-- StarterPlayer DevTouchMovementMode / DevComputerMovementMode = Scriptable, set at edit time (no
-- movement controller is ever made); and the PlayerModule's controls, disabled whenever the engine
-- puts the module in PlayerScripts. It can land after this script starts, so there is no cut-off.
local PLAYER_MODULE_NAME = "PlayerModule"

local function disableControls()
	GuiService.TouchControlsEnabled = false
	local playerScripts = player:WaitForChild("PlayerScripts")
	local settled = false -- the controls are off, or the module failed and said so
	local connection: RBXScriptConnection? = nil
	local function tryDisable(candidate: Instance)
		if settled or candidate.Name ~= PLAYER_MODULE_NAME or not candidate:IsA("ModuleScript") then
			return
		end
		settled = true
		if connection then
			connection:Disconnect()
		end
		local ok, err = pcall(function()
			local module = require(candidate) :: any
			module:GetControls():Disable()
		end)
		if not ok then
			warn("DropClient: could not turn the movement controls off: " .. tostring(err))
		end
	end
	connection = playerScripts.ChildAdded:Connect(tryDisable)
	local existing = playerScripts:FindFirstChild(PLAYER_MODULE_NAME)
	if existing then
		tryDisable(existing)
	end
	task.delay(PLAYER_MODULE_WAIT_SECONDS, function()
		if not settled then
			warn(
				"DropClient: PlayerScripts.PlayerModule has not arrived after "
					.. PLAYER_MODULE_WAIT_SECONDS
					.. " s; touch controls stay off and its controls go off when it lands"
			)
		end
	end)
end
task.spawn(disableControls)

local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui
local function screenGui(name: string): ScreenGui?
	local found = playerGui:WaitForChild(name, GUI_WAIT_SECONDS)
	if found and found:IsA("ScreenGui") then
		return found
	end
	warn("DropClient: PlayerGui." .. name .. " did not arrive; modules that need it are skipped")
	return nil
end
local tapGui = screenGui("TapGui")
local dropGui = screenGui("DropGui")
local hud = if dropGui then dropGui:FindFirstChild("Hud") else nil
local youTag = playerGui:FindFirstChild("YouTag")
local showGui = playerGui:FindFirstChild("ShowGui")
	or playerGui:WaitForChild("ShowGui", OPTIONAL_GUI_WAIT_SECONDS)
local titleGui = playerGui:FindFirstChild("TitleGui")
	or playerGui:WaitForChild("TitleGui", OPTIONAL_GUI_WAIT_SECONDS)
local context = {
	player = player,
	playerGui = playerGui,
	tapGui = tapGui,
	dropGui = dropGui,
	hud = if hud and hud:IsA("Frame") then hud else nil,
	youTag = if youTag and youTag:IsA("BillboardGui") then youTag else nil,
	showGui = if showGui and showGui:IsA("ScreenGui") then showGui else nil,
	titleGui = if titleGui and titleGui:IsA("ScreenGui") then titleGui else nil,
}

-- Require ------------------------------------------------------------------------------------------

local clientFolder = script.Parent:WaitForChild("Client")
local skipped: { string } = {}
local loaded: { Entry } = {}
for _, name in BOOT_ORDER do
	local moduleScript = clientFolder:FindFirstChild(name)
	if moduleScript == nil or not moduleScript:IsA("ModuleScript") then
		if not OPTIONAL[name] then
			warn("DropClient: Client." .. name .. " is missing; skipped")
		end
		table.insert(skipped, name)
	else
		local ok, result = pcall(require, moduleScript)
		if ok and type(result) == "table" then
			table.insert(loaded, { name = name, module = result :: any })
		else
			warn("DropClient: Client." .. name .. " did not load; skipped: " .. tostring(result))
			table.insert(skipped, name)
		end
	end
end

-- Init, then start ---------------------------------------------------------------------------------

for _, entry in loaded do
	local setContext = entry.module.setContext
	if entry.name == "ClientState" and setContext then
		setContext(context)
	end
end

local live: { Entry } = {}
for _, entry in loaded do
	local init = entry.module.init
	local ok, err = true, nil
	if init then
		ok, err = pcall(init, context)
	end
	if ok then
		table.insert(live, entry)
	else
		warn("DropClient: " .. entry.name .. ".init failed; skipped: " .. tostring(err))
		table.insert(skipped, entry.name)
	end
end

local started: { Entry } = {}
for _, entry in live do
	local start = entry.module.start
	local ok, err = true, nil
	if start then
		ok, err = pcall(start)
	end
	if ok then
		table.insert(started, entry)
	else
		warn("DropClient: " .. entry.name .. ".start failed; skipped: " .. tostring(err))
		table.insert(skipped, entry.name)
	end
end
script:SetAttribute(HOOK_STARTED, #started)
script:SetAttribute(HOOK_SKIPPED, table.concat(skipped, ","))

-- Showtime takes over the moments the other modules leave to it (Moving Day, BossResultCard, the
-- shouts, the GearLanded and VenueBooked toasts, VOLT's intro and reaction, VenueDoors) only once
-- it really runs: its require, init and start all succeeded. Readiness is set here and nowhere
-- else, so a Showtime that fails anywhere in its boot leaves the game playing as before Showtime.
local clientState: any = nil
local showtimeRuns = false
for _, entry in started do
	if entry.name == "ClientState" then
		clientState = entry.module
	elseif entry.name == SHOWTIME then
		showtimeRuns = true
	end
end
if clientState and showtimeRuns then
	clientState.setShowtimeReady()
end

-- The arena fallback: on an arena server with no StoryClient running, Mode_Choose(LIVE ARENA, 0) once
-- the profile has resolved (Ready or Unsaved; the server refuses it before then) and while the server
-- still awaits a choice.
local storyClientRuns = false
for _, entry in started do
	if entry.name == STORY_CLIENT then
		storyClientRuns = true
	end
end
local Remotes = {
	Mode_Choose = remotes:WaitForChild(REMOTE_MODE_CHOOSE) :: RemoteEvent,
}
local function chooseArenaFallback()
	local attributes = Content.Attributes
	if ReplicatedStorage:GetAttribute(attributes.ServerMode) ~= Content.Values.ModeArena then
		return
	end
	-- Ready or Unsaved: the server takes the arena choice from any resolved profile.
	local function resolved(): boolean
		local dataState = player:GetAttribute(attributes.DataState)
		return dataState == Content.Values.DataReady or dataState == Content.Values.DataUnsaved
	end
	while not resolved() do
		player:GetAttributeChangedSignal(attributes.DataState):Wait()
	end
	if player:GetAttribute(attributes.AwaitingMode) == true then
		Remotes.Mode_Choose:FireServer(Content.ModeIndex[Content.Values.ModeArena], NO_CHAPTER)
	end
end
if not storyClientRuns then
	task.spawn(chooseArenaFallback)
end

-- The frame dispatcher -----------------------------------------------------------------------------

local renderSteps: { Entry } = {}
for _, entry in started do
	if entry.module.onRender then
		table.insert(renderSteps, entry)
	end
end
local failedSteps: { [string]: boolean } = {}
local function runSteps(dt: number)
	for _, entry in renderSteps do
		local onRender = entry.module.onRender
		if onRender then
			local ok, err = pcall(onRender, dt)
			if not ok and not failedSteps[entry.name] then
				failedSteps[entry.name] = true -- reported once; the step keeps running next frame
				warn("DropClient: " .. entry.name .. ".onRender failed: " .. tostring(err))
			end
		end
	end
end

local lastRender = os.clock()
RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
	lastRender = os.clock()
	runSteps(dt)
end)
RunService.Heartbeat:Connect(function(dt: number)
	if os.clock() - lastRender > RENDER_STALL_SECONDS then
		runSteps(dt)
	end
end)

-- Preload: your own booth first (Perf.PreloadOwnFirst), then the shared assets, then the rest ------

local function ownBoothIndex(): number
	local value = player:GetAttribute(Content.Attributes.BoothIndex)
	return if type(value) == "number" then value else 0
end

-- Your BoothIndex once it is set, or 0 after timeout seconds.
local function waitForBooth(timeout: number): number
	if ownBoothIndex() > 0 then
		return ownBoothIndex()
	end
	local thread = coroutine.running()
	local done = false
	local connection: RBXScriptConnection
	local function resume()
		if not done then
			done = true
			connection:Disconnect()
			task.spawn(thread)
		end
	end
	connection = player:GetAttributeChangedSignal(Content.Attributes.BoothIndex):Connect(function()
		if ownBoothIndex() > 0 then
			resume()
		end
	end)
	task.delay(timeout, resume)
	coroutine.yield()
	return ownBoothIndex()
end

local function boothModel(index: number): Instance?
	for _, model in CollectionService:GetTagged(Content.Tags.Booth) do
		if model:GetAttribute(Content.Attributes.BoothIndex) == index then
			return model
		end
	end
	return nil
end

local function preload(group: { any }, label: string)
	if #group == 0 then
		return
	end
	local ok, err = pcall(ContentProvider.PreloadAsync, ContentProvider, group)
	if not ok then
		warn("DropClient: preloading " .. label .. " failed: " .. tostring(err))
	end
end

task.spawn(function()
	local own: Instance? = nil
	if Balance.Perf.PreloadOwnFirst then
		local index = waitForBooth(BOOTH_WAIT_SECONDS)
		own = if index > 0 then boothModel(index) else nil
		if own then
			preload({ own }, "your booth")
		end
	end
	local sharedAssets: { any } = {}
	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	if assetsFolder then
		table.insert(sharedAssets, assetsFolder)
	end
	-- PreloadAsync fetches a bare content-id string as an image: right for Assets.Images (the
	-- impostor decals), wrong for an animation ("Asset type does not match requested type"). Each
	-- animation id goes in as an unparented Animation, which PreloadAsync fetches as an animation.
	for key, contentId in Assets.Animations do
		if contentId ~= "" then
			local animation = Instance.new("Animation")
			animation.Name = key
			animation.AnimationId = contentId
			table.insert(sharedAssets, animation)
		end
	end
	for _, contentId in Assets.Images do
		if contentId ~= "" then
			table.insert(sharedAssets, contentId)
		end
	end
	preload(sharedAssets, "the shared assets")
	local others: { any } = {}
	for _, model in CollectionService:GetTagged(Content.Tags.Booth) do
		if model ~= own then
			table.insert(others, model)
		end
	end
	preload(others, "the other booths")
end)
