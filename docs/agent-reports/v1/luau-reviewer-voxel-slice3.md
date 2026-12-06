=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, round voxel3d, slice 3 (game root T-Interactive/games/voxelwars/, never gamemaster/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-voxel-slice3.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md, section 9; wiring notes in reports/v1/experience-designer-voxel-pack.md; claims in reports/v1/luau-scripter-voxel-slice3.md
Task: final code review of slice 3, the voxel animation pack wired, keepers, final atlas and review fixes: git diff 8a29502 d37d185 -- src-mirror
Scope: MEDIUM — the whole diff of 21 scripts read; AnimationPlayer read in full (1,194 lines), the rest as diff plus the code around each change; 9 integration points checked (Interact, CombatService.attack and Attack, MatchEvents, MatchService.HandleDeath and SpawnPlayer, ShopService.purchase, QueueService countdown, ChestCutscene touch restore, CharacterRig collision, ArenaPortal geometry); out of scope: AnimationData's body, skipped as asked and measured by script instead.
Completeness: AnimationPlayer read to its last line. 17 changed scripts compared with Studio by byte length: all equal, so mirror lines are Studio lines. Lines quoted in issues #1, #2, #3, #4 and #6 read from Studio Source; #5's pin block read from Studio too.
Play session: none; Edit only, as get_studio_state showed. Runtime points are under Not confirmed.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (84 scripts, mirrored 2026-11-03T20:04Z)
- Caveat, buglist #21: remote-audit's regex misses Net.Get("X").OnServerEvent, so the gate proves nothing about handlers. By hand instead: the diff adds no Net.Get, no OnServerEvent, no FireServer and no new FireClient in game code. The one FireClient change is in MetaHarness (Studio only).

ISSUES: 6 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 5)

#1 [MEDIUM]: Stumble_Back hides the swing of anyone being hit from the front
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer:844-857, with ReplicatedStorage.Shared.Config:720 and 741-743   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau:844)
Expected: section 9: "A clip is never longer than the action it decorates", and a swing the player makes stays in sight. The scripter's own line 693 keeps that rule for Land_Soft: "a soft landing must not hide a swing".
Actual: compose (lines 357-371) lets a higher layer replace every joint in its mask. Stumble_Back is React, above Action, with mask `all`, for 0.6 s. The old HitFlinch was React with `{ root, neck }` for 0.27 s, so the arms kept swinging. Hits can land every 0.45 s and the knockback hop lasts 0.27 s, so the clip outlives both. StopOnMove cannot end it before MoveGrace 0.3 s, and on a player standing still it runs the full 0.6 s.
Impact: two players trading blows face to face is the core of the game, and it is the case that picks Stumble_Back. Each one's swing is covered for most of the fight, for every viewer and for the player himself. Nothing about combat changes: the hits still land, but the clicks stop showing. The scripter's "8 clicks gave 8 clips" does not cover this: that log records clips started, not clips seen, and his report does not say he was being hit at the time. I read this from the rows and compose, not from motion, so confirm in hand: fight a bot face to face, clicking.
Fix: luau-scripter — in playCue, a blow landing while the Action layer is busy takes HitFlinch instead; the server's cue, the tint and the tumble timer are untouched. A player who is not acting still gets the full stumble.
Current code:
```lua
local function playCue(rig: Rig, clipId: string)
	if not PACK_ON then
		play(rig, clipId)
		return
	end
	local now = os.clock()
	if clipId == "HitFlinch" or clipId == "Stumble_Back" then
		rig.HitAt = now
	end
	local chosen = packClip(rig, clipId, now)
	if chosen then
		play(rig, chosen)
	end
end
```
Replacement code (complete function, paste as-is):
```lua
local function playCue(rig: Rig, clipId: string)
	if not PACK_ON then
		play(rig, clipId)
		return
	end
	local now = os.clock()
	if clipId == "HitFlinch" or clipId == "Stumble_Back" then
		rig.HitAt = now
	end
	-- Stumble_Back owns both arms for longer than the time between hits. A blow landing while he is acting
	-- takes the old flinch, which moves only RootJoint and Neck, so the swing stays in sight. CharacterSkin
	-- tints from the cue itself, so the tint is the same either way.
	local action = rig.Layers.Action
	if clipId == "Stumble_Back" and action.Clip and action.Target ~= 0 then
		clipId = "HitFlinch"
	end
	local chosen = packClip(rig, clipId, now)
	if chosen then
		play(rig, chosen)
	end
end
```
Verify after: PlayLog in a face-to-face fight, clicking, shows Swing_n and HitFlinch; the same fight without clicking shows Stumble_Back. C42 reads the server's cue, so it stays as it is.

#2 [LOW]: The portal dive can start under a chest cutscene
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:1422-1428   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:1422)
Expected: "The chest cutscene hides the HUD and panels and stops interaction" (line 1263); nothing else changes them under it.   Actual: updatePortalDive has no cutsceneHidden check, so at countdown 1 closePanels clears the panel the cutscene promised to bring back, sets touch controls on, calls onModal(false), plays UiClose, and the dive turns his root.
Impact: for up to about 1.5 s a phone can show its touch controls over the vault, and a close sound plays. It heals itself: setCutsceneHidden (line 1285) sets touch from openPanel on exit, and the match start was about to close that panel anyway. No paid roll is hidden: the reveal is not a HubPanel.
Fix: luau-scripter — add `or cutsceneHidden` to the guard.
Current code:
```lua
	if
		stopPortalDive
		or countdown > pack.PortalDiveAtCountdown
		or player:GetAttribute("Mode") ~= nil
	then
		return
	end
```
Replacement code (paste as-is):
```lua
	if
		stopPortalDive
		or cutsceneHidden
		or countdown > pack.PortalDiveAtCountdown
		or player:GetAttribute("Mode") ~= nil
	then
		return
	end
```

#3 [LOW]: Portal_Dive carries a colliding Torso 3.4 studs ahead, and designer's note 13 says it does not collide
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:1429-1443 and ReplicatedStorage.Shared.Config:824; the fact is ReplicatedStorage.Shared.CharacterRig:90   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:1429)
Expected: the turn and the clip cannot shove him.   Actual: the turn cannot: it is rotation only, at his own position, with his velocity kept. The clip can: its RootJoint keys reach Z -3.38 and Y +1.68, and `parts.Torso.CanCollide = true`, so "the collision capsule stays behind" in note 13 does not hold on this rig. I listed the solids in Workspace.Map at torso height within range: only six pillar courses (x = +/-6.5, z = 16) and one tree trunk 37 studs out, plus walls at 42 and 43 studs, which would be behind a player inside the 40-stud range. The portal face and front columns do not collide. So it takes one of a few spots, such as beside a pillar facing across it.
Impact: at worst a nudge or a small throw in the hub, for at most about 1.5 s, before the match replaces the character. No effect on the match. Not driven: the scripter's run stood 6 studs from the face, clear of the pillars.
Fix: luau-scripter — no dive if something solid is in the clip's path. If you would rather not add the cast, stand beside a pillar at countdown 1 first and only take this if it visibly shoves him.
Current code:
```lua
	local map = workspace:FindFirstChild("Map")
	local face = map and map:FindFirstChild(META.Hub.Fx.PortalFace, true)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		face
		and face:IsA("BasePart")
		and root
		and root:IsA("BasePart")
		and (face.Position - root.Position).Magnitude <= pack.PortalDiveRange
	then
		closePanels()
		stopPortalDive = AnimationPlayer.PortalDive(face)
	end
end
```
Replacement code (the helper goes directly above `local function updatePortalDive`; the second block replaces the lines above):
```lua
-- Portal_Dive carries his Torso, which collides, this far ahead of the root. No dive into a solid.
local function portalDiveClear(
	character: Model,
	root: BasePart,
	face: BasePart,
	studs: number
): boolean
	local torso = character:FindFirstChild("Torso")
	local flat = (face.Position - root.Position) * Vector3.new(1, 0, 1)
	if not torso or not torso:IsA("BasePart") or flat.Magnitude < 0.1 then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.RespectCanCollide = true
	local from = CFrame.lookAt(root.Position, root.Position + flat)
	return workspace:Blockcast(from, torso.Size, flat.Unit * studs, params) == nil
end
```
```lua
	local map = workspace:FindFirstChild("Map")
	local face = map and map:FindFirstChild(META.Hub.Fx.PortalFace, true)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		face
		and face:IsA("BasePart")
		and character
		and root
		and root:IsA("BasePart")
		and (face.Position - root.Position).Magnitude <= pack.PortalDiveRange
		and portalDiveClear(character, root, face, pack.PortalDiveClearStuds)
	then
		closePanels()
		stopPortalDive = AnimationPlayer.PortalDive(face)
	end
end
```
In Config, directly after the PortalDiveRange row (line 824):
```lua
			PortalDiveClearStuds = 3.4, -- how far the clip carries his Torso ahead of the root
```

#4 [LOW]: C56's `still` column cannot fail
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe:753 and 797-812   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/CutsceneProbe.luau:797)
Expected: `still` catches a clip that does not move the rig.   Actual: AttachPreview sets AnimIdle to Idle, so Idle runs on the Base layer under every clip. Idle moves Neck and both shoulders by up to 0.094 rad and the tolerance is 0.0005. Every one of the 34 masks holds Neck or a shoulder, so `moved` is true whatever the clip does. A clip of blank keys passes. The scripter's C56 control removed a row and changed a number; it did not test this column.
Impact: test only. I measured the data by script, and all 34 clips do move today; the smallest is Keeper_Nod at 0.29 rad.
Fix: luau-scripter — ask the clip's own keys, with a floor above Idle's sway. Control: blank one clip's keys and C56 must list it.
Current code:
```lua
local PACK_STILL_TOLERANCE = 0.0005
```
```lua
			local moved = false
			for _, joint in row.Mask do
				local motor = rig:FindFirstChild(joint, true)
				if motor and motor:IsA("Motor6D") then
					local _, angle = motor.Transform:ToAxisAngle()
					if
						math.abs(angle) > PACK_STILL_TOLERANCE
						or motor.Transform.Position.Magnitude > PACK_STILL_TOLERANCE
					then
						moved = true
					end
				end
			end
			if not moved then
				table.insert(still, name)
			end
```
Replacement code (the constant and helper replace the constant line; the last block replaces the loop):
```lua
local PACK_MIN_MOTION = 0.1 -- radians or studs; Idle itself sways Neck and the shoulders by up to 0.094

-- Whether a clip's own keys leave rest. This rig runs Idle under every clip, and Idle moves Neck and both
-- shoulders, so a Motor6D's Transform cannot say what the clip did.
local function clipMoves(clip: any): boolean
	for _, track in clip.Tracks do
		for _, q in track.Q or {} do
			if 2 * math.acos(math.min(1, math.abs(q[1]))) > PACK_MIN_MOTION then
				return true
			end
		end
		for _, p in track.P or {} do
			if Vector3.new(p[1], p[2], p[3]).Magnitude > PACK_MIN_MOTION then
				return true
			end
		end
	end
	return false
end
```
```lua
			if not clipMoves(clip) then
				table.insert(still, name)
			end
```

#5 [LOW]: C56's pins leave out swing rate, reach, damage and mining
Location: game.ServerStorage.VoxelTest.MetaHarness:3226-3237   (mirror: ServerStorage/VoxelTest/MetaHarness.luau:3226)
Expected: the numbers section 9 and this round's brief name are pinned.   Actual: ten rows, none for MaxAttacksPerSecond, AttackReach, ReachSlack, damage or break time. Those did not change: I checked the diff by hand (see Priority 1). The gap is only in what C56 would catch next time.
Impact: test only.
Fix: luau-scripter — replace the table. The values are today's: Config:45, 49, 52, 309; Items:57; Blocks Wool 0.6; Clay 1.6 over WoodPickaxe Speed 2.
Current code:
```lua
local C56_PINS: { { Name: string, Have: any, Want: any } } = {
	{ Name = "HitInvulnerability", Have = Config.HitInvulnerability, Want = 0.45 },
	{ Name = "KnockbackHorizontal", Have = Config.KnockbackHorizontal, Want = 38 },
	{ Name = "KnockbackVertical", Have = Config.KnockbackVertical, Want = 26 },
	{ Name = "EatGap", Have = Config.Remote.EatGap, Want = 0.8 },
	{ Name = "ShotCooldownSlack", Have = Config.Remote.ShotCooldownSlack, Want = 0.1 },
	{ Name = "PlaceRepeat", Have = Config.Input.PlaceRepeat, Want = 0.16 },
	{ Name = "BowCooldown", Have = (Items :: any).Gun.Cooldown, Want = 3 },
	{ Name = "WalkSpeed", Have = Config.Character.WalkSpeed, Want = 16 },
	{ Name = "JumpHeight", Have = Config.Character.JumpHeight, Want = 4.3 },
	{ Name = "CueMinGap", Have = Config.Anim.CueMinGap, Want = 0.15 },
}
```
Replacement code (paste as-is; HitInvulnerability stays first, the live gap test reads it by index):
```lua
local anyItems = Items :: any
local C56_PINS: { { Name: string, Have: any, Want: any } } = {
	{ Name = "HitInvulnerability", Have = Config.HitInvulnerability, Want = 0.45 },
	{ Name = "KnockbackHorizontal", Have = Config.KnockbackHorizontal, Want = 38 },
	{ Name = "KnockbackVertical", Have = Config.KnockbackVertical, Want = 26 },
	{ Name = "MaxAttacksPerSecond", Have = Config.MaxAttacksPerSecond, Want = 12 },
	{ Name = "AttackReach", Have = Config.AttackReach, Want = 12 },
	{ Name = "ReachSlack", Have = Config.Combat.ReachSlack, Want = 3 },
	{ Name = "FistDamage", Have = Config.FistDamage, Want = 5 },
	{ Name = "WoodSwordDamage", Have = anyItems.WoodSword.Damage, Want = 20 },
	{ Name = "BreakWoolByHand", Have = anyItems.BreakTime("Wool", nil), Want = 0.6 },
	{ Name = "BreakClayPickaxe", Have = anyItems.BreakTime("Clay", "WoodPickaxe"), Want = 0.8 },
	{ Name = "EatGap", Have = Config.Remote.EatGap, Want = 0.8 },
	{ Name = "ShotCooldownSlack", Have = Config.Remote.ShotCooldownSlack, Want = 0.1 },
	{ Name = "PlaceRepeat", Have = Config.Input.PlaceRepeat, Want = 0.16 },
	{ Name = "BowCooldown", Have = anyItems.Gun.Cooldown, Want = 3 },
	{ Name = "WalkSpeed", Have = Config.Character.WalkSpeed, Want = 16 },
	{ Name = "JumpHeight", Have = Config.Character.JumpHeight, Want = 4.3 },
	{ Name = "CueMinGap", Have = Config.Anim.CueMinGap, Want = 0.15 },
}
```

#6 [LOW]: C52 prints noCell but does not fail on it
Location: game.ServerStorage.VoxelTest.MetaHarness:3079-3085   (mirror: ServerStorage/VoxelTest/MetaHarness.luau:3079)
Expected: "all 131 keys have a cell" is something C52 enforces.   Actual: it is a printed column. A key that lost its cell would pass. Today it is true: noCell=[] in the scripter's run.
Impact: test only.
Fix: luau-scripter — add the condition.
Current code:
```lua
		#e.missing == 0
			and e.v3Live == 0
			and e.atlas == IconRects.Atlas
			and e.atlas ~= IconRects.AtlasV3
			and e.keys > 0
			and e.v4Cells == V4_ONLY_CELLS
			and e.onAtlas == V4_ONLY_CELLS,
```
Replacement code (paste as-is):
```lua
		#e.missing == 0
			and #e.noCell == 0
			and e.v3Live == 0
			and e.atlas == IconRects.Atlas
			and e.atlas ~= IconRects.AtlasV3
			and e.keys > 0
			and e.v4Cells == V4_ONLY_CELLS
			and e.onAtlas == V4_ONLY_CELLS,
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74. No client PurchaseFinished handler in the place (grep: a comment in ReceiptService, and PassService's server-side re-check at line 294). This diff touches neither.
- ProcessReceipt count: 1 at ReceiptService:74.
- PolicyService: PolicyGate:33, used by CrateService and PassService; not touched by this diff, no store or crate line changed. Its fail-closed behaviour was not re-read this round.
- Free text between players: none added. No TextBox under StarterGui, and no script creates one.
- Client-supplied amount/reward/position/outcome: none added. No remote changed. The new cues are server attributes, and the portal turn is the client's own root, rotation only.

VERIFIED CORRECT:
- Security: new cue numbers 21-25 are written only by the server (AnimationCues:77). A client's write to the attribute stays on that client. An unknown number fails safe: AnimationPlayer.onCue (lines 864-867) and AnimationCues.Decode read ANIM.Clips and stop on nil, and CharacterSkin needs a matching index.
- Data: no DataStore, schema or profile line in the diff.
- Memory and lifecycle: rig state dies with the rig (untrack on tag removal or Destroying); sequence and lastCue have weak keys; KioskRigs lives in match.Data; keeper prompt connections live and die with the prompts.
- Cross-system: the Death event's fields (MatchService:831) match onDeath. Spawned and Knockback have one listener each, connected only under ANIM.Voxel (AnimationCues:178-182). MatchEvents.Fire pcalls every listener, so a listener error cannot break an attack. All 154 IconRects rows match art/icons/icons-v4.json by script, no mismatch. The atlas id is in content/assets.json.
- Conventions: --!strict kept; no new deprecated API; the pack's tunables are in Config.Anim.Voxel.
- Priority 1, combat and trust: no combat number moved. The Config diff has 2 hunks and no removed lines; Items, Interact and Blocks are not in the diff; CombatService gains one line (line 205), after the knockback is already applied. The 0.2 s guard is clip only: Interact fires the remote first and localAction returns nothing (Interact:266-267). AnimationPlayer has no FireServer and writes no WalkSpeed, JumpHeight, state or velocity; its only writes are the preview's Anchored and AnimIdle (lines 977-980) and the dive's root.CFrame (line 1084). Hitboxes: the Hitbox part is welded to the root (CharacterRig HitboxWeld), and server reach uses root positions, so RootJoint keys cannot move a hit. The attacker-in-front test checks both roots for nil and runs the same for bots. Kill_Flex is not lost to the Swing cue: HandleDeath fires later, and the scripter measured it 0.13 s after. Keeper props: Anchored, CanCollide, CanQuery and CanTouch false and Massless, set before parenting; only spawnNpcs and CreateKiosk call AttachKeeperProps, after StandRig, so no fighting bot gets one. AnimIdle is read only by AnimationPlayer; the shop uses Kiosks positions and the Shop attribute.
- Priority 2, publish safety with the switch off: the path is today's in behaviour. Clips stays 20, rows and Voxel are absent, and AnimationCues does not connect the 3 new listeners, so Fire returns at once for Knockback and Spawned. Death has no new listener. PACK_ON guards every AnimationPlayer branch; advance's `not row.HoldForever` is true for every old row. KeeperIdleByRole is empty, so keepers use "Idle", and KeeperProps has no "Idle" row. IconRects has Atlas = V3 and V4Only empty, so UIKit never watches and never changes a label. CharacterSkin checks `clip and` before comparing, so a nil stumble index cannot tint. ShopService.keeperAnswers and MetaUI.keeperAnswers still run with the switch off, but end in CueModel returning false at line 63 and a PACK_ON check, so nothing is written. The 36 old clips are byte-identical between the commits by script (Walk differs only by the file's closing lines). This agrees with the scripter's forced-off run. Its cost, agreed: AnimationData loads with the switch off, 48 ms once and 1,651 KB (scripter's issue #3).
- Priority 3, AnimationPlayer: no per-frame table per rig in updatePack; MOVE_LAYERS is static. The void raycast is limited to one per rig per 0.25 s, and only while falling at 30 studs/s or more. playLog and both Debug hooks are Studio only (lines 154, 1119, 1126). No stuck pose found: a dance or slump ends at CelebrateUntil, and a new character is a new rig; the bow draw is cancelled by updateHold on a swap; Portal_Dive and Lose_Slump both StopOnMove. Death: updatePack and onLanded return early, Death composes last, and every life is a new rig (CharacterService.Spawn). updateCelebrate does press its clip over other Action clips, but only for the end screen.
- Priority 4, portal dive: the turn cannot fling or move him. Leaving a queue gives a nil countdown and lets go. The countdown cannot climb without passing nil: QueueService sets EndsAt nil below the minimum and only shortens it when full. A failed launch leaves him holding at 0 until he moves. closePanels touches HubPanels only: purchases are granted on the server, and rolls show through Moments, not panels. See issues #2 and #3.
- Priority 5, UIKit and V4Only: the failure path is right. Keyed labels go back through showIcon, V4Only keys skip the blank v3 cell, and keyless saved labels move to v3 at the same rect. Of the 71 saved IconKeys, 3 have no cell (Check, Robux, VIP); all 10 labels with them hold their own Theme.Icons image, so a v4 failure does not touch them. TimedOut is not treated as failure, which is right, since the label keeps its image id. 16 of the 31 V4Only keys end hidden on a v4 failure, with a sibling Swatch if there is one: acceptable for a failed asset.
- Priority 6, checks:
  - C52: not vacuous. It uses the real SetIcon, requires exactly 31 cells on the atlas and fails with the switch off, and the bad-id control failed it. Only noCell is unenforced (#6). It proves the label points at the rect, not that the pixels are right; the rect check above and the scripter's look cover that.
  - C56: both, and neither is about the clips' timing. The pins read config against hand-written numbers (gaps in #5). The live part is real and measures the server's hit window, smallest gap 0.494 s, but nothing in AnimationPlayer can reach that window. `still` cannot fail (#4). It calls AnimationPlayer.Play directly, so it would still pass with every trigger unplugged: the wiring evidence is the scripter's hand-run PlayLog. Section 9's "never longer" rule has no check. By the data it holds for eat (0.8 against 0.8), place (0.13 against 0.16) and bow (0.3 + 2.53 against 3), and fails only for Stumble_Back (#1).
  - C57: not vacuous. It now goes through the real mirror (wearFrame's return is checked), runs both line paths, and requires rows > 0 and the exact line count. The other-player control failed it.
  - C53: not vacuous. No slot change now fails, every panel must mount something, and Classes must exceed the budget (8 live against 6).
  - The regression caveat stands: all but C51 ran before the last two small edits, so C01-C57 in one session on the final build is still owed by the Game Master.
- Not confirmed:
  - Everything about motion in real time, a phone, first person and a real second client: Aiden's hands and the Game Master's run.
  - #1 and #3 in play: the steps are in those issues.
  - A rig streaming in whose last cue was its spawn plays Respawn_Pop once (AnimationPlayer:891-894): cosmetic, 0.5 s, and it stops if he is moving. Watch for it on a second client.
  - On the owner's client the pack's RootJoint keys also shift the colliding Torso a little in a match: up to 0.47 back (Stumble_Back), 0.65 up (Respawn_Pop), 0.75 up (Win_Dance3). No combat effect, as above; a low ceiling could nudge him.
  - By read only, as the scripter also says: the hit tint on Stumble_Back, a real defeat ending, leaving the queue mid-dive, a keeper greeting from a second player.

WAITING ON AIDEN:
- None

FIX ORDER: #1, then a PlayLog fight and C42; #2 to #6 in the same pass, in any order; #3 needs its Config row with it; then C52 and C56 again and the owed C01-C57 run.

First-pass result at d37d185: NEEDS FIXES. The re-review below replaces it.

=== RE-REVIEW: slice 3 fixes, 2423e26 ===
Cycle: VoxelWars one-shot, round voxel3d, slice 3 re-review
Studio: 4f2796dd-b455-496e-af09-b37093b0a153 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-voxel-slice3.md
Architecture: as above
Task: focused re-review of git diff d37d185 2423e26 -- src-mirror: my #1-#6, YieldsToAction, the drawn bow, end-of-match cues 26-29, ToolSwing, H("endMatch"), switch-off.
Scope: FOCUSED — the whole diff of the 6 changed scripts read; AnimationData's body skipped and compared by script; 8 integration points checked (Match.End, Match.IsAlive, MatchService.LeaveMatch and Close, LobbyService.SendToLobby, CharacterService.Spawn, Bot.LoadCharacter, the Participant lookups, Rewards.ShowEnd with MetaConfig.EndTitles); out of scope: the checks themselves, which the 57/0 run covered.
Completeness: every changed line read. 9 scripts compared with Studio by byte length, all equal: the 7 this diff changed, plus Rewards and MatchService.
Play session: none; Edit only, as get_studio_state showed.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (84 scripts, mirrored 2026-11-03T21:14Z)
- Caveat, buglist #21, as before. By hand: this diff adds no remote, no handler and no FireServer.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

MY ISSUES, ALL IN:
- #1 [MEDIUM]: in, at AnimationPlayer:674, 700 and 881, with the scripter's two changes. Both are right; see below.
- #2 [LOW]: in as written, MetaUI:1444. Read only, not driven.
- #3 [LOW]: in as written, MetaUI:1403 and 1461, Config:848. The scripter drove both spots: no dive at the pillar, a dive when clear.
- #4 [LOW]: in as written, CutsceneProbe:757. His control failed it on blanked keys.
- #5 [LOW]: in as written, MetaHarness pins, 17 rows.
- #6 [LOW]: in as written, MetaHarness:3080. The failure path was not driven; it is one condition.

THE SCRIPTER'S TWO CHANGES TO #1:
- A drawn bow is not acting (isActing, line 674): right, and my replacement had this bug. updateHold keeps Bow_Draw_New on the Action layer with Target 1 for as long as a bow is in hand, so my check would have turned every front hit on a bow holder into HitFlinch. I went through every Action row: swings, mining, place, eat, the release, Respawn_Pop, the dances, Lose_Slump, Portal_Dive and the keeper answers. Mine_New loops only while AnimMining is set, and the others end or are bounded by a timer or a move. Bow_Draw_New is the only standing pose, so one exclusion is enough. A fading clip (Target 0) does not count, so a clip on its way out does not change the choice.
- YieldsToAction (line 700, rows at Config:740, 743, 747, 749): right, and it closes the case my fix left open, a swing started during a stumble. It also keeps a drawn bow from cancelling a landing or a stumble, where the old Land_Soft rule would have; firing still does, because the release is acting. Leaving it off Void_Flail and Kill_Flex is right: Void_Flail means he is doomed, and Kill_Flex's mask leaves the right arm free. A Tumble_Air started while acting can show for a frame before it fades: cosmetic. No allocation is added on this path.
- His log agrees with my read: clicking, 14 clicks gave 14 swings and 6 HitFlinch; not clicking, 8 Stumble_Back.

END-OF-MATCH CUES 26-29:
- Could a dance stick into the next match or a respawn? No. Celebrate state lives on the rig object, and there is one rig per Model. Every life is a new Model: players through LoadCharacter, bots because Bot.LoadCharacter destroys the old one and clones the template. After the end screen, Close calls LeaveMatch, then SendToLobby, then CharacterService.Spawn, so he is replaced at the same time the timer ends. track replays only Respawn_Pop, so a re-tracked rig does not restart a dance. The timer is wall clock: an off-screen rig stops on its first update, and CelebrateSeconds equals EndScreenTime. A respawn still pending at the end (SpawnPlayer refuses only Closed) gets a new rig with no dance, so he just stands.
- Could the cue reach someone who left? No. LeaveMatch sets InMatch and Alive false, and Match.IsAlive needs both (AnimationCues:182). Alive starts false (MatchService:147), so nobody not yet spawned gets a cue. Eliminate and HandleDeath set it false too. A released bot is out through the same LeaveMatch.
- Could it error on a missing rig? No. Participant.Character checks the type, Participant.Humanoid returns nil with no character and at 0 health (so the Health check on line 182 is redundant, and harmless), and Cue looks the character up again. Match.End iterates winners before it fires, so winners is always a table, and MatchEvents.Fire pcalls each listener anyway.
- Do the title and the cue agree? Yes. Both come from the same winners in Match.End. No winners gives "DRAW", whose Moment is Defeated, so Celebrate(false), and the server slumps everyone alive. So the same-kind guard in celebrate (line 855) never flips a dance to a slump. His own dance can differ from what others see: as he says, harmless.
- Numbers: appended only, 29 of 63 used, the old 25 unchanged, behind the switch. Cue attributes are server writes, as before.

TOOLSWING (AnimationPlayer:827): fine. It reads the held item at swing time, only under the swing guard, and does not touch the combo count. Swing_3's hit frame is 0.17 s, inside SwingMinPlaySeconds 0.2.

H("endMatch") IS STUDIO ONLY: yes. Main requires MetaHarness only under Config.IsStudio, MetaHarness.Init asserts RunService:IsStudio (line 180), and HarnessCall is a BindableFunction created by the harness in ServerStorage, which no client can reach. PoseClip's new rig argument is behind CutsceneProbe's assert (line 1006). One caution for testers: endMatch runs the real Match.End, so RewardService pays. Use it in a session with the metaGrant snapshot.

SWITCH OFF IS STILL TODAY'S: yes.
- Config: YieldsToAction, the cued list, EndClips and ToolSwing are all inside the Voxel3D.Enabled block. Clips stays 20.
- AnimationCues: the MatchEnded listener connects only under ANIM.Voxel. endPick is a separate Random made at load and affects nothing.
- AnimationPlayer: isActing and celebrate run only from updatePack (line 743, behind PACK_ON) and from playCue and Celebrate past their PACK_ON checks.
- MetaUI: updatePortalDive returns first with no pack.
- AnimationData: the old 36 clips are byte-identical to 8a29502 by script. Only Swing_1, Swing_2, Swing_3 and Keeper_Beckon changed since d37d185, at the same lengths. The Version string is read only by DebugState, the harness and the probe. Studio's copy has the same byte count, and art/anim's file is identical to the mirror's.
- The scripter's forced-off run agrees: no dance or slump on an ended match.

KID SAFETY:
- Paid grants: no change in this diff; only in ProcessReceipt at ReceiptService:74, as above.
- ProcessReceipt count: no change in this diff; 1, as above.
- PolicyService: no change in this diff; PolicyGate's fail-closed behaviour not re-read this round.
- Free text between players: none added.
- Client-supplied amount/reward/position/outcome: none added. The server picks a rig's end clip, display only, and no remote changed.

VERIFIED CORRECT:
- Security: no remote, handler or client write added; cues 26-29 are server attributes.
- Data: no DataStore, schema or profile line in the diff.
- Memory and lifecycle: as answered above. The new code holds no state outside the rig, and winners is local to one call.
- Cross-system: Config rows, cue names and EndClips match AnimationPlayer and AnimationCues. The harness's Match.End and FindByRef calls match their signatures.
- Conventions: --!strict kept; the new tunables are in Config.Anim.Voxel.
- Not confirmed:
  - Everything about motion in real time, a phone, first person and a real second client. This is still the biggest gap: the end-of-match and stumble evidence is logs and held frames.
  - A loser who keeps clicking during the end screen: the swing replaces the slump for a frame, then updateCelebrate restarts it from the top. Cosmetic, read only. Look for a stutter in hand.
  - A rig streaming in during the end screen just stands, because end cues are not replayed. An off-screen rig's isActing can be stale, because its layers do not advance, so an unseen blow may pick the flinch. Both harmless.
  - #2 with a real chest cutscene is read only, as the scripter says.
  - The re-keyed Swing_1, Swing_2, Swing_3 and Keeper_Beckon are data, not code. The tester flags Swing_2 at 0.28 s as possibly reading like a punch with a sword held up: Aiden's eyes.
  - Outside this diff, not judged here: the tester's report shows the 57/0 run needed two retries. C50 failed once on a bad paste, and C23 first passed vacuously (gold=0 computed=0), then passed for real at gold=252. His MEDIUM on C23 still needs an owner.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
