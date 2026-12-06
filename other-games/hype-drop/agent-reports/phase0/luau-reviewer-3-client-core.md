=== REVIEW REPORT ===
Cycle: 1 (HYPE DROP Phase 0; review round 3, client core and HUD scope)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351; PlaceVersion 112+)
Report path: T-Interactive/games/drop/reports/phase0/luau-reviewer-3-client-core.md
Architecture: as in rounds 1-2 — T-Interactive/games/drop/architecture.md (revision 2), amended by reports/06-roblox-architect-rev3-production-plan.md (revision 3) and reports/09-roblox-architect-rev3.1-fit.md (revision 3.1)
Task: Review fix round 2 (luau-scripter-3-client-fix2.md): Client.Panels.fitCanvas for the Gear, Style, Store and Settings lists (roblox-playtester-1 #1, HIGH) and the _overlap settle rule in ClientState.pumpSettings (round-2 #1)
Scope: FOCUSED — 2 changed scripts (ClientState 2,133 lines, Panels 1,063 lines) diffed against round 2's files, every changed hunk read in context; the four live lists' structure checked in Studio; 6 integration points checked. Out of scope: the 28 unchanged scripts (the in-scope ones were re-hashed in Studio and equal round 2).
Completeness: I hashed ClientState and Panels in Studio myself: djb2 4058605208 and 1262897179 at 68,826 and 35,771 B. Those equal the fixer's fix2/src copies, so the diff is of the code Studio runs. The fixer's fix2/before copies equal round 2's mirror (djb2 2702651131 and 1605382032), the diff holds only the intended hunks, and the cited ranges were re-read in Studio with script_read. DropClient, BeatInput, CameraRig, ButtonFeel, Hud, Notify, MusicSync and Sfx still carry round 2's djb2 in Studio.
Play session: none (Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: fitCanvas measures in scaled pixels while CanvasSize is unscaled, so during the PopScale tweens the canvas shrinks and clamps a scrolled list
Location: StarterPlayer.StarterPlayerScripts.Client.Panels:182-200 (mirror after refresh: StarterPlayer/StarterPlayerScripts/Client/Panels.luau:196)
Expected: a list keeps its canvas, and the player's scroll position, through close and reopen.   Actual: each panel's PopScale (a UIScale on the panel, the only UIScale above the lists, 1 at rest) tweens 0.85 → 1 on open and 1 → 0.85 on close. UIListLayout.AbsoluteContentSize carries that factor, but CanvasSize and CanvasPosition are in the List's own unscaled units. So for each tween frame fit() writes a canvas of about 85% (Gear: 1565 instead of 1841 at 0.85), and the ScrollingFrame clamps CanvasPosition to the shorter range. At rest (scale 1) the fit is exact, which is why the play proof read correct numbers.
Impact: A player who scrolled a list near its end (Gear past about 1096 of 1372, Settings past the lineup rows) finds it scrolled up on reopen. It is cosmetic, it never happens under Reduced Motion (no scale tween), and every row stays reachable.
Fix: luau-scripter — divide the measured height by the UIScale factor above the List, so the canvas is the same at every tween step (block below; behaviour at rest is unchanged). Runtime check: scroll the Gear list to its end, close and reopen it; CanvasPosition.Y stays at the end and CanvasSize.Y.Offset stays ceil(content) throughout the open.
Current code:
```lua
-- A panel's List scrolls over all of its rows: its canvas follows the UIListLayout's
-- AbsoluteContentSize (plus the List's own UIPadding, if it ever gets one). AutomaticCanvasSize
-- undercounts rows sized by a UIAspectRatioConstraint (Gear came out 648 of 1840 px), so it is
-- turned off and the canvas is set here whenever the content height changes (rows cloned, a row
-- shown or hidden, a new screen size). An offset is whole pixels, so the height rounds up: a
-- fraction cut off would leave the last row's bottom edge out of reach.
local function fitCanvas(list: ScrollingFrame)
	local layout: UIListLayout = ClientState.need(list, "Layout", "UIListLayout")
	list.AutomaticCanvasSize = Enum.AutomaticSize.None
	local function fit()
		local padding = list:FindFirstChildOfClass("UIPadding")
		local inset = if padding
			then padding.PaddingTop.Offset + padding.PaddingBottom.Offset
			else 0
		list.CanvasSize = UDim2.fromOffset(0, math.ceil(layout.AbsoluteContentSize.Y + inset))
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	fit()
end
```
Replacement code (complete block, paste as-is):
```lua
-- The product of the UIScale factors from object up to its ScreenGui. A panel tweens its PopScale
-- from Ui.PopFromScale to 1 on open (and back on close): Absolute* sizes carry that factor, while
-- CanvasSize and CanvasPosition are in the List's own unscaled units.
local function scaleFactor(object: Instance): number
	local factor = 1
	local current: Instance? = object
	while current and not current:IsA("LayerCollector") do
		local uiScale = current:FindFirstChildOfClass("UIScale")
		if uiScale then
			factor *= uiScale.Scale
		end
		current = current.Parent
	end
	return factor
end

-- A panel's List scrolls over all of its rows: its canvas follows the UIListLayout's
-- AbsoluteContentSize (plus the List's own UIPadding, if it ever gets one). AutomaticCanvasSize
-- undercounts rows sized by a UIAspectRatioConstraint (Gear came out 648 of 1840 px), so it is
-- turned off and the canvas is set here whenever the content height changes (rows cloned, a row
-- shown or hidden, a new screen size). The measured height is divided by the UIScale factor above
-- the List, so the canvas keeps its full height while PopScale tweens and a list scrolled to its
-- end is not clamped on close or reopen. An offset is whole pixels, so the height rounds up: a
-- fraction cut off would leave the last row's bottom edge out of reach.
local function fitCanvas(list: ScrollingFrame)
	local layout: UIListLayout = ClientState.need(list, "Layout", "UIListLayout")
	list.AutomaticCanvasSize = Enum.AutomaticSize.None
	local function fit()
		local factor = scaleFactor(list)
		if factor <= 0 then
			return -- a panel scaled to nothing: keep the last canvas until it scales back
		end
		local padding = list:FindFirstChildOfClass("UIPadding")
		local inset = if padding
			then padding.PaddingTop.Offset + padding.PaddingBottom.Offset
			else 0
		list.CanvasSize =
			UDim2.fromOffset(0, math.ceil(layout.AbsoluteContentSize.Y / factor + inset))
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	fit()
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:464 (unchanged). Panels' Store still only prompts, for rows with a real id (none today), and nothing listens for a purchase finishing.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:464 (unchanged since round 2).
- PolicyService: not applicable. There are no paid random items and no trading (A:120).
- Free text between players: none. This round adds no UI element and no TextBox; fitCanvas only writes AutomaticCanvasSize and CanvasSize.
- Client-supplied amount/reward/position/outcome: none. No send changed: Settings_Set still goes only from ClientState's pump (now ClientState:1218), with the same (settingIndex, valueIndex).

VERIFIED CORRECT:
- Fix 1 (roblox-playtester-1 #1, HIGH) RESOLVED. Panels:182-200 and :1032-1034.
  - The fix covers all four lists the playtester named (Gear, Style, Settings, and Store for when ids arrive). Studio shows each live List with a UIListLayout named "Layout" (so ClientState.need cannot fail init), no UIPadding, VerticalScrollBarInset None, and rows sized {1,0},{0,0} with width-dominant aspect constraints.
  - Changing the canvas height therefore cannot change the content height: no feedback loop. The scrollbar overlays the rows, and the canvas width stays the window width (X 0).
  - The canvas is refreshed on AbsoluteContentSize changes only. That covers rows cloned at init (fitCanvas runs after build), InviteRow shown by checkInvite in start, Store rows (built once at init from static Products ids) and screen resizes. The ceil keeps the last row's bottom pixel in reach.
  - There are four connections, one per list, owned by Panels for the session on lists that live for the session (DropGui ResetOnSpawn false). There is no per-frame cost, apart from the AbsoluteContentSize events during a 0.2-0.35 s PopScale tween (issue #1).
  - The edit-time tree keeps AutomaticCanvasSize Y (the fixer's issue #2), so a structural reader must judge the live PlayerGui copies.
- Fix 2 (round-2 #1, LOW) RESOLVED. ClientState:1166-1225 is round 2's block verbatim: _overlap is declared and cleared in clearWanted, `echoed` is the settle rule, and _overlap is set at each send. requestSetting is unchanged.
  - Single change: settles on its first echo, as before.
  - "On, Off, On": setting() keeps returning On until SendAckSeconds after the second send.
  - Refused send: retried after the window, which clears the overlap.
  - Retries exhausted: dropped and reverted.
- Round-2 #2 (YouLabel TextScaled) RESOLVED by ui-designer-1 (p0-u1-2). Studio reads YouLabel TextScaled false, TextWrapped false, TextSize 20, and YouTag keeps its 72x30 Offset.
- The fixer's play proof without rendering is acceptable for this fix.
  - Its claim: the panels were shown by setting Visible and PopScale from a Client chunk, because Studio rendered nothing (viewport 1x1) and injected input never reached the client.
  - fitCanvas is wired at init and reacts to the layout however a panel becomes visible. openPanel only adds the PopScale tween and a refresh; it is unchanged since run 5's sandbox tests and is still the walkthrough's path.
  - The numbers it read fit the rule: canvas = ceil(content), and the last rows were fully in the window at the maximum scroll position.
  - Still owed by a rendering session (computer-player / playtester): open GEAR, STYLE and SETTINGS through their buttons, scroll with the wheel or a drag, check issue #1's reopen, and repeat at 844x390 (the fix does not depend on the viewport, but phones were never measured). Waking the display is the Game Master's step (luau-notes KNOWN GOTCHAS, "Studio can stop rendering").
- Security, data, lifecycle and conventions:
  - No remote, listener or DataStore call changed. Panels still fires nothing and still is the only setPanel caller (Panels:603, :629).
  - Both files have --!strict as line 1.
  - The new code reads only the layout's measured size, UIPadding offsets and Ui.SendAckSeconds (no new tunables). Selene and StyLua are clean per the fixer's full-mirror gate preview.
- Not confirmed:
  - The fresh mirror-gate run is still in progress (the Game Master will send its findings; the scratch preview of this exact pair passed).
  - The runtime checks listed above.

WAITING ON AIDEN:
- None

FIX ORDER: #1 (one Panels block) at the scripter's next touch of Panels; it does not block the cycle.

VERDICT: PASS
