=== SCRIPTER REPORT ===
Cycle: 19
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117; Team Create; also the Private stage, currently v235)
Report path: gamemaster/reports/cycle-019/luau-scripter.md
Architecture: gamemaster/architecture.md (commit 0a57d75; changelog "## Cycle 19 (M5d1 Crew core, TYPE B)" 1490, Script Modifications "Cycle 19" 7648-9741, Build Order "M5d1 Crew core (cycle 19)" 23197: Terms 23199-23277, step 0 23278-23289, step 2 23291-23360, step 3 23361-23394)
Mode: E cross-cutting (TYPE B slice M5d1: 2 new ModuleScripts, 14 changed scripts, 0 remotes, 0 GUI, 0 parts; dark on live servers)
Task: Build Order step 2 — apply Script Modifications "Cycle 19" in its order against mirror 18b (commit 3778287), verified with C1, C2, S1, S1c18, compile and headroom, format, the listing, D0, lengths and the step-3 greps.

Method:
- Precondition: Studio was proved equal to mirror 18b before any write: `48 scripts; PARITY(before) equal=48/48 expected=48; rowsDjb2=2603329769 (expected 2603329769); remotes=13 [...]; teams=0; helpers=false; staging=nil` (rows = path|bytes|djb2 sorted, the Game Master's step-0 form; 2603329769 is the step-0 value).
- Spec extraction: all 81 ```lua blocks of Script Modifications "Cycle 19" (doc lines 7648-9741) were lifted from the committed architecture.md by fence, list indent stripped, nothing retyped. They are byte-identical to the design verifier's round-3 blocks (81/81 "same").
- Build: the verifier's splicer (scratch c19design/r3/tools/splice.mjs), pointed at mirror 18b and those blocks, ran 79 anchor operations. Every anchor matched exactly once in its file or named scope (`FAILS 0`). The function-range replacements landed on the doc's ranges: countAboard 219-226, updatePlayer 324-347, onHeartbeat 357-381, HelmService onOccupantChanged 296-331 and init 454-466, CannonService init 407-425, SeatStation 271-287, HullService promptAllowed 221-248, BankService onBankPrompt 260-342, Main leave 348-374, HudController isAboardOwnShip 246-248 and onShipAdded 1783-1793. The base line numbers are mirror 18b's; the splice log prints them shifted by the earlier inserts. The 50-file built tree is byte-identical to the verifier's tree (`diff -r` clean against c19design/r3/src).
- Format and check: StyLua 2.5.2 `--check` (gamemaster/stylua.toml) on the 16 files: exit 0. Selene 0.29.0 (gamemaster/selene.toml, run from the gate root) on the 16 files: `0 errors 0 warnings 0 parse errors`. A full Foreman mirror-gate on a scratch copy of the whole 50-script tree, with foreman.json, selene.toml, stylua.toml and releases/.schema-snapshot.json, PASSED with 0 findings (verbatim under VERIFICATION). The repo was not touched; this report is the only new file.
- Write: through execute_luau (Edit), in the spec order: Balance, Content, CrewRules, ShipRegistry, CrewService, BoardingService, HelmService, SeatStation, CannonService, HullService, CargoService, BankService, StealRules, StealService, Main, HudController.
  - One staging chunk put a helper library in the plugin VM (`_G.__c19.lib`: FNV-1a, djb2, apply). Nothing went into the place. Its self-test `fnv(abc)=440920331 djb2(abc)=193485963` equals Node's.
  - Each script's change went over as line hunks against mirror 18b (base line numbers, zero context). Each piece was proved on arrival by byte length and FNV-1a. CrewService took 3 pieces; every other script took 1.
  - The apply step for each script ran in this order:
    1. It required the live Source to equal mirror 18b (bytes + djb2). For a new script, it required that none exist yet.
    2. It rebuilt the Source.
    3. It required bytes + FNV-1a + djb2 to equal the local StyLua-checked file.
    4. It compiled the Source with `loadstring`, never called.
    5. It measured headroom (`local _padN = nil` after line 1, binary search) and refused anything below +30.
    6. Only then did it assign `.Source` once and read it back.
  - The two new ModuleScripts were created with `Instance.new("ModuleScript")`, then Name, then Source, then Parent (ServerScriptService.Services).
  - The staging key was cleared at the end (`leftover keys before clear: [lib] now=nil`).
- One staging chunk was refused before it ran. The first send of the helper library hit the MCP's "Failed to parse command code": a `;(target :: any).Source = src` directly after `else` is not valid Luau. Nothing executed, so nothing was written. The generator was fixed, every chunk was then parse-checked locally with StyLua, and the library was resent.
- Prove: every write returned its own read-back equal to the local file (lines below). A whole-place parity read after the writes equals the built tree 50/50 (`rowsDjb2=3997880912`, as computed locally). The 34 untouched scripts carry mirror 18b's bytes and djb2.
- Chunk files (one per call, plus the verification chunks) are in the session scratchpad under c19build/chunks and c19build/verify. A grep for the four declined two-client API names over them, over the built tree and over this report counts 0.

SCRIPTS CREATED:
- ServerScriptService.Services.CrewRules (ModuleScript, 116 lines; 4367 bytes; FNV-1a 1040698863, djb2 1460124725) — CR verbatim: the pure crew rules. Verb (frozen closed set Helm, Cannon, Stow, Repair, Ashore, Bank), isVerb, canCommand (off the open sea or with no crew it is `isOwner` for each known verb; in a crew it needs the crew ship, and Bank is the captain's; an unknown verb is always false), joinRefusal (first-match order dark → self → increw → captain → graduation → captainship → full → crewhop → [synthetic stops here] → notsaving → carrying → seated → laidup → cargo), bankShares (`total // (k+1)` each, the captain gets the rest), pairKey. No service, instance or clock.
- ServerScriptService.Services.CrewService (ModuleScript, 758 lines; 26754 bytes; FNV-1a 3315237102, djb2 1516477804) — CS verbatim: crews in server memory on an open-sea server. Exports: shipFor, canCommand, membersOf (shared frozen EMPTY with no crew), playersOf, inCrew, isMember, sameCrew, hopLocked, everyMemberProtected, bankPlan, devPay (Studio only, else false), onMemberLeft, clear, dev (errors outside Studio; mutators answer `dark` before any write off the open sea) and init.
  - init: three config asserts, then a return at `ShipRegistry.serverMode() ~= OPEN_SEA_MODE` before `_live = true` and before both ShipRegistry listeners.
  - setCrewShipId is the only CrewShipId writer.
  - setPersistent pcalls Add/RemovePersistentPlayer and skips non-PersistentPerPlayer models.
  - Requires only Balance, Content, CrewRules, MatchmakingRules, PlayerData and ShipRegistry.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 772 -> 780 lines; 39666 -> 40276 bytes; FNV-1a 2665831460, djb2 2205423296) — B1: a header line; the `Crew` table (MaxSize 4, LeaveGrabLockSeconds 180) between the Splash table and the [M3] Dev comment; `Dev.CrewSynthKeyBase = -2000` after RivalFarAbeamStuds. `Server.OpenSeaEnabled = false` is unchanged. [surgical: 3 insert hunks, one Source assignment]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 834 -> 844 lines; 29449 -> 30168 bytes; FNV-1a 1935002295, djb2 2377610445) — B2: a header line; Messages 46-53 (CrewShare, CrewShareMissed, CaptainBanks, CrewJoined, CrewLeft, CrewEnded, CrewMateJoined, CrewMateLeft) after ProtectedShot. No names. Glyphs 🟡 and ⛵ only (rendered since cycles 15 and 11). [surgical: 2 insert hunks]
- ServerScriptService.Services.ShipRegistry (ModuleScript, 910 -> 925 lines; 31912 -> 32465 bytes; FNV-1a 557001557, djb2 2254176095) — R1: a header line; `ShipRegistry.devRivalShip(ownerKey)` after devDespawnRival. It errors outside Studio. getShipById, spawnFor and the other 42 functions are byte-identical. [surgical: 2 insert hunks]
- ServerScriptService.Services.BoardingService (ModuleScript, 758 -> 779 lines; 27479 -> 29126 bytes; FNV-1a 1716133490, djb2 1861589310) — BO: header; `local CrewService = require(...)` before RateLimiter; countAboard (owner + membersOf); updatePlayer (shipFor); onHeartbeat (an ownerless crew ship's landing attributes from its members' loop); onBoardPrompt comment + shipFor; onLandingBoardPrompt shipFor; onAshorePrompt canCommand Ashore; onReturnRequest shipFor. onShipRespawned, the ClimbPrompt line and the other 31 functions are byte-identical. [rewrite: 13 hunks, one Source assignment]
- ServerScriptService.Services.HelmService (ModuleScript, 468 -> 478 lines; 16112 -> 16879 bytes; FNV-1a 3875561332, djb2 2580850090) — HE: header; require; onHelmPrompt canCommand Helm; onOccupantChanged re-claims with `occupantPlayer ~= nil and canCommand(occupantPlayer, ship, Helm)` and claimHelm(occupantPlayer); init adds the onMemberLeft listener (forceRelease, never placed). Helm_Command is unchanged. [rewrite: 7 hunks]
- ServerScriptService.Services.SeatStation (ModuleScript, 391 -> 391 lines; 13064 -> 13271 bytes; FNV-1a 3409556698, djb2 3705070094) — SS: `local CrewService = require(...)` added. `local ShipRegistry = require(script.Parent.ShipRegistry)` deleted (its only use was the re-claim). The onOccupantChanged re-claim block (271-287) now asks canCommand Cannon; the eject lines are byte-identical. [rewrite: 6 hunks]
- ServerScriptService.Services.CannonService (ModuleScript, 427 -> 443 lines; 14346 -> 15134 bytes; FNV-1a 1232417142, djb2 3571183714) — CA: header; require; the CannonPrompt comment line; onCannonPrompt and onCannonCommand use canCommand Cannon; init adds the onMemberLeft listener (SeatStation.forceRelease of his seats on that ship). [rewrite: 6 hunks]
- ServerScriptService.Services.HullService (ModuleScript, 776 -> 779 lines; 25787 -> 26342 bytes; FNV-1a 570227909, djb2 1422212125) — HU: header; require; promptAllowed with its comment (canCommand Repair); beginSinking sends ShipSinking to each of playersOf; applyHit sends Leak to each sailor of playersOf, gated on that sailor's own FightComplete. The rest of applyHit and the other 34 functions are byte-identical. [rewrite: 6 hunks]
- ServerScriptService.Services.CargoService (ModuleScript, 1801 -> 1811 lines; 64644 -> 65169 bytes; FNV-1a 379093587, djb2 65321479) — CG: header; require; stowSlot comment (2 lines) + canCommand Stow; placeOnDeath canCommand Stow; onDrop's stolen branch and own-deck test use canCommand Stow. The other 68 functions, every steal path, letGo*, grabFromRack, onPickup and every dev function are byte-identical. [rewrite: 7 hunks]
- ServerScriptService.Services.BankService (ModuleScript, 578 -> 837 lines; 21501 -> 31121 bytes; FNV-1a 2968569239, djb2 3249524947) — BK: header; requires CrewRules and CrewService; `_lastCrewBank`; creditPart after credit; bankCrew after lidBeat; onBankPrompt with its comment (canCommand Bank + the CaptainBanks branch; the `bankPlan` branch before the solo block); devCrewBank and devCrewBankLast after devPopLid (both error outside Studio). The solo `credit`, grantGift, grantChart, devPopLid and the 24-line solo block below the plan branch are byte-identical to mirror 18b. [rewrite: 8 hunks]
- ServerScriptService.Services.StealRules (ModuleScript, 276 -> 284 lines; 9004 -> 9645 bytes; FNV-1a 1394566780, djb2 4268831888) — SR: header; GrabFacts.ownShip comment + optional `crewHop` and `crewMember`; grabRefusal adds `crewhop` and `crew` after `own`. The other 12 functions are byte-identical. [surgical: 3 hunks]
- ServerScriptService.Services.StealService (ModuleScript, 1472 -> 1505 lines; 55165 -> 57612 bytes; FNV-1a 2537873928, djb2 1959818926) — ST: header; require; memberProtected + isShipProtected (captain and everyMemberProtected); the cycle-18 protectionOf renamed ownProtection (its body is byte-identical apart from the name) and a new protectionOf (crew ship Protected); tellProtectedShot reads ownProtection; grabFacts ownShip/crewHop/crewMember; onGrab sends Raided to each of playersOf; pvpAllowed's comment line and `endGrace(ownerKeyOf(firingShip))`. `shooterProtected = isPlayerProtected(shooter),` is byte-identical; 57 functions unchanged. [rewrite: 12 hunks]
- ServerScriptService.Main (Script, 660 -> 698 lines; 29504 -> 31093 bytes; FNV-1a 87711485, djb2 243990093) — MA: header; require after PlayerData; `CrewService.init()` after `PlayerData.init()`; leave runs `safeCall("CrewService.clear", CrewService.clear, player)` first; onDevInvoke routes Crew, CrewProbe, CrewAddSynth, CrewKickSynth, CrewJoinRival, CrewLeave, CrewLockEnd, CrewBank and CrewBankLast before `elseif op == "Mode"`. REQUIRED_REMOTES keeps its 13 names. [rewrite: 5 hunks]
- StarterGui.ShipHud.HudController (LocalScript, 2111 -> 2132 lines; 76174 -> 77446 bytes; FNV-1a 2910274701, djb2 816602781) — HC: header; `commandedShipId()` after ownShipId; isAboardOwnShip, promptAllowed's OwnerOnly return, onShipAdded and the onPlayerAttribute CrewShipId edge follow it. The NotOwnShip lines are unchanged. On a Harbor server CrewShipId never exists, so commandedShipId() = ownShipId. [rewrite: 6 hunks]
- Line counts are newline counts (the mirror manifest's `lines` is this + 1).

REMOTES:
- No remote is added or removed. Studio holds 13 RemoteEvents, and REQUIRED_REMOTES lists 13.
- Ui_Notify (existing RemoteEvent, server->client, payload: messageIndex: number, arg: number?) gains rows 46-53. They are fired by ServerScriptService.Services.CrewService (notify: CrewJoined, CrewLeft, CrewEnded, CrewMateJoined, CrewMateLeft; open-sea only, behind `_live` or the Studio dev ops) and by ServerScriptService.Services.BankService (bankCrew: CrewShare with arg = share, CrewShareMissed; onBankPrompt: CaptainBanks, reachable only when canCommand Stow is true and Bank is false, which is never on a Harbor server). The handler is StarterGui.ShipHud.HudController (toast; its `#Content.Messages` range check grows with the table; 53 rows). Each toast goes by FireClient to that player only and names nobody.

INTERFACE CONTRACT:
- Attributes:
  - CrewShipId (string?, Player) is set only by CrewService.setCrewShipId, only on an open-sea server (join, removeMember, dissolveIfEmpty). It is read by HudController (commandedShipId → isAboardOwnShip, promptAllowed's OwnerOnly, onShipAdded, onPlayerAttribute). On the server it is read only by CrewService itself: setCrewShipId's compare-before-write, and the Studio-only Crew and CrewProbe reads. No decision reads it. A literal `GetAttribute("CrewShipId")` in ServerScriptService counts 0 (see ISSUES #2).
  - Read, existing, unchanged writers: ship OwnerUserId, ShipId, Sinking, AnchorDown, CargoCount, MooredAt and LandingInRange (the latter two are now also written by BoardingService for an ownerless crew ship from its members' loop; same writer, open-sea only); player Carrying, AtHelm, AtCannon, AboardShipId (now names the crew ship for a member) and FightComplete.
- Config keys:
  - Balance.Crew.MaxSize = 4
  - Balance.Crew.LeaveGrabLockSeconds = 180
  - Balance.Dev.CrewSynthKeyBase = -2000
  - Read existing: Balance.Dev.RivalKeyBase (-1000), Graduation.MinBankedVoyages, Bank.MaxPayout, Steal.ProtectionToastDelaySeconds, Steal.SalvagePercent.
  - Content.Messages 46-53 (above).
  - Balance.Server.OpenSeaEnabled = false (unchanged).
- Module API added:
  - CrewRules: Verb, isVerb, canCommand, joinRefusal, bankShares, pairKey (types CommandFacts, JoinFacts).
  - CrewService: Verb, shipFor, canCommand, membersOf, playersOf, inCrew, isMember, sameCrew, hopLocked, everyMemberProtected, bankPlan, devPay, onMemberLeft, clear, dev, init (types Payee, BankPlan, LeftListener).
  - ShipRegistry.devRivalShip; BankService.devCrewBank and devCrewBankLast.
  - StealRules GrabFacts.crewHop and crewMember (optional; nil = no).
- Authority: the server owns everything here. There is no remote, so no client value reaches a crew decision: membership, the verb set (server constants; an unknown verb is refused), the hop locks, Protected (fail-closed captain rule plus every member writable with voyages left), the bank split (CrewRules.bankShares; captain write → takeForBank → member writes → move-back; no yield between the first and last write) and seat release on leave (forceRelease, never placed). Crews form only through Studio DevHooks this slice.

INSTANCES CREATED:
- None (no part, tag, Team, attribute, remote or GuiObject; the two ModuleScripts are listed above)

ASSETS USED:
- None (the toasts use text glyphs 🟡 U+1F7E1 and ⛵ U+26F5; no rbxassetid)

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each write returned its own read-back, equal to the local StyLua-checked file (verbatim):
    ```
    Balance: staged 1/1 ok len=610 fnv=83452840 hunks=3
    WROTE ReplicatedStorage.Shared.Config.Balance len=40276 fnv=2665831460 djb2=2205423296 lines=780 first=--!strict class=ModuleScript path=ReplicatedStorage.Shared.Config.Balance | Balance compile=true max=+195 (+196 fails: [string "--!strict..."]:297: Out of local registers when trying to allocate Balance: exceeded limit 200)
    Content: staged 1/1 ok len=719 fnv=1598266147 hunks=2
    WROTE ReplicatedStorage.Shared.Config.Content len=30168 fnv=1935002295 djb2=2377610445 lines=844 first=--!strict class=ModuleScript path=ReplicatedStorage.Shared.Config.Content | Content compile=true max=+163 (+164 fails: [string "--!strict..."]:926: Out of local registers when trying to allocate text: exceeded limit 200)
    CrewRules: staged 1/1 ok len=4367 fnv=1040698863 hunks=1
    WROTE ServerScriptService.Services.CrewRules len=4367 fnv=1040698863 djb2=1460124725 lines=116 first=--!strict class=ModuleScript path=ServerScriptService.Services.CrewRules | CrewRules compile=true max=+198 (+199 fails: [string "--!strict..."]:242: Out of local registers when trying to allocate CrewRules: exceeded limit 200)
    ShipRegistry: staged 1/1 ok len=553 fnv=1497139977 hunks=2
    WROTE ServerScriptService.Services.ShipRegistry len=32465 fnv=557001557 djb2=2254176095 lines=925 first=--!strict class=ModuleScript path=ServerScriptService.Services.ShipRegistry | ShipRegistry compile=true max=+136 (+137 fails: [string "--!strict..."]:781: Out of local registers when trying to allocate scheduleRespawn: exceeded limit 200)
    CrewService: staged 1/3 ok len=10892 fnv=2996287013 hunks=1
    CrewService: staged 2/3 ok len=10998 fnv=113319849 hunks=1
    CrewService: staged 3/3 ok len=4864 fnv=1291561170 hunks=1
    WROTE ServerScriptService.Services.CrewService len=26754 fnv=3315237102 djb2=1516477804 lines=758 first=--!strict class=ModuleScript path=ServerScriptService.Services.CrewService | CrewService compile=true max=+142 (+143 fails: [string "--!strict..."]:820: Out of local registers when trying to allocate devLockEnd: exceeded limit 200)
    BoardingService: staged 1/1 ok len=2067 fnv=2287951987 hunks=13
    WROTE ServerScriptService.Services.BoardingService len=29126 fnv=1716133490 djb2=1861589310 lines=779 first=--!strict class=ModuleScript path=ServerScriptService.Services.BoardingService | BoardingService compile=true max=+139 (+140 fails: [string "--!strict..."]:867: Out of local registers when trying to allocate onShipRespawned: exceeded limit 200)
    HelmService: staged 1/1 ok len=1092 fnv=948356065 hunks=7
    WROTE ServerScriptService.Services.HelmService len=16879 fnv=3875561332 djb2=2580850090 lines=478 first=--!strict class=ModuleScript path=ServerScriptService.Services.HelmService | HelmService compile=true max=+164 (+165 fails: [string "--!strict..."]:502: Out of local registers when trying to allocate onHelmCommand: exceeded limit 200)
    SeatStation: staged 1/1 ok len=500 fnv=4244602620 hunks=6
    WROTE ServerScriptService.Services.SeatStation len=13271 fnv=3409556698 djb2=3705070094 lines=391 first=--!strict class=ModuleScript path=ServerScriptService.Services.SeatStation | SeatStation compile=true max=+174 (+175 fails: [string "--!strict..."]:432: Out of local registers when trying to allocate onOccupantChanged: exceeded limit 200)
    CannonService: staged 1/1 ok len=991 fnv=889185654 hunks=6
    WROTE ServerScriptService.Services.CannonService len=15134 fnv=1232417142 djb2=3571183714 lines=443 first=--!strict class=ModuleScript path=ServerScriptService.Services.CannonService | CannonService compile=true max=+156 (+157 fails: [string "--!strict..."]:552: Out of local registers when trying to allocate onSinking: exceeded limit 200)
    HullService: staged 1/1 ok len=1279 fnv=1430433306 hunks=6
    WROTE ServerScriptService.Services.HullService len=26342 fnv=570227909 djb2=1422212125 lines=779 first=--!strict class=ModuleScript path=ServerScriptService.Services.HullService | HullService compile=true max=+136 (+137 fails: [string "--!strict..."]:621: Out of local registers when trying to allocate onHeartbeat: exceeded limit 200)
    CargoService: staged 1/1 ok len=1008 fnv=3512012896 hunks=7
    WROTE ServerScriptService.Services.CargoService len=65169 fnv=379093587 djb2=65321479 lines=1811 first=--!strict class=ModuleScript path=ServerScriptService.Services.CargoService | CargoService compile=true max=+96 (+97 fails: [string "--!strict..."]:1192: Out of local registers when trying to allocate placeOnRack: exceeded limit 200)
    BankService: staged 1/1 ok len=10225 fnv=4222336322 hunks=8
    WROTE ServerScriptService.Services.BankService len=31121 fnv=2968569239 djb2=3249524947 lines=837 first=--!strict class=ModuleScript path=ServerScriptService.Services.BankService | BankService compile=true max=+148 (+149 fails: [string "--!strict..."]:851: Out of local registers when trying to allocate onShipDespawning: exceeded limit 200)
    StealRules: staged 1/1 ok len=714 fnv=3087176824 hunks=3
    WROTE ServerScriptService.Services.StealRules len=9645 fnv=1394566780 djb2=4268831888 lines=284 first=--!strict class=ModuleScript path=ServerScriptService.Services.StealRules | StealRules compile=true max=+195 (+196 fails: [string "--!strict..."]:274: Out of local registers when trying to allocate StealRules: exceeded limit 200)
    StealService: staged 1/1 ok len=3063 fnv=3786473772 hunks=12
    WROTE ServerScriptService.Services.StealService len=57612 fnv=2537873928 djb2=1959818926 lines=1505 first=--!strict class=ModuleScript path=ServerScriptService.Services.StealService | StealService compile=true max=+71 (+72 fails: [string "--!strict..."]:1457: Out of local registers when trying to allocate devRay: exceeded limit 200)
    Main: staged 1/1 ok len=1685 fnv=1633334179 hunks=5
    WROTE ServerScriptService.Main len=31093 fnv=87711485 djb2=243990093 lines=698 first=--!strict class=Script path=ServerScriptService.Main | Main compile=true max=+124 (+125 fails: [string "--!strict..."]:813: Out of local registers when trying to allocate devHooks: exceeded limit 200)
    HudController: staged 1/1 ok len=1503 fnv=1064693980 hunks=6
    WROTE StarterGui.ShipHud.HudController len=77446 fnv=2910274701 djb2=816602781 lines=2132 first=--!strict class=LocalScript path=StarterGui.ShipHud.HudController | HudController compile=true max=+32 (+33 fails: [string "--!strict..."]:2110: Out of local registers when trying to allocate tagged: exceeded limit 200)
    ```
  - script_read tails:
    - CrewService 733-758 ends `if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then` / `return -- Harbor: no crew, no listener, no attribute (every live server before M5g)` / `end` / `_live = true` / `ShipRegistry.onShipDespawning(...)` / the onShipSpawned listener / `end` / `` / `return table.freeze(CrewService)`.
    - BankService 786-837 ends with devCrewBankLast (`error("BankService.devCrewBankLast is Studio only")`), BankService.init byte-identical, `return table.freeze(BankService)`.
    - CrewRules lines 1-4 begin `--!strict`.
  - Whole-place parity after the writes (verbatim): `50 scripts; PARITY(after) equal=50/50 expected=50; rowsDjb2=3997880912 (expected 3997880912); remotes=13 [Cannon_Command,Cargo_Drop,Crew_Splash,Harbor_FriendHint,Harbor_FriendList,Harbor_Join,Helm_Command,Ship_ReturnRequest,Shipwright_Buy,Shipwright_Equip,Steal_State,Ui_Notify,Voyage_Request]; teams=0; helpers=false; staging cleared (leftover keys before clear: [lib]) now=nil`
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - There is no new remote and no new OnServerEvent or FireServer (`OnServerEvent` in added code: 0). Scratch gate remote-audit `{"handlers":10,"callers":10,"purchaseRegions":0}`, 0 findings, unchanged from mirror 18b.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  - `ProcessReceipt -> 0`, `InvokeClient -> 0` over every Source. Nothing is sold.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No handler was added or changed. The only new client-reachable inputs are DevHooks arguments (Studio only, through Main's existing onDevInvoke). devAddSynth, devKickSynth and devJoinRival type-check their arguments (`type(...) == "number"`, whole, range against Dev.RivalKeyBase, boolean writable).
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2
  - No DataStore code was touched. PlayerSchema 2245/389928830 and PlayerData 57582/119306000 are byte-identical. The one new `PlayerData.update` site is BankService.creditPart (an in-memory profile update, the same API the solo credit uses). Scratch schema-guard: version 2, hash 36631f4f719c5d56, equal to the snapshot, 0 findings.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The new tunables are Balance rows (above). The new constants in the scripts are names, keys and strings (OPEN_SEA_MODE, CREW_SHIP_ATTRIBUTE, HULL_ROOT_NAME, SHIPS_FOLDER_NAME, DARK, JOINED_PREFIX, VERB_ORDER).
  - In the added code (comments stripped): `loadstring 0`, `TODO 0`, `FIXME 0`, `task.wait 0`, `WaitForChild 0`, `_G 0`. `spawn( 2` are both `task.spawn(lidBeat, …)`, the existing pattern.
  - `OpenSeaEnabled=false` in Balance.
- [x] Instances proved with search_game_tree / inspect_instance
  - The parity read lists both new ModuleScripts at `ServerScriptService.Services.CrewRules` and `.CrewService` with class ModuleScript (each WROTE line also prints `class=ModuleScript path=…`). No non-script instance was created.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - No line comes from this cycle's writes. The log holds only earlier lines: a Studio play trace (`PlayerData: mode Memory …`, `[HF-M5] Boot mode=Harbor …`, `[HF-M5] Join …`, `[HF-M5] Hint …`), two Assistant `VirtualInput::SendMousePosition … hits CoreGUI` traces, and `StreamingTargetRadius/StreamingMinRadius is not a valid member of Workspace` from an earlier `AssistantCommand` chunk (the Game Master's step-0 reads; none of my chunks names those properties).
  - get_studio_state: `Current Studio Mode: Edit; Available DataModels: Edit`. No play session was started.
- [x] C1 (Build Order step 2, verbatim, on clones of CrewRules, StealRules and Balance): `204 cases 0 failed `
- [x] C2 (verbatim, on clones): `CrewShare=46/124 CrewShareMissed=47/272 CaptainBanks=48/257 CrewJoined=49/150 CrewLeft=50/240 CrewEnded=51/250 CrewMateJoined=52/194 CrewMateLeft=53/180 | crew=4/180 synthBase=-2000 rivalBase=-1000 open=false messages=53`
  - The indices run 46-53 in order, every width is ≤ 338, and the tail equals the expected line exactly.
- [x] Regression: S1 (cycle 17's chunk, verbatim as run in cycle 18, on a StealRules:Clone()): `0 failed `; S1c18 (verbatim, on a clone): `0 failed `
- [x] Compile and headroom for the 16 Sources: each compiled with loadstring before its write (lines above). Headroom:
  - Balance +195, Content +163, CrewRules +198, ShipRegistry +136, CrewService +142, BoardingService +139, HelmService +164, SeatStation +174, CannonService +156, HullService +136, CargoService +96, BankService +148, StealRules +195, StealService +71, Main +124, HudController +32.
  - Every figure is ≥ +30 and equals the "After" column of the Script Modifications headroom table (HudController +32, StealService +71, BankService +148, CargoService +96, Main +124, SeatStation +174, …).
  - The brief's verifier figures HudController +36 and Main +126 used a different padding point. The verifier's helper inserts the pad locals before the file's final `return` (or at the end); the cycle-8 method pads after line 1, which is the stricter measure. Both clear +30.
  - GuideView, CrewController, ShipwrightController, StealView and every UIAnimations are byte-identical, so their headroom is unchanged.
- [x] Format:
  - `stylua --check` (2.5.2, gamemaster/stylua.toml) on the 16 files: exit 0.
  - selene 0.29.0 (gamemaster/selene.toml) on the 16 files: `0 errors 0 warnings 0 parse errors`.
  - Full Foreman mirror-gate on the scratch 50-script tree (byte-equal to Studio by the parity rows), verbatim:
    ```
    remote-audit     0 finding(s)   {"handlers":10,"callers":10,"purchaseRegions":0}
    exploit-lint     0 finding(s)   {"files":50}
    content-lint     0 finding(s)   {"files":50}
    schema-guard     0 finding(s)   {"version":2,"hash":"36631f4f719c5d56","previous":{"version":2,"hash":"36631f4f719c5d56","at":"2026-09-29T00:51:45.714Z","stageVersion":132,"stagedCommit":"a8accf95367539e4b83eb0de7622c068d6d46e6f","commit":"0016e864aef08ddb6213303fb7457f59d506aa92","schemaFile":"src-mirror/ServerScriptService/Services/PlayerSchema.luau"}}
    selene           0 finding(s)   {"exit":0,"findings":0}
    stylua           0 finding(s)   {"exit":0,"dirty":0}
    totals: clean
    blocking (critical/high): 0
    MIRROR GATE PASSED — 50 mirrored script(s), place "HOLD FAST" mirrored 2026-10-08T21:04:15.860Z.
    ```
- [x] The listing: 50 scripts, 13 remotes (`50 scripts; … remotes=13`, names above). Main's REQUIRED_REMOTES is unchanged (13 names).
- [x] D0 unchanged, Teams 0 (post-write read, verbatim):
  ```
  parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false | scripts=50 remotes=13 teams=0 | ssAttrs=0 rsAttrs=0 shipHudChildren=18 textBoxes=0
  CrewService=133[Mainx8,ShipRegistryx2,BoardingServicex12,HelmServicex9,SeatStationx5,HullServicex11,CannonServicex8,CargoServicex11,BankServicex18,StealServicex10,CrewRulesx1,CrewServicex34,Balancex1,Contentx1,HudControllerx2] CrewRules=37[BankServicex7,CrewRulesx11,CrewServicex18,Balancex1] canCommand=33[BoardingServicex2,HelmServicex4,SeatStationx2,HullServicex3,CannonServicex4,CargoServicex6,BankServicex4,CrewRulesx1,CrewServicex7] shipFor=16[BoardingServicex7,BankServicex1,StealServicex1,CrewServicex7] devRivalShip=7[ShipRegistryx3,CrewServicex4] CrewShare=6[BankServicex3,Contentx3] CaptainBanks=4[BankServicex3,Contentx1] CrewShipId=17[CrewServicex8,HudControllerx9] AddPersistentPlayer=2[ShipRegistryx1,CrewServicex1] RemovePersistentPlayer=1[CrewServicex1]
  OpenSeaEnabled=false
  ```
- [x] Lengths: the 34 untouched scripts carry mirror 18b's bytes and djb2 (row-for-row in the 50/50 parity). Among them:
  - PlayerSchema 2245/389928830, PlayerData 57582/119306000, MatchmakingService 61126/363626663, MatchmakingRules 11169/1415009649, RateLimiter 1124/2139290368;
  - ShipController 15930/147181862, ProjectileService 6602/1927583660, AiShipService 24556/1795792483;
  - GuideView 65488/1545637056, GuideTrail 56860/2405616272, CrewController 25283/1358134308, ShipwrightController 33542/79085097, StealView 12485/700835823, DeckFollow 12389/379552847, ShipVisuals 23862/2734292569;
  - ShipHud.UIAnimations 2336/3772548571, CrewGui.UIAnimations 4293/2081239898, ShipwrightGui.UIAnimations 4176/3216293450.
- [x] Reviewer-focus greps (Build Order step 3), over the Studio Sources (script_grep) and the byte-equal built tree:
  - Live safety:
    - CrewService.init returns at `serverMode() ~= OPEN_SEA_MODE` before `_live = true` and before both listeners (read-back above).
    - `_crews`, `_crewOf` and `_synth` are written only in join, removeMember, dissolveIfEmpty and devAddSynth/devKickSynth. join is reached only from devAddSynth and devJoinRival (both behind `if not _live then return DARK end` in CrewService.dev, which errors outside Studio). removeMember and dissolveIfEmpty are reached from clear only when `_crewOf[uid]` is non-nil, which only those paths set.
    - `_hops` is written only by lockHop (from removeMember) and devLockEnd.
  - Changed functions per file (top-level bodies, mirror 18b vs new; every other function byte-identical):
    - BoardingService: countAboard, updatePlayer, onHeartbeat, onBoardPrompt, onLandingBoardPrompt, onAshorePrompt, onReturnRequest.
    - HelmService: onHelmPrompt, onOccupantChanged, init. CannonService: onCannonPrompt, onCannonCommand, init. SeatStation: onOccupantChanged.
    - HullService: promptAllowed, beginSinking, applyHit. CargoService: stowSlot, placeOnDeath, onDrop.
    - BankService: onBankPrompt (+ new creditPart, bankCrew, devCrewBank, devCrewBankLast). StealRules: grabRefusal.
    - StealService: isShipProtected, protectionOf, grabFacts, onGrab, tellProtectedShot, pvpAllowed (+ new memberProtected, ownProtection). ShipRegistry: none (+ devRivalShip).
    - Main: leave, onDevInvoke. HudController: isAboardOwnShip, promptAllowed, onShipAdded, onPlayerAttribute (+ commandedShipId).
  - StealService line diffs:
    - pvpAllowed: only `endGrace(shooter.UserId)` → `endGrace(ownerKeyOf(firingShip))` (firingShip is pvpAllowed's third parameter). `shooterProtected = isPlayerProtected(shooter),` is present once, as in mirror 18b (1).
    - tellProtectedShot: only `protectionOf(shooter)` → `ownProtection(shooter)`.
    - ownProtection equals mirror 18b's protectionOf, renamed (`true`).
  - BankService:
    - The 24-line solo block below the plan branch is present verbatim in mirror 18b (`true`).
    - bankCrew: `task.wait 0, WaitForChild 0, :Wait( 0, Async 0`. Its 2 `task.delay` calls are scheduled ProtectionOver toasts, not yields.
    - creditPart is called 3 times (captain, member, move-back); takeForBank 1; salvage 1 (once per stolen chest, in split.salvage).
    - creditPart never compares ownValue with amount (`false`).
    - devPay returns false outside Studio or for a key in no crew; it has no error path.
  - Require graph: CrewService requires exactly Balance, Content, CrewRules, MatchmakingRules, PlayerData and ShipRegistry. CrewService is required by Main, BankService, BoardingService, CannonService, CargoService, HelmService, HullService, SeatStation and StealService. Requires of CrewService in ShipRegistry, PlayerData, MatchmakingRules and CrewRules: 0.
  - Exploits and privacy:
    - `GetAttribute("CrewShipId")` literal in ServerScriptService: 0.
    - SetAttribute of CrewShipId: 1 site (CrewService.setCrewShipId).
    - `FireAllClients`: 0 over every Source.
    - Add/RemovePersistentPlayer (script_grep): ShipRegistry (spawnFor, 1, unchanged) and CrewService.setPersistent (Add 1, Remove 1). setPersistent pcalls both and skips non-PersistentPerPlayer models.
    - Studio guards: `error("CrewService.dev is Studio only")`, `error("ShipRegistry.devRivalShip is Studio only")`, `error("BankService.devCrewBank is Studio only")`, `error("BankService.devCrewBankLast is Studio only")`.
    - The negative-key paths in CrewService sit behind IsStudio: captainShip's rival branch, join's rival branch, bankPlan's synthetic `writable`, devPay, and dev.
    - Steal_State is unchanged (no added line names it).
  - Kid safety, in the added code with comments stripped: `PivotTo 0, AssemblyLinearVelocity 0, AssemblyAngularVelocity 0, ApplyImpulse 0, BodyVelocity 0, BodyForce 0, LinearVelocity 0, VectorForce 0, AlignPosition 0, ChangeState 0, PlatformStand 0, .Sit = 0, .Health = 0, TakeDamage 0, Explosion 0, BreakJoints 0, TextBox 0, TextChannel 0, Teams 0, FireAllClients 0, InvokeClient 0, OnServerEvent 0, Instance.new 0`.
    - The leave path releases seats with HelmService.forceRelease and SeatStation.forceRelease (never placed).
    - Toasts name nobody. StarterGui TextBox count 0; Teams 0.
- [x] Live safety: CrewService.init returns on a Harbor server before `_live = true` and any listener. On a Harbor server:
  - crewOfPlayer and crewOfShip are nil;
  - canCommand reduces to CrewRules.canCommand with live=false, that is `isOwner`, for every known verb (C1 rows noCrew/dark);
  - membersOf returns EMPTY, playersOf = {owner}, bankPlan = nil, shipFor = getShip;
  - no CrewShipId is written and no persistence call runs;
  - every Crew dev mutator answers `dark`.

  Balance.Server.OpenSeaEnabled stays false. Every negative-key synthetic path is behind RunService:IsStudio(). Nothing moves, damages or knocks back an avatar.
- [x] No play session started. I ran only Edit-datamodel reads, loadstring compiles, the clone-based C1/C2/S1/S1c18 chunks and my own writes. Nothing was saved or published (the MCP cannot).

ISSUES:
#1 [LOW]: 149 added lines wider than 100 columns, kept verbatim from the spec
Location: added lines in Balance (4), Main (4), BankService (28), BoardingService (11), CannonService (4), CargoService (6), CrewRules (6), CrewService (46), HelmService (5), HullService (6), SeatStation (2), ShipRegistry (2), StealRules (4), StealService (13), HudController (8). They are trailing comments, comment lines and assert/warn strings (e.g. Balance's CrewSynthKeyBase row, the CargoService stowSlot comment, CannonService's prompt comment).
Expected: 100 columns where possible.   Actual: verbatim from Script Modifications "Cycle 19". The task says apply verbatim, StyLua never reflows comments or strings (F1 and Selene are clean), and the verifier's tree carries the same lines.
Impact: none.
Fix: luau-reviewer — accept, or name lines to wrap.

#2 [LOW]: CrewService reads its own CrewShipId attribute in three places
Location: ServerScriptService.Services.CrewService setCrewShipId (`player:GetAttribute(CREW_SHIP_ATTRIBUTE) ~= shipId`, compare-before-write), devProbe and devRead (Studio-only DevHooks reads, `tostring(player:GetAttribute(CREW_SHIP_ATTRIBUTE))`)
Expected: the changelog's "never read by any server code".   Actual: verbatim spec code. No crew decision reads the attribute. It is the writer's own idempotence guard plus two Studio-only reads. The step-3 grep `GetAttribute("CrewShipId")` counts 0 because these go through the CREW_SHIP_ATTRIBUTE constant.
Impact: none (a client cannot write a server-side player attribute; no branch other than the skip-if-equal depends on it).
Fix: luau-reviewer — judge against the step-3 privacy rule. Accept, or the architect rewords "never read" to "never read for a decision".

#3 [LOW]: Studio now holds the cycle-19 build (dark)
Location: the HOLD FAST Team Create session (also the stage place, v235)
Expected: n/a   Actual: the 2 new and 14 changed scripts are in the shared session. Any Alt+P from now on stages cycle 19.
Impact: none on live players while Balance.Server.OpenSeaEnabled is false. Every live server is a Harbor: CrewService.init returns before `_live`, every crew answer is the old owner expression, no attribute or persistence change happens, and no remote was added.
Fix: Game Master — re-prove parity at the step-4 mirror dump (expected rows hash 3997880912) and carry this into the step-8 stage request.

WAITING ON AIDEN:
- None

TOTAL: 16 scripts (2 created, 14 modified), 13560 lines
TWO-CLIENT TOOLING: none
READY FOR REVIEW
