=== WORLD BUILT ===
Cycle: giant-pumpkin v2 Drop 4.1.3 "The fair's people", world run 1 (report 199): Theo alone as the new voxel character (frame A, staged and reversible), his load measured and his behaviour proved before the other nine
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/199-world-builder-theo-first.md (returned as text; the GM files it)
Task: build Theo (Hub.People.Fairgoer2) in frame A with an install that swaps a whole rig in one step and undoes exactly; measure his load (#92 method, lock protocol); prove walk, wave, name tag, Say hello and collision; flip the dressing to Halloween and back; recommend GO or NO-GO for the other nine and Marmalade

RESULT: GO for the other nine and Marmalade, with three conditions (section "GO / NO-GO"). Theo is built, applied, verify-clean and undoes digest-exactly. His load is small (+15 unions in the Workspace) and in 4 of 6 measured arrivals he drew in the same 0.2-s frame as Fern and Mabel; in the first play after a build he came 0.2-0.4 s later. Three findings change how the other nine are built: SmoothPlastic bleaches the rig in the afternoon sun (the engine now builds Plastic), the 5-voxel foot dips 0.19 stud in the stride where today's dips 0.04 (cut one voxel off each toe), and the 2.5-wide head overlaps the shoulder by up to 0.34 on a head turn or the wave.

BUILD TYPE: detail (one rig swapped whole; 0 net parts: Theo stays 17 BaseParts; Map 847, Hub 200)
LIGHTING: skipped (not mine this run; read only in play: ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128; Bloom Intensity 1 Size 24 Threshold 2, ColorCorrection WarmGrade, Atmosphere density 0.35, EnvironmentSpecularScale 0.2)

ZONES BUILT:
- Map/Hub/People/Fairgoer2 (Theo): replaced whole. 17 BaseParts (HumanoidRootPart, the 15 R15 body parts as UnionOperations built from Theo_A.json, FlatCap.Handle a union), 0 lights, openings: none, CameraPoint: unchanged (the Hub's). Original parked whole at ServerStorage.D413Stage.Superseded.Fairgoer2 (the same Model instance, its CostumeHat beside it, tags in attribute D413Tags, home in D413From). The new rig carries attribute D413 = true.

TAGGED OBJECTS:
- FairNpc: 6 (Fairgoer1-4, Host, Keeper; Theo's new rig carries the tag and keeps GrowerIndex 2, Home, Role Fairgoer). 0 tagged instances under ServerStorage. No tag added or removed.

ASSETS INSERTED:
- None (no generate_*, no insert_asset). The rig is built by UnionAsync from the two model files (Theo_A, Theo_A_Halloween), nothing uploaded.

THE INSTALL (world/d413-90-folk-install.luau, needs world/d413-22-folk-models.luau first; MODE status | build | apply | undo | verify | hats, ONLY = { "Fairgoer2" } names the rigs a run touches)
- BUILD: the new rig is built complete OFF the Map on a nil-parented Clone of today's rig (a Humanoid alive in the Workspace re-seats new parts onto the old parts' centres and re-fits them within about 0.25 s of entering: parts came out x0.97-0.98 and drifted, so the clone has Humanoid.AutomaticScalingEnabled = false and BodyTypeScale and BodyProportionScale 0), every constraint disabled during the surgery, each of the 15 parts replaced by a union of the same name (boxes placed on the HumanoidRootPart frame so the joints stand where today's stand, flags copied: Anchored, CanCollide, CanQuery, CanTouch, Massless, CastShadow, CollisionGroup, RootPriority), every Attachment moved with its world frame, the NoCollisionConstraints re-pointed, the face Decal, FaceControls and WrapTargets left behind, the head's Hat and Hair attachments lifted to the new head top (+0.8 stud), the cap's Handle rebuilt from the model's Hat, a new CostumeHat built from Theo_A_Halloween's Hat and staged beside it. Staged at ServerStorage.D413Stage.New.Fairgoer2.
- APPLY: one non-yielding block: the original Model (tags to attributes, home noted) and its parked CostumeHat go to D413Stage.Superseded, the new rig takes its place in Hub.People (tags back), the new CostumeHat takes the old one's place in ServerStorage.SeasonParked with the same ParkedFrom and ShowWhen (Halloween); a failure inside the block rolls it back, so a Map (or an early Alt+P) shows the whole old rig or the whole new one. Then a 0.6 s settle (a union's CollisionFidelity and a Humanoid's re-fit land after a yield) and verify; a problem swaps the old rig back and errors.
- UNDO: the reverse, the same instances. Timing: build 0.7 s, swap and settle 0.6 s, undo instant (one rig per chunk).
- verify (clean on the applied rig, run again at the end): attributes, tags, every descendant by relative path and class (Status excluded; the face Decal, FaceControls, WrapTargets expected gone), each body part a UnionOperation with the original's flags, UsePartColor false and Material Plastic, every Attachment's world frame (the head's top four and the cap's the named exceptions), Humanoid properties and the four body scales, every joint's class, Enabled and ends, soles at the original's y, each part's centre and size equal to the model's boxes (tolerance 0.002), Head.HatAttachment at the new head top, cap and costume attachments coincide with it, costume Handle non-colliding and Plastic, 17 BaseParts.
- Names the scripts read all stay: Model name, the 15 R15 part names, HumanoidRootPart (untouched), Humanoid and its Animator, Head.Neck (AnimationConstraint), FolkMark links, every attachment by name, FlatCap (ShowWhen NotHalloween), the parked CostumeHat's ParkedFrom and ShowWhen. Deliberate differences: Humanoid.AutomaticScalingEnabled false and BodyTypeScale/BodyProportionScale 0; the face is painted on the head (no Decal); head union 2.5 x 2.0 x 2.5 (the 2-stud head with its hair and ear boxes), top 0.8 higher.
- Changed after the first play sessions (the repo file is the final one): (1) Material Plastic, not the voxel README's SmoothPlastic (finding 1); (2) the new CostumeHat is built without an AccessoryRigidConstraint: after the play sessions all six parked CostumeHats read none (the engine drops it from a parked Accessory, and welds the Handle to Head.HatAttachment itself when SeasonService parents the costume to the rig: checked in Edit and on the server in play); verify now checks that the costume's attachment coincides with the head's; (3) verify checks Material on the 15 parts, the cap and the costume.
- Exactness: the original Theo at home reads digest 224327628 over 226 entries after every undo (five in all); the new rig reads 3492168120 over 208 entries when patched in place, when rebuilt from the final repo file, after the swap back in, and after the Halloween round trip. Rebuilt-equals-patched shows the repo file produces the rig I tested.

LOAD MEASUREMENT (the #92 method: a client probe at the same batch as start_stop_play, the clock of "seconds since LoadingPhase Done" drawn in every frame, 0.2-s frames from world/d41-128-capture-burst.ps1, the camera on the growers' row)
- Phases (all probes alike): Leaving at probe clock 2.57-2.87 s, Done at 5.58-5.89 s (the 3.0 s fade of Balance.Loading.FadeSeconds), Done about 10 s after the burst's launch.
- Place unions: Workspace 525 -> 540 (+15: Theo's 16 unions less the old cap's 1), place-wide 680 -> 697 (Workspace 540, ServerStorage 132, ReplicatedStorage 25; the +2 in ServerStorage are the parked original cap and the new costume hat). Map by zone after: FairPaths 16, Hub 80, Patches 166, MorePatches 20, MarketLane 14, GlasshouseGarden 6, FestivalField 40, Countryside 176, Boundary 22 (540); RenderFidelity Precise 493, Automatic 47 (Theo's 16 Precise, like the Hub's). BaseParts: place 1,085, Map 847.
- Triangles: Studio exposes none to scripts (Stats gives RenderBreakdown timings only; the GraphicsSolidModels and GeometryCSG memory tags read 0 throughout). From the boxes (offline, a face-merge estimate and the 12-per-box ceiling): Theo's 17 parts 776 to 1,764 triangles (147 boxes: Head 64, UpperTorso 19, Hat 8, the rest 56).
- Arrival fill-in (share of each box still different from the same arrival's frame at Done+1.0 s; "drawn" = under about 10%; tables in 199-world-captures/fill-in-tables.txt):
  | arrival | Fern | Theo | Mabel | hedge strip |
  | original, warm (third play in a row) | -0.20 s | -0.20 s | -0.20 s | +0.61 s |
  | original, cold (first play after the undo) | -0.25 | -0.25 | -0.25 | +0.75 |
  | NEW, cold (first play after the rig was BUILT) | -0.28 | +0.13 (legs and boots last: 34.8% at -0.28, 12.2% at -0.09) | -0.28 | -0.28 |
  | NEW, warm (second play) | -0.24 | -0.24 | -0.24 | +0.16 |
  | NEW, cold (first play after the swap back in) | -0.21 | -0.21 | -0.21 | +0.99 |
  Earlier, with SmoothPlastic and no timing kit (MCP frames, the first play of the day after the build): at Done+0.50 s Fern and Mabel stood drawn and Theo was missing, only his name badge hung over the empty spot; at Done+12.9 s he is complete; no frame between.
- Does Theo draw as fast as his neighbours? Yes in 4 of 6 arrivals (the same 0.2-s frame as Fern and Mabel, original or new). No in the first play after a build: 0.2-0.4 s behind, and in the very first play of the day at least 0.5 s behind (unknown how long). The far-field hedge strip varies from drawn before Done to Done+1.0 s between arrivals of the same rig, a bigger swing than anything Theo adds. A cold place load (a real client join) cannot be reproduced in Studio, so the worst case is bounded by these two samples, not measured.
- Extrapolation to the fair's ten people (the Hub's six rigs plus four Assets.People templates) and Marmalade: Workspace unions about 540 + 5 Hub rigs x 14 = 610, +3 for Marmalade = 613 (+17% on today's 525); +60 unions in ReplicatedStorage (the four templates, cloned client-side when folk are shown). Triangles about 8k-18k for ten rigs. If the build cost were linear and serial, the worst measured lag (0.3 s per 16 unions) would be about 2 s for the six Hub rigs together on a cold arrival; warm, nothing measurable.

PROOFS (play, Client and Server; Theo applied, Plastic; the original measured the same way where marked "orig")
- Feet on the ground: idle, root 3.192 above the ground (PivotAboveFeet 3.19 holds), the lowest foot corner 0.001-0.006 above the floor (orig identical: 0.001 / 0.005-0.006).
- Idle and walk: Idle (507766388, Core) plays; the walk (913402848, Movement over Idle, weight 1, speed 0.75) plays on the rota route. Rota walk run for real: Theo's rounds are n % 3 == 1 (the field opens at season clock >= 1792771200, dev clock 1792778400, ClientFx.People DevRoundOffset to round time 3 s); FolkState turned "Walk" after 13.7 s, 23.2 s walked, 73.9 studs.
- Walk feet (same test on both rigs, the game's walk track played at home, lowest corner of either foot above the ground over 3 s): orig median +0.006, min -0.036 (left), -0.009 (right); NEW median -0.048, min -0.186 (left), -0.168 (right). The rota walk reads the same (-0.188 / median -0.058). Cause measured: the voxel foot is 1.0 x 0.5 x 1.25 against the MeshPart's 1.009 x 0.312 x 1.001, 0.25 longer at the toe. Replaying the same recorded stride on candidate foot shapes: toe cut by one voxel (1.0 long) min -0.036, median +0.007 (equal to today's); toe chamfer min -0.080; current -0.185; today's bounding box reproduced on the new foot motion -0.035 (the method matches the orig run).
- Wave (Wave 507770239 plays 54 frames on orig, 55 on the new rig; the LEFT arm waves): voxel-level gap between the arm parts and the head's and the cap's boxes (studs, negative = overlap), new rig, idle / wave: LeftHand vs head 1.664 / 0.509, vs cap -- / 1.308; LeftLowerArm vs head 0.919 / 0.237; LeftUpperArm vs head -0.031 / -0.340 (the shoulder's top meets the head's lowest-left cheek box: the head is 2.5 wide and sits on the shoulder line); RightUpperArm vs head -0.013 / -0.110; right hand 1.64 / 1.51. The waving hand stays 0.51 clear of the head and 1.31 of the cap. Orig by bounding boxes: LeftHand 1.754 / 1.031, LeftLowerArm 0.697 / 0.517, LeftUpperArm 0.361 / 0.079.
- Name tag (FolkBadge on Head, anchor above the top of the head and accessories): NEW 0.28 (anchor y 7.98, cap top 7.70); orig 0.29; Fern 0.31, Mabel 0.30. In the Halloween dressing in play 0.34 above the costume's top 8.45 (FairLife refits it). The cap sits at the new head top.
- Say hello: Theo's TalkPrompt on HumanoidRootPart reads Enabled true, Style Custom, ActionText "Say hello", MaxActivationDistance 12, HoldDuration 0 with the character 5.5 studs away, and the docked button label ActionGui.HelloFloat.Button.Label "Say hello" is visible, identical to the original's. The press (InputHoldBegin/End, ActionBubble's own PromptTriggered path) plays Wave on both rigs (no line in the first minute: LastLine stays nil, the quiet start). Reported as a transport: I pressed the prompt, I did not tap the on-screen button.
- Collision (#64, unchanged): CanCollide true on UpperTorso and LowerTorso, false on every other part, group Default, fidelity Box, same as today's. Footprints: UpperTorso 2.00 x 1.50 x 1.25 (orig 1.94 x 1.70 x 1.00), LowerTorso 2.00 x 0.50 x 1.00 (1.99 x 0.40 x 1.00): 0.25 deeper in front. Walking the character east into each grower from x 50: Fern blocked at x 57.4 in both runs; Theo climbed over in both (orig end x 69.2 y up to 9.3, new 68.6 y up to 8.9); Mabel blocked in the first run and over in the second: the climb is the known #64 and varies between runs of the same unchanged rig, so Theo blocks no more than today within what I can tell.
- Halloween: in Edit, D4Install.dress("halloween") puts the new CostumeHat on Theo (ShowWhen Halloween, Plastic, the engine's own weld to Head.HatAttachment, FlatCap parked); dress("preopen") back: the rig reads 3492168120/208 again; the six CostumeHat Handles read CanCollide true after the flip (the engine flips them) and false after the hats mode (a copy of d5-90's hats mode; d5-90 itself was not loaded), SeasonParked 1769160028/43 equal to before the flip. In play with dev clock 1793277000 (Thu 29 Oct 12:30): Dressing "halloween", Theo wears CostumeHat (cc false, Plastic, 2.50 x 1.25 x 2.50, weld to Head.HatAttachment), FlatCap parked, badge refit. Capture edit-halloween-costume.jpg.
- d5-17 on the built geometry (layers rebuilt from the boxes): Theo_A 1,660 voxels and Theo_A_Halloween 1,730, 0 OVERLAP, 0 ZFIGHT, 0 FLOATERS. Note: the models' own layers[][] differ from their boxes[] (Head 18 cells fewer in the boxes and 123 repainted (the face), UpperTorso 20 fewer, LeftLowerArm 2 fewer and 1 repainted, RightUpperLeg 1 repainted), and d5-17 reads layers, so it must be fed the boxes to check what is built.

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 (nothing created in Map; the stage folders and parts are named)
- Decorative or thin parts with CanCollide=true: 0 (the two torsos collide as today's do)
- Untagged slabs with CanCollide=false: 0 (no slab created)
- Interactive objects inside solid geometry: 0 (TalkPrompt and the folk marks unchanged)
- Sealed openings: 0 (nothing in the world changed)
- Tag counts match the tags table: yes (FairNpc 6; tagged instances under ServerStorage 0)
- Console errors or warnings: 0 from the game or my chunks; only the engine's CorePackages UIBlox "FoundationProvider not found" warnings (the Assistant plugin) and the harness's "execute_luau changed camera type" notes
- Screenshot: taken (MCP screen_capture in play for the first sessions, then the PrintWindow burst; section CAPTURES)
- Scripts: 53, djb2 sum 104,082,340,805 now; it was 108,987,993,995 at the start of this run: another agent changed script sources in this Studio meanwhile (luau-scripter, who held the lock for the Say hello wiring); I touched no script
- Hygiene: _G empty (D413Models, D413Install, D413Digest, D4Install cleared); ReplicatedStorage attribute D413Boxes (my test data) cleared; no Dev* name or attribute anywhere (DevPlayLock nil, read at the start of every write chunk); workspace.D413Temp absent; ServerStorage.LayoutProof kept; ServerStorage.D413Stage holds Superseded/Fairgoer2 (2 children: the original Model and its CostumeHat); the dressing is preopen again (SeasonParked 14 pieces); the Studio camera back on the hub view; Studio in Edit; nothing saved or published
- Offline: node tools/d413-pack-folk.mjs wrote the registry (2 models, 11,874 bytes); d5-17 as above; the pasted engine is the comment-stripped copy of the repo file (33,156 chars)

TOTAL PART COUNT: 847 / 900 (the Map line; hard limit 1200; unchanged by this run; Hub 200 against the board's line 205: this run adds none, Theo stays 17 parts)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0) (unchanged)

REMOVED: None (the original rig is parked whole, not deleted; the face Decal, FaceControls and WrapTargets of the new rig are left behind in the parked original)

ROLLBACK:
- Studio: load world/d413-22-folk-models.luau, then world/d413-90-folk-install.luau (MODE "status"), then execute `return _G.D413Install.run("undo", { "Fairgoer2" })`. The same Model instance comes home with its tags and its CostumeHat (digest 224327628 over 226 entries), the new rig and costume go back to ServerStorage.D413Stage.New for a re-apply (`run("apply", { "Fairgoer2" })`); destroy ServerStorage.D413Stage afterwards to drop the stage. _G is empty now, so the files are pasted again; "apply" with the original in place builds again (0.7 s).
- Lighting before this cycle: untouched.
- Repo: the files below are new and untracked; delete them to revert.

FINDINGS FOR THE OTHER NINE, and GO / NO-GO
- GO. Conditions: (1) keep Plastic in the engine (done) and amend the voxel README rule 6 ("SmoothPlastic everywhere") for characters; (2) one model edit before the nine are built, because every frame A rig has the same foot: cut one voxel off the toe of each foot box (foot 4 voxels long, not 5): the stride then reads like today's (-0.036); an edit of the model files and a rebuild (0.7 s a rig), no engine change; (3) after the ten are in, repeat one cold arrival with this probe and kit and read the Hub rigs' fill-in: if the people still pop in later than 1 s after Done, the cheap fix is FairFolk fading the Hub rigs in over the first second (the scripter's), not a different asset type.
- MeshPart fallback, only if the pop-in proves unacceptable on a real client: 15 body meshes and the cap per rig = 16, times ten rigs = 160, plus ten costume hats and Marmalade's three = 173 mesh uploads, and a colour per rig (vertex colours or a palette texture: about ten more uploads). Uploads need Aiden's decision and an upload key (the CI key is stage-scoped and covers no assets), then moderation. Not recommended on this evidence.
- Run 2 (Marmalade's seat per GM decision 45 and the nine) not started; add one RIGS row per rig (who, model, costume, cap Accessory name) and run `node tools/d413-pack-folk.mjs <names>`.

ISSUES:
#1 [MEDIUM]: SmoothPlastic bleaches the voxel rig in the afternoon sun
Location: the voxel README rule 6 (shared-assets/voxel/README.md) and Workspace.Map.Hub.People.Fairgoer2 in play at ClockTime 16.5
Expected: the palette colours (trousers #3a2917, hair, face) read true   Actual: with SmoothPlastic the dark trousers read beige and the painted face washed with a glow (captures play-smoothplastic-bleached-done+12.9.jpg); setting only the head, cap and left leg to Plastic in play fixed those (play-material-test-...jpg; UsePartColor was not the cause)
Impact: the painted face, the point of the redesign, is unreadable on a sun-facing arrival; Mabel's and Fern's SmoothPlastic hats also read pinker on their top faces than in Edit, so other SmoothPlastic voxel unions may be affected
Fix: experience-designer: amend rule 6 for characters (Plastic) and judge the world's 493 SmoothPlastic unions in the afternoon light; world-builder: the engine already builds Plastic
#2 [MEDIUM]: the voxel foot dips into the floor in the stride
Location: Theo_A.json RightFoot and LeftFoot (and the other nine's feet)
Expected: soles within about 0.04 of the floor (report 141/154)   Actual: lowest corner -0.186 (median -0.048) against today's -0.036 (+0.006); the foot is 0.25 longer at the toe
Impact: heel and toe clip the ground each step on every walker; small but it is the old dip defect again (report 154 #1)
Fix: model owner: remove one voxel from each foot's toe end, rebuild with the engine; numbers above
#3 [LOW]: head and shoulder interpenetrate on a head turn or the wave
Location: Head box #1 against LeftUpperArm (and box #4 against RightUpperArm)
Expected: no overlap   Actual: up to 0.34 stud (left, wave), 0.11 (right); idle 0.03 and 0.01
Impact: the cheek corner sinks into the shoulder for a moment; both solid, hidden geometry, probably invisible
Fix: model owner: trim the head's lowest side boxes by one voxel, or accept
#4 [LOW]: the lightest face colours glow under the Bloom
Location: Head palette S #fccdb0, W #ffffff in direct low sun
Expected: no halo   Actual: a soft halo around the face (play-plastic-rota-walk.jpg); Plastic fixed the wash, not the glow (Bloom threshold 2, Brightness 2.2)
Impact: cosmetic
Fix: experience-designer: lower the eye whites (the k #f3ecd6 of the model) or accept
#5 [LOW]: model files' layers and boxes disagree (see PROOFS, d5-17 note)
Location: shared-assets/voxel/models/giant-pumpkin/meshy-folk/Theo_A.json (Theo_A_Halloween shares the head)
Expected: layers equal boxes   Actual: Head 18 cells missing from the boxes and 123 repainted, UpperTorso 20, LeftLowerArm 2 and 1, RightUpperLeg 1
Impact: d5-17 does not check what is built unless fed the boxes; the built shape is the boxes
Fix: model owner: regenerate layers from the boxes (the pipeline's last step) or say which is the design
#6 [LOW]: the voxel parts are not today's MeshPart boxes
Location: Theo's union sizes against Fern's MeshParts (e.g. RightUpperLeg 1.5 x 1.0 x 1.0 against 0.99 x 1.36 x 0.97, UpperTorso 2.0 x 1.5 x 1.25 against 1.94 x 1.70 x 1.00)
Expected: "every part below the neck keeps today's box"   Actual: the joints are today's, the boxes differ by up to 0.5 stud; torso footprint 0.25 deeper
Impact: collision footprint (#64, climbable as before) and silhouettes follow the model, not the old boxes
Fix: architect or experience-designer: confirm the boxes are the intended frame A
#7 [MEDIUM]: the MCP screen_capture hung five times, once leaving the play lock held 10.7 minutes
Location: Studio window state, not the world
Expected: a capture returns in seconds   Actual: when another window is in front Studio stops redrawing its viewport and screen_capture times out after 5 minutes: twice in play (the session ran about 10 minutes, lock 19:50:06-20:00:45 UTC), three times in Edit; fronted with world/d4-93-front-studio.ps1 and it worked again
Impact: the 5-minute play rule broken once by that hang; the other sessions waited
Fix: GM: put "front Studio first" in the capture protocol of every agent and call the front script before any capture batch
#8 [LOW]: the engine drops a parked costume's AccessoryRigidConstraint when a play session ends
Location: ServerStorage.SeasonParked.CostumeHat x6
Expected: the six as d4-30 built them   Actual: all six read none; the dress welds them itself
Impact: none seen (dress works in Edit and in play); a verify that expected the constraint failed after the first play
Fix: none; the install builds without it and verify checks the attachments instead
NOTE (not an issue): the head top is 0.8 stud higher, so the camera frames that include Theo (weigh-in, podium, growers' row) may want a re-capture.

PLAY SESSIONS AND LOCK (UTC, 2026-10-21; DevPlayLock "world-builder <os.time()>" set in Edit, cleared after each stretch)
- 19:35:59-about 19:41, 19:45:04-about 19:48 (MCP captures, probe, Plastic found, rota walk), 19:50:06-20:00:45 (two captures hung 5 minutes each: over the 5-minute rule), 20:24:22-about 20:47 held across six short play sessions (2-4 minutes each: baseline arrivals, new arrivals, tests, the wave, the Halloween clock) and the Edit steps between them while luau-scripter's work waited, 20:51:40-20:52:51 (foot shapes). Every session stopped in Edit; the lock is nil now.

CAPTURES (T-Interactive/games/giant-pumpkin/reports/v2/199-world-captures/, 24 files, 6.0 MB)
- Method: the MCP's screen_capture was used one at a time in the first two sessions (play-first-arrival-theo-missing-at-done+0.5.jpg, play-smoothplastic-bleached-done+12.9.jpg, play-material-test-...jpg, play-plastic-done+0.5.jpg, play-plastic-rota-walk.jpg). After the hangs (issue 7), and because the MCP call cannot hit "Done + 0.7 s" (about 1 s a call), the timed frames come from the repo's PrintWindow burst kit with the probe's clock in each frame, which is how report 176 measured #92; Studio fronted with world/d4-93-front-studio.ps1 (it presses and releases ALT before Studio is fronted, no key reaches Studio) and left in front. No computer-use was requested. Frames cover the growers' row from (46,7,20) looking at (58,5.2,20).
- frame-{original-warm,original-cold,new-cold-after-build,new-warm,new-cold-after-swap}-done+0.6..0.8.jpg and ...-done+2.9..3.0.jpg: the frames asked for (about Done+0.7 and Done+3 s) for the five arrivals; sheet-arrival-*.jpg: contact sheets from Done-0.3 to +4.5 s (the clock strip over the row); sheet-wave-new-theo.jpg: the wave, Done+36 s; edit-halloween-costume.jpg; edit-growers-row-new-theo.jpg; fill-in-tables.txt.
- Viewed: every sheet and frame cited above (the cold-after-build sheet shows Theo's legs and boots arriving last).

REPO FILES (bytes now), all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\ (none committed; the GM files them)
- world\d413-90-folk-install.luau (41,481, new): the engine above; changes since the first draft: Plastic, no parked RigidConstraint, Material checks in verify
- world\d413-22-folk-models.luau (11,874, new, generated): _G.D413Models Theo_A and Theo_A_Halloween as compact JSON
- tools\d413-pack-folk.mjs (2,969, new): writes that registry from shared-assets\voxel\models\giant-pumpkin\meshy-folk\<Name>.json
- world\d413-91-folk-play-kit.luau (23,239, new): the probe and the test kit as pasteable chunks (all inside comments), the burst command and the rota-walk and Halloween clocks
- world\d413-92-arrival-fill.ps1 (2,502, new, UTF-8 BOM) and world\d413-93-arrival-montage.ps1 (2,813, new, UTF-8 BOM): the fill-in table and the contact sheet
- reports\v2\199-world-captures\ (24 files, new)
- Not mine, left alone: the untracked art\board-characters\ folder, every script.

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "The new Theo (applied) and the parked original with its undo exist only in the open Studio session; nothing is saved or published by me. They reach players only through Aiden's Alt+P after the GM's clean-up and preflight (which should also remove or keep ServerStorage.D413Stage by decision: it carries no tag and no script). If Aiden presses Alt+P before that, the applied Theo ships; it is verified and one chunk undoes it.", "since": "2026-10-21" }

READY FOR REVIEW
