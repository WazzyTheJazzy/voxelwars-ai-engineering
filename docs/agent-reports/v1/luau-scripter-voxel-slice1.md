=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, round voxel3d, slice 1 (game root T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-voxel-slice1.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md (plan: C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md)
Mode: E cross-cutting
Task: Theme switches, RigPreview, Icon3D, AnimationPlayer additions, PropClips, ChestCutscene and its Rewards integration, cutscene sounds, harness checks C50, C51 and C53.

All nine items are written in Studio and read back. No play session has run, as you asked. I tested the code on clones in Edit, with stand-ins for the player, camera and GUI: all rarities match before the lid, every exit restores, and the 2D fallback plays. Nobody has seen or heard any of it.

With the switches off, a published server never requires ChestCutscene, Icon3D, RigPreview or CutsceneProbe. I checked this on a clone with the switch forced off: `Reveal.Times.End` is 2.3, the Reveal sound rows are today's ids, and the new sound rows do not exist. The Locker keeps its old path, including its two leaks, until `Voxel3D.Enabled` is true.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.ChestCutscene (ModuleScript, 1592 lines) — the 3D reveal: one clock, cues, stage, chest, rig, real item, skip, Stop
- StarterPlayer.StarterPlayerScripts.Controllers.Icon3D (ModuleScript, 508 lines) — pooled viewports on icons, budget and turns, SetIcon hook, portraits
- StarterPlayer.StarterPlayerScripts.Controllers.RigPreview (ModuleScript, 209 lines) — Clone, Show, ShowCharacter, Clear, HeadItem
- StarterPlayer.StarterPlayerScripts.Controllers.PropClips (ModuleScript, 289 lines) — plays chest clips; the data format is at its top
- StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe (ModuleScript, 413 lines) — Studio only: the client half of C50, C51 and C53; required only under Config.IsStudio
- ReplicatedStorage.Shared.PropClipData (ModuleScript, 8 lines) — empty and valid, for the designer's exporter

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Theme (ModuleScript, 710 -> 909 lines) — the two switches, Voxel3D, Cutscene, Reveal.Times.End follows the cutscene, End2D [surgical]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1422 -> 1443 lines) — cutscene sound rows, applied only while Cutscene.Enabled [surgical]
- Controllers.AnimationPlayer (ModuleScript, 713 -> 800 lines) — public Play, SetPaused, EventsOf; events kept from clip data; rows for unlisted clips made locally, so Config and cue numbers stay as they are [surgical]
- Controllers.UIKit (ModuleScript, 997 -> 1007 lines) — SetIconHook; SetIcon calls the hook if one is set [surgical]
- Controllers.RewardFx (ModuleScript, 427 -> 440 lines) — ClearPulse [surgical]
- Controllers.Rewards (ModuleScript, 1456 -> 1620 lines) — startCutscene with its hooks, cutsceneFailed, 2D end moved to End2D, previewRoll split out of the preview path, _TestApi [surgical, 14 edits]
- Controllers.MetaUI (ModuleScript, 1474 -> 1553 lines) — sync3D on panel open and close, class portraits and chips from the row, Locker on RigPreview, setCutsceneHidden, probe init in Studio [surgical, 12 edits]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 2841 -> 2999 lines) — clientEvidence command, C50, C51, C53 [surgical]
- Not changed: CrateService (6123 bytes, identical to the committed mirror), server roll, wallet, ledger, remotes, schema, the Map.

REMOTES:
- None. No remote was added or changed.

INTERFACE CONTRACT:
- Attributes: IconKey (string), already saved on all first-slice hosts. No new attribute.
- Authority: the server owns the roll, the item, the refund and the wallet. The cutscene only displays Meta_Result "Roll" data and sends nothing.
- Hooks Rewards passes to ChestCutscene.Start: SetHidden, Flash, OnItemLand, OnRarityPop, OnEnd, OnAbort, OnError, Instant, plus Manual and ThrowAt in Studio only.

Theme rows added:
- Reveal.Times: End = 4.3 while Cutscene.Enabled, else 2.3; new End2D = 2.3.
- Voxel3D:
  - Enabled, MaxAnimating 6, LowEndMaxAnimating 2, TurnSeconds 2.5, SettleSeconds 0.25
  - Ambient, LightColor, LightDirection, ViewportZIndex 0, CameraFov 28, CameraFrom, CameraMargin 1.12
  - ClipFadeSeconds 0.12, PortraitCamera { Height, Distance, LookY }
  - Panels { UpgradesPanel, CratesPanel, ClassesPanel }, ModelKeys { Crate_Wood -> Chest_Wood, Crate_Gem -> Chest_Gem }
  - DefaultMotion "Bob", Motions { Spin, Bob, Swing, Bounce, Flap, Wobble }, KeyMotion (6 upgrades, 2 chests)
- Cutscene:
  - Enabled, StagePosition (0, 5000, 0)
  - Times { Wipe 0, Drop 0.3, Rattle 1, LidOpen 2.2, Stage 2.3, ItemRise 2.6, ItemLand 3.4, RarityPop 3.8, End 4.3 }
  - CamMoves (5 rows: Shot, At, Motion)
  - Effects: AuthoredAspect, Fov, MaxFov 100, MaxDolly 1.7, WallMargin 4.5, FocusHeight 3, LowEndParticleShare 0.5, CheerBig, Wipe, Torch, RoomLight, Drop, Dust, FloorKick, CameraKick, Rattle, LockGlow, Burst, Beam, Sparkle, Shockwave, Cubes, Item, RigTurn, Grade, Dof
- Theme.Art.VoxelPalette is not added, as you said. Icon3D and ChestCutscene read it only for a mesh with no TextureID, and a nil row is fine. The designer's report gives rbxassetid://133331867971651 and bakes it into 41_file_models. The Studio console showed "Asset content representation is being generated" for that id once.

PROP CLIP FORMAT (for the designer; also at the top of PropClips.luau):
```
return {
	Version = "<anything that changes with the data>",
	Clips = {
		Chest_Burst = {
			Length = 0.6,
			Loop = false,                                 -- optional
			Events = { { Time = 0, Name = "LockPop" } },  -- optional; named fields
			Pivots = { Lid = { 0, 2.6, 2 } },             -- optional; model space, studs
			Tracks = {
				Lid = {                                   -- part name; keys in time order
					{ Time = 0 },
					{ Time = 0.2, Pos = { 0, 0, 0 }, Rot = { 112, 0, 0 }, Scale = { 1, 1, 1 }, Ease = "Out" },
				},
			},
		},
	},
}
```
- Space: the model's rest pose, its own axes, Roblox space (+Y up, front faces -Z). Model space has its origin at the base centre, the same as the manifest's `centre` and the chest Attachments in 41_file_models. Blender's (x, y, z) is Roblox's (-x, z, y).
- Keys: Pos is studs added to the pivot. Rot is degrees, in CFrame.Angles(x, y, z) order, about the pivot. Scale is a share of rest Size, about the pivot. A missing field means no change.
- Pivots: this is the one field I added to your format. A hinged lid can then turn about the hinge with two keys. Without it a part turns about its own centre, and you would need dense baked keys.
- Ease: how a key moves on to the next. "Linear" (default), "In", "Out", "InOut" or "Back".
- A part with no track stays where it is. Before the first key and after the last, the end key holds.
- The result is restPivot * T(pivot + Pos) * Rot * T((restCentre - pivot) * Scale) * restRotation, and Size = restSize * Scale. An Edit test with Rot 90, Scale y 2 and a pivot landed the lid exactly where this formula says.
- Events the cutscene reads: Land in Chest_Drop, RattleTick in Chest_Rattle, LockPop and LidOpen in Chest_Burst. A clip with none uses Effects.Drop, Rattle and Burst timings.
- Three things to author around:
  - The format has no transparency. To hide the Lock in Chest_Burst, end it at Scale { 0, 0, 0 }.
  - Chest_IdleBreath samples from the End row on, so it must not track the Lid unless its keys hold the lid open.
  - Chest_Drop's first key should be high above the pedestal. The chest is not in the room until the Drop time.

INSTANCES CREATED:
- ReplicatedStorage.Assets.Models (Folder) — 41_file_models reuses it. It held 11 children when I last read it.
- Assets.Models.Head_PumpkinHat, Head_Beanie, Head_KnightHelm, Head_Crown, Head_FlameHalo, Cape_Red, Cape_Autumn, Cape_Knight, Cape_Emerald, Cape_Phoenix, Cape_Starfall (Model) — copies of ServerStorage.Cosmetics, 1 or 2 parts each, for contract section 4. ui/30-icon3d.luau is the replay chunk. It keeps any existing name, and the filing chunk replaces a copy when a real mesh of that name arrives.
- At run time only: ChestWipe (ScreenGui under PlayerGui during the wipe), CutsceneGrade and CutsceneDof under the camera, FxMouth, FxBase, FxHands and FxLock under the stage, and CutsceneProbe.Run (BindableFunction, Studio).
- Test clones under ServerStorage._VW_Test and _VW_Off are gone; read back as absent.

ASSETS USED (all in content/assets.json `verified`; Meta.Audio rows only while Cutscene.Enabled). I picked these from their listings, and no one has heard them in the game. All loaded in Edit with a TimeLength:
- rbxassetid://9113481039 — ChestDrop, "Body Fall Wood 1", 1.26 s, ProSoundEffects
- rbxassetid://9119127069 — ChestRattle, "Shutter Bangs Rattle Shaking Wood Hits 11", 0.85 s, ProSoundEffects
- rbxassetid://9113808387 — LockPop, "Circuit Breaker Door 2", 1.04 s, ProSoundEffects
- rbxassetid://9126240449 — LidBurst, "Wood Crack Thick Splintering Bursts", 3.36 s, ProSoundEffects
- rbxassetid://9120715547 — ItemRise, "Whoosh Fast Swish By 2", 2.10 s, ProSoundEffects
- rbxassetid://1841391669 — RevealUncommon, "Wipsy La La Sting 3", 4.46 s, APMOfficial
- rbxassetid://1837739099 — RevealRare, "Blue Sky Thinking (sting)", 5.88 s, APMOfficial
- rbxassetid://1837952872 — RevealEpic, "Hometown Hero Sting B", 4.37 s, APMOfficial
- rbxassetid://9045752363 — RevealLegendary, "Carmen - Toreador Song (sting b)", 3.76 s, APMOfficial
- rbxassetid://9042409054 — RevealMythic, "Day Of The Election Sting 2", 6.03 s, APMOfficial
- RevealCommon keeps 9126073001. All six Reveal rows are now distinct assets, and Epic no longer shares with LevelUp (buglist U2).
- Stage art reused: Theme.Art.StudTile (wipe tiles), Theme.Art.LightBeam (beams). Both already listed.

SCHEMA MODULE: N/A (no schema change; StatsService untouched)

FIXES APPLIED:
- N/A

C27 AND C48 (item 7):
- C48 reads Theme.Reveal.Times.End and CrateService reads the same row, so it follows the cutscene. In Studio the big roll fires at 4.5 s, and C48 now takes about 2 s longer. Its logic is unchanged and still holds.
- C27 reads no timing. It counts rolls and the wallet on the server, so the cutscene does not touch it.
- I did not run either check, because both need a play session.

VERIFICATION:
- [x] Every script read back: Studio djb2 equals the clean local copies, and --!strict is on line 1 of all 14:
  - MetaConfig 732580465, PropClipData 1312724483, Theme 2639035057, MetaHarness 1281952281
  - AnimationPlayer 3168581136, ChestCutscene 136971878, CutsceneProbe 4206624347, Icon3D 3787282449
  - MetaUI 789607438, PropClips 2669218965, RewardFx 2300608115, Rewards 3019239026, RigPreview 2945764166, UIKit 1522670394
- [x] Remote cross-reference: no remote changed; nothing new fires or listens.
- [x] Purchase-finished handlers: none added. ProcessReceipt assignments in place: 1 (ReceiptService).
- [x] Every handler: no server handler added. clientEvidence is a harness command behind the BindableFunction, Studio only; it type-checks its arguments.
- [x] DataStore writes: none touched. SCHEMA_VERSION = N/A.
- [x] No magic numbers outside Theme in new game code (the probe's sample times are test data); no loadstring; no permission flag false; no wait(, spawn( or TODO in the new modules.
- [x] Instances proved: ui/30 returned "IconKeys set=0; models copied=11"; Assets.Models listed by name; no leftover test folders, Remotes folder or Sfx sounds.
- [x] Gate-clean: StyLua --check clean; Selene 0 errors, 0 warnings. `foreman mirror-gate` on a scratch copy of the mirror plus these files: PASSED, 83 scripts, 0 findings. The real mirror is not refreshed; that step is yours.
- [x] Console: the only errors are two Assistant lines ("StreamingMinRadius", "AvatarUnification"), not from these scripts. One thread from my first test is parked for good in Edit: a clone's Net waiting for Remotes. It has no effect and ends with the Edit session.
- [ ] The --strict analyzer
  No analyzer on this machine. Selene and StyLua parse the files; types are unchecked.

Edit tests on real source, on clones with stand-ins:
- C50 logic: all six rarities on both chests, 10 samples from 0.15 to 2.19 s: every digest identical, no mismatch.
- C51 logic: Nice, Wear, Timeout, Mode, Character, NewRoll, Skip and Error all took over and then restored everything, with no differences. A missing chest played the 2D reveal, and the Error exit showed the 2D end frame.
- Real clock in Edit, Gem Mythic: sounds in the storyboard's order; 2D Crate and Glow hidden and the name not yet shown at 1 s; by 4.65 s the reveal had ended, with the name, rarity, WEAR and NICE showing. The wallet hold and release were not read in this test.
- Items: Head_Crown (saved copy), Cape_Red (saved copy), a Skin row and a Hair row (HeadItem), a Title row (icon card). All built and moved through hands to Anchor_ItemRest.
- Screen shapes: at 1920x1080 and 844x390 the shots are as authored at FOV 70; at 390x844 they pull back to the wall limit with FOV 100. Numbers only; no eye on it.
- Reduced motion plus low-end: no chest rattle, no cubes, no DepthOfField. The camera-kick and wipe lines of that check could not fail, so those two rules are in the code but unproven.
- Icon3D: 14 mounts stay at 6 moving (2 on low-end, 0 paused), and turns stay in budget over 6 s. After ReleaseTree it holds 0 live, 0 moving, slots pooled, and rigs at 0 one frame later. The image is restored, and a key with no model leaves the host's image in place.
- Locker: no re-clone while the look is unchanged, a re-clone when it changes, tags stripped, Clear leaves nothing.

NOT CHECKED, NEEDS A PLAY SESSION:
- Anything by eye or ear: the shots, the look of beams, shockwave and cubes, wipe tiles, viewport lighting and the three-quarter pose, whether the vault reads at y 5000 with the hub's Lighting, every sound.
- The real chest meshes, palette texture, cape tint, and hat and cape orientation in the item slot. I tested with box stand-ins for the chests, because no mesh was imported yet.
- Real clips: all Cut_ and Class_ clips are missing, so each warns once and the rig idles. Item.HandsHeight 7.6 is a guess until Cut_HoldAloft exists.
- PlayerModule's GetControls Disable and Enable: the stand-in player has none, so that path only warned.
- Real GuiService.TouchControlsEnabled, real ScreenGui hiding through MetaUI.setCutsceneHidden and panel return, MetaUI.sync3D, real ReducedMotion and SavedQualitySetting.
- Real exits: button clicks, the 30 s timeout, a real match start, a real death, a respawn, tap to skip. The probe's Nice, Wear and Timeout rows all run closeReveal, its Mode row sets the attribute on the client, and its Character row calls the abort path.
- Coins flying to a wallet pill in a disabled ScreenGui: its AbsolutePosition may be stale. I could not check this.
- Viewport and frame cost on Classes with 8 rigs and 24 chips, GraphicsTexture, AnimationPlayer ms. C50, C51, C53, C27, C48 and the C01-C49 regression.

HOW THE CHECKS RUN (needs both datamodels):
- Client chunk: `return game.Players.LocalPlayer.PlayerScripts.Controllers.CutsceneProbe.Run:Invoke("C50")`
- Server chunk: `local c = game.ServerStorage.VoxelTest.HarnessCall; c:Invoke("clientEvidence", { id = "C50", json = <that string> }); return c:Invoke("check", { id = "C50" })`
- Same for C51 and C53. C51 briefly sets the client's Mode attribute, which fires the match-start listeners on that client only. Run it in the hub. With no evidence a check fails and says why.

CONTRACT POINTS I THINK ARE WRONG OR CHANGED:
1. "Follow how the harness drives client code through HarnessCall": it does not drive client code. HarnessCall is server-to-server and no remote reaches the client side. Since you said not to touch remotes, the walkthrough carries the client's JSON across, the way it reads AnimationDebug. If you would rather have one call, it takes a Studio-only remote; your decision.
2. Section 7 says the chest cards' IconKey becomes Chest_Wood and Chest_Gem. I left IconKey as Crate_Wood and Crate_Gem and map them through Theme.Voxel3D.ModelKeys. Otherwise UIKit's load check on the flat image stops working on a published server. Nothing in the saved GUI needed changing, so ui/30 set 0 keys.
3. RigPreview.Clone with a class Look builds a fresh rig instead of cloning your character, so a portrait does not wear your hats. Skin and colours match the Classes hall mannequins. A Cos_ row applies only for Skin, Hair and Eyes; Head and Cape rows use the item slot.
4. Times.SkipFrom stays on Theme.Reveal.Times only. A second row would have been dead config.
5. The storyboard table has the cut at 0.00. I cut at Effects.Wipe.CutAt = 0.12, when the tiles fully cover the screen, so the jump is hidden. Under reduced motion, or when a new Roll replaces a cutscene, it cuts at 0.
6. The End row cheers by rarity even on a duplicate, so the character shrugs and then cheers. I followed the table. Worth a look at the gate.
7. "Cape_Voxel tinted by row Color": I set Part.Color. Whether that tints a textured MeshPart depends on the palette's alpha cells, which the designer also lists as unproven.
8. Reveal stingers run 3.8 to 6 s and LidBurst 3.4 s, and Sfx cannot stop a sound, so a stinger keeps playing after NICE. Say if you want a stop added.

ISSUES:
#1 [LOW]: Class portraits have no ClassProp
Location: Controllers.RigPreview.Clone with a class Look
Expected: maybe the hand prop the Classes hall mannequins hold.   Actual: none; contract section 3 does not name it.
Impact: Class_ clips such as Miner swing or Forager chop may look empty-handed.
Fix: luau-scripter — add it if the look gate wants it; the prop is in ClassService.addProp.

WAITING ON AIDEN:
- None. His ears on the ten new sounds belong on his play list at the first gate.

TOTAL: 14 scripts, 13,790 lines
READY FOR REVIEW

=== ADDENDUM: REAL MESHES, REAL CLIPS, PLAY TEST ===
Cycle: VoxelWars one-shot, round voxel3d, slice 1, follow-up
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Mode: B targeted fixes, then play test
State: Studio is in Edit. Nothing is committed, mirrored or published.

VERDICT ON THE LOOK:
It holds up, and the chest moment is the best thing in the game so far. The chest faces the camera, the lid opens back from its hinge, the beams come out of the mouth, and the character reaches for the lid, gets thrown back, and holds the item up. Mythic's rainbow beams and cubes look like a real payoff, and Common still looks like a nice moment rather than a let-down. Before the lid, every rarity is identical (C50).

Four limits on that verdict:
- I judged stills, taken on the real clock and on a held clock. Nobody has watched it at speed, and I cannot hear, so the ten new sounds are still unheard. Feel is Aiden's call.
- Every capture shows the Studio profile's Head_KnightHelm and a cape. It does read like a chicken, as the designer said. A rebuild is coming, and nothing here waits on it.
- The room keeps warming on a long hold (issue #4). Check this at the look gate.
- Phones are not tested. All numbers are from this PC.

BEST 8 CAPTURES (final lights and clips, in story order; folder C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\):
1. Gem chest landing, room lit by torches: mcp-Roblox_Studio-blob-1793717880970-tw7ldi.jpg
2. Third rattle, hands on the lid, lock straining: mcp-Roblox_Studio-blob-1793717883414-q0wpsb.jpg
3. Lid bursts, Mythic cubes, character thrown back: mcp-Roblox_Studio-blob-1793717885145-y8tv5o.jpg
4. Rainbow beams, cubes flying, item rising: mcp-Roblox_Studio-blob-1793717887253-p7jntg.jpg
5. Flame Halo held aloft: mcp-Roblox_Studio-blob-1793717889566-1dnxw5.jpg
6. Legendary end frame on the real clock (Ember, WEAR and NICE): mcp-Roblox_Studio-blob-1793718098036-sw9kaw.jpg
7. Classes panel, 8 posed rigs and 24 chips: mcp-Roblox_Studio-blob-1793716574078-9hsvkt.jpg
8. Chests panel, both chests in 3D beside the odds: mcp-Roblox_Studio-blob-1793716599132-opwv0j.jpg
Spares in the same folder:
- Common skin head: mcp-Roblox_Studio-blob-1793718089923-nt1i0r.jpg
- Epic cape: mcp-Roblox_Studio-blob-1793716782919-wtjco9.jpg
- Upgrades panel: mcp-Roblox_Studio-blob-1793716595057-yhiv55.jpg
- Wipe tiles: mcp-Roblox_Studio-blob-1793713506535-msjwre.jpg
- Mythic room after a 12 s hold (issue #4): mcp-Roblox_Studio-blob-1793717947755-cee9gh.jpg

BUGS ONLY THE REAL GAME SHOWED (all fixed and re-tested):
1. Controls never froze. PlayerModule here sits under StarterPlayer and has no GetControls, so W moved the character 11.6 to 16.4 studs during a reveal, while my own Frozen flag said true. The cutscene now anchors the HumanoidRootPart on this client only. With W and Space pressed in a real reveal it moved 0.00 studs, the server read Anchored false, and after NICE the character walked 8.5 studs.
2. Sfx.FadeOut did nothing. After PlayLocalSound, IsPlaying stays false and Stop has no effect. The cutscene's rows now use sound:Play(); every other row is unchanged.
   - NICE: RevealMythic went from 0.70 to 0.01 and stopped within about 0.3 s, and its volume reads 0.70 again afterwards.
   - New Roll: ItemRise, RevealMythic and LidBurst were all silent 0.15 s later, and the new ChestDrop then played.
3. A match starting during a reveal left the camera on the old humanoid, which still had a parent, so the player stayed looking at the hub. The subject now has to belong to the current character. A real Duels start put the camera on the live character at 13 studs.
4. A match start with a panel open under a reveal left touch controls off for the whole match. setCutsceneHidden now sets them from MetaUI's own state. A real start read true. C51 could not see this, so it now fails if touch ends up off.
5. Filed meshes showed their back, so hats faced away and item icons were mirrored. Theme FaceDegrees fixes this; capes stay at 0 so the player sees the outside, as you asked.
6. A flat item spun edge-on on the end frame and could not be read. It now makes one turn on the way up, lands front on, and sways 22 degrees.
7. The room was blown out with the Vault's saved lights, so I retuned them (rows below).
8. The first Gem chest was invisible during its Drop, because a big mesh first shown mid-shot arrives late. One copy of each chest now waits 60 studs under the stage for the whole session. A first Gem drop in a fresh session showed the chest.
9. The Lock flew at the camera and covered the open chest, so it now flies off to the side. The 30 s timeout also closed held captures, so it is skipped on a Manual hold.

ALSO APPLIED:
- AnimationData f63cefbae977 is installed (36 clips, 192,837 bytes, djb2 571649515), and so is PropClipData 58fcc8e9bbab (4 clips, 52,115 bytes, djb2 2187933085). Byte counts and hashes match the files on disk.
- Cut_Stagger plays at LidOpen. Cut_LidHeave and Chest_Rattle start on the same cue, and nothing moves the rig's root until the turn at ItemLand.
- Theme.Art.VoxelPalette is rbxassetid://109967565793613. The atlas swap is not done, as you said.
- Cape rows use CapeMesh_<Id> in the cutscene and in Icon3D, and Icon3D turns them to show the outside. I tested Cos_Cape_Phoenix and Cos_Cape_Starter on the Chests cards, then released them. In the cutscene I looked at Phoenix, Emerald and Starfall in captures. Knight and Autumn rolled with no warning, but I did not look at them. Red and Starter use the same path, and I have not seen either in the cutscene.
- Decisions: a duplicate holds calm after its shrug at every rarity. A neutral MouthLight runs from LidOpen at every rarity.
- A class portrait now shows a three-quarter view, and viewport light now comes from the camera's side.
- CutsceneProbe gained Hold, Seek, Release, Open, Close, Counts, State, Mount, Unmount and PauseRig, Studio only. ChestCutscene gained _PauseRig, Studio only.

THEME ROWS, FINAL:
- Art.VoxelPalette
- Voxel3D:
  - LightDirection (-1, -1.6, 0.8)
  - BackOutPrefix "CapeMesh_"
  - PortraitCamera.Yaw 32
  - ModelKeys gains 7 Cos_Cape_* -> CapeMesh_* rows
- Cutscene.Effects:
  - WarmDrop 60
  - Torch.Brightness 0.4, Torch.Range 20
  - KeyBrightness 0.8
  - RoomLight.Brightness 0.12
  - LockGlow.Brightness 1.5, LockGlow.Range 7
  - Burst.Lock { Seconds 0.42, Up 7, Gravity 34, Side -7, Forward 1.5, Degrees 420 }
  - MouthLight { #FFF2D6, Brightness 0.6, Range 10, Motion }
  - SoundFade { Seconds 0.25, Keys }
- Cutscene.Effects.Item:
  - HeadSize 2.6
  - HandsHeight 7.6, HandsForward 0.4 (the designer's values)
  - SpinTurns 1, SwayDegrees 22, SwaySeconds 3.2 (replace SpinDegrees)
  - FaceDegrees { Default 180, Cape 0, Skin 0, Hair 0, Eyes 0 }

NUMBERS (Studio on this PC):
| Measure | Hub | Upgrades | Classes | Chests | Cutscene |
|---|---|---|---|---|---|
| Icon3D live / moving | 0 / 0 | 6 / 6 | 32 / 6 | 2 / 2 | 0 / 0, no panel open |
| Preview rigs | 0 | 0 | 8 | 0 | 1 |
| AnimationPlayer ms, average | 0.153 | 0.128 | 0.149 | not read | not read |
| AnimationPlayer ms, peak | 0.163 | 0.128 | 0.163 | not read | 0.125* |
| GraphicsTexture MB (budget 160) | 92.0 to 93.5 | 93.4 | 93.6 | not read | 91.9 to 92.0 |
| Frame ms, average | 44.44 | 44.45 | 44.45 | 44.43* | 44.58* |
| Frame ms, worst | 46.4 | 47.0 | 47.5 | 47.4* | 57.0* |
*From the earlier run, before the last light changes.
- Frame time cannot compare these states: it sits at 44.4 ms (22.5 fps) in every one, including the empty hub, so it looks like a Studio cap. I can only say that nothing exceeded the cap except a single 57 ms frame during a reveal. A phone would need its own test.
- Texture headroom is about 66 MB. The cutscene adds nothing measurable because Preload and the warm chests load at the start of the session, so the hub figure already includes them. Before batch 4 and the new palette the hub read 85.4 to 85.8 MB.

ANIMATIONDATA ON CLIENT MEMORY (you asked):
- AnimationData takes about 578 KB of Luau heap once required (three requires of a clone: 1,004 KB, then 578 and 579 KB). The first require took 18 ms and later ones about 1 ms.
- PropClipData takes about 175 KB (316 KB on the first require, 5 ms).
- This is not a concern: about 0.75 MB in all, against a client measured in hundreds of MB. The figure is Luau heap only, so the script's bytecode is not in it. Measured on this PC; a phone will run the first require several times slower, by my estimate.
- One thing to know: AnimationData loads on every client even with the switches off, so a published build's clients carry the extra heap while the new clips go unused. PropClipData loads only when the cutscene is on.
- Your mirror dump will notice the 193 KB file: lower PAGE_SIZE if a page truncates.

CHECKS:
| Check | Result | Evidence |
|---|---|---|
| C50 | PASS | samples=120 times=10, no difference; one digest set across all 12 crate and rarity runs |
| C51 | PASS | exits=8, fallback2D=true, touch back on, failed=[] |
| C53 | PASS | limit 6; Classes live 32 moving 6, Chests 2/2, Locker 0/0, Upgrades 6/6; 0 live after each close |
| C21 | PASS | migrate cases failed=[] of 5 |
| C27 | PASS | 5 real Crate_Open rolls, HubGold -1050 (refunds 200), pity 16 expect 16, badRows 0, notOwned 0 |
| C44 | PASS | 6 cases, pay path rise=46 passGold=23 |
| C45 | PASS | Gold, Gems and ledger deltas 0, profile ops 0 |
| C46 | PASS | ledger granted/already/granted, prompts=0 |
| C47 | PASS | temporary rows=6, prompts on them=0, control prompts=1 |
| C48 | PASS | bigRoll at 4.62 s (reveal 4.30 s), early=0, restricted code=policy |
| C49 | PASS | 4 modes with OnDeath, headlines correct |
- The server judged all of these on the build before the last row change (FaceDegrees), which touches only the item after ItemRise. After that change I re-ran C50, C51 and C53 on the client: no mismatch, no failed exit, panels as above. I did not pass that second run through the server check.
- I ran only C21, C27 and C44-C49 as regression, as you asked, not the whole of C01-C49.
- C27's rolls were real and the snapshot took them back: restore returned 41,702 gold, 4,660 gems, Xp 577, LV 3, and a new session read the same wallet.

REAL EXITS (real clicks and keys, compared with a State read taken before the reveal):
| Exit | Result |
|---|---|
| NICE (real click) | camera, subject, FOV, HUD, panels, touch and stage all restored; character walks |
| NICE with Chests open | panel comes back, touch stays off under it; closing it restores everything |
| WEAR (real click) | restored. A preview does not send an equip, so the real equip call was not exercised |
| Tap to skip (real click at 1.2 s) | jumped to the end frame with name and NICE; restored after NICE |
| 30 s timeout (nothing pressed) | closed at 30.07 s, restored |
| Real match start (Duels, with and without a panel) | reveal gone, camera on the live character, unanchored, touch on; back in the hub restored |
| Real death, first life | reveal closed at once, everything restored; the corpse then stays (issue #2) |
| Real death, after a match | reveal closed, respawned in 1.6 s, unanchored, camera on the new character |
| New Roll over a reveal | replaced cleanly with its sounds cut, using a real 5-roll run and a preview |

GATES AND STATE:
- Studio equals my clean copies: all 16 files of this slice match by bytes and djb2.
- StyLua clean. Selene 0 errors, 0 warnings. `foreman mirror-gate` on a scratch copy of the mirror plus these files: PASSED, 83 scripts, 0 findings. The real mirror is yours to refresh.
- Hashes: Theme 2307546153, ChestCutscene 2582790495, Rewards 2931962985, Sfx 2953537821, Icon3D 2819480531, RigPreview 4246247675, MetaUI 2269115079, CutsceneProbe 3603878877, MetaHarness 1715997630; unchanged: MetaConfig 732580465, AnimationPlayer 3168581136, PropClips 2669218965, RewardFx 2300608115, UIKit 1522670394.
- Studio is in Edit, with no `_VW_` instances left. Last play session: 0 warnings, 0 errors, apart from the MCP's own "changed camera type" lines.
- The Edit console history is not empty and cannot be cleared from here. It holds 25 older warning and error lines: the two Assistant errors from the first report, my stand-in Edit tests, one Assistant error from a probe chunk of mine, and three "Asset content representation is being generated" lines. Captures from after batch 4 show the palette texture working.
- CrateService is unchanged at 6123 bytes. No server roll, wallet, ledger, remote, schema or Map change, and I made no Publish. Nothing moves currency in preview. C27 was the only real roll, and it was restored.
- Switches off: the new Sfx branch and MetaUI line never run, and the new modules are never required. I did not re-run the forced-off clone test from the first report after these edits.

NOT VERIFIED:
- Motion at speed, and every sound by ear.
- Any phone: memory, frame time, touch, narrow screens. Mouse only here.
- The 2D fallback and the Error exit were only exercised through the probe.
- Coins flying into a wallet pill in a hidden ScreenGui: I saw the "Duplicate: +N" line but not the flight.
- Reduced motion and the low-end path in a real session.
- The real equip from WEAR.

ISSUES:
#1 [LOW]: Class portraits have no ClassProp (carried over, left for the look gate)
Location: Controllers.RigPreview.Clone with a class Look
Expected: maybe the hand prop.   Actual: none. The designer also says Medic and Builder need one to read.
Impact: Class_ clips look empty-handed on their cards.
Fix: luau-scripter, if the look gate wants it.

#2 [MEDIUM]: A first-life death in the hub never respawned
Location: server, CharacterService / LobbyService; not from this slice. In Main.server.luau, OnDied should send the player to the lobby after LobbyRespawnDelay 1.5
Expected: respawn in 1.6 s, as happens after a match.   Actual: in a fresh Studio session with no reveal running, Humanoid.Health = 0 left the corpse for the full 12 s I waited, and for 25 s in another run. After one match the same death respawns in 1.6 s.
Impact: if this also happens on a real server, a player who falls off the hub in their first life is stuck. I don't know whether it does; a Studio join order may be the cause. I did not investigate further, because it is server code outside this task.
Fix: luau-scripter, on your word. Check first whether setupCharacter ran for that first character.

#3 [LOW]: A notice can cover the item name on the end frame
Location: Controllers.Rewards / MetaUI notice, same screen spot as ItemName
Expected: the name stays readable.   Actual: a "Coming soon" banner sat over the name at the end of my real rolls (capture mcp-Roblox_Studio-blob-1793717828273-acggn7.jpg). My harness run probably queued it (C47's nil-id rows), but I did not trace it.
Impact: any notice arriving during a reveal could hide the name.
Fix: luau-scripter — hold notices until the reveal closes, if you want it.

#4 [LOW]: The room keeps warming during a long hold on the end frame
Location: Theme.Cutscene.Effects.RoomLight
Expected: a steady room.   Actual: at Legendary and Mythic the room is close to neutral about 6 s in, and orange or pink by 12 to 55 s. One Legendary frame was still neutral at 10 s and orange at about 55 s, on the same settings. I read this as slow light settling in the renderer at this frame rate, but I did not prove it. The name, item and buttons stay readable. A faster machine may reach the warm look sooner, so it may be what players actually see.
Impact: Mythic looks like a red room rather than a lit one. Some may like it.
Fix: experience-designer or Aiden at the look gate; RoomLight.Brightness is the one row. Compare captures 6 and the 12 s spare.

WAITING ON AIDEN:
- None. His eyes and ears on the feel belong to the slice gate.

TOTAL: 9 scripts changed in this round, plus the 2 clip modules installed
READY FOR REVIEW

=== ADDENDUM 2 (fix round) ===
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-voxel-slice1.md
Mode: B targeted fixes (review, first-life death, notices, room) and D extension (CosmeticService)
Task: the six items of the fix round.

All six items are done in Studio. Every check asked for passes. No Publish. The real mirror is still from 10:08 today and needs a refresh before anyone reads it as this build.

ITEM 1: REVIEW. All 7 issues applied with the reviewer's replacement code, no changes to it.
- C50 PASS: samples=440, times=10, 22 cases on each of the 2 chests, no mismatch, no stalled clock.
- C51 PASS: exits=8, fallback2D=true. It now compares root anchored, wallet hold and reveal shown.
- C53 PASS: limit=6. Classes live 32, moving 6, rigs 6. Crates 2/2/0. Locker 0/0/1. Upgrades 6/6/0.
- Controls, run first in a fresh session, each failed as it should: C50 one digest changed; C50 stalled clock; C50 one chest only; C51 root left anchored; C53 8 rigs moving; C53 Upgrades mounted nothing.
- One control of mine did not apply: "C50 no duplicates" missed its target row, so it still passed. That was my control, not the check. "One chest only" covers the missing-row path.
- #5: Return on the end frame closes, Return at 1.2 s skips to the end, ButtonA on the end frame closes. ButtonB not pressed.

ITEM 2: FIRST-LIFE HUB DEATH. Reproduced, cause proved, fixed. Not behind a switch.
- Repro in a fresh session: JumpHeight 7.20 (Config says 4.3). After Health = 0: state Dead, root not anchored, torso CanTouch true, so the Died hook never ran. No respawn in the 25 s I watched.
- Trace with temporary prints (removed since; source hash went back to its old value before the fix):
  Char Init players 0 nil / Server ready / LoadCharacter before Partydude896 nil / LoadCharacter after Partydude896 Partydude896 / Char PlayerAdded Partydude896 Partydude896. No setup line and no CharacterAdded line.
- Cause: LobbyService's PlayerAdded handler ran first and finished LoadCharacter before CharacterService's PlayerAdded handler connected CharacterAdded. The first character therefore never got setupCharacter: no tuning, no Died route.
- Your reading was close, but the GetPlayers loop had 0 players at Init in this run, so that was not the path here. It is the same hole and the fix covers it. The reviewer's read assumed the handlers run in connect order; they did not.
- Fix: CharacterService.Spawn calls setupCharacter on the loaded character after LoadCharacter. A weak `wired` table stops a second run when CharacterAdded also arrives.
- After the fix: first-life JumpHeight 4.30. Health = 0 gives root anchored and CanTouch false, new character in about 1.8 s. Void fall on the second life respawns in 1.59 s. With both switches off, first-life respawn 1.83 s.
- Can a real server hit it? Yes by reading, and I expect it on most joins: nothing in the path is Studio-only, and a real player joins after both handlers are connected. I cannot run a real server from here. One thing could differ: if LoadCharacter yields longer on a live server, CharacterService's handler could connect in time on that join.
- A quick test on any build without this fix: first-life jump height. 7.2 means it hit, 4.3 means it did not.
- Players will see one change: the first life now moves like every later life, so its jump drops from 7.2 to 4.3.

ITEM 3: NOTICES. Held on the cutscene path only.
- A refused equip during a reveal never showed in 4.5 s, then "You don't own that yet" showed after the close.
- A banner already up when the reveal starts is hidden at the cut (visible before, hidden 0.5 s in), so it is cut short.
- With the switches off, a notice during the 2D reveal shows at once, as today.

ITEM 4: WHAT YOU WIN IS WHAT YOU WEAR. Done. Switch off keeps today's path.
- Helm measured against the head: (0, 0.1875, -0.0938) with a half turn, the designer's pose.
- Offsets: KnightHelm y -0.75, Beanie 0.2, PumpkinHat 0.2, Crown 0.55, FlameHalo 0.8. All 7 capes hang from (0, 1.5, 0).
- Cape: Motor6D CapeJoint on Torso, C0 (0, 1.125, 0.47), C1 (0, 1.5, 0.0938), sway about 6 degrees.
- Hat and cape parts: CanCollide, CanQuery and CanTouch false, Anchored false, Massless true.
- I read all 25 hat and cape captures. One fix came of it: Flame Halo lowered from 1 to 0.8. Its tips still cover part of the name tag from close up (issue #5).
- The new steel helm reads as a helm, visor forward. The other hats sit right. No cape clips the torso or arms in these still poses.
- Deviation from "front and three-quarter" on capes: from straight in front a cape is only a sliver below the hand, so only Red has a straight front shot. Autumn and Emerald have back and front three-quarter. Knight and Starfall have back three-quarter and front three-quarter. Phoenix and Starter have only back and back three-quarter.
- Several captures with grey stone and dim torches were shot in a run seconds apart; the last of that run is warm again. That looks like the same light delay as item 5, in the hub. I did not chase it.
- SeenByOthers in the Locker shows Crown + Starfall meshes with the CapeJoint. RigPreview's item slot and the cutscene rig wear the same meshes.
- Other players' view: server-dressed hub bots show the mesh hats and capes on this client, with sway on Bot_2 and Bot_3. Bot_3 had no hat. A second real client was not tested.
- C39 PASS (legBottom=201.50, failed=[]; it needs hubBots 3 first). C40 PASS (schema=3, hatHeight=0.95, indexAll=44). C30 PASS (Cos_Cape=Cape_Red, Cos_Title=Title_Rookie, capePart=true, title "Rookie", lockerOps=2), wearing the mesh cape.

ITEM 5: ROOM WARMING. Cause found, now close between 4.3 s and 30 s.
- Cause: world lights and the shell's sun shadow reach the screen 10 to 20 s after the cut. The rarity colour was missing at Stage and the room turned red later.
- Fix: the Vault shell casts no shadow. Rarity is now a ColorCorrection tint from Stage (FX.RoomTint.Share: Common 0, Uncommon to Legendary 0.3, Mythic 0.22). Torch Range 10. The RoomLight code is gone. Low-end devices now also get the tint; they still skip depth of field.
- Mean RGB of the same regions:
  Before, 4.1 s: pillar 197,171,133, floor 60,46,37. Before, 30 s: pillar 204,157,118, floor 39,29,28.
  Rare, 4.3 s: pillar 159,153,133, floor 48,41,38. Rare, 30 s: pillar 167,161,140, floor 56,48,42.
  Mythic, 4.31 s: pillar 197,146,120, floor 59,39,34. Mythic, 30 s: pillar 205,153,126, floor 70,46,37.
- Hue holds. By 30 s pillars are about 4% brighter and the floor about 19% brighter. A beam crosses the wall region, so I dropped the wall from the comparison.
- The rose tint is already there at the 2.75 s Stage capture. Mythic reads rose, not red. If it is still too much, RoomTint.Share.Mythic is the one row.
- Still different (issues #6 and #7): beams look long and strong at 4 to 8 s and shorter by 12 to 30 s, and the chest interior is lit only by beams at 4.3 s.
- Class props: each portrait holds Item_<Kit[1]>, the same voxel models as the game's held items. Brawler, Scout, Tank: WoodSword. Builder: Wool. Miner: WoodPickaxe. Knight: StoneSword. Forager: IronAxe. Medic: GoldenApple. All 8 present. Small at card size, but they read.

ITEM 6: CHECKS, REAL ROLLS, FORCED OFF.
- Regression all PASS: C21; C27 (rolls=5, HubGold delta -530, refunds 720, pity 2, badRows=0, notOwned=0, Badge_Crates=2); C39; C40; C44 (6 cases, rise=46, passGold=23); C45; C46 (granted/already/granted, prompts=0, wasOwned=true); C47 (temporary rows=6, prompts on them=0, control prompts=1); C48 (bigRoll at 4.62 s, reveal 4.30 s, early=0, restricted code=policy); C49.
- Real rolls by real clicks on CratesPanel's OpenButton:
  Wood: 41,702 to 41,532 gold (-250, duplicate Iron Uncommon, +80 refund).
  Gem: 4,660 to 4,570 gems (-100, duplicate Autumn Cape, +10 refund).
- Both came up duplicates, so WEAR was hidden and the real equip from WEAR is still not exercised.
- Restored: 41,702 gold, 4,660 gems, Xp 577, LV 3, Head_KnightHelm, Cape_Starter, no title. C30's grant leaves Cape_Red and Title_Rookie owned on the test profile, as every earlier walkthrough did.
- Forced off. Deviation: a full play session with both Theme switch lines set to false, instead of a clone. That is a stronger test. Restored afterwards and the hash verified.
  Rewards: 2D Crate at 1 s, HUD on, camera Custom, no Vault, NICE at 2.44 s, not anchored. Reveal End 2.30 = End2D. No cutscene sound rows, Sfx 26 rows.
  CosmeticService: old path. Hat is a Model with a UnionOperation Handle at (0, 0.85, 0) = HeadOffset. Cape is a Model on Torso, C1 (0, 1.5, 0).
  CharacterService: the fix stays active, JumpHeight 4.30, respawn 1.83 s.
  C39, C40, C21, C49 PASS. Probe Run and CutsceneWarm absent. Logs: 0 client, 0 server. AnimationPlayer's clip skip was confirmed by reading only.
- Final state: Edit mode, 0 `_VW_` leftovers, selection empty. Last play session's console has only the 3 ready lines. C51 sessions log 2 planned lines (a planned error and the missing-chest fallback). An earlier Edit console also showed one "Asset content representation is being generated" line from the engine. Wallet restored as above.

HAT AND CAPE CAPTURES (full paths):
Knight Helm
- front: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721246235-c5vrbn.jpg
- three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721247658-8xharl.jpg
Beanie
- front: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721284404-kg6wm7.jpg
- three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721285472-l007d0.jpg
Pumpkin Hat
- front: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721287383-ywwuar.jpg
- three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721288494-f84nm2.jpg
Crown
- front: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721290358-tue8ys.jpg
- three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721291475-yikc9d.jpg
Flame Halo (final height)
- front: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793722024085-oz5idm.jpg
- three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793722765016-w2c31h.jpg
Red Cape
- front: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721321744-g9mts9.jpg
- back three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721322958-abhpxd.jpg
- side: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721324155-5bn83t.jpg
Autumn Cape
- back: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721474679-ghogpu.jpg
- front three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721475786-7evts4.jpg
Emerald Cape
- back: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721477919-45ae73.jpg
- front three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793722766483-top6hg.jpg
Knight Cape
- back three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721480008-qiny63.jpg
- front three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793722767951-7zhzin.jpg
Phoenix Cape
- back: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721482103-p0i8yc.jpg
- back three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793722769522-67z21h.jpg
Starfall Cape
- back three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721484189-1670qi.jpg
- front three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793722772597-9dpo3o.jpg
Starter Cape
- back three-quarter: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793721984144-766ydg.jpg
- back: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a062a4e4-8948-4a78-82f8-2ead888cd3c3\tool-results\mcp-Roblox_Studio-blob-1793722771086-lfxxfh.jpg

OTHER CAPTURES (same folder, file mcp-Roblox_Studio-blob-<id>.jpg):
- Locker SeenByOthers: 1793721502372-y94dt4
- Crown + Starfall from behind: 1793721534104-urdu9h
- Hub bot: 1793721590762-s7lokp
- Classes with props: 1793721990708-zdgdd7
- Rare: Stage 1793722028100-5dkfug, 4.3 s 1793722029656-91sg86, 30 s 1793722055391-qrnzeh
- Mythic: Stage 1793722082462-w386ij, 4.31 s 1793722084065-cqaavx, 30 s 1793722109710-im67dy
- Mythic on the real clock: 4.4 s 1793722159705-bxu608, 8.4 s 1793722164774-u2kn5p
- Real Wood roll: 1793722328420-9q499i
- Real Gem roll: 1793722337769-ywewpk
- Forced-off 2D reveal: 1793722580086-tcit39

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (before = the mirror from 10:08 today; bytes and hash are the final Source, Studio equals tree)
- ServerScriptService.Server.Services.CharacterService (ModuleScript, 235 -> 246 lines, 7350 bytes, 1392727338) — first-life setup. [surgical]
- ServerScriptService.Server.Services.CosmeticService (ModuleScript, 470 -> 516 lines, 15970 bytes, 1401387847) — filed hat and cape meshes behind the switch. [surgical]
- ReplicatedStorage.Shared.Theme (ModuleScript, 970 -> 1009 lines, 35675 bytes, 2015145447) — Worn rows, RoomTint, Torch range, ClassProp. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.ChestCutscene (ModuleScript, 1666 -> 1673 lines, 51107 bytes, 3436118483) — room tint, no shell shadow, preload, RoomLight code removed. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 1557 -> 1569 lines, 50897 bytes, 166697985) — notices held during a reveal, class prop key. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.Rewards (ModuleScript, 1639 -> 1665 lines, 47105 bytes, 2831403566) — gamepad and key skip and close. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.RigPreview (ModuleScript, 214 -> 245 lines, 7656 bytes, 3692807180) — AddProp. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.Icon3D (ModuleScript, 514 -> 523 lines, 14267 bytes, 934609768) — MountRig prop key. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer (ModuleScript, 800 -> 799 lines, 24070 bytes, 3161944244) — paused in DebugState, ROUND_CLIPS_ON skip, EventsOf removed. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe (ModuleScript, 454 -> 538 lines, 16986 bytes, 1115640923) — reviewer's C50, C51, C53 code, plus Orbit, State, Mount, Unmount, PauseRig test tools. [surgical]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 3002 -> 3039 lines, 94160 bytes, 1561205075) — reviewer's C50, C53, C51 clause, metaGrant wear. [surgical]

REMOTES:
- None added or changed.

INTERFACE CONTRACT:
- N/A. Contract line 44 (RoomLight) is now stale; RoomTint replaces it.

INSTANCES CREATED:
- None

ASSETS USED:
- None new in this round.

SCHEMA MODULE: unchanged, no saved shape changed.

FIXES APPLIED:
- #1 [MEDIUM] CutsceneProbe, MetaHarness, ChestCutscene — C50 varies new, duplicate and one item per slot, and sees a stalled clock — VERIFIED: C50 PASS and 3 controls fail.
- #2 [MEDIUM] CutsceneProbe, MetaHarness — C51 reads the root anchor, wallet hold and reveal — VERIFIED: C51 PASS and the root-anchored control fails.
- #3 [MEDIUM] CutsceneProbe, MetaHarness, AnimationPlayer — C53 fails on an empty panel, runs past two turns, reads what really moves — VERIFIED: C53 PASS and 2 controls fail.
- #4 [MEDIUM] ChestCutscene — every item template preloaded — VERIFIED by reading only; no slow-link test.
- #5 [MEDIUM] Rewards — Return, ButtonA and ButtonB skip then close — VERIFIED: Return twice, ButtonA once.
- #6 [LOW] AnimationPlayer — new clips skipped when both switches are off — VERIFIED by reading only.
- #7 [LOW] AnimationPlayer — EventsOf removed — VERIFIED: gates clean after removal.

VERIFICATION:
- [x] Every script compared after writing: Studio hash equals tree hash; --!strict on line 1
- [x] Remotes unchanged (R1); no new handler or client caller
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt untouched; CrateService still 6123 bytes
- [x] No handler changed (E5, R3)
- [x] No DataStore code touched (E4); SCHEMA_VERSION unchanged
- [x] New tunables are Theme rows; no loadstring (E3); no permission flag false (E2)
- [x] Mesh instances proved on the server and on this client in play
- [x] Last play session's console clean; StyLua OK; Selene 0/0/0; mirror-gate PASS on a scratch overlay of the tree (83 scripts, 0 blocking)

NOT VERIFIED:
- A real server and a second real client
- ButtonB
- Phones, a throttled link and real low-end devices
- Hats and capes at running speed; every capture is a still pose
- Sound by ear
- The real equip from WEAR, because both real rolls were duplicates
- Coins flying into the wallet pill in real time

ISSUES:
#5 [LOW]: Flame Halo tips cover part of the name tag from close up
Location: Theme.Voxel3D.Worn.Head.Head_FlameHalo
Expected: name readable.   Actual: 2 or 3 letters hidden at a close camera. Lowering it further starts to cover the hair and brow.
Impact: small, and only close up.
Fix: experience-designer or luau-scripter — lift the name tag for this hat, or accept it.

#6 [LOW]: Beams look shorter after about 10 s, with identical Beam properties
Location: ChestCutscene addBeams
Expected: the same beams at 4 s and 30 s.   Actual: long and strong at 4 to 8 s, shorter by 12 to 30 s. Length and widths read the same. Not explained; I do not see it coming from the code.
Impact: visible only on a long hold of the end frame.
Fix: experience-designer — judge at the look gate.

#7 [LOW]: The chest's MouthLight lands about 10 s after the cut
Location: ChestCutscene MouthLight
Expected: lit interior at 4.3 s.   Actual: only beams light it at 4.3 s. It is a world light, so it shares the delay in item 5.
Impact: the open chest is a little darker in the moment players actually see.
Fix: experience-designer — judge at the look gate.

#8 [LOW]: The Vault's RoomLight_1..4 parts are unused, and contract line 44 is stale
Location: Assets.Vault
Expected: no unused parts.   Actual: disabled and read by no code. I left them because the Vault is the designer's.
Impact: none for players.
Fix: experience-designer — remove them when the Vault is next filed.

#9 [LOW]: A check that passed once stays passed for that session
Location: BotHarness.handlers.check (B2)
Expected: a later fail reports fail.   Actual: it returns pass with "kept earlier pass; re-run now:" in the evidence. So a control proves nothing unless it runs first in a fresh session.
Impact: a tester can read a stale pass.
Fix: luau-scripter or Game Master — leave it for walkthroughs, and read the evidence text in any re-run.

WAITING ON AIDEN:
- None from this round. His eyes and ears on the feel belong to the slice gate.

TOTAL: 11 scripts, 11822 lines (11521 before)
READY FOR REVIEW
