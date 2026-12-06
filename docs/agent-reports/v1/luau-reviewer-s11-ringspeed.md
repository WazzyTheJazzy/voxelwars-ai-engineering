<!-- Filed by the Game Master from luau-reviewer's returned message (its harness writes no report files). 2026-11-19. Lists reflowed for reading; content unchanged. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-RINGSPEED (HIGH), review of a prepared fix, 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704) — offline review from files; no Studio call made
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s11-ringspeed.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md + reports/v1/roblox-architect-s11-f2-budgets.md (G1-G7)
Task: review the prepared OrientedMinSpeed fix (Theme row + CosmeticFx cloneEmitter) in scratchpad\s11-auradraw before it is applied
Scope: FOCUSED — 1 script read in full (new CosmeticFx, 1724 lines) plus the Theme change (diff and lines 1-5, 440-500, 2290-2311); 17 integration points checked (ClientMain gate, MetaUI/Wardrobe gate, ChestCutscene effect reveal, WardrobeStage SyncPreview/PlayPreview/Strip/Sparkle, FxProbe, FxHarness, KitArtHarness, CosFx TemplateLive/Validate/CardImage/IsLead, Wear.AttachTrail, KitArt.luau copy, HubFx, RewardFx.WorldBurst, HubWorldFx/MetaConfig, RigPreview, world/48 and 48g, world/43f and 43g template rows, tools/kit/make_fx_ladder.py's Theme parse); out of scope: cause 2 (emission volumes) and cause 3 (quality throttle), both waiting on the architect
Completeness: CosmeticFx read to line 1724 = summary.json's count; Theme checked by diff (only lines 479-482 added). make_fx_ladder's own Luau parser reads the whole Fx.Cos table: 22 keys before, 23 after, and OrientedMinSpeed is the only difference
Play session: none (offline; no Studio call)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (the scripter's gate copy, 155 scripts, blocking 0). Re-run on the reviewer's own copy (the committed mirror plus the two new files, manifest rows recomputed and equal to the scripter's): MIRROR GATE PASSED, 155 scripts, 0 findings, StyLua 2.5.2 and Selene 0.29.0 (pipeline/vendor) clean. Issue #1's candidate file also passes: mirror-gate PASSED with 0 findings, StyLua --check exit 0, Selene 0/0/0.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 0)

#1 [MEDIUM]: The Speed-0 test also rewrites negative-speed cards (check (c) fails for Min < 0)
Location: StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx:329-343 (prepared new\CosmeticFx.luau)
Expected: only a velocity-oriented card with Speed exactly 0 (Min 0 and Max 0) gets OrientedMinSpeed. Any range with Min < 0 or Max > 0 is copied as filed.
Actual: the test is `source.Speed.Max <= 0`. NumberRange keeps Min <= Max, so any range like (-3, -1) or (-0.5, 0) passes it. Such a card moves against EmissionDirection (an inward-collapsing ring); it would be replaced with +0.01, so it freezes and its direction flips.
Impact: nothing changes today (no emitter in the final 34 templates or any art manifest has a negative Speed; all 15 target rings are exactly (0, 0)). But the guard exists so that a future template cannot ship looking wrong unnoticed; as written it would silently break a valid negative-speed ring.
Fix: luau-scripter — replace the cloneEmitter comment and test with the block below. A ready file with exactly this change: scratchpad\rv-ringspeed\cand\CosmeticFx.luau, 56312 B, djb2 3410593175, 1728 lines. Place digest 155 / 2032816716 -> 959580305 (after Theme, unchanged) -> 1473645776 (replaces 3976007181).
Replacement code (complete block; the rest of cloneEmitter from `local scale = COS_FX.SizeScale` on is unchanged):
```lua
-- A disabled copy of a template emitter with Theme.Fx.Cos.SizeScale applied to its Size keys. A velocity-oriented card
-- (VelocityPerpendicular or VelocityParallel) whose Speed is exactly 0 (Min and Max) has no velocity to face and the
-- engine draws nothing, so the copy takes Theme.Fx.Cos.OrientedMinSpeed (R2-S11-AURADRAW: every aura ring and every
-- kill and win ring). Any other range moves, a negative one too (against EmissionDirection), and is copied as filed.
local function cloneEmitter(source: ParticleEmitter): ParticleEmitter
	local e = source:Clone()
	e.Enabled = false
	local orientation = source.Orientation
	local speed = source.Speed
	if
		(
			orientation == Enum.ParticleOrientation.VelocityPerpendicular
			or orientation == Enum.ParticleOrientation.VelocityParallel
		)
		and speed.Min == 0
		and speed.Max == 0
	then
		e.Speed = NumberRange.new(COS_FX.OrientedMinSpeed)
	end
```

KID SAFETY:
- Paid grants not touched; display-only client change, sends nothing. ProcessReceipt count 1 (ReceiptService:82), untouched. PolicyService not applicable; PolicyGate sites unchanged. No free text added. No client-supplied amount, reward, position or outcome; KillFx_Play/WinFx_Play payload checks (isWholeIn, isSpot, character in Workspace) unchanged.

VERIFIED CORRECT:
- Security: display only; no remote or handler touched (gate copy remote-audit: 28 handlers, 55 callers, 0 findings).
- Data: no DataStore or schema change; schema-guard version 3, hash ac396a5502ad4479, equal to the staged snapshot.
- File identity: orig\ byte-equal (cmp) to the committed mirror at HEAD fe16e39d. Manifest rows: Theme 88584 / 1406261756 / 2307, CosmeticFx 55490 / 1910220828 / 1712. new\ byte-equal to lint\ and the gate copy. Digest chain 2032816716 -> 959580305 -> 3976007181 reproduced. LF only, no BOM, --!strict on line 1.
- Diff scope: Theme adds only lines 479-482 (three comment lines and `OrientedMinSpeed = 0.01,` after SizeScale). CosmeticFx changes only the header reflow (24-29), the cloneEmitter comment (329-331) and the branch (335-343).
- (a) Single funnel: every live Cos emitter is made by cloneAttachment -> cloneEmitter: attach() (423-481: town auras, trail stream, item effects, room SyncPreview entries), playKillAt (1072: Terrain holders, town and PlayPreview), playWinOn (1099: root holders, town and PlayPreview). No other Instance.new("ParticleEmitter") or emitter Clone in CosmeticFx (its other Clone is Win_Beam's Beam, 1135, no Speed). ChestCutscene's reveal and WardrobeStage go through PlayPreview/SyncPreview. Other Clones near Fx are not live Cos emitters: KitArt.luau:244 (server verbatim template copy into Assets.Fx.Cos), FxHarness:364 (detached Validate fixture), Wear.AttachTrail 429-435 (no trail template has an emitter under TrailA/TrailB), RigPreview:100 (character copy carrying already-fixed live clones; WardrobeStage:1543 strips by prefix), ChestCutscene emit 894, WardrobeStage.Sparkle 2147/2173, HubFx 46, RewardFx.WorldBurst 386 (non-Cos Assets.Fx children; ui/07-fx sets no Orientation), KitArtHarness:733 (voxel Items).
- (b) Nothing reads Speed on a Cos emitter: CosFx (TemplateLive = rate x Lifetime.Max; Validate; CardImage; IsLead), FxProbe (Rate, Enabled, LockedToPart, names), FxHarness (trail Texture, Width, Color; Validate control), WorldProbe 565/642 (HubWorldFx only), world/48 (KitArt.Fx in Edit; Theme switch lines; the new lines match none of its substrings), world/48g (Edit, hashes KitArt templates, never live clones), the ledger (costs, flash counts, largeCards, Debug()), make_fx_ladder --check.
- (c) Of the 88 emitters in the final 34 templates, 21 are velocity-oriented: 15 at Speed (0, 0) with Accel 0, Drag 0, Spread 0 and Dir Top (0.01 points straight up; the card lies flat): 5 AuraRing_1, KillFx Confetti/Leaves/Poof/Pumpkin Ring_1, Star StarRing_1 and Ring_3, Thunder Ring_2, WinFx Beam Ring_1, Confetti Ring_4, Gold Ring_3. The other 6 are untouched under both versions: Crown Leg_Sheen 0.01; VelocityParallel KillFx_Star Meteor_4 9-12, FlameHalo 1.1-1.5, PrismHalo 1.3-1.7, Starfall 2.6-3.4, Void 0.95-1.05.
- (d) --!strict; Theme deepFreeze (2300-2308) freezes the new row; COS_FX.OrientedMinSpeed read only inside cloneEmitter; no magic number. Publish safety: ClientMain requires CosmeticFx only under Theme.KitArt.Enabled (KIT_ART_ENABLED = IS_STUDIO); MetaUI requires Wardrobe (and WardrobeStage) only under Theme.Wardrobe.Enabled (WARDROBE_ENABLED = IS_STUDIO); ChestCutscene requires it lazily behind KitAssets.Enabled(); every public entry returns before cloneEmitter when CosFx.Enabled() is false. Live behaviour unchanged by the code (which version is live was not checked).
- Memory and lifecycle: no new connection, table or instance.
- Conventions: StyLua-clean (column_width 100, Tabs); Selene 0/0/0; descriptive names.
- Cause-2 handoff (constraints the emission-volume change must keep):
  1. Keep cloneAttachment/cloneEmitter as the only way a template emitter becomes live; a volume Part holder must call cloneEmitter, never source:Clone().
  2. Keep returning { Emitter, Source } pairs with Source = the template emitter, and keep the emitter's Name (ratesOf, IsLead, MinRate, Flash, EmitCount/EmitAt/LowCount read pair.Source; FxProbe's minOk and ownAura find the source by `template:FindFirstChild(e.Name, true)`).
  3. Entry.Holders is typed `{ Attachment }` and Orbit.Attachment is an Attachment (orbitAll writes its CFrame): widen the type for Part holders and keep orbit rows on Attachments.
  4. Name the volume part with Theme.Fx.Cos.Prefix (NAME_AURA): Strip, FxProbe's prefixed() readers, ChestCutscene's FX_PREFIX and WardrobeStage:1543 find holders by prefix; an unprefixed welded part would be copied into the room clone with its weld.
  5. Leave the AuraRing_ lead (Min's only emitter, a velocity-oriented card) on its point Attachment; a Disc/Ring volume's ShapeStyle would change its emission direction and so its facing.
  6. Use the same feetOf(host) * source.CFrame frame for the weld, so _SetFeet's drop-and-reattach and C134Aura's Feet reading hold.
  7. Massless, CanCollide/CanTouch/CanQuery false, CastShadow false, unanchored, weld inside it, parented under the root (it joins the client-owned character assembly).
  8. KillFx on Terrain has no root to weld to; if WinFx/KillFx showers join, Terrain needs its own holder rule.
- Not confirmed: that all 13 untested rings draw at 0.01 (A/B proved Fx_AuraRing and Thunder Ring_2; the other 13 have the same shape) — after the apply, in play at RenderStepped >= 40 and AutoFRMLevel >= 10, read each Ring Speed = 0.01 and take a still of each flat ring. Min-tier auras show their ring for the first time (C134Aura's Min fixtures should now draw one ring). Thunder's two cyan rings (LE 0.8) and Beam's two now draw for the first time; none carries Flash, so D6's count is unchanged; the experience-designer re-film should look at their brightness. Negative-Speed behaviour is from engine knowledge, not a capture.

WAITING ON AIDEN:
- None

FIX ORDER: #1 (CosmeticFx only), then apply Theme as prepared (88929 B / 1582702924), then CosmeticFx per #1 (56312 B / 3410593175 / 1728 lines); expected place digest 2032816716 -> 959580305 -> 1473645776; mirror, mirror-gate, then a focused re-review of the one block

VERDICT: NEEDS FIXES
