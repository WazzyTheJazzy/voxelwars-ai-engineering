# 221 — Multiplayer test in a Studio local server (Game Master, 2026-10-23)

Aiden: "How can we test full multiplayer functionality? slots are properly distributed as an example",
then "start". Aiden started Studio's Test > Clients and Servers > Local Server with 3 players (the
first start opened the server only; a second Start added the three player windows to it). The
Studio MCP reached all five instances (the editor, the server, three players), so the Game Master
drove the test from the server and from each player window.

## Setup

- Build under test: the Studio place as it stands (the live game is v723; the Studio build was not
  diffed against it for this run).
- Server: `RunService:IsStudio()` true, so PlayerData ran in Memory mode ("in-memory store, Studio
  only; nothing persists"). No save store was opened. `Players.MaxPlayers` is 60 in a local server.
- Players: Player2 (-2), Player3 (-3), Player4 (-4). Negative UserIds are a local-server artifact.
- Tools: `ServerStorage.DevHooks` Rejoin (a simulated leave and join, optionally with a seeded save),
  `Player:Kick` for a real leave, and remotes fired from the player windows.
- The editor carried `DevPlayLock = "GM multitest <time>"` while the Game Master tested; cleared after.

## Results

| # | Test | Result |
|---|---|---|
| 1 | Join: three players, six patches | PASS. Patches 1, 2, 3 in join order (lowest free first). OwnerUserId matches each player; signs read "PlayerN's Patch"; 4-6 read "Waiting for a grower" with their FreeDecor. |
| 2 | Leave releases the patch | PASS. Player3 kicked: Patch 2 back to OwnerUserId 0, the free sign and sub-line, its FreeDecor; the others untouched. |
| 3 | Rejoin takes the lowest free patch; the save follows the player | PASS. Player4 (Patch 3) rejoined with a seeded ripe pumpkin: moved to Patch 2, pumpkin P2_S1; Patch 3 freed. Player2 rejoined with 2 bought slots and 3 pumpkins: stayed on Patch 1, P1_S1-S3. |
| 4 | Slots inside each patch | PASS. Patch 1 (2 bought): S1-S3 unlocked and growing, S4 price sign shown (next to buy), S5 (pass slot) hidden before a weigh-in. Patch 2 (none bought): S1 open, S2 price sign, S3-S5 hidden. Free Patch 3: all locked, no crops, no signs. |
| 5 | Cross-patch protection | PASS. Player4 standing at Player2's slot 1 (42 studs from their own, limit 16) fired Garden_Harvest(1): nothing happened; Player2's 381 lb pumpkin stayed. At their own slot (3.3 studs) the harvest went through. The remotes take only a slot index; the server resolves the player's own patch and checks reach. |
| 6 | Two weigh-ins in the same instant | PASS with an observation. Both fired at the same server second (timers armed in each window): both harvests committed, coins to the right players, both weigh-in moments played (MomentCount 2 in each window: Player4 a full moment with its place tag, Player2 a quick stamp for an ordinary repeat). The shared scale holds one show: Player2's replaced Player4's within 0.5 s (StageService "one weigh at a time"). |
| 7 | Weigh-off standings with several players | PASS. Entries from both players and the three fair growers, ranked by lbs (900, 384, 350, 288, 120). A player's best weigh stays their entry; a leave (Rejoin) drops the entry, as designed ("the entry leaves the round"). |
| 8 | Planting and replication | PASS. Player4 planted on their own slot 1; Player2's window saw P2_S1 and every sign's name. |
| 9 | Patch reuse after a leave | PASS. Player2 kicked with P1_S3 planted: Patch 1 freed and the model removed. Player4 rejoined: took Patch 1 (lowest free) with only their own P1_S1; Patch 2 freed. |
| 10 | Errors | PASS. Server log: only the Memory-mode line. Player windows: only Roblox's own UIBlox FoundationProvider warnings and the kick messages. |

## Observations for Aiden (no bug filed)

- **The shared scale shows one weigh-in at a time.** Two players weighing within a second: everyone
  else sees only the later pumpkin on the scale (the earlier one is replaced in under 0.5 s). Each
  owner still sees their own pumpkin in their own moment (WeighIn flies a local copy). A short queue
  for the shared scale would be a design change, not a fix.
- **Leaving drops the weigh-off entry.** A disconnect mid-round removes the player's place in that
  round (by design).

## Not covered

- **The seventh player (the waiting list).** Possible in a local server (MaxPlayers 60), but the PC
  had about 1 GB of free memory with five Studio windows open (each about 1.9 GB), so a 7-player run
  risked a crash. Run it with more free memory: 7 players, then kick one and watch the waiting
  player take that patch and be placed at its gate.
- **Real accounts.** Negative UserIds draw as empty entries in the contest UI (reviewer 55), pass
  checks cannot succeed, names are PlayerN, and saves are in memory. A live check with two real
  accounts covers names on signs and boards, the podium, passes and a real leave and rejoin.
- **Team Test** was not used: its server runs on Roblox, and as far as the Game Master knows it is
  not Studio there, so it would use the live save store with whatever the Studio build holds.

## Method notes (for the next run)

- The MCP runs one call at a time, so two windows' actions are never simultaneous by two calls. Arm
  a background thread in each window that fires at a shared server time (`GetServerTimeNow()`).
- Move a character and wait about 0.8 s before firing a remote that checks reach; a fire in the
  same frame as the move reaches the server before the new position does.
- A kicked window stays open with the disconnect message; its LocalPlayer is stale.

## Cleanup

`DevPlayLock` cleared in the editor; no Dev* attribute left. The local server and the player windows
are Aiden's to close (Cleanup), since he started them. Nothing was published.
