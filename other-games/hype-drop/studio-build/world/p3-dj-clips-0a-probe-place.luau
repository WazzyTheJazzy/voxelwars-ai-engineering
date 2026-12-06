assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, probe 0a (read-only, run once before any write): the anim store, a prior rig, the deck template geometry.
local SS = game:GetService("ServerStorage")
local out = {}
local function p(s) table.insert(out, s) end
p("GameId=" .. game.GameId .. " PlaceId=" .. game.PlaceId)
p("Workspace.DJ_R15Rig exists: " .. tostring(workspace:FindFirstChild("DJ_R15Rig") ~= nil))
local saves = SS:FindFirstChild("RBX_ANIMSAVES")
p("RBX_ANIMSAVES: " .. (saves and saves.ClassName or "MISSING"))
if saves then
	for _, ov in saves:GetChildren() do
		local v = ov:IsA("ObjectValue") and ov.Value
		p("  " .. ov.ClassName .. " '" .. ov.Name .. "' Value=" .. (v and v:GetFullName() or "nil"))
		for _, k in ov:GetChildren() do
			local nk, maxT = 0, 0
			for _, kf in k:GetChildren() do
				if kf:IsA("Keyframe") then nk += 1; maxT = math.max(maxT, kf.Time) end
			end
			p(string.format("    %s '%s' Loop=%s Priority=%s keyframes=%d len=%.3f", k.ClassName, k.Name,
				tostring(k:IsA("KeyframeSequence") and k.Loop), tostring(k:IsA("KeyframeSequence") and k.Priority), nk, maxT))
		end
	end
end
local sanim = SS:FindFirstChild("AnimSaves")
p("ServerStorage.AnimSaves: " .. (sanim and sanim.ClassName or "absent"))
-- deck template geometry relative to its pivot (placed at (cx, 4, -24.5))
local deck = SS:FindFirstChild("Templates") and SS.Templates:FindFirstChild("Booth") and SS.Templates.Booth:FindFirstChild("DJDeck")
if deck then
	local piv = deck:GetPivot()
	p("DJDeck pivot " .. tostring(piv.Position) .. " primary=" .. tostring(deck.PrimaryPart and deck.PrimaryPart.Name))
	for _, part in deck:GetDescendants() do
		if part:IsA("BasePart") then
			local rel = piv:ToObjectSpace(part.CFrame)
			local rx, ry, rz = rel:ToOrientation()
			p(string.format("  %s rel=(%.3f, %.3f, %.3f) rot=(%.1f, %.1f, %.1f) size=(%.3f, %.3f, %.3f)", part.Name,
				rel.X, rel.Y, rel.Z, math.deg(rx), math.deg(ry), math.deg(rz), part.Size.X, part.Size.Y, part.Size.Z))
		end
	end
else
	p("DJDeck template MISSING")
end
return table.concat(out, "\n")
