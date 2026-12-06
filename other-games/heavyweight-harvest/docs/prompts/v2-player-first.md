# Giant Pumpkin Weigh-Off v2: make it feel like a game

> The prompt for the v2 run. Written with Aiden on 2026-10-11; his choices are recorded under "Aiden's calls".

## Mission

Giant Pumpkin Weigh-Off has been Public since 2026-10-11 (universe 10770294697, place 94361761899405, v39). Every
gate passed: the loop works, saves hold and purchases are safe. It still doesn't feel like a game. Aiden's verdict
after playing it: the UI feels as if it was made for the AI developer, not the player, and the game feels
unfinished.

This run turns it into a game a player would show a friend. Keep everything that already works: the economy, the
saves and the receipts. Rebuild what the player sees, hears and feels, give them something to aim for, bring the
fair to life, and finally hold the weigh-off the title promises.

You are the Game Master (`CLAUDE.md`), in **one-shot folder mode**: everything lives in
`T-Interactive/games/giant-pumpkin/` (rules and commands in its `README.md`), never in `gamemaster/`. The run goes
past one cycle. It ends each drop at a reviewed release that Aiden approves, or at an honest PARTIAL report.

## Aiden's calls (2026-10-11)

- **All four problems matter, equally:** the UI look and layout; no sound, motion or feel; nothing to aim for;
  the world feels empty.
- **Two drops,** each with its own gate and its own Alt+P: Drop 1 "Feel, goals and life", then Drop 2 "The
  Weigh-Off".
- **Mockups first:** Aiden picks the look on a direction board before anything visual is built.
- The run happens in its own session; this file is its brief.

## Read first

1. `T-Interactive/games/giant-pumpkin/README.md`: isolation rules and the exact tool commands. The tool defaults
   point at Hold Fast.
2. `state.json`, `releases/release-2026-10-11.md`, `buglist.md`: what's live, the evidence, the open items.
   `waiting_on_aiden` #7 (the live rejoin check) may still be open.
3. `design-brief.md` and `architecture.md`: the v1 design. Keep its economy and data. Do **not** keep its UI Brief
   (line 373); see "What went wrong".
4. `reports/ui-preview-*.jpg`, `reports/ui-hud-over-world.jpg`, `reports/world-hub-1.jpg`, `releases/thumb-*.png`:
   what players see today.
5. `.claude/agents/luau-notes.md`: tools, Luau rules and the kid-safety block.

## What went wrong in v1 (don't repeat it)

The architecture specified the UI as a wiring list: element names, Scale coordinates and literal label strings,
so the scripter could hook handlers and the play-test agents could find things by name. The ui-designer could
only restyle. Nobody owned the player's experience. The evidence:

- **No pictures.** Every screen is the same brown modal holding rows of "Name · number · xN · [Buy]". The seed
  stall and the seed picker have no crop art.
- **Engine words and units:** "Watering adds +120 s", "x6 left", "Index 25%", "Next delivery 4:12".
- **A tutorial that reads like a test step:** a permanent text pill ("Buy a seed at the stall") driven by
  `TutorialStep`, plus stacked toasts that log system events ("Slot 2 is ready", "Fresh seeds at the stall").
- **Menus instead of the world:** a sidebar of four menu buttons. The harvest result appears in a card on top of
  a menu, not on the fair scale.
- **No feel:** one harvest chime and one default-texture particle, in the whole game.
- **Nothing to aim for:** after a few harvests nothing on screen says what's next or why to come back tomorrow.
  The record board and the Index exist, but nothing points at them.
- **An empty fair:** no characters, no ambient sound and no movement. Empty patches look abandoned, and the first
  frame faces the sky with "0" coins and "0" seeds.

The cause was the process, not one bad screen. Fix the process first (see "How the run works").

## Who we're designing for

- **The player:** 16+ at launch (Roblox's new-game reach), likely a fan of cosy sims such as Grow a Garden,
  usually on a **phone in landscape**. Short sessions; comes back for offline growth. Make it cosy and
  satisfying, never babyish.
- **The first-session test:** within **10 seconds** they know what to do without reading. Within **60 seconds**
  they have harvested once and felt it. Within **5 minutes** they have a goal they want to come back for.

## The bar (player-experience principles)

1. **World first, menus last.** The patch, the stall and the stage are the interface. A panel opens only for
   choices that truly need a list (the seed bag, the Robux store, the Index).
2. **Show, don't tell.** Crop art, colour, motion and position carry the meaning; words confirm it. Every crop,
   mutation and pass is shown with its picture wherever it is named.
3. **Every action answers back:** plant, water, grow-step, ripe, harvest, coins, buy, unlock and claim each get a
   sound, a motion and, where it helps, a number that moves.
4. **One clear next goal on screen.** It's a goal ("Next ribbon: 250 lbs", "Slot 3: 3,000 coins"), not an
   instruction list. Onboarding points with the world (a glow, a path, the fair host), never with a permanent
   text strip.
5. **The fair is alive.** People, sound and small motion everywhere the camera looks; nothing on the map looks
   unfinished or abandoned.
6. **Players' words only:** lbs, coins, "2× faster", "back soon". Never seconds, growth-seconds, windows, slots
   by number, percentages of systems or config names.
7. **Phone first:** thumb-reachable controls, nothing important under the jump button or the Roblox top bar,
   readable at 844×390. Desktop should look intentional, not stretched.
8. **Calm, kind and honest:** no pressure copy, no fake scarcity, no countdown next to a Robux button. It must
   not look like gambling: no wheels, reels, spinning needles or slot sounds; odds are never shown.
9. **Test hooks never shape the UI.** Agents read state from attributes, `GameStateBridge` and stable element
   **Names**, never from visible text. If a test needs a visible label to pass, change the test.

## Scope

Pumpkin season sets the clock: the Jack-o'-Lantern mutation ends 2026-11-01, so Drop 1 should be live within
days.

### Drop 1: Feel, goals and life (no save changes: schema stays v1)

- **HUD:** coins with an icon that pops on gain, the seed bag as an icon, and one goal chip. Nothing else is
  always on screen.
- **The patch is the UI.** Each pumpkin shows its weight and progress on a billboard tag. Ripe pumpkins glow
  and wobble gently. Tapping a pumpkin offers its actions right there (water, boost, harvest), not in a centred
  modal. Empty plots invite planting with a visual cue.
- **Seed stall in the world:** a stall keeper. Opening the stall shows cards with crop portraits, rarity colour,
  a stock bar and the price. The restock is a delivery that arrives, not a clock in a corner.
- **The weigh-in:** on harvest the camera eases to the scale and the pumpkin bounces on. The display counts up
  with a soft tick. A ribbon pops (colour by tier, extra for a record), coins fly to the HUD, then the camera
  returns. About 3 s, skippable with a tap. Mutations get their own sparkle and sound.
- **Goals from data already saved:**
  - A personal-best ribbon ladder (100 → 250 → 500 → 1,000 → 2,000 lbs and up) read from
    `records.heaviestLbs`, with a small coin reward. Grant it once, on the harvest that first crosses a threshold:
    `heaviestLbs` only rises (GardenService, where the record is set), so no new field is needed. Put the grant
    in the same profile update as the record. Thresholds a player passed before Drop 1 show as earned with no
    payout: a catch-up grant would need a saved flag.
  - The next slot unlock, from `slotsBought`.
  - The nearest unfinished Index row.
  - The goal chip shows the most useful of these, and a "come back" beat ends the session ("Your Moonlit will be
    huge by tomorrow").
- **Life at the fair:**
  - The fair host greets newcomers and cheers records, with fixed lines.
  - A few idle fairgoers stand around the stage and the stall.
  - Ambient sound: crowd murmur, birds, wind; drifting leaves and lantern glow.
  - Unclaimed patches never look abandoned: show pumpkins or tidy decor.
  - The camera starts on your own patch.
- **Onboarding through the world:** the host and a glowing path lead to the patch and the stall, and first-time
  beats are shown, not listed. There is no permanent instruction text.
- **Picture everything:** render voxel portraits of the 7 crops × 5 looks and the 3 passes with the voxel kit,
  upload them, and use them in the stall, bag, Index, store and weigh-in.
- **Sound and effects:** a small, consistent kit for plant, water, grow, ripe, harvest, coins, unlock, claim,
  open/close and restock, plus particles for dirt, water, leaves, sparkles and confetti. Use Roblox's own
  licensed audio library: other people's audio may be private and fail to load.
- **Panels that stay:** the bag, Index, store and gift become picture-led cards in the same visual language. The
  gift pops up on join when it's ready.
- **Analytics:** the onboarding funnel (spawn, first plant, first water, first harvest, first seed bought,
  replant) and economy events through `AnalyticsService`, so Creator Hub Funnels can show where players drop.

### Drop 2: The Weigh-Off (schema v2)

- **The fair contest:** a recurring server-wide weigh-off on the stage, for example every 10 minutes. Each
  player's heaviest harvest in the round counts. A short ceremony follows: podium, ribbons (1st/2nd/3rd) and a
  bonus. Everyone who entered gets something. The host announces it with fixed text and DisplayNames.
- **Contest ribbons are kept:** a ribbon collection to show off (patch rosettes, a ribbon wall), joining Drop 1's
  personal-best ladder.
- **Data:** this needs a schema change, additive only, with a migration from v1 (see Constraints).
- **Design limits:** the contest must make "harvest now or keep growing?" more interesting, never punishing. No
  entry fee, no betting, nothing lost by entering.

**Not in v2:** trading, stealing, pets, rebirth, weather, new Robux products or price changes (pricing and
spending are Aiden's gates).

## Hard constraints

- **This game is live.**
  - Work in the same Studio place. Team Create autosaves don't go live; only Alt+P does, and Alt+P is Aiden's.
  - Never publish work in progress.
  - Every Studio write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`.
- **Live saves:**
  - Profiles in `GiantPumpkinPlayer_v1` are schema v1; the baseline is `releases/.schema-snapshot.json`
    (hash `89926e7981727ccb`).
  - Drop 1 changes no saved field.
  - Drop 2's change is additive, with a migration keyed by the old version; schema-guard S2/S3 must pass.
  - Prove it with a drill: a real v1-shaped profile on a `_Studio_<tag>` store loads, migrates and saves as v2.
    Never touch the live store from Studio.
  - After each release, run `foreman.mjs schema-snapshot T-Interactive/games/giant-pumpkin --stage-version <n>
    --staged-commit <sha>`.
- **Purchases:**
  - The product and pass ids in `state.json` are fixed.
  - `ProcessReceipt`, the receipt ledger and pass effects stay as they are unless a reviewed change requires
    otherwise.
  - Re-run drills D4 and D5 after any change near them.
- **Kid safety (label Minimal, keep it):**
  - No free text and no player-written signs.
  - No paid random items; mutations stay free, and their odds never depend on purchases.
  - Nothing scary, and no gambling look (principle 8).
  - If anything changes a questionnaire answer, stop and ask Aiden.
- **Performance:** 6 players × 5 pumpkins with billboards, NPCs and effects stay smooth on a phone. Rescale only
  on size steps. Pool effects. Playtester Test 7 stays green.
- **Isolation:** never touch `gamemaster/`, the HOLD FAST place or its universe. Hold Fast stays paused at #42.
  The CI key is never used for this public universe.
- **Never** `--force` a gate, delete repo files, or request computer-use for Studio. When Studio needs a click,
  ask Aiden.

## How the run works

The v1 process lacked one role: someone who owns what the player experiences. Add it, and add a test the UI
must pass as seen by a player.

1. **Load and measure** (Game Master)
   - State, files and Studio as in CLAUDE.md step 1.
   - Read Creator Hub analytics (visits, retention, session length), even if it's near zero; that is the
     baseline.
   - Play the live build as a new player at phone and desktop size and capture every screen and moment with
     `tools/capture.ps1`.
   - Write `reports/v2/00-first-session-diary.md`: what a new player sees, second by second, and where it hurts,
     against the four problems above.
2. **Create the role**
   - Add `.claude/agents/experience-designer.md`, a Phase 2 roster role covering art direction, UI layout and
     flow, motion, VFX, sound and world life. Run `node T-Interactive/tools/check-agents.mjs`.
   - It owns structure as well as style. The ui-designer stays the finisher.
3. **Direction board: Aiden's design gate**
   - The experience-designer makes a published page (an HTML Artifact) that Aiden can open on his phone, using
     the real palette and real voxel renders.
   - It mocks the HUD and goal chip, a patch with pumpkins, the stall, the weigh-in as frames, the first 60
     seconds, the fair with its people, and (Drop 2) the ceremony.
   - Offer **two directions** where a real choice exists. Aiden picks or marks changes. Build nothing visual
     before he picks.
4. **Blueprint delta**
   - roblox-architect writes `architecture-v2.md`.
   - Order: experience first (moments with timings, the feedback for every action, the first-session timeline,
     the goal logic), then systems (remotes, analytics, and Drop 2's data migration), then layout intent that
     points at the approved board.
   - **No coordinates or literal strings as the UI spec.**
5. **Build**
   - experience-designer: GUI structure, motion and feel specs, then hands wiring to the scripter.
   - luau-scripter: systems, wiring, tweens, sounds and effects to that spec.
   - world-builder: the host, stall keeper and fairgoers, stage and podium, path cues, patch decor, spawn camera.
   - Game Master tooling: portrait renders (`shared-assets/voxel/tools/render_iso.py`) uploaded with the Studio
     MCP `upload_image`; audio picked with `search_asset`, ids in `Balance.Audio`.
6. **Verify: every v1 gate plus three player gates**
   - All v1 gates: reviewer PASS, mirror-gate PASS, playtester 8/8, drills D1-D6 (plus the migration drill in
     Drop 2), and computer-player `Level completed: yes`.
   - **Fresh eyes:** a subagent with no context gets only the ordered screenshots of a new player's first 3
     minutes. It must say, for each screen, what the game is, what to do next, what to aim for and what felt
     rewarding. It passes when the main loop and the next goal are never unclear.
   - **Blind play:** computer-player with an empty context ("play this game") reaches the first harvest and a
     replant without any instruction text.
   - **Before/after board:** v1 and v2 side by side at phone size, for Aiden.
7. **Release, per drop**
   - Aiden reviews the before/after board and a short sequence of the weigh-in, then presses Alt+P.
   - The Game Master proves the Studio-to-mirror hash parity, runs the live read-only checks and a live rejoin
     with an existing profile, then records and commits.

## Definition of done (per drop)

- **Gates:** every gate in step 6 passes, with no open CRITICAL or HIGH bug. The live check is green.
- **Experience:** a new player at phone size never reads an instruction to know what to do, always sees a goal
  worth chasing, hears and sees every action answer back, and finds the fair alive. The weigh-in is a moment.
- **Data:** v1 saves load untouched (Drop 1) or migrate cleanly (Drop 2).
- **Records:** `state.json` (a v2 block), `decisions.md`, `session-log.md`, STUDIO.md "Now", a release record in
  `releases/`, committed and pushed.

## Report

End each drop with the CLAUDE.md report block, adapted:

- what the player now experiences, as before → after, against the four problems;
- the verdicts, including the three player gates;
- what is live and the version number;
- open bugs, what waits on Aiden, the rollback (the Audience switch, or the previous published version);
- measured time, agents and tokens (an estimate);
- what comes next and why, using the funnel data once it exists.
