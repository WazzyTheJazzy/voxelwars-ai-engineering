# Decisions (append-only)

One line per decision: date, the call, who made it, where the detail lives. Never edit
old lines; supersede them with a new one.

- 2026-06-11 - Studio named T-Interactive; workspace created. (Aiden)
- 2026-08-28 - Focus on Beastlands; Scrap Magnate left alone as "a failed but valuable
  lesson". (Aiden)
- 2026-08-28 - The CI key is restricted to a separate private test experience
  (94771938); never a live or monetized game. (Aiden)
- 2026-08-28 - Claude leads end to end; Aiden's gate is launch-eligibility review.
  (Aiden)
- 2026-08-28 - Gauntlet chosen from a five-concept slate. (`docs/2026-08-28-concept-slate.md`)
- 2026-08-28 - Beastlands v52 shipped four server fixes; two client-path fixes cut
  because they would have broken paid flows. (`games/beastlands/releases/`)
- 2026-08-30 - `ship` requires a runtime playtest record keyed on the build sha256.
  (`pipeline/PLAYTEST.md`)
- 2026-09-04 - Every `.ps1` is saved UTF-8 with BOM. (`../CLAUDE.md`)
- 2026-09-21 - Goal: a genre-to-game multi-agent build system modeled on ClaudeBlox.
  (Aiden; `docs/roadmap-genre-to-game.md`)
- 2026-09-21 - Heavy kit binaries live in a vault outside the project
  (`C:\Users\aiden\roblox-games`); the project holds code, notes and light kit sources.
  (Claude)
- 2026-09-21 - Project under git at `LifeIsRoblox/`, `core.autocrlf=false`; the nested
  Scrap Magnate repo is ignored and keeps its own history. (Claude)
- 2026-09-21 - Nothing is deleted during cleanup; superseded material and duplicates go
  to `_archive/2026-09-21/` with a manifest and undo script. Deleting duplicates later is
  Aiden's call. (Claude)
- 2026-09-21 - Kit vault backed up as its own private repo `WazzyTheJazzy/t-interactive-kits` with Git LFS, separate from the studio repo so routine clones never pull kits. `Roblox Templates.zip` stays out (identical to `vendor/kit-archives/`). (Aiden asked; Claude chose the split)
- 2026-09-21 - Gauntlet cancelled; all earlier games archived and ignored. The studio is rebuilt on the ClaudeBlox structure (Game Master CLAUDE.md, .claude/agents, gamemaster/ state, scripts/), adapted per `docs/revamp-plan.md`. (Aiden)
- 2026-09-21 - Game Master runs ONE full cycle per invocation, then reports and stops;
  upstream's never-stop / never-ask / never-conclude rules are rejected. Aiden's gates
  live in `gamemaster/state.json` under `waiting_on_aiden`. (Aiden's plan; Claude wrote it)
- 2026-09-21 - Built-in Roblox Studio MCP only, registered for Claude Code as project server
  `roblox-studio` in `.mcp.json` (`cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat`). A session
  started before the file existed cannot see it; the smoke cycle waits for the next
  session. (Claude)
- 2026-09-21 - Agent reports are parsed by exact markers (spec in `.claude/agents/luau-notes.md`
  "REPORTS AND MARKERS"); `T-Interactive/tools/check-agents.mjs` is a hard gate on the agent
  files themselves: frontmatter, section skeleton, markers, forbidden upstream rules. (Claude)
- 2026-09-21 - Script mirror = `tools/mirror/dump-scripts.luau` (execute_luau, paged) +
  `write-mirror.mjs` (djb2 hash on both sides; a truncated transfer is refused, never written
  short; prune touches only files it wrote). `foreman mirror-gate` refuses an incomplete
  mirror. The mirror is committed every cycle. (Claude)
- 2026-09-21 - Studio-first places cannot reach Open Cloud automatically in Phase 1: the MCP
  cannot save or publish a place. Publisher reports `STAGE BLOCKED` with the Studio steps
  (gate `studio_ui`) until Phase 2 adds the world export for the Rojo path. No keyboard
  shortcuts are sent to Studio through the MCP. (Claude)
- 2026-09-21 - Play-test helpers (`scripts/`) are Studio-guarded ModuleScripts installed into
  `ServerStorage.AgentHelpers` and removed before staging; no network, no desktop control,
  no package installs. Files are `.luau` because the vendored Selene parses `.lua` as plain
  Lua. (Claude)
- 2026-09-21 - Studio MCP server name is `Roblox_Studio` (Roblox's official Quick Connect
  name), registered in Claude Code's local scope with `claude mcp add --transport stdio
  Roblox_Studio -- cmd.exe /c "cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat"`; `.mcp.json`
  carries the same name and command as the project-scope fallback, so only one server
  loads. Supersedes the `roblox-studio` name above. Tools: `mcp__Roblox_Studio__*`. (Aiden)

- 2026-09-22 (cycle 1) — **The script mirror moves every source through the Game Master's context
  twice per round** (once reading the dump, once writing the page file), and a cycle needs a
  mirror round after creation, after fixes and after UI. That was the largest single cost of the
  smoke cycle. Decision: when only some scripts changed, fetch just those entries from Studio and
  patch the page file, rather than re-dumping everything. This is safe because `write-mirror.mjs`
  verifies a djb2 hash per file and refuses a mismatch, so a patched page is validated, not
  trusted. Full re-dumps stay the rule when the script set changes shape. A true incremental mode
  is a Phase 2 improvement: today a partial page marks the mirror `complete: false`, which the
  gate correctly refuses, and `--prune` would delete the files left out.
- 2026-09-22 (cycle 1) — **Raised `NOTES_MAX_LINES` in `tools/check-agents.mjs` from 600 to 650.**
  `luau-notes.md` is the shared reference every agent reads first, and it is the right home for
  cross-agent MCP gotchas; it hit its cap on the studio's first real cycle. The alternatives were
  to delete existing studio knowledge or to scatter the new notes into individual agent files that
  are themselves near their own caps. The cap is a readability guard, not a safety gate, so moving
  it deliberately and recording it here is the honest option — the Foreman gates were not touched
  and nothing was forced.
- 2026-09-23 (cycle 2) — **First real game: Hold Fast** (genre by Aiden, design by roblox-architect).
  The steal layer is bounded by a rule, not a tuning pass: ships, slots, cosmetics, Robux items,
  banked doubloons and progression are never stealable; only unbanked voyage cargo, only on the
  open sea, only from online players outside safe zones. Cargo lives only in server memory with one
  holder per item and banking is the only persistence write, which makes the purchased steal kits'
  duplication bug impossible by construction. Combat damages ships, never avatars (Minimal target);
  crew-vs-avatar combat is Aiden's questionnaire call. The kits contribute the pattern (hold-prompt
  grab, visible carry, drop on hit, victim alert, timed shield), not code. (Aiden, Claude)
- 2026-09-24 - Every T-Interactive game is voxel for now. World pieces are voxel models on a
  1-stud grid, props under about 6 studs on a 0.5-stud grid; SmoothPlastic in the game's
  palette with Neon only for lights; curves are voxel staircases; parts scripts touch stay
  single Parts. Avatars stay R15 and UI keeps the design system. Assets are generated in code
  (T-Interactive/shared-assets/voxel/), reviewed from renders, and shown live in the design
  system; Hold Fast gets a voxel re-spec before M1 builds. (Aiden; kit and rules by Claude)
- 2026-09-24 (cycle 3) — **Hold Fast voxel re-spec: how voxel models meet gameplay** (Game Master
  decisions, applied by roblox-architect in gamemaster/architecture.md).
  (1) A walkable floor that is a solid rectangle (pier Deck, hut Floor, Sloop Quarterdeck; later
  the jetty Deck, hatch coaming and stall floor) may be a Box-fidelity union, provided the Build
  Order checks that its bounding box equals the floor's box to 0.01 stud; it collides exactly
  like the floor for one part. (2) Parts that scripts only hide, weld, motor or attach to may be
  unions (one BasePart carrying the name); anything a script recolours stays a single-key Part,
  because recolouring a multi-colour union flattens it. (3) Model re-authoring the design needs
  is a separate voxel-kit task that runs before the build, not a builder improvisation. (4) The
  architecture wins over stale model-JSON notes until the notes are refreshed. (5) Until the
  Phase-2 lighting-director exists, the Game Master sets the Lighting extras, Atmosphere and
  Terrain water properties in one property-only `execute_luau` (Build Order 1b), because
  world-builder.md limits the builder to base Lighting. (6) Particle emitters are created in
  code by the client (ShipVisuals) under Attachments the builder places; the place stores none.
  (7) `ServerStorage.VoxelKit` is Game Master tooling: installed before and removed after the
  world build, never mirrored. Process: an architect revision of a long document comes back as
  a find/replace patch list, and any subagent output that overran one message is rebuilt from
  its transcript before anyone verifies it. (Claude, as Game Master)

- 2026-09-25 (cycle 4) — **Hold Fast ships stay Dynamic and server-owned; characters leave the
  server's ship physics** (roblox-architect TYPE C, accepted by the Game Master on play evidence).
  The server's copy of a client-owned character trails a moving deck by 0.27-0.38 s x speed, and a
  copy inside stern geometry shoved a stopped hull ~200 studs. Decision: collision group
  `Characters` (server, every character part) never collides with `Ships`; each client keeps only
  its own character in `LocalCharacter`, which does, so decks stay solid for the player walking
  them and no client can push, stop or steer a hull on the server. Aboard checks and prompt reach
  also test a lead point (deck velocity x 0.6 s) with 1 s of grace (never in the water). Rejected:
  a Kinematic hull (steps on clients, no platform carry, collides with nothing), per-part
  CanCollide false, and the Server Authority rewrite (revisit before M5). Helm exits: the seat is
  non-colliding, and a deferred thread waits for the SeatWeld, places the character at a fixed exit
  point with the deck's velocity, then hands ownership back; M2's CannonSeat reuses it. Game Master
  process decisions this cycle: (1) a play-test failure the player cannot explain is reproduced by
  the Game Master in its own play session before any fix is specified (bugs #9, #10, #14 were all
  found this way); (2) a motion-model change gets a Game Master reproduction against the
  architecture's numbers before the computer-player runs again (Build Order "M1 fix round" step 4);
  (3) reviewer LOWs that need no behaviour change wait for the next touch of that script rather than
  forcing another review round inside a cycle whose gate is otherwise open. (Claude, as Game Master)
- 2026-09-25 (cycle 4) — **Staging a Studio-first build that lives in its own place.** The
  documented Path B ("open the test place, press Publish") only works when the build was made in
  the test place. For a game with its own place (Hold Fast), the human step starts in the build's
  session: File > Publish to Roblox As... > universe 94771938 > place 210134422, then reopen the
  game's own place. If Team Create hides Publish As, the fallback is a human Save to File plus a
  Foreman upload of that .rbxl to the test place with the CI key (tooling still to write). A human
  "published" is never recorded as STAGED without a probe that shows a version above the rollback
  point with the build's content; a fingerprint diff against Studio and the mirror is the proof.
  (Claude, as Game Master)
- 2026-09-25 (cycle 4/5) — **Stage target per game** (decision B, Aiden). Hold Fast stages to its
  own private place, universe 10767863521 / place 111785691949117 (`state.json` `game.stage`). The
  test experience 94771938 / 210134422 stays the default stage for any game without its own place;
  Hold Fast no longer stages there (left at version 13). A Studio-first Hold Fast stage is Aiden
  pressing Publish (Alt+P) in the HOLD FAST session, verified by the Open Cloud probe plus a publish
  signal (Team Create saves also create versions). M1 was published there as version 28. Going public
  is never a stage (`live_publish`). The CI key may be used only through `foreman.mjs`
  (`loadStageKey`, pair allowlist `STAGE_TARGETS`, Private-only, exit 5 on refusal) against
  94771938 and, while it is Private, 10767863521; before Hold Fast goes public its universe leaves
  the key's scope and the allowlist. Because the stage place is also the team's build place, Foreman
  refuses any publish there (`STAGE_TARGETS` marks it buildPlace; exit 5) until Aiden's approval lands
  as a reviewed change to that entry, and restoring a stage version also reverts the build. A
  build-place stage counts as STAGED only with a completed probe, Aiden's "Successfully published"
  and Version History marking the probed version Published. This supersedes the 2026-08-28 key line and the cycle-4 "Staging a Studio-first build that
  lives in its own place" route above. (Aiden, "B"; Claude, as Game Master)
- 2026-09-25 (cycle 5) — **Tutorial guide: one amber cue at a time, screen-space.** For Aiden's "arrows
  pointing to where the user needs to go", the Game Master ran a diverge-judge-converge design round: in-world,
  screen-space and kid-first minimal designs were each scored by a player-experience judge and an engineering
  judge. The architect adopted the screen-space core (the only design with an off-screen edge arrow) plus the
  kid-first rules. Only one cue shows at a time: a marker, an edge arrow, or a pointer and ring on the button. No
  world beacons are used; they would need runtime parts and a voxel exception. The guide is client-only
  presentation from replicated state: no remote and no server change, and it can never block the HUD (started
  after all HUD wiring). Process: the Game Master checks an architect doc revision against the build by running
  its check chunk on module clones before filing it. (Claude, as Game Master)
- 2026-09-26 (cycle 6) — **Close-gate steering: straighten, then turn.** A held rudder sails a fixed circle
  (R = SailSpeeds[max] / rad(MaxTurnDegPerSec) ≈ 126 studs at ±2; 252 at ±1). A gate inside that circle never comes
  dead ahead, and easing does not help, because the ±1 circle contains the ±2 one. The test chunk and the in-game
  coach therefore centre the rudder when D < 2R·sin|rel| and turn again once the gate is outside. Also: staged
  places are compared by fingerprint and stage-diff, never by raw script counts (a loaded place carries ~53 engine
  scripts), and a build-place stage is verified at the Version History Published version with `--version`.
  (roblox-architect; Claude, as Game Master)
- 2026-09-26 (cycle 6/7) — **Stage proof: pinned fingerprint, exact engine defaults, guarded outputs.** A stage is
  proven only by `probe --fingerprint --version <Published n>` plus `stage-diff --version n` = IDENTICAL: every
  mirrored script matches by path, class, bytes, hash, RunContext and Enabled, and every extra is a row in
  `pipeline/lib/engine-defaults.json`. That allowlist was recorded from HOLD FAST v38 (Aiden's publish, the first
  pinned probe) and the test experience's v13. It holds exact bytes, hash, RunContext and Enabled per engine script,
  plus a per-stage-pair layout (HOLD FAST: StarterPlayer.PlayerModule's 51 scripts + RbxCharacterSounds' 2 = 53).
  A new row, an attributes-only change or a new layout is a reviewed change that names its source fingerprint.
  Until the test experience gets a pinned fingerprint and pinned v13 attributes, its stage-diff is UNREADABLE.
  Path A cannot reach IDENTICAL until stage-diff gains a Rojo mode. probe/stage-diff write only `.json` outside
  `.secrets` and `pipeline`, on a local drive, never a link, stream, hard-linked file or input. Every refusal
  comes before any delete, key read or request. Four adversarial review rounds found and closed each alias class
  (case, junction, symlink, hard link, UNC admin share, device path, ADS, dangling link); the suites pin each rule
  with a mutation control. (Claude, as Game Master)
- 2026-09-26 (cycle 7) — **Ground trail readable from the default camera; tutorial camera tilt at spawn and boarding
  only.** The first rendered frames showed the cycle-7 chevron trail matching Aiden's reference from a raised camera,
  but hidden by the avatar from the default follow camera (and cut into slabs near the camera). Round 2 (architect)
  counts only chevrons you can see, draws only whole chevrons at least 9 studs from the camera, uses opaque 5/3/1
  arrowheads, and adds a one-shot look-down tilt to 50° that eases in over 0.8 s, cancels on camera input, and hands the
  pitch back at the helm. The architect proposed the tilt on every on-foot leg (steps 1, 2, 5, 6, 7); **Aiden chose
  spawn and boarding only** (`Balance.Guide.Trail.TiltSteps = {1, 2}`; `TiltEnabled = false` removes it). Rejected:
  LocalTransparencyModifier on the avatar, an AlwaysOnTop highlight, zooming out, a held pitch floor. (Aiden; roblox-
  architect; Claude, as Game Master)
- 2026-09-27 (cycle 9) — **Practice ship handling: turns 3x faster, rounds your bow or stern, settles parallel.** Review
  round 2 found that with the Sloop's 126-stud hard-turn circle the M2 practice ship could not reliably come alongside:
  a kinematic twin of ShipController + AiShipService (re-run by the Game Master) showed 25-47% of approaches circling
  until the 90 s respawn (which throws away landed hits), 25-36% sailing through the player's hull, and only 31-41%
  anchoring where its broadside could bear, so most duels never fired back. Fix (NPC only; player ships unchanged):
  Ai.TurnRateScale 3 (42-stud radius), far-side rounding past the bow or stern (Ai.CrossClearStuds 70), a settle to
  within Ai.SettleDeg 15 of the target's heading before anchoring, Ai.ArriveStuds 40 -> 30. Twin: 0 respawns, 3-5%
  hull overlaps (the AI already beside you at the start), 100% can bear, median about 25 s to the duel. The residual
  overlap is a LOW for a later cycle. (luau-reviewer; Claude, as Game Master)
- 2026-09-27 (cycle 9) — **No play-test without rendering: the cycle stops at step 5 rather than run the walkthrough
  through a server harness.** Studio had auto-updated (the exe path changed), which voided the computer-use grant that
  clicks its window awake. The re-request was declined while the PC was idle, and the Client read RenderStepped 0 with
  a 1x1 viewport after restore, maximise and a play restart. Without rendering, ProximityPrompts never show and the
  HUD buttons have no size, so the walkthrough could only be driven by server-side Seat:Sit calls and remote indices.
  That would test the server but not the client path the quality gate exists to prove. The Game Master does not work
  around a declined grant with synthetic input. The server paths were already exercised by the scripters (approaches,
  return fire, sink, respawn). The cycle resumes at step 6 once Studio renders (waiting #22). Also, the Game Master
  applied the reviewer's two-line out-of-bounds fix itself (hash-gated to the reviewer's twin-tested copy) so the
  play-test runs on final code. (Claude, as Game Master)
- 2026-09-27 (cycle 9) — **Play-tests hold the display on.** On AC the PC turns its display off after 15 min idle,
  and Studio stops rendering when it does. Worse, a renderer that has slept needs a real click to wake. So before
  every play-test the Game Master starts a background SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED |
  ES_DISPLAY_REQUIRED) loop, time-boxed, and stops it when the test ends. It changes no setting: the request dies
  with the process. Changing the power plan itself is Aiden's call (Settings > System > Power). Run 2 of cycle 9 held
  rendering for 34 min this way, where run 1 lost it at about 25 min. (Claude, as Game Master)
- 2026-09-28 (cycle 10) — **M3 data and ownership rules.**
  - Schema v1 gains `fightComplete: boolean = false` before any profile exists, so it stays v1 with no migration.
  - Ownership in M3: a slot's default and any price-0 row count as owned. An equip writes only `profile.loadout`, and
    nothing is granted. When M4 sets prices, the load reconcile resets an unowned look to the slot default.
  - CannonType is deferred to M5.
  - Studio never writes the launch store `HoldFastPlayer_v1`. It uses a Memory store in local Play, and a
    `HoldFastPlayer_v1_Studio_<tag>` store only when DevDataMode is "Store".
  - Every load gets its own lock id (SESSION_ID:GUID). LockWaitSeconds is 25, and CloseBudgetSeconds is 25 inside
    BindToClose's 30.
  - The Game Master runs the data drills through the Studio-only DevHooks, because computer-player and
    roblox-playtester are read-only.
  (roblox-architect cycle-10 design rounds; luau-reviewer data PASS; Claude, as Game Master)
- 2026-09-28 (cycle 11) — **The schema baseline is recorded after every STAGED stage.** Foreman's schema-guard
  could never fire S2/S3 on the mirror path, because nothing wrote its snapshot. The new
  `foreman.mjs schema-snapshot --stage-version <n> --staged-commit <mirror commit>` records
  gamemaster/releases/.schema-snapshot.json only from a clean, committed, gate-passing tree whose schema blob equals the
  staged commit's. It refuses a same-version hash change, a lower version, and an uncommitted baseline. mirror-gate never
  writes it. S3's migration detection is now scoped to the MIGRATIONS table (hasMigrationFrom). The baseline is v1
  da333170be26db25 (stage v105, staged commit d12aecc), so M4 cannot change the profile shape without SCHEMA_VERSION 2
  and a migration. The step is in CLAUDE.md step 8. (Two adversarial reviews, 13 findings folded; a final review PASS
  with 2 LOW fixes; Claude, as Game Master)
- 2026-09-28 (cycle 11) — **M4 Treasure: the treasure loop's rules.**
  - The landing verb is a prompt, never a swim: AshorePrompt at the hatch (moored at the isle) and the IsleLanding
    bollard's "⚓ Board", which boards a carrier. A ship anchored inside the harbor also boards from its berth.
  - `Carrying` is a player attribute set only by CargoService; a carrier cannot hold the helm or a cannon.
  - Harbor cargo lifecycle: a chest is spawned, carried, floating or racked. A death while carrying floats it where
    the kid fell, owner-only (ForUserId), keeping its first pickup point. A harbor sink or respawn restores the rack at
    the berth (accepted M4 kindness; M5 floats cargo on an open-sea sink).
  - Anti-teleport: a chest stows only while the ship's HullRoot is within `Cargo.MaxStowFromPickupStuds` (250) of the
    chest's first spawn pickup, which a drop never moves. TreasureSpawner warns at boot if a spawn point breaks it.
  - BankService is the only doubloon writer (credit on a bank, spend in Shipwright_Buy). PlayerData.update commits only a
    reconcile-clean draft; spend and credit validate their own amounts.
  - M3 rows stay free forever; the new rows cost 50 / 150 / 400 earned doubloons as game balance, never Robux.
  - The daily gift chest is claimed at grant time in `dailyClaims.Streak` (brief 2b). A full rack shows "Hold full,
    bank first" and writes no claim.
  - Save-soon, the failed-save retry and the 25 s take-over were re-weighed for M4 and kept.
  (roblox-architect cycle-11 design rounds 1-3 and U; luau-reviewer money, cargo, client PASS; Claude, as Game Master)
- 2026-09-28 (cycle 11) — **PlayerSchema v1 → v2 is additive.** v2 adds three keyed maps (`dailyClaims`, `upgrades`,
  `records`) and an explicit, idempotent `MIGRATIONS[1]` that seeds `dailyClaims.Streak` from a v1 `loginDay`, so a
  gift claimed on v1 today is not granted again. Later milestones add Ids to these maps, not new fields.
  `Data.StoreName` stays `HoldFastPlayer_v1`. After v2 profiles exist, restoring stage v105 or earlier makes them
  read-only (Newer) on that build: restore only with Aiden's approval, knowing that banks made there are lost. The v2
  baseline is recorded after the cycle-11 stage (CLAUDE.md step 8). (brief 2a; schema-guard v2 over v1 clean; Claude)
- 2026-09-28 (cycle 11) — **Content expansion order (Aiden, via the "Gameplay system explanation" session's brief).**
  Cycle 12 Charts (maps, dig spots, a bonus chest; claimed at grant time in `dailyClaims.Chart`); then M5 Open Sea with
  friends routing as a hard requirement; then Hold (8, then 10 rack slots) after M5; then M7 Harbor pride (regatta
  personal best, then a leaderboard and trophies) and M8 Captain's Log (log and mascots; fishing only after an
  Originality re-check against Fish It). M6 Cosmetics floats on Aiden's pricing gate #8. **Hold is never sold for
  Robux:** HoldUpgrades rows carry no productKey and never enter ownedCosmetics or ownedWeapons. Avoid list: sea
  monsters or a Kraken, bigger ship classes, free-form building, ghost ships or night storms, avatar combat, eggs or any
  paid random item. Charts' DailyCharts rows are `{DayMod, IsleId, DigSpotId, BonusTypeId}`; Renown and TideEvents move
  to M5; HarborBounds MinZ is -900. (content-expansion-brief.md; Claude, as Game Master)
- 2026-09-28 (cycle 11) — **Review LOWs with proven code are folded in, not deferred.** Fix round 2 took the cargo
  reviewer's two optional LOWs (the flow-keyed compass; the stow-reach boot warning) with the client MEDIUM and LOW,
  because each came with replacement code and a proof, and each removed a silent failure mode. LOWs that need new
  design (a carrier off the ship away from the isle; the cue back to the ship after a reset ashore) go to next_planned.
  (Claude, as Game Master)
- 2026-09-28 (cycle 11) — **Every glyph must render; the doubloon is 🟡.** The step-4b captures showed the coin emoji
  U+1FA99 as an empty box. Drawing every glyph the game uses in Studio found two more: U+1FA9C (the Overboard icon,
  live since M1) and U+2715 in GothamBold. Emoji 13.0 and later is not safe in the engine font. The replacements are
  🟡 (a plain gold disc, no "$", so no cash or gambling look), 🏊 and ❌. The UI Brief's glyph rule makes the
  ui-designer and the reviewer check it, and the playtester's Test 5 scans for the three known boxes. A new glyph is
  drawn and captured before it ships. (gamemaster-glyph-check.md; architect W; Claude, as Game Master)
- 2026-09-28 (cycle 11) — **A Team Create disconnect is recovered, then proven.** HOLD FAST's Team Create session
  dropped mid-cycle (RCC-288) before any write. The Game Master pressed the dialog's Reconnect (a Studio recovery,
  not a publish or a setting), then proved the place byte for byte against the last mirror (36/36 scripts, parts and
  tags) before any agent wrote again. The reconnect had renamed the session's DataModel to "Place3"; the Game Master
  set `game.Name` back to "HOLD FAST" (session metadata, not saved). (Claude, as Game Master)
- 2026-09-28 (cycle 11) — **A Roblox engine update to the inserted PlayerModule is recorded, not waved through.** The
  v132 stage-diff read ENGINE_CHANGED on three PlayerModule scripts. Re-probing the immutable, previously published
  v105 showed the same new copies where the cycle-10 probe of v105 had the old ones, which proves Roblox's server inserts
  them at load. The new copies became engine-default rows (sources v105r and v132, fingerprints filed in the cycle
  folder), with the stage-diff test updated in the same reviewed commit. A same-version re-probe is the standard evidence
  for this in future. (engine-defaults-v132.md and -review.md; Claude, as Game Master)
- 2026-09-29 (cycle 12) — **Charts: one daily map, dug at the X, paid through the bank.** The Chart chest is granted by
  BankService.grantChart, which claims `dailyClaims.Chart = today` in the same profile update and then stows the chest;
  if the stow fails, the claim is undone, judged by the rack's chest count before and after (never by type, because a
  Chart chest may already be aboard). The dig needs your own ship freshly anchored at the isle (`landingOf` read at dig
  time), the held map's spot to equal the mound's own id, and server reach; carrying a chest never blocks it. The map
  is session-only (never saved), with MapGraceDays 1. The chest is a fixed 150 🟡, shown on the board and in the take
  prompt. A day change invites only kids already past the treasure chain (one invitation). There are four dig spots,
  no schema change and no new remote. The compass points to the isle until you are moored there and is empty while
  moored there; M4's no-arrow rule while moored at home with cargo aboard stands. "⚓ Board" is on every berth. (Build
  Order Charts step 8; roblox-architect r1-r3 and T; Claude, as Game Master)
- 2026-09-29 (cycle 12) — **Script-changed billboard text uses a fixed TextSize, not TextScaled.** ChartBeacon's glyph
  changes to "X" at the take, while its anchor jumps about 1,000 studs off-screen. A TextScaled label changed off-screen
  never lays out (TextBounds 0,0), so the X never drew, though every property read was right. The Game Master overrode
  the UI Brief: TextScaled false, TextSize 48, with no UITextSizeConstraint (it acts only on scaled text). The stroke is
  3 px (the ui-designer's choice, over the Brief's 2). Beacon checks now read TextBounds or a capture. (#40;
  gamemaster-step4b.md; luau-notes; Claude, as Game Master)
- 2026-09-29 (cycle 13) — **Post-Charts LOW batch decisions.** (roblox-architect r1-r2, gamemaster/reports/cycle-013/; Claude, as Game Master)
  - **"Chest worth 150 🟡" (#42).** The board and the take prompt state the chest's value, never in a price shape ("· 150 🟡" read like a cost beside a 0-doubloon wallet). The copy is the architect's decision, not a gate.
  - **R1's rescue cue.** Far from the isle (flat distance to Landing.IsleMoorPoint above `Guide.IsleNearStuds` 400: HarborSpawn is 942 away, the isle's farthest edge 201), a kid reset ashore at treasure steps 3-4 is cued to the shown ReturnButton before any ladder, so the guide never sends them on a 900-stud swim. On the isle the chest beacons lead. GuideView gains one statement and no local (191/200).
  - **#36's carrier rule.** A BoardPrompt serves a carrier only where BoardingService boards one: a berth while moored there, or the IsleLanding bollard while moored at the isle. Anywhere else a carrier is guided aboard like anyone off the ship. The accepted residual (a ship out of stow range, and #47's far carrier) waits for the DropButton guide item.
  - **Patch before Bail (#33).** The engine shows one prompt per key (OnePerButton, nearest), so at the bail stand point a hole prompt in reach can win. The behaviour is accepted and documented; step 9.3 reads all three outcomes.
  - **#28 and #29 accepted.** #28 is the trail's target-end band, and NearCameraStuds is the wrong lever. #29 is visual only: AiShips never collide with ships or characters (proved at boot). Patrol avoidance moves to M5.
  - **Close rules for #32 and #46.** #32 closes when every observed climb boards across two cycles with diagnostics armed (10 climbs: cycle 12 4, cycle 13 6); a refused line reopens it. #46 stays open one more regression after a clean one (0 of 4), and each miss is classified by its client log.
  - **The render gate.** Every play session starts the display hold first and confirms RenderStepped > 0 before any read. With no frames the engine shows no prompt at all, so a sleeping renderer voids prompt-driven steps too, not only captures. A computer-use mouse move over the Studio window wakes a display that slept on its idle timeout (session S run 1).
- 2026-09-30 (cycle 14) — **M5 Open Sea is sliced, and M5a builds dark foundations.** (roblox-architect r1-r2, gamemaster/reports/cycle-014/; Claude, as Game Master)
  - **Slices M5a-M5g.** M5 as specified (reserved harbors and teleports, friends routing, crews, the steal layer, renown, tides, the open-sea world) cannot be built or proven in one cycle: teleports do not run in Studio, the steal layer and crews need two players, and our proof tools have one client. M5a (this cycle) is the mode resolver, Pier2/Pier3 with Berth5-8, the harbor's safe water and the open-sea cannon zone; M5b harbors and friends routing; M5c steal (proven from both sides with Studio synthetic rivals); M5d crews; M5e the open-sea world and the load drill for gate #9; M5f renown, tides, cannon types, per-isle charts, patrol avoidance; M5g live enablement.
  - **No public open sea before friends routing passes Aiden's live test.** `Balance.Server.OpenSeaEnabled` is false in every build before M5g, so every live server is a Harbor. M5g sets it true only in a build staged to the Private stage, where Aiden runs the live multi-account test; live_publish needs that pass, and a fail reverts the flag. Every reviewer greps the flag. M5b's routing code is dark on live servers while the flag is off.
  - **The server mode is fixed at boot.** The pure `MatchmakingRules.modeFor` decides it once in Main, ShipRegistry caches it, and a later write to the attribute is put back. Studio reaches the open sea only through the Edit-only `ServerStorage.DevServerMode`; there is no runtime mode switch.
  - **World and rules.** The harbor's SafeZone is the separate `HarborSafeZone` apron (the BankZone keeps its box and tag). Course buoys no longer collide (this reverses cycle 4's "buoy pins stay by design"). Each mode has its own berth order (Harbor 1-4). `OpenSeaBounds` equals `HarborBounds` until M5e. An open-sea server has no practice ship. The shore steps narrow and gain six stubs.
  - **Later-slice design fixed now:** routing on join and the session lock kept across a teleport (M5b); graduation derived, never stored (M5b); one registry key per player in a harbor (M5b); the steal economy, including `originUserId` kept as the victim's after a grab (M5c).
  - **Rejected** (reasons in roblox-architect.md, DECISION SUMMARY): floating the rack on an open-sea sink; avatar knockback; reusing the pickup order for the grab; releasing the lock before a teleport; tagging the BankZone as the SafeZone; a runtime SetServerMode DevHook; routing as the first slice.
  - **#55 rated MEDIUM, not HIGH.** Call O found that at the isle mooring, E at a forward cannon's stand point fires "Go ashore" (both E, OnePerButton, 5.9 studs apart). It exists only on an open-sea server, which no live player can reach before M5g (in Harbor mode the cannons show only in SparringWaters, 271+ studs from the isle mooring), and the goal was still reached with an aft cannon. It must be fixed in M5c's prompt layout before M5g.
- 2026-09-30 (cycle 15) — **M5b Harbors and friends: friends routing built dark.** (roblox-architect r1-r3, luau-reviewer data/server/client, gamemaster/reports/cycle-015/; Claude, as Game Master)
  - **HarborRegistry is the place's second store module**: a MemoryStore hash map `HoldFastHarbors_v1` with `s_<psid>` (the reserved code, server memory only), `h_<psid>` (members and berth claims) and `u_<userId>` keys; resolved lazily in pcall, only live and not in Studio; every call `pcall(map.X, map, …)` inside a bounded retry and a per-server bucket of 40 + 80 × #Players units a minute; readers fail closed; one pure cancelling claim transform is the harbor cap (Max Players is per place); an emptied harbor removes its keys and its refresh writes nothing (data review #1). Signed off by luau-reviewer (data r2). The docs say "The data in MemoryStoreService is isolated between Studio and production" (2026-09-30); Studio still uses only the Memory adapter.
  - **The reserving server writes `s_` and the reserver's `u_`**, because a reserved server cannot learn its own code. Codes never leave server memory; no TeleportData is sent or read; the [HF-M5] server-output lines (fixed formats, no code) are M5g's evidence channel.
  - **The handoff needs no schema change**: a session field plus the Handoff attribute; `_lock` is unchanged, DataState never reads "Saving", there is no early take-over token, and beginHandoff always makes one lock-keeping write. `hand.sent` is set before the send, so a watchdog resume after a started teleport skips the daily gift.
  - **Route on join** runs before markReady, the gift and the chart; a failed voyage resumes them. An ungraduated player who follows a verified friend stays with that friend (Stay/FollowFriend); presence is checked before the harbor. Graduation is derived, never stored.
  - **Privacy**: the friend list reaches the client only through Harbor_FriendList (userIds and free berths, to that one player), never a Player attribute; the Studio client never calls GetFriendsOnlineAsync; Studio friends are synthetic (9000000001-9000000099).
  - **Dark rule**: one predicate, voyagesLive / the VoyagesLive attribute, plus the DevVoyagesDark live-parity path for Studio tests. Party routing moves to a new slice M5b2 (it needs two real players in one server). Friend visits and their privacy exposure are an Aiden live_publish question before M5g (waiting_on_aiden #34).
  - **Session B's reading of STUDIO.md risk 7**: a DevHooks call inside local Play may make PlayerData write or read its own `HoldFastPlayer_v1_Studio_<tag>` key (B1's lock-keeping save, B3's PeekStore), as cycles 10-12 Part B did. No execute_luau chunk except the read-only probe calls DataStoreService. Tag c15h1 used once.
  - **Accepted**: the NotSavingVoyage toast wraps on phones narrower than ~755 px, as NotSavingChart was accepted.
  - **Tooling facts learned**: the MCP screen_capture does not draw BillboardGuis (judge beacons with capture-studio.ps1); an off-screen ProximityPrompt is not shown, so drills face the camera first; drills time with os.clock/os.time, not DistributedGameTime.
  - Rejected, with reasons in roblox-architect.md (DECISION SUMMARY): the M5b1/M5b2 split of the hint and join, a FriendHarbors player attribute, DataState "Saving" as the freeze, a `_lock` save counter, a separate TeleportRetryRules module, an optional real-MemoryStore Studio smoke drill, a dev FailSave hook, the VoyageIntro toast, a per-harbor rejoin cooldown, destination re-check `j_` keys, a code hash in logs, clearing Handoff in onJoin.

## 2026-10-06 — Cycle 16: M5b2 Party routing (dark on live servers)
- **A party is routed together.** Members still joining go into one harbor when one is not graduated; otherwise they stay with a member who already plays (Stay/PartyHere). The party's same-server rows (record, PartyHere) come after the final reasons and before M5b's follow rows; its away and new-harbor rows come after them, so an explicit follow wins.
- **The party's teleport is per-member sends that share one reserved code.** There is no group TeleportAsync, and TeleportPort is unchanged.
- **One server-local record per party** owns the reservation and the announce (with pre-claims). Its harbor is withdrawn only when no hand is open and none can have landed. A leave never withdraws. An unlisted party harbor sails unclaimed, as ReserveSolo does.
- **No loop.** A member who sailed from a record is never routed back into it and never opens a second record beside it. It is re-routed without the party instead: a graduated member stays, any other gets its own harbor (round 3 caught R2's override sending a graduated member to a solo harbor).
- **Over the cap.** A member past the 4 berths keeps M5b's default (graduated: Stay; otherwise its own harbor), with one toast that names nobody (Messages 36). Places go by arrival order.
- **The away-harbor pull is for players who are not graduated** (no loop). It needs a verified friend, and Aiden's friend-visit answer (#34) governs it too. Members starting in one server share their party's own harbor; the platform party is the consent.
- **The first decider leads.** There is no gather window, only a bounded poll inside JoinFactsSeconds for members still loading. A peer counts as joining only once its own decision began on a writable load (`_joinWritable`); a peer still loading, Failed or Newer is not counted and decides on its own arrival.
- **FriendsPort is the only SocialService/PartyId/GetPartyAsync file**, comments included. It never reads ReservedServerAccessCode; party answers are cached 5 s and fail closed. attempt re-checks isClosing before every send. `[HF-M5] Party` is the one new evidence format.
- **Accepted risks:** the cross-server party race (LOW; no p_ key, no party id stored); bug #60 (a party withdraw can delete the reserver's later solo listing until the next refresh) logged, not applied mid-cycle, so the reviewed code and the drills' registry expectations stay in step.
- Rejected, with reasons in gamemaster/reports/cycle-016/roblox-architect.md (DECISION SUMMARY): a group TeleportAsync; a PartyGatherSeconds window and a pure partyStep coordinator; claimGroup; a p_<partyId> key; ungraduated-first filling; "everyone stays" for parties larger than the cap; a FullToastDelaySeconds row; a Group line; label= and group= on the Teleport line; a TeleportPort single-player assert; a PartyId re-read before each send; a separate PartyHarbor module; the Party Simulator.
- **Tooling facts learned:** a computer-use open_application on Roblox Studio launches a second, empty Studio (focus with studio-front.ps1); after an update Studio may reopen a local AutoRecovery file, so check the place name and placeId before building; the develop published-versions API (signed-in, read-only) is the reliable read of which version is Published.

## 2026-10-07 — Cycle 17: M5c1 Steal (dark on live servers) + bug #55
- **M5c is split.** M5c1 (this cycle) is the steal core. M5c2 (before M5d) adds Crew_Splash, the RivalCarrier dummy, StealView (chase marker, splash button, shield badge), owner-only shield and Protected delivery, a PvP respawn grace and a stow travel-time floor. The M5g live gate needs M5c2.
- **One let-go placement** (CargoService.releaseStolen) from every path. A floated stolen chest re-anchors its stow point, and a floating chest is never stolen.
- **A stolen chest has one owner of record: its first victim** (fix round 1, review c17 #1). Every re-grab keeps the victim keys and re-stamps only payoutPercent and the stow anchor. Its let-go, its salvage and its reclaim follow the first victim. Only the first victim reclaims clean, from any rack. A robbed robber gets the toast, the shield and the pair lock, never the chest. This improves the reviewer's priorStolenFromUserId draft, which still let an alt pair launder; with one key a pair can never take more than 75%.
- **Every real carrier's let-go runs under the r4 pcall** (letGoCarried, letGoInClear). A despawn or a failed restore lets a stolen chest go instead of destroying it (review c17 #2, #3).
- **PvP (rules 2-3, open-sea only):** ships only, no avatar effect, no sink credit. A Protected target takes no player hit and a Protected shooter deals none. A ship inside safe water grown by 40 neither takes nor deals a player hit (r2). PvP water stays capped.
- **A thief needs his own ship outside the grown zone, not Sinking, to grab** (r2, r3). A carry lets go within about 0.25 s when the thief's ship is missing, Sinking, inside the grown zone or Protected (the mid-carry Heartbeat, r3).
- **The shield is keyed by the owner** (r2), so a sink or a respawn keeps it. Shield and Protected live in server memory, never in attributes.
- **Money in whole percents:** the thief gets 75% × payoutPercent and robberies +1; salvage is 25% to the first victim with timesRobbed +1; a low-tier victim pays 25% (tierOf is 0 until M5f).
- **The StealPrompt** exists only while the ship can be robbed. A server hold check, standingOn with no grace, an Include ray and a 1.6 s rate limit gate it. endProtection runs after canGrab.
- **Bug #55:** on open-sea servers only, the nearest of your own hatch AshorePrompt, BailPrompt, RepairPrompts and CannonPrompts wins (HudController, client only, no template change).
- **Accepted while dark:** the character position is client-reported, so the stow anchor bounds a teleporting exploiter only to 250 studs (M5c2 adds the travel-time floor); a shield bought with a second account (M5c2 decides).
- **Studio proof:** one Studio rival at a time (negative owner keys, DevHooks only), refusing blocked spots; a stowed stolen chest returns on the thief's leave.
- **Process:** four design rounds closed three gameplay holes before any code (band immunity, a thief parked safe while carrying, the shield lost on a sink) and a Sinking-ship dodge. One review fix round. 43/43 drills and three play-throughs passed.

## 2026-10-07 — Aiden: cannons only damage ships (#7 resolved)
- Aiden's declaration for the maturity questionnaire: **cannons only damage ships.** Cannon combat (the M2 practice ships, and from M5g other players' ships at sea) never harms an avatar; there is no blood and sinking is cartoon. The build already enforces it: HullService applies hits to hulls only, and the cycle-17 PvP rules hit ships only, with no sink credit, never into or out of safe water and never on or from a Protected ship. Future slices (M5c2's splash, M5d crews, M5f cannon types) must keep it; any avatar effect would reopen #6/#7. Aiden enters the questionnaire answers himself in Creator Hub.

## 2026-10-08 — Cycle 18: M5c2 Splash and chase (dark on live servers)
- **Steal_State is the owner-only channel:** a server→client RemoteEvent, FireClient to that player only. It carries numbers and one boolean (your shield deadline, Protected, voyages left, chase uid) and is pushed on a change. Protected is shown only for a writable profile. No attribute, since attributes replicate to every client, and Ui_Notify toasts every index.
- **Crew_Splash is connected on every server before StealService's Harbor return:** RateLimiter first, then `_live`, so a Harbor server rate-limits and drops it and writes nothing.
- **The splash is first-victim only:** it targets carriers of chests whose stolenFromUserId is you. It uses a 120° full cone and a 10-stud range from the server's own facing, with a lead-point second try after a range or cone miss. The cooldown is 4 s on the client and 3.5 s on the server, and a refused press never extends it. Target immunity is 4 s. The chest goes home through releaseStolen. Cargo-only: nothing moves, damages or knocks back an avatar (Aiden's #7).
- **A shield bought with a second account is ACCEPTED:** it moves no value. robberies and timesRobbed never feed a tier, renown, reward or board (the M5f invariant), and M5g analytics watch repeat pairs.
- **The respawn grace** is armed at a sink respawn and starts when you leave safe water. Your grab or your own cannon contact ends it. It never makes an attacker immune.
- **The stolen-stow travel floor** is 34.8 studs/s (the true maximum body speed) with a 16-stud slack. It applies only to stolen items (grabbedAt), so Harbor's stowSlot is byte-identical.
- **An OpenSea sink sends stolen rack chests home as held data** (model nil, holder "held", letGoInClear), never by a drop ray under a sinking hull.
- **The Studio RivalCarrier** is an anchored R15 built before its grab. Fix round 1 (bug #63): the engine forces CanCollide back on for R15 torsos, so the dummy now sits in a Studio-only collision group, `DevNoCollide`. It is registered at first use, collides with nothing, and fails closed with `refused carriergroup`. rivalSpotBlocked also excludes the carrier. No live server registers the group.
- **The far drill rival** sits at 120 studs starboard, for the travel-floor drill.
- **Bug #61 is not folded in:** any fix changes the live Harbor HUD. It goes to the next Harbor-visible slot.
- **Process:**
  - three design rounds;
  - Roblox maintenance cut the Team Create session mid-cycle. The build was proven safe in the cloud save v214 by an Open Cloud probe, and the review ran from the hash-proven build tree;
  - one fix round, from a drill miss on a Studio-only dummy.
- **Tooling:**
  - studio-front2.ps1 moved into T-Interactive/tools.
  - capture-studio.ps1 now refuses a minimized window.
  - The Studio Assistant resets CameraType after every execute_luau chunk, so a held camera stays inside one chunk while a background capture runs.

## 2026-10-09 — Aiden: crews are tested with bots; real two-player proof at M5g (option 1)
- Aiden asked whether bots could test crews, then chose **option 1**:
  - The M5d quality gate uses Studio-only bot crewmates: server-side synthetic members with negative keys, driven by DevHooks, as the rival ships and the RivalCarrier were for M5c.
  - The real two-player proof comes only from Aiden's M5g live test on the Private stage, with a second account.
- **No local two-client Studio probe.** The StudioTestService / Party Simulator idea (architecture WAITING ON AIDEN, cycle 14) is declined for now, and the one-client testing rule stands.
- **What bots cannot prove**, and so the M5g live script must cover:
  - a second real Player's saved split share;
  - the invite as a second person sees it on their screen;
  - a second avatar's physics.

## 2026-10-10 — Cycle 19: M5d1 Crew core (dark on live servers)
- **M5d is split.** M5d1 Crew core (cycle 19) builds the crew engine. M5d2 Crew invites and crew steal (cycle 20) adds the Crew_Invite / Crew_Respond / Crew_State remotes with their CrewView client and a ui-designer pass (R1 requires a remote to ship with its client), the anti-harassment set and the full crew steal layer.
- **CrewShipId is the one crew attribute.** It is open-sea only and never read for a decision on the server: CrewService's own compare-before-write and its Studio-only DevHooks reads are the only reads. There is no ShipId player attribute, and no Teams or tags for crews.
- **A member keeps his own ship, laid up at its berth.** The join rule (CrewRules.joinRefusal) refuses a member whose ship is not laid up or whose rack is not empty. Each player commands one ship, over a closed verb set (Helm, Cannon, Stow, Repair, Ashore, Bank). Bank is the captain's alone.
- **Shared ship rules:**
  - membersOf counts for StopWhenEmpty;
  - real members are persistent streaming players of a real captain's crew ship.
- **The split:**
  - the divisor counts writable members only;
  - floor per member, the remainder to the captain;
  - unwritable members are skipped with CrewShareMissed;
  - a failed member write moves back to the captain in the same frame;
  - stats go by part, and the own-value part is a stat only.
- **Protection and grace:**
  - Protected means every member is Protected;
  - the shooter side stays the shooter's own Protected, and ProtectedShot reads the shooter's own protection;
  - the respawn grace belongs to the firing ship.
- **Grabs:** the crew-hop lock (both ways, keyed by UserId, Crew.LeaveGrabLockSeconds 180) and an interim refusal of every member grab until M5d2.
- **Leaving:**
  - a leave never moves an avatar (forceRelease, never placed);
  - Main's leave runs CrewService.clear first.
- **Studio synthetic crewmates** use keys -2001 and down, with a ledger in place of a profile, per Aiden's option 1 (bots carry the gate).
- **Open questions for M5d2 and M5f:** each paid member gains voyagesBanked +1 per crew bank that holds an own chest, and a Protected member's stolen share leaves his protection untouched.
- **Process:**
  - three design rounds;
  - a pause after step 5, at Aiden's request, then a resume with parity re-proved;
  - 29 drills and three play-throughs passed;
  - one drill line was a test-method VOID: H6b's give hit a slot already filled by H5;
  - every agent chunk and report passed the two-client check.

## 2026-10-10/11 — One-shot game: Giant Pumpkin (Weigh-Off)

- **One-shot mode (Aiden):** the studio struggled to release Hold Fast, so Aiden asked for a small, high-retention game built and released inside one session. It lives in its own folder, `T-Interactive/games/giant-pumpkin/` (own state, architecture, mirror, foreman.json, reports, releases), and never touches `gamemaster/`; Hold Fast stays paused at cycle 19 (#42).
- **Concept (Aiden, from three researched options):** Giant Pumpkin, a cosy autumn-fair idle grower: one giant per slot that never stops growing (W = K·√minutes), offline growth capped at 8 h, a global 5-minute restock, free real-age mutations, a pausing 7-day gift calendar, a 28-cell index, records and shouts. Voxel art, Minimal label, no free text, no paid random items. Title: **Giant Pumpkin Weigh-Off** (Aiden).
- **Finish line and purchases (Aiden):** Public this session; 3 game passes (2x Growth 299, +1 Patch Slot 249, Brass Watering Can 149) and 4 developer products (Coins S/M/L 49/149/399, Instant Grow 39), priced after a live market comparison (Steal a Brainrot, Steal An Egg, Fish It, Grow a Garden). Developer products use Managed Pricing (Aiden agreed to the one-time acknowledgement and declared "My experience does not allow trading or gifting"); passes keep Roblox's default (off). Created by the Game Master in Aiden's Chrome with his per-step approval.
- **Process (Game Master):** one architect call from a fixed design brief, then scripter and world-builder in parallel, three review lenses with fix rounds and focused re-reviews, ui-designer, mirror-gate, roblox-playtester, six Studio drills, and a computer-player play-through. roblox-publisher was skipped: it is wired to `gamemaster/` and the CI key must never cover a universe that goes public. Release is Aiden's Alt+P plus read-only live checks.
- **Receipts wait for a loading profile (review 05 #2):** ProcessReceipt now waits up to 60 s via `PlayerData.waitForWritable` for a profile still on its way to Ready, because Roblox re-sends pending receipts at join; an unwritable profile still gets NotProcessedYet at once (drill D4 proved both).
- **Release (2026-10-11, Aiden):** Aiden chose "Claude does Creator Hub": he pressed Alt+P himself (v39), the Game Master set the store page and settings in his Chrome, and the questionnaire answers and the Public switch were each his explicit yes. Questionnaire: all 17 sections No, label Minimal (no descriptors, no non-compliant regions). Public at 16:01 ET with "Exclude from recommendations" off, so the game can appear in Recommended For You. New games reach 16+ until the engagement gate.
- **Where the settings live now:** Max Players is the place's Access page ("Maximum Visitor Count"). Creator Hub has no avatar page, and the experience was already R15-only (`universeAvatarType: MorphToR15`). Console stays off: gamepad UI was never tested.
- **Rollback is the Audience switch.** Setting it back to Private is the real undo. Version History holds only v2/v3 (the empty A1 baseplate) as older published versions, so a restore would publish an empty place.
- **No CI key for this universe, ever.** It is public; probes and Open Cloud stay with the stage targets. Live proof is the Studio-to-mirror hash parity at publish time plus the read-only web checks.

## 2026-10-11/12 — Giant Pumpkin v2, Drop 1 "Feel, goals and life" (live as v99)

- **Direction (Aiden, from the experience-designer's board):** 1A painted fair, 2A a bubble beside the pumpkin, 3B one satchel for seeds, Index, treats and the gift, 4B crop shows through a mutation. Store copy for the passes and Instant Grow in plain words; the +1 Patch Slot sign hidden until a new player's first weigh-in; the coin bags read "+3,000 / +15,000 / +60,000 coins" (Aiden, "Keep the words"). Product and pass ids, prices and the save schema (v1) unchanged.
- **Player gates added to the v1 gates:** fresh eyes (a context-free reader judges an ordered set of phone screenshots: the main loop and the next goal must never be unclear), blind play (no instructions; the Game Master reads TutorialStep and PumpkinsSold on the server) and a before/after board for Aiden. Fresh eyes failed twice and drove the goal-chip design; both failures were real.
- **Goal chip (architecture-v2 A5):** an Index row is a goal only from 2 cards found; a shown goal holds 60 s and then yields only to a goal at 100% or one ahead by 0.23 in standing (Ribbon standing = best of growing and Heaviest over the rung); the first goal reads "Weigh your first pumpkin" with a ripeness bar, and the first weigh-in announces the White ribbon ("First ribbon!", then "White ribbon earned!"); an affordable plot draws its trail once by itself; the picker waits for PumpkinsSold to be published, or a returning player would get a false "ribbon earned!" while their data loads (re-review 6).
- **Bars must read as full:** contrast is measured against the chip track as drawn (#4a2e1a at 0.78 over the face = #cebb9e), at least 3:1: Plot and Gold bars #7a5a10, the ripeness bar #a8480c; Green, Red, Blue and Purple keep their rung colours, which read by hue.
- **Find seeds always answers (blind play):** a press turns the camera's yaw along the sparkle trail when it is more than 60 degrees off, and the dots pop.
- **Gates re-run on the exact release build:** after the presentation-only fix rounds 3-7 the structural playtest (8/8) and the walkthrough player (Level completed: yes) ran again on the build Aiden published; test helpers out before the publish.
- **Release:** Aiden pressed Alt+P as soon as the session reported every gate passed (v99, 2026-10-12 13:54:29 UTC). Lesson: remove test tooling before announcing that the gates passed. The published file was checked for the helpers through Creator Hub's own records (published-versions; v99's place file holds 30 ModuleScripts, the game's own). Rollback now has a real v1 build to restore (v40), besides the Audience switch.

## 2026-10-12/13 — Giant Pumpkin v2, Drop 2 "The Weigh-Off" (live as v173)

- **Direction (Aiden, from the experience-designer's board):** 1A the weigh-off at the stage, 2A rosettes on your patch gate, 3B a marker on the HUD, 4A fair growers weigh in too. Defaults kept: rosettes orange, teal and rose; Fern ~120, Theo ~350, Mabel ~900 lbs. Scope: no entry fee or betting, no trading, stealing, pets, rebirth, weather or new Robux products.
- **Contest rules:** a 10-minute round on the server clock (the same on every server); each player's heaviest pumpkin of the round counts and weighing in is the entry; every entrant is paid (1st half the weight in coins, 2nd a third, 3rd a fifth, others a tenth, with minimums 40/25/15/10); the growers are fixed weights, not players. Places and coins come only from the server, and each round pays once (drills, re-reviews).
- **Schema v2, additive:** `contest.{firsts, seconds, thirds, entered, lastRound}` through a migration; Drop 1 reads v2 saves without saving them, so the undo after release is Private plus a roll-forward, not a v99 restore.
- **Fresh eyes shaped the first contest moment:** a newcomer's first weigh-in stays quiet but the host gives the rule ("You're in the weigh-off! Top 3 win rosettes every 10 minutes!"); the first result is a two-beat card (the rule with a mini podium, then the pay naming the fair's growers); the marker carries a short caption. Run 3's remaining ideas are LOW items (#40, #41, #43, #44).
- **Release lesson held:** Aiden pressed Alt+P 13 s after the commit that recorded every gate passed, before the announcement reached him; the clean-up and preflight had already run. The published file was proven by Creator Hub's published-versions record and by v173's script-source block sizes against the reviewed build (the Chrome extension now blocks returning encoded file data, so per-script hashes were not read from the file).

## 2026-10-13/14 — Giant Pumpkin v2, Drop 3 "Room to breathe" (live as v258)

- **Direction (Aiden, from the experience-designer's board):** A, The Green for the layout; the Farmstead for the countryside; a quiet edge for the areas held for later drops.
- **Both worlds in one place:** the Drop 3 world was built beside the live one and switched by `world/d3-90` (apply and undo, proven piece by piece after every world change). Drop 2's world stays parked in ServerStorage for a Drop 2 hotfix until `d3-90 finalize`. The switch was applied and kept applied for every gate after the structural test, and the release preflight ran in that state.
- **No save change:** saves hold no world positions, so schema v2 stays as it is and restoring v173 is a clean undo.
- **Fresh eyes run 2 was read as a pass for an environment drop:** the loop was clear and the world never felt empty. The judge's FAIL named only HUD items unchanged since Drop 2 (deferred to a HUD clarity pass) and the growers' name tags (LOW, buglist #54). The board showed the FAIL and its reasons to Aiden.
- **Release lesson:** Aiden pressed Alt+P mid-preflight, right after the helpers were removed and before the board was up. The clean-up had already run, nothing was written after it, and the file proof matched, so the release is sound. Next time, build the board before the clean-up, so an early press still lands on a reviewed board.
- **Audience:** the game reaches ages 16+ only until 250 highly engaged players, and it has had 0 visits. Drop 4 plans around that gate first.

## 2026-10-15 — HQ: one page for everything the studio needs from Aiden

- **Aiden asked for one interface** for T-Interactive's needs, covering the Roblox games and splat.ai, then for it to be modular (add a project, move easily between Roblox projects) and in the company's look.
- **Built as a private claude.ai page with its own database** (https://claude.ai/artifact/J64JWkM6Pb5Bcom3yYVQCJ). Projects are rows Aiden adds, edits and archives on the page; groups (Roblox, Web, any new one) come from the projects. Only the page owner writes. Source in `tools/hq/`, procedure in `docs/hq.md`.
- **A project's own state stays the source of truth;** HQ is the view and the inbox. Runs read Aiden's answers and requests at the start (Hold Fast: CLAUDE.md step 1; Giant Pumpkin: its README) and update the card and asks at the end (step 3b).
- **Answers record decisions, they don't replace confirmations:** anything that spends money, publishes, merges, deploys or is hard to undo is still confirmed in chat. For splat.ai, PR approvals and `applied` lines stay Aiden's own acts on GitHub; the page relays, never signs.
- **splat.ai's routines run in the cloud and don't write to HQ;** its card is as fresh as the last session that synced it from the digest. Whether to add a scheduled HQ sync is Aiden's call. He said yes the same day: `t-interactive-hq-sync`, daily at 07:30 local, read-only except the HQ database.

## 2026-10-21 · HYPE DROP, the new rhythm clicker (Aiden)

- **Aiden added a new game idea:** an interface-driven, visually intense clicker. Meteor Smash and a hydraulic-press clicker were dropped because both already exist on Roblox ("[LAUNCH] PRESS IT!"). Originality is now checked with Roblox's own search API, since web search missed that launch.
- **Concept: a rhythm clicker** where the server is the crowd and every upgrade is stage gear that joins the show. Paper only until after Giant Pumpkin's Drop 5. Folder `games/drop/`, HQ slug `drop`.
- **Aiden's picks:** the title **HYPE DROP** (the bare word DROP reads as a dropper obby in search); the **Afterglow** look (neon club after dark, beat ring, the hush, dark glass HUD); and **booking a venue keeps your gear**, overruling the blueprint's prestige reset so the stage only ever gets louder. The architect revises the blueprint around the last one.

## 2026-10-26 — Monetization and chat restrictions lifted (Aiden)
Games stay under the 250 CCU discovery threshold, so gacha/loot boxes, pay-for-advantage,
streak-loss pressure and free-text chat are allowed. Guardrails kept: odds shown, PolicyService
fail-closed, ProcessReceipt-only grants, filtered text only (TextChatService / FilterStringAsync),
audience 16+, honest questionnaire. Agent KID SAFETY blocks, CLAUDE.md and retention-research.md updated.

## 2026-11-09 · VoxelWars: bots first, Blender kit art, monetization at 16+ (Aiden)

- **The queue bots fix ships first,** in a publish Aiden presses. The next publish carries everything since v53 (fidelity look, cartoon UI, passes and Starter Pack, save schema 2 → 3), so the Game Master runs a full preflight before it (`games/voxelwars/reports/v1/publish-audit-v53.md`).
- **Blender kit art replaces the voxel loot:** items, armor (made visible), the cutscene chests, hats and capes; outfits are 3D sets like the class gear. Placeable blocks stay textured cubes. This reverses the earlier "items are 3D voxel" and "the cutscene keeps voxel chests" decisions.
- **Monetization at 16+:** everything allowed, but paid boosts are progress only (Gold and XP, never combat stats); nothing above about $5 (R$399); % odds shown everywhere. Where PolicyService restricts paid random items, or does not answer, both chests are blocked and a Workshop sells the same items directly. Every price stays Aiden's pricing gate. Plan: `typed-imagining-dragon.md`.

## 2026-11-10 · VoxelWars Part A: the bot stuck rule (Q1-3)

- **Bots judge "stuck" by distance moved, not velocity (Q1-3):** a bot pressed against its own bed read 3.07-3.22 studs/s while standing still, so `StuckSpeed` never fired; `BotNav.MoveTo` now calls a bot stuck under 1 stud in 0.6 s short of its goal, jumps twice, then sidesteps one standable block, and Bed Wars Collect paths round after the 4 s timeout (`StuckSpeed` removed; C129 proves it against a harness copy of the old rule; no publish before the play proof). Game Master, from reports/v1/roblox-architect-q1-3-amendment.md and luau-reviewer-q1-3-r2.md.
- **C129's judged control is the old rule against a wall, not against the bed (Q1-3):** in the play proof, PivotTo plus MoveTo did not recreate C10 seed 7's phantom 3.07-3.22 studs/s, so the copied old rule jumped the 3-stud bed on 4 of 4 pressed walks and C129 failed closed; the control is now `t129Stuck {rule="velocity", fixture="wall"}`, run first and expected not to reach in 12 s, while `t129Rule`'s pressed case (`controlHeld`) still proves the velocity blind spot; C129 counts the control and its live walks only at the defaults (seed 7, gap 0.32, lateral 0) and checks every live reach as `reachedAfter <= bound`; if the wall control ever reaches, the Game Master decides whether to judge `controlHeld` alone. Game Master, from reports/v1/luau-scripter-q1-3-proof.md and roblox-architect-q1-3-c129-amendment.md.

## 2026-11-10 · VoxelWars: Controls and Wardrobe plan (Aiden, after testing v460)
- Phones get on-screen Action/Use buttons with crosshair aim; tablets too (keyed on touch, not screen height).
- Bridging gets a client bridge assist: crouched at an edge, aiming at the support block's top near the edge or past it places on its side face toward the drop; the server is unchanged.
- The crouch clips are re-authored as a top-pivot tilt with the legs under the hips, and the camera drops while crouched.
- Cosmetics are viewed in a world-space dressing room (try on before Wear) instead of the ViewportFrame preview, and the full Part B cosmetics revamp ships with it as Release 2.
- 2026-11-10, Aiden on the dressing-room board: "I like A more. Don't use voxel hats, caps, accessories, etc. Make custom models in blender." Direction A (the warm room) is chosen, and every worn cosmetic (hats, caps, capes, accessories) is a custom Blender model, not voxel-styled.

## 2026-11-12 · VoxelWars 2a: how the C133 Frames Light row is read (Game Master)
- With the stage lights at 0 (the contract's fallback), the part-1 brightness step is gone: every static region of the room stays within 0.35/255 per channel after the camera pull-in, and the WorldLight control moves 58-60.
- The contract's clone-box metric still failed (-17.08/-8.78/-4.78), because the clone's idle animation raises an arm in the t+19.6 s frame. Comparing the clone box in the same neutral pose gives -3.31/-3.30/-1.43, within 4.
- Decision: C133 Frames Light passes. From now on it is read with both frames in the same idle pose, or on pose-stable regions (the room, the clone's legs). This goes into architecture-wardrobe.md at the architect's next edit. Source: reports/v1/luau-scripter-2a-frames2.md.

## 2026-11-23 · VoxelWars Release 3: block-game physics (Aiden)
- **Gameplay first:** classic block-game mechanics across every mode, built in three tested waves, each its own publish: Wave 1 the fight and the fall (held knockback with sprint hits, crits, the floatier jump, fall damage, debris, Sky Wars refills and guarantees), Wave 2 the Bed Wars loop (team upgrades for Diamonds, generator tiers) and Play again, Wave 3 TNT. Research and requirements: `games/voxelwars/reports/v1/research-modes-fun.md`.
- **Aiden's picks:** keep Roblox speeds; the classic jump arc; fall damage in Bed Wars, Sky Wars, Duels and Training.
- **Mechanics only:** no Minecraft name, logo, textures, mobs, sounds or music, and no borrowed upgrade names.
- **No multi-day bug hunts:** every feature has its own switch; a feature that fails its check twice after a fix ships switched off. Offline prep and review run as ultracode workflows (Aiden: "use ultracode"); Studio steps stay one at a time with the Game Master.

## 2026-11-24 · VoxelWars Release 4 Wave A: what the load readings decided (Game Master)
- **Spacing 1401:** at 1,400 studs a player's client no longer streams the neighbouring arena (2,490 parts at 900, none at 1,400). 1,401 keeps that and puts arenas back on the 3-stud grid.
- **A4, the build and close budget:** nine arenas starting together froze the Studio server for 935 ms, and a single Bed Wars start for up to 119 ms. Arena builds and teardowns now share one small per-frame time budget behind `Config.Scale.Build`. C174 gains a close band and a control.
- **Deferred, with the numbers:**
  - Lobby_Snapshot hub-only (0.09 ms per send burst).
  - FallService early exit (1.2-1.4 ms per tick).
  - An arena or part cap (peak 20.4k parts).
  - Memory (a plateau near 2.3 GB in Studio). Aiden's first-hour live reading decides it.
- **C174 route rule:** a build worst within about 5 ms of the 50 ms band is inconclusive and reruns once. A fail that matches the baseline goes to A4 and is not a strike against the queue work.
- **One publish:** Training while queued (A2b) ships with Wave A. The load harness's bot ceiling is Studio-only, so live servers keep 16 bots.
