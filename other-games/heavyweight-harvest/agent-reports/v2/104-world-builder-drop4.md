=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", build step 2 (world-builder)
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/104-world-builder-drop4.md
Task: Prize Pumpkin Field staged in ServerStorage.Drop4Stage and left APPLIED in its pre-opening state; world/d4-90-install.luau with the round trip; six CostumeHats and ScarecrowCostume parked in SeasonParked; six LanternFaces templates; Test 4 proofs in Edit; Edit captures.

BUILD TYPE: addition
LIGHTING: skipped (not this cycle's. ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128, the Atmosphere and the Terrain (1,513,198 cells) are as in the baseline; the inventory's Lighting, Atmosphere and Terrain blocks compare equal)

ZONES BUILT:
- Map/FestivalField: 50 parts in the pre-opening state I leave (was 10; open 50, Halloween 61, after 50; the plan said 55), 0 lights, openings: FarmGate opening 10 wide at x 85..95, z -58.5 (the FieldArch doorway inside it is 9 wide, x 85.5..94.5; the closed Gate leaf fills it before the opening, GateOpen stands open inside it after), six BedFence gaps 6 studs wide on the walk side, FieldPath and BedWalk joined over 8 studs, CameraPoint: yes (the existing one: ZoneName FestivalField, FieldOfView 70, LookAt 143, 2, -122; no new one)
    Entrance: FieldArch (one Precise union, posts x 84.5..85.5 and 94.5..95.5 to y 11, crossbar y 11..12.5, finials to 13, base (90, 0, -59.5)); ArchSign (Part 10 x 2.5 x 0.4 at (90, 13.5, -59.2), Front toward +Z, CanCollide false); FarmGate (Drop 3's, moved from Edge; its Posts union is now PreciseConvexDecomposition, see ISSUES and the d4-90 notes); Gate (Drop 3's closed leaf, ShowWhen FieldNotOpen); GateOpen (parked; union 10 x 3.5 x 0.5 along x 83.75, z -58.5..-68.5, ShowWhen FieldOpen)
    Border: CornRing_North/South/East/West and Bales (Drop 3's, moved from Edge, unchanged)
    FieldPath: Part 8 x 1 x 93 at (90, 0.5, -104.5). BedWalk: Part 104 x 1 x 8 at (138, 0.5, -147). Both SmoothPlastic #c9a46a, CanCollide true
    PrizeBeds Bed1-Bed6 (Model, tag PrizeBed, BedIndex 1-6, OwnerUserId 0) at (116,-129) (146,-129) (176,-129) (116,-165) (146,-165) (176,-165): Soil 24 x 1 x 24 (top y 1, furrows, straw rim #d9b95f), BedFence (Precise, 6-stud gap centred on the walk side), BedSign (union 6 x 3 x 0.4 at (bx-8, 1.5, -142 south row / -152 north row), Front toward the walk), TendAnchor (Part 2 x 2 x 1 at (bx, 2.5, -142 / -152), Transparency 1, CanCollide false, CanQuery false) holding TendPrompt (ProximityPrompt, Style Custom, KeyboardKeyCode E, MaxActivationDistance 12, Enabled false)
    WeekRaceBoard and PrizeRaceBoard: RaceFace Part 10 x 7 x 0.5 at (99, 6.5, -96) and (99, 6.5, -116), Front looks -X, plus a Posts union (Box)
    Decor (tag SeasonalDecor): LanternString_Path (Posts Precise + all-Neon Lights, x 95.5, z -64..-137), LanternGarland_Walk (Posts Precise + all-Neon Lights over the BedWalk, gantries x 100, 131, 161, 190), HayBench_1 (100,-126) and _2 (100,-134), PumpkinPile_1 (104,-110) and _2 (197,-139)
    Halloween (all ShowWhen "Halloween", parked outside the window, no tags): JackPile_1-4 (Model: Pile + all-Neon Faces; (131,-137) (161,-137) face -Z, (131,-157) (161,-157) face +Z), LanternGarland_Arch (Garland + Lanterns), HalloweenPennants (16 pennants, lowest y 7.5)
- Map/Hub: 199 parts (unchanged), 0 lights, openings: none, CameraPoint: yes (existing). The costume swap is one-for-one: six CostumeHat accessories and ScarecrowCostume wait in ServerStorage.SeasonParked
- ServerStorage/SeasonParked (not counted): pre-opening 14 pieces, 19 parts: GateOpen 1; JackPile_1-4, LanternGarland_Arch, HalloweenPennants (11 parts); CostumeHat x6 (6 parts); ScarecrowCostume 1
- ServerStorage/Templates/LanternFaces (not counted): 6 unions, permanent (apply and undo do not touch them)
- ServerStorage/Drop4Stage (not counted): empty while applied; it is the undo target

TAGGED OBJECTS:
- PrizeBed: 6 (Model; BedIndex number 1-6, OwnerUserId number 0; staged as SwapTags, a real tag since apply)
- SeasonalDecor: 135 (was 130: +6 new Decor pieces LanternString_Path, LanternGarland_Walk, HayBench_1, HayBench_2, PumpkinPile_1, PumpkinPile_2; -1 the Scarecrow, a swapped piece that carries no tag, its tag kept in D4Tags for the undo)
- Unchanged: CameraPoint 9, CountryMover 16, FairNpc 6, FreePatchDecor 6, GrowerPumpkin 3, Patch 6, PatchSlot 30
- CameraPoint: 9 (none added)
- ShowWhen (an attribute, never a tag): at home FieldNotOpen 1, NotHalloween 7; parked FieldOpen 1, Halloween 13. Tagged instances under ServerStorage: 0

ASSETS INSERTED:
- None (no Creator Store asset, no generation; every piece is a voxel union built from boxes with UnionAsync, SmoothPlastic with the palette hex, Neon only on lamps and faces)

VERIFICATION:
- Unanchored parts: 0 (72 BaseParts of Drop 4 checked; the six CostumeHat Handles are unanchored by design, as accessory handles the engine welds to the head; the whole Map has 0 outside the NPC rigs). Default-named instances: 0 (of 117 Drop 4 instances; the 131 on the whole Map are Drop 2/3's SurfaceGui modifiers (UICorner and the like) that the baseline already holds)
- Decorative or thin parts with CanCollide=true: 0 decorative. 11 thin solids, all blocking by design: BedSign x6 (0.4 thick) and RaceFace x2 (0.5) collide by decision 11 (Drop 3: decor a player could walk into collides, so the Trail bends round it); the Gate and GateOpen leaves (0.5); FarmGate.Posts (0.5, Drop 3's)
- Untagged slabs with CanCollide=false: 1 of mine, decoration: FestivalField.Decor.LanternGarland_Walk.Lights (all-Neon strand and lamps, 90.5 x 1.5 x 10, y 8..9.5, overhead). The whole Map lists 27; the other 26 are Drop 2/3's unchanged decoration
- Interactive objects inside solid geometry: 0 (the six TendAnchors, by shape with GetPartsInPart: their own box touches no collidable part; grown 1 stud they touch only the Soil and the BedWalk (the floor); grown 3 studs the BedFence; d4-40 "buried": 0)
- Sealed openings: 0 (open dressing: 0 of 5 rays across the gate opening hit anything; six bed gaps: 3 open rays each pass; the doorway passes. Before the opening the closed Gate leaf seals the gate line on purpose: 5 of 5 rays, and 7 of 7 in d4-45)
- Tag counts match the tags table: yes (PrizeBed 6; SeasonalDecor 135 reported as the new number; the rest unchanged; 0 tagged instances under ServerStorage; 0 tags on any ShowWhen piece)
- Console errors or warnings after build: 1, mine and fixed: my own d4-90 assertion "FarmGate.Posts did not take PreciseConvexDecomposition" fired once, because a UnionOperation's CollisionFidelity setter applies only after the script yields and I had read it straight back; apply and undo now yield once and assert. Two "PlayerData ... profile from a newer build (v4)" lines are luau-scripter's drill output, not mine
- Screenshot: taken (MCP screen_capture of the final pre-opening state from the field's CameraPoint (60, 40, -20)): the field is lit and reads clearly, with the corn border, the arch and closed gate at the entrance, FieldPath and BedWalk, six empty fenced beds, the two race boards and the lantern string; nothing floats or clips. 14 Edit captures are filed (list below)

ROUND TRIP (world/d4-90-install.luau, Edit, inventories by world/d3-01-inventory.luau + tools/d3-inventory.mjs compare):
- baseline world/d4-01-baseline.json 3,889 entries (layout Drop3). apply, then undo, then compare: ROUND TRIP: EQUAL (3,889 vs 3,889), then apply again. Done twice, the second time with the final d4-90 (undo 0.33 s). The inventory does not record CollisionFidelity, so that is read directly: FarmGate.Posts is Box after undo and PreciseConvexDecomposition after apply (apply records the old value in D4P_CollisionFidelity, asserts it is Box first, yields, asserts the new value took; undo restores it, yields, asserts, then clears the record)
- applied pre-opening inventory: 3,949 entries (world/d4-drop4-inventory.json, replaced with the final one). The first applied inventory with the final code and the one after all proofs, dress cycles and captures compare EQUAL. Against this morning's saved applied inventory the only difference is the new D4P_CollisionFidelity "Box" attribute on FarmGate.Posts
- baseline vs applied: 87 differences, all inside FestivalField plus the six NPCs' everyday pieces and the Scarecrow: 9 Edge paths missing (the Edge folder and its 8 pieces, which reappear under Entrance and Border), 69 extra (those 8 plus 61 new instances; net +60), 8 attribute changes (FestivalField Status "Reserved" -> "Open"; ShowWhen on the six NPCs' everyday pieces and on the Scarecrow), 1 tag (the Scarecrow's SeasonalDecor, dropped by the no-tag rule). Nothing else in Map, Lighting, Atmosphere or Terrain differs
- d4-90 modes: status, apply, undo, dress (STATE preopen | open | halloween | after), finalize (DRY true by default; a dry run now says 101 bookkeeping attributes would be stripped and Drop4Stage deleted; ParkedFrom and ShowWhen stay). Running the file leaves _G.D4Install; later: return _G.D4Install.run("undo")

TEST 4 PROOFS (Edit only; every number below is from the final applied world):
1 weigh-in cone (d4-41): with a 20-stud test giant in each bed (Body 20.0 across, boxes y 1.0..19.6; destroyed afterwards, checked) in the worst dressing (open + Halloween): 132 visible parts above 8 studs checked outside the stage unit and the growers' row (30 are the giants' parts; the field's own tall pieces are FieldArch 13.0, ArchSign 14.8, RaceFace 10.0 x2, board Posts 11.0 x2, string and walk Posts 10.0, Lights 9.5 x2, Garland 11.0, Lanterns 9.9, Pennants 9.0); offenders in the cone: 0. Nearest giant corner outside the cone's boundary (z gap at that x): Bed1 44.08, Bed2 23.07, Bed3 2.07 (1.69 perpendicular; the architecture's own figure 2.1), Bed4 80.08, Bed5 59.07, Bed6 38.07. PASS
2 weigh-in rays (d3-44 unchanged, same run): from D-12 (13.0, 14.2, 0), D-4 (19.0, 14.0, 0) and D-4b (17.0, 14.1, 0) to the platform top and the display's centre and four corners, 127 / 125 / 125 subjects, closest approach 3.13 / 3.14 / 3.14 studs (Hub.Podium.Beam), margin 2.00. PASS
3 Trail pathfinding (d4-42; agent radius 2, height 5, AgentCanJump false, spacing 4; goal = the terrain under each TendAnchor, y 0.02; Patch n to Bed n; limit 110% of the Connection Point table, and for an ArrivalPoint start the table plus the straight flat run to the gate front): 12 of 12 Success in every dressing. Worst ratio: preopen 0.945, open 0.933, halloween 0.946. Open dressing, gate front, route / table studs: P1 231.1/267.2, P2 218.0/252.8, P3 195.3/238.4, P4 265.1/310.4, P5 262.8/302.4, P6 269.0/294.4; arrival: 255.4/294.2, 237.9/279.8, 217.8/265.4, 292.2/337.4, 288.8/329.4, 299.8/321.4. PASS. Read this together with ISSUES #1: the routes get in through the non-colliding corn border, not always by the gate
4 reach 16 (d4-43): the nearest BedWalk standing point is 1.80 studs from every anchor; the farthest point of the walk across a bed's 24-stud frontage is 15.07 (limit 16); along the walk's centre line 21.5 studs are within the prompt's 12 and 30.5 / 30.5 / 29.5 / 30.5 / 30.5 / 29.5 within 16; FieldPath nearest 22.1 / 52.0 / 82.0. PASS
5 reserved names (d4-43): ScalePlatform, ScaleDisplay, BoardFace, SeedStall, CustomerMark, ViewMark, PodiumMark, WeighCameraMark, CartRoute, CartStop each appear exactly once under Map, none on a Drop 4 piece. PASS
6 zone 5 (d4-44): the three still-reserved districts (Plot7, Plot8, MarketLane, GlasshouseGarden: 4 Bounds): 3,052 part/Bounds pairs over every non-ring part under Map, 59 of them Drop 4 parts, in the worst dressing: 0 inside a Bounds. The other side: the 58 parts of this cycle in FestivalField (Drop 4 pieces and the moved Edge pieces) all lie inside its own Bounds (x 78..208, z -186..-58, y 0..60). Informational: Drop 3's own Connection marker straddles that Bounds' north edge (x 89..91, z -59..-57), unchanged. PASS
7 collision by shape (d4-45): FarmGate.Posts (Precise) 5 open rays across the 10-stud opening + 2 solid; FieldArch 3 + 2; Bed1-6 BedFence 3 open (the 6-stud gap) + 3 solid (post, rail) each; LanternString_Path.Posts 3 + 3; LanternGarland_Walk.Posts 4 + 8; Gate: pre-opening closed leaf hits 7 of 7 rays and GateOpen 0, open dressing both 0. All PASS
8 overlap scan (d4-48): 43 collidable pieces of this cycle against every collidable part by shape: 4 interpenetrating pairs, all by design (BedWalk | FieldPath (the 8-stud join), BedWalk | LanternGarland_Walk.Posts (footings on the walk edge), RaceFace | Posts x2 (a board on its posts)). Box unions named like an opening's frame under Map: 25, Drop 4's are only the two race boards' Posts
9 decision 11 decor clause (d4-46; no NON-COLLIDING visible part taller than 1 stud with its lowest point under 7 studs within 4 studs of a route, 12 routes): open (30 parts scanned) and halloween (34): 0 offenders among Drop 4's parts. Two offenders, both Drop 3's pieces moved into Border unchanged: Border.CornRing_West 0.00 and Border.Bales 0.00 (ISSUES #1). The Arch garland's vines now start at y 7.5, so it is no longer an offender
10 costumes (d4-43, Halloween, after the engine's deferred accessory work, 1.5 s): each of the six NPCs wears its CostumeHat (Accessory, AccessoryRigidConstraint Enabled, Attachment1 Head.HatAttachment, the Handle's HatAttachment within 0.009..0.018 studs of it, Handle free), its everyday hat or scarf parked, Hub still 199; ScarecrowCostume stands where the Scarecrow stood ((-58.00, 4.38, -11.00) centre, the Scarecrow at (-58, -11)), Map 831. Back to pre-opening: every everyday piece home and welded (0.0000 studs), CostumeHat gone from the NPC, Hub 199, Map 820. PASS
11 part counts by dressing state (d4-49) and tag census: see PART COUNTS below. No tag under ServerStorage in any state

PART COUNTS BY DRESSING STATE (BaseParts under Map; caps Map 880, Hub 200, FestivalField 75):
- preopen: Map 820, Hub 199, FestivalField 50; parked 14 pieces / 19 parts; SeasonalDecor 135, PrizeBed 6; tags under ServerStorage 0
- open: Map 820, Hub 199, FestivalField 50; parked 14 / 19 (Gate parked, GateOpen shown)
- halloween: Map 831, Hub 199, FestivalField 61; parked 8 / 8 (the seven everyday pieces and the Gate)
- after: Map 820, Hub 199, FestivalField 50; parked 14 / 19
- worst state 831 of the 880 cap (the plan's worst case was 824: see ISSUES #2). Whole-Map spot check in the pre-opening state: Hub 199, Patches 269, Countryside 236, FairPaths 32, MorePatches 15, GlasshouseGarden 11, MarketLane 7, Ground 1, FestivalField 50 = 820

SEASONSERVICE SWAP CONTRACT (build step 3; the rule is d4-90's `dress`, about 30 lines to port; re-parent only, never :PivotTo or a CFrame write, never a tag):
  show a piece : piece.Parent = <the instance at its ParkedFrom, resolved below Workspace; the path starts "Map/">; piece:SetAttribute("ParkedFrom", nil)
  hide a piece : piece:SetAttribute("ParkedFrom", "Map/" .. <path of piece.Parent below Workspace.Map, joined by "/">); piece.Parent = ServerStorage.SeasonParked
  Find a parked piece by (Name, ParkedFrom): the six CostumeHats share their name and differ in ParkedFrom. Never destroy or clear SeasonParked. A swapped piece carries no tag, ever.
  One pass: hide every at-home piece (a descendant of Workspace.Map carrying ShowWhen) whose rule is false, then show every child of SeasonParked carrying ShowWhen whose rule is true. Run it once at server start for whatever the clock says.
  Rules: FieldOpen = the clock is past openAt; FieldNotOpen = not that; Halloween = inside the dressing window; NotHalloween = not that. States: preopen = FieldNotOpen + NotHalloween; open and after = FieldOpen + NotHalloween; halloween = FieldOpen + Halloween.
  Piece table (Name, ShowWhen, home):
    Gate                                  FieldNotOpen  Map/FestivalField/Entrance (at home before the opening)
    GateOpen                              FieldOpen     Map/FestivalField/Entrance (parked)
    BoaterHat / StrawHat / KnitHat / FlatCap / Beret / Scarf   NotHalloween  Map/Hub/People/Host / Keeper / Fairgoer1 / Fairgoer2 / Fairgoer3 / Fairgoer4 (at home; the Scarf is Fairgoer4's neck accessory)
    Scarecrow                             NotHalloween  Map/Hub/Decor (at home)
    CostumeHat x6                         Halloween     ParkedFrom Map/Hub/People/Host, Keeper, Fairgoer1, Fairgoer2, Fairgoer3, Fairgoer4 (parked; one per NPC Model; Host starry purple hat, Keeper scarecrow straw hat, Fairgoer1 orange cat ears, Fairgoer2 pumpkin hat, Fairgoer3 starry orange hat, Fairgoer4 purple cat ears)
    ScarecrowCostume                      Halloween     Map/Hub/Decor (parked; the scarecrow's boxes plus a starry purple hat and an orange scarf, one union, CanCollide false)
    JackPile_1-4, LanternGarland_Arch, HalloweenPennants   Halloween   Map/FestivalField/Halloween (parked)
  Costumes: re-parent the CostumeHat to the NPC's Model (the one holding the Humanoid). The engine adds the AccessoryRigidConstraint to Head.HatAttachment itself a frame later and may add an OriginalSize child and rescale the hat by about 3%; both are harmless and measured above. Do not call Humanoid:AddAccessory. The everyday pieces keep their saved welds when parked and come back welded to within 0.0000 studs.
  Part counts never move: Hub 199 in every state.

LANTERN FACES (ServerStorage.Templates.LanternFaces.Face_<id>, ids smile, wink, stars, kitty, wow, sleepy): each ONE all-Neon union, Color #ffd35c, size 4 x 2.5 x 1.5 and pose equal to Templates.Pumpkin.Face (offset (0, 0.25, -2.75) from the Body), same Anchored true, CanCollide false, CanQuery false, CanTouch false, CastShadow true as the template's parts. Friendly designs on an 8 x 5 grid of half-stud cells: round or arched eyes and a smile, a wink, star eyes, cat ears with a small mouth, an open round "wow" mouth, closed sleepy eyes. No teeth, nothing angry or scary. Use: clone it, set clone.CFrame = pumpkin.Face.CFrame, destroy the old Face, name the clone "Face", parent it to the pumpkin model; Model:ScaleTo then scales it. PumpkinLook.apply paints the part named "Face" with the look's face colour and material, so swap the lantern face in AFTER painting (or skip that paint) to keep Neon #ffd35c.

SIGN AND BOARD FACES for the experience-designer (no SurfaceGuis built, per the task; Front = the part's -Z face, LookVector is where it looks):
- Entrance.ArchSign 10 x 2.5 x 0.4 at (90, 13.5, -59.2), Front looks +Z (toward the north walk)
- PrizeBeds.Bed1-3.BedSign 6 x 3 x 0.4 at (108/138/168, 1.5, -142), Front looks -Z; Bed4-6.BedSign at (108/138/168, 1.5, -152), Front looks +Z (both toward the BedWalk)
- WeekRaceBoard.RaceFace and PrizeRaceBoard.RaceFace 10 x 7 x 0.5 at (99, 6.5, -96) and (99, 6.5, -116), Front looks -X (toward the FieldPath)

CAPTURES (Edit, PrintWindow of the Studio viewport, 2272 x 1153; the game's HUD shows in every frame; the demo pumpkins in the beds are temporary, in the Prize palette at diameters 8.1 / 14.8 / 20 / 3.5 / 12 / 5, and are removed): folder T-Interactive/games/giant-pumpkin/reports/v2/104-world-captures/
- open-1-overview-from-the-fields-CameraPoint.png; open-2-entrance-from-the-north-walk-gate-open.png; open-3-along-the-BedWalk-from-the-FieldPath.png; open-4-Bed1-sign-and-fence-gap-from-the-BedWalk.png
- preopening-1-entrance-with-the-closed-gate.png
- halloween-1-overview-from-the-fields-CameraPoint.png; halloween-2-entrance-garland-pennants-and-lantern-string.png (re-shot after the vine trim); halloween-3-lantern-faces-and-JackPile-from-the-BedWalk.png; halloween-4-BedWalk-from-the-player-camera-height-faces-JackPiles-garland.png; halloween-5-Host-in-the-starry-purple-hat-on-the-stage.png; halloween-6-Keeper-in-the-scarecrow-straw-hat-at-the-stall.png; halloween-7-the-costumed-Scarecrow-ScarecrowCostume.png; halloween-8-the-six-lantern-faces-smile-wink-stars-kitty-wow-sleepy.png
- weighin-shot-from-WeighCameraMark-with-six-20-stud-test-giants-in-the-beds.png
- The final state was also looked at with the MCP screen_capture (no file)

DEVIATIONS FROM THE ARCHITECTURE TABLE (each with its reason):
1. BedFence, FieldArch, LanternString_Path.Posts and LanternGarland_Walk.Posts are PreciseConvexDecomposition, not Box (the table says Box for BedFence): a Box union is its whole bounding box and would fill the bed and its 6-stud gap, the doorway and the walk. Proven by d4-45 rays. The two race boards' Posts stay Box.
2. FarmGate.Posts (Drop 3's): apply sets PreciseConvexDecomposition. Its Box was the whole 12 x 5.5 x 0.5 gate line and sealed the 10-stud opening even with the gate open (found by an overlap scan: every ray at x 84.5..95.5 hit at z -58.25; d4-48 is that scan as a standing check).
3. GateOpen is centred at x 83.75, not 84.5: clear of the FieldArch's west post (x 84.5..85.5).
4. BedSign centre y 1.5, not 2: the board stands on the ground (y 0..3).
5. PumpkinPile_2 at (197, 1, -139), not (188, 0, -139): (188, -139) is on Bed3's soil edge.
6. Part counts: 820 pre-opening, 831 in Halloween against the plan's 824 (ISSUES #2). The one-material-per-union rule puts the Neon lamps and faces in their own unions.
7. The Scarecrow loses its SeasonalDecor tag (swapped pieces carry none): 135, not 136. No script reads the tag yet (Content.Tags only names it).
8. Part counts of the new pieces: 40 at home pre-opening (plan 45) plus GateOpen and the 11 Halloween parts parked.
9. The FieldArch is one union, so its crossbar (y 11..12.5) collides like its posts; a jump straight up through the doorway can touch it at the apex. Splitting the crossbar into an inert union costs 1 part (FestivalField 51 of 75); say the word.

NOTES FOR LATER STEPS:
- A UnionOperation's CollisionFidelity setter takes effect only after the script yields; read straight back it still shows the old value (d4-52 MODE "fidelity-timing" shows it). A candidate for luau-notes KNOWN GOTCHAS.
- Playtester: the Trail check passes in the pre-opening state only because the corn border is walk-through (ISSUES #1). In Edit, `_G.D4Install.dress("open")` and `.dress("preopen")` switch the dressing (the file is world/d4-90-install.luau, paste it with MODE "status" if _G is empty). Edit calls failed twice while luau-scripter's play sessions ran; I waited and retried, started no play session and stopped none.
- Game Master: finalize only after the release is verified live. Nothing is committed: all new files are untracked.

FILES (T-Interactive/games/giant-pumpkin/world/, every chunk recorded): d4-10-lib, d4-20-core, d4-21-beds, d4-22-boards-decor, d4-23-halloween (vine trim at y 7.5), d4-30-costumes, d4-31-lanternfaces, d4-40-verify-structure, d4-40b-verify-d4-pieces, d4-41-proof-cone-rays, d4-42-proof-trail (three dressings per call), d4-43-proof-reach-names-tags-costumes, d4-44-proof-zone5, d4-45-proof-collision, d4-46-proof-walks-decor, d4-47-proof-trail-entry, d4-48-proof-overlap-gate-line, d4-49-counts-by-state, d4-50-capture-scene, d4-51-capture-extras, d4-52-probes (fidelity-timing, border-solid, swap-table, anchors, faces, listing), d4-90-install, d4-capture.ps1 (UTF-8 with BOM), d4-drop4-inventory.json (3,949 entries). The files equal what ran, except print-label and comment corrections made after the run in d4-20 and d4-21. tools/front.ps1 kept moving Studio's window to a portrait monitor, so captures use d4-capture.ps1.

TOTAL PART COUNT: 820 / 824 (pre-opening, the state I leave; Halloween worst state 831, see ISSUES #2; cap 880, hard limit 1,200)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0) (unchanged; Enabled, Neutral; the only SpawnLocation in Workspace)

REMOVED: None (the empty FestivalField.Edge folder is dissolved by apply after its seven pieces move to Entrance and Border, and undo makes it again; nothing was deleted)

ROLLBACK:
- Undo: in Edit run `return _G.D4Install.run("undo")` (or paste world/d4-90-install.luau with MODE = "undo"). It returns Workspace.Map to the 3,889-entry baseline (EQUAL on d4-01-baseline.json), FarmGate.Posts to Box, removes SeasonParked, and puts the 16 units back in ServerStorage.Drop4Stage.New. To remove my pieces completely afterwards, destroy ServerStorage.Drop4Stage and ServerStorage.Templates.LanternFaces (both created this cycle).
- Lighting before this cycle: untouched. ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128
- Studio ends in Edit with the field APPLIED (Layout "Drop4", FestivalField Status "Open", pre-opening dressing). Nothing was saved or published; no play session was started; no script was touched; Workspace holds Camera, Map, Terrain only (no test giants, demo pumpkins, face chart or D4Temp left).

ISSUES:
#1 [MEDIUM]: The field's corn border is walk-through, so the Trail and players bypass the gate, and two Drop 3 pieces fail decision 11's decor clause
Location: Workspace.Map.FestivalField.Border.CornRing_West and Workspace.Map.FestivalField.Border.Bales (CornRing_North, CornRing_South, CornRing_East have the same property)
Expected: decision 11 (Drop 3: decor a player could walk into collides) and the layout's "every walk is collidable-decor-safe": no non-colliding decor taller than 1 stud within 4 studs of a route; the Trail enters through the gate (the walkthrough routes via the gate front, (90, 1, -45), (90, 1, -147)).
Actual: the five Border pieces are Drop 3's Edge pieces, moved unchanged because the table says "existing, unchanged", and they are CanCollide false. Four of the six gate-front routes (Patch1, 2, 4, 5) cut through CornRing_West at x 76.6..78.9; Patch3 and Patch6 enter at the gate. The zone-3 scan finds CornRing_West and Bales at 0.00 studs from a route in both the open and Halloween dressings (all 40 new parts are clear). Before the opening the closed Gate does not close the field, because the corn lets routes round it; the 12 of 12 Trail successes in that state rest on that.
Impact: the Trail line crosses the west corn instead of entering at the arch (cosmetic); the closed gate is cosmetic; a playtester zone-3 run flags the two pieces.
Fix: architect decides, then world-builder: add recorded property rows to d4-90 (CanCollide true on the four CornRings and Bales, the Drop 3 decision-11 pattern: apply records the old value, undo restores it) and re-run d4-42, d4-46 and d4-47. Probed and reverted (d4-52 MODE "border-solid"): with the border solid, open dressing, all six routes enter at the gate (x 86.6..88.1) with ratios 0.825..0.919 of the Connection table; before the opening the closed Gate then seals the field and the routes return NoPath (no Prize goal exists then, so no Trail is drawn), so the playtester must run the Trail check in the open dressing. Or accept the current state as a deviation.
#2 [LOW]: The Halloween state is 7 parts above the plan's 824 (cap 880)
Location: Workspace.Map.FestivalField (Decor and Halloween)
Expected: PART BUDGET 824 worst state, FestivalField 55. Actual: 831 worst state, FestivalField 61 (pre-opening 820 and 50, under the plan). The 7 extra parts are exactly the seven all-Neon unions that the one-material rule separates from their bodies: 2 Lights unions in Decor, 4 JackPile Faces, 1 LanternGarland_Arch Lanterns.
Impact: none; 49 under the 880 cap and 369 under the 1,200 hard limit.
Fix: architect: set the Part Budget line to 831 worst state and 820 pre-opening; nothing to remove.
#3 [LOW]: Other Drop 3 gate unions are Box and seal their openings (not touched by this cycle)
Location: Workspace.Map.MorePatches.Plot7.Edge.FarmGate.Posts, Workspace.Map.MorePatches.Plot8.Edge.FarmGate.Posts, Workspace.Map.GlasshouseGarden.Edge.FarmGate.Posts (Box 12 x 5.5 x 0.5) and Workspace.Map.Countryside.Near.FieldFences.Field_GatePosts_EastStubble (Box 1.5 x 3 x 6.5)
Expected: the opening between the posts stays open, as Drop 3 did for GatePosts and FairArch.Posts, and as d4-90 now does for the field's FarmGate.Posts.
Actual: each Box union fills its whole bounding box; a ray between the East stubble posts at (97, 1.5, +-1.5) hits, and the three FarmGate.Posts fill their whole gate line.
Impact: none today (the three districts are still reserved; the stubble stub is decoration); a gate in any of them would be a wall when it opens.
Fix: world-builder: set PreciseConvexDecomposition on each when its district opens (one property row each).
#4 [LOW]: Capture tooling does not fit the current Studio layout
Location: T-Interactive/tools/front.ps1 and T-Interactive/tools/capture.ps1
Expected: one front-and-capture call per frame. Actual: Studio's window jumps to a portrait monitor (1096 x 1888 at x 2552) between calls; capture.ps1's 1946 px right edge assumes the Explorer and Properties panels are open and crops 630 px off this layout's viewport; the game's HUD (Next Ribbon, Back, seed bag) shows in every Edit capture.
Impact: captures need the workaround; the HUD sits in every frame.
Fix: world-builder with the Game Master: fold world/d4-capture.ps1 (restores, moves to the primary monitor, maximises, crops the whole viewport, PrintWindow, blank-frame check) into tools/capture.ps1 if captures are wanted again.

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "The Prize Pumpkin Field (applied, pre-opening), the parked costume pieces and the lantern face templates exist only in the open Studio session; I saved and published nothing. Alt+P stays Aiden's and, by the Game Master's decision 11, waits for Drop 4's gates.", "since": "2026-10-15" }

READY FOR REVIEW