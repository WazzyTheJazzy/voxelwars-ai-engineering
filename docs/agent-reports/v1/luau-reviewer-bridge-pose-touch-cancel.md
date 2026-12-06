<!-- Filed by the Game Master, 2026-11-10, from workflow wf_1d18de5b-d0b (review lens touch-cancel). The agent could not write report files; the text below is its returned result, verbatim. -->

## VERDICT: PASS

## FINDINGS

### L1-residual [LOW] StarterPlayer.StarterPlayerScripts.Controllers.TouchActions:232-237 (press, the UserInputState Watch) and :243-260 (onInputEnded); header :15-17. Interact: add after TouchCancel at :1076-1082; header :28-30. Mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/TouchActions.luau (Studio is 4 scripts ahead of the mirror at ecd29008). Studio bytes and djb2 equal the scripter's work copies: TouchActions 14938/3337673937, Interact 41495/4195746017.

L1 is only partly closed. A hide and WindowFocusReleased now cancel a drawn bow in either handler order, but a cancelled touch still shoots it. The press Watch treats UserInputState.Cancel like End and calls release(row). That runs send(row,false), then Interact.TouchPrimary(false) (touchPrimary is still true), then primaryUp, then releaseDraw, which fires Combat_Shoot when the draw was confirmed at least MinDrawSeconds ago. onInputEnded goes the same way if InputEnded arrives for the cancelled touch. The original L1 (luau-reviewer-controls-correctness.md) listed 'a touch is cancelled' with the press Watch among its triggers, and the lens requires it, but the L1 replacement code only covered releaseAll. On a phone being backgrounded, the order of the touch's Cancel and WindowFocusReleased decides whether an arrow flies. The severity stays LOW, as L1 was rated: one unintended arrow at the crosshair, touch only, the server still validates the shot, and no exploit. The Game Master should not move L1 to FIXED until this is applied.

Fix:

luau-scripter: route a cancelled Action touch through a draw cancel before release. Both drafts are proved Selene 0.29.0 0/0/0 and StyLua 2.5.2 clean on exact copies at C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review\patched\.

(1) Interact: insert directly above the line `-- What a check can read: the touch presses and the bridge assist.`:
```lua
-- The system took the Action thumb's touch (TouchActions saw UserInputState.Cancel): that thumb lets go and a draw is
-- cancelled, never shot. A thumb on Use keeps its hold.
function Interact.TouchPrimaryCancel()
	if touchPrimary then
		touchPrimary = false
		lmbDown = false
		endDraw()
	end
end
```
(2) TouchActions: insert directly above `-- A finger (or, with touch forced in Studio, the mouse) went down on the button. `input` is nil from a check.`:
```lua
-- The finger on `row` is done. Lifted (End), it lets go as the mouse button's release does, which shoots a drawn bow.
-- Taken by the system (Cancel: an OS gesture, the app sent to the background), it never chose to let go, so a draw
-- is cancelled first, never shot, as a hide or a lost focus does.
local function finish(row: Row, input: InputObject)
	if
		input.UserInputState == Enum.UserInputState.Cancel
		and row.Down
		and row.Name == ACTION
		and interactApi
	then
		interactApi.TouchPrimaryCancel()
	end
	release(row)
end
```
(3) TouchActions press: in the Watch, replace
```lua
			if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
				release(row)
			end
```
with
```lua
			if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
				finish(row, input)
			end
```
(4) TouchActions onInputEnded: replace
```lua
			)
		then
			release(row)
		end
```
with
```lua
			)
		then
			finish(row, input)
		end
```
This string appears once in the file.
(5) Headers. TouchActions:15-17: say that a cancelled touch, a lost focus and hiding all cancel a drawn bow (Interact.TouchPrimaryCancel and Interact.TouchCancel), never shoot it. Interact:28-30: name TouchPrimaryCancel next to TouchCancel.

After the fix, the following release(row) calls TouchPrimary(false) with touchPrimary already false, so it only resets the button. A later InputEnded for the same input finds row.Down false. Use needs no change: a touch secondaryUp never places, because pressFree is false for touch. Proof: Studio cannot produce a touch Cancel, so this needs Aiden's phone. Draw past MinDrawSeconds, then pull down the notification shade or make the home gesture. The server should log Combat_BowDraw false and no Combat_Shoot.

## VERIFIED CORRECT

Lens: touch-cancel (L1). I re-listed Studio bdf0a278-d263-42d3-86b0-806352972559 (VoxelWars, 102398406188704) and the id was unchanged. get_studio_state showed Edit only before and after. I started no play session and created nothing; my only execute_luau was a read-only hash chunk.

Build identity: Studio Interact is 41495 bytes, djb2 4195746017, 1177 lines. TouchActions is 14938 bytes, djb2 3337673937, 455 lines. Both equal the scripter's work copies byte for byte. The before copies equal src-mirror at c858101e/ecd29008 (cmp). I diffed both and read TouchActions in full, plus Interact 1-400 and 650-1177. That covers every touch, draw, focus, update and Init line.

Lint: the vendored Selene 0.29.0 (std roblox) gives 0 errors, 0 warnings and 0 parse errors on exact copies of both scripts. StyLua 2.5.2 --check with the game's stylua.toml is clean.

- **Hide.** All four triggers go through apply(), which runs releaseAll() when shouldShow() is false. The triggers are Mode cleared (the Mode attribute signal), CutsceneHidden (the HIDDEN_ATTRIBUTE signal), TouchControlsEnabled off (the GuiService signal; ChestCutscene:614 and MetaUI:592/1549 set it) and the modal (SetModal). releaseAll() calls interactApi.TouchCancel() first. TouchCancel (Interact:1076-1082) clears touchPrimary and touchSecondary, clears lmbDown and rmbDown, and calls endDraw(), which fires Combat_BowDraw(false) only if a draw exists. After that, release(row) calls TouchPrimary(false) with touchPrimary false, so it is a no-op and only resets the button's look. The shooting path (primaryUp then releaseDraw) is unreachable from a hide.
  - Modal, either order: ClientMain applyModal:106-109 calls Interact.SetEnabled(false), which runs endDraw and clears the flags, before TouchActions.SetModal. If SetModal ran first, TouchCancel would cancel instead. No shot either way.
  - A hide with two triggers at once (the cutscene sets CutsceneHidden and TouchControlsEnabled): the second apply() finds nothing to do.
- **WindowFocusReleased, either order.** Both onFocusLost (Interact:741-752, connected at :1163) and releaseAll (connected at TouchActions:439) are connected.
  - Order A, onFocusLost first: BOW_PATH sets lmbDown false and endDraw fires false once; the touch branch's endDraw is then a no-op; releaseAll's TouchCancel finds no flags set; release only resets the look.
  - Order B, releaseAll first: TouchCancel fires false once; onFocusLost's two endDraw calls are no-ops.
  - Either way, BowDraw(false) fires exactly once and Combat_Shoot never fires. Before the fix, order B shot.
- **Normal release still shoots.** A lifted finger (End) goes through the Watch or onInputEnded to release(row). That runs send(false), then TouchPrimary(false) with touchPrimary true, then primaryUp and releaseDraw, which shoots when ConfirmedAt is at least MinDrawSeconds old. That path is unchanged. release() is idempotent: the Watch disconnects, the next call returns early on row.Down, and Run "Press" false uses the same path. This matches the scripter's PROVE 5: BowDraw true, then Combat_Shoot, then "Shoot release".
- **Nothing else changes.**
  - Break hold on a hide: lmbDown is now cleared by TouchCancel instead of primaryUp, and the next update() sets breaking to nil, so the result is the same.
  - drawSpent: it can stay true only while lmbDown is false, its only reader (stepDraw:692-693) needs lmbDown, and every press resets it (primaryDown:1016).
  - Place hold: a touch secondaryUp never places (pressFree is false for touch, secondaryDown(true):1033; it is never set without PLACE_GUARD), so clearing rmbDown in TouchCancel matches.
  - Eat tap and swing tap act on the press only. A shown apply() never calls releaseAll. The bodyIn change adds only `restBoxes = nil` to update() and the Studio-gated _TestStep / _OldBodyIn / _TestBodyIn.
  - The new Run commands are Studio-only (the Run BindableFunction exists only under RunService:IsStudio(), TouchActions:445).
- **Mouse path untouched.** The InputBegan and InputEnded handlers (Interact:1146-1162) and onFocusLost are byte-identical to the before copy. TouchCancel does nothing unless a touch flag is set, so a desktop is unaffected. On a hybrid touchscreen laptop, a hide while a thumb is down now also cancels a mouse-held draw and clears lmbDown. That is the safe direction, and onFocusLost already does it for a lost focus.
- **No double-cancel error.**
  - endDraw is guarded by `if draw`; TouchCancel and TouchPrimary(false) are guarded by flags; releaseAll guards interactApi, which is always set before initialized and the WindowFocusReleased connection (TouchActions.Init:428-439).
  - BOW_PATH off: bowDrawRemote is nil-guarded and draw is never set.
  - TouchCancel is the only new caller (script_grep: TouchActions:215 only). TouchPrimary has no caller other than TouchActions:192.
- **Security.** No remote, handler or payload changed. The fixed path fires only the existing Combat_BowDraw(false). No new tunables. --!strict is on line 1 of both scripts.

## NOT CONFIRMED

- **Cancelled touch in play.** Studio cannot generate a touch with UserInputState.Cancel, and the live Run hook passes input nil, so no Watch is connected. The cancelled-touch path (finding L1-residual) is therefore established by reading only. Whether a real Roblox phone sends Cancel before or after WindowFocusReleased when the app is backgrounded, or Cancel on an OS edge gesture, needs Aiden's phone run. Draw past MinDrawSeconds, then pull down the notification shade or make the home gesture: today the server should log Combat_Shoot (the bug); with the fix it should log only Combat_BowDraw false.
- **WindowFocusReleased in play.** I did not exercise the real signal in either order: a chunk cannot fire it, and I ran no play session because no runtime fact would have changed a finding. The emulation would be TrainingProbe "BowFocusLost" before or after a CutsceneHidden hide with the bow drawn.
- **Hide case and normal release.** The scripter proved these in frame-free play (PROVE 5), and the code agrees; I did not repeat them.
- **Gates and type analysis.** Foreman mirror-gate was not run on this change; the Game Master mirrors and gates after PASS. The Luau type analysis of --!strict was not run: there is no luau-analyze on this machine. This matters for the scripter's JointInstance/WeldConstraint refinement, which is outside this lens.
- **Roblox menu.** GuiService.MenuOpened, the Roblox menu opened by a second finger mid-draw, is not a TouchActions hide trigger. It is outside this lens's list and was not examined.
