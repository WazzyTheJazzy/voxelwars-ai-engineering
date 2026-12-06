<!-- Filed by the Game Master from luau-scripter's hand-back (its harness forbids report files), 2026-11-13. Condensed; evidence strings verbatim. -->
# Slice 10 D1+D2: the 4-item pilot filed (world/46) and verified (world/48)

C5 (Game Master, computer use, Aiden "I'm out, go ahead"): no game window (deadlock and RobloxPlayerBeta processes had MainWindowHandle 0); front.ps1; Home > Import opened "Open 3D File"; the 4 pilot FBX (byte-identical copies of art/kit/wear/{capes,hats}/items/<group>.fbx in scratchpad/import-pilot, sha1 checked) selected together; Import Queue, preset Studio Default, Creator Me; Start Import: 4 green. Workspace gained 4 Models named after the files: W0_Cape_Starfall 11 MeshParts, W1_Cape_Champion 7, W1_Hat_AcornCap 1, W1_Hat_PrismHalo 3 = 22, every one with a MeshId, each named exactly after its manifest mesh and parented directly to its Model; sizes equal the meshBoxes; Workspace 2012 -> 2034 BaseParts.

## D1 world/46 by the 49 route
- Temporary ServerStorage.VW_46Transport: part 1 (lines 1-267, 39,910 B, djb2 1310705756) and part 2 (lines 268-803, 38,676 B, djb2 1145788395) each checked; whole 78,586 B djb2 162778306 OK; required once, destroyed in the same call; 146 scripts after.
- RETURN: "filed 4, refreshed 0, missing 34 (Cape_Autumn, Cape_Banner, Cape_Emerald, Cape_Frost, Cape_Knight, Cape_Patchwork, Cape_Phoenix, Cape_PlaidCloak, Cape_Red, Cape_Starter, Cape_Thunder, Cape_Void, Head_AntlerCrown, Head_Beanie, Head_BoleteCap, Head_CaptainsTricorn, Head_ChampionHat, Head_Crown, Head_EmberLanternCrown, Head_FlameHalo, Head_KnightHelm, Head_Nightcap, Head_PumpkinHat, Head_StargazerHat, Head_StrawSunHat, Head_TrapperHat, Outfit_Brawler_ScrappersGi, Outfit_Builder_SiteOveralls, Outfit_Forager_HedgerowSmock, Outfit_Knight_SquiresGambeson, Outfit_Medic_FieldMedic, Outfit_Miner_LamplightCoveralls, Outfit_Scout_TrailRanger, Outfit_Tank_BulwarkBrigandine), duplicates 0, stand-ins left 34, containers removed 4, leftovers removed 0, leftovers kept 0, warnings: none"

## D2 world/48 FINAL false
- Sent hash-checked (30,355 B, djb2 1138374021) through a same-call temporary module, removed; 146 scripts.
- RETURN: {"E3":{"problems":[],"templates":38,"final":false,"standIns":34,"pass":true,"parts":204},"E2":{"expectRelease2":false,"pass":true,"counts":{"switch":1,"otherSwitch":0,"isStudio":1,"row":1}},"E1":{"pass":true,"problems":[]},"E4":{"leftovers":0,"pass":true,"problems":[]},"E5":{"faults":0,"problems":[],"pass":true,"real":4},"pass":true,"controls":{"E3":true,"E2":true,"E1":true,"E4":true,"E5Part":true,"E5Digest":true,"E5Texture":true}}

## Edit checks on the 4 real templates (expected values from the manifests and uploaded-wear.json, not from 46): all pass, 0 problems
- Cape_Starfall 12 parts (Collar, Handle, Row1-5, Row1-5_Glow); Cape_Champion 8 (Collar, Collar_Glow, Handle, Row1-5); Head_AcornCap 2 (Handle, Shell); Head_PrismHalo 4 (Handle, Shell, Shell_Glow, Spin).
- Only the Handle (Part, Transparency 1) and MeshParts, all direct children; no SurfaceAppearance, Attachment or JointInstance; 22 distinct MeshIds; Neon exactly on *_Glow, else SmoothPlastic; TextureID rbxassetid://<item id> on every mesh part (Starfall 80966953469821, Champion 128969996349286, AcornCap 131831037254918, PrismHalo 108287160730656); KitMesh = mesh name; Size = meshBoxes within 0.001; KitHinge on every cape RowN only: Row1 (0,0,0.02) Row2 (0,-0.6,0.0536) Row3 (0,-1.2,0.1087) Row4 (0,-1.8,0.1765) Row5 (0,-2.4,0.2541); PrismHalo.Spin axis (0,1,0) pivot (0,0,0) 18 s; Model KitKey, KitFamily Wearables, KitSlot, KitHidesHair (AcornCap true, others false), KitDigest = manifest digest, no KitStandIn.
- Other: Workspace 2012 BaseParts; no wear-named BasePart or Model outside ServerStorage.KitArt; 34 stand-ins; 146 scripts = the mirror manifest (0 diffs, 0 missing, 0 extra); console clean.

## ISSUES
- #1 LOW: CollisionFidelity reads Default (not Box) on the 22 new MeshParts; 46's pcall'd write "succeeds" but does not take on a never-parented import (WorldKit's 276 MeshParts filed by 49 read Box). No gameplay effect (CanCollide/CanQuery/CanTouch false, Massless, Anchored); collision geometry memory per worn copy only. Filed as R2-S10-COLLFID.
- #2 LOW: 48 was run through a same-call hash-checked temporary module (route note, no defect).

## Game Master
- Verified in Edit after the run: real [Cape_Champion 24790569..., Cape_Starfall 46ece00a..., Head_AcornCap f44fb9e6..., Head_PrismHalo 95e2f48b...] (KitDigest prefixes), 34 stand-ins, 204 parts, Workspace 2012, 146 scripts, no W0_/W0B_/W1_/VW_4* instance outside KitArt, DevPlayLock nil.
- D3 save by computer use (File > Save to Roblox, zoomed first: it sits above Publish): Studio log 17:08:02.312Z publishType=2, "Saving to Roblox...", PublishSuccessful, 17:08:05.500Z "Saved new changes in \"VoxelWars\" to Roblox."
