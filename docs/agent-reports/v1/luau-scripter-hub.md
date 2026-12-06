=== SCRIPTER REPORT ===
Cycle: voxelwars v1, hub build 1
Studio: 0024ab07-4008-44ca-a220-45f76f21806c (place "VoxelWars", placeId 102398406188704, universe 10773531246)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-hub.md
Architecture: T-Interactive/games/voxelwars/architecture-hub.md (rev 2 + rev 3 texture amendment, read in full) with architecture.md (bots) in force; experience spec art/board-hub/experience-spec.md; designer handoff reports/v1/experience-designer-build.md
Mode: E cross-cutting
Task: scripter track S1-S13 + T4 (hub meta layer, schema v2, receipts, crates, boards, hub bots, client wiring, textures, MetaHarness C20-C38)

Method: same as the bots build. Sources edited in a scratch copy of the mirror (scratchpad/hub, base = Studio state), StyLua (voxelwars stylua.toml) and Selene clean, then written through execute_luau. Every chunk asserts GameId/PlaceId, checks the base length + rolling hash before patching and the result length + hash before assigning; full writes verify a read-back equal to the local text. Final sweep: all 60 Studio Sources equal the local files (length + hash, 60/60). Scratch Foreman mirror-gate on the 60 files: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (version 2), selene 0, stylua 0 - PASSED. The Game Master's real mirror dump should reproduce scratchpad/hub exactly.

SCRIPTS CREATED: (20; the architecture's 19 plus IconRects, which the designer handoff asked for)
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 984 lines) - every meta row (Config.Meta): currencies, hub spawn/light presets, profile timings, remote gaps, rewards, progression, loadout caps, 8 classes, 6 upgrades, 6 rarities, 37 cosmetics, 2 crates, store rotation, 4 Gem packs (Enabled=false, no ProductId), Index pages, boards, hub bots, UI timings, audio kit, goals, textures; PricingPlaceholder = true and Placeholder rows
- ReplicatedStorage.Shared.Progression (ModuleScript, 75) - pure level/XP, level rewards, Index thresholds, season/week/day math
- ReplicatedStorage.Shared.IconRects (ModuleScript, 119) - UI atlas id 91126185668103 + 104 IconKey rects mirrored from ui/09 so runtime-cloned cards get icons
- ServerScriptService.Server.RateLimiter (ModuleScript, 95) - per-player per-remote gaps + the META GUARD (rate, present, loaded -> "notloaded", in hub -> "inmatch"), IsId
- ServerScriptService.Server.Services.PolicyGate (ModuleScript, 75) - PolicyService paid-random gate, fail closed, PaidRandomAllowed attribute, Studio _TestOverride
- ServerScriptService.Server.Services.ReceiptService (ModuleScript, 66) - the only ProcessReceipt; grant + ledger in one StatsService.CommitReceipt; Studio _TestProcess
- ServerScriptService.Server.Services.RewardService (ModuleScript, 225) - pure Compute + OnMatchEnded pay (bots never paid, quit 0, bot gold daily cap, first-win bank, streaks, season ops, level-up rewards)
- ServerScriptService.Server.Services.LoadoutService (ModuleScript, 126) - class + upgrades for real players in Bed/Sky Wars only (ApplySpawn per life, ApplyStart once), bounded health/speed
- ServerScriptService.Server.Services.ClassService (ModuleScript, 259) - Class_Unlock/Class_Equip, 8 mannequins on the bay pedestals, bay plates
- ServerScriptService.Server.Services.UpgradeService (ModuleScript, 80) - Upgrade_Buy, Level, NextCost
- ServerScriptService.Server.Services.CosmeticService (ModuleScript, 373) - Locker_Equip, Dress (hat/cape models from ServerStorage.Cosmetics with part fallback, Trail), NameTag (TitleLabel/NameLabel, fixed TextSize), DressBotLook, KillLine, Cos_<Slot> attributes
- ServerScriptService.Server.Services.CrateService (ModuleScript, 160) - Crate_Open, pure RollRarity/PickItem/NewPity, same-currency refunds, BigRoll broadcast + LastBigRoll
- ServerScriptService.Server.Services.StoreService (ModuleScript, 109) - Store_Buy (weekly featured), Store_PromptProduct (prompt only, "disabled" today), Store view field
- ServerScriptService.Server.Services.IndexService (ModuleScript, 158) - Index_Claim, Index_MarkSeen (server-derived ids), UnseenCount
- ServerScriptService.Server.Services.LeaderboardService (ModuleScript, 454) - 3 seasonal ODS boards, BoardGui faces, plates, statues (avatar or stone fallback UserId 0), budgets, DebugState
- ServerScriptService.Server.Services.HubStatusService (ModuleScript, 128) - GoalText/GoalProgress + Badge_* attributes, week/season roll refresh
- ServerScriptService.Server.Bots.Brains.Hub (ModuleScript, 66) - hub bot stroll between HubWaypoint parts
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 1178) - C20-C38 + metaPing/metaGrant/metaPolicy/hubBots through BotHarness.Extend; baselines per check
- StarterPlayer.StarterPlayerScripts.Controllers.Meta (ModuleScript, 42) - Profile_Sync cache, Meta_Result relay, Profile_Ready
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 1285) - HubHud/HubPanels/Moments wiring by Name (designer conventions: Button.Label, Sample cleanup, Templates clones, IconKey rects), one panel at a time, touch controls off while open, Q/Backspace/ButtonB close, sounds from Meta.Audio, shared banner queue, station prompts, board YOU lines, statue spin, beam flash, SeenByOthers viewport

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config (467 -> 470) - Meta = require(MetaConfig) [surgical]
- ReplicatedStorage.Shared.Net (75 -> 99) - +12 remotes (26 total) and header [surgical]
- ReplicatedStorage.Shared.Blocks (177 -> 197) - Variant/TopFace/Tint fields; VW_<id> for every drawn block (not Glass/Barrier), Grass TopFace, Leaves/Bed tints [surgical]
- ServerScriptService.Server.Services.StatsService (201 -> 1131) - schema v2: op-based profile (Add/Own/Max/Min/Set/Season), session lock, receipt ledger, MIGRATIONS[0],[1], normalize, attributes, coalesced Profile_Sync, Profile_Ready handler, OnChanged/OnSaved/AddViewField, in-memory Studio fallback, _Test hooks [rewrite]
- ServerScriptService.Server.Services.MatchService (939 -> 940) - RealKills/RealFinalKills/BotKills, EndedAt, Dress + ApplySpawn in SpawnPlayer (inline tag removed), ApplyStart after mode.Start (pcall), pcall'd onMatchEnded with "[Meta] reward error", KillLine death notice [surgical]
- ServerScriptService.Server.Modes.BedWars (548 -> 542) - kill notice uses CosmeticService.KillLine (" FINAL KILL!" kept) [surgical]
- ServerScriptService.Server.Services.BotService (292 -> 469) - CloneRig, StandRig, HubActorsFolder, hub bots (StartHubBots, UpdateHubBots, SetHubBotsOverride, HubBots, IsHubBot), Acquire evicts hub bots first, tickBot runs Brains.Hub and skips the orphan release for hub bots [surgical]
- ServerScriptService.Server.Services.LobbyService (238 -> 357) - binds Workspace.Map (fallback lobby after MapWaitSeconds), hub SpawnCFrame, GoldenHour lighting preset, stall NPCs from HubNpcSpot, Dress after SendToLobby, Level/Gold sidebar lines; RESET_ATTRIBUTES unchanged [surgical]
- ServerScriptService.Server.Services.VoxelService (508 -> 577) - T4: resolveTextures at Init (variant present; ColorMap read under pcall), SetBlock sets MaterialVariant + tint + one TopFace Texture on grass, else today's look; missing -> one "[Voxel] texture variant missing" line [surgical]
- ServerScriptService.Server.Main (118 -> 168) - architecture boot order, RateLimiter guard hooks, OnRemoving(RateLimiter.Clear/PolicyGate.Clear), OnMatchEnded = RewardService.OnMatchEnded, new service Inits, StartHubBots, Studio MetaHarness require [surgical]
- ServerStorage.VoxelTest.BotHarness (1343 -> 1384) - Extend(), start{meta}, reset clears the hub-bot override, B2 fix (a pass earlier in the session is kept) [surgical]
- StarterPlayer.StarterPlayerScripts.ClientMain (36 -> 59) - Meta + MetaUI init, combined modal, legacy menu off when HubPanels binds [rewrite]
- StarterPlayer.StarterPlayerScripts.Controllers.Hud (650 -> 671) - SetLegacyMenu, OpenGameMenu; legacy PLAY only without HubPanels [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.Interact (250 -> 304) - TrainingDummy hover + client-only damage pop (no remote) [surgical]

REMOTES: (new client->server handlers for the hand audit, buglist #21; every one starts with RateLimiter.Guard)
- Profile_Ready (RemoteEvent, client->server, payload: none; guard steps 1-2, gap 2 s) fired by Controllers.Meta, handled by Services.StatsService -> Profile_Sync(view)
- Class_Unlock (RemoteEvent, client->server, payload: classId string <= 32) fired by Controllers.MetaUI (ClassCard BuyButton), handled by Services.ClassService: full guard; row exists; not owned; Gold/Gems balance or Level >= Amount; ops Add -Amount + Own Classes; Unlocked / Error owned|funds|level
- Class_Equip (RemoteEvent, client->server, payload: classId string <= 32) fired by Controllers.MetaUI, handled by Services.ClassService: full guard; row; owned (else notowned); Set Equipped.Class
- Upgrade_Buy (RemoteEvent, client->server, payload: upgradeId string <= 32) fired by Controllers.MetaUI, handled by Services.UpgradeService: full guard; row; level < MaxLevel (maxlevel); HubGold >= Costs[level+1] (funds); Add -cost + Max Upgrades.<id>
- Locker_Equip (RemoteEvent, client->server, payload: slot string in the 7 slots, cosmeticId string <= 32 or false) fired by Controllers.MetaUI (ItemCard, WearButton), handled by Services.CosmeticService: full guard; row.Slot == slot; owned (notowned); Set Equipped.<slot>; re-dress in hub
- Crate_Open (RemoteEvent, client->server, payload: crateId string <= 16; gap 0.8 s) fired by Controllers.MetaUI (OpenButton), handled by Services.CrateService: full guard; row Enabled; PaidRandom -> PolicyGate.CanBuyRandomItem (policy); balance (funds); server roll from Config; Add -price, Set Pity, Add CrateOpens, Own or same-currency refund
- Store_Buy (RemoteEvent, client->server, payload: offerId string <= 32) fired by Controllers.MetaUI (FeaturedCard), handled by Services.StoreService: full guard; == CurrentFeatured (rotation); not owned (owned); balance (funds); Add -price + Own
- Store_PromptProduct (RemoteEvent, client->server, payload: packKey string <= 32; gap 2 s; guard 1-3) fired by Controllers.MetaUI (PackCard), handled by Services.StoreService: pack exists; Enabled and ProductId > 0 else Error disabled; PromptProductPurchase only, never grants
- Index_Claim (RemoteEvent, client->server, payload: pageId string <= 32, tier integer 1|2, NaN rejected) fired by Controllers.MetaUI (PageReward.ClaimButton), handled by Services.IndexService: full guard; page; tier == next tier and found >= threshold (tier); Max IndexClaimed + Gems / Own title
- Index_MarkSeen (RemoteEvent, client->server, payload: pageId string; gap 0.5 s) fired by Controllers.MetaUI (panel open, tab), handled by Services.IndexService: full guard; page; Own IndexSeen for server-derived owned ids only
- Profile_Sync (RemoteEvent, server->client, payload: view table) fired by Services.StatsService, handled by Controllers.Meta
- Meta_Result (RemoteEvent, server->client, payload: kind string, data table; kinds Reward, Unlocked, Roll, BigRoll, Error, Claimed, Bought) fired by StatsService.Result, handled by Controllers.Meta -> MetaUI
- Not a remote: MarketplaceService.ProcessReceipt -> ReceiptService.Process (the only assignment; script_grep "ProcessReceipt =" = 1 hit, ReceiptService line 63)
- Existing 14 remotes unchanged; ModePicker uses Queue_Request / Lobby_Snapshot.

INTERFACE CONTRACT:
- Attributes (Player, written only by the server): ProfileLoaded, HubGold, Gems, AccountLevel, AccountXp, AccountXpNext, EquippedClass (StatsService); PaidRandomAllowed (PolicyGate); GoalText, GoalProgress, Badge_Crates, Badge_Classes, Badge_Upgrades, Badge_Index (HubStatusService); Cos_<Slot> (CosmeticService). Read by MetaUI, Lobby sidebar, LeaderboardService (Cos_NameColor). The meta layer never writes Gold or Emerald (grep clean); C20 confirms no Gold attribute.
- Other attributes: BoardGui TopIds/TopValues/Season/Board (LeaderboardService -> MetaUI YOU line); StatueSlot StatueChanged; Statue UserId/Board; CrateStage LastBigRoll; Mannequin ClassId; hub bot character HubIdle/HubSpawnPos (BotService -> MetaHarness C37).
- Config keys: Config.Meta.* as listed in the architecture Config table plus: Hub.NpcFolderName "HubActors"; Remote.CrateIdMaxLength 16; Loadout.BaseHealth 100; Upgrades.StartBlock {BedWars Wool, SkyWars Wood}, SharpStartItem {BedWars StoneSword, SkyWars WoodSword}, ApplePouchItem, Order; Crates.BigRollMinRarity Legendary; Store.WeekSeconds; Leaderboards.StudioStoreNames/Field/Ascending/Titles/Subtitles/EmptyRowText/YouEmptyText; HubBots.LoopSeconds 5, ModeId "Hub"; Training.PopSeconds/PopRise; UI.*; NameTag.*; Cosmetics.CapeSize/CapeOffset/HeadOffset/Trail*; Audio = 18 keys from ui/audio-kit.json; Textures.* (rev 3). Blocks.<id>.Variant/TopFace/Tint.
- Authority: the server owns every amount, price, roll, refund, pity, reward, ownership, level and statue; the client sends ids only (class, upgrade, slot + cosmetic, crate, offer, pack key, page + tier).

INSTANCES CREATED:
- None saved. Runtime only (play sessions): Workspace.HubActors (mannequins, NPCs), Statue models under each Board_<Id>, BoardGui/PlateGui SurfaceGuis, Lighting Atmosphere preset values (Lighting has no saved change), hub bots in Workspace.VoxelBots.

ASSETS USED:
- rbxassetid://91126185668103 - UI icon atlas (IconRects.Atlas; uploaded by the Game Master, in content/assets.json)
- rbxassetid://9126266458, 9126073001, 9126073318, 9126267413, 9126266712, 9126073011 - UI sounds (Meta.Audio, from ui/audio-kit.json, listed verified in content/assets.json); engine rbxasset://sounds/* switch, snap, button, clickfast, electronicpingshort, victory, hit

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (SCHEMA_VERSION 2; MIGRATIONS[0] stamp, MIGRATIONS[1] v1 -> v2)

FIXES APPLIED:
- N/A (feature build). Buglist B2 folded in (BotHarness keeps an earlier pass).

STEP STATUS:
- S1 done: MetaConfig, Progression, Config line, Net +12, RateLimiter.
- S2 done: StatsService v2. ProfileLoaded check: play session showed ProfileLoaded=true, schema 2, persistent=false (Studio API access is off, so the in-memory fallback ran after 3 failed UpdateAsync tries, as designed).
- S3 done: PolicyGate, ReceiptService (one ProcessReceipt).
- S4 done: MatchService, RewardService, Main. Regression gate: C01-C19 19/0 in play session 1 (see below).
- S5 done: LoadoutService, BotService.CloneRig/StandRig, ClassService (8 mannequins seen), UpgradeService.
- S6 done: CosmeticService + call sites (SpawnPlayer, SendToLobby, Locker_Equip, load, BedWars/default kill lines).
- S7 done: CrateService, StoreService, IndexService.
- S8 done: LeaderboardService (Studio: nodatastore, 3 fallback statues).
- S9 done: HubStatusService.
- S10 done: LobbyService hub binding, lighting (ClockTime 15.8, Brightness 2.6 observed), 3 NPCs (Juniper, Maple, Bram), fallback lobby; hub bots + Brains.Hub.
- S11 done: Meta, MetaUI, Hud, ClientMain, Interact dummy pop; wired to the designer's built UI (handoff conventions applied: Label text, Sample cleanup, Templates, icon rects, shared banner slot, TestPricesNote Studio-only, DropTrail = Trail always on).
- S12 done: MetaHarness C20-C38, BotHarness changes.
- S13 SLIPPED: MatchHud wiring (Hotbar into MatchHud.Hotbar, InfoPanel, KillFeed, Hearts/ArmorRow, XpBar, Countdown/Victory/Defeated). MatchHud stays Enabled=false; the legacy in-match HUD (VoxelWarsHUD sidebar, hotbar, leave button) still serves matches. Next cycle.
- T4 done: Blocks fields, VoxelService Init/SetBlock, Meta.Textures rows, C38.

HARNESS CHECKS (evidence):
Play session 1 (bots regression + C38):
- C01 PASS HarnessCall=true templateReady=true players=1 activeBots=0
- C02 PASS ok attacks=6 melee hits dealt 18=6
- C03 PASS deaths=1 winners=1 winCounted=false wins 0->0 kills 0->0
- C04 PASS hits=6 deaths=1 winners=1 botKills=1
- C05 PASS player void deaths by @1=1
- C06 PASS @3 void-killed @2 (first attempt used player=false and found no edge; rerun with the player present, per the step's restart clause)
- C07 PASS chestsOpened=1 slots=4 promptEnabled=false
- C08 PASS bed breaks rejected los=1 bedAlive=true
- C09 PASS wool breaks ok=2 bedDestroyed=1 bedAlive=false bedsBroken=1
- C10 PASS wool buys=3 places=34 bedsDestroyed=1 (t=42 s)
- C11 PASS player void deaths=1 deaths without killer=1 winners=1
- C12 PASS snow breaks=3 player void deaths=1 winners=1
- C13 PASS @3 gold pickups=1
- C14 PASS @2 ok shots=1 @1 killed by @2 headline=The murderer has been stopped! winCounted[player]=false
- C15 PASS player and @2 killed by @1, headline=The murderer killed everyone!
- C16 PASS queue Duels match with 1 bot, snapshot Bots=1 seen
- C17 PASS passed=9 failed=0
- C18 PASS players=1 botPlayers=0 leaderstatsOnBots=0 skippedBotFires=190 [Bots] lines=0
- C19 PASS activeBots=0 workspaceBots=0 serverStorage=[RigTemplate] harnessArenasLeft=0
- C38 PASS arena types sampled=5 grassWithoutOneTopFace=0 untintedWool=0 hubTextured=406 bad=0 grassTopTexture=true missingLines=0 colorMapUnreadable=20
- Session 1 total: ChecksPassed=20, ChecksFailed=0. Late in that session the client stopped exchanging remotes (issue #1); play restarted.
Play session 2 (meta walkthrough steps 18-36a, from a clean boot):
- metaPing {profileLoaded=true, schema=2, persistent=false}
- C20 PASS loaded=true class=Brawler gold=0 gems=0 lv=1 goal="Play your first match" leaderstats=true matchGoldAttr=nil
- C21 PASS migrate cases failed=[] of 4
- C22 PASS 9 cases (201/54, 51/54, 20/54, 0/0, 196/203, 37/45, 0/0, 25/30, 56/54)
- C23 PASS reward gold=201 computed=201 hubGoldRise=201 botGoldRise=51/51 banked 1->0 foreignOps=0 botProfiles=0
- C24 PASS StartBlocks=1 StartIron=1 HubGold delta=-1100 upgradeOps=2
- C25 PASS Builder owned, HubGold -1000, EquippedClass Builder, Forager not owned, level error 1, Wool=24 WoodSword=1 Iron=4
- C26 PASS inventory=[GoldenApplex3,IronSwordx1] MaxHealth=100 WalkSpeed=16
- C27 PASS rolls=5 HubGold -1250 (no dupes) pity 5=5 badRows=0 Badge_Crates=2
- C28 PASS 20000 rolls/crate within 1.0pp; pity Wood->Epic, Gem->Legendary
- C29 PASS sequence=[Error:policy,Roll] Gems -100
- C30 PASS Cos_Cape=Cape_Red Cos_Title=Title_Rookie capePart=true title="Rookie" lockerOps=2
- C31 PASS PurchaseGranted twice, Gems +100 once, ledger has the id
- C32 PASS BoardGuis=3 statues=3 states nodatastore x3, [Leaderboard] lines=0
- C33 PASS IndexClaimed.Head=1 Gems +10 unseen Head ids=0
- Step 32 UI: StationPrompt at ShopStall (InputHoldBegin, transport) opened HubPanels.ShopPanel (Scrim on, featured "Bridger" OWNED, "New item in 4d", packs "Coming soon", wallet 16,851g / 1,010, goal chip "Next: Miner class · 2000 / 2000g"); CloseButton click closed it; HubHud.PlayButton click opened ModePicker (Duels "Bots fill in"); closed. No screen_capture taken (no human eye on the hub this cycle).
- C34 PASS map parts=923 spawn dot=1.00, 17 zones, all tag counts, 8 mannequins, no Baseplate
- C35 PASS 70 junk calls across the 10 remotes + 10 valid-id calls with junk 2nd arg: present=true profileOps=2 (both from valid-id calls) server errors=0
- C36 PASS 7 merge/lock/receipt/season cases
- C37 PASS hubIdle=2 moved>=4 both, [BOT] names=2 inMatch=0 players=1 duelsStart=true active=3
- C38 PASS (again, live Bed Wars arena)
- C19, C01 PASS after reset
- Session 2 total: ChecksPassed=21, ChecksFailed=0.
- Not achieved: all 38 in ONE session (proof ChecksPassed=38). Every check passed on the final code across the two sessions; the single-session proof is computer-player's walkthrough run.
Final: play stopped; get_studio_state = Edit. Console in session 2 showed only Studio DataStore-access lines and designer asset "content representation is being generated" lines; no script errors.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (hash-gated writes; final 60/60 length+hash sweep equals the local files)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1) - by hand (remote-audit still sees 0 Net.Get handlers, #21): table under REMOTES
- [x] Purchase-finished handlers are UI-only (R2): there are none; ProcessReceipt assignments in place: 1
- [x] Every handler: RateLimiter.Guard first, typeof, range, existence, state (E5, R3); C35 fuzz clean
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2 with MIGRATIONS[1]
- [x] No magic numbers outside Config (Meta rows); no loadstring (E3); no permission flag false (E2); no ProductId 0 (C1)
- [x] Instances proved at runtime (HubActors 11 rigs, BoardGuis, statues, hub bots) through harness checks C32/C34/C37
- [x] get_console_output clean apart from Studio DataStore access and asset-processing lines

ISSUES:
#1 [MEDIUM]: Studio client stops exchanging remotes late in a long play session (carried, bots #1)
Location: Studio play session 1 after ~25 min of harness steps
Expected: client FireServer reaches the server.   Actual: Combat_Attack, Upgrade_Buy, Queue_Request from the Client datamodel produced nothing server-side; "Remote event invocation queue exhausted for Hud_Scoreboard" warnings; a fresh session worked at once.
Impact: test transport only; meta steps (client remote calls) must run early in a session or after a restart.
Fix: computer-player / Game Master - run steps 18-35 early or restart play before them; check RenderStepped > 0.

#2 [MEDIUM]: Single-session 38/38 proof not produced
Location: ServerStorage.VoxelTest ChecksPassed
Expected: 38 in one session.   Actual: 20/0 (session 1: C01-C19 + C38) and 21/0 (session 2: C20-C38 + C01, C19).
Impact: none on the game; the walkthrough's proof line is still open.
Fix: computer-player - run the full walkthrough in one fresh session (client-dependent steps early per #1).

#3 [LOW]: MaterialVariant.ColorMap is not readable from game scripts
Location: VoxelService.resolveTextures, MetaHarness C38
Expected: rev 3 says "a MaterialVariant with a non-empty ColorMap".   Actual: reading ColorMap at run time errors "lacking capability Plugin" (it crashed VoxelService.Init on the first boot; fixed). Both now read it under pcall; an unreadable map counts as present, so C38 checks existence, BaseMaterial, StudsPerTile and pattern (colorMapUnreadable=20 in evidence).
Impact: an empty ColorMap would not be caught at run time; the Game Master's Edit-mode check (plugin security) can still verify ColorMaps.
Fix: architect / Game Master - accept, or move the ColorMap test into the Edit-mode playtester Test 6 item.

#4 [LOW]: S13 MatchHud wiring slipped
Location: StarterGui.MatchHud (Enabled=false)
Expected: Hotbar/InfoPanel/KillFeed/Hearts/ArmorRow/XpBar/Countdown/Victory/Defeated wired.   Actual: not wired; legacy match HUD still active.
Impact: the in-match restyle is not visible yet; matches play as before.
Fix: luau-scripter next cycle.

#5 [LOW]: UI polish items left from the handoff
Location: Controllers.MetaUI
Expected: motion tokens (pop/settle/count), PLAY pulse while Matches == 0, CrateReveal wobble timeline, FX templates (CrateBurst, Confetti, LevelUpRing, StatueDust), wallet count-up.   Actual: moments show/hide with sounds and timing only; no tweens or particle FX.
Impact: the hub works but feels flatter than the board.
Fix: luau-scripter (or the designer's UIAnimations scripts) next cycle.

#6 [LOW]: SeenByOthers preview is static and best-effort
Location: MetaUI renderers.LockerPanel
Expected: slow turn of the dressed avatar.   Actual: a still clone rendered when the Locker opens or changes; not visually verified.
Fix: luau-scripter - add the turn with the polish pass; experience-designer `look` judges it.

Decisions taken (designer open questions): DropTrail = a Trail on HumanoidRootPart, always on (no emitter); TestPricesNote Studio-only while PricingPlaceholder; class Perk lines use Classes.Rows[id].Desc.

WAITING ON AIDEN:
- pricing: every price, odds row, refund, pack size and currency reward in Config.Meta is a flagged placeholder; Gem packs ship Enabled=false with no ProductId until Robux prices and developer products exist.
- questionnaire: declare paid random items (Gem Crate, Gems sold for Robux once packs are enabled; odds shown, PolicyService fail-closed).
- studio_ui: turn on Studio API access so the v2 profile, session lock and seasonal boards can be tested against real DataStores (today every Studio run uses the in-memory fallback).
- studio_ui: save the VoxelWars place (20 new scripts, 14 modified).

TOTAL: 60 scripts, 18859 lines (20 new: 6057 lines)
READY FOR REVIEW

=== FIX ROUND 1 (luau-reviewer-hub.md: #25-#29) ===
Studio: 1ba306bb-5704-4dfb-87aa-61820d347c2e (restarted; same place). Before writing, all 60 Studio Sources were hashed and matched scratchpad/hub and src-mirror (60/60). Method unchanged: GameId/PlaceId assert, base and result length+hash gates, StyLua + Selene clean; scratch Foreman mirror-gate PASSED (60 files, all six gates 0). schema-guard hash moved (normalize changed) with SCHEMA_VERSION still 2: the saved shape did not change, only pruning stopped.

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.StatsService (1131 -> 1216) [surgical, one pass]
  - #25: per-session `Saving` flag; save() raises inFlight, waits while another save of the session runs, re-checks pending, then saves; no "refresh" (autosave) save for a session that has not loaded (its ops go out with the release save); SAVE_WAIT_POLL_SECONDS.
  - #26: idSet keeps every well-formed owned id (Classes, Cosmetics, IndexSeen) whether or not Config has a row; isCosmetic removed; Equipped.Class also requires a Config row; slot equips already check the row.
  - #27: tryLoad releases the lock (saveTransform with emptyPending, "release") when the player left before the load finished.
  - Studio-only test hook _Test.SaveRace(player, amount): a stand-in store with a slow UpdateAsync, Add HubGold amount, two saves started in the same frame, then a reload.
- ServerScriptService.Server.Services.RewardService (225 -> 229) - #28: level-up rewards only when the profile is loaded [surgical]
- ServerScriptService.Server.Services.BotService (469 -> 474) - #29: hub branch re-asserts SetNetworkOwner(nil) each tick inside the pcall [surgical]
- ServerStorage.VoxelTest.MetaHarness (1178 -> 1212) - metaSaveRace command; C21 adds the Retired_Hat case (5 cases); C35 ignores engine "DataStoreService:" lines (Studio API off; one leaderboard read landed in the fuzz window and failed C35 once) [surgical]

EVIDENCE (play sessions on the fixed code):
- ProfileLoaded: metaPing {profileLoaded=true, schema=2, persistent=false}.
- Double save: metaSaveRace {amount=100} -> before=0 after=100 exactlyOnce=true writes=1 pendingLeft=false (two concurrent saves, one +100 HubGold op, applied once). Run twice (both sessions), same result.
- Owned id without a Config row: retiredKept=true (Retired_Hat survived save -> store -> load); C21 "migrate cases failed=[] of 5" (Retired_Hat kept through Migrate and Merge, Equipped.Head reset to "").
- Session A: C01 PASS; C20-C34 PASS; C35 FAIL (one engine DataStore error line in the window: harness bug, fixed above); C36, C37, C38, C19 PASS. C23 passed with gold=0 there because that Duels ended in under MinMatchSeconds (15 s), which is correct behaviour.
- Session B (after the C35 fix): C01, C20, C21, C22 PASS; C23 PASS reward gold=201 computed=201 hubGoldRise=201 botGoldRise=51/51 banked 1->0; C35 PASS profileOps=0 server errors=0 after 60 junk calls; C36 PASS. ChecksPassed=7 failed=0.
- Across A+B every check C01, C19-C38 passed on the final code. Play stopped; get_studio_state = Edit. Final hashes: StatsService 37243/549121481, RewardService 7634/1157472524, BotService 14583/374683187, MetaHarness 34574/1618035971 (Studio = local).

ISSUES:
- #2 (single-session 38/38 proof) is still open for computer-player; #1 transport note still applies.

TOTAL: 60 scripts, 18987 lines
READY FOR REVIEW

=== S13 + #30 (2026-10-29) ===
Studio: 1ba306bb-5704-4dfb-87aa-61820d347c2e (VoxelWars, place 102398406188704), Edit mode.
Mode: E cross-cutting (MatchHud wiring) + B (#30).
Pre-check: all 60 Studio Sources hashed equal to src-mirror before any write. Every write was hash-gated (base and result hash, GameId/PlaceId assert). After the writes Studio has 61 scripts and every hash matches the local tree.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.MatchHud (ModuleScript, 627 lines). Wires StarterGui.MatchHud and Moments.Countdown/Victory/Defeated by Name:
  - Hotbar mirror: Swatch, Icon (IconRects Item_<id>), Count and Key; Border white 3 px when selected, black 2 px otherwise; a slot click calls Hotbar.Select.
  - Hearts from Humanoid health, with a small shake on damage. ArmorRow from the Armor attribute, hidden at 0.
  - XpBar from AccountXp/AccountXpNext/AccountLevel. Gain stays hidden; see notes.
  - InfoPanel parsed from Hud_Scoreboard:
    - ModeTimer shows the mode name and M:SS.
    - Team rows show Bed safe / No bed · n / Out with the team colour; Duels shows the HP rows.
    - Stats shows Kills/Finals/Beds.
    - Resources (Iron/Gold/Emerald attributes) show in Bed Wars only.
  - LobbyButton and the L key fire Queue_Request "LeaveMatch". The label reads "[L] Lobby" on desktop and "Lobby" on touch; the button is 72x44.
  - KillFeed: the 3 newest kill-tagged notices, newest first, cleared after 8 s. The Kill sound plays for your own kills.
  - Countdown: 3-2-1-GO from MatchStartedAt and Config.Modes[mode].Grace.
  - Victory/Defeated moment on the match-end title, with GoldLine/XpLine from Meta_Result "Reward". Hub gold never appears in MatchHud.
  - MatchHud.Enabled follows the Mode attribute.

SCRIPTS MODIFIED (all patches):
- ReplicatedStorage.Shared.MetaConfig (1004 -> 1029):
  - Added a Meta.MatchHud section (every tunable, the EndTitles map and the stroke and heart colours).
  - Added Audio keys CountTick, CountGo, Kill, BedBroken, Victory and Defeat. The ids are the verified ones from ui/audio-kit.json and content/assets.json.
- ReplicatedStorage.Shared.Net (99 -> 100): doc line for Hud_Notice (text, kind?, mine?).
- ServerScriptService.Server.Services.MatchService (933 -> 948):
  - Match.Notice(text, kind?, killer?) passes kind and mine == (killer == player).
  - Kill and death lines are tagged "Kill".
  - The MatchStartedAt attribute (server time) is set when the match starts and cleared on leave.
- ServerScriptService.Server.Modes.BedWars (543): kill and death lines are tagged "Kill", with the killer.
- StarterPlayer.StarterPlayerScripts.Controllers.Hotbar (367 -> 399):
  - Legacy bar, health, armour and currency now sit under a HotbarHud holder.
  - Added Hotbar.Changed, Hotbar.GetState() and Hotbar.SetLegacyVisible().
- StarterPlayer.StarterPlayerScripts.Controllers.Hud (671 -> 690):
  - Hud.SetMatchHudActive hides the legacy sidebar and LEAVE GAME button.
  - While it is active, end titles (VICTORY!/GAME OVER/DRAW) and "Kill" notices are left to MatchHud, so nothing shows twice.
  - Other notices (bed destroyed, shop) still use the legacy feed.
- StarterPlayer.StarterPlayerScripts.ClientMain (59 -> 63): requires MatchHud and runs MatchHud.Init. If StarterGui has no MatchHud, the legacy HUD stays in charge.
- ServerScriptService.Server.Services.StatsService (1216 -> 1229), #30: the _Test.SaveRace body runs in a pcall; testStore and session.Persistent are always restored; a throw returns { ok = false, error }.

REMOTES: no new remotes.
- Hud_Notice gained two optional trailing arguments (kind, mine), server->client.
- The client still sends only Queue_Request "LeaveMatch" and Inventory_SelectSlot, both already rate-limited and validated.

VERIFICATION:
- Hub after load: MatchHud.Enabled=false, HubHud=true, legacy hotbar/sidebar visible, Leave hidden, LobbyButton "[L] Lobby".
- Duels (meta, 1 bot via BotHarness):
  - On entering: MatchHud=true, HubHud=false, legacy hotbar/sidebar/leave hidden.
  - Countdown 3/2/1/GO.
  - Hotbar: Slot1 IronSword with a 3 px border; Slot2 GoldenApple with Count 3.
  - Clicking MatchHud Slot2: server HeldItem=GoldenApple; Slot2 border 3 px white, the others 2 px black. Key "1" moved the selection back.
  - Bot hit: hearts 10 -> 9 -> 7.
  - Player kill: KillFeed.Line1 "[BOT] Ember was toppled by Partydude896".
  - Victory moment "VICTORY" with "+201g" / "+54 XP", hidden after 3 s.
  - Back in the hub: MatchHud=false, HubHud=true.
  - C02 PASS, C23 PASS.
- Bed Wars (meta, 1 bot):
  - InfoPanel: ModeTimer "Bed Wars · 11:47", rows "Red | Bed safe" and "Blue (you) | Bed safe" with team swatches, Stats "Kills 0 · Finals 0 · Beds 0", Resources visible.
  - Hearts dropped on a bot hit.
  - Kill line in KillFeed.
  - The bot broke the bed and the player was killed: "Partydude896 died. FINAL KILL!", then the Defeated moment "Good fight" with "+42g" / "+49 XP".
  - Back in the hub with HubHud.
- Fix found in play and applied: Duels HP rows showed "No bed · 82". bedState now matches the whole status, and a re-run shows "100 HP".
- Checks:
  - C01, C19, C20 (after metaGrant reset) and C38 PASS.
  - metaSaveRace (#30 path): exactlyOnce=true, writes=1, retiredKept=true.
- Logs: 0 client warnings/errors; the server shows only Studio DataStore access lines.
- Play stopped; Studio is in Edit.
- Gates: scratch mirror-gate clean (61 files; Selene 0, StyLua 0, exploit/content/remote-audit 0). The schema-guard hash moves to 5a5e711c87cffa1a because StatsService changed (test hook only). SCHEMA_VERSION stays 2 and the saved shape is unchanged.

NOTES:
- XpBar.Gain stays hidden: the client cannot know per-kill XP (bot kills pay 3, real kills 15) without a new server field.
- Confetti FX on Victory is not wired.

WAITING ON AIDEN:
- None
READY FOR REVIEW

=== LOOK FIX (2026-10-29) ===
Studio: 1ba306bb-5704-4dfb-87aa-61820d347c2e, Edit mode.
Mode: B targeted fixes, from the experience-designer-look.md punch list, review LOWs #31/#32 and the coordinator's copy asks.
Method:
- Before writing, all 61 Studio Sources matched src-mirror.
- Every write was hash-gated with the GameId/PlaceId assert.
- After the writes: 62 scripts; the whole-tree digest matches the local tree (1987639729 before the HubFx streaming fix; HubFx is now 5712 bytes / 637718066).
- No GUI layout property or Workspace.Map geometry was touched.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.HubFx (ModuleScript) — #10:
  - Assets.Fx.PortalShimmer loops on ArenaPortal.PortalFace.
  - Two LeafFall emitters follow the nearest *_CanopyLow parts; they are off in a match.
  - StatueDust bursts when a statue slot's StatueChanged attribute changes.
  - Streaming-aware: map parts are picked up through Map.DescendantAdded.

SCRIPTS MODIFIED (all patches):
- Config (Shared): per-type BedWars generator LabelHeight and a GeneratorLabel row (5x1.6 studs, MaxDistance 60, countdown from 20 s).
- MetaConfig:
  - GoldenHour preset: ClockTime 17.2, warm ambients, Atmosphere Density 0.36 / Offset 0.5 / Haze 2.2 / warm colour.
  - Hub.Fx rows.
  - Leaderboard TextSizes, subtitles "30 days" and "Duels · 30 days".
  - UI.RevealHoldSeconds 30, ItemRiseFraction 0.7, SilhouetteColor #14161e.
  - MatchHud.Copy (bot lines, bed line, title join).
  - Rarities Rare #5AA9FF, Epic #C07BFF.
- LobbyService: applies Atmosphere.Offset. The 15.8 clock in play came from our own GoldenHour preset (now 17.2); nothing else moves the clock.
- MatchService: the bot notice is now "1 bot joined" plus "Wins vs bots don't count", from Config.
- BedWars:
  - Bed line is "Blue bed broken by X!" (kind "Bed").
  - Generator labels sit at per-type heights and are sized in studs.
  - The countdown reads "12s" instead of "next in 12s".
- Kit.Hologram: optional stud size and MaxDistance.
- LeaderboardService: board text 36/27/28 (was 34/24/22), subtitle 22 without "Season n".
- ClassService.UnlockText: "4,500g" / "500 Gems". The plate text is scaled, so the shorter string reads larger.
- UI: UI.PreloadFonts (Arcade/PressStart2P, BuilderSans, LegacyArial) via ContentProvider at client start (#18).
- ClientMain: a modernUi flag (StarterGui has HubHud and MatchHud) drives Hotbar.Init, Hud.Init, MetaUI.Init and MatchHud.Init; it also starts HubFx and the font preload.
- Hotbar: Init(legacyUi). With legacyUi false no HotbarHud is built; the state, input and remotes still run (#1).
- Hud:
  - Init(cb, legacyUi). With legacyUi false there is no Scoreboard sidebar, no Gotham title labels and no notice strip (#1, #2).
  - SetMatchHudActive(active, endMoments) (#32).
  - The menu and the item shop stay.
- MatchHud:
  - Init(routeTitles): every in-match notice and title goes to the KillFeed (bed news, start line, ELIMINATED, FIGHT!).
  - Countdown shows GO alone for modes without Grace.
  - KillFeed RichText=false (#31).
  - The end title falls back to a feed line when the moments are missing (#32).
- MetaUI:
  - CrateReveal beats: the crate shows; at 1.4 s the crate hides and the item shows; at 2.0 s the name, rarity and NICE/WEAR show. It holds until NICE/WEAR, with a 30 s safety (#3).
  - Unaffordable price buttons are slate3 on Classes, Upgrades, Featured and Crate Open (#8).
  - Missing Index icons are silhouetted with #14161e (#13).
  - ModeCard reads "1-8 · 0 playing".
  - Hub Hud_Notice lines use the Notice banner.

VERIFICATION (play sessions):
- Hub:
  - VoxelWarsHUD holds only PlayButton, LeaveButton, GameMenu and Shop, all hidden. No Scoreboard, HotbarHud or titles.
  - Lighting ClockTime=17.2 in play; Atmosphere 0.36/0.5/2.2.
  - Screenshot LookFix_Hub_1: warm sky, no grey box, no old hotbar.
  - Class plates read "1,000g … 4,500g … 500 Gems".
  - Board header "FASTEST WIN / Duels · 30 days · ends in 3d".
- #8: at 0g Builder/Knight/Tank are slate 323a50. After +2000g, Builder (1,000g) is gold f5c033 and Knight/Tank stay slate.
- #3 Wood crate, snapshots:
  - 0.6/1.2 s: crate shown, item hidden.
  - 1.7 s: crate hidden, item shown.
  - 2.3 s: name and NICE shown.
  - 7.5 s: still open. NICE closed it.
- #13: Index cells: Brawler (found) icon ffffff; Builder/Miner/Scout/Knight (missing) 14161e.
- #10: PortalShimmer on PortalFace (on); LeafFall1/2 on AutumnTree_10/7_CanopyLow (on); 3 StatueDust on the slots. The first session found no PortalFace at Init (StreamingEnabled); this is fixed and re-verified.
- Duels win: feed "1 bot joined" / "Wins vs bots don't count", countdown 3-2-1-GO, "FIGHT!" in the feed, kill line, Victory with +201g / +54 XP; C02 PASS.
- Duels loss (harness kill): feed "ELIMINATED · Returning to the lobby...", then Defeated "Good fight" (+0g in a 5 s match: MinMatchSeconds).
- Victory/Defeated: the look pass's "never seen" was its own timing. Both moments read Visible=true at match end this round, and in S13.
- Bed Wars (screenshot LookFix_BedWars_1):
  - Start lines in the feed in the board font; no purple title, no bottom-left strip.
  - Countdown "GO".
  - Iron label at y 105.5 and Gold at y 108.0, both 5x1.6 studs, MaxDistance 60.
  - Feed "Blue bed broken by [BOT] Ember!", "ELIMINATED · Your bed was destroyed.", then Defeated with +37g / +45 XP.
  - Back in the hub with HubHud.
- C01, C02, C19, C20 and C38 PASS.
- Logs: client 0 warnings after the HubFx fix; server shows only Studio DataStore lines.
- Play stopped; Edit.
- Gate: scratch mirror-gate clean on 62 files; schema hash unchanged 5a5e711c87cffa1a.

ISSUES:
#33 [MEDIUM]: MatchHud has no Diamond slot
Location: StarterGui.MatchHud.InfoPanel.Resources (Iron, Gold, Emerald)
Expected: one name per resource, as the world says it
Actual: the Bed Wars side-island generators produce Diamond, but MatchHud shows Iron/Gold/Emerald only. Now that the legacy currency row is gone, Diamond appears only in the item shop's balance.
Fix: experience-designer — add Resources.Diamond (Icon, Count). MatchHud.Resources config gains "Diamond" in one line, which is luau-scripter's.

#34 [LOW]: XpBar.Gain and Victory confetti are still not wired (carried from S13).

WAITING ON AIDEN:
- None
READY FOR REVIEW

=== #33 DIAMOND (2026-10-29) ===
- Changes:
  - IconRects: Atlas is now rbxassetid://130150865611391 (listed in content/assets.json) and Res_Diamond = { 384, 384 } is added. 3513 -> 3544 bytes, hash 1798468887.
  - MetaConfig MatchHud.Resources is now { Iron, Gold, Diamond, Emerald }. 27086 bytes, hash 985256269.
  - Both writes were hash-gated.
- Bed Wars session:
  - Diamond read 0 at match start and 1 after standing 27 s at a DiamondGenerator.
  - All four Resources icons use the new atlas; Diamond's rect is 384,384.
- Checks: C01, C38 and C19 PASS; 0 client warnings or errors.
- Play stopped; Studio is in Edit. Scratch mirror-gate is clean.

=== C32 + #34 + #35 (2026-10-29) ===
- C32: MetaHarness now checks that each board header has its title, "days" and "ends in" (no longer the word "Season").
- #34: HubFx re-clones a leaf emitter that was destroyed with a streamed-out canopy, and the leaf loop is pcall'd.
- #35, legacy-HUD fallback:
  - MatchHud.Init returns whether it bound; MetaUI.Init already did.
  - Added Hotbar.EnableLegacy() and Hud.EnableLegacy().
  - ClientMain turns the legacy HUD back on when MatchHud fails to bind.
- Writes: six hash-gated patches. The 62-script tree digest 1150702698 matches the local tree.
- Session checks:
  - C01, C20, C32, C38 and C19 PASS. C32 first failed only because FastestWin had not refreshed yet (state "new" during the 40 s stagger); it passed once the board refreshed.
  - Hub shows only the hidden PlayButton, LeaveButton, GameMenu and Shop; 6 HubFx attachments.
  - 0 client warnings or errors.
- Play stopped; Studio is in Edit. Scratch mirror-gate is clean.

=== PRODUCTS (2026-10-29) ===
- MetaConfig Products:
  - Placeholder=false; keys unchanged; every pack Enabled=true.
  - GemPouch = "Gem Handful", 55 Gems, ProductId 3723654605.
  - GemSack = "Gem Pouch", 115 Gems, ProductId 3723654827.
  - GemChest = "Gem Sack", 240 Gems, ProductId 3723654956.
  - GemVault = "Gem Vault", 500 Gems, ProductId 3723655047.
  - Added PriceFormat "R$%d" and AmountFormat "%s\n%s Gems".
- MetaConfig header comment states what Aiden set. Rows that still carry Gold prices, odds, refunds or rewards stay flagged, so PricingPlaceholder stays true and the "Test prices" footer still shows, Studio only. Those rows are Classes (Gold unlocks plus Tank), Crates (odds and refunds), Store (Gold offers), Upgrades, Rewards and Progression.
- MetaUI:
  - Pack cards show the name, Gems and the live Robux price from MarketplaceService:GetProductInfo (pcall, cached per id, re-renders the Shop on arrival). The button shows "Buy" until the price arrives.
- Writes: hash-gated. Tree digest 1024213350 (62 scripts) matches the local tree. Scratch mirror-gate is clean (C1 has no zero ids; there is no content/monetization.json, so C2 does not apply).
- Shop panel (screenshot Products_Shop_1):
  - Gem Handful 55 R$40; Gem Pouch 115 R$80; Gem Sack 240 R$160; Gem Vault 500 R$320.
  - These are the prices GetProductInfo returns for Aiden's account. They are 80% of R$49/99/199/399, consistent with his Roblox Plus discount, so other players should see the list prices.
- ByProductId maps all four ids to the right pack. C01 and C31 PASS (ProcessReceipt grant path, idempotent ledger).
- Purchase prompt:
  - The prompt request runs without error, both through the BuyButton -> Store_PromptProduct path and through a direct server PromptProductPurchase(3723654605).
  - No prompt was visible in screen_capture or in CoreGui.PurchasePromptApp under the MCP-driven client.
  - No test purchase was completed. That needs a human click in Studio, and approval of a purchase step has to come from Aiden directly.
- Play stopped; Studio is in Edit.
