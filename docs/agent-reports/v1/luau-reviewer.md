=== REVIEW REPORT ===
Cycle: voxelwars v1 (one-shot game, first review)
Studio: 0024ab07-4008-44ca-a220-45f76f21806c (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer.md
Architecture: inline (the building session's own summary; treated as claims, no architecture.md exists)
Task: full first review of VoxelWars v1: remote authority, exploits, match lifecycle, StatsService saves, kid safety, untested two-player paths; judge 6 blocking + 31 F1 gate findings.
Scope: FULL — 27 live scripts read in full (5,422 lines) from the mirror (manifest complete, 41/41, hash-checked; Studio spot-confirmed with script_read on Hud and MurderMystery, identical), 31 integration points checked (every remote both directions, every mode hook against MatchService/VoxelService/CombatService/ShopService, every PlayerRemoving handler); out of scope: ServerStorage.Archive_BedWarsV1 (14 scripts, disabled archive; gate findings judged, code not reviewed), visuals/layout (ui-designer).
Completeness: every in-scope script read to its last line, counts matched the manifest
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 37 received (6 blocking)
- R1 ServerStorage/Archive_BedWarsV1/ServerScriptService/Systems/CombatServer.luau:189 — FALSE POSITIVE: unreachable. The module lives in ServerStorage (never executes), nothing live requires it (no live reference to Archive_BedWarsV1 in the mirror), and its remote "CombatEvent" no longer exists at runtime: ReplicatedStorage/Shared/Net.luau:51-54 destroys any old ReplicatedStorage.Remotes and creates only the 14 v2 names; GATE-CLEAN: convert the archive's scripts to StringValues in place (move to a non-script container) → issue #9
- R1 ServerStorage/Archive_BedWarsV1/ServerScriptService/Systems/GameManager.luau:765 — FALSE POSITIVE: same reason ("StateChangeEvent" never created by Net.luau:57-61); GATE-CLEAN: same change → issue #9
- R1 ServerStorage/Archive_BedWarsV1/ServerScriptService/Systems/ShopServer.luau:263 — FALSE POSITIVE: same reason ("ShopPurchaseEvent"); GATE-CLEAN: same change → issue #9
- R1 ServerStorage/Archive_BedWarsV1/ServerScriptService/Systems/VoxelServer.luau:436 — FALSE POSITIVE: same reason ("BlockEvent"); GATE-CLEAN: same change → issue #9
- L1 ServerScriptService/Server/Modes/MurderMystery.luau:130 — FIX → issue #7 (behaviour is correct; the duplicated "Detective" branch is a real lint error and blocks the gate)
- L1 StarterPlayer/StarterPlayerScripts/Controllers/Hud.luau:193 — FALSE POSITIVE: no runtime defect; Selene infers arity from the placeholder `function() end` at Hud.luau:21, but the variable is typed `(boolean) -> ()` and Hud.Init replaces it at Hud.luau:551 before refreshModal can run; GATE-CLEAN: give the placeholder its parameter → issue #8
- F1 ×19 live files (project-wide) — FIX → issue #16
- F1 ×12 archive files (project-wide) — FALSE POSITIVE: archive text, not maintained; they leave the mirror with the GATE-CLEAN in issue #9

Archive decision (asked): move to a non-script container, do not leave. Leaving it fails mirror-gate on every run (4 blocking R1s that no code change can clear, because the gate has no exclude list in foreman.json or remote-audit.mjs), and its ClientMain LocalScript and Main Script are Enabled=true (manifest), so one drag back into StarterPlayerScripts or ServerScriptService would boot the old game beside the new one. Converting each script to a StringValue in the same spot keeps every byte, the archived GUI and RemoteEvents and the folder layout for Aiden, and the git history of src-mirror keeps the 14 files too.

ISSUES: 19 (CRITICAL 0, HIGH 9, MEDIUM 6, LOW 4)

#1 [HIGH]: Queue remote has no rate limit and every Join/Leave broadcasts to every player
Location: ServerScriptService.Server.Services.QueueService:74-91, 146-176   (mirror: ServerScriptService/Server/Services/QueueService.luau:146)
Expected: rate limit at every handler entry; a client call costs the server O(1).   Actual: no limit at all; each Join or Leave runs QueueService.Broadcast(), which builds a snapshot (CountPlaying walks every match) and fires the Lobby remote to every player.
Impact: one exploiter alternating Join BedWars / Join SkyWars at hundreds of calls per second makes the server fire hundreds x N remote events per second: lag or disconnects for the whole server.
Fix: luau-scripter — add a per-player 0.25 s gate to the handler, replace the immediate Broadcast in Join/Leave with a dirty flag the existing 0.25 s loop flushes, and clear the per-player entry in PlayerRemoving.
Current code:
```lua
function QueueService.Join(player: Player, modeId: string)
	local mode = modeById[modeId]
	if not mode or MatchService.GetMatch(player) then
		return
	end
	removeFromQueue(player)
	playerQueue[player] = modeId
	table.insert(queues[modeId].Players, player)
	noticeRemote:FireClient(player, "Joined the " .. mode.DisplayName .. " queue.")
	QueueService.Broadcast()
end

function QueueService.Leave(player: Player)
	if playerQueue[player] then
		removeFromQueue(player)
		QueueService.Broadcast()
	end
end
```
and
```lua
	Net.Get("Queue").OnServerEvent:Connect(function(player: Player, action: any, modeId: any)
		if action == "Join" and type(modeId) == "string" then
			QueueService.Join(player, modeId)
		elseif action == "Leave" then
			QueueService.Leave(player)
		elseif action == "LeaveMatch" then
			if MatchService.GetMatch(player) then
				MatchService.LeaveMatch(player)
			end
		elseif action == "Refresh" then
			lobbyRemote:FireClient(player, snapshotFor(player))
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		removeFromQueue(player)
	end)

	task.spawn(function()
		local lastBroadcast = 0
		while true do
			task.wait(0.25)
			local changed = update()
			local now = os.clock()
			-- Countdown numbers tick every second; otherwise refresh slowly.
			if changed or now - lastBroadcast >= 1 then
				lastBroadcast = now
				QueueService.Broadcast()
			end
		end
	end)
```
Replacement code (complete blocks, paste as-is; add the three locals directly under `local noticeRemote = Net.Get("Notice")`):
```lua
local QUEUE_ACTION_GAP = 0.25 -- seconds between Queue remote calls per player
local lastQueueAction: { [Player]: number } = {}
local dirty = false -- set by Join/Leave; the update loop broadcasts once
```
```lua
function QueueService.Join(player: Player, modeId: string)
	local mode = modeById[modeId]
	if not mode or MatchService.GetMatch(player) then
		return
	end
	removeFromQueue(player)
	playerQueue[player] = modeId
	table.insert(queues[modeId].Players, player)
	noticeRemote:FireClient(player, "Joined the " .. mode.DisplayName .. " queue.")
	dirty = true
end

function QueueService.Leave(player: Player)
	if playerQueue[player] then
		removeFromQueue(player)
		dirty = true
	end
end
```
```lua
	Net.Get("Queue").OnServerEvent:Connect(function(player: Player, action: unknown, modeId: unknown)
		local now = os.clock()
		if now - (lastQueueAction[player] or -math.huge) < QUEUE_ACTION_GAP then
			return
		end
		lastQueueAction[player] = now
		if action == "Join" and type(modeId) == "string" and #modeId <= 32 then
			QueueService.Join(player, modeId)
		elseif action == "Leave" then
			QueueService.Leave(player)
		elseif action == "LeaveMatch" then
			if MatchService.GetMatch(player) then
				MatchService.LeaveMatch(player)
			end
		elseif action == "Refresh" then
			lobbyRemote:FireClient(player, snapshotFor(player))
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		removeFromQueue(player)
		lastQueueAction[player] = nil
		dirty = true
	end)

	task.spawn(function()
		local lastBroadcast = 0
		while true do
			task.wait(0.25)
			local changed = update()
			local now = os.clock()
			-- Countdown numbers tick every second; otherwise refresh slowly.
			if changed or dirty or now - lastBroadcast >= 1 then
				dirty = false
				lastBroadcast = now
				QueueService.Broadcast()
			end
		end
	end)
```

#2 [HIGH]: SelectSlot has no rate limit and rebuilds a replicated part on every call
Location: ServerScriptService.Server.Services.InventoryService:18-33, 231-244   (mirror: ServerScriptService/Server/Services/InventoryService.luau:231)
Expected: a client-fired remote costs O(1) and is throttled.   Actual: every slot change calls updateHeld, which destroys and creates a Part plus a Weld under the character; nothing limits the call rate.
Impact: an exploiter alternating slots 1/2 thousands of times per second creates thousands of parts per second that replicate to every client: server and client lag for everyone. A plain drop-based limiter would desync the hotbar when a player scrolls fast, so the selection stays instant and only the visual rebuild is coalesced.
Fix: luau-scripter — keep `inv.Selected` instant, coalesce the held-item rebuild to at most one per 0.1 s per player.
Current code:
```lua
type Inventory = { Slots: { [number]: Slot? }, Selected: number, SyncQueued: boolean }
```
```lua
	Net.Get("SelectSlot").OnServerEvent:Connect(function(player: Player, slot: any)
		if typeof(slot) ~= "number" or slot ~= slot then
			return
		end
		slot = math.floor(slot)
		if slot < 1 or slot > SLOT_COUNT then
			return
		end
		local inv = get(player)
		if inv.Selected ~= slot then
			inv.Selected = slot
			updateHeld(player)
		end
	end)
```
Replacement code (the type, the `get` function is replaced in issue #3, the helper goes directly after `updateHeld`, the handler replaces the old one):
```lua
type Inventory = { Slots: { [number]: Slot? }, Selected: number, SyncQueued: boolean, HeldQueued: boolean }
```
```lua
local HELD_REFRESH_DELAY = 0.1 -- seconds; coalesces held-item rebuilds while the slot changes quickly

local function queueHeld(player: Player, inv: Inventory)
	if inv.HeldQueued then
		return
	end
	inv.HeldQueued = true
	task.delay(HELD_REFRESH_DELAY, function()
		inv.HeldQueued = false
		if player.Parent == Players then
			updateHeld(player)
		end
	end)
end
```
```lua
	Net.Get("SelectSlot").OnServerEvent:Connect(function(player: Player, slot: unknown)
		if typeof(slot) ~= "number" or slot ~= slot then
			return
		end
		local index = math.floor(slot)
		if index < 1 or index > SLOT_COUNT then
			return
		end
		local inv = get(player)
		if inv.Selected ~= index then
			inv.Selected = index -- combat, placing and eating read this immediately
			queueHeld(player, inv)
		end
	end)
```

#3 [HIGH]: A player who quits mid-match is sent to the lobby while leaving, re-creating per-player entries after their cleanup
Location: ServerScriptService.Server.Services.MatchService:72-83, 489-512, 579-583; ServerScriptService.Server.Services.InventoryService:26-33, 246-248   (mirror: ServerScriptService/Server/Services/MatchService.luau:509)
Expected: PlayerRemoving clears every player-keyed table and nothing re-adds the player afterwards.   Actual: MatchService's PlayerRemoving calls LeaveMatch, which checks `player.Parent == Players` (still true during PlayerRemoving) and task.spawns LobbyService.SendToLobby on the departing player: InventoryService.Clear → get() re-creates `inventories[player]`, CharacterService.Spawn re-creates `spawnTokens[player]` and calls LoadCharacter on a player being removed. Whatever order the three PlayerRemoving connections fire in, InventoryService's (connected before MatchService's) or CharacterService's (connected after) cleanup has already run for one of those tables, so an entry that holds the Player object is left behind.
Impact: every mid-match quit leaks a Player object plus its inventory table for the server's lifetime, and logs a LoadCharacter error; over a long-running server with many quits, memory grows.
Fix: luau-scripter — give LeaveMatch a `leavingGame` flag that skips the lobby return and attribute writes, pass true from PlayerRemoving, record voluntary quits (used by #11), and make InventoryService.get stop storing entries for departed players.
Current code (MatchService):
```lua
local function newPlayerState()
	return {
		Team = nil :: string?,
		Alive = false,
		Eliminated = false,
		InMatch = true,
		Kills = 0,
		FinalKills = 0,
		Deaths = 0,
		Data = {} :: { [string]: any },
	}
end
```
```lua
-- Removes a player from their match and sends them to the lobby.
function MatchService.LeaveMatch(player: Player)
	local match = playerMatch[player]
	if not match then
		return
	end
	local ps = match.PlayerStates[player]
	playerMatch[player] = nil
	player:SetAttribute("Mode", nil)
	player:SetAttribute("TeamColor", nil)
	if ps and ps.InMatch then
		ps.InMatch = false
		ps.Alive = false
		if match.State == "Playing" and not ps.Eliminated then
			ps.Eliminated = true
			if match.Mode.OnLeave then
				match.Mode.OnLeave(match, player)
			end
			match:CheckWin()
		end
	end
	if player.Parent == Players and sendToLobby then
		task.spawn(sendToLobby, player)
	end
end
```
```lua
	Players.PlayerRemoving:Connect(function(player)
		if playerMatch[player] then
			MatchService.LeaveMatch(player)
		end
	end)
```
Replacement code (MatchService, three blocks):
```lua
local function newPlayerState()
	return {
		Team = nil :: string?,
		Alive = false,
		Eliminated = false,
		InMatch = true,
		Quit = false, -- left before being eliminated or before the end: no win credit
		Kills = 0,
		FinalKills = 0,
		Deaths = 0,
		Data = {} :: { [string]: any },
	}
end
```
```lua
--[[
	Removes a player from their match. From the lobby button or after an
	elimination the player is sent back to the lobby. `leavingGame` is true
	from PlayerRemoving: the player is being destroyed, so nothing may respawn
	them or write per-player state for them again.
]]
function MatchService.LeaveMatch(player: Player, leavingGame: boolean?)
	local match = playerMatch[player]
	if not match then
		return
	end
	local ps = match.PlayerStates[player]
	playerMatch[player] = nil
	if not leavingGame then
		player:SetAttribute("Mode", nil)
		player:SetAttribute("TeamColor", nil)
	end
	if ps and ps.InMatch then
		ps.InMatch = false
		ps.Alive = false
		if match.State ~= "Ended" and match.State ~= "Closed" and not ps.Eliminated then
			ps.Quit = true
		end
		if match.State == "Playing" and not ps.Eliminated then
			ps.Eliminated = true
			if match.Mode.OnLeave then
				match.Mode.OnLeave(match, player)
			end
			match:CheckWin()
		end
	end
	if not leavingGame and player.Parent == Players and sendToLobby then
		task.spawn(sendToLobby, player)
	end
end
```
```lua
	Players.PlayerRemoving:Connect(function(player)
		if playerMatch[player] then
			MatchService.LeaveMatch(player, true)
		end
	end)
```
Current code (InventoryService):
```lua
local function get(player: Player): Inventory
	local inv = inventories[player]
	if not inv then
		inv = { Slots = {}, Selected = 1, SyncQueued = false }
		inventories[player] = inv
	end
	return inv
end
```
```lua
	Players.PlayerRemoving:Connect(function(player)
		inventories[player] = nil
	end)
```
Replacement code (InventoryService; `departed` goes directly under `local inventories ...`):
```lua
-- Players whose PlayerRemoving already ran. Weak keys, so this never holds a Player.
local departed: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function get(player: Player): Inventory
	local inv = inventories[player]
	if not inv then
		inv = { Slots = {}, Selected = 1, SyncQueued = false, HeldQueued = false }
		if not departed[player] then
			inventories[player] = inv -- a late call for a departed player gets a throwaway table
		end
	end
	return inv
end
```
```lua
	Players.PlayerRemoving:Connect(function(player)
		departed[player] = true
		inventories[player] = nil
	end)
```

#4 [HIGH]: One error in a mode's OnTimeout stops every match's ticks and timers on the server
Location: ServerScriptService.Server.Services.MatchService:586-611   (mirror: ServerScriptService/Server/Services/MatchService.luau:601)
Expected: one controller's failure never stops the others; a timed-out match always closes.   Actual: Tick is wrapped in pcall, but OnTimeout and the fallback match:End are called bare inside the single `while true` thread; one error ends that thread for good.
Impact: after one bad timeout, no match on that server ever ticks again: Bed Wars generators stop, TNT Run floors stop falling, Sky Wars cages never open, and no match times out, so arenas and players stay stuck until the server dies.
Fix: luau-scripter — pcall the timeout path separately from Tick, try it once, and schedule Close if it fails.
Current code:
```lua
	-- Mode ticks and timers (10 Hz)
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(0.1)
			local now = os.clock()
			local dt = now - last
			last = now
			for _, match in matches do
				if match.State == "Playing" then
					if match.Mode.Tick then
						local ok, err = pcall(match.Mode.Tick, match, dt)
						if not ok then
							warn("[Match] tick error", match.Mode.Id, err)
						end
					end
					if match.State == "Playing" and match.EndsAt and now >= match.EndsAt then
						if match.Mode.OnTimeout then
							match.Mode.OnTimeout(match)
						else
							match:End({}, "Time's up!")
						end
					end
				end
			end
		end
	end)
```
Replacement code:
```lua
	-- Mode ticks and timers (10 Hz). Every mode call is protected: one broken
	-- match must never stop the others.
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(0.1)
			local now = os.clock()
			local dt = now - last
			last = now
			for _, match in matches do
				if match.State == "Playing" then
					if match.Mode.Tick then
						local ok, err = pcall(match.Mode.Tick, match, dt)
						if not ok then
							warn("[Match] tick error", match.Mode.Id, err)
						end
					end
					if match.State == "Playing" and match.EndsAt and now >= match.EndsAt then
						match.EndsAt = nil -- one attempt; TimeLeft() reads 0 from here on
						local ok, err = pcall(function()
							if match.Mode.OnTimeout then
								match.Mode.OnTimeout(match)
							else
								match:End({}, "Time's up!")
							end
						end)
						if not ok then
							warn("[Match] timeout error", match.Mode.Id, err)
							task.delay(Config.EndScreenTime, MatchService.Close, match)
						end
					end
				end
			end
		end
	end)
```

#5 [HIGH]: StatsService saves with one SetAsync, no retry, and last-writer-wins across servers
Location: ServerScriptService.Server.Services.StatsService:1-105   (mirror: ServerScriptService/Server/Services/StatsService.luau:64)
Expected: every DataStore call in pcall with retry; UpdateAsync where another server can write; a schema version on the saved record; no player-keyed entry left after leave.   Actual: GetAsync and SetAsync each get one pcall and no retry, so one throttle or blip drops a whole session's stats; SetAsync overwrites, so a fast rejoin (server B loads before server A's leave-save lands, then B saves) erases A's session; no SCHEMA_VERSION (foreman.json has no dataSchemaFile yet); a player who leaves while GetAsync yields gets `loaded[player]` written after PlayerRemoving cleared it (leak); BindToClose saves one by one and does not wait for saves already started by PlayerRemoving at shutdown.
Impact: lost Wins/Kills for real players; no money is involved, but this is the game's only persistent data.
Fix: luau-scripter — replace the whole Source with the delta-based module below (session gains are added with UpdateAsync, so loads can fail without blocking saves and two servers never overwrite each other); then the Game Master names this module as `dataSchemaFile` in T-Interactive/games/voxelwars/foreman.json.
Current code (the save path; the whole module is replaced):
```lua
	pcall(function()
		(store :: DataStore):SetAsync(key(player), data)
	end)
```
Replacement code (whole Source of ServerScriptService.Server.Services.StatsService):
```lua
--!strict
--[[
	StatsService
	============
	Lifetime Wins/Kills on the player list, saved to a DataStore. Saves add
	this session's gains with UpdateAsync, so a fast rejoin on another server
	never overwrites stats, and a failed load never blocks a save. Saving does
	nothing when Studio API access is disabled.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local SCHEMA_VERSION = 1 -- saved record: { Wins: number, Kills: number, SchemaVersion: number }
local STATS = { "Wins", "Kills" }
local RETRY_ATTEMPTS = 3
local RETRY_BASE_SECONDS = 1
local SHUTDOWN_WAIT_SECONDS = 25

type Session = { Pending: { [string]: number } }

local StatsService = {}
StatsService.SCHEMA_VERSION = SCHEMA_VERSION

local store: DataStore? = nil
local sessions: { [Player]: Session } = {}
local inFlight = 0

local function key(player: Player): string
	return "p_" .. player.UserId
end

local function withRetry(label: string, attempt: () -> (boolean, any)): (boolean, any)
	for tryIndex = 1, RETRY_ATTEMPTS do
		local ok, result = attempt()
		if ok then
			return true, result
		end
		warn(`[Stats] {label} try {tryIndex} failed: {result}`)
		if tryIndex < RETRY_ATTEMPTS then
			task.wait(RETRY_BASE_SECONDS * 2 ^ (tryIndex - 1))
		end
	end
	return false, nil
end

local function onPlayerAdded(player: Player)
	if sessions[player] then
		return
	end
	local session: Session = { Pending = {} }
	sessions[player] = session

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	for _, name in STATS do
		local value = Instance.new("IntValue")
		value.Name = name
		value.Parent = leaderstats
	end
	leaderstats.Parent = player

	local s = store
	if not s then
		return
	end
	local ok, data = withRetry("load " .. player.UserId, function()
		return pcall(s.GetAsync, s, key(player))
	end)
	if sessions[player] ~= session then
		return -- left while loading
	end
	if ok and type(data) == "table" then
		for _, name in STATS do
			local v = leaderstats:FindFirstChild(name)
			local saved = data[name]
			if v and v:IsA("IntValue") and type(saved) == "number" and saved == saved and math.abs(saved) ~= math.huge then
				v.Value += saved
			end
		end
	end
end

local function save(player: Player, session: Session)
	local s = store
	if not s or next(session.Pending) == nil then
		return
	end
	inFlight += 1
	local applying = table.clone(session.Pending)
	local ok = withRetry("save " .. player.UserId, function()
		return pcall(s.UpdateAsync, s, key(player), function(old: any)
			local data = if type(old) == "table" then old else {}
			for name, amount in applying do
				local current = data[name]
				data[name] = (if type(current) == "number" and current == current then current else 0) + amount
			end
			data.SchemaVersion = SCHEMA_VERSION
			return data
		end)
	end)
	if ok then
		for name, amount in applying do
			local left = (session.Pending[name] or 0) - amount
			session.Pending[name] = if left ~= 0 then left else nil
		end
	end
	inFlight -= 1
end

function StatsService.Add(player: Player, stat: string, amount: number)
	if amount ~= amount or math.abs(amount) == math.huge or not table.find(STATS, stat) then
		return
	end
	local session = sessions[player]
	local leaderstats = player:FindFirstChild("leaderstats")
	local v = leaderstats and leaderstats:FindFirstChild(stat)
	if not session or not v or not v:IsA("IntValue") then
		return
	end
	v.Value += amount
	session.Pending[stat] = (session.Pending[stat] or 0) + amount
end

function StatsService.Get(player: Player, stat: string): number
	local leaderstats = player:FindFirstChild("leaderstats")
	local v = leaderstats and leaderstats:FindFirstChild(stat)
	return if v and v:IsA("IntValue") then v.Value else 0
end

function StatsService.Init()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.DataStoreName)
	end)
	if ok then
		store = result
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		local session = sessions[player]
		sessions[player] = nil
		if session then
			save(player, session)
		end
	end)
	game:BindToClose(function()
		for player, session in sessions do
			sessions[player] = nil
			task.spawn(save, player, session)
		end
		local deadline = os.clock() + SHUTDOWN_WAIT_SECONDS
		while inFlight > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return StatsService
```

#6 [HIGH]: Block break and place have no line-of-sight check, so a bed can be broken through its defence
Location: ServerScriptService.Server.Services.VoxelService:230-237 (insert after), 259-262, 292-295   (mirror: ServerScriptService/Server/Services/VoxelService.luau:293)
Expected: the server proves the player could reach the block, not only that it is within 18 studs.   Actual: handleBreak and handlePlace check distance from the head only. An exploiter can send BreakStart/Break for the enemy bed's key from anywhere within 18 studs, straight through wool, end stone or obsidian walls, and place blocks behind walls.
Impact: Bed Wars' core loop (defend the bed with layers) is bypassable with a trivial remote call; one exploiter breaks every bed.
Fix: luau-scripter — add canSee (rays from the head to the six face centres, against the arena's block folder only; any ray whose first hit is the block passes) and call it in both handlers.
Current code (handlePlace):
```lua
	local head = headPosition(player)
	if not head or (head - Grid.Center(target)).Magnitude > Config.BlockReach + B then
		return
	end
```
Current code (handleBreak):
```lua
	local head = headPosition(player)
	if not head or (head - record.Part.Position).Magnitude > Config.BlockReach + B then
		return
	end
```
Replacement code (helper directly after `inBounds`):
```lua
local FACE_NORMALS = {
	Vector3.xAxis, -Vector3.xAxis,
	Vector3.yAxis, -Vector3.yAxis,
	Vector3.zAxis, -Vector3.zAxis,
}

-- True when some face of `part` is visible from `head` through the arena's
-- blocks (players and props never block the view).
local function canSee(arena: any, head: Vector3, part: BasePart): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena.BlockFolder }
	for _, normal in FACE_NORMALS do
		local face = part.Position + normal * (B * 0.49)
		local result = workspace:Raycast(head, (face - head) * 1.02, params)
		if result and result.Instance == part then
			return true
		end
	end
	return false
end
```
Replacement code (handlePlace):
```lua
	local head = headPosition(player)
	if not head or (head - Grid.Center(target)).Magnitude > Config.BlockReach + B then
		return
	end
	if not canSee(match.Arena, head, clicked.Part) then
		return
	end
```
Replacement code (handleBreak):
```lua
	local head = headPosition(player)
	if not head or (head - record.Part.Position).Magnitude > Config.BlockReach + B then
		return
	end
	if not canSee(match.Arena, head, record.Part) then
		return
	end
```
Verification note: playtest bridging (hold right-click off an island edge) and breaking a floor block 4 blocks away must still work; breaking a bed behind a full wool shell must fail.

#7 [HIGH]: Selene L1 if_same_then_else in Murder Mystery role assignment
Location: ServerScriptService.Server.Modes.MurderMystery:123-134   (mirror: ServerScriptService/Server/Modes/MurderMystery.luau:130)
Expected: gate-clean.   Actual: the `#list == 1` and `i == 2` branches are identical ("Detective"); behaviour is right, but the gate blocks.
Impact: mirror-gate FAIL; nothing reaches the stage.
Fix: luau-scripter — merge the two Detective branches.
Current code:
```lua
	for i, p in list do
		local r = "Innocent"
		if #list == 1 then
			r = "Detective" -- solo Studio test: you get the bow to try it out
		elseif i == 1 then
			r = "Murderer"
		elseif i == 2 then
			r = "Detective"
		end
		match:GetState(p).Data.Role = r
		match:GetState(p).Data.Gold = 0
	end
```
Replacement code:
```lua
	for i, p in list do
		-- One murderer and one detective; a solo Studio test gets the detective (bow).
		local r = "Innocent"
		if i == 1 and #list > 1 then
			r = "Murderer"
		elseif i <= 2 then
			r = "Detective"
		end
		match:GetState(p).Data.Role = r
		match:GetState(p).Data.Gold = 0
	end
```

#8 [HIGH]: GATE-CLEAN for the Hud L1 false positive (mismatched_arg_count)
Location: StarterPlayer.StarterPlayerScripts.Controllers.Hud:21   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/Hud.luau:193)
Expected: gate-clean.   Actual: the placeholder takes no parameter, so Selene reports the call at line 193 as an arity error.
Impact: mirror-gate FAIL until changed; no runtime effect.
Fix: luau-scripter — give the placeholder its typed parameter: replace `local onModal: (boolean) -> () = function() end` with `local onModal: (boolean) -> () = function(_modalOpen: boolean) end`.

#9 [HIGH]: GATE-CLEAN for the four archive R1 false positives: archive scripts become StringValues
Location: ServerStorage.Archive_BedWarsV1 (14 LuaSourceContainers)   (mirror: ServerStorage/Archive_BedWarsV1/ServerScriptService/Systems/*.luau:189/263/436/765)
Expected: the archive keeps its content but is not script code the gate scans.   Actual: 14 live LuaSourceContainers (two of them Enabled=true runnable Scripts) that fail remote-audit on every run.
Impact: mirror-gate can never pass while they exist; a misplaced drag would run the old game.
Fix: luau-scripter (or the Game Master; it is a container change, not game code) — run this chunk once with execute_luau, datamodel_type Edit, then re-mirror with --prune; the 14 archive files leave src-mirror and git history keeps them.
Replacement code (execute_luau chunk, paste as-is):
```lua
-- Archive_BedWarsV1: replace every script with a StringValue of the same name
-- in the same parent (Value = Source, attribute ArchivedClassName). Everything
-- else in the archive (GUI, RemoteEvents, folders) stays where it is.
local archive = game:GetService("ServerStorage"):FindFirstChild("Archive_BedWarsV1")
if not archive then
	return "MISSING: ServerStorage.Archive_BedWarsV1"
end
local function depth(inst: Instance): number
	local n, cur = 0, inst
	while cur and cur ~= archive do
		n += 1
		cur = cur.Parent
	end
	return n
end
local scripts: { LuaSourceContainer } = {}
for _, d in archive:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		table.insert(scripts, d)
	end
end
table.sort(scripts, function(a, b)
	return depth(a) > depth(b) -- deepest first, so nested scripts move before their parent goes
end)
local converted = 0
for _, s in scripts do
	local source = (s :: any).Source :: string
	local value = Instance.new("StringValue")
	value.Name = s.Name
	value.Value = source
	value:SetAttribute("ArchivedClassName", s.ClassName)
	if value.Value ~= source then
		value:Destroy()
		return "ABORT: " .. s:GetFullName() .. " did not fit in a StringValue; converted " .. converted
	end
	for _, child in s:GetChildren() do
		child.Parent = value
	end
	value.Parent = s.Parent
	s:Destroy()
	converted += 1
end
archive:SetAttribute("Note", "VoxelWars v1 archive stored as text; restore a script by copying a StringValue's Value into a new instance of its ArchivedClassName.")
return "converted " .. converted .. " scripts"
```
Verification: the chunk must return "converted 14 scripts"; then `game.ServerStorage.Archive_BedWarsV1` has 0 LuaSourceContainer descendants and 14 StringValues.

#10 [MEDIUM]: Melee hits pass through walls
Location: ServerScriptService.Server.Services.CombatService:116-119   (mirror: ServerScriptService/Server/Services/CombatService.luau:117)
Expected: the server confirms a clear swing.   Actual: only root-to-root distance (15 studs) is checked; an exploiter hits players behind a block wall.
Impact: unfair kills through bed defences and Sky Wars bridges; bounded by 15 studs and the 0.45 s invulnerability.
Fix: luau-scripter — add hasClearSwing (head-to-head or root-to-root ray clear of arena blocks) and require it.
Current code:
```lua
	local ra, rv = getRoot(attacker), getRoot(victim)
	if not ra or not rv or (ra.Position - rv.Position).Magnitude > Config.AttackReach + 3 then
		return
	end
```
Replacement code (helper directly after canDamage; block replaces the lines above):
```lua
-- True when arena blocks do not fully separate the two players.
local function hasClearSwing(match: any, attacker: Player, victim: Player): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { match.Arena.BlockFolder }
	for _, partName in { "Head", "HumanoidRootPart" } do
		local a = attacker.Character and attacker.Character:FindFirstChild(partName)
		local b = victim.Character and victim.Character:FindFirstChild(partName)
		if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
			if not workspace:Raycast(a.Position, b.Position - a.Position, params) then
				return true
			end
		end
	end
	return false
end
```
```lua
	local ra, rv = getRoot(attacker), getRoot(victim)
	if not ra or not rv or (ra.Position - rv.Position).Magnitude > Config.AttackReach + 3 then
		return
	end
	if not hasClearSwing(match, attacker, victim) then
		return
	end
```

#11 [MEDIUM]: Wins are credited to players who quit the match
Location: ServerScriptService.Server.Services.MatchService:350-354   (mirror: ServerScriptService/Server/Services/MatchService.luau:353)
Expected: only players who stayed (alive, or eliminated while playing) earn a saved Win.   Actual: End credits every player in `winners`; Murder Mystery's innocentsWin and Bed Wars' team members include players who pressed LEAVE GAME or quit during loading. The murderer leaving at once ends the match and pays a Win to every innocent, so two alts farm Wins.
Impact: the persistent Wins stat is farmable.
Fix: luau-scripter — skip ps.Quit players when crediting (depends on #3, which adds `Quit`).
Current code:
```lua
	local winnerSet = {}
	for _, p in winners do
		winnerSet[p] = true
		MatchService.OnStat(p, "Wins", 1)
	end
```
Replacement code:
```lua
	local winnerSet = {}
	for _, p in winners do
		winnerSet[p] = true
		local ps = self.PlayerStates[p]
		if ps and not ps.Quit then
			MatchService.OnStat(p, "Wins", 1)
		end
	end
```

#12 [MEDIUM]: The shop takes currency when the hotbar is full and the item cannot be given
Location: ServerScriptService.Server.Services.ShopService:159-169; ServerScriptService.Server.Modes.BedWars:383-401; ServerScriptService.Server.Services.InventoryService (new function)   (mirror: ServerScriptService/Server/Services/ShopService.luau:164)
Expected: no charge without the grant.   Actual: InventoryService.Give returns the amount that did not fit, nobody reads it, and the currency is already deducted.
Impact: players lose iron/gold/emeralds buying blocks or tools with nine full slots.
Fix: luau-scripter — add InventoryService.CanFit, check it in ShopService's default path and in BedWars.CanBuy for items that are added rather than replaced.
Current code (ShopService):
```lua
	local balance = player:GetAttribute(entry.Currency)
	if typeof(balance) ~= "number" or balance < entry.Cost then
		noticeRemote:FireClient(player, "You don't have enough " .. entry.Currency .. "!")
		return
	end
```
Replacement code (ShopService):
```lua
	local balance = player:GetAttribute(entry.Currency)
	if typeof(balance) ~= "number" or balance < entry.Cost then
		noticeRemote:FireClient(player, "You don't have enough " .. entry.Currency .. "!")
		return
	end
	if not match.Mode.GrantPurchase and entry.Item and not InventoryService.CanFit(player, entry.Item, entry.Amount or 1) then
		noticeRemote:FireClient(player, "Your hotbar is full!")
		return
	end
```
Replacement code (InventoryService, new function after HasKind):
```lua
-- True when `count` of `itemId` fits in the hotbar (stacks first, then empty slots).
function InventoryService.CanFit(player: Player, itemId: string, count: number): boolean
	local item = Items[itemId]
	if not item then
		return false
	end
	local inv = get(player)
	local room = 0
	for i = 1, SLOT_COUNT do
		local slot = inv.Slots[i]
		if not slot then
			room += item.MaxStack
		elseif slot.Id == itemId then
			room += item.MaxStack - slot.Count
		end
		if room >= count then
			return true
		end
	end
	return false
end
```
Current code (BedWars.CanBuy tail):
```lua
	elseif table.find(PICKAXES, entry.Item) then
		local have = table.find(PICKAXES, ps.Data.Pickaxe or "") or 0
		if (table.find(PICKAXES, entry.Item) :: number) <= have then
			return false, "You already have this pickaxe or better!"
		end
	end
	return true
end
```
Replacement code:
```lua
	elseif table.find(PICKAXES, entry.Item) then
		local have = table.find(PICKAXES, ps.Data.Pickaxe or "") or 0
		if (table.find(PICKAXES, entry.Item) :: number) <= have then
			return false, "You already have this pickaxe or better!"
		end
	end
	-- Swords and pickaxe upgrades replace a slot; everything else needs room.
	local replacesSlot = entry.Category == "Melee" or (table.find(PICKAXES, entry.Item) ~= nil and ps.Data.Pickaxe ~= nil)
	if entry.Item and not replacesSlot and not InventoryService.CanFit(player, entry.Item, entry.Amount or 1) then
		return false, "Your hotbar is full!"
	end
	return true
end
```

#13 [MEDIUM]: Bow shots use the camera direction from the head, so third-person aim misses
Location: StarterPlayer.StarterPlayerScripts.Controllers.Interact:140-149   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau:146)
Expected: the shot goes where the crosshair points.   Actual: the client sends the camera ray's direction; the server casts it from the head. In third person the camera sits several studs behind and above, so the parallel ray from the head passes beside a target under the cursor, worst at short range.
Impact: Murder Mystery's detective misses point-blank shots; untested two-player path. Not confirmed at runtime.
Fix: luau-scripter — send the direction from the head to the point the camera ray hits (still a direction, still validated by the server).
Current code:
```lua
	if item and item.Kind == "Gun" then
		if os.clock() - lastShot >= (item.Cooldown or 1) then
			lastShot = os.clock()
			shootRemote:FireServer(aimRay().Direction)
		end
		return
	end
```
Replacement code (helper directly after aimRay; block replaces the lines above):
```lua
local SHOT_RANGE = 300 -- matches CombatService's hitscan length

-- Direction from the head to whatever is under the crosshair.
local function shotDirection(): Vector3?
	local h = head()
	local character = player.Character
	if not h or not character then
		return nil
	end
	local ray = aimRay()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(ray.Origin, ray.Direction * SHOT_RANGE, params)
	local target = if result then result.Position else ray.Origin + ray.Direction * SHOT_RANGE
	local dir = target - h.Position
	return if dir.Magnitude > 0.5 then dir.Unit else nil
end
```
```lua
	if item and item.Kind == "Gun" then
		if os.clock() - lastShot >= (item.Cooldown or 1) then
			local direction = shotDirection()
			if direction then
				lastShot = os.clock()
				shootRemote:FireServer(direction)
			end
		end
		return
	end
```

#14 [MEDIUM]: Murder Mystery gold and dropped-bow pickups trust Touched with no server range check
Location: ServerScriptService.Server.Modes.MurderMystery:175-197   (mirror: ServerScriptService/Server/Modes/MurderMystery.luau:185)
Expected: the server confirms the player is at the pickup.   Actual: any Touched from a character part grants it; touch-spoofing tools fire Touched for distant parts, so an exploiter collects all gold (a bow in 40 s) or the dropped bow from across the map.
Impact: Murder Mystery balance; no persistent loss.
Fix: luau-scripter — require the root within 6 studs of the pickup, and name the part.
Current code:
```lua
local function makePickup(match: any, pos: Vector3, color: Color3, size: Vector3, onTouch: (Player) -> boolean): BasePart
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.random() * math.pi, 0)
	local used = false
	part.Touched:Connect(function(hit)
		if used or match.State ~= "Playing" then
			return
		end
		local p = playerFromHit(hit)
		if p and match:IsAlive(p) and onTouch(p) then
			used = true
			part:Destroy()
		end
	end)
	match:AddProp(part)
	return part
end
```
Replacement code:
```lua
local PICKUP_RANGE = 6 -- studs from the root; rejects spoofed remote touches

local function makePickup(match: any, pos: Vector3, color: Color3, size: Vector3, onTouch: (Player) -> boolean): BasePart
	local part = Instance.new("Part")
	part.Name = "Pickup"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.random() * math.pi, 0)
	local used = false
	part.Touched:Connect(function(hit)
		if used or match.State ~= "Playing" then
			return
		end
		local p = playerFromHit(hit)
		if not p or not match:IsAlive(p) then
			return
		end
		local root = CharacterService.GetRoot(p)
		if not root or (root.Position - part.Position).Magnitude > PICKUP_RANGE then
			return
		end
		if onTouch(p) then
			used = true
			part:Destroy()
		end
	end)
	match:AddProp(part)
	return part
end
```

#15 [MEDIUM]: No --!strict in any of the 27 live scripts; tunables live outside Config
Location: every live script (ReplicatedStorage.Shared.* 5, ServerScriptService.Server.Main, .Kit, .Modes.* 6, .Services.* 9, StarterPlayer.StarterPlayerScripts.ClientMain and .Controllers.* 4); line 1 of each   (mirror: all 27 non-archive files)
Expected: `--!strict` on line 1; every tunable in ReplicatedStorage.Shared.Config (the team's Balance rule).   Actual: all 27 start with a `--[[` comment and run nonstrict; mode tuning sits in UPPER_SNAKE locals per mode (BedWars RESPAWN_TIME/SUDDEN_DEATH_AT and the shop catalog, MurderMystery KNIFE_DELAY/GOLD_*, SkyWars CAGE_TIME and loot tables, ShopService SHOP_RANGE, CharacterService JUMP_HEIGHT/WALK_SPEED), as the build's own Config header intends.
Impact: type errors stay invisible (several of the bugs above would have surfaced as warnings); tuning is spread over 10 files.
Fix: luau-scripter — insert `--!strict` as line 1 of each of the 27 scripts in the same build as the fixes above, open each in Studio's Script Analysis and fix what it reports (expect casts on `any` mode tables and `FindFirstChild` results; do not silence with `any` where a type exists). Moving mode tuning into Config is next-cycle work, not a blocker.

#16 [LOW]: 19 live files are not StyLua-formatted (F1)
Location: the 19 live paths listed under F1 in reports/last-gate.json   (mirror: e.g. ServerScriptService/Server/Services/MatchService.luau)
Expected: StyLua-clean against games/voxelwars/stylua.toml.   Actual: drift (long single-line tables and calls).
Impact: none at runtime; noisy diffs.
Fix: luau-scripter — reformat each Source with the voxelwars stylua.toml whenever that script is rewritten for #1-#15.

#17 [LOW]: A Detective who quits Murder Mystery takes the bow out of the match
Location: ServerScriptService.Server.Modes.MurderMystery (no OnLeave)   (mirror: ServerScriptService/Server/Modes/MurderMystery.luau:275)
Expected: the bow drops on leave as it does on death.   Actual: OnDeath drops it; leaving does not, so innocents can only rebuild a bow from 10 gold.
Impact: the match is harder for innocents after a detective rage-quits.
Fix: luau-scripter — add after Mode.OnDeath (needs #3 so the inventory read is safe on a departing player):
```lua
function Mode.OnLeave(match: any, player: Player)
	if role(match, player) ~= "Murderer" and InventoryService.Count(player, "Gun") > 0 then
		local root = CharacterService.GetRoot(player)
		if root then
			dropBow(match, root.Position - Vector3.new(0, 1.5, 0))
		end
	end
end
```

#18 [LOW]: Naming off-convention: remotes and two instance types
Location: ReplicatedStorage.Shared.Net:29-44; ServerScriptService.Server.Services.CombatService:149 (tracer Part unnamed)   (mirror: ReplicatedStorage/Shared/Net.luau:29)
Expected: remotes `Domain_Action` (e.g. `Block_Action`, `Queue_Request`); no instance named `Part`.   Actual: `BlockAction`, `Queue`, `Purchase`...; tracer parts are named "Part".
Impact: none at runtime.
Fix: luau-scripter — name the tracer (`part.Name = "ShotTracer"`); rename remotes only in a build that touches both sides of each, in Net's NAMES and every Net.Get call in one change.

#19 [LOW]: Studio solo matches can write Wins to the real DataStore
Location: ReplicatedStorage.Shared.Config:42-51 with ServerScriptService.Server.Services.StatsService   (mirror: ReplicatedStorage/Shared/Config.luau:43)
Expected: test-only shortcuts never reach live data.   Actual: with Studio API access on, a solo Studio match (AllowSoloInStudio) saves Wins/Kills for the tester's real UserId into VoxelWarsStats_v1.
Impact: inflated stats on developer accounts only.
Fix: luau-scripter — in the #5 module, add `if Config.IsStudio and Config.AllowSoloInStudio then return end` as the first line of `save`, or point Studio at a separate store name.

KID SAFETY:
- Paid grants: no purchases in place (no MarketplaceService use; script_grep "PurchaseFinished": no matches; in-game currencies are server-set Player attributes from generators and kills, spent in ShopService.onPurchase with a server catalog lookup)
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": no matches in the whole place)
- PolicyService: not applicable, no paid random or trading (Sky Wars chest loot is free in-match loot rolled on the server, no Robux)
- Free text between players: no TextBox anywhere in the place (search_game_tree TextBox: none); Notice/Title/Scoreboard text is server-built from DisplayName and fixed strings; NameTag BillboardGuis show player.DisplayName (Roblox-filtered)
- Client-supplied amount/reward/position/outcome: none; every handler takes intent or an index: BlockAction (block key from the server's map + a normal snapped to an axis), SelectSlot (1-9), Attack (a Player, validated for match, team, reach, cooldown), Shoot (a direction; origin, range and victim decided by the server), UseItem (no args), Purchase (catalog id), Queue (action word + mode id looked up in modeById)

VERIFIED CORRECT:
- Security: BlockAction validates types, key length <= 40, 14 actions/s window, match state Playing, alive, arena ownership of the clicked block, empty target, reach, build bounds, mode CanPlace/CanBreak, spawn-column protection (BedWars.CanPlace), server-side break timing (60% of BreakTime minus 0.1 s, keyed BreakStart), and takes the block from the server inventory before placing. Attack: type check, 12/s cooldown, same match and both alive, team/mode CanDamage, 15-stud root reach, 0.45 s victim invulnerability, damage from the server's held item. Shoot: Vector3 + NaN + magnitude check, held item must be a Gun, per-item cooldown, origin is the server's head. UseItem: 0.8 s gap, food held, consumed before healing. Purchase: 0.12 s gap, catalog id lookup, near a kiosk (20 studs), mode CanBuy, server-held currency attribute. Remote direction correct everywhere (server never FireServer; clients never OnServerEvent). No sensitive data in ReplicatedStorage modules. No loadstring, no permission flags.
- Data: one store, resolved lazily inside pcall in StatsService.Init (no module-scope DataStore call); a failed load blocks the save, so no wipe-on-fail today; BindToClose present (gaps in #5).
- Memory and lifecycle: every player-keyed table has a PlayerRemoving clear (VoxelService breakStarts/actionLog, CombatService five tables, InventoryService, ShopService, QueueService, CharacterService, MatchService playerMatch); connections on per-match props (kiosk prompts, chest prompts, pickups) die with Arena.Folder:Destroy in Close; Close is idempotent, clears the voxel map for the arena and frees the slot; every delayed callback (Bed Wars respawn, Eliminate, Duels FIGHT, MM knife) re-checks match.State; players leaving during Loading are skipped by SpawnPlayer (ps.InMatch) and CheckWin runs after spawning; CharacterService.Spawn tokens cancel superseded spawns, so a queued player mid-lobby-respawn is not double-spawned.
- Cross-system: all 14 Net names exist on both sides with matching payloads (7 client→server, 7 server→client); every Net.Get name is in NAMES; all requires target ModuleScripts that exist; every hook MatchService/VoxelService/CombatService/ShopService documents is used with the documented signature by the six modes; every mode's Respawn/Build exists; CharacterService and StatsService loop over existing players after connecting PlayerAdded; the client uses WaitForChild for Shared, Controllers and Remotes. Win conditions: Bed Wars, Sky Wars, Duels use the default last-team check (StartTeamCount >= 2 for two players, AssignTeams forces two teams); TNT Run and Spleef use the default last-player check; Murder Mystery's CheckWin covers murderer dead, all others dead, and leave-during-load.
- Conventions: task.* only (no wait/spawn/delay), Instance.new then Parent everywhere, descriptive names on block parts (block id), lobby parts, kiosks and holograms.
- Not confirmed: (a) two-player PvP damage, knockback and kill credit: start Duels with two clients, hit until death, check the killer's leaderstats Kills = 1 and the "was killed by" notice; (b) void-kill credit: knock a Sky Wars opponent off within 10 s and check Kills; (c) Sky Wars chests: after "GO!", open the island chest (E, 0.25 s hold) and check 3-5 items arrive and the chest darkens; (d) Murder Mystery gold: stand on a gold piece and watch the scoreboard "Gold: 1/10"; the piece sits 0.35-0.85 studs above the floor, low enough for feet but unproven; (e) PlayerRemoving fire order (which cleanup #3 races) and the LoadCharacter error line in the console when a player quits mid-match; (f) whether ProximityPrompt.Triggered distance is server-checked for the chest and kiosk prompts (ShopService re-checks range on purchase; chests do not); (g) every fix in #6 and #10 must be playtested for false rejections (bridging, breaking floor blocks at range, hitting over a one-block wall).

WAITING ON AIDEN:
- questionnaire: VoxelWars has player-vs-player violence (swords, a bow, Murder Mystery's knife kill with a "murderer" role; no blood or gore). Declare violence honestly in the maturity questionnaire; the label may land at Mild rather than the Minimal target.

FIX ORDER: #9 first (no code dependencies; unblocks four gate findings), then #7 and #8 (gate), then #3 before #11 and #17 (they use ps.Quit and the departed guard), #2 and #12 in the same InventoryService rewrite as #3, then #1, #4, #5, #6, #10, #13, #14, then #15 (--!strict) and #16 (StyLua) as each Source is rewritten, #18 and #19 last; then re-mirror with --prune and re-run mirror-gate.

VERDICT: NEEDS FIXES
