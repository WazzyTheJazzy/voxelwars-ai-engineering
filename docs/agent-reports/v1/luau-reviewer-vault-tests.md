=== REVIEW REPORT ===
Cycle: voxelwars polish round, the premium Vault, step 6 review (test code after the real chests)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-vault-tests.md
Architecture: T-Interactive/games/voxelwars/architecture-vault.md (section 7 "Checks", PLAY-TEST WALKTHROUGH and its "As built" note)
Task: review the WorldHarness fix for C123 Placed on the real chests (KitArt, outermost) and DressControls' three new C119 Hides fixtures; judge observations (a) LobbyButton and (b) WorldProbe "src" marks.
Scope: FOCUSED. I read 2 scripts: DressControls in full (610 lines) and WorldHarness's 5 hunks with every function they touch (header 1-60, constants 170-262, C123 336-727, C117 check 1872-1960; about 700 lines). I checked 14 integration points. Out of scope: all game code (unchanged since luau-reviewer-vault-code.md, VERDICT PASS). I read MatchHud, MatchCamera and WorldProbe only to answer (a) and (b).
Completeness: every in-scope line was read; for the cited lines I have hash proof, not a line-by-line Studio read.
- What I read:
  - DressControls, to its last line (`return DressControls`).
  - WorldHarness by its diff. 06670b40..a343a8f5 is +25/-4, all inside the 5 hunks, and the rest of the file was reviewed last round at 83477 / 2044757897.
- How it matches Studio:
  - I read both Sources from the mirror. Its manifest is from this cycle (2026-11-07T13:46:05Z): WorldHarness 2489 lines, 84183 bytes, hash 548109856; DressControls 611 lines, 20160 bytes, hash 3758591380. Both match the hashes stated for Studio.
- GAP: no Studio script_read of these two Sources.
  - In Play the read tools saw only the Client data model.
  - After that the MCP stopped answering ("Connection closed", "Request timed out", retried over about 3 minutes).
  - The scripter's exact-string edit will fail loudly if a quoted line differs.
Play session: running when I read (get_studio_state twice: Play, Client and Server). I did not start it. It returned to Edit once, then Play again. I read only with script_grep, script_read, search_game_tree (Server), inspect_instance and one Edit execute_luau (ScreenGui properties). I changed nothing.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (2026-11-07T13:46:11Z, 122 mirrored scripts, blocking 0, findings []; reports/v1/gate-vault-real.json). Nothing to judge.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Placed's one-copy count misses two kinds of second copy: a same-named Model nested in the piece now counts once, and the pipeline's numbered duplicate was never counted
Location: ServerStorage.VoxelTest.WorldHarness:398-411 (outermost), 467-476 (chest loop head), 522-542 (spill loop head)   (mirror: ServerStorage/VoxelTest/WorldHarness.luau:398, 467, 522)
Expected: architecture section 7 Placed asks for "One each of Chest_Vault_Wood and Chest_Vault_Gem under CrateStage.Building.Interior"; a second copy fails.
Actual:
- outermost drops every found instance that another found instance holds, of any class.
  - Before this change, named() counted a Model called Chest_Vault_Wood nested inside the chest as 2. Now it counts 1.
  - pieceFails still catches a nested copy that carries KitArt, because the exemption applies only when d == model (line 431). Every Clone of a real kit piece carries KitArt.
  - So the only copy that gets through is a same-named Model without KitArt standing in the same box, for example a hand-built stand-in.
- Older gap, not from this change:
  - world/80_town_art_lib.luau names a second row of one key in one folder `<key>_2` (`m.Name = count == 1 and name or (name .. "_" .. count)`, with `m:SetAttribute("KitArt", key)`).
  - named() matches the name exactly, so it never sees that copy.
  - A duplicated row in vault-placement.json would therefore put a second, solid (Collision_Body), unanimated chest in the room, and Placed would still pass.
Impact: none on players. C123 could report 7 of 7 with two chests on show.
Fix: luau-scripter — make outermost drop only a BasePart held by a same-named Model, add a KitArt copy count, and use the count in both loop heads.
- All four pieces have kit key = Name: world/8g_town_art_vault.luau rows 72-73 carry no name field.
- Optional proof in a play session, removing each plant afterwards:
  - A planted sibling clone renamed Chest_Vault_Wood_2 should fail with "(2 kit copies)".
  - A plain Model named Chest_Vault_Wood parented into the chest should fail with "2 Chest_Vault_Wood".
  - Then Placed passes again.
Current code (lines 398-411):
```lua
-- Those of `found` that no other one holds: a kit piece's one mesh carries its model's name.
local function outermost(found: { Instance }): { Instance }
	local out: { Instance } = {}
	for _, d in found do
		local inner = false
		for _, other in found do
			inner = inner or (other ~= d and d:IsDescendantOf(other))
		end
		if not inner then
			table.insert(out, d)
		end
	end
	return out
end
```
Replacement code (complete block, paste as-is):
```lua
-- Those of `found` that count as pieces: a BasePart inside a found Model of its own name is that model's mesh (a kit
-- piece's one mesh carries its model's name), so it is left out; any other found instance counts, nested or not.
local function outermost(found: { Instance }): { Instance }
	local out: { Instance } = {}
	for _, d in found do
		local inner = false
		if d:IsA("BasePart") then
			for _, other in found do
				inner = inner or (other ~= d and other:IsA("Model") and d:IsDescendantOf(other))
			end
		end
		if not inner then
			table.insert(out, d)
		end
	end
	return out
end

-- How many instances under `root` the town-art pipeline placed from kit `key`, whatever it named them (a second row of
-- one key in one folder is named key_2).
local function kitCopies(root: Instance, key: string): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:GetAttribute(VAULT_KIT_ATTRIBUTE) == key then
			n += 1
		end
	end
	return n
end
```
Current code (lines 467-476):
```lua
	for _, chest in VAULT_CHESTS do
		local found = outermost(named(room, chest.Name))
		local model = found[1]
		local plinth = find(m, chest.Plinth)
		if #found ~= 1 or not model:IsA("Model") then
			table.insert(
				fails,
				string.format("%d %s under %s, wants one Model", #found, chest.Name, VAULT_ROOM)
			)
			continue
```
Replacement code (complete block, paste as-is; the `elseif not plinth` branch after it is unchanged):
```lua
	for _, chest in VAULT_CHESTS do
		local found = outermost(named(room, chest.Name))
		local model = found[1]
		local plinth = find(m, chest.Plinth)
		local copies = kitCopies(room, chest.Name)
		if #found ~= 1 or copies > 1 or not model:IsA("Model") then
			table.insert(
				fails,
				string.format(
					"%d %s under %s (%d kit copies), wants one Model",
					#found,
					chest.Name,
					VAULT_ROOM,
					copies
				)
			)
			continue
```
Current code (lines 522-542):
```lua
	for _, spill in VAULT_SPILLS do
		local found = outermost(named(room, spill.Name))
		local piece = found[1]
		local plinth = find(m, spill.Plinth)
		if
			#found ~= 1
			or not (piece:IsA("Model") or piece:IsA("BasePart"))
			or not plinth
			or not plinth:IsA("BasePart")
		then
			table.insert(
				fails,
				string.format(
					"%d %s under %s, wants one on its plinth",
					#found,
					spill.Name,
					VAULT_ROOM
				)
			)
			continue
		end
```
Replacement code (complete block, paste as-is):
```lua
	for _, spill in VAULT_SPILLS do
		local found = outermost(named(room, spill.Name))
		local piece = found[1]
		local plinth = find(m, spill.Plinth)
		local copies = kitCopies(room, spill.Name)
		if
			#found ~= 1
			or copies > 1
			or not (piece:IsA("Model") or piece:IsA("BasePart"))
			or not plinth
			or not plinth:IsA("BasePart")
		then
			table.insert(
				fails,
				string.format(
					"%d %s under %s (%d kit copies), wants one on its plinth",
					#found,
					spill.Name,
					VAULT_ROOM,
					copies
				)
			)
			continue
		end
```

#2 [LOW]: The in-place Hide fixture is removed only if dress.Hide returns normally
Location: ServerStorage.VoxelTest.DressControls:326-332   (mirror: ServerStorage/VoxelTest/DressControls.luau:326)
Expected: the header (lines 15-16) says the fixture "goes again in the same frame", so nothing is left in the place on any path.
Actual: `live:Destroy()` runs only after `dress.Hide` returns.
- On the current HubDress nothing in that window can throw:
  - Hide returns at its first test for this fixture (HubDress:916-918).
  - unhidden() only reads properties.
  - showModel sets Parent last (line 181), so a throw inside it leaves nothing behind.
- If a later Hide throws, WorldHarnessHideLive is left in ServerStorage. It is tagged WorldHarnessFixture and carries CrateId, and DressControls.Run aborts without its evidence. In the Edit run (C119Edit) that leftover goes into the next save.
Impact: none today; only a regression in Hide would leave it behind. It cannot touch a real map instance on any path, because Hide is handed only the fresh fixture.
Fix: luau-scripter — call Hide through pcall and destroy the fixture on every path. The existing check block after it then reports "hides inPlace: hid nil, Hide threw: …".
Current code:
```lua
	-- Hide on an instance inside the place: refused, changing nothing. A fresh kept-looking model stands in
	-- ServerStorage for this one call and goes again in the same frame, so nothing saved is ever at stake.
	local live = showModel(ServerStorage, HIDE_LIVE)
	local showingBefore = #unhidden(live)
	local liveCount, liveWhy = dress.Hide(live, refuse)
	local showingAfter = #unhidden(live)
	live:Destroy()
```
Replacement code (complete block, paste as-is; the `out.inPlace` line and the check block after it stay as they are):
```lua
	-- Hide on an instance inside the place: refused, changing nothing. A fresh kept-looking model stands in
	-- ServerStorage for this one call and goes again in the same frame, even if Hide throws, so nothing saved is ever
	-- at stake.
	local live = showModel(ServerStorage, HIDE_LIVE)
	local showingBefore = #unhidden(live)
	local called, liveCount, liveWhy = pcall(dress.Hide, live, refuse)
	local showingAfter = #unhidden(live)
	live:Destroy()
	if not called then
		liveCount, liveWhy = nil, "Hide threw: " .. tostring(liveCount)
	end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74, untouched. No PurchaseFinished handler on the client: the mirror grep finds ReceiptService's comment and PassService's server-side ownership re-check, both unchanged. No game code changed this round.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: untouched. The paid Gem crate's server gate (PolicyGate, CrateService) is as verified in luau-reviewer-vault-code.md. The test command t123Policy sets only the test player's PaidRandomAllowed and restores it (Studio only).
- Free text between players: none. No script references a TextBox (mirror grep: 0). The last Edit scan found 0 TextBoxes, and no UI changed since. I did not re-scan the place: the MCP stopped answering.
- Client-supplied amount/reward/position/outcome: none. No remote, handler or payload was touched (remote-audit 0). Both scripts are ServerStorage ModuleScripts, which never replicate.

VERIFIED CORRECT:
- Security:
  - Test code only. The WorldHarness change writes nothing: `attributes[VAULT_KIT_ATTRIBUTE] = nil` (line 432) edits the fresh table that GetAttributes() returns, never the instance, and outermost is a pure filter.
  - No remote, DataStore or Studio guard changed.
- Placed still catches what section 7 asks (WorldHarness:426-447, 450-639):
  - Any tag on any instance, the top included (line 434; GetTags is unchanged).
  - Any attribute on any descendant, and any attribute other than KitArt on the top. The exemption applies only when `d == model` (431), so a KitArt on a nested instance still fails.
  - A sibling second copy with the same name: outermost keeps both, giving "2 … wants one Model".
  - A chest off its plinth: onPlinth and the bounding box are unchanged (495-512). The run's control failed with "stands 0.500 over its plinth".
  - Facing (513-519), parts and attachments (482-494), solidity (437-445), the four fx parts (569-589), the well (590-625) and the well column (627-637).
  - The gaps are #1 only.
- outermost on a part of the same name deeper down: right.
  - IsDescendantOf works at any depth, so the mesh is dropped wherever it sits, and the outer copy is never dropped.
  - named() walks GetDescendants in pre-order, so placedMark's `named(room, …)[1]` (line 696) is still the outer copy, and the lift control lifts the chest.
  - Live map (search_game_tree, Server): Coin_Spill_Plinth and Gem_Spill_Plinth are each a Model with one same-named MeshPart child. Chest_Vault_Gem holds Body, Crest, Lid, Lock, Spill_Pane and Collision_Body, with no same-named descendant.
- KitArt is safe to exempt:
  - Studio script_grep "KitArt" over every script finds WorldHarness lines 205 and 425 only; the mirror grep agrees.
  - MapPrint.isItem (Studio MapPrint:252-267) counts an attribute only when it is in ATTRIBUTES (NpcName, Role, Facing, Station, Board, TrainingDummy, ZoneName) or starts with "Look" (MapPrint:53-54). KitArt alone therefore adds no contract item.
  - HubDress keeps by KeepAttributes (MetaConfig:1699: Station, Board, NpcName, Role, Facing, TrainingDummy), so KitArt keeps nothing.
  - Its only reader is the Edit-only town-art pipeline (world/80_town_art_lib.luau A.clear and its census, which assert Studio Edit), outside the place.
  - The architecture now says the same (architecture-vault.md:70 and the Placed row at :255: "No tag or attribute, except KitArt on the placed model's top instance"), so the code matches its contract.
- DressControls fixtures: each fails when its guard is removed.
  - dropped:
    - The guard is HubDress:621-622. droppedUnder (349-358) walks from Body up to the dropped FixtureShow, so the fixture tests the ancestry rule, not plain equality.
    - Without the guard: Body holds a PointLight, a ParticleEmitter, a SurfaceGui and a Decal, none of them in HideRefuseClasses, so the hide is accepted with 0 problems and the case fails "hides dropped: laid out".
  - emptyRefuse:
    - The guard is HubDress:608-611. `{}` is truthy, so hideLayout passes the empty list through (line 244).
    - Without the guard: 0 problems, "laid out", the case fails.
    - Only the empty half of the guard is fixture-tested. A nil list cannot be expressed through hideLayout (`refuse or layout.HideRefuseClasses`). Without the type test it would throw at `#refuse`: a loud error, not a pass.
  - inPlace:
    - The guard is HubDress:916-918.
    - Without it: hideRefusal finds no prompt and hideAll hides 2 parts, so liveCount is 2 and showingAfter is 0, which fails on two counts.
    - It also fails if the guard were narrowed to Workspace, since the fixture stands in ServerStorage.
  - Both checks need `#problems == 1`, so a case cannot pass on some other refusal. The run's reasons were word for word (luau-scripter-vault-real-checks.md, C119Edit row).
- Memory and lifecycle:
  - The in-place fixture is created and destroyed with no yield in between (DressControls:328-332). In play, ServerStorage never replicates.
  - No game code listens for its tag: script_grep finds "WorldHarnessFixture" in DressControls only, and none of the 7 GetInstanceAddedSignal listeners in the mirror is for it.
  - hideAll reaches only the target's subtree (HubDress:419-428), so no real map instance can be touched by any fixture.
  - Every other fixture sits under `holder`, which is never parented (DressControls:398). fixtureMap and root are destroyed (324-325), each zoneCopy is destroyed (385), and holder is destroyed (596).
- Cross-system:
  - The kit keys equal the piece names (world/8g_town_art_vault.luau:72-73).
  - VAULT_KIT_ATTRIBUTE is used once (432), and once more by #1's helper.
  - The committed mirror (a343a8f5) carries exactly the diff reviewed.
- Conventions: `--!strict` on both; the new constant is named in UPPER_SNAKE beside the other VAULT_ rows; no magic numbers; StyLua and Selene 0 (gate).
- Observation (a), LobbyButton in Training: not a handler defect. It is first-person mouse lock, as the scripter guessed.
  - Both paths do the same thing:
    - MatchHud:457-475: the button's Activated sends the same `queueRemote:FireServer("LeaveMatch")` as the L key.
    - The button is gated by inMatch() (MatchHud:121-123, `Mode ~= nil`), which is true in Training.
    - The key is gated by gui.Enabled, which onModeChanged sets to inMatch() (604-608), so the two gates agree.
  - The button is wired and shown:
    - StarterGui.MatchHud.InfoPanel.LobbyButton is a TextButton: Active, Interactable, Visible, Modal false.
    - MatchHud's ResetOnSpawn is false, so the button Init wired is the one on screen.
  - Why the click misses:
    - MatchCamera:156-188 puts Training in "First" (LockFirstPerson) unless Training's view button chose Third.
    - In First the mouse is locked to the screen centre and the arrow is hidden (MatchCamera:10-12, 148-154), so a click aimed at the top-right button lands at the centre.
    - The desktop label "[L] Lobby" (MetaConfig:1019-1021) names the key, and on touch the button is a tap.
  - Whether a mouse player in First view should get a clickable leave is a design question (experience-designer or architect), not code. No replacement code.
- Observation (b), WorldProbe "src" marks: a procedure clash, not a code defect.
  - WorldProbe's header (lines 12-19) documents both Sources and FogPick as "a 'src' mark" keyed by the caller's label. Fx, Fire, Leaves and Wobble share "fx" the same way (2564-2575), and re-running a label replaces it by design.
  - The "Client" aggregator's floor (2643-2659, `seen < (c or 1)`) turned the clash into "only 1 marks", a visible fail.
  - Remaining risk: CHECKS.C117 (WorldHarness:1932-1939, through evidenceCheck 1872-1883) takes the client's fails and does not itself require both kinds of mark. A procedure that reused a label and asked for n = 1 could let a passing FogPick replace a failing Sources mark.
  - Keep distinct labels and n = 2 in the C117 procedure, as the scripter's #7 says. No replacement code.
- Not confirmed:
  - The cited lines against Studio line by line: confirmed only by hash (see Completeness). Re-read WorldHarness 398-411, 467-476 and 522-542 and DressControls 326-332 when the MCP answers.
  - (a) at runtime: in Training, press the view button (Third, mouse free) and click InfoPanel.LobbyButton with user_mouse_input. The Mode attribute should clear within about 1 s. If it does not, the cause is input routing, and I would review it again.
  - That no WorldHarnessHideLive is left in ServerStorage after the latest session: the scripter's final Edit read says none. I could not re-read it.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #2 are independent. Both are LOW, for luau-scripter's next touch of these files. After either change: the mirror, then mirror-gate, then C123 (Placed and its control) or C119 respectively.

VERDICT: PASS
