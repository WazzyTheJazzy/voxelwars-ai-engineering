=== REVIEW REPORT ===
Cycle: 12
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-012/luau-reviewer-server.md
Architecture: gamemaster/architecture.md
Task: code review round 1 of cycle 12 (Charts), SERVER, EXPLOITS AND DAY RULE scope: ChartService (new), Main, CourseService, BoardingService (#32), against mirror 12a (720c09b) vs a8accf9
Scope: MEDIUM — 4 scripts read in full (2179 lines: ChartService 575, Main 484, CourseService 376, BoardingService 744), 16 integration points checked (BankService.grantChart result strings and no-yield path, CargoService stow path yields, PlayerData.today/canWrite/get/update, RateLimiter, ShipRegistry.serverMode/getShip/AnchorDown/HullRoot network owner, Content Messages/Isles/DailyCharts, Balance keys, world tags/attributes/prompts, attribute writers of ChartState/ChartSpot/ChartPoint, require graph); out of scope: BankService.grantChart's money order, placeOnRack's undo, BankService.init's assert, HudController and ChartController filters (the money and client reviews), except where named as an integration point
Completeness: every in-scope script read to its last line, counts matched. Studio equals mirror 12a for all 38 scripts (djb2 hash and byte length recomputed in Studio Edit, identical to .mirror-manifest.json); script_read spot-checks of ChartService 274-308 and 560-576 match the mirror lines
Play session: none

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- mirror-gate on mirror 12a (38 scripts): 0 findings, 0 blocking (gamemaster/reports/last-gate.json). Nothing to judge.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

No issue found in the server, exploit or day-rule scope. Every check the spec lists is present in the order the spec gives, and the evidence is under VERIFIED CORRECT.

KID SAFETY:
- Paid grants: no purchases in place (script_grep MarketplaceService, ProcessReceipt, PurchaseFinished: 0 hits). The Chart chest is a fixed-value (150) weight-0 row granted only by BankService.grantChart from the server's DigPrompt handler
- ProcessReceipt count: 0, no products sold
- PolicyService: not applicable, no paid random or trading (the chart is free, fixed-value, the same row every day, not tradeable)
- Free text between players: no TextBox in the game (search_game_tree TextBox: only RobloxPluginGuiService, Studio's own UI); no Tool or Backpack anywhere (script_grep "Tool", Backpack: 0 hits)
- Client-supplied amount/reward/position/outcome: none; no new remote (Remotes 7, REQUIRED_REMOTES unchanged). Both verbs are ProximityPrompts: the client sends only the trigger; the spot id, mound and prompt are bound in the server closure at init (ChartService:446-471), the bonus row comes from the server's _maps entry, the position from the server's mound

VERIFIED CORRECT:
- Security:
  - ChartService.onChartPrompt (ChartService:232-270), in spec order: RateLimiter.allow "ChartPrompt" (0.5 s) first; getCharacter (Health > 0, root) and SeatPart nil; BoardingService.inReach(root, Board, MaxActivationDistance 8) + Prompts.ServerSlackStuds 6; serverMode "Harbor"; canWrite, else NotSavingChart; profile gate from PlayerData.get (fightComplete and stats.chestsBanked >= 1), never an attribute; today's row and its mound; claim >= today gives Done; a same-day map is idempotent and an older day's map is replaced. The map lives only in _maps (server memory).
  - ChartService.onDigPrompt (ChartService:274-324), in spec order: the rate limit comes first ("DigPrompt" 1.2 s, under the 1.5 s hold). Then: alive and not seated; Harbor; _maps[player].spotId == the closure spotId; the expired-map drop; the server reach to the mound (6 + 6); ShipRegistry.getShip(player) (the player's own ship), returning silently when nil or Sinking; a fresh BoardingService.landingOf(ship) == "Isle" (BoardingService:239-244: the AnchorDown attribute plus the HullRoot position, never the cached MooredAt), else ChartAnchorFirst; then grantChart. All five results are handled; refused is silent and the map stays held. A carry is not checked, as specified.
  - The anti-teleport holds: HullRoot's network owner is the server (ShipRegistry:225, :538 SetNetworkOwner nil), and AnchorDown is written only by ShipRegistry:199 and ShipController:79.
  - The exploit list, case by case:
    - a hidden spot's prompt fired by a client: spotId mismatch, silent;
    - another player's map: _maps is keyed by the triggering Player;
    - from afar: the server reach, plus your own anchored, server-owned ship;
    - twice a day: grantChart's claim >= today is decided in the same non-yielding update, the map is cleared on granted and on done, and the rate limit applies;
    - rejoin: clear() drops the map (Main:261) and the saved claim persists;
    - two servers: the session lock (canWrite), and the map is session-only;
    - dead, seated or sinking: the guards above;
    - a ship respawn mid-dig: Triggered re-reads getShip and landingOf at trigger time, so a new berthed ship gets ChartAnchorFirst and a sinking or absent one is silent;
    - PlayerRemoving mid-grant: impossible. grantChart, PlayerData.update (PlayerData:1171-1230, "never yields") and CargoService's stow path do not yield (CargoService's only deferred call is task.defer notify at :823), and grantChart re-checks player.Parent. A late trigger after a leave fails RateLimiter.allow (Parent nil, RateLimiter:15-17).
  - The server never reads ChartSpot or ChartPoint. It reads ChartState only in its own toast gate (refresh's `before`, and the delayed ChartReady check) and in CourseService's cosmetic compass, never for a grant. ChartService is the only writer of all three (script_grep).
  - devState: the RunService:IsStudio guard is its first statement (ChartService:396-399), and DevHooks exists only in Studio (Main:469-478).
- Data: ChartService never calls PlayerData.update or writes dailyClaims (script_grep dailyClaims: ChartService only reads PlayerData.get deep copies at :156, :259, :409). No store and no schema change. The git diff a8accf9..720c09b touches only 11 scripts, so PlayerSchema and every listed byte-identical script are unchanged; the PlayerData diff is the header comment only.
- Memory and lifecycle:
  - _maps, _invited and _warned are dropped in clear() (ChartService:383-393), and _readyToken is bumped there, never reset.
  - The init PlayerRemoving handler (ChartService:563-572) drops all four after ReadyToastDelaySeconds + 1 s, and only when Parent ~= Players. That covers a day tick that re-invites in the leave frame and a DevHooks Rejoin, which never fires PlayerRemoving.
  - There are no per-player connections. The prompt, Heartbeat and PlayerRemoving connections are made once (init is idempotent, :545-548). onJoin and clear never yield and are nil-safe from "never started".
  - Main: the ChartService require (:164) follows BankService's. init (:182) runs after BankService.init and before ShipwrightService.init. onJoin (:241-244) runs after grantGift under the Parent guard, with no yield between markReady, grantGift and onJoin, so the tick cannot interleave. clear (:261) runs right after CargoService.clear. DevHooks "Chart" is in the player-resolving list (:435), with its branch (:457-460) before the PopLid fall-through.
  - Require graph: only Main requires ChartService (script_grep), and none of BankService, BoardingService, PlayerData, RateLimiter or ShipRegistry requires it.
- Day rule:
  - Only PlayerData.today() is read (ChartService :254, :289, :346, :378, :400, :557). There is no os.time, os.date, DateTime or tick in ChartService, and DevDayOffset is Studio-only (PlayerData:1271-1289).
  - Every claim compare is >= (stateFor :156, take :259, grantChart). The grace test is `map.day < today - Charts.MapGraceDays` at :290 (dig) and :360 (tick), so a map taken on day d digs through day d + 1.
  - The tick (ChartService:340-372) runs at Charts.CheckHz. On a day change it calls renderBoard, which writes IsleLabel, ChestLabel and ChartPrompt.ObjectText, then invites only parented, treasure-complete profiles (:327-337). Then, for each player, it drops an expired map or one held by an Unsaved session, and runs pcall(refresh) with one warning per player. _lastDay is seeded at init, so the first tick is not a day change.
  - ChartReady: a token is scheduled on each edge into Open (:175-187). It is voided by clear's bump, by a newer Open edge, and by any state other than Open at fire time, so there is one toast per edge.
- Cross-system:
  - CourseService's clause (CourseService:202-215) is the only compass change, and it runs only when complete and ChartState == "Held".
    - Moored at the isle with room on the rack: "".
    - Not moored at the isle, with room: "Isle" (up the lane first).
    - Moored at home with cargo > 0: falls through to M4's rule, which gives "".
    - Full rack: falls through to Home.
    - Without Held, M1-M4 behaviour is byte-for-byte the same.
  - BoardingService #32 (BoardingService:117-122, :409-447): climbRefused warns only under RunService:IsStudio(). There are eight call sites (rate, character, sinking, owner, hullRoot, height, reach, boardTo), each placed right before an unchanged return. boardTo already returns a boolean (:250-269). No condition, order or return value changed (diff).
  - Contract strings match:
    - the five grantChart results equal BankService:39-43;
    - "Isle" equals BoardingService:36, and "Harbor" equals Balance.World.DefaultServerMode;
    - Balance RemoteCooldowns.ChartPrompt/DigPrompt and Charts.* exist;
    - Content has ChartReady, ChartTaken, ChartDug, ChartDone, ChartAnchorFirst, NotSavingChart and RackFull;
    - `export type DailyChart` exists.
  - World: 1 ChartBoard (anchored Board with ChartPrompt, AfterTreasure=true, and ChartGui with IsleLabel and ChestLabel). 4 anchored DigSpot unions, Dig1-Dig4, each with a DigPrompt carrying ForChartSpot=<id>.
  - The boot warnings, recomputed read-only, are all predicted silent: the minimum mound-to-ChestSpawn flat distance is 15.81 against a clearance of 14; the beacon needs 1574.6 against BeaconMaxStuds 2000; the board beacon is 0.25 studs flat from the Board, at Y 14 over a roof at 11.
- Conventions: --!strict on all 38 scripts. task.* only in ChartService (two task.delay calls); no wait, spawn, delay or loadstring. Tunables are in Balance.Charts and RemoteCooldowns. The two local constants (BOARD_BEACON_TOLERANCE_STUDS 2, LEAVE_CLEANUP_SLACK_SECONDS 1) are fixed numbers from the spec, not gameplay tunables. The glyph rule holds: every non-ASCII codepoint in ChartService and the six new Messages rows (U+1F9F0, U+1F7E1, U+1F3DD, U+1F5FA, U+2B50, U+2693, U+00B7) is below Emoji 13.0, and none is U+2715. The copy is positive, with no "tomorrow", "hurry", "don't miss", "rare", "lucky" or "mystery".
- Not confirmed: a static read cannot show the engine's acceptance of Triggered for a client-disabled prompt, the ChartReady timing, real-leave cleanup timing, or the ship-respawn race. Runtime checks for the Game Master's drills, in addition to C0-C15:
  - C1: the console shows zero `ChartService:` lines (predicted above).
  - C5b (after the Sail step, moored=Isle): raise the anchor, and within the same second trigger DigPrompt at today's stand point. Expect `ChartAnchorFirst:nil`, dev claim 0 and state=Held. This proves the dig reads landingOf fresh (AnchorDown), not MooredAt, which lags by one AboardCheckHz tick. Lower the anchor and continue with C7.
  - C3b (after C3): run AgentControl.resetCharacter. Within 3 s, dev `map` is present with the same spotId, state=Held, and on the Client ChartBeacon.Enabled = true with Glyph.Text "X". This proves decision 1: a character reset keeps the map.
  - Compass (Server, ship attribute CompassTarget):
    - C3 (Held, cargo 0, at the berth): "Isle";
    - after anchoring at the isle: "";
    - C8 (carrying, cargo 0, moored at the isle): "";
    - C12 after GiveChest to cargo=6 with the map held and moored at the isle: "Home" (a full rack falls through).
  - Toasts: C2, C4 and C12 each log exactly one `ChartReady:nil`. After C3's take, no ChartReady fires within 10 s (the Held state voids the pending token).
  - C10 follow-up: within 1 s of `ChartDug:nil`, dev `map` is absent and `claim` equals today. A second DigPrompt trigger through the client override (as in C11) changes nothing. This is the twice-a-day proof.
  - Call 3, M1 step 9 (#32): a successful ladder climb prints no `BoardingService: ClimbPrompt refused` line. A refused one prints exactly one line naming its gate.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
