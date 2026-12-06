---
name: aiden-publishes-on-gates-passed
description: "Aiden may press Alt+P the moment the session looks release-ready (a 'gates passed' or test 'PASS' line, even the helper removal), mid-build, and after a Studio crash; build the board first, then clean up and preflight last, never write 'gates passed' before that, and read published-versions at each release and after any crash"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 0b16eaeb-709a-42a2-a23b-600d78c66e29
  modified: 2026-11-13T01:29:52.478Z
---

Aiden follows the session live and may publish as soon as it looks release-ready, without waiting for the release question, the board or the final message.

**Why:** It happened three times on Giant Pumpkin:
- Drop 1 (2026-10-12): Alt+P at 13:54:29 UTC, right after "every gate has now passed". That was five seconds after ServerStorage.AgentHelpers were removed and a minute before the AskUserQuestion; it came out clean only by timing.
- Drop 2 (2026-10-13): Alt+P at 15:17:08 UTC, 13 s after a git commit whose message said "every gate passed, waiting on Aiden's Alt+P". This time it was before the final message. The clean-up (Dev attribute removed, preflight MATCH 40/40) had run first, so v173 was clean.
- Drop 3 (2026-10-14): Alt+P at 20:06:58 UTC, in the middle of the preflight. The helpers had been removed (about 20:04) and the last inventory page read (20:06:26), but the board was not up yet (about 20:12). Nothing was written after the removal, so v258 was clean, but he published before seeing the board.

- Drop 4 (2026-10-16): Alt+P at 08:40:49 UTC, seconds after the helper removal and before the preflight's results or any "ready" message. The board had gone up at 08:36, so the board-first order held; nothing was written after the removal, and v361 proved clean.
- Mid-build (2026-10-15 17:05 UTC, v294): he also published the Drop 4 build *in progress*, between gates, apparently to try it live (his satchel-flicker recording 12 minutes later was made on it). Nobody in the session knew until the published-versions list was read at the next release.
- Drop 4.1 (2026-10-17): three publishes in one day, all found only at the release read.
  - v543 at 11:17:03 UTC went out during the first preflight, before any ready message.
  - v565 at 15:03:19 UTC came after Studio crashed and he reopened it, in the middle of a fix round. It held the final scripts plus a stale test lock (an inert StringValue) that had not been cleared yet.
  - v570 at 15:35:32 UTC came seconds after a chat line saying "Boot check 178 is PASS", a minute before the board and before the preflight. It was clean only because nothing had written to Studio since the test's final sweep.
- Drop 4.1.1 (2026-10-18): two publishes, both found only at the release read.
  - v578 at 19:09:42 UTC came 12 s after a phone-test play session stopped, mid-test, on the build before its last fix. It was the same for players and carried no test attribute: the attribute lock clears each session's Dev* attributes in the very next Edit call.
  - v586 at 20:06 UTC came right after the rerun finished, before the look pass, the board and the preflight. Again, nothing had written to Studio since the sweep.

- Drop 4.1.2 (2026-10-21): v634 at 16:08:25 UTC, mid-preflight, 28 s after the last clean-up write (the parked hats) and 4.5 min after board v1, before the ready message. Clean because every clean-up write had already landed and the rest of the preflight was reads.
- Drop 4.1.3 (2026-10-21/22): two publishes.
  - v671 at 23:20:35 UTC came mid-build, after the cast swap. It held the final reviewed code plus the build's parked originals (ServerStorage.D413Stage, 2,292 instances) and LayoutProof. Nobody knew until the release read.
  - v686 at 03:29:24 UTC came about 33 s after the clean-up, which ran as ONE Edit chunk (helpers, LayoutProof, the stage, its marks, the hats). It was during the read-only preflight, with board v1 up and before the ready message. Clean because the whole clean-up had landed at once.
- Drop 4.1.4 (2026-10-22): v723 at 14:23:28 UTC, about a minute after the one-chunk clean-up (helpers and D414Stage), during the read-only preflight, with board v1 up and before the ready message. It came right after the chat lines "Play-through passed" and "Now running the clean-up in one step". Clean for the same reason: nothing wrote to Studio after that one chunk, and the Source chunks matched the mirror.
- Drop 4.2 (2026-10-23): v751 at 17:54:40 UTC, about 3.5 min after the save drill's last clean-up step, once part 2 had reported every line PASS. That was before the reviewer's re-check, the board line, the clean-up and the preflight, and about 37 min before the ready message. His "published" came about 5 hours later, after the ready message, and meant that earlier press: no second version was made. Clean because nothing that saves with the place was written after the drill's clean-up step.

- Drop 5 (2026-10-26): v796 at 00:13:32 UTC, about 3.7 min after the one-chunk clean-up (helpers, two property fixes, the live switch last) and 4 s after a chat line saying the part census matched. That was during the read-only preflight, with board v2 up and before board v3 or the ready message. His "published, yes check my Chrome" came 15 min after the ready message. Clean because the mirror dump, the preflight and the census only read.

- Drop 5.1 (2026-10-26): two publishes.
  - v855 at 14:36:51 UTC came 34 s after a capture run's play session was stopped and cleaned up. That was mid-build, with the release switch off, so live players saw the new places with their games off. Aiden played it and sent feel notes ("unable to play the kite game"). Nobody knew until the release read.
  - v867 at 16:53:27 UTC came about 2 min after the one-chunk clean-up (switch last), during the read-only mirror commit, with board v2 "Not yet" up, before the preflight read and the ready message. Clean for the same reason. His "published" came about 9 min later.

- Drop 5.2 step one (2026-10-26): the public `updated` reads 19:34:18 UTC.
  - That was about 1.5 min after a fix's re-drill play session cleared its attributes, after the fix's install, and before its review, the board and the ready message (20:17).
  - His "I published" came about 3 hours later. It was clean because no script changed after the fix, the review passed without changes, and the release clean-up wrote nothing.
  - The version number was never read: the chat closed first.

- VoxelWars v447 (2026-11-10): Alt+P at 14:05:34 UTC, 43 s after a commit whose message said the live-path play pass passed, and before the release board, his questionnaire recheck, his Studio test purchase and the clean-up. It was clean because the temporary Theme switch flip had been restored and the test lock cleared minutes earlier, and nothing that saves with the place changed afterwards. His "Published" came about 45 min later. Proven by .rbxl PROP chunk sizes (v53 as the control).

- VoxelWars v561 (2026-11-12): he asked "can we publish?" mid-Release 2, got the answer (safe but nothing new for players), pressed Publish at 23:12:03 UTC (Studio log, publishType=1) and then said "published". published-versions dates v561 at 20:12:56, which was the Team Create autosave the publish marked, not the press. At first I misread that as a mid-build press. Clean: nothing was written to Studio between the autosave and the press; proven by chunk sizes against 5a51da41.

Proving each release took Creator Hub's published-versions record ([[verify-published-roblox-version]]). On 2026-10-26 the Creator Hub Overview tab's renderer was frozen (javascript_tool timed out), and a fetch from a develop.roblox.com tab to assetdelivery failed (CORS). What worked: open the JSON API URL in a new tab and read it with get_page_text, then run the place-file fetch from the place's Version History page (create.roblox.com).

**How to apply:**
- Build and publish the review board before the release clean-up, so an early press still lands on a reviewed board.
- Then uninstall the helpers, remove Dev* attributes and run the preflight (scripts = mirror, no AgentHelpers, no TextBox, the world = baseline). From the helper removal on, treat Studio as frozen.
- Do every clean-up write in ONE execute_luau chunk (helpers, proof folders, build stages and marks, parked hats), behind the place, not-running and lock asserts, so an early press never catches half a clean-up.
- Never write "gates passed" anywhere, including commit messages, before the preflight is done. A test's "PASS" line in chat can trigger him too, so keep Studio release-clean from the last test's final sweep onward.
- After a Studio crash, first check the reopened place for test leftovers, then read published-versions: he may publish the recovered state.
- Only then announce and ask for Alt+P.
- Assume the live place can be any state of the Studio session: read the published-versions list (his Chrome, with his OK) at each release and whenever live behaviour surprises you, and keep the session's saves compatible with live at every step.
- His "published" can mean a press made hours earlier. Take the version number from published-versions, never from when he says it. On Team Create the version's `created` time is when it was saved (often an autosave), not the press: take the press time from Studio's log ([[verify-published-roblox-version]]).
- A drill's or test's last clean-up step is a release moment too: from it on, write nothing to Studio that saves with the place.

Related: [[oneshot-release-strategy]].
