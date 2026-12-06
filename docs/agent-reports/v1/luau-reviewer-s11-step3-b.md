=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX build step 3 review, HALF B: client, room, probes and harness (PREPARED, NOT APPLIED)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s11-step3-b.md (returned here for the Game Master to file verbatim; I did not write it)
Architecture: reports/v1/roblox-architect-slice11-vfx.md + reports/v1/experience-designer-s11-step2.md + world/43f_file_fx.luau + reports/v1/luau-scripter-s11-step3-prep.md + luau-reviewer-feel-fix2.md / -r2.md
Task: half B of the step-3 prep, apply steps 10-17 (CosmeticFx, ClientMain, WardrobeStage, Wardrobe, WardrobeProbe, FxProbe, FxHarness, MetaHarness), new/ against orig/ (= src-mirror at 8f33b4ae)
Scope: MEDIUM. I read 4 files in full (4249 lines): CosmeticFx 1227, FxProbe 1134, FxHarness 1214, and the CosFx contract 674. For WardrobeStage, Wardrobe, WardrobeProbe, ClientMain and MetaHarness I read the complete diff against orig/ plus every function the diff adds, calls or is called from. 14 integration points checked. Out of scope: half A's shared and server files, which I read only as the contract (Wear AttachTrail/RemoveTrail/worn placement, CosFxService._Break, the KitAssets lookup, the Theme Shots/Boxes/Parts rows).
Completeness: the three new half-B scripts were read to their last line (`return CosmeticFx`, `return FxProbe`, `return FxHarness`). Bytes and djb2 of all 8 half-B files match the prep. In WardrobeStage, the FEEL functions stepPending, putOn, TryOnPiece, warmPiece, dropWarm, warmGear, Sparkle, stepSpent, countRender, loadReading, Apply and TryOn are byte-identical to orig/ (sha1 of each body), with one RenderStepped connection. GAP: the unchanged regions of WardrobeStage, Wardrobe, WardrobeProbe and MetaHarness were not re-read, because they are identical to the reviewed mirror.
Play session: none. get_studio_state showed Edit. I ran 5 read-only Edit chunks: the kit host part names, the stage size, and 3 runs of the C133 Shots solver math.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Spot-checked rather than taken on trust:
  - calc/gate-new.txt: PASS, 152 scripts, handlers 28, callers 53.
  - calc/gate-control.txt: R1 HIGH at CosFxService.luau:461 for the planted handler, so the gate can see that case.
  - calc/selene.txt: 0/0/0. calc/stylua-check.txt: 0.
  - live-proof.txt: `LIVE PROOF OK (99 checks)`. replay.txt: `REPLAY OK`.
  - I recomputed the prep's digest chain from the manifest: base 2384208247, after step 1 728584294, final 2460806863. All three match.
- I re-ran `foreman.mjs mirror-gate` on a gate copy that holds my 5 corrected files (review-s11b\gate\rev): MIRROR GATE PASSED, 152 scripts, totals clean. git status was clean afterwards.

ISSUES: 7 (CRITICAL 0, HIGH 2, MEDIUM 1, LOW 4)

The corrected files are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-s11b\:
- proposed\<Name>.luau: the whole corrected files.
- edits\<Name>.json: exact-string lists, new/ to proposed/. tools\make_edits.mjs gives REPLAY OK: every old_string is unique at its turn, and the result matches proposed/ byte for byte.
- summary.json, digest-review.json, gate-rev.txt.
- StyLua --check and Selene with the game's configs: clean on all 5. Both tools failed my planted-fault controls in lintctl\, so they do catch faults.

| File | Before (new/) bytes / djb2 | After (proposed/) bytes / djb2 / lines |
|---|---|---|
| Theme | 84917 / 2955758200 | 85134 / 3205997491 / 2256 |
| WardrobeStage | 77773 / 549502156 | 78387 / 898509489 / 2308 |
| WardrobeProbe | 115339 / 3845511697 | 116695 / 156574414 / 3440 |
| FxProbe | 40512 / 2205942296 | 40996 / 2728483394 / 1150 |
| FxHarness | 39487 / 868600095 | 40090 / 2625555237 / 1229 |

#1 [HIGH]: The once-a-frame preview rule drops the tapped card after "back to mine", so C134Room fails with the walkthrough's worn effects
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage, new/WardrobeStage.luau :291-294 (locals), :627-650 (playFx), :1697-1702 (Leave's Slice 11 block)   (mirror after apply: StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau)
Expected: spec decision 12 says the preview plays "on every card tap". The prep's intent is that a tap's Apply and its Replay play once, which means the same id once.
Actual:
- playFx returns early whenever this slot already played in this frame, whatever the id.
- Wardrobe._Act("TrayRemove") calls backToMine, which calls WardrobeStage.Apply(slot, wornId), which calls wearSlot and then playFx(worn). That records the frame.
- The probe's next act("Card", id) runs in the same frame, so putOn → wearSlot → playFx(id) is skipped, and so is Replay. The worn effect plays instead of the tapped card.
- The probe does this at WardrobeProbe :3160 → :3141 (KillFx loop), :3176 → :3168 (onClone), and in C133TryOn at :906 → :896.
Impact:
- The spec walkthrough step 5 equips KillFx_Star (Cos_KillFx = "KillFx_Star", spec line 850), and step 6 equips the Aura and WinFx before C134Room. With those worn, C134Room reports:
  - KillFx Confetti, Leaves, Pumpkin and Thunder as one set with template faults (Star's attachments);
  - WinFx Fireworks, Gold and Beam as "not on the clone".
- So the Room mark fails, and FxMarks reaches 11/12 in Aiden's ~90-minute Studio session.
- C133TryOn fails the same way whenever a KillFx or WinFx is worn and both an owned and a locked row are tried.
- Players: only a same-frame sequence reaches this (scripted input today), but the rule drops the newer request.
Fix: luau-scripter: skip a play only when both the same frame and the same id already played; clear the id in Leave. The block also carries #7.
Current code:
```lua
-- Slice 11: Enter's dressing syncs the clone's effects once, after its last slot; and the frame each preview last played
-- in, so a tap's own Apply and its Replay play it once.
local fxSyncHeld = false
local fxPlayedFrame: { [string]: number } = {}
```
```lua
-- Slice 11: the clone's aura, trail stream and item effect, from what it wears now.
local function syncFx(s: Session)
	local clone = s.Clone
	if clone and not fxSyncHeld then
		CosmeticFx.SyncPreview(clone, s.Dress)
	end
end

-- Slice 11: the KillFx on the stage floor under the Dummy's anchor, or the WinFx on the clone with its dance. Once a
-- frame: a tap's Apply and its Replay land in the same one.
local function playFx(s: Session, slot: string)
	local c = cache
	local clone = s.Clone
	local id = s.Dress[slot]
	if not c or not clone or not id or id == "" or fxPlayedFrame[slot] == frameCount then
		return
	end
	fxPlayedFrame[slot] = frameCount
	if slot == "KillFx" then
		local dummy = partOf(c.Model, FX_ROOM.DummyAnchor)
		local floor = partOf(c.Model, FX_ROOM.Floor)
		if dummy and floor then
			local spot = Vector3.new(dummy.Position.X, floor.Position.Y, dummy.Position.Z)
			CosmeticFx.PlayPreview(slot, id, CFrame.new(spot))
		end
	elseif slot == "WinFx" then
		CosmeticFx.PlayPreview(slot, id, clone)
		if PACK and not reduced() then
			AnimationPlayer.Play(clone, ROOM.Clips.Win)
		end
	end
end
```
```lua
	safely(function()
		table.clear(fxPlayedFrame)
		if not breaks.KeepFx then
```
Replacement code (complete blocks, paste as-is):
```lua
-- Slice 11: Enter's dressing syncs the clone's effects once, after its last slot; and the frame and id each preview last
-- played, so a tap's own Apply and its Replay play it once, while another id in that frame (back to mine, then a card)
-- still plays.
local fxSyncHeld = false
local fxPlayedFrame: { [string]: number } = {}
local fxPlayedId: { [string]: string } = {}
```
```lua
-- Slice 11: the clone's aura, trail stream and item effect, from what it wears now. Under its own safely: it runs
-- inside a try-on's swap (putOn's wearSlot), and an effect must never stop that swap's sparkle and motion.
local function syncFx(s: Session)
	local clone = s.Clone
	if clone and not fxSyncHeld then
		local wearer: Model = clone
		safely(function()
			CosmeticFx.SyncPreview(wearer, s.Dress)
		end)
	end
end

-- Slice 11: the KillFx on the stage floor under the Dummy's anchor, or the WinFx on the clone with its dance. Once a
-- frame for one id: a tap's Apply and its Replay land in the same one. Under its own safely, as syncFx.
local function playFx(s: Session, slot: string)
	local c = cache
	local clone = s.Clone
	local id = s.Dress[slot]
	if not c or not clone or not id or id == "" then
		return
	end
	if fxPlayedFrame[slot] == frameCount and fxPlayedId[slot] == id then
		return
	end
	fxPlayedFrame[slot] = frameCount
	fxPlayedId[slot] = id
	local stageModel: Model = c.Model
	local wearer: Model = clone
	local wearId: string = id
	safely(function()
		if slot == "KillFx" then
			local dummy = partOf(stageModel, FX_ROOM.DummyAnchor)
			local floor = partOf(stageModel, FX_ROOM.Floor)
			if dummy and floor then
				local spot = Vector3.new(dummy.Position.X, floor.Position.Y, dummy.Position.Z)
				CosmeticFx.PlayPreview(slot, wearId, CFrame.new(spot))
			end
		elseif slot == "WinFx" then
			CosmeticFx.PlayPreview(slot, wearId, wearer)
			if PACK and not reduced() then
				AnimationPlayer.Play(wearer, ROOM.Clips.Win)
			end
		end
	end)
end
```
```lua
	safely(function()
		table.clear(fxPlayedFrame)
		table.clear(fxPlayedId)
		if not breaks.KeepFx then
```
Also in the header, line 58: change `every tap (Replay); one per frame.` to `every tap (Replay); once a frame for an id.`
After this edit, the 12 FEEL bodies are still byte-identical to orig/ (re-hashed).

#2 [HIGH]: C133 Shots fails for the new Aura chip on both phone fixtures, because the Wide shot has no PhoneBox (confirmed in Studio)
Location: game.ReplicatedStorage.Shared.Theme, Wardrobe.Boxes (new/Theme.luau :913-928) and Wardrobe.Shots.Wide (:1000-1007). This is a half-A file, so merge with half A's Theme review; the two edits are independent strings.
Expected: C133 at 13/13 (re-check step 14; prep ISSUE #1 asked for this reading).
Actual: once the 21 rows exist, AuraChip is shown and uses the Wide shot. On a collapsed phone sheet, BoxFor falls back to Boxes.Wide (10 x 8 x 10). I ran WardrobeHarness shotsMark's own math in Edit (FreeRect, ShotFor, BoxFor, SolveShot, cornersOutside, inCage) on the 3 fixtures x 2 sheets:
- `Phone844 Collapsed Aura(Wide) fits=false out=1 fov=60.0`;
- `Phone772 Collapsed Aura(Wide) fits=false out=1 fov=60.0`;
- Desk and Expanded pass;
- KillFx (Fx) and WinFx (Full) pass on all 5 frames, as does KillMessage, the control row.
Impact: the C133 Shots mark fails, so C133 drops to 12/13 in the session. On a phone, the Aura shot cannot fit its box even at FovMax 60.
Fix: luau-scripter adds the two Theme data rows below; experience-designer confirms the framing on the F captures.
- Proven with the same solver: fits=true, out=0, fov 60.0, inside the cage, on both phones.
- The box spans y 0 to 7.4, which keeps the ring (y 0.12, radius 2.5) and the head (top 7.15).
- Every 8.0-8.1-stud-tall candidate failed, so a tall hat's top can sit past the frame on a phone.
Current code:
```lua
			LapPhone = { Center = Vector3.new(0, 4, 0), Size = Vector3.new(13, 4.5, 5) },
		} :: { [string]: { Center: Vector3, Size: Vector3 } },
```
```lua
			Wide = {
				Box = "Wide",
				Detail = "Upper",
				Yaw = 30,
				Pitch = -12,
				Fov = 54,
				Margin = 0.12,
			},
```
Replacement code (paste as-is):
```lua
			LapPhone = { Center = Vector3.new(0, 4, 0), Size = Vector3.new(13, 4.5, 5) },
			-- Slice 11: the Aura chip's Wide shot on the collapsed sheet, from the feet (its ring) to the head.
			WidePhone = { Center = Vector3.new(0, 3.7, 0), Size = Vector3.new(5.6, 7.4, 5) },
		} :: { [string]: { Center: Vector3, Size: Vector3 } },
```
```lua
			Wide = {
				Box = "Wide",
				Detail = "Upper",
				Yaw = 30,
				Pitch = -12,
				Fov = 54,
				Margin = 0.12,
				PhoneBox = "WidePhone",
			},
```
WardrobeRules.Validate requires every PhoneBox to name a Boxes key; this one does.

#3 [MEDIUM]: C134Room's closed reading cannot fail for a KillFx preview left on Terrain
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe, c134Room, new/WardrobeProbe.luau :3226-3253 (and the `closed` evidence block :3273-3279)
Expected: Checks row 11 says "On close: 0 CosFx_ ... on Terrain". That reading should prove Leave's ClearPreview removes a live one-shot.
Actual:
- The last KillFx tap happens several seconds before the close: 5 Aura cards, 5 WinFx cards, the trail and the hat follow it, at 0.3 s or more each.
- That is longer than any KillFx's FxSeconds + ClearPad (1.7 s at most), so onTerrain is 0 from the burst's own timer.
- underCamera is 0 because Leave unparents the stage.
- A ClearPreview that forgot its shots would still pass. The KeepFx control fails only on the room entries (keptRoom).
Impact: the mark claims more than it proves. The code is correct by reading (ClearPreview ends every preview shot), but the check could not catch a regression there.
Fix: luau-scripter taps the longest KillFx just before the close, then reads Terrain right after the room stops owning (Wardrobe.finish runs WardrobeStage.Leave before roomState = "Closed", so the read follows ClearPreview). It also records how long after the tap the read came, and fails loudly if no burst was live.
Current code:
```lua
	act("TrayRemove", "Head")
	hold(PREVIEW_WAIT)
	local fires = w.Debug().fires - firesBefore
	-- Close: nothing left, and the town back.
	local d = deps
	if d then
		d.Close()
	end
	waitUntil(function()
		return not owns()
	end, CLOSE_TIMEOUT)
	local resumed = waitUntil(function()
		return fx.Debug().paused ~= true
	end, RESUME_WAIT)
	local underCamera = prefixed(camera(), FX_PREFIX)
	local onTerrain = countSets(killSets())
	local after = fx.Debug().room
	local cloneGone = countClones() == 0
	local ok = #fails == 0
```
Replacement code (complete block, paste as-is):
```lua
	act("TrayRemove", "Head")
	hold(PREVIEW_WAIT)
	-- A KillFx preview still on Terrain at the close: the longest row's, tapped last, so the closed reading below sees
	-- the close's own ClearPreview remove it, never its timer (FxSeconds + ClearPad).
	local closeKill, closeSeconds = firstKill, 0
	for _, id in CosFx.Order("KillFx") do
		local template = CosFx.Template(id)
		local seconds = if template then CosFx.Budget(template).Seconds else 0
		if seconds > closeSeconds then
			closeKill, closeSeconds = id, seconds
		end
	end
	act("Group", "Effects")
	act("Chip", "KillFx")
	hold(PREVIEW_WAIT)
	act("Card", closeKill)
	local tappedAt = os.clock()
	hold(PREVIEW_WAIT)
	local liveAtClose = countSets(killSets()) == 1
	local fires = w.Debug().fires - firesBefore
	-- Close: nothing left, and the town back.
	local d = deps
	if d then
		d.Close()
	end
	waitUntil(function()
		return not owns()
	end, CLOSE_TIMEOUT)
	-- Read at once (Leave runs before the room stops owning): the burst's own timer has not ended it yet.
	local onTerrain = countSets(killSets())
	local closedIn = os.clock() - tappedAt
	local beforeExpiry = closedIn < closeSeconds
	local resumed = waitUntil(function()
		return fx.Debug().paused ~= true
	end, RESUME_WAIT)
	local underCamera = prefixed(camera(), FX_PREFIX)
	local after = fx.Debug().room
	local cloneGone = countClones() == 0
	if not liveAtClose or not beforeExpiry then
		table.insert(
			fails,
			string.format(
				"no KillFx was playing at the close (live %s, closed %.2f s after the tap, its FxSeconds %s)",
				tostring(liveAtClose),
				closedIn,
				tostring(closeSeconds)
			)
		)
	end
	local ok = #fails == 0
```
And in the returned evidence:
```lua
			closed = {
				resumed = resumed,
				underCamera = underCamera,
				onTerrain = onTerrain,
				liveAtClose = liveAtClose,
				closedIn = closedIn,
				closeKill = closeKill,
				room = after,
				cloneGone = cloneGone,
			},
```
Expected timing: the tap at T, the close at T+0.3, Leave at about T+0.42 (CloseCut 0.12), the read at about T+0.45. KillFx_Confetti lives until T+1.7, so the reading can tell the two causes apart.

#4 [LOW]: C134Items and C134Room accept "Full" with no emitter attached
Location: Controllers.FxProbe itemRates, new/FxProbe.luau :670-695; Controllers.WardrobeProbe c134Room itemFull, new/WardrobeProbe.luau :3212-3222
Expected: "your effect is Full" means its emitters are on the piece.
Actual: CosmeticFx.setTier sets Tier even when attach() found no host part (Holders empty). itemRates also passes when it finds no emitters, so both readings would pass with nothing on screen. I confirmed in Studio that every Parent host (Shell, Row1-Row5) is a direct child of the 8 kit pieces, so today's templates are fine.
Fix: luau-scripter: itemRates counts the emitters it found against the template's, and C134Room requires `entry.attached > 0`.
Current code (FxProbe):
```lua
-- Each emitter of the rig's item effect against its template: the tier's rate (x Item.LowEndRate on low-end), and
-- Enabled exactly when that rate is above 0.
local function itemRates(rig: Model, plays: string, tier: string, lowEnd: boolean): boolean
	local template = CosFx.Template(plays)
	if not template then
		return false
	end
	local ok = true
	for _, holder in prefixed(rig, PREFIX .. "Item") do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") then
				local source = template:FindFirstChild(e.Name, true)
```
Replacement code (complete function, paste as-is):
```lua
-- Each emitter of the rig's item effect against its template: the tier's rate (x Item.LowEndRate on low-end), and
-- Enabled exactly when that rate is above 0. Every template emitter must be there: a tier with nothing attached (a
-- host part the worn piece lacks) is no effect, however its rates read.
local function itemRates(rig: Model, plays: string, tier: string, lowEnd: boolean): boolean
	local template = CosFx.Template(plays)
	if not template then
		return false
	end
	local wantEmitters = 0
	for _, inst in template:GetDescendants() do
		if inst:IsA("ParticleEmitter") then
			wantEmitters += 1
		end
	end
	local ok = true
	local found = 0
	for _, holder in prefixed(rig, PREFIX .. "Item") do
		for _, e in holder:GetChildren() do
			if e:IsA("ParticleEmitter") then
				found += 1
				local source = template:FindFirstChild(e.Name, true)
				local full = if source then source:GetAttribute("RateFull") else nil
				local quiet = if source then source:GetAttribute("RateQuiet") else nil
				local base = if tier == "Full" then full elseif tier == "Quiet" then quiet else 0
				if type(base) ~= "number" then
					ok = false
				else
					local want = if lowEnd then base * COS_FX.Item.LowEndRate else base
					ok = ok and math.abs(e.Rate - want) <= EPSILON and e.Enabled == (want > 0)
				end
			end
		end
	end
	return ok and found == wantEmitters
end
```
WardrobeProbe: in the `itemFull` loop, after `and entry.tier == "Full"`, add the line `and (entry.attached or 0) > 0`, with the comment `-- Full with its attachments on the clone's hat: a tier with nothing attached is not an effect that plays.` (in edits\WardrobeProbe.json).

#5 [LOW]: C134Off counts its baseline before the switch-off clears the town
Location: Controllers.FxProbe c134Off, new/FxProbe.luau :1057-1061
Expected: "no new CosFx_ instance while off".
Actual: `before` is counted while your aura, stream and item holders still exist. dropAll then destroys them, so `max(0, after - before)` can hide up to that many new instances.
Fix: luau-scripter counts after the clear and reports the count.
Current code:
```lua
	local before = #prefixed(workspace, PREFIX)
	KitAssets._SetEnabled(false)
	local cleared = waitUntil(function()
		CosmeticFx._ScanNow()
		return townEntries() == 0
	end, AURA_OFF_SECONDS)
	-- Nothing new while off: a kill effect, a room preview and a fixture wearer all make no instance.
```
Replacement code (paste as-is):
```lua
	KitAssets._SetEnabled(false)
	local cleared = waitUntil(function()
		CosmeticFx._ScanNow()
		return townEntries() == 0
	end, AURA_OFF_SECONDS)
	-- Counted once the town's own effects are gone, so their removal cannot hide an instance made below.
	local before = #prefixed(workspace, PREFIX)
	-- Nothing new while off: a kill effect, a room preview and a fixture wearer all make no instance.
```
And `real = { cleared = cleared, leftAfterOff = before, newInstances = made, flat = flat, noTemplate = noTemplate }` (formatted one field a line in proposed/).

#6 [LOW]: FxHarness leaves an override on when a mark stops part way
Location: ServerStorage.VoxelTest.FxHarness tally, new/FxHarness.luau :171-173 and :937-953
Expected: header "every override is reset after".
Actual: each mark resets its own override (KitAssets._SetEnabled, CosFxService._Break, CosFx._SetQuota) only on its happy path. Marks.Safe catches the error, but the override stays. A stuck `KitAssets._SetEnabled(false)` from SwitchOff would turn the effects off for C130, C133 and C152, which run after it in step 14.
Fix: luau-scripter: tally resets every override after each mark.
Current code:
```lua
local WIN_A, WIN_B, LOSER_C = 0, 30, 20 -- studs along X: two fixture winners and a fixture loser

local FxHarness = {}
```
```lua
	for _, name in MARK_NAMES do
		local m = Marks.Safe(name, MARKS[name])
		all[name] = m
```
Replacement code (paste as-is):
```lua
local WIN_A, WIN_B, LOSER_C = 0, 30, 20 -- studs along X: two fixture winners and a fixture loser
local SERVICE_BREAKS = { "NoKillGap", "RangeAll", "SkipBotVictims", "WinFxToAll" } -- CosFxService._Break's names

local FxHarness = {}
```
```lua
-- Every override a mark sets, back to nil. Marks.Safe catches a mark that stopped part way, and this leaves none of
-- its overrides behind (a stuck KitAssets override would turn the effects off for every later check).
local function resetOverrides()
	pcall(function()
		local service = live().CosFxService
		for _, name in SERVICE_BREAKS do
			service._Break(name, false)
		end
	end)
	pcall(CosFx._SetQuota, "Hub", "Aura", nil)
	pcall(KitAssets._SetEnabled, nil)
end

-- Marks passed, controls that failed, and every mark.
local function tally(): (number, number, { [string]: Mark })
	local all: { [string]: Mark } = {}
	local passed, controls = 0, 0
	for _, name in MARK_NAMES do
		local m = Marks.Safe(name, MARKS[name])
		resetOverrides()
		all[name] = m
		if m.controlFailed then
			controls += 1
		end
		if m.pass and m.controlFailed then
			passed += 1
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, passed)
	return passed, controls, all
end
```

#7 [LOW]: The effect calls run unguarded inside the FEEL swap
Location: WardrobeStage syncFx and playFx, new/ :619-650, called from wearSlot, which putOn and stepPending call
Expected: the room previews coexist with the veiled try-on wait and can never change it.
Actual: if SyncPreview or PlayPreview raised an error, putOn would stop before its Sparkle and TryOn motion, and Wardrobe.onCard before render(). Nothing in them raises today by reading.
Fix: applied by #1's block. Both calls run under `safely`, with the refined locals rebound before each closure so strict mode keeps them non-optional.

KID SAFETY:
- Paid grants: no purchase code in half B. Paid grants exist only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82 (unchanged). The only PurchaseFinished handler is server-side PassService (unchanged; it re-checks ownership).
- ProcessReceipt count: 1, at ReceiptService.luau:82 (grepped across the gate copy).
- PolicyService: not applicable. There is no paid random item or trade; every Slice 11 row has Crates NONE and InIndex false.
- Free text between players: none. There is no TextBox in any of the 8 files; cards and chips are tap targets.
- Client-supplied amount/reward/position/outcome: none.
  - There is no new C→S remote, and the client sends nothing new (FireServer count unchanged: Wardrobe 1, the WardrobeProbe equip helper 1).
  - KillFx_Play and WinFx_Play are S→C, and the client validates them:
    - KillFx: an integer in 1..#Order; a Vector3 with finite components and magnitude under MaxSpotMagnitude.
    - WinFx: a Model in Workspace with a root, owned by a Player.
  - Locker_Equip is unchanged.
  - Flashes: at most 2 KillFx at once on a client, each at least 1.2 s, and Thunderclap flashes once, so there are at most 2 flashes per second against MaxFlashesPerSecond 3.

VERIFIED CORRECT:
- Security:
  - CosmeticFx's onKill/onWin check Enabled first, then payload shape, then scene (KillFx in the Match scene only), then the win window, then the caps (2 KillFx, 1 WinFx, preview shots counted apart).
  - Malformed payloads are dropped silently and counted. The probe's 5 cases (index 0, index 7, index 1.5, a NaN spot, a string) all land on Malformed, ahead of the cap.
  - The Studio API (_Break, _SetLowEnd, _AddFixture, _ClearFixtures, _Receive, _ScanNow, _ResetPlays) asserts Config.IsStudio.
  - FxProbe.Init asserts Studio. FxHarness asserts Studio and VoxelTest, and lives in ServerStorage.
  - CosmeticFx requires FxProbe only under Config.IsStudio, through FindFirstChild + pcall.
  - FxProbe and WardrobeProbe require only Shared and client modules (no server code); FxHarness requires server services lazily.
- Memory and lifecycle:
  - Town entries are dropped when their host is unseen (a player leaving, a respawn) or when the id, template, worn piece or part changes. Holders are destroyed DetachSeconds after Off.
  - Shots end at FxSeconds + ClearPad behind a token check. The EmitAt task.delays check both the token and Parent.
  - Room entries clear on SyncPreview and ClearPreview, and Leave calls ClearPreview under its own safely, before the clone is destroyed.
  - Every created instance is named with the Prefix (Aura, Stream, Item, Kill_<n>_<name>, Win_<n> incl. the beam). Strip covers the clone.
  - Fixture rigs are destroyed by resetAll, and pcall(resetAll) runs on errors. The harness fixtures are unparented and dropped.
  - Connections are made once in Init.
- Effects logic:
  - A tier change only sets Rate/Enabled; Clear runs only at the win, counted in clears.
  - Attach is lazy on leaving Off. Low-end uses LowRate or x0.5.
  - Orbits match the spec formula (rest position * rest rotation * spin); each item template has at most 1 orbit, so moves stay within the quotas.
  - Win_Beam fades uniformly from its Fade attribute on Heartbeat.
  - KillFx Attachments are cloned directly under Terrain at CFrame.new(spot) * source.CFrame (issue #2).
  - All per-frame work runs on Heartbeat, never RenderStepped.
- Cross-system:
  - ClientMain's gate is nested in Theme.Polish (live true) and Theme.KitArt (Studio).
  - TryOnPiece for the KillFx, WinFx and Aura slots swaps at once (no kit template), so Apply and Replay land in one frame.
  - Wardrobe.finish runs Leave before roomState = "Closed".
  - Cards are re-cloned each render, so a CardImage tint cannot carry over.
  - The MetaHarness evidence store needs decoded.id == id; FxProbe.run sets it, and every field FxHarness reads exists in the probe JSON.
  - The kit host parts Shell and Row1-Row5 are direct children (checked in Studio).
  - WardrobeStage.Debug's extra stage walk costs 0.074 ms (205 descendants, measured).
- Conventions:
  - --!strict on line 1 of all 8; LF only.
  - No wait, spawn, delay or loadstring.
  - Instance.new is always followed by setting Parent last.
  - Test constants are named. Prep ISSUE #6's small choices are within the spec's latitude.
- Not confirmed:
  - Strict Script Analysis after the apply (prep #9).
  - The WinFx preview framing on the Full shot: Fireworks bursts at y 10.6 and Confetti/Starfall start at y 12-13, while Boxes.Full tops at 8.1. Part of each WinFx plays above the frame. This is an F capture for experience-designer.
  - Whether the WidePhone box crops a tall hat on a phone (F capture).
  - C133TryOn reads KillFx_Poof's preview at about 0.4-0.9 s of its 1.1 s life.
  - The live caps readings have only the spec's pure SceneSum control.
  - C134Win's own control is a constant `failed = true`, which no mark reads.
  - Test 7 memory (prep #8). All of this is for the C134 session.

WAITING ON AIDEN:
- None

FIX ORDER:
1. #1, which includes #7 (one WardrobeStage list).
2. #2 (Theme; merge with half A's Theme review).
3. #3 and #4 (WardrobeProbe, one list).
4. #4 and #5 (FxProbe).
5. #6 (FxHarness).

How to apply: in the prep's step order, apply the prep's list, then review-s11b\edits\<Name>.json on top. Or write review-s11b\proposed\<Name>.luau whole; this supersedes WardrobeStage.whole.json and WardrobeProbe.whole.json.

Digests after each step (147 → 152 scripts): 1 1786346820, 2 2724739992, 3 1633526321, 4 2083395581, 5 55969430, 6 2223531497, 7 3056466207, 8 3951737446, 9 138828195, 10 3155264142, 11 1941599174, 12 1299137448, 13 3586030347, 14 934088344, 15 3169136626, 16 4080364442, 17 1747023271.

If half A changes any file, recompute with review-s11b\tools\digest_review.mjs; its control run reproduces the prep's 2460806863.

VERDICT: NEEDS FIXES
