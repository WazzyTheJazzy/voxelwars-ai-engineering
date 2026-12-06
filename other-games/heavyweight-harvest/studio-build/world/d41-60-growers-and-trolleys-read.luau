assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-60-growers-and-trolleys-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- Report items: the torso colour (hex) of Fern, Theo and Mabel (Hub.People.Fairgoer1..3, the template colours for their client-local twins), and the S1 trolley part and face for each grower.
local out = {}
local function hex(c: Color3): string
	return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local people = workspace.Map.Hub.People
for _, n in { "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4", "Host", "Keeper" } do
	local r = people[n]
	local function col(p: string): string
		local part = r:FindFirstChild(p) :: BasePart?
		return if part then hex(part.Color) else "none"
	end
	table.insert(out, string.format("%-9s attrs %s | Head %s UpperTorso %s LowerTorso %s LeftUpperArm %s LeftUpperLeg %s | pivot (%.2f, %.2f, %.2f)", n, game:GetService("HttpService"):JSONEncode(r:GetAttributes()):sub(1, 140), col("Head"), col("UpperTorso"), col("LowerTorso"), col("LeftUpperArm"), col("LeftUpperLeg"), r:GetPivot().X, r:GetPivot().Y, r:GetPivot().Z))
end
local gt = workspace.Map.Hub:FindFirstChild("GrowerTrolleys")
if gt then
	for _, tr in gt:GetChildren() do
		table.insert(out, string.format("%s (%s) attrs %s pivot (%.2f, %.2f, %.2f) yaw %.1f", tr.Name, tr.ClassName, game:GetService("HttpService"):JSONEncode(tr:GetAttributes()):sub(1, 140), tr:GetPivot().X, tr:GetPivot().Y, tr:GetPivot().Z, math.deg(math.atan2(-tr:GetPivot().LookVector.X, -tr:GetPivot().LookVector.Z))))
		for _, d in tr:GetDescendants() do
			if d:IsA("BasePart") then
				local cf = d.CFrame
				table.insert(out, string.format("    %-34s %-14s size (%.2f, %.2f, %.2f) at (%.2f, %.2f, %.2f) yaw %.1f %s cc=%s q=%s tr=%.2f", d:GetFullName():sub(#tr:GetFullName() + 2), d.ClassName, d.Size.X, d.Size.Y, d.Size.Z, cf.X, cf.Y, cf.Z, math.deg(math.atan2(-cf.LookVector.X, -cf.LookVector.Z)), hex(d.Color), tostring(d.CanCollide), tostring(d.CanQuery), d.Transparency))
			elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
				table.insert(out, "    GUI " .. d:GetFullName():sub(#tr:GetFullName() + 2) .. " " .. d.ClassName)
			end
		end
	end
else
	table.insert(out, "no Hub.GrowerTrolleys")
end
return table.concat(out, "\n")
