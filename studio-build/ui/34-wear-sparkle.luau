-- 34-wear-sparkle.luau (VoxelWars Release 2 "Wardrobe", R2-S10-FEEL step A3; experience-designer art session, 2026-11-14).
-- Adds ReplicatedStorage.Assets.Fx.WearSparkle: the dressing room's Epic-and-up try-on sparkle (W0 spec section 8;
-- reports/v1/roblox-architect-wardrobe-feel.md Part 1 and decision 4). Run in Studio with execute_luau (datamodel Edit).
-- Standalone, no requires. Idempotent: it replaces only its own child of Assets.Fx and never rebuilds ui/07's folder.
-- ui/07-fx.luau DESTROYS and rebuilds Assets.Fx, so after any re-run of 07 run this chunk again.
--
-- Template (ui/07's convention): an Attachment `WearSparkle` (Kind "Burst", Note) holding one ParticleEmitter `Spark` with
-- Enabled false, Rate 0 and an EmitCount attribute. WardrobeStage.Sparkle (A4) clones the EMITTER into one anchored holder
-- Part `WearSparkleBox` sized to the worn item's bounding box x Pad (1.15): Shape Box, ShapeStyle Surface and ShapeInOut
-- Outward then take the holder's size, so the sparks are born on a box round the item and drift outward (an emitter under
-- an Attachment would ignore Shape and emit from a point). The room tints Color with the rarity (Meta.Rarities colour, or
-- Theme.RarityGradients.Mythic) and calls :Emit(n): Epic 10, Legendary 12, Mythic 14, half on low-end; EmitCount 12 is the
-- fallback. Colour is white here on purpose.
-- Look: small four-point engine sparkles (rbxasset://textures/particles/sparkles_main.dds, already used by 2a's room burst
-- and ui/07, so no upload), 0.8-1.2 s life, size 0 -> 0.5 -> 0 with a soft fade in the last 40%, Drag 3 so they drift only
-- about half a stud, LightEmission 1 and LightInfluence 0 so they glow evenly in the candle-lit room. One burst, never a
-- strobe (Theme.Fx.MaxFlashesPerSecond 3); at most 14 per burst, well under the 40 cap.
-- Inert until code clones it: nothing reads Assets.Fx.WearSparkle today, and only Controllers.Wardrobe's stage (off live,
-- decision 14) will. HubFx and RewardFx read Fx templates by exact name only.
-- FEEL fix round 1 (2026-11-15, Game Master, from experience-designer-feel-f3.md #3): at 0.22 and 0.5-0.8 s the Epic-and-up
-- sparks read smaller and fainter than the below-Epic room burst (size up to 0.5, 1-1.6 s), so rarity looked inverted.
-- Now size 0 -> 0.5 -> 0 and 0.8-1.2 s life; count and colour are unchanged, and the room tints that burst neutral (code).
-- Returns "WearSparkle 1 emitter" plus a read-back of the emitter. Rollback: ReplicatedStorage.Assets.Fx.WearSparkle:Destroy().
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, "34-wear-sparkle: wrong place")
assert(
	game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),
	"34-wear-sparkle: run in Studio, in Edit mode"
)

local RS = game:GetService("ReplicatedStorage")
local assets = RS:FindFirstChild("Assets")
local fx = assets and assets:FindFirstChild("Fx")
assert(fx and fx:IsA("Folder"), "34-wear-sparkle: ReplicatedStorage.Assets.Fx missing (run ui/07-fx.luau first)")

local NAME = "WearSparkle"
local template = Instance.new("Attachment")
template.Name = NAME
template:SetAttribute("Kind", "Burst")
template:SetAttribute("Note", "Dressing room try-on, Epic and up: clone Spark into a box holder round the item, tint, :Emit(n)")

local spark = Instance.new("ParticleEmitter")
spark.Name = "Spark"
spark.Enabled = false
spark.Rate = 0
spark.Texture = "rbxasset://textures/particles/sparkles_main.dds"
spark.Shape = Enum.ParticleEmitterShape.Box
spark.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
spark.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
spark.Lifetime = NumberRange.new(0.8, 1.2)
spark.Speed = NumberRange.new(1, 2.5)
spark.Drag = 3
spark.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.3, 0.5),
	NumberSequenceKeypoint.new(1, 0),
})
spark.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.6, 0),
	NumberSequenceKeypoint.new(1, 1),
})
spark.Color = ColorSequence.new(Color3.new(1, 1, 1))
spark.LightEmission = 1
spark.LightInfluence = 0
spark.Rotation = NumberRange.new(0, 0)
spark.RotSpeed = NumberRange.new(0, 0)
spark.LockedToPart = false
spark:SetAttribute("EmitCount", 12)
spark.Parent = template

local old = fx:FindFirstChild(NAME)
if old then
	old:Destroy()
end
template.Parent = fx

-- read back
local emitters = 0
for _, d in template:GetDescendants() do
	if d:IsA("ParticleEmitter") then
		emitters += 1
	end
end
local e = template:FindFirstChild("Spark") :: ParticleEmitter
local peak = 0
for _, key in e.Size.Keypoints do
	peak = math.max(peak, key.Value)
end
return string.format("%s %d emitter", NAME, emitters)
	.. string.format(
		" (Shape %s/%s/%s, Lifetime %.1f-%.1f, Size peak %.2f, Speed %.1f-%.1f, Drag %d, Enabled %s, Rate %d, EmitCount %s, Fx templates %d)",
		e.Shape.Name, e.ShapeStyle.Name, e.ShapeInOut.Name, e.Lifetime.Min, e.Lifetime.Max, peak, e.Speed.Min, e.Speed.Max,
		e.Drag, tostring(e.Enabled), e.Rate, tostring(e:GetAttribute("EmitCount")), #fx:GetChildren()
	)
