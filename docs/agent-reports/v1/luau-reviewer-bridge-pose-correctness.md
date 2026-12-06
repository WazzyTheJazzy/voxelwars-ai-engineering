<!-- Filed by the Game Master, 2026-11-10, from workflow wf_1d18de5b-d0b (review lens correctness). The agent could not write report files; the text below is its returned result, verbatim. -->

## VERDICT: PASS

## FINDINGS

### 1 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:406-467 (restBoxesOf), :503 (meetsCube `for _, own in { r, u, l } do`), :762 (update clears restBoxes only)

Every crouched frame with a block in hand, restBoxesOf rebuilds the whole joint graph from character:GetDescendants(). I measured it in play on Aiden's hub character (66 descendants, 35 of them client Textures; 9 parts; 6 Motor6D, 1 Weld, 1 WeldConstraint). One build takes 42.4 us on the Studio PC, and the SAT for 2 cells adds 3.8 us. Each build leaves about 10 KB of garbage (gcinfo, 12 trials), which is about 600 KB/s at 60 fps. Each build makes 14 CFrame multiplications (6 C0*C1:Inverse, 8 BFS), 14 Inverse and 2 ToObjectSpace calls, about 56 CFrame values, about 40 tables and 2 closures, and about 230 IsA calls. On a low-end phone that is an estimated 0.2-0.4 ms per frame, more in a match with a HeldItem, gear and a cape. The cost is bounded and runs only in this state, and the existing update() already allocates RaycastParams every frame, so this does not block. restCharacter also keeps a reference to the previous (destroyed) character after a respawn until the next crouched frame (negligible).

Fix:

luau-scripter, next time Interact is touched: sort his parts and joints once per character and keep the result until a descendant is added or removed. Joint values (Part0, Part1, C0, C1, Enabled) are still read every frame, so the semantics are unchanged. Replace the block from `local function restBoxesOf(character: Model): { RestBox }` to its `end` with:

```lua
type RestKit = {
	Character: Model,
	Parts: { BasePart },
	Motors: { Motor6D },
	Others: { JointInstance | WeldConstraint },
	Watch: { RBXScriptConnection },
}
type RestLinks = { [BasePart]: { { To: BasePart, Offset: CFrame } } }

local restKit: RestKit? = nil

local function dropRestKit()
	local kit = restKit
	restKit = nil
	if kit then
		for _, connection in kit.Watch do
			connection:Disconnect()
		end
	end
end

-- His parts and joints, sorted once for this character and kept until a descendant is added or removed.
local function restKitOf(character: Model): RestKit
	local kit = restKit
	if kit and kit.Character == character then
		return kit
	end
	dropRestKit()
	local built: RestKit = { Character = character, Parts = {}, Motors = {}, Others = {}, Watch = {} }
	for _, item in character:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(built.Parts, item)
		elseif item:IsA("Motor6D") then
			table.insert(built.Motors, item)
		elseif item:IsA("JointInstance") then
			table.insert(built.Others, item)
		elseif item:IsA("WeldConstraint") then
			table.insert(built.Others, item)
		end
	end
	table.insert(built.Watch, character.DescendantAdded:Connect(dropRestKit))
	table.insert(built.Watch, character.DescendantRemoving:Connect(dropRestKit))
	restKit = built
	return built
end

local function addLink(links: RestLinks, a: BasePart, b: BasePart, ab: CFrame)
	local list = links[a]
	if list then
		table.insert(list, { To = b, Offset = ab })
	else
		links[a] = { { To = b, Offset = ab } }
	end
end

-- `offset` is Part1 seen from Part0 (nil: Part1 now, seen from Part0 now), and the walk goes either way along it.
local function linkJoint(links: RestLinks, p0: BasePart?, p1: BasePart?, offset: CFrame?, holds: boolean)
	if p0 and p1 and holds then
		local held = offset or p0.CFrame:ToObjectSpace(p1.CFrame)
		addLink(links, p0, p1, held)
		addLink(links, p1, p0, held:Inverse())
	end
end

local function restBoxesOf(character: Model): { RestBox }
	local cached = restBoxes
	if cached and restCharacter == character then
		return cached
	end
	local kit = restKitOf(character)
	local links: RestLinks = {}
	for _, motor in kit.Motors do
		linkJoint(links, motor.Part0, motor.Part1, motor.C0 * motor.C1:Inverse(), motor.Enabled)
	end
	for _, joint in kit.Others do
		linkJoint(links, joint.Part0, joint.Part1, nil, joint.Enabled)
	end
	local rest: { [BasePart]: CFrame } = {}
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		rest[root] = root.CFrame
		local queue: { BasePart } = { root }
		local index = 1
		while queue[index] do
			local from = queue[index]
			index += 1
			local edges = links[from]
			if edges then
				for _, edge in edges do
					if not rest[edge.To] then
						rest[edge.To] = rest[from] * edge.Offset
						table.insert(queue, edge.To)
					end
				end
			end
		end
	end
	local boxes: { RestBox } = {}
	for _, part in kit.Parts do
		if countsAsBody(part) then
			table.insert(boxes, { CFrame = rest[part] or part.CFrame, Half = part.Size / 2 })
		end
	end
	restCharacter, restBoxes = character, boxes
	return boxes
end
```

In update(), change `restBoxes = nil -- his rest pose is this frame's` to `restBoxes, restCharacter = nil, nil -- his rest pose is this frame's`. Optionally, in meetsCube, replace `for _, own in { r, u, l } do` with three straight calls (or a module-level reused array) to remove one table per box per cell. Re-run PROVE 2 (192/192) and the C161 analogue afterwards, and time it with the same 2000-iteration loop.

### 2 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:402-404 (countsAsBody)

countsAsBody drops a part when CanQuery is false. Per Roblox's documentation, spatial queries skip a part only when both CanQuery and CanCollide are false; a CanCollide part is queried whatever its CanQuery says. The server's GetPartBoundsInBox would then count a part that the client's rest-pose test skips. There is no divergence today: the live census on client and server found no character part with CanCollide on and CanQuery off (Torso is q=true c=true; death turns both off together; gear, cosmetics and HeldItem have both off). This is latent only. I did not probe the engine rule myself.

Fix:

luau-scripter: add one case to the existing BodyInSemanticsProbe (a CanCollide=true, CanQuery=false part inside the box). If GetPartBoundsInBox returns it, change line 403 to `return (part.CanQuery or part.CanCollide) and part.Name ~= "HeldItem" and part.Name ~= HITBOX_NAME`.

## VERIFIED CORRECT

I found no blocking issues: no CRITICAL, HIGH or MEDIUM; 2 LOW, so the verdict is PASS. I ran one short play session for runtime facts.

**Baseline**
- Studio bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", 102398406188704) never changed its id. It ended in Edit only.
- The 4 changed scripts' Studio hashes equal the scripter's work copies:
  - Interact 41495/4195746017
  - TouchActions 14938/3337673937
  - MetaHarness 133153/4195104300
  - MetaConfig 97463/3453229585
- The orig copies are byte-equal to the mirror at ecd29008.
- 13 related unchanged scripts equal the mirror manifest: AnimationData, Config, Grid, Participant, CharacterService, StanceService, VoxelService, AnimationPlayer, CharacterSkin, CutsceneProbe, Stance, ViewModel, ClientMain.
- I read Interact (1176 lines) and TouchActions (454 lines) to the last line. I read the full diff of all 4 scripts, MetaHarness C56 (3325-3420), CharacterRig in full, StanceService in full, and VoxelService.cellOccupiedByCharacter (323-342).

**Lint**
- Vendored Selene 0.29.0 (game selene.toml, std roblox) on exact copies: 0 errors, 0 warnings, 0 parse errors.
- StyLua 2.5.2 --check (game stylua.toml): clean.

**Rest-pose correctness**
- restBoxesOf walks out from HumanoidRootPart breadth-first, with a visited set, so it cannot loop. A Motor6D places Part1 at Part0*C0*C1:Inverse(); going the other way uses its inverse.
- Weld and WeldConstraint keep their current relative offset, which a rigid joint keeps under animation. A part not reached from the root keeps its live CFrame.
- No client code writes C0, C1, Size or CanQuery on the player's character. The only client C0 write is RigPreview, a preview rig. BowRig's client-only parts are CanQuery=false, so they are skipped. CharacterSkin adds only Textures.
- Live census:
  - Client and server hold the same 9 parts with the same CanQuery: HumanoidRootPart, Torso, Head, 4 limbs, Hitbox, Cosmetic_Head (q=false).
  - The client also has 35 Textures and other non-part extras (66 descendants against 31 on the server).
  - No part has CanCollide on with CanQuery off.
  - Joints: 6 Motor6D, HitboxWeld, 1 WeldConstraint.
- The server filter matches the client's: Include over the characters, name skips HeldItem and Hitbox (same Config.Character.Rig.HitboxName), and box size B*OccupancyScale.

**SAT test (meetsCube)**
- It is a correct 15-axis oriented-box against cube test: radii Σhalf_i|axis·e_i| and h(|Lx|+|Ly|+|Lz|).
- The unnormalised cross axes are scale-invariant.
- Near-parallel cross products (squared length below 1e-6) are skipped, which is standard.

**Nil-safety**
- link checks Part0 and Part1 for nil.
- With no root mid-respawn, every part falls back to its live CFrame. bridgeAim already returns early without a root, and a new character starts at Walk, not Crouch.
- A destroyed part leaves GetDescendants, and reading a stale CFrame cannot error.
- The cache is per frame (cleared at the top of update) and keyed by character. _TestBodyIn clears it.

**Desktop parity**
- The standing path is untouched; its only new statement is `restBoxes = nil`.
- bodyIn is called only inside the crouched, block-in-hand branch.
- TouchCancel does nothing unless touchPrimary or touchSecondary is set. Only TouchActions' buttons set those flags. TouchActions.apply runs releaseAll on desktop on every Mode, cutscene or modal change, and it is a no-op there.
- The mouse's lmbDown and rmbDown are untouched on desktop.
- A double WindowFocusReleased (Interact.onFocusLost plus TouchActions.releaseAll) fires the bow-draw remote at most once, because the second endDraw finds the draw already nil.
- A hide now cancels a draw where the old order (release then primaryUp then releaseDraw) shot it, which is the L1 intent. The Use thumb's effect is unchanged (pressFree is false for touch).

**Studio-only gating**
- _OldBodyIn: `on and RunService:IsStudio()`.
- _TestBodyIn: returns nil outside Studio.
- _TestStep: runs only in Studio.
- TouchActions.Run is created only under IsStudio, and is absent in Edit.
- Stance._TestCrouch sets crouchHeld = on and IsStudio().
- The Crouch command's require runs in TouchActions' own VM, so it reaches the live Stance.

**MetaHarness pin**
- C56_DATA_VERSION "1a6839b341ed" equals the Version of the live AnimationData (hash 1710091370).
- The Keeper_Hammer clip text is identical (6109 characters) between 76f6acac (2ef813e2e35a) and ecd29008 (1a6839b341ed).
- The MetaConfig change is a comment only.

**Other checks**
- No remote or handler changed, no new connections, no new tunables.
- DebugBridge's new oldBodyIn key has no consumer that checks the key set.

**Play session**
- Before play: no other game running; RobloxPlayerBeta 42168 was windowless, so it was the known idle leftover.
- I set DevPlayLock to "bodyin-reviewer-correctness 1794359701" before play and cleared it to nil after. No workspace attributes remain and no instances were created.
- The console showed only the 3 boot lines.

## NOT CONFIRMED

- **Strict typing:** Luau type analysis of the --!strict code was not run. There is no luau-analyze on this machine, and Studio Script Analysis can't be read through the MCP. The `item:IsA("JointInstance") or item:IsA("WeldConstraint")` refinement at Interact:438, and the property reads on that union, are expected to type-check in both solvers. To confirm, Studio's Script Analysis should show no warning on Interact.
- **Real-input bridging:** not checked. RenderStepped was 0 per second during my session too, so B8 (C161 on 1a6839b341ed) still needs a run with real input and the real edge guard: Place ok on every block, no stop, and _OldBodyIn on as the control.
- **Phone cost:** the 0.2-0.4 ms per frame is an estimate scaled from the PC measurement (42 us per build). To confirm, use the MicroProfiler on a low-end phone while crouched with a block in hand.
- **Match character:** the census was taken on the hub character only. A match character with HeldItem, gear, cape and BowRig parts was not measured.
- **Engine rule:** the rule that a CanCollide part is queried whatever its CanQuery says (finding 2) comes from Roblox's documentation and was not probed here.
- **Server lag:** the server's root lags behind the client's by the ping. This is not part of this change, so I did not assess it.
