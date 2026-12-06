=== RESEARCH MEMO ===

# 138 · The fair comes alive: NPC life for solo servers, and a loading screen

- **For:** roblox-architect and experience-designer. Which release carries this is Aiden's call: Drop 4.1 by Thu 22 Oct, or Drop 5 on Thu 5 Nov.
- **Brief:** `T-Interactive/games/giant-pumpkin/prompts/fair-alive.md` (Aiden, 2026-10-16).
- **Method:**
  - Web research on 2026-10-16: Creator Hub reference pages, the DevForum, game wikis and guides, GDC Vault abstracts and papers.
  - Checked against the game's own documents: `architecture-v2*.md`, `buglist.md`, `releases/`, and the client mirror under `T-Interactive/games/giant-pumpkin/src-mirror/`.
  - Nothing under any `gamemaster/` folder was read. No file was changed.
- **Conventions:**
  - Every outside claim links to its source.
  - **(inference)** marks my own reasoning, not a source's.
  - All costs are estimates.
  - One direct quotation appears. Everything else is paraphrase.

## 0. The short version

1. **What makes a solo fair feel lived-in is routines, reactions and shared moments, not the number of bodies.** The cosy references use a few characters who keep schedules, notice what you do, and gather for big moments. Roblox hits use NPCs so a solo job or park still works.
2. **The two problems fresh eyes named (report 134) are the cheapest to fix:**
   - the empty Prize Pumpkin Field: the growers keep giants in the free beds and are seen tending them;
   - rivals who "look like computer characters": Mabel, Theo and Fern get routines, visible effort, personality and good-natured reactions.
3. **Make every 10-minute weigh-off a gathering.** At the bell (T−60 s) a small crowd walks to the stage, cheers the podium, then drifts away. Animal Crossing villagers gather in the final minute before New Year; ours gather in the final minute before each weigh-off.
4. **Run all of it on the client, driven by server time.**
   - Roblox's own guidance: animate NPCs on the client, use AnimationController rather than Humanoid, use your own movement code, pool NPCs, and spawn them only near players.
   - Positions computed from `GetServerTimeNow()` and the round schedule keep co-op players' crowds in step with no network traffic. Drop 5's racers already work this way.
   - The server is untouched. No schema change, no remotes.
5. **A performance budget (inference):**
   - at most 12 animated rigs on screen and at most 6 walking at once;
   - about +110 client-local parts at peak;
   - three distance tiers.

   Roblox publishes no phone ceiling. Its engine-wide animation throttling has been always-on since 29 Apr 2026, but it is unconfirmed whether that covers models created on the client. So we cull NPCs ourselves.
6. **Text lines are rationed; gestures are not.** At most one ambient speech bubble on screen at a time, at least 25 s apart, and no character repeats a line in a session. Reactions and replies to taps take priority. Most players skip text.
7. **NPCs must never pass for real players:**
   - fair-style role nameplates instead of player-style name tags;
   - the sun-hat grower mark wherever a grower appears beside real names;
   - NPC speech bubbles styled unlike player chat;
   - never in the player list, the chat window, or any player count.
8. **The loading screen should be "Today's programme".** One page shaped like a county-fair programme: a picture of the lead event plus up to five rows of what's on, with dates in the player's local time. A 3-6 s load still shows every event, which a slow carousel cannot do.
   - A Skip button from 1 s.
   - No forced minimum wait.
   - A hard time cap (15 s proposed).
   - Honest progress.
   - No prices and no ticking countdowns.
9. **Engine pitfalls to design out:**
   - `PreloadAsync` given asset-id strings (returns Failure or hangs; pass Instances, as the team found in Drop 4);
   - `game.Loaded` never firing for some clients (the cap handles it);
   - flicker if the default screen is removed before the custom one is in place;
   - `ResetOnSpawn`;
   - the arrival beat playing unseen under the overlay (needs a "loading done" handshake).
10. **Decisions for Aiden:**
    - which release carries this;
    - optionally, Server Fill set to Maximum or a higher Occupancy weight in matchmaking, so early players share servers;
    - optionally, Creator Dashboard Experience Events for the season dates.

## 1. Making a solo server feel populated

### 1.1 What the reference games do

| Game | What makes it feel lived-in | Lesson for the fair |
|---|---|---|
| Animal Crossing: New Horizons | <ul><li>A villager who sees you catch a fish claps ([Nookipedia: Fishing](https://nookipedia.com/wiki/Fishing)).</li><li>Villager hobbies include fishing and bug-catching, so neighbours visibly do your activities ([Nookipedia: Hobby](https://nookipedia.com/wiki/Hobby)).</li><li>Jock villagers act like competitors in the Fishing Tourney and Bug-Off ([AC Wiki: Events](https://animalcrossing.fandom.com/wiki/Events)).</li><li>Every villager gathers at the countdown in the last minute before New Year ([iMore](https://www.imore.com/animal-crossing-new-horizons-new-years-event-fireworks-countdown-new-years-items-and-more)).</li></ul> | React to the player's catch; rivals doing the same thing; a final-minute gathering |
| Stardew Valley | <ul><li>Villagers keep schedules by weekday, season and weather ([BisectHosting](https://www.bisecthosting.com/ru-ru/blog/stardew-valley-npc-summer-schedule-location-marriage-candidates-events); [wiki talk page](https://stardewvalleywiki.com/Talk:Penny)).</li><li>At the Fair, Mayor Lewis judges the grange display, and townsfolk comment, e.g. Caroline on Pierre's weeks of preparing his produce ([Stardew Wiki: Fair](https://wiki.stardewvalley.net/Stardew_Valley_Fair)).</li><li>Players say repeated lines make a villager feel like a catchphrase, and they want reactions to their milestones ([forum 2021](https://forums.stardewvalley.net/threads/making-the-game-feel-more-alive.6322/latest); [forum 2026](https://forums.stardewvalley.net/threads/1-7-socializing-wishlist.50404/latest)).</li></ul> | Routines; a neighbour's visible effort; varied lines that acknowledge what you did |
| Demon's Souls / the Souls series | <ul><li>Other players leave pre-written messages on the floor.</li><li>Bloodstains replay where another player died.</li><li>Brief "phantoms" show other players' actions.</li><li>All of it is meant to enhance the single-player game ([Wikipedia](https://en.wikipedia.org/wiki/Demon%27s_Souls)). Researchers call this "mingleplayer" ([arXiv](https://arxiv.org/pdf/2204.10949)).</li></ul> | Real players' traces, shown only through fixed templates, never free text |
| Grow a Garden | <ul><li>Named stall characters: Sam sells seeds, Steven buys crops, Raphael sells eggs, Eloise sells gear; plus NPCs that appear only during events ([Sportskeeda](https://www.sportskeeda.com/roblox-news/all-merchants-in-grow-a-garden)).</li><li>You can feed Sam once every 24 h to build friendship ([PCGamesN](https://www.pcgamesn.com/grow-a-garden/feed-npc)).</li></ul> | A small daily gesture that a character remembers |
| Adopt Me! | 161 NPC entries catalogued, with shopkeepers in its shops ([Bloxodes](https://bloxodes.com/wiki/adopt-me/npcs)) | Characters at fixed posts give places an identity |
| Welcome to Bloxburg | Job NPCs queue, ask for an order or a haircut, and leave unhappy if you get it wrong ([Sportskeeda](https://www.sportskeeda.com/roblox-news/5-jobs-new-players-must-check-roblox-welcome-bloxburg); [Bloxburg Wiki](https://welcome-to-bloxburg.fandom.com/wiki/Blox_Burgers)) | NPCs make a solo routine work |
| Work at a Pizza Place | Customers at the till are either real players or NPCs ([Stealthy Gaming](https://stealthygaming.com/how-to-play-work-at-pizza-place-in-roblox/)) | NPCs fill a role when players are missing |
| Theme Park Tycoon 2 | Computer-controlled guests whose numbers rise and fall with your park ([UChicago field notes](https://voices.uchicago.edu/202003sosc20224/2020/07/09/friendship-and-care-in-roblox)) | A crowd that responds to what you do |
| Fisch | <ul><li>593 NPCs catalogued: 163 service, 127 quest, 14 core, 79 event, and more ([Bloxodes](https://bloxodes.com/wiki/fisch/npcs)).</li><li>Angler quest-givers on nearly every island ([VGC](https://www.videogameschronicle.com/guide/fisch-angler-quests/); [Sportskeeda](https://www.sportskeeda.com/roblox-news/roblox-fisch-angler-quest-guide)).</li></ul> | A large cast at fixed posts, not wanderers |
| Dress to Impress | Lana hosts Style Showdown, announcing the themes, the voting and the eliminations ([Beebom](https://beebom.com/dress-to-impress-style-showdown/)) | A host frames the moment (ours already does) |
| Bee Swarm Simulator | Quest-giving bears stationed at fields, each with its own theme ([BSS Wiki](https://bee-swarm-simulator.fandom.com/wiki/Category:Bears)) | Characters tied to places and to progress |
| Big-budget crowds | <ul><li>Assassin's Creed Unity ran 40 fully simulated characters and 120 high-detail models, yet showed 10,000 crowd NPCs by swapping detail levels and reusing models ([GDC Vault](https://gdcvault.com/play/1022141/Massive-Crowd-on-Assassin-s)).</li><li>Hitman: Absolution reached crowds of 1,200 characters at 30 fps ([GDC Vault](https://gdcvault.com/play/1016443/Crowds-in-Hitman)).</li></ul> | A few full characters near the camera, cheap ones beyond |
| Real giant-pumpkin weigh-offs | <ul><li>Forklifts lift the giants onto the scale.</li><li>The 2025 Half Moon Bay winner celebrated sitting his children on his pumpkin.</li><li>The winning pumpkins then went on show at the festival ([ClickOrlando/AP](https://www.clickorlando.com/gallery/news/2025/10/15/california-engineer-wins-pumpkin-contest-with-2346-pound-gourd); [DOGOnews](https://edublogs.dogonews.com/2025/10/15/2346-pound-pumpkin-takes-top-prize-at-california-competition)).</li></ul> | Growers gather; the result is a shared moment; past winners stay on display |

**Research on crowds and presence:**
- **Placement:** crowds placed by rules that fit the scene look more plausible than random placement, and a camera at eye level hides random behaviour better ([Ennis, Peters & O'Sullivan 2011](https://norma.ncirl.ie/1613/)). Small conversation groups with body motion help ([Ennis, Gerdelan & O'Sullivan](https://ics-websites.science.uu.nl/docs/vakken/mcrws/xtra/Ennis.pdf)).
- **Animation variety:** for human-like agents, animations beyond the walk cycle raised perceived realism ([Molina, Rios & Pelechano 2021](https://upcommons.upc.edu/entities/publication/da00c7aa-c5fa-4237-bfc7-dbb900ec5261)).
- **Traces of others:** showing traces of other, earlier players raised feelings of social connection in a single-player VR game, with 34 participants ([Hirsch et al., CHI PLAY 2023](https://dx.doi.org/10.1145/3611057)).

### 1.2 What the patterns mean for the fair (inference)

- **Routines:**
  - Each character has a few places to be at set points in the 10-minute round and in the day.
  - Stops that fit the place beat random wander points: the stall counter when the cart arrives, the Records Board, the field arch.
- **Noticing:** short glances, waves and a one-line greeting as you pass, and a visible reaction to a big pumpkin (Animal Crossing's clap).
- **Gathering:** the weigh-off call at T−60 s is our countdown. The crowd gathers, cheers the podium, then disperses.
- **Rivals doing your work:**
  - The growers tend Prize giants in the same field where you tend yours.
  - Their weights appear on signs and boards.
  - On the podium they lose gracefully.
- **Lines versus gestures:** text is rationed. Most of the life is movement: waves, claps, pointing, sitting, chatting gestures.
- **Traces of real people:** boards, "Today's best here", pennants on gate rails and the Hall of Fame. NPCs point players towards them.

### 1.3 Speech bubbles: how often before it grates

- **No published "every N seconds" rule exists.** The nearest guidance:
  - Practitioner advice: a 12-20 s cooldown for ambient remarks, 25-40 s for flavour lines, and memory of each speaker's last 3-5 lines ([PulseGeek](https://pulsegeek.com/articles/dialogue-barks-timing-and-cooldown-best-practices/)).
  - A popular Baldur's Gate 3 mod stretches repeat intervals up to 5 minutes ([Nexus Mods](https://www.nexusmods.com/baldursgate3/mods/7034)).
  - Press round-ups single out repetitive NPC barks ([PC Gamer](https://pcgamer.com/which-npc-bark-are-you-most-sick-of-hearing)).
- **Valve's dialogue system** (Left 4 Dead onwards) matches lines against facts about the world, remembers history, and prefers the most specific rule ([GDC Vault](https://www.gdcvault.com/play/1015528/AI-driven-Dynamic-Dialog-through); [Emily Short's summary](https://emshort.blog/2012/03/16/gdc-2012-talk-on-dynamic-dialogue/)). A summary of a Valve talk adds that very specific lines should belong to one character only ([gcores](https://www.gcores.com/articles/130193)).
- **Players skip text:** at live demos, more than 80% of players clicked straight through an instruction screen ([gamedev.net](https://gamedev.net/tutorials/game-design/ux-for-games/7-ux-lessons-from-the-trenches-r4969)).
- **How Roblox speech bubbles work:**
  - `TextChatService:DisplayBubble` works only from client scripts. NPCs get bubbles by passing a part such as the head ([bubble chat guide](https://create.roblox.com/docs/chat/bubble-chat)).
  - Bubble lifetime is one global setting: `BubbleChatConfiguration.BubbleDuration`, 30 s by default, with up to 3 bubbles per speaker and a 100-stud maximum distance ([reference](https://create.roblox.com/docs/reference/engine/classes/BubbleChatConfiguration)).
  - Beyond 40 studs (the default MinimizeDistance) bubbles collapse into an ellipsis ([guide](https://create.roblox.com/docs/chat/bubble-chat)).
  - Per-bubble settings cover colour, font, size and tail, but not duration ([BubbleChatMessageProperties](https://create.roblox.com/docs/reference/engine/classes/BubbleChatMessageProperties)).
  - A `DisplayBubble` bubble reaches `OnBubbleAdded` without a TextSource, so NPC bubbles can be styled differently from player chat ([TextChatService](https://create.roblox.com/docs/reference/engine/classes/TextChatService)).
- My proposed budget is in 3.2.

### 1.4 Roblox engineering facts

**Roblox's own NPC guidance** ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)):
- Play NPC animations on the client, creating the Animator there. This saves server work and network replication.
- NPCs that stand still don't need a Humanoid; use an AnimationController. For NPCs that move, consider your own movement code plus an AnimationController.
- Turn off Humanoid states you don't use.
- Pool NPCs instead of destroying them; spawn them only when players are nearby and remove them when players leave.
- For procedural animation, write `Motor6D.Transform`, never `C0`/`C1`. Attach any extra parts outside the avatar's model hierarchy.
- The relevant MicroProfiler labels are `stepHumanoid` and `stepAnimation`.

**Animator and throttling:**
- `Animator.PreferLodEnabled` (on by default) lets the engine evaluate remotely simulated characters less often. `EvaluationThrottled` reports frames that reused the previous pose; skip procedural offsets on those frames ([Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)).
- Replication:
  - Animations played through an Animator created on the client never replicate. For a non-player model, animations must start on the server to replicate ([Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)).
  - Models created on the client stay on that client ([DevForum](https://devforum.roblox.com/t/animating-many-humanoids-locally/224977)).
  - That is exactly what ambient life wants.
- `Workspace.ClientAnimatorThrottling` throttles remotely simulated models based on whether the camera can see them, the frame rate, and the number of animations playing ([Workspace](https://create.roblox.com/docs/reference/engine/classes/Workspace)).
- Roblox's "Phase 3" announcement (10 Apr 2026):
  - throttling has been always-on since 29 Apr 2026 and can no longer be switched off;
  - it cuts animation CPU 25-30% in crowded scenes;
  - it applies to all characters, including local ones.

  A developer asked whether NPC models count; no Roblox staff reply answers that ([DevForum](https://devforum.roblox.com/t/4568218)). (inference) Don't rely on it for models we create on the client; cull them ourselves.

**Humanoid versus AnimationController:**
- An AnimationController plays animations on a model that has no Humanoid ([reference](https://create.roblox.com/docs/reference/engine/classes/AnimationController)). Developers who swapped report their lag largely went away ([DevForum](https://devforum.roblox.com/t/animating-many-humanoids-locally/224977)).
- What you lose without a Humanoid:
  - classic Shirts and Pants render only on a Humanoid ([DevForum](https://devforum.roblox.com/t/using-clothing-without-humanoid/602458));
  - (inference) the built-in overhead name, `MoveTo`, and automatic accessory attachment (accessories need hand-made welds).

  The fair's people use body colours and voxel accessories with no catalog clothing (architecture-v2), so nothing that matters is lost.
- Skinned meshes are a separate case: skinned MeshParts moving inside a model without a Humanoid force costly rebuilds ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).
- **Today's six fair people** (architecture-v2):
  - R15 rigs built with `CreateHumanoidModelFromDescription`;
  - anchored root, `EvaluateStateMachine = false`, idle animation only;
  - about 18 parts each.

  `EvaluateStateMachine` has no English description on the Creator Hub ([Roblox Wiki](https://roblox.fandom.com/wiki/Class:Humanoid)).
- `CreateHumanoidModelFromDescription` reportedly works in a LocalScript ([DevForum](https://devforum.roblox.com/t/load-the-players-character-into-a-dummy-in-a-localscript/2274391)). (inference) Cloning pre-built templates is simpler.

**NPCs on the client versus the server:**
- NPCs moved by the server replicate their state and position constantly. The usual fixes are compact simulation on the server with drawing on clients, or keeping all visuals on the client ([DevForum](https://devforum.roblox.com/t/scripting-npcs/4758354); [the 10,000-NPC thread](https://devforum.roblox.com/t/10000-physical-npcs-running-with-60-fps-on-low-end-device/3660293)).
- Purely ambient NPCs have nothing to replicate: each client works positions out from a shared clock.
  - `Workspace:GetServerTimeNow()` is the client's best estimate of server time. It is smoothed, never runs backwards, and is meant for synchronised experiences ([Workspace](https://create.roblox.com/docs/reference/engine/classes/Workspace)).
  - Community advice: send or derive a start time and a path, and let each client compute the rest ([DevForum](https://devforum.roblox.com/t/client-rendered-npcs-not-being-in-sync-with-other-clients/3678363)).
  - Drop 5's `FairRules.racerProgress` already does this.
- `WorldRoot:BulkMoveTo` moves many parts quickly, but use it only if movement measures as the bottleneck ([WorldRoot](https://create.roblox.com/docs/reference/engine/classes/WorldRoot)).

**PathfindingService:**
- The docs give limits and an example, but no cost figures ([Character pathfinding](https://create.roblox.com/docs/characters/pathfinding)):
  - a 3,000-stud straight-line limit;
  - a computation may pass 20,000 nodes;
  - the example calls `ComputeAsync` from a LocalScript.
- Community advice: path searches are expensive; space them seconds apart, share paths between NPCs, and use preset nodes ([DevForum](https://devforum.roblox.com/t/realistic-limits-of-pathfindingservice/616790)).
- (inference) The fair's walks are fixed. Author waypoint lists by hand and use no pathfinding at runtime.

**How many animated rigs a phone handles:**
- Roblox publishes no number. Community data points:
  - About 100 Humanoid NPCs with most states off used about 1.0-1.1 GB of memory; no device or frame rate was given ([DevForum, Aug 2025](https://devforum.roblox.com/t/stress-testing-multiple-npcs/3865003)).
  - Up to 30 skinned-mesh NPCs lagged a Pixel 7 Pro, but the main cause turned out to be network ownership ([DevForum, 2023](https://devforum.roblox.com/t/game-with-skinned-meshes-has-poor-performance-on-mobile-renderfidelity-doing-nothing/2649641)).
  - A test of 10,000 NPCs without Humanoids, moved by position updates, held 55-60 fps on an iPhone 8 Plus using heavy compression ([DevForum](https://devforum.roblox.com/t/10000-physical-npcs-running-with-60-fps-on-low-end-device/3660293)).
- (inference) For a cosy game aiming at 60 fps on mid-range phones, plan for at most 12 animated R15 rigs on screen, and measure.

**Collisions and the camera:**
- Roblox's default camera ("Poppercam") pulls in only for parts that collide, are mostly opaque and aren't trusses ([DevForum](https://devforum.roblox.com/t/how-to-remove-transparency-threshold-for-camera-occlusion/1407169)).
- That matches what happened with Fairgoer4: his colliding torsos pulled the camera in and could be climbed (decision 25, #64, #66).
- NPCs that don't collide avoid both problems.

**Keeping replication lean:** one developer found leftover `AnimSaves` folders (the Animation Editor's saves) inside models inflating network receive; removing them took it from 500 to 32 ([DevForum](https://devforum.roblox.com/t/what-is-with-this-slow-loading/267189)). (inference) NPC templates in ReplicatedStorage are all sent at join, because StreamingEnabled is off, so they must ship without these folders.

**What the fair already has** (local mirror and docs):
- **FairLife** (783 lines):
  - dresses the six rigs and speaks fixed Content lines with `DisplayBubble`;
  - moves the host on each client with `PivotTo`;
  - turns fairgoers within 45 studs to watch a pumpkin landing for 4 s, and cheers on a best or record;
  - holds a line back while its speaker's head would sit behind the HUD's top row;
  - keeps a 6 s gap between lines.
- **CountrysideLife** (848 lines) runs the cows, the tractor and the scarecrows.
- **Buglist #14:** the six idle loops play in step because each animation's length reads 0 while it is still loading. Preloading the NPC animations behind the loading screen fixes it.

### 1.5 Kid safety and the "no fake players" line

- **Fixed lines only, and names only inside fixed templates** (the game's existing convention).
  - Roblox makes developers responsible for filtering text they don't control: player input, generated words, external sources ([Text filtering](https://create.roblox.com/docs/ui/text-filtering)).
  - (inference) Fixed developer-written lines fall outside that. Randomly generated NPC names would need filtering, so don't generate them.
- **The rules that apply to fake players:**
  - Roblox's Community Standards forbid deceptive or misleading content or metadata used to drive discovery, monetisation or engagement, and impersonation that may harm someone's reputation ([Community Standards](https://about.roblox.com/community-standards)).
  - The Creator Rewards programme excludes artificial or automated activity ([DevForum](https://devforum.roblox.com/t/introducing-creator-rewards-earn-more-by-growing-the-community/3777628)).
  - I found no rule that names NPCs specifically; that is a gap.
- **(inference) So an NPC must never pass for a real user:**
  - no Roblox-style usernames, and never a stranger's real avatar (for example via `CreateHumanoidModelFromUserId`);
  - never in the player list, never typing in the chat window, never counted in any "growers here" number;
  - a fair-style role nameplate ("Mabel · fair grower") instead of the Humanoid's player-style overhead name;
  - the sun-hat mark (already on growers' podium plates) wherever growers sit beside real names;
  - NPC bubbles styled differently from player chat.
- **No fear:**
  - glances last 2 s at most;
  - no following, no staring, no blocking (NPCs don't collide);
  - fade NPCs in beyond about 40 studs, never right beside the camera.
- **No gambling look:** NPCs never bet, pick winners or talk odds.
- **No urgency beside a price:** the Keeper never says "hurry", and no NPC line mentions Robux, passes or offers.

## 2. Loading screens on Roblox

### 2.1 Engine facts

- **Where it lives:**
  - The screen's LocalScript and ScreenGui go in ReplicatedFirst, whose contents reach the client before anything else.
  - The script parents the ScreenGui to PlayerGui, then calls `ReplicatedFirst:RemoveDefaultLoadingScreen()`.
  - Roblox's samples then wait a fixed minimum, wait for `game.Loaded`, and destroy the screen ([Loading screens](https://create.roblox.com/docs/players/loading-screens)).
- **The default screen:**
  - If anything sits in ReplicatedFirst, Roblox's default screen removes itself after a few seconds anyway. Removing it with nothing to replace it lets players see the world loading ([ReplicatedFirst](https://create.roblox.com/docs/reference/engine/classes/ReplicatedFirst)).
  - Since April 2023 the default screen leaves once `game.Loaded` fires, plus the first character spawn when CharacterAutoLoads is on, instead of being held for 5 s ([DevForum](https://devforum.roblox.com/t/default-loading-gui-update/2233007)).
- **What "loaded" means:**
  - `game.Loaded` and `IsLoaded()` mean every initial Instance has reached the client. LocalScripts outside ReplicatedFirst don't run before that ([DataModel](https://create.roblox.com/docs/reference/engine/classes/DataModel)).
  - Textures and meshes keep arriving afterwards. Since Dec 2025 texture streaming is automatic: low-quality textures load first, then sharpen. In Roblox's Modern City test, time to that first quality dropped from 20.6 s to 3.0 s ([DevForum](https://devforum.roblox.com/t/introducing-texture-streaming/4144855)).
- **`ContentProvider:PreloadAsync`** ([ContentProvider](https://create.roblox.com/docs/reference/engine/classes/ContentProvider)):
  - It takes Instances, finds the assets they use, waits until each request finishes, and calls back once per asset with its status.
  - A failed asset is logged, not thrown.
  - SurfaceAppearance and MaterialVariant aren't supported.
  - Textures for hidden instances go to the disk cache.
  - The class page's guidance: "Only preload essential assets, not the entire Workspace." It says:
    - some pop-in is acceptable;
    - preload what the loading screen, the UI and the starting area need;
    - let players skip, or skip automatically after a set time;
    - don't build progress bars from `RequestQueueSize`, which rises and falls.
- **Pass Instances, not strings.**
  - Strings returned Failure for every image in this game's Drop 4 work (decision 21's note).
  - On the DevForum, animation ids passed as strings hung forever until Animation instances were passed instead ([DevForum, Sep 2025](https://devforum.roblox.com/t/contentproviderpreloadasync-yielding-forever-without-a-response/3959031)).
  - In Studio's Edit mode PreloadAsync reports Failure for images; check in Play mode instead (Drop 4, decision 13).
- **StreamingEnabled is off in this game** (at most 867 parts, under the team's 1,200-part rule).
  - If it is ever switched on, `game.Loaded` stops covering world parts that stream in later, and `WaitForChild` can hang on them ([DevForum](https://devforum.roblox.com/t/waitforchild-gets-stuck-when-the-part-loads-late-with-streaming-enabled/3684746)).
  - The screen's logic would have to change.
- **`ResetOnSpawn = false`.** Otherwise the screen can reset or reappear when the character spawns ([DevForum](https://devforum.roblox.com/t/respawning-and-loading-screens/284119)).
- **The first frame:**
  - A custom screen can appear 50-150 ms after Roblox's default one. Show a light first frame (colour and text), then the full screen with images ([DevForum, Dec 2025](https://devforum.roblox.com/t/loading-screen-not-instant/4129529)).
  - Removing the default screen before the custom one is parented causes a flicker; Roblox staff confirmed this in 2015 ([DevForum](https://devforum.roblox.com/t/custom-loading-ui-are-too-slow/14438)).

### 2.2 Length, skip and cap

- **What Roblox says:**
  - Joining and leaving costs players very little, so first impressions matter; get players to the fun fast ([Engagement](https://create.roblox.com/docs/production/analytics/engagement)).
  - New players decide within minutes ([Onboarding](https://create.roblox.com/docs/production/game-design/onboarding)).
- **No Roblox target for load length exists.**
  - One DevForum measurement for a heavy game: the default screen took 26.2 s, custom screens 26.8-32.4 s ([DevForum](https://devforum.roblox.com/t/help-with-loading-screen-length/601935)).
  - (inference) This place (about 830 parts, Terrain, about 170 images) should load in a few seconds on Wi-Fi. Measure it.
- **UX evidence:**
  - Waits of 1-10 s want an indeterminate indicator; waits over about 10 s want a percent-done bar ([NN/g](https://www.nngroup.com/topic/response-time/)).
  - A progress bar should never stall, lie or reset ([UX Tigers](https://www.uxtigers.com/post/progress-indicators)).
  - How a progress bar animates changes how long the wait feels ([Harrison, Yeo & Hudson, CHI 2010](https://www.chrisharrison.net/index.php/Research/ProgressBars2)).
  - A games rule of thumb ([Game Developer 2009](https://www.gamedeveloper.com/design/game-design-rules-loading-screens)):
    - show a progress indicator for waits over about 4 s;
    - never force a wait;
    - never cut text off mid-read, or time it to average load times;
    - keep the information reachable elsewhere in the game;
    - no spoilers.
- **Why a skip and a hard cap matter:**
  - Roblox itself recommends a skip or an automatic skip (ContentProvider).
  - In Oct 2025 `game.Loaded` never fired for some Windows players. The workaround resumed on either `Loaded` or a Skip event ([DevForum](https://devforum.roblox.com/t/coregui-waitforchilds-preventing-gameisloaded-from-firing-permanently-breaking-the-game/4012417)).
  - PreloadAsync can hang (see 2.1).
  - Developers note that skipping may leave some assets to pop in, which is acceptable ([DevForum](https://devforum.roblox.com/t/feedback-on-my-loading-screen/851218); [skip button thread](https://devforum.roblox.com/t/loading-skip-gui-button/1393568)).

### 2.3 Using the screen to show what's on

- **On Roblox:**
  - I found no write-ups of specific top-chart Roblox loading screens; that is a gap.
  - DevForum advice: add a loading screen only when it serves a purpose, such as joining friends, showing update news, or explaining the game ([DevForum](https://devforum.roblox.com/t/tips-on-making-a-loading-screen/269976)).
  - Marketplace kits advertise real ContentProvider progress against "fake timer" loaders, and offer a configurable skip delay ([BuiltByBit](https://builtbybit.com/resources/coreshun-asset-preloading-loading-screen.106073/); [BuiltByBit](https://builtbybit.com/resources/advanced-loading-screen-system.89583/updates)).
- **Outside Roblox:**
  - Loading screens carry art, lore, tips and briefings, and developers sometimes pad or fake their progress bars ([Wikipedia](https://en.wikipedia.org/wiki/Loading_screen)).
  - Art-led screens such as Dishonored 2's make the picture the focus ([Byteside](https://byteside.com/2020/11/an-ode-to-loading-screens)).
- **Players skip text** ([gamedev.net](https://gamedev.net/tutorials/game-design/ux-for-games/7-ux-lessons-from-the-trenches-r4969)). (inference) Few words; let the pictures do the work.
- **Roblox Experience Events:**
  - Creators schedule events on the Creator Dashboard, under Engagement → Events & Updates, up to 10 at a time.
  - Players can opt in to a notification when an event starts ([Experience events](https://create.roblox.com/docs/production/promotion/experience-events); [DevForum](https://devforum.roblox.com/t/events-platform-full-release/2226550)).
  - (inference) The loading screen's dates and any Experience Events should match.

### 2.4 Pitfalls

- **Screens that hang:**
  - waiting on `game.Loaded` or `PreloadAsync` with no cap;
  - asset-id strings passed to PreloadAsync;
  - `WaitForChild` without a timeout in ReplicatedFirst;
  - preloading everything, which makes players wait for assets they never see ([DevForum](https://devforum.roblox.com/t/preloadasync/2867969)).
- **Screens that hide real progress:**
  - fake timers;
  - padded minimum waits (the docs' 5-second wait is a sample, not a rule);
  - bars built from `RequestQueueSize`;
  - bars that stall at 99%.
- **Screens that read as an ad:**
  - A German consumer body (vzbv) criticised a Roblox starter-pack countdown that appeared without being asked for, calling it fear-of-missing-out pressure ([vzbv 2025](https://www.vzbv.de/sites/default/files/2025-04/25-03-11_Additional_information_vzbv_manipulative_design_online-games.pdf)).
  - University of Sydney researchers describe countdown timers and limited-time offers on Roblox as false urgency ([Sydney, May 2026](https://www.sydney.edu.au/news-opinion/news/2026/05/17/inside-the-pay-to-play-world-of-roblox-targeting-children-.html)).
  - (inference) Prices, passes or clocks on a loading screen make it read as an ad.
- **Others:**
  - flicker;
  - `ResetOnSpawn`;
  - too much content in ReplicatedFirst;
  - (inference, from the local docs) the arrival choreography playing unseen under the overlay: the host's wave, Plot 1's glow, and the camera set from SpawnCameraMark within its time window.

### 2.5 Mobile layout and accessibility

- **Safe areas:**
  - `ScreenGui.ScreenInsets = CoreUISafeInsets` (the default) keeps content clear of Roblox's top-bar buttons.
  - `None` is only for non-interactive backgrounds.
  - `ClipToDeviceSafeArea` clips content to the device's safe area.
  - The FullscreenExtension compatibility mode is not for new work ([ScreenGui](https://create.roblox.com/docs/reference/engine/classes/ScreenGui)).
- **The top bar:**
  - `GuiService.TopbarInset` changes as controls appear and disappear, so listen for changes ([GuiService](https://create.roblox.com/docs/reference/engine/classes/GuiService)).
  - Roblox's 2023 experience controls raised the reserved top band from 36 to 58 px, varying by device ([DevForum](https://devforum.roblox.com/t/studio-beta-for-experience-controls-available-now/2567355)).
  - Roblox staff advise using the safe-inset APIs instead of hard-coded numbers ([DevForum](https://devforum.roblox.com/t/inconsistent-top-bar/3228098)).
- **Screen sizes:**
  - iPhone 12-14 in landscape (844×390 points) loses 47 px on each side and 21 px at the bottom, nothing at the top ([Use Your Loaf](https://useyourloaf.com/blog/iphone-14-screen-sizes/)).
  - (inference) 667×375 (iPhone 6-8 and SE) has no notch.
  - (inference) Usable content area: about 750×311 at 844×390, and about 635×301 at 667×375 with 16 px margins.
- **Touch targets:** WCAG 2.2 AA requires at least 24×24 ([Deque](https://dequeuniversity.com/rules/axe/4.9/target-size)); the stricter AAA level asks for 44×44 ([TestParty](https://testparty.ai/blog/wcag-target-size-guide)). The team's 44 px rule matches AAA.
- **Player accessibility settings Roblox exposes:**
  - `PreferredTextSize` (Medium up to Largest). TextScaled labels ignore it, so use AutomaticSize and TextWrapped.
  - `PreferredTransparency`: multiply background transparency by it.
  - `ReducedMotionEnabled`: set tween times to 0 or swap movement for a fade.
  - Don't rely on colour or sound alone, and give separate volume groups ([Accessibility](https://create.roblox.com/docs/production/publishing/accessibility); [GuiService](https://create.roblox.com/docs/reference/engine/classes/GuiService); [Can I Play That?](https://caniplaythat.com/2025/08/27/roblox-introduces-global-text-size-accessibility-setting/)).
- **Adaptive design guidance:** test on real devices at the smallest expected size, use fonts readable on phones, and build panels that adapt to the screen ([Adaptive design](https://create.roblox.com/docs/production/publishing/adaptive-design)).

## 3. Recommendations for Giant Pumpkin Weigh-Off

### 3.1 NPC life, ranked

**How to read the cost columns** (all estimates):
- **Map:** static parts on the server. Drop 5 plans 867 of the 880 cap.
- **Client parts:** parts created only on the player's device. Drop 4's limit is 100; Drop 5 plans 185.
- **Rigs:** new animated character models.
- **Code:** new or changed client Luau lines.

| # | Idea | Map | Client parts | Rigs | Server | Code | Content |
|---|---|---|---|---|---|---|---|
| 1 | The weigh-off gathering at the stage | 0 | from the visitor pool (#3) | the pool | none | 200-300 | 0-6 lines; about 8 Balance rows |
| 2 | The growers' day in the free Prize beds | 0 | about 32 | 0 (moves Fern, Theo, Mabel) | none | 300-400 | about 15 lines |
| 3 | The strolling fair (a pool of visitors) | 0 | about 72 for 4 R15 rigs, about 108 for 6 | 4, then 6 | none | 350-500 | 0-20 |
| 4 | Characters who notice you (glance, greet, tap to chat) | 0 | 0 | 0 | none | 150-250 | 60-90 lines |
| 5 | Your weigh-in, noticed (reactions by size of moment) | 0 | 0 | 0 | none | 100-150 | about 12 lines |
| 6 | A small queue at the stall when the cart arrives | 0 | +1 per sack | the pool | none | 80-120 | about 4 lines |
| 7 | Bigger crowds in the fair evenings and Lantern Nights | 0 | +2-4 | the pool, +2 | none | 60-100 | about 4 lines |
| 8 | (Drop 5) people at the games | 0 | inside Drop 5's limit | the pool | none | part of Drop 5 | part of Drop 5 |

**Why this order:** #1 and #2 fix exactly what fresh eyes named, and #1 turns the game's core 10-minute rhythm into a social moment. #3 is the base population the others draw on. #4 and #5 are the interaction Aiden asked for. #6 and #7 are polish.

**1. The weigh-off gathering**

- **Timing** (drop2 A1/A5): the call at 9:00 (T−60 s), the weigh-off at 10:00 (T 0), the ceremony from T+0 to T+6 s.
- **Gathering:** at T−60 s, up to 6 visitors and Fairgoer4 walk to crowd spots in a loose arc facing the podium. They stand in groups of 2-3 and fidget with varied idles: shifting weight, pointing at the podium, chatting gestures. The walk takes 15-25 s.
- **The cheer:**
  - At T+1.4 s (first place's hop) they cheer, each starting 0-0.4 s apart, over the existing Claps sound.
  - Gestures only, no text, so nothing competes with the host's winners line at T+1.6 s.
- **Dispersal:** at T+6 s the podium clears, and the crowd drifts back to their routines over about 20 s.
- **Positions:**
  - Stored as offsets from PodiumMark in Balance, so no Map parts.
  - Outside the weigh-in camera's sight-lines, keeping the 2-stud margin of Test 4g.
  - At least 4 studs from every route (B5 zone 3), and on walk or plaza surfaces rather than the lawn (B5 zone 4).
  - No reserved names (B5).
- **Who sees it:** the schedule is a pure function of server time, so a player who walks up mid-way finds the crowd already in place. The client simply doesn't draw it beyond about 150 studs.
- **Kid safety:** cheering is warm and never depends on weight. Nobody ever boos.

**2. The growers' day**

- **The free beds:**
  - Every free bed (`OwnerUserId` 0) shows a fair grower's giant, created on the client. On a solo server that is 5 of the 6 beds; Bed k belongs to Patch k's owner.
  - Its size comes from a per-grower season curve, the same numbers anywhere the growers appear. (inference) If the growers are not on the global race boards today, keep them off and show their weights only on their bed signs.
  - It gets a lantern face at Lantern Night, matching the ad creative.
  - A client-side label reads "Mabel's Prize Pumpkin · fair grower", with the sun-hat mark.
  - When a player claims the bed, the giant fades out for everyone.
- **One grower tends each round,** on a rota by round number so co-op players agree:
  - leaves the growers' row after the standings hop (T+7.4 s);
  - walks the FestivalPath to their bed (about 175-200 studs, about 30 s at 7 studs/s; inference);
  - tends it: a watering can, a kneel or pat loop, a water splash;
  - says one line if you are within 20 studs;
  - is back at the row by T−75 s.
- **While away,** a "Back for the bell" chalk card hangs on their trolley (a GUI, 0 parts). Two of the three growers are always on the row in the weigh-in shot.
- **Prerequisite:** buglist #64. The growers' torsos must stop colliding before they walk.
- **Background:** this answers the emptiness note already in `next_planned` (drop4 decision 31). Stardew's Pierre and AC's competitive villagers are the model: a rival seen putting in the effort.

**3. The strolling fair**

- **The visitor pool:** 4 visitors, rising to 6 with Drop 5. They are unlabelled fair folk with no nameplate; two of them could be Rosie and Bert, Drop 5's other racers, so the regatta lanes later fill with people the player has met (inference).
- **Their loops and stops:**
  - the stall counter during the cart's arrival (2:30 and 7:30 of each round);
  - the Records Board and the race boards, in a reading pose;
  - the field arch;
  - benches and blankets (Drop 5 sitting spots);
  - pairs chatting on the green with gestures only.
- **Seasons and evenings:** 2 more visitors in each fair evening (:07:30-:27:30). Halloween hats from Mon 26 Oct to Mon 2 Nov, as the costumes already do.
- **Movement:**
  - Positions set directly along authored waypoint lists, with no pathfinding and no `Humanoid:MoveTo`.
  - Walk height fixed at y 1; speed 5-7 studs/s, with the walk animation's speed matched to avoid foot sliding.
  - A seeded schedule from server time, so co-op players see the same walkers.
- **Collision:** `CanCollide`, `CanTouch` and `CanQuery` all false. A visitor pauses or steps aside 1-2 studs when your character is within 3 studs ahead.
- **Rig choice:**
  - R15 rigs with AnimationController and a voxel hat, at about 18 parts each, match the named six.
  - R6-style rigs (7-8 parts) are cheaper but look different.
  - This is the designer's call, not Aiden's.

**4. Characters who notice you**

- **Glances and waves:**
  - Passing within about 15 studs in front of any NPC: a 1.5-2 s head turn, written through the neck's `Motor6D.Transform` and skipped on throttled frames. No following and no staring.
  - Waves at most once per 20 s per NPC (the existing `Npc.WaveGapSeconds`).
- **Greetings:** named characters greet once per session, with your DisplayName inside a fixed template, as the host's shout lines already do.
- **Tap to chat:**
  - Tapping an NPC makes them turn, wave and say a line from their own pool.
  - The lines refer to your progress using values the client already has: your heaviest pound count, today's ribbons, your Prize tend days, your place in this week's race.
  - There is a 5 s cooldown per NPC.
- **Tap prompt:** Drop 5 adds a "Prop" mode to the ActionBubble for its reactive props (A10). A 4.1 release needs a minimal version of it first.
- **Characters:** give each named character a distinct voice. (Example, inference) Mabel the forty-year veteran; Theo, young, excitable, fond of measuring; Fern, who talks to her pumpkins.

**5. Your weigh-in, noticed** (extends FairLife's existing watch and cheer)

- **Any weigh-in:** NPCs within 45 studs turn to look (this exists), and one claps.
- **A personal best:** 2-3 cheer, and the nearest grower says one line.
- **Taking a grower's place in the top three:** that grower takes it well and says one line. Never mocking.
- **A record:** every visible NPC cheers, plus the host's existing record shout.
- **A light pumpkin:** no reaction at all.

**6 and 7.**
- **The stall queue:** when the cart arrives, 1-2 visitors queue at the counter. The Keeper thanks them (`keeperThanks` exists), and they walk off with a seed sack.
- **Evenings:** 2 more visitors during each fair evening. At Lantern Night they carry lanterns and stop at the field arch to admire the lantern-faced giants.

### 3.2 Rules for all NPC life (proposals; the architect sets the final numbers)

**Budget:**
- At most 12 animated rigs on screen and at most 6 walking at once.
- NPC parts on the client at peak about +110: 4 visitors (about 72) + 5 field giants (about 30) + props.
- The client-part limit will need resetting, from Drop 4's 100 to about 210 for 4.1. Distance limits keep the measured worst scene well below that sum.
- Server work unchanged: no remotes and no schema change.

**Distance tiers:**

| Tier | Distance from camera | Visitors | Named six |
|---|---|---|---|
| Near | up to 60 studs, on screen | fully animated; glance, wave, speak | as today |
| Mid | 60-150 studs, or off screen | keep moving; idle only; no bubbles | idle |
| Far | beyond 150 studs | parked in the pool, unless part of a moment the camera can see | idle, with engine throttling |

**Speech budget:**

| Kind | Rule |
|---|---|
| Ambient flavour line | One bubble on screen at a time. At least 25 s between any two, and at least 90 s per speaker. Pools of 6 or more lines per character, drawn without repeats within a session. Halve the rate after 10 minutes in the same 60-stud area. |
| Greeting | Once per character per session |
| Reaction | One per event, as a priority line (waits out the 6 s gap, like HostCall) |
| Tap reply | Immediate, then a 5 s cooldown per NPC (`Prop.ReactCooldownSeconds`) |
| Gestures | Free, within the wave gap and the 2 s glance |
| Length | 50 characters or fewer, on screen 4-6 s |

- **Bubble duration:** if `BubbleDuration` is still the 30 s default, every ambient line lingers for 30 s. Either lower it for the place (player chat bubbles shorten too), or show ambient lines in a pooled custom BillboardGui with its own timing and fair styling, and keep `DisplayBubble` for the host. Check the current setting first.

**Honesty markers:**
- role nameplates for named NPCs;
- no nameplate on visitors;
- the sun-hat mark wherever a grower stands beside real names;
- NPC bubbles styled apart from player chat;
- no NPC in the player list, the chat window or any count.

**Tests to add:**
- **Test 7, the busiest scene:** the gathering at the stage, the camera on the green, Lantern Night, at 844×390. Report the client-part count against the new limit, animated rigs on screen against 12, and `stepAnimation` from the MicroProfiler.
- **Test 4g:** the weigh-in sight-lines with the crowd in place.
- **Test 6:** Content line counts.
- **The reviewer:** read every line for kid safety and never-negative wording.
- **Fresh eyes:**
  - At minute 3 on a solo server, does the fair feel populated?
  - Do the growers read as characters?
  - Does any NPC read as a real player?

### 3.3 Real people, without fakes

- **Existing traces:**
  - Keep the real global boards prominent, and let NPCs point at them. A board-reading line can use numbers only ("This week's best is 1,240 lbs!"), or a board's real DisplayName inside a fixed template if the reviewer accepts that.
  - Drop 5's "Today's best here" and the pennants on gate rails show other real players' play.
  - Build 2's Hall of Fame is our version of Half Moon Bay putting its winners on show.
- **Matchmaking (Aiden's gate, Game Settings):**
  - By default Roblox balances players across servers. Server Fill = Maximum fills each server before opening another ([docs](https://create.roblox.com/docs/resources/battle-royale/installation-and-setup)).
  - Custom matchmaking can raise the weight of the Occupancy signal, which is players divided by capacity ([Attributes and signals](https://create.roblox.com/docs/matchmaking/attributes-and-signals); [Customize](https://create.roblox.com/docs/matchmaking/customize-matchmaking)).
  - A DevForum report from Oct 2025 saw Roblox open 1-player servers instead of filling existing ones ([DevForum](https://devforum.roblox.com/t/roblox-is-creating-1-player-servers-over-filling-existing-ones-harming-interaction/3981365)).
  - (inference) Once the ads start on 23 Oct, fuller servers make the most of few players. The trade-off: in 6-player servers, a friend may find a full server.

### 3.4 The loading screen: "Today's programme"

**The idea (inference):** a carousel shows one card per 3-4 s, so a quick load shows a single event. A programme page shows all of them at once. Add a picture that cross-fades through the listed events while loading continues.

**Layout at 844×390** (scale the same to 667×375):
- **The top 58 px:** artwork only, because Roblox's top bar sits there. Read `GuiService.TopbarInset` rather than hard-coding 58.
- **The left 55%:** the lead event's picture, a real in-game capture, with:
  - a headline at 24 px;
  - one line at 16 px;
  - a date chip in local time.
- **The right 45%:** the heading "Today at the fair · Fri 23 Oct" at 18 px, then up to 5 rows. Each row has a 32 px icon, the name at 16-18 px bold, and when at 14-15 px; each row is at least 44 px tall.
- **The bottom strip:**
  - a 6 px progress bar with a two-word status;
  - a Skip button at the bottom right, at least 96×44 px, inside the safe area.
- **Two ScreenGuis:** the background uses ScreenInsets `None`; the content uses `CoreUISafeInsets`.
- **Sizing:** Scale sizing with text-size constraints, and nothing smaller than 14 px.

**Rows, in priority order (at most 5):**
1. **Today's special, if any:** the season's opening day; Halloween weekend; Drop 5's first day; Grand Weigh-Off day; or a fair evening live right now.
2. **The Prize Pumpkin Season:** grow one free giant, Grand Weigh-Off Sat 28 Nov, shown as days to go and never a ticking clock.
3. **This week's race:** the variety and "until Fri 30 Oct".
4. **From Drop 5:** this week's featured fair game ("counts double on your Fair Card").
5. **The fair evenings:** Golden Hour, First Frost, Harvest Moon; Lantern Nights in Halloween week.
   - Convert ":07:30 UTC" into local minutes with `DateTime:FormatLocalTime`, because some time zones are offset by half an hour ([DateTime](https://create.roblox.com/docs/reference/engine/datatypes/DateTime)).
6. **Always available as a fallback row:** the weigh-off every 10 minutes.

**How the rows change through the season (UTC, from the drop4 calendar and drop5 A9):**

| Window | Lead | Other rows |
|---|---|---|
| now until Fri 23 Oct 16:00 | The Prize Pumpkin Season opens Fri 23 Oct (in local time) | Weigh-offs every 10 min; Halloween week from Mon 26 Oct |
| 23-26 Oct | The Prize Field is open | Grand Weigh-Off (days to go); race: Porcelain Doll; the evenings |
| 26 Oct - 2 Nov | Lantern Nights | lantern faces; the race (Black Futsu from 30 Oct); Halloween weekend 30 Oct - 1 Nov |
| 2-5 Nov | the race of the week | the season; the evenings |
| 5-28 Nov | the featured game (Regatta until 13 Nov, then Tractor Pull, Kite Hill, Lost Ducklings) | Fair Card; the race (Fairytale, Kabocha, then the encore); Grand Weigh-Off; one more game, changing by day |
| Sat 28 Nov | Today: the Grand Weigh-Off (18:00 UTC, shown in local time) | tends close at 18:00; medals for every grower |
| after the finale | the results (with build 2: the Hall of Fame) | the fair's games; weigh-offs every 10 min |

**Timing:**
- **There is no minimum wait.**
- **First frame:** text and colour only. Parent the screen first, then call `RemoveDefaultLoadingScreen()`.
- **Pictures:** preload the 5 card images with callbacks, and fade each in as it arrives.
- **Skip:** shows from 1.0 s.
  - Before the game has loaded, it hides the programme and keeps a plain "Almost there…" backdrop.
  - After the game has loaded, it enters at once.
- **After `game.Loaded`,** preload the first-minute set as Instances, with a 4 s cap and honest n-of-N progress:
  - the HUD icons seen on arrival;
  - the NPC animations (this fixes #14);
  - UiTap, Plant, Water and Coins;
  - the Hub's and the arrival area's assets.
- **The screen leaves on** whichever comes first: loading done, Skip after loading, or the hard cap of 15 s from the first frame (the architect sets the cap). It fades over 0.35 s, or instantly with reduced motion.
- **The cards' wording is already printed elsewhere:** the Season page and the event chip carry the same information, so nothing is lost when a fast load cuts the screen short.

**Implementation notes:**
- **Card data:**
  - A self-contained card table (a ModuleScript) lives in ReplicatedFirst, because ReplicatedStorage's Config may not have arrived yet.
  - A Test 6 check confirms its dates match SeasonCalendar and Content.
  - Put the card strings in content-lint's scope.
- **The handoff to the arrival beat:** set a "loading done" flag (an attribute on LocalPlayer or a BindableEvent). FairClient waits up to 2 s for it before starting the arrival beat, so the host's wave and Plot 1's glow aren't lost under the overlay.
- **Ordering:** set the screen's DisplayOrder above the HUD and `ResetOnSpawn` false.
- **Silence:** no sound, since the volume settings aren't loaded yet.
- **No server change.** Optional telemetry (time to load, skipped or not) would need a server-side AnalyticsService call, so it is a choice for the architect or Aiden.

**Content rules:**
- No Robux, prices, passes, offers, "hurry" or "last chance".
- Dates and days only, never seconds.
- Every card is a free thing to do.
- No spoilers. Show a game only from its release date onward; "Coming Thu 5 Nov" only once the date is fixed in config.

**Accessibility:**
- AutomaticSize and wrapping. At Largest text size, drop each row's second line.
- With reduced motion: no cross-fades or slow pans; the picture swaps or stays put.
- `PreferredTransparency` applied to the panels.
- Contrast of at least 4.5:1 for body text (WCAG AA; general knowledge, not from this session).
- Position shown with dots and a number, not colour alone.
- Skip works from:
  - touch and mouse;
  - Enter or Space on a keyboard;
  - ButtonA or ButtonB on a gamepad;
  - never Escape, which opens Roblox's menu.

**Growing with Drop 5:**
- Five new card rows (Regatta, Tractor Pull, Kite Hill, Guess the Weight, Lost Ducklings), each starting on the release date.
- The featured game takes row 4. The others rotate through row 5 by day when no evening is live.
- A "New" ribbon for 7 days. The artwork is real captures once the games are built.
- The cap of 5 rows per session lets the same code carry a winter season as more rows. The screen's code does not change.

**Tests to add:**
- the first frame appears within a tick, with no images;
- the screen leaves at the cap when `Loaded` is stubbed to never fire;
- Skip works by every input;
- captures at 844×390 and 667×375;
- the reduced-motion path;
- PreloadAsync returns Success in Play mode;
- the arrival beat starts after the screen has gone.

### 3.5 Suggested release split (Aiden's call)

- **Drop 4.1** (Alt+P by Thu 22 Oct, before the ads on Fri 23 Oct):
  - the loading screen with the pre-season, opening and Halloween rows;
  - #1 the gathering, #2 the growers' day, #4 greetings and taps, #5 weigh-in reactions, with 4 visitors;
  - the honesty markers;
  - buglist #64 (non-colliding torsos).
- **If 4.1 is tight,** the minimum is:
  - the loading screen;
  - the growers' giants standing in the free beds, without the walking;
  - #1 using only the existing rigs.
- **Drop 5:** 6 visitors, #8 (people at the games), the five game cards, #6 (the stall queue) and #7 (evening crowds).
- **Build 2:** a Hall of Fame row on the loading screen, and the growers in the finale crowd.

### 3.6 For Aiden

- **Which release carries this.**
- **Optional, both through the Studio or Creator Dashboard UI (gate `studio_ui`):**
  - Server Fill = Maximum, or a higher Occupancy weight;
  - Experience Events for 23 Oct, 26 Oct - 1 Nov, 5 Nov and 28 Nov.
- **Not gates, but worth knowing:**
  - R15 versus R6-style visitors (consistent look against cost) is the designer's call.
  - All costs here are estimates until Test 7 measures them.

## Sources (index)

**Roblox documentation:**
- [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)
- [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)
- [AnimationController](https://create.roblox.com/docs/reference/engine/classes/AnimationController)
- [Workspace](https://create.roblox.com/docs/reference/engine/classes/Workspace)
- [WorldRoot](https://create.roblox.com/docs/reference/engine/classes/WorldRoot)
- [Character pathfinding](https://create.roblox.com/docs/characters/pathfinding)
- [Bubble chat](https://create.roblox.com/docs/chat/bubble-chat)
- [TextChatService](https://create.roblox.com/docs/reference/engine/classes/TextChatService)
- [BubbleChatConfiguration](https://create.roblox.com/docs/reference/engine/classes/BubbleChatConfiguration)
- [BubbleChatMessageProperties](https://create.roblox.com/docs/reference/engine/classes/BubbleChatMessageProperties)
- [Text filtering](https://create.roblox.com/docs/ui/text-filtering)
- [Loading screens](https://create.roblox.com/docs/players/loading-screens)
- [ReplicatedFirst](https://create.roblox.com/docs/reference/engine/classes/ReplicatedFirst)
- [ContentProvider](https://create.roblox.com/docs/reference/engine/classes/ContentProvider)
- [DataModel](https://create.roblox.com/docs/reference/engine/classes/DataModel)
- [DateTime](https://create.roblox.com/docs/reference/engine/datatypes/DateTime)
- [ScreenGui](https://create.roblox.com/docs/reference/engine/classes/ScreenGui)
- [GuiService](https://create.roblox.com/docs/reference/engine/classes/GuiService)
- [Accessibility](https://create.roblox.com/docs/production/publishing/accessibility)
- [Adaptive design](https://create.roblox.com/docs/production/publishing/adaptive-design)
- [Engagement](https://create.roblox.com/docs/production/analytics/engagement)
- [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding)
- [Experience events](https://create.roblox.com/docs/production/promotion/experience-events)
- [Matchmaking: attributes and signals](https://create.roblox.com/docs/matchmaking/attributes-and-signals)
- [Customize matchmaking](https://create.roblox.com/docs/matchmaking/customize-matchmaking)
- [Server Fill](https://create.roblox.com/docs/resources/battle-royale/installation-and-setup)
- [Community Standards](https://about.roblox.com/community-standards)

**DevForum, Roblox announcements and staff:**
- [ClientAnimatorThrottling Phase 3](https://devforum.roblox.com/t/4568218)
- [Texture streaming](https://devforum.roblox.com/t/introducing-texture-streaming/4144855)
- [Default Loading Gui update](https://devforum.roblox.com/t/default-loading-gui-update/2233007)
- [Experience controls (58 px top band)](https://devforum.roblox.com/t/studio-beta-for-experience-controls-available-now/2567355)
- [Inconsistent Top Bar](https://devforum.roblox.com/t/inconsistent-top-bar/3228098)
- [Events platform](https://devforum.roblox.com/t/events-platform-full-release/2226550)
- [Creator Rewards](https://devforum.roblox.com/t/introducing-creator-rewards-earn-more-by-growing-the-community/3777628)
- [game.Loaded never fired (Oct 2025)](https://devforum.roblox.com/t/coregui-waitforchilds-preventing-gameisloaded-from-firing-permanently-breaking-the-game/4012417)
- [Custom loading screen flicker (2015)](https://devforum.roblox.com/t/custom-loading-ui-are-too-slow/14438)

**DevForum, community posts:**
- [PreloadAsync hang with strings](https://devforum.roblox.com/t/contentproviderpreloadasync-yielding-forever-without-a-response/3959031)
- [Preloading too much](https://devforum.roblox.com/t/preloadasync/2867969)
- [Loading screen not instant](https://devforum.roblox.com/t/loading-screen-not-instant/4129529)
- [Loading screen length](https://devforum.roblox.com/t/help-with-loading-screen-length/601935)
- [StreamingEnabled and WaitForChild](https://devforum.roblox.com/t/waitforchild-gets-stuck-when-the-part-loads-late-with-streaming-enabled/3684746)
- [ResetOnSpawn](https://devforum.roblox.com/t/respawning-and-loading-screens/284119)
- [Skip button thread](https://devforum.roblox.com/t/loading-skip-gui-button/1393568)
- [Loading screen feedback](https://devforum.roblox.com/t/feedback-on-my-loading-screen/851218)
- [Tips on making a loading screen](https://devforum.roblox.com/t/tips-on-making-a-loading-screen/269976)
- [1-player servers (Oct 2025)](https://devforum.roblox.com/t/roblox-is-creating-1-player-servers-over-filling-existing-ones-harming-interaction/3981365)
- [Animating many humanoids locally](https://devforum.roblox.com/t/animating-many-humanoids-locally/224977)
- [Stress testing NPCs](https://devforum.roblox.com/t/stress-testing-multiple-npcs/3865003)
- [Skinned meshes on mobile](https://devforum.roblox.com/t/game-with-skinned-meshes-has-poor-performance-on-mobile-renderfidelity-doing-nothing/2649641)
- [10,000 NPCs](https://devforum.roblox.com/t/10000-physical-npcs-running-with-60-fps-on-low-end-device/3660293)
- [Scripting NPCs](https://devforum.roblox.com/t/scripting-npcs/4758354)
- [Client NPC sync](https://devforum.roblox.com/t/client-rendered-npcs-not-being-in-sync-with-other-clients/3678363)
- [Pathfinding limits](https://devforum.roblox.com/t/realistic-limits-of-pathfindingservice/616790)
- [Poppercam occlusion](https://devforum.roblox.com/t/how-to-remove-transparency-threshold-for-camera-occlusion/1407169)
- [Clothing without a Humanoid](https://devforum.roblox.com/t/using-clothing-without-humanoid/602458)
- [Humanoid models from a LocalScript](https://devforum.roblox.com/t/load-the-players-character-into-a-dummy-in-a-localscript/2274391)
- [AnimSaves inflating replication](https://devforum.roblox.com/t/what-is-with-this-slow-loading/267189)

**Games:**
- Animal Crossing: [Nookipedia: Fishing](https://nookipedia.com/wiki/Fishing), [Nookipedia: Hobby](https://nookipedia.com/wiki/Hobby), [AC Wiki: Events](https://animalcrossing.fandom.com/wiki/Events), [iMore](https://www.imore.com/animal-crossing-new-horizons-new-years-event-fireworks-countdown-new-years-items-and-more)
- Stardew Valley: [Stardew Wiki: Fair](https://wiki.stardewvalley.net/Stardew_Valley_Fair), [BisectHosting](https://www.bisecthosting.com/ru-ru/blog/stardew-valley-npc-summer-schedule-location-marriage-candidates-events), [wiki talk page](https://stardewvalleywiki.com/Talk:Penny), [forum 2021](https://forums.stardewvalley.net/threads/making-the-game-feel-more-alive.6322/latest), [forum 2026](https://forums.stardewvalley.net/threads/1-7-socializing-wishlist.50404/latest)
- Souls series: [Demon's Souls (Wikipedia)](https://en.wikipedia.org/wiki/Demon%27s_Souls), [Elden Ring paper](https://arxiv.org/pdf/2204.10949)
- Grow a Garden: [Sportskeeda](https://www.sportskeeda.com/roblox-news/all-merchants-in-grow-a-garden), [PCGamesN](https://www.pcgamesn.com/grow-a-garden/feed-npc)
- Adopt Me!: [Bloxodes](https://bloxodes.com/wiki/adopt-me/npcs)
- Bloxburg: [Sportskeeda](https://www.sportskeeda.com/roblox-news/5-jobs-new-players-must-check-roblox-welcome-bloxburg), [Bloxburg Wiki](https://welcome-to-bloxburg.fandom.com/wiki/Blox_Burgers)
- Work at a Pizza Place: [Stealthy Gaming](https://stealthygaming.com/how-to-play-work-at-pizza-place-in-roblox/)
- Theme Park Tycoon 2: [UChicago](https://voices.uchicago.edu/202003sosc20224/2020/07/09/friendship-and-care-in-roblox)
- Fisch: [Bloxodes](https://bloxodes.com/wiki/fisch/npcs), [VGC](https://www.videogameschronicle.com/guide/fisch-angler-quests/), [Sportskeeda](https://www.sportskeeda.com/roblox-news/roblox-fisch-angler-quest-guide)
- Dress to Impress: [Beebom](https://beebom.com/dress-to-impress-style-showdown/)
- Bee Swarm Simulator: [BSS Wiki](https://bee-swarm-simulator.fandom.com/wiki/Category:Bears)
- Big-budget crowds: [Assassin's Creed Unity](https://gdcvault.com/play/1022141/Massive-Crowd-on-Assassin-s), [Hitman: Absolution](https://gdcvault.com/play/1016443/Crowds-in-Hitman)
- Valve dialogue: [GDC Vault](https://www.gdcvault.com/play/1015528/AI-driven-Dynamic-Dialog-through), [Emily Short](https://emshort.blog/2012/03/16/gdc-2012-talk-on-dynamic-dialogue/), [gcores](https://www.gcores.com/articles/130193)
- Barks: [PulseGeek](https://pulsegeek.com/articles/dialogue-barks-timing-and-cooldown-best-practices/), [Nexus Mods](https://www.nexusmods.com/baldursgate3/mods/7034), [PC Gamer](https://pcgamer.com/which-npc-bark-are-you-most-sick-of-hearing)

**Research and UX:**
- [Ennis, Peters & O'Sullivan 2011](https://norma.ncirl.ie/1613/)
- [Ennis, Gerdelan & O'Sullivan](https://ics-websites.science.uu.nl/docs/vakken/mcrws/xtra/Ennis.pdf)
- [Molina, Rios & Pelechano 2021](https://upcommons.upc.edu/entities/publication/da00c7aa-c5fa-4237-bfc7-dbb900ec5261)
- [Hirsch et al. 2023](https://dx.doi.org/10.1145/3611057)
- [NN/g](https://www.nngroup.com/topic/response-time/)
- [UX Tigers](https://www.uxtigers.com/post/progress-indicators)
- [Harrison, Yeo & Hudson 2010](https://www.chrisharrison.net/index.php/Research/ProgressBars2)
- [Game Developer](https://www.gamedeveloper.com/design/game-design-rules-loading-screens)
- [gamedev.net](https://gamedev.net/tutorials/game-design/ux-for-games/7-ux-lessons-from-the-trenches-r4969)
- [Loading screen (Wikipedia)](https://en.wikipedia.org/wiki/Loading_screen)
- [Byteside](https://byteside.com/2020/11/an-ode-to-loading-screens)
- [BuiltByBit, asset-preloading loading screen](https://builtbybit.com/resources/coreshun-asset-preloading-loading-screen.106073/)
- [BuiltByBit, advanced loading screen system](https://builtbybit.com/resources/advanced-loading-screen-system.89583/updates)
- [Use Your Loaf](https://useyourloaf.com/blog/iphone-14-screen-sizes/)
- [Deque](https://dequeuniversity.com/rules/axe/4.9/target-size)
- [TestParty](https://testparty.ai/blog/wcag-target-size-guide)
- [Can I Play That?](https://caniplaythat.com/2025/08/27/roblox-introduces-global-text-size-accessibility-setting/)

**Kid safety and pressure design:** [vzbv](https://www.vzbv.de/sites/default/files/2025-04/25-03-11_Additional_information_vzbv_manipulative_design_online-games.pdf), [University of Sydney](https://www.sydney.edu.au/news-opinion/news/2026/05/17/inside-the-pay-to-play-world-of-roblox-targeting-children-.html)

**Real weigh-offs:** [ClickOrlando/AP](https://www.clickorlando.com/gallery/news/2025/10/15/california-engineer-wins-pumpkin-contest-with-2346-pound-gourd), [DOGOnews](https://edublogs.dogonews.com/2025/10/15/2346-pound-pumpkin-takes-top-prize-at-california-competition)

**Local:**
- `T-Interactive/games/giant-pumpkin/architecture-v2.md`
- `T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md` through `architecture-v2-drop5.md`
- `T-Interactive/games/giant-pumpkin/buglist.md`
- `T-Interactive/games/giant-pumpkin/releases/release-2026-10-16-drop4.md`
- `T-Interactive/games/giant-pumpkin/src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairLife.luau`
- `T-Interactive/games/giant-pumpkin/src-mirror/StarterPlayer/StarterPlayerScripts/Client/CountrysideLife.luau`

MEMO COMPLETE
