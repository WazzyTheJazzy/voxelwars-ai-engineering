=== REVIEW REPORT ===
Cycle: 15
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-015/luau-reviewer-client-5b.md
Architecture: gamemaster/architecture.md
Task: Build Order M5b step 5b: review the new StarterGui.CrewGui.UIAnimations and the restyled CrewGui/VoyageCurtain/VoyageBeacon instances (hover and press only, a weak-keyed wired table, no Text write, no remote, no web call), plus fix round 2 (CrewController.redrawTiles canvas, FriendTemplate.Headshot anchor) and fix round 1's CrewController.sendHint
Scope: FOCUSED — 1 script read in full (StarterGui.CrewGui.UIAnimations, 113 lines; the manifest's 114 counts the trailing newline); CrewController read at both changed hunks with context (Studio 376-412; sendHint 434-487 byte-compared with my cycle-15 client review's #1 block), plus a grep of every property it writes; the three GUI trees dumped property by property and compared with my first-review dump; 6 integration points checked (CrewController's writes, Balance.Ui rows, the Shipwright UIAnimations it derives from, the canvas measurement, the Headshot constraint, the server's list pacing). Out of scope: everything else, unchanged since mirror 15b (`git diff 5c4a1e2 f2e5cc0 -- gamemaster/src-mirror` touches only these two scripts and the manifest)
Completeness: every in-scope script read to its last line (UIAnimations 1-113, its last line `end)`; CrewController's changed function redrawTiles 380-409 to its `end`). Studio equals mirror 15c: UIAnimations 4293 bytes, djb2 2081239898; CrewController 25283 bytes, djb2 1358134308. Both were recomputed in Edit with the mirror's own djb2, and both compile with loadstring (never called)
Play session: running per get_studio_state (Play; Client and Server), not started by me. It began after my Edit reads (a parallel playtester's boot check). I made no reads in Client or Server and did not stop it

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gamemaster/reports/last-gate.json at 2026-09-30T20:27:33Z on mirror 15c (20:26:58Z): 45 files, blocking 0, findings []. Nothing to judge. My greps agree:
  - no loadstring, TextBox, MarketplaceService or ProcessReceipt in any script;
  - GetFriendsOnline and GetUserThumbnail appear only in CrewController.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in place (0 MarketplaceService, PromptProductPurchase, PurchaseFinished or ProcessReceipt in the 45-script mirror 15c)
- ProcessReceipt count: 0, no products sold
- PolicyService: not applicable, no paid random items and no trading
- Free text between players: none.
  - No TextBox in the three GUIs (dump) or in any script.
  - UIAnimations writes no Text.
  - The ui-designer's report counts 0 TextBoxes in StarterGui.
  - My first review counted 0 in the whole DataModel. I could not repeat that count in Edit this round, because the play session started.
- Client-supplied amount/reward/position/outcome: none.
  - UIAnimations fires no remote.
  - CrewController's three sends are unchanged: an index, (index, listVersion), and at most 20 hint ids.

VERIFIED CORRECT:
- Security (UIAnimations is visual only):
  - Its only require is Balance (line 14). It has no remote, no RemoteEvent reference, no HttpService and no web or Async call (grep: 0).
  - It writes only:
    - a button's BackgroundColor3 (tween at 80 and 87, restore at 45);
    - the button's own direct-child UIStroke.Color (82, 89, 49);
    - its own UIScale: created once, then Name "PressScale" and Parent set (65-69), and Scale changed by tween (71) or by restore (43).
  - It never writes Text, Visible, Enabled, Interactable, Active, Size, Position, CanvasSize or Image. It only reads `screenGui.Enabled` (105).
  - Hover is MouseEnter/MouseLeave (lift and return); press is MouseButton1Down/Up (0.97 and back). That is the Build Order's "hover and press only", plus a snap-back to rest when the panel closes.
- Security (dark on live): UIAnimations has no VoyagesLive gate. On a dark server it wires CloseButton, GoButton and StayButton inside a ScreenGui that stays Enabled false: 3 client-local UIScales at Scale 1 and 12 connections that can never fire while nothing is shown. No UI shows, no remote fires, no web call is made, and CrewGui.Enabled is never written. This matches the Brief's "Nothing shows on a dark server", and session D's UI read (crew=false) is unaffected.
- Memory and lifecycle (the wired table):
  - `wired` is `setmetatable({}, { __mode = "k" }) :: { [GuiButton]: Rest }` (line 30). Its values are `{ fill: Color3, stroke: Color3? }` records that hold no Instance, closure or tween, so no value points back at its key.
  - While a button lives, its own MouseEnter/MouseLeave closures hold it strongly, so the entry cannot vanish early.
  - On a tile's Destroy the engine disconnects those closures. The key is then held only weakly and is collected with the tile, along with the tile's PressScale and tweens.
  - The Enabled-false snap-back (104-113) iterates `wired` after HOVER_INFO.Time + 0.05 s. Restoring a tile that was destroyed but not yet collected is harmless: property writes on a destroyed instance do not error, and its PressScale is already gone.
- Memory and lifecycle (wired once):
  - The start loop (94-98) wires existing buttons. `DescendantAdded` plus `task.defer(wire, inst)` (99-103) wires run-time clones. The two are wired with no yield between them, so no button is missed, and `wired[button] ~= nil` (55) stops a second wiring.
  - FriendTemplate is skipped by name (56). CrewController renames each clone to `Friend<index>` (397) before parenting it (404), so a clone never arrives under the prototype's name.
  - Tile descendants are not buttons (dump: Headshot, Fallback, NameLabel, Berths, Dim, ConfirmRing, modifiers), so only the tile itself is wired.
  - No UIScale exists anywhere in the three trees (dump), so every UIScale is UIAnimations' own "PressScale" and restore's lookup by name finds it.
  - Edge noted, not filed: a clone destroyed before its deferred wire runs would get a UIScale and 4 connections on a dead instance. That needs two list versions in one frame, and the server never sends that: one hint job per player, a 30 s Harbor_FriendHint limit, and a Harbor_Join re-send carries the current version, which the client rejects as not newer. An `or not button:IsDescendantOf(screenGui)` guard at line 57 would make this independent of the server's pacing. It is optional.
- Cross-system (no fight with CrewController):
  - CrewController has 0 hits for BackgroundColor3, UIScale, UIStroke, `.Color`, AutoButtonColor and PressScale, so the snap-back and the hover and press tweens touch nothing it writes.
  - The ConfirmRing's amber RingStroke is a grandchild of each button. `button:FindFirstChildOfClass("UIStroke")` finds only the ui-designer's direct UIStroke (#5A3A22 on Close, Go and Stay; #33373D on FriendTemplate), so the two-tap ring colour is never tweened.
  - AutoButtonColor is false on all four buttons (dump), so the engine's auto-tint cannot fight the BackgroundColor3 tween. Tile clones inherit false.
  - Balance.Ui.ButtonHoverLift 0.08, ButtonPressScale 0.97, ButtonHoverSeconds 0.15 and ButtonPressSeconds 0.08 exist inside `Ui` (Balance 211-214).
  - The script is the Shipwright copy minus its selected-tab colours, plus the template skip, the Rest record and the snap-back (diff read).
- Cross-system (restyled instances vs CrewController's writes): every property CrewController drives or reads is unchanged from my first-review dump, except the scripter's Headshot fix:
  - Enabled on the three GUIs (all false);
  - Visible on GoButton, StatusIcon (false), Badge (false), both Dims (false), both ConfirmRings (false), FriendsRow (false), FriendTemplate (false) and Fallback;
  - Text on the Glyphs, NameLabels, Badge and Berths (Edit values unchanged);
  - Interactable (true) on GoButton and FriendTemplate;
  - FriendTemplate Size (0.25, 1) and FriendsList Size (0.88, 1), which redrawTiles reads for perView and the canvas;
  - FriendsList CanvasSize (1,0,1,0) in Edit;
  - ShipGlyph Position (0.5, 0.45), AnchorPoint (0.5, 0.5) and Size (0.2, 0.2), which set `_glyphRest` and the bob lift;
  - the beacon's 56x56 Size;
  - FriendTemplate.NameLabel: TextSize 14, TextScaled false, TextWrapped false, AtEnd.
  The ui-designer's own 29-object baseline diff says the same. Its additions (UICorner, UIStroke, UIPadding, UISizeConstraint 44x44, UITextSizeConstraint, colours, text strokes, TextSize on three textless buttons and on CloseButton) sit on properties CrewController never writes.
- Cross-system (fix round 2, the canvas): the Edit measurement confirms the premise.
  - FriendsRow is 776.48 px wide and FriendsList 683.30 px (Size X 0.88). With CanvasSize (1,0,1,0), AbsoluteCanvasSize is 776.48 x 280.65, so CanvasSize Scale resolves against the parent row, not the frame. The old line made every canvas 1/0.88 of the window: a scroll bar always showed, and the 4th tile was cut.
  - New line 393-394: `UDim2.fromScale(math.max(1, count / perView) * friendsList.Size.X.Scale, 1)`.
    - With perView = round(1 / 0.25) = 4 and 4 or fewer tiles, the canvas is 0.88 x row = the frame's own width, so there is no horizontal overflow.
    - With 5 or more tiles the canvas is count/4 windows wide and scrolls.
    - Y scale 1 of the row equals the frame height (FriendsList Size Y 1), so the canvas does not overflow vertically.
    - Tiles are sized against the canvas, `1 / math.max(perView, count)` each (398), inside FriendsList's UIPadding (L4 R4 T4 B8). So 4 tiles fill (window − 8) exactly, and n > 4 tiles fill (n/4 x window − 8).
  - Nothing else in redrawTiles depends on the canvas scale. It destroys and clears the tiles, disarms, sets friendsRow.Visible, computes perView, then per entry sets Name, Size, LayoutOrder, Visible, Activated and Parent, and loads the headshot; refreshTiles runs last. The UIListLayout (Horizontal, Padding 0, SortOrder LayoutOrder) lays the tiles out.
- Cross-system (fix round 2, the headshot): FriendTemplate.Headshot is now AnchorPoint (0.5, 0) and Position (0.5, 0, 0.04, 0), with Size (0.7, 0.56) and its UIAspectRatioConstraint (ratio 1, default FitWithinMaxSize). The square therefore shrinks about the tile's centre line, matching the centred 👤 Fallback text. CrewController writes only Headshot.Image (live) and Fallback.Visible, never Headshot's position.
- Fix round 1 (sendHint): Studio lines 434-487 are byte-identical to the replacement block of my cycle-15 client review's #1 (diff empty), so that LOW is closed. The literal `Remotes.Harbor_FriendHint:FireServer(ids)` is still after the dark gate.
- Conventions:
  - `--!strict` is line 1; task.defer and task.delay only; `Instance.new("UIScale")` with Parent set last.
  - It is typed (`Rest`, the `wired` cast, `screenGui: ScreenGui` after an assert).
  - Named constants: TEMPLATE_NAME, and RESTORE_SLACK_SECONDS 0.05, which is timing slack, not a tunable.
  - The four tunables come from Balance.Ui. Selene 0 and StyLua 0 on mirror 15c.
- Not confirmed (runtime; for the Game Master's session V and step 7c):
  - With 1 to 4 Dev friends, no horizontal bar shows. Read on the Client: FriendsList.AbsoluteCanvasSize.X <= AbsoluteWindowSize.X, and AbsoluteWindowSize.Y == AbsoluteSize.Y. The canvas and the window are the same 0.88 x row product, but Edit already shows a 6e-5 px float gap between AbsoluteSize.X (683.302368) and AbsoluteWindowSize.X (683.302429). A bar that still shows by a hair would be cosmetic, since the 8 px bottom padding keeps Berths clear.
  - With 5 or 6 friends: a touch drag scrolls to Friend5 and Friend6 (FriendsList still ships Active false) and never arms a tile.
  - Hover and press feel. After Close, Stay or a send, reopening shows Go at its rest fill #6B3F22 with PressScale 1.
  - A live headshot sits centred over the name. This is live only; Studio shows the Fallback.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
