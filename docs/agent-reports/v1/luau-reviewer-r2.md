=== REVIEW REPORT ===
Cycle: voxelwars v1 (one-shot game), re-review after fix round 1
Studio: 0024ab07-4008-44ca-a220-45f76f21806c (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-r2.md
Architecture: inline (the building session's summary in reports/v1/luau-reviewer.md; no architecture.md)
Task: verify issues #1-#19 against the rewritten code, review everything the rewrite touched, and hand-audit the 7 client-to-server handlers that remote-audit could not see.
Scope: FULL re-read of the changed code. I read in full every script the fixes touched: Config, Net, all 9 services, Main, BedWars, MurderMystery, SkyWars build/loot, the client Interact shot path, Hotbar select and Hud placeholder (about 4,900 of 6,849 lines). Items, Blocks, Grid, Kit, UI and the Duels/TNT Run/Spleef bodies were only formatted and had tuning moved, so I read the parts that read Config and the rule hooks. 34 integration points checked: 14 remote names on both sides, every mode hook, every PlayerRemoving handler, Config keys used by each mode. Out of scope: visuals.
Completeness: every in-scope script read to its last line; mirror manifest complete (27/27, at 2026-10-28T20:29:16Z); Studio spot-confirmed identical (script_read of CombatService, all 308 lines)
Play session: none (Edit only); the Game Master's solo boot check is taken as reported, not re-run

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Remote-audit was blind to this codebase in both runs. Its server-handler regex (pipeline/lib/gates/remote-audit.mjs:13, `RE_SERVER_EVENT`) only accepts a receiver made of `[\w.\[\]"']` characters before `.OnServerEvent`.
- Every live handler is wired through a call expression, `Net.Get("Combat_Attack").OnServerEvent:Connect(...)`. The `(` `)` around the remote name are outside that character class, so no handler matches (handlers 0).
- Two handlers also split `.OnServerEvent` and `:Connect` across lines: Block_Action at VoxelService.luau:400 and Queue_Request at QueueService.luau:158.
- On the client side, the 14 "callers" are `local xRemote = Net.Get("X")` aliases fired as `xRemote:FireServer`. Their leaf identifiers never match a remote name, so R1 could not have paired them anyway.
- Result: R1 (dead handler), R2 (grant after purchase) and R3 (client-named amount) checked nothing on live code in either run. E5 is a project-wide token search and was unaffected.
- I audited all 7 handlers by hand (table below). The gate change is issue #21.

Hand audit of the 7 client->server handlers (all on new code):

| Remote | Handler | Rate limit | Type check | Range / existence | State gate | Client sends |
|---|---|---|---|---|---|---|
| Block_Action | VoxelService.luau:400-426 | 14 actions/s sliding window per player (rateLimited, line 207), applied after the cheap type check | action, key strings; key <= 40 chars; normal is Vector3 and not NaN | the key must exist in the server's block map and belong to the player's arena; target cell empty; reach 18 studs from the server head; canSee; build bounds; spawn-column guard; the block is taken from the server inventory | match Playing and player alive; mode AllowBuilding / CanPlace / CanBreak; break time checked against BreakStart | a block key and an axis-snapped normal (intent) |
| Inventory_SelectSlot | InventoryService.luau:290-303 | none needed: O(1) table write; held-item rebuild coalesced to at most 10/s per player (queueHeld) | number, not NaN, floored | 1..SlotCount (inf rejected by the range check) | none needed (selection only) | an index |
| Combat_Attack | CombatService.luau:134-188 | 12/s per attacker | Instance and IsA Player | same match; both alive; reach 15 studs root to root; hasClearSwing; victim invulnerability 0.45 s | match Playing; CanDamage (team / mode) | a target Player; damage comes from the server's held item |
| Combat_Shoot | CombatService.luau:206-260 | per-item cooldown (Gun 3 s minus 0.1 s), applied once the gun is held | Vector3; magnitude >= 0.5; not NaN (infinite not rejected → #20) | the server's own head is the origin; ray length 300; victim must be in the same match and alive | match Playing; shooter alive; holding a Gun | a direction |
| Combat_UseItem | CombatService.luau:262-287 | 0.8 s after a successful eat; failed calls exit after O(1) checks | no arguments | the held item must be Food and must be taken from the server inventory | match Playing; alive; health below max | nothing |
| Shop_Purchase | ShopService.luau:136-193 | 0.12 s per player | string | the id must exist in the mode's server catalog; player within 20 studs of a kiosk; CanBuy; balance read from a server attribute; CanFit before any charge | match Playing; alive | a catalog id |
| Queue_Request | QueueService.luau:359-377 | 0.25 s per player, checked first | action compared to literals; modeId string <= 32 chars | modeId looked up in modeById; LeaveMatch only when in a match; Join blocked when already in a match | queue and match state checked in Join and LeaveMatch | an action word and a mode id |

Every handler fails silently. No server script calls FireServer, and no LocalScript connects OnServerEvent. No handler takes an amount, reward name, position or outcome from the client.

FIX VERIFICATION (round-1 issues):
- #1 FIXED. QueueService.luau:232-235 adds the gap, the dirty flag and lastQueueAction. Join and Leave set dirty (294, 300). The handler gap is the first check (361-365). PlayerRemoving clears the entry (379-383). The loop flushes once per 0.25 s (392).
- #2 FIXED. InventoryService.luau:97-108 adds queueHeld. 290-303 sets Selected instantly and coalesces the rebuild. The Inventory type has HeldQueued (22-27).
- #3 FIXED. MatchService.luau:617-646 LeaveMatch(player, leavingGame) skips the attribute writes and the lobby return. PlayerRemoving passes true (734-738). Quit is recorded (631-633). InventoryService.get never stores an entry for a departed player (36-47). Main's lobby-death delay now checks `player.Parent` (Main.server.luau:71). The deferred drop of the inventory entry (309-311) lets MurderMystery.OnLeave still count the bow in the same frame; it holds the Player for one resumption cycle only.
- #4 FIXED. MatchService.luau:712-725 runTimeout clears EndsAt, pcalls OnTimeout or End, and schedules Close on error. Tick stays pcalled separately (751-756).
- #5 FIXED. StatsService.luau is my module plus three additions: MIGRATIONS[0], finite checks, and the Studio store name.
  - UpdateAsync adds this session's deltas. The callback is pure: it reads the `applying` snapshot, never live state.
  - The literal pcall sits beside GetAsync and UpdateAsync, with 3 tries and backoff.
  - A player who leaves mid-load is handled (105-107).
  - BindToClose saves the remaining sessions and waits on inFlight, which also covers saves started by PlayerRemoving at shutdown.
  - SCHEMA_VERSION = 1. foreman.json now names the module as dataSchemaFile.
- #6 FIXED. VoxelService canSee (lines 285-297) is called in handlePlace (330) and handleBreak (366). False-rejection reading is under Not confirmed.
- #7 FIXED. MurderMystery.luau:137-149 merges the two Detective branches and adds a nil guard on ps.
- #8 FIXED. Hud.luau:22 is `function(_modalOpen: boolean) end`.
- #9 FIXED. The archive is 14 StringValues (scripter's inspect) and left the mirror. The gate shows 0 R1.
- #10 FIXED. CombatService.luau:80-94 adds hasClearSwing, required at 157.
- #11 FIXED. MatchService.luau:446-452 credits Wins only when ps exists and ps.Quit is false.
  - A player eliminated during play stays credited (not Quit).
  - A player who quits during Loading, Spawning or Playing is not.
  - Players sent to the lobby by Close are not marked Quit, because State is already Closed.
- #12 FIXED.
  - InventoryService.CanFit is at 162-181.
  - ShopService checks it before charging on the default path (176-184).
  - BedWars.CanBuy checks it for every item except a sword, or a pickaxe upgrade when one is already owned (435-443).
  - Charging happens only after every check.
- #13 FIXED. Interact.shotDirection (73-87) aims from the head at the crosshair's hit point. The server re-normalises it (CombatService.luau:210).
- #14 FIXED. MurderMystery makePickup requires the root within PickupRange (6 studs) and names the parts GoldPickup and BowPickup.
- #15 FIXED (header and Config parts).
  - `--!strict` is on line 1 of all 27 live scripts (grep finds no file without it).
  - Mode tuning, service limits and timers now live in ReplicatedStorage.Shared.Config. Every mode reads Config.Modes.<Id>.
  - Studio's Script Analysis output under strict is not verified (#22).
- #16 FIXED. The gate shows StyLua 0.
- #17 FIXED. MurderMystery.Mode.OnLeave (342-349) drops the bow for a non-murderer who leaves holding it. It runs before the inventory entry is dropped, under either PlayerRemoving order.
- #18 FIXED.
  - All 14 remotes are Domain_Action. Every name appears on its server side and its client side (Net.Get counts: 14 names, 32 sites).
  - No old name remains.
  - The tracer is named ShotTracer.
- #19 FIXED. Studio sessions use VoxelWarsStats_Studio_v1 (StatsService.luau:171), so the save path stays testable.

New code reviewed for regressions:
- Strict typing: Match is now a typed class (MatchFields, PlayerState, Team, Arena).
  - Remote arguments are typed `unknown` and narrowed with typeof before use.
  - Mode modules keep `match: any`, which is reasonable for the mode contract.
  - I found no type cast that hides a runtime nil, and no runtime behaviour changed by the typing.
- Quit/departed flow:
  - Leaving during Loading marks Quit without Eliminated. SpawnPlayer skips the player, because InMatch is false.
  - The final CheckWin in Start still runs.
  - Close never re-enters LeaveMatch for a departed player, because playerMatch was already cleared.
- Ray logic (#6, #10): read below under Not confirmed. No systematic false rejection found.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#20 [LOW]: Combat_Shoot accepts an infinite aim vector
Location: ServerScriptService.Server.Services.CombatService:207-210   (mirror: ServerScriptService/Server/Services/CombatService.luau:207)
Expected: only finite directions reach Raycast and the tracer.
Actual: `aim.Magnitude ~= aim.Magnitude` rejects NaN but not math.huge. `Vector3.new(math.huge, 0, 0).Unit` is NaN, so Raycast and the tracer get a NaN direction.
Impact: at worst a throwaway ShotTracer at a NaN position, or an error inside that one handler call. It is rate-limited by the gun's 3 s cooldown and needs the bow held. No gameplay or data effect.
Fix: luau-scripter — reject non-finite magnitudes.
Current code:
```lua
	if typeof(aim) ~= "Vector3" or aim.Magnitude < 0.5 or aim.Magnitude ~= aim.Magnitude then
		return
	end
```
Replacement code:
```lua
	if typeof(aim) ~= "Vector3" then
		return
	end
	local length = aim.Magnitude
	if length < 0.5 or length ~= length or length == math.huge then
		return
	end
```

#21 [LOW]: remote-audit cannot see Net.Get-wired handlers or aliased callers (pipeline, not game code)
Location: T-Interactive/pipeline/lib/gates/remote-audit.mjs:13-14 (RE_SERVER_EVENT / RE_SERVER_FN) and its caller matching
Expected: R1-R3 inspect every OnServerEvent handler.
Actual: a receiver like `Net.Get("X")` is a call expression, so the regex never matches. That gives handlers 0 on this codebase, so R1, R2 and R3 are silently skipped on every future VoxelWars change. I audited the 7 handlers by hand this round (table above).
Impact: a future dead or unvalidated handler, or a client grant after a purchase, would pass the gate.
Fix: Game Master. This is a reviewed pipeline change, then run `node T-Interactive/pipeline/tests/gates.test.mjs`:
1. Extend the receiver pattern to accept `<ident>.Get("Name")` and `:WaitForChild("Name")` / `:FindFirstChild("Name")` call receivers, with optional whitespace or newlines before `:Connect`.
2. Key the remote by the string literal.
3. On the client side, resolve `local x = <...>.Get("Name")` / `WaitForChild("Name")` aliases to that literal before pairing.
4. Add a fixture with `Net.Get("Shop_Purchase").OnServerEvent\n\t:Connect(...)` and an aliased `purchaseRemote:FireServer`.
Until then, every VoxelWars review hand-audits the handlers.

#22 [LOW]: Strict-mode Script Analysis output not yet seen (carried from scripter #20)
Location: all 27 live scripts
Expected: zero Script Analysis warnings under --!strict.
Actual: unknown. The MCP has no analysis call and there is no luau-analyze binary on the machine. From reading the code I see no type error that would change runtime behaviour. Strict is analysis-only.
Impact: none at runtime; possible editor warnings.
Fix: Game Master / luau-scripter — when a Studio session with the UI is available, open View > Script Analysis and file any warnings as a fix list. Alternatively, add luau-lsp's analyzer with the Roblox type definitions to the pipeline.

KID SAFETY:
- Paid grants: no purchases in place (no MarketplaceService anywhere; earlier script_grep for "PurchaseFinished" found none, and the rewrite added no MarketplaceService use)
- ProcessReceipt count: 0, no products sold
- PolicyService: not applicable, no paid random or trading (Sky Wars loot stays free in-match loot rolled on the server from Config.Modes.SkyWars)
- Free text between players: no TextBox in the place; every displayed string is server-built from DisplayName and fixed text
- Client-supplied amount/reward/position/outcome: none; every handler takes intent or an index (hand-audit table above)

VERIFIED CORRECT:
- Security: the 7-handler table above. Server-side currency, armor and roles stay in server attributes or server state. Config in ReplicatedStorage exposes only tuning and the shop catalog, both meant to be public.
- Data:
  - StatsService pairs a literal pcall with GetAsync and UpdateAsync, with 3 tries and exponential backoff.
  - Saves are delta merges that are safe across servers. A failed load never blocks a save.
  - The NaN/inf guard runs before Add and before the stored value is read.
  - The schema stamp is applied, with a v0 migration.
  - BindToClose waits on inFlight for up to 25 s. The Studio store is separate. foreman.json names dataSchemaFile.
- Memory and lifecycle:
  - Every player-keyed table is cleared on PlayerRemoving. The inventory entry is dropped one deferred step later; the weak-keyed `departed` table guards against re-creation.
  - No lobby respawn is sent for a departed player (MatchService.LeaveMatch, Main lobby-death delay).
  - Timeout errors cannot stop other matches.
  - Close is idempotent and clears the voxel map and the arena folder. Delayed callbacks still re-check match.State.
- Cross-system:
  - The 14 Domain_Action names match on both sides.
  - Every Config key a mode reads exists in Config.Modes.<Id> (BedWars generators and catalog, SkyWars loot and chest tuning, Duels grace/armor/apples, TNT Run, Spleef, MM tuning).
  - Hooks pass Take with an optional count, matching InventoryService.Take.
  - Main loads only ModuleScripts that return tables.
- Conventions: `--!strict` on all 27 files; task.* only; tuning in Config; named instances (ShotTracer, GoldPickup, BowPickup, ChestPrompt, NameLabel); Domain_Action remotes; StyLua and Selene clean.
- Not confirmed (static read only):
  - (a) canSee. Each of the six rays aims at a point 0.03 studs inside a face, so any unobstructed ray's first hit is the target part. My reading of the common cases:
    - Floor blocks at range pass: the ray to the top-face centre stays above y=0 until it reaches the block.
    - Bridging off an edge passes on the top-face ray.
    - A bed behind a full shell fails on all six rays.
    - The one false-rejection case is a face that is only partly visible, where its centre is hidden by a third block between the player and the face. Expect it only at grazing angles past a ledge; it matches Minecraft feel.
    - Playtest: bridge 10 blocks off a Bed Wars island edge; break floor blocks 4 blocks away; try to break a bed behind a full wool shell, which must fail.
  - (b) hasClearSwing.
    - The head-to-head ray clears a one-block wall: heads are about 4.5 studs above the floor, the wall top is at 3. Root-to-root covers low ceilings.
    - Playtest: hit an opponent over a single wool block, which must work; hit through a 2-high wall, which must fail.
  - (c) The remaining untested two-player paths still need computer-player: melee and kill credit (Duels), void-kill credit (Sky Wars), chest loot, Murder Mystery gold touch height.
  - (d) The Game Master's solo boot and LeaveMatch check is accepted as reported; I did not run a session.

WAITING ON AIDEN:
- questionnaire: VoxelWars has player-vs-player violence (swords, a bow, Murder Mystery's knife kill with a "murderer" role; no blood or gore). Declare violence honestly in the maturity questionnaire; the label may land at Mild rather than Minimal. (Carried from round 1; still open.)

FIX ORDER: #20 at the scripter's next touch of CombatService; #21 is the Game Master's pipeline change before the next VoxelWars cycle; #22 when Studio's UI is available. None blocks staging.

VERDICT: PASS
