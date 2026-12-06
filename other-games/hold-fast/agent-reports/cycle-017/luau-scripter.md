=== SCRIPTER REPORT ===
Cycle: 17
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117; Team Create; also the Private stage, currently v196)
Report path: gamemaster/reports/cycle-017/luau-scripter.md
Architecture: gamemaster/architecture.md (21,543 lines, f880d43; changelog "## Cycle 17 (M5c Steal, TYPE B)" line 1382, "Steal rules [M5c]" line 4760, Script Modifications "Cycle 17" lines 6916-9142, Build Order "M5c Steal (cycle 17)" line 17158, step 2 lines 17292-17364)
Mode: E cross-cutting (TYPE B slice M5c1 Steal plus the bug #55 client fix; 2 new modules, 10 changed scripts; dark on live servers)
Task: Build Order step 2 — apply Script Modifications "Cycle 17" in its order (Balance → Content → StealRules → ShipRegistry → BoardingService → PlayerData → CargoService → BankService → HullService → StealService → Main → HudController) against mirror 16a (e5d5ed2), verified with S1, S2, compile and headroom, format, greps and lengths.

Method:
- Precondition: Studio was proved equal to mirror 16a before any write: 45/45 scripts by path, class, bytes and djb2 (`PARITY equal=45`), 11 remotes, no AgentHelpers, no StealRules/StealService.
- Build: a Node splice script (scratch `build.mjs`) took mirror 16a and applied every Script Modifications hunk, each anchor asserted to occur exactly once. Every code block was lifted from architecture.md by its fence line number (no retyping). The task's anchor notes were honoured: HudController's `_cargo` edit used the two-line anchor `treasureRowDone = false,` + blank + `carrying = function(): boolean`; CargoService E9 used onDrop's own two-line anchor (`dropRay(root.Position, parts.character)` + the `local ship` line); letGoInClear sits directly above clear's header comment (after E13 and E13b, so all three sit between hasAny and clear).
- Format and check: StyLua 2.5.2 (gamemaster/stylua.toml) formatted the 12 files; selene 0.29.0 (gamemaster/selene.toml) and a full Foreman mirror-gate ran on a scratch copy of the whole 47-script tree (mirror 16a + the 12 files). The repo was never touched (the scratch gate wrote its last-gate.json under the scratch dir; `git status` is clean).
- Write: each script was written with one execute_luau (Edit) assignment of `.Source` (new modules: one `Instance.new("ModuleScript")`, Source, then Parent). Pieces were staged in the plugin VM (`_G.__c17`, cleared afterwards; nothing saved in the place), each piece proved on arrival by length and FNV-1a. For the 10 changed scripts the chunk first checked the live Source still equalled mirror 16a (length + djb2), applied the staged unified-diff hunks by position (each old text found exactly once), then required length + FNV-1a + djb2 of the result to equal the local StyLua file and `loadstring` to compile it, and only then assigned `.Source` once. HudController's chunk also refused to write unless the result compiled with 30 padding locals (+30 headroom). CargoService (17 hunks, 3 staging calls) and BankService (8 hunks) are whole-Source rewrites in that sense: one assignment of the full built Source, as the spec asks.
- Prove: every write returned `WROTE … len fnv djb2 lines first=--!strict` equal to the local file; a whole-place parity read afterwards matches the scratch gated tree 47/47.

SCRIPTS CREATED:
- ServerScriptService.Services.StealRules (ModuleScript, 217 lines; 6339 bytes; FNV-1a 3596943744, djb2 1190347864) — the pure steal and combat rules: tierOf, payoutPercent, salvageOf, thiefPayout, isStolen, bankSplit, isProtected, shipOpen, grabRefusal, holdOk, hitAllowed; exported types GrabFacts, HitFacts, ShipFacts, BankItem, Salvage, BankSplit. Requires nothing. Verbatim block 6999, StyLua-reformatted (thiefPayout and bankSplit signatures and the stolenPayout call wrapped).
- ServerScriptService.Services.StealService (ModuleScript, 847 lines; 29211 bytes; FNV-1a 802438437, djb2 1271984309) — the steal layer: runtime StealPrompt on RackBase.StealPoint (OpenSea only, present only while the ship can be robbed), server-side hold timing, grab checks (grabRefusal), shield (keyed by owner) and Protected (server memory only), pair lock, the PvP decider handed to HullService, the landed-hit and r3 Heartbeat let-go, StealService.clear, and the Studio-only dev() ops. Verbatim block 8111, StyLua-reformatted (grabFacts signature, holdOk field, entry literal, the BankZone corner `if`, the spot line, and the warn call wrapped).

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 719 -> 752 lines; 35194 -> 37834 bytes; FNV-1a 3280527344, djb2 2110611970) — header line 9; `RemoteCooldowns.StealPrompt = 1.6`; the `Steal` and `NewPlayer` tables after `Party`; the 7 Dev rival rows after `StudioServerMode`. `Server.OpenSeaEnabled = false` unchanged. [surgical, 3 diff hunks for the 4 spec edits]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 814 -> 823 lines; 28174 -> 28848 bytes; FNV-1a 3113690874, djb2 46280806) — header line 19; Messages 37-43 (Raided, ChestBack, ChestFloating, Salvage, GrabbedChest, ChestSlipped, ProtectionOver) after PartyHarborFull, with their comment. [surgical, 2 hunks]
- ServerScriptService.Services.ShipRegistry (ModuleScript, 788 -> 910 lines; 27390 -> 31912 bytes; FNV-1a 2624706597, djb2 216684619) — header (the "not built yet" line replaced); RIVAL_NAME_PREFIX, RIVAL_PLATE_TEXT, LOOT_FOLDER_NAME, DEFAULT_COLLISION_GROUP; `_rivalShips`; release's guard gains the `_rivalShips` term and release clears it after `_aiShips`; releasePart, inSafeZoneGrown, devSpawnRival and devDespawnRival after inSafeZone. spawnFor, spawnAi, adoptPart, sinkDespawn, despawn, getShipById, getOwner, inSafeZone, devState, countPlayerShips and goLive are byte-identical. [surgical, 6 hunks]
- ServerScriptService.Services.BoardingService (ModuleScript, 744 -> 758 lines; 26904 -> 27479 bytes; FNV-1a 3202714813, djb2 4253042577) — BoardingService.standingOn after isAboard. isAboard, countAboard and standingAboard byte-identical. [surgical, 1 hunk]
- ServerScriptService.Services.PlayerData (ModuleScript, 1739 -> 1752 lines; 57083 -> 57582 bytes; FNV-1a 3647213626, djb2 119306000) — SEED_STATS_FIELDS with the three v2 steal stats; economyChanged also compares stats.protectedVoyagesLeft (and its header names it); devSession reports protectedVoyagesLeft, robberies and timesRobbed. load, update, canWrite, get, mergeSeed and release byte-identical. [surgical, 3 hunks]
- ServerScriptService.Services.CargoService (ModuleScript, 1137 -> 1620 lines; 37365 -> 55380 bytes; FNV-1a 76204452, djb2 4083687126) — E1-E14 and E13b in spec order: header; StealRules require and FULL_PERCENT; CargoItem stolen fields and personal; _synthCarried/_synthShip; publishCargo counts a stolen chest at the thief's payout; newItem initialisers; stampStolen, letGoTarget and releaseStolen after dropRay; onCarrierDown's stolen branch; onDrop's stolen let-go; onShipDespawning's rival let-go; placeOnRack(ownerUserId, …, personal) with stowGift/stowChart passing true and devGive false; stealableItem, canGrab, grabFromRack, letGoFromShip, letGoUnanswerable, letGoInClear and clear's three stolen branches; devRivalRack, devSynthGrab, devSynthLetGo, devSynthTake and devStealState after devState. onPickup, stowSlot, onStowPrompt, stowInto, floatItem, placeOnDeath, takeForBank, hasAny, bindShip, onShipPreparing, init (and 17 other functions checked) are byte-identical to mirror 16a. [rewrite: one whole-Source assignment, 17 hunks staged in 3 calls]
- ServerScriptService.Services.BankService (ModuleScript, 504 -> 578 lines; 18395 -> 21501 bytes; FNV-1a 69777938, djb2 3222490212) — header; StealRules require; OPEN_SEA_MODE; credit(player, split, openSea) returning (committed, protectionEnded); isBusy, salvage and endProtection after spend; onBankPrompt's split, credit call, salvage loop after takeForBank, and the ProtectionOver delay. spend, grantGift, grantChart, popLid, lidBeat, bindShip, devState, devPopLid, init and onShipDespawning byte-identical. [rewrite: one whole-Source assignment, 8 hunks]
- ServerScriptService.Services.HullService (ModuleScript, 740 -> 761 lines; 23928 -> 25221 bytes; FNV-1a 3406817400, djb2 1432323956) — header; OPEN_SEA_MODE; `_pvpDecider`; applyHit's rule comment; the new OpenSea-only first branch (decider or no hit) before the unchanged `elseif shooter ~= nil`; setPvpDecider after onSunk. onSunk, onHit, clear, init and bindShip byte-identical. [surgical, 6 hunks]
- ServerScriptService.Main (Script, 626 -> 653 lines; 27765 -> 28974 bytes; FNV-1a 236713190, djb2 2880148650) — header; StealService require after ChartService; `StealService.init()` after `ChartService.init()`; leave comment line and `safeCall("StealService.clear", …)` right after CargoService.clear; the DevHooks steal ops before `elseif op == "Mode"`. REQUIRED_REMOTES unchanged. [surgical, 5 hunks]
- StarterGui.ShipHud.HudController (LocalScript, 2022 -> 2111 lines; 72558 -> 76174 bytes; FNV-1a 3714044658, djb2 336758148) — header; CARGO's NotOwnShipAttribute and the four prompt names; CargoHud's exclusive, exclusiveBusy, inExclusiveGroup, refreshExclusive; `_cargo`'s `exclusive = nil, exclusiveBusy = false` (two-line anchor); filtered tracks NotOwnShip; promptAllows' NotOwnShip and exclusive rules; inExclusiveGroup and refreshExclusive after promptAllows; onHeartbeat calls refreshExclusive after refreshInSparring. 0 new top-level locals. [surgical, 7 hunks]
- Layout decisions (no content change):
  - StyLua (formatter of record) reformatted only the spots listed under the two new modules plus credit's and grabFromRack's signatures, setPvpDecider's signature, devGive's `return if … then "given" else "refused"`, and HudController's inExclusiveGroup or-chain (see ISSUES #1).
  - Spec header lines given as one over-100-column line were wrapped at word boundaries into 2-3 comment lines with the same words: ShipRegistry, BankService, HullService, Main and HudController headers; CargoService clear's added sentence; Main's leave comment sentence (own line); PlayerData economyChanged's header (the added words, then the old tail on a new line).
  - placeOnRack's header comment ("update the header comment to name the flag") now reads: "… (the gift, [cycle 12] the chart chest and the dev chest; [cycle 17] a Studio rival's rack, under its owner key): no pickupPos, no profile write, and a carry in progress is never touched. [cycle 17] personal marks the gift and chart chests, which are never stealable."

REMOTES:
- No remote added or changed (still 11 RemoteEvents; `remotes=11`).
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number, arg: number?) fired by ServerScriptService.Services.StealService (GrabbedChest, Raided, ProtectionOver), ServerScriptService.Services.CargoService (ChestBack, ChestFloating, ChestSlipped) and ServerScriptService.Services.BankService (Salvage with the amount, ProtectionOver) with the new rows 37-43, handled by StarterGui.ShipHud.HudController (toast; `#Content.Messages` range check grows with the table). Only on an open-sea server or from the Studio DevHooks.
- Cargo_Drop (RemoteEvent, client->server, payload: none) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.CargoService — handler order unchanged (rate limit, carry, character guard); the new stolen branch comes after the server's own drop ray.
- The StealPrompt is a runtime ProximityPrompt, not a remote: its Triggered handler (StealService.onGrab) calls `RateLimiter.allow(thief, "StealPrompt")` first (Balance.RemoteCooldowns.StealPrompt 1.6), then every grabRefusal check, silently. Its PromptButtonHoldBegan/Ended only record server-clock times.

INTERFACE CONTRACT:
- Attributes:
  - NotOwnShip (boolean true) and WhenEmptyHanded (boolean true) set by ServerScriptService.Services.StealService (makePrompt, runtime StealPrompt only, OpenSea only), read by StarterGui.ShipHud.HudController (filtered, promptAllows). No Harbor prompt carries NotOwnShip.
  - CargoValue (number, existing; writer CargoService.publishCargo) now counts a stolen chest at StealRules.thiefPayout; read by HudController and StealService's dev read.
  - ServerMode (string, existing; writer Main) read by HudController.refreshExclusive (the bug #55 rule runs only when it is "OpenSea").
  - No ship, player or Dev attribute is added. Shield, Protected, the stolen fields, personal, robberies and timesRobbed never reach an attribute (SetAttribute scan: 0).
- Config keys:
  - Balance.Steal = {GrabHoldSeconds 2, HoldFraction 0.8, HoldGraceSeconds 1.5, PromptMaxDistance 6, ServerSlackStuds 2, StealPointOffset (0, 0.5, 4), RayOvershootStuds 1, RayLiftStuds 1.5, ShieldSeconds 300, RepeatVictimLockSeconds 900, SafeZoneMarginStuds 40, SalvagePercent 25, LevelGapThreshold 2, LowTargetPayoutPercent 25, ProtectionToastDelaySeconds 4, CheckHz 4}
  - Balance.NewPlayer.ProtectedVoyages = 3 (StealService asserts it equals PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft)
  - Balance.RemoteCooldowns.StealPrompt = 1.6
  - Balance.Dev.RivalKeyBase = -1000, RivalAbeamStuds = 40, RivalHoldOffset = CFrame(4, 5, -13), RivalMaxTier = 5, RivalRackTypes = {"Captain", "Gilded"}, RivalClearanceSize = (20, 12, 64), RivalClearanceOffset = CFrame(0, 4, 0)
  - Content.Messages[37..43] = Raided, ChestBack, ChestFloating, Salvage, GrabbedChest, ChestSlipped, ProtectionOver
  - Balance.Server.OpenSeaEnabled = false (unchanged)
- Module API: StealRules (above); StealService.init, clear, dev; ShipRegistry.releasePart, inSafeZoneGrown, devSpawnRival, devDespawnRival; BoardingService.standingOn; CargoService.stealableItem, canGrab, grabFromRack, letGoFromShip, letGoUnanswerable, devRivalRack, devSynthGrab, devSynthLetGo, devSynthTake, devStealState; BankService.isBusy, salvage, endProtection; HullService.setPvpDecider.
- Authority: the server owns the grab (reach, standing, ray, hold timing on its own os.clock, every refusal), which chest moves (top non-personal slot), the payout percent, the shield and pair lock, Protected, every let-go placement (releaseStolen only), the bank split, salvage and protection writes (BankService through PlayerData.update), and the PvP hit verdict. The client sends nothing new; the HUD filters are cosmetic. The character position remains client-reported, as for every M4 carry (Risk Areas, cycle 17).

INSTANCES CREATED:
- ServerScriptService.Services.StealRules (ModuleScript) — listed under SCRIPTS CREATED.
- ServerScriptService.Services.StealService (ModuleScript) — listed under SCRIPTS CREATED.
- No non-script instance, part, tag, attribute, remote or Dev attribute was created. The StealPoint attachment and the StealPrompt are created only at run time on an open-sea server.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each write returned its own read-back, equal to the local StyLua file by bytes, FNV-1a and djb2, with `first=--!strict`:
    ```
    Balance: WROTE ReplicatedStorage.Shared.Config.Balance len=37834 fnv=3280527344 djb2=2110611970 lines=752 first=--!strict
    Content: WROTE ReplicatedStorage.Shared.Config.Content len=28848 fnv=3113690874 djb2=46280806 lines=823 first=--!strict
    StealRules: WROTE ServerScriptService.Services.StealRules len=6339 fnv=3596943744 djb2=1190347864 lines=217 first=--!strict
    ShipRegistry: WROTE ServerScriptService.Services.ShipRegistry len=31912 fnv=2624706597 djb2=216684619 lines=910 first=--!strict
    BoardingService: WROTE ServerScriptService.Services.BoardingService len=27479 fnv=3202714813 djb2=4253042577 lines=758 first=--!strict
    PlayerData: WROTE ServerScriptService.Services.PlayerData len=57582 fnv=3647213626 djb2=119306000 lines=1752 first=--!strict
    CargoService: WROTE ServerScriptService.Services.CargoService len=55380 fnv=76204452 djb2=4083687126 lines=1620 first=--!strict
    BankService: WROTE ServerScriptService.Services.BankService len=21501 fnv=69777938 djb2=3222490212 lines=578 first=--!strict
    HullService: WROTE ServerScriptService.Services.HullService len=25221 fnv=3406817400 djb2=1432323956 lines=761 first=--!strict
    StealService: WROTE ServerScriptService.Services.StealService len=29211 fnv=802438437 djb2=1271984309 lines=847 first=--!strict
    Main: WROTE ServerScriptService.Main len=28974 fnv=236713190 djb2=2880148650 lines=653 first=--!strict
    HudController: WROTE StarterGui.ShipHud.HudController len=76174 fnv=3714044658 djb2=336758148 lines=2111 first=--!strict
    ```
  - The CargoService staging calls answered `CargoService: staged 1o,…,10n ok` and `CargoService: staged 11o,…,17o ok`; StealService's `staged p1 ok` and `staged p2 ok`.
  - script_read tails: StealService lines 835-847 end `RunService.Heartbeat:Connect(onHeartbeat)` / `end` / `return table.freeze(StealService)`; CargoService lines 1606-1620 end `RunService.Heartbeat:Connect(onHeartbeat)` / `end` / `return table.freeze(CargoService)`; HudController line 1 `--!strict`.
  - Whole-place parity afterwards: `47 scripts; remotes=11 helpers=false leftoverStage=false`; the 47 path|class|bytes|djb2 rows equal the scratch gated tree exactly (`STUDIO == SCRATCH TREE: 47/47`): 35 rows equal mirror 16a, 12 rows are the files above.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - No remote or handler added. Scratch gate remote-audit: `{"handlers":9,"callers":9,"purchaseRegions":0}`, 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  - Case-sensitive scan of every Source: `ProcessReceipt -> 0`, `InvokeClient -> 0`.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - StealService.onGrab: `RateLimiter.allow(thief, PROMPT_KEY)` first, then the prompt/entry identity check, then StealRules.grabRefusal over server facts (mode, character, carrying, own ship, Sinking, mid-bank, Protected, shield, pair lock, grown safe zone for target/thief/thief's ship, standing with no grace, reach with lag lead, Include-ray to RackBase, server-clock hold, writable, stealable), silent on refusal. canGrab (inside grabFacts) runs before BankService.endProtection.
  - Cargo_Drop and every other handler unchanged.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2
  - No DataStore code touched. The new profile writes (credit's split, salvage, endProtection) go through PlayerData.update (in memory). PlayerSchema byte-identical: `ServerScriptService.Services.PlayerSchema|ModuleScript|2245|389928830`. Scratch schema-guard: version 2, hash 36631f4f719c5d56, 0 findings.
  - `PlayerData.update` uses (case-sensitive scan): TutorialService:87, HullService:424, PlayerData:1194/1636/1655, ShipwrightService:157, BankService:145 (credit), 182 (spend), 208 (salvage), 221 (endProtection), 378 (grantGift), 405 (undo), 447 (grantChart), 473 (undo). `draft.doubloons` only in BankService (147, 184, 190, 209) and PlayerData:1637 (pre-existing Studio probe).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Every new tunable is a Balance row; the scripts' string constants are names. Scan: `loadstring -> 0`, `TODO -> 0`, `FIXME -> 0`, `[^%.%w_:]wait%( -> 0`, `^%s*wait%( -> 0`, `[^%.%w_:]spawn%( -> 0`, `^%s*spawn%( -> 0`, `[^%.%w_:]delay%( -> 0`, global `_G -> 0`.
- [x] Instances proved with search_game_tree / inspect_instance
  - search_game_tree ServerScriptService.Services, "Steal": `ServerScriptService.Services.StealRules (ModuleScript)`, `ServerScriptService.Services.StealService (ModuleScript)`.
  - World untouched: `parts=306` BaseParts in Workspace excluding Terrain; ProximityPrompts Workspace=16 + ServerStorage=13 = 29; Sloop template 179 parts and 0 StealPoint/StealPrompt; tags `Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5`; ServerStorage attributes 0; helpers=false.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - No line from this cycle's writes. The log holds only earlier lines: cycle 16's `[HF-M5]` play-session trace and three `AssistantCommand` errors from another agent's earlier Edit chunks (`StreamingTargetRadius is not a valid member of Workspace`, `GetBoundingBox is not a valid member of Folder "Workspace.Map.HarborCove.Pier"` and `…Pier2`); none of my chunks referenced those names.
  - get_studio_state: `Current Studio Mode: Edit; Available DataModels: Edit`. No play session was started.
- [x] S1, the pure rows (Build Order step 2 chunk verbatim, on a StealRules:Clone()): `0 failed `
- [x] S2, config and toast widths (verbatim, on clones): `Raided=37/231 ChestBack=38/219 ChestFloating=39/218 Salvage=40/241 GrabbedChest=41/195 ChestSlipped=42/167 ProtectionOver=43/243 | steal=2/300/40/25/25/900/1.5 cooldown=1.6 protected=3 open=false` — indices 37-43 in order, every width ≤ 338, tail exact.
- [x] Extra config read (playtester Test 6, on clones): `Steal={2,0.8,1.5,6,2,(0, 0.5, 4),1,1.5,300,900,40,25,2,25,4,4} frozen=true/true/true NewPlayer=3 StealPrompt=1.6 Dev={-1000,40,(4, 5, -13),5,{Captain,Gilded},(20, 12, 64),(0, 4, 0)} messages=43`
- [x] Compile and headroom (loadstring, never called; `local _padN = nil` lines after line 1), verbatim:
  ```
  BEFORE (mirror 16a; condensed to one line, each figure as measured)
  Balance compile=true max=+195 | Content +163 | ShipRegistry +141 | BoardingService +140 | PlayerData +80 | CargoService +107 | BankService +155 | HullService +139 | Main +126 | HudController +33
  AFTER (cycle 17 in Studio)
  Balance compile=true max=+195 (+196 fails: [string "--!strict..."]:294: Out of local registers when trying to allocate Balance: excee)
  Content compile=true max=+163 (+164 fails: [string "--!strict..."]:912: Out of local registers when trying to allocate text: exceeded)
  StealRules compile=true max=+196 (+197 fails: [string "--!strict..."]:258: Out of local registers when trying to allocate StealRules: ex)
  ShipRegistry compile=true max=+136 (+137 fails: [string "--!strict..."]:780: Out of local registers when trying to allocate scheduleRespaw)
  BoardingService compile=true max=+140 (+141 fails: [string "--!strict..."]:847: Out of local registers when trying to allocate onShipRespawne)
  PlayerData compile=true max=+80 (+81 fails: [string "--!strict..."]:1725: Out of local registers when trying to allocate devHandoff: e)
  CargoService compile=true max=+99 (+100 fails: [string "--!strict..."]:1409: Out of local registers when trying to allocate letGoInClear:)
  BankService compile=true max=+153 (+154 fails: [string "--!strict..."]:654: Out of local registers when trying to allocate onShipDespawni)
  HullService compile=true max=+137 (+138 fails: [string "--!strict..."]:617: Out of local registers when trying to allocate onHeartbeat: e)
  StealService compile=true max=+116 (+117 fails: [string "--!strict..."]:870: Out of local registers when trying to allocate devRay: exceed)
  Main compile=true max=+125 (+126 fails: [string "--!strict..."]:769: Out of local registers when trying to allocate devHooks: exce)
  HudController compile=true max=+33 (+34 fails: [string "--!strict..."]:2090: Out of local registers when trying to allocate tagged: excee)
  ```
  Every figure equals the spec's table (CargoService +99, BankService +153, HullService +137, ShipRegistry +136, BoardingService +140, PlayerData +80, Main +125, StealRules +196, StealService +116, HudController +33 ≥ +30).
- [x] Format:
  - `stylua --check` (T-Interactive/pipeline/vendor/stylua.exe 2.5.2, gamemaster/stylua.toml) on the 12 files: clean.
  - selene 0.29.0 (gamemaster/selene.toml) on the 12 files and on the whole 47-file scratch tree: `0 errors 0 warnings 0 parse errors`.
  - Full Foreman mirror-gate on the scratch tree (mirror 16a + the 12 files, byte-equal to Studio):
    ```
    remote-audit     0 finding(s)   {"handlers":9,"callers":9,"purchaseRegions":0}
    exploit-lint     0 finding(s)   {"files":47}
    content-lint     0 finding(s)   {"files":47}
    schema-guard     0 finding(s)   {"version":2,"hash":"36631f4f719c5d56",...}
    selene           0 finding(s)   {"exit":0,"findings":0}
    stylua           0 finding(s)   {"exit":0,"dirty":0}
    totals: clean
    blocking (critical/high): 0
    MIRROR GATE PASSED — 47 mirrored script(s)
    ```
- [x] Grep list (case-sensitive plain scan of every Source in Studio; Source line numbers):
  - `OpenSeaEnabled = false -> 1 [Balance:516]`
  - `StealPrompt -> 12 [Balance:9, Balance:89, Balance:713, Balance:716, StealRules:142, StealService:3, StealService:32, StealService:33, StealService:284, HudController:40, HudController:398, HudController:603]` (Balance 713/716 and StealRules 142 are comments)
  - `NotOwnShip -> 6 [StealService:39, HudController:40, HudController:398, HudController:551, HudController:603, HudController:605]`
  - `StealService require -> 1 [Main:225]` (only Main requires it)
  - `stampStolen( -> 3 [CargoService:507 (definition), CargoService:1230 (grabFromRack), CargoService:1482 (devSynthGrab)]`
  - `stolenFromUserId = ` -> CargoService:279 (newItem nil initialiser), 512 (stampStolen), 569 (releaseStolen), 1233 (grabFromRack reclaim), and BankService:309 (the bank-entry copy field, a read of the item)
  - SetAttribute on a line naming ShieldUntil, Protected, stolen/Stolen, personal, robberies, timesRobbed or payoutPercent `-> 0`
  - `AssemblyLinearVelocity` -> 7 hits, none in StealService/StealRules (BoardingService, ShipController, HelmService, SeatStation, DeckFollow: pre-existing); `ApplyImpulse -> 0`, `VectorForce -> 0`, `TakeDamage -> 0`, `BreakJoints -> 0`, `Explosion -> 0`, `TextBox -> 0`
  - StealService.init order (local file = Studio): `serverMode() ~= OPEN_SEA_MODE` return at 824, BankZone check 827, `_live = true` 833, setPvpDecider 834, onHit 835, onShipSpawned 837, onShipDespawning 843, Heartbeat:Connect 844.
  - HullService:518 `if shooter ~= nil and not isAiShip(ship) and ShipRegistry.serverMode() == OPEN_SEA_MODE then`; BankService:322 `credit(player, split, ShipRegistry.serverMode() == OPEN_SEA_MODE)`; HudController:650 reads `CANNON.ServerModeAttribute == CANNON.OpenSeaMode` before any winner is computed.
  - `RunService:IsStudio()` guards: CargoService devRivalRack, devSynthGrab, devSynthLetGo, devSynthTake, devStealState (and the existing devGive, devState); ShipRegistry devSpawnRival, devDespawnRival (and devState); StealService.dev (HitOwn and every op), which also answers "dark" unless init went live. `_synthCarried` is filled only by devSynthGrab.
- [x] Lengths: PlayerSchema byte-identical (2245, djb2 389928830). The 35 untouched scripts carry their mirror 16a bytes and djb2, among them MatchmakingService 61126, MatchmakingRules 11169, FriendsPort 9266, HarborRegistry 29161, TeleportPort 7339, CannonService 14346, ProjectileService 6602, AiShipService 24556, TutorialService 15663, GuideView 65488, GuideRules 35283, GuideTrail 56860, CrewController 25283, DeckFollow 12389, ShipVisuals 23862. Function-body comparison against mirror 16a: every function the spec names as byte-identical is `same` (CargoService 28 functions, BankService 10, PlayerData 6, BoardingService 3, ShipRegistry 11, HullService 5).
- [x] Live safety:
  - StealService.init returns after its config asserts on any server whose mode is not "OpenSea", before any setPvpDecider, onHit, onShipSpawned, onShipDespawning or Heartbeat connect.
  - The PvP decider is set only on an open-sea server; HullService's new branch requires `serverMode() == "OpenSea"` and fails closed with no decider; on a Harbor server the `elseif shooter ~= nil` text is the M2 rule unchanged.
  - Balance.Server.OpenSeaEnabled = false.
  - Shield and Protected live only in StealService's tables (`_shieldUntil`, `_protected`); no attribute.
  - The Studio-only surfaces error outside Studio (above) and DevHooks exists only in Studio (Main, unchanged).
- [x] No play session started; nothing saved or published (the MCP cannot).

ISSUES:
#1 [LOW]: StyLua joins inExclusiveGroup's parenthesised or-chain into one 143-column line
Location: StarterGui.ShipHud.HudController, `_cargo.inExclusiveGroup` (line 635)
Expected: the spec's four-line `and ( … or … )` layout.   Actual: StyLua 2.5.2 (the formatter of record) hugs the parentheses and writes `and (name == CARGO.AshorePromptName or name == CARGO.CannonPromptName or name == CARGO.BailPromptName or name == CARGO.RepairPromptName)` on one line; any other layout fails F1.
Impact: none (cosmetic; F1 and Selene clean).
Fix: luau-reviewer — accept, or ask for a reshape that StyLua keeps short (for example a frozen name set inside CARGO), which must still add no top-level local.

#2 [LOW]: 76 new lines wider than 100 columns kept verbatim from the spec
Location: trailing comments and spec comment blocks wider than 100 columns (101 to 164), e.g. CargoService's pickupPos comment (164 columns, tab = 4), StealService's `_shieldUntil` comment, Balance's `StealPrompt = 1.6, -- …` row, the StealRules thiefShipInZone comment; per file: CargoService 29, StealService 18, Balance 7, HudController 6, HullService 4, BankService 3, ShipRegistry 3, StealRules 2, Main 2, Content 1, PlayerData 1.
Expected: wrapped to 100 columns where possible.   Actual: verbatim (StyLua never reflows comments; the mirror already holds such lines). Only standalone header lines given as single long lines were wrapped (see SCRIPTS MODIFIED, layout decisions).
Impact: none.
Fix: luau-reviewer — accept, or name lines to wrap.

#3 [LOW]: Studio now holds the cycle-17 build (dark)
Location: the HOLD FAST Team Create session (also the stage place, v196)
Expected: n/a   Actual: the 12 scripts are written in the shared session; any Alt+P from now on stages cycle 17.
Impact: none on live players while Balance.Server.OpenSeaEnabled is false: every live server is a Harbor, StealService binds nothing there, and the HUD's exclusive rule never computes a winner.
Fix: Game Master — carry this into the step-8 stage request.

WAITING ON AIDEN:
- None

TOTAL: 12 scripts (2 created, 10 modified), 11782 lines
READY FOR REVIEW
