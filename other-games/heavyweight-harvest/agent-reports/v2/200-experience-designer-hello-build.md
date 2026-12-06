=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2, Drop 4.1.3 "The fair's people": Say hello on the name tag, and Marmalade's motion
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/200-experience-designer-hello-build.md (returned as text; the GM files it)
Architecture: the board (art/board-characters/ #hello, #cat, #plan), report 198, architecture-v2-drop5.md GM decisions 43-44, the mirror (ActionBubble, FolkTalk, FairLife, FairFolk, Hud, ButtonFeel, Content, Balance), buglist #94 and #95
Mode: build
Pick (Aiden, 2026-10-21, verbatim): "A, tag, alive, bun, keep all"

SUMMARY: Say hello now has two pieces of its own in Studio, built to Aiden's pick. TagHello is a 44 px wave button that docks to the end of the person's name tag. HelloFloat is a labelled "Say hello" float for people with no tag drawn. Both stay hidden until ActionBubble's Talk mode shows one, so the action bubble no longer has to cover the person (#95). The handoff below gives luau-scripter everything needed to wire it: the dock rules, the button leaving and coming back, #94's tags stepping aside, the motion and sound kit, Marmalade's tail flick and glance, and the ArchTitle change. The meshy-folk README now carries Marmalade's build contract. One snag for the GM: the counter end the board shows for Marmalade is filled by StallBody's own Drop 1 goods (issue #1). The "bun" and "keep all" picks are rig content and need nothing from this build.

SPEC: none (the board and report 198 stand in for it)

BUILT:
- ScreenGuis: none new. ActionGui (the action overlay, CoreUISafeInsets, DisplayOrder 20, above HudGui at 10) gains 2 holders.   Elements: 2 (51 descendants)   FX templates: 0 (the pop is a UIScale; no particles needed)   Templates edited: none (Bubble, its TalkButton and Assets.Ui.FolkBadge are untouched)
- Mobile check: 844x390 issues 0 (1 fixed: the float's Label was widened to 0.62, so "Say hello" now sets at 15 px, 75 px in a 79 px box; it had measured 70 px at 14 px in a 74 px box), 1920x1080 issues 0, passes 2   Console clean: yes (my chunks printed nothing; the one error in the log, "CollisionFidelity is not a valid member of Part Workspace.Map.FairPaths.SouthWalk", came from another session's AssistantCommand)
- StarterGui.ActionGui.TagHello (Frame holder, Visible false):
  - Holder: AnchorPoint 0.5,0.5, Size (0,0,0.1325,0), UIAspectRatioConstraint 1 (Height), UISizeConstraint 44 to 56 px, PopScale.
  - Button (ImageButton, fills the holder, PressScale), containing: Halo (#f2c230 at 0.55, static), DiscShadow, Disc (#f3e3c3, stroke #6e4527), Icon (the wave hand), KeyHint "E" (bottom-right, Visible false).
  - No label: the name on the tag says who.
- StarterGui.ActionGui.HelloFloat (Frame holder, Visible false):
  - Holder: AnchorPoint 0.5,1, Size (0,0,0.1325,0), aspect 2.9 (Height), UISizeConstraint 128x44 to 164x56, PopScale.
  - Button (ImageButton, PressScale), containing: Tail (bottom centre, turned 45 degrees), Shadow, Face (the pill), Disc holding the Icon, Label "Say hello" (a sample; Luckiest Guy, TextScaled 14-20), KeyHint (top-left, Visible false).
- Sizes:
  - 844x390 (ActionGui about 332 px tall): TagHello 44x44, HelloFloat 128x44, Label 15 px, KeyHint box 18 px.
  - 1920x1080 (about 1022 px tall): 56x56 and about 162x56, Label 20 px.
  - 667x375: 44 px (the minimum).
  - Both live in ActionGui's safe area, below the Roblox top bar. Rules H4 and H5 keep them 8 px inside it, off the HUD row wherever a free end exists, and off the thumbstick and jump zones on touch.
- One UIScale per element: PopScale sits on the holder and PressScale on the Button, the same split as the Bubble. I first built both scales on one ImageButton, then split them out. ButtonFeel wires both Buttons with no code: press to 0.94, hover lifts Disc (TagHello) and Face (HelloFloat), UiTap on Activated.
- Read back: inspect_instance on TagHello, TagHello.Disc, HelloFloat and HelloFloat.Label. A full-tree walk found one modifier per type per element, no generic Names, no TextBox and nothing stray. A text measure was made with TextService.
- The look: I took one Edit capture of a throwaway preview showing both buttons at phone and desktop size beside cloned FolkBadge plates.
  - The preview had to go in StarterGui for that one capture, because captures don't draw CoreGui. It replicated to the live-edit session for a few seconds, was destroyed, and is verified gone.
  - The capture showed one real fault: a grower's sun hat pokes 8 px past the plate's left end and crowds a button docked on the left. The left dock now measures from the hat (H2, H4).
  - Capture file: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox--claude-worktrees-gp-environment\0b16eaeb-709a-42a2-a23b-600d78c66e29\tool-results\mcp-Roblox_Studio-blob-1792609656398-odyusf.jpg
- Guards: there were 7 write chunks. 6 began with the GameId/PlaceId assert, a not-running check and a DevPlayLock read (nil every time). The preview's destroy chunk had the assert only.
- No play session was started. I touched nothing in Hub.People, Assets.People, SeasonParked, D413Stage, the Map or any script Source. The Map reads (rays, crate bounds) were read-only.
- Marmalade's contract is added, uncommitted, to C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\src\giant-pumpkin\meshy-folk\README.md under "Marmalade in Studio". It covers the Model and part names, the model-space boxes at 0.8, the NeckPivot and TailPivot attachments, the spot and its precondition, the fallback, and the proofs.

PRINCIPLES CHECK:
- 1 World first: PASS — Say hello lives on the person's own name tag, or floats where the tag would be. There is no panel and no bubble over the body, and Marmalade is world life at the stall.
- 2 Show, don't tell: PASS — a round wave button beside "Theo" reads as "say hello to Theo" with no words. Words appear only on the float, for people with no tag.
- 3 Every action answers back: PASS — the offer pops in with UiTap. Every press path (button, E, tap on the person) gets exactly one UiTap. The person turns (settle) and waves or speaks, the button leaves (0.2 s) and pops back after the answer.
- 4 One clear goal: PASS — the goal chip is untouched. When the button sits under the HUD row, the row fades as it already does for tags and lines (RowYield, Drop 4.1.1) and comes back 0.6 s after.
- 5 The fair is alive: PASS — Marmalade flicks her tail every 4-8 s and watches a nearby player in short spells. Neighbouring tags make room when someone speaks.
- 6 Players' words: PASS — "Say hello", the person's name and role. No timers on screen: "back in 5 s" was only a board note.
- 7 Phone first: PASS — 44 px at 844x390 (56 px on desktop) and a 15 px label. The rules keep the button inside the safe area plus 8 px, off the thumbstick and jump zones, and docked at a free tag end. The dock is code, so the computer-player's 844x390 capture after wiring is the proof.
- 8 Calm, kind and honest: PASS — a static halo with no pulse, no pressure copy, a friendly cat, nothing that looks like gambling.
- 9 Test hooks never shape the UI: PASS — stable Names (TagHello, HelloFloat, .Button) and attributes (Mode, HelloDock, HelloFor, TagAside, CatWatching). The words "Say hello" are never a hook.

HANDOFF:
- inline (build; H1-H11 and the kit below): 2 elements, 13 moments, 3 open questions
- ActionGui.TagHello <- ActionBubble mode Talk with offer.tag : docks at the free end of the target's name plate (right, left, top) and follows it every frame | motion pop in, leave out | sound UiTap (first show for a new person only) | fx none
- ActionGui.TagHello.Button <- Activated : activateOffer() (FolkTalk.talkTo) | motion PressScale 0.94 (ButtonFeel) | sound UiTap (ButtonFeel) | fx none
- ActionGui.HelloFloat <- ActionBubble mode Talk with no offer.tag : bottom edge on the tag's anchor; pinned to the nearest edge when off screen | motion pop in, leave out | sound UiTap (first show only) | fx none
- ActionGui.HelloFloat.Button <- Activated : activateOffer() | motion PressScale 0.94 | sound UiTap (ButtonFeel) | fx none
- ActionGui.HelloFloat.Button.Label <- Copy.ButtonTalk (or offer.view.label) : "Say hello" | motion none | sound none | fx none
- TagHello.Button.KeyHint, HelloFloat.Button.KeyHint <- ActionBubble _keyboard : "E" shows only while a keyboard is in use | none | none | none
- ActionGui.Bubble hooks <- ActionBubble : HelloDock and HelloFor beside Mode and SlotIndex | none | none | none
- other FolkBadges <- FolkTalk.onRender (new, #94) : Enabled false while meeting a protected rect, back 0.6 s after | motion none (hidden at once) | sound none | fx none
- Workspace.Map.Hub.SeedStall.Marmalade.Tail <- FairLife.onRender : a flick out to 12 degrees and back every 4-8 s | motion float (2.5 s) | sound none | fx none
- Workspace.Map.Hub.SeedStall.Marmalade.Head <- FairLife.onRender : watches the player within 12 studs, at most 60 degrees, 4 s on and 3-6 s off | motion settle | sound none | fx none
- Content.ArchTitle <- StageService : "Heavyweight Harvest" on the arch | none | none | none
- H1 ActionBubble in mode Talk:
  - While the focus is a provider offer with mode "Talk", the Bubble stays hidden. TagHello shows when offer.tag is present, HelloFloat when it is not, never both.
  - Keep MODE_BUTTONS.Talk, because bestOffer's filter (line 196) needs the key, but show no Bubble button for it.
  - Bubble.Buttons.TalkButton stays in the tree because init's LABEL_COPY loop needs it (issue #2).
  - Bind TagHello.Button.Activated and HelloFloat.Button.Activated to activateOffer() while _focusSlot == PROVIDER_FOCUS.
  - In render: HelloFloat.Button.Label.Text = offer.view.label or ClientState.copy("ButtonTalk"), and KeyHint.Visible = _keyboard on both.
  - setPrompts is unchanged (the TalkPrompt and E keep working), and so is FolkTalk.tapped.
  - Hooks go through ClientState.setHook on ActionGui.Bubble:
    - HelloDock: "Right", "Left" or "Top" when docked; "Float" for the float at its anchor; "Edge" when a button shows but sits off its tag or anchor (clamped, pushed out of a touch zone, or pinned); "" when neither shows.
    - HelloFor: offer.id or "".
    - Mode stays "Talk" while either button shows.
- H2 Offer data. FolkTalk.offer fills these every frame, and ActionBubble.Offer gains them as optional fields:
  - id = person.id.
  - tag = { x0, y0, x1, y1, left }, in the same WorldToScreenPoint px as footprints(). It is set only while the badge is drawn by its owner's rule (badgeShown, see H8) and its anchor projects with Z > 0.
    - Compute it from billboardRect. The plate is centred and Plate.Size.X.Scale x the billboard width wide (0.88 x 150 = 132). Its bottom is the billboard's bottom plus Plate.Position.Y.Offset (-4), and it is Plate.Size.Y.Offset tall (40). Read these once from Assets.Ui.FolkBadge.Plate at init.
    - left = x0, or x0 + Plate.SunHat.Position.X.Offset (-8) while the SunHat shows (the growers).
  - anchor (only when tag is nil):
    - a person whose badge is not drawn now: anchorOf(badge, head.Position, view);
    - a person with no badge: head.Position + view.UpVector * FairLife.badgeOffset(model, head).Y, the point say() gives the card.
  - point stays head.Position.
- H3 Size in code: s is the holder's AbsoluteSize divided by PopScale.Scale (the unscaled size), as place() does for the Bubble.
- H4 TagHello's dock. Work in GUI px (FolkTalk px minus _gui.AbsolutePosition), with gap = Bubble.TagGapPx (4), m = Bubble.EdgeMarginPx (8) and cy = the plate's middle.
  - Candidates, in order:
    1. Right: (x1 + gap + s/2, cy).
    2. Left: (left - gap - s/2, cy).
    3. Top: ((x0 + x1)/2, y0 - gap - s/2). The top centre clears the sun hat.
  - A candidate is free when its s x s rect:
    - sits inside the gui area inset by m;
    - meets no visible HUD row piece (the five that place() pushes below);
    - on touch, meets neither place()'s move zone nor its jump zone;
    - meets no other tag that would be drawn now, aside or not, using Hud's meets rule with RowYield.MarginPx 6 (touching is not meeting).
  - Keep the current side while it stays free; otherwise take the first free candidate.
  - If none is free, use Right clamped into the area. On touch the zones still win, as in place(): move it up above the zone. Set HelloDock "Edge" if this moves it off its candidate.
  - Changing sides, or switching between TagHello and HelloFloat, shows the new one with a pop and no sound and hides the old one at once.
- H5 HelloFloat:
  - The holder's AnchorPoint (0.5, 1) puts its bottom centre on the anchor's screen point, and the Tail points down at the head.
  - Clamp it into the area inset by m. On touch, keep its bottom above any zone it would meet (y <= zone top - m).
  - Off screen (Z <= 0, or the point outside the area), use place()'s C1 rule:
    - set AnchorPoint (0.5, 0.5) and pin the float to the nearest edge;
    - move Button.Tail to that side with the TAIL table's UDim2s;
    - set HelloDock "Edge";
    - restore AnchorPoint (0.5, 1) and the Tail at (0.5, 1) once it is back on screen.
- H6 Leave and return:
  - offer() returns nil for everyone while os.clock() - _lastTapAt < Talk.TapCooldownSeconds (5). That is talkTo's own gate, so a dead button never appears on a neighbour.
  - offer() also returns nil while the card shows a line the player asked for. Add a _currentRequested flag, set in talkTo and cleared in close. The button waits for whichever of the two ends later.
  - On the press, the next frame's focus is -1. The holder leaves (Fx.tween PopScale to 0.85, 0.2 s Quad In), then goes Visible false, token-guarded like setShown.
  - It returns with a pop (Fx.popIn(PopScale, 0.7), 0.18 s Back Out) once the answer is over and the player is still in reach.
  - Sound:
    - UiTap plays on a new offer's first show, as setShown does today.
    - The return to the same person is silent. Remember _answeredPrompt = _offer.prompt in activateOffer. A show for that prompt is silent and clears it; any other show clears it and plays UiTap.
    - On a button press, the sound is ButtonFeel's UiTap.
    - On E, play UiTap in ActionBubble's PromptTriggered offer branch. E only reaches an offer that exists, so it is always after the cooldown.
    - On a world tap on the person, FolkTalk.tapped plays UiTap only when talkTo accepts. Make talkTo return true once it passes the cooldown.
- H7 The HUD row yields to the button:
  - FolkTalk.badgeFootprint keeps today's focus condition. It emits kind "Badge", speaker person.id, and the union of the drawn billboard rect and ActionBubble.helloRect().
  - helloRect() is new: the shown holder's rect in that same space (AbsolutePosition and AbsoluteSize, plus _gui.AbsolutePosition), or nil when nothing shows.
  - With no badge drawn, it emits helloRect() alone.
  - The result: a HUD piece under the button fades instead of covering it, and a tap on the button reaches it (ActionGui 20 is above HudGui 10).
  - Do not use pushBelow for these two; they stay on the tag.
- H8 #94, the tags make room:
  - Protected rects this frame. The pass does nothing when neither exists.
    - (a) The Say hello target: the plate with its hat, united with helloRect(), while the Talk offer has the focus.
    - (b) The line: cardFootprint's rect united with the speaker's drawn badge, while the FolkSay card shows.
  - Other tags: every other badge that its owner's rule would draw now, within its MaxDistance and with its anchor at Z > 0. That means FairFolk's person.badge and FairLife's host and keeper badges.
    - When its billboardRect meets a protected rect grown by RowYield.MarginPx 6: set Enabled = false and tagAsideUntil = now + RowYield.HoldSeconds (0.6), refreshed every frame it still meets.
    - After that, the pass shows it again by its owner's rule. The pass has to do this itself, because no fade may be running to rewrite it.
  - The protected person's own badge is never aside: clear its tagAsideUntil and show it at once.
  - badgeShown must test the owner's rule, not Enabled. Otherwise a target or a speaker would drop to the float or the low card for 0.6 s.
  - Writers, following the badgeAside and bubbleUntil pattern:
    - FairFolk.setAlpha (line 528): badge.Enabled = alpha < 1 and os.clock() >= person.tagAsideUntil.
    - FairLife.setVisible (line 665): add "and os.clock() >= npc.tagAsideUntil".
    - FairLife.badgeAside's restore (line 411): the same addition.
  - Where: a new FolkTalk.onRender in FairClient's render list, after FairFolk and before Hud, so the people have moved and the button is placed. FairLife needs a small accessor for its two badges.
  - Cost: at most about 14 projections and rect tests a frame, and only while something is protected. Numbers only, as in the yield.
  - Hook: a local attribute TagAside = true on a BillboardGui while it is aside.
- H9 Marmalade (client only, in FairLife's ambient loop):
  - Init, in startAmbient:
    - Find ClientState.mapChild({"Hub","SeedStall","Marmalade"}), its Head and Tail, Head.NeckPivot and Tail.TailPivot. If any is missing, skip her, with at most one warn.
    - Read headRest, tailRest and both pivots' WorldCFrames once. She is anchored and the server never moves her.
  - Each frame:
    - Move her only while the camera is within Folk.NearStuds (60) of Body and GuiService.ReducedMotionEnabled is false. Otherwise ease her back to rest and stop writing.
    - Tail flick:
      - After a wait of Cat.TailRestSeconds {4, 8} (Random), run one flick lasting Motion.FloatSeconds (2.5 s).
      - Angle: a = Cat.TailSwingDegrees (12) * sin(pi * t / FloatSeconds), so it goes 0, then 12, then 0.
      - Write: Tail.CFrame = tailPivot * CFrame.Angles(0, -math.rad(a), 0) * tailPivot:Inverse() * tailRest.
      - The minus sign swings the tip away from her body (world +Z at the contract's yaw). It never swings toward the body.
    - Head glance:
      - While the player's HumanoidRootPart is within Cat.GlanceStuds (12) of NeckPivot, measured flat:
        - target = clamp(atan2(-d.X, -d.Z), +-rad(Cat.HeadTurnDegrees 60)), where d = neck:PointToObjectSpace(root.Position);
        - she watches for Cat.WatchSeconds (4), looks ahead for Cat.LookAwaySeconds {3, 6}, then watches again, so she never stares.
      - Out of range, target = 0.
      - Easing: yaw += (target - yaw) * (1 - exp(-dt / (Motion.SettleSeconds / 3))).
      - Write: Head.CFrame = neck * CFrame.Angles(0, yaw, 0) * neck:Inverse() * headRest.
  - Cost: 0 to 2 CFrame writes a frame, and none while she rests. The writes are local, like the bunting sway.
  - Hook: CatWatching (boolean) on the Model, set locally on change.
  - No purr: I found no Roblox-authored library audio for one, so there is no Audio key.
- H10 Content.ArchTitle = "Heavyweight Harvest". StageService writes it to the arch's two TextLabels by path. The GM already set those in Studio; this change stops the old name coming back on a server start.
- H11 New keys:
  - Balance.Bubble.TagGapPx = 4.
  - Balance.Cat = { GlanceStuds = 12, HeadTurnDegrees = 60, WatchSeconds = 4, LookAwaySeconds = { 3, 6 }, TailSwingDegrees = 12, TailRestSeconds = { 4, 8 } }.
  - Content.Attributes: HelloDock, HelloFor, TagAside, CatWatching.
  - Content.ArchTitle changed (H10).
  - Reused, not new: Motion.PopSeconds, LeaveSeconds, SettleSeconds and FloatSeconds; RowYield.HoldSeconds and MarginPx; Bubble.EdgeMarginPx and the touch zones; Folk.NearStuds; FolkTalk.TapCooldownSeconds; Audio.UiTap.
  - No new Audio or Fx keys.
- KIT (moment | motion | sound | about how long):
  1. In reach, a new person | pop from 0.7 | UiTap | 0.18 s
  2. Following the tag | position set every frame | none | -
  3. Side change, or tag to float | pop at the new place | none | 0.18 s
  4. Press the button | PressScale 0.94 (ButtonFeel) | UiTap | 0.08 s
  5. Press E, or tap the person | - | UiTap, once, on acceptance | -
  6. Answer begins | leave to 0.85, then hidden | none | 0.2 s
  7. They turn to you | settle (FairFolk.turnToward) | none | 0.35 s
  8. Wave or their line | Wave, or the card's pop | as today | 1.75 s, or 4-6 s
  9. The button returns | pop | none | after 5 s or the line, whichever is later
  10. A neighbour's tag steps aside | hidden at once | none | back 0.6 s after it clears
  11. Out of reach, or the focus moves elsewhere | leave | none | 0.2 s
  12. Marmalade's tail | 0 to 12 degrees and back (float) | none | 2.5 s, every 4-8 s
  13. Marmalade's glance | settle-follow, at most 60 degrees | none | 4 s watching, 3-6 s looking away
- OPEN QUESTIONS:
  1. Where does Marmalade sit (issue #1)? Either clear StallBody's goods, which is the board's spot and the world-builder's call, or use the README's sign-and-roof fallback, which needs no union change but puts her higher and harder to see while shopping. Aiden saw the counter spot on the board, so the GM may want to tell him if the fallback is chosen.
  2. Should the host's and the keeper's engine chat bubbles also be protected from neighbouring tags? My default is no: the bug names the speaker's tag and the hello target, and badgeAside already handles the speaker's own badge. Add the kind only if a play capture shows a neighbour's tag over a host line.
  3. Bubble.Buttons.TalkButton can be deleted once ActionBubble stops listing it in LABEL_COPY and WIDTH (issue #2).

ISSUES:
- #1 [MEDIUM]: Marmalade's board spot is taken by StallBody's own counter goods
  Location: Workspace.Map.Hub.SeedStall.StallBody, world x -40..-39, y 4..6, z 3..6 (and the mirror image at z -6..-3); recipe T-Interactive/games/giant-pumpkin/world/03b-hub-unions.luau lines 131-139
  Expected: the counter's +Z end free for a 2 x 2 stud cat (board #cat: on the end of the counter, by the customer side)   Actual: Drop 1's crate and three seed packets fill the back half of the counter there; only the 1-stud front strip (x -39..-38) is free, and she is 2 studs deep
  Impact: placed as drawn, she would cut into the goods; the cat Aiden picked has no seat until this is settled
  Fix: world-builder — subtract that box from StallBody (one SubtractAsync, 0 parts) and place her per the README contract; or the Game Master picks the contract's sign-and-roof fallback
- #2 [LOW]: The Bubble's TalkButton becomes dead UI
  Location: StarterGui.ActionGui.Bubble.Buttons.TalkButton
  Expected: no hidden button that nothing shows   Actual: kept, because ActionBubble.init's LABEL_COPY loop needs it (ClientState.need)
  Impact: none for the player; a stale Name for any test that still looks for it
  Fix: luau-scripter — drop TalkButton from LABEL_COPY and WIDTH (keep MODE_BUTTONS.Talk for bestOffer's filter); then experience-designer deletes the instance

WAITING ON AIDEN:
- None

READY FOR REVIEW
