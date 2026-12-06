=== GAME MASTER: call-3 coverage gaps closed (cycle 11, Build Order M4 step 7g) ===
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST), 2026-09-28. One local Play, unseeded, Memory store (Edit pre-check: attrs=[] helpers=true devHooks=false).

computer-player call 3 (computer-player-regression.md, Level completed: yes) left two M4 reads uncaptured (its Issue #3):
1. "At M1 steps 1-3, ActionButton never reads '👣 Go ashore' (WhenAshore needs FightComplete)." Closed here:
   - Server: after Ready, the character was pivoted to the hatch stand point, ship-local (3, 8, -2). The read gave `data=Ready tut=2 fight=false tStep=0 moored=Harbor anchor=true local=3.0,8.6,-2.0`.
   - Client, 5 samples over 1.5 s: `ActionButton false/` every time (hidden, no text). Hatch prompts: `StowPrompt enabled=false`, `BankPrompt enabled=false`, `AshorePrompt enabled=false whenAshore=true`, with `FightComplete=false`.
   - PASS: before the fight a kid moored at the berth is never offered "Go ashore".
2. "At the helm after FightComplete, GuideCue reads Button:AnchorButton / Button:SailUpButton / Wait, never Off." Already covered by drill T2 (gamemaster-drills.md: a fightComplete seed at TreasureStep 1, at the helm `Button:AnchorButton` then `Button:SailUpButton`) and by Part A steps 2-4b (computer-player-a.md). Same state; not re-run.
Console: only the Memory mode line and the Game Master's own "[GM check]" print. Play stopped; Studio in Edit.
