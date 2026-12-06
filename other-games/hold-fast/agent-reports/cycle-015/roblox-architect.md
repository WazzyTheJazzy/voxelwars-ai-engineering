=== CYCLE 15 PATCHES ===

### P1 — Header: cycle and report path echo
<<<<<<< FIND
Cycle: 14 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-014/roblox-architect.md
=======
Cycle: 15 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-015/roblox-architect.md
>>>>>>> REPLACE

### P2 — Header: the cycle-15 task echo and summary
<<<<<<< FIND
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", first slice "M5a Open Sea foundations" (cycle 14).
=======
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", slice "M5b Harbors and friends" (cycle 15). This revision makes friends routing build-ready against mirror 14b (8aab75b, 39 scripts). The schema baseline is v2 36631f4f719c5d56. The v158 stage has not changed. Cycle 14's Path B publish (#33) is still pending; the cloud holds an unmarked Team Create save, v165, which is identical to mirror 14b.

M5b is dark on live servers. One boot predicate, `MatchmakingRules.voyagesLive`, decides it. It is true only in Studio, or on a live server where `Balance.Server.OpenSeaEnabled` is exactly true. While it is false:
- a live server behaves exactly as it does today;
- the three new client remotes refuse right after the rate limit;
- route-on-join returns at once;
- no MemoryStore, TeleportService or friends call is made;
- no new world object or UI shows.

M5b adds:
- `MatchmakingRules.route` and its pure siblings;
- MatchmakingService;
- TeleportPort, FriendsPort and HarborRegistry, each with a Studio fake. HarborRegistry is the second store module; in Studio it runs on a Memory adapter;
- `PlayerData.beginHandoff` and `endHandoff`, the freeze that keeps the lock;
- the remotes Voyage_Request, Harbor_FriendHint, Harbor_Join and Harbor_FriendList;
- a VoyageBoard, which stays in ServerStorage until the switch is on;
- a CrewGui voyage and friends panel, the VoyageCurtain and the VoyageBeacon;
- the Studio-only drills, and the M5g live script.

Party routing moves to a new slice, M5b2, because it needs two real players in one server. The schema does not change. Every decision is in the changelog under "Cycle 15 (M5b Harbors and friends, TYPE B)".

Cycle 14's revision: TYPE B "M5 Open Sea", first slice "M5a Open Sea foundations" (cycle 14).
>>>>>>> REPLACE

### P3 — Header: changelog pointer
<<<<<<< FIND
M1 (cycles 4-8), M2 (cycle 9), M3 (cycle 10), M4 (cycle 11), Charts (cycle 12), the Post-Charts LOW batch (cycle 13) and M5a Open Sea foundations (cycle 14) are in the changelog.
=======
M1 (cycles 4-8), M2 (cycle 9), M3 (cycle 10), M4 (cycle 11), Charts (cycle 12), the Post-Charts LOW batch (cycle 13), M5a Open Sea foundations (cycle 14) and M5b Harbors and friends (cycle 15) are in the changelog.
>>>>>>> REPLACE

### P4 — Header: originality source (cycle-15 re-check)
<<<<<<< FIND
The re-check adds one row, Sea of Pirates, which differs from us in all three columns.
=======
The re-check adds one row, Sea of Pirates, which differs from us in all three columns. Cycle 15 (M5b) ran a brief TYPE B re-check online (web search, 2026-09-30) and adds one row, Navy Tycoon. M5b changes no live loop, title, icon, keyword or zone layout, because it is dark on live servers. Its board and friends panel serve routing; they are not a new loop.
>>>>>>> REPLACE

### P5 — Header: part budget line
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 221 in Workspace (world-builder, cycle 12: TOTAL PART COUNT 221 / 250; unchanged by cycle 13; state.json stats.total_parts 221). Cycle 14 (M5a) adds 85 in Workspace, for 306:
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (world-builder, cycle 14: TOTAL PART COUNT 306 / 320; state.json stats.total_parts 306). Cycle 15 (M5b) adds 0 parts to Workspace in Edit and 2 to ServerStorage (`WorldTemplates.VoyageBoard`). The board is cloned into Workspace only while `VoyagesLive` is true: +2 at run time on a lit server, +0 on a dark live server. The reserve drops from 210 to 208. Before cycle 14: 221 in Workspace (world-builder, cycle 12: TOTAL PART COUNT 221 / 250; unchanged by cycle 13; state.json stats.total_parts 221). Cycle 14 (M5a) adds 85 in Workspace, for 306:
>>>>>>> REPLACE

### P6 — Notes for the Game Master: cycle 15
<<<<<<< FIND
  - nothing changes for a live player: every live server stays a Harbor until M5g.
- **Decisions recorded.**
=======
  - nothing changes for a live player: every live server stays a Harbor until M5g.
- **Cycle 15 (M5b Harbors and friends)** (Build Order, "M5b Harbors and friends (cycle 15)"):
  - **World.** 0 Workspace parts in Edit. The world-builder builds a 2-part `ServerStorage.WorldTemplates.VoyageBoard`. MatchmakingService clones it into `Workspace.Map.HarborCove` only while `VoyagesLive` is true.
  - **Scripts:**
    - 5 new: MatchmakingService, TeleportPort, FriendsPort, HarborRegistry and CrewController;
    - 7 changed: Balance, Content, MatchmakingRules, Main, PlayerData, CargoService and HudController;
    - the ui-designer adds `CrewGui.UIAnimations`, for 45 in all.
  - **Remotes and data.** 4 new remotes, 11 in all. No schema change: PlayerSchema stays byte-identical.
  - **The Game Master:**
    - runs D0, W0, W2 and V1-V3, and the step-0 reads, in Edit;
    - runs sessions D (dark), V (lit), R (route on join) and B (BindToClose on a Studio DataStore);
    - sets and clears the new Edit-only attributes DevVoyagesDark, DevRouteOnJoin, DevFriendsJson, DevHarborId and DevTeleportScript, together with DevSeedJson, DevServerMode, DevDataMode and DevStoreTag.
  - **computer-player** runs two calls:
    - call H, the M1 + Fight regression, with `DevVoyagesDark = true` (live parity);
    - call V, "Voyages and friends walkthrough (M5b, cycle 15)".
  - **At step 8** the Game Master files the M5g live script entry (Build Order, step 8).
- **Decisions recorded.**
>>>>>>> REPLACE

### P7 — Changelog: Cycle 15 section
<<<<<<< FIND
- mirror-gate with no S0-S3, and PlayerSchema byte-identical.

## Originality Check
=======
- mirror-gate with no S0-S3, and PlayerSchema byte-identical.

## Cycle 15 (M5b Harbors and friends, TYPE B)
This is the second slice of M5 "Open Sea". M5a passed the quality gate and is STAGE BLOCKED on Aiden's Path B publish (#33). The current STAGED build is still v158, and mirror 14b is 8aab75b. Aiden's "continue" started the next_planned M5b row.

Four surveys and a verifier pass were checked against mirror 14b, this document, luau-notes, the gates' source (remote-audit.mjs, exploit-lint.mjs, schema-guard.mjs) and the Roblox docs. The surveys covered:
- the spec against the as-built code;
- the platform and testability;
- data, security and privacy;
- the experience and the UI.

The DECISION SUMMARY in gamemaster/reports/cycle-015/roblox-architect.md gives the disposition of each proposal and finding. The architect has no Studio access. Studio facts below are marked "(survey read)", and a cycle-15 read proves each one again before anything depends on it.

**Scope.** M5b keeps the whole core of friends routing:
- the route table;
- the three ports with Studio fakes;
- the registry behind a Memory adapter;
- the handoff that keeps the lock;
- the remotes;
- the panel and the board.

Every behaviour is provable with solo local Play, Studio-only DevHooks drills, pure tables and recording fakes:
- **Friends** are synthetic ids from the Edit-only `DevFriendsJson`. The Studio client never calls `GetFriendsOnlineAsync`, so none of Aiden's real friends reaches a drill, a capture or a report.
- **A second server** is modelled by the Memory registry. Its "remote harbors" are seeded, and refreshed the way real ones are.
- **A teleport** is the TeleportPort fake, driven by a script of per-attempt outcomes.
- **A harbor server** is a Studio server with the Edit-only `DevHarborId`.

**Moved to M5b2 (a new slice, before M5c): party routing.** This covers the `ReserveParty` outcome, party-member harbors from `SocialService:GetPartyAsync`, and a group teleport with per-member handoffs. A multi-member teleport needs two real players in one server, which solo Play cannot give. The route table stays complete for everything M5b executes. The M5g live script's party step is written as L9, and M5b2 finishes it.

**The live-safety contract.** The reviewer proves each point (Build Order step 4):
1. **One predicate.** Main computes `voyagesLive` once at boot and writes the boot-fixed `ReplicatedStorage.VoyagesLive`.
   - On a live server it is `OpenSeaEnabled == true`, which is false before M5g.
   - In Studio it is true unless the Edit-only `DevVoyagesDark` is true.
   - A dark server reads no Dev attribute.
2. **Remotes.** Each of the three client remotes runs exactly two statements first: the rate limit, then `if not _live then return end`.
3. **Route on join.** While dark, `MatchmakingService.onJoin` returns false as its first statement, with no yield and no port call. Main's join then runs `finishJoin`, which is today's joinData tail unchanged.
4. **Ports.** TeleportPort, FriendsPort and HarborRegistry each refuse while dark. Each resolves its engine service lazily, and only on a live server with the switch on.
5. **World.** The VoyageBoard stays in ServerStorage. CrewGui, VoyageCurtain and VoyageBeacon are Enabled false in Edit.
6. **Client.** CrewController returns before any web call or remote fire unless `VoyagesLive == true`. A missing attribute counts as dark (fail closed).
7. **PlayerData.** With no handoff in flight, the join, save and lock paths behave exactly as before. The PlayerData diff is additions only:
   - a Session field that stays nil;
   - one extra `handoff` condition each in update, canWrite, onHeartbeat and devSaveNow, a no-op while the field is nil;
   - four new functions and one dev op.
   - load, makeAcquireTransform, runSave, saveTransform, releaseBody, closeAll and markLost are byte-identical.

**Player data.** PlayerSchema and the stored record do not change: there is no SCHEMA_VERSION 3 and no migration.
- The freeze lives in session memory (`session.handoff`) and in the player attribute `Handoff`.
- `_lock` keeps its shape, and no new top-level field is written.
- The one-time intro is session-only.

**The handoff** (PlayerData; Script Modifications, "Cycle 15"):
- It freezes writes and waits, bounded, for any running save.
- It then always writes once, keeping the lock. This also refreshes `_lock.at`, so a destination never finds a stale lock it could take outright.
- The teleport starts only when that write returned "saved".
- On success the existing protocol hands the lock over. PlayerRemoving's release writes the frozen snapshot and clears the lock, and the destination's Held poll acquires it at its next `LockPollSeconds`.
- It survives every failure case:
  - **a last-moment TeleportInitFailed:** endHandoff runs, and the lock was never released;
  - **two servers:** the second waits for the first's release;
  - **BindToClose:** the release writes the frozen snapshot;
  - **a crash:** the destination takes over after 25 s and loads the frozen snapshot;
  - **a rejoin loop:** reserved and VIP servers always Stay, and only a public open-sea server routes.
- Nothing can be duplicated, because nothing is writable between the snapshot and the departure.
- Every teleport-failure event is matched to its attempt, and `finish` runs at most once per hand, so finishJoin never runs twice.

**Decisions** (the report's DECISION SUMMARY lists every rejected proposal):
- **Access codes.** A reserved server cannot learn its own access code. The reserving server therefore writes `s_<privateServerId>` (and the reserver's own `u_` key) before it teleports. Codes never leave server memory: they never appear in a remote, an attribute, a log, a DevHooks string or TeleportData.
- **Berth cap.** A berth is claimed atomically on `h_<psid>` before any teleport into a friend's harbor. Max Players is shared by every server of the place, so this claim is the harbor's four-berth cap. A harbor that empties removes its keys.
- **The friend list** goes back to its own client only, through the server-to-client remote `Harbor_FriendList`. It carries userIds and free berths, never a code, and is never a Player attribute. `Harbor_Join` carries the list version, and versions come from one module-wide counter, so they never go backwards.
- **An ungraduated player who follows a verified friend** stays with that friend (route `Stay/FollowFriend`). Aiden's brief says friends land together, and M5c's Protected voyages already cover new players. Presence is checked before the harbor. A followed friend who is mid-handoff counts as heading to their harbor.
- **The freeze** is a separate `Handoff` attribute. DataState never reads "Saving", so the four client DataState readers never see a new edge.
- **Route on join** runs after the load and before markReady, the gift and the chart. A voyage that fails at join resumes them. A watchdog resume after a sent teleport skips the gift, so a daily gift is never claimed onto a rack that a late departure would destroy.
- **Live evidence** for M5g is `[HF-M5]` server-output lines, printed only while live, in fixed formats. Only the owner can read them (F9). PeekStore is Studio-only, and the store holds no save count.
- **The intro** is a session-scoped VoyageBeacon that waits its turn behind the Shipwright and Chart beacons. There is no toast and no saved flag.
- **Taps.** Every voyage send needs two taps, like a Shipwright buy. Normal-play refusals get a badge or a kind toast.
- **Quota.** The MemoryStore bucket scales with players: 40 + 80 × #Players units a minute, inside the 1000 + 120 × CCU experience quota.

**Counts:**
- Workspace in Edit: 306, unchanged. ServerStorage: +2 (the template).
- Scripts: 39 → 44, and 45 with the ui-designer's UIAnimations.
- Remotes: 7 → 11.
- No schema change. Content gains 5 Messages rows (31-35) and the `Voyages` table.

**Proof:**
- D0, W0, W2 and V1-V3 in Edit (the pure tables, Balance and Content);
- session D (dark, with remote spam);
- session V (lit: the list, the handoff freeze, fake teleports, claims, expiry, the bucket, the harbor boot);
- session R (route on join through NextJoinFacts, with the watchdog and the resume);
- session B (BindToClose during a handoff, on a Studio DataStore);
- computer-player call H under `DevVoyagesDark = true` (live parity) and call V (the lit panel walkthrough);
- mirror-gate with no S0-S3 and no R1-R3, and PlayerSchema byte-identical.

The real TeleportService, MemoryStore, IsFriendsWith and platform-follow paths are proven only by Aiden's M5g live script.

## Originality Check
>>>>>>> REPLACE

### P8 — Originality table: Navy Tycoon row
<<<<<<< FIND
Its outposts are shops |
=======
Its outposts are shops |
| Navy Tycoon (web search 2026-09-30; "Roblox's largest naval warfare tycoon", teams of 5) | Build a harbor base tycoon, grow a fleet, fight in teams | One steerable ship is the base, and it can never be taken. There is no fleet or team war; the only loss is unbanked cargo | No "Navy", "Tycoon", "fleet" or "warfare". The icon shows one voxel sloop with cargo | A solo harbor and a buoy course, then isles and outposts, not team harbor plots |
>>>>>>> REPLACE

### P9 — Originality verdict: cycle-15 note
<<<<<<< FIND
It keeps the verdict: ours has no creatures and no shop loop, and its only loss is unbanked cargo.
=======
It keeps the verdict: ours has no creatures and no shop loop, and its only loss is unbanked cargo. The cycle-15 re-check adds Navy Tycoon, a team fleet tycoon. The verdict stands: our base is one ship, and M5b's routing is invisible to a live player until M5g.
>>>>>>> REPLACE

### P10 — Content Label: the friends panel
<<<<<<< FIND
- **No free-form text or drawing.** Players never name ships: the NamePlate shows the Roblox display name. Crew invites are pick-from-list, and TextChatService is the only chat.
=======
- **No free-form text or drawing.** Players never name ships: the NamePlate shows the Roblox display name. Crew invites are pick-from-list, and TextChatService is the only chat.
  - [cycle 15, M5b] The friends panel shows only the platform's DisplayName and headshot for a verified friend. The client takes them from its own `GetFriendsOnlineAsync`, and only on a live server. The panel has no TextBox, and no toast names a player. Studio uses synthetic names ("Tester A") and a 👤 glyph.
  - The server treats the hint as untrusted. It verifies friendship only; it cannot apply a friend's Roblox online-visibility or "who can join me" settings (WAITING ON AIDEN, cycle 15).
>>>>>>> REPLACE

### P11 — Service tree: the M5b services
<<<<<<< FIND
    MatchmakingRules        (ModuleScript) [cycle 14, M5a]  pure: modeFor (the server mode, once at boot); [M5b] route (friends routing)
    MatchmakingService      (ModuleScript) [M5b]  routing on join, Voyage_Request, Harbor_FriendHint, Harbor_Join, the teleport handoff; dark on live servers until M5g
    TeleportPort            (ModuleScript) [M5b]  the only TeleportService caller; a recording Studio fake with failure injection
    FriendsPort             (ModuleScript) [M5b]  IsFriendsWithAsync, cached per pair; a Studio fake seeded from DevFriendsJson
    HarborRegistry          (ModuleScript) [M5b]  the MemoryStore harbor registry (the second store module), behind a Memory adapter in Studio
=======
    MatchmakingRules        (ModuleScript) [cycle 14, M5a]  pure: modeFor (the server mode, once at boot); [cycle 15, M5b] voyagesLive, graduated, route, needsFollowFacts, cleanHint, teleportRetry
    MatchmakingService      (ModuleScript) [cycle 15, M5b]  route on join (Main.joinData), Voyage_Request, Harbor_FriendHint, Harbor_Join, Harbor_FriendList, the VoyageBoard clone and VoyagePrompt, the handoff runner and watchdog, the Graduated and VoyageOpen attributes, [HF-M5] evidence lines; dark on live servers until M5g
    TeleportPort            (ModuleScript) [cycle 15, M5b]  the only TeleportService file (ReserveServerAsync, TeleportAsync, TeleportInitFailed); a recording Studio fake driven by a per-attempt script
    FriendsPort             (ModuleScript) [cycle 15, M5b]  the only IsFriendsWithAsync file, cached per pair for Friends.CacheSeconds; a Studio fake seeded from DevFriendsJson
    HarborRegistry          (ModuleScript) [cycle 15, M5b]  the only MemoryStoreService file: hash map HoldFastHarbors_v1 (s_/h_/u_ keys, the atomic berth claim), the second store module; always a Memory adapter in Studio
>>>>>>> REPLACE

### P12 — Service tree: ServerStorage.WorldTemplates and the new Dev attributes
<<<<<<< FIND
(Folder, cycle 11 build only; destroyed in the step-8 pre-flight, never staged) [M4]
=======
(Folder, cycle 11 build only; destroyed in the step-8 pre-flight, never staged) [M4]
  WorldTemplates            (Folder) [cycle 15, M5b]
    VoyageBoard             (Model, Atomic; Board + Frame, 2 parts) [cycle 15]  cloned into Workspace.Map.HarborCove by MatchmakingService only while VoyagesLive; never in Workspace in Edit
  (Edit-only test attributes [cycle 15]: DevVoyagesDark (boolean: a lit Studio runs the live-dark path), DevRouteOnJoin (boolean: Studio routes on join), DevFriendsJson (string: the synthetic friends and remote harbors), DevHarborId (string: this Studio server acts as the reserved harbor with that PrivateServerId), DevTeleportScript (string: the TeleportPort fake's opening script). Each is read once at boot, only under RunService:IsStudio() and only on a lit server (DevVoyagesDark by Main, the rest by MatchmakingService), and D0 counts it)
>>>>>>> REPLACE

### P13 — Service tree: remotes
<<<<<<< FIND
    Voyage_Request          (RemoteEvent) [M5b]
    Harbor_FriendHint       (RemoteEvent) [M5b]
    Harbor_Join             (RemoteEvent) [M5b]
=======
    Voyage_Request          (RemoteEvent) [cycle 15, M5b]  fired only by CrewController (GoButton, second tap); created in the same build as its handler (R1)
    Harbor_FriendHint       (RemoteEvent) [cycle 15, M5b]  fired only by CrewController (on each DataState edge to Ready, and on a panel open)
    Harbor_Join             (RemoteEvent) [cycle 15, M5b]  fired only by CrewController (a friend tile, second tap)
    Harbor_FriendList       (RemoteEvent) [cycle 15, M5b]  server -> client only (FireClient to the one player); no OnServerEvent handler (the Ui_Notify pattern)
>>>>>>> REPLACE

### P14 — Service tree: ReplicatedStorage attributes
<<<<<<< FIND
  (attributes ServerMode: string = "Harbor" [M1], fixed at boot from cycle 14 (Main, MatchmakingRules.modeFor; ShipRegistry caches it, and the attribute is its replica for clients); ServerModeReason: string [cycle 14])
=======
  (attributes ServerMode: string = "Harbor" [M1], fixed at boot from cycle 14 (Main, MatchmakingRules.modeFor; ShipRegistry caches it, and the attribute is its replica for clients); ServerModeReason: string [cycle 14]; VoyagesLive: boolean [cycle 15] (Main, MatchmakingRules.voyagesLive; fixed at boot and restored on change; false on every live server before M5g); DevFriendNames: string [cycle 15, Studio only] (MatchmakingService writes a JSON list of {id, name} from DevFriendsJson under IsStudio on a lit server; never on a live server))
>>>>>>> REPLACE

### P15 — Service tree: StarterGui
<<<<<<< FIND
  CrewGui [M5]   ShopGui [M6]   (ScreenGuis)
=======
  CrewGui                   (ScreenGui, ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 5) [cycle 15, M5b]  VoyagePanel (Header, VoyageRow, FriendsRow), CrewController (LocalScript), UIAnimations (ui-designer); M5d adds the crew list
  VoyageCurtain             (ScreenGui, ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 20) [cycle 15]  the "Setting sail" cover while the Handoff attribute reads "Sailing"; driven by CrewController
  VoyageBeacon              (BillboardGui, ResetOnSpawn false, Enabled false) [cycle 15]  the "⛵" landmark over the VoyageBoard (session-scoped intro); driven by CrewController; 0 parts
  ShopGui [M6]   (ScreenGui)
>>>>>>> REPLACE

### P16 — Service tree: Workspace.Map.HarborCove
<<<<<<< FIND
    HarborCove              (Folder) [M1]  [cycle 12] + ChartBoard (Model, Atomic: Board, Frame); [cycle 14, M5a] + Pier2, Pier3 (Folders), Berth5-8, LampPost5-8, HarborSafeZone
=======
    HarborCove              (Folder) [M1]  [cycle 12] + ChartBoard (Model, Atomic: Board, Frame); [cycle 14, M5a] + Pier2, Pier3 (Folders), Berth5-8, LampPost5-8, HarborSafeZone; [cycle 15, M5b] + VoyageBoard at run time only (a clone of ServerStorage.WorldTemplates.VoyageBoard, parented by MatchmakingService only while VoyagesLive)
>>>>>>> REPLACE

### P17 — Scripts Detail: MatchmakingRules bullet
<<<<<<< FIND
  - `route(facts)` joins it in M5b.
=======
  - [cycle 15, M5b, built this cycle] `voyagesLive`, `graduated`, `route`, `needsFollowFacts`, `cleanHint` and `teleportRetry` join it. They are pure, with no require and no engine call. The code is in Script Modifications, "Cycle 15".
>>>>>>> REPLACE

### P18 — Scripts Detail: MatchmakingService block, part 1 (dark rule)
<<<<<<< FIND
- **MatchmakingService** [M5b]:
  - **Dark until M5g.** On a live server (`IsStudio()` false) while `Server.OpenSeaEnabled` is not exactly true:
    - Voyage_Request, Harbor_FriendHint and Harbor_Join refuse silently, right after the rate limit;
    - route-on-join returns Stay;
    - no TeleportPort, HarborRegistry or FriendsPort call is made.

    In Studio every path runs against the fakes. The reviewer greps that each handler checks this before any yielding call.
=======
- **MatchmakingService** [M5b, cycle 15]. Script Modifications, "Cycle 15", has every function, state table and check order.
  - **Dark until M5g, by one predicate.** Main computes `MatchmakingRules.voyagesLive({isStudio, openSeaEnabled, devDark})` once, at boot step 4b. It writes `ReplicatedStorage.VoyagesLive` (fixed; restored on change) and passes the value to `MatchmakingService.init`. While the value is false:
    - Voyage_Request, Harbor_FriendHint and Harbor_Join each run exactly two statements first: `if not RateLimiter.allow(player, <name>) then return end` on the raw payload, then `if not _live then return end`. Nothing comes before them: no type check, no toast, no warn.
    - `onJoin` returns false as its first statement. It does not yield or call a port, and Main's join runs exactly as before.
    - TeleportPort, FriendsPort and HarborRegistry refuse at their own entry points. Each resolves its engine service lazily, only when live and not in Studio.
    - Nothing new happens on the server:
      - no Dev attribute is read and no VoyageBoard is parented;
      - no player attribute is written (Graduated, VoyageOpen, Handoff);
      - no fake is seeded, no DevFriendNames is written and nothing is printed.
    - CrewController returns before `GetFriendsOnlineAsync`, `GetUserThumbnailAsync` or any FireServer. CrewGui, VoyageCurtain and VoyageBeacon stay Enabled false.

    In Studio every path is lit and runs against the fakes, unless the Edit-only `DevVoyagesDark` is true. With it set, a Studio Play runs the live-dark path end to end (session D and call H).
>>>>>>> REPLACE

### P19 — Scripts Detail: MatchmakingService block, part 2 (the design as built in M5b)
<<<<<<< FIND
  - **Routing is decided at join, never on a platform follow.** A reserved harbor can be reached only by a teleport that carries its access code. `MatchmakingRules.route(facts)` returns one of `Stay`, `ReserveSolo`, `JoinHarbor(index)` or `ReserveParty(members)`. Its facts are plain values:
    - the mode, and whether the server is a VIP server;
    - derived graduation;
    - `Player.FollowUserId`;
    - the `Player.PartyId` members (`SocialService:GetPlayersByPartyId`);
    - verified friend harbors and their free berths (at most 4, `HarborBerthOrder`).
  - **Friends.** The client sends a hint list (`Harbor_FriendHint`) of up to 20 online friends from `GetFriendsOnlineAsync`, which only the LocalPlayer can call.
    - The server verifies each id through `FriendsPort` (`Player:IsFriendsWithAsync` in pcall, off the handler path, cached per pair) and reads `HarborRegistry`.
    - `Harbor_Join(index)` names an index into the server's verified list, never an id or a code.
  - **`HarborRegistry`** is a MemoryStore hash map, `HoldFastHarbors_v1`.
    - It holds one key, `u_<userId>`, per player currently in a reserved harbor, mapped to `{code, freeBerths, at}`. Every member of one harbor points at that harbor's code, so a friend of any member (host, party member or visitor) can find it.
    - Only the harbor server holding those players writes their keys. It refreshes them every 60 s with a 180 s expiry, and removes a member's key when that member leaves.
    - Studio uses a Memory adapter. The docs say "The data in MemoryStoreService is isolated between Studio and production" (Memory stores, Sources), so even a real Studio call could not touch the live registry.
    - It is the second store module. The reviewer and decisions.md record the exception, and a grep keeps HarborRegistry the only file that names MemoryStoreService.
  - **`TeleportPort`** is the only caller of TeleportService (`ReserveServerAsync`, then `TeleportAsync` with `ReservedServerAccessCode`), with bounded retries on `TeleportInitFailed`.
    - Under `RunService:IsStudio()` it never calls TeleportService. It records each request and can inject a failure through DevHooks.
  - **The lock is never released before a teleport.**
    - `PlayerData.beginHandoff` freezes writes (DataState "Saving") and makes one save that keeps the lock.
    - `endHandoff` unfreezes after a failed teleport.
    - PlayerRemoving releases as it does today. The destination's load takes the lock at its next `Data.LockPollSeconds` poll.
  - **Graduation is derived, never stored:** `tutorialComplete and fightComplete and stats.voyagesBanked >= Graduation.MinBankedVoyages`. The v2 `graduated` field stays unwritten.
  - **Voyages and VIP servers.**
    - A VIP server never bounces a player.
    - An ungraduated player on a public open-sea server is routed to a harbor: their own solo harbor, or a friend's.
    - A voyage needs an empty rack.
    - Any failure fails closed: the player stays where they are.
  - **Proof (M5b):**
    - a pure route decision-table drill;
    - fake-port drills;
    - handoff drills through SeedLock and PeekStore;
    - the Harbor regression.
    - The live proof belongs to M5g. M5b writes its step-by-step live script, with each step's proving read: `ServerMode`/`ServerModeReason` on the destination, the player's `DataState`, the PeekStore lock owner and save count, and the `Ui_Notify` shown after a failed teleport.
=======
  - **Routing is decided at join. A platform follow is one input to it, never trusted on its own.** A reserved harbor can be reached only by a teleport that carries its access code, and only a server holds a code.
    - `MatchmakingRules.route(facts)` returns (`Stay` | `ReserveSolo` | `JoinHarbor`, reason). The table is under Script Modifications, "Cycle 15", MatchmakingRules. Its rows, in order:
      1. dark → Stay/Dark;
      2. Studio without `DevRouteOnJoin` → Stay/StudioOff;
      3. not OpenSea → Stay/Harbor (every reserved, Disabled and Studio-Harbor server);
      4. VIP → Stay/Vip;
      5. not writable (the load was not New or Loaded) → Stay/NotSaving;
      6. a verified-friend follow to a friend present here → Stay/FollowFriend;
      7. a verified-friend follow into a registered harbor with a free berth → JoinHarbor/FollowHarbor;
      8. graduated → Stay/Graduated;
      9. otherwise → ReserveSolo/Ungraduated.
    - MatchmakingService makes the follow calls (FriendsPort, HarborRegistry) only when `needsFollowFacts` says the cheap first pass could still change. So a Harbor, VIP, NotSaving or dark server never calls a port at join.
    - The follow gather has a `Voyage.JoinFactsSeconds` deadline. A missing fact counts as absent.
    - A followed friend who is present but mid-handoff counts as heading to their target harbor.
    - `Player.FollowUserId` is never the only path: the friends panel reaches the same harbor without it. Platform follow into a reserved server is platform-controlled (M5g step L4b).
    - Party facts and `ReserveParty` → M5b2.
  - **Friends.**
    - The hint comes from the client:
      - live: its own `GetFriendsOnlineAsync`, entries in this place only, at most `Harbors.MaxHintIds`;
      - Studio: the synthetic ids of `ReplicatedStorage.DevFriendNames`.
    - The server treats the hint as untrusted:
      - it validates it with `MatchmakingRules.cleanHint`;
      - it verifies each id through `FriendsPort.isFriend`, off the handler path, one job per player. That is IsFriendsWithAsync in pcall, cached per pair for `Friends.CacheSeconds`; an error counts as "not a friend";
      - it reads `HarborRegistry.memberHarbor` for verified ids only.
    - It keeps the list in `_verified[player]`. It sends only `(listVersion, {{userId, freeBerths}})` through `Harbor_FriendList:FireClient`, never as a Player attribute. Friends already in this server are left out.
    - `Harbor_Join(friendIndex, listVersion)` names an index into that player's own list. A stale version answers FriendHarborGone and re-sends the list.
  - **`HarborRegistry`** is a MemoryStore hash map, `Harbors.MapName` "HoldFastHarbors_v1".
    - **Keys.** Every value carries `v = 1`. A reader treats any other shape, or an `at` older than `Harbors.FreshSeconds`, as absent.
      - `s_<psid>` → `{v, psid, code, at}`. The **reserving** server writes it before TeleportAsync, together with the reserver's own `u_` key, because a reserved server cannot learn its own code. The harbor server reads `s_<game.PrivateServerId>` at boot, for up to `Harbors.BootFindSeconds` with backoff, and refreshes it from then on. If it is not found, the harbor runs unlisted: it writes nothing, and friends cannot find it.
      - `h_<psid>` → `{v, members, claims = {[userIdString] = expiresAt}, at}`. The berth claim is one `UpdateAsync`. Its transform cancels (returns nil) when `members` plus the unexpired claims reach `#World.HarborBerthOrder` (4). A claim lasts `Harbors.ClaimSeconds`, and the harbor prunes it when that player arrives. Max Players is shared by every server of the place, so this claim is the harbor's four-berth cap.
      - `u_<userId>` → `{v, psid, at}`. A listed harbor writes one for each player present, every `Harbors.RefreshSeconds`, with `Harbors.ExpirySeconds` expiry, and removes it when the player leaves. When the last member leaves, the harbor also removes its `s_` and `h_`.
    - **Calls.** Every call is written `pcall(map.X, map, ...)` inside a bounded retry (E4). A per-server token bucket of `Harbors.BaseUnitsPerMinute + Harbors.UnitsPerPlayerPerMinute × #Players` (Get, Set and Remove cost 1 unit, Update 2) fails closed when empty.
    - **Failures.** Every error, timeout or empty bucket means "absent": route Stays, the list is empty, and a join answers FriendHarborGone.
    - **Studio** always uses the Memory adapter. The docs say "The data in MemoryStoreService is isolated between Studio and production" (re-checked 2026-09-30). No drill needs a real Studio call, and none is made.
    - **Second store module.** The reviewer signs it off, decisions.md records the exception, and a grep keeps HarborRegistry the only file that names MemoryStoreService.
  - **`TeleportPort`** is the only file that names TeleportService.
    - It makes exactly three engine calls:
      - `ReserveServerAsync(game.PlaceId)`, which returns the code and the PrivateServerId;
      - `TeleportAsync(game.PlaceId, players, options?)`, with `ReservedServerAccessCode` for a harbor and no options for the open sea;
      - one `TeleportInitFailed` connection.
    - Retries follow the pure `MatchmakingRules.teleportRetry`:
      - Failure and Flooded retry with the same code, up to `Teleport.MaxAttempts`, after `Teleport.RetryBackoffSeconds` (Flooded after `FloodedBackoffSeconds`);
      - IsTeleporting is ignored;
      - everything else is final;
      - a TeleportAsync that throws counts as Failure.
    - Each attempt counts at most one failure. A failure event that does not match the live hand's attempt in flight is ignored.
    - A watchdog ends a handoff that neither leaves nor fails. It fires after `Voyage.HandoffTimeoutSeconds` (45, above `Data.LockWaitSeconds`), and only while the player is still in the server.
    - Under `RunService:IsStudio()` it never touches TeleportService:
      - it records each attempt without the code (`code=ok|bad` only);
      - a per-attempt script (`Succeed` | `Throw` | `FailInit:<TeleportResult name>`) drives the outcome through the same handler the real signal feeds.
    - No TeleportData is ever sent, and `GetJoinData` and `TeleportData` are never read.
  - **The lock is never released before a teleport** (`PlayerData.beginHandoff`/`endHandoff`; the changelog "Cycle 15" gives the failure cases):
    - `beginHandoff` refuses unless the session is resolved, writable, New or Loaded, and not releasing, leaving, already handing off or closing.
    - It sets `session.handoff` and the player attribute `Handoff = "Sailing"`. From then on, update and canWrite refuse, and no autosave starts.
    - It waits up to `Voyage.HandoffSaveWaitSeconds` for a running save.
    - It then always writes once, with runSave's lock-keeping transform, and returns true only on "saved".
    - `endHandoff` clears both the field and the attribute. It never touches the store, the lock or DataState.
    - PlayerRemoving's release and BindToClose's closeAll are unchanged, and they write the frozen snapshot.
  - **Graduation is derived, never stored:** `MatchmakingRules.graduated(tutorialComplete, fightComplete, stats.voyagesBanked, Graduation.MinBankedVoyages)`, read from `PlayerData.get`.
    - The server publishes it as the player attribute `Graduated`, only while live:
      - at join;
      - on every `ChestsBanked` change;
      - on every VoyagePrompt open.
    - BankService is untouched.
    - The v2 `graduated` field stays unwritten, and nothing reads it (a reviewer grep).
  - **Voyages.** The `Content.Voyages` row whose `FromMode` equals this server's mode decides the destination:
    - Harbor → the open sea (graduated only);
    - the open sea → your own solo harbor.

    Every voyage needs all of these:
    - the player standing at the board (`_openAt` and `Voyage.MaxDistance`, checked fresh);
    - no chest in any holder (`CargoService.hasAny`, else BankFirst; checked again after the freeze);
    - in OpenSea mode, the ship inside a SafeZone (else MoorFirst);
    - a writable Ready session (else NotSavingVoyage);
    - no handoff in flight;
    - the per-session cap and the fail cooldown.

    A VIP server never bounces a player, and a reserved server always Stays at join, so nothing loops. Any failure fails closed: the player stays where they are, unfrozen, with one kind toast.
  - **Codes and ids.** No remote ever accepts a code or an id to teleport to: the client names an index into the server's own list. A code lives only in TeleportPort, HarborRegistry and MatchmakingService server memory. It never appears in an attribute, a remote payload, a print, a DevHooks string or TeleportData.
  - **Evidence for M5g.** While live, MatchmakingService and HarborRegistry print one `[HF-M5]` line per event. The fixed formats are in Script Modifications, "Cycle 15", MatchmakingService. Only the owner can read server output (F9 > Log > Server). No line carries a code.
  - **Proof (M5b):**
    - the pure tables V1-V2;
    - sessions D, V, R and B (the Game Master's drills);
    - computer-player call H under `DevVoyagesDark`, and call V.
    - The live proof belongs to M5g: "The M5g live script" at the end of PLAY-TEST WALKTHROUGH.
>>>>>>> REPLACE

### P20 — Data Flow: the M5b rows
<<<<<<< FIND
| Voyage_Request [M5b] | RemoteEvent | client -> server | `destinationIndex` (into `Content.Voyages`: 1 OpenSea, 2 Harbor) | 1) rate limit 2) dark: on a live server (`IsStudio()` false) with `Server.OpenSeaEnabled` not exactly true, refuse silently 3) integer in range 4) character guard 5) OpenSea needs derived graduation 6) the caller is the captain or solo 7) not carrying, and the rack empty (`CargoCount == 0`, else `Ui_Notify(BankFirst)`) 8) own ship moored in the harbor, or no ship; not Sinking 9) `PlayerData.canWrite` 10) not already handing off. The M5b cycle writes the final row | `PlayerData.beginHandoff` (one lock-keeping save), then `TeleportPort.teleport` (with the reserved code for a Harbor). A failed teleport runs `endHandoff`. The lock is never released before a teleport (cycle 14 decision) |
| Harbor_FriendHint [M5b] | RemoteEvent | client -> server | up to 20 friend userIds, a hint from the client's `GetFriendsOnlineAsync` | 1) `RateLimiter.allow(player, "Harbor_FriendHint")` 2) dark check (as Voyage_Request 2) 3) a table of at most 20 whole positive numbers, none of them the caller 4) each id verified on the server through `FriendsPort` (`IsFriendsWithAsync` in pcall, off the handler path, cached per pair) and `HarborRegistry`. Silent on failure | the server's own verified friend-harbor list for this player, in index order. The client never learns a code |
| Harbor_Join [M5b] | RemoteEvent | client -> server | `friendIndex` (into the server's verified list) | 1) rate limit 2) dark check (as Voyage_Request 2) 3) integer in range 4) the entry is still verified and fresh 5) that harbor has a free berth (at most 4) 6) Voyage_Request's checks 4-10 | the handoff, then `TeleportPort.teleport` with that harbor's code. A full or gone harbor answers `Ui_Notify(FriendHarborGone)` |
=======
| Voyage_Request [cycle 15, M5b] | RemoteEvent | client -> server | `destinationIndex: number` (into `Content.Voyages`: 1 OpenSea, 2 Harbor); extra arguments ignored | In order: 1) `RateLimiter.allow(player, "Voyage_Request")` on the raw payload 2) `if not _live then return end` (both before anything else) 3) `typeof == "number"`, `x == x`, `x % 1 == 0`, in `1..#Content.Voyages` 4) `row.FromMode == ShipRegistry.serverMode()` 5) `row.NeedsGraduation` → the server's own `graduatedOf(player)` 6) the voyage checks (canVoyage): character guard, alive, `SeatPart == nil`; `_openAt[player]` exists and the root is within `Voyage.MaxDistance` of that Board now; `PlayerData.isClosing()` false; no `_hand[player]`; under `Voyage.MaxPerSession` and past `_failUntil` (else `Ui_Notify(VoyageFailed)`); `CargoService.hasAny(player)` false (else `Ui_Notify(BankFirst)`); own ship not Sinking, and in OpenSea mode inside a SafeZone (else `Ui_Notify(MoorFirst)`); `PlayerData.canWrite(player)` (else `Ui_Notify(NotSavingVoyage)`). Silent unless noted. Every refusal after 2) records `_refused[player]` | close the panel, then `task.spawn(runVoyage)`: `PlayerData.beginHandoff` (one lock-keeping save), the `hasAny` re-check, then OpenSea: `TeleportPort.teleport({player}, Public)`; Harbor: `TeleportPort.reserve()`, `HarborRegistry.announce(psid, code, userId)`, then the reserved teleport. Retries by `MatchmakingRules.teleportRetry`; a final failure or the watchdog runs `endHandoff`, the fail cooldown and one toast (VoyageFailed). The lock is never released before a teleport |
| Harbor_FriendHint [cycle 15, M5b] | RemoteEvent | client -> server | `ids: {number}`, the client's own online friends in this place (live), or the DevFriendNames ids (Studio) | 1) `RateLimiter.allow(player, "Harbor_FriendHint")` (30 s) 2) `if not _live then return end` 3) no hint job running for this player (a hint during a job is dropped, never queued) 4) `MatchmakingRules.cleanHint(ids, player.UserId, Harbors.MaxHintIds)`: a table; counted with a cap (the 21st key refuses); keys exactly 1..n; each value a whole number in 1..2^53, not the caller; duplicates dropped. Silent on failure | off the handler path: for each id not in this server, `FriendsPort.isFriend`, then `HarborRegistry.memberHarbor` for verified ids only; `_listSeq += 1`; `_verified[player] = {version = _listSeq, entries}`; `Harbor_FriendList:FireClient(player, version, {{userId, freeBerths}})`. Results are discarded if the player left. No code, psid, JobId or member list reaches the client |
| Harbor_Join [cycle 15, M5b] | RemoteEvent | client -> server | `friendIndex: number`, `listVersion: number` (both into the server's own list); extra arguments ignored | In order: 1) rate limit 2) `if not _live then return end` 3) `_verified[player]` exists 4) both whole numbers; `listVersion == list.version`, else `Ui_Notify(FriendHarborGone)` and re-send the current list; `friendIndex` in `1..#entries` 5) the voyage checks (canVoyage, as Voyage_Request 6) 6) `entry.freeBerths > 0`, else FriendHarborGone | close the panel, then `task.spawn(runVoyage, JoinHarbor)`: `FriendsPort.isFriend` again (a cached verdict up to `Friends.CacheSeconds` old) → `beginHandoff` → `HarborRegistry.resolveCode(psid)` (the `s_` value's psid must match) → the atomic `HarborRegistry.claim(psid, userId)` → the reserved teleport with that code. A refused claim, a gone code, or GameFull/GameEnded: `endHandoff`, unclaim, and FriendHarborGone |
| Harbor_FriendList [cycle 15, M5b] | RemoteEvent | server -> client | server sends `listVersion: number, entries: {{userId: number, freeBerths: number}}` (at most `Harbors.MaxHintIds`) | no OnServerEvent handler exists (R1 has nothing to audit). The client range-checks each field: version a whole number above the last seen, userId a whole number above 0, freeBerths a whole number in 0..4 | CrewController redraws the friend tiles in index order (`Friend<index>`). The DisplayName comes from the client's own online-friends data (live) or DevFriendNames (Studio) |
>>>>>>> REPLACE

### P21 — Data Flow: server-side prompts
<<<<<<< FIND
- M5: `StealPrompt`
=======
- [cycle 15, M5b] `VoyagePrompt` sits on the runtime `HarborCove.VoyageBoard.Board` and exists only while VoyagesLive. MatchmakingService binds it:
  1. `RateLimiter.allow(player, "VoyagePrompt")`;
  2. the character guard: alive, not seated;
  3. `BoardingService.inReach(root, Board, prompt.MaxActivationDistance)`.

  It then republishes `Graduated = graduatedOf(player)`, sets `_openAt[player] = Board` and sets the player attribute `VoyageOpen = true`, in that order, so the panel always opens on a fresh Graduated. The close poll (`Voyage.CheckHz`) clears both when the player is beyond `Voyage.MaxDistance`, has no character, or is AtHelm or AtCannon.
- M5c: `StealPrompt`
>>>>>>> REPLACE

### P22 — Data Flow: server -> client pushes for cycle 15
<<<<<<< FIND
    - the ship attribute `InSafeZone` (ShipController). It is written on player ships in OpenSea mode only, at `Ship.AttributeHz`, and never in Harbor mode.
  - later: `CrewShipId` [M5d];
=======
    - the ship attribute `InSafeZone` (ShipController). It is written on player ships in OpenSea mode only, at `Ship.AttributeHz`, and never in Harbor mode.
  - Cycle 15 (M5b). Each push has one server writer, and nothing is written while dark:
    - `ReplicatedStorage.VoyagesLive` (Main; written on dark servers too, as false);
    - `ReplicatedStorage.DevFriendNames` (MatchmakingService; Studio and lit only);
    - the player attributes `Graduated` (boolean, derived, never saved) and `VoyageOpen` (MatchmakingService);
    - `Handoff` ("Sailing" | nil; PlayerData only);
    - `Harbor_FriendList` to the one player;
    - `Ui_Notify` gains BankFirst, MoorFirst, FriendHarborGone, VoyageFailed and NotSavingVoyage (rows 31-35). No toast names a player.
  - later: `CrewShipId` [M5d];
>>>>>>> REPLACE

### P23 — Config: the M5b rows
<<<<<<< FIND
| RemoteCooldowns.Voyage_Request [M5b] | number | 2 | RateLimiter (MatchmakingService) | |
=======
| RemoteCooldowns.Voyage_Request / Harbor_Join [cycle 15, M5b] | number | 2 / 2 | RateLimiter (MatchmakingService) | one send per two-tap confirm; the voyage work runs off the handler path |
| RemoteCooldowns.Harbor_FriendHint [cycle 15, M5b] | number | 30 | RateLimiter (MatchmakingService), CrewController (panel-open re-hint after this + 1 s) | a 20-id hint costs up to 40 request units (a u_ read and an h_ read per verified friend). At one hint per 30 s that is at most 80 units a minute per player, which matches `Harbors.UnitsPerPlayerPerMinute`. GetFriendsOnlineAsync caches for 30 s too |
| RemoteCooldowns.VoyagePrompt [cycle 15, M5b] | number | 0.5 | RateLimiter (MatchmakingService) | prompt spam guard, as ShipwrightPrompt |
| Voyage.PromptMaxDistance / MaxDistance [cycle 15] | number | 8 / 14 | MatchmakingService | the stand point (21, 7.5, 248) is 3.8 studs from the Board. 14 = 8 + Prompts.ServerSlackStuds, so the panel never opens and closes at once (the Shipwright rule) |
| Voyage.CheckHz [cycle 15] | number | 4 | MatchmakingService | the panel close poll and the handoff watchdog |
| Voyage.OpenConfirmSeconds / ConfirmSeconds [cycle 15] | number | 1 / 3 | CrewController | the panel closes if VoyageOpen is not confirmed within 1 s. Two taps on one tile within 3 s send, so a stray tap never teleports |
| Voyage.HandoffSaveWaitSeconds [cycle 15] | number | 10 | PlayerData (beginHandoff) | the longest wait for a running save before the handoff gives up. withRetry's worst case is 3 × about 5 s plus 3 s of waits |
| Voyage.HandoffTimeoutSeconds [cycle 15] | number | 45 | MatchmakingService (watchdog) | above Data.LockWaitSeconds (25). A teleport that neither leaves nor fails unfreezes after this, and only while the player is still in the server |
| Voyage.CurtainMaxSeconds [cycle 15] | number | 50 | CrewController | visual only: the curtain drops after this whatever happens (above HandoffTimeoutSeconds) |
| Voyage.FailCooldownSeconds / MaxPerSession [cycle 15] | number | 10 / 10 | MatchmakingService | no new voyage for 10 s after a failed one (VoyageFailed again); at most 10 voyages per player per server session (a spam and loop guard) |
| Voyage.JoinFactsSeconds / HintWaitSeconds [cycle 15] | number | 5 / 5 | MatchmakingService (the follow gather at join) / CrewController (tiles stay non-interactive while a sent hint has no list yet) | a slow friends or registry call at join never holds a kid on Loading for more than 5 s (a missing fact counts as absent); a tap never races a list refresh |
| Voyage.BeaconPosition / BeaconMaxStuds / BeaconSizePx [cycle 15] | Vector3 / number / number | (21, 15, 252) / 400 / 56 | CrewController | 4 studs above the VoyageBoard roof (top Y 11); the ChartBeacon's size |
| Teleport.MaxAttempts [cycle 15] | number | 3 | MatchmakingService (MatchmakingRules.teleportRetry) | attempts per voyage, with the same access code each time. A kid waits behind the curtain: 3 attempts × backoff stays under about 15 s |
| Teleport.RetryBackoffSeconds / FloodedBackoffSeconds [cycle 15] | number | 2 / 5 | MatchmakingService | Failure retries after 2 s, Flooded after 5 s |
| Teleport.FakeInitDelaySeconds [cycle 15] | number | 1 | TeleportPort (Studio fake only) | a scripted TeleportInitFailed arrives this long after the attempt |
| Harbors.MapName [cycle 15] | string | "HoldFastHarbors_v1" | HarborRegistry (live only) | the MemoryStore hash map; versioned once |
| Harbors.RefreshSeconds / ExpirySeconds / FreshSeconds [cycle 15] | number | 60 / 180 / 90 | HarborRegistry | a listed harbor rewrites its keys every 60 s with a 180 s expiry. A value whose `at` is older than 90 s reads as absent |
| Harbors.ClaimSeconds [cycle 15] | number | 60 | HarborRegistry | a berth claim, and the reserver's announce-time `u_`, last this long unless the player arrives (then the harbor prunes the claim and owns the key) |
| Harbors.BootFindSeconds [cycle 15] | number | 30 | HarborRegistry | a new reserved server looks this long (backoff 1, 2, 4, 8, 15 s) for its `s_` key, then runs unlisted |
| Harbors.BaseUnitsPerMinute / UnitsPerPlayerPerMinute [cycle 15] | number | 40 / 80 | HarborRegistry | this server's request-unit bucket, refilled each minute to 40 + 80 × #Players (Get/Set/Remove 1, Update 2). Summed over servers it stays inside the experience quota of 1000 + 120 × CCU, because 40 × servers ≤ 40 × CCU. An empty bucket fails closed |
| Harbors.MaxHintIds [cycle 15] | number | 20 | MatchmakingService (cleanHint), CrewController | the largest hint |
| Harbors.RetryAttempts / RetryBaseSeconds / CloseSeconds [cycle 15] | number | 2 / 1 / 5 | HarborRegistry | two tries per call; BindToClose spends at most 5 s removing keys |
| Friends.CacheSeconds [cycle 15] | number | 60 | FriendsPort | one IsFriendsWithAsync verdict per pair lasts this long, and an error caches as "not a friend". An unfriend or a block takes effect within 60 s |
>>>>>>> REPLACE

### P24 — Config: remove the superseded hint/join cooldown row
<<<<<<< FIND
| RemoteCooldowns.Harbor_FriendHint / Harbor_Join [M5b] | number | 10 / 2 | RateLimiter (MatchmakingService) | one hint per 10 s (the client sends one at join and on a friends-list change); one join tap per 2 s; the yielding work runs off the handler path |
| RemoteCooldowns.StealPrompt [M5c]
=======
| RemoteCooldowns.StealPrompt [M5c]
>>>>>>> REPLACE

### P25 — Config: Graduation row
<<<<<<< FIND
| Graduation.MinBankedVoyages [M5] | number | 1 | MatchmakingRules (M5b) |
=======
| Graduation.MinBankedVoyages [cycle 15, M5b] | number | 1 | MatchmakingService (MatchmakingRules.graduated) |
>>>>>>> REPLACE

### P26 — Config: OpenSeaEnabled row
<<<<<<< FIND
| Server.OpenSeaEnabled [cycle 14, M5a] | boolean | false | Main (MatchmakingRules.modeFor); from M5b also MatchmakingService's dark check |
=======
| Server.OpenSeaEnabled [cycle 14, M5a] | boolean | false | Main only: MatchmakingRules.modeFor and, from cycle 15, MatchmakingRules.voyagesLive (Main passes the result to MatchmakingService.init and writes VoyagesLive) |
>>>>>>> REPLACE

### P27 — Content: Messages rows 31-35
<<<<<<< FIND
  - The map glyph in row 25 is the one the Build Order step-0a capture chooses
=======
  31. BankFirst "Bank your treasure first 🟡" [cycle 15] (MatchmakingService: a chest in any holder at a voyage).
  32. MoorFirst "Bring your ship home first ⚓" [cycle 15] (MatchmakingService: in OpenSea mode, your ship is outside every SafeZone).
  33. FriendHarborGone "That harbor is full now ⚓" [cycle 15] (MatchmakingService: a stale list, a full or gone harbor, a refused claim, a failed re-verify, or GameFull/GameEnded into a friend's harbor).
  34. VoyageFailed "Couldn't set sail. You're still here ⚓" [cycle 15] (MatchmakingService: a final teleport failure, the watchdog, the fail cooldown or the session cap).
  35. NotSavingVoyage "Voyages are paused: your progress isn't saving" [cycle 15] (MatchmakingService: `PlayerData.canWrite` false).
  - Rows 31-35 are appended at the end, so every earlier index is unchanged, and the client's range check grows with `#Content.Messages`. Measured at 14 px GothamBold (survey read), the widest is 302 px, which fits inside the Toast's 338 px. No row names a player.
  - The map glyph in row 25 is the one the Build Order step-0a capture chooses
>>>>>>> REPLACE

### P28 — Content: the Voyages table
<<<<<<< FIND
- `Voyages` [M5]: OpenSea, Harbor.
=======
- `Voyages` [cycle 15, M5b]. Rows are `{Id, DisplayName, Glyph, FromMode, NeedsGraduation}`, and the lookup is `VoyageIndex`:
  1. OpenSea, "Open sea", "🌊" (step-0a capture; fallback "⛵"), FromMode "Harbor", NeedsGraduation true
  2. Harbor, "Harbor", "🏠", FromMode "OpenSea", NeedsGraduation false
  - Content asserts at require time:
    - each FromMode is "Harbor" or "OpenSea", with exactly one row per FromMode;
    - each Glyph and DisplayName is a non-empty string;
    - NeedsGraduation is a boolean.
  - The panel's GoButton shows the one row whose FromMode equals `ServerMode`, and Voyage_Request refuses any other index.
>>>>>>> REPLACE

### P29 — Player Data: cycle 15
<<<<<<< FIND
  **Cycle 14 (M5a): PlayerSchema does not change, and I am sure.**
=======
  **Cycle 15 (M5b): PlayerSchema and the stored record do not change, and I am sure.**
  - **Where the handoff lives.** In the session (`session.handoff: number?`) and in the player attribute `Handoff`.
    - `_lock` keeps its shape `{id, at}`, with no marker, count or token.
    - No top-level field is written, and the intro is session-only.
    - The handoff's one write is runSave's existing lock-keeping write, so the stored shape is the one every autosave already writes.
  - **No new `PlayerData.update` caller.** MatchmakingService only calls `get`, `canWrite`, `beginHandoff`, `endHandoff` and `isClosing`, so the writer allowlist is unchanged.
    - PlayerData's own dev op `Handoff probe` runs update with a no-op mutator, and it joins the named Studio-only exceptions.
    - PlayerData stays the only writer of the Handoff attribute. Main's Studio-only devRejoin calls `PlayerData.endHandoff`.
  - **`graduated` stays false and unread**, because graduation is derived. A reviewer grep for a `.graduated` field access, excluding `MatchmakingRules.graduated(`, finds nothing.
  - **The PlayerData diff against 8aab75b is additions only:**
    - the Session field `handoff` (nil in newSession);
    - the frozen `HANDOFF` table;
    - `or session.handoff ~= nil` in update;
    - `and session.handoff == nil` in canWrite and onHeartbeat;
    - `or session.handoff ~= nil` in devSaveNow's busy test;
    - `handoff` in devSession's JSON;
    - beginHandoff, endHandoff, isClosing and devHandoff, plus one dev branch.

    load, makeAcquireTransform, runSave, saveTransform, releaseBody, release, closeAll, markLost and markReady are byte-identical.
  - **Proof:**
    - `git diff --stat 8aab75b -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing;
    - mirror-gate reports no S0-S3;
    - the handoff drills V5-V8, V11b and B1-B3.
  - No WAITING ON AIDEN entry is needed: nothing saved changes shape.

  **Cycle 14 (M5a): PlayerSchema does not change, and I am sure.**
>>>>>>> REPLACE

### P30 — World Layout: HarborCove part count
<<<<<<< FIND
  - [cycle 14, M5a] 77: Pier2 18, Pier3 18, Berth5-8 28, LampPost5-8 12 and HarborSafeZone 1 (HarborCove and Shore additions [M5a]).
=======
  - [cycle 14, M5a] 77: Pier2 18, Pier3 18, Berth5-8 28, LampPost5-8 12 and HarborSafeZone 1 (HarborCove and Shore additions [M5a]).
  - [cycle 15, M5b] The VoyageBoard's 2 parts, at run time only, while VoyagesLive is true. In Edit it sits in `ServerStorage.WorldTemplates`, so Workspace stays at 306.
>>>>>>> REPLACE

### P31 — World Layout: the VoyageBoard key object
<<<<<<< FIND
    - **Walkthrough stand point:** (6, 7.5, 222), 3.8 studs from the Board.
  - **`HarborCamera`**
=======
    - **Walkthrough stand point:** (6, 7.5, 222), 3.8 studs from the Board.
  - **`VoyageBoard`** [cycle 15, M5b] (Model, `ModelStreamingMode Atomic`), 2 parts. It is a clone of `HarborCove.ChartBoard` (ChartBoard.json, asset #15, union mode); there is no new voxel asset.
    - **Home:** `ServerStorage.WorldTemplates.VoyageBoard` (the Folder `WorldTemplates` is new). It is never in Workspace in Edit.
      - MatchmakingService clones it into `Workspace.Map.HarborCove` (name `VoyageBoard`) at init, only while VoyagesLive is true.
      - So a dark live Harbor shows no new object, and Workspace in Edit stays at 306.
    - **Pivot:** `CFrame.new(21, 4, 252)`, unrotated, on `Shore.BeachMain` (top Y 4), east of the pier foot. The Board faces -Z (`LookVector (0, 0, -1)`), toward the pier foot and the water.
      - **Footprint:** x 18..24, z 251..253, y 4..11. The Board centre is (21, 7.75, 251.75).
      - **Clearances** (survey read; step-0 W0 re-proves the box):
        - BeachUnderPier ends at x 12;
        - ShoreStubEast1-3 are in the water at x 38..42;
        - Boulder3 is at (100, 264).
        - The board is 6 studs clear of the pier lane (x ≤ 12), off the M1 route (north from the spawn) and off the swim route from the stubs to PierEntry (z 242..244).
      - **Flat distances:**
        - 28.8 studs from the HarborSpawn centre to the Board centre;
        - 24.6 studs from the pad's nearest corner, so VoyagePrompt (reach 8) never shows on the pad.
      - **Walking route** (about 35 studs): north along the pier deck to the pier foot (0, 7.5, 246), then east on BeachMain to the stand point. The straight line from the spawn crosses open water at x 12.6-14.7, z 241-243 (survey read): the deck ends at x 12, BeachMain starts at z 244, and Crate1 stands at x 8-10, z 243.
      - The board is behind a freshly spawned player (the spawn faces north). The VoyageBeacon is its landmark.
    - **`Board`** (the one box, 4 x 2.5 x 0.5): CanCollide false, CanQuery true, CanTouch false, Anchored.
      - Tags `VoyageBoard` and `Interactable` (`InteractKind = "Voyage"`). The clone keeps no `ChartBoard` tag.
      - SurfaceGui `VoyageGui`: Face Front, PixelsPerStud 50, LightInfluence 0.
        - It holds the TextLabel `VoyageLabel`: Text "⛵", GothamBold, TextScaled, TextColor3 #23262A, BackgroundTransparency 1, Pos (0.05, 0.22), Size (0.9, 0.7).
        - The text is static Edit text: no name, count or code. The clone carries no `ChartGui` and no `ChartPrompt`.
      - Child `VoyagePrompt`: ActionText "⛵ Voyage", ObjectText "", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 8 (`Voyage.PromptMaxDistance`; MatchmakingService re-applies it), RequiresLineOfSight false, attribute `AfterTreasure = true`.
        - It reuses the cycle-12 filter, so there is no new filter code.
        - It has no `OwnerOnly`.
    - **`Frame`** (the union): CanCollide true, collides as its box, CanTouch false, Anchored.
    - **Zone audit.** The audit lists `VoyageBoard.Board inside Frame` under `buried`, by design, like the ChartBoard. It does so only when a lit Studio session holds the clone; in Edit the audit sees nothing in Workspace.
    - **Walkthrough stand point:** (21, 7.5, 248), 3.8 studs from the Board.
    - **Character:** a painted voyage board on the sand.
    - **Life:**
      - ambient: the ⛵ beacon floats over it for a graduated kid until the first open this session;
      - reactive: "⛵ Voyage" opens your voyage panel.
  - **`HarborCamera`**
>>>>>>> REPLACE

### P32 — World Layout: HarborCove life line
<<<<<<< FIND
After your first bank, the ChartBoard offers "Take map", and on a returning day a 🗺 floats over it for you.
=======
After your first bank, the ChartBoard offers "Take map", and on a returning day a 🗺 floats over it for you. [cycle 15, M5b] A VoyageBoard on the east beach offers "⛵ Voyage" to a graduated kid, but only when the open-sea switch is on, or in Studio.
>>>>>>> REPLACE

### P33 — HarborSpawn: VoyageBoard note
<<<<<<< FIND
  - It stays hidden from every kid before TreasureComplete (`AfterTreasure`).
=======
  - It stays hidden from every kid before TreasureComplete (`AfterTreasure`).
- [cycle 15, M5b] The VoyageBoard exists at run time only while VoyagesLive is true. It stands at (21, 4, 252) on the beach, 28.8 studs (flat) from the spawn centre, behind and to the right of the spawn's facing. The walk to it goes by the pier foot (World Layout, VoyageBoard). Its prompt (reach 8) never shows on the pad, and `AfterTreasure` hides it before TreasureComplete.
>>>>>>> REPLACE

### P34 — Tags: the VoyageBoard row
<<<<<<< FIND
| SafeZone [cycle 14, M5a] | Part (HarborCove.HarborSafeZone, (520,200,560) at (0,52,120), Transparency 1, CanCollide/CanQuery/CanTouch false) | HarborCove (+ an apron per outpost at M5e) | 1 from cycle 14 (+2 at M5e) | — | the open-sea cannon zone from M5a (ShipRegistry.inSafeZone: CannonService, and ShipController's InSafeZone). From M5c: no steal, no splash and no player-ship damage inside | world-builder |
=======
| SafeZone [cycle 14, M5a] | Part (HarborCove.HarborSafeZone, (520,200,560) at (0,52,120), Transparency 1, CanCollide/CanQuery/CanTouch false) | HarborCove (+ an apron per outpost at M5e) | 1 from cycle 14 (+2 at M5e) | — | the open-sea cannon zone from M5a (ShipRegistry.inSafeZone: CannonService, and ShipController's InSafeZone). From M5c: no steal, no splash and no player-ship damage inside | world-builder |
| VoyageBoard [cycle 15, M5b] | Part (VoyageBoard.Board; CanCollide false, CanQuery true) | the template in ServerStorage.WorldTemplates; the runtime clone in HarborCove, only while VoyagesLive | 1 in Edit (the template); 2 on a lit server's server (template + clone); 1 on a client (ServerStorage does not replicate) | — (it also carries `Interactable` with InteractKind "Voyage") | the VoyagePrompt holder: MatchmakingService binds the clone's prompt; HudController scans it as it streams in (the AfterTreasure filter); CrewController adorns the beacon above it | world-builder (template); the clone keeps its tags |
>>>>>>> REPLACE

### P35 — Tags: cycle-15 attributes
<<<<<<< FIND
StudioInvalid, Reserved, Disabled, Vip or Public.

[cycle 12] Charts adds:
=======
StudioInvalid, Reserved, Disabled, Vip or Public.

[cycle 15, M5b] adds:
- **Interactable:** the template's `VoyageBoard.Board` (InteractKind "Voyage") joins the tag, so the count is 22 in Edit (21 before). A lit server has 23 on the server side while the clone exists.
- **Prompt:** `VoyagePrompt` carries the existing client filter `AfterTreasure = true`.
- **ReplicatedStorage:** `VoyagesLive: boolean` (Main) and, in Studio only, `DevFriendNames: string` (MatchmakingService).
- **Player attributes.** None is written while dark, and none is saved:
  - `Graduated: boolean` and `VoyageOpen: boolean` (MatchmakingService);
  - `Handoff: string?` ("Sailing" | nil; PlayerData only).

[cycle 12] Charts adds:
>>>>>>> REPLACE

### P36 — UI Brief: M5b voyages and friends UI
<<<<<<< FIND
streak or missed-day copy, and nothing is bought.

## Signature Moments
=======
streak or missed-day copy, and nothing is bought.

- **M5b voyages and friends UI (cycle 15).** Every GUI size is Scale, there is no TextBox, and the layout is landscape only. Nothing shows on a dark server: CrewController waits for `game.Loaded`, then returns before building anything unless `ReplicatedStorage.VoyagesLive == true`.
  ```
  CrewGui (ScreenGui; ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 5)          [cycle 15]
    CrewController   LocalScript
    VoyagePanel      Frame Pos (0.31,0.27) Size (0.48,0.69)   (the Shipwright panel's proven slot: x 0.31..0.79, y 0.27..0.96)
      Header         Frame Pos (0,0) Size (1,0.20)
        HeaderIcon   TextLabel "⛵" Pos (0.02,0) Size (0.18,1)
        StatusIcon   TextLabel "💾❌" Pos (0.22,0.1) Size (0.12,0.8), Visible false   (DataState not Ready)
        CloseButton  TextButton "X" (U+58) Pos (0.80,0) Size (0.20,1)   (0.138 of screen height)
      VoyageRow      Frame Pos (0,0.23) Size (1,0.36)
        GoButton     TextButton Text "" Pos (0,0) Size (0.49,1)   (about 0.235 x 0.25 of the screen)
          Glyph      TextLabel Pos (0.1,0.05) Size (0.8,0.6)   the Voyages row Glyph: "🌊" on a Harbor server, "🏠" at sea; "✓" + the glyph while armed
          NameLabel  TextLabel Pos (0,0.68) Size (1,0.3)   the row DisplayName ("Open sea" | "Harbor"); UITextSizeConstraint MinTextSize 14
          Badge      TextLabel Pos (0.68,0) Size (0.32,0.32), Visible false   "🧰" (cargo on board) or "⚓" (bring the ship home, OpenSea only)
          Dim        Frame Size (1,1), #23262A at 0.5, Active false, Visible false
          ConfirmRing Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false; one UIStroke (Border, amber #FFB43B)
        StayButton   TextButton Text "" Pos (0.51,0) Size (0.49,1)   closes the panel only
          Glyph      TextLabel "⚓" Pos (0.1,0.05) Size (0.8,0.6)
          NameLabel  TextLabel "Stay" Pos (0,0.68) Size (1,0.3); MinTextSize 14
      FriendsRow     Frame Pos (0,0.62) Size (1,0.36), Visible false   (shown only while the list has entries; no empty state)
        FriendsIcon  TextLabel "👥" Pos (0,0) Size (0.12,1)   (step-0a capture; fallback: hidden)
        FriendsList  ScrollingFrame Pos (0.12,0) Size (0.88,1), ScrollingDirection X, AutomaticCanvasSize X, ScrollBarThickness 6; UIListLayout Horizontal, Padding 0
          FriendTemplate TextButton Text "" Size (0.25,1), Visible false   (about 89 x 97 px at 844x390)
            Headshot   ImageLabel Pos (0.15,0.04) Size (0.7,0.56) + UIAspectRatioConstraint 1; Image "" (set only live, only for a userId > 0)
            Fallback   TextLabel "👤" Pos (0.15,0.04) Size (0.7,0.56)   (Studio and a failed thumbnail; step-0a capture; fallback: Text "" on a disc, BackgroundTransparency 0, UICorner 0.5)
            NameLabel  TextLabel Pos (0,0.62) Size (1,0.22), TextScaled false, TextSize 14, TextWrapped false, TextTruncate AtEnd   DisplayName only
            Berths     TextLabel Pos (0,0.84) Size (1,0.16)   "⚓ <free>"
            Dim        Frame Size (1,1), #23262A at 0.5, Active false, Visible false   (free berths 0)
            ConfirmRing Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false; one UIStroke (amber)
          <one clone per entry, named Friend<index> in list order>
  VoyageCurtain (ScreenGui; ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 20)   [cycle 15]  nothing interactive
    Backdrop    Frame Size (1,1), BackgroundColor3 #1E3A5F, Active true
    ShipGlyph   TextLabel "⛵" AnchorPoint (0.5,0.5) Pos (0.5,0.45) Size (0.2,0.2), SizeConstraint RelativeYY, TextScaled false, TextSize 64
    WaveGlyph   TextLabel "🌊🌊🌊" AnchorPoint (0.5,0.5) Pos (0.5,0.62) Size (0.4,0.1), TextScaled false, TextSize 40   (fallback: hidden)
  VoyageBeacon  BillboardGui (StarterGui sibling; ResetOnSpawn false, AlwaysOnTop true, Size UDim2.fromOffset(56,56), LightInfluence 0, Enabled false)   [cycle 15]
    Glyph       TextLabel "⛵" Size (1,1), BackgroundTransparency 1, TextScaled false, TextSize 48   (the ChartBeacon lesson: no TextScaled, no UITextSizeConstraint)
  ```
  - **Opening and closing** (the Shipwright pattern):
    - CrewController enables CrewGui on the local `ProximityPromptService.PromptTriggered` for a prompt named `VoyagePrompt`. It then keeps the panel open only while `VoyageOpen == true`: it closes if the server has not confirmed within `Voyage.OpenConfirmSeconds`, and whenever VoyageOpen turns false.
    - CloseButton and StayButton close it locally.
    - While it is open, CrewController disables the VoyagePrompt on this client, and re-enables it on close (the bug #31 pattern).
    - The panel closes on every send.
  - **Two taps.**
    - The first tap on GoButton or a friend tile shows its ConfirmRing. The Glyph becomes "✓" plus the destination glyph; a tile shows "✓" in NameLabel's place.
    - A second tap on the same tile within `Voyage.ConfirmSeconds` sends. Anything else, or the timeout, clears the ring.
    - Only `Activated` counts, so a drag on the ScrollingFrame never taps.
    - One send is in flight at a time: tiles are Interactable false until `Handoff` returns to nil or a toast arrives.
    - While a sent hint has no list yet, for at most `Voyage.HintWaitSeconds`, the friend tiles are Interactable false too, so a tap never races a list refresh.
  - **Pre-dim from replicated state.** The tile stays tappable, and the server still decides:
    - Badge "🧰" while `Carrying` or your ship's `CargoCount > 0`;
    - Badge "⚓" in OpenSea mode while your ship's `InSafeZone ~= true`;
    - StatusIcon while DataState is not Ready;
    - GoButton hidden when the row NeedsGraduation and `Graduated ~= true`;
    - a friend tile dimmed, and Interactable false, at free berths 0.
  - **The curtain.**
    - VoyageCurtain is Enabled while `Handoff == "Sailing"`, for at most `Voyage.CurtainMaxSeconds`. It covers the HUD during the freeze.
    - Its listener is connected before any DataState wait, so a handoff started at join (route on join, DataState still Loading) raises it too.
    - DataState never changes for a handoff. HudController, ShipwrightController, ChartController and ShipVisuals see no edge, and a failed teleport replays nothing.
    - ShipGlyph bobs gently; the bob is off under reduced motion.
  - **The beacon** (a session-scoped intro; no toast and no saved flag). VoyageBeacon is Enabled while all of these hold:
    - VoyagesLive;
    - `Graduated == true`;
    - DataState Ready;
    - the runtime `HarborCove.VoyageBoard` is present on this client;
    - the panel has not been opened this session;
    - neither `ShipwrightBeacon.Enabled` nor `ChartBeacon.Enabled` on this client, so it waits its turn behind the invitations of the first bank.

    Its adornee is a client Attachment, `VoyageBeaconPoint` under `workspace.Terrain`, at `Voyage.BeaconPosition` (0 parts). Its MaxDistance is `Voyage.BeaconMaxStuds`.
  - **Names and faces.**
    - Live: the DisplayName comes from this client's own `GetFriendsOnlineAsync` entry for that userId; a missing entry shows no name. The headshot comes from `Players:GetUserThumbnailAsync(userId, HeadShot, Size48x48)` in pcall.
    - Studio: names come from `ReplicatedStorage.DevFriendNames`, and the tile shows the 👤 Fallback. No real friend's name or face ever appears in a Studio capture.
    - A tile never shows a username, server id, code or member list.
  - **HudController** (0 new top-level locals):
    - it hides ActionButton, ReturnButton and GuideLayer while ShipwrightGui **or** CrewGui is Enabled;
    - it adds the `VoyageBoard` tag to its DigSpot/ChartBoard stream-in scan, so `AfterTreasure` hides the prompt before it can flash.
  - **Script-owned** (the ui-designer never touches these):
    - Enabled on all three guis;
    - Visible, Text and Interactable on Badge, StatusIcon, Dim, ConfirmRing, the Glyphs, NameLabels, Berths, Headshot.Image and Fallback;
    - the tile clones and their Size;
    - the beacon's properties;
    - the curtain bob.
  - **What the ui-designer styles:**
    - the panel, like the Shipwright's (#3A3F45 at 0.2, UICorner, UIStroke), in GothamBold with MinTextSize 14. FriendTemplate.NameLabel keeps TextSize 14, TextScaled false;
    - one `UIAnimations` LocalScript for CrewGui, for hover and press only. Friend tiles are re-cloned, so its `wired` table is weak-keyed (`setmetatable({}, { __mode = "k" })`);
    - the curtain's backdrop tone.

    It also checks, by arithmetic in Edit, "Tester A" (about 52 px) and a 20-character "WWWWWWWWWWWWWWWWWWWW" (about 280 px, truncated) against the 89 px tile, and the 5 new toasts against the Toast's 338 px.
  - **Touch targets:** GoButton and StayButton about 0.25 of screen height, CloseButton 0.138, a friend tile 0.248. All are clear of both CoreGui corners. Like the Shipwright's, the panel overlaps x 0.31..0.41 of the thumbstick band, with the same recorded fallback position.
  - **Glyphs:**
    - ⛵ 🏠 ⚓ 🧰 💾❌ ✓ 🟡 already render.
    - 🌊 (U+1F30A), 👥 (U+1F465) and 👤 (U+1F464) are new, and all are Emoji 6.0 or earlier. Each must pass the Build Order step-0a capture before it ships, with its recorded fallback.
    - Never use 🛟, 🪝, ✕ or a ZWJ flag.
  - **Kid safety:**
    - pick-from-list only: no TextBox, no player-written text, and no toast that names a player;
    - two taps before any teleport;
    - no timer, odds or pressure copy.
    - `SetTeleportGui` and a ReplicatedFirst arrival screen are deferred to M5g, because they cannot be tested in Studio.

## Signature Moments
>>>>>>> REPLACE

### P37 — Signature Moments: setting sail
<<<<<<< FIND
and the ChartBoard and the mounds (world-builder).

## Connection Point
=======
and the ChartBoard and the mounds (world-builder).

8. **Setting sail [cycle 15, M5b; live from M5g].**
   - **Trigger:** a second tap on a friend's tile, or on "🌊 Open sea", at the VoyageBoard.
   - **What happens:**
     - The panel closes, and the blue curtain rises with a bobbing ⛵ over three waves. Your progress is frozen and saved.
     - Moments later you are in your friend's harbor, or out on the open sea, with every doubloon you had.
     - If the sea says no, the curtain drops and "Couldn't set sail. You're still here ⚓" shows. You are where you stood, and nothing is lost.
   - **Aftermath:** friends play together, and a failed trip costs nothing.
   - **Built by:**
     - MatchmakingService, the ports and PlayerData's handoff (scripter);
     - CrewController and the curtain (scripter; the look is the ui-designer's);
     - the VoyageBoard template (world-builder).

## Connection Point
>>>>>>> REPLACE

### P38 — Connection Point and Script Modifications "Cycle 15"
<<<<<<< FIND
    - The dig clears the map. The compass then points Home through the existing `complete and cargo > 0` rule.

## Script Modifications
**Cycle 14**
=======
    - The dig clears the map. The compass then points Home through the existing `complete and cargo > 0` rule.
- **Cycle 15 (M5b): the VoyageBoard, and servers.**
  - **From:** HarborSpawn (0, 4.5, 232), north along the pier deck to the pier foot (0, 7.5, 246) on `Shore.BeachMain`.
  - **To:** east on the beach to the VoyageBoard stand point (21, 7.5, 248). The route is about 35 studs on flat deck and sand, with no step: the pier deck and the beach are both top Y 4, flush at z 244. Open water lies east of x 12 below z 244.
  - **Mechanism:** walking, then "⛵ Voyage" (E or ActionButton), then two taps. Between servers the mechanism is a teleport (TeleportPort) behind the curtain. There is no world door or trigger.
  - **Trigger:**
    - `VoyageOpen` opens the panel.
    - `Handoff = "Sailing"` raises the curtain.
    - The destination's join runs route on join, which always Stays on a reserved harbor or a VIP server.
    - All of this exists only while VoyagesLive is true.

## Script Modifications
**Cycle 15** (M5b Harbors and friends, TYPE B). CURRENTLY = mirror 14b (8aab75b; 39 scripts; its Studio copies of PlayerData, Main and BoardingService match byte for byte, survey read).
- **New (5):**
  - in ServerScriptService.Services: `MatchmakingService`, `TeleportPort`, `FriendsPort` and `HarborRegistry` (ModuleScripts);
  - `StarterGui.CrewGui.CrewController` (LocalScript).
  - The ui-designer adds `CrewGui.UIAnimations`, for 45 in all.
- **Changed (7):** Balance, Content, MatchmakingRules, Main, PlayerData, CargoService, HudController.
- **Byte-identical.** The reviewer diffs these against 8aab75b, and any change is a finding:
  - PlayerSchema above all;
  - BankService, BoardingService, ShipRegistry, ShipController, CannonService, AiShipService, HullService, HelmService, CourseService, TutorialService, TreasureSpawner, ChartService, ShipwrightService, LoadoutService, ProjectileService, SeatStation and RateLimiter;
  - GuideRules, GuideView, GuideTrail, GuideTrailRules, ShipMath, VoxelParts, CannonMath and DayMath;
  - ShipVisuals, DeckFollow, ChartController, ShipwrightController and both UIAnimations.
- **Instances the scripter creates in Edit:**
  - `ReplicatedStorage.Remotes.Voyage_Request`, `Harbor_FriendHint`, `Harbor_Join` and `Harbor_FriendList` (RemoteEvents). Each handler lands with its FireServer or OnClientEvent in CrewController, in the same build (R1).
  - `StarterGui.CrewGui`, `VoyageCurtain` and `VoyageBeacon`, with every child in the UI Brief.
  - The world-builder builds the VoyageBoard template.
- **Local headroom** (loadstring compile checks, survey read):
  - PlayerData: +83 → +81 (`HANDOFF`, `devHandoff`);
  - Main: +131 → +126 (`DEV_VOYAGES_DARK_ATTRIBUTE`, `VOYAGES_LIVE_ATTRIBUTE`, `MatchmakingService`, `voyagesLive`, `finishJoin`; devRejoin's new line adds none);
  - HudController: +33 → +33 (only fields in `CARGO` and `_shipwright`; the CrewGui wiring lives inside the existing bottom `task.spawn`);
  - MatchmakingRules: 196 → about 191 (`ROUTE`, `FINAL_REASONS`, `RETRY_KINDS`, `MAX_USER_ID`, `isWhole`);
  - CargoService: +0 (a module-table function); Balance: +0; Content: +1 (`Voyages`).
  - The new modules are far from 200. MatchmakingService keeps its names in one frozen `VOYAGE` table, with about 22 top-level locals of state and functions.
  - The scripter compiles each changed and new Source with loadstring, and never calls the result. That includes HudController with +33 extra top-level locals, PlayerData with +81 and Main with +126.
- **Formatting:** StyLua (gamemaster/stylua.toml: column_width 100, tabs). `stylua --check` must be clean on the 12 script files.

- **MatchmakingRules** (luau-scripter). MODIFY:
  - `modeFor` and its comment stay byte-identical.
  - Header line 4 becomes `-- [cycle 15, M5b] voyagesLive, graduated, route, needsFollowFacts, cleanHint and teleportRetry.`
  - Insert before `return table.freeze(MatchmakingRules)`:
```lua
-- [cycle 15, M5b] Voyages and friends routing. Plain values in, plain values out.

export type LiveFacts = {
	isStudio: unknown, -- RunService:IsStudio()
	openSeaEnabled: unknown, -- the Balance switch
	devDark: unknown, -- the Edit-only dark override; Main passes nil on a live server
}

export type RouteFacts = {
	live: unknown, -- the boot-fixed voyagesLive
	routeOnJoin: unknown, -- true live; in Studio only when the Edit-only route switch is true
	mode: unknown, -- ShipRegistry.serverMode()
	reason: unknown, -- ServerModeReason
	writable: unknown, -- the load outcome was New or Loaded
	graduated: unknown, -- the derived graduation
	followUserId: unknown, -- Player.FollowUserId (0 when none)
	followFriend: unknown, -- FriendsPort.isFriend(player, followUserId)
	followPresent: unknown, -- the followed user is in this server and not handing off
	followHarbor: unknown, -- the followed user's harbor is known, fresh, with a free berth
}

local ROUTE = table.freeze({ Stay = "Stay", ReserveSolo = "ReserveSolo", JoinHarbor = "JoinHarbor" })
-- A first-pass reason no follow fact can change.
local FINAL_REASONS: { [string]: boolean } =
	table.freeze({ Dark = true, StudioOff = true, Harbor = true, Vip = true, NotSaving = true })
-- TeleportResult names worth another attempt with the same code; IsTeleporting is ignored.
local RETRY_KINDS: { [string]: string } =
	table.freeze({ Failure = "retry", Flooded = "retry", IsTeleporting = "ignore" })
local MAX_USER_ID = 2 ^ 53

local function isWhole(value: unknown, minimum: number, maximum: number): boolean
	if type(value) ~= "number" then
		return false
	end
	local n = value :: number
	return n == n and n % 1 == 0 and n >= minimum and n <= maximum
end

MatchmakingRules.Route = ROUTE

-- Studio: live unless the dark override is exactly true. Live: only while the switch is exactly
-- true (false in every build before M5g); a live server never reads the override.
function MatchmakingRules.voyagesLive(facts: LiveFacts): boolean
	if facts.isStudio == true then
		return facts.devDark ~= true
	end
	return facts.openSeaEnabled == true
end

-- Derived, never stored: both chains done and at least minimum banked voyages. Junk is false.
function MatchmakingRules.graduated(
	tutorialComplete: unknown,
	fightComplete: unknown,
	voyagesBanked: unknown,
	minimum: unknown
): boolean
	if tutorialComplete ~= true or fightComplete ~= true then
		return false
	end
	if type(voyagesBanked) ~= "number" or type(minimum) ~= "number" then
		return false
	end
	local banked, needed = voyagesBanked :: number, minimum :: number
	return banked == banked and needed == needed and banked >= needed
end

-- The route on join, in order. Only a public (or Studio) open-sea server, lit and routing, with
-- a writable session, ever returns anything but Stay. A friend who is here beats a harbor entry
-- (a stale registry key never sends a player away from a friend in this server).
function MatchmakingRules.route(facts: RouteFacts): (string, string)
	if facts.live ~= true then
		return ROUTE.Stay, "Dark"
	end
	if facts.routeOnJoin ~= true then
		return ROUTE.Stay, "StudioOff"
	end
	if facts.mode ~= "OpenSea" then
		return ROUTE.Stay, "Harbor"
	end
	if facts.reason == "Vip" then
		return ROUTE.Stay, "Vip"
	end
	if facts.writable ~= true then
		return ROUTE.Stay, "NotSaving"
	end
	if isWhole(facts.followUserId, 1, MAX_USER_ID) and facts.followFriend == true then
		if facts.followPresent == true then
			return ROUTE.Stay, "FollowFriend"
		end
		if facts.followHarbor == true then
			return ROUTE.JoinHarbor, "FollowHarbor"
		end
	end
	if facts.graduated == true then
		return ROUTE.Stay, "Graduated"
	end
	return ROUTE.ReserveSolo, "Ungraduated"
end

-- True when a first pass (follow facts unknown) could still change with them.
function MatchmakingRules.needsFollowFacts(reason: string, followUserId: unknown): boolean
	return FINAL_REASONS[reason] ~= true and isWhole(followUserId, 1, MAX_USER_ID)
end

-- A validated hint: an array (keys exactly 1..n) of at most maxIds whole ids in 1..2^53, the
-- caller and duplicates dropped. Nil for anything else. The count stops at maxIds + 1.
function MatchmakingRules.cleanHint(raw: unknown, callerId: number, maxIds: number): { number }?
	if type(raw) ~= "table" then
		return nil
	end
	local source = raw :: { [unknown]: unknown }
	local count = 0
	for _ in source do
		count += 1
		if count > maxIds then
			return nil
		end
	end
	local seen: { [number]: boolean } = {}
	local ids: { number } = {}
	for index = 1, count do
		local value = source[index]
		if not isWhole(value, 1, MAX_USER_ID) then
			return nil
		end
		local id = value :: number
		if id ~= callerId and not seen[id] then
			seen[id] = true
			table.insert(ids, id)
		end
	end
	return ids
end

-- "retry" (same code, after a backoff), "ignore" (a teleport is already under way) or "final".
function MatchmakingRules.teleportRetry(
	resultName: unknown,
	attempt: unknown,
	maxAttempts: unknown
): string
	local kind = if type(resultName) == "string" then RETRY_KINDS[resultName :: string] else nil
	if kind == "ignore" then
		return "ignore"
	end
	if
		kind == "retry"
		and isWhole(attempt, 1, math.huge)
		and isWhole(maxAttempts, 1, math.huge)
		and (attempt :: number) < (maxAttempts :: number)
	then
		return "retry"
	end
	return "final"
end
```

- **PlayerData** (luau-scripter). MODIFY. Additions only; every line not named here is byte-identical to 8aab75b.
  - Header comment, after the Writers paragraph: `-- [cycle 15, M5b] beginHandoff/endHandoff freeze a session for a teleport (MatchmakingService); the lock is kept and released as always. PlayerData is the only writer of the Handoff attribute.`
  - `type Session` gains, after `lastSaveAt: number,`: `handoff: number?, -- [cycle 15] os.clock() at beginHandoff; nil otherwise`.
  - `newSession` gains, after `lastSaveAt = os.clock(),`: `handoff = nil,`.
  - After `local KIND_RELEASE = "release"`:
```lua
-- [cycle 15, M5b] The voyage handoff: one frozen table, one local.
local HANDOFF = table.freeze({
	Kind = "handoff", -- runSave kind: keeps the lock, like an autosave
	Attribute = "Handoff", -- the player attribute the curtain reads; PlayerData is its only writer
	Sailing = "Sailing",
})
```
  - onHeartbeat's condition gains `and session.handoff == nil` after `and not session.saving`.
  - update's refusal gains `or session.handoff ~= nil` after `or session.releasing`. Its comment gains "[cycle 15] or handing off".
  - canWrite gains `and session.handoff == nil` after `and not session.releasing`.
  - devSaveNow's busy test becomes `if session.saving or session.releasing or session.handoff ~= nil then`.
  - devSession's JSON gains `handoff = session.handoff ~= nil,` after `lockId = session.lockId,`.
  - New functions, placed after `PlayerData.canWrite` (waitFor and runSave are defined above it):
```lua
-- [cycle 15, M5b] Freeze the session for a teleport. From here update and canWrite refuse and no
-- autosave starts, so the stored snapshot stays the last word. Waits (bounded) for a running save,
-- then always writes once, keeping the lock: the write also refreshes _lock.at, so a destination
-- never meets a lock stale enough to take outright. True only when that write returned "saved";
-- anything else unfreezes and returns false with the reason, so the caller never teleports. Yields.
-- Never releases the lock: PlayerRemoving's release (or BindToClose) clears it as always, and the
-- destination's load takes it.
function PlayerData.beginHandoff(player: Player): (boolean, string)
	local session = _sessions[player]
	if
		session == nil
		or player.Parent ~= Players
		or session.state ~= STATE_RESOLVED
		or not session.writable
		or (session.outcome ~= OUTCOME_NEW and session.outcome ~= OUTCOME_LOADED)
		or session.releasing
		or session.leaving
		or session.handoff ~= nil
		or _closing
	then
		return false, "refused"
	end
	session.handoff = os.clock()
	player:SetAttribute(HANDOFF.Attribute, HANDOFF.Sailing)
	local idle = waitFor(function(): boolean
		return not session.saving
	end, Balance.Voyage.HandoffSaveWaitSeconds)
	if session.releasing or _sessions[player] ~= session then
		session.handoff = nil
		PlayerData.endHandoff(player)
		return false, "left"
	end
	if not idle then
		PlayerData.endHandoff(player)
		return false, "busy"
	end
	if not session.writable then
		PlayerData.endHandoff(player)
		return false, SAVE_LOST
	end
	session.saving = true
	session.lastSaveAt = os.clock()
	local ok, result = pcall(runSave, session, HANDOFF.Kind)
	session.saving = false
	if ok and result == SAVE_SAVED then
		return true, SAVE_SAVED
	end
	PlayerData.endHandoff(player)
	return false, if ok then tostring(result) else SAVE_FAILED
end

-- [cycle 15, M5b] Unfreeze after a teleport that did not happen. It never writes the store and
-- never touches the lock or DataState: the session simply saves again as before. With no session
-- (Main's Studio devRejoin, after the release) it only clears the attribute.
function PlayerData.endHandoff(player: Player)
	local session = _sessions[player]
	if session ~= nil then
		session.handoff = nil
	end
	if player.Parent == Players and player:GetAttribute(HANDOFF.Attribute) ~= nil then
		player:SetAttribute(HANDOFF.Attribute, nil)
	end
end

-- [cycle 15, M5b] MatchmakingService starts no handoff once BindToClose runs.
function PlayerData.isClosing(): boolean
	return _closing
end
```
  - Dev op, placed after `devUpdateProbe`:
```lua
-- [cycle 15] Studio drills: "begin" and "end" run the real functions; "probe" runs update with a
-- no-op mutator ("applied" or "refused"), which is the freeze's proof.
local function devHandoff(player: any, mode: any): string
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return "no player"
	end
	if mode == "begin" then
		local ok, result = PlayerData.beginHandoff(player)
		return (if ok then "ok " else "refused ") .. result
	elseif mode == "end" then
		PlayerData.endHandoff(player)
		return "ended"
	elseif mode == "probe" then
		local updated = PlayerData.update(player, function(_draft: Profile) end)
		return if updated then "applied" else "refused"
	end
	return "bad arguments"
end
```
  - `PlayerData.dev` gains `elseif op == "Handoff" then return devHandoff(first, second)` before `return "unknown op"`.
  - **Why the join, save and lock paths are unchanged while no handoff is in flight:**
    - `handoff` is nil from newSession on, and only beginHandoff sets it;
    - each added condition reads `handoff ~= nil` or `== nil`, which is a no-op while the field is nil;
    - no acquire, save, release or close function is edited.
  - **The failure cases** (the reviewer walks each one):
    - **a last-moment TeleportInitFailed** → endHandoff, and the lock was never released;
    - **a release or BindToClose during the freeze** → `releaseBody` → `runSave(KIND_RELEASE)` writes the frozen snapshot and clears the lock. Nothing changed since the snapshot, so it cannot lose or add anything;
    - **a crash between the handoff save and the departure** → the destination's Held poll takes over after 25 s and loads the handoff snapshot, which equals the profile in memory;
    - **an autosave in flight** → beginHandoff waits for `saving == false` before its own write, and no autosave starts during the freeze, so no older snapshot can land after it;
    - **a stale stored lock** (a clean session whose last autosave failed) → the handoff's write refreshes `_lock.at`, so a destination never finds it older than `Data.LockStaleSeconds`;
    - **a LOST save** → `markLost` (Unsaved, NotSaved toast), and beginHandoff returns false, so there is no teleport.
    - The FAILED branch (store errors) has no dev injection: FailNext affects the acquire only, and adding one would edit runSave. So it is proven by code read. It shares the LOST branch's `return false`.

- **Main** (luau-scripter). MODIFY:
  - Header, after the cycle-14 lines: `-- [cycle 15, M5b] VoyagesLive from MatchmakingRules.voyagesLive at step 4b; the join routes after the load and before finishJoin (the old joinData tail, unchanged but for a skipGift guard); DevHooks Voyage, VoyageFake, NextJoinFacts, FriendHint, Registry and Handoff.`
  - `REQUIRED_REMOTES` gains `"Voyage_Request", "Harbor_FriendHint", "Harbor_Join", "Harbor_FriendList"` after `"Cargo_Drop"`, in the same build that creates the four instances. A build with the new Main and without them fails its boot assert.
  - After `local STUDIO_INVALID_REASON = …`:
```lua
local DEV_VOYAGES_DARK_ATTRIBUTE = "DevVoyagesDark" -- [cycle 15] Edit-only, read in Studio only
local VOYAGES_LIVE_ATTRIBUTE = "VoyagesLive" -- [cycle 15] fixed at boot
```
  - Step 4b, after the ServerMode restore connection:
```lua
-- 4b. [cycle 15, M5b] Voyages and friends routing: live in Studio (unless the Edit-only
-- DevVoyagesDark is true) and on a live server only while Balance.Server.OpenSeaEnabled is exactly
-- true (never before M5g). Fixed for the server's life and replicated for clients: while false, no
-- port is called, no M5b world object or UI shows, and every new remote refuses after its rate limit.
local voyagesLive = MatchmakingRules.voyagesLive({
	isStudio = isStudio,
	openSeaEnabled = Balance.Server.OpenSeaEnabled,
	devDark = if isStudio then ServerStorage:GetAttribute(DEV_VOYAGES_DARK_ATTRIBUTE) else nil,
})
ReplicatedStorage:SetAttribute(VOYAGES_LIVE_ATTRIBUTE, voyagesLive)
ReplicatedStorage:GetAttributeChangedSignal(VOYAGES_LIVE_ATTRIBUTE):Connect(function()
	if ReplicatedStorage:GetAttribute(VOYAGES_LIVE_ATTRIBUTE) ~= voyagesLive then
		warn("Main: VoyagesLive is fixed at boot; restoring " .. tostring(voyagesLive))
		ReplicatedStorage:SetAttribute(VOYAGES_LIVE_ATTRIBUTE, voyagesLive)
	end
end)
```
  - Step 6:
    - after `local ChartService = …`, add `local MatchmakingService = require(script.Parent.Services.MatchmakingService)`;
    - after `ShipwrightService.init()`, add `MatchmakingService.init({ live = voyagesLive, isStudio = isStudio, reason = serverModeReason }) -- [cycle 15]`;
    - the step-6 comment gains "[cycle 15] MatchmakingService after ShipwrightService (it requires RateLimiter, ShipRegistry, PlayerData, BoardingService, CargoService and the three ports); only Main requires it."
  - **Split joinData.** `finishJoin` holds today's lines 246-272 verbatim (from `local progress = PlayerData.getProgress(player)` through the ChartService.onJoin block), preceded by `if player.Parent ~= Players then return end`. The only change inside is the gift guard, which gains `and not skipGift`:
```lua
-- [cycle 15] The rest of the join, split out of joinData: the tutorial and the course from the
-- saved progress, the saved look on the live ship, one Heartbeat, markReady, the gift and the chart.
-- MatchmakingService calls it too, when a voyage started at join does not leave. skipGift (only
-- from a watchdog resume after a teleport was sent) skips the daily gift, so a late departure can
-- never destroy a claimed gift chest; the next join grants it.
local function finishJoin(player: Player, skipGift: boolean?)
	if player.Parent ~= Players then
		return
	end
	local progress = PlayerData.getProgress(player) -- nil after a Failed load: a fresh tutorial
	-- … the old lines 247-265, byte for byte …
	if player.Parent == Players and not skipGift then
		safeCall("BankService.grantGift", BankService.grantGift, player)
	end
	-- … the old lines 269-272, byte for byte …
end

-- [M3] The profile, after the ship: load (in pcall, the last guard; load resolves its own errors
-- as Failed), then [cycle 15] the route, then finishJoin.
local function joinData(player: Player)
	local loadStart = os.clock()
	local loadOk, loadResult = pcall(PlayerData.load, player)
	local outcome = if loadOk then loadResult else "Failed"
	if not loadOk then
		warn("Main: PlayerData.load failed for " .. player.Name .. ": " .. tostring(loadResult))
		safeCall("PlayerData.failSession", PlayerData.failSession, player)
	end
	if outcome == "Left" or player.Parent ~= Players then
		return -- load has already cleared its lock
	end
	-- [cycle 15, M5b] Route on join. Dark (every live server before M5g): onJoin returns false at once,
	-- with no yield and no port call, and the join goes on exactly as before. True: a voyage is under
	-- way, and MatchmakingService runs finishJoin itself if the player does not leave.
	local routed, voyaging =
		pcall(MatchmakingService.onJoin, player, outcome, os.clock() - loadStart, finishJoin)
	if not routed then
		warn("Main: MatchmakingService.onJoin failed for " .. player.Name .. ": " .. tostring(voyaging))
	elseif voyaging == true then
		return
	end
	finishJoin(player)
end
```
  - leave: after the ChartService.clear line, add `safeCall("MatchmakingService.clear", MatchmakingService.clear, player) -- [cycle 15] the panel, the list, a handoff record (never endHandoff: the release below writes the frozen snapshot)`.
  - devRejoin (Studio only): right after `leave(player, true)`, add `PlayerData.endHandoff(player) -- [cycle 15] a DevHooks Rejoin keeps the Player; its session is gone, so this clears only a frozen Handoff attribute (a real leave destroys the Player)`.
  - onDevInvoke, before `elseif op == "Mode" then`:
```lua
	elseif
		op == "Voyage"
		or op == "VoyageFake"
		or op == "NextJoinFacts"
		or op == "FriendHint"
		or op == "Registry"
		or op == "Handoff"
	then
		-- [cycle 15, M5b] Each resolves the player by name first. Voyage and Registry peek are reads.
		local player = findPlayer(first)
		if player == nil then
			return "no player"
		end
		local target: Player = player
		if op == "Handoff" then
			return forwardDev(op, target, second)
		end
		return callDev(op, function(): string
			return MatchmakingService.dev(op, target, second, third)
		end)
```

- **CargoService** (luau-scripter). MODIFY: one function after `CargoService.isCarrying`. Nothing else changes.
```lua
-- [cycle 15, M5b] True while the player has a chest in any holder: carried, on their ship's rack, in
-- a held (sinking) rack, or floating as theirs. A voyage refuses on it (BankFirst), so a teleport's
-- leave never destroys a chest in CargoService.clear.
function CargoService.hasAny(player: Player): boolean
	if _carried[player] ~= nil then
		return true
	end
	local ship = ShipRegistry.getShip(player)
	local list = if ship then _shipCargo[ship] else nil
	if list ~= nil and #list > 0 then
		return true
	end
	local held = _held[player]
	if held ~= nil and #held > 0 then
		return true
	end
	for _, item in _floating do
		if item.originUserId == player.UserId then
			return true
		end
	end
	return false
end
```

- **HudController** (luau-scripter). MODIFY, with 0 new top-level locals:
  - the `CARGO` table gains `VoyageBoardTag = "VoyageBoard", -- [cycle 15] scanned like the ChartBoard (AfterTreasure)` after `ChartBoardTag`;
  - the stream-in scan becomes `for _, tag in { CARGO.DigSpotTag, CARGO.ChartBoardTag, CARGO.VoyageBoardTag } do`;
  - `_shipwright`'s type becomes `{ gui: ScreenGui?, open: boolean, crew: ScreenGui? }`, and its value `{ gui = nil, open = false, crew = nil }`;
  - inside the bottom `task.spawn`:
    - `onShipwrightEnabled` sets `_shipwright.open = shipwrightGui.Enabled or (_shipwright.crew ~= nil and (_shipwright.crew :: ScreenGui).Enabled)`;
    - after `onShipwrightEnabled()`, add `local crewFound = playerGui:WaitForChild("CrewGui")`. When it is a ScreenGui: set `_shipwright.crew = crewFound`, connect its `Enabled` change to `onShipwrightEnabled`, then call it once;
  - the header comment gains "[cycle 15] the CrewGui panel hides the same three, and the VoyageBoard joins the stream-in scan."
  - While CrewGui is open, ActionButton, ReturnButton and GuideLayer hide, as they do under the Shipwright.

- **Balance** (luau-scripter). MODIFY:
  - `RemoteCooldowns` gains, after `DigPrompt = 1.2,`:
```lua
	-- [cycle 15, M5b] One voyage send per two-tap confirm; a hint per 30 s (MemoryStore quota share);
	-- the board prompt as ShipwrightPrompt.
	Voyage_Request = 2,
	Harbor_FriendHint = 30,
	Harbor_Join = 2,
	VoyagePrompt = 0.5,
```
  - After the `Charts` table:
```lua
	-- [cycle 15, M5b] Voyages and friends routing (MatchmakingService, the ports, PlayerData's
	-- handoff, CrewController). All of it is dark on a live server until M5g (Server.OpenSeaEnabled).
	Graduation = {
		MinBankedVoyages = 1, -- graduated = tutorialComplete and fightComplete and voyagesBanked >= this
	},
	Voyage = {
		PromptMaxDistance = 8, -- VoyagePrompt reach; the stand point (21, 7.5, 248) is 3.8 from the Board
		MaxDistance = 14, -- panel close and both voyage remotes: PromptMaxDistance + Prompts.ServerSlackStuds
		CheckHz = 4, -- the close poll and the handoff watchdog
		OpenConfirmSeconds = 1, -- the client closes if the server never confirms the open
		ConfirmSeconds = 3, -- two taps on one tile within this send; a stray tap never teleports
		HandoffSaveWaitSeconds = 10, -- beginHandoff's longest wait for a running save
		HandoffTimeoutSeconds = 45, -- above Data.LockWaitSeconds (25): a hung teleport unfreezes
		CurtainMaxSeconds = 50, -- visual only: the client drops the curtain after this
		FailCooldownSeconds = 10, -- no new voyage this soon after a failed one
		MaxPerSession = 10, -- voyages started per player per server session
		JoinFactsSeconds = 5, -- the follow gather at join; a missing fact counts as absent
		HintWaitSeconds = 5, -- client: friend tiles wait this long at most for a hinted list
		BeaconPosition = Vector3.new(21, 15, 252), -- 4 studs above the VoyageBoard roof (top Y 11)
		BeaconMaxStuds = 400,
		BeaconSizePx = 56,
	},
	Teleport = {
		MaxAttempts = 3, -- attempts per voyage, the same access code each time
		RetryBackoffSeconds = 2,
		FloodedBackoffSeconds = 5,
		FakeInitDelaySeconds = 1, -- Studio fake: a scripted TeleportInitFailed arrives this long after
	},
	Harbors = {
		MapName = "HoldFastHarbors_v1", -- MemoryStore hash map (live only; Studio: Memory adapter)
		RefreshSeconds = 60,
		ExpirySeconds = 180,
		FreshSeconds = 90, -- a value whose at is older than this reads as absent
		ClaimSeconds = 60, -- a berth claim lasts this long unless the joiner arrives
		BootFindSeconds = 30, -- a new harbor looks this long for its s_ key, else runs unlisted
		BaseUnitsPerMinute = 40, -- bucket = base + per player x #Players, refilled each minute
		UnitsPerPlayerPerMinute = 80, -- under the 120-per-CCU quota share; empty means fail closed
		MaxHintIds = 20,
		RetryAttempts = 2,
		RetryBaseSeconds = 1,
		CloseSeconds = 5, -- BindToClose's best-effort key removal
	},
	Friends = {
		CacheSeconds = 60, -- one friendship verdict per pair lasts this long (an error is "no")
	},
```
  - The header comment gains "[cycle 15, M5b] Graduation, Voyage, Teleport, Harbors, Friends and four RemoteCooldowns rows."

- **Content** (luau-scripter). MODIFY:
  - Messages: append rows 31-35 after `NotSavingChart`, with the comment `-- [cycle 15, M5b] MatchmakingService (all five); kind words, no player names.`:
```lua
	{ Id = "BankFirst", Text = "Bank your treasure first 🟡" },
	{ Id = "MoorFirst", Text = "Bring your ship home first ⚓" },
	{ Id = "FriendHarborGone", Text = "That harbor is full now ⚓" },
	{ Id = "VoyageFailed", Text = "Couldn't set sail. You're still here ⚓" },
	{ Id = "NotSavingVoyage", Text = "Voyages are paused: your progress isn't saving" },
```
  - Add the type `Voyage = { Id: string, DisplayName: string, Glyph: string, FromMode: string, NeedsGraduation: boolean }` and this table:
```lua
-- [cycle 15, M5b] One voyage per server mode: the GoButton shows the row whose FromMode is ServerMode.
local Voyages: { Voyage } = {
	{ Id = "OpenSea", DisplayName = "Open sea", Glyph = "🌊", FromMode = "Harbor", NeedsGraduation = true },
	{ Id = "Harbor", DisplayName = "Harbor", Glyph = "🏠", FromMode = "OpenSea", NeedsGraduation = false },
}
```
  - The step-0a capture decides 🌊. If it renders as a box, OpenSea's Glyph becomes "⛵".
  - The asserts block gains: each FromMode is "Harbor" or "OpenSea", with exactly one row per FromMode, and the strings are non-empty.
  - The `Content` table gains `Voyages = Voyages` and `VoyageIndex = indexById(Voyages, function(row: Voyage): string return row.Id end)`.

- **TeleportPort** (luau-scripter; new ModuleScript `ServerScriptService.Services.TeleportPort`). It requires Balance, and HarborRegistry for the Studio fake's `devCodeFor` only.
  - **`init(live: boolean, isStudio: boolean, devScript: string?)`:**
    - stores `_live` and `_fake = isStudio`;
    - live and not in Studio: resolves `game:GetService("TeleportService")` here, in the real branch only, and connects `TeleportInitFailed` once, to `function(player, result, _message, _placeId, _options) _handler(player, result.Name) end`;
    - Studio and live: parses `devScript` into the fake's token queue;
    - never calls GetService at module scope.
  - **`setInitFailedHandler(fn: (Player, string) -> ())`.**
  - **`reserve(): (boolean, string?, string?)`** returns ok, code and psid:
    - dark → `false`;
    - real → `pcall(function() return service:ReserveServerAsync(game.PlaceId) end)`, which returns the code and the PrivateServerId;
    - fake → `n += 1`, and returns `"FAKE-R" .. n`, `"fake-rsv-" .. n`.
  - **`teleport(players: {Player}, target: {label: string, kind: string, code: string?, psid: string?, attempt: number}): boolean`:**
    - dark → `false`;
    - real → for kind "Reserved", `local options = Instance.new("TeleportOptions"); options.ReservedServerAccessCode = target.code`, then `pcall(service.TeleportAsync, service, game.PlaceId, players, options)`. For kind "Public", no options. It returns the pcall's ok.
    - fake → it pops the next token (default "Succeed") and records `{label, psid or "-", code = ok|bad|-, attempts = target.attempt, result = token}`. code=ok means `target.code == HarborRegistry.devCodeFor(psid)`. The code itself is never recorded or returned. Then:
      - "Throw" returns false;
      - "FailInit:<Name>" returns true, and fires `task.delay(Teleport.FakeInitDelaySeconds, _handler, player, Name)` for each player. Name is one of Failure, GameNotFound, GameEnded, GameFull, Unauthorized, Flooded or IsTeleporting; any other counts as Failure;
      - "Succeed" returns true and nothing else happens: the player stays, and the watchdog or a DevHooks "end" ends it.
  - **`devScript(script: unknown): string`** (Studio only; error otherwise): comma-separated tokens → `"script n=<k>"` or `"bad script"`.
  - **`devRecord(): string`** → `"n=<attempts>"` or `"n=<attempts> last=<label>:<psid>:code=<ok|bad|->:attempts=<k>:result=<token>"`.
  - **Grep:** this is the only file that names TeleportService or ReservedServerAccessCode in code, and it never calls SetTeleportData.

- **FriendsPort** (luau-scripter; new ModuleScript). It requires Balance.
  - **`init(live: boolean, isStudio: boolean, devFriends: {number}?, devErrors: {number}?)`** stores the flags. In Studio it builds the fake sets from the two lists.
  - **`isFriend(player: Player, userId: number): boolean`:**
    - dark → false;
    - a cached verdict younger than `Friends.CacheSeconds` → that verdict;
    - real → `local ok, result = pcall(player.IsFriendsWithAsync, player, userId)`, and the verdict is `ok and result == true`;
    - fake → `pcall(function() if errorsSet[userId] then error("fake friends error") end return friendsSet[userId] == true end)`. An unlisted id is not a friend, and an error id is "no" after a caught error.
    - It caches every verdict, errors too, and counts every fake call (`devCalls`).
  - **`clear(player)`** drops that player's cache. **`devCalls(): number`.**
  - **Grep:** the only file that names IsFriendsWith in code.

- **HarborRegistry** (luau-scripter; new ModuleScript; the second store module). It requires Balance.
  - **`init(live: boolean, isStudio: boolean)`** picks the adapter:
    - Studio → the Memory adapter, always;
    - live and not Studio → `MemoryStoreService:GetHashMap(Harbors.MapName)`, resolved lazily inside a pcall at first use.
  - **Dark:** every public function returns failure while dark.
  - **Time:** `now()` is `os.time() + (if _isStudio then _clockOffset else 0)`. Every `at`, `expiresAt`, freshness test and adapter-expiry test uses it.
  - **Calls.** Every call goes through `call(label, unitsCost, attempt)`:
    - it takes units from the bucket; an empty bucket → failure. The bucket is refilled each minute to `Harbors.BaseUnitsPerMinute + Harbors.UnitsPerPlayerPerMinute × #Players`;
    - it runs `Harbors.RetryAttempts` tries, at `Harbors.RetryBaseSeconds × 2^(try-1)`;
    - each try is written as `pcall(map.GetAsync, map, key)`, `pcall(map.SetAsync, map, key, value, expiry)`, `pcall(map.UpdateAsync, map, key, transform, expiry)` or `pcall(map.RemoveAsync, map, key)` (E4: the pcall token is in the same statement);
    - a failure prints `[HF-M5] Registry op=<op> err=<first 40 chars>` while live and returns absent.
    - `devUnits` counts the units spent through `call()`.
  - **Values:**
    - `s_<psid>` `{v=1, psid, code, at}`;
    - `h_<psid>` `{v=1, members, claims={[tostring(userId)]=expiresAt}, at}`;
    - `u_<userId>` `{v=1, psid, at}`.
    - The `read*` helpers validate the exact shape, `v == 1`, and `now() - at <= Harbors.FreshSeconds`; anything else is absent.
    - The cap is `#Balance.World.HarborBerthOrder`.
    - The **h_ create rule**: every `h_` transform except `claim` and `unclaim` creates `{v=1, members=<count>, claims={}, at=now()}` when the value is absent or malformed. `claim` and `unclaim` cancel on absent.
  - **API:**
    - `announce(psid, code, userId): boolean` — the reserving server, before its teleport:
      - Set `s_` for ExpirySeconds;
      - Update `h_`, creating `{members=0, claims={[userId]=now()+ClaimSeconds}}`;
      - Set `u_<userId>` `{v=1, psid, at}` for ClaimSeconds, so a friend who follows during the handoff, or during the harbor's boot, finds this harbor. The harbor's refresh then owns the key.
    - `withdraw(psid, userId)` — after a final ReserveSolo failure: Remove `u_<userId>`, `s_` and `h_`.
    - `memberHarbor(userId): {psid: string, free: number}?`: Get `u_`, then Get `h_`. free = cap − members − unexpired claims, at least 0.
    - `resolveCode(psid): string?`: Get `s_`, and require `value.psid == psid` and `code` a non-empty string.
    - `claim(psid, userId): boolean` is one UpdateAsync. It returns true only when the stored result is non-nil. The transform touches no Instance, never yields, and resets its outcome at its top:
      - absent or malformed → nil (cancel);
      - it prunes expired claims;
      - when members plus the claims other than this user's reach the cap → nil;
      - otherwise it sets `claims[userId] = now() + ClaimSeconds` and `at = now()`.
    - `unclaim(psid, userId)`: an Update that removes the claim.
    - `bootHarbor(psid)`: reads `s_` for up to BootFindSeconds (backoff 1, 2, 4, 8, 15).
      - Found → listed. It prints `[HF-M5] Harbor listed=true`, runs one **refresh at once**, then runs one every RefreshSeconds while the server runs. A refresh:
        - Sets `s_` (the same code, a new at);
        - Sets `u_<id>` for each present player;
        - Updates `h_`: members = #Players, prune expired claims and the claims of present players, create when absent.
        - Because the refresh re-Sets `s_` and `u_` every time, a raced removal heals within RefreshSeconds.
      - Not found → unlisted. It prints `[HF-M5] Harbor listed=false` and never writes anything.
    - `memberJoined(psid, userId)`, listed only: Set `u_`, Set `s_` (the same code, a fresh at), then Update `h_` (members = #Players, drop this claim, create when absent). A call that arrives while still "finding" is left to the first refresh, which writes `u_` for every present player.
    - `memberLeft(psid, userId)`, listed only: Remove `u_`, then Update `h_` with members = the players still present. When none are left, also Remove `s_` and `h_`, so a stale tile finds the harbor gone and never re-creates an empty reserved server.
    - BindToClose, listed only: best effort within `Harbors.CloseSeconds`, it Removes `u_` for present players, then `s_` and `h_`.
    - `listedState(): string` → "listed" | "unlisted" | "finding".
  - **The Memory adapter** (Studio):
    - `_mem: {[string]: {json: string, expires: number}}`, with GetAsync, SetAsync, UpdateAsync and RemoveAsync as table fields taking `(self, key, …)`;
    - `task.wait()` before and after each call, never in between. UpdateAsync reads, runs the transform and writes in one segment that does not yield. JSON copies; a nil transform result cancels (the PlayerData `_localStore` contract);
    - expiry is checked against `now()`;
    - throttle injection: the next n adapter tries issued by `memberHarbor`, `resolveCode` or `claim` throw "PartitionRequestsOverLimit". Refreshes, `devSeed` and the seeded refresher are never throttled.
  - **Dev** (Studio only; error otherwise):
    - `devSeed(friends, harbors)` writes `_mem` directly, with no yield, so init never yields:
      - for each friend or error entry with a psid: `s_`, `h_` (members = cap − free) and `u_`;
      - for each harbors entry: `s_`.
      - It then starts the seeded refresher. Every RefreshSeconds it Sets `s_` and `u_`, and Updates `h_` by setting only `members = cap − free` and `at = now()`, keeping unexpired claims. It never clears a claim, and skips entries the drill expired.
    - `devExpire(userId): string` removes that friend's `u_`, `h_` and `s_` and stops its refresh → `expired`, or `unknown` for an id that was never seeded.
    - `devUnits(): number`.
    - `devCodeFor(psid): string?` (TeleportPort's fake only; never printed).
    - `dev(arg)`:
      - `"peek:<psid>"` → `members=%d claims=%d free=%d code=set|none` (claims counts unexpired claims), or `absent` when `h_` is absent;
      - `"member:<userId>"` → `psid=<psid> fresh=<bool>`, or `absent`;
      - `"race:<psid>"` → sets members to cap − 1, clears claims, runs two claims (ids −1 and −2) in two threads, bypassing the bucket, and waits for both → `won=1 lost=1`;
      - `"throttle:<n>"` → `throttle n=<n>`;
      - `"clock:<seconds>"` → `clock=<offset>`. A non-zero offset pauses the seeded refresher; `clock:0` resumes it;
      - `"bucket:<n>"` → `bucket=<n>` (sets the units left), and `"bucket:reset"` → `bucket=<full>`.
  - **Grep:** the only file that names MemoryStoreService in code.

- **MatchmakingService** (luau-scripter; new ModuleScript).
  - **Requires:** Balance, Content, MatchmakingRules, RateLimiter, ShipRegistry, PlayerData, BoardingService, CargoService, TeleportPort, FriendsPort and HarborRegistry.
  - **Remotes:** Voyage_Request, Harbor_FriendHint and Harbor_Join (OnServerEvent); Harbor_FriendList and Ui_Notify (FireClient).
  - **Names.** One frozen `VOYAGE` table holds every name:
    - the remote keys;
    - the attributes `VoyageOpen`, `Graduated` and `DevFriendNames`;
    - the Dev attributes `DevRouteOnJoin`, `DevFriendsJson`, `DevHarborId` and `DevTeleportScript`;
    - `WorldTemplates`, `VoyageBoard` and `VoyagePrompt`;
    - the trace prefix `[HF-M5]`;
    - the labels OpenSea, ReserveSolo and JoinHarbor.
  - **State:**
    - `_live`, `_isStudio`, `_reason`, `_harborId: string?`, `_routeOnJoin: boolean`, `_board: BasePart?`;
    - `_openAt: {[Player]: BasePart}`;
    - `_hand: {[Player]: {target: {label, kind, psid: string?, friendUserId: number?}, code: string?, attempt: number, inFlight: boolean, failedAttempt: number, sent: boolean, deadline: number, resume: ((Player, boolean?) -> ())?, claimed: boolean}}`;
    - `_voyages: {[Player]: number}` and `_failUntil: {[Player]: number}`;
    - `_verified: {[Player]: {version: number, entries: {{userId, psid, free}}}}`;
    - `_listSeq: number`, module-wide. Each new list takes `_listSeq += 1` as its version, so versions never go backwards, even for a Player that survives a DevHooks Rejoin;
    - `_hintBusy: {[Player]: boolean}`, `_gradConn: {[Player]: RBXScriptConnection}`, `_refused: {[Player]: string}`;
    - `_nextFacts: {[number]: {followUserId: number?, followPresent: boolean?}}` (Studio only; keyed by UserId, so it survives a DevHooks Rejoin's leave);
    - `_hints: number`, the accepted hints server-wide.
  - **`init({live, isStudio, reason})`:**
    1. Store `_live`, `_isStudio` and `_reason`. Connect the three OnServerEvent handlers always, because they must refuse after the rate limit on a dark server too.
    2. Only when `live and isStudio`, and before any port init, read each of these once:
       - DevFriendsJson, parsed into friend ids, error ids, their names and psids, and harbors. Malformed JSON warns once and counts as empty;
       - DevHarborId;
       - `DevRouteOnJoin == true`;
       - DevTeleportScript.

       A dark server, or a live server outside Studio, reads none of them and passes nil.
    3. `TeleportPort.setInitFailedHandler(onFailed)`, then `TeleportPort.init(live, isStudio, devScript)`, `FriendsPort.init(live, isStudio, devFriendIds, devErrorIds)` and `HarborRegistry.init(live, isStudio)`.
    4. If not live: **return**. No board, attribute, loop, seed or print.
    5. Studio: `HarborRegistry.devSeed(friends and errors, harbors)`, then write `ReplicatedStorage.DevFriendNames` = JSON `[{id, name}]` for the friends and errors.
    6. `_routeOnJoin = not isStudio or devRouteOnJoin`.
    7. `_harborId`:
       - live → `game.PrivateServerId` when `reason == "Reserved"`;
       - Studio → a non-empty DevHarborId.

       If it is set → `task.spawn(HarborRegistry.bootHarbor, _harborId)`, and bind BindToClose to the registry's close.
    8. Mount the board: clone `ServerStorage.WorldTemplates.VoyageBoard` into `Workspace.Map.HarborCove`. A missing template warns once and mounts nothing. Bind the clone's VoyagePrompt to onPromptTriggered, re-applying MaxActivationDistance, HoldDuration 0 and RequiresLineOfSight false.
    9. A Heartbeat at `Voyage.CheckHz` runs:
       - the close poll;
       - the watchdog: for each hand with `os.clock() >= hand.deadline` and the player still in Players → `finish(player, "VoyageFailed", "Timeout", hand)`.
    10. Print `[HF-M5] Boot …`.
  - **`onJoin(player, loadOutcome, loadSeconds, resume): boolean`:**
    1. `if not _live then return false end` is the first statement.
    2. Publish `Graduated = graduatedOf(player)`, and connect `_gradConn` to `ChestsBanked` changes, which republish it.
    3. When `_harborId` is set and listed: `task.spawn(HarborRegistry.memberJoined, _harborId, player.UserId)`.
    4. Gather the cheap facts:
       - `live = true`, `routeOnJoin`, `mode = ShipRegistry.serverMode()`, `reason`;
       - `writable = loadOutcome == "New" or loadOutcome == "Loaded"`, and `graduated`;
       - `followUserId`: in Studio `_nextFacts[userId].followUserId or 0` (consumed); live `player.FollowUserId`.
    5. `outcome, why = route(facts)`. When `needsFollowFacts(why, followUserId)`, gather in one thread with a `Voyage.JoinFactsSeconds` deadline. A timeout leaves every missing fact absent. The gather:
       - sets `followFriend = FriendsPort.isFriend(player, id)`, and stops here when it is false;
       - finds `followed = Players:GetPlayerByUserId(id)`. In Studio the NextJoinFacts `followPresent` overrides presence, and there is no hand lookup;
       - if `followed` has a `_hand`, the friend is mid-handoff: `followPresent = false`. If the hand's target has a psid (JoinHarbor, or ReserveSolo after its reserve), `followHarbor = true` with that psid. If the psid is not set yet and the label is not OpenSea, it polls every 0.25 s until the deadline;
       - otherwise, if `followed` is present, `followPresent = true`;
       - otherwise `entry = HarborRegistry.memberHarbor(id)`, and `followHarbor = entry ~= nil and entry.free > 0`, with `entry.psid`.

       Then it routes again. The claim stays atomic at runVoyage, so a gathered free berth is only a hint.
    6. Print `[HF-M5] Join …`.
    7. Stay → return false. Otherwise `task.spawn(runVoyage, player, target, resume)` as the last statement, then return true. The target is ReserveSolo, or JoinHarbor with its psid.
  - **`graduatedOf(player)`** = `MatchmakingRules.graduated` over `PlayerData.get(player)`. A nil profile → false.
  - **`canVoyage(player): (boolean, string?)`**, in order, silent unless noted, recording `_refused[player]`:
    1. the character guard, alive, `SeatPart == nil` (Distance);
    2. `_openAt[player]` exists and `(root.Position - board.Position).Magnitude <= Voyage.MaxDistance` (Distance);
    3. `PlayerData.isClosing()` false (Closing);
    4. no `_hand[player]` (Busy);
    5. under MaxPerSession and past `_failUntil` (Cooldown; VoyageFailed toast);
    6. `CargoService.hasAny` false (Cargo; BankFirst toast);
    7. own ship not Sinking, and in OpenSea mode `ShipRegistry.inSafeZone(ship.HullRoot.Position)` (Moor; MoorFirst toast);
    8. `PlayerData.canWrite(player)` (NotSaving; NotSavingVoyage toast).
  - **Handlers:** the Data Flow rows, in that order.
    - The first two statements of each are the rate limit and the `_live` check.
    - The other refusal tags are Index, Mode, Graduation, Version, Full, Gone, Claim, Friend, Handoff, Failed and Timeout.
    - Harbor_FriendHint calls `acceptHint(player, ids)`.
    - Parameter names avoid R3's words: `destinationIndex`, `ids`, `friendIndex`, `listVersion`.
  - **`acceptHint(player, raw): string`:**
    - a job already running → "busy";
    - `cleanHint(raw, player.UserId, Harbors.MaxHintIds)` returns nil → "refused";
    - otherwise `_hints += 1`, set `_hintBusy`, `task.spawn(buildList, player, ids)`, and return "accepted".
  - **`buildList(player, ids)`:**
    1. For each id: skip one present here; skip it unless `FriendsPort.isFriend`; call `HarborRegistry.memberHarbor(id)` and keep the entries it returns.
    2. Discard everything if `player.Parent ~= Players`.
    3. `_listSeq += 1`, and store `{version = _listSeq, entries}`.
    4. FireClient with `{userId, freeBerths}` only.
    5. Print `[HF-M5] Hint …`.
    6. Clear `_hintBusy`.
  - **`runVoyage(player, target, resume)`:**
    1. Set `hand = {…}` in `_hand[player]` synchronously (deadline = now + HandoffTimeoutSeconds), and `_voyages[player] += 1`.
    2. A JoinHarbor from the remote: `FriendsPort.isFriend(player, target.friendUserId)`, else finish with FriendHarborGone (Friend).
    3. `ok, why = PlayerData.beginHandoff(player)`, and print `[HF-M5] Handoff …`. Not ok → finish with no toast for "lost" or "left", and VoyageFailed otherwise (Handoff).
    4. After every yield in steps 2-6 (isFriend, beginHandoff, resolveCode, claim, reserve, announce): `if _hand[player] ~= hand then` stop. If this hand's claim had already succeeded, first `task.spawn(HarborRegistry.unclaim, psid, player.UserId)`.
    5. `CargoService.hasAny` → finish with BankFirst (Cargo). `PlayerData.isClosing()` → finish with no toast.
    6. Resolve the target:
       - JoinHarbor: `resolveCode(psid)`, else FriendHarborGone (Gone). Then `claim(psid, userId)`, else FriendHarborGone (Claim). Set `hand.claimed = true` and print `[HF-M5] Claim …`.
       - ReserveSolo: `TeleportPort.reserve()`, else VoyageFailed. Set `target.psid`, `hand.code`, then `announce(psid, code, userId)`; a failed announce leaves the harbor unlisted. Print `[HF-M5] Reserve …`.
       - OpenSea: nothing to resolve.
    7. `attempt(player, hand)`.
  - **`attempt(player, hand)`:**
    1. A stale hand (`_hand[player] ~= hand`) or a player who left → return.
    2. `hand.attempt += 1`, `hand.inFlight = true`, and print `[HF-M5] Teleport …`.
    3. `local sent = TeleportPort.teleport({player}, {label = target.label, kind = …, code = hand.code, psid = target.psid, attempt = hand.attempt})`. If sent, `hand.sent = true`; otherwise `onFailed(player, "Failure")`.
  - **`onFailed(player, resultName)`:**
    1. `local hand = _hand[player]`. Return at once if `hand == nil`, if `hand.inFlight ~= true`, or if `hand.failedAttempt == hand.attempt`. This is one failure per attempt: a late, repeated or foreign event does nothing.
    2. `decision = MatchmakingRules.teleportRetry(resultName, hand.attempt, Teleport.MaxAttempts)`, and print `[HF-M5] InitFailed …`.
    3. `ignore` → return, with the state untouched.
    4. Set `hand.inFlight = false` and `hand.failedAttempt = hand.attempt`.
    5. `retry` → `task.delay(if resultName == "Flooded" then FloodedBackoffSeconds else RetryBackoffSeconds, attempt, player, hand)`.
    6. `final` → `finish(player, <FriendHarborGone for a JoinHarbor that ended in GameFull or GameEnded, else VoyageFailed>, resultName, hand)` (Failed).
  - **`finish(player, messageId?, why, hand)`:**
    1. Return at once unless `_hand[player] == hand`. A finished or replaced hand does nothing: no endHandoff, toast, cooldown or resume. So finishJoin runs at most once.
    2. Clear `_hand[player]`.
    3. A claimed hand → `task.spawn(HarborRegistry.unclaim, psid, userId)`. A ReserveSolo hand with a psid → `task.spawn(HarborRegistry.withdraw, psid, userId)`.
    4. `PlayerData.endHandoff(player)`, and `_failUntil[player] = os.clock() + Voyage.FailCooldownSeconds`.
    5. Print `[HF-M5] Unfreeze …`.
    6. Send the toast, if any.
    7. A resume with the player present → `task.spawn(hand.resume, player, why == "Timeout" and hand.sent)` (skipGift).
  - **Board:**
    - `onPromptTriggered` runs the rate limit "VoyagePrompt", the character guard and `BoardingService.inReach`. It then republishes Graduated, sets `_openAt` and sets `VoyageOpen = true`.
    - The close poll clears both, and so does a send.
  - **`clear(player)`:**
    - `_hand[player] = nil`, with no endHandoff (the release writes the frozen snapshot) and no unclaim (a departing joiner may be arriving at that harbor; the claim expires or is pruned on arrival);
    - `_openAt`, `_verified`, `_hintBusy`, `_voyages`, `_failUntil`, `_refused`, `FriendsPort.clear`, and the `_gradConn` disconnect;
    - with a listed harbor: `task.spawn(HarborRegistry.memberLeft, _harborId, userId)`.
  - **Evidence formats** (printed only while `_live`; never a code):
    - `[HF-M5] Boot mode=%s reason=%s live=true harbor=%s` (harbor `yes` or `-`)
    - `[HF-M5] Harbor listed=%s` (HarborRegistry)
    - `[HF-M5] Join u=%d load=%s wait=%.1f route=%s/%s`
    - `[HF-M5] Hint u=%d ids=%d listed=%d`
    - `[HF-M5] Handoff u=%d ok=%s result=%s`
    - `[HF-M5] Reserve u=%d ok=%s`
    - `[HF-M5] Claim u=%d ok=%s`
    - `[HF-M5] Teleport u=%d kind=%s attempt=%d`
    - `[HF-M5] InitFailed u=%d result=%s decision=%s`
    - `[HF-M5] Unfreeze u=%d why=%s`
    - `[HF-M5] Registry op=%s err=%s` (HarborRegistry)
  - **`dev(op, player, a, b)`** (Studio only; error otherwise):
    - `Voyage` → `live=%s mode=%s harbor=%s graduated=%s handoff=%s busy=%s voyages=%d list=%d/%d hints=%d fake=%s units=%d friendCalls=%d refused=%s`, where:
      - live is `_live`, and mode is `ShipRegistry.serverMode()`;
      - harbor is `<psid>:<listedState>` or `-`;
      - graduated is `tostring(player:GetAttribute("Graduated"))`, so it reads nil while dark;
      - handoff is the Handoff attribute, or "";
      - busy is `tostring(_hand[player] ~= nil)`;
      - voyages is `_voyages[player] or 0`;
      - list is version/#entries, or 0/0 when there is none;
      - hints is `_hints`, and fake is `TeleportPort.devRecord()`;
      - units is `HarborRegistry.devUnits()`, and friendCalls is `FriendsPort.devCalls()`;
      - refused is `_refused[player] or "-"`.

      An expected Voyage read names the fields it checks; a field not named is not checked.
    - `VoyageFake` with `a`:
      - a script → `TeleportPort.devScript(a)`;
      - `"end"` → `finish(player, "VoyageFailed", "DevEnd", _hand[player])` → `ended`, or `none` with no hand;
      - `"expire:<userId>"` → `HarborRegistry.devExpire`.
    - `NextJoinFacts` with JSON `{followUserId?, followPresent?}` → `set`.
    - `FriendHint` with a JSON array → `acceptHint(player, decoded)` → `accepted` | `refused` | `busy`. It bypasses only the remote's rate limit.
    - `Registry` with `a` → `HarborRegistry.dev(a)`.

- **CrewController** (luau-scripter; new LocalScript `StarterGui.CrewGui.CrewController`). It requires Balance and Content, and reads the Remotes.
  1. `if not game:IsLoaded() then game.Loaded:Wait() end`, then `if game:GetService("ReplicatedStorage"):GetAttribute("VoyagesLive") ~= true then return end`, before any other statement with an effect. A missing attribute counts as dark.
  2. It connects the `Handoff` attribute listener (the curtain) before any DataState wait. It creates `workspace.Terrain.VoyageBeaconPoint` (an Attachment at `Voyage.BeaconPosition`), and sets VoyageBeacon's Adornee and MaxDistance.
  3. **The hint.** It is sent on every DataState edge to Ready, whatever the time of the last hint (a DevHooks Rejoin makes a second edge). It is also sent on a panel open when the last hint is older than `RemoteCooldowns.Harbor_FriendHint + 1` s.
     - Live (not IsStudio): `pcall(LocalPlayer.GetFriendsOnlineAsync, LocalPlayer, 200)`. It keeps the entries with `PlaceId == game.PlaceId`, maps VisitorId → DisplayName, and fires `Harbor_FriendHint` with at most `Harbors.MaxHintIds` ids.
     - Studio: it never calls GetFriendsOnlineAsync or GetUserThumbnailAsync. The ids and names come from `ReplicatedStorage.DevFriendNames`.
     - While a sent hint has no list yet, for at most `Voyage.HintWaitSeconds`, the friend tiles are Interactable false.
  4. `Harbor_FriendList.OnClientEvent` range-checks the payload (Data Flow), then clones `Friend<index>` tiles from FriendTemplate and sets NameLabel, Berths, Dim and Interactable. Headshots are set live only, in pcall.
  5. The panel's open and close, the two-tap confirm, the badges, the curtain and the beacon follow the UI Brief ("M5b voyages and friends UI"). The sends are:
     - Go → `Voyage_Request:FireServer(Content.VoyageIndex[row.Id])`, for the row whose FromMode equals `ServerMode`;
     - a tile → `Harbor_Join:FireServer(index, listVersion)`.
  6. Every FireServer and web call sits after step 1. The reviewer greps that no path reaches them without it.
>>>>>>> REPLACE

### P39 — Script Modifications header continuation (Cycle 14 heading restored)
<<<<<<< FIND
**Cycle 15** (M5b Harbors and friends, TYPE B). CURRENTLY = mirror 14b (8aab75b; 39 scripts; its Studio copies of PlayerData, Main and BoardingService match byte for byte, survey read).
=======
**Cycle 15** (M5b Harbors and friends, TYPE B). CURRENTLY = mirror 14b (8aab75b; 39 scripts; its Studio copies of PlayerData, Main and BoardingService match byte for byte, survey read). The cycle-14 section follows the cycle-15 one below. It starts at "**Cycle 14** (M5a Open Sea foundations, TYPE B)".
>>>>>>> REPLACE

### P40 — Script Modifications: re-insert the Cycle 14 heading after the cycle-15 block
<<<<<<< FIND
  6. Every FireServer and web call sits after step 1. The reviewer greps that no path reaches them without it.
=======
  6. Every FireServer and web call sits after step 1. The reviewer greps that no path reaches them without it.

**Cycle 14**
>>>>>>> REPLACE

### P41 — Progression Arc: M5b and M5b2
<<<<<<< FIND
  - **M5b harbors and friends** (dark on live servers): friends routing, the voyage choice at a VoyageBoard, and the lock-keeping teleport handoff.
  - **M5c steal:**
=======
  - **M5b harbors and friends** (cycle 15, dark on live servers): friends routing on join and from a friends panel, the voyage choice at a VoyageBoard, and the teleport handoff that keeps the lock. The escalation is a second place to be: your own harbor, a friend's harbor or the open sea, and you never lose a doubloon on the way.
  - **M5b2 party routing** (dark on live servers): a party lands together, and M5b's route table gains the party rows.
  - **M5c steal:**
>>>>>>> REPLACE

### P42 — Build Order: M5b Harbors and friends (cycle 15)
<<<<<<< FIND
       No data step: no schema, saved-field or Content change. Restoring v158 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14;
=======
       No data step: no schema, saved-field or Content change. Restoring v158 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
- **M5b "Harbors and friends" (cycle 15, TYPE B; Workspace +0 in Edit, ServerStorage +2, 5 new scripts, 4 new remotes, no schema change)**
  - The Studio MCP is used on the HOLD FAST session, studio c87ff585-7e00-4d85-a79e-58f6e67942be, the Private stage.
  - **Terms:**
    - **`G`** is the seed `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":<today>,"loginStreak":1,"dailyClaims":{"Streak":<today>,"Chart":<today>},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}`. `<today>` is `math.floor(os.time() / 86400)`, computed in the same Edit call. What G gives:
      - it is graduated, and it gets no gift chest at join;
      - it keeps both earlier beacons off. ChartState is Done (the chart was claimed today). ShipwrightBeacon is off: a non-default free hull (CoralRed) is equipped, and every look it can afford is owned (Mint, Plum and Lemon at 50; every other priced look costs 150 or more);
      - so the VoyageBeacon is the only invitation, and the wallet stays at 100.
    - **`P`** is cycle 14's `{"tutorialComplete":true,"fightComplete":true}` (ungraduated).
    - **`F`** is DevFriendsJson:
      ```json
      {"friends":[{"id":9000000001,"name":"Tester A","psid":"fake-psid-1","code":"FAKE-A","free":2},
       {"id":9000000002,"name":"Tester B","psid":"fake-psid-2","code":"FAKE-B","free":0},
       {"id":9000000003,"name":"Tester C","psid":"fake-psid-3","code":"FAKE-C","free":3},
       {"id":9000000004,"name":"Tester D"}],
       "errors":[{"id":9000000005,"name":"Tester E","psid":"fake-psid-5","code":"FAKE-E","free":3}],
       "harbors":[{"psid":"fake-psid-9","code":"FAKE-9"}]}
      ```
      - Tester E has a seeded harbor, so an error that leaked through as "friend" would show a fourth tile.
      - The ids 9000000001-9000000099 are synthetic, and no report may contain a friend id outside that range.
    - The **Voyage read** is `ServerStorage.DevHooks:Invoke("Voyage", "<name>")` (Server). An expected read names only the fields it checks.
    - The **UI read** and the **Layout read** are the Client snippets in "Voyages and friends walkthrough (M5b, cycle 15)".
    - **Stand** is `require(game.ServerStorage.AgentHelpers.AgentControl).teleport("<name>", Vector3.new(21, 7.5, 248))` (a reported transport), then 2 s of waiting, then on the Client `prompt:InputHoldBegin(); prompt:InputHoldEnd()` on `workspace.Map.HarborCove.VoyageBoard.Board.VoyagePrompt`. Expect `VoyageOpen == true` within 1 s.
    - **Fire** is a Client call `game.ReplicatedStorage.Remotes.<Remote>:FireServer(...)`. Two fires of one remote are always spaced by more than its RemoteCooldowns value (Voyage_Request and Harbor_Join: at least 2.5 s).
  - **Render gate.** Every play session passes cycle 13's render gate first.
  - **Dev attributes.** Every one is set in Edit before start_stop_play and cleared after play stops. Never set one while a session runs.
  0. **Game Master** (Edit reads and the repo, before any build step):
     - a. **D0** (cycle 14's chunk, with the dev list extended to `{ "DevSeedJson", "DevDataMode", "DevStoreTag", "DevDayOffset", "DevServerMode", "DevVoyagesDark", "DevRouteOnJoin", "DevFriendsJson", "DevHarborId", "DevTeleportScript" }`):
       - expect `parts=306 prompts=28 | Berth=8 Gangplank=8 Interactable=21 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`;
       - the step-3 listing shows 39 scripts and 7 remotes.
     - b. Repo:
       - `git diff --stat 8aab75b -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
       - `gamemaster/releases/.schema-snapshot.json` reads version 2, hash 36631f4f719c5d56.
     - c. Compile headroom:
       - PlayerData compiles with loadstring plus 83 extra top-level locals (+84 fails), Main with +131, and HudController with +33;
       - a lower figure is a note for the scripter, not a stop.
     - d. **W0**, the VoyageBoard footprint (read-only):
       ```lua
       local hits = {}
       for _, p in workspace:GetPartBoundsInBox(CFrame.new(21, 7.55, 252), Vector3.new(6, 6.9, 2), OverlapParams.new()) do
       	if not p:IsA("Terrain") then table.insert(hits, p:GetFullName()) end
       end
       local down = workspace:Raycast(Vector3.new(21, 20, 252), Vector3.new(0, -30, 0))
       return (if #hits == 0 then "clear" else table.concat(hits, ",")) .. " | floor="
       	.. (if down then down.Instance:GetFullName() .. string.format("@%.1f", down.Position.Y) else "none")
       ```
       - Expect `clear | floor=Workspace.Map.Shore.BeachMain@4.0`.
       - Any hit, or another floor, is HIGH for the architect. Move nothing.
     - e. **Glyph capture** (the cycle-11 method, GothamBold 40 px): 🌊, 👥 and 👤, each alone. The recorded fallbacks:
       - 🌊 → "⛵" in the OpenSea Voyages row, with the WaveGlyph hidden;
       - 👥 → FriendsIcon hidden;
       - 👤 → the Fallback as an empty disc (Text "", BackgroundTransparency 0, UICorner 0.5).
       - The Game Master writes the chosen glyphs into the scripter's Task.
  - **Steps 1 and 2 run in parallel.** Neither depends on the other, because the board is not in Workspace in Edit.
  1. **world-builder** (Edit):
     - It creates the Folder `ServerStorage.WorldTemplates`.
     - It clones `Workspace.Map.HarborCove.ChartBoard` into it as `VoyageBoard`, and sets `PivotTo(CFrame.new(21, 4, 252))`.
     - It removes the clone's ChartGui, ChartPrompt and ChartBoard tag, and keeps Interactable with `InteractKind = "Voyage"`.
     - It adds the `VoyageBoard` tag, `VoyageGui`/`VoyageLabel` and `VoyagePrompt`, per World Layout.
     - Nothing is added to Workspace.
     - The report reads:
       - `TOTAL PART COUNT: 306 / 320`;
       - `ZONES BUILT: ServerStorage.WorldTemplates.VoyageBoard (template, 2 parts)`;
       - `TAGGED OBJECTS: VoyageBoard 1 (template), Interactable 22`;
       - `SPAWN: HarborSpawn unchanged`.
     - Verify with **W2** (Edit, read-only):
       ```lua
       local CS = game:GetService("CollectionService")
       local m = game:GetService("ServerStorage").WorldTemplates.VoyageBoard
       local b, f = m.Board, m.Frame
       local names = {}
       for _, d in m:GetDescendants() do if d:IsA("BasePart") then table.insert(names, d.Name) end end
       table.sort(names)
       local p = b:FindFirstChild("VoyagePrompt")
       local gui = b:FindFirstChild("VoyageGui")
       local leftover = 0
       for _, d in m:GetDescendants() do
       	if d.Name == "ChartGui" or d.Name == "ChartPrompt" or CS:HasTag(d, "ChartBoard") then leftover += 1 end
       end
       local look, pv = b.CFrame.LookVector, m:GetPivot().Position
       local function r(x) return math.round(x) + 0 end
       return string.format("parts=%s pivot=%d,%d,%d look=%d,%d,%d atomic=%s board=%s,%s,%s frame=%s tags=%s,%s kind=%s prompt=%s|%s|%s|%s|%s|%s|%s gui=%s,%d label=%s leftover=%d ws=%s",
       	table.concat(names, ","), r(pv.X), r(pv.Y), r(pv.Z), r(look.X), r(look.Y), r(look.Z),
       	tostring(m.ModelStreamingMode == Enum.ModelStreamingMode.Atomic),
       	tostring(b.CanCollide), tostring(b.CanQuery), tostring(b.CanTouch), tostring(f.CanCollide),
       	tostring(CS:HasTag(b, "VoyageBoard")), tostring(CS:HasTag(b, "Interactable")), tostring(b:GetAttribute("InteractKind")),
       	p and p.ActionText or "-", p and p.ObjectText or "-", p and p.KeyboardKeyCode.Name or "-", p and tostring(p.HoldDuration) or "-",
       	p and tostring(p.MaxActivationDistance) or "-", p and tostring(p.RequiresLineOfSight) or "-", p and tostring(p:GetAttribute("AfterTreasure")) or "-",
       	gui and gui.Face.Name or "-", gui and gui.PixelsPerStud or 0,
       	gui and gui:FindFirstChild("VoyageLabel") and gui.VoyageLabel.Text or "-",
       	leftover, tostring(workspace.Map.HarborCove:FindFirstChild("VoyageBoard")))
       ```
       Expect `parts=Board,Frame pivot=21,4,252 look=0,0,-1 atomic=true board=false,true,false frame=true tags=true,true kind=Voyage prompt=⛵ Voyage||E|0|8|false|true gui=Front,50 label=⛵ leftover=0 ws=nil`.
  2. **luau-scripter**, in this order (Script Modifications, "Cycle 15"):
     - Balance → Content → MatchmakingRules → PlayerData → CargoService → HarborRegistry → TeleportPort → FriendsPort → MatchmakingService;
     - then the 4 RemoteEvents, the CrewGui/VoyageCurtain/VoyageBeacon instances and CrewController;
     - then Main → HudController.
     - Verify:
       - **V1, the route table** (Edit, on a clone):
         ```lua
         local m = require(game:GetService("ServerScriptService").Services.MatchmakingRules:Clone())
         local B = { live = true, routeOnJoin = true, mode = "OpenSea", reason = "Public", writable = true, graduated = false, followUserId = 0 }
         local function with(t) local c = table.clone(B) for k, v in t do c[k] = v end return c end
         local A, D, X = 9000000001, 9000000004, 9000000099
         local cases = {
         	{ with({ live = false }), "Stay", "Dark" }, { with({ live = "true" }), "Stay", "Dark" },
         	{ with({ routeOnJoin = false }), "Stay", "StudioOff" },
         	{ with({ mode = "Harbor", reason = "Reserved" }), "Stay", "Harbor" }, { with({ mode = "Harbor", reason = "Disabled" }), "Stay", "Harbor" },
         	{ with({ mode = "Harbor", reason = "StudioDefault" }), "Stay", "Harbor" },
         	{ with({ reason = "Vip", followUserId = A, followFriend = true, followHarbor = true }), "Stay", "Vip" },
         	{ with({ writable = false }), "Stay", "NotSaving" },
         	{ B, "ReserveSolo", "Ungraduated" }, { with({ graduated = true }), "Stay", "Graduated" },
         	{ with({ followUserId = A, followFriend = true, followHarbor = true }), "JoinHarbor", "FollowHarbor" },
         	{ with({ graduated = true, followUserId = A, followFriend = true, followHarbor = true }), "JoinHarbor", "FollowHarbor" },
         	{ with({ followUserId = A, followFriend = true, followPresent = true, followHarbor = true }), "Stay", "FollowFriend" },
         	{ with({ followUserId = D, followFriend = true, followPresent = true }), "Stay", "FollowFriend" },
         	{ with({ followUserId = X, followFriend = false, followPresent = true }), "ReserveSolo", "Ungraduated" },
         	{ with({ followUserId = 0.5, followFriend = true, followHarbor = true }), "ReserveSolo", "Ungraduated" },
         	{ with({ followUserId = -1, followFriend = true, followHarbor = true }), "ReserveSolo", "Ungraduated" },
         	{ with({ followUserId = A, followFriend = "true", followHarbor = true }), "ReserveSolo", "Ungraduated" },
         	{ with({ graduated = true, followUserId = A, followFriend = true, followHarbor = false, followPresent = false }), "Stay", "Graduated" },
         	{ with({ reason = "StudioAttribute" }), "ReserveSolo", "Ungraduated" }, { with({ graduated = "true" }), "ReserveSolo", "Ungraduated" },
         }
         local failed = {}
         for i, c in cases do
         	local o, r = m.route(c[1])
         	if o ~= c[2] or r ~= c[3] then table.insert(failed, string.format("%d: %s/%s", i, tostring(o), tostring(r))) end
         end
         local nf = { { "Harbor", A, false }, { "Ungraduated", A, true }, { "Graduated", A, true }, { "Ungraduated", 0, false }, { "Vip", 5, false } }
         for i, c in nf do if m.needsFollowFacts(c[1], c[2]) ~= c[3] then table.insert(failed, "nf" .. i) end end
         return #failed .. " failed " .. table.concat(failed, "; ")
         ```
         Expect `0 failed `.
       - **V2, the other pure tables** (Edit, on a clone):
         ```lua
         local m = require(game:GetService("ServerScriptService").Services.MatchmakingRules:Clone())
         local failed = {}
         local function check(label, got, want) if got ~= want then table.insert(failed, label .. "=" .. tostring(got)) end end
         for i, c in {
         	{ { isStudio = true }, true }, { { isStudio = true, devDark = true }, false }, { { isStudio = true, devDark = "true" }, true },
         	{ { isStudio = false, openSeaEnabled = false }, false }, { { isStudio = false, openSeaEnabled = true }, true },
         	{ { isStudio = false, openSeaEnabled = "true" }, false }, { { isStudio = false, openSeaEnabled = true, devDark = true }, true },
         	{ { isStudio = "yes", openSeaEnabled = false }, false },
         } do check("live" .. i, m.voyagesLive(c[1]), c[2]) end
         for i, c in {
         	{ true, true, 1, 1, true }, { true, true, 0, 1, false }, { true, false, 5, 1, false }, { true, true, 0 / 0, 1, false },
         	{ true, true, "1", 1, false }, { "true", true, 1, 1, false }, { true, true, 2, 1, true },
         } do check("grad" .. i, m.graduated(c[1], c[2], c[3], c[4]), c[5]) end
         local function hint(raw) local r = m.cleanHint(raw, 42, 20) return if r then table.concat(r, ",") else "nil" end
         local twentyOne, twenty = {}, {}
         for i = 1, 21 do twentyOne[i] = 100 + i end
         for i = 1, 20 do twenty[i] = 100 + i end
         check("h1", hint({}), ""); check("h2", hint({ 1, 2, 2, 42, 3 }), "1,2,3"); check("h3", hint({ 1.5 }), "nil")
         check("h4", hint({ 0 }), "nil"); check("h5", hint({ -3 }), "nil"); check("h6", hint({ 2 ^ 53 + 2 }), "nil")
         check("h7", hint({ [1] = 1, [3] = 3 }), "nil"); check("h8", hint({ a = 1 }), "nil"); check("h9", hint(twentyOne), "nil")
         check("h10", #string.split(hint(twenty), ","), 20); check("h11", hint("x"), "nil"); check("h12", hint({ 1, "2" }), "nil")
         for i, c in {
         	{ "Failure", 1, 3, "retry" }, { "Failure", 3, 3, "final" }, { "Flooded", 2, 3, "retry" }, { "GameFull", 1, 3, "final" },
         	{ "GameEnded", 1, 3, "final" }, { "Unauthorized", 1, 3, "final" }, { "IsTeleporting", 1, 3, "ignore" },
         	{ "Success", 1, 3, "final" }, { nil, 1, 3, "final" }, { "Failure", 0.5, 3, "final" },
         } do check("t" .. i, m.teleportRetry(c[1], c[2], c[3]), c[4]) end
         return #failed .. " failed " .. table.concat(failed, "; ")
         ```
         Expect `0 failed `.
       - **V3, Balance and Content** (Edit, on a clone of Shared):
         ```lua
         local Shared = game:GetService("ReplicatedStorage").Shared:Clone()
         local B, C = require(Shared.Config.Balance), require(Shared.Config.Content)
         local rc, v, t, h = B.RemoteCooldowns, B.Voyage, B.Teleport, B.Harbors
         local rows = {}
         for _, r in C.Voyages do table.insert(rows, r.Id .. ":" .. r.FromMode .. ":" .. tostring(r.NeedsGraduation)) end
         local out = string.format("cool=%s,%s,%s,%s voyage=%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d teleport=%d,%d,%d,%d harbors=%s,%d,%d,%d,%d,%d,%d,%d,%d friends=%d grad=%d enabled=%s voyages=%s messages=%d idx=%d,%d,%d,%d,%d",
         	rc.Voyage_Request, rc.Harbor_FriendHint, rc.Harbor_Join, rc.VoyagePrompt,
         	v.PromptMaxDistance, v.MaxDistance, v.CheckHz, v.OpenConfirmSeconds, v.ConfirmSeconds, v.HandoffSaveWaitSeconds,
         	v.HandoffTimeoutSeconds, v.CurtainMaxSeconds, v.FailCooldownSeconds, v.MaxPerSession, v.JoinFactsSeconds, v.HintWaitSeconds,
         	t.MaxAttempts, t.RetryBackoffSeconds, t.FloodedBackoffSeconds, t.FakeInitDelaySeconds,
         	h.MapName, h.RefreshSeconds, h.ExpirySeconds, h.FreshSeconds, h.ClaimSeconds, h.BootFindSeconds, h.BaseUnitsPerMinute,
         	h.UnitsPerPlayerPerMinute, h.MaxHintIds,
         	B.Friends.CacheSeconds, B.Graduation.MinBankedVoyages, tostring(B.Server.OpenSeaEnabled), table.concat(rows, ","), #C.Messages,
         	C.MessageIndex.BankFirst, C.MessageIndex.MoorFirst, C.MessageIndex.FriendHarborGone, C.MessageIndex.VoyageFailed, C.MessageIndex.NotSavingVoyage)
         Shared:Destroy()
         return out
         ```
         Expect `cool=2,30,2,0.5 voyage=8,14,4,1,3,10,45,50,10,10,5,5 teleport=3,2,5,1 harbors=HoldFastHarbors_v1,60,180,90,60,30,40,80,20 friends=60 grad=1 enabled=false voyages=OpenSea:Harbor:true,Harbor:OpenSea:false messages=35 idx=31,32,33,34,35`.
       - **Compile.** Every changed and new Source compiles: loadstring returns a function, which is never called. Also PlayerData with +81, Main with +126 and HudController with +33 extra top-level locals.
       - **Format.** `stylua --check` is clean on the 12 files.
       - **script_grep**, each pattern on its own, over code lines, not comments:
         - `OpenSeaEnabled = false` appears once, in Balance. `Server%.OpenSeaEnabled` appears only in Main.
         - `TeleportService` and `ReservedServerAccessCode` appear only in TeleportPort. `MemoryStoreService` appears only in HarborRegistry, and `IsFriendsWith` only in FriendsPort.
         - `GetFriendsOnline` and `GetUserThumbnail` appear only in CrewController.
         - `SetTeleportData`, `GetJoinData` and `TeleportData`: no hit.
         - Dev literals:
           - the quoted literal `"DevVoyagesDark"` appears only in Main;
           - `"DevRouteOnJoin"`, `"DevFriendsJson"`, `"DevHarborId"` and `"DevTeleportScript"` appear only in MatchmakingService;
           - each `GetAttribute(` of a Dev constant sits under an IsStudio branch.
         - `"Handoff"` as a SetAttribute name: PlayerData only (through `HANDOFF.Attribute`).
         - `print%(`: new hits only in MatchmakingService and HarborRegistry, each starting `[HF-M5]`.
         - `PlayerData.update`: no new caller. `draft%.`: no new hit.
         - Graduation: `[%w_%]]%.graduated%f[^%w_(]` (a field access, not `MatchmakingRules.graduated(`) has no hit, and `graduated%s*=` appears only in PlayerSchema's DEFAULTS row.
         - `[^%.%w]wait%(`, `[^%.%w]spawn%(`, `loadstring` and `TODO`: no new hit.
         - `TextBox`: no hit under StarterGui.
       - **Length.** Every byte-identical script matches its mirror length: PlayerSchema, BankService, BoardingService and ShipRegistry above all.
       - The scripter starts no play session.
  3. **Game Master:** mirror and mirror-gate (pre-review).
     - Expect 44 scripts, including the five new files, and PASS:
       - no S0-S3;
       - no R1 (each client->server handler has its CrewController caller, and Harbor_FriendList has no server handler);
       - no R3, and no E4 (every MemoryStore call is `pcall(map.X, map, ...)`);
       - no F1.
     - `git diff --stat 8aab75b -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing.
     - Re-run W0 and W2: the same lines.
     - Pass the reviewer `schema-guard: clean against v2 36631f4f719c5d56; PlayerSchema byte-identical`.
  4. **luau-reviewer.** Focus:
     - **The second store module (sign-off).** HarborRegistry:
       - resolves MemoryStoreService lazily, in pcall, only when live and not in Studio. The Memory adapter is the only Studio path, and its UpdateAsync does not yield between read, transform and write;
       - writes every call as `pcall(map.X, map, …)` inside a bounded retry;
       - runs the scaled bucket, and fails closed on every error;
       - validates exact value shapes, `v == 1` and freshness through `now()`;
       - claims with one cancelling UpdateAsync transform. The transform touches no Instance, never yields and resets its outcome at its top (the PlayerData transform contract);
       - removes its keys when the harbor empties;
       - never writes a code into a print or a dev string.
       - Record the sign-off and the docs quote in the review.
     - **The handoff.**
       - Diff PlayerData against 8aab75b: additions only, as listed under Player Data "Cycle 15".
       - Walk the failure cases (Script Modifications, PlayerData).
       - Confirm that runSave with `HANDOFF.Kind` keeps the lock (`final` is false), and that beginHandoff always writes once.
       - Confirm that endHandoff never writes the store.
       - Confirm that Main's `finishJoin` holds the old joinData tail byte for byte, in the same order, except `and not skipGift` on the gift guard, and that a Stay route reaches it with no yield.
       - Confirm that devRejoin's `PlayerData.endHandoff` line is inside the Studio-only DevHooks path.
       - Confirm that `onFailed` ignores events with no live hand, no attempt in flight, or an attempt already failed, and that `finish` does nothing unless `_hand[player] == hand`. So finishJoin runs at most once per join.
       - Confirm that runVoyage re-checks its hand after every yield, and unclaims on a stale hand.
     - **Live-safety greps** (the step-2 list), plus:
       - each of the three OnServerEvent handlers runs exactly two statements first: the rate limit on the raw payload, then `if not _live then return end`;
       - `onJoin`'s first statement is `if not _live then return false end`;
       - each port's public functions refuse while dark, before any engine call;
       - no GetService of TeleportService or MemoryStoreService runs at module scope or on a dark path;
       - `init` reads no Dev attribute while dark, and returns before the board, the attributes, the loop, the seed and the prints;
       - CrewController's first effectful statement after the load wait is the VoyagesLive check.
     - **Codes and privacy:**
       - no code in any attribute, remote payload, print or dev string;
       - no TeleportData;
       - Harbor_FriendList carries userIds and free berths only;
       - DevFriendNames is written under IsStudio only;
       - every friend id in Studio is synthetic.
     - **Kid safety:** no TextBox, no player-written text, no toast that names a player, two taps before a teleport, and no gambling look.
     - **The switch:** `Balance.Server.OpenSeaEnabled` is false, and it stays false until M5g's reviewed Private-stage build.
  4b. **Game Master: sessions D, V, R and B**, after the reviewer's PASS. Install the helpers and verify `ServerStorage.AgentHelpers`; they stay installed through step 7.
     - **Session D (dark).** Edit: `DevVoyagesDark = true`, `DevServerMode = "OpenSea"`, `DevRouteOnJoin = true`, `DevFriendsJson = F`. No seed, so the player is ungraduated. Render gate; Memory store; about 10 rounds.
       - D1, 5 s after join:
         - the Voyage read shows `live=false mode=OpenSea harbor=- graduated=nil handoff= busy=false voyages=0 list=0/0 hints=0 fake=n=0 units=0 friendCalls=0 refused=-`;
         - `Players.<name>` DataState is "Ready" within 5 s of join, because the route returned at once;
         - the UI read shows `live=false board=0 prompt=nil crew=false curtain=false beacon=false open=nil handoff= graduated=nil`.
       - D2, one Client chunk, which fires and records together:
         ```lua
         local lp = game:GetService("Players").LocalPlayer
         local R = game:GetService("ReplicatedStorage").Remotes
         local n, ds = 0, 0
         local c1 = R.Ui_Notify.OnClientEvent:Connect(function() n += 1 end)
         local c2 = lp:GetAttributeChangedSignal("DataState"):Connect(function() ds += 1 end)
         for _ = 1, 50 do
         	R.Voyage_Request:FireServer(1)
         	R.Harbor_FriendHint:FireServer({ 9000000001 })
         	R.Harbor_Join:FireServer(1, 1)
         	task.wait(0.1)
         end
         task.wait(2)
         c1:Disconnect()
         c2:Disconnect()
         return n .. "," .. ds
         ```
         Expect `0,0`. Then the Voyage read is unchanged: `hints=0 fake=n=0 units=0 friendCalls=0 refused=-`.
       - D3: `get_console_output` shows no `[HF-M5]` line and no error.
       - Stop play; confirm Edit; clear the four attributes.
     - **Session V (lit).** Edit: `DevSeedJson = G`, `DevFriendsJson = F`, `DevHarborId = "fake-psid-9"`. Render gate; Memory store; about 60 rounds.
       - **V4, 6 s after join:**
         - the Voyage read shows `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 friendCalls=5 refused=-`, with units above 0;
         - the UI read shows `live=true board=2 prompt=true crew=false curtain=false beacon=true open=nil handoff= graduated=true`;
         - on the Client, `PlayerGui.ShipwrightBeacon.Enabled == false` and `PlayerGui.ChartBeacon.Enabled == false`;
         - `Invoke("Registry", "<name>", "member:<UserId>")` shows `psid=fake-psid-9 fresh=true`, and `"peek:fake-psid-9"` shows `members=1 claims=0 free=3 code=set`;
         - the console shows `[HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=yes` and `[HF-M5] Harbor listed=true`.
       - **V5, the freeze:**
         - `Invoke("Handoff", "<name>", "probe")` → `applied`, then `"begin"` → `ok saved`.
         - The `Session` JSON shows `"handoff":true`, the attribute `Handoff` is "Sailing", and DataState stays "Ready".
         - `"probe"` → `refused`, `Invoke("SaveNow", "<name>")` → `busy`, and `"begin"` → `refused refused`.
         - `PeekStore(<UserId>)` shows `_lock.id` equal to the Session lockId.
         - `"end"` → `ended`. Then `"probe"` → `applied`, the Handoff attribute is nil, and the Session shows `"handoff":false`.
       - **V6, the lock refresh:** `"begin"` → `ok saved`. PeekStore's `_lock.at` is within 5 s of `os.time()`: the handoff's one write refreshed the lock.
       - **V7, a release during a freeze.** From V6's freeze, `Invoke("Rejoin", "<name>")` → `started`. Within 5 s:
         - the Session outcome is `Loaded`, with `"handoff":false`;
         - DataState is Ready, and the `Handoff` attribute is nil (devRejoin's endHandoff);
         - PeekStore's `_lock.id` is the new Session lockId, not the old one.

         So the release wrote the frozen snapshot and cleared the lock, and the load acquired it with no Held wait.
       - **V8, the LOST path** (the last of the handoff drills):
         - `"probe"` → `applied`, then `Invoke("SeedLock", <UserId>, 0)` → `locked`, then `"begin"` → `refused lost`;
         - DataState is "Unsaved", a NotSaved toast shows, and the Handoff attribute is nil;
         - then `Invoke("SeedLock", <UserId>, -1)` → `unlocked`, and `Invoke("Rejoin", "<name>")` → DataState Ready.
       - **V9, a voyage away from the board:** Fire `Voyage_Request(1)` without Stand. After 2 s the Voyage read shows `fake=n=0 voyages=0 refused=Distance`.
       - **V10, a final failure:**
         - Stand. `Invoke("VoyageFake", "<name>", "FailInit:GameFull")` → `script n=1`.
         - In one Client chunk, connect the D2 recorders (also keep Ui_Notify's first argument), Fire `Voyage_Request(1)`, wait 3 s and return `n,ds,first`. Expect `1,0,34`.
         - The Voyage read shows `handoff= busy=false voyages=1 fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull`, and the Toast text is "Couldn't set sail. You're still here ⚓".
         - The UI read shows `curtain=false open=false`, and the wallet reads visible with "🟡 100".
         - The character root is within 2 studs of the Stand point, and the ship's BerthIndex is unchanged.
         - Wait 11 s before the next voyage (FailCooldownSeconds).
       - **V11, a retry, then the Studio "success":**
         - Stand, `VoyageFake "FailInit:Flooded,Succeed"`, then Fire `Voyage_Request(1)`.
         - After 8 s: `handoff=Sailing busy=true fake=n=3 last=OpenSea:-:code=-:attempts=2:result=Succeed`, with `curtain=true`.
         - Then `VoyageFake "end"` → `ended`. The read shows `handoff= busy=false`, and the VoyageFailed toast shows. Wait 11 s.
       - **V11b, a leave during a voyage:**
         - Stand, `VoyageFake "Succeed"`, then Fire `Voyage_Request(1)`. Within 3 s the read shows `handoff=Sailing busy=true fake=n=4`.
         - Then `Invoke("Rejoin", "<name>")` → `started`. Within 5 s:
           - the read shows `handoff= busy=false voyages=0`;
           - the Session shows outcome `Loaded` and `"handoff":false`;
           - PeekStore's `_lock.id` equals the new Session lockId, and DataState is Ready;
           - no `[HF-M5] Unfreeze` line appears for this voyage (clear never unfreezes).
       - **V12, attempts run out:** Stand, `VoyageFake "FailInit:Failure,FailInit:Failure,FailInit:Failure"`, Fire `Voyage_Request(1)`. After 10 s: `fake=n=7 last=OpenSea:-:code=-:attempts=3:result=FailInit:Failure`, `handoff=`, and VoyageFailed. Wait 11 s.
       - **V13, throws:** `"Throw,Throw,Throw"`, with the same flow. After 8 s: `fake=n=10 last=OpenSea:-:code=-:attempts=3:result=Throw`, `handoff=`. Wait 11 s.
       - **V14, BankFirst:**
         - `Invoke("GiveChest", "<name>", "Small", 1)` → `given`, and `Invoke("Cargo", "<name>")` shows one rack chest.
         - Stand, then Fire `Voyage_Request(1)`. The Toast reads "Bank your treasure first 🟡", fake n is unchanged at 10, and the read shows `handoff= refused=Cargo`.
         - Then `Invoke("Rejoin", "<name>")` (the leave clears the chest), and wait for DataState Ready.
       - **V15, friend harbors:**
         - `Invoke("FriendHint", "<name>", "[9000000001,9000000002,9000000003]")` → `accepted`. Wait 3 s, Stand, and wait 3 s more (a panel-open re-hint may bump the version). Note `list=<v>/3`.
         - Fire `Harbor_Join(2, <v>)` (Tester B, free 0) → FriendHarborGone, `refused=Full`, fake n unchanged.
         - Wait 2.5 s. Fire `Harbor_Join(1, <v> - 1)` → FriendHarborGone, `refused=Version`, and the list re-sent: the read still shows `list=<v>/3`.
         - `VoyageFake "expire:9000000003"` → `expired`. Wait 2.5 s, Stand, then Fire `Harbor_Join(3, <v>)` → FriendHarborGone, `refused=Gone`, `handoff=`, fake n unchanged.
         - Wait 11 s (FailCooldownSeconds).
       - **V16, the claim race:** `Invoke("Registry", "<name>", "race:fake-psid-2")` → `won=1 lost=1`.
       - **V17, the registry fails closed:**
         - Note `<w>`, the current list version.
         - `Invoke("Registry", "<name>", "throttle:2")` → `throttle n=2` (the two tries of one `u_` read). Then `Invoke("FriendHint", "<name>", "[9000000001]")` → `accepted`. After 5 s: `list=<w+1>/0`.
         - `FriendHint "[9000000001]"` again → `accepted`. After 5 s: `list=<w+2>/1`, with friendCalls unchanged from the previous read (the cached verdict).
         - `FriendHint "[9000000099]"` → `accepted`. After 5 s: `list=<w+3>/0`, with friendCalls up by 1.
         - With `busy=false`: `FriendHint '{"a":1}'` → `refused`, and a 21-id array → `refused`.
       - **V18, a join with the Studio success:**
         - At least 11 s after V15's last FriendHarborGone: Stand, `VoyageFake "Succeed"`, `FriendHint "[9000000001]"`, wait 5 s, and note `<v>`. Then Fire `Harbor_Join(1, <v>)`.
         - Within 3 s: `handoff=Sailing busy=true fake=n=11 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed`, and `peek:fake-psid-1` shows `members=2 claims=1 free=1 code=set`.
       - **V18b, expiry and the bucket** (from V18's frozen state):
         - `Registry "clock:61"` → `clock=61`. `peek:fake-psid-1` shows `claims=0 free=2`: an expired claim is not counted.
         - `Registry "clock:100"` → `member:9000000001` → `absent` (stale).
         - `Registry "clock:0"` → `member:9000000001` → `psid=fake-psid-1 fresh=true`.
         - `VoyageFake "end"` → `ended`.
         - `Registry "bucket:0"` → `bucket=0`. Note `<w>`. `FriendHint "[9000000001]"` → after 5 s `list=<w+1>/0`, with friendCalls unchanged.
         - `Registry "bucket:reset"`.
       - **V19:** `get_console_output` shows the Handoff, Claim, Teleport, InitFailed and Unfreeze lines in the Script Modifications formats. No line contains a code, and there is no error.
       - Stop play; confirm Edit; clear the attributes.
     - **Session R (route on join).** Edit: `DevServerMode = "OpenSea"`, `DevRouteOnJoin = true`, `DevFriendsJson = F`, `DevSeedJson = P`. Render gate; Memory store; about 25 rounds.
       - **R1, 5 s after join:**
         - the Voyage read shows `live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 fake=n=1 last=ReserveSolo:fake-rsv-1:code=ok:attempts=1:result=Succeed`;
         - DataState is "Loading", because finishJoin has not run;
         - the UI read shows `curtain=true`;
         - the console shows `[HF-M5] Join u=<UserId> load=Loaded wait=<n> route=ReserveSolo/Ungraduated`.
       - **R2, 55 s after join:**
         - `handoff= busy=false`, DataState "Ready", and the VoyageFailed toast;
         - exactly one `[HF-M5] Unfreeze u=<UserId> why=Timeout` line;
         - `Invoke("Cargo", "<name>")` shows an empty rack: the resume after a sent teleport skipped the gift.
       - **R3:**
         - `Invoke("NextJoinFacts", "<name>", '{"followUserId":9000000001}')` → `set`, then `VoyageFake "FailInit:GameFull"`, then `Invoke("Rejoin", "<name>")`.
         - Within 6 s: `last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull` and `handoff=`, DataState is Ready, and the "That harbor is full now ⚓" toast shows (a GiftChest toast follows it). `peek:fake-psid-1` shows `claims=0`.
       - **R4:** NextJoinFacts `{"followUserId":9000000004,"followPresent":true}`, then Rejoin. The console shows `route=Stay/FollowFriend`, fake n is unchanged, and DataState is Ready within 5 s.
       - **R5:** NextJoinFacts `{"followUserId":9000000099}`, `VoyageFake "FailInit:GameEnded"`, then Rejoin. Expect `route=ReserveSolo/Ungraduated`, `last=ReserveSolo:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameEnded`, the VoyageFailed toast, and Ready.
       - **R6:** `Invoke("Rejoin", "<name>", G)` → `route=Stay/Graduated`, fake n unchanged, and `graduated=true`.
       - Stop play; confirm Edit; clear the attributes.
     - **Session B (BindToClose during a handoff).** Edit: `DevDataMode = "Store"`, `DevStoreTag = "c15h<n>"`, `DevSeedJson = G`. First run the M3 read-only probe; on error 7, skip B and say so. Session B makes no execute_luau store read.
       - B1: `Invoke("Handoff", "<name>", "begin")` → `ok saved`. `Invoke("Session", "<name>")` shows `"handoff":true` and `"outcome":"Loaded"` (or `"New"` on the first run of a tag).
       - B2: stop play while frozen. BindToClose releases the lock.
       - B3: start a new Play with the same attributes. Then:
         - 6 s after join, DataState is "Ready" and the Session outcome is `Loaded`;
         - the console shows `[HF-M5] Join … wait=<under 5>`, and has no "took over a held lock" line.
         - Stop; clear the attributes.
     - **Severity of a miss:** HIGH for the luau-scripter. The exceptions are W0 and W2 (world-builder), and a glyph box, which is a MEDIUM for the luau-scripter's Content swap.
  5. **ui-designer** (CLAUDE.md step 4b):
     - it styles CrewGui, VoyageCurtain and VoyageBeacon per the UI Brief;
     - it adds `CrewGui.UIAnimations` with a weak-keyed `wired` table;
     - it checks the text arithmetic;
     - it judges the Game Master's session-V captures: the open panel with three tiles, the armed GoButton ring, the curtain, the beacon over the board, and the VoyageFailed toast;
     - it never changes Text.
     - Expect `UI DESIGNED: 3`.
  6. **roblox-playtester**, with the Tags table and these expectations:
     - **Test 1:** 45 scripts. The five new ones exist, with `--!strict` and substance.
     - **Test 2:** MatchmakingRules is pure. No new TODO, `wait(` or `spawn(` outside `task.`.
     - **Test 3:** 11 remotes. Voyage_Request, Harbor_FriendHint and Harbor_Join have OnServerEvent handlers and CrewController callers. Harbor_FriendList has FireClient only.
     - **Test 4:**
       - 306 Workspace parts;
       - `ServerStorage.WorldTemplates.VoyageBoard` with 2 parts (W2's line);
       - no VoyageBoard in Workspace in Edit;
       - 1 SpawnLocation, unchanged.
     - **Test 5:**
       - CrewGui, VoyageCurtain and VoyageBeacon exist, Enabled false, Scale-sized and landscape-safe;
       - every button is at least 0.12 of screen height, and there is no TextBox;
       - the U+1FA99, U+1FA9C and U+2715 scan is clean.
     - **Test 6:**
       - tags VoyageBoard 1 and Interactable 22;
       - Balance and Content match V3;
       - `Server.OpenSeaEnabled == false`.
     - **Test 7:** 306 parts; the kid-safety greps are unchanged.
     - **Test 8:** the lit boot is clean: `VoyagesLive=true` and `[HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=-`, with no warn beyond PlayerData's existing mode line and no error.
  7. **computer-player**, two calls, each after the render gate:
     - a. **Call H,** the unseeded M1 + Fight regression (cycle 14's call H verbatim), with `DevVoyagesDark = true` set in Edit (live parity).
       - Before step 1 it runs the UI read. Expect `live=false board=0 prompt=nil crew=false curtain=false beacon=false`.
       - The quality gate needs `Level completed: yes` with `CourseComplete == true` and `ShipsSunk >= 1`, plus `recoveries=0` on every gate steer.
       - Clear DevVoyagesDark afterwards.
     - b. **Call V,** "Voyages and friends walkthrough (M5b, cycle 15)", verbatim. The quality gate needs `Level completed: yes`, with its proof read.
     - Treasure, Charts and Open Sea Part A do not run: no cargo, bank, chart or open-sea rule changed. CargoService gains one read-only function, which call V and V14 exercise.
  8. **Game Master:**
     - **Pre-flight additions:**
       - run scripts/Uninstall.luau and verify that AgentHelpers is gone;
       - re-run D0 and expect `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`. The prompt count includes the template's VoyagePrompt, and dev covers the 10 names;
       - W2 is unchanged;
       - mirror-gate PASS with no S0-S3;
       - the grep finds `OpenSeaEnabled = false` in Balance.
     - **After STAGED:** `node T-Interactive/pipeline/foreman.mjs schema-snapshot --stage-version <n> --staged-commit <the cycle-15 mirror commit>` should print unchanged (v2 36631f4f719c5d56). Say so.
     - **Buglist:** no change (M5b folds in no bug).
     - **next_planned:**
       - drop the "M5b Harbors and friends (…)" row whole;
       - add, before the M5c row: "M5b2 Party routing (before M5g; dark on live servers). MatchmakingRules.route gains party facts and a ReserveParty outcome, capped at #World.HarborBerthOrder; members beyond the cap Stay with one toast. Party members' harbors come from SocialService:GetPartyAsync (server-only, pcall, fail closed; FriendsPort gains the call and a NextJoinFacts fake). The group teleport uses one reserved code, with a per-member beginHandoff and a per-member TeleportInitFailed/endHandoff. Pure rows cover 1-4 members, a member already in a harbor, and a party larger than the free berths. Proof: the route rows and a solo NextJoinFacts drill (one real player plus synthetic members); the multi-member teleport is proven only in Aiden's M5g live test. Finish the M5g live script's party step L9.";
       - rewrite the "M5g Live enablement (Aiden's gates) …" row as: "M5g Live enablement (Aiden's gates), in order, after M5b2 is staged. A reviewed change sets Server.OpenSeaEnabled true in a build staged only to the Private stage. Aiden answers the cycle-15 friend-visit question and sets Max Players (the cycle-14 addendum to #9). Aiden runs 'The M5g live script' (architecture.md, PLAY-TEST WALKTHROUGH) L0-L13 with two friended accounts; a fail reverts the flag in the next build. Going public (live_publish) only after a pass. SetTeleportGui and a ReplicatedFirst arrival screen land with it."
     - **decisions.md:**
       - HarborRegistry is the second store module: MemoryStore, map HoldFastHarbors_v1, s_/h_/u_ keys, the reviewer's sign-off. The docs quote "The data in MemoryStoreService is isolated between Studio and production" (2026-09-30); Studio still uses only the Memory adapter.
       - The reserving server writes `s_<psid>` and the reserver's `u_`, because a reserved server cannot learn its own code. Codes never leave server memory, and no TeleportData is sent or read.
       - The atomic berth claim on `h_<psid>` is the harbor cap, because Max Players is set per place. A harbor that empties removes its keys.
       - The MemoryStore bucket per server is 40 + 80 × #Players units a minute.
       - The handoff needs no schema change: a session field plus the Handoff attribute. `_lock` is unchanged, DataState never reads "Saving", there is no early take-over token, and there is always one lock-keeping write.
       - Route on join runs before markReady, the gift and the chart. A failed voyage resumes them, and a watchdog resume after a sent teleport skips the gift.
       - An ungraduated player who follows a verified friend stays with that friend (Stay/FollowFriend). Presence is checked before the harbor.
       - The friend list returns only through Harbor_FriendList, never a Player attribute. The Studio client never calls GetFriendsOnlineAsync, and friends in Studio are synthetic.
       - The dark predicate is voyagesLive/VoyagesLive, plus the DevVoyagesDark live-parity path.
       - `[HF-M5]` server-output lines, in fixed formats, are M5g's evidence channel.
       - The intro is session-only (no toast, no saved flag).
       - Party routing moves to M5b2.
       - Rejected, with reasons from gamemaster/reports/cycle-015/roblox-architect.md (DECISION SUMMARY):
         - the M5b1/M5b2 split of the hint and join;
         - a FriendHarbors player attribute;
         - DataState "Saving" as the freeze;
         - a `_lock` save counter;
         - a separate TeleportRetryRules module;
         - the optional real-MemoryStore Studio smoke drill;
         - a dev FailSave hook;
         - the VoyageIntro toast;
         - a per-harbor rejoin cooldown;
         - destination re-check `j_` keys;
         - a 6-character code hash in logs;
         - clearing Handoff in onJoin.
     - **waiting_on_aiden:**
       - the cycle-15 entry (WAITING ON AIDEN) was already added at step 2;
       - now file the M5g live script entry: `{ "gate": "live_publish", "ask": "M5g live friends test, for later: after M5b2 and the M5g Private-stage build with the open-sea switch on are staged, run 'The M5g live script' in gamemaster/architecture.md (PLAY-TEST WALKTHROUGH, steps L0-L13) with your account and a friended alt, and report each step's read (F9 > Log > Server lines starting [HF-M5], and the on-screen reads). Nothing to do before then.", "since": "<staging date>" }`.
     - **ROLLBACK line:** "git revert --no-edit 8abbfd2..<last cycle-15 commit>. This reverts every cycle-15 commit; 8abbfd2, the cycle-14 step-8 record, stays. In Studio (Edit):
       - first re-sync the 7 changed scripts (Balance, Content, MatchmakingRules, Main, PlayerData, CargoService, HudController) from the reverted mirror, so Main no longer asserts the four remotes;
       - then destroy:
         - ServerScriptService.Services.MatchmakingService, TeleportPort, FriendsPort and HarborRegistry;
         - StarterGui.CrewGui, VoyageCurtain and VoyageBeacon;
         - ReplicatedStorage.Remotes.Voyage_Request, Harbor_FriendHint, Harbor_Join and Harbor_FriendList;
         - ServerStorage.WorldTemplates (2 parts).

       No data step: no schema or saved-field change, and Content gained rows only. No live MemoryStore key was ever written, because the switch stayed off. Restoring an earlier stage version in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14;
>>>>>>> REPLACE

### P43 — Build Order: slice list
<<<<<<< FIND
  - **M5b** Harbors and friends (dark on live servers): friends routing with Studio fakes, the lock-keeping handoff, derived graduation, the VoyageBoard.
  - **M5c**
=======
  - **M5b** Harbors and friends (cycle 15, dark on live servers): friends routing with Studio fakes, the lock-keeping handoff, derived graduation, the VoyageBoard and the friends panel (above).
  - **M5b2** Party routing (dark on live servers): ReserveParty, GetPartyAsync party harbors, per-member handoffs.
  - **M5c**
>>>>>>> REPLACE

### P44 — Part Budget: HarborCove additions row
<<<<<<< FIND
| HarborCove additions [M3 5, M4 1, cycle 12 2, M5a 77, M6 5] | 90 | FigureheadDisplay (Plinth, PlinthTrim, 3 figureheads); BankZone; ChartBoard (Board, Frame) [cycle 12];
=======
| HarborCove additions [M3 5, M4 1, cycle 12 2, M5a 77, M5b 2, M6 5] | 92 | FigureheadDisplay (Plinth, PlinthTrim, 3 figureheads); BankZone; ChartBoard (Board, Frame) [cycle 12]; [cycle 15, M5b] VoyageBoard (Board, Frame), in Workspace only while VoyagesLive (the template sits in ServerStorage);
>>>>>>> REPLACE

### P45 — Part Budget: reserve row
<<<<<<< FIND
| Reserve | 210 | live-ops rows,
=======
| Reserve | 208 | [cycle 15] 210 before M5b's VoyageBoard (+2); live-ops rows,
>>>>>>> REPLACE

### P46 — Part Budget: total line
<<<<<<< FIND
The total is 2800 of the 2800 budget, including the 210 reserve (246 before cycle 14).
=======
The total is 2800 of the 2800 budget, including the 208 reserve (210 before cycle 15, 246 before cycle 14).
>>>>>>> REPLACE

### P47 — Part Budget: M5b slice
<<<<<<< FIND
**M5a slice (cycle 14):**
=======
**M5b slice (cycle 15):**
- **Workspace in Edit:** 306 BaseParts, unchanged. The world-builder reports `TOTAL PART COUNT: 306 / 320`.
- **ServerStorage:** + `WorldTemplates.VoyageBoard` 2. Sloop 179, LootModels 6, ShipParts 6 and ProjectileParts 2 are unchanged.
- **Runtime:**
  - on a dark live server: +0 (the board is never cloned);
  - on a lit server: +2 (the clone). The beacon, curtain and panel are GUI: 0 parts.
- **Runtime peak** (lit harbor, four berths): 306 + 2 + 4 × (180 + 12 + 2) + 179 + 24 + 4 × 6 + 4 + 12 + 40 = 1,367 of 2,800.
- The 2,800 total holds, with the reserve at 208.

**M5a slice (cycle 14):**
>>>>>>> REPLACE

### P48 — PLAY-TEST WALKTHROUGH: cycle-15 order
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
**Cycle 14 (M5a Open Sea foundations).**
=======
## PLAY-TEST WALKTHROUGH
**Cycle 15 (M5b Harbors and friends).** The quality gate runs in the order that Build Order "M5b Harbors and friends (cycle 15)" gives:
- the Game Master's D0, W0, W2 and V1-V3 (Edit);
- sessions D, V, R and B;
- computer-player call H, the unseeded M1 + Fight regression with `DevVoyagesDark = true` (live parity: `live=false`, no board, no M5b UI);
- computer-player call V, "Voyages and friends walkthrough (M5b, cycle 15)", at the end of this section.

The cycle's goal and proof are call V's. "The M5g live script" at the end of this section is Aiden's, for M5g, and is never quality-gate evidence.

**Cycle 14 (M5a Open Sea foundations).**
>>>>>>> REPLACE

### P49 — PLAY-TEST WALKTHROUGH: the M5b walkthrough, the M5g live script, and Risk Areas
<<<<<<< FIND
## Risk Areas
- **HIGH [cycle 14]: the open sea going public before friends routing is proven live.**
=======
### Voyages and friends walkthrough (M5b, cycle 15)
**Goal:** as a graduated kid in a lit Studio harbor:
1. open the VoyageBoard's panel and see your synthetic friends' harbors;
2. try a voyage that fails, and stay put with everything intact;
3. set sail for a friend's harbor.

**Proof** (Server). Within 5 s of the second tap on the Tester A tile (step 7), both of these hold:
- `Players.<name>` attribute `Handoff == "Sailing"`, written by PlayerData.beginHandoff;
- the Voyage read (`ServerStorage.DevHooks:Invoke("Voyage", "<name>")`, MatchmakingService with TeleportPort's fake) contains `handoff=Sailing busy=true voyages=2` and `fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed`.

**Setup** (Game Master, before the call):
- the helpers are installed;
- in Edit: `DevSeedJson = G` (Build Order M5b Terms, with `<today>` computed in the same call), `DevFriendsJson = F` and `DevTeleportScript = "FailInit:GameFull,Succeed"`;
- no DevServerMode (Harbor), no DevVoyagesDark, no DevRouteOnJoin and no DevHarborId;
- the render gate has passed;
- the round budget is 30, and the wall clock is 25 min.
- The computer-player starts and stops this session. Its only DevHooks call is the pure read "Voyage".

**Controls:**
- E for VoyagePrompt, or `PlayerGui.ShipHud.ActionButton`, which mirrors it;
- clicks on:
  - `PlayerGui.CrewGui.VoyagePanel.VoyageRow.GoButton`;
  - `PlayerGui.CrewGui.VoyagePanel.FriendsRow.FriendsList.Friend1` (Tester A) and `Friend2` (Tester B);
  - `PlayerGui.CrewGui.VoyagePanel.Header.CloseButton`;
- every send takes two clicks on the same button within 3 s;
- character_navigation on the pier and the beach.

**Hazards per zone:**
- `Workspace.Map.HarborCove` and `Workspace.Map.Shore`: open water lies east of the pier deck (x > 12) below z 244. Walk by the pier foot, never the straight line from the pad.
- The curtain covers the screen while it is up. That is expected, not a freeze.

**Steps:**
1. Spawn at `Workspace.Map.HarborCove.HarborSpawn`. Six seconds after join:
   - the Voyage read shows `live=true mode=Harbor harbor=- graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0`;
   - the UI read shows `live=true board=2 prompt=true crew=false curtain=false beacon=true open=nil handoff= graduated=true`;
   - on the Client, `PlayerGui.ShipwrightBeacon.Enabled == false` and `PlayerGui.ChartBeacon.Enabled == false`.
2. character_navigation to (0, 7.5, 246), the pier foot on BeachMain, then to (21, 7.5, 248), the VoyageBoard stand point. Never cut the corner: there is water at x 12-16, z < 244. Press E. Within 1 s:
   - `VoyageOpen == true`;
   - the UI read shows `crew=true beacon=false`;
   - `PlayerGui.ShipHud.ActionButton.Visible == false`.
3. Run the Layout read. Expect `go=🌊 goOn=true badge=false friends=Friend1:Tester A,Friend2:Tester B,Friend3:Tester C dim=Friend2 minButtonPx=<at least 44> textboxes=0`. With the 🌊 fallback, expect `go=⛵`.
4. Click GoButton twice within 3 s. The freeze lasts only about 1 s here; step 7 proves the curtain. Within 6 s:
   - the Toast shows "Couldn't set sail. You're still here ⚓";
   - the UI read shows `curtain=false crew=false handoff=`;
   - the Voyage read shows `handoff= busy=false voyages=1 fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull`;
   - `DataState == "Ready"`;
   - the wallet reads visible with "🟡 100";
   - your root is within 2 studs of step 2's point.
5. Wait 11 s. Press E again: the panel opens. Click `Friend2` (Tester B) once: nothing happens (dimmed, Interactable false).
6. Wait 3 s (a panel-open re-hint may refresh the list), then run the Layout read again. Friend1 still reads `Tester A`, and `dim=Friend2`.
7. Click `Friend1` (Tester A) twice within 3 s.
   - Within 2 s: `Handoff == "Sailing"`, and the UI read shows `curtain=true`.
   - Within 5 s the Voyage read shows `handoff=Sailing busy=true voyages=2 fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed`. This is the proof.
8. Stop play at once (`start_stop_play`, `is_start: false`) and confirm Edit. The fake "Succeed" leaves the session frozen, so this is always the last step.

**Abort if** the build is broken, not the player:
- `live=false` or `board=0` at step 1: a setup error; report it to the Game Master;
- E at the stand point never sets VoyageOpen;
- a two-click send shows no Toast within 6 s at step 4, or no curtain within 2 s at step 7;
- `fake=` changes at step 5 (a dimmed tile sent).

VoyageUI read (Client):
```lua
local lp = game:GetService("Players").LocalPlayer
local pg = lp:WaitForChild("PlayerGui")
local RS = game:GetService("ReplicatedStorage")
local cove = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("HarborCove")
local board = cove and cove:FindFirstChild("VoyageBoard")
local parts = 0
if board then for _, d in board:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end end
local prompt = board and board:FindFirstChild("VoyagePrompt", true)
local function on(name) local g = pg:FindFirstChild(name) return if g then tostring(g.Enabled) else "missing" end
local wallet = pg:FindFirstChild("ShipHud") and pg.ShipHud:FindFirstChild("DoubloonLabel")
return string.format("live=%s board=%d prompt=%s crew=%s curtain=%s beacon=%s open=%s handoff=%s graduated=%s wallet=%s:%s",
	tostring(RS:GetAttribute("VoyagesLive")), parts, tostring(prompt and prompt.Enabled), on("CrewGui"), on("VoyageCurtain"),
	on("VoyageBeacon"), tostring(lp:GetAttribute("VoyageOpen")), tostring(lp:GetAttribute("Handoff") or ""),
	tostring(lp:GetAttribute("Graduated")), tostring(wallet and wallet.Visible), wallet and wallet.Text or "-")
```

Layout read (Client; while the panel is open):
```lua
local pg = game:GetService("Players").LocalPlayer.PlayerGui
local panel = pg.CrewGui.VoyagePanel
local go = panel.VoyageRow.GoButton
local names, dims, minPx, boxes = {}, {}, math.huge, 0
for _, b in pg.CrewGui:GetDescendants() do
	if b:IsA("TextBox") then boxes += 1 end
	if b:IsA("GuiButton") and b.Visible and b.AbsoluteSize.Y > 0 then minPx = math.min(minPx, b.AbsoluteSize.Y) end
end
for _, t in panel.FriendsRow.FriendsList:GetChildren() do
	if t:IsA("TextButton") and t.Visible then
		table.insert(names, t.Name .. ":" .. t.NameLabel.Text)
		if t.Dim.Visible and not t.Interactable then table.insert(dims, t.Name) end
	end
end
table.sort(names)
table.sort(dims)
return string.format("go=%s goOn=%s badge=%s friends=%s dim=%s minButtonPx=%.0f textboxes=%d", go.Glyph.Text,
	tostring(go.Visible and go.Interactable), tostring(go.Badge.Visible), table.concat(names, ","), table.concat(dims, ","), minPx, boxes)
```

### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
Nothing here runs before M5g. It proves on real servers what Studio cannot: TeleportService, MemoryStore, IsFriendsWith, platform follow, and the cross-server lock handoff on `HoldFastPlayer_v1`.
- **Evidence:**
  - Account A (Aiden, the place owner) reads F9 > Log > Server. Only the owner sees server output. Every step names the `[HF-M5]` lines to screenshot, in the formats of Script Modifications, "Cycle 15". No line ever shows an access code.
  - Account B's reads are on B's screen.
  - Aiden never runs scripts against the live store. The one optional store read (L5) is Creator Hub's read-only viewer.

- **L0 Preconditions:**
  - M5b2 is staged.
  - The M5g build (`Server.OpenSeaEnabled = true`) is STAGED to the Private stage only.
  - Max Players is set (the cycle-14 addendum to #9).
  - The cycle-15 friend-visit answer is applied.
  - A and B are Roblox friends, and both can join the Private place. A has banked at least once there (graduated). B is new or ungraduated.
- **L1 A joins** from the place page.
  - Read: `[HF-M5] Boot mode=OpenSea reason=Public live=true harbor=-`, then `[HF-M5] Join u=<A> load=Loaded wait=<n> route=Stay/Graduated`.
  - On screen: the VoyageBoard stands on the east beach, and A's ship is at Berth1 or 2.
- **L2 B follows A** (Roblox friends list → Join).
  - Read (A's F9): `[HF-M5] Join u=<B> load=<New|Loaded> wait=<n> route=Stay/FollowFriend`.
  - B's avatar appears in A's server: friends who follow land together, even ungraduated.
- **L3 B voyages home.** B goes to the board, where the Go tile reads "🏠 Harbor", and taps it twice.
  - A's F9: `[HF-M5] Handoff u=<B> ok=true result=saved`, `[HF-M5] Reserve u=<B> ok=true`, `[HF-M5] Teleport u=<B> kind=ReserveSolo attempt=1`.
  - B's screen: the blue curtain, then a harbor with only B in it, B's ship at Berth1, and the tutorial where B left it.
  - Pass: B's HUD is back within 10 s of the curtain dropping. A wait near 25 s means the take-over ran: record it as a FAIL.
- **L4 A joins B's harbor.**
  - Optional, with L5: first note `_lock.id` of the key `u_<A>` in Creator Hub.
  - A goes to the board. The friends row shows one tile, with B's DisplayName and "⚓ 3". A taps it twice.
  - A's F9, before leaving: `[HF-M5] Handoff u=<A> ok=true result=saved`, `[HF-M5] Claim u=<A> ok=true`, `[HF-M5] Teleport u=<A> kind=JoinHarbor attempt=1`.
  - A arrives and sees B. A's F9 (now the harbor server's log): `[HF-M5] Harbor listed=true` (from the harbor's boot), then `[HF-M5] Join u=<A> load=Loaded wait=<10 or less> route=Stay/Harbor`, and no "took over a held lock" line.
  - A's DoubloonLabel equals its value before L4.
- **L4b Follow into a harbor.**
  - With B alone in B's harbor, A leaves the game, then joins B from the Roblox friends list.
  - If the platform lands A on a public server with FollowUserId set, that server's F9 (A can read it) shows `[HF-M5] Join u=<A> … route=JoinHarbor/FollowHarbor`, then `[HF-M5] Claim u=<A> ok=true`.
  - A then arrives in B's harbor: `route=Stay/Harbor`.
  - If the platform refuses the follow outright, record the platform message. The friends panel (L4) remains the proven path.
- **L5 (optional) The lock moved.** Creator Hub → the experience → Data Stores → HoldFastPlayer_v1 → key `u_<A>`, read-only: `_lock.id` starts with a different server GUID from the one noted at L4. Never edit.
- **L6 Bank, then voyage.**
  - In B's harbor, A fetches one chest from Treasure Isle.
  - At the board, with the chest on the rack, A taps Go twice. The toast is "Bank your treasure first 🟡", with no curtain.
  - A banks ("+N 🟡 banked!", DoubloonLabel D). Within 10 s, A taps "🌊 Open sea" twice.
  - A lands on a public server with DoubloonLabel still at D. A's F9: `[HF-M5] Join u=<A> … route=Stay/Graduated`.
- **L7 A gone harbor.**
  - B is alone in B's harbor. A, on a public server, opens the board: B's tile shows. A keeps the panel open.
  - B leaves the game, so B's harbor empties and removes its keys.
  - Within 20 s, A taps B's (now stale) tile twice.
  - Read: the toast "That harbor is full now ⚓" and no curtain after it. A's F9 shows `[HF-M5] Handoff u=<A> ok=true …`, then `[HF-M5] Unfreeze u=<A> why=Gone`, and no Teleport line.
- **L8 A full harbor.** This needs four more accounts. Without them, record "proven in Studio, drill V16".
- **L9 Party** (M5b2 writes it): A and B party up in the Roblox app, with B ungraduated, then join from the place page. Both land in the same harbor.
- **L10 A failed teleport.** A real TeleportInitFailed cannot be forced on purpose. If any voyage in L3-L7 shows the curtain drop and "Couldn't set sail. You're still here ⚓":
  - read A's F9: `[HF-M5] InitFailed u=<…> result=<Name> decision=<retry|final>` and `[HF-M5] Unfreeze u=<…> why=<…>`;
  - check that the player is in the same server with an unchanged DoubloonLabel, and that a bank right after works.
  - If none happens, record "not observed; proven in Studio (V10-V13, R2)".
- **L11 Direct join, then unfriend.**
  - B plays the place from its page, not following.
  - On B's screen: the curtain within 10 s of spawning, then a harbor with only B in it.
  - If B landed on A's server, A's F9 shows `[HF-M5] Join u=<B> … route=ReserveSolo/Ungraduated`, `[HF-M5] Reserve u=<B> ok=true` and `[HF-M5] Teleport u=<B> kind=ReserveSolo attempt=1`. Otherwise record "server not observed; on-screen proof only".
  - A opens the board: B's tile shows. A unfriends B in the Roblox app, then reopens the board after 60 s: there is no B tile.
- **L12 No loop.** A, in any harbor, leaves and plays the place again from its page. A lands on a public server with exactly one `[HF-M5] Join u=<A> … route=Stay/Graduated` line and no Teleport line.
- **L13 Switch-off parity** (the next build, with `OpenSeaEnabled = false`): no VoyageBoard on the beach, no `[HF-M5]` line in F9, and no friends panel.
- **Result:** pass or fail per step, with the screenshots. Any FAIL reverts the switch in the next build (the M5g rule).

## Risk Areas
- **HIGH [cycle 15]: a dark live server doing anything new.**
  - Mitigations:
    - one boot predicate (`VoyagesLive`), and no Dev attribute read while dark;
    - the two-statement rule on every new remote;
    - `onJoin` returns false first;
    - every port guards itself, with lazy services;
    - the board stays in ServerStorage;
    - the client fails closed on the attribute;
    - D0's `dev=0` pre-flight.
  - Proof: session D (remote spam with a recorder, `units=0 friendCalls=0 fake=n=0`, no UI, no `[HF-M5]` line), call H under DevVoyagesDark, and the reviewer's greps.
- **HIGH [cycle 15]: the handoff losing or duplicating a kid's doubloons.**
  - Mitigations:
    - the freeze covers update, canWrite and autosave;
    - one lock-keeping write, always, and the teleport only after "saved";
    - the release and close paths are untouched and write the frozen snapshot;
    - no early take-over;
    - a `hasAny` re-check after the freeze;
    - failure events matched to their attempt, and `finish` once per hand.
  - Proof: V5-V8, V10-V13, V11b, R2 and B1-B3.
  - Residual: the store-error (FAILED) branch has no Studio injection, so it is proven by code read. It shares LOST's return.
- **MEDIUM [cycle 15]: real platform paths cannot run in Studio.**
  - TeleportService, IsFriendsWith, MemoryStore quotas and platform follow into reserved servers are proven only in M5g. On follow, Roblox staff on the DevForum say the platform "should" land the follower in a public server with FollowUserId set.
  - Mitigations: the real adapters are three engine calls each; follow is never the only path (the panel); the M5g live script (L4b).
- **MEDIUM [cycle 15]: MemoryStore quota and a registry outage.**
  - Mitigations: the 30 s hint cooldown, verify before read, the scaled bucket per server (40 + 80 × #Players), and fail closed on every error.
  - Proof: V17 and V18b.
- **MEDIUM [cycle 15]: a friend can find and visit a kid's harbor whatever the kid's or the friend's Roblox privacy settings say.** The game cannot read those settings, and a modified client can hint any of its friends. Aiden decides before M5g (WAITING ON AIDEN, cycle 15).
- **LOW [cycle 15]: a hung live teleport.** It keeps the kid under the curtain for up to 45 s before the watchdog unfreezes them. The curtain says what is happening, and a resume after a sent teleport skips the daily gift until the next join.
- **LOW [cycle 15]: a raced or over-cap arrival.**
  - A claim can expire before a slow arrival.
  - An arrival past the four berths gets the existing HarborFull toast and no ship.
  - A joiner whose harbor emptied mid-flight lands in a fresh, unlisted instance, alone.
  - The atomic claim, and the key removal when a harbor empties, make all three rare (V16).
- **LOW [cycle 15]: a voyage drops an untaken daily map.** The map is session-only and is destroyed as on any leave. Accepted: the claim was saved, and the BankFirst guard covers chests only.
- **LOW [cycle 15]: party members are routed one by one until M5b2.** This is reachable only with the switch on, and M5g requires M5b2.
- **LOW [cycle 15]: the board sits behind a freshly spawned kid.** The VoyageBeacon is its landmark. It waits for the Shipwright and Chart beacons, so a kid on a first bank sees one invitation at a time.
- **HIGH [cycle 14]: the open sea going public before friends routing is proven live.**
>>>>>>> REPLACE

### P50 — Mobile Checklist and WAITING ON AIDEN: cycle 15
<<<<<<< FIND
  - Workspace holds 306 parts in Edit, and 1,365 at the four-berth harbor peak.

## WAITING ON AIDEN
Cycle 14 (M5a) raises one entry:
=======
  - Workspace holds 306 parts in Edit, and 1,365 at the four-berth harbor peak.

- [x] M5b (cycle 15):
  - "⛵ Voyage" has a touch path: a tap, or the ActionButton.
  - GoButton, StayButton and the friend tiles are about 0.25 of screen height, and CloseButton is 0.138. All are clear of both CoreGui corners.
  - The two-tap rule keeps a stray scroll from teleporting.
  - The curtain is not interactive.
  - Workspace holds 306 parts in Edit, and 1,367 at the lit four-berth harbor peak (+0 on a dark live server).

## WAITING ON AIDEN
Cycle 15 (M5b) raises one entry. It blocks nothing before M5g:
- { "gate": "live_publish", "ask": "Before the open sea goes live (M5g): a kid's friends can see that the kid is in a harbor (and its free berths) and visit it from the voyage panel. The game cannot read anyone's Roblox 'who can join me' or online-visibility setting, and a modified client can ask about any of its friends, not only the ones Roblox shows online. So any Roblox friend of anyone in a harbor (including a visitor's friends) could find and join it, even if the kid set those stricter. Keep friend visits as built, limit visits to friends of the harbor's first player, or turn visits off until a 'friends welcome' switch exists?", "since": "2026-09-30" }

At M5b staging (Build Order step 8), the Game Master also files the M5g live script entry (live_publish, for later). It asks nothing until M5g.

Cycle 14 (M5a) raises one entry:
>>>>>>> REPLACE

### P51 — WAITING ON AIDEN: the M5g script note
<<<<<<< FIND
  - The M5b cycle writes a step-by-step script. Each step names the read that proves it: `ServerMode`/`ServerModeReason` on the destination, the player's `DataState`, the PeekStore lock owner and save count, and the `Ui_Notify` after a failed teleport.
=======
  - Cycle 15 wrote it: "The M5g live script", at the end of PLAY-TEST WALKTHROUGH, steps L0-L13 (with L4b). The reads are:
    - the owner-visible `[HF-M5]` server-output lines (F9);
    - on-screen HUD and toast reads;
    - one optional read-only Creator Hub store view.

    PeekStore and save counts cannot be read on a live server, so no step uses them.
>>>>>>> REPLACE

### P52 — Sources: cycle 15
<<<<<<< FIND
Sources:
- Cycle 14 (TYPE B re-check and M5 facts, 2026-09-30):
=======
Sources:
- Cycle 15 (TYPE B re-check and M5b facts, 2026-09-30):
  - [Navy Tycoon](https://www.roblox.com/games/111063824758310/Navy-Tycoon)
  - [Navy War](https://www.roblox.com/games/113987393426315/Navy-War)
  - [Harbor Havoc](https://www.roblox.com/games/3891618314/Harbor-Havoc)
  - [TeleportService (Roblox creator-docs)](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/TeleportService.yaml) (survey read)
  - [Memory stores (Roblox creator-docs)](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/cloud-services/memory-stores/index.md) (survey read)
  - [Developer Console (Roblox creator-docs)](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/studio/developer-console.md) (survey read)
  - [Reserved servers don't know their own access code (DevForum)](https://devforum.roblox.com/t/reserved-servers-dont-know-their-own-access-code/2056854) (survey read)
  - [Send players to start place if they attempt to follow a friend into a reserved server (DevForum)](https://devforum.roblox.com/t/send-players-to-start-place-if-they-attempt-to-follow-friend-into-a-reserved-server/1456086?page=2) (survey read)
- Cycle 14 (TYPE B re-check and M5 facts, 2026-09-30):
>>>>>>> REPLACE

### P53 — Files read: cycle 15
<<<<<<< FIND
Files read (cycle 14):
=======
Files read (cycle 15):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md (header, changelog 14, Service Architecture, Scripts Detail M5, Data Flow, Config M5 rows, Content Messages, Player Data, World Layout HarborCove and HarborSpawn, Tags, UI Brief, Signature Moments, Connection Point, Script Modifications head, Progression Arc, Build Order M5a, Part Budget, PLAY-TEST WALKTHROUGH (cycle 14 and Open Sea), Risk Areas head, Mobile Checklist, WAITING ON AIDEN, Sources)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\src-mirror\ (Main (joinData, leave, devRejoin, forwardDev, callDev, onDevInvoke), PlayerData (reconcile, mergeSeed, runSave, autosave, onHeartbeat, waitFor, releaseBody), MatchmakingRules, RateLimiter, Balance (Data rows), Content (Messages, LoadoutSlots, the look prices), BankService (credit, grantGift), CargoService (the holders, clear, devGive), ChartService (stateFor), ChartController (the beacon), ShipwrightController (refreshBeacon, allDefaults, canAffordNewLook), HudController (the _shipwright wiring and tag scan))
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\pipeline\lib\gates\remote-audit.mjs (R1, R3), exploit-lint.mjs (E4)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\state.json (stats), gamemaster\reports\cycle-014\ (the world-builder count, the playtester's mirror commit, the publisher's rollback range)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md

Files read (cycle 14):
>>>>>>> REPLACE

=== DECISION SUMMARY ===
**Scope.** Cycle 15 builds the whole core of friends routing:
- MatchmakingRules: voyagesLive, graduated, route, needsFollowFacts, cleanHint and teleportRetry;
- MatchmakingService;
- TeleportPort, FriendsPort and HarborRegistry, with a Studio fake or a Memory adapter;
- the PlayerData handoff;
- the four remotes;
- the VoyageBoard template;
- CrewGui, VoyageCurtain and VoyageBeacon;
- the drills and the M5g live script.

Everything can be proven with solo local Play, DevHooks, pure tables and recording fakes. R1 is met because every handler ships with its CrewController caller in the same build. PlayerSchema stays v2 and byte-identical, so there is no v3 and no schema flag for Aiden.

**Moved to a later slice:**
- **M5b2 (new, before M5c): party routing.** This covers ReserveParty, GetPartyAsync party harbors and per-member handoffs. A multi-member teleport needs two real players in one server, which solo Play cannot give.
- **M5g: SetTeleportGui and a ReplicatedFirst arrival screen.** They cannot be tested in Studio, and each would be a live TeleportService call on the client.

**Verifier findings: accepted and folded in.** 1, 3/33, 4, 5/20, 6, 7/41, 8/28/38, 9/23/37, 10, 11/24, 12/34, 13, 14/40, 15, 16, 17, 18, 19/32, 21, 22, 25, 26, 29, 30, 31, 36, 42, 43, 44, 45, 46, 48.

Notes on how some were folded:
- **29, always write:** checked against PlayerData. AutosaveSeconds is 120, and a failed autosave of a clean session does not pull the next save forward. So a clean handoff could meet a `_lock.at` near 240 s old, against LockStaleSeconds 300. HANDOFF.Clean is gone, and V6, B1, L3 and L4 expect `saved`.
- **19/32, seed G:** checked against Content prices (Mint, Plum and Lemon cost 50; every other priced look costs 150 or more), mergeSeed (ownedCosmetics merges, loadout merges per field, and dailyClaims replaces the whole map), reconcile (CoralRed is a price-0 row, so it stays equipped), ShipwrightController.refreshBeacon and ChartController (the beacon shows only while Open).
- **3/33, GiveChest slot:** CargoService.devGive requires a slot (mirror line 1044), so V14 passes slot 1 and expects `given`.

**Verifier findings: rejected or changed, with reasons.**
- **2 (expect beacon=false and add a G2 drill):** superseded by 19/32. Changing G turns both earlier beacons off, so `beacon=true` is provable in V4 and in call V step 1 without a second seed.
- **27, clearing Handoff inside onJoin:** rejected in favour of 34, the line in Main's Studio-only devRejoin. On a live server the Player is destroyed, so only the Studio Rejoin keeps a stale attribute, and live code stays untouched. 27's module-wide `_listSeq` was taken, and so was its re-hint margin (+1 s).
- **35, `_listVersion` per UserId:** replaced by 27's module-wide `_listSeq`, which is simpler and just as monotonic. 35's "hint on every Ready edge" and "V15 starts with a dev hint" were accepted.
- **30c and 17, the bucket size:** the idea of a scaled bucket was accepted, but with a base of 40, not 120, and not a flat 400. With 120 per server plus 80 per player, many one-player harbors would overdraw the experience quota: 120·S + 80·CCU > 1000 + 120·CCU once S exceeds about 12 servers with one player each. With 40 per server, 40·S ≤ 40·CCU always holds.
- **22, the "wait up to 5 s for a mid-handoff friend's psid":** kept, but bounded by the same `Voyage.JoinFactsSeconds` deadline as the whole follow gather (30a), not by a second timer.
- **39, V18b:** kept, with two changes. `clock:<s>` also pauses the seeded refresher, which would otherwise rewrite `at` mid-drill and make the freshness read timing-dependent. The bucket check asserts `list=/0` with friendCalls unchanged, not "units unchanged", because a local harbor refresh can legitimately spend units within the window.
- **42, L7 rewrite:** L7 now has B leave the game after A's tile is drawn, not "B voyages to the open sea". An ungraduated B has no Open-sea button, since the row NeedsGraduation. The Studio twin `leave:<psid>` was dropped: `devExpire` in V15 produces the same state (s_, h_ and u_ gone), and the zero-member removal is proven by code read and L7.
- **43, L2b:** folded into L11 ("Direct join, then unfriend"). This also gives L11 the setup that finding 31 asked for, without a second direct-join step.
- **47, a Client DataState-edge recorder across R1-R2:** dropped. An execute_luau chunk cannot reliably live for 50 s. "Once" is proven by exactly one `Unfreeze why=Timeout` line, by finish's hand identity (a reviewer check), and by the empty rack from skipGift. The rest was accepted: the read moves to 55 s, and the curtain listener is connected before any DataState wait.
- **16, "TutorialComplete == true" as the R2 read:** replaced by the reads above, whose outcomes are defined under seed P.

**Survey proposals: rejected or changed** (everything not listed here was accepted as proposed):
- **Survey 1 (spec vs as-built):**
  - The M5b1/M5b2 split of Harbor_FriendHint, Harbor_Join and the panel: rejected. They are provable with synthetic friends, R1 is met by landing them with CrewController, and the task asks to keep them.
  - #4's `_lock.n` save counter: rejected. `_lock` keeps its shape, and the owner-visible `[HF-M5]` lines replace the counter.
  - #7's FriendHarbors player attribute: rejected. It replicates to every client, so it would leak a kid's friend ids. Survey 4's server-to-client Harbor_FriendList is used instead.
  - #10's "hook in BankService": changed. MatchmakingService listens to the ChestsBanked attribute and to prompt opens, so BankService stays byte-identical.
  - #12, the ungraduated follow: decided by the architect, not asked. The route is Stay/FollowFriend, because Aiden's brief says friends land together, and M5c's Protected voyages cover new players.
  - #16's C3, a solo harbor for an over-cap arrival: rejected. The atomic claim prevents that arrival, and the existing HarborFull toast applies.
- **Survey 2 (platform and testability):**
  - #7's GetPartyAsync: moves to M5b2, with party routing.
  - #8's separate TeleportRetryRules module: rejected in favour of `MatchmakingRules.teleportRetry`, keeping one pure rules module. MaxAttempts is 3, not 5, so a kid waits at most about 15 s behind the curtain.
  - #9's "PeekStore save count": dropped, because the store holds none. The FAILED save branch is proven by code read: FailNext affects only the acquire, and a new injection would edit runSave.
  - #11's optional real-MemoryStore Studio smoke drill: rejected. No proof needs it, and it would add a Studio path to the second store module.
- **Survey 3 (data, security, privacy):**
  - H3, "endHandoff pulls the next save forward": rejected. A frozen profile has nothing dirty.
  - T1: the 30 s timeout is raised to 45 s, above LockWaitSeconds. The 60 s fail cooldown is cut to 10 s, and a refusal inside it still gets a toast, so a button is never dead.
  - P3/P4, friend of a friend and host consent: sent to Aiden as one live_publish-gated question for M5g, now worded with the full exposure (finding 25). It is not an M5b build item.
  - P5's destination re-check with `j_` keys: rejected as redundant. A reserved server can be entered only with a code, codes never leave servers, and the `h_` claim records the arrival.
  - A1's 6-character code hash in logs: rejected. Logs print no code at all, and the fake records only `code=ok|bad`.
  - V3's pickup and Stow guard lines in CargoService: rejected. The `hasAny` re-check after the freeze covers that window without touching CargoService's handlers.
  - J2's Protected flag on a failed ungraduated route: rejected for M5b. The player Stays, and M5c's existing protectedVoyagesLeft already protects new players.
  - K1's per-harbor rejoin cooldown: rejected. MaxPerSession, the fail cooldown and Aiden's visit question cover it.
  - C4's rewording of #32: not needed. The claim caps a harbor at 4 whatever Max Players is.
  - Script step (7), a fifth join: it needs five accounts. It is proven in Studio (V16) and is optional live (L8).
- **Survey 4 (experience and UI):**
  - The VoyageIntro toast: rejected. It would be a fourth invitation on the first bank, so the beacon alone is used.
  - The "keep DataState Saving" option: rejected. A separate Handoff attribute is used instead.
  - DevTeleportFake: renamed DevTeleportScript, and it takes a list of tokens.
  - The computer-player's BankFirst and expire steps: moved to the Game Master's drills (V14, V15), so the player makes no DevHooks writes.

**Verified against files:**
- Main: joinData's order (markReady → grantGift → ChartService.onJoin), devRejoin, forwardDev, callDev, and GiveChest's argument forwarding;
- PlayerData: the conditions update and canWrite test, that FailNext affects only the acquire, AutosaveSeconds 120 and LockStaleSeconds 300, runSave's `final`, waitFor defined before canWrite, mergeSeed's rules, and the u_ DataStore key prefix;
- closeAll's Memory-mode early return, which is why session B uses a Studio DataStore;
- CargoService: its holders (`_carried`, `_shipCargo`, `_held`, `_floating`) and devGive's slot check;
- ChartService.stateFor, and ChartController's Open-only beacon;
- ShipwrightController.refreshBeacon;
- Content: the look prices, and Messages at 30 rows;
- BankService.credit bumping voyagesBanked;
- HudController's `_shipwright` wiring and its DigSpot/ChartBoard scan;
- the gates: R1 and R3 in remote-audit.mjs, and E4 in exploit-lint.mjs (the dot-form `pcall(map.X, …)` never matches);
- mirror 14b = 8aab75b, and 306 parts (world-builder, cycle 14).

=== WAITING ON AIDEN ===
- { "gate": "live_publish", "ask": "Before the open sea goes live (M5g): a kid's friends can see that the kid is in a harbor (and its free berths) and visit it from the voyage panel. The game cannot read anyone's Roblox 'who can join me' or online-visibility setting, and a modified client can ask about any of its friends, not only the ones Roblox shows online. So any Roblox friend of anyone in a harbor (including a visitor's friends) could find and join it, even if the kid set those stricter. Keep friend visits as built, limit visits to friends of the harbor's first player, or turn visits off until a 'friends welcome' switch exists?", "since": "2026-09-30" }
- (Not an entry now. The Game Master files the M5g live script entry, also live_publish, at M5b staging. Its text is in Build Order step 8.)

Sources:
- [Navy Tycoon](https://www.roblox.com/games/111063824758310/Navy-Tycoon)
- [Navy War](https://www.roblox.com/games/113987393426315/Navy-War)
- [Harbor Havoc](https://www.roblox.com/games/3891618314/Harbor-Havoc)
- [Navy Simulator](https://www.roblox.com/games/6068707488/Navy-Simulator)
- [Ship.](https://www.roblox.com/games/72782079601798/Ship)

PATCHES COMPLETE