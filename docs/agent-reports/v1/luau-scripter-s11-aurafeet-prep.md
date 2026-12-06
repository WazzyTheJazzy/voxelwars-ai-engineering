=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round (R2-S11-AURAFEET, HIGH), PREP ONLY (offline), 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). No Studio call was made in this run, not even a read, because a game was in front on the PC.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-aurafeet-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md (Feature Design "Spot, Feet and Trail anchors", Server "Spot", Config row ...RootAboveFeet, Checks C134) and reports/v1/wardrobe-art/mythic-fx-spec.md (the item effects sit on their host parts)
Mode: B targeted fixes (three game scripts and one probe, prepared offline; nothing applied)
Task: find every feet offset, choose the smallest correct fix for the buried auras, and prepare it with a C134 mark whose control fails first under the old 3.4.

ROOT CAUSE

1. Every hard-coded feet offset in src-mirror. I grepped for RootAboveFeet, HipHeight, RootCenterY, FeetY and 3.4.
   - There is one constant: Theme.luau:482 `RootAboveFeet = 3.4, -- the tool's rig frame: feet 0, root 3.4, head top 6`. The comment describes the effect tool's own rig (tools/kit/make_fx_tex.py:758).
   - It has three readers:
     - CosmeticFx.luau:278, the aura Feet frame.
     - CosmeticFx.luau:708, the WinFx Feet frame.
     - CosFxService.luau:146, KillSpot's no-hit fallback.
   - No harness or probe reads RootAboveFeet or pins 3.4 (grep of ServerStorage/VoxelTest and every *Probe.luau).
   - Everything else in the game takes the rig's height from CharacterRig:
     - RootCenterY() = Config.Character.Rig R6LegLength 2.25 + HipHeight 0 + RootSize.Y / 2 (1) = 3.25. Used by WardrobeStage (the room clone's CloneRest), ChestCutscene (the reveal rig), FxHarness t134Match (the bot), MetaHarness stands and WardrobeProbe.
     - FeetY(character) for live rigs: BotNav, TNTRun, Interact, Stance's edge guard and MetaHarness C39.
2. The templates are authored in a feet frame. make_fx_filing.py:28-29 says "Feet the feet (the client puts them at the root minus ...RootAboveFeet)", and fx-manifest marks them `"at": "feet"`: the aura ring at y 0.12, Aura_Void's stars at 0.3, WinFx_Beam's BeamBase at 0 (world/43f).
   - So the client must subtract this game's height from the root to the soles.
   - 3.4 is the tool's rig, 0.15 deeper than this game's.
3. This rig's real height is 3.25, not 3.05.
   - Town: the character stood on Terrace_Top, which is solid with its top at 207.500 (world/70_town_spawnpad.luau:12).
     - The finding used the SpawnLocation as the floor. That part is 6 x 0.2 x 6 at y 207.6 (top 207.7) with CanCollide false and Transparency 1 (world/10_zones_core.luau:53-54).
     - The SpawnTile under it is not solid either: V2.box sets `CanCollide = o.solid == true`, and SpawnTile passes no solid flag.
     - So the root at 210.750 stood 3.250 above the floor it was on.
   - Room: the clone's root at 5004.250 is 3.250 above Anchor_Clone at 5001.000 ("the turntable top, the clone's feet", world/47_wardrobe_stage.luau:119). WardrobeStage puts it there with RootCenterY.
   - Fidelity measured the same 3.25 for live R6 rigs (Config.luau:152-154; luau-scripter-fidelity.md:148).
   - The finding's own attachment readings fit 3.4 against 3.25 exactly:
     - town: 210.75 - 3.4 + 0.12 = 207.47, and + 0.30 = 207.65;
     - room: 5004.25 - 3.4 + 0.12 = 5000.97, and + 0.30 = 5001.15.
   - So the ring sat 0.03 under the collision floor and 0.06 under the visible paving (Pave_Terrace top 207.53, Terrace_Medallion 207.56, art/world/manifest.json). The motes sat 0.15 above the floor instead of 0.30. A flat ring under the paving does not draw.
4. Why no check caught it.
   - No C134 mark reads the height of a Feet attachment. C134 Aura reads emitters, rates and tiers.
   - MetaHarness C39 stands rigs with STAND_TOLERANCE 0.15, which is exactly the size of this fault.

THE OPTIONS

- Option 1 as proposed (Theme row 3.05): wrong. It lifts every Feet frame 0.35 from today, so the ring floats 0.32 above the floor (0.2 too high) in the town and the room.
- Option 1 at 3.25: right today. But it keeps a second copy of the rig's geometry in Theme, and that duplication is what caused this fault (the tool's rig was copied into Theme). The next change to Config.Character.Rig breaks it again, silently.
- Option 2 as proposed, HipHeight + HumanoidRootPart.Size.Y / 2: wrong. That is the R15 rule. This rig is R6 with HipHeight 0, so it gives 0 + 1 = 1.0 and puts the ring 2.37 above the floor, at the hips, on every rig.
- Option 2 as proposed, a down-ray at attach time: fragile.
  - The holder rides the root. A ray taken mid-jump, mid-fall or on a stair edge freezes that air gap into the attachment until it is attached again (an entry is only rebuilt after DetachSeconds Off).
  - The room clone and the reveal rig are anchored. Their height comes from RootCenterY, not from a physics floor, so a ray there depends on the stage's collision.
- Option 2 corrected (RECOMMENDED, prepared): take the height from the rig module, CharacterRig.RootCenterY() x model:GetScale(), and remove the Theme row.
  - It needs no fallback: it is plain Config arithmetic and cannot fail.
  - Crouch: HipHeight is written only by CharacterRig.Build and CharacterService (both = RIG.HipHeight), and MetaHarness pins it. A crouch is StanceService WalkSpeed, Humanoid.CameraOffset and AnimationPlayer's Crouch_Idle/Crouch_Walk clips, which are joint transforms. The root's height above the floor never changes, so the soles stay RootCenterY under it.
  - Room clone and chest reveal rig: both are placed by RootCenterY itself, so the Feet frame cannot disagree with them.
  - Players and bots: all are CharacterRig.Build R6 rigs with HipHeight 0, and the engine stands them at 3.25 (measured above).
  - Any scale: Model:ScaleTo scales the whole rig about its pivot, so the root-to-soles height is RootCenterY x GetScale() (HipHeight 0 stays 0). No rig is scaled today, so GetScale is 1; ChestCutscene already uses GetScale.
  - R15 is not used (the StarterCharacter is the R6 rig).

RECOMMENDATION: Option 2 corrected.
- It is the only option that is right for crouch, the room clone, the reveal rig, bots and any scale.
- It keeps one source of truth for the rig's height.
- It is small: one helper and two call sites in CosmeticFx, one line in CosFxService, one Theme row out.
- The new C134 Aura check holds it whichever way someone later changes it.

WHAT EACH OPTION DOES

| | Aura ring, town / room | WinFx Feet parts | KillFx no-hit fallback | Mythic and Legendary item effects | C134 marks | C133 Shots |
|---|---|---|---|---|---|---|
| Today (3.4) | 0.03 under the floor (207.47 / 5000.97) | 0.15 low (BeamBase under the floor) | 0.15 under the soles | not affected (host-part frames) | all pass (none reads heights) | not affected |
| Option 1 at 3.05 | 0.32 above the floor (0.2 floating) | 0.2 high | 0.2 above the soles | not affected | pass as today; the new mark fails (gap 0.20) | not affected |
| Option 1 at 3.25 | 0.12 above (right) | right | at the soles | not affected | pass; the new mark passes | not affected |
| Option 2 as proposed (1.0) | 2.37 above (at the hips) | 2.25 high | n/a (KillSpot has no rig) | not affected | the new mark fails | not affected |
| Option 2 corrected (prepared) | 0.12 above, 207.62 / 5001.12 (right) | right, at any scale | at the soles (RootCenterY) | not affected | all pass; the new mark passes, its control fails | not affected |

Mark by mark, with the prepared fix:
- C134 Aura (mark 8): gains the Feet check below. The server's auraMark is unchanged, because it reads only e.ok and e.control.failed.
- C134 WinFx (mark 9): the server sends and the client's C134Win counts are unchanged, since it checks only that holders exist on you. The WinFx Feet frame is now measured in C134 Aura through a WinFx_Beam preview.
- C134 KillRange (mark 4): the spot comes from a ray hit on the bot's floor (SPOT_TOLERANCE 0.5), so it is unchanged. The fallback runs only when no CanCollide floor lies within RayLift + GroundRay (8.5 studs) below the root.
- C134 KillWho: compares the void spot with service.KillSpot itself, so it stays consistent either way.
- C134 KillClient: unchanged (Terrain spot plus the template offset).
- C134 Room (mark 11): reads CosFx_Aura and CosFx_Win_ existence on the clone, so it is unchanged. The clone's ring rises to 5001.12 (0.12 above the turntable top).
- C133 Shots: solves the camera over Theme.Wardrobe boxes and never reads a Feet frame, so it is unchanged.
  - R2-S11-WINFRAME (#2 of the F review) gets 0.15 studs worse, because every WinFx part rises by 0.15 against a frame top about 11 studs up. Negligible.
- C135 mark 9 (LootProbe C135Reveal): the reveal rig's aura or WinFx rises 0.15 onto the stage floor. The mark checks existence on the rig, and that no effect is there before the lid, so it is unchanged.
- Mythic and Legendary item effects (Item kind): sit on their Shell/Row host parts with the template's own frame, never a Feet frame, so they are unchanged.
- Trail streams: sit on the root at the template frame, so they are unchanged.

THE FIX (prepared in the scratchpad; nothing applied)
- CosmeticFx:
  - requires Shared.CharacterRig;
  - new local feetOf(model) = CFrame.new(0, -(feetOverride or CharacterRig.RootCenterY() * model:GetScale()), 0);
  - the aura frame is now `feetOf(entry.Host) * source.CFrame`, and playWinOn uses `local feet = feetOf(character)`;
  - new Studio-only `_SetFeet(above?)` (assertStudio first, the number validated). On a change it drops the town's aura entries so the next scan attaches them on the new frame; a WinFx reads it as it starts;
  - header and comments updated.
- CosFxService:
  - requires Shared.CharacterRig;
  - KillSpot's no-hit fallback is now `fromRoot - Vector3.new(0, CharacterRig.RootCenterY(), 0)`, with the header line updated;
  - the KillSpot(fromRoot, exclude) signature is unchanged (FxHarness calls it).
- Theme: the RootAboveFeet row is replaced by a two-line comment saying where Feet frames come from and why there is no row. Nothing else in the 2267 lines moved.
- FxProbe, C134Aura's hub phase, as the new check, with its control first:
  - Wait up to STAND_SECONDS until you stand on a floor (Humanoid.FloorMaterial is not Air).
  - floorUnder() is a CanCollide ray FLOOR_PROBE = 8 studs down from your root. It ignores your character and FxProbeRigs.
  - Control: CosmeticFx._SetFeet(OLD_FEET = 3.4), then feetNow(). feetNow scans, then measures each of your aura's attachments and each attachment of a WinFx_Beam preview played on you (PlayPreview, read by its own token, then ClearPreview). feetGap compares the measured heights above the floor with the template's attachment heights, both sorted; the worst gap is in studs. The control fails when both gaps are above FEET_SLACK = 0.05.
  - Real: _SetFeet(nil), then feetNow() again. It is ok when both gaps are 0 to 0.05.
  - The result carries real.feet = { ok, stood, floor, aura, win, slack } and control = { failed = inMatch.failed and feet.failed, inMatch, feet }. The overall ok now needs feet.ok.
  - resetAll also calls _SetFeet(nil), so a reading that stops part way never leaves the override set.
  - The PlayPreview route touches no remote counters, lastWin or winUntil, so C134Win's baseline is safe. C134Caps already plays WinFx previews in the hub the same way.
- Not touched: every Config.IsStudio guard and switch line (byte-identical; checks.txt). CosmeticFx gains one guard line, _SetFeet's own assertStudio. Also untouched:
  - CharacterRig, Config and WardrobeStage;
  - ChestCutscene, the harnesses, every remote and the schema.
- Live is unaffected:
  - ClientMain requires CosmeticFx only under Theme.KitArt.Enabled.
  - Wardrobe (and through it WardrobeStage, which requires CosmeticFx) loads only under Theme.Wardrobe.Enabled.
  - Main requires CosFxService only under Theme.KitArt.Enabled.
  - The removed Theme row had no other reader.

THE NEW MARK, EMULATED OFFLINE (scratchpad s11-aura1\checks.txt; numbers from the finding and the world files)
- Town (root 210.750, Terrace_Top 207.500):
  - old 3.4: ring 207.47, aura gap 0.15, WinFx_Beam gap 0.15. The mark fails, so the control fails first.
  - fix 3.25: ring 207.62 (0.12 above the floor), gaps 0 and 0. The mark passes.
  - the finding's 3.05: ring 207.82, gaps 0.20. The mark also fails.
- Room (root 5004.250, Anchor_Clone 5001.000): the same three results (5000.97 / 5001.12 / 5001.32).
- Expected in play:
  - real.feet: { ok true, stood true, floor = where you stand (207.5 on the terrace), aura 0, win 0, slack 0.05 }
  - control.feet: { failed true, aura 0.15, win 0.15, above 3.4 }
  - The whole reading stays ok, and FxMarks stays 12 of 12. Aura is still one mark; controls 12/12 still fail first.
- Cost: two scans, two WinFx_Beam previews (each cleared at once; Studio shows a Victory Beam on you for a frame) and at most 2 s of waiting to stand.

UNIFIED DIFF (full; also at the scratchpad path below as aura1.diff)
```diff
--- a/src-mirror/ReplicatedStorage/Shared/Theme.luau
+++ b/src-mirror/ReplicatedStorage/Shared/Theme.luau
@@ -479,7 +479,8 @@
 			Caps = { Hub = 120, Match = 80, LowEndShare = 0.5 }, -- live particles; the room uses Hub's
 			Range = 60, -- studs: auras, trail streams and item effects farther than this from you are off
 			RankSeconds = 0.25, -- how often the client ranks the wearers round it
-			RootAboveFeet = 3.4, -- the tool's rig frame: feet 0, root 3.4, head top 6
+			-- Feet frames (auras, win effects) sit on the rig's soles, CharacterRig.RootCenterY() under its root: there is
+			-- no row for it here (R2-S11-AURAFEET: this table's 3.4 was the effect tool's rig and buried every aura).
 			Quotas = {
 				Hub = { Aura = 6, Stream = 6, ItemFull = 2, ItemQuiet = 4, KillFx = 0, WinFx = 0 },
 				Match = { Aura = 0, Stream = 8, ItemFull = 0, ItemQuiet = 2, KillFx = 2, WinFx = 1 },
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/CosmeticFx.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/CosmeticFx.luau
@@ -20,9 +20,9 @@
 	Kill effects (KillFx_Play: index, spot) play only in a match, before your win effect, two at a time: each template
 	Attachment is cloned straight under workspace.Terrain at CFrame.new(spot) * its own CFrame (step 2 issue #2), named
 	Prefix .. "Kill_<n>_<name>". Win effects (WinFx_Play: index, character) play one at a time on the winner's root (Feet:
-	the template's frame less RootAboveFeet). Each burst emitter emits EmitCount (LowCount on low-end) at each EmitAt, and
-	everything goes at FxSeconds + ClearPad. A payload that is not an index into CosFx.Order, a finite spot, or a player's
-	character in Workspace is dropped silently and counted (dropped.Malformed).
+	the template's frame on the rig's soles, feetOf). Each burst emitter emits EmitCount (LowCount on low-end) at each
+	EmitAt, and everything goes at FxSeconds + ClearPad. A payload that is not an index into CosFx.Order, a finite spot, or
+	a player's character in Workspace is dropped silently and counted (dropped.Malformed).
 	Every instance it makes is named Theme.Fx.Cos.Prefix .. something.
 	  Init()                         once (see above); loads Controllers.FxProbe in Studio
 	  Strip(model)                   destroys every descendant named Prefix..*; the count
@@ -34,7 +34,8 @@
 	                                 room, received, played }; live is the sum of what plays now, by each template's Fx*
 	                                 budget for its tier (Low ones on a low-end device), and the quotas keep it within cap
 	Studio only: _Break(name, on) (AuraInMatch, ItemFullEveryone, NoKillCap, NoWinPause), _SetLowEnd(on?),
-	_AddFixture(model, dress), _ClearFixtures(), _Receive(kind, ...) (the remote's own handler).
+	_AddFixture(model, dress), _ClearFixtures(), _Receive(kind, ...) (the remote's own handler), _SetFeet(above?) (every
+	Feet frame that many studs under the root; nil: the rig's own).
 ]]
 
 local ContentProvider = game:GetService("ContentProvider")
@@ -43,6 +44,7 @@
 local RunService = game:GetService("RunService")
 
 local Shared = ReplicatedStorage:WaitForChild("Shared")
+local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
 local Config = require(Shared:WaitForChild("Config"))
 local CosFx = require(Shared:WaitForChild("CosFx"))
 local Net = require(Shared:WaitForChild("Net"))
@@ -130,6 +132,7 @@
 local fixtures: { Fixture } = {}
 local breaks: { [string]: boolean } = {}
 local lowOverride: boolean? = nil
+local feetOverride: number? = nil -- Studio: _SetFeet's studs from the root down to the Feet frame
 local winUntil = 0
 local nextScan = 0
 local shotToken = 0
@@ -177,6 +180,15 @@
 	return if root and root:IsA("BasePart") then root else nil
 end
 
+-- A rig's soles in its root's frame, where a template's Feet frame (feet at 0) sits: CharacterRig.RootCenterY() studs
+-- under the root (Config's rig: the legs, HipHeight and half the root), at the model's scale. That is where the engine
+-- stands every player and bot (C39) and where WardrobeStage stands the room's clone (R2-S11-AURAFEET: Slice 11's 3.4
+-- was the effect tool's rig, 0.15 too deep, and buried every aura). Crouch moves joints, never the root.
+local function feetOf(model: Model): CFrame
+	local above = feetOverride or CharacterRig.RootCenterY() * model:GetScale()
+	return CFrame.new(0, -above, 0)
+end
+
 -- A budget's live particles at a tier, for the ledger.
 local function budgetAt(budget: CosFx.Budget, tier: string, lowEnd: boolean): number
 	if tier == FULL then
@@ -259,8 +271,8 @@
 	table.clear(entry.Orbits)
 end
 
--- Clones the entry's template attachments onto its part (Feet: less RootAboveFeet; Item: the template's own frame on
--- its host part, which entry.Part already is for the first; each attachment names its host).
+-- Clones the entry's template attachments onto its part (Feet: on the host's soles, feetOf; Item: the template's own
+-- frame on its host part, which entry.Part already is for the first; each attachment names its host).
 local function attach(entry: Entry)
 	destroyHolders(entry)
 	local template = entry.Template
@@ -275,7 +287,7 @@
 		local parent: BasePart? = entry.Part
 		local frame = source.CFrame
 		if entry.Kind == AURA then
-			frame = CFrame.new(0, -COS_FX.RootAboveFeet, 0) * source.CFrame
+			frame = feetOf(entry.Host) * source.CFrame
 		elseif entry.Kind == STREAM then
 			if source:GetAttribute(STREAM_ATTRIBUTE) ~= true then
 				continue
@@ -694,7 +706,7 @@
 	return true
 end
 
--- A WinFx on a character's root: Feet frames (less RootAboveFeet), and Win_Beam's beam between its own attachments.
+-- A WinFx on a character's root: Feet frames (on its soles, feetOf), and Win_Beam's beam between its own attachments.
 local function playWinOn(id: string, character: Model, preview: boolean): boolean
 	local template = CosFx.Template(id)
 	local root = rootOf(character)
@@ -705,7 +717,7 @@
 	local shot = newShot(WIN_SLOT, id, template, preview)
 	shot.Host = character.Name
 	local name = NAME_WIN .. shot.Token
-	local feet = CFrame.new(0, -COS_FX.RootAboveFeet, 0)
+	local feet = feetOf(character)
 	local emitters: { Pair } = {}
 	local copies: { [Attachment]: Attachment } = {}
 	for _, source in template:GetChildren() do
@@ -1172,6 +1184,28 @@
 	nextScan = 0
 end
 
+-- Studio: every Feet frame `above` studs under the root (nil: the rig's own, feetOf), for C134 Aura's control. A change
+-- drops the town's auras, so the next scan attaches them again on the new frame; a WinFx reads it as it starts.
+function CosmeticFx._SetFeet(above: number?)
+	assertStudio("_SetFeet")
+	assert(
+		above == nil or (type(above) == "number" and above == above),
+		"CosmeticFx._SetFeet takes a number of studs or nil"
+	)
+	if above == feetOverride then
+		return
+	end
+	feetOverride = above
+	for _, byKind in entries do
+		local aura = byKind[AURA]
+		if aura then
+			dropEntry(aura)
+			byKind[AURA] = nil
+		end
+	end
+	nextScan = 0
+end
+
 function CosmeticFx._AddFixture(model: Model, dress: { [string]: string })
 	assertStudio("_AddFixture")
 	table.insert(fixtures, { Model = model, Dress = table.clone(dress) })
--- a/src-mirror/ServerScriptService/Server/Services/CosFxService.luau
+++ b/src-mirror/ServerScriptService/Server/Services/CosFxService.luau
@@ -13,7 +13,8 @@
 	                               (a victim's last hit spot), Death and MatchEnded, and Participant.OnRemoving clears a
 	                               leaver's last hit and playing windows
 	  KillSpot(fromRoot, exclude)  the ground under fromRoot: a CanCollide raycast from KillFx.RayLift above it down past
-	                               GroundRay, excluding those instances; with no hit, fromRoot less RootAboveFeet
+	                               GroundRay, excluding those instances; with no hit, the soles of a rig whose root is
+	                               at fromRoot (CharacterRig.RootCenterY() under it: every player and bot is that rig)
 	  Recipients(spot, candidates, range?)  the candidates' players within range (KillFx.Range) of spot; pure
 	  DecideKill(e)                (id, spot, reason). A kill effect plays only when the switch is on ("off"), the mode
 	                               does not hide the killer ("hidekiller"), the killer is a present player ("notplayer")
@@ -39,6 +40,7 @@
 local ReplicatedStorage = game:GetService("ReplicatedStorage")
 
 local Shared = ReplicatedStorage:WaitForChild("Shared")
+local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
 local Config = require(Shared:WaitForChild("Config"))
 local CosFx = require(Shared:WaitForChild("CosFx"))
 local KitAssets = require(Shared:WaitForChild("KitAssets"))
@@ -143,7 +145,7 @@
 	if hit then
 		return hit.Position
 	end
-	return fromRoot - Vector3.new(0, COS_FX.RootAboveFeet, 0)
+	return fromRoot - Vector3.new(0, CharacterRig.RootCenterY(), 0)
 end
 
 function CosFxService.Recipients(spot: Vector3, candidates: { Candidate }, range: number?): { any }
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/FxProbe.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/FxProbe.luau
@@ -19,10 +19,13 @@
 	               the rarity table (width, lifetime, length, Wrap, texture, keys, white, glow, FaceCamera), Trail_Sparks
 	               wider than 1.6, the client stream on Trail_Void only (one emitter, Rate 6, off on low-end), and your
 	               own server-built trail as the client builds it; control KitAssets._SetEnabled(false): a flat ribbon
-	  "C134Aura"   by scene, kept across calls: the hub (your CosFx_Aura's two emitters, LockedToPart, the template's
-	               rates and LowRate on low-end; of 8 fixture wearers the 6 nearest within Range on with you, the one at
-	               61 off), the match (no aura enabled on any character within 1 s; control _Break("AuraInMatch") keeps
-	               yours), and back in the hub (yours on again within 2 s)
+	  "C134Aura"   by scene, kept across calls: the hub (the Feet frame: each attachment of your aura and of a FEET_WIN
+	               preview played on you at the floor under you plus its template height, within FEET_SLACK, control
+	               CosmeticFx._SetFeet(OLD_FEET), Slice 11's frame that buried the auras (R2-S11-AURAFEET); your
+	               CosFx_Aura's two emitters, LockedToPart, the template's rates and LowRate on low-end; of 8 fixture
+	               wearers the 6 nearest within Range on with you, the one at 61 off), the match (no aura enabled on any
+	               character within 1 s; control _Break("AuraInMatch") keeps yours), and back in the hub (yours on again
+	               within 2 s). ok needs every phase, and control.failed both controls
 	  "C134Items"  by scene, kept across calls: the hub (fixture rigs as the Checks table places them, you in Prism Halo:
 	               you and the nearest Full, the next 4 Quiet, the rest Off and 70 Off; rates RateFull or RateQuiet, x0.5
 	               on low-end, Enabled = Rate > 0; no Clear; orbit moves within the quotas; control
@@ -73,6 +76,13 @@
 local STREAM_RATE = 6 -- the Void stream's Rate (world/43f)
 local HUB_WORST = { Aura = "Aura_Fireflies", DropTrail = "Trail_Void", Head = "Head_FlameHalo" }
 local AURA_RING = { 5, 10, 15, 20, 25, 40, 55, 61 } -- studs: you and the first five on, 40 and 55 past the quota, 61 out
+-- C134 Aura's Feet frame (R2-S11-AURAFEET): attachments against the floor under you.
+local FEET_SLACK = 0.05 -- studs; Slice 11's frame sat 0.15 too deep
+local OLD_FEET = 3.4 -- the control: Slice 11's Theme.Fx.Cos.RootAboveFeet, the effect tool's rig
+local FEET_WIN = "WinFx_Beam" -- the WinFx played on you for its Feet frame (BeamBase is at the feet)
+local FLOOR_PROBE = 8 -- studs under your root to look for the floor
+local STAND_SECONDS = 2 -- for you to stand on it (a jump would read the air under you)
+local NOT_READ = -1
 -- C134 Items (the Checks table): each fixture's distance, worn hat and cape, the effect that plays and its hub tier.
 local ITEM_RIGS: { { D: number, Head: string?, Cape: string?, Plays: string, Hub: string } } = {
 	{ D = 5, Head = "Head_FlameHalo", Plays = "Head_FlameHalo", Hub = "Full" },
@@ -187,6 +197,7 @@
 local function resetAll()
 	clearRigs()
 	CosmeticFx._SetLowEnd(nil)
+	CosmeticFx._SetFeet(nil)
 	for _, name in { "AuraInMatch", "ItemFullEveryone", "NoKillCap", "NoWinPause" } do
 		CosmeticFx._Break(name, false)
 	end
@@ -560,6 +571,86 @@
 	return emitters, enabled, locked, rates
 end
 
+-- The floor under you: a CanCollide ray down from your root, past your character and the fixture rigs; nil unless you
+-- stand (a jump would read the air under you) and it lands within FLOOR_PROBE.
+local function floorUnder(): number?
+	local character = player.Character
+	local r = myRoot()
+	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
+	if not character or not r or not humanoid or humanoid.FloorMaterial == Enum.Material.Air then
+		return nil
+	end
+	local exclude: { Instance } = { character }
+	local rigs = workspace:FindFirstChild(RIG_FOLDER)
+	if rigs then
+		table.insert(exclude, rigs)
+	end
+	local params = RaycastParams.new()
+	params.FilterType = Enum.RaycastFilterType.Exclude
+	params.FilterDescendantsInstances = exclude
+	params.RespectCanCollide = true
+	local hit = workspace:Raycast(r.Position, Vector3.new(0, -FLOOR_PROBE, 0), params)
+	return if hit then hit.Position.Y else nil
+end
+
+-- The worst gap between a Feet frame's attachments, each measured up from the floor, and its template's attachment
+-- heights (the manifest's y, feet at 0), both in height order; NOT_READ when there are none or the counts differ.
+local function feetGap(holders: { Instance }, template: Instance?, floorY: number): number
+	local got: { number } = {}
+	for _, holder in holders do
+		if holder:IsA("Attachment") then
+			table.insert(got, holder.WorldPosition.Y - floorY)
+		end
+	end
+	local want: { number } = {}
+	for _, source in if template then template:GetChildren() else {} do
+		if source:IsA("Attachment") then
+			table.insert(want, source.CFrame.Position.Y)
+		end
+	end
+	if #got == 0 or #got ~= #want then
+		return NOT_READ
+	end
+	table.sort(got)
+	table.sort(want)
+	local worst = 0
+	for index, y in want do
+		worst = math.max(worst, math.abs(got[index] - y))
+	end
+	return math.floor(worst * 1000 + 0.5) / 1000
+end
+
+-- Your aura and a FEET_WIN preview on you, each against the floor under you, as gaps in studs (NOT_READ: not there).
+local function feetNow(auraId: string): { [string]: any }
+	CosmeticFx._ScanNow()
+	local character = player.Character
+	local r = myRoot()
+	local floorY = floorUnder()
+	local out: { [string]: any } = { floor = floorY, aura = NOT_READ, win = NOT_READ }
+	if not character or not r or not floorY then
+		return out
+	end
+	out.aura = feetGap(prefixed(r, PREFIX .. "Aura"), CosFx.Template(auraId), floorY)
+	if CosmeticFx.PlayPreview("WinFx", FEET_WIN, character) then
+		-- The preview's own holders: its token's name (a WinFx shot still playing on you has another).
+		local token = 0
+		for _, e in CosmeticFx.Debug().entries do
+			if e.kind == "WinFx" and e.room == true and type(e.token) == "number" then
+				token = math.max(token, e.token)
+			end
+		end
+		local holders: { Instance } = {}
+		for _, child in r:GetChildren() do
+			if child:IsA("Attachment") and child.Name == PREFIX .. "Win_" .. token then
+				table.insert(holders, child)
+			end
+		end
+		out.win = feetGap(holders, CosFx.Template(FEET_WIN), floorY)
+	end
+	CosmeticFx.ClearPreview()
+	return out
+end
+
 local function c134Aura(): string
 	local here = scene()
 	local mine = parts.C134Aura or {}
@@ -576,6 +667,32 @@
 		end, AURA_BACK_SECONDS)
 		mine.back = { ok = back }
 	elseif here == "Hub" then
+		-- The Feet frame on the floor under you. The control first: Slice 11's frame, OLD_FEET under the root.
+		waitUntil(function()
+			return floorUnder() ~= nil
+		end, STAND_SECONDS)
+		CosmeticFx._SetFeet(OLD_FEET)
+		local old = feetNow(id)
+		CosmeticFx._SetFeet(nil)
+		local feet = feetNow(id)
+		mine.feetControl = {
+			failed = old.aura > FEET_SLACK and old.win > FEET_SLACK,
+			aura = old.aura,
+			win = old.win,
+			above = OLD_FEET,
+		}
+		mine.feet = {
+			ok = feet.floor ~= nil
+				and feet.aura >= 0
+				and feet.aura <= FEET_SLACK
+				and feet.win >= 0
+				and feet.win <= FEET_SLACK,
+			stood = feet.floor ~= nil,
+			floor = feet.floor,
+			aura = feet.aura,
+			win = feet.win,
+			slack = FEET_SLACK,
+		}
 		local template = CosFx.Template(id)
 		local wantEmitters = 0
 		for _, inst in if template then template:GetDescendants() else {} do
@@ -650,9 +767,18 @@
 	else
 		return encode({ ok = false, why = "C134Aura runs in the hub or a match, not " .. here })
 	end
-	local control = mine.control or { failed = false, why = "run C134Aura in a match too" }
+	local inMatch = mine.control or { failed = false, why = "run C134Aura in a match too" }
+	local feetControl = mine.feetControl
+		or { failed = false, why = "run C134Aura in the hub first" }
+	local control = {
+		failed = inMatch.failed == true and feetControl.failed == true,
+		inMatch = inMatch,
+		feet = feetControl,
+	}
 	local ok = mine.hub ~= nil
 		and mine.hub.ok
+		and mine.feet ~= nil
+		and mine.feet.ok
 		and mine.match ~= nil
 		and mine.match.ok
 		and mine.back ~= nil
@@ -661,7 +787,7 @@
 	return encode({
 		ok = ok,
 		control = control,
-		real = { hub = mine.hub, match = mine.match, back = mine.back },
+		real = { hub = mine.hub, feet = mine.feet, match = mine.match, back = mine.back },
 	})
 end
```

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (prepared offline in the scratchpad; not applied in Studio)
- StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript, 1227 -> 1261 lines) — Feet frames from feetOf (CharacterRig.RootCenterY() x GetScale()) for the aura and the WinFx; the Studio-only _SetFeet for the control [surgical, 10 hunks]
- ServerScriptService.Server.Services.CosFxService (ModuleScript, 548 -> 550 lines) — KillSpot's no-hit fallback at CharacterRig.RootCenterY() under the root [surgical, 3 hunks]
- ReplicatedStorage.Shared.Theme (ModuleScript, 2267 -> 2268 lines) — Fx.Cos.RootAboveFeet row out (its only readers now use the rig), two comment lines in its place [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript, 1150 -> 1276 lines) — C134Aura's hub phase gains the Feet check (your aura and a WinFx_Beam preview against the floor under you) with the control _SetFeet(3.4) first; resetAll clears the override [surgical, 7 hunks]
- Line counts follow the mirror manifest's convention (split on newline); wc -l is one less.

SUMMARY NUMBERS (scratchpad s11-aura1\summary.json)
| Script | Class | Old bytes / djb2 | New bytes / djb2 |
|---|---|---|---|
| ReplicatedStorage.Shared.Theme | ModuleScript | 86032 / 3772120740 | 86179 / 1738746139 |
| StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx | ModuleScript | 37072 / 4009737645 | 38570 / 3421878540 |
| ServerScriptService.Server.Services.CosFxService | ModuleScript | 18560 / 249251842 | 18753 / 2043103807 |
| StarterPlayer.StarterPlayerScripts.Controllers.FxProbe | ModuleScript | 40996 / 2728483394 | 45937 / 1660042331 |
- Place digest: djb2 over the sorted `<dot path>|<className>|<bytes>|<djb2>` rows of all 155 scripts, joined with "\n" (scratchpad r2-price1\tools\digest.mjs, copied to s11-aura1\tools\digest.mjs).
  - It reproduces 1850393607 from the unchanged src-mirror/.mirror-manifest.json (at 2026-11-18T20:03:27.145Z, place version 666), and again with the four orig files swapped in.
  - All four old rows equal the mirror files byte for byte, re-checked at HEAD 31ea7aec after the run.
  - Expected after the apply: 2884464183 (155 scripts, 4 rows changed). Schema v3 is unchanged.
- Files, all under C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-aura1\ :
  - orig\ (the four files as in the mirror) and new\ (the complete new files; LF, StyLua-formatted);
  - Theme.diff, CosmeticFx.diff, CosFxService.diff, FxProbe.diff, aura1.diff (all four);
  - summary.json, digest.txt, checks.txt, stylua-check.txt, selene.txt, gate-copy-output.txt;
  - tools\digest.mjs and tools\checks.mjs (the byte checks and the emulation);
  - gate-copy\ and lint\.

GATE RESULT (on a copy)
- Copy: the voxelwars foreman.json, selene.toml, stylua.toml, content\, releases\ and src-mirror\ copied to s11-aura1\gate-copy\. The four new files were put in, and the copy's manifest rows set to the new bytes, hashes and lines.
- Command: `node T-Interactive/pipeline/foreman.mjs mirror-gate <scratchpad>\s11-aura1\gate-copy`, exit 0.
- Result: MIRROR GATE PASSED, 155 scripts:
  - remote-audit 0 (handlers 28, callers 55)
  - exploit-lint 0, content-lint 0
  - schema-guard 0 (v3, hash ac396a5502ad4479 unchanged)
  - selene 0, stylua 0
  - blocking 0
- The gate wrote its last-gate.json inside the copy only. `git status` shows the repo clean.
- Lint:
  - StyLua 2.5.2 (pipeline/vendor, voxelwars stylua.toml) --check exits 0 on new\ and on orig\. A copy with one line's spacing broken exits 1, so the check is live.
  - Selene 0.29.0 (voxelwars selene.toml, std roblox) reports 0 errors, 0 warnings and 0 parse errors on the four files. A control file gives 1 error and 1 warning.
  - No CR bytes.

APPLY NOTES (for the Game Master, when no game is in front)
- Apply all four in one Edit pass, before any play session.
  - If Theme lands without its row beside the old CosmeticFx, every aura attach computes `-nil`. That is one warning a frame, inside step's pcall.
  - The new FxProbe calls CosmeticFx._SetFeet.
- Then check bytes and djb2 for each row, and the place digest 2884464183.
- In play, C134 runs as before. C134Aura's hub phase must be read while you stand still on a floor. Expect FxMarks 12 of 12, with the Aura evidence showing real.feet aura 0 / win 0 and control.feet 0.15 / 0.15.
- Then the experience-designer's follow-up retakes stills 12-16 over the paving (F review #7).

REMOTES:
- None (no remote added, changed or handled; KillFx_Play and WinFx_Play payloads unchanged)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (StatsService untouched; schema v3; src-mirror/ServerScriptService/Server/Services/StatsService.luau as in foreman.json)

FIXES APPLIED: (prepared offline; NOT applied in Studio)
- #1 [HIGH] R2-S11-AURAFEET:
  - What changed: in CosmeticFx, CosFxService and Theme, Feet frames sit on the rig's soles (CharacterRig.RootCenterY() x GetScale()) and the 3.4 row is gone. FxProbe's C134 Aura holds the Feet frame against the floor, with a control under the old 3.4.
  - VERIFIED (offline):
    - the full diff above; checks.txt passes 32 of 32;
    - RootAboveFeet is in no code line of the new files (old: 4 uses);
    - the emulation gives 0.15 / 0.15 under the control and 0 / 0 with the fix;
    - StyLua and Selene are clean, and the gate passes on the copy.

VERIFICATION: (offline only; nothing was applied in Studio and no Studio call was made, read or write)
- [ ] Every script read back after writing in Studio
  Not applied. The Game Master applies new\ in Edit and checks bytes and djb2 for each row and the digest 2884464183. Offline, all four new files start with --!strict, are LF only and end with their `return <Module>`.
- [x] Remote cross-reference (R1): no remote touched; remote-audit 0 on the copy
- [x] Purchase-finished handlers UI-only (R2): none touched; ProcessReceipt assignments unchanged (remote-audit 0)
- [x] Every handler rate-limited and validated (E5, R3): no handler touched
- [x] DataStore writes (E4): none touched; SCHEMA_VERSION = 3 (unchanged)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). The game code adds no number: it reads Config.Character.Rig through CharacterRig. The probe's FEET_SLACK, OLD_FEET, FLOOR_PROBE and STAND_SECONDS are test values, as the probe's other test constants are.
- [ ] Instances proved with search_game_tree / inspect_instance
  No instance created; no Studio call in this run.
- [ ] get_console_output
  No Studio call in this run.
- [x] Offline: StyLua --check 0 (live control 1); Selene 0/0/0 (live control 1 error); mirror-gate PASS on a copy; the digest calculator reproduces 1850393607 before it computes 2884464183
- [x] Config.IsStudio guards and switch lines are byte-identical and in order in all four files. CosmeticFx's only new guard line is _SetFeet's own assertStudio. Live is unaffected: CosmeticFx and CosFxService load only under Theme.KitArt.Enabled, and Wardrobe only under Theme.Wardrobe.Enabled; the Theme row had no other reader.

ISSUES:
#1 [LOW]: The finding's 3.05 is a misread of the floor
Location: reports/v1/experience-designer-s11-f-review.md, punch list #1 ("floor (SpawnLocation top) 207.700, a gap of 3.05")
Expected: the floor is the part the character stands on, Terrace_Top at 207.500, so the gap is 3.25.   Actual: the SpawnLocation (top 207.7) has CanCollide false and Transparency 1 (world/10_zones_core.luau:54). The SpawnTile is not solid either.
Impact: none after this fix. Taking the proposed 3.05 would have floated every ring 0.2 above the floor.
Fix: experience-designer / Game Master — note the corrected 3.25 when the F review is closed.

#2 [LOW]: Docs still name RootAboveFeet 3.4
Location: reports/v1/roblox-architect-slice11-vfx.md lines 290, 344 and 605; T-Interactive/games/voxelwars/tools/kit/make_fx_filing.py line 29 (docstring)
Expected: "Feet is the root less CharacterRig.RootCenterY() (3.25 for this rig)".   Actual: "the root minus RootAboveFeet (3.4)".
Impact: the next reader copies the tool's rig again.
Fix: architect / Game Master — one line in each. make_fx_tex.py:758 describes the tool's own rig and can stay.

#3 [LOW]: C39's standing tolerance is as big as this fault
Location: ServerStorage.VoxelTest.MetaHarness, STAND_TOLERANCE = 0.15 (line 1442)
Expected: a standing check that would see a 0.15 stud error.   Actual: |legBottom - ground| and |FeetY - ground| may each be off by 0.15.
Impact: none now. The new C134 Aura check holds Feet frames at 0.05.
Fix: luau-scripter (a later round, if wanted) — STAND_TOLERANCE 0.05. The measured town stand is exactly 3.250.

#4 [LOW]: C134 mark 8's row in the spec does not name the Feet check
Location: roblox-architect-slice11-vfx.md, Checks, C134 row 8 (Aura)
Expected: "hub: your aura's and a WinFx_Beam preview's Feet attachments at the floor under you plus their template heights within 0.05 (control _SetFeet(3.4))".   Actual: emitters, rates and tiers only.
Fix: architect / Game Master — add the clause.

WAITING ON AIDEN:
- None

TOTAL: 4 scripts, 5355 lines (Theme 2268, CosmeticFx 1261, CosFxService 550, FxProbe 1276), prepared offline, nothing applied
READY FOR REVIEW
