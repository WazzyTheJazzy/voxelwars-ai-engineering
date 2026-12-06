=== GAME MASTER DATA DRILLS (cycle 10, Build Order M3 step 7a) ===
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST, placeId 111785691949117)
Run by: a general-purpose agent acting for the Game Master (DevHooks calls, read-only reads), 2026-09-28.
Setup:
- One play session on the Memory store.
- Pre-check in Edit: `attrs=[] devhooks=false`.
- Every read showed `mode=Memory`. No DataStoreService call was made and no real store was opened.
- Client RenderStepped: 31/s.

DRILLS: 9/9 PASS
- D1 Fresh start: PASS.
  - `mode=Memory data=Ready`, HarborBlue/Canvas/Gull/Crew, `parts=175 welds=170 motors=4 owner=server`, `tutStep=1 tut=false fight=false`, health 100/100.
  - Equip is a RemoteEvent and there is no buy remote. Ai_1 has no FigureheadId and no Emblem.
  - Client: TutorialPanel visible at "1/8", beacon off.
  - The 10 s bound was not timed in this run. The scripter's run measured under 5 s.
- D2a Rejoin {tutorialComplete, not fight}: PASS.
  - Ready at +0.20 s: `tutStep=9 tut=true fightStep=1 fight=false course=true gate=4 sunkAttr=0`.
  - Client: "1/5", GuideCue World:Gangplank, beacon off.
- D2b Rejoin {fightComplete}: PASS.
  - Ready at +0.20 s: `fightStep=6 fight=true`.
  - Client after 1 s: TutorialPanel hidden, GuideCue Off, beacon on, Toast hidden.
  - The scripter-a LOW #1 client reads are resolved by part B.
- D3 Persistence on the Memory store: PASS.
  - Seeded CoralRed/Sunset/Dolphin/Star: `port=d9534f sail=f6b38a figId=Dolphin flagId=Star emblem@0,42.5,0 parts=176 welds=171 motors=4 owner=server`.
  - Respawn: a new ship at the same berth at +0.01 s, same look.
  - The no-seed Rejoin gives the same look.
  - PeekStore holds the look and both flags. `_lock.id` equals the new Session lockId and differs from the noted one.
- D4 Refusals: PASS. Client-fired (9,1), (1,99), (1.5,1), ("1",1), (0/0,1) and (1,3) with the panel closed left the loadout unchanged.
- D5 Failed load and recovery: PASS.
  - FailNext 3 then Rejoin gives `data=Unsaved` at +3.2 s with the default look, `writable=false outcome=Failed`, and SaveNow "refused".
  - PeekStore keeps D3's look and progress, with no `_lock`.
  - The next Rejoin reads Ready with CoralRed/Sunset/Dolphin/Star.
- D6 A missing lock: PASS.
  - SeedLock -1 then SaveNow gives "refused" and `data=Unsaved`. PeekStore has no `_lock` and the D3 look.
  - Rejoin gives Ready, with the lock equal to the Session lockId.
- D7 Fresh foreign lock: PASS.
  - Loading at +5 s and +20 s, Ready at +25.33 s.
  - `_lock.id` is the session's, not "dev-foreign".
  - Console: "release refused … lock missing or taken", then "took over a held lock".
- D8 Stale lock: PASS. Ready at +0.13 s; the lock equals the Session lockId.
- D8b Malformed lock: PASS.
  - Ready at +0.14 s; console "malformed lock …; taken as stale".
  - `_lock` is a table whose id equals the Session lockId.

Console (complete, read after the stop): only the intended warns.
- the Memory mode line;
- 3 FailNext tries and the Failed line;
- "lock missing or taken";
- "release refused" ×3;
- "took over a held lock";
- "malformed lock".
There was no script error. Health read 100/100 at every snippet.

End state: play stopped, Studio in Edit, and ServerStorage has no attributes and no DevHooks.
Note: `ownedCosmetics` holds only the defaults after a seed. That is expected: M3's ownership rule counts price-0 rows as owned (Decision 1).
