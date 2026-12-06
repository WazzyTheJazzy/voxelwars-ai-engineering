=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW (HIGH), diagnosis, 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-auradraw-diag.md
Architecture: reports/v1/roblox-architect-slice11-vfx.md (aura rows, Feet frames) + reports/v1/roblox-architect-s11-f2-budgets.md (G1-G7)
Mode: B targeted fixes (diagnosis; the fix is prepared offline, nothing applied)
Task: diagnose why no aura particle draws on the wearer; prepare any code or template fix offline for luau-reviewer

DIAGNOSIS (three causes, all measured; no code churn):
- Cause 1 [template + code, the rings]: every aura ring is a velocity-oriented card at Speed 0, and the engine never draws those.
  - The 15 such emitters: the 5 Fx_Aura_* AuraRing_1 rings, 7 kill rings and 3 win rings. They are Ring_1 in KillFx Confetti, Leaves, Poof and Pumpkin; Ring_3 and StarRing_1 in KillFx_Star; Ring_2 in KillFx_Thunder; and the Fx_Ring in WinFx Beam, Confetti and Gold.
  - All are VelocityPerpendicular with Speed 0. With no velocity there is no plane to face, so nothing is drawn.
  - A/B in play at AutoFRMLevel 14 (frames c2-rings and c6-killring). Clones of the aura ring at Rate 2 beside the wearer:
    - as the template is (LockedToPart true, Speed 0): nothing in 23 frames;
    - unlocked (LockedToPart false, Speed 0): nothing;
    - Speed 0.01: a flat ring on the floor in every frame;
    - Orientation FacingCamera: draws, but upright.
  - Kill rings, KillFx_Thunder's Ring_2 cloned under Terrain and fired with Emit(1) ten times:
    - as the template is: nothing in any frame 6-143 ms after an emit;
    - its Speed-0.01 twin: a cyan ring every time.
  - Fx_Sheen on the Crown is the same kind of card at Speed 0.01, and it drew (c3-crown). So the 18 Nov sighting of Thunderclap's Ring_2 did not reproduce.
- Cause 2 [code / template contract, the motes]: the aura motes are emitted from a single point inside the character's body.
  - The emitters sit on Attachments. The board's emission volumes (the Shape and ShapeSize attributes) are read by nothing; step 2 issue #1 left this open.
  - So each mote leaves one point at the root's x/z, between the shins:
    - Leaves at 0.3 above the soles, rising;
    - Void stars rising;
    - Ember sparks rising;
    - Fireflies at 0.5, spreading out;
    - Frost snow from 6.5 up, falling through the head.
  - The legs, torso and head hide most of them.
  - A/B, frames c1-auto13:
    - Fx_Leaf clone at its template point at 10x rate (20/s): only 2-4 leaves showed in front of the legs, several clipped by them;
    - the same clone 2.6 studs to the side at 20/s: 20-30 leaves;
    - at the template rate (2/s) to the side: 2-4 leaves.
  - Lever (frame c5-lever): an invisible, massless client part welded to the root, holding the emitter with Shape Disc and ShapePartial 0.8 (the Ring 3.8 row). It drew leaves round the legs at the template's own rate.
- Cause 3 [engine, the slow effects in the retake]: Roblox thins every Rate emitter at a low graphics level, and Studio had dropped to level 1.
  - Studio's quality is Automatic, and the automatic level tracks the frame rate:
    - Edit at 17:28Z, RenderStepped 15/s: settings().Rendering.AutoFRMLevel = 1;
    - play, 46/s: 13 to 14;
    - Edit after the session, 47/s: 14.
  - The retake ran at 15/s, so it almost certainly ran at level 1.
  - Community measurements (DevForum, not Roblox docs) put the emitted rate at about Rate x level / 10, so about a tenth at level 1. At that level:
    - the 2/s motes emit one every ~5 s;
    - the 0.35-0.6/s glows and bodies (Crown Sheen, Lantern Glow, Starfall Nebula, Void Swirl and StarRing, FlameHalo HeatPlume) emit one every 17-29 s.
  - That matches what the retake saw:
    - one bubble at set-off, no snow flakes, no petals;
    - Storm sparks in a few frames;
    - one Meteor and one hem star;
    - one Void mote;
    - no Crown, Lantern, band or well.
  - At level 14 the same session drew:
    - Gilded Gleam (sheen halo, gleams, gold flakes: c3-crown);
    - Starwell (the purple well glow and the star orbit: c4-void);
    - Thunderclap's single bolt from Emit(1) (c3-crown-kill).
  - So the retake's #2 (Crown, Lantern, the Starfall band and the Void well) is this throttle, not code. Lantern Drift and the Starfall band were not re-filmed today.
- Leads ruled out:
  - (1) churn: ruled out (B readings: 0 Rate or Enabled changes on the aura in about 7 min; 0 holder churn).
  - (4) texture delivery: ruled out. All 25 textures read Success in play. No "No asset content representation" line this session; the F2 trail textures were not worn.
  - Placement (AURAFEET): already fixed. The test ring and leaves sat exactly where expected.

B READINGS (play session 17:28-17:37Z):
- Before play:
  - list_roblox_studios: same id, Edit only. get_studio_state: Edit.
  - DevPlayLock nil (the attribute, any child, and Workspace).
  - Foreground was "VoxelWars - Roblox Studio" (pid 34464), idle 5.8 s.
  - No game with a window. RobloxPlayerBeta 10092, steam 58584 and EpicGamesLauncher 56008 had none.
  - scripts=155, digest=2032816716. KitArt.Fx 34. No AgentHelpers, no FxProbeRigs.
  - RenderStepped 15/s, Heartbeat 61; AutoFRMLevel 1.
- Claimed ServerStorage DevPlayLock "s11-auradraw 1795109334", then started play.
  - Client: RenderStepped 46/s, AutoFRMLevel 4 at boot, then 13-14. ProfileLoaded true, root (4, 210.75, 80), Assets.Fx.Cos 34, Mode nil.
  - t134Begin, decoded: {"ok":true,"faults":[],"snapshot":{"ok":true,"AccountLevel":6,"HubGold":39796,"Gems":610,"Xp":2015},"wear":{"DropTrail":"Trail_Void","Head":"Head_PrismHalo"},"granted":34}
- Wears, by metaGrant wear (all ok true):
  - { Aura = Aura_Leaves, Head = "", DropTrail = "", Cape = "" } at 1795109366;
  - Head_Crown at 1795109594504 ms;
  - Cape_Void at 1795109674763 ms;
  - Head and Cape "" at 1795109742347 ms.
- Counters (client-only, in the session; 17:30:40Z to 17:37Z):
  - Every CosFx_* holder's emitters were watched with GetPropertyChangedSignal("Rate") and ("Enabled"), plus holder Destroying and AncestryChanged.
  - New CosFx_* attachments under the character were counted.
  - A Heartbeat rate signature was sampled every frame.
  - Readings:
    - aura Rate changes 0, Enabled changes 0;
    - aura signature constant "Fx_AuraRing=0.5+, Fx_Leaf=2+" (Full) over ~430 s;
    - newHolders 6 and destroying 6: the Crown's 3 attached, then swapped for the Void's 3, then the Void's 3 removed. One attach per wear, no churn;
    - signatures 5, one per wear step.
  - Tier: no Studio hook returns the live CosmeticFx.Debug() without a require. FxProbe's Run readings build fixtures, so I used none of them.
  - The rate signature identifies the tier: Full is (0.5, 2), Min is (0.25, 0), Off is disabled. It stayed Full throughout, and the item entries read Full too:
    - Crown: Gleam 2.5, Sheen 0.35, Confetti 1.2, all Enabled;
    - Void: Streak 5, Swirl 0.5, StarRing 0.5, all Enabled.
- Live emitters against the template (Fx_Aura_Leaves, 32 properties each): only Enabled differs (live true, template false).
  - Common to the aura and item emitters: LightInfluence 0, Brightness 1, TimeScale 1, Squash 0 throughout, Shape Box/Volume/Outward/1 (the default).
- ContentProvider:GetAssetFetchStatus, in play: Success for all 25 ids involved:
  - the auras' AuraRing, Leaf, Star, Snow, Mote and Spark;
  - the Crown's Gleam, Sheen and Confetti;
  - the Lantern's SkyLantern and Glow;
  - Nebula, Meteor, Swirl, Streak, StarRing, HeatPlume, Ring and Bolt;
  - the six F2 ids.
- Velocity-oriented emitters over the 88 in Assets.Fx.Cos: 21. The 15 at Speed 0 are listed under cause 1. The other 6 have speed and draw: Crown Sheen 0.01, and the five VelocityParallel meteors and streaks.
- Close:
  - t134End returned {"ok":true,"restore":"ok","differences":[],"recovered":false,"restored":true}.
  - Cos_ attributes are back: Cape_Phoenix, Trail_Emerald, Head_Crown, Aura "".
  - Stopped play.
  - Console: no errors. Two Assistant "plugin version changed ... restart Studio" lines, and two camera-type resets.

C (TAKEN, 17:30-17:37Z, the display awake):
- Before each capture: RenderStepped 46/s, AutoFRMLevel 13-14.
- Camera: a client RenderStep binding "ADCam" (Scriptable; 12 studs in front, or 10 behind for the cape).
- Capture: PrintWindow bursts (s11-auradraw\bcap.ps1 and cap.ps1, copies of f2r's, BOM kept), no focus or input; 224 frames in all.
- Helpers, all outside CosmeticFx and named AuraDrawAB_*:
  - client Attachments on the wearer's HumanoidRootPart or on Terrain;
  - one massless welded client Part;
  - a client-only Configuration PlayerScripts.AuraDrawABCfg with a Stop BindableFunction.
  - All were removed before t134End. The removal chunk listed 5 removed and 0 left.
- Captures (folders under scratchpad\s11-auradraw\raw):
  - c1-auto13 (53 frames):
    - Fx_Leaf at Rate 2 beside the body: 2-4 leaves per frame;
    - Rate 20 beside the body: 20-30;
    - Rate 20 at the template's own point between the feet: 2-4 visible, clipped by the legs;
    - one Emit(5) at 1795109461222: five leaves in front of the chest within 0.7 s;
    - the worn aura's ring: absent.
  - c2-rings (23 frames): the four ring variants above.
  - c3-crown-kill (41 frames): Crown drawing; KillFx_Thunder bolt by Emit(1) drawing; the Speed-0 kill ring absent.
  - c4-void (36 frames): the Void cape effect drawing from behind.
  - c5-lever (36 frames): the ring fix (Speed 0.01, at its own Feet frame, Rate 0.5) shows as a faint flat orange ring round the feet; the volume lever puts leaves round the legs.
  - c6-killring (35 frames): the Terrain Emit test with its Speed-0.01 control.
- Crops (scratchpad\s11-auradraw): crop-c1-feet.jpg, crop-c2-rings.jpg, crop-c3-crown.jpg, crop-c3-kill.jpg, crop-c5-lever.jpg, crop-c6-killring.jpg.
- Not taken: a capture at level 1. Changing Studio's rendering settings was out of bounds, and the level only fell while Studio drew slowly.
  - Cause 3 therefore rests on the level readings (1 at 15/s; 13-14 at 46-47/s), the retake's 15/s, and the count match above.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- None (nothing written in Studio). The fix for cause 1 is prepared offline, under FIX PLAN.

FIX PLAN:
- Cause 1, code (prepared, for luau-reviewer), in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-auradraw:
  - Files: orig\, new\, Theme.diff, CosmeticFx.diff, summary.json, lint\, lint.txt, gate-copy\, gate-copy-output.txt, digest.txt, tools\digest.mjs.
  - ReplicatedStorage.Shared.Theme: adds Theme.Fx.Cos.OrientedMinSpeed = 0.01 after SizeScale, with three comment lines.
    - 88584 B / djb2 1406261756 / 2307 lines -> 88929 B / djb2 1582702924 / 2311 lines.
  - StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx: in cloneEmitter, a VelocityPerpendicular or VelocityParallel source whose Speed.Max <= 0 has its copy's Speed set to OrientedMinSpeed. The header paragraph is reflowed to say so.
    - 55490 B / djb2 1910220828 / 1712 lines -> 56148 B / djb2 136937483 / 1724 lines.
  - Every effect path clones through cloneEmitter:
    - town auras and items;
    - the trail streams;
    - room previews;
    - KillFx on Terrain;
    - WinFx on the root.
  - So all 15 rings draw, and a future Speed-0 ring cannot ship invisible.
  - Unchanged: rates, the ledger (TemplateLive), flash counts, card art (CardImage reads the template) and every probe (none compares cosmetic Speed).
  - The drift is 0.01 studs a second (0.04 over a 4 s ring), the Crown sheen's own value.
  - Apply order Theme, then CosmeticFx. Place digest 155 / 2032816716 -> 959580305 (after Theme) -> 3976007181. Schema untouched (version 3, ac396a5502ad4479).
  - StyLua 2.5.2 --check: new 0; a broken copy 1.
  - Selene 0.29.0: 0 errors, 0 warnings, 0 parse errors (a control file gave 1 warning).
  - mirror-gate on gate-copy (the two rows updated in its manifest): PASSED, 155 scripts, 0 findings, blocking 0.
  - Proof after apply:
    - Client in play wearing any aura: CosFx_Aura's Fx_AuraRing.Speed reads 0.01 (template 0);
    - a still at RenderStepped above 40 shows the flat ring round the feet (c5-lever shows the look).
  - Template alternative (art, experience-designer), not needed once the code lands:
    - set Speed=0.01 on the 15 rows in the art manifests;
    - regenerate with tools/kit/make_fx_filing.py (a 43h chunk; changes the KEEP hashes of 15 untouched templates);
    - then 48.
- Cause 2, code and contract (architect first, then luau-scripter; not prepared, because it changes the attach contract): give the emitters that carry a Shape attribute an emission volume. This is step 2 issue #1's lever, proven in c5-lever.
  - The volume: an invisible client Part, welded to the root on the Feet frame:
    - Massless, CanCollide, CanTouch and CanQuery false, CastShadow false;
    - sized from ShapeSize;
    - Shape mapped: Ring -> Disc with ShapePartial ~0.8, Disc -> Disc, Cylinder -> Cylinder, Sphere -> Sphere.
  - It holds the cloned emitter. destroyHolders must then take Parts as well as Attachments.
  - Rows: Fireflies (Cylinder 4.4x4x4.4), Frost (Disc 4.8 at 6.5 up), Leaves (Ring 3.8), Void (Disc 3.6) and Ember (Disc 3.2).
  - The WinFx showers' Shape rows emit from points too (Win_Confetti Disc 7, the Starfall and Gold cylinders); the architect decides whether they join.
  - FxProbe C134Aura then reads the volume, not the attachment.
  - Cost: one client part per aura or volume emitter in range. No physics: massless, welded, not collidable. It does not replicate.
  - The other option is to accept points, moving each mote attachment outside the body (a template change). Points leave a single clump, not the ring the board shows.
- Cause 3, design (architect):
  - What it means for phones: Automatic is most players' setting, and a slow device sits at a low automatic level. At level 1 every Rate emitter shows about a tenth of its particles, so the calm, slow layers (0.35-2/s) almost vanish while the fast accents survive. That is exactly the retake's picture.
  - The ledger cannot see this: IsLowEnd() is false on Automatic.
  - AutoFRMLevel read at plugin security; untested from a game script, so do not build on it.
  - Options:
    - (a) accept the engine's thinning on slow devices;
    - (b) drive the lead emitter (and optionally the bodies) with Emit on CosmeticFx's Heartbeat clock at the tier's rate, so they show at any level with the ledger's cap as the bound. DevForum reports Emit ignores the quality level, but that is contested: prove it at level 1 first. Emitted particles reportedly pause while off screen;
    - (c) raise the slow rates. That over-fills at full quality, so not recommended.
  - Recommend (b) for the lead only (the ring, Min's one emitter), decided by the architect with an amendment to D1.
- Process (Game Master): every look capture should log AutoFRMLevel and RenderStepped beside each still.
  - Frames taken at level 1 understate every slow emitter.
  - Re-judge the retake's 26, 27, 24's band and 25's well at level 10 or more after the cause-1 fix.

INTERFACE CONTRACT:
- Config keys: Balance-equivalent Theme.Fx.Cos.OrientedMinSpeed = 0.01 (prepared, not applied)
- Attributes: none new
- Authority: display only. Nothing is sent to the server.

REMOTES:
- None (no remote touched)

INSTANCES CREATED:
- None that persist. Play-session helpers only, all destroyed before stop:
  - AuraDrawAB_* Attachments, one AuraDrawAB_Volume Part and PlayerScripts.AuraDrawABCfg;
  - the RenderStep binding ADCam was unbound.
- ServerStorage DevPlayLock attribute "s11-auradraw 1795109334": claimed, cleared, and read back nil.

ASSETS USED:
- None (only existing template textures, all already in the place)

SCHEMA MODULE: N/A (no data change; schema version 3 hash ac396a5502ad4479 unchanged on the gate copy)

FIXES APPLIED:
- N/A (diagnosis; the cause-1 fix is prepared offline for review, not applied)

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  No Studio write. The offline new\ files are checked by bytes, djb2 and lines in summary.json; line 1 of both is still --!strict.
- [x] Remote cross-reference: no remote added or changed (R1 0 on the gate copy)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: unchanged (no money code touched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler touched; gate copy E5/R3 0
- [x] Every DataStore write has a literal pcall( (E4); SCHEMA_VERSION = 3 (unchanged)
- [x] No magic numbers outside Balance (the 0.01 is a Theme row); no loadstring (E3); no permission flag false (E2)
- [x] Instances proved: helpers listed 5 removed and 0 left; Edit after stop: 0 CosFx_* and 0 AuraDrawAB* under Workspace, Terrain and the camera
- [x] get_console_output clean: no errors (two Assistant version lines, two camera-type resets)

END STATE (Edit, 17:37:50Z):
- IsRunning false; list_roblox_studios shows the same id, Edit only.
- DevPlayLock was "s11-auradraw 1795109334" (mine), now nil; no DevPlayLock child.
- scripts=155, digest=2032816716 (unchanged).
- No FxProbeRigs; 0 CosFx_*; no WardrobeClone; no AgentHelpers; KitArt.Fx 34.
- QualityLevel and EditQualityLevel still Automatic (not touched); RenderStepped 47/s, AutoFRMLevel 14.
- Nothing saved or published. No script, Theme row or template changed in Studio.

ISSUES:
#1 [HIGH]: Velocity-oriented rings at Speed 0 never draw (5 aura rings, 7 kill rings, 3 win rings)
Location: ReplicatedStorage.Assets.Fx.Cos (from ServerStorage.KitArt.Fx): Fx_Aura_*.AuraRing_1.Fx_AuraRing; Fx_KillFx_{Confetti,Leaves,Poof,Pumpkin}.Ring_1, Fx_KillFx_Star.Ring_3 and StarRing_1, Fx_KillFx_Thunder.Ring_2; Fx_WinFx_{Beam,Confetti,Gold} Fx_Ring
Expected: a flat ring round the feet or the spot.   Actual: VelocityPerpendicular with Speed 0 draws nothing (A/B: Speed 0.01 draws, LockedToPart makes no difference).
Impact: no aura ring for any wearer; no ring on any kill or win effect.
Fix: luau-scripter — apply s11-auradraw\new\ (Theme OrientedMinSpeed + CosmeticFx cloneEmitter) after luau-reviewer PASS; or experience-designer — the template route.

#2 [HIGH]: Aura motes leave from one point inside the body and are mostly hidden by it
Location: StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx attach (Aura) with the Fx_Aura_* mote rows (Shape and ShapeSize attributes unread)
Expected: leaves, fireflies, snow, stars and sparks round the wearer, as the board shows.   Actual: one emission point between the shins (snow from 6.5 above the soles falls through the head), so 20/s showed 2-4 leaves.
Impact: even after #1, an aura shows little beyond its ring.
Fix: architect — decide the volume lever (above) or attachments outside the body; then luau-scripter (CosmeticFx attach and destroyHolders, FxProbe C134Aura).

#3 [MEDIUM]: Slow emitters vanish at low graphics levels (engine throttle about Rate x level / 10)
Location: every Rate emitter at or under about 2/s (auras, item bodies and glows, trail streams)
Expected: the calm layers visible on Automatic.   Actual: Studio at 15/s read AutoFRMLevel 1 (a tenth); at 46/s, 13-14, and the Crown and the Void body drew.
Impact: on slow phones and slow Studio sessions, auras, bodies and glows show one particle every 5-29 s.
Fix: architect — choose (a) accept or (b) Emit-driven leads (prove Emit at level 1 first); Game Master — log AutoFRMLevel with every look capture.

#4 [LOW]: The retake's #2 verdicts were taken at about level 1
Location: reports/v1/experience-designer-s11-f2-retake.md, items 24 (band), 25 (well), 26, 27
Actual: at level 14, Gilded Gleam and Starwell draw. Lantern Drift and the band were not re-filmed.
Fix: Game Master — re-film them at RenderStepped >= 40 / AutoFRMLevel >= 10 with the display awake, after #1.

#5 [LOW]: Thunderclap's Ring_2 "seen on 18 Nov" did not reproduce
Location: Fx_KillFx_Thunder.Ring_2
Actual: 10 emits under Terrain, nothing; its Speed-0.01 twin drew every time. The bolt itself (Emit 1) drew at level 14.
Fix: none beyond #1; R7's frame-step should follow #1.

SOURCES (cause 3's throttle; community findings, not Roblox documentation):
- [Particle emitters on level 1 graphics](https://devforum.roblox.com/t/particle-emitters-on-level-1-graphics/29407): emission at about level/10 of Rate
- [A way to make ParticleEmitter rate ignore graphics quality](https://devforum.roblox.com/t/a-way-to-make-particleemitter-rate-ignore-graphics-quality/474762): low rates (1.25/s) all but vanish at low levels
- [Graphics quality affects particle emitters?](https://devforum.roblox.com/t/graphics-quality-affects-particle-emitters/2657543): Emit() said to ignore the level, and disputed in the same thread
- [Bypassing Particle LOD Rate Throttle](https://devforum.roblox.com/t/bypassing-particle-lod-rate-throttle/2446042): the quality scalar plus a camera-distance scalar past about 200 studs

WAITING ON AIDEN:
- None

TOTAL: 0 scripts written in Studio; 2 prepared offline (Theme 2311 lines, CosmeticFx 1724 lines)
READY FOR REVIEW
