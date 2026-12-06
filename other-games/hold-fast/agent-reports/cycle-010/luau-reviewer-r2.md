=== REVIEW REPORT ===
Cycle: 10
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-010/luau-reviewer-r2.md
Architecture: gamemaster/architecture.md (M3 Customize revision)
Task: review round 2 (FOCUSED re-review of fix round 1). It covers:
- the HudController startup load gate (client #1);
- TutorialPanel hidden in Edit (client #2);
- Main devRejoin's early return (data reviewer LOW #1).
Scope: FOCUSED — the two changed hunks and the Edit property, read in context, with 7 integration points checked (listed under VERIFIED CORRECT).
- HudController 1452-1493 (to the last line), the DataState branch 1283-1297, refreshCompass, refreshHelm/refreshCannonPanel placement, and the local count.
- Main 296-399 (to the last line), including runDevOp and onDevInvoke.
- Out of scope: everything else is byte-identical to round 1, where it was reviewed. ShipwrightController 2810557282, ShipVisuals 1779550398 and GuideView 4214399705 are unchanged in Studio.
Completeness: every in-scope hunk read with its context to the script's last line (HudController 1493/1493, Main 399/399). Studio's djb2 equals mirror 10b / f7fd9fe: HudController 199740849, Main 2610664347.
Play session: none (get_studio_state: Edit only); Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-fix1.json: 31 files, blocking 0, findings []. remote-audit 0 (4/4), exploit-lint 0, content-lint 0, schema-guard 0 (v1), selene 0, stylua 0. Nothing to judge.

ROUND 1 FIXES, judged:
- client #1 [MEDIUM] (HudController startup refreshTutorial bypassing the load gate): FIXED.
  - HudController:1459-1462 is the round-1 replacement block, verbatim: three comment lines, then `onPlayerAttribute("DataState")`, followed by the unchanged `refreshHelm()` and `refreshCannonPanel()` (1463-1464).
  - The git diff f2dec81..f7fd9fe shows only that hunk.
- client #2 [LOW] (TutorialPanel Visible in Edit): FIXED. An Edit read gives `StarterGui.ShipHud.TutorialPanel.Visible = false`.
  - Line 104's runtime hide stays.
  - No other script reads TutorialPanel (repo grep: only HudController and a Balance comment).
- data LOW #1 (devRejoin carries on after the player left): FIXED. Main:310-313 reads:

  ```lua
  leave(player, true)
  if player.Parent ~= Players then
  	return "left"
  end
  ```

  This is the data reviewer's block without its comment.
  - `Players` is Main's service local (used at 394-396).
  - The function's `: string` return type holds.
  - runDevOp (297-305) still clears `_devBusy[player]` after the early return.
  - onPlayerRemoving has already cleared `_joined` and `_characterAdded` and run its own leave. The early return therefore skips only the re-bind, the seed and join, which is the point of the fix.

Side effects the Game Master asked about:
- New player's "1/8" at Ready: unaffected.
  - The HUD starts before Ready (DataState nil or "Loading"): the startup call hides and returns (1287-1290). The later Ready edge runs the unchanged branch. `TutorialComplete ~= true` leads to refreshTutorial, which shows 1/8.
  - The HUD starts after Ready: the startup call takes the same branch at once and shows 1/8.
  - The Edit `Visible = false` does not matter, because refreshTutorial writes `Visible = true` (510).
  - The scripter's fresh-player sample read Visible=true, "1/8" at DataState Ready.
- Loading->Ready edge: unchanged. AttributeChanged is connected at 1442, before the startup call.
  - An edge after connection runs the same branch.
  - The branch derives the panel only from the current attributes, so a second evaluation is idempotent.
- Unsaved path: unchanged. dataLoaded() counts "Unsaved" (348-351).
  - After a failed load, TutorialService starts a fresh tutorial (progress nil), and the startup call or the edge shows 1/8.
  - A mid-session Ready -> Unsaved (markLost) still runs the unchanged branch.
- refreshHelm and refreshCannonPanel order: unchanged, and they still run second and third.
  - The only extra work the startup call does is refreshCompass() in the loaded branch. refreshCompass reads `_ownShip` (set by the onShipAdded loop at 1456-1458), isAboardOwnShip, CourseComplete, fightRunning() and `_cannon.inSparring`.
  - None of those is written by refreshHelm or refreshCannonPanel, and refreshCompass runs again at 1466. So its earlier call changes nothing.
  - refreshTutorial never touches the helm or cannon state.
- Two-local budget: unchanged. The fix is comments plus one call statement.
  - `^local ` lines: a3358e8 159, f2dec81 161, f7fd9fe 161.
  - The only M3 top-level locals are still `_shipwright` (345) and `dataLoaded` (348). GuideView is unchanged (4214399705).

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Record the as-built client refinements in the blueprint (carried from round 1 #3)
Location: gamemaster/architecture.md 2125 (ShipVisuals M3), 2586-2618 (ShipwrightController Sending/Preview/Beacon), 3843 (UI Brief ShipPreview), 1471-1474 (HudController load gate)
Expected: the blueprint describes the code.   Actual: five correct deviations are unrecorded:
- (a) PreviewCamera is made on the client.
- (b) The restore test is "no DataState change handled between the flag's handler and a task.defer after it", in ShipVisuals (+1 top-level local `_dataStateEvents`) and in the ShipwrightController beacon hold.
- (c) A tap on the equipped tile withdraws that slot's unsent pick.
- (d) The strip list adds Constraint, Sound and BaseScript.
- (e) HudController's first refresh runs the DataState branch; this landed in f7fd9fe.
Impact: a later cycle reviews against stale text.
Fix: architect — amend those lines (text only).

#2 [LOW]: CloseButton "✕" has no glyph in GothamBold (carried from round 1 #4)
Location: StarterGui.ShipwrightGui.Panel.SlotTabs.CloseButton
Expected: a readable close mark.   Actual: a missing-glyph box in the scripter's captures.
Impact: the close tab is recognisable only by its place.
Fix: ui-designer — at step 5, a plain "X" (or a font with U+2715); check ★ and 〰 on the Flag tiles in the same capture.

KID SAFETY:
- Paid grants: no purchases in place. Round 1's place-wide greps for PurchaseFinished, ProcessReceipt and MarketplaceService found 0. Fix round 1 adds no purchase path, and the scripter's HudController greps are 0.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable, no paid random items or trading.
- Free text between players: no TextBox. The fix touches no UI text input.
- Client-supplied amount/reward/position/outcome: none. The fix adds no remote call. HudController's FireServer sites are unchanged, and devRejoin is reachable only through the Studio-only DevHooks BindableFunction (383-392).

VERIFIED CORRECT:
- Security:
  - No remote, handler or grant changed.
  - devRejoin's early return runs before any seed write or join, so a departed player's key is not seeded and not re-locked. DevHooks exists only under `RunService:IsStudio()` (383).
- Data: the data reviewer's cost (one acquire and one unlock write for a departed player in Store mode) is gone. The seed at 318-322 and `join` at 323 now run only for a present player.
- Memory and lifecycle:
  - The early return leaks nothing: runDevOp clears `_devBusy` (300), and onPlayerRemoving has cleared `_joined` and `_characterAdded`.
  - The HudController startup call adds no connection, timer or table.
- Cross-system:
  - onPlayerAttribute is a local declared at 1259, before the call at 1462.
  - The DataState branch (1283-1297) is byte-identical to round 1.
  - The TutorialPanel Edit property has no other reader.
- Conventions: `--!strict` stays line 1 of both scripts. No new locals, no magic numbers, and the comment explains the gate.
- Not confirmed by me (static review; I did not start play): the scripter's runtime evidence.
  - Seeded tutorialComplete + fightComplete: 40 of 40 samples Visible=false, with DataState already Ready at the first sample, so the static path was exercised.
  - Fresh player: Visible=true "1/8" at Ready.
  - Both are consistent with the code read above.

WAITING ON AIDEN:
- None

FIX ORDER: n/a (only LOW items remain: #1 for the architect, #2 for the ui-designer at step 5)

VERDICT: PASS
