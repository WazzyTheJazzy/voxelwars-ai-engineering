=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 (fast build; Aiden: "Let's get Drop 5.1 published asap")
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/245-luau-reviewer-drop51-client-polish.md (filed verbatim by the Game Master from the hand-back)
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/239-roblox-architect-drop51-delta.md (sections 2.2, 4.3 and 4.9), over architecture-v2-drop5.md
Task: CLIENT LENS review of luau-scripter report 242: Drop 5.1 client polish and the props' react hook H, 15 client scripts, diffed against 654c4ce (live v796)
Scope: MEDIUM. 15 scripts read in full (14,200 lines). 17 integration points checked. Out of scope: 240's server modules (their own review) and the other 54 scripts, which I read only where these 15 call them (Notify, ButtonFeel, Hud's chip, ContestCard.showing, Fx.burst, ClientState.busy/prizeBed, FolkTalk's TalkPrompts, SeasonService.buildPrize, GuessService's reveal timing, FairRules.revealAt/tiersFor).
Completeness: every in-scope script was read to its last line. In Studio, the Source of all 15 matches the 7439f75 mirror by bytes and djb2 (execute_luau, Edit), so the mirror line numbers are Source line numbers. Every --!strict header was read in Studio.
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: #72's Prize focus reaches outside the BedFence, and a press there walks the avatar into the fence
Location: StarterPlayer.StarterPlayerScripts.Client.Season:256-264 (focusDistance) and :290-301 (walkWithin); header comment :38-42   (mirror: StarterPlayer/StarterPlayerScripts/Client/Season.luau:256 and :290)
Expected: 239 4.9 and buglist #72 ("Standing on a Prize bed's half away from its TendAnchor shows no bubble"). The bed's far half offers the bubble, and a press that waits only for the server's reach walks to the TendAnchor.
Actual: focusDistance = min(anchor distance, soil-footprint distance). That keeps the Prize focus up to Ui.PromptDistanceStuds (12) outside the soil on the far side and both sides as well. I measured all six beds (Bed1-Bed6):
- Each BedFence is a 24x24 ring flush with the soil's edge, at y 1.0-2.5 over ground at y 0.02, so it is a 2.5-stud wall.
- It is open only at a gate of about 6 studs in front of the TendAnchor. The near side has posts and rails.
- A ray at y 1.2-2.3 from 3 studs outside each bed's far edge to its anchor hits the BedFence on all six beds.
- From the soil's far half the same line is clear on all six. The giant's parts are CanCollide false, from ServerStorage.Templates.Pumpkin.
- The far half is 19.1 studs from the anchor, past Season.ReachStuds (16), so that is where walkWithin's straight Humanoid:MoveTo(anchor) runs.
Impact: a player beside or behind their own bed sees "Plant" or "Tend +N lbs". That includes the field's outer edge and the 6-stud gaps between beds. With the tend ready, E or the TendButton walks the avatar straight into the fence. It pushes there until MoveTo's 8-s timeout or until the player steers, and nothing is sent. In Halloween week F and the FaceButton do the same, because openFaces walks first. Before 5.1 no bubble showed there. This is a polish fix, so it is live as installed.
Fix: luau-scripter: in Season, count the soil only while the player stands on it, and walk only from on the soil. These are three exact-string edits, and ActionBubble stays unchanged. The #72 case (standing on the bed's far half) still offers the bubble and walks.
Current code (1 of 3, lines 38-42):
```lua
-- Drop 5.1 (buglist #72; report 239 4.9): the bubble's focus is measured to the own bed's soil
-- footprint as well as to its TendAnchor at the bed's near edge, so the bed's far half offers it
-- too, and walkToBed() sends a press that is out of Season_Tend's reach there walking to the
-- TendAnchor; the server's reach and rules are unchanged. Buglist #61: the planting banner's
-- finale date is "D MMM".
```
Replacement code (1 of 3):
```lua
-- Drop 5.1 (buglist #72; report 239 4.9): standing on the own bed's soil holds the bubble's focus
-- as well as the TendAnchor's range at the bed's near edge, so the bed's far half offers it too,
-- and walkToBed() sends a press that is out of Season_Tend's reach there walking to the
-- TendAnchor (only from on the soil: the BedFence is open only toward the anchor); the server's
-- reach and rules are unchanged. Buglist #61: the planting banner's finale date is "D MMM".
```
Current code (2 of 3, lines 256-264):
```lua
-- How far the own bed's TendAnchor is while the bubble may offer it (the season open, the profile
-- ready, a bed); math.huge otherwise. Every frame: no table is built. Drop 5.1 (#72, report 239
-- 4.9): the nearer of the TendAnchor and the bed's soil footprint, so its far half offers it too.
function Season.focusDistance(): number
	if not _seasonOpen or not ClientState.canAct() then
		return math.huge
	end
	return math.min(bedDistance(), soilDistance())
end
```
Replacement code (2 of 3):
```lua
-- How far the own bed's TendAnchor is while the bubble may offer it (the season open, the profile
-- ready, a bed); math.huge otherwise. Every frame: no table is built. Drop 5.1 (#72, report 239
-- 4.9): standing on the bed's own soil counts as at the bed (0), so its far half offers it too;
-- off the soil only the TendAnchor's distance counts, as before, since the BedFence (2.5 studs
-- from the ground, open only at its gate by the TendAnchor) stands between the far and side
-- approaches and the anchor.
function Season.focusDistance(): number
	if not _seasonOpen or not ClientState.canAct() then
		return math.huge
	end
	return if soilDistance() <= 0 then 0 else bedDistance()
end
```
Current code (3 of 3, lines 290-301):
```lua
-- Drop 5.1 (#72): a press made further than reach from the TendAnchor (the bed's far half, where
-- the bubble now holds) walks the character to it (Humanoid:MoveTo: a thumbstick or a key takes
-- over at once); true when it walked. Intent only, as a tap on a slot in the world walks there.
local function walkWithin(reach: number): boolean
	local bed = ClientState.prizeBed()
	local humanoid = ClientState.humanoid()
	if bed == nil or humanoid == nil or bedDistance() <= reach then
		return false
	end
	humanoid:MoveTo(bed.anchor.Position)
	return true
end
```
Replacement code (3 of 3):
```lua
-- Drop 5.1 (#72): a press made further than reach from the TendAnchor while standing on the bed's
-- soil (its far half, where the bubble now holds) walks the character to it (Humanoid:MoveTo: a
-- thumbstick or a key takes over at once); true when it walked. Only from on the soil: the bed is
-- open toward its TendAnchor and the giant does not collide, so that straight line is clear, while
-- from outside the BedFence it would push into the fence. Intent only, as a tap on a slot walks.
local function walkWithin(reach: number): boolean
	local bed = ClientState.prizeBed()
	local humanoid = ClientState.humanoid()
	if bed == nil or humanoid == nil or bedDistance() <= reach or soilDistance() > 0 then
		return false
	end
	humanoid:MoveTo(bed.anchor.Position)
	return true
end
```
Predicted Season after the three edits: 34,483 bytes, djb2 113763520 (from 33,967 bytes, djb2 1358958768). I applied the edits to a scratch copy of the mirror, and StyLua 2.5.2 --check and Selene 0.29.0 (roblox std) are both clean on it (0 errors, 0 warnings). The predicted text is in my scratchpad at rev245/predicted/src/Season.luau.
Verification (play): use a ready Prize. On Bed<k>'s soil far half (Bed5: about (146, y, -172)), a press walks straight through the gate to the TendAnchor and the next press sends Season_Tend once. From 3 studs behind the far fence (146, y, -182) no bubble shows.

#2 [LOW]: 234b #11's wait cap runs from the punch's arrival, so a reveal held behind a moment still lets the punch play first
Location: StarterPlayer.StarterPlayerScripts.Client.FairCard:74-85 (type Punch) and :677-703 (waitsForReveal)   (mirror: StarterPlayer/StarterPlayerScripts/Client/FairCard.luau:677)
Expected: 239 4.3 (234b #11): a guess's punch waits until revealShownAt() + GuessPunchAfterSeconds, at most GuessPunchWaitSeconds, so the reveal's words come first.
Actual:
- The 6-s cap counts from arrivedAt, the moment row 31 arrives. But playNext asks waitsForReveal only after its guards pass: no punch playing, no moment, no calm card.
- The reveal comes at the weigh-off round's end (FairRules.revealAt). Sometimes rows 31 and 35 arrive while a moment or a calm card holds both for more than 6 s: a regatta round in progress, a WeighIn moment, or a first weigh-off's two-beat ContestCard (about 8.5 s).
- In that case the cap has already expired when the guard opens. Section.Moment's playNext plays the punch, or FairCard.onSecond does (it runs before GuessStand.onSecond and Notify.onSecond in FairClient's second steps).
- The punch's moment then holds the reveal notice, because Notify.showNext needs not-busy, so the words come after the punch, as before 5.1.
- Nothing is lost or doubled: the punch leaves the queue exactly once (playNext:736), and the cap always frees it.
Impact: the ordering fix misses the round and first-weigh-off paths. It is cosmetic, and 239 4.9 lists the item as tier L.
Fix: luau-scripter: start the cap when the punch could first have played (heldAt), not when it arrived. It may ride with wave 3's FairCard install.
Current code (1 of 2, lines 74-85):
```lua
-- A punch to show (row 31): its game, the holes after it, the holes it added, whether the card is
-- full after it, whether it is the card's first ever, its prize (row 32) once that arrives, and
-- when it came (os.clock(), Drop 5.1: a guess's punch waits for its reveal).
type Punch = {
	gameIndex: number,
	holesAfter: number,
	added: number,
	full: boolean,
	first: boolean,
	prize: Prize?,
	arrivedAt: number,
}
```
Replacement code (1 of 2; notePunch's table literal needs no change, the new field is optional):
```lua
-- A punch to show (row 31): its game, the holes after it, the holes it added, whether the card is
-- full after it, whether it is the card's first ever, its prize (row 32) once that arrives, when
-- it came (os.clock(), Drop 5.1: a guess's punch waits for its reveal) and when it could first
-- have played (os.clock(): the reveal wait's cap runs from then).
type Punch = {
	gameIndex: number,
	holesAfter: number,
	added: number,
	full: boolean,
	first: boolean,
	prize: Prize?,
	arrivedAt: number,
	heldAt: number?,
}
```
Current code (2 of 2, lines 677-703):
```lua
-- Drop 5.1 (234b #11; report 239 4.3): whether a guess's punch still waits for its reveal's words:
-- until the reveal's notice showed after the punch came (GuessStand's clock), plus
-- FairCard.GuessPunchAfterSeconds, and never past GuessPunchWaitSeconds after it came. With no
-- clock, either row absent (Balance's 5.1 rows), or a clock that errors (dropped, one warning),
-- nothing waits.
local function waitsForReveal(punch: Punch): boolean
	local clock = _revealClock
	local after = (Card :: any).GuessPunchAfterSeconds
	local most = (Card :: any).GuessPunchWaitSeconds
	local row = Content.FairGames[punch.gameIndex]
	if clock == nil or row == nil or row.kind ~= Kinds.Guess then
		return false
	elseif typeof(after) ~= "number" or typeof(most) ~= "number" then
		return false
	end
	local now = os.clock()
	if now - punch.arrivedAt >= most then
		return false
	end
	local ok, shownAt = pcall(clock)
	if not ok or typeof(shownAt) ~= "number" then
		_revealClock = nil
		warn("FairCard: the guess's reveal clock failed and is dropped: " .. tostring(shownAt))
		return false
	end
	return shownAt < punch.arrivedAt or now < shownAt + after
end
```
Replacement code (2 of 2):
```lua
-- Drop 5.1 (234b #11; report 239 4.3): whether a guess's punch still waits for its reveal's words:
-- until the reveal's notice showed after the punch came (GuessStand's clock), plus
-- FairCard.GuessPunchAfterSeconds, and never past GuessPunchWaitSeconds after the punch could
-- first have played (playNext asks only once no punch plays and no moment or calm card holds it,
-- so a reveal held behind a round or the weigh-off's card still speaks first). With no clock,
-- either row absent (Balance's 5.1 rows), or a clock that errors (dropped, one warning), nothing
-- waits.
local function waitsForReveal(punch: Punch): boolean
	local clock = _revealClock
	local after = (Card :: any).GuessPunchAfterSeconds
	local most = (Card :: any).GuessPunchWaitSeconds
	local row = Content.FairGames[punch.gameIndex]
	if clock == nil or row == nil or row.kind ~= Kinds.Guess then
		return false
	elseif typeof(after) ~= "number" or typeof(most) ~= "number" then
		return false
	end
	local now = os.clock()
	local heldAt = punch.heldAt or now
	punch.heldAt = heldAt
	if now - heldAt >= most then
		return false
	end
	local ok, shownAt = pcall(clock)
	if not ok or typeof(shownAt) ~= "number" then
		_revealClock = nil
		warn("FairCard: the guess's reveal clock failed and is dropped: " .. tostring(shownAt))
		return false
	end
	return shownAt < punch.arrivedAt or now < shownAt + after
end
```
Predicted FairCard with this fix alone: 40,069 bytes, djb2 4071784770 (from 39,730 bytes, djb2 479394049). StyLua and Selene are clean on the scratch copy (rev245/predicted/src/FairCard.luau). If wave 3's 3.5 hunks land in the same install, the prediction must be recomputed from the merged text.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (untouched). PurchaseFinished appears only on the server (MonetizationService:9, 188, 386). None of the 15 changes a purchase path, and no E or key path prompts a Robux purchase (PassPlot's E only opens the Treats tab).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. Nothing in these 15 is a paid random item or paid trading (239 1.5).
- Free text between players: none. There is no TextBox in game content: search_game_tree finds only Studio's own RobloxPluginGuiService.MaterialPicker, and LoadingScreen only reads GetFocusedTextBox. KeeperVoice and the react hook carry Content lines and motion only.
- Client-supplied amount/reward/position/outcome: none. There is no new FireServer site. #75's keys fire the same intent-only remotes as before: Garden_* with a slot index, Shop_BuySlot and Season_Tend with no payload, Fair_Start with a game index and option 0.

VERIFIED CORRECT:
- Security, remotes: 242 adds no remote and no FireServer/InvokeServer site. Per-module counts equal 654c4ce: ActionBubble 5, FairPlay 4, GuessStand 2, Satchel 2, Season 2, Stall 1, the other nine 0. No server script handles a prompt trigger (only the client's ActionBubble:1651 and Stall:584), so the key path drops nothing the engine's trigger did.
- Security, #75 (ActionBubble:836-930, 1651-1665):
  - A bound key calls triggered(), the function PromptTriggered calls, or Stall.open(), Stall:584's own action, behind the same not-busy gate plus prompt.Enabled.
  - It binds only prompts that are Enabled, HoldDuration 0 and not in _promptShown. PromptShown unbinds inside its handler and PromptHidden rebinds, so the engine and the key never both answer one press.
  - chooseFocus returns -1 while busy or unable to act (393), so nothing is bound during a round, a moment, death or respawn. Bindings survive respawn by design and re-sync every frame.
  - It rebinds only on change (UnbindAction before BindActionAtPriority). There are at most 3 actions and _bound has at most 3 entries. _promptShown is keyed by the place's fixed prompts (130 in Edit, plus FolkTalk's one-time TalkPrompts), so there is no leak.
  - Only one E prompt is ever enabled on the client (setPrompts:484-502), so OnePerButton exclusivity never shows another E prompt beside a bound key.
  - No other client binding takes E, ButtonX, R, ButtonY, F or ButtonR1.
- Security, H dark: PropLife.answersOpen() is (Balance.Fair :: any).Drop51Open == true. Balance:927 sets DROP51_OPEN, which is false on a live server, and a missing row reads false. When dark: Pat is not offered (122-127), Splash keeps its FX and sound but does not scatter (297-299), and the hats stay still (316). The react call is pcall'd. CountrysideLife's dark per-frame cost is dartShare 0 plus a zero-angle tip. Its unguarded rows (Prop.ScatterStuds/ScatterSeconds/RegroupSeconds) exist in v796's Balance, and the three new rows go through reactRow.
- Security, rays:
  - FairPlay floorUnder (339-361) casts one ray per GameStart mark, once (cached in _starts), excluding all characters and ClientFx, with RespectCanCollide and a pcall, falling back to the mark. It has no per-frame cost.
  - Ducklings onSurface (161-168) includes only {workspace.Terrain}, with IgnoreWater false, and lifts only upward. It cannot hit a character, ClientFx or a part, and casts at most one ray per drawn leader per frame.
- Data: no DataStore, profile or schema code is in these 15.
- Memory and lifecycle:
  - StallCat sendHeart (553-609) uses the pool of Cat.HeartsAtOnce. It cancels tweens before uses += 1, and retire runs on the fade's Completed behind the uses guard, so a reused or stalled heart is left alone.
  - KeeperVoice (FairLife 1531-1560) is one client-local Part, made once, with Anchored true, CanCollide/CanQuery/CanTouch/CastShadow false and Transparency 1. It moves only while Pip has bubbles.
  - A mover with reactUntil animates only for its reaction (CountrysideLife 834).
  - A waiting duckling line holds its height (Ducklings 549, 562), so 242 #4 is fixed.
  - walkToBed's MoveTo ends on player input, on its own timeout, or on FairPlay.enterMode's humanoid:Move(Vector3.zero) (1256-1259).
- Cross-system:
  - The require graph is acyclic across all 34 Client modules: GuessStand requires FairCard, and FairCard never requires GuessStand, Notify or FairPlay.
  - Reveal clock: GuessStand.init registers it (797), and onShow stamps it whenever Notify shows the card (Notify:144-147).
  - 234b #12: `raised` uses FairRules.tiersFor, which v796 also has.
  - Every new row read is guarded. The rows exist: Balance 927, 1168-1170, 900-901, 654 and Content 1543.
  - FairClient's shared deadline (120-134) starts only after the six required ScreenGuis are found, so GameGui and CardGui are already present.
  - Every kind of GoalPicker.tap answers, and Trail.press bursts PlotSparkle within ArriveStuds, otherwise it presses like Find seeds.
  - Stall #60 cannot flap (the short form sticks until the line or the width changes).
- Conventions: all 15 begin with --!strict. They use task.* only, Instance.new then Parent last, and named UPPER_SNAKE constants for every new number.
- Not confirmed:
  - Studio Script Analysis (the strict type check): the MCP has no tool that reads it.
  - #75 on a join inside the stall's reach: the ShopPrompt is Enabled in the place file, so its first PromptShown can come before ActionBubble.init connects. Then both the bound E and the engine reach Stall.open, which is harmless because it is idempotent. Playtest: spawn by the stall, press E once, and StallGui should open once with one UiOpen.
  - #1 and #2 after their fixes: their verification steps above, plus for #2 a guess revealed during a regatta round and at a first weigh-off.
  - The #73 gift pop, in blind play.
  - A goal-chip tap now turns the camera like Find seeds; fresh eyes should judge whether it reads as an answer.
  - The chip bump shares PressScale with ButtonFeel's release tween.
  - #60's TextFits read at the stall's first open.
  - 242 #8's list.

SCRIPTER 242 ISSUES (#1-#8):
- #1 (#73 stricter than 4.9): ACCEPT. The pop can be deferred while an offer stays up, but the gift is never lost: Satchel's Gift tab Dot and ClaimButton (307-317) and the come-back chip's GoalGiftWaiting (GoalPicker 602-604) still offer it. Blind play notes whether the pop came.
- #2 (ray per leader): ACCEPT. Ducks.SurfaceCheckSeconds is now a dead Balance row; drop it or use it at 240's next Balance touch.
- #3 (Pat during a dip): ACCEPT. The nod is smoother (CountrysideLife 928-930).
- #4 (a waiting line rose): VERIFIED FIXED (Ducklings 549, 562).
- #5 (FieldArch): ACCEPT. prizeGoal needs an own bed (GoalPicker 300), so the arch is only a race fallback, and a renamed arch falls back to a chip bump.
- #6 (in-module constants): ACCEPT. They are named and sit beside each module's existing presentation constants. LATE_PLANT_DAYS can become Balance.Goals at the next Balance touch.
- #7 (Pip's side views): ACCEPT as a world/experience note.
- #8 (checked only statically): ACCEPT. See Not confirmed.

WAVE 3 MUST KEEP (FairPlay, FairCard, ActionBubble's #75):
- FairCard:
  - playNext keeps its order: guards, then waitsForReveal, then table.remove. Every Punch keeps arrivedAt, plus #2's heldAt.
  - 239 3.5's notePunch change is due. `full = full == 1 or after >= Card.Holes` (946) would play "Full card!" on the release day's unpaid 4th hole once Holes is 4. Today it has no live effect, because the build is dark with Holes 3.
  - FairCard must never require GuessStand, Notify, FairPlay, TractorPull or KiteHill. A cycle would stop the boot, because FairClient:174 requires it unprotected.
- FairPlay:
  - Keep Start.floor and `found.point = best.floor + Vector3.new(0, OFFER_LIFT_STUDS, 0)` (575) when offer() gains handlers.mode.
  - Never require the game modules.
  - The Hold and Slider bindings must not take E or ButtonX, because #75 binds those whenever a focused prompt is off screen. In-round keys are free, since the focus is -1 while busy.
  - The FairTest verbs down/up/slider replace the warnOnce at 1652-1653.
- ActionBubble:
  - MODE_BUTTONS.Kite must list GameButton first, because E presses the mode's first button.
  - A Cheer offer without a ProximityPrompt gets no E, because #75 binds only the offer's prompt keys.
  - The LookButton's F stays a UserInputService `not processed` check, as FACE_KEY does.

WAITING ON AIDEN:
- None

FIX ORDER: #1 (Season, one install, before Aiden's next Alt+P if possible), then #2 (FairCard, alone or with wave 3's FairCard hunks). The two fixes do not depend on each other.

VERDICT: NEEDS FIXES

GAME MASTER, after the review (2026-10-26): #1 installed by the GM as the reviewer's three exact edits (five hunks) in one non-yielding chunk with the base asserted: Season 33,967 B djb2 1358958768 -> 34,483 B djb2 113763520, equal to the prediction and read back. #2 and the WAVE 3 MUST KEEP list went to luau-scripter 246 (FairCard, FairPlay, ActionBubble).
