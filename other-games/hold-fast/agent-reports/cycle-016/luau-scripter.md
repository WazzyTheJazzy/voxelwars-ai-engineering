=== SCRIPTER REPORT ===
Cycle: 16
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117; Team Create; also the Private stage, currently v185)
Report path: gamemaster/reports/cycle-016/luau-scripter.md
Architecture: gamemaster/architecture.md (18,238 lines, 0d6da3c; changelog "Cycle 16", Script Modifications "Cycle 16" lines 6521-7614, Build Order M5b2 step 1 lines 14052-14186)
Mode: C complex feature (TYPE C-SYSTEMIC, a system extended; dark on live servers)
Task: TYPE C "M5b2 Party routing", Build Order step 1: Script Modifications "Cycle 16" applied in the order Balance → Content → MatchmakingRules → HarborRegistry → FriendsPort → MatchmakingService, against mirror 15c (f2e5cc0).

Method: Studio was first proved equal to mirror 15c (45/45 scripts by bytes and djb2; `equal=45 differ=0 extra=0 missing=0 helpers=false`). The six Sources were then built locally from the mirror copies. A Node patch script applied every hunk, and each hunk's anchor had to occur exactly once. Every code block was lifted verbatim from architecture.md. The built files were formatted with StyLua, checked (stylua, selene, and a full Foreman mirror-gate on a scratch copy of mirror 15c), pushed, and then proved in Studio by byte length and FNV-1a hash (and djb2) equal to the local files.
- Balance, Content, MatchmakingRules, HarborRegistry and FriendsPort went in as surgical multi_edit hunks, as the architecture says.
- MatchmakingService was a chunked whole-Source rewrite:
  - six chunks at function boundaries were held in the MCP plugin VM (`_G.__c16`, cleared afterwards; nothing was saved in the place);
  - each chunk was proved by length and FNV-1a before assembly;
  - the assembled Source was compiled with loadstring (never called) before `.Source` was assigned once.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 712 -> 719 lines; 34734 -> 35194 bytes; FNV-1a 7b869306, djb2 1958914714) — header line 8; `Party = { CacheSeconds = 5, MaxMembers = 6, RecordSeconds = 60 }` after Friends, verbatim. Server.OpenSeaEnabled stays false. [surgical, 2 hunks]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 811 -> 814 lines; 27936 -> 28174 bytes; FNV-1a abfc3024, djb2 3373925408) — header line 18; Messages row 36 `{ Id = "PartyHarborFull", Text = "Your party's harbor is full ⛵" }` after NotSavingVoyage, with its comment. [surgical, 2 hunks]
- ServerScriptService.Services.MatchmakingRules (ModuleScript, 219 -> 288 lines; 7726 -> 11169 bytes; FNV-1a 5384aef1, djb2 1415009649) — changes:
  - header line 5;
  - the seven RouteFacts party fields;
  - ROUTE gains ReserveParty (multi-line table);
  - MAX_PARTY_ID_CHARS, isPartyText and partyFull;
  - the two party blocks around the unchanged follow block in route;
  - the route comment's first sentence;
  - needsPartyFacts after needsFollowFacts.
  modeFor, voyagesLive, graduated, needsFollowFacts, cleanHint and teleportRetry are byte-identical. [surgical, 9 hunks]
- ServerScriptService.Services.HarborRegistry (ModuleScript, 906 -> 941 lines; 27921 -> 29161 bytes; FNV-1a 909c1bbb, djb2 273744735) — header lines 19-20; announce replaced by the spec's (extraClaims computed before the transform, capped at cap() - 1, reserver skipped, one expiresAt for all claims in the same h_ transform); forget after withdraw. Everything else byte-identical; no `:SetAsync(` / `:UpdateAsync(` / `:RemoveAsync(` text. [surgical, 5 hunks: header, signature+comment, extras loop, transform claims, forget]
- ServerScriptService.Services.FriendsPort (ModuleScript, 111 -> 277 lines; 3227 -> 9266 bytes; FNV-1a a0071af, djb2 3976461167) — changes:
  - header lines 8-14;
  - the AwayMember, PartyFake and PartyAnswer types;
  - MAX_PARTY_ID_CHARS and FAKE_PARTY_ERROR;
  - `_social`, `_partyFakes`, `_partyCache` and `_partyCalls`;
  - after clear: isUserId, partyIdOf, partyPeers, awayRows, livePartyAway and partyAway;
  - after devCalls: devSetParty and devPartyCalls.
  init, isFriend, clear and devCalls are byte-identical. [surgical, 6 hunks]
- ServerScriptService.Services.MatchmakingService (ModuleScript, 1195 -> 1771 lines; 39991 -> 61126 bytes; FNV-1a 638ccd91, djb2 363626663) — Script Modifications items 1-14 in file order:
  - header lines 12-14; VOYAGE.LabelJoinParty; MESSAGE.PartyHarborFull; the PARTY table;
  - the PartyRecord, PartyLocal, AwayFound, DevPartyMember and DevParty types; Target.party; NextFacts.party;
  - `_parties`, `_decided` and `_joinWritable`;
  - the "Party records" section (liveRecord, closeIfIdle, partyHandDone, reserveParty, startReservation, newRecord) after sendList;
  - finish's partyHandDone; attempt's isClosing check and comment; runVoyage's `record.open += 1` and its JoinParty branch;
  - localPartyFacts, gatherPartyFacts, devPartyPort and devSeedRecord after gatherFollowFacts;
  - mirror lines 555-637 replaced by decideJoin plus the onJoin wrapper. This includes round 3's departed-member re-route (`local solo = table.clone(facts)`, `solo.partyId = ""`, `outcome, why = MatchmakingRules.route(solo)`), and PARTY has no SoloReason (grep 0);
  - clear's first lines and comment; devPartySummary and parseDevParty; devVoyage's ` partyCalls=%d party=%s`; devNextFacts' party; the dev comment.
  canVoyage, the three handlers, buildList, acceptHint, onJoinRequest, onPromptTriggered, mountBoard, onHeartbeat, parseFriend, parseDevWorld, init, onFailed, releaseStale and gatherFollowFacts are byte-identical. [rewrite, 6 chunks]
- Layout changes, none of them content changes:
  - StyLua (the formatter of record) joined decideJoin's `_joinWritable[player] = loadOutcome == VOYAGE.OutcomeNew or loadOutcome == VOYAGE.OutcomeLoaded` onto one line (97 columns).
  - The two comment lines the spec gives as single over-100-column lines ("gains …" for attempt and for clear) are wrapped by hand into two lines each.
  - The route comment is re-wrapped so the kept text follows the new first sentence.

REMOTES:
- No remote added or changed (still 11 RemoteEvents; `#ReplicatedStorage.Remotes:GetChildren()` = 11).
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex) also fired by ServerScriptService.Services.MatchmakingService with the new row 36 (PartyHarborFull), only while lit: at the decision when why == PartyFull, and when a JoinParty hand's berth claim is refused. Handled by the existing client listeners (HudController toast; CrewController frees its send lock).
- Voyage_Request (RemoteEvent, client->server, payload: destinationIndex: number) fired by StarterGui.CrewGui.CrewController, handled by ServerScriptService.Services.MatchmakingService — unchanged.
- Harbor_FriendHint (RemoteEvent, client->server, payload: ids: {number}) fired by StarterGui.CrewGui.CrewController, handled by ServerScriptService.Services.MatchmakingService — unchanged.
- Harbor_Join (RemoteEvent, client->server, payload: friendIndex: number, listVersion: number) fired by StarterGui.CrewGui.CrewController, handled by ServerScriptService.Services.MatchmakingService — unchanged.

INTERFACE CONTRACT:
- Attributes: none new (no new SetAttribute or FireClient site in the six files: counts before/after 5/5 and 2/2). The party state never reaches an attribute, a client payload or a Dev attribute.
- Config keys:
  - Balance.Party.CacheSeconds = 5;
  - Balance.Party.MaxMembers = 6;
  - Balance.Party.RecordSeconds = 60;
  - Content.Messages[36] = PartyHarborFull "Your party's harbor is full ⛵";
  - Balance.Server.OpenSeaEnabled = false (unchanged).
- Module API:
  - FriendsPort: partyIdOf(player): string; partyPeers(player, partyId): {Player}; awayRows(rows, placeId, jobId, maxRows): {AwayMember}?; partyAway(player, partyId): {AwayMember}?; devSetParty(userId, fake?); devPartyCalls(): number; export types AwayMember and PartyFake.
  - HarborRegistry: announce(psid, code, userId, extraClaims?) and forget(userId, psid).
  - MatchmakingRules: Route.ReserveParty and needsPartyFacts(reason, partyId).
- Evidence: one new format, `[HF-M5] Party u=%d ok=%s here=%d playing=%d harbor=%s rank=%d` (through trace, so only while lit). It carries no partyId, psid, code or member id. The record's reservation prints cycle 15's `Reserve u=%d ok=%s` once per record. Cycle 15's eleven formats are byte-identical.
- Authority: the server owns all of the following:
  - the party facts (party id from Player.PartyId on the server only, peers, away rows filtered to UserId/PrivateServerId);
  - friendship (FriendsPort.isFriend) and the registry match;
  - the route and the per-party record (reservation, code in server memory only, announce with pre-claims, places, open hands, landed and departed);
  - each member's berth claim and teleport.
  No client input feeds any party decision.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - All six Studio Sources equal the local built files by bytes, FNV-1a and djb2. The values are listed under SCRIPTS MODIFIED.
  - Each was checked right after its own write, and MatchmakingService also chunk by chunk:
    - c1 13142 6aa3682;
    - c2 8794 39df0fc9;
    - c3 11105 ddc5173e;
    - c4 6332 ee9c6142;
    - c5 10790 b8f40091;
    - c6 10963 82a32836.
  - script_read MatchmakingService lines 1-3 start `--!strict`. Lines 1752-1771 end `return table.freeze(MatchmakingService)` (1771 lines plus the trailing newline). FriendsPort lines 258-277 end `return table.freeze(FriendsPort)`.
  - Whole-place parity after the writes: `equal=45 differ=0 extra=0 missing=0 helpers=false remotes=11`. The 6 changed scripts carry the new hashes, and the other 39 carry their mirror 15c bytes and djb2.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - No handler and no client file changed. On the scratch gate, remote-audit shows `{"handlers":9,"callers":9,"purchaseRegions":0}` with 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  - No PurchaseFinished, prompt or ProcessReceipt anywhere (M6 not built).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - The three handlers and the prompt are byte-identical (rate limit first, then the dark check).
  - The new NextJoinFacts "party" input is Studio-only (dev is gated by RunService:IsStudio()). parseDevParty checks it exactly:
    - keys are id/fails/members only;
    - id is text of 1..64 characters, and fails is a boolean;
    - members has 1..5 rows of id/at/graduated?/psid?;
    - each id is in 9000000001..9000000099, never the caller and never twice;
    - at is in the four places; graduated is for joining only; psid is required for away and only there.
    Anything else answers "bad json".
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2 (PlayerSchema byte-identical, 2245 bytes)
  - No new DataStore write. HarborRegistry's new forget and announce go through the existing getValue, setValue, updateValue and removeValue, each `pcall(map.X, map, …)` inside call()'s bounded retry and bucket.
  - script_grep `:SetAsync%(`, `:UpdateAsync%(` and `:RemoveAsync%(` → no matches anywhere.
  - The party path makes no PlayerData.update call (script_grep `PlayerData%.update`: no hit in MatchmakingService).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Tunables are in Balance.Party. Fixed names and Studio-only id ranges are in the frozen PARTY table, as the spec gives them.
  - script_grep `loadstring` → no matches.
- [x] Instances proved with search_game_tree / inspect_instance
  - No instance was created; 45 scripts and 11 remotes are counted by the parity chunk.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - The only line is `Partydude896 joined live editing session.` (Team Create presence). There is no error or warning from these writes.
  - get_studio_state: `Current Studio Mode: Edit; Available DataModels: Edit`. No play session was started.
- [x] V1 (cycle 15's chunk, on a MatchmakingRules:Clone()): `0 failed `
- [x] V2 (cycle 15's chunk, on a clone): `0 failed `
- [x] X1, the party rows (45 route rows + 13 needsPartyFacts rows + Route.ReserveParty, on a clone): `0 failed `
- [x] X2, Balance and Content (on a Shared:Clone()): `party=5,6,60 friends=60 join=5 enabled=false messages=36 idx=36,35 text=Your party's harbor is full ⛵` (exact)
- [x] X3, the away-row filter (on a FriendsPort:Clone()): `0 failed `
- [x] V3 (extra, cycle 15's chunk): `cool=2,30,2,0.5 voyage=8,14,4,1,3,10,45,50,10,10,5,5 teleport=3,2,5,1 harbors=HoldFastHarbors_v1,60,180,90,60,30,40,80,20 friends=60 grad=1 enabled=false voyages=OpenSea:Harbor:true,Harbor:OpenSea:false messages=36 idx=31,32,33,34,35` (messages=36 as the spec says; the rest unchanged)
- [x] Compile and headroom (loadstring, never called; `local _padN = nil` lines after line 1), verbatim:
  ```
  Balance compile=true
  Content compile=true
  MatchmakingRules compile=true +185=true max=+188 (+189 fails: [string "--!strict..."]:312: Out of local registers when try)
  HarborRegistry compile=true +120=true max=+123 (+124 fails: [string "--!strict..."]:1010: Out of local registers when tr)
  FriendsPort compile=true +175=true max=+179 (+180 fails: [string "--!strict..."]:377: Out of local registers when try)
  MatchmakingService compile=true +110=true max=+115 (+116 fails: [string "--!strict..."]:1820: Out of local registers when tr)
  ```
  These are exactly the spec's projections: Rules 188, HarborRegistry 123, FriendsPort 179, and "about +115" for MatchmakingService.
- [x] Format:
  - `stylua --check` (T-Interactive/pipeline/vendor/stylua.exe 2.5.2, gamemaster/stylua.toml) is clean on the 6 files.
  - selene 0.29.0 (gamemaster/selene.toml) on the 6 files: `0 errors 0 warnings 0 parse errors`.
  - The full Foreman mirror-gate on a scratch copy of mirror 15c with the 6 files (byte-equal to Studio) gives:
    ```
    remote-audit     0 finding(s)   {"handlers":9,"callers":9,"purchaseRegions":0}
    exploit-lint     0 finding(s)   {"files":45}
    content-lint     0 finding(s)   {"files":45}
    schema-guard     0 finding(s)   {"version":2,"hash":"36631f4f719c5d56",...}
    selene           0 finding(s)   {"exit":0,"findings":0}
    stylua           0 finding(s)   {"exit":0,"dirty":0}
    totals: clean
    MIRROR GATE PASSED — 45 mirrored script(s)
    ```
  - The repo's gamemaster/ was not touched: the scratch gate wrote its last-gate.json under the scratch dir.
- [x] script_grep list (each pattern on its own, in Studio):
  (Line numbers below are Source lines. script_grep's own numbers skip blank lines.)
  - `OpenSeaEnabled = false` → 1 hit: Balance line 514 `OpenSeaEnabled = false,`.
  - `SocialService` → 5 hits, all FriendsPort (lines 8, 10, 40, 195, 200).
  - `GetPartyAsync` → 4 hits, all FriendsPort (lines 9, 10, 195, 207).
  - `PartyId`:
    - script_grep ignores case (luau-notes gotcha), so it also lists every lowercase `partyId` / `partyIdOf` in MatchmakingRules and MatchmakingService.
    - A case-sensitive scan of every Source (execute_luau, plain string.find) gives `SocialService: FriendsPortx5`, `GetPartyAsync: FriendsPortx4`, `PartyId: FriendsPortx4` (lines 8, 9, 128, 139: two header lines, the partyIdOf comment and `return (player :: any).PartyId`).
    - So the three names appear only in FriendsPort, comments included.
  - These have no matches: `GetPlayersByPartyId`, `TeleportPartyAsync`, `TeleportToPrivateServer`, `ReserveServer%(`, `IsFriendsWith%(` and `TeleportToPlaceInstance`.
  - These are unchanged:
    - `ReservedServerAccessCode` and `TeleportService` → TeleportPort only (2 hits each);
    - `MemoryStoreService` → HarborRegistry only (2);
    - `IsFriendsWith` → FriendsPort only (3).
  - `SetTeleportData`, `GetJoinData` and `TeleportData` → no matches.
  - `GetPropertyChangedSignal` → 14 hits, all in unchanged files (DeckFollow, HudController, GuideView, GuideTrail, CrewGui.UIAnimations, HelmService, SeatStation). The six files have 0 before and 0 after: no new hit.
  - `PlayerData%.update` → hits only in TutorialService, HullService, PlayerData, ShipwrightService, CargoService (comment), BankService and ChartService (comment). There is no hit in MatchmakingService.
  - `draft%.` → hits only in PlayerData, ShipwrightService and BankService: no new hit.
  - `print%(` → 2 hits, both pre-existing (HarborRegistry `print(TRACE_PREFIX .. line)`, MatchmakingService `print(VOYAGE.Trace .. string.format(format, ...))`). The Party line goes through trace.
  - `[^%.%w:]wait%(`, `[^%.%w:]spawn%(`, `loadstring` and `TODO` → no matches.
  - In HarborRegistry (and everywhere): `:SetAsync%(`, `:UpdateAsync%(` and `:RemoveAsync%(` → no matches.
- [x] Lengths: these are byte-identical to mirror 15c, by bytes and djb2 in the parity chunk:
  - PlayerSchema 2245, PlayerData 57083, Main 27765, TeleportPort 7339 and CargoService 37365;
  - every UI script: CrewController 25283, CrewGui.UIAnimations 4293, GuideTrail 56860, GuideView 65488, HudController 72558, ShipHud.UIAnimations 2336, ShipwrightController 33542, ShipwrightGui.UIAnimations 4176, ChartController 3786, DeckFollow 12389 and ShipVisuals 23862;
  - every other unchanged module (39 in all).
- [x] Live safety:
  - onJoin's first statement is unchanged (`if not _live then return false end`), before the pcall(decideJoin).
  - partyIdOf and partyAway return their dark answer ("" / nil) as their first statement. partyPeers returns `{}` while dark before any loop or call (see ISSUES #1).
  - SocialService is resolved only inside livePartyAway, in `pcall(game.GetService, game, "SocialService")`. That is reached only from partyAway's non-fake branch, after `_live` (so live and not Studio).
  - There is no PartyId signal (GetPropertyChangedSignal: no new hit).
  - Balance.Server.OpenSeaEnabled is false.
- [x] No play session started; nothing saved or published (the MCP cannot).

ISSUES:
#1 [LOW]: partyPeers' dark return is its second statement, as the spec's code has it
Location: ServerScriptService.Services.FriendsPort, FriendsPort.partyPeers (lines 149-160)
Expected: the task's "every new FriendsPort party function returns its dark answer as its first statement".   Actual: the verbatim spec code first declares `local peers: { Player } = {}`, then returns it under `if not _live or _fake or partyId == "" then`. No property read, PartyId read or engine call precedes the dark return. partyIdOf and partyAway return as their literal first statement.
Impact: none; the live-safety property holds. The difference is only in the wording of the contract.
Fix: luau-reviewer — confirm the verbatim form, or ask for `if not _live or _fake or partyId == "" then return {} end` as the first statement (a 4-line reorder, same behaviour).

#2 [LOW]: spec comment lines wider than 100 columns
Location: 19 new comment lines across the six files, plus devVoyage's format string. Examples: MatchmakingService `_joinWritable` trailing comment (134 columns, tab = 4), reserveParty's forget trailing comment (107), Balance's Party comment (105).
Expected: wrapped to 100 columns where possible.   Actual: kept verbatim from the spec. StyLua never reflows comments, so F1 and the gate are clean; the mirror already holds such lines.
Impact: cosmetic only.
Fix: luau-reviewer — accept, or name lines to wrap.

#3 [LOW]: Studio now holds the cycle-16 build (dark)
Location: the HOLD FAST Team Create session (also the stage place)
Expected: n/a   Actual: the six scripts are written in the shared session. Any Alt+P from here on stages cycles 14+15+16 together. That matches the step-1 note, since #36 is still open and v158 is the newest Published version.
Impact: none on live players. OpenSeaEnabled is false, so every party path stays behind onJoin's `_live` guard.
Fix: Game Master — carry this into the step-8 stage request.

WAITING ON AIDEN:
- None

TOTAL: 6 scripts (0 created, 6 modified), 4810 lines
READY FOR REVIEW
