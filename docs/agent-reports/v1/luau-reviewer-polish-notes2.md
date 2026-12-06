=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, polish round, notes 2
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (Edit; place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-notes2.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Task: review Aiden's four play notes plus T20: the menu mouse, holding items like Minecraft, one lock on a chest, the swing's end, and the hub-zoom row.
Scope: MEDIUM — the whole game-code diff against 7273987 read. Read around it: Rewards' reveal paths (lines 150-220, 520-890, 1395-1452, 1535-1689), ChestCutscene's start, abort and stop, MetaUI's modal paths, CrateService.open, StatsService.Apply, Meta, ViewModel's stepTop and step, every key of Swing and Mine. Out of scope: the bow's pose, as you asked. TrainingHarness and TrainingProbe searched for live reach only.
Completeness: every changed game script read through its whole diff. I did not re-read the Studio copies: you checked their bytes and hashes against the report.
Play session: not checked. I made no Studio call and no code ran. Everything below is from reading the mirror at 2026-11-04T17:22:56Z, uncommitted.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- The diff touches no Net.Get("X").OnServerEvent handler and adds no remote (#21). The only server changes are the chest's facing and tint in SkyWars, Training and VoxelService, none of it reachable by a client value.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: A roll that lands just after a match starts still opens the reveal in the match
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.Rewards:1409-1410   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau:1409)
Expected: ChestCutscene's rule, "a match never loses its camera or controls to a late roll".   Actual: startReveal has no Mode check. CrateService can fire Roll just before the queue starts the match, and Meta relays it through a BindableEvent, so with both in one packet Mode's handler can run first and find nothing to close. The reveal then opens in the match, and it now also reports open.
Impact: in that race the player has no attacks and a free mouse behind the overlay until they click through it, or for up to 30 s (RevealHoldSeconds). It ends by itself and on this path it never sticks. The race is narrow: a chest opened in the same instant the queue fires. The overlay already took the clicks on live, so the real loss is small, and the new mouse actually lets them reach Nice. I worked this out from the code and did not see it happen.
Fix: luau-scripter — hold the roll for the return, as a reveal cut off by a match already does. This path ships live, and live gets the same fix. Non-blocking.
Current code:
```lua
	if kind == "Roll" then
		startReveal(data, false)
```
Replacement code (complete function or block, paste as-is):
```lua
	if kind == "Roll" then
		if player:GetAttribute("Mode") ~= nil then
			-- A match started under this roll. It waits for the return, like a reveal a match cut off.
			table.insert(missedRolls, data)
			WalletDisplay.Release()
		else
			startReveal(data, false)
		end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74, untouched. No client grant added.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: not applicable, no paid random or trading touched. The crate's server path is unchanged.
- Free text between players: none added. MenuMouse is an empty TextButton with no TextBox.
- Client-supplied amount/reward/position/outcome: none. Chest facing is worked out on the server from its own cells, and no handler's arguments changed.

VERIFIED CORRECT:
- 1. MenuMouse and revealOpen: it cannot stick on into a match, apart from #1's bounded case.
  - Every way a reveal ends reaches setRevealOpen(false), which sits two lines into closeReveal right after `current = nil`: Nice, Wear, the 30 s timer on both paths, Mode being set, and the cutscene's OnAbort on death or a character swap.
  - Replaced reveal: it stays open under the new one, and the old timers no-op on `current == r`.
  - Cutscene error: Stop calls SetHidden(false), which keeps the modal because revealOpen is true. cutsceneFailed then shows the 2D end, and startCutscene's timer still closes it. A throw inside begin returns false, so the storyboard runs with its own timer.
  - Early return in startReveal: it comes before the open.
  - Match starting under a reveal: Rewards.onModeChanged calls closeReveal, and either handler order ends at false, because closePanels and setRevealOpen each OR in the others.
  - Respawn: the cutscene aborts. A 2D reveal runs on to Nice or the timer, in the hub.
  - One unguarded path: a throw in playStoryboard before its task.delay would leave a reveal open in the hub with no timer. I found nothing there that can throw, and a match start would still close it.
  - Nothing clears it early: the three MetaUI writers OR all three states, and ClientMain ORs the four menus.
  - No menu is left out. The clickable controllers are Hud, Hotbar, ItemShop, MatchHud, MetaUI, Rewards and TrainingPanel. Rewards has only Nice and Wear, now covered. Hotbar and MatchHud are match HUD with keys. The rest report already.
  - Live effects: a hidden gui until a menu opens, a free mouse in hub first person, and Interact off during a 2D reveal with no panel, where only hub dummies had any use for it. WaitForChild("PlayerGui") on the boot thread is a brief wait at most.
- 2. ViewModel's rule: no new fault.
  - Focus comes from the root plus a fixed offset, so no clip moves it, which is the fix.
  - Cutscene: cutToStage sets Scriptable and SetHidden(true) in one thread, and Stop restores the camera then clears hidden, so the hidden check always covers it. There is no other Scriptable camera in game code.
  - Over and Third hold 12, so the hand hides.
  - A pull-in to within 1 stud shows the hand, as the old rule did. It is unchanged and cosmetic.
  - LockFirstPerson always reads 0.5, since Popper does not run below its opaque distance, so it does not hide when it should show. Death returns false first.
- 3. Swing and Mine: the restart leaves no vanish and no extra jump. A correction first: only Swing has BlendOut 0; Mine's is 0.08.
  - End of a swing: the last key is zero and the one before it is near zero, so dropping `top` moves the hand by one ordinary step. baseHeld lets the bob back over 0.15 s.
  - Restart at T = 0.2: the item is not rebuilt and FromP is the last pose, so nothing can vanish. Scaled, the first frame moves about 0.19 studs at 60 fps and 0.21 at 26 fps. A swing from rest moves about 0.15 and 0.22, so the restart is the same size as any swing's opening.
  - Mine: release fades over 0.08 s. A finished block gives one frame of IsBreaking false, then a restart from the pose it was in.
  - Combat timing: unchanged. Interact and CombatService are not in the diff, and the attack fires before the local action.
- 4. Chests, Polish off: identical.
  - Blocks requires Theme, and Theme requires nothing, so no cycle.
  - FrontFace is nil, so resolveTextures, SetBlock and BlockCube all take the old paths. The `{ Front = ... }` table reads like nil for every other field. Theme's chest map is the old id.
  - Chest cells and order are the same, and TintChest writes the same Part colour. Normal ids are right: Front -Z, Back +Z, Right +X, Left -X.
  - VW_ChestSide and ChestFront live in Edit, so they need your File > Save. A publish with Polish off does not read them.
- 5. T20: applied exactly as written, with the row. C82 passes.
- 6. Test controls:
  - _OldShowRule is `on and Config.IsStudio`, so it does nothing live, and ViewModel is not loaded with Polish off.
  - MenuMouseOff lives in TrainingProbe, which is required under IS_STUDIO and asserts it. Its new MetaUI and Rewards requires sit behind that.
  - The harness's chest patches run only in Studio, and restore what they change.
- ViewModel's new rows: `VM.ItemScale[def.Tool]` with a nil Tool reads nil safely. Food's and the sword's basis are not degenerate, and the Tool rest row falls through to the default rotation.
- TrainingPanel: Icon3D.Mount's signature matches, and a low-end client keeps the atlas icon.
- Not confirmed:
  - No code ran in this review.
  - #1's ordering rests on deferred signals.
  - Whether the pose matches Minecraft, a real hardware mouse, a phone and a second client are for Aiden, as the builder lists.

WAITING ON AIDEN:
- None

FIX ORDER: #1 at the next touch of Rewards, not blocking.

VERDICT: PASS
