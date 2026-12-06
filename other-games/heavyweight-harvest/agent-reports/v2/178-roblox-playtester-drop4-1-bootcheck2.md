=== PLAYTEST REPORT ===

Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", short boot check 178 on fix 7c (report 174c; decisions 50-51) at commit e925dcb
Studio: c434c83a-6f50-40f8-93a5-aefc0a7f4dea (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697); the id after the crash, confirmed by list_roblox_studios, and every chunk asserted GameId and PlaceId
Report path: T-Interactive/games/giant-pumpkin/reports/v2/178-roblox-playtester-drop4-1-bootcheck2.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (GM decisions up to 51; report 174c read)
Task: Test 1/2 identity and scope; Test 8 boots at Thu 22 Oct 12:00 and Thu 29 Oct 12:30; the 3-s fade (Bag click, input, two captures); Skip; cap drill; console
Foreman gate: PASS (mirror-gate 0 findings, reports/v2/gate-d41-fix7c.json; given, not re-run)
Change scope: CODE — 450cdb0..e925dcb over src-mirror: LoadingScreen (passInput) and Balance (FadeSeconds 3), plus the regenerated manifest
Rules kept: no window-fronting, resizing or PrintWindow script; two screen_capture calls in all, each alone in its message; attribute lock; every session stopped in the same batch as its last probe

MANIFEST: 53 scripts, 10 remotes (unchanged), the loading flow (LoadingScreen, LoadingBackdrop, LoadingGui, FairClient's Loading moment, HudGui.BagButton, SatchelGui) as the zone under test, Balance.Loading (MinProgrammeSeconds 6, FadeSeconds 3, MomentCapSeconds 20); part budget unchanged (Map 827, Hub 199)

Test 1. Game Structure:        PASS
   - 53 scripts (Script 1, LocalScript 2, ModuleScript 50). Edit inventory against the repo mirror's manifest at e925dcb (class, lines, bytes, djb2 of every script): 0 differences, 0 missing, 0 extra; djb2 sum 114,096,830,196 (the figure in the brief), read at the start and again at the end after all play sessions. LoadingScreen is 1335 lines / 45,104 bytes / djb2 3,558,936,368 and Balance 677 / 29,918 / 398,420,523, as 174c states.
   - ReplicatedFirst holds exactly LoadingScreen (LocalScript), LoadingBackdrop and LoadingGui; no attribute on ReplicatedFirst or on LoadingScreen in Edit, at the start and at the end.
   - Map 827, Hub 199, Workspace 828 BaseParts, SpawnLocation 1, TextBox instances 0; ServerStorage holds Templates and SeasonParked only.
Test 2. Scripts Substance:     PASS
   - git diff --stat 450cdb0 e925dcb over src-mirror: .mirror-manifest.json, ReplicatedFirst/LoadingScreen.client.luau and Balance.luau; 3 files, +32/-14. Nothing else (the rest of the commit range is reports, state and docs).
   - The change itself, read in full: a new local passInput(root) that sets Active = false on every GuiObject under it, called in leave() right after gui.Enabled = false; header and Balance comments updated; Balance.Loading.FadeSeconds 0.35 -> 3. No FireServer, InvokeServer, OnServerEvent, RemoteEvent, TextBox, loadstring, DataStore or ProcessReceipt in the diff; no new numeric literal in code.
   - The server: git diff --quiet 913f539 e925dcb over src-mirror/ServerScriptService exits 0 (byte-identical). Content is unchanged (80,194 bytes, djb2 2,140,972,573).
   - --!strict is line 1 of all 53.
Test 3. RemoteEvents:          not re-run: unchanged since report 164 (no remote in the diff)
Test 4. World/Spatial/Path:    not re-run: unchanged since report 164
Test 5. UI Structure:          not re-run: unchanged since report 164 (the loading guis and the Bag are covered under Test 8)
Test 6. Tags/Config Wiring:    not re-run: unchanged since report 164 (FadeSeconds 3 was read live: Leaving to Done 2.986-3.035 s)
Test 7. Performance/Content:   not re-run: unchanged since report 164; the far-right trees and corn that still fill in during the first seconds after the curtain are buglist #92 (accepted), so I did not re-measure the pop-in tile
Test 8. Server Boots Clean:    PASS

   BOOTS (fresh profile, the probe installed in the same batch as the start at client time 1.3-1.5 s, read after Done + 3.2 s):
   | session (dev clock) | ClosedBy | ShownSeconds | ProgrammeSeconds | LeaveQueueWaited | LeaveQuietSeconds | PreloadDone/Total | FirstRow, Rows | Leaving -> Done | Loading moment end | HostWelcome after Done |
   | A Thu 22 Oct 12:00 (1792670400) | Ready | 6.149 | 6.034 | quiet | 1.967 | 23/23 | opening, 4 | 2.986 s | Done, 0.000 s after Done (2.986 s after the leave began) | +1.291 s |
   | B Thu 29 Oct 12:30 (1793277000) | Ready | 6.140 | 6.028 | quiet | 1.940 | 23/23 | lantern, 5 | 2.998 s | Done, 0.000 s after Done | +1.245 s |
   | B2 Thu 22 Oct 12:00 | Ready | 6.139 | 6.007 | quiet | 1.984 | 23/23 | opening, 4 | 2.992 s | Done, 0.000 s after Done | +1.146 s |
   | BAG Thu 22 Oct 12:00 | Ready | 6.127 | 6.013 | quiet | 2.101 | 23/23 | opening, 4 | 2.989 s | Done, 0.000 s after Done | +1.285 s |
   In every one: LeaveQueue 0, IsLoaded true, phase counts Leaving 1 and Done 1, LoadingGui Enabled false at the leave, PlayerGui no longer held LoadingGui or LoadingBackdrop after Done, and the Loading moment's "held" time ran 8.2-8.3 s.
   The fade (Fill.BackgroundTransparency of LoadingBackdrop, sampled every 0.25-0.5 s from Leaving): 0.00 at 0 s, 0.03-0.04 at +0.5, 0.13-0.15 at +1.1, 0.23-0.29 at +1.4-1.6, 0.45-0.50 at +2.0-2.1, 0.72-0.77 at +2.5-2.6, 0.89 at +2.8, Done at 2.99-3.03: Quad In over 3 s, the curtain about 72-75% opaque at the half way mark.
   DURING THE FADE:
   - The Bag: the MCP click on LocalPlayer.PlayerGui.HudGui.BagButton at +1.63 s after Leaving (BAG; the curtain 0.28 transparent): InputBegan processed=true (the button took it), BagButton.Activated at +1.74 s, SatchelGui.Satchel visible at +1.76 s (the Seeds page), 1.23 s before Done. Earlier, in boot A, the click at +0.98 s opened it at +1.12 s the same way. The Satchel was closed at the leave in both.
   - Nothing of the programme takes a press: at the leave LoadingBackdrop holds 36 GuiObjects, 0 Active, 0 buttons (authored it holds one Active: the full-screen Fill), and LoadingGui is disabled (91 GuiObjects, its one button the Skip). Before the leave, the objects at the Skip's centre (1498, 831) read LoadingGui.Label, Face, Shadow, SkipButton[Active], Programme, LoadingBackdrop.Fill[Active], MomentGui.FlyLayer, and at the Bag's centre the Fill[Active] sat above the HUD. At every sample from Leaving to Done, the Skip's spot held only LoadingBackdrop.Fill (not Active) and MomentGui.FlyLayer, and the Bag's centre held the HUD's BagButton[Active] on top of the same two. In the Skip boot, a second Return at +0.69 s (processed=false) and a click at the Skip's former centre at +1.36 s (processed=false; objects there only LoadingBackdrop.Fill and MomentGui.FlyLayer) did nothing: SkipButton.Activated count 0, ClosedBy stayed "Skip", one Leaving and one Done.
   - Captures (screen_capture, one per call, saved by the tool and copied to T-Interactive/games/giant-pumpkin/reports/v2/178-bootcheck-captures/; the own avatar shows, no account name; both viewed):
     01-mid-fade-leaving-plus-1.63s-thu29oct.jpg (boot B; taken at wall 1792250827.395, Leaving at .825.761): the world dim through a mostly opaque brown curtain, with its bunting along the top; the avatar, the "New Plot 300 coins" sign, the goal chip "Weigh your first pumpkin" and the satchel button show faintly; the programme's words, rows and Skip are gone; the near ground is still flat (no boardwalk, beds or hedge yet).
     02-done-plus-0.73s-thu22oct.jpg (boot B2; taken at wall 1792250906.596, Done at .905.870): the curtain gone; the boardwalk and decks, the beds, the green hedge with its fences, the pumpkin stalls, the arch with its bunting, the glowing plot pad, the goal chip and the satchel button all in and textured, nothing grey. Still missing, as accepted (#92): the golden trees and corn on the far right (the far pink bushes show).
     For comparison, boot check 176's frame 05 at Done + 0.26 s had no hedge, fences or pumpkins at all.
   SKIP (session S, Thu 29 Oct 12:30): at client t 1.28 the phase was Programme, game.IsLoaded true, SkipButton visible. MCP Return (InputBegan processed=false), Phase "Leaving" 0.014 s later. ClosedBy "Skip", ShownSeconds 3.658, ProgrammeSeconds 3.541 (a Skip waits for no minimum), LeaveQuietSeconds 0.093, LeaveQueueWaited "" (it left before the loads were met), progress fill 0.906 "Almost there" at the leave. Leaving -> Done 2.991 s, the same 3-s fade (fill transparency 0.04 at +0.53, 0.29 at +1.57, 0.77 at +2.59), Loading moment "Done" at Done (0.000 s), HostWelcome +0.720 s after Done.
   CAP DRILL (LoadingScreen attribute DevLoadingIgnoreLoaded true, set in Edit, removed after): ClosedBy "Cap", ShownSeconds 15.034, ProgrammeSeconds 14.923, LeaveQuietSeconds 5.976, LeaveQueueWaited "", no preload (Loaded ignored: PreloadDone/Total nil). Leaving -> Done 3.035 s, so Done at 18.07 s after the screen started; the moment ended "Done" at Done after 17.11 s, inside MomentCapSeconds 20; HostWelcome +0.545 s after Done.
   CONSOLE: in all six sessions: "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" plus five "[UIBlox - Warning] FoundationProvider not found" blocks from CorePackages.Packages._Index.UIBlox (Roblox's own CoreGui; the same lines 174c saw in every session after the relaunch). No warning or error from a game script.

STATS:
- Parts: Map 827 / 880 line, Hub 199 (unchanged); Workspace 828 BaseParts in Edit
- Scripts: 53 (Script 1, LocalScript 2, ModuleScript 50)
- Remotes: 10 found / 10 expected (not re-run)
- Zones: not re-run
- Tags: not re-run
- Sounds: not re-run   Emitters: not re-run   Bad asset ids: not re-run
- Console at boot: 0 errors, 0 game-script warnings (only the PlayerData info line and the engine's UIBlox lines)
- Studio calls used: about 55

PLAY SESSIONS (attribute lock "roblox-playtester <os.time()>", each cleared in the next Edit call, none over 80 s): A boot Thu 22 Oct with the early Bag click (62 s); B boot Thu 29 Oct with the mid-fade capture (77 s); B2 boot Thu 22 Oct with the Done + 0.7 s capture (65 s); BAG boot with the Bag click at +1.63 s (64 s); S Skip (67 s); CAP cap drill (about 61 s, cleared in the final sweep). No capture hung; no session met the reviewer's lock.

END STATE (read back after the last session): Studio is in Edit (get_studio_state). No Dev* attribute on ServerStorage, ReplicatedStorage, ReplicatedFirst, ReplicatedFirst.LoadingScreen or Workspace; DevPlayLock nil as attribute and as instance; no SeasonClockOffset; no AgentHelpers. 53 scripts, sum 114,096,830,196, 0 differences. ReplicatedFirst holds LoadingScreen, LoadingBackdrop, LoadingGui. Nothing was saved or published; the only writes were ServerStorage attributes and LoadingScreen's DevLoadingIgnoreLoaded, all removed again.
CAPTURES: 2 frames, 0.5 MB, T-Interactive/games/giant-pumpkin/reports/v2/178-bootcheck-captures/ (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\178-bootcheck-captures\). My probes are in my scratchpad (pt178), not in the repo.

ISSUES FOUND: 0

Notes for the buglist, not issues: (1) during the first second or so of the fade the HUD is clickable under a curtain that is still 85-95% opaque (the Bag, as the brief asks); that is the HUD working as designed and is buglist #93's territory. (2) The far-right trees and corn still arrive in the first second or two after the curtain (capture 02; buglist #92, accepted).

WAITING ON AIDEN:
- None

VERDICT: PASS
