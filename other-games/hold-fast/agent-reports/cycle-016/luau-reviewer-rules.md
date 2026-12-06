=== REVIEW REPORT ===
Cycle: 16
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-016/luau-reviewer-rules.md
Architecture: gamemaster/architecture.md (commit 0d6da3c; Build Order M5b2 step 3 focus 14191-14238, X1 14054-14116)
Task: M5b2 Party routing (dark). This is the rules lens: live safety, codes and privacy, the rules, dev and kid safety across the 6 cycle-16 scripts.
Scope: MEDIUM. 3 scripts read in full: MatchmakingRules 1-288, FriendsPort 1-277 and MatchmakingService 1-1771 (2336 lines). Balance, Content and HarborRegistry were read as their full cycle-16 hunks (`git diff f2e5cc0 e5d5ed2`). 6 integration points checked:
- Main.joinData 304-331 (onJoin is reached for every load outcome except Left);
- Main.init 242;
- Main.leave 348 (clear);
- HarborRegistry.announce and forget;
- TeleportPort.reserve (the code's only source);
- Ui_Notify (message index only).

Out of scope: the group-handoff walk and the HarborRegistry bullets, which belong to the sibling lens.
Completeness: GAP (by lens). Balance, Content and HarborRegistry outside the cycle-16 hunks were not re-read. Studio equals mirror 16a for all 6 files: execute_luau byte length and FNV-1a gave Balance 35194/7b869306, Content 28174/abfc3024, MatchmakingRules 11169/5384aef1, HarborRegistry 29161/909c1bbb, FriendsPort 9266/a0071af and MatchmakingService 61126/638ccd91. These match a Node FNV-1a of the mirror files.
Play session: none (get_studio_state: Edit only; I started none).

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- No gate finding to judge (gate-prereview.json: remote-audit 0 {"handlers":9,"callers":9}, exploit-lint 0, content-lint 0, schema-guard 0 v2 36631f4f719c5d56, selene 0, stylua 0).
- Scripter ISSUES #1 (partyPeers' dark return is its second statement): NO CHANGE NEEDED. The first statement only builds an empty local table, `local peers: { Player } = {}` (FriendsPort:150). Nothing reads a property, PartyId, GetService or GetPartyAsync before the line 151 return, so the contract holds. A dark-clone probe called `partyPeers(nil, "party-1")` and got 0 with no error.
- Scripter ISSUES #2 (comment lines over 100 columns): NO CHANGE NEEDED. They are comments only, StyLua does not reflow them, F1 is clean, and comment width is not a gating convention.
- Scripter ISSUES #3: stale. v185 is Published, as the task says. This is not a code item.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in the place (no PurchaseFinished, prompt or ProcessReceipt; M6 not built).
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. There are no paid random items and no trading; party routing sells nothing.
- Free text between players: there is no TextBox in the place (execute_luau count: textboxes=0), and no UI script changed (GM verified byte-identical to 15c). The one new toast is Content.Messages[36] "Your party's harbor is full ⛵". It is fixed text that names nobody and is sent as an index only through Ui_Notify (MatchmakingService:1060 and :703).
- Client-supplied amount/reward/position/outcome: none. No remote or handler changed, and every party fact is server-side: PartyId is read on the server, peers come from Players, away rows come from GetPartyAsync and are filtered, and isFriend and the registry match are both checked.

VERIFIED CORRECT:
- Security / live safety:
  - onJoin's first statement is unchanged, `if not _live then return false end` (MatchmakingService:1105), and it comes before `pcall(decideJoin, …)` at :1108.
  - partyIdOf (FriendsPort:131), partyPeers (:151) and partyAway (:218) each return their dark answer before any PartyId read, GetService or GetPartyAsync. Proven on an uninitialised FriendsPort clone: `darkId="" darkPeers=0 darkAway=nil`, called with a nil player, so any property read would have thrown.
  - SocialService is resolved only at FriendsPort:200, `pcall(game.GetService, game, "SocialService")`, inside livePartyAway. livePartyAway is reached only from partyAway's non-`_fake` branch (:246), after the `_live` guard. `_fake = isStudio` is set by init (:56), so no SocialService call can happen while dark or in Studio.
  - Case-sensitive string.find scan over every Source:
    - SocialService appears only at FriendsPort 8, 10, 40, 195 and 200 (comments, plus the one GetService);
    - GetPartyAsync appears only at FriendsPort 9, 10, 195 and 207;
    - PartyId appears only at FriendsPort 8, 9, 128 and 139;
    - GetPlayersByPartyId, TeleportPartyAsync, SetTeleportData, GetJoinData and TeleportData have no hit;
    - `OpenSeaEnabled = false` appears once, at Balance:514;
    - a Balance clone's require gives `Server.OpenSeaEnabled=false`.
  - In dark mode, MatchmakingService.clear only nils tables. partyHandDone and forget cannot run because there is no hand, and HarborRegistry.forget also returns when not `_live`.
- Codes and privacy:
  - FriendsPort never reads ReservedServerAccessCode; across the place it appears only in TeleportPort 4 and 199.
  - awayRows keeps only `{userId, psid}`. An X3-style probe fed a row carrying ReservedServerAccessCode="SECRET" and got `keys=psid,userId`. JobId is compared and then dropped (FriendsPort:183-188).
  - An away harbor's code comes only from HarborRegistry.resolveCode in runVoyage's JoinHarbor branch (MatchmakingService:635), resolve then claim (:644). The away target carries only `psid = awayPsid` (:1080-1082).
  - `record.code` is assigned only at :384, from `TeleportPort.reserve()` (:377). A JoinParty hand copies it into server memory only (:686, :692).
  - The Party trace (:1032-1040) prints u, ok (`-`/`true`/`false`), counts, `local`/`away`/`-` and the rank: no partyId, psid or code. The Join trace's reasons are fixed words.
  - devPartySummary prints `state,open,landed` only (:1609).
  - The six files add no SetAttribute or FireClient site (MatchmakingService still has 5 and 2; FireAllClients 0). Party data never reaches a client or an attribute.
- The rules:
  - X1, run by me in Edit on a MatchmakingRules:Clone(), returned exactly `0 failed  | cases=45 np=13` (Route.ReserveParty is checked inside the chunk).
  - Row order (MatchmakingRules:163-224) is: final reasons (Dark/StudioOff/Harbor/Vip/NotSaving), record (:184-193), PartyHere (:194-196), follow (:198-205), away for the not-graduated only (:210-215), ReserveParty (:216-218), graduation (:220-223).
  - No-loop argument:
    - Away row: a graduated player never takes the away row (`graduated ~= true`, :210; X1 row 23). gatherPartyFacts does not even ask while graduated (:865).
    - Departed members: a member that sailed from the record is departed and sees no record (:790-792). If it then reaches ReserveParty while the live record exists, it is re-routed purely, with `solo.partyId = ""` (:1042-1050). That gives Stay/Graduated or ReserveSolo/Ungraduated. With nothing yielding between :1018 and :1069, `_parties[partyId]` is never replaced while live.
    - Harbors: every harbor is a Reserved server, so routing there is Stay/Harbor.
  - Explicit follow beats the away and ReserveParty rows (X1 rows 24-29 pass). The same-server record and PartyHere rows come first, as specified.
  - `_joinWritable` semantics:
    - It is set as decideJoin's first statement (:941), before any yield, to `New or Loaded` (a boolean), and cleared in clear (:1579).
    - localPartyFacts counts a peer as joining only when it has no hand, is not decided and has `_joinWritable == true` (:797-805). A peer still loading (nil), Failed or Newer (false) is never counted.
    - The poll (:850-863) waits only while a peer is undecided, handless and has `_joinWritable == nil` (it has not begun its decision), and is bounded by the join deadline.
    - Main calls onJoin for every outcome but Left (Main:312-319), so Failed and Newer peers always begin a decision and never hold the poll.
  - onJoin marks `_decided` after decideJoin even when it throws, then re-raises with `error(result, 0)`. A player who left is never marked (:1108-1114).
- Dev:
  - MatchmakingService.dev errors outside Studio (:1737-1739).
  - parseDevParty (:1617-1677) refuses:
    - unknown keys at both levels;
    - a non-text id or one over 64 characters;
    - a non-boolean fails;
    - fewer than 1 or more than 5 rows, and holed or keyed arrays;
    - ids outside 9000000001-9000000099, the caller's id and duplicates;
    - an unknown `at`;
    - `graduated` outside joining;
    - a psid that is not text;
    - a psid present but not away, or away without a psid.
  - devSetParty and devPartyCalls error when `_fake` is false (FriendsPort:263, :271). Proven on an uninitialised clone: both pcalls returned false.
  - decideJoin calls devSetParty only under `_isStudio` (:959-967). Main passes `isStudio = RunService:IsStudio()` (Main:139, :242).
- Memory and lifecycle (rules-relevant only): clear nils `_decided` and `_joinWritable` alongside the existing tables (:1578-1579). `_partyCache` is pruned on every partyAway call (FriendsPort:222-226). `_partyFakes` and `_nextFacts` are Studio-only.
- Cross-system:
  - Callers of partyIdOf, partyPeers, partyAway, devSetParty, devPartyCalls and HarborRegistry.forget exist only in MatchmakingService, and their signatures match.
  - Content row 36 PartyHarborFull is referenced through `MESSAGE.PartyHarborFull`, and Balance.Party keys are used as declared (CacheSeconds, MaxMembers, RecordSeconds).
- Conventions: `--!strict` is on line 1 of all six files, `task.*` only, and party names live in the frozen PARTY table with tunables in Balance.Party. No loadstring or TODO (gate clean).
- Not confirmed:
  - Runtime party behaviour, which is for sessions D4, PA and R (step 4).
  - The live shapes of `Player.PartyId` and `SocialService:GetPartyAsync` rows. They cannot run in Studio and stay dark until M5g. That is the first live-lit playtest's job: one Party line with `ok=true` and an away hit.
  - Outside this lens: HarborRegistry.forget does a get and then a remove (not atomic), so a u_ rewritten between the two calls could be removed. This is for the HarborRegistry lens to judge.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS