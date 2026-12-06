=== REVIEW REPORT ===
Cycle: 17 (fix round 1 re-review)
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-017/luau-reviewer-value-r2.md
Architecture: gamemaster/architecture.md (commit 718adf7). Also read: the "Fix round 1" decision (roblox-architect-fix1.md F1-F14) and the drills TH13, TH13c, TH13d and V1 (architecture 18066-18140).
Task: re-review of fix round 1 (value lens). Changed: CargoService (FR1-FR11) and StealService (FR12-FR13), checked against the first review's #1-#3 and every invariant on the focus list.
Scope: FOCUSED (re-review of a reviewed codebase, HIGH-risk delta: let-go lifecycle). 2 scripts read in full (CargoService 1694 lines, StealService 864 lines, 2558 lines in all). The diff d3f8b1c..9a51ede was read line by line. 9 integration points checked: BankService bank split (280-340), StealRules payoutPercent, salvageOf, thiefPayout and bankSplit, Balance.Steal SalvagePercent and LowTargetPayoutPercent, RivalKeyBase, the drills TH13, TH13c, TH13d and V1, and Main's leave order (byte-identical, verified in the first review). Out of scope: every other script, all byte-identical to mirror 17a (scripter parity 45/45; my djb2 for BankService, StealRules, HullService, ShipRegistry, PlayerData and Main matches mirror 17b). The exploit and harbor lenses are out of scope too: both passed, and no remote or handler changed.
Completeness: every in-scope script was read to its last line. Studio and mirror 17b match: CargoService 59644 bytes, djb2 3058593818, 1695 split lines; StealService 30156 bytes, djb2 2858929501, 865 split lines. Tails were confirmed with script_read (CargoService 1674-1695 ends `return table.freeze(CargoService)`). Cited lines 519-531 and 1286-1295 were confirmed with script_read.
Play session: none (get_studio_state: Edit only). I only read Edit.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (mirror 17b, 47 scripts, schema v2 36631f4f719c5d56 unchanged)
- Scripter ISSUES #1 (30 added comment lines over 100 columns, verbatim from the spec): accepted. F1 and Selene are clean, and the line-length rule does not gate. Not an issue.
- Scripter ISSUES #2 (Studio now holds fix round 1, dark): accepted as a Game Master carry-over to the step-8 stage request. Not a code issue.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

FIRST-REVIEW ITEMS, CLOSED IN CODE:
- #1 [MEDIUM] (re-robbed chest laundering): CLOSED.
  - What changed: stampStolen (CargoService:519-531) writes `stolenFromUserId`, `stolenFromShipId` and `originUserId` only inside `if item.stolenFromUserId == nil then` (:521-528). Every grab re-stamps only `payoutPercent` (:529) and `pickupPos` (:530).
  - The reclaim test (:1287) is read before the stamp. It now matches only the first victim, from any rack.
  - I agree with the architect's one-key design over my `priorStolenFromUserId` draft. In my draft, A grabbing the chest back from C matched the reclaim test, and the robbed-robber salvage let the pair take 100%. Both holes are absent here. `priorStolenFromUserId` -> 0 in Studio.
- #2 [MEDIUM] (let-go hardening): CLOSED.
  - letGoCarried (:650-661): pcall(releaseStolen). On failure, if `_carried[player] == item`, it runs forget plus endCarry(player, true). This is the r4 rule.
  - onDrop (:901-904) calls it.
  - letGoFromShip (:1326-1335) calls it with one pcall per chest. Its guard is `stolenFromUserId ~= nil and _carried[player] == item and getShip == ship`, and a failure is not counted.
  - onCarrierDown (:745-757) and letGoUnanswerable (:1351-1367) are byte-identical and still follow the r4 rule.
- #3 [LOW] (lifecycle forgets): CLOSED.
  - onShipDespawning, owner-gone branch (:996-1002): a stolen chest goes through `letGoInClear(item, "a despawn")`; a non-stolen one is forgotten.
  - The Studio rival's synthetic carry now goes through `letGoInClear(synth, "a rival despawn")` (:973), so an error no longer skips the rack.
  - onShipPreparing, failed restore (:1027-1032): `letGoInClear(item, "a restore")`.
  - letGoInClear (:637-645) moved above both functions. Its `where` argument defaults to "clear", so clear's warning text is unchanged.

CASE WALK (A robs B; then an alt C robs A; static read):
- A's grab from B (:1287-1288):
  - reclaim false;
  - stamp sets stolenFromUserId = B, stolenFromShipId = B's ship, originUserId = B, payoutPercent = p(A,B), pickupPos = B's hull.
  - A stows it on A's rack, where it stays stolen from B.
- C's grab from A's rack:
  - reclaim false (B ~= C);
  - stampStolen keeps B, B's ship and originUserId B, and re-stamps p(C,A) and pickupPos (A's hull).
  - onGrab gives the shield and the pair lock (C:A) to A, and Raided goes to A (StealService:318-324). No value moves to A.
- C's let-go paths. Every one reaches releaseStolen with victimKey = B (:559), so the chest goes back on B's rack, floats for B only, or is lost. It never goes to A or to C:
  - Drop: onDrop :901 -> letGoCarried. A drop on C's own deck stows it, still stolen from B.
  - Landed hit: HullService onHit -> letGoFromShip :1331 -> letGoCarried.
  - Mid-carry Heartbeat: StealService:471 -> letGoUnanswerable :1355.
  - Death or reset: onCarrierDown :747.
  - Leave: Main runs clear first. clear handles the carried chest (:1380), the racked ones (:1391) and the held ones (:1402), each through letGoInClear.
  - Despawn: with the owner present, the rack is held with its fields (:987-994). With the owner gone, it goes through letGoInClear (:998).
  - Failed restore: letGoInClear (:1029). The unparented clone gets a parent through stowInto or floatItem, or it is forgotten on the lost path.
  - Floats: floatItem sets ForUserId = originUserId = B (:363). onPickup refuses anyone else (:802). A floating chest is never stolen, because the fields clear at :583-586 before floatItem.
- C banks it:
  - BankService:300-310 copies stolenFromUserId = B and payoutPercent = p(C,A) into the entries.
  - bankSplit (StealRules:115-128) pays C `v*75*p//10000` and robberies +1, and owes B a salvage of `v*25//100` (timesRobbed comes through BankService.salvage).
  - A gets 0: no field holds A's key.
- A grabs it back from C: reclaim is `B == A`, which is false. The chest stays stolen from B with payoutPercent p(A,C). A's bank pays A at most 75% and pays B the salvage.
- B grabs it back from anyone: reclaim is `B == B`, which is true. The fields clear (:1291-1294) and it is B's own chest at full value, with no salvage and no robbery.
- The A+C cap:
  - Value leaves a stolen chest only through one bank or a let-go home to B.
  - takeForBank (:1182-1200) removes the chest from _items and the rack, so it can be banked only once.
  - p is at most 100: payoutPercent returns lowPercent (25, asserted 1..100 at StealService:826-831) or FULL_PERCENT.
  - SalvagePercent is 25. So the banker's share is at most 0.75v.
  - The fields clear only at the reclaim (grabber == B) or in releaseStolen (sent home to B). bankSplit's own-chest branch (`victim == bankerUserId`) cannot be reached by A or C, and B's rack never holds a chest stolen from B (a reclaim and a "back" both clear the fields).
  - So A+C together get at most 75% of v in every order of grabs, let-gos and banks.

KID SAFETY:
- Paid grants: no purchases in the place (`PurchaseFinished` -> 0 in Studio).
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. Nothing is paid, random or tradable; steal is an earned-only flow.
- Free text between players: there is no TextBox in the place (Edit scan: TextBox=0).
- Client-supplied amount/reward/position/outcome: none. No remote or handler changed. Cargo_Drop still ignores its payload: rate limit, carry check, character guard, then the server's own drop ray. devRaidMe's `mode` is `unknown`, compared by equality to STOW_MODE, and is reachable only through StealService.dev, which errors outside Studio (:784-786).

VERIFIED CORRECT:
- Security:
  - onGrab order is unchanged (StealService:286-328): RateLimiter, prompt identity, grabRefusal (with canGrab and writable checked before endProtection), grabFromRack, then the shield and pair lock.
  - Every new Studio entry errors outside Studio: devSynthStow (:1575-1577), devStealState (:1619) and StealService.dev (:784).
  - StealService.init still returns on Harbor (:841) before setPvpDecider, onHit, the binds and the Heartbeat (:851-861). Studio OpenSeaEnabled=false.
- Data:
  - No DataStore or profile code changed. CargoService never calls PlayerData.update.
  - PlayerSchema is byte-identical (schema-guard: v2 36631f4f719c5d56, 0 findings).
  - Salvage is paid once per banked chest, to one key (the first victim), and never retried (BankService:330-336, unchanged).
  - devRivalBank pays `GetPlayerByUserId(item.stolenFromUserId)` (StealService:701). For a chest re-robbed from a rival, that is the rival key, so nobody is paid. This matches TH13 `banked salvage=0 paid=false`.
- One holder per item:
  - devSynthStow (:1574-1590) stows through stowInto first, then clears both synth tables only on success. A refused stow leaves the synthetic carry intact (`stowed=0`).
  - letGoFromShip re-checks `_carried[player] == item` on the cloned table before each let-go.
  - releaseStolen clears the synth tables (:564-569) and removes a racked chest from its rack list and ship (:571-578) before it places the chest.
- Value conserved on every path: see the case walk.
  - Every let-go placement is releaseStolen, keyed on the first victim.
  - Every throw path either forgets a chest that is still stolen or still carried (letGoInClear :641, letGoCarried :656, onCarrierDown :754, letGoUnanswerable :1358), or leaves a chest that is already clean and goes to nobody's own rack (a downward loss, never a gain).
- Personal chests: stowGift and stowChart pass `true` (:1125, :1155); devGive and devRivalRack pass `false`; stealableItem excludes `personal == true` (:1238). All unchanged.
- Focus-list invariants (Studio scan, plain find; `==` comparisons separated by hand):
  - `stampStolen(`: definition :519 plus 2 call sites, :1288 (grabFromRack) and :1532 (devSynthGrab).
  - `stolenFromUserId` assignments only at :287 (newItem), :525 (stampStolen, inside the nil branch), :583 (releaseStolen) and :1291 (reclaim). BankService:309 is the bank-entry copy.
  - `stolenFromShipId =` only at :288, :526 (nil branch), :584 and :1292.
  - `originUserId` assignments only at :280 (newItem), :527 (nil branch), :586 (releaseStolen), :832 (onPickup: spawn and floating holders, never stolen) and :1294 (reclaim).
  - `payoutPercent =` only at :289, :529, :585 and :1293.
  - Direct `releaseStolen(` remains only for Studio synthetic carries (:1339, :1563). Every real let-go runs under a pcall (:638, :651, :747, :1355).
  - Every `forget(` of a chest that may be stolen is guarded:
    - :642 (letGoInClear: fields not cleared);
    - :657 (letGoCarried: still carried);
    - :755 (onCarrierDown: holder carried);
    - :1361 (letGoUnanswerable: still carried);
    - :1000, :1031, :1382, :1393, :1404 (the non-stolen else branches);
    - :613 (releaseStolen's lost path, after the fields clear).
  - The remaining sites only see non-stolen or floating chests: :456, :475, :706, :934, :1068 and :1411.
- Memory and lifecycle:
  - No new player-keyed table. letGoCarried and letGoInClear allocate nothing persistent.
  - devSynthStow clears `_synthCarried` and `_synthShip` on success.
  - devRaidMe's stow refreshes the rival's prompt entry (:685-688).
  - No new Connect.
- Cross-system:
  - StealService.dev forwards `devRaidMe(player, first)` (:793), and `CargoService.devSynthStow` exists as a module field (:1574). Its only caller is StealService:684.
  - The drill expectations match the code: TH13 synth `stolenFrom=-1007`; TH13c `rival.value=850` (the stolen Gilded at thiefPayout(400,100,25)=300 through publishCargo :223-229), the grab back from Rival_11 keeps `stolenFrom=-1010`, and the off-deck drop gives `floatingFor["-1010"]=1`; TH13d reclaim with no stolenFrom, then the rival despawn sends the chest back (ChestBack 38); V1 `stolenFrom=<UserId>`.
- Conventions:
  - Every script under ServerScriptService, ReplicatedStorage, StarterGui and StarterPlayer starts with `--!strict`.
  - `wait(`, `spawn(`, `delay(` and `loadstring` -> 0. STOW_MODE is a named constant, and there is no new tunable.
  - Headroom per the scripter's measurement: CargoService +98, StealService +115.
  - helpers=false.
- Not confirmed:
  - The case walk is static. The two-account laundering (A robs B, alt C robs A) cannot be run solo. TH13, TH13c and TH13d in session S, and V1 in session V, prove the solo equivalents.
  - TH13d's despawn "back" depends on ShipRegistry.releasePart and stowInto working on a rival that is despawning. Only the drill shows `own.cargo=1 own.value=400` plus toast 38.
  - Observation, no issue: devSynthGrab (Studio only) has no reclaim test. A rival re-robbing a chest first stolen from that same rival keeps it stolen from its own key, so a later RivalLetGo floats it for that key. No drill takes this path and no live path reaches it.
  - Observation, no issue: if letGoInClear throws in a despawn after the fields have cleared, it leaves one inert `_items` entry. The entry is not bankable or stealable. This is the same accepted r2 rule as clear's.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS