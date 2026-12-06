# VOXELWARS WARDROBE SLICE 11 AURADRAW — Architecture Document
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW, TYPE C (a feature amendment), 2026-11-19 | Studio: not provided (read-only run, no MCP; src-mirror at HEAD = Studio 155 scripts / digest 2032816716, per luau-scripter-s11-auradraw-diag.md END STATE) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md
Architecture: reports/v1/roblox-architect-slice11-vfx.md and reports/v1/roblox-architect-s11-f2-budgets.md with G1-G7 (amended here) | Task: decide and specify causes 2 and 3 of reports/v1/luau-scripter-s11-auradraw-diag.md; cause 1 (Theme.Fx.Cos.OrientedMinSpeed 0.01 in CosmeticFx cloneEmitter) is under review and lands with this change in one apply
Task type: C-SYSTEMIC | Genre: VoxelWars (existing game; Release 2 "Wardrobe" in build, not live)
Feature: R2-S11-AURADRAW causes 2 and 3: emission volumes for aura motes and win showers (R2-S11-MOTEPOINT) and clock-driven lead emitters (R2-S11-QUALITYTHIN)
HOOK: Your effects finally show: a kill throws a heroic ring along the ground and a rising column where the foe fell, a quiet ring of motes follows you round the town, a win showers you in confetti, fireworks, coins, a beam or a starfall crown, every trail is a picture that gets wider and lasts longer with rarity, and a Mythic or Legendary hat or cape carries its own effect.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle Slice 11 (roblox-architect-slice11-vfx.md, itself carried from Slice 10); this amendment changes no loop, metadata or place structure
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 2012 Workspace BaseParts saved, unchanged (+0; hard limit 5000; actual before this cycle 2012). Run time adds client-only, invisible, anchored volume parts: at most 24 in the ledger's worst town crowd (49 at MaxCrowd), 3 in a match, 4 in the room

Paths are relative to T-Interactive/games/voxelwars/ unless they start with `src-mirror/`. Find code by string, never by line number. The game's declared content label is untouched: this change adds no effect, colour, theme or flash source.

## Overview

**What is decided.**
1. **Cause 2 (motes from one point inside the body): emission volumes.** Every Aura or WinFx emitter whose `Shape` attribute is at least 2.5 studs across emits from an invisible client Part sized and shaped from `Shape` / `ShapeSize`. That is the 5 aura motes and 8 win-shower emitters (D2).
   - The Part is not welded and is not inside any character. It is anchored in a client Folder, `Workspace.CosFx_Volumes`.
   - CosmeticFx moves it each Heartbeat onto the world frame of the holder Attachment it replaces. That Attachment stays on the root, as today (D3).
   - KillFx rows and trail streams stay point emitters (D6).
2. **Cause 3 (the engine thins Rate emitters at low graphics levels): option (b), for the leads only, and only once a proof passes.**
   - The leads are the aura ring and the item body or accent, at every tier, Min included. CosmeticFx's Heartbeat clock fires them with `Emit(1)` at their tier rate.
   - Motes, signatures, details and trail streams keep the engine's Rate path. They still thin on slow devices, and that is accepted (D7).
   - Before luau-scripter prepares any of (b), proof P-EMIT must show at level 1 that Emit ignores the level (D10). If the proof fails, cause 3 is (a): accept.
3. **C134.** FxMarks stays 12. Marks 1, 2, 8, 10, 11 and 12 change, and each keeps a control that fails first. Marks 3-7 and 9 are unchanged (Checks).
4. **Valid look stills.** A still counts only at AutoFRMLevel >= 10 and RenderStepped >= 40/s, both read just before and just after its burst. Every still is logged with both values (D11).
5. **Retake part 2.** The full list is in D12.

**Findings** (luau-notes issue format, short):
- **#1 [MEDIUM] FxProbe finds emitters by name under the host.**
  - Location: FxProbe `prefixed(<host>, PREFIX .. kind)` in ownAura, enabledEmitters, minOk and itemRates.
  - Actual: a volume lives outside the host, so these readers would miss its emitter.
  - Fix: luau-scripter. A Studio accessor, `CosmeticFx._HoldersOf(host, kind)`, returns holders and volumes (Script Modifications).
- **#2 [MEDIUM] FxProbe compares `e.Rate` with template rates.**
  - Location: minOk, ownAura and itemRates.
  - Actual: a driven lead runs at Rate 0.
  - Fix: luau-scripter. Readers use `rateOf(e)`: the clone's `DrivenRate` attribute, else Rate.
- **#3 [LOW] C134Aura's Feet reading counts holder Attachments against the template's.**
  - Fix: architect. Every template Attachment still gets its holder, even when all its emitters move to volumes, so AURAFEET's reading and its 3.4 control are unchanged.
- **#4 [LOW] The Slice 12 chest reveal (ChestCutscene) also gets volumes and driven leads.**
  - Location: ChestCutscene plays a won Aura (SyncPreview) and WinFx (PlayPreview) through CosmeticFx's room-preview API.
  - Its ClearPreview removes them.
  - ChestCutscene's fxCount counts prefixed descendants of the rig, which are the holders, so its counts do not change. C135 is rerun.
- **#5 [LOW] cloneAttachment parents the emitters before the holder.**
  - A volume needs its world frame before the first Emit, so its first CFrame is computed as `parent.CFrame * frame * lift` (D3).

## Feature Scope
- **Flavour:** C-SYSTEMIC.
  - Client code, shared pure rules, Theme rows and the C134 probes and harness.
  - No saved Workspace, template, manifest, server, remote or data change.
- **Agents:**
  - luau-scripter: P-EMIT in play, then the prepared change.
  - luau-reviewer.
  - Game Master: the sessions and the stills log.
  - roblox-playtester: Tests 6, 7 and 8.
  - experience-designer (look mode): retake part 2.
  - computer-player: the room steps by real input, as in F2.
  - Not needed: world-builder, ui-designer.
- **World changes:** no. Volumes are client-only, run-time parts.
- **Current actuals:**
  - Workspace: 2012 BaseParts.
  - Scripts: 155, digest 2032816716. After cause 1 alone: 3976007181, prepared, not applied.
  - Schema: v3 (ac396a5502ad4479), untouched.
  - KitArt.Fx: 34 templates. 43f's Aura and WinFx rows are current (43g changed none of them).

## Feature Design

### D1. Cause 2: volumes, not points moved outside the body
Points outside the body are rejected:
- They are a template change: 43f/43g regenerate, and the KEEP hashes of 5 or more templates change.
- They give one clump to one side, not the board's ring.
- They do nothing for the win showers.

Volumes read the `Shape` and `ShapeSize` attributes that make_fx_filing.py already writes and nothing read until now. The engine supports this one way only: the class docs say particles spawn "within the part's bounding box or shape" when the emitter is under a BasePart, and from the attachment's position when it is under an Attachment. The guide adds that Sphere and Cylinder shapes do not display correctly on an Attachment.

c5-lever proved a Disc part with ShapePartial 0.8 at the template's own rate. Its stills (crop-c5-lever.jpg) show leaves from knee to hip height round the legs. So a Disc with EmissionDirection Top sends its particles up, not sideways.

### D2. The volume map (CosFx.Volume; Theme.Fx.Cos.Volume)
An emitter joins when all three hold:
- its template's KitSlot is in `Volume.Slots` (Aura, WinFx);
- it has a `Shape` attribute that is a key of `Volume.Solids`;
- `max(ShapeSize.X, ShapeSize.Z) >= Volume.MinExtent` (2.5 studs; the body is about 2 wide, so a narrower volume sits mostly inside it).

The plan for a joining emitter:
- **Directed** means `max(SpreadAngle.X, SpreadAngle.Y) < Volume.UndirectedSpread` (90). Every directed row in the mix has a spread of 30 or less; every undirected row has 180.
- **Engine shape:** `Volume.DirectedShape` ("Disc") when directed, else `Volume.Solids[board]`.
  - A Disc is the one shape shown to keep EmissionDirection (c5).
  - Solids: Ring and Disc map to Disc; Cylinder to Cylinder; Sphere to Sphere.
  - For an undirected emitter, the engine's "away from the shape's centre" direction does not matter.
- **Flat** = directed, or `Solids[board] == "Disc"`.
  - Flat Size: (S.X, `Volume.Thin`, S.Z), with Thin = 0.05.
  - Otherwise: (S.X, max(S.Y, Thin), S.Z).
- **ShapePartial:**
  - engine Disc: `Volume.RingInner` (0.8) for a Ring, else 0;
  - otherwise 1.
  - Disc's ShapePartial is the inner-radius share, and the engine default of 1 would emit from the rim only. So 0 is set explicitly.
- **Lift:** S.Y / 2 for a Cylinder, else 0.
  - The template Attachment marks a cylinder's base. Every mix cylinder sits at y <= 0.5 with a height of 1-5, so centring it would sink up to 2.5 studs of volume under the floor.
- **ShapeStyle** `Volume.Style` ("Volume") and **ShapeInOut** `Volume.InOut` ("Outward"), both set explicitly.

| Template | Emitter (attachment) | Board shape, y | Spread | Engine | Part Size | Partial | Lift | Centre above the soles |
|---|---|---|---|---|---|---|---|---|
| Fx_Aura_Ember | Fx_Spark (Spark_2) | Disc 3.2, y 0.3 | 15 | Disc | 3.2 x 0.05 x 3.2 | 0 | 0 | 0.3 |
| Fx_Aura_Fireflies | Fx_Mote (Mote_2) | Cylinder 4.4 x 4, y 0.5 | 180 | Cylinder | 4.4 x 4 x 4.4 | 1 | 2 | 2.5 (0.5-4.5) |
| Fx_Aura_Frost | Fx_Snow (Snow_2) | Disc 4.8, y 6.5, Bottom | 10 | Disc | 4.8 x 0.05 x 4.8 | 0 | 0 | 6.5 |
| Fx_Aura_Leaves | Fx_Leaf (Leaf_2) | Ring 3.8, y 0.3 | 30 | Disc | 3.8 x 0.05 x 3.8 | 0.8 (inner radius 1.52) | 0 | 0.3 |
| Fx_Aura_Void | Fx_Star (Star_2) | Disc 3.6, y 0.3 | 10 | Disc | 3.6 x 0.05 x 3.6 | 0 | 0 | 0.3 |
| Fx_WinFx_Beam | Fx_Spark (Spark_2) | Cylinder 2.8 x 1, y 0.3 | 8 | Disc | 2.8 x 0.05 x 2.8 | 0 | 0.5 | 0.8 |
| Fx_WinFx_Beam | Fx_Star (Star_3) | Cylinder 3.2 x 1, y 6 | 180 | Cylinder | 3.2 x 1 x 3.2 | 1 | 0.5 | 6.5 |
| Fx_WinFx_Confetti | Fx_Confetti x3 (Confetti_1-3) | Disc 7, y 12, Bottom | 20 | Disc | 7 x 0.05 x 7 | 0 | 0 | 12 |
| Fx_WinFx_Gold | Fx_Spark (Spark_2) | Cylinder 4 x 5, y 0.5 | 180 | Cylinder | 4 x 5 x 4 | 1 | 2.5 | 3 |
| Fx_WinFx_Starfall | Fx_Star (Star_2) | Disc 8, y 13, Bottom | 10 | Disc | 8 x 0.05 x 8 | 0 | 0 | 13 |
| Fx_WinFx_Starfall | Fx_Spark (Spark_3) | Cylinder 3.6 x 5, y 0.5 | 180 | Cylinder | 3.6 x 5 x 3.6 | 1 | 2.5 | 3 |

Points that stay points:
- Fx_WinFx_Gold's Coin_1 (Disc 1.2): its coins leave at 16-20 studs/s.
- Fx_WinFx_Fireworks: it has no Shape rows.
- Every aura ring and item emitter: they carry no Shape.

Joiners: 5 aura, 8 WinFx (Beam 2, Confetti 3, Gold 1, Starfall 2). The table is the reviewer's expectation only: the code computes every plan from the live attributes and hard-codes nothing.

### D3. The volume part
- **Created by** CosmeticFx's `cloneAttachment` and nothing else. Its callers:
  - `attach`: town and room entries;
  - `playWinOn`: WinFx shots and previews, including the chest reveal's.
- **Every holder Attachment is still created** at its frame, even when all its emitters move. The volume's anchor is that holder.
- **Properties:**
  - `Name = Prefix .. "Volume_" .. <template Attachment name>` (for example `CosFx_Volume_Leaf_2`);
  - `Anchored = true`, `CanCollide = false`, `CanTouch = false`, `CanQuery = false`, `CastShadow = false`;
  - `Massless = true` (no effect while anchored; it stays inert if anything ever unanchors it);
  - `Transparency = 1`, `Archivable = false`;
  - `Size = plan.Size`, `CFrame = parent.CFrame * frame * CFrame.new(0, plan.Lift, 0)`, set before any Emit;
  - Parent: the client Folder `Workspace.CosFx_Volumes` (`Prefix .. Volume.Folder`, Archivable false). CosmeticFx.Init creates it once when running, and `volumeFolder()` recreates it if it is gone.
- **Its emitter:**
  - `cloneEmitter(source)`, which includes the SizeScale step and the cause-1 OrientedMinSpeed step;
  - then Shape, ShapePartial, ShapeStyle and ShapeInOut from the plan;
  - the template's own LockedToPart (true on the aura motes), so live motes ride the part.
- **Following the character:** one `followVolumes()` call per Heartbeat in `step()`, after `orbitAll`.
  - It collects every town entry's, room entry's and shot's volumes whose Part and anchor both have a Parent.
  - It writes `anchor.WorldCFrame * Lift` through one `workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)`, reusing two module arrays.
  - No weld, because:
    1. A weld joins the part into the local player's physics assembly, or into a remote player's interpolated assembly.
    2. A welded part outside the character orphans and falls when the character goes; inside the character, every character-wide loop and clone sees it.
    3. The anchor Attachment already follows for free everywhere: Workspace characters, the room clone under the camera, the chest-reveal rig and anchored fixture rigs.
    4. One Heartbeat runs it all, by the house rule.
- **Destroyed by:**
  - `destroyHolders`, which destroys `entry.Volumes` parts with the holders and clears the list. That covers Off past DetachSeconds, a host gone (scan), an id, template, worn piece or part change, `dropAll` on switch-off, `_ClearFixtures` and `clearRoomEntries`.
  - `endShot`, because the parts are in `shot.Instances`. That covers WinFx ends, previews and ClearPreview.
  - `attached(entry)` also needs every volume Part parented.
- **Crouch:** it moves joints, never the root, so the anchor and the volume stay on the soles.
- **Scale:** no character in the game is scaled (no ScaleTo on a character anywhere in the mirror). Volumes follow the attachments' rule:
  - template studs, unscaled, on `feetOf`'s frame (which already carries GetScale for the soles);
  - scaling effects with characters would be a later, separate decision.
- **The room clone:**
  - The clone's aura (SyncPreview) and WinFx previews get holders on the clone's root (under the camera) and volumes in the Folder that follow them.
  - RigPreview.CloneForStage and RigPreview.Clone never copy a volume (it is no character descendant), so `Strip(clone)` and portraits are unaffected.
  - ClearPreview removes them; WardrobeStage's KeepFx break keeps them (mark 11's control).
- **Fixture rigs (FxProbe):** they go through the same scan, so they get volumes. `_ClearFixtures` destroys those volumes. If a rig is destroyed without that call, the next scan drops its host within 0.25 s.
- **Remote characters:** handled the same way. A respawn makes a new Model, so the scan drops the old entry and its volume.
- **Switch-off:** with `KitAssets.Enabled()` false, `dropAll` removes every volume, and no new one is made, because attach is never reached. With Theme.KitArt off at load (every live client), Init returns early, so there is no Folder and no part.

### D4. What players see
- **Leaf Swirl:** leaves rise from a ring 1.52-1.9 studs out, round the legs.
- **Void and Hearth Glow:** stars and sparks rise from a 3.6 or 3.2 stud disc at the feet.
- **Fireflies:** they drift through a 4.4 stud column from the ankles to above the head.
- **Frost Ring:** snow falls from a 4.8 stud disc above the head, round the body.
- **Win effects:**
  - Confetti and the Starfall stars fall across a 7-8 stud area over the winner.
  - Gold and Starfall sparkles fill a column round the body.
  - Victory Beam's sparks rise from a 2.8 stud ring at the feet.
- About 10-25% of the motes still spawn inside the body's 2 x 1 stud footprint (the discs are full discs, as the board drew them). The ring and the rising motes carry the look.

### D5. Cost at the ledger's worst crowd (24 hub wearers, D3 of the budgets document)
- **Client parts:** 24. Every aura in range is attached (3 Full, 21 Min), each aura template has exactly one joiner, and items and streams have none.
  - At MaxCrowd: 49.
  - In a match: at most 3 (one WinFx; Confetti has 3 joiners).
  - In the room: at most 4 (the clone's aura plus one WinFx preview).
  - All anchored, never replicated, Transparency 1 (so no geometry is drawn), with no collision, touch, query or shadow.
  - CPU: one BulkMoveTo of at most 24 CFrames a frame.
- **Ledger:** unchanged.
  - No emitter, rate, lifetime, tier or burst changes, so TemplateLive, every FxLive, CosFx.Allocate, SceneSum, MaxCrowd and FxHarness's BUDGETS, MIN, CROWD and MAXCROWD tables are unchanged.
  - A volume changes where a mote spawns, not how many there are.
- **Particles:** the same count. The 6-8 motes per aura the ledger already counted are now visible instead of inside the body.

### D6. Which shape rows join
- **WinFx joins.**
  - It sits on the same Feet frame and the same `cloneAttachment` path as auras.
  - The winner's body hides the Gold and Starfall sparkle cylinders (0.5-5.5 studs up), and a point turns the 7-8 stud Confetti and Starfall showers into one thin stream above the head.
  - Cost: at most 3 parts per client, no ledger change.
- **KillFx does not join:**
  - its shapes are small: all 2.8 or under, and 15 of 20 are 2 or under;
  - they are fast bursts (8-19 studs/s) that leave the origin at once;
  - the holders are world-space Terrain Attachments with no part, so a volume would cost an extra part per emitter per kill;
  - they already draw (Thunderclap's bolt at level 14; the kill rings with cause 1).
- **Trail streams do not join:** they are Sphere 1-1.6 on the trail anchor, under MinExtent, not a Volume slot, and Bubbles already reads.

### D7. Cause 3: option (b) for the leads, gated by a proof
**Why not (a), accept.** Automatic is most players' graphics setting, and a slow device sits at a low automatic level. There, at about a tenth of the rate:
- the Min tier (a ring at 0.25/s, 1 live) shows one ring every 40 s;
- a Legendary accent (0.35/s) shows one card every 29 s.

So Aiden's 2026-11-18 decision, that everyone in range shows at least the lead, would silently fail on most phones. Bought or won Legendary hats would show nothing, which is the retake's #2 picture.

**Why not (c).**
- Raising the slow rates overfills at full quality (the diag's own rejection).
- A frame-rate proxy that switches the ledger to its low-end path does not stop the engine thinning, and it makes every Studio reading depend on Studio's focus.
- Drawing the ring as geometry (a decal on a part) is a new look and a re-freeze, and item bodies cannot be geometry.

**Why (b) for the leads only.** A lead is at most 2 live particles per effect, and it carries the effect's identity: the aura's 5-stud ground ring, the Mythic body, the Legendary accent. Driving it makes reality match the counts the ledger and D5 already approved for most phones.
- Motes, signatures, details and streams are density, not identity. They keep the engine's Rate path and thin on slow devices; accepted.
- KillFx and WinFx are already Emit bursts, so a P-EMIT pass also proves they never thin.

**The cost (worst town, normal path, worst rows):**
- driven lead cards: about 57 live (auras 3 x 2 + 21 x 1; items 7 x 1.92 + 17 x 0.96), which is D5's large-card figure;
- engine thinning at level 1 today: about 6;
- Emit calls: about 16 a second (rings 6.75, item leads 9.3);
- low-end path: about 47 lead cards.

These cards are inside the caps (the ledger counts them already). On a slow phone they draw the same as on a fast one. That is a new frame cost on slow devices, a lever, and an Aiden ask.

**If P-EMIT fails:** no Lead rows, no driver, no RateLeads break and no lead readings are prepared. R2-S11-QUALITYTHIN closes as "accepted (a)", with a note to Aiden.

### D8. The lead driver (amends F2 D1: the tiers' rates are unchanged; how a lead emits changes)
- **A driven row:** at attach, `Driven = CosFx.IsLead(source) and Lead.Driven[entry.Kind] == true`. Kinds: Aura (the `AuraRing_` lead) and Item (Role Body or Accent).
- **applyRates for a driven row** (unless `breaks.RateLeads`):
  1. Compute `rate` exactly as today: Full, Quiet, Min (MinRate), low-end, flash mute. Leads never flash.
  2. If `row.DrivenRate <= 0 and rate > 0`, set `row.Carry = Lead.MaxCarry` (1), so the first card comes at once. This replaces the unbuilt item-body prewarm.
  3. Set `row.DrivenRate = rate`, `Emitter:SetAttribute(Lead.RateAttribute, rate)` ("DrivenRate"), `Emitter.Rate = 0` and `Emitter.Enabled = rate > 0`.
  - A tier change keeps Carry, so nothing bunches.
- **driveLeads(dt)**, in `step()`, for every town and room entry. `dt` is `now - lastStep` (0 on the first step). For each driven row with `DrivenRate > 0` and a parented emitter:
  1. `Carry = math.min(Carry + DrivenRate * dt, Lead.MaxCarry)`.
  2. When `Carry >= 1`: `Emitter:Emit(1)`, `Carry -= 1`, and count it (`entry.LeadEmits`, and the module's `leadEmits`).
  - The clamp means no hitch, sleep or catch-up ever fires more than one card at once.
- **Not driven:** shots (already bursts) and every non-lead emitter (the Rate path, as today).
- **Studio `_Break("RateLeads", on)`:** today's path (Rate = the tier rate, attribute nil, no Emit). It is the control and P-EMIT's "A" side.
- **Lever:** `Lead.Driven.Aura` / `.Item` set to false returns that kind to the Rate path. It is a Theme row, so it needs a publish once live.

### D9. The ledger and driven leads
The ledger is unchanged. A driven lead counts its tier rate x Lifetime.Max (TemplateLive), which is the steady state the clock produces, so Allocate, SceneSum, MaxCrowd, the hold, the flash pass and `Debug().live` (`entryLive`) are untouched.

What changes is only how exact the count is. For leads it now matches what any device draws; for Rate emitters it stays an upper bound on a throttled device. Two Debug readings change:
- `Debug().largeCards` reads the driven rate (`DrivenRate`) for leads;
- `emittersOn` still counts `Enabled` (a driven lead is Enabled while its rate is above 0).

### D10. P-EMIT: the proof that Emit ignores the graphics level (before any (b) code is prepared)
**Runs:** luau-scripter, in diagnosis mode as in the diag, in one play session in the hub.
- DevPlayLock claimed, no game in front, the display awake.
- A client chunk in the scratchpad (`s11-leadproof/lead-proof.client.luau`, plus a removal chunk). Nothing is written to Studio scripts.

**Setup** (client-only, on your HumanoidRootPart). Two Attachments, `LeadProof_Rate` at root * (-3, -3, -1) and `LeadProof_Emit` at root * (3, -3, -1). Each holds a clone of `Assets.Fx.Cos.Fx_Aura_Frost.Snow_2.Fx_Snow` (a white sprite) set to:

| Property | Value |
|---|---|
| Size | 0.6 |
| Transparency | 0 |
| LightEmission | 0 |
| Lifetime | 2.5 |
| Speed | 4 |
| SpreadAngle | (0, 0) |
| EmissionDirection | Top |
| Acceleration, Drag, Rotation, RotSpeed | 0 |
| LockedToPart | true |

- **A (the control):** Color #FF00FF, Rate 4, Enabled true.
- **B:** Color #FFFF00, Rate 0, driven at 4/s by a Heartbeat connection running D8's algorithm (carry, MaxCarry 1).
- At full quality each column holds 10 cards, 1 stud apart.
- Camera: a client RenderStep binding, `LeadProofCam` (Scriptable), from root * (0, 2, -14) looking at root * (0, 2, 0).

**Capture:**
- PrintWindow bursts (bcap.ps1 copy, BOM kept).
- At least 30 stills per leg over at least 8 s, starting at least 3 s after install or after the level settles.
- Each still logged as in D11.

**Legs:**
- **L10:** AutoFRMLevel >= 10 and RenderStepped >= 40/s, both reads.
- **L1:** AutoFRMLevel <= 2, both reads. Studio reaches it when its window sits behind another window, about 15/s.

The level is observed, never set. No Rendering, QualityLevel or EditQualityLevel write. No computer use on Studio. Take whichever leg the level gives first, then wait for the other.

**Count:** a scratch Python script (run with `-I`) counts connected components of at least 12 px:
- left half, magenta (R >= 180, G <= 90, B >= 180);
- right half, yellow (R >= 180, G >= 180, B <= 90).

Medians per leg.

**Verdict:**

| Verdict | Condition | Consequence |
|---|---|---|
| PASS | L10: A and B medians each 7-13. L1: A median <= 0.35 x A(L10) (the throttle was on, so the control failed first) and B median >= 0.7 x B(L10) | (b) is prepared |
| FAIL | B thinned like A | (a) |
| NOT TAKEN | L1 not reached within 10 minutes, or A not thinned in L1 | (b) waits, QUALITYTHIN stays open (MEDIUM) |

**Report:** `reports/v1/luau-scripter-s11-leadproof.md`, with the line `LEAD PROOF: PASS | FAIL | NOT TAKEN`, the per-frame counts and the level log.

**End state:** helpers removed (`LeadProof_*` 0 left), the binding unbound, DevPlayLock cleared, play stopped.

### D11. Valid look stills (process, Game Master and experience-designer)
- **Log every still:** a line in `<capture folder>/stills.jsonl` with these fields:

  | Field | Meaning |
  |---|---|
  | `file` | the still's file name |
  | `unixMs` | its time |
  | `level`, `levelAfter` | `settings().Rendering.AutoFRMLevel`, read through execute_luau on the Client within 2 s before and after the burst |
  | `renderPerSec`, `heartbeatPerSec` | from a client counter over 1 s |
  | `viewport` | the viewport size |
  | `quality` | QualityLevel, EditQualityLevel and SavedQualityLevel, read only |

- **Valid:** both `level` and `levelAfter` >= 10, `renderPerSec` >= 40, the viewport larger than 1x1, and at least 4 s after the wear (motes fill within their 3 s life).
  - Why 10: the throttle is about Rate x level / 10, so level 10 and above is unthinned.
  - Why 40: the automatic level tracks the frame rate (46-47/s read 13-14; 15/s read 1), and the level can lag the frame rate (it read 4 at boot at 46/s).
- **An invalid still** is labelled "level n, m fps: not judged" and retaken; it never goes on a verdict page.
- **Exception:** stills labelled as a slow-device sample (D12 item 8, P-EMIT's L1 leg) are judged only for what their label claims.

### D12. Retake part 2 (after the apply and C134 12/12; valid stills only, one 1 s burst per effect for direction)
Town:
1. **Auras 12-16** (Fireflies, Leaf Swirl, Frost Ring, Hearth Glow, Void Ring) at the feet on Terrace_Top:
   - the flat ring round the feet (cause 1);
   - motes round the body, not inside it (cause 2);
   - the motion as the board shows: rising leaves, stars and sparks; drifting fireflies; snow falling round the body.
2. **Frost Ring on the Shop's Carpet_Gold:** the coplanar flicker judgement (reviewer #5).
3. **Re-film R2-S11-ITEMBODY:** 24 Meteor Shower's band, 25 Starwell's well, 26 Gilded Gleam, 27 Lantern Drift.

Room:

4. Trail laps of 1 Soap Bubbles, 2 Snow Flurry, 3 Blossom and 5 Storm.
5. 11 Starburst at the post beside a Pumpkin Pop still, both kill rings drawing (cause 1).
6. Thunderclap frame-step (R7). A client watcher sets the burst's emitters' TimeScale to 0 about 45 ms after its `CosFx_Kill_` set appears, takes a still, then sets TimeScale back to 1.
7. Win effects on the clone (WinFx chip, one tap each), because their volumes changed: Confetti Shower, Gold Rush, Victory Beam and Starfall Crown (Fireworks is unchanged).

Only if (b) shipped:

8. A slow-device pair, Void Ring and Starwell at level 2 or below, labelled "slow phone (level n)": the ring and the well present, the motes thinned.

### Sources (engine facts used)
- [Particle emitters guide](https://create.roblox.com/docs/effects/particle-emitters): BasePart vs Attachment emission; Sphere and Cylinder do not display correctly on an Attachment; ShapeStyle, ShapeInOut and ShapePartial; graphics settings change particle quality.
- [ParticleEmitter reference (creator-docs source)](https://raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/reference/engine/classes/ParticleEmitter.yaml): ShapePartial per shape (Disc: the inner-radius share, 0 closed, 1 the rim; Cylinder: the top radius; Sphere: the hemisphere angle).
- [New Procedural Particle Emitter Shapes (DevForum)](https://devforum.roblox.com/t/new-procedural-particle-emitter-shapes/1517642): shape size from the parent's bounding box; Outward is "away from the shape's center".
- The diag's DevForum sources on the throttle and Emit, listed in luau-scripter-s11-auradraw-diag.md.

## Script Modifications
One write per file, on top of cause 1's prepared revision (scratchpad s11-auradraw\new\: Theme and CosmeticFx), so Theme and CosmeticFx each take one combined write. Items marked (b) are prepared only on a P-EMIT PASS. Read every Studio source first.

**Theme** (src-mirror/ReplicatedStorage/Shared/Theme.luau)
- CURRENTLY:
  - `Fx.Cos` has no Volume or Lead rows;
  - cause 1 adds `OrientedMinSpeed = 0.01` (prepared).
- CHANGE, inside the frozen literal; the switch lines are untouched:

```lua
-- R2-S11-MOTEPOINT: an Aura or WinFx emitter whose Shape attribute (the board's emission volume) is at least
-- MinExtent across emits from an invisible, anchored client part in Workspace.<Prefix .. Folder>, moved each
-- Heartbeat onto the world frame of the holder Attachment it replaces. Directed emitters (spread under
-- UndirectedSpread) take DirectedShape, the shape that keeps EmissionDirection; the rest keep their solid.
Volume = {
	Folder = "Volumes",
	Slots = { Aura = true, WinFx = true } :: { [string]: boolean },
	MinExtent = 2.5, -- studs: a narrower volume sits inside the body (about 2 wide) and stays a point
	UndirectedSpread = 90, -- degrees: at or above, the emitter has no direction to keep
	DirectedShape = "Disc", -- Enum.ParticleEmitterShape name (lever: "Box")
	Solids = { Ring = "Disc", Disc = "Disc", Cylinder = "Cylinder", Sphere = "Sphere" } :: { [string]: string },
	RingInner = 0.8, -- a Ring's inner radius share (ShapePartial)
	Thin = 0.05, -- studs: a flat volume's height
	Style = "Volume", -- Enum.ParticleEmitterShapeStyle name
	InOut = "Outward", -- Enum.ParticleEmitterShapeInOut name
},
-- (b) R2-S11-QUALITYTHIN: a lead (CosFx.IsLead) of these kinds is emitted by CosmeticFx's Heartbeat clock with
-- Emit(1) at its tier rate (Rate 0), so the graphics level never thins it; the rest keep the engine's Rate.
Lead = {
	Driven = { Aura = true, Item = true } :: { [string]: boolean },
	MaxCarry = 1, -- the most cards one clock step fires; a lead leaving rate 0 starts here (its first card at once)
	RateAttribute = "DrivenRate", -- on the cloned emitter: the rate the clock runs it at
},
```

- READS: none (data).
- EDGE CASES: inert with the switch off. No other row changes.

**CosFx** (src-mirror/ReplicatedStorage/Shared/CosFx.luau)
- CURRENTLY: no reader of Shape or ShapeSize; Validate has no volume rules.
- CHANGE:
  1. `export type VolumePlan = { Shape: Enum.ParticleEmitterShape, Partial: number, Size: Vector3, Lift: number, Flat: boolean }`.
  2. `CosFx.Volume(emitter: Instance, slot: string): VolumePlan?`, exactly D2.
     - It returns nil (a point) when the slot is not a Volume slot, the Shape is missing or unknown, ShapeSize is not a Vector3, or the extent is under MinExtent.
     - Pure: no yield, no throw.
  3. Validate, inside `templateFaults`, a new `volumeFaults(template, want, add)`:
     - **V1:** every `Shape` attribute is a key of `Volume.Solids`, and `ShapeSize` is a Vector3 with X > 0, Z > 0, |X - Z| <= 0.001 and Y >= 0.
     - **V2:** no lead joins a volume (`IsLead(e)` and `Volume(e, want.Slot) ~= nil` is a fault). The ring stays on its floor Attachment, so Min and the driver keep it there.
     - **V3:** every joiner's volume bottom is at or above its Feet plane: `attachment.Position.Y + plan.Lift - plan.Size.Y / 2 >= -Volume.Thin`.
  4. A new `volumeRowFaults(add)`, called once by the full Validate (not for a fixture root): `DirectedShape`, every `Solids` value, `Style` and `InOut` name an existing Enum item (each lookup under pcall).
  5. Header lines for Volume and the rules.
- READS: Theme.Fx.Cos.Volume.
- EDGE CASES: today's 34 templates give 0 faults (D2's table); the fixture with `Shape = "Torus"` gives V1.

**CosmeticFx** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/CosmeticFx.luau)
- CURRENTLY:
  - every emitter sits on a holder Attachment and runs on the engine's Rate;
  - `destroyHolders` clears Attachments;
  - `cloneAttachment(source, parent, frame, name)` parents the emitters, then the holder.
- CHANGE:
  1. **Types:** `Volume = { Part: BasePart, Anchor: Attachment, Lift: CFrame }`. Entry gains `Volumes: { Volume }` and `LeadEmits: number`. Shot gains `Volumes: { Volume }`. The Emitter row gains `Driven: boolean`, `DrivenRate: number` and `Carry: number` (b).
  2. **Locals:**
     - `VOLUME = COS_FX.Volume`, `LEAD = COS_FX.Lead` (b);
     - `NAME_VOLUME = PREFIX .. "Volume_"`, `FOLDER_NAME = PREFIX .. VOLUME.Folder`;
     - `SLOT_OF = { Aura = "Aura", Stream = "DropTrail", Item = "ItemFx" }`;
     - reused arrays `followParts` and `followFrames`;
     - `leadEmits = 0`, `lastStep: number? = nil`;
     - `BREAKS` gains `PointMotes` and `RateLeads` (b).
  3. **`volumeFolder()`:** the `FOLDER_NAME` Folder under workspace, made if missing (Archivable false). Init calls it once after `running = true`.
  4. **`cloneAttachment(source, parent, frame, name, slot)`** returns `(holder, pairs, volumes)`.
     - The holder is made as today, for every template Attachment.
     - For each emitter child: `plan = if breaks.PointMotes then nil else CosFx.Volume(child, slot)`.
     - With a plan: `makeVolume` (D3 properties, first CFrame `parent.CFrame * frame * CFrame.new(0, plan.Lift, 0)`, parent `volumeFolder()`); the cloned emitter takes the plan's Shape and ShapePartial and the Style and InOut enums, and is parented to the part.
     - Without a plan: the emitter goes on the holder as today.
  5. **Callers:**
     - `attach` passes `SLOT_OF[entry.Kind]` and appends to `entry.Volumes`;
     - `playWinOn` passes "WinFx" and puts each volume's Part in `shot.Instances` and the volume in `shot.Volumes`;
     - `playKillAt` passes "KillFx" (never a plan).
  6. **Teardown:** `destroyHolders` also destroys `entry.Volumes`' parts and clears the list (and the Emitter rows, as today). `attached(entry)` also needs every volume Part parented.
  7. **`followVolumes()`** (D3) in `step()` after `orbitAll`; it skips an empty list.
  8. (b) **Lead driver:** attach sets `row.Driven`; applyRates per D8; `driveLeads(dt)` in `step()`; `step` keeps `lastStep`.
  9. **Debug additions:**
     - rows: `volumes` (count), `leadRate` (the driven row's DrivenRate or 0) (b) and `leadEmits` (b); shot rows: `volumes`;
     - top level: `volumes = { town, room, shots, folder }` (parented parts; the Folder's child count) and (b) `leads = { driven, emits, off = breaks.RateLeads == true }`;
     - `emitterReading` reads the driven rate for a lead's large-card live.
  10. **Studio only:**
      - `_Break` accepts PointMotes and RateLeads (b). On a change to either it calls `dropAll()` and sets `nextScan = 0`, so town entries reattach on the next scan (the `_SetFeet` precedent).
      - New `_HoldersOf(host: Model, kind: string): { Instance }`. For Aura, Stream and Item: the town entry's holders and volume parts, else the room entry's on that host. For WinFx: the newest playing shot whose Host is `host.Name`, its holder Attachments and volume parts. It returns `{}` when there is none.
  11. **Header:** volumes, the follow, the driver and the new Debug fields.
- READS: CosFx.Volume, CosFx.IsLead, Theme.Fx.Cos.Volume and .Lead, workspace:BulkMoveTo.
- EDGE CASES:
  - A volume whose anchor or Part is unparented is skipped by follow and destroyed with its entry within RankSeconds.
  - A tier change keeps Carry; leaving rate 0 fires the first card at once.
  - RateLeads and PointMotes restore today's behaviour exactly.
  - Low-end drives at the low-end rate.
  - Leads never flash, so the D6 pass is untouched.
  - Room entries are driven too, so the room and the chest reveal show leads at any level.
- INTERACTION: WardrobeStage, ChestCutscene, FxProbe, WardrobeProbe and LootProbe (Existing System Interactions).

**FxProbe** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/FxProbe.luau)
- CHANGE:
  1. **Helpers:**
     - `rateOf(e)`: the `Lead.RateAttribute` attribute if it is a number, else `e.Rate`.
     - ownAura, enabledEmitters (it now takes a kind), minOk and itemRates read `CosmeticFx._HoldersOf(host, kind)` instead of `prefixed(host, PREFIX .. kind)`.
     - minOk and itemRates compare rates through `rateOf`, and (b) require a lead's `e.Rate == 0`.
     - streamOf and flashEmitters are unchanged.
  2. **C134Aura, hub part, new sub-readings:** `volumes`, `follow` and (b) `lead`, with controls `PointMotes` and (b) `RateLeads`.
  3. **C134Caps:** at CONTROL_CROWD (24), `Debug().volumes.town` equals the joiners (`CosFx.Volume` over the template) summed over attached aura entries; the Min lead is read through minOk.
  4. **C134Items:** itemRates as in 1.
  5. **C134Off:** within AURA_OFF_SECONDS, `Debug().volumes` town, room and shots are 0 and the Folder has no child.
  6. **`resetAll`:** also `_Break("PointMotes", false)` and (b) `_Break("RateLeads", false)`.
  7. **Test constants** (not tunables):

     | Constant | Value |
     |---|---|
     | `VOLUME_RIGS` | { 6, 9, 12, 15, 18 } |
     | `FOLLOW_STEP` | 6 |
     | `FOLLOW_SLACK` | 0.01 |
     | `SIZE_SLACK` | 0.001 |
     | `LEAD_WINDOW` (b) | 6 |
     | `LEAD_SLACK` (b) | 1 |

  8. **Header:** the new readings.

**WardrobeProbe** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/WardrobeProbe.luau)
- CHANGE, in C134Room:
  - for each Aura card, `fx._HoldersOf(clone, "Aura")` holds exactly the row's planned volume (Shape, ShapePartial, Size within 0.001);
  - for each WinFx card, `fx._HoldersOf(clone, "WinFx")` holds exactly its template's joiners as planned (Confetti 3, Gold 1, Beam 2, Starfall 2, Fireworks 0);
  - (b) Head_PrismHalo's lead (the Corona, Role Body) on the clone has Rate 0 and DrivenRate equal to its RateFull;
  - on close, `fx.Debug().volumes.room == 0` and `.shots == 0`, beside today's readings.
  - Control unchanged: KeepFx keeps the room entries, so their volumes outlive the close.

**FxHarness** (src-mirror/ServerStorage/VoxelTest/FxHarness.luau)
- CHANGE, in rowsMark's control:
  - the fixture emitter also gets `SetAttribute("Shape", "Torus")`;
  - the control passes at `controlProblems >= 4`;
  - the text gains "volumes".
- Nothing else: BUDGETS, MIN, CROWD, MAXCROWD and CONTROL_NOLEDGER are unchanged (D5, D9), and the other marks judge the client evidence's ok and control.

**Unchanged:** CosFxService, Main, ClientMain, Net, MetaConfig, Wear, KitArt, WardrobeStage, ChestCutscene, LootProbe, world/43f, 43g and 48, make_fx_filing.py and every manifest. The script count stays 155; the digest changes.

## Data Flow and Config (new rows only)
**Remotes:** none new, and no payload change. CosmeticFx sends nothing. Schema v3 is unchanged.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Theme.Fx.Cos.OrientedMinSpeed (cause 1, prepared) | number | 0.01 | CosmeticFx cloneEmitter | velocity-oriented cards at Speed 0 never draw |
| ...Volume.Folder | string | "Volumes" | CosmeticFx | client Folder `Workspace.CosFx_Volumes` (Prefix rule) |
| ...Volume.Slots | set | { Aura, WinFx } | CosFx.Volume | body-anchored effects only (D6) |
| ...Volume.MinExtent | number | 2.5 | CosFx.Volume | narrower volumes sit inside the 2-stud body |
| ...Volume.UndirectedSpread | number | 90 | CosFx.Volume | spread 180 rows have no direction to keep |
| ...Volume.DirectedShape | string | "Disc" | CosFx.Volume, Validate | keeps EmissionDirection (c5); lever "Box" |
| ...Volume.Solids | map | Ring/Disc to Disc, Cylinder, Sphere | CosFx.Volume, Validate | the board's shape to the engine's |
| ...Volume.RingInner | number | 0.8 | CosFx.Volume | ring band 1.52-1.9 studs out, clear of the legs |
| ...Volume.Thin | number | 0.05 | CosFx.Volume, Validate | a flat volume's height |
| ...Volume.Style / .InOut | string | "Volume" / "Outward" | CosmeticFx | explicit engine defaults; levers |
| ...Lead.Driven (b) | set | { Aura, Item } | CosmeticFx | identity at any graphics level; per-kind lever |
| ...Lead.MaxCarry (b) | number | 1 | CosmeticFx | at most one card a step; first card at once |
| ...Lead.RateAttribute (b) | string | "DrivenRate" | CosmeticFx, FxProbe, WardrobeProbe | the driven rate, readable on the clone |

**Studio-only overrides:**
- `CosmeticFx._Break("PointMotes" | "RateLeads", on)`;
- `CosmeticFx._HoldersOf(host, kind)`.
- All assert `Config.IsStudio`; nil or false resets.

## Checks (C134, 12 marks; FxMarks = 12 stays the K3b precondition)
FxMarks stays 12. Every new reading belongs to the mark that owns its system, and each mark keeps a control that fails first.

| # | Mark | Change | Control (must fail first) |
|---|---|---|---|
| 1 | Rows | `CosFx.Validate()` 0 with V1-V3 and the Volume row check | the Fx_KillFx_Leaves fixture also carries `Shape = "Torus"`: at least 4 problems (was 3) |
| 2 | Caps | at 24: `Debug().volumes.town` equals the attached auras' joiners. (b) each Min entry's one enabled emitter is its lead with Rate 0 and DrivenRate = MinRate | unchanged: `_SetLedger(false)` 200.38 > 120 and the 24-rig live over the cap; then NoFlashGuard |
| 3-7 | Trail, KillRange, KillRate, KillWho, KillClient | unchanged | unchanged |
| 8 | Aura | see the C134Aura breakdown below | fails only when all four parts do: `_SetFeet(3.4)`; `_Break("AuraInMatch")`; `_Break("PointMotes")` (rig 1 has no volume part, and its mote emitter's parent is an Attachment); (b) `_Break("RateLeads")` (your ring reads Rate 0.5 and DrivenRate nil) |
| 9 | WinFx | unchanged (mark 11 proves the win volumes on every row) | unchanged |
| 10 | Items | rates through `rateOf`. (b) every Full or Quiet item's lead has Rate 0 and DrivenRate = RateFull or RateQuiet (x 0.5 on low-end); the other emitters' Rate as today | unchanged: ItemFullEveryone |
| 11 | Room | Aura and WinFx cards carry their planned volumes; (b) Head_PrismHalo's lead is driven; after close `volumes.room` and `.shots` are 0 | unchanged: KeepFx (previews and their volumes outlive the close) |
| 12 | SwitchOff | within 1 s every `Debug().volumes` count is 0 and the Folder is empty; `newInstances` is 0 as today | unchanged |

C134Aura (mark 8), hub part:

| Sub-reading | Passes when |
|---|---|
| feet | unchanged, and still passes because every holder is kept |
| volumes | each of the 5 aura rows on a fixture rig at 6-18 studs: exactly 1 volume Part, outside any Model, in `Workspace.CosFx_Volumes`; anchored; CanCollide, CanTouch, CanQuery and CastShadow false; Transparency 1; named `CosFx_Volume_<attachment>`; one emitter whose Shape, ShapePartial (within 0.001), ShapeStyle and ShapeInOut equal `CosFx.Volume`'s; Size within 0.001; position within 0.01 of `rootCFrame * (0, -RootCenterY, 0) * source.CFrame * (0, Lift, 0)` |
| follow | rig 1 moved 6 studs with PivotTo: after 2 Heartbeats its volume is within 0.01 of the new spot |
| lead (b) | your ring has Rate 0, DrivenRate 0.5 and is Enabled; its `leadEmits` rise by 3 ± 1 over 6 s |
| tiers, Min rigs, 61 Off | as F2, through `_HoldersOf` and `rateOf` |

C134Aura's match and back parts are as F2, with "no aura emitter enabled" counted through `_HoldersOf`, so volume emitters count.

**Reruns:**
- C133 (13/13), C135 (12/12: the chest reveal now shows volumes and driven leads), C152 (10/10), C153 (7/7), C130 (8/8).
- roblox-playtester:
  - Test 6: 34 templates; Validate 0.
  - Test 7 scenes 1, 2 and 4: GraphicsTexture <= 150 MB (no texture change); `Debug().live` within the cap.
  - Test 8.
- world/48 is not rerun: no template changed.

## Existing System Interactions
- **CosmeticFx's ledger, hold, attach spread and flash pass:** unchanged. Rates, tiers and costs are identical; only where motes spawn (volumes) and how leads emit (b) change.
- **CosFx:** Allocate, SceneSum, MaxCrowd, TemplateLive, TemplateFlashes, IsLead and Pick are unchanged. Volume is new and Validate gains V1-V3.
- **WardrobeStage:** code unchanged.
  - The clone's aura and WinFx previews get holders on the clone's root and volumes in the Folder.
  - `Strip(clone)` never meets a volume.
  - Leave's ClearPreview destroys them; the KeepFx break keeps them (mark 11's control).
- **ChestCutscene and LootProbe (Slice 12):** code unchanged.
  - The reveal's Aura (SyncPreview) and WinFx (PlayPreview) get volumes and driven leads.
  - The reveal's ClearPreview removes them.
  - fxCount's prefixed holders are unchanged.
  - LootProbe's "no CosFx_ on Terrain or the stage" does not see the Folder; mark 11 proves that shared clean-up path. C135 rerun.
- **RigPreview.Clone and CloneForStage:** volumes are no character descendants, so portraits and the stage clone never copy one.
- **Character-wide code:** AnimationPlayer cull, CharacterSkin, InteriorFade, ViewModel, camera occlusion, mouse picking and Interact never meet a volume (outside every character; CanQuery false; Transparency 1).
- **CosFxService (server):** unchanged. KillFx_Play and WinFx_Play payloads and checks are as Slice 11.
- **KitArt, KitAssets, 43f/43g, 48/48g, make_fx_filing.py, the manifests and frozen.json:** unchanged. No template, hash or upload change. The Shape and ShapeSize attributes the filer writes are now read.
- **D6 photosensitivity:** at most 3 flashes a second stays.
  - Leads never flash (Validate).
  - The driver fires leads only.
  - Volumes move spawn points only.
  - KillFx and WinFx flash counts are unchanged.
- **The item-body prewarm handoff (F2):** covered by the driver's first card, which fires when a lead leaves rate 0 (b).
- **RewardFx.IsLowEnd and R-B:** unchanged. The touch-plus-Automatic lever is still available.
- **Foreman:**
  - R1-R3: no remote;
  - E1-E5: no money or data code;
  - C3: no asset id;
  - S2: quiet (StatsService untouched).
- **Publish safety:** every path runs only behind Theme.KitArt (KIT_ART_ENABLED = IS_STUDIO) and `KitAssets.Enabled()`. With the switch off, Init returns before the Folder, so no part, no Emit and no follow exist. The probes and harness are Studio-only.
- **R2-S11-AURAFEET:** closes on C134Aura `real.feet` 0/0 with its 0.15/0.15 control, read in this session.

## Build Order
Rules: each save is publish-safe; no "PASS" or "ready" line is written before a step ends; no play session runs while a game is in front; Studio's rendering settings are never written.
0. **P-EMIT** (D10): luau-scripter in one short play session, about 10 minutes, display awake. It writes `luau-scripter-s11-leadproof.md` with `LEAD PROOF:`.
1. **luau-scripter prepares offline** on cause 1's revision (s11-auradraw\new\):
   - Theme, CosFx, CosmeticFx, FxProbe, WardrobeProbe and FxHarness.
   - The (b) parts only on PASS.
   - Gate-clean on a copy (StyLua --check, Selene, mirror-gate 0 findings), with bytes, djb2 and lines per file.
2. **luau-reviewer**, with this focus:
   - volumes never parented under a character, created only through cloneAttachment and destroyed on every teardown path (destroyHolders, endShot, dropAll, ClearPreview, `_ClearFixtures`);
   - the first CFrame is set before the first Emit;
   - follow skips unparented anchors;
   - (b): Carry clamped at MaxCarry; Rate 0 with DrivenRate on driven leads only; RateLeads exactly restores today's path; no shot driven;
   - Validate V1-V3 and the row check;
   - the FxProbe readers' switch to `_HoldersOf` and `rateOf`;
   - strict types.
   Loop until VERDICT: PASS.
3. **Apply in Edit** (DevPlayLock nil):
   - one write per file, in the order Theme, CosFx, CosmeticFx, FxProbe, WardrobeProbe, FxHarness;
   - each read back by bytes and djb2 against the reviewed copy;
   - mirror and mirror-gate (0 findings). Scripts stay 155.
4. **One session** (display awake, no game in front; merged with ask 89's if it is still open):
   - the walkthrough below (C134 12/12);
   - the reruns;
   - Tests 6, 7 (scenes 1, 2, 4) and 8;
   - computer-player's room steps by real input;
   - then retake part 2 (D12) with stills.jsonl (D11).
5. **Record:**
   - R2-S11-RINGSPEED, R2-S11-MOTEPOINT and (b) R2-S11-QUALITYTHIN close on C134 12/12 and the retake stills; R2-S11-AURADRAW and R2-S11-AURAFEET close with them.
   - On FAIL or NOT TAKEN, QUALITYTHIN stays open (a or waiting).
   - Aiden: the save (with ask 88), then the retake page.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace saved (actual 2012) | +0 | nothing saved |
| Run time, town | up to 24 (49 at MaxCrowd) | one anchored, invisible volume per attached aura; client-only |
| Run time, match | up to 3 | one WinFx playing (Confetti's 3 joiners) |
| Run time, room or chest reveal | up to 4 | the clone's or rig's aura (1) plus one WinFx preview (up to 3) |
| ServerStorage.KitArt.Fx | +0 | templates unchanged |
| Scripts | 155 to 155 | no new script |

Total Workspace: 2012 of 5000; reserve 2988.

## PLAY-TEST WALKTHROUGH
**Goal:** in Studio, after the one apply (causes 1, 2 and (b) 3):
- every aura mote and win shower emits from its volume round the body;
- (b) every aura ring and item lead is fired by the clock at its tier rate;
- C134 still holds 12/12 within the caps, with nothing left behind.

**Proof:**
- `ServerStorage.VoxelTest` attribute `FxMarks` = 12, read with execute_luau, datamodel "Server", within 10 s of `check C134`: `return game:GetService("ServerStorage").VoxelTest:GetAttribute("FxMarks")`.
- The evidence reads `controls=12/12 failed as expected`.
- C134Aura's evidence shows `real.volumes` ok for all 5 rows, `real.follow.ok`, and (b) `real.lead` emits within 3 ± 1.
- FxMarks is set only by FxHarness.

**Controls:** as in the Slice 11 and F2 walkthroughs.
- Keys: W, LeftControl, E at the HubStation Locker, Q closes a panel.
- Left clicks on `PlayerGui.HubPanels.LockerPanel.WardrobeList.Groups.EffectsTab`, `...Sections.KillFxChip` / `AuraChip` / `WinFxChip` / `DropTrailChip`, `...CardGrid.ItemCard_<Id>`, `...ActionBar.MainButton` and `...LockerPanel.StageControls.CloseButton`.
- Harness (Server): `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("<cmd>", {})`.
- Probes (Client): `game.Players.LocalPlayer.PlayerScripts.Controllers.FxProbe.Run:Invoke("<id>")`, then Server `call:Invoke("clientEvidence", { id = id, json = <string> })`.

**Hazards per zone:**
- Workspace.Map (the town): none.
- The t134Match arena: the bot is passive, so dying there is not expected; rerun t134Match if it happens.
- The dressing room: none.

**Steps:**
1. **Edit:** `get_studio_state` is Edit; DevPlayLock nil; no game in front; scripts 155 and the post-apply digest; no FxProbeRigs; AgentHelpers installed.
2. **start_stop_play.** Expect Server and Client and `ProfileLoaded` true within 30 s, with no `[CosmeticFx]` warning. On the Client, `workspace:FindFirstChild("CosFx_Volumes")` is a Folder.
3. **Server `t134Begin`.** Expect `{ ok = true, granted = 34 }`.
4. **Room** (Slice 11 walkthrough steps 4-8): open it, go through the KillFx, Aura, WinFx and Trail chips, wear Aura_Void, run C134Room, close.
   - Expect Cos_Aura "Aura_Void".
   - After the close, Client `CosmeticFx.Debug().volumes.room == 0` and `.shots == 0`.
5. **Client direct reads, in the hub, wearing Aura_Void:**
   - your root's `CosFx_Aura` ring emitter `Fx_AuraRing.Speed.Min` is 0.01 (cause 1);
   - `CosmeticFx._HoldersOf(Character, "Aura")` holds one BasePart `CosFx_Volume_Star_2`: Shape Disc, ShapePartial 0, Size (3.6, 0.05, 3.6), parent `Workspace.CosFx_Volumes`;
   - (b) the ring has Rate 0 and DrivenRate 0.5.
   - Take one valid still (D11) of your feet.
6. **Client `C134Trail`.** Expect `ok = true`.
7. **Client `C134Aura` (hub part).** Expect:
   - `real.hub.tiers`: 5-25 "Full", 40 and 55 "Min", 61 "Off";
   - `real.volumes` 5/5 and `real.follow.ok`;
   - (b) `real.lead` within;
   - each control part failed.
8. **Client `C134Items` (hub part).** Expect 5 "Full", 20-50 "Quiet", 70 "Off", rates ok.
9. **Client `C134Caps`.** Expect:
   - `ok = true`;
   - every crowd within its cap;
   - `real.crowds["24"].volumes` = 24;
   - `flashes.used <= 3`.
10. **Client `C134Frames`,** only if RenderStepped > 0. Record the readings; no pass/fail.
11. **Client `C134CrowdHold`.** Take one valid still (D11), then `C134Reset`.
12. **Server `t134Match`.** Then Client `C134Aura` (match part) and `C134Items` (match part).
13. **Server `t134Kill`.** Then Client `C134Kill`. Expect `ok = true`.
14. **Server `t134Win`.** Then Client `C134Win`.
15. **Back in the hub.** Client `C134Aura` (back part), then `C134Off`. Expect volumes 0 within 1 s while off.
16. **Server `check { id = "C134" }`.** Expect pass true, FxMarks 12 and `controls=12/12 failed as expected`.
17. **Test 7** scenes 2 and 4.
18. **Server `t134End`.** Expect `{ ok = true, restored = true }`. Then:
    - run the reruns;
    - stop play;
    - in Edit expect DevPlayLock nil, no FxProbeRigs, no `CosFx_*` under Workspace, Terrain or the camera, and no WardrobeClone.

**Abort if:**
- any control did not fail;
- a volume Part is found inside a character model;
- `Debug().volumes.room` or `.shots` is above 0 after a room close;
- `Debug().live` is over its cap, or `flashes.used` over 3, at any sample;
- a KillFx plays in the hub;
- `t134Begin` returns ok false;
- RenderStepped stays 0: then run only the frame-free marks, skip steps 10 and 11 and the stills, and ask Aiden to wake the display.

## Risk Areas
- **R-V1 MEDIUM: disc direction.**
  - c5 shows a Top-facing Disc sends leaves up. Bottom-facing discs (Frost snow, Confetti, Starfall stars) are unproven until the D12 stills.
  - Lever: `Volume.DirectedShape = "Box"`, a thin slab whose emission the docs tie to the EmissionDirection face. It loses the ring's inner hole.
- **R-V2 LOW: undirected solids.** The engine's "away from the centre" direction for Cylinder and Sphere is not the board's. Every such row has spread 180, so no direction is part of its look.
- **R-V3 LOW: follow timing.** Follow runs on Heartbeat. A root that WardrobeStage moves on its own Heartbeat can lead its volume by one frame; locked motes lag by about 0.13 studs at lap speed, which is invisible.
- **R-V4 LOW: a host removed between scans.** Its anchored volume stays put for up to RankSeconds (0.25 s) before the scan destroys it.
- **R-V5 LOW: Frost under a low ceiling.** On a low indoor ceiling (the Shop) the snow disc at 6.5 studs can sit at or above the ceiling, as the point did before. Judged on the Carpet_Gold still.
- **R-L1 HIGH until proven: Emit may also be thinned.** The DevForum disputes it. P-EMIT gates (b); FAIL or NOT TAKEN means (a) or waiting.
- **R-L2 MEDIUM: slow devices draw full leads.**
  - Slow devices now draw the leads at the approved full count: about 57 lead cards in the worst town, against about 6 under the engine's thinning.
  - Aiden accepted that frame cost for most phones in D5; it is new for slow ones.
  - Levers (Theme rows, a publish once live): `Lead.Driven.Aura` / `.Item`, `Ladder.Floor.Hub`, `Caps.Hub`.
  - Aiden's phone run after the Release 2 publish decides.
- **R-L3 LOW: off-screen emits.** Particles emitted off screen are reportedly skipped. A lead can be missing for up to one interval (up to 4 s) after you turn the camera back.
- **R-L4 LOW: model vs instant count.** The ledger is a mean-rate model. A driven lead's first card at once can put one more card live than the model's mean for one lifetime, as the engine's Rate path can. Debug and C134 read the model.
- **R-P1 MEDIUM: Studio's level cannot be set.** It is observed only, so a P-EMIT leg or a valid still can be unreachable in a session. Then the item is "not taken", never faked.
- **R-Q LOW: the details still thin.** Motes, sparkles and streams still thin on slow devices. Accepted: density, not identity.
- **Carried:** the Carpet_Gold coplanar ring (LOW), R-A overdraw in a dense crowd (MEDIUM), and R1 match texture (measured 110.5 MB at 8).

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "About 10 minutes with the display awake and no game open, before the aura fix is built: Claude runs a test in a play session to learn whether Roblox's automatic thinning of effects on slow graphics also hits effects the game fires itself. For 2 of those minutes Studio must draw slowly, which it does on its own whenever another window such as Claude's covers it, and for 2 at full speed in front. Nothing to click and no Studio setting is changed.", "since": "2026-11-19" }
- { "gate": "studio_ui", "ask": "Slow phones: Roblox shows only about a tenth of a slow effect's particles when a device runs at low graphics, so on many phones an aura's ring and a Legendary or Mythic glow would almost never appear. If the test above shows the game can avoid it, Claude proposes that each effect's main shape (the aura's ring, the hat's or cape's glow) always shows at its normal rate, within the particle limits you already approved, while the small sparkles still thin out on slow phones. A slow phone then draws those shapes as a fast one does, which may cost it some frames in a big crowd; auras and items can each be switched back with one setting. OK? Claude recommends yes.", "since": "2026-11-19" }
- { "gate": "studio_ui", "ask": "About 20 minutes with the display awake and no game open after the aura fix is applied and checked, for retake part 2: the five auras in the town and on the Shop's gold carpet, the trail laps, Starburst beside Pumpkin Pop, the Thunderclap frame-step, the four win effects that now shower round the winner, and Meteor Shower, Starwell, Gilded Gleam and Lantern Drift filmed again at full graphics. Nothing to click; this replaces the earlier part-2 ask.", "since": "2026-11-19" }
- { "gate": "studio_ui", "ask": "Save the VoxelWars place in Studio (File > Save to Roblox) once the aura fix is applied and proven: Theme, CosFx, CosmeticFx, FxProbe, WardrobeProbe and FxHarness. All of it is Studio-only and saving publishes nothing; it can go with the save already asked (ask 88).", "since": "2026-11-19" }

No pricing, questionnaire, spending, universe or live-publish gate is raised: no paid path, odds, pool or content changes. The Release 2 publish stays K3b's `live_publish` gate.

ARCHITECTURE COMPLETE
---
GAME MASTER NOTE (2026-11-19): completeness checked (header, HOOK, ORIGINALITY PASS, CONTENT LABEL TARGET Minimal, KITS USED, PART BUDGET, Build Order, PLAY-TEST WALKTHROUGH with the FxMarks proof, Risk Areas, WAITING ON AIDEN, ARCHITECTURE COMPLETE). Filed verbatim from the architect's returned message.
GAME MASTER AMENDMENT G8 (2026-11-19, order of work): causes 1 and 2 are prepared now, without waiting for P-EMIT, on the reviewed cause-1 revision (Theme from scratchpad s11-auradraw\new\, CosmeticFx from luau-reviewer-s11-ringspeed.md #1's candidate, 56312 B / 3410593175). Everything marked (b) (D7-D10: Lead rows, driveLeads, DrivenRate, rateOf readers, the RateLeads break, real.lead) is prepared only after P-EMIT PASS and Aiden's yes on the slow-phone ask, as a delta on the reviewed 1+2 files. If both arrive before the apply, all of it is applied once; otherwise 1+2 apply first and (b) follows as its own reviewed change.
GAME MASTER AMENDMENT G9 (2026-11-19, after P-EMIT run 1, luau-scripter-s11-leadproof.md: LEAD PROOF: NOT TAKEN; L1 not captured). These win over D10 and D11 where they differ. G9.2 and G9.3 were set after the first run's data; the reason is stated with each, and the L1 clauses that carry the proof are unchanged.
- G9.1 (D11 premise): level >= 10 is a floor for judging looks, not an unthinned state. Measured at level 13 (render 44-45/s), the plain Rate 4 control drew 2.46 cards/s (card spacing 1.624 studs at Speed 4), 0.62 of its rate, which fits Rate x level / 21, not level / 10. At the same moment the Emit-driven column read 10 of 10. So a valid still at level 13-14 shows about two thirds of every Rate emitter's pieces (rings, motes, streams); Emit bursts (KillFx, WinFx) draw in full. The validity rule is unchanged. Added: after Studio returns to the front, wait 40 s before the first still (the level climbs about one step every 3.3 s). Verdict pages say the two-thirds plainly.
- G9.2 (D10 verdict, L10 row): A median >= 4 (the control draws; its expected count at level n is 4 x n / 21 x 2.5, 6.2 at 13) and B median 7-13. Reason: the old "A 7-13" assumed level 10+ is unthinned (G9.1), so no Studio session at the usual 13-14 could meet it. The L1 clauses (A(L1) <= 0.35 x A(L10), B(L1) >= 0.7 x B(L10)) and the FAIL and NOT TAKEN rows are unchanged.
- G9.3 (D10 count): count in column bands, not halves. A 60 px band round each column's projected x (WorldToViewportPoint), from the column's base to its top, minus a static mask built from an emitters-off background burst of at least 16 frames (pixels of that colour in >= 30% of them, grown by 2 px); the background must read 0/0 in both bands. Reason: D10's camera faces the character, so A projects to the image's right half and B to its left, and both halves carry HUD and set colours (gem icons, coin, PLAY button, crown, the gold compass rose); the literal halves measure the background.
- G9.4 (D10 capture): the client sampler triggers the L1 burst itself the first time the level reads <= 2 for 2 s, from install onward, so a dip is captured whenever it comes. The Game Master asks Aiden for a non-game window in front once L10 is in hand. The rerun reuses scratchpad s11-leadproof's chunks.
- G9.5 (D11, one-shot bursts): for KillFx and WinFx the first tap counts as the wear; valid stills come from a second play at least 4 s after it (retake part 3's method, experience-designer-s11-f2-retake3.md).
