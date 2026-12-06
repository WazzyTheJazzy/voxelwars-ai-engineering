# Stage verification after Aiden's "published" (cycle 4, 2026-09-25 ~21:45-21:52Z)

Workflow `verify-hold-fast-stage` (run wf_b9a1ea1c-6f9), 6 agents:
- roblox-publisher Path B follow-up;
- a cloud fingerprint diff;
- a save and visibility check (public endpoints only, no CI key);
- three adversarial skeptics (content identity, version chain, safety and exposure).

The fingerprint chunk and its outputs are in the Game Master's scratchpad (`stage_verify/`). The same chunk ran in Studio (Edit) and in Open Cloud.

## Verdict: STAGE FAILED at verify — nothing reached the test experience

| Check | Result |
|---|---|
| roblox-publisher (Human publish: done, Previous version: 13) | `STAGE FAILED`, Failed at: verify. The probe shows placeVersion 13: 71 scripts, 1 part (Terrain), 0 spawns. Report: `roblox-publisher-verify.md` |
| Cloud fingerprint, current version | Place 210134422, universe 94771938, placeVersion 13, name "Game". Byte-identical to the fingerprint of version 13. A version-14 probe returned 404 NOT_FOUND. |
| What the test experience holds | The 2026-09-11 Gauntlet v0.3.0 stage: 71 Source-readable scripts, including `ServerStorage.Tests` (10 modules), Monetization, RoundService and DataService, plus the default PlayerModule. The non-test scripts hash-match `T-Interactive/games/_archive/gauntlet/src`. It holds 0 of the 16 cycle-4 scripts, none of the Hold Fast world, template, collision groups, HelmSeat, HUD, tags or remotes. |
| The build itself | Studio fingerprint = mirror manifest = commit 0637d55: 16/16 paths, classes, bytes and djb2. Mirror gate re-run PASS. |
| Hold Fast's own place (waiting #11) | Unconfirmed. The only cloud write today is `Updated 2026-09-25T19:43:08Z` (15:43:08 -04:00), about 2 min after the AgentHelpers uninstall. That is before asks #11-#13 were written (15:45:46 -04:00), and nothing later appears as of 21:52Z. The session is a Team Create live session (JobId set, one NetworkClient replicator, Partydude896 editing), so edits are saved to the cloud by Team Create. That write fits an autosave. Studio's PlaceVersion still reads 5. |
| Visibility | Both universes are Private and isActive false: 94771938 (named "###########", 2015) and 10767863521 "HOLD FAST". No live exposure. |
| Key hygiene | The key was loaded only inside `cloud_fp.mjs` and the probe, and used only on universe 94771938 (the script refuses any other universe). A scan of the scratch folders, the repo, git history and transcripts for the full key and for 24-character fragments found 0 matches (only counts were printed). Two Open Cloud executions overlapped at 21:47:14-16Z, which is the 2-concurrent limit, not over it. |

## Corrections the Game Master makes
- My step-8 note said the M1 world existed "only in the open Studio session". That was wrong. The place runs Team Create, which saves edits to Roblox, so M1 is very likely saved there (as an unpublished save; Version History would show it). Waiting #11 is a precaution, not a rescue.
- The publisher gave "open place 210134422, then Publish" twice. From the test place that re-publishes the Gauntlet content already there. `.claude/agents/roblox-publisher.md` step 8 now gives the route that starts in the session holding the build: Publish to Roblox As... onto place 210134422 (check-agents PASS).

## What stays open
- waiting_on_aiden #11, #12 and #13 stay, and #14/#15 are added from this run. The stage needs a publish that starts in the HOLD FAST session:
  - Route 1: File > Publish to Roblox As... > universe 94771938 > place 210134422 > overwrite.
  - Route 2, if Team Create hides Publish As: File > Save to File As... to an `.rbxl`, which Foreman could upload to the test place with the CI key. This needs a small Foreman file-stage command that does not exist yet.
- game_status stays `playable`. Rollback point unchanged: version 13.
- Minor tooling: `foreman.mjs probe` has no hard-coded universe guard (`cloud_fp.mjs` does). This goes to next_planned.

## Second follow-up after Aiden's "published as" (2026-09-25 ~22:33-22:37Z)

Workflow `verify-hold-fast-stage-2` (run wf_a30ce408-e07), 6 agents, same design. The Studio fingerprint was re-taken first and is unchanged; it still equals the mirror at 0637d55, 16/16.

| Check | Result |
|---|---|
| roblox-publisher (`roblox-publisher-verify2.md`) | `STAGE FAILED` at verify. The probe shows version 13: 71 scripts, 1 part (Terrain), 0 spawns. |
| Cloud fingerprint | Current version resolves to 13 (task path `.../versions/13/...`) and is byte-identical to the version-13 capture. The placeVersion 14 create returned 404 at 22:34:40Z. |
| Where it landed | Nowhere visible. Test place 210134422: asset Updated still 2026-09-11T13:26:34Z. Universe 94771938: still one place. Hold Fast 111785691949117: Updated still 19:43:08Z. Owned places (inventory endpoints, private included): 8, the newest created 2026-09-24, none today. Studio: still PlaceId 111785691949117, PlaceVersion 5, same Team Create JobId. |
| Visibility | Both universes are still Private and inactive. |
| Key hygiene | Used only on 94771938 (guarded runner): one execution and one 404 create. A scan of 3,610 files plus git history found 0 full-key and 0 fragment matches, with the positive control passing. |

Most likely the Publish As dialog did not complete, or Studio does not offer it from the Team Create session. The robust route is a human File > Save to File As... to an `.rbxl`, which a Foreman file-stage command would upload to place 210134422 with the CI key and then probe. That command is not written yet.

Note for when M1 does land: the test universe carries its own settings (genre Horror, maxPlayers 6, avatar MorphToR6, the text-filtered 2015 name and description). HelmService's stand-height math already handles R6, but the play-tests ran R15. A stage probe proves content, not behaviour, so an R6 play-test on the staged place would be worth one run.

## Third check, after Aiden's "successfully published" (2026-09-25 22:43Z, Game Master)

- The guarded runner `cloud_fp.mjs` ran once against universe 94771938 / place 210134422 and returned COMPLETE. The current version is 13 (name "Game", 71 Source-readable scripts, 0 non-Terrain parts, no Sloop, 0 spawns), unchanged from the earlier checks.
- Public, keyless:
  - Place 210134422: asset Updated is still 2026-09-11T13:26:34Z.
  - Place 111785691949117 (HOLD FAST): Updated is still 2026-09-25T19:43:08Z.
  - Both universes are still Private and inactive.
  - The owned-places inventory is newest-first, and its newest entry is still HOLD FAST (created 2026-09-24). No new place exists.
- The Studio session is unchanged: HOLD FAST, PlaceId 111785691949117, PlaceVersion 5, the same Team Create JobId, 16 scripts, no helpers.
- The "Successfully published" publish is not visible on any place Aiden owns. Still not staged; the rollback point is still version 13.

## Aiden's answer (2026-09-25 ~22:50Z)
"It published to the HOLD FAST place, not the test one." So all three of his publishes went to Hold Fast's own private place
(111785691949117 / universe 10767863521), where he played the tutorial. Waiting #11 (save M1) is resolved by him. The test
experience was never touched, so it is still version 13, which is the rollback point. The stage to 94771938 stays open, and the
choice of staging route or target is waiting_on_aiden #16.

## Stage confirmed on the new target (2026-09-25 ~23:05Z, Game Master via Chrome, read-only)
Creator Hub > HOLD FAST > Places > HOLD FAST > Version History:
- **Version 28, September 25 at 3:43 PM, has the Published mark.** "Show published only" lists only v28, so it is the first and only published version.
- Versions 19-27 (11:06 AM - 2:19 PM) are unpublished Team Create saves. No version exists after 28.
- v28 is the gated build. The AgentHelpers uninstall (~15:41) came before the 15:43 save/publish. Nothing has been saved since. The Studio fingerprints taken later (21:40Z, 22:34Z) equal mirror 0637d55 16/16 with no helpers.
- This is inference from Version History and Studio. The formal Open Cloud content probe on universe 10767863521 waits on the CI key scope (waiting_on_aiden #17).
- The public "Updated 19:43:08Z" is this publish, not an autosave. Aiden's later "published" / "published as" attempts created no new version.
- Rollback: there is no earlier published version. The place is Private, so nothing is exposed.
- The view filter was toggled back off and the tab closed. Nothing in Creator Hub was changed.
