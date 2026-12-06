=== REVIEW REPORT ===
Cycle: voxelwars v1, fidelity build 1
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-fidelity.md
Architecture: T-Interactive/games/voxelwars/architecture-fidelity.md (rev 2 overrides rev 1; targeted reads only, per the task; scripter's report used as the contract)
Task: review the fidelity build's change set: 6-stud blocky character, client-local skins, code-driven animation, Free look cosmetics, schema v3.
Scope: MEDIUM — 5 scripts read in full (1,640 lines: AnimationPlayer, CharacterSkin, CharacterRig, AnimationCues, CharacterService), the rest by diff plus targeted ranges, 17 integration points checked; out of scope per the task: AnimationData (generated; only clip Lengths checked), MetaHarness and BotHarness (reachability only).
Completeness: every script the task listed for a full read was read to its last line. StatsService, CosmeticService, InventoryService, LeaderboardService, LobbyService, ClassService, BotService, MetaUI, Interact, UI and the bot files were read as diff plus the ranges they touch, not whole.
Play session: none; get_studio_state showed Edit, and only read-only Edit chunks ran.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit blind spot (handlers:0), hand audit: 17 Net.Get handlers found. Each has a client fire site, including the aliases in Hotbar, Hud and Interact. The diff changes only Locker_Equip. No handler parameter is an amount, reward, price or outcome.
- schema-guard blind spot (no baseline), hand audit: the v2 -> v3 migration was traced by hand, see Data under VERIFIED CORRECT. Clean. There is still no snapshot for S2/S3 to compare the next build with.

ISSUES: 4 (CRITICAL 0, HIGH 1, MEDIUM 0, LOW 3)

#1 [HIGH]: A dead body stands upright and solid, and eats clicks and shots
Location: ServerScriptService.Server.Services.CharacterService:86-99   (mirror: ServerScriptService/Server/Services/CharacterService.luau:86)
Expected: the client shows the body lying down while Death plays, and a dead player no longer gets in anyone's way (architecture line 313: "the body then lies where it fell").
Actual: on a non-void death only the root is anchored. The server never poses the rig, so the Torso (CanCollide true) and every body part stay upright where the player stood. The Hitbox (1.8 x 5.4 x 1.8, CanQuery true) stays upright too, on every client, even after the Death clip has laid the visible body down.
Impact: for the whole respawn delay, or Match.EliminateDelay (3 s) on a final death, an invisible box sits where the fight is:
- Interact.luau:127-145 takes the first raycast hit, so a click on the box makes the dead player hoverTarget and a block behind it is not targeted. Attacks and breaks do nothing there.
- CombatService.luau:258 spends the cooldown before raycasting, and lines 276-283 return "miss" for a dead victim. A Murder Mystery Detective who fires at the Murderer standing behind a fresh body wastes the shot and waits out the Bow's 3-second Cooldown.
- The previous rig was also queryable when dead, but it was unanchored and could fall over. Anchoring plus the wider box is the regression.
Fix: luau-scripter — on death, clear CanCollide, CanQuery and CanTouch on every part of the body, on void and non-void deaths alike. A dead body then also stops blocking placement; architecture line 237 is about bodies in play, so architect should note the wording.
Current code:
```lua
	humanoid.Died:Once(function()
		AnimationCues.Cue(p, "Death")
		if deathCause[p] ~= "void" then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.Anchored = true
			end
		end
		if onDied then
			onDied(p, character)
		end
	end)
```
Replacement code (complete block, paste as-is):
```lua
	humanoid.Died:Once(function()
		AnimationCues.Cue(p, "Death")
		-- A dead body is scenery: no collision, no clicks, no shots, no placement block.
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
			end
		end
		if deathCause[p] ~= "void" then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.Anchored = true
			end
		end
		if onDied then
			onDied(p, character)
		end
	end)
```

#2 [LOW]: A repaint during a hit flash leaves the body parts tinted
Location: StarterPlayer.StarterPlayerScripts.Controllers.CharacterSkin:159-164   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/CharacterSkin.luau:159)
Expected: every hit flash ends with the part colours restored.   Actual: rebuild sets entry.PartColors to nil without restoring them, so restoreTint has nothing to put back. Part.Color stays Anim.HitTint on that client, and the server never resends a colour it did not change.
Impact: a rig that repaints inside the 0.25 s window (a first paint, a part that replicates late, a Look* change) keeps a red fallback colour on that client. The colour shows once the rig is far enough to lose its Textures. Rare and cosmetic.
Fix: luau-scripter — restore the colours before repainting. paint() runs after the restore, so statue gilding still wins.
Current code:
```lua
local function rebuild(entry: Tracked)
	entry.Painted = paint(entry.Model)
	entry.Built = true
	entry.Parts = presentParts(entry.Model)
	entry.PartColors = nil
end
```
Replacement code (complete function, paste as-is):
```lua
local function rebuild(entry: Tracked)
	-- A repaint during a hit flash still gives the body parts their colours back.
	if entry.PartColors then
		for part, color in entry.PartColors do
			part.Color = color
		end
		entry.PartColors = nil
	end
	entry.Painted = paint(entry.Model)
	entry.Built = true
	entry.Parts = presentParts(entry.Model)
end
```

#3 [LOW]: A player already present at boot can still load their avatar onto the rig
Location: ServerScriptService.Server.Services.CharacterService:193-202   (mirror: ServerScriptService/Server/Services/CharacterService.luau:193)
Expected: appearance loading is off for everyone.   Actual: the saved StarterPlayer.LoadCharacterAppearance is true (read in Edit). InstallStarterCharacter sets it false at run time, but Player.CanLoadCharacterAppearance takes its default from StarterPlayer, so a player who joined before Init would keep true. stripAvatar then covers only the first Rig.StripSeconds (2 s).
Impact: on a slow avatar load, hats or clothes could land on the blocky rig for that one player, until the next spawn. Only possible if a player is present before Main reaches CharacterService.Init. Not reproduced; a static reading of the engine's default.
Fix: luau-scripter — set the property per player, in both existing connections.
Current code:
```lua
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)
	end)
	for _, player in Players:GetPlayers() do
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)
	end
```
Replacement code (complete block, paste as-is):
```lua
	Players.PlayerAdded:Connect(function(player)
		player.CanLoadCharacterAppearance = false
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)
	end)
	for _, player in Players:GetPlayers() do
		-- Already here: they took the StarterPlayer default before Install changed it.
		player.CanLoadCharacterAppearance = false
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)
	end
```

#4 [LOW]: The PixelSnapped guard is copied onto clones, so a cloned label is never snapped
Location: StarterPlayer.StarterPlayerScripts.Controllers.UI:71-75   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/UI.luau:71)
Expected: SnapPixelTree handles "cards cloned in later", as its comment says.   Actual: Templates sit under HubPanels, so SnapPixelTree marks their fixed-size pixel labels at Init. Clone copies the attribute but not the connections, so each clone returns early and is never snapped.
Impact: none today. Read in Edit: every pixel label in Templates.ItemCard and Templates.IndexCell is TextScaled, so all of them skip this code. The first template with a fixed-size pixel label would silently not snap.
Fix: luau-scripter — track snapped labels in a table local to the module. Nothing else reads the attribute (grep of StarterPlayer and VoxelTest).
Current code:
```lua
function UI.SnapPixelText(label: TextLabel | TextButton)
	if label.TextScaled or label:GetAttribute("PixelSnapped") == true then
		return
	end
	label:SetAttribute("PixelSnapped", true)
```
Replacement code (complete block, paste as-is; the rest of the function stays):
```lua
-- Not an attribute: Clone copies attributes but not the connections they stand for.
local snapped: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

function UI.SnapPixelText(label: TextLabel | TextButton)
	if label.TextScaled or snapped[label] then
		return
	end
	snapped[label] = true
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:63, not in this diff; no PurchaseFinished handler exists in any game script; receiptTransform is unchanged and now migrates a v2 record to v3 in the same write.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:63
- PolicyService: unchanged; PolicyGate, CrateService and StoreService are not in the diff. Look rows carry Crates = NONE, so CrateService.Pool never returns them and no paid random path changed. The gate itself was not re-read; the scripter's C29 exercised it.
- Free text between players: none; 0 TextBox instances in StarterGui, ReplicatedStorage, ServerStorage and Workspace, and no TextBox in any game script.
- Client-supplied amount/reward/position/outcome: none; Locker_Equip takes a slot and an id the server looks up, and Interact's fire sites keep their payloads.

VERIFIED CORRECT:
- Security:
  - Locker_Equip (CosmeticService:368-410): RateLimiter.Guard first (rate limit, player present, profile loaded, not in a match), then slot in SLOT_SET, IsId, row exists, row.Slot == slot, then owned or row.Free == true.
  - Free = true is set in one place only, lookRow (MetaConfig:1265), so no paid row can pass the Free branch. Free rows have InIndex = false and Crates = NONE.
  - _TestEquip asserts Config.IsStudio (RunService:IsStudio()) and its only caller is MetaHarness. Main requires both harnesses only under Config.IsStudio, and each asserts Studio again. ServerStorage never reaches a client.
- Data (StatsService):
  - A real v2 profile keeps everything: MIGRATIONS[2] only adds missing look slots as ""; normalize keeps unknown keys, Owned, Receipts and Lock handling, and clears an equipped id only when it is neither owned nor Free.
  - v1 -> v2 -> v3 chains cleanly. A bad Equipped becomes {} and normalize restores the default class.
  - A v3 profile on an older server is safe: old migrate skips it, old normalize touches only the 7 old slots and keeps Skin/Hair/Eyes, and it stamps SchemaVersion back to 2. The next v3 load re-runs MIGRATIONS[2], whose == nil guard keeps the values. No data is lost in a mixed-version window.
  - PeekLook is read-only: a live profile, else the cache, else one pcall(GetAsync) on "p_<id>" after a budget check that returns 0 on error. It never writes, never migrates and never touches Lock. A failure returns nil and is not cached. Live servers use VoxelWarsStats_v1 and Studio its own store.
  - Look rows never enter Owned. No DataStore write was added.
- Memory and lifecycle:
  - AnimationCues: lastCue and sequence have weak keys. The character stays alive through the Died closure or bot.Character until Destroy, so the entries last for its life and then go. miningToken clears on Participant.OnRemoving. Cue rate is limited by CueMinGap, and the exempt clips are limited by damage events.
  - AnimationPlayer and CharacterSkin: GetInstanceRemovedSignal untracks and disconnects. Preview clones skip track and use AttachPreview with Destroying:Once. PlaceTimes and LocalPlayed are bounded. Each repaint and strip clears Textures by name first, so none pile up. MetaUI's watchLook connections die with the character.
  - Death anchor: only the old character's root is anchored. Spawn always gets a new character (LoadCharacter, or Bot.LoadCharacter after DestroyCharacter), and the template root is unanchored, so nobody stays anchored after a respawn or a void death, and leaving destroys the body. Every SetNetworkOwner is in a pcall and runs only on a living bot, so a dead anchored root cannot make it throw. deathCause clears at Spawn and on removal.
- Cross-system:
  - Boot: saved CharacterAutoLoads is false and no StarterCharacter is saved. CharacterService.Init installs the rig and connects CharacterAdded before LobbyService.Init and BotService can spawn anyone.
  - HipHeight and feet: no hard-coded feet or root height remains in server or client code (grep). BotNav.FeetCell and TNTRun use CharacterRig.FeetY, and TNTRun keeps its match:IsAlive guard. Melee reach is root to root; LOS and shots use real Head and root positions.
  - Hitbox: a direct child of the character, so ancestor resolution works; static rigs clear CanQuery; placement ignores it.
  - Attributes: no server code reads AnimCue, AnimMining, AnimIdle, Statue or Look* back for a decision. Every clip's Mask names joints in Anim.Joints, and every clip has Length > 0, so the `%=` in advance cannot produce NaN.
  - Held items: heldModel returns nil with no folder, no template or a non-part template, so the box fallback ships. heldBlock falls back to the box, and every Blocks row has Color and Material by type.
  - Leaderboard: placeStatue survives a nil look (default look) and old statues are destroyed. A look read that fails keeps the default until #1 changes, as documented.
  - Client safety: Motor6D.Transform runs in PreSimulation. `step` never yields and never changes `rigs`, and property writes on destroyed instances do not throw. Transform, Textures, tints and LookAt stay on this client; nothing is fired. Interact fires its remote before its local signal, so an animation fault cannot lose an action.
  - Balance: removed lines in Config, MetaConfig, Items and Blocks touch no price, damage or reward. Items only gains Model.
- Conventions: --!strict on the 4 new scripts read in full; task.* only; Instance.new then Parent; tunables in Config.Anim, Character.Rig, Meta.Character and Inventory. Local constants such as PART_COUNT mirror fixed geometry. Selene and StyLua clean per the gate.
- Not confirmed:
  - #1 is a static read. A playtest shows it: in Murder Mystery, kill one bot, then fire at a second bot directly behind the body within 3 s. Today that returns "miss" and starts the 3 s Cooldown; after the fix it should hit. Re-run C04, C05 and C42 after the fix.
  - A real stored v2 profile through MIGRATIONS[2] (C21 is synthetic; the trace above is static).
  - PeekLook's real GetAsync path (statues had userId 0 in tests).
  - Held meshes and GripOffset, until Aiden's import.
  - Streaming is on: partly streamed static rigs repaint every 0.25 s until all 6 parts arrive. This self-heals on paper; watch it in a walk through the hub.
  - Phone frame cost, and the scripter's open #3: C01-C43 have not run in one session.

WAITING ON AIDEN:
- None (no new entry; the scripter report's studio_ui and live_publish entries stand)

FIX ORDER: #1, then #2, #3 and #4 in any order. Before the next publish is treated as a baseline, the Game Master should record a schema snapshot so S2/S3 can compare.

VERDICT: NEEDS FIXES
