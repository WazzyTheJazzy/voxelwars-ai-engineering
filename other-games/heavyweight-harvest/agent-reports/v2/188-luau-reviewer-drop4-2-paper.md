=== REVIEW REPORT ===
Cycle: Giant Pumpkin v2, review 188 (Drop 4.2 "the save update", paper review)
Studio: c434c83a-6f50-40f8-93a5-aefc0a7f4dea (place "Giant Pumpkin Weigh-Off", placeId 94361761899405). Not called: this is a paper review by instruction, and Studio stays the live v586.
Report path: T-Interactive/games/giant-pumpkin/reports/v2/188-luau-reviewer-drop4-2-paper.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (Player Data :866-932, Config :781, Content :816, Scope cut :1429-1453, GM decisions 10, 13 and 16 at :1739-1790), with reports/v2/185 (Player Data :512-541, Protection :616-627, build order :645-650)
Task: paper review of drafts/d42/PlayerSchema.luau (v4) and drafts/d42/PlayerData.luau (the lists) against the mirror at 5c17de9 (= live v586), plus drills/d17-save-v4.md (a plan, not run) and report 186; confirm Q3.
Scope: FOCUSED by size but HIGH risk (a schema bump, a migration and the save path's field lists). Read in full: 2 drafts (275 + 1,504 lines) and their v586 originals (by diff), MonetizationService (428), Main (401), the D17 plan (1,800) and report 186. 18 integration points checked: GardenService, SeasonService, ShopService, ContestService, StandingsService, Satchel, ClientState, Content, Balance, Products, DayMath, SeasonCalendar, schema-guard.mjs, dump-scripts.luau, foreman.json and the schema snapshot. Out of scope: every other v586 script (byte-identical in 4.2, which E1 proves in Studio; reviewed through 183), Drop 5 code (not written yet) and Studio (no call, by instruction).
Completeness: every in-scope file read to its last line, with the counts matched:
- PlayerSchema draft 275/275, PlayerData draft 1,504/1,504;
- MonetizationService 428/428, Main 401/401, d17-save-v4.md 1,800/1,800.
`diff` against the mirror shows only the expected hunks.
Play session: none (no Studio call made)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (report 186's scratch copy of the drafts). The gate reported:
- remote-audit, exploit-lint and content-lint: 0 each;
- schema-guard: v4 over the v3 snapshot 63511b45536c0867, S0-S3 clean;
- Selene 0, StyLua 0.

I re-measured the gate's inputs on disk:
- The sha256-16 of the draft PlayerSchema is caffd607e8eae291.
- The mirror's is 63511b45536c0867, which equals releases/.schema-snapshot.json.
- Importing schema-guard.mjs, hasMigrationFrom(draft, v) is true for 1, 2 and 3, and false for 4 and 5.
- The version regex reads 4, at line 19.

The real gate runs on the written 4.2 at D17 2.1.

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 4)

The two drafts need no change. Every fix below except #5 is text in the D17 plan.

#1 [MEDIUM]: D17's failure path ("D17 part 2 run again") cannot run
Location: T-Interactive/games/giant-pumpkin/drills/d17-save-v4.md:1796 (the "If a step fails" table), with new text to go above :1799 (Rollback). Repo file; no mirror path.
Expected: after a Part 2 FAIL and a fixed draft, the plan gives a path that re-proves the fix.
Actual: Part 2 uses up its own inputs:
- 2A.1's auto-join migrates d17 in the load's own UpdateAsync. On a re-run, E3 (EXPECT F) refuses to carry DevD17Before, and 2A.1's assert errors.
- 2C.1 pays drill-d17-newer-1 into d17n, so EXPECT P4 fails, and the receipt would answer "already in ledger".
- Rule 1.1 forbids reusing a tag.

A failure at E1 d42 (2.0) uses up nothing; every row from 2A.1 on does.
Impact: a Part 2 FAIL on release day (target Sat 24 Oct) stops at the re-run's first check with no written way forward. The team would have to improvise a re-seed of a migrated store under time pressure.
Fix: luau-scripter replaces the row and adds the subsection, in text only. Neither draft changes, so E1's D42 rows and SUMS.d42 stay.
Current code:
```markdown
| 2A.1, 2A.2, 2B.1, 2C.1, 2D.1-2D.6 | 4.2's migration, reconcile or ledger path differs from the blueprint | luau-scripter restores the two v586 Sources (E1 v586 PASS proves it), fixes the draft, and the reviewer and D17 part 2 run again; nothing is published |
```
Replacement code (complete function or block, paste as-is). First, the row:
```markdown
| 2A.1, 2A.2, 2B.1, 2C.1, 2D.1-2D.6 | 4.2's migration, reconcile or ledger path differs from the blueprint | luau-scripter restores the two v586 Sources from src-mirror at 5c17de9 (E1 v586 PASS proves it) and fixes the draft; luau-reviewer re-checks the fix; then D17 runs again from 1.0 on a new tag set (see "Re-running D17" below); nothing is published |
```
Then this subsection, inserted on its own lines right above the `**Rollback.**` paragraph:
```markdown
### Re-running D17

Part 2 cannot run again on d17, d17n and d17m. Its first load has already migrated d17, and 2C.1 has paid drill-d17-newer-1 into d17n, so E3 can no longer carry F or P4, and 1.1 forbids reusing a tag. The same restart applies when an E3 read reports the lock still set after 30 s (a release that Stop cut off): E3 will not carry that store, and the next load would rewrite it.

A re-run therefore starts at 1.0, Part 1 included, on the restored v586 code (E1 v586 must PASS), with the tag set d17b, d17bn and d17bm:

1. Change the tag literals d17 → d17b, d17n → d17bn and d17m → d17bm, messages included, in exactly these places:
   - E2's `local TAG` and its `assert(TAG == ...)` line;
   - E3's `local READ_TAG` and its `assert(READ_TAG == ...)` line;
   - E4's `if tag == ...` line;
   - the `assert(TAG == ...)` line of 1A.1, 1A.2, 1A.4, 1B.1, 2A.1, 2A.2, 2B.1, 2C.1 and 2D.1 to 2D.6;
   - every step's `TAG` and `READ_TAG` setting.

   SEED_V3's `"title":"d17"` and 1A.4's title check stay "d17": they are the profile's title, not a tag.
2. 1.1 must show the three new tags empty.
3. E1's D42 rows and SUMS.d42 take the fixed draft's numbers, as E1 says.
4. The fixture is filed as `drills/fixtures/d17b-v3-profile.json`, with that run's own F and P4.
```
Store-name length check, against the 50-character limit:
- GiantPumpkinPlayer_v1_Studio_d17bn is 34 characters;
- GiantPumpkinRace_fall2026_w5_Studio_d17bn is 41.

#2 [LOW]: 2D.1's new-profile check can pass without looking at the profile
Location: drills/d17-save-v4.md:1421 and :1431-1433
Expected: when the line says PASS, the bullet "the first join on the empty store is New, v4, with fair zeros, pennants {} and bests {}" is proven.
Actual: `newProfileV4 = freshState == "Ready" and (fresh.outcome ~= "New" or freshV4)` passes whenever the first join is not New, for example on a repeat after a chunk error. The line then reads "v4 with fair zeros false", which is easy to miss.
Impact: none on the first run, because 1.1 proves d17m is empty and Part 1 never touches it. On a repeat, the line claims more than it proves. Keep the repeat-safe check, and make the line say when it did not run.
Fix: luau-scripter replaces the third format argument.
Current code:
```lua
	verdict(checks),
	tostring(fresh.outcome),
	tostring(freshV4),
```
Replacement code (complete function or block, paste as-is):
```lua
	verdict(checks),
	tostring(fresh.outcome),
	if fresh.outcome == "New" then tostring(freshV4) else "NOT CHECKED (d17m was not empty: a repeat)",
```

#3 [LOW]: 1A.3 returns no verdict
Location: drills/d17-save-v4.md:913-922
Expected: the plan's rule (Verdicts) that each step chunk returns a line starting with its step id and PASS or FAIL. E2-E4 are utility chunks and return status lines by design.
Actual: 1A.3 returns "1A.3 tend fired ...". Its Expect is left for the reader to check: PrizeLbs 0 → 200, PrizeTendDays 1, PrizeTendsToday 1, PrizeFace 3. 1A.4 proves the stored block, so nothing goes unchecked. But a runner following "On a FAIL: stop" has nothing to stop on at 1A.3.
Fix: luau-scripter computes the verdict from the attributes that SeasonService.publishPlayer sets (SeasonService.luau:798-808). `ReplicatedStorage` is already declared at :886.
Current code:
```lua
return string.format(
	"1A.3 tend fired %.1f studs from Bed %d's TendAnchor | PrizeLbs %s -> %s, PrizeTendDays %s, PrizeTendsToday %s, PrizeFace %s",
	(character:GetPivot().Position - anchor.Position).Magnitude,
	patchIndex,
	tostring(lbsBefore),
	tostring(player:GetAttribute("PrizeLbs")),
	tostring(player:GetAttribute("PrizeTendDays")),
	tostring(player:GetAttribute("PrizeTendsToday")),
	tostring(player:GetAttribute("PrizeFace"))
)
```
Replacement code (complete function or block, paste as-is):
```lua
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

#4 [LOW]: the "The stores" rule undercounts what D17 writes
Location: drills/d17-save-v4.md:38-40
Expected: the rule names every store the drill opens.
Actual: StandingsService takes the same DevStoreTag (StandingsService.luau:982-1018). SeasonService.mirrorPrize (:826-837, called at :950 and :1295) then writes a planted Prize's weight into GiantPumpkinPrize_fall2026_Studio_<tag> through StandingsService.recordPrize (:834 → queueWrite :800 → UpdateAsync :761). That happens at 1A.3's tend and at every later join with a planted block, on d17 and on d17n (1B included, even for the read-only Newer session). The board also reads the week store. These are still `_Studio_d17*` stores, so the Rollback paragraph's glob covers them and nothing live is touched. Only the description is short.
Fix: luau-scripter replaces the bullet.
Current code:
```markdown
- **The stores.** Store mode only, on three Studio drill stores: `GiantPumpkinPlayer_v1_Studio_d17`, `_d17n` and `_d17m`.
  - The launch store `GiantPumpkinPlayer_v1` is never opened: PlayerData refuses it in Studio, and E3 reads only `_Studio_d17*`.
  - Studio's API access must be on.
```
Replacement code (complete function or block, paste as-is):
```markdown
- **The stores.** Store mode only, on three Studio drill stores: `GiantPumpkinPlayer_v1_Studio_d17`, `_d17n` and `_d17m`.
  - StandingsService takes the same DevStoreTag: the Prize race mirror writes a planted Prize's weight into `GiantPumpkinPrize_fall2026_Studio_<tag>` (1A.3's tend, then every join with a planted block, on d17 and d17n), and the board reads its week store. They are `_Studio_` stores too; no live server reads them.
  - The launch store `GiantPumpkinPlayer_v1` and the live race stores are never opened: PlayerData and StandingsService add `_Studio_<tag>` in Studio, PlayerData refuses the launch name there, and E3 reads only `_Studio_d17*`.
  - Studio's API access must be on.
```

#5 [LOW]: the comment on the whole-number map helper does not list bests
Location: ServerScriptService.Services.PlayerData:240-243 in the draft (mirror: src-mirror/ServerScriptService/Services/PlayerData.luau:237-240)
Expected: the helper's comment names the maps it serves.
Actual: it says "(seeds, shopBought, index)", but bests now reconciles through it too (WHOLE_MAP_FIELDS at :115-116). This is a comment only, and PlayerData is not the schema file, so the freeze does not apply.
Fix: luau-scripter makes this change at Drop 5's PlayerData header edit (Q1: the Writers line ships then), not in 4.2. That keeps 4.2's reviewed bytes, D17's D42 rows and SUMS.d42. The rewrapped lines measure 94, 99, 100 and 22 columns.
Current code:
```lua
-- A reconciled whole-number map (seeds, shopBought, index): every non-empty string key whose value
-- is a finite number is kept, unknown Ids included, and clamped to max(0, floor(x)); a non-string
-- key, a non-number, NaN or +-inf is dropped. A missing or non-table map becomes {}. One warning
-- per change.
```
Replacement code (complete function or block, paste as-is):
```lua
-- A reconciled whole-number map (seeds, shopBought, index, bests): every non-empty string key
-- whose value is a finite number is kept, unknown Ids included, and clamped to max(0, floor(x)); a
-- non-string key, a non-number, NaN or +-inf is dropped. A missing or non-table map becomes {}. One
-- warning per change.
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, through MonetizationService.grantReceipt (src-mirror MonetizationService.luau:237-282), unchanged in 4.2.
  - Clients only prompt (Satchel.luau:271-278).
  - On v586 the client prompts a developer product only while DataState is Ready (Satchel.luau:275), so a migrated player on a v586 server cannot start one.
- ProcessReceipt count: 1, at MonetizationService.luau:385. I grepped the mirror and the drafts with D17 E1's own pattern; the drafts add none.
- PolicyService: not applicable. There are no paid random items and no trading (MonetizationService.luau:13), and 4.2 adds none.
- Free text between players: none. The game creates no TextBox; LoadingScreen.client.luau:1148 only reads GetFocusedTextBox, for the chat bar. 4.2 adds no UI.
- Client-supplied amount/reward/position/outcome: none.
  - 4.2 adds no remote and changes no handler.
  - D17's only client action is the real Season_Tend, with no payload.

VERIFIED CORRECT:

- **Security:**
  - 4.2 adds no remote, handler, require, Instance or connection.
  - MonetizationService is not in the drafts (14,080 bytes, djb2 2016259987, the same as D17 E1's row).
  - PlayerData's receipt path is byte-identical to v586: reconcileReceipts :224-238, waitForWritable :1153-1165 and saveNow :1171-1198 in the draft. The diff shows only the four hunks: SET_FIELDS, WHOLE_MAP_FIELDS, the seed comment with SEED_NESTED_FIELDS, and devSession.
  - Every Dev attribute that v586 reads is Studio-gated: PlayerData :700, :1108, :1458-1463; StandingsService :983-996; SeasonService :1472-1475; MonetizationService :130; ContestService :468. A D17 attribute left in the place, or an Alt+P during Part 2, changes nothing on a live server.

- **Data, the migration:**
  - The PlayerSchema diff is purely additive:
    - SCHEMA_VERSION 3 → 4 (:19);
    - the FairCard, FairGuess, FairDucks and Fair types (:65-87);
    - three Profile fields (:110-112);
    - emptyFair (:153-176);
    - three DEFAULTS rows (:220-222);
    - MIGRATIONS[3] (:252-267).

    MIGRATIONS[1] and [2] are byte-identical.
  - MIGRATIONS[3] replaces only a non-table fair, pennants or bests, using emptyFair() or {} literals. Those are fresh on every call: DEFAULTS.fair is frozen by deepFreeze (:270) and never referenced. It then sets SCHEMA_VERSION 4 and returns old. It is additive and idempotent: run on a v4 value, it changes nothing.
  - It runs on the transform's deep copy (PlayerData:651, `deepCopy(old)`), so a retried transform never mutates UpdateAsync's input.
  - v1 and v2 saves reach v4 in one load: `while at < SCHEMA_VERSION` (:653-673) runs [1], [2] and [3] in turn. A non-table result is Failed and never written (:663-670). The acquire loop is byte-identical to v586.

- **Data, reconcile and the lists:**
  - reconcileTable (:265-306) matches SET_FIELDS, RECEIPTS_FIELD and WHOLE_MAP_FIELDS by key name at every depth.
  - No v4 DEFAULTS key below the top level uses a list name. The nested keys are:
    - slots.s1-s5.{crop, plantedAt, growthSec, accruedAt, waterReadyAt, instantGrows};
    - records.*, daily.{lastDay, tile}, contest.* and season.*;
    - fair.{card, guess, ducks} and their 13 numbers.
  - pennants goes to reconcileSet: only string keys with the value true survive.
  - bests goes to reconcileWholeMap: values are finite, floored and clamped at 0; a 0 is kept; an empty key is dropped.
  - fair goes to the nested-table branch, and each child to the number branch (finite, whole, ≥ 0). Missing children are zero-filled with a warning, so PlayerData.update will refuse a Drop 5 mutator that writes a fractional, negative or non-number value.
  - mergeSeed (:339-383) copies seed.fair's card, guess and ducks blocks whole, replaces bests and merges pennants, exactly as the new comment at :117-122 says.
  - devSession (:1377-1403) adds fair only (Q2).

- **Data, the v586 side** (mirror PlayerData). A v4 save is never written by v586:
  - At :626-632, version 4 is above 3, so the profile is reconciled for display, the outcome is Newer and the transform returns `nil, nil`. This happens before the lock check, so no write and no lock.
  - :787-798 makes the session unwritable.
  - :850-854 markReady sets "Unsaved" and sends the NotSaved notice.
  - :958 starts no autosave for it.
  - :882-886 saveTransform refuses.
  - :1009 the release saves only a writable session.
  - :1064-1072 update returns false.
  - :1332 dev SaveNow answers "refused".

  Receipts:
  - waitForWritable (:1150-1162) returns false at once for a resolved, unwritable session (isStillLoading :1137-1145).
  - grantReceipt then answers NotProcessedYet (MonetizationService.luau:242-244), and the ledger is never touched.

  Takeover and rollout:
  - A v586 session whose lock a 4.2 server took over cannot overwrite the v4 either: its saveTransform needs its own lockId (:888-894, SAVE_LOST).
  - The server restart after Alt+P (185:649) closes the mixed-fleet window in which a migrated player could play Unsaved on a v586 server.

- **Data, Q3 confirmed.** These are all the profile fields a load can move, following Main's joinData (Main.server.luau:169-195):
  - **GardenService.onJoin → settle** (GardenService.luau:913-928), repeated every Garden.TickSeconds (5) (:1598-1610) and at leave (:1564-1567): every planted slot's growthSec and accruedAt, and lastSeen.
  - **GardenService.onJoin → scheduleTutorialDone** (:987-1005, called at :1550): tutorialStep goes from Replanted (5) to DoneStep (6) after Tutorial.DoneDelaySeconds (4). Only when the save sits at 5.
  - **ShopService.onJoin → checkNeverStuck** (ShopService.luau:184-215): seeds[FreeSeedCropId] = 1. Only with coins below FreeSeedBelowCoins (20), no seed held and nothing planted.
  - **SeasonService.onJoin → settle(t, true)** (SeasonService.luau:858-892, :1265-1298), plus the clock pass every Season.CheckSeconds without the missed days (:1214-1239):
    - the missed days move season.lbs and season.accruedDay, only from the second UTC day after the last tend (:359-366);
    - a due finale also moves finaleAt, finaleLbs, keepsakes[<id>] and coins (:400-422);
    - a rollover once a newer season opens resets the whole block, keeping the face (:426-437).
  - MonetizationService.onJoin (:121-161), ContestService.onJoin (:397-404) and StandingsService write no profile field.
  - **Never moved by a load:**
    - daily: only Gift_Claim (ShopService.luau:309-359);
    - contest: only ContestService.grant at a round's end, for an entrant (:215-262). Rejoin's leave removes the entry (:408-421).
    - records, index, goldenDone, rowsPaid, shopWindow, shopBought, slotsBought, growTokens, receipts and title: only player actions or grants. title has no writer in v586.

  The GM's list (lastSeen, slots.s2.growthSec and accruedAt, season.lbs and accruedDay) is complete for D17's profiles:
  - d17 and P4 have one planted slot (s2), tutorialStep 6 and 10,613 coins with seeds held, and season 1's block: open from Fri 23 Oct 16:00 UTC, finale Sat 28 Nov 18:00 UTC, no newer row.
  - d17m's d10 and d12 profiles have only s2 planted, tutorialStep 6 and an unplanted block.

  A drill on any other profile adds the conditional rows above.

- **Data, the freeze:**
  - schema-guard hashes the full text (schema-guard.mjs:70-71), so every comment must hold for v4's whole life. They do:
    - the types match the blueprint's Player Data text;
    - Balance.FairCard.Holes and Content.FairGames are the blueprint's Config and Content names (:781, :816);
    - FairCardService, GuessService and DucklingService are all MUST (:1433), and they are the blueprint's writers (:916-922);
    - fullDays no longer names S6's tunables;
    - "shipped first and alone as Drop 4.2" is true by the time the v4 snapshot is taken, which happens after 4.2 is verified live (185:538).
  - One contract for Drop 5 to keep (not a 4.2 fix): bit g-1 of `punched` is Content.FairGames[g]. FairGames rows are therefore append-only. A reorder at a release would misread that day's punches, which card.day resets daily.

- **Memory and lifecycle:**
  - The drafts add data and list entries only.
  - PlayerSchema returns deepFreeze({...}) (:270-274).
  - PlayerData's session lifecycle (load, markReady, autosave, release, closeAll) is byte-identical.

- **Cross-system:**
  - Only PlayerSchema and PlayerData mention SCHEMA_VERSION. No script reads or writes fair, pennants or bests.
  - No script iterates the profile root: GardenService reads DEFAULTS.slots (:1725) and SeasonService clones DEFAULTS.season (:433). The client sees attributes only.
  - Numbers re-measured on disk:
    - drafts: PlayerSchema 9,233 bytes, djb2 2713813554, 275 lines; PlayerData 49,192, 3294303523, 1,504 lines. Neither has a CR byte or a BOM.
    - mirror: PlayerSchema 6,543, 2905333482; PlayerData 48,877, 2945280752.
    - manifest: 53 scripts, djb2 sum 108,987,993,995. D17 E1's 53 V586 rows equal the manifest row for row, and SUMS.d42 = 109,145,496,838.
    - fixtures: SEED_V3 is 1,284 bytes, djb2 3448612625: the d12 values plus SCHEMA_VERSION 3, season, keepsakes and title. D12 is 1,084, 428300354, and both D10 copies are 1,002, 1927532104. D12 and D10 equal the committed d12 and d10 fixture files.
    - D17 itself: 79,662 bytes, djb2 4572774.
  - E1's 14 services are the same 14 as dump-scripts.luau (:29-44).
  - D17's expected strings and values match the code:
    - Receipt answers with decision.Name, plus " (already in ledger)" (MonetizationService.luau:410-412);
    - dev SaveNow answers saved, refused or busy (PlayerData:1327-1354), and FailNext answers "failing next 2";
    - the attribute names match Content.luau (:1269-1271, :1378, :1399-1405);
    - CoinsS is 3,000 (Products.luau:58-60);
    - TendBaseLbs is 200, which equals dayGain(1) (SeasonCalendar.luau:280-285);
    - AutosaveSeconds 60 is above the 55-s "early" bound;
    - RetryAttempts 3 with RetryBaseSeconds 1 gives 2D.3 about 3 s of retries, against its ≥ 2.5 s check.

- **D17, correct and safe** (apart from #1 to #4):
  - **Place assert:** in E1-E4, the prelude and 1A.3. A body refuses to run without the prelude.
  - **E2:** the house DevPlayLock rule. It refuses in play and with any foreign Dev* attribute (a leftover DevSeasonClock, DevDayOffset, DevOwnedPasses or DevSeedJson stops it), and it sets only "Store" and a d17 tag.
  - **Stores:** PlayerData refuses the launch store in Studio (draft :485-489), and E3 builds its store name from a tag it asserts. E3 never writes; it waits for a stopping server's lock to clear and carries only on EXPECT. Its canonical djb2 does not depend on key order or on {} versus [].
  - **E4:** removes only D17's own attributes and its own lock, then scans 7 services.
  - **PASS lines:**
    - 1A.1: the stored value equals the seed exactly;
    - 1B.1: the store equals P4 with no lock and no ledger entry, and the session is Newer, Unsaved, SaveNow refused, the receipt NotProcessedYet;
    - 2A.1: (b) is always exact; (a) is exact before the first autosave;
    - 2A.2: only the settle fields move;
    - 2B.1: Loaded and unchanged. A loop that ran past v4 would hit MIGRATIONS[4] = nil and fail `loaded`. "Does not migrate" itself is the code's `while at < SCHEMA_VERSION`, and because [3] is idempotent no drill could tell a re-run of it apart;
    - 2C.1: pays once, and not twice;
    - 2D.1 and 2D.2: every old field equal, and the added keys exact;
    - 2D.3: waits at least 2.5 s, then pays once;
    - 2D.4: matches reconcile (412.6 → 412; −5 → 0, kept; "high" and the false or "yes" pennants dropped);
    - 2D.5: matches mergeSeed;
    - 2D.6: the v5 value is exact and never written.
  - **Q4's chain is sound:** 2A.1 proves that 4.2's write equals predictV4(F) exactly. v586's Newer check runs before its lock check, so the real write's _lock and settle moves cannot change what v586 does.
  - **Rollback:** the drill writes only `_Studio_d17*` stores and ServerStorage attributes, and E4 removes the attributes. Restoring v586 means the mirror's two Sources at 5c17de9, with E1 v586 as proof. Only the re-run is broken (#1).

- **Conventions:**
  - --!strict is on line 1 of both drafts, and they are StyLua-formatted.
  - The only new literals are the schema's zero defaults and the target version, following the [1]/[2] pattern.
  - Types checked by hand: DEFAULTS: Profile carries fair, pennants and bests, and emptyFair(): Fair matches FairCard, FairGuess and FairDucks field for field.

- **Not confirmed:**
  - Luau's strict type check of the two modules. There is no analyzer here and no Studio call was allowed. Run Script Analysis on both right after the write on Fri 23 Oct, at the re-check of the code as written.
  - Everything D17 proves at runtime (not run yet).
  - That Studio's Stop clears _lock within E3's 30-s wait (the D12 precedent did). If not, #1's subsection covers the restart.
  - Roblox re-sending a NotProcessedYet receipt at the next join. That is platform behaviour; D17 simulates the retry with the same PurchaseId.

WAITING ON AIDEN:
- None new. Drop 4.2's live_publish ask (2026-10-18) stands. The schema change is additive, approved (decision 13) and drilled, so it is not one I am unsure of. Nothing suggests the live v586 is exploitable.

FIX ORDER: #1, #2, #3 and #4 together, in one edit of drills/d17-save-v4.md. That is text only: neither draft changes, so E1's D42 rows and SUMS.d42 stay, while report 186's D17 numbers (79,662 bytes, djb2 4572774) change. Then a focused paper re-check of that file. #5 rides with Drop 5's PlayerData header edit. The drafts themselves PASS as written.

VERDICT: NEEDS FIXES
