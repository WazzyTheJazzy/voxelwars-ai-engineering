=== REVIEW REPORT ===
Cycle: 17 (fix round 1 re-review)
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117; Team Create)
Report path: gamemaster/reports/cycle-017/luau-reviewer-harbor-r2.md
Architecture: gamemaster/architecture.md (718adf7). I read the fix-round block at 6980-7000, the reviewer focus at 17907ff, and the rule lines 1428-1537 and 4836-4898.
Task: Harbor-parity diff check of fix round 1 (CargoService FR1-FR11, StealService FR12-FR13) against my first review (luau-reviewer-harbor.md, PASS), plus re-measured headroom.
Scope: FOCUSED. Every hunk of `git diff d3f8b1c 9a51ede -- gamemaster/src-mirror` was read (2 scripts, +129 −38). The changed functions were also read in Studio:
- CargoService 513-662 (stampStolen, letGoTarget, releaseStolen, letGoInClear, letGoCarried)
- CargoService 880-1045 (onDrop, onHeartbeat, bindShip, onShipDespawning, onShipPreparing)
- CargoService 1318-1420 (letGoFromShip, letGoUnanswerable, clear)
- CargoService 1505-1695 (devSynthGrab through the end of file)
- StealService 400-420, 715-735 and 780-865 (onHit, devHitOwn, dev, init)
9 integration points were checked: every caller of stampStolen, grabFromRack, letGoFromShip, letGoInClear, letGoCarried, releaseStolen and the devSynth* functions; every writer of stolenFromUserId, _synthCarried and _synthShip; and the order in which locals are declared.
Out of scope: value conservation and the exploit walk of the OpenSea paths, which belong to the value and exploit lenses.
Completeness: Studio matches mirror 17b for all 47 scripts by path, bytes and djb2. I ran my own execute_luau hash pass and diffed it against .mirror-manifest.json: IDENTICAL. CargoService was read to its last line, 1695 (`return table.freeze(CargoService)`), which matches the manifest's 1695. Every hunk of StealService was read, and StealService ends at its init and `return table.freeze(StealService)`. The other 45 scripts are byte-identical to 17a, so my first review's facts about them still hold.
Play session: none. get_studio_state shows Edit only. Everything was read in Edit.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (gate-fix1.json; 47 scripts, 0 findings; schema v2 36631f4f719c5d56 unchanged)

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in the place. The diff adds no MarketplaceService, ProcessReceipt or PurchaseFinished, and the other 45 scripts are byte-identical to 17a, where the scan returned 0.
- ProcessReceipt count: 0, because no products are sold.
- PolicyService: not applicable. There are no paid random items and no trading.
- Free text between players: none. No TextBox was added and no remote was added. The new strings are warn() lines and the Studio-only DevHooks reply " stowed=<slot>".
- Client-supplied amount/reward/position/outcome: none. No handler was added or changed. Cargo_Drop's handler (CargoService:1688-1690 → onDrop:885) still takes no arguments. Its only change is inside the `stolenFromUserId ~= nil` branch at :901-903.

VERIFIED CORRECT:
- Security (Harbor parity: the single source of stolen state):
  - A non-nil `stolenFromUserId` is written in exactly one place: stampStolen at CargoService:525. The other writes are nil: newItem:287, the reclaim branch in grabFromRack:1291, and releaseStolen:583.
  - stampStolen has two callers:
    - grabFromRack:1288. Its only caller is StealService.onGrab:312. onGrab is reached only from the Triggered handler of makePrompt (:356). makePrompt runs only from refreshShip on `_ships` entries. Those entries are created only by bindShip, which is registered at StealService:855, after `if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then return end`.
    - devSynthGrab:1532, which errors first unless the server is Studio (:1515-1517).
  - No script outside StealService calls grabFromRack, letGoFromShip, devSynth* or devStealState (grep of every mirror file).
  - Conclusion: on a Harbor server no item ever has a stolen field, and `_synthCarried` and `_synthShip` stay empty. Their only non-nil writes are at devSynthGrab:1548-1549, which is Studio only.
- Harbor parity, each changed function:
  - **stampStolen (:519-531):** it has no Harbor caller (see above). The new `if item.stolenFromUserId == nil` guard only changes behaviour when the chest is grabbed a second time on OpenSea.
  - **letGoInClear (:637-645):** it moved above its new users and gained an optional `where` parameter. Its three calls in clear (:1380, :1391, :1402) pass no `where`, so the warn text is the 17a text, "…failed in clear: …". The body is otherwise identical to 17a. All three calls sit inside a `stolenFromUserId ~= nil` branch, as in 17a.
  - **letGoCarried (:650-661):** new. Its callers are onDrop:902 (inside the `stolenFromUserId ~= nil` branch at :901) and letGoFromShip:1331 (after the `item.stolenFromUserId ~= nil` term). It never runs on a Harbor server.
  - **onDrop (:885-919):** only line :902 changed (`releaseStolen` became `letGoCarried`), and it sits inside the stolen branch. The own-deck stow, the refusal on another ship, the ground drop and the sea float at :905-918 are unchanged.
  - **onShipDespawning (:967-1004):** the synthetic loop at :970-975 walks `table.clone(_synthShip)`, which is empty outside Studio. The held-rack branch for an owner still present (:986-994) is unchanged. In the branch for an owner who has left, a non-stolen item still goes to `forget(item)` (:1000), the same as 17a.
  - **onShipPreparing (:1010-1041):** when a restore fails, a non-stolen item still goes to warn plus `forget(item)` (:1027, :1031). The restored count, publishCargo and the CargoSaved defer are unchanged.
  - **letGoFromShip (:1324-1344):** its only callers are StealService.onHit (:412), registered only at :852 after the OpenSea return, and devHitOwn (:729), reached only through StealService.dev, which is gated by IsStudio and `_live`. The first condition term, `item.stolenFromUserId ~= nil`, is false on Harbor in any case.
  - **devStealState (:1618-1663)** and **devSynthStow (:1574-1590):** each errors first unless the server is Studio. devStealState only gained a read-only `stolenFrom` field in its synthetic rows.
  - **StealService devRaidMe and dev:** reachable only through `StealService.dev`, which errors outside Studio and returns "dark" unless init went live (:784-789). Main:617 routes `second` as `first`, and before this round RaidMe ignored that argument. STOW_MODE is a plain string constant. init and its asserts are outside the diff, so a Harbor boot still stops at the OpenSea return exactly as in 17a.
- Unchanged forget paths for non-stolen items:
  - forget call sites: 456, 475, 706, 934, 1068, 1382, 1393, 1404 and 1411 are the 17a sites, with the 17a guards.
  - The new forget sites are 642 and 657 (after a failed pcall of releaseStolen) and 1000 and 1031 (the else branches of the new `stolenFromUserId` checks). On Harbor, 1000 and 1031 reproduce the 17a unconditional forget exactly.
  - releaseStolen is now called directly only at :1339 (letGoFromShip's synthetic loop) and :1563 (devSynthLetGo). Every other call goes through a pcall (:638, :651, :747, :1355), as the spec requires.
- Data: the diff adds no PlayerData.update, no DataStore call and no SetAttribute. PlayerSchema, PlayerData and BankService are byte-identical to 17a (hash pass), and the schema hash is unchanged per the gate.
- Memory and lifecycle: no Connect was added in either file. devSynthStow clears `_synthCarried[thiefKey]` and `_synthShip[thiefKey]` on success (:1587-1588) and changes nothing when it fails, so a synthetic carry never stays in both a rack and the synthetic tables. That path is Studio only.
- Cross-system, declaration order: letGoInClear (:637) and letGoCarried (:650) reference names that are all declared earlier: `_carried` :121, forget :199, endCarry :256, releaseStolen :558. Their first users come later, at :902, :973, :998, :1029, :1331 and :1380. Moving letGoInClear above onShipDespawning removes any chance of a forward-reference nil. Selene reported 0 findings.
- Headroom: measured in Studio with a loadstring padding compile. Each probe compiled and was never called, and no instance was assigned. I padded both after line 1 and before the final return:
  - CargoService: +98 in both positions. +99 fails with "Out of local registers… exceeded limit 200". The first review measured +99; the one new top-level local is letGoCarried. Target ≥ +90: met.
  - StealService: +115 in both positions. +116 fails the same way. The first review measured +116; the new local is STOW_MODE. Target ≥ +100: met.
  - Both match the architecture's prediction (6980ff: "+99 to about +98", "+116 to +115").
- Conventions: both files still start with `--!strict`. The diff contains no `wait(`, `spawn(` or `loadstring`. STOW_MODE is an UPPER_SNAKE constant. The gate reports StyLua as clean.
- Not confirmed: whether a Harbor server boots clean at runtime with this build. I checked it statically and by compile only. roblox-playtester Test 8 confirms it: start a Harbor play session and check that the console shows no "CargoService:" or "StealService:" error line. The OpenSea behaviour of a re-grab, letGoCarried and RaidMe "stow" is outside this lens; drills TH13, TH13c, TH13d and V1 cover it.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS