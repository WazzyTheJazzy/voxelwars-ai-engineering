=== GAME MASTER STEP 4b (cycle 12 Charts, Build Order "Charts (cycle 12)" step 4b) ===
2026-09-29, Studio c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST). Memory store; seed S with today=20725 (DayMod 1, so today's spot is Dig3 at (-399, 6.75, -723)).

Transports used: AgentControl.teleport (the Game Master's), the Camera yaw snippet's world-target variant, the Fight recorder, and DevHooks Rejoin with S (three times). ChartPrompt was triggered on the Client with InputHoldBegin/End. Captures were taken with T-Interactive/tools/capture-studio.ps1 (PrintWindow). The recorder was armed after the first join, so the first ChartReady came before it. The step's fallback ran: Rejoin with S, with a background burst capture (scratch burst.ps1, one frame every ~0.5 s) instead of 1 s polling, because the toast lasts 3 s.

1. Helpers installed (scripts/build-install.mjs; byte-identical to cycle 11's chunk). AgentHelpers held GameStateBridge (10061 B) and AgentControl (5242 B).
2. DevSeedJson = S (today 20725). The recorder was armed after start: `recorder armed, run 1 toast=true fire=true counter=true`.
3. Toast: Rejoin with S at 673.41 (server time); the recorder logged `ChartReady:nil@1790684681.49`, 8.08 s later (spec 8 ± 1), with no second ChartReady.
   - c12-toast-ready.png is the burst frame at 682.66: "A treasure map is waiting at the board! 🗺" in the Toast. The 🗺 renders.
4. Board from HarborSpawn: the yaw variant toward (10, 8, 222) read `yawToTarget=0.0 pitch=15.0`.
   - At yaw 0 the character stands between the camera and the Board (the camera orbits the head), so the ChartGui text is hidden: c12-board-spawn-yaw0.png.
   - c12-board-spawn.png uses the same variant aimed at (10, 8, 230) (the Board 33.7° off-centre). It shows the map-glyph beacon over the board and the ChartGui text. c12-board-zoom.png enlarges the board.
   - Board text: "🏝 Treasure Isle" / "🧰 Chart chest · 150 🟡". FINDING (LOW, #41): ChestLabel wraps, so the 🟡 sits alone on a second line. TextScaled + TextWrapped at 180 x 42.5 px; the one-line text is 290 px wide at 30 px. It stays readable. Owner: world-builder (ChartGui is in Workspace, outside the ui-designer's scope).
5. Take prompt: teleport to (6, 7.5, 222) (AgentControl adds +3), variant toward (10, 8, 222): `yawToTarget=0.0`.
   - ChartPrompt Enabled=true, ActionText "🗺 Take map", ObjectText "Chart chest · 150 🟡". ActionButton reads "🗺 Take map".
   - c12-board-prompt.png: the engine prompt ("E", "Chart chest · 150 🟡", "🗺 Take map"), the ActionButton "🗺 Take map", and the 🗺 beacon above the board.
6. Take: `state=Held spot=Dig3`. The recorder logged `ChartTaken:nil`, then `toast:Map taken! Sail to the X 🏝`.
7. X over the isle: teleport to (-380, 9, -710), 3 s wait, variant toward the mound (-399, 6.8, -723).
   - FINDING (HIGH, #40): the X does not draw. The client reads say it should: `beacon=true glyph=X color=ff3b6b stroke=true`, pointPos (-399, 10.75, -723), which WorldToViewportPoint places on screen at (662, 322). But `Glyph.TextBounds` reads 0, 0 and nothing is drawn (c12-x-isle.png, c12-x-isle-missing-zoom.png).
   - Diagnosis (client-only experiments in the play session; no game source touched):
     - Toggling ChartBeacon.Enabled off and on does not bring it back. The anchor is not stale, and a 🎨 ShipwrightBeacon still draws toward the harbor.
     - Setting Glyph.Text to 🗺 draws the map at the isle point. Setting it back to "X" draws the X, in white with no stroke, in red with no stroke, and in red with the stroke. So the billboard, the anchor and the stroke all work.
     - Replaying ChartController's Held branch by hand while the isle point is on screen draws the X (TextBounds 32.7, 55.4; c12-x-isle-inplace-zoom.png).
     - The real path reproduces it (a second Rejoin with S, then take at the board, then teleport to the isle): TextBounds 0, 0, X missing; it is still 0, 0 3 s later.
     - The same real path with Glyph `TextScaled=false, TextSize=48` set first draws the X: TextBounds 29, 48 at the harbor right after the take and at the isle (c12-x-isle-textsize48.png, -zoom.png). With that setting the 🗺 reads 44 x 48 in the 56 px box.
   - Cause (by these experiments): a TextScaled TextLabel in a BillboardGui whose Text changes while the billboard is off-screen gets no layout (TextBounds 0, 0) and does not re-lay out when it comes on screen. At the take, the X moves about 1,000 studs to the isle, off-screen, in the same frame as the Text change.
   - Every C-drill read (Beacon snippet: beacon, glyph, color, stroke, pointPos) passes on this broken state. From now on, step 7a's C3/C3b/C12 reads also record `Glyph.TextBounds` (non-zero required).
   - Fix, routed to the ui-designer (a visual property on StarterGui.ChartBeacon.Glyph): TextScaled false, TextSize 48. The UITextSizeConstraint in UI Brief "Charts UI" applies only to TextScaled text; TextSize 48 clears the SMALL TEXT flag without it. This departs from the Brief's "TextScaled" (architecture, UI Brief "Charts UI", Glyph); the doc sync goes to next_planned.
8. Dig prompt: teleport to the Dig3 stand point (-397.2, 9, -722.1), variant toward the mound: `yawToTarget=0.0`.
   - ActionButton reads "⛏ Dig". Client DigPrompt.Enabled: DigSpot1=false, DigSpot2=false, DigSpot3=true, DigSpot4=false, all ActionText "⛏ Dig". Not triggered.
   - c12-dig-prompt.png: "⛏ Dig" on the ActionButton. The engine prompt billboard sits at the mound under the character, so the ActionButton covers it at the stand point. The X is visible on the character only because this session still carried the TextScaled=false experiment.
9. Stopped play; get_studio_state reads Edit. DevSeedJson cleared (ServerStorage has no attributes). Uninstall: `AgentHelpers removed (2): GameStateBridge, AgentControl`. The Edit Glyph is unchanged (TextScaled=true, Text "").

PNGs for the ui-designer (gamemaster/reports/cycle-012/): c12-toast-ready.png, c12-board-spawn.png (+ c12-board-zoom.png, c12-board-spawn-yaw0.png), c12-board-prompt.png, c12-x-isle.png (the #40 missing X; + c12-x-isle-textsize48.png as the fix preview), c12-dig-prompt.png.
