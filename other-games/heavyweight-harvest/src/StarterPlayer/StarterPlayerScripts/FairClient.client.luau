--!strict
-- FairClient: the client's boot (architecture-v2 B9). It waits for the game, the config, the ten
-- remotes and the six ScreenGuis, makes Workspace.ClientFx (Proxies, Trail, Weigh, Pool, Podium,
-- Country; local, never replicated), inits the twenty-seven Client modules in order (ClientState,
-- Sfx, Fx, Hud, GoalPicker, Trail, PlotSigns, PatchView, ActionBubble, WeighIn, WeighQueue, Stall,
-- RibbonsPage, Satchel, Season, FairEvents, SeasonPage, FairLife, Podium, ContestCard, SeedCart,
-- CountrysideLife, GrowerBeds, FairFolk, FolkTalk, ButtonFeel, then Notify last), and owns the one
-- render-step dispatcher (just after the camera: flyers, the trail, proxies, the quick copies, the
-- weigh-in camera, the podium, people, the cart, the countryside, the growers' giants, the fair's
-- folk, the bubble, the face picker's reach, the evening's motes and moon) and the one Heartbeat
-- dispatcher (once per server second: rings, tags, the gate rail, goals, the stall road, the gift
-- pop, the keeper, the podium's lanterns, the card, the countryside's ranking and sounds, the
-- giants, the folk and their lines, buffered notices, the season intro and banners, the event
-- chip). A module whose init fails is reported and left out of both. A client that stops
-- rendering (minimized, or a Studio viewport nobody draws) gets the frame steps from Heartbeat
-- until rendering resumes, so prompts, moments and the camera never stall. The Prize Pumpkin Season
-- (architecture-v2-drop4): Season, FairEvents and SeasonPage start after Satchel, and SeasonGui
-- (the face picker) joins the ScreenGuis and ButtonFeel. The fair comes alive
-- (architecture-v2-drop4-1 A4): ClientFx gains People and Growers, FolkRules joins the shared
-- modules, a Loading moment holds the first minute's beats while ReplicatedFirst's loading screen
-- shows, and the hook the screen waits for is Content.Attributes.ModulesStarted. GrowerBeds,
-- FairFolk and FolkTalk start after CountrysideLife (B1-B7); FolkTalk only once FairFolk runs.
-- Drop 4.1.1 (buglist #89, experience handoff 179): FairLife's and FolkTalk's footprints go to
-- Hud.addYieldSource, each once its module runs (Hud requires neither), and the top row's yield
-- (Hud.onRender) is the last render step, after the bubble and the fair's folk have moved.
-- Drop 4.1.3 (buglist #94, experience handoff 200 H8): the bubble's step moves after FairFolk's, so
-- Say hello docks to a name tag where it is drawn this frame, and FolkTalk.onRender, the name tags
-- making room for a line and for Say hello, runs right after it, before Hud's.
-- Drop 4.1.4 "Marmalade's rounds" (experience report 206): ClientFx gains Cat, CatRules joins the
-- shared modules, and StallCat (the stall's cat and Pip's beat, a twenty-eighth Client module)
-- starts right after FairLife, its render step right after FairLife's.
-- Drop 5 "The fair's games" (rebase 185 FairClient; report 231a): FairRules joins the shared
-- modules and ClientFx gains Games. GameGui and CardGui are waited for Ui.OptionalGuiWaitSeconds
-- at most and are optional, so one missing never stops the client. After FolkTalk: PropLife,
-- FairCard (only with CardGui), FairPlay (only with GameGui), then step 3b's Regatta and
-- GuessStand (only with FairPlay running) and Ducklings; each 3b module starts only when its
-- ModuleScript is in Client, and its init takes Workspace.ClientFx.Games. ButtonFeel takes the new
-- guis that were found; Notify stays last. Their render steps run before Hud's, FairPlay's last of
-- them (the camera and the pin use this frame's boat); their second steps before Notify's. The
-- Fair_* remotes are not waited for: FairPlay finds them without waiting (Main makes them in
-- Drop 5's last server step). Drop 5.1 (review 234 #6): the optional guis share one deadline, so
-- a build missing both holds the client Ui.OptionalGuiWaitSeconds at most, not twice that.
-- Drop 5.1 wave 3 (report 239 section 4.3): the Tractor Pull's and Kite Hill's modules, TractorPull
-- and KiteHill, start after Regatta, each only with FairPlay running and its ModuleScript in Client
-- (each stays quiet while its game's row is not enabled, a dark server); their render steps run
-- after Regatta's and before FairPlay's (its camera and pin use this frame's tractor and kite), and
-- their second steps after Regatta's.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local REMOTE_NAMES = {
	"Garden_Plant",
	"Garden_Water",
	"Garden_Harvest",
	"Garden_Boost",
	"Shop_BuySeed",
	"Shop_BuySlot",
	"Gift_Claim",
	"Ui_Notify",
	"Season_Tend",
	"Season_Face",
}
local CONFIG_NAMES = { "Balance", "Content", "Products", "Portraits" }
local SHARED_NAMES = {
	"PumpkinLook",
	"RibbonLadder",
	"ContestRound",
	"DayMath",
	"SeasonCalendar",
	"FolkRules",
	"CatRules",
	"FairRules", -- Drop 5
}
local CLIENT_FX = "ClientFx"
local CLIENT_FX_FOLDERS = {
	"Proxies",
	"Trail",
	"Weigh",
	"Pool",
	"Podium",
	"Country",
	"People",
	"Growers",
	"Cat",
	"Games", -- Drop 5: the games' local pieces and FairPlay's Studio-only FairTest
}
local RENDER_STEP = "FairClient"
local RENDER_STALL_SECONDS = 0.5 -- no render step for this long: Heartbeat runs the frame steps
local LOADING_GUI = "LoadingGui" -- the loading screen's ScreenGui in PlayerGui (A4) ...
local LOADING_DONE = "Done" -- ... its Phase once it leaves ...
local LOADING_MOMENT = "Loading" -- ... and the moment that holds the beats while it shows
local MOMENT_END_HOOK = "LoadingMomentEnd" -- test hooks on this script: how the moment ended ...
local MOMENT_SECONDS_HOOK = "LoadingMomentSeconds" -- ... and how long it held
local MOMENT_END = table.freeze({ Done = "Done", Gone = "Gone", Cap = "Cap", None = "None" })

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
local STARTED_HOOK = Content.Attributes.ModulesStarted -- a test hook on this script
local remotes = ReplicatedStorage:WaitForChild("Remotes")
for _, name in REMOTE_NAMES do
	remotes:WaitForChild(name)
end
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local function screenGui(name: string): ScreenGui
	local found = playerGui:WaitForChild(name)
	assert(found:IsA("ScreenGui"), "FairClient: PlayerGui." .. name .. " is not a ScreenGui")
	return found
end
-- Drop 5 (rebase 185): a ScreenGui that may be missing, waited for a bounded time; Drop 5.1
-- (234 #6): all of them until one deadline, Ui.OptionalGuiWaitSeconds after the first wait.
local optionalUntil = 0
local function optionalGui(name: string): ScreenGui?
	if optionalUntil == 0 then
		optionalUntil = os.clock() + Balance.Ui.OptionalGuiWaitSeconds
	end
	local left = optionalUntil - os.clock()
	local found = if left > 0
		then playerGui:WaitForChild(name, left)
		else playerGui:FindFirstChild(name)
	if found and found:IsA("ScreenGui") then
		return found
	end
	warn("FairClient: PlayerGui." .. name .. " is missing; its fair module stays off")
	return nil
end
local guis = {
	HudGui = screenGui("HudGui"),
	ActionGui = screenGui("ActionGui"),
	MomentGui = screenGui("MomentGui"),
	SatchelGui = screenGui("SatchelGui"),
	StallGui = screenGui("StallGui"),
	SeasonGui = screenGui("SeasonGui"),
	GameGui = optionalGui("GameGui"),
	CardGui = optionalGui("CardGui"),
}

local Client = script.Parent:WaitForChild("Client")
local ClientState = require(Client:WaitForChild("ClientState"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Fx = require(Client:WaitForChild("Fx"))
local Hud = require(Client:WaitForChild("Hud"))
local GoalPicker = require(Client:WaitForChild("GoalPicker"))
local Trail = require(Client:WaitForChild("Trail"))
local PlotSigns = require(Client:WaitForChild("PlotSigns"))
local PatchView = require(Client:WaitForChild("PatchView"))
local ActionBubble = require(Client:WaitForChild("ActionBubble"))
local WeighIn = require(Client:WaitForChild("WeighIn"))
local WeighQueue = require(Client:WaitForChild("WeighQueue"))
local Stall = require(Client:WaitForChild("Stall"))
local RibbonsPage = require(Client:WaitForChild("RibbonsPage"))
local Satchel = require(Client:WaitForChild("Satchel"))
local Season = require(Client:WaitForChild("Season"))
local FairEvents = require(Client:WaitForChild("FairEvents"))
local SeasonPage = require(Client:WaitForChild("SeasonPage"))
local FairLife = require(Client:WaitForChild("FairLife"))
local StallCat = require(Client:WaitForChild("StallCat"))
local Podium = require(Client:WaitForChild("Podium"))
local ContestCard = require(Client:WaitForChild("ContestCard"))
local SeedCart = require(Client:WaitForChild("SeedCart"))
local CountrysideLife = require(Client:WaitForChild("CountrysideLife"))
local GrowerBeds = require(Client:WaitForChild("GrowerBeds"))
local FairFolk = require(Client:WaitForChild("FairFolk"))
local FolkTalk = require(Client:WaitForChild("FolkTalk"))
local ButtonFeel = require(Client:WaitForChild("ButtonFeel"))
local FairCard = require(Client:WaitForChild("FairCard"))
local FairPlay = require(Client:WaitForChild("FairPlay"))
local Notify = require(Client:WaitForChild("Notify"))

-- Drop 5: step 3b's modules, each only when its ModuleScript is in Client. Found without a wait:
-- every Client module arrives in the one replication of the folder the waits above came through.
local function optionalModule(name: string): any
	local found = Client:FindFirstChild(name)
	if found == nil or not found:IsA("ModuleScript") then
		return nil
	end
	local ok, loaded = pcall(require, found)
	if ok then
		return loaded
	end
	warn("FairClient: " .. name .. " did not load: " .. tostring(loaded))
	return nil
end
local PropLife = optionalModule("PropLife")
local Regatta = optionalModule("Regatta")
local TractorPull = optionalModule("TractorPull") -- Drop 5.1
local KiteHill = optionalModule("KiteHill") -- Drop 5.1
local GuessStand = optionalModule("GuessStand")
local Ducklings = optionalModule("Ducklings")

-- Workspace.ClientFx: proxies, trail dots, weigh-in pieces and pooled effects, all client-local.
local clientFx = workspace:FindFirstChild(CLIENT_FX) or Instance.new("Folder")
clientFx.Name = CLIENT_FX
local folders: { [string]: Folder } = {}
for _, name in CLIENT_FX_FOLDERS do
	local existing = clientFx:FindFirstChild(name)
	local folder = if existing and existing:IsA("Folder") then existing else Instance.new("Folder")
	folder.Name = name
	folder.Parent = clientFx
	folders[name] = folder
end
clientFx.Parent = workspace

local started = 0
local function start(name: string, init: () -> ()): boolean
	local ok, err = pcall(init)
	if ok then
		started += 1
	else
		warn("FairClient: " .. name .. " did not start: " .. tostring(err))
	end
	return ok
end

ClientState.setGuis(guis)
local live: { [string]: boolean } = {}
local moment = guis.MomentGui
live.ClientState = start("ClientState", ClientState.init)
live.Sfx = start("Sfx", Sfx.init)
live.Fx = start("Fx", function()
	Fx.init(ClientState.need(moment, "FlyLayer", "GuiObject"), folders.Pool)
end)
live.Hud = start("Hud", function()
	Hud.init(guis.HudGui)
end)
live.GoalPicker = start("GoalPicker", function()
	GoalPicker.init(ClientState.need(guis.HudGui, "GoalChip", "GuiObject"))
end)
live.Trail = start("Trail", function()
	Trail.init(folders.Trail)
end)
live.PlotSigns = start("PlotSigns", function()
	PlotSigns.init(folders.Proxies)
end)
live.PatchView = start("PatchView", function()
	PatchView.init(folders.Proxies)
end)
live.ActionBubble = start("ActionBubble", function()
	ActionBubble.init(guis.ActionGui)
end)
live.WeighIn = start("WeighIn", function()
	WeighIn.init(moment)
end)
live.WeighQueue = start("WeighQueue", WeighQueue.init)
live.Stall = start("Stall", function()
	Stall.init(guis.StallGui)
end)
live.RibbonsPage = start("RibbonsPage", function()
	local satchel = ClientState.need(guis.SatchelGui, "Satchel", "Frame")
	local pages = ClientState.need(satchel, "Pages", "Frame")
	RibbonsPage.init(ClientState.need(pages, "RibbonsPage", "Frame"))
end)
live.Satchel = start("Satchel", function()
	Satchel.init(guis.SatchelGui)
end)
live.Season = start("Season", Season.init)
live.FairEvents = start("FairEvents", function()
	FairEvents.init(guis.HudGui, clientFx)
end)
live.SeasonPage = start("SeasonPage", function()
	local satchel = ClientState.need(guis.SatchelGui, "Satchel", "Frame")
	local pages = ClientState.need(satchel, "Pages", "Frame")
	SeasonPage.init(ClientState.need(pages, "SeasonPage", "ScrollingFrame"), Satchel.close)
end)
live.FairLife = start("FairLife", FairLife.init)
live.StallCat = start("StallCat", function()
	StallCat.init(folders.Cat)
end)
live.Podium = start("Podium", function()
	Podium.init(folders.Podium)
end)
live.ContestCard = start("ContestCard", function()
	ContestCard.init(moment)
end)
live.SeedCart = start("SeedCart", SeedCart.init)
live.CountrysideLife = start("CountrysideLife", function()
	CountrysideLife.init(folders.Country)
end)
live.GrowerBeds = start("GrowerBeds", function()
	GrowerBeds.init(folders.Growers)
end)
live.FairFolk = start("FairFolk", function()
	FairFolk.init(folders.People)
end)
if live.FairFolk then
	live.FolkTalk = start("FolkTalk", function()
		FolkTalk.init(folders.People)
	end)
end
-- Drop 5 (rebase 185): the fair's games, after FolkTalk and before the yield sources.
if PropLife then
	live.PropLife = start("PropLife", function()
		PropLife.init(folders.Games)
	end)
end
local cardGui, gameGui = guis.CardGui, guis.GameGui
if cardGui then
	live.FairCard = start("FairCard", function()
		FairCard.init(cardGui)
	end)
end
if gameGui then
	live.FairPlay = start("FairPlay", function()
		FairPlay.init(gameGui, folders.Games)
	end)
end
if live.FairPlay and Regatta then
	live.Regatta = start("Regatta", function()
		Regatta.init(folders.Games)
	end)
end
-- Drop 5.1: the pull and the kite, after the regatta
if live.FairPlay and TractorPull then
	live.TractorPull = start("TractorPull", function()
		TractorPull.init(folders.Games)
	end)
end
if live.FairPlay and KiteHill then
	live.KiteHill = start("KiteHill", function()
		KiteHill.init(folders.Games)
	end)
end
if live.FairPlay and GuessStand then
	live.GuessStand = start("GuessStand", function()
		GuessStand.init(folders.Games)
	end)
end
if Ducklings then
	live.Ducklings = start("Ducklings", function()
		Ducklings.init(folders.Games)
	end)
end
-- Drop 4.1.1 (handoff 179 10): the top row yields to the fair's lines.
if live.FairLife then
	Hud.addYieldSource(FairLife.footprints)
end
if live.FolkTalk then
	Hud.addYieldSource(FolkTalk.footprints)
end
live.ButtonFeel = start("ButtonFeel", function()
	local list = {
		guis.HudGui,
		guis.ActionGui,
		guis.MomentGui,
		guis.SatchelGui,
		guis.StallGui,
		guis.SeasonGui,
	}
	for _, optional in { cardGui, gameGui } :: { ScreenGui? } do -- Drop 5: those that were found
		if optional then
			table.insert(list, optional)
		end
	end
	ButtonFeel.init(list)
end)
live.Notify = start("Notify", function()
	Notify.init(moment)
end)

-- The Loading moment (A4): while PlayerGui.LoadingGui shows, it holds every beat that waits on
-- ClientState.busy() (the greet, the welcome back, the gift, the season intro, the trails, the
-- bubble's focus, the notices, the result card). It connects before it checks, so a screen that
-- leaves meanwhile cannot strand the lock, and it ends on the screen's Phase "Done", on its
-- Destroying or after Loading.MomentCapSeconds, whichever comes first. No screen, no moment. Its
-- test hooks: LoadingMomentEnd ("Done", "Gone" for destroyed or out of PlayerGui, "Cap", or "None"
-- with no screen) and LoadingMomentSeconds, the seconds it held.
local function holdForLoadingScreen()
	local gui = playerGui:FindFirstChild(LOADING_GUI)
	if gui == nil then
		script:SetAttribute(MOMENT_END_HOOK, MOMENT_END.None)
		return
	end
	local phase = Content.Attributes.Phase
	local began = os.clock()
	local ended = false
	local connections: { RBXScriptConnection } = {}
	local function finish(how: string)
		if ended then
			return
		end
		ended = true
		for _, connection in connections do
			connection:Disconnect()
		end
		ClientState.endMoment(LOADING_MOMENT)
		script:SetAttribute(MOMENT_END_HOOK, how)
		script:SetAttribute(MOMENT_SECONDS_HOOK, os.clock() - began)
	end
	table.insert(
		connections,
		gui:GetAttributeChangedSignal(phase):Connect(function()
			if gui:GetAttribute(phase) == LOADING_DONE then
				finish(MOMENT_END.Done)
			end
		end)
	)
	table.insert(
		connections,
		gui.Destroying:Connect(function()
			finish(MOMENT_END.Gone)
		end)
	)
	table.insert(
		connections,
		gui.AncestryChanged:Connect(function()
			if not gui:IsDescendantOf(playerGui) then
				finish(MOMENT_END.Gone)
			end
		end)
	)
	if gui:GetAttribute(phase) == LOADING_DONE then
		finish(MOMENT_END.Done)
		return
	elseif not gui:IsDescendantOf(playerGui) then
		finish(MOMENT_END.Gone)
		return
	end
	task.delay(Balance.Loading.MomentCapSeconds, finish, MOMENT_END.Cap)
	ClientState.beginMoment(LOADING_MOMENT)
end
local held, holdError = pcall(holdForLoadingScreen)
if not held then
	warn("FairClient: the Loading moment did not start: " .. tostring(holdError))
end
script:SetAttribute(STARTED_HOOK, started)
ClientState.markAll()

type Step = { name: string, run: (number) -> () }

local function steps(list: { { any } }): { Step }
	local kept: { Step } = {}
	for _, entry in list do
		if live[entry[1]] and entry[2] ~= nil then -- Drop 5: a module may have no such step
			table.insert(kept, { name = entry[1], run = entry[2] })
		end
	end
	return kept
end

local renderSteps = steps({
	{ "Fx", Fx.onRender },
	{ "Trail", Trail.onRender },
	{ "PatchView", PatchView.onRender },
	{ "WeighQueue", WeighQueue.onRender },
	{ "WeighIn", WeighIn.onRender },
	{ "Podium", Podium.onRender },
	{ "FairLife", FairLife.onRender },
	{ "StallCat", StallCat.onRender }, -- Drop 4.1.4: Marmalade and Pip's beat, after FairLife
	{ "SeedCart", SeedCart.onRender },
	{ "CountrysideLife", CountrysideLife.onRender },
	{ "GrowerBeds", GrowerBeds.onRender },
	{ "FairFolk", FairFolk.onRender },
	-- Drop 4.1.3: the bubble and Say hello after the folk have moved, so the button docks to the
	-- name tag where the engine draws it this frame (not one frame behind a walker)
	{ "ActionBubble", ActionBubble.onRender },
	{ "FolkTalk", FolkTalk.onRender }, -- Drop 4.1.3: after the folk and Say hello, before Hud
	{ "Season", Season.onRender },
	{ "FairEvents", FairEvents.onRender },
	-- Drop 5: the props and the games' own pieces, then FairPlay (its camera and pin follow this
	-- frame's boat), all before Hud
	{ "PropLife", PropLife and PropLife.onRender },
	{ "Regatta", Regatta and Regatta.onRender },
	{ "TractorPull", TractorPull and TractorPull.onRender }, -- Drop 5.1
	{ "KiteHill", KiteHill and KiteHill.onRender }, -- Drop 5.1
	{ "GuessStand", GuessStand and GuessStand.onRender },
	{ "Ducklings", Ducklings and Ducklings.onRender },
	{ "FairPlay", FairPlay.onRender },
	{ "Hud", Hud.onRender }, -- Drop 4.1.1: last, so the lines' footprints are this frame's
})
local secondSteps = steps({
	{ "PatchView", PatchView.onSecond },
	{ "PlotSigns", PlotSigns.onSecond },
	{ "ActionBubble", ActionBubble.onSecond },
	{ "GoalPicker", GoalPicker.onSecond },
	{ "Hud", Hud.onSecond },
	{ "Stall", Stall.onSecond },
	{ "Satchel", Satchel.onSecond },
	{ "FairLife", FairLife.onSecond },
	{ "Podium", Podium.onSecond },
	{ "ContestCard", ContestCard.onSecond },
	{ "CountrysideLife", CountrysideLife.onSecond },
	{ "GrowerBeds", GrowerBeds.onSecond },
	{ "FairFolk", FairFolk.onSecond },
	{ "FolkTalk", FolkTalk.onSecond },
	{ "Season", Season.onSecond },
	{ "FairEvents", FairEvents.onSecond },
	{ "FairCard", FairCard.onSecond }, -- Drop 5: the fair's games
	{ "FairPlay", FairPlay.onSecond },
	{ "Regatta", Regatta and Regatta.onSecond },
	{ "TractorPull", TractorPull and TractorPull.onSecond }, -- Drop 5.1
	{ "KiteHill", KiteHill and KiteHill.onSecond }, -- Drop 5.1
	{ "GuessStand", GuessStand and GuessStand.onSecond },
	{ "Ducklings", Ducklings and Ducklings.onSecond },
	{ "PropLife", PropLife and PropLife.onSecond },
	{ "Notify", Notify.onSecond },
})

local failed: { [string]: boolean } = {}
local function runSteps(list: { Step }, dt: number)
	for _, step in list do
		local ok, err = pcall(step.run, dt)
		if not ok and not failed[step.name] then
			failed[step.name] = true -- reported once; the step keeps running next frame
			warn("FairClient: " .. step.name .. " step failed: " .. tostring(err))
		end
	end
end

-- Just after the camera, so the bubble and the weigh-in camera use this frame's view.
local lastRender = os.clock()
RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
	lastRender = os.clock()
	runSteps(renderSteps, dt)
end)

local lastSecond = -1
RunService.Heartbeat:Connect(function(dt: number)
	if os.clock() - lastRender > RENDER_STALL_SECONDS then
		runSteps(renderSteps, dt)
	end
	local second = math.floor(workspace:GetServerTimeNow())
	if second ~= lastSecond then
		lastSecond = second
		runSteps(secondSteps, dt)
	end
end)
