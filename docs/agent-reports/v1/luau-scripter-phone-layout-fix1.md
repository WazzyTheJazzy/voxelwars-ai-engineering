<!-- Filed by the Game Master from the scripter's final message, 2026-11-10. Verified after the MCP drop: studio id bdf0a278-d263-42d3-86b0-806352972559; Theme 45576/4081829495, MetaConfig 97410/1781401753, UIKit 88140/3879173881, PhoneLayout 9961/1627132489 in Studio; mirror PRx1794333924 equals the linted copies; mirror-gate PASS 128. -->

Fix round 1 is applied and proven, with one deviation you should know about. The reviewer's #2 replacement, pasted verbatim, failed its own check, so I made a small amendment to it.

**What happened with #2.** With the verbatim code, five bot deaths took `tags.kept` from 3 to 7 while `heads` stayed at 2. A trace showed why: when the server destroys a bot's character, the client takes the NameTag out of the Head before the Head's AncestryChanged fires, and Head.ChildRemoved never fires. So `tagOf(head)` in unwatchHead finds nothing and the entry stays. Player respawns were fine, because the old character is only parented away.

The amendment adds a `headTags` table. Each watched Head remembers the tag it showed, unwatchHead releases that tag, and ChildAdded/ChildRemoved keep the table current. Everything else in the reviewer's code is unchanged. The reviewer should re-review this hunk.

**Studio id changed.** The MCP link dropped at the end of a session and came back as bdf0a278-d263-42d3-86b0-806352972559. The drop rolled PhoneLayout back to the verbatim version. The base hash matched, so I re-applied the same verified hunks. Then I re-hashed all 11 scripts and repeated the desktop session on the final code. Re-list the studio and mirror from Studio before the gate.

=== SCRIPTER REPORT ===
Cycle: voxelwars PH-1, phone layout fix after Gate C, fix round 1 (Mode B)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); was d00f28cd-e798-4731-8693-3571b0af2a91 until the drop
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-phone-layout.md. Not written, because the harness forbids report .md files; this text is the report.
Architecture: the reviewer's report reports/v1/luau-reviewer-phone-layout.md (#1, #2, #3, #9); the spec as before
Mode: B targeted fixes
Task: reviewer #1 (unset viewport), #2 (PhoneLayout lifecycle), #3 (tray column 226 -> 244, approved by the Game Master), #9 (BotFolderWaitSeconds). #4-#8 left alone.

Process: a fresh scratch copy of the mirror at 5bff3031 (Studio equalled it, checked by hash) at C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work2\src-mirror. The reviewer's code went in verbatim as exact, uniqueness-checked replacements. Selene 0/0/0 and StyLua --check exit 0 on the whole tree. Studio got surgical multi_edit hunks, each verified to rebuild the file, and every Studio Source hashes equal to its linted copy.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Theme (ModuleScript, 1197 -> 1200 lines; 45275 -> 45576 bytes; djb2 3225058921 -> 4081829495) — #1 Kit.ViewportUnsetMax = 100 with the reviewer's comment; #3 Phone.HubHud AudioToggles Position (0,226,0,56) -> (0,244,0,56) with the reviewer's comment [surgical]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2817 -> 2818; 97328 -> 97410; 908391961 -> 1781401753) — #9 NameTag.BotFolderWaitSeconds = 30 [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.UIKit (ModuleScript, 2943 -> 2955; 87394 -> 88140; 1224945237 -> 3879173881) — #1 verbatim: `phoneNow` moved up beside `forcedPhone`, viewportUnset(), IsPhone() keeps the last answer (false before any) with no camera or min(ViewportSize) <= 100, old declaration deleted (one left); isPhone() and PhoneTileSize untouched [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.PhoneLayout (ModuleScript, 260 -> 317; 7874 -> 9961; 56976471 -> 1627132489) — #9 reads TAG.BotFolderWaitSeconds; #2 the reviewer's replacement verbatim (characters table, releaseTag, ChildRemoved, unwatchCharacter on Parent nil, no per-tag Destroying), then the headTags amendment. The verbatim-only state was 9238 bytes, djb2 1839542270 [surgical]

REMOTES:
- None

INTERFACE CONTRACT:
- Attributes: unchanged
- Config keys: Theme.Kit.ViewportUnsetMax = 100; Theme.Phone.HubHud.AudioToggles.Position = (0,244,0,56); MetaConfig NameTag.BotFolderWaitSeconds = 30
- Authority: unchanged (client display only)

INSTANCES CREATED:
- None saved. In Edit there is no VW_MobileCheck, VW_MobileCheckKit, PhoneLayout.Run or VW_PhoneStub; MenuButton is still saved Visible=false; 128 scripts.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [MEDIUM] UIKit + Theme — unset viewport keeps the layout's last answer — VERIFIED: hashes above.
  - Stubbed-camera check on a test-only copy of the live UIKit (Client datamodel, `workspace` swapped for a stub; copy removed):

    | Step | IsPhone | Listener heard |
    |---|---|---|
    | 1x1 before any answer | false | |
    | WatchPhone at 1x1 | false | false |
    | 844x390 | true | true |
    | 1x1 | true (kept) | nothing |
    | camera nil | true (kept) | nothing |
    | 1651x877 | false | false |
    | 1x1 | false (kept) | nothing |
    | 60x300 | false (unset) | nothing |
    | 844x390 | true | true |
    | _SetPhone(false) | false | false |
    | _SetPhone(nil) | true | true |

  - Live: a desktop session reads isPhone false and PhoneLayout false on both guis. `Run:Invoke("SetPhone", true)` still applies every row (toggles at (0,244,0,56)).
  - Not done: a real 1x1 viewport. Studio keeps drawing behind other windows (26 fps), and I did not minimise or cover Studio.
- #2 [MEDIUM] PhoneLayout — verbatim replacement plus headTags — VERIFIED: 9961 bytes / djb2 1627132489 (re-applied after the drop, same hash).
  - Harness BedWars match, 1 idle bot, phone on, five player deaths and five bot deaths (Humanoid.Health = 0 on the server; real MatchService respawn and Dress).
  - All 12 spawns recorded: live characters 2, heads 2, kept 2.
  - Own tag Enabled=false after every respawn. Bot_1 at MaxDistance 30.
  - SetPhone(false): Bot_1 60, own tag shown, kept 0.
  - With the verbatim code alone, bot deaths gave kept 3, 4, 5, 6, 7.
- #3 [LOW] Theme AudioToggles row — VERIFIED: at content height 332, LeftGrid 88..206, toggles 244..356 (38 px gap); at 442 (tallest phone), LeftGrid 88..236 (8 px gap).
- #9 [LOW] MetaConfig + PhoneLayout — VERIFIED: hashes above.

PROOF (c), extended mobile check, run in parts with a fresh UIKit copy and ReloadTheme:

| State | 772 | 844 | Desk |
|---|---|---|---|
| HubRest | 18.3% PASS | 17.5% PASS | 6.3% |
| MatchRest | 24.7% PASS | 22.6% PASS | 5.5% |
| MatchFeed | 28.6% PASS | 26.2% PASS | 6.5% |

- Centre, touch and thumb zones all 0 at rest.
- HubHud / tray open / MatchHud: 0 issues. Every panel, moment and ItemShop line equals the round-1 baseline.
- One number moved: the open tray's centre-window coverage at 844 went from 7956 to 8736 px, because the toggle column now sits inside the 844 centre window. The open tray is not budgeted.

PROOF (d): desktop session on the final code (phone never forced), live HUD against StarterGui: 43 paths, 172 keys, 0 differences. AudioToggles at the desktop place, statue labels 320x88 with reach 55, own tag shown. Console and server LogService: the 3 boot lines, 0 warnings/errors.

Play sessions: the game check passed before each of the four (no game window; RobloxPlayerBeta windowless). DevPlayLock "phone-scripter-r2" was set and is now cleared. Every session was stopped; Studio is in Edit.

VERIFICATION:
- [x] Every script read back after writing; hashes equal the linted copies; --!strict on line 1
- [x] Remote cross-reference: no remotes touched (R1 n/a)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1 (unchanged)
- [x] No handlers added (E5, R3 n/a)
- [x] No DataStore code (E4); SCHEMA_VERSION = N/A
- [x] No magic numbers outside Theme/MetaConfig rows (#9 closed); no loadstring (E3); no permission flag (E2)
- [x] No stray instances
- [x] get_console_output clean
- [ ] Real 1x1 viewport (needs Studio minimised or the display asleep; proved through the stubbed camera instead)

ISSUES:
#1 [MEDIUM]: The reviewer's #2 replacement, pasted verbatim, keeps one tag entry per bot death
Location: StarterPlayer.StarterPlayerScripts.Controllers.PhoneLayout, unwatchHead
Expected: kept equals the live character count.   Actual: with the verbatim code, kept went 3 to 7 over five bot deaths. The client removes the tag before the Head's AncestryChanged, and no ChildRemoved fires.
Impact: on a phone, one entry per bot death, not released.
Fix: luau-reviewer — re-review the headTags amendment (applied and proven above).

#2 [LOW] (process): an MCP drop changed the studio id and rolled back the latest PhoneLayout edit
Location: Studio session
Expected: edits persist.   Actual: after the drop PhoneLayout was the verbatim version again; the other 10 scripts kept their hashes.
Fix: Game Master — use bdf0a278-d263-42d3-86b0-806352972559 and mirror from Studio, checking the hashes above, before the gate.

WAITING ON AIDEN:
- None

TOTAL: 4 scripts modified this round, 7,291 lines (+75 / -3 against the round-1 versions)
READY FOR REVIEW
