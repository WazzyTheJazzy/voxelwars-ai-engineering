=== REVIEW REPORT ===
Cycle: voxelwars polish round, Slices 6-7, review of fix round 3 (read-only; never edit, never start a play session, never save)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-ran list_roblox_studios first and the id is unchanged.
Report path: none given. This is structured output only; I wrote no file, as the workflow requires.
Architecture: no line was given. I reviewed against luau-reviewer-s67-close-fix2.md #1 (hub-bot claim) and #2 (t125Match queue judgement), and against the C127 contract in the BotHarness header and in CHECKS.C127.
Task: fix round 3 against mirror 91b1bb2a: the spawnHubBot root claim in BotService (live code), the C127 Hub case in BotHarness, and the t125Match queue judgement in GearHarness.
Scope: FOCUSED, with lifecycle risk because BotService is live code.
- Read in full in Studio: BotService (556 lines).
- Read in Studio as ranges: GearHarness 1160-1340 (all of t125Match), BotHarness 1655-2015 (t127HubSpawns, t127Owner, CHECKS.C127).
- Read as a diff of the after copies, which are byte-identical to Studio (proof under Completeness): every changed line of the 3 Sources, including the BotHarness and GearHarness headers and BotHarness 1514-1654.
- 17 integration points checked (listed under VERIFIED CORRECT), about 1,500 lines in all.
- Out of scope: every script the delta did not touch, which earlier rounds reviewed.
Completeness: the change set is exactly the 3 scripts the scripter named, and they match the reported values.
- Studio bytes/djb2/lines: BotService 17272/914978450/556, BotHarness 64702/669251554/2117, GearHarness 50796/3588414466/1507. --!strict is on line 1 of all three.
- MatchService is untouched at 29521/2822707152.
- The scripter's formatted copies in the scratchpad (s67f3/fmt) have the same bytes, djb2 and line counts, so my local diff against the mirror is the Studio diff.
- An aggregate djb2 over all 127 Studio scripts (sorted "path:djb2") is 349184931. That equals the 91b1bb2a mirror manifest with only these 3 hashes replaced, so no other script changed.
- End state: 127 scripts. No DevPlayLock in Workspace, ServerStorage or ReplicatedStorage. No attributes on ServerStorage.VoxelTest, Workspace, ServerStorage or ReplicatedStorage. No AgentHelpers, no Workspace.VoxelBots.
- Process note for the Game Master: the scripter report I was given ends mid-line ("ISSUES: #1 [LOW, test]: At") and has no READY FOR REVIEW trailer. I could not see or judge that LOW issue. Get the full text from the scripter before filing.
Play session: none. get_studio_state shows Edit only. I started none, so the lock and game-process rules never applied, and I made no check of whether Studio was drawing (there is no Client datamodel).

FOREMAN FINDINGS: none received: gate not run yet this cycle
- I ran StyLua and Selene by hand on the 3 after copies (byte-identical to Studio), with T-Interactive/pipeline/vendor binaries and the voxelwars stylua.toml and selene.toml (std roblox):
  - stylua --check: exit 0. F1 would be clean.
  - selene: 0 errors, 0 warnings, 0 parse errors. L1 and L2 would be clean.
- The delta adds no OnServerEvent, OnServerInvoke or FireServer, no DataStore call, no loadstring, no permission flag, no product or asset id and no schema change. R1-R3, E1-E5, C1-C3 and S0-S3 have nothing new to match.
- The Game Master still has to run the mirror and mirror-gate on this tree. Any finding it raises comes back to me for a judgement.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Server.Services.ReceiptService:74. ReceiptService:12 states that nothing runs on PromptProductPurchaseFinished. PassService's PromptGamePassPurchaseFinished handler (:225, :294) is server-side and re-checks ownership. The delta touches none of these.
- ProcessReceipt count: 1, at ReceiptService:74 (script_grep "ProcessReceipt =").
- PolicyService: unchanged by this delta (PolicyGate, reviewed in earlier rounds). I did not re-read it this round.
- Free text between players: there is no TextBox in the place (Edit inventory: 0).
- Client-supplied amount/reward/position/outcome: none. The delta adds and changes no remote handler. The Hub case's teleports run on the server inside the Studio-only harness, with no client input.

VERIFIED CORRECT:
- Security (live claim, BotService:485-495):
  - The claim never touches a player. The bot comes from BotService.Acquire → newBot → Bot.new (a Lua table, :128-137, :468). Participant.Root(bot) resolves bot.Character, which only Bot.LoadCharacter sets, to a RigTemplate clone parented to Workspace.VoxelBots (Bot:108-124).
  - It is the last joint change on a hub rig's first frame:
    - DressBotLook (CosmeticService:409-422) makes its joints synchronously before the claim: applyLook, then attachHead (WeldConstraint via weldTo :66-71, or attachModel :97-155), then attachCape (Motor6D capeJoint :82-90), then AttachNameTag (no joint).
    - spawnHubBot returns right after the claim. It is the only caller of DressBotLook (grep).
  - Nothing deferred changes the assembly afterwards:
    - CharacterService.stripAvatar (:54-70) defers destroys only for StripClasses (Config:189-196: Accessory, Shirt, Pants, ShirtGraphic, BodyColors, CharacterMesh) and a Head "face" decal.
    - The look pieces include none of these. ServerStorage.Cosmetics has 30 descendants, 0 of them strippable. The filed meshes in Assets.Models (Head_Beanie, Head_PumpkinHat, CapeMesh_Autumn/Red/Knight) are bare MeshParts with 0 descendants. The fallback pieces are Parts.
    - Server task.defer sites (grep): CharacterService:62, InventoryService:209/:455, MatchService:404, MurderMystery:353, Training:580, ArenaDecor:962. None of them reaches a hub rig with a joint.
    - Server DescendantAdded and ChildAdded listeners: CharacterService:60 (the strip above), ArenaDecor:1174 (counts parts), HubWalks:164 (map). None creates a joint.
  - No later service welds to a hub bot:
    - The server's only joint creators are InventoryService:169, BotService:428 (keeper props on hub actors), CosmeticService, ClassService:217, CharacterRig and ClassGear:123.
    - Brains.Hub calls only BotNav.Stop and BotNav.MoveTo. It never touches Inventory and has no task.* call. BotNav's InventoryService use is BridgeStep and BreakTimed, which only match brains call.
    - CharacterService.Spawn (:129-167) fires no MatchEvents, so ClassService, LoadoutService and AnimationCues never see a hub spawn.
  - It is safe when the bot is gone. A failed Spawn or an inactive bot is released and returns before the claim (:478-481). Participant.Root is nil-safe, and SetNetworkOwner sits inside a pcall (anchored or detached root).
  - No yield was added: Participant.Root, pcall and SetNetworkOwner do not yield.
  - Hub bots are on live (MetaConfig:959-975: Enabled true, InStudio false, Count 2). All 3 Looks rows have a cape and 2 have a hat, so the fix covers every live hub spawn.
- GearHarness t125Match (:1175-1331):
  - A botless queue Bed Wars match (match.Source ~= "harness", no bot) has its player judged first (:1189-1213). The failure goes into `fails` as "queue player <diff>".
  - `fails` is declared once before the branch (:1189), and the old declaration after it is gone, so nothing resets the queue failure. marks.Match fails on #fails > 0 (:1310-1311).
  - If the harness start fails after a queue judgement, the function returns ok=false (:1217-1219). No pass is recorded.
  - queueJudged implies `not hasBot`, so the transport is always relabelled "queue player, then harness Bed Wars" (:1220-1222). The close at :1304 (`transport ~= "queue"`) closes the harness match only.
  - A queue match with bots still runs the control on the queue match itself.
  - The scripter's control (a piece removed, so the queue player is missing Gear_Builder_GloveL) shows the branch can fail.
- BotHarness C127 Hub case:
  - It can fail. CHECKS.C127 (:1883-2008) fails on:
    - any hub client-owned frame (the client total includes hub rows, :1931 and :1971);
    - fewer than 4 hub spawns (:1968);
    - a hub row under 45 frames (:1923);
    - a missing near, or near over 20 studs at the first sampled frame (:1938-1951);
    - a run error, the player's root not owned by the player after a run, or a Duels control with 0 client frames.
  - The near ≤ 20 rule is the hub-specific guard against a vacuous pass. Session B on the old BotService showed 20/180 client frames at 13.4-15.3 studs and a failing C127.
  - Released tries cannot pollute the rows. Every row is kept only if its bot id is in botIds (:1859-1864), and botIds holds only kept spawns (:1684). watch also skips a rig that has already left Workspace (:1736). This holds under deferred or immediate signal behaviour.
  - Teardown: every Heartbeat and ChildAdded connection is disconnected after the pcall (:1841-1843). SetHubBotsOverride(nil) and the return home run whether the run errors or not (:1844-1849). The Hub run refuses to start while the player is in a match (:1726-1728).
  - Per-try churn does not leak. InventoryService.departed is weak-keyed (:46). CharacterService clears spawnTokens and deathCause in OnRemoving (:235-237). CharacterService.wired is weak-keyed (:28).
- Data: the delta has no DataStore call and no profile change. SCHEMA_VERSION is 3 per the scripter and untouched.
- Cross-system: the names the harness uses exist with matching signatures: SetHubBotsOverride, HubBots and Folders (BotService:537-553), the HubSpawnPos and BotId attributes (BotService:483, Bot:110), the HubWaypoint tag (BotService:47), and Participant.Root and Character.
- Conventions:
  - --!strict is on line 1 of all 3 scripts.
  - The diff uses task.* only and has no bare wait, spawn or delay.
  - The new constants are Studio-only harness locals in the harness's own style. The live change adds no magic number.
  - The live claim's comment and pcall shape mirror Bot:125-130 and MatchService claimBotRoot.
- Not confirmed:
  1. The scripter's play results. These are the C127 old-code control (20/180 client frames), the fixed runs (0/180 at 13.4 and 6.8 studs; session C 0/900), the C125 queue control and pass, C126, C08/C09/C10 and C19. They were reported and not re-observed by me, because I start no play session.
  2. Hub ownership after spawn on live, with the Hub brain walking. For example, an engine SeatWeld on an unanchored seat would reset the assembly to automatic ownership. This is outside this change. The tickBot re-claim (BotService:271-284, every Bots.TickInterval) bounds it.
  3. The scripter's truncated ISSUES #1 [LOW, test]: unseen, so unjudged.

WAITING ON AIDEN:
- live_publish (carried from close-fix2, not new): both bot-ownership claims are live code, Match.SpawnPlayer and now spawnHubBot. Should they ship ahead of the slice or with it? The gap on live v53 is real but small (cosmetic for hub bots, at most one 0.2 s tick).
- studio_ui (carried): C114, the Polish-off boot, stays NOT RUN until the Theme flip is allowed.

FIX ORDER: n/a

VERDICT: PASS