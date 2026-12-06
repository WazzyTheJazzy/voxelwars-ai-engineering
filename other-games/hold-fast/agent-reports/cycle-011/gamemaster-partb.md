=== GAME MASTER: Treasure walkthrough Part B (cycle 11, Build Order M4 steps 7d-7f) ===
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST, placeId 111785691949117), 2026-09-28

7d, in Edit:
- DevSeedJson (Part A) cleared.
- The read-only probe on the Studio probe store (never the launch store), `DataStoreService:GetDataStore("HoldFastPlayer_v1_Studio_probe"):GetAsync("probe")`, returned `ok=true result=nil`.
- Set:
  - DevDataMode = "Store";
  - DevStoreTag = "c11r1" (the first Store tag used this cycle);
  - DevSeedJson = {"tutorialComplete":true,"fightComplete":true,"doubloons":200,"stats":{"chestsBanked":1,"valueBanked":200,"voyagesBanked":1}}.

7e, computer-player call 2 (session 1; reports/cycle-011/computer-player-b.md): Level completed: yes.
- Boot line: `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c11r1)`.
- Step 1: `data=Ready tDone=true doubloons=200 cargo=1 value=100` (the day-1 gift, Streak/100 on the rack).
- Step 2: bank at the berth gives `doubloons=300 cargo=0 value=0 banked=2`.
- Step 3: buy Midnight (tile label "Night") gives `doubloons=150 owned=...,Midnight stripe=Midnight port=2b3a67`.
- Then Stop, which runs BindToClose.

7f, Game Master session 2 (the Part B proof):
- Session 1 console, read in Edit before starting: only the store line and Studio's VirtualInput notes. No `release cut by close` and no `release refused`.
- Start play. One Server read, taken when DataState reached Ready (+1.16 s, then 1 s settle):
  `data=Ready doubloons=150 banked=2 owned=Canvas,Crew,Gull,HarborBlue,Midnight stripe=Midnight cargo=0 value=0 tDone=true port=2b3a67 today=20724`
- Session: `outcome "Loaded"`, `writable true`, `doubloons 150`, `dailyClaims {"Streak":20724}`, `loginDay 20724`, `loginStreak 1`, `chestsBanked 2`, `valueBanked 300`, `voyagesBanked 2`, loadout hullPaint Midnight.
- PeekStore: `"SCHEMA_VERSION":2`, `"doubloons":150`, `"Midnight":true`, `"dailyClaims":{"Streak":20724}`, `"upgrades":[]`, `"records":[]`, and `_lock.id` equal to the Session lockId.
- Every expected value matches:
  - `doubloons=150`, `owned` contains Midnight, `stripe=Midnight` and `banked=2`: the bank and the buy survived a real Stop and Play on a Studio DataStore;
  - `cargo=0`: no second gift today, because session 1 claimed it at grant time (brief 2b);
  - Session `dailyClaims.Streak` = today, `loginDay` = today, `loginStreak 1`;
  - PeekStore `"SCHEMA_VERSION":2`.
- VERDICT: PASS.
- Session 2 console: only `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c11r1)`, with no warning.

Step 6: play stopped; in Edit, all four Dev attributes cleared. ServerStorage reads `attrs=[] devHooks=false` (AgentHelpers still installed for call 3).
The launch store HoldFastPlayer_v1 was never opened from Studio.
