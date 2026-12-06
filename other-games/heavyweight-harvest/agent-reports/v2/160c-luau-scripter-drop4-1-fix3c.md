=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", fix 3c (report 160b ISSUES #1; decision 31)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/160c-luau-scripter-drop4-1-fix3c.md (I did not write this file. This message is the report for you to file.)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (decision 31)
Mode: B targeted fixes
Task: A tapped walker always answers with its head (S5 glance toward the player, held for the answer, past GlanceRepeatSeconds), never with a Wave; standing people unchanged. Choose the facing-away edge.

Short version:
- Done in Studio with the guarded write; only FairFolk and FolkTalk changed.
  | script | lines | bytes | djb2 |
  |---|---|---|---|
  | FairFolk before | 1863 | 66226 | 4186694650 |
  | FairFolk after | 1911 | 68261 | 735780735 |
  | FolkTalk before | 566 | 21757 | 1180718435 |
  | FolkTalk after | 573 | 22414 | 1726931828 |
- Studio holds 53 scripts, djb2 sum 110374718578, equal to the updated gated copy (d41f3/gate).
- mirror-gate PASSED with 0 findings.
- All four of your checks are proved in play, plus the bypass and the edge:
  - (a) the line shows and the head holds toward the player for all of it;
  - (b) with no line the head turns and no Wave plays;
  - (c) a standing person makes its Asked turn and gives its line, or waves;
  - no game-script warning;
  - the tap overrides GlanceRepeatSeconds;
  - a walker walking away is not offered.
- It took three play sessions, not one. Why is under PLAY SESSIONS.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (each went in as one guarded execute_luau write: the place assert, an original bytes/djb2 check, plain-find hunks each found once, a check of the result against the draft, a loadstring compile, the write, and a bytes/djb2 read-back)
- StarterPlayer.StarterPlayerScripts.Client.FairFolk (ModuleScript, 1863 -> 1911; 66226/4186694650 -> 68261/735780735) [surgical, 7 hunks]
  - New `walksNow(person)`: exactly the walking test headTarget used (`pose.moving and person.walking and not person.still`). headTarget now calls it.
  - New `headReaches(person, point)`: exactly headTarget's reach test (the Near tier; point within Folk.GlanceStuds and in front). headTarget now calls it. headTarget's results are unchanged; its two early returns became one.
  - New `answerHead(person, now, seconds)`: sets lastHeadAt, headUntil = now + Motion.SettleSeconds + seconds, and headAt. It skips the GlanceRepeatSeconds check, which is the tap's override.
  - `FairFolk.turnToward`: a walking person (walksNow) gets answerHead for the seconds. A standing person keeps the Asked turn, as before.
  - `FairFolk.play`: returns false for a walking person, so no emote ever plays on a walker. Its only caller is FolkTalk.talkTo.
  - New `FairFolk.canAnswer(person, point)`: true for a standing person; for a walker, true only with a neck, walksNow and headReaches.
  - Comments: four lines on decision 31 added to the S5 header paragraph.
- StarterPlayer.StarterPlayerScripts.Client.FolkTalk (ModuleScript, 566 -> 573; 21757/1180718435 -> 22414/1726931828) [surgical, 6 hunks]
  - offer(): a speaker is offered only if `FairFolk.canAnswer(person, here)`.
  - tapTargets(): the same condition.
  - talkTo's code is unchanged. A walker's no-line path still calls FairFolk.play(Wave), which now refuses it.
  - Comments updated in the header's Tap-to-chat paragraph, talkTo, offer and tapTargets.

THE EDGE (my choice): a walker is offered and tappable only while its head can answer: the player in front of it within GlanceStuds, the Near tier, a neck. The S5 front-only rule is kept.
- What the player sees: a walker walking away gets no "Say hello". The bubble goes to the next person who can answer, or hides.
  - A world tap on its back is not FolkTalk's. It passes through to whatever is behind, exactly like a tap on a person out of reach. That is review 153 #1's rule: only a tap that can talk belongs to the provider.
- Why this one:
  - It is the simplest honest option: "Say hello" can never show for someone who cannot answer it.
  - "The line if one is due" would still leave a silent tap whenever no line is due.
  - Keeping the walker as a tap target but swallowing the tap would also be silent, and would start the 5-s tap cooldown.
- Proved in play (R3):
  - With the character 7 studs behind the walking parent: the parent's prompt was off, the bubble's Mode was "", and no prompt was on.
  - Back 6 studs in front: Mode "Talk", the parent's prompt was on.

REMOTES:
- None (unchanged; remote-audit: 9 handlers, 10 callers)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; SCHEMA_VERSION 3, hash 63511b45536c0867)

FIXES APPLIED:
- #1 [LOW] (160b ISSUES #1, decision 31) FairFolk + FolkTalk — a tapped walker answers with its head and never waves; it is offered only while it can answer. VERIFIED:
  - Both chunks returned their draft identities, with --!strict on line 1.
  - script_read of both tails.
  - script_grep canAnswer: FolkTalk lines 416 and 457, FairFolk line 1548.

GATED COPY (scratchpad …/d41f3, with FolkTalk added to drafts.mjs):
- gate/: 53 scripts, 35471 lines, djb2 sum 110374718578.
- mirror-gate PASSED at 2026-10-17T04:13:41.324Z with 0 findings and 0 blocking: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0.
- A copy of the result is at d41f3c/gate-d41-fix3c.json.

PLAY PROOF: probes in d41f3c/play/ (probe-3c-*.luau, probe-3c-r2-*.luau, probe-3c-r3-*.luau; the numbers are in results.txt and results-r3.txt).
- Setup:
  - A chaperone keeps the character 6 studs ahead of the walking parent and 5 aside, camera behind; the head's bearing is about 40°.
  - FairFolk's client-only DevRoundOffset puts the family on its longest walk clear of the own patch and the stall: tau 131, 38.5 s long.
  - The head yaw is Head against UpperTorso, sampled at 10 Hz.
  - Every Wave start on every rig is logged with its FolkState.
- (b) No line (the quiet start), R1:
  - E (the MCP's keyPress) on the walking parent at t = 54.88.
  - Head: at rest (-1..2°) before; 18° at +0.16 s, then 40-43° until +2.2 s (Motion.SettleSeconds + Folk.GlanceSeconds), then back to rest.
  - No Wave and no card.
- (a) A line due, R2:
  - E on the walking parent at 72.64, after the quiet start.
  - FamilyHello1 played: the card ("Lovely day for the fair!", speaker parent) showed from 72.66 to 78.07.
  - Head: 15° at +0.1 s, 39-46° from +0.2 to +5.5 s, back to rest at +5.9 s (0.35 + the line's 5.2-s hold).
  - While the card showed: 40 of 40 samples were turned (15-46°), all with the player in front. No Wave.
- Override of GlanceRepeatSeconds, R3:
  - The parent's own notice glance ran from 215.9 to 218.1.
  - The parent's TalkPrompt fired at 219.38, 3.4 s into that glance's 20-s repeat window.
  - The head turned again: 9° → 31° → 39-43° at 219.4-222.0, with FamilyHello1 on the card.
  - This press used the prompt's own InputHoldBegin/InputHoldEnd inside the probe call, so it would land inside the 20-s window. It is the same Triggered → PromptTriggered → ActionBubble → talkTo path as E, which R1 and R2 used.
- (c) A standing person, R1:
  - E on bert (Linger), with the player 6 studs behind him at 180°, at 98.45.
  - Asked turn: 180° → 84° → 16° → 0° within 0.4 s, held through +2.9 s.
  - The BertHello card ("Ah, hello. Lovely weather for pumpkins.") showed from 98.47 to 104.64.
  - Also in R1: a press that reached mabel (adopted, Home) while another speaker's card showed gave the Wave (the no-line path); her turn was not traced.
- No Wave on a walking person: 10 Wave starts over R1-R3, every one on a standing person (Linger or Home).
  - R2's rosie row reads speed 47.5. That is my speed average catching the dev-clock jump that re-placed every clone at 45.3; she was in Linger.
- Console in all three sessions: only "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)". No game-script warning or error.

PLAY SESSIONS: 3, all under DevPlayLock with DevSeedJson {"tutorialStep":6}, so FolkTalk's quiet start ends at 60 s.
- The lock and the seed were cleared in the call right after each stop. Each Edit sweep after found no Dev* attribute.
- DevRoundOffset and the probe attributes lived only on the play client. Studio is back in Edit.

| session | lock | length | what |
|---|---|---|---|
| R1 | 1792211127 | 3.8 min | (b), (c). My (a) press came 33 s after READY: the parent had reached its linger and the press went to mabel |
| R2 | 1792211549 | 2.1 min | (a), with a keep-walk that holds the family on its walk until the press |
| R3 | 1792211843 | 4.2 min | the override and the edge |

- R3 also had a waiting call time out. It waited 44 s for the parent's own glance, with the bubble on the parent, and saw none.
  - A static 10-ahead check at 133.7 showed no turn. The trace explains that one: a glance at 121.96, so the 20-s repeat was still running.
  - The later call caught a glance at 215.9.
  - The notice path itself is unchanged by 3c (glanceHead and notice() are untouched).

Final inventory: Studio has 53 scripts with a djb2 sum of 110374718578. compare-inventory against the gated copy: 0 problems. Against the repo mirror (fix 3b) only FairFolk and FolkTalk differ, and 0 server scripts changed.

VERIFICATION:
- [x] Every script read back after writing; bytes, djb2 and line counts match; --!strict on line 1
- [x] Remote cross-reference unchanged: 9 handlers / 10 callers (R1)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1 (MonetizationService:385)
- [x] No handler touched; the server is byte-identical (E5, R3)
- [x] No DataStore change (E4); SCHEMA_VERSION = 3
- [x] No new tunable (Folk.GlanceStuds, HeadTurnDegrees, GlanceSeconds and Motion.SettleSeconds are reused); no loadstring in game code (E3); no permission flag (E2)
- [x] Instances proved: the inventory equals the gated copy; Edit sweeps clean
- [x] get_console_output clean in all three sessions

ISSUES:
#1 [INFO]: A standing person's own notice can shorten its Asked turn
Location: FairFolk notice() standing branch, then requestTurn (Asked and Glance share rank 1). Unchanged by 3c.
Expected: the Asked turn holds for the line's hold.   Actual: in (c), bert's own notice fired 0.8 s after the press, once he faced the player. It played his notice Wave at 99.25 and replaced the Asked turn (hold 5.95 s) with a Glance turn (hold Folk.GlanceSeconds). By that rule he turns back about 3 s before his card closes. The trace covered only up to +2.9 s (still 0°), so the early turn-back itself was not observed.
Impact: minor. A greeted stander may look away while its line still shows.
Fix: Game Master — keep it, or have notice() skip a person whose Asked turn is running (FairFolk, one condition).
#2 [INFO]: A world tap on a walker walking away reaches what is behind it
Location: FolkTalk tapTargets (the canAnswer exclusion; the edge choice above).
Expected/Actual: by design. Such a walker is not a talking target, so a tap through it reaches the pumpkin, plot, sign or stall behind, as for a person out of reach.
Impact: a tap aimed at the back of a walker beside the stall can open the stall.
Fix: none, unless you prefer swallowing the tap silently (see THE EDGE).

WAITING ON AIDEN:
- None

TOTAL: 2 scripts changed (FairFolk 1863 -> 1911, FolkTalk 566 -> 573); Studio 53 scripts, 35471 lines
READY FOR REVIEW
