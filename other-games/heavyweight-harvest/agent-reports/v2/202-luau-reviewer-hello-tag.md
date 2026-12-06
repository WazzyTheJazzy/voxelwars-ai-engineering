=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 (named "Heavyweight Harvest" on Roblox since 21 Oct), Drop 4.1.3 "The fair's people", code review 1
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/202-luau-reviewer-hello-tag.md
Architecture:
- reports/v2/200 (H1-H11 and the KIT), 201 and 198;
- architecture-v2-drop5.md GM decisions 43-45;
- the talk flow and the row yield, as the FolkTalk, ActionBubble and Hud headers carry them (architecture-v2-drop4-1 S2, handoff 179; reviews 147-183).
Task: review the seven scripts report 201 changed (`git diff 5c17de9 ea122fa`): Say hello on the name tag, #94's step-aside, Marmalade's motion and the arch title.
Scope: MEDIUM (7 scripts, a new UI subsystem and a new render step).
- Read in full: FolkTalk (1,152 lines), ActionBubble (1,501) and FairClient (387).
- FairLife, FairFolk, Balance and Content: their whole diffs, plus every function the hunks sit in or touch:
  - FairLife: makeBadge, setup, badgeAside, setVisible, release, the cat code, onRender, startAmbient and init;
  - FairFolk: setAlpha, park/unpark, onRender, newPerson and init's badges.
- 21 integration points checked:
  - ButtonFeel; Fx.popIn and Fx.tween; ClientState.setHook, find, mapChild and flatDistance;
  - Hud's RowYield driver; StageService's ArchTitle path;
  - the FolkBadge and FolkSay templates; ActionGui's two holders;
  - the README's Marmalade contract;
  - every `badge.Enabled` writer, every reader of ActionBubble, every camera writer among the render steps.
- Out of scope: the rigs and the world, the visuals (ui-designer, experience-designer), and every other script (unchanged from 5c17de9).
Completeness: every in-scope script or region was read to its end. Studio equals the mirror for all seven, read in Edit:

| Script | Bytes | djb2 |
|---|---|---|
| Balance | 31,884 | 493771945 |
| Content | 81,978 | 1564408059 |
| FairFolk | 69,288 | 53466083 |
| FairLife | 55,649 | 1465711261 |
| ActionBubble | 57,082 | 174307115 |
| FolkTalk | 43,675 | 2138006756 |
| FairClient | 14,989 | 3553303297 |

Play session: none. I made Edit reads only. DevPlayLock was unset, and I started no session: my role never starts one, whatever the offer.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED. 53 scripts; 0 findings in remote-audit, exploit-lint, content-lint, schema-guard (v3 63511b45536c0867, unchanged), Selene and StyLua (reports/v2/gate-d413-code1.json).

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 0)

#1 [MEDIUM]: Say hello docks one frame behind a walking person's name tag
Location: StarterPlayer.StarterPlayerScripts.FairClient:320-337 (renderSteps), with the header at :8-10 and :26-27 (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/FairClient.client.luau, same lines)
Expected: KIT 2, "following the tag, position set every frame": TagHello stands Bubble.TagGapPx (4 px) off the plate where the engine draws it.
Actual: the button is placed from where the person stood last frame:
- ActionBubble.onRender is the 4th render step. Its focus builds the Talk offer, so FolkTalk.describeOffer projects every head before FairFolk.onRender, the 12th step, moves the people in its one BulkMoveTo (FairFolk:964-965).
- The FolkBadge then draws at the moved head.
- A stroller moves 3.5-7 studs/s (Folk), which is 0.06-0.12 stud a frame at 60 fps.
- At a typical 15 studs from the camera that is about 3-6 px on 1080p (f ≈ 771 px), and about the same on a 30 fps phone. That equals the 4 px gap.
- So the button touches or overlaps the plate while the walker heads toward its side, and stands about 8-10 px off while it walks away.

The old bubble had the same lag, hidden by its 14 px gap and its size.
Impact: the docked button rubber-bands against the tag of every walking fairgoer, and walkers are a common Talk target (FairFolk.canAnswer offers a walker while its head can turn).
Fix: luau-scripter: move the ActionBubble step after FairFolk and before FolkTalk. This is safe:
- Only FolkTalk reads ActionBubble's per-frame state (focusedOffer and helloRect, in FolkTalk.onRender and in the Hud yield). `grep "ActionBubble."` over the client finds FairClient and FolkTalk only, and both readers stay after the move.
- Every step that moves the camera (Trail :287, PatchView :630, WeighIn :823-825) or the people (FairLife, FairFolk) then runs before the bubble.
- The slot, bed and stall targets do not move.
- The header lines follow the move.

Current code (header, :8-10):
```lua
-- render-step dispatcher (just after the camera: flyers, the trail, proxies, the bubble, the quick
-- copies, the weigh-in camera, the podium, people, the cart, the countryside, the growers' giants,
-- the fair's folk, the face picker's reach, the evening's motes and moon) and the one Heartbeat
```
Replacement code (complete function or block, paste as-is):
```lua
-- render-step dispatcher (just after the camera: flyers, the trail, proxies, the quick copies, the
-- weigh-in camera, the podium, people, the cart, the countryside, the growers' giants, the fair's
-- folk, the bubble, the face picker's reach, the evening's motes and moon) and the one Heartbeat
```
Current code (header, :26-27):
```lua
-- Drop 4.1.3 (buglist #94, experience handoff 200 H8): FolkTalk.onRender, the name tags making
-- room for a line and for Say hello, runs right after FairFolk's step, before Hud's.
```
Replacement code (complete function or block, paste as-is):
```lua
-- Drop 4.1.3 (buglist #94, experience handoff 200 H8): the bubble's step moves after FairFolk's, so
-- Say hello docks to a name tag where it is drawn this frame, and FolkTalk.onRender, the name tags
-- making room for a line and for Say hello, runs right after it, before Hud's.
```
Current code (:320-337):
```lua
local renderSteps = steps({
	{ "Fx", Fx.onRender },
	{ "Trail", Trail.onRender },
	{ "PatchView", PatchView.onRender },
	{ "ActionBubble", ActionBubble.onRender },
	{ "WeighQueue", WeighQueue.onRender },
	{ "WeighIn", WeighIn.onRender },
	{ "Podium", Podium.onRender },
	{ "FairLife", FairLife.onRender },
	{ "SeedCart", SeedCart.onRender },
	{ "CountrysideLife", CountrysideLife.onRender },
	{ "GrowerBeds", GrowerBeds.onRender },
	{ "FairFolk", FairFolk.onRender },
	{ "FolkTalk", FolkTalk.onRender }, -- Drop 4.1.3: after the folk have moved, before Hud
	{ "Season", Season.onRender },
	{ "FairEvents", FairEvents.onRender },
	{ "Hud", Hud.onRender }, -- Drop 4.1.1: last, so the lines' footprints are this frame's
})
```
Replacement code (complete function or block, paste as-is):
```lua
local renderSteps = steps({
	{ "Fx", Fx.onRender },
	{ "Trail", Trail.onRender },
	{ "PatchView", PatchView.onRender },
	{ "WeighQueue", WeighQueue.onRender },
	{ "WeighIn", WeighIn.onRender },
	{ "Podium", Podium.onRender },
	{ "FairLife", FairLife.onRender },
	{ "SeedCart", SeedCart.onRender },
	{ "CountrysideLife", CountrysideLife.onRender },
	{ "GrowerBeds", GrowerBeds.onRender },
	{ "FairFolk", FairFolk.onRender },
	-- Drop 4.1.3: the bubble and Say hello after the folk have moved, so the button docks to the
	-- name tag where the engine draws it this frame (not one frame behind a walker)
	{ "ActionBubble", ActionBubble.onRender },
	{ "FolkTalk", FolkTalk.onRender }, -- Drop 4.1.3: after the folk and Say hello, before Hud
	{ "Season", Season.onRender },
	{ "FairEvents", FairEvents.onRender },
	{ "Hud", Hud.onRender }, -- Drop 4.1.1: last, so the lines' footprints are this frame's
})
```

#2 [MEDIUM]: Say hello covers the line of the person it is for
Location: StarterPlayer.StarterPlayerScripts.Client.FolkTalk:686-721 (offer), with the header at :49-51 (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FolkTalk.luau, same lines)
Expected: the person's own line stays readable while Say hello is offered for them. H6 already holds the button away for a line the player asked for.
Actual: H6 holds the offer only while `_currentRequested`. A line the person starts on its own leaves Say hello in place; such a line follows FairFolk's Notice, which fires within Folk.GlanceStuds 15, while the offer reaches 12.
- **A badgeless speaker** (board, parent and child: Content rows with lines but no name or role, so no FolkBadge):
  - HelloFloat's bottom sits on the tag's anchor (H5).
  - say() lowers the card to NO_BADGE_OFFSET, so the card's bottom is 8 px above that same anchor. The FolkSay template read in Edit: a 290 x 170 billboard, SizeOffset (0, 0.5), Card AnchorPoint (0.5, 1), Label at most 260 x 60.
  - The 44-56 px float therefore covers the lower 36-48 px of a card about 60 px tall.
- **A badged speaker** with a Top dock (used when Right and Left are blocked): the button spans about anchor -104 to -48 px, while the raised card's bottom is at anchor -66. About 18 px of the line is covered.

Impact: past the tutorial, the first approach to board or the family can bring their greeting ("BoardHello", "KidHello") under "Say hello", unreadable. 201's play could not see this: it ran at TutorialStep 0, the quiet start, with no lines.
Fix: luau-scripter applies the rule below. The experience-designer confirms the rule, since H5 and H6 do not cover a line from the person Say hello is for.
- There is no offer while the nearest answerable person is the card's speaker.
- A Say hello that was showing for that person comes back in silence once the line closes (ActionBubble.noteAnswered: H6's quiet return).
- Nothing is lost: pressing during the person's own line could only make them wave, because talkTo starts no line while one shows.

Current code (header, :49-51):
```lua
-- for ActionBubble's TagHello and HelloFloat. There is no offer during TapCooldownSeconds or while
-- the card shows a line the player asked for, and a world tap's request plays UiTap only when it
-- is taken. The talk target's footprint joins Say hello's own rect (ActionBubble.helloRect).
```
Replacement code (complete function or block, paste as-is):
```lua
-- for ActionBubble's TagHello and HelloFloat. There is no offer during TapCooldownSeconds, while
-- the card shows a line the player asked for, or while the nearest person speaks (review 202 #2),
-- and a world tap's request plays UiTap only when it is taken. The talk target's footprint joins
-- Say hello's own rect (ActionBubble.helloRect).
```
Current code (:686-721):
```lua
-- ActionBubble's Talk offer: the nearest shown person with words (and a TalkPrompt) within
-- Ui.PromptDistanceStuds of the character that can answer now (FairFolk.canAnswer: a walker only
-- while its head can turn to the player, decision 31), at its head; nil when none is. Drop 4.1.3
-- (H6): nil for everyone during the player's own cooldown (talkTo's gate, so no dead Say hello) and
-- while the card answers a request, whichever ends later; and the offer describes its tag (H2).
local function offer(): Offer?
	if _currentRequested or os.clock() - _lastTapAt < Talk.TapCooldownSeconds then
		_offerSpeaker = nil
		return nil
	end
	local root = ClientState.root()
	local best: Speaker? = nil
	local bestDistance = Balance.Ui.PromptDistanceStuds
	if root then
		local here = root.Position
		for person, speaker in _speakers do
			local shown = not person.parked and person.alpha <= 0 and not person.switching
			if speaker.prompt and person.head and shown then
				local distance = (person.root.Position - here).Magnitude
				if distance <= bestDistance and FairFolk.canAnswer(person, here) then
					best, bestDistance = speaker, distance
				end
			end
		end
	end
	_offerSpeaker = best
	local head = if best then best.person.head else nil
	if best == nil or head == nil then
		return nil
	end
	_offer.distance = bestDistance
	_offer.point = head.Position
	_offer.prompt = best.prompt
	describeOffer(best, head)
	return _offer
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- ActionBubble's Talk offer: the nearest shown person with words (and a TalkPrompt) within
-- Ui.PromptDistanceStuds of the character that can answer now (FairFolk.canAnswer: a walker only
-- while its head can turn to the player, decision 31), at its head; nil when none is. Drop 4.1.3
-- (H6): nil for everyone during the player's own cooldown (talkTo's gate, so no dead Say hello) and
-- while the card answers a request, whichever ends later; and the offer describes its tag (H2).
-- Review 202 #2: nil too while that nearest person is speaking, so Say hello never stands on its
-- line (a badgeless speaker's card is where HelloFloat would be; a Top dock covers a badged one's);
-- a Say hello that showed for it comes back in silence once the line closes.
local function offer(): Offer?
	if _currentRequested or os.clock() - _lastTapAt < Talk.TapCooldownSeconds then
		_offerSpeaker = nil
		return nil
	end
	local root = ClientState.root()
	local best: Speaker? = nil
	local bestDistance = Balance.Ui.PromptDistanceStuds
	if root then
		local here = root.Position
		for person, speaker in _speakers do
			local shown = not person.parked and person.alpha <= 0 and not person.switching
			if speaker.prompt and person.head and shown then
				local distance = (person.root.Position - here).Magnitude
				if distance <= bestDistance and FairFolk.canAnswer(person, here) then
					best, bestDistance = speaker, distance
				end
			end
		end
	end
	if best ~= nil and best == _current then
		if best == _offerSpeaker and ActionBubble.focusedOffer() == _offer then
			ActionBubble.noteAnswered(best.prompt) -- it left for the line: back in silence
		end
		best = nil
	end
	_offerSpeaker = best
	local head = if best then best.person.head else nil
	if best == nil or head == nil then
		return nil
	end
	_offer.distance = bestDistance
	_offer.point = head.Position
	_offer.prompt = best.prompt
	describeOffer(best, head)
	return _offer
end
```
Why this works:
- noteAnswered is called once, on the line's first frame. focusedOffer() still reports last frame's focus there, so it fires only when Say hello was showing for that person. From the next frame `_offerSpeaker` is nil.
- The line's own protection (H8 b) keeps the card clear of other tags meanwhile.
- When close() clears `_current`, the offer returns, and ActionBubble's fresh show is quiet for that prompt.

KID SAFETY:
- Paid grants: no purchase path was touched. The only grant site is still ProcessReceipt, at MonetizationService:385, outside this diff.
- ProcessReceipt count: 1, unchanged.
- PolicyService: not applicable. There are no paid random items and no trading.
- Free text between players: none.
  - TagHello and HelloFloat contain only Frames, ImageButtons and TextLabels (Icon, KeyHint, Label), with no TextBox (tree read in Edit).
  - The float's words are Copy.ButtonTalk.
  - The arch title is Content text.
- Client-supplied amount/reward/position/outcome: none.
  - No remote was added.
  - A press runs FolkTalk.talkTo locally: a turn, a wave or a fixed Content line.
  - ArchTitle is the only server-read change.

VERIFIED CORRECT:
- **Security:**
  - The new code is client-local presentation only: GUI placement, BillboardGui.Enabled, local attribute hooks (setHook writes only on change), and Marmalade's local CFrames on anchored parts the server never moves.
  - StageService writes Content.Text.ArchTitle by its exact path (StageService:729-730). In Edit, FairPaths.FairArch.SignBoard.SignGui.TitleLabel reads "Heavyweight Harvest".
  - No TextLabel in Workspace, StarterGui or ReplicatedFirst, and no code string, still holds "Giant Pumpkin".
- **H1-H11 against the code:**
  - **H1:**
    - A Talk focus hides the Bubble (`setShown(mode ~= "" and not talk)`) and shows TagHello when offer.tag exists, else HelloFloat. popHello hides the other holder at once, so never both.
    - `MODE_BUTTONS.Talk = {}` keeps bestOffer's filter working.
    - TalkButton is out of WIDTH and LABEL_COPY, no script names it (grep: 0 hits), and it is Visible false in Studio, so it can be deleted.
    - Both Buttons call activateOffer only while `_focusSlot == PROVIDER_FOCUS`.
    - render writes the float's Label and both KeyHints. The HelloDock and HelloFor hooks sit on Bubble, and Mode stays "Talk".
  - **H2:**
    - id is set.
    - The tag comes from FolkBadge.Plate, read once as a share-plus-px box. In Edit: AnchorPoint (0.5, 1), position (0.5, 0, 1, -4), 0.88 x 40 px; SunHat at (0, -8, 0, -16), 34 x 24.
    - The tag is set only while badgeShown and Z > 0. Its left end is the hat's for a hat-wearer.
    - Otherwise the anchor is used: anchorOf, or head + up x badgeOffset.Y with no badge.
    - `others` lists every other drawn tag, stepped aside or not.
  - **H3:** the holder's size is AbsoluteSize / max(PopScale.Scale, 0.01).
  - **H4:**
    - sideAt gives Right, Left (from the hat) and Top, each TagGapPx off the plate.
    - freeAt rejects a candidate that leaves the margin inset, meets one of the five HUD pieces that is Visible, meets a touch zone on touch, or meets another tag grown by MarginPx. RowYield fades a NumberValue and never Visible, so the dock and the yield cannot feed back.
    - The current side is kept while it stays free.
    - With none free: Right, clamped and lifted, reading "Edge" only if that moved it.
  - **H5:**
    - AnchorPoint (0.5, 1) on the anchor, clamped and lifted.
    - Off screen, place()'s C1 pin: AnchorPoint (0.5, 0.5) and the Tail from TAIL (in Edit: Tail AnchorPoint (0.5, 0.5) at (0.5, 1), turned 45 degrees).
    - Both are restored on screen.
  - **H6:**
    - offer() is nil during TapCooldownSeconds and while `_currentRequested`. That flag is set in talkTo with a line and cleared by that line's own close; one line at a time, so it cannot strand.
    - talkTo returns true once past the cooldown.
    - UiTap plays on:
      - a fresh show; it is quiet for `_answeredPrompt`, which every fresh show clears;
      - E, once, in PromptTriggered;
      - a button press, through ButtonFeel, which wires every GuiButton in ActionGui and plays UiTap on Activated;
      - FolkTalk.tapped, only when talkTo accepts, together with noteAnswered.
    - The leave is a 0.2 s tween to 0.85, then a token-guarded hide. A later pop's tween overrides it and the token cancels the hide.
  - **H7:**
    - badgeFootprint emits the drawn billboard united with helloRect, or helloRect alone.
    - helloRect is nil while nothing shows or a holder is leaving.
    - Neither holder uses pushBelow.
  - **H8:**
    - The badge writers are complete:
      - FairFolk.setAlpha is the only writer for FairFolk people, released fairgoers included (FairLife.release takes them out of its fades).
      - The host and keeper have FairLife.setVisible, badgeAside's restore and setTagAside.
      - Each writer honours tagAsideUntil. grep finds no other `badge.Enabled` write in FairFolk, FairLife or FolkTalk.
    - personDrawn and badgeDrawn ignore the step-aside, so neither the dock's `others` nor the target's tag reacts to it.
    - standAside refreshes the hold on every frame a badge still meets.
    - The expiry loop runs after the visit in the same frame, so a badge never hides and shows within one frame.
    - The pass keeps running while anything is aside, and every exit restores by the owner's rule: restorePerson or restoreNpc. A parked person's badge leaves with its rig.
    - The target's and the speaker's own badges come back at once.
    - A host bubble and a step-aside compose in either order: each restore waits out the other's time.
  - **H9:** see Memory and lifecycle.
  - **H10:** Content.Text.ArchTitle.
  - **H11:**
    - Bubble.TagGapPx = 4.
    - Balance.Cat: all six keys are read.
    - The four new Attributes are all used.
- **The Talk flow (no regression found):**
  - **The TalkPrompt** is on only while its offer has the focus (setPrompts, unchanged), so E is dead exactly while the button is.
  - **E** plays one UiTap and takes the offer.
  - **A world tap:**
    - it plays UiTap only on acceptance and is silent during the cooldown;
    - tapTargets still lists the near speakers, so a tap never falls through to the stall;
    - a GUI press is processedByUI and never reaches onTap.
  - **The quiet start:** the person still waves without a line, and `_currentRequested` stays false, so the button returns after 5 s.
  - **FolkSay:**
    - say(), the gaps, the priorities and onSecond are unchanged.
    - badgeShown now reads the owner's rule, so a card over a stepped-aside speaker stays raised and its badge returns at once.
  - **The cooldown** hides the offer for everyone, as H6 asks.
- **Memory and lifecycle:**
  - **Connections and tokens:**
    - No connection is made outside init (bindButtons adds two Activated connections).
    - Every leave delay is token-guarded, and the Fx tweens are fire-and-forget.
    - The aside sets hold only persistent records.
    - The offer, tag, others and protected-rect records are reused every frame.
  - **Marmalade now:** she is absent in Studio. findCat returns silently: no warning and no CatWatching hook.
  - **Marmalade partly built:** she warns once and stays still.
  - **Marmalade present:**
    - Her rest CFrames and pivots are read once; StreamingEnabled is false, so startAmbient sees the whole Map at init.
    - She moves only while the camera is within Folk.NearStuds and reduced motion is off. That read is pcall'd and skipped by short-circuit when the camera is far.
    - The tail flick is 12·sin(πt/2.5), with its tip swinging to her +X, away from her body, which matches the README contract.
    - The head yaw is atan2(-x, -z) toward the player, clamped to ±60 degrees, watching 4 s and looking away 3-6 s.
    - There are at most 2 writes a frame, each only on a change above 1e-4 rad.
    - At rest she is written once, and each later frame returns early.
- **Cross-system:**
  - ActionGui has DisplayOrder 20 and CoreUISafeInsets.
  - TagHello and HelloFloat each carry what ActionBubble.init `need`s:
    - TagHello: AnchorPoint (0.5, 0.5), PopScale, a Button with PressScale and KeyHint;
    - HelloFloat: AnchorPoint (0.5, 1), PopScale, a Button with Label, Tail and KeyHint.
  - FolkTalk starts only when FairFolk runs.
  - FairLife.onRender(dt) receives FairClient's dt.
  - Content's uniqueness assert holds; 201's boot counted 27 modules.
- **Conventions:**
  - --!strict is line 1 of all seven.
  - The new tunables are Balance keys, and the rest are named constants (MIN_POP_SCALE, CAT_STILL_RADIANS, the DOCK words).
  - task.* only.
  - No new line is over 100 columns. The three 101-102 column comments in FolkTalk date from 4.1.1.
- **Performance:**
  - About 28-30 WorldToScreenPoint calls a frame while a Talk offer has the focus (201 #5): accepted, numbers only.
  - One small per-frame allocation: the badgeless float's anchor calls FairLife.badgeOffset, which builds `model:GetChildren()` while HelloFloat shows for board, parent or child. Acceptable.
- **Not confirmed** (for roblox-playtester and computer-player):
  - 201 #1's list: the line's protection (b), the Top dock, the touch zones at 844x390, the world tap's silent return, the float for a badged person beyond 50 studs, and Marmalade moving once she is seated.
  - #1 after the fix: bind a render step after FairClient's and compare TagHello's centre with the Right candidate computed from the head's position while a stroller crosses the view. Expect 1 px or less (about 3-6 px today).
  - #2 after the fix: past TutorialStep 3, approach board. His line shows clear, and Say hello returns silently when it closes.
  - Script Analysis (strict) of the seven scripts in Studio; no analyzer is available here.
  - For the experience-designer's look pass (no code involved):
    - TagHello's KeyHint overhangs the button by 6 px right and 4 px down, and its static Halo (1.22) by about 6 px. On the Left dock both meet the plate by about 2 px at the 4 px gap.
    - The SunHat is turned -14 degrees, so its true left corner is about 2.4 px past the x0 - 8 that H2 measures from. The Left dock still clears it by about 1.6 px.
    - A Top dock or a float can still stand over another person's line. This is rare: it needs both sides blocked right beside a speaker.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #2 are independent. Apply both in one install of FairClient and FolkTalk, then mirror and gate, then the playtester's run with the steps under Not confirmed.

With exactly these blocks applied to ea122fa, my scratch build measures:

| Script | Bytes | Lines | djb2 |
|---|---|---|---|
| FairClient | 15,268 | 390 | 3647608799 |
| FolkTalk | 44,228 | 1,162 | 246938840 |

Both pass StyLua 2.5.2 --check and Selene 0.29.0 with the game's configs.

201's other items:
- #2: the GM can delete TalkButton; no code needs it.
- #3: the world-builder's lock is clear now.
- #4: D17's base is the GM's.
- #5: accepted.

VERDICT: NEEDS FIXES
