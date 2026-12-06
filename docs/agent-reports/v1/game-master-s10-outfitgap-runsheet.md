# R2-S10-OUTFITGAP: Studio run sheet

Run this only when Studio is free: no game in front, display awake, lock taken. Re-list `studio_id` before every step,
because a Team Create drop at play start can change it.

Prepared files are in this folder:
- `base/`: the mirror copies.
- `new/`: the target Sources.
- `edits/<Name>.edits.json`: the multi_edit lists, applied in order; each old_string is unique at its turn.

Each script, with its base and new bytes and djb2:

| # | Script | Base bytes | Base djb2 | New bytes | New djb2 |
|---|---|---|---|---|---|
| 1 | game.ReplicatedStorage.Shared.Theme | 75422 | 4294732898 | 75538 | 2277711711 |
| 2 | game.ReplicatedStorage.Shared.SkinLayout | 4222 | 1395857246 | 5353 | 133498875 |
| 3 | game.StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer | 75088 | 1514181348 | 75530 | 602696350 |
| 4 | game.StarterPlayer.StarterPlayerScripts.Controllers.CharacterSkin | 11797 | 2108243804 | 15312 | 1246779321 |
| 5 | game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage | 41061 | 1856876967 | 41215 | 2138928853 |
| 6 | game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe | 80191 | 1307669371 | 81972 | 541958523 |

The hash check, as an `execute_luau` chunk in Edit. It reads Source and changes nothing:

```lua
local function djb2(s: string): number
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 4294967296
	end
	return h
end
local out = {}
for _, path in {
	"ReplicatedStorage.Shared.Theme", "ReplicatedStorage.Shared.SkinLayout",
	"StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer",
	"StarterPlayer.StarterPlayerScripts.Controllers.CharacterSkin",
	"StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage",
	"StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe",
} do
	local inst: Instance = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = inst:FindFirstChild(name) :: Instance
	end
	local src = (inst :: any).Source
	table.insert(out, string.format("%s %d %d", path, #src, djb2(src)))
end
return table.concat(out, "\n")
```

## 1. Confirm the cause first (play, Client, before any write)

Start the session as W1 did (`t152Begin { stills = true }`); the local character wears Outfit_Knight_SquiresGambeson.
Then run this Client chunk:

```lua
local c = game:GetService("Players").LocalPlayer.Character
local hidden = 0
for _, t in c.Torso:GetChildren() do
	if t:IsA("Texture") and t.Name == "VW_Skin"
		and (t.Face == Enum.NormalId.Left or t.Face == Enum.NormalId.Right or t.Face == Enum.NormalId.Back) then
		t.Transparency = 1
		hidden += 1
	end
end
return string.format("outfit=%s hidden=%d", tostring(c:FindFirstChild("Cosmetic_Outfit") ~= nil), hidden)
```

Expect `outfit=true hidden=3`, or 6 if a Band is on. Take a rear three-quarter still at once (w7 framing). Then judge it:
- **Garment colour** where the cyan was: the cause is confirmed. Go on to step 2.
- **Plain cyan** (the bare Torso part is SHIRT #00A8A8): STOP and do not apply. Check the MeshPart Size against
  MeshSize, and the CFrame against world/46:547-548.

Finish with `t152End`, stop play, and confirm the Edit datamodel.

## 2. Hash-check each base (Edit)

Run the hash chunk. All six must equal the Base columns. If any differs, STOP: Studio no longer equals the mirror,
so the edit lists may not apply.

## 3. Apply in this order (Edit)

Theme, SkinLayout, AnimationPlayer, CharacterSkin, WardrobeStage, WardrobeProbe. Use `multi_edit` with each
`edits/<Name>.edits.json`, `datamodel_type "Edit"`.

Theme must go first: AnimationPlayer writes the Culled attribute name, which is nil without the new Theme row.
CharacterSkin and WardrobeProbe have 3 or more edits each. Writing the full `new/<Name>.luau` through execute_luau
instead (`[=[ ]=]` is safe in all six) lands the same bytes.

## 4. Read back (Edit)

- Run the hash chunk again: all six must equal the New columns.
- `script_read` the last 10 lines of CharacterSkin and WardrobeProbe.
- `get_console_output` must be clean.

## 5. Mirror and mirror-gate (Edit)

- Dump and write the mirror into T-Interactive/games/voxelwars/src-mirror the usual way.
- The six mirrored files must equal `new/` byte for byte.
- `node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/voxelwars` must PASS with 0 findings. The
  dry run on a scratch copy did.

## 6. In play (Client unless noted)

Start with `t152Begin { stills = true }`. It puts the local rig and a WearProbe rig in the Knight outfit.

### C. Face reading

Run on the local character, then on workspace.CurrentCamera.WardrobeClone in the room:

```lua
local root = game:GetService("Players").LocalPlayer.Character
local rows = {}
for _, name in { "Head", "Torso", "Right Arm", "Left Arm", "Right Leg", "Left Leg" } do
	local faces = {}
	for _, t in root[name]:GetChildren() do
		if t:IsA("Texture") and t.Name == "VW_Skin" then
			table.insert(faces, t.Face.Name .. t.ZIndex)
		end
	end
	table.sort(faces)
	table.insert(rows, name .. "=" .. table.concat(faces, ","))
end
return (if root:FindFirstChild("Cosmetic_Outfit") then "outfit | " else "none | ") .. table.concat(rows, " | ")
```

With the outfit on, expect:
- Torso= (empty)
- Right Arm=Back1,Bottom1,Front1,Right1
- Left Arm=Back1,Bottom1,Front1,Left1
- Right Leg=Bottom1 and Left Leg=Bottom1
- Head unchanged
- 16 fewer Skin Textures in total: CharacterSkin.Count 21 instead of 37, or 19 under a hat that hides hair.

Controls:
- Wear Outfit "" (metaGrant wear): every face is back and the count returns exactly to the pre-outfit number.
- Re-wear the outfit: the pattern comes back.
- LoadCharacter: the pattern appears once on the new character, with no repeated face/ZIndex entry.
- In the room, try on Outfit_Tank_BulwarkBrigandine, then the default, then toggle the match look, and read the
  WardrobeClone each time: the pattern, then all faces, then the pattern.

### D. Phone cull through WardrobeProbe

Client:

```lua
return game.Players.LocalPlayer.PlayerScripts.Controllers.WardrobeProbe.Run:Invoke("C152Cull")
```

Expect:
- `ok` true.
- `real.skin.far` 4 or more, with `real.culled.far` true.
- `real.skin.near` 0, with no `culled.near`.
- `real.skin.localRig` 0, with no `culled.localRig`.
- `control.failed` true; `control.skin` 0 with no `control.culled`.

The reading uses the live UIKit and resets `_SetPhone` and the camera itself. Then, as Server, hand the string to the
harness: `call:Invoke("clientEvidence", { id = "C152Cull", json = <that string> })`. `t152Tally` should now show Cull
passed with its control failed. WearHarnessMarks judges only `ok` and `control.failed`, so it needs no change.

### E. Streamed pieces on the WearProbe rig

Client, with Studio in front and the camera within about 30 studs of the probe rig. All changes are client-local; the
pieces are put back.

```lua
local rig
for _, m in workspace:GetChildren() do
	local o = if m:IsA("Model") and m:GetAttribute("WearProbe") == true then m:FindFirstChild("Cosmetic_Outfit") else nil
	if o and o:GetAttribute("KitKey") == "Outfit_Knight_SquiresGambeson" then
		rig = m
		break
	end
end
assert(rig, "no WearProbe rig in the Knight outfit: t152Begin")
local outfit = rig.Cosmetic_Outfit
local function count(partName: string): number
	local n = 0
	for _, t in rig[partName]:GetChildren() do
		if t:IsA("Texture") and t.Name == "VW_Skin" then
			n += 1
		end
	end
	return n
end
local function repaint() -- one deferred rebuild through CharacterSkin's own watched attribute, value unchanged
	local was = rig:GetAttribute("TeamColor")
	rig:SetAttribute("TeamColor", Color3.new(1, 1, 1))
	rig:SetAttribute("TeamColor", was)
end
local head, before = count("Head"), count("Torso")
local stash = {}
for _, d in outfit:GetDescendants() do
	if d:IsA("BasePart") and d:GetAttribute("KitPart") ~= nil then
		table.insert(stash, { d, d.Parent })
	end
end
for _, s in stash do
	s[1].Parent = nil
end
repaint()
task.wait(0.5)
local streaming = count("Torso")
for _, s in stash do
	s[1].Parent = s[2]
end
task.wait(0.5)
return string.format("head=%d pieces=%d before=%d streaming=%d arrived=%d", head, #stash, before, streaming, count("Torso"))
```

Expect `head` above 0 (the rig is painted) and `pieces` at least 5. The three Torso readings:
- `before` 0: the outfit is worn.
- `streaming` 4: no pieces yet, so nothing is skipped.
- `arrived` 0: the outfit's DescendantAdded repainted it, and nothing else did.

### F. Stills

- A rear three-quarter walking in the hub plaza (w7 framing) in the Scout and the Tank outfits.
- The room Back shot of Outfit_Tank_BulwarkBrigandine (compare w3-...-back.jpg).
- The Knight front (w3-Outfit_Knight_SquiresGambeson-front.jpg), for the line between the legs.
- An outfit wearer at about 100 studs on PC, to check whether the +0.003 right torso side z-fights the bare cyan
  Torso at 80-130 studs.

What to expect:
- No cyan on the torso sides or arm tops, and no blue line between the legs.
- Allowed residual: a line of 0.01 stud or less at each sleeve's front and back inner edge.
- Expected plain skin tone on the inner hand below the cuff.

Finish with `t152End`, stop play, release the lock, and confirm the end state in Edit: 146 scripts equal the mirror,
no strays, no Dev* attribute.
