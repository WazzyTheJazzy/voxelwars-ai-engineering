=== REVIEW REPORT ===
Cycle: 15
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-015/luau-reviewer-client.md
Architecture: gamemaster/architecture.md
Task: TYPE B "M5 Open Sea", slice M5b Harbors and friends: CLIENT review (CrewController, CrewGui/VoyageCurtain/VoyageBeacon, the HudController changes, the VoyageBoard template's VoyagePrompt) and the Harbor-mode regression
Scope: MEDIUM — 1 script read in full (StarterGui.CrewGui.CrewController, 732 lines; the manifest's 733 counts the trailing newline) plus StarterGui.ShipHud.HudController read at every changed hunk and every consumer of the change (lines 355-410, 515-600, 1395-1620, 1740-1780, 1940-2022 to the last line, 2022; the rest byte-identical to mirror 14b by `git diff 8aab75b d10049b`); 3 GUI trees and the VoyageBoard template dumped property by property; 15 integration points checked; out of scope: the server matchmaking side (MatchmakingService, HarborRegistry, TeleportPort, FriendsPort) and the data/store side (PlayerData, Main's finishJoin, schema), which the two parallel reviewers own; I read only the server lines this client depends on
Completeness: every in-scope Source read to its last line (CrewController 1-732, its last line `onDataState()`; HudController tail 1940-2022, its last line `task.defer(startGuide, hud)`); Studio equals mirror 15a for CrewController (24638 bytes, djb2 3267653314), HudController (72558, 3099112855), Balance (34734, 2082330970) and Content (27936, 1630596950), recomputed in Edit with the mirror's own djb2
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Gate report on mirror 15a (gamemaster/reports/cycle-015/gate-prereview.json): 44 files, blocking 0, findings []. Nothing to judge. My own checks agree: R1 pairs each of the three client->server remotes with a literal `Remotes.<Name>:FireServer(` in CrewController (Source lines 360, 374, 471) and Harbor_FriendList has only an OnClientEvent (line 717); no loadstring in any script (E3); no purchase code anywhere (E1/R2).

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: The friend hint's timers sit around the live friends read, not the send
Location: StarterGui.CrewGui.CrewController:433-473   (mirror: StarterGui/CrewGui/CrewController.client.luau:433)
Expected: UI Brief "Two taps": "While a sent hint has no list yet, for at most Voyage.HintWaitSeconds, the friend tiles are Interactable false too, so a tap never races a list refresh"; Script Modifications CrewController step 3: the panel-open re-hint waits `RemoteCooldowns.Harbor_FriendHint + 1` s so the server's 30 s limit (stamped when the hint ARRIVES) never drops it; a missing friends entry shows no name, but a failed read should not blank names the client already had.   Actual: live only (the Studio path never yields): `_lastHintAt` is stamped before the `GetFriendsOnlineAsync` yield, and `_hintPendingUntil` is set only after it. So (a) during a slow read the current tiles stay tappable and a double tap can race the list that is about to arrive; (b) when an earlier read was slow and the later one fast, the next panel-open hint can land inside the server's 30 s window and be dropped in silence (one stale list); (c) a failed read (`pcall` false) replaces `_names` with an empty table, so the current tiles lose their names until a new list arrives.
Impact: small and safe: the server still decides every join (list version check, friendship re-check, atomic claim), so the worst case is one kind FriendHarborGone toast, one stale list for one more open, or blank names on the tiles after a failed friends read. No kid-safety or authority effect.
Fix: luau-scripter — replace `sendHint` with the block below (window before and after the read, the rate-limit stamp at the send, names kept on a failed read); the three remotes stay literal, no new top-level local.
Current code:
```lua
-- The hint (yields live): the ids of online friends in this place, at most Harbors.MaxHintIds.
-- Studio never calls a friends web API; its ids and names are DevFriendNames'.
local function sendHint()
	_lastHintAt = os.clock()
	local maxIds = Balance.Harbors.MaxHintIds
	local ids: { number } = {}
	local names: { [number]: string } = {}
	if RunService:IsStudio() then
		for _, row in devFriendRows() do
			if #ids >= maxIds then
				break
			end
			table.insert(ids, row.id)
			names[row.id] = row.name
		end
	else
		local ok, online = pcall(localPlayer.GetFriendsOnlineAsync, localPlayer, ONLINE_FRIENDS_MAX)
		if ok and type(online) == "table" then
			for _, entry in online do
				if #ids >= maxIds then
					break
				end
				if
					type(entry) == "table"
					and entry.PlaceId == game.PlaceId
					and isWhole(entry.VisitorId, 1, MAX_USER_ID)
				then
					table.insert(ids, entry.VisitorId)
					if type(entry.DisplayName) == "string" then
						names[entry.VisitorId] = entry.DisplayName
					end
				end
			end
		end
	end
	_names = names
	_hintPendingUntil = os.clock() + Balance.Voyage.HintWaitSeconds
	refreshTiles()
	Remotes.Harbor_FriendHint:FireServer(ids)
	task.delay(Balance.Voyage.HintWaitSeconds, refreshTiles)
end
```
Replacement code (complete function, paste as-is over lines 433-473):
```lua
-- The hint (yields live): the ids of online friends in this place, at most Harbors.MaxHintIds.
-- Studio never calls a friends web API; its ids and names are DevFriendNames'. The friend tiles
-- wait from the start (no tap races the refresh while the friends read runs) and again for at
-- most Voyage.HintWaitSeconds after the send. A failed live read keeps the names it had.
local function sendHint()
	_lastHintAt = os.clock()
	_hintPendingUntil = _lastHintAt + Balance.Voyage.HintWaitSeconds
	refreshTiles()
	task.delay(Balance.Voyage.HintWaitSeconds, refreshTiles)
	local maxIds = Balance.Harbors.MaxHintIds
	local ids: { number } = {}
	local names: { [number]: string } = {}
	local namesRead = true
	if RunService:IsStudio() then
		for _, row in devFriendRows() do
			if #ids >= maxIds then
				break
			end
			table.insert(ids, row.id)
			names[row.id] = row.name
		end
	else
		local ok, online = pcall(localPlayer.GetFriendsOnlineAsync, localPlayer, ONLINE_FRIENDS_MAX)
		if ok and type(online) == "table" then
			for _, entry in online do
				if #ids >= maxIds then
					break
				end
				if
					type(entry) == "table"
					and entry.PlaceId == game.PlaceId
					and isWhole(entry.VisitorId, 1, MAX_USER_ID)
				then
					table.insert(ids, entry.VisitorId)
					if type(entry.DisplayName) == "string" then
						names[entry.VisitorId] = entry.DisplayName
					end
				end
			end
		else
			namesRead = false
		end
	end
	if namesRead then
		_names = names
	end
	-- The server stamps its Harbor_FriendHint limit when the hint arrives, so the panel-open
	-- re-hint measures from the send, not from the start of a slow friends read.
	_lastHintAt = os.clock()
	_hintPendingUntil = _lastHintAt + Balance.Voyage.HintWaitSeconds
	refreshTiles()
	Remotes.Harbor_FriendHint:FireServer(ids)
	task.delay(Balance.Voyage.HintWaitSeconds, refreshTiles)
end
```
After pasting: `stylua --check` the file, loadstring-compile it (never call it), and re-grep `Remotes.Harbor_FriendHint:FireServer(` (one hit, still after the dark gate).

KID SAFETY:
- Paid grants: no purchases in place (0 hits for MarketplaceService, PromptProductPurchase, PurchaseFinished, ProcessReceipt in the 44-script mirror 15a, which equals Studio)
- ProcessReceipt count: 0, no products sold (M6 not built)
- PolicyService: not applicable, no paid random items and no trading; voyages and friend joins cost nothing
- Free text between players: none; TextBox count in the whole DataModel is 0 (Edit walk). The only player-facing names are friends' DisplayNames (live, from this client's own GetFriendsOnlineAsync entry) or the synthetic DevFriendNames (Studio); no username, server id, code or member list; no toast names a player (Messages 31-35 are "Bank your treasure first 🟡", "Bring your ship home first ⚓", "That harbor is full now ⚓", "Couldn't set sail. You're still here ⚓", "Voyages are paused: your progress isn't saving")
- Client-supplied amount/reward/position/outcome: none; Voyage_Request sends `Content.VoyageIndex[row.Id]` (an index), Harbor_Join sends `(index, listVersion)` into the server's own verified list, Harbor_FriendHint sends at most Harbors.MaxHintIds (20) friend ids that the server re-verifies with IsFriendsWithAsync; two taps before every send; no timer, odds, spin, countdown or pressure copy

VERIFIED CORRECT:
- Security (dark on live): CrewController's only statements before the gate are GetService calls and one string constant (lines 26-34); line 37-39 `if not game:IsLoaded() then game.Loaded:Wait() end`, line 40-42 `if ReplicatedStorage:GetAttribute(VOYAGES_LIVE_ATTRIBUTE) ~= true then return end` (missing attribute = dark). Everything with an effect comes after that top-level return: the Remotes table (50-57), the three FireServer calls (360, 374, 471), GetUserThumbnailAsync (324-330, also skipped when IsStudio or userId <= 0) and GetFriendsOnlineAsync (449, Studio never reaches it), every Connect (698, 714-728) and every write to CrewGui/VoyageCurtain/VoyageBeacon. No other script writes those three GUIs (mirror grep: HudController only reads CrewGui.Enabled). The three ship Enabled false in StarterGui (Edit dump). Main sets ReplicatedStorage.VoyagesLive at boot step 4b (Main 164-175) before anything yields, from MatchmakingRules.voyagesLive (Studio unless DevVoyagesDark; live only when Balance.Server.OpenSeaEnabled == true, which is `false` at Balance 513), and restores it if anything changes it.
- Security (HudController on a dark Harbor server): MatchmakingService.init returns at `if not _live then return end` (line 1042) before `mountBoard()` (1077), so no VoyageBoard tag ever exists on a dark client; the template sits only in ServerStorage.WorldTemplates (not replicated; Workspace holds no VoyageBoard in Edit). CrewGui.Enabled stays false, so `_shipwright.open` reduces to `shipwrightGui.Enabled` exactly, and the extra `onShipwrightEnabled()` call only reruns idempotent refreshers.
- Security (codes and privacy): the client never receives an access code: Harbor_FriendList carries `(version, {{userId, freeBerths}})` only, DevFriendNames is built from `{id, name}` only and written under `_isStudio` after the dark return (MatchmakingService 1047-1059). Harbor_FriendList is range-checked before drawing (477-507): version whole in `_listVersion + 1 .. 2^53`, entries a table counted with a cap (the 21st key refuses), keys exactly 1..n (a gap reads nil and refuses), each userId whole in 1..2^53, each freeBerths whole in 0..#World.HarborBerthOrder (= 4); any failure drops the whole payload. isWhole rejects NaN and ±inf (`n == n`, `n % 1 == 0`).
- Security (two taps, one send): only `Activated` counts; the first tap arms (ConfirmRing, "✓" + glyph, or "✓" in the tile's NameLabel), a second tap on the same button within Voyage.ConfirmSeconds (3) sends, any other tap re-arms, and the token timeout, a list redraw (tiles), a close and every send disarm. Each send runs `markSending()` then the literal FireServer then `closePanel()`. Tiles are Interactable false while full, while a send is in flight, and while a hinted list is pending; onTileActivated re-checks `_open`, `_sending`, `tile.Interactable` and `_tiles[index] == tile`.
- Scripter reading (h), judged CORRECT: the spec frees the one-send lock on "Handoff returns to nil or a toast arrives", but Voyage_Request and Harbor_Join refuse in silence on the rate limit, a bad index, FromMode, graduation, reach/`_openAt`, `_hand` and a missing `_verified`; without (h) Go and every tile would stay locked until some unrelated toast. (h) frees it only on a new open while Handoff is nil, and only the UI lock: every send still needs two taps and the server refuses a second voyage (`_hand[player]` is set in runVoyage line 404 before its first yield, and PlayerData.beginHandoff sets Handoff = "Sailing" at line 1355 before its save wait, so the Handoff-nil window after an accepted send is one network trip; during a real handoff the curtain, DisplayOrder 20 with an Active Backdrop, covers the panel). Game Master: record (h) in the architecture's CrewController block at the next revision.
- Scripter grep note, judged CORRECT: `[^%.%w]wait%(` hits `game.Loaded:Wait()` (CrewController Source line 38; script_grep prints 35 because it skips blank lines) because script_grep ignores case; it is an RBXScriptSignal:Wait mandated by the spec's step 1, the same pattern HudController already had (its guide start). No global wait/spawn/delay: every timer is task.delay/task.spawn (301, 323, 472, 568, 572, 617, 640). The step-2 grep list should read `[^%.%w:]wait%(` next time.
- Scripter #2 (plain styling), judged CORRECT and not a code issue: the tree is structurally per the Brief and all Scale; styling is the ui-designer's step 4b (with CrewGui.UIAnimations and its weak-keyed `wired` table).
- Data: the client writes no data and no attribute on the player; it only reads DataState, Handoff, VoyageOpen, Graduated, Carrying, AtHelm, AtCannon (player), ServerMode, VoyagesLive, DevFriendNames (ReplicatedStorage), CargoCount and InSafeZone (workspace.Ships.Ship_<UserId>); every name matches its server writer (PlayerData 98-99 and 972, MatchmakingService 48-50, CargoService 201, ShipController 113, ShipRegistry 411, CannonService 125, HelmService 216).
- Memory and lifecycle: CrewGui, VoyageCurtain and VoyageBeacon are ResetOnSpawn false, so CrewController runs once per session and its session-long connections are correct; no player-keyed table exists on the client. Tiles are destroyed on every redraw (their Activated connections go with them); `_hiddenPrompts` is cleared on every close; `_names` holds at most 20 entries; every task.delay closure is token-guarded (`_armToken`, `_openToken`, `_curtainToken`); the bob tween is cancelled and the glyph reset on every curtain change and on the CurtainMaxSeconds (50) timeout, which is above HandoffTimeoutSeconds (45), so the curtain always clears. Between the first Connect (698) and `crewGui.Enabled = false` (730) nothing yields, so no event can interleave with the wiring.
- Cross-system: the panel follows the ShipwrightController pattern line for line (open on the local PromptTriggered for "VoyagePrompt", ignored at helm or cannon; close if VoyageOpen is not true after Voyage.OpenConfirmSeconds and whenever it turns false; Close, Stay, AtHelm, AtCannon and CharacterRemoving close; the bug-#31 prompt hide/restore gives back exactly what it hid). The server side matches: onPromptTriggered sets VoyageOpen true after the rate limit, character and reach checks (MatchmakingService 811-828); closePanel sets it false (257-262). HudController's filter never re-enables a prompt it did not disable (applyFilter 1462-1472), so it cannot fight CrewController's hide. AfterTreasure: the template's VoyagePrompt carries `AfterTreasure = true`; on a Harbor server HudController's `_cargo.filtered` tracks it and `promptAllows` (575-580) hides it until TreasureComplete, re-filtered on the TreasureComplete edge (1753); the new `CARGO.VoyageBoardTag` scan (1965-1970) hides it as the atomic model streams in, PromptShown stays the fallback; on an OpenSea server mountBoard clears the attribute before `clone.Parent = cove` (853 before 865), so nothing filters it there. Remotes: the five names in the Remotes table exist as RemoteEvents in ReplicatedStorage.Remotes (11 RemoteEvents in all, Edit read; waitFor also asserts the class at run time). Content.Voyages (482-497) gives one row per FromMode and VoyageIndex (804); Balance keys Voyage.*, Harbors.MaxHintIds, RemoteCooldowns.Harbor_FriendHint (30), World.HarborBerthOrder (4 rows), Ui.MarkerBobScale and Ui.BuoyBobPeriodSeconds all exist. ShipwrightBeacon and ChartBeacon are BillboardGuis directly under StarterGui, as `beaconShown` expects.
- Conventions: `--!strict` line 1; task.* only; `Instance.new("Attachment")` with Parent last; typed locals and types (VoyageRow, Entry, NameRow); named constants for every non-tunable (ONLINE_FRIENDS_MAX 200 is the engine maximum, HINT_SLACK_SECONDS is the spec's "+ 1 s", MAX_USER_ID 2^53); tunables from Balance; loadstring compiles CrewController (never called).
- Harbor-mode regression (HudController): the diff against 8aab75b is exactly the spec's six changes (header line 39; `_shipwright` type and value with `crew`; `CARGO.VoyageBoardTag` after ChartBoardTag; the three-tag scan; the OR in onShipwrightEnabled; the CrewGui wiring inside the existing bottom task.spawn with `local crewFound` as a function local). Headroom re-proved in Edit: HudController with 33 `local _padN = nil` lines after line 1 compiles; with 34 it fails ("Out of local registers ... exceeded limit 200"), the spec's +33 -> +33. `_shipwright.open` has four readers (drop button 729, ActionButton 1570, ReturnButton 1829, GuideLayer 2007); with CrewGui closed each sees the old value, so the M1 tutorial and guide, M2 fight, M3 Shipwright, M4 cargo/bank, Charts and M5a cannon-zone paths are unchanged. While CrewGui is open, ActionButton, ReturnButton, GuideLayer and (as under the Shipwright) the DropButton hide. No other client script changed (the diff stat lists only CrewController and HudController under StarterGui/StarterPlayer).
- UI instances: CrewGui (ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 5), VoyageCurtain (ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 20; Backdrop #1E3A5F Active true; ShipGlyph RelativeYY TextSize 64; WaveGlyph TextSize 40) and VoyageBeacon (BillboardGui, AlwaysOnTop, 56x56 offset, LightInfluence 0, Enabled false; Glyph TextScaled false, TextSize 48) match the Brief; every GuiObject position and size is Scale with Offset 0 (the beacon's pixel size is the Brief's); tile layers are ordered by ZIndex (content 2, Dim 4, ConfirmRing 5); Dim and ConfirmRing are Active false. Touch targets by arithmetic at a 568x320 phone: CloseButton 54 x 44 px, GoButton and StayButton 134 x 79 px, a friend tile 60 x 79 px (a quarter of the window whatever n, since tile Scale is 1/max(4, n) of a canvas n/4 wide); all at or above 44 px. VoyageBoard template: Model, Atomic, pivot (21, 4, 252), LookVector (0, 0, -1); Board tags VoyageBoard and Interactable, InteractKind "Voyage", CanCollide false, CanQuery true; VoyageGui Front, PixelsPerStud 50, LightInfluence 0, VoyageLabel "⛵"; VoyagePrompt ActionText "⛵ Voyage", ObjectText "", E, HoldDuration 0, MaxActivationDistance 8, RequiresLineOfSight false, attribute AfterTreasure true, no OwnerOnly; Frame union CanCollide true, CanTouch false. Glyphs 🌊 👥 👤 passed the step-0e capture (gamemaster-step0.md line 22); ⛵ 🏠 ⚓ 🧰 💾❌ ✓ are recorded as rendering.
- Not confirmed (runtime; for the Game Master's sessions D, V, R, B and the ui-designer):
  - Session D: the UI read shows crew=false curtain=false beacon=false and the client's friendCalls stay 0 on a DevVoyagesDark server (static reading says so).
  - Session V: an ungraduated kid next to the board sees no VoyagePrompt before TreasureComplete and sees it after; the first Go tap only arms, the second sends once (voyages=1); ActionButton, ReturnButton and GuideLayer hide while the panel is open and return on close.
  - Session R: a route-on-join handoff raises VoyageCurtain before DataState is Ready, and it clears on Handoff nil.
  - A friends list of 5 or more (DevFriendsJson with 6 friends): the row scrolls horizontally to Friend5 and Friend6 and a drag never arms a tile. FriendsList is the place's first ScrollingFrame and ships with Active false, and its 6 px horizontal bar may cover the bottom of the Berths text; the ui-designer checks both.
  - Live-only paths (GetFriendsOnlineAsync names, GetUserThumbnailAsync headshots) cannot run in Studio; they wait for M5g on the Private stage.

WAITING ON AIDEN:
- None

FIX ORDER: #1 at the scripter's next touch of CrewController (LOW; it does not block this cycle)

VERDICT: PASS
