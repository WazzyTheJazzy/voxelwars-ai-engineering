=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), fix round 4: wire the contest clarity pass (after fresh eyes failed)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697). Never saved or published.
Report path: T-Interactive/games/giant-pumpkin/reports/v2/67-luau-scripter-fixes-d2-4.md (returned here and not written; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (read A2, A3, A6, B4, B12, C4 and Game Master decisions 25, 28, 30, 31). Also read in full: reports/v2/66 (the contract), 65 (fresh eyes) and 64 (#1 and #2 = buglist #34 and #35).
Mode: E cross-cutting
Task: wire report 66's clarity pass on the client only, plus buglist #34 and #35:
- the copy and Balance rows;
- the host's first-weigh-in line through FairLife.hostTextNow;
- the First card's two beats, its resume and the CardBeat hook;
- the marker caption and the CaptionKind hook;
- the bubble clamps under the caption.
No server script, remote, saved field or GUI structure change.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
How every script was written: one guarded full-Source write per script, built in the chunk from Studio's own line ranges plus the new lines. Each chunk:
- proved Studio's current Source equal to the pristine copy (djb2 + bytes) before writing;
- proved the result equal to the target (djb2 + bytes);
- compile-checked it.
Every unchanged line is byte-identical.
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 439 -> 446 lines). Changes:
  - Contest gains CardFirstBeatSeconds 4, MarkerCaptionSeconds 4 and MarkerCaptionEntries 3.
  - #35's two comment lines go above CardPanelWaitSeconds, verbatim from re-review 64.
  - Two comment lines above CardMiniPodiumBeyondStuds say a first weigh-off's card shows the mini podium at any distance (decision 31), so that row's comment is not left stale.
  - No value changes. [rewrite]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 825 -> 834 lines). Changes:
  - Messages.FirstWeighIn (row 23, index unchanged): "Your first pumpkin! You're in the weigh-off contest!".
  - Copy.CardFirstDetail changed to "+{coins} coins · not top 3 this time".
  - Copy adds CardFirstRule, CardFirstGrowers, MarkerCaptionNext and MarkerCaptionCall: 93 -> 97 rows.
  - Attributes adds CardBeat and CaptionKind.
  - Every string is exactly as in report 66 CONTENT. [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.FairLife (ModuleScript, 681 -> 708 lines). Changes:
  - New FairLife.hostTextNow(key, text): it calls speak() at once, with no line-gap check and no head-clear wait. A waiting line keeps its pending slot. This is report 66 #1.
  - hudBottom also counts RoundMarker.Caption.Face's bottom while both Caption.Visible and RoundMarker.Visible are true (report 66 #3).
  - Header comment updated. [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.WeighIn (ModuleScript, 938 -> 940 lines). hostLine now speaks the first weigh-in's line through FairLife.hostTextNow instead of hostText; its comment is updated. Nothing else changed. [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.Satchel (ModuleScript, 717 -> 722 lines). Satchel.onSecond is replaced with re-review 64's block (buglist #34): the gift pop waits while MomentGui.ContestCard is Visible. Diffed byte-equal to the report's 31-line block. [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 735 -> 751 lines). hudRow also spans the caption's Face while both the caption and the marker show (report 66 #3). It still builds no table per frame. Header comment updated. [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript, 850 -> 982 lines). The marker caption (handoff item 4):
  - init: finds Caption, its PopScale and Face.CaptionLabel; hides it with CaptionKind "".
  - newcomer(): the kept ContestEntered is below MarkerCaptionEntries.
  - showCaption(kind): Next, Call (only while all five lanterns are lit), or Place (PlaceSoFar for places 1-3 with hook "Place", PlaceEntered for 4 with hook "Entered", nothing at 0).
    - It keeps one pending kind (the newest) while the marker is hidden.
    - It settles in from 6 px above at PopScale 0.85, holds SettleSeconds + MarkerCaptionSeconds, then leaves.
    - A newer caption bumps it to 1.06 and restarts the hold.
  - hideCaption.
  - Triggers:
    - public Hud.captionNext() fires "Next" after Motion.PopSeconds;
    - onRibbons: a join that turns the marker on;
    - renderPlace: a change to a place of 1 or more after the first draw, "Place" after 1 s;
    - renderPips: "Call" beside glowAtCall.
  - syncMarker shows a pending caption once the marker is back, after PopSeconds. [rewrite]
- StarterPlayer.StarterPlayerScripts.Client.ContestCard (ModuleScript, 698 -> 805 lines). Handoff item 3:
  - Result gains resume. New state: _current, _beat, _beatAt.
  - formOf and allGrowers are new. dress gains a beat argument:
    - First: beat 1 is CardFirst / CardFirstRule; beat 2 is CardThanks / (CardFirstGrowers or CardFirstDetail).
    - Placed-first: beat 2 turns its detail to CardFirstRule.
  - The mini podium shows when (far or result.first).
  - show:
    - a non-first card is unchanged;
    - a first card runs beat 1, turns at SettleSeconds + CardFirstBeatSeconds, and leaves at SettleSeconds + 2 × CardFirstBeatSeconds;
    - a resume comes back on beat 2 with the PlaceTag sound, no flights and no CardCount increment, and leaves after SettleSeconds + CardFirstBeatSeconds.
  - turn(token): dresses beat 2, bumps 1.06, plays PlaceTag, sets CardBeat 2 and _beatAt.
  - leave(token, early?):
    - The Moment and Panel handlers pass early = true.
    - An early leave of a first card, while _beat < 2 or beat 2 has had less than CardFirstBeatSeconds / 2, inserts a resume copy at the queue's front.
    - In the delayed end: CardBeat 0, then revealMarker as before, then Hud.captionNext() only when no resume was queued.
  - drop() calls Hud.captionNext().
  - Decision 25 is untouched: tryShow's first-result branch is unchanged, and a resume keeps first = true. [rewrite]

CHANGED SCRIPTS (Studio = gated copy; the other 32 scripts are byte-identical):
| Script (all ModuleScripts) | lines | bytes | djb2 |
|---|---|---|---|
| ReplicatedStorage.Shared.Config.Balance | 439 → 446 | 16408 → 16953 | 459288354 → 3521094151 |
| ReplicatedStorage.Shared.Config.Content | 825 → 834 | 26560 → 27208 | 253993608 → 771298009 |
| StarterPlayer.StarterPlayerScripts.Client.FairLife | 681 → 708 | 21357 → 22891 | 70029002 → 3580397629 |
| StarterPlayer.StarterPlayerScripts.Client.WeighIn | 938 → 940 | 33246 → 33451 | 1011614709 → 4128733184 |
| StarterPlayer.StarterPlayerScripts.Client.Satchel | 717 → 722 | 25810 → 26246 | 1332011498 → 3897043596 |
| StarterPlayer.StarterPlayerScripts.Client.ActionBubble | 735 → 751 | 25238 → 26258 | 631555800 → 2786790675 |
| StarterPlayer.StarterPlayerScripts.Client.Hud | 850 → 982 | 28057 → 33687 | 501942686 → 2961475345 |
| StarterPlayer.StarterPlayerScripts.Client.ContestCard | 698 → 805 | 25530 → 30779 | 672443159 → 2408896751 |
| djb2 sum over the 40 scripts | | | 77332436027 → 96455286551 |

REMOTES:
- None. No remote was added, removed or changed, and no server script was touched.
- The client sends nothing new. The 8 client FireServer calls are identical before and after; only their line numbers moved, in ActionBubble and Satchel (f4\fireserver-before.txt vs fireserver-after.txt).

INTERFACE CONTRACT:
- Attributes:
  - CardBeat (number) is set by Client.ContestCard on MomentGui.ContestCard and read by tests only. Values: 0 = no card; 1 while any card shows its first (or only) beat; 2 after a first weigh-off card's turn or on its resume.
  - CaptionKind (string) is set by Client.Hud on HudGui.RoundMarker.Caption and read by tests only. Values: "", "Next", "Call", "Place" (places 1-3) or "Entered" (outside the top three).
  - Read only (unchanged writers): ContestEntered (Player; GardenService.publish), read by Hud through ClientState.ribbons(); MarkerPlace and LanternsLit (Hud's own hooks); LastLineKey (host model; FairLife speak).
- Config keys:
  - Balance.Contest.CardFirstBeatSeconds = 4
  - Balance.Contest.MarkerCaptionSeconds = 4
  - Balance.Contest.MarkerCaptionEntries = 3
  - Content.Copy: CardFirstRule, CardFirstGrowers, MarkerCaptionNext and MarkerCaptionCall are new; CardFirstDetail changed. Reused: CardFirst, CardThanks, CardPlaced, Place1..3, PlaceSoFar, PlaceEntered.
  - Content.Messages[23] FirstWeighIn text: the server still sends b; the text ignores it.
  - Content.Attributes: CardBeat, CaptionKind.
- Module API:
  - FairLife.hostTextNow(key: string, text: string), new; its caller is WeighIn.hostLine.
  - Hud.captionNext(), new; its callers are ContestCard's leave (when no resume is queued) and drop, plus Hud's own onRibbons.
- Motion constants, named in the style of Hud's and ContestCard's existing handoff constants:
  - Hud: CAPTION_DROP_PX 6, CAPTION_POP_FROM 0.85, CAPTION_PEAK 1.06, CAPTION_PLACE_WAIT_SECONDS 1;
  - ContestCard: TURN_PEAK 1.06, BEAT_ONE/BEAT_TWO 1/2.
- Authority: the server still owns every entry, place, coin and kept count. The client changes only what it shows, and when.

INSTANCES CREATED:
- None.
  - The designer's HudGui.RoundMarker.Caption is used as built. Its template is unchanged: Visible false, CaptionKind "", label "".
  - ServerStorage DevContestRoundSeconds (an attribute) was set to 90 in Edit for the sessions, then removed.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; SCHEMA_VERSION 2, schema-guard hash f8bac6048cbe344a)

FIXES APPLIED:
- #34 [LOW] (buglist; re-review 64 #1) StarterPlayer.StarterPlayerScripts.Client.Satchel: Satchel.onSecond replaced with re-review 64's block. The gift pop also waits while MomentGui.ContestCard is Visible.
  - VERIFIED: the function in the new file (31 lines, from its comment to its end) diffs equal to report 64's replacement block (lines 87-117).
  - Gate clean.
  - Not exercised in play: every session stayed at TutorialStep below 6, so the gift never armed.
- #35 [LOW] (buglist; re-review 64 #2) ReplicatedStorage.Shared.Config.Balance: the two comment lines above CardPanelWaitSeconds.
  - VERIFIED: equal to report 64's block; no value changed; StyLua and Selene clean.
- Report 66 #1 [MEDIUM]: the host's line gap could drop the contest's first word (StarterPlayer.StarterPlayerScripts.Client.FairLife + Client.WeighIn). Fixed by FairLife.hostTextNow, called from WeighIn.hostLine.
  - VERIFIED in play (session D): HostCall spoke at 97801.350, and the first weigh-in's line followed at 97803.528. That is 2.178 s later, inside the 6 s Npc.LineGapSeconds that dropped it before (capture D1).
- Report 66 #3 [LOW]: bubbles did not clamp under the caption (Client.FairLife hudBottom + Client.ActionBubble hudRow). Both now count the caption's Face while both it and the marker are Visible.
  - VERIFIED by reading and by the gate. Not exercised in play: no NPC bubble or action bubble rose under a showing caption in these runs.

DIFFS (unified, against the gated copy at 039af5c = the pre-write Studio; exact file: scratchpad\d2-build\f4\f4-all.diff, 787 lines, 36608 bytes, djb2 1178903779):
```diff
--- a/src-mirror/ReplicatedStorage/Shared/Config/Balance.luau
+++ b/src-mirror/ReplicatedStorage/Shared/Config/Balance.luau
@@ -189,10 +189,17 @@
 		-- The result card (client: ContestCard) and the round marker (Hud).
 		ResultAtSeconds = 2.4, -- the card shows this long after the ContestCeremony row
 		CardHoldSeconds = 4, -- it holds this long, then leaves into the round marker
+		CardFirstBeatSeconds = 4, -- a first weigh-off's card holds each of its two beats this long
+		-- CardPanelWaitSeconds: a first weigh-off's result (row 27) never drops; it waits for the
+		-- panel however long (Game Master decision 25).
 		CardPanelWaitSeconds = 20, -- with the stall or satchel open it waits this long, then drops
+		-- CardMiniPodiumBeyondStuds: a first weigh-off's card shows the mini podium at any distance
+		-- (Game Master decision 31).
 		CardMiniPodiumBeyondStuds = 60, -- farther than this from the podium it adds the mini podium
 		PurseHoldMaxSeconds = 3.5, -- a named purse holder clears itself after this long
 		MarkerGlowSeconds = 1.2, -- the round marker glows this long at the call
+		MarkerCaptionSeconds = 4, -- a newcomer's caption under the round marker holds this long
+		MarkerCaptionEntries = 3, -- captions show while the kept ContestEntered is below this
 	},
 
 	Tutorial = {
--- a/src-mirror/ReplicatedStorage/Shared/Config/Content.luau
+++ b/src-mirror/ReplicatedStorage/Shared/Config/Content.luau
@@ -450,7 +450,7 @@
 	{ id = "PersonalBest", text = "Personal best!" },
 	{ id = "FairRecord", text = "A fair record!" },
 	{ id = "IndexNew", text = "New in your Index" },
-	{ id = "FirstWeighIn", text = "Your first pumpkin! {b} pounds!" },
+	{ id = "FirstWeighIn", text = "Your first pumpkin! You're in the weigh-off contest!" },
 	{ id = "WelcomeBack", text = "+{b} lbs while you were away" },
 	{ id = "ContestEntry", text = "" },
 	{ id = "ContestCeremony", text = "" },
@@ -580,12 +580,16 @@
 	Place3 = "3rd",
 	PlaceSoFar = "{place} so far",
 	PlaceEntered = "In the weigh-off",
+	MarkerCaptionNext = "Next weigh-off", -- the round marker's caption for contest newcomers
+	MarkerCaptionCall = "Weigh-off soon!",
 	CardPlaced = "{place} place!",
 	CardPlacedDetail = "+{coins} coins · {lbs} lbs {crop}",
 	CardThanks = "Thanks for entering!",
 	CardThanksDetail = "+{coins} coins · {lbs} lbs {crop}",
 	CardFirst = "Your first weigh-off!",
-	CardFirstDetail = "Thanks for entering · +{coins} coins",
+	CardFirstRule = "Top 3 win rosettes every 10 minutes", -- a first weigh-off card's first beat
+	CardFirstGrowers = "+{coins} coins · the fair's growers took top 3",
+	CardFirstDetail = "+{coins} coins · not top 3 this time",
 	PlateLbs = "{lbs} lbs",
 	PlateEmpty = "Your giant could be here",
 	PlateNameAway = "A grower", -- a podium place whose player has left the fair
@@ -737,6 +741,11 @@
 	LastHop = "LastHop",
 	ShownRound = "ShownRound",
 	CeremonyPhase = "CeremonyPhase",
+	-- Client test hooks (the clarity pass, Game Master decision 31): the shown card's beat on
+	-- MomentGui.ContestCard (1, 2 after a first weigh-off card's turn, 0 = none) and the shown
+	-- caption on HudGui.RoundMarker.Caption ("Next", "Call", "Place", "Entered", "" = none).
+	CardBeat = "CardBeat",
+	CaptionKind = "CaptionKind",
 }
 
 local Tags = {
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Client/WeighIn.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Client/WeighIn.luau
@@ -456,14 +456,16 @@
 	setBanner("CardBanner", true)
 end
 
--- HostLineAtSeconds (1.4 s, #22): the host's line, so it has settled by the ribbon.
+-- HostLineAtSeconds (1.4 s, #22): the host's line, so it has settled by the ribbon. The first
+-- weigh-in's line tells the player they are in the weigh-off contest (Game Master decision 31) and
+-- speaks at once (FairLife.hostTextNow), so no line gap can drop the contest's first word.
 local function hostLine(run: Run)
 	local weigh = run.weigh
 	if weigh.first then
 		local row = Content.Messages[Content.MessageIndex.FirstWeighIn]
 		local text = ClientState.fill(row.text, { b = weigh.lbs })
 		if text then
-			FairLife.hostText("FirstWeighIn", text)
+			FairLife.hostTextNow("FirstWeighIn", text)
 		end
 	elseif #weigh.rungs > 0 then
 		local top = RibbonLadder.rungAt(weigh.rungs[#weigh.rungs].ordinal)
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairLife.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairLife.luau
@@ -7,9 +7,11 @@
 -- welcome-back and come-back beats at the player's gate and her walk to the weigh-off podium, the
 -- keeper's wave and lines, the fairgoers' turn to watch each landing and cheer, and the bunting
 -- sway, lantern breathing and drifting leaves. A line starts only when its NPC's head is off screen
--- or below the HUD row (#22; it waits at most Npc.LineDeferMaxSeconds), and the weigh-off's lines
--- wait out the line gap instead of being dropped (architecture-v2-drop2 A5, B10). No server script
--- writes these CFrames: this client moves them locally, and other players never see it.
+-- or below the HUD row, the round marker's caption included while it shows (#22; it waits at most
+-- Npc.LineDeferMaxSeconds), and the weigh-off's lines wait out the line gap instead of being
+-- dropped (architecture-v2-drop2 A5, B10); the first weigh-in's line, the contest's first word,
+-- speaks at once (hostTextNow, Game Master decision 31). No server script writes these CFrames:
+-- this client moves them locally, and other players never see it.
 
 local CollectionService = game:GetService("CollectionService")
 local GuiService = game:GetService("GuiService")
@@ -66,6 +68,7 @@
 local BUNTING_PATH = { "Hub", "Decor" }
 local PODIUM_MARK_PATH = { "Hub", "Podium", "PodiumMark" }
 local HUD_ROW = { "Purse", "GoalChip", "RoundMarker" } -- HudGui's top row (#22)
+local CAPTION_PATH = { "RoundMarker", "Caption", "Face" } -- the marker's caption (decision 31)
 local BUNTING_PREFIX = "BuntingLine"
 local LEAF_SOURCES = {
 	{ "Hub", "LeafSource" },
@@ -90,6 +93,9 @@
 local _podiumMark: BasePart? = nil
 local _hud: ScreenGui? = nil
 local _hudRow: { GuiObject } = {}
+local _marker: GuiObject? = nil -- HudGui.RoundMarker, for its caption
+local _caption: GuiObject? = nil -- HudGui.RoundMarker.Caption, shown to contest newcomers
+local _captionFace: GuiObject? = nil
 
 -- Setup ---------------------------------------------------------------------------------------
 
@@ -209,8 +215,9 @@
 	end
 end
 
--- The HUD row's bottom edge (the purse, the goal chip and the round marker that show) in the GUI
--- space WorldToScreenPoint returns; 0 when none shows.
+-- The HUD row's bottom edge (the purse, the goal chip and the round marker that show, and the
+-- marker's caption face while the caption and the marker both show) in the GUI space
+-- WorldToScreenPoint returns; 0 when none shows.
 local function hudBottom(): number
 	local hud = _hud
 	local inset = if hud and hud.IgnoreGuiInset then GuiService:GetGuiInset().Y else 0
@@ -220,6 +227,10 @@
 			bottom = math.max(bottom, element.AbsolutePosition.Y + element.AbsoluteSize.Y - inset)
 		end
 	end
+	local marker, caption, face = _marker, _caption, _captionFace
+	if marker and caption and face and marker.Visible and caption.Visible then
+		bottom = math.max(bottom, face.AbsolutePosition.Y + face.AbsoluteSize.Y - inset)
+	end
 	return bottom
 end
 
@@ -483,6 +494,19 @@
 	FairLife.say(ROLE_HOST, key, nil, text)
 end
 
+-- The host speaks a filled message at once: the first weigh-in's line, the contest's first word
+-- (Game Master decision 31). No line gap and no head check, since the weigh-in frames its own shot,
+-- so a recent shout or a pending HostCall can no longer drop it; a line still waiting keeps its
+-- pending slot.
+function FairLife.hostTextNow(key: string, text: string)
+	local host = _host
+	if host == nil or text == "" then
+		return
+	end
+	local now = os.clock()
+	speak(host, { key = key, text = text, priority = false, requestedAt = now, coveredSince = nil })
+end
+
 -- Every fairgoer within Npc.WatchRadiusStuds turns to watch a landing for Npc.WatchSeconds.
 function FairLife.watch(position: Vector3)
 	local now = os.clock()
@@ -665,6 +689,9 @@
 			table.insert(_hudRow, element)
 		end
 	end
+	_marker = ClientState.find(hud, CAPTION_PATH[1], "GuiObject")
+	_caption = ClientState.find(_marker, CAPTION_PATH[2], "GuiObject")
+	_captionFace = ClientState.find(_caption, CAPTION_PATH[3], "GuiObject")
 	local bubbles = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
 	if bubbles == nil or not bubbles.Enabled then
 		warn("FairLife: BubbleChatConfiguration is off; the fair's people stay silent")
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Client/Satchel.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Client/Satchel.luau
@@ -494,7 +494,10 @@
 -- (TutorialStep below Balance.Tutorial.DoneStep: the plant, weigh, stall buy and replant) the pop
 -- waits, so it never competes with the trail to the stall and back; the Gift tab's dot still shows
 -- the gift. TutorialStep is saved, so a return visit that has not replanted yet waits the same way;
--- once onboarding is done the A4 rule runs unchanged.
+-- once onboarding is done the A4 rule runs unchanged. It also waits while the weigh-off's result
+-- card is on screen (MomentGui.ContestCard by its Visible; Satchel cannot require ContestCard,
+-- which requires Hud, which requires Satchel), so this automatic panel never sends that card off
+-- early; decision 20 is for a panel the player opens.
 function Satchel.onSecond()
 	if _popped or not ClientState.giftReady() or not ClientState.canAct() then
 		return
@@ -503,7 +506,9 @@
 		_popAfter = nil -- a welcome back during onboarding does not pop later; the idle rule does
 		return
 	end
-	if ClientState.busy() or ClientState.openPanelName() ~= nil then
+	local card = ClientState.find(ClientState.guis().MomentGui, "ContestCard", "GuiObject")
+	local cardUp = card ~= nil and card.Visible
+	if ClientState.busy() or ClientState.openPanelName() ~= nil or cardUp then
 		return
 	end
 	local Gift = Balance.Gift
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Client/ActionBubble.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Client/ActionBubble.luau
@@ -3,8 +3,9 @@
 -- own slot with an action within Ui.PromptDistanceStuds (or a tapped one, walking the avatar
 -- there), else the stall within Stall.OpenStuds of its CustomerMark; shows only the C1 mode's
 -- buttons; sits beside the target every frame, its top below the HUD row (the purse, the chip and the
--- round marker; architecture-v2-drop2 #15) and clear of the thumbstick and jump zones; and enables
--- only the focused slot's prompts (Style Custom: the bubble is their face; E, R, F still trigger).
+-- round marker, and the marker's caption while it shows; architecture-v2-drop2 #15, decision 31)
+-- and clear of the thumbstick and jump zones; and enables only the focused slot's prompts (Style
+-- Custom: the bubble is their face; E, R, F still trigger).
 -- The Water button shows what one watering adds now (WaterGainLbs, #19) while the can is ready.
 -- Each action mirrors the server's rule, fires by exact path and never assumes success. It also
 -- turns taps and clicks in the world into focus.
@@ -71,6 +72,7 @@
 local WALK_KEEP_DOT = 0.5 -- a tap-walk ends when the avatar heads more than 60 degrees off it
 local FOCUS_TIE_STUDS = 1 -- slots this close in distance tie: the rank decides, then the lower slot
 local HUD_ROW = { "Purse", "GoalChip", "RoundMarker" } -- HudGui's top row, which the bubble stays under
+local CAPTION_PATH = { "RoundMarker", "Caption", "Face" } -- the marker's caption (decision 31)
 local TAIL = {
 	right = UDim2.fromScale(1, 0.5),
 	left = UDim2.fromScale(0, 0.5),
@@ -99,6 +101,9 @@
 local _walkUntil = 0
 local _keyboard = false
 local _hudRow: { GuiObject } = {}
+local _marker: GuiObject? = nil -- HudGui.RoundMarker, for its caption
+local _caption: GuiObject? = nil -- HudGui.RoundMarker.Caption, shown to contest newcomers
+local _captionFace: GuiObject? = nil
 
 -- Focus -----------------------------------------------------------------------------------------
 
@@ -494,9 +499,9 @@
 	return minA.X < maxB.X and maxA.X > minB.X and minA.Y < maxB.Y and maxA.Y > minB.Y
 end
 
--- The HUD row's span in this gui's pixels over the purse, chip and marker that show: whether any
--- shows, then its left, right and bottom edges. Four numbers, so the per-frame placement builds no
--- table.
+-- The HUD row's span in this gui's pixels over the purse, chip and marker that show, and the
+-- marker's caption face while the caption and the marker both show: whether any shows, then its
+-- left, right and bottom edges. Four numbers, so the per-frame placement builds no table.
 local function hudRow(): (boolean, number, number, number)
 	local origin = _gui.AbsolutePosition
 	local shows, left, right, bottom = false, math.huge, -math.huge, -math.huge
@@ -509,6 +514,14 @@
 			bottom = math.max(bottom, position.Y - origin.Y + size.Y)
 		end
 	end
+	local marker, caption, face = _marker, _caption, _captionFace
+	if marker and caption and face and marker.Visible and caption.Visible then
+		local position, size = face.AbsolutePosition, face.AbsoluteSize
+		shows = true
+		left = math.min(left, position.X - origin.X)
+		right = math.max(right, position.X - origin.X + size.X)
+		bottom = math.max(bottom, position.Y - origin.Y + size.Y)
+	end
 	return shows, left, right, bottom
 end
 
@@ -677,6 +690,9 @@
 			table.insert(_hudRow, element)
 		end
 	end
+	_marker = ClientState.find(hud, CAPTION_PATH[1], "GuiObject")
+	_caption = ClientState.find(_marker, CAPTION_PATH[2], "GuiObject")
+	_captionFace = ClientState.find(_caption, CAPTION_PATH[3], "GuiObject")
 	ClientState.setHook(_bubble, Attr.SlotIndex, 0)
 	ClientState.setHook(_bubble, Attr.Mode, "")
 	bindButtons()
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Client/Hud.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Client/Hud.luau
@@ -10,10 +10,15 @@
 -- (revealMarker), and at every join with ContestEntered >= 1: the bell, the place medal or the entry
 -- ribbon, five pips that follow the podium's lanterns by the server-time rule (ContestRound), a glow
 -- at the call and a pulse at the weigh-off; a tap draws the trail to the podium. It steps aside with
--- the chip and hides while the satchel shows Treats. The purse, the chip and the marker are centred as
--- one row from their unscaled sizes, so a pop never shoves it. The bag shows the seed count, wiggles
--- on a gain, glows at an empty plot or on the free seed, and opens the satchel on Seeds.
--- Hooks on HudGui.RoundMarker: LanternsLit, MarkerPlace.
+-- the chip and hides while the satchel shows Treats. For a contest newcomer (the kept
+-- ContestEntered below Contest.MarkerCaptionEntries) its caption, a paper tag under the pill, names
+-- it for Contest.MarkerCaptionSeconds (Game Master decision 31): "Next weigh-off" as a result card
+-- leaves into it and at a join that shows it, "Weigh-off soon!" at the call, and the place tag's
+-- words when its place changes; one that comes while the marker is hidden waits for it. The purse,
+-- the chip and the marker are centred as one row from their unscaled sizes, so a pop never shoves
+-- it. The bag shows the seed count, wiggles on a gain, glows at an empty plot or on the free seed,
+-- and opens the satchel on Seeds. Hooks on HudGui.RoundMarker: LanternsLit, MarkerPlace; on its
+-- Caption: CaptionKind.
 
 local ReplicatedStorage = game:GetService("ReplicatedStorage")
 
@@ -59,6 +64,14 @@
 local TREATS_TAB = "Treats" -- the marker hides while the satchel shows it (A2)
 local TRAIL_PODIUM = "Podium" -- the trail reason of a marker tap
 local CENTRE = Vector2.new(0.5, 0.5) -- the marker pops about its centre, so the card can aim at it
+local CAPTION_NEXT = "Next" -- CaptionKind: MarkerCaptionNext (a card left into the marker, a join)
+local CAPTION_CALL = "Call" -- MarkerCaptionCall, while all five lanterns are lit
+local CAPTION_PLACE = "Place" -- PlaceSoFar for a place in the top three ...
+local CAPTION_ENTERED = "Entered" -- ... or PlaceEntered outside it (the entry ribbon)
+local CAPTION_DROP_PX = 6 -- handoff 66: the caption settles in from 6 px above its home ...
+local CAPTION_POP_FROM = 0.85 -- ... and from PopScale 0.85, and leaves to it
+local CAPTION_PEAK = 1.06 -- handoff 66: a newer caption bumps the one showing
+local CAPTION_PLACE_WAIT_SECONDS = 1 -- a place caption waits for a full weigh-in's step-aside
 
 local Hud = {}
 
@@ -111,6 +124,12 @@
 local _countToken = 0
 local _gainToken = 0
 local _markerGlowToken = 0
+local _caption: GuiObject? = nil -- HudGui.RoundMarker.Caption, a newcomer's caption (decision 31)
+local _captionPop: UIScale? = nil
+local _captionLabel: TextLabel? = nil
+local _captionHome = UDim2.new()
+local _captionToken = 0
+local _captionPending: string? = nil -- the newest caption kind waiting for the hidden marker
 local _placeColors: { [number]: Color3 } = {} -- Content.ContestRibbons by place
 for _, ribbon in Content.ContestRibbons do
 	_placeColors[ribbon.place] = Color3.fromHex(ribbon.colorHex)
@@ -130,7 +149,10 @@
 	return (_markerOn or _staged) and Satchel.currentTab() ~= TREATS_TAB
 end
 
--- Shows or hides the marker by that rule; true when it changed.
+local showCaption: (kind: string) -> () -- the marker's caption (the round marker, below)
+
+-- Shows or hides the marker by that rule; true when it changed. A caption that waited while the
+-- marker was hidden shows once it is back, after its pop.
 local function syncMarker(): boolean
 	local marker = _marker
 	if marker == nil then
@@ -144,6 +166,11 @@
 	if not wanted and not _asideHidden then
 		_laidOut[marker] = nil -- hidden for Treats: it comes back in place, not sliding
 	end
+	local pending = _captionPending
+	if wanted and pending then
+		_captionPending = nil
+		task.delay(Motion.PopSeconds, showCaption, pending)
+	end
 	return true
 end
 
@@ -492,6 +519,89 @@
 	return ENTRY_PLACE
 end
 
+-- A contest newcomer: the kept counts are published and ContestEntered is below
+-- Contest.MarkerCaptionEntries. Only a newcomer sees the marker's caption.
+local function newcomer(): boolean
+	local ribbons = ClientState.ribbons()
+	return ribbons ~= nil and ribbons.entered < Tuning.MarkerCaptionEntries
+end
+
+-- The caption's end: hidden and blank, at its home and full scale.
+local function hideCaption()
+	local caption = _caption
+	if caption == nil then
+		return
+	end
+	caption.Visible = false
+	caption.Position = _captionHome
+	if _captionPop then
+		_captionPop.Scale = 1
+	end
+	if _captionLabel then
+		_captionLabel.Text = ""
+	end
+	ClientState.setHook(caption, Attr.CaptionKind, "")
+end
+
+-- The marker's caption (handoff 66 item 4), for a contest newcomer once the marker is on: Next
+-- (MarkerCaptionNext), Call (MarkerCaptionCall, while all five lanterns are lit) or Place (the
+-- marker's place in the place tag's words: PlaceSoFar for 1-3, hook "Place"; PlaceEntered for the
+-- entry ribbon, hook "Entered"; nothing at 0). While the marker is hidden (aside or Treats) the
+-- newest kind waits for it. It settles in under the pill, holds Contest.MarkerCaptionSeconds and
+-- leaves; a newer caption changes the words with a bump and restarts the hold.
+function showCaption(kind: string)
+	local caption, label, marker = _caption, _captionLabel, _marker
+	if caption == nil or label == nil or marker == nil or not _markerOn or not newcomer() then
+		return
+	end
+	if not marker.Visible then
+		_captionPending = kind
+		return
+	end
+	local text, hook = "", kind
+	if kind == CAPTION_NEXT then
+		text = ClientState.copy("MarkerCaptionNext")
+	elseif kind == CAPTION_CALL and _pips == LANTERNS then
+		text = ClientState.copy("MarkerCaptionCall")
+	elseif kind == CAPTION_PLACE and _place >= 1 and _place <= PODIUM_PLACES then
+		text = ClientState.copy("PlaceSoFar", { place = ClientState.copy("Place" .. _place) })
+	elseif kind == CAPTION_PLACE and _place == ENTRY_PLACE then
+		text, hook = ClientState.copy("PlaceEntered"), CAPTION_ENTERED
+	end
+	if text == "" then
+		return
+	end
+	_captionToken += 1
+	local token = _captionToken
+	label.Text = text
+	ClientState.setHook(caption, Attr.CaptionKind, hook)
+	local pop = _captionPop
+	if caption.Visible then
+		Fx.bump(pop, CAPTION_PEAK)
+	else
+		caption.Position = _captionHome - UDim2.fromOffset(0, CAPTION_DROP_PX)
+		caption.Visible = true
+		Fx.tween(caption, "settle", { Position = _captionHome })
+		if pop then
+			pop.Scale = CAPTION_POP_FROM
+			Fx.tween(pop, "settle", { Scale = 1 })
+		end
+	end
+	task.delay(Motion.SettleSeconds + Tuning.MarkerCaptionSeconds, function()
+		if _captionToken ~= token then
+			return
+		end
+		if pop then
+			Fx.tween(pop, "leave", { Scale = CAPTION_POP_FROM })
+		end
+		task.delay(Motion.LeaveSeconds, function()
+			if _captionToken == token then
+				hideCaption()
+			end
+		end)
+	end)
+end
+
 local function renderPlace()
 	local marker = _marker
 	if marker == nil then
@@ -526,6 +636,11 @@
 	if not first and _markerOn and marker.Visible then
 		Fx.bump(_markerPop, MARKER_PEAK)
 	end
+	if not first and place >= 1 then
+		-- A newcomer's caption names the new place. It waits a moment, so a full weigh-in for the
+		-- same harvest steps aside first; the caption then waits for its step back.
+		task.delay(CAPTION_PLACE_WAIT_SECONDS, showCaption, CAPTION_PLACE)
+	end
 end
 
 -- The call (lantern 5): one glow and a pop; no sound (the bell is heard from the world).
@@ -574,6 +689,7 @@
 	ClientState.setHook(marker, Attr.LanternsLit, lit)
 	if previous == LANTERNS - 1 and lit == LANTERNS then
 		glowAtCall()
+		showCaption(CAPTION_CALL)
 	end
 end
 
@@ -603,6 +719,7 @@
 			Fx.popIn(_markerPop, MIN_POP)
 			layoutTop(true)
 		end
+		Hud.captionNext() -- a newcomer's join: the caption names the marker as it appears
 	end
 end
 
@@ -648,6 +765,12 @@
 	end
 end
 
+-- A result card left into the marker, or was dropped (ContestCard): a newcomer's caption reads
+-- "Next weigh-off", after the marker's own pop.
+function Hud.captionNext()
+	task.delay(Motion.PopSeconds, showCaption, CAPTION_NEXT)
+end
+
 -- ContestCeremony (Notify): the pips pulse once at the weigh-off (A2).
 function Hud.weighOffPulse()
 	Fx.bump(_pulse, PULSE_PEAK)
@@ -762,6 +885,15 @@
 			piece.Visible = false
 		end
 	end
+	local caption = ClientState.find(marker, "Caption", "GuiObject")
+	_caption = caption
+	if caption then
+		_captionPop = ClientState.find(caption, "PopScale", "UIScale")
+		local face = ClientState.find(caption, "Face", "GuiObject")
+		_captionLabel = ClientState.find(face, "CaptionLabel", "TextLabel")
+		_captionHome = caption.Position
+		hideCaption()
+	end
 	ClientState.setHook(marker, Attr.LanternsLit, 0)
 	ClientState.setHook(marker, Attr.MarkerPlace, 0)
 	marker.Activated:Connect(tapMarker)
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Client/ContestCard.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Client/ContestCard.luau
@@ -16,11 +16,20 @@
 -- into the bag; far from the podium a mini podium of the frozen top three sits beside it, flipped
 -- upward on a touch screen where it would meet the thumbstick zone. It holds CardHoldSeconds, then
 -- leaves into Hud's round marker, which the first result reveals.
+-- A first weigh-off's card (Game Master decision 31) shows the mini podium at any distance and
+-- holds two beats of CardFirstBeatSeconds: the rule (First: CardFirst over CardFirstRule; Placed:
+-- its own lines), then a turn with a pop and the PlaceTag sound to the player's standing (First:
+-- CardThanks over CardFirstGrowers when the fair's growers took all three places, else
+-- CardFirstDetail; Placed: its detail turns to the rule). A full weigh-in or a panel that sends it
+-- off before its second beat has had half its time queues a resume at the queue's front: the card
+-- comes back on its second beat when the lock frees or the panel closes (decision 25's wait), with
+-- no flights and no new CardCount. A card's last leave, or a drop, has Hud name the marker for a
+-- newcomer (Hud.captionNext).
 -- The place tag: a clone of Assets.Ui.PlaceTag under the scale display (the medal with PlaceSoFar,
 -- or the entry ribbon with PlaceEntered), dropping in and swinging once; WeighIn destroys it with the
 -- moment. A UIScale under a BillboardGui does not scale it (decision 14 #2, measured in play), so the
--- tag grows by its Size. Hooks on MomentGui.ContestCard: CardKind, CardCount. The server owns every
--- place and coin; this module only shows them.
+-- tag grows by its Size. Hooks on MomentGui.ContestCard: CardKind, CardCount, CardBeat. The server
+-- owns every place and coin; this module only shows them.
 
 local Players = game:GetService("Players")
 local ReplicatedStorage = game:GetService("ReplicatedStorage")
@@ -55,6 +64,7 @@
 	endsAt: number, -- the ceremony it belongs to (0 = none noted)
 	showAt: number, -- os.clock() from when it may show
 	panelSince: number?, -- os.clock() when it first found a panel open
+	resume: boolean, -- a first weigh-off's card sent off early, back for its second beat
 }
 type Form = {
 	face: Color3,
@@ -81,6 +91,8 @@
 local SLIDE_FROM_X = -0.5 -- handoff 2 (#7): the card slides in from X -0.5, like the banners
 local POP_FROM = 0.94 -- handoff 2: PopScale 0.94 to 1 as it settles in
 local LEAVE_SCALE = 0.2 -- handoff 2: it leaves into the marker at PopScale 0.2
+local BEAT_ONE, BEAT_TWO = 1, 2 -- CardBeat: a card's first beat; a first weigh-off card's second
+local TURN_PEAK = 1.06 -- handoff 66: the card pops 1 to 1.06 to 1 at its turn to the second beat
 local CENTRE = Vector2.new(0.5, 0.5)
 local MIN_POP = 0.01 -- a UIScale is read as at least this, so an unscaled size stays recoverable
 local OWN_NAME = Color3.fromHex("#c8473a") -- handoff 2: the viewer's own row on the mini podium
@@ -125,6 +137,9 @@
 local _showing = false
 local _showToken = 0
 local _leftToken = 0 -- the last card that began to leave (a moment can send it off early)
+local _current: Result? = nil -- the result on screen
+local _beat = 0 -- its beat: BEAT_ONE, or BEAT_TWO after a first weigh-off card's turn (0 = none)
+local _beatAt = 0 -- os.clock() when that beat began
 local _shownCount = 0
 local _card: GuiObject? = nil
 local _cardPop: UIScale? = nil
@@ -167,6 +182,11 @@
 	return place >= 1 and place <= PODIUM_PLACES
 end
 
+-- The card's form: Placed for a place 1-3, else First for a first weigh-off, else Thanks.
+local function formOf(result: Result): string
+	return if placed(result.place) then "Placed" elseif result.first then "First" else "Thanks"
+end
+
 -- The medal (handoff section 0): the place colour on the Disc, the digit on the PlaceLabel.
 local function setMedal(medal: GuiObject?, place: number)
 	local disc = ClientState.find(medal, "Disc", "GuiObject")
@@ -179,7 +199,27 @@
 
 -- The card's look ----------------------------------------------------------------------------------
 
-local function dress(card: GuiObject, kind: string, result: Result)
+-- Whether the weigh-off this result belongs to had the fair's growers in all three places (the
+-- podium snapshot kept at its ceremony row), so a first weigh-off card's second beat can say so.
+local function allGrowers(result: Result): boolean
+	local snapshot = Podium.snapshot()
+	if snapshot == nil or snapshot.endsAt ~= result.endsAt or #snapshot.places ~= PODIUM_PLACES then
+		return false
+	end
+	for _, place in snapshot.places do
+		if place.grower <= 0 then
+			return false
+		end
+	end
+	return true
+end
+
+-- The card's words and colours by form and beat. A first weigh-off's card (decision 31) reads the
+-- rule on its first beat and the player's standing on its second: First is CardFirst over
+-- CardFirstRule, then CardThanks over CardFirstGrowers (the fair's growers took all three places)
+-- or CardFirstDetail; Placed keeps its own lines on the first beat, then its detail turns to the
+-- rule.
+local function dress(card: GuiObject, kind: string, result: Result, beat: number)
 	local form = FORMS[kind]
 	local face = ClientState.find(card, "Face", "GuiObject")
 	if face then
@@ -191,6 +231,7 @@
 	end
 	local crop = ClientState.rowAt(Content.Crops, result.cropIndex)
 	local cropName = if crop then crop.displayName else ""
+	local turned = result.first and beat >= BEAT_TWO
 	local title, detail = "", ""
 	if kind == "Placed" then
 		local placeName = ClientState.copy("Place" .. result.place)
@@ -199,9 +240,16 @@
 			"CardPlacedDetail",
 			{ coins = result.coins, lbs = result.lbs, crop = cropName }
 		)
+		if turned then
+			detail = ClientState.copy("CardFirstRule")
+		end
+	elseif kind == "First" and turned then
+		title = ClientState.copy("CardThanks")
+		local key = if allGrowers(result) then "CardFirstGrowers" else "CardFirstDetail"
+		detail = ClientState.copy(key, { coins = result.coins })
 	elseif kind == "First" then
 		title = ClientState.copy("CardFirst")
-		detail = ClientState.copy("CardFirstDetail", { coins = result.coins })
+		detail = ClientState.copy("CardFirstRule")
 	else
 		title = ClientState.copy("CardThanks")
 		detail = ClientState.copy(
@@ -255,7 +303,9 @@
 end
 
 -- More than CardMiniPodiumBeyondStuds from the podium the card adds the frozen top three (the world
--- shows them at the stage): portrait, medal, name and weight; the viewer's own row in fair red.
+-- shows them at the stage), and a first weigh-off's card adds them at any distance (a phone
+-- cannot read the plates; the top three show what "Top 3" means, decision 31): portrait, medal,
+-- name and weight; the viewer's own row in fair red.
 local function miniPodium(card: GuiObject, result: Result)
 	local mini = _mini
 	if mini == nil then
@@ -265,7 +315,7 @@
 	local far = mark == nil
 		or ClientState.flatDistance(mark.Position) > Tuning.CardMiniPodiumBeyondStuds
 	local snapshot = Podium.snapshot()
-	local shown = far and snapshot ~= nil and snapshot.endsAt == result.endsAt
+	local shown = (far or result.first) and snapshot ~= nil and snapshot.endsAt == result.endsAt
 	mini.Visible = shown
 	if snapshot == nil or not shown then
 		return
@@ -354,16 +404,46 @@
 	end
 end
 
+-- A first weigh-off's card turns to its second beat (decision 31): the player's standing, with a
+-- pop and the PlaceTag sound. Nothing happens once the card has begun to leave or another shows.
+local function turn(token: number)
+	local card, current = _card, _current
+	if card == nil or current == nil or token ~= _showToken or token == _leftToken then
+		return
+	end
+	_beat, _beatAt = BEAT_TWO, os.clock()
+	dress(card, formOf(current), current, BEAT_TWO)
+	Fx.bump(_cardPop, TURN_PEAK)
+	Sfx.play("PlaceTag")
+	ClientState.setHook(card, Attr.CardBeat, BEAT_TWO)
+end
+
 -- The card leaves into the round marker (leave, its centre toward the marker's, PopScale to 0.2),
 -- then hides; the marker appears on the first result, or pops. A full weigh-in that starts while the
 -- card holds sends it off at once (the moment's banners take the same slot), and so does a stall or
--- satchel that opens over it.
-local function leave(token: number)
+-- satchel that opens over it (early). A first weigh-off's card sent off early, before its second
+-- beat has had half its time, queues a resume at the queue's front (decision 31; first stays true,
+-- so decision 25's wait holds it until the lock frees or the panel closes). A leave that queues no
+-- resume has Hud name the marker for a newcomer.
+local function leave(token: number, early: boolean?)
 	local card = _card
 	if card == nil or token ~= _showToken or token == _leftToken then
 		return
 	end
 	_leftToken = token
+	local current = _current
+	local halfBeat = Tuning.CardFirstBeatSeconds / 2
+	local resumes = early == true
+		and current ~= nil
+		and current.first
+		and (_beat < BEAT_TWO or os.clock() - _beatAt < halfBeat)
+	if current and resumes then
+		local again = table.clone(current)
+		again.resume = true
+		again.showAt = os.clock()
+		again.panelSince = nil
+		table.insert(_queue, 1, again)
+	end
 	local layer = card.Parent
 	local origin = if layer and layer:IsA("GuiBase2d") then layer.AbsolutePosition else Vector2.zero
 	local centre = card.AbsolutePosition + card.AbsoluteSize / 2 - origin
@@ -388,12 +468,20 @@
 			_cardPop.Scale = 1
 		end
 		ClientState.setHook(card, Attr.CardKind, "")
+		ClientState.setHook(card, Attr.CardBeat, 0)
 		_showing = false
+		_current, _beat = nil, 0
 		Hud.revealMarker()
+		if not resumes then
+			Hud.captionNext()
+		end
 		tryShow()
 	end)
 end
 
+-- A result card slides in and holds: CardHoldSeconds, or a first weigh-off's two beats with the
+-- turn between them (decision 31). A resume comes back on its second beat with the turn's sound,
+-- without flights (they flew on the first beat) and without a new CardCount.
 local function show(result: Result)
 	local card = _card
 	if card == nil then
@@ -402,34 +490,51 @@
 	_showing = true
 	_showToken += 1
 	local token = _showToken
-	local kind = if placed(result.place) then "Placed" elseif result.first then "First" else "Thanks"
-	dress(card, kind, result)
+	local kind = formOf(result)
+	local beat = if result.resume then BEAT_TWO else BEAT_ONE
+	_current, _beat, _beatAt = result, beat, os.clock()
+	dress(card, kind, result, beat)
 	miniPodium(card, result)
 	card.AnchorPoint = _homeAnchor
 	card.Position = UDim2.new(UDim.new(SLIDE_FROM_X, 0), _home.Y)
 	card.Visible = true
 	Fx.tween(card, "settle", { Position = _home })
 	Fx.popIn(_cardPop, POP_FROM)
+	ClientState.setHook(card, Attr.CardBeat, beat)
+	if result.resume then
+		Sfx.play("PlaceTag")
+		ClientState.setHook(card, Attr.CardKind, kind)
+		task.delay(Motion.SettleSeconds + Tuning.CardFirstBeatSeconds, leave, token)
+		return
+	end
 	Sfx.play(FORMS[kind].sound)
 	_shownCount += 1
 	ClientState.setHook(card, Attr.CardKind, kind)
 	ClientState.setHook(card, Attr.CardCount, _shownCount)
 	task.delay(Motion.SettleSeconds, flights, token)
-	task.delay(Motion.SettleSeconds + Tuning.CardHoldSeconds, leave, token)
+	if result.first then
+		local turnAt = Motion.SettleSeconds + Tuning.CardFirstBeatSeconds
+		task.delay(turnAt, turn, token)
+		task.delay(turnAt + Tuning.CardFirstBeatSeconds, leave, token)
+	else
+		task.delay(Motion.SettleSeconds + Tuning.CardHoldSeconds, leave, token)
+	end
 end
 
 -- A card that cannot show: the coins counted in already (or count now), the bag still wiggles, the
--- tab dot is already set for a place (Notify), and the marker still appears.
+-- tab dot is already set for a place (Notify), the marker still appears, and Hud names it for a
+-- newcomer.
 local function drop()
 	Hud.releasePurse(PURSE_HOLDER)
 	Hud.bagPop()
 	Hud.revealMarker()
+	Hud.captionNext()
 end
 
 -- The next result shows once its time came, no moment holds the lock, no notice is up and no panel
 -- is open; a panel that stays open CardPanelWaitSeconds drops it, except a first weigh-off's result
--- (row 27): that one waits for the panel however long (Game Master decision 25), and a later result
--- queues behind it.
+-- (row 27, and its resume): that one waits for the panel however long (Game Master decision 25),
+-- and a later result queues behind it.
 function tryShow()
 	local result = _queue[1]
 	if _showing or result == nil then
@@ -499,6 +604,7 @@
 		endsAt = if tied then _ceremonyEndsAt else 0,
 		showAt = showAt,
 		panelSince = nil,
+		resume = false,
 	})
 	_firstPending = false
 	task.delay(math.max(0, showAt - now), tryShow)
@@ -666,6 +772,7 @@
 		card.Visible = false
 		ClientState.setHook(card, Attr.CardKind, "")
 		ClientState.setHook(card, Attr.CardCount, 0)
+		ClientState.setHook(card, Attr.CardBeat, 0)
 	end
 	local assets = ReplicatedStorage:FindFirstChild("Assets")
 	local tag =
@@ -679,7 +786,7 @@
 	_notice = ClientState.find(momentGui, "NoticeCard", "GuiObject")
 	ClientState.on(Section.Moment, function()
 		if _showing and ClientState.momentRunning() then
-			leave(_showToken) -- a full weigh-in began: its banners take this slot
+			leave(_showToken, true) -- a full weigh-in began: its banners take this slot
 		end
 		tryShow()
 	end)
@@ -688,7 +795,7 @@
 			-- A panel opened over the card (MomentGui draws above SatchelGui and StallGui): the card
 			-- leaves into the marker at once, so nothing contest-related stays beside the Treats tab's
 			-- Robux prices (architecture-v2-drop2 Content Label) and no panel is covered.
-			leave(_showToken)
+			leave(_showToken, true)
 		end
 		tryShow()
 	end)
```

PLAY PROOFS (a)-(h): four short sessions.
- Setup: each on a fresh Memory profile (Partydude896 on Patch1), with ServerStorage DevContestRoundSeconds 90 set in Edit. Boundaries fall at unix t ≡ 60 (mod 90), lantern 5 nine seconds before each.
- Stamps are workspace:GetServerTimeNow() mod 100000, from a client recorder (test harness through execute_luau, never game code) that logs on change.
- Seeds used DevHooks Rejoin, the drills' path, never d10. Moves were server PivotTo to a slot's PromptAnchor + (0, 3, 5) or onto Podium.ViewMark; that is a test transport.
- Every session was stopped: start_stop_play is_start false, then get_studio_state reads Edit.
- Full logs: f4\play\sessionA-log.txt, sessionB-log.txt, sessionC-log.txt, sessionD-log.txt.

(a) First weigh-in: PASS in all four sessions. Session A, far from the podium:
```
19| 96785.809 DRILL fire Garden_Harvest(1) (first weigh-in)
20| 96785.965 row 18,1,nil,nil,nil
21| 96785.965 row 22,1,nil,nil,0
22| 96785.965 row 23,nil,73,nil,nil
23| 96785.965 row 25,4,73,nil,nil
24| 96785.965 row 4,1,73,73,0
26| 96785.969 weighin kind=Full count=1 placeTag=0 hop=0
27| 96786.007 marker vis=false lit=3 place=4
29| 96787.365 host LastLineKey=FirstWeighIn          (+1.400 s after the moment began)
     (MCP screen_capture 96788.270: A1, the bubble "Your first pumpkin! You're in the weigh-off contest!")
30| 96789.001 weighin kind= count=1 placeTag=0 hop=0   (LastPlaceTag stayed 0)
     (the marker stayed hidden until the First card left: 48| 96831.505 marker vis=true)
```
- Session B: the moment at 97338.574, FirstWeighIn at 97339.975 (+1.401 s), placeTag 0, the marker hidden.
- Session C: 97519.254, then 97520.693 (+1.439 s), placeTag 0, the marker hidden.
- Session D, issue #1 (the line inside the host's line gap):
```
15| 97801.350 host LastLineKey=HostCall
22| 97802.126 row 4,1,100,100,0                         (the first weigh-in's moment begins)
27| 97803.528 host LastLineKey=FirstWeighIn             (+1.402 s; 2.178 s after HostCall: before this round the 6 s gap dropped it)
```

(b) The boundary: PASS. Session A, uninterrupted, 80.4 flat studs from Podium.ViewMark:
```
34| 96820.729 row 26,1791896820,1
35| 96820.730 row 27,nil,nil,nil,nil
36| 96820.730 row 28,0,10,73,1
41| 96823.143 card shown; flat studs to Podium.ViewMark = 80.4          (+2.414 s after row 26)
42| 96823.143 card vis=true kind="First" beat=1 count=1 mini=true title="Your first weigh-off!" detail="Top 3 win rosettes every 10 minutes"
46| 96827.499 card vis=true kind="First" beat=2 count=1 mini=true title="Thanks for entering!" detail="+10 coins · the fair's growers took top 3"   (+4.356 s)
48| 96831.505 marker vis=true lit=1 place=0                              (the card leaves into it, +8.362 s)
49| 96831.706 card vis=false kind="" beat=0 count=1 ...                  (+8.563 s)
50| 96831.899 caption vis=true kind="Next" text="Next weigh-off" markerVis=true   (+0.193 s after the card hid)
51| 96836.487 caption vis=false kind="" text="" markerVis=true          (4.588 s later = Settle 0.35 + 4 + Leave 0.2)
```
- These match handoff 66's timings: card at 2.4 s, turn at +4.35 s, leave at +8.35 s, marker pop, then the tag.
- "Once standing within 60 studs of the podium too": session C, at 0.0 studs, "97542.977 card vis=true kind="First" beat=1 count=1 mini=true".
- A non-first card is unchanged:
  - Session A at T3: "97003.072 card ... kind="Placed" beat=1 count=2 mini=true title="3rd place!" detail="+26 coins · 132 lbs Patch Pumpkin"", hidden at 97007.627 (4.555 s, one beat).
  - It was followed by "97007.826 caption vis=true kind="Next"" (ContestEntered 2).

(c) A new session, an early send-off and the resume: PASS.
- Session B, a weigh-in during beat 1. Seeded s1 80 lbs and s2 126 lbs, both ripe; the first weigh-in weighed s1 before T = 97360:
```
39| 97363.476 card vis=true kind="First" beat=1 count=1 mini=true title="Your first weigh-off!" detail="Top 3 win rosettes every 10 minutes"
40| 97365.463 DRILL (c) fire Garden_Harvest(2) during beat 1
45| 97365.618 row 4,1,139,139,0                         (a full weigh-in: RibbonEarned, PersonalBest, ContestEntry rank 3)
51| 97365.821 card vis=false ...                        (sent off early)
57| 97368.556 weighin ... placeTag=3 hop=3
60| 97369.062 weighin kind= ...                         (the return)
61| 97369.256 caption vis=true kind="Place" text="3rd so far" markerVis=true
63| 97370.190 card vis=true kind="First" beat=2 count=1 mini=true title="Thanks for entering!" detail="+10 coins · the fair's growers took top 3"   (the resume; CardCount still 1)
65| 97374.780 card vis=false ...                        (4.59 s on screen)
66| 97374.974 caption vis=true kind="Next" text="Next weigh-off" markerVis=true
```
- Session C, the bag during beat 1, standing on the ViewMark:
```
39| 97542.977 card vis=true kind="First" beat=1 count=1 mini=true ...
42| 97545.609 satchel vis=true tab=Seeds                (user_mouse_input click HudGui.BagButton, 2.63 s into beat 1)
43| 97545.804 card vis=false ...                        (sent off early)
47| 97548.232 card shown; flat studs to Podium.ViewMark = 0.0   (click Satchel.CloseButton: it shows in the closing frame)
48| 97548.232 card vis=true kind="First" beat=2 count=1 mini=true title="Thanks for entering!" detail="+10 coins · the fair's growers took top 3"
51| 97552.832 card vis=false ...
52| 97553.026 caption vis=true kind="Next" text="Next weigh-off" markerVis=true
```

(d) A weigh above 120 lbs: PASS. Session A; Rejoin seeded s1 Patch with growthSec 600 (126 lbs, ripe) at 96923.7 with ContestEntered 1:
```
66| 96952.692 DRILL fire Garden_Harvest(1) (seeded 126 lbs)
70| 96952.760 row 25,3,132,nil,nil
74| 96952.780 marker vis=true lit=3 place=3             (MarkerPlace 3)
76| 96952.982 marker vis=false lit=3 place=3            (stepped aside for the full weigh-in; the Place caption waits)
78| 96954.782 weighin kind=Full count=2 placeTag=3 hop=0
79| 96955.182 weighin kind=Full count=2 placeTag=3 hop=3
81| 96956.180 marker vis=true lit=3 place=3             (the step back)
83| 96956.380 caption vis=true kind="Place" text="3rd so far" markerVis=true
     (MCP screen_capture 96957.262: A2)
```

(e) At lantern 5, CaptionKind is "Call": PASS. Session A, ContestEntered 1:
```
55| 96901.060 caption vis=true kind="Call" text="Weigh-off soon!" markerVis=true
56| 96901.060 marker vis=true lit=5 place=0
58| 96905.605 caption vis=false ...
94| 96991.024 caption vis=true kind="Call" text="Weigh-off soon!" markerVis=true   (again the next round)
```

(f) The satchel on Treats hides the pill and the tag: PASS. Session A, during the "3rd so far" caption:
```
84| 96957.891 satchel vis=true tab=Seeds                (click HudGui.BagButton)
85| 96958.875 caption vis=true kind="Place" text="3rd so far" markerVis=false
86| 96958.875 marker vis=false lit=3 place=3
87| 96958.875 satchel vis=true tab=Treats               (click Satchel.Tabs.TreatsTab)
     (client read 96959.275: OpenTab=Treats marker.Visible=false; the Caption keeps its own Visible under the hidden marker; MCP screen_capture 96959.794: A3, no pill and no tag)
88| 96960.408 caption vis=true kind="Place" text="3rd so far" markerVis=true   (click Satchel.CloseButton: both back for the rest of the hold)
92| 96960.942 caption vis=false ...
```

(g) contest.entered 3, no captions at all: PASS. Session A; Rejoin seed {"contest":{"entered":3}} plus a ripe s1 at 97076.5:
```
120| 97076.606 player ... ContestEntered=3 ...
121| 97081.036 marker vis=true lit=5 place=0            (the call: no caption)
131| 97090.583 marker vis=true lit=0 place=3            (a place change, harvest 129 lbs rank 3: no caption)
137| 97171.035 marker vis=true lit=5 place=3            (the call again: no caption)
145| 97182.650 card vis=true kind="Placed" beat=1 count=3 ...   (ContestEntered 4 from 97180.239)
149| 97187.215 card vis=false ...                       (the card's leave: no caption)
     (client read 97190.866: caption.Visible=false CaptionKind=""; no caption line in the log after 97012.386)
```

(h) Console clean: PASS. get_console_output after each session:
- Session A: "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)", plus two Assistant harness lines: "[Roblox][sabuiltin_Assistant...ExecuteLuauActions] The execute_luau changed camera type. Resetting from Enum.CameraType.Scriptable back to Enum.CameraType.Custom".
- Session B: the same three lines.
- Session C: the Memory line plus one Assistant "VirtualInput::SendMousePosition ... hits CoreGUI" (from user_mouse_input; the clicks still landed).
- Session D: the Memory line plus one Assistant camera-reset line.
- No game error or warning in any session.

CAPTURES (MCP screen_capture, copied with their server-clock stamp to scratchpad\d2-build\f4\frames\):
- The First card's beat 1: B1-97365.359-first-card-beat1-rule.jpg, at the patch, 1.88 s into beat 1.
  - Shows "YOUR FIRST WEIGH-OFF!" / "Top 3 win rosettes every 10 minutes" with the entry ribbon.
  - The mini podium beside it: 1 Mabel 900 lbs, 2 Theo 350 lbs, 3 Fern 120 lbs.
  - "+10" floats under the purse (102). No pill yet.
- The First card's beat 2: C2-97549.774-first-card-beat2-resumed-after-bag-closed.jpg, at the stage, 1.54 s after the resume with the panel closed.
  - Shows "THANKS FOR ENTERING!" / "+10 coins · the fair's growers took top 3" with the mini podium, and the pill (bell, one lantern) in the HUD row.
- The "Next weigh-off" caption: A4-97009.113-caption-next-weigh-off.jpg. The tag hangs under the pill (bell, one lit lantern) beside the "New plot: 300 coins" chip.
- The "3rd so far" caption: A2-97009 is not it; it is A2-96957.262-caption-3rd-so-far.jpg. The pill shows the pink 3 with "3RD SO FAR" under it.
- Extras:
  - A1-96788.270-first-weighin-host-line.jpg: the host's new line beside "THE WEIGH-OFF" board during the first weigh-in; no tag, no pill.
  - A3-96959.794-treats-hides-pill-and-tag.jpg: the satchel on Treats; the HUD row shows only the purse and the chip.
  - B2-97371.480-first-card-beat2-resumed-with-3rd-so-far.jpg: session B's resumed beat 2 beside the pill's "3RD SO FAR" tag.
  - C1-97544.936-first-card-beat1-at-podium-viewmark.jpg: beat 1 with the mini podium at 0.0 studs from the ViewMark, with the host's winners bubble.
  - D1-97804.394-first-weighin-line-2.18s-after-HostCall.jpg: both host bubbles stacked, the first weigh-in's line under HostCall's.
- Note: my three timed captures of session A's uninterrupted First card missed it. That message reached Studio at about 96837.5, after the card had left at 96831.706. So both beat-2 captures are resumed cards; their dress call is the same as the turn's, and the uninterrupted turn is proven by session A's log line 46.

GATE AND n/n PROOF:
- Local lint over the eight copies (the game's stylua.toml and selene.toml, the pipeline's vendored binaries):
  - StyLua --check clean;
  - Selene 0 errors, 0 warnings, 0 parse errors;
  - every new or changed line is 100 columns or less (f4\tools\newwide.mjs; tab = 4).
- Gated copy:
  - f4\tools\sync-gp-f4.mjs copied the eight files into gp\src-mirror only after each one's lines, bytes and djb2 equalled its Studio inventory row ("replaced ... (was ...)" × 8).
- `node T-Interactive/pipeline/foreman.mjs mirror-gate <gp>`: MIRROR GATE PASSED, 40 mirrored scripts, 0 findings, 0 blocking.
  - remote-audit 0 (handlers 7, callers 8, purchaseRegions 0);
  - exploit-lint 0 (40); content-lint 0 (40);
  - schema-guard 0 (version 2, hash f8bac6048cbe344a);
  - selene 0; stylua 0 dirty.
  - Copy: f4\gate-f4.json (= gp\reports\last-gate.json).
  - Baseline before the edits: the same PASS, 0 findings.
- Inventory: scratchpad\d2-build\studio-after-f4.txt, 40 rows; the djb2 sum is 96455286551 (before: 77332436027, f4\studio-before-f4.txt).
  - Only the eight rows above differ.
  - The post-play Edit inventory is byte-identical (f4\studio-postplay-f4.txt): scripts=40, spawns=1, textboxes=0, agentHelpers=false, dev=[].
- `node T-Interactive/games/giant-pumpkin/tools/mirror-from-copy.mjs studio-after-f4.txt gp/src-mirror mirror-input-f4`: 40 Studio scripts, 40 local matches, 0 problems.
  - It wrote manifest.json (10,130 bytes) and page-1.json (747,755 bytes) into scratchpad\d2-build\mirror-input-f4.
  - Its manifest carries the eight new rows; the sum is 96455286551.
- The repo mirror was not written. git status is clean at e1154ec, and the repo src-mirror equals the pre-write copies, byte for byte.
- Designer's verify chunk (ui/v2-d2-99-verify.luau, run verbatim in Edit after the writes): "checked 288 | missing 0 | wrong 0 | not empty 0 | dupes 0 | banners X 0.450/0.450 | static issues 0".

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - Each chunk's readback row gives lines, bytes and djb2 equal to the targets, first "--!strict", and last "return Balance" / "})" / "return FairLife" / "return WeighIn" / "return Satchel" / "return ActionBubble" / "return Hud" / "return ContestCard".
  - script_read checks: ContestCard 405-450 and Hud 970-982.
- [x] Remote cross-reference (R1): no remote touched.
  - remote-audit: 7 handlers, 8 callers, 0 findings.
  - The 8 FireServer calls are unchanged (Garden_Plant ×2, Garden_Water, Garden_Boost, Garden_Harvest, Shop_BuySlot, Gift_Claim, Shop_BuySeed).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService:385, untouched). No client purchase-finished connection.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No server handler touched; the client sends nothing new.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): none touched. SCHEMA_VERSION = 2, unchanged; no saved field.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - The three tunables are Balance keys. The motion constants are named locals with "handoff 66" comments, as in Hud and ContestCard.
  - The write chunks' loadstring compile check runs on the MCP side only.
- [x] Instances proved: none created.
  - Caption template unchanged; verify chunk 288 / 0 / 0 / 0 / 0, static issues 0.
  - Dev* anywhere: none (DevContestRoundSeconds removed). AgentHelpers absent throughout. ShopPrompt.MaxActivationDistance still 15.
- [x] get_console_output clean (Edit after the writes, and every session): game lines only "PlayerData: mode Memory"; the rest are Assistant harness lines (listed under (h)).
- [ ] Luau --!strict type check.
  - Not run: no luau-analyze or luau-lsp exists on this machine, and the MCP has no Script Analysis read.
  - Checked by hand: the new code uses the codebase's existing idioms. The idioms: refinement in `x ~= nil and x.field` chains (as miniPodium's `snapshot ~= nil and snapshot.endsAt`); early-return narrowing; a forward-declared local function (as ContestCard's `local tryShow: () -> ()`); table.clone on a typed Result.
  - Every chunk compiled. The reviewer or Studio's Script Analysis should confirm 0 type errors in the eight scripts.
- [x] Play sessions: four. Each stopped with start_stop_play is_start false, and get_studio_state showed Edit after each.
  - front.ps1 ran before session A ("foreground=True"). Sessions B-D followed in the same fronted window, and their captures rendered.
- [x] Not touched: AgentHelpers (not reinstalled), the stall's ShopPrompt, the GUI structure, the repo mirror, any server script.

ISSUES:
#1 [LOW]: CardFirstRule hard-codes "every 10 minutes"
Location: ReplicatedStorage.Shared.Config.Content, Copy.CardFirstRule ("Top 3 win rosettes every 10 minutes"), against Balance.Contest.RoundSeconds 600
Expected: the rule's minutes follow the round length.   Actual: a literal, as report 66's CONTENT requires ("exactly"). In Studio the dev 90-s rounds make the card say 10 minutes while rounds last 1.5.
Impact: none on live (600 s). If RoundSeconds ever changes, the copy goes wrong unless someone edits it too.
Fix: architect / experience-designer: accept; or, at a later copy pass, a {minutes} placeholder filled from RoundSeconds / 60 (ContestCard.dress).
#2 [LOW]: Buglist #24 was not applied, although WeighIn was touched this round
Location: StarterPlayer.StarterPlayerScripts.Client.WeighIn header (12-19) and onRender (796-797), plus Client.Podium (not touched)
Expected: #24 says to apply the reviewer's replacement comment text at the next touch of either module.   Actual: this round's task did not list #24, so WeighIn changed only hostLine. #24 also spans Podium.
Impact: none at run time; four comment blocks still name the old hand-over paths.
Fix: Game Master: schedule #24 (comments only) with the next Podium or WeighIn touch.
#3 [LOW]: A resume skips its flights in one case nobody can reach
Location: StarterPlayer.StarterPlayerScripts.Client.ContestCard, show (resume branch) and flights
Expected: every card's coins fly once.   Actual: a resume never runs flights; the original's flights run at SettleSeconds 0.35 unless a newer show came first. So the coin and rosette flights are skipped only if a First card is sent off within 0.15 s of showing and its resume shows before 0.35 s. That would mean a panel opened and closed within 0.15 s, or a moment of 0 s.
Impact: none observed. Even then the coins count in when the Contest purse hold clears itself (3.5 s); only the flight animation and the bag wiggle are lost.
Fix: none (accept).
Not proven in play (read only):
- the Placed-first two beats ("3rd place!" with the rule on beat 2): every first weigh-in in play weighed 73-100 lbs, under Fern's 120;
- the join caption for a returning newcomer (onRibbons): Memory mode starts every session with a New profile, and a Rejoin does not re-run the once-per-session join read;
- #34 in play (the gift never armed);
- #3's clamp with a bubble under a showing caption.
Harness notes (Studio MCP, not the game):
- A message's first tool call reached Studio 10-17 s after the previous result, which is my generation time plus MCP overhead. Captures therefore had to be chained behind capped (≤ 9.5 s) blocking waits on the event, inside one message. Each later call landed about 0.1-0.6 s after the one before.
- The Assistant's ExecuteLuauActions resets CameraType Scriptable → Custom after any execute_luau chunk that runs during a weigh-in moment. These are the console lines under (h). They come from the harness, not from the game's WeighIn (which restores Custom on every exit).

WAITING ON AIDEN:
- None: no schema, product, price, pass or questionnaire change; the client sends nothing new; nothing suggests the live game is exploitable.

FOR THE GAME MASTER:
- Write the repo mirror from scratchpad\d2-build\mirror-input-f4 with write-mirror.mjs --prune, not by copying gp\src-mirror. gp's .mirror-manifest.json still holds the pre-round rows (its `at` is 2026-10-13T11:46:29.922Z, which the gate header prints). The gate passes because it reads the files.
- Test 6 counts for the playtester:
  - Copy 97 rows;
  - Balance.Contest +3 keys (CardFirstBeatSeconds, MarkerCaptionSeconds, MarkerCaptionEntries; each is read: ContestCard and Hud);
  - Attributes +2 (CardBeat, CaptionKind);
  - Messages 28;
  - verify 288.
- Hook semantics to record:
  - CardBeat is 1 for any card while it shows; only a first weigh-off card reaches 2.
  - CaptionKind uses "Next", "Call", "Place", "Entered". The designer's file 10 header lists only "Next", "Entered", "Place"; handoff item 4 adds "Call".
- Buglist: #34 and #35 done, and report 66's #1 and #3 done (this round). #24 is still open (issue #2).

FILES (C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\d2-build\):
- Copies:
  - f4\orig\*.luau is the pristine eight (= Studio before = the repo mirror at e1154ec);
  - f4\out\*.luau is the new eight (= Studio now = gp\src-mirror).
- Diffs: f4\f4-all.diff (all eight, labelled); f4\diffs\<Script>.diff.
- Write chunks: f4\chunks\f4-01-Balance+Content+FairLife+WeighIn+Satchel+ActionBubble.luau, f4-02-Hud.luau, f4-03-ContestCard.luau; f4\plan-f4.json.
- Tools: f4\tools\gen-chunks.mjs (round 3's), sync-gp-f4.mjs, newwide.mjs, inventory.luau.
- Play: f4\play\recorder-f4.luau and sessionA-log.txt, sessionB-log.txt, sessionC-log.txt, sessionD-log.txt.
- Captures: f4\frames\*.jpg (nine).
- Inventories:
  - f4\studio-before-f4.txt;
  - studio-after-f4.txt;
  - f4\studio-postplay-f4.txt (+ preflight lines).
- Gate and parity: f4\gate-f4.json, gp\reports\last-gate.json, mirror-input-f4\; FireServer cross-check: f4\fireserver-before.txt and fireserver-after.txt.

TOTAL: 8 scripts, 6188 lines (+305 net; Copy 93 → 97 rows)
READY FOR REVIEW