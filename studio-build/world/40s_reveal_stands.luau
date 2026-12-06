-- 40s_reveal_stands.luau (VoxelWars Release 2 "Wardrobe", R2-S10-FEEL step A3; experience-designer art session, 2026-11-14).
-- Builds ReplicatedStorage.Assets.RevealStands: the chest reveal's head stand, coat hanger and mannequin base
-- (reports/v1/roblox-architect-wardrobe-feel.md Part 3, decisions 9 and 10). Run in Studio with execute_luau (datamodel Edit).
-- Plain Instance calls, no requires. Idempotent: it destroys and rebuilds only its own Folder. Builds nothing in Workspace.
--
-- Inert until code clones it: nothing reads Assets.RevealStands today, and ChestCutscene's buildStand (A4) reads it only with
-- KitAssets.Enabled() and a resolving Wear.Template (decision 14). The folder is a sibling of Assets.Vault, not inside it, so
-- the Vault scene is unchanged. No script, attribute, tag, Sound, light, emitter, texture, mesh or Neon.
--
-- Frames. Each Model's PrimaryPart is an invisible `Anchor` (PivotOffset identity) and its stored WorldPivot is the Anchor
-- too (the pivot stays the Anchor if code clears PrimaryPart), so GetPivot() = Anchor, and every Post stands on the Anchor's
-- vertical axis: the reveal's one turn is about the post. Sizes are in rig studs (scale 1); ChestCutscene
-- ScaleTo()s a clone by the item's fit (about 1.5 for a hat, 1.06 for a cape, 0.7 for an outfit) and PivotTos the Anchor onto
-- the worn pose. The Anchor frame is the rig part's frame: the rig faces -Z, so its back is +Z (Meta.Cosmetics.CapeJointC0
-- (0, 1.125, 0.47) is the top-back of the torso).
--   HeadStand      Anchor = the rig Head box 1.5 x 1.5 x 1.5; the hat seat is Anchor * AttachOffset (0, 0.75, 0), the top of
--                  HeadForm. HeadForm sits 0.05 inside the head box at the sides, so a hat made for the 1.5 head never shares a
--                  face with it. Below it: a gold-dark band, a neck, a gold collar, the post with two bands.
--   CapeHanger     Anchor = the rig Torso box 1.5 x 2.25 x 0.75. A brass Bar runs across the box's top back (under the cape's
--                  collar, in front of its rows at z 0.47; a wooden bar vanished against the vault door in the empty stills),
--                  gold end caps inside the cape's 1.875 width, a gold-dark hub joining the bar to the post, and a three-block
--                  gold Hook (Hook, Hook_Bend, Hook_Tip) at most 0.5625 above the box top (3 rig pixels).
--   MannequinBase  Anchor = the plate's top centre, where the class mannequin's feet stand (RigPreview's rig is the mannequin;
--                  it has no saved model). A gold Plate 1.6 x 0.2 x 1.0 on the post.
-- Every Post is 0.4 x 12 x 0.4 rig studs: scaled by the fit it always reaches into the chest body or under the Vault floor.
-- No two faces of one stand share a plane (bands and caps stand 0.02-0.05 proud, joints overlap), because Cam_Crane and Cam_End
-- sit at y <= 3 and look up at the undersides.
-- Block look = the MaterialVariants the Vault uses (world/40_vault.luau KIND): VW_Planks in the Vault's wood tints and
-- VW_Quartz tinted the hub's golds (#FFC83D, and #B8923A for bands and brass). Every BasePart: Anchored; CanCollide,
-- CanQuery, CanTouch false; CastShadow false; Smooth surfaces. Budget: HeadStand 8, CapeHanger 9, MannequinBase 3 parts
-- (12 triangles each).
--
-- Returns "stands 3, parts <n>, digest <djb2>" plus the per-model counts and problems. The digest is djb2 (h = 5381;
-- h = (h * 33 + byte) % 2^32, 8 hex digits) of the canonical text of every part (model, name, class, size, CFrame in its
-- Anchor's frame to 3 decimals, colour, material, variant, transparency, flags), models and parts in name order: a re-run
-- gives the same digest, and a changed stand gives a new one. Rollback: ReplicatedStorage.Assets.RevealStands:Destroy().
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, "40s_reveal_stands: wrong place")
assert(
	game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),
	"40s_reveal_stands: run in Studio, in Edit mode"
)

local RS = game:GetService("ReplicatedStorage")
local MS = game:GetService("MaterialService")
local M = Enum.Material

local FOLDER = "RevealStands"
local GOLD, GOLD_D = "#FFC83D", "#B8923A" -- the hub's two golds (as world/40_vault.luau)
-- The head form is a lighter wood than any Vault crate so it reads against the dark vault door behind it (Cam_End);
-- the neck and the posts are the Vault's shelf-board and shelf-post wood.
local WOOD_FORM, WOOD_MID, WOOD_POST = "#C8A06A", "#8A6440", "#7A5636"
local KIND = {
	planks = { M.WoodPlanks, "VW_Planks" },
	quartz = { M.Marble, "VW_Quartz" },
}
local LIMITS = { HeadStand = 8, CapeHanger = 10, MannequinBase = 3 }

-- Each row: name, size, centre (in the Anchor's frame), kind, hex. The first row is the Anchor (hidden).
local STANDS = {
	HeadStand = {
		{ "Anchor", Vector3.new(1.5, 1.5, 1.5), Vector3.new(0, 0, 0) },
		{ "HeadForm", Vector3.new(1.4, 1.4, 1.4), Vector3.new(0, 0.05, 0), "planks", WOOD_FORM }, -- y -0.65..0.75 (the seat)
		{ "Trim_1", Vector3.new(1.44, 0.12, 1.44), Vector3.new(0, -0.62, 0), "quartz", GOLD_D }, -- thin band, y -0.68..-0.56
		{ "Neck", Vector3.new(0.6, 0.4, 0.6), Vector3.new(0, -0.86, 0), "planks", WOOD_MID }, -- y -1.06..-0.66
		{ "Collar", Vector3.new(1.3, 0.26, 0.86), Vector3.new(0, -1.16, 0), "quartz", GOLD }, -- shoulders, y -1.29..-1.03
		{ "Post", Vector3.new(0.4, 12, 0.4), Vector3.new(0, -7.25, 0), "planks", WOOD_POST }, -- top -1.25, inside the collar
		{ "Trim_2", Vector3.new(0.56, 0.14, 0.56), Vector3.new(0, -1.5, 0), "quartz", GOLD_D },
		{ "Trim_3", Vector3.new(0.56, 0.14, 0.56), Vector3.new(0, -1.95, 0), "quartz", GOLD_D },
	},
	CapeHanger = {
		{ "Anchor", Vector3.new(1.5, 2.25, 0.75), Vector3.new(0, 0, 0) },
		{ "Bar", Vector3.new(1.5, 0.18, 0.18), Vector3.new(0, 0.97, 0.27), "quartz", GOLD_D }, -- top back, z 0.18..0.36
		{ "Trim_1", Vector3.new(0.16, 0.24, 0.24), Vector3.new(-0.82, 0.97, 0.27), "quartz", GOLD }, -- end caps, x to +-0.9
		{ "Trim_2", Vector3.new(0.16, 0.24, 0.24), Vector3.new(0.82, 0.97, 0.27), "quartz", GOLD },
		{ "Trim_3", Vector3.new(0.5, 0.3, 0.66), Vector3.new(0, 0.97, 0.07), "quartz", GOLD_D }, -- hub, bar to post
		{ "Post", Vector3.new(0.4, 12, 0.4), Vector3.new(0, -5.15, 0), "planks", WOOD_POST }, -- top 0.85, inside the hub
		{ "Hook", Vector3.new(0.12, 0.49, 0.12), Vector3.new(0, 1.355, 0.27), "quartz", GOLD }, -- stem, y 1.11..1.60
		{ "Hook_Bend", Vector3.new(0.36, 0.11, 0.12), Vector3.new(0.12, 1.6325, 0.27), "quartz", GOLD }, -- top 1.6875
		{ "Hook_Tip", Vector3.new(0.12, 0.16, 0.12), Vector3.new(0.24, 1.52, 0.27), "quartz", GOLD },
	},
	MannequinBase = {
		{ "Anchor", Vector3.new(0.2, 0.2, 0.2), Vector3.new(0, 0, 0) }, -- the mannequin's feet
		{ "Plate", Vector3.new(1.6, 0.2, 1.0), Vector3.new(0, -0.1, 0), "quartz", GOLD }, -- top at the feet
		{ "Post", Vector3.new(0.4, 12, 0.4), Vector3.new(0, -6.1, 0), "planks", WOOD_POST }, -- top inside the plate
	},
}
local ORDER = { "CapeHanger", "HeadStand", "MannequinBase" } -- name order (the digest's order)

local function makePart(model: Model, row: { any }): Part
	local p = Instance.new("Part")
	p.Name = row[1]
	p.Size = row[2]
	p.CFrame = CFrame.new(row[3])
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local k = KIND[row[4] or ""]
	if k then
		p.Material = k[1]
		if MS:FindFirstChild(k[2]) then
			p.MaterialVariant = k[2]
		end
		p.Color = Color3.fromHex(row[5])
	else -- the Anchor
		p.Material = M.SmoothPlastic
		p.Color = Color3.fromHex("#FFFFFF")
		p.Transparency = 1
	end
	p.Parent = model
	return p
end

local folder = Instance.new("Folder")
folder.Name = FOLDER
for _, name in ORDER do
	local model = Instance.new("Model")
	model.Name = name
	local anchor: Part? = nil
	for _, row in STANDS[name] do
		local p = makePart(model, row)
		if row[1] == "Anchor" then
			anchor = p
		end
	end
	-- the stored WorldPivot first (it stays the pivot if code ever clears PrimaryPart), then PrimaryPart
	model.WorldPivot = (anchor :: Part).CFrame
	model.PrimaryPart = anchor
	model.Parent = folder
end

local assets = RS:FindFirstChild("Assets")
assert(assets and assets:FindFirstChild("Vault"), "40s_reveal_stands: ReplicatedStorage.Assets.Vault missing (run world/40 first)")
local old = assets:FindFirstChild(FOLDER)
if old then
	old:Destroy()
end
folder.Parent = assets

-- read back: counts, flags, pivots, the digest ---------------------------------------------------------------------------
local problems: { string } = {}
local function r3(n: number): string
	local s = string.format("%.3f", n)
	return if s == "-0.000" then "0.000" else s
end
local function v3(v: Vector3): string
	return r3(v.X) .. "," .. r3(v.Y) .. "," .. r3(v.Z)
end
local lines: { string } = {}
local total = 0
local counts: { string } = {}
for _, name in ORDER do
	local model = folder:FindFirstChild(name) :: Model
	local anchor = model.PrimaryPart
	if not anchor or anchor.Name ~= "Anchor" or anchor.Transparency ~= 1 then
		table.insert(problems, name .. ": PrimaryPart is not a hidden Anchor")
		continue
	end
	if (model:GetPivot().Position - anchor.Position).Magnitude > 1e-6 or (model.WorldPivot.Position - anchor.Position).Magnitude > 1e-6 then
		table.insert(problems, name .. ": WorldPivot is not the Anchor")
	end
	local parts: { BasePart } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		else
			table.insert(problems, name .. ": stray " .. d.ClassName .. " " .. d.Name)
		end
	end
	table.sort(parts, function(a, b)
		return a.Name < b.Name
	end)
	total += #parts
	table.insert(counts, name .. " " .. #parts)
	if #parts > LIMITS[name] then
		table.insert(problems, string.format("%s: %d parts > %d", name, #parts, LIMITS[name]))
	end
	local post = model:FindFirstChild("Post")
	if not post or math.abs(post.Position.X - anchor.Position.X) > 1e-6 or math.abs(post.Position.Z - anchor.Position.Z) > 1e-6 then
		table.insert(problems, name .. ": Post is not on the Anchor's vertical axis")
	end
	for _, p in parts do
		if not (p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow) then
			table.insert(problems, name .. "." .. p.Name .. ": flags")
		end
		if p.Material == M.Neon or p.ClassName ~= "Part" or next(p:GetAttributes()) ~= nil then
			table.insert(problems, name .. "." .. p.Name .. ": Neon, not a Part, or an attribute")
		end
		if p.Name ~= "Anchor" and p.MaterialVariant == "" then
			table.insert(problems, name .. "." .. p.Name .. ": no MaterialVariant")
		end
		local rel = anchor.CFrame:ToObjectSpace(p.CFrame)
		local _, _, _, a, b, c, d, e, f, g, h, i = rel:GetComponents()
		table.insert(lines, table.concat({
			name, p.Name, p.ClassName, v3(p.Size), v3(rel.Position),
			table.concat({ r3(a), r3(b), r3(c), r3(d), r3(e), r3(f), r3(g), r3(h), r3(i) }, ","),
			p.Color:ToHex(), p.Material.Name, p.MaterialVariant, r3(p.Transparency),
			tostring(p.Anchored), tostring(p.CanCollide), tostring(p.CanQuery), tostring(p.CanTouch), tostring(p.CastShadow),
		}, "|"))
	end
end
local text = table.concat(lines, "\n")
local hash = 5381
for index = 1, #text do
	hash = (hash * 33 + string.byte(text, index)) % 4294967296
end
return string.format("stands %d, parts %d, digest %08x", #folder:GetChildren(), total, hash)
	.. string.format(" (%s; problems: %s)", table.concat(counts, ", "), if #problems == 0 then "none" else table.concat(problems, "; "))
