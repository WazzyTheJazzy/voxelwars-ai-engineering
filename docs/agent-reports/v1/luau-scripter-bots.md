=== SCRIPTER REPORT ===
Cycle: voxelwars v1, build round 2 (bots feature)
Studio: 0024ab07-4008-44ca-a220-45f76f21806c (place "VoxelWars", placeId 102398406188704, universe 10773531246, Private)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-bots.md
Architecture: T-Interactive/games/voxelwars/architecture.md ("# VOXELWARS BOTS — Architecture Document", 748 lines, read in full)
Mode: E cross-cutting
Task: Build the whole bots feature per the Build Order (steps 1-10), including buglist #20 in the CombatService step.

Method: every Source was edited in a scratch copy of the hash-checked mirror, formatted with the vendored StyLua (voxelwars stylua.toml) and linted with the vendored Selene, then written to Studio through execute_luau. Every write chunk starts with `assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)`, checks the base Source's byte length and rolling hash before patching, and refuses to assign unless the result's length and hash equal the local file. A final sweep of all 40 Studio Sources (length + hash) matches the local files 40/40. Scratch copy: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\5533faa8-46e1-4297-966e-5fe7b5238e86\scratchpad\work (identical to Studio; the Game Master's mirror dump will reproduce it).

SCRIPTS CREATED:
- ServerScriptService.Server.Participant (ModuleScript, 291 lines) — Participant = Player | Bot; IsBot/IsPlayer/IsPresent, Character/Root/Head/Humanoid, DisplayName, Get/SetAttribute, FireClient (counts and skips bots), FromCharacter, FromInstance (Combat_Attack resolver: BotId + live registry + Character == model), All/AllCharacters, bot registry, FindByRef, OnRemoving/FireRemoving
- ServerScriptService.Server.Bots.Bot (ModuleScript, 180 lines) — Bot class: Player-shaped members, Identity Configuration as attribute store, LoadCharacter (template clone, BotId/IsBot attrs, [BOT] DisplayName, body/team colours, Workspace.VoxelBots, SetNetworkOwner(nil), walk animation), DestroyCharacter
- ServerScriptService.Server.Services.MatchEvents (ModuleScript, 51 lines) — server event bus (Connect/Fire/HasListeners), pcall per listener; only the harness listens
- ServerScriptService.Server.Services.BotService (ModuleScript, 282 lines) — rig template build (pcall, TemplateReady), Acquire/Release, FillCount (architecture rule incl. eviction and server cap), MinPlayersFor, SetCommand/SetOverrides, 5 Hz brain loop with per-tick network-owner re-assert and pcall ("[Bots] brain error"), BRAINS content table
- ServerScriptService.Server.Bots.BotNav (ModuleScript, 356 lines) — MoveTo with stuck jump/timeout, Stop, Face, FeetCell, StandPos, LineCells, GroundGap, BridgeStep (places through VoxelService.Request against the floor block's face), Travel, BreakTimed (BreakStart + delayed Break), PathTo (server-wide token bucket), CanSee, HeldItemOf
- ServerScriptService.Server.Bots.Commands (ModuleScript, 263 lines) — harness commands Idle, Auto, Approach, Attack, WalkTo, Bridge, Place, BreakBed, Buy, OpenChest, Shoot, Eat; CommandStatus running/done/failed:<reason>
- ServerScriptService.Server.Bots.Brains.Common (ModuleScript, 211 lines) — EquipBestWeapon, MaybeEat, IsEnemy, NearestEnemy, Fight (reaction delay + swing interval through CombatService.Attack), BreakBedStep (direct or open-the-shell-first via VoxelService.FirstBlocker); Duels brain
- ServerScriptService.Server.Bots.Brains.BedWars (ModuleScript, 250 lines) — Collect → Buy (wool via ShopService.Purchase) → Bridge (centre then enemy island) → Raid → Hunt; defends while at home
- ServerScriptService.Server.Bots.Brains.SkyWars (ModuleScript, 119 lines) — waits for cages, loots its island chest through Mode.OpenChest, bridges to centre with enough blocks, hunts/defends
- ServerScriptService.Server.Bots.Brains.TNTRun (ModuleScript, 83 lines) — never stands still; random solid non-pending cells on its layer
- ServerScriptService.Server.Bots.Brains.Spleef (ModuleScript, 101 lines) — digs under the opponent; follows down a layer only onto a floor
- ServerScriptService.Server.Bots.Brains.MurderMystery (ModuleScript, 198 lines) — murderer hunts with knife (PathTo), detective/bow holder shoots a visible knife holder after reaction, innocents flee or collect gold
- ServerStorage.VoxelTest.BotHarness (ModuleScript, 1343 lines) — Studio-only harness behind ServerStorage.VoxelTest.HarnessCall (BindableFunction): ping, start, script, place, shell, kill, report, check (C01-C19, Check_<id>, ChecksPassed/ChecksFailed), setFill, fillPolicy, stop, reset; asserts RunService:IsStudio() on every entry

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config (ModuleScript, 376 -> 466 lines) — Config.Bots table (all architecture rows plus ArriveDistance, PathWaypointReach, TNTRun.PickAttempts, MurderMystery.FleeDistance/GoldAwayDot, Harness.LobbyWaitSeconds); Modes.SkyWars.ChestRangeSlack = 2 [surgical]
- ReplicatedStorage.Shared.Net (ModuleScript, 75 -> 75 lines) — header: Combat_Attack (target: Player | bot character Model) [surgical]
- ServerScriptService.Server.Main (Script, 91 -> 118 lines) — requires BotService/Participant; ReleaseBot hook; bot OnDied (release outside a match); BotService.Init before QueueService.Init; Studio-only pcall'd harness Init [surgical]
- ServerScriptService.Server.Services.CharacterService (ModuleScript, 142 -> 168 lines) — Participant-typed; bot Spawn (LoadCharacter + synchronous setup), bot WalkSpeed, void loop over Participant.All with "void" cause, TakeDeathCause, OnRemoving [rewrite]
- ServerScriptService.Server.Services.InventoryService (ModuleScript, 315 -> 372 lines) — Participant keys/presence, Sync skips FireClient for bots but updates held item, Snapshot, CountKind, Select (handler body), SelectItem, SelectKind, OnRemoving [surgical]
- ServerScriptService.Server.Services.VoxelService (ModuleScript, 434 -> 508 lines) — VoxelService.Request(p, action, key, normal) -> (ok, reason) with the 13 reason strings; CanSee exported; FirstBlocker; occupancy over Participant.AllCharacters; Action events; remote handler keeps string/length/NaN checks; OnRemoving [rewrite of tail]
- ServerScriptService.Server.Services.CombatService (ModuleScript, 308 -> 369 lines) — Attack/Shoot/UseItem extracted with reasons; bot knockback applied server-side; Damage(source, itemId) + Damage event; GetKiller uses IsPresent; Shoot rejects non-finite aim (buglist #20); victims via Participant.FromCharacter/FromInstance; OnRemoving [rewrite]
- ServerScriptService.Server.Services.ShopService (ModuleScript, 202 -> 221 lines) — ShopService.Purchase(p, entryId) -> (ok, reason) (rate, state, noentry, range, rule, funds, full); Participant attrs/notices; Buy Action event; OnRemoving [surgical]
- ServerScriptService.Server.Services.MatchService (ModuleScript, 797 -> 935 lines) — Participant types; Start(mode, participants, opts) returns the match (Source, StartRealCount, BotCount, StartParticipants, Studio-only Data merge, [BOT] notice, MatchStarted); AddKill(killer, final, victim) gates lifetime Kills; End gates Wins on IsPlayer, not Quit and MinRealOpponentsForWin, records WinCounted, fires MatchEnded; LeaveMatch releases bots and ends a live match with no real player left; HandleDeath takes the death cause and fires Death; CountPlaying real only; GetMatchById, ListMatches; Init ReleaseBot + OnRemoving; titles/notices/scoreboards via Participant.FireClient [surgical, multi-hunk]
- ServerScriptService.Server.Services.QueueService (ModuleScript, 200 -> 273 lines) — Bots seat count + WaitingSince per queue, FillCount each update, fill notice to queued players, launch() acquires bots and puts players back if seats fall short, snapshot Queued/Min/Bots, LobbySnapshot event [surgical]
- ServerScriptService.Server.Modes.BedWars (ModuleScript, 529 -> 548 lines) — Participant attrs/names, AddKill victim, BedDestroyed event [surgical]
- ServerScriptService.Server.Modes.SkyWars (ModuleScript, 206 -> 255 lines) — Data.Chests records; Mode.OpenChest(match, p, index) with server range check (ChestRange + ChestRangeSlack), Opened before loot, ChestOpened event; prompt calls OpenChest [surgical]
- ServerScriptService.Server.Modes.Duels (ModuleScript, 130 -> 133 lines) — Participant.Humanoid/DisplayName/SetAttribute [surgical]
- ServerScriptService.Server.Modes.TNTRun (ModuleScript, 154 -> 157 lines) — Participant.Humanoid/DisplayName [surgical]
- ServerScriptService.Server.Modes.Spleef (ModuleScript, 92 -> 95 lines) — Participant types/DisplayName [surgical]
- ServerScriptService.Server.Modes.MurderMystery (ModuleScript, 437 -> 471 lines) — playerFromHit via Participant.FromCharacter, Studio-only ForcedRoles in Setup, GoldCollected event, OnShot damage source "shot", AddKill victim [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.Interact (ModuleScript, 246 -> 250 lines) — hoverTarget: a Player or a model carrying BotId; onPrimary fires Combat_Attack with it [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.Hud (ModuleScript, 646 -> 650 lines) — lobby card "Queue n/m (+N bots)  ·  Playing n" [surgical]

REMOTES: (unchanged set; 7 client->server handlers for the reviewer's hand audit, buglist #21)
- Block_Action (RemoteEvent, client->server, payload: action string, key string <= 40, normal Vector3 for Place) fired by StarterPlayer.StarterPlayerScripts.Controllers.Interact, handled by ServerScriptService.Server.Services.VoxelService (Init handler -> VoxelService.Request; rate window is the first check inside Request)
- Inventory_SelectSlot (RemoteEvent, client->server, payload: slot number) fired by StarterPlayer.StarterPlayerScripts.Controllers.Hotbar, handled by ServerScriptService.Server.Services.InventoryService (Init handler -> InventoryService.Select)
- Combat_Attack (RemoteEvent, client->server, payload: Player or bot character Model) fired by StarterPlayer.StarterPlayerScripts.Controllers.Interact, handled by ServerScriptService.Server.Services.CombatService (Init handler -> Participant.FromInstance -> CombatService.Attack; 12/s gate first inside attack())
- Combat_Shoot (RemoteEvent, client->server, payload: aim Vector3) fired by StarterPlayer.StarterPlayerScripts.Controllers.Interact, handled by ServerScriptService.Server.Services.CombatService (typeof check -> CombatService.Shoot; finite magnitude >= 0.5, per-item cooldown)
- Combat_UseItem (RemoteEvent, client->server, payload: none) fired by StarterPlayer.StarterPlayerScripts.Controllers.Interact, handled by ServerScriptService.Server.Services.CombatService (-> CombatService.UseItem; EatGap)
- Shop_Purchase (RemoteEvent, client->server, payload: entry id string) fired by StarterPlayer.StarterPlayerScripts.Controllers.Hud, handled by ServerScriptService.Server.Services.ShopService (type check -> ShopService.Purchase; PurchaseGap first)
- Queue_Request (RemoteEvent, client->server, payload: action word, mode id string <= 32) fired by StarterPlayer.StarterPlayerScripts.Controllers.Hud, handled by ServerScriptService.Server.Services.QueueService (QueueActionGap first)
- Inventory_Sync, Hud_Scoreboard, Hud_Title, Hud_Notice, Combat_Knockback, Lobby_Snapshot, Shop_Toggle (RemoteEvent, server->client) fired by the services through Participant.FireClient (bots skipped and counted), handled by the client controllers (unchanged)
- ServerStorage.VoxelTest.HarnessCall (BindableFunction, not a remote; Studio only, ServerStorage is invisible to clients) fired by: SERVER-ONLY (Game Master / MCP harness), handled by ServerStorage.VoxelTest.BotHarness

INTERFACE CONTRACT:
- Attributes: BotId (number) and IsBot (boolean) on each bot character Model, set by Bots.Bot, read by Participant.FromCharacter and Controllers.Interact (hover); bot TeamColor/Mode/Iron/Gold/Diamond/Emerald/Armor live on ServerStorage.VoxelBots.Bot_<Id> (Configuration), written and read only through Participant.Get/SetAttribute; HeldItem.Item (string) set by InventoryService, read by BotNav.HeldItemOf; Check_C01..C19 (boolean), ChecksPassed/ChecksFailed (number) on ServerStorage.VoxelTest, set by BotHarness
- Config keys: Balance lives in ReplicatedStorage.Shared.Config (this game's Balance module). New: Config.Bots.{Enabled=true, FillEnabled=true, FillInStudio=false, StudioQueueBots=0, FillAfterSeconds=15, FillTo={BedWars 4, SkyWars 4, Duels 2, TNTRun 4, Spleef 4, MurderMystery 5}, MaxBotsPerMatch=6, MaxBotsPerServer=16, EndWhenNoRealPlayers=true, KillsOnBotsCount=false, MinRealOpponentsForWin=1, NamePrefix="[BOT] ", Names (16), BodyColors, WalkAnimationId="rbxassetid://507777826", Seed=0, TickInterval=0.2, WalkSpeed=14, BridgeWalkSpeed=8, BridgeCenterTolerance=0.6, PlaceInterval=0.3, BreakSlackSeconds=0.05, ReactionSeconds=0.35, AttackRange=9, SwingInterval=0.6, EatBelowHealth=35, EatCooldown=5, AimSpreadDegrees=4, SightRange=60, DefendRadius=15, StuckSpeed=1.5, StuckSeconds=0.6, MoveTimeoutSeconds=4, ArriveDistance=2, PathAgentRadius=2, PathAgentHeight=5, PathRecomputeSeconds=1.5, PathRepathDistance=6, PathComputesPerSecond=6, PathWaypointReach=2.5, BedWars={WoolEntryId "wool", WoolIronCost 4, WoolPurchases 3, WoolTarget 48}, SkyWars={BridgeMinBlocks 12, IslandChestRadius 4}, TNTRun={WaypointRadiusCells 5, RepickSeconds 1.2, PickAttempts 12}, Spleef={BreaksPerSecond 3, ChaseDistance 9}, MurderMystery={FleeRadius 20, GoldSearchRadius 80, FleeDistance 12, GoldAwayDot 0.3}, Harness={LogLimit 200, ReportEntries 50, StartWaitSeconds 15, LobbyWaitSeconds 3}}; Config.Modes.SkyWars.ChestRangeSlack=2
- Authority: the server owns every bot (SetNetworkOwner(nil) at spawn and re-asserted each tick), every placement/break/swing/shot/purchase/chest outcome (bots call the same server functions the remotes reach), kill credit, win/kill stat gating, queue fill counts and eviction. The client sends only intent: a Player or a bot Model to swing at, which the server resolves through its own registry.

INSTANCES CREATED:
- ServerScriptService.Server.Bots (Folder) — bot modules
- ServerScriptService.Server.Bots.Brains (Folder) — per-mode brains
- ServerStorage.VoxelTest (Folder) — harness home (HarnessCall and check attributes are created at runtime in Studio only)
- Runtime only (never saved): Workspace.VoxelBots and ServerStorage.VoxelBots (Folders, BotService.Init), ServerStorage.VoxelBots.RigTemplate (R15 model built from a blank HumanoidDescription). The Edit tree after the cycle: Workspace = Baseplate, SpawnLocation (unchanged).

ASSETS USED:
- rbxassetid://507777826 — Roblox default R15 walk animation (Roblox-owned), Config.Bots.WalkAnimationId, played on bot humanoids. Content-lint did not flag it (no content/assets.json in this game). Set WalkAnimationId = "" to disable if the Game Master rejects it.

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged, SCHEMA_VERSION 1; bots never reach it)

FIXES APPLIED:
- N/A (feature build). Buglist #20 is folded in: CombatService.shoot rejects magnitude < 0.5, NaN and math.huge before .Unit (the reviewer's replacement logic).

BUILD STEPS:
1. Config — done (patched by hash-checked hunk; checked by Source text, never by an Edit-mode require).
2. Leaf modules — done: Bots folder, Bot, Participant, MatchEvents.
3. Service refactors — done: Character, Inventory, Voxel, Combat (+#20), Shop, Match. Regression gate PASS: play session booted with "[VoxelWars] Server ready with 6 modes"; all six modes started solo through Queue_Request:FireServer("Join", mode) from the Client datamodel (each in ~10.4 s), LeaveMatch returned the player to the lobby (Mode attribute nil, y=206 lobby); console clean apart from the pre-existing Studio DataStore "API access not allowed" lines. Play stopped, Edit confirmed.
4. Modes — done: BedWars, SkyWars (OpenChest), Duels, TNTRun, Spleef, MurderMystery (ForcedRoles, FromCharacter, GoldCollected).
5. Bot runtime — done: BotNav, Commands, Common, all five brains, BotService; Main wiring.
6. Harness — done: ServerStorage.VoxelTest.BotHarness + Main Studio require. ping {ok, templateReady true, activeBots 0, players 1}; C01 and C02 PASS; second six-mode boot check PASS.
7. Brains — done with harness checks (below). Three brain fixes came out of the checks: Spleef follows down a layer only onto a floor and steps into an existing hole; BotNav.FeetCell probe 0.4 -> 1 stud (Aiden's avatar HipHeight 2.64 left the feet 0.64 above the block, so the old probe read air); Sky Wars bot waits until landed before giving up on its chest; Murder Mystery innocents keep collecting gold that lies away from a visible knife.
8. QueueService fill + snapshot Bots — done; C16 PASS.
9. Client — done: Interact hover target, Hud "(+N bots)", Net header.
10. Hand-off — the 7 client->server handlers are listed under REMOTES for the hand audit (#21: remote-audit still reports handlers 0).

HARNESS CHECKS (final play session, plus one short session after the last Spleef fix):
- C01 PASS — "HarnessCall=true templateReady=true players=1 activeBots=0"
- C02 PASS — "ok attacks=6 melee hits dealt 18=6" (real Combat_Attack:FireServer(botModel) from the Client datamodel)
- C03 PASS — "deaths=1 winners=1 winCounted=false wins 0->0 kills 0->0"
- C04 PASS — "hits=6 deaths=1 winners=1 botKills=1"
- C05 PASS — "player void deaths by @1=1" (t=15 s). In one earlier run it needed 22 hits and passed only on a retry; a 20 s budget is tight.
- C06 PASS — "@3 void-killed @2"
- C07 PASS — "chestsOpened=1 slots=5 armor=nil promptEnabled=false" (t=6 s; failed once before the landed-before-giving-up fix)
- C08 PASS — "bed breaks rejected los=1 bedAlive=true"
- C09 PASS — "wool breaks ok=2 bedDestroyed=1 bedAlive=false bedsBroken=1" (action trail: Break Bed los, Break Wool ok x2, Break Bed ok)
- C10 PASS — "wool buys=3 places=34 bedsDestroyed=1" (~45-75 s of 240)
- C11 PASS — "player void deaths=1 deaths without killer=1 winners=1"
- C12 PASS — "snow breaks=3 player void deaths=1 winners=1" (seed 7, t=7 s; repeated with seed 11, t=8 s) after the Spleef fix
- C13 PASS — "@3 gold pickups=2"
- C14 PASS — "@2 ok shots=1 @1 killed by @2=1 headline=The murderer has been stopped! winCounted[player]=false"
- C15 PASS — "player killed by @1=1 @2 killed by @1=1 winners=1 headline=The murderer killed everyone!"
- C16 PASS — "queue Duels match with 1 bot=1 snapshot Bots=1 seen=true"; client saw "Queued 2/2 (+1 bots) countdown=4" and joined in 7.5 s; the [BOT] match-start notice reached the HUD
- C17 PASS — fillPolicy passed=9 failed=0 (all nine architecture cases)
- C18 PASS — "players=1 botPlayers=0 leaderstatsOnBots=0 skippedBotFires=192 [Bots] log lines=0"
- C19 PASS — "activeBots=0 workspaceBots=0 serverStorage=[RigTemplate] harnessArenasLeft=0"
- Final session attribute: ChecksPassed=18, ChecksFailed=1 (C12, before the Spleef fix); the follow-up session passed C12 twice plus C18 and C19. Every check has passed on the final code, but not all 19 in one session; computer-player's walkthrough run is the one-session proof.
- Final boot check: "[VoxelWars] Server ready with 6 modes", all six modes started and left through the queue remote, no script errors, no "[Bots]" lines. Play stopped; get_studio_state = Edit.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (hash-gated writes; final 40/40 length+hash sweep equals the local StyLua/Selene-clean files)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1) (remote-audit sees 0 handlers on Net.Get receivers, #21, so this is by hand: table under REMOTES)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (the game sells nothing)
- [x] Every handler: rate gate, typeof, range, existence, state (E5, R3); bots pass through the same gates
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1 (StatsService unchanged; bots never reach OnStat)
- [x] No magic numbers outside Config for tunables; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved with execute_luau tree sweeps (Bots, Brains, VoxelTest; Workspace still Baseplate + SpawnLocation)
- [x] get_console_output clean (only the pre-existing Studio DataStore access lines)
- [x] Scratch Foreman mirror-gate on the 40 local files: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (version 1), selene 0, stylua 0 — PASSED. The real mirror must be re-dumped by the Game Master (40 scripts now; 13 new).

ISSUES:
#1 [MEDIUM]: Studio client stops receiving remote events after long background sessions
Location: Studio client (RenderStepped 0/s, Heartbeat 60/s) during the long check session
Expected: Lobby_Snapshot and Hud_Scoreboard reach the client.   Actual: "Remote event invocation queue exhausted" warnings for Hud_Scoreboard and Lobby_Snapshot, and a Refresh got no snapshot within 5 s; a fresh play session worked at once (C16 passed in 7.5 s).
Impact: test transport only; a long harness session can make client-side steps (queue join, attack through the remote) look broken.
Fix: Game Master / computer-player — run client-dependent steps (C02, C16) early in a session or restart play; check RenderStepped > 0 first (luau-notes gotcha).

#2 [LOW]: harness start result not captured in one C08/C09 attempt
Location: ServerStorage.VoxelTest.BotHarness handlers.start (my test script ignored its return value)
Expected: C08/C09 pass first time.   Actual: one run after an auto Sky Wars match failed both; the rerun with captured start output passed both.
Impact: none on the game; a walkthrough step should stop when start returns ok=false (the architecture's abort rule already says so).
Fix: computer-player — read start's ok before the next step.

#3 [LOW]: SkyWars playerEdge hint deviates from the architecture text on purpose
Location: BotHarness buildHints (SkyWars)
Expected (doc): 2 cells out along the outward radial.   Actual: 2 cells out on the perpendicular side away from the island's chest and tree, because the radial cell holds the chest (the player would stand inside it).
Impact: none; C05 passes from this edge.
Fix: architect — accept or restate the hint.

#4 [LOW]: Script Analysis under --!strict still unseen (#22 carried)
Location: all 40 scripts, notably the Player | Bot union (Participant casts)
Expected: zero analysis warnings.   Actual: unknown; no analyzer available. Runtime is verified by the play sessions.
Fix: luau-reviewer / Game Master — open Script Analysis when a UI session is available.

WAITING ON AIDEN:
- None (no new gates; existing questionnaire id 1 and studio_ui two-player id 3 stay open unchanged)

TOTAL: 40 scripts, 11261 lines (13 new: 3728 lines)
READY FOR REVIEW

=== FIX ROUND 1 (luau-reviewer-bots.md: #23, #24) ===
Method unchanged: scratch edits, StyLua --check clean, Selene 0/0/0, Studio writes gated by GameId/PlaceId assert plus base and result length+hash.

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.MatchService (ModuleScript, 935 -> 940 lines) — #23: the reviewer's local endIfNoRealPlayers(match) (Bots.EndWhenNoRealPlayers, not harness, State Playing, no real player InMatch → End({}, "Everyone left.")) is placed above allocateSlot. It is called from LeaveMatch (replacing the inline block) and after Start's final CheckWin. [surgical] Studio 26669 bytes, hash 131983755 = local.
- ServerScriptService.Server.Services.BotService (ModuleScript, 282 -> 293 lines) — #24: tickBot releases a bot that has been outside every match for Config.Bots.OrphanReleaseSeconds (Brain.UnmatchedSince), and clears the timer when the bot is in a match. [surgical] Studio 8954 bytes, hash 621164778 = local.
- ReplicatedStorage.Shared.Config (ModuleScript, 466 -> 467 lines) — new row Bots.OrphanReleaseSeconds = 10. [surgical] Studio 11946 bytes, hash 746429606 = local.

VERIFICATION (#23):
- Setup: StudioQueueBots was set to 3 for the test only and restored to 0 afterwards; the restore is hash-checked against the committed-clean local file.
- Client: Queue_Request Join BedWars. The match was assigned at 10.4 s (3 bots promised in the queue snapshot). LeaveMatch was fired the same frame the player's Mode attribute appeared, which is during "Loading map...".
- Server trace (background sampler of harness ping and Workspace.Arenas):
  - t=0.0: bots=0, no arena
  - t=10.7: bots=3, arena Arena0_BedWars
  - t=16.7: bots=0, no arena
- The arena closed exactly EndScreenTime (6 s) after it appeared, so Match:End ran as soon as the match reached Playing; all 3 bots were released.
  - Before the fix it would have run bot-only to the 20-minute timeout, because 3 bots on 2 teams do not satisfy CheckWin.
  - The "Everyone left." title itself goes only to InMatch players, so it was not observable after the player left. The End call is proven by the close timing.
- After the trace, harness ping returned ok, templateReady true, activeBots 0, players 1.
- An earlier run of the same scenario also ended with bots=0 and arenas=0 by the time sampling began.
VERIFICATION (#24): static only. No normal path produces an unmatched bot: harness start sets playerMatch before the first yield, and every exit releases. The orphan path was not exercised in Studio.
BOOT: "[BotHarness] ready (Studio only)" and "[VoxelWars] Server ready with 6 modes". The console showed only the pre-existing Studio DataStore access lines and no new errors. Play stopped; get_studio_state = Edit.
TOTAL: 40 scripts, 11277 lines
READY FOR REVIEW
