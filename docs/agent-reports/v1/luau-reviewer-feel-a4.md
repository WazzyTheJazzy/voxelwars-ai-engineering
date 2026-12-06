=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, R2-S10-FEEL build step A6 (review of A4; offline review of a PREPARED change, nothing applied)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-feel-a4.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (with A2 experience-designer-feel-audio.md and A3 experience-designer-feel-art.md)
Task: review luau-scripter's A4 prep (17 prepared Sources in scratchpad feel-a4/new, edit lists in feel-a4/edits) before the Game Master applies them; live safety first.
Scope: FOCUSED (diffs plus every integration point they touch). Read in full: all 16 diffs (calc/*.diff, 3,176 diff lines), the new FeelHarness (507 lines, to `return FeelHarness`), the scripter report, the architecture (739 lines) and A3's report; A2's report at its issue #1. 41 integration points checked (listed under VERIFIED CORRECT). Out of scope: unchanged bodies of the 16 modules beyond those points, and the two A3 chunks (reviewed at A3).
Completeness: every in-scope hunk read to its end; counts matched. `node calc/replay.mjs` re-run by me: all 17 lists and the 4 .whole.json alternates rebuild new/ byte for byte, hashes equal summary.json "after". orig/ equals src-mirror for all 16. Studio (read-only chunk, Edit): the 16 targets equal summary.json "before" byte for byte and by djb2, 146 scripts, FeelHarness absent, DevPlayLock absent, RevealStands 8/9/3 parts with Anchor PrimaryParts at scale 1, Fx.WearSparkle with one Box emitter (Enabled false, Rate 0).
Play session: none (get_studio_state: Edit only); Edit read only, no require of game modules.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (the scripter's scratch preview of the 17 prepared files, 147 files). I re-ran `foreman.mjs mirror-gate` on a private copy of feel-a4/gate/new, after checking that its 17 files equal new/: PASS, totals clean (remote-audit, exploit-lint, content-lint, schema-guard v3 ac396a5502ad4479, selene, stylua all 0). The real mirror gate runs after apply (A5).

ISSUES: 6 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 4)

#1 [MEDIUM]: The Epic-and-up sparkle box is measured on the try-on's first pose, not on the piece at rest
Location: StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe onCard :1016-1020 and Controllers.WardrobeStage.Apply :1119-1137 (new/ line numbers; mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Wardrobe.luau and WardrobeStage.luau)
Expected: architecture Part 1 / WardrobeStage: the holder is "the worn model's GetBoundingBox × Pad", with sparks born on a box round the item.   Actual: onCard calls `Apply(slot, row.Id, true)`. That runs AnimationPlayer.TryOn, which writes the first pose synchronously: hat +0.15 studs, outfit +0.2, cape rows folded 36° each (180° by Row5). Only then does `Sparkle` read `worn:GetBoundingBox()`. C153 Sparkle builds its bursts with a stage-level `Apply(slot, id)` without motion, so the mark never sees the order a player's tap takes.
Impact: on an Epic+ cape tap (Cape_Phoenix, walkthrough step 7) the sparks can be born on a box round the rolled-up collar instead of the cape, and C153 still passes. How visible this is depends on whether Part.CFrame reflects a Motor6D.Transform written in the same frame; a static read cannot settle that. The fix is a safe reorder either way. It is Studio-only until K3b.
Fix: luau-scripter: add `WardrobeStage.TryOn(slot)`, have `Apply(..., true)` call it (C153 Motion is unchanged), and in onCard do Apply at rest, then Sparkle, then TryOn. All three run in the same handler, before the frame renders, so R10 (no flash at rest) holds. Order: WardrobeStage (step 8) stays before Wardrobe (step 9); that edge becomes hard.
Current code (WardrobeStage, header :18-20):
```lua
	  Apply(slot, id?, motion?)   one slot on the clone; nil or "" is the default look, or nothing. motion (a card's
	                              try-on, R2-S10-FEEL): the piece plays AnimationPlayer.TryOn, except under reduced
	                              motion and for an outfit under the match look, where it appears at rest
```
Replacement code:
```lua
	  Apply(slot, id?, motion?)   one slot on the clone; nil or "" is the default look, or nothing. motion: TryOn(slot)
	                              after it (R2-S10-FEEL)
	  TryOn(slot) -> boolean      R2-S10-FEEL: the piece in slot plays AnimationPlayer.TryOn, except under reduced
	                              motion and for an outfit under the match look, where it stays at rest. A card's tap
	                              calls it after Sparkle, so the sparkle's box is the piece at rest
```
Current code (WardrobeStage :1119-1137):
```lua
function WardrobeStage.Apply(slot: string, id: string?, motion: boolean?)
	local s = session
	if not s then
		return
	end
	s.Dress[slot] = if id then id else ""
	wearSlot(s, slot)
	local clone = s.Clone
	if
		motion == true
		and clone
		and id
		and id ~= ""
		and not reduced()
		and not (slot == "Outfit" and s.MatchLook) -- the class gear sits over it (R2-S10-FEEL decision 11)
	then
		AnimationPlayer.TryOn(clone, slot)
	end
end
```
Replacement code (complete, paste as-is):
```lua
-- R2-S10-FEEL: the worn piece in slot plays its try-on motion on the clone. None under reduced motion, for an empty
-- slot, or for an outfit under the match look (the class gear sits over it, decision 11). True when one started.
function WardrobeStage.TryOn(slot: string): boolean
	local s = session
	local clone = if s then s.Clone else nil
	local id = if s then s.Dress[slot] else nil
	if not s or not clone or not id or id == "" then
		return false
	end
	if reduced() or (slot == "Outfit" and s.MatchLook ~= nil) then
		return false
	end
	return AnimationPlayer.TryOn(clone, slot)
end

function WardrobeStage.Apply(slot: string, id: string?, motion: boolean?)
	local s = session
	if not s then
		return
	end
	s.Dress[slot] = if id then id else ""
	wearSlot(s, slot)
	if motion == true then
		WardrobeStage.TryOn(slot)
	end
end
```
Current code (Wardrobe onCard :1016-1020):
```lua
		addTray(slot, row.Id)
		WardrobeStage.Apply(slot, row.Id, true)
		if KIT_SLOTS[slot] then
			WardrobeStage.Sparkle(slot, row.Rarity)
		end
```
Replacement code:
```lua
		addTray(slot, row.Id)
		-- R2-S10-FEEL: the sparkle's box is the piece at rest; its motion starts after it, still before this frame
		-- renders, so the motion's first pose is what the player sees.
		WardrobeStage.Apply(slot, row.Id)
		if KIT_SLOTS[slot] then
			WardrobeStage.Sparkle(slot, row.Rarity)
		end
		WardrobeStage.TryOn(slot)
```

#2 [MEDIUM]: The carried RoomTone row (Loop = true) is played as a pooled one-shot, so it never loops
Location: Controllers.Wardrobe :1507 `Sfx.Play(SOUNDS.Room)` and :1625 `Sfx.FadeOut({ SOUNDS.Room }, SOUNDS.RoomFadeSeconds)`; the row is at Shared.Config :2418-2426 (new/)
Expected: architecture Assets table, "RoomTone (carried) | loop | Ambience, 2D, Loop"; 2a "the one ambient bed, very low".   Actual: Sfx.Play goes to AudioMix.Play (Sfx.luau:60-66). That path sets `sound.Looped = false` for every row, holds a pooled 2D voice and ignores `Loop`. AudioMix.Preload also skips Loop rows. Loops and beds are meant to use `AudioMix.NewLong`, which sets Looped from the row and never gives its voice to another sound (AudioMix.luau:570-582; AudioMusic and AudioWorld use it). Before A4 the key had no row, so 2a's call never ran. A4 adds the row and exposes the mismatch.
Impact: in the room the crackle bed plays once for 36 s and then stops. Being the oldest pooled 2D voice, it is the first one `takeVoice` steals when the pool fills. C153 Rows cannot catch this: it measures through NewLong (AudioProbe :836) and exempts loops.
Fix: luau-scripter: play the room bed as an AudioMix long (below). The alternative, which is the Game Master's call under decision 12: delete the `audioRows.RoomTone = { ... }` block from Config for now and file the loop path in next_planned. AudioAlternates and C153 Rows then drop the key on their own, because both list only filed rows.
Current code (Wardrobe :53, insert before it):
```lua
local Icon3D = require(script.Parent:WaitForChild("Icon3D"))
```
Replacement code:
```lua
-- R2-S10-FEEL: the room's bed (Sounds.Room) is a Loop row; AudioMix.Play sounds a row once in a pooled voice, so the bed
-- plays as an AudioMix long instead (AudioMusic's way): it loops and keeps its voice.
local AudioMix: any = if Theme.Polish.Enabled
	then require(script.Parent:WaitForChild("AudioMix"))
	else nil
local Icon3D = require(script.Parent:WaitForChild("Icon3D"))
```
Current code (Wardrobe :141, insert after it):
```lua
local flatOverride: boolean? = nil -- _SetFlatCards (Studio): overrides Theme.Wardrobe.Cards.Flat
```
Replacement code:
```lua
local flatOverride: boolean? = nil -- _SetFlatCards (Studio): overrides Theme.Wardrobe.Cards.Flat
local roomBed: Sound? = nil -- R2-S10-FEEL: Sounds.Room's long Sound while the room is open

-- The room's bed on open: a Loop row as an AudioMix long; a one-shot row, or no AudioMix, through Sfx as before.
local function startRoomBed()
	if roomBed then
		return
	end
	local row = if AudioMix then AudioMix.Row(SOUNDS.Room) else nil
	if row and row.Loop == true then
		local bed = AudioMix.NewLong(SOUNDS.Room, AudioMix.VoiceFolder())
		roomBed = bed
		bed:Play()
	else
		Sfx.Play(SOUNDS.Room)
	end
end

-- The bed on close: the long fades over RoomFadeSeconds and is destroyed; a one-shot row fades through Sfx.
local function stopRoomBed()
	local bed = roomBed
	roomBed = nil
	if bed then
		AudioMix.Fade(bed, 0, SOUNDS.RoomFadeSeconds, function()
			bed:Destroy()
		end)
	else
		Sfx.FadeOut({ SOUNDS.Room }, SOUNDS.RoomFadeSeconds)
	end
end
```
Current code (Wardrobe :1507):
```lua
		Sfx.Play(SOUNDS.Room)
```
Replacement code:
```lua
		startRoomBed()
```
Current code (Wardrobe :1625):
```lua
		Sfx.FadeOut({ SOUNDS.Room }, SOUNDS.RoomFadeSeconds)
```
Replacement code:
```lua
		stopRoomBed()
```

#3 [LOW]: ChestCutscene now loads Shared.Wear on every live client
Location: Controllers.ChestCutscene :46 and kitTemplateOf :526-532 (new/)
Expected: the AnimationPlayer precedent (its :148-151 header), under which a live client does not load Wear, and "a live client loads them as before".   Actual: ChestCutscene requires Wear at load, unconditionally. It is inert: Wear's module scope only reads Config, Theme and KitAssets rows, the live server already loads the same module (CosmeticService), and `Wear.Template` returns nil at `Wear.Enabled()` on live. Nothing is visible, and no per-frame or reveal-timing change follows from it.
Impact: none visible; one extra module load per live client, against the house rule.
Fix: luau-scripter (optional, same sitting): delete line 46 `local Wear = require(Shared:WaitForChild("Wear"))` and replace kitTemplateOf.
Current code:
```lua
local function kitTemplateOf(row: any): Model?
	if not Theme.KitArt.WearSlots[row.Slot] then
		return nil
	end
	local kit = Wear.Template(row.Id)
	return if kit and itemTemplate(row) == kit then kit else nil
end
```
Replacement code:
```lua
local function kitTemplateOf(row: any): Model?
	if not Theme.KitArt.WearSlots[row.Slot] or not KitAssets.Enabled() then
		return nil
	end
	-- Shared.Wear is required on first use, with KitAssets on only, so a live client loads what it did before
	-- (AnimationPlayer's rule for the same module).
	local Wear = require(Shared:WaitForChild("Wear")) :: any
	local kit: Model? = Wear.Template(row.Id)
	return if kit and itemTemplate(row) == kit then kit else nil
end
```

#4 [LOW]: C153RowsStart runs runFeelRows unguarded
Location: Controllers.AudioProbe run, `elseif id == "C153RowsStart"` :1860-1863 (new/)
Expected: a reading that fails says why.   Actual: if runFeelRows errors (in measureOne, say), `feelRows` stays `{ done = false }` for good. The walkthrough then polls about 40 s and gets no reason, and `SoundService.AudioProbeFeel` stays behind. MeasureStart has the same shape today. This can only produce a false fail, never a false pass.
Fix: luau-scripter.
Current code:
```lua
	elseif id == "C153RowsStart" then
		feelRows = { done = false }
		task.spawn(runFeelRows)
		out = {}
```
Replacement code:
```lua
	elseif id == "C153RowsStart" then
		feelRows = { done = false }
		task.spawn(function()
			local ran, err = pcall(runFeelRows)
			if not ran then
				local left = SoundService:FindFirstChild("AudioProbeFeel")
				if left then
					left:Destroy()
				end
				feelRows = {
					done = true,
					ok = false,
					why = "C153Rows stopped: " .. tostring(err),
					control = { failed = false },
				}
			end
		end)
		out = {}
```

#5 [LOW]: A C153 reading that stops part way leaves its overrides set
Location: CutsceneProbe run `elseif id == "C153Stands"` :2653; AudioProbe run `elseif id == "C153Flap"` :1869-1870; WardrobeProbe run :3011-3014 (new/)
Expected: decision 15, every override reset after use.   Actual: the resets sit inline after each step. An error in between leaves overrides set in the client VM for the rest of the F1 session: `KitAssets._SetEnabled(false)`, `UIKit._SetReduced(true)`, `ChestCutscene._SetStands(false)`, `AudioMix._Break("FlapEverySprint")`, `WardrobeStage._SetBreak("SparkleAnyRarity")` or the match look. Every later mark would then false-fail. Studio only.
Fix: luau-scripter.
Current code (CutsceneProbe :2653-2654):
```lua
	elseif id == "C153Stands" then
		out = runC153Stands(api)
```
Replacement code:
```lua
	elseif id == "C153Stands" then
		local ran, result = pcall(runC153Stands, api)
		if not ran then
			-- A reading that stopped part way leaves none of its overrides behind.
			pcall(api.Close)
			ChestCutscene._SetStands(nil)
			KitAssets._SetEnabled(nil)
			UIKit._SetReduced(false)
			api.SetProbe(false, nil)
			result = { ok = false, why = "C153Stands stopped: " .. tostring(result), control = { failed = false } }
		end
		out = result
```
Current code (AudioProbe :1869-1870):
```lua
	elseif id == "C153Flap" then
		out = runC153Flap()
```
Replacement code:
```lua
	elseif id == "C153Flap" then
		local ran, result = pcall(runC153Flap)
		if not ran then
			AudioMix._Break("FlapEverySprint", false)
			KitAssets._SetEnabled(nil)
			result = { ok = false, why = "C153Flap stopped: " .. tostring(result), control = { failed = false } }
		end
		out = result
```
Current code (WardrobeProbe :3011-3014):
```lua
	local ok, result = pcall(reading)
	if not ok then
		return encode({ id = name, ok = false, why = tostring(result) })
	end
```
Replacement code:
```lua
	local ok, result = pcall(reading)
	if not ok then
		if string.find(name, "^C153") then
			-- A C153 reading that stopped part way leaves none of its overrides behind.
			pcall(UIKit._SetReduced, false)
			pcall(breakRule, "GenericTryOnSound", false)
			pcall(function()
				local wardrobeStage = stageApi()
				wardrobeStage._SetBreak("SparkleAnyRarity", false)
				wardrobeStage.SetMatchLook(nil)
			end)
		end
		return encode({ id = name, ok = false, why = tostring(result) })
	end
```

#6 [LOW]: C153 Played depends on two carried rows, so "each carried row can be taken out on its own" is not free
Location: WardrobeProbe c153Played :2482-2543 with Sfx.PlayCount (Sfx.luau:62, which counts only rows AudioMix.Has); decision 12 and R3
Expected: a carried row can be dropped without touching a FEEL mark.   Actual: Played's control (TryOn +1), the Title_Rookie fixture (TryOn +1) and the Main fixture (Wear +1) count PlayCount of the carried `TryOn` and `Wear` keys. With either row dropped, those deltas read 0 and Played false-fails.
Impact: none while all 8 carried rows stay (the prepared state).
Fix: Game Master / architect: if F3 drops TryOn or Wear, adjust C153 Played's wants in the same step (no code now).

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82; no purchase code in any diff; PurchaseFinished appears only in server files (PassService, ReceiptService).
- ProcessReceipt count: 1, at ReceiptService:82 (mirror grep; unchanged by A4).
- PolicyService: not applicable, no paid random item or trade path touched (no roll, odds or pool change; the reveal is display of a server roll).
- Free text between players: none; no TextBox, FilterString or text remote in any diff.
- Client-supplied amount/reward/position/outcome: none; no remote, handler or fire added (REMOTES: none). A try-on still sends 0 Locker_Equip; FEEL is client-only display.

VERIFIED CORRECT:
- Security: no remote, handler, DataStore call, loadstring, permission flag or `_G` in any diff. FeelHarness asserts `Config.IsStudio and ServerStorage.VoxelTest` in Init, adds C153 only with Theme.Wardrobe and Theme.KitArt on, and uses the existing HarnessCall/BotHarness.Extend path. Its snapshot/restore uses metaGrant's guarded snapshot (MetaHarness :297-400, which refuses a second snapshot), as WearHarness's t152 does. Every new Studio setter asserts IsStudio (`_SetWearMaterial`, `_SetStands`; the break names ride existing asserted setters).
- Live safety, script by script, with Theme.KitArt / Theme.Wardrobe = IS_STUDIO (Theme.luau:24-28, unchanged; Polish and Voxel3D are on live):
  - Theme: data rows only. WearFeel sits inside Theme.Wardrobe (which exists live with Enabled false), Stands at Effects level, and the KitCape key is read only for a kit item. FaceDegrees is read only by ChestCutscene, and nothing iterates it or Effects. The switch lines are untouched.
  - Config: FEEL rows under `if theme.KitArt.Enabled`, room rows under `if theme.Wardrobe.Enabled`, both false live. AudioMix builds its rows at load (AudioMix.luau:88-103), so live has none of the 12 rows, preloads none and plays none. `FlapRow`/`FlapMinSpeed` are inert data. No existing row or Meta.Audio key shares a new name (Equip is Meta.Audio's, unchanged).
  - MetaConfig: two data rows in the inferred Meta.Wardrobe literal, read only by WardrobeRules and the probe.
  - KitAssets: SAVED_ASSETS is read only inside ValidateRows (:220/:223), which only KitArtHarness calls.
  - WardrobeRules: new functions plus one frozen constant table at load. It is required only by Wardrobe, WardrobeLayout, WardrobeStage, WardrobeProbe and WardrobeHarness, and MetaUI requires Wardrobe only `if Theme.Wardrobe.Enabled` (:67-69). ValidateRows is harness-only.
  - Wear: only slice10Problems gains the Stands check; Validate is harness-only. Module scope is unchanged.
  - AnimationPlayer: the only new load-time reads are `Theme.Wardrobe.WearFeel.Motion` and three name constants. `TryOn` returns false at `not KIT_ON` before touching anything. `applyTryOn` runs only inside `if KIT_ON` (:1724-1726). applyCapeRows and applySpin are reached only through applyWear, also only under KIT_ON, and newWear is reached only through scanWear, again only under KIT_ON. A live rig, voxel hat or voxel cape therefore gets no joint, no Transform, no new per-frame work and no behaviour change, and the `else applyCape` branch is byte-identical. In Studio a TryOnJoint is made only for a preview rig (`rig.Preview`) whose worn piece is a Model with a string KitKey (kit pieces only), and only from WeldConstraints whose Part0 is a rig part and whose Part1 is in that piece. The town and other rigs are never touched.
  - ChestCutscene: live sees `Wear.Template` return nil at `Wear.Enabled()`, so kitTemplateOf is nil before any KitAssets lookup or warn. `ItemFace = rad(faces[slot] or Default)`, the same value the old per-frame expression gave; it is set where s.Item is set, the only place s.Item is assigned (:874). No stand is built, placeStand and updateStand return at once, Preload skips RevealStands at `KitAssets.Enabled()`, and Debug's Stand is nil. No cue, time or camera change. The new module constant TORSO_ABOVE_FEET reads Config.Character.Rig rows that always exist (Config :149-163; 18 x 0.1875 = 3.375).
  - AudioCharacters: per step, live adds three comparisons and a field write. `KitCape(model)` (one FindFirstChild) runs only on a sprint's rising edge, then FlapDue is false at `KitAssets.Enabled()`, and no CapeFlap row exists anyway.
  - AudioAlternates: required only by SoundBoard and AudioProbe (Studio only, per SoundBoard :6); its new Config require adds no cycle.
- Data: no DataStore or schema change (schema-guard v3, hash unchanged); the harness writes only through StatsService._Test and metaGrant, Studio only.
- Memory and lifecycle:
  - TryOnJoint motors are parented under the piece's own parts, so Wear.Remove (every re-wear and every Apply), the clone's Destroy in Leave (:1083) or AnimationPlayer's `Destroying:Once` rig removal (:2024) take them.
  - applyTryOn ends at once when the piece leaves (Parent nil), so closing the room mid-motion neither errors nor leaks.
  - A new try-on lands the previous one at rest first.
  - WearSparkleBox holders go into s.Temp and are destroyed by task.delay(SparkleSeconds) and by Leave; s.Bursts self-prunes.
  - CutsceneStand is inserted in s.Temp at LidOpen, before it is parented, so Stop (:1729) destroys it whether the reveal ends before or after RarityPop.
  - A skip runs lidOpen and rarityPop (placeStand), and updateStand at End poses it with left = 0.
  - The respawn flap state lives per Tracked model, and a new character starts at Sprinting false.
  - No Connect, Heartbeat, RenderStepped or task loop is added in a live-path script.
- Correctness of the folded fixes:
  - A3 #1: faceFor gives KitCape 180 only when the rising item is the kit template. CapeMesh_X resolves to the same Cape_X template through the KitArt family prefix (Theme :726), so a kit cape qualifies, and a voxel cape keeps Cape 0.
  - Hanger placement: `Handle * scaled(C1) * scaled(C0)^-1` inverts Wear's `torso * C0 * C1^-1` (Wear :221-230).
  - Head placement inverts `head * AttachOffset` (else Seats.Head, a Vector3), matching Wear.placement.
  - The outfit pivot is the Handle at the torso.
  - A3 #2: Slide is applied as a world translation in Z from `FxBase` (= Anchor_Chest's position), eased with Rise. The stage is placed by translation only (`PivotTo(CFrame.new(StagePosition))`, :307), so world Z is Vault Z.
  - A3 #3: the base Anchor sits at `torso * (0, -3.375, 0)` before ScaleTo about the torso pivot.
  - Rel and Rest keep the item on the stand: anchorError is 0 at End by construction, and the turn is about the vertical through Rest for stand and item together. Sway eases to 0 by End on stand rows only. Under Still, Rise, Slide and the turn are all 0.
  - A2 #1: runFeelRows parents its Sounds under SoundService, judges IsLoaded and TimeLength rather than the callback, and the BAD_ID control loads in the same parented batch.
- Cross-system:
  - Wear.Worn counts only HatSpin and CapeRow* motors, so TryOnJoints change no Parity at rest. Identity Transform with C0 = I and C1 = part1⁻¹·part0 is exactly the weld pose.
  - The Wear placement offsets match the stand inverses.
  - AudioMix row fields used (Self2D, RollMin/Max, Jitter, StopAfter, Gap) are honoured by AudioMix.Play and ApplyRow, and log entries carry Key, What, At (os.clock) and Source.Name, as runC153Flap reads them.
  - clientEvidence accepts any id whose JSON echoes it (MetaHarness :2926-2937), and all four probes set out.id.
  - Every helper the new probe code calls exists: Rewards._TestApi Preview, SetProbe and Close; ChestCutscene._Seek; Sfx.PlayCount; waitUntil, act, breakRule, owned, cos, openRoom and encode; KIT_STAGE_ITEM; WearHarnessMarks Mark, Safe, InHub, Alive, Live, Grant, Brief and FailList.
  - Each fixture rarity matches MetaConfig: Phoenix Legendary FFB02E, Stargazer Epic C07BFF, Void, PrismHalo and FlameHalo Mythic, Crown Legendary, both outfits Epic, Beanie Common.
  - ValidateRows() works out to 0 problems on the shipped rows (Hat 0.18, Cape 0.49, Outfit 0.45 ≤ 0.5). The Choice control (RowGap 0.2 gives 1.05 s) produces one.
  - C153 marks: each runs its control first, and a mark counts only when it passed and its control failed (FeelHarness tally). The controls are BAD_ID; `_SetWearMaterial({})` plus the slow theme; GenericTryOnSound; SparkleAnyRarity; reduced motion; `_SetStands(false)`; FlapEverySprint.
  - FlatOff and FlatDefault use the room's own `_SetFlatCards` and return Debug().flatCards (Wardrobe :1972).
  - motionDone is bounded by MaxSeconds + 0.1 and placed after TRY_WAIT and before every clone read in C133TryOn, KitOnly and Parity.
- Apply order:
  - Live edges: Theme (1) before AnimationPlayer (7), which reads WearFeel.Motion at load; Config (2) before AudioCharacters (11), which compares FlapMinSpeed on a live sprint. Both are confirmed, and no other live edge exists: ChestCutscene reads Stands only with KitAssets on, and every other new read sits inside a gated function.
  - Studio edges, all satisfied by the order: MetaConfig (3) before WardrobeRules (5); WardrobeRules (5) before WardrobeStage, Wardrobe and WardrobeProbe (SparkleKinds at load); AnimationPlayer (7) before WardrobeStage (8) and WardrobeProbe; Theme (1) before ChestCutscene (10), for its Studio Preload; ChestCutscene (10) before CutsceneProbe (16); AudioCharacters (11) before AudioProbe (17).
  - With fix #1, WardrobeStage (8) before Wardrobe (9) becomes a hard Studio edge, already satisfied.
- Conventions: `--!strict` on line 1 of all 17, LF only, last line `return <Module>`. task.* only. New instances are built and then parented. Tunables are Theme, Config or MetaConfig rows, and probe tolerances are test tables (as in C152). StyLua and Selene are clean on my re-run.
- Performance: the AnimationPlayer per-frame addition in Studio is one nil check per rig, plus at most about 12 motor writes for 0.5 s on the one clone; the rows gain one `Fold[index] or 0` and the spin one CFrame multiply. The room particle total is capped at 24 by summing live bursts; Wear holders peak at 2 (3-4 on low-end). Stands cost one PivotTo per frame while the reveal plays, and verticalExtent runs once, at RarityPop.
- Not confirmed (static read only):
  - Script Analysis (strict) on all 17 (scripter #1). I found no construct that I expect to fail, and every refinement used has a passing precedent in these files.
  - Whether Part.CFrame reflects a same-frame Motor6D.Transform, which decides how visible #1 is. F1 check: tap Cape_Phoenix by a real click and compare `WardrobeStage.Debug().sparkles[1].bounds` with the cape's rest GetBoundingBox after the motion.
  - RoomTone looping past 36 s after #2: open the room for at least 40 s in F1.
  - C153 Stands' cape mark (kit cape is the kit template, backDot > 0).
  - C50 and C51 unchanged.
  - C153 Flap live = 2 with the walkthrough's input. LeftControl is a tap that starts a sprint (Stance.luau:7, :189-194), so the second press in step 4 is a no-op, not a "start inside the Gap": expect `gapped` 0 and `live` 2, which is correct.
  - Test 7 memory.
  - The preflight switch-off boot readings.

WAITING ON AIDEN:
- None (no upload, spend, price, questionnaire or schema change; the F1/F2/F3 asks are already filed by the architecture).

FIX ORDER: #1 and #2 in one sitting (both touch Wardrobe; #1 also touches WardrobeStage). Then the optional LOWs #3-#5 (#6 is a note). Then luau-scripter regenerates the edit lists, the .whole.json alternates, summary.json hashes, the replay and the gate preview, and this review re-runs FOCUSED on the WardrobeStage, Wardrobe, ChestCutscene and probe deltas.

VERDICT: NEEDS FIXES
