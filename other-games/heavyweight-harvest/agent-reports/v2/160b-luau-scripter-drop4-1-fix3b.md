=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", fix 3b (report 160 ISSUES #1; decision 30, ruling 160 #1)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/160b-luau-scripter-drop4-1-fix3b.md (I did not write this file. This message is the report for you to file.)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (decision 30)
Mode: B targeted fixes
Task: Remove the walker branch's wave() call in FairFolk.notice() so walkers greet with the S5 head glance only, prove it in play, and re-gate.

Short version:
- Done in Studio with the guarded write. Only FairFolk changed.
- FairFolk went from 1864 lines / 66256 bytes / djb2 144589084 to 1863 lines / 66226 bytes / djb2 4186694650.
- Studio now holds 53 scripts with a djb2 sum of 113279419100. That equals the updated gated copy (d41f3/gate).
- mirror-gate on that copy PASSED with 0 findings.
- Proved in play:
  - A walker's notice still turns its head (52.8° and 61.6°).
  - It sets no attribute, before or after the fix.
  - No Wave started on any walking person.
  - A standing person's Wave played about 2 s after a walker noticed the player.
  - No game-script warning appeared.
- One adjacent LOW point is under ISSUES #1: a walker with no line still plays an invisible Wave when the player taps it. I made no change for it.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Client.FairFolk (ModuleScript, 1864 -> 1863 lines; 66256/144589084 -> 66226/4186694650) [surgical, 4 hunks, one guarded execute_luau write]
  - The guarded write did, in order: the place assert; a check of the original bytes and djb2; plain-find hunks, each found exactly once; a check of the result against the draft; a loadstring compile; the write; a read-back of bytes and djb2.
  - Code: in notice(), the walker branch drops `wave(person, now)`. It now reads `if distance <= Folk.GlanceStuds and ahead then glanceHead(person, now) end return`. The standing branch is unchanged: requestTurn, wave, LastNotice and sayNotice.
  - Comments only: three spots said the walker still waves, and now say it turns its head (decision 30).
    - Header line 27: "its Wave still plays and counts" becomes "spends no wave".
    - Header lines 41-42: "and a walker waves at a player ahead…" becomes "(a walker turns its head instead…)".
    - notice()'s leading comment.
    - If you want a pure one-line diff, these three hunks can go, but the old text would then describe removed behaviour.
  - What the removed call carried: wave() only plays the Wave emote through emote() (Near tier, animating). When the emote plays, it also sets person.lastWaveAt and the fair-wide _lastFolkWave.
  - It carried nothing else: no attribute, no FolkTalk reaction, no sound and no counter. LastNotice and sayNotice exist only in the standing branch, and the walker branch never had them. The walker branch also ignored wave()'s return value.
  - The glance trigger was a separate call, glanceHead(person, now). It stays unchanged and still sets lastHeadAt, headUntil and headAt. So no other behaviour needed keeping.
  - script_grep afterwards shows exactly one `wave(person, now)` call, at line 1197 in the standing branch. glanceHead is called only at line 1181, in the walker branch.

REMOTES:
- None (no remote added or changed; remote-audit: 9 handlers, 10 callers, 0 findings)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; SCHEMA_VERSION 3, schema-guard hash 63511b45536c0867, equal to the snapshot)

FIXES APPLIED:
- #1 [LOW] (report 160 ISSUES #1, decision 30) StarterPlayer.StarterPlayerScripts.Client.FairFolk — the walker branch no longer calls wave(); the head glance alone greets. VERIFIED:
  - The chunk returned "FairFolk: 4 hunks; 66226 bytes, djb2 4186694650, 1863 lines; first line --!strict".
  - script_read of lines 1-45, 1169-1200 and 1854-1863 shows the new text, ending at `return FairFolk`.
  - script_grep finds one wave(person, now) call, in the standing branch.

Gated copy (scratchpad …/d41f3, where the 3b draft replaced the fix-3 FairFolk in new/ and installed/):
- gate/src-mirror is the 8c33996 mirror plus the six drafts (Balance unchanged). It holds 53 scripts, 35416 lines, djb2 sum 113279419100.
- mirror-gate PASSED at 2026-10-17T03:32:12.550Z with 0 findings and 0 blocking:
  - remote-audit 0
  - exploit-lint 0
  - content-lint 0
  - schema-guard 0 (v3)
  - selene 0
  - stylua 0
- The result is in d41f3/gate/reports/last-gate.json, with a copy at d41f3b/gate-d41-fix3b.json.
- The new chunk is d41f3/chunks/FairFolk-install.luau. The fix-3 chunk is kept as chunks/FairFolk-fix3-install.luau.

PLAY PROOF:
Probes ran on the play client and were gone at stop: d41f3b/play/probe-3b.luau (Q1), probe-3b-s2.luau and probe-3b-w3.luau (Q2), and result-s2.json.
- Every FolkId rig's Animator.AnimationPlayed was hooked. Each Wave start (Animation "Wave" / 507770239) was logged with the rig's FolkState, FolkTier, root speed and travel over the next 0.5 s.
- Head yaw was measured as Head against UpperTorso (flat, signed toward the player), together with Head.Neck's Transform yaw.

| step | person | result |
|---|---|---|
| W1 | parent (clone, Walk, 5.0 studs/s) | Baseline head yaw 2.2° with the character over 20 studs away. Placed 10 ahead / 4 aside at 12.62 s. The head began turning at 12.80 s and peaked at 52.8° toward the player (Neck Transform 52.9°). 0 Wave starts anywhere during W1. LastNotice nil before and after. |
| S | rosie (clone, Linger, speed 0, moved 0.0) | I stood 7 studs in front of bert, and rosie stands beside him. Rosie's Wave started at 14.72 s, 1.92 s after W1's head turn began; weight 1.0 and playing at +0.3 s. LastNotice went nil -> "bert": both noticed in one tick, rosie first, and bert's wave was held by the 6-s gap that rosie's had just spent, as designed. The old branch would have spent that gap at about 12.7 s and held this wave. |
| W2 | child (Walk, 5.0) at 25.1 s | No head turn (2.3°, equal to its baseline) and no Wave. The child trails the parent, so it had already glanced with it at W1, and Folk.GlanceRepeatSeconds (20 s) held this one by design. |
| W3 | child (Walk, 5.0), FairFolk tau 152, 59 studs away for the baseline | Baseline 2.2°. The head turned 0.6 s after placing and peaked at 61.6° (Transform 61.7°). No Wave. The gap had been clear for about 100 s and the child had never waved, so the old branch would have played an invisible Wave here. LastNotice unchanged ("bert"). |

- Wave starts over Q2's logged window (about 2 min, all rigs): 1, rosie's, by a standing person. On walking people: 0. Q1: 0.

PLAY SESSIONS: 2, both under DevPlayLock.
- Each was cleared in the call directly after its stop.
- The Edit sweep after each found no Dev* attribute on Workspace, ServerStorage or ReplicatedStorage.
- DevRoundOffset (on ClientFx.People) was set only on the play client.
- Studio is back in Edit.

| session | lock | length | what |
|---|---|---|---|
| Q1 | 1792208474 | 3.2 min | The round had just begun (tau 4: everyone at the gathering). At FairFolk tau 456 no clone was walking near a usable spot. Nothing was proved, and I stopped inside the limit. |
| Q2 | 1792208903 | 3.3 min | Clock scan: tau 150 had the family walking. W1, S, W2, W3 as above. |

- Console in both: only "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)". No game-script warning or error.

Final inventory: Studio has 53 scripts with a djb2 sum of 113279419100. compare-inventory against the gated copy: 0 problems. Against the repo mirror (797745e) only FairFolk differs, and 0 server scripts changed. The inventory is in d41f3b/play/inventory-final.txt.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (FairFolk: 66226 bytes, djb2 4186694650, 1863 lines)
- [x] Remote cross-reference unchanged: 9 handlers / 10 callers, 0 findings (R1)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1 (MonetizationService:385)
- [x] No handler touched; the server is byte-identical (E5, R3)
- [x] No DataStore change (E4); SCHEMA_VERSION = 3
- [x] No new tunable; no loadstring in game code (E3); no permission flag (E2)
- [x] Instances proved: the Studio inventory equals the gated copy; Edit sweeps clean
- [x] get_console_output clean in both sessions

ISSUES:
#1 [LOW]: A tapped walker with no line to give still plays an invisible Wave
Location: StarterPlayer.StarterPlayerScripts.Client.FolkTalk:396, in talkTo: `FairFolk.play(person, EMOTE_WAVE)`. FairFolk.play is just emote(). offer() and tapTargets() include walkers.
Expected: decision 30's intent, no Wave on a walking person.   Actual: if the player taps a walker while another line is showing, during the quiet start, or when its pool is used up, talkTo plays a Core Wave that the Movement walk hides. turnToward's Asked turn is also dropped for a walker. This path spends neither WaveGapSeconds nor WaveRepeatSeconds, so it suppresses nothing. It was not exercised in play (no taps).
Impact: such a tap gets no visible answer; nothing else.
Fix: Game Master — keep it, or have FolkTalk (or FairFolk.play) give a walker the head glance instead. Not changed here: fix 3b is notice() only.

WAITING ON AIDEN:
- None

TOTAL: 1 script changed (1864 -> 1863 lines); Studio 53 scripts, 35416 lines
READY FOR REVIEW
