# D5: the fair's drills (Drop 5 "The fair's games", the core games)

**Status: PLAN, not run.** Drafted 2026-10-25 by luau-scripter (report 232) against Studio read-only (Edit reads only: no write, no play session) and the mirror. Every block below is one complete execute_luau call, linted exactly as it is sent: StyLua 2.5.2 `--check` clean with the game's stylua.toml, Selene 0.29.0 (std roblox) 0 errors. No chunk has run in a play session yet; the first run is the test of the plan.

**Scope (GM decision 81, core games first):** D18 (card rules), D19 (the regatta), D22 (guess), D23 (ducks, no keepsake: S6 is cut), D24 (season ties), D25 (the closed fair, rebase 185) and D26 (#64's collision groups in play, rebase 185). D20 (the pull) and D21 (the kite) move to Drop 5.1 with their games. The re-runs are one section at the end.

**Sources:**
- `architecture-v2-drop5.md`, "Drills" (D18-D24, the re-runs) and GM decisions 81-83;
- `reports/v2/185-roblox-architect-drop5-rebase.md` (D25: DevSimulateLive; D26: #64 at runtime; Test 4 and Test 8);
- the code reports 226 (FairRules, Balance, Content), 229a (FairCardService, FairRoundService), 229b (RegattaService, GuessService, DucklingService), 229c (Main's wiring and the 230/230b fixes), and the reviews 230 and 230b;
- the house format: `drills/d17-save-v4.md` and how it ran, `reports/v2/223-drills-d42.md`.

**The code under test:** Studio's Drop 5 build when the drills start: the server as 229c left it (with 230c's and 234's one-line fixes), step 3a's FairPlay and FairCard, and step 3b's Client.Regatta, GuessStand, Ducklings and PropLife (reports 231b and 231c; mirror commit 70eb25a: 67 scripts). E1 pins it to the committed mirror the drills run on. Read in Studio for this plan (2026-10-25): Main's DevHooks op Fair is exactly `DevHooks:Invoke("Fair", subOp, a, b, c)` with State, Result `gameId mark [best]`, Featured `[t]`, Rounds, Race, Guess `[lbs]` and Ducks `[csv]`; Balance has `Regatta.RushedShare = 0.45` and `Guess.SizeJitterShare = 0.02`; the four Fair_* RemoteEvents exist. Read in the mirror at 70eb25a: step 3b changed no server rule the drills check (FairCardService's change is the init order; Balance's new rows are client tunings), and Content's regatta reachStuds is now 60 (no drill tests the regatta's reach; C2 reads the guess's reach from Content). The plan works with or without step 3b's clients (see "Assumptions").

**When:** after step 3 and its reviews, with the mirror committed and its gate clean; before the walkthrough and blind play. Four play sessions of about 4 to 5 minutes, one at a time; about 25 minutes with E0, E1, E2 and E4.

**Why kits.** Each call's text is sent by the operator, so its size is session time: D17's 16-KB calls made session 1A last 9 minutes. The helpers therefore travel once: E0 stores a server kit and a client kit on ServerStorage before the first session, S0 and C0 load them at the start of each play session, and every drill call is a short header (about 2 KB) plus its body. The largest drill call is under 9 KB.

## What D5 proves, and where

| Blueprint line | Step (session.chunk: check id) |
|---|---|
| **D18** a clear punches once per game per day, and a second clear the same day does not | B2: D18.1 |
| the featured game punches 2 | B2: D18.2 |
| the full card pays the day's prize once: a rejoin and a repeat clear pay nothing more (the blueprint's "fourth hole" is the third: Holes 3 in the core release) | B2: D18.3a; B9: D18.3b |
| 00:00 UTC rolls the card: clears at 23:59:59 and 00:00:01 land on two cards | B3: D18.4 |
| pennants pay once ever (100/250/500), and bests keep the better | B2: D18.5 |
| an unwritable profile records nothing | B9: D18.8 (and A1: D25.3, closed) |
| coins, seeds, punch and pennant land in one update (PeekStore after one SaveNow) | B2: D18.7 |
| the race row resolves to the week's variety, and outside the season to 2 Lumina | B4: D18.6a; B9: D18.6c; B5: D18.6b (paper, eight days) |
| (added) the card's Ui_Notify rows 31-34, in order | B6: D18.9 |
| **D19** the judge's four kinds at their edges | D1: D19.1 (paper); B1-B6: D19.4b, D19.4c (live) |
| a fixed 47-tap script at 0.80 finishes in 37.7 s ± 0.1 | D1: D19.0 (37.69 s from 0.5 s, on paper); D2-D4: D19.R1 (from GO + 0.03 s: 37.22 s, 372 ds, the stroke at GO counting, 230b #3) |
| the same with a constant 200 ms delay | D19.R2 (37.42 s, 374 ds, three pennants' tier kept) |
| the same with ±80 ms jitter (no tier changes) | D19.R3 (a fixed ±80 ms list: 38.62 s, 386 ds, tier kept; see ISSUES #1 in report 232 for random jitter) |
| racers finish at their paces | B6: D19.4c (each racer's FinishDs appears at its pace, live); D3 (390/435/460/490/530 at Done) |
| a stopped paddler reaches DNF at 150 s | B6: D19.4c |
| places sort; a leaver gets DNF | D3: D19.R1 (place 1), D19.R5 (place 2, behind Mabel); A4: D19.6 (Fair_Leave); A5, A6: D19.7s, D19.7c (a leave: Main's leave through DevHooks Rejoin) |
| gathering ends early when everyone near is in a lane | every race: GO 2.9-3.5 s after the start (CountdownSeconds 3, never GatherSeconds 8) |
| the 7th starter waits for the next race | **not drillable solo** (see "Not drillable in a solo session") |
| (added) rhythm beats speed (GM decision 83); mashing makes no headway; R1 alone punches and pays pennants | D1: D19.2; B6: D19.4c; D3: D19.8; D4: D19.9 |
| **D22** one guess per day | C2: D22.2 (a waiting guess blocks another); C5: D22.4b (after the reveal) |
| the reveal at the round end (DevContestRoundSeconds 60) and at the next join | C5: D22.4; C6: D22.7, D22.8; C7: D22.78c |
| the punch only the same day | C6: D22.7 (yesterday's guess: pennant and best, no punch) against D22.8 (today's: the punch) |
| closed after the day's last useful boundary | C8: D22.9 (GuessOpen at 23:58:25 true, at 23:59:35 false) |
| band edges at exactly 20, 10, 5 and 2 % | B5: D22.6 (paper, 14 guesses); live: 2.19 % (band 3, C5), 0 % (band 4, C6) and exactly 20 % (band 1, C6) |
| an attribute census shows the true weight never published before a reveal | C1: D22.1c; C3: D22.3; C6: D22.5; C8: D22.10 (since 230b #1, never at all, and never the guess's lbs) |
| (added) reach; the shown size is never the weight | C2: D22.2; C1: D22.1 |
| **D23** spots deterministic for a day, with the area rules | B5: D23.1 (seven days); C1: D23.1s; C6: D23.5 |
| a find at 8 studs or less, home at 12 or less | C2: D23.2 |
| kept across a same-day rejoin, reset by a new day | C3: D23.3; C6: D23.5 |
| the parade window | C4: D23.4 (no partner: row 37's b is 0); two players: **not drillable solo** |
| fullDays gives pennants at 1, 3 and 7 (no keepsake: S6 is cut) | C4: D23.4 (1); C7: D23.6 (2: none), D23.7 (3), D23.8 (7); C8: D23.9 |
| **D24** the featured index across the anchor weeks | B4: D24.1 (live: Fri 13 Nov 16:00, the regatta to the ducks, the punch and the badge follow); D24.2 (dev Featured at seven times) |
| the finale pause refusing starts and guesses | B5: D24.3p (paper); B7: D24.3 (live); B8: D24.4 (a start and a guess refused, every other condition met); B9: D24.5 |
| **D25** DevSimulateLive: the server counts as live, so Fair.LiveEnabled false closes it; nothing is granted; every Fair_* handler refuses | A1: D25.1, D25.2, D25.3; A2: D25.4 (and D25.6, what the client shows); A3: D25.5 |
| running rounds abandon | A5: D25.8; A6: D25.10; reopening A3: D25.7, A5: D25.9 |
| **D26** the groups FolkRigs and Characters, not collidable, every Hub rig part and every character part in its group, at the start, after 60 s and after a costume swap (and a respawn) | A1: D26.1s; A5: D26.2s; A7: D26.3s, D26.4s |
| walking into each rig never yields Climbing, while the keeper's tap and a tap on Fern still work | A2: D26.1c; A6: D26.2c; A8: D26.3c |

## Rules for every call

- **The place.** Every chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405` first. The studio_id comes from `list_roblox_studios` (place Heavyweight Harvest, 94361761899405).
- **Play sessions:**
  - one at a time, under `ServerStorage.DevPlayLock`; Studio is shared with the build agents, so nobody writes to Studio while a session runs;
  - at most 5 minutes each (the session table gives each one's budget); a solo Play (`start_stop_play`, `is_start: true`), never a local server;
  - E2 right before each one, and E4 the very next call after each stop;
  - always stop with `start_stop_play` `is_start: false`, then check that `get_studio_state` shows Edit.
- **The stores.** Store mode only, on fresh Studio drill stores `GiantPumpkinPlayer_v1_Studio_d5x<letter>`: d5xa, d5xb, d5xc and d5xd, a new letter for every re-run (E2 refuses a used one). PlayerData adds `_Studio_<tag>` in Studio and refuses the launch store there; StandingsService writes its Studio race store only for a planted Prize, which no D5 profile has. Studio's API access must be on.
- **The account.** Partydude896 (45671162), the creator. A new profile gets E2's DevSeedJson at its first load (tutorial done, 1,000 coins, today's gift claimed), so no tutorial step or gift panel runs during the drills.
- **Every block is one call**, sent whole: a block marked (Server) with `datamodel_type "Server"`, (Client) with `"Client"`, (Edit) with `"Edit"`. A drill block starts with its header, which takes the session's kit as locals and stops at once without it: every session starts S0 (Server) then C0 (Client). S0 waits up to 20 s for the player; the client header waits up to 30 s for the profile, the patch, a live character and the loading screen, so S0 may be sent as soon as Play starts.
- **Verdicts.** Every check prints one line: `<id> PASS | values` or `<id> FAIL (<the checks that failed>) | values`. A chunk returns its lines joined. On a FAIL:
  1. finish the session's remaining chunks only when the plan says the step is independent (each session's notes say which), else stop;
  2. copy every line;
  3. stop play, then run E4;
  4. report (see "If a step fails").
  A chunk that errors (not a FAIL line) stops the session: stop play, E4, read the error; never retry with edits to the game.
- **Waits.** No chunk waits more than 45 s (D17's longest wait). A chunk that waits for a race, the reveal or the director and runs out returns one line, `<chunk> WAITING: ...`, having sent and written nothing; send it again until it returns its checks.
- **Background work.** Some chunks start a race, a recorder or a director in a background thread (`task.spawn`) and return at once; later chunks read what it kept in `_G` (the Server and the Client datamodels each have their own `_G`, which lasts for the play session). While a client race runs, no other chunk moves the character.
- **No other Dev attribute.** E2 refuses to start while any Dev* attribute that is not D5's is on ServerStorage, so a leftover DevDayOffset, DevOwnedPasses or another drill's tag stops it.
- **Hands off.** Nothing here saves or publishes the place. Alt+P is Aiden's. No chunk writes a script, a part or a Source; the only Edit writes are ServerStorage attributes: E0's kits (`DevD5KitS*`, `DevD5KitC*`), E2's session settings, and E4 taking them off. **Before any publish** (Aiden may press Alt+P whenever the build looks ready): stop the session that runs, then E4 with `DROP_KIT true` (and E0 again before the next session). The kits are inert text that no game script reads (loadstring runs only in S0 and C0, in the MCP's play context), but no Dev attribute belongs in a published place.
- **Results** go to `reports/v2/<n>-drills-d5.md`, in the 223 format, with every returned line.

## The sessions

| Session | E2 settings | Drills | Chunks in order | Budget |
|---|---|---|---|---|
| A, the closed fair and #64 | TAG d5xa; CLOCK 1794657600 (Sat 14 Nov 12:00 UTC: day 20771, the ducks featured, prize row 6); ROUND_SECONDS 0; SIMULATE_LIVE true | D25 (boot closed, the close mid-race), D19's leavers, D26 | S0, C0, A1 S, A2 C, A3 S, A4 C, A5 S, A6 C, A7 S, A8 C | about 4.5 min |
| B, the card and the long race | TAG d5xb; CLOCK 1794052800 (Sat 7 Nov 12:00: day 20764, the Regatta featured, prize row 5, lumina3); ROUND_SECONDS 0; SIMULATE_LIVE false | D18, D24, D19's judge live, mashing, the racers' paces and the 150-s DNF; the paper checks | S0, C0, B1 C, B2 S, B3 S, B4 S, B5 S, B6 C (sent again until R4 is over), B7 S, B8 C, B9 S | about 4.7 min |
| C, guess and ducks | TAG d5xc; CLOCK 1794225600 (Mon 9 Nov 12:00: day 20766, the Regatta featured, prize row 1); ROUND_SECONDS 60; SIMULATE_LIVE false | D22, D23 | S0, C0, C1 S, C2 C, C3 S, C4 C, C5 C, C6 S, C7 C, C8 S | about 4.5 min |
| D, the regatta's finishes | TAG d5xd; CLOCK 1794484800 (Thu 12 Nov 12:00: day 20769, the Regatta featured, prize row 4); ROUND_SECONDS 0; SIMULATE_LIVE false | D19's scripted finishes (the stroke at GO, +200 ms, ±80 ms, second place) and the judge on paper | S0, C0, D1 S, D2 C, D3 C (sent again until the races are over, about 3 min 15 s), D4 S | about 4.7 min |

The four stores and clocks are independent, so the sessions can run in any order; A first is suggested (the switch that protects a mid-build publish, and live bug #64). Within a session the chunks run in the order given, each as soon as the last returns. Two things hold the pace: B waits for R4's 150-s limit (B2-B5 run inside it), and D's four races run about 3 minutes 15 seconds (nothing else runs then).

**The night:** E1 (Edit clean, the build pinned), E0 (the kits, once), then the four sessions, then E1 again and the last session's E4 with `DROP_KIT true` (or E4 alone with it, after the last session's own E4).

**Per session:** 1. E2 with the session's settings. 2. Play. 3. S0, C0, then the session's blocks. 4. Stop, `get_studio_state` shows Edit. 5. E4 with the session's TAG. E4's store line is the session's end state (below each session).

## The Edit chunks

### E1: identity (read only)

Run it before E0 (Edit must be clean) and again after the night's last E4 (the drills write no script, and DROP_KIT took the kits off). Set EXPECT_COUNT and EXPECT_SUM from the committed mirror the drills run on, from the repo root:

`node -e "const m=require('./T-Interactive/games/giant-pumpkin/src-mirror/.mirror-manifest.json');let s=0;for(const f of Object.values(m.files))s+=f.hash;console.log(m.count,s)"`

(2026-10-25, at commit 70eb25a, after step 3b: `67 141290392332`.) A different count or sum means Studio is not the mirrored build: STOP and mirror again before any drill.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 E1 identity (execute_luau, datamodel_type "Edit"; READ ONLY, writes nothing). The place
-- against the build under test: the script count and djb2 sum of the mirror at the commit the
-- drills run on (EXPECT_COUNT and EXPECT_SUM, from the node line in the plan), the one
-- ProcessReceipt site, no AgentHelpers, the Balance rows the plan's numbers assume, Main's DevHooks
-- Fair op and the four Fair_* RemoteEvents, step 3b's client modules (reported, not required) and
-- no Dev* attribute left in Edit.
local EXPECT_COUNT = 0 -- set before the run: the mirror manifest's count
local EXPECT_SUM = 0 -- set before the run: the sum of the manifest's hashes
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
local MUST_HAVE = {
	"ServerScriptService.Main",
	"ServerScriptService.Services.FairCardService",
	"ServerScriptService.Services.FairRoundService",
	"ServerScriptService.Services.RegattaService",
	"ServerScriptService.Services.GuessService",
	"ServerScriptService.Services.DucklingService",
	"ReplicatedStorage.Shared.FairRules",
	"StarterPlayer.StarterPlayerScripts.Client.FairPlay",
}

local function djb2(text: string): number
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return h
end

local function has(text: string, needle: string): boolean
	return string.find(text, needle, 1, true) ~= nil
end

local count, sum = 0, 0
local receiptSites: { string } = {}
local helpers: { string } = {}
local sources: { [string]: string } = {}
for _, serviceName in SERVICE_NAMES do
	local okService, service = pcall(game.GetService, game, serviceName)
	if okService and service then
		for _, inst in service:GetDescendants() do
			if inst:IsA("LuaSourceContainer") then
				local path = inst:GetFullName()
				local okSource, source = pcall(function()
					return (inst :: any).Source
				end)
				if string.find(path, "^ServerStorage%.AgentHelpers") then
					table.insert(helpers, path)
				elseif okSource and type(source) == "string" then
					count += 1
					sum += djb2(source)
					sources[path] = source
					for _ in string.gmatch(source, "ProcessReceipt%s*=[^=]") do
						table.insert(receiptSites, path)
					end
				end
			end
		end
	end
end

local balance = sources["ReplicatedStorage.Shared.Config.Balance"] or ""
local main = sources["ServerScriptService.Main"] or ""
local rows = {
	liveEnabledFalse = has(balance, "\t\tLiveEnabled = false,"),
	rushedShare = has(balance, "\t\tRushedShare = 0.45,"),
	jitterShare = has(balance, "\t\tSizeJitterShare = 0.02,"),
	holes = has(balance, "\t\tHoles = 3,"),
	mainFairOp = has(main, 'elseif op == "Fair" then'),
	mainFairRemotes = has(main, '"Fair_Guess", -- Drop 5'),
}
local rowsFailed: { string } = {}
for name, ok in rows do
	if not ok then
		table.insert(rowsFailed, name)
	end
end
table.sort(rowsFailed)

local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
local remoteCount, fairRemotes = 0, 0
if remotes then
	for _, child in remotes:GetChildren() do
		if child:IsA("RemoteEvent") then
			remoteCount += 1
			if string.sub(child.Name, 1, 5) == "Fair_" then
				fairRemotes += 1
			end
		end
	end
end

local missing: { string } = {}
for _, path in MUST_HAVE do
	if sources[path] == nil then
		table.insert(missing, path)
	end
end
local stepThreeB: { string } = {}
for _, name in { "Regatta", "GuessStand", "Ducklings" } do
	local present = sources["StarterPlayer.StarterPlayerScripts.Client." .. name] ~= nil
	table.insert(stepThreeB, name .. " " .. (if present then "present" else "absent"))
end

local devs: { string } = {}
for _, serviceName in { "ServerStorage", "ReplicatedStorage", "Workspace" } do
	for name in game:GetService(serviceName):GetAttributes() do
		if string.sub(name, 1, 3) == "Dev" then
			table.insert(devs, serviceName .. "." .. name)
		end
	end
end

local checks = {
	expectSet = EXPECT_COUNT > 0 and EXPECT_SUM > 0,
	count = count == EXPECT_COUNT,
	sum = sum == EXPECT_SUM,
	oneReceipt = #receiptSites == 1 and receiptSites[1] == RECEIPT_SITE,
	noHelpers = #helpers == 0,
	balanceAndMain = #rowsFailed == 0,
	remotes = remoteCount == 14 and fairRemotes == 4,
	modules = #missing == 0,
	editClean = #devs == 0,
}
local failed: { string } = {}
for name, ok in checks do
	if not ok then
		table.insert(failed, name)
	end
end
table.sort(failed)
return string.format(
	"E1 %s | %d scripts (expected %d), djb2 sum %d (expected %d) | ProcessReceipt assignments %d: %s | AgentHelpers %s | Balance and Main rows: %s | Remotes %d RemoteEvents, Fair_* %d | missing modules: %s | step 3b: %s | Dev attributes in Edit: %s",
	if #failed == 0 then "PASS" else "FAIL (" .. table.concat(failed, ", ") .. ")",
	count,
	EXPECT_COUNT,
	sum,
	EXPECT_SUM,
	#receiptSites,
	table.concat(receiptSites, ", "),
	if #helpers == 0 then "none" else table.concat(helpers, ", "),
	if #rowsFailed == 0 then "all present" else "MISSING " .. table.concat(rowsFailed, ", "),
	remoteCount,
	fairRemotes,
	if #missing == 0 then "none" else table.concat(missing, ", "),
	table.concat(stepThreeB, ", "),
	if #devs == 0 then "none" else table.concat(devs, ", ")
)
```

### E2: session start

Set SESSION, TAG, CLOCK, ROUND_SECONDS and SIMULATE_LIVE from the session table. CONTINUE is only for a split session (see "If a step fails").

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 E2 session start (execute_luau, datamodel_type "Edit"), right before Play. It takes the play
-- lock (ServerStorage.DevPlayLock "<agent> <os.time()>", free when unset, mine, or older than 600
-- s), checks that the session's Studio drill store is fresh, and sets what the next play session
-- copies: DevDataMode "Store" and DevStoreTag TAG (the server opens GiantPumpkinPlayer_v1_Studio_
-- <TAG>, never the launch store, which PlayerData refuses in Studio anyway), DevSeasonClock,
-- DevContestRoundSeconds, DevSimulateLive, and DevSeedJson for the new profile's first load (the
-- tutorial done and today's gift claimed, so no tutorial step or gift panel runs in the drills). It
-- refuses, changing nothing, in play, under someone else's fresh lock, with a Dev* attribute that
-- is not D5's, on a used tag, or within 10 minutes of 00:00 UTC (the gift's real day).
local AGENT = "game-master" -- who runs the session
local SESSION = "A" -- the session's letter (A, B, C or D), for the line
local TAG = "d5xa" -- the session's store tag: d5x and one letter, a fresh one for every session
local CLOCK = 1794657600 -- DevSeasonClock, a whole Unix time (the session's table); 0: real time
local ROUND_SECONDS = 0 -- DevContestRoundSeconds, 30-3600 (session C: 60); 0: Contest.RoundSeconds
local SIMULATE_LIVE = true -- DevSimulateLive (session A only): the server counts as live (D25)
local CONTINUE = false -- true only to continue a split session on its own tag (its store kept)
local USER_ID = 45671162 -- Partydude896, the creator, who plays the drills
local MINE = {
	DevPlayLock = true,
	DevDataMode = true,
	DevStoreTag = true,
	DevSeasonClock = true,
	DevContestRoundSeconds = true,
	DevSimulateLive = true,
	DevSeedJson = true,
}
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
if RunService:IsRunning() then
	return "E2 REFUSED: Studio is in a play session; stop it first"
end
assert(string.match(TAG, "^d5x%a$") ~= nil, "TAG must be d5x and one letter")
assert(
	CLOCK == 0 or (CLOCK % 1 == 0 and CLOCK >= 1792771200),
	"CLOCK must be 0 or a whole Unix time from the season's open"
)
assert(
	ROUND_SECONDS == 0 or (ROUND_SECONDS % 1 == 0 and ROUND_SECONDS >= 30 and ROUND_SECONDS <= 3600),
	"ROUND_SECONDS must be 0 or a whole number in 30-3600"
)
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
local foreign: { string } = {}
for name, value in ServerStorage:GetAttributes() do
	local kitPart = string.sub(name, 1, 8) == "DevD5Kit" -- E0's, kept for the night
	if string.sub(name, 1, 3) == "Dev" and not MINE[name] and not kitPart then
		table.insert(foreign, name .. "=" .. string.sub(tostring(value), 1, 40))
	end
end
if #foreign > 0 then
	return "E2 REFUSED: Dev attributes that are not D5's: " .. table.concat(foreign, ", ")
end
if
	type(ServerStorage:GetAttribute("DevD5KitS1")) ~= "string"
	or type(ServerStorage:GetAttribute("DevD5KitC1")) ~= "string"
then
	return "E2 REFUSED: no D5 kits on ServerStorage: run E0 first"
end
local storeName = "GiantPumpkinPlayer_v1_Studio_" .. TAG
local okStore, store = pcall(DataStoreService.GetDataStore, DataStoreService, storeName)
if not okStore or store == nil then
	return "E2 FAILED: GetDataStore " .. storeName .. ": " .. tostring(store)
end
local options = Instance.new("DataStoreGetOptions")
options.UseCache = false
local okGet, stored = pcall(store.GetAsync, store, "u_" .. USER_ID, options)
if not okGet then
	return "E2 FAILED: GetAsync " .. storeName .. ": " .. tostring(stored)
end
if CONTINUE then
	if not (type(stored) == "table" and stored.SCHEMA_VERSION == 4 and stored._lock == nil) then
		return "E2 REFUSED: CONTINUE needs a v4 profile with no lock in " .. storeName
	end
elseif stored ~= nil then
	return "E2 REFUSED: "
		.. storeName
		.. " already holds a profile (a used tag): take the next letter"
end
local now = os.time()
local today = now // 86400
local toMidnight = (today + 1) * 86400 - now
if toMidnight < 600 then
	return "E2 REFUSED: "
		.. toMidnight
		.. " s to 00:00 UTC, the gift seed's day; wait for the new day"
end
local seed = string.format('{"tutorialStep":6,"coins":1000,"daily":{"lastDay":%d,"tile":1}}', today)
ServerStorage:SetAttribute("DevPlayLock", AGENT .. " " .. now)
ServerStorage:SetAttribute("DevDataMode", "Store")
ServerStorage:SetAttribute("DevStoreTag", TAG)
ServerStorage:SetAttribute("DevSeasonClock", if CLOCK > 0 then CLOCK else nil)
ServerStorage:SetAttribute(
	"DevContestRoundSeconds",
	if ROUND_SECONDS > 0 then ROUND_SECONDS else nil
)
ServerStorage:SetAttribute("DevSimulateLive", if SIMULATE_LIVE then true else nil)
ServerStorage:SetAttribute("DevSeedJson", if CONTINUE then nil else seed)
return string.format(
	"E2 session %s: lock %s (found %s) | %s %s | DevSeasonClock %s (%s UTC) | DevContestRoundSeconds %s | DevSimulateLive %s | DevSeedJson %s | os.time %d (%s UTC)",
	SESSION,
	tostring(ServerStorage:GetAttribute("DevPlayLock")),
	tostring(lock),
	storeName,
	if CONTINUE then "continued (v4, no lock)" else "fresh",
	tostring(ServerStorage:GetAttribute("DevSeasonClock")),
	if CLOCK > 0 then os.date("!%a %d %b %H:%M:%S", CLOCK) else "real time",
	tostring(ServerStorage:GetAttribute("DevContestRoundSeconds")),
	tostring(ServerStorage:GetAttribute("DevSimulateLive")),
	tostring(ServerStorage:GetAttribute("DevSeedJson")),
	now,
	os.date("!%a %d %b %H:%M:%S", now)
)
```

### E4: session end

Set TAG to the session's, and `DROP_KIT true` only after the night's last session. It removes E2's attributes (and DevSimulateLive, which session A's server turned off only in play), keeps E0's kits for the next session unless DROP_KIT, then reads the store once its lock clears.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 E4 session end (execute_luau, datamodel_type "Edit"), the very next call after every stop. It
-- takes off what E2 put on ServerStorage (the lock only when it is mine), lists what is left,
-- scans the other services for Dev*, Fair*, Guess* and Duck* attributes (none belongs in Edit),
-- then reads the session's store once its _lock clears (up to 30 s for the stopping server's
-- release). It never writes the store. It refuses in play: stop first, never leave a session
-- running.
local AGENT = "game-master" -- the same as E2's
local TAG = "d5xa" -- the session's tag, as E2 set it
local DROP_KIT = false -- true only in the night's last E4: it removes E0's DevD5Kit attributes
local USER_ID = 45671162
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
if RunService:IsRunning() then
	return "E4 REFUSED: Studio is still in a play session; stop it first"
end
assert(string.match(TAG, "^d5x%a$") ~= nil, "a d5x drill tag only")
local out: { string } = {}
local function drop(name: string, why: string)
	ServerStorage:SetAttribute(name, nil)
	table.insert(out, name .. " removed (" .. why .. ")")
end
if ServerStorage:GetAttribute("DevDataMode") == "Store" then
	drop("DevDataMode", "Store")
end
local tag = ServerStorage:GetAttribute("DevStoreTag")
if type(tag) == "string" and string.match(tag, "^d5x%a$") then
	drop("DevStoreTag", tag)
end
for _, name in { "DevSeasonClock", "DevContestRoundSeconds", "DevSimulateLive", "DevSeedJson" } do
	local value = ServerStorage:GetAttribute(name)
	if value ~= nil then
		drop(name, string.sub(tostring(value), 1, 24))
	end
end
local lock = ServerStorage:GetAttribute("DevPlayLock")
if type(lock) == "string" and string.sub(lock, 1, #AGENT + 1) == AGENT .. " " then
	drop("DevPlayLock", lock)
else
	table.insert(out, "play lock not mine, left alone: " .. tostring(lock))
end
local left: { string } = {}
local kitParts = 0
for name in ServerStorage:GetAttributes() do
	if string.sub(name, 1, 8) == "DevD5Kit" then
		if DROP_KIT then
			ServerStorage:SetAttribute(name, nil)
		else
			kitParts += 1
		end
	end
end
table.insert(
	out,
	if DROP_KIT
		then "the D5 kits removed (DROP_KIT)"
		else kitParts .. " DevD5Kit parts kept for the next session"
)
for name, value in ServerStorage:GetAttributes() do
	if string.sub(name, 1, 8) ~= "DevD5Kit" then
		table.insert(left, name .. "=" .. string.sub(tostring(value), 1, 40))
	end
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
	local found: { string } = {}
	for name in game:GetService(serviceName):GetAttributes() do
		local head = string.sub(name, 1, 3)
		if head == "Dev" or head == "Fai" or head == "Gue" or head == "Duc" then
			table.insert(found, name)
		end
	end
	if #found > 0 then
		table.insert(out, serviceName .. " carries " .. table.concat(found, ", "))
	end
end
local storeName = "GiantPumpkinPlayer_v1_Studio_" .. TAG
local okStore, store = pcall(DataStoreService.GetDataStore, DataStoreService, storeName)
if not okStore or store == nil then
	table.insert(out, "GetDataStore " .. storeName .. " failed: " .. tostring(store))
else
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local value: any = nil
	local failure: string? = nil
	local started = os.clock()
	repeat
		local ok, got = pcall(store.GetAsync, store, "u_" .. USER_ID, options)
		if not ok then
			failure = tostring(got)
			break
		end
		value = got
		local locked = type(value) == "table" and value._lock ~= nil
		if locked then
			task.wait(2)
		end
	until not locked or os.clock() - started > 30
	if failure then
		table.insert(out, "GetAsync " .. storeName .. " failed: " .. failure)
	elseif type(value) ~= "table" then
		table.insert(out, storeName .. ": " .. tostring(value))
	else
		table.insert(
			out,
			string.format(
				"%s u_%d: v%s, lock %s, coins %s | seeds %s | fair %s | pennants %s | bests %s",
				storeName,
				USER_ID,
				tostring(value.SCHEMA_VERSION),
				if value._lock ~= nil then "STILL SET" else "none",
				tostring(value.coins),
				HttpService:JSONEncode(value.seeds),
				HttpService:JSONEncode(value.fair),
				HttpService:JSONEncode(value.pennants),
				HttpService:JSONEncode(value.bests)
			)
		)
	end
end
table.insert(out, "running " .. tostring(RunService:IsRunning()))
return "E4 " .. table.concat(out, " | ")
```

### E0: the kits (once a night)

It carries both kits (the appendix shows them as files) and writes them onto ServerStorage as `DevD5KitS1..` and `DevD5KitC1..`, after checking their bytes and djb2 and that both compile. Studio-only text that no game script reads; E2 refuses to start without them, and the night's last E4 removes them.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 E0 kits (execute_luau, datamodel_type "Edit"), once before the night's first session (and
-- again only if a kit changes). It writes the server and client kits onto ServerStorage as the
-- string attributes DevD5KitS1.. and DevD5KitC1.. (Play copies them into each session; S0 loads
-- them), after checking both arrived intact (djb2) and compile. They are Studio-only text that no
-- game script reads; the night's last E4 (DROP_KIT true) removes them. Refuses in play.
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
if RunService:IsRunning() then
	return "E0 REFUSED: Studio is in a play session; stop it first"
end
local SERVER_PARTS = {
	[==[
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server kit (E0 stores it on ServerStorage; S0 loads it in each play session's server). It
-- checks the session and the build once, then keeps its helpers in _G.D5KitS for the session; each
-- server body's header takes them as locals. It reaches the game only through Main's Studio-only
-- DevHooks (Fair, Season, Rejoin, PeekStore, Session, SaveNow), attributes and PhysicsService
-- reads. Every check prints one line: "<id> PASS | values" or "<id> FAIL (<checks>) | values".
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
assert(
	RunService:IsStudio() and RunService:IsServer() and RunService:IsRunning(),
	"the Server datamodel of a Studio play session only"
)
local H = ServerStorage:WaitForChild("DevHooks", 10)
assert(H and H:IsA("BindableFunction"), "no ServerStorage.DevHooks (not a Studio play session?)")
local waitedFor = os.clock()
while #Players:GetPlayers() == 0 and os.clock() - waitedFor < 20 do
	task.wait(0.2)
end
local P = Players:GetPlayers()[1]
assert(P and #Players:GetPlayers() == 1, "exactly one player: a solo Play session")
assert(ServerStorage:GetAttribute("PlayerDataMode") == "DataStore", "D5 runs in Store mode (E2)")
local TAG = ServerStorage:GetAttribute("DevStoreTag")
assert(
	type(TAG) == "string" and string.match(TAG, "^d5x%a$") ~= nil,
	"a d5x drill store only, not " .. tostring(TAG)
)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
assert(Balance.Fair.LiveEnabled == false, "Balance.Fair.LiveEnabled must read false")
assert(
	Balance.Regatta.RushedShare == 0.45,
	"the numbers need Regatta.RushedShare 0.45 (decision 83)"
)
assert(Balance.Guess.SizeJitterShare == 0.02, "the numbers need Guess.SizeJitterShare 0.02")
assert(Balance.FairCard.Holes == 3, "the numbers need FairCard.Holes 3 (the core games)")
local Attr = Content.Attributes
local MSG = Content.MessageIndex
local G = _G :: any
local GAME = {
	guess = FairRules.gameIndex("guess"),
	ducks = FairRules.gameIndex("ducks"),
	regatta = FairRules.gameIndex("regatta"),
}
assert(
	GAME.guess == 1 and GAME.ducks == 2 and GAME.regatta == 3,
	"Content.FairGames' order changed"
)
-- What the game moves by itself between two store reads (GardenService's lastSeen).
local SETTLE = { lastSeen = true }
local POND = workspace.Map.GlasshouseGarden.MillPond

local function decode(raw: any): any
	if type(raw) ~= "string" then
		return nil
	end
	local ok, value = pcall(HttpService.JSONDecode, HttpService, raw)
	return if ok then value else nil
end

-- DevHooks Fair <sub-op> (Main, step 2c): State, Result, Featured, Rounds, Race, Guess, Ducks.
local function fair(sub: string, first: any?, second: any?, third: any?): string
	return tostring(H:Invoke("Fair", sub, first, second, third))
end

local function fairJson(sub: string, first: any?): any
	return decode(fair(sub, first))
end

local probe = fair("State")
assert(type(decode(probe)) == "table", "DevHooks Fair State answered " .. string.sub(probe, 1, 80))

-- One text per value whatever the key order or JSON form: sorted keys, whole numbers in %d.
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

-- Every path where a and b differ, "path a -> b", skipping the dotted paths in skip.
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

local function peek(): any
	return decode(H:Invoke("PeekStore", P.UserId))
end

local function session(): any
	return decode(H:Invoke("Session", P.Name)) or {}
end

-- SaveNow, once more while an autosave is in flight ("busy").
local function saveNow(): string
	local answer = ""
	for _ = 1, 5 do
		answer = tostring(H:Invoke("SaveNow", P.Name))
		if answer ~= "busy" then
			return answer
		end
		task.wait(1)
	end
	return answer
end

-- The stored profile after a SaveNow, without its lock.
local function stored(): any
	saveNow()
	return stripLock(peek())
end

-- DataState once the load has resolved: "Ready" (writable) or "Unsaved" (read-only).
local function waitResolved(timeout: number?): string
	local started = os.clock()
	while os.clock() - started < (timeout or 45) do
		local state = P:GetAttribute(Attr.DataState)
		if state == "Ready" or state == "Unsaved" then
			return state
		end
		task.wait(0.1)
	end
	return tostring(P:GetAttribute(Attr.DataState))
end

-- DevHooks Rejoin (Main: the leave, then the seed, merged or raw, then the join), the resolved
-- load and the join hooks after it (the fair's onJoin is the last of them).
local function rejoinReady(json: string?, raw: boolean?): (string, string)
	local started = tostring(H:Invoke("Rejoin", P.Name, json, if raw then "raw" else nil))
	local state = waitResolved(45)
	task.wait(1.5)
	return started, state
end

-- The season clock now and its day (DevHooks Fair Featured with no time: SeasonService.now()).
local function seasonNow(): (number, number)
	local featured = fairJson("Featured")
	return featured.t, featured.day
end

-- DevHooks Season Clock: the dev clock at t from now on (SeasonService.now() then moves on in real
-- time). setClock never waits; clockTo waits for the card's day and one pass of every fair service.
local function setClock(t: number): string
	return tostring(H:Invoke("Season", "Clock", t))
end

local function clockTo(t: number): string
	local answer = setClock(t)
	local want = FairRules.dayOf(t)
	local started = os.clock()
	while ReplicatedStorage:GetAttribute(Attr.FairDay) ~= want and os.clock() - started < 3 do
		task.wait(0.05)
	end
	task.wait(1.2)
	return answer
end

-- Returns at the start of a new os.time() second (at most 1 s), so a step has a whole second.
local function freshSecond()
	local second = os.time()
	while os.time() == second do
		task.wait()
	end
end

-- DevHooks Fair Result for the one player (FairCardService.dev Result): the Outcome as a table.
local function result(gameId: string, mark: number, best: number?): any
	local raw = fair("Result", gameId, mark, best)
	return decode(raw) or { error = raw, recorded = "no outcome" }
end

local function attrs(instance: Instance, names: { string }): string
	local out = {}
	for _, name in names do
		table.insert(out, name .. "=" .. tostring(instance:GetAttribute(name)))
	end
	return table.concat(out, " ")
end

local function waitAttr(instance: Instance, name: string, want: any, timeout: number): boolean
	local started = os.clock()
	while instance:GetAttribute(name) ~= want and os.clock() - started < timeout do
		task.wait(0.05)
	end
	return instance:GetAttribute(name) == want
end

-- The race attributes the Mill Pond carries now (none while the fair is closed).
local function raceAttrs(): { string }
	local names = {}
	for name in POND:GetAttributes() do
		if
			name == Attr.RaceState
			or name == Attr.RaceId
			or name == Attr.GatherEndsAt
			or name == Attr.RaceStartsAt
			or string.match(name, "^" .. Attr.LanePrefix .. "%d")
		then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

-- The DuckSpot marks under Workspace.Map as DucklingService reads them: SpotIndex -> Area.
local function areaOf(): { [number]: string }
	local areas = {}
	for _, mark in CollectionService:GetTagged(Content.Tags.DuckSpot) do
		local index, area = mark:GetAttribute(Attr.SpotIndex), mark:GetAttribute(Attr.Area)
		if
			mark:IsDescendantOf(workspace.Map)
			and type(index) == "number"
			and type(area) == "string"
		then
			areas[index] = area
		end
	end
	return areas
end

-- Duckling i's SpotIndex as ReplicatedStorage shows it (DuckSpot1..Count).
local function publishedSpots(): { number }
	local spots = {}
	for i = 1, Balance.Ducks.Count do
		table.insert(spots, ReplicatedStorage:GetAttribute(Attr.DuckSpotPrefix .. i) or 0)
	end
	return spots
end

-- A8's rule: distinct spots, at least one "fair", at least one other, at most one "hill".
local function spotRule(spots: { number }, areas: { [number]: string }): boolean
	local seen, fairs, others, hills = {}, 0, 0, 0
	for _, index in spots do
		if seen[index] or areas[index] == nil then
			return false
		end
		seen[index] = true
		if areas[index] == "fair" then
			fairs += 1
		else
			others += 1
		end
		if areas[index] == "hill" then
			hills += 1
		end
	end
	return fairs >= 1 and others >= 1 and hills <= 1
end

-- #64 (Main block 3b): the two groups, the Hub rigs' parts and the character's parts.
local function groupReport(): (boolean, string)
	local folk, chars = Content.CollisionGroups.FolkRigs, Content.CollisionGroups.Characters
	local registered = PhysicsService:IsCollisionGroupRegistered(folk)
		and PhysicsService:IsCollisionGroupRegistered(chars)
	local apart = registered and not PhysicsService:CollisionGroupsAreCollidable(folk, chars)
	local others = registered
		and PhysicsService:CollisionGroupsAreCollidable("Default", folk)
		and PhysicsService:CollisionGroupsAreCollidable("Default", chars)
		and PhysicsService:CollisionGroupsAreCollidable(chars, chars)
	local rigParts, rigMiss = 0, {}
	for _, part in workspace.Map.Hub.People:GetDescendants() do
		if part:IsA("BasePart") then
			rigParts += 1
			if part.CollisionGroup ~= folk then
				table.insert(rigMiss, part:GetFullName() .. " in " .. part.CollisionGroup)
			end
		end
	end
	local charParts, charMiss = 0, {}
	local character = P.Character
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				charParts += 1
				if part.CollisionGroup ~= chars then
					table.insert(charMiss, part.Name .. " in " .. part.CollisionGroup)
				end
			end
		end
	end
	local ok = registered
		and apart
		and others
		and rigParts > 0
		and #rigMiss == 0
		and charParts > 0
		and #charMiss == 0
	return ok,
		string.format(
			"groups registered %s, FolkRigs-Characters collide %s, Default and Characters-Characters collide %s | Hub.People %d parts, off FolkRigs: %s | character %d parts, off Characters: %s",
			tostring(registered),
			tostring(not apart),
			tostring(others),
			rigParts,
			listed(rigMiss),
			charParts,
			listed(charMiss)
		)
end

local OUT: { string } = {}
local function check(id: string, checks: { [string]: boolean }, values: string)
	local failed, count = {}, 0
	for name, ok in checks do
		count += 1
		if ok ~= true then
			table.insert(failed, name)
		end
	end
	if count == 0 then
		table.insert(failed, "noChecks")
	end
	table.sort(failed)
	local verdict = if #failed == 0 then "PASS" else "FAIL (" .. table.concat(failed, ", ") .. ")"
	table.insert(OUT, id .. " " .. verdict .. " | " .. values)
end

local function report(): string
	return table.concat(OUT, "\n")
end

local function begin()
	table.clear(OUT)
end

local KIT = {
	Players = Players,
	HttpService = HttpService,
	ReplicatedStorage = ReplicatedStorage,
	RunService = RunService,
	ServerStorage = ServerStorage,
	CollectionService = CollectionService,
	PhysicsService = PhysicsService,
	H = H,
	P = P,
	TAG = TAG,
	Balance = Balance,
	Content = Content,
	FairRules = FairRules,
	Attr = Attr,
	MSG = MSG,
	G = G,
	GAME = GAME,
	SETTLE = SETTLE,
	POND = POND,
	decode = decode,
	fair = fair,
	fairJson = fairJson,
	canon = canon,
	deepCopy = deepCopy,
	diffs = diffs,
	listed = listed,
	stripLock = stripLock,
	peek = peek,
	session = session,
	saveNow = saveNow,
	stored = stored,
	waitResolved = waitResolved,
	rejoinReady = rejoinReady,
	seasonNow = seasonNow,
	setClock = setClock,
	clockTo = clockTo,
	freshSecond = freshSecond,
	result = result,
	attrs = attrs,
	waitAttr = waitAttr,
	raceAttrs = raceAttrs,
	areaOf = areaOf,
	publishedSpots = publishedSpots,
	spotRule = spotRule,
	groupReport = groupReport,
	check = check,
	report = report,
	begin = begin,
}
G.D5KitS = KIT
return string.format(
	"D5 server kit installed: %s (%d), store GiantPumpkinPlayer_v1_Studio_%s, the Fair op answers, Balance as the plan assumes",
	P.Name,
	P.UserId,
	TAG
)
]==],
}
local CLIENT_PARTS = {
	[==[
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client kit (S0 hands it to the client; C0 loads it in each play session's client). It keeps
-- its helpers in _G.D5KitC for the session; each client body's header takes them as locals. It
-- does only what a player's client can: it moves its own character (a client pivot replicates),
-- fires the four Fair_* remotes with the server's payloads (indexes and intents), starts and ends a
-- round through FairPlay's Studio-only FairTest transport when the game is offered, and reads
-- replicated state. Its Ui_Notify log (_G.D5Log) and race records (_G.D5Races) last the session.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
assert(
	RunService:IsStudio() and RunService:IsClient() and RunService:IsRunning(),
	"the Client datamodel of a Studio play session only"
)
local me = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
assert(Remotes, "no ReplicatedStorage.Remotes")
for _, name in { "Fair_Start", "Fair_Input", "Fair_Leave", "Fair_Guess", "Ui_Notify" } do
	assert(Remotes:WaitForChild(name, 10), "Remotes." .. name .. " is missing (Main makes it)")
end
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local Attr = Content.Attributes
local MSG = Content.MessageIndex
local REGATTA = FairRules.gameIndex("regatta")
local STROKE = Content.FairInputIndex.Stroke
local G = _G :: any

local function now(): number
	return workspace:GetServerTimeNow()
end

local function live(): (Model?, BasePart?, Humanoid?)
	local character = me.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if character and root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
		return character, root, humanoid
	end
	return nil, nil, nil
end

local function waitFor(predicate: () -> boolean, timeout: number): boolean
	local started = os.clock()
	while os.clock() - started < timeout do
		if predicate() then
			return true
		end
		task.wait(0.05)
	end
	return predicate()
end

-- Ready: the profile, the patch, a live character and the loading screen done (30 s at most).
local function ready(): boolean
	return waitFor(function(): boolean
		local screen = ReplicatedFirst:FindFirstChild("LoadingScreen")
		local phase = if screen then screen:GetAttribute(Attr.LoadingPhase) else nil
		return me:GetAttribute(Attr.DataState) == "Ready"
			and (me:GetAttribute(Attr.PatchIndex) or 0) >= 1
			and live() ~= nil
			and (phase == nil or phase == "Done")
	end, 30)
end
assert(ready() and live() ~= nil, "no live, loaded character")

if G.D5Log == nil then
	G.D5Log = {}
	G.D5LogConn = Remotes.Ui_Notify.OnClientEvent:Connect(function(row, a, b, c, d)
		table.insert(
			G.D5Log,
			{ t = workspace:GetServerTimeNow(), row = row, a = a, b = b, c = c, d = d }
		)
	end)
end
if G.D5Races == nil then
	G.D5Races = {}
end

-- The Ui_Notify rows of one index since a server time.
local function rowsOf(row: number, since: number?): { any }
	local found = {}
	for _, entry in G.D5Log do
		if entry.row == row and entry.t >= (since or 0) then
			table.insert(found, entry)
		end
	end
	return found
end

local function rowText(entry: any): string
	if entry == nil then
		return "none"
	end
	return string.format(
		"(%s, %s, %s, %s, %s)",
		tostring(entry.row),
		tostring(entry.a),
		tostring(entry.b),
		tostring(entry.c),
		tostring(entry.d)
	)
end

local function rowsText(list: { any }): string
	local parts = {}
	for _, entry in list do
		table.insert(parts, rowText(entry))
	end
	return if #parts == 0 then "none" else table.concat(parts, " ")
end

-- Whether a row carries exactly these values (nil where the server sends none).
local function rowIs(entry: any, a: any, b: any, c: any, d: any): boolean
	return entry ~= nil and entry.a == a and entry.b == b and entry.c == c and entry.d == d
end

-- One text per value whatever the key order: sorted keys, whole numbers in %d (the server's canon).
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

local function attrs(instance: Instance, names: { string }): string
	local out = {}
	for _, name in names do
		table.insert(out, name .. "=" .. tostring(instance:GetAttribute(name)))
	end
	return table.concat(out, " ")
end

local function markPos(instance: Instance): Vector3
	if instance:IsA("Attachment") then
		return instance.WorldPosition
	end
	return (instance :: BasePart).Position
end

-- The character stands with its root its standing height above point; a client pivot replicates.
local function standAt(point: Vector3, settle: number?)
	local character, root, humanoid = live()
	assert(character and root and humanoid, "no live character")
	character:PivotTo(CFrame.new(point + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)))
	task.wait(settle or 0.7)
end

local function rootDistance(point: Vector3): number
	local _, root = live()
	return if root then (root.Position - point).Magnitude else math.huge
end

local OUT: { string } = {}
local function check(id: string, checks: { [string]: boolean }, values: string)
	local failed, count = {}, 0
	for name, ok in checks do
		count += 1
		if ok ~= true then
			table.insert(failed, name)
		end
	end
	if count == 0 then
		table.insert(failed, "noChecks")
	end
	table.sort(failed)
	local verdict = if #failed == 0 then "PASS" else "FAIL (" .. table.concat(failed, ", ") .. ")"
	table.insert(OUT, id .. " " .. verdict .. " | " .. values)
end

local function report(): string
	return table.concat(OUT, "\n")
end

-- The world's marks --------------------------------------------------------------------------------

local function pond(): Instance
	return workspace.Map.GlasshouseGarden.MillPond
end

local function dockAnchor(): Vector3
	return markPos(pond().Dock.Planks.StartPromptAnchor)
end

local function guessAnchor(): Vector3
	return markPos(workspace.Map.FestivalField.GuessStand.StandCart.CartNorthWest.GuessAnchor)
end

local function spotMark(index: number): Instance?
	for _, mark in CollectionService:GetTagged(Content.Tags.DuckSpot) do
		if mark:GetAttribute(Attr.SpotIndex) == index then
			return mark
		end
	end
	return nil
end

local function homePoint(): Vector3
	for _, mark in CollectionService:GetTagged(Content.Tags.DuckHome) do
		if mark:IsDescendantOf(workspace.Map) then
			return markPos(mark)
		end
	end
	error("no DuckHome mark under Workspace.Map")
end

-- The day's spots as published (DuckSpot1..Count).
local function daySpots(): { number }
	local spots = {}
	for i = 1, Balance.Ducks.Count do
		table.insert(spots, ReplicatedStorage:GetAttribute(Attr.DuckSpotPrefix .. i) or 0)
	end
	return spots
end

-- Stands beside point (along +X) so that the root is about distance studs from it, entering from
-- 14 studs out (a radius is acted on as it is entered); returns the measured distance.
local function standOff(point: Vector3, distance: number): number
	standAt(point + Vector3.new(14, 0, 0), 0.5)
	local character, root, humanoid = live()
	assert(character and root and humanoid, "no live character")
	local lift = humanoid.HipHeight + root.Size.Y / 2
	local dx = math.sqrt(math.max(distance * distance - lift * lift, 0))
	standAt(point + Vector3.new(dx, 0, 0), 0.9)
	return rootDistance(point)
end

-- The regatta --------------------------------------------------------------------------------------

local function laneAttr(k: number, suffix: string): any
	return pond():GetAttribute(Attr.LanePrefix .. k .. suffix)
end

local function myLane(): number
	for k = 1, Balance.Regatta.Lanes do
		if laneAttr(k, Attr.UserId) == me.UserId then
			return k
		end
	end
	return 0
end

local function fairTest(): BindableEvent?
	local fx = workspace:FindFirstChild("ClientFx")
	local games = if fx then fx:FindFirstChild("Games") else nil
	local event = if games then games:FindFirstChild("FairTest") else nil
	return if event and event:IsA("BindableEvent") then event else nil
end

local function bubbleOffers(gameId: string): boolean
	local gui = me.PlayerGui:FindFirstChild("ActionGui")
	local bubble = if gui then gui:FindFirstChild("Bubble") else nil
	return bubble ~= nil
		and bubble:GetAttribute(Attr.Mode) == "Game"
		and bubble:GetAttribute(Attr.GameId) == gameId
end

-- FairPlay's mode ends (FairTest "done": the result card goes, the pin and the camera are released).
local function fairPlayDone()
	local test = fairTest()
	if test then
		test:Fire("done")
	end
end

-- Starts a regatta round as a player does: on the dock, through FairPlay's own start once it
-- offers the game (FairTest "start": FairPlay never sends while a moment runs, so it never leaves
-- the round again), else Fair_Start(regatta, 0) directly. Returns whether the server took it, the
-- way it went, the send time, GO (RaceStartsAt, server time) and the lane.
local function startRegatta(): (boolean, string, number, number, number)
	fairPlayDone()
	waitFor(function(): boolean
		return pond():GetAttribute(Attr.RaceState) == "Idle"
	end, 20)
	task.wait(1)
	standAt(dockAnchor())
	local before = me:GetAttribute(Attr.FairRoundId) or 0
	local function taken(): boolean
		return me:GetAttribute(Attr.FairRound) == "regatta"
			and (me:GetAttribute(Attr.FairRoundId) or 0) > before
	end
	local test = fairTest()
	local how = "Fair_Start direct"
	local sentAt = now()
	local offered = test ~= nil
		and waitFor(function(): boolean
			return bubbleOffers("regatta")
		end, 4)
	if test and offered then
		how = "FairTest start"
		for _ = 1, 8 do
			sentAt = now()
			test:Fire("start")
			if waitFor(taken, 1.5) then
				break
			end
		end
	else
		Remotes.Fair_Start:FireServer(REGATTA, 0)
	end
	local ok = waitFor(taken, 4)
	waitFor(function(): boolean
		return (pond():GetAttribute(Attr.RaceStartsAt) or 0) > 0 and myLane() > 0
	end, 10)
	return ok, how, sentAt, pond():GetAttribute(Attr.RaceStartsAt) or 0, myLane()
end

-- Fair_Input(Stroke, 0) at GO + each time (seconds), each on the first frame after its time; with
-- stopOnFinish it stops once the lane shows its finish. Returns the send times after GO.
local function tapAt(go: number, times: { number }, stopOnFinish: boolean?): { number }
	local sends = {}
	local lane = myLane()
	for _, at in times do
		while now() < go + at do
			RunService.Heartbeat:Wait()
		end
		if stopOnFinish and lane > 0 and (laneAttr(lane, Attr.FinishDs) or 0) > 0 then
			break
		end
		table.insert(sends, now() - go)
		Remotes.Fair_Input:FireServer(STROKE, 0)
	end
	return sends
end

-- What FairRules says these sends earn: the finish on the race clock (nil: none), the kinds the
-- server counts (up to one tick after the finish, when the lane is done) and the strokes kept.
local function predict(sends: { number }): (number?, { [string]: number }, number)
	local function judge(limit: number): (number?, { [string]: number }, number)
		local kinds = { good = 0, splash = 0, rushed = 0, late = 0 }
		local strokes = {}
		local last: number? = nil
		for _, at in sends do
			if at > limit then
				break
			end
			if at >= 0 and at <= Balance.Regatta.RaceMaxSeconds then
				local quality, kind = FairRules.strokeQuality(if last then at - last else nil)
				last = at
				kinds[kind] += 1
				if quality > 0 then
					table.insert(strokes, { at = at, quality = quality })
				end
			end
		end
		return FairRules.finishTime(strokes, Balance.Regatta.CourseStuds), kinds, #strokes
	end
	local finish = judge(math.huge)
	return judge(if finish then finish + Balance.Fair.TickSeconds else math.huge)
end

local function kindsText(kinds: { [string]: number }): string
	return string.format(
		"good %d, splash %d, rushed %d, late %d",
		kinds.good or 0,
		kinds.splash or 0,
		kinds.rushed or 0,
		kinds.late or 0
	)
end

-- One race as a player paddles it, recorded in _G.D5Races. spec: id, times (seconds after GO),
-- stopOnFinish, leaveAt (Fair_Leave after GO), holdFor ("rejoin": a server chunk rejoins the
-- player; "close": a server chunk closes the fair), dnf (the result row must carry mark 0) and
-- resultWithin (seconds to wait for the row after the strokes).
local function runRace(spec: any): any
	local rec: any = { id = spec.id, sends = {}, racerSeen = {}, racerLanes = {}, notes = {} }
	table.insert(G.D5Races, rec)
	local ok, how, sentAt, go, lane = startRegatta()
	rec.taken, rec.how, rec.sentAt, rec.go, rec.lane = ok, how, sentAt, go, lane
	if not ok or go == 0 or lane == 0 then
		table.insert(rec.notes, "not started")
		rec.done = true
		return rec
	end
	rec.goAfter = go - sentAt
	for k = 1, Balance.Regatta.Lanes do
		rec.racerLanes[k] = laneAttr(k, Attr.Racer)
	end
	local watching = true
	task.spawn(function()
		while watching do
			for k = 1, Balance.Regatta.Lanes do
				if k ~= lane and rec.racerSeen[k] == nil then
					local ds = laneAttr(k, Attr.FinishDs) or 0
					if ds > 0 then
						rec.racerSeen[k] = { ds = ds, at = now() - go }
					end
				end
			end
			RunService.Heartbeat:Wait()
		end
	end)
	rec.sends = tapAt(go, spec.times, spec.stopOnFinish)
	if spec.leaveAt then
		while now() < go + spec.leaveAt do
			RunService.Heartbeat:Wait()
		end
		rec.leftAt = now() - go
		Remotes.Fair_Leave:FireServer()
	end
	if spec.holdFor == "rejoin" then
		rec.held = waitFor(function(): boolean
			return me:GetAttribute(Attr.FairRound) ~= "regatta"
		end, 60)
		rec.heldAt = now() - go
	elseif spec.holdFor == "close" then
		rec.held = waitFor(function(): boolean
			return ReplicatedStorage:GetAttribute(Attr.FairOpen) == false
		end, 60)
		rec.heldAt = now() - go
		rec.roundGone = waitFor(function(): boolean
			return (me:GetAttribute(Attr.FairRound) or "") == ""
		end, 3)
		rec.pondCleared = waitFor(function(): boolean
			return pond():GetAttribute(Attr.RaceState) == nil
		end, 3)
		rec.reopened = waitFor(function(): boolean
			return ReplicatedStorage:GetAttribute(Attr.FairOpen) == true
		end, 60)
	end
	local function wanted(entry: any): boolean
]==],
	[==[
		return entry.a == REGATTA and (not spec.dnf or entry.b == 0)
	end
	waitFor(function(): boolean
		for _, entry in rowsOf(MSG.FairResult, go) do
			if wanted(entry) then
				return true
			end
		end
		return false
	end, spec.resultWithin or 20)
	for _, entry in rowsOf(MSG.FairResult, go) do
		if wanted(entry) then
			rec.row34 = entry
			break
		end
	end
	task.wait(0.5)
	rec.progress = laneAttr(lane, Attr.Progress)
	rec.finishDs = laneAttr(lane, Attr.FinishDs)
	rec.racersAtDone = {}
	for k = 1, Balance.Regatta.Lanes do
		rec.racersAtDone[k] = laneAttr(k, Attr.FinishDs)
	end
	watching = false
	waitFor(function(): boolean
		return pond():GetAttribute(Attr.RaceState) == "Idle"
	end, 20)
	fairPlayDone()
	rec.done = true
	return rec
end

local function raceById(id: string): any
	for _, rec in G.D5Races do
		if rec.id == id then
			return rec
		end
	end
	return nil
end

-- #64: walking into the Hub rigs, tapping them ------------------------------------------------------

local CLIMBING = Enum.HumanoidStateType.Climbing

local function hubPeople(): Instance
	return workspace.Map.Hub.People
end

-- Fern is the Hub rig with her GrowerIndex (FairFolk adopts it and walks it client-locally).
local function fernRig(): Model?
	local index = Content.FairFolkById.fern.growerIndex
	for _, rig in hubPeople():GetChildren() do
		if rig:IsA("Model") and rig:GetAttribute(Attr.GrowerIndex) == index then
			return rig
		end
	end
	return nil
end

-- A floor point 6 studs from the rig, at its feet's height, with a clear line to it.
local function approachPoint(rig: Model, rigRoot: BasePart, rigHumanoid: Humanoid?): Vector3?
	local exclude: { Instance } = { rig }
	local character = live()
	if character then
		table.insert(exclude, character)
	end
	local fx = workspace:FindFirstChild("ClientFx")
	if fx then
		table.insert(exclude, fx)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	local look = rigRoot.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(1, 0, 0)
	local right = Vector3.new(-flat.Z, 0, flat.X)
	local hip = if rigHumanoid then rigHumanoid.HipHeight else 2
	local feetY = rigRoot.Position.Y - hip - rigRoot.Size.Y / 2
	for _, direction in { flat, right, -right, -flat } do
		local blocked = workspace:Raycast(rigRoot.Position, direction * 6.5, params)
		local floor = workspace:Raycast(
			rigRoot.Position + direction * 6 + Vector3.new(0, 2, 0),
			Vector3.new(0, -9, 0),
			params
		)
		if blocked == nil and floor and math.abs(floor.Position.Y - feetY) <= 1.5 then
			return floor.Position
		end
	end
	return nil
end

-- Walks the own character into the rig for 2.5 s (chasing a walker) and watches its Humanoid:
-- true unless it climbed. The line says how close it got ("walked through" under 1 stud).
local function walkInto(rig: Model): (boolean, string)
	local rigRoot = rig:FindFirstChild("HumanoidRootPart")
	if not (rigRoot and rigRoot:IsA("BasePart")) then
		return false, rig.Name .. " has no root"
	end
	local start = approachPoint(rig, rigRoot, rig:FindFirstChildOfClass("Humanoid"))
	if start == nil then
		return true, rig.Name .. ": no open approach, not walked"
	end
	standAt(start, 0.4)
	local _, root, humanoid = live()
	assert(root and humanoid, "no live character")
	local climbed = false
	local seen: { [string]: boolean } = {}
	local connection = humanoid.StateChanged:Connect(function(_, new)
		seen[new.Name] = true
		if new == CLIMBING then
			climbed = true
		end
	end)
	local closest = math.huge
	local started = os.clock()
	while os.clock() - started < 2.5 do
		local target = rigRoot.Position
		humanoid:MoveTo(Vector3.new(target.X, root.Position.Y, target.Z))
		closest = math.min(
			closest,
			Vector3.new(root.Position.X - target.X, 0, root.Position.Z - target.Z).Magnitude
		)
		if humanoid:GetState() == CLIMBING then
			climbed = true
		end
		task.wait(0.1)
	end
	connection:Disconnect()
	humanoid:MoveTo(root.Position)
	local states = {}
	for name in seen do
		table.insert(states, name)
	end
	table.sort(states)
	return not climbed,
		string.format(
			"%s closest %.1f (%s), states %s",
			rig.Name,
			closest,
			if closest < 1 then "walked through" else "stopped short",
			if #states == 0 then "none" else table.concat(states, "/")
		)
end

-- A tap's ray as ActionBubble and FolkTalk cast it (Include, the rig only, Default group) from 8
-- studs in front of the rig at head height: true when it hits the rig.
local function tapHits(model: Model): (boolean, string)
	local target = model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart")
	if not (target and target:IsA("BasePart")) then
		return false, model.Name .. " has no torso"
	end
	local look = model:GetPivot().LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(1, 0, 0)
	local origin = target.Position + flat * 8 + Vector3.new(0, 1.5, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { model }
	local hit = workspace:Raycast(origin, (target.Position - origin).Unit * 20, params)
	local hits = hit ~= nil and hit.Instance:IsDescendantOf(model)
	return hits,
		model.Name .. " " .. (if hit
			then hit.Instance.Name .. " (" .. hit.Instance.CollisionGroup .. ")"
			else "missed")
end

-- One round of D26 from this client: walk into the four fairgoers and the host, tap the keeper and
-- Fern, and the groups as this client sees them (CollisionGroup replicates).
local function walkRound(): (boolean, string, boolean, string, boolean, string)
	local people = hubPeople()
	local walkOk, walkLines = true, {}
	for _, name in { "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4", "Host" } do
		local rig = people:FindFirstChild(name)
		if rig and rig:IsA("Model") then
			local ok, text = walkInto(rig)
			walkOk = walkOk and ok
			table.insert(walkLines, text)
		else
			walkOk = false
			table.insert(walkLines, name .. " missing")
		end
	end
	standAt(dockAnchor(), 0.3) -- out of the rigs
	local tapOk, tapLines = true, {}
	local targets: { { any } } = {
		{ "the keeper", people:FindFirstChild("Keeper") },
		{ "Fern", fernRig() },
	}
	for _, target in targets do
		local model = target[2]
		if model and model:IsA("Model") then
			local ok, text = tapHits(model)
			tapOk = tapOk and ok
			table.insert(tapLines, target[1] .. ": " .. text)
		else
			tapOk = false
			table.insert(tapLines, target[1] .. " is missing")
		end
	end
	local folk, chars = Content.CollisionGroups.FolkRigs, Content.CollisionGroups.Characters
	local rigParts, rigMiss, charParts, charMiss = 0, 0, 0, 0
	for _, part in people:GetDescendants() do
		if part:IsA("BasePart") then
			rigParts += 1
			if part.CollisionGroup ~= folk then
				rigMiss += 1
			end
		end
	end
	local character = live()
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				charParts += 1
				if part.CollisionGroup ~= chars then
					charMiss += 1
				end
			end
		end
	end
	local groupsOk = rigParts > 0 and rigMiss == 0 and charParts > 0 and charMiss == 0
	return walkOk,
		table.concat(walkLines, "; "),
		tapOk,
		table.concat(tapLines, "; "),
		groupsOk,
		string.format(
			"Hub.People %d parts, %d off FolkRigs; character %d parts, %d off Characters",
			rigParts,
			rigMiss,
			charParts,
			charMiss
		)
end

local function begin()
	table.clear(OUT)
end

local KIT = {
	Players = Players,
	ReplicatedStorage = ReplicatedStorage,
	ReplicatedFirst = ReplicatedFirst,
	RunService = RunService,
	CollectionService = CollectionService,
	me = me,
	Remotes = Remotes,
	Balance = Balance,
	Content = Content,
	FairRules = FairRules,
	Attr = Attr,
	MSG = MSG,
	REGATTA = REGATTA,
	STROKE = STROKE,
	G = G,
	now = now,
	live = live,
	waitFor = waitFor,
	rowsOf = rowsOf,
	rowText = rowText,
	rowsText = rowsText,
	rowIs = rowIs,
	canon = canon,
	attrs = attrs,
	markPos = markPos,
	standAt = standAt,
	rootDistance = rootDistance,
	check = check,
	report = report,
	pond = pond,
	dockAnchor = dockAnchor,
	guessAnchor = guessAnchor,
	spotMark = spotMark,
	homePoint = homePoint,
	daySpots = daySpots,
	standOff = standOff,
	laneAttr = laneAttr,
	myLane = myLane,
	fairTest = fairTest,
	bubbleOffers = bubbleOffers,
	fairPlayDone = fairPlayDone,
	startRegatta = startRegatta,
	tapAt = tapAt,
	predict = predict,
	kindsText = kindsText,
	runRace = runRace,
	raceById = raceById,
	hubPeople = hubPeople,
	fernRig = fernRig,
	walkInto = walkInto,
	tapHits = tapHits,
	walkRound = walkRound,
	begin = begin,
	ready = ready,
}
G.D5KitC = KIT
return string.format(
	"D5 client kit installed: %s, PatchIndex %s, FairOpen %s, FairTest %s",
	me.Name,
	tostring(me:GetAttribute(Attr.PatchIndex)),
	tostring(ReplicatedStorage:GetAttribute(Attr.FairOpen)),
	if fairTest() then "present" else "absent"
)
]==],
}
local SERVER_BYTES, SERVER_DJB2 = 14230, 3254956013
local CLIENT_BYTES, CLIENT_DJB2 = 23919, 241158672

local function djb2(text: string): number
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return h
end

local server, client = table.concat(SERVER_PARTS), table.concat(CLIENT_PARTS)
assert(
	#server == SERVER_BYTES and djb2(server) == SERVER_DJB2,
	"the server kit did not arrive intact (" .. #server .. " bytes, djb2 " .. djb2(server) .. ")"
)
assert(
	#client == CLIENT_BYTES and djb2(client) == CLIENT_DJB2,
	"the client kit did not arrive intact (" .. #client .. " bytes, djb2 " .. djb2(client) .. ")"
)
local serverCompiles, serverError = loadstring(server)
local clientCompiles, clientError = loadstring(client)
assert(serverCompiles, "the server kit does not compile: " .. tostring(serverError))
assert(clientCompiles, "the client kit does not compile: " .. tostring(clientError))
for name in ServerStorage:GetAttributes() do
	if string.sub(name, 1, 8) == "DevD5Kit" then
		ServerStorage:SetAttribute(name, nil)
	end
end
for index, part in SERVER_PARTS do
	ServerStorage:SetAttribute("DevD5KitS" .. index, part)
end
for index, part in CLIENT_PARTS do
	ServerStorage:SetAttribute("DevD5KitC" .. index, part)
end
return string.format(
	"E0 kits on ServerStorage: server %d bytes in %d parts (djb2 %d), client %d bytes in %d parts (djb2 %d), both compile",
	#server,
	#SERVER_PARTS,
	djb2(server),
	#client,
	#CLIENT_PARTS,
	djb2(client)
)
```

## The session's first two calls

**S0 (Server), first after Play:** loads the server kit (it checks the session: one player, Store mode, a d5x tag, the build's Balance rows, the Fair op) and hands the client kit to the client.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 S0 (Server, the first call of every session, right after Play): loads the server kit that E0
-- left on ServerStorage (DevD5KitS1, S2, ...: Play copies Edit's attributes), and hands the client
-- kit to the client as the play-only ReplicatedStorage attribute DevD5KitC (replicated; it is gone
-- at Stop, and Edit never carries it). Fallback if loadstring is refused here: paste the server
-- kit file itself as S0, and the client kit file itself as C0.
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
assert(
	RunService:IsStudio() and RunService:IsServer() and RunService:IsRunning(),
	"the Server datamodel of a play session only"
)
local function joined(prefix: string): string
	local parts = {}
	for index = 1, 20 do
		local part = ServerStorage:GetAttribute(prefix .. index)
		if type(part) ~= "string" then
			break
		end
		table.insert(parts, part)
	end
	return table.concat(parts)
end
local serverKit, clientKit = joined("DevD5KitS"), joined("DevD5KitC")
assert(
	#serverKit > 0 and #clientKit > 0,
	"no DevD5Kit attributes came into play: run E0 in Edit, then Play again"
)
local load, compileError = loadstring(serverKit)
assert(
	load,
	"loadstring refused the server kit ("
		.. tostring(compileError)
		.. "): paste the server kit file as S0"
)
local answer = load()
ReplicatedStorage:SetAttribute("DevD5KitC", clientKit)
return tostring(answer)
	.. " | the client kit handed over ("
	.. #clientKit
	.. " characters): send C0"
```

**C0 (Client), second:** loads the client kit and arms the Ui_Notify log.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 C0 (Client, the second call of every session, after S0): loads the client kit S0 handed over
-- on ReplicatedStorage. It arms the Ui_Notify log (_G.D5Log) for the rest of the play session, so
-- send it before any chunk whose rows matter.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
assert(
	RunService:IsStudio() and RunService:IsClient() and RunService:IsRunning(),
	"the Client datamodel of a play session only"
)
local started = os.clock()
while type(ReplicatedStorage:GetAttribute("DevD5KitC")) ~= "string" and os.clock() - started < 10 do
	task.wait(0.1)
end
local source = ReplicatedStorage:GetAttribute("DevD5KitC")
assert(type(source) == "string", "no client kit on ReplicatedStorage: send S0 first")
local load, compileError = loadstring(source)
assert(
	load,
	"loadstring refused the client kit ("
		.. tostring(compileError)
		.. "): paste the client kit file as C0"
)
return tostring(load())
```

**If S0 or C0 says loadstring was refused** (assumption 1), send the server kit file itself as S0 and the client kit file itself as C0 (the appendix): they install the same kits. The S0 copy of the client kit is then not needed.

## Session A (tag d5xa): the closed fair, the leavers and #64

**Setup:** E2 with `SESSION "A"`, `TAG "d5xa"`, `CLOCK 1794657600`, `ROUND_SECONDS 0`, `SIMULATE_LIVE true`. Play, S0, C0. Then A1 at once.

**A1 (Server).** The fair boots closed (D25) and #64's groups at the start (D26).
- **PASS:** DataState Ready; FairOpen false, dev State `live` true, `open` false, `liveEnabled` false; FairDay 20771, FairFeatured 2 (the ducks), FairPrize 6, FairPaused false (published while closed: nothing reads them until FairOpen); no GuessCrop, GuessOpen, GuessDayShown, DuckDay or DuckSpot1; no `Runtime.Guess.Mystery`; no race attribute on the Mill Pond; three SignGui clones, none enabled; no FairRound, Guess* or Duck* attribute on the player; DevHooks Fair Result regatta 380 records nothing; the baseline saved; both groups registered, FolkRigs and Characters not collidable, Default and Characters-Characters collidable, every Hub.People part in FolkRigs and every character part in Characters.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 A1 (Server, session A, tag d5xa, Sat 14 Nov 12:00, DevSimulateLive at boot): the fair boots
-- closed (D25: the server counts as live, so Fair.LiveEnabled false keeps it shut), and #64's
-- groups at the start (D26). Run it first, right after Play.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xa", "session A runs on tag d5xa (E2), not " .. tostring(TAG))
assert(
	ServerStorage:GetAttribute(Attr.DevSimulateLive) == true,
	"session A boots with DevSimulateLive (E2)"
)
local state = waitResolved(45)
task.wait(2) -- the fair's 1-s pass and the join hooks
local card = fairJson("State")
local runtime = workspace:FindFirstChild("Runtime")
local guessFolder = if runtime then runtime:FindFirstChild("Guess") else nil
local mystery = if guessFolder then guessFolder:FindFirstChild("Mystery") else nil
local stand: { string } = {}
for _, name in
	{ Attr.GuessCrop, Attr.GuessOpen, Attr.GuessDayShown, Attr.DuckDay, Attr.DuckSpotPrefix .. "1" }
do
	if ReplicatedStorage:GetAttribute(name) ~= nil then
		table.insert(stand, name)
	end
end
local signs, signsOn = 0, 0
for _, sign in CollectionService:GetTagged(Content.Tags.GameSign) do
	local gui = sign:FindFirstChild("SignGui")
	if gui and gui:IsA("LayerCollector") then
		signs += 1
		if gui.Enabled then
			signsOn += 1
		end
	end
end
local playerFair: { string } = {}
for _, name in
	{
		Attr.FairRound,
		Attr.FairRoundId,
		Attr.GuessDay,
		Attr.GuessRevealAt,
		Attr.DucksFound,
		Attr.DucksHome,
		Attr.DuckFullDays,
	}
do
	if P:GetAttribute(name) ~= nil then
		table.insert(playerFair, name .. "=" .. tostring(P:GetAttribute(name)))
	end
end
check(
	"D25.1",
	{
		ready = state == "Ready",
		fairOpenFalse = ReplicatedStorage:GetAttribute(Attr.FairOpen) == false,
		countsAsLive = type(card) == "table"
			and card.live == true
			and card.open == false
			and card.liveEnabled == false,
		shared = ReplicatedStorage:GetAttribute(Attr.FairDay) == 20771
			and ReplicatedStorage:GetAttribute(Attr.FairFeatured) == GAME.ducks
			and ReplicatedStorage:GetAttribute(Attr.FairPrize) == 6
			and ReplicatedStorage:GetAttribute(Attr.FairPaused) == false,
	},
	string.format(
		"DataState %s | %s | dev State open %s, live %s, liveEnabled %s",
		state,
		attrs(
			ReplicatedStorage,
			{ Attr.FairOpen, Attr.FairDay, Attr.FairFeatured, Attr.FairPrize, Attr.FairPaused }
		),
		tostring(type(card) == "table" and card.open),
		tostring(type(card) == "table" and card.live),
		tostring(type(card) == "table" and card.liveEnabled)
	)
)
check(
	"D25.2",
	{
		noStand = #stand == 0,
		noMystery = mystery == nil,
		noRace = #raceAttrs() == 0,
		signsDark = signs == 3 and signsOn == 0,
		noPlayerFairAttributes = #playerFair == 0,
	},
	string.format(
		"stand and duckling attributes: %s | Runtime.Guess.Mystery %s | Mill Pond race attributes: %s | signs %d, enabled %d | player fair attributes: %s | card attributes (published while closed, read by nothing open): %s",
		listed(stand),
		tostring(mystery ~= nil),
		listed(raceAttrs()),
		signs,
		signsOn,
		listed(playerFair),
		attrs(P, { Attr.CardDay, Attr.CardHoles, Attr.CardPunched })
	)
)
local refused = result("regatta", 380)
-- the baseline A3 compares with: the stored profile now
local saved = saveNow()
G.D5Base = stripLock(peek())
check(
	"D25.3",
	{
		recordsNothing = refused.recorded == false,
		baselineSaved = saved == "saved"
			and type(G.D5Base) == "table"
			and G.D5Base.SCHEMA_VERSION == 4,
	},
	"DevHooks Fair Result regatta 380 while closed: "
		.. canon(refused)
		.. " | baseline SaveNow "
		.. saved
)
local ok, text = groupReport()
check(
	"D26.1s",
	{
		groups = ok,
	},
	"at the start (DistributedGameTime "
		.. string.format("%.0f", workspace.DistributedGameTime)
		.. " s) | "
		.. text
)
return report()
```

**A2 (Client).** Every Fair_* remote refused while closed (D25), what the closed fair shows, and walk round 1 (D26).
- **PASS (D25.4):** after Fair_Start(3, 0), three Fair_Input(1, 0) and Fair_Leave on the dock, Fair_Guess(50) 6 studs from the GuessAnchor and 1.5 s on DuckSpot 1: FairRound not "regatta", no RaceState, no GuessDay, no DucksFound, and no Ui_Notify row 31-37.
- **PASS (D25.6, rebase 185's Test 8 items on this client):** GameGui and CardGui not enabled, FairPlay never offers the regatta on the dock, the GoalChip's GoalKind is not "FairCard".
- **PASS (D26.1c):** walking into Fairgoer1-4 and the Host (from 6 studs of open floor, chasing each for 2.5 s) never yields Climbing; the Include ray from 8 studs in front hits the Keeper and Fern (the Hub rig with Fern's GrowerIndex); this client sees every Hub.People part in FolkRigs and its character's in Characters. "walked through" (under 1 stud) is the expected look; "stopped short" is reported, not failed. The Keeper stands inside the stall, so it is tapped, not walked into.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 A2 (Client, session A, the fair closed): every Fair_* remote is refused (D25), what the
-- closed fair shows (185's Test 8 items), and walk round 1 at the start (D26). Run it right after
-- A1.
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
assert(
	ReplicatedStorage:GetAttribute(Attr.FairOpen) == false,
	"A2 runs while the fair is closed (A1 first)"
)
local since = now()
-- on the dock: a start, three strokes and a leave
fairPlayDone()
standAt(dockAnchor())
local offeredAtDock = false
for _ = 1, 15 do
	if bubbleOffers("regatta") then
		offeredAtDock = true
	end
	task.wait(0.1)
end
Remotes.Fair_Start:FireServer(REGATTA, 0)
task.wait(1.2)
for _ = 1, 3 do
	Remotes.Fair_Input:FireServer(STROKE, 0)
	task.wait(0.3)
end
Remotes.Fair_Leave:FireServer()
task.wait(1)
local roundAfter = me:GetAttribute(Attr.FairRound)
local raceAfter = pond():GetAttribute(Attr.RaceState)
-- at the stand: a guess from inside its reach
standAt(guessAnchor() + Vector3.new(-6, 0, 0))
local guessDistance = rootDistance(guessAnchor())
Remotes.Fair_Guess:FireServer(50)
task.wait(1.5)
local guessDay = me:GetAttribute(Attr.GuessDay)
-- on DuckSpot 1 (no duckling is out while closed)
local spot1 = spotMark(1)
if spot1 then
	standAt(markPos(spot1), 1.5)
end
local ducksFound = me:GetAttribute(Attr.DucksFound)
local fairRows = {}
for row = MSG.FairPunch, MSG.DucksHome do
	for _, entry in rowsOf(row, since) do
		table.insert(fairRows, entry)
	end
end
check(
	"D25.4",
	{
		startRefused = roundAfter ~= "regatta",
		noRace = raceAfter == nil,
		guessRefused = guessDay == nil,
		noDuckling = ducksFound == nil,
		noFairRow = #fairRows == 0,
	},
	string.format(
		"Fair_Start(%d, 0), 3 x Fair_Input(%d, 0), Fair_Leave on the dock; Fair_Guess(50) %.1f studs from the GuessAnchor; 1.5 s on DuckSpot 1 | FairRound %s, RaceState %s, GuessDay %s, DucksFound %s | Ui_Notify rows 31-37 since: %s",
		REGATTA,
		STROKE,
		guessDistance,
		tostring(roundAfter),
		tostring(raceAfter),
		tostring(guessDay),
		tostring(ducksFound),
		rowsText(fairRows)
	)
)
local gameGui = me.PlayerGui:FindFirstChild("GameGui")
local cardGui = me.PlayerGui:FindFirstChild("CardGui")
local hud = me.PlayerGui:FindFirstChild("HudGui")
local chip = if hud then hud:FindFirstChild("GoalChip", true) else nil
local goalKind = if chip then chip:GetAttribute(Attr.GoalKind) else nil
check(
	"D25.6",
	{
		gameGuiOff = gameGui == nil or (gameGui :: any).Enabled == false,
		cardGuiOff = cardGui == nil or (cardGui :: any).Enabled == false,
		noGameOffer = not offeredAtDock,
		noCardGoal = goalKind ~= "FairCard",
	},
	string.format(
		"the closed fair on this client: GameGui enabled %s, CardGui enabled %s, the bubble offered the regatta on the dock %s, GoalChip GoalKind %s",
		tostring(gameGui and (gameGui :: any).Enabled),
		tostring(cardGui and (cardGui :: any).Enabled),
		tostring(offeredAtDock),
		tostring(goalKind)
	)
)
local walkOk, walkText, tapOk, tapText, groupsOk, groupsText = walkRound()
check(
	"D26.1c",
	{
		neverClimbs = walkOk,
		tapsHit = tapOk,
		groupsSeen = groupsOk,
	},
	string.format(
		"walk round 1, at the start (DistributedGameTime %.0f s): %s | taps: %s | this client sees: %s",
		workspace.DistributedGameTime,
		walkText,
		tapText,
		groupsText
	)
)
return report()
```

**A3 (Server).** Nothing the closed fair heard was written, then the fair opens.
- **PASS (D25.5):** the store equals A1's baseline (lastSeen aside); dev Rounds empty; no FairRound; no race attribute.
- **PASS (D25.7):** DevSimulateLive off (this server only) opens it within 2 s: dev State open, not live; GuessOpen set and GuessCrop the day's (FairRules.guessCropFor); the Mystery stands; DuckDay 20771 with FairRules.spotsFor's spots; RaceState Idle; three signs lit; the player's GuessDay, DucksFound and DuckFullDays published (0).

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 A3 (Server, session A): nothing the closed fair heard was recorded (D25), then the fair opens
-- (DevSimulateLive off on this server only; Edit keeps E2's until E4) and everything appears.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xa", "session A runs on tag d5xa (E2), not " .. tostring(TAG))
assert(type(G.D5Base) == "table", "run A1 first (its baseline)")
local now = stored()
local changed = diffs(G.D5Base, now, SETTLE)
local rounds = fairJson("Rounds")
check(
	"D25.5",
	{
		nothingWritten = #changed == 0,
		noRound = type(rounds) == "table" and next(rounds.rounds) == nil,
		noRoundAttribute = P:GetAttribute(Attr.FairRound) == nil,
		noRace = #raceAttrs() == 0,
	},
	string.format(
		"the store against A1's baseline (lastSeen aside): %s | DevHooks Fair Rounds: %s | FairRound %s | coins %s, fair %s",
		listed(changed),
		if type(rounds) == "table" then canon(rounds.rounds) else "unreadable",
		tostring(P:GetAttribute(Attr.FairRound)),
		tostring(now.coins),
		canon(now.fair)
	)
)
-- the switch: this server no longer counts as live, so the fair opens at the next 1-s pass
local opening = os.clock()
ServerStorage:SetAttribute(Attr.DevSimulateLive, nil)
local open = waitAttr(ReplicatedStorage, Attr.FairOpen, true, 3)
local openIn = os.clock() - opening
task.wait(1.5)
local card = fairJson("State")
local runtime = workspace:FindFirstChild("Runtime")
local guessFolder = if runtime then runtime:FindFirstChild("Guess") else nil
local mystery = if guessFolder then guessFolder:FindFirstChild("Mystery") else nil
local spots = publishedSpots()
local want = FairRules.spotsFor(20771, areaOf())
local signsOn = 0
for _, sign in CollectionService:GetTagged(Content.Tags.GameSign) do
	local gui = sign:FindFirstChild("SignGui")
	if gui and gui:IsA("LayerCollector") and gui.Enabled then
		signsOn += 1
	end
end
check(
	"D25.7",
	{
		openWithin2s = open and openIn <= 2.1,
		devState = type(card) == "table" and card.open == true and card.live == false,
		stand = ReplicatedStorage:GetAttribute(Attr.GuessOpen) ~= nil
			and ReplicatedStorage:GetAttribute(Attr.GuessCrop) == FairRules.guessCropFor(20771),
		mystery = mystery ~= nil,
		ducklings = ReplicatedStorage:GetAttribute(Attr.DuckDay) == 20771
			and canon(spots) == canon(want),
		race = POND:GetAttribute(Attr.RaceState) == "Idle",
		signsLit = signsOn == 3,
		playerAttributes = P:GetAttribute(Attr.DucksFound) == 0 and P:GetAttribute(
			Attr.DuckFullDays
		) == 0 and P:GetAttribute(Attr.GuessDay) == 0,
	},
	string.format(
		"FairOpen true after %.2f s | dev State open %s, live %s | %s | Mystery %s | DuckDay %s, spots %s (spotsFor %s) | RaceState %s | signs lit %d of 3 | %s",
		openIn,
		tostring(type(card) == "table" and card.open),
		tostring(type(card) == "table" and card.live),
		attrs(ReplicatedStorage, { Attr.GuessOpen, Attr.GuessCrop, Attr.GuessDayShown }),
		tostring(mystery ~= nil),
		tostring(ReplicatedStorage:GetAttribute(Attr.DuckDay)),
		canon(spots),
		canon(want),
		tostring(POND:GetAttribute(Attr.RaceState)),
		signsOn,
		attrs(P, {
			Attr.GuessDay,
			Attr.GuessRevealAt,
			Attr.DucksFound,
			Attr.DucksHome,
			Attr.DuckFullDays,
		})
	)
)
return report()
```

**A4 (Client).** R6 (Fair_Leave mid-race), then R7 and R8 armed in the background. Run A5 right after it.
- **PASS (D19.6):** R6 started in lane 3; three strokes; row 34 `(34, 3, 0, 0, 0)` (the regatta, mark 0: a DNF, no best, no place) within 1 s of the leave; FairRound "".

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 A4 (Client, session A, the fair open): R6, a leave in the race (D19 "a leaver gets DNF":
-- Fair_Leave 2.5 s after GO, after three strokes), then R7 and R8 armed in the background. A5's
-- Rejoin ends R7 (Main's leave), and A5's close ends R8 (D25: running rounds abandon). The races
-- are this server's 1st, 2nd and 3rd (RaceId 1, 2, 3).
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
assert(ReplicatedStorage:GetAttribute(Attr.FairOpen) == true, "A4 needs the fair open (A3)")
local THREE = { 0.03, 0.83, 1.63 }
local r6 = runRace({ id = "R6", times = THREE, leaveAt = 2.5, dnf = true, resultWithin = 3 })
G.D5RacesDone = false
task.spawn(function()
	runRace({ id = "R7", times = THREE, holdFor = "rejoin", dnf = true, resultWithin = 8 })
	runRace({ id = "R8", times = THREE, holdFor = "close", resultWithin = 2 })
	G.D5RacesDone = true
end)
local row = r6.row34
check(
	"D19.6",
	{
		started = r6.taken == true and r6.lane == 3,
		threeStrokes = #r6.sends == 3,
		dnfRow = rowIs(row, REGATTA, 0, 0, 0),
		atOnce = row ~= nil and r6.leftAt ~= nil and row.t - (r6.go + r6.leftAt) <= 1,
		roundCleared = (me:GetAttribute(Attr.FairRound) or "") == "",
	},
	string.format(
		"R6 via %s, lane %s, GO %.2f s after the start | strokes sent %d | Fair_Leave at %s s | row 34 %s, %s s after the leave | FairRound now %q | R7 and R8 armed",
		tostring(r6.how),
		tostring(r6.lane),
		r6.goAfter or -1,
		#r6.sends,
		if r6.leftAt then string.format("%.2f", r6.leftAt) else "never",
		rowText(row),
		if row and r6.leftAt then string.format("%.2f", row.t - (r6.go + r6.leftAt)) else "-",
		tostring(me:GetAttribute(Attr.FairRound))
	)
)
return report()
```

**A5 (Server).** R7 ends in a Rejoin, R8 in the close; the fair reopens; #64 after 60 s.
- **PASS (D19.7s):** race 2 racing with two strokes; Rejoin "started", Ready; FairRound ""; the race over (Done or Idle).
- **PASS (D25.8):** race 3 racing; DevSimulateLive true closes the fair within 2 s; the round abandoned (FairRound "", dev Rounds empty); the Mill Pond's race attributes gone; GuessOpen and DuckDay gone, and the player's GuessDay and DucksFound (230b #4); the store unchanged by the close (lastSeen aside): nothing recorded.
- **PASS (D25.9):** DevSimulateLive off: FairOpen true within 2 s; RaceState Idle; the stand, the ducklings and the player's attributes back.
- **PASS (D26.2s):** DistributedGameTime at least 60, the groups as in A1.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 A5 (Server, session A, right after A4): R7 ends in a Rejoin (Main's leave runs
-- FairRoundService.clear first, so the DNF is recorded while the profile can be written; D19 "a
-- leaver gets DNF"), R8 ends in the close (D25: every running round abandons and nothing is
-- recorded), the fair reopens, and #64's groups after 60 s (D26).
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xa", "session A runs on tag d5xa (E2), not " .. tostring(TAG))
-- The race with this id once the player's lane is racing with two strokes taken.
local function racing(raceId: number, timeout: number): boolean
	local started = os.clock()
	while os.clock() - started < timeout do
		local race = fairJson("Race")
		if type(race) == "table" and race.state == "Racing" and race.raceId == raceId then
			for _, lane in race.lanes do
				if lane.userId == P.UserId and (lane.strokes or 0) >= 2 then
					return true
				end
			end
		end
		task.wait(0.2)
	end
	return false
end
-- R7: the Rejoin
local r7 = racing(2, 30)
local started7, state7 = "not run", "-"
if r7 then
	started7, state7 = rejoinReady(nil, false)
end
local race7 = fairJson("Race")
check(
	"D19.7s",
	{
		racing = r7,
		rejoined = started7 == "started" and state7 == "Ready",
		roundCleared = (P:GetAttribute(Attr.FairRound) or "") == "",
		raceOver = type(race7) == "table" and (race7.state == "Done" or race7.state == "Idle"),
	},
	string.format(
		"R7 (RaceId 2) racing %s | Rejoin %s, DataState %s | FairRound %q | the race now %s",
		tostring(r7),
		started7,
		state7,
		tostring(P:GetAttribute(Attr.FairRound)),
		if type(race7) == "table" then tostring(race7.state) else "unreadable"
	)
)
-- R8: the close
local r8 = racing(3, 30)
local before = stored()
local closing = os.clock()
ServerStorage:SetAttribute(Attr.DevSimulateLive, true)
local closed = waitAttr(ReplicatedStorage, Attr.FairOpen, false, 3)
local closeIn = os.clock() - closing
local roundGone = waitAttr(P, Attr.FairRound, "", 2)
task.wait(1)
local rounds = fairJson("Rounds")
local after = stored()
local changed = diffs(before, after, SETTLE)
check(
	"D25.8",
	{
		racing = r8,
		closedWithin2s = closed and closeIn <= 2.1,
		roundAbandoned = roundGone and type(rounds) == "table" and next(rounds.rounds) == nil,
		pondCleared = #raceAttrs() == 0,
		standAndDucklingsGone = ReplicatedStorage:GetAttribute(Attr.GuessOpen) == nil
			and ReplicatedStorage:GetAttribute(Attr.DuckDay) == nil,
		playerAttributesGone = P:GetAttribute(Attr.GuessDay) == nil
			and P:GetAttribute(Attr.DucksFound) == nil,
		nothingRecorded = #changed == 0,
	},
	string.format(
		"R8 (RaceId 3) racing %s | DevSimulateLive true: FairOpen false after %.2f s | FairRound %q, rounds %s | Mill Pond race attributes %s | GuessOpen %s, DuckDay %s | player GuessDay %s, DucksFound %s | the store before and after (lastSeen aside): %s",
		tostring(r8),
		closeIn,
		tostring(P:GetAttribute(Attr.FairRound)),
		if type(rounds) == "table" then canon(rounds.rounds) else "unreadable",
		listed(raceAttrs()),
		tostring(ReplicatedStorage:GetAttribute(Attr.GuessOpen)),
		tostring(ReplicatedStorage:GetAttribute(Attr.DuckDay)),
		tostring(P:GetAttribute(Attr.GuessDay)),
		tostring(P:GetAttribute(Attr.DucksFound)),
		listed(changed)
	)
)
-- the reopening
local opening = os.clock()
ServerStorage:SetAttribute(Attr.DevSimulateLive, nil)
local open = waitAttr(ReplicatedStorage, Attr.FairOpen, true, 3)
local openIn = os.clock() - opening
task.wait(1.5)
check(
	"D25.9",
	{
		reopened = open and openIn <= 2.1,
		idle = POND:GetAttribute(Attr.RaceState) == "Idle",
		stand = ReplicatedStorage:GetAttribute(Attr.GuessOpen) ~= nil,
		ducklings = ReplicatedStorage:GetAttribute(Attr.DuckDay) == 20771,
		playerAttributes = P:GetAttribute(Attr.GuessDay) ~= nil
			and P:GetAttribute(Attr.DucksFound) ~= nil,
	},
	string.format(
		"DevSimulateLive off: FairOpen true after %.2f s | RaceState %s | GuessOpen %s, DuckDay %s | %s",
		openIn,
		tostring(POND:GetAttribute(Attr.RaceState)),
		tostring(ReplicatedStorage:GetAttribute(Attr.GuessOpen)),
		tostring(ReplicatedStorage:GetAttribute(Attr.DuckDay)),
		attrs(P, { Attr.GuessDay, Attr.DucksFound, Attr.DuckFullDays })
	)
)
local ok, text = groupReport()
check(
	"D26.2s",
	{
		after60s = workspace.DistributedGameTime >= 60,
		groups = ok,
	},
	"after 60 s (DistributedGameTime "
		.. string.format("%.0f", workspace.DistributedGameTime)
		.. " s) | "
		.. text
)
return report()
```

**A6 (Client).** What the client saw of R7 and R8, and walk round 2. Until R8 is over it answers `A6 WAITING`.
- **PASS (D19.7c):** R7 left the regatta during the Rejoin, with row 34 `(34, 3, 0, 0, 0)`.
- **PASS (D25.10):** R8 saw FairOpen false, its round gone within 3 s, the pond cleared, **no** row 34 (nothing recorded), then the reopening.
- **PASS (D26.2c):** as D26.1c, past 60 s.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 A6 (Client, session A, after A5): what this client saw of R7 (the Rejoin) and R8 (the close),
-- then walk round 2, past 60 s (D26).
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
if not waitFor(function(): boolean
	return G.D5RacesDone == true
end, 45) then
	return "A6 WAITING: R7 and R8 are not over (did A5 run?); send A6 again (it only reads before its walk)"
end
local r7, r8 = raceById("R7"), raceById("R8")
check(
	"D19.7c",
	{
		started = r7 ~= nil and r7.taken == true,
		threeStrokes = r7 ~= nil and #r7.sends == 3,
		leftByTheRejoin = r7 ~= nil and r7.held == true,
		dnfRow = r7 ~= nil and rowIs(r7.row34, REGATTA, 0, 0, 0),
	},
	string.format(
		"R7 via %s, lane %s | strokes %s | FairRound left the regatta at %s s after GO (the Rejoin) | row 34 %s",
		tostring(r7 and r7.how),
		tostring(r7 and r7.lane),
		tostring(r7 and #r7.sends),
		if r7 and r7.heldAt then string.format("%.2f", r7.heldAt) else "never",
		rowText(r7 and r7.row34)
	)
)
local r8Rows = if r8 and r8.go then rowsOf(MSG.FairResult, r8.go) else {}
check(
	"D25.10",
	{
		started = r8 ~= nil and r8.taken == true,
		closeSeen = r8 ~= nil and r8.held == true,
		roundGone = r8 ~= nil and r8.roundGone == true,
		pondCleared = r8 ~= nil and r8.pondCleared == true,
		noResultRow = #r8Rows == 0,
		reopened = r8 ~= nil and r8.reopened == true,
	},
	string.format(
		"R8 via %s | FairOpen false seen at %s s after GO | FairRound gone %s, Mill Pond cleared %s | row 34 since GO: %s | reopened %s",
		tostring(r8 and r8.how),
		if r8 and r8.heldAt then string.format("%.2f", r8.heldAt) else "never",
		tostring(r8 and r8.roundGone),
		tostring(r8 and r8.pondCleared),
		rowsText(r8Rows),
		tostring(r8 and r8.reopened)
	)
)
local walkOk, walkText, tapOk, tapText, groupsOk, groupsText = walkRound()
check(
	"D26.2c",
	{
		after60s = workspace.DistributedGameTime >= 60,
		neverClimbs = walkOk,
		tapsHit = tapOk,
		groupsSeen = groupsOk,
	},
	string.format(
		"walk round 2 (DistributedGameTime %.0f s): %s | taps: %s | this client sees: %s",
		workspace.DistributedGameTime,
		walkText,
		tapText,
		groupsText
	)
)
return report()
```

**A7 (Server).** The costume swap and a respawn.
- **PASS (D26.3s):** Season Clock to Thu 29 Oct 12:00 UTC puts a CostumeHat in each of the six Hub rigs and parks the five everyday hats; the six hats' parts (one each) are in FolkRigs; the groups as in A1.
- **PASS (D26.4s):** P:LoadCharacter gives a new character whose parts are all in Characters.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 A7 (Server, session A): the costume swap. DevHooks Season Clock to Thu 29 Oct 12:00 UTC (the
-- Halloween dressing) re-parents each Hub rig's CostumeHat from ServerStorage.SeasonParked into the
-- rig and parks its everyday hat; Main's DescendantAdded must put the new parts in FolkRigs (D26).
-- Then a respawn: the new character's parts in Characters.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xa", "session A runs on tag d5xa (E2), not " .. tostring(TAG))
local people = workspace.Map.Hub.People
local function costumes(): number
	local count = 0
	for _, rig in people:GetChildren() do
		if rig:FindFirstChild("CostumeHat") then
			count += 1
		end
	end
	return count
end
local answer = clockTo(1793275200) -- Thu 29 Oct 2026 12:00 UTC
local started = os.clock()
while costumes() < 6 and os.clock() - started < 5 do
	task.wait(0.2)
end
local everyday = 0
for _, name in { "StrawHat", "KnitHat", "FlatCap", "Beret", "BoaterHat" } do
	if people:FindFirstChild(name, true) then
		everyday += 1
	end
end
local hatParts, hatMiss = 0, {}
for _, rig in people:GetChildren() do
	local hat = rig:FindFirstChild("CostumeHat")
	if hat then
		for _, part in hat:GetDescendants() do
			if part:IsA("BasePart") then
				hatParts += 1
				if part.CollisionGroup ~= Content.CollisionGroups.FolkRigs then
					table.insert(hatMiss, part:GetFullName() .. " in " .. part.CollisionGroup)
				end
			end
		end
	end
end
local ok, text = groupReport()
check(
	"D26.3s",
	{
		swapped = costumes() == 6 and everyday == 0,
		costumeHatsInFolkRigs = hatParts == 6 and #hatMiss == 0,
		groups = ok,
	},
	string.format(
		"%s | costume hats on %d rigs (%d parts, off FolkRigs: %s), everyday hats left %d | %s",
		answer,
		costumes(),
		hatParts,
		listed(hatMiss),
		everyday,
		text
	)
)
local old = P.Character
P:LoadCharacter()
local waited = os.clock()
while (P.Character == nil or P.Character == old) and os.clock() - waited < 10 do
	task.wait(0.1)
end
task.wait(1.5) -- the new character's parts and its watch (Main's CharacterAdded)
local ok2, text2 = groupReport()
check("D26.4s", {
	respawned = P.Character ~= nil and P.Character ~= old,
	groups = ok2,
}, "after a respawn (P:LoadCharacter) | " .. text2)
return report()
```

**A8 (Client).** Walk round 3. **PASS (D26.3c):** six costume hats seen here; as D26.1c.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 A8 (Client, session A, after A7): walk round 3 after the costume swap and the respawn (D26).
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
local people = hubPeople()
local hats = 0
for _, rig in people:GetChildren() do
	if rig:FindFirstChild("CostumeHat") then
		hats += 1
	end
end
local walkOk, walkText, tapOk, tapText, groupsOk, groupsText = walkRound()
check(
	"D26.3c",
	{
		costumesHere = hats == 6,
		neverClimbs = walkOk,
		tapsHit = tapOk,
		groupsSeen = groupsOk,
	},
	string.format(
		"walk round 3, after the swap (costume hats on %d rigs here) and the respawn: %s | taps: %s | this client sees: %s",
		hats,
		walkText,
		tapText,
		groupsText
	)
)
return report()
```

Stop, E4 (`TAG "d5xa"`). **E4 should show:** v4, lock none, coins 1000, pennants {}, bests {}, fair.card day 20771 with 0 holes (R6's DNF rolled the card and punched nothing), guess and ducks zeros.

**Independent steps:** A2's D26 line and A6-A8 do not depend on D25's results; a D25 FAIL still lets session A finish for D26.

## Session B (tag d5xb): the card, the season ties and the long race

**Setup:** E2 with `SESSION "B"`, `TAG "d5xb"`, `CLOCK 1794052800`, `ROUND_SECONDS 0`, `SIMULATE_LIVE false`. Play, S0, C0. Then B1 at once; B2 to B5 run while R4 paddles out its 150 s.

**B1 (Client).** R4 starts: the four kinds live, 20 mashed strokes, then nothing.
- **PASS (D19.4a):** started in lane 3; GO 2.9-3.5 s after the start.
- R4's strokes, after GO: 0.5 (good, the first), 0.8 (a splash: 0.30 s), 1.4 (rushed: 0.60), 2.2 (good: 0.80), 3.3 (late: 1.10), then 3.45 to 6.30 every 0.15 s (splashes). Every gap is at least 0.10 s from an edge.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 B1 (Client, session B, tag d5xb, Sat 7 Nov 12:00): R4, the long race (D19). The judge's four
-- kinds live (a first stroke at 0.5 s, a splash 0.30 s later, rushed 0.60, good 0.80, late 1.10),
-- then 20 mashed strokes 0.15 s apart (all splashes: no headway), then nothing: the lane runs out of
-- time at Regatta.RaceMaxSeconds (150 s) for a DNF. The race runs in the background; B2 to B4 run
-- during it, B5 reads it after GO + 152 s.
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
assert(
	ReplicatedStorage:GetAttribute(Attr.FairOpen) == true,
	"the fair must be open (session B boots open)"
)
local TIMES = { 0.5, 0.8, 1.4, 2.2, 3.3 }
for i = 1, 20 do
	table.insert(TIMES, 3.3 + 0.15 * i)
end
G.D5RacesDone = false
task.spawn(function()
	runRace({ id = "R4", times = TIMES, dnf = true, resultWithin = 160 })
	G.D5RacesDone = true
end)
waitFor(function(): boolean
	local rec = raceById("R4")
	return rec ~= nil and ((rec.go or 0) > 0 or rec.done == true)
end, 25)
local rec = raceById("R4")
check(
	"D19.4a",
	{
		started = rec ~= nil and rec.taken == true,
		lane3 = rec ~= nil and rec.lane == 3,
		loneCountdown = rec ~= nil
			and rec.goAfter ~= nil
			and rec.goAfter >= 2.9
			and rec.goAfter <= 3.5,
	},
	string.format(
		"R4 via %s | GO %s s after the start (a lone player: CountdownSeconds 3, never GatherSeconds 8) | lane %s | GO at server time %s; R4 is over at about %s (B6 reads it)",
		tostring(rec and rec.how),
		if rec and rec.goAfter then string.format("%.2f", rec.goAfter) else "-",
		tostring(rec and rec.lane),
		if rec and rec.go then string.format("%.1f", rec.go) else "-",
		if rec and rec.go then string.format("%.1f", rec.go + 157) else "-"
	)
)
return report()
```

**B2 (Server).** R4's kinds as the server took them, then the card on Sat 7 Nov.
- **PASS (D19.4b):** at 7 s or later: kinds good 2, splash 21, rushed 1, late 1; 4 strokes kept; progress 4.16 studs (1.28 × (1 + 0.45 + 1 + 0.8)).
- **PASS (D18.1):** regatta 420 punches (day 20764); 380 and 450 do not; holes stay 2.
- **PASS (D18.2):** FairFeatured 3, and the first clear added 2.
- **PASS (D18.5):** 420 (under 44 s) pays pennants 1 and 2 (350), 380 (under 40 s) pennant 3 (500), 450 nothing; Coins +850; Pennant_regatta 3; bests 420, 380, 380 (the lower kept), Best_regatta 380.
- **PASS (D18.7):** ducks 1, the third hole, in one result: full, the prize row 5 (3 Lumina), pennant ducks_1 (100), +1 hole. The store after one SaveNow moved exactly: `bests.ducks nil -> 1`, `coins c -> c+100`, `fair.card.holes 2 -> 3`, `fair.card.prizeDay 0 -> 20764`, `fair.card.punched 4 -> 6`, `pennants.ducks_1 nil -> true`, `seeds.lumina n -> n+3`.
- **PASS (D18.3a):** a repeat ducks clear the same day: no prize, no punch, no pennant.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 B2 (Server, session B, during R4): the judge's kinds as the server took them (D19), then the
-- card on Sat 7 Nov (day 20764: the Regatta featured, FairPrizes row 5 lumina3) through DevHooks
-- Fair Result (D18: one punch per game per day, the featured 2, pennants once, the better best, the
-- full card's prize once, and one update for coins, seeds, the punch and a pennant).
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xb", "session B runs on tag d5xb (E2), not " .. tostring(TAG))
-- R4, once its strokes are in (7 s after GO; the last mashed stroke is at 6.3 s)
local race: any = nil
local waited = os.clock()
repeat
	race = fairJson("Race")
	if type(race) == "table" and race.state == "Racing" and (race.elapsed or 0) >= 7 then
		break
	end
	task.wait(0.25)
until os.clock() - waited > 40
local mine: any = nil
if type(race) == "table" then
	for _, lane in race.lanes do
		if lane.userId == P.UserId then
			mine = lane
		end
	end
end
local kinds = if mine then mine.kinds else {}
check(
	"D19.4b",
	{
		racing = type(race) == "table" and race.state == "Racing",
		kinds = mine ~= nil
			and (kinds.good or 0) == 2
			and (kinds.splash or 0) == 21
			and (kinds.rushed or 0) == 1
			and (kinds.late or 0) == 1,
		kept = mine ~= nil and mine.strokes == 4,
		progress = mine ~= nil and math.abs(mine.progress - 4.16) < 0.001,
	},
	string.format(
		"R4 at %.1f s: state %s, lane %s | kinds %s (expect good 2, splash 21, rushed 1, late 1) | strokes kept %s (4) | progress %s studs (1.28 x (1 + 0.45 + 1 + 0.8) = 4.16)",
		if type(race) == "table" then race.elapsed or -1 else -1,
		if type(race) == "table" then tostring(race.state) else "unreadable",
		tostring(mine and mine.lane),
		canon(kinds),
		tostring(mine and mine.strokes),
		tostring(mine and mine.progress)
	)
)

local _, day = seasonNow()
assert(day == 20764, "session B starts on day 20764 (Sat 7 Nov): E2's DevSeasonClock 1794052800")
local coins0 = P:GetAttribute(Attr.Coins) or 0
local a = result("regatta", 420)
local b = result("regatta", 380)
local c = result("regatta", 450)
task.wait(0.3)
local coins1 = P:GetAttribute(Attr.Coins) or 0
check(
	"D18.1",
	{
		firstClearPunches = a.recorded == true and a.cleared == true and a.punched == true,
		secondDoesNot = b.punched == false
			and b.holesAdded == 0
			and c.punched == false
			and c.holesAdded == 0,
		holesStay = b.holes == 2 and c.holes == 2,
		day = a.day == 20764,
	},
	string.format(
		"regatta 420: punched %s, +%s, holes %s | 380: punched %s, +%s, holes %s | 450: punched %s, +%s, holes %s | day %s | %s",
		tostring(a.punched),
		tostring(a.holesAdded),
		tostring(a.holes),
		tostring(b.punched),
		tostring(b.holesAdded),
		tostring(b.holes),
		tostring(c.punched),
		tostring(c.holesAdded),
		tostring(c.holes),
		tostring(a.day),
		attrs(P, { Attr.CardDay, Attr.CardHoles, Attr.CardPunched })
	)
)
check(
	"D18.2",
	{
		featuredPunches2 = ReplicatedStorage:GetAttribute(Attr.FairFeatured) == GAME.regatta
			and a.holesAdded == 2,
	},
	"FairFeatured "
		.. tostring(ReplicatedStorage:GetAttribute(Attr.FairFeatured))
		.. " (the regatta) | its first clear added "
		.. tostring(a.holesAdded)
		.. " holes (FairCard.FeaturedPunches 2)"
)
check(
	"D18.5",
	{
		pennantsOnce = canon(a.newPennants) == canon({ 1, 2 }) and a.pennantCoins == 350 and canon(
			b.newPennants
		) == canon({ 3 }) and b.pennantCoins == 500 and type(c.newPennants) == "table" and next(
			c.newPennants
		) == nil and c.pennantCoins == 0,
		coins = coins1 - coins0 == 850,
		tierAttribute = P:GetAttribute(Attr.PennantPrefix .. "regatta") == 3,
		betterBestKept = a.best == 420
			and a.newBest == true
			and b.best == 380
			and b.newBest == true
			and c.best == 380
			and c.newBest == false
			and P:GetAttribute(Attr.BestPrefix .. "regatta") == 380,
	},
	string.format(
		"420 under 44 s: pennants %s, %s coins | 380 under 40 s: %s, %s | 450: %s, %s | Coins %d -> %d | Pennant_regatta %s | bests 420 (new %s), 380 (new %s), 380 (new %s) | Best_regatta %s",
		canon(a.newPennants),
		tostring(a.pennantCoins),
		canon(b.newPennants),
		tostring(b.pennantCoins),
		canon(c.newPennants),
		tostring(c.pennantCoins),
		coins0,
		coins1,
		tostring(P:GetAttribute(Attr.PennantPrefix .. "regatta")),
		tostring(a.newBest),
		tostring(b.newBest),
		tostring(c.newBest),
		tostring(P:GetAttribute(Attr.BestPrefix .. "regatta"))
	)
)
-- the full card: the ducks' first clear is the third hole; one result, one update, one SaveNow
local p1 = stored()
local d = result("ducks", 1)
local p2 = stored()
local moved = diffs(p1, p2, SETTLE)
local lumina = if type(p1.seeds) == "table" then p1.seeds.lumina else nil
local want = {
	"bests.ducks nil -> 1",
	"coins " .. canon(p1.coins) .. " -> " .. canon(p1.coins + 100),
	"fair.card.holes 2 -> 3",
	"fair.card.prizeDay 0 -> 20764",
	"fair.card.punched 4 -> 6",
	"pennants.ducks_1 nil -> true",
	"seeds.lumina " .. canon(lumina) .. " -> " .. canon((lumina or 0) + 3),
}
table.sort(want)
local e = result("ducks", 1)
check(
	"D18.7",
	{
		outcome = d.recorded == true
			and d.full == true
			and d.prizePaid == true
			and d.prizeIndex == 5
			and d.prizeCropId == "lumina"
			and d.prizeSeeds == 3
			and canon(d.newPennants) == canon({ 1 })
			and d.pennantCoins == 100
			and d.holesAdded == 1,
		oneUpdate = table.concat(moved, "; ") == table.concat(want, "; "),
	},
	"ducks 1 (the third hole): "
		.. canon(d)
		.. " | the store after one SaveNow moved: "
		.. listed(moved)
)
check(
	"D18.3a",
	{
		prizeOnce = d.prizePaid == true and e.prizePaid == false and e.punched == false and type(
			e.newPennants
		) == "table" and next(e.newPennants) == nil,
	},
	"a repeat ducks clear the same day: prizePaid "
		.. tostring(e.prizePaid)
		.. ", punched "
		.. tostring(e.punched)
		.. ", pennants "
		.. canon(e.newPennants)
)
return report()
```

**B3 (Server).** 00:00 UTC rolls the card.
- **PASS (D18.4):** in one whole second, regatta 400 at Sun 8 Nov 23:59:59 lands on day 20765 and at Mon 9 Nov 00:00:01 on day 20766; each punches 2 (featured) on a card of 2 holes; CardDay 20766, CardHoles 2.
- If both days read one later, the os.time() second ticked between the two calls: run B3 again with `T1, T2 = 1794355199, 1794355201` (two fresh days), any time before B9.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 B3 (Server, session B, during R4, after B2): 00:00 UTC rolls the card (D18). Re-runnable on
-- its own: if both days read one later (the os.time() second ticked), run it again with T1, T2 =
-- 1794355199, 1794355201 (Tue 10 / Wed 11 Nov, two fresh cards) before B9.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xb", "session B runs on tag d5xb (E2), not " .. tostring(TAG))
-- two clears a second either side of 00:00 UTC on the season clock, in one whole second
local T1, T2 = 1794182399, 1794182401 -- Sun 8 Nov 2026 23:59:59 and Mon 9 Nov 00:00:01 UTC
freshSecond()
local c1 = setClock(T1)
local late = result("regatta", 400)
local c2 = setClock(T2)
local early = result("regatta", 400)
task.wait(1.2)
check(
	"D18.4",
	{
		twoCards = late.day == FairRules.dayOf(T1) and early.day == FairRules.dayOf(T2),
		bothPunched = late.punched == true
			and early.punched == true
			and late.holesAdded == 2
			and early.holesAdded == 2,
		newCard = late.holes == 2 and early.holes == 2,
		attributes = P:GetAttribute(Attr.CardDay) == FairRules.dayOf(T2)
			and P:GetAttribute(Attr.CardHoles) == 2,
	},
	string.format(
		"%s: regatta 400 on day %s, punched %s, +%s, holes %s | %s: day %s, punched %s, +%s, holes %s | %s (both days one later: the second ticked; re-run only this step with T1, T2 = 1794355199, 1794355201)",
		c1,
		tostring(late.day),
		tostring(late.punched),
		tostring(late.holesAdded),
		tostring(late.holes),
		c2,
		tostring(early.day),
		tostring(early.punched),
		tostring(early.holesAdded),
		tostring(early.holes),
		attrs(P, { Attr.CardDay, Attr.CardHoles })
	)
)
return report()
```

**B4 (Server).** A "race" prize row in the race weeks, and the featured game across the anchor weeks.
- **PASS (D18.6a):** Thu 12 Nov (day 20769, row 4 race1): regatta +2, ducks +1, full; 1 Fairytale seed (week 3 at the day's last second); Seeds_fairytale +1.
- **PASS (D24.1):** Fri 13 Nov 15:59:30 FairFeatured 3 and a ducks clear +1; at 16:00:01 FairFeatured 2, a regatta clear +1 (no longer featured), holes 2; the badge on the ducks' sign only.
- **PASS (D24.2):** dev Featured at the anchor − 1 s, the anchor, + 1 week − 1 s, + 1 week, + 2 weeks, + 3 weeks and Mon 30 Nov 12:00: regatta, regatta, regatta, ducks, guess, regatta, regatta.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 B4 (Server, session B, during R4, after B3): a "race" prize row in the race weeks (D18), and
-- the featured game across the anchor weeks, live and by FairCardService's dev Featured (D24). The
-- clock only moves forward.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xb", "session B runs on tag d5xb (E2), not " .. tostring(TAG))
-- Thu 12 Nov (day 20769) prints FairPrizes row 4, race1: one seed of the week's variety (week 3,
-- Fairytale, at the day's last second)
clockTo(1794484800)
local fairytale0 = P:GetAttribute(Attr.SeedsPrefix .. "fairytale") or 0
local regatta = result("regatta", 400)
local ducks = result("ducks", 1)
task.wait(0.3)
local fairytale1 = P:GetAttribute(Attr.SeedsPrefix .. "fairytale") or 0
check(
	"D18.6a",
	{
		full = ducks.full == true and ducks.prizePaid == true and regatta.holesAdded == 2,
		raceRow = ducks.prizeIndex == 4
			and ducks.prizeCropId == "fairytale"
			and ducks.prizeSeeds == 1,
		seeds = fairytale1 - fairytale0 == 1,
	},
	string.format(
		"Thu 12 Nov: regatta +%s, ducks +%s, full %s | prize row %s: %s x %s | Seeds_fairytale %d -> %d",
		tostring(regatta.holesAdded),
		tostring(ducks.holesAdded),
		tostring(ducks.full),
		tostring(ducks.prizeIndex),
		tostring(ducks.prizeSeeds),
		tostring(ducks.prizeCropId),
		fairytale0,
		fairytale1
	)
)
-- the featured game turns at the anchor + 1 week (Fri 13 Nov 16:00 UTC): regatta -> ducks
clockTo(1794585570) -- Fri 13 Nov 15:59:30 UTC
local featuredBefore = ReplicatedStorage:GetAttribute(Attr.FairFeatured)
local ducksBefore = result("ducks", 1)
setClock(1794585601) -- 16:00:01 UTC
waitAttr(ReplicatedStorage, Attr.FairFeatured, GAME.ducks, 3)
task.wait(1.2)
local featuredAfter = ReplicatedStorage:GetAttribute(Attr.FairFeatured)
local regattaAfter = result("regatta", 400)
local badges: { [string]: any } = {}
for _, sign in CollectionService:GetTagged(Content.Tags.GameSign) do
	local gui = sign:FindFirstChild("SignGui")
	local badge = if gui then gui:FindFirstChild("Featured") else nil
	if badge and badge:IsA("GuiObject") then
		badges[tostring(sign:GetAttribute(Attr.GameId))] = badge.Visible
	end
end
check(
	"D24.1",
	{
		before = featuredBefore == GAME.regatta and ducksBefore.holesAdded == 1,
		after = featuredAfter == GAME.ducks
			and regattaAfter.holesAdded == 1
			and regattaAfter.holes == 2,
		badgeMoved = badges.ducks == true and badges.regatta == false and badges.guess == false,
	},
	string.format(
		"15:59:30 FairFeatured %s, ducks +%s | 16:00:01 FairFeatured %s, regatta +%s, holes %s | the signs' badge %s",
		tostring(featuredBefore),
		tostring(ducksBefore.holesAdded),
		tostring(featuredAfter),
		tostring(regattaAfter.holesAdded),
		tostring(regattaAfter.holes),
		canon(badges)
	)
)
local ANCHOR, WEEK = 1793980800, 604800
local turns, turnsOk = {}, true
for _, row in
	{
		{ ANCHOR - 1, GAME.regatta },
		{ ANCHOR, GAME.regatta },
		{ ANCHOR + WEEK - 1, GAME.regatta },
		{ ANCHOR + WEEK, GAME.ducks },
		{ ANCHOR + 2 * WEEK, GAME.guess },
		{ ANCHOR + 3 * WEEK, GAME.regatta },
		{ 1796040000, GAME.regatta },
	}
do
	local featured = fairJson("Featured", row[1])
	table.insert(turns, tostring(row[1]) .. " " .. tostring(featured and featured.featuredId))
	turnsOk = turnsOk and type(featured) == "table" and featured.featured == row[2]
end
check(
	"D24.2",
	{
		turn = turnsOk,
	},
	"dev Featured at the anchor - 1 s, the anchor, + 1 week - 1 s, + 1 week, + 2, + 3 weeks and Mon 30 Nov 12:00: "
		.. table.concat(turns, ", ")
		.. " (expect regatta, regatta, regatta, ducks, guess, regatta, regatta: the Tractor Pull and Kite Hill are cut)"
)
return report()
```

**B5 (Server).** The rules on paper (pure FairRules, this server's fresh load).
- **PASS (D18.6b):** prizeFor: 20745 lumina ×2 (before the season), 20763 fairytale ×1, 20764 lumina ×3, 20765 2,500 coins, 20769 fairytale ×1, 20775 kabocha ×1, 20781 blackfutsu ×1 (the encore: the fall varieties by the day), 20787 lumina ×2 (after the season).
- **PASS (D24.3p):** pausedAt on Sat 28 Nov: 17:49:59 false, 17:50:00 true, 17:55:00 true, 18:19:59 true, 18:20:00 false; dayGameAt nil at 17:55 and a game at 17:49:59.
- **PASS (D22.6):** bandFor on 1,000 lbs: 1000, 980, 1020 → 4; 970, 950, 1050 → 3; 940, 900, 1100 → 2; 890, 800, 1200 → 1; 790, 1210 → 0. notchToLbs(134) = 1340.
- **PASS (D23.1):** 16 DuckSpot marks; spotsFor on days 20764-20770: five spots, the same twice, A8's rule each day, at least two different sets.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 B5 (Server, session B, during R4): the rules on paper, from this play server's own FairRules
-- (a fresh load, no Edit cache): the prize rows (D18), the finale pause's edges and the day's game
-- while paused (D24), the guess's band edges (D22) and the duckling spots across a week (D23).
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xb", "session B runs on tag d5xb (E2), not " .. tostring(TAG))
-- day, row id, crop (nil: coins), seeds, coins
local PRIZES = {
	{ 20745, "race1", "lumina", 2, 0 }, -- Mon 19 Oct, before the season: the fallback
	{ 20763, "race1", "fairytale", 1, 0 }, -- Fri 6 Nov: week 3 at the day's last second
	{ 20764, "lumina3", "lumina", 3, 0 },
	{ 20765, "coins2500", nil, 0, 2500 },
	{ 20769, "race1", "fairytale", 1, 0 }, -- Thu 12 Nov: week 3
	{ 20775, "race1", "kabocha", 1, 0 }, -- Wed 18 Nov: week 4
	{ 20781, "race1", "blackfutsu", 1, 0 }, -- Tue 24 Nov: the encore, a fall variety by the day
	{ 20787, "race1", "lumina", 2, 0 }, -- Mon 30 Nov, after the season: the fallback
}
local prizesOk, prizeText = true, {}
for _, row in PRIZES do
	local prize, cropId, seeds, coins = FairRules.prizeFor(row[1])
	local ok = prize ~= nil
		and prize.id == row[2]
		and cropId == row[3]
		and seeds == row[4]
		and coins == row[5]
	prizesOk = prizesOk and ok
	table.insert(
		prizeText,
		string.format(
			"%d %s %s x%d +%d%s",
			row[1],
			tostring(prize and prize.id),
			tostring(cropId),
			seeds,
			coins,
			if ok then "" else " (expected " .. tostring(row[3]) .. " x" .. row[4] .. ")"
		)
	)
end
check("D18.6b", { prizeRows = prizesOk }, "FairRules.prizeFor: " .. table.concat(prizeText, "; "))
-- the pause: finaleAt - 600 s to finaleAt + 1,200 s (Sat 28 Nov 17:50:00 to 18:20:00 UTC)
local PAUSE = {
	{ 1795888199, false },
	{ 1795888200, true },
	{ 1795888500, true },
	{ 1795889999, true },
	{ 1795890000, false },
}
local pauseOk, pauseText = true, {}
for _, row in PAUSE do
	local paused = FairRules.pausedAt(row[1])
	pauseOk = pauseOk and paused == row[2]
	table.insert(pauseText, os.date("!%H:%M:%S", row[1]) .. " " .. tostring(paused))
end
check(
	"D24.3p",
	{
		edges = pauseOk,
		noDayGameWhilePaused = FairRules.dayGameAt(1795888500) == nil
			and FairRules.dayGameAt(1795888199) ~= nil,
	},
	"FairRules.pausedAt on Sat 28 Nov: "
		.. table.concat(pauseText, ", ")
		.. " | dayGameAt 17:55 "
		.. tostring(FairRules.dayGameAt(1795888500))
		.. ", 17:49:59 "
		.. tostring(FairRules.dayGameAt(1795888199))
)
-- the bands against a 1,000-lb pumpkin, exactly on and just past each edge (lbs are 10-lb steps)
local BANDS = {
	{ 1000, 4 },
	{ 980, 4 },
	{ 1020, 4 },
	{ 970, 3 },
	{ 950, 3 },
	{ 1050, 3 },
	{ 940, 2 },
	{ 900, 2 },
	{ 1100, 2 },
	{ 890, 1 },
	{ 800, 1 },
	{ 1200, 1 },
	{ 790, 0 },
	{ 1210, 0 },
}
local bandsOk, bandText = true, {}
for _, row in BANDS do
	local band = FairRules.bandFor(row[1], 1000)
	bandsOk = bandsOk and band == row[2]
	table.insert(bandText, row[1] .. ":" .. band)
end
check(
	"D22.6",
	{
		edges = bandsOk,
		notch = FairRules.notchToLbs(134) == 1340,
	},
	"FairRules.bandFor(guess, 1000): "
		.. table.concat(bandText, " ")
		.. " (2, 5, 10 and 20 % are in their band)"
)
-- the duckling spots for a week: the same twice, A8's rule each day, and not one set for all
local areas = areaOf()
local spotsOk, spotText, sets = true, {}, {}
for day = 20764, 20770 do
	local first = FairRules.spotsFor(day, areas)
	local second = FairRules.spotsFor(day, areas)
	local ok = #first == Balance.Ducks.Count
		and canon(first) == canon(second)
		and spotRule(first, areas)
	spotsOk = spotsOk and ok
	sets[canon(first)] = true
	table.insert(spotText, day .. " " .. table.concat(first, ","))
end
local distinct = 0
for _ in sets do
	distinct += 1
end
local markCount = 0
for _ in areas do
	markCount += 1
end
check(
	"D23.1",
	{
		deterministicAndRuled = spotsOk,
		changesByDay = distinct >= 2,
		marks = markCount == 16,
	},
	string.format(
		"%d DuckSpot marks | FairRules.spotsFor: %s | %d distinct sets in 7 days",
		markCount,
		table.concat(spotText, "; "),
		distinct
	)
)
return report()
```

**B6 (Client).** R4 as the client saw it, and every card row in order. Send it when B5 returns; until R4 is over (GO + about 157 s) it answers `B6 WAITING` with the seconds left.
- **PASS (D19.4c):** FairRules on the 25 sends: good 2, splash 21, rushed 1, late 1, 4 kept; Lane3Progress 4.2; row 34 `(34, 3, 0, 0, 0)` 150.0-150.6 s after GO; lanes 4, 2, 5, 1, 6 hold racers 1-5, each FinishDs (390, 435, 460, 490, 530) appearing 0-0.35 s after its pace (39.0, 43.5, 46.0, 49.0, 53.0 s); no round.
- **PASS (D18.9):** rows 31-34 from B2-B4, in order (the DNF's row aside): `(34, 3, 420, 1, 0) (33, 3, 1, 100, nil) (33, 3, 2, 250, nil) (31, 3, 2, 2, 0) (34, 3, 380, 1, 0) (33, 3, 3, 500, nil) (34, 3, 450, 0, 0) (33, 2, 1, 100, nil) (31, 2, 3, 1, 1) (32, 5, 0, <lumina>, 3) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (31, 2, 3, 1, 1) (32, 4, 0, <fairytale>, 1) (31, 2, 1, 1, 0) (34, 3, 400, 0, 0) (31, 3, 2, 1, 0)` (crop indexes from Content.CropIndex).

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 B6 (Client, session B, after GO + 152 s, the time B1 printed): R4 as this client saw it (D19:
-- the four kinds, mashing, the racers at their paces, the DNF at 150 s), and every card row the
-- server sent for B2-B4 in order (D18, Ui_Notify rows 31-34).
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
local rec = raceById("R4")
assert(rec ~= nil and rec.go ~= nil, "B1's R4 did not start")
if not waitFor(function(): boolean
	return G.D5RacesDone == true
end, 45) then
	return string.format(
		"B6 WAITING: R4 is at %.0f s of its 150; send B6 again in %.0f s (it only reads)",
		now() - rec.go,
		math.max(5, rec.go + 158 - now())
	)
end
local _, kinds, kept = predict(rec.sends)
-- the racers in LaneOrder's free lanes, Content order: lane, racer index, pace, FinishDs
local RACERS = {
	{ 4, 1, 39.0, 390 },
	{ 2, 2, 43.5, 435 },
	{ 5, 3, 46.0, 460 },
	{ 1, 4, 49.0, 490 },
	{ 6, 5, 53.0, 530 },
}
local racersOk, racerText = true, {}
for _, row in RACERS do
	local seen = rec.racerSeen[row[1]]
	local ok = rec.racerLanes[row[1]] == row[2]
		and seen ~= nil
		and seen.ds == row[4]
		and seen.at >= row[3] - 0.05
		and seen.at <= row[3] + 0.35
	racersOk = racersOk and ok
	table.insert(
		racerText,
		string.format(
			"lane %d racer %s FinishDs %s at %s s (pace %.1f)",
			row[1],
			tostring(rec.racerLanes[row[1]]),
			tostring(seen and seen.ds),
			if seen then string.format("%.2f", seen.at) else "never",
			row[3]
		)
	)
end
local row = rec.row34
check(
	"D19.4c",
	{
		fourKindsAndMash = kinds.good == 2
			and kinds.splash == 21
			and kinds.rushed == 1
			and kinds.late == 1
			and kept == 4,
		progress = rec.progress == 4.2,
		dnfAt150 = rowIs(row, REGATTA, 0, 0, 0)
			and row.t - rec.go >= Balance.Regatta.RaceMaxSeconds
			and row.t - rec.go <= Balance.Regatta.RaceMaxSeconds + 0.6,
		racersAtTheirPaces = racersOk,
		roundOver = (me:GetAttribute(Attr.FairRound) or "") == "",
	},
	string.format(
		"R4: %d strokes sent, FairRules judges %s, %d kept | Lane3Progress %s (4.16 studs, one decimal) | row 34 %s at %s s after GO | %s",
		#rec.sends,
		kindsText(kinds),
		kept,
		tostring(rec.progress),
		rowText(row),
		if row then string.format("%.2f", row.t - rec.go) else "-",
		table.concat(racerText, "; ")
	)
)
-- the card rows (31 FairPunch, 32 FairPrize, 33 FairPennant, 34 FairResult) of B2-B4, in order;
-- the DNF's own row 34 (mark 0) is R4's, above
local L = Content.CropIndex
local WANT = {
	{ 34, 3, 420, 1, 0 },
	{ 33, 3, 1, 100 },
	{ 33, 3, 2, 250 },
	{ 31, 3, 2, 2, 0 },
	{ 34, 3, 380, 1, 0 },
	{ 33, 3, 3, 500 },
	{ 34, 3, 450, 0, 0 },
	{ 33, 2, 1, 100 },
	{ 31, 2, 3, 1, 1 },
	{ 32, 5, 0, L.lumina, 3 },
	{ 34, 3, 400, 0, 0 },
	{ 31, 3, 2, 2, 0 },
	{ 34, 3, 400, 0, 0 },
	{ 31, 3, 2, 2, 0 },
	{ 34, 3, 400, 0, 0 },
	{ 31, 3, 2, 2, 0 },
	{ 31, 2, 3, 1, 1 },
	{ 32, 4, 0, L.fairytale, 1 },
	{ 31, 2, 1, 1, 0 },
	{ 34, 3, 400, 0, 0 },
	{ 31, 3, 2, 1, 0 },
}
local got = {}
for _, entry in G.D5Log do
	local card = entry.row == MSG.FairPunch
		or entry.row == MSG.FairPrize
		or entry.row == MSG.FairPennant
		or entry.row == MSG.FairResult
	local dnf = entry.row == MSG.FairResult and entry.a == REGATTA and entry.b == 0
	if card and not dnf then
		table.insert(got, entry)
	end
end
local wantText = {}
for _, w in WANT do
	table.insert(wantText, rowText({ row = w[1], a = w[2], b = w[3], c = w[4], d = w[5] }))
end
check("D18.9", {
	rowsInOrder = rowsText(got) == table.concat(wantText, " "),
}, "rows 31-34 seen: " .. rowsText(got) .. " | expected: " .. table.concat(wantText, " "))
return report()
```

**B7 (Server).** The DNF wrote nothing, then the pause, live.
- **PASS (D19.4d):** Best_regatta 380 and Pennant_regatta 3 as B2 left them; no round.
- **PASS (D24.3):** Sat 28 Nov 17:49:30 FairPaused false; 17:55:00 FairPaused true within 2 s; dev Featured paused, dayGame 0; every sign's ClearLabel reads Text.SignPaused, no badge. It also prints GuessOpen during the pause (see ISSUES #2 in report 232).

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 B7 (Server, session B, after B6): R4's DNF wrote nothing for the regatta (D19), then the
-- finale's pause, live (D24): Sat 28 Nov 17:49:30 UTC is open, 17:55:00 is paused (FairPaused, the
-- signs' words, no badge, no day's game). B8 then fires a start and a guess into the pause.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xb", "session B runs on tag d5xb (E2), not " .. tostring(TAG))
check("D19.4d", {
	bestKept = P:GetAttribute(Attr.BestPrefix .. "regatta") == 380,
	pennantsKept = P:GetAttribute(Attr.PennantPrefix .. "regatta") == 3,
	roundOver = (P:GetAttribute(Attr.FairRound) or "") == "",
}, "after the DNF: " .. attrs(P, {
	Attr.BestPrefix .. "regatta",
	Attr.PennantPrefix .. "regatta",
	Attr.FairRound,
}))
clockTo(1795888170) -- Sat 28 Nov 2026 17:49:30 UTC
local pausedBefore = ReplicatedStorage:GetAttribute(Attr.FairPaused)
setClock(1795888500) -- 17:55:00 UTC
local paused = waitAttr(ReplicatedStorage, Attr.FairPaused, true, 3)
task.wait(1.2)
local featured = fairJson("Featured")
local signsOk, signText = true, {}
for _, sign in CollectionService:GetTagged(Content.Tags.GameSign) do
	local gui = sign:FindFirstChild("SignGui")
	local clear = if gui then gui:FindFirstChild("ClearLabel") else nil
	local badge = if gui then gui:FindFirstChild("Featured") else nil
	local text = if clear and clear:IsA("TextLabel") then clear.Text else "?"
	local badgeShown = badge ~= nil and badge:IsA("GuiObject") and badge.Visible
	signsOk = signsOk and text == Content.Text.SignPaused and not badgeShown
	table.insert(
		signText,
		tostring(sign:GetAttribute(Attr.GameId))
			.. ' "'
			.. text
			.. '" badge '
			.. tostring(badgeShown)
	)
end
check(
	"D24.3",
	{
		openBefore = pausedBefore == false,
		pausedWithin2s = paused,
		devFeatured = type(featured) == "table"
			and featured.paused == true
			and featured.dayGame == 0,
		signs = signsOk,
	},
	string.format(
		"17:49:30 FairPaused %s | 17:55:00 FairPaused %s | dev Featured paused %s, dayGame %s | signs: %s | GuessOpen %s while paused (the stand's window ignores the pause; Fair_Guess refuses)",
		tostring(pausedBefore),
		tostring(ReplicatedStorage:GetAttribute(Attr.FairPaused)),
		tostring(type(featured) == "table" and featured.paused),
		tostring(type(featured) == "table" and featured.dayGame),
		table.concat(signText, ", "),
		tostring(ReplicatedStorage:GetAttribute(Attr.GuessOpen))
	)
)
return report()
```

**B8 (Client).** A start and a guess into the pause.
- **PASS (D24.4):** on the dock, the fair open, no round, the pond Idle, within reach: Fair_Start leaves FairRound not "regatta" and the pond Idle; FairPlay offers nothing while paused; 6 studs from the anchor with no guess today: Fair_Guess leaves GuessDay as it was.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 B8 (Client, session B, during the pause B7 set): a start on the dock and a guess at the stand,
-- each with every other condition met, are refused (D24). The pause B7 set lasts to 18:20:00 on the
-- season clock, 25 minutes.
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
assert(
	ReplicatedStorage:GetAttribute(Attr.FairPaused) == true,
	"B8 runs during the pause (B7 first)"
)
fairPlayDone()
standAt(dockAnchor())
local offered = false
for _ = 1, 10 do
	if bubbleOffers("regatta") then
		offered = true
	end
	task.wait(0.1)
end
local before = {
	open = ReplicatedStorage:GetAttribute(Attr.FairOpen),
	round = me:GetAttribute(Attr.FairRound) or "",
	race = pond():GetAttribute(Attr.RaceState),
	dock = rootDistance(dockAnchor()),
}
Remotes.Fair_Start:FireServer(REGATTA, 0)
task.wait(2)
local roundAfter = me:GetAttribute(Attr.FairRound) or ""
local raceAfter = pond():GetAttribute(Attr.RaceState)
standAt(guessAnchor() + Vector3.new(-6, 0, 0))
local stand = {
	open = ReplicatedStorage:GetAttribute(Attr.GuessOpen),
	day = me:GetAttribute(Attr.GuessDay),
	fairDay = ReplicatedStorage:GetAttribute(Attr.FairDay),
	distance = rootDistance(guessAnchor()),
}
Remotes.Fair_Guess:FireServer(50)
task.wait(1.5)
local guessDay = me:GetAttribute(Attr.GuessDay)
check(
	"D24.4",
	{
		otherwiseStartable = before.open == true
			and before.round == ""
			and before.race == "Idle"
			and before.dock <= 30,
		otherwiseGuessable = stand.distance <= 16 and stand.day ~= stand.fairDay,
		startRefused = roundAfter ~= "regatta" and raceAfter == "Idle",
		guessRefused = guessDay == stand.day,
		noOfferWhilePaused = not offered,
	},
	string.format(
		"dock: FairOpen %s, FairRound %q, RaceState %s, %.1f studs; FairPlay offered the regatta %s | Fair_Start -> FairRound %q, RaceState %s | stand: GuessOpen %s, %.1f studs, GuessDay %s on FairDay %s | Fair_Guess(50) -> GuessDay %s",
		tostring(before.open),
		tostring(before.round),
		tostring(before.race),
		before.dock,
		tostring(offered),
		tostring(roundAfter),
		tostring(raceAfter),
		tostring(stand.open),
		stand.distance,
		tostring(stand.day),
		tostring(stand.fairDay),
		tostring(guessDay)
	)
)
return report()
```

**B9 (Server).** Last: the refusals left nothing; Mon 30 Nov; the prize once after a rejoin; the unwritable profile. Stop after it.
- **PASS (D24.5):** Session fair.guess not dated 20785; dev Rounds empty.
- **PASS (D18.6c):** Mon 30 Nov (day 20787, row 4, no race): regatta +2 (featured), ducks +1, full; 2 Lumina (the fallback); Seeds_lumina +2.
- **PASS (D18.3b):** Rejoin, Ready; CardHoles 3, CardPrizeDay 20787; a ducks and a regatta 380 clear: no prize, no punch, no pennant; Coins and Seeds_lumina unchanged.
- **PASS (D18.8):** Rejoin raw with the stored profile at SCHEMA_VERSION 5: Unsaved, Newer, not writable; regatta 300 records nothing; the store equals the v5 seed; Best_regatta still 380 (the saved one, shown).

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 B9 (Server, session B, last): B8's refusals left nothing (D24); then Mon 30 Nov, after the
-- season: the "race" prize row falls back to 2 Lumina (D18); a rejoin and repeat clears pay nothing
-- more (D18); and last, an unwritable profile records nothing (D18): the stored v4 raised to
-- SCHEMA_VERSION 5 loads read-only (Newer). Stop after it: the session is read-only from here.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xb", "session B runs on tag d5xb (E2), not " .. tostring(TAG))
local s = session()
local rounds = fairJson("Rounds")
check(
	"D24.5",
	{
		guessNotStored = type(s.fair) == "table" and s.fair.guess.day ~= 20785,
		noRound = type(rounds) == "table" and next(rounds.rounds) == nil,
	},
	"Session fair.guess "
		.. canon(if type(s.fair) == "table" then s.fair.guess else nil)
		.. " | dev Rounds "
		.. (if type(rounds) == "table" then canon(rounds.rounds) else "unreadable")
)
clockTo(1796040000) -- Mon 30 Nov 2026 12:00 UTC (day 20787, FairPrizes row 4, no race)
local lumina0 = P:GetAttribute(Attr.SeedsPrefix .. "lumina") or 0
local regatta = result("regatta", 400)
local ducks = result("ducks", 1)
task.wait(0.3)
local lumina1 = P:GetAttribute(Attr.SeedsPrefix .. "lumina") or 0
check(
	"D18.6c",
	{
		full = ducks.full == true and ducks.prizePaid == true and regatta.holesAdded == 2,
		fallback = ducks.prizeIndex == 4
			and ducks.prizeCropId == "lumina"
			and ducks.prizeSeeds == 2,
		seeds = lumina1 - lumina0 == 2,
	},
	string.format(
		"Mon 30 Nov: regatta +%s (featured), ducks +%s, full %s | row %s: %s x %s | Seeds_lumina %d -> %d",
		tostring(regatta.holesAdded),
		tostring(ducks.holesAdded),
		tostring(ducks.full),
		tostring(ducks.prizeIndex),
		tostring(ducks.prizeSeeds),
		tostring(ducks.prizeCropId),
		lumina0,
		lumina1
	)
)
local coins0 = P:GetAttribute(Attr.Coins) or 0
local started, state = rejoinReady(nil, false)
local again1 = result("ducks", 1)
local again2 = result("regatta", 380)
task.wait(0.3)
check(
	"D18.3b",
	{
		rejoined = started == "started" and state == "Ready",
		cardKept = P:GetAttribute(Attr.CardHoles) == 3
			and P:GetAttribute(Attr.CardPrizeDay) == 20787,
		nothingMore = again1.prizePaid == false
			and again2.prizePaid == false
			and again1.punched == false
			and again2.punched == false
			and type(again1.newPennants) == "table"
			and next(again1.newPennants) == nil
			and type(again2.newPennants) == "table"
			and next(again2.newPennants) == nil,
		purseKept = (P:GetAttribute(Attr.Coins) or 0) == coins0
			and (P:GetAttribute(Attr.SeedsPrefix .. "lumina") or 0) == lumina1,
	},
	string.format(
		"Rejoin %s, DataState %s | %s | ducks again: prize %s, punched %s | regatta 380 again: prize %s, punched %s | Coins %d -> %s",
		started,
		state,
		attrs(P, { Attr.CardDay, Attr.CardHoles, Attr.CardPrizeDay }),
		tostring(again1.prizePaid),
		tostring(again1.punched),
		tostring(again2.prizePaid),
		tostring(again2.punched),
		coins0,
		tostring(P:GetAttribute(Attr.Coins))
	)
)
local v4 = stripLock(peek())
local v5 = deepCopy(v4)
v5.SCHEMA_VERSION = 5
local started5, state5 = rejoinReady(HttpService:JSONEncode(v5), true)
local s5 = session()
local refused = result("regatta", 300)
local stored5 = peek()
local changed = diffs(v5, stored5)
check(
	"D18.8",
	{
		readOnly = started5 == "started"
			and state5 == "Unsaved"
			and s5.outcome == "Newer"
			and s5.writable == false,
		recordsNothing = refused.recorded == false,
		storeUntouched = #changed == 0,
		bestShownAsSaved = P:GetAttribute(Attr.BestPrefix .. "regatta") == 380,
	},
	string.format(
		"Rejoin raw (v5) %s -> DataState %s, outcome %s, writable %s | regatta 300: recorded %s | the store against the v5 seed: %s | Best_regatta %s",
		started5,
		state5,
		tostring(s5.outcome),
		tostring(s5.writable),
		tostring(refused.recorded),
		listed(changed),
		tostring(P:GetAttribute(Attr.BestPrefix .. "regatta"))
	)
)
return report()
```

Stop, E4 (`TAG "d5xb"`). **E4 should show:** v5 (B9's seed, never written over), lock none, coins 1950, pennants {regatta_1, regatta_2, regatta_3, ducks_1}, bests {regatta 380, ducks 1}, fair.card day 20787 holes 3 prizeDay 20787, seeds with lumina 5 and fairytale 1 more than the start.

**Independent steps:** B3, B4 and B5 do not depend on B2's verdicts; B6 needs B1's race; B8 needs B7's pause; B9 must be last.

## Session C (tag d5xc): guess and ducks

**Setup:** E2 with `SESSION "C"`, `TAG "d5xc"`, `CLOCK 1794225600`, `ROUND_SECONDS 60`, `SIMULATE_LIVE false`. Play, S0, C0. Then C1 at once. Send C3 straight after C2 (C1's census was taken at the guess, whatever the pace; C3's store line is simplest before the reveal, 30-90 s after the guess).

**C1 (Server).** The day's mystery at 1,370 lbs, the census armed, the day's ducklings.
- **PASS (D22.1):** 60-s weigh-off rounds; `guess 1370 lbs <crop> day 20766`; GuessOpen, the day's crop, GuessDayShown 20766; the Mystery is 5 parts with no WeightTag or Rosette; its scale reads the weight within ±6.1 % (SizeJitterShare 0.02) and never exactly.
- **PASS (D22.1c):** no attribute under Players, ReplicatedStorage or Workspace holds 1,370 or 1,340, or is named GuessLbs, GuessTrueLbs or GuessBand.
- **PASS (D23.1s):** DuckDay 20766, DuckSpot1..5 = FairRules.spotsFor(20766), A8's rule.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 C1 (Server, session C, tag d5xc, Mon 9 Nov 12:00, 60-s weigh-off rounds): the day's mystery
-- set to 1,370 lbs (DevHooks Fair Guess), the census armed (D22: at the guess and at its reveal,
-- every attribute under Players, ReplicatedStorage and Workspace, for the weight 1,370, the guess
-- 1,340 and the three retired names), and the day's duckling spots (D23). Run it first.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xc", "session C runs on tag d5xc (E2), not " .. tostring(TAG))
local state = waitResolved(45)
task.wait(1.5)
local _, day = seasonNow()
assert(day == 20766, "session C starts on day 20766 (Mon 9 Nov): E2's DevSeasonClock 1794225600")
local startsAt = ReplicatedStorage:GetAttribute(Attr.ContestStartsAt) or 0
local endsAt = ReplicatedStorage:GetAttribute(Attr.ContestEndsAt) or 0
local setAnswer = fair("Guess", 1370)
task.wait(1.2)
local runtime = workspace:FindFirstChild("Runtime")
local guessFolder = if runtime then runtime:FindFirstChild("Guess") else nil
local mystery = if guessFolder then guessFolder:FindFirstChild("Mystery") else nil
local parts, extra = 0, {}
if mystery then
	for _, child in mystery:GetDescendants() do
		if child:IsA("BasePart") then
			parts += 1
		end
		if child.Name == "WeightTag" or child.Name == "Rosette" then
			table.insert(extra, child.Name)
		end
	end
end
local scale = if mystery and mystery:IsA("Model") then mystery:GetScale() else 0
local readLbs = (scale * Balance.Visual.TemplateDiameterStuds) ^ 3
check(
	"D22.1",
	{
		ready = state == "Ready",
		rounds60 = endsAt - startsAt == 60,
		weightSet = string.find(setAnswer, "guess 1370 lbs", 1, true) == 1,
		stand = ReplicatedStorage:GetAttribute(Attr.GuessOpen) == true
			and ReplicatedStorage:GetAttribute(Attr.GuessCrop) == FairRules.guessCropFor(20766)
			and ReplicatedStorage:GetAttribute(Attr.GuessDayShown) == 20766,
		plainPumpkin = mystery ~= nil and parts == 5 and #extra == 0,
		sizeNotExact = scale > 0 and readLbs ~= 1370 and math.abs(readLbs / 1370 - 1) <= 0.0613,
	},
	string.format(
		"DataState %s | weigh-off round %s s | %s | %s | Mystery %s, %d parts, extra %s | scale %.6f reads %.1f lbs (%.2f %% off the true weight, within +-6.1 %%: SizeJitterShare 0.02)",
		state,
		tostring(endsAt - startsAt),
		setAnswer,
		attrs(ReplicatedStorage, { Attr.GuessOpen, Attr.GuessCrop, Attr.GuessDayShown }),
		tostring(mystery ~= nil),
		parts,
		listed(extra),
		scale,
		readLbs,
		(readLbs / 1370 - 1) * 100
	)
)
-- the census: kept in _G.D5Census by label ("start" now, "before" at the guess, "after" at its
-- reveal, "final" in C7)
local SECRETS = { 1370, 1340 }
local RETIRED = { GuessLbs = true, GuessTrueLbs = true, GuessBand = true }
local function census(label: string)
	local hits = {}
	local function look(instance: Instance)
		for name, value in instance:GetAttributes() do
			local hit = RETIRED[name] == true
			for _, secret in SECRETS do
				if
					value == secret
					or (type(value) == "string" and string.find(value, tostring(secret), 1, true))
				then
					hit = true
				end
			end
			if hit then
				table.insert(hits, instance:GetFullName() .. "." .. name .. "=" .. tostring(value))
			end
		end
	end
	for _, root in { Players, ReplicatedStorage, workspace } do
		look(root)
		for _, child in root:GetDescendants() do
			look(child)
		end
	end
	local guessNames = {}
	for name in P:GetAttributes() do
		if string.sub(name, 1, 5) == "Guess" then
			table.insert(guessNames, name)
		end
	end
	table.sort(guessNames)
	G.D5Census[label] = {
		at = os.time(),
		hits = hits,
		guessNames = guessNames,
		revealAt = P:GetAttribute(Attr.GuessRevealAt),
		endsAt = ReplicatedStorage:GetAttribute(Attr.ContestEndsAt),
	}
end
G.D5Census = {}
G.D5CensusFn = census
if G.D5CensusConn then
	G.D5CensusConn:Disconnect()
end
G.D5CensusConn = P:GetAttributeChangedSignal(Attr.GuessRevealAt):Connect(function()
	local value = P:GetAttribute(Attr.GuessRevealAt)
	if type(value) == "number" and value > 0 and G.D5Census.before == nil then
		census("before")
	elseif value == 0 and G.D5Census.before ~= nil and G.D5Census.after == nil then
		census("after")
	end
end)
census("start")
check("D22.1c", {
	noSecretAnywhere = #G.D5Census.start.hits == 0,
}, "census at the start (the weight set, no guess yet): " .. listed(G.D5Census.start.hits))
-- the day's ducklings
local areas = areaOf()
local spots = publishedSpots()
G.D5Spots = { [20766] = spots }
check(
	"D23.1s",
	{
		published = ReplicatedStorage:GetAttribute(Attr.DuckDay) == 20766
			and canon(spots) == canon(FairRules.spotsFor(20766, areas)),
		rule = spotRule(spots, areas),
	},
	"DuckDay "
		.. tostring(ReplicatedStorage:GetAttribute(Attr.DuckDay))
		.. ", DuckSpot1..5 "
		.. canon(spots)
)
G.D5Base = stored()
return report()
```

**C2 (Client).** The guess and the first two ducklings.
- **PASS (D22.2):** at 17.5 studs (reach 16) Fair_Guess(134) is refused; at 8 studs it is taken (GuessDay = FairDay) with GuessRevealAt 29-91 s after it; a second guess while it waits leaves GuessRevealAt unchanged; the Player's Guess attributes are GuessDay and GuessRevealAt only.
- **PASS (D23.2):** 8.4 studs from duckling 1's spot finds nothing, 7.6 studs finds it (DucksFound 1); duckling 2 on its spot (3); the nest at 12.4 studs takes none home, at 11.6 studs both (DucksHome 3); rows 36 `(36, 1, 1, nil, nil) (36, 2, 2, nil, nil)` and 37 `(37, 2, 0, nil, nil)`. Distances are measured after the character settles and printed; a measured distance on the wrong side of its radius makes the radius line inconclusive, not failed: run session C again on a new letter.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 C2 (Client, session C, after C1): the guess (D22: refused out of reach, taken in reach, and a
-- waiting guess blocks another; the Player carries GuessDay and GuessRevealAt only), then the first
-- two ducklings and a partial homecoming (D23: the find radius, 8 studs, and the home radius, 12).
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
local reach = Content.FairGames[FairRules.gameIndex("guess")].reachStuds
local since = now()
standAt(guessAnchor() + Vector3.new(-(reach + 1.5), 0, 0))
local far = rootDistance(guessAnchor())
Remotes.Fair_Guess:FireServer(134)
task.wait(1.6)
local dayFar = me:GetAttribute(Attr.GuessDay)
standAt(guessAnchor() + Vector3.new(-8, 0, 0))
local near = rootDistance(guessAnchor())
G.D5GuessAt = now()
Remotes.Fair_Guess:FireServer(134) -- 1,340 lbs
local taken = waitFor(function(): boolean
	return me:GetAttribute(Attr.GuessDay) == ReplicatedStorage:GetAttribute(Attr.FairDay)
end, 3)
local revealAt = me:GetAttribute(Attr.GuessRevealAt)
G.D5RevealAt = revealAt
task.wait(1.1)
Remotes.Fair_Guess:FireServer(150) -- a second guess while the first waits for its reveal
task.wait(1.5)
local revealAfter = me:GetAttribute(Attr.GuessRevealAt)
local guessNames = {}
for name in me:GetAttributes() do
	if string.sub(name, 1, 5) == "Guess" then
		table.insert(guessNames, name)
	end
end
table.sort(guessNames)
check(
	"D22.2",
	{
		farRefused = far > reach and (dayFar == nil or dayFar == 0),
		nearTaken = near <= reach and taken,
		waitsForARound = type(revealAt) == "number"
			and revealAt - G.D5GuessAt >= 29
			and revealAt - G.D5GuessAt < 91,
		secondRefused = revealAfter == revealAt,
		onlyDayAndReveal = table.concat(guessNames, ",") == "GuessDay,GuessRevealAt",
	},
	string.format(
		"%.1f studs (reach %d): GuessDay %s | %.1f studs: taken %s, GuessRevealAt %s (%.1f s after the guess) | a second guess: GuessRevealAt %s | the Player's Guess attributes: %s",
		far,
		reach,
		tostring(dayFar),
		near,
		tostring(taken),
		tostring(revealAt),
		if type(revealAt) == "number" then revealAt - G.D5GuessAt else -1,
		tostring(revealAfter),
		table.concat(guessNames, ", ")
	)
)
-- the ducklings: 1 at the find radius's edge, 2 on its spot, then the nest's radius
local FIND, HOME = Balance.Ducks.FindStuds, Balance.Ducks.HomeStuds
local spots = daySpots()
local spot1, spot2 = spotMark(spots[1]), spotMark(spots[2])
assert(spot1 and spot2, "the day's first two DuckSpot marks are missing")
local outer = standOff(markPos(spot1), FIND + 0.4)
task.wait(0.6)
local foundOuter = me:GetAttribute(Attr.DucksFound)
local inner = standOff(markPos(spot1), FIND - 0.4)
task.wait(0.6)
local foundInner = me:GetAttribute(Attr.DucksFound)
standAt(markPos(spot2), 1.0)
local foundTwo = me:GetAttribute(Attr.DucksFound)
local homeOuter = standOff(homePoint(), HOME + 0.4)
task.wait(0.6)
local homeAtOuter = me:GetAttribute(Attr.DucksHome)
local homeInner = standOff(homePoint(), HOME - 0.4)
task.wait(0.6)
local homeAtInner = me:GetAttribute(Attr.DucksHome)
local found = rowsOf(MSG.DuckFound, since)
local home = rowsOf(MSG.DucksHome, since)
check(
	"D23.2",
	{
		findRadius = outer > FIND and inner <= FIND and foundOuter == 0 and foundInner == 1,
		secondFound = foundTwo == 3,
		homeRadius = homeOuter > HOME
			and homeInner <= HOME
			and homeAtOuter == 0
			and homeAtInner == 3,
		rows = #found == 2
			and rowIs(found[1], 1, 1, nil, nil)
			and rowIs(found[2], 2, 2, nil, nil)
			and #home == 1
			and rowIs(home[1], 2, 0, nil, nil),
	},
	string.format(
		"DuckSpot %s: %.2f studs -> DucksFound %s, %.2f studs -> %s | DuckSpot %s -> %s | the nest: %.2f studs -> DucksHome %s, %.2f studs -> %s | rows 36 %s | 37 %s",
		tostring(spots[1]),
		outer,
		tostring(foundOuter),
		inner,
		tostring(foundInner),
		tostring(spots[2]),
		tostring(foundTwo),
		homeOuter,
		tostring(homeAtOuter),
		homeInner,
		tostring(homeAtInner),
		rowsText(found),
		rowsText(home)
	)
)
return report()
```

**C3 (Server).** The census at the guess, the stored guess, a same-day Rejoin.
- **PASS (D22.3):** the census at the guess found nothing and the Player had GuessDay and GuessRevealAt only; fair.guess day 20766, lbs 1340, trueLbs 1370; its revealAt a round end on the 60-s grid (revealAt 0 once revealed).
- **PASS (D23.3):** fair.ducks day 20766, found 3, home 3, fullDays 0; Rejoin, Ready; DucksFound 3 and DucksHome 3 kept; the waiting guess kept.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 C3 (Server, session C, right after C2): the census at the guess (D22: the weight and the guess
-- appear in no attribute), the guess as stored (one update: day, 1,340, 1,370, the round's end; the
-- second guess left it), then a same-day Rejoin keeps the found and home ducklings (D23).
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xc", "session C runs on tag d5xc (E2), not " .. tostring(TAG))
local before = G.D5Census.before
local profile = stored()
local guess = profile.fair.guess
local revealAt = if before then before.revealAt else nil
local endsAt = if before then before.endsAt else nil
check(
	"D22.3",
	{
		censusAtTheGuess = before ~= nil
			and #before.hits == 0
			and table.concat(before.guessNames, ",") == "GuessDay,GuessRevealAt",
		storedOnce = guess.day == 20766 and guess.lbs == 1340 and guess.trueLbs == 1370,
		waitsForARoundEnd = type(revealAt) == "number"
			and type(endsAt) == "number"
			and revealAt >= endsAt
			and (revealAt - endsAt) % 60 == 0
			and (guess.revealAt == revealAt or guess.revealAt == 0),
	},
	string.format(
		"census at the guess: %s, the Player's Guess attributes %s | GuessRevealAt at the guess %s, that round's end %s | stored fair.guess %s (revealAt 0 once revealed)",
		if before then listed(before.hits) else "NOT RUN (the guess did not land?)",
		if before then table.concat(before.guessNames, ", ") else "-",
		tostring(revealAt),
		tostring(endsAt),
		canon(guess)
	)
)
local ducks = profile.fair.ducks
local started, state = rejoinReady(nil, false)
local after = session()
check(
	"D23.3",
	{
		beforeTheRejoin = ducks.day == 20766
			and ducks.found == 3
			and ducks.home == 3
			and ducks.fullDays == 0,
		rejoined = started == "started" and state == "Ready",
		kept = P:GetAttribute(Attr.DucksFound) == 3 and P:GetAttribute(Attr.DucksHome) == 3,
		guessKept = type(after.fair) == "table"
			and after.fair.guess.day == 20766
			and after.fair.guess.lbs == 1340,
	},
	string.format(
		"stored fair.ducks %s | Rejoin %s, DataState %s | %s | Session fair.guess %s",
		canon(ducks),
		started,
		state,
		attrs(P, { Attr.DucksFound, Attr.DucksHome, Attr.DuckFullDays, Attr.GuessRevealAt }),
		canon(if type(after.fair) == "table" then after.fair.guess else nil)
	)
)
return report()
```

**C4 (Client).** Ducklings 3-5 and all five home.
- **PASS (D23.4):** DucksFound 31, DucksHome 31, DuckFullDays 1; rows 36 `(36, 3, 3) (36, 4, 4) (36, 5, 5)`, one row 37 `(37, 5, 0)` (no partner: no parade), the pennant `(33, 2, 1, 100)` and a punch row for the ducks; Pennant_ducks 1, Best_ducks 1.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 C4 (Client, session C, after C3): ducklings 3 to 5 and the homecoming that brings all five
-- home (D23: one recordResult, fullDays 1, the first pennant, the punch; no partner, so no parade).
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
assert(G.D5GuessAt ~= nil, "run C2 first in this play session")
local since = now()
local spots = daySpots()
for i = 3, 5 do
	local mark = spotMark(spots[i])
	if mark then
		standAt(markPos(mark), 0.9)
	end
end
local found = me:GetAttribute(Attr.DucksFound)
standAt(homePoint() + Vector3.new(14, 0, 0), 0.5)
standAt(homePoint(), 1.2)
local homeMask = me:GetAttribute(Attr.DucksHome)
local fullDays = me:GetAttribute(Attr.DuckFullDays)
local finds = rowsOf(MSG.DuckFound, since)
local homes = rowsOf(MSG.DucksHome, since)
local duckPennant, duckPunch = nil, nil
for _, entry in rowsOf(MSG.FairPennant, since) do
	if entry.a == 2 then
		duckPennant = entry
	end
end
for _, entry in rowsOf(MSG.FairPunch, since) do
	if entry.a == 2 then
		duckPunch = entry
	end
end
check(
	"D23.4",
	{
		allFound = found == 31,
		allHome = homeMask == 31 and fullDays == 1,
		findRows = #finds == 3
			and rowIs(finds[1], 3, 3, nil, nil)
			and rowIs(finds[2], 4, 4, nil, nil)
			and rowIs(finds[3], 5, 5, nil, nil),
		homeRowNoParade = #homes == 1 and rowIs(homes[1], 5, 0, nil, nil),
		firstPennant = rowIs(duckPennant, 2, 1, 100, nil),
		punched = duckPunch ~= nil and duckPunch.c == 1,
		public = me:GetAttribute(Attr.PennantPrefix .. "ducks") == 1
			and me:GetAttribute(Attr.BestPrefix .. "ducks") == 1,
	},
	string.format(
		"DuckSpots %s: DucksFound %s | the nest: DucksHome %s, DuckFullDays %s | rows 36 %s | 37 %s | 33 %s | 31 %s | %s",
		canon(spots),
		tostring(found),
		tostring(homeMask),
		tostring(fullDays),
		rowsText(finds),
		rowsText(homes),
		rowText(duckPennant),
		rowText(duckPunch),
		attrs(me, { Attr.PennantPrefix .. "ducks", Attr.BestPrefix .. "ducks" })
	)
)
return report()
```

**C5 (Client).** The reveal, then one guess a day. Until the reveal (GuessRevealAt, at most 90 s after the guess) it answers `C5 WAITING` and sends nothing.
- **PASS (D22.4):** row 35 `(35, 1340, 1370, 3, 1)` (Very close: 30 of 1,370 lbs, 2.19 %; punched on its day), arriving −0.5 to +2.5 s from GuessRevealAt; GuessRevealAt 0; pennants `(33, 1, 1, 100) (33, 1, 2, 250)`; Best_guess 30, Pennant_guess 2.
- **PASS (D22.4b):** a guess after the reveal, the same day, in reach: refused.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 C5 (Client, session C, after C4): the guess's reveal at its round's end (D22: row 35 to the
-- guesser alone, within 2.5 s of GuessRevealAt), then one guess a day (a guess after the reveal is
-- refused). Until the reveal it only waits (45 s at most) and asks to be sent again.
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
assert(G.D5GuessAt ~= nil, "run C2 first in this play session")
-- the reveal: at the first fair pass on or after GuessRevealAt (os.time()), within 90 s of the guess
local revealAt = G.D5RevealAt or 0
if
	not waitFor(function(): boolean
		return #rowsOf(MSG.GuessReveal, G.D5GuessAt) > 0
	end, math.clamp(revealAt + 5 - os.time(), 1, 45))
then
	return string.format(
		"C5 WAITING: no reveal yet, GuessRevealAt %d is %.0f s away; send C5 again (nothing was sent)",
		revealAt,
		revealAt - os.time()
	)
end
local reveal = rowsOf(MSG.GuessReveal, G.D5GuessAt)[1]
local guessPennants = {}
for _, entry in rowsOf(MSG.FairPennant, G.D5GuessAt) do
	if entry.a == 1 then
		table.insert(guessPennants, entry)
	end
end
check(
	"D22.4",
	{
		revealed = reveal ~= nil,
		toTheGuesser = rowIs(reveal, 1340, 1370, 3, 1),
		atTheRoundEnd = reveal ~= nil and reveal.t >= revealAt - 0.5 and reveal.t <= revealAt + 2.5,
		attributeCleared = me:GetAttribute(Attr.GuessRevealAt) == 0,
		pennants = #guessPennants == 2
			and rowIs(guessPennants[1], 1, 1, 100, nil)
			and rowIs(guessPennants[2], 1, 2, 250, nil),
		publicMark = me:GetAttribute(Attr.BestPrefix .. "guess") == 30
			and me:GetAttribute(Attr.PennantPrefix .. "guess") == 2,
	},
	string.format(
		"row 35 %s at %s (GuessRevealAt was %d) | rows 33 for the guess %s | %s",
		rowText(reveal),
		if reveal then string.format("%.1f", reveal.t) else "never",
		revealAt,
		rowsText(guessPennants),
		attrs(me, { Attr.GuessRevealAt, Attr.BestPrefix .. "guess", Attr.PennantPrefix .. "guess" })
	)
)
-- one guess a day: a guess after the reveal, the same day and in reach, is refused (C6 reads the
-- store: still 1,340)
standAt(guessAnchor() + Vector3.new(-8, 0, 0))
local againAt = now()
Remotes.Fair_Guess:FireServer(150)
task.wait(1.5)
check(
	"D22.4b",
	{
		refused = me:GetAttribute(Attr.GuessRevealAt) == 0
			and #rowsOf(MSG.GuessReveal, againAt) == 0,
	},
	string.format(
		"Fair_Guess(150) %.1f studs from the anchor after the reveal: GuessRevealAt %s, GuessDay %s",
		rootDistance(guessAnchor()),
		tostring(me:GetAttribute(Attr.GuessRevealAt)),
		tostring(me:GetAttribute(Attr.GuessDay))
	)
)
return report()
```

**C6 (Server).** The reveal's record, then Tue 10 Nov.
- **PASS (D22.5):** the census at the reveal found nothing (the guess's lbs and the weight are in no attribute even now; Best_guess 30 and the sign's line are public, the guess is not); fair.guess revealed (revealAt 0) and still 1,340; the card day 20766, 2 holes, mask 3; pennants guess_1, guess_2, ducks_1; bests guess 30, ducks 1; coins +450.
- **PASS (D23.5):** the next day: DucksFound 0, DucksHome 0, DuckFullDays 1 kept; DuckDay 20767 with spotsFor(20767), not yesterday's set; A8's rule.
- **PASS (D22.7):** a Rejoin with yesterday's due guess (1,000 on 1,000): revealed at the join; pennant guess_3, best 0; no punch (the card rolled to 20767 with 0 holes); Coins +500.
- **PASS (D22.8):** a Rejoin with today's due guess (800 on 1,000: exactly 20 %): revealed; punched (1 hole, mask 1); no new pennant; the best stays 0.
- Then it arms the director (background): each C7 homecoming turns the clock to the next noon (and before the third, a Rejoin seeds fullDays 6); after the last, the boundary on Thu 12 Nov.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 C6 (Server, session C, after C5): the census at the reveal and the day's card (D22, D23);
-- then Tue 10 Nov: a new day resets the ducklings (D23), a guess from yesterday revealed at the join
-- pays its pennant and best with no punch, and today's guess revealed at the join punches (D22);
-- then the director, which turns the clock for C7's homecomings and checks the day's last useful
-- boundary (D22, D23).
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xc", "session C runs on tag d5xc (E2), not " .. tostring(TAG))
local after = G.D5Census.after
local p = stored()
check(
	"D22.5",
	{
		censusAtTheReveal = after ~= nil
			and #after.hits == 0
			and table.concat(after.guessNames, ",") == "GuessDay,GuessRevealAt",
		revealedOnceOneADay = p.fair.guess.revealAt == 0
			and p.fair.guess.day == 20766
			and p.fair.guess.lbs == 1340,
		card = p.fair.card.day == 20766 and p.fair.card.holes == 2 and p.fair.card.punched == 3,
		pennants = canon(p.pennants) == canon({ guess_1 = true, guess_2 = true, ducks_1 = true }),
		bests = canon(p.bests) == canon({ guess = 30, ducks = 1 }),
		coins = p.coins - G.D5Base.coins == 450,
	},
	string.format(
		"census at the reveal: %s | stored fair %s | pennants %s | bests %s | coins %s (+%s)",
		if after then listed(after.hits) else "NOT RUN (no reveal yet?)",
		canon(p.fair),
		canon(p.pennants),
		canon(p.bests),
		tostring(p.coins),
		tostring(p.coins - G.D5Base.coins)
	)
)
clockTo(1794312000) -- Tue 10 Nov 2026 12:00 UTC (day 20767)
local spots = publishedSpots()
G.D5Spots[20767] = spots
check(
	"D23.5",
	{
		reset = P:GetAttribute(Attr.DucksFound) == 0
			and P:GetAttribute(Attr.DucksHome) == 0
			and P:GetAttribute(Attr.DuckFullDays) == 1,
		newSpots = ReplicatedStorage:GetAttribute(Attr.DuckDay) == 20767 and canon(spots) == canon(
			FairRules.spotsFor(20767, areaOf())
		) and canon(spots) ~= canon(G.D5Spots[20766]),
		rule = spotRule(spots, areaOf()),
	},
	string.format(
		"%s | DuckDay %s, DuckSpot1..5 %s (yesterday %s)",
		attrs(P, { Attr.DucksFound, Attr.DucksHome, Attr.DuckFullDays }),
		tostring(ReplicatedStorage:GetAttribute(Attr.DuckDay)),
		canon(spots),
		canon(G.D5Spots[20766])
	)
)
-- yesterday's guess (1,000 on 1,000: Spot on), revealed at the next join
local coinsB = P:GetAttribute(Attr.Coins) or 0
local seedB = string.format(
	'{"fair":{"guess":{"day":20766,"lbs":1000,"trueLbs":1000,"revealAt":%d}}}',
	os.time() - 5
)
local startedB, stateB = rejoinReady(seedB, false)
local pb = stored()
check(
	"D22.7",
	{
		rejoined = startedB == "started" and stateB == "Ready",
		revealedAtTheJoin = pb.fair.guess.revealAt == 0 and pb.fair.guess.day == 20766,
		pennantAndBest = pb.pennants.guess_3 == true and pb.bests.guess == 0,
		noPunch = pb.fair.card.day == 20767
			and pb.fair.card.holes == 0
			and pb.fair.card.punched == 0,
		coins = (P:GetAttribute(Attr.Coins) or 0) - coinsB == 500,
	},
	string.format(
		"Rejoin with yesterday's due guess: %s, %s | fair.guess %s | card %s | pennants %s | bests %s | Coins +%s",
		startedB,
		stateB,
		canon(pb.fair.guess),
		canon(pb.fair.card),
		canon(pb.pennants),
		canon(pb.bests),
		tostring((P:GetAttribute(Attr.Coins) or 0) - coinsB)
	)
)
-- today's guess (800 on 1,000: exactly 20 % off, Near enough), revealed at the next join
local seedA = string.format(
	'{"fair":{"guess":{"day":20767,"lbs":800,"trueLbs":1000,"revealAt":%d}}}',
	os.time() - 5
)
local startedA, stateA = rejoinReady(seedA, false)
local pa = stored()
check(
	"D22.8",
	{
		rejoined = startedA == "started" and stateA == "Ready",
		revealedAtTheJoin = pa.fair.guess.revealAt == 0 and pa.fair.guess.day == 20767,
		punched = pa.fair.card.day == 20767
			and pa.fair.card.holes == 1
			and pa.fair.card.punched == 1,
		noNewPennantBestKept = canon(pa.pennants) == canon(pb.pennants) and pa.bests.guess == 0,
	},
	string.format(
		"Rejoin with today's due guess: %s, %s | fair.guess %s | card %s | bests %s",
		startedA,
		stateA,
		canon(pa.fair.guess),
		canon(pa.fair.card),
		canon(pa.bests)
	)
)
-- the director, in the background: on each homecoming of C7 it turns the clock to the next noon (and
-- before the third, seeds fullDays 6); after the last, the boundary on Thu 12 Nov
G.D5Director = { log = {}, done = false }
task.spawn(function()
	local director = G.D5Director
	local function note(text: string)
		table.insert(director.log, string.format("%.0f %s", workspace.DistributedGameTime, text))
	end
	local function fullDays(n: number, timeout: number): boolean
		local waited = os.clock()
		while (P:GetAttribute(Attr.DuckFullDays) or 0) < n and os.clock() - waited < timeout do
			task.wait(0.25)
		end
		return (P:GetAttribute(Attr.DuckFullDays) or 0) >= n
	end
	if not fullDays(2, 120) then
		note("no homecoming on Tue 10 Nov")
		director.done = true
		return
	end
	task.wait(1.5)
	note("fullDays 2; " .. clockTo(1794398400)) -- Wed 11 Nov 12:00 UTC
	if not fullDays(3, 120) then
		note("no homecoming on Wed 11 Nov")
		director.done = true
		return
	end
	task.wait(1.5)
	note("fullDays 3; " .. clockTo(1794484800)) -- Thu 12 Nov 12:00 UTC
	local started, state = rejoinReady('{"fair":{"ducks":{"fullDays":6}}}', false)
	note("seed fullDays 6: " .. started .. " " .. state)
	if not fullDays(7, 120) then
		note("no homecoming on Thu 12 Nov")
		director.done = true
		return
	end
	task.wait(1.5)
	clockTo(1794527905) -- Thu 12 Nov 23:58:25 UTC: a reveal 30-90 s away still falls today
	director.openBefore = ReplicatedStorage:GetAttribute(Attr.GuessOpen)
	clockTo(1794527975) -- 23:59:35 UTC: it would fall tomorrow
	director.openAfter = ReplicatedStorage:GetAttribute(Attr.GuessOpen)
	note(
		"boundary: GuessOpen "
			.. tostring(director.openBefore)
			.. " at 23:58:25, "
			.. tostring(director.openAfter)
			.. " at 23:59:35"
	)
	director.done = true
end)
return report()
```

**C7 (Client).** Three homecomings on three days. Send it straight after C6.
- **PASS (D23.6):** Tue 10 Nov: all five found and home, fullDays 2, no pennant row, Pennant_ducks 1, Best_ducks 2.
- **PASS (D23.7):** Wed 11 Nov: fullDays 3, `(33, 2, 2, 250)`, Pennant_ducks 2, Best_ducks 3.
- **PASS (D23.8):** Thu 12 Nov after the seed: fullDays 7, `(33, 2, 3, 500)`, Pennant_ducks 3, Best_ducks 7.
- **PASS (D22.78c):** row 35 `(35, 1000, 1000, 4, 0)` for yesterday's guess and `(35, 800, 1000, 1, 1)` for today's.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 C7 (Client, session C, right after C6): three homecomings on three days while C6's director
-- turns the clock (D23: fullDays 2 pays no pennant, 3 the second, 7 the third), and the two guess
-- rows C6's seeded joins sent (D22).
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
local DAYS = { 20767, 20768, 20769 }
local FULL = { 2, 3, 7 }
local rounds = {}
for round = 1, 3 do
	local since = now()
	local ready = waitFor(function(): boolean
		return ReplicatedStorage:GetAttribute(Attr.DuckDay) == DAYS[round]
			and me:GetAttribute(Attr.DataState) == "Ready"
			and (round < 3 or me:GetAttribute(Attr.DuckFullDays) == 6)
			and me:GetAttribute(Attr.DucksFound) == 0
	end, 15)
	task.wait(0.5)
	local spots = daySpots()
	for i = 1, Balance.Ducks.Count do
		local mark = spotMark(spots[i])
		if mark then
			standAt(markPos(mark), 0.8)
		end
	end
	standAt(homePoint() + Vector3.new(14, 0, 0), 0.5)
	standAt(homePoint(), 0.5)
	waitFor(function(): boolean
		return me:GetAttribute(Attr.DuckFullDays) == FULL[round]
	end, 4)
	local pennant = nil
	for _, entry in rowsOf(MSG.FairPennant, since) do
		if entry.a == 2 then
			pennant = entry
		end
	end
	rounds[round] = {
		ready = ready,
		spots = canon(spots),
		found = me:GetAttribute(Attr.DucksFound),
		home = me:GetAttribute(Attr.DucksHome),
		fullDays = me:GetAttribute(Attr.DuckFullDays),
		pennant = pennant,
		best = me:GetAttribute(Attr.BestPrefix .. "ducks"),
		tier = me:GetAttribute(Attr.PennantPrefix .. "ducks"),
	}
end
local function roundText(r: any): string
	return string.format(
		"ready %s, spots %s, found %s, home %s, fullDays %s, pennant row %s, Best_ducks %s, Pennant_ducks %s",
		tostring(r.ready),
		r.spots,
		tostring(r.found),
		tostring(r.home),
		tostring(r.fullDays),
		rowText(r.pennant),
		tostring(r.best),
		tostring(r.tier)
	)
end
local r1, r2, r3 = rounds[1], rounds[2], rounds[3]
check("D23.6", {
	homecoming = r1.ready and r1.found == 31 and r1.home == 31 and r1.fullDays == 2,
	noPennantAt2 = r1.pennant == nil and r1.tier == 1,
	best = r1.best == 2,
}, "Tue 10 Nov: " .. roundText(r1))
check("D23.7", {
	homecoming = r2.ready and r2.found == 31 and r2.home == 31 and r2.fullDays == 3,
	secondPennantAt3 = rowIs(r2.pennant, 2, 2, 250, nil) and r2.tier == 2,
	best = r2.best == 3,
}, "Wed 11 Nov: " .. roundText(r2))
check("D23.8", {
	homecoming = r3.ready and r3.found == 31 and r3.home == 31 and r3.fullDays == 7,
	thirdPennantAt7 = rowIs(r3.pennant, 2, 3, 500, nil) and r3.tier == 3,
	best = r3.best == 7,
}, "Thu 12 Nov, after the seed fullDays 6: " .. roundText(r3))
local reveals = rowsOf(MSG.GuessReveal, (G.D5GuessAt or 0) + 1)
local late = nil
local today = nil
for _, entry in reveals do
	if entry.a == 1000 then
		late = entry
	elseif entry.a == 800 then
		today = entry
	end
end
check("D22.78c", {
	lateRevealNoPunch = rowIs(late, 1000, 1000, 4, 0),
	todayRevealPunched = rowIs(today, 800, 1000, 1, 1),
}, "row 35 for yesterday's guess " .. rowText(late) .. ", for today's " .. rowText(today))
return report()
```

**C8 (Server).** The boundary, the end state, a last census. Until the director is done it answers `C8 WAITING`.
- **PASS (D22.9):** GuessOpen true at Thu 12 Nov 23:58:25 and false at 23:59:35 (a reveal 30-90 s away falls today, then tomorrow).
- **PASS (D23.9):** pennants guess_1-3 and ducks_1-3; bests ducks 7, guess 0; fair.ducks fullDays 7, home 31; coins +1,700 (350 + 100 + 500 + 250 + 500).
- **PASS (D22.10):** the census at the end finds nothing.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 C8 (Server, session C, last): the director's log and the day's last useful boundary (D22:
-- GuessOpen at 23:58:25 and 23:59:35 on Thu 12 Nov, 60-s rounds), the store at the end (D23: three
-- pennants at 1, 3 and 7 full days, best 7), and a last census (D22).
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xc", "session C runs on tag d5xc (E2), not " .. tostring(TAG))
local waited = os.clock()
while not G.D5Director.done and os.clock() - waited < 45 do
	task.wait(0.5)
end
local director = G.D5Director
if not director.done then
	return "C8 WAITING: the director is at "
		.. table.concat(director.log, "; ")
		.. "; send C8 again (it only reads until the director is done)"
end
check("D22.9", {
	openBefore = director.openBefore == true,
	closedAfter = director.openAfter == false,
}, "the director: " .. table.concat(director.log, "; "))
local p = stored()
check(
	"D23.9",
	{
		pennants = canon(p.pennants) == canon({
			guess_1 = true,
			guess_2 = true,
			guess_3 = true,
			ducks_1 = true,
			ducks_2 = true,
			ducks_3 = true,
		}),
		bests = p.bests.ducks == 7 and p.bests.guess == 0,
		fullDays = p.fair.ducks.fullDays == 7 and p.fair.ducks.home == 31,
		coins = p.coins - G.D5Base.coins == 1700,
	},
	string.format(
		"stored pennants %s | bests %s | fair.ducks %s | coins %s (+%s: 350 + 100 + 500 + 250 + 500)",
		canon(p.pennants),
		canon(p.bests),
		canon(p.fair.ducks),
		tostring(p.coins),
		tostring(p.coins - G.D5Base.coins)
	)
)
G.D5CensusFn("final")
local final = G.D5Census.final
check("D22.10", {
	noSecretAnywhere = #final.hits == 0,
}, "census at the end: " .. listed(final.hits))
if G.D5CensusConn then
	G.D5CensusConn:Disconnect()
	G.D5CensusConn = nil
end
return report()
```

Stop, E4 (`TAG "d5xc"`). **E4 should show:** v4, lock none, coins 2700, pennants guess_1-3 and ducks_1-3, bests {guess 0, ducks 7}, fair.guess {day 20767, lbs 800, trueLbs 1000, revealAt 0}, fair.ducks {day 20769, found 31, home 31, fullDays 7}.

**Independent steps:** the guess (C2-C5's D22 lines) and the ducks (D23) share the store but not their verdicts: a FAIL in one lets the other's lines finish. C7 needs C6's director.

## Session D (tag d5xd): the regatta's finishes

**Setup:** E2 with `SESSION "D"`, `TAG "d5xd"`, `CLOCK 1794484800`, `ROUND_SECONDS 0`, `SIMULATE_LIVE false`. Play, S0, C0. Then D1 at once, D2 straight after.

**The expected numbers** (FairRules' judge with RushedShare 0.45, LateShare 0.8, StrokeStuds 1.28, a 0.6-s Quad Out glide, a 60-stud course; finishTime's 60 halvings; toDeciseconds floors; computed for this plan in Node from FairRules.luau and again by D1 in the play server):

| Script | Strokes after GO | Kinds the server counts | Kept | Finish (FairRules, as scheduled) | FinishDs (latency 0 / 0.05 / 0.1 s) | Tier | Place |
|---|---|---|---|---|---|---|---|
| the blueprint's (paper only) | 47 at 0.80 from 0.50 | good 47 | 47 | 37.6879 s | 376 | 3 | 1 |
| R1 | 47 at 0.80 from 0.03 | good 47 | 47 | 37.2179 s | 372 / 372 / 373 | 3 | 1 |
| R2 | R1 + 0.20 s | good 47 | 47 | 37.4179 s | 374 / 374 / 375 | 3 | 1 |
| R3 | 50 at 0.80 from 0.50, ± J_MS | good 46, rushed 2 | 48 | 38.6201 s | 386 / 386 / 387 | 3 | 1 |
| R5 | 47 at 0.90 from 0.03 | good 47 | 47 | 41.8179 s | 418 / 418 / 419 | 2 | 2 |
| R4 (session B) | 0.5, 0.8, 1.4, 2.2, 3.3, then 3.45-6.30 every 0.15 | good 2, splash 21, rushed 1, late 1 | 4 | none (4.16 studs) | 0 at 150 s (the DNF) | 0 | none |
| 46 strokes at 0.80 (paper) | | good 46 | 46 | none (58.88 studs) | | | |

- J_MS (milliseconds, one per stroke): `0, 20, -28, -23, -43, 6, 59, 43, 45, 72, 50, 44, 1, -36, 10, 80, -80, -55, 31, 29, 47, 37, 72, 52, 18, 47, 20, 27, 0, 42, 51, 29, 80, -80, -32, 26, -2, -14, 35, 59, 41, 44, 61, 38, 59, 53, 40, 15, -2, -45` (50 values, −80 to +80, sum 1,043). Strokes 17 and 34 land 0.64 s after the stroke before (+80 then −80): rushed. Every other gap is 0.752-0.886 s, at least 0.052 s from an edge, so a frame's timing (≤ 17 ms) cannot change a kind: 5,000 trials with 0-33 ms of send noise all gave 386.
- The racers in a solo race: lane 4 Mabel 39.0 s (390), lane 2 Theo 43.5 (435), lane 5 Rosie 46.0 (460), lane 1 Fern 49.0 (490), lane 6 Bert 53.0 (530); the player in lane 3.
- The marks: under 50 s (499 ds) one pennant, under 44 s (439) two, under 40 s (399) three. A DNF (0) clears nothing.
- Decision 83 on paper: the slowest good rhythm (0.94 s) finishes at 43.66 s from GO + 0.03, the fastest rushed one (0.46 s) at 47.41 s.

**D1 (Server).** The recorder, the baseline, the judge on paper.
- **PASS (D19.1):** strokeQuality: nil good 1; 0.4499 splash 0; 0.45 rushed 0.45; 0.6999 rushed 0.45; 0.70 good 1; 0.95 good 1; 0.9501 late 0.8.
- **PASS (D19.2):** the slowest good rhythm (0.71-0.94 s) finishes before the fastest rushed one (0.46-0.69 s).
- **PASS (D19.0):** the table's paper finishes: 376, 372, 374, 386 (good 46, rushed 2, J_MS sum 1,043), 418 (tier 2); 46 strokes never finish.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 D1 (Server, session D, tag d5xd, Thu 12 Nov 12:00, the Regatta featured): the race recorder
-- armed (DevHooks Fair Race every 0.2 s, the last view of each race kept), the baseline, and the
-- judge on paper from this play server's FairRules: the four kinds at their edges, decision 83's
-- "rhythm beats speed", and the finishes of D2's four scripts (D19). Run it first.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xd", "session D runs on tag d5xd (E2), not " .. tostring(TAG))
local state = waitResolved(45)
task.wait(1.5)
G.D5RaceSnaps = {}
G.D5Recording = true
task.spawn(function()
	while G.D5Recording do
		local race = decode(tostring(H:Invoke("Fair", "Race")))
		if type(race) == "table" and race.state ~= "Idle" and (race.raceId or 0) > 0 then
			G.D5RaceSnaps[race.raceId] = race
		end
		task.wait(0.2)
	end
end)
G.D5Base = stored()
-- the four kinds at their edges (the gap from the last stroke the server took; nil: the first)
local EDGES = {
	{ nil, 1, "good" },
	{ 0.4499, 0, "splash" },
	{ 0.45, 0.45, "rushed" },
	{ 0.6999, 0.45, "rushed" },
	{ 0.70, 1, "good" },
	{ 0.95, 1, "good" },
	{ 0.9501, 0.8, "late" },
}
local edgesOk, edgeText = true, {}
for _, row in EDGES do
	local quality, kind = FairRules.strokeQuality(row[1])
	edgesOk = edgesOk and quality == row[2] and kind == row[3]
	table.insert(edgeText, tostring(row[1]) .. ":" .. kind .. " " .. tostring(quality))
end
check("D19.1", {
	kinds = edgesOk,
	ready = state == "Ready",
}, "FairRules.strokeQuality(gap): " .. table.concat(edgeText, ", "))
-- a steady rhythm from GO + 0.03 s, tapped until the finish
local function rhythm(gapMs: number): number
	local strokes, last = {}, nil
	for i = 0, 299 do
		local at = (30 + gapMs * i) / 1000
		local quality = FairRules.strokeQuality(if last then at - last else nil)
		last = at
		if quality > 0 then
			table.insert(strokes, { at = at, quality = quality })
		end
	end
	return FairRules.finishTime(strokes, Balance.Regatta.CourseStuds) or math.huge
end
local slowestGood, fastestRushed = 0, math.huge
for gap = 710, 940, 10 do
	slowestGood = math.max(slowestGood, rhythm(gap))
end
for gap = 460, 690, 10 do
	fastestRushed = math.min(fastestRushed, rhythm(gap))
end
check(
	"D19.2",
	{
		rhythmBeatsSpeed = slowestGood < fastestRushed,
	},
	string.format(
		"the slowest good rhythm (0.71-0.94 s) finishes at %.3f s, the fastest rushed one (0.46-0.69 s) at %.3f s (RushedShare %.2f)",
		slowestGood,
		fastestRushed,
		Balance.Regatta.RushedShare
	)
)
-- D2's scripts, as scheduled (milliseconds after GO); R3's +-80 ms list is D2's J_MS, verbatim
local J_MS = {
	0,
	20,
	-28,
	-23,
	-43,
	6,
	59,
	43,
	45,
	72,
	50,
	44,
	1,
	-36,
	10,
	80,
	-80,
	-55,
	31,
	29,
	47,
	37,
	72,
	52,
	18,
	47,
	20,
	27,
	0,
	42,
	51,
	29,
	80,
	-80,
	-32,
	26,
	-2,
	-14,
	35,
	59,
	41,
	44,
	61,
	38,
	59,
	53,
	40,
	15,
	-2,
	-45,
}
local jSum = 0
for _, j in J_MS do
	jSum += j
end
local function finishOf(times: { number }): (number?, { [string]: number })
	local kinds = { good = 0, splash = 0, rushed = 0, late = 0 }
	local strokes, last = {}, nil
	for _, at in times do
		local quality, kind = FairRules.strokeQuality(if last then at - last else nil)
		last = at
		kinds[kind] += 1
		if quality > 0 then
			table.insert(strokes, { at = at, quality = quality })
		end
	end
	return FairRules.finishTime(strokes, Balance.Regatta.CourseStuds), kinds
end
local function schedule(
	firstMs: number,
	gapMs: number,
	count: number,
	jitter: { number }?
): { number }
	local times = {}
	for i = 1, count do
		table.insert(times, (firstMs + gapMs * (i - 1) + (if jitter then jitter[i] else 0)) / 1000)
	end
	return times
end
local fRef = finishOf(schedule(500, 800, 47))
local f1 = finishOf(schedule(30, 800, 47))
local f2 = finishOf(schedule(230, 800, 47))
local f3, k3 = finishOf(schedule(500, 800, 48, J_MS))
local f5 = finishOf(schedule(30, 900, 47))
local f46 = finishOf(schedule(30, 800, 46))
local ds = FairRules.toDeciseconds
check(
	"D19.0",
	{
		reference = fRef ~= nil and ds(fRef) == 376,
		r1 = f1 ~= nil and ds(f1) == 372,
		r2 = f2 ~= nil and ds(f2) == 374,
		r3 = f3 ~= nil
			and ds(f3) == 386
			and k3.good == 46
			and k3.rushed == 2
			and jSum == 1043
			and #J_MS == 50,
		r5 = f5 ~= nil and ds(f5) == 418 and FairRules.tiersFor(GAME.regatta, ds(f5)) == 2,
		fortySixNeverFinish = f46 == nil,
	},
	string.format(
		"FairRules.finishTime: the blueprint's 47 at 0.80 from 0.5 s %.4f s (%s ds) | R1 from GO + 0.03 s %.4f (%s) | R2 + 200 ms %.4f (%s) | R3 +-80 ms (J_MS sum %d) %.4f (%s), %s | R5 at 0.90 %.4f (%s, tier %s) | 46 strokes: %s",
		fRef or -1,
		tostring(fRef and ds(fRef)),
		f1 or -1,
		tostring(f1 and ds(f1)),
		f2 or -1,
		tostring(f2 and ds(f2)),
		jSum,
		f3 or -1,
		tostring(f3 and ds(f3)),
		canon(k3),
		f5 or -1,
		tostring(f5 and ds(f5)),
		tostring(f5 and FairRules.tiersFor(GAME.regatta, ds(f5))),
		if f46 then "finishes (WRONG)" else "never finishes"
	)
)
return report()
```

**D2 (Client).** The four races, in the background (about 3 minutes 15 seconds). **PASS (D19.3a):** R1 started.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 D2 (Client, session D, after D1): four races back to back in the background (D19), each a
-- fixed script of Fair_Input strokes on the server clock from GO (RaceStartsAt):
-- R1 47 strokes 0.80 s apart from GO + 0.03 s (the stroke at GO counts: review 230b #3);
-- R2 the same 200 ms later (a constant delay: no tier changes);
-- R3 from GO + 0.5 s, each stroke moved by the fixed +-80 ms list J_MS (two land 0.64 s after the
--    one before, rushed; every other gap stays 0.75-0.90 s, so frame timing cannot flip a kind),
--    until the lane finishes;
-- R5 47 strokes 0.90 s apart from GO + 0.03 s (second place, behind Mabel's 39.0 s).
-- About 3 minutes 15 seconds in all; D3 reads them. Nothing else may move the character meanwhile.
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
assert(
	ReplicatedStorage:GetAttribute(Attr.FairOpen) == true,
	"the fair must be open (session D boots open)"
)
local J_MS = {
	0,
	20,
	-28,
	-23,
	-43,
	6,
	59,
	43,
	45,
	72,
	50,
	44,
	1,
	-36,
	10,
	80,
	-80,
	-55,
	31,
	29,
	47,
	37,
	72,
	52,
	18,
	47,
	20,
	27,
	0,
	42,
	51,
	29,
	80,
	-80,
	-32,
	26,
	-2,
	-14,
	35,
	59,
	41,
	44,
	61,
	38,
	59,
	53,
	40,
	15,
	-2,
	-45,
}
local function schedule(
	firstMs: number,
	gapMs: number,
	count: number,
	jitter: { number }?
): { number }
	local times = {}
	for i = 1, count do
		table.insert(times, (firstMs + gapMs * (i - 1) + (if jitter then jitter[i] else 0)) / 1000)
	end
	return times
end
G.D5RacesDone = false
G.D5RacesArmedAt = now()
task.spawn(function()
	runRace({ id = "R1", times = schedule(30, 800, 47) })
	runRace({ id = "R2", times = schedule(230, 800, 47) })
	runRace({ id = "R3", times = schedule(500, 800, 50, J_MS), stopOnFinish = true })
	runRace({ id = "R5", times = schedule(30, 900, 47) })
	G.D5RacesDone = true
end)
waitFor(function(): boolean
	local rec = raceById("R1")
	return rec ~= nil and ((rec.go or 0) > 0 or rec.done == true)
end, 25)
local rec = raceById("R1")
check(
	"D19.3a",
	{
		started = rec ~= nil and rec.taken == true and (rec.go or 0) > 0,
	},
	string.format(
		"R1 via %s, lane %s, GO %s s after the start | the four races end about %.0f s from now (D3 reads them)",
		tostring(rec and rec.how),
		tostring(rec and rec.lane),
		if rec and rec.goAfter then string.format("%.2f", rec.goAfter) else "-",
		200
	)
)
return report()
```

**D3 (Client).** Send it after D2; until the four races are over it answers `D3 WAITING`.
- **PASS (D19.R1, R2, R3, R5):** started in lane 3; GO 2.9-3.5 s after the start; the strokes sent (R3 48, or 49 when the client saw the finish a frame late), the first at its time ± 0.05 s; FairRules on the actual sends judges the table's kinds and finishes within 0.05 s of the table; the server's mark in row 34 is the table's (one decisecond above at most, and never more than one above FairRules' floor of the send times: the remote's latency); the place and the new-best flag (R1 only); the tier; the racers at Done in their lanes with 390/435/460/490/530.
- **PASS (D19.8):** one punch row `(31, 3, 2, 2, 0)` (R1: the day's first clear, featured) and three pennant rows `(33, 3, 1, 100) (33, 3, 2, 250) (33, 3, 3, 500)`, all from R1.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
-- D5 D3 (Client, session D, when D2's races are over): each race as this client paddled it (D19):
-- the lone countdown, the lane and the racers' lanes, the strokes sent, FairRules' finish from the
-- actual send times, the server's mark in row 34 (one decisecond above at most: the remote's
-- latency), the place, the new-best flag, the tier, and the racers' published finishes.
assert(D5_CLIENT == true, "send the block whole: the D5 client header first")
if not waitFor(function(): boolean
	return G.D5RacesDone == true
end, 45) then
	local last = G.D5Races[#G.D5Races]
	return "D3 WAITING: "
		.. #G.D5Races
		.. " of 4 races begun, "
		.. tostring(last and last.id)
		.. " running; send D3 again in 45 s (it only reads)"
end
-- id: first send, FairRules' finish (s), its mark (ds), place, new best, tier, sends, kinds
local EXPECT = {
	R1 = { 0.03, 37.2179, 372, 1, 1, 3, 47, "good 47, splash 0, rushed 0, late 0" },
	R2 = { 0.23, 37.4179, 374, 1, 0, 3, 47, "good 47, splash 0, rushed 0, late 0" },
	R3 = { 0.5, 38.6201, 386, 1, 0, 3, 48, "good 46, splash 0, rushed 2, late 0" },
	R5 = { 0.03, 41.8179, 418, 2, 0, 2, 47, "good 47, splash 0, rushed 0, late 0" },
}
-- the racers fill the free lanes in LaneOrder, in Content order: lane -> racer index, FinishDs
local RACERS =
	{ [4] = { 1, 390 }, [2] = { 2, 435 }, [5] = { 3, 460 }, [1] = { 4, 490 }, [6] = { 5, 530 } }
local function lanesText(list: { any }?): string
	if list == nil then
		return "-"
	end
	local parts = {}
	for k = 1, Balance.Regatta.Lanes do
		table.insert(parts, tostring(list[k]))
	end
	return table.concat(parts, ",")
end
for _, id in { "R1", "R2", "R3", "R5" } do
	local rec = raceById(id)
	local want = EXPECT[id]
	local finish, kinds, kept = nil, { good = 0, splash = 0, rushed = 0, late = 0 }, 0
	if rec and rec.sends then
		finish, kinds, kept = predict(rec.sends)
	end
	local row = if rec then rec.row34 else nil
	local mark = if row then row.b else nil
	local racersOk = rec ~= nil and rec.racersAtDone ~= nil
	if rec and rec.racersAtDone then
		for lane, racer in RACERS do
			racersOk = racersOk
				and rec.racerLanes[lane] == racer[1]
				and rec.racersAtDone[lane] == racer[2]
		end
	end
	local sends = if rec and rec.sends then #rec.sends else 0
	check(
		"D19." .. id,
		{
			started = rec ~= nil and rec.taken == true and rec.lane == 3,
			loneCountdown = rec ~= nil
				and rec.goAfter ~= nil
				and rec.goAfter >= 2.9
				and rec.goAfter <= 3.5,
			strokes = sends >= want[7] and sends <= want[7] + 1 and math.abs(
				(rec.sends[1] or -1) - want[1]
			) < 0.05,
			judged = kindsText(kinds) == want[8],
			paperFinish = finish ~= nil and math.abs(finish - want[2]) <= 0.05,
			mark = mark ~= nil
				and finish ~= nil
				and mark >= want[3]
				and mark <= want[3] + 1
				and mark - FairRules.toDeciseconds(finish) >= 0
				and mark - FairRules.toDeciseconds(finish) <= 1,
			place = row ~= nil and row.d == want[4],
			newBest = row ~= nil and row.c == want[5],
			tier = mark ~= nil and FairRules.tiersFor(REGATTA, mark) == want[6],
			racers = racersOk,
		},
		string.format(
			"%s via %s: GO %s s after the start, lane %s | %d strokes, first at %s s | FairRules: %s, %d kept, finish %s s | row 34 %s | tier %s | racers at Done %s",
			id,
			tostring(rec and rec.how),
			if rec and rec.goAfter then string.format("%.2f", rec.goAfter) else "-",
			tostring(rec and rec.lane),
			sends,
			if rec and rec.sends and rec.sends[1] then string.format("%.3f", rec.sends[1]) else "-",
			kindsText(kinds),
			kept,
			if finish then string.format("%.4f", finish) else "none",
			rowText(row),
			tostring(mark and FairRules.tiersFor(REGATTA, mark)),
			lanesText(rec and rec.racersAtDone)
		)
	)
end
-- the card and the pennants: only R1 (the day's first clear, featured) punches and wins pennants
local since = G.D5RacesArmedAt or 0
local punches, pennants = {}, {}
for _, entry in rowsOf(MSG.FairPunch, since) do
	table.insert(punches, entry)
end
for _, entry in rowsOf(MSG.FairPennant, since) do
	table.insert(pennants, entry)
end
check("D19.8", {
	onePunch = #punches == 1 and rowIs(punches[1], REGATTA, 2, 2, 0),
	threePennantsOnce = #pennants == 3
		and rowIs(pennants[1], REGATTA, 1, 100, nil)
		and rowIs(pennants[2], REGATTA, 2, 250, nil)
		and rowIs(pennants[3], REGATTA, 3, 500, nil),
}, "rows 31 " .. rowsText(punches) .. " | rows 33 " .. rowsText(pennants))
return report()
```

**D4 (Server).** The races as the server judged them, and the store.
- **PASS (D19.R1s, R2s, R3s, R5s):** each race's last view: the table's kinds and kept strokes; finishAt from the arrival stamps between the table's finish − 0.005 s and + 0.15 s; FinishDs its floor; done.
- **PASS (D19.9):** four races; pennants regatta_1-3; the best R1's FinishDs; coins +850; the card day 20769, 2 holes, mask 4, no prize.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
-- D5 D4 (Server, session D, after D3): each race as the server judged it, from the recorder's last
-- view (D19: the kinds, the strokes kept, the exact finish from the arrival stamps, the mark is its
-- floor in deciseconds), then the store: the pennants paid once, the best R1's, the card's one punch.
assert(D5_SERVER == true, "send the block whole: the D5 server header first")
assert(TAG == "d5xd", "session D runs on tag d5xd (E2), not " .. tostring(TAG))
G.D5Recording = false
local ids = {}
for id in G.D5RaceSnaps do
	table.insert(ids, id)
end
table.sort(ids)
-- in race order: the script, FairRules' finish from the scheduled times, kinds, strokes kept
local WANT = {
	{ "R1", 37.2179, { good = 47 }, 47 },
	{ "R2", 37.4179, { good = 47 }, 47 },
	{ "R3", 38.6201, { good = 46, rushed = 2 }, 48 },
	{ "R5", 41.8179, { good = 47 }, 47 },
}
local bestR1: number? = nil
for index, want in WANT do
	local race = G.D5RaceSnaps[ids[index]]
	local mine: any = nil
	if race then
		for _, lane in race.lanes do
			if lane.userId == P.UserId then
				mine = lane
			end
		end
	end
	local kindsOk = mine ~= nil
	for _, kind in { "good", "splash", "rushed", "late" } do
		kindsOk = kindsOk and ((mine.kinds[kind] or 0) == (want[3][kind] or 0))
	end
	if index == 1 and mine then
		bestR1 = mine.finishDs
	end
	check(
		"D19." .. want[1] .. "s",
		{
			seen = mine ~= nil,
			kinds = kindsOk,
			kept = mine ~= nil and mine.strokes == want[4],
			finishFromArrivals = mine ~= nil
				and type(mine.finishAt) == "number"
				and mine.finishAt >= want[2] - 0.005
				and mine.finishAt <= want[2] + 0.15,
			markIsItsFloor = mine ~= nil
				and type(mine.finishAt) == "number"
				and mine.finishDs == FairRules.toDeciseconds(mine.finishAt),
			done = mine ~= nil and mine.done == true,
		},
		string.format(
			"race %s (%s): kinds %s, kept %s, finishAt %s (FairRules on the schedule %.4f; above it by the remote's latency), FinishDs %s, done %s",
			tostring(ids[index]),
			want[1],
			if mine then canon(mine.kinds) else "-",
			tostring(mine and mine.strokes),
			if mine and mine.finishAt then string.format("%.4f", mine.finishAt) else "-",
			want[2],
			tostring(mine and mine.finishDs),
			tostring(mine and mine.done)
		)
	)
end
local p = stored()
check(
	"D19.9",
	{
		fourRaces = #ids == 4,
		pennantsOnce = canon(p.pennants)
			== canon({ regatta_1 = true, regatta_2 = true, regatta_3 = true }),
		bestIsR1 = bestR1 ~= nil and p.bests.regatta == bestR1,
		coins = p.coins - G.D5Base.coins == 850,
		onePunch = p.fair.card.day == 20769
			and p.fair.card.holes == 2
			and p.fair.card.punched == 4
			and p.fair.card.prizeDay == 0,
	},
	string.format(
		"%d races recorded | stored pennants %s | bests %s (R1 %s) | coins +%s | card %s",
		#ids,
		canon(p.pennants),
		canon(p.bests),
		tostring(bestR1),
		tostring(p.coins - G.D5Base.coins),
		canon(p.fair.card)
	)
)
return report()
```

Stop, E4 (`TAG "d5xd"`). **E4 should show:** v4, lock none, coins 1850, pennants regatta_1-3, bests {regatta: R1's FinishDs}, fair.card {day 20769, holes 2, punched 4, prizeDay 0}.

## Not drillable in a solo session

A Studio solo Play has one player. These blueprint lines need more, so the plan proves them on paper and leaves the live check to a multi-client local server (report 221's method: Aiden starts Test > Clients and Servers > Local Server, a Studio UI step; the 7-player run there needs more free memory than the PC had):
- **the 7th starter waits for the next race**: canStart's "full" at Regatta.Lanes 6 (229b's REAL sandbox: the 7th refused "full");
- **a near watcher holds GO to 8 s** (GatherSeconds): 229b's sandbox, "a near watcher holds GO to 8.05 s";
- **a two-player parade** (row 37's b = 1 for both, once each): 229b's sandbox, "the parade gives both players b 1".
The solo sides run live: the lone countdown (every race), the parade's absence (C4: b = 0).

## The re-runs (D1, D4, D5, D7, D9, D11, D13)

Their procedures stand where they are; only what the Drop 5 build changes is new. Each re-run session uses D5's E2 (a fresh d5x letter, `CLOCK` as noted, `ROUND_SECONDS` as noted, `SIMULATE_LIVE false`) and E4, and drills.md's server prelude with a 20-s wait for the player before its `assert(P)` (223's deviation). Every profile is v4, so each one also checks that the fair's fields ride along unchanged.

| Drill | Where | What changes for v4 profiles and the Drop 5 build |
|---|---|---|
| D1, persistence | `drills/drills.md` | The seed adds `"fair":{"card":{"day":<today>,"holes":2,"punched":4,"prizeDay":0,"introDay":<today>},"ducks":{"day":<today>,"found":3,"home":1,"fullDays":2}},"pennants":{"regatta_1":true,"ducks_1":true},"bests":{"regatta":412,"ducks":2,"guess":20}` (today = the UTC day on the season clock, CLOCK 0). Session 2 reads them back field for field, and CardHoles 2, CardPunched 4, Pennant_regatta 1, Best_regatta 412, Best_guess 20, DuckFullDays 2 after the load. |
| D4, receipts and the loading wait | `drills/drills.md` | On the D1 profile: the ledger stays idempotent, a receipt's 3,000 coins add to the pennant coins already there, and the fair fields are untouched by ProcessReceipt (MonetizationService unchanged since v751). The FailNext 2 loading wait as written. |
| D5, passes | `drills/drills.md` | With the three passes owned, the fair is purchase-proof: DevHooks Fair Result regatta 380 pays exactly 850 pennant coins once and a full card exactly its printed prize, and no pass changes a punch, a mark or a best. |
| D7, ribbons | `drills/drills-v2.md` | Ribbons pay Drop 2's amounts with pennants in the profile; a pennant never sends a RibbonEarned row (pennants are rows 33). |
| D9, signs and welcome back | `drills/drills-v2.md` | As Drop 4, plus the three GameSigns: a SignGui clone on RegattaSign, GuessSign and NestBox.Box, Enabled with FairOpen (open in Studio), the badge on the featured game's sign; no Pennants row on the gate rail (Drop 5.1). |
| D11, a contest round | `architecture-v2-drop2.md`, "D11, a contest round" (ROUND_SECONDS 90) | With a guess waiting for the round's end: the round's end pays the weigh-off (rows 26-28) and reveals the guess (row 35) in the same second; neither changes the other's coins. |
| D13, the Prize rules | `architecture-v2-drop4.md`, "D13, Prize rules" (CLOCK in week 1, e.g. 1792843200, Sat 24 Oct 12:00 UTC) | The Prize numbers unchanged on v4 (200; +50 at +3 h; 220; 50 + 240). The fair's finale pause does not touch tends: SeasonService has no pause, and tends close at finaleAt. |

## If a step fails

| Where | What it means | What happens |
|---|---|---|
| E1 | Studio is not the mirrored build | STOP; the GM mirrors and gates again before any drill |
| an S0, C0 or header assert (the build's rows, the Fair op, a d5x tag, Store mode) | the session's setup or the build differs from the plan | stop play, E4, fix the setup (E2) or report the build difference; never edit the chunk to pass |
| D25 (A1-A6) | the closed fair opened, granted or let a round run | **CRITICAL**: a mid-build publish could grant on live servers. No Alt+P until luau-scripter fixes FairCardService.isOpen or the handler, luau-reviewer re-checks, and session A runs again on a new letter |
| D26 | #64's groups are missing, collide, or a ray misses a rig | HIGH for the release (#64 is live today); luau-scripter fixes Main block 3b; 185's fallback (client-side torso CanCollide false) is the architect's call |
| D18, D19, D22-D24 | a rule differs from FairRules or the blueprint | luau-scripter fixes the service (the line names the values), luau-reviewer re-checks, the session runs again on a new letter; nothing is published |
| D19.R* in D3 only (the server's D4 line passes) | the client's sends were late (the machine was busy) | run session D again; a FAIL in both D3 and D4 is the code's |
| a session nears 5 minutes | Studio's share for the build agents | finish the chunk that is running, stop, E4. Session A can go on from A7 and session B from B7: E2 with the same TAG, `CONTINUE true`, `SIMULATE_LIVE false` and the session's CLOCK, then S0, C0 and the remaining blocks (they need only the store and set their own clock). Sessions C and D keep their census, director and recorder in `_G`: re-run them whole on a new letter |
| a chunk errors | the chunk or a precondition | stop play, E4, read the error; never retry with edits to the game |

**Rollback.** The drills write only Studio drill stores (`_Studio_d5x*`, read by no live server) and ServerStorage attributes; E4 removes the attributes. A session's play changes (the season clock, DevSimulateLive on the server, the costume swap, the spawned races) vanish at Stop. Nothing on the live game changes.

**Re-running.** A store tag is used once: a re-run takes the next letter (d5xe, d5xf, ...), set in E2, E4 and the session's body asserts (`assert(TAG == "d5x?")`), which is the only text to change. Every expected number is the session's, not the tag's.

## Assumptions (checked in Studio for this plan, 2026-10-25, unless marked)

0. **The kits load in play** (not checked: this plan may not start a play session). Checked in Edit with an unparented Folder: a 60,000-character string attribute reads back whole, and `loadstring` compiles and runs a chunk that sees `game`. In play, Play copies ServerStorage's attributes into the server (D17 carried its fixtures that way), the server's ReplicatedStorage attribute replicates to the client, and S0 and C0 run the kits with `loadstring` in the MCP's context. If loadstring is refused there, S0 and C0 say so, and the fallback above sends the kit files (about 13 and 23 KB) as S0 and C0.
1. **229c's DevHooks Fair** is as written above (read in Studio's Main: `onDevInvoke(op, first, second, third, fourth)`, op "Fair", `devFair(subOp, second, third, fourth)`). Not an assumption any more.
2. **Step 3a's FairPlay** creates `Workspace.ClientFx.Games.FairTest` in Studio and takes `"start"` (the focused offer's game) and `"done"` (the mode ends), and the bubble's test hooks `Mode` and `GameId` are on `PlayerGui.ActionGui.Bubble` (read in Studio's FairPlay and ActionBubble). The race kit starts through FairTest when FairPlay offers the regatta, which step 3b's Client.Regatta now does (`FairPlay.register("regatta", ...)`, read in the mirror at 70eb25a), so every race line should say `via FairTest start`. `Fair_Start direct` means the offer did not come within 4 s on the dock: FairPlay then adopts the round, or leaves it at once while a moment runs (assumption 3); either way the line shows it. While its lane is in the race, FairPlay pins the rider on its boat's seat (Regatta's `pose`) and releases it at the lane's exit on the dock once RaceState leaves Done (Regatta's `exit`), so no chunk moves the character during a race, and every race ends with FairTest "done". A5's Rejoin places the character at the gate while that pin may still hold it on the boat: no check reads the position then. FairPlay also sends Fair_Leave when a new character spawns during a round it shows; the only respawn (A7) comes after every race.
3. **FairPlay's moment rule** (read): a round FairPlay did not ask for, taken while a moment runs (Loading, WeighIn, the Season banner, FairCard), is left at once with Fair_Leave. That is why the kit starts through FairPlay when it can, and waits 1 s after each race.
4. **`_G`** lasts between execute_luau calls within one datamodel for the play session (229a-229c staged through `_G` in Edit the same way), and background threads keep running after a call returns (report 221's method). If `_G` does not persist in a play datamodel, B6, D3 and A6 find no race record: their lines say so, and the session runs again with its reading folded into the arming chunk.
5. **A client pivot** of the own character reaches the server within 0.7 s (D17 1A.3's tend), and Studio's client-to-server latency is under 0.1 s (D19's windows).
6. **The marks** as read in Edit: StartPromptAnchor (93, 2.5, 72), GuessAnchor (110.5, 1, −84), HomeMark (−3, 0.5, −149), 16 DuckSpots with their Areas, Lane1-6Start and Exit; StreamingEnabled false (the client sees every mark).
7. **The season clock** moves only by DevHooks Season Clock and real time; RegattaService times races on GetServerTimeNow, so clock jumps never touch a race.
8. **Content.Crops' fall varieties** are porcelain, blackfutsu, fairytale, kabocha in that order (the encore's prize by the day: D18.6b's 20781 is blackfutsu).
9. **A 45-s yield** inside one execute_luau call returns normally (D17's chunks waited as long); longer waits are split into re-sent chunks.
10. **No moment at a session's start** beyond the loading screen: E2's seed (tutorial done, today's gift claimed) keeps the tutorial and the gift out; the card's introduction needs 3 pumpkins sold, which a drill profile never has.

## Appendix: the kits as files

E0 carries these texts byte for byte (its djb2 checks them). Read them to see every helper a header names; send them as S0 and C0 only in the loadstring fallback.

### The server kit (Server)

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server kit (E0 stores it on ServerStorage; S0 loads it in each play session's server). It
-- checks the session and the build once, then keeps its helpers in _G.D5KitS for the session; each
-- server body's header takes them as locals. It reaches the game only through Main's Studio-only
-- DevHooks (Fair, Season, Rejoin, PeekStore, Session, SaveNow), attributes and PhysicsService
-- reads. Every check prints one line: "<id> PASS | values" or "<id> FAIL (<checks>) | values".
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
assert(
	RunService:IsStudio() and RunService:IsServer() and RunService:IsRunning(),
	"the Server datamodel of a Studio play session only"
)
local H = ServerStorage:WaitForChild("DevHooks", 10)
assert(H and H:IsA("BindableFunction"), "no ServerStorage.DevHooks (not a Studio play session?)")
local waitedFor = os.clock()
while #Players:GetPlayers() == 0 and os.clock() - waitedFor < 20 do
	task.wait(0.2)
end
local P = Players:GetPlayers()[1]
assert(P and #Players:GetPlayers() == 1, "exactly one player: a solo Play session")
assert(ServerStorage:GetAttribute("PlayerDataMode") == "DataStore", "D5 runs in Store mode (E2)")
local TAG = ServerStorage:GetAttribute("DevStoreTag")
assert(
	type(TAG) == "string" and string.match(TAG, "^d5x%a$") ~= nil,
	"a d5x drill store only, not " .. tostring(TAG)
)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
assert(Balance.Fair.LiveEnabled == false, "Balance.Fair.LiveEnabled must read false")
assert(
	Balance.Regatta.RushedShare == 0.45,
	"the numbers need Regatta.RushedShare 0.45 (decision 83)"
)
assert(Balance.Guess.SizeJitterShare == 0.02, "the numbers need Guess.SizeJitterShare 0.02")
assert(Balance.FairCard.Holes == 3, "the numbers need FairCard.Holes 3 (the core games)")
local Attr = Content.Attributes
local MSG = Content.MessageIndex
local G = _G :: any
local GAME = {
	guess = FairRules.gameIndex("guess"),
	ducks = FairRules.gameIndex("ducks"),
	regatta = FairRules.gameIndex("regatta"),
}
assert(
	GAME.guess == 1 and GAME.ducks == 2 and GAME.regatta == 3,
	"Content.FairGames' order changed"
)
-- What the game moves by itself between two store reads (GardenService's lastSeen).
local SETTLE = { lastSeen = true }
local POND = workspace.Map.GlasshouseGarden.MillPond

local function decode(raw: any): any
	if type(raw) ~= "string" then
		return nil
	end
	local ok, value = pcall(HttpService.JSONDecode, HttpService, raw)
	return if ok then value else nil
end

-- DevHooks Fair <sub-op> (Main, step 2c): State, Result, Featured, Rounds, Race, Guess, Ducks.
local function fair(sub: string, first: any?, second: any?, third: any?): string
	return tostring(H:Invoke("Fair", sub, first, second, third))
end

local function fairJson(sub: string, first: any?): any
	return decode(fair(sub, first))
end

local probe = fair("State")
assert(type(decode(probe)) == "table", "DevHooks Fair State answered " .. string.sub(probe, 1, 80))

-- One text per value whatever the key order or JSON form: sorted keys, whole numbers in %d.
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

-- Every path where a and b differ, "path a -> b", skipping the dotted paths in skip.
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

local function peek(): any
	return decode(H:Invoke("PeekStore", P.UserId))
end

local function session(): any
	return decode(H:Invoke("Session", P.Name)) or {}
end

-- SaveNow, once more while an autosave is in flight ("busy").
local function saveNow(): string
	local answer = ""
	for _ = 1, 5 do
		answer = tostring(H:Invoke("SaveNow", P.Name))
		if answer ~= "busy" then
			return answer
		end
		task.wait(1)
	end
	return answer
end

-- The stored profile after a SaveNow, without its lock.
local function stored(): any
	saveNow()
	return stripLock(peek())
end

-- DataState once the load has resolved: "Ready" (writable) or "Unsaved" (read-only).
local function waitResolved(timeout: number?): string
	local started = os.clock()
	while os.clock() - started < (timeout or 45) do
		local state = P:GetAttribute(Attr.DataState)
		if state == "Ready" or state == "Unsaved" then
			return state
		end
		task.wait(0.1)
	end
	return tostring(P:GetAttribute(Attr.DataState))
end

-- DevHooks Rejoin (Main: the leave, then the seed, merged or raw, then the join), the resolved
-- load and the join hooks after it (the fair's onJoin is the last of them).
local function rejoinReady(json: string?, raw: boolean?): (string, string)
	local started = tostring(H:Invoke("Rejoin", P.Name, json, if raw then "raw" else nil))
	local state = waitResolved(45)
	task.wait(1.5)
	return started, state
end

-- The season clock now and its day (DevHooks Fair Featured with no time: SeasonService.now()).
local function seasonNow(): (number, number)
	local featured = fairJson("Featured")
	return featured.t, featured.day
end

-- DevHooks Season Clock: the dev clock at t from now on (SeasonService.now() then moves on in real
-- time). setClock never waits; clockTo waits for the card's day and one pass of every fair service.
local function setClock(t: number): string
	return tostring(H:Invoke("Season", "Clock", t))
end

local function clockTo(t: number): string
	local answer = setClock(t)
	local want = FairRules.dayOf(t)
	local started = os.clock()
	while ReplicatedStorage:GetAttribute(Attr.FairDay) ~= want and os.clock() - started < 3 do
		task.wait(0.05)
	end
	task.wait(1.2)
	return answer
end

-- Returns at the start of a new os.time() second (at most 1 s), so a step has a whole second.
local function freshSecond()
	local second = os.time()
	while os.time() == second do
		task.wait()
	end
end

-- DevHooks Fair Result for the one player (FairCardService.dev Result): the Outcome as a table.
local function result(gameId: string, mark: number, best: number?): any
	local raw = fair("Result", gameId, mark, best)
	return decode(raw) or { error = raw, recorded = "no outcome" }
end

local function attrs(instance: Instance, names: { string }): string
	local out = {}
	for _, name in names do
		table.insert(out, name .. "=" .. tostring(instance:GetAttribute(name)))
	end
	return table.concat(out, " ")
end

local function waitAttr(instance: Instance, name: string, want: any, timeout: number): boolean
	local started = os.clock()
	while instance:GetAttribute(name) ~= want and os.clock() - started < timeout do
		task.wait(0.05)
	end
	return instance:GetAttribute(name) == want
end

-- The race attributes the Mill Pond carries now (none while the fair is closed).
local function raceAttrs(): { string }
	local names = {}
	for name in POND:GetAttributes() do
		if
			name == Attr.RaceState
			or name == Attr.RaceId
			or name == Attr.GatherEndsAt
			or name == Attr.RaceStartsAt
			or string.match(name, "^" .. Attr.LanePrefix .. "%d")
		then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

-- The DuckSpot marks under Workspace.Map as DucklingService reads them: SpotIndex -> Area.
local function areaOf(): { [number]: string }
	local areas = {}
	for _, mark in CollectionService:GetTagged(Content.Tags.DuckSpot) do
		local index, area = mark:GetAttribute(Attr.SpotIndex), mark:GetAttribute(Attr.Area)
		if
			mark:IsDescendantOf(workspace.Map)
			and type(index) == "number"
			and type(area) == "string"
		then
			areas[index] = area
		end
	end
	return areas
end

-- Duckling i's SpotIndex as ReplicatedStorage shows it (DuckSpot1..Count).
local function publishedSpots(): { number }
	local spots = {}
	for i = 1, Balance.Ducks.Count do
		table.insert(spots, ReplicatedStorage:GetAttribute(Attr.DuckSpotPrefix .. i) or 0)
	end
	return spots
end

-- A8's rule: distinct spots, at least one "fair", at least one other, at most one "hill".
local function spotRule(spots: { number }, areas: { [number]: string }): boolean
	local seen, fairs, others, hills = {}, 0, 0, 0
	for _, index in spots do
		if seen[index] or areas[index] == nil then
			return false
		end
		seen[index] = true
		if areas[index] == "fair" then
			fairs += 1
		else
			others += 1
		end
		if areas[index] == "hill" then
			hills += 1
		end
	end
	return fairs >= 1 and others >= 1 and hills <= 1
end

-- #64 (Main block 3b): the two groups, the Hub rigs' parts and the character's parts.
local function groupReport(): (boolean, string)
	local folk, chars = Content.CollisionGroups.FolkRigs, Content.CollisionGroups.Characters
	local registered = PhysicsService:IsCollisionGroupRegistered(folk)
		and PhysicsService:IsCollisionGroupRegistered(chars)
	local apart = registered and not PhysicsService:CollisionGroupsAreCollidable(folk, chars)
	local others = registered
		and PhysicsService:CollisionGroupsAreCollidable("Default", folk)
		and PhysicsService:CollisionGroupsAreCollidable("Default", chars)
		and PhysicsService:CollisionGroupsAreCollidable(chars, chars)
	local rigParts, rigMiss = 0, {}
	for _, part in workspace.Map.Hub.People:GetDescendants() do
		if part:IsA("BasePart") then
			rigParts += 1
			if part.CollisionGroup ~= folk then
				table.insert(rigMiss, part:GetFullName() .. " in " .. part.CollisionGroup)
			end
		end
	end
	local charParts, charMiss = 0, {}
	local character = P.Character
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				charParts += 1
				if part.CollisionGroup ~= chars then
					table.insert(charMiss, part.Name .. " in " .. part.CollisionGroup)
				end
			end
		end
	end
	local ok = registered
		and apart
		and others
		and rigParts > 0
		and #rigMiss == 0
		and charParts > 0
		and #charMiss == 0
	return ok,
		string.format(
			"groups registered %s, FolkRigs-Characters collide %s, Default and Characters-Characters collide %s | Hub.People %d parts, off FolkRigs: %s | character %d parts, off Characters: %s",
			tostring(registered),
			tostring(not apart),
			tostring(others),
			rigParts,
			listed(rigMiss),
			charParts,
			listed(charMiss)
		)
end

local OUT: { string } = {}
local function check(id: string, checks: { [string]: boolean }, values: string)
	local failed, count = {}, 0
	for name, ok in checks do
		count += 1
		if ok ~= true then
			table.insert(failed, name)
		end
	end
	if count == 0 then
		table.insert(failed, "noChecks")
	end
	table.sort(failed)
	local verdict = if #failed == 0 then "PASS" else "FAIL (" .. table.concat(failed, ", ") .. ")"
	table.insert(OUT, id .. " " .. verdict .. " | " .. values)
end

local function report(): string
	return table.concat(OUT, "\n")
end

local function begin()
	table.clear(OUT)
end

local KIT = {
	Players = Players,
	HttpService = HttpService,
	ReplicatedStorage = ReplicatedStorage,
	RunService = RunService,
	ServerStorage = ServerStorage,
	CollectionService = CollectionService,
	PhysicsService = PhysicsService,
	H = H,
	P = P,
	TAG = TAG,
	Balance = Balance,
	Content = Content,
	FairRules = FairRules,
	Attr = Attr,
	MSG = MSG,
	G = G,
	GAME = GAME,
	SETTLE = SETTLE,
	POND = POND,
	decode = decode,
	fair = fair,
	fairJson = fairJson,
	canon = canon,
	deepCopy = deepCopy,
	diffs = diffs,
	listed = listed,
	stripLock = stripLock,
	peek = peek,
	session = session,
	saveNow = saveNow,
	stored = stored,
	waitResolved = waitResolved,
	rejoinReady = rejoinReady,
	seasonNow = seasonNow,
	setClock = setClock,
	clockTo = clockTo,
	freshSecond = freshSecond,
	result = result,
	attrs = attrs,
	waitAttr = waitAttr,
	raceAttrs = raceAttrs,
	areaOf = areaOf,
	publishedSpots = publishedSpots,
	spotRule = spotRule,
	groupReport = groupReport,
	check = check,
	report = report,
	begin = begin,
}
G.D5KitS = KIT
return string.format(
	"D5 server kit installed: %s (%d), store GiantPumpkinPlayer_v1_Studio_%s, the Fair op answers, Balance as the plan assumes",
	P.Name,
	P.UserId,
	TAG
)
```

### The client kit (Client)

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client kit (S0 hands it to the client; C0 loads it in each play session's client). It keeps
-- its helpers in _G.D5KitC for the session; each client body's header takes them as locals. It
-- does only what a player's client can: it moves its own character (a client pivot replicates),
-- fires the four Fair_* remotes with the server's payloads (indexes and intents), starts and ends a
-- round through FairPlay's Studio-only FairTest transport when the game is offered, and reads
-- replicated state. Its Ui_Notify log (_G.D5Log) and race records (_G.D5Races) last the session.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
assert(
	RunService:IsStudio() and RunService:IsClient() and RunService:IsRunning(),
	"the Client datamodel of a Studio play session only"
)
local me = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
assert(Remotes, "no ReplicatedStorage.Remotes")
for _, name in { "Fair_Start", "Fair_Input", "Fair_Leave", "Fair_Guess", "Ui_Notify" } do
	assert(Remotes:WaitForChild(name, 10), "Remotes." .. name .. " is missing (Main makes it)")
end
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local Attr = Content.Attributes
local MSG = Content.MessageIndex
local REGATTA = FairRules.gameIndex("regatta")
local STROKE = Content.FairInputIndex.Stroke
local G = _G :: any

local function now(): number
	return workspace:GetServerTimeNow()
end

local function live(): (Model?, BasePart?, Humanoid?)
	local character = me.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if character and root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
		return character, root, humanoid
	end
	return nil, nil, nil
end

local function waitFor(predicate: () -> boolean, timeout: number): boolean
	local started = os.clock()
	while os.clock() - started < timeout do
		if predicate() then
			return true
		end
		task.wait(0.05)
	end
	return predicate()
end

-- Ready: the profile, the patch, a live character and the loading screen done (30 s at most).
local function ready(): boolean
	return waitFor(function(): boolean
		local screen = ReplicatedFirst:FindFirstChild("LoadingScreen")
		local phase = if screen then screen:GetAttribute(Attr.LoadingPhase) else nil
		return me:GetAttribute(Attr.DataState) == "Ready"
			and (me:GetAttribute(Attr.PatchIndex) or 0) >= 1
			and live() ~= nil
			and (phase == nil or phase == "Done")
	end, 30)
end
assert(ready() and live() ~= nil, "no live, loaded character")

if G.D5Log == nil then
	G.D5Log = {}
	G.D5LogConn = Remotes.Ui_Notify.OnClientEvent:Connect(function(row, a, b, c, d)
		table.insert(
			G.D5Log,
			{ t = workspace:GetServerTimeNow(), row = row, a = a, b = b, c = c, d = d }
		)
	end)
end
if G.D5Races == nil then
	G.D5Races = {}
end

-- The Ui_Notify rows of one index since a server time.
local function rowsOf(row: number, since: number?): { any }
	local found = {}
	for _, entry in G.D5Log do
		if entry.row == row and entry.t >= (since or 0) then
			table.insert(found, entry)
		end
	end
	return found
end

local function rowText(entry: any): string
	if entry == nil then
		return "none"
	end
	return string.format(
		"(%s, %s, %s, %s, %s)",
		tostring(entry.row),
		tostring(entry.a),
		tostring(entry.b),
		tostring(entry.c),
		tostring(entry.d)
	)
end

local function rowsText(list: { any }): string
	local parts = {}
	for _, entry in list do
		table.insert(parts, rowText(entry))
	end
	return if #parts == 0 then "none" else table.concat(parts, " ")
end

-- Whether a row carries exactly these values (nil where the server sends none).
local function rowIs(entry: any, a: any, b: any, c: any, d: any): boolean
	return entry ~= nil and entry.a == a and entry.b == b and entry.c == c and entry.d == d
end

-- One text per value whatever the key order: sorted keys, whole numbers in %d (the server's canon).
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

local function attrs(instance: Instance, names: { string }): string
	local out = {}
	for _, name in names do
		table.insert(out, name .. "=" .. tostring(instance:GetAttribute(name)))
	end
	return table.concat(out, " ")
end

local function markPos(instance: Instance): Vector3
	if instance:IsA("Attachment") then
		return instance.WorldPosition
	end
	return (instance :: BasePart).Position
end

-- The character stands with its root its standing height above point; a client pivot replicates.
local function standAt(point: Vector3, settle: number?)
	local character, root, humanoid = live()
	assert(character and root and humanoid, "no live character")
	character:PivotTo(CFrame.new(point + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)))
	task.wait(settle or 0.7)
end

local function rootDistance(point: Vector3): number
	local _, root = live()
	return if root then (root.Position - point).Magnitude else math.huge
end

local OUT: { string } = {}
local function check(id: string, checks: { [string]: boolean }, values: string)
	local failed, count = {}, 0
	for name, ok in checks do
		count += 1
		if ok ~= true then
			table.insert(failed, name)
		end
	end
	if count == 0 then
		table.insert(failed, "noChecks")
	end
	table.sort(failed)
	local verdict = if #failed == 0 then "PASS" else "FAIL (" .. table.concat(failed, ", ") .. ")"
	table.insert(OUT, id .. " " .. verdict .. " | " .. values)
end

local function report(): string
	return table.concat(OUT, "\n")
end

-- The world's marks --------------------------------------------------------------------------------

local function pond(): Instance
	return workspace.Map.GlasshouseGarden.MillPond
end

local function dockAnchor(): Vector3
	return markPos(pond().Dock.Planks.StartPromptAnchor)
end

local function guessAnchor(): Vector3
	return markPos(workspace.Map.FestivalField.GuessStand.StandCart.CartNorthWest.GuessAnchor)
end

local function spotMark(index: number): Instance?
	for _, mark in CollectionService:GetTagged(Content.Tags.DuckSpot) do
		if mark:GetAttribute(Attr.SpotIndex) == index then
			return mark
		end
	end
	return nil
end

local function homePoint(): Vector3
	for _, mark in CollectionService:GetTagged(Content.Tags.DuckHome) do
		if mark:IsDescendantOf(workspace.Map) then
			return markPos(mark)
		end
	end
	error("no DuckHome mark under Workspace.Map")
end

-- The day's spots as published (DuckSpot1..Count).
local function daySpots(): { number }
	local spots = {}
	for i = 1, Balance.Ducks.Count do
		table.insert(spots, ReplicatedStorage:GetAttribute(Attr.DuckSpotPrefix .. i) or 0)
	end
	return spots
end

-- Stands beside point (along +X) so that the root is about distance studs from it, entering from
-- 14 studs out (a radius is acted on as it is entered); returns the measured distance.
local function standOff(point: Vector3, distance: number): number
	standAt(point + Vector3.new(14, 0, 0), 0.5)
	local character, root, humanoid = live()
	assert(character and root and humanoid, "no live character")
	local lift = humanoid.HipHeight + root.Size.Y / 2
	local dx = math.sqrt(math.max(distance * distance - lift * lift, 0))
	standAt(point + Vector3.new(dx, 0, 0), 0.9)
	return rootDistance(point)
end

-- The regatta --------------------------------------------------------------------------------------

local function laneAttr(k: number, suffix: string): any
	return pond():GetAttribute(Attr.LanePrefix .. k .. suffix)
end

local function myLane(): number
	for k = 1, Balance.Regatta.Lanes do
		if laneAttr(k, Attr.UserId) == me.UserId then
			return k
		end
	end
	return 0
end

local function fairTest(): BindableEvent?
	local fx = workspace:FindFirstChild("ClientFx")
	local games = if fx then fx:FindFirstChild("Games") else nil
	local event = if games then games:FindFirstChild("FairTest") else nil
	return if event and event:IsA("BindableEvent") then event else nil
end

local function bubbleOffers(gameId: string): boolean
	local gui = me.PlayerGui:FindFirstChild("ActionGui")
	local bubble = if gui then gui:FindFirstChild("Bubble") else nil
	return bubble ~= nil
		and bubble:GetAttribute(Attr.Mode) == "Game"
		and bubble:GetAttribute(Attr.GameId) == gameId
end

-- FairPlay's mode ends (FairTest "done": the result card goes, the pin and the camera are released).
local function fairPlayDone()
	local test = fairTest()
	if test then
		test:Fire("done")
	end
end

-- Starts a regatta round as a player does: on the dock, through FairPlay's own start once it
-- offers the game (FairTest "start": FairPlay never sends while a moment runs, so it never leaves
-- the round again), else Fair_Start(regatta, 0) directly. Returns whether the server took it, the
-- way it went, the send time, GO (RaceStartsAt, server time) and the lane.
local function startRegatta(): (boolean, string, number, number, number)
	fairPlayDone()
	waitFor(function(): boolean
		return pond():GetAttribute(Attr.RaceState) == "Idle"
	end, 20)
	task.wait(1)
	standAt(dockAnchor())
	local before = me:GetAttribute(Attr.FairRoundId) or 0
	local function taken(): boolean
		return me:GetAttribute(Attr.FairRound) == "regatta"
			and (me:GetAttribute(Attr.FairRoundId) or 0) > before
	end
	local test = fairTest()
	local how = "Fair_Start direct"
	local sentAt = now()
	local offered = test ~= nil
		and waitFor(function(): boolean
			return bubbleOffers("regatta")
		end, 4)
	if test and offered then
		how = "FairTest start"
		for _ = 1, 8 do
			sentAt = now()
			test:Fire("start")
			if waitFor(taken, 1.5) then
				break
			end
		end
	else
		Remotes.Fair_Start:FireServer(REGATTA, 0)
	end
	local ok = waitFor(taken, 4)
	waitFor(function(): boolean
		return (pond():GetAttribute(Attr.RaceStartsAt) or 0) > 0 and myLane() > 0
	end, 10)
	return ok, how, sentAt, pond():GetAttribute(Attr.RaceStartsAt) or 0, myLane()
end

-- Fair_Input(Stroke, 0) at GO + each time (seconds), each on the first frame after its time; with
-- stopOnFinish it stops once the lane shows its finish. Returns the send times after GO.
local function tapAt(go: number, times: { number }, stopOnFinish: boolean?): { number }
	local sends = {}
	local lane = myLane()
	for _, at in times do
		while now() < go + at do
			RunService.Heartbeat:Wait()
		end
		if stopOnFinish and lane > 0 and (laneAttr(lane, Attr.FinishDs) or 0) > 0 then
			break
		end
		table.insert(sends, now() - go)
		Remotes.Fair_Input:FireServer(STROKE, 0)
	end
	return sends
end

-- What FairRules says these sends earn: the finish on the race clock (nil: none), the kinds the
-- server counts (up to one tick after the finish, when the lane is done) and the strokes kept.
local function predict(sends: { number }): (number?, { [string]: number }, number)
	local function judge(limit: number): (number?, { [string]: number }, number)
		local kinds = { good = 0, splash = 0, rushed = 0, late = 0 }
		local strokes = {}
		local last: number? = nil
		for _, at in sends do
			if at > limit then
				break
			end
			if at >= 0 and at <= Balance.Regatta.RaceMaxSeconds then
				local quality, kind = FairRules.strokeQuality(if last then at - last else nil)
				last = at
				kinds[kind] += 1
				if quality > 0 then
					table.insert(strokes, { at = at, quality = quality })
				end
			end
		end
		return FairRules.finishTime(strokes, Balance.Regatta.CourseStuds), kinds, #strokes
	end
	local finish = judge(math.huge)
	return judge(if finish then finish + Balance.Fair.TickSeconds else math.huge)
end

local function kindsText(kinds: { [string]: number }): string
	return string.format(
		"good %d, splash %d, rushed %d, late %d",
		kinds.good or 0,
		kinds.splash or 0,
		kinds.rushed or 0,
		kinds.late or 0
	)
end

-- One race as a player paddles it, recorded in _G.D5Races. spec: id, times (seconds after GO),
-- stopOnFinish, leaveAt (Fair_Leave after GO), holdFor ("rejoin": a server chunk rejoins the
-- player; "close": a server chunk closes the fair), dnf (the result row must carry mark 0) and
-- resultWithin (seconds to wait for the row after the strokes).
local function runRace(spec: any): any
	local rec: any = { id = spec.id, sends = {}, racerSeen = {}, racerLanes = {}, notes = {} }
	table.insert(G.D5Races, rec)
	local ok, how, sentAt, go, lane = startRegatta()
	rec.taken, rec.how, rec.sentAt, rec.go, rec.lane = ok, how, sentAt, go, lane
	if not ok or go == 0 or lane == 0 then
		table.insert(rec.notes, "not started")
		rec.done = true
		return rec
	end
	rec.goAfter = go - sentAt
	for k = 1, Balance.Regatta.Lanes do
		rec.racerLanes[k] = laneAttr(k, Attr.Racer)
	end
	local watching = true
	task.spawn(function()
		while watching do
			for k = 1, Balance.Regatta.Lanes do
				if k ~= lane and rec.racerSeen[k] == nil then
					local ds = laneAttr(k, Attr.FinishDs) or 0
					if ds > 0 then
						rec.racerSeen[k] = { ds = ds, at = now() - go }
					end
				end
			end
			RunService.Heartbeat:Wait()
		end
	end)
	rec.sends = tapAt(go, spec.times, spec.stopOnFinish)
	if spec.leaveAt then
		while now() < go + spec.leaveAt do
			RunService.Heartbeat:Wait()
		end
		rec.leftAt = now() - go
		Remotes.Fair_Leave:FireServer()
	end
	if spec.holdFor == "rejoin" then
		rec.held = waitFor(function(): boolean
			return me:GetAttribute(Attr.FairRound) ~= "regatta"
		end, 60)
		rec.heldAt = now() - go
	elseif spec.holdFor == "close" then
		rec.held = waitFor(function(): boolean
			return ReplicatedStorage:GetAttribute(Attr.FairOpen) == false
		end, 60)
		rec.heldAt = now() - go
		rec.roundGone = waitFor(function(): boolean
			return (me:GetAttribute(Attr.FairRound) or "") == ""
		end, 3)
		rec.pondCleared = waitFor(function(): boolean
			return pond():GetAttribute(Attr.RaceState) == nil
		end, 3)
		rec.reopened = waitFor(function(): boolean
			return ReplicatedStorage:GetAttribute(Attr.FairOpen) == true
		end, 60)
	end
	local function wanted(entry: any): boolean
		return entry.a == REGATTA and (not spec.dnf or entry.b == 0)
	end
	waitFor(function(): boolean
		for _, entry in rowsOf(MSG.FairResult, go) do
			if wanted(entry) then
				return true
			end
		end
		return false
	end, spec.resultWithin or 20)
	for _, entry in rowsOf(MSG.FairResult, go) do
		if wanted(entry) then
			rec.row34 = entry
			break
		end
	end
	task.wait(0.5)
	rec.progress = laneAttr(lane, Attr.Progress)
	rec.finishDs = laneAttr(lane, Attr.FinishDs)
	rec.racersAtDone = {}
	for k = 1, Balance.Regatta.Lanes do
		rec.racersAtDone[k] = laneAttr(k, Attr.FinishDs)
	end
	watching = false
	waitFor(function(): boolean
		return pond():GetAttribute(Attr.RaceState) == "Idle"
	end, 20)
	fairPlayDone()
	rec.done = true
	return rec
end

local function raceById(id: string): any
	for _, rec in G.D5Races do
		if rec.id == id then
			return rec
		end
	end
	return nil
end

-- #64: walking into the Hub rigs, tapping them ------------------------------------------------------

local CLIMBING = Enum.HumanoidStateType.Climbing

local function hubPeople(): Instance
	return workspace.Map.Hub.People
end

-- Fern is the Hub rig with her GrowerIndex (FairFolk adopts it and walks it client-locally).
local function fernRig(): Model?
	local index = Content.FairFolkById.fern.growerIndex
	for _, rig in hubPeople():GetChildren() do
		if rig:IsA("Model") and rig:GetAttribute(Attr.GrowerIndex) == index then
			return rig
		end
	end
	return nil
end

-- A floor point 6 studs from the rig, at its feet's height, with a clear line to it.
local function approachPoint(rig: Model, rigRoot: BasePart, rigHumanoid: Humanoid?): Vector3?
	local exclude: { Instance } = { rig }
	local character = live()
	if character then
		table.insert(exclude, character)
	end
	local fx = workspace:FindFirstChild("ClientFx")
	if fx then
		table.insert(exclude, fx)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	local look = rigRoot.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(1, 0, 0)
	local right = Vector3.new(-flat.Z, 0, flat.X)
	local hip = if rigHumanoid then rigHumanoid.HipHeight else 2
	local feetY = rigRoot.Position.Y - hip - rigRoot.Size.Y / 2
	for _, direction in { flat, right, -right, -flat } do
		local blocked = workspace:Raycast(rigRoot.Position, direction * 6.5, params)
		local floor = workspace:Raycast(
			rigRoot.Position + direction * 6 + Vector3.new(0, 2, 0),
			Vector3.new(0, -9, 0),
			params
		)
		if blocked == nil and floor and math.abs(floor.Position.Y - feetY) <= 1.5 then
			return floor.Position
		end
	end
	return nil
end

-- Walks the own character into the rig for 2.5 s (chasing a walker) and watches its Humanoid:
-- true unless it climbed. The line says how close it got ("walked through" under 1 stud).
local function walkInto(rig: Model): (boolean, string)
	local rigRoot = rig:FindFirstChild("HumanoidRootPart")
	if not (rigRoot and rigRoot:IsA("BasePart")) then
		return false, rig.Name .. " has no root"
	end
	local start = approachPoint(rig, rigRoot, rig:FindFirstChildOfClass("Humanoid"))
	if start == nil then
		return true, rig.Name .. ": no open approach, not walked"
	end
	standAt(start, 0.4)
	local _, root, humanoid = live()
	assert(root and humanoid, "no live character")
	local climbed = false
	local seen: { [string]: boolean } = {}
	local connection = humanoid.StateChanged:Connect(function(_, new)
		seen[new.Name] = true
		if new == CLIMBING then
			climbed = true
		end
	end)
	local closest = math.huge
	local started = os.clock()
	while os.clock() - started < 2.5 do
		local target = rigRoot.Position
		humanoid:MoveTo(Vector3.new(target.X, root.Position.Y, target.Z))
		closest = math.min(
			closest,
			Vector3.new(root.Position.X - target.X, 0, root.Position.Z - target.Z).Magnitude
		)
		if humanoid:GetState() == CLIMBING then
			climbed = true
		end
		task.wait(0.1)
	end
	connection:Disconnect()
	humanoid:MoveTo(root.Position)
	local states = {}
	for name in seen do
		table.insert(states, name)
	end
	table.sort(states)
	return not climbed,
		string.format(
			"%s closest %.1f (%s), states %s",
			rig.Name,
			closest,
			if closest < 1 then "walked through" else "stopped short",
			if #states == 0 then "none" else table.concat(states, "/")
		)
end

-- A tap's ray as ActionBubble and FolkTalk cast it (Include, the rig only, Default group) from 8
-- studs in front of the rig at head height: true when it hits the rig.
local function tapHits(model: Model): (boolean, string)
	local target = model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart")
	if not (target and target:IsA("BasePart")) then
		return false, model.Name .. " has no torso"
	end
	local look = model:GetPivot().LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(1, 0, 0)
	local origin = target.Position + flat * 8 + Vector3.new(0, 1.5, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { model }
	local hit = workspace:Raycast(origin, (target.Position - origin).Unit * 20, params)
	local hits = hit ~= nil and hit.Instance:IsDescendantOf(model)
	return hits,
		model.Name .. " " .. (if hit
			then hit.Instance.Name .. " (" .. hit.Instance.CollisionGroup .. ")"
			else "missed")
end

-- One round of D26 from this client: walk into the four fairgoers and the host, tap the keeper and
-- Fern, and the groups as this client sees them (CollisionGroup replicates).
local function walkRound(): (boolean, string, boolean, string, boolean, string)
	local people = hubPeople()
	local walkOk, walkLines = true, {}
	for _, name in { "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4", "Host" } do
		local rig = people:FindFirstChild(name)
		if rig and rig:IsA("Model") then
			local ok, text = walkInto(rig)
			walkOk = walkOk and ok
			table.insert(walkLines, text)
		else
			walkOk = false
			table.insert(walkLines, name .. " missing")
		end
	end
	standAt(dockAnchor(), 0.3) -- out of the rigs
	local tapOk, tapLines = true, {}
	local targets: { { any } } = {
		{ "the keeper", people:FindFirstChild("Keeper") },
		{ "Fern", fernRig() },
	}
	for _, target in targets do
		local model = target[2]
		if model and model:IsA("Model") then
			local ok, text = tapHits(model)
			tapOk = tapOk and ok
			table.insert(tapLines, target[1] .. ": " .. text)
		else
			tapOk = false
			table.insert(tapLines, target[1] .. " is missing")
		end
	end
	local folk, chars = Content.CollisionGroups.FolkRigs, Content.CollisionGroups.Characters
	local rigParts, rigMiss, charParts, charMiss = 0, 0, 0, 0
	for _, part in people:GetDescendants() do
		if part:IsA("BasePart") then
			rigParts += 1
			if part.CollisionGroup ~= folk then
				rigMiss += 1
			end
		end
	end
	local character = live()
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				charParts += 1
				if part.CollisionGroup ~= chars then
					charMiss += 1
				end
			end
		end
	end
	local groupsOk = rigParts > 0 and rigMiss == 0 and charParts > 0 and charMiss == 0
	return walkOk,
		table.concat(walkLines, "; "),
		tapOk,
		table.concat(tapLines, "; "),
		groupsOk,
		string.format(
			"Hub.People %d parts, %d off FolkRigs; character %d parts, %d off Characters",
			rigParts,
			rigMiss,
			charParts,
			charMiss
		)
end

local function begin()
	table.clear(OUT)
end

local KIT = {
	Players = Players,
	ReplicatedStorage = ReplicatedStorage,
	ReplicatedFirst = ReplicatedFirst,
	RunService = RunService,
	CollectionService = CollectionService,
	me = me,
	Remotes = Remotes,
	Balance = Balance,
	Content = Content,
	FairRules = FairRules,
	Attr = Attr,
	MSG = MSG,
	REGATTA = REGATTA,
	STROKE = STROKE,
	G = G,
	now = now,
	live = live,
	waitFor = waitFor,
	rowsOf = rowsOf,
	rowText = rowText,
	rowsText = rowsText,
	rowIs = rowIs,
	canon = canon,
	attrs = attrs,
	markPos = markPos,
	standAt = standAt,
	rootDistance = rootDistance,
	check = check,
	report = report,
	pond = pond,
	dockAnchor = dockAnchor,
	guessAnchor = guessAnchor,
	spotMark = spotMark,
	homePoint = homePoint,
	daySpots = daySpots,
	standOff = standOff,
	laneAttr = laneAttr,
	myLane = myLane,
	fairTest = fairTest,
	bubbleOffers = bubbleOffers,
	fairPlayDone = fairPlayDone,
	startRegatta = startRegatta,
	tapAt = tapAt,
	predict = predict,
	kindsText = kindsText,
	runRace = runRace,
	raceById = raceById,
	hubPeople = hubPeople,
	fernRig = fernRig,
	walkInto = walkInto,
	tapHits = tapHits,
	walkRound = walkRound,
	begin = begin,
	ready = ready,
}
G.D5KitC = KIT
return string.format(
	"D5 client kit installed: %s, PatchIndex %s, FairOpen %s, FairTest %s",
	me.Name,
	tostring(me:GetAttribute(Attr.PatchIndex)),
	tostring(ReplicatedStorage:GetAttribute(Attr.FairOpen)),
	if fairTest() then "present" else "absent"
)
```

### The headers

Every drill block already starts with its header; they are shown here once for reading.

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 server header: the kit S0 installed in this play session's server, as locals.
local S = (_G :: any).D5KitS
assert(S ~= nil, "no D5 server kit in this play session: send S0 first")
S.begin()
local D5_SERVER = true
local Players, HttpService, ReplicatedStorage, RunService, ServerStorage =
	S.Players, S.HttpService, S.ReplicatedStorage, S.RunService, S.ServerStorage
local CollectionService, PhysicsService, H, P, TAG, Balance, Content, FairRules =
	S.CollectionService, S.PhysicsService, S.H, S.P, S.TAG, S.Balance, S.Content, S.FairRules
local Attr, MSG, G, GAME, SETTLE, POND, decode, fair, fairJson, canon =
	S.Attr, S.MSG, S.G, S.GAME, S.SETTLE, S.POND, S.decode, S.fair, S.fairJson, S.canon
local deepCopy, diffs, listed, stripLock, peek, session, saveNow, stored =
	S.deepCopy, S.diffs, S.listed, S.stripLock, S.peek, S.session, S.saveNow, S.stored
local waitResolved, rejoinReady, seasonNow, setClock, clockTo, freshSecond, result =
	S.waitResolved, S.rejoinReady, S.seasonNow, S.setClock, S.clockTo, S.freshSecond, S.result
local attrs, waitAttr, raceAttrs, areaOf, publishedSpots, spotRule, groupReport =
	S.attrs, S.waitAttr, S.raceAttrs, S.areaOf, S.publishedSpots, S.spotRule, S.groupReport
local check, report = S.check, S.report
```

```lua
assert(
	game.GameId == 10770294697 and game.PlaceId == 94361761899405,
	"wrong place: Heavyweight Harvest only"
)
-- D5 client header: the kit C0 installed in this play session's client, as locals.
local K = (_G :: any).D5KitC
assert(K ~= nil, "no D5 client kit in this play session: send S0, then C0 first")
K.begin()
assert(K.ready(), "the profile, the patch or the character is not ready")
local D5_CLIENT = true
local Players, ReplicatedStorage, ReplicatedFirst, RunService, CollectionService, me =
	K.Players, K.ReplicatedStorage, K.ReplicatedFirst, K.RunService, K.CollectionService, K.me
local Remotes, Balance, Content, FairRules, Attr, MSG, REGATTA, STROKE, G, now =
	K.Remotes, K.Balance, K.Content, K.FairRules, K.Attr, K.MSG, K.REGATTA, K.STROKE, K.G, K.now
local live, waitFor, rowsOf, rowText, rowsText, rowIs, canon, attrs, markPos =
	K.live, K.waitFor, K.rowsOf, K.rowText, K.rowsText, K.rowIs, K.canon, K.attrs, K.markPos
local standAt, rootDistance, check, report, pond, dockAnchor, guessAnchor =
	K.standAt, K.rootDistance, K.check, K.report, K.pond, K.dockAnchor, K.guessAnchor
local spotMark, homePoint, daySpots, standOff, laneAttr, myLane, fairTest =
	K.spotMark, K.homePoint, K.daySpots, K.standOff, K.laneAttr, K.myLane, K.fairTest
local bubbleOffers, fairPlayDone, startRegatta, tapAt, predict, kindsText, runRace =
	K.bubbleOffers, K.fairPlayDone, K.startRegatta, K.tapAt, K.predict, K.kindsText, K.runRace
local raceById, hubPeople, fernRig, walkInto, tapHits, walkRound =
	K.raceById, K.hubPeople, K.fernRig, K.walkInto, K.tapHits, K.walkRound
```

