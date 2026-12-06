=== REVIEW REPORT ===
Cycle: voxelwars polish round, Slices 6-7, delta review after the review fix round and the REVISION 2 wiring
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: none given. The workflow returns this report as structured output, so no file was written.
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md and architecture-gear.md (REVISION 2 at the top of each); architecture.md and architecture-hub.md for kill credit and rewards
Task: delta eea6f622..2dd3c0b6 (13 mirror files). Lens: Murder Mystery secrecy and kill accounting (Mode.HideKiller, HeldKills, Kills, kill notices, Kill_Flex, XP and stats on a kill, BotHarness t126Kill, real-checks ISSUES #3)
Scope: FOCUSED (lens) — 9 scripts read in full (2,998 lines: MatchService 983, MurderMystery 472, CombatService 426, Participant 291, CharacterService 256, AnimationCues 216, Brains/MurderMystery 207, BotHarness C126 hunk 1284-1503 plus its gating, MatchEvents 57); targeted reads of StatsService 60-139, 355-414 and 700-1189, RewardService 55-100 and 150-253, AudioEvents 40-165, Bot.luau 85-135, Main.server 95-135 and 188-213, LobbyService 425-450, HubStatusService 90-130, MetaHarness 2335-2370; 14 integration points checked. Out of scope (other lenses): ArenaDecor, MetaConfig, ClassGear, IconRects, AnimationDataCard, ArenaHarness, GearHarness, CutsceneProbe. I read AnimationPlayer and MetaUI only where they touch cues.
Completeness: GAP: BotHarness lines 1-95, 105-1280 and 1504-1577 are unread. They are unchanged test code outside this lens; the hunk, assertStudio (100-102) and Init to the last line (1580-1607) are read. StatsService was read only along the Add, Apply and save path. Every other in-scope script was read to its last line.
Play session: running per get_studio_state (Mode Play, DataModels Client and Server, focus Client, player Partydude896 present). I did not start it. Edit was not available, so script_read of ServerScriptService failed ("Script not found"). Server lines are therefore cited from the mirror at 2dd3c0b6: manifest at 2026-11-09T03:04:00.934Z, complete 127/127, and the src-mirror working tree is clean. One cross-check against the running client: MetaUI 579-588 equals the mirror. Game Master: the task said Studio was in Edit; it is now in a play session.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-s67-r2.json: blocking 0, 127 files, no findings.
- Bug #21 (remote-audit misses Net.Get("X").OnServerEvent), checked by hand: no added line in the 13-file delta contains OnServerEvent, OnServerInvoke, FireServer, InvokeServer, Net.Get, RemoteEvent/RemoteFunction, ProcessReceipt, PurchaseFinished, TextBox, loadstring, SetAsync or UpdateAsync. The delta adds no remote surface.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: only in ProcessReceipt (ReceiptService:74 → StatsService.CommitReceipt). The delta touches neither.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74. The client has no PurchaseFinished handler. PassService:294 is the server's game-pass re-check.
- PolicyService: gated by PolicyGate.CanBuyRandomItem (CrateService:125, PassService:80/179). Unchanged by this delta.
- Free text between players: no TextBox in any of the 127 Sources.
- Client-supplied amount/reward/position/outcome: none. No handler was added or changed. Kill credit is server-side (CombatService.lastHits 48, GetKiller 135-142).

VERIFIED CORRECT:
- Security (the reviewer's arenas #2, as the scripter applied it):
  - AddKill holds the lifetime Kill when Mode.HideKiller (MatchService:470-474). Only Murder Mystery sets the flag (MurderMystery:56; it is the only HideKiller hit in the mirror).
  - Every other mode still calls OnStat at once (473). The C126 control reads Bed Wars "Kills 1->2->2".
  - The edits match the arenas review's four blocks word for word (PlayerState 74, newPlayerState 163, AddKill 445-476, End 493-499).
- Murder Mystery: what another client can observe at a kill (checked channel by channel):
  - leaderstats: Wins and Kills are written only through StatsService.Add → Apply → changed → setAttributes (StatsService 1042-1047, 1014-1039, 779-788, 755-763). No Apply or Add caller is driven by a kill: the callers are ClassService, CosmeticService, CrateService, IndexService, RewardService at End, StoreService and UpgradeService. A held kill therefore writes nothing during the round.
  - Player attributes (HubGold, Gems, AccountXp, Level) change only on changed(), so the same reasoning applies.
  - Kill feed and notices: MM.OnDeath posts no kill line (359-375). Its notices name no killer ("The Detective has been killed!" at 371, the bow-drop line at 305). The victim's role line goes only to the victim (Title, MatchService:398-404). The default KillLine path (866-867) is not used by MM.
  - Hit sound: Combat_Hit sends the attacker only to the attacker (AudioEvents:71-83). Shots are not MELEE, so they send no hit event. broken.AttackerToAll is a Studio-only switch (_Break asserts IsStudio, 155-158).
  - Kill_Flex: AnimationCues.onDeath returns early under HideKiller (166-174). Death is the only cue site, and the payload carries match (MatchService:861).
  - Other cues: HitFlinch and Death sit on the victim. The dance and slump cues come only at MatchEnded.
  - XP and gold pop, Season Kills: RewardService pays only from OnMatchEnded at End (177-184, 231-253). The result goes to the player alone (StatsService.Result 1109-1115).
  - Badges: there is no BadgeService in the place.
  - Scoreboard: Kills goes only to the murderer's own client (MM 466-468; MatchService 954-969 fires per player).
  - Lobby scoreboard: self only (LobbyService 431-446).
  - Saves: no save is echoed to any client. The only OnSaved listener is LeaderboardService (465), which builds the seasonal boards from Season.Kills, and that field moves only at End.
  - Bots: bot brains act only on a visible held Knife and line of sight (Brains/MurderMystery 61-80, 163-189), so a bot's behaviour reveals nothing a player could not see.
  - C126's proof drives CombatService.Damage directly. It covers leaderstats, Player and character attributes and Notices, but not the Attack path (the Swing cue, Combat_Hit). I checked those by reading the code, above.
- Kill accounting (HeldKills):
  - Granted once: End returns early when the match is Ended or Closed (487-489), sets State before the grant loop (490), and zeroes HeldKills (498). AddKill cannot run after End: HandleDeath returns before OnDeath unless the match is Playing (858-860), and MM's deferred friendly-fire Kill (353-355) hits that guard.
  - No crash: every PlayerState comes from newPlayerState (700), so HeldKills is always a number. The only hand-built PlayerState (MetaHarness:2350) feeds RewardService, never End.
  - The amount is valid: StatsService validOp accepts any finite Add on Kills (70, 386).
  - The grant loop cannot stall End: MatchEvents and the change listeners run in a pcall (MatchEvents 49-54, StatsService 782-787). OnStat("Wins") in End already used the same path.
  - Killer leaves to the lobby: PlayerStates keeps his state (LeaveMatch 785-822), and End credits him while he is present.
  - Killer leaves the game: End sends OnStat to an instance with no session. Apply returns false (1015-1018); there is no error and no double count.
    - The murderer quitting ends the round in the same PlayerRemoving dispatch (OnLeave → CheckWin → innocentsWin). His held kills then land only if MatchService's handler runs before StatsService's (1144-1151). Either order gives a single, valid result.
    - This is the forfeit the arenas review accepted. It matches RewardService, which has only ever paid Season Kills, XP and gold at End to a present player.
  - Shutdown and Close without End: a server shutdown mid-round forfeits that round's held kills, as it already forfeits the Win and the Season Kills (StatsService BindToClose 1172-1181 clears every session first).
    - Close without End happens only on a failed Build (725: no kills yet) and a timeout that throws (899: MM.OnTimeout is innocentsWin → End). The harness stop is Studio only.
  - Rejoin: the new Player instance is a new key. The old instance's holds go to a session that no longer exists and are dropped, so nothing is credited twice.
  - Other modes are unaffected: HeldKills stays 0 and End's loop grants nothing.
  - AddKill's `and ps` fallback (470) grants live only for a killer with no state in this match, who holds no role in it, so it reveals nothing.
- Live with Polish off:
  - MatchService is not Polish-gated, so the change ships on the next publish. It is safe: no new remote, no new attribute, and nothing replicates (HeldKills is a server table field). Schema version 3 is unchanged (schema-guard 0; HeldKills is never saved).
  - What players will see: in Murder Mystery the Kills leaderstat rises at round end instead of at each kill. A player who quits the game mid-round forfeits that round's lifetime Kills.
- Harness:
  - t126Kill is Studio-only. Main requires BotHarness only under Config.IsStudio (190-200). Init calls assertStudio (1581). The command runs only through ServerStorage.VoxelTest.HarnessCall, a BindableFunction (1599-1602) that does not replicate and has no client path.
  - ForcedRoles reach a match only in Studio (MatchService:709-713).
  - Config.Bots.KillsOnBotsCount and match.Notice are restored after the pcall on every path (1411-1412).
- Cross-system:
  - MatchService.OnStat = StatsService.Add (Main:122). The LEADERSTATS list is { Wins, Kills } (StatsService:62).
  - Card clips never enter ANIM.Clips (AnimationPlayer 222-269 keys them by name, and Config.luau is not in the delta). The AnimCue index decoding that AnimationCues and C126's t126IsFlex use is unchanged.
- Conventions: the four MatchService edits keep --!strict, are typed (PlayerState.HeldKills: number), add no magic numbers, and pass StyLua and Selene (gate 0).
- Judgement on scripter real-checks ISSUES #3 (a bot hit to 0 health in its first frames never dies): a real engine edge, not one a player can reach today. Keep it LOW.
  - The stuck state needs a lethal hit inside the bot's first simulated frames after a spawn.
  - Melee is never lethal on a fresh spawn: the best weapon does 35 (Items:78) against 100 HP (Training tiers, Config 557-560; FistDamage note, Config 52).
  - The only one-hit sources are Murder Mystery's knife and Gun.
    - The knife does 1000 (Config 934) and is given 10 s after the start (Config 928; MM 201-212).
    - The Gun does 1000 or 100 (Config 935/431). It exists only as the Detective Bow (Items 144-149), given in MM only (MM 184-190, 256-261).
  - MM has no respawn. Its bots spawn once, synchronously, at Start (MatchService 737-744), while a player's own LoadCharacter still yields (CharacterService 146). Any shot then needs a client round trip.
  - The void kill (CharacterService 192-197, 240-253) never meets a fresh spawn.
  - Why it should still be fixed:
    - A stuck bot cannot die afterwards at all. Participant.Humanoid returns nil at Health <= 0 (Participant 76-84), so later Damage returns early (CombatService 110-113) and the void check skips it (CharacterService 247). The match could then end only on its timer.
    - The scripter's candidate in CombatService.Damage would miss CharacterService.Kill (Health = 0: void and MM friendly fire).
    - When it is fixed, put the guard where every path meets: CharacterService.setupCharacter's death route (91-122). For example, a HealthChanged hook that calls the existing guarded onDeath, or the proven ChangeState(Dead) for bots, then repro on a Bed Wars respawn.
  - It becomes reachable if a respawn mode gets a one-hit weapon or an explosive, or a mode spawns bots mid-round within reach of a bow.
- Not confirmed:
  - Studio Sources were not re-hashed: Edit was unavailable during the running play session. C126's in-play proof is the scripter's (real-checks: secret "Kills 2->2->3 changed=[] named=0 notices=0 flex=false"). I did not re-run it.
  - The two-real-player player-list check from arenas #2 is still unrun. Playtest step: two players in a local server; the murderer kills one; the Kills column stays still until the end screen.
  - T30 (buglist:89) is open and unchanged by this delta. The Swing cue fires for the murderer's attack results only. CueResults.Attack (Config 373) excludes "rule", which is every non-murderer's result (MM CanDamage 332-334).
    - At a kill it adds nothing beyond the visible knife, which any client or exploit can see.
    - A fist swing without the knife still cues the murderer alone, so a murderer who swings before the knife outs himself.
    - Game Master's call, as filed.
  - Design question for the architect (not a defect in this delta): MM friendly fire credits the shooter with a Kill (OnDeath 361-362 → AddKill). He gets a lifetime Kill, KillGold, KillXp and a Season Kill for shooting an innocent. This predates the delta; architecture.md:584 states only that he dies.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS