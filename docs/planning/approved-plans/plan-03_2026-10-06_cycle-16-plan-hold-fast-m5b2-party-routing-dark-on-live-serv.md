# Cycle 16 plan: Hold Fast M5b2 Party routing (dark on live servers)

## Context

Cycle 15 (M5b Harbors and friends, dark) passed the full quality gate and ended at STAGE BLOCKED on
2026-09-30 17:35: one Alt+P (#36) would stage cycles 14 and 15 together. Six days later Aiden said
"continue". State: `current_cycle` 15, `game_status` playable, no CRITICAL/HIGH open (one MEDIUM, #55,
belongs to M5c), so the CLAUDE.md table says: everything green → the next `next_planned` row (TYPE C).
That row is **M5b2 Party routing**. It must ship before M5g (the live friends test), and M5g needs it
staged.

- `MatchmakingRules.route` gains party facts and a `ReserveParty` outcome, capped at
  `#World.HarborBerthOrder`. Members beyond the cap Stay, with one toast.
- Party members' harbors come from `SocialService:GetPartyAsync` (server-only, pcall, fail closed).
  `FriendsPort` gains that call plus a `NextJoinFacts` Studio fake.
- The whole party teleports on one reserved code. Each member gets their own `beginHandoff`, and their
  own `TeleportInitFailed`/`endHandoff`.
- Pure route rows cover 1-4 members, a member already in a harbor, and a party larger than the free
  berths.
- Proof is the route rows plus a solo `NextJoinFacts` drill (one real player plus synthetic members).
  The multi-member teleport can be proven only in Aiden's M5g live test.
- Finish the M5g live script's party step L9. Fold in the #35 note: align L3/L4 with the build's
  `kind=Public/Reserved` Teleport lines.

Found at the start of this session: Studio (version-6b0e880…) was started 11:00 and is on the start page,
with no place open (`get_studio_state` → "Place is not open", new studio id d239b876-…). A
`RobloxStudioInstaller` process is running. The public asset `Updated` for place 111785691949117 is still
2026-09-30T21:27:40Z, the last cycle-15 Team Create save. That cannot show whether #36 was published,
because a publish of an existing save creates no new version. Only Creator Hub Version History can.

## Approach: one full cycle, steps 1-8 (CLAUDE.md work cycle), Ultracode workflows

### Step 1: load state and reopen checks
1. Create `gamemaster/reports/cycle-016/`. Note the start time. Aiden is opening HOLD FAST himself; poll
   `list_roblox_studios` / `get_studio_state` until a place is open. Once HOLD FAST is open:
   `list_roblox_studios` / `get_studio_state` (Edit), and record the new studio_id.
2. **Reopen parity.** The place loaded from the cloud must be the gated build (mirror 15c, 45 scripts).
   - Re-run cycle 15's D0 line (`gamemaster/reports/cycle-015/gamemaster-step0.md` 0a, plus the
     cycle-15 dev values).
   - Build a studio fingerprint and run `foreman.mjs stage-diff --studio` against the committed mirror
     manifest. Run it on the unmarked v183 preview fingerprint already in `cycle-015/`.
   - Check W2 (the VoyageBoard template), 306 parts, `ServerStorage.AgentHelpers` absent, and
     `git diff --stat d030e80 -- gamemaster/src-mirror` empty.
   - Any drift is a stop-and-investigate before building.
3. **#36 status. Aiden confirmed he published cycles 14+15.**
   - Read Creator Hub Version History for place 111785691949117, read-only, to find the version marked
     Published. Expected: v183 (the Team Create save at mirror 15c) or a newer one.
   - Which browser: the built-in browser first. It is not signed in to Roblox, so use the user's
     logged-in Chrome, read-only, as cycles 5-15 did. No clicks beyond navigating and reading.
   - Then re-invoke roblox-publisher in verify mode (`Human publish: done`,
     `Version History: v<n> marked Published`, `Previous version: 158`). It runs
     `foreman.mjs probe --fingerprint … --version <n>` + `stage-diff` (and `--studio` against this
     session), and must read STAGED / IDENTICAL.
   - Then `foreman.mjs schema-snapshot --stage-version <n> --staged-commit d030e80` (v2 expected
     unchanged). Commit and push.
   - Resolve #33 and #36 with the evidence, and update #30 (rollback target v158).
   - If the probe reads DIFFERENT, stop and report before building: the stage and the session disagree.
4. **Render gate pre-check** for step 6: Client RenderStepped > 0, the display hold
   (`scratchpad/display-hold.ps1` pattern), and the computer-use grant. A Studio update voids that grant
   (open risk #6). If it is voided, ask Aiden for a click before step 6, not mid-run.
5. Headroom (loadstring compile, binary search) for every script the design touches, e.g.
   MatchmakingService, MatchmakingRules, FriendsPort, TeleportPort, PlayerData, Main.

### Step 2: architecture (TYPE C), a design Workflow (reuse cycle 15's proven shape)
Base the script on cycle 15's
`…/23e9367c-…/workflows/scripts/hold-fast-c15-m5b-design-wf_f402ec4b-37d.js`, with a refreshed CONTEXT
(as-built = mirror 15c, 45 scripts, 11 remotes; the M5b modules exist now). Its stages:
- **Survey (4 lenses, parallel):**
  - spec-vs-as-built: read MatchmakingRules/MatchmakingService/FriendsPort/TeleportPort/HarborRegistry/
    PlayerData handoff/Main in full, plus the architecture's M5b sections.
  - platform facts + testability: docs for `SocialService:GetPartyAsync`, `Player.PartyId`, party size,
    `TeleportAsync` with several players on one `ReservedServerAccessCode`, per-player
    `TeleportInitFailed`, quotas, and what Studio can prove. Cite the URLs.
  - data/security/privacy: partial group failure, no dupe, no stranger join through a party, a
    party-member location leak, and the fail-closed rule.
  - experience/UI: the "party full" toast, what a member beyond the cap sees, and copy without
    Emoji 13+.
- **Synthesize:** roblox-architect writes a PATCH LIST (FIND/REPLACE, unique FINDs) against the current
  16,174-line architecture.md. It covers a "## Cycle 16 (M5b2 Party routing, TYPE C)" changelog, route
  rows, port/fake APIs, Balance rows, DevHooks drills with exact expected lines, a Build Order block,
  walkthrough L9, Risk Areas and WAITING ON AIDEN.
- **Verify (3 lenses):** executability (apply the patches in scratch, check tables and fences), then
  correctness/data safety, then testability.
- **Revise.** Further rounds go to fresh verifiers on the revised list. Loop until no HIGH+ is left, up
  to 3 rounds (cycle 15 converged in 3).
- **Tooling to recreate in this session's scratchpad** (the old `apply_patches_any.py`/`check_md.py`
  are gone): a node FIND/REPLACE applier modelled on `…/23e9367c-…/scratchpad/apply.mjs`, which already
  enforces exactly-once matches, and a table/fence checker.
- **The Game Master files** the architect's final message verbatim to `cycle-016/roblox-architect.md`,
  applies the patches, and verifies the CLAUDE.md completeness list (header, HOOK,
  ORIGINALITY CHECK: PASS, PART BUDGET < 5000, remote validation rows, walkthrough proof attribute,
  ARCHITECTURE COMPLETE). Then it commits.

### Step 3: creation
- luau-scripter gets the full architecture inline, plus Cycle/Studio/Report path/Task.
- world-builder runs only if the patches add world (not expected).
- Verify through the MCP: the script list with byte sizes, `script_read` tails of MatchmakingService and
  MatchmakingRules, and `script_grep` for `wait(`/`spawn(`/`loadstring`/`TODO`, `--!strict`, and the
  live-safety flag greps (no SocialService/Teleport/MemoryStore call while `OpenSeaEnabled` is not true).

### Step 4: review, then 4b drills and UI
- Mirror (dump-scripts manifest + pages → `write-mirror.mjs --prune`), then `foreman.mjs mirror-gate`.
- A review Workflow runs luau-reviewer lenses in parallel (server/routing, data/handoff, client if UI
  changed). It loops scripter fix → reviewer until every lens says `VERDICT: PASS`.
- **Game Master drills** (a drill-runner agent):
  - the pure route rows (1-4 members, a member in a harbor, a party larger than the free berths);
  - the NextJoinFacts solo drill;
  - TeleportPort failure injection on one member (only that member's `endHandoff` runs; the others keep
    valid locks);
  - the dark-live parity check (no new call while the flag is false).
- ui-designer runs only if a ScreenGui changed (e.g. the party-full toast).

### Step 5: structural test
Mirror again, then `mirror-gate` must PASS. Copy the gate output to `cycle-016/gate.json`. Then
roblox-playtester runs 8/8 with the architecture inline. On NEEDS FIXES, route the fix per CLAUDE.md
step 5.

### Step 6: play-test
- Install the helpers (`node scripts/build-install.mjs`, run through `execute_luau` Edit), with the
  display hold running.
- Two computer-player calls, as in cycle 15:
  - **H:** dark live parity, the new-player tutorial and fight with the switch off.
  - **P:** the party walkthrough with the fakes. Its GOAL VERIFICATION is the attribute/value that the
    architecture names.
- Confirm `PLAY SESSION STOPPED: yes`, and that `get_studio_state` shows Edit.

### Quality gate, then step 7: record, commit, push
- **Quality gate:** reviewer PASS, gate PASS, playtester PASS, both players `Level completed: yes`, and
  no CRITICAL/HIGH open.
- **Records:**
  - `state.json`: cycle 16, last_cycle measurements, stats, next_planned with the M5b2 row removed,
    waiting_on_aiden merged. Never remove an entry.
  - `buglist.md`.
  - STUDIO.md "Now".
  - session-log and decisions.md.
- `git add -A && git commit -m "cycle 16: M5b2 Party routing (dark) …"` with the Co-Authored-By line,
  then `git push` to the private remote.

### Step 8: stage, then stop
- Run `scripts/Uninstall.luau`, and verify that AgentHelpers is gone.
- Pre-flight: D0/W2.
- roblox-publisher, with stage target universe 10767863521 / place 111785691949117. Expect
  `STAGE BLOCKED` (Path B, a build place). File a new `studio_ui` entry asking for one Alt+P for
  cycle 16, with the rollback target set to the version verified in step 1.
- Write the `=== CYCLE #16 COMPLETE ===` report, then stop.

## Critical files
- `gamemaster/state.json`, `gamemaster/buglist.md`, `gamemaster/architecture.md` (Cycle 15 changelog
  ~line 1308, Scripts Detail "M5", Build Order ~9201, walkthrough L9 ~15454, Risk Areas ~15468).
- Mirror: `gamemaster/src-mirror/ServerScriptService/Services/{MatchmakingRules,MatchmakingService,FriendsPort,TeleportPort,HarborRegistry,PlayerData}.luau`, `Main`.
- Tools: `T-Interactive/tools/mirror/{dump-scripts.luau,write-mirror.mjs}`,
  `T-Interactive/pipeline/foreman.mjs` (mirror-gate, stage-diff, probe, schema-snapshot),
  `scripts/build-install.mjs`, `scripts/Uninstall.luau`, `T-Interactive/tools/capture-studio.ps1`.

## Verification
- Every agent "done" gets an MCP readback in the TASK/RESULT/VERIFICATION/DECISION block.
- Drills print exact expected lines, compared verbatim.
- `mirror-gate` exits 0, and `gates.test.mjs` runs only if a gate is touched.
- playtester `VERDICT: PASS`; computer-player `Level completed: yes` with GOAL VERIFICATION.
- The publisher's report parsed, and `git log` showing the pushed commit.

## Risks
- **The Studio update in progress** can void the computer-use render grant (step 6). Check it in
  step 1 and ask once.
- **The display sleeps after 15 min idle.** Run the display hold before every play session.
- **The party teleport itself is unprovable in Studio** (one real client). Fakes and pure rows only; the
  live proof is Aiden's M5g L9.
