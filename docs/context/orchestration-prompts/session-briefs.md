# Session-start briefs

6 briefs that opened a new session. Each was built by Claude in the main session from work I had asked for there, and proposed as a task card; the session started when I approved the card. B1 is an earlier form of the same thing: a task chip Claude proposed, which I clicked. They are the first message of the side sessions captured in [`../../../screenshots/app-window/`](../../../screenshots/app-window/).

## Proposed and started: what the transcripts show

Checked on 2026-12-06 by comparing each brief Claude proposed (the input of its `start_session` call in the parent session) with the first message of the session that then ran.

- B2 to B6 started with the brief exactly as Claude proposed it. Each is Claude's "Background" paragraph, then its task text, then one line the app adds about a shared notes folder. No wording differs.
- Claude proposed 7 different briefs in all. I started five. The 2 below were proposed as cards and never started as sessions on this PC.
- B1 has no proposal record to compare with.

My own account differs: I remember changing some of these briefs, and other conversations, heavily. I do not remember which, and I have nothing saved that shows it, so the comparison above is the only checkable record.

What the record supports as my part is which ones ran, and what I typed inside them afterwards (A001 to A007 in [`../prompt-log-addendum.md`](../prompt-log-addendum.md)), not their wording.

### N1 — proposed 2026-10-13 21:29 in session 0b16eaeb — not started

**Giant Pumpkin polish drop (fresh-eyes notes)**

Background: Giant Pumpkin Weigh-Off (Roblox, universe 10770294697, place 94361761899405) is a live public game that Aiden owns. Drop 2 "The Weigh-Off" went live on 2026-10-13 as place version 173 (record: T-Interactive/games/giant-pumpkin/releases/release-2026-10-13-drop2.md).

Drop 2 adds:
- a server-owned weigh-off every 10 minutes at the stage, with a podium;
- fair growers Fern 120, Theo 350 and Mabel 900 lbs;
- kept rosettes on the patch gate and a Ribbons satchel tab;
- a round marker beside the goal chip, with lanterns, a medal and a short caption;
- a two-beat First card with a mini podium;
- save schema v2, additive, snapshotted at v173.

The game uses one-shot folder mode: everything lives in T-Interactive/games/giant-pumpkin/ (state.json v2, architecture-v2-drop2.md with Game Master decisions through 36, buglist.md, reports/v2/, src-mirror/, tools/review/).

Fresh eyes run 3 (reports/v2/73) passed, with non-blocking ideas logged as buglist LOW #40, #41, #43 and #44. This polish drop ships those.

Task: Run a small polish drop on Giant Pumpkin Weigh-Off as the Game Master. Follow CLAUDE.md's cycle and roles in one-shot folder mode.

Every gamemaster/ path in the agent files means T-Interactive/games/giant-pumpkin/. Never read or write gamemaster/. Never open the HOLD FAST place, and never use the CI key: Hold Fast stays paused at #42.

Scope: the four buglist items from fresh eyes run 3 (reports/v2/73). Read each item's text in T-Interactive/games/giant-pumpkin/buglist.md.
1. #40: give the round marker a time ("Next weigh-off in {n} min" or similar, measured at 844x390 and 667x375). Keep a short label after the caption hides, so a bare medal never stands alone.
2. #41: make ribbons (weight goals) and rosettes (weigh-off places) look and sound different, so "A Green ribbon!" and "3rd so far" don't read as one prize. "Rosette" is Aiden's approved word: changing the icons and sounds is fine, but ask him before renaming it (AskUserQuestion), and keep the word until he answers.
3. #43: on the First card, add a results word to beat 1 and show the player's own entry (for example "You: 70 lbs") on or under the mini podium.
4. #44: make the podium plates readable from the stage camera on a phone, and mark the growers as the fair's own (with #32).
Fold in any LOW item that sits in a module you already touch (#24, #29, #38, #39), if it is cheap.

Expected changes are client and Content/Balance only, with no saved-field change. If schema-guard reports anything, stop and ask Aiden.

Rules (the game is live as v173):
- Never save or publish: Alt+P is Aiden's.
- Keep saves compatible (schema v2), and leave product and pass ids and prices alone.
- Kid safety stays as is: label Minimal, no free text, no paid random items, no gambling look, no countdown next to a Robux price.
- Every Studio write chunk asserts game.GameId == 10770294697 and game.PlaceId == 94361761899405.
- Never request computer-use for Studio. Script changes go through luau-scripter only; the Game Master's own multi_edit on scripts is refused by the permission classifier.
- Subagents return their reports; the Game Master files them verbatim under reports/v2/ (next number after 73).

Flow:
1. experience-designer (Mode look, then a short spec).
2. luau-scripter.
3. luau-reviewer until PASS.
4. Mirror: write-mirror ... --out T-Interactive/games/giant-pumpkin/src-mirror --prune, then foreman.mjs mirror-gate T-Interactive/games/giant-pumpkin.
5. A focused roblox-playtester run.
6. A new fresh-eyes capture on real 600 s rounds, with a new context-free judge.
7. A before/after board (tools/review/build_review.py with a new content file; publish a private artifact).
8. Release clean-up and preflight (no AgentHelpers, no Dev* attributes, Studio = mirror 40/40) BEFORE writing "gates passed" anywhere, including commit messages. Aiden presses Alt+P on that text.
9. Ask Aiden for Alt+P.
10. Verify the published version read-only (published-versions in his Chrome only with his explicit OK; PROP chunk sizes against Studio).
11. Record it: a release doc, state, buglist, decisions, session-log and STUDIO.md.
12. Commit and push to master. Every commit ends with "Co-Authored-By: Claude Opus 5.5 <[email removed]>". Before every commit, git status --porcelain -- gamemaster/ must print nothing.

Done means: the four items are built and every gate has passed, the board is published, the clean-up and preflight are done, Aiden has been asked for Alt+P, and the work is committed and pushed. After his publish: verified and recorded.

### N2 — proposed 2026-11-09 15:11 in session 94fadc9d — not started

**VoxelWars kit program: design, kitlib, first boards**

Background: VoxelWars is a blocky Roblox PvP minigame game (Bed Wars, Sky Wars, Duels, TNT Run, Spleef, Murder Mystery, Training) built by the T-Interactive studio process in `CLAUDE.md` (Game Master delegates to agents, verifies via the Studio MCP, stops at Aiden's gates). On 2026-11-09 Aiden approved a plan: (A) fix bots not joining queued matches and ship it (being done in another session in Studio now); (B) replace voxel items, armor (now visible), cutscene chests, hats and capes with Blender-modelled kit art like the Slice 7 class gear he liked, and add 3D outfit sets, more hats/capes, textured trails, VFX cosmetics and bigger crate pools; (C) 16+ monetization with a R$399 single-item ceiling and progress-only boosts. Everything new stays behind Theme.Polish (Studio-only). Placeable blocks stay textured cubes. This session is Part B's first, Studio-free phase.

Task: Run Part B's design and tooling phase of the approved plan at `C:\Users\aiden\.claude\plans\typed-imagining-dragon.md` (read it first, then `CLAUDE.md` and `T-Interactive/games/voxelwars/architecture-gear.md`, the Slice 7 class-gear doc this program generalizes). Three deliverables:

1. **`T-Interactive/games/voxelwars/architecture-kit.md`** — call the `roblox-architect` agent with the plan's Part B as its brief (TYPE C, Slices 8-12; detail 8a foundation, 8b items, 8c visible armor fully; 9-12 at outline level). The architect has no Write tool: file its final message verbatim. Verify the CLAUDE.md completeness list (HOOK, ORIGINALITY CHECK, CONTENT LABEL TARGET, KITS USED, PART BUDGET, remotes with validation, PLAY-TEST WALKTHROUGH, ARCHITECTURE COMPLETE); send gaps back.
2. **`tools/kit/kitlib/`** extracted from `tools/models/make_gear.py` (modules geom, uv, paint, rig, checks, stage, export with a generic `write_filing_chunk`). Byte-identical proof: run the refactored `make_gear.py` headless in Blender 5.1 and show every piece digest in `art/gear/gear-manifest.json` and the pixel sha1 of both uploaded gear sheets (`art/gear/uploaded-gear.json`) are unchanged. If they are not, leave `make_gear.py` untouched and make kitlib a fork; say which.
3. **Boards I0 (items) and T0 (armor)** by the `experience-designer` agent (Mode: board), HTML for Aiden's phone with Blender renders, under `T-Interactive/games/voxelwars/art/kit/items/` and `art/kit/armor/`: the 14 items + bow parts built to the voxel grip/pivot/thickness contract (show voxel beside Blender), and the armor tiers Chain (leggings+boots) → Iron (+breastplate with team-band window) → Diamond (+pauldrons), no helmet, with a second direction where a real choice exists.

Done = the doc, kitlib plus a proof report, and both boards, with a short summary in `T-Interactive/games/voxelwars/reports/v1/kit-design-phase.md` naming what Aiden should pick. Ultracode is on: use a Workflow with adversarial review for the architecture and the proof.

Hard limits: this checkout is shared with the session doing the bots fix in Studio. Touch only `architecture-kit.md`, `tools/kit/**`, `tools/models/make_gear.py` (only if the proof holds), `art/kit/**` and `reports/v1/*kit*`. Commit nothing, switch no branch, do not edit `state.json` or `buglist.md`. No Roblox Studio MCP writes or play sessions, no uploads, no Meshy calls, no Import 3D, no saves, no publishing. Aiden decides the boards.

## B1 — 2026-09-28 22:26 — session d6c09f42

In C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md, under the "# KNOWN GOTCHAS" heading (near the end of the file, alongside the other cycle-numbered entries like "cycle 11" glyph and Team Create ones), add a new bullet documenting this: the M4 Treasure walkthrough (gamemaster/architecture.md, "### Treasure walkthrough (M4, cycle 11)", "Navigation (M4)" subsection) specifies aboard-ship waypoints as points relative to the ship's HullRoot (e.g. "the hatch stand point (3, 8, -2)"), but mcp__Roblox_Studio__character_navigation's x/y/z parameters are world-space only — there is no ship-relative mode. A computer-player agent that passes the relative point literally sends the character to that literal world position (in cycle 11 call 2 this put the character off the ship into open water, though no damage occurred since Harbor water isn't a hazard). The fix: read the ship's HullRoot CFrame via execute_luau (Server) and convert with `hullRoot.CFrame:PointToWorldSpace(Vector3.new(x, y, z))`, then pass THAT world position to character_navigation. This only holds while the ship is stationary (moored/anchored) — the note should say so. Keep it to 3-5 lines in the same terse style as the existing gotchas, follow the same "**Bold lead-in (cycle N).**" format, and keep the whole file under the 650-line cap mentioned in cycle 11's decisions. Do not touch anything else in the file. This is a documentation-only change — no code or Studio edits.

## B2 — 2026-10-11 20:24 — session 0b16eaeb

Background (from the session that started this one):
Giant Pumpkin Weigh-Off went Public on 2026-10-11 after a one-session build that passed every gate: universe 10770294697, place 94361761899405, v39, label Minimal, frozen commit db7a338, schema baseline v1 (hash 89926e7981727ccb).

Aiden played it and found four problems, all equally important:
- the UI was built for the AI agents (the architecture specified it as a wiring list of names, coordinates and literal strings; the ui-designer could only restyle);
- almost no sound, motion or feel;
- nothing to aim for;
- an empty fair.

He chose two drops (Drop 1: feel, goals and life with no save changes; Drop 2: the Weigh-Off contest), a mockup direction board for his pick before building, and a new session to run it. The prompt file records all of this.

Constraints:
- The game is live: never publish work in progress (Alt+P is Aiden's), keep saves compatible, leave purchases and ids alone, keep the Minimal label.
- Hold Fast stays paused at #42: never touch gamemaster/, the HOLD FAST place or the CI key.
- Never request computer-use for Studio; ask Aiden to click or restore the window instead.
- Aiden's live rejoin check (state.json waiting_on_aiden #7) may still be open. Don't block on it.

Records live in T-Interactive/games/giant-pumpkin/ (state.json, releases/release-2026-10-11.md). The project memory has notes on Creator Hub automation in a hidden Chrome tab.

Task:
Run the Giant Pumpkin Weigh-Off v2 build described in T-Interactive/games/giant-pumpkin/prompts/v2-player-first.md. Read that whole file first: it is your brief. For this run it replaces CLAUDE.md's one-cycle stop; run in one-shot folder mode as the game's README.md describes, with every gate at full strength.

Work Drop 1 ("Feel, goals and life") end to end:
1. Load and measure: state, Studio, analytics baseline, and real captures of a new player's first session at phone and desktop size, written up as reports/v2/00-first-session-diary.md.
2. Create the experience-designer agent and run check-agents.mjs.
3. Publish the direction board as an HTML Artifact Aiden can open on his phone, with two directions where a real choice exists. STOP and ask Aiden to pick before anything visual is built.
4. Then: the blueprint delta (architecture-v2.md, experience first, no coordinates or literal strings as the UI spec), the build, and verification (every v1 gate plus fresh eyes, blind play and the before/after board).
5. Hand Aiden the release review for his Alt+P, then do the live checks and the records.

Done for this session: Drop 1 is live and recorded, or an honest PARTIAL report names the exact step reached. Drop 2 (the Weigh-Off, schema v2) is the stated next step. Report back with the drop's verdicts, what is live, and what waits on Aiden.

Shared notes folder for this group of sessions (outside the repo; read siblings' notes there, leave hand-over notes or large findings there instead of pasting them into messages): C:\Users\aiden\AppData\Roaming\Claude\side-session-notes\local_ff82d129-58f1-4c4c-bf4f-01bb67d73eab

## B3 — 2026-11-10 20:55 — session 04425cfe

Background (from the session that started this one):
VoxelWars is Aiden's private Roblox voxel PvP game. On 2026-11-10 he said the Locker's character view looks low quality and he cannot see all his cosmetics (capes are behind the body; trails, name colour, title, frame and kill message cannot show in the ViewportFrame). He chose a dressing-room stage over a bigger panel preview, and a full cosmetics revamp (Part B wearables, VFX, loot) shipping together as Release 2 "Wardrobe". The main session is building Release 1 (touch controls, bridging, crouch) in Studio meanwhile; this board is Aiden's design gate before the dressing room is built.

Task:
Design the VoxelWars dressing room (the Locker's new cosmetics viewer) as a board for Aiden to approve, using the `experience-designer` subagent in `board` mode. This is the gate for step 2a of the approved plan `C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md` (read "2a. Dressing-room stage").

What it must cover: a world-space stage far off the map (follow the chest cutscene stage and camera take-over/restore pattern in `src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/ChestCutscene.luau` and `ReplicatedStorage/Shared/Theme.luau` Cutscene rows, and the rules in `ui/CONTRACT-voxel3d.md`), with a podium, backdrop and lighting; a client-only clone of the player so trails, particles, the name tag and auras render; drag to orbit, front/back/side buttons, zoom; the clone walking in place on the Trail tab; how each slot is shown (Head hats, Cape seen from the back, Name Color and Title on the name tag, Frame as a sample leaderboard row, Kill Message as a sample kill-feed line, Drop Trail moving, and the future KillFx/Aura/WinFx/Outfit slots from Part B in `C:\Users\aiden\.claude\plans\typed-imagining-dragon.md`); try-on before Wear (selecting a card previews it; a Wear button equips; locked items say where they come from); desktop side list and a phone bottom sheet that keeps the phone layout rules in `reports/v1/experience-designer-phone-look.md` (CROWDING BUDGET). Today's preview and its problems: `src-mirror/.../Controllers/MetaUI.luau` renderSeenByOthers (845-888) and card click (962-967), `Controllers/RigPreview.luau`, `ui/04-locker-shop.luau` (86-96), `MetaConfig.luau` SeenCamera (1014); Aiden's screenshot of today's Locker is the Cape tab with a small front-on preview. The game folder is `T-Interactive/games/voxelwars/`.

Output: a private HTML board (Artifact) Aiden can open on his phone with two directions where a real choice exists, plus the experience spec file `T-Interactive/games/voxelwars/reports/v1/experience-designer-wardrobe-board.md`. No Studio edits, no script changes. Done = board link and spec file, with the open choices listed for Aiden. If you are working in `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox` itself, touch only this step's files, commit nothing, switch no branch.

Shared notes folder for this group of sessions (outside the repo; read siblings' notes there, leave hand-over notes or large findings there instead of pasting them into messages): C:\Users\aiden\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_917db7e3-8a1e-461b-898a-98d40b1901ae

## B4 — 2026-11-10 20:55 — session 32181c6c

Background (from the session that started this one):
VoxelWars is Aiden's private Roblox voxel PvP game (Bed Wars, Sky Wars and more) with a blocky R6 character animated from Blender. Aiden tested v460 on 2026-11-10 and said crouching and crouch-walking look weird. He approved a plan with two releases: Release 1 "Controls" (touch buttons, Bed Wars bridge assist, crouch fix) and Release 2 "Wardrobe" (dressing room plus the full cosmetics revamp). The main session builds Release 1's Luau code in Studio (touch buttons, bridge assist, crouch camera drop) and will install the new AnimationData after Aiden approves the strip. This session only re-authors the clips offline; Aiden gates the look before import.

Task:
Re-author VoxelWars' crouch animation clips so crouching stops looking broken, and produce a before/after strip for Aiden plus an AnimationData `.rbxmx` ready for him to import. This is step 1c (animation part) of the approved plan `C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md`; read its "1c. Crouch fix" section first.

Files (all under `T-Interactive/games/voxelwars/`): `tools/anim/pack_clips.py` (Crouch_Idle and Crouch_Walk authored at about lines 711-752), `tools/anim/author_clips.py` (the old `Sneak` table, lines 185-191, which `check_crouch` pins the crouch clips to), `tools/anim/check_pack.py` (check_crouch at 303-314, FOOT_FIT at 132), `tools/anim/export_clips.py`, `tools/anim/clips_to_luau.mjs`, `tools/anim/render_pack_strips.py`, outputs in `art/anim/` (clips.json, AnimationData.luau, AnimationData.rbxmx, strips, previews). `art/blender/README.md` documents the pipeline.

The fix (from a code read): the torso now tips 28° about the HIP (RootJoint pivot at the torso bottom), the head is counter-rotated 24°, the arms hang vertical and the straight legs scissor (+20°/-24.5°). Make it read like Minecraft sneaking: keep the neck about fixed by rotating about 20-25° and moving the torso back by 12·sinθ px and up by 12(1-cosθ) px with the existing `to` channel (a top-pivot tilt on the hip joint); legs back about 4 px, parallel and vertical, short strides in Crouch_Walk (it must still fit 7 studs/s, FOOT_FIT); head upright over the shoulders; arms along the body (0-6° from the chest); upper body drops about 3 px. Update `Sneak` to match so check_crouch keeps guarding the clips.

Pipeline: Blender 5.1 headless (`"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/author_clips.py --python tools/anim/export_clips.py`), then `node tools/anim/clips_to_luau.mjs art/anim/clips.json > art/anim/AnimationData.luau`, StyLua with the game's stylua.toml (pipeline/vendor/stylua.exe), `python tools/anim/check_pack.py art/anim/clips.json`, then render the crouch rows before and after (`render_pack_strips.py`) and write `art/anim/AnimationData.rbxmx` (a ModuleScript named AnimationData_New with the new Source; the module is about 393 KB, over Studio's 200k-character Source write limit, so Aiden inserts it by File > Insert from File).

Do NOT touch Roblox Studio, `src-mirror/`, any Luau game script, or Config. Done = check_pack passes; a before/after strip PNG (idle, walk, side and front) saved in `art/anim/`; the .rbxmx written; a short report at `T-Interactive/games/voxelwars/reports/v1/crouch-clips.md` listing the new key angles, the stride, the check output and whether Config's crouch footstep rows (`StrideStuds.Crouch 2.33`, `StepScale.Crouch 0.5`) or check C60's crouch tolerance (`CutsceneProbe.luau` 1182-1187) need changing (do not change them; the main session does). If you are working in `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox` itself, touch only this step's files, commit nothing, switch no branch.

Shared notes folder for this group of sessions (outside the repo; read siblings' notes there, leave hand-over notes or large findings there instead of pasting them into messages): C:\Users\aiden\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_917db7e3-8a1e-461b-898a-98d40b1901ae

## B5 — 2026-11-10 20:55 — session 0f3350b1

Background (from the session that started this one):
VoxelWars is Aiden's private Roblox voxel PvP game. Its cosmetics today are flat voxel hats and capes on one shared palette texture; Aiden liked the Blender-made class gear and on 2026-11-10 chose a full cosmetics revamp (Part B: remade and new hats and capes, outfit sets, textured trails, KillFx/Aura/WinFx slots, bigger loot pools) to ship with a new dressing-room viewer as Release 2 "Wardrobe". The main session builds Release 1 (touch controls, bridging, crouch) in Studio meanwhile; this art work never touches Studio, and Aiden approves boards before any upload or import.

Task:
Start Release 2's art program for VoxelWars, offline (no Studio): Part B Slice 8a's kitlib foundation, then the W0 wearables/outfit direction board and the F0 VFX storyboard for Aiden. Read Part B in `C:\Users\aiden\.claude\plans\typed-imagining-dragon.md` (Slices 8a, 10, 11; rules and budgets) and step 2b-2d of `C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md`.

1. 8a kitlib: extract `T-Interactive/games/voxelwars/tools/kit/kitlib/` (geom, uv, paint, rig, checks, stage, export) from `tools/models/make_gear.py`. Proof required: the refactored make_gear.py reproduces every gear piece digest and the sha1 of both uploaded gear sheets (`art/gear/gear_atlas_1/2.png`) byte for byte; if it cannot, leave make_gear.py frozen and make kitlib a fork, and say so. Add the recipe skeleton `make_wear.py` (hats, capes with drape, outfit sets) and `make_fx_tex.py` (trail textures) writing to `art/kit/<family>/`.
2. W0 board: the direction for remade hats (5) and capes (7, draped and swaying), the 10 new hats, 6 new capes and 4 outfit sets (torso, sleeves, legs), at the class-gear quality Aiden liked (`art/gear/gear-look-*.jpg`), within the budgets (hat 1,500 tris, cape 1,000, outfit 3,800, rarity glow steps Epic 4% / Legendary 8% / Mythic 12%), rendered from the kitlib recipes in Blender headless. Two directions where a real choice exists.
3. F0 storyboard: textured trails (5 upgraded + 5 new) and the new effect slots KillFx, Aura (hub only) and WinFx, within the particle caps (hub 120 live, match 80, half on low-end).
Use the `experience-designer` subagent (board mode) for the boards; publish each as a private HTML artifact Aiden can open on a phone. Current cosmetics: `src-mirror/ReplicatedStorage/Shared/MetaConfig.luau` Cosmetics rows (1177-1468) and `art/models/manifest.json` (voxel hats/capes on one palette).

Do NOT touch Roblox Studio, `src-mirror/`, game scripts, uploads or Creator Hub (uploads, Import 3D and saves are Aiden's gates). Done = the kitlib proof result, the two board links, and a short report at `T-Interactive/games/voxelwars/reports/v1/wardrobe-art-kickoff.md` listing what Aiden must choose. If you are working in `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox` itself, touch only this step's files, commit nothing, switch no branch.

Shared notes folder for this group of sessions (outside the repo; read siblings' notes there, leave hand-over notes or large findings there instead of pasting them into messages): C:\Users\aiden\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_917db7e3-8a1e-461b-898a-98d40b1901ae

## B6 — 2026-11-11 21:58 — session 9ae7f1cf

Background (from the session that started this one):
T-Interactive is a Roblox studio repo run by a Game Master agent (see `CLAUDE.md` at the repo root). Every game's Studio scripts are mirrored into `src-mirror/`, and `node T-Interactive/pipeline/foreman.mjs mirror-gate <game folder>` must pass before any publish. Gate ids: R1-R3 remote-audit, E1-E5 exploit-lint, C1-C3 content-lint, S0-S3 schema-guard, L1/L2 Selene, F1 StyLua. The rules: never add a force flag past a gate; never delete repo files (move them to `T-Interactive/_archive/<date>/`); `.ps1` files are saved UTF-8 with BOM; the repo is LF. On 2026-11-11, while building VoxelWars Release 2 (Class Kits, server half K1), the luau-scripter found that remote-audit counts 0 handlers on VoxelWars because of the regex shape above. The VoxelWars build continues in the main session meanwhile; this session only fixes and measures the gate.

Task:
Fix the Foreman remote-audit gate so it sees remotes reached through a call, then report what it finds. Do not merge into master.

The bug: in `T-Interactive/pipeline/lib/gates/remote-audit.mjs`, `RE_SERVER_EVENT` (line 13) and `RE_CLIENT_FIRE` (line 15) capture the remote reference with `[\w.\[\]"']+?`. The character before `.OnServerEvent` / `:FireServer` must therefore be an identifier or bracket character. VoxelWars reaches every remote as `Net.Get("Name").OnServerEvent:Connect(...)` on the server and `Net.Get("Name"):FireServer(...)` on the client. The `)` never matches, so the gate finds 0 handlers across the 131 VoxelWars scripts, and R1 (handler without caller / caller without handler) and R3 (handler validation) have never really run on that game.

Do:
1. Read `remote-audit.mjs`, its use in `T-Interactive/pipeline/foreman.mjs`, and `T-Interactive/pipeline/tests/gates.test.mjs`.
2. Resolve call-shaped references to the remote's literal name as the leaf, on both sides: `Net.Get("X")`, `X:WaitForChild("X")`, `:FindFirstChild("X")`, and any helper of the same shape. Keep every form it matches today working.
3. Add tests to `gates.test.mjs` for the new forms, plus a negative case. Run `node T-Interactive/pipeline/tests/gates.test.mjs` and `tests/mirror.test.mjs`; both must pass.
4. Run the fixed gate, read-only, against every game mirror in the repo, at least `T-Interactive/games/voxelwars` (`node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/voxelwars`). Write its output to a scratch file outside the repo, so it does not overwrite `reports/last-gate.json`. List every finding by gate id, file and remote. Say which are real and which are false positives, and why.

Expected on VoxelWars: `ClassKit_Buy` shows as R1 (handler with no client caller). That is known and intentional: the server half (K1) is built and the client half (K2) comes later in the same release. Say how the gate should treat it. Do not add a force or skip flag; the gate is hard by rule.

Done looks like: a commit on this worktree's branch with the regex fix and the tests, both test files passing, and a report listing the findings per game. The Game Master decides when it lands, because a stricter gate may block the VoxelWars Release 2 build mid-way. Do not touch Studio, game code, `src-mirror/`, or any `state.json`.

Shared notes folder for this group of sessions (outside the repo; read siblings' notes there, leave hand-over notes or large findings there instead of pasting them into messages): C:\Users\aiden\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_917db7e3-8a1e-461b-898a-98d40b1901ae
