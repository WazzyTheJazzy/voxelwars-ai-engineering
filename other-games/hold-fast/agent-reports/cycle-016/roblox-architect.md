=== CYCLE 16 PATCHES ===

### P1 — Header echo: cycle 16
<<<<<<< FIND
Cycle: 15 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-015/roblox-architect.md
=======
Cycle: 16 | Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-016/roblox-architect.md
>>>>>>> REPLACE

### P2 — Header: cycle-16 task and summary; cycle 15 kept as history
<<<<<<< FIND
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", slice "M5b Harbors and friends" (cycle 15). This revision makes friends routing build-ready against mirror 14b (8aab75b, 39 scripts). The schema baseline is v2 36631f4f719c5d56. The v158 stage has not changed. Cycle 14's Path B publish (#33) is still pending; the cloud holds an unmarked Team Create save, v165, which is identical to mirror 14b.
=======
Architecture: gamemaster/architecture.md | Task: TYPE C feature "M5b2 Party routing" (cycle 16), inside TYPE B "M5 Open Sea". This revision makes party routing build-ready against mirror 15c (f2e5cc0: 45 scripts, 11 remotes). The schema baseline is v2 36631f4f719c5d56. The current stage is v185: cycles 14 and 15 (M5a + M5b, both dark), STAGED on 2026-10-06 through Aiden's Path B publish (#36, resolved; roblox-publisher verify IDENTICAL). Its rollback target is v158. Mirror 15c is what v185 holds.

M5b2 is dark on live servers. It runs behind the same boot predicate as M5b. While `Balance.Server.OpenSeaEnabled` is false, a live server behaves exactly as it does today:
- no SocialService, TeleportService, MemoryStore or IsFriendsWith call;
- route on join returns at once;
- no new UI.

M5b2 adds:
- the party rows of `MatchmakingRules.route`, the `ReserveParty` outcome and `needsPartyFacts`. The rows for a party in this server come before M5b's follow rows; the rows for a party elsewhere and for a new party harbor come after them;
- in MatchmakingService:
  - one server-local party record per party. It owns that party's harbor reservation and announce;
  - one `JoinParty` hand per member. Each member has its own beginHandoff, its own berth claim (only when the harbor is listed) and its own single-player teleport, all on the record's code;
- FriendsPort's party questions (`partyIdOf`, `partyPeers`, `partyAway`, and the pure `awayRows`), plus a NextJoinFacts fake;
- in HarborRegistry: announce pre-claims a party's berths, and a new `forget`;
- the Balance `Party` table and one Messages row (36, PartyHarborFull).

The slice adds 0 parts, 0 scripts (still 45), 0 remotes (still 11) and no schema change. PlayerData, PlayerSchema, Main and TeleportPort are byte-identical. In the M5g live script, L3, L4 and L11 now read `kind=Reserved`, and the party step L9 is written. Every decision is in the changelog under "Cycle 16 (M5b2 Party routing, TYPE C)".

Cycle 15's revision: TYPE B "M5 Open Sea", slice "M5b Harbors and friends" (cycle 15). It made friends routing build-ready against mirror 14b (8aab75b, 39 scripts). The schema baseline was v2 36631f4f719c5d56, and the v158 stage did not change. Cycle 14's Path B publish (#33) was still pending, and the cloud held an unmarked Team Create save, v165, identical to mirror 14b.
>>>>>>> REPLACE

### P3 — Changelog list
<<<<<<< FIND
M1 (cycles 4-8), M2 (cycle 9), M3 (cycle 10), M4 (cycle 11), Charts (cycle 12), the Post-Charts LOW batch (cycle 13), M5a Open Sea foundations (cycle 14) and M5b Harbors and friends (cycle 15) are in the changelog.
=======
M1 (cycles 4-8), M2 (cycle 9), M3 (cycle 10), M4 (cycle 11), Charts (cycle 12), the Post-Charts LOW batch (cycle 13), M5a Open Sea foundations (cycle 14), M5b Harbors and friends (cycle 15) and M5b2 Party routing (cycle 16) are in the changelog.
>>>>>>> REPLACE

### P4 — Task type (one value) and Feature line
<<<<<<< FIND
Task type: B | Genre: naval (Aiden's: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable)
=======
Task type: C-SYSTEMIC | Genre: naval (Aiden's: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable)
Feature: M5b2 Party routing (cycle 16; inside TYPE B "M5 Open Sea"; code, config and docs only, no world change)
>>>>>>> REPLACE

### P5 — Originality source carried
<<<<<<< FIND
Originality source: online (cycle 14's TYPE B re-check: a web search and the Sea of Pirates game page, 2026-09-30); every other row is carried from cycle 9.
=======
Originality source: carried from cycle 15. Cycle 16 (M5b2) is party routing, and it is dark on live servers. It changes no loop, title, icon, keyword or zone layout. Cycle 15's source: online (cycle 14's TYPE B re-check: a web search and the Sea of Pirates game page, 2026-09-30); every other row is carried from cycle 9.
>>>>>>> REPLACE

### P6 — PART BUDGET marker: actual and cycle 16
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (world-builder, cycle 14: TOTAL PART COUNT 306 / 320; state.json stats.total_parts 306).
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (state.json stats.total_parts 306 after cycle 15; D0 parts=306). Cycle 16 (M5b2) adds 0 parts in Workspace and 0 in ServerStorage, and the reserve stays at 208. Before cycle 16: 306 in Workspace (world-builder, cycle 14: TOTAL PART COUNT 306 / 320; state.json stats.total_parts 306).
>>>>>>> REPLACE

### P7 — Core Concept notes: cycle 16
<<<<<<< FIND
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout
=======
- **Cycle 16 (M5b2 Party routing)** (Build Order, "M5b2 Party routing (cycle 16)"):
  - **Stage.** v185 (cycles 14 and 15) is the current stage. Cycle 16 is staged by a new Path B publish, which roblox-publisher asks for at step 8.
  - **World.** 0 parts anywhere.
  - **Scripts.** Still 45. Six change: Balance, Content, MatchmakingRules, MatchmakingService, FriendsPort and HarborRegistry. Every other script is byte-identical, above all PlayerSchema, PlayerData, Main and TeleportPort.
  - **Remotes and data.** Still 11 remotes. No schema change, and no new attribute, Dev attribute or UI.
  - **The Game Master:**
    - runs D0, V1, V2 and the new X1-X3 in Edit;
    - runs session D (with the new D4), session PA (party), session R and a V-regression (cycle 15's V4 and V9-V14);
    - sets and clears the same Edit-only attributes as cycle 15.
  - **computer-player** runs two calls:
    - call H, the M1 + Fight regression with `DevVoyagesDark = true` (live parity, `partyCalls=0`);
    - call P, "Party routing walkthrough (M5b2, cycle 16)".
  - **At step 8** the Game Master annotates #35 (the live script is aligned and L9 is written) and #34.
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout
>>>>>>> REPLACE

### P8 — Changelog: Cycle 16 section
<<<<<<< FIND
## Cycle 15 (M5b Harbors and friends, TYPE B)
=======
## Cycle 16 (M5b2 Party routing, TYPE C)
This is the third slice of M5 "Open Sea": a C-SYSTEMIC feature inside the TYPE B. M5b passed the quality gate in cycle 15. With M5a it is STAGED as v185 (2026-10-06; roblox-publisher verify IDENTICAL; #33 and #36 resolved; rollback v158). Mirror 15c (f2e5cc0) holds 45 scripts and equals v185. The slice comes from next_planned[0], the M5b2 row.

Four surveys were checked against these sources:
- mirror 15c;
- this document;
- luau-notes;
- the Roblox docs (SocialService.yaml, Player.yaml and the API dump, in the survey's local copies).

The surveys covered:
- the spec against the as-built code;
- the platform and testability;
- data, security and privacy;
- the experience and the live script.

Three verifiers then reviewed the draft. The architect has no Studio access, so Studio facts are marked "(survey read)". The DECISION SUMMARY in gamemaster/reports/cycle-016/roblox-architect.md gives the disposition of every proposal and finding.

**Scope.** M5b2 is built as the next_planned row describes, with three adaptations. Each is argued under Decisions:
- the "group teleport" is a set of per-member sends that share one reserved code;
- a member past the berths keeps M5b's own default, plus the toast;
- a party member's harbor elsewhere pulls only a player who is not graduated.

Nothing moves to a later slice. Every new behaviour is provable with solo local Play:
- the pure rows X1 and X3;
- session PA's NextJoinFacts party fakes: one real player, plus synthetic members who are joining, playing, sailing or away;
- the TeleportPort and FriendsPort fakes and the Memory registry, including its race and bucket drills;
- session D, call H and call P.

Some paths are not reachable in Studio. The reviewer's case walk and M5g L9 are their only proof:
- a failed party reserve (TeleportPort's fake reserve never fails, and TeleportPort stays byte-identical);
- two real hands open in one record;
- forget while another member's hand is open;
- attempt's new isClosing branch;
- the members-here branches of localPartyFacts and its loading poll (partyPeers is empty under the fake).

Only Aiden's M5g live test, L9 (written this cycle), proves:
- the real Party API;
- the real arrival stagger;
- two members on one reserved code landing in one instance.

**The rule, in one sentence.** A party is routed together. It goes into one harbor when a member who is still joining is not graduated. Otherwise it stays on the server where a member already plays. A member past the harbor's berths keeps its own M5b route, with one toast.

**The route rows.** They come in this order (MatchmakingRules.route):
1-5. The five final reasons (Dark, StudioOff, Harbor, Vip, NotSaving), unchanged.
6. This server holds the party's record, and this player has not already sailed from it → JoinHarbor/PartyHarbor when this member's place in the record is at most the berths (4); otherwise PartyFull.
7. A party member here is already playing → Stay/PartyHere. This follows the FollowFriend precedent: a friend here beats a harbor entry.
8-9. M5b's follow rows, unchanged: FollowFriend, then FollowHarbor. An explicit follow beats the party's away and new-harbor rows, so a partied kid who follows a friend still lands with that friend.
10. The player is not graduated, and a party member's harbor elsewhere is confirmed → JoinHarbor/PartyHarbor when that harbor has a free berth; otherwise PartyFull. Confirmed means all three of these:
    - the party lookup gives a PrivateServerId in this place;
    - that member is a verified friend;
    - the registry entry names the same harbor.
11. The player is not graduated, or a loaded member still joining here is not graduated → ReserveParty/Party.
12-13. Graduated → Stay; otherwise → ReserveSolo, unchanged.

PartyFull means M5b's default without the party: a graduated player gets Stay, and anyone else gets ReserveSolo. Either way the player gets one PartyHarborFull toast.

**Who leads, and the single decision point.**
- The first member whose join decides leads. There is no gather window.
- Party facts are gathered against the join's existing `Voyage.JoinFactsSeconds` (5 s) deadline. The gather polls only while a party member here is still loading, so that member's graduation is known.
- A peer whose profile is still not loaded at the deadline is not counted. It decides on its own arrival, and it finds either the decider playing (row 7) or the decider's record (row 6). So the party still lands together, and an unknown graduation never sends anyone into an unrequested teleport.
- From the local facts to the record's creation or registration, nothing yields. So a server decides once per party at a time, and two members can never reserve two harbors from one server.
- A member counts as decided (playing) once its onJoin ends, even if onJoin throws. MatchmakingService.onJoin wraps the decision in a pcall and marks the player decided before it re-raises the error to Main's own pcall.

**The record.** It lives in server memory, one per party per server, and holds:
- the reservation and the announce. The announce pre-claims, in the same h_ transform, the members expected to follow (`order[2..berths]`);
- `listed`: the announce succeeded. An unlisted party harbor sails unclaimed, as ReserveSolo does; the record's places still cap it at the berths;
- each member's place;
- the number of open hands;
- the `landed` flag;
- the members who departed (a sent hand that ended);
- whether the reserver failed.

Every member, the reserver included, gets one ordinary JoinParty hand. The hand runs, in order: its own beginHandoff, a wait for the record, its own berth claim (when listed), a single-player TeleportAsync with the record's code, and its own retries, InitFailed handling, watchdog and endHandoff.
- **Withdraw.** The record withdraws its harbor only when no hand is open and no member can have landed. Two cases count as possibly landed:
  - a leave after a send;
  - a Timeout after a send.
- **forget.** A reserver whose own voyage did not land loses its u_ key (`HarborRegistry.forget`). This happens at once if the announce has run. If the announce is still running, it happens right after it, so the announce's own u_ write never outlives the reserver.
- **Lifetime.** A record stays joinable for `Party.RecordSeconds` (60 s, the same as `Harbors.ClaimSeconds`). After that, a late member finds the harbor through the registry (row 10).

**Decisions:**
- **Per-member sends that share one reserved code**, not one `TeleportAsync(placeId, {all members})`.
  - The as-built runner keys onFailed, attempt, the watchdog and the fake by one player.
  - A group call would fail every member on a throw, make every member wait for the slowest save, and re-send members already gone on a retry.
  - Each send carries the same ReservedServerAccessCode, so the members land in the same reserved instance. TeleportPort is unchanged.
- **The record owns the reservation**, not the reserver's hand. So one member's failure never withdraws a harbor that other members are sailing to.
- **A failed announce leaves the harbor unlisted, and the party still sails.** Members skip the claim (claimTransform cancels on an absent h_), exactly as ReserveSolo sails after a failed announce. Session PA's PA10 proves it.
- **A member past the berths keeps M5b's default** (graduated: Stay; otherwise its own harbor), plus the toast. It is never left alone on an open-sea server as a new player.
  - The row said "Stay". But platform parties hold up to 6, and a harbor has 4 berths.
  - Places go by arrival order. Filling ungraduated members first would need every member at one decision, so it is rejected.
- **A party member's harbor elsewhere pulls only a player who is not graduated.** A graduated player reaches a public server through the board's open-sea voyage, and a party row must never sail them back, which would be a loop. For the same reason, a member who already sailed from this server's record never routes into that record again.
  - A graduated player still joins the party's harbor through a record in its own server (L9 9a) or through the friends panel.
- **Only members still joining are grouped.** A member already playing is never moved by another member's join: the joiner gets Stay/PartyHere.
- **Party membership alone never opens a harbor elsewhere.** Row 10 needs a verified friend (`FriendsPort.isFriend`), as M5b's follow does, and Aiden's friend-visit answer (#34) governs it too. Members who start in one server go together into their party's own new harbor (rows 6 and 11), whether or not every pair of them are Roblox friends: the platform party is the consent.
- **A lone partied player who is not graduated reserves through a record** (ReserveParty, not ReserveSolo). So a party member who lands in the same server seconds later finds the harbor.
- **FriendsPort is the only file that names SocialService, PartyId or GetPartyAsync**, comments included.
  - Its pure `awayRows` reads only UserId, PlaceId, JobId and PrivateServerId. It never reads ReservedServerAccessCode, and it drops the JobId after the compare.
  - An away harbor's code comes from `HarborRegistry.resolveCode`, followed by the atomic claim, through M5b's JoinHarbor branch (resolve, then claim).
  - SocialService is resolved at first live use, in a pcall, never in Studio. There is no PartyId signal.
- **One party answer per party for `Party.CacheSeconds` (5 s)**, not `Friends.CacheSeconds` (60 s). An error is cached too, and it means no away fact (fail closed).
- **Evidence.**
  - One new fixed line: `[HF-M5] Party u=%d ok=%s here=%d playing=%d harbor=%s rank=%d`. It carries no partyId, psid, code or member id.
  - Every cycle-15 format stays byte-identical. The record's reservation prints the existing `Reserve u=%d ok=%s` (u = the reserver), once per record.
  - The Join line's `route=` gains ReserveParty/Party, JoinHarbor/PartyHarbor, Stay/PartyHere, Stay/PartyFull and ReserveSolo/PartyFull.
- **`attempt` re-checks `PlayerData.isClosing()` before every send**, because reserve, announce, claim and the party wait all yield after runVoyage's own check.
- **The cross-server race is accepted as LOW** and is observed at L9: two public servers each reserving for one party at the same moment. There is no `p_<partyId>` key, and no party id is stored anywhere.
- **No new UI.**
  - Each member's own Handoff raises the existing curtain.
  - One Messages row, PartyHarborFull "Your party's harbor is full ⛵", is sent at the decision. GiftChest waits `Streak.GiftToastDelaySeconds` (4 s) and ChartReady waits `Charts.ReadyToastDelaySeconds` (8 s), so nothing overwrites the toast within its 3 s.
  - ⛵ is used, not 👥 (bug #57: 👥 renders at low luminance).
- **The M5g live script:**
  - L3, L4 and L11 expect `kind=Reserved`; the Reserve or Claim line tells the voyages apart;
  - L6 shows `kind=Public`;
  - L13 also checks that there is no Party line;
  - L9 is written (9a and 9b, plus L9b-L9d).
  - This closes the doc half of #35, and of the doc-sync item in next_planned.

**The live-safety contract.** Cycle 15's seven points hold. The reviewer proves these additions (Build Order "M5b2", step 3):
1. **The guard.** Every party path runs after onJoin's unchanged first statement, `if not _live then return false end`.
2. **The ports.** `FriendsPort.partyIdOf`, `partyPeers` and `partyAway` answer "", {} and nil while dark, as their first statement, before any PartyId read or engine call. `livePartyAway` resolves SocialService only in the live, non-Studio branch. There is no PartyId signal, no new remote, attribute, Dev attribute or UI, and no new print outside `[HF-M5]`.
3. **Studio.** The fake always answers in Studio, so SocialService is never named at run time there.
4. **Proof:**
   - the greps (comments included);
   - session D's D4: a party NextJoinFacts and a Rejoin while dark give `partyCalls=0 party=-` and no `[HF-M5]` line;
   - call H under DevVoyagesDark, with `partyCalls=0`.
5. **PlayerData.** PlayerData, PlayerSchema and Main are byte-identical, so the join, save and lock paths are unchanged when no handoff is in flight.

**Player data.** PlayerSchema and the stored record do not change: there is no SCHEMA_VERSION 3 and no migration. The record and the fake are server memory. The group handoff relies only on cycle 15's per-player protocol:
- **One member's teleport fails at the last moment while the others succeed.**
  - That member's TeleportInitFailed reaches only its own hand. The hand either retries with the same code, or ends in endHandoff with the lock never released.
  - It unclaims only its own berth. The other members' sends have marked the record landed, so the harbor stays listed (PA2).
- **BindToClose mid-group.**
  - Members already sent are released by PlayerRemoving with their frozen snapshot.
  - A member not yet sent stops at attempt's isClosing check (finish Closing, then endHandoff), and closeAll writes its session as always.
- **A crash between steps.** Each member's beginHandoff write kept the lock. A destination takes over after `Data.LockWaitSeconds`, with that member's frozen snapshot. Unused registry keys expire within `Harbors.FreshSeconds`.
- **A member leaves mid-gather.**
  - onJoin returns false after the gather (the Parent check), and clear has run.
  - A member leaving mid-hand drops out of the record. clear never calls endHandoff (the release writes the frozen snapshot), and it never withdraws a harbor that a send may have reached (PA5).
- **A rejoin loop.**
  - Party rows come after the final reasons, so every reserved or VIP server Stays.
  - The away pull is for ungraduated joiners only, and they reach a public server only by launching.
  - A graduated player's open-sea voyage is never pulled back: X1 row 23 for the away row, and the record's departed set for the record row (PA5b, L9c).
- **No dupe.**
  - Nothing is writable between a member's snapshot and its departure.
  - The hasAny cargo re-check runs before every send.
  - The party path makes no PlayerData.update call and grants nothing (a grep).

**Counts:**
- Parts: 0 in Workspace and 0 in ServerStorage.
- Scripts: 45, with 6 changed.
- Remotes: 11.
- Content: Messages row 36. Balance: the `Party` table.

**Proof:**
- in Edit: V1 and V2 unchanged, X1 (the party rows), X2 (Balance and Content), X3 (the pure away-row filter), and the compile checks;
- session D with D4; session PA (PA0-PA12, including the claim refusal PA8, the Timeout after a send PA9, the unlisted harbor PA10 and party-with-follow PA11); session R; and the V-regression (cycle 15's V4 and V9-V14);
- computer-player call H (dark parity) and call P (the party walkthrough);
- mirror-gate with no S0-S3 and no R1-R3;
- PlayerSchema, PlayerData, Main and TeleportPort byte-identical.

The real SocialService and TeleportService paths are proven only by M5g L9.

## Cycle 15 (M5b Harbors and friends, TYPE B)
>>>>>>> REPLACE

### P9 — Content Label: party adds no text
<<<<<<< FIND
  - The server treats the hint as untrusted. It verifies friendship only; it cannot apply a friend's Roblox online-visibility or "who can join me" settings (WAITING ON AIDEN, cycle 15).
=======
  - The server treats the hint as untrusted. It verifies friendship only; it cannot apply a friend's Roblox online-visibility or "who can join me" settings (WAITING ON AIDEN, cycle 15).
  - [cycle 16, M5b2] Party routing adds no text, name or UI.
    - Party membership is read only on the server, from the platform. It is never sent to a client, an attribute or a log.
    - The one toast, "Your party's harbor is full ⛵", names nobody.
    - A party member's harbor elsewhere is joined only by a verified friend, under the same rule as a follow.
    - Members who start in one server share their party's own new harbor, because the platform party is the consent.
>>>>>>> REPLACE

### P10 — Service tree: MatchmakingRules
<<<<<<< FIND
pure: modeFor (the server mode, once at boot); [cycle 15, M5b] voyagesLive, graduated, route, needsFollowFacts, cleanHint, teleportRetry
=======
pure: modeFor (the server mode, once at boot); [cycle 15, M5b] voyagesLive, graduated, route, needsFollowFacts, cleanHint, teleportRetry; [cycle 16, M5b2] the party rows, ReserveParty, needsPartyFacts
>>>>>>> REPLACE

### P11 — Service tree: MatchmakingService
<<<<<<< FIND
the Graduated and VoyageOpen attributes, [HF-M5] evidence lines; dark on live servers until M5g
=======
the Graduated and VoyageOpen attributes, [HF-M5] evidence lines; [cycle 16, M5b2] the party facts at join, one record per party (the reservation and announce) and per-member JoinParty hands; dark on live servers until M5g
>>>>>>> REPLACE

### P12 — Service tree: FriendsPort
<<<<<<< FIND
the only IsFriendsWithAsync file, cached per pair for Friends.CacheSeconds; a Studio fake seeded from DevFriendsJson
=======
the only IsFriendsWithAsync file, cached per pair for Friends.CacheSeconds; a Studio fake seeded from DevFriendsJson; [cycle 16, M5b2] the only SocialService / PartyId / GetPartyAsync file: partyIdOf, partyPeers, partyAway (cached per party for Party.CacheSeconds) and the pure awayRows (never an access code); a NextJoinFacts party fake
>>>>>>> REPLACE

### P13 — Service tree: HarborRegistry
<<<<<<< FIND
(s_/h_/u_ keys, the atomic berth claim), the second store module; always a Memory adapter in Studio
=======
(s_/h_/u_ keys, the atomic berth claim), the second store module; always a Memory adapter in Studio; [cycle 16] announce pre-claims a party's berths; forget
>>>>>>> REPLACE

### P14 — Scripts Detail: MatchmakingRules gains the party rows
<<<<<<< FIND
  - [cycle 15, M5b, built this cycle] `voyagesLive`, `graduated`, `route`, `needsFollowFacts`, `cleanHint` and `teleportRetry` join it. They are pure, with no require and no engine call. The code is in Script Modifications, "Cycle 15".
=======
  - [cycle 15, M5b, built this cycle] `voyagesLive`, `graduated`, `route`, `needsFollowFacts`, `cleanHint` and `teleportRetry` join it. They are pure, with no require and no engine call. The code is in Script Modifications, "Cycle 15".
  - [cycle 16, M5b2] `route` gains the party rows and the `ReserveParty` outcome, and `needsPartyFacts` is added. The code is in Script Modifications, "Cycle 16".
>>>>>>> REPLACE

### P15 — Scripts Detail: the party rows and party routing
<<<<<<< FIND
    - Party facts and `ReserveParty` → M5b2.
=======
    - [cycle 16, M5b2] **Party rows.** `route` also returns `ReserveParty`. A party never overrides a final reason, and an explicit follow beats the party's away and new-harbor rows:
      - between rows 5 and 6 above:
        - a. this server holds the party's record, and this player has not sailed from it → JoinHarbor/PartyHarbor when this member's place is at most the berths, else PartyFull;
        - b. a party member here is playing → Stay/PartyHere;
      - between rows 7 and 8 above:
        - c. not graduated, and a party member's confirmed harbor elsewhere → JoinHarbor/PartyHarbor when it has a free berth, else PartyFull;
        - d. not graduated, or a loaded member still joining here is not graduated → ReserveParty/Party.

      PartyFull is Stay for a graduated player and ReserveSolo otherwise, with the PartyHarborFull toast. Script Modifications, "Cycle 16", has the code, and X1 has the rows.
    - **Party facts.** MatchmakingService asks for party facts only when `needsPartyFacts(reason, partyId)` is true: there is a party id, and the first-pass reason is not final. It gathers them against the same `Voyage.JoinFactsSeconds` deadline as the follow facts.
      - **Local facts, no call:**
        - the record (absent for a member who already sailed from it);
        - the members here who are loaded and still joining (`_decided` false, no hand, profile loaded), with their graduation;
        - the members here who are playing (`_decided` true, no hand).
      - **Away fact.** `FriendsPort.partyAway` is asked only for a joiner who is not graduated, with no record and no member playing here. The answer is the first member, in platform order, who is a verified friend and whose `HarborRegistry.memberHarbor` names the same psid.
      - **The decision.** From the local facts to the record's creation or registration, nothing yields.
    - **The record and the hands.**
      - The record owns `TeleportPort.reserve` and `HarborRegistry.announce`, with the followers pre-claimed. `listed` records whether the announce succeeded.
      - Each member's JoinParty hand runs cycle 15's runner unchanged around three new steps: its own wait for the record, its own claim (only when the record is listed) and its own single-player send on the record's code.
      - The record withdraws its harbor only when no hand is open and none can have landed. A failed reserver's u_ is removed through `HarborRegistry.forget`.
      - An away harbor is joined through M5b's JoinHarbor branch: resolveCode, then the atomic claim.
    - **Codes.** FriendsPort never reads `ReservedServerAccessCode`. A party code exists only in the record (MatchmakingService memory) and in the hands, like ReserveSolo's code.
>>>>>>> REPLACE

### P16 — Data Flow pushes: the cycle-16 toast
<<<<<<< FIND
    - `Ui_Notify` gains BankFirst, MoorFirst, FriendHarborGone, VoyageFailed and NotSavingVoyage (rows 31-35). No toast names a player.
=======
    - `Ui_Notify` gains BankFirst, MoorFirst, FriendHarborGone, VoyageFailed and NotSavingVoyage (rows 31-35). No toast names a player.
  - Cycle 16 (M5b2). There is no new remote, attribute or payload. `Ui_Notify` gains PartyHarborFull (row 36). MatchmakingService sends it only while lit, in two cases:
    - at the join decision, to a party member past the harbor's berths;
    - when a JoinParty berth claim is refused.

    Party membership never reaches a client.
>>>>>>> REPLACE

### P17 — Config: Party rows
<<<<<<< FIND
| Friends.CacheSeconds [cycle 15] | number | 60 | FriendsPort | one IsFriendsWithAsync verdict per pair lasts this long, and an error caches as "not a friend". An unfriend or a block takes effect within 60 s |
=======
| Friends.CacheSeconds [cycle 15] | number | 60 | FriendsPort | one IsFriendsWithAsync verdict per pair lasts this long, and an error caches as "not a friend". An unfriend or a block takes effect within 60 s |
| Party.CacheSeconds [cycle 16, M5b2] | number | 5 | FriendsPort | one party answer per party id lasts this long, an error too. That is short enough for a party's staggered arrivals, and each join that needs a fresh read gets one |
| Party.MaxMembers [cycle 16, M5b2] | number | 6 | FriendsPort | the platform's largest party: at most this many party rows are read |
| Party.RecordSeconds [cycle 16, M5b2] | number | 60 | MatchmakingService | a party's record (its harbor) stays joinable from this server for this long, the same as `Harbors.ClaimSeconds` (the pre-claims). A later member finds the harbor through the registry |
>>>>>>> REPLACE

### P18 — Content Messages row 36
<<<<<<< FIND
  35. NotSavingVoyage "Voyages are paused: your progress isn't saving" [cycle 15] (MatchmakingService: `PlayerData.canWrite` false).
=======
  35. NotSavingVoyage "Voyages are paused: your progress isn't saving" [cycle 15] (MatchmakingService: `PlayerData.canWrite` false).
  36. PartyHarborFull "Your party's harbor is full ⛵" [cycle 16, M5b2].
      - MatchmakingService sends it in two cases: when a party member is past the harbor's berths (route reason PartyFull, at the join decision), and when a JoinParty berth claim is refused.
      - It names nobody.
      - It is appended at the end, so every earlier index is unchanged.
      - It has 29 characters, far inside the Toast's 338 px at 14 px GothamBold.
      - ⛵ already renders (the VoyagePrompt uses it).
>>>>>>> REPLACE

### P19 — Player Data: cycle 16 unchanged
<<<<<<< FIND
## Player Data
- **Store:** `HoldFastPlayer_v1` (`Data.StoreName`), key `u_<UserId>`, `UpdateAsync` only.
=======
## Player Data
- **[cycle 16, M5b2] No change.**
  - PlayerSchema and PlayerData are byte-identical: there is no SCHEMA_VERSION 3 and no migration.
  - The party record, the members' places and the Studio fake are server memory only.
  - Each party member's teleport uses cycle 15's own beginHandoff/endHandoff. The changelog "Cycle 16" walks the group cases.
- **Store:** `HoldFastPlayer_v1` (`Data.StoreName`), key `u_<UserId>`, `UpdateAsync` only.
>>>>>>> REPLACE

### P20 — UI Brief: M5b2 adds no UI
<<<<<<< FIND
- **M5b voyages and friends UI (cycle 15).** Every GUI size is Scale, there is no TextBox, and the layout is landscape only.
=======
- **M5b2 party routing UI (cycle 16).** M5b2 adds no UI and no GuiObject, and it changes no client script:
  - party members see the existing VoyageCurtain, each through its own `Handoff`;
  - a member past the berths, or whose party berth claim is refused, sees the PartyHarborFull toast;
  - a member whose own teleport fails sees VoyageFailed.

  No name or party list appears anywhere. The ui-designer does not run this cycle.

- **M5b voyages and friends UI (cycle 15).** Every GUI size is Scale, there is no TextBox, and the layout is landscape only.
>>>>>>> REPLACE

### P21 — Script Modifications: Cycle 16 block with complete code
<<<<<<< FIND
## Script Modifications
**Cycle 15** (M5b Harbors and friends, TYPE B). CURRENTLY = mirror 14b
=======
## Script Modifications
**Cycle 16** (M5b2 Party routing, C-SYSTEMIC). CURRENTLY = mirror 15c (f2e5cc0; 45 scripts; STAGED as v185). The line numbers below are mirror 15c's. The cycle-15 section follows this one, starting at the next bold "Cycle 15" line.
- **Changed (6):** Balance, Content, MatchmakingRules, HarborRegistry, FriendsPort and MatchmakingService.
- **New instances:** none (still 45 scripts and 11 remotes).
- **Byte-identical.** The reviewer diffs these against f2e5cc0, and any change is a finding:
  - PlayerSchema, PlayerData, Main and TeleportPort, above all;
  - CargoService, BankService, BoardingService and ShipRegistry;
  - every other ServerScriptService module;
  - every StarterGui and StarterPlayer script, CrewController and HudController included;
  - every other ReplicatedStorage.Shared module.
- **Order:** Balance → Content → MatchmakingRules → HarborRegistry → FriendsPort → MatchmakingService.
  - MatchmakingService takes more than three edits, so the scripter rewrites its whole Source (chunked, per luau-notes) from mirror 15c plus the edits below.
  - The other five take multi_edit.
- **Names in comments.** The words `SocialService`, `GetPartyAsync` and `PartyId` appear only in FriendsPort, comments included, so step 1's greps are exact. (MatchmakingRules's helper is `isPartyText`, and MatchmakingService's calls are `partyIdOf`, with a lowercase p.)
- **Local headroom** (the 200-register limit; survey read; step 0c measures it again):
  - MatchmakingService: +132 → about +116. There are 16 new top-level locals: `PARTY`, `_parties`, `_decided`, `liveRecord`, `closeIfIdle`, `partyHandDone`, `reserveParty`, `startReservation`, `newRecord`, `localPartyFacts`, `gatherPartyFacts`, `devPartyPort`, `devSeedRecord`, `decideJoin`, `parseDevParty` and `devPartySummary`.
  - MatchmakingRules: 191 → 188 (`MAX_PARTY_ID_CHARS`, `isPartyText`, `partyFull`).
  - FriendsPort: 187 → 179 (`MAX_PARTY_ID_CHARS`, `FAKE_PARTY_ERROR`, `_social`, `_partyFakes`, `_partyCache`, `_partyCalls`, `isUserId`, `livePartyAway`; `awayRows` is a module field).
  - HarborRegistry: 123 → 123 (`forget` is a module field).
  - Balance and Content: +0.
  - MatchmakingService grows to about 1,500 lines. The party code is one delimited section ("Party records") plus the runVoyage, onJoin and clear edits, so no new module is needed.
- **Formatting.** StyLua (gamemaster/stylua.toml: column_width 100, tabs) is the formatter of record. The code below gives content, not final layout, and reformatting it is expected, not a deviation. The scripter formats each Source before writing it, or wraps by hand to 100 columns. `stylua --check` (F1) must be clean on the 6 files.

- **Balance** (luau-scripter). MODIFY:
  - After header line 7 (`-- [cycle 15, M5b] Graduation, …`), add `-- [cycle 16, M5b2] Party (CacheSeconds, MaxMembers, RecordSeconds).`
  - After the `Friends` table (lines 698-700), add:
```lua
	-- [cycle 16, M5b2] Party routing (MatchmakingService, FriendsPort); dark on a live server until M5g.
	Party = {
		CacheSeconds = 5, -- one party answer per party id lasts this long (an error too)
		MaxMembers = 6, -- the platform's largest party: at most this many party rows are read
		RecordSeconds = 60, -- a party's harbor stays joinable from this server (as Harbors.ClaimSeconds)
	},
```

- **Content** (luau-scripter). MODIFY:
  - After header line 17 (`-- Voyages asserts.`), add `-- Cycle 16 (M5b2, party routing): 1 Messages row (PartyHarborFull).`
  - In Messages, after `{ Id = "NotSavingVoyage", … },` (line 291), add:
```lua
	-- [cycle 16, M5b2] MatchmakingService: a party member past the party harbor's berths; no names.
	{ Id = "PartyHarborFull", Text = "Your party's harbor is full ⛵" },
```

- **MatchmakingRules** (luau-scripter). MODIFY. `modeFor`, `voyagesLive`, `graduated`, `needsFollowFacts`, `cleanHint` and `teleportRetry` stay byte-identical. The follow block inside `route` is unchanged; the party code goes on both sides of it.
  - After header line 4, add `-- [cycle 16, M5b2] route gains the party rows and ReserveParty; needsPartyFacts.`
  - In `RouteFacts`, after `followHarbor: unknown, -- the followed user's harbor is known, fresh, with a free berth`, add:
```lua
	-- [cycle 16, M5b2] Party facts: nil until MatchmakingService gathers them.
	partyId: unknown, -- the player's party id (FriendsPort.partyIdOf): text of 1..64 characters, or ""
	partyRecord: unknown, -- this server holds the party's record and this player has not sailed from it
	partyRank: unknown, -- this member's place in that record (the reserver is 1)
	partyFree: unknown, -- berths open to the party: a record's berth count, or the away entry's free
	partyPlaying: unknown, -- party members in this server already playing (decided, no voyage)
	partyHarbor: unknown, -- a party member's harbor elsewhere is confirmed (friend, registry, psid)
	partyJoiningGraduated: unknown, -- every loaded party member here still joining is graduated
```
  - Replace lines 84-85 (`local ROUTE =` / `table.freeze({ Stay = …, JoinHarbor = "JoinHarbor" })`) with:
```lua
local ROUTE = table.freeze({
	Stay = "Stay",
	ReserveSolo = "ReserveSolo",
	JoinHarbor = "JoinHarbor",
	ReserveParty = "ReserveParty", -- [cycle 16] a new harbor for the party, owned by its record
})
```
  - After `local MAX_USER_ID = 2 ^ 53`, add `local MAX_PARTY_ID_CHARS = 64 -- [cycle 16] a platform party id is a 36-character GUID`.
  - After the `isWhole` function (line 100), add:
```lua
-- [cycle 16] A party id: text of 1..64 characters.
local function isPartyText(value: unknown): boolean
	return type(value) == "string" and value ~= "" and #(value :: string) <= MAX_PARTY_ID_CHARS
end

-- [cycle 16] A party member past the harbor's berths keeps M5b's own default without the party: a
-- graduated player stays, any other gets a harbor of its own. MatchmakingService sends one toast.
local function partyFull(graduated: unknown): (string, string)
	if graduated == true then
		return ROUTE.Stay, "PartyFull"
	end
	return ROUTE.ReserveSolo, "PartyFull"
end
```
  - In `route`, after the NotSaving block (`if facts.writable ~= true then return ROUTE.Stay, "NotSaving" end`) and before the follow block (`if isWhole(facts.followUserId, …`):
```lua
	-- [cycle 16, M5b2] A party in this server, before any follow: its record here (a member who
	-- sailed from it is never routed back: MatchmakingService leaves partyRecord unset), then a party
	-- member already playing here (the FollowFriend precedent). An unknown fact is absent.
	local partied = isPartyText(facts.partyId)
	if partied then
		if facts.partyRecord == true then
			if
				isWhole(facts.partyRank, 1, math.huge)
				and isWhole(facts.partyFree, 0, math.huge)
				and (facts.partyRank :: number) <= (facts.partyFree :: number)
			then
				return ROUTE.JoinHarbor, "PartyHarbor"
			end
			return partyFull(facts.graduated)
		end
		if isWhole(facts.partyPlaying, 1, math.huge) then
			return ROUTE.Stay, "PartyHere"
		end
	end
```
  - In `route`, after the follow block and before `if facts.graduated == true then return ROUTE.Stay, "Graduated" end`:
```lua
	-- [cycle 16, M5b2] Then, for a player who is not graduated, a party member's harbor elsewhere (a
	-- graduated player who sailed out is never pulled back), and a new harbor for the party unless
	-- everyone joining is graduated. An unknown graduation counts as not graduated.
	if partied then
		if facts.graduated ~= true and facts.partyHarbor == true then
			if isWhole(facts.partyFree, 1, math.huge) then
				return ROUTE.JoinHarbor, "PartyHarbor"
			end
			return partyFull(facts.graduated)
		end
		if facts.graduated ~= true or facts.partyJoiningGraduated ~= true then
			return ROUTE.ReserveParty, "Party"
		end
	end
```
  - Update the `route` comment to: `-- The route on join, in order: the final reasons; [cycle 16] the party in this server; the follow rows; [cycle 16] the party elsewhere and a new party harbor; graduation.` Keep the rest of the comment.
  - After `needsFollowFacts`, add:
```lua
-- [cycle 16] True when a first pass (party facts unknown) could still change with them: a party id
-- and a reason that is not final. A harbor, VIP, NotSaving, StudioOff or dark server never asks.
function MatchmakingRules.needsPartyFacts(reason: string, partyId: unknown): boolean
	return FINAL_REASONS[reason] ~= true and isPartyText(partyId)
end
```

- **HarborRegistry** (luau-scripter). MODIFY two functions. Everything else is byte-identical, including the E4 rule (no `word:SetAsync(` / `:UpdateAsync(` / `:RemoveAsync(` text anywhere).
  - After header line 18, add:
    `-- [cycle 16, M5b2] announce takes a party's members expected to follow as extra claims in the same`
    `-- h_ transform, and forget removes one u_ (a party's reserver whose own voyage did not land).`
  - Replace `announce` and its comment (lines 454-483) with:
```lua
-- The reserving server, before its teleport: s_ (a reserved server cannot learn its own code), h_
-- with the reserver's claim, and the reserver's u_ for ClaimSeconds, so a friend who follows during
-- the handoff or the harbor's boot finds it. The harbor's refresh then owns the keys. [cycle 16]
-- extraClaims: a party's members expected to follow, claimed in the same h_ transform (at most
-- cap - 1 of them, the reserver skipped), so no outsider takes their berths first; no u_ for them.
function HarborRegistry.announce(
	psid: string,
	code: string,
	userId: number,
	extraClaims: { number }?
): boolean
	if not _live or not isText(psid) or not isText(code) then
		return false
	end
	local harbors = Balance.Harbors
	local mine = tostring(userId)
	local extras: { string } = {}
	for _, id in extraClaims or {} do
		if #extras >= cap() - 1 then
			break
		end
		if id ~= userId then
			table.insert(extras, tostring(id))
		end
	end
	if
		not setValue(
			"announce",
			SERVER_PREFIX .. psid,
			serverValue(psid, code),
			harbors.ExpirySeconds
		)
	then
		return false
	end
	local created = updateValue("announce", HARBOR_PREFIX .. psid, function(old: any): any
		local value = if validHarbor(old) then old else newHarbor(0)
		local claims = liveClaims(value.claims)
		local expiresAt = now() + harbors.ClaimSeconds
		claims[mine] = expiresAt
		for _, key in extras do
			claims[key] = expiresAt
		end
		return { v = VALUE_VERSION, members = value.members, claims = claims, at = now() }
	end, harbors.ExpirySeconds)
	if not created then
		return false
	end
	return setValue("announce", USER_PREFIX .. userId, userValue(psid), harbors.ClaimSeconds)
end
```
  - After `withdraw` (line 493), add:
```lua
-- [cycle 16, M5b2] A party's reserver whose own voyage did not land: its announce-time u_ goes, so no
-- friend is shown a harbor that player is not in. The harbor's other keys stay.
function HarborRegistry.forget(userId: number)
	if not _live then
		return
	end
	removeValue("forget", USER_PREFIX .. userId)
end
```

- **FriendsPort** (luau-scripter). MODIFY. `init`, `isFriend`, `clear` and `devCalls` are byte-identical.
  - After header line 7, add:
```lua
-- [cycle 16, M5b2] The party questions too; the only file that names SocialService, PartyId or
-- GetPartyAsync: partyIdOf (Player.PartyId, server-only), partyPeers (the players here with that id;
-- no call), partyAway (SocialService:GetPartyAsync in a pcall) and the pure awayRows (this place's
-- members in another private or reserved server, as userId and PrivateServerId only; the JobId is
-- compared and dropped, and no access code is ever read). One answer per party for
-- Party.CacheSeconds. While dark each answers "", {} or nil before any property read or engine
-- call; Studio answers from the NextJoinFacts fake.
```
  - After `type Verdict = …`, add:
```lua
export type AwayMember = { userId: number, psid: string } -- [cycle 16]
export type PartyFake = { id: string, fails: boolean, away: { AwayMember } } -- [cycle 16] Studio
type PartyAnswer = { members: { AwayMember }?, at: number } -- [cycle 16]
```
  - After `local FAKE_ERROR = "fake friends error"`, add:
```lua
local MAX_PARTY_ID_CHARS = 64 -- [cycle 16] a platform party id is a 36-character GUID
local FAKE_PARTY_ERROR = "fake party error" -- [cycle 16]
```
  - After `local _calls = 0 -- Studio fake: calls that were not cached`, add:
```lua
local _social: any = nil -- [cycle 16] SocialService, resolved at first live use (never in Studio)
local _partyFakes: { [number]: PartyFake } = {} -- [cycle 16] Studio fake, by UserId
local _partyCache: { [string]: PartyAnswer } = {} -- [cycle 16] by party id
local _partyCalls = 0 -- [cycle 16] Studio fake: partyAway answers that were not cached
```
  - After `FriendsPort.clear` (line 101), add:
```lua
-- [cycle 16] A whole user id in 1..2^53.
local function isUserId(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end
	local n = value :: number
	return n == n and n % 1 == 0 and n >= 1 and n <= MAX_USER_ID
end

-- [cycle 16] Player.PartyId, or "" while dark, outside a party, in Studio without a fake, on a read
-- error, or for anything that is not text of at most 64 characters.
function FriendsPort.partyIdOf(player: Player): string
	if not _live then
		return ""
	end
	if _fake then
		local fake = _partyFakes[player.UserId]
		return if fake then fake.id else ""
	end
	local ok, value = pcall(function(): any
		return (player :: any).PartyId
	end)
	if ok and type(value) == "string" and #value <= MAX_PARTY_ID_CHARS then
		return value
	end
	return ""
end

-- [cycle 16] The other players in this server with this party id: no call, no yield. None while
-- dark, in Studio (one player; MatchmakingService adds the synthetic members) or with no id.
function FriendsPort.partyPeers(player: Player, partyId: string): { Player }
	local peers: { Player } = {}
	if not _live or _fake or partyId == "" then
		return peers
	end
	for _, other in Players:GetPlayers() do
		if other ~= player and FriendsPort.partyIdOf(other) == partyId then
			table.insert(peers, other)
		end
	end
	return peers
end

-- [cycle 16] Pure: the party rows of this place in another server that is private or reserved, at
-- most maxRows read, as { userId, psid } in the given order. Only UserId, PlaceId, JobId and
-- PrivateServerId are read; the JobId is compared and dropped. Nil when rows is not a table.
function FriendsPort.awayRows(
	rows: unknown,
	placeId: number,
	jobId: string,
	maxRows: number
): { AwayMember }?
	if type(rows) ~= "table" then
		return nil
	end
	local list = rows :: { any }
	local away: { AwayMember } = {}
	for index = 1, math.min(#list, maxRows) do
		local row = list[index]
		if type(row) == "table" then
			local userId, psid = row.UserId, row.PrivateServerId
			if
				isUserId(userId)
				and row.PlaceId == placeId
				and type(row.JobId) == "string"
				and row.JobId ~= jobId
				and type(psid) == "string"
				and psid ~= ""
			then
				table.insert(away, { userId = userId, psid = psid })
			end
		end
	end
	return away
end

-- [cycle 16] One live GetPartyAsync, filtered by awayRows; nil on any error. SocialService is
-- resolved here, at first use, in a pcall.
local function livePartyAway(partyId: string): { AwayMember }?
	local social = _social
	if social == nil then
		local found, service = pcall(game.GetService, game, "SocialService")
		if not found or service == nil then
			return nil
		end
		social = service
		_social = service
	end
	local ok, rows = pcall(social.GetPartyAsync, social, partyId)
	if not ok then
		return nil
	end
	return FriendsPort.awayRows(rows, game.PlaceId, game.JobId, Balance.Party.MaxMembers)
end

-- [cycle 16] The party's members in a harbor of this place on another server: { userId, psid }, in
-- the platform's order (invite acceptance). Nil while dark and on any error (fail closed: no away
-- fact). Every answer, an error too, is cached per party for Party.CacheSeconds; it yields live.
function FriendsPort.partyAway(player: Player, partyId: string): { AwayMember }?
	if not _live or partyId == "" then
		return nil
	end
	local clock = os.clock()
	for id, answer in _partyCache do
		if clock - answer.at >= Balance.Party.CacheSeconds then
			_partyCache[id] = nil
		end
	end
	local cached = _partyCache[partyId]
	if cached ~= nil then
		return cached.members
	end
	local members: { AwayMember }? = nil
	if _fake then
		_partyCalls += 1
		local fake = _partyFakes[player.UserId]
		local ok, result = pcall(function(): { AwayMember }
			if fake == nil or fake.id ~= partyId then
				return {}
			end
			if fake.fails then
				error(FAKE_PARTY_ERROR)
			end
			return table.clone(fake.away)
		end)
		members = if ok then result else nil
	else
		members = livePartyAway(partyId)
	end
	_partyCache[partyId] = { members = members, at = os.clock() }
	return members
end
```
  - After `FriendsPort.devCalls`, add:
```lua
-- [cycle 16] Studio only: the party fake for one user, set by MatchmakingService at each Studio join
-- from NextJoinFacts (nil clears it). Keyed by UserId, so a DevHooks Rejoin's clear keeps it.
function FriendsPort.devSetParty(userId: number, fake: PartyFake?)
	if not _fake then
		error("FriendsPort.devSetParty is Studio only")
	end
	_partyFakes[userId] = fake
end

-- [cycle 16] Studio only: the partyAway answers that were not cached (the Voyage read's partyCalls).
function FriendsPort.devPartyCalls(): number
	if not _fake then
		error("FriendsPort.devPartyCalls is Studio only")
	end
	return _partyCalls
end
```

- **MatchmakingService** (luau-scripter). MODIFY. The whole Source is rewritten from mirror 15c with these edits, in file order. Every function not named here is byte-identical: canVoyage, the three handlers, buildList, acceptHint, onJoinRequest, onPromptTriggered, mountBoard, onHeartbeat, parseFriend, parseDevWorld, init, onFailed, releaseStale and gatherFollowFacts.
  1. **Header.** After line 11, add:
     `-- [cycle 16, M5b2] Party routing at join: the party facts (FriendsPort), one server-local record per`
     `-- party that owns its harbor's reservation and announce, and one JoinParty hand per member, each`
     `-- with its own beginHandoff, claim and single-player teleport on the record's code.`
  2. **VOYAGE.** After `LabelJoinHarbor = "JoinHarbor",`, add `LabelJoinParty = "JoinParty", -- [cycle 16] a member's hand into its party's record harbor`.
  3. **MESSAGE.** After `NotSavingVoyage = "NotSavingVoyage",`, add `PartyHarborFull = "PartyHarborFull", -- [cycle 16]`. Then, after the MESSAGE table, add:
```lua
-- [cycle 16, M5b2] Party routing names: record states, the NextJoinFacts member places, the route
-- reasons this module acts on, the Party line's "not asked" and the Studio synthetic id range.
local PARTY = table.freeze({
	Reserving = "reserving",
	Ready = "ready",
	Failed = "failed",
	AtJoining = "joining", -- here, loaded and still joining (graduation from the fake)
	AtPlaying = "playing", -- here, playing (decided, no voyage)
	AtSailing = "sailing", -- went ahead into this server's record (Studio seeds the record)
	AtAway = "away", -- in a harbor on another server (the fake partyAway row)
	HarborReason = "PartyHarbor",
	FullReason = "PartyFull",
	NotAsked = "-",
	DevIdMin = 9000000001, -- Studio synthetic ids only (the DevFriendsJson range)
	DevIdMax = 9000000099,
	DevMaxMembers = 5,
	DevMaxIdChars = 64,
})
```
  4. **Types.** Before `type Target = {`, add:
```lua
-- [cycle 16] One party's harbor in this server: it owns the reservation and the announce; every
-- member's JoinParty hand waits for it and then claims its own berth. Server memory only.
type PartyRecord = {
	state: string, -- PARTY.Reserving | Ready | Failed
	psid: string?,
	code: string?, -- server memory only
	listed: boolean, -- announce succeeded: members claim berths; false: they sail unclaimed
	first: number, -- the reserver (announce's userId)
	order: { number }, -- the members' places, the reserver first; a place above the berths overflows
	open: number, -- JoinParty hands not yet ended
	landed: boolean, -- a member's teleport may have arrived: the harbor is never withdrawn
	departed: { [number]: boolean }, -- members whose sent hand ended: the record is absent for them
	firstFailed: boolean, -- the reserver's hand ended without landing: its u_ must go
	expiresAt: number, -- os.clock(): no longer joinable from here after this (Party.RecordSeconds)
}
type PartyLocal = {
	record: PartyRecord?,
	joining: { number },
	joiningGraduated: boolean,
	playing: number,
	rank: number,
}
type AwayFound = { ok: string, psid: string?, free: number }
type DevPartyMember = { id: number, at: string, graduated: boolean, psid: string? } -- Studio fake
type DevParty = { id: string, fails: boolean, members: { DevPartyMember } } -- Studio fake
```
     - `Target` gains `party: PartyRecord?, -- [cycle 16] JoinParty only`. Its label comment becomes `-- VOYAGE.LabelOpenSea | LabelReserveSolo | LabelJoinHarbor | LabelJoinParty`.
     - `type NextFacts` becomes `{ followUserId: number?, followPresent: boolean?, party: DevParty? }`.
  5. **State.** After `local _nextFacts …`, add:
```lua
local _parties: { [string]: PartyRecord } = {} -- [cycle 16] by party id; server memory only
local _decided: { [Player]: boolean } = {} -- [cycle 16] onJoin has decided this player's route
```
  6. **Party records.** Add a new section after `sendList`, before `-- The handoff runner`:
```lua
-- Party records [cycle 16, M5b2] ----------------------------------------------------------------

-- This server's record for a party, or nil. A failed record, or an idle one past its time, is
-- dropped here.
local function liveRecord(partyId: string): PartyRecord?
	local record = _parties[partyId]
	if record == nil then
		return nil
	end
	if record.state == PARTY.Failed or (record.open == 0 and os.clock() >= record.expiresAt) then
		_parties[partyId] = nil
		return nil
	end
	return record
end

-- Withdraws a ready harbor that no member can have reached: no hand left open, and none landed.
local function closeIfIdle(record: PartyRecord)
	local psid = record.psid
	if record.state ~= PARTY.Ready or record.open > 0 or record.landed or psid == nil then
		return
	end
	record.state = PARTY.Failed
	task.spawn(HarborRegistry.withdraw, psid, record.first)
end

-- One member's JoinParty hand ended (finish) or was cleared (a leave). landed: its teleport may have
-- arrived (a sent hand the player left during, or a Timeout after a send); that member never routes
-- into this record again. A reserver that did not land loses its announce-time u_ at once, or right
-- after the announce when the reservation is still running (reserveParty).
local function partyHandDone(record: PartyRecord, userId: number, landed: boolean)
	record.open = math.max(0, record.open - 1)
	if landed then
		record.landed = true
		record.departed[userId] = true
	elseif userId == record.first then
		record.firstFailed = true
		if record.psid ~= nil then
			task.spawn(HarborRegistry.forget, userId)
		end
	end
	closeIfIdle(record)
end

-- The record's reservation, once per record, off the join path: reserve, then announce with the
-- members expected to follow (order[2..berths]) pre-claimed. A failed announce leaves the harbor
-- unlisted (listed false: members sail unclaimed). A failed reserve fails every waiting hand.
local function reserveParty(record: PartyRecord)
	local reserved, code, psid = TeleportPort.reserve()
	trace("Reserve u=%d ok=%s", record.first, tostring(reserved))
	if not reserved or code == nil or psid == nil then
		record.state = PARTY.Failed
		return
	end
	record.psid = psid
	record.code = code
	local extras: { number } = {}
	for index = 2, math.min(#record.order, #Balance.World.HarborBerthOrder) do
		table.insert(extras, record.order[index])
	end
	record.listed = HarborRegistry.announce(psid, code, record.first, extras)
	if record.firstFailed then
		task.spawn(HarborRegistry.forget, record.first) -- announce wrote its u_ after the hand ended
	end
	record.state = PARTY.Ready
	closeIfIdle(record)
end

local function startReservation(record: PartyRecord)
	task.spawn(function()
		local ok, err = pcall(reserveParty, record)
		if not ok then
			record.state = PARTY.Failed
			warn("MatchmakingService: the party reservation failed: " .. tostring(err))
		end
	end)
end

-- A new record for partyId: the reserver first, then the loaded members here still joining. Idle
-- records past their time are swept first, so _parties never grows with old parties. A hand keeps
-- its own reference, so a record replaced here still ends cleanly.
local function newRecord(
	partyId: string,
	first: number,
	joining: { number },
	landed: boolean
): PartyRecord
	for id, old in _parties do
		if old.state == PARTY.Failed or (old.open == 0 and os.clock() >= old.expiresAt) then
			_parties[id] = nil
		end
	end
	local order = { first }
	for _, id in joining do
		if not table.find(order, id) then
			table.insert(order, id)
		end
	end
	local record: PartyRecord = {
		state = PARTY.Reserving,
		psid = nil,
		code = nil,
		listed = false,
		first = first,
		order = order,
		open = 0,
		landed = landed,
		departed = {},
		firstFailed = false,
		expiresAt = os.clock() + Balance.Party.RecordSeconds,
	}
	_parties[partyId] = record
	return record
end
```
  7. **finish.** After the claim/withdraw `if … elseif … end` block (lines 301-305) and before `PlayerData.endHandoff(player)`, add:
```lua
	-- [cycle 16] A JoinParty hand leaves its record: only a Timeout after a send may have landed.
	local record = target.party
	if record ~= nil then
		partyHandDone(record, player.UserId, why == TAG.Timeout and hand.sent)
	end
```
  8. **attempt.** Its comment gains `-- [cycle 16] Nothing is sent once BindToClose runs: reserve, announce, claim and the party wait yield after runVoyage's check.` After the stale-hand return and before the cargo check, add:
```lua
	if PlayerData.isClosing() then
		finish(player, nil, TAG.Closing, hand)
		return
	end
```
  9. **runVoyage.** Two additions; everything else is unchanged.
     - Its comment gains `-- [cycle 16] A JoinParty hand counts in its record from its creation until it ends.`
     - After `_voyages[player] = (_voyages[player] or 0) + 1`, add:
```lua
	local record = target.party
	if record ~= nil then
		record.open += 1
	end
```
     - After the ReserveSolo branch's last statements (`releaseStale(player, hand) return end` at 475-478) and before the closing `end` of the `if target.label == … elseif …` chain, add:
```lua
	elseif target.label == VOYAGE.LabelJoinParty then
		if record == nil then
			finish(player, MESSAGE.VoyageFailed, TAG.Failed, hand)
			return
		end
		local party: PartyRecord = record
		-- [cycle 16] Wait inside this hand (the watchdog bounds it) for the record's reservation.
		while party.state == PARTY.Reserving and _hand[player] == hand do
			task.wait(VOYAGE.GatherPollSeconds)
		end
		if _hand[player] ~= hand then
			return
		end
		local psid, code = party.psid, party.code
		if party.state ~= PARTY.Ready or psid == nil or code == nil then
			finish(player, MESSAGE.VoyageFailed, TAG.Failed, hand)
			return
		end
		target.psid = psid
		hand.code = code
		-- An unlisted harbor (announce failed) has no h_ to claim: sail unclaimed, as ReserveSolo.
		if party.listed then
			local claimed = HarborRegistry.claim(psid, player.UserId)
			hand.claimed = claimed
			if _hand[player] ~= hand then
				releaseStale(player, hand)
				return
			end
			trace("Claim u=%d ok=%s", player.UserId, tostring(claimed))
			if not claimed then
				finish(player, MESSAGE.PartyHarborFull, TAG.Claim, hand)
				return
			end
		end
```
  10. **Route on join.** After `gatherFollowFacts` and before `onJoin`, add:
```lua
-- [cycle 16] The party facts this server knows with no call: its record (absent for a member who
-- already sailed from it), the loaded members here still joining (each one's graduation; a member
-- whose profile is not loaded is not counted: it decides on its own arrival) and the members here
-- playing (decided, no voyage). In Studio the NextJoinFacts members join the real ones.
local function localPartyFacts(player: Player, partyId: string, studioParty: DevParty?): PartyLocal
	local record = liveRecord(partyId)
	if record ~= nil and record.departed[player.UserId] then
		record = nil
	end
	local joining: { number } = {}
	local joiningGraduated = true
	local playing = 0
	for _, peer in FriendsPort.partyPeers(player, partyId) do
		if _hand[peer] == nil then
			if _decided[peer] then
				playing += 1
			elseif PlayerData.get(peer) ~= nil then
				table.insert(joining, peer.UserId)
				if not graduatedOf(peer) then
					joiningGraduated = false
				end
			end
		end
	end
	if studioParty ~= nil then
		for _, member in studioParty.members do
			if member.at == PARTY.AtPlaying then
				playing += 1
			elseif member.at == PARTY.AtJoining then
				table.insert(joining, member.id)
				if not member.graduated then
					joiningGraduated = false
				end
			end
		end
	end
	local rank = 0
	if record ~= nil then
		rank = table.find(record.order, player.UserId) or #record.order + 1
	end
	return {
		record = record,
		joining = joining,
		joiningGraduated = joiningGraduated,
		playing = playing,
		rank = rank,
	}
end

-- [cycle 16] The party facts that wait, against the join's deadline (whatever is missing then is
-- absent): while a party member here is still loading, a poll until each has a profile (so its
-- graduation is known); then, only for a joiner who is not graduated, with no record and no member
-- playing here, the away harbor: the first party member (platform order) in a private or reserved
-- server of this place who is a verified friend and whose registry entry names that same harbor.
-- ok is the FriendsPort.partyAway outcome ("-" when it was not asked).
local function gatherPartyFacts(
	player: Player,
	partyId: string,
	graduated: boolean,
	studioParty: DevParty?,
	deadline: number
): AwayFound
	local found: AwayFound = { ok = PARTY.NotAsked, psid = nil, free = 0 }
	local done = false
	task.spawn(function()
		local ok, err = pcall(function()
			while os.clock() < deadline do
				local loading = false
				for _, peer in FriendsPort.partyPeers(player, partyId) do
					local undecided = not _decided[peer] and _hand[peer] == nil
					if undecided and PlayerData.get(peer) == nil then
						loading = true
						break
					end
				end
				if not loading then
					break
				end
				task.wait(VOYAGE.GatherPollSeconds)
			end
			local known = localPartyFacts(player, partyId, studioParty)
			if graduated or known.record ~= nil or known.playing > 0 or os.clock() >= deadline then
				return
			end
			local away = FriendsPort.partyAway(player, partyId)
			found.ok = tostring(away ~= nil)
			for _, member in away or {} do
				if player.Parent ~= Players or os.clock() >= deadline then
					return
				end
				if FriendsPort.isFriend(player, member.userId) then
					local entry = HarborRegistry.memberHarbor(member.userId)
					if entry ~= nil and entry.psid == member.psid then
						found.psid = entry.psid
						found.free = entry.free
						return
					end
				end
			end
		end)
		if not ok then
			warn("MatchmakingService: the party gather failed: " .. tostring(err))
		end
		done = true
	end)
	while not done and os.clock() < deadline do
		task.wait()
	end
	return { ok = found.ok, psid = found.psid, free = found.free }
end

-- [cycle 16] Studio only: the FriendsPort fake from a NextJoinFacts party (its id, its error switch
-- and its "away" members with their psids).
local function devPartyPort(fake: DevParty?): FriendsPort.PartyFake?
	if fake == nil then
		return nil
	end
	local away: { FriendsPort.AwayMember } = {}
	for _, member in fake.members do
		local psid = member.psid
		if member.at == PARTY.AtAway and psid ~= nil then
			table.insert(away, { userId = member.id, psid = psid })
		end
	end
	return { id = fake.id, fails = fake.fails, away = away }
end

-- [cycle 16] Studio only: NextJoinFacts members "sailing" went ahead into this server's record,
-- which this seeds once (the first of them reserves; landed, so a failure of the real player never
-- withdraws it).
local function devSeedRecord(partyId: string, fake: DevParty)
	if liveRecord(partyId) ~= nil then
		return
	end
	local sailing: { number } = {}
	for _, member in fake.members do
		if member.at == PARTY.AtSailing then
			table.insert(sailing, member.id)
		end
	end
	if #sailing > 0 then
		startReservation(newRecord(partyId, sailing[1], sailing, true))
	end
end
```
  11. **onJoin.** Mirror lines 555-637 are replaced whole by `decideJoin` (the old body with the party facts) and a new `MatchmakingService.onJoin` wrapper:
```lua
-- [cycle 16] The route decision (mirror 15c's onJoin body, plus the party facts). False: the join
-- goes on (Main runs finishJoin). True: a voyage is under way, and it runs resume itself if the
-- player stays. A party's facts are gathered against the same deadline as the follow facts; from
-- the local facts to the record's creation or registration nothing yields, so this server makes one
-- decision per party at a time.
local function decideJoin(
	player: Player,
	loadOutcome: string,
	loadSeconds: number,
	resume: Resume
): boolean
	publishGraduated(player)
	local previous = _gradConn[player]
	if previous then
		previous:Disconnect()
	end
	_gradConn[player] = player
		:GetAttributeChangedSignal(VOYAGE.ChestsBankedAttribute)
		:Connect(function()
			publishGraduated(player)
		end)
	local harborId = _harborId
	if harborId ~= nil and HarborRegistry.listedState() == VOYAGE.ListedState then
		task.spawn(HarborRegistry.memberJoined, harborId, player.UserId)
	end
	local followUserId: number = 0
	local studioPresent: boolean? = nil
	local studioParty: DevParty? = nil
	if _isStudio then
		local nextFacts = _nextFacts[player.UserId]
		_nextFacts[player.UserId] = nil
		if nextFacts ~= nil then
			followUserId = nextFacts.followUserId or 0
			studioPresent = nextFacts.followPresent
			studioParty = nextFacts.party
		end
		FriendsPort.devSetParty(player.UserId, devPartyPort(studioParty))
	else
		followUserId = player.FollowUserId
	end
	local partyId = FriendsPort.partyIdOf(player)
	local deadline = os.clock() + Balance.Voyage.JoinFactsSeconds
	local facts: MatchmakingRules.RouteFacts = {
		live = true,
		routeOnJoin = _routeOnJoin,
		mode = ShipRegistry.serverMode(),
		reason = _reason,
		writable = loadOutcome == VOYAGE.OutcomeNew or loadOutcome == VOYAGE.OutcomeLoaded,
		graduated = graduatedOf(player),
		followUserId = followUserId,
		followFriend = nil,
		followPresent = nil,
		followHarbor = nil,
		partyId = partyId,
		partyRecord = nil,
		partyRank = nil,
		partyFree = nil,
		partyPlaying = nil,
		partyHarbor = nil,
		partyJoiningGraduated = nil,
	}
	local outcome, why = MatchmakingRules.route(facts)
	local needsParty = MatchmakingRules.needsPartyFacts(why, partyId)
	local followPsid: string? = nil
	if MatchmakingRules.needsFollowFacts(why, followUserId) then
		local gathered = gatherFollowFacts(player, followUserId, studioPresent)
		if player.Parent ~= Players then
			return false -- left during the gather; clear has already run
		end
		facts.followFriend = gathered.friend
		facts.followPresent = gathered.present
		facts.followHarbor = gathered.harbor
		followPsid = gathered.psid
		outcome, why = MatchmakingRules.route(facts)
	end
	local here: PartyLocal? = nil
	local awayPsid: string? = nil
	if needsParty then
		if studioParty ~= nil then
			devSeedRecord(partyId, studioParty)
		end
		local away =
			gatherPartyFacts(player, partyId, facts.graduated == true, studioParty, deadline)
		if player.Parent ~= Players then
			return false -- left during the gather; clear has already run
		end
		-- From here to the record's creation or registration nothing yields.
		local found = localPartyFacts(player, partyId, studioParty)
		here = found
		awayPsid = away.psid
		facts.partyRecord = found.record ~= nil
		facts.partyRank = found.rank
		facts.partyPlaying = found.playing
		facts.partyJoiningGraduated = found.joiningGraduated
		if found.record ~= nil then
			facts.partyFree = #Balance.World.HarborBerthOrder
		elseif away.psid ~= nil then
			facts.partyHarbor = true
			facts.partyFree = away.free
		end
		outcome, why = MatchmakingRules.route(facts)
		trace(
			"Party u=%d ok=%s here=%d playing=%d harbor=%s rank=%d",
			player.UserId,
			away.ok,
			#found.joining,
			found.playing,
			if found.record ~= nil then "local" elseif away.psid ~= nil then "away" else "-",
			found.rank
		)
	end
	trace(
		"Join u=%d load=%s wait=%.1f route=%s/%s",
		player.UserId,
		loadOutcome,
		loadSeconds,
		outcome,
		why
	)
	if why == PARTY.FullReason then
		notify(player, MESSAGE.PartyHarborFull)
	end
	local route = MatchmakingRules.Route
	local record = if here then here.record else nil
	if record ~= nil and not table.find(record.order, player.UserId) then
		table.insert(record.order, player.UserId) -- a place, kept even past the berths
	end
	local target: Target
	if outcome == route.ReserveParty and here ~= nil then
		local created = newRecord(partyId, player.UserId, here.joining, false)
		task.spawn(runVoyage, player, {
			label = VOYAGE.LabelJoinParty,
			kind = TeleportPort.Kind.Reserved,
			party = created,
		}, resume)
		startReservation(created)
		return true
	elseif record ~= nil and why == PARTY.HarborReason then
		target =
			{ label = VOYAGE.LabelJoinParty, kind = TeleportPort.Kind.Reserved, party = record }
	elseif awayPsid ~= nil and why == PARTY.HarborReason then
		target =
			{ label = VOYAGE.LabelJoinHarbor, kind = TeleportPort.Kind.Reserved, psid = awayPsid }
	elseif outcome == route.JoinHarbor and followPsid ~= nil then
		target =
			{ label = VOYAGE.LabelJoinHarbor, kind = TeleportPort.Kind.Reserved, psid = followPsid }
	elseif outcome == route.ReserveSolo then
		target = { label = VOYAGE.LabelReserveSolo, kind = TeleportPort.Kind.Reserved }
	else
		return false
	end
	task.spawn(runVoyage, player, target, resume)
	return true
end

-- Main.joinData, after the load and before finishJoin. False: the join goes on (Main runs
-- finishJoin). True: a voyage is under way, and it runs resume itself if the player stays.
-- [cycle 16] Once decided, even by an error (Main's pcall then runs finishJoin), a player who is
-- still here counts as playing for its party's later members.
function MatchmakingService.onJoin(
	player: Player,
	loadOutcome: string,
	loadSeconds: number,
	resume: Resume
): boolean
	if not _live then
		return false
	end
	local ok, result = pcall(decideJoin, player, loadOutcome, loadSeconds, resume)
	if player.Parent == Players then
		_decided[player] = true
	end
	if not ok then
		error(result, 0)
	end
	return result == true
end
```
      The ReserveParty branch spawns runVoyage first, so the hand is open before the reservation can finish. If a reserver's beginHandoff is refused at once, `open` stays 0 while the record is still reserving, so closeIfIdle withdraws as soon as the reservation is ready. A FollowFriend or FollowHarbor outcome reaches the same branches as in mirror 15c (Stay, or the `followPsid` branch).
  12. **clear.** Its comment gains `[cycle 16] A JoinParty hand leaves its record: one that sent may have arrived, so the harbor is never withdrawn for it, and that member is never routed back into it.` Its first lines become:
```lua
function MatchmakingService.clear(player: Player)
	local hand = _hand[player]
	local record = if hand then hand.target.party else nil
	if hand ~= nil and record ~= nil then
		partyHandDone(record, player.UserId, hand.sent)
	end
	_hand[player] = nil
	_decided[player] = nil
```
      The rest is unchanged.
  13. **Studio.** Before `devVoyage`, add:
```lua
-- [cycle 16] The Voyage read's party=: "-", or "<state>,<open>,<landed>" of the record for this
-- player's party id (no psid, no code).
local function devPartySummary(player: Player): string
	local record = _parties[FriendsPort.partyIdOf(player)]
	if record == nil then
		return "-"
	end
	return string.format("%s,%d,%s", record.state, record.open, tostring(record.landed))
end

-- [cycle 16] NextJoinFacts "party": {"id", "fails"?, "members"}: id text of 1..64 characters, fails a
-- boolean, members an array of 1..5 rows {"id", "at", "graduated"?, "psid"?}: a synthetic id in
-- PARTY.DevIdMin..DevIdMax (never the caller, never twice), at one of joining | playing | sailing |
-- away, graduated a boolean for joining only, psid text for away only (and required there). Any
-- other key or value: nil.
local function parseDevParty(raw: any, callerId: number): DevParty?
	if type(raw) ~= "table" then
		return nil
	end
	for key in raw do
		if key ~= "id" and key ~= "fails" and key ~= "members" then
			return nil
		end
	end
	local partyId, fails, rows = raw.id, raw.fails, raw.members
	if not isText(partyId) or #partyId > PARTY.DevMaxIdChars then
		return nil
	end
	if (fails ~= nil and type(fails) ~= "boolean") or type(rows) ~= "table" then
		return nil
	end
	local count = 0
	for _ in rows do
		count += 1
	end
	if count < 1 or count > PARTY.DevMaxMembers then
		return nil
	end
	local members: { DevPartyMember } = {}
	local seen: { [number]: boolean } = {}
	for index = 1, count do
		local row = rows[index]
		if type(row) ~= "table" then
			return nil
		end
		for key in row do
			if key ~= "id" and key ~= "at" and key ~= "graduated" and key ~= "psid" then
				return nil
			end
		end
		local id, at, graduated, psid = row.id, row.at, row.graduated, row.psid
		if not isWhole(id, PARTY.DevIdMin, PARTY.DevIdMax) or id == callerId or seen[id] then
			return nil
		end
		if
			at ~= PARTY.AtJoining
			and at ~= PARTY.AtPlaying
			and at ~= PARTY.AtSailing
			and at ~= PARTY.AtAway
		then
			return nil
		end
		if graduated ~= nil and (type(graduated) ~= "boolean" or at ~= PARTY.AtJoining) then
			return nil
		end
		if psid ~= nil and not isText(psid) then
			return nil
		end
		if (at == PARTY.AtAway) ~= (psid ~= nil) then
			return nil
		end
		seen[id] = true
		table.insert(members, { id = id, at = at, graduated = graduated == true, psid = psid })
	end
	return { id = partyId, fails = fails == true, members = members }
end
```
      - **devVoyage.** The format string gains ` partyCalls=%d party=%s` at its end, after `refused=%s`. The arguments gain `FriendsPort.devPartyCalls(),` and `devPartySummary(player)` after `_refused[player] or "-"`.
      - **devNextFacts.** Its last two statements become:
```lua
	local party: DevParty? = nil
	if value.party ~= nil then
		party = parseDevParty(value.party, player.UserId)
		if party == nil then
			return "bad json"
		end
	end
	_nextFacts[player.UserId] =
		{ followUserId = followUserId, followPresent = followPresent, party = party }
	return "set"
```
      - The `dev` comment gains `[cycle 16] NextJoinFacts also takes "party" (parseDevParty).`
  14. **Evidence formats.** Cycle 15's eleven formats are byte-identical. One is added: `[HF-M5] Party u=%d ok=%s here=%d playing=%d harbor=%s rank=%d`. Its fields:
      - ok: `true` or `false` is the partyAway outcome; `-` means it was not asked;
      - here: loaded party members here who are still joining;
      - playing: party members here who are playing;
      - harbor: `local` (this server's record), `away` (a confirmed harbor elsewhere) or `-`;
      - rank: this member's place in a record, or 0.

      It carries no partyId, psid, code or member id. The record's reservation prints cycle 15's `[HF-M5] Reserve u=%d ok=%s`, with u = the reserver, once per record.

**Cycle 15** (M5b Harbors and friends, TYPE B). CURRENTLY = mirror 14b
>>>>>>> REPLACE

### P22 — Progression Arc: M5b2
<<<<<<< FIND
  - **M5b2 party routing** (dark on live servers): a party lands together, and M5b's route table gains the party rows.
=======
  - **M5b2 party routing** (cycle 16, dark on live servers): a party lands together. Members still joining go into one harbor when one of them is not graduated; otherwise they stay with a member who already plays. M5b's route table gains the party rows. The escalation is the first group move: one harbor for the friends you came with.
>>>>>>> REPLACE

### P23 — Build Order: M5b2 Party routing (cycle 16)
<<<<<<< FIND
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
=======
- **M5b2 "Party routing" (cycle 16, TYPE C C-SYSTEMIC; 0 parts, 0 new scripts, 0 new remotes, no schema change)**
  - The Studio MCP is used on the HOLD FAST session, studio 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (Team Create; also the Private stage).
  - **Terms.**
    - Unchanged from cycle 15 (Build Order "M5b", Terms): G, P, P0, P1 and F (seeds), the Voyage read, the UI read and Stand. The seed names P0 and P1 are never step names; this cycle's party steps are named PA0-PA12.
    - The Voyage read now ends with ` partyCalls=<n> party=<-|state,open,landed>`. An expected read names only the fields it checks.
    - **Rejoin with a seed.** `Invoke("Rejoin", "<name>", G)` and `Invoke("Rejoin", "<name>", P0)` are one Server chunk that builds the seed (G's `<today>` is `math.floor(os.time() / 86400)`, computed in the same chunk) and calls `ServerStorage.DevHooks:Invoke("Rejoin", "<name>", <seed>)`. Expect `started`.
    - The party facts for `Invoke("NextJoinFacts", "<name>", <json>)` are:
      - `Q1` = `{"party":{"id":"fake-party-1","members":[{"id":9000000011,"at":"joining","graduated":true},{"id":9000000012,"at":"joining"}]}}`
      - `Q2` = `{"party":{"id":"fake-party-2","members":[{"id":9000000013,"at":"sailing"}]}}`
      - `Q3` = `{"party":{"id":"fake-party-3","members":[{"id":9000000014,"at":"sailing"},{"id":9000000015,"at":"sailing"},{"id":9000000016,"at":"sailing"},{"id":9000000017,"at":"sailing"}]}}`
      - `Q4` = `{"party":{"id":"fake-party-4","members":[{"id":9000000001,"at":"away","psid":"fake-psid-1"}]}}` (Tester A: a friend, harbor free 2)
      - `Q4b` = `{"party":{"id":"fake-party-5","members":[{"id":9000000002,"at":"away","psid":"fake-psid-2"}]}}` (Tester B: a friend, harbor free 0)
      - `Q4c` = `{"party":{"id":"fake-party-6","members":[{"id":9000000005,"at":"away","psid":"fake-psid-5"}]}}` (Tester E: an error id, so never a friend)
      - `Q5` = `{"party":{"id":"fake-party-7","fails":true,"members":[{"id":9000000001,"at":"away","psid":"fake-psid-1"}]}}`
      - `Q5b` = `{"party":{"id":"fake-party-7","members":[{"id":9000000024,"at":"away","psid":"fake-psid-none"}]}}`
      - `Q6` = `{"party":{"id":"fake-party-8","members":[{"id":9000000018,"at":"playing"}]}}`
      - `Q7` = `{"party":{"id":"fake-party-9","members":[{"id":9000000019,"at":"joining","graduated":true}]}}`
      - `Q8` = `{"party":{"id":"fake-party-10","members":[{"id":9000000020,"at":"sailing"}]}}`
      - `Q9` = `{"party":{"id":"fake-party-11","members":[{"id":9000000021,"at":"joining"}]}}`
      - `Q10` = `{"party":{"id":"fake-party-12","members":[{"id":9000000022,"at":"joining"}]}}`
      - `Q11` = `{"followUserId":9000000001,"followPresent":true,"party":{"id":"fake-party-13","members":[{"id":9000000023,"at":"joining"}]}}`
    - **Toast log arm** (Client; returns at once and keeps logging until play stops; arming again clears the log. This is the M2Log pattern, cycle 9):
      ```lua
      local lp = game:GetService("Players").LocalPlayer
      local run = (lp:GetAttribute("M5Run") or 0) + 1
      lp:SetAttribute("M5Run", run)
      lp:SetAttribute("M5Toasts", "")
      game:GetService("ReplicatedStorage").Remotes.Ui_Notify.OnClientEvent:Connect(function(index)
      	if lp:GetAttribute("M5Run") ~= run then return end
      	local log = lp:GetAttribute("M5Toasts") or ""
      	lp:SetAttribute("M5Toasts", if log == "" then tostring(index) else log .. "," .. tostring(index))
      end)
      return "toasts armed, run " .. run
      ```
    - **Toast read** (Client): `return game:GetService("Players").LocalPlayer:GetAttribute("M5Toasts")`.
      - Messages index 36 is PartyHarborFull, 34 is VoyageFailed and 33 is FriendHarborGone.
      - An expected toast read is an ordered subsequence: "contains 36" or "contains 36, then 34". Any other index (a join toast from finishJoin) is reported, not failed.
      - If the read is "" while the console shows the matching route or Unfreeze line, the MCP did not keep the connection. Report that as a test-environment note, and judge from the console.
  - **Render gate.** Every play session passes cycle 13's render gate first.
  - **Dev attributes.** Every one is set in Edit before start_stop_play and cleared after play stops. Never set one while a session runs.
  0. **Game Master** (Edit reads and the repo, before any build step):
     - a. **D0** (cycle 14's chunk with cycle 15's dev list of 10 names): expect `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`. The step-3 listing shows 45 scripts and 11 remotes.
     - b. **Repo:**
       - `git diff --stat f2e5cc0 -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
       - `gamemaster/releases/.schema-snapshot.json` reads version 2, hash 36631f4f719c5d56.
     - c. **Compile headroom.** Pad with `local _padN = nil` lines after line 1 and compile with loadstring, never calling the result. Survey read: MatchmakingService +132, MatchmakingRules +191, FriendsPort +187 and HarborRegistry +123. A lower figure is a note for the scripter, not a stop.
     - d. **script_grep** over every script: `PartyId`, `SocialService` and `GetPartyAsync` have no hit (survey read).
  1. **luau-scripter**, in this order (Script Modifications, "Cycle 16"): Balance → Content → MatchmakingRules → HarborRegistry → FriendsPort → MatchmakingService. Verify:
     - **V1 and V2** (cycle 15's chunks, unchanged): each expects `0 failed `. V1's rows carry no party fields, so every M5b row must route as before.
     - **X1, the party rows** (Edit, on a clone):
       ```lua
       local m = require(game:GetService("ServerScriptService").Services.MatchmakingRules:Clone())
       local B = { live = true, routeOnJoin = true, mode = "OpenSea", reason = "Public", writable = true, graduated = false, followUserId = 0, partyId = "party-1" }
       local function with(t) local c = table.clone(B) for k, v in t do c[k] = v end return c end
       local N = table.clone(B)
       N.partyId = nil
       local A = 9000000001
       local cases = {
       	{ N, "ReserveSolo", "Ungraduated" }, { with({ partyId = "" }), "ReserveSolo", "Ungraduated" },
       	{ with({ partyId = string.rep("a", 65) }), "ReserveSolo", "Ungraduated" }, { with({ partyId = 5 }), "ReserveSolo", "Ungraduated" },
       	{ with({ partyId = string.rep("a", 64) }), "ReserveParty", "Party" }, { B, "ReserveParty", "Party" },
       	{ with({ graduated = true }), "ReserveParty", "Party" }, { with({ graduated = true, partyJoiningGraduated = true }), "Stay", "Graduated" },
       	{ with({ graduated = true, partyJoiningGraduated = false }), "ReserveParty", "Party" }, { with({ partyJoiningGraduated = true }), "ReserveParty", "Party" },
       	{ with({ partyRecord = true, partyRank = 1, partyFree = 4 }), "JoinHarbor", "PartyHarbor" },
       	{ with({ partyRecord = true, partyRank = 4, partyFree = 4 }), "JoinHarbor", "PartyHarbor" },
       	{ with({ partyRecord = true, partyRank = 5, partyFree = 4 }), "ReserveSolo", "PartyFull" },
       	{ with({ graduated = true, partyRecord = true, partyRank = 5, partyFree = 4 }), "Stay", "PartyFull" },
       	{ with({ graduated = true, partyRecord = true, partyRank = 2, partyFree = 4, partyJoiningGraduated = true }), "JoinHarbor", "PartyHarbor" },
       	{ with({ partyRecord = true, partyRank = 2, partyFree = 4, partyPlaying = 1, partyHarbor = true }), "JoinHarbor", "PartyHarbor" },
       	{ with({ partyPlaying = 1 }), "Stay", "PartyHere" }, { with({ partyPlaying = 1, partyHarbor = true, partyFree = 3 }), "Stay", "PartyHere" },
       	{ with({ graduated = true, partyPlaying = 2 }), "Stay", "PartyHere" },
       	{ with({ partyHarbor = true, partyFree = 2 }), "JoinHarbor", "PartyHarbor" },
       	{ with({ partyHarbor = true, partyFree = 1, partyJoiningGraduated = false }), "JoinHarbor", "PartyHarbor" },
       	{ with({ partyHarbor = true, partyFree = 0 }), "ReserveSolo", "PartyFull" },
       	{ with({ graduated = true, partyHarbor = true, partyFree = 3, partyJoiningGraduated = true }), "Stay", "Graduated" },
       	{ with({ followUserId = A, followFriend = true, followPresent = true }), "Stay", "FollowFriend" },
       	{ with({ graduated = true, partyJoiningGraduated = true, followUserId = A, followFriend = true, followHarbor = true }), "JoinHarbor", "FollowHarbor" },
       	{ with({ followUserId = A, followFriend = true, followHarbor = true }), "JoinHarbor", "FollowHarbor" },
       	{ with({ partyRecord = true, partyRank = 2, partyFree = 4, followUserId = A, followFriend = true, followPresent = true }), "JoinHarbor", "PartyHarbor" },
       	{ with({ partyPlaying = 1, followUserId = A, followFriend = true, followHarbor = true }), "Stay", "PartyHere" },
       	{ with({ partyHarbor = true, partyFree = 3, followUserId = A, followFriend = true, followPresent = true }), "Stay", "FollowFriend" },
       	{ with({ writable = false, partyRecord = true, partyRank = 1, partyFree = 4 }), "Stay", "NotSaving" },
       	{ with({ reason = "Vip", partyHarbor = true, partyFree = 3 }), "Stay", "Vip" },
       	{ with({ mode = "Harbor", reason = "Reserved", partyRecord = true, partyRank = 1, partyFree = 4 }), "Stay", "Harbor" },
       	{ with({ live = false, partyPlaying = 1 }), "Stay", "Dark" },
       	{ with({ routeOnJoin = false, partyRecord = true, partyRank = 1, partyFree = 4 }), "Stay", "StudioOff" },
       	{ with({ partyRecord = "true", partyRank = 1, partyFree = 4 }), "ReserveParty", "Party" },
       	{ with({ partyRecord = true, partyRank = "1", partyFree = 4 }), "ReserveSolo", "PartyFull" },
       	{ with({ partyRecord = true, partyRank = 0 / 0, partyFree = 4 }), "ReserveSolo", "PartyFull" },
       	{ with({ partyRecord = true, partyRank = 1.5, partyFree = 4 }), "ReserveSolo", "PartyFull" },
       	{ with({ partyRecord = true, partyRank = 1 }), "ReserveSolo", "PartyFull" },
       	{ with({ partyPlaying = 0.5 }), "ReserveParty", "Party" }, { with({ partyPlaying = -1 }), "ReserveParty", "Party" },
       	{ with({ partyHarbor = "true", partyFree = 3 }), "ReserveParty", "Party" },
       	{ with({ partyHarbor = true, partyFree = -1 }), "ReserveSolo", "PartyFull" },
       	{ with({ graduated = true, partyJoiningGraduated = "true" }), "ReserveParty", "Party" },
       	{ with({ graduated = "true", partyJoiningGraduated = true }), "ReserveParty", "Party" },
       }
       local failed = {}
       for i, c in cases do
       	local o, r = m.route(c[1])
       	if o ~= c[2] or r ~= c[3] then table.insert(failed, string.format("%d: %s/%s", i, tostring(o), tostring(r))) end
       end
       local np = {
       	{ "Harbor", "party-1", false }, { "Vip", "party-1", false }, { "NotSaving", "party-1", false }, { "Dark", "party-1", false },
       	{ "StudioOff", "party-1", false }, { "Ungraduated", "party-1", true }, { "Graduated", "party-1", true }, { "Party", "party-1", true },
       	{ "FollowFriend", "party-1", true }, { "Ungraduated", "", false }, { "Ungraduated", nil, false },
       	{ "Ungraduated", string.rep("a", 65), false }, { "Ungraduated", 7, false },
       }
       for i, c in np do if m.needsPartyFacts(c[1], c[2]) ~= c[3] then table.insert(failed, "np" .. i) end end
       if m.Route.ReserveParty ~= "ReserveParty" then table.insert(failed, "route") end
       return #failed .. " failed " .. table.concat(failed, "; ")
       ```
       Expect `0 failed `. The rows cover:
       - 1-5: junk party ids;
       - 6-10: a party of one, and graduation;
       - 11-16: the record, its cap and its precedence;
       - 17-19: PartyHere;
       - 20-23: the away harbor, its cap and the no-loop row;
       - 24-29: party against follow (same-server party rows first, then follow, then away and ReserveParty);
       - 30-34: the final reasons win;
       - 35-45: junk facts.
     - **X2, Balance and Content** (Edit, on a clone of Shared):
       ```lua
       local Shared = game:GetService("ReplicatedStorage").Shared:Clone()
       local B, C = require(Shared.Config.Balance), require(Shared.Config.Content)
       local p = B.Party
       local i = C.MessageIndex.PartyHarborFull
       local out = string.format("party=%d,%d,%d friends=%d join=%d enabled=%s messages=%d idx=%d,%d text=%s",
       	p.CacheSeconds, p.MaxMembers, p.RecordSeconds, B.Friends.CacheSeconds, B.Voyage.JoinFactsSeconds,
       	tostring(B.Server.OpenSeaEnabled), #C.Messages, i, C.MessageIndex.NotSavingVoyage, C.Messages[i].Text)
       Shared:Destroy()
       return out
       ```
       Expect `party=5,6,60 friends=60 join=5 enabled=false messages=36 idx=36,35 text=Your party's harbor is full ⛵`. Cycle 15's V3 now reads `messages=36`; the rest of V3 is unchanged.
     - **X3, the away-row filter** (Edit, on a clone of FriendsPort; awayRows is pure):
       ```lua
       local F = require(game:GetService("ServerScriptService").Services.FriendsPort:Clone())
       local P, J = 111, "job-here"
       local function row(u, p, j, s) return { UserId = u, PlaceId = p, JobId = j, PrivateServerId = s } end
       local function show(list)
       	if list == nil then return "nil" end
       	local out = {}
       	for _, m in list do table.insert(out, string.format("%d:%s", m.userId, m.psid)) end
       	return table.concat(out, ",")
       end
       local A = row(9000000001, P, "job-a", "psid-a")
       local seven, six = {}, {}
       for i = 1, 7 do
       	table.insert(seven, row(9000000000 + i, P, "job-" .. i, "psid-" .. i))
       	if i <= 6 then table.insert(six, string.format("%d:psid-%d", 9000000000 + i, i)) end
       end
       local cases = {
       	{ {}, "" }, { { A }, "9000000001:psid-a" },
       	{ { row(9000000001, 222, "job-a", "psid-a") }, "" }, { { row(9000000001, P, J, "psid-a") }, "" },
       	{ { row(9000000001, P, "job-a", "") }, "" }, { { row(9000000001, P, "job-a", nil) }, "" },
       	{ { row(9000000001, P, nil, "psid-a") }, "" }, { { row(1.5, P, "job-a", "psid-a") }, "" },
       	{ { row(0 / 0, P, "job-a", "psid-a") }, "" }, { { row("9000000001", P, "job-a", "psid-a") }, "" },
       	{ { "junk", A }, "9000000001:psid-a" }, { seven, table.concat(six, ",") }, { "junk", "nil" },
       }
       local failed = {}
       for i, c in cases do
       	local got = show(F.awayRows(c[1], P, J, 6))
       	if got ~= c[2] then table.insert(failed, i .. ":" .. got) end
       end
       return #failed .. " failed " .. table.concat(failed, "; ")
       ```
       Expect `0 failed `.
     - **Compile.** Every changed Source compiles: loadstring returns a function, which is never called. Each also compiles with extra top-level locals after line 1: MatchmakingService +110, MatchmakingRules +185, FriendsPort +175 and HarborRegistry +120.
     - **Format.** `stylua --check` is clean on the 6 files.
     - **script_grep.** Run each pattern on its own. A hit anywhere on a line counts, comments included:
       - `OpenSeaEnabled = false` appears once, in Balance;
       - `SocialService`, `GetPartyAsync` and `PartyId` (case-sensitive) appear only in FriendsPort;
       - `GetPlayersByPartyId`, `TeleportPartyAsync`, `TeleportToPrivateServer`, `ReserveServer%(`, `IsFriendsWith%(` and `TeleportToPlaceInstance` have no hit;
       - `ReservedServerAccessCode` and `TeleportService` appear only in TeleportPort, `MemoryStoreService` only in HarborRegistry, and `IsFriendsWith` only in FriendsPort (all unchanged);
       - `SetTeleportData`, `GetJoinData` and `TeleportData` have no hit;
       - `GetPropertyChangedSignal` has no new hit;
       - `PlayerData%.update` has no hit in MatchmakingService, and `draft%.` has no new hit;
       - `print%(` has no new call site (the Party line goes through `trace`);
       - `[^%.%w:]wait%(`, `[^%.%w:]spawn%(`, `loadstring` and `TODO` have no new hit;
       - in HarborRegistry, `:SetAsync%(`, `:UpdateAsync%(` and `:RemoveAsync%(` have no hit.
     - **Length.** PlayerSchema, PlayerData, Main, TeleportPort, CargoService and every UI script match their mirror 15c lengths.
     - The scripter starts no play session.
  2. **Game Master:** mirror and mirror-gate (pre-review).
     - Expect 45 scripts and PASS, with no S0-S3, R1-R3, E4 or F1.
     - `git diff --stat f2e5cc0 -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau gamemaster/src-mirror/ServerScriptService/Services/PlayerData.luau gamemaster/src-mirror/ServerScriptService/Main.server.luau gamemaster/src-mirror/ServerScriptService/Services/TeleportPort.luau` prints nothing.
     - Pass the reviewer `schema-guard: clean against v2 36631f4f719c5d56; PlayerSchema byte-identical`.
  3. **luau-reviewer.** Focus:
     - **The group handoff.** Walk each case in the changelog "Cycle 16", Player data:
       - a member's final InitFailed;
       - BindToClose mid-group, with attempt's new isClosing check;
       - a crash between steps;
       - a leave mid-gather and mid-hand;
       - the rejoin loop;
       - the dupe argument.

       Then confirm each of these:
       - `open` counts each JoinParty hand exactly once: +1 at hand creation in runVoyage, −1 in finish or in clear, never both (finish returns unless `_hand[player] == hand`, and clear sets it nil first);
       - closeIfIdle withdraws only a Ready record with no open hand and nothing landed;
       - a leave (clear) never unclaims, and when it sent, it marks landed and departed;
       - a departed member's localPartyFacts sees no record (the no-loop rule for the record row);
       - `forget` runs only for the reserver and only when it did not land: in partyHandDone when psid is set, and after the announce when firstFailed (covering an end during the announce's yields);
       - `listed` comes from announce's return, and an unlisted record's hands skip the claim and send;
       - the ReserveParty branch spawns runVoyage before startReservation;
       - nothing yields from `localPartyFacts` to `newRecord` or the order registration;
       - `onJoin` marks `_decided` after decideJoin, even when it throws, then re-raises; a player who left is never marked.
     - **Live-safety greps** (step 1's list), plus:
       - onJoin's first statement is unchanged;
       - `partyIdOf`, `partyPeers` and `partyAway` each return while dark before any `PartyId` read, `GetService` or `GetPartyAsync`;
       - SocialService is resolved only inside `livePartyAway`, which is reached only when `_live and not _fake`;
       - no SocialService call can happen while dark or in Studio;
       - `Balance.Server.OpenSeaEnabled` is false.
     - **Codes and privacy:**
       - FriendsPort never reads ReservedServerAccessCode, and `awayRows` keeps only `{userId, psid}`;
       - an away harbor's code comes only from `HarborRegistry.resolveCode` in M5b's JoinHarbor branch (resolve, then claim);
       - `record.code` comes only from `TeleportPort.reserve`;
       - the Party line, the Voyage read's `party=` and every dev string carry no partyId, psid or code;
       - party data never reaches a client or an attribute.
     - **HarborRegistry:**
       - announce's `extras` are computed before the transform, and the transform stays pure (no yield, no Instance);
       - extras are capped at cap − 1, and the reserver is skipped;
       - `forget` runs only when live;
       - the E4 forms hold.
     - **The rules.**
       - Row order: final reasons; record; PartyHere; follow; away (not graduated only); ReserveParty; graduation.
       - The no-loop argument: a graduated player is never routed to an away harbor (X1 row 23), and never back into a record it sailed from.
       - An explicit follow beats the away and ReserveParty rows (X1 rows 24-29).
       - Only loaded peers count as joining.
     - **Dev:**
       - parseDevParty refuses unknown keys, ids outside 9000000001-9000000099, the caller and duplicates;
       - `devSetParty` and `devPartyCalls` error outside Studio.
     - **Kid safety:** no UI change, no TextBox, and one fixed toast that names nobody.
  4. **Game Master: sessions D, PA, R and the V-regression**, after the reviewer's PASS. Install the helpers and verify `ServerStorage.AgentHelpers`; they stay installed through step 7.
     - **Session D (dark)**, as in cycle 15 (Edit: `DevVoyagesDark = true`, `DevServerMode = "OpenSea"`, `DevRouteOnJoin = true`, `DevFriendsJson = F`):
       - D1's Voyage read gains `partyCalls=0 party=-`;
       - D2 and D3 are unchanged;
       - **D4 (new).** `Invoke("NextJoinFacts", "<name>", Q1)` → `set`, then `Invoke("Rejoin", "<name>")` → `started`. After 5 s:
         - the Voyage read shows `live=false … fake=n=0 units=0 friendCalls=0 refused=- partyCalls=0 party=-`;
         - DataState is Ready;
         - `get_console_output` has no `[HF-M5]` line and no error.
       - Stop; confirm Edit; clear the four attributes.
     - **Session PA (party).** Edit: `DevServerMode = "OpenSea"`, `DevRouteOnJoin = true`, `DevFriendsJson = F`, `DevSeedJson = G` (with `<today>` computed in the same call). Then the render gate, the Memory store, and about 70 rounds. The fake's counters run through the session in order: reserves fake-rsv-1 to fake-rsv-9, fake n 0 to 8, and partyCalls 0 to 8.
       - **PA0, start and parse:**
         - 6 s after join, the console shows `route=Stay/Graduated`, and the Voyage read shows `fake=n=0 partyCalls=0 party=-`.
         - Each NextJoinFacts below → `bad json`:
           - `{"party":{"id":"","members":[{"id":9000000011,"at":"joining"}]}}`
           - `{"party":{"id":"x","members":[]}}`
           - `{"party":{"id":"x","members":[{"id":42,"at":"joining"}]}}`
           - `{"party":{"id":"x","members":[{"id":9000000011,"at":"lost"}]}}`
           - `{"party":{"id":"x","members":[{"id":9000000001,"at":"away"}]}}`
           - `{"party":{"id":"x","members":[{"id":9000000011,"at":"joining","psid":"p"}]}}`
           - `{"party":{"id":"x","members":[{"id":9000000018,"at":"playing","graduated":true}]}}`
           - `{"party":{"id":"x","members":[{"id":9000000011,"at":"joining"},{"id":9000000011,"at":"joining"}]}}`
           - `{"party":{"id":"x","members":[{"id":9000000011,"at":"joining"},{"id":9000000012,"at":"joining"},{"id":9000000013,"at":"joining"},{"id":9000000014,"at":"joining"},{"id":9000000015,"at":"joining"},{"id":9000000016,"at":"joining"}]}}`
           - `{"party":{"id":"x","extra":1,"members":[{"id":9000000011,"at":"joining"}]}}`
         - Then `{}` → `set`.
       - **PA1, the reserver (proof of the record):**
         - `VoyageFake "Succeed"` → `script n=1`, then NextJoinFacts Q1 → `set`, then the Toast log arm, then Rejoin with P0 → `started`.
         - Within 5 s:
           - the Voyage read shows `handoff=Sailing busy=true voyages=1 fake=n=1 last=JoinParty:fake-rsv-1:code=ok:attempts=1:result=Succeed` and ends with `partyCalls=1 party=ready,1,false`;
           - the UI read shows `curtain=true`;
           - `Registry "peek:fake-rsv-1"` → `members=0 claims=3 free=1 code=set` (the reserver plus two pre-claims);
           - `Registry "member:<UserId>"` → `psid=fake-rsv-1 fresh=true`;
           - the console shows these lines (Reserve and Handoff may come in either order): `[HF-M5] Party u=<UserId> ok=true here=2 playing=0 harbor=- rank=0`, `[HF-M5] Join u=<UserId> load=Loaded wait=<n> route=ReserveParty/Party`, `[HF-M5] Reserve u=<UserId> ok=true`, `[HF-M5] Handoff u=<UserId> ok=true result=saved`, `[HF-M5] Claim u=<UserId> ok=true` and `[HF-M5] Teleport u=<UserId> kind=Reserved attempt=1`.
         - Then `VoyageFake "end"` → `ended`. After 2 s:
           - `peek:fake-rsv-1` → `absent`, and `member:<UserId>` → `absent`: nothing landed, so the record withdrew its harbor;
           - the read shows `handoff= busy=false` and ends `party=failed,0,false`;
           - the Toast read contains `34`, and DataState is Ready.
       - **PA2, a member's failure keeps a harbor others reached:**
         - `VoyageFake "FailInit:GameFull"` → `script n=1`, then NextJoinFacts Q2 → `set`, then the Toast log arm, then `Invoke("Rejoin", "<name>")` → `started`.
         - Within 6 s:
           - the read shows `handoff= busy=false voyages=1 fake=n=2 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameFull` and ends `party=ready,0,true`;
           - the Toast read contains `34`, and DataState is Ready;
           - the console shows `Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=2`, `route=JoinHarbor/PartyHarbor`, `Reserve u=9000000013 ok=true`, `Claim u=<UserId> ok=true`, `Teleport u=<UserId> kind=Reserved attempt=1`, `InitFailed u=<UserId> result=GameFull decision=final` and `Unfreeze u=<UserId> why=GameFull`.
         - After 2 s more:
           - `peek:fake-rsv-2` → `members=0 claims=1 free=3 code=set` (this player's claim was given back);
           - `member:9000000013` → `psid=fake-rsv-2 fresh=true`.
       - **PA3, over the cap (graduated):**
         - NextJoinFacts Q3 → `set`, then the Toast log arm, then Rejoin with G → `started`.
         - After 6 s:
           - the Toast read contains `36`;
           - the read shows `handoff= busy=false voyages=0 fake=n=2` and ends `party=ready,0,true`;
           - `peek:fake-rsv-3` → `members=0 claims=4 free=0 code=set`;
           - the console shows `Reserve u=9000000014 ok=true`, `Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=5` and `route=Stay/PartyFull`;
           - DataState is Ready.
       - **PA4, a party member's harbor elsewhere:**
         - `VoyageFake "FailInit:GameFull"` → `script n=1`, then NextJoinFacts Q4 → `set`, then the Toast log arm, then Rejoin with P0 → `started`.
         - Within 6 s:
           - the read shows `fake=n=3 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull`, `handoff=` and `partyCalls=2`;
           - the Toast read contains `33`, and DataState is Ready;
           - the console shows `Party u=<UserId> ok=true here=0 playing=0 harbor=away rank=0`, `route=JoinHarbor/PartyHarbor` and `Claim u=<UserId> ok=true`.
         - After 2 s: `peek:fake-psid-1` → `members=2 claims=0 free=2 code=set`.
       - **PA4b, that harbor is full (not graduated):**
         - `VoyageFake "FailInit:GameFull"` → `script n=1`, then NextJoinFacts Q4b → `set`, then the Toast log arm, then `Invoke("Rejoin", "<name>")` → `started`.
         - After 6 s:
           - the Toast read contains `36`, then `34`;
           - the read shows `fake=n=4 last=ReserveSolo:fake-rsv-4:code=ok:attempts=1:result=FailInit:GameFull`, `handoff=` and `partyCalls=3`;
           - the console shows `Party u=<UserId> ok=true here=0 playing=0 harbor=away rank=0`, `route=ReserveSolo/PartyFull` and `Reserve u=<UserId> ok=true`;
           - DataState is Ready.
       - **PA4c, a non-friend's harbor never opens:**
         - `VoyageFake "FailInit:GameFull"` → `script n=1`, then NextJoinFacts Q4c → `set`, then the Toast log arm, then `Invoke("Rejoin", "<name>")` → `started`.
         - Within 6 s:
           - the read shows `fake=n=5 last=JoinParty:fake-rsv-5:code=ok:attempts=1:result=FailInit:GameFull` and `partyCalls=4`, and ends `party=failed,0,false`;
           - the console shows `Party u=<UserId> ok=true here=0 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`;
           - the Toast read contains `34`, and DataState is Ready.
         - After 2 s: `peek:fake-rsv-5` → `absent`.
       - **PA5, fail closed, then a leave after a send:**
         - `VoyageFake "Succeed"` → `script n=1`, then NextJoinFacts Q5 → `set`, then `Invoke("Rejoin", "<name>")` → `started`. Note the clock: PA5b must finish within 60 s of this Rejoin.
         - Within 5 s:
           - the read shows `handoff=Sailing busy=true voyages=1 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed` and ends `partyCalls=5 party=ready,1,false`;
           - the console shows `Party u=<UserId> ok=false here=0 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`.
         - Then Rejoin with G → `started`. Within 5 s:
           - the read shows `handoff= busy=false voyages=0` and ends `party=-`;
           - the console shows `route=Stay/Graduated`, with no `Unfreeze` line for this voyage;
           - `peek:fake-rsv-6` → `members=0 claims=1 free=3 code=set`, and `member:<UserId>` → `psid=fake-rsv-6 fresh=true` (a leave after a send never withdraws).
       - **PA5b, no loop back into a record the player sailed from** (at once after PA5):
         - NextJoinFacts Q5b → `set` (the same party id as Q5), then Rejoin with G → `started`.
         - Within 5 s:
           - the console shows `Party u=<UserId> ok=- here=0 playing=0 harbor=- rank=0` and `route=Stay/Graduated`;
           - the read shows `handoff= busy=false voyages=0 fake=n=6 partyCalls=5` and ends `party=ready,0,true`. This proves PA5's record still existed and was skipped for this player.
         - A read ending `party=-` means more than 60 s had passed since PA5's first Rejoin. The drill proved nothing: run PA5 and PA5b again with fresh party ids. `harbor=local` together with `route=JoinHarbor/PartyHarbor` is a HIGH (the loop).
       - **PA6, PartyHere:** NextJoinFacts Q6 → `set`, then Rejoin with P0. Within 5 s:
         - the console shows `Party u=<UserId> ok=- here=0 playing=1 harbor=- rank=0` and `route=Stay/PartyHere`;
         - the read shows `fake=n=6 handoff= busy=false partyCalls=5`;
         - DataState is Ready.
       - **PA7, an all-graduated party stays:** NextJoinFacts Q7 → `set`, then Rejoin with G. Within 5 s:
         - the console shows `Party u=<UserId> ok=- here=1 playing=0 harbor=- rank=0` and `route=Stay/Graduated`;
         - the read shows `fake=n=6 partyCalls=5`.
       - **PA8, a refused party berth** (within 60 s of the race, while the racer's claim lives):
         - `Registry "race:fake-rsv-7"` → `won=1 lost=1`, then NextJoinFacts Q8 → `set`, then the Toast log arm, then `Invoke("Rejoin", "<name>")` → `started` (the profile is still G).
         - Within 6 s:
           - the console shows `[HF-M5] Reserve u=9000000020 ok=true`, `[HF-M5] Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=2`, `route=JoinHarbor/PartyHarbor`, `[HF-M5] Handoff u=<UserId> ok=true result=saved`, `[HF-M5] Claim u=<UserId> ok=false` and `[HF-M5] Unfreeze u=<UserId> why=Claim`, with no Teleport line;
           - the read shows `handoff= busy=false voyages=1 fake=n=6` and `refused=Claim`, and ends `partyCalls=5 party=ready,0,true`;
           - the Toast read contains `36`;
           - `peek:fake-rsv-7` → `members=3 claims=2 free=0 code=set`;
           - DataState is Ready.
       - **PA9, a Timeout after a send counts as landed:**
         - `VoyageFake "Succeed"` → `script n=1`, then NextJoinFacts Q9 → `set`, then Rejoin with P0 → `started`. Note t0 = os.clock() on the Server.
         - Within 5 s:
           - the read shows `handoff=Sailing busy=true fake=n=7 last=JoinParty:fake-rsv-8:code=ok:attempts=1:result=Succeed` and ends `partyCalls=6 party=ready,1,false`;
           - the console shows `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`.
         - Run the Toast log arm. Wait until os.clock() − t0 ≥ 47, in Server waits of at most 10 s each.
         - Then, in one Server chunk that returns the three DevHooks reads (Voyage, `peek:fake-rsv-8`, `member:<UserId>`) and lands before os.clock() − t0 = 58:
           - the console shows `[HF-M5] Unfreeze u=<UserId> why=Timeout`;
           - the read shows `handoff= busy=false refused=Timeout` and ends `party=ready,0,true`;
           - `peek:fake-rsv-8` → `members=0 claims=1 free=3 code=set` (9000000021's pre-claim; this player's claim was given back);
           - `member:<UserId>` → `psid=fake-rsv-8 fresh=true` (no forget, no withdraw);
           - the Toast read contains `34`.
       - **PA10, an unlisted party harbor still sails:**
         - `VoyageFake "Succeed"` → `script n=1`, then `Registry "bucket:0"` → `bucket=0`, then NextJoinFacts Q10 → `set`, then Rejoin with P0 → `started`.
         - Within 5 s:
           - the console shows `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0`, `route=ReserveParty/Party`, `[HF-M5] Reserve u=<UserId> ok=true`, `[HF-M5] Registry op=announce err=bucket empty`, `[HF-M5] Handoff u=<UserId> ok=true result=saved` and `[HF-M5] Teleport u=<UserId> kind=Reserved attempt=1`, and no Claim line for this hand. Other `Registry op=member` lines from the join's friend hint may appear, and they are expected;
           - the read shows `handoff=Sailing busy=true fake=n=8 last=JoinParty:fake-rsv-9:code=bad:attempts=1:result=Succeed` and ends `partyCalls=7 party=ready,1,false`. `code=bad` is expected: no s_ was written, so the fake cannot match the code;
           - `peek:fake-rsv-9` → `absent`.
         - Then `Registry "bucket:reset"` → `bucket=<n>`, then `VoyageFake "end"` → `ended`. DataState is Ready.
       - **PA11, a follow beats the party's new harbor:**
         - Note the read's friendCalls as <f>. NextJoinFacts Q11 → `set`, then Rejoin with P0 → `started`.
         - Within 6 s:
           - the console shows `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0` and `route=Stay/FollowFriend`;
           - the read shows `handoff= busy=false fake=n=8 friendCalls=<f+1>` and ends `partyCalls=8 party=-`;
           - DataState is Ready.
       - **PA12:** `get_console_output` has no line containing `FAKE-` (no code) and no error. Stop; confirm Edit; clear the attributes.
     - **Session R** (cycle 15's R1-R6, as written; the follow and solo rows now run through decideJoin). The expected reads are unchanged, and the Voyage read's new tail reads `partyCalls=0 party=-`.
     - **Session V-regression** (cycle 15's session V setup: G, F, `DevHarborId = "fake-psid-9"`): run V4 and V9-V14 as written. They cover the attempt, finish and runVoyage edits on board voyages, with fake n going 0 → 10 as written. V5-V8 do not run, because PlayerData is byte-identical.
     - **Severity of a miss:** HIGH for the luau-scripter.
  5. **ui-designer:** does not run. No ScreenGui or GuiObject changes, and the new toast row fits the cycle-15 Toast arithmetic. Then the Game Master mirrors again and runs mirror-gate.
     - Expect 45 scripts and PASS.
     - No file has changed since step 2 other than the fixes that the step-3 reviewer loop and the step-4 sessions accepted, each re-reviewed to PASS.
     - Save gamemaster/reports/cycle-016/gate.json.
  6. **roblox-playtester**, with the Tags table and these expectations:
     - **Test 1:** 45 scripts; the 6 changed ones keep `--!strict` and substance.
     - **Test 2:** MatchmakingRules is pure; no new TODO, `wait(` or `spawn(`.
     - **Test 3:** 11 remotes, unchanged.
     - **Test 4:** 306 parts; WorldTemplates.VoyageBoard has 2 parts; 1 SpawnLocation.
     - **Test 5:** UI unchanged; CrewGui, VoyageCurtain and VoyageBeacon are Enabled false.
     - **Test 6:** Balance and Content match X2; `Server.OpenSeaEnabled == false`.
     - **Test 7:** 306 parts; the kid-safety greps are unchanged.
     - **Test 8:** the lit boot is clean, as in cycle 15.
  7. **computer-player**, two calls, each after the render gate:
     - a. **Call H.** Cycle 14's unseeded M1 + Fight regression, with `DevVoyagesDark = true` set in Edit.
       - Before step 1, it runs the UI read (`live=false board=0 prompt=nil crew=false curtain=false beacon=false`) and the Voyage read, which contains `friendCalls=0` and ends `partyCalls=0 party=-`.
       - The quality gate needs `Level completed: yes`, with `CourseComplete == true` and `ShipsSunk >= 1`, and `recoveries=0` on every gate steer.
       - Clear DevVoyagesDark afterwards.
     - b. **Call P,** "Party routing walkthrough (M5b2, cycle 16)", verbatim. Pass it Q2 and Q3, the Toast log arm, the Toast read and the VoyageUI read (the Client chunk headed "VoyageUI read" in "Voyages and friends walkthrough (M5b, cycle 15)"), all verbatim.
       - The Game Master first sets `DevServerMode = "OpenSea"`, `DevRouteOnJoin = true`, `DevFriendsJson = F` and `DevSeedJson = G` in Edit.
       - It clears them after `PLAY SESSION STOPPED: yes` and a `get_studio_state` of Edit.
       - The quality gate needs `Level completed: yes`, with its proof read.
     - Treasure, Charts, Open Sea and call V do not run: no cargo, bank, chart, world or UI rule changed. The V-regression covers the board-voyage runner.
  8. **Game Master:**
     - **Pre-flight additions:**
       - run scripts/Uninstall.luau and verify that AgentHelpers is gone;
       - re-run D0 and expect the step-0a line;
       - mirror-gate PASS with no S0-S3;
       - the grep finds `OpenSeaEnabled = false` in Balance.
     - **Stage.** The current stage is v185. roblox-publisher's STAGE BLOCKED (Path B) and its WAITING ON AIDEN entry carry the one new publish for cycle 16.
     - **After STAGED:** `node T-Interactive/pipeline/foreman.mjs schema-snapshot --stage-version <n> --staged-commit <the cycle-16 mirror commit>` should print unchanged (v2 36631f4f719c5d56). Say so.
     - **Buglist:** no change. M5b2 folds in no bug, and #46-#59 stay open with their owners.
     - **next_planned:**
       - drop the "M5b2 Party routing (before M5g; …)" row whole;
       - in the "Doc sync (architect, …)" row, drop the clause "the [HF-M5] Teleport line prints TeleportPort kinds (Public/Reserved), so the M5g live script's L3/L4 must expect kind=Reserved, not ReserveSolo/JoinHarbor;" (done in cycle 16);
       - the M5g row stays as written ("after M5b2 is staged").
     - **decisions.md:**
       - Party routing (M5b2): a party is routed together. Members still joining go into one harbor when one is not graduated; otherwise they stay with a member who already plays. The party's same-server rows (record, PartyHere) come after the final reasons and before the follow rows. Its away and new-harbor rows come after the follow rows, so an explicit follow wins.
       - The party's teleport is per-member sends that share one reserved code. There is no group TeleportAsync, and TeleportPort is unchanged.
       - One server-local record per party owns the reservation and the announce (with pre-claims). Its harbor is withdrawn only when no hand is open and none can have landed. A leave never withdraws. An unlisted party harbor sails unclaimed, as ReserveSolo does.
       - A member who sailed from a record is never routed back into it (no loop).
       - A member past the berths keeps M5b's default (graduated: Stay; otherwise its own harbor), with one toast. Places go by arrival order.
       - The away-harbor pull is for players who are not graduated (no loop). It needs a verified friend, and Aiden's friend-visit answer (#34) governs it too. Members starting in one server share their party's own harbor; the platform party is the consent.
       - The first decider leads. There is no gather window, only a bounded poll inside JoinFactsSeconds for members still loading. A peer not loaded at the decision is not counted, and decides on its own arrival.
       - FriendsPort is the only SocialService/PartyId/GetPartyAsync file, comments included. It never reads ReservedServerAccessCode. Party answers are cached 5 s and fail closed.
       - The cross-server party race is accepted as LOW, with no p_ key and no party id stored.
       - attempt re-checks isClosing before every send.
       - `[HF-M5] Party` is the one new evidence format.
       - Rejected, with reasons from gamemaster/reports/cycle-016/roblox-architect.md (DECISION SUMMARY):
         - a group TeleportAsync;
         - a PartyGatherSeconds window and a pure partyStep coordinator;
         - claimGroup;
         - a p_<partyId> key;
         - ungraduated-first filling;
         - "everyone stays" for parties larger than the cap;
         - a FullToastDelaySeconds row;
         - a Group line;
         - label= and group= on the Teleport line;
         - a TeleportPort single-player assert;
         - a PartyId re-read before each send;
         - a separate PartyHarbor module;
         - the Party Simulator.
     - **waiting_on_aiden** (never remove an entry):
       - annotate #35's note: "(Game Master note, cycle 16: aligned. L3, L4 and L11 now expect kind=Reserved and L6 kind=Public; L9 (party) is written as 9a/9b and L9b-L9d, and needs the two accounts in one Roblox Party.)";
       - annotate #34: "(cycle 16: the answer also governs a party member's join into an existing harbor elsewhere; party members who start in the same server share their party's own new harbor.)";
       - merge roblox-publisher's WAITING ON AIDEN (the cycle-16 Path B publish).
     - **ROLLBACK line:** "git revert --no-edit d66d2b0..<last cycle-16 commit>. This reverts every cycle-16 commit after d66d2b0. d66d2b0 stays: it holds the cycle-15 STAGED v185 record and cycle 16 step 1. In Studio (Edit), re-sync the 6 changed scripts (Balance, Content, MatchmakingRules, HarborRegistry, FriendsPort, MatchmakingService) from the reverted mirror. No instance was created or destroyed. There is no data step: no schema or saved-field change, Content gained one row only, and no live MemoryStore key or SocialService call ever happened, because the switch stayed off. If Aiden has answered or annotated any waiting_on_aiden entry since d66d2b0, restore his state.json entries after the revert; a rollback never removes one. Restoring v185 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
>>>>>>> REPLACE

### P24 — Build Order: M5b2 summary line
<<<<<<< FIND
  - **M5b2** Party routing (dark on live servers): ReserveParty, GetPartyAsync party harbors, per-member handoffs.
=======
  - **M5b2** Party routing (cycle 16, dark on live servers): the party rows; one record per party (reserve, and announce with pre-claims); per-member JoinParty hands on one reserved code; and party harbors elsewhere for players who are not graduated (above).
>>>>>>> REPLACE

### P25 — Part Budget: M5b2 slice
<<<<<<< FIND
**M5b slice (cycle 15):**
=======
**M5b2 slice (cycle 16):**
- **Workspace in Edit:** 306 BaseParts, unchanged.
- **ServerStorage:** unchanged (WorldTemplates.VoyageBoard, 2 parts).
- **Runtime:** unchanged. A party lands in a harbor that already holds four berths. The record and the pre-claims are server memory and registry keys, not parts.
- The 2,800 total holds, with the reserve at 208.

**M5b slice (cycle 15):**
>>>>>>> REPLACE

### P26 — PLAY-TEST WALKTHROUGH: cycle 16 quality-gate order
<<<<<<< FIND
**Cycle 15 (M5b Harbors and friends).** The quality gate runs in the order that Build Order "M5b Harbors and friends (cycle 15)" gives:
=======
**Cycle 16 (M5b2 Party routing).** The quality gate runs in the order that Build Order "M5b2 Party routing (cycle 16)" gives:
- the Game Master's D0, V1, V2 and X1-X3 (Edit);
- session D (with D4), session PA (PA0-PA12), session R and the V-regression (V4, V9-V14);
- computer-player call H, the unseeded M1 + Fight regression with `DevVoyagesDark = true` (`partyCalls=0`);
- computer-player call P, "Party routing walkthrough (M5b2, cycle 16)", at the end of this section;
- mirror-gate PASS, with PlayerSchema, PlayerData, Main and TeleportPort byte-identical.

Only "The M5g live script", L9, proves the multi-member landing, the real Party API and the real stagger.

**Cycle 15 (M5b Harbors and friends).** The quality gate runs in the order that Build Order "M5b Harbors and friends (cycle 15)" gives:
>>>>>>> REPLACE

### P27 — Party routing walkthrough (call P)
<<<<<<< FIND
### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
=======
### Party routing walkthrough (M5b2, cycle 16)
**Goal:** you are a graduated kid on a lit Studio open-sea server, and your party went ahead. You:
1. find the party's harbor full, and keep playing here with one toast;
2. then join the party's harbor when it has a berth.

**Proof** (Server). Within 5 s of step 4's Rejoin returning `started`, both of these hold:
- `Players.<name>` has the attribute `Handoff == "Sailing"` (written by PlayerData.beginHandoff);
- the Voyage read contains `handoff=Sailing busy=true voyages=1 fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed` and ends with `party=ready,1,true`. This is MatchmakingService's JoinParty hand on the record's code, through TeleportPort's fake.

**Setup** (Game Master, before the call):
- the helpers are installed;
- in Edit: `DevServerMode = "OpenSea"`, `DevRouteOnJoin = true`, `DevFriendsJson = F` and `DevSeedJson = G` (Build Order M5b Terms, with `<today>` computed in the same call);
- no DevVoyagesDark, DevHarborId or DevTeleportScript;
- the render gate has passed;
- the round budget is 20, and the wall clock is 20 min.
- The computer-player starts and stops this session. It makes these calls:
  - Server DevHooks calls: the Voyage read, NextJoinFacts and Rejoin. Rejoin is the join transport, because Studio has no second player;
  - Client chunks: the Toast log arm, the Toast read and the VoyageUI read.
- It is given Q2 and Q3, the Toast log arm and the Toast read (Build Order "M5b2", Terms), and the VoyageUI read (the "Voyages and friends walkthrough (M5b, cycle 15)" chunk), all verbatim. The steps call the VoyageUI read "the UI read".

**Controls:**
- character_navigation on the pier deck;
- no key or button. Everything else happens at join.

**Hazards per zone:**
- `Workspace.Map.HarborCove` and `Workspace.Map.Shore`: open water lies east of the pier deck (x > 12) below z 244. Stay on the deck.
- The curtain covers the screen in step 4. That is expected, not a freeze.

**Steps:**
1. Spawn at `Workspace.Map.HarborCove.HarborSpawn`. Six seconds after join:
   - the Voyage read shows `live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0` and `fake=n=0`, and ends `partyCalls=0 party=-`;
   - `get_console_output` shows `[HF-M5] Join u=<UserId> load=Loaded wait=<n> route=Stay/Graduated`.
2. Run the Toast log arm (Client) → `toasts armed, run <n>`. Then run `ServerStorage.DevHooks:Invoke("NextJoinFacts", "<name>", Q3)` → `set`, then `Invoke("Rejoin", "<name>")` → `started`. After 6 s:
   - the Toast read contains `36`;
   - the Voyage read contains `handoff= busy=false voyages=0 fake=n=0` and ends `party=ready,0,true`;
   - `DataState == "Ready"`;
   - the console shows `[HF-M5] Reserve u=9000000014 ok=true`, `[HF-M5] Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=5` and `[HF-M5] Join u=<UserId> load=Loaded wait=<n> route=Stay/PartyFull`.
3. character_navigation to (0, 7.5, 246), the pier foot. Arrive within 2 studs. The `Handoff` attribute is nil, and the UI read shows `curtain=false`.
4. Run `Invoke("NextJoinFacts", "<name>", Q2)` → `set`, then `Invoke("Rejoin", "<name>")` → `started`.
   - Within 2 s: `Handoff == "Sailing"`, and the UI read shows `curtain=true`.
   - Within 5 s: the proof read.
   - The console shows `[HF-M5] Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=2`, `[HF-M5] Join u=<UserId> load=Loaded wait=<n> route=JoinHarbor/PartyHarbor`, `[HF-M5] Reserve u=9000000013 ok=true`, `[HF-M5] Handoff u=<UserId> ok=true result=saved`, `[HF-M5] Claim u=<UserId> ok=true` and `[HF-M5] Teleport u=<UserId> kind=Reserved attempt=1`.
5. Stop play at once (`start_stop_play`, `is_start: false`) and confirm Edit. The fake "Succeed" leaves the session frozen, so this is always the last step.

**Abort if** the build is broken, not the player:
- step 1 shows `live=false`, or a route other than Stay/Graduated: a setup error; report it to the Game Master;
- at step 2, the Toast read has no `36` and the console has no Party line (a Toast read of "" while the console shows `route=Stay/PartyFull` is a test-environment note, not an abort);
- no `Sailing` within 10 s at step 4;
- any `[HF-M5]` line contains `FAKE-` (a code).

### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
>>>>>>> REPLACE

### P28 — Live script Evidence: kind= rule, party note
<<<<<<< FIND
  - Account A (Aiden, the place owner) reads F9 > Log > Server. Only the owner sees server output. Every step names the `[HF-M5]` lines to screenshot, in the formats of Script Modifications, "Cycle 15". No line ever shows an access code.
=======
  - Account A (Aiden, the place owner) reads F9 > Log > Server. Only the owner sees server output. Every step names the `[HF-M5]` lines to screenshot, in the formats of Script Modifications, "Cycle 15" and "Cycle 16". No line ever shows an access code.
  - `kind=` on a Teleport line is the teleport type: Reserved or Public. Which voyage it was is read from the Join line's route=, the Reserve line (a new harbor) or the Claim line (a join into a listed harbor).
  - Until L9, A and B are not in a Roblox Party, because a party changes the join route (L9).
>>>>>>> REPLACE

### P29 — L3 kind=Reserved
<<<<<<< FIND
  - A's F9: `[HF-M5] Handoff u=<B> ok=true result=saved`, `[HF-M5] Reserve u=<B> ok=true`, `[HF-M5] Teleport u=<B> kind=ReserveSolo attempt=1`.
=======
  - A's F9: `[HF-M5] Handoff u=<B> ok=true result=saved`, `[HF-M5] Reserve u=<B> ok=true`, `[HF-M5] Teleport u=<B> kind=Reserved attempt=1`. The Reserve line shows that this voyage reserved a new harbor.
>>>>>>> REPLACE

### P30 — L4 kind=Reserved
<<<<<<< FIND
  - A's F9, before leaving: `[HF-M5] Handoff u=<A> ok=true result=saved`, `[HF-M5] Claim u=<A> ok=true`, `[HF-M5] Teleport u=<A> kind=JoinHarbor attempt=1`.
=======
  - A's F9, before leaving: `[HF-M5] Handoff u=<A> ok=true result=saved`, `[HF-M5] Claim u=<A> ok=true`, `[HF-M5] Teleport u=<A> kind=Reserved attempt=1`. The Claim line shows a join into B's harbor.
>>>>>>> REPLACE

### P31 — L6 kind=Public
<<<<<<< FIND
  - A lands on a public server with DoubloonLabel still at D. A's F9: `[HF-M5] Join u=<A> … route=Stay/Graduated`.
=======
  - A's F9 in the harbor, before leaving: `[HF-M5] Handoff u=<A> ok=true result=saved` and `[HF-M5] Teleport u=<A> kind=Public attempt=1`.
  - A lands on a public server with DoubloonLabel still at D. A's F9 there: `[HF-M5] Join u=<A> … route=Stay/Graduated`.
>>>>>>> REPLACE

### P32 — L9 written (9a/9b, L9b-L9d)
<<<<<<< FIND
- **L9 Party** (M5b2 writes it): A and B party up in the Roblox app, with B ungraduated, then join from the place page. Both land in the same harbor.
=======
- **L9 Party** (cycle 16). A is graduated; B is new or ungraduated. Both start outside the game. Roblox Party is not available on console or VR.
  - **Setup.** In the Roblox app, A invites B to a Party, and B accepts. A plays the place from its page, and B joins with the party. If the app offers no Party to these accounts, record its message: L9 is then "not run", not a FAIL.
  - **The rule:** a party is routed together. Either branch is a PASS when both accounts end in one server:
    - **9a, together into a harbor** (B was still joining when the first decision ran):
      - Both screens show the blue curtain within 10 s of spawning, then one harbor holding both ships and no other player.
      - A's F9 there shows all of these, and no "took over a held lock" line:
        - `[HF-M5] Boot mode=Harbor reason=Reserved live=true harbor=yes`;
        - `[HF-M5] Harbor listed=true`;
        - `[HF-M5] Join u=<A> load=Loaded wait=<10 or less> route=Stay/Harbor`;
        - `[HF-M5] Join u=<B> load=<New|Loaded> wait=<10 or less> route=Stay/Harbor`.
      - A's DoubloonLabel is unchanged.
      - Optional, if A's F9 was open on the public server before the curtain:
        - exactly one `[HF-M5] Reserve u=<A or B> ok=true`;
        - the first decider's `[HF-M5] Party u=<X> ok=<true|-> here=<0|1> playing=0 harbor=- rank=0`, with `route=ReserveParty/Party`;
        - the other's `[HF-M5] Party u=<Y> ok=- here=0 playing=0 harbor=local rank=2`, with `route=JoinHarbor/PartyHarbor`;
        - for each account: `Handoff … ok=true result=saved`, `Claim … ok=true` and `Teleport … kind=Reserved attempt=1`.
    - **9b, together on the open sea** (A was already playing when B's join decided):
      - There is no curtain, and B's avatar appears in A's server.
      - A's F9 shows `[HF-M5] Party u=<B> ok=- here=0 playing=1 harbor=- rank=0`, then `[HF-M5] Join u=<B> … route=Stay/PartyHere`.
  - **FAIL:**
    - A and B end in two servers: two harbors, or one harbor and the open sea;
    - a second `Reserve` line on that public server;
    - `route=ReserveSolo/Ungraduated` for B: the party facts were missing (record the Party line's ok=).
  - **Record:** which branch ran; the seconds between the two Join lines (the arrival stagger); and whether the two accounts ever landed on two public servers at once (the cross-server race, Risk Areas).
- **L9b A party member already in a harbor.**
  - After 9a, B leaves the game and A stays in the harbor. The party is kept.
  - B launches the place again. Record which button B used: Play on the place page, or the Party's Join.
  - PASS: B's screen shows the curtain within 10 s, then A's harbor with A's ship. A's F9 there: `[HF-M5] Join u=<B> load=Loaded wait=<10 or less> route=Stay/Harbor`.
  - This read cannot tell PartyHarbor from FollowHarbor, because a Party join may set FollowUserId. The PartyHarbor row is proven by session PA's PA4 and X1 rows 20-22.
  - If the app instead shows a message about joining A, record it.
- **L9c A graduated member sails out and stays out.**
  - In the party harbor, A taps "🌊 Open sea" twice. A lands on a public server and stays there.
  - A's F9 there: `[HF-M5] Party u=<A> ok=- here=0 playing=0 harbor=- rank=0` and `[HF-M5] Join u=<A> … route=Stay/Graduated`, with no Teleport line after them. A party row never sails a graduated player back (in Studio: PA5b and X1 row 23).
- **L9d Over the cap.** This needs five accounts in one party. Without them, record "proven in Studio (session PA's PA3 and PA4b; X1 rows 13, 14 and 22)".
>>>>>>> REPLACE

### P33 — L11 kind=Reserved
<<<<<<< FIND
  - If B landed on A's server, A's F9 shows `[HF-M5] Join u=<B> … route=ReserveSolo/Ungraduated`, `[HF-M5] Reserve u=<B> ok=true` and `[HF-M5] Teleport u=<B> kind=ReserveSolo attempt=1`. Otherwise record "server not observed; on-screen proof only".
=======
  - If B landed on A's server, A's F9 shows `[HF-M5] Join u=<B> … route=ReserveSolo/Ungraduated`, `[HF-M5] Reserve u=<B> ok=true` and `[HF-M5] Teleport u=<B> kind=Reserved attempt=1`. Otherwise record "server not observed; on-screen proof only". A and B are not in a party here: after L9, leave the party in the app first.
>>>>>>> REPLACE

### P34 — L13 switch-off parity: no Party line
<<<<<<< FIND
- **L13 Switch-off parity** (the next build, with `OpenSeaEnabled = false`): no VoyageBoard on the beach, no `[HF-M5]` line in F9, and no friends panel.
=======
- **L13 Switch-off parity** (the next build, with `OpenSeaEnabled = false`): no VoyageBoard on the beach, no `[HF-M5]` line in F9 (no `Party` line either, even for two accounts in a Roblox Party), and no friends panel.
>>>>>>> REPLACE

### P35 — Risk Areas: cycle 16 entries
<<<<<<< FIND
## Risk Areas
- **HIGH [cycle 15]: a dark live server doing anything new.**
=======
## Risk Areas
- **HIGH [cycle 16]: party routing doing anything on a dark live server.**
  - Mitigations:
    - every party path runs after onJoin's unchanged `_live` return;
    - FriendsPort's three party functions return before any PartyId read or engine call;
    - SocialService is resolved only at first live, non-Studio use;
    - there is no PartyId signal, and no new remote, attribute or UI.
  - Proof: session D's D4 (`partyCalls=0 party=-`, no `[HF-M5]` line), call H, the reviewer's greps (comments included), and L13.
- **HIGH [cycle 16]: one party member's failure or leave unlisting a harbor the others reached, or a dupe in the group.**
  - Mitigations:
    - per-member hands, each with cycle 15's lock-keeping handoff;
    - the record owns the reservation, and withdraws only when no hand is open and none can have landed;
    - a leave never withdraws, and an unlisted harbor still sails;
    - the hasAny re-check runs before every send;
    - no PlayerData.update call on the party path.
  - Proof: session PA's PA1 (withdraw with nothing landed), PA2 (a member's final failure keeps the harbor), PA5 (a leave after a send keeps it), PA8 (a refused party berth), PA9 (a Timeout after a send keeps it) and PA10 (an unlisted harbor sails); and the reviewer's case walk.
- **MEDIUM [cycle 16]: a voyage or rejoin loop through the party rows.**
  - Mitigations:
    - party rows come after the final reasons, so every reserved and VIP server Stays;
    - a party member's harbor elsewhere pulls only a player who is not graduated, and such a player reaches a public server only by launching;
    - a member who sailed from a record is never routed back into it (the departed set);
    - only members still joining are grouped.
  - Proof: X1 rows 23 and 30-34; PA5b; L9c.
- **MEDIUM [cycle 16]: the real party paths cannot run in Studio.**
  - These are: Player.PartyId; GetPartyAsync's shape and latency; whether a member still loading is listed; the arrival stagger; and two members on one reserved code landing in one instance.
  - Also not reachable in Studio: a failed party reserve, two real hands in one record, forget while another hand is open, attempt's isClosing branch, and the members-here branches of localPartyFacts and its loading poll. The reviewer's case walk covers them.
  - Mitigations: the fakes cover every decision; the row filter is pure (X3); and the real adapters are one property read and one call. M5g's L9 (9a/9b, L9b-L9d) is the gate.
- **LOW [cycle 16]: two public servers reserving for one party at the same moment** (the cross-server race). The platform puts a party in one server, so the window is narrow. It is accepted, with no party key stored. L9 records any split, and a split is a FAIL that reopens the design.
- **LOW [cycle 16]: a party peer whose load failed looks ungraduated.** A failed load resolves on defaults (PlayerData stays byte-identical). So a graduated decider can be sent into a harbor while that peer stays behind with NotSaving. It is rare (a store failure at join), and the decider can sail out from the board.
- **LOW [cycle 16]: a peer still loading when an ungraduated member reserves has no pre-claim.** It joins the record by row 6 with its own claim when it decides, so an outsider's claim could take its berth first. It then keeps its own route, with the PartyHarborFull toast.
- **LOW [cycle 16]: parties of 5-6.** Members past the 4 berths, in arrival order, keep their own route: a graduated one stays on the open sea, and any other gets a harbor of its own, with the PartyHarborFull toast. For an ungraduated member, that toast sits under its own voyage's curtain.
- **LOW [cycle 16]: a member whose own teleport finally fails stays alone on the public server** (VoyageFailed). Each retry reuses the same code. M5g's L10 note watches for it.
- **LOW [cycle 16]: only the reserver's u_ lists the party harbor for friends' panels until its first refresh** (within `Harbors.RefreshSeconds`). The other members are listed at that refresh.
- **LOW [cycle 16]: one PrivateServerId on several instances** (console players with cross-play off). The registry assumes one instance per psid. Party is not available on console, so the party path is unaffected.
- **HIGH [cycle 15]: a dark live server doing anything new.**
>>>>>>> REPLACE

### P36 — Risk Areas: retire the cycle-15 party LOW
<<<<<<< FIND
- **LOW [cycle 15]: party members are routed one by one until M5b2.** This is reachable only with the switch on, and M5g requires M5b2.
=======
- **[cycle 15, retired in cycle 16]: party members routed one by one until M5b2.** Cycle 16's party rows, the record and the per-member hands replace it. The remaining party risks are the cycle-16 entries above.
>>>>>>> REPLACE

### P37 — Mobile Checklist and WAITING ON AIDEN: cycle 16
<<<<<<< FIND
  - Workspace holds 306 parts in Edit, and 1,367 at the lit four-berth harbor peak (+0 on a dark live server).

## WAITING ON AIDEN
Cycle 15 (M5b) raises one entry. It blocks nothing before M5g:
=======
  - Workspace holds 306 parts in Edit, and 1,367 at the lit four-berth harbor peak (+0 on a dark live server).

- [x] M5b2 (cycle 16):
  - No button or touch target is added. A party's move happens at join with no input, and the curtain is not interactive.
  - The one new toast is fixed text that fits the Scale Toast.
  - Workspace holds 306 parts in Edit, unchanged.

## WAITING ON AIDEN
Cycle 16 (M5b2) raises no entry:
- Nothing is sold, priced, random-for-money or tradeable, and nothing is spent.
- No universe or Studio menu action is needed.
- Staging uses the existing Path B flow. roblox-publisher raises the one publish for cycle 16 at step 8; v185 stays the current stage until then.

At step 8 the Game Master annotates two existing entries, and never removes one:
- #35 (the live script is aligned, and L9 is written);
- #34 (its answer also governs party visits to a harbor elsewhere).

Cycle 15 (M5b) raises one entry. It blocks nothing before M5g:
>>>>>>> REPLACE

### P38 — Sources: cycle 16
<<<<<<< FIND
- Cycle 15 (TYPE B re-check and M5b facts, 2026-09-30):
=======
- Cycle 16 (M5b2 Party facts, 2026-10-06):
  - [SocialService (Roblox docs)](https://create.roblox.com/docs/reference/engine/classes/SocialService) (survey read; GetPartyAsync's fields and order are confirmed in the survey's creator-docs copy, SocialService.yaml)
  - [Player.PartyId (creator-docs Player.yaml)](https://github.com/Roblox/creator-docs) (survey copy read)
  - [Party API is here (DevForum)](https://devforum.roblox.com/t/party-api-is-here-enable-connected-player-experiences-and-drive-deeper-engagement/3676068) (survey read)
  - [Studio Party Simulator beta (DevForum)](https://devforum.roblox.com/t/beta-studio-party-simulator-play-test-your-party-based-logic/4037049) (survey read)
  - [Party is here (DevForum)](https://devforum.roblox.com/t/party-is-here-unlock-a-new-level-of-engagement/3282068) (survey read)
  - [TeleportService (Roblox docs)](https://create.roblox.com/docs/reference/engine/classes/TeleportService) (survey read)
- Cycle 15 (TYPE B re-check and M5b facts, 2026-09-30):
>>>>>>> REPLACE

### P39 — Files read: cycle 16
<<<<<<< FIND
Files read (cycle 15):
=======
Files read (cycle 16):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md: the header, the Core Concept notes, changelog 15, the Service tree, Scripts Detail M5 (the route rows), Data Flow pushes, the Config M5 rows, Content Messages, the Player Data head, the UI Brief M5b head, Script Modifications "Cycle 15", Progression Arc, Build Order M5b (Terms, V1-V3, sessions D, V, R and B, and step 8), Part Budget, PLAY-TEST WALKTHROUGH (the cycle-15 order, the M5b walkthrough with its VoyageUI read, the M2 fight recorder, the M5g live script), Risk Areas, Mobile Checklist, WAITING ON AIDEN and Sources.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\src-mirror\: these files were read:
  - MatchmakingService (lines 1-660 and 860-1196);
  - MatchmakingRules (route, needsFollowFacts);
  - FriendsPort and TeleportPort, whole;
  - HarborRegistry (call, claimTransform, announce, withdraw, memberHarbor, resolveCode, claim, unclaim, devCodeFor, devPeek, devMember, devRace, dev);
  - Main (joinData's pcall around onJoin);
  - PlayerData (get, canWrite, isClosing);
  - Balance and Content (headers, Friends, Messages);
  - HudController (showToast, ToastSeconds).
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\state.json: last_action, stats.last_stage (v185 STAGED), next_planned (the M5b2 and Doc sync rows), and waiting_on_aiden #33-#36.

Files read (cycle 15):
>>>>>>> REPLACE

=== DECISION SUMMARY ===
**Scope.** M5b2 is built in this cycle as next_planned[0] describes, with no schema change. Nothing moves to a later slice. There are three adaptations, each with its reason:
1. **The group teleport is per-member sends that share one reserved code.** The as-built onFailed, attempt, watchdog and TeleportPort fake are all per player (MatchmakingService.luau:323-385, TeleportPort.luau:150-205).
2. **A member past the berths keeps M5b's own default** (graduated: Stay; otherwise ReserveSolo), with the toast. Platform parties hold up to 6, and "Stay" would leave a new player alone on an open-sea server.
3. **A party member's harbor elsewhere pulls only a player who is not graduated.** Otherwise a graduated player's board voyage to the open sea would be pulled straight back into the harbor, which is a loop.

**Live-safety proof.** How the reviewer proves each point:
- **No SocialService, TeleportService, MemoryStore or IsFriendsWith call while dark.** The onJoin guard is unchanged. Each FriendsPort party function returns `_live` as its first statement, SocialService is resolved only in `livePartyAway`, and the greps run with comments included. Session D's D4 and call H read `partyCalls=0 fake=n=0 units=0 friendCalls=0`.
- **route returns Stay while dark:** V1, and X1 row 33.
- **No new visible UI:** there is no UI diff, and session D shows no `[HF-M5]` line.
- **The PlayerData join, save and lock paths are unchanged:** PlayerData, PlayerSchema and Main are byte-identical (git diff empty).

**Player data.** PlayerSchema and the stored record do not change. The changelog walks every group case. PA1, PA2, PA5, PA5b, PA8, PA9 and PA10 prove the harbor-keeping, no-loop and unlisted rules. The party path makes no PlayerData.update call.

**Verifier findings, all checked against the files:**
- **1 and 11, the stage facts: accepted.** state.json stats.last_stage and #36 confirm v185 STAGED and #36 resolved. The fixes:
  - P2, P7, P8 and P21 say v185;
  - the "#36, if still open" annotation is gone;
  - P37 annotates two entries;
  - ROLLBACK starts after d66d2b0 and names v185 as the restore.
- **2, 14 and 21, grep words in comments: accepted.**
  - The Balance, RouteFacts and gatherPartyFacts comments no longer name SocialService, GetPartyAsync or PartyId.
  - Plain `PartyId` would also have hit MatchmakingRules's `isPartyId`, so that helper is renamed `isPartyText`.
  - The grep rule is now "comments included".
- **3, the UI read for call P: accepted.** The VoyageUI read is passed verbatim.
- **4, step and seed names collide: accepted.** The session is now PA, with steps PA0-PA12. The cycle-16 Edit checks are renamed X1-X3, because the draft's V4 and V5 also collided with cycle 15's session-V V4 and V5, which the V-regression runs.
- **5 and 12, the reserver's u_ around the announce: accepted, merged.** A `firstFailed` flag is set in partyHandDone, and forget runs again after the announce. This covers both the end-before-psid case and the end-during-announce case.
- **6: accepted in part.**
  - The literal six-member JSON is added, and each `VoyageFake` expects `script n=1`.
  - The Armed Rejoin is removed (19), so its seed note is replaced by the "Rejoin with a seed" term.
- **7, the follow regression: accepted.** The draft's party-before-follow order really did send a partied kid who followed a friend here into a new harbor (FollowFriend → ReserveParty).
  - The record and PartyHere rows now sit before the follow rows, and the away and ReserveParty rows after them.
  - X1 row 24 now expects FollowFriend, and rows 26-29 are added.
  - onJoin's dispatch is unchanged.
- **8 and 18, a failed announce makes the party refuse itself: accepted.** HarborRegistry.luau:382 cancels the claim on an absent h_. So the record now carries `listed`, unlisted hands skip the claim, and drill PA10 proves the case.
- **9, a loop through the record row: accepted.** A graduated member who sailed out could match back to the origin server within 60 s. The record gains a `departed` set, it is treated as absent for those members, and drill PA5b proves it.
- **10, an unknown graduation fails toward a teleport: accepted.** Only loaded peers count as joining, and an unloaded peer decides on its own arrival. One alternative is rejected: using PlayerData.canWrite to also skip a failed-load peer. canWrite needs DataState Ready, which a joining peer never has (PlayerData.luau:1306-1313), so a failed-load peer stays a LOW.
- **13, `_decided` after a throw: accepted.** decideJoin is wrapped in a pcall inside onJoin. This adds one local, and about +116 of headroom remains.
- **15, the resolve and claim order: accepted.** The as-built order is resolve, then claim (MatchmakingService.luau:441-450).
- **16, formatting: accepted.** The long lines are wrapped, and StyLua is named the formatter of record.
- **17, the party consent wording: accepted** (P8, P9 and the #34 note).
- **19, 20 and 26, toast reads: accepted.**
  - The non-blocking Toast log (the M2Log pattern) replaces the Armed Rejoin and the blocking recorder.
  - Every "toast shows" line is now an exact read.
  - Each read is an ordered "contains" subsequence.
- **22, 23 and 25: accepted.**
  - PA8 covers the claim refusal. devRace sets members to cap−1 and gives one racer the claim (HarborRegistry.luau:817-848), so the expected peek is `members=3 claims=2 free=0`.
  - PA9 covers the Timeout after a send, with its reads taken in one chunk before 58 s.
  - The six-member JSON is literal.
- **24, unreachable paths: accepted.**
  - The not-reachable list is in the changelog and in Risk Areas.
  - The row filter becomes the pure `FriendsPort.awayRows`, tested by X3. FriendsPort requires only absolute paths, so a clone loads in Edit.
- **27, follow and party together through onJoin: accepted as PA11.** Under finding 7's order its expected route is `Stay/FollowFriend`, not the verifier's "ReserveParty, not FollowFriend". That expectation assumed the old order.
- **28, the L9b proof: accepted.** L9b now records the launch button and says that FollowHarbor and PartyHarbor cannot be told apart there.

**Survey proposals accepted:**
- **spec-vs-as-built:** 1-3, 5, 6, 9-11 and 13. 4 is accepted with a changed row order and overflow; 7 with a different fake shape; 12's first half is rejected (below).
- **platform-and-testability:** 4 (as partyPeers over PartyId), 6 (as session PA), 7 (as L9a-L9d), 8 and 9. 2 is accepted in part (announce's extraClaims).
- **data-security-privacy:** P1/P2, L1-L3, G1, T2's isClosing, T3, T4, R1-R5, C2, C3, H2-H4, F1-F4, V1-V4, S1-S3 and the doc fix. The scope list's leaveGroup becomes `forget` for the reserver.
- **experience-and-live-script:** 1-3, 5 (the row, with ⛵), and 7-11.

**Rejected, with reasons:**
- **A single group `TeleportAsync(placeId, {members})`** (platform 3; data-security's group framing). One throw would fail every member, and every member would wait for the slowest save. Retries would re-send members already gone, and the fake cannot inject a failure for one member. Per-member sends on one code already meet "one reserved code".
- **A PartyGatherSeconds window and a pure partyStep coordinator** (platform 1).
  - Each arrival decides synchronously against one record, which already gives a single flight and "together".
  - A second deadline would delay finishJoin.
  - A step machine's multi-member choreography still cannot be proven with one client.
  - A bounded poll for loading members inside JoinFactsSeconds is adopted instead.
- **HarborRegistry.claimGroup and announceGroup** (platform 2; data-security H1). The announce's pre-claims, in one transform, already give the atomic group hold. Each member's own claim at its own hand frees only its own berth on failure.
- **A `p_<partyId>` key** (spec 8, option A). It would store a party id (data-security H4) to cover a narrow window. The race is accepted as LOW and observed at L9.
- **Ungraduated-first filling** (data-security C1, experience 6). It needs every member at one decision. C2's fallback already keeps a new player from being left on the open sea.
- **"Everyone stays" for parties larger than the cap, and asking Aiden about it** (platform 5). The party's size is unknown at the first arrival, because the platform lists only members already in the experience. The over-cap rule is the architect's design, not a gate.
- **Balance.Party.FullToastDelaySeconds** (experience 5). GiftChest waits 4 s (BankService.luau:89) and ChartReady waits 8 s (ChartService.luau:178), so a toast at the decision is never overwritten. ⛵ replaces 👥 (bug #57).
- **A `[HF-M5] Group` line, and `label=`/`group=` on the Teleport line** (experience 4, platform 7). There is no group send, and cycle 15's formats stay byte-identical. The Party, Join, Reserve and Claim lines identify the voyage.
- **Asserting `#players == 1` in TeleportPort** (data-security T1). TeleportPort stays byte-identical, and its only caller passes `{player}` (MatchmakingService.luau:375).
- **Re-reading PartyId before each send** (data-security T2). A member who leaves the party mid-voyage still has a valid harbor voyage, and a re-read adds a property read per attempt. The isClosing re-check is adopted instead.
- **Removing a leaving member from the record's places** (spec 12, first half). Places stay stable, and a leaving member's pre-claim simply expires.
- **A separate PartyHarbor module** (spec 10's option). The section is about 280 lines with about 116 locals of headroom left, and a new module would add a 46th script and a manifest change.
- **NextJoinFacts `selfRank`/`selfAt` and negative synthetic ids** (spec 7, experience 8, data-security S1). "sailing" members model the members ahead. Ids stay in the existing synthetic range 9000000001-9000000099, which the F rule already polices.
- **GetPlayersByPartyId for local members** (platform 4). Reading `PartyId` over Players needs no SocialService, so SocialService stays in one live branch.
- **The Party Simulator, or any two-client test** (platform 6). It needs Server & Clients mode and is RobloxScript-only, and M5d's probe already waits on Aiden's OK.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE