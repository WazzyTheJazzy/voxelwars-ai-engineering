=== CYCLE 10 ROUND 3 PATCHES ===

### S1 — Header scope names the regression call (finding 3)
<<<<<<< FIND
- the M3 walkthrough (Game Master data drills, a computer-player part on the Memory store, and a DataStore rejoin part) and the kid-safety proof.
=======
- the M3 walkthrough (Game Master data drills, a computer-player part on the Memory store, a DataStore rejoin part, and the unseeded M1 + Fight regression) and the kid-safety proof.
>>>>>>> REPLACE

### S2 — Script count in Cycle 10 changes (finding 8)
<<<<<<< FIND
- Scripts go from 26 to 31.
=======
- Scripts go from 26 to 31 (32 with the ui-designer's ShipwrightGui UIAnimations).
>>>>>>> REPLACE

### S3 — Decision 5 write schedule includes the milestone save (finding 7)
<<<<<<< FIND
   - The store is written at join, every `Data.AutosaveSeconds`, on leave, and in BindToClose.
=======
   - The store is written at join, every `Data.AutosaveSeconds`, on leave, and in BindToClose. It is also written on the next autosave tick after tutorialComplete or fightComplete first turns true (PlayerData.update).
>>>>>>> REPLACE

### S4 — Decision 6: release never waits for an autosave (findings 1 and 10)
<<<<<<< FIND
A missing lock counts as taken. A release waits for any autosave still running.
=======
A missing lock counts as taken. A release marks the session releasing and makes its one final write (`_lock = nil`) at once. It never waits for a running autosave, and a late autosave finds no lock and cancels.
>>>>>>> REPLACE

### S5 — Decision 12 names both gated computer-player calls (finding 3)
<<<<<<< FIND
    - computer-player Part A plays the kid path on the Memory store, as a seeded returning player, and is the gate's win signal.
    - Part B proves a real Stop and Play rejoin on a Studio DataStore.
=======
    - computer-player Part A plays the kid path on the Memory store, as a seeded returning player. It is one of the gate's two win signals.
    - Part B proves a real Stop and Play rejoin on a Studio DataStore.
    - computer-player call 3 replays M1 steps 1-10 and the Fight walkthrough, unseeded, on the Memory store (Build Order M3 step 7g). The quality gate needs its `Level completed: yes` as well as Part A's.
>>>>>>> REPLACE

### S6 — DevHooks Rejoin reports a refused seed (finding 5)
<<<<<<< FIND
      - if a seed is given, it then calls `PlayerData.dev("Seed", player.UserId, seedJson)`;
      - then it calls `join(player)` and returns `"started"`. By then DataState reads "Loading" or already a loaded value.
=======
      - if a seed is given, it then calls `PlayerData.dev("Seed", player.UserId, seedJson)`. If Seed returns anything but "seeded" (for example "locked" while a well-formed foreign lock is stored), Rejoin still goes on;
      - then it calls `join(player)`. It returns `"started"`, or `"started (seed " .. result .. ")"` when a seed was given and Seed did not return "seeded". By then DataState reads "Loading" or already a loaded value.
>>>>>>> REPLACE

### S7 — Budget wait runs once per withRetry run (finding 16)
<<<<<<< FIND
  - In DataStore mode, when `DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync)` is 0, wait `Data.BudgetWaitSeconds` first, within the same deadline.
=======
  - In DataStore mode, a withRetry run reads `DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync)` once, before its first attempt. If it is 0, the run waits `Data.BudgetWaitSeconds` within the same deadline. That wait happens at most once per withRetry run, never before each attempt (Balance, invariant 2).
>>>>>>> REPLACE

### S8 — Left path: best-effort unlock whenever a store resolved (finding 12)
<<<<<<< FIND
  - if this load holds the lock, it clears the lock with one `unlockTransform` write, which never writes profile data;
=======
  - if a store resolved, it makes one best-effort `unlockTransform` write, whether or not it knows it holds the lock (an errored attempt may have committed our lock after its reply was lost). unlockTransform only ever clears this session's own lockId, so the write is always safe. It never writes profile data;
>>>>>>> REPLACE

### S9 — reconcile returns its warnings and never warns inside a transform (finding 11)
<<<<<<< FIND
- **reconcile(raw): Profile** returns a new table and never mutates `raw`:
  - a DEFAULTS field that is missing or of the wrong type comes from a deep copy of DEFAULTS (warn once per field);
  - a number field that is not a number, or is NaN or ±inf, takes the default. A finite number is clamped to `math.max(0, math.floor(x))`, with one warning if that changed it, so a stray fraction never zeroes a counter such as M4's doubloons;
=======
- **reconcile(raw): (Profile, { string })** returns a new table and a list of warnings for what it changed. It never mutates `raw` and never warns itself, so it is safe inside a transform:
  - inside a transform (acquire's Loaded, seeded New and Newer paths, and dev Seed), the list goes into an outcome upvalue that is reset at the transform's top. After UpdateAsync returns, the caller warns the last run's list once;
  - `update`, which is not a transform, warns the list directly;
  - a DEFAULTS field that is missing or of the wrong type comes from a deep copy of DEFAULTS (one list entry per field);
  - a number field that is not a number, or is NaN or ±inf, takes the default. A finite number is clamped to `math.max(0, math.floor(x))`, with one list entry if that changed it, so a stray fraction never zeroes a counter such as M4's doubloons;
>>>>>>> REPLACE

### S10 — release body in xpcall; the count and the session always unwind (finding 13)
<<<<<<< FIND
  - it increments `_releasing[player.UserId]` when it starts and decrements it when it returns (nil at 0).
=======
  - it increments `_releasing[player.UserId]` when it starts. The body after the increment runs in `xpcall`, and an error warns with the traceback. Whatever the result, release then decrements `_releasing[player.UserId]` (nil at 0) and drops the session if `_sessions[player]` is still this session.
>>>>>>> REPLACE

### S11 — When release returns (finding 14)
<<<<<<< FIND
  - then the session is dropped. release returns only after the lock is cleared, or after the load resolved without one.
=======
  - then the session is dropped. release returns once its final save (or its wait for a loading session) has resolved: the lock is cleared, the save is refused ("lost", warned), or the save failed after withRetry (warned). It never retries past withRetry and never loops until the lock clears, so a DevHooks Rejoin that awaits it always returns and `_releasing` always falls back.
>>>>>>> REPLACE

### S12 — dev SaveNow keeps one save at a time (finding 15)
<<<<<<< FIND
  - `"SaveNow", player`: returns "refused", with no store call, when the session is not writable. Otherwise it runs one save of that session now, with the autosave transform, and returns "saved" or "refused" (lock missing or taken). It returns "no session" when that Player has no session.
=======
  - `"SaveNow", player`: returns "refused", with no store call, when the session is not writable. It returns "busy", with no store call, while `session.saving` or `session.releasing` is set. Otherwise it sets `session.saving` for its run, exactly like an autosave thread, runs one save of that session now with the autosave transform, and returns "saved" or "refused" (lock missing or taken). It returns "no session" when that Player has no session. So one save runs at a time per session, SaveNow included.
>>>>>>> REPLACE

### S13 — M4 saveNow inherits the rule (finding 15)
<<<<<<< FIND
one per key per `Data.AutosaveSeconds` window at most, and re-states it)
=======
one per key per `Data.AutosaveSeconds` window at most. Like dev SaveNow, it never starts a store call while `session.saving` or `session.releasing` is set, and M4 decides whether such a save queues. M4 re-states it)
>>>>>>> REPLACE

### S14 — Invariant 2 counts the budget wait once (finding 16)
<<<<<<< FIND
(25 > 5 + 3 + 15)
=======
(25 > 5 + 3 + 15; the budget wait runs at most once per save, before its first attempt)
>>>>>>> REPLACE

### S15 — BudgetWaitSeconds row (finding 16)
<<<<<<< FIND
a save waits 5 s when the UpdateAsync budget is empty |
=======
a save waits 5 s, once, before its first attempt, when the UpdateAsync budget is empty |
>>>>>>> REPLACE

### S16 — Player Data Store: Team Test is live (finding 18)
<<<<<<< FIND
  - Studio uses the in-memory store, or `HoldFastPlayer_v1_Studio_<tag>` in its Store mode. It never uses the launch store (PlayerData, Mode).
=======
  - Studio uses the in-memory store, or `HoldFastPlayer_v1_Studio_<tag>` in its Store mode. It never uses the launch store (PlayerData, Mode).
  - Team Test (Test > Team Test in a Team Create place such as HOLD FAST) counts as a live server. `RunService:IsStudio()` is false on its server, so it uses the stage universe's `HoldFastPlayer_v1` and ignores every Dev attribute. Nobody runs Team Test on HOLD FAST; M3 tests use local Play only (Risk, "Studio writes").
>>>>>>> REPLACE

### S17 — Left outcome wording (finding 12)
<<<<<<< FIND
mid-load. The lock is cleared.
=======
mid-load. A best-effort unlockTransform write clears our lock if it is stored.
>>>>>>> REPLACE

### S18 — Player Data write schedule (finding 7)
<<<<<<< FIND
The store is written only at join (the acquire), every `Data.AutosaveSeconds`, on leave (after the despawn) and in BindToClose.
=======
The store is written only at join (the acquire), every `Data.AutosaveSeconds`, on leave (after the despawn), in BindToClose, and on the next autosave tick after tutorialComplete or fightComplete first turns true (PlayerData.update).
>>>>>>> REPLACE

### S19 — Scripter verify names D8b (finding 6)
<<<<<<< FIND
       - the data drills D1-D8 (PLAY-TEST WALKTHROUGH
=======
       - the data drills D1-D8b (PLAY-TEST WALKTHROUGH
>>>>>>> REPLACE

### S20 — Reviewer release bullet (findings 13, 14, 15, 16)
<<<<<<< FIND
       - release sets `session.releasing` and saves at once, never waiting for an autosave, but it waits for a loading session's load;
=======
       - release sets `session.releasing` and saves at once, never waiting for an autosave, but it waits for a loading session's load. Its body after the `_releasing` increment runs in xpcall. Whatever the result, it decrements `_releasing` and drops the session if it is still ours. It returns once its final save has resolved (cleared, refused or failed) and never loops until the lock clears;
       - one save at a time per session: dev SaveNow returns "busy" while `session.saving` or `session.releasing` is set, and the withRetry budget wait runs at most once per run;
>>>>>>> REPLACE

### S21 — Reviewer Left-path bullet (finding 12)
<<<<<<< FIND
the leaving or superseded load clears its lock;
=======
the leaving or superseded load makes one best-effort unlockTransform write whenever a store resolved;
>>>>>>> REPLACE

### S22 — Reviewer transform bullet: reconcile never warns (finding 11)
<<<<<<< FIND
side-effect free (no Instance, attribute, remote or warn),
=======
side-effect free (no Instance, attribute, remote or warn; reconcile never warns, and callers warn its returned list once, outside any transform),
>>>>>>> REPLACE

### S23 — Step 7a names D8b (finding 6)
<<<<<<< FIND
     - a. **Game Master: data drills D1-D8**,
=======
     - a. **Game Master: data drills D1-D8b**,
>>>>>>> REPLACE

### S24 — Probe store name at step 7d (finding 17)
<<<<<<< FIND
Re-run the read-only DataStore probe (a GetAsync on a never-written key).
=======
Re-run the read-only DataStore probe: `pcall` a GetAsync of key `probe` on `DataStoreService:GetDataStore("HoldFastPlayer_v1_Studio_probe")`, never on HoldFastPlayer_v1 (Decision 7).
>>>>>>> REPLACE

### S25 — Step 7g round budget (finding 9)
<<<<<<< FIND
exactly as in cycle 9: round budget 110, wall clock 75 min.
=======
as in cycle 9, plus the reads below: round budget 116, wall clock 75 min. That is cycle 9's 110 (M1 45, M2 to the step-6 proof 35, M2 steps 7-9 30; PLAY-TEST WALKTHROUGH, cycle 9) plus 6 for the added reads: M1 45; M2 to the proof 37 (the Burst read and the Session call); M2 steps 7-9 34 (one Log check and three beacon reads, one each at steps 7, 8 and 9).
>>>>>>> REPLACE

### S26 — Burst read moves after the spar chunk (finding 2)
<<<<<<< FIND
         - M1 step 10, Client, within 2 s of CourseComplete: `Workspace.Map.BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment:FindFirstChild("Burst")` exists, and so does the FlagRight one. ShipVisuals creates them only on a finish it bursts, so they prove that the DataState guard lets a live finish through.
=======
         - Fight step 1, Client, right after the spar chunk returns "spar reached" (never before it, because the cycle-9 rule runs the spar chunk first): `Workspace.Map.BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment:FindFirstChild("Burst")` exists, and so does the FlagRight one. ShipVisuals creates them only on a finish it bursts, which proves that the DataState guard lets a live finish through. It reuses them and never destroys them (ShipVisuals.client.luau:439-452), so no time window is needed. The FinishGate at (0, 10, -600) is about 430 studs from Sparring.Center, inside StreamingTargetRadius 1024. If the FinishGate has not streamed in, the read is inconclusive (a LOW note), not a miss.
>>>>>>> REPLACE

### S27 — Step 8: the STUDIO.md Team Test risk line (finding 18)
<<<<<<< FIND
     - decisions.md: schema v1 gains `fightComplete`
=======
     - STUDIO.md Open risks: "Team Test on HOLD FAST is a live server (IsStudio false on its server) and writes HoldFastPlayer_v1; M3 tests use local Play only."
     - decisions.md: schema v1 gains `fightComplete`
>>>>>>> REPLACE

### S28 — Dev call signatures (findings 4, 5, 15)
<<<<<<< FIND
  - `Invoke("Rejoin", p.Name, seedJson?)`, which returns "busy" while DataState is Loading;
  - `Invoke("Respawn", p.Name)`, which returns "busy" while the character is seated, at the helm, at a cannon or aboard;
  - `Invoke("SeedLock", p.UserId, ageSeconds)`, where -1 clears the stored lock;
  - `Invoke("FailNext", n)`;
  - `Invoke("SaveNow", p.Name)`;
  - `Invoke("PeekStore", p.UserId)`;
  - `Invoke("Session", p.Name)`.
- `Rejoin` returns "started". Then poll the Loadout snippet until it reads `data=Ready` or `data=Unsaved`.
=======
  - `Invoke("Rejoin", p.Name, seedJson?)`, which returns "busy" while DataState is Loading or while another Rejoin or Respawn is running (`_devBusy`);
  - `Invoke("Respawn", p.Name)`, which returns "busy" while another Rejoin or Respawn is running (`_devBusy`), or while the character is seated, at the helm, at a cannon or aboard;
  - `Invoke("SeedLock", p.UserId, ageSeconds)`, where -1 clears the stored lock and -2 writes the malformed lock "junk" (drill D8b);
  - `Invoke("FailNext", n)`;
  - `Invoke("SaveNow", p.Name)`, which returns "busy" while a save or release of that session is running;
  - `Invoke("PeekStore", p.UserId)`;
  - `Invoke("Session", p.Name)`.
  - SaveNow and Session return "no player" when the name is not a Player in the game.
- `Rejoin` returns "started". When a seed is given, any other text (for example "started (seed locked)") means the seed was not written: the drill did not run, and its reads are not findings. Then poll the Loadout snippet until it reads `data=Ready` or `data=Unsaved`.
>>>>>>> REPLACE

### S29 — Drill severities grade D8b (finding 6)
<<<<<<< FIND
(D3, D5, D6 and D7 are HIGH)
=======
(D3, D5, D6, D7 and D8b are HIGH)
>>>>>>> REPLACE

### S30 — Part A header (finding 3)
<<<<<<< FIND
**Steps, Part A (computer-player call 1; Memory store; the gate).**
=======
**Steps, Part A (computer-player call 1; Memory store; one of the two gated calls, with Build Order M3 step 7g).**
>>>>>>> REPLACE

### S31 — Risk: Team Test writes the launch store (finding 18)
<<<<<<< FIND
No Studio session writes the launch store, and every M1 and M2 walkthrough starts fresh.
=======
No local Studio Play session writes the launch store, and every M1 and M2 walkthrough starts fresh. Team Test is the exception: its server counts as live (IsStudio is false) and uses `HoldFastPlayer_v1`. Nobody runs Team Test on HOLD FAST; M3 tests use local Play only (STUDIO.md Open risks, Build Order M3 step 8).
>>>>>>> REPLACE

### S32 — waiting_on_aiden #9 note: probe store name (finding 17)
<<<<<<< FIND
Before Part B, the Game Master re-runs the read-only probe.
=======
Before Part B, the Game Master re-runs the read-only probe: a `pcall` GetAsync of key `probe` on `HoldFastPlayer_v1_Studio_probe`, never on HoldFastPlayer_v1.
>>>>>>> REPLACE

=== DECISION SUMMARY ===
All 32 FIND strings were checked against the installed gamemaster/architecture.md, and each occurs exactly once. They are ordered by line: 11, 651, 672, 677, 701, 1049, 2417, 2444, 2458, 2498, 2503, 2519, 2679, 2894, 2895, 3031, 3055, 3063, 5479, 5492, 5495, 5496, 5556, 5559, 5564, 5566, 5578, 6915, 6968, 6970, 7237, 7312.

**Folded in full:**
- **Findings 1 and 10** (same line): S4. Decision 6 now matches the release (2501), the Player Data session lock (3061), the Risk text (7229) and invariant 2.
- **Finding 2**: S26, with one correction. The FinishGate (0, 10, -600) is about 430 studs from Sparring.Center (-360, -360), not 283. That is still inside StreamingTargetRadius 1024. The mirror (ShipVisuals.client.luau:439-452) confirms the Burst emitter is reused and never destroyed.
- **Finding 3**: S1, S5 and S30.
- **Finding 4**: S28.
- **Finding 5**: S6 and S28. A seeded Rejoin that reads anything but "started" voids the drill instead of producing a false scripter finding.
- **Finding 6**: S19, S23 and S29.
- **Finding 8**: S2.
- **Finding 9**: S25. The 116-round split is written in step 7g. Line 5821 is the cycle-9 record, so it stays as history and 7g cites it.
- **Finding 11**: S9 and S22. reconcile returns `(Profile, { string })` and never warns. Transforms stash the list in their reset outcome upvalue, the caller warns after UpdateAsync, and `update` warns directly.
- **Finding 12**: S8, S17 and S21. unlockTransform only clears our own lockId, so an unconditional best-effort write is safe.
- **Finding 13**: S10 and S20.
- **Finding 14**: S11 and S20.
- **Finding 15**: S12, S13, S20 and S28. SaveNow returns "busy" while a save or release is running. M4's saveNow inherits the rule, and M4 decides whether a busy save queues.
- **Finding 16**: S7, S14, S15 and S20. The budget wait runs at most once per withRetry run, so the worst case stays at 23 s, under LockWaitSeconds 25.
- **Finding 17**: S24 and S32. The probe uses `HoldFastPlayer_v1_Studio_probe`, which matches the `_Studio_` suffix and tag pattern, so Studio never names the launch store.
- **Finding 18**: S16, S27 and S31. This is a procedural control. No script API can tell a Team Test server from a live one, so no code change is possible. The Game Master adds the STUDIO.md Open risks line in step 7, as S27 records.

**Finding 7: folded in part.**
- Folded: 672 (S3) and 3063 (S18).
- Rejected at 2678 (the Shipwright_Equip row). An equip never changes tutorialComplete or fightComplete, and the milestone write is itself an autosave tick. So "autosave, leave and BindToClose write the store" is already exact for an equip, and adding the milestone clause there would suggest an equip can trigger it.

**Rejected outright:** none.

Scope and effects:
- No schema, remote, Balance default, part count or script count changes. PART BUDGET is unchanged.
- The originality verdict carries forward from cycle 9 (still PASS).
- The drills' expected reads are unchanged. D5's SaveNow still returns "refused" first, because the writable check comes before the busy check.

=== WAITING ON AIDEN ===
- None new. waiting_on_aiden #9 (studio_ui) stays open as recorded; S32 only names the probe's store.

PATCHES COMPLETE