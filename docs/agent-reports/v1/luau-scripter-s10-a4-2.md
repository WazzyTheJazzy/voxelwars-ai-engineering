=== SCRIPTER REPORT ===
Cycle: Release 2 "Wardrobe", Slice 10, spec step A4 part 2 of 5 (Edit mode only)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-a4-2.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (amends architecture-kit.md 8a, architecture-wardrobe.md 2a, reports/v1/game-master-class-kits-amendments.md A3)
Mode: E cross-cutting (A4 steps 6-7: CharacterSkin, AnimationPlayer; each file extended with Mode D discipline)
Task: CharacterSkin's KitHidesHair rule; AnimationPlayer's hinged cape rows, hat spin, Mythic loops, phone outfit cull, DebugWear and the two Studio-only overrides

Run start: list_roblox_studios returned the same id (bdf0a278-..., "VoxelWars (placeId: 102398406188704)"). get_studio_state showed Edit only. Both targets' Studio Source equalled the mirror by size and djb2 before any write: CharacterSkin 11123/3219702421, AnimationPlayer 52256/4167222909. The A4-1 outputs read back at the values that stage reported: Theme 75422/4294732898, Config 79694/3336447993, Wear 24890/194694614. Each new file was prepared offline from the mirror copy and passed `stylua --check` (voxelwars stylua.toml) and Selene (std roblox: 0 errors, 0 warnings, 0 parse errors). Its djb2 was computed before the write, and each Studio read-back equals it.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Controllers.CharacterSkin (ModuleScript, 364 -> 373 lines; 11123 B / djb2 3219702421 -> 11797 B / djb2 2108243804). Requires Shared.Theme, which ClientMain already loads first, so the load order does not change. New KIT_HIDES_HAIR = Theme.KitArt.Attributes.HidesHair while Theme.KitArt.Enabled, else nil. hidesHair(model) now finds the worn hat (Meta.Character.HatName) and returns `KIT_HIDES_HAIR == nil or hat:GetAttribute(KIT_HIDES_HAIR) ~= false`; with no hat it runs the gear head piece check exactly as before. The ChildAdded/ChildRemoved re-read (onChild on HatName or the gear head) is unchanged, and the header comment is updated. [surgical, one multi_edit of 4 edits; only 4 original lines replaced]
- StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer (ModuleScript, 1615 -> 2205 lines; 52256 B / djb2 4167222909 -> 73853 B / djb2 523832901). Every original line is byte-identical except one: updateRig's `applyCape(rig, speed, dt)` becomes `if KIT_ON then applyWear(...) else applyCape(...) end`. What was added:
  - Module-scope rows: KIT_ON = Theme.KitArt.Enabled; KitCape, KitMythic and KitOutfit; Theme.KitArt.Parts, Joints and Attributes; Theme.Wardrobe.Wear.CapeName and OutfitName; Meta.Character.HatName; the hem speeds Character.WalkSpeed and WalkSpeed * Stance.SprintMult; Row/CapeRow names built once.
  - The spring's damping ratio and natural and damped frequency, computed from PeakSeconds and Overshoot (zeta 0.591, damped 2.0 Hz).
  - UIKit.IsPhone and RewardFx.IsLowEnd, required only inside `if KIT_ON`.
  - The Wear field on Rig (nil in newRig) and the types WearState, WearLoop, WearSpin and LoopPart.
  - Section "Kit wear: what a rig wears", run by scan every Anim.ScanSeconds for every rig, on screen or off:
    - The cape. It collects CapeRow1..RowCount from the worn Cosmetic_Cape, in order, stopping at the first row with no motor or no Vector3 KitHinge on its Part1. Weights follow decision 10: d_n = -KitHinge.Y; mid_n = (d_n + d_(n+1))/2, and the last row's mid is d + half the last gap; L = the last d + that gap; w_n = clamp(mid/L)^Exponent. Each row's step is w_n - w_(n-1).
    - The hat. It collects the HatSpin motor on the worn hat's Spin part, with the unit KitSpinAxis and KitSpinSeconds.
    - The Mythic loops. It collects the KitMythic.Loops parts of the worn hat and cape by KitKey and part name, recording each part's template Size and Transparency. The phase of the n-th listed part is (n-1)*PhaseStep. A listed part the template lacks is skipped.
    - Rebuilds happen only when a worn model changes, a motor leaves, or a row, spin or loop part arrives late (StreamingEnabled is on in this place). Loops get their rest look back before each rebuild.
    - The live flags. CapeLive = on screen, not Paused, and within KitCape.RangeStuds. MythicLive = on screen, not Paused, within (override or KitMythic.RangeStuds), and not PauseLowEnd on a low-end device. When MythicLive goes off, the spins return to identity and the loop parts to their rest look.
    - applyOutfitCull (decision 20). On a phone, every BasePart of another rig's Cosmetic_Outfit gets LocalTransparencyModifier 1 beyond KitOutfit.PhoneCullStuds from the camera, and 0 again when that changes. Neither the local rig nor a preview is touched.
    - restWear, called from untrack.
  - Section "Kit wear: each step", run from updateRig:
    - applyWear. A cape with rows goes to applyCapeRows; otherwise today's applyCape runs unchanged. Then applySpin and applyLoops run while MythicLive.
    - applyCapeRows. It holds (writes nothing) unless CapeLive. On a low-end device it steps on LowEndRate of the frames and carries the skipped dt. The goal is HemDeg(speed) + the idle term + PreviewCapeDeg on a preview:
      - HemDeg: HemRestDeg at 0, HemWalkDeg at WalkSpeed, HemRunDeg at the sprint speed, linear between and clamped.
      - The idle term: IdleDeg * max(0, 1 - speed/WalkSpeed) * sin(2 pi (t - first scan)/IdleSeconds), applied while the local player's Mode attribute is nil or the override says so.
      - The damped spring takes substeps of at most 1/60 s, each solved exactly for the held goal. CapeJoint.Transform is set to identity, and row n gets CFrame.Angles(-rad(hem*(w_n - w_(n-1))), 0, 0).
    - applySpin: Transform = CFrame.fromAxisAngle(axis, 2 pi ((t mod s)/s)).
    - applyLoops: b = 1/2 - 1/2 cos(2 pi (t/Seconds - phase)); Transparency = DimTransparency*(1 - b); Size = template Size * lerp(ScaleMin, ScaleMax, b) when the row scales.
  - API:
    - AnimationPlayer.DebugWear(model) -> { hem, rows, rowAngles (hem*w_n as last turned), weights, spinDeg, loops = { [part] = { transparency, sizeRatio } }, cull, capeLive, mythicLive }, or nil.
    - AnimationPlayer._SetCapeIdle(on?) and AnimationPlayer._SetMythicRange(studs?). Both assert Config.IsStudio and reset with nil; _SetMythicRange also asserts studs >= 0 and makes every rig rescan on the next step.
  [rewrite of the changed regions: one execute_luau Source write applying 11 plain-find edits (a 25,007-byte chunk). It refused to write unless the Studio base was 52256/4167222909 and every anchor was unique, and unless the result was 73853/523832901; it returned "WROTE 73853 523832901"]

REMOTES:
- None (no remote added, removed or changed; everything new is client-only display)

INTERFACE CONTRACT:
- Attributes (read only, never written here): KitHidesHair (boolean, worn hat Model) is read by CharacterSkin. AnimationPlayer reads KitHinge (Vector3, a cape RowN), KitSpinAxis (Vector3) and KitSpinSeconds (number) (hat Spin part), and KitKey (string, worn Model). All are written by the filing chunks (world/46, 46a) and carried by Shared.Wear's clones. It also reads the local player's Mode (nil in the hub and the dressing room) and PreviewCapeDeg and PreviewSpeed on WardrobeStage's clone.
- Instances read: Cosmetic_Cape.RowN.CapeRowN (Motor6D) and Cosmetic_Head.Spin.HatSpin (Motor6D), both made by Wear.Attach; Cosmetic_Outfit (Model). Client-local writes: Motor6D.Transform on CapeRow*, HatSpin and CapeJoint; Transparency and Size on KitMythic.Loops parts; LocalTransparencyModifier on another rig's Cosmetic_Outfit parts. Nothing replicates.
- Config keys read: Config.Anim.KitCape.{HemRestDeg 0, HemWalkDeg 20, HemRunDeg 60, Exponent 1.6, PeakSeconds 0.25, Overshoot 0.1, RangeStuds 120, LowEndRate 0.5, IdleDeg 3, IdleSeconds 3}; Config.Anim.KitMythic.{RangeStuds 60, PauseLowEnd true, Loops}; Config.Anim.KitOutfit.PhoneCullStuds 90; Config.Character.WalkSpeed 16; Config.Stance.SprintMult 1.3; Config.Anim.ScanSeconds and ScreenMarginPx; Config.IsStudio; Theme.KitArt.{Enabled, Parts, Joints, Attributes}; Theme.Wardrobe.Wear.{CapeName, OutfitName}. All exist (A4-1).
- Probe API for C152 (WardrobeProbe, later stage): DebugWear(model); _SetCapeIdle(false|true|nil); _SetMythicRange(studs|nil); UIKit._SetPhone (existing) drives the cull. The cull and Mythic state follow within one scan period (0.25 s); _SetMythicRange forces it on the next step.
- Authority: none moves. These are display-only client effects; the server owns every worn model, joint and attribute.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (StatsService untouched: 40407 B, djb2 1721791440 after both writes)

FIXES APPLIED:
- N/A

REQUIRE CYCLE CHECK (UIKit, RewardFx):
- UIKit requires Shared.IconRects (Theme only), Shared.Theme and Controllers.UI (Theme only); UIKit.ReloadTheme requires a Theme clone at call time only.
- RewardFx requires Shared.Theme, Controllers.Sfx (Config, Theme and, with Polish, AudioMix, which requires Config only) and UIKit.
- Theme requires nothing. Config requires MetaConfig and Theme. Neither reaches AnimationPlayer, so there is no cycle.
- Today MetaUI requires AnimationPlayer before RewardFx (MetaUI.luau:55, then :57). So both requires sit inside `if KIT_ON` and a live client's load order is unchanged. In Studio they load a little earlier, which is harmless: UIKit's header says requiring it touches no player and connects nothing, and RewardFx's module scope only reads Theme.

LIVE (SWITCH OFF) BEHAVIOUR:
- CharacterSkin: KIT_HIDES_HAIR is nil, so a worn hat returns true exactly as before. The new Theme require is already loaded by ClientMain.
- AnimationPlayer:
  - With KIT_ON false, scan never calls scanWear, so Rig.Wear stays nil and updateRig calls applyCape as before. untrack's `if rig.Wear` and DebugWear see nil, and the overrides assert Studio. UIKit and RewardFx are not required.
  - The only module-scope additions are reads of data rows that exist in every build (Theme.KitArt.Parts, Joints and Attributes; Theme.Wardrobe.Wear; Config.Anim.KitCape, KitMythic and KitOutfit; Meta.Character.HatName; Character.WalkSpeed; Stance.SprintMult) and arithmetic on constants. No row is indexed below a possibly-nil table.
- Studio with the switch on and today's v1 stand-ins:
  - The 14 capes have no Row parts, so every cape takes applyCape unchanged; no hat has a Spin part.
  - Loops for Head_FlameHalo, Cape_Starfall and Cape_Void find no glow parts. Each such loop costs at most 5 FindFirstChild per scan and writes nothing.
  - The 16 hat stand-ins already carry KitHidesHair: 11 true and 5 false (Head_AntlerCrown, Head_Crown, Head_EmberLanternCrown, Head_FlameHalo, Head_PrismHalo). Those five now leave the hair on in Studio, as decision 12 intends.

PER-FRAME COST (switch on):
- The step allocates no table per frame per rig: the hem spring, the low-end credit, the idle term and the loop math work on numbers and Vector3 value types.
- The only per-frame allocations are the CFrame each Motor6D.Transform needs (one per hinged row, one per spin).
- Tables are built only when a worn model changes, a part arrives late or the cull state flips (one GetDescendants).
- The device answers (IsPhone, IsLowEnd's pcall) are read once per scan period for all rigs together.
- The cull and the live flags cost one WorldToViewportPoint per rig per scan, not per frame.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. CharacterSkin: 11797/2108243804, 373 lines, script_read of hidesHair (lines 140-149) and the last 20 lines (Init through `return CharacterSkin`). AnimationPlayer: 73853/523832901, 2205 lines, script_read 2186-2205 ending `return AnimationPlayer`. Both first lines are `--!strict`.
- [x] Remote cross-reference: no remote added or changed (R1 unaffected)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService untouched: 3331 B / djb2 2982299489)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler added or touched
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore code touched; StatsService 40407 B / djb2 1721791440)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Every tunable is a Config.Anim or Theme.KitArt row. The literals left are formula constants (1/2 in b = 1/2 - 1/2 cos, 0/1 clamps and LocalTransparencyModifier 0/1), the named SPRING_MAX_STEP = 1/60 the spec fixes, and the named HUB_MODE_ATTRIBUTE "Mode" that chooseIdle already reads. The added lines grep clean of wait(, spawn(, delay(, loadstring, TODO and FIXME.
- [x] Instances proved with search_game_tree / inspect_instance: no instance created. ServerStorage.KitArt.Wearables was read by execute_luau, read-only: 14 capes with no Row1, 16 hats with no Spin, 8 outfits.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES). No line from these writes (Edit mode runs no script). The log holds the same 5 older lines A4-1 saw: two harness ready lines, "Server ready with 6 modes" and two "[KitAssets] no Wearables template Head_Beanie".
- [x] StyLua --check and Selene (std roblox) clean on both files before writing
- [x] Untouchables unchanged after both writes, each equal to the mirror manifest or A4-1's values: StatsService 40407/1721791440, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, StoreService 6501/1796087618, ReplicatedStorage.Shared.ClassKits 4540/1569207499, Theme 75422/4294732898, Config 79694/3336447993, Wear 24890/194694614, KitAssets 9768/4118523330. Also unchanged: UIKit 88782/3233901202 and RewardFx 13449/1292320648. The Theme switch lines were not read for writing and not touched.
- [x] Spring math against the C152 Hinge bands, by offline simulation of the same exact-step code at 1/144, 1/60, 1/30 and 1/20 s frames: 0 -> 20 settles at 20.00 (peak 22.0); 20 -> 60 settles at 60.00 (peak 64.0); 60 -> 0 bottoms at -6.0 (-5.8 at 30 fps), inside (-8, 0). The idle sway alone gives 6.03 peak-to-peak (>= IdleDeg 3) and at most 3.02 (<= IdleDeg + 1). Starfall's pivots (d = 0, 0.6, 1.2, 1.8, 2.4) give L 3.0 and w = 0.0251, 0.1457, 0.3299, 0.5651, 0.8449, so the bottom row reaches 0.845 * hem as the spec states.
- [ ] Luau strict type check of the new code
  No luau-analyze in this environment, and Script Analysis is not reachable through the MCP. The code was written to the strict rules: refinements kept simple; `rig.Wear or newWear(now)` instead of assigning inside a branch; one cast `(hinge :: Vector3)`; `Config.KitMythicLoop` used as a type. No type checker ran; luau-reviewer or Studio Script Analysis should confirm.
- [ ] Runtime behaviour of the hinge, spin, loops, idle sway and cull
  This run is Edit mode only, and the v1 stand-ins have no rows, spin or glow parts. These paths are proven by C152 Hinge, Mythic, Hair and Cull once stand-ins v2 exist (phase b).

DEVIATIONS:
- 1. CharacterSkin reads KitHidesHair only while Theme.KitArt.Enabled (KIT_HIDES_HAIR is nil otherwise), which is stricter than the spec's one-line form, to meet this run's rule that every new path runs only with the switch on. The behaviour equals the spec with the switch on, and today's behaviour with it off.
- 2. The hem spring solves each substep exactly (the closed form of a damped oscillator toward a held goal), with substeps of at most 1/60 s as the spec says. A semi-implicit Euler step at 1/60 s gave a -4.3 degree settle and a 21.4 walk peak instead of the specified -6 and 22. The exact step gives the spec's values at any frame rate.
- 3. UIKit and RewardFx are required only inside `if KIT_ON`, not unconditionally, so a live client loads modules in today's order (MetaUI loads AnimationPlayer before RewardFx and UIKit).
- 4. The cull and the live/hold judgement run at scan rate (Anim.ScanSeconds, 0.25 s) for every rig, not per frame. Rigs beyond 120 studs or off screen are never stepped, so a per-frame cull could not reach them. The phone and low-end answers are cached once per scan period for all rigs.
- 5. The Mythic parts rest (rest look restored) when off screen and while a rig is Paused, as well as beyond KitMythic.RangeStuds and on a low-end device. A rig that is not stepped would otherwise freeze mid-pulse instead of showing the approved art. The cape also holds while Paused.
- 6. A preview rig outside the Workspace (a ViewportFrame card rig) counts as near and on screen, because the Workspace camera's distance means nothing there. WardrobeStage's clone sits under workspace.CurrentCamera and is judged normally.
- 7. The rest look restores each loop part's captured template Transparency and Size, not a literal Transparency 0. The templates carry 0, so the result is the same.
- 8. DebugWear also returns rows, capeLive and mythicLive, and returns nil for a rig not seen yet or with the switch off. rowAngles are hem * w_n from the hem last written to the rows.
- 9. _SetCapeIdle(true) forces the idle term on everywhere (false = off, nil = the hub rule). _SetMythicRange also asserts studs >= 0 and makes every rig rescan on the next step, so the rest look lands at once for C152 Mythic's control.
- 10. A cape whose chain hinges only Row1 gets weight 1, because one KitHinge gives no length. KitArt.Validate allows only 0 or 5 rows, so this is an edge case.
- 11. Late arrivals under StreamingEnabled: rows, the spin and loop parts are picked up at the next scan. Outfit parts that stream in while the outfit is already culled are not hidden until the cull state or the outfit model changes. This is a cosmetic edge case beyond 90 studs on a phone.
- 12. Write method: AnimationPlayer went in one guarded execute_luau Source write of 11 plain-find edits instead of multi_edit. The whole file (74 KB) is over the transport limit for a whole-Source chunk. The guard refused unless the base and the result matched the prepared hashes. CharacterSkin went in one multi_edit of 4 edits.

BLOCKERS:
- None

ISSUES:
- None (this stage introduces no defect it knows of)
- Note for phase (b), not a defect: RewardFx.IsLowEnd() is true when the Studio client's SavedQualityLevel is set by hand to 3 or less (Theme.Fx.LowQualityLevel). In that state KitMythic.PauseLowEnd rests every Mythic part and capes step on half the frames. C152 Mythic would then read spans of 0, and Hinge's timing would be coarser. The play session should run at Automatic or a level above 3.

WAITING ON AIDEN:
- None (this step adds no ask; the spec's asks are filed by the Game Master at A7)

Prepared copies, byte-identical to Studio, plus the generator and the guarded write chunk:
- C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\a4-2\StarterPlayer\StarterPlayerScripts\Controllers\CharacterSkin.luau
- C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\a4-2\StarterPlayer\StarterPlayerScripts\Controllers\AnimationPlayer.luau
- C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\a4-2\edits_ap.py
- C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\a4-2\ap-write.luau

The mirror at T-Interactive/games/voxelwars/src-mirror/ is now stale for these two files until the Game Master dumps it again.

TOTAL: 2 scripts, 2578 lines
READY FOR REVIEW
