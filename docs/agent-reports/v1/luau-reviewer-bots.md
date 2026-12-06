=== REVIEW REPORT ===
Cycle: voxelwars v1, bots feature review
Studio: 0024ab07-4008-44ca-a220-45f76f21806c (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-bots.md
Architecture: T-Interactive/games/voxelwars/architecture.md ("# VOXELWARS BOTS — Architecture Document")
Task: full review of the bots feature (13 new scripts, 18 modified) against the bots architecture and the r1/r2 guarantees; hand audit of the 7 client-to-server handlers.
Scope: MEDIUM. I diffed all 18 modified scripts against the reviewed r2 commit (fd2a9e3..b4ceee1) and read every changed hunk. I read in full: Participant, Bot, BotService, MatchEvents, BotNav, CombatService, and the BotHarness guard and entry path (lines 85-100 and 1290-1343). For the brains and Commands I grepped every call that changes state and read each call site. 41 integration points checked.
Out of scope: brain tactics quality (play feel, computer-player); harness check logic beyond its guards and the state it writes; visuals.
Completeness: every changed hunk and every new security-relevant module read to its end. Brains and Commands were read at every server-call site, not line by line; that is deliberate (they hold no authority, see below). The mirror manifest is complete (40/40). Studio is spot-confirmed identical (script_read of Participant, all 291 lines).
Play session: none (get_studio_state: Edit only). The scripter's harness runs (C01-C19) are taken as reported, not re-run.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit is still blind to this codebase (handlers 0, callers 14). The pattern is unchanged from r2: every handler is wired as `Net.Get("X").OnServerEvent`, and remote-audit.mjs:13 does not accept a call expression as the receiver. R1, R2 and R3 checked nothing again. Issue #21 stays open. The 7 handlers are audited by hand below.

Hand audit of the 7 client->server handlers (new code):

| Remote | Entry | Rate limit (first check) | Type check | Existence / range / authority | State gate | Client sends |
|---|---|---|---|---|---|---|
| Block_Action | VoxelService.luau:482-499 → Request (433-474) | rateLimited 14/s, first inside Request | action and key strings, key ≤ 40, Place normal is a non-NaN Vector3 | unchanged from r2: key exists in this arena, reach, CanSee, bounds, occupancy (now covers bot characters too), inventory Take | match Playing, alive | a key and a normal |
| Inventory_SelectSlot | InventoryService Init → Select | none needed (O(1); held rebuild coalesced) | number, not NaN, floored | Select rejects NaN, <1, >9 and inf | none needed | an index |
| Combat_Attack | CombatService.luau:344-350 → Participant.FromInstance → Attack | 12/s keyed by the attacker, first check in attack() | must be an Instance; a Player or a Model | see the FromInstance verdict below | sameMatchPlaying (same match, both alive, Playing); canDamage; reach 15; hasClearSwing; invulnerability | a Player or a bot Model |
| Combat_Shoot | 351-356 → Shoot | per-item cooldown | Vector3; then length ≥ 0.5, not NaN, not inf (#20 fixed, line 238) | server head origin, 300 studs, victim resolved by FromCharacter from the server raycast | Playing, alive, Gun held | a direction |
| Combat_UseItem | 357-359 → UseItem | 0.8 s gap after a success | none | food held, taken from the server inventory | Playing, alive | nothing |
| Shop_Purchase | ShopService Init → Purchase | 0.12 s, first check | string | catalog id, kiosk range, CanBuy, server balance, CanFit before the charge | Playing, alive | a catalog id |
| Queue_Request | QueueService.luau (unchanged handler) | 0.25 s, first check | literals; modeId string ≤ 32 | modeById lookup | Join refuses a player already in a match | an action word and a mode id |

Combat_Attack target resolution (asked): safe. Participant.FromInstance (Participant.luau:193-204) accepts only:
- a Player whose Parent is Players; or
- a Model whose server-set `BotId` attribute names a registered bot that is IsPresent (registered, Active, not Releasing) and whose current `Character` is exactly that Model (FromCharacter, 168-185).

Each case the coordinator named:
- An arbitrary Model: no server-set BotId, so it resolves to nil. Client-set attributes never replicate.
- A real player's character Model: resolves to that Player, which is legitimate.
- A non-bot: same as an arbitrary Model.
- A bot that is being released, or a stale corpse model: IsPresent and the `Character ==` check fail.
- A bot in another match: resolves, but `sameMatchPlaying` rejects it ("state").
- Itself: resolves to the attacker, and `canDamage` returns false (`attacker == victim`, line 66).

A failed resolve returns before the 12/s gate, but it costs only O(1) type checks and one attribute read.

PRIOR-ROUND GUARANTEES (no regression):
- #20 FIXED: CombatService.luau:236-240 rejects < 0.5, NaN and math.huge before `.Unit`.
- Rate limits: every remote gate is intact and keyed per participant. Bots pass through the same gates, because they call Request, Attack, Shoot, UseItem, Purchase and OpenChest.
- departed/Quit:
  - InventoryService keeps the weak-keyed `departed` table and the deferred drop of the inventory entry. Bot tables are now keys too, and they are collected after release.
  - LeaveMatch keeps `leavingGame` (true from PlayerRemoving and from bot release). Quit is unchanged.
  - Lobby return now uses `Participant.IsPresent`; bots go to `ReleaseBot` instead (MatchService.luau:762-770).
- Match-loop pcalls: the Tick and runTimeout pcalls are unchanged. BotService has its own brain loop with a per-bot pcall ("[Bots] brain error"), so a brain error clears that bot's Command and never stops the loop.
- StatsService: unchanged (not in the diff), and still keyed on Players.PlayerRemoving only. The only OnStat call sites are Match.AddKill and Match.End:
  - Kills are counted only when the killer IsPlayer and the victim is a real player (KillsOnBotsCount=false).
  - Wins are counted only when the winner IsPlayer, did not quit, and faced at least MinRealOpponentsForWin=1 real player from StartParticipants (MatchService.luau:478-499).
  - Bots never get leaderstats and never enter Players, so the Roblox player list and leaderboards cannot show them.
  - The harness C18 evidence agrees (leaderstatsOnBots=0).

SERVER AUTHORITY:
- Bots never mutate game state directly. A grep of Bots/** for Give, Take, SetAttribute on participants, Health, TakeDamage, SetBlock/Remove, PivotTo, position or velocity writes finds only:
  - BotNav.Face, which rotates the root in place;
  - the server's own read of velocity;
  - Bot.luau, which sets BotId and IsBot on the character it creates.
- Every action goes through VoxelService.Request, CombatService.Attack/Shoot/UseItem, ShopService.Purchase, Mode.OpenChest, or InventoryService.Select*. These are the same functions the remotes reach, with the same rate limits.
- Network ownership: `SetNetworkOwner(nil)` at spawn (Bot.luau, pcall'd), and re-asserted every brain tick (BotService.luau:215-217). Knockback on a bot is applied by the server (CombatService.luau:141-151).
- No new client trust:
  - The only client change is the hover target (a Player, or a Model carrying BotId), and it is resolved on the server as described above.
  - Hud shows the server's `Bots` count.
- Hidden information:
  - The Murder Mystery brain reads only the bot's own role. It uses others' roles only to exclude a fellow murderer.
  - The detective bot shoots at a visible held knife (HeldItemOf, a world part every client sees).
  - Bots therefore cheat no more than a player could.

PARTICIPANT UNION (--!strict) and remaining Player assumptions: a full-tree grep for `Parent == Players`, `FireClient(`, `UserId`, `LoadCharacter`, `GetPlayers()`, `.DisplayName`, `Get/SetAttribute` finds only these sites outside Participant and Bot, and each is reached by real players only:
- LobbyService (SendToLobby and the lobby scoreboard), reached only for `not IsBot`, by MatchService.luau:768.
- QueueService (queues hold Players only; bots are a seat count).
- StatsService.
- The ShopService kiosk prompt (Triggered gives a Player; bots call Purchase directly).
- CharacterService's CharacterAdded wiring (players only; bots get setupCharacter synchronously in Spawn).

Every match-side path goes through Participant: titles, notices, scoreboards, inventory sync, knockback, attributes, DisplayName, void loop, occupancy, kill feed and name tags. Bot.UserId=0 and the bot having no Parent mean a missed call site fails safe. Whether Script Analysis is clean under strict is still unverified (#22).

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 3)

#23 [MEDIUM]: A match whose last real player leaves during Loading or Spawning keeps running with only bots
Location: ServerScriptService.Server.Services.MatchService:708-710 (Start tail) and 744-761 (LeaveMatch)   (mirror: ServerScriptService/Server/Services/MatchService.luau:709)
Expected (architecture, MatchService change 3): "a live match with no real player left ends."
Actual: the EndWhenNoRealPlayers check runs only inside LeaveMatch and only when `match.State == "Playing"`. If the only real player quits, presses LEAVE GAME, or leaves the game while the map builds ("Loading"; BedWars and Sky Wars yield in Fill for seconds) or while participants spawn ("Spawning"), LeaveMatch skips the check. Start then sets Playing and calls only CheckWin. With bots on two or more teams (Bed Wars 1+3, Sky Wars 1+3, TNT Run, Spleef, Murder Mystery), CheckWin does not end the match.
Impact: a bot-only match runs to its timeout (up to 20 min for Bed Wars). It holds up to 6 of the server's 16 bot seats, an arena slot, and brain CPU for nobody. While held, those seats are subtracted from FillCount's `free`, so other lone players may get no bot fill, which breaks the feature's "a match always starts" promise.
Fix: luau-scripter — factor the check into one local function and call it from LeaveMatch and at the end of Start.
Current code (LeaveMatch, lines 744-761):
```lua
	-- A live match with no real player left ends instead of running for bots.
	if
		Config.Bots.EndWhenNoRealPlayers
		and match.Source ~= "harness"
		and match.State == "Playing"
	then
		local realLeft = false
		for _, p in match.Players do
			local state = match.PlayerStates[p]
			if Participant.IsPlayer(p) and state and state.InMatch then
				realLeft = true
				break
			end
		end
		if not realLeft then
			match:End({}, "Everyone left.")
		end
	end
```
Replacement code (LeaveMatch):
```lua
	-- A live match with no real player left ends instead of running for bots.
	endIfNoRealPlayers(match)
```
Current code (Start tail, lines 707-710):
```lua
	MatchEvents.Fire("MatchStarted", { match = match })
	-- Anyone who left while the map loaded
	match:CheckWin()
	return match
```
Replacement code (Start tail):
```lua
	MatchEvents.Fire("MatchStarted", { match = match })
	-- Anyone who left while the map loaded
	match:CheckWin()
	endIfNoRealPlayers(match)
	return match
```
New helper (paste directly above `local function allocateSlot(): number`, line 547):
```lua
-- A live (non-harness) match with no real player still in it ends at once,
-- so bots never play on for nobody. Safe to call in any state.
local function endIfNoRealPlayers(match: Match)
	if
		not Config.Bots.EndWhenNoRealPlayers
		or match.Source == "harness"
		or match.State ~= "Playing"
	then
		return
	end
	for _, p in match.Players do
		local state = match.PlayerStates[p]
		if Participant.IsPlayer(p) and state and state.InMatch then
			return
		end
	end
	match:End({}, "Everyone left.")
end
```
Verification: in Studio with `Bots.StudioQueueBots = 3`, join the Bed Wars queue and press LEAVE GAME during "Loading map...". Within one second of the match reaching Playing, the arena must end ("Everyone left.") and BotService.ActiveCount() must return to 0 after EndScreenTime.

#24 [LOW]: No safety net releases a bot that ends up outside every match
Location: ServerScriptService.Server.Services.BotService:195-206 (tickBot)   (mirror: ServerScriptService/Server/Services/BotService.luau:199)
Expected: every acquired bot is released.
Actual: every normal path releases correctly: Close → LeaveMatch → ReleaseBot, elimination, death outside a match, a build failure, and the launch shortfall. But a bot is never released if MatchService.Start (task.spawned) throws before Close can run, or if a future code path drops the match. tickBot just returns when there is no match, so such a bot holds a server seat for the server's lifetime.
Impact: none on any path I found; this is defence in depth for the 16-seat cap.
Fix: luau-scripter — release a bot that has had no match for 10 s (add `Config.Bots.OrphanReleaseSeconds = 10`):
```lua
local function tickBot(bot: Bot, now: number, dt: number)
	if bot.Busy or bot.Releasing then
		return
	end
	local match = MatchService.GetMatch(bot)
	if not match then
		-- Outside every match a bot has no purpose: release it after a grace period.
		local since = bot.Brain.UnmatchedSince or now
		bot.Brain.UnmatchedSince = since
		if now - since >= BOTS.OrphanReleaseSeconds then
			BotService.Release(bot)
		end
		return
	end
	bot.Brain.UnmatchedSince = nil
	if match.State ~= "Playing" or not match:IsAlive(bot) then
		return
	end
	-- (rest of tickBot unchanged from `local root = Participant.Root(bot)`)
```
Check the harness's `start` first: it acquires bots and task.spawns Start in the same step, so playerMatch is set before the first yield and the grace period never triggers there.

#21 [LOW, carried]: remote-audit blind to Net.Get-wired handlers (Game Master, pipeline). Unchanged; see r2 for the regex fix.

#22 [LOW, carried]: Script Analysis under --!strict not yet seen. It now covers 40 scripts. The Participant union (`Player | Bot`) leans on `any` at its boundaries. `FromInstance` returns a refined Instance as `Participant?`, which may raise an editor warning. No runtime effect.

KID SAFETY:
- Paid grants: no purchases in place (no MarketplaceService; the bots feature sells nothing)
- ProcessReceipt count: 0, no products sold
- PolicyService: not applicable, no paid random or trading
- Free text between players: none; no TextBox. Bot names are server constants from Config.Bots.Names.
- Client-supplied amount/reward/position/outcome: none; every handler takes intent or an index, and Combat_Attack's Model target is resolved through the server registry (above)
- Honest [BOT] labelling (asked): satisfied everywhere a bot appears, and no real user is impersonated.
  - Where the label shows:
    - the Humanoid DisplayName "[BOT] <Name>";
    - the server-built NameTag and the kill feed (both via Participant.DisplayName);
    - the Duels scoreboard;
    - the lobby card "(+N bots)";
    - the queue notice "Filling with N [BOT] players…";
    - the match-start notice "N [BOT] players joined this match. Kills on bots and wins with no real opponent are not saved."
  - Impersonation safeguards:
    - Names come from 16 fixed common words, with a numeric suffix on collision.
    - Bots use a blank HumanoidDescription and are not Player instances.
    - Bots are never listed in Players or leaderstats, and never use a real UserId (0).

VERIFIED CORRECT:
- Security: the 7-handler table and the FromInstance verdict above. Mode.OpenChest checks range on the server (ChestRange + 2) and sets Opened before looting, so a double-open in one frame is blocked. The Murder Mystery pickup range check applies to bots via FromCharacter. Studio-only data (ForcedRoles) is merged only under Config.IsStudio (MatchService Start) and read only in MM Setup.
- Data: StatsService is untouched. OnStat is reached only through the two gated sites. Studio keeps the separate store. No bot code touches DataStoreService.
- Memory and lifecycle:
  - Release (BotService.luau:117-131) is idempotent. It leaves the match (`leavingGame`) and fires every OnRemoving listener for the bot: Combat, Inventory, Voxel, Shop, Character, Match. Then it destroys the character and the Identity Configuration and unregisters the bot.
  - Bot characters are destroyed on respawn (LoadCharacter calls DestroyCharacter first). The Died and Running connections die with the humanoid.
  - Pathfinding is budgeted server-wide (6 computes/s token bucket) and runs in task.spawn, with one pending compute per bot.
  - BreakTimed's delay re-checks IsPresent.
  - Acquire is capped by MaxBotsPerServer. FillCount clamps by MaxBotsPerMatch, by MaxPlayers − real (eviction) and by free seats.
  - Every bot exit releases: Close releases match bots; a bot killed outside a match is released (Main OnDied); a launch shortfall releases what it acquired and requeues the players.
  - Gap: #23.
- Queue fill/eviction (QueueService update and launch):
  - With real == 0 the queue resets Bots and WaitingSince.
  - A fill notice fires only when the count goes up.
  - A second real joiner lowers q.Bots on the next update: Duels 1+1 bot becomes 2+0.
  - The countdown uses real + bots against MinPlayersFor.
  - If launch gets fewer seats than the minimum, it puts everyone back and the countdown restarts. A partial bot acquire still starts the match when the minimum is met.
  - Per-queue promises are not reserved across queues; the shortfall path absorbs that.
- Performance:
  - Brain loop at 5 Hz over at most 16 bots, with a per-bot pcall.
  - The void loop now walks players plus bots at 5 Hz.
  - MatchEvents.Fire returns at once with no listeners. Live servers never load the harness, so the only per-action cost is one small payload table.
- Harness inert on live servers (asked), with three independent guards:
  1. Main requires it only `if Config.IsStudio`, inside a pcall.
  2. Init and every Invoke run `assert(RunService:IsStudio())`.
  3. It lives in ServerStorage, which never replicates. HarnessCall is a BindableFunction (server-to-server only), so no client can reach it.
  The override hooks it uses (BotService.SetOverrides, Start opts.Data) are server-only module APIs, and opts.Data is also IsStudio-gated.
  Ship verdict: it may ship as is. It is inert and invisible to clients, and it is the regression suite for every future bots change. Unlike AgentHelpers, it is architecture-specified and not a staging blocker. If the Game Master prefers a smaller live tree, moving `ServerStorage.VoxelTest` out before staging is also safe, because Main tolerates its absence.
- Conventions: all 40 scripts are --!strict on line 1 (Game Master confirmed in Studio). Tuning lives in Config.Bots. Instances are named (VoxelBots, RigTemplate, Bot_<n>, BotWalk). task.* only.
- Not confirmed (static read only):
  - (a) Two real clients seeing each other's knockback and hover. Real-joiner eviction of a queued bot under live timing. Both remain on Aiden's waiting item, as the architecture says.
  - (b) C05's tight 20 s budget (it passed only on retry once) is a harness-timing note, not a game defect.
  - (c) The walk animation rbxassetid://507777826 is a Roblox-owned default asset. Confirm the bots animate in the computer-player run; if not, set WalkAnimationId = "".
  - (d) The one-session C01-C19 proof is still owed to computer-player.

WAITING ON AIDEN:
- questionnaire: unchanged from round 1 (PvP violence declaration, label may be Mild). The bots add no new questionnaire descriptor: no monetization, no free text, honestly labelled AI opponents.

FIX ORDER: #23 (MatchService, one helper and two call sites), then #24 when BotService is next touched; #21 and #22 per r2.

VERDICT: NEEDS FIXES

=== R2 (bots fix round 1) ===
Source: on-disk mirror only, as asked (Studio not called; a play session was running in parallel). The diff is `git diff HEAD~1` (1234fe7): Config, BotService, MatchService.
Scripter evidence: FIX ROUND 1 section of reports/v1/luau-scripter-bots.md.
Foreman: MIRROR GATE PASSED, 0 findings. remote-audit is still blind (#21). The 7 client-to-server handlers were not touched by this diff, so the hand audit above still stands.

- #23 FIXED.
  - MatchService.luau:547-564 adds the local `endIfNoRealPlayers(match)` exactly as specified. It does nothing when EndWhenNoRealPlayers is off, for harness matches, and when the state is not Playing. Otherwise it ends the match with `End({}, "Everyone left.")` when no IsPlayer participant is still InMatch.
  - It is called after Start's final `CheckWin` (line 729). If CheckWin already ended the match, the state is no longer Playing and the call does nothing.
  - It also replaces the inline block in LeaveMatch, with the same semantics.
  - Play evidence:
    - Bed Wars with 3 bots, LeaveMatch during "Loading map…".
    - The arena appeared at t=10.7 s and was gone at t=16.7 s, which is EndScreenTime after Playing. activeBots went back to 0.
- #24 FIXED.
  - BotService tickBot (lines 199-212) starts `Brain.UnmatchedSince` when a bot has no match. After `Config.Bots.OrphanReleaseSeconds` (10, a new Config row at line 388) it calls the idempotent Release. The timer clears whenever the bot is in a match.
  - Release runs while the loop walks a freshly built ActiveBots list, so changing the registry mid-loop is safe.
  - The existing Busy and Releasing guard runs first, so a bot partway through a timed break is released one tick after its break finishes.
  - Harness `start` sets playerMatch before its first yield, so the grace period never triggers there.
  - Not exercised at runtime; that is expected, because no normal path produces an unmatched bot.
- Regressions: none found.
  - Only the three hunks changed.
  - No handler, rate limit, departed/Quit, stats gate, pcall or authority path was touched.
  - The only behaviour change is that a bot-only live match now ends instead of running on, which is the intent.

ISSUES (R2): 2 open (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)
- #21 [LOW, carried]: remote-audit blind to Net.Get-wired handlers (Game Master, pipeline).
- #22 [LOW, carried]: strict Script Analysis output not yet seen (40 scripts).

KID SAFETY (R2): unchanged from above; all five checks clean, and the [BOT] labelling is unchanged.

WAITING ON AIDEN:
- questionnaire: unchanged (PvP violence declaration).

FIX ORDER: n/a for this feature; #21 and #22 per r2.

VERDICT: PASS
