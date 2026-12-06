=== REVIEW REPORT ===
Cycle: VoxelWars polish round, slice 4 play notes
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (Edit)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-audio-notes.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md, "Slice 4: audio"
Task: review the shop canvas fix and the generator loops fix on top of fc197908
Scope: FOCUSED — the uncommitted diff of Config, AudioWorld, UIKit, MetaUI and AudioProbe; MetaUI's call site; BedWars' pad; every writer of a canvas; every reader of the generator emitters; the saved Shop scroller
Completeness: the above read to its end. Nothing else in the slice was re-read.
Play session: none. **A review reads code and runs none of it.** I made one read-only chunk on the saved Shop panel, which assigns nothing. Every wheel result and pass in the scripter's report is its claim.

FOR THE PUBLISH: FitCanvas does ship with Polish off, and I found nothing wrong with it on that path. The one issue below is a misplaced comment and heading, with no effect on behaviour.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- As you report: 111 scripts at 2026-11-05T17:49:26Z. No remote or handler changed, so buglist #21 has nothing new to miss.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: FitCanvas took _Break's comment and sits under the Studio heading, though it ships
Location: Controllers.UIKit:2527-2563, under "Studio's checks and stills" (2446)
Expected: `_Break` keeps its comment, and code that runs on a publish isn't filed under a Studio heading.
Actual: `-- A check's control: one rule off.` now sits above FitCanvas. FitCanvas sits in the Studio section, where someone clearing out test code would take it for test code.
Impact: none at run time.
Fix: luau-scripter — delete the stray comment, put it back above `_Break`, and move the FitCanvas block above the Studio heading. `broken` is declared at line 85, so the block still sees it.
Current code:
```lua
-- A check's control: one rule off.
-- A scroller of automatic-height rows. AutomaticCanvasSize counts such a row short, so the list could not scroll to its end;
```
Replacement code (this line stays with the block when it moves):
```lua
-- A scroller of automatic-height rows. AutomaticCanvasSize counts such a row short, so the list could not scroll to its end;
```
Current code:
```lua
function UIKit._Break(name: string, on: boolean)
	assert(RunService:IsStudio(), "UIKit._Break is Studio only")
```
Replacement code:
```lua
-- A check's control: one rule off.
function UIKit._Break(name: string, on: boolean)
	assert(RunService:IsStudio(), "UIKit._Break is Studio only")
```
Move: from the `-- A scroller of automatic-height rows.` line through FitCanvas' closing `end` goes to just above `-- ─── Studio's checks and stills`, unchanged.

KID SAFETY:
- Paid grants: not touched. FitCanvas only moves how far the Shop scrolls; Buy still only prompts.
- ProcessReceipt count: not touched this round (1, in ReceiptService).
- PolicyService: not touched. Hidden offers stay hidden, and the canvas follows them.
- Free text between players: not touched. No TextBox added.
- Client-supplied amount/reward/position/outcome: none. No remote touched.

VERIFIED CORRECT:
- 1, which branch. The call is inside `if panels then` and `if shopPanel then`, beside WrapListCards, which itself returns at once with Polish off. There is no Polish test around it. The `else` you saw belongs to `if panels` and only warns. So it runs on the off path, once, since ClientMain:121 is MetaUI.Init's only caller.
- 1, can't error. `scroll` is checked as a ScrollingFrame, and a missing or different panel skips the call. FindFirstChild("Scroll", true) finds one match in the saved panel, Body.Scroll. No layout inside means FitCanvas returns and the old canvas stands. The ancestor walk stops at a LayerCollector or nil. A UIScale of 0 is skipped, and the game never sets one. `broken` is nil on a live client.
- 1, can't loop. Setting CanvasSize only feeds back if the list's content depends on it. From the saved tree: every row of Scroll has Y scale 0 (fixed offset, aspect constraint or AutomaticSize Y), so the canvas's height can't change a row. VerticalScrollBarInset is None and thickness 6, so the bar takes no width and appearing can't narrow the rows. The canvas's X stays 0, as saved, so width still comes from the window. So a fit doesn't change AbsoluteContentSize, and the signal doesn't fire again.
- 1, nothing else writes it. The only writers of a canvas in game code are this one, Hud's and TrainingPanel's own frames at creation. CutsceneProbe moves the Locker and Index grids only. Icon3D's BindGrid covers those two grids, not the Shop.
- 1, under a scale. Polish off: no UIScale exists on this path, so the divide is by 1 on every frame. Saved GUI has none, and no game code writes one on a panel. Polish on, mid-tween: content and scale change together, and the handler reads the current scale after layout, so the ratio holds. One frame of skew is possible while it moves, which at most shifts the canvas a few pixels for a frame. The last change comes at the rest scale of 1, so it ends right. Card pops and lifts are inside Slot_ frames, so they don't move the list. A phone has no scale either: its rows just measure smaller, and the list's own measure follows.
- 1, follows. A Starter Pack or pass row hiding or showing, including through the slot's Visible mirror, changes AbsoluteContentSize and refits. A rotation or resize changes the rows' aspect-derived height, and refits. A shrink clamps CanvasPosition, which is the engine's job. UIPadding is offsets only (8 and 10), and adding them is right if the list's measure leaves padding out, which the scripter's Footer ending about 9 px above the window's bottom fits. CanvasSize's offset truncates to a whole pixel, under 1 px against 10 of padding.
- 1, the scrollbar affects nothing, as above: Inset None.
- 2, touch, from reading only. ScrollingEnabled is on, the direction is Y, ElasticBehavior is as saved, and nothing about input changed. The canvas only gets taller, so a thumb reaches further. It is written only when the content changes, not during a drag. Not run on a phone, as the scripter says.
- 3, canvasFits and AutoCanvas. broken.AutoCanvas is written only in `_Break`, after its Studio assert. canvasFits is read only there. On a live client the list holds one closure, because Init runs once, and it never grows. A second Init would add one more closure and one more identical connection; no code path does that.
- 4, the pads table. With GeneratorLoops false, a pad goes when its parent or any ancestor's parent becomes nil: AncestryChanged fires on descendants too, so destroying a pad, clearing Props or destroying the arena folder all remove it and disconnect. A streamed-out pad goes the same way, and ChildAdded adds it back with a fresh connection. BedWars sets a pad's Position before AddProp, it is Anchored, and nothing moves it, so the stored point stays true, as the emitter's did.
- 4, the edge you asked about. A pad reparented with a non-nil parent, destroyed folder included, would stay in `pads`. Old `source.Parent` would have stayed truthy there too, so that is no loss. The only real difference is that the old emitter also went on Props' ChildRemoved. No code reparents a pad, and a stale point could only cost a pickup sound, so I'd leave it.
- 4, NearGenerator. Same test as the server's at BedWars:111-112, with PickupSlack 2 on both axes, against the pad's own position, which sits .15 above the point it's built on. Training uses BedWars.AddGenerator, so it has the same pads. The currency-gain check in AudioBlocks is unchanged. Nothing else read generator emitters: GENERATOR_ROW's only remaining use is addEmitter. The other placed loops, fire and portal, are untouched.
- 5, C110. The cap is honest for what it proves. evaluate() doesn't look at a row: it ranks emitters by distance and keeps the first PlacedLoops. So 6 of 12 with the row back on exercises the code that ships. Two limits should stay on the record: with the row off only 2 emitters exist today, so the shipped game can't reach that cap at all until slice 5 tags more fires, and it should be rerun on real fires then. And the expectation isn't in the repo: AmbGenerator appears in neither AudioProbe nor AudioHarness. C110Playing takes its wants from the driving chunk, and CHECKS.C110 only reads the client's result. So I can't review "expects none" from code, and no committed check would catch GeneratorLoops being turned on. The same goes for the 1-3 pickup range: it's the scripter's number and says "plays and is gapped", no more. The MaxVoices and step caps are separate and don't depend on this row.
- Studio only: AudioProbe's "GeneratorLoops" command is reachable only through its Run bindable, and AudioProbe needs Config.IsStudio. Config's new row sits in the Polish block.
- Not confirmed: nothing was run by me. Also: that the helicopter sound was these loops (nobody can hear here), a real phone, a full Buy click, a live server, and how the engine reports AbsoluteContentSize under a UIScale, for which I take the scripter's reading. The wallet change it reports is outside this code.

WAITING ON AIDEN:
- None from this review. Whether the helicopter sound has gone is for his ears.

FIX ORDER: #1 at the next touch of UIKit; it doesn't need to hold anything.

VERDICT: PASS
