=== CYCLE 10 ROUND 2 PATCHES ===

### R1: Decision 11, one read-only Dev call for computer-player (finding 29)
<<<<<<< FIND
Only the Game Master and the luau-scripter call it; computer-player and roblox-playtester stay read-only.
=======
Only the Game Master and the luau-scripter call it; computer-player and roblox-playtester stay read-only. The one exception is the pure read `Invoke("Session", name)`. computer-player makes it once, in the M1 + Fight regression (Build Order M3 step 7g), because computer-player always stops play before the Game Master could read.
>>>>>>> REPLACE

### R2: Require graph agrees with PlayerData's entry (finding 11)
<<<<<<< FIND
    - PlayerData requires PlayerSchema, Balance and Content.
=======
    - PlayerData requires PlayerSchema, Balance and Content, and reads Remotes.Ui_Notify; it requires no service.
>>>>>>> REPLACE

### R3: join/leave exclude the _joined and CharacterAdded teardown (findings 3, 31, 25)
<<<<<<< FIND
  - **Join and leave bodies.** They become two local functions so DevHooks can reuse them:
    - `join(player)`: everything PlayerAdded does after it binds the character.
    - `leave(player, awaitRelease: boolean)`: the whole PlayerRemoving body.
    - PlayerAdded binds the character and then calls `join(player)`. PlayerRemoving calls `leave(player, false)`.
=======
  - **Join and leave bodies.** They become two local functions so DevHooks can reuse them. The `_joined` flag and the CharacterAdded binding stay outside both:
    - `join(player)`: `ShipRegistry.spawnFor`, `CourseService.reset`, then `task.spawn(joinData, player)` (below).
    - `leave(player, awaitRelease: boolean)`: `RateLimiter.clear`, the service clears (with `ShipwrightService.clear` after `TutorialService.clear`), `ShipRegistry.despawn`, then `PlayerData.release` (below).
    - onPlayerAdded keeps its `_joined` guard and the CharacterAdded binding exactly as built (Main.server.luau:162-173), then calls `join(player)`.
    - onPlayerRemoving sets `_joined[player] = nil`, disconnects and clears `_characterAdded[player]` (Main.server.luau:180-185), then calls `leave(player, false)`.
    - A DevHooks Rejoin (leave, then join) therefore keeps `_joined[player]` and the CharacterAdded connection, so a later reset or death still passes through BoardingService.bindCharacter.
>>>>>>> REPLACE

### R4: joinData calls load through pcall (finding 30)
<<<<<<< FIND
    1. `local outcome = PlayerData.load(player)`. It sets `DataState = "Loading"` before its first yield, so the attribute is already set when task.spawn returns.
=======
    1. `local loadOk, outcome = pcall(PlayerData.load, player)`. load sets `DataState = "Loading"` before its first yield, so the attribute is already set when task.spawn returns. load resolves its own internal errors as Failed (PlayerData, Session by outcome), so this pcall is the last guard. If `loadOk` is false:
       - warn `Main: PlayerData.load failed for <name>: <err>`;
       - call `PlayerData.failSession(player)`;
       - continue with `outcome = "Failed"`.
       Step 3 then starts the tutorial fresh (progress nil), and step 5's markReady gives Unsaved plus one NotSaved toast. A new kid always gets the tutorial.
>>>>>>> REPLACE

### R5: leave lists its clears without the teardown (findings 3, 31)
<<<<<<< FIND
    - the as-built clears, plus `ShipwrightService.clear` right after `TutorialService.clear`;
=======
    - `RateLimiter.clear` and the as-built service clears (Main.server.luau:186-194), plus `ShipwrightService.clear` right after `TutorialService.clear`. The `_joined` and `_characterAdded` teardown is not part of leave; it stays in onPlayerRemoving;
>>>>>>> REPLACE

### R6: Rejoin: _devBusy guard and a rebind of the current character (finding 25, plus a new catch)
<<<<<<< FIND
      - it returns `"busy"` while the player's DataState is `"Loading"`;
      - otherwise it calls `leave(player, true)`, which waits for the release;
=======
      - it returns `"busy"` while the player's DataState is `"Loading"` or `_devBusy[player]` is set. `_devBusy` is a Main-local table. Rejoin and Respawn set the flag for their whole run; each op body runs in pcall and the flag clears after it, so an error never leaves it set and two overlapping dev calls cannot interleave;
      - otherwise it calls `leave(player, true)`, which waits for the release;
      - then, if `player.Character` exists, it calls Main's `bindCharacter(player, player.Character)` again. `BoardingService.clear` inside leave unbinds the current character (BoardingService.luau:490-498), and a real rejoin would bring a new character through CharacterAdded;
>>>>>>> REPLACE

### R7: Respawn honours _devBusy (finding 25)
<<<<<<< FIND
      - it returns `"busy"` unless the character's `Humanoid.SeatPart` is nil,
=======
      - it returns `"busy"` while `_devBusy[player]` is set, and unless the character's `Humanoid.SeatPart` is nil,
>>>>>>> REPLACE

### R8: DevHooks resolves the Player for SaveNow and Session (finding 5)
<<<<<<< FIND
    - `"SeedLock", userId, ageSeconds`, `"FailNext", n`, `"SaveNow", playerName`, `"PeekStore", userId` and `"Session", playerName`: forwarded to `PlayerData.dev`.
=======
    - `"SeedLock", userId, ageSeconds`, `"FailNext", n` and `"PeekStore", userId` are forwarded to `PlayerData.dev` unchanged.
    - For `"SaveNow", playerName` and `"Session", playerName`, DevHooks resolves `Players:FindFirstChild(playerName)` and passes the Player to `PlayerData.dev`. It returns `"no player"` if the name is absent or is not a Player.
>>>>>>> REPLACE

### R9: HudController, at most two new top-level locals (finding 36)
<<<<<<< FIND
HudController gains one top-level local, the state table `_shipwright = { gui = nil :: ScreenGui?, open = false }`. The file stays under 190 top-level locals (159 lines start with `local` today)
=======
HudController gains at most two top-level locals:
  - the state table `_shipwright = { gui = nil :: ScreenGui?, open = false }`;
  - `local function dataLoaded(): boolean` (DataState is "Ready" or "Unsaved"), used by refreshTutorial, the DataState branch and the Shipwright rules.

  The file stays under 190 top-level locals: 159 lines start with `local` today, so 161 at most
>>>>>>> REPLACE

### R10: DataState branch handles the edge back to Loading (finding 36)
<<<<<<< FIND
    - `onPlayerAttribute` gains a `DataState` branch. Once loaded, it calls `refreshTutorial()` only while a chain runs
=======
    - `onPlayerAttribute` gains a `DataState` branch, run on every DataState change. If the player is not loaded (Ready → Loading on a DevHooks Rejoin, for example), it sets `tutorialPanel.Visible = false` and returns. Once loaded, it calls `refreshTutorial()` only while a chain runs
>>>>>>> REPLACE

### R11: PlayerSchema final before its first snapshot (finding 27)
<<<<<<< FIND
- It returns `{ SCHEMA_VERSION = SCHEMA_VERSION, DEFAULTS = DEFAULTS, MIGRATIONS = MIGRATIONS }`, deep-frozen, so a caller that writes into DEFAULTS fails loudly.
=======
- It returns `{ SCHEMA_VERSION = SCHEMA_VERSION, DEFAULTS = DEFAULTS, MIGRATIONS = MIGRATIONS }`, deep-frozen, so a caller that writes into DEFAULTS fails loudly.
- It is StyLua-formatted (F1 clean) and carries only a one-line header comment before its first schema snapshot. Once a snapshot exists, S2 hashes the whole file. From then on, any edit (comments and formatting included) goes with a SCHEMA_VERSION bump and a MIGRATIONS entry.
>>>>>>> REPLACE

### R12: Strict Studio mode and tag validation (finding 18)
<<<<<<< FIND
    - `"Memory"` uses MemoryStore.
    - `"Store"` uses a real DataStore named `Data.StoreName .. Data.StudioStoreSuffix .. (ServerStorage:GetAttribute("DevStoreTag") or Balance.Dev.StudioStoreTag)`, for example `HoldFastPlayer_v1_Studio_c10r1`. Studio never opens `HoldFastPlayer_v1`.
=======
    - Studio uses the real store only when that value is exactly the string `"Store"`. Any other value (`"DataStore"`, `"store"`, a non-string) uses Memory and warns once.
    - `"Memory"` uses `_localStore` (below).
    - `"Store"` uses a real DataStore named `Data.StoreName .. Data.StudioStoreSuffix .. tag`, where tag is `ServerStorage:GetAttribute("DevStoreTag") or Balance.Dev.StudioStoreTag`. Example: `HoldFastPlayer_v1_Studio_c10r1`.
      - The tag must be a string that matches `^[%w_]+$` and is at most 20 characters. Otherwise the mode falls back to Memory and warns.
      - Before GetDataStore, the name is asserted `~= Data.StoreName` and at most 50 characters.
      - Studio never opens `HoldFastPlayer_v1`.
>>>>>>> REPLACE

### R13: Rename the local store (finding 23)
<<<<<<< FIND
- **MemoryStore** (Studio only), a module-local table:
=======
- **`_localStore`** (Studio only; Memory mode), a module-local table. It is not Roblox's MemoryStoreService, which no script uses:
>>>>>>> REPLACE

### R14: The local store's GetAsync accepts options (finding 24)
<<<<<<< FIND
`GetAsync = function(_self, key)` are table fields
=======
`GetAsync = function(_self, key, _options)` are table fields
>>>>>>> REPLACE

### R15: The local store yields like a DataStore (finding 23)
<<<<<<< FIND
  - UpdateAsync JSON-decodes the stored string, calls the transform once, and stores `HttpService:JSONEncode(result)` only when the result is not nil. So every save is a real copy, a value that cannot be serialized fails, and a nil result cancels the write, as on a DataStore.
=======
  - UpdateAsync does these steps in order:
    1. calls `task.wait()` once;
    2. JSON-decodes the stored string;
    3. calls the transform once;
    4. stores `HttpService:JSONEncode(result)` only when the first result is not nil (it ignores the UserIds return);
    5. calls `task.wait()` once more.
  - So every save is a real copy, a value that cannot be serialized fails, and a nil result cancels the write, as on a DataStore. Memory mode yields like a DataStore, and steps 2-4 stay atomic between the two waits.
>>>>>>> REPLACE

### R16: Close deadline reaches every release (finding 12)
<<<<<<< FIND
Inside BindToClose, the deadline is the remaining close budget.
=======
Once `_closing` is set (closeAll), every withRetry also stops at `closeDeadline`, whoever started it, a PlayerRemoving release included. It reads the deadline before each attempt and each wait.
>>>>>>> REPLACE

### R17: Transform contract: no side effects, UserIds, lock shape (findings 4, 17, 26, 15)
<<<<<<< FIND
    - A transform that throws is caught by the pcall around UpdateAsync, retried by withRetry, and ends as Failed. It never writes.
=======
    - A transform that throws is caught by the pcall around UpdateAsync, retried by withRetry, and ends as Failed. It never writes.
    - A transform has no side effects. It never touches an Instance, an attribute or a remote, and never warns. It records its outcome in an upvalue, and the caller acts on the last run's outcome after UpdateAsync returns.
    - Every writing transform (acquire, save, unlock and the dev ops) returns `value, { userId }`, so each key is tagged with its UserId for Right-to-Erasure requests. `_localStore` ignores the second return.
    - **A well-formed lock** is `type(l) == "table" and type(l.id) == "string" and type(l.at) == "number" and l.at == l.at and math.abs(l.at) ~= math.huge`. Every transform tests this before it reads `l.id` or `l.at`, so a malformed stored `_lock` never throws.
>>>>>>> REPLACE

### R18: _releasing is a per-UserId count (finding 22)
<<<<<<< FIND
  2. If `_releasing[player.UserId]` is set (a release of this user started in this server and has not finished), it waits on it, polling each Heartbeat, for up to `Data.CloseBudgetSeconds`.
=======
  2. While `_releasing[player.UserId]` is above 0 (the count of this user's releases started in this server and not yet finished), it waits, polling each Heartbeat, for up to `Data.CloseBudgetSeconds`.
>>>>>>> REPLACE

### R19: An unversioned value is Failed (finding 19)
<<<<<<< FIND
     - `old.SCHEMA_VERSION` is present but not a finite integer ≥ 1: **Failed** (return nil). A table with no SCHEMA_VERSION is read as v1 and warns.
=======
     - `old.SCHEMA_VERSION` is missing, or is not a finite integer ≥ 1: **Failed** (return nil). Every writer stamps SCHEMA_VERSION, so a table without one is foreign or corrupt. The caller warns "unversioned value", and the table is never overwritten.
>>>>>>> REPLACE

### R20: Our own lock is Loaded; a malformed lock is stale (finding 15)
<<<<<<< FIND
     - `old._lock` is foreign and younger than `Data.LockStaleSeconds`: **Held**. It returns nil, unless this attempt is the take-over.
=======
     - `old._lock` is well formed and its id equals `session.lockId`: **Loaded**, as in the last rule. Our own earlier attempt committed, but its reply was lost.
     - `old._lock` is well formed, foreign and younger than `Data.LockStaleSeconds`: **Held**. It returns nil, unless this attempt is the take-over.
     - `old._lock` is present but malformed: it counts as stale and is taken as in the last rule, and the caller warns "malformed lock".
>>>>>>> REPLACE

### R21: The Loaded rule names every case (finding 15)
<<<<<<< FIND
     - Otherwise (no lock, a stale lock, or the take-over attempt): **Loaded**.
=======
     - Otherwise (no lock, a stale lock, a malformed lock, our own lock, or the take-over attempt): **Loaded**.
>>>>>>> REPLACE

### R22: The take-over takes only the lock first seen (finding 21)
<<<<<<< FIND
Then one take-over attempt runs and warns "took over a held lock".
=======
Then one take-over attempt runs and warns "took over a held lock".
  - The take-over takes the lock only if its id still equals the id first seen Held. A different foreign id restarts the LockWaitSeconds clock with that id. A missing lock is Loaded at once.
>>>>>>> REPLACE

### R23: unlockTransform (finding 14)
<<<<<<< FIND
  - if this load holds the lock, it clears the lock with one release write (the save transform with `_lock = nil`);
=======
  - if this load holds the lock, it clears the lock with one `unlockTransform` write, which never writes profile data;
  - **`unlockTransform(old)`**: `if type(old) == "table" and <old._lock is well formed> and old._lock.id == session.lockId then local v = table.clone(old); v._lock = nil; return v, { userId } end; return nil`.
    - It only ever clears this session's own lock.
    - It is also called once, best effort, after a Failed load whose attempts included an error (an errored attempt may have committed our lock) and after a thrown load body. It is skipped when no store resolved.
>>>>>>> REPLACE

### R24: A thrown load resolves as Failed (findings 22, 30)
<<<<<<< FIND
  - Failed (every retry errored, a corrupt value, or no store) gets a deep copy of DEFAULTS and is never written. `FailNext` makes acquire attempts fail.
=======
  - Failed (every retry errored, a corrupt or unversioned value, a thrown load body, or no store) gets a deep copy of DEFAULTS and is never written. `FailNext` makes acquire attempts fail.
  - The whole load body runs in `xpcall`. An internal error resolves the load as Failed with the session state "resolved", warns with the traceback, and makes the best-effort unlockTransform call. No session ever stays "loading".
>>>>>>> REPLACE

### R25: failSession (finding 30)
<<<<<<< FIND
- **markReady(player)** sets `DataState = "Ready"` for a writable session. Otherwise it sets `"Unsaved"` and sends one `Ui_Notify(NotSaved)`.
=======
- **markReady(player)** sets `DataState = "Ready"` for a writable session. Otherwise it sets `"Unsaved"` and sends one `Ui_Notify(NotSaved)`.
- **failSession(player)** is for Main only, when an error escapes load. It replaces any session with a resolved Failed one (a deep copy of DEFAULTS, never written) and publishes `Loadout<SlotId>` exactly as a Failed load does.
>>>>>>> REPLACE

### R26: Reconcile clamps numbers instead of zeroing them (finding 20)
<<<<<<< FIND
  - numbers must be finite, non-negative integers (`x == x`, `x ~= math.huge`, `x % 1 == 0`, `x >= 0`), else the default;
=======
  - a number field that is not a number, or is NaN or ±inf, takes the default. A finite number is clamped to `math.max(0, math.floor(x))`, with one warning if that changed it, so a stray fraction never zeroes a counter such as M4's doubloons;
>>>>>>> REPLACE

### R27: update refuses while releasing (finding 13)
<<<<<<< FIND
  - It returns false unless the session is loaded and writable.
=======
  - It returns false unless the session is loaded and writable and not releasing (`session.releasing`).
>>>>>>> REPLACE

### R28: Milestones save on the next tick (finding 28)
<<<<<<< FIND
  - Otherwise it deep-copies the profile, runs the mutator in pcall, reconciles the result, commits it and marks it dirty. If the loadout changed, it republishes `Loadout<SlotId>`.
=======
  - Otherwise it deep-copies the profile, runs the mutator in pcall, reconciles the result, commits it and marks it dirty. If the loadout changed, it republishes `Loadout<SlotId>`.
  - When the commit turns `tutorialComplete` or `fightComplete` from false to true, it sets `session.lastSaveAt = -math.huge`, so the next autosave tick saves that milestone at once (still one save at a time).
>>>>>>> REPLACE

### R29: lastSaveAt is stamped when a save starts (finding 16)
<<<<<<< FIND
  - Each loaded, writable session whose last save is `Data.AutosaveSeconds` old gets one save thread, dirty or not, so the lock's `at` is refreshed.
=======
  - Each loaded, writable session whose last save is `Data.AutosaveSeconds` old gets one save thread, dirty or not, so the lock's `at` is refreshed.
  - `session.lastSaveAt = os.clock()` is set at the acquire and again whenever a save thread starts, whether or not the save succeeds. A failed autosave warns and waits for the next AutosaveSeconds window, so an outage never becomes back-to-back retries that drain the server's UpdateAsync budget.
  - Invariant 1 still holds across one missed autosave: the lock is at most 240 s old at the next attempt. After two misses the lock can go stale. A take-over then makes this session's next save refuse, never overwrite.
>>>>>>> REPLACE

### R30: Save transform: gate first, side effects in the caller (findings 4, 14, 15, 17, 13)
<<<<<<< FIND
  - It writes only when `old` is a table whose `_lock` exists and whose `_lock.id == session.lockId`.
  - Otherwise it returns nil and marks the session lost: writable false, `DataState = "Unsaved"`, one NotSaved toast, and a warning ("lock missing or taken"). A nil lock also counts as taken, because another session has released the key since our last write.
  - The written value is a deep copy of the session profile with `_lock = { id = session.lockId, at = os.time() }`, or `_lock = nil` on release.
=======
  - It resets `saveOutcome` at its top. Its first check is `if not session.writable or (session.outcome ~= "New" and session.outcome ~= "Loaded") then saveOutcome = "skipped"; return nil end`. So a Failed, Newer or unresolved session can never reach the key, even when our lock id is stored.
  - It writes only when `old` is a table whose `_lock` is well formed and whose `_lock.id == session.lockId`.
  - Otherwise it sets `saveOutcome = "lost"` and returns nil. A nil lock counts as taken, because another session has released the key since our last write. A malformed lock counts as taken too.
  - The written value is a deep copy of the session profile with `_lock = { id = session.lockId, at = os.time() }`, or `_lock = nil` on release. It is returned as `value, { userId }`.
  - **After UpdateAsync returns**, the caller acts on the last run's `saveOutcome`:
    - `"lost"` from the release's own save: one warning ("release refused: lock missing or taken");
    - `"lost"` from an autosave or SaveNow while `session.releasing` is set: nothing, because the release supersedes it;
    - `"lost"` otherwise: the session is marked lost: writable false, `DataState = "Unsaved"`, one NotSaved toast and one warning ("lock missing or taken").
>>>>>>> REPLACE

### R31: Release never waits for an autosave; counted marker; load timeout (findings 13, 22)
<<<<<<< FIND
  - it sets `_releasing[player.UserId]` when it starts and clears it when it returns;
  - a loading session gets `leaving = true`, and release then waits (Heartbeat poll, within `Data.CloseBudgetSeconds`) until that load has returned. The load clears its own lock;
  - a second call while releasing waits for the first;
  - a writable session first waits for a running save (`session.saving`, within the same deadline), then makes one final save with `_lock = nil`;
=======
  - it increments `_releasing[player.UserId]` when it starts and decrements it when it returns (nil at 0). Two overlapping releases of one UserId, such as an old Player's slow release and a quick rejoin that leaves mid-load, never clear each other's marker;
  - a loading session gets `leaving = true`, and release then waits (Heartbeat poll, within `Data.CloseBudgetSeconds`) until that load has returned. The load clears its own lock. If the wait times out, release drops the session and warns;
  - a second call while releasing waits for the first;
  - a writable session sets `session.releasing = true`, so no new autosave starts and `update` returns false from then on. It then makes its one final save with `_lock = nil` at once and never waits for a running autosave. An autosave still in flight either commits first, and the release then writes newer data over it, or it finds `_lock == nil` and cancels. Its thread sees `session.releasing` and sends no toast or warning;
>>>>>>> REPLACE

### R32: closeAll waits for every release in flight (finding 12)
<<<<<<< FIND
  - binds `game:BindToClose(closeAll)`. closeAll returns at once in Memory mode. Otherwise it starts `release` for every session not already releasing, then waits for all of them up to `Data.CloseBudgetSeconds`. withRetry uses the remaining time as its deadline.
=======
  - binds `game:BindToClose(closeAll)`. closeAll works in this order:
    1. It sets `_closing = true` and `closeDeadline = os.clock() + Data.CloseBudgetSeconds`. In Memory mode it then returns.
    2. It starts `release` (task.spawn) for every session not already releasing.
    3. It polls each Heartbeat until `next(_sessions) == nil and next(_releasing) == nil`, or until closeDeadline. This also covers releases that PlayerRemoving started before the close, the common solo-harbor shutdown.
    4. If the deadline passes with a release still in flight, it warns once "release cut by close".
>>>>>>> REPLACE

### R33: dev Seed keeps the lock (finding 24)
<<<<<<< FIND
through the normal UpdateAsync. It runs only while no session exists for that user, and returns "seeded".
=======
through the normal UpdateAsync. It runs only while no session exists for that user, and returns "seeded".
    - The written value keeps `old._lock` verbatim: reconcile drops `_lock`, so Seed copies it back afterwards.
    - Seed refuses with "locked" when the stored `_lock` is well formed. With no session, every such lock is foreign.
>>>>>>> REPLACE

### R34: dev SeedLock -2 writes a malformed lock (finding 15)
<<<<<<< FIND
For `-1`, sets `_lock = nil`. Returns "locked" or "unlocked".
=======
For `-1`, sets `_lock = nil`. For `-2`, sets the malformed `_lock = "junk"` (drill D8b). Returns "locked", "unlocked" or "junked".
>>>>>>> REPLACE

### R35: dev SaveNow on a session that cannot be written (finding 14)
<<<<<<< FIND
  - `"SaveNow", player`: runs one save of that session now, with the autosave transform. Returns "saved", "refused" (lock missing or taken) or "no session".
=======
  - `"SaveNow", player`: returns "refused", with no store call, when the session is not writable. Otherwise it runs one save of that session now, with the autosave transform, and returns "saved" or "refused" (lock missing or taken). It returns "no session" when that Player has no session.
>>>>>>> REPLACE

### R36: PeekStore reads uncached (finding 24)
<<<<<<< FIND
  - `"PeekStore", userId`: returns the stored value as a JSON string. In Store mode this is a GetAsync in pcall.
=======
  - `"PeekStore", userId`: returns the stored value as a JSON string. In Store mode it is an uncached GetAsync in pcall, so it never returns a value up to 4 s old:
    `local opts = Instance.new("DataStoreGetOptions"); opts.UseCache = false; pcall(store.GetAsync, store, key, opts)`
>>>>>>> REPLACE

### R37: Close destroys the preview clone (finding 33)
<<<<<<< FIND
Close only sets `Enabled = false`, so it needs no remote.
=======
Close sets `Enabled = false` and destroys the preview clone. It needs no remote.
>>>>>>> REPLACE

### R38: Tiles are never recoloured by script (finding 32)
<<<<<<< FIND
  - Tiles are dimmed and sending is off while `DataState ~= "Ready"`. `StatusIcon` ("💾✕") shows while `DataState == "Unsaved"`.
=======
  - Tiles are dimmed and sending is off while `DataState ~= "Ready"`. `StatusIcon` ("💾✕") shows while `DataState == "Unsaved"`.
  - ShipwrightController never writes a tile's BackgroundColor3, because UIAnimations tweens that property back to the colour it captured, on hover.
    - Dimming is `tile.Interactable = false` plus making the child Frame `Dim` visible.
    - The equipped and pending rings are the child Frames `EquippedRing` and `PendingRing`, each holding one UIStroke, with `Visible` toggled. The tile keeps at most one UIStroke of its own, the ui-designer's.
>>>>>>> REPLACE

### R39: Preview lifecycle (finding 33)
<<<<<<< FIND
  - It rebuilds on open, on a new own ship, and `Shipwright.PreviewRefreshSeconds` after any `Loadout<SlotId>` change.
=======
  - It rebuilds only while `ShipwrightGui.Enabled`, on three triggers:
    - on open;
    - when a new `Workspace.Ships.Ship_<UserId>` arrives (`CollectionService:GetInstanceAddedSignal("Ship")` with `OwnerUserId == LocalPlayer.UserId`);
    - once, `Shipwright.PreviewRefreshSeconds` after the last `Loadout<SlotId>` change.
  - Only one rebuild is pending at a time (a token), and a later change re-arms that one timer. There is no per-frame work.
  - Close destroys the clone, so nothing stays under ShipPreview while the panel is shut.
>>>>>>> REPLACE

### R40: Beacon only at Ready, and delayed after a live win (finding 34)
<<<<<<< FIND
  - `Enabled` is true only when all of these hold: the player is loaded, `FightComplete == true`, the panel is closed, the Shipwright has not been opened this session, and every `Loadout<SlotId>` equals its slot's Default.
=======
  - `Enabled` is true only when all of these hold:
    - `DataState == "Ready"`. An Unsaved session cannot equip, so it gets no invitation;
    - `FightComplete == true`;
    - the panel is closed;
    - the Shipwright has not been opened this session;
    - every `Loadout<SlotId>` equals its slot's Default.
  - A live FightComplete edge is one where FightComplete turns true while the client already reads DataState Ready or Unsaved. After such an edge, the first enable waits `Shipwright.ReadyToastDelaySeconds`, so the beacon lands with its toast and not with the first-sink moment. A restored FightComplete enables it at once.
>>>>>>> REPLACE

### R41: Balance reader for ReadyToastDelaySeconds (finding 34)
<<<<<<< FIND
| Shipwright.ReadyToastDelaySeconds [M3] | number | 4 | TutorialService |
=======
| Shipwright.ReadyToastDelaySeconds [M3] | number | 4 | TutorialService, ShipwrightController (beacon) |
>>>>>>> REPLACE

### R42: Invariant 2 counts one save (finding 13)
<<<<<<< FIND
so a take-over happens only after a departing server's release has had its full retry window |
=======
so a take-over happens only after a departing server's release has had its full retry window. That is one save, because release never waits for an autosave. Under heavy throttling an UpdateAsync can take longer than 5 s, and then only the final delta is lost, never overwritten |
>>>>>>> REPLACE

### R43: Failed outcome list (findings 19, 22)
<<<<<<< FIND
its SCHEMA_VERSION was not a positive integer, a migration was missing, or there is no store.
=======
its SCHEMA_VERSION was missing or not a positive integer, a migration was missing, the load body threw, or there is no store.
>>>>>>> REPLACE

### R44: Session lock summary (findings 13, 15)
<<<<<<< FIND
  - A release waits for the session's running save, then makes one final write that clears the lock, so a quick rejoin never waits.
=======
  - A release marks the session releasing and at once makes one final write that clears the lock, so a quick rejoin never waits. It does not wait for a running autosave: a late autosave finds no lock and cancels.
  - A malformed stored `_lock` counts as stale at load and as taken at save.
>>>>>>> REPLACE

### R45: OptionTemplate children (finding 32)
<<<<<<< FIND
TextLabel "✓" Pos (0.68,0) Size (0.32,0.32), Visible false
=======
TextLabel "✓" Pos (0.68,0) Size (0.32,0.32), Visible false
          Dim           Frame Size (1,1), BackgroundColor3 #23262A, BackgroundTransparency 0.5, Active false, drawn above the tile's content, Visible false   (built in Edit)
          EquippedRing  Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false; one UIStroke (Border, amber #FFB43B)   (built in Edit)
          PendingRing   Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false; one UIStroke (Border)   (built in Edit; the ui-designer styles it)
>>>>>>> REPLACE

### R46: The thumbstick overlap is deliberate and checked (finding 35)
<<<<<<< FIND
    - The panel stays clear of both CoreGui corners (x ≥ 0.31, and nothing above y 0.27) and of the jump button (x ≤ 0.79).
=======
    - The panel stays clear of both CoreGui corners (x ≥ 0.31, and nothing above y 0.27) and of the jump button (x ≤ 0.79).
    - While open, it deliberately overlaps x 0.31..0.41 of the thumbstick band. A kid can still walk by starting a drag at x < 0.31, and walking farther than Shipwright.MaxDistance closes the panel.
    - The ui-designer checks at 844x390 that a thumb drag starting at (0.15, 0.80) moves the character while the panel is open. If it does not, the panel moves to Pos (0.36,0.27) Size (0.43,0.69), which spans x 0.36..0.79 and keeps the jump clearance. Tabs become 0.086 x 0.138 and tiles 0.1075 x 0.18, still at least 0.12 of screen height.
>>>>>>> REPLACE

### R47: Script-owned list (finding 32)
<<<<<<< FIND
the Glyph and NameLabel text, the pending ring, the dimming, StatusIcon.Visible,
=======
the Glyph and NameLabel text, `EquippedRing.Visible`, `PendingRing.Visible`, `Dim.Visible` and each tile's Interactable (no script writes a tile's BackgroundColor3), StatusIcon.Visible,
>>>>>>> REPLACE

### R48: ShipwrightGui UIAnimations frees destroyed tiles (finding 32)
<<<<<<< FIND
    - one `UIAnimations` LocalScript for ShipwrightGui (hover and press only);
=======
    - one `UIAnimations` LocalScript for ShipwrightGui (hover and press only). Tiles are destroyed and re-cloned on every tab switch, so it clears `wired[button]` on the button's `Destroying`, or keeps `wired` weak-keyed with `setmetatable({}, { __mode = "k" })`. The ShipHud copy's strong table would keep every destroyed tile;
>>>>>>> REPLACE

### R49: The marker and the beacon may show together (finding 34)
<<<<<<< FIND
    - They also judge the four `Shipwright.PreviewViews` and the Sky swatch on captures, and propose Balance or Content values.
=======
    - They also judge the four `Shipwright.PreviewViews` and the Sky swatch on captures, and propose Balance or Content values.
  - **Ashore after the fight**, OwnShipMarker and the beacon may both show. Both are landmarks, and no guide cue is active then. The ui-designer checks one capture that shows both.
>>>>>>> REPLACE

### R50: Start-state part count excludes Terrain (finding 9)
<<<<<<< FIND
       - Workspace holds 159 BaseParts;
=======
       - Workspace holds 159 BaseParts excluding Terrain. The CLAUDE.md counts snippet counts Terrain, so it reads parts=160;
>>>>>>> REPLACE

### R51: Grep for MemoryStoreService (finding 23)
<<<<<<< FIND
`TextBox`, `Decal`, `Texture`, `loadstring`. The cycle-9 Health greps stay at 0 too.
=======
`TextBox`, `Decal`, `Texture`, `loadstring`, `MemoryStoreService`. The cycle-9 Health greps stay at 0 too.
>>>>>>> REPLACE

### R52: Reviewer: outcomes (findings 19, 22)
<<<<<<< FIND
a non-integer SCHEMA_VERSION and a missing migration are Failed;
=======
a missing or non-integer SCHEMA_VERSION and a missing migration are Failed; a thrown load body resolves as Failed (xpcall) and never stays loading;
>>>>>>> REPLACE

### R53: Reviewer: save transform (findings 14, 15)
<<<<<<< FIND
       - the save transform writes only when the stored lock exists and equals the session's lockId (a nil lock is refused);
=======
       - the save transform writes only for a writable New or Loaded session, and only when the stored lock is well formed and equals the session's lockId (a nil or malformed lock is refused);
       - a malformed lock never throws, and our own committed lock is Loaded;
       - the mid-load and post-Failed unlocks use unlockTransform, never the save transform;
>>>>>>> REPLACE

### R54: Reviewer: release, take-over, autosave (findings 13, 21, 22, 16)
<<<<<<< FIND
       - release waits for a running save and for a loading session's load; the take-over only after LockWaitSeconds;
=======
       - release sets `session.releasing` and saves at once, never waiting for an autosave, but it waits for a loading session's load;
       - `_releasing` is a per-UserId count;
       - autosave stamps `lastSaveAt` when each save starts;
       - the take-over only after LockWaitSeconds, and only of the lock id first seen Held;
>>>>>>> REPLACE

### R55: Reviewer: transforms (findings 17, 23)
<<<<<<< FIND
resetting its outcome at its top, and safe to run more than once; MemoryStore stores only a non-nil result;
=======
side-effect free (no Instance, attribute, remote or warn), resetting its outcome at its top, and safe to run more than once; the caller acts on the last run's outcome; `_localStore` stores only a non-nil result and yields around it;
>>>>>>> REPLACE

### R56: Reviewer: BindToClose (finding 12)
<<<<<<< FIND
       - BindToClose finishing within CloseBudgetSeconds, and a no-op in Memory mode;
=======
       - BindToClose finishing within CloseBudgetSeconds, and a no-op in Memory mode;
       - closeAll waiting for every release in flight, including those PlayerRemoving started;
>>>>>>> REPLACE

### R57: Reviewer: Studio store mode (finding 18)
<<<<<<< FIND
and Studio never opening `HoldFastPlayer_v1`;
=======
and Studio never opening `HoldFastPlayer_v1`; the real Studio store only for DevDataMode exactly "Store" with a valid tag;
>>>>>>> REPLACE

### R58: Reviewer: join order (finding 30)
<<<<<<< FIND
       - Main's join order: spawn first, load in task.spawn, start after the load
=======
       - Main's join order: spawn first, then load in task.spawn through pcall (a thrown load still starts the tutorial and marks the session Unsaved through failSession), then start after the load
>>>>>>> REPLACE

### R59: Reviewer: DevHooks keeps the character binding (findings 31, 25)
<<<<<<< FIND
       - DevHooks (with its "busy" guards) and `PlayerData.dev` exist only under IsStudio, and no remote reaches them.
=======
       - DevHooks (with its "busy" guards and `_devBusy`) and `PlayerData.dev` exist only under IsStudio, and no remote reaches them.
       - A DevHooks Rejoin keeps `_joined[player]` and `_characterAdded[player]`, and re-binds the current character.
>>>>>>> REPLACE

### R60: Reviewer: client (findings 36, 32, 33, 34)
<<<<<<< FIND
and its one new top-level local;
=======
and at most two new top-level locals; the TutorialPanel is hidden on an edge back to Loading;
       - ShipwrightController:
         - no tile BackgroundColor3 write;
         - the preview is rebuilt only while the panel is open, with at most one rebuild pending, and the clone is destroyed on close;
         - the beacon shows only at DataState Ready, and is delayed after a live FightComplete;
>>>>>>> REPLACE

### R61: Test 1 counts 32 scripts (finding 8)
<<<<<<< FIND
       - the 5 new scripts;
=======
       - the 5 new scripts (PlayerSchema, PlayerData, LoadoutService, ShipwrightService, ShipwrightController) plus the ui-designer's `ShipwrightGui.UIAnimations`: 32 scripts in all;
>>>>>>> REPLACE

### R62: Step 7 read-only exception (finding 29)
<<<<<<< FIND
they never invoke DevHooks, fire remotes or set attributes. So the order is:
=======
they never invoke DevHooks, fire remotes or set attributes. The one exception is the pure read `Invoke("Session", name)` in call 3 (step g). So the order is:
>>>>>>> REPLACE

### R63: Step 7g, M1 + Fight regression (finding 29)
<<<<<<< FIND
     - The M1 and Fight walkthroughs are not re-run as a whole: drill D1 reads the fresh-player start, drill D2 reads the restored fight chain, and the playtester re-runs the M2 checks. The Game Master adds them back if a changed script (TutorialService, CourseService, HullService, Main, HudController) draws a review finding.
=======
     - g. **computer-player call 3: M1 + Fight regression.** It runs unseeded, on the Memory store, with no Dev attribute on ServerStorage; the Game Master confirms that in Edit first.
       - Why: M3 changes the new-player path in Main, TutorialService, HudController, ShipVisuals and HullService, and no seeded read plays that path.
       - Run M1 walkthrough steps 1-10, then "Fight walkthrough (M2, cycle 9)" in the same session, exactly as in cycle 9: round budget 110, wall clock 75 min. The win signal stays the M2 Proof (`ShipsSunk >= 1`).
       - Added reads:
         - M1 step 10, Client, within 2 s of CourseComplete: `Workspace.Map.BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment:FindFirstChild("Burst")` exists, and so does the FlagRight one. ShipVisuals creates them only on a finish it bursts, so they prove that the DataState guard lets a live finish through.
         - Fight step 6: run the one read-only Dev call `game:GetService("ServerStorage").DevHooks:Invoke("Session", <name>)` (Server). It returns JSON with `"tutorialComplete":true`, `"fightComplete":true` and `"shipsSunk":1`, which proves the live `PlayerData.update` calls in TutorialService and HullService.
         - The first Log read taken at least 5 s after `FightComplete:true` (step 8's at the latest) shows `ShipwrightReady:` and `toast:The Shipwright is open! 🎨`, Shipwright.ReadyToastDelaySeconds ± 0.5 s after `FightComplete:true`.
         - Fight step 7 onward, Client: `PlayerGui.ShipwrightBeacon.Enabled == true`.
       - A miss is a HIGH finding for the luau-scripter. The quality gate needs this call's `Level completed: yes` as well as Part A's.
>>>>>>> REPLACE

### R64: Chunk m3a is fully pcall-safe (finding 10)
<<<<<<< FIND
pcall(VB.build, VB.decode(SS.VoxelKit[r[1]].Value), { parent = build, pivot = PIVOT, mode = "union" })
=======
pcall(function() return VB.build(VB.decode(SS.VoxelKit[r[1]].Value), { parent = build, pivot = PIVOT, mode = "union" }) end)
>>>>>>> REPLACE

### R65: Walkthrough cycle-10 note (finding 29)
<<<<<<< FIND
- Part B, a rejoin on a Studio DataStore.

The cycle's goal and proof are the M3 ones. The M1 and Fight walkthroughs below are not re-run as a whole (Build Order M3, step 7).
=======
- Part B, a rejoin on a Studio DataStore;
- computer-player call 3, the M1 + Fight regression.

The cycle's goal and proof are the M3 ones. The M1 and Fight walkthroughs below run once as a regression (Build Order M3 step 7g), unseeded, on the Memory store, with the reads step 7g adds.
>>>>>>> REPLACE

### R66: Dev calls, the exception (finding 29)
<<<<<<< FIND
**Dev calls** (Server; the Game Master and the luau-scripter only).
=======
**Dev calls** (Server; the Game Master and the luau-scripter only, except computer-player's one read-only `Session` call in Build Order M3 step 7g).
>>>>>>> REPLACE

### R67: The Plinth stand point is south (finding 7)
<<<<<<< FIND
  - the Plinth stand point is (-47, 4, 312), north of the display.
=======
  - the Plinth stand point is (-47, 4, 312), south (landward, +Z) of the display; Crate2 blocks the north side. The display figureheads face -Z toward the pier, so from there you see them from behind.
>>>>>>> REPLACE

### R68: D3 notes the lockId before the rejoin (finding 2)
<<<<<<< FIND
  - Call Dev `Rejoin` with no seed. Within 3 s: `data=Ready`, the same look, and `tut=true fight=true`.
=======
  - Call Dev `Session` and note its lockId.
  - Call Dev `Rejoin` with no seed. Within 3 s: `data=Ready`, the same look, and `tut=true fight=true`.
>>>>>>> REPLACE

### R69: D3 compares against the noted lockId (finding 2)
<<<<<<< FIND
with a `_lock` whose id starts with a GUID and differs from the one before the rejoin (Dev `Session` shows the lockId).
=======
with a `_lock` whose id starts with a GUID, equals the new Dev `Session` lockId, and differs from the one you noted.
>>>>>>> REPLACE

### R70: D5 expects exactly "refused" and no lock (findings 1, 14)
<<<<<<< FIND
Dev `SaveNow` returns "no session" or "refused", and `PeekStore` is unchanged from D3.
=======
Dev `SaveNow` returns "refused" (no store call, because the session is not writable). `PeekStore` still shows D3's look and progress (hullPaint CoralRed, sails Sunset, figurehead Dolphin, flag Star, tutorialComplete and fightComplete true) with no `_lock`: the rejoin's release cleared it, and neither the failed load nor its best-effort unlock wrote anything.
>>>>>>> REPLACE

### R71: Drill D8b, a malformed lock (finding 15)
<<<<<<< FIND
- **D8. Stale lock.** Call Dev `SeedLock <UserId> 400`, then `Rejoin`. Expect `data=Ready` within 3 s: a stale lock is taken at once.
=======
- **D8. Stale lock.** Call Dev `SeedLock <UserId> 400`, then `Rejoin`. Expect `data=Ready` within 3 s: a stale lock is taken at once.
- **D8b. Malformed lock.** Call Dev `SeedLock <UserId> -2`, which makes the stored `_lock` "junk", then `Rejoin`.
  - The release refuses and warns, and the load warns "malformed lock".
  - The snippet reads `data=Ready` within 3 s.
  - `PeekStore` then shows a table `_lock` whose id is the new Dev `Session` lockId.
>>>>>>> REPLACE

### R72: Part B, a release cut short by the close (finding 12)
<<<<<<< FIND
5. **(Game Master, session 2: the Part B proof.)** Start play.
=======
5. **(Game Master, session 2: the Part B proof.)** First, in Edit, read `get_console_output`. Session 1's output must show no `release cut by close` warning; a hit is a MEDIUM issue, like the KelpGreen case below. Then start play.
>>>>>>> REPLACE

### R73: Abort rule ignores the despawn gap (finding 6)
<<<<<<< FIND
- `owner=player`, `parts` other than 175 or 176, or `welds ~= parts − 5`;
=======
- `owner=player`, or, while `Workspace.Ships.Ship_<UserId>` exists, `parts` other than 175 or 176 or `welds ~= parts − 5`. A read taken in the despawn-to-spawn gap of a Dev `Rejoin` or `Respawn` shows `parts=0` and is not a failure;
>>>>>>> REPLACE

### R74: Risk HIGH [M3]: lock decisions (findings 13, 15, 21)
<<<<<<< FIND
autosave refreshes the lock; a release waits for a running save; a held lock is taken over only after LockWaitSeconds (25 s, longer than a departing server's worst-case release);
=======
autosave refreshes the lock; a release saves at once and never waits for an autosave (a late autosave finds no lock and cancels); a held lock is taken over only after LockWaitSeconds (25 s, longer than a departing server's worst-case release), and only if it is still the lock first seen; a malformed lock never throws;
>>>>>>> REPLACE

### R75: Risk HIGH [M3]: BindToClose (finding 12)
<<<<<<< FIND
    - the release runs after the despawn, and BindToClose saves everyone within 25 s;
=======
    - the release runs after the despawn, and BindToClose waits up to 25 s for every release in flight, including those PlayerRemoving started before the close;
>>>>>>> REPLACE

### R76: Risk HIGH [M3]: what the drills prove (finding 23)
<<<<<<< FIND
  - Proof: drills D3-D8 (the round trip, injected failures, a missing lock, fresh and stale locks) and Part B (a real Stop and Play).
=======
  - Proof: drills D3-D8b prove the outcomes and refusals (the round trip, injected failures, a missing lock, fresh, stale and malformed locks), and Part B proves a real Stop and Play. Review covers the release, autosave and load interleavings; `_localStore`'s yields make them possible in Studio but do not prove them.
>>>>>>> REPLACE

### R77: Risk: the preview clone's cost (finding 33)
<<<<<<< FIND
About 176 parts are cloned into a ViewportFrame on each change, throttled by PreviewRefreshSeconds, on the owner's client only.
=======
About 176 parts are cloned into a ViewportFrame, on the owner's client only. There is at most one clone, only while the panel is open, and at most one pending rebuild (PreviewRefreshSeconds after the last change).
>>>>>>> REPLACE

### R78: Risk: the trail crosses from the south (finding 7)
<<<<<<< FIND
so from north of the display it can cross the 3-stud plinth
=======
so from south of the display (the Plinth stand point) it can cross the 3-stud plinth
>>>>>>> REPLACE

### R79: Mobile checklist names the deliberate overlap (finding 35)
<<<<<<< FIND
M2's CannonPanel reuses the helm's slots, with every button at least 0.12 of screen height; the jump button or LeaveCannonButton leaves the seat.
=======
M2's CannonPanel reuses the helm's slots, with every button at least 0.12 of screen height; the jump button or LeaveCannonButton leaves the seat. While it is open, M3's Shipwright panel overlaps x 0.31..0.41 of the thumbstick band by design (UI Brief M3, Sizes, with the ui-designer's drag check and its fallback position).
>>>>>>> REPLACE

=== DECISION SUMMARY ===
Checked against arch_c10.md, `gamemaster/src-mirror/ServerScriptService/Main.server.luau:142-203`, `BoardingService.luau:209-245,490-498` and `StarterGui/ShipHud/UIAnimations.client.luau`. No Studio tool was available in this run, so nothing was re-read in Studio.

1. Folded (R70). D5's release clears `_lock`, so "unchanged from D3" was wrong.
2. Folded (R68, R69).
3. Folded through 31 (R3, R5). Confirmed at Main.server.luau:180-185.
4. Folded, merged with 17 (R17, R30).
5. Folded (R8).
6. Folded (R73).
7. Folded (R67, R78). The Plinth spans z 302..308, Crate2 is at z 297 and north is -Z, so the stand point at z 312 is south.
8. Folded (R61).
9. Folded (R50) as a wording fix. The 160 count was not re-read in Studio this run.
10. Folded (R64). The arguments were evaluated outside the pcall.
11. Folded (R2).
12. Folded (R16, R32, R56, R72, R75). I added the "release cut by close" warning so the check has something to read.
13. Folded (R27, R31, R42, R44, R54, R74). I also fixed reviewer line 5420, which the finding did not name.
14. Folded (R23, R24, R30, R35, R53, R70).
15. Folded (R17, R20, R21, R34, R71).
16. Folded (R29).
17. Folded, merged with 4 (R30). Change: the release's own refusal still warns, because drill D7 expects a console warning. Only an autosave or SaveNow overtaken by a release stays silent.
18. Folded (R12, R57).
19. Folded (R19, R43, R52).
20. Folded (R26).
21. Folded (R22).
22. Folded (R18, R24, R31).
23. Partly folded (R13, R15, R51, R55, R76). Rejected: renaming the mode to "LocalTable". "Memory" is not a Roblox service name, and every snippet and drill reads `mode=Memory`. Only the table named MemoryStore is renamed.
24. Folded (R14, R33, R36).
25. Partly folded. `_devBusy` is in (R6, R7, R59). Rejected: the `keepCharacter` parameter. Moving the teardown into onPlayerRemoving (finding 31) fixes the same problem with no flag. I also added a new catch: `BoardingService.clear` inside leave unbinds the current character (BoardingService.luau:490-498), so Rejoin now binds it again (R6).
26. Folded (R17, R23, R30).
27. Folded (R11).
28. Folded (R28).
29. Folded with three corrections (R1, R62, R63, R65, R66):
    - The budget is cycle 9's actual 110 rounds and 75 min (line 5731), not 40 rounds and 30 min.
    - computer-player always stops play (computer-player.md, and the `PLAY SESSION STOPPED: yes` marker), so no Game Master read can happen "in the same session". computer-player now makes the one pure-read `Session` call itself.
    - No "cycle-9 finish-burst read" exists in the walkthrough. I replaced it with a check that the `Burst` instance exists, and the toast is judged from the Fight recorder log.
30. Folded (R4, R25, R58).
31. Folded (R3, R5, R59).
32. Folded with one change (R38, R45, R47, R48). The rings are child Frames, each holding a UIStroke, not UIStroke children of the tile. The ui-designer's own UIStroke sits on the tile, and a GuiObject should carry only one. Clearing on `Destroying` is the main fix; weak keys are allowed.
33. Folded (R37, R39, R77).
34. Folded (R40, R41, R49). D2 and Part A step 1 still hold: in both, FightComplete arrives while DataState reads Loading, so the beacon shows at once.
35. Folded with one change (R46, R79). The fallback is Size (0.43,0.69), not (0.44,0.69), so the right edge stays at 0.79, the stated jump-button clearance.
36. Folded (R9, R10, R60). Step 2's verify bullet at 5404 does not mention a local count, so it needs no change.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE