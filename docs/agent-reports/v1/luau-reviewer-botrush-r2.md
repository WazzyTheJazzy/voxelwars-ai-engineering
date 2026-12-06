=== REVIEW REPORT ===
Cycle: VoxelWars, live gameplay tuning BOT-RUSH-PACE, re-review of revision 3 (offline PREPARED change; nothing applied; goes live on Aiden's next publish)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-botrush-r2.md
Architecture: inline (Game Master spec for BOT-RUSH-PACE, Option B, #3 intended; previous review reports/v1/luau-reviewer-botrush-prep.md NEEDS FIXES #1-#4)
Task: FOCUSED re-review: the scripter's revision 3 takes #1-#3 as written in new/BedWars.luau and puts #4 in the report and plan/chunks.md; Config.json and BotHarness.json are unchanged.
Scope: FOCUSED — new/BedWars.luau compared with my candidate and replayed from orig/; all three edit lists replayed; plan/chunks.md and the scripter report (432 lines) read in full, with its play-test plan at lines 271-358; calc/map-distances.txt and calc/rev2-unchanged.sha1 checked. 4 integration points re-checked for the kill chunk and case (e): CharacterService's Died route (lines 114-119), MatchService's Mode attribute (735, 826), StatsService's AccountLevel rewrite, and the respawn pivot. Out of scope: Config and BotHarness (byte-identical to the revision I reviewed in full).
Completeness: every in-scope file read to its last line. new/BedWars.luau is byte-equal to my reviewed candidate, so its 372 lines (manifest convention) are the code I already read and linted.
Play session: none (get_studio_state: Edit only). Read-only: one hash chunk, no require, no write.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Real mirror (66027f5c): no findings. Scratch preview gate/gate-preview-new.json (2026-11-15T00:59:22Z): 146 files, blocking 0, findings 0. Its three swapped files are byte-equal to revision 3's new/ (cmp), so the preview judged this build. Nothing to judge.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: The kill chunk kills whoever is Players[1], wherever they are, and errors when there is no player
Location: botrush/plan/chunks.md, "kill (case (e) only)"
Expected: case (e) kills the one real player, only while that player is in the queued Bed Wars match, and it says what it did.   Actual: the chunk is correct in the session the plan runs. Studio has one real player, bots are not Player instances (C18 requires botPlayers 0), and `Health = 0` on the server goes through humanoid.Died to onDied and MatchService.HandleDeath (CharacterService.luau:114-118), the same path C125's death uses. But the chunk has no guard:
- run in the hub (between cases, or after an early client-leave), it kills the hub character, and the case is void without saying so;
- with no player it errors on `p.Character`;
- `return h ~= nil` cannot tell a kill from an already-dead humanoid.
Impact: Studio-only test tooling. At worst a misread case (e) run; no game code is affected.
Fix: luau-scripter — replace the chunk in plan/chunks.md (no Source change). The `Mode` attribute is set to mode.Id at match start and cleared on leave (MatchService.luau:735, 826).
Current code:
```lua
    local p = game:GetService("Players"):GetPlayers()[1]
    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if h then h.Health = 0 end
    return h ~= nil
```
Replacement code (paste as-is):
```lua
    local list = game:GetService("Players"):GetPlayers()
    local p = list[1]
    if #list ~= 1 or p:GetAttribute("Mode") ~= "BedWars" then
        return "not killed: " .. #list .. " players, Mode " .. tostring(p and p:GetAttribute("Mode"))
    end
    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then
        return "not killed: no living humanoid"
    end
    h.Health = 0
    return "killed " .. p.Name
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82 (unchanged; no purchase code in this change).
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:82 (unchanged since the previous review's script_grep).
- PolicyService: not applicable (no paid random item or trade touched).
- Free text between players: none; no UI touched (0 TextBox in the previous review's count).
- Client-supplied amount/reward/position/outcome: none; no remote added or changed. The hold reads the server clock and the server-written AccountLevel.

VERIFIED CORRECT:
- Previous issues:
  - #1 (MEDIUM): applied as written. HOLD_REACH = 2 * B is at line 56 under its comment, and hold() passes it at line 240. `walkHome(bot, team.Data.Spawn.Position, B)` is gone.
  - #2 (LOW): applied as written. RUSH_ROWS_PRESENT is at lines 65-70 with its one "[Bots]" warn, and the `return 0` sits in RushAfter right after the override (line 137).
  - #3 (LOW): applied as written. The header says the hold drops when the last new player leaves.
  - #4 (LOW): in the report and plan/chunks.md:
    - the thresholds are `toSpawn <= 6` and `toPad >= 9` in (b), (c) and pass rule B, and in the chunks' thresholds note;
    - case (e) is added;
    - L0 is read at setup, and a level is forced only for the case L0 does not give (L0 >= 3 gives (b), L0 <= 2 or missing gives (c)).
- Code identity: `cmp new/BedWars.luau reviewer-botrush/BedWars.candidate.luau` gives no difference. The candidate is revision 2 plus exactly my six blocks, which I linted last round: vendored StyLua 2.5.2 `--check` clean, Selene 0.29.0 0/0/0 with a control flagged, no line over 100 columns.
- Edit lists, replayed from orig/ by my own script:
  - Config: 1 edit, 80217 bytes, djb2 2457352561;
  - BedWars: 1 whole-Source edit, 12206 bytes, djb2 1662790330;
  - BotHarness: 5 edits, 100166 bytes, djb2 1085897060.
  - Each lands byte-equal to new/, with every old_string unique at its turn, LF only, line 1 `--!strict`, and the last line `return <Module>`. These equal summary.json's "after" values.
  - edits/Config.json and edits/BotHarness.json match calc/rev2-unchanged.sha1. new/Config.luau and new/BotHarness.luau are byte-equal to the copies the revision-2 preview judged, which I reviewed in full.
- Studio still equals orig/: Config 79694/3336447993, Brains.BedWars 7260/3769280151, BotHarness 96049/77876618, Modes.BedWars 17596/862764380, MatchService 30187/2943401180, CharacterService 7595/2962341448, TrainingProbe 93630/2282731930; 146 scripts; Edit mode.
- Case (e) is runnable and discriminating:
  - Reasons for the case's design:
    - the override (120) does not read AccountLevel, so the death's profile change cannot void the case;
    - a bot from the Buy spot stops 3.2-6 studs out on its first tick within HOLD_REACH, so "toSpawn in (2, 6]" before the kill holds on a correct build;
    - CharacterService.Spawn pivots the new character onto team.Data.Spawn, so "players[1].toSpawn <= 1.5" one second after the respawn fails only if something shoved it.
  - Timings:
    - RespawnTime 5 with the bed alive gives a respawn at about 35-36 s, well inside the 120 s hold;
    - the bot reaches Hold at about 15 s (12 iron at 1/s, then three wool buys and the walk).
  - The void rules cover the source and the team pairing.
- The rest of the plan:
  - the case order (a), (d), (e), (b), (c) is safe for the level. (e) uses the override, and (b)/(c) force a level only in the hub after the previous match's reward, which also covers the death and leave in (e).
  - Pass rule B's iron arithmetic is unchanged and still right: the pad gains 1 a second to a Cap of 48 while the bot holds 9 or more studs away.
  - calc/map-distances.txt now has the 6-stud rows: at least 9.00 from any pad on all four islands, inside the island (6.4 cells) and short of the bed (9.00). That matches my own computation from source last round (15.00 - 6).
- The scripter's report: its open #2 (the apply order, owner Game Master) correctly describes the guarded behaviour, and nothing new is claimed as fact without a check.
- Not confirmed (needs the play session after apply): the (a)-(c) timings, pass rule B, case (e), the walk home past the bed, and Script Analysis (strict) on the three applied scripts.

WAITING ON AIDEN:
- None. The change is Aiden's decision of 2026-11-14 and rides his normal publish; no gate is new.

FIX ORDER: #1 at the scripter's next touch of plan/chunks.md, before case (e) runs; it changes no Source and no edit list. Apply order is unchanged: Config, then BedWars, then BotHarness, each with its read-back, then re-mirror, mirror-gate, Script Analysis and the play test.

VERDICT: PASS
