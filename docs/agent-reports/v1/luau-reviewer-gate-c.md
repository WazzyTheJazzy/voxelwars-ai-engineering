<!-- Filed by the Game Master from the reviewer's final message, 2026-11-10. -->

=== REVIEW REPORT ===
Cycle: voxelwars Gate C (turning the Studio-only rounds on for live servers), review round 1
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-gate-c.md (not written: this harness forbids report files, so the Game Master files this text)
Architecture: T-Interactive/games/voxelwars/architecture.md plus the round docs (read only where the code needed them)
Task: review replacing Theme.luau lines 15-21 (the three switches become `true`, `IS_STUDIO` removed) and everything a live server and live clients start running once they are on
Scope: MEDIUM. 12 scripts read in full (3,530 lines): Net 143, Main 213, RateLimiter 95, StanceService 195, TrainingService 414, Modes.Training 588, CombatService 426, BowService 409, AudioEvents 165, Bots.Brains.Hub 253, Bots.HubWalks 327, ClassService 302. Theme was read at its header and at every switch read (468, 599, 696, 701, 773, 850). 31 integration points checked with targeted reads: MatchService AddKill/End/Start/LeaveMatch/Close/allocateSlot; BotService AcquireTraining/pooledCount/hub bots; CrateService.open; PolicyGate; ReceiptService; PassService devOwned; LobbyService.SendToLobby; InventoryService voxelHeld/Clear; CosmeticService.equip; LeaderboardService.placeStatue; StatsService config reads and loadLoop; MetaConfig Gaps/HubBots/Cutscene and Polish blocks; Config header, Polish blocks, Training, Stance, Input; Items; Blocks; VoxelService Block_Action; AnimationCues.Init; ArenaDecor.Init; ClientMain; Stance; Interact; TrainingPanel; MetaUI crate card and probe block; AudioMix; every `IsStudio` branch in game code. Out of scope: the bodies of HubDress (927), ArenaDecor's dressing (1,302) and the client visual controllers (Icon3D, ChestCutscene, ViewModel, BowRig, Hub*Fx and others). Earlier rounds reviewed and play-proved them. They have no remote, saved data or grant, and only their Studio branches and remote use were checked here. ServerStorage.VoxelTest is Studio tooling, required only under Config.IsStudio (Main.server.luau:191).
Completeness: every in-scope script was read to its last line, and the line counts match the mirror. 12 relied-on Sources match the manifest by djb2 in Studio Edit: Theme, Net, Main, RateLimiter, StanceService, TrainingService, Training, CombatService, BowService, AudioEvents, Hub, HubWalks.
Play session: none (get_studio_state: Edit only); all reads were in Edit.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Buglist #21: remote-audit does not see `Net.Get("X").OnServerEvent` receivers, so R1-R3 checked nothing on this game. I audited all 13 Polish-branch remotes and the Polish meaning of Combat_Shoot by hand (VERIFIED CORRECT, Security).
- The replacement text was linted on a scratch copy of Theme.luau, using the game's selene.toml and stylua.toml with pipeline/vendor/selene.exe and stylua.exe. Before and after: Selene exit 0 with no findings, `stylua --check` exit 0. No unused local is left; nothing else in Theme reads `IS_STUDIO` or RunService.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Two MetaConfig comments say "a live server" has the switches off
Location: ReplicatedStorage.Shared.MetaConfig:1538 and 1557-1558   (mirror: ReplicatedStorage/Shared/MetaConfig.luau:1538, 1557)
Expected: comments describe the code. Actual: after Gate C a live server runs these rows, and the comments say it does not.
Impact: none at run time. The next reader is misled about the rollback.
Fix: luau-scripter, at the next MetaConfig touch, replace the two comment blocks.
Current code:
```lua
-- Only while its switch is on, so a live server loads and plays today's. Ids: content/assets.json.
```
```lua
-- Slice 5, the world (ui/CONTRACT-polish.md, "Slice 5: world"). Only while the polish switch is on, so a live server
-- has neither the dusk preset nor any of these rows. Sky ids: art/uploaded-world.json, content/assets.json.
```
Replacement code (complete block, paste as-is):
```lua
-- Only while its switch is on; off, a server plays v447's. Ids: content/assets.json.
```
```lua
-- Slice 5, the world (ui/CONTRACT-polish.md, "Slice 5: world"). Only while the polish switch is on: with it off a
-- server has neither the dusk preset nor any of these rows. Sky ids: art/uploaded-world.json, content/assets.json.
```

#2 [LOW]: Net header line 28 lacks the leading tab its neighbours have
Location: ReplicatedStorage.Shared.Net:28   (mirror: ReplicatedStorage/Shared/Net.luau:28)
Expected: the same indentation as lines 27 and 29. Actual: two spaces.
Impact: cosmetic only.
Fix: luau-scripter, at the next Net touch, change the line from `  Move_Stance           (stance: string)         -- "Walk"|"Sprint"|"Crouch"; only with Theme.Polish.Enabled` to the same text with a tab before the two spaces (`\t  Move_Stance ...`).

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74. No client script handles any PurchaseFinished. PassService's PromptGamePassPurchaseFinished is server-side and re-checks ownership. No switch-gated code adds a purchase path.
- ProcessReceipt count: 1, at ReceiptService:74.
- PolicyService: CrateService.open:125 refuses a PaidRandom crate (the Gem Crate, MetaConfig:749) unless PolicyGate.CanBuyRandomItem, which fails closed (a load error caches false). The roll stays on the server (CrateService:134-135). The cutscene only plays the server's Roll result on the client. Odds render on the CratesPanel cards (MetaUI:1019-1033) whatever the switches; the only crate-open fire is MetaUI:1306. HubShowpieces greets only PaidRandomAllowed players.
- Free text between players: none. The only TextBox in the DataModel belongs to a Studio plugin (RobloxPluginGuiService). No game script creates a TextBox.
- Client-supplied amount/reward/position/outcome: none. Move_Stance sends one of three names. Combat_BowDraw sends a boolean. Combat_Shoot sends an aim direction only; origin, power and cooldown are the server's. Training_Give sends an Items id and the stack size is Items.MaxStack. Training_SetClass sends a Classes.Rows id. Training_SetAttacker sends a boolean. Training_Enter and Training_ResetDummies take no arguments.

VERIFIED CORRECT:
- Replacement text: lines 15-21 in Studio are exactly the seven lines the brief quotes (Theme is 1,143 lines). `IS_STUDIO` is used only at :17-21, so removing it is complete. Every reader gets plain constants: Atlas resample :468, Reveal.Times.End :599 (CrateService BIG_ROLL_DELAY reads it on the server, so server and client now agree at 4.3), Polish.Enabled :696, Voxel3D.Enabled :701, Chest ColorMap :773, Cutscene.Enabled :850. No other place needs Studio to turn the rounds on. Config's `IS_STUDIO` only gates AllowSolo (:1036) and Config.IsStudio. MetaConfig's only gates ShowTestPriceFooter (:1166). No script reads a Studio field from Theme. No code is gated on PlaceId or JobId apart from StatsService's JOB_ID label.
- Security, the Polish remotes (Net.luau:96-123 is exactly these 13):
  - Move_Stance (StanceService.Request:134): RateLimiter.Allow at 0.1 s, string in ACCEPTED, a live bound character, no sprint while drawing. Speed is server-computed and clamped to MaxSpeed 24.
  - Combat_BowDraw (CombatService:404): boolean check; `true` is rate-limited at 0.1 s; `false` can only end an existing draw. BowService.Draw requires a Playing match, the sender alive, a Kind Gun selected and the cooldown ready.
  - Combat_Shoot on the bow path (CombatService:384): rate-limited at 0.1 s; typeof Vector3; magnitude finite and ≥ 0.5 (shoot:254-259). Release requires the server's own draw, the same match, the same item, the same character and MinDrawSeconds. Origin is the server-side head; power comes from the server clock.
  - Training_Enter (:119): limited at 3 s; in Players; not already starting, in a match or queued; the server-side root within PromptRange+slack of the gate; at most MaxArenas 4 arenas; a failed start closes the stuck match.
  - Training_Give (:164): limited at 0.15 s; IsId; the Items row must be a table (BreakTime refused); the sender's own Playing Training match and alive; the hotbar fit is checked.
  - Training_SetClass (:189): limited at 0.75 s; IsId; Classes.Rows; own match and alive.
  - Training_ResetDummies (:214): limited at 1 s; own match.
  - Training_SetAttacker (:227): limited at 0.5 s; boolean; own match.
  - Server-to-client remotes: Training_Stats goes to the owner only, numbers only. Combat_ArrowShot, Combat_ArrowHit and Combat_ArrowsClear go to players in that match only (BowService.toMatch). The shooter's character is already visible from the arrow; in v447 the tracer was a workspace Part every client saw. Combat_Hit sends the attacker only to the attacker (AudioEvents:80), so Murder Mystery's secret holds. Block_Changed goes to match players only, and Murder Mystery has AllowBuilding false (MurderMystery:53). The Gaps rows exist for every Polish key (MetaConfig:412-419).
  - Training cannot reach the profile. NoRewards is honoured in AddKill (MatchService:485), End/Wins (:533) and onMatchEnded (:575). The only stat writers are OnStat (Kills, Wins) and RewardService. The class and upgrade trial lives on match.Data.Trial, and LoadoutService only reads the profile. Training items, resources and attributes are cleared by LobbyService.SendToLobby:223-227 and Match.SpawnPlayer:380, so nothing leaves the arena.
- Studio hooks: every `assert(IsStudio)` function has callers only in VoxelTest, the Probes or the MetaUI probe block (MetaUI:1867, inside `Config.IsStudio`). BowService._Break and Interact._Test* no-op outside Studio. The four Probes load only under Config.IsStudio (Audio:30, HubWorldFx:483, MetaUI:1867, TrainingPanel:571). ReplicatedStorage.TestCall is created by no game script. The place has no RemoteFunction; Net creates only RemoteEvents. Studio-only attributes are guarded: ShopPreview (MetaUI:883), RewardPreview (Rewards:1692), DevOwnedPasses (PassService:63, :302), StudioDataStoreName (StatsService:652). No service attribute is set in the place (ServerStorage, ReplicatedStorage and Workspace attributes all empty).
- Live-only paths combined with the switches (every Studio/live branch in game code, listed):
  - Hub bots: BotService.hubBotTarget:470 gives 2 live and 0 in Studio (MetaConfig:961), so Brains.Hub's HubWalks path runs live for the first time outside C121's forced count.
  - Brains.Hub note():97, AudioMix.record:342 and AudioMix.Timed:487 are no-ops or pass-through live.
  - TrainingPanel builds 3 tabs live and 5 in Studio (:508).
  - FillInStudio is true (Config:944), so fill is the same in both.
  - AllowSolo, ShowTestPriceFooter, the DataStore name, the leaderboard store names and PassService confirm are unchanged from v447.
- Data: no switch-gated feature writes the profile. The StatsService.Apply callers are Class, Cosmetic, Crate, Index, Receipt, Reward and Upgrade, none switch-gated. StatsService does not require Theme. The config tables it reads (Character, Classes, Cosmetics, Crates, Leaderboards, Profile, Rewards, Slots, Stats) hold no switch-dependent row. MetaConfig's switch blocks only add Audio rows, LightPresets, Hub.World, ClassGear and KeeperIdleByRole; Config's only add Audio and Anim rows. So the saved shape stays schema v3 (ac396a5502ad4479 at v447, releases/.schema-snapshot.json), and a save made with the switches on loads with them off.
- Memory and lifecycle: these tables are cleared on Participant.OnRemoving: StanceService states, BowService draws, CombatService's five tables, TrainingService starting, RateLimiter lastCall. HubWalks connects its Map and tag signals once (watchedMap/tagWatched). Training bots leave through LeaveMatch → releaseBot on Close (MatchService:834-837). Arena slots are reused (allocateSlot:613). A player leaving while the arena loads is closed by endIfNoRealPlayers at the end of MatchService.Start. debugRows grows only in Studio.
- Server cost: BowService Heartbeat is bounded by bow holders and ArrowLifeSeconds. Training is capped at 4 arenas, 20 dummies in their own pool, MaxPlacedBlocks 500 each. HubWalks rebuilds are lazy, dirtied only by a statue swap or the gate build; 14.5 ms in the town with MaxWalk 90, measured earlier. Hub bots: 2, deciding every 3-8 s. ArenaDecor's workspace DescendantAdded is one IsA per instance. No new per-frame loop over players.
- Cross-system: every client fire matches its receiver's payload (TrainingPanel:169/197/222/227/515, Stance:146, Interact:188/306/326/348). Every Net.Get name the clients use is created in the Polish branch. Main's boot order puts HubDress before LobbyService and TrainingService, so the gate reads TownLayout.
- Not confirmed (a static read cannot see these):
  1. Hub bots on a real server: watch the first live session's server console for "[Bots] brain error Hub" and for bots stuck on keepers (T47). Buglist Q1-2 (the fill clamp counts the 2 live hub bots) is pre-existing in v447 and unchanged.
  2. The 3-tab Training panel (each tab 1/#tabs wide) never rendered in Studio: open it once on a live client.
  3. Full-server load: Players.MaxPlayers in the place file is 60. No session ran 4 Training arenas with match bots, hub bots and ArenaDecor at once. Read server memory and heartbeat in the Developer Console during the first live hour. Training_Enter allows at most one arena build plus 5 bot rigs per player every 3 s.
  4. Asset visibility for accounts other than the uploader: ReplicatedStorage.Assets meshes, ClassGearKit, MapV2/MapTown, ArenaDecor, the v4/v5 atlases and the gear sheets. Proof: a second account in a live server sees voxel items, gear and the town.
  5. Feel under real ping (100-200 ms): bow MinDrawSeconds on quick taps, the Move_Stance resend (0.12 s), the gate's 4-stud slack.
  6. Touch input: Interact reads MouseButton1/2 only. The bow and hold-to-place add no touch path, but this is unchanged from v447 and a question for roblox-playtester.
  7. Open Cloud verify and probe sessions (IsStudio false) will now evaluate Theme with the switches on. That is tooling, not game behaviour.

WAITING ON AIDEN:
- live_publish: after the Game Master applies the six lines, re-mirrors and mirror-gate passes, Aiden publishes (Alt+P in the VoxelWars session). Rolling back is the same six lines set to false plus a publish; saves are not affected.

FIX ORDER: n/a. #1 and #2 are independent LOWs for the next touch of MetaConfig and Net; neither blocks the Theme change.

VERDICT: PASS
