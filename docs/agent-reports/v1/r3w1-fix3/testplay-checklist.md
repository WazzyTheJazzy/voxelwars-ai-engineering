# Wave 1 test-play checklist (computer-player, step 13a)

Written by the fix-round-3 critic, offline, from ROOT\new (the fix-round-3 Sources, = gate\S18 = gate\D2) and the
v757 mirror. No line below was run. Each step names what passes, the exact `execute_luau` line that reads it, and
which datamodel to run it on. These are the Wave 1 steps that no harness check covers. C170 (9 marks), tKnockSweep and
the reruns come first; they are in fix3\reports\fix3-tests.md and FIX\apply-delta.md row 16.

## 0. Before the first step

- The place is this chain's S18, 159 / 321746542, with `ReplicatedStorage.GameplayPreview` true (FIX\apply-delta.md
  steps 15-16). The Game Master holds `ServerStorage.VoxelTest.DevPlayLock` = `r3w1-apply ...`. Never set or clear
  DevPlayLock or GameplayPreview.
- No harness mark is running. Server: `return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("check", { id = "C170" })`.
  It must not say "running" anywhere.
- A play session is running. If you start one with `start_stop_play`, stop it at the end. These steps do not need
  AgentHelpers.
- Studio's display is awake (RenderStepped above 0); see the memory note on rendering.
- Use real input for every action: `character_navigation`, `user_keyboard_input` and `user_mouse_input`. To click a
  bot, follow luau-notes KNOWN GOTCHAS, "Clicking a world part" (the GUI inset), and confirm with `mouse.Target`
  before you click.
- In this file, `H("cmd", args)` is the Server line
  `return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("cmd", args)`.
  Never `require` a game module in a Server or Client chunk: the chunk gets its own fresh copy.

## 1. Set-up readings

| # | Do | Line (datamodel) | Pass |
|---|---|---|---|
| 1.1 | gravity | `return workspace.Gravity` (Server, then Client) | `115` on both |
| 1.2 | reduced motion | `return game:GetService("GuiService").ReducedMotionEnabled` (Client) | `false` expected. If it reads `true`, every piece count below becomes max(1, floor(n x 0.3)): break 3, chips 1, sparks 1 |
| 1.3 | install the recorder | chunk R0 below (Client) | answers `W1Rec ON ... remotes=true debrisFolder=true gravity=115.0` |
| 1.4 | read the recorder | chunk R1 below (Client) | JSON with `now` at 0 or more |

If R1 answers `NO RECORDER` right after R0 answered `ON`, this VM keeps no state between chunks. Then use only the
one-line reads that each step names, and write "timeline not measured" for the timing parts.

### R0: the recorder (Client; run once per play session; it only listens)

```lua
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local old = shared.W1Rec
if old then
	for _, c in old.conns do
		c:Disconnect()
	end
end
local me = Players.LocalPlayer
local rec = { t0 = os.clock(), conns = {}, keys = {}, stance = {}, speed = {}, health = {}, states = {}, hits = {}, breaks = {}, debris = {}, inv = {}, titles = {}, refill = {} }
shared.W1Rec = rec
local CAP = 600
local function t()
	return math.round((os.clock() - rec.t0) * 1000) / 1000
end
local function add(list, row)
	table.insert(list, row)
	if #list > CAP then
		table.remove(list, 1)
	end
end
local function on(signal, fn)
	table.insert(rec.conns, signal:Connect(fn))
end
local KEYS = { [Enum.KeyCode.W] = true, [Enum.KeyCode.Space] = true, [Enum.KeyCode.Slash] = true, [Enum.KeyCode.Return] = true, [Enum.KeyCode.LeftControl] = true, [Enum.KeyCode.E] = true }
on(UIS.InputBegan, function(input, processed)
	if KEYS[input.KeyCode] then
		add(rec.keys, { t(), input.KeyCode.Name, "down", processed })
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		add(rec.keys, { t(), "Mouse1", "down", processed })
	end
end)
on(UIS.InputEnded, function(input, processed)
	if input.KeyCode == Enum.KeyCode.W then
		add(rec.keys, { t(), "W", "up", processed })
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		add(rec.keys, { t(), "Mouse1", "up", processed })
	end
end)
local function hook(character)
	add(rec.stance, { t(), tostring(character:GetAttribute("Stance")) })
	on(character:GetAttributeChangedSignal("Stance"), function()
		add(rec.stance, { t(), tostring(character:GetAttribute("Stance")) })
	end)
	local h = character:WaitForChild("Humanoid", 10)
	if h and h:IsA("Humanoid") then
		add(rec.speed, { t(), h.WalkSpeed })
		on(h:GetPropertyChangedSignal("WalkSpeed"), function()
			add(rec.speed, { t(), h.WalkSpeed })
		end)
		on(h.HealthChanged, function(health)
			add(rec.health, { t(), math.round(health * 100) / 100 })
		end)
		on(h.StateChanged, function(_, new)
			if new == Enum.HumanoidStateType.Jumping or new == Enum.HumanoidStateType.Freefall or new == Enum.HumanoidStateType.Landed then
				add(rec.states, { t(), new.Name })
			end
		end)
	end
end
if me.Character then
	task.spawn(hook, me.Character)
end
on(me.CharacterAdded, hook)
local remotes = RS:WaitForChild("Remotes", 10)
if remotes then
	local function remote(name, fn)
		local r = remotes:FindFirstChild(name)
		if r and r:IsA("RemoteEvent") then
			on(r.OnClientEvent, fn)
		end
	end
	remote("Combat_Hit", function(victim, kind, _armoured, attacker, crit)
		add(rec.hits, { t(), if typeof(victim) == "Instance" then victim.Name else "?", tostring(kind), attacker ~= nil and attacker == me.Character, crit == true })
	end)
	remote("Block_Changed", function(kind, _position, blockId)
		add(rec.breaks, { t(), tostring(kind), tostring(blockId) })
	end)
	remote("Inventory_Sync", function(slots)
		local list = {}
		if type(slots) == "table" then
			for _, slot in slots do
				if type(slot) == "table" then
					table.insert(list, tostring(slot.Id) .. " x" .. tostring(slot.Count))
				end
			end
		end
		table.sort(list)
		add(rec.inv, { t(), table.concat(list, ", ") })
	end)
	remote("Hud_Title", function(text, subtitle)
		add(rec.titles, { t(), tostring(text), tostring(subtitle) })
	end)
	remote("Hud_Scoreboard", function(_title, lines)
		if type(lines) == "table" then
			for _, line in lines do
				if type(line) == "string" and string.find(line, "Refill in ", 1, true) then
					local last = rec.refill[#rec.refill]
					if not last or last[2] ~= line then
						add(rec.refill, { t(), line })
					end
				end
			end
		end
	end)
end
local function watch(folder)
	on(folder.ChildAdded, function(part)
		if part:IsA("BasePart") then
			add(rec.debris, { t(), part.Name, part.Material.Name, part.Color:ToHex() })
		end
	end)
end
local folder = workspace:FindFirstChild("FeelFxDebris")
if folder then
	watch(folder)
end
on(workspace.ChildAdded, function(child)
	if child.Name == "FeelFxDebris" then
		watch(child)
	end
end)
return string.format("W1Rec ON t0=%.3f remotes=%s debrisFolder=%s gravity=%.1f", rec.t0, tostring(remotes ~= nil), tostring(folder ~= nil), workspace.Gravity)
```

Row shapes:
- keys `{ t, key, "down"|"up", processed }`
- stance `{ t, value }`, speed `{ t, WalkSpeed }`, health `{ t, Health }`, states `{ t, "Jumping"|"Freefall"|"Landed" }`
- hits `{ t, victim name, kind, mine, crit }`, breaks `{ t, kind, blockId }`
- debris `{ t, name, material, colour hex }`, inv `{ t, "Id xCount, ..." }`
- titles `{ t, text, subtitle }`, refill `{ t, the "Refill in" line }`

### R1: the reader (Client; set SINCE to a recorder time to cut older rows)

```lua
local SINCE = 0
local rec = shared.W1Rec
if not rec then
	return "NO RECORDER: run R0 first"
end
local function cut(list)
	local out = {}
	for _, row in list do
		if row[1] >= SINCE then
			table.insert(out, row)
		end
	end
	return out
end
local c = game:GetService("Players").LocalPlayer.Character
local h = c and c:FindFirstChildOfClass("Humanoid")
local f = workspace:FindFirstChild("FeelFxDebris")
return game:GetService("HttpService"):JSONEncode({
	now = math.round((os.clock() - rec.t0) * 1000) / 1000,
	stanceNow = c and c:GetAttribute("Stance"),
	speedNow = h and h.WalkSpeed,
	healthNow = h and h.Health,
	debrisNow = if f then #f:GetChildren() else -1,
	gravity = workspace.Gravity,
	keys = cut(rec.keys), stance = cut(rec.stance), speed = cut(rec.speed), health = cut(rec.health),
	states = cut(rec.states), hits = cut(rec.hits), breaks = cut(rec.breaks), debris = cut(rec.debris),
	inv = cut(rec.inv), titles = cut(rec.titles), refill = cut(rec.refill),
})
```

### One-line reads (Client)

- **SW, stance and speed:** `local c = game:GetService("Players").LocalPlayer.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); return tostring(c and c:GetAttribute("Stance")) .. " " .. tostring(h and h.WalkSpeed)`
- **SD, the live Stance.Debug():** `return game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.CutsceneProbe.Run:Invoke("Stance")`. It answers JSON with `sprinting`, `current`, `speed` and `attribute`. If the probe is missing, use SW.
- **AL, the audio log by row:** `return game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.AudioProbe.Run:Invoke("LogKeys", false)`. Pass `true` instead of `false` to read and clear it.
- **DC, debris now:** `local f = workspace:FindFirstChild("FeelFxDebris"); local n, neon = 0, 0; if f then for _, p in f:GetChildren() do if p.Name == "DebrisPiece" then n += 1; if p.Material == Enum.Material.Neon and p.Color:ToHex():lower() == "ffec96" then neon += 1 end end end end; return n .. " pieces, " .. neon .. " crit sparks"`
- **ON, what you stand on:** `local c = game:GetService("Players").LocalPlayer.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); if not r then return "no root" end; local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.FilterDescendantsInstances = { c }; local hit = workspace:Raycast(r.Position, Vector3.new(0, -12, 0), p); return string.format("g=%.1f root=%s on=%s top=%.2f", workspace.Gravity, tostring(r.Position), if hit then hit.Instance:GetFullName() else "nothing", if hit then hit.Position.Y else 0)`
- **PR, prompts within 30 studs:** `local c = game:GetService("Players").LocalPlayer.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local out = {}; if r then for _, d in workspace:GetDescendants() do if d:IsA("ProximityPrompt") then local a = d.Parent; local pos = if a:IsA("Attachment") then a.WorldPosition elseif a:IsA("BasePart") then a.Position elseif a:IsA("Model") then a:GetPivot().Position else nil; if pos and (pos - r.Position).Magnitude < 30 then table.insert(out, string.format("%s | %s | enabled=%s | %.1f", d:GetFullName(), d.ActionText, tostring(d.Enabled), (pos - r.Position).Magnitude)) end end end end; return table.concat(out, "\n")`

### Server reads

- **RP, the harness match report:** `H("report", {})`.
  - `participants[]` gives each one's `ref`, `inventory` ("Id xCount"), `attrs.Armor`, `kills`, `deaths`, `health`, `pos` and `alive`.
  - `damage[]` is `{ attacker, victim, dealt, source, itemId, crit }`. `crit` is present only on a crit.
  - `deaths[]` is `{ victim, killer, cause }`.
  - Refs are `@player` and `@1`, `@2` and so on. There are 50 rows at most per list.
- **PB, place bot @1 three studs ahead of you:** `local p = game:GetService("Players"):GetPlayers()[1]; local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart"); local at = r.Position + r.CFrame.LookVector * 3; return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("place", { ref = "@1", pos = { x = at.X, y = at.Y, z = at.Z } })`

## 2. The steps

### Step A: C6, double-tap W (in the hub, outside any match)

- **Do:**
  1. Stand on open ground.
  2. Press W and let go. Within 0.3 s press W again, and hold it for at least 1 s. Use one `user_keyboard_input` call with key down, up, wait and down actions if the tool allows it.
  3. While W is still held, run SW.
  4. Then let go.
- **Read:** R1 (set SINCE to the time before you started) and SW.
- **Pass:**
  - keys has two `W down` rows at most 0.3 s apart.
  - stance has `Sprint` within 0.5 s of the second press.
  - speed has 20.8 within 0.5 s of it (1.3 x the Walk speed read just before; 16 x 1.3 = 20.8).
  - SW while held reads `Sprint 20.8`.
- **Log:** write down the 4th field (processed) of each `W down` row.
  - Either value passes. Record it, because it settles build-movement #2.
  - `true` means the engine marks W as processed, and double-tap W works only because Stance counts a processed press unless you are typing (contract 2.10, fix3).
- **If the hub refuses a sprint:** if Ctrl does not sprint either, run this step inside the Duels match of Step C.
- **Control:** none in this session. Record "no control".

### Step B: C6, typing "ww" in chat

- **Do:**
  1. Let go of W and wait until SW reads `Walk 16`.
  2. Press `/` to focus the chat bar.
  3. Press W twice as key presses, not as a pasted text.
  4. Press Return.
- **Read:** R1 (SINCE = just before the `/`) and SW.
- **Pass:**
  - Every `W down` row between the `Slash down` row and 1 s after the `Return down` row has processed `true`.
  - No stance row in that window reads `Sprint`.
  - SW reads `Walk 16`.
- **Not exercised:** if no `W down` row falls in that window, the tool typed without key events. Write NOT EXERCISED, not PASS.

### Step C: C1 client half, the sprint ends on our own hit (Duels, idle bot)

- **Do:**
  1. `H("start", { mode = "Duels", bots = 1, brains = "idle" })` must answer `ok = true`, with participants `@player` and `@1`.
  2. Wait 10 s for Duels' damage grace.
  3. Stand 8-10 studs from the bot.
  4. Double-tap W and hold it, running at the bot.
  5. Click the bot once in reach (12 studs or less).
  6. Keep W held for at least 1.2 s after the click.
  7. Run SD and SW while W is still held, about 0.5 s and 1.0 s after the click. Then let go.
- **Read:** R1 (SINCE = before the run), SD, SW and RP.
- **Pass:**
  - hits has a row with mine = `true` at time t_h.
  - stance is `Sprint` before t_h and `Walk` by t_h + 0.3, with no `Sprint` row in (t_h, t_h + 1.0].
  - speed is 1.3 x the Walk speed before t_h (20.8 at 16), back at the Walk speed (16) by t_h + 0.3, and has no
    sprint-speed row in (t_h + 0.3, t_h + 1.0]. Read the Walk speed with SW before the run: a harness match without
    `meta` applies no class loadout, so expect 16.
  - SD reads `sprinting = false`, `current = "Walk"`, `attribute = "Walk"` and `speed` at the Walk speed.
  - Both SW reads give `Walk 16` (or Walk and the Walk speed you read).
  - RP damage has `{ attacker = "@player", victim = "@1", source = "melee" }`, with no `crit` key.

### Step D: C3, a falling crit with sparks and sound (the same Duels)

- **Do:**
  1. Run AL with `true` and discard the answer: this clears the log.
  2. Jump (Space) and click the bot on the way down, 0.37-0.55 s after the jump at g 115. The hit counts when you have been off the ground 0.1 s, fall faster than 3 studs/s, and are 0.5 studs or more under your peak.
  3. Repeat until RP shows a crit. Run DC within 0.6 s of the crit, then AL with `true` (read and clear).
  4. Then make one hit standing, at least 0.6 s later, and run AL with `false`.
  5. If the timing will not land: stand the bot next to a 3-block step (Bed Wars wool, Step F), walk off it and click on the way down. A 3-block drop deals 0.
- **Read:** RP; AL after the crit (`true`) and after the standing hit (`false`); R1 (hits, debris); DC.
- **Pass:**
  - RP damage has `{ attacker = "@player", victim = "@1", source = "melee", crit = true }`.
    - Its `dealt` is 1.5 times the standing hit's `dealt`, 1.50 +/- 0.01. The WoodSword's 20 becomes 30 on a bot with no armour.
  - AL after the crit has `keys.HitCrit` with a count of 1 or more (What is `2D` or `3D`). AL after the standing hit has no `HitCrit` key.
  - Sparks:
    - hits has a row with crit `true` at t_c.
    - debris has at least 6 rows (1 with reduced motion) in [t_c - 0.05, t_c + 0.25], with material `Neon` and colour `ffec96` (Config.Gameplay.Debris.CritColor 255, 236, 150; compare without case).
    - DC right after reads `... crit sparks` at 1 or more.
    - The standing hit adds no Neon row.
- **Close:** `H("stop", {})`.

### Step E: the Sky Wars cage release, then S1 and S2 (one Sky Wars match)

**E1. The cage-release jump (a feel note for Aiden, plus one pass line):**
- **Do:**
  1. `H("start", { mode = "SkyWars", bots = 1, brains = "idle" })`.
  2. From 4 s after the answer, press Space every 0.3 s until the "GO!" title. Then stop jumping.
- **Read:** R1 (titles: the `GO!` row is t_go; keys: Space; health) and RP (damage).
- **Record, not pass/fail:**
  - Did a jump within about 0.3 s of t_go end in `{ victim = "@player", source = "fall", dealt = 5 }`, with health going 100 -> 95?
  - build-movement #10 and critic #8 expect 5.
  - For Aiden's feel pass: if he dislikes it, `Fall.SpawnGraceSeconds` 6 (a data row) removes it.
- **Pass (that half is a check):** a release while standing gives no fall row. Its drop is 3 blocks, which deals 0.

**E2. S1, the island chest guarantee:**
- **Override:**
  - BotHarness `start` passes only Meta and ForcedRoles as match Data (BotHarness.luau handlers.start). So `Data.RefillAt` cannot be set for a match with the player in it, and the real times apply: 180 s and 330 s after StartedAt, where StartedAt = t_go - CageTime 5.
  - C170's Refill mark already proves the overridden 12 s and 24 s times with bots.
- **Do:**
  1. RP: note `@player`'s inventory and `attrs.Armor`.
  2. Walk to your island chest; PR must list it as `Open`, `enabled=true`, 10 studs or less.
  3. Hold E for 0.4 s (ChestHoldDuration is 0.25). Fallback transport, reported as such: the Client line `prompt:InputHoldBegin()`, `task.wait(0.4)`, `prompt:InputHoldEnd()` on that prompt.
- **Read:** RP, R1 (inv) and PR.
- **Pass:**
  - After the open, `@player`'s inventory holds a sword: `StoneSword` or `IronSword` (Items Kind "Sword").
  - It holds 32 or more of one block id, `Wood` or `Cobble`, summed over its slots.
  - `attrs.Armor` reads 0.25 or more (Chain 0.25, Iron 0.4).
  - None of the three was there before the open.
  - PR shows the chest `enabled=false`.

**E3. S2, the refill:**
- **Do:**
  1. Stay alive on your island; the bot is idle.
  2. Run R1 now and then during the wait.
  3. Mine your island tree's Log here for Step G while you wait.
- **Read:** R1 (refill, titles, inv) and PR.
- **Pass:**
  - The refill rows show `Refill in` lines counting down. The time is inside a font tag; read the m:ss.
  - titles has `{ "CHESTS REFILLED", "Every chest has new loot." }` at t_go + 175 +/- 1.5 s.
  - Right after it, the refill line reads about 2:30, counting to 330 s.
  - PR shows your chest `enabled=true` again, and a second hold-E opens it: a new inv row, with the guarantee again.
  - Optional: the second refill title comes at t_go + 325 +/- 1.5, and after it no `Refill in` line is sent.
- **Close:** `H("stop", {})`.

### Step F: a Bed Wars match (sprint hits, a crit, a fall, a void kill credited)

**Setup:** `H("start", { mode = "BedWars", bots = 1, brains = "idle" })`.

**F1. A sprint hit:**
- **Do:**
  1. On open floor, face the bot and run PB, so `@1` stands 3 studs ahead. Step back about 6 studs.
  2. Take RP for `@1`'s `pos` before the hit.
  3. Sprint (W W) and hit.
  4. 1.5 s later, take RP again.
  5. Then make the same hit walking, from the same spot.
- **Pass:**
  - RP damage has `{ attacker = "@player", victim = "@1", source = "melee" }`.
  - R1 stance is `Sprint` at the hit and `Walk` within 0.3 s after it.
  - `@1`'s flat travel is 12-19 studs (SPRINT_TRAVEL).
  - The walking hit's travel is 6-11 (KNOCK_BOT_TRAVEL), at least 4 studs less (SPRINT_MIN_EXTRA).

**F2. A crit:** as in Step D. The pass lines are Step D's.

**F3. A fall:**
- **Do:**
  1. Collect 4 or more Iron at your generator and buy Wool at your shop (BedWars shop row `wool`).
  2. Pillar up 5 wool blocks.
  3. Walk off without jumping.
- **Pass:**
  - RP damage has `{ victim = "@player", source = "fall" }`, with no `attacker` key and `dealt = 10`. That is 5 x floor(5 - 3 + 0.05).
  - R1 health drops by exactly 10.
  - A jump off the same pillar reads 15. A 3-block step-off gives no row.

**F4. A void kill, credited to you:**
- **Do:**
  1. Walk to your island's edge and face the void, on the last blocks.
  2. Run PB.
  3. After 1 s, RP must show `@1` with `alive = true`, its `pos.y` within 1 of yours. If it fell before you hit it, run PB again.
  4. Step back about 4 studs, then sprint-hit it toward the void.
- **Pass:**
  - Within 10 s (KillCreditWindow), RP deaths has `{ victim = "@1", killer = "@player", cause = "void" }`.
  - `@player`'s `kills` went up by 1.
- **Close:** `H("stop", {})`.

### Step G: C7, mining chips, the break burst, and cleanup

- **Where:** your Sky Wars island's tree Log, by fist or the IronAxe (Log has Hardness 2.0, so the break takes time), or a Wool block you placed in Bed Wars. If a block breaks at once, choose another.
- **Do:**
  1. Hold the left mouse button on the block.
  2. Run DC during the hold.
  3. Keep holding until it breaks.
  4. 1.2 s after the break, run DC again.
- **Read:** DC; R1 (breaks, debris); and the block's colour, Client: `return require(game:GetService("ReplicatedStorage").Shared.Blocks).Log.Color:ToHex()`. Blocks is pure data, so a chunk's own copy is fine.
- **Pass:**
  - DC during the hold reads 1 or more pieces. Expect about 8-10 in flight (ChipPieces 2 every ChipSeconds 0.15, Life 0.7), or 1-5 with reduced motion.
  - The debris rows of the hold are named `DebrisPiece`, with the block's colour hex (Log `664e30`).
  - breaks has `{ "Break", <blockId> }` at t_b, and debris has 10 or more rows (3 with reduced motion) in [t_b - 0.05, t_b + 0.25].
  - DC 1.2 s after the last piece reads `0 pieces`: parked pieces leave the folder.
- **Control:** none in this session (`Debris.Enabled` false would give no piece). Record "no control".

### Step H: the hub walk at gravity 115

**Context:**
- JumpHeight 4.3 with UseJumpPower false keeps the jump's height the same at any gravity. Only its airtime grows: from 0.419 s at 196.2 to 0.547 s at 115.
- So nothing more than 4.3 studs above a take-off becomes reachable. Only longer gaps do:

| Speed | Flat jump at 196.2 | Flat jump at 115 |
|---|---|---|
| Walk 16 | 6.70 studs | 8.75 studs |
| Sprint 20.8 | 8.71 studs | 11.38 studs |
| MaxSpeed 24 | 10.05 studs | 13.13 studs |

**Do:**
1. `H("stop", {})` if a match is open. Wait for the hub, then run 1.1 again: 115.
2. List the stations: `local out = {}; for _, c in workspace.Map:GetChildren() do table.insert(out, c.Name) end; table.sort(out); local s = {}; for _, d in workspace.Map:GetDescendants() do if d.Name == "StatueSlot" or d.Name == "Statue" then table.insert(s, d:GetFullName()) end end; return table.concat(out, ", ") .. " | statues: " .. table.concat(s, ", ")` (Client). architecture-hub.md names LockerBooth, CrateStage, ShopStall, UpgradesStall and LeaderboardRow. Use whatever names the place has now.
3. One standing jump on flat ground.
4. For each target, from the nearest surface you can stand on, make up to 3 sprint jumps (W W, then Space) at its top. Try gaps of 8.7-11.4 studs where the top is 4.3 studs or less above you. The targets:
   - the Locker's booth and counter;
   - the crates and the crate stage's roof;
   - the Shop and Upgrades stalls' counters and awnings;
   - the statues, their slots and podiums;
   - any roof next to a raised walkway;
   - the island's edge, toward the decor and the backdrop.
5. Run ON after each landing.

**Pass:**
- The standing jump: R1 states runs `Jumping` -> ... -> `Landed`, 0.50-0.60 s from Jumping to Landed (C4 by real input).
- Every ON reads `on=` a designed walk surface: floor, path, stairs, platform or island ground. It never reads:
  - a roof, an awning or a counter top;
  - a statue, StatueSlot or podium top;
  - a crate or a prop;
  - `nothing`, or anything outside the island's edge.
- R1 health never drops in the hub. The hub is not a match, so FallService does not sample it.

**A landing on a surface that is not part of the design:**
1. Only when no harness mark is running, set the control, Server: `workspace.Gravity = 196.2; return workspace.Gravity`. It must read 196.2.
2. Repeat the same take-off.
3. Then restore, Server: `workspace.Gravity = 115; return workspace.Gravity`. It must read 115.

This is a play-session property only; nothing is saved. If 196.2 reaches the spot too, it is v757's design: note it only. If only 115 does, report it as a LOW for world-builder, with the part path, the take-off position and both ON lines.

## 3. After the last step

- `H("stop", {})` if a match is open.
- Remove the recorder, Client: `local r = shared.W1Rec; if r then for _, c in r.conns do c:Disconnect() end; shared.W1Rec = nil end; return "W1Rec off"`.
- Stop the play session if you started it, and say `PLAY SESSION STOPPED: yes`.
- Leave DevPlayLock, GameplayPreview and Studio's Edit state as you found them.
- Report each step (A-H) as PASS, FAIL, NOT EXERCISED or RECORDED, with the reading that decided it and its recorder times. Also report the W processed value (Step A) and the cage-release result (E1) for Aiden.
