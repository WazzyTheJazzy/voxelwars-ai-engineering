# D17: the save migration drill (schema v3 to v4, Drop 4.2 "the save update")

**Status: RUN 2026-10-23, every line PASS (reports/v2/223), on v723 in place of v586: E1 was rebased by GM decision 40's rule (drills/d17-e1-v723.luau, 55 scripts). Re-checked by luau-reviewer in report 225.** Drafted 2026-10-20 by luau-scripter (report 186), with Drop 4.2's paper draft; reviewed in 188 and 188b.

**Sources:**
- `architecture-v2-drop5.md`, "Player Data": the v4 shape, D17, and GM decisions 10 and 13.
- `reports/v2/185-roblox-architect-drop5-rebase.md`, "Player Data": what Drop 4.2 carries.
- The precedent D12: `reports/v2/drills-d4.md` (part 1) and `reports/v2/103-luau-scripter-drop4-step1.md` (part 2).
- The house chunks in `world/` (d41-54 lock, d41-130 session end, d41-157 tend).

**The code under test:** `drafts/d42/PlayerSchema.luau` (9,233 bytes, djb2 2713813554) and `drafts/d42/PlayerData.luau` (49,192 bytes, djb2 3294303523). Every other script is v586's (mirror 5c17de9).

**When:**
- **Part 1** runs on Studio's v586 code, before the 4.2 edit. That is Fri 23 Oct, after the season opens at 16:00 UTC and after d41-90's finalize, about 15 minutes.
- **Part 2** runs on 4.2, right after luau-scripter writes the reviewed drafts and before the reviewer's re-check of the code as written, about 25 minutes.

## What D17 proves, and where

| Claim | Proved by |
|---|---|
| What a v3 profile looks like when the v586 code writes it, every v3 field non-default where the season allows | Part 1, session 1A, then 1.2: `drills/fixtures/d17-v3-profile.json` and its number F |
| v586 reads a v4 save as `OUTCOME_NEWER`: DataState "Unsaved", SaveNow refused, a receipt left waiting (NotProcessedYet), and the store never written | 1B.1, on P4 = exactly the value 4.2 writes for this player (2A.1 checks that equality with the same rule; both print P4's number) |
| A v3 save migrates once, with every field equal | 2A.1 (exact), 2A.2 (after SaveNow only the settle fields move) and 2B.1 (the next load does not migrate) |
| v2 and v1 saves reach v4 in one load | 2D.1 (the d12 fixture) and 2D.2 (the d10 fixture) |
| ProcessReceipt's ledger is unaffected | E1 (one assignment, MonetizationService byte-identical); 2A.2 (a ledger entry v586 wrote survives the migration); 2C.1 (the receipt v586 left waiting pays once on 4.2); 2D.3 (a receipt during a migrating load waits, then pays once) |
| Saves only move forward on 4.2 too | 2D.6 (a raw v5 is Newer and is never written) |
| Each of PlayerData's four hunks works | 2D.4: pennants as a set, bests as a whole map and fair as nested numbers, through reconcile. 2D.5: fair one level deep, pennants merged and bests replaced, through the dev seed; devSession shows fair |
| The schema gate | mirror-gate on the mirror of the written 4.2: schema-guard v4 over the v3 snapshot (63511b45536c0867), S2 and S3 clean. Report 186 ran it on a scratch copy of the drafts: PASS |

## Rules for every call

- **The place.** Every chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`. The studio_id comes from `list_roblox_studios`, and the place name must be Giant Pumpkin Weigh-Off.
- **Play sessions:**
  - one at a time, under `ServerStorage.DevPlayLock`;
  - at most 5 minutes each;
  - E2 right before each one, and E4 the very next call after each stop;
  - always stop with `start_stop_play` `is_start: false`, then check that `get_studio_state` shows Edit.
- **The stores.** Store mode only, on three Studio drill stores: `GiantPumpkinPlayer_v1_Studio_d17`, `_d17n` and `_d17m`.
  - StandingsService takes the same DevStoreTag: the Prize race mirror writes a planted Prize's weight into `GiantPumpkinPrize_fall2026_Studio_<tag>` (1A.3's tend, then every join with a planted block, on d17 and d17n), and the board reads its week store. They are `_Studio_` stores too; no live server reads them.
  - The launch store `GiantPumpkinPlayer_v1` and the live race stores are never opened: PlayerData and StandingsService add `_Studio_<tag>` in Studio, PlayerData refuses the launch name there, and E3 reads only `_Studio_d17*`.
  - Studio's API access must be on.
- **The account.** Partydude896 (45671162), the creator. E3's `USER_ID` is that UserId. Receipts go through DevHooks `Receipt`, the grant function ProcessReceipt calls, as in D4. There is no prompt, no product id and no Robux.
- **Server chunks.** Each one is the prelude followed by the body, pasted together into one `execute_luau` call with `datamodel_type "Server"`. A body without the prelude stops at its first assert.
- **Verdicts.** Every chunk returns one line that starts with its step id and `PASS` or `FAIL (<the checks that failed>)`. On a FAIL:
  1. stop;
  2. copy the line;
  3. stop play, then run E4;
  4. report (see "If a step fails").

  One exception: a SaveNow that answers "busy" means an autosave was in flight at that instant. Run the same step again; every step is safe to repeat.
- **No other Dev attribute.** E2 refuses to start while any Dev* attribute that is not D17's is on ServerStorage. That includes a leftover `DevSeasonClock`: D17 runs on the real clock.
- **Hands off.** Nothing here publishes or saves the place. There are no window scripts while Aiden is at the machine. Alt+P is Aiden's.
- **Results** go to `reports/v2/<n>-drills-d42.md`, in the drills-d4.md format, with every returned line and the two numbers F and P4.

## The stores, before and after

| Tag | Store | Before | After Part 1 | After Part 2 |
|---|---|---|---|---|
| d17 | GiantPumpkinPlayer_v1_Studio_d17 | empty | the v3 fixture (canon djb2 F) | the fixture migrated to v4 |
| d17n | GiantPumpkinPlayer_v1_Studio_d17n | empty | P4, the v4 that v586 refused, untouched | P4 plus the receipt drill-d17-newer-1, paid once |
| d17m | GiantPumpkinPlayer_v1_Studio_d17m | empty | (unused) | the raw v5 of 2D.6, never written |

## The Edit chunks

### E1: identity (read only)

Every script against the expected build. `BUILD "v586"` is Part 1 and the revert check; `BUILD "d42"` is Part 2.

- **The PASS line for v586:** `E1 v586: PASS | 53 scripts, djb2 sum 108987993995 (expected 108987993995) | ProcessReceipt assignments 1: ServerScriptService.Services.MonetizationService | no difference`.
- **For d42:** the same, with sum 109145496838.
- **If luau-reviewer's paper review changes a draft,** update the two `D42` rows and `SUMS.d42` before Part 2. A row is (bytes, djb2), and `SUMS.d42` = 108987993995 − 2905333482 − 2945280752 + the two new djb2 values. One way to print a file's bytes and djb2: `node -e "const b=require('fs').readFileSync(process.argv[1]);let h=5381;for(const x of b)h=(h*33+x)%4294967296;console.log(b.length,h)" <file>`.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Giant Pumpkin Weigh-Off only"
)
-- D17 E1 identity (execute_luau, datamodel_type "Edit"; READ ONLY, writes nothing). Every script in
-- the place against the expected build by dot path, bytes and djb2 (the mirror manifest's hash, over
-- the same services as tools/mirror/dump-scripts.luau), the djb2 sum, the ProcessReceipt assignment
-- sites and AgentHelpers. BUILD "v586": live v586 = mirror 5c17de9, 53 scripts (Part 1, and the
-- revert check). BUILD "d42": the same with the two reviewed Drop 4.2 drafts (Part 2).
local BUILD = "v586" -- set before the run: "v586" or "d42"
local V586: { [string]: { number } } = {
	["ReplicatedFirst.LoadingScreen"] = { 45104, 3558936368 },
	["ReplicatedStorage.Shared.Config.Balance"] = { 30963, 1886358767 },
	["ReplicatedStorage.Shared.Config.Content"] = { 80986, 3692904096 },
	["ReplicatedStorage.Shared.Config.Portraits"] = { 5305, 8393003 },
	["ReplicatedStorage.Shared.Config.Products"] = { 2647, 540110262 },
	["ReplicatedStorage.Shared.ContestRound"] = { 3281, 3020373265 },
	["ReplicatedStorage.Shared.DayMath"] = { 495, 3223637575 },
	["ReplicatedStorage.Shared.FairShowcase"] = { 17988, 2069741887 },
	["ReplicatedStorage.Shared.FolkRules"] = { 32544, 1148332473 },
	["ReplicatedStorage.Shared.PumpkinLook"] = { 8529, 551947920 },
	["ReplicatedStorage.Shared.RibbonLadder"] = { 4978, 1401989421 },
	["ReplicatedStorage.Shared.SeasonCalendar"] = { 19901, 3155146619 },
	["ServerScriptService.Main"] = { 15885, 3332333289 },
	["ServerScriptService.Services.Analytics"] = { 8430, 2328443870 },
	["ServerScriptService.Services.ContestService"] = { 22449, 2922100486 },
	["ServerScriptService.Services.GardenService"] = { 71354, 2614855040 },
	["ServerScriptService.Services.MonetizationService"] = { 14080, 2016259987 },
	["ServerScriptService.Services.PlayerData"] = { 48877, 2945280752 },
	["ServerScriptService.Services.PlayerSchema"] = { 6543, 2905333482 },
	["ServerScriptService.Services.RateLimiter"] = { 1124, 2139290368 },
	["ServerScriptService.Services.SeasonService"] = { 52626, 2246448272 },
	["ServerScriptService.Services.ShopSecrets"] = { 411, 3512674738 },
	["ServerScriptService.Services.ShopService"] = { 16728, 789195402 },
	["ServerScriptService.Services.StageService"] = { 26256, 821190310 },
	["ServerScriptService.Services.StandingsService"] = { 33337, 516322520 },
	["StarterPlayer.StarterPlayerScripts.Client.ActionBubble"] = { 39406, 3348170167 },
	["StarterPlayer.StarterPlayerScripts.Client.ButtonFeel"] = { 4341, 4053985030 },
	["StarterPlayer.StarterPlayerScripts.Client.ClientState"] = { 42569, 892149810 },
	["StarterPlayer.StarterPlayerScripts.Client.ContestCard"] = { 30779, 2408896751 },
	["StarterPlayer.StarterPlayerScripts.Client.CountrysideLife"] = { 33967, 1518897360 },
	["StarterPlayer.StarterPlayerScripts.Client.FairEvents"] = { 14420, 703181304 },
	["StarterPlayer.StarterPlayerScripts.Client.FairFolk"] = { 68868, 1962200430 },
	["StarterPlayer.StarterPlayerScripts.Client.FairLife"] = { 46225, 1313223275 },
	["StarterPlayer.StarterPlayerScripts.Client.FolkTalk"] = { 27966, 1688957960 },
	["StarterPlayer.StarterPlayerScripts.Client.Fx"] = { 14196, 4131498329 },
	["StarterPlayer.StarterPlayerScripts.Client.GoalPicker"] = { 25966, 216614226 },
	["StarterPlayer.StarterPlayerScripts.Client.GrowerBeds"] = { 23653, 1456831618 },
	["StarterPlayer.StarterPlayerScripts.Client.Hud"] = { 52928, 270975396 },
	["StarterPlayer.StarterPlayerScripts.Client.Notify"] = { 12190, 873195423 },
	["StarterPlayer.StarterPlayerScripts.Client.PatchView"] = { 27871, 3661511603 },
	["StarterPlayer.StarterPlayerScripts.Client.PlotSigns"] = { 12447, 2204116157 },
	["StarterPlayer.StarterPlayerScripts.Client.Podium"] = { 44032, 332209780 },
	["StarterPlayer.StarterPlayerScripts.Client.RibbonsPage"] = { 7426, 3445521295 },
	["StarterPlayer.StarterPlayerScripts.Client.Satchel"] = { 29045, 481522486 },
	["StarterPlayer.StarterPlayerScripts.Client.Season"] = { 31485, 2762649743 },
	["StarterPlayer.StarterPlayerScripts.Client.SeasonPage"] = { 20225, 1849585167 },
	["StarterPlayer.StarterPlayerScripts.Client.SeedCart"] = { 12627, 1443857106 },
	["StarterPlayer.StarterPlayerScripts.Client.Sfx"] = { 7476, 4177491668 },
	["StarterPlayer.StarterPlayerScripts.Client.Stall"] = { 19695, 3847005642 },
	["StarterPlayer.StarterPlayerScripts.Client.Trail"] = { 15497, 1371847917 },
	["StarterPlayer.StarterPlayerScripts.Client.WeighIn"] = { 33870, 1408891025 },
	["StarterPlayer.StarterPlayerScripts.Client.WeighQueue"] = { 10972, 3358594144 },
	["StarterPlayer.StarterPlayerScripts.FairClient"] = { 14718, 456813011 },
}
local D42: { [string]: { number } } = {
	["ServerScriptService.Services.PlayerSchema"] = { 9233, 2713813554 },
	["ServerScriptService.Services.PlayerData"] = { 49192, 3294303523 },
}
local SUMS = { v586 = 108987993995, d42 = 109145496838 }
local RECEIPT_SITE = "ServerScriptService.Services.MonetizationService"
local SERVICE_NAMES = {
	"Workspace",
	"ReplicatedFirst",
	"ReplicatedStorage",
	"ServerScriptService",
	"ServerStorage",
	"StarterGui",
	"StarterPack",
	"StarterPlayer",
	"Lighting",
	"SoundService",
	"Teams",
	"TextChatService",
	"Chat",
	"MaterialService",
}
assert(SUMS[BUILD] ~= nil, "BUILD must be v586 or d42")

local function djb2(text: string): number
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return h
end

local expected: { [string]: { number } } = table.clone(V586)
if BUILD == "d42" then
	for path, row in D42 do
		expected[path] = row
	end
end
local found: { [string]: boolean } = {}
local problems: { string } = {}
local receiptSites: { string } = {}
local count, sum = 0, 0
for _, serviceName in SERVICE_NAMES do
	local okService, service = pcall(game.GetService, game, serviceName)
	local okList, descendants = false, nil
	if okService and service then
		okList, descendants = pcall(service.GetDescendants, service)
	end
	if okList then
		for _, inst in descendants do
			if inst:IsA("LuaSourceContainer") then
				local path = inst:GetFullName()
				local okSource, source = pcall(function()
					return inst.Source
				end)
				if string.find(path, "^ServerStorage%.AgentHelpers%.") then
					table.insert(problems, "AgentHelpers present: " .. path)
				elseif not okSource or type(source) ~= "string" then
					table.insert(problems, "unreadable: " .. path)
				else
					local hash = djb2(source)
					count += 1
					sum += hash
					for _ in string.gmatch(source, "ProcessReceipt%s*=[^=]") do
						table.insert(receiptSites, path)
					end
					local row = expected[path]
					if found[path] then
						table.insert(problems, "two scripts at " .. path)
					elseif row == nil then
						table.insert(
							problems,
							"extra: " .. path .. " (" .. #source .. " bytes, djb2 " .. hash .. ")"
						)
					elseif row[1] ~= #source or row[2] ~= hash then
						table.insert(
							problems,
							string.format(
								"differs: %s (%d bytes, djb2 %d; expected %d, %d)",
								path,
								#source,
								hash,
								row[1],
								row[2]
							)
						)
					end
					found[path] = true
				end
			end
		end
	end
end
for path in expected do
	if not found[path] then
		table.insert(problems, "missing: " .. path)
	end
end
table.sort(problems)
local pass = #problems == 0
	and count == 53
	and sum == SUMS[BUILD]
	and #receiptSites == 1
	and receiptSites[1] == RECEIPT_SITE
return string.format(
	"E1 %s: %s | %d scripts, djb2 sum %d (expected %d) | ProcessReceipt assignments %d: %s | %s",
	BUILD,
	if pass then "PASS" else "FAIL",
	count,
	sum,
	SUMS[BUILD],
	#receiptSites,
	table.concat(receiptSites, ", "),
	if #problems == 0 then "no difference" else table.concat(problems, "; ")
)
```

### E2: session start

Takes the lock, then sets DevDataMode "Store" and DevStoreTag TAG. Set `AGENT` and `TAG` as the step says.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Giant Pumpkin Weigh-Off only"
)
-- D17 E2 session start (execute_luau, datamodel_type "Edit"), right before Play. Takes the play lock
-- (ServerStorage.DevPlayLock "<agent> <os.time()>", free when unset, mine, or older than 600 s) and
-- points the next play session's PlayerData at the Studio drill store: DevDataMode "Store" and
-- DevStoreTag TAG, so it opens GiantPumpkinPlayer_v1_Studio_<TAG>, never the launch store (Studio
-- refuses that one anyway). Refuses, changing nothing, in play, under someone else's fresh lock, or
-- when a Dev* attribute that is not D17's is on ServerStorage.
local AGENT = "luau-scripter" -- who runs the session: "luau-scripter" or "game-master"
local TAG = "d17" -- the step says which: "d17", "d17n" or "d17m"
local MINE = {
	DevPlayLock = true,
	DevDataMode = true,
	DevStoreTag = true,
	DevD17Fixture = true,
	DevD17Before = true,
	DevD17Between = true,
	DevD17P4 = true,
}
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
if RunService:IsRunning() then
	return "E2 REFUSED: Studio is in a play session; stop it first"
end
assert(TAG == "d17" or TAG == "d17n" or TAG == "d17m", "TAG must be d17, d17n or d17m")
local lock = ServerStorage:GetAttribute("DevPlayLock")
if type(lock) == "string" and string.sub(lock, 1, #AGENT + 1) ~= AGENT .. " " then
	local at = tonumber(string.match(lock, "(%d+)%s*$"))
	if at and os.time() - at < 600 then
		return "E2 REFUSED: DevPlayLock is "
			.. lock
			.. " (age "
			.. (os.time() - at)
			.. " s); wait and look again"
	end
end
local foreign = {}
for name, value in ServerStorage:GetAttributes() do
	if string.sub(name, 1, 3) == "Dev" and not MINE[name] then
		table.insert(foreign, name .. "=" .. string.sub(tostring(value), 1, 40))
	end
end
if #foreign > 0 then
	return "E2 REFUSED: Dev attributes that are not D17's: " .. table.concat(foreign, ", ")
end
ServerStorage:SetAttribute("DevPlayLock", AGENT .. " " .. os.time())
ServerStorage:SetAttribute("DevDataMode", "Store")
ServerStorage:SetAttribute("DevStoreTag", TAG)
return string.format(
	"E2 lock %s (found %s) | DevDataMode %s | DevStoreTag %s: the session opens GiantPumpkinPlayer_v1_Studio_%s | os.time %d (%s UTC)",
	tostring(ServerStorage:GetAttribute("DevPlayLock")),
	tostring(lock),
	tostring(ServerStorage:GetAttribute("DevDataMode")),
	tostring(ServerStorage:GetAttribute("DevStoreTag")),
	TAG,
	os.time(),
	os.date("!%a %d %b %H:%M:%S", os.time())
)
```

### E3: store read (never writes the store)

It returns the stored value as JSON with its canonical djb2. With `CARRY_AS`, it also puts the JSON on that ServerStorage attribute for the next session, only when `EXPECT` is 0 or equal. Set `READ_TAG`, `CARRY_AS` and `EXPECT` as the step says. F and P4 are the two numbers Part 1 records.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Giant Pumpkin Weigh-Off only"
)
-- D17 E3 store read (execute_luau, datamodel_type "Edit"). Reads key u_<USER_ID> of the Studio drill
-- store GiantPumpkinPlayer_v1_Studio_<READ_TAG> (GetAsync, UseCache false, inside pcall), waiting up
-- to 30 s for a stopping server's release to clear _lock, and returns the value as JSON, its canonical
-- djb2 (sorted keys, whole numbers in %d: key order and {} versus [] never change it) and a summary.
-- With CARRY_AS set, and only when EXPECT is 0 or equal, it also puts the JSON on that ServerStorage
-- attribute for the next play session (Play copies Edit's attributes). It never writes the store.
local READ_TAG = "d17" -- "d17", "d17n" or "d17m"
local USER_ID = 45671162 -- the account that plays the drill (Partydude896, the creator)
local CARRY_AS = "" -- "", "DevD17Fixture", "DevD17Before", "DevD17Between" or "DevD17P4"
local EXPECT = 0 -- 0 = no check; else the canonical djb2 the value must have (F or P4 from Part 1)
local CARRY = { DevD17Fixture = true, DevD17Before = true, DevD17Between = true, DevD17P4 = true }
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
if RunService:IsRunning() then
	return "E3 REFUSED: run it in Edit, after the stop"
end
assert(READ_TAG == "d17" or READ_TAG == "d17n" or READ_TAG == "d17m", "a D17 drill store only")
assert(CARRY_AS == "" or CARRY[CARRY_AS], "CARRY_AS must be empty or a DevD17 attribute")
local storeName = "GiantPumpkinPlayer_v1_Studio_" .. READ_TAG

local function djb2(text: string): number
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return h
end

local function canon(value: any): string
	if type(value) == "table" then
		local keys = {}
		for key in value do
			table.insert(keys, key)
		end
		table.sort(keys, function(a, b)
			return type(a) .. tostring(a) < type(b) .. tostring(b)
		end)
		local parts = table.create(#keys)
		for index, key in keys do
			parts[index] = canon(key) .. ":" .. canon(value[key])
		end
		return "{" .. table.concat(parts, ",") .. "}"
	elseif type(value) == "number" then
		if value % 1 == 0 and math.abs(value) < 2 ^ 53 then
			return string.format("%d", value)
		end
		return string.format("%.17g", value)
	elseif type(value) == "string" then
		return string.format("%q", value)
	end
	return tostring(value)
end

local okStore, store = pcall(DataStoreService.GetDataStore, DataStoreService, storeName)
if not okStore or store == nil then
	return "E3 FAILED: GetDataStore " .. storeName .. ": " .. tostring(store)
end
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local value: any = nil
local t0 = os.clock()
repeat
	local ok, result = pcall(store.GetAsync, store, "u_" .. USER_ID, options)
	if not ok then
		return "E3 FAILED: GetAsync " .. storeName .. ": " .. tostring(result)
	end
	value = result
	local locked = type(value) == "table" and value._lock ~= nil
	if locked then
		task.wait(2)
	end
until not locked or os.clock() - t0 > 30
if value == nil then
	return "E3 " .. storeName .. " u_" .. USER_ID .. ": nil (nothing stored: a fresh tag)"
end
if type(value) ~= "table" then
	return "E3 " .. storeName .. " u_" .. USER_ID .. ": not a profile table: " .. tostring(value)
end
local keyCount = 0
for _ in value do
	keyCount += 1
end
local json = HttpService:JSONEncode(value)
local number = djb2(canon(value))
local locked = value._lock ~= nil
local carried = "not carried"
if CARRY_AS ~= "" then
	if locked then
		carried = "NOT carried: _lock still set after 30 s"
	elseif EXPECT ~= 0 and number ~= EXPECT then
		carried = "NOT carried: canon djb2 " .. number .. " is not EXPECT " .. EXPECT
	else
		ServerStorage:SetAttribute(CARRY_AS, json)
		carried = "carried as ServerStorage." .. CARRY_AS .. " (" .. #json .. " characters)"
	end
end
local expectNote = ""
if EXPECT ~= 0 then
	expectNote = if number == EXPECT then " (= EXPECT)" else " (NOT EXPECT " .. EXPECT .. ")"
end
return string.format(
	"E3 %s u_%d: v%s, coins %s, lock %s, %d keys, canon djb2 %d%s | season %s | receipts %s | fair %s, pennants %s, bests %s | %s\nJSON %s",
	storeName,
	USER_ID,
	tostring(value.SCHEMA_VERSION),
	tostring(value.coins),
	if locked then "STILL SET" else "none",
	keyCount,
	number,
	expectNote,
	canon(value.season),
	canon(value.receipts),
	canon(value.fair),
	canon(value.pennants),
	canon(value.bests),
	carried,
	json
)
```

### E4: session end

Run it the very next call after every stop.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Giant Pumpkin Weigh-Off only"
)
-- D17 E4 session end (execute_luau, datamodel_type "Edit"), the very next call after every stop.
-- Takes off what D17 put on ServerStorage: DevDataMode when it is "Store", DevStoreTag when it is a
-- D17 tag, every DevD17* carry attribute, and the play lock when it is mine; then lists what is left
-- and scans the other services for Dev* attributes. Refuses in play (stop first, never leave a
-- session running).
local AGENT = "luau-scripter" -- the same as E2's
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
if RunService:IsRunning() then
	return "E4 REFUSED: Studio is still in a play session; stop it first"
end
local out = {}
local function drop(name: string, why: string)
	ServerStorage:SetAttribute(name, nil)
	table.insert(out, name .. " removed (" .. why .. ")")
end
local mode = ServerStorage:GetAttribute("DevDataMode")
if mode == "Store" then
	drop("DevDataMode", "Store")
elseif mode ~= nil then
	table.insert(out, "DevDataMode " .. tostring(mode) .. " is not D17's, left alone")
end
local tag = ServerStorage:GetAttribute("DevStoreTag")
if tag == "d17" or tag == "d17n" or tag == "d17m" then
	drop("DevStoreTag", tostring(tag))
elseif tag ~= nil then
	table.insert(out, "DevStoreTag " .. tostring(tag) .. " is not D17's, left alone")
end
for _, name in { "DevD17Fixture", "DevD17Before", "DevD17Between", "DevD17P4" } do
	if ServerStorage:GetAttribute(name) ~= nil then
		drop(name, "D17 carry")
	end
end
local lock = ServerStorage:GetAttribute("DevPlayLock")
if type(lock) == "string" and string.sub(lock, 1, #AGENT + 1) == AGENT .. " " then
	drop("DevPlayLock", lock)
else
	table.insert(out, "play lock not mine, left alone: " .. tostring(lock))
end
local left = {}
for name, value in ServerStorage:GetAttributes() do
	table.insert(left, name .. "=" .. string.sub(tostring(value), 1, 40))
end
table.insert(
	out,
	"ServerStorage attributes now: " .. (if #left == 0 then "none" else table.concat(left, ", "))
)
for _, serviceName in
	{
		"Workspace",
		"ReplicatedStorage",
		"ReplicatedFirst",
		"Lighting",
		"StarterGui",
		"StarterPlayer",
		"ServerScriptService",
	}
do
	local service = game:GetService(serviceName)
	local devs = {}
	for name in service:GetAttributes() do
		if string.sub(name, 1, 3) == "Dev" then
			table.insert(devs, name)
		end
	end
	if #devs > 0 then
		table.insert(out, serviceName .. " carries Dev attributes: " .. table.concat(devs, ", "))
	end
end
table.insert(out, "running " .. tostring(RunService:IsRunning()))
return "E4 " .. table.concat(out, " | ")
```

## The server prelude

Paste it above every server body, in the same call.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Giant Pumpkin Weigh-Off only"
)
-- D17 server prelude. Paste it above every D17 server body, in the same execute_luau call
-- (datamodel_type "Server", in a play session that E2 started). Everything goes through Main's
-- Studio-only DevHooks (Rejoin, PeekStore, Session, SaveNow, FailNext, Receipt) and the player's
-- attributes; the only module it requires is the frozen Products config, for CoinsS's amount.
local D17_PRELUDE = true
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
assert(
	RunService:IsStudio() and RunService:IsServer() and RunService:IsRunning(),
	"the Server datamodel of a Studio play session only"
)
local H = ServerStorage:WaitForChild("DevHooks", 10)
assert(H and H:IsA("BindableFunction"), "no ServerStorage.DevHooks (not a Studio play session?)")
local P = Players:GetPlayers()[1]
assert(P, "no player in the session")
assert(ServerStorage:GetAttribute("PlayerDataMode") == "DataStore", "D17 runs in Store mode (E2)")
local TAG = ServerStorage:GetAttribute("DevStoreTag")
local Products = require(ReplicatedStorage.Shared.Config.Products)
local COINS_S = 0
for _, row in Products.DevProducts do
	if row.key == "CoinsS" then
		COINS_S = row.coins or 0
	end
end
assert(COINS_S > 0, "Products has no CoinsS row")
-- The settle fields: what the game itself moves after a load (GardenService's growth and lastSeen,
-- SeasonService's missed days). Only the d17 profile's planted slot s2 grows.
local SETTLE = {
	lastSeen = true,
	["slots.s2.growthSec"] = true,
	["slots.s2.accruedAt"] = true,
	["season.lbs"] = true,
	["season.accruedDay"] = true,
}
local ZERO_FAIR = {
	card = { day = 0, holes = 0, punched = 0, prizeDay = 0, introDay = 0 },
	guess = { day = 0, lbs = 0, trueLbs = 0, revealAt = 0 },
	ducks = { day = 0, found = 0, home = 0, fullDays = 0 },
}
local ZERO_SEASON = {
	id = 0,
	startDay = 0,
	lbs = 0,
	accruedDay = 0,
	tendDays = 0,
	lastTendDay = 0,
	tendsToday = 0,
	lastTendAt = 0,
	face = 0,
	finaleAt = 0,
	finaleLbs = 0,
}

local function djb2(text: string): number
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return h
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, child in value do
		copy[key] = deepCopy(child)
	end
	return copy
end

-- One text per value whatever the key order or JSON form ({} and [] alike): sorted keys, whole
-- numbers in %d. Its djb2 is the number Part 1 records and Part 2 checks.
local function canon(value: any): string
	if type(value) == "table" then
		local keys = {}
		for key in value do
			table.insert(keys, key)
		end
		table.sort(keys, function(a, b)
			return type(a) .. tostring(a) < type(b) .. tostring(b)
		end)
		local parts = table.create(#keys)
		for index, key in keys do
			parts[index] = canon(key) .. ":" .. canon(value[key])
		end
		return "{" .. table.concat(parts, ",") .. "}"
	elseif type(value) == "number" then
		if value % 1 == 0 and math.abs(value) < 2 ^ 53 then
			return string.format("%d", value)
		end
		return string.format("%.17g", value)
	elseif type(value) == "string" then
		return string.format("%q", value)
	end
	return tostring(value)
end

local function canonDjb2(value: any): number
	return djb2(canon(value))
end

-- Every path where a and b differ, "a -> b", skipping the dotted paths in skip.
local function diffInto(a: any, b: any, path: string, out: { string }, skip: { [string]: boolean }?)
	if skip and skip[path] then
		return
	end
	if type(a) == "table" and type(b) == "table" then
		for key, child in a do
			local childPath = if path == "" then tostring(key) else path .. "." .. tostring(key)
			diffInto(child, b[key], childPath, out, skip)
		end
		for key, child in b do
			if a[key] == nil then
				local childPath = if path == "" then tostring(key) else path .. "." .. tostring(key)
				diffInto(nil, child, childPath, out, skip)
			end
		end
	elseif a ~= b then
		table.insert(out, path .. " " .. canon(a) .. " -> " .. canon(b))
	end
end

local function diffs(a: any, b: any, skip: { [string]: boolean }?): { string }
	local out = {}
	diffInto(a, b, "", out, skip)
	table.sort(out)
	return out
end

local function listed(list: { string }): string
	if #list == 0 then
		return "none"
	end
	local shown = table.concat(list, "; ", 1, math.min(#list, 20))
	return if #list > 20 then shown .. "; ... (" .. #list .. " in all)" else shown
end

local function stripLock(value: any): any
	local copy = deepCopy(value)
	if type(copy) == "table" then
		copy._lock = nil
	end
	return copy
end

-- What a 4.2 server writes when it migrates a v3 profile, from the blueprint's v4 text (Player
-- Data), not from the drafts: the v3 fields as they are, fair all zeros, pennants {}, bests {}.
local function predictV4(v3: any): any
	local v4 = stripLock(v3)
	v4.SCHEMA_VERSION = 4
	v4.fair = deepCopy(ZERO_FAIR)
	v4.pennants = {}
	v4.bests = {}
	return v4
end

local function decode(raw: any): any
	if type(raw) ~= "string" then
		return nil
	end
	local ok, value = pcall(HttpService.JSONDecode, HttpService, raw)
	return if ok then value else nil
end

local function peek(): any
	return decode(H:Invoke("PeekStore", P.UserId))
end

local function session(): any
	return decode(H:Invoke("Session", P.Name)) or {}
end

local function rejoin(json: string?, raw: boolean): string
	return tostring(H:Invoke("Rejoin", P.Name, json, if raw then "raw" else nil))
end

local function receipt(purchaseId: string): string
	return tostring(H:Invoke("Receipt", P.Name, "CoinsS", purchaseId))
end

-- DataState once the load has resolved: "Ready" (writable) or "Unsaved" (read-only).
local function waitResolved(timeout: number?): string
	local t0 = os.clock()
	while os.clock() - t0 < (timeout or 45) do
		local state = P:GetAttribute("DataState")
		if state == "Ready" or state == "Unsaved" then
			return state
		end
		task.wait(0.1)
	end
	return tostring(P:GetAttribute("DataState"))
end

local function attrs(...: string): string
	local out = {}
	for _, name in { ... } do
		table.insert(out, name .. "=" .. tostring(P:GetAttribute(name)))
	end
	return table.concat(out, " ")
end

local function verdict(checks: { [string]: boolean }): string
	local failed = {}
	for name, ok in checks do
		if not ok then
			table.insert(failed, name)
		end
	end
	table.sort(failed)
	return if #failed == 0 then "PASS" else "FAIL (" .. table.concat(failed, ", ") .. ")"
end
```

## Part 1: the v586 code, before the 4.2 edit

**Precondition:** Studio is exactly v586, and SeasonState is "Open" (after Fri 23 Oct 16:00 UTC).

**1.0 Identity.** E1 with `BUILD = "v586"` must PASS. Anything else: STOP. D17 part 1 must run on v586's own code.

**1.1 The stores are fresh.** Run E3 three times, with `READ_TAG` "d17", "d17n" and "d17m" (`CARRY_AS ""`, `EXPECT 0`). Each must say `nil (nothing stored: a fresh tag)`. A tag that already holds a value was used before: STOP and ask the Game Master. Never reuse a tag.

### Session 1A (tag d17): build the v3 profile with the v586 code

1. E2 with `TAG = "d17"`.
2. Play, and wait for the client to load.
3. Run 1A.1, 1A.2, 1A.3 (Client) and 1A.4 in that order.
4. Stop, then E4.

**1A.1 (Server).** The v3 seed is stored raw, and the v586 load reads it as a current v3 profile.
- **Seed:** 1,284 bytes, djb2 3448612625. It is the d12 profile's values plus a v3 block: an unplanted season block wearing lantern face 3, the keepsake fall2026_bronze and the title "d17".
- **PASS:**
  - the first join is New;
  - Rejoin answers "started", DataState is Ready, and the outcome is Loaded and writable;
  - the stored value equals the seed exactly, with this session's lock;
  - PatchIndex is above 0.

```lua
-- D17 1A.1 (Server, session 1A, Store tag d17, the v586 code): the v3 seed, loaded by v586.
-- Rejoin raw stores SEED_V3 verbatim (the d12 profile's values plus a v3 block: an unplanted
-- season block wearing lantern face 3, the keepsake fall2026_bronze, the title "d17"), then the
-- v586 load reads it as a current v3 profile and writes it back with its lock in the same
-- UpdateAsync. PeekStore at once therefore shows the seed exactly.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17", "session 1A runs on Store tag d17 (E2), not " .. tostring(TAG))
local SEED_V3 =
	[==[{"SCHEMA_VERSION":3,"coins":7613,"slotsBought":1,"growTokens":2,"tutorialStep":6,"lastSeen":1792070515,"slots":{"s1":{"crop":"","plantedAt":0,"growthSec":0,"accruedAt":0,"waterReadyAt":0,"instantGrows":0},"s2":{"crop":"lumina","plantedAt":1792066806,"growthSec":1538,"accruedAt":1792070515,"waterReadyAt":1792070436,"instantGrows":1},"s3":{"crop":"","plantedAt":0,"growthSec":0,"accruedAt":0,"waterReadyAt":0,"instantGrows":0},"s4":{"crop":"","plantedAt":0,"growthSec":0,"accruedAt":0,"waterReadyAt":0,"instantGrows":0},"s5":{"crop":"","plantedAt":0,"growthSec":0,"accruedAt":0,"waterReadyAt":0,"instantGrows":0}},"seeds":{"atlantic":2,"jarrahdale":2,"patch":4,"lumina":1},"shopWindow":5972816,"shopBought":{"patch":1},"index":{"lumina:frosted":300,"patch:plain":312},"records":{"heaviestLbs":777,"heaviestCrop":"patch","heaviestMutation":"frosted","harvests":13,"coinsEarned":5867},"daily":{"lastDay":20738,"tile":4},"goldenDone":true,"rowsPaid":{"patch":true},"receipts":{"drill-d10-v1-1":1791844923},"contest":{"firsts":2,"seconds":1,"thirds":3,"entered":9,"lastRound":1792000800},"season":{"id":0,"startDay":0,"lbs":0,"accruedDay":0,"tendDays":0,"lastTendDay":0,"tendsToday":0,"lastTendAt":0,"face":3,"finaleAt":0,"finaleLbs":0},"keepsakes":{"fall2026_bronze":true},"title":"d17"}]==]
assert(
	#SEED_V3 == 1284 and djb2(SEED_V3) == 3448612625,
	"SEED_V3 did not arrive intact (" .. #SEED_V3 .. " bytes, djb2 " .. djb2(SEED_V3) .. ")"
)
local seasonState = ReplicatedStorage:GetAttribute("SeasonState")
if seasonState ~= "Open" then
	return "STOP: SeasonState is "
		.. tostring(seasonState)
		.. "; Part 1 needs the Prize Pumpkin Field open (from Fri 23 Oct 16:00 UTC)"
end
local firstState = waitResolved(45)
local first = session()
local started = rejoin(SEED_V3, true)
local state = waitResolved(45)
local stored = peek()
local now = session()
task.wait(2) -- the join hooks after markReady (passes, garden, shop, weigh-off, season)
local seed = decode(SEED_V3)
local changed = diffs(seed, stripLock(stored))
local checks = {
	firstJoinNew = first.outcome == "New", -- 1.1 found the d17 tag empty
	started = started == "started",
	ready = state == "Ready",
	loaded = now.outcome == "Loaded" and now.writable == true,
	seedExact = #changed == 0,
	lockTaken = type(stored) == "table" and type(stored._lock) == "table",
	patch = (P:GetAttribute("PatchIndex") or 0) > 0,
}
return string.format(
	"1A.1 %s | player %s (%d) | first join: DataState %s, outcome %s | Rejoin raw %s -> DataState %s, outcome %s, writable %s | stored vs seed: %s | %s",
	verdict(checks),
	P.Name,
	P.UserId,
	firstState,
	tostring(first.outcome),
	started,
	state,
	tostring(now.outcome),
	tostring(now.writable),
	listed(changed),
	attrs("PatchIndex", "Coins", "PrizeLbs", "PrizeFace", "SeasonState")
)
```

**1A.2 (Server).** A receipt through the real grant.
- **PASS:**
  - the answer is "PurchaseGranted";
  - Coins rises by exactly CoinsS's 3,000;
  - drill-d17-v3-1 is in the stored ledger, and the stored coins equal the Coins attribute.

```lua
-- D17 1A.2 (Server, session 1A, d17, v586): one receipt through the real grant (the function
-- ProcessReceipt calls), so the fixture's ledger holds an entry the v586 code wrote itself.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17", "session 1A runs on Store tag d17 (E2), not " .. tostring(TAG))
local before = P:GetAttribute("Coins")
local decision = receipt("drill-d17-v3-1")
local after = P:GetAttribute("Coins")
local stored = peek()
local checks = {
	granted = decision == "PurchaseGranted",
	coins = type(before) == "number" and after == before + COINS_S,
	ledger = type(stored) == "table" and stored.receipts["drill-d17-v3-1"] ~= nil,
	written = type(stored) == "table" and stored.coins == after,
}
return string.format(
	"1A.2 %s | Receipt CoinsS drill-d17-v3-1: %s | Coins %s -> %s (CoinsS %d) | stored coins %s, receipts %s",
	verdict(checks),
	decision,
	tostring(before),
	tostring(after),
	COINS_S,
	tostring(stored and stored.coins),
	canon(stored and stored.receipts)
)
```

**1A.3 (Client).** One real tend.
- **Expect:** PrizeLbs 0 → 200, PrizeTendDays 1 and PrizeTendsToday 1.
- PrizeFace keeps 3. Face picks are Halloween-week only, so the face comes from the seed and the tend keeps it.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Giant Pumpkin Weigh-Off only"
)
-- D17 1A.3 (Client, session 1A, d17, v586): one real Prize tend, the press ActionBubble's Tend
-- button sends. The own character stands beside the own bed's TendAnchor (a client-side PivotTo,
-- 3.5 studs off, inside Season.ReachStuds 16), then Remotes.Season_Tend fires with no payload. The
-- server plants the Prize: SeasonService's own write of the season block (the first tend).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
local patchIndex = player:GetAttribute("PatchIndex")
assert(
	type(patchIndex) == "number" and patchIndex > 0,
	"no patch yet (PatchIndex " .. tostring(patchIndex) .. ")"
)
local bed: Instance? = nil
for _, candidate in CollectionService:GetTagged("PrizeBed") do
	if candidate:GetAttribute("BedIndex") == patchIndex then
		bed = candidate
	end
end
assert(bed, "no PrizeBed with BedIndex " .. patchIndex)
local anchor = bed:FindFirstChild("TendAnchor", true)
assert(anchor and anchor:IsA("BasePart"), "Bed " .. patchIndex .. " has no TendAnchor part")
local character = player.Character
assert(character, "no character")
local lbsBefore = player:GetAttribute("PrizeLbs")
character:PivotTo(CFrame.new(anchor.Position + Vector3.new(0, 1.5, 3.5)))
task.wait(0.7) -- the new position reaches the server before the press
ReplicatedStorage.Remotes.Season_Tend:FireServer()
local t0 = os.clock()
while player:GetAttribute("PrizeLbs") == lbsBefore and os.clock() - t0 < 5 do
	task.wait(0.1)
end
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local planted = lbsBefore == 0
	and player:GetAttribute("PrizeLbs") == Balance.Season.TendBaseLbs
	and player:GetAttribute("PrizeTendDays") == 1
	and player:GetAttribute("PrizeTendsToday") == 1
	and player:GetAttribute("PrizeFace") == 3
return string.format(
	"1A.3 %s | tend fired %.1f studs from Bed %d's TendAnchor | PrizeLbs %s -> %s, PrizeTendDays %s, PrizeTendsToday %s, PrizeFace %s",
	if planted then "PASS" else "FAIL (planted)",
	(character:GetPivot().Position - anchor.Position).Magnitude,
	patchIndex,
	tostring(lbsBefore),
	tostring(player:GetAttribute("PrizeLbs")),
	tostring(player:GetAttribute("PrizeTendDays")),
	tostring(player:GetAttribute("PrizeTendsToday")),
	tostring(player:GetAttribute("PrizeFace"))
)
```

**1A.4 (Server).** The planted Prize as SeasonService wrote it, then SaveNow.
- **PASS:**
  - SaveNow answers "saved", and the stored value is v3;
  - the season block is id 1, startDay today, lbs 200 (TendBaseLbs), accruedDay today, tendDays 1, lastTendDay today, tendsToday 1, lastTendAt set, face 3, finaleAt 0 and finaleLbs 0;
  - keepsakes {fall2026_bronze}, title "d17", the ledger {drill-d10-v1-1, drill-d17-v3-1}, and the contest block as seeded;
  - no fair, pennants or bests key: v586 never writes a v4 field.

```lua
-- D17 1A.4 (Server, session 1A, d17, v586), after 1A.3's tend: the planted Prize as SeasonService
-- wrote it, then SaveNow and the stored v3 profile. v586 must not write any v4 field.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17", "session 1A runs on Store tag d17 (E2), not " .. tostring(TAG))
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local today = math.floor(os.time() / 86400) -- DayMath.utcDay
local saved = tostring(H:Invoke("SaveNow", P.Name))
local stored = stripLock(peek())
local season = if type(stored) == "table" then stored.season else nil
local checks = {
	saved = saved == "saved",
	v3 = type(stored) == "table" and stored.SCHEMA_VERSION == 3,
	planted = type(season) == "table"
		and season.id == 1
		and season.startDay == today
		and season.lbs == Balance.Season.TendBaseLbs
		and season.accruedDay == today
		and season.tendDays == 1
		and season.lastTendDay == today
		and season.tendsToday == 1
		and season.lastTendAt > 0
		and season.face == 3
		and season.finaleAt == 0
		and season.finaleLbs == 0,
	keepsakes = type(stored) == "table"
		and canon(stored.keepsakes) == canon({ fall2026_bronze = true }),
	title = type(stored) == "table" and stored.title == "d17",
	ledger = type(stored) == "table"
		and stored.receipts["drill-d10-v1-1"] ~= nil
		and stored.receipts["drill-d17-v3-1"] ~= nil,
	contest = type(stored) == "table"
		and canon(stored.contest)
			== canon({ firsts = 2, seconds = 1, thirds = 3, entered = 9, lastRound = 1792000800 }),
	noV4Fields = type(stored) == "table"
		and stored.fair == nil
		and stored.pennants == nil
		and stored.bests == nil,
}
return string.format(
	"1A.4 %s | SaveNow %s | stored v%s, coins %s, season %s, keepsakes %s, title %s, receipts %s | %s",
	verdict(checks),
	saved,
	tostring(stored and stored.SCHEMA_VERSION),
	tostring(stored and stored.coins),
	canon(season),
	canon(stored and stored.keepsakes),
	tostring(stored and stored.title),
	canon(stored and stored.receipts),
	attrs("PrizeLbs", "PrizeTendDays", "PrizeTendsToday", "PrizeFace")
)
```

**Console for 1A** (`get_console_output`):
- the mode line `PlayerData: mode DataStore (store GiantPumpkinPlayer_v1_Studio_d17)`;
- the welcome-back and analytics lines of a returning player.

Any warning from PlayerData or MonetizationService is a finding.

### 1.2 The fixture

E3 with `READ_TAG "d17"`, `CARRY_AS ""` and `EXPECT 0`, after E4. It waits for the stopping server's release to clear `_lock`.
- **Expect:** v3, lock none, coins 10,613 (7,613 + 3,000), the planted season block, and the canon djb2 F.
- **File the result** as `drills/fixtures/d17-v3-profile.json`:

```json
{
 "note": "D17 fixture: a schema v3 profile written by the v586 code (Studio = mirror 5c17de9 = live place version 586, 53 scripts, djb2 sum 108,987,993,995: E1 v586 PASS) in the Studio drill store, never the live store. Seeded with DevHooks Rejoin raw (D17 SEED_V3: the d12 profile's values plus an unplanted season block wearing face 3, the keepsake fall2026_bronze and the title d17), then changed by the game itself: Receipt CoinsS drill-d17-v3-1 (the ledger and coins), one Season_Tend (SeasonService planted the Prize), SaveNow; the session released on Stop (lastSeen and s2's growth settled by the game). Read in Edit with D17 E3 (GetAsync, UseCache false). canonDjb2 is E3's canonical djb2 of value (F); p4CanonDjb2 is 1B.1's P4 number. Drop 4.2 drill D17 part 2 migrates this value with the 4.2 code and compares every field.",
 "store": "GiantPumpkinPlayer_v1_Studio_d17",
 "key": "u_45671162",
 "written": "<date, UTC time> by <agent> (Studio <studio_id>, play session 1A, v586 code)",
 "canonDjb2": <F>,
 "p4CanonDjb2": <P4, from 1B.1>,
 "value": <the JSON line E3 returned>
}
```

### Session 1B (tag d17n): what v586 does with the v4 save 4.2 will write

1. E2 with `TAG = "d17n"`.
2. E3 with `READ_TAG "d17"`, `CARRY_AS "DevD17Fixture"` and `EXPECT` F. It must say "carried".
3. Play, then run 1B.1.
4. Stop, then E4.

**1B.1 (Server).** P4 = predictV4(fixture): the fixture with SCHEMA_VERSION 4, fair all zeros, pennants {} and bests {}. It is written from the blueprint's v4 text, not from the drafts.
- **PASS:**
  - Rejoin raw answers "started";
  - DataState is **Unsaved**, and the outcome is **Newer**, writable false;
  - SaveNow is **refused**;
  - the receipt drill-d17-newer-1 answers **NotProcessedYet**, so Roblox retries it later;
  - Coins shows P4's coins, unchanged;
  - the store equals P4 exactly: no lock taken and no ledger entry.
- **Record P4's canon djb2.**

```lua
-- D17 1B.1 (Server, session 1B, Store tag d17n, the v586 code): what v586 does with the v4 save
-- 4.2 will write for this player. P4 = predictV4(the fixture E3 carried as DevD17Fixture): exactly
-- the value Part 2 proves 4.2 writes. Rejoin raw stores P4 in the empty d17n store; v586 must load
-- it as Newer (DataState "Unsaved", read-only), refuse SaveNow, leave a receipt waiting
-- (NotProcessedYet, so Roblox retries it later) and never write the store.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17n", "session 1B runs on Store tag d17n (E2), not " .. tostring(TAG))
local fixture = decode(ServerStorage:GetAttribute("DevD17Fixture"))
assert(
	type(fixture) == "table" and fixture.SCHEMA_VERSION == 3 and fixture._lock == nil,
	"E3 did not carry the v3 fixture as DevD17Fixture"
)
local firstState = waitResolved(45)
local first = session()
local p4 = predictV4(fixture)
local started = rejoin(HttpService:JSONEncode(p4), true)
local state = waitResolved(45)
task.wait(2) -- the join hooks after markReady publish the shown (read-only) profile
local now = session()
local saved = tostring(H:Invoke("SaveNow", P.Name))
local coinsBefore = P:GetAttribute("Coins")
local decision = receipt("drill-d17-newer-1")
local coinsAfter = P:GetAttribute("Coins")
local stored = peek()
local changed = diffs(p4, stored)
local checks = {
	started = started == "started",
	unsaved = state == "Unsaved",
	newer = now.outcome == "Newer" and now.writable == false,
	saveRefused = saved == "refused",
	receiptWaits = decision == "NotProcessedYet",
	shownNotPaid = coinsBefore == p4.coins and coinsAfter == coinsBefore,
	storeUntouched = #changed == 0,
}
return string.format(
	"1B.1 %s | first join on d17n: DataState %s, outcome %s | Rejoin raw P4 %s -> DataState %s, outcome %s, writable %s | SaveNow %s | Receipt drill-d17-newer-1 %s, Coins %s -> %s | store vs P4 (no lock, no ledger entry): %s | fixture canon djb2 %d (F) | P4 canon djb2 %d",
	verdict(checks),
	firstState,
	tostring(first.outcome),
	started,
	state,
	tostring(now.outcome),
	tostring(now.writable),
	saved,
	decision,
	tostring(coinsBefore),
	tostring(coinsAfter),
	listed(changed),
	canonDjb2(fixture),
	canonDjb2(p4)
)
```

**Console for 1B:**
- the mode line for _d17n;
- `PlayerData: profile from a newer build (v4) for Partydude896; shown, never written`;
- the client gets row 1 (NotSaved).

### 1.3 Part 1 closes

Run each of these in Edit and expect:

| Chunk | Settings | Expect |
|---|---|---|
| E3 | `READ_TAG "d17n"` | v4, lock none, canon djb2 = P4, and no drill-d17-newer-1 in receipts |
| E3 | `READ_TAG "d17"` | still F |
| E1 | `BUILD "v586"` | still PASS: Part 1 wrote no script |

**Part 1 PASS:** every line PASS, plus the two numbers F and P4. The fixture file is committed with the results.

## Part 2: the 4.2 code

**Precondition:** luau-scripter has written the reviewed drafts, and nothing else.

**2.0 Identity.** E1 with `BUILD = "d42"` must PASS:
- 53 scripts, djb2 sum 109145496838;
- PlayerSchema 9,233 bytes and djb2 2713813554, PlayerData 49,192 bytes and djb2 3294303523;
- the other 51 as v586, and one ProcessReceipt assignment.

Anything else: STOP. The code under test is not the reviewed draft.

### Session 2A (tag d17): the v3 save migrates once, every field equal

1. E2 with `TAG = "d17"`.
2. E3 with `READ_TAG "d17"`, `CARRY_AS "DevD17Before"` and `EXPECT` F. It must say "carried": the fixture is untouched since Part 1.
3. Play, and run 2A.1 **first, at once**, then 2A.2.
4. Stop, then E4.

**2A.1 (Server).**
- **(a) The auto-join.** 4.2 loads the untouched fixture. The stored value must equal predictV4(fixture) exactly when it is read before the first autosave (DistributedGameTime under 55 s); if it is read later, the settle fields are skipped.
- **(b) The same migration, timed.** Rejoin raw with the fixture, read at once. This one must be exact.
- **PASS:**
  - both loads are Loaded and writable, and (b) is exact with this session's lock;
  - Session's fair is the zero block;
  - the fixture's canon djb2 is F, and predictV4's is P4: the value v586 refused in 1B is the value 4.2 writes.

```lua
-- D17 2A.1 (Server, session 2A, Store tag d17, the 4.2 code): the v3 save migrates once, with every
-- v3 field equal. Run it FIRST, right after Play. (a) The auto-join: the fixture, untouched since
-- v586 wrote it in Part 1, loaded by 4.2; its migrated value is written in the load's own
-- UpdateAsync, so PeekStore before the first autosave (DistributedGameTime under 55 s) must equal
-- predictV4(fixture) exactly. (b) The same migration again, timed: Rejoin raw with the fixture and
-- PeekStore at once; this one must be exact whenever it runs.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17", "session 2A runs on Store tag d17 (E2), not " .. tostring(TAG))
local before = decode(ServerStorage:GetAttribute("DevD17Before"))
assert(
	type(before) == "table" and before.SCHEMA_VERSION == 3 and before._lock == nil,
	"E3 did not carry the v3 fixture as DevD17Before"
)
local expected = predictV4(before)
local stateA = waitResolved(45)
local early = workspace.DistributedGameTime < 55
local sessionA = session()
local storedA = peek()
local changedA = diffs(expected, stripLock(storedA))
local started = rejoin(HttpService:JSONEncode(before), true)
local stateB = waitResolved(45)
local storedB = peek()
local sessionB = session()
local changedB = diffs(expected, stripLock(storedB))
local fairShown = diffs(ZERO_FAIR, sessionB.fair)
local checks = {
	autoJoinLoaded = stateA == "Ready"
		and sessionA.outcome == "Loaded"
		and sessionA.writable == true,
	autoJoinExact = if early
		then #changedA == 0
		else #diffs(expected, stripLock(storedA), SETTLE) == 0,
	started = started == "started",
	rejoinLoaded = stateB == "Ready" and sessionB.outcome == "Loaded" and sessionB.writable == true,
	rejoinExact = #changedB == 0,
	lockTaken = type(storedB) == "table" and type(storedB._lock) == "table",
	sessionFairZeros = #fairShown == 0,
}
return string.format(
	"2A.1 %s | (a) auto-join: DataState %s, outcome %s, writable %s, read at %.1f s (%s): stored vs predictV4(fixture): %s | (b) Rejoin raw fixture %s -> DataState %s, outcome %s, writable %s: stored vs predictV4(fixture): %s | Session fair vs zeros: %s | fixture canon djb2 %d (must be F) | predictV4 canon djb2 %d (must be Part 1's P4 number)",
	verdict(checks),
	stateA,
	tostring(sessionA.outcome),
	tostring(sessionA.writable),
	workspace.DistributedGameTime,
	if early
		then "before the first autosave: exact"
		else "LATE: an autosave ran, so (a) skips the settle fields; (b) is exact",
	listed(changedA),
	started,
	stateB,
	tostring(sessionB.outcome),
	tostring(sessionB.writable),
	listed(changedB),
	listed(fairShown),
	canonDjb2(before),
	canonDjb2(expected)
)
```

**2A.2 (Server).** The ledger across the migration, then SaveNow.
- **PASS:**
  - the receipt drill-d17-v3-1, which v586 granted in Part 1, answers "PurchaseGranted (already in ledger)", and Coins is unchanged;
  - SaveNow answers "saved";
  - the store differs from predictV4(fixture) only in the settle fields: lastSeen, slot s2's growthSec and accruedAt, and on a later day season.lbs and accruedDay;
  - it is v4, and fair, pennants and bests are as the migration made them.

```lua
-- D17 2A.2 (Server, session 2A, d17, 4.2): ProcessReceipt's ledger across the migration, then
-- SaveNow. The receipt v586 granted in Part 1 (drill-d17-v3-1) is still in the migrated ledger, so a
-- retry pays nothing. After SaveNow the store differs from predictV4(fixture) only in the settle
-- fields, and nothing has written fair, pennants or bests.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17", "session 2A runs on Store tag d17 (E2), not " .. tostring(TAG))
local before = decode(ServerStorage:GetAttribute("DevD17Before"))
assert(type(before) == "table" and before.SCHEMA_VERSION == 3, "DevD17Before is missing")
local expected = predictV4(before)
local coinsBefore = P:GetAttribute("Coins")
local decision = receipt("drill-d17-v3-1")
local coinsAfter = P:GetAttribute("Coins")
local saved = tostring(H:Invoke("SaveNow", P.Name))
local stored = stripLock(peek())
local beyondSettle = diffs(expected, stored, SETTLE)
local all = diffs(expected, stored)
local checks = {
	alreadyInLedger = decision == "PurchaseGranted (already in ledger)",
	nothingPaid = coinsAfter == coinsBefore,
	saved = saved == "saved",
	onlySettleMoved = #beyondSettle == 0,
	v4 = type(stored) == "table" and stored.SCHEMA_VERSION == 4,
}
return string.format(
	"2A.2 %s | Receipt drill-d17-v3-1: %s, Coins %s -> %s | SaveNow %s | stored vs predictV4(fixture) beyond the settle fields: %s | settle fields that moved: %s",
	verdict(checks),
	decision,
	tostring(coinsBefore),
	tostring(coinsAfter),
	saved,
	listed(beyondSettle),
	listed(all)
)
```

### Session 2B (tag d17): the next load does not migrate

1. E2 with `TAG = "d17"`.
2. E3 with `READ_TAG "d17"`, `CARRY_AS "DevD17Between"` and `EXPECT 0`. Expect v4 and lock none.
3. Play, run 2B.1 **first**, then stop and run E4.

**2B.1 (Server).**
- **PASS:**
  - the load is Loaded and writable;
  - the store equals the value before this load (with its new lock), exact before the first autosave.
- The stored version was already 4, so PlayerData's migration loop could not run.

```lua
-- D17 2B.1 (Server, session 2B, Store tag d17, 4.2): the second load does not migrate. The stored
-- value was already v4 (E3 carried it as DevD17Between), so PlayerData's migration loop cannot run;
-- the load is Loaded and writable, and before the first autosave the store holds the same value
-- with this session's lock.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17", "session 2B runs on Store tag d17 (E2), not " .. tostring(TAG))
local between = decode(ServerStorage:GetAttribute("DevD17Between"))
assert(
	type(between) == "table" and between.SCHEMA_VERSION == 4 and between._lock == nil,
	"E3 did not carry the stored v4 profile as DevD17Between"
)
local state = waitResolved(45)
local early = workspace.DistributedGameTime < 55
local now = session()
local stored = peek()
local changed = diffs(between, stripLock(stored))
local checks = {
	loaded = state == "Ready" and now.outcome == "Loaded" and now.writable == true,
	unchanged = if early then #changed == 0 else #diffs(between, stripLock(stored), SETTLE) == 0,
	stillV4 = type(stored) == "table" and stored.SCHEMA_VERSION == 4,
}
return string.format(
	"2B.1 %s | DataState %s, outcome %s, writable %s | read at %.1f s (%s) | stored vs the value before this load: %s",
	verdict(checks),
	state,
	tostring(now.outcome),
	tostring(now.writable),
	workspace.DistributedGameTime,
	if early
		then "before the first autosave: exact"
		else "LATE: an autosave ran, settle fields skipped",
	listed(changed)
)
```

### Session 2C (tag d17n): the save v586 refused, on a 4.2 server

1. E2 with `TAG = "d17n"`.
2. E3 with `READ_TAG "d17n"`, `CARRY_AS "DevD17P4"` and `EXPECT` P4. It must say "carried".
3. Play, run 2C.1 **first**, then stop and run E4.

**2C.1 (Server).**
- **PASS:**
  - P4 loads as Loaded and writable, read as it is;
  - the receipt v586 left waiting (drill-d17-newer-1) answers "PurchaseGranted", with Coins up by exactly 3,000;
  - its retry answers "already in ledger", with Coins unchanged;
  - the stored ledger holds drill-d17-newer-1, the coins match, and the value is v4.
- Never lost, never doubled.

```lua
-- D17 2C.1 (Server, session 2C, Store tag d17n, 4.2): the save v586 refused, on a 4.2 server. d17n
-- still holds P4 exactly as Part 1 left it (E3 carried it as DevD17P4). 4.2 loads it as a current
-- v4 profile, and the receipt v586 left waiting (drill-d17-newer-1) is granted exactly once.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17n", "session 2C runs on Store tag d17n (E2), not " .. tostring(TAG))
local p4 = decode(ServerStorage:GetAttribute("DevD17P4"))
assert(
	type(p4) == "table" and p4.SCHEMA_VERSION == 4 and p4._lock == nil,
	"E3 did not carry P4 as DevD17P4"
)
local state = waitResolved(45)
local early = workspace.DistributedGameTime < 55
local now = session()
local stored = peek()
local changed = diffs(p4, stripLock(stored))
task.wait(2) -- the join hooks publish Coins
local coins0 = P:GetAttribute("Coins")
local first = receipt("drill-d17-newer-1")
local coins1 = P:GetAttribute("Coins")
local again = receipt("drill-d17-newer-1")
local coins2 = P:GetAttribute("Coins")
local after = peek()
local checks = {
	loaded = state == "Ready" and now.outcome == "Loaded" and now.writable == true,
	readAsIs = if early then #changed == 0 else #diffs(p4, stripLock(stored), SETTLE) == 0,
	grantedOnce = first == "PurchaseGranted" and coins1 == coins0 + COINS_S,
	notTwice = again == "PurchaseGranted (already in ledger)" and coins2 == coins1,
	ledger = type(after) == "table"
		and after.receipts["drill-d17-newer-1"] ~= nil
		and after.coins == coins1
		and after.SCHEMA_VERSION == 4,
}
return string.format(
	"2C.1 %s | DataState %s, outcome %s, writable %s | read at %.1f s (%s): stored vs P4: %s | Receipt drill-d17-newer-1: %s then %s, Coins %s -> %s -> %s | stored coins %s, receipts %s | P4 canon djb2 %d",
	verdict(checks),
	state,
	tostring(now.outcome),
	tostring(now.writable),
	workspace.DistributedGameTime,
	if early
		then "before the first autosave: exact"
		else "LATE: an autosave ran, settle fields skipped",
	listed(changed),
	first,
	again,
	tostring(coins0),
	tostring(coins1),
	tostring(coins2),
	tostring(after and after.coins),
	canon(after and after.receipts),
	canonDjb2(p4)
)
```

### Session 2D (tag d17m): v2 and v1 reach v4, receipts while migrating, the hunk probes, forward only

1. E2 with `TAG = "d17m"`.
2. Play, then run 2D.1 to 2D.6 in order.
3. Stop, then E4.

If the session nears 5 minutes, split it:
1. stop after 2D.3, then run E4;
2. run E2 with `TAG = "d17m"` again;
3. run 2D.4 to 2D.6 in a new session (each step reads what it needs from the store).

**2D.1 (Server).**
- **A new profile:** the first join on the empty store is New, v4, with fair zeros, pennants {} and bests {}.
- **Then the d12 v2 fixture,** seeded raw (1,084 bytes, djb2 428300354, the numbers report 103 checked).
- **PASS:**
  - Loaded and writable, and v4;
  - every v2 field equals the fixture;
  - the keys added are exactly `_lock,bests,fair,keepsakes,pennants,season,title`, with their fresh values.

```lua
-- D17 2D.1 (Server, session 2D, Store tag d17m, 4.2): a new profile on 4.2 (the auto-join on the
-- empty d17m store), then a v2 save reaching v4 in one load (MIGRATIONS[2] then [3]): the d12
-- fixture (drills/fixtures/d12-v2-profile.json, written by the v258 code) seeded raw. Every v2 field
-- must equal the fixture, and the only keys added are the v3 and v4 ones with their fresh values.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17m", "session 2D runs on Store tag d17m (E2), not " .. tostring(TAG))
local D12 =
	[==[{"shopBought":{"patch":1},"SCHEMA_VERSION":2,"index":{"lumina:frosted":300,"patch:plain":312},"lastSeen":1792070515,"slotsBought":1,"slots":{"s5":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s1":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s4":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s3":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s2":{"crop":"lumina","plantedAt":1792066806,"accruedAt":1792070515,"waterReadyAt":1792070436,"growthSec":1538,"instantGrows":1}},"coins":7613,"daily":{"lastDay":20738,"tile":4},"growTokens":2,"seeds":{"atlantic":2,"jarrahdale":2,"patch":4,"lumina":1},"rowsPaid":{"patch":true},"receipts":{"drill-d10-v1-1":1791844923},"contest":{"thirds":3,"entered":9,"firsts":2,"seconds":1,"lastRound":1792000800},"records":{"heaviestCrop":"patch","harvests":13,"heaviestMutation":"frosted","heaviestLbs":777,"coinsEarned":5867},"goldenDone":true,"tutorialStep":6,"shopWindow":5972816}]==]
assert(
	#D12 == 1084 and djb2(D12) == 428300354,
	"the d12 fixture did not arrive intact (" .. #D12 .. " bytes, djb2 " .. djb2(D12) .. ")"
)
local freshState = waitResolved(45)
local fresh = session()
local freshStored = stripLock(peek())
local freshV4 = type(freshStored) == "table"
	and freshStored.SCHEMA_VERSION == 4
	and #diffs(ZERO_FAIR, freshStored.fair) == 0
	and type(freshStored.pennants) == "table"
	and next(freshStored.pennants) == nil
	and type(freshStored.bests) == "table"
	and next(freshStored.bests) == nil
local started = rejoin(D12, true)
local state = waitResolved(45)
local stored = peek()
assert(type(stored) == "table", "PeekStore returned no profile")
local now = session()
local v2 = decode(D12)
local changed = {}
local added = {}
for key, value in v2 do
	if key ~= "SCHEMA_VERSION" then
		diffInto(value, stored[key], key, changed, nil)
	end
end
for key in stored do
	if v2[key] == nil then
		table.insert(added, key)
	end
end
table.sort(added)
local freshValues = diffs({
	season = ZERO_SEASON,
	keepsakes = {},
	title = "",
	fair = ZERO_FAIR,
	pennants = {},
	bests = {},
}, {
	season = stored.season,
	keepsakes = stored.keepsakes,
	title = stored.title,
	fair = stored.fair,
	pennants = stored.pennants,
	bests = stored.bests,
})
local checks = {
	newProfileV4 = freshState == "Ready" and (fresh.outcome ~= "New" or freshV4),
	started = started == "started",
	loaded = state == "Ready" and now.outcome == "Loaded" and now.writable == true,
	v4 = stored.SCHEMA_VERSION == 4,
	v2FieldsEqual = #changed == 0,
	addedKeys = table.concat(added, ",") == "_lock,bests,fair,keepsakes,pennants,season,title",
	addedFresh = #freshValues == 0,
}
return string.format(
	"2D.1 %s | first join on d17m: outcome %s, v4 with fair zeros %s | Rejoin raw d12 (v2) %s -> DataState %s, outcome %s, writable %s, stored v%s | v2 fields that differ: %s | keys added: %s | added values vs fresh: %s",
	verdict(checks),
	tostring(fresh.outcome),
	if fresh.outcome == "New"
		then tostring(freshV4)
		else "NOT CHECKED (d17m was not empty: a repeat)",
	started,
	state,
	tostring(now.outcome),
	tostring(now.writable),
	tostring(stored.SCHEMA_VERSION),
	listed(changed),
	table.concat(added, ","),
	listed(freshValues)
)
```

**2D.2 (Server).** The d10 v1 fixture, seeded raw (1,002 bytes, djb2 1927532104).
- **PASS:**
  - Loaded and writable, and v4;
  - every v1 field equals the fixture;
  - the keys added are exactly `_lock,bests,contest,fair,keepsakes,pennants,season,title`, with their fresh values.

```lua
-- D17 2D.2 (Server, session 2D, d17m, 4.2): a v1 save reaching v4 in one load (MIGRATIONS[1], [2]
-- and [3]): the d10 fixture (drills/fixtures/d10-v1-profile.json, written by the v1 code) seeded
-- raw. Every v1 field must equal the fixture; the keys added are contest, the v3 ones and the v4 ones.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17m", "session 2D runs on Store tag d17m (E2), not " .. tostring(TAG))
local D10 =
	[==[{"shopBought":{"patch":1},"SCHEMA_VERSION":1,"index":{"lumina:frosted":300,"patch:plain":312},"lastSeen":1791844984,"tutorialStep":6,"slotsBought":1,"slots":{"s5":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s1":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s4":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s3":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s2":{"crop":"lumina","plantedAt":1791844310,"accruedAt":1791844984,"waterReadyAt":1791844940,"growthSec":448,"instantGrows":1}},"coins":7613,"records":{"heaviestCrop":"patch","harvests":13,"heaviestMutation":"frosted","heaviestLbs":777,"coinsEarned":5867},"daily":{"lastDay":20738,"tile":4},"shopWindow":5972816,"growTokens":2,"goldenDone":true,"rowsPaid":{"patch":true},"seeds":{"atlantic":2,"jarrahdale":2,"patch":4,"lumina":1},"receipts":{"drill-d10-v1-1":1791844923}}]==]
assert(
	#D10 == 1002 and djb2(D10) == 1927532104,
	"the d10 fixture did not arrive intact (" .. #D10 .. " bytes, djb2 " .. djb2(D10) .. ")"
)
local started = rejoin(D10, true)
local state = waitResolved(45)
local stored = peek()
assert(type(stored) == "table", "PeekStore returned no profile")
local now = session()
local v1 = decode(D10)
local changed = {}
local added = {}
for key, value in v1 do
	if key ~= "SCHEMA_VERSION" then
		diffInto(value, stored[key], key, changed, nil)
	end
end
for key in stored do
	if v1[key] == nil then
		table.insert(added, key)
	end
end
table.sort(added)
local freshValues = diffs({
	contest = { firsts = 0, seconds = 0, thirds = 0, entered = 0, lastRound = 0 },
	season = ZERO_SEASON,
	keepsakes = {},
	title = "",
	fair = ZERO_FAIR,
	pennants = {},
	bests = {},
}, {
	contest = stored.contest,
	season = stored.season,
	keepsakes = stored.keepsakes,
	title = stored.title,
	fair = stored.fair,
	pennants = stored.pennants,
	bests = stored.bests,
})
local checks = {
	started = started == "started",
	loaded = state == "Ready" and now.outcome == "Loaded" and now.writable == true,
	v4 = stored.SCHEMA_VERSION == 4,
	v1FieldsEqual = #changed == 0,
	addedKeys = table.concat(added, ",")
		== "_lock,bests,contest,fair,keepsakes,pennants,season,title",
	addedFresh = #freshValues == 0,
}
return string.format(
	"2D.2 %s | Rejoin raw d10 (v1) %s -> DataState %s, outcome %s, writable %s, stored v%s | v1 fields that differ: %s | keys added: %s | added values vs fresh: %s",
	verdict(checks),
	started,
	state,
	tostring(now.outcome),
	tostring(now.writable),
	tostring(stored.SCHEMA_VERSION),
	listed(changed),
	table.concat(added, ","),
	listed(freshValues)
)
```

**2D.3 (Server).** A receipt during a migrating load. FailNext 2 makes the load's first two attempts fail (about 3 s of retries), and the d10 fixture runs MIGRATIONS[1], [2] and [3].
- **PASS:**
  - the receipt, sent while DataState is Loading, waits at least 2.5 s, then answers "PurchaseGranted";
  - Coins is 7,613 + 3,000;
  - the retry answers "already in ledger";
  - the store is v4 with the ledger {drill-d10-v1-1, drill-d17-load-1}.

```lua
-- D17 2D.3 (Server, session 2D, d17m, 4.2): a receipt that arrives while a migrating load runs
-- (Roblox re-sends pending receipts at join, and the join is when an old save migrates). FailNext 2
-- makes the load's first two attempts fail (about 3 s of retries); the d10 v1 fixture is seeded raw,
-- so the load runs MIGRATIONS[1], [2] and [3]. The receipt must wait for the writable v4 profile and
-- pay once; its retry pays nothing.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17m", "session 2D runs on Store tag d17m (E2), not " .. tostring(TAG))
local D10 =
	[==[{"shopBought":{"patch":1},"SCHEMA_VERSION":1,"index":{"lumina:frosted":300,"patch:plain":312},"lastSeen":1791844984,"tutorialStep":6,"slotsBought":1,"slots":{"s5":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s1":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s4":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s3":{"crop":"","plantedAt":0,"accruedAt":0,"waterReadyAt":0,"growthSec":0,"instantGrows":0},"s2":{"crop":"lumina","plantedAt":1791844310,"accruedAt":1791844984,"waterReadyAt":1791844940,"growthSec":448,"instantGrows":1}},"coins":7613,"records":{"heaviestCrop":"patch","harvests":13,"heaviestMutation":"frosted","heaviestLbs":777,"coinsEarned":5867},"daily":{"lastDay":20738,"tile":4},"shopWindow":5972816,"growTokens":2,"goldenDone":true,"rowsPaid":{"patch":true},"seeds":{"atlantic":2,"jarrahdale":2,"patch":4,"lumina":1},"receipts":{"drill-d10-v1-1":1791844923}}]==]
assert(
	#D10 == 1002 and djb2(D10) == 1927532104,
	"the d10 fixture did not arrive intact (" .. #D10 .. " bytes, djb2 " .. djb2(D10) .. ")"
)
local v1 = decode(D10)
local failing = tostring(H:Invoke("FailNext", 2))
local started = ""
task.spawn(function()
	started = rejoin(D10, true)
end)
local t0 = os.clock()
while P:GetAttribute("DataState") ~= "Loading" and os.clock() - t0 < 30 do
	task.wait()
end
local sawLoading = P:GetAttribute("DataState") == "Loading"
local sentAt = os.clock()
local first = receipt("drill-d17-load-1")
local waited = os.clock() - sentAt
local coins1 = P:GetAttribute("Coins")
local again = receipt("drill-d17-load-1")
local coins2 = P:GetAttribute("Coins")
local stored = peek()
local checks = {
	failing = failing == "failing next 2",
	sawLoading = sawLoading,
	started = started == "started",
	waitedForTheLoad = waited >= 2.5,
	grantedOnce = first == "PurchaseGranted" and coins1 == v1.coins + COINS_S,
	notTwice = again == "PurchaseGranted (already in ledger)" and coins2 == coins1,
	ledger = type(stored) == "table"
		and stored.SCHEMA_VERSION == 4
		and stored.coins == v1.coins + COINS_S
		and stored.receipts["drill-d10-v1-1"] ~= nil
		and stored.receipts["drill-d17-load-1"] ~= nil
		and #diffs(ZERO_FAIR, stored.fair) == 0,
}
return string.format(
	"2D.3 %s | FailNext: %s | Rejoin raw d10 %s; DataState Loading seen %s | Receipt drill-d17-load-1 sent while Loading: %s after %.2f s, Coins %s; again: %s, Coins %s | stored v%s, coins %s, receipts %s",
	verdict(checks),
	failing,
	started,
	tostring(sawLoading),
	first,
	waited,
	tostring(coins1),
	again,
	tostring(coins2),
	tostring(stored and stored.SCHEMA_VERSION),
	tostring(stored and stored.coins),
	canon(stored and stored.receipts)
)
```

**2D.4 (Server).** Hunk probe 1, reconcile. The probe is seeded raw with:
- fair {card {holes 2}};
- pennants {regatta_1 true, regatta_2 false, guess_3 "yes"};
- bests {regatta 412.6, guess 0, pull −5, kite "high"}.

**PASS:**
- Loaded and writable;
- fair is {card {0, 2, 0, 0, 0}, guess zeros, ducks zeros};
- pennants is {regatta_1};
- bests is {regatta 412, guess 0, pull 0};
- every other field is untouched.

Without the 4.2 list entries, the strays would be kept verbatim. The console has one `PlayerData: reconciled the profile of Partydude896: ...` line naming those warnings (any order).

```lua
-- D17 2D.4 (Server, session 2D, d17m, 4.2): hunk probe 1, reconcile. A v4 profile carrying stray
-- values in the three new fields is seeded raw. reconcile must treat pennants as a set (SET_FIELDS:
-- only "id" -> true survives), bests as a whole map (WHOLE_MAP_FIELDS: finite numbers floored and
-- clamped at 0, a 0 kept, a string dropped) and fair as nested whole numbers (missing fields 0).
-- Without the 4.2 list entries those strays would be kept verbatim. Every other field is untouched.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17m", "session 2D runs on Store tag d17m (E2), not " .. tostring(TAG))
local base = stripLock(peek())
assert(
	type(base) == "table" and base.SCHEMA_VERSION == 4,
	"run 2D.1-2D.3 first (d17m must hold a v4 profile)"
)
local probe = deepCopy(base)
probe.fair = { card = { holes = 2 } }
probe.pennants = { regatta_1 = true, regatta_2 = false, guess_3 = "yes" }
probe.bests = { regatta = 412.6, guess = 0, pull = -5, kite = "high" }
local started = rejoin(HttpService:JSONEncode(probe), true)
local state = waitResolved(45)
local stored = peek()
local now = session()
local expectFair = deepCopy(ZERO_FAIR)
expectFair.card.holes = 2
local newFields = diffs({
	fair = expectFair,
	pennants = { regatta_1 = true },
	bests = { regatta = 412, guess = 0, pull = 0 },
}, {
	fair = stored.fair,
	pennants = stored.pennants,
	bests = stored.bests,
})
local others = diffs(base, stripLock(stored), { fair = true, pennants = true, bests = true })
local checks = {
	started = started == "started",
	loaded = state == "Ready" and now.outcome == "Loaded" and now.writable == true,
	reconciled = #newFields == 0,
	othersUntouched = #others == 0,
}
return string.format(
	"2D.4 %s | Rejoin raw (strays) %s -> DataState %s, outcome %s | fair, pennants, bests vs expected: %s | other fields that moved: %s | stored fair %s, pennants %s, bests %s (the console lists the reconcile warnings)",
	verdict(checks),
	started,
	state,
	tostring(now.outcome),
	listed(newFields),
	listed(others),
	canon(stored.fair),
	canon(stored.pennants),
	canon(stored.bests)
)
```

**2D.5 (Server).** Hunk probe 2, the dev seed and devSession. A merge seed: `{"fair":{"ducks":{"found":3}},"pennants":{"guess_1":true},"bests":{"guess":4}}`.

**PASS:**
- Loaded and writable;
- fair.card keeps holes 2, and fair.guess is unchanged;
- fair.ducks is {0, 3, 0, 0};
- pennants is {regatta_1, guess_1};
- bests is {guess 4};
- Session's fair equals the stored fair;
- every other field is untouched, settle fields aside.

```lua
-- D17 2D.5 (Server, session 2D, d17m, 4.2): hunk probe 2, the dev seed and devSession. A merge
-- seed (DevHooks Rejoin without "raw", PlayerData's dev Seed) touching the three new fields: fair
-- merges one level deep (the ducks block given replaces that block and reconcile zero-fills it; card
-- and guess stay), pennants merges into the set, bests is replaced wholesale. devSession must show
-- the fair block. Without the 4.2 list entries the seed would leave all three as they were.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17m", "session 2D runs on Store tag d17m (E2), not " .. tostring(TAG))
local base = stripLock(peek())
assert(
	type(base) == "table" and type(base.fair) == "table" and base.fair.card.holes == 2,
	"run 2D.4 first (d17m must hold its reconciled probe)"
)
local SEED = '{"fair":{"ducks":{"found":3}},"pennants":{"guess_1":true},"bests":{"guess":4}}'
local started = rejoin(SEED, false)
local state = waitResolved(45)
local stored = peek()
local now = session()
local expectFair = deepCopy(base.fair)
expectFair.ducks = { day = 0, found = 3, home = 0, fullDays = 0 }
local newFields = diffs({
	fair = expectFair,
	pennants = { regatta_1 = true, guess_1 = true },
	bests = { guess = 4 },
}, {
	fair = stored.fair,
	pennants = stored.pennants,
	bests = stored.bests,
})
local fairShown = diffs(stored.fair, now.fair)
-- A merge seed keeps what the released session last saved, so the settle fields may have moved.
local skip = deepCopy(SETTLE)
skip.fair, skip.pennants, skip.bests = true, true, true
local others = diffs(base, stripLock(stored), skip)
local checks = {
	started = started == "started",
	loaded = state == "Ready" and now.outcome == "Loaded" and now.writable == true,
	merged = #newFields == 0,
	sessionShowsFair = now.fair ~= nil and #fairShown == 0,
	othersUntouched = #others == 0,
}
return string.format(
	"2D.5 %s | Rejoin with seed %s -> DataState %s, outcome %s | fair, pennants, bests vs expected: %s | Session fair vs stored: %s | other fields that moved (settle fields aside): %s | Session fair %s",
	verdict(checks),
	started,
	state,
	tostring(now.outcome),
	listed(newFields),
	listed(fairShown),
	listed(others),
	canon(now.fair)
)
```

**2D.6 (Server).** A raw v5 on 4.2.

**PASS:**
- DataState Unsaved, and the outcome is Newer, writable false;
- SaveNow is refused;
- the receipt drill-d17-v5-1 answers NotProcessedYet;
- the store equals the v5 seed: no lock, no ledger entry, and futureField kept.

```lua
-- D17 2D.6 (Server, session 2D, d17m, 4.2): saves only move forward on 4.2 too. A raw v5 profile
-- (the stored v4 with SCHEMA_VERSION 5 and an unknown field) must load as Newer: DataState
-- "Unsaved", SaveNow refused, a receipt left waiting, and the store never written.
assert(D17_PRELUDE == true, "paste the D17 server prelude above this body")
assert(TAG == "d17m", "session 2D runs on Store tag d17m (E2), not " .. tostring(TAG))
local base = stripLock(peek())
assert(type(base) == "table" and base.SCHEMA_VERSION == 4, "d17m must hold a v4 profile")
local v5 = deepCopy(base)
v5.SCHEMA_VERSION = 5
v5.futureField = "v5 marker"
local started = rejoin(HttpService:JSONEncode(v5), true)
local state = waitResolved(45)
task.wait(2) -- the join hooks after markReady
local now = session()
local saved = tostring(H:Invoke("SaveNow", P.Name))
local decision = receipt("drill-d17-v5-1")
local stored = peek()
local changed = diffs(v5, stored)
local checks = {
	started = started == "started",
	unsaved = state == "Unsaved",
	newer = now.outcome == "Newer" and now.writable == false,
	saveRefused = saved == "refused",
	receiptWaits = decision == "NotProcessedYet",
	storeUntouched = #changed == 0,
}
return string.format(
	"2D.6 %s | Rejoin raw v5 %s -> DataState %s, outcome %s, writable %s | SaveNow %s | Receipt drill-d17-v5-1 %s | store vs the v5 seed (no lock, no ledger entry): %s",
	verdict(checks),
	started,
	state,
	tostring(now.outcome),
	tostring(now.writable),
	saved,
	decision,
	listed(changed)
)
```

**Console for 2D:**
- the mode line for _d17m;
- two `PlayerData: load u_45671162 try 1 failed: dev FailNext` / `try 2` lines (2D.3);
- the reconcile line (2D.4);
- `PlayerData: profile from a newer build (v5) for Partydude896; shown, never written` (2D.6).

Nothing else from PlayerData or MonetizationService.

### 2.1 Part 2 closes

1. E1 with `BUILD "d42"` is still PASS: the drill wrote no script.
2. E4's last line lists no Dev* attribute anywhere.
3. The Game Master mirrors Studio and runs `node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/giant-pumpkin`. schema-guard reads version 4 over the snapshot's 3 (63511b45536c0867), and S2 and S3 are clean.

**Part 2 PASS:** every line PASS and the gate PASS. Then the reviewer's re-check of the code as written, the preflight, and Aiden's Alt+P.

## If a step fails

| Where | What it means | What happens |
|---|---|---|
| E1 v586 (1.0) | Studio is not v586 | STOP; the GM finds what changed before anyone drills |
| 1A.1 seedExact, 1A.4 | v586's own load or save changed a v3 field | a finding against v586, not 4.2; STOP and report (the live game is v586) |
| 1B.1 storeUntouched or receiptWaits | v586 would overwrite a v4 save or take a receipt it cannot record | **CRITICAL**: the rollback note in Aiden's 4.2 ask is wrong; Drop 4.2 does not ship until the architect and the GM re-plan, and the GM corrects the ask before Aiden presses |
| E1 d42 (2.0) | the written code is not the reviewed draft | luau-scripter rewrites it from `drafts/d42` and checks bytes and djb2 |
| 2A.1, 2A.2, 2B.1, 2C.1, 2D.1-2D.6 | 4.2's migration, reconcile or ledger path differs from the blueprint | luau-scripter restores the two v586 Sources from src-mirror at 5c17de9 (E1 v586 PASS proves it) and fixes the draft; luau-reviewer re-checks the fix; then D17 runs again from 1.0 on a new tag set (see "Re-running D17" below); nothing is published |
| a chunk errors (not a FAIL line) | the chunk or a precondition | stop play, E4, read the error; never retry with edits to the game |

**Rollback.** The drill writes only Studio drill stores and ServerStorage attributes. E4 removes the attributes. The stores `_Studio_d17*` are Studio-only and no live server reads them, so nothing on the live game changes.

### Re-running D17

Part 2 cannot run again on d17, d17n and d17m. Its first load has already migrated d17, and 2C.1 has paid drill-d17-newer-1 into d17n, so E3 can no longer carry F or P4, and 1.1 forbids reusing a tag. The same restart applies when an E3 read reports the lock still set after 30 s (a release that Stop cut off): E3 will not carry that store, and the next load would rewrite it.

A re-run therefore starts at 1.0, Part 1 included, on the restored v586 code (E1 v586 must PASS), with the tag set d17b, d17bn and d17bm:

1. Change the tag literals d17 → d17b, d17n → d17bn and d17m → d17bm, messages included, in exactly these places:
   - E2's `local TAG` and its `assert(TAG == ...)` line;
   - E3's `local READ_TAG` and its `assert(READ_TAG == ...)` line;
   - E4's `if tag == ...` line;
   - the `assert(TAG == ...)` line of 1A.1, 1A.2, 1A.4, 1B.1, 2A.1, 2A.2, 2B.1, 2C.1 and 2D.1 to 2D.6;
   - the tag in the messages of 1B.1's and 2D.1's verdict lines (`first join on d17n`, `first join on d17m`, `d17m was not empty`) and of the asserts in 2D.4, 2D.5 and 2D.6 (`d17m must hold ...`);
   - the fixture template's `"store"` value (`GiantPumpkinPlayer_v1_Studio_d17`);
   - the store names in the console expectations (Console for 1A: `GiantPumpkinPlayer_v1_Studio_d17`; Console for 1B and 2D: `_d17n` and `_d17m`);
   - every step's `TAG` and `READ_TAG` setting.

   SEED_V3's `"title":"d17"` and 1A.4's title check stay "d17": they are the profile's title, not a tag.
2. 1.1 must show the three new tags empty.
3. E1's D42 rows and SUMS.d42 take the fixed draft's numbers, as E1 says.
4. The fixture is filed as `drills/fixtures/d17b-v3-profile.json`, with that run's own F and P4.
