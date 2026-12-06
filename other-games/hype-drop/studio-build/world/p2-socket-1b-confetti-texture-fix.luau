-- HYPE DROP Phase 2 socketing, chunk 1b: patch for chunk 1. An empty ParticleEmitter.Texture renders NOTHING in the Studio viewport (tested with a
-- held-camera capture: sparkles/smoke emitters showed, the Texture "" confetti did not). The built-in square particle is
-- rbxasset://textures/particles/SquareParticle.png (it ships in content/textures/particles next to sparkles_main.dds and smoke_main.dds).
-- Chunk 1 (p2-socket-1-lightbars-haze-confetti.luau) now carries the fix too; this patch brings an already-built place to the same state.
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"

local n = 0
for _, home in ipairs({ ServerStorage.Templates.Gear, ReplicatedStorage.Assets.GearPreview }) do
	local model = home:FindFirstChild("confetti")
	assert(model, "confetti template missing in " .. home:GetFullName())
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("ParticleEmitter") and d.Name == "Fx_Confetti" then
			d.Texture = SQUARE
			n += 1
		end
	end
end
return "Fx_Confetti emitters patched: " .. n .. " (expected 4: two cannons in the template and in the preview copy)"
