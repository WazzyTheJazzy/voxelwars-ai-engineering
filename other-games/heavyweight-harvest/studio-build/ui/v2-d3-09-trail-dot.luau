assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-09-trail-dot.luau (experience-designer, giant-pumpkin v2 drop 3, fixes from fresh eyes run 1 and blind play: W5, decision 53;
-- execute_luau, Edit). MODE "apply" builds the new template; MODE "undo" puts the Drop 1 template back exactly.
-- ReplicatedStorage.Assets.Props.TrailDot is the one template every trail clones (Client.Trail, up to Balance.Trail.MaxDots = 16 copies),
-- in both layouts. Measured in play (decision 53): today's 0.5-stud Neon #ffd27a cube draws near white and vanishes on the fair's
-- SmoothPlastic #c9a46a sand (the new walks, the green, the yards) at phone size; it shows only on the dark soil.
-- The new dot (prototyped side by side on sand, the lawn stripes and the soil at ClockTime 16.5, judged at phone pixel density):
--   * a warmer, bigger glow: a 0.7-stud Neon core in #ff8c1a, which Neon draws as a deep gold (today's #ffd27a draws as cream);
--   * a contrasting rim: an ink #4a2e1a collar round the core (1.0 x 0.12 x 1.0, 0.15 proud on each side, just under the core's middle), the
--     fair's ink outline, so the gold reads on bright sand and straw and among the gold flowers, and the glow carries it on dark soil.
-- One BasePart still (a UnionOperation, UsePartColor false, Neon), so the client-local part count is unchanged (16 dots = 16 parts) and
-- Trail's code works as it is: it clones the template, sets Anchored/CanCollide/CanQuery/CanTouch, places each copy by Position (the union's
-- centre), lifts it by HoverStuds + Size.Y / 2 (bottom 0.5 over the floor, top 1.2), attaches TrailSparkle at its centre and pops it by Size x 2.
-- RenderFidelity Precise keeps the collar at range; CastShadow false as before; no script change.
-- UnionAsync needs its parts in the DataModel: they are built in Workspace.XD3_TrailDotBuild (not under Map) and that folder goes.
local MODE = "apply" -- "apply" | "undo"

local props = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("Props")
local old = props:FindFirstChild("TrailDot")
assert(old and old:IsA("BasePart"), "no Assets.Props.TrailDot")

local function inert(p: BasePart)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
end

if MODE == "undo" then
	-- the Drop 1 template (world/v2-05-props.luau: one 0.5-stud Neon cube Part, #ffd27a, its base at y 0)
	local d = Instance.new("Part")
	d.Name = "TrailDot"
	d.Shape = Enum.PartType.Block
	d.Size = Vector3.new(0.5, 0.5, 0.5)
	d.Color = Color3.fromHex("#ffd27a")
	d.Material = Enum.Material.Neon
	d.TopSurface = Enum.SurfaceType.Smooth
	d.BottomSurface = Enum.SurfaceType.Smooth
	inert(d)
	d.CFrame = CFrame.new(0, 0.25, 0)
	old:Destroy()
	d.Parent = props
	return string.format("v2-d3-09-trail-dot undo: %s %s size %s colour #%s", d:GetFullName(), d.ClassName, tostring(d.Size), d.Color:ToHex())
end

assert(MODE == "apply", "unknown MODE " .. tostring(MODE))
assert(old:GetAttribute("Look") == nil, "the new TrailDot is already in place")
local CORE, INK = Color3.fromHex("#ff8c1a"), Color3.fromHex("#4a2e1a")
local CORE_SIZE, RIM_OUTER, RIM_THICK, RIM_DROP = 0.7, 1.0, 0.12, 0.05
local build = Instance.new("Folder")
build.Name = "XD3_TrailDotBuild"
build.Parent = workspace
local function box(name: string, color: Color3, size: Vector3, offset: Vector3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Size = size
	inert(p)
	p.CFrame = CFrame.new(0, -400, 0) + offset
	p.Parent = build
	return p
end
local side = (RIM_OUTER - CORE_SIZE) / 2
local y = -RIM_DROP
local core = box("Core", CORE, Vector3.new(CORE_SIZE, CORE_SIZE, CORE_SIZE), Vector3.zero)
local rim = {
	box("RimNorth", INK, Vector3.new(RIM_OUTER, RIM_THICK, side), Vector3.new(0, y, -(CORE_SIZE + side) / 2)),
	box("RimSouth", INK, Vector3.new(RIM_OUTER, RIM_THICK, side), Vector3.new(0, y, (CORE_SIZE + side) / 2)),
	box("RimEast", INK, Vector3.new(side, RIM_THICK, CORE_SIZE), Vector3.new((CORE_SIZE + side) / 2, y, 0)),
	box("RimWest", INK, Vector3.new(side, RIM_THICK, CORE_SIZE), Vector3.new(-(CORE_SIZE + side) / 2, y, 0)),
}
local ok, union = pcall(function()
	return core:UnionAsync(rim, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
end)
if not ok or union == nil then
	build:Destroy()
	error("UnionAsync failed: " .. tostring(union))
end
union.Name = "TrailDot"
union.UsePartColor = false
union.Material = Enum.Material.Neon
inert(union)
union.CFrame = CFrame.new(0, union.Size.Y / 2, 0) -- stored with its base at y 0, as the Drop 1 template was; Trail places every copy itself
union:SetAttribute("Look", "a 0.7 Neon core #ff8c1a with an ink #4a2e1a collar (W5, v2-d3-09)")
union:SetAttribute("Use", "the trail: Client.Trail clones it (Balance.Trail.MaxDots) and places each copy itself")
old:Destroy()
union.Parent = props
build:Destroy()
return string.format("v2-d3-09-trail-dot apply: %s %s size %s, centre %s, material %s, UsePartColor %s, build folder gone %s", union:GetFullName(),
	union.ClassName, tostring(union.Size), tostring(union.Position), union.Material.Name, tostring(union.UsePartColor),
	tostring(workspace:FindFirstChild("XD3_TrailDotBuild") == nil))
