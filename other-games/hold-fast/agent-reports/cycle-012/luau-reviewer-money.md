=== REVIEW REPORT ===
Cycle: 12
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-012/luau-reviewer-money.md
Architecture: gamemaster/architecture.md (Charts, cycle 12: Script Modifications "Cycle 12", Scripts Detail BankService / CargoService, Player Data, Config, Build Order "Charts (cycle 12)" step 4)
Task: code review round 1 of cycle 12 (Charts), MONEY AND DATA scope: BankService, CargoService, PlayerData (comment), Balance, Content, and PlayerSchema byte-identity; diff a8accf9..720c09b (mirror 12a).
Scope: MEDIUM — 3 scripts read in full (BankService 505, CargoService 1114, Content 752 = 2,371 lines), plus Balance's changed hunks and every money-path key, PlayerData's comment hunk and the functions the money path calls, and PlayerSchema; 12 integration points checked; out of scope: ChartService (beyond its grantChart call site and claim reads), CourseService, BoardingService #32, Main (beyond join/leave order and callDev), HudController, ChartController and the world. These belong to the other cycle-12 review scopes.
Completeness: every in-scope changed script was read to its last line: BankService 505/505, CargoService 1114/1114, Content 752/752.
- Balance (644 lines): both changed hunks (73-75, 618-632), plus lines 40-80 and 520-644. The rest is byte-identical to a8accf9 (git diff).
- PlayerData (1614 lines): the comment-only hunk 25-28 (same line count), plus lines 1-125, 240-375, 560-619 and 940-1309 (reconcile, economyChanged, runSave, release, update, get, today, canWrite). The rest is byte-identical to a8accf9.
- PlayerSchema: djb2 proof, and lines 25-108 read.
- Studio equals mirror 12a: the byte length and djb2 of all 38 scripts match .mirror-manifest.json (execute_luau, Edit), so mirror line numbers are Studio line numbers. script_read spot checks: CargoService 837-857 and BankService 386-403.
Play session: none (get_studio_state: Edit only); Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Mirror 12a, 38 scripts. Remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (against v2 36631f4f719c5d56), selene 0, stylua 0.
- gate-prereview.json and last-gate.json both read blocking 0 with findings []. Nothing to judge.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: there are no purchases in the place (script_grep: MarketplaceService 0, PurchaseFinished 0). The Chart chest is earned in play. BankService.grantChart claims it, CargoService.stowChart places it, and only the BankPrompt's credit turns it into doubloons.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable; there is no paid random item and no trading.
  - The Chart row is a fixed 150 (Content.luau:441-447), and every DailyCharts row names it (457-462).
  - The value shows before the trip.
  - A rack chest has no PickupPrompt, so in M4 a Chart chest is never carried, dropped or taken.
- Free text between players: none. The only TextBox in the DataModel is Studio's own RobloxPluginGuiService.MaterialPicker search bar, which is not game content.
- Client-supplied amount/reward/position/outcome: none; both verbs are ProximityPrompts with no payload.
  - grantChart's typeId is server state: ChartService.luau:308 passes `_maps[player].bonusTypeId`, which the take set from Content.DailyCharts (266).
  - The value comes from the Content row (CargoService.luau:936).
- Copy: the six new Messages (Content.luau:269-274) are positive. They contain no "tomorrow", "hurry", "don't miss", "rare", "lucky", "mystery", odds, timer or streak. A grep of Content finds only comments and the internal Streak row Id.
- Glyphs:
  - The only new code point in this scope is U+1F5FA 🗺 (ChartReady, :269, with no VS16). 🏝, 🧰, ⭐, ⚓, 🟡 and U+00B7 already shipped in M4.
  - The glyph rule's step-0a capture has not run: gamemaster-step0.md 0a says so, and c12-glyph-check.png is the stale frame. See Not confirmed, check 1.

VERIFIED CORRECT:
- Security:
  - grantChart (BankService.luau:347-403) runs its checks in the specified order:
    - canWrite (348);
    - the profile gate (351-354): fightComplete and stats.chestsBanked >= 1 from PlayerData.get, never an attribute;
    - player.Parent (355);
    - a weight-0 row that is not Streak (358-362);
    - your own ship, not Sinking (363-366);
    - a free slot (367-369);
    - then one PlayerData.update, whose mutator resets `applied` at its top (373-382).
  - grantChart's only caller is ChartService.onDigPrompt (ChartService.luau:308). The handler first checks, in order (275-306): the rate limit, the character guard, Harbor mode, a held map for the closure's spotId, the grace days, the reach, and a fresh landingOf == "Isle".
  - The five result strings are identical in ChartService (67-71) and BankService (39-43), and each has its own branch (309-323).
  - stowChart (CargoService.luau:923-937) re-checks the row, the ship, Sinking and a free slot.
  - countRackItems (941-954) counts only the player's own rack list, with holder "rack".
  - Callers:
    - stowChart is called only by grantChart (BankService 390);
    - placeOnRack is called by stowGift, stowChart and devGive. devGive has the Studio-only guard (1033) and is reached only through Main's pcall'd callDev (Main 386-392, 455).
- Data:
  - The claim `dailyClaims.Chart = today` is written only inside the update that decides the grant (380), and only when the stored claim is below today (the `>=` test refuses, 376). stowChart runs only when `ok and applied` (383-390).
  - Nothing between the commit and the stow yields:
    - PlayerData.update runs the mutator synchronously under pcall, reconciles and returns (PlayerData 1171-1230);
    - countRackItems is a plain loop;
    - placeOnRack, stowInto and ShipRegistry.adoptPart (ShipRegistry 546-592) contain no wait;
    - the only yields in BankService or CargoService are lidBeat's task.wait (190, 196), in a task.spawn'd thread.
  - The undo is decided by count, never by a typeId scan of `_items`:
    - `before` (389) and the recount (394) read the rack list only;
    - a stow that put a new item on the rack list keeps the claim (GRANTED);
    - anything else restores `prevClaim` in a same-frame update (398-401). prevClaim is captured inside the mutator and is nil when there was none;
    - with a Chart chest already aboard from an earlier day, a failed stow reads before 1 and after 1 and undoes. A typeId test would get that case wrong.
  - placeOnRack (CargoService 830-857):
    - it wraps stowInto in pcall (844);
    - an item that is not in `_shipCargo[ship]` is forgotten (848-850): its model is destroyed and its `_items` entry dropped;
    - a throw is re-raised with `error(stowed, 0)` (851-853);
    - an item the list already took stays, because it is bankable, and grantChart's recount keeps the claim;
    - stowInto adds the item to the list only after adoptPart and setHolder (391-403). So "on the list" means exactly "bankable".
  - A note on the comment at 846-847. freeSlot reads only the rack list (slotTaken 337-344), so it never counted the stray, forget or not. What the forget prevents is an orphan model on that slot beside the next chest, and an orphan `_items` entry that lived as long as the server. The behaviour is right; the wording is the architecture's, so there is no issue.
  - The knock-on on grantGift is CORRECT and an improvement.
    - hasStreakItem scans `_items` (910-917). After the forget, it is true exactly when the gift is on the rack list.
    - So a throw before the list now undoes the gift claim (BankService 326-336), instead of keeping it for a chest that cannot be banked.
    - Before cycle 12 that stray stayed in `_items` for the server's lifetime. The kid lost that day's gift, and hasStreakItem stayed true for that UserId on any rejoin to the same server.
    - There is no dupe: the forgotten model never reached a rack list, and nothing is minted on a retry.
    - The return-false paths behave exactly as in M4.
  - A full rack writes nothing. RACK_FULL returns at 367-369, before the update, and ChartService toasts RackFull and keeps the map (313-314).
  - BankService.init's assert covers every row (471-474; the Weight filter is gone). max(400, day-7 gift 250) x 6 = 2,400 <= Bank.MaxPayout 2,400 (Balance 554, 609, 614-615). The assert text is unchanged, and so is its result with today's rows.
  - BankService is the only dailyClaims writer. script_grep `dailyClaims` and `claims%[` in Studio show writes only at:
    - grantGift 317 and its undo 332;
    - grantChart 380 and its undo 400;
    - PlayerSchema DEFAULTS and MIGRATIONS, and PlayerData's reconcile and dev ops.
  - ChartService only reads a PlayerData.get deep copy (156, 259, 409), and `PlayerData.update(` has no hit in ChartService or CargoService.
  - credit (118-139), spend (145-171), grantGift (276-340) and onBankPrompt (211-268) do not appear in the a8accf9..720c09b diff.
  - The day rule at the claim:
    - grantChart reads PlayerData.today() once (370);
    - every claim comparison is `>=` (BankService 376, ChartService stateFor 156, the take 259);
    - BankService, CargoService and ChartService contain no os.time, os.date or DayMath.
  - MapGraceDays expires only the map (ChartService 290, 360). The claim is the dig day, so there is at most one Chart chest per UTC day number, and a late dig of yesterday's map uses up today's claim.
  - Dupes:
    - (a) A double trigger or a second dig: the second update sees claim >= today and returns DONE, with no chest.
    - (b) A rejoin: the map is session-only. The leave runs CargoService.clear (Main 260) before PlayerData.release (273/275), so the unbanked chest goes and the saved claim stays. The rejoin reads DONE.
    - (c) Two servers and the session lock: grantChart needs canWrite, meaning a resolved, writable, non-releasing session with DataState Ready (PlayerData 1292-1299). A lost lock marks the session Unsaved (969-977), so grantChart returns NOT_SAVING.
    - (d) A crash between grant and save: the claim is in memory before any bank of that chest, so any snapshot that holds its 150 doubloons also holds the claim. economyChanged covers dailyClaims through WHOLE_MAP_FIELDS (590-594), so the claim itself is saved about 6 s later. A crash loses both together.
    - No path duplicates value.
  - Schema:
    - dailyClaims is `{[string]: number}` (PlayerSchema 37), and reconcileWholeMap keeps unknown string keys with whole values (PlayerData 250-268). `Chart` therefore needs no version bump, and a rollback to v132 keeps it.
    - The undo's nil write removes the key without a reconcile warning.
    - PlayerSchema is byte-identical: in Studio it is 2,245 bytes with djb2 389928830, the same as mirror 12a and as `git show a8accf9:` hashed. `git diff --stat a8accf9 720c09b -- …PlayerSchema.luau` prints nothing.
    - No DataStore call was added (E4 n/a).
- Memory and lifecycle:
  - BankService and CargoService add no per-player table, and the forget closes a pre-existing `_items` leak on a stow throw.
  - A Chart chest is an ordinary rack item:
    - it is held and restored on a sink or respawn (onShipDespawning 768-793, onShipPreparing 798-825);
    - clear destroys it on a leave (989-1027);
    - takeForBank removes it from the list and from `_items` (963-981).
- Cross-system:
  - Messages 25-30 are appended after row 24, so the Ui_Notify indices of rows 1-24 are unchanged (MessageIndex 729-731).
  - TreasureSpawner rolls only among rows with Weight > 0 (TreasureSpawner 151), so the Chart row never spawns.
  - The Content asserts (670-693) check that:
    - DailyCharts is not empty;
    - each DayMod is a whole number below #DailyCharts, with no repeats, so n rows cover 0..n-1 exactly once;
    - each IsleId is an Isles key;
    - each DigSpotId is a non-empty string;
    - each BonusTypeId is a weight-0 row that is not Streak;
    - Isles is keyed by Id (718-720).
  - The M4 loop still checks the Chart row's Value, Weight and Model (651-664). Chart = {"Chart chest", ChestCaptain, 150, Weight 0} (441-447), and it is deep-frozen with the table (751).
  - Balance:
    - RemoteCooldowns: ChartPrompt 0.5 and DigPrompt 1.2 (= 0.8 x 1.5) at 73-75;
    - Charts at 618-632, as specified (ReadyToastDelaySeconds 8 >= 4 + 3).
  - There is no require cycle:
    - BankService requires CargoService;
    - CargoService requires neither BankService nor ChartService;
    - only Main requires ChartService (Main 164).
  - Main's join runs grantGift, then ChartService.onJoin (239, 243). Its leave runs CargoService.clear, then ChartService.clear (260-261).
- Conventions:
  - `--!strict` is the first line of all 38 scripts (inventory chunk), and only task.* is used;
  - CHART_CLAIM_ID and the five results are named constants, and every tunable is in Balance.Charts or Content;
  - BankService, CargoService and Content are frozen at return;
  - ServerStorage holds no AgentHelpers and no VoxelKit script (38 scripts in the place, none under ServerStorage).
- Not confirmed (static read only; the Game Master's drills should prove these):
  1. **The glyph rule. This MUST run before staging.**
     - The step-0a capture of U+1F5FA 🗺 at 14 px GothamBold (the toast font) has not run.
     - If it draws a box, swap the glyph in Content Messages[25] ChartReady for the architecture's next choice: 🗺️, then 📜, then none. That is a text-only row change. ChartController's MAP_GLYPH and the ChartPrompt ActionText change with it; both are outside this scope.
     - The 4b capture c12-toast-ready.png also shows this glyph.
  2. **C12a (new).** Insert it into C12 after the take at DevDayOffset = 1 and before the GiveChest calls. At that point the rack holds C10's Chart chest (cargo=1).
     - On the Server, rename ServerStorage.LootModels.ChestCaptain to ChestCaptainOff, trigger DigPrompt and wait 2 s.
     - Expect:
       - dev `claim` still the C10 day (not +1);
       - `state=Held`;
       - `cargo=1`, with one `chart=150/rack/ship`;
       - exactly one console line "BankService: chart chest not placed; claim undone", and no "claim kept".
     - Rename it back at once.
     - This is the case the count-based undo exists for: a Chart chest is already aboard, so a typeId test would have kept the claim.
  3. **Orphan check after C10 and after C14** (Server). The Chest-tagged Bases under the player's ship must equal its CargoCount: 1 after C10, 6 after C14.
     `local CS = game:GetService("CollectionService"); local ship = <the player's ship>; local n = 0; for _, b in CS:GetTagged("Chest") do if b:IsDescendantOf(ship) then n += 1 end end; return n .. "/" .. tostring(ship:GetAttribute("CargoCount"))`
  4. **C9 and C12 as written.** C9 proves the return-false undo with an empty rack (claim 0). C12 proves that a full rack writes nothing.
  5. **The Part A bank.** Doubloons rise by exactly the rack's value, with 150 for the Chart chest, and ChestsBanked rises by the chest count. The regression drills then prove the gift, bank and buy paths unchanged: T1, T3, T7 (relative, D0 + 50) and T11.
  6. **Part B (Studio DataStore).** After a Stop and Play on the same UTC day:
     - PeekStore shows `"Chart":<today>`;
     - the board answers ChartDone;
     - no second Chart chest can be dug.
  7. **Not drillable without a code edit:** placeOnRack's rethrow branch, where stowInto throws before the rack list takes the item. adoptPart errors only on a missing HullRoot, which stowInto checks first, so this is a defensive path, and its correctness rests on this read.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
