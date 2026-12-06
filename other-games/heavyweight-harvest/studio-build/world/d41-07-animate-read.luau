assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-07-animate-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- The Animate LocalScript a fresh R15 rig carries (the "fresh character's Animate script" of Folk.WalkAnimationId's note): its speed constants and every animation id it registers.
-- Reads Workspace.WB141Scratch.ScratchAdult made by d41-06.
local out = {}
local rig = workspace.WB141Scratch.ScratchAdult
local animate = rig:FindFirstChildWhichIsA("LocalScript")
table.insert(out, "script: " .. animate:GetFullName() .. " class " .. animate.ClassName)
local ok, src = pcall(function() return animate.Source end)
table.insert(out, "source readable: " .. tostring(ok) .. " length " .. (ok and #src or -1))
if ok then
	for _, key in { "scale", "setAnimationSpeed", "walk", "AdjustSpeed" } do
		local n = 0
		for line in src:gmatch("[^\n]+") do
			if line:find(key, 1, true) and n < 6 then
				n += 1
				table.insert(out, "  [" .. key .. "] " .. line:sub(1, 160))
			end
		end
	end
end
-- the animation ids in the Animate script's folders
for _, d in rig:GetChildren() do
	if d:IsA("StringValue") or d:IsA("Folder") then
		for _, a in d:GetChildren() do
			if a:IsA("Animation") then table.insert(out, d.Name .. "." .. a.Name .. " = " .. a.AnimationId .. " weight " .. tostring(a:FindFirstChild("Weight") and a.Weight.Value)) end
		end
	end
end
for _, d in animate:GetChildren() do
	if d:IsA("StringValue") then
		for _, a in d:GetChildren() do
			if a:IsA("Animation") then table.insert(out, "Animate." .. d.Name .. "." .. a.Name .. " = " .. a.AnimationId) end
		end
	end
end
return table.concat(out, "\n")
