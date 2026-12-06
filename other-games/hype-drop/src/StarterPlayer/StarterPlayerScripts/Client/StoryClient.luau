--!strict
-- StoryClient: the title, the chapter menu and the Tour Log (reports/c4/roblox-architect-story.md,
-- StoryClient and the UI Brief; luau-scripter run S6). It owns PlayerGui.TitleGui and turns
-- DropGui off while one of its screens shows (on again when it hides). Every word is a
-- Content.Copy row or a row's name; there is no TextBox and the player is never named.
-- - The Cold Open: once a session, when your profile is Ready, StoryIntroSeen is 0 and Showtime
--   runs, it asks for P0 (ClientState.requestScene: client-only, acked at its end so the server
--   marks the intro seen). It asks from onRender because DropClient marks Showtime ready only after
--   every start returned. Arena servers only: on a story server a chapter's hold may be on its way
--   and would wait behind it.
-- - TitleState (a TitleGui attribute, the test hook) and what shows:
--   - Title: an arena server (ServerMode Arena), you await your choice (AwaitingMode), your profile
--     is resolved (Ready or Unsaved) and no Cold Open holds (or waits for) the stage. STORY (START,
--     or CONTINUE and the chapter in progress or next; Ready only) sends Mode_Choose(story, 0); LIVE
--     ARENA Mode_Choose(arena, 0); TOUR LOG opens the Tour Log.
--   - Menu: a story server you own, its story clock idle (SetState "Scene", SceneIndex 0), no story
--     play on stage, and Moments.ChapterCard.longSeconds past a ChapterCleared (the card shows
--     first). One card per Content.Chapters row (Card_<id>): its label, name and state (CLEARED,
--     CHAPTER OPEN!, COMING SOON, or the venue still to book with your fans), PLAY or REPLAY while
--     it is open (Story_Begin); FREE PLAY (Story_Begin 0), TOUR LOG, LIVE ARENA (Mode_Choose arena).
--   - FreePlay: free play on the story server you own (ClientState.freePlay): only TourMenuButton
--     (THE TOUR) shows, over the HUD (no Backdrop, DropGui stays on). It opens the Menu over the
--     track (the menu interrupts free play: PLAY sends Story_Begin and the server ends free play;
--     FREE PLAY closes the menu and the track plays on).
--   - Tour: the Tour Log, over the Title or the Menu. One tab per chapter with scenes; one page per
--     scene (Page_<id>): its title, then (seen) up to six panels (the speaker's pixel portrait and
--     the line) with WATCH at a story server's idle menu (a client-only replay; no reward, no
--     autoplay chain) or "WATCH IN STORY MODE" in the arena (neither over free play), or (unseen)
--     only "Not seen yet". RECORDS FREED lists your freed anthems.
--   - Connecting: after STORY (or the menu's LIVE ARENA) until a TeleportFailed message ("The stage
--     door stuck"), a ServerMode change or Story.TeleportRetries x TeleportRetrySeconds plus one
--     retry's seconds.
--   - Hidden: everything else (TitleGui off, DropGui on), a non-owner on a story server included.
-- Every send goes through ClientState (chooseMode, beginChapter, requestScene); the server checks
-- each again.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)

type Card = {
	frame: GuiObject,
	chapterLabel: TextLabel?,
	nameLabel: TextLabel?,
	stateLabel: TextLabel?,
	playButton: TextButton?,
}

type Refs = {
	gui: ScreenGui,
	backdrop: GuiObject?,
	tourMenuButton: TextButton?,
	title: GuiObject,
	logo: TextLabel?,
	storyButton: TextButton,
	storyLabel: TextLabel?,
	storySub: TextLabel?,
	arenaButton: TextButton,
	arenaLabel: TextLabel?,
	arenaSub: TextLabel?,
	tourButton: TextButton,
	status: TextLabel?,
	menu: GuiObject,
	menuHeading: TextLabel?,
	menuStatus: TextLabel?,
	cards: GuiObject,
	cardTemplate: GuiObject,
	freePlayButton: TextButton,
	menuTourButton: TextButton,
	menuArenaButton: TextButton,
	tour: GuiObject,
	tourHeading: TextLabel?,
	backButton: TextButton,
	tabs: GuiObject,
	tabTemplate: TextButton,
	pages: GuiObject,
	pageTemplate: GuiObject,
	recordsTitle: TextLabel?,
	recordsList: GuiObject,
	recordTemplate: TextLabel,
}

local Story = Balance.Story
local Values = Content.Values
local Section = ClientState.Section

local STATE_HIDDEN = "Hidden"
local STATE_TITLE = "Title"
local STATE_MENU = "Menu"
local STATE_TOUR = "Tour"
local STATE_CONNECTING = "Connecting"
local STATE_FREE_PLAY = "FreePlay"
local HOOK_STATE = Content.Attributes.TitleState
local MOMENT_COLD_OPEN = "ColdOpen"
local MOMENT_STORY = "StoryScene"
local MOMENT_CARD = "ChapterCard"
local MESSAGE_TELEPORT_FAILED = "TeleportFailed"
local MESSAGE_CHAPTER_CLEARED = "ChapterCleared"
local CARD_PREFIX = "Card_"
local TAB_PREFIX = "Tab_"
local TAB_CHAPTER = "TabChapter" -- a tab's Content.Chapters index (an attribute)
local PAGE_PREFIX = "Page_"
local CLONE_ATTRIBUTE = "StoryClone" -- marks the clones a rebuild clears
local MAX_PANELS = 6 -- the UI Brief: a Tour Log page shows up to six panels
local GOLD = "PerfectGold"

local StoryClient = {}

local _ui: Refs? = nil
local _dropGui: ScreenGui? = nil
local _state = ""
local _tourOpen = false
local _menuOpen = false -- THE TOUR opened the menu over free play
local _connecting = false
local _connectFrom = STATE_TITLE -- the screen Connecting shows its status on
local _connectingUntil = 0
local _modeSeen = ""
local _failed = false
local _menuHoldUntil = 0
local _coldRequested = false
local _coldOnStage = false
local _coldDone = false
local _coldDeadline = 0
local _cards: { [number]: Card } = {}
local _tabColour = Color3.new(1, 1, 1) -- TabTemplate's TextColor3 as built
local _tabChapter = 0
local _contentDirty = true -- the title or the cards need their words again
local _tourDirty = false -- an open Tour Log needs its pages again (a scene seen, a record, the menu)
local _warned: { [string]: boolean } = {}

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn(message)
	end
end

local function setVisible(object: GuiObject?, on: boolean)
	if object and object.Visible ~= on then
		object.Visible = on
	end
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

-- The first Content.Scenes row played as the Cold Open, 0 for none.
local function coldOpenIndex(): number
	for index, scene in Content.Scenes do
		if scene.moment == MOMENT_COLD_OPEN then
			return index
		end
	end
	return 0
end

-- A story play holds Showtime's stage (a scene, the Cold Open, a replay).
local function storyOnStage(): boolean
	local showtime = ClientState.showtime()
	return showtime ~= nil and (showtime.id == MOMENT_STORY or showtime.id == MOMENT_COLD_OPEN)
end

-- A scene counts as seen once its Scene_<id> is set; the Cold Open once the intro is.
local function seen(scene: Content.Scene): boolean
	return ClientState.sceneSeen(scene.id)
		or (scene.moment == MOMENT_COLD_OPEN and ClientState.storyIntroSeen())
end

local function clearClones(parent: Instance)
	for _, child in parent:GetChildren() do
		if child:GetAttribute(CLONE_ATTRIBUTE) == true then
			child:Destroy()
		end
	end
end

-- A template's clone, named, ordered, shown and marked for the next rebuild's clear.
local function clone(template: Instance, name: string, order: number, parent: Instance): any
	local copy = template:Clone()
	copy.Name = name
	copy:SetAttribute(CLONE_ATTRIBUTE, true)
	if copy:IsA("GuiObject") then
		copy.LayoutOrder = order
		copy.Visible = true
	end
	copy.Parent = parent
	return copy
end

-- Sends ------------------------------------------------------------------------------------------

local function chooseStory()
	local ok = ClientState.chooseMode(ClientState.modeIndex(Values.ModeStory), 0)
	if ok then
		_failed = false
		_connecting = true
		_connectFrom = STATE_TITLE
		_connectingUntil = os.clock() + (Story.TeleportRetries + 1) * Story.TeleportRetrySeconds
	end
end

local function chooseArena(fromMenu: boolean)
	local ok = ClientState.chooseMode(ClientState.modeIndex(Values.ModeArena), 0)
	if ok then
		_failed = false
		if fromMenu then
			-- a story server sends you to a public arena (Studio answers TeleportFailed)
			_connecting = true
			_connectFrom = STATE_MENU
			_connectingUntil = os.clock() + (Story.TeleportRetries + 1) * Story.TeleportRetrySeconds
		end
	end
end

-- The Tour Log ------------------------------------------------------------------------------------

local function buildPanels(page: Instance, scene: Content.Scene)
	local panels = page:FindFirstChild("Panels")
	local template = if panels then panels:FindFirstChild("PanelTemplate") else nil
	if panels == nil or template == nil or not template:IsA("GuiObject") then
		return
	end
	local count = 0
	for _, step in scene.steps do
		if count >= MAX_PANELS then
			break
		end
		if step.kind == Values.StepLine then
			count += 1
			local panel = clone(template, "Panel" .. count, count, panels)
			local portrait = panel:FindFirstChild("Portrait")
			if portrait and portrait:IsA("GuiObject") then
				local pixels, letters =
					ClientState.castPixels(step.speaker, step.arg == Values.LineLooped)
				ClientState.buildPixels(portrait, pixels, letters, portrait.ZIndex + 1)
			end
			local line = ClientState.find(panel, "Line", "TextLabel")
			setText(line, ClientState.copy(step.ref))
		end
	end
end

-- The selected chapter's pages and the freed records.
local function buildTour(ui: Refs)
	clearClones(ui.pages)
	local story = ClientState.isStory()
	local storyMenu = story
		and ClientState.storyOwner()
		and ClientState.inScene()
		and ClientState.sceneIndex() == 0
	for sceneIndex, scene in Content.Scenes do
		if scene.chapter == _tabChapter and _tabChapter > 0 then
			local page = clone(ui.pageTemplate, PAGE_PREFIX .. scene.id, sceneIndex, ui.pages)
			local shown = seen(scene)
			setText(
				ClientState.find(page, "SceneTitle", "TextLabel"),
				ClientState.copy(scene.title)
			)
			local unseen = ClientState.find(page, "UnseenLabel", "TextLabel")
			setText(unseen, ClientState.copy("TourUnseen"))
			setVisible(unseen, not shown)
			setVisible(ClientState.find(page, "Panels", "GuiObject"), shown)
			local watch: TextButton? = ClientState.find(page, "WatchButton", "TextButton")
			if watch then
				watch.Text = ClientState.copy("TourWatch")
				watch.Visible = shown and storyMenu
				watch.Activated:Connect(function()
					_tourOpen = false
					ClientState.requestScene(sceneIndex, 0, false) -- a replay: no ack, no reward
				end)
			end
			local note = ClientState.find(page, "WatchNote", "TextLabel")
			setText(note, ClientState.copy("TourWatchInStory"))
			setVisible(note, shown and not story)
			if shown then
				buildPanels(page, scene)
			end
		end
	end
	clearClones(ui.recordsList)
	local count = 0
	for _, setlist in Content.Setlists do
		if ClientState.recordFreed(setlist.anthemKey) then
			count += 1
			local line = clone(ui.recordTemplate, "Record_" .. setlist.id, count, ui.recordsList)
			line.Text = ClientState.copy("CardRecord", { setlist = setlist.displayName })
		end
	end
	if count == 0 then
		local line = clone(ui.recordTemplate, "NoRecords", 1, ui.recordsList)
		line.Text = ClientState.copy("TourNoRecords")
	end
	for _, child in ui.tabs:GetChildren() do
		if child:IsA("TextButton") and child:GetAttribute(CLONE_ATTRIBUTE) == true then
			local chapter = child:GetAttribute(TAB_CHAPTER)
			child.TextColor3 = if chapter == _tabChapter
				then ClientState.color(GOLD)
				else _tabColour
		end
	end
end

local function openTour()
	if _ui == nil then
		return
	end
	_tourOpen = true -- onRender builds the pages when the Tour state shows
	if _tabChapter == 0 then
		_tabChapter = ClientState.storyActive()
	end
	if ClientState.chapterRow(_tabChapter) == nil then
		_tabChapter = 1
	end
end

-- One tab per chapter that has scenes (the retry scenes, chapter 0, have none).
local function buildTabs(ui: Refs)
	local withScenes: { [number]: boolean } = {}
	for _, scene in Content.Scenes do
		withScenes[scene.chapter] = true
	end
	for index, chapter in Content.Chapters do
		if withScenes[index] then
			local tab = clone(ui.tabTemplate, TAB_PREFIX .. chapter.id, index, ui.tabs)
			tab.Text = ClientState.copy(chapter.label)
			tab:SetAttribute(TAB_CHAPTER, index)
			tab.Activated:Connect(function()
				_tabChapter = index
				buildTour(ui)
			end)
		end
	end
end

-- The menu and the title ---------------------------------------------------------------------------

local function buildCards(ui: Refs)
	for index, chapter in Content.Chapters do
		local frame = clone(ui.cardTemplate, CARD_PREFIX .. chapter.id, index, ui.cards)
		local card: Card = {
			frame = frame,
			chapterLabel = ClientState.find(frame, "ChapterLabel", "TextLabel"),
			nameLabel = ClientState.find(frame, "NameLabel", "TextLabel"),
			stateLabel = ClientState.find(frame, "StateLabel", "TextLabel"),
			playButton = ClientState.find(frame, "PlayButton", "TextButton"),
		}
		local play = card.playButton
		if play then
			play.Activated:Connect(function()
				ClientState.beginChapter(index)
			end)
		end
		_cards[index] = card
	end
end

local function refreshCards()
	local cleared = ClientState.storyCleared()
	for index, chapter in Content.Chapters do
		local card = _cards[index]
		if card then
			setText(card.chapterLabel, ClientState.copy(chapter.label))
			setText(card.nameLabel, chapter.displayName)
			local open = ClientState.chapterOpen(index)
			local done = cleared >= index
			local state = ""
			if not chapter.ready then
				state = ClientState.copy("MenuSoon")
			elseif done then
				state = ClientState.copy("MenuCleared")
			elseif open then
				state = ClientState.copy("MenuOpen")
			elseif ClientState.venue() < chapter.venue then
				local venue = Content.Venues[chapter.venue]
				if venue then
					state = ClientState.copy("MenuLocked", {
						venue = venue.displayName,
						have = ClientState.fans(),
						need = venue.fansRequired,
					})
				end
			end
			setText(card.stateLabel, state)
			local play = card.playButton
			if play then
				play.Visible = chapter.ready and open
				play.Text = ClientState.copy(if done then "MenuReplay" else "MenuPlay")
			end
		end
	end
end

local function refreshTitle(ui: Refs)
	local active = ClientState.storyActive()
	local chapterIndex = active
	if chapterIndex == 0 and ClientState.storyCleared() > 0 then
		chapterIndex = ClientState.defaultChapter()
	end
	local chapter = ClientState.chapterRow(chapterIndex)
	setText(
		ui.storyLabel,
		if chapter
			then ClientState.copy("TitleStoryContinue", { chapter = chapter.displayName })
			else ClientState.copy("TitleStoryStart")
	)
	-- the story needs a profile that saves; an Unsaved one (a DataStore outage) gets LIVE ARENA only
	setVisible(ui.storyButton, ClientState.dataState() == Values.DataReady)
end

-- The status line of the screen Connecting started from: connecting, or the door stuck.
local function refreshStatus(ui: Refs, state: string)
	local text = ""
	if state == STATE_CONNECTING then
		text = ClientState.copy("TitleConnecting")
	elseif _failed then
		text = ClientState.copy("TitleTeleportFailed")
	end
	setText(ui.status, text)
	setVisible(ui.status, text ~= "")
	setText(ui.menuStatus, text)
	setVisible(ui.menuStatus, text ~= "")
end

-- The screen that should show now (the header's rules).
local function wantedState(now: number): string
	local mode = ClientState.serverMode()
	if mode ~= _modeSeen then
		_modeSeen = mode
		_connecting = false -- Studio's STORY converts this server: the mode moved
	end
	if _connecting and now >= _connectingUntil then
		_connecting = false
	end
	local base = STATE_HIDDEN
	local freePlay = mode == Values.ModeStory and ClientState.freePlay()
	if not freePlay then
		_menuOpen = false
	end
	if mode == Values.ModeStory then
		if
			ClientState.storyOwner()
			and ClientState.inScene()
			and ClientState.sceneIndex() == 0
			and not storyOnStage()
			and now >= _menuHoldUntil
		then
			base = STATE_MENU
		elseif freePlay then
			local showtime = ClientState.showtime()
			if _menuOpen then
				base = STATE_MENU
			elseif showtime == nil or not showtime.cinematic then
				base = STATE_FREE_PLAY -- the button steps aside while a cutscene has the screen
			end
		end
	elseif mode == Values.ModeArena then
		local coldWaits = _coldRequested
			and not _coldDone
			and not ClientState.storyIntroSeen()
			and (_coldOnStage or now < _coldDeadline)
		local data = ClientState.dataState()
		if
			ClientState.awaitingMode()
			and (data == Values.DataReady or data == Values.DataUnsaved)
			and not storyOnStage()
			and not coldWaits
		then
			base = STATE_TITLE -- Unsaved (a DataStore outage) gets LIVE ARENA only (refreshTitle)
		end
	end
	if _connecting then
		return STATE_CONNECTING
	end
	if base == STATE_HIDDEN or base == STATE_FREE_PLAY then
		_tourOpen = false
		return base
	end
	if _tourOpen then
		return STATE_TOUR
	end
	return base
end

-- Once a session: the Cold Open on an arena server, for a Ready profile that has not seen it.
local function stepColdOpen(now: number)
	if _coldRequested then
		local showtime = ClientState.showtime()
		if showtime and showtime.id == MOMENT_COLD_OPEN then
			_coldOnStage = true
		elseif _coldOnStage then
			_coldDone = true
		end
		return
	end
	if
		ClientState.dataState() ~= Values.DataReady
		or ClientState.storyIntroSeen()
		or not ClientState.showtimeReady()
		or ClientState.serverMode() ~= Values.ModeArena
		or not ClientState.awaitingMode()
		or ClientState.boothIndex() > 0
	then
		return -- booth-less at the title only (a reconnect that kept its booth sees it next time)
	end
	local index = coldOpenIndex()
	if index == 0 then
		return
	end
	_coldRequested = true
	local row = Content.MomentById[MOMENT_COLD_OPEN]
	_coldDeadline = now + (if row then row.longSeconds else 0) -- the title shows if it never comes
	ClientState.requestScene(index, 0, true)
end

local function applyState(ui: Refs, state: string)
	local shown = state ~= STATE_HIDDEN
	if ui.gui.Enabled ~= shown then
		ui.gui.Enabled = shown
	end
	-- every screen but FreePlay covers the HUD (FreePlay is one button over it)
	local covers = shown and state ~= STATE_FREE_PLAY
	local dropGui = _dropGui
	if dropGui and dropGui.Enabled == covers then
		dropGui.Enabled = not covers
	end
	setVisible(ui.backdrop, covers)
	setVisible(ui.tourMenuButton, state == STATE_FREE_PLAY)
	local onMenu = state == STATE_MENU or (state == STATE_CONNECTING and _connectFrom == STATE_MENU)
	local onTitle = state == STATE_TITLE
		or (state == STATE_CONNECTING and _connectFrom == STATE_TITLE)
	setVisible(ui.title, onTitle)
	setVisible(ui.menu, onMenu)
	setVisible(ui.tour, state == STATE_TOUR)
	ClientState.hookAttribute(ui.gui, HOOK_STATE, state)
end

-- Lifecycle ----------------------------------------------------------------------------------------

local function bind(gui: ScreenGui): Refs
	local need = ClientState.need
	local find = ClientState.find
	local title = need(gui, "Title", "GuiObject")
	local storyButton = need(title, "StoryButton", "TextButton")
	local arenaButton = need(title, "ArenaButton", "TextButton")
	local menu = need(gui, "StoryMenu", "GuiObject")
	local cards = need(menu, "Cards", "GuiObject")
	local footer = need(menu, "Footer", "GuiObject")
	local tour = need(gui, "TourLog", "GuiObject")
	local tabs = need(tour, "Tabs", "GuiObject")
	local pages = need(tour, "Pages", "GuiObject")
	local records = need(tour, "Records", "GuiObject")
	local recordsList = need(records, "RecordsList", "GuiObject")
	return {
		gui = gui,
		backdrop = find(gui, "Backdrop", "GuiObject"),
		tourMenuButton = find(gui, "TourMenuButton", "TextButton"),
		title = title,
		logo = find(title, "Logo", "TextLabel"),
		storyButton = storyButton,
		storyLabel = find(storyButton, "Label", "TextLabel"),
		storySub = find(storyButton, "Sub", "TextLabel"),
		arenaButton = arenaButton,
		arenaLabel = find(arenaButton, "Label", "TextLabel"),
		arenaSub = find(arenaButton, "Sub", "TextLabel"),
		tourButton = need(title, "TourButton", "TextButton"),
		status = find(title, "Status", "TextLabel"),
		menu = menu,
		menuHeading = find(menu, "Heading", "TextLabel"),
		menuStatus = find(menu, "Status", "TextLabel"),
		cards = cards,
		cardTemplate = need(cards, "CardTemplate", "GuiObject"),
		freePlayButton = need(footer, "FreePlayButton", "TextButton"),
		menuTourButton = need(footer, "TourButton", "TextButton"),
		menuArenaButton = need(footer, "ArenaButton", "TextButton"),
		tour = tour,
		tourHeading = find(tour, "Heading", "TextLabel"),
		backButton = need(tour, "BackButton", "TextButton"),
		tabs = tabs,
		tabTemplate = need(tabs, "TabTemplate", "TextButton"),
		pages = pages,
		pageTemplate = need(pages, "PageTemplate", "GuiObject"),
		recordsTitle = find(records, "RecordsTitle", "TextLabel"),
		recordsList = recordsList,
		recordTemplate = need(recordsList, "RecordTemplate", "TextLabel"),
	}
end

function StoryClient.init(context: ClientState.Context)
	local gui = context.titleGui
	if gui == nil then
		error("StoryClient: PlayerGui.TitleGui is missing")
	end
	local ui = bind(gui)
	_ui = ui
	_dropGui = context.dropGui
	for _, template in { ui.cardTemplate, ui.tabTemplate, ui.pageTemplate, ui.recordTemplate } do
		template.Visible = false
	end
	_tabColour = ui.tabTemplate.TextColor3
	setText(ui.logo, ClientState.copy("TitleLogo"))
	setText(ui.storySub, ClientState.copy("TitleStorySub"))
	setText(ui.arenaLabel, ClientState.copy("TitleArena"))
	setText(ui.arenaSub, ClientState.copy("TitleArenaSub"))
	ui.tourButton.Text = ClientState.copy("TitleTour")
	setText(ui.menuHeading, ClientState.copy("MenuTitle"))
	ui.freePlayButton.Text = ClientState.copy("MenuFreePlay")
	ui.menuTourButton.Text = ClientState.copy("TitleTour")
	ui.menuArenaButton.Text = ClientState.copy("MenuArena")
	setText(ui.tourHeading, ClientState.copy("TourTitle"))
	ui.backButton.Text = ClientState.copy("TourBack")
	setText(ui.recordsTitle, ClientState.copy("TourRecords"))
	buildCards(ui)
	buildTabs(ui)
	gui.Enabled = false

	ui.storyButton.Activated:Connect(chooseStory)
	ui.arenaButton.Activated:Connect(function()
		chooseArena(false)
	end)
	ui.tourButton.Activated:Connect(openTour)
	ui.freePlayButton.Activated:Connect(function()
		if _menuOpen then
			_menuOpen = false -- over free play: back to the track
		else
			ClientState.beginChapter(0)
		end
	end)
	local tourMenu = ui.tourMenuButton
	if tourMenu then
		tourMenu.Text = ClientState.copy("MenuTitle")
		tourMenu.Activated:Connect(function()
			_menuOpen = true
		end)
	else
		warnOnce(
			"tourMenu",
			"StoryClient: TitleGui.TourMenuButton is missing (no menu over free play)"
		)
	end
	ui.menuTourButton.Activated:Connect(openTour)
	ui.menuArenaButton.Activated:Connect(function()
		chooseArena(true)
	end)
	ui.backButton.Activated:Connect(function()
		_tourOpen = false
	end)
	for _, section in { Section.Story, Section.Economy, Section.Venue, Section.Data } do
		ClientState.on(section, function()
			_contentDirty = true -- the title's and the cards' words (Cheers and Fans move every beat)
		end)
	end
	for _, section in { Section.Story, Section.Track } do
		ClientState.on(section, function()
			_tourDirty = true -- a page's content: seen scenes, freed records, WATCH at the idle menu
		end)
	end
	ClientState.Message:Connect(function(id: string)
		if id == MESSAGE_TELEPORT_FAILED then
			_connecting = false
			_failed = true
		elseif id == MESSAGE_CHAPTER_CLEARED then
			local card = Content.MomentById[MOMENT_CARD]
			_menuHoldUntil = os.clock() + (if card then card.longSeconds else 0)
		end
	end)
	if coldOpenIndex() == 0 then
		warnOnce("cold", "StoryClient: no Content.Scenes row plays the Cold Open")
	end
end

function StoryClient.start()
	local ui = _ui
	if ui then
		refreshTitle(ui)
		refreshCards()
		applyState(ui, wantedState(os.clock()))
	end
end

-- Every frame: the Cold Open's request, the screen that should show, its words when they changed.
function StoryClient.onRender(_dt: number)
	local ui = _ui
	if ui == nil then
		return
	end
	local now = os.clock()
	stepColdOpen(now)
	local state = wantedState(now)
	local changed = state ~= _state
	if changed then
		local wasTour = _state == STATE_TOUR
		_state = state
		applyState(ui, state)
		if state == STATE_TOUR and not wasTour then
			buildTour(ui)
		end
		_contentDirty = true
	end
	if _contentDirty and state ~= STATE_HIDDEN then
		_contentDirty = false
		refreshTitle(ui)
		refreshCards()
	end
	if _tourDirty then
		_tourDirty = false
		if state == STATE_TOUR and not changed then
			buildTour(ui)
		end
	end
	refreshStatus(ui, state)
end

return StoryClient
