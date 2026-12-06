# Game Master: statue pass for Q1 (2026-11-09, 23:38-23:52Z)

**Why:** the computer-player's run (computer-player-q1-statues.md) reported that a statue E sent no `Queue_Request`, and that a raw join did not queue. That contradicted the scripter's proof run an hour earlier (C16 and C125 joined through the same remote from the client) and the stills session at 13:02-13:20 UTC (a real E at the Bed Wars statue queued a match). So the Game Master reproduced it in one fresh play session.

**Conditions:**
- Game check CLEAR (no game process, no game window).
- ServerStorage DevPlayLock "game-master 1794265328" set, then cleared.
- Studio drawing: viewport 1651x877.
- On the Server, a listener on `ReplicatedStorage.Remotes.Queue_Request.OnServerEvent` wrote every call to a ServerStorage attribute. The session was discarded when play stopped.

**Method per mode:**
1. `character_navigation` to about 7.5 studs in front of the statue's PromptPoint, with the character turned to face it.
2. The camera held on the prompt with BindToRenderStep, and the prompt confirmed on screen ("E | Join queue | <mode>").
3. `user_keyboard_input` E.
4. A Server read once the player's Mode attribute appeared: arena, the bots in Workspace.VoxelBots, the harness ping's activeBots.
5. Leave with `Queue_Request "LeaveMatch"` from the client (the match HUD's transport), and the player back in the hub before the next mode.

| Mode | E press reached the server | Launched after the read began | Match | Bots (want FillTo - 1) |
|---|---|---|---|---|
| Duels | `Join Duels` | within 14 s | Arena0_Duels, Mode=Duels | 1 (Bot_1; scoreboard row "[BOT] Ember") |
| Bed Wars | `Join BedWars` | 5.1 s | Arena0_BedWars | 3 (Bot_2-4) |
| Sky Wars | `Join SkyWars` | 6.1 s | Arena0_SkyWars | 3 (Bot_5-7) |
| TNT Run | `Join TNTRun` | 4.1 s | Arena0_TNTRun | 3 (Bot_8-10) |
| Spleef | `Join Spleef` | 4.1 s | Arena0_Spleef | 3 (Bot_11-13) |
| Murder Mystery | `Join MurderMystery` | 4.6 s | Arena0_MurderMystery | 4 (Bot_14-17) |

- **Console:** only the ready lines, the known S67-3 engine warning for asset 89382427372974, and the MCP's own camera-reset notes. There was no "Remote event invocation queue exhausted" warning in this session.
- **Result:** 6 of 6. Every mode starts from its statue with bots, which closes Aiden's report ("when playing games the bots don't spawn in") in Studio.
- **The computer-player's failure:** not reproduced. Its own report says its server reads went through `require` copies from execute_luau, which hold fresh module state. Its dropped-event warning is filed as unverified, seen once.
- **Cleanup:** Studio is back in Edit, the lock is cleared, nothing is left, and no script or world was changed.
