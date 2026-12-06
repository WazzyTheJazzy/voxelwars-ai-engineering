=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 (the game is named "Heavyweight Harvest" on Roblox since 21 Oct), Drop 4.1.3 "The fair's people", code
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/201-luau-scripter-hello-tag.md (returned as text; the GM files it)
Architecture: reports/v2/200-experience-designer-hello-build.md (handoff H1-H11, the KIT, the open questions); report 198 and the board; architecture-v2-drop5.md GM decisions 43-45; architecture-v2-drop4-1.md (the talk flow); buglist #94, #95; the mirror
Mode: E cross-cutting (one feature across shared config, three client modules and the client boot script)
Task: Wire handoff 200 H1-H11 with the GM's rulings: Q1 Marmalade at the counter end and skipped while absent; Q2 the engine bubbles not protected; Q3 TalkButton dropped from LABEL_COPY and WIDTH, with MODE_BUTTONS.Talk kept; H10 ArchTitle = "Heavyweight Harvest".

In short: H1-H11 are in Studio, along with one stale-comment fix. The mirror-gate passed with 0 findings on a scratch copy holding the seven drafts. A 236 s play session showed the following:
- the float and the tag dock;
- one UiTap per show and per E press;
- the button leaving and coming back silently;
- the tags stepping aside (#94);
- a clean boot.

Still not shown in play: the line's protection, the Top dock, touch, and Marmalade moving.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 692 -> 710 lines) [surgical, 3 hunks]
  - H11: Bubble.TagGapPx = 4.
  - H11: a new Balance.Cat = { GlanceStuds 12, HeadTurnDegrees 60, WatchSeconds 4, LookAwaySeconds {3, 6}, TailSwingDegrees 12, TailRestSeconds {4, 8} }.
  - Header note.
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 2295 -> 2309 lines) [surgical, 3 hunks]
  - H10: Text.ArchTitle = "Heavyweight Harvest". The key lives in Content.Text, where StageService reads it.
  - H11: Attributes HelloDock, HelloFor, TagAside and CatWatching. Content's own uniqueness assert covers them.
  - Header note.
- StarterPlayer.StarterPlayerScripts.Client.FairFolk (ModuleScript, 1918 -> 1923 lines) [surgical, 4 hunks]
  - H8: Person.tagAsideUntil, set to 0 in newPerson.
  - setAlpha now writes `badge.Enabled = alpha < 1 and os.clock() >= person.tagAsideUntil`.
  - Header note.
- StarterPlayer.StarterPlayerScripts.Client.FairLife (ModuleScript, 1250 -> 1483 lines) [surgical, 14 hunks]
  - H8: Npc.tagAsideUntil. setVisible and badgeAside's restore add `and os.clock() >= npc.tagAsideUntil`.
  - H8, the small accessor for the host's and keeper's badges:
    - `badgedNpcs()`: the host and keeper records that wear a badge, collected in init.
    - `badgeDrawn(npc)`: the owner's rule, which is fade alpha < 1 and no own bubble, ignoring the step-aside.
    - `setTagAside(npc, untilAt)`: writes Enabled only when it changes.
  - H9, Marmalade:
    - `findCat()` runs in startAmbient. With no Model it returns silently. With a Model missing a part or pivot, it warns once and she stays still.
    - It reads headRest, tailRest and the NeckPivot and TailPivot WorldCFrames once.
    - `stepCat` runs in `onRender(dt)` (FairClient already passes dt):
      - she moves only while the camera is within Folk.NearStuds of Body and reduced motion is off, read once per frame through pcall without a new closure;
      - the tail flick is 12·sin(πt/FloatSeconds) after a rest drawn from TailRestSeconds;
      - the glance clamps atan2(-d.X, -d.Z) to ±60°, watching 4 s and looking away 3-6 s, eased with 1-exp(-dt/(Settle/3));
      - otherwise both ease back to rest, the exact rest CFrames are written once, and then nothing more;
      - at most 2 CFrame writes a frame, each only when its value moved more than 1e-4 rad;
      - the CatWatching hook is set on change.
  - Header note.
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 1069 -> 1501 lines) [surgical, 18 hunks]
  - H1:
    - A Talk offer hides the Bubble and shows TagHello when offer.tag exists, otherwise HelloFloat, never both.
    - MODE_BUTTONS.Talk = {} keeps the key that bestOffer's filter needs. TalkButton is out of WIDTH and LABEL_COPY.
    - Both Buttons call activateOffer() while `_focusSlot == PROVIDER_FOCUS`.
    - render writes the float's Label (view.label or Copy.ButtonTalk) and sets both KeyHints to `_keyboard`.
    - Hooks on Bubble: HelloDock and HelloFor. Mode stays "Talk".
  - H3: the size is AbsoluteSize / PopScale.Scale.
  - H4 (placeTag):
    - Candidates in order: Right, Left (measured from the sun hat), Top, each TagGapPx off the plate.
    - A candidate is free when it is inside the area inset by EdgeMarginPx, meets none of the five HUD pieces, misses the move and jump zones on touch, and meets no other drawn tag (Hud's meets rule with MarginPx).
    - The current side is kept while it stays free.
    - When nothing is free: Right, clamped, and lifted off the zones on touch. The dock reads "Edge" when that moved it.
  - H5 (placeFloat):
    - AnchorPoint (0.5, 1) on the anchor, clamped, and lifted off the zones on touch.
    - Off screen, place()'s C1 rule: AnchorPoint (0.5, 0.5), pinned to the nearest edge, Tail placed from the TAIL table, dock "Edge". The anchor point and tail are restored once back on screen.
  - H6:
    - A new person's first show pops from 0.7 with UiTap.
    - A change of side or holder pops with no sound and hides the other holder at once.
    - With no offer, the shown holder leaves (to 0.85 with the leave token), then hides, token-guarded.
    - _answeredPrompt is set in activateOffer and makes the return silent.
    - E plays UiTap in PromptTriggered's offer branch.
  - H7: `helloRect(): Rect?` gives the unscaled rect as placed this frame, in WorldToScreenPoint px. It is nil while neither holder shows or one leaves.
  - Additions to the Offer type: Rect, Tag and the optional fields.
  - Extension beyond H6's text: `noteAnswered(prompt)`. It keeps KIT 9's silent return after a world tap as well.
- StarterPlayer.StarterPlayerScripts.Client.FolkTalk (ModuleScript, 696 -> 1152 lines) [surgical, 27 hunks, then 1 comment line]
  - H2 (describeOffer, filled every frame):
    - id; tag = the plate read once from Assets.Ui.FolkBadge.Plate as a share-plus-px box, with left at the SunHat while the person wears one;
    - anchor when there is no tag: the undrawn badge's anchorOf, or head + up × badgeOffset.Y for a person with no badge;
    - others: the other tags drawn now by their owners' rules, aside or not.
    - anchorOf and billboardRect moved up unchanged so offer() can use them.
  - H6:
    - offer() returns nil during TapCooldownSeconds and while `_currentRequested`, which talkTo sets and close() clears.
    - talkTo returns true once it passes the cooldown.
    - tapped plays UiTap only when the request is accepted, then calls ActionBubble.noteAnswered.
  - H7: badgeFootprint emits the drawn billboard ∪ helloRect(), or helloRect() alone. cardBox was factored out of cardFootprint with the same output.
  - H8: a new FolkTalk.onRender.
    - Protected rects: (a) the target's plate with its hat ∪ helloRect while the Talk offer has the focus; (b) the card's footprint ∪ the speaker's drawn badge while the card shows.
    - Each other badge drawn by its owner's rule, within MaxDistance and with Z > 0, that meets a protected rect grown by MarginPx gets Enabled false, tagAsideUntil = now + HoldSeconds (refreshed every frame) and TagAside = true.
    - After expiry it is restored by the owner's rule and TagAside is removed.
    - The target's and the speaker's own badges are restored at once.
    - The pass returns early when nothing is protected and nothing is aside.
    - badgeShown now tests the owner's rule (not parked, alpha < 1), not Enabled.
  - The last write fixed the stale header comment: "The TalkButton, that prompt's E" became "Say hello, that prompt's E".
- StarterPlayer.StarterPlayerScripts.FairClient (LocalScript, 384 -> 387 lines) [surgical, 2 hunks]
  - H8: `{ "FolkTalk", FolkTalk.onRender }` right after FairFolk and before Season, FairEvents and Hud.
  - Header note.

Final identities in Studio (bytes / lines / djb2), equal to the drafts:

| Script | Bytes | Lines | djb2 |
|---|---|---|---|
| Balance | 31884 | 710 | 493771945 |
| Content | 81978 | 2309 | 1564408059 |
| FairFolk | 69288 | 1923 | 53466083 |
| FairLife | 55649 | 1483 | 1465711261 |
| ActionBubble | 57082 | 1501 | 174307115 |
| FolkTalk | 43675 | 1152 | 2138006756 |
| FairClient | 14989 | 387 | 3553303297 |

The originals all matched the mirror byte for byte before the install.

REMOTES:
- None. No remote was added, changed or fired. The only server-read change is Content.Text.ArchTitle, which StageService already writes by path.

INTERFACE CONTRACT:
- Attributes:
  - HelloDock (string): "Right", "Left", "Top", "Float", "Edge" or "". On ActionGui.Bubble, set by ActionBubble; read by tests only.
  - HelloFor (string): the FolkId or "". On ActionGui.Bubble, set by ActionBubble.
  - TagAside (boolean): true while aside, absent otherwise. On each FolkBadge BillboardGui, set by FolkTalk.
  - CatWatching (boolean): on Hub.SeedStall.Marmalade, set by FairLife; false once found, absent while she is missing.
  - Mode is unchanged ("Talk").
- Fields:
  - Person.tagAsideUntil and Npc.tagAsideUntil (os.clock time).
  - Written by FolkTalk's pass: directly for FairFolk people, through FairLife.setTagAside for NPCs.
  - Read by FairFolk.setAlpha, FairLife.setVisible and badgeAside's restore.
- API:
  - ActionBubble.Offer gains optional id, tag (Tag), anchor, others ({Rect}) and otherCount.
  - ActionBubble.helloRect() and ActionBubble.noteAnswered(prompt).
  - FairLife.badgedNpcs(), badgeDrawn(npc) and setTagAside(npc, untilAt).
  - FolkTalk.onRender().
  - FairLife.onRender(dt).
- Config keys:
  - Balance.Bubble.TagGapPx = 4.
  - Balance.Cat.GlanceStuds = 12, HeadTurnDegrees = 60, WatchSeconds = 4, LookAwaySeconds = {3, 6}, TailSwingDegrees = 12, TailRestSeconds = {4, 8}.
  - Content.Text.ArchTitle = "Heavyweight Harvest".
  - Reused: Motion.Pop/Leave/Settle/FloatSeconds, RowYield.HoldSeconds and MarginPx, Bubble.EdgeMarginPx and the zone keys, Folk.NearStuds, FolkTalk.TapCooldownSeconds, and Audio UiTap through Sfx.play.
- Authority: everything new is client-local presentation: GUI placement, badge visibility and the cat's local CFrames. The server owns nothing new, and there is no new free-form text.

INSTANCES CREATED:
- None. I did not touch Hub.People, Assets.People, ServerStorage.SeasonParked, ServerStorage.D413Stage, the Map, or the designer's TagHello and HelloFloat structure; I only read them.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; no saved-data change; SCHEMA_VERSION 3)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - Each guarded install returned bytes, djb2 and line count equal to the draft, and the first line --!strict.
  - The tails of all seven were read with script_read: ActionBubble 1405-1501, FolkTalk 1005-1152 and 30-36, FairLife 1425-1483, Balance 686-710, Content 2295-2309, FairFolk 1910-1923, FairClient 318-387.
- [x] Remote cross-reference (R1): nothing remote changed. remote-audit on the scratch gate: 9 handlers, 10 callers, 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService:385, untouched).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no new handler; E5 and R3 found 0.
- [x] DataStore writes (E4): no DataStore code touched; E4 found 0; SCHEMA_VERSION = 3.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - New tunables are Balance keys. Local constants are names and thresholds only.
  - loadstring appears only in my Edit-VM install chunks, as a compile check, never in game code.
- [x] Instances proved with search_game_tree / inspect_instance: no instances were created.
  - TagHello and HelloFloat were read in full first (names, classes, anchor points).
  - The FolkBadge Plate is (0.5,0,1,-4) at 0.88 × 40 px; the SunHat is (0,-8,0,-16), 34×24.
  - TalkButton is still present with Visible false.
- [x] get_console_output clean: Edit shows only engine UIBlox warnings and the Studio notice "PlayerData: mode Memory". In play, the client LogService had 0 warnings or errors outside CorePackages, and the server had only that notice.
- [x] Gates: StyLua 2.5.2 and Selene clean on all seven drafts. `foreman.mjs mirror-gate` on a scratch copy of the gate inputs with the seven drafts swapped in, re-run after the comment fix: MIRROR GATE PASSED, 53 scripts, 0 findings across R, E, C, S, L and F. No new line is wider than 100 columns.
- [x] Locks:
  - Every DataModel write started with the GameId/PlaceId assert, a not-running check and a DevPlayLock read; a foreign lock under 10 minutes old blocked the write.
  - The first install took "luau-scripter 1792613375" so no play could start on a half-installed set. It was refreshed to 1792614002 before my play and cleared at 1792614238. No Dev* attributes were left.
  - The comment write was first refused by "world-builder 1792614262". It waited out that agent's play session and went in after the lock passed 10 minutes, leaving the lock as found.

PROVED IN PLAY (my session: started after the lock refresh at 1792614002, stopped by me, lock cleared at 1792614238, 236 s; frame-by-frame client monitors):
- Boot: FairClient ModulesStarted = 27 and LoadingMomentEnd = "Done".
- Float, for board, a person with no badge:
  - Mode=Talk, HelloDock=Float, HelloFor=board; Bubble.Visible=false; TagHello hidden.
  - HelloFloat at Position (682, 796), AnchorPoint (0.5, 1), size 162×56.
  - HudGui.RowYieldRects = "Badge board 602,740,764,796", which is helloRect alone (H7).
- Monitor 1:
  - 1.32 s: Float for board, with exactly one UiTap.
  - 2.17 s: "Edge" as she left the view (the C1 pin).
  - 2.25 s: "" out of reach; the float hid at 2.52 s.
  - 3.11 s: Right for rosie, TagHello shown, with exactly one UiTap.
- Dock geometry: TagHello's centre was (709, 335) at 56×56. Rosie's plate, computed as FolkTalk does, was x 546..678, y 316..356, so the Right candidate is (678+4+28, 336) = (710, 336): within 1 px.
- E key (monitor 2):
  - 0.15 s: one UiTap, and HelloDock "" (no offer during the cooldown); TagHello hidden at 0.42 s.
  - Rosie waved: TutorialStep 0 means the quiet start, so no line (LastLine nil).
  - 5.17 s: HelloDock=Right for rosie again, popping, with no UiTap (the silent return).
- Step-aside (#94):
  - 5.17 s: TagAside=true on Bert, with Enabled=false.
  - 5.56 s: the offer moved to bert as Rosie walked off. HelloDock=Left, because his right end was not free, with one UiTap for the new person. TagAside=true on Rosie, and Bert's own badge was cleared at once.
  - 6.88 s: "" out of reach; Rosie's TagAside was removed at 6.96 s; TagHello hidden at 7.15 s.
- Marmalade: absent (the SeedStall has no Marmalade); no warning and no CatWatching anywhere, so she was skipped cleanly.
- Arch: on the server, Map.FairPaths.FairArch.SignBoard.SignGui.TitleLabel = "Heavyweight Harvest". StageService writes this one label by path.

ISSUES:
#1 [MEDIUM]: Parts of the handoff not yet proved in play
Location: FolkTalk.onRender (protected rect b), ActionBubble.placeTag Top, liftOffZones, noteAnswered, FairLife.stepCat
Expected: each proved in play   Actual: proved by code and gate only
- The card's protection, (b): no lines in the quiet start, at TutorialStep 0.
- The Top dock.
- The mouse and touch press through ButtonFeel, and the world tap's silent return.
- The touch zones: my session was desktop, TouchEnabled false.
- The float for a badged person beyond 50 studs.
- Marmalade's motion: she is not built yet.
Impact: unknown until tested
Fix: roblox-playtester / computer-player (GM routes) — 844x390 touch capture of the dock (handoff 200: "the computer-player's 844x390 capture after wiring is the proof"); a session past TutorialStep 3 to see a line make room; Marmalade after the world-builder places her (CatWatching, Head and Tail CFrames).
#2 [LOW]: Bubble.Buttons.TalkButton is dead UI
Location: StarterGui.ActionGui.Bubble.Buttons.TalkButton
Expected: removed   Actual: present, Visible false, referenced by no script (script_grep "TalkButton": no matches)
Impact: none
Fix: Game Master or experience-designer — delete the instance (ruling Q3). ActionBubble.init no longer requires it.
#3 [LOW]: The world-builder's lock was left set after its session
Location: ServerStorage.DevPlayLock = "world-builder 1792614262"
Expected: cleared after its play   Actual: still set at 1792615035 (13 minutes old) after its session ended
Impact: another agent waits 2 minutes before treating it as stale
Fix: world-builder or Game Master — clear it. It is not mine, so I left it.
#4 [LOW]: D17's numbers must follow 4.1.3's mirror
Location: drills/d17-save-v4.md, E1 rows and sum
Expected: 4.1.3's mirror identities   Actual: the 4.1.2 base
Impact: D17's E1 would be stale
Fix: Game Master — per decision 40, take 4.1.3's mirror as the base. Seven mirrored files change; the identities are in the table above.
#5 [LOW]: Per-frame projection cost is about twice the handoff's estimate
Location: FolkTalk.describeOffer and FolkTalk.onRender
Expected: about 14 projections a frame   Actual: up to about 28 while a Talk offer has the focus
- describeOffer projects the other badges for H4's rule 4, before FairFolk moves people.
- onRender projects them again for H8, after the move, as the handoff placed it.
- Numbers only; records are reused, so there is no steady-state allocation.
Impact: negligible
Fix: none needed; the reviewer can accept it or ask for the list to be shared.

WAITING ON AIDEN:
- None

Scratch (not in the repo; nothing committed; no repo file changed by this task):
- Drafts: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\d413\new\
- Originals: ...\d413\orig\
- Chunks: ...\d413\chunks\
- Gate copy: ...\d413\gate\giant-pumpkin\
- Tools: ...\d413\tools\ (make-chunk.mjs, setup-gate.mjs, lint.mjs, ident.mjs)

TOTAL: 7 scripts, 9465 lines
READY FOR REVIEW
