<!-- Filed by the Game Master from the reviewer's final message, 2026-11-10. -->

=== REVIEW REPORT ===
Cycle: voxelwars PH-1, phone layout fix after Gate C (live v451, private), review round 2 (focused re-review of fix round 1)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). I re-listed it; it is the only studio, and the id changed after the MCP drop.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-phone-layout-r2.md. I did not write it, because the harness forbids report .md files; the Game Master files this text.
Architecture: T-Interactive/games/voxelwars/reports/v1/experience-designer-phone-look.md (spec) and reports/v1/luau-reviewer-phone-layout.md (round 1 issues #1, #2, #3, #9)
Task: Re-review fix round 1 (`git diff 5bff3031 HEAD`, commit edf52257):
- UIKit: IsPhone, viewportUnset, phoneNow
- Theme: Kit.ViewportUnsetMax and the AudioToggles row
- MetaConfig: NameTag.BotFolderWaitSeconds
- PhoneLayout in full, including the scripter's headTags amendment to my #2
Scope: FOCUSED — 1 script read in full (PhoneLayout, 317 lines), plus these hunks:
- UIKit 82-87, 182-209 and 2404-2430
- Theme 1069-1075 and 1147
- MetaConfig 705-709
4 integration points checked:
- phoneCheck/WatchPhone reading the moved phoneNow
- CosmeticService.AttachNameTag's rebuild order
- the PhoneLayout.Debug consumers (Run "State")
- the ui check's ReloadTheme picking up the new Kit row
Out of scope: everything round 1 already passed. Its open LOWs are carried below unchanged.
Completeness: Every in-scope line was read, and the counts match.
- Studio, read with execute_luau in Edit:
  - Theme: 1200 lines, 45576 bytes, djb2 4081829495
  - MetaConfig: 2818 lines, 97410 bytes, djb2 1781401753
  - UIKit: 2955 lines, 88140 bytes, djb2 3879173881
  - PhoneLayout: 317 lines, 9961 bytes, djb2 1627132489
- These equal the Game Master's verified values, and the mirror files have the same byte counts (wc -c).
- --!strict is on line 1 of all four.
Play session: none. get_studio_state shows Edit only, and DevPlayLock is nil. I started no session; the scripter's play proofs covered the runtime facts this round needs.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- I re-ran Selene on the 4 changed mirror files (pipeline/vendor, the game's selene.toml): 0 errors, 0 warnings, 0 parse errors.
- I re-ran StyLua --check (the game's stylua.toml): exit 0.

JUDGEMENT OF THE DEVIATION (scripter issue #1, "the reviewer's #2 replacement keeps one entry per bot death"): ACCEPTED. The headTags amendment is correct, and my round-1 code was wrong on this point.
- My replacement assumed that, when the server destroys a character, either Head.ChildRemoved fires or tagOf(head) still finds the tag when the Head's AncestryChanged runs. The scripter's trace shows neither holds for a bot destroy: kept went 3 to 7 over five bot deaths.
- How the amendment works:
  - headTags[head] remembers the tag. It is set in styleHeadTag at watch time and on ChildAdded, and cleared on ChildRemoved and in unwatchHead.
  - unwatchHead releases `headTags[head] or tagOf(head)`, so the tag is released even after the client has taken it out of the Head (PhoneLayout:104-119).
- styleHeadTag drops a replaced tag's kept entry without writing its old values back (PhoneLayout:95-102). That is right: CosmeticService.AttachNameTag destroys the old NameTag before it parents the new one (CosmeticService:329-332), so the replaced tag is always a destroyed one.
- The ChildAdded and ChildRemoved closures now capture `head`. That cycle is broken by the Disconnect in unwatchHead (and by Destroy for bots).
- headTags holds one entry per watched Head, and it is populated on desktop too. So it is bounded by the live characters, as heads is.
- The scripter proved it: kept = heads = live characters = 2 across 5 player and 5 bot deaths (12 spawns); the own tag was hidden after each respawn; SetPhone(false) restored Bot_1 to 60 and left kept at 0.

ISSUES: 6 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 6)

#1 [LOW]: PhoneLayout.Debug does not report the characters and headTags tables
Location: StarterPlayer.StarterPlayerScripts.Controllers.PhoneLayout:227-261 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/PhoneLayout.luau:258)
Expected: The bounded-table proof covers all four tables.
Actual: Debug reports kept and heads only.
- That the `characters` table empties after a death is inferred, not measured. It empties when the character's own AncestryChanged sees Parent == nil (PhoneLayout:178-181). The same engine delivery is proven for the Head, which is what kept heads at 2.
Impact: None known. It is a gap in the proof only.
Fix: luau-scripter, on the next touch. In Debug, count both tables next to `held`, and return `characters = <count>, headTags = <count>`. Then re-read them after a few bot deaths in the next harness match; both must equal the live characters.

#2 [LOW] (carried from round 1 #4): The XpBar can touch the hotbar's top when the content is about 366 px tall or more.
Fix: experience-designer / architect, later.

#3 [LOW] (carried from round 1 #5): The ItemShop panel sits 9 px left of the content at W=772. It existed before this change.
Fix: Later. experience-designer adds a Theme.Phone.ItemShop row, and luau-scripter wires it through WatchPhone.

#4 [LOW] (carried from round 1 #6): The tray has no fade.
Fix: experience-designer decides: a CanvasGroup, or drop the fade.

#5 [LOW] (carried from round 1 #7): The phone layout is defined by viewport height only.
- A phone in portrait (ScreenOrientation Sensor) keeps the desktop HUD.
- A desktop window ≤ 500 px tall takes the phone layout.
Fix: experience-designer decides: LandscapeSensor, or accept.

#6 [LOW] (carried from round 1 #8): The mobile check has to run in parts. Its ItemShop samples (ui/99-mobile-check.luau:367-394) stay in the saved place if P.check errors.
Fix: ui-designer — split the file, and put P.check("ItemShop") under pcall.

KID SAFETY:
- Paid grants: this round touches no purchase code. The only paid grant site is still ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74 (round 1).
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:74. Unchanged; no server file is in this diff.
- PolicyService: not affected. No paid random item or trade path is in the diff.
- Free text between players: none. The diff adds no TextBox and no text path. Name tags stay server-built, and the client changes only Enabled and MaxDistance.
- Client-supplied amount/reward/position/outcome: none. The diff adds no remote, no FireServer and no handler.

VERIFIED CORRECT:
- Security: The Studio-only surfaces are unchanged, and in Edit no PhoneLayout.Run exists. Every change is local display state.
- Data: No DataStore or schema change. SCHEMA N/A.
- Memory and lifecycle:
  - PhoneLayout no longer has a per-tag connection: the Destroying:Once is gone, and kept entries end in ChildRemoved, styleHeadTag or unwatchHead.
  - Each character's ChildAdded and AncestryChanged are kept in `characters` and disconnected when its Parent goes nil (PhoneLayout:152-189).
  - Heads unwatch when they leave the workspace and release their tag's values, so a Head that comes back is styled from its real values.
  - The `elseif character:IsDescendantOf(workspace)` branch re-watches a character moved out of the world and back. watchHead is idempotent (PhoneLayout:122-125).
- UIKit #1 is exactly as specified:
  - phoneNow is declared once, beside forcedPhone (UIKit:85), and the old declaration is gone (UIKit:2405-2407).
  - viewportUnset uses min(X,Y) ≤ Theme.Kit.ViewportUnsetMax (UIKit:189-193).
  - IsPhone returns `phoneNow == true` when there is no camera or the viewport is unset (UIKit:200-209).
  - isPhone(), and the PhoneTileSize derived from it, are untouched (UIKit:182-187).
  - phoneCheck compares with the same phoneNow (UIKit:2409-2418), so an unset viewport is never a change.
  - The scripter's stubbed-camera table covers every transition: 1x1 before any answer is false; 1x1 or a nil camera keeps true after a phone answer; 1x1 keeps false after a desktop answer; 60x300 is unset; _SetPhone still overrides.
  - On the final code, a desktop session shows 0 differences across 43 paths / 172 keys.
- Theme and MetaConfig:
  - Kit.ViewportUnsetMax = 100 carries its comment (Theme:1072-1074).
  - The AudioToggles tray row moved to (0,244,0,56) = 88 + LeftGrid's MaxSize width 148 + an 8 px gap (Theme:1150). The scripter measured a 38 px gap at H=332 and 8 px at H=442; HubRest, MatchRest and MatchFeed are unchanged.
  - NameTag.BotFolderWaitSeconds = 30 (MetaConfig:708) is read as `TAG.BotFolderWaitSeconds` (PhoneLayout:37). Round 1 #9 is closed.
- Cross-system: The mobile check's fresh UIKit copy gets the new Kit row through ReloadTheme; the scripter's re-run gave the same crowding numbers. Debug's kept and heads keys are unchanged for the Run "State" consumers.
- Conventions:
  - --!strict is on all four files, and only task.* is used.
  - Selene is 0/0/0 and StyLua is clean.
  - Studio equals the mirror for all four, so the MCP-drop rollback the scripter reported has been undone and re-proven.
- Not confirmed:
  - A real 1x1 viewport. Only the stubbed camera was tested. Step: during a desktop play session, cover or minimise Studio until the Client's ViewportSize reads 1x1, then `Run:Invoke("State")`: isPhone must be false and HubHud.PhoneLayout false.
  - The `characters` count after deaths (#1).
  - The CAS Sprint/Crouch placement on a real phone, still pending Aiden's planned phone session (round 1).
  - A strict type-check (pipeline/vendor has no luau-analyze).

WAITING ON AIDEN:
- None

FIX ORDER: n/a. Nothing blocks. The LOWs go to the scripter's next touch or to the named design decisions.

VERDICT: PASS
