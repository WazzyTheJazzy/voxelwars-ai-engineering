=== REVIEW REPORT ===
Cycle: VoxelWars polish round, slice 3 (UI motion)
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704, per the scripter's report)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-ui-motion.md
Architecture: plan floofy-wobbling-hamming.md, slice 3; T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Task: review the slice against base d095beb, uncommitted tree, mirror stamped 2026-11-05T00:18:30Z
Scope: MEDIUM — every changed game line in Theme, Config, UI, UIKit, MetaUI, ItemShop, TrainingPanel, MatchHud, RewardFx, WalletDisplay and Icon3D, with UIKit's new section read in full; 9 integration points checked (Rewards' scale uses, Icon3D's mount and release, FitTree, sync3D, wirePanels, ClientMain's gating, Main.server's harness gate, the saved GUI tree, Theme's rows); out of scope: the numbers and the look (Aiden's), the stills, and TrainingProbe and TrainingHarness beyond their gating and parts of C95, C97 and C98
Completeness: every in-scope changed line read. Of MetaUI, TrainingPanel and ItemShop I read the changed areas and what they call, not the whole files.
Play session: none started. Studio stayed in Edit. I made one state read and two read-only chunks on StarterGui, which assign nothing. No code ran in play, so the passes in the scripter's report are its claims.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit's handlers:0 is buglist #21. By hand: the game code adds no remote and no handler. The only new OnServerEvent connection is tUiWatch in TrainingHarness, and the harness folder is required only under Config.IsStudio (Main.server:160).

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Clicking the tab you are already on replays the cross-fade and the pop
Location: Controllers.MetaUI:724, 795, 1101; Controllers.ItemShop:88-102; Controllers.TrainingPanel:395-398   (mirror: same names under src-mirror/StarterPlayer/StarterPlayerScripts/Controllers)
Expected: the plan: lists pop "only on open or tab change, never on a refresh". A press on the current tab changes nothing.
Actual: every handler moves the list whether or not the tab changed. The old cards fade over identical new ones and the first 12 pop again. Nothing ends stuck and no state is wrong.
Impact: a visible twitch on a repeat click. C97 doesn't cover it.
Fix: luau-scripter — move the list only when the tab changed. The sound, the remote and the render stay as they are. With Polish off renderTab does what today's handlers do, because renderMoving is then only a render.
MetaUI, current code (line 724; 795 and 1101 have the same shape):
```lua
				onActivated(chip, function()
					lockerSection = section
					sound("UiTab")
					renderMoving("LockerPanel", "tab")
				end)
```
```lua
				onActivated(tab, function()
					lockerSlot = slot
					sound("UiTab")
					renderMoving("LockerPanel", "tab")
				end)
```
```lua
				onActivated(tab, function()
					indexPage = pageId
					sound("UiTab")
					Net.Get("Index_MarkSeen"):FireServer(pageId)
					renderMoving("IndexPanel", "tab")
				end)
```
MetaUI, replacement. Add this straight after renderMoving's `end` (line 448):
```lua
-- A tab's press. The same tab again is a refresh, so only a real change moves the list.
local function renderTab(name: string, changed: boolean)
	if changed then
		renderMoving(name, "tab")
	else
		local render = renderers[name]
		if render then
			render()
		end
	end
end
```
And the three handlers:
```lua
				onActivated(chip, function()
					local changed = lockerSection ~= section
					lockerSection = section
					sound("UiTab")
					renderTab("LockerPanel", changed)
				end)
```
```lua
				onActivated(tab, function()
					local changed = lockerSlot ~= slot
					lockerSlot = slot
					sound("UiTab")
					renderTab("LockerPanel", changed)
				end)
```
```lua
				onActivated(tab, function()
					local changed = indexPage ~= pageId
					indexPage = pageId
					sound("UiTab")
					Net.Get("Index_MarkSeen"):FireServer(pageId)
					renderTab("IndexPanel", changed)
				end)
```
ItemShop, current code:
```lua
			tab.Activated:Connect(function()
				category = name
				Sfx.Play("UiTab")
				local panel = gui and gui:FindFirstChild("Panel")
				local grid = panel and panel:FindFirstChild("Grid")
				if grid and grid:IsA("GuiObject") then
					UIKit.GhostCards(
						grid,
						UIKit.Cards(grid, CELL_PREFIXES),
						if Icon3D then Icon3D.ReleaseTree else nil
					)
				end
				render()
				popCells()
			end)
```
ItemShop, replacement:
```lua
			tab.Activated:Connect(function()
				local changed = category ~= name
				category = name
				Sfx.Play("UiTab")
				local panel = gui and gui:FindFirstChild("Panel")
				local grid = panel and panel:FindFirstChild("Grid")
				if changed and grid and grid:IsA("GuiObject") then
					UIKit.GhostCards(
						grid,
						UIKit.Cards(grid, CELL_PREFIXES),
						if Icon3D then Icon3D.ReleaseTree else nil
					)
				end
				render()
				if changed then
					popCells()
				end
			end)
```
TrainingPanel, current code:
```lua
		local press = function()
			Sfx.Play("UiTab")
			showTab(tab.Name, true)
		end
```
TrainingPanel, replacement (a reopen still pops, because setOpen passes true itself):
```lua
		local press = function()
			Sfx.Play("UiTab")
			showTab(tab.Name, tabOpen ~= tab.Name)
		end
```

#2 [LOW]: A scroll during the underline's slide can leave it off its tab
Location: Controllers.UIKit:1506-1514, 1553-1558, 1600-1608   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/UIKit.luau:1553)
Expected: rule 3, nothing ends off position.
Actual: placeLine's direct write doesn't stop a slide already running. Press a tab in a scrolled strip (Locker's Tabs, Index's Pages), then scroll within .16 s: the CanvasPosition signal writes the right place, and the running tween then carries the line to the place worked out before the scroll. A window resize in that time does the same.
Impact: the underline sits off its tab by the scrolled distance until the next scroll, resize or tab change. It takes a press and a scroll inside .16 s, and it is only a line. Read, not run.
Fix: luau-scripter — keep the slide in the bar and stop it before either kind of placement.
Current code:
```lua
type TabBar = {
	Rail: Frame,
	Line: Frame,
	Tab: GuiObject?,
	TabName: string?,
	Placed: boolean,
	Queued: boolean,
	Seen: Vector2,
}
```
```lua
	if slide and bar.Placed and not UIKit.Reduced() then
		play(bar.Line, motionInfo(Theme.Motion.TabSlide), goal)
	else
		bar.Line.Position = goal.Position
		bar.Line.Size = goal.Size
	end
```
```lua
	local bar: TabBar = {
		Rail = rail,
		Line = line,
		Tab = nil,
		TabName = nil,
		Placed = false,
		Queued = false,
		Seen = Vector2.zero,
	}
```
Replacement code (complete blocks, paste as-is):
```lua
type TabBar = {
	Rail: Frame,
	Line: Frame,
	Tab: GuiObject?,
	TabName: string?,
	Placed: boolean,
	Queued: boolean,
	Seen: Vector2,
	Slide: Tween?,
}
```
```lua
	local running = bar.Slide
	if running then
		bar.Slide = nil
		running:Cancel()
	end
	if slide and bar.Placed and not UIKit.Reduced() then
		bar.Slide = play(bar.Line, motionInfo(Theme.Motion.TabSlide), goal)
	else
		bar.Line.Position = goal.Position
		bar.Line.Size = goal.Size
	end
```
```lua
	local bar: TabBar = {
		Rail = rail,
		Line = line,
		Tab = nil,
		TabName = nil,
		Placed = false,
		Queued = false,
		Seen = Vector2.zero,
		Slide = nil,
	}
```

KID SAFETY:
- Paid grants: not touched. No change in ReceiptService or PassService. The Shop's Buy buttons still only prompt.
- ProcessReceipt count: 1, ReceiptService:74.
- PolicyService: not touched. The Shop's hiding of passes and offers still runs in renderOffers on the cards themselves.
- Free text between players: none. No TextBox added.
- Client-supplied amount/reward/position/outcome: none. No remote and no payload changed.

VERIFIED CORRECT:
- Rule 1, a tween never decides state. openPanel, onModal, TouchControlsEnabled, sounds and remotes all happen in the same call as before, ahead of any motion. The state readers moved off the screen: ItemShop reads shopOpen, TrainingPanel panelOpen, WalletDisplay skips a leaving panel, and sync3D keeps a leaving panel's 3D until panelGone. A grep finds no other reader of panel.Visible or the shop's Enabled as state.
- Rule 2, dead on close. killTree runs in the same call as the close. Panel buttons act through Activated, which Active false stops, and the only MouseButton1 connection is BindPress, which checks Active. The only other writers of Active are in Rewards and MatchCamera, on other guis, and SetButtonState is remembered through deadGuis. Reopening in the leave cancels the tweens, the timer (token) and OnHidden and revives the tree, and it turns around from where it is. The same holds for the Scrim and the Item Shop's gone(). Tweens: cancelTweens on each panel, and a later tween replaces an earlier one on the same property.
- Rule 3, nothing stuck. Panels end in poseRest or finishLeave on a token; banners in SlideIn, gone or SlideStop; fills on their last ratio. Hover is cleared by the watch (not shown, leaving, mouse off, covered), by close, by tab, and on Destroying, and RestZ is restored in setHover. finishStagger puts every card on its record's goal. Issue #2 is the one drift I found.
- Rule 4. Read from the saved tree: no panel, banner, KillFeed, Tabs, Pages, HeadSections, ItemGrid, IndexGrid or Grid has a layout in its parent. TrainingPanel's strip and Body parents have none either. So every Position tween, rail and ghost is outside a layout. The feed's tween is on the frame holding the layout. Hover and pop skip list children.
- Rule 5. Hover's Heartbeat exists only while something is hovered; the fade timers are one-shot; PLAY's beat is the one standing tween, and syncPlayPulse uses the same conditions as root.Enabled plus panel, reveal and queue. It is called from closePanels, openPanelNamed, renderHud and setRevealOpen, and setCutsceneHidden and onModeChanged reach it through renderHud. The cutscene still takes banners back: bannerShown goes to the front of the queue, and SlideStop hides one on its way up.
- Rule 6, Polish off, each path you named:
  BindPress: same UIScale, same rest captured at the bind (nothing else calls liftOf with the switch off), same targets, same TweenInfo object (motionInfo returns row.Info at slowdown 1), same Reduced read. No difference.
  SetButtonState: deadGuis is always empty, because killTree is only reached past Polish guards. No difference.
  RewardFx: IsReducedMotion and Pop read the same values. No difference.
  closePanels: the one reordering is openPanel = nil ahead of the Visible writes and sync3D(nil), and nothing in between reads it. onModal, sound and touch run in the same order. No difference.
  renderMoving: a render, then a guarded no-op. fadeOldCards builds a list and GhostCards returns at once. No difference.
  ItemShop: shopOpen matches Enabled, since the saved gui starts false and setOpen is its only writer. No difference. The tab handler's UIKit.Cards only reads.
  TrainingPanel: not loaded with Polish off (ClientMain:138). The question doesn't arise.
  WalletDisplay.TargetFor: IsLeaving is false for every panel. No difference. UIKit was already loaded.
  Icon3D.takeSlot: only loads with Voxel3D. With it on, the viewport is parented before Visible and color are set, all in one frame; the only change is that a locked pool slot is now skipped instead of raising.
  UI.FitText: the block is behind POLISH, and the added argument goes unused. No difference.
  UIKit.Reduced: the Studio overrides are false, so it reads the setting as before.
  Also read: showFor's SlideOut is Visible = false; SlideStop has no record and returns; setCutsceneHidden's new loop is safe with moments nil; MatchHud's hotbar, renderXp and PushDown; setFill; Theme and Config rows (Theme.Motion has no duplicate keys and nothing iterates it; the UiHover row is under Polish). No new module loads: MetaUI's RewardFx and WalletDisplay's UIKit were already loaded by others. So nothing differs with the switch off.
- One UIScale record per gui: no gui today has both a record and someone else writing its scale. RewardFx.ScaleOf reaches badges and Count labels (HUD Frames and labels, with no KitPress and no card prefix) and Moments' crate, item, name, rarity, refund, banners and titles. Moments is not hover-bound, and popIn's targets are labels. The Badge's UIScale is its own, not its button's. Reveal buttons have a press record from Init at Rest 1, and Pop ends at 1 too, so they agree. MatchHud's SelectScale is outside the hover roots and changes nothing against today.
- What Rest captures: there are no saved UIScales in HubHud, HubPanels, Moments or ItemShop (read from Studio), so the first sight creates one at 1 or finds one left at 1. The risky order, Stagger seeing a kit button before its deferred BindPress, is safe: BindPress gets the same record, where the old code would have taken .8 as rest. Clones come from Templates, which never animate. The hazard is only a future one: a Pop or Bump on a card or kit button in its first moments, before any lift exists, would capture a mid-Pop Rest for good. Worth knowing before anyone adds such a call.
- A stagger's delayed tweens. Hover or press in the delay: whichever way the engine resolves a delayed tween against a later one, nothing sticks, because the stagger's goal is Rest and leaving settles to Rest. At worst a hovered card lands unlifted until the mouse leaves. The stale-goal case needs a hover already on when Stagger is called, and hover is cleared on close and cards are rebuilt or hidden before an open, so I found no way to it. Refresh: a rebuild destroys the cards and the new ones sit at 1; an in-place refresh leaves the tweens alone. Close: finishStagger cancels and sets every card. Reopen and tab: Stagger starts with finishStagger on the same owner, and the end timer checks the run.
- Timers against destroyed things. Writes to destroyed instances are harmless, and reviveTree's Active and Modal writes on destroyed cards are too. endGhost checks Parent. A fast second tab change ends the old ghost (icons released first), and its timer then finds nothing to do. deadGuis entries are cleared by whichever tree saved them, and killTree skips anything already saved, so a panel close over a ghost doesn't double-save. The Training page ghost: PageBack would throw if a page were destroyed mid-fade, but tab.Frame lives for the session and Body with it, so no path does. A close or reopen in the fade is handled by showTab's PageBack, and a late timer checks its token.
- The Shop's Slot_ wrapper. Every lookup is recursive (renderOffers:896-923, renderers.ShopPanel, wirePanels:1236-1263), and every child lookup is on the card itself, so those still work. Nothing sets those cards' Size, LayoutOrder or Parent. Visible is mirrored to the slot, and that is the only property written later. wirePanels (with its Sample removal) runs before the wrap, so a wrapped card is never destroyed and leaves no empty slot. Saved cards have AutomaticSize None and one UIAspectRatioConstraint, which moves to the slot, and nothing reads it. Theme's FlatPrefixes "Slot_" is about icon keys, not these frames.
- Hidden paths. Panel opened while cutsceneHidden: refused at line 456, as today. Closed under a cutscene (a match start): the leave runs while disabled, onModal keeps the cutscene's answer, and the timers finish regardless. Cutscene in mid-open or mid-leave: same timers, and panelGone's BindTree is idempotent (Mount returns for the same key) and only runs for the panel that stays open. revealOpen: onModal unchanged, pulse off. Match starting mid-leave: closePanels finds it Leaving, HUD and pulse go at once, and the leave ends by itself; a panel mid-open is closed from where it is. Respawn with the Item Shop leaving: shopOpen is already false, so CharacterAdded leaves it alone and gone() still runs. Reduced with one panel replacing another calls sync3D with the old name for a moment, and line 499 corrects it in the same call.
- Studio-only hooks. _SetSlowdown, _SetReduced, _SetTouch, _Break, _EnterHover and _Settle assert RunService:IsStudio(). MetaUI._Test asserts Config.IsStudio. TrainingProbe needs IS_STUDIO and asserts it. CutsceneProbe's wrappers are under Config.IsStudio. The defaults they change (slowdown 1, forcedReduced, forcedTouch, broken, refreshStaggers) stay at rest on a live client. MetaUI.Close, ItemShop._Close, ItemShop.IsOpen and the debug readers have no guard, but they are client functions with no remote in reach, and they do what a player's own Q does. Nothing reaches a server, and no remote was added.
- Leaks. lifts, hoverBinds, pressHandles and fills clear on Destroying; panelStates, scrimStates, slides, tabBars and ghosts are keyed by saved guis or removed at the end; fitSeen is weak. BindHoverTree connects once per root.
- Hand audit of the checks: C95's marks include its own proof that the open panel's click lands first, and it counts on the server. C97 interrupts a real pop and fails if nothing was mid-pop. C98 reads Position against rest. Both C97 and C98 run with slowdown, which only stretches the same rows. They prove what they claim for what they exercise; neither issue above is in them.
- Not confirmed: nothing was run by me. Also: how the engine resolves a delayed tween against a later one (both outcomes are read above); gamepad selection on a dead button (scripter's issue #2); phones. takeSlot's loop relies on a new slot always taking a parent, which I believe but haven't run; if that were ever false, it would spin creating slots. isCovered passes mouseFor's point to GetGuiObjectsAtPosition, which as I recall wants the inset removed: right today, since the saved roots and TrainingHud all have IgnoreGuiInset false, but a future root with it true would ask the wrong point. The scripter's feel notes (the leave's hard end, PLAY's peak near the class strip, the plain underline) are Aiden's and I didn't judge them.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #2 are independent, and neither has to hold this slice. Re-mirror and re-run mirror-gate after either.

VERDICT: PASS
