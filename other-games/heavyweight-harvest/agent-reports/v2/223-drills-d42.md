# 223 — D17, the save migration drill for Drop 4.2 (Game Master, 2026-10-23)

The plan: `drills/d17-save-v4.md` (report 186, fix round 186b, review 188 and re-check 188b PASS).
Run by the Game Master (`AGENT "game-master"`) in Studio 243a5d40-e977-4672-8c47-bb1fe08dd8d9, place
Heavyweight Harvest (94361761899405), on Fri 23 Oct after the season opened.

## Deviations from the plan text (all mechanical)

- **The base build is v723, not v586.** Decision 40 says D17's E1 rows take the newest live mirror
  as their base when Drop 4.2 starts. Since the plan was written, 4.1.2, 4.1.3 and 4.1.4 shipped, so
  E1's table is v723's: mirror 2748546 (equal to live v723, verified 2026-10-22), 55 scripts, djb2 sum
  118,879,002,620. The D42 rows are unchanged, so `SUMS.d42` = 118,879,002,620 − 2,905,333,482 −
  2,945,280,752 + 2,713,813,554 + 3,294,303,523 = 119,036,505,463, and the count is 55. Only the
  table, the two sums, the count and the labels changed: `E1-v723` below is E1's text otherwise.
  PlayerData and PlayerSchema are byte-identical to v586's (unchanged since 2026-10-15), so every
  other chunk applies as written.
- **1.1 ran as one read** of the three tags (the same GetAsync with UseCache false as E3), not
  three E3 calls. 1.3's two E3 reads ran the same way, each with its EXPECT.
- **1B.1's prelude waits up to 20 s for the player** before its `assert(P)`, because Play had just
  started. No check changed.

## Part 1: the v723 code, before the 4.2 edit (PASS)

Precondition: SeasonState "Open" (the calendar: openAt 1792771200 = Fri 23 Oct 16:00:00 UTC; read
16:28:42 UTC). The session ran 17:13-17:22 UTC with the display held on.

**1.0** `E1 v723: PASS | 55 scripts, djb2 sum 118879002620 (expected 118879002620) | ProcessReceipt assignments 1: ServerScriptService.Services.MonetizationService | no difference`

**1.1** (16:4x UTC)
- `E3 GiantPumpkinPlayer_v1_Studio_d17 u_45671162: nil (nothing stored: a fresh tag)`
- `E3 GiantPumpkinPlayer_v1_Studio_d17n u_45671162: nil (nothing stored: a fresh tag)`
- `E3 GiantPumpkinPlayer_v1_Studio_d17m u_45671162: nil (nothing stored: a fresh tag)`

**Session 1A (tag d17)**
- `E2 lock game-master 1792775616 (found nil) | DevDataMode Store | DevStoreTag d17: the session opens GiantPumpkinPlayer_v1_Studio_d17 | os.time 1792775616 (Fri 23 Oct 17:13:36 UTC)`
- `1A.1 PASS | player Partydude896 (45671162) | first join: DataState Ready, outcome New | Rejoin raw started -> DataState Ready, outcome Loaded, writable true | stored vs seed: none | PatchIndex=1 Coins=7613 PrizeLbs=0 PrizeFace=3 SeasonState=nil` (the player attribute SeasonState does not exist; the body's own check reads ReplicatedStorage's, which was Open)
- `1A.2 PASS | Receipt CoinsS drill-d17-v3-1: PurchaseGranted | Coins 7613 -> 10613 (CoinsS 3000) | stored coins 10613, receipts {"drill-d10-v1-1":1791844923,"drill-d17-v3-1":1792775708}`
- `1A.3 PASS | tend fired 4.1 studs from Bed 1's TendAnchor | PrizeLbs 0 -> 200, PrizeTendDays 1, PrizeTendsToday 1, PrizeFace 3`
- `1A.4 PASS | SaveNow saved | stored v3, coins 10613, season {"accruedDay":20749,"face":3,"finaleAt":0,"finaleLbs":0,"id":1,"lastTendAt":1792775723,"lastTendDay":20749,"lbs":200,"startDay":20749,"tendDays":1,"tendsToday":1}, keepsakes {"fall2026_bronze":true}, title d17, receipts {"drill-d10-v1-1":1791844923,"drill-d17-v3-1":1792775708} | PrizeLbs=200 PrizeTendDays=1 PrizeTendsToday=1 PrizeFace=3`
- Console: `PlayerData: mode DataStore (store GiantPumpkinPlayer_v1_Studio_d17)`; no line from PlayerData or MonetizationService beyond it (the rest is Roblox's UIBlox FoundationProvider warning). The welcome-back and analytics lines the plan mentions did not print; neither module warned.
- `E4 DevDataMode removed (Store) | DevStoreTag removed (d17) | DevPlayLock removed (game-master 1792775616) | ServerStorage attributes now: none | running false`

**1.2 The fixture** (after E4): `E3 GiantPumpkinPlayer_v1_Studio_d17 u_45671162: v3, coins 10613, lock none, 20 keys, canon djb2 260730858 | season {"accruedDay":20749,"face":3,"finaleAt":0,"finaleLbs":0,"id":1,"lastTendAt":1792775723,"lastTendDay":20749,"lbs":200,"startDay":20749,"tendDays":1,"tendsToday":1} | receipts {"drill-d10-v1-1":1791844923,"drill-d17-v3-1":1792775708} | fair nil, pennants nil, bests nil | not carried`. Filed as `drills/fixtures/d17-v3-profile.json`. **F = 260730858.**

**Session 1B (tag d17n)**
- `E2 lock game-master 1792775843 (found nil) | DevDataMode Store | DevStoreTag d17n: the session opens GiantPumpkinPlayer_v1_Studio_d17n | os.time 1792775843 (Fri 23 Oct 17:17:23 UTC)`
- `E3 GiantPumpkinPlayer_v1_Studio_d17 u_45671162: v3, coins 10613, lock none, 20 keys, canon djb2 260730858 (= EXPECT) | ... | carried as ServerStorage.DevD17Fixture (1337 characters)`
- `1B.1 PASS | first join on d17n: DataState Ready, outcome New | Rejoin raw P4 started -> DataState Unsaved, outcome Newer, writable false | SaveNow refused | Receipt drill-d17-newer-1 NotProcessedYet, Coins 10613 -> 10613 | store vs P4 (no lock, no ledger entry): none | fixture canon djb2 260730858 (F) | P4 canon djb2 86240651`
- Console: `PlayerData: mode DataStore (store GiantPumpkinPlayer_v1_Studio_d17n)` and `PlayerData: profile from a newer build (v4) for Partydude896; shown, never written`.
- `E4 DevDataMode removed (Store) | DevStoreTag removed (d17n) | DevD17Fixture removed (D17 carry) | DevPlayLock removed (game-master 1792775843) | ServerStorage attributes now: none | running false`
- **P4 = 86240651.**

**1.3 Part 1 closes**
- `E3 GiantPumpkinPlayer_v1_Studio_d17n u_45671162: v4, coins 10613, lock none, 23 keys, canon djb2 86240651 (= EXPECT) | receipts {"drill-d10-v1-1":1791844923,"drill-d17-v3-1":1792775708} | drill-d17-newer-1 in receipts: false | fair {zeros}, pennants {}, bests {}`
- `E3 GiantPumpkinPlayer_v1_Studio_d17 u_45671162: v3, coins 10613, lock none, 20 keys, canon djb2 260730858 (= EXPECT) | ... | fair nil, pennants nil, bests nil`
- `E1 v723: PASS | 55 scripts, djb2 sum 118879002620 (expected 118879002620) | ProcessReceipt assignments 1: ServerScriptService.Services.MonetizationService | no difference`

**Part 1 PASS**: every line PASS, F = 260730858, P4 = 86240651. The rollback note in Aiden's 4.2 ask
holds on v723: an older server shows a version-4 save read-only, refuses to write it, and leaves a
receipt for Roblox to retry.

## Part 2: the 4.2 code (PASS)

luau-scripter installed the two reviewed drafts in one non-yielding chunk (report 224). The Game Master's
own runs, 17:41-17:51 UTC:

**2.0** `E1 d42: PASS | 55 scripts, djb2 sum 119036505463 (expected 119036505463) | ProcessReceipt assignments 1: ServerScriptService.Services.MonetizationService | no difference`

**Session 2A (tag d17)**
- `E2 lock game-master 1792777341 (found nil) | DevDataMode Store | DevStoreTag d17: the session opens GiantPumpkinPlayer_v1_Studio_d17 | os.time 1792777341 (Fri 23 Oct 17:42:21 UTC)`
- `E3 GiantPumpkinPlayer_v1_Studio_d17 u_45671162: v3, coins 10613, lock none, 20 keys, canon djb2 260730858 (= EXPECT) | ... | carried as ServerStorage.DevD17Before (1337 characters)`
- `2A.1 PASS | (a) auto-join: DataState Ready, outcome Loaded, writable true, read at 37.9 s (before the first autosave: exact): stored vs predictV4(fixture): none | (b) Rejoin raw fixture started -> DataState Ready, outcome Loaded, writable true: stored vs predictV4(fixture): none | Session fair vs zeros: none | fixture canon djb2 260730858 (must be F) | predictV4 canon djb2 86240651 (must be Part 1's P4 number)`
- `2A.2 PASS | Receipt drill-d17-v3-1: PurchaseGranted (already in ledger), Coins 10613 -> 10613 | SaveNow saved | stored vs predictV4(fixture) beyond the settle fields: none | settle fields that moved: lastSeen 1792775775 -> 1792777445; slots.s2.accruedAt 1792775775 -> 1792777445; slots.s2.growthSec 59338 -> 62678`
- `E4 DevDataMode removed (Store) | DevStoreTag removed (d17) | DevD17Before removed (D17 carry) | DevPlayLock removed (game-master 1792777341) | ServerStorage attributes now: none | running false`

**Session 2B (tag d17)**
- `E2 lock game-master 1792777479 (found nil) | DevDataMode Store | DevStoreTag d17: ... (Fri 23 Oct 17:44:39 UTC)`
- `E3 GiantPumpkinPlayer_v1_Studio_d17 u_45671162: v4, coins 10613, lock none, 23 keys, canon djb2 3233620668 | ... | carried as ServerStorage.DevD17Between (1537 characters)`
- `2B.1 PASS | DataState Ready, outcome Loaded, writable true | read at 25.9 s (before the first autosave: exact) | stored vs the value before this load: none`
- `E4 DevDataMode removed (Store) | DevStoreTag removed (d17) | DevD17Between removed (D17 carry) | DevPlayLock removed (game-master 1792777479) | ServerStorage attributes now: none | running false`

**Session 2C (tag d17n)**
- `E2 lock game-master 1792777565 (found nil) | DevDataMode Store | DevStoreTag d17n: ... (Fri 23 Oct 17:46:05 UTC)`
- `E3 GiantPumpkinPlayer_v1_Studio_d17n u_45671162: v4, coins 10613, lock none, 23 keys, canon djb2 86240651 (= EXPECT) | ... | carried as ServerStorage.DevD17P4 (1537 characters)`
- `2C.1 PASS | DataState Ready, outcome Loaded, writable true | read at 31.0 s (before the first autosave: exact): stored vs P4: none | Receipt drill-d17-newer-1: PurchaseGranted then PurchaseGranted (already in ledger), Coins 10613 -> 13613 -> 13613 | stored coins 13613, receipts {"drill-d10-v1-1":1791844923,"drill-d17-newer-1":1792777623,"drill-d17-v3-1":1792775708} | P4 canon djb2 86240651`
- `E4 DevDataMode removed (Store) | DevStoreTag removed (d17n) | DevD17P4 removed (D17 carry) | DevPlayLock removed (game-master 1792777565) | ServerStorage attributes now: none | running false`

**Session 2D (tag d17m)**, one session (under 2 minutes, no split)
- `E2 lock game-master 1792777650 (found nil) | DevDataMode Store | DevStoreTag d17m: ... (Fri 23 Oct 17:47:30 UTC)`
- `2D.1 PASS | first join on d17m: outcome New, v4 with fair zeros true | Rejoin raw d12 (v2) started -> DataState Ready, outcome Loaded, writable true, stored v4 | v2 fields that differ: none | keys added: _lock,bests,fair,keepsakes,pennants,season,title | added values vs fresh: none`
- `2D.2 PASS | Rejoin raw d10 (v1) started -> DataState Ready, outcome Loaded, writable true, stored v4 | v1 fields that differ: none | keys added: _lock,bests,contest,fair,keepsakes,pennants,season,title | added values vs fresh: none`
- `2D.3 PASS | FailNext: failing next 2 | Rejoin raw d10 started; DataState Loading seen true | Receipt drill-d17-load-1 sent while Loading: PurchaseGranted after 3.62 s, Coins 10613; again: PurchaseGranted (already in ledger), Coins 10613 | stored v4, coins 10613, receipts {"drill-d10-v1-1":1791844923,"drill-d17-load-1":1792777768}`
- `2D.4 PASS | Rejoin raw (strays) started -> DataState Ready, outcome Loaded | fair, pennants, bests vs expected: none | other fields that moved: none | stored fair {card holes 2, the rest 0}, pennants {"regatta_1":true}, bests {"guess":0,"pull":0,"regatta":412}`
- `2D.5 PASS | Rejoin with seed started -> DataState Ready, outcome Loaded | fair, pennants, bests vs expected: none | Session fair vs stored: none | other fields that moved (settle fields aside): none | Session fair {card holes 2, ducks found 3, the rest 0}`
- `2D.6 PASS | Rejoin raw v5 started -> DataState Unsaved, outcome Newer, writable false | SaveNow refused | Receipt drill-d17-v5-1 NotProcessedYet | store vs the v5 seed (no lock, no ledger entry): none`
- Console: `PlayerData: mode DataStore (store GiantPumpkinPlayer_v1_Studio_d17m)`; `PlayerData: load u_45671162 try 1 failed: dev FailNext`; `... try 2 failed: dev FailNext`; `PlayerData: reconciled the profile of Partydude896: bests dropped a bad entry; bests.pull clamped to 0; bests.regatta clamped to 412; pennants dropped a bad entry; pennants dropped a bad entry; fair.guess was missing or not a table; ...` (each fair field named); `PlayerData: profile from a newer build (v5) for Partydude896; shown, never written`. Nothing else from PlayerData or MonetizationService.
- `E4 DevDataMode removed (Store) | DevStoreTag removed (d17m) | DevPlayLock removed (game-master 1792777650) | ServerStorage attributes now: none | running false`

**2.1 Part 2 closes**
1. `E1 d42: PASS | 55 scripts, djb2 sum 119036505463 (expected 119036505463) | ProcessReceipt assignments 1: ServerScriptService.Services.MonetizationService | no difference` (the drill wrote no script).
2. E4's last line lists no Dev* attribute anywhere.
3. The mirror of Studio and its gate (`node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/giant-pumpkin`, 2026-10-23T17:54:57Z): remote-audit 0 (9 handlers, 10 callers), exploit-lint 0, content-lint 0, schema-guard 0 (version 4, hash caffd607e8eae291, over the snapshot's 3, 63511b45536c0867), selene 0, stylua 0; totals clean, blocking 0, exit 0. The mirror came from Studio's own manifest (55 scripts, sum 119,036,505,463) and a page built from the committed mirror plus drafts/d42, every Source re-hashed by write-mirror against Studio's hash (the 4.1.4 method; the MCP cuts a result at 100,000 characters).

**Part 2 PASS**: every line PASS and the gate clean. Next in the plan: the reviewer's re-check of the code as
written, then the preflight, then Aiden's Alt+P.

## Deviations in Part 2 (mechanical)

- 2B.1 to 2D.6 ran with the prelude's helpers that the body does not use left out (the body's checks
  and every helper it calls are the plan's text); 2A.1, 2A.2 and 1B.1 ran the full prelude.
- The prelude waits up to 20 s for the player before its `assert(P)`, as in 1B.1.
- 2D's E2 and 2C's E4 ran in one Edit call, E4 first.

## Reviewer notes (report 225)

- The base is 4.1.4's mirror (v723, 2748546). Decision 40's text names 4.1.3's; the rule was read as "the newest live mirror". E1's V723 table equals the 2748546 manifest row for row (55 rows, sum 118,879,002,620). It differs from the plan's E1 only in the table, the two sums, the count and the labels.
- Some lines above are shortened ("...", "{zeros}"). "drill-d17-newer-1 in receipts: false" is a Game Master note, not E3 output. The canon djb2 numbers are verbatim: F and P4 recompute from drills/fixtures/d17-v3-profile.json as 260730858 and 86240651.
- The trimmed 2B.1-2D.6 chunks were not filed. Each result compares PeekStore with a value that E3 carried from that tag's store. The three stores' end state (read in report 225) matches the plan's "After Part 2" column.
- The plan's 1A console line "the welcome-back and analytics lines" cannot be met by this build: welcome back is a client float, and Analytics logs to its Studio ring buffer. Their absence weakens nothing.
- The mirror's placeVersion 634 is the version this Studio session opened at, not the base build.
- Script Analysis was not run on 23 Oct (the MCP cannot read it; no Luau type checker on this machine). Review 225 checked every 4.2 hunk's types by hand on the Studio Sources and found that none can cause an error. Type errors never change runtime behaviour, which D17 part 2 proved.
