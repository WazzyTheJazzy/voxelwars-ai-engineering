=== REVIEW REPORT ===
Cycle: Release 2 "Wardrobe", Slice 10, spec step A5 (code review), scope "rigs"
Studio: not contacted (mirror review). The task states the mirror at 154cc85e equals Studio by hash; the A4-2 report gives studio bdf0a278-d263-42d3-86b0-806352972559, place "VoxelWars", placeId 102398406188704
Report path: none given; the report comes back through StructuredOutput. This was a read-only run and no file was written, as the workflow asked.
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 10, 11, 12, 20, 21; Script Modifications :369-399; Config :495-514; Checks :557-564; Existing System Interactions :599-616)
Task: review the A4-2 changes to Controllers.AnimationPlayer (cape row hinges, hat spin, Mythic loops, phone outfit cull, DebugWear, the Studio overrides) and Controllers.CharacterSkin (KitHidesHair), and judge the stage's 12 deviations
Scope: MEDIUM. 2 scripts:
- CharacterSkin read in full (373 lines).
- AnimationPlayer: every changed region read (git diff 69653079..154cc85e: +592 / -5, of which only one existing line changed), plus the call paths they sit in: module scope 1-160, the Rig type 196-275, isLocalRig and chooseIdle 650-760, the kit wear section, scan, applyCape and the step section 880-1590, newRig, track and untrack 1591-1800, step and the API 1800-1960, and DebugWear through EOF 2100-2205.
- 17 integration points checked.
- Out of scope: the other A4 stages (Wear, WardrobeStage, WardrobeProbe, UIKit and the rest). They were read only where a rig path depends on them.
Completeness: GAP: AnimationPlayer lines 276-649, 761-879 and 1961-2099 were not read line by line. They are unchanged since 69653079 (the diff has only additions there) and no new code calls into them except the functions listed above. CharacterSkin was read to line 373 and AnimationPlayer to line 2205 (`return AnimationPlayer`); both counts match wc -l.
Play session: not checked (no Studio call); read-only, mirror only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (task: mirror-gate clean, 0 findings: remote-audit, exploit-lint, content-lint, schema-guard v3 hash ac396a5502ad4479 unchanged, selene, stylua)

DEVIATIONS (luau-scripter-s10-a4-2.md, 12 listed):
- D1 CharacterSkin reads KitHidesHair only while Theme.KitArt.Enabled: ACCEPTED.
  - The publish-safety rule requires it.
  - With the switch on it equals the spec line :370; with it off, a worn hat returns true exactly as before.
- D2 exact closed-form substep: ACCEPTED.
  - Verified analytically: x(h) = e^(-sigma h)(x0 cos + (v0 + sigma x0)/wd sin); v(h) = e^(-sigma h)(v0 cos - (sigma v0 + w^2 x0)/wd sin).
  - Re-simulated at 144/60/30/20 fps: zeta 0.5912, damped 2.000 Hz; 0->20 peaks 22.0 and settles 20.00; 20->60 peaks 64.0; 60->0 bottoms -6.0 (-5.8 at 30 fps).
  - With an exact solver the 1/60 substeps change nothing (harmless, at most 30 iterations at dt 0.5).
  - MaxHz is read by Wear.Validate, which also refuses PeakSeconds <= 0 and Overshoot outside (0, 1) (Wear.luau:603-618), as the Config table says.
- D3 UIKit and RewardFx required only inside `if KIT_ON`: ACCEPTED. The live load order is unchanged.
  - Checked for cycles: UIKit requires IconRects, Theme and UI; RewardFx requires Theme, Sfx and UIKit; Sfx requires Config, Theme and (with Polish) AudioMix; AudioMix requires Config only. None reaches AnimationPlayer.
- D4 cull and live flags at scan rate: ACCEPTED.
  - step never updates a non-local rig that is off screen or beyond ReducedRateDistance (120 = KitCape.RangeStuds), so a per-frame judgement could not act on one anyway.
  - The device answers are cached once per ScanSeconds.
- D5 Mythic rest also when off screen or Paused: ACCEPTED. An unstepped or paused rig (Icon3D's budget) shows the approved art instead of freezing mid-pulse.
- D6 a preview outside the Workspace counts as near and on screen: ACCEPTED.
  - C152 Hinge relies on it (WardrobeProbe capeRig is unparented, :1634-1643).
  - Spec :605 ("loops do not run on cutscene or card clones") is about item clones: rising templates and Icon3D item cards. Those are not AnimationPlayer rigs and stay still.
  - Character clones, like the dressing-room clone (:397), do run, which exposes issue #1.
- D7 rest look = captured template Transparency and Size: ACCEPTED as intent. The capture source is wrong for character clones (issue #1).
- D8 extra DebugWear fields, and nil before the first scan: ACCEPTED.
- D9 _SetCapeIdle(true) forces the sway everywhere; _SetMythicRange asserts studs >= 0 and forces a rescan: ACCEPTED (decision 21 pattern). See LOW #2 for range 0 on a distance-0 preview.
- D10 one hinged row gets weight 1: ACCEPTED. Validate allows only 0 or 5 rows.
- D11 outfit parts that stream in while culled stay drawn: ACCEPTED as LOW cosmetic (a phone beyond 90 studs; the model is normally replicated whole).
- D12 guarded execute_luau Source write: ACCEPTED. Process only, guarded by the base hash and the result hash; the mirror equals Studio.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: Mythic rest look is captured from the worn part, so a character clone made mid-pulse keeps a pulsed base
Location: StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer:126-143 and :1026-1056   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau:1028)
Expected: decision 11 and :399 say the rest look is "Transparency 0, template Size", and the Flame Halo pulses at "template Size x lerp(ScaleMin, ScaleMax, b)".
Actual:
- addLoop records `found.Size` and `found.Transparency` from the live part.
- applyLoops writes the local character's Shell_Glow, RowN_Glow Size and Transparency every frame. These are ordinary serialized properties, and the local rig is almost always live (on screen, within 60 studs).
- RigPreview.Clone() therefore copies them mid-pulse: cloneCharacter at RigPreview.luau:93-103 keeps the worn Cosmetic_Head and Cosmetic_Cape. It is used by ChestCutscene.luau:1228/1269 and by RigPreview.ShowCharacter (the Locker "Seen by others" view).
- Each such clone becomes a preview rig, and its addLoop takes the pulsed values as the base.
- The WardrobeStage clone is not affected: it removes and re-wears Head, Cape and Outfit, WardrobeStage.luau:998-1010.
Impact (Studio only while KitArt is off live):
- In the chest cutscene and the Locker view, a Flame Halo wearer's halo pulses around a base 0.92-1.08x of the art. That gives 0.85-1.17x overall, and the error compounds if a clone is cloned.
- Every Mythic clone's rest look (off range, Paused, low-end) is a dimmed frame (Transparency up to 0.3 Flame Halo, 0.5 Starfall/Void) instead of the approved art.
- The W stills and Test 7 scene 3 (cutscene) could show it.
Verification: in a play session wearing Head_FlameHalo, open a chest and compare the cutscene rig's Shell_Glow Size, measured at b = 0.5 of the loop, against `Wear.Template("Head_FlameHalo").Shell_Glow.Size`. Today they differ by the local pulse at clone time; after the fix the captured base equals the template exactly.
Fix: luau-scripter. Take each loop part's rest Size and Transparency from its template part through Shared.Wear.Template (required only inside `if KIT_ON`), falling back to the worn part when the template has no such part.
Current code (module scope):
```lua
local isLowEnd: () -> boolean = function()
	return false
end
if KIT_ON then
	for index = 1, KIT_PARTS.RowCount do
		ROW_NAMES[index] = KIT_PARTS.RowPrefix .. index
		HINGE_NAMES[index] = KIT_JOINTS.HingePrefix .. index
	end
	local logOvershoot = math.log(KIT_CAPE.Overshoot)
	HEM_ZETA = -logOvershoot / math.sqrt(math.pi ^ 2 + logOvershoot ^ 2)
	HEM_DAMPED = math.pi / KIT_CAPE.PeakSeconds
	HEM_OMEGA = HEM_DAMPED / math.sqrt(1 - HEM_ZETA ^ 2)
	isPhone = require(script.Parent:WaitForChild("UIKit")).IsPhone
	isLowEnd = require(script.Parent:WaitForChild("RewardFx")).IsLowEnd
end
```
Replacement code (paste as-is):
```lua
local isLowEnd: () -> boolean = function()
	return false
end
-- A Mythic loop part's rest look comes from its template (Shared.Wear.Template), never from the worn part itself: a
-- clone of the local character (RigPreview.Clone: ChestCutscene, the Locker view) copies Size and Transparency
-- mid-pulse. Shared.Wear requires Config, KitAssets and Theme only; with the switch off it is not required here.
local templateOf: (id: string) -> Model? = function(_id: string): Model?
	return nil
end
if KIT_ON then
	for index = 1, KIT_PARTS.RowCount do
		ROW_NAMES[index] = KIT_PARTS.RowPrefix .. index
		HINGE_NAMES[index] = KIT_JOINTS.HingePrefix .. index
	end
	local logOvershoot = math.log(KIT_CAPE.Overshoot)
	HEM_ZETA = -logOvershoot / math.sqrt(math.pi ^ 2 + logOvershoot ^ 2)
	HEM_DAMPED = math.pi / KIT_CAPE.PeakSeconds
	HEM_OMEGA = HEM_DAMPED / math.sqrt(1 - HEM_ZETA ^ 2)
	isPhone = require(script.Parent:WaitForChild("UIKit")).IsPhone
	isLowEnd = require(script.Parent:WaitForChild("RewardFx")).IsLowEnd
	templateOf = require(Shared:WaitForChild("Wear")).Template
end
```
Current code (addLoop):
```lua
-- Decision 11: a worn Model's Anim.KitMythic.Loops row by its KitKey, its parts by name with their rest look. A
-- listed part the template lacks is skipped; the n-th listed part runs (n - 1) * PhaseStep of a loop behind.
local function addLoop(wear: WearState, model: Model?)
	local key = if model then model:GetAttribute(KIT_ATTRIBUTES.Key) else nil
	local row: Config.KitMythicLoop? = if type(key) == "string" then KIT_MYTHIC.Loops[key] else nil
	if not model or not row or not (row.Seconds > 0) then
		return
	end
	local parts: { LoopPart } = {}
	for index, partName in row.Parts do
		local found = model:FindFirstChild(partName)
		if found and found:IsA("BasePart") then
			table.insert(parts, {
				Part = found,
				Size = found.Size,
				Transparency = found.Transparency,
				Phase = (index - 1) * row.PhaseStep,
			})
		end
	end
```
Replacement code (the whole function, paste as-is):
```lua
-- Decision 11: a worn Model's Anim.KitMythic.Loops row by its KitKey, its parts by name. Each part's rest look is its
-- template part's Size and Transparency (the worn part's own only when the template lacks it), so a clone made
-- mid-pulse rests and scales from the approved art. A listed part the model lacks is skipped; the n-th listed part
-- runs (n - 1) * PhaseStep of a loop behind.
local function addLoop(wear: WearState, model: Model?)
	local key = if model then model:GetAttribute(KIT_ATTRIBUTES.Key) else nil
	local row: Config.KitMythicLoop? = if type(key) == "string" then KIT_MYTHIC.Loops[key] else nil
	if not model or not row or not (row.Seconds > 0) then
		return
	end
	local template = templateOf(key :: string)
	local parts: { LoopPart } = {}
	for index, partName in row.Parts do
		local found = model:FindFirstChild(partName)
		if found and found:IsA("BasePart") then
			local source = if template then template:FindFirstChild(partName) else nil
			local rest: BasePart = if source and source:IsA("BasePart") then source else found
			table.insert(parts, {
				Part = found,
				Size = rest.Size,
				Transparency = rest.Transparency,
				Phase = (index - 1) * row.PhaseStep,
			})
		end
	end
	local scaleMin = row.ScaleMin or 1
	local scaleMax = row.ScaleMax or 1
	table.insert(wear.Loops, {
		Model = model,
		Row = row,
		Parts = parts,
		Scaled = scaleMin ~= 1 or scaleMax ~= 1,
		ScaleMin = scaleMin,
		ScaleMax = scaleMax,
	})
end
```

#2 [LOW]: _SetMythicRange(0) does not rest a preview rig outside the Workspace
Location: StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer:1182-1183   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau:1183)
Expected: the API doc (:2152) and decision 21's control say "0 rests every one" (spin 0, every span 0).   Actual: wearView returns distance 0 for a rig outside the Workspace (D6), and `0 <= 0` is true. An unparented or ViewportFrame preview wearing a Mythic keeps spinning and pulsing under the control.
Impact: Studio-only control contract. C152 Mythic uses Workspace WearProbe rigs (WardrobeProbe.luau:1990-2030), so it is not affected today. A later control run on a preview rig would fail.
Fix: luau-scripter. Treat a range of 0 as "rest everything".
Current code:
```lua
	local range = mythicRangeOverride or KIT_MYTHIC.RangeStuds
	local live = shown and distance <= range and not (KIT_MYTHIC.PauseLowEnd and wearLowEnd)
```
Replacement code (paste as-is):
```lua
	local range = mythicRangeOverride or KIT_MYTHIC.RangeStuds
	-- A range of 0 rests every moving part, a preview outside the Workspace (distance 0) included.
	local live = shown
		and range > 0
		and distance <= range
		and not (KIT_MYTHIC.PauseLowEnd and wearLowEnd)
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82. PurchaseFinished appears only in the server's PassService and ReceiptService. This scope adds no purchase path.
- ProcessReceipt count: 1, at ReceiptService.luau:82 (untouched).
- PolicyService: not applicable. No paid random item or trading in this scope; the new Slice 10 rows are fixed items with Crates NONE.
- Free text between players: none. No TextBox, chat or name input in either script.
- Client-supplied amount/reward/position/outcome: none. No remote was added or touched. Every new effect is a client-local display write (Motor6D.Transform, Transparency, Size, LocalTransparencyModifier) on replicated models the server owns.

VERIFIED CORRECT:
Security:
- No remote added, removed or changed; the Locker_Equip handler is untouched.
- Nothing new is sent to the server, and the client writes only local display properties.
- StatsService has no diff in 69653079..154cc85e (40407 bytes), so schema v3 is untouched.
Publish safety:
- The Theme switch lines `KIT_ART_ENABLED = IS_STUDIO` (Theme:25) and `WARDROBE_ENABLED = IS_STUDIO` (Theme:28) are unchanged (no diff).
- KIT_ON = Theme.KitArt.Enabled.
- Live module scope only reads rows that exist unconditionally, so nothing indexes nil:
  - Config.Anim.KitCape/KitMythic/KitOutfit (Config:422-465)
  - Config.Stance.SprintMult (Config:589, a plain row, so HEM_RUN_SPEED cannot error)
  - Config.Character.WalkSpeed
  - Theme.KitArt.Parts/Joints/Attributes (Theme:752-783)
  - Theme.Wardrobe.Wear.CapeName/OutfitName (Theme:1420-1422, inside Wardrobe :800)
  - Meta.Character.HatName (MetaConfig:407)
- Live takes today's branches:
  - scan skips scanWear (`if KIT_ON`).
  - updateRig calls applyCape unchanged (its body is byte-identical, :1228-1243).
  - untrack's `if rig.Wear` sees nil.
  - No new require runs live: UIKit and RewardFx sit inside `if KIT_ON`, and ClientMain's order (:16 Theme ... :27 CharacterSkin, :28 AnimationPlayer) is unchanged.
- CharacterSkin's new `require(Theme)` is a cache hit: ClientMain:16 and Config:1198 load Theme first. With KIT_HIDES_HAIR nil, hidesHair returns true for any worn hat, as before.
Cape (decision 10):
- buildRows collects CapeRow1..RowCount from RowN (the motor sits on Part1, Wear.motorAt :151-159) and stops at the first missing motor or non-Vector3 KitHinge, as Wear.hingeRows does.
- d_n = -KitHinge.Y; mid and L follow the spec :380-383. Re-computed for Starfall: w = 0.0251 0.1457 0.3299 0.5651 0.8449, and Steps = w_n - w_(n-1).
- Row Transform = CFrame.Angles(-rad(hem*step), 0, 0). It uses the same sign as the rigid cape, because the row joint frames share the CapeJoint seat orientation (seat = handle*CapeJointC1).
- CapeJoint.Transform = IDENTITY only inside applyCapeRows (rows > 0); a cape without rows takes applyCape unchanged.
- hemDeg is linear and clamped at 0 / 16 / 20.8.
- The idle term needs `player:GetAttribute("Mode") == nil` (the chooseIdle rule, :727) or the override, scaled by max(0, 1 - speed/WalkSpeed), with t from the first scan.
- PreviewCapeDeg is added on previews.
- The spring is reset when the cape changes.
- Low end: LowEndRate credit, with the skipped dt carried (capped at MaxStepSeconds).
- Holds while not CapeLive.
Hat spin:
- HatSpin found on the Spin part.
- Requires a Vector3 axis with Magnitude > 0 and seconds > 0; the axis is normalised.
- Transform = fromAxisAngle(axis, 2pi((t mod s)/s)). The joint frame is anchor*offset*pivot, the seat orientation, so the axis is in the seat frame.
- Identity on rebuild and on rest.
Loops:
- b = 1/2 - 1/2 cos(2pi(t/S - (n-1)PhaseStep)). Starfall's Row5 lags by 0.8 cycles = 0.96 s.
- Transparency = Dim*(1-b): spans 0.3 (Flame Halo) and 0.5 (Void, Starfall).
- Size = base * lerp(0.92, 1.08, b) only when Scaled.
- Rest look restored on rebuild (restLoops before table.clear), when MythicLive falls, and on untrack.
- MythicLive = on screen, not Paused, within override or 60, and not PauseLowEnd on a low-end device.
- ReducedRateDistance 120 >= 60, so every live rig is stepped.
Cull:
- Phone only, `distance > 90` from the camera.
- outfit = nil for rig.Preview or isLocalRig, so the local rig and its previews are always unculled.
- GetDescendants only when the state flips; uncull on untrack.
- No other code writes LocalTransparencyModifier on character parts. InteriorFade is map only; ViewModel and BowRig touch their own parts.
- No other code writes Transparency on worn kit parts.
Memory and lifecycle:
- No connection, motor or instance is created.
- WearState lives on the rig and is dropped by `rigs[model] = nil`.
- Tagged rigs are untracked through GetInstanceRemovedSignal and previews through Destroying:Once, both after restWear.
- Respawn makes a new rig with newWear.
- Writes to a destroyed model's parts are harmless.
Per-frame cost (checked for 8+ rigs):
- Per hinged rig per frame: one GetAttribute, at most 6 Transform writes, and one exp/cos/sin.
- Per Mythic part: one Transparency write (plus Size for the Flame Halo).
- No table is allocated per frame.
- At scan rate: about 10 FindFirstChild calls and one WorldToViewportPoint per rig every 0.25 s, plus one shared device check.
- No yield anywhere in step.
Studio overrides:
- _SetCapeIdle and _SetMythicRange `assert(Config.IsStudio)` (Config:82 = IS_STUDIO) and reset with nil.
- _SetMythicRange asserts studs >= 0; NaN fails.
CharacterSkin:
- KIT_HIDES_HAIR is set only while Theme.KitArt.Enabled.
- `KIT_HIDES_HAIR == nil or hat:GetAttribute(...) ~= false`, so voxel hats (no attribute) still hide hair.
- Re-read on ChildAdded/ChildRemoved of HatName (:285-291, unchanged) through the deferred repaint.
- The attribute is a template attribute carried by Wear's clone, so it is present when the hat arrives.
Cross-system:
- Joint names CapeRowN and HatSpin match Theme.KitArt.Joints and Wear (:176, :338), and Validate refuses a clash with CapeJoint (:576-582).
- KitHinge, KitSpinAxis, KitSpinSeconds and KitKey come from Theme.KitArt.Attributes.
- Loops are keyed by the KitKey that Wear.Template checks (:267).
- UIKit.IsPhone and RewardFx.IsLowEnd are no-yield functions; IsLowEnd uses pcall.
- WardrobeProbe C152 rigs match the paths: an unparented preview for Hinge, Workspace WearProbe rigs for Mythic.
Conventions:
- --!strict is line 1 in both files.
- No wait, spawn or delay was added; no deprecated API.
- Every tunable is a Config.Anim or Theme.KitArt row.
- The named constants SPRING_MAX_STEP (spec :388) and HUB_MODE_ATTRIBUTE (the existing chooseIdle literal) are accepted.
- Strict refinements read clean by inspection: `(hinge :: Vector3)`, `Config.KitMythicLoop` as a type, `x == nil or` refinements.
Not confirmed (a static read cannot see these):
- Runtime of the hinge, spin, loops, idle sway and cull on stand-ins v2: C152 Hinge, Mythic, Hair and Cull in phase (b).
- Luau strict type check: no analyzer ran. Run Studio Script Analysis on both files.
- Size writes on WeldConstraint-joined Massless glow parts keep the part centre (R19): C152 Mythic size ratio and the W8 stills.
- Respawn transient: if the client tracks a new character before Player.Character points to it, one scan (<= 0.25 s) on a phone with the camera more than 90 studs away could cull the local outfit until the next scan unculls it. Check with UIKit._SetPhone(true), dying far from the spawn, and reading DebugWear(player.Character).cull in the first second.
- A glow part replaced under the same name (a stream-out/in) is not re-collected, because loopsStale counts parts.
- Frame cost with 8+ worn rigs: playtester Test 7.

WAITING ON AIDEN:
- None

FIX ORDER: #1, then #2 (independent; both in AnimationPlayer, so one guarded write)

VERDICT: NEEDS FIXES

---
GAME MASTER: ADVERSARIAL VERIFICATION (workflow wf_dd0414cf-b1f, 2 luau-reviewer skeptics per MEDIUM+ finding)

#1 [MEDIUM] Mythic rest look is captured from the worn part, so a character clone made mid-pulse keeps a pulsed base: CONFIRMED
- skeptic 1: refuted=false severityIfReal=MEDIUM replacementOk=true
  The defect is real. I checked it against the mirror at 154cc85e.
  
  1. In AnimationPlayer.luau, addLoop (:1028-1056) stores `Size = found.Size` and `Transparency = found.Transparency` from the worn part itself. It does not read the template.
  2. restLoops (:1015-1024) writes those stored values back as the rest look.
  3. The local rig is updated on every step (step :1818-1821, which calls updateRig, which calls applyWear at :1582-1583). While it is live, applyLoops (:1339-1353) rewrites Shell_Glow Size and Transparency every frame, and RowN_Glow Transparency too.
  4. RigPreview.Clone() with no look calls cloneCharacter() (RigPreview.luau:93-103), which runs character:Clone() and copies those client-side property values. After that, prepare() and CharacterSkin.Apply re-wear nothing: CharacterSkin only reapplies skin, hair and face.
  5. ChestCutscene.begin (:1228) clones in the hub (Mode nil) while the player's own camera frames the character, so the source rig is live and mid-pulse. AttachPreview (:1269) then tracks the clone as a preview rig, and its first scanWear calls addLoop, which takes the pulsed values as its base. RigPreview.ShowCharacter (the Locker view, :251-265) does the same.
  6. With ScaleMin 0.92 and ScaleMax 1.08 (Config Anim.KitMythic.Loops.Head_FlameHalo), the clone's halo pulses at about 0.85 to 1.17 times the template size. While a rig is live, applyLoops writes Transparency absolutely (DimTransparency * (1 - b)), so live transparency stays right. But every rest look on the clone is a captured frame: it can be up to 0.3 Transparency for the Flame Halo and 0.5 for Starfall and Void, with a pulsed Size. The rest look shows whenever the clone is paused, off screen, out of range or on a low-end device. ChestCutscene._PauseRig, the Studio still-capture hook at :1554-1559, pauses the clone, so a W still taken that way shows exactly this rest look.
  7. The WardrobeStage clone is not affected. WardrobeStage.luau:1005-1011 runs AttachPreview and then wearSlot for every Dress slot. Each wearSlot does Wear.Remove and then Wear.Attach, a fresh template clone, before the first scan.
  
  The rest look breaks the spec:
  - Spec :136 (decision 11) and :399 call for the rest look to be "the approved art", that is "Transparency 0, template Size".
  - Spec :139 says the pulse is "template Size x lerp".
  
  Stage report a4-2 deviation 7 claims the code restores the "captured template Transparency and Size". That is inaccurate: the values are captured from the worn part. They equal the template only when the part was attached fresh and has not pulsed yet, which is false for a clone of a live character.
  
  Severity MEDIUM is right. The bug is Studio-only (behind Theme.KitArt), visual, and contradicts a spec decision. It would ship as is when the switch turns on, and it can taint the W stills and Test 7 scene 3. It is not HIGH, because no feature chain breaks and there is no leak or exploit.
  replacement note: The replacement is correct and keeps live behaviour unchanged.
  
  - **Gated:** `templateOf` defaults to a nil-returning stub and is reassigned to `require(Shared:WaitForChild("Wear")).Template` only inside `if KIT_ON`. A live client loads the same modules in the same order.
  - **No require cycle:** Wear.luau:38-40 requires only Config, KitAssets and Theme, and KitAssets requires only Theme.
  - **No yield:** Wear.Template (:255-271) and KitAssets.Model (:106-119) use FindFirstChild only. Both run only inside buildLoops, never per frame.
  - **Lookup key:** Wear.Template requires the template's KitKey to equal the id. The worn model's KitKey is that same Cosmetics id, so the lookup matches.
  - **Template values match the worn part:** Wear.Attach's prepare() never touches Size or Transparency, and no rig is ever scaled. The only ScaleTo calls are ChestCutscene:456 on the reveal item and ArenaHarness:504 on decor, neither a rig. So template values equal what a fresh worn part carries.
  - **Fallback:** when there is no template (a stand-in, or KitAssets._SetEnabled(false)), the code falls back to the worn part, which is today's behaviour.
  - **Lookup side effects are harmless:** Template is called only for keys that have a KitMythic.Loops row (Head_FlameHalo, Cape_Starfall, Cape_Void). The KitAssets `lookups` counter it bumps has no reader. The warned list is only probed for Head_Beanie (WardrobeProbe:911) and on the server (KitArtHarness:942).
  - **Strict typing:** the `key :: string` cast is on an `any` value, `templateOf` has a matching `(string) -> Model?` type, and the IsA refinements inside the if-expressions are valid.
  
  One optional hardening the replacement does not cover. restLoops runs only on a live-to-rest transition (scanWear :1182-1185), and newWear starts with MythicLive false. So a clone whose first scan finds it not live (paused, off screen, out of range, or a PauseLowEnd flag that flipped) keeps the copied mid-pulse frame until it first goes live. To close this, add `restLoops(wear)` as the last line of buildLoops, after the two addLoop calls, so new parts start at the template look. scan runs before updateRig in the same step (:1814-1821), so a live rig's pulse overwrites it in the same frame and nothing flickers.
- skeptic 2: refuted=false severityIfReal=MEDIUM replacementOk=true
  I could not refute it. I checked each link in the chain against the mirror at 154cc85e.
  
  1. **The rest look is copied from the worn part.** addLoop (AnimationPlayer.luau:1028-1056) records `Size = found.Size` and `Transparency = found.Transparency` from the worn part itself. restLoops (:1015-1024) restores those recorded values, and applyLoops (:1339-1353) scales Size from `entry.Size`.
  2. **The local rig's glow is mid-pulse almost all the time.** The local rig updates every step. In the hub (Mode nil) its camera is near and on screen, so MythicLive is true and applyLoops writes Shell_Glow's Size and Transparency every frame. These are client-local writes on the real character.
  3. **Clones copy those mid-pulse values.** `cloneCharacter()` (RigPreview.luau:93-103) is a plain `character:Clone()`, so it copies the current client values. Three callers use it:
     - `ChestCutscene.begin` (:1228, then AttachPreview at :1269, with a Mode == nil guard, so always in the hub).
     - `RigPreview.ShowCharacter` (MetaUI:946).
     - `Icon3D.MountRig` (:630) for a slot look.
     - Neither `prepare()` nor `CharacterSkin.Apply` re-wears the hat or cape. CharacterSkin only touches faces and hair.
  4. **Each clone starts from that frame.** The clone's first scanWear calls addLoop, which records the mid-pulse frame as its base.
  5. **Only the WardrobeStage clone escapes.** It runs `Wear.Remove` on all three slots and then wearSlot (WardrobeStage.luau:991-1010), so it starts from fresh template clones. That matches the finding's exception.
  
  **The numbers check out.** The base is 0.92 to 1.08x, so the overall size runs from 0.846 to 1.166x. The rest dims reach DimTransparency, 0.3 for the halo and 0.5 for the capes. The Transparency is only wrong at rest, because applyLoops writes `DimTransparency * (1 - b)` regardless of the base. The size base is wrong all the time on a scaled row, which is only the Flame Halo.
  
  **The rest-look case is reachable.** `ChestCutscene._PauseRig` (:1555-1560), which is the W-still capture tool, sets `rig.Paused`. scanWear then calls `restLoops`, which writes back the copied frame instead of the approved art.
  
  **The probe does not catch it.** DebugWear's sizeRatio (:2124-2132) divides by `entry.Size`, so a clone still reports 0.92 to 1.08.
  
  **The spec breach is real.** Spec :399 sets the rest look to "Transparency 0, template Size", and :139 sets "Size = template Size x lerp". Stage deviation 7 in luau-scripter-s10-a4-2.md:110 assumes the captured value is the template's. That holds for a freshly worn model, but not for a clone of a pulsing character. So that deviation should not be accepted as written.
  
  **Live behaviour is not affected.** KIT_ON is false live, so scanWear never runs.
  
  **MEDIUM is the right severity.** The feature works but is wrong against the approved art in Studio, and it can spoil the art-approval stills. It is not cosmetic in the LOW sense, and it does not reach live.
  replacement note: The replacement is correct and safe:
  - **Gating:** `templateOf` is a stub unless KIT_ON, and Shared.Wear is required only inside the `if KIT_ON` block. A live client loads the same modules in the same order.
  - **No cycle:** Wear requires only Config, KitAssets and Theme (Wear.luau:38-40), and KitAssets requires only Theme (:31).
  - **No yield:** Wear.Template (:255-271) calls KitAssets.Model, which uses FindFirstChild only. It runs only from buildLoops, on a wear change or a late part, so it is not per frame.
  - **Template values are the right rest look:** Wear.Attach is `template:Clone()` with no resize or reparent (:315-379), so the template's direct child Size and Transparency equal a freshly worn part's. No client code ScaleTo's a worn rig; the only client ScaleTo is ChestCutscene's item reveal at :456, and the server one is a harness decor model.
  - **Same name lookup:** the worn hierarchy matches the template's, so `template:FindFirstChild(partName)` finds what addLoop finds.
  - **Strict typing:** `key :: string` is safe because `row` is non-nil only when `type(key) == "string"`. The `if source and source:IsA("BasePart") then source else found` refinement is the same pattern as :978.
  - **Fallbacks:** with no template, or with KitAssets disabled by override, it falls back to today's behaviour.
  - **Completeness:** the module-scope block from 129 to 143 is replaced in full, and isPhone at 126-128 stays.
  
  One small gap remains. buildLoops records the rest look but does not apply it. A clone that is not live at its first scan keeps the copied mid-pulse frame until it first goes live; this happens when the cutscene stage is beyond 60 studs or off screen before the camera cut. After that it pulses and rests correctly.
  
  To close it, add `restLoops(wear)` as the last line of buildLoops, after the two addLoop calls. This is safe because step() scans each rig at :1815 before updateRig and applyWear (:1583) run in the same step, so a live rig is re-pulsed before it renders. For the local rig the values are already rested, so nothing visibly changes.

DEVIATIONS JUDGED:
- D1 CharacterSkin reads KitHidesHair only while Theme.KitArt.Enabled: ACCEPTED. The publish-safety rule requires it; behaviour equals spec :370 with the switch on and today's with it off.
- D2 exact closed-form hem substep: ACCEPTED. The closed form was re-derived and simulated (zeta 0.5912, 2.0 Hz, 0->20 peak 22, 20->60 peak 64, 60->0 bottom -6.0). Substeps are redundant with an exact solver but harmless. Wear.Validate guards PeakSeconds, Overshoot and MaxHz.
- D3 UIKit and RewardFx required only inside if KIT_ON: ACCEPTED. The live load order is unchanged and no require cycle exists (UIKit, RewardFx, Sfx, AudioMix, UI and IconRects never reach AnimationPlayer).
- D4 cull and live flags judged at scan rate with cached device answers: ACCEPTED. step never updates non-local rigs off screen or beyond 120 studs, so a per-frame check could not act.
- D5 Mythic parts rest when off screen or Paused as well: ACCEPTED. Unstepped and paused rigs show the approved art instead of freezing mid-pulse.
- D6 a preview outside the Workspace counts as near and on screen: ACCEPTED. C152 Hinge relies on it; spec :605 refers to item clones, which are not rigs. It exposes finding #1 for character clones.
- D7 rest look restores the captured Transparency and Size: ACCEPTED as intent. The capture source is wrong for character clones (finding #1).
- D8 extra DebugWear fields, nil before the first scan: ACCEPTED.
- D9 _SetCapeIdle(true) forces the sway; _SetMythicRange asserts studs >= 0 and forces a rescan: ACCEPTED (decision 21 pattern). Range 0 on a distance-0 preview is finding #2 (LOW).
- D10 a single hinged row gets weight 1: ACCEPTED. Validate allows only 0 or 5 rows.
- D11 outfit parts streaming in while culled stay drawn: ACCEPTED as a LOW cosmetic edge (phone, beyond 90 studs).
- D12 guarded execute_luau Source write instead of multi_edit: ACCEPTED. It was guarded by the base hash and the result hash, and the mirror equals Studio.
