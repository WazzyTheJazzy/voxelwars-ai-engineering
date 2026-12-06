<!-- Filed by the Game Master, 2026-11-10, from workflow wf_1d18de5b-d0b (review lens server-parity). The agent could not write report files; the text below is its returned result, verbatim. -->

## VERDICT: PASS

## FINDINGS

### 1 [LOW] ServerScriptService.Server.Services.VoxelService:35 (mirror src-mirror/ServerScriptService/Server/Services/VoxelService.luau:35) and ReplicatedStorage.Shared.Config:522

The occupancy box is defined in two places. The server hard-codes `local OCCUPANCY_SCALE = 0.96 -- slightly smaller than a cell, so touching walls is fine`, and the client's bodyIn reads `Config.Input.Bridge.OccupancyScale = 0.96`. Both are 0.96 today (both 1.44-stud half boxes), so they match. But if someone tunes one and not the other, the client and server checks quietly disagree at every cell edge. This predates this change: the old drawnBodyIn read the same Config row.

Fix:

luau-scripter, the next time VoxelService is edited (not blocking). Change VoxelService line 35 to `local OCCUPANCY_SCALE = Config.Input.Bridge.OccupancyScale -- one row: Interact's bodyIn asks the same box`, so the server and client read one row.

### 2 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:869 (update(), the crouched hold-back) against ServerScriptService.Server.Services.VoxelService:323-341 (cellOccupiedByCharacter)

Two differences remain, and neither comes from the pose. (a) On a live server, the server's copy of his HumanoidRootPart trails the client by roughly one physics send plus buffering. Studio's loopback cannot show this. While he moves away from a body-height cell, the client can send a frame or more before the server's copy has cleared. The server answers "occupied", and the next try comes PLACE_REPEAT (0.16 s) later. While he moves toward a cell, the client holds back slightly early, which does no harm. (b) The server tests every character, the client only his own, so another player or bot in the cell costs one wasted request. The bridge cell is not affected by (a). At rest his legs end exactly at the block top (R6LegLength 2.25, HipHeight 0, root at 3.25), and the 0.96 box top is 0.06 below it, so horizontal lag never changes the answer there. The old drawn check had the same lag.

Fix:

No code change. Game Master or computer-player: in B8, with real input and on a live stage server, count "occupied" replies per 16 crouched places. Act only if they appear on body-height cells.

## VERIFIED CORRECT

The new client bodyIn gives the same answer as VoxelService.cellOccupiedByCharacter for his own body in every state the lens lists. No pose state differs. The rest-pose chain is built correctly.

Studio and copies:
- Studio djb2 matches the scripter's linted copies for all 4 changed scripts:
  - Interact 41495/4195746017, 1177 lines, tail `return Interact`
  - TouchActions 14938/3337673937
  - MetaHarness 133153/4195104300
  - MetaConfig 97463/3453229585
- VoxelService 17713/4052637486, CharacterRig 7491/2406697673, Participant 7502/1542899355, AnimationPlayer 51660/247114639 and Stance 17986/2189762588 equal the ecd29008 mirror.
- I read the full diffs against ecd29008. I read the changed code in Studio: Interact 380-660, 755-925, 1040-1177.

Rest-pose chain:
- CharacterRig.Build makes one Motor6D per Config.Character.Rig.Pivots row. RootJoint and both Hips have Part0 = HumanoidRootPart; Neck and both Shoulders have Part0 = Torso. C0 and C1 are pure translations (pivot minus part centre).
- The engine places Part1 at Part0 * C0 * Transform * C1:Inverse(). On the server Transform is identity:
  - Animate is a 3-line stub, so no Animator tracks exist.
  - Only the client's AnimationPlayer writes Transform: rig joints at :1038, the cape at :824.
  - No server code writes C0 or C1 on a player rig.
- restBoxesOf's forward edge C0*C1:Inverse() and its inverse back edge are therefore exact. Its BFS from the HumanoidRootPart starts at the assembly root the client replicates. PROVE 2's crouched cases (192/192) rule out the Torso being the root.
- The Motor6D branch is tested before the JointInstance branch.
- For a Weld or WeldConstraint, the current offset equals the joint's rigid offset whatever the animation does.

Which parts count:
- The server query returns CanQuery parts and skips the names HeldItem and Hitbox. countsAsBody applies the same filter.
- A live character's queryable parts are the HumanoidRootPart, Torso, Head and the 4 limbs, plus the Hitbox, which both sides skip.
- Every cosmetic and gear part has CanQuery false:
  - CosmeticService.prepare runs on every part of every cosmetic model, including the cape Handle and the filed hat.
  - ClassGear :119, the ClassService prop :213 and the InventoryService HeldItem :165.
  - BowRig's string and arrow parts (:67).
- No client code adds a queryable part to a character. There are no collision groups, so OverlapParams.CollisionGroup changes nothing.
- On death, CharacterService :98-104 sets CanQuery false on every body part, so both sides read the body as clear.

State by state:
- Crouch idle, crouch walk and crossfades: the rest pose does not depend on the animation.
- Jumping: the HumanoidRootPart is replicated and the rest pose follows it.
- Cape, hat and class gear: counted by neither side. They would chain correctly even if queryable, since the cape's Motor6D has identity Transform on the server.
- HeldItem: skipped by name. Its weld to the Right Arm is rigid.
- Right after respawn: the cache is keyed on the character model and cleared at the start of every update (:762). The joints arrive with the model.
- Hitbox: skipped by name on both sides.

Cell edges:
- Both sides use the same Grid.Center and a world-aligned box of half 1.44 (B = 3, scale 0.96).
- meetsCube is a correct 15-axis separating-axis test. The projection radii are right, unnormalised cross axes are valid, parallel crosses are skipped, and touching counts as apart.
- The cut-off cases are measure-zero here because of the 0.06-stud margins.
- A consequence: at standing height his rest-pose legs end exactly at the block top, 0.06 above the bridge cell's box. So bridgeAim's bodyIn is false on both sides there, which is why the assist and the ghost no longer drop out on Crouch_Walk frames. This agrees with the scripter's PROVE 1: client 272/272 frames false, server 0 hits in 119 frames past x 19.9.

Gates and hooks:
- I ran the vendored Selene 0.29.0 on exact copies (Studio-hash-equal) with the game's selene.toml: 0 errors, 0 warnings, 0 parse errors.
- StyLua 2.5.2 --check with the game's stylua.toml: clean.
- The Studio-only hooks are gated on IsStudio exactly like _SetBridge: _OldBodyIn, _TestBodyIn, _TestStep, Stance._TestCrouch, and the creation of TouchActions.Run (:445).
- No remote or handler changed, so R1-R3 and E1-E5 are unaffected.
- Kid safety is unaffected: no purchase, text or remote path was touched. ProcessReceipt was not part of this change.

Run safety:
- Foreman findings: not run on this change. The Game Master mirrors and gates after this PASS.
- Edit only. I did not start a play session and created or changed nothing.
- The Studio id did not change during the run.

## NOT CONFIRMED

1. Live replication lag (finding 2). Studio play-solo cannot show the server's HumanoidRootPart trailing the client.
   - Expected: occasional "occupied" replies on body-height cells while he moves away from them. None on the bridge cell.
   - Step: in B8 on a stage server, crouch-bridge 16 blocks and count "occupied" replies on the server.

2. Landing compression. If the Humanoid's root dips more than 0.06 studs on a landing, the rest-pose legs enter the bridge cell on both sides for those frames. The ghost would drop out for one or two frames after a crouched jump, which is harmless.

3. GetPartBoundsInBox semantics. I did not re-measure that it tests the part's own turned box. The Edit Workspace has no turned CanQuery part among its 802, and I may not create a probe part. This rests on the scripter's 63000-probe measurement and PROVE 2's poses turned 30 degrees (192/192).

4. Luau --!strict type analysis. Not run on the `IsA("JointInstance") or IsA("WeldConstraint")` union refinement. There is no luau-analyze on this machine, and Script Analysis cannot be read through the MCP. Type errors do not change how the code runs.

5. Feel, outside this lens. The drawn crouch legs now visibly overlap the block just placed, which the server would place anyway. A crouched place into one of the cells only the drawn body fills (PROVE 2's cells behind him at torso height, (7,35,470/471)) is now sent and accepted. If the drawn Torso, the one colliding body part, is in that cell, client physics may shove him.
   - Step for computer-player in B8: a crouched place behind him at torso height; watch for a shove.

6. Real-input bridging, the scripter's issue #2. Still pending until Studio draws frames.
