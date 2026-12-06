# Play test 5: real DataStores (2026-10-29, Studio API access on)

Summary filed by the Game Master (the computer-player returned its report as a message only).

- Session 1, one play session: ChecksPassed 38 / ChecksFailed 0 on the real Studio stores. metaPing persistent=true, schema 2.
- Store selection verified in code by the Game Master: StatsService uses `Config.StudioDataStoreName` ("VoxelWarsStats_Studio_v1") when `Config.IsStudio`; LeaderboardService uses `VW_Studio_*` names in Studio. Studio runs never touch the live stores.
- Real-store differences vs the in-memory fallback: C32 boards now "refreshed" (was "nodatastore"); C31 receipt ledger and C36 merge/lock/receipt/season pass on the real store. RNG-only differences in C27/C33.
- Session 2 (stop, start): profile loaded persistent with identical HubGold 16851, Gems 1010, level/XP, class, equipped cape and title, badges. No session-lock delay observed.
- Console: no throttling, no 403s, no lock waits; the earlier StudioAccessToApis lines are gone.
- Gaps: owned-item lists are not dumpable by the harness (persistence checked via badges/equips); C23 evidence string not captured (HubGold 0 -> 201 observed independently).
