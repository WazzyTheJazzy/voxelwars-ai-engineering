=== TEST REPORT ===
Cycle: voxelwars v1, play test 3 (hub + bots, one session)
Studio: 1ba306bb-5704-4dfb-87aa-61820d347c2e (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/computer-player-hub.md
Architecture: T-Interactive/games/voxelwars/architecture.md + architecture-hub.md
Task: combined bots (C01-C19) + hub (C20-C38) walkthrough, one session
Walkthrough: ServerStorage.VoxelTest attribute ChecksPassed = 38, ChecksFailed = 0

Level completed: yes

GOAL VERIFICATION:
- Win signal: ServerStorage.VoxelTest ChecksPassed = 38, ChecksFailed = 0
- Observed (Server, after final H("reset") + check C19): "ChecksPassed=38 ChecksFailed=0"; all 38 Check_Cxx attributes true, 0 false (pre-reset read: 37 with C19 not yet re-run; C19 then passed)
- Match: yes
- Game responded: every harness check passed; hub UI panels opened and closed by real clicks
- Pre-session state: fresh (no Check_ attributes before start)
- One play session, started once, never restarted. No Abort condition hit.

MOVEMENT AUDIT: Harness-driven walkthrough; movement was needed only twice.
- character_navigation: WORKS (to SkyWars playerEdge (67.5,104.6,1501.5): player ended (67.5,105.64,1501.98); to Map.ShopStall.PromptAnchor: prompt distance 5.9 studs)
- user_keyboard_input: not used (walkthrough needs no keys)
- Mode used: NAV-ONLY. AgentControl fallbacks: None. AgentHelpers: not installed, not used (pre-flight: absent, as instructed).

ROUTE TAKEN: bots steps 1-16 in order, then hub steps 18-36a, then reset/C19 and the proof. About 75 tool rounds of 90, no time-box hit.
Deviation (ordering only): bots step 17 (reset + C19) was run at the hub walkthrough's step 36 position, so no reset cleared the log before hub checks. C18 read first. C19 passed there.

CHECKS (pass + evidence verbatim):
C01 pass: HarnessCall=true templateReady=true players=1 activeBots=0
C02 pass: ok attacks=1 melee hits dealt 18=1
C03 pass: deaths=1 winners=1 winCounted=false wins 0->0 kills 0->0
C04 pass: hits=6 deaths=1 winners=1 botKills=1
C05 pass: player void deaths by @1=1 (my first read, taken about 0.5 s before the death landed, said 0; the re-read passed. The death was 15.0 s after the attack command, inside the 20 s window.)
C06 pass: @3 void-killed @2
C07 pass: chestsOpened=1 slots=3 armor=0.4 promptEnabled=false
C08 pass: bed breaks rejected los=1 bedAlive=true
C09 pass: wool breaks ok=2 bedDestroyed=1 bedAlive=false bedsBroken=1
C10 pass: wool buys=3 places=34 bedsDestroyed=1 (seed 7, first attempt, no retry)
C11 pass: player void deaths=1 deaths without killer=1 winners=1
C12 pass: snow breaks=3 player void deaths=1 winners=1
C13 pass: @3 gold pickups=1
C14 pass: @2 ok shots=1 @1 killed by @2=1 headline=The murderer has been stopped! winCounted[player]=false
C15 pass: player killed by @1=1 @2 killed by @1=1 winners=1 headline=The murderer killed everyone!
C16 pass: queue Duels match with 1 bot=3 snapshot Bots=1 seen=true (client remote Queue_Request fired early, before hub steps)
C17 pass: passed=9 failed=0
C18 pass: players=1 botPlayers=0 leaderstatsOnBots=0 skippedBotFires=188 [Bots] log lines=0
C19 pass: activeBots=0 workspaceBots=0 serverStorage=[RigTemplate] harnessArenasLeft=0
C20 pass: loaded=true class=Brawler gold=0 gems=0 lv=1 goal="Play your first match" leaderstats=true matchGoldAttr=nil
C21 pass: migrate cases failed=[] of 5
C22 pass: 9 cases, failed:
C23 pass: reward gold=201 computed=201 hubGoldRise=201 botGoldRise=51/51 banked 1->0 foreignOps=0 botProfiles=0
C24 pass: StartBlocks=1 StartIron=1 HubGold delta=-1100 upgradeOps=2
C25 pass: Builder=true HubGold delta=-1000 class=Builder Forager=nil levelErrors=1 Wool=24 WoodSword=1 Iron=4
C26 pass: inventory=[GoldenApplex3,IronSwordx1] MaxHealth=100 WalkSpeed=16
C27 pass: rolls=5 HubGold delta=-1210 (refunds 40) pity=5 expect 5 badRows=0 notOwned=0 Badge_Crates=2
C28 pass: 20000 rolls per crate within 1.0pp; pity wood=Epic gem=Legendary; failed:
C29 pass: sequence=[Error:policy,Roll] Gems delta=-100 (refund 0)
C30 pass: Cos_Cape=Cape_Red Cos_Title=Title_Rookie capePart=true title="Rookie" lockerOps=2
C31 pass: first=PurchaseGranted second=PurchaseGranted Gems +100 ledger=true
C32 pass: BoardGuis=3 statues=3 states=[FastestWin=nodatastore,TopKills=nodatastore,BestStreak=nodatastore] [Leaderboard] lines=0 failed=[]
C33 pass: IndexClaimed.Head=1 Gems delta=10 unseen Head ids=0 Badge_Index=7
C34 pass: map parts=923 spawn dot=1.00 failed=[]
C35 pass: present=true profileOps=1 (non-remote reasons 0; valid-id calls may act) server errors=0 (the one op is my valid-id Class_Equip("Brawler", junk) in the fuzz; every junk-only call produced none)
C36 pass: 7 merge/lock/receipt/season cases, failed=[]
C37 pass: hubIdle=2 moved>=4:2 [BOT] names=2 inMatch=0 players=1 duelsStart=true active=3
C38 pass: arena types sampled=4 grassWithoutOneTopFace=0 untintedWool=0 hubTextured=406 bad=0 grassTopTexture=true missingLines=0 colorMapUnreadable=20 failed=[]

CLIENT / UI EVIDENCE:
- Client Heartbeat 25/s at start; every client remote step ran early enough that none dropped. No "queue exhausted" message.
- Shop: walked to Workspace.Map.ShopStall.PromptAnchor (5.9 studs), StationPrompt InputHoldBegin/End; HubPanels.ShopPanel visible = true. Clicked TitleBar.CloseButton with user_mouse_input (path LocalPlayer.PlayerGui.HubPanels.ShopPanel.TitleBar.CloseButton); ShopPanel.Visible = false.
- Clicked HubHud.PlayButton; HubPanels.ModePicker.Visible = true; clicked its TitleBar.CloseButton; false.
- No Robux/shop BuyButton was clicked and no purchase prompt appeared (never confirmed).
- Fuzz: 10 remotes (Upgrade_Buy, Class_Unlock, Class_Equip, Crate_Open, Store_Buy, Store_PromptProduct, Locker_Equip, Index_Claim, Index_MarkSeen, Profile_Ready) x 6 junk values, one and two args each, plus 3 valid-id/junk-extra calls; 123 calls. Gold stayed 16891, no server errors, player present. Spending remotes (Upgrade_Buy, Crate_Open, Store_*) got no valid-id call, to avoid spending or prompting a purchase.
- screen_capture (1 attempt, no timeout): rendered the hub from spawn (0,215,75): wallet 16,891g and 1,010 gems, Classes/Locker/Upgrades/Index buttons with badges, Shop and Crates buttons, purple portal, boards, lamps, PLAY button, class bar "Builder". Not white, nothing missing.

DEATHS: expected only (player died in Duels step 3, Sky Wars step 4, TNT Run, Spleef, Murder Mystery knife path, all documented as expected). No FALL or UNKNOWN deaths.

WHAT WORKED: all 38 checks on the first attempt, no seed=11 retries; harness bridge; bot and hub-bot isolation; profile fallback in memory.

Issues Found:
- None
(Observations, not issues: C38 evidence lists colorMapUnreadable=20; C38 still passes. C05 needs the death inside its window, so read it after the full 20 s or re-read.)

Console: only the expected Studio-API warnings (DataStoreService StudioAccessToApisNotAllowed for GetSortedAsync on VW_Studio_TopKills/BestStreak/FastestDuels_S10 and UpdateAsync on VoxelWarsStats_Studio_v1; "[Stats] load 45671162 try 1-3 failed: 403"). No [Bots], [Match] or [Voxel] errors; the "[VoxelWars] Server ready with 6 modes" line was present.
Screenshots: 1 taken, 0 timed out
WAITING ON AIDEN:
- None
AgentHelpers still installed: no (never installed this run, per instruction)

PLAY SESSION STOPPED: yes (start_stop_play is_start false; get_studio_state = Edit only)
