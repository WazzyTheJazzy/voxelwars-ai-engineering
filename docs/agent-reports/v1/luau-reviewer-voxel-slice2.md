=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, round voxel3d, slice 2 (game root T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704); not read this round, as you asked, because it is drifting
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-voxel-slice2.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md, section 8
Task: Review commit 8a29502 against 187dc6b: InventoryService, LeaderboardService, CharacterService, BlockCube, IconRects, Icon3D, UIKit, MatchHud, ItemShop, MetaUI, Rewards, Theme, Config, and checks C52, C53, C54, C55, C57.
Scope: MEDIUM — 5 scripts read in full (1,847 lines: Icon3D, InventoryService, ItemShop, Participant, BlockCube), 14 integration points checked; out of scope: how the items look in the hand, sound, slice 3's clips.
Completeness: Icon3D, InventoryService, BlockCube and ItemShop read to the last line. MetaHarness, CutsceneProbe, MatchHud, MetaUI, Rewards, UIKit, Theme, Config, IconRects, LeaderboardService and CharacterService by the full diff and the regions they touch. Everything cited is from git at 8a29502. I also decoded atlas-v3.png and atlas-v4.png from that commit to read the cells.
Play session: none; no Studio call this round

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- The remote-audit caveat stands, so I checked by hand: no handler or remote is added in the diff, and no client fire is added outside the Studio probe.

ISSUES: 5 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 3)

Nothing here breaks the server, combat or a switched-off build. The two MEDIUM issues are a blank-label path the kit already knows how to avoid, and a check that never runs the code other players' Frames depend on.

#1 [MEDIUM]: if the v4 atlas fails to load, every atlas label goes blank, with v3 sitting right there
Location: StarterPlayer.StarterPlayerScripts.Controllers.UIKit:361-369, 410-417 and 671-674 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/UIKit.luau:361)
Expected: contract section 8: "A missing model keeps today's image, never a blank".   Actual: pack images get a load check and fall back to the atlas (UIKit's own comment: "A pack image can vanish with no error"). The atlas itself has no check, because until now it was the last resort. It no longer is, and two paths now point labels at a new asset with nothing behind it: showIcon's rect path and bindSaved's move.
Impact: with the switch on, a failed v4 load blanks the hub class chip and kit chips, every low-end surface, and the item in the 2D reveal fallback. A paid roll's name and rarity still show. It needs that one asset to fail, so it is unlikely, but it would hit everything at once.
Fix: luau-scripter — watch the v4 atlas like any other image, and fall back to v3, which has the same cells at the same positions (checked below). With the switch off, Atlas equals AtlasV3, so nothing is watched and the path is exactly today's. A control: point ATLAS_V4 at a bad id in a play session; the labels must show v3, and C52's v3Live then reports it.
Current code (watchIcon, the failure branch):
```lua
		elseif status == Enum.AssetFetchStatus.Failure then
			iconChecked[id] = true
			iconFailed[id] = true
			for _, label in labels do
				local key = label:GetAttribute(ATTR_ICON)
				if label.Parent and label.Image == id and type(key) == "string" then
					showIcon(label, key)
				end
			end
		end
```
Replacement code:
```lua
		elseif status == Enum.AssetFetchStatus.Failure then
			iconChecked[id] = true
			iconFailed[id] = true
			for _, label in labels do
				local key = label:GetAttribute(ATTR_ICON)
				if label.Parent and label.Image == id then
					if id == IconRects.Atlas and id ~= IconRects.AtlasV3 then
						-- The same cells on the older art, so the rect the label holds stays right.
						label.Image = IconRects.AtlasV3
						label.ResampleMode = Theme.IconResample.PixelImage
					elseif type(key) == "string" then
						showIcon(label, key)
					end
				end
			end
		end
```
Current code (showIcon, the rect path):
```lua
	if rect then
		target.Image = IconRects.Atlas
		target.ImageRectOffset = Vector2.new(rect[1], rect[2])
		target.ImageRectSize = Vector2.new(IconRects.Cell, IconRects.Cell)
		target.ResampleMode = Theme.IconResample.Atlas
		target.Visible = true
		return true
	end
```
Replacement code:
```lua
	if rect then
		local atlas = if iconFailed[IconRects.Atlas] then IconRects.AtlasV3 else IconRects.Atlas
		target.Image = atlas
		target.ImageRectOffset = Vector2.new(rect[1], rect[2])
		target.ImageRectSize = Vector2.new(IconRects.Cell, IconRects.Cell)
		target.ResampleMode = if atlas == IconRects.Atlas
			then Theme.IconResample.Atlas
			else Theme.IconResample.PixelImage
		target.Visible = true
		if atlas ~= IconRects.AtlasV3 then
			watchIcon(atlas, target)
		end
		return true
	end
```
Current code (bindSaved):
```lua
		if inst.Image == IconRects.AtlasV3 and IconRects.Atlas ~= IconRects.AtlasV3 then
			inst.Image = IconRects.Atlas
			inst.ResampleMode = Theme.IconResample.Atlas
		end
```
Replacement code:
```lua
		if
			inst.Image == IconRects.AtlasV3
			and IconRects.Atlas ~= IconRects.AtlasV3
			and not iconFailed[IconRects.Atlas]
		then
			inst.Image = IconRects.Atlas
			inst.ResampleMode = Theme.IconResample.Atlas
			watchIcon(IconRects.Atlas, inst)
		end
```

#2 [MEDIUM]: C57 never runs the code that finds another player's Frame, and it sets Cos_Frame by hand
Location: ServerStorage.VoxelTest.MetaHarness:3204-3234, 3253 and 3278 (mirror: ServerStorage/VoxelTest/MetaHarness.luau:3204); the code it misses is StarterPlayer.StarterPlayerScripts.Controllers.MatchHud killerOfLine
Expected: C57 proves Frames draw, and the contract's point is that other players see them.   Actual: two gaps:
- Every Frame line is sent with mine = true, and killerOfLine returns the local player at once. Its text match, which is the only way any other client finds the killer, runs only for the bot's line, where the right answer is nil. A killerOfLine that always returned nil for others would pass.
- wearFrame sets Cos_Frame itself right after metaGrant. StatsService.Apply already runs the listeners synchronously (StatsService:1037), so CosmeticService's mirror has set it. Setting it again hides a broken mirror, which is the "validated equipped data" link the contract asks for.
By my read the text match works for all five templates and the default, and the mirror is right. But no check and no capture has seen either: the scripter lists other players' feed Frames as not verified.
Impact: the main use of this cosmetic could stop working with C57 still green.
Fix: luau-scripter — send each Frame's line twice, as the killer and as another player's line, and read the mirror instead of writing it. FEED_WAIT_SECONDS 8 still covers it (1.5 s lead plus 8 lines at 0.5 s). Prove it with a control, first in a fresh session: make killerOfLine return nil unless mine, and C57 must fail.
Current code (wearFrame):
```lua
local function wearFrame(p: Player, id: string)
	handlers.metaGrant({ wear = { Frame = id } })
	p:SetAttribute("Cos_Frame", id)
end
```
Replacement code:
```lua
-- True when the real mirror carried it to the attribute every client reads.
local function wearFrame(p: Player, id: string): boolean
	handlers.metaGrant({ wear = { Frame = id } })
	return p:GetAttribute("Cos_Frame") == id
end
```
Current code (inside handlers.frameFeed):
```lua
				wearFrame(p, row.Id)
				local text = CosmeticService.KillLine(p, p)
				table.insert(feedPlan, { Id = row.Id, Text = text })
				notice:FireClient(p, text, "Kill", true)
				task.wait(FEED_GAP_SECONDS)
```
Replacement code:
```lua
				wearFrame(p, row.Id)
				local text = CosmeticService.KillLine(p, p)
				-- As the killer, then as someone else's line: mine false runs the text match, which is how
				-- every other client finds this killer's Frame.
				for _, mine in { true, false } do
					table.insert(feedPlan, { Id = row.Id, Text = text })
					notice:FireClient(p, text, "Kill", mine)
					task.wait(FEED_GAP_SECONDS)
				end
```
Current code (CHECKS.C57, line 3253):
```lua
			wearFrame(p, row.Id)
			local want = row.Color:ToHex()
```
Replacement code:
```lua
			if not wearFrame(p, row.Id) then
				table.insert(fails, row.Id .. " not on Cos_Frame")
			end
			local want = row.Color:ToHex()
```
Current code (CHECKS.C57, line 3277):
```lua
	if #feedPlan ~= rows + 1 then
```
Replacement code:
```lua
	if #feedPlan ~= rows * 2 + 1 then
```

#3 [LOW]: a block with no image can show a blank hotbar or shop slot
Location: StarterPlayer.StarterPlayerScripts.Controllers.Icon3D:565-569 and ReplicatedStorage.Shared.BlockCube:75 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/Icon3D.luau:565)
Expected: never a blank.   Actual: the 16 cube-only blocks have no image, and the callers hide the swatch as soon as Mount returns true. The viewport stays hidden until the textures load, so the slot shows nothing for that wait. If a texture fails, loadModel releases the entry and the slot stays empty, and every render tries the load again.
Impact: small: a slot with only its count for the first load, or for good on a failed texture. Those ids are the ones the world's blocks already use.
Fix: luau-scripter — give the cube its colour and show it at once. It then needs no wait, and a failed texture leaves a plain coloured cube, which is what the swatch was.
Current code (BlockCube.BuildTextured):
```lua
	part.Color = WHITE
	local top = topFace(def)
```
Replacement code:
```lua
	part.Color = def.Color -- what shows until the art arrives, or if it never does
	local top = topFace(def)
```
Current code (Icon3D.Mount):
```lua
	if loaded[key] then
		showEntry(entry) -- a re-render, so the model is not swapped for the image for a frame
	else
		task.spawn(loadModel, entry, clone)
	end
```
Replacement code:
```lua
	-- A re-render has the model already. A block's cube has its colour and no image behind it to wait on.
	if loaded[key] or clone:IsA("Part") then
		showEntry(entry)
	else
		task.spawn(loadModel, entry, clone)
	end
```

#4 [LOW]: C53 can pass without ever changing a hotbar slot
Location: ServerStorage.VoxelTest.MetaHarness:3033-3035
Expected: the slot change is measured.   Actual: with one item in the hotbar `hotbar.changed` is false and the after-change sample is skipped in silence. The scripter's run did change slot.
Impact: a later run could lose that half of the check unseen.
Fix: luau-scripter — fail when no change happened.
Current code:
```lua
	if hotbar.changed then
		stillFault("hotbar after a change", hotbar.afterChange)
	end
```
Replacement code:
```lua
	if hotbar.changed then
		stillFault("hotbar after a change", hotbar.afterChange)
	else
		table.insert(fails, "no change of slot: run C53Hotbar holding two items")
	end
```

#5 [LOW]: C52 pins one atlas id, and the contract words have moved
Location: ServerStorage.VoxelTest.MetaHarness:2805 and 3072; T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md section 8
Expected: one source for the atlas id; words that match the build.   Actual: C52 compares with a copied id. content/assets.json in the working tree already lists a re-upload, 130037767510864, with 31 new cells, so C52 will fail on the swap for no real reason. The contract still says Locker tabs are meshes and 115 keys, and C52's second half asks 98-theme-lint to find v3 use, but that lint has no atlas rule. Saved labels hold v3 on purpose, so v3Live at run time is the right test.
Impact: none at run time.
Fix: luau-scripter — require IconRects in MetaHarness, drop VOXEL_ATLAS, and test `e.atlas == IconRects.Atlas and e.atlas ~= IconRects.AtlasV3`. Game Master — update the contract rows: Locker tabs flat, 131 keys, no lint clause.

KID SAFETY:
- Paid grants: no purchase code in the diff; ProcessReceipt and CrateService are untouched.
- ProcessReceipt count: 1, ReceiptService, not in the diff.
- PolicyService: not in the diff; CrateService's gate is unchanged.
- Free text between players: none added. Feed lines stay plain text (`RichText = false`), and the only player words in them are server-built display names.
- Client-supplied amount/reward/position/outcome: none added. Frames and held items read server state only.

VERIFIED CORRECT:
- Priority 1, server code.
  - Switch off: voxelHeld returns nil at once, and the `part` chain is the old one. heldBlock is the old body moved into BlockCube.Build, with withTop false. setRowFrame reads no attribute and removes nothing that exists. No server path differs. The scripter's forced-off session agrees, measured.
  - Cycles: none. Theme and Blocks require nothing. BlockCube requires Blocks and Theme. InventoryService requires BlockCube and Theme. IconRects requires Theme, and only UIKit and the probe require IconRects. Config to MetaConfig to Theme still ends at Theme.
  - Boot: BlockCube and IconRects only require and set constants at load, so they cannot throw. The one new way to stall is a missing BlockCube, a WaitForChild hang, and it ships in the same place file.
  - Flags: lines 151-157 set Anchored, CanCollide, CanQuery, CanTouch and Massless on every path, voxel included, before the part is parented. C55 reads them back for all 37 items.
  - Reach, hits, shots, placement, mining, bots: nothing reads the held part's geometry. A grep finds three readers. AnimationPlayer and BotNav read its Item attribute, which the voxel path sets. VoxelService's occupancy check skips it by name, and CanQuery false keeps it out of the query anyway. No GetBoundingBox or extents call touches a live character. The scripter's C02, C03, C04, C14, C41 and C42 ran with the meshes.
  - Fallbacks: a missing template or grip returns nil and the old model or box takes over. Bots take the same path. A clone comes first, so the template's Size is never changed.
  - Swap: the old part is destroyed first and its weld goes with it, so one HeldItem exists at a time; queueHeld still holds slot changes to one rebuild per delay. Death: it stays welded, and onDeath's flag loop already covers it, until the character goes. Spectator: Despawn destroys the character and updateHeld returns with none.
  - CharacterService: #9 is in as written. A living character behaves as before.
- Priority 2, Frames.
  - Boards: the row comes from GetPlayerByUserId(row.userId), so no player can reach another's row. Cos_Frame comes only from the server's mirror of the profile, equip checks id, slot and ownership, and a client's own attribute write does not replicate.
  - Fail safe: a stale or unknown id, or a row of another slot, gives no stroke on board, feed or card. All 4 Frame rows have a Color, so `.Color =` cannot throw in render.
  - Feed: the text match reads right for the default line and all five templates, and handles names that contain each other ("Sam", "Samuel") and the " FINAL KILL!" suffix.
  - The one way a player affects another's line: two players with the same display name and the same kill template, where the first in GetPlayers wins. Display names are not unique, so this will happen. It only changes which Frame colour shows on a line that names them both, so I rate it cosmetic and file nothing. If you want it gone, Match.Notice can send the killer's UserId as a fourth argument and the client can drop the text match.
- Priority 3, Icon3D.
  - Index: BindGrid mounts only cells crossing the scroller's rect and releases the rest, which is tighter than the contract's plus-one-row. Scroll events coalesce to one refresh, and only while scrolling.
  - Rebinding: ReleaseTree(grid) from clearGrid keeps the grid's own binding, because a scroller is not its own descendant, and closing the panel removes it, so opens do not stack connections. A queued refresh checks that it is still current.
  - Static in a match: no hover connection on hotbar or Resources, and Mount with the same key does nothing. Resources mount only in a resource mode, so a reset attribute in the hub cannot leave viewports behind. The hotbar is gated by inMatch, and match end releases the whole gui. Item Shop releases on close and on every re-render.
  - Loop: needsLoop is false once everything is Static with no shot, hover or settle, and step disconnects itself. Any mount runs one frame and stops. While paused the loop stays connected but returns at once, only during a cutscene.
  - Per frame and leaks: step allocates only CFrames. retake's table is per turn or change. The pool is bounded by peak live. `loaded` and `warned` are bounded by keys. Rigs and models go on release. Nothing grows over many matches.
  - Slot change at speed: a same-key Mount does nothing, a changed key releases and remounts through the pool, a shot restarts cleanly, and an in-flight load checks it is still current.
  - Cubes and heads: every block item has the same id as its block (Items:48-51), so cubeBlock's id is right. Heads build a fresh Model on each mount, freed on release.
  - Low end: Mount, MountRig and BindGrid all refuse, and hosts keep their images, with swatches for the cube-only blocks.
- Priority 4, atlas.
  - Switch off: Atlas equals AtlasV3, bindSaved's move does not run, IconResample.Atlas and PixelImage are both Pixelated as before. Exactly v3.
  - Cells, read from commit 8a29502: all 123 IconRects keys are in icons-v4.json at the same positions. atlas-v4.png and atlas-v3.png are both 1024 x 512, and no cell is empty in either image.
  - Keys with no cell: 31 at this commit: 13 tools and blocks with pixel rows, Cos_Cape_Starter, Cos_Title_Starter and the 16 cube-only blocks. They show pixel images or swatches, as the scripter's issue 2 says. None is blank by that route. The working tree already has an atlas with those 31 cells (130037767510864), not wired at this commit. Wiring it needs 31 new IconRects rows and #5.
  - Saved labels: the only blank path is #1.
- Priority 5, checks.
  - C54: not vacuous; a control failed at 7.20, and it fails with no read.
  - C55: not vacuous. It goes through the real InventoryService, tells the voxel mesh by its palette, and a missing grip shows as "not the voxel mesh". It cannot judge how a grip looks, and it does not cover bots.
  - C53: not vacuous now, apart from #4. Empty panels, over-budget rigs, an Index scan, and a hotbar and Item Shop with no mounts all fail.
  - C52: real for meshes, cubes and v3Live. Its "atlas" kind only proves a row in IconRects, not pixels, and any Class_ key counts as a rig. Only the 7 Slot_ keys use "atlas", and I checked those cells by hand above. A mesh's kind proves the template exists, not that it loads.
  - C57: see #2. The board and card halves are real.
  - C01-C49 across sessions: what it risks.
    - A check that dirties a profile, inventory or Mode for a later one is never seen, because the state was reset between them.
    - Within a session, B2 keeps an earlier pass, so a later failure reads as a pass unless someone reads "kept earlier pass" in the evidence.
    - The sweep predates three edits. The grip rows are position only and KindOf is client only, so I expect no change, but no one ran it.
    - C16's second-try pass reads as harness order, not this slice: it looks for a queue Duels match and a lobby snapshot, and neither touches a held item.
    - It proves each check can pass on this build, not that the game holds up through one long session. Earlier rounds had 49/49 in one session, so that is a step down. Run C01-C57 in one fresh session on the final build, after slice 3, before the quality gate calls this done.
- Memory and lifecycle: covered under priority 3. No new player-keyed table on the server.
- Cross-system: Slots includes Frame and KillMessage, so `Cos_Frame` and `Cos_KillMessage` exist. Theme, CosmeticService and BlockCube's Theme rows are all present. The scripter's 131 keys and 37 items match the code's loops.
- Conventions: `--!strict`; tunables in Theme and Config; Studio-only hooks assert (`_DrawRow`, `_ForceLowEnd`, the probe); gate clean.
- Not confirmed:
  - A real server, a second real client, and a real phone. On touch a tapped Item Shop cell may read as hovered until the next tap, and move until then; it is released on close. Test on one phone.
  - The `Health <= 0` branch of #9, not driven; read only.
  - Motion of Settle, Bump and PopSpin by eye; held items at speed; the 5 items and the apple the scripter did not look at.
  - First person shows no held item, the scripter's issue 1. It is the same as today and an architect question.
  - The scripter's issue 3, kit chips at 24 of Classes' 32 viewports, is your call. I agree they cost more than they give.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #2 first, in either order. Then #3 to #5. Re-run C52, C53 and C57 in a fresh session with the controls in #1 and #2. The single-session C01-C57 run belongs on the final build, after slice 3.

VERDICT: NEEDS FIXES
