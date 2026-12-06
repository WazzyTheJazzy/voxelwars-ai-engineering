=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, round voxel3d, slice 1 (game root T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-voxel-slice1.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md
Task: Review the slice 1 code: new ChestCutscene, Icon3D, RigPreview, PropClips, CutsceneProbe, PropClipData; edits to Theme, MetaConfig, AnimationData, AnimationPlayer, UIKit, RewardFx, Rewards, MetaUI, Sfx, MetaHarness.
Scope: MEDIUM — 16 scripts read in full (about 7,570 lines), 12 integration points checked; out of scope: the AnimationData and PropClipData bodies (generated, skimmed as asked), the world chunks, how it looks and sounds.
Completeness: every new controller plus Rewards, AnimationPlayer, Sfx, RewardFx, WalletDisplay, CharacterSkin, CharacterRig, CrateService, CharacterService, ClientMain and Main.server read to the last line, counts matched. Partial on purpose: MetaUI lines 60-110, 295-420, 1020-1060, 1165-1557 and its whole diff; Theme diff and 950-970; MetaConfig, UIKit and MetaHarness by diff and the regions cited; AnimationData by numstat and header; PropClipData by events and lengths. All 16 changed Sources in Studio equal the mirror by djb2, and the hashes equal the scripter's final list, so mirror line numbers are Source line numbers.
Play session: none; Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Caveat you gave: remote-audit reports handlers 0 (buglist #21), so the gate proves nothing about handlers. I checked by hand instead: git shows no change under ServerScriptService, CrateService is still 6123 bytes, the new modules contain no FireServer or InvokeServer, and the Rewards and MetaUI diffs add none.

ISSUES: 7 (CRITICAL 0, HIGH 0, MEDIUM 5, LOW 2)

I found no way to break the shipped behaviour on a paid roll, on honesty or on publish safety. The five MEDIUM issues are three checks that prove less than they claim and two real gaps at the edges.

#1 [MEDIUM]: C50 never varies new against duplicate or the item, and cannot see a clock that did not move
Location: StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe:94-126 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/CutsceneProbe.luau:94); ServerStorage.VoxelTest.MetaHarness:2812-2861 (mirror: ServerStorage/VoxelTest/MetaHarness.luau:2812); StarterPlayer.StarterPlayerScripts.Controllers.ChestCutscene:1658-1661
Expected: contract section 3: nothing before LidOpen depends on rarity, item or refund, checked by C50.   Actual: the code is honest by my read, but C50 tests less than that:
- Every sample passes `duplicate = false`, so a pre-lid difference on a duplicate would pass.
- Each rarity uses one item, so a slot-dependent difference would pass.
- It can pass vacuously. If `_Seek` does nothing (`s.Manual` false), the whole run is one synchronous frame at clock 0, every digest matches, and the harness only sees hashes.
- The harness loops over whichever crates the evidence holds, so it does not require both chests.
- The snapshot skips `CutsceneGrade` and `RewardGrade`. Its sound list logs `playSound` only, so a direct `Sfx.Play` would not appear. Rewards makes none before the lid today.
Impact: the honesty rule on a paid random item rests on this check. A later edit could add a duplicate tell or a stalled clock and C50 would still say PASS.
Fix: luau-scripter — replace runC50 and CHECKS.C50 with the blocks below and add the snapshot lines.
Current code (CutsceneProbe, the whole of runC50, starts here):
```lua
local function runC50(api: any): { [string]: any }
	local crates: { [string]: any } = {}
	local mismatch: string? = nil
	for _, crateId in META.Crates.Order do
		local perRarity: { [string]: { string } } = {}
```
Replacement code (CutsceneProbe, paste over the whole of runC50):
```lua
-- Every way a roll can differ before the lid: each rarity new and duplicate, and one item of each slot.
local function c50Cases(): { { Key: string, Rarity: string, Duplicate: boolean, Item: string? } }
	local cases: { { Key: string, Rarity: string, Duplicate: boolean, Item: string? } } = {}
	for _, rarity in META.RarityOrder do
		table.insert(cases, { Key = rarity, Rarity = rarity, Duplicate = false, Item = nil })
		table.insert(
			cases,
			{ Key = rarity .. ":dup", Rarity = rarity, Duplicate = true, Item = nil }
		)
	end
	local slots: { [string]: boolean } = {}
	for _, row in META.Cosmetics.List do
		if not slots[row.Slot] then
			slots[row.Slot] = true
			table.insert(cases, {
				Key = row.Slot .. ":" .. row.Id,
				Rarity = row.Rarity,
				Duplicate = false,
				Item = row.Id,
			})
		end
	end
	return cases
end

local function runC50(api: any): { [string]: any }
	local crates: { [string]: any } = {}
	local mismatch: string? = nil
	local stalled: string? = nil
	local cases = c50Cases()
	for _, crateId in META.Crates.Order do
		local perCase: { [string]: { string } } = {}
		local baseline: { string } = {}
		for _, entry in cases do
			api.SetProbe(true, nil)
			if not api.Preview(crateId, entry.Rarity, entry.Duplicate, entry.Item) then
				api.Close()
				api.SetProbe(false, nil)
				return { stageMissing = true }
			end
			local digests: { string } = {}
			for index, seconds in SAMPLE_TIMES do
				ChestCutscene._Seek(seconds)
				local text = ChestCutscene._Snapshot() .. "\n" .. overlaySignature(api.Moment())
				-- A clock that never moved compares one frozen frame with itself, and that always matches.
				local want = string.format("clock %.3f\n", seconds)
				if not stalled and string.sub(text, 1, #want) ~= want then
					stalled = string.format("%s %s at %.2fs", crateId, entry.Key, seconds)
				end
				digests[index] = digest(text)
				if not baseline[index] then
					baseline[index] = text
				elseif baseline[index] ~= text and not mismatch then
					local where = string.format("%s %s at %.2fs: ", crateId, entry.Key, seconds)
					mismatch = where .. firstDifference(baseline[index], text)
				end
			end
			api.Close()
			perCase[entry.Key] = digests
		end
		crates[crateId] = perCase
	end
	api.SetProbe(false, nil)
	return { times = SAMPLE_TIMES, crates = crates, mismatch = mismatch, stalled = stalled }
end
```
Current code (MetaHarness, the whole of CHECKS.C50, lines 2812-2861, starts here):
```lua
CHECKS.C50 = function()
	local e = clientEvidence.C50
```
Replacement code (MetaHarness, paste over the whole of CHECKS.C50):
```lua
CHECKS.C50 = function()
	local e = clientEvidence.C50
	if not e then
		return noEvidence("C50")
	end
	if e.stageMissing then
		return result(false, "the stage or chest is missing, so the cutscene did not start")
	end
	local cutscene = Theme.Cutscene
	local fails: { string } = {}
	if Theme.Reveal.Times.End ~= cutscene.Times.End then
		table.insert(fails, "Reveal.Times.End does not follow Cutscene.Times.End")
	end
	if Theme.Reveal.Times.End2D >= cutscene.Times.End then
		table.insert(fails, "the 2D end is not its own shorter row")
	end
	if e.stalled then
		table.insert(fails, "the clock did not reach a sample: " .. tostring(e.stalled))
	end
	for _, seconds in e.times do
		if seconds >= cutscene.Times.LidOpen then
			table.insert(fails, "a sample at or after the lid: " .. seconds)
		end
	end
	local samples = 0
	for _, crateId in META.Crates.Order do
		local perCase = e.crates[crateId] or {}
		local firstRow = perCase[META.RarityOrder[1]] or {}
		for _, rarity in META.RarityOrder do
			if not perCase[rarity] or not perCase[rarity .. ":dup"] then
				table.insert(fails, crateId .. " " .. rarity .. " has no new and duplicate samples")
			end
		end
		for caseKey, digests in perCase do
			if #digests ~= #e.times then
				table.insert(fails, crateId .. " " .. caseKey .. " has no samples")
			else
				for index, value in digests do
					samples += 1
					if value ~= firstRow[index] then
						table.insert(
							fails,
							string.format("%s %s at %.2fs", crateId, caseKey, e.times[index])
						)
					end
				end
			end
		end
	end
	return result(
		#fails == 0 and samples > 0,
		"samples=%d times=%d failed=[%s] first difference: %s",
		samples,
		#e.times,
		table.concat(fails, "; "),
		tostring(e.mismatch)
	)
end
```
Current code (ChestCutscene._Snapshot):
```lua
	local bloom = s.Camera:FindFirstChild("RewardBloom")
	if bloom and bloom:IsA("BloomEffect") then
		table.insert(out, "bloom " .. tostring(bloom.Enabled) .. " " .. number3(bloom.Intensity))
	end
```
Replacement code (ChestCutscene._Snapshot):
```lua
	local bloom = s.Camera:FindFirstChild("RewardBloom")
	if bloom and bloom:IsA("BloomEffect") then
		table.insert(out, "bloom " .. tostring(bloom.Enabled) .. " " .. number3(bloom.Intensity))
	end
	local pulseGrade = s.Camera:FindFirstChild("RewardGrade")
	if pulseGrade and pulseGrade:IsA("ColorCorrectionEffect") then
		table.insert(
			out,
			"pulsegrade " .. tostring(pulseGrade.Enabled) .. " " .. number3(pulseGrade.Brightness)
		)
	end
	local grade = s.Grade
	if grade then
		table.insert(
			out,
			"grade "
				.. tostring(grade.TintColor)
				.. " "
				.. number3(grade.Brightness)
				.. " "
				.. number3(grade.Saturation)
		)
	end
```

#2 [MEDIUM]: C51 reads a flag for the freeze and never reads the wallet
Location: StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe:138-167 and 185-193 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/CutsceneProbe.luau:138)
Expected: contract section 3, Exits: every exit gives the controls back. Your brief: no path leaves the wallet held or a root anchored.   Actual: `restoreState` records `Frozen = debug.ControlsFrozen`, a module flag. It does not read the root's Anchored, the wallet or the overlay. The scripter's own bug 1 was this flag reading true while W moved the character. The scripter also noted the wallet was not read in that test.
Impact: a thaw that stopped working, or a Release dropped from a new exit, would still pass C51. By my read every path is right today; the check would not notice a regression. Nice, Wear and Timeout also run the same function, so they count three towards `ran >= 8`. The real clicks in the addendum cover those, but only by hand.
Fix: luau-scripter — replace restoreState and tookOver with these and add the require. CHECKS.C51 needs no change, because `difference` compares every key.
Current code (the start of each function):
```lua
local function restoreState(): { [string]: any }
	local camera = workspace.CurrentCamera
```
```lua
local function tookOver(): boolean
	local state = restoreState()
```
Replacement code (add beside the other requires near line 33, then paste over both functions):
```lua
local WalletDisplay = require(script.Parent:WaitForChild("WalletDisplay"))
```
```lua
local function restoreState(): { [string]: any }
	local camera = workspace.CurrentCamera
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local hud = playerGui and playerGui:FindFirstChild("HubHud")
	local panels = playerGui and playerGui:FindFirstChild("HubPanels")
	local crates = panels and panels:FindFirstChild("CratesPanel")
	local moments = playerGui and playerGui:FindFirstChild("Moments")
	local reveal = moments and moments:FindFirstChild("CrateReveal")
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local debug = ChestCutscene.Debug()
	local cameraChildren: { string } = {}
	for _, child in camera:GetChildren() do
		if child.Name ~= "RewardBloom" and child.Name ~= "RewardGrade" then
			table.insert(cameraChildren, child.Name)
		end
	end
	table.sort(cameraChildren)
	return {
		CameraType = camera.CameraType.Name,
		Subject = if camera.CameraSubject then camera.CameraSubject:GetFullName() else "none",
		Fov = string.format("%.2f", camera.FieldOfView),
		CameraChildren = table.concat(cameraChildren, ","),
		Hud = hud ~= nil and hud:IsA("ScreenGui") and hud.Enabled,
		Panels = panels ~= nil and panels:IsA("ScreenGui") and panels.Enabled,
		CratesVisible = crates ~= nil and crates:IsA("GuiObject") and crates.Visible,
		Touch = GuiService.TouchControlsEnabled,
		Frozen = debug.ControlsFrozen,
		RootAnchored = root ~= nil and root:IsA("BasePart") and root.Anchored,
		WalletHeld = WalletDisplay.IsHeld(),
		RevealShown = reveal ~= nil and reveal:IsA("GuiObject") and reveal.Visible,
		Playing = debug.Playing,
		StageParented = debug.StageParented,
		Wipe = playerGui ~= nil and playerGui:FindFirstChild("ChestWipe") ~= nil,
		PreviewRigs = previewRigCount(),
	}
end
```
```lua
local function tookOver(): boolean
	local state = restoreState()
	return state.Playing
		and state.Frozen
		and state.RootAnchored
		and state.CameraType == Enum.CameraType.Scriptable.Name
		and state.StageParented
		and state.Hud == false
		and state.Panels == false
end
```

#3 [MEDIUM]: C53 passes when nothing mounts, stops before a turn, and reads Icon3D's own flag
Location: StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe:41 and 363-392 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/CutsceneProbe.luau:363); ServerStorage.VoxelTest.MetaHarness:2901-2936; StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer:762-775
Expected: the budget is enforced while a panel is open.   Actual: the code does enforce it (retake caps `Animating`, and paused rigs skip updateRig). C53 does not prove that:
- A panel that mounts no icons gives peakAnimating 0 and passes for Upgrades and Chests.
- It samples 20 frames, about a third of a second, and `TurnSeconds` is 2.5, so no turn change is ever measured.
- `animating` is Icon3D's own flag, not whether AnimationPlayer is really moving the rig.
Impact: the check that guards phone cost would stay green with the icons gone, or with a rig left unpaused after a turn.
Fix: luau-scripter — expose `paused` in DebugState, sample past two turns, and require that something mounted.
Current code (AnimationPlayer.DebugState):
```lua
			death = rig.Layers.Death.Clip,
		}
```
Replacement code (AnimationPlayer.DebugState):
```lua
			death = rig.Layers.Death.Clip,
			paused = rig.Paused,
		}
```
Current code (CutsceneProbe:41):
```lua
local BUDGET_FRAMES = 20
```
Replacement code (CutsceneProbe:41):
```lua
local BUDGET_SECONDS = Theme.Voxel3D.TurnSeconds * 2 + 0.5 -- past two changes of turn
```
Current code (CutsceneProbe, the whole of runC53, starts here):
```lua
local function runC53(tools: Deps): { [string]: any }
	local limit = if RewardFx.IsLowEnd()
```
Replacement code (CutsceneProbe, paste over the whole of runC53):
```lua
-- Preview rigs AnimationPlayer is really updating, not what Icon3D believes it asked for.
local function movingRigCount(): number
	local count = 0
	for name, row in AnimationPlayer.DebugState().rigs do
		if string.sub(name, 1, 8) == "Preview_" and not row.paused then
			count += 1
		end
	end
	return count
end

local function runC53(tools: Deps): { [string]: any }
	local limit = if RewardFx.IsLowEnd()
		then Theme.Voxel3D.LowEndMaxAnimating
		else Theme.Voxel3D.MaxAnimating
	local panels: { [string]: any } = {}
	for _, name in PANEL_NAMES do
		tools.Open(name)
		local peakLive, peakAnimating, peakRigsMoving = 0, 0, 0
		local started = os.clock()
		repeat
			task.wait()
			local counts = Icon3D.Debug()
			peakLive = math.max(peakLive, counts.live)
			peakAnimating = math.max(peakAnimating, counts.animating)
			peakRigsMoving = math.max(peakRigsMoving, movingRigCount())
		until os.clock() - started >= BUDGET_SECONDS
		local rigsOpen = previewRigCount()
		tools.Close()
		task.wait()
		local closed = Icon3D.Debug()
		panels[name] = {
			peakLive = peakLive,
			peakAnimating = peakAnimating,
			peakRigsMoving = peakRigsMoving,
			rigsOpen = rigsOpen,
			liveAfter = closed.live,
			animatingAfter = closed.animating,
			rigsAfter = previewRigCount(),
			pooled = closed.pooled,
		}
	end
	return { limit = limit, panels = panels }
end
```
Current code (MetaHarness, the whole of CHECKS.C53, lines 2901-2936, starts here):
```lua
CHECKS.C53 = function()
	local e = clientEvidence.C53
```
Replacement code (MetaHarness, paste over the whole of CHECKS.C53):
```lua
CHECKS.C53 = function()
	local e = clientEvidence.C53
	if not e then
		return noEvidence("C53")
	end
	local fails: { string } = {}
	local lines: { string } = {}
	local ran = 0
	for name, row in e.panels do
		ran += 1
		table.insert(
			lines,
			string.format(
				"%s live %d moving %d rigs %d",
				name,
				row.peakLive,
				row.peakAnimating,
				row.peakRigsMoving
			)
		)
		if row.peakAnimating > e.limit or row.peakRigsMoving > e.limit then
			table.insert(fails, name .. " over budget")
		end
		if row.liveAfter ~= 0 or row.animatingAfter ~= 0 or row.rigsAfter ~= 0 then
			table.insert(fails, name .. " left icons or rigs behind")
		end
	end
	if
		(e.panels.ClassesPanel or {}).rigsOpen == 0
		or (e.panels.LockerPanel or {}).rigsOpen == 0
	then
		table.insert(fails, "no rig showed on Classes or the Locker")
	end
	-- A panel that mounted nothing is in budget and broken, and a budget nothing pressed proves nothing.
	for _, name in { "UpgradesPanel", "CratesPanel", "ClassesPanel" } do
		local row = e.panels[name]
		if not row or row.peakLive == 0 or row.peakAnimating == 0 then
			table.insert(fails, name .. " mounted nothing")
		end
	end
	local classes = e.panels.ClassesPanel
	if classes and classes.peakLive <= e.limit then
		table.insert(fails, "Classes never had more icons than the budget")
	end
	table.sort(lines)
	return result(
		#fails == 0 and ran >= 4,
		"limit=%d %s failed=[%s]",
		e.limit,
		table.concat(lines, ", "),
		table.concat(fails, "; ")
	)
end
```

#4 [MEDIUM]: the real item's mesh is never preloaded, so the payoff can arrive late
Location: StarterPlayer.StarterPlayerScripts.Controllers.ChestCutscene:1500-1515 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/ChestCutscene.luau:1500)
Expected: the real item shows as it rises at ItemRise.   Actual: Preload loads the Vault and the chests only. The item is cloned from Assets.Models at LidOpen, 0.4 s before it rises. The scripter's bug 8 showed a mesh first shown mid-shot arriving late, and the comment at line 1516 says the same. That was seen on a PC; a phone on a slow link has further to go.
Impact: on a first roll, the item may be invisible or pop in after it lands. The name and rarity text still show, so the result is never lost, but this is the moment the player paid for.
Verification: I could not confirm this from a read. In a fresh session with a throttled link or on a phone, roll a hat and a cape first and watch ItemRise.
Fix: luau-scripter — add every item the crates can give to the preload list. The list is made at Init in Config's order, before any roll, so it tells nothing about a result. The rest of Preload stays as it is.
Current code:
```lua
	local models = assetsChild("Models")
	for _, crateId in Config.Meta.Crates.Order do
		local chest = models and models:FindFirstChild("Chest_" .. crateId)
		if chest then
			table.insert(list, chest)
		end
	end
	if #list > 0 then
		pcall(ContentProvider.PreloadAsync, ContentProvider, list)
	end
```
Replacement code:
```lua
	local models = assetsChild("Models")
	for _, crateId in Config.Meta.Crates.Order do
		local chest = models and models:FindFirstChild("Chest_" .. crateId)
		if chest then
			table.insert(list, chest)
		end
	end
	-- Every item that can rise, in Config's order, once a session: the real item must not arrive late,
	-- and a list made before any roll says nothing about one.
	for _, row in Config.Meta.Cosmetics.List do
		local template = itemTemplate(row)
		if template then
			table.insert(list, template)
		end
	end
	if #list > 0 then
		pcall(ContentProvider.PreloadAsync, ContentProvider, list)
	end
```

#5 [MEDIUM]: a player with no pointer cannot skip or leave the cutscene
Location: StarterPlayer.StarterPlayerScripts.Controllers.Rewards:842-849 and 1627 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau:842)
Expected: no player is left stuck.   Actual: `onTap` takes only MouseButton1 and Touch, and NICE and WEAR are plain buttons. No script sets a selected GUI object, and nothing handles ButtonA. MetaUI does handle ButtonB for panels, so a gamepad is a path this game supports. The 2D overlay left that player free to walk. The cutscene now anchors them and takes the camera, so they wait for the 30 s timer unless they find Roblox's UI navigation.
Impact: up to 30 s frozen on a gamepad after every roll. It always ends, so nothing is stuck for good, and the result does show.
Fix: luau-scripter — add a key path that runs only while a cutscene plays, so the 2D path stays today's.
Current code (line 39, then lines 1627-1628):
```lua
local TweenService = game:GetService("TweenService")
```
```lua
	Meta.Result:Connect(onResult)
	player:GetAttributeChangedSignal("Mode"):Connect(onModeChanged)
```
Replacement code (line 39; then the new function, directly after onTap; then Init):
```lua
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
```
```lua
-- The cutscene freezes the character and takes the camera, so a player with no pointer needs a way
-- out: the first press skips, the next closes. Only while a cutscene runs.
local function onCutsceneKey(input: InputObject, processed: boolean)
	local r = current
	if processed or not r or not r.Cutscene then
		return
	end
	local key = input.KeyCode
	if
		key ~= Enum.KeyCode.ButtonA
		and key ~= Enum.KeyCode.ButtonB
		and key ~= Enum.KeyCode.Return
	then
		return
	end
	if r.Ended then
		closeReveal()
	elseif os.clock() - r.StartedAt >= TIMES.SkipFrom then
		enterEnd(r, true, false)
	end
end
```
```lua
	Meta.Result:Connect(onResult)
	player:GetAttributeChangedSignal("Mode"):Connect(onModeChanged)
	if ChestCutscene then
		UserInputService.InputBegan:Connect(onCutsceneKey)
	end
```

#6 [LOW]: AnimationPlayer builds the new clips' frames on every live client with both switches off
Location: StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer:121-141 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau:121)
Expected: contract: with a switch off, the path is exactly today's.   Actual: behaviour is the same, because a clip with no row can never play. The load loop still builds CFrame arrays for every Cut_ and Class_ clip, which a live client can never use. The scripter measured about 0.6 MB of heap and 18 ms on a PC for AnimationData as a whole.
Impact: a small join cost on phones, for nothing, until sign-off. Safe to publish without this.
Fix: luau-scripter — skip the frames for row-less clips while both switches are off. The rest of the loop is unchanged.
Current code:
```lua
for name, raw in (AnimationData :: any).Clips do
	local tracks: { [string]: Track } = {}
```
Replacement code (the start of the loop):
```lua
local ROUND_CLIPS_ON = Theme.Cutscene.Enabled or Theme.Voxel3D.Enabled
for name, raw in (AnimationData :: any).Clips do
	if not ROUND_CLIPS_ON and not ROWS[name] then
		continue -- nothing on the switched-off path can play a clip Config has no row for
	end
	local tracks: { [string]: Track } = {}
```

#7 [LOW]: AnimationPlayer.EventsOf has no caller
Location: StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer:756-760 and the header line 25
Expected: no dead API.   Actual: nothing calls it, and the contract does not name it. PropClips.Play is also uncalled, but the contract names it, so it stays.
Impact: none at run time.
Fix: luau-scripter — delete the function and take `EventsOf(clip)` out of line 25, on the next touch of this file.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74; no client grant added. The cutscene moves no currency and sends nothing.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74. `PurchaseFinished` appears only in comments and in the server's PassService handler, not on a client.
- PolicyService: gated at CrateService:125 before the roll, fails closed through PolicyGate; unchanged this round. Odds render unchanged; the 3D chest only replaces the icon on the card.
- Free text between players: none; no TextBox exists in the place.
- Client-supplied amount/reward/position/outcome: none added; no remote or handler changed. WEAR still sends `Slot, Id` to Locker_Equip as it did before this round.

VERIFIED CORRECT:
- Security: no remote, handler or server script changed. The five new client modules contain no FireServer or InvokeServer. Studio-only entry points all assert or are guarded: Rewards._TestApi, ChestCutscene._PauseRig, _Seek, _TestAbort, _Snapshot, CutsceneProbe.Init, and Manual and ThrowAt (ChestCutscene:911, 1341).
- Data: no DataStore, schema, wallet or ledger code touched. SCHEMA_VERSION not in play.
- Item 1, a paid roll always shows. I walked every exit by reading:
  - Stop is reached from closeReveal (NICE, WEAR, the 30 s timer, Mode), startReveal (new Roll), abort (Died, CharacterRemoving, CharacterAdded), fail (any throw in advance, under pcall in turn and SkipToEnd) and Start (a throw in begin, which also destroys `pending` and falls back to 2D).
  - Start calls Stop first, so no scene can outlive its reveal. Every Stop step runs under `safely`, so one failure cannot skip the rest.
  - Nothing inside begin or a cue yields (RigPreview.Clone, CharacterSkin.Apply, AttachPreview, UIKit.SetIcon, buildItem, FlyToWallet's work is in task.delay). So Start always returns and the 30 s timer always gets set.
  - Wallet: every path ends in enterEnd's or closeReveal's Release. A replaced reveal keeps the hold for the next one, which has its own Release.
  - A roll closed early goes to missedRolls and shows as a Medium moment, in the hub or after the match.
  - cutsceneFailed restores Glow and Crate, and applySkippedFrame sets Dim, so the 2D end frame is whole.
  - Touch comes back from MetaUI's own state after Stop, right in either listener order at a match start. openPanelNamed and the Q key are blocked while hidden, so nothing can open under the cutscene.
- Item 2, honesty.
  - `s.Result` is first read in the lidOpen cue; every other read (ChestCutscene:808, 851, 853, 866, 1108) runs later. begin reads only `data.crateId`.
  - Before the lid the only sounds are ChestDrop and ChestRattle. Stingers come only through OnItemLand or enterEnd.
  - Preload runs at Init with no roll in hand. Cue times are constants. `rng` runs only in launchCubes. The LockGlow and MouthLight colours are fixed rows.
  - The wallet is frozen from the Open press and the HUD is hidden from the cut. BigRoll waits for Reveal.Times.End plus slack on the server.
  - Only the real item and refund show: no fake items, and the cubes are plain blocks. The code is honest; issue #1 is about the check, not the code.
- Item 3, publish safety, by a static walk with both switches false:
  - Theme:17-19 makes both switches IsStudio, so Rewards and MetaUI never require the new modules, and CutsceneProbe sits behind Config.IsStudio.
  - Sfx STOPPABLE stays empty, so it uses PlayLocalSound as today, and FadeOut is never called. The MetaConfig rows are skipped. Reveal.Times.End is 2.3, equal to End2D, and BIG_ROLL_DELAY is 2.5 as today.
  - UIKit's hook stays nil. cutsceneHidden stays false. sync3D, renderClass3D and renderSeenByOthers take the old path.
  - AnimationData numstat is 6400 added, 1 removed, and the removed line is Version, so every existing clip is byte-identical and nothing reads Version for behaviour.
  - Theme has no require, so MetaConfig to Theme makes no cycle. Rewards:75 reads a row that always exists, so nothing errors with a switch off.
  - Still different on live, harmlessly: the unused ModuleScripts, 96 models and the Vault replicate to clients, and see #6.
- Item 4, the client-only anchor.
  - There is no `:Kick(` in any script and no server position check except the void check (CharacterService:220-232), so it cannot get a player kicked.
  - While frozen, the server keeps the last position, so a player frozen mid-fall dies only after the thaw. Harmless.
  - A server kill fires Died, then abort, then Stop. The thaw skips a dead body. The server anchors non-void deaths itself (CharacterService:96-103), and a void corpse stays anchored on this client until the respawn.
  - The only server mover in the hub is CharacterService.Spawn, which makes a new character first, and CharacterRemoving aborts. So frozenWasAnchored cannot go stale: the only server write to a live player's root is on death.
- Item 5, leaks and budget.
  - Icon3D's Heartbeat runs only while entries exist. Entries exist only while their panel is open: sync3D runs on open and close, and renderAll renders only the open panel.
  - Slots are pooled and bounded by the peak live count. A rig is cleared before its slot returns, and a destroyed host is handled.
  - retake caps Animating at the limit, and paused rigs skip updateRig, so the budget really is enforced.
  - AttachPreview's Destroying:Once removes rigs, and the cutscene's Temp destroys its rig. One stage clone per session, unparented when idle. cubePool stops at 24. CutsceneWarm is two chest copies with no per-frame work. Sfx fades clear themselves. PropClips' rests are weak-keyed. Nothing runs per frame when nothing shows.
- Item 6, rest rotation. Every bare `.CFrame =` is safe:
  - ChestCutscene 191 is a new marker; 317 and 1026-1030 are vault plates from a captured Rest; 747, 773 and 796 are its own blocks; 983 and 993 are the lid and lock, relative to their captured rest.
  - Icon3D 131 is offset * Rest, with Rest taken from the pivot. PropClips 217 and 234 use rest.Pivot and entry.Local. RigPreview 206 is a built Part, not a filed mesh. Everything else on filed meshes uses PivotTo.
  - Measured in Studio: all 88 filed MeshParts rest at 180 about Y and the chest parts at -180. GetBoundingBox on a chest follows the pivot, not the PrimaryPart (relative yaw 0), so placeChest and Icon3D.placeModel get the right frame.
- Item 7, harness.
  - It cannot run live: Main.server:152 guards the require, and MetaHarness.Init (2988) and BotHarness assert Studio. HarnessCall is a BindableFunction in ServerStorage, and no remote reaches it.
  - The harness diff only adds. No existing check changed. animationDataIssues loops Config.Anim.Clips only, so the new clips cannot fail it.
- Memory and lifecycle: covered under item 5. Character connections sit in s.Connections and are disconnected by Stop.
- Cross-system:
  - All Vault children the code requires exist (258 parts, under the 300 limit, all anchored with no collision, query or touch).
  - Chest_Wood and Chest_Gem have Body, Lid, Lock and Hinge, Mouth, LockSeat. Assets.Fx.StatueDust and RaritySparkle are Attachments with one emitter each.
  - Clip events are as the code reads them: Land 0.35, three RattleTick, LockPop 0, LidOpen 0.03.
  - Theme.Art.LightBeam and StudTile exist. Theme is deep-frozen and nothing writes to it. AnimationPlayer mutates only its own clone of ClipRows. No ServerStorage.AgentHelpers or _VW_ leftovers.
- Conventions: `--!strict` on line 1 of all 16; task.* only; Parent set last on new instances; tunables in Theme; descriptive names. The gate's StyLua and Selene results stand.
- Not confirmed:
  - The forced-off path. The scripter did not re-run the forced-off clone after the last edits, and mine is a read. Re-run it after these fixes.
  - What others see of a frozen player. Local anchoring stops the owner's physics updates, so a second client may show the character walking on the spot or hanging mid-jump until the reveal ends. Cosmetic. Test with two clients: tap Open while walking, then while jumping, and watch from the other.
  - Phones. RewardFx.IsLowEnd counts Automatic as not low-end (RewardFx:41), so most phones get the full path: 6 moving viewports, 32 live on Classes, all particles, DepthOfField. That is what the contract says, but the low-end branch will rarely run. Run one real low-end phone before sign-off. Classes also builds 8 rigs and 24 clones in one frame on every open, so watch for a hitch there.
  - The scripter's issue 2, the first-life death with no respawn. The server is unchanged. I read the path (CharacterAdded, setupCharacter, Died, OnDied, HandleDeath false, the delay, SendToLobby) and it is wired for the first character too, so the cause is not visible from reading. Test on a real server. If it reproduces there, it is HIGH on its own, outside this slice.
  - Types: no strict analyzer ran, here or for the scripter.
  - The real equip from WEAR, sound by ear, motion at speed, coins flying to a wallet in a disabled ScreenGui.

WAITING ON AIDEN:
- None

FIX ORDER: the fixes do not depend on each other. Do #3 and #6 in one edit of AnimationPlayer. After all of them, run C50, C51 and C53 in a play session through the server check, and re-run the forced-off clone test.

First read's verdict: needs fixes. The re-review below replaces it.

=== RE-REVIEW: ADDENDUM 2 ===
Cycle: VoxelWars one-shot, round voxel3d, slice 1, fix round
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-voxel-slice1.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md
Task: Check that issues #1 to #7 were applied, and try to break the new work: CharacterService first-life setup, CosmeticService worn meshes, ChestCutscene room tint, MetaUI notice hold, the Rewards key path, RigPreview.AddProp and the Icon3D.MountRig prop key.
Scope: FOCUSED — 5 scripts read in full (2,971 lines: ChestCutscene, CosmeticService, Participant, CharacterService, RigPreview), 11 integration points checked; out of scope: how the hats, capes and room look, and sound.
Completeness: those five read to the last line. By diff and regions: MetaUI, Rewards (the +26 lines are exactly the key path), Icon3D, AnimationPlayer, Theme, CutsceneProbe, MetaHarness, Bot, BotService, LobbyService, RateLimiter.Guard. The 12 Sources I hashed in Studio equal the mirror by bytes and djb2, and the 11 the scripter listed equal its report.
Play session: none; Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- The remote-audit caveat stands, so I checked by hand again: the CharacterService and CosmeticService diffs add no handler and no remote, and Locker_Equip's validation is untouched.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

All seven issues were applied as written. I could not break anything that matters in the new work. The four below are small and can wait for the next touch of each file.

A correction to my first report: I wrote that the first-life path "is wired for the first character too". That was wrong. I assumed PlayerAdded handlers run in connect order, and the scripter's trace proves they did not. The fix is right, and I checked it against every order below.

#8 [LOW]: a banner on screen at the cut can be lost, including one a replaced cutscene just released
Location: StarterPlayer.StarterPlayerScripts.Controllers.MetaUI:228-230, 251-267 and 1242-1244 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau:228)
Expected: no notice is lost to a cutscene.   Actual: notices that arrive after the cut are held and show after the close. Two narrow paths still lose one:
- A banner already up at the cut is hidden, and its timer runs out unseen. One that arrived in the 0.12 s before the cut is barely seen at all. The scripter reported this as "cut short".
- A new Roll over a cutscene: Stop releases the hold and pumps, so the next held notice starts. Start then cuts in the same frame and hides it, and its timer runs out during the new cutscene.
Impact: small. Crate_Open's 0.8 s limit drops a double press silently (RateLimiter.Guard), so a refusal landing in those windows is unlikely. Most lost lines would be another player's big roll.
Fix: luau-scripter — on the cut, put the showing banner back at the front of the queue. The token stops its old timer. With the switch off setCutsceneHidden never runs, so the token always matches and the path is today's. A RewardToast taken back would fly its coins twice, which is display only.
Current code (lines 228-230):
```lua
local bannerQueue: { () -> () } = {}
local bannerBusy = false
local bannerShown: GuiObject? = nil
```
Replacement code:
```lua
local bannerQueue: { () -> () } = {}
local bannerBusy = false
local bannerShown: GuiObject? = nil
local bannerRun: (() -> ())? = nil
local bannerToken = 0
```
Current code (the `run` function inside showFor):
```lua
		local function run()
			bannerBusy = true
			-- A setup that throws must not hold the slot for the rest of the session.
			local ok, err = pcall(setup, m)
			if ok then
				m.Visible = true
				bannerShown = m
			else
				warn("[MetaUI] banner " .. name .. " failed: " .. tostring(err))
			end
			task.delay(if ok then seconds else 0, function()
				m.Visible = false
				bannerShown = nil
				bannerBusy = false
				pumpBanners()
			end)
		end
```
Replacement code:
```lua
		local function run()
			bannerBusy = true
			bannerToken += 1
			local token = bannerToken
			-- A setup that throws must not hold the slot for the rest of the session.
			local ok, err = pcall(setup, m)
			if ok then
				m.Visible = true
				bannerShown = m
				bannerRun = run
			else
				warn("[MetaUI] banner " .. name .. " failed: " .. tostring(err))
			end
			task.delay(if ok then seconds else 0, function()
				if token ~= bannerToken then
					return -- a cutscene took this banner back, and it runs again after the close
				end
				m.Visible = false
				bannerShown = nil
				bannerRun = nil
				bannerBusy = false
				pumpBanners()
			end)
		end
```
Current code (setCutsceneHidden):
```lua
	if hidden and bannerShown then
		bannerShown.Visible = false
	end
```
Replacement code:
```lua
	if hidden and bannerShown and bannerRun then
		-- The cut takes the slot back. The banner goes to the front of the queue and shows in full after
		-- the close, so neither one on screen nor one a replaced cutscene just released is lost.
		bannerShown.Visible = false
		table.insert(bannerQueue, 1, bannerRun)
		bannerShown = nil
		bannerRun = nil
		bannerBusy = false
		bannerToken += 1
	end
```

#9 [LOW]: a first-life character already dead when setup starts never gets its Died route
Location: ServerScriptService.Server.Services.CharacterService:91-112 (mirror: ServerScriptService/Server/Services/CharacterService.luau:91)
Expected: a character that dies around setup still respawns.   Actual: it cannot die during setup: StarterCharacter always has its Humanoid, so WaitForChild does not yield and nothing else between it and `Died:Once` does. But on a first life that took the Spawn path, no CharacterAdded hook exists yet. A kill inside LoadCharacter's own yield would fire Died to nobody, and that corpse never respawns.
Impact: almost unreachable. It needs a kill in that window, and the character stands at the spawn then, above KillY. But the cost is the bug this round fixed: a player stuck until they leave.
Fix: luau-scripter — make the handler a function and run it if the humanoid is already dead. A living character behaves exactly as now.
Current code (lines 91 and 112, the body between them is unchanged):
```lua
	humanoid.Died:Once(function()
```
```lua
	end)
end
```
Replacement code (the whole tail of setupCharacter):
```lua
	local handled = false
	local function onDeath()
		if handled then
			return
		end
		handled = true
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
	end
	humanoid.Died:Once(onDeath)
	-- Died does not reach a handler connected after it fired: a kill before this line would be missed.
	if humanoid.Health <= 0 then
		onDeath()
	end
end
```

#10 [LOW]: no check pins the first-life fix
Location: ServerStorage.VoxelTest.MetaHarness:112, 2973 and 3034 (mirror: ServerStorage/VoxelTest/MetaHarness.luau:112)
Expected: a fix that is not behind a switch has a check.   Actual: no harness check reads JumpHeight, and every check runs after a respawn has hidden the fault. That is how this bug passed 49 checks, and a future change to boot order could bring it back unseen.
Impact: none today. It guards the next regression.
Fix: luau-scripter — add C54, which reads the first character's JumpHeight, the scripter's own quick test. Prove it the way the other controls were proved: remove Spawn's setupCharacter call, and C54 must fail, first in a fresh session (the harness keeps an earlier pass, its issue #9).
Current code (line 112, then the end of CHECKS.C53, then Init):
```lua
	"C53",
```
```lua
-- Every meta check ends by taking a new baseline (see the header).
```
```lua
	subscribe()
	mark()
```
Replacement code:
```lua
	"C53",
	"C54",
```
```lua
-- The first character of a session gets the same setup as every later one. It must be read on that
-- first character, because any respawn hides the fault: PlayerAdded's handlers run in no promised order.
local FIRST_LIFE_READ_SECONDS = 0.5
local firstLifeJump: { [Player]: number } = {}

local function watchFirstLife(p: Player)
	local function read(character: Model)
		task.wait(FIRST_LIFE_READ_SECONDS)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and not firstLifeJump[p] then
			firstLifeJump[p] = humanoid.JumpHeight
		end
	end
	if p.Character then
		task.spawn(read, p.Character)
	else
		p.CharacterAdded:Once(read)
	end
end

CHECKS.C54 = function()
	local p = player()
	local jump = if p then firstLifeJump[p] else nil
	if not jump then
		return result(false, "the first character was not read in this session")
	end
	local want = Config.Character.JumpHeight
	return result(
		math.abs(jump - want) < 0.01,
		"firstLifeJump=%.2f expected=%.2f",
		jump,
		want
	)
end

-- Every meta check ends by taking a new baseline (see the header).
```
```lua
	subscribe()
	Players.PlayerAdded:Connect(watchFirstLife)
	for _, p in Players:GetPlayers() do
		watchFirstLife(p)
	end
	mark()
```

#11 [LOW]: stale words about the room lights
Location: StarterPlayer.StarterPlayerScripts.Controllers.ChestCutscene:22 and T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md lines 32, 44 and 80
Expected: the words match the code.   Actual: the header still lists "room lights" as an optional Vault child. The contract still says CastShadow true on walls and has RoomLight_1..4 and "Room lights turn staging.Glow" at Stage.
Impact: none at run time.
Fix: luau-scripter — take "room lights, " out of ChestCutscene line 22. Game Master — update the three contract lines to RoomTint and no shell shadow, as the contract's own rule asks.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74; nothing in this round touches a grant.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: gated at CrateService:125, fails closed; CrateService still 6123 bytes, same hash as the mirror.
- Free text between players: none; no script this round adds a text input.
- Client-supplied amount/reward/position/outcome: none added. The key path sends nothing. Worn meshes read only the server's profile.

VERIFIED CORRECT:
- Issues #1 to #7: all in the source as written. c50Cases, runC50, CHECKS.C50 and the snapshot lines; restoreState and tookOver; movingRigCount, runC53, BUDGET_SECONDS and CHECKS.C53; paused in DebugState; the item preload; onCutsceneKey and its Init line; ROUND_CLIPS_ON; EventsOf gone, header included. A missing duplicate row does fail C50 by reading, which covers the control that missed its target. The scripter's 440 samples add up: 12 rarity cases plus 10 slots, 10 times, 2 chests.
- Theme:17-19: both switches are IsStudio again after the forced-off session. CrateService is unchanged.
- Item 1, CharacterService.
  - Bots: Bot.LoadCharacter clones a new Model each life (Bot.luau:97, 106), so `wired` cannot block a later life. The bot branch gains only the guard.
  - Double Died hooks: none. The guard is the first statement, and the hook is Once.
  - Race with CharacterAdded: the check and the set have no yield between them. Every order is safe. CharacterService's handler first: setup runs during LoadCharacter, and Spawn's call does nothing. Lobby's first: Spawn runs setup, and no CharacterAdded comes for that character. Deferred signals: `wired` catches whichever is second. Two Spawns in a row: the guard holds whichever character is current.
  - The weak table is safe: the Died closure holds `character`, so its key cannot be collected while the hook lives.
  - The hole exists nowhere else: CharacterService is the only server script using CharacterAdded, and Spawn is the only place a player's character loads.
  - Behaviour changes, first life only: jump 7.2 to 4.3; death now plays the cue, ghosts the body, anchors a non-void corpse and respawns; a 2 s avatar strip watch that matches only Accessory, Shirt, Pants, ShirtGraphic, BodyColors and CharacterMesh. Nothing else: WalkSpeed is 16 either way, HipHeight and BreakJointsOnDeath already match CharacterRig.Build, and no yield is added. Later lives and bots get the same setup as before.
  - This is the one change not behind a switch, so "switch off is exactly today's" is no longer strictly true. The scripter's forced-off session confirms it stays active. The game is not public, and nothing has been published since v53.
- Item 2, CosmeticService.
  - Switch off: both new branches sit behind `VOXEL3D.Enabled and`, so VOXEL3D.Worn is never read, and capeJoint's `c1 or COS.CapeJointC1` gives the old value. The path is exactly today's, and the forced-off session measured the old hat and cape.
  - Switch on, attach: `prepare` runs before the weld, as the existing fallback hat does. The hat moves by PivotTo, so it keeps its rest rotation. It is named HAT_NAME, so clearWorn and CharacterSkin's hair rule find it.
  - Switch on, cape: c1 is the hang point in the mesh's own frame, cape.CFrame equals torso * C0 * c1 inverse, and the joint is named CapeJoint with Part0 torso. AnimationPlayer's Transform works in the C0 frame, so the sway direction does not depend on the mesh's rest rotation. This bare CFrame is safe because c1 carries the rotation.
  - Physics flags: all 12 templates in Studio are Anchored true, and `prepare` resets Anchored, CanCollide, CanQuery, CanTouch and Massless on the clone.
  - Stripping and respawn: MeshPart, WeldConstraint and Motor6D are not strip classes. Every spawn path dresses again (LobbyService:219, MatchService:373, BotService:418).
  - Failures: a missing Worn row, template or wrong class returns false, and the old model, then the coloured part, takes over. All 5 hats and 7 capes in MetaConfig have Worn rows and templates.
  - Trust: unchanged. Ids come from the validated profile or Config, and the only remote is Locker_Equip with its checks intact. Combat cannot hit a hat (CanQuery false). "Bot_3 had no hat" is Config: MetaConfig:860 gives it Head = "".
- Item 3, room tint. `s.Result` is read at the lidOpen cue and later, and `data` before that only for crateId. The RoomLight code is gone. CutsceneGrade's tint stays at the fixed row until the Stage cue at 2.3 s, after LidOpen at 2.2 s, and C50's snapshot compares it at every sample. The new shadow loop, torch range and preload do not read a roll. A skip still gets the tint, because the driver runs at alpha 1.
- Item 4, notice hold.
  - Stuck: no. Stop always calls setCutsceneHidden(false) under `safely`, and that pumps. `bannerBusy` always clears through its timer.
  - Held notices: kept in order and shown after the close. They show late but are not dropped, apart from #8's two paths.
  - A purchase error: not blocked. It waits for the close, at most 30 s plus any 4 s notices ahead of it. Its Deny sound still plays on arrival, as it did before.
  - Cutscene path only: `cutsceneHidden` stays false with the switch off and in the 2D fallback. pumpBanners then runs a new banner at once and the next one when a timer ends, the same order as the old code.
- Item 5.
  - Key path: my code as written; ButtonB takes the same branch as ButtonA and Return by reading. It connects only when ChestCutscene exists, and acts only while `r.Cutscene` is true. Chat typing arrives as processed.
  - RigPreview.AddProp: keeps the rest rotation through `rest` in C0, resets the same flags, and a missing or non-part template returns quietly. It runs before Show's PivotTo, which moves the prop with the rig. It dies with the rig.
  - Icon3D.MountRig: an existing entry returns early, so a re-render adds no second prop.
- Memory and lifecycle: no new connection without an owner. The `wired` entries go with their characters. The bannerQueue is bounded by notices in one reveal.
- Harness: metaGrant's `wear` and the probe's Orbit are reachable only through HarnessCall and Run, which Studio guards create. A live server cannot reach them.
- Conventions: `--!strict` on all; new tunables are Theme rows (ClassProp, Worn, RoomTint); gate clean.
- Not confirmed:
  - A real server and a second real client. Both handler orders are safe by reading, but which one a real join takes is unproved. Worn meshes are server instances and hub bots showed them on this client, so replication should hold.
  - Worn hats and capes cast no shadow: the template's CastShadow false survives `prepare`. Look gate; if it shows, set CastShadow true on the clone.
  - At a match start during a reveal, a held notice can show first and push QueueFound back up to 4 s. Cosmetic and rare.
  - Hats and capes at running speed, phones, a throttled link, the real equip from WEAR, and sound by ear, as the scripter lists.

WAITING ON AIDEN:
- None

FIX ORDER: n/a; the four LOW issues do not depend on each other. Take #9 and #10 with the next server touch, because they guard a change that has no switch.

VERDICT: PASS
