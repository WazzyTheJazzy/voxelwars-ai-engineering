<!-- Filed by the Game Master from roblox-playtester's hand-back (it wrote no file), 2026-11-13. Condensed; evidence strings verbatim. -->
# Slice 10 E1: C152 on the final art, Test 6, Test 7 (three scenes)

Session: Aiden "go" 21:15 UTC; PC check foreground RobloxStudioBeta "VoxelWars - Roblox Studio", no game process, RobloxPlayerBeta pid 42296 MainWindowHandle 0; lock "s10-e1 1794604670"; Client RenderStepped 43/s, viewport 2554x1153. No script or world edits, no save, no publish, no OS input.

Baseline profile (changed since D4 by Aiden's own play, not by this run): HubGold 38982, Gems 2145, AccountLevel 5, Builder, Cos_Head Head_KnightHelm, Cos_Cape Cape_Emerald, Cos_Outfit "".

## C152 (walkthrough steps 2-5)
- Boot: {"ms":41.93850001320243,"ran":true,"skippedStandIns":0,"families":{"Wearables":204}}; Assets.Wearables 38 templates 204 parts; metaPing schema 3.
- t152Begin ok true (probes Spin, Pulse, Cull; granted Cape_Starfall, Head_PrismHalo, Head_Crown, Head_FlameHalo, Head_Beanie, Cape_Void, Outfit_Knight_SquiresGambeson; lockedHead Head_FlameHalo; class Knight).
- check C152: {"ok":true,"evidence":"WearMarks 10 of 10; controls=10/10 failed as expected; pending 0; Final=pass | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass","pass":true,"id":"C152"}
- Final: "final: 0 problems, 0 stand-ins | control Head_PrismHalo untextured: 1 problems".
- Hinge (real): run rows [1.507, 8.741, 19.793, 33.908, 50.692], walk [0.502, 2.913, 6.597, 11.302, 16.897], stop -5.95, idle ±3.02; server "template rows 5 worst gap 0.014; worn motors 5 chained 5, CapeJoint 1, wiring 0.0000".
- Mythic: spin 60.0023 deg in 3.0005 s; pulse span 0.2998, ratio 0.920/1.080; trail lag 0.955 s; breath span 0.4999; server "HatSpin Head -> Spin; loops Cape_Starfall 5/5, Cape_Void 4/4, Head_FlameHalo 1/1".
- Leftovers "templates 38 parts 204, copy equal, leftovers 0 | control flagged 1"; Equip, Schema, Context, Hair, Cards, Cull pass with their controls.
- t152End {"ok":true,"chestHeadLocked":true,"recovered":false,"restored":true,"marks":10,"hub":true,"probes":0,"removed":8,"lockedHead":"Head_FlameHalo","restore":"ok","differences":[]}

## Test 7 (Client Stats GraphicsTexture MB)
- Scene 1, dressing room (t152Begin stills, t152Load Room; C133KitOnly driver visited all 36 shown rows: 15 hats, 13 capes, 8 outfits; the Champion Hat and Cape are not shown without their offer): hub before 118.54; FIRST PASS PEAK 160.29 (959 samples at 0.25 s); room open at rest 142.88 (same 5 s later); second pass start 142.88, peak 151.07, end 142.83; room closed 125.50.
- Scene 2, match (t152Load Match; player Builder + 6 bots + WearProbe_1 Tank, every rig in gear, outfit, hat and cape, 0 faults): 141.52 (peak 141.58). Workspace parts in the match 3885 (cap 5000). Max kit parts per rig 22 (spec at most 22).
- Triangles: OFFLINE COUNT (CreateEditableMeshAsync refused: "EditableMesh is not accessible. Go to the Security Tab in Experience Settings to enable this API."); manifest sums: max rig 7,504 (WearProbe_1 Tank; cap 10,500), match total 46,092 (cap 120,000).
- Scene 3, chest cutscene (Cape_Starfall Gem Chest reveal, CutsceneProbe Hold): 133.89 before, peak 134.82.
- Join time not measured separately (boot KitArt.Debug().ms 41.94).

## Test 6
Config.Anim.KitCape, KitMythic (Loops Head_FlameHalo, Cape_Starfall, Cape_Void) and KitOutfit (PhoneCullStuds 90) equal the spec table; Theme.KitArt rows (Attributes, Parts, Joints, OutfitInMatch OwnClass, HingeTolerance 0.05) and Theme.Voxel3D.BackOutSlots {Cape=true} equal the spec; switch lines once each (Theme 25 KIT_ART_ENABLED = IS_STUDIO; MetaConfig 151-153 the gated Outfit slot; SLICE10_WEAR at 2070).

## Verdicts
- Test 6 PASS. Test 7 FAIL on one reading: the dressing-room first-visit peak 160.29 MB (rest 142.88) against the 150 MB cap. VERDICT NEEDS FIXES.
- Issues: #1 HIGH room peak over 150 MB (filed R2-S10-ROOMTEX); #2 LOW triangles are offline counts (EditableMesh API off; optional Experience Settings change, not needed).
- End state proven in Edit: Edit, lock cleared, no TestCall/AgentHelpers/WardrobeClone/WearProbe/C152LeftoverControl/VW_*Scratch, VoxelTest WardrobeUi99 only, profile at the baseline, 146 scripts = mirror (aggregate 3059338621), Workspace 2012, 38 real templates.
