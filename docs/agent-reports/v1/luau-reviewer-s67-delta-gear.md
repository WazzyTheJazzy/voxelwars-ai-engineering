=== REVIEW REPORT ===
Cycle: voxelwars polish round, Slices 6-7, delta review after the review fix round and the REVISION 2 wiring (lens GEAR)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: not given in the task. The workflow forbids report files, so this text is returned only as structured output.
Architecture: T-Interactive/games/voxelwars/architecture-gear.md (REVISION 2: sections 4-7 and 10, Script Modifications R2, Config, Existing System Interactions, Build Order, Risk Areas, Walkthrough), with architecture-arenas.md out of lens
Task: GEAR delta of eea6f622..2dd3c0b6: ClassGear.Validate (SheetIds final, CardClips always), the MetaConfig ClassGear rows and types, IconRects ATLAS_V5, AnimationDataCard (new), the AnimationPlayer merge, the MetaUI cardClip line, and the C125 and c114Gear readings in GearHarness and CutsceneProbe
Scope: MEDIUM (a new module plus a module-scope change in a core client module): 2 sources read in full (ClassGear, 471 lines; AnimationDataCard, 404 lines, parsed whole by script and compared with AnimationData.Class_Knight). The changed hunks of 7 more were read with their functions: AnimationPlayer (the diff with 80 lines of context, plus 359-400, 1285-1420, 1470-1500 and 1515-1583), MetaConfig (30-62, 2712-2804 to its last line, all diff hunks), IconRects (1-70, 170-199, diff), MetaUI (1-60, 560-610, 1860-1872), Icon3D (118-215, 370-440, 595-640), CutsceneProbe (every diff hunk, 1725-1745), GearHarness (every diff hunk, 1360-1416). Also ClientMain 1-140 and HubLighting 385-420. I checked 20 integration points. Out of scope: ArenaDecor, MatchService, ArenaHarness, BotHarness and the WallSkin/world files, which the arenas lens covers.
Completeness: GAP, by the lens. AnimationPlayer (1583 lines), MetaConfig (2804), MetaUI (1926), Icon3D (798), CutsceneProbe (2071) and GearHarness (1471) were read as their diff hunks plus the functions those hunks call or are called by. `git diff eea6f622 2dd3c0b6` shows no other hunk in them. Before the session changed state, a read-only Edit chunk proved that the Studio Sources equal the mirror manifest (bytes, lines and djb2) for all 10 in-scope scripts: AnimationDataCard 10872/2277362437, ClassGear 14362/1642392329, IconRects 6463/3377838662, MetaConfig 96547/3525702584, GearHarness 49098/2857911236, ClientMain 5692/2911753171, AnimationPlayer 50905/1025838799, CutsceneProbe 67056/1385871515, Icon3D 22514/362347850, MetaUI 62320/2586895655. So the mirror line numbers below are Source line numbers.
Play session: running per get_studio_state (Play; Client and Server; Client focused). I did not start it. My first get_studio_state read Edit. A later read showed Play, after which Edit was unavailable, so I made no further Studio calls. The kid-safety counts below come from the mirror, which equals Studio for every in-scope script.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (127 scripts; remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 at version 3, selene 0, stylua 0; reports/v1/gate-s67-r2.json)
- Bug #21 (remote-audit misses Net.Get("X").OnServerEvent): I audited by hand. `git diff eea6f622 2dd3c0b6` over the whole mirror adds or removes no OnServerEvent, OnServerInvoke, FireServer, InvokeServer, Net.Get, ProcessReceipt, PurchaseFinished, TextBox, SetAsync, UpdateAsync, loadstring or PolicyService line. No remote handler is in this delta.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 2)

#1 [MEDIUM]: The card-clip merge waits for game.Loaded on ClientMain's require path, so with Polish on the whole client boot waits for the join snapshot
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer:222-269   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau:227)
Expected: architecture-gear R2, Script Modifications row CTL/AnimationPlayer and Risk Areas "A merge in AnimationPlayer, a core client module": a Polish-only merge that delays nothing. Scripter ISSUES #2 says "HubLighting.Init already waits for game.Loaded during boot, so this adds no real delay".
Actual: the module body yields at `game.Loaded:Wait()` (:227-229). ClientMain requires MetaUI at :23, MetaUI requires AnimationPlayer at :43, and Hotbar, Interact, Hud and Meta require neither. So with Polish on, ClientMain stops at line 23 until the game has loaded. Everything after that waits with it:
- the AnimationPlayer require at :28;
- the CoreGui Backpack/Health disable at :38;
- Hotbar.Init, Interact.Init, CharacterSkin.Init and AnimationPlayer.Init at :51-54;
- every Polish controller at :55-85;
- MenuMouse, MatchCamera, Hud.Init, Meta.Init and MetaUI.Init.
HubLighting's own wait (HubLighting:400) runs inside `task.spawn` (ClientMain:72) and blocks only HubLighting, so the scripter's argument does not hold.
Answers to the brief:
- It cannot hang. Loaded always fires on a client, and IsLoaded is true in Edit (read true) and on a server. A deleted module is never waited for.
- Respawn is unaffected. ClientMain runs once and the module result is cached.
- On join it delays what a player sees.
Impact: live v53 is unaffected (POLISH_ENABLED = IS_STUDIO, and the block is skipped). With Polish on, which means every Studio session today and every player once Polish ships, the boot chain no longer runs while the game loads. It starts only after the join snapshot completes. For its length the player sees no hotbar, HUD or menus, can see Roblox's own Backpack and Health bars, and sees an unskinned, unanimated rig. The behaviour also departs from the architecture's bare FindFirstChild.
Fix: luau-scripter — replace lines 222-269 with the block below. It merges at once when the module is present. Only when the module has not replicated yet and the game is not loaded does it merge on its own thread after Loaded. The preparation, the duplicate refusal and the warns stay exactly as they are. Polish off still skips everything (the condition short-circuits on Theme.Polish.Enabled). Proof on a scratch copy of the mirror file: StyLua 2.5.2 --check is clean and Selene shows 0 errors and 0 warnings with the game's configs.
Current code:
```lua
-- Gear REVISION 2: Shared.AnimationDataCard's card pose clips, Polish only. Each gets the loop's preparation
-- above, unless its name is a clip already: then one warn, and it is skipped.
if Theme.Polish.Enabled then
	-- The module is in the join snapshot, so once the game has loaded FindFirstChild cannot miss it (and a
	-- deleted module never hangs this, as WaitForChild would).
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	local cardModule = Shared:FindFirstChild("AnimationDataCard")
	local loaded = false
	local cardData: any = nil
	if cardModule and cardModule:IsA("ModuleScript") then
		loaded, cardData = pcall(require, cardModule)
	end
	if loaded and type(cardData) == "table" and type(cardData.Clips) == "table" then
		for name, raw in cardData.Clips do
			if CLIPS[name] or (AnimationData :: any).Clips[name] then
				warn(
					"[AnimationPlayer] card clip "
						.. tostring(name)
						.. " is already a clip, skipped"
				)
				continue
			end
			local tracks: { [string]: Track } = {}
			for joint, track in raw.Tracks do
				local frames: { CFrame } = table.create(#track.T)
				for i, q in track.Q do
					local p = if track.P then track.P[i] else nil
					frames[i] = CFrame.new(
						if p then p[1] else 0,
						if p then p[2] else 0,
						if p then p[3] else 0,
						q[2],
						q[3],
						q[4],
						q[1]
					)
				end
				tracks[joint] = { T = track.T, F = frames }
			end
			CLIPS[name] =
				{ Length = raw.Length, Loop = raw.Loop, Events = raw.Events, Tracks = tracks }
		end
	elseif cardModule then
		warn("[AnimationPlayer] card clips not loaded: " .. tostring(cardData))
	end
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- Gear REVISION 2: Shared.AnimationDataCard's card pose clips, Polish only. Each gets the loop's preparation
-- above, unless its name is a clip already: then one warn, and it is skipped. False only while the module is
-- not here yet.
local function mergeCardClips(): boolean
	local cardModule = Shared:FindFirstChild("AnimationDataCard")
	if not cardModule then
		return false
	end
	local loaded = false
	local cardData: any = nil
	if cardModule:IsA("ModuleScript") then
		loaded, cardData = pcall(require, cardModule)
	end
	if loaded and type(cardData) == "table" and type(cardData.Clips) == "table" then
		for name, raw in cardData.Clips do
			if CLIPS[name] or (AnimationData :: any).Clips[name] then
				warn(
					"[AnimationPlayer] card clip "
						.. tostring(name)
						.. " is already a clip, skipped"
				)
				continue
			end
			local tracks: { [string]: Track } = {}
			for joint, track in raw.Tracks do
				local frames: { CFrame } = table.create(#track.T)
				for i, q in track.Q do
					local p = if track.P then track.P[i] else nil
					frames[i] = CFrame.new(
						if p then p[1] else 0,
						if p then p[2] else 0,
						if p then p[3] else 0,
						q[2],
						q[3],
						q[4],
						q[1]
					)
				end
				tracks[joint] = { T = track.T, F = frames }
			end
			CLIPS[name] =
				{ Length = raw.Length, Loop = raw.Loop, Events = raw.Events, Tracks = tracks }
		end
	else
		warn("[AnimationPlayer] card clips not loaded: " .. tostring(cardData))
	end
	return true
end

-- ClientMain requires this module on its boot path (MetaUI, at ClientMain:23), so nothing here may wait.
-- A module the join snapshot has not delivered yet is merged once the game has loaded, on its own thread; a
-- deleted one (the rollback) is simply absent, and nothing waits for it.
if Theme.Polish.Enabled and not mergeCardClips() and not game:IsLoaded() then
	task.spawn(function()
		game.Loaded:Wait()
		mergeCardClips()
	end)
end
```
After the fix, rerun the scripter's P1-P4 probes (the real module, a duplicate name, a broken module, Polish off), plus one more: a clone with the module parented only after require, which must merge after Loaded and must not block the require.

#2 [LOW]: c114Gear passes the Knight-card reading vacuously when the client evidence is missing or the card never mounted
Location: game.ServerStorage.VoxelTest.GearHarness:1405-1414 and the header at :38-39   (mirror: src-mirror/ServerStorage/VoxelTest/GearHarness.luau:1405)
Expected: architecture-gear R2 section 10 says c114Gear adds "with Polish off, the Knight card's clip is Class_Knight", a reading that must be present to pass (the house rule cardsMark already follows: "no client evidence" fails).   Actual: the check runs only when `evidence.C114Gear` is a table and `knightMounted == true`. A run that skips the client step, or whose card did not mount within 4 s, passes with knightCard=nil (scripter ISSUES #4 names the first case).
Impact: none for players (Studio-only harness). A C114 run could report pass without having seen the Knight card.
Fix: luau-scripter — require the evidence, and with Theme.Voxel3D on (3D cards) require the mount. Proof on a scratch copy: StyLua clean, Selene 0/0.
Current code:
```lua
	-- REVISION 2: with CutsceneProbe's C114Gear as client evidence, the Knight card plays Class_Knight.
	local client = evidence.C114Gear
	local knightCard = if type(client) == "table" then client.knightCard else nil
	if
		type(client) == "table"
		and client.knightMounted == true
		and knightCard ~= CARD_KEY_PREFIX .. CARD_CLASS
	then
		table.insert(fails, "Knight card clip " .. tostring(knightCard))
	end
```
```lua
	t125End, and with the switch off too c114Gear { start? } (with CutsceneProbe's C114Gear as client evidence,
	it also wants the Knight card on Class_Knight). Nothing is written to the profile except
```
Replacement code (complete function or block, paste as-is):
```lua
	-- REVISION 2: the Knight card plays Class_Knight with the switch off. The reading is CutsceneProbe's C114Gear,
	-- sent as clientEvidence first; with Voxel3D on the card is a 3D rig and must have mounted. No reading passes.
	local client = evidence.C114Gear
	local knightCard = if type(client) == "table" then client.knightCard else nil
	if type(client) ~= "table" then
		table.insert(fails, "no C114Gear client evidence")
	elseif Theme.Voxel3D.Enabled and client.knightMounted ~= true then
		table.insert(fails, "Knight card not mounted")
	elseif client.knightMounted == true and knightCard ~= CARD_KEY_PREFIX .. CARD_CLASS then
		table.insert(fails, "Knight card clip " .. tostring(knightCard))
	end
```
```lua
	t125End, and with the switch off too c114Gear { start? } (send CutsceneProbe's C114Gear as client evidence
	first: it also wants the Knight card on Class_Knight). Nothing is written to the profile except
```

#3 [LOW]: The architecture's BaseClip reading cannot see a card clip (scripter ISSUES #1, confirmed)
Location: T-Interactive/games/voxelwars/architecture-gear.md:396, 397, 544, 561
Expected: a reading the code can produce.   Actual:
- AnimationPlayer.BaseClip returns the Base layer (AnimationPlayer:1290-1297).
- AttachPreview sets AnimIdle = "Idle" on every preview rig (:1301-1305), so Base plays Idle.
- MountRig calls Play with no Layer (Icon3D:633). Config.Anim.ClipRows has no Class_ row (grep on Config.luau), so publicRow makes an Action row over every joint (:1326-1348), and play() sets Action.Clip synchronously (:359-381).
- BaseClip would therefore read Idle on every card, R1 included. The scripter's DebugState action reading (CutsceneProbe cardClip) is the right one, and its baseLayer reading is kept as evidence.
Impact: none for players. A playtester following section 10 or walkthrough step 3 literally would fail correct code.
Fix: architect — reword the four lines. No code change.
Current code:
```lua
  - the Knight rig's `AnimationPlayer.BaseClip(rig)` is "Class_Knight_Card", and every other card's is "Class_<Id>". Control: mount the Knight card with clip nil → "Class_Knight" → fails.
- **c114Gear** adds: with Polish off, the Knight card's BaseClip is "Class_Knight".
- **Step 3 adds:** `C125Cards` also reads the Knight card's BaseClip = "Class_Knight_Card", and every other card's "Class_<Id>".
    - C125 Cards and c114 read BaseClip;
```
Replacement code (complete function or block, paste as-is):
```lua
  - the clip the Knight card rig plays (`AnimationPlayer.DebugState().rigs["Preview_Class_Knight"].action`: MountRig plays it on the Action layer, while Base holds AttachPreview's Idle) is "Class_Knight_Card", and every other card's is "Class_<Id>". Control: mount the Knight card with clip nil → "Class_Knight" → fails.
- **c114Gear** adds: with Polish off, the clip the Knight card plays (the same DebugState action reading) is "Class_Knight".
- **Step 3 adds:** `C125Cards` also reads the clip the Knight card plays (DebugState action) = "Class_Knight_Card", and every other card's "Class_<Id>".
    - C125 Cards and c114 read the clip each card rig plays (DebugState action);
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74 (untouched by the delta). Gear and card clips are not sold, granted, rolled, saved or listed. The PurchaseFinished hits are server-side only (PassService, ReceiptService), and the delta touches neither.
- ProcessReceipt count: 1, at ReceiptService:74 (mirror grep; Studio equals the mirror).
- PolicyService: not applicable. The delta touches no paid random item or trading path.
- Free text between players: none. No script in the mirror references a TextBox, and this delta adds no UI or text.
- Client-supplied amount/reward/position/outcome: none. The delta adds and changes no remote. The client's only new input is its own card's row.Id, looked up in a local config table for a ViewportFrame rig.

VERIFIED CORRECT:
- Security:
  - No remote, handler or purchase path in the delta (the whole-diff grep above).
  - Every new client line is display-only: AnimationPlayer merge, MetaUI cardClip, CutsceneProbe readings.
  - CutsceneProbe loads only under `Config.IsStudio and Theme.Cutscene.Enabled and Theme.Voxel3D.Enabled` (MetaUI:1867).
  - GearHarness asserts VoxelTest, which is Studio-only.
- Validate per R2 section 5:
  - SheetIds rule:
    - Always: SheetIds must be a table of non-empty strings (:352-363), which the default {} passes.
    - With final: SheetIds non-empty (:361), each template's TextureID in SheetIds (templateProblems :279-286, which re-guards the type before table.find), and one sheet per class (:420-427, MeshParts only, so a stand-in gets "is not a mesh" plus "stand-ins left" instead).
  - CardClips rule, always (:364-366, cardClipProblems :300-322):
    - It is not a table → "CardClips".
    - A key that is not a string or not a Classes row → "card clip class <key>".
    - A value that is not a string or not a table in AnimationDataCard.Clips → "card clip <name> missing".
  - Never throws:
    - The require is `pcall(require, module)` after FindFirstChild plus IsA("ModuleScript"), and the result is type-checked before indexing.
    - Every type test short-circuits before an index.
    - META.Classes.Rows is a base row.
    - The only callers are GearHarness rowsMark (:326) and its control (:388), Studio and Polish only.
  - The MetaConfig ids equal art/gear/uploaded-gear.json GearAtlas1 and GearAtlas2, and they plus the AtlasV5 id are in content/assets.json (content-lint 0).
- MetaConfig:
  - The ClassGearConfig type gains `SheetIds: { string }` and `CardClips: { [string]: string }` (:52-53), and the rows match.
  - Meta.ClassGear sits in the `do` block inside `if Theme.Polish.Enabled then` (:1559-2801), so it is nil live.
  - The R2 rows are as section 2 R2: Knight Shield (0, -0.60, -0.375), LeafMantle ShoulderR, ArmBand (0, 0.70, 0).
- IconRects: ATLAS_V5 is used only under `Theme.Polish.Enabled and ATLAS_V5 ~= ""` (:58-61). Live keeps V4 (Voxel3D) or V3. The only AtlasV5 readers are CutsceneProbe (Studio) and GearHarness.
- AnimationDataCard:
  - Its sha1 181e1077… equals art/anim/AnimationDataCard.luau.
  - Its format equals AnimationData's: Length 1.6, Loop true, Events {}, and the same six joint tracks.
  - Every track's T, Q and P counts agree, T rises monotonically from 0 to 1.6, Q has 4 components {w,x,y,z} with norm error ≤ 0.0001, and P has 3.
  - Five tracks are value-identical to Class_Knight. Only Left Shoulder differs.
  - AnimationPlayer's CFrame.new(px,py,pz, q[2],q[3],q[4],q[1]) reads it correctly.
  - It is never required with Polish off: its only requirers are the Polish block of AnimationPlayer and ClassGear.Validate.
- AnimationPlayer merge, apart from #1:
  - It is Polish-only.
  - It refuses a name already in CLIPS or in AnimationData.Clips, which also covers names the ROUND_CLIPS_ON filter skipped.
  - ANIM.Clips and the cue numbers are untouched. AnimationData.Clips is never written, so C56, C60 and C70's counts are unchanged.
  - Types are sound under --!strict: `cardData: any`, `loaded: boolean` from pcall, and Track/Clip shapes as the loop's.
  - Scripter ISSUES #3, judged: the copied preparation is identical to the loop body (:201-219 vs :246-264, compared with indentation stripped). The only difference is StyLua's line break in the final assignment, with the same expressions and order. I accept it with no change.
- MetaUI:
  - renderClass3D passes `cardClip = if META.ClassGear then META.ClassGear.CardClips[row.Id] else nil` (:585), where META = Config.Meta = MetaConfig (Config:703).
  - Only the Knight has a row, so every other card and Polish off pass nil, and MountRig plays `clipName or key`, as before (Icon3D:633). The cache key stays Class_<Id> (:586, Icon3D:614).
- C125 Cards judge (GearHarness :616-702) and the probe:
  - clipFault wants Class_Knight_Card for the Knight and Class_<Id> for the rest, and a missing reading is a fault.
  - The clip control must read Class_Knight AND be refused by clipFault, so a nil reading fails the mark.
  - The control mounts on its own unparented ImageLabel, which takeSlot parents a viewport into (Icon3D:187-195), so rigIn finds the rig. It is then released (RigPreview.Clear plus returnSlot) and destroyed, after the panel's rigs are gone (closed.rigs must be 0), so the DebugState key Preview_Class_Knight cannot collide.
  - Both format strings match their argument counts (8 and 9).
  - The fix-round #4 blocks landed verbatim: rowsMark c114 names, cardsMark `names`, runC125Cards `names` (guarded by `if not GEAR`).
- Not confirmed:
  - Whether game:IsLoaded() is false when ClientMain reaches :23 in a Studio Play session, and how long #1 holds the boot. The playtester can show it by printing os.clock() at the first line of ClientMain and after its line 23 in a play session, before and after the fix.
  - C125 9/9 with final, C126, C124 and the regression set are all NOT RUN (no play session).
  - C114 with the Theme flip is still Aiden's call.

WAITING ON AIDEN:
- None new. Carried unchanged: the C114 Polish-off boot needs the temporary POLISH_ENABLED flip (studio_ui), and the edits in the Team Create place are unsaved; the Game Master saves.

FIX ORDER: #1 (AnimationPlayer) and #2 (GearHarness), in either order, after the play session now running has ended, since writes need the Edit datamodel. Re-read the Studio Source first. #3 is the architect's text and can be done at any time. Then mirror, mirror-gate PASS, and a re-review of the AnimationPlayer block and the c114Gear block only.

VERDICT: NEEDS FIXES