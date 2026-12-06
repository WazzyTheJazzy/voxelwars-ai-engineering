=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, R2-S10-FEEL fix round 1 (offline review of a PREPARED change; nothing is applied)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-feel-fix1.md (NOT written: this run's harness refuses report files from subagents ("return findings as text"); Game Master, file this text verbatim at that path)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md, plus experience-designer-feel-f3.md (PUNCH LIST #1-#5), roblox-playtester-feel-f1.md (C153 Rows), the last entry in state.json's decisions ("FEEL fix round 1") and the KitHead = 0 decision (given in the prompt; it is not in state.json yet)
Task: (no separate Task line was sent; taken from the Cycle line and FOCUS 1-7) review the prepared fix round 1 in scratchpad feel-fix1/ (9 Sources, the ui/34 chunk, the audio kit json, the edit lists, the replay and the apply order) against F3 #1-#5, F1's C153 Rows and the decisions, live safety first. I read the scripter report luau-scripter-feel-fix1-prep.md (revision 2) in full.
Scope: MEDIUM — 2 files read in full (new/WardrobeStage.luau 1756 lines, new/ui/34-wear-sparkle.luau 95 lines: 1851 lines). The other 8 Sources were read hunk by hunk from calc/*.diff and calc/rev2-*.diff, with context and the functions they call or are called by. 17 integration points checked. Out of scope: the 138 unchanged scripts beyond those call sites; visuals and sound quality (experience-designer, and Aiden's ears at Ask F3); runtime behaviour (the re-check plan).
Completeness: every in-scope script read to its last line, counts matched (WardrobeStage 1756/1756, ui/34 95/95; the 8 others end `return <Module>` at the replay's line counts). Studio equals the base: my read-only hash chunk gives exactly summary.json's "before" bytes/djb2/lines for all 9 targets, and DevPlayLock is nil. orig/ equals src-mirror byte for byte (cmp on the 9 Sources and the 2 repo files).
Play session: none (get_studio_state: Edit only). Studio use: 2 read-only Edit chunks (the hash, and a re-run of the head-stand geometry; no require, nothing created or changed), 2 script_grep, 1 search_game_tree.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (the real mirror is unchanged. My re-run of foreman mirror-gate on a scratch copy of src-mirror with the 9 prepared Sources: PASS, totals clean, 147 files; only those 9 files differ from src-mirror)

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 4)

#1 [MEDIUM]: Under the match look, an outfit try-on that is still loading shows an empty outfit slot, because the new class look goes on before its outfit
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage, prepared new/WardrobeStage.luau: SetMatchLook :1513-1526, TryOnPiece :1326-1357, putOn :789-798, Apply :1308-1319. Callers in Controllers.Wardrobe (new/Wardrobe.luau): onCard :1052-1062, setChip :1007-1010, toggleMatchLook :1119-1121.   (mirror after apply: StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau, same lines)
Expected: the old piece stays until the new piece has loaded. Then the new piece, its look, its sparkle and its motion arrive in one frame (GM decision "FEEL fix round 1", F3 #1, and the scripter's own design note "SetMatchLook after the tap re-wears the old outfit until the swap").
Actual:
- onCard calls TryOnPiece("Outfit", B). It defers, so Dress.Outfit stays A.
- With the match look on, onCard then calls SetMatchLook(classForLook()) at once. classForLook reads tryOns.Outfit, which addTray has already set to B, so it returns B's class.
- SetMatchLook sets MatchLook to B's class, dresses B's gear, and re-wears the Outfit slot with A under Context "Match", ClassId B.
- Wear.Attach refuses A there: Wear.OutfitShows with Theme.KitArt.OutfitInMatch "OwnClass" (Theme:792, Wear.luau:274-294).
- setChip and toggleMatchLook do the same while an outfit waits.
Impact: with "In a match as" on, every first try-on of another class's outfit shows the bare body under the new class's gear for the whole wait. That is 1-3 frames when the join preload already has the piece, and up to Load.MaxSeconds 0.5 s when it does not. This is the F3 #1 symptom this round removes. No C153 mark can see it, because Motion and Sparkle use the stage-level Apply, which never waits.
Fix: luau-scripter — in WardrobeStage, hold a class look asked for while an outfit try-on waits, and put it on with that outfit at its swap, or at once when an Apply drops the wait. A look-off request still goes on at once.
- Paste blocks A-I as one edit list. Blocks A, B, D and G also carry #2 and #4; block C is #3.
- Byte-exact copies of the blocks are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-fix1\proposed\blocks.json. Take them from there rather than from this text, which may lose tabs in transport.
- The full proven Source is C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-fix1\proposed\WardrobeStage.luau: 56143 bytes, djb2 3216035792, 1798 lines, last line `return WardrobeStage`.
- I proved the paste with review-fix1\proposed.mjs: each current block occurs exactly once at its turn, StyLua 2.5.2 --check is clean, and Selene 0.29.0 gives 0/0/0.
- Then regenerate edits/WardrobeStage.json, WardrobeStage.whole.json, summary.json and the digest after all 9 steps. Re-run replay.mjs, StyLua, Selene and the scratch mirror-gate.
- No other script changes. Wardrobe keeps its prepared Source.

Block A, the Pending type (:121-131)
Current code:
```lua
-- A card's try-on waiting for its piece's content (FEEL fix round 1): Loaded once PreloadAsync answers; Statuses
-- counts its answers by AssetFetchStatus name. The tap's clock, Heartbeat frame and Unix ms are for Debug.
type Pending = {
	Slot: string,
	Id: string,
	Sparkle: boolean,
	Rarity: string?,
	Loaded: boolean,
	Statuses: { [string]: number },
	TapAt: number,
```
Replacement code (paste as-is):
```lua
-- A card's try-on waiting for its piece's content (FEEL fix round 1): Loaded once PreloadAsync answers; Statuses
-- counts its answers by AssetFetchStatus name. HeldLook: a class match look asked for while an outfit waits, put on
-- with it at the swap (SetMatchLook). The tap's clock, Heartbeat frame, Unix ms and fetch statuses are for Debug.
type Pending = {
	Slot: string,
	Id: string,
	Sparkle: boolean,
	Rarity: string?,
	Loaded: boolean,
	Statuses: { [string]: number },
	HeldLook: string?,
	FetchAtTap: { [string]: number },
	TapAt: number,
```

Block B, putOn with applyMatchLook before it (:789-798)
Current code:
```lua
-- The swap: the piece at rest, then its sparkle (whose box is the piece at rest), then its motion, all before the
-- frame renders, so the motion's first pose is the first thing drawn of it (review #1, R10).
local function putOn(s: Session, slot: string, id: string, sparkle: boolean, rarity: string?)
	s.Dress[slot] = id
	wearSlot(s, slot)
	if sparkle then
		WardrobeStage.Sparkle(slot, rarity)
	end
	WardrobeStage.TryOn(slot)
end
```
Replacement code (paste as-is):
```lua
-- The match look on the clone: the class's gear (or none), and the outfit worn again under it. An outfit of another
-- class does not show under a class look (Wear.OutfitShows).
local function applyMatchLook(s: Session, clone: Model, classId: string?)
	s.MatchLook = classId
	if classId then
		ClassGear.Dress(clone, classId)
	else
		ClassGear.Clear(clone)
	end
	wearSlot(s, "Outfit") -- the outfit follows the look: shown in the room, in a match only per Wear.OutfitShows
end

-- The swap: the piece at rest (an outfit with the class look held for it), then its sparkle (whose box is the piece
-- at rest; none while the Hair or Eyes chip has the hat off), then its motion, all before the frame renders, so the
-- motion's first pose is the first thing drawn of it (review #1, R10).
local function putOn(s: Session, pending: Pending)
	local slot = pending.Slot
	s.Dress[slot] = pending.Id
	local clone = s.Clone
	local look = pending.HeldLook
	if look and clone and slot == "Outfit" then
		applyMatchLook(s, clone, look)
	else
		wearSlot(s, slot)
	end
	if pending.Sparkle and not (slot == "Head" and hatOff(s)) then
		WardrobeStage.Sparkle(slot, pending.Rarity)
	end
	WardrobeStage.TryOn(slot)
end
```

Block C, startLoad's nothing-to-fetch branch (:804-808; issue #3)
Current code:
```lua
	local list = pieceContent(template)
	if #list == 0 then
		pending.Loaded = true
		return
	end
```
Replacement code (paste as-is):
```lua
	local list = pieceContent(template)
	if #list == 0 then
		pending.Loaded = true
		piecesLoaded[pending.Id] = true -- nothing to fetch, so its next try-on swaps at the tap
		return
	end
```

Block D, loadReading's fetch readings (:842-843; issue #4)
Current code:
```lua
		statuses = table.clone(pending.Statuses),
		fetchAtSwap = if template then fetchCounts(contentIds(template)) else {},
```
Replacement code (paste as-is):
```lua
		statuses = table.clone(pending.Statuses),
		fetchAtTap = table.clone(pending.FetchAtTap),
		fetchAtSwap = if template then fetchCounts(contentIds(template)) else {},
```

Block E, stepPending's swap (:865)
Current code:
```lua
			putOn(s, slot, pending.Id, pending.Sparkle, pending.Rarity)
```
Replacement code (paste as-is):
```lua
			putOn(s, pending)
```

Block F, Apply (:1313-1316)
Current code:
```lua
	s.Pending[slot] = nil -- a direct change of the slot drops a card's try-on still loading for it
	s.Dress[slot] = if id then id else ""
	wearSlot(s, slot)
	if motion == true then
```
Replacement code (paste as-is):
```lua
	-- A direct change of the slot drops a card's try-on still loading for it; a class look held for that outfit goes
	-- on now, as it would have at the swap.
	local dropped = s.Pending[slot]
	s.Pending[slot] = nil
	s.Dress[slot] = if id then id else ""
	local look = if dropped then dropped.HeldLook else nil
	local clone = s.Clone
	if look and clone and slot == "Outfit" then
		applyMatchLook(s, clone, look)
	else
		wearSlot(s, slot)
	end
	if motion == true then
```

Block G, TryOnPiece's record and swap (:1343-1357)
Current code:
```lua
		Statuses = {},
		TapAt = os.clock(),
		TapFrame = frameCount,
		TapUnix = nowUnix(),
	}
	if template and not piecesLoaded[id] then
		s.Pending[slot] = pending
		startLoad(pending, template)
		return
	end
	if template then
		lastLoad = loadReading(pending, true, false, 0, template)
	end
	putOn(s, slot, id, sparkle, rarity)
end
```
Replacement code (paste as-is):
```lua
		Statuses = {},
		HeldLook = if waiting then waiting.HeldLook else nil, -- a superseded outfit's held look carries over
		FetchAtTap = if template then fetchCounts(contentIds(template)) else {},
		TapAt = os.clock(),
		TapFrame = frameCount,
		TapUnix = nowUnix(),
	}
	if template and not piecesLoaded[id] then
		s.Pending[slot] = pending
		startLoad(pending, template)
		return
	end
	if template then
		lastLoad = loadReading(pending, true, false, 0, template)
	end
	putOn(s, pending)
end
```

Block H, SetMatchLook (:1516-1526)
Current code:
```lua
	if not s or not clone then
		return
	end
	s.MatchLook = classId
	if classId then
		ClassGear.Dress(clone, classId)
	else
		ClassGear.Clear(clone)
	end
	wearSlot(s, "Outfit") -- the outfit follows the look: shown in the room, in a match only per Wear.OutfitShows
end
```
Replacement code (paste as-is):
```lua
	if not s or not clone then
		return
	end
	-- Review fix1 #1: while a card's outfit is still loading, a class look waits for it, because the outfit still worn
	-- may be another class's and would not show under it (an empty outfit slot until the swap). The look off goes on
	-- at once: every outfit shows in the room's own look.
	local waiting = s.Pending.Outfit
	if waiting then
		waiting.HeldLook = classId
		if classId then
			return
		end
	end
	applyMatchLook(s, clone, classId)
end
```

Block I, the header (:31)
Current code:
```lua
	  SetTag(spec, vip), SetFrame(color?), SetMatchLook(classId?), Ring()
```
Replacement code (paste as-is):
```lua
	  SetTag(spec, vip), SetFrame(color?), Ring()
	  SetMatchLook(classId?)      the class's gear and the outfit under it; a class look asked for while a card's
	                              outfit is still loading goes on with that outfit at its swap (review fix1 #1)
```

What the blocks keep:
- A look held for an outfit goes on in the swap frame, whether the load finished or timed out, and before Sparkle and TryOn. So TryOn still returns false for an outfit under the match look, and the sparkle's box is still the outfit at rest.
- A later card on the same slot carries the held look over (block G), and the SetMatchLook that onCard calls next replaces it.
- Back to mine, Take off and redress (all through Apply) put the held look on at once. That is the state the prepared code reaches at the tap today.
- Leave drops the held look with the record.
- The stage-level paths (C153 Motion's SetMatchLook then Apply, C153 Sparkle, redress) never have a pending outfit, so their readings do not change.

#2 [LOW]: A below-Epic try-on can burst round a bare head when the Hair or Eyes chip takes the hat off during the wait
Location: WardrobeStage putOn :789-798, and Sparkle's Room kind :1630-1636, where the holder falls back to the clone's Head   (mirror: same file)
Expected: no sparks round a slot with no piece drawn (re-check plan #1).
Actual:
- The player taps a below-Epic hat, then the Hair or Eyes chip inside the wait.
- SetChip takes the hat off (:1372-1374), and the swap's wearSlot keeps it off (hatOff).
- Sparkle's Room kind falls back to the clone's Head, so cream stars burst round a bare head.
- Before this round the burst ran at the tap, while the Head chip was still showing.
Impact: a stray burst after a fast chip change; cosmetic.
Fix: luau-scripter — in putOn, `if pending.Sparkle and not (slot == "Head" and hatOff(s)) then` (already in #1's block B).

#3 [LOW]: A kit template with nothing to fetch is never cached, so each of its try-ons waits one Heartbeat
Location: WardrobeStage startLoad :804-808   (mirror: same file)
Expected: a piece with nothing to load swaps at the tap, as a loaded one does.
Actual: the `#list == 0` branch marks the record Loaded but never sets piecesLoaded. So every tap on such a piece (a kit stand-in made of plain parts, for instance) records a Pending and swaps on the next Heartbeat, with load.busy true for that frame.
Impact: one frame of delay and a needless Pending; nothing visible.
Fix: luau-scripter — add `piecesLoaded[pending.Id] = true -- nothing to fetch, so its next try-on swaps at the tap` in that branch (#1's block C).

#4 [LOW]: Debug().load cannot show whether the gate had anything to fetch
Location: WardrobeStage Pending :121-133, loadReading :829-849, TryOnPiece :1337-1347   (mirror: same file)
Expected: a strip reading that tells a fetch-side delay from a render-side one (FOCUS 2; the scripter's ISSUES #1).
Actual:
- fetchAtSwap is read after the load, so it reads Success in both cases.
- `waited` is only a proxy: PreloadAsync on content that is already fetched can still queue behind the join preload.
- Debug().load is enough to choose the next lever: a blank after a swap whose fetchAtSwap is all Success is render-side, whatever `waited` reads. It cannot show whether the gate ever does any work.
Impact: one strip cannot say whether the gate fetches anything or only adds 1-3 frames to each first tap.
Fix: luau-scripter — record the fetch statuses at the tap (`FetchAtTap`, #1's blocks A and G) and report them as `fetchAtTap` (#1's block D). How to read it: fetchAtTap all Success means the join preload already had the piece.

#5 [LOW]: Spec decision 7's premise is wrong: a missing WearFeel.Load.MaxSeconds stalls the room's frame step, it does not shorten the wait
Location: WardrobeStage stepPending :853-856 (`now - pending.TapAt >= LOAD.MaxSeconds`) and Debug :1741; ReplicatedStorage.Shared.WardrobeRules wearFeelProblems :210-212   (mirror: ReplicatedStorage/Shared/WardrobeRules.luau:210)
Expected: ValidateRows names every FEEL row the room reads.
Actual:
- With no MaxSeconds, the comparison throws inside step's pcall on every Heartbeat while a try-on waits, warned once. Turn, camera, cape, clips and candles skip those frames.
- With no Load table, Debug() throws.
- ValidateRows checks neither row, nor Sparkle.RoomColor.
Impact: none with today's rows. A later Theme edit would fail in play instead of in FeelHarness Choice.
Fix: luau-scripter, at the next WardrobeRules touch (not needed for this round): add these checks at the end of wearFeelProblems.
- FeelHarness Choice's control deep-copies Theme.Wardrobe and needs only `#slow >= 1`, so it keeps working.
- Proved on a scratch copy of the mirror (review-fix1\proposed\WardrobeRules.luau, block in review-fix1\proposed\rules-block.json): the current block occurs once, and StyLua and Selene are clean.
Current code:
```lua
		add("WearFeel.Motion.Outfit needs GapSeconds and Motion")
	end
end
```
Replacement code (paste as-is):
```lua
		add("WearFeel.Motion.Outfit needs GapSeconds and Motion")
	end
	-- FEEL fix round 1: a card's try-on waits at most Load.MaxSeconds (a missing row stalls the room's frame step while
	-- a try-on waits), and the below-Epic burst takes Sparkle.RoomColor.
	local load = feel.Load
	if type(load) ~= "table" or type(load.MaxSeconds) ~= "number" or load.MaxSeconds <= 0 then
		add("WearFeel.Load.MaxSeconds is not above 0")
	end
	if typeof(sparkle.RoomColor) ~= "Color3" then
		add("WearFeel.Sparkle.RoomColor is not a Color3")
	end
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt in ServerScriptService.Server.Services.ReceiptService (script_grep: `MarketplaceService.ProcessReceipt = ReceiptService.Process`). This round touches no purchase code. PurchaseFinished appears only on the server: a comment in ReceiptService, and PassService's PromptGamePassPurchaseFinished handler, which re-checks ownership.
- ProcessReceipt count: 1, in ServerScriptService.Server.Services.ReceiptService
- PolicyService: not applicable to this change. No paid random or trading path is touched; the chests' PaidRandomAllowed gate is unchanged and was not re-reviewed here.
- Free text between players: none. The only TextBox in the DataModel is Studio's own MaterialPicker plugin GUI (RobloxPluginGuiService), not game UI.
- Client-supplied amount/reward/position/outcome: none. No remote, handler or fire was added or changed, and a try-on still fires 0 Locker_Equip; all of #1-#5 is client display.

VERIFIED CORRECT:
- Security:
- No remote or handler is touched (REMOTES none; remote-audit 0 on my gate re-run).
- Every new Studio hook asserts Config.IsStudio (ChestCutscene._SetBreak :2001-2004; WardrobeStage._SetBreak is unchanged).
- The probes are required only under Config.IsStudio (Audio.luau:30-31, MetaUI:2736 and :2762).
- AudioAlternates is required only by AudioProbe and SoundBoard; SoundBoard is TrainingPanel's Sounds tab, inside `if IS_STUDIO` (:509-511).
- Live safety (FOCUS 1):
- Theme lines 1-40 are byte-identical (diffed). KIT_ART_ENABLED and WARDROBE_ENABLED are IS_STUDIO.
- Theme's changed code lines are data rows only: RoomColor, Load, the Hat and Outfit Motion rows, KitHead and KitOutfit.
- AnimationPlayer reads WearFeel.Motion at load (:127) but uses it only behind KIT_ON (:2297).
- FaceDegrees is read only by ChestCutscene (grep) and is typed { [string]: number } (Theme:1845), so faces["Kit" .. row.Slot] is strict-clean.
- faceFor with kit false is rad(faces[slot] or Default) before and after, and kit is false live (kitTemplateOf :529-531, its caller :883).
- Config's 3 changed rows sit inside `if theme.KitArt.Enabled` (WearRare) and `if theme.Wardrobe.Enabled` (TakeOff, Swish).
- MetaUI requires Wardrobe only if Theme.Wardrobe.Enabled (:67-69), and only Wardrobe and WardrobeProbe require WardrobeStage (grep).
- The ui/34 chunk asserts GameId 10773531246, PlaceId 102398406188704, IsStudio and not running. It writes only Assets.Fx.WearSparkle, which only WardrobeStage reads.
- The scripter's live proof holds as I read it.
- #1 load-before-swap (FOCUS 2), traced through new/WardrobeStage.luau end to end:
- Last tap wins: TryOnPiece drops the slot's record (:1335), and there is one record per slot.
- A second tap on the piece already waiting keeps that wait (:1331-1334).
- Back to mine (Wardrobe :537), Take off (:486), a tap on the worn card (:1046), watchRoom (:1418), landOnto (:1453) and redress all go through Apply, which drops the record (:1313).
- Wear and Wear all fire Locker_Equip without Apply. The waiting piece, which is the one being worn, still swaps in, which is right.
- Leave clears every record before the Heartbeat is disconnected (:1228).
- The load thread closes over its own record and the session cache only (:803-827).
- stepPending removes a record before it swaps (:857), and putOn never adds one, so iterating while it swaps is safe.
- Threads and per-frame cost: no new connection. There is one PreloadAsync thread per uncached tap, and it ends when PreloadAsync answers. While the room is open, each frame adds one loop over an empty table.
- The tap still answers at once: onCard's sounds, tray, render and Bump run unchanged around TryOnPiece. No sound plays inside putOn, Sparkle or AnimationPlayer.TryOn (grep), so C153 Played's 0.15 s TapWait still counts them.
- Dress points at an unloaded piece only after a capped timeout, by design. The stage-level Apply paths (landOnto's offer pack, the probes) never waited and still do not.
- Reduced motion: the swap waits, then Sparkle and TryOn return false (:1580, :1302).
- The match look: see #1.
- F3 #2 and #3 (FOCUS 3):
- Hat 0.25 s and Outfit 2 x 0.075 + 0.25 = 0.40 s are inside Motion.MaxSeconds 0.5, as WardrobeRules' seconds() rule requires (:183-211).
- AnimationPlayer reads LiftStuds, GapSeconds and Motion generically (:2335-2373), so Quad Out removes the Back dip into the head.
- C153's HeadDoneAt 0.35 and OutfitDoneAt 0.5 keep the old 0.1 s slack. OutfitWindow (0.08, 0.15) still sees torso < arm with the legs held, since the legs start at 0.15.
- The tint: ColorSequence.new(RoomColor) gives "fff6e6,fff6e6", and everyKey upper-cases each key before comparing (WardrobeProbe :2596-2606), so the "Beanie not neutral" check reads it correctly.
- Theme.Wardrobe.Times.SparkleSeconds (2) outlives the new Lifetime maximum of 1.2 s, so no spark is cut off.
- ui/34 is idempotent (it replaces only its own WearSparkle child), guarded, and changes only Lifetime and the Size keypoint.
- F3 #4 and revision 2 (FOCUS 4):
- The Kit<Slot> lookup and the KitFaceDefault break are as described above.
- C153 Stands' heading control requires both the Gambeson and Head_KnightHelm to read frontDot <= 0.5, and its result is ANDed into control.failed. FeelHarness judges `control.failed == true` generically (:306-307), so the server needs no change.
- The error path resets KitFaceDefault (CutsceneProbe :2729).
- Head_KnightHelm is a Cosmetics row (MetaConfig :1560, Rare, Crates WG) with a kit template in ServerStorage.KitArt.Wearables.
- frontDot is set only for a parented stand (ChestCutscene :1821-1831), which is the case at 4.3 and 7.2 s.
- The Crown's marks are unchanged: the rise and rest bounds are Y extents, yaw and itemYaw are relative to Rest and ItemRest, and anchorError turns with the Handle.
- My re-run of the head-stand replay covers 16 kit hats (the scripter's report says 17, but its own table lists 16). Every Handle AttachOffset is rotation-free, and every HeadStand part sits on the Anchor's axis (max off-axis 0.0000).
- The worst protrusion is 0.011 (Acorn Cap, during the rise, at both faces), so face 0 adds none.
- F3 #5 (FOCUS 5):
- My consistency script (review-fix1\audio-consistency.mjs) compared new/ui/audio-kit-wear.json, new/Config.luau and new/AudioAlternates.luau.
- The 12 rows match on Id, Volume, Speed, Group, Space, StopAfter and Loop. The 12 alternate rows match on Short, Seconds and Alts.
- No pick is its own alternate, and all 4 moved ids are in content/assets.json "verified".
- C153 Rows: RoomTone has Loop = true (Config :2427) and is judged on load and Loop only. Its reading is still stored, because rows[key] = out comes before the continue.
- Wear's onset is recorded with onsetJudged false, and its loudness is still judged.
- BAD_ID and its control are unchanged.
- Apply order (FOCUS 6):
- I re-ran replay.mjs: REPLAY OK. All 9 lists and both .whole.json alternates rebuild new/ byte for byte, with --!strict on line 1 and LF only.
- The hard edges hold: Theme before WardrobeStage (which reads WearFeel.Load and Sparkle.RoomColor) and before WardrobeProbe; WardrobeStage before Wardrobe (TryOnPiece) and WardrobeProbe (Debug().load); ChestCutscene before CutsceneProbe (_SetBreak); Config before AudioProbe.
- Every prefix is publish-safe. No step changes a live path (above). The only mixed states are Studio-only probes reading a module not yet applied, and the order prevents those.
- The old ChestCutscene with the new Theme ignores KitHead and KitOutfit.
- #8: there is no camera re-fit on the tap path to delay. render never aims the camera, and onInputBegan ignores processed input, so a card tap never folds the sheet.
- Conventions (FOCUS 7):
- --!strict is line 1 on all 9.
- StyLua 2.5.2 --check is clean and Selene 0.29.0 gives 0/0/0 on all 9 (my runs; a planted control does fire unused_variable).
- No wait/spawn/delay, loadstring or TODO.
- The new tunables are Theme and Config rows. FrontMin, HeadDoneAt and OutfitDoneAt are C153 test values in their test tables.
- Names are descriptive.
- Not confirmed:
- Every runtime reading in the re-check plan (C153 7/7, C133 13/13, C152, C104, C50/C51, C130, C125, Test 7 scene 1), and the strips.
- The scripter's ISSUES #1 (the render-side risk). I agree, and the code makes it likelier than the report says:
  - Rewards.Init spawns ChestCutscene.Preload at join (Rewards :1748). It runs PreloadAsync on itemTemplate(row) for every Cosmetics row (ChestCutscene :1769-1777).
  - For each kit Head, Cape and Outfit row, that is the same Model that Wear.Template returns (kitTemplateOf's equality, :536-537).
  - F3's strips were taken with that preload in place, so a fetch-side cause would need it to be unfinished or evicted.
  - Expected result: the gate waits 1-3 frames, with statuses, fetchAtSwap and (with #4) fetchAtTap all Success.
  - If the strip still blanks, the cause is render-side, and the warm copy (ISSUES #1's next lever, as CutsceneWarm does at ChestCutscene :1778-1794) is the next decision.
  - The gate is still a sound first lever: it costs 1-3 frames on a first tap, holds no thread or connection, and the strip needs it applied.
  - Early in a session, the piece's PreloadAsync can queue behind the join preload and time out at 0.5 s; `timedOut` shows it.
- Also for the strips:
  - the outfit mannequin's rise at face 0 (not modelled);
  - the sparkle hierarchy: a Common's cream burst lives 1-1.6 s, longer than an Epic-and-up box at 0.8-1.2 s (experience-designer's look);
  - the #1 match-look case after the fix: with the match look on, a first try-on of another class's outfit should show the old outfit and gear until the swap, then the new outfit and gear in one frame.

WAITING ON AIDEN:
- None

FIX ORDER: first #1 with #2, #3 and #4 (blocks A-I, one WardrobeStage edit list). Then regenerate the WardrobeStage lists, summary.json and the digest after all 9 steps, and re-run replay, StyLua, Selene and the scratch mirror-gate. #5 waits for the next WardrobeRules touch. The apply order 1-9 and the ui/34 step stay as prepared.

VERDICT: NEEDS FIXES
